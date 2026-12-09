import io
import pandas as pd
from fastapi import FastAPI, File, Form, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse, Response
import team_preprocessing as tp
from pathlib import Path
import joblib

MODEL_PATH = Path(__file__).resolve().parents[2] / "artifacts" / "fraud_model.joblib"
bundle = joblib.load(MODEL_PATH)
MODEL, THRESHOLD, INPUT_COLS = (
    bundle["pipeline"],
    bundle["threshold"],
    bundle["input_columns"],
)

MAX_BYTES, MAX_ROWS = 5_000_000, 50_000
SAMPLE = Path(__file__).parent / "sample_3000.csv"
app = FastAPI(title="Fraud preprocessing API")
app.add_middleware(CORSMiddleware, allow_origins=["http://localhost:5173", "http://127.0.0.1:5173"], allow_methods=["*"], allow_headers=["*"])


async def read_csv(upload):
    data = await upload.read()
    if len(data) > MAX_BYTES:
        raise HTTPException(413, "File is larger than 5 MB. Upload a smaller sample.")
    try:
        df = pd.read_csv(io.BytesIO(data))
    except Exception:
        raise HTTPException(400, "Could not read the file as a CSV.")
    if len(df) > MAX_ROWS:
        raise HTTPException(413, f"File has more than {MAX_ROWS:,} rows. Upload a smaller sample.")
    return df


@app.get("/sample")
def sample():
    return FileResponse(SAMPLE, media_type="text/csv", filename="sample.csv")


@app.post("/validate")
async def validate(file: UploadFile = File(...)):
    df = await read_csv(file)
    missing = sorted(tp.EXPECTED - set(df.columns))
    out = {"ok": not missing, "rows": len(df), "columns": df.shape[1], "missing_columns": missing,
           "extra_columns": sorted(set(df.columns) - tp.EXPECTED - {tp.TARGET}), "missing_values": int(df.isna().sum().sum()),
           "duplicates": 0 if "transaction_id" not in df else int(df.drop(columns="transaction_id").duplicated().sum())}
    if tp.TARGET in df:
        out["fraud_share"] = round(float(df[tp.TARGET].mean()), 5)
    return out


@app.post("/preprocess")
async def preprocess(file: UploadFile = File(...), recipe: str = Form("tree"), features: str = Form(""), format: str = Form("json")):
    if recipe not in ("tree", "linear", "nb"):
        raise HTTPException(422, "Recipe must be tree, linear or nb.")
    df = await read_csv(file)
    missing = sorted(tp.EXPECTED - set(df.columns))
    if missing:
        raise HTTPException(422, f"Missing columns: {missing}")
    extra = [f for f in features.split(",") if f in tp.ENGINEERED]
    try:
        df = tp.clean(df)
        X = tp.add_row_features(df.drop(columns=[tp.TARGET], errors="ignore"))
        pre = tp.make_recipe(recipe, extra)
        M = pre.fit_transform(X)  # fitted on the uploaded rows, since no saved training recipe exists yet
    except (ValueError, KeyError) as e:
        raise HTTPException(422, str(e))
    M = M.toarray() if hasattr(M, "toarray") else M
    out = pd.DataFrame(M, columns=[c.split("__")[-1] for c in pre.get_feature_names_out()])
    if tp.TARGET in df:
        out[tp.TARGET] = df[tp.TARGET].to_numpy()
    if format == "csv":
        return Response(out.to_csv(index=False), media_type="text/csv", headers={"Content-Disposition": "attachment; filename=preprocessed.csv"})
    return {"shape": list(out.shape), "columns": list(out.columns), "preview": out.head(8).round(3).values.tolist(),
            "steps": ["Validated columns", "Cleaned and mapped values", "Added row features: " + (", ".join(extra) or "none"), f"Applied the {recipe} recipe"]}


@app.post("/predict")
async def predict(file: UploadFile = File(...)):
    df = await read_csv(file)
    missing = sorted(tp.EXPECTED - set(df.columns))
    if missing:
        raise HTTPException(422, f"Missing columns: {missing}")
    try:
        df = tp.clean(df)
        X = tp.add_row_features(df.drop(columns=[tp.TARGET], errors="ignore"))
        cols = [c for c in INPUT_COLS if c in X.columns]  # transaction_status is optional
        prob = MODEL.predict_proba(X[cols])[:, 1]
    except (ValueError, KeyError) as e:
        raise HTTPException(422, str(e))
    flag = prob >= THRESHOLD
    out = {
        "rows": len(prob),
        "flagged": int(flag.sum()),
        "threshold": round(float(THRESHOLD), 4),
        "preview": [
            {"row": i + 1, "probability": round(float(p), 4), "flag": bool(f)}
            for i, (p, f) in enumerate(zip(prob[:20], flag[:20]))
        ],
    }
    if tp.TARGET in df:  # only when the upload has labels
        y = df[tp.TARGET].to_numpy()
        out["actual_fraud"], out["fraud_caught"] = int(y.sum()), int((flag & (y == 1)).sum())
    return out

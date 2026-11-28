"""Team preprocessing, taken from Preprocessing.ipynb (constants, map_strict, cleaning lines,
add_row_features and the three recipes). Only clean() and make_recipe() are glue added for the API."""
import numpy as np, pandas as pd
from sklearn.compose import ColumnTransformer
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import FunctionTransformer, OneHotEncoder, StandardScaler

TARGET = "is_fraud"
ID_COLS = ["transaction_id", "customer_id"]
TIME_COL = "transaction_time"
NOMINAL_COLS = ["merchant_category", "transaction_type", "payment_method", "city", "country", "device_type", "operating_system", "browser", "card_type"]
NUMERIC_COLS = ["transaction_amount", "distance_from_home", "previous_transaction_gap", "daily_transaction_count", "monthly_spend", "risk_score", "customer_age", "account_tenure_years"]
BINARY_COLS = ["card_present", "international_transaction"]
TEXT_TO_NUMBER_COLS = ["merchant_risk_level", "transaction_status"]
ENGINEERED = ["hour", "hour_sin", "hour_cos", "day_of_week", "intl_x_risk", "highrisk_x_intl"]
STATUS_MAP = {"Declined": 0, "Approved": 1}
RISK_LEVEL_MAP = {"Low": 1, "Medium": 2, "High": 3}
EXPECTED = set(ID_COLS + [TIME_COL] + NOMINAL_COLS + NUMERIC_COLS + BINARY_COLS + TEXT_TO_NUMBER_COLS)  # target is optional

SKEWED_COLS = ["transaction_amount", "distance_from_home", "previous_transaction_gap", "risk_score"]
OTHER_COLS = [c for c in NUMERIC_COLS if c not in SKEWED_COLS]
TREE_COLS = NUMERIC_COLS + BINARY_COLS + TEXT_TO_NUMBER_COLS
LINEAR_PASS_COLS = BINARY_COLS + TEXT_TO_NUMBER_COLS


def map_strict(column, mapping, name):
    out = column.map(mapping)
    if out.isna().any():
        raise ValueError(f"{name} has values outside {list(mapping)}: {sorted(column[out.isna()].unique())}")
    return out.astype(int)


def clean(df):  # the notebook's STEP 4 lines, wrapped in a function
    df = df.copy()
    df[TIME_COL] = pd.to_datetime(df[TIME_COL], errors="coerce")
    if df[TIME_COL].isna().any():
        raise ValueError(f"{df[TIME_COL].isna().sum()} timestamps could not be parsed")
    dup = df.drop(columns="transaction_id").duplicated()
    if dup.any():
        df = df[~dup]
    df["transaction_status"] = map_strict(df["transaction_status"], STATUS_MAP, "transaction_status")
    df["merchant_risk_level"] = map_strict(df["merchant_risk_level"], RISK_LEVEL_MAP, "merchant_risk_level")
    return df


def add_row_features(df):  # the notebook's STEP 6 function
    df = df.copy()
    t = df[TIME_COL]
    df["hour"] = t.dt.hour
    df["hour_sin"] = np.sin(2 * np.pi * df["hour"] / 24)
    df["hour_cos"] = np.cos(2 * np.pi * df["hour"] / 24)
    df["day_of_week"] = t.dt.dayofweek
    df["intl_x_risk"] = df["international_transaction"] * df["risk_score"]
    df["highrisk_x_intl"] = ((df["merchant_risk_level"] == 3) & (df["international_transaction"] == 1)).astype(int)
    return df.drop(columns=ID_COLS + [TIME_COL])


def make_recipe(name, extra=()):  # the notebook's STEP 7 recipes; chosen extra features are passed through unchanged
    onehot = ("onehot", OneHotEncoder(handle_unknown="ignore"), NOMINAL_COLS)
    log = ("log", Pipeline([("log", FunctionTransformer(np.log1p, feature_names_out="one-to-one")), ("scale", StandardScaler())]), SKEWED_COLS)
    extra = list(extra)
    if name == "tree":
        return ColumnTransformer([onehot, ("pass", "passthrough", TREE_COLS + extra)], remainder="drop")
    steps = [onehot, log, ("scale", StandardScaler(), OTHER_COLS), ("pass", "passthrough", LINEAR_PASS_COLS + extra)]
    return ColumnTransformer(steps, remainder="drop", **({"sparse_threshold": 0} if name == "nb" else {}))

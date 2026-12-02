1. This notebook aims to assess data quality—for instance, verifying whether the CSV file contains the expected data—as well as to perform data cleaning and standardization (strict mapping). It also covers splitting the data (80:20), developing feature engineering functions that can be readily utilized for ablation studies during the **modeling** phase, and creating specific preprocessing recipes for each model, given that different models have distinct requirements (e.g., tree-based models do not require scaling, whereas linear models do). The notebook also tests these preprocessing recipes, sets up cross-validation (CV) and the models (along with their respective weights), and integrates the pipeline with the models for a sanity-check baseline and the result: our models are **not much smarter than random guessing**. 
2. To run it, place this preprocessing file in the same folder as the CSV file (if you don't have it yet, download it first from Kaggle user kuldeepjangra, synthetic data, 500,000 rows). Run All and the RF cell have been intentionally commented out because the run duration was already exceeding 40 minutes.
3. The output of this preprocessing step is ready for direct use in modeling: `X_tr`, `X_te`, `y_tr`, `y_te`, `CV`, three recipes, the model along with its weights, and `add_row_features`.
4. Recipe usage per model:
   - The `tree_processor` recipe is used by: DT, XGB, and RF (RF cell not yet complete)
   - The `linear_processor` recipe is used by: LR
   - The `nb_processor` recipe is used by: NB

   **Note:** The only difference between `linear_processor` and `nb_processor` lies in the format of their output; the underlying process is exactly the same.

Versions:
pandas 3.0.3
sklearn 1.9.0
xgboost 3.4.1

## Modelling

Notebook: `Modelling.ipynb` (runs the code cells of `Preprocessing.ipynb` as-is). The final model is saved at `artifacts/fraud_model.joblib`.

### How to read the numbers

| Label | Data | Meaning |
| --- | --- | --- |
| **CV** | 5-fold on 400,000 train rows | model comparison |
| **Validation** | 20% of train | used only to select the threshold |
| **Natural test** | 100,000 rows, fraud ≈ 2.336% | the only metric representing real-world conditions |
| **Balanced test** | all test fraud + equal number of random non-fraud (50% fraud) | descriptive; not comparable to the natural test |

Random PR-AUC baseline = 0.02336 (natural data) and 0.50 (balanced test). `lift` = score ÷ baseline.

### Models and features

Five models: Logistic Regression, GaussianNB, Decision Tree (depth 8), Random Forest (50 trees, depth 8), XGBoost (configuration selected from a depth 1/2/3/4/6 grid via CV). All use the same source columns: original columns + 6 engineered features. Number of columns after transformation: [FILL: NB = tree models = ...; LR = ... (reason if different: linear prep uses log + scaling)].

### Results

**CV** (mean PR-AUC ± std, 5-fold): [FILL table from `results_cv.csv`].
Model with the highest nominal CV score: [FILL], **but the difference is small**: [FILL models whose difference is ≤ 1 std]. We do not declare a single "best" model.

**Natural test** (all 5 models, each using its threshold from validation): [FILL table from `results_test_natural.csv`: PR-AUC, lift, precision, recall, F1, TP/FP/FN/TN].

**Balanced test** (descriptive only): [FILL from `results_test_balanced.csv`].

### Threshold: target precision not met

Initial target: precision ≥ 0.50 on validation. **This target was not met** [FILL: by any model / list of models that met it]. Therefore, all models use the threshold with **maximum F1** on validation (a point is only considered to meet the target if it captures at least 30 fraud cases in validation). Consequently, on the natural test, the final model only achieves a precision of [FILL]: out of [FILL] flagged transactions, [FILL] are false alarms.

### Ablation

* Engineered features (part 2 of the notebook), **CV**: [FILL summary: whether any increase PR-AUC beyond 1 std].
* Original columns (part 7), **CV**: scenario A (drop `merchant_risk_level` along with `highrisk_x_intl`), B (drop `merchant_risk_level`, keep `highrisk_x_intl`), C (drop `international_transaction`), D (drop `risk_score`): [FILL from `results_ablation_original_columns.csv`].

### Limitations

1. The PR-AUC of all models is only slightly above the random baseline ([FILL]x lift).
2. Low precision at the max-F1 threshold.
3. XGBoost configuration selection and model comparison use the same folds (giving XGBoost a slight advantage).
4. The balanced test does not represent real-world conditions.
5. The model file does not include the preprocessing steps or `add_row_features`; inputs must already pass through both.

### Environment

Run in a **single** environment, then *Restart & Run All*. Versions used in this run: [FILL from the first cell's output, e.g., Python x.y.z, pandas, numpy, scikit-learn, xgboost, joblib, matplotlib, shap]. These versions are also stored in `fraud_model.joblib["library_versions"]`.

### Loading the model (for the website)

```python
import joblib, warnings, sklearn, xgboost

bundle = joblib.load("artifacts/fraud_model.joblib")
now = {"scikit-learn": sklearn.__version__, "xgboost": xgboost.__version__}
for lib, ver in now.items():
    if bundle["library_versions"][lib] != ver:
        warnings.warn(f"{lib}: model was trained on {bundle['library_versions'][lib]}, current is {ver}")

# df: already passed through preprocessing + add_row_features, columns = bundle["input_columns"]
proba = bundle["pipeline"].predict_proba(df[bundle["input_columns"]])[:, 1]
flag = proba >= bundle["threshold"]   # threshold = max-F1, not the 0.50 precision target

```

See [CHANGELOG.md](CHANGELOG.md) for decisions, evidence, and open items.
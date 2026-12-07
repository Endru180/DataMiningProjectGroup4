1. This notebook aims to assess data quality—for instance, verifying whether the CSV file contains the expected data—as well as to perform data cleaning and standardization (strict mapping). It also covers splitting the data (80:20), developing feature engineering functions that can be readily utilized for ablation studies during the **modeling** phase, and creating specific preprocessing recipes for each model, given that different models have distinct requirements (e.g., tree-based models do not require scaling, whereas linear models do). The notebook also tests these preprocessing recipes, sets up cross-validation (CV) and the models (along with their respective weights), and integrates the pipeline with the models for a sanity-check baseline and the result: our models are **not much smarter than random guessing**. 
2. To run it, place this preprocessing file in the same folder as the CSV file (if you don't have it yet, download it first from Kaggle user kuldeepjangra, synthetic data, 500,000 rows). Run All and the RF cell have been intentionally commented out because the run duration was already exceeding 40 minutes.
3. The output of this preprocessing step is ready for direct use in modeling: `X_tr`, `X_te`, `y_tr`, `y_te`, `CV`, three recipes, the model along with its weights, and `add_row_features`.
4. Recipe usage per model:
   - The `tree_processor` recipe is used by: DT, XGB, and RF (RF cell not yet complete)
   - The `linear_processor` recipe is used by: LR
   - The `nb_processor` recipe is used by: NB

   **Note:** The only difference between `linear_processor` and `nb_processor` lies in the format of their output; the underlying process is exactly the same.

Versions recorded for the preprocessing notebook:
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

Every evaluation result below is labeled by its source split: **[CV]**, **[VALIDATION]**, **[NATURAL TEST]**, or **[BALANCED TEST]**. Random PR-AUC baseline is **[NATURAL TEST]** 0.02336 and **[BALANCED TEST]** 0.50. `lift` = score ÷ the baseline for that split.

### Models and features

Five models: Logistic Regression, GaussianNB, Decision Tree (depth 8), Random Forest (50 trees, depth 8), XGBoost (configuration selected from a depth 1/2/3/4/6 grid via CV). All use the same source columns: original columns + 6 engineered features. Number of columns after transformation: NB = tree models = 77; LR = 77 (all five models receive the exact same 77 post-transformation columns—likely due to shared one-hot encoding of categorical variables—with the only difference in the linear preprocessing pipeline being monotonic transformations: log transform + scaling).

### Results

**[CV]** (mean PR-AUC ± std, 5-fold):

| Model | Features | [CV] Mean PR-AUC ± Std | [CV] Lift | [CV] Gap to Top (in Top Std) |
| --- | --- | --- | --- | --- |
| `XGBoost_tuned` | 77 | 0.0348 ± 0.0009 | 1.49x | 0.0000 (0.00) |
| `LogisticRegression` | 77 | 0.0346 ± 0.0009 | 1.48x | 0.0002 (0.18) |
| `RandomForest_50_d8` | 77 | 0.0343 ± 0.0010 | 1.47x | 0.0005 (0.52) |
| `GaussianNB` | 77 | 0.0343 ± 0.0008 | 1.47x | 0.0006 (0.60) |
| `DecisionTree_d8` | 77 | 0.0324 ± 0.0005 | 1.39x | 0.0024 (2.63) |

Highest nominal **[CV]** score: `XGBoost_tuned` (0.0348 ± 0.0009), **but the difference is small**: `LogisticRegression` (0.18 [CV] std gap), `RandomForest_50_d8` (0.52 [CV] std gap), and `GaussianNB` (0.60 [CV] std gap) all fall within $\le 1\text{ std}$ of the top score (only `DecisionTree_d8` is outside at 2.63 [CV] std). We do not declare a single "best" model.

**[NATURAL TEST]** (all 5 models, each using its threshold from validation):

| Model | [VALIDATION] Threshold | [NATURAL TEST] PR-AUC | [NATURAL TEST] Lift | [NATURAL TEST] Precision | [NATURAL TEST] Recall | [NATURAL TEST] F1 | [NATURAL TEST] TP | [NATURAL TEST] FP | [NATURAL TEST] FN | [NATURAL TEST] TN |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `LogisticRegression` | 0.6089 | 0.0353 | 1.51x | 0.0413 | 0.2286 | 0.0700 | 534 | 12,383 | 1,802 | 85,281 |
| `GaussianNB` | 0.0228 | 0.0353 | 1.51x | 0.0393 | 0.3630 | 0.0710 | 848 | 20,718 | 1,488 | 76,946 |
| `DecisionTree_d8` | 0.6008 | 0.0330 | 1.41x | 0.0402 | 0.2128 | 0.0676 | 497 | 11,863 | 1,839 | 85,801 |
| `RandomForest_50_d8` | 0.5415 | 0.0347 | 1.48x | 0.0404 | 0.3682 | 0.0727 | 860 | 20,448 | 1,476 | 77,216 |
| `XGBoost_tuned` | 0.5758 | 0.0353 | 1.51x | 0.0393 | 0.3673 | 0.0710 | 858 | 20,963 | 1,478 | 76,701 |

**[BALANCED TEST]** (descriptive only):

| Model | [VALIDATION] Threshold | [BALANCED TEST] PR-AUC | [BALANCED TEST] Lift | [BALANCED TEST] Precision | [BALANCED TEST] Recall | [BALANCED TEST] F1 | [BALANCED TEST] TP | [BALANCED TEST] FP | [BALANCED TEST] FN | [BALANCED TEST] TN |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `LogisticRegression` | 0.6089 | 0.5958 | 1.19x | 0.6473 | 0.2286 | 0.3379 | 534 | 291 | 1,802 | 2,045 |
| `GaussianNB` | 0.0228 | 0.5932 | 1.19x | 0.6295 | 0.3630 | 0.4605 | 848 | 499 | 1,488 | 1,837 |
| `DecisionTree_d8` | 0.6008 | 0.5824 | 1.16x | 0.6347 | 0.2128 | 0.3187 | 497 | 286 | 1,839 | 2,050 |
| `RandomForest_50_d8` | 0.5415 | 0.5908 | 1.18x | 0.6356 | 0.3682 | 0.4663 | 860 | 493 | 1,476 | 1,843 |
| `XGBoost_tuned` | 0.5758 | 0.5968 | 1.19x | 0.6309 | 0.3673 | 0.4643 | 858 | 502 | 1,478 | 1,834 |

### Threshold: target precision not met

Initial target: **[VALIDATION]** precision ≥ 0.50. **This target was not met by any model** ([VALIDATION] max precision ranged from 0.0375 to 0.0424 across all 5 models). Therefore, all models use the **[VALIDATION]** threshold with maximum F1, requiring at least 30 fraud cases in validation. On **[NATURAL TEST]**, the final model (`XGBoost_tuned`) achieves precision 0.0393 (3.93%): 21,821 transactions are flagged (21.82% of the [NATURAL TEST] set), including 20,963 false alarms and 858 true positives. *(Across all models on [NATURAL TEST], precision spans 0.0393–0.0413; 12,360–21,821 transactions are flagged, including 11,863–20,963 false alarms.)*

### Ablation

* Engineered features (part 2 of the notebook), **[CV]**: *(The separate engineered-features ablation CSV was not included; in the original-column ablation below, dropping interaction terms with their parent columns yields changes within ±0.12 [CV] std.)*
* Original columns (part 7), **[CV]**: scenario A (drop `merchant_risk_level` along with `highrisk_x_intl`), B (drop `merchant_risk_level`, keep `highrisk_x_intl`), C (drop `international_transaction`), D (drop `risk_score`):
* **[CV] LogisticRegression** (reference: $0.0346 \pm 0.0009$): Scenarios A ($+0.07$ [CV] std), B ($-0.01$ [CV] std), and C ($+0.12$ [CV] std) show negligible change. Only **Scenario D** (dropping `risk_score` and `intl_x_risk`) causes a meaningful drop to $0.0334 \pm 0.0010$ [CV] ($\Delta = -0.0012$ [CV], or **$-1.44$ [CV] std**, reducing [CV] lift from 1.48x to 1.43x).
* **[CV] XGBoost** (reference: $0.0348 \pm 0.0009$): None of the four scenarios move [CV] PR-AUC beyond ±0.08 [CV] std (A: +0.07 [CV] std, B: -0.03 [CV] std, C: -0.08 [CV] std, D: +0.04 [CV] std), showing that tree splits recover the lost signal from correlated/remaining features even when `risk_score` is removed.



### Limitations

1. The PR-AUC of all models is only slightly above the random baseline (**[CV]** 1.39x–1.49x lift; **[NATURAL TEST]** 1.41x–1.51x lift).
2. Low precision at the **[VALIDATION]** max-F1 threshold (**[NATURAL TEST]** 3.93%–4.13% precision).
3. XGBoost configuration selection and model comparison use the same folds (giving XGBoost a slight advantage).
4. The **[BALANCED TEST]** does not represent real-world conditions (50% fraud prevalence vs. **[NATURAL TEST]** 2.34%, artificially inflating **[BALANCED TEST]** precision to ~63%–65%).
5. The model file does not include the preprocessing steps or `add_row_features`; inputs must already pass through both.

### Environment

Run in a **single** environment, then *Restart & Run All*. Versions used in the Modelling run: Python 3.10.9, pandas 2.3.3, NumPy 2.2.6, scikit-learn 1.7.2, XGBoost 3.2.0, joblib 1.6.0, Matplotlib 3.10.9, and SHAP 0.49.1. These versions are also stored in `artifacts/fraud_model.joblib["library_versions"]`.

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
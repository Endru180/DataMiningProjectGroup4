# CHANGELOG: Preprocessing
Cell numbers are 0-based (counting Markdown cells)

To see a summary of the work done during the preprocessing stage, check [README.md](README.md)

## Decided
| Decision | Why | Evidence | Rejected alternative |
|---|---|---|---|
| Seed = 42 | Reproducible | used in cell 4, in cell 12 (data split), in cell 20 (CV), and in cell 22 (model) | none |
| Split (80:20) stratified | The fraud class is much smaller than the non-fraud class (Test (100,000 rows) contains ≈2,336 frauds) | The timeline has little impact on the split (the fraud rate remains roughly the same each year from 2023 to 2026) | random split without stratification |
| Using Class Weights for severe data imbalance problems | following the proposal's recommendations | cell 22 | SMOTE |
| Three recipes (tree, linear, NB) | To suit the requirements of each model | cell 16 (defined), cell 18 (tested) | none |
| The recipe is trained within the pipeline for each fold | preventing leaks across the folds | cell 24-27 | fit the recipe once across the entire training split (excluding the CV set), then perform CV |
| Outliers are not removed | Removing outliers could potentially eliminate important signals for the modelling process | eda.R, branch eda/initial | filter outliers using the IQR rule |
| Discarded transaction_status | The status is only known after the transaction is decided, so it is not available when the transaction is being evaluated | fraud rate Approved 2.335% vs Declined 2.377% | Use transaction_status |

## Open
| Item | Why open | Owner/next step |
|---|---|---|
| Eclat (association rules) | referred to as a proposal for an extended EDA; no decision has been made yet | decision and owner pending, to be agreed with the team |

## Originally deferred to modelling
These items were deferred from preprocessing and have since been addressed in `Modelling.ipynb`:
- Feature selection via ablation
- Fraud-flagging threshold selection
- Model comparison and tuning, including a bounded `RandomForest_50_d8` configuration

## Baseline results (sanity check, not final)

5-fold stratified CV on the training split (400,000 rows), metric: PR-AUC (average precision). Run on Google Colab. Wall times vary slightly between runs.

| Model | Source (cell) | CV PR-AUC mean | Std | Random baseline | Lift calculation | Lift | Wall time (Colab) |
|---|---|---|---|---|---|---|---|
| Logistic Regression | 24 | 0.034795 | 0.000834 | 0.02336 | 0.034795 ÷ 0.02336 | 1.49× | ≈13 s |
| Naive Bayes | 26 | 0.032857 | 0.000703 | 0.02336 | 0.032857 ÷ 0.02336 | 1.41× | ≈11 s |
| XGBoost | 27 | 0.029112 | 0.000906 | 0.02336 | 0.029112 ÷ 0.02336 | 1.25× | ≈36 s |
| Decision Tree | 25 | 0.023353 | 0.000059 | 0.02336 | 0.023353 ÷ 0.02336 | 1.00× | ≈6 min |
| Random Forest | 28 (commented out) | not run | n/a | 0.02336 | n/a | n/a | stopped after >40 min (local laptop) |

Note: This is not the final model evaluation result; it is a baseline sanity check. The final results will be found in the modelling phase and may differ.

## Known issues / limitations
- **[CV] preprocessing baseline**: models perform only slightly better than random (1.2× to 1.5× lift), with the exception of DT, which performs on par with random.
- Preprocessing baseline: the Random Forest cell remains incomplete after exceeding 40 minutes and was left commented out. This does not apply to `Modelling.ipynb`, where `RandomForest_50_d8` completed **[CV]**, **[NATURAL TEST]**, and **[BALANCED TEST]** evaluation.
- Preprocessing baseline Decision Tree runtime was about 11 minutes locally and about 6 minutes in Colab (about 9 minutes in another recorded run).

## [Modelling] - [08-12-2026]

This entry records the modeling results, exports, and follow-up changes. The initial pipeline setup is documented in the earlier [03-12-2026 entry](#modelling---03-12-2026).

### Added

* **Environment and reproducibility tracking**: `LIB_VERSIONS` records Python, pandas, NumPy, scikit-learn, XGBoost, joblib, Matplotlib, and SHAP versions in `artifacts/fraud_model.joblib`.
* **Model and results exports**:
  * `artifacts/fraud_model.joblib`: `XGBoost_tuned` refit on all training rows, its **[VALIDATION]** threshold (`0.57584`), feature lists, and environment metadata.
  * `artifacts/results_cv.csv`, `artifacts/results_validation_thresholds.csv`, `artifacts/results_test_natural.csv`, and `artifacts/results_test_balanced.csv`: model comparison, threshold selection, and test evaluation results.
  * `artifacts/results_ablation_original_columns.csv`: original-column leave-one-out CV results.
* **[VALIDATION] threshold guard**: `MIN_TP_VALID = 30` applies to the precision-target search: a candidate threshold must capture at least 30 validation fraud cases, otherwise the max-F1 fallback is used.
* **Feature-count parity assertion**: all five candidate models are checked to use the same 77 transformed features.

### Changed

* Standardized evaluation labels and split descriptions for `[CV]`, `[VALIDATION]`, `[NATURAL TEST]`, and `[BALANCED TEST]`; documented the natural and balanced PR-AUC baselines and lift calculation. Metric values in the README tables and summaries are labeled with their source split.
* Compared nine engineered-feature ablations across Logistic Regression and default XGBoost. No engineered feature improved **[CV]** PR-AUC (Logistic Regression changed by at most 0.18 std, XGBoost decreased slightly); dropping `city` and `country` slightly improved the scores, but the final model still keeps them.
* Made the model comparison like-for-like by converting GaussianNB preprocessing to dense output. Added `max_depth=1` to the XGBoost grid; depth 2 had the highest nominal **[CV]** PR-AUC (`0.03481 ± 0.00093`, `1.49x` **[CV]** lift), with Logistic Regression, Random Forest, and GaussianNB within one **[CV]** standard deviation.
* No model met the **[VALIDATION]** precision target of `0.50`; each model therefore falls back to the **[VALIDATION]** max-F1 threshold (the 30-true-positive minimum applies only to the precision-target search). The selected XGBoost **[VALIDATION]** threshold is `0.57584`.
* Refit all five models on the full training set and evaluated with fixed **[VALIDATION]** thresholds. On **[NATURAL TEST]**, `XGBoost_tuned` achieved PR-AUC `0.0353` (`1.51x` lift), precision `0.0393`, recall `0.3673`, and F1 `0.0710`.
* SHAP uses a fixed-seed random sample of 2,000 natural-test rows rather than the first 2,000 rows.
* Clarified the distinction between feature importance and ablation evidence: XGBoost gain importance ranks `international_transaction`, `risk_score`, and `merchant_risk_level` highest, while SHAP ranks `risk_score` first, then `daily_transaction_count`, `account_tenure_years`, and `customer_age` (`international_transaction` 9th, `merchant_risk_level` 11th). **[CV]** leave-one-column-out results do **not** show all three as dominant drivers either. Dropping `merchant_risk_level` (A/B) or `international_transaction` (C) has negligible effect for both models. Dropping `risk_score` (D) reduces Logistic Regression by `1.44` reference **[CV]** standard deviations, while XGBoost changes by only `+0.04` **[CV]** standard deviations.
* Fixed the original-column ablation consistency-check selector in `Modelling.ipynb` to match the reference scenario label.

### Open Notes

* The **[VALIDATION]** precision target of `0.50` was **not met**; thresholds use plain max-F1 (the 30-true-positive minimum applies only to the precision-target search). **[NATURAL TEST]** precision remains low.
* The **[CV]** difference among the top models is small; selecting XGBoost as the final model is a project decision, not the result of a statistical test.
* `artifacts/fraud_model.joblib` does not include preprocessing or `add_row_features`; inputs must already be processed as documented in the README.

## [Modelling] - [03-12-2026]

### Added

* `Modelling.ipynb`: the modeling pipeline, feature engineering and ablation workflow, five-model comparison using 5-fold CV, XGBoost hyperparameter search, validation threshold selection, natural and balanced test evaluation, feature importance, and SHAP analysis.

### Changed

* GaussianNB now uses the same 77 transformed columns as the other models (previously it used 71 columns without engineered features).
* Reframed XGBoost as the model with the highest nominal CV score, not a statistically established best model; the comparison to fold standard deviations is calculated in the notebook.
* Removed `%pip` commands and empty cells; the notebook is named `Modelling.ipynb`.
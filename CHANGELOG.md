# CHANGELOG: Preprocessing

## Summary
Check README.md for full details

## Decided
| Decision | Why | Evidence | Rejected alternative |
|---|---|---|---|
| Seed = 42 | Reproducible | (-) | Seed = 2001 |
| Split (80:20) stratified | The fraud class is much smaller than the non-fraud class (Test (100,000 rows) contains ±2,336 frauds) | The timeline has little impact on the split (the fraud rate remains roughly the same each year from 2023 to 2026) | random split without stratification |
| Class weights, not SMOTE | following the proposal | (-) | (-) |
| Three recipes (tree, linear, NB) | To suit the requirements of each model | (-) | (-) |
| The recipe is trained within the pipeline for each fold | preventing leaks | (-) | (-) |
| Outliers are not removed | Removing outliers could potentially eliminate important signals for the modelling process | eda2.R, branch eda/initial | filter outliers using the IQR rule |
| Discarded transaction_status | The status is only known after the transaction is decided, so it is not available when the transaction is being evaluated | fraud rate 2,335% vs 2,377% | Use transaction_status |

## Open
| Item | Why open | Owner / next step |
|---|---|---|
| Eclat preprocessing | the proposal lists it as a further EDA | decision and owner pending, to be agreed with the team |

## Deferred to modelling
- Feature selection via ablation
- Fraud-flagging threshold
- Hyperparameter tuning: which models, search space, and time budget (e.g., RF default is too slow, > 40 min)

## Baseline results (sanity check, not final)
Check the Preprocessing.ipynb

## Known issues / limitations
- All models perform only slightly better than random (1.2× to 1.5× lift), with the exception of DT, which performs on par with random
<<<<<<< Updated upstream
- RF is not yet completed (> 40 minutes)
- DT ran about 11 minutes
=======
- RF is not yet completed (terminated after running for over 40 minutes on our machine; cell commented out)
- DT ran ~9 minutes (~6 minutes in Colab)

## [Modelling] - [03-12-2026]

### Added

* `Modelling.ipynb`: engineered feature ablation, comparison of 5 models (Logistic Regression, GaussianNB, Decision Tree, Random Forest, XGBoost) using 5-fold CV, XGBoost grid (including depth 1), per-model threshold from validation, evaluation on **natural test** and **balanced test** for all models using the same metrics (PR-AUC, lift, precision, recall, F1, confusion matrix), feature importance + SHAP, original column ablation (scenarios A/B/C/D).
* `artifacts/fraud_model.joblib`: final pipeline, threshold, threshold rule, input column list, validation and natural test metrics, seed, library versions.
* `artifacts/results_*.csv`: result tables for CV, validation thresholds, natural test, balanced test, ablation.
* Library version logging in the first cell of the notebook.

### Changed

* GaussianNB now uses the same columns as the tree models (previously 71 columns without engineered features, while other models used 77).
* All numbers are labeled: CV, validation, natural test, balanced test.
* The claim "XGBoost is best" was replaced with "highest nominal CV score, but the difference is small"; comparison against std is calculated automatically in the notebook.
* SHAP uses `.sample(2000, random_state=SEED)` from the natural test set (previously the first 2,000 rows).
* `%pip` and empty cells were removed; the file was renamed to `Modelling.ipynb`.

### Open Notes

* Target precision of 0.50 was **not met**; thresholds use max-F1 (subject to capturing at least 30 fraud cases in validation). Precision on the natural test is low.
* The CV difference among the top models is small; selecting XGBoost as the final model is a project decision, not the result of a statistical test.
* `fraud_model.joblib` does not yet include preprocessing and `add_row_features`.
* `Preprocessing.ipynb`, the preprocessing section in the README, and the preprocessing CHANGELOG were not modified.
>>>>>>> Stashed changes

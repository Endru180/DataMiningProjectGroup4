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

## Deferred to modelling (owner: modelling team)
- Feature selection via ablation (STEP 6)
- Fraud-flagging threshold
- Hyperparameter tuning: which models, search space, and time budget (e.g., RF default is too slow, > 40 min)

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

## Known issues/limitations
- All models perform only slightly better than random (1.2× to 1.5× lift), except for DT, which performs on par with random
- RF is not yet completed (terminated after running for over 40 minutes on our machine; cell commented out)
- DT took about 6 minutes on Google Colab (see table); a local run was noticeably slower

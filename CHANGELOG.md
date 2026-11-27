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
- RF is not yet completed (> 40 minutes)
- DT ran about 11 minutes
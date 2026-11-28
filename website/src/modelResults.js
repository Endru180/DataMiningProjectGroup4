// PLACEHOLDER FOR MODELLING. The modelling teammate fills this file; the website reads it automatically.
// Any value left as null shows as "pending" on the site. No other file needs to change.
//
// recall, precision, f1, auprc : final scores (for example from the held-out test set), numbers between 0 and 1
// baselineAuprc                : 5-fold CV AUPRC with default settings, from Preprocessing.ipynb (sanity check, not final)
// importance                   : null, or a list like [{ feature: 'risk_score', value: 0.31 }, ...] (top 5 to 10, any scale)

export const FRAUD_SHARE = 0.0234 // AUPRC of random guessing equals the fraud share

export const MODELS = [
  { name: 'Logistic Regression', family: 'Baseline',      recall: null, precision: null, f1: null, auprc: null, baselineAuprc: 0.0348, importance: null },
  { name: 'Naive Bayes',         family: 'Baseline',      recall: null, precision: null, f1: null, auprc: null, baselineAuprc: 0.0328, importance: null },
  { name: 'Decision Tree',       family: 'Tree model',    recall: null, precision: null, f1: null, auprc: null, baselineAuprc: 0.0234, importance: null },
  { name: 'Random Forest',       family: 'Ensemble',      recall: null, precision: null, f1: null, auprc: null, baselineAuprc: null,   importance: null },
  { name: 'XGBoost',             family: 'Boosted trees', recall: null, precision: null, f1: null, auprc: null, baselineAuprc: 0.0285, importance: null },
]

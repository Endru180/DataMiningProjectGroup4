// Model results for the website. Values come from artifacts/results_test_natural.csv and
// artifacts/results_cv.csv (Modelling.ipynb). Any value left as null shows as "pending" on the site.
//
// recall, precision, f1 : natural test set (100,000 rows, 2.336% fraud), at the threshold chosen on validation data
// auprc                 : natural test set, threshold-free
// baselineAuprc         : mean 5-fold CV AUPRC on the training data (key name kept so App.jsx needs no change)
// importance            : null, or a list like [{ feature: 'risk_score', value: 0.31 }, ...] (XGBoost only, gain importance)

export const FRAUD_SHARE = 0.0234 // AUPRC of random guessing equals the fraud share

export const MODELS = [
  { name: 'Logistic Regression', family: 'Baseline', recall: 0.2286, precision: 0.0413, f1: 0.0700, auprc: 0.0353, baselineAuprc: 0.0346, importance: null },
  { name: 'Naive Bayes', family: 'Baseline', recall: 0.3630, precision: 0.0393, f1: 0.0710, auprc: 0.0353, baselineAuprc: 0.0343, importance: null },
  { name: 'Decision Tree', family: 'Tree model', recall: 0.2128, precision: 0.0402, f1: 0.0676, auprc: 0.0330, baselineAuprc: 0.0324, importance: null },
  { name: 'Random Forest', family: 'Ensemble', recall: 0.3682, precision: 0.0404, f1: 0.0727, auprc: 0.0347, baselineAuprc: 0.0343, importance: null },
  {
    name: 'XGBoost', family: 'Boosted trees', recall: 0.3673, precision: 0.0393, f1: 0.0710, auprc: 0.0353, baselineAuprc: 0.0348, importance: [
      { feature: 'international_transaction', value: 0.2109 },
      { feature: 'risk_score', value: 0.1489 },
      { feature: 'merchant_risk_level', value: 0.0846 },
      { feature: 'daily_transaction_count', value: 0.0267 },
      { feature: 'intl_x_risk', value: 0.0168 },
    ]
  },
]
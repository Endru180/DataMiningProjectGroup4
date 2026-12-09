# Fraud Detection Showcase
React + Vite. GSAP/ScrollTrigger (word-by-word titles), Motion (card entrance + hover), Lenis (smooth scroll).

    npm install
    npm run dev      # http://localhost:5173
    npm run build    # output in dist/, deploy to GitHub Pages or Netlify

Edit the numbers and text in `src/App.jsx` (arrays at the top). Model results come from `src/modelResults.js`.

## Model results
`src/modelResults.js` holds the values shown in the Models and Feature importance sections: recall, precision, F1 and AUPRC on the natural test set (`artifacts/results_test_natural.csv`), the CV AUPRC (`artifacts/results_cv.csv`) and the XGBoost gain importance from `Modelling.ipynb`. Values left as `null` show "pending".

## Backend (Try it section)
    cd backend
    pip install -r requirements.txt   # tested on Python 3.12; numpy 2.2.6 has no wheel for 3.14
    uvicorn main:app --port 8000      # then run the site with npm run dev
`backend/team_preprocessing.py` is taken from Preprocessing.ipynb. `POST /predict` scores an uploaded CSV with the saved XGBoost pipeline in `artifacts/fraud_model.joblib` (repo root) at its validation threshold. The score is a ranking value, not a probability of fraud. Set `VITE_API_URL` if the backend is hosted elsewhere.

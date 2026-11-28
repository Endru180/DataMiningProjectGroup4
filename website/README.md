# Fraud Detection Showcase
React + Vite. GSAP/ScrollTrigger (word-by-word titles), Motion (card entrance + hover), Lenis (smooth scroll).

    npm install
    npm run dev      # http://localhost:5173
    npm run build    # output in dist/, deploy to GitHub Pages or Netlify

Edit the numbers and text in `src/App.jsx` (arrays at the top). Model results are marked "pending" until your teammates finish modeling.

## Modelling placeholder
Fill `src/modelResults.js` (recall, precision, F1, AUPRC, feature importance per model). Values left as `null` show "pending". No other file needs to change.

## Backend (Try it section)
    cd backend
    pip install -r requirements.txt
    uvicorn main:app --port 8000      # then run the site with npm run dev
`backend/team_preprocessing.py` is taken from Preprocessing.ipynb. `POST /predict` is a stub for the modelling teammate. Set `VITE_API_URL` if the backend is hosted elsewhere.

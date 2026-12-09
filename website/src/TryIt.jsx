import { useState } from 'react'

const API = import.meta.env.VITE_API_URL || 'http://localhost:8000'
const DOWN = 'Cannot reach the backend. Start it with: cd backend, then uvicorn main:app --port 8000'
const FEATS = [['hour', 'Hour of day'], ['hour_sin', 'Hour (sine)'], ['hour_cos', 'Hour (cosine)'], ['day_of_week', 'Day of week'],
  ['intl_x_risk', 'International x risk score'], ['highrisk_x_intl', 'High-risk merchant and international']]
const RECIPES = [['tree', 'Tree models (Decision Tree, Random Forest, XGBoost)'], ['linear', 'Linear (Logistic Regression)'], ['nb', 'Naive Bayes']]

export default function TryIt({ Card, Title }) {
  const [file, setFile] = useState(null), [recipe, setRecipe] = useState('tree'), [feats, setFeats] = useState([])
  const [check, setCheck] = useState(null), [res, setRes] = useState(null), [pred, setPred] = useState(null), [err, setErr] = useState(''), [busy, setBusy] = useState('')

  const form = (f, fmt = 'json') => { const d = new FormData(); d.append('file', f); d.append('recipe', recipe); d.append('features', feats.join(',')); d.append('format', fmt); return d }
  const post = async (path, body) => {
    let r
    try { r = await fetch(API + path, { method: 'POST', body }) } catch { throw new Error(DOWN) }
    if (!r.ok) { const j = await r.json().catch(() => ({})); throw new Error(j.detail || `Request failed (${r.status})`) }
    return r
  }
  const pick = async (f) => {
    setFile(f); setRes(null); setPred(null); setErr(''); setCheck(null)
    if (!f) return
    setBusy('Checking the file')
    try { setCheck(await (await post('/validate', form(f))).json()) } catch (e) { setErr(e.message) }
    setBusy('')
  }
  const sample = async () => {
    setBusy('Loading the sample'); setErr('')
    try { const r = await fetch(API + '/sample'); if (!r.ok) throw new Error(); await pick(new File([await r.blob()], 'sample.csv', { type: 'text/csv' })) }
    catch { setErr(DOWN); setBusy('') }
  }
  const run = async () => { setBusy('Preprocessing'); setErr(''); try { setRes(await (await post('/preprocess', form(file))).json()) } catch (e) { setErr(e.message) } setBusy('') }
  const predict = async () => {
    setBusy('Scoring'); setErr('')
    try { const d = new FormData(); d.append('file', file); setPred(await (await post('/predict', d)).json()) }
    catch (e) { setErr(e.message) }
    setBusy('')
  }
  const download = async () => {
    setBusy('Preparing the download')
    try { const b = await (await post('/preprocess', form(file, 'csv'))).blob(); const a = document.createElement('a'); a.href = URL.createObjectURL(b); a.download = 'preprocessed.csv'; a.click(); URL.revokeObjectURL(a.href) }
    catch (e) { setErr(e.message) }
    setBusy('')
  }
  const toggle = (k) => setFeats((f) => (f.includes(k) ? f.filter((x) => x !== k) : [...f, k]))

  return (
    <section id="try" className="wrap">
      <Title text="Try the pipeline yourself" />
      <p className="lead">Upload a CSV with the 24 input columns of the dataset, or use the sample. Preprocess shows the cleaning, row features and the recipe you pick; Predict always scores the rows with the final saved XGBoost pipeline.</p>
      <div className="grid" style={{ marginTop: 28 }}>
        <Card><h3>1. Data</h3>
          <div className="drop" onDragOver={(e) => e.preventDefault()} onDrop={(e) => { e.preventDefault(); pick(e.dataTransfer.files[0]) }}>
            Drop a CSV here (up to 5 MB and 50,000 rows)<br /><input type="file" accept=".csv" aria-label="Choose a CSV file" onChange={(e) => pick(e.target.files[0])} /></div>
          <button className="btn" onClick={sample} disabled={!!busy}>Use sample data</button>{file && <p className="cap" style={{ marginTop: 10 }}>Selected: {file.name}</p>}</Card>
        <Card i={1}><h3>2. Recipe</h3>{RECIPES.map(([k, l]) => <label className="opt" key={k}><input type="radio" name="recipe" checked={recipe === k} onChange={() => { setRecipe(k); setRes(null) }} />{l}</label>)}</Card>
        <Card i={2}><h3>3. Extra features</h3>{FEATS.map(([k, l]) => <label className="opt" key={k}><input type="checkbox" checked={feats.includes(k)} onChange={() => { toggle(k); setRes(null) }} />{l}</label>)}</Card>
      </div>
      {check && <div className="rep" aria-live="polite">
        <div className={check.ok ? '' : 'bad'}><b>{check.ok ? 'Ready' : 'Not ready'}</b>{check.ok ? 'all required columns found' : 'missing: ' + check.missing_columns.join(', ')}</div>
        <div><b>{check.rows.toLocaleString('en-US')}</b>rows, {check.columns} columns</div><div><b>{check.missing_values}</b>missing values</div><div><b>{check.duplicates}</b>duplicate rows</div>
        {check.fraud_share != null && <div><b>{(check.fraud_share * 100).toFixed(2)}%</b>fraud share</div>}</div>}
      <div className="actions">
        <button className="btn primary" disabled={!file || !check?.ok || !!busy} onClick={run}>Preprocess</button>
        <button className="btn primary" disabled={!file || !check?.ok || !!busy} onClick={predict}>Predict</button>
        <button className="btn" disabled={!res || !!busy} onClick={download}>Download CSV</button>
        {busy && <span className="cap" role="status">{busy}...</span>}</div>
      {err && <p className="err" role="alert">{err}</p>}
      {res && <div aria-live="polite"><ol className="steps done" style={{ marginTop: 18 }}>{res.steps.map((x) => <li key={x}>{x}</li>)}</ol>
        <p className="cap" style={{ marginTop: 12 }}>Result: {res.shape[0].toLocaleString('en-US')} rows, {res.shape[1]} columns. The recipe was fitted on the uploaded rows. First 8 rows:</p>
        <div className="tbl" data-lenis-prevent><table><thead><tr>{res.columns.map((c) => <th key={c}>{c}</th>)}</tr></thead>
          <tbody>{res.preview.map((row, i) => <tr key={i}>{row.map((v, j) => <td key={j}>{v}</td>)}</tr>)}</tbody></table></div></div>}
      {pred && <div aria-live="polite" style={{ marginTop: 18 }}>
        <p className="cap">Scored {pred.rows.toLocaleString('en-US')} rows with the saved XGBoost model. Flagged {pred.flagged.toLocaleString('en-US')} ({(100 * pred.flagged / pred.rows).toFixed(1)}%) at threshold {pred.threshold}.
          {pred.actual_fraud != null && ` The file has ${pred.actual_fraud} actual frauds; ${pred.fraud_caught} were flagged, along with ${pred.flagged - pred.fraud_caught} legitimate transactions (false alarms).`}</p>
        <div className="tbl" data-lenis-prevent><table><thead><tr><th>Row</th><th>Model score</th><th>Flagged</th></tr></thead>
          <tbody>{pred.preview.map((r) => <tr key={r.row}><td>{r.row}</td><td>{r.probability}</td><td>{r.flag ? 'yes' : 'no'}</td></tr>)}</tbody></table></div>
        <p className="cap" style={{ marginTop: 10 }}>The score is a ranking value, not the chance of fraud: the model is trained with class weights. At this threshold precision is about 4%, so most flagged transactions are false alarms. Showing the first 20 rows.</p></div>}
    </section>
  )
}

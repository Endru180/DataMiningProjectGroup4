import { useEffect, useRef, useState } from "react";
import { motion, useReducedMotion, useInView, animate } from "motion/react";
import gsap from "gsap";
import { ScrollTrigger } from "gsap/ScrollTrigger";
import { useGSAP } from "@gsap/react";
import Lenis from "lenis";
import { MODELS, FRAUD_SHARE } from "./modelResults.js";
import TryIt from "./TryIt.jsx";
gsap.registerPlugin(ScrollTrigger, useGSAP);

const reduced = () =>
  window.matchMedia("(prefers-reduced-motion: reduce)").matches;
const FRAUD_DOTS = new Set([
  18, 57, 96, 131, 170, 209, 243, 288, 326, 371, 418, 462,
]);

/* Lenis smooth scroll, kept in step with GSAP's ticker so ScrollTrigger stays accurate */
function useSmoothScroll() {
  useEffect(() => {
    if (reduced()) return;
    const lenis = new Lenis({ anchors: true });
    lenis.on("scroll", ScrollTrigger.update);
    const tick = (t) => lenis.raf(t * 1000);
    gsap.ticker.add(tick);
    gsap.ticker.lagSmoothing(0);
    return () => {
      gsap.ticker.remove(tick);
      lenis.destroy();
    };
  }, []);
}

/* GSAP + ScrollTrigger: each word of a title rises into view as it is scrolled to */
function Title({ text, as: Tag = "h2" }) {
  const ref = useRef(null);
  useGSAP(
    () => {
      if (reduced()) return;
      gsap.fromTo(
        ref.current.querySelectorAll(".w > span"),
        { yPercent: 115 },
        {
          yPercent: 0,
          duration: 0.85,
          ease: "power3.out",
          stagger: 0.07,
          scrollTrigger: { trigger: ref.current, start: "top 88%", once: true },
        },
      );
    },
    { scope: ref },
  );
  return (
    <Tag ref={ref} className="title" aria-label={text}>
      {text.split(" ").map((w, i) => (
        <span key={i}>
          <span className="w" aria-hidden="true">
            <span>{w}</span>
          </span>{" "}
        </span>
      ))}
    </Tag>
  );
}

/* Motion: card entrance on scroll, lift on hover */
function Card({ children, i = 0 }) {
  const r = useReducedMotion();
  return (
    <motion.div
      className="card"
      initial={r ? false : { opacity: 0, y: 28 }}
      whileInView={{ opacity: 1, y: 0 }}
      viewport={{ once: true, margin: "-40px" }}
      transition={{
        duration: 0.6,
        delay: (i % 3) * 0.08,
        ease: [0.22, 1, 0.36, 1],
      }}
      whileHover={
        r ? undefined : { y: -6, transition: { duration: 0.2, delay: 0 } }
      }
    >
      {children}
    </motion.div>
  );
}

function Count({ to, dec = 0, suffix = "" }) {
  const ref = useRef(null),
    seen = useInView(ref, { once: true }),
    [n, setN] = useState(reduced() ? to : 0);
  useEffect(() => {
    if (seen && !reduced()) {
      const a = animate(0, to, {
        duration: 1.4,
        ease: "easeOut",
        onUpdate: setN,
      });
      return () => a.stop();
    }
  }, [seen, to]);
  return (
    <span ref={ref}>
      {n.toLocaleString("en-US", {
        minimumFractionDigits: dec,
        maximumFractionDigits: dec,
      })}
      {suffix}
    </span>
  );
}

function Bar({ label, v, hi, max = 4.5 }) {
  const r = useReducedMotion(),
    w = `${(v / max) * 100}%`;
  return (
    <div className="bar">
      <span>{label}</span>
      <div className="track">
        <motion.i
          className={hi ? "hi" : ""}
          initial={{ width: r ? w : 0 }}
          whileInView={{ width: w }}
          viewport={{ once: true }}
          transition={{ duration: 1, ease: "easeOut" }}
        />
        <b
          style={{ left: `${(2.34 / max) * 100}%` }}
          title="Overall fraud rate 2.34%"
        />
      </div>
      <em>{v.toFixed(2)}%</em>
    </div>
  );
}

const skew = [
  ["transaction_amount", 5.91],
  ["distance_from_home", 2.0],
  ["previous_transaction_gap", 1.99],
  ["risk_score", 1.25],
  ["daily_transaction_count", 0.003],
  ["monthly_spend", 0.0005],
  ["customer_age", -0.001],
  ["account_tenure_years", -0.004],
];
const outliers = [
  ["transaction_amount", "38,769", "2.39%"],
  ["distance_from_home", "24,192", "2.43%"],
  ["previous_transaction_gap", "24,010", "2.34%"],
  ["risk_score", "11,005", "4.92%"],
];
const flat = [
  ["Merchant category (10)", "2.23 to 2.48%"],
  ["Transaction type (3)", "2.31 to 2.36%"],
  ["Payment method (3)", "2.32 to 2.36%"],
  ["Device type (3)", "2.30 to 2.36%"],
  ["Card type (3)", "2.32 to 2.36%"],
  ["City (21)", "2.14 to 2.55%"],
  ["Hour of day (24)", "2.13 to 2.66%"],
];
const steps = [
  "Load the 25-column file and check types, duplicates and missing values (none found).",
  "Clean and recode: risk level Low, Medium, High = 1, 2, 3. transaction_status is not used, because it is only known after the authorization decision.",
  "Build row-wise features that cannot leak across the split.",
  "Split 80/20, stratified on is_fraud, with seed 42.",
  "Fit encoders on the training part only, then apply them to the test part.",
  "Verify: same columns in train and test, no IDs, no missing or infinite values.",
  "Save the untransformed split so every model refits its own preprocessing inside each CV fold.",
];
const decisions = [
  [
    "Keep outliers",
    "Risk-score outliers are 4.92% fraud and hold 4.63% of all fraud.",
    0,
  ],
  [
    "Drop transaction and customer IDs",
    "They identify rows and describe no behavior.",
    0,
  ],
  [
    "Add hour and weekday features",
    "Fraud rate is flat across hours (2.13 to 2.66%) and weekdays, so they were tested in an ablation. They are kept in the final model, but no engineered feature improved CV PR-AUC.",
    0,
  ],
  [
    "Add high-risk merchant and international flag",
    "Fraud rate 5.01% when set, 2.30% when not.",
    0,
  ],
  ["One-hot encode nominal columns", "No natural order between categories.", 0],
  [
    "Class weights for imbalance",
    "Keeps the data unchanged. Logistic Regression, Decision Tree and Random Forest use balanced class weights, XGBoost uses scale_pos_weight, and Naive Bayes has none.",
    0,
  ],
  [
    "Log transform and scaling for Logistic Regression and Naive Bayes",
    "Skewed columns (amount, distance, previous gap, risk score) get log1p and scaling for Logistic Regression and Naive Bayes. Tree models use the raw values.",
    0,
  ],
];
const fmt = (v, d = 3) => (v == null ? "pending" : v.toFixed(d));
const METRICS = [
  ["recall", "Recall"],
  ["precision", "Precision"],
  ["f1", "F1"],
  ["auprc", "AUPRC"],
];

export default function App() {
  useSmoothScroll();
  const hero = useRef(null);
  useGSAP(
    () => {
      if (reduced()) return;
      gsap.from(".dot", {
        scale: 0,
        opacity: 0,
        duration: 0.5,
        ease: "back.out(2)",
        stagger: { each: 0.0025, from: "random" },
        delay: 0.3,
      });
      gsap.fromTo(
        ".dot.f",
        { scale: 1 },
        {
          scale: 1.9,
          duration: 0.45,
          yoyo: true,
          repeat: 1,
          ease: "power2.inOut",
          stagger: 0.12,
          delay: 1.9,
        },
      );
    },
    { scope: hero },
  );

  return (
    <>
      <nav>
        <div className="wrap">
          <b>Fraud Detection</b>
          {["data", "eda", "prep", "try", "models", "limits"].map((id, i) => (
            <a key={id} href={"#" + id}>
              {
                [
                  "Dataset",
                  "EDA",
                  "Preprocessing",
                  "Try it",
                  "Models",
                  "Limits",
                ][i]
              }
            </a>
          ))}
        </div>
      </nav>
      <main>
        <section className="hero wrap" ref={hero}>
          <Title
            as="h1"
            text="Finding the 2 in every 100 transactions that are fraud"
          />
          <p className="lead">
            A comparison of five machine learning models on 500,000 synthetic
            credit card transactions, where fraud is rare and the clues are
            faint.
          </p>
          <div
            className="dots"
            role="img"
            aria-label="500 dots, 12 of them highlighted to show the 2.34 percent fraud rate"
          >
            {Array.from({ length: 500 }, (_, i) => (
              <i key={i} className={"dot" + (FRAUD_DOTS.has(i) ? " f" : "")} />
            ))}
          </div>
          <p className="cap">
            <b>12 highlighted</b> out of 500 shows the real fraud share of
            2.34%.
          </p>
          <div className="stats" style={{ marginTop: 40 }}>
            {[
              [500000, 0, "", "transactions"],
              [25, 0, "", "columns"],
              [11680, 0, "", "fraud cases"],
              [2.34, 2, "%", "fraud share"],
            ].map(([to, d, s, l], i) => (
              <Card key={l} i={i}>
                <div className="num">
                  <Count to={to} dec={d} suffix={s} />
                </div>
                <p>{l}</p>
              </Card>
            ))}
          </div>
        </section>

        <section id="data" className="wrap">
          <Title text="A dataset with named, readable features" />
          <p className="lead">
            Kaggle's Credit Card Fraud Detection (500K Transactions), Apache 2.0
            licence, synthetic, no personal data. Unlike PCA-masked fraud data,
            every column has a meaning.
          </p>
          <div className="grid" style={{ marginTop: 28 }}>
            {[
              [
                "Transaction",
                "Amount, type, status, merchant category, merchant risk level.",
              ],
              [
                "Context",
                "Payment method, device, operating system, browser, card type, city, country.",
              ],
              [
                "Behavior",
                "Distance from home, gap since the last transaction, daily count, monthly spend, risk score.",
              ],
              ["Customer", "Age and account tenure."],
            ].map(([h, p], i) => (
              <Card key={h} i={i}>
                <h3>{h}</h3>
                <p>{p}</p>
              </Card>
            ))}
          </div>
        </section>

        <section id="eda" className="wrap">
          <Title text="Only three clues stand out" />
          <p className="lead">
            The red line marks the overall fraud rate of 2.34%. Most bars below
            sit close to it.
          </p>
          <div className="sub">Fraud rate where the signal is</div>
          <Bar label="Domestic transaction" v={2.05} />
          <Bar label="International transaction" v={3.96} hi />
          <Bar label="Merchant risk: Low" v={2.17} />
          <Bar label="Merchant risk: Medium" v={2.2} />
          <Bar label="Merchant risk: High" v={3.76} hi />
          <Bar label="Risk score 35 or below" v={1.85} />
          <Bar label="Risk score above 35" v={3.79} hi />
          <div className="sub">Where there is almost none</div>
          <div className="grid">
            {flat.map(([k, v], i) => (
              <Card key={k} i={i}>
                <h3>{k}</h3>
                <p>Fraud rate across categories: {v}</p>
              </Card>
            ))}
          </div>
          <div className="sub">Skewness and outliers</div>
          <div className="grid">
            <Card>
              <h3>Skewness</h3>
              <p>Only four of eight numeric columns are skewed.</p>
              <table>
                <tbody>
                  {skew.map(([k, v]) => (
                    <tr key={k}>
                      <td>{k}</td>
                      <td>{v}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </Card>
            <Card i={1}>
              <h3>Outliers (IQR rule)</h3>
              <p>Rows beyond the IQR limits, and the fraud rate among them.</p>
              <table>
                <thead>
                  <tr>
                    <th>Column</th>
                    <th>Rows</th>
                    <th>Fraud</th>
                  </tr>
                </thead>
                <tbody>
                  {outliers.map(([k, a, b]) => (
                    <tr key={k}>
                      <td>{k}</td>
                      <td>{a}</td>
                      <td>{b}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </Card>
          </div>
          <div className="sub">Welch's t-test (fraud vs not fraud)</div>
          <div className="grid">
            <Card>
              <h3>Significant</h3>
              <p>
                transaction_amount, distance_from_home, daily_transaction_count,
                risk_score
              </p>
            </Card>
            <Card i={1}>
              <h3>Not significant</h3>
              <p>
                monthly_spend, previous_transaction_gap, customer_age,
                account_tenure_years
              </p>
            </Card>
          </div>
        </section>

        <section id="prep" className="wrap">
          <Title text="Preprocessing without leaking the test set" />
          <p className="lead">
            Everything that learns from data is fit on the training part only.
          </p>
          <ol className="steps" style={{ marginTop: 24 }}>
            {steps.map((s) => (
              <li key={s}>{s}</li>
            ))}
          </ol>
          <div className="sub">Decision log</div>
          <div className="grid">
            {decisions.map(([h, p, o], i) => (
              <Card key={h} i={i}>
                <h3>
                  {h}
                  <span className={"tag" + (o ? " open" : "")}>
                    {o ? "Open" : "Decided"}
                  </span>
                </h3>
                <p>{p}</p>
              </Card>
            ))}
          </div>
        </section>

        <TryIt Card={Card} Title={Title} />

        <section id="models" className="wrap">
          <Title text="Five models, one fair comparison" />
          <p className="lead">
            Same split, same 5-fold stratified cross-validation, class weights where the model supports them. Accuracy is not used: guessing "not fraud" every
            time already scores 97.66%.
          </p>
          <div className="grid" style={{ marginTop: 28 }}>
            {MODELS.map((m, i) => (
              <Card key={m.name} i={i}>
                <h3>{m.name}</h3>
                <p>{m.family}</p>
                <div className="pending">
                  {METRICS.map(([k, l]) => (
                    <span key={k}>
                      {l}: {fmt(m[k], k === "auprc" ? 4 : 3)}
                    </span>
                  ))}
                </div>
              </Card>
            ))}
          </div>
          <div className="sub">Comparison</div>
          <table>
            <thead>
              <tr>
                <th>Model</th>
                {METRICS.map(([, l]) => (
                  <th key={l}>{l}</th>
                ))}
                <th>CV AUPRC</th>
              </tr>
            </thead>
            <tbody>
              {MODELS.map((m) => (
                <tr key={m.name}>
                  <td>{m.name}</td>
                  {METRICS.map(([k]) => (
                    <td key={k}>{fmt(m[k], k === "auprc" ? 4 : 3)}</td>
                  ))}
                  <td>{fmt(m.baselineAuprc, 4)}</td>
                </tr>
              ))}
            </tbody>
          </table>
          <p className="cap" style={{ marginTop: 10 }}>
            Recall, precision, F1 and AUPRC are measured on the natural test set. CV AUPRC is the
            5-fold cross-validation mean on training data. Random guessing scores {FRAUD_SHARE}.
            XGBoost is the model used in Try it: it has the highest mean CV AUPRC, but Logistic Regression, Random Forest and Naive Bayes are within one standard deviation, 
            so the choice is a project decision, not the result of a statistical test.
          </p>
          <div className="sub">Feature importance</div>
          <div className="grid">
            {MODELS.map((m, i) => {
              const mx = m.importance
                ? Math.max(...m.importance.map((d) => d.value))
                : 1;
              return (
                <Card key={m.name} i={i}>
                  <h3>{m.name}</h3>
                  {m.importance ? (
                    m.importance.map((d) => (
                      <div className="imp" key={d.feature}>
                        <span>{d.feature}</span>
                        <i style={{ width: `${(d.value / mx) * 100}%` }} />
                      </div>
                    ))
                  ) : (
                    <p>Not computed for this model.</p>
                  )}
                </Card>
              );
            })}
          </div>
          <p className="cap" style={{ marginTop: 10 }}>
            Gain importance of the final XGBoost model. SHAP (2,000 test rows) ranks risk_score first by a wide margin, then daily_transaction_count, account_tenure_years and customer_age, with international_transaction 9th, so the two rankings disagree. Importance shows what the model uses, not what causes fraud.
          </p>
        </section>

        <section id="limits" className="wrap">
          <Title text="What these results cannot claim" />
          <div className="grid" style={{ marginTop: 28 }}>
            {[
              [
                "Synthetic data",
                "The transactions are generated, so findings may not carry over to real card data.",
              ],
              [
                "Weak signal",
                "On the held-out test set all five models reach an AUPRC of 0.033 to 0.035, about 1.4 to 1.5 times the 0.0234 baseline. At the chosen threshold precision is about 4%, so most flags are false alarms.",
              ],
              [
                "Risk score origin",
                "risk_score is described as a fraud risk indicator. If it was generated from the fraud label, part of its strength is leakage.",
              ],
              [
                "Scope",
                "Customer drift and verification delay are left out on purpose.",
              ],
            ].map(([h, p], i) => (
              <Card key={h} i={i}>
                <h3>{h}</h3>
                <p>{p}</p>
              </Card>
            ))}
          </div>
        </section>
      </main>
      <footer className="wrap">
        <p>
          <a href="https://www.kaggle.com/datasets/kuldeepjangra/credit-card-fraud-detection-500k-transactions">
            Dataset on Kaggle
          </a>
        </p>
        <p>
          Data Mining (COMP6140001), Bina Nusantara University. Group 4: Jolin
          Avelina, Andrew Frederick Iskandar, Arnaldo Setiawan, Artemius Jayden
          Leander, Nataniel Valen Andriko.
        </p>
      </footer>
    </>
  );
}

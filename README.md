1. This notebook aims to assess data quality—for instance, verifying whether the CSV file contains the expected data—as well as to perform data cleaning and standardization (strict mapping). It also covers splitting the data (80:20), developing feature engineering functions that can be readily utilized for ablation studies during the **modeling** phase, and creating specific preprocessing recipes for each model, given that different models have distinct requirements (e.g., tree-based models do not require scaling, whereas linear models do). The notebook also tests these preprocessing recipes, sets up cross-validation (CV) and the models (along with their respective weights), and integrates the pipeline with the models for a sanity-check baseline and the result: our models are **not much smarter than random guessing**. 
2. To run it, place this preprocessing file in the same folder as the CSV file (if you don't have it yet, download it first from Kaggle user kuldeepjangra, synthetic data, 500,000 rows). Run All and the RF cell have been intentionally commented out because the run duration was already exceeding 40 minutes.
3. The output of this preprocessing step is ready for direct use in modeling: `X_tr`, `X_te`, `y_tr`, `y_te`, `CV`, three recipes, the model along with its weights, and `add_row_features`.
4. Recipe usage per model:
   - The `tree_processor` recipe is used by: DT, XGB, and RF (RF cell not yet complete)
   - The `linear_processor` recipe is used by: LR
   - The `nb_processor` recipe is used by: NB

   **Note:** The only difference between `linear_processor` and `nb_processor` lies in the format of their output; the underlying process is exactly the same.

Versions:
pandas 3.0.3
sklearn 1.9.0
xgboost 3.4.1

See [CHANGELOG.md](CHANGELOG.md) for decisions, evidence, and open items.

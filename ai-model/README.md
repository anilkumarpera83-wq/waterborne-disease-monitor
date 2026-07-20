# HydroWatch AI service

This Flask service turns water-quality and recent-surveillance readings into an
operational disease-risk estimate. It is an early-warning aid, not a clinical
diagnostic system.

## Run locally

```powershell
cd ai-model
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python train.py
python app.py
```

The service listens on `http://localhost:5000`. Retrain it after replacing
`dataset.csv` with locally approved, labelled data.

## API contract

`POST /predict` accepts either the feature object directly or under a
`features` property. All fields are required.

```json
{
  "ph": 6.3,
  "turbidity": 11.5,
  "tds": 780,
  "residual_chlorine": 0.12,
  "temperature_c": 31,
  "rainfall_mm": 128,
  "reported_cases_7d": 14,
  "population_density": 2100
}
```

The response contains the backend-facing fields `riskScore` (0–100),
`riskLevel` (`LOW`, `MODERATE`, `HIGH`, or `CRITICAL`), and
`recommendations`, plus `predictedCases`, model metadata, and the normalized
feature values. `GET /health` is suitable for Docker health checks.

`POST /predict/batch` accepts `{ "records": [ ... ] }` with up to 100 input
objects.

## Model artifacts

`train.py` writes `model.pkl`, `scaler.pkl`, and `model-metadata.json`. Those
files are intentionally excluded from version control because they are
generated, environment-specific artifacts. The Docker image trains from the
included representative dataset during its build.

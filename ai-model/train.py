"""Train the HydroWatch water-borne disease risk classifier.

The generated model and scaler are deliberately kept as separate artifacts so
the Java backend can deploy the Python service independently of retraining.
"""

from __future__ import annotations

import argparse
import json
from datetime import UTC, datetime
from pathlib import Path

import joblib
import pandas as pd
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score, roc_auc_score
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler


FEATURE_COLUMNS = [
    "ph",
    "turbidity",
    "tds",
    "residual_chlorine",
    "temperature_c",
    "rainfall_mm",
    "reported_cases_7d",
    "population_density",
]
TARGET_COLUMN = "risk_label"
MODEL_VERSION = "hydrowatch-risk-v1"


def _load_dataset(data_path: Path) -> tuple[pd.DataFrame, pd.Series]:
    """Load and validate a labelled CSV dataset."""
    if not data_path.exists():
        raise FileNotFoundError(f"Dataset not found: {data_path}")

    dataset = pd.read_csv(data_path)
    required = [*FEATURE_COLUMNS, TARGET_COLUMN]
    missing = [column for column in required if column not in dataset.columns]
    if missing:
        raise ValueError(f"Dataset is missing required columns: {', '.join(missing)}")

    features = dataset[FEATURE_COLUMNS].apply(pd.to_numeric, errors="coerce")
    target = pd.to_numeric(dataset[TARGET_COLUMN], errors="coerce")
    valid_rows = features.notna().all(axis=1) & target.notna()
    features = features.loc[valid_rows]
    target = target.loc[valid_rows].astype(int)

    if len(features) < 12:
        raise ValueError("At least 12 valid labelled rows are required for training")
    if target.nunique() < 2:
        raise ValueError("Training data must contain both low-risk (0) and high-risk (1) rows")
    if not target.isin([0, 1]).all():
        raise ValueError("risk_label must contain only 0 (low) or 1 (high)")

    return features, target


def train(data_path: Path, model_path: Path, scaler_path: Path) -> dict[str, object]:
    """Train, evaluate, and persist the model artifacts."""
    features, target = _load_dataset(data_path)
    x_train, x_test, y_train, y_test = train_test_split(
        features,
        target,
        test_size=0.25,
        random_state=42,
        stratify=target,
    )

    scaler = StandardScaler()
    x_train_scaled = scaler.fit_transform(x_train)
    x_test_scaled = scaler.transform(x_test)

    model = LogisticRegression(
        max_iter=2000,
        class_weight="balanced",
        random_state=42,
    )
    model.fit(x_train_scaled, y_train)

    probabilities = model.predict_proba(x_test_scaled)[:, 1]
    predictions = model.predict(x_test_scaled)
    metrics: dict[str, object] = {
        "accuracy": round(float(accuracy_score(y_test, predictions)), 4),
        "rocAuc": round(float(roc_auc_score(y_test, probabilities)), 4),
        "trainingRows": int(len(features)),
        "positiveRows": int(target.sum()),
        "featureColumns": FEATURE_COLUMNS,
        "modelVersion": MODEL_VERSION,
        "trainedAt": datetime.now(UTC).isoformat(),
    }

    model_path.parent.mkdir(parents=True, exist_ok=True)
    scaler_path.parent.mkdir(parents=True, exist_ok=True)
    joblib.dump(model, model_path)
    joblib.dump(scaler, scaler_path)
    metadata_path = model_path.with_name("model-metadata.json")
    metadata_path.write_text(json.dumps(metrics, indent=2) + "\n", encoding="utf-8")
    return metrics


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Train the HydroWatch risk model")
    parser.add_argument("--data", default="dataset.csv", help="Labelled training CSV")
    parser.add_argument("--model", default="model.pkl", help="Output model path")
    parser.add_argument("--scaler", default="scaler.pkl", help="Output scaler path")
    return parser.parse_args()


if __name__ == "__main__":
    args = parse_args()
    result = train(Path(args.data), Path(args.model), Path(args.scaler))
    print(json.dumps(result, indent=2))

"""Prediction and input-validation helpers for the HydroWatch AI service."""

from __future__ import annotations

import json
import math
from pathlib import Path
from typing import Any

import joblib

from train import FEATURE_COLUMNS, MODEL_VERSION


class PredictionInputError(ValueError):
    """Raised when a prediction payload cannot be safely interpreted."""


class ModelUnavailableError(RuntimeError):
    """Raised when trained model artifacts are not available."""


FEATURE_RANGES: dict[str, tuple[float, float]] = {
    "ph": (0.0, 14.0),
    "turbidity": (0.0, 2_000.0),
    "tds": (0.0, 50_000.0),
    "residual_chlorine": (0.0, 100.0),
    "temperature_c": (-10.0, 70.0),
    "rainfall_mm": (0.0, 2_000.0),
    "reported_cases_7d": (0.0, 1_000_000.0),
    "population_density": (0.0, 1_000_000.0),
}


def _as_number(value: Any, field_name: str) -> float:
    if isinstance(value, bool) or value is None:
        raise PredictionInputError(f"'{field_name}' must be a finite number")
    try:
        number = float(value)
    except (TypeError, ValueError) as exc:
        raise PredictionInputError(f"'{field_name}' must be a finite number") from exc
    if not math.isfinite(number):
        raise PredictionInputError(f"'{field_name}' must be a finite number")
    minimum, maximum = FEATURE_RANGES[field_name]
    if not minimum <= number <= maximum:
        raise PredictionInputError(
            f"'{field_name}' must be between {minimum:g} and {maximum:g}"
        )
    return number


def normalize_features(payload: dict[str, Any]) -> dict[str, float]:
    """Accept a direct feature object or an object containing ``features``."""
    candidate = payload.get("features", payload)
    if not isinstance(candidate, dict):
        raise PredictionInputError("'features' must be a JSON object")
    missing = [name for name in FEATURE_COLUMNS if name not in candidate]
    if missing:
        raise PredictionInputError(f"Missing required feature(s): {', '.join(missing)}")
    return {name: _as_number(candidate[name], name) for name in FEATURE_COLUMNS}


class HydroRiskPredictor:
    """Small wrapper around the persisted scikit-learn classifier."""

    def __init__(self, model_path: str | Path, scaler_path: str | Path) -> None:
        self.model_path = Path(model_path)
        self.scaler_path = Path(scaler_path)
        self.model: Any | None = None
        self.scaler: Any | None = None
        self.metadata: dict[str, Any] = {}

    def load(self) -> None:
        if not self.model_path.exists() or not self.scaler_path.exists():
            raise ModelUnavailableError(
                "Model artifacts are missing. Run 'python train.py' before serving predictions."
            )
        self.model = joblib.load(self.model_path)
        self.scaler = joblib.load(self.scaler_path)
        metadata_path = self.model_path.with_name("model-metadata.json")
        if metadata_path.exists():
            try:
                self.metadata = json.loads(metadata_path.read_text(encoding="utf-8"))
            except json.JSONDecodeError:
                self.metadata = {}

    @property
    def is_loaded(self) -> bool:
        return self.model is not None and self.scaler is not None

    @property
    def model_version(self) -> str:
        return str(self.metadata.get("modelVersion", MODEL_VERSION))

    def predict(self, payload: dict[str, Any]) -> dict[str, Any]:
        if not self.is_loaded:
            self.load()
        assert self.model is not None and self.scaler is not None

        features = normalize_features(payload)
        ordered_values = [[features[name] for name in FEATURE_COLUMNS]]
        scaled_values = self.scaler.transform(ordered_values)
        probability = float(self.model.predict_proba(scaled_values)[0][1])
        risk_score = round(probability * 100, 2)
        risk_level = _risk_level(risk_score)

        # An operational planning estimate, not a separate clinical diagnosis.
        expected_cases = round(
            features["reported_cases_7d"] * (0.55 + probability)
            + (features["population_density"] / 10_000) * probability
        )

        return {
            "riskScore": risk_score,
            "riskLevel": risk_level,
            "predictedCases": max(0, int(expected_cases)),
            "recommendations": _recommendations(features, risk_level),
            "modelVersion": self.model_version,
            "featuresUsed": features,
        }


def _risk_level(risk_score: float) -> str:
    if risk_score >= 75:
        return "CRITICAL"
    if risk_score >= 50:
        return "HIGH"
    if risk_score >= 25:
        return "MODERATE"
    return "LOW"


def _recommendations(features: dict[str, float], risk_level: str) -> list[str]:
    recommendations: list[str] = []
    if features["turbidity"] > 5:
        recommendations.append("Investigate the water source and improve filtration; turbidity exceeds 5 NTU.")
    if features["tds"] > 500:
        recommendations.append("Test dissolved solids and provide an alternative source where TDS exceeds 500 mg/L.")
    if not 6.5 <= features["ph"] <= 8.5:
        recommendations.append("Retest pH and correct treatment because the reading is outside the 6.5–8.5 range.")
    if features["residual_chlorine"] < 0.2:
        recommendations.append("Check chlorination immediately; residual chlorine is below 0.2 mg/L.")
    elif features["residual_chlorine"] > 0.5:
        recommendations.append("Review chlorination dosage; residual chlorine is above the normal operating range.")
    if features["reported_cases_7d"] >= 10:
        recommendations.append("Increase community surveillance and notify the local health team about the recent case count.")
    if features["rainfall_mm"] >= 100:
        recommendations.append("Inspect drainage and protect water points after heavy rainfall.")
    if risk_level in {"HIGH", "CRITICAL"}:
        recommendations.append("Issue a targeted safe-water advisory and arrange confirmatory laboratory testing.")
    if not recommendations:
        recommendations.append("Maintain routine water-quality sampling and weekly disease surveillance.")
    return recommendations

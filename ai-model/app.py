"""Flask HTTP service for HydroWatch risk predictions."""

from __future__ import annotations

import logging
import os
from pathlib import Path
from typing import Any

from flask import Flask, jsonify, request
from flask_cors import CORS

from predict import HydroRiskPredictor, ModelUnavailableError, PredictionInputError


BASE_DIR = Path(__file__).resolve().parent


def create_app() -> Flask:
    app = Flask(__name__)
    CORS(app, resources={r"/*": {"origins": os.getenv("CORS_ORIGINS", "*")}})
    app.config["MAX_CONTENT_LENGTH"] = 256 * 1024

    predictor = HydroRiskPredictor(
        os.getenv("MODEL_PATH", str(BASE_DIR / "model.pkl")),
        os.getenv("SCALER_PATH", str(BASE_DIR / "scaler.pkl")),
    )
    app.extensions["hydrowatch_predictor"] = predictor

    @app.get("/")
    def index() -> tuple[Any, int]:
        return jsonify({"service": "hydrowatch-ai", "status": "ok", "health": "/health"}), 200

    @app.get("/health")
    def health() -> tuple[Any, int]:
        try:
            if not predictor.is_loaded:
                predictor.load()
            return jsonify(
                {
                    "status": "UP",
                    "modelLoaded": True,
                    "modelVersion": predictor.model_version,
                }
            ), 200
        except ModelUnavailableError as exc:
            return jsonify({"status": "DOWN", "modelLoaded": False, "error": str(exc)}), 503

    @app.post("/predict")
    def predict() -> tuple[Any, int]:
        payload = request.get_json(silent=True)
        if not isinstance(payload, dict):
            return _error("Request body must be a JSON object", 400)
        try:
            return jsonify(predictor.predict(payload)), 200
        except PredictionInputError as exc:
            return _error(str(exc), 400)
        except ModelUnavailableError as exc:
            return _error(str(exc), 503)
        except Exception:  # pragma: no cover - preserve operational details in logs only
            app.logger.exception("Unexpected prediction failure")
            return _error("Prediction service failed unexpectedly", 500)

    @app.post("/predict/batch")
    def predict_batch() -> tuple[Any, int]:
        payload = request.get_json(silent=True)
        records = payload.get("records") if isinstance(payload, dict) else None
        if not isinstance(records, list):
            return _error("Request body must contain a 'records' array", 400)
        if not records or len(records) > 100:
            return _error("'records' must contain between 1 and 100 items", 400)
        try:
            predictions = [predictor.predict(record) for record in records]
            return jsonify({"predictions": predictions, "count": len(predictions)}), 200
        except PredictionInputError as exc:
            return _error(str(exc), 400)
        except ModelUnavailableError as exc:
            return _error(str(exc), 503)

    return app


def _error(message: str, status: int) -> tuple[Any, int]:
    return jsonify({"error": message, "status": status}), status


app = create_app()


if __name__ == "__main__":
    logging.basicConfig(level=os.getenv("LOG_LEVEL", "INFO"))
    app.run(host="0.0.0.0", port=int(os.getenv("PORT", "5000")), debug=False)

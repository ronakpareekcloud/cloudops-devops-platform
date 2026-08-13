import os
from datetime import UTC, datetime

from fastapi import FastAPI

APP_VERSION = os.getenv("APP_VERSION", "dev")
APP_ENV = os.getenv("APP_ENV", "development")
app = FastAPI(title="CloudOps Platform API", version=APP_VERSION)

@app.get("/")
def root() -> dict[str, str]:
    return {"service": "cloudops-api", "environment": APP_ENV, "version": APP_VERSION}

@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "healthy", "timestamp": datetime.now(UTC).isoformat()}

@app.get("/ready")
def ready() -> dict[str, str]:
    return {"status": "ready", "environment": APP_ENV}

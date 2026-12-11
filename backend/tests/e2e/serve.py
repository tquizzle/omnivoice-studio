"""Run the app on a fixed port with the model load stubbed out, for browser tests."""

import os
import sys
import tempfile

BACKEND_DIR = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, BACKEND_DIR)

os.environ.setdefault("DATA_DIR", tempfile.mkdtemp(prefix="omnivoice-e2e-"))

import uvicorn  # noqa: E402

from app.model_manager import model_manager  # noqa: E402

model_manager.load = lambda: None

from app.main import app  # noqa: E402

if __name__ == "__main__":
    uvicorn.run(app, host="127.0.0.1", port=int(os.environ.get("PORT", "8001")), log_level="warning")

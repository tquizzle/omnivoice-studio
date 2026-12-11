"""Shared test setup.

The app loads a multi-gigabyte model at startup. The harness tests the HTTP
surface and the rendered page, so the model load is stubbed out everywhere.
"""

import os
import tempfile

# config.py reads DATA_DIR at import time, so point it at a scratch directory
# before anything imports the app.
os.environ["DATA_DIR"] = tempfile.mkdtemp(prefix="omnivoice-test-")

import pytest  # noqa: E402

from app.model_manager import model_manager  # noqa: E402


@pytest.fixture(autouse=True)
def no_model_load(monkeypatch):
    monkeypatch.setattr(model_manager, "load", lambda: None)
    yield

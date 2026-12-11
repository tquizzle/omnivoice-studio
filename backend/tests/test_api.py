"""HTTP-level smoke tests for the FastAPI app. No model, no browser."""

from fastapi.testclient import TestClient

from app.main import app


def test_openapi_schema_lists_core_routes():
    with TestClient(app) as client:
        r = client.get("/openapi.json")
    assert r.status_code == 200
    paths = r.json()["paths"]
    assert "/api/generate" in paths
    assert "/api/voices" in paths
    assert "/api/history" in paths


def test_frontend_index_is_served():
    with TestClient(app) as client:
        r = client.get("/")
    assert r.status_code == 200
    assert "OmniVoice" in r.text


def test_voices_list_starts_empty():
    with TestClient(app) as client:
        r = client.get("/api/voices")
    assert r.status_code == 200
    assert r.json() == {"voices": []}


def test_history_list_starts_empty():
    with TestClient(app) as client:
        r = client.get("/api/history")
    assert r.status_code == 200
    assert r.json() == {"items": []}


def test_generate_rejects_unknown_mode():
    with TestClient(app) as client:
        r = client.post("/api/generate", data={"mode": "bogus", "text": "hello"})
    assert r.status_code == 422


def test_generate_rejects_blank_text():
    with TestClient(app) as client:
        r = client.post("/api/generate", data={"mode": "design", "text": "   "})
    assert r.status_code == 422

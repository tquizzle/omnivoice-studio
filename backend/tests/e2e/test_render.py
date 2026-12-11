"""Browser render check: the page loads, shows its tabs, and logs no console errors."""

import os
import pathlib
import socket
import subprocess
import sys
import time
import urllib.request

import pytest
from playwright.sync_api import sync_playwright

BACKEND_DIR = pathlib.Path(__file__).resolve().parents[2]
SCREENSHOT_DIR = BACKEND_DIR / "test-results"


def _free_port() -> int:
    with socket.socket() as s:
        s.bind(("127.0.0.1", 0))
        return s.getsockname()[1]


@pytest.fixture(scope="module")
def server_url():
    port = _free_port()
    env = {**os.environ, "PORT": str(port)}
    proc = subprocess.Popen(
        [sys.executable, "tests/e2e/serve.py"], cwd=BACKEND_DIR, env=env
    )
    url = f"http://127.0.0.1:{port}"
    try:
        deadline = time.time() + 60
        while True:
            try:
                urllib.request.urlopen(f"{url}/api/voices", timeout=2)
                break
            except Exception:
                if proc.poll() is not None:
                    raise RuntimeError("serve.py exited before the server came up")
                if time.time() > deadline:
                    raise RuntimeError("server did not start within 60s")
                time.sleep(0.5)
        yield url
    finally:
        proc.terminate()
        proc.wait(timeout=10)


def test_page_renders_without_console_errors(server_url):
    errors: list[str] = []
    SCREENSHOT_DIR.mkdir(exist_ok=True)

    with sync_playwright() as p:
        browser = p.chromium.launch()
        try:
            page = browser.new_page()
            page.on("console", lambda msg: errors.append(msg.text) if msg.type == "error" else None)
            page.on("pageerror", lambda exc: errors.append(str(exc)))
            page.goto(server_url, wait_until="networkidle")

            assert "OmniVoice" in page.title()
            assert page.locator("button.tab").count() == 4
            page.screenshot(path=str(SCREENSHOT_DIR / "home.png"), full_page=True)
        finally:
            browser.close()

    assert errors == [], f"console errors on page load: {errors}"

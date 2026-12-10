# OmniVoice Desktop App (WebUI)

<p align="center">
  <img width="200" src="webui/scripts/logo-dark-2.jpeg" alt="OmniVoice logo" />
</p>

<p align="center">
  <img width="200" src="webui/scripts/logo-dark-2-low.jpeg" alt="OmniVoice logo (text below)" />
</p>

Pre-built desktop binaries are attached to each [GitHub release](https://github.com/k2-fsa/OmniVoice/releases).

## macOS
1. Download `OmniVoice-macOS-<version>.zip` from the latest release.
2. Unzip and drag `OmniVoice.app` to `/Applications`.
3. Double-click to open. On first launch it starts a local Gradio UI at `http://127.0.0.1:7860` (or the port shown on screen).

   If the app reports missing dependencies, run once in Terminal:
   ```bash
   git clone https://github.com/k2-fsa/OmniVoice.git
   cd OmniVoice
   chmod +x webui/scripts/install-macos.sh
   ./webui/scripts/install-macos.sh
   chmod +x webui/scripts/make-macos-app.sh
   ./webui/scripts/make-macos-app.sh
   ```
   Then re-drag the rebuilt `OmniVoice.app` to `/Applications`.

   Apple Silicon uses the MPS backend automatically; no CUDA selection needed.

   App icon: `webui/scripts/OVStudio.icns` (bundled into `Contents/Resources/OmniVoice.icns`).

## Windows
1. Download `OmniVoice-Setup-<version>.exe` from the latest release.
2. Run it and follow the installer. It creates a Start Menu entry and optional desktop shortcut.
3. Launch "OmniVoice" from the Start Menu. It opens a local Gradio UI in your default browser.

   The installer picks a CUDA torch wheel if an NVIDIA GPU is detected, otherwise the CPU wheel.

   To build from source:
   ```powershell
   git clone https://github.com/k2-fsa/OmniVoice.git
   cd OmniVoice
   ./webui/scripts/install-windows.ps1
   # or force CUDA: ./webui/scripts/install-windows.ps1 -CUDA
   ```

## Build scripts (this directory)

- `install-macos.sh` — create the venv + install torch/torchaudio/omnivoice under
  `~/Library/Application Support/OmniVoice`.
- `make-macos-app.sh` — build `dist/OmniVoice.app` (Info.plist + launcher that boots the venv
  and runs `omnivoice-demo`).
- `install-windows.ps1` — create `%LOCALAPPDATA%\OmniVoice\.venv`, auto-detect NVIDIA for the
  CUDA torch wheel (else CPU), add a Start Menu shortcut.
- `OmniVoice.iss` — Inno Setup installer packaging the staged venv (compile with `iscc`).
- `OVStudio.icns` — macOS app icon.
- `logo-dark-2.jpeg` — logo with text to the right.
- `logo-dark-2-low.jpeg` — logo with text underneath.

## CI

- Build locally: run `webui/scripts/install-macos.sh` then `webui/scripts/make-macos-app.sh` (macOS),
  or `webui/scripts/install-windows.ps1` (Windows).
- To publish binaries, add your own CI job that runs those scripts and attaches the resulting
  `.app` zip / installer `.exe` to a GitHub release. Do not point this at the upstream
  `k2-fsa/OmniVoice` repo unless you own it.

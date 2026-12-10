<#
.SYNOPSIS
    Install OmniVoice on Windows as a self-contained venv with a desktop shortcut.
.DESCRIPTION
    Creates %LOCALAPPDATA%\OmniVoice\.venv, installs torch (CUDA if an NVIDIA GPU
    is detected, otherwise CPU) plus omnivoice, and writes a Start Menu shortcut
    that launches `omnivoice-demo` (Gradio UI).
.EXAMPLE
    ./scripts/install-windows.ps1
#>
[CmdletBinding()]
param(
  [switch]$CUDA
)

$ErrorActionPreference = "Stop"
$AppName = "OmniVoice"
$Root = Join-Path $env:LOCALAPPDATA $AppName
$Venv = Join-Path $Root ".venv"
$Py = Join-Path $Venv "Scripts\python.exe"
$ShortcutDir = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\$AppName"

Write-Host "==> Installing $AppName to $Root" -ForegroundColor Cyan

if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
  Write-Error "python not found on PATH. Install from https://python.org or the Microsoft Store."
  exit 1
}

New-Item -ItemType Directory -Path $Root -Force | Out-Null

if (-not (Test-Path $Py)) {
  Write-Host "==> Creating virtualenv" -ForegroundColor Cyan
  python -m venv $Venv
}

& $Py -m pip install --upgrade pip | Out-Null

# Torch: CUDA if requested or NVIDIA GPU detected, else CPU wheel.
$UseCuda = $CUDA
if (-not $UseCuda) {
  $gpu = Get-WmiObject Win32_VideoController -ErrorAction SilentlyContinue | Where-Object { $_.Name -match "NVIDIA" }
  if ($gpu) { $UseCuda = $true }
}

if ($UseCuda) {
  Write-Host "==> NVIDIA GPU detected — installing torch + torchaudio with CUDA 12.8" -ForegroundColor Cyan
  & $Py -m pip install torch torchaudio --index-url https://download.pytorch.org/whl/cu128 | Out-Null
} else {
  Write-Host "==> Installing torch + torchaudio (CPU)" -ForegroundColor Cyan
  & $Py -m pip install torch torchaudio | Out-Null
}

Write-Host "==> Installing omnivoice" -ForegroundColor Cyan
& $Py -m pip install omnivoice | Out-Null

# Start Menu shortcut that launches the Gradio demo.
New-Item -ItemType Directory -Path $ShortcutDir -Force | Out-Null
$ShortcutPath = Join-Path $ShortcutDir "$AppName.lnk"
$Wsh = New-Object -ComObject WScript.Shell
$Shortcut = $Wsh.CreateShortcut($ShortcutPath)
$Shortcut.TargetPath = $Py
$Shortcut.Arguments = "-m omnivoice.cli.demo"
$Shortcut.WorkingDirectory = $Root
$Shortcut.IconLocation = $Py
$Shortcut.Save()

Write-Host "==> Done." -ForegroundColor Green
Write-Host "Open Start Menu > $AppName > $AppName, or run:" -ForegroundColor Gray
Write-Host "  & `"$Py`" -m omnivoice.cli.demo" -ForegroundColor Gray


#!/bin/bash
set -euo pipefail

# Build OmniVoice.app for macOS.
#
# Usage: ./scripts/make-macos-app.sh [version]
# Usage: ./webui/scripts/make-macos-app.sh [version]
#
# Produces dist/OmniVoice.app. The bundled launcher lives at
# Contents/MacOS/omnivoice-launcher and boots the venv installed by
# webui/scripts/install-macos.sh, then runs `omnivoice-demo` (Gradio UI).
#
# First run webui/scripts/install-macos.sh, then this script.

APP_NAME="OmniVoice"
BUNDLE_ID="ai.k2fsa.omnivoice"
VERSION="${1:-0.2.1}"
INSTALL_ROOT="${OMNIVOICE_HOME:-$HOME/Library/Application Support/$APP_NAME}"
VENV="$INSTALL_ROOT/.venv"
APP_DIR="dist/$APP_NAME.app"

if [ ! -x "$VENV/bin/python" ]; then
  echo "Venv not found at $VENV. Run webui/scripts/install-macos.sh first." >&2
  exit 1
fi

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"

# --- Info.plist ---
cat > "$APP_DIR/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleName</key>
	<string>$APP_NAME</string>
	<key>CFBundleDisplayName</key>
	<string>$APP_NAME</string>
	<key>CFBundleIdentifier</key>
	<string>$BUNDLE_ID</string>
	<key>CFBundleVersion</key>
	<string>$VERSION</string>
	<key>CFBundleShortVersionString</key>
	<string>$VERSION</string>
	<key>CFBundleExecutable</key>
	<string>omnivoice-launcher</string>
	<key>CFBundleIconFile</key>
	<string>OmniVoice.icns</string>
	<key>LSHighResolutionCapable</key>
	<true/>
	<key>NSHighResolutionCapable</key>
	<true/>
	<key>NSRequiresAquaSystemAppearance</key>
	<false/>
</dict>
</plist>
PLIST

# --- launcher executable ---
cat > "$APP_DIR/Contents/MacOS/omnivoice-launcher" <<LAUNCHER
#!/bin/bash
# Launcher for OmniVoice.app. Boots the app venv and opens the Gradio UI.
APP_NAME="OmniVoice"
INSTALL_ROOT="${OMNIVOICE_HOME:-\$HOME/Library/Application Support/\$APP_NAME}"
VENV="\$INSTALL_ROOT/.venv"

if [ ! -x "\$VENV/bin/python" ]; then
  osascript -e 'tell app "System Events" to display dialog "OmniVoice dependencies not installed.\n\nRun scripts/install-macos.sh, or download the latest release from:\nhttps://github.com/k2-fsa/OmniVoice/releases" buttons {"OK"} default button "OK" with icon caution'
  exit 1
fi

# Allow overriding host/port via env.
exec "\$VENV/bin/python" -m omnivoice.cli.demo "\$@"
LAUNCHER
chmod +x "$APP_DIR/Contents/MacOS/omnivoice-launcher"

# --- app icon ---
if [ -f "webui/scripts/OVStudio.icns" ]; then
  cp webui/scripts/OVStudio.icns "$APP_DIR/Contents/Resources/OmniVoice.icns"
else
  printf '' > "$APP_DIR/Contents/Resources/OmniVoice.icns"
fi

echo "Built $APP_DIR"
echo "Drag it to /Applications, then double-click to launch."
echo "Tip: add a real OmniVoice.icns to Contents/Resources/ (source: webui/scripts/OVStudio.icns)."

#!/bin/bash
set -euo pipefail

APP_NAME="GoCalculator"
VERSION="1.0"
IDENTIFIER="com.kb3.gocalculator"

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PACKAGING_DIR="$ROOT_DIR/packaging"
BUILD_DIR="$ROOT_DIR/build"
PAYLOAD_DIR="$BUILD_DIR/payload"
APP_DIR="$PAYLOAD_DIR/Applications/${APP_NAME}.app"
COMPONENT_PKG="$BUILD_DIR/${APP_NAME}-component.pkg"
FINAL_PKG="$BUILD_DIR/${APP_NAME}-${VERSION}.pkg"

echo "==> Cleaning previous build..."
rm -rf "$BUILD_DIR"
mkdir -p "$APP_DIR/Contents/MacOS"

echo "==> Running unit tests..."
(cd "$ROOT_DIR" && go test ./...)

echo "==> Building Go binary..."
(cd "$ROOT_DIR" && go build -o "$APP_DIR/Contents/MacOS/$APP_NAME" .)

echo "==> Copying Info.plist..."
cp "$PACKAGING_DIR/Info.plist" "$APP_DIR/Contents/Info.plist"

echo "==> Ad-hoc signing .app bundle..."
codesign --force --deep --sign - "$APP_DIR"

echo "==> Building component pkg..."
chmod +x "$PACKAGING_DIR/scripts/postinstall"
pkgbuild --analyze --root "$PAYLOAD_DIR" "$BUILD_DIR/components.plist"
/usr/libexec/PlistBuddy -c "Set :0:BundleIsRelocatable false" "$BUILD_DIR/components.plist"

pkgbuild \
  --root "$PAYLOAD_DIR" \
  --component-plist "$BUILD_DIR/components.plist" \
  --identifier "$IDENTIFIER" \
  --version "$VERSION" \
  --scripts "$PACKAGING_DIR/scripts" \
  --install-location "/" \
  "$COMPONENT_PKG"

echo "==> Building final installer pkg..."
productbuild \
  --distribution "$PACKAGING_DIR/distribution.xml" \
  --package-path "$BUILD_DIR" \
  "$FINAL_PKG"

echo "==> Done! Installer created at: $FINAL_PKG"

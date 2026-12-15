#!/bin/bash
# Genera RoomCRUD.ipa firmado con la cuenta GRATUITA de Apple (Personal Team).
# Uso (desde la raíz del repo):  bash ios/scripts/crear-ipa.sh
set -euo pipefail
cd "$(dirname "$0")/.."

BUILD=build
rm -rf "$BUILD"

echo "==> Compilando en modo Release para iPhone..."
xcodebuild \
  -project RoomCRUD.xcodeproj \
  -scheme RoomCRUD \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -derivedDataPath "$BUILD/DerivedData" \
  -allowProvisioningUpdates \
  build | tail -n 3

APP="$BUILD/DerivedData/Build/Products/Release-iphoneos/RoomCRUD.app"
xattr -cr "$APP"

echo "==> Empaquetando el .ipa (Payload/RoomCRUD.app comprimido)..."
mkdir -p "$BUILD/ipa/Payload"
cp -R "$APP" "$BUILD/ipa/Payload/"
(cd "$BUILD/ipa" && zip -qry ../RoomCRUD.ipa Payload)

echo "==> Verificando la firma..."
codesign --verify --deep --strict --verbose=2 "$APP"
codesign -dv --verbose=4 "$APP" 2>&1 | grep -E '^(Identifier|Authority|TeamIdentifier|Signed Time)'

echo "==> Perfil de aprovisionamiento incluido:"
security cms -D -i "$APP/embedded.mobileprovision" > "$BUILD/perfil.plist"
/usr/libexec/PlistBuddy -c 'Print :Name' -c 'Print :TeamName' -c 'Print :ExpirationDate' "$BUILD/perfil.plist"

ls -lh "$BUILD/RoomCRUD.ipa"
echo "Listo: ios/$BUILD/RoomCRUD.ipa"

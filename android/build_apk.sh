#!/usr/bin/env bash
# Сборка APK без Gradle: aapt2 + javac + d8 + zipalign + apksigner.
# Требуется: JDK 17+, Android SDK (platforms;android-34, build-tools;34.0.0).
# Использование: ./build_apk.sh [output.apk]
set -euo pipefail

cd "$(dirname "$0")"
ANDROID_HOME="${ANDROID_HOME:-/opt/android-sdk}"
BT="$ANDROID_HOME/build-tools/35.0.0"
PLATFORM="$ANDROID_HOME/platforms/android-34/android.jar"
OUT="${1:-../dist/neon-tank-3d.apk}"
BUILD=build
PKG=dev.r1aven15.neontank

rm -rf "$BUILD"
mkdir -p "$BUILD/res" "$BUILD/gen" "$BUILD/obj" "$BUILD/dex" "$BUILD/assets" "$(dirname "$OUT")"

# 1. Ассеты игры (index.html + локальный three.min.js)
cp ../super3dtank.html "$BUILD/assets/index.html"
cp ../three.min.js "$BUILD/assets/three.min.js"

# 2. Ресурсы
"$BT/aapt2" compile --dir res -o "$BUILD/res.zip"

# 3. Манифест + ресурсы -> APK-скелет + R.java
"$BT/aapt2" link \
  -o "$BUILD/base.apk" \
  -I "$PLATFORM" \
  --manifest AndroidManifest.xml \
  -R "$BUILD/res.zip" \
  --java "$BUILD/gen" \
  --auto-add-overlay \
  --min-sdk-version 23 \
  --target-sdk-version 34

# 4. Компиляция Java
javac -nowarn --release 11 -encoding UTF-8 \
  -classpath "$PLATFORM" \
  -d "$BUILD/obj" \
  $(find src "$BUILD/gen" -name '*.java')

# 5. DEX
"$BT/d8" --min-api 23 --lib "$PLATFORM" --output "$BUILD/dex" \
  $(find "$BUILD/obj" -name '*.class')

# 6. Упаковка: classes.dex и assets в корень APK
cd "$BUILD"
zip -q -j base.apk dex/classes.dex
zip -q -r base.apk assets
cd ..

# 7. Выравнивание и подпись
"$BT/zipalign" -f 4 "$BUILD/base.apk" "$BUILD/aligned.apk"

KS="neontank.keystore"
if [ ! -f "$KS" ]; then
  keytool -genkeypair -v -keystore "$KS" -alias neontank \
    -keyalg RSA -keysize 2048 -validity 10950 \
    -storepass neontank -keypass neontank \
    -dname "CN=NEON TANK 3D, OU=Game, O=NeonTank, L=Home, C=RU" >/dev/null 2>&1
fi

"$BT/apksigner" sign --ks "$KS" --ks-pass pass:neontank --key-pass pass:neontank \
  --v1-signing-enabled true --v2-signing-enabled true \
  --out "$OUT" "$BUILD/aligned.apk"

"$BT/apksigner" verify --print-certs "$OUT" | head -5
ls -lh "$OUT"
echo "OK: $OUT"

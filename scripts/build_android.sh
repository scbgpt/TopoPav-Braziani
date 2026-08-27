#!/usr/bin/env bash
set -euo pipefail
command -v flutter >/dev/null || { echo 'Flutter não encontrado no PATH.'; exit 1; }
[ -d android ] || flutter create --platforms=android .
flutter pub get
flutter test
flutter build apk --release
echo 'APK: build/app/outputs/flutter-apk/app-release.apk'

#!/bin/sh
# Runs the integration tests on a connected phone, next to the real app.
#
# Do not call `flutter drive` without --use-application-binary: it then takes
# the package name from the project instead of from the .dev build, and removes
# the real app, with all its data, when it is done.
set -e
cd "$(dirname "$0")/.."
APK=build/app/outputs/flutter-apk/app-profile.apk

flutter build apk --profile --target=integration_test/app_test.dart

AAPT=$(ls "$ANDROID_HOME"/build-tools/*/aapt2 | tail -1)
ID=$("$AAPT" dump packagename "$APK")
case "$ID" in
  *.dev) ;;
  *) echo "Stopped: $ID is not a development build." >&2; exit 1 ;;
esac

flutter drive --profile "$@" \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/app_test.dart \
  --use-application-binary="$APK"

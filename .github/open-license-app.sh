#!/usr/bin/env bash
# Installs the release build, opens it, and fails if it stops.
set -euo pipefail
mkdir -p pictures
adb install apps/license/build/app/outputs/flutter-apk/app-production-release.apk
adb logcat -c || true
adb shell am start -W -n com.fonkhana.license/.MainActivity
sleep 25
adb exec-out screencap -p > pictures/opened.png
adb logcat -d > pictures/log.txt
adb shell pidof com.fonkhana.license
! grep -E "FATAL EXCEPTION|Unhandled Exception" pictures/log.txt

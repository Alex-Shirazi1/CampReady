#!/usr/bin/env bash
# CI: run the on-device integration test on the emulator and save a screenshot.
set -u
mkdir -p ci-out
adb wait-for-device
flutter devices > ci-out/android-devices.txt 2>&1
flutter test integration_test/app_test.dart -d emulator-5554 > ci-out/integration-test.txt 2>&1
status=$?
adb exec-out screencap -p > ci-out/android-final-screen.png || true
echo "exit code: $status" >> ci-out/integration-test.txt
exit $status

#!/usr/bin/env bash
# CI: run the on-device integration test on the emulator, with a hard time
# limit, verbose tool output, a filtered logcat and a final screenshot.
set -u
mkdir -p ci-out
adb wait-for-device
flutter devices > ci-out/android-devices.txt 2>&1
adb logcat -c || true
adb logcat -v time > ci-out/logcat-full.txt 2>&1 &
LOGCAT=$!
timeout 1200 flutter test integration_test/app_test.dart -d emulator-5554 --no-enable-impeller --verbose > ci-out/integration-test-verbose.txt 2>&1
status=$?
adb exec-out screencap -p > ci-out/android-final-screen.png || true
kill "$LOGCAT" 2>/dev/null || true
grep -E "flutter|Flutter|AndroidRuntime|FATAL|DEBUG  |campready|Impeller|libc" ci-out/logcat-full.txt | tail -n 2000 > ci-out/logcat.txt || true
rm -f ci-out/logcat-full.txt
tail -n 3000 ci-out/integration-test-verbose.txt > ci-out/integration-test-verbose-tail.txt
rm -f ci-out/integration-test-verbose.txt
grep -E "^\s*[0-9]{2}:[0-9]{2} \+[0-9]+|All tests passed|Some tests failed|EXCEPTION|Error|error:" ci-out/integration-test-verbose-tail.txt | tail -n 80 > ci-out/integration-test.txt || true
[ "$status" = 124 ] && echo "TIMED OUT after 20 minutes" >> ci-out/integration-test.txt
echo "exit code: $status" >> ci-out/integration-test.txt
exit $status

#!/usr/bin/env bash
set -x
adb shell getprop ro.build.version.release
adb shell getprop ro.build.version.sdk
adb shell pm list packages | grep -i -E 'chrome|browser' || true

# A fresh device shows Chrome's welcome screen first; skip it.
adb shell 'echo "chrome --disable-fre --no-default-browser-check --no-first-run" > /data/local/tmp/chrome-command-line'
adb shell chmod 644 /data/local/tmp/chrome-command-line
adb shell am set-debug-app --persistent com.android.chrome || true
adb shell am force-stop com.android.chrome || true

adb install -r apk/*.apk
adb shell pm list packages | grep skillup
adb shell dumpsys package app.skillup.marketplace | grep -E 'versionName|versionCode' | head -4
adb logcat -c
adb shell am start -W -n app.skillup.marketplace/com.google.androidbrowserhelper.trusted.LauncherActivity

for i in 1 2 3 4 5 6; do
  sleep 10
  FOCUS=$(adb shell dumpsys window | grep mCurrentFocus | head -1)
  echo "focus: $FOCUS"
  if echo "$FOCUS" | grep -qiE 'firstrun|signin|consent'; then
    XY=$(python3 scripts/tap.py 2>/dev/null | head -1)
    echo "tap: $XY"
    if [ -n "$XY" ]; then adb shell input tap $XY; fi
  else
    break
  fi
done

sleep 12
adb shell dumpsys window | grep -E 'mCurrentFocus|mFocusedApp' | head -4
adb exec-out screencap -p > screen-1-entry.png
adb shell input swipe 540 1500 540 700 400
sleep 4
adb exec-out screencap -p > screen-2-scrolled.png

adb shell am force-stop app.skillup.marketplace
adb shell am start -W -n app.skillup.marketplace/com.google.androidbrowserhelper.trusted.LauncherActivity
sleep 15
adb exec-out screencap -p > screen-3-relaunch.png

adb logcat -d > logcat.txt
grep -iE 'trusted|assetlink|digitalassetlinks|customtabs' logcat.txt | tail -40 || true

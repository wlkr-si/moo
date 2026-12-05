#!/bin/bash
# Recaptures the real app screens in ../screens and the App Preview in appstore/preview, from the simulator.
# staging.patch is applied to a temporary copy of the app, never to the source: it lets a launch argument set
# the clock to 9:41, open a screen, and show alarms as allowed (the simulator cannot grant AlarmKit).
# Usage: bash appstore/design/capture/capture.sh   (needs Xcode, xcodegen, jq, node, ffmpeg; run make sim once first)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
DESIGN="$(dirname "$HERE")"
REPO="$(cd "$DESIGN/../.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
SIM_NAME="Moo iPhone 17 Pro"

rsync -a --exclude build --exclude '*.xcodeproj' --exclude .git "$REPO/" "$WORK/app/"
(cd "$WORK/app" && patch -p1 -s < "$HERE/staging.patch" && xcodegen generate -q)

sim=$(xcrun simctl list devices available --json | jq -r --arg n "$SIM_NAME" '[.devices[][] | select(.name == $n)][0].udid // empty')
[[ -n "$sim" ]] || { echo "No simulator named $SIM_NAME. Run make sim once." >&2; exit 1; }
xcrun simctl bootstatus "$sim" -b >/dev/null
xcodebuild -quiet -project "$WORK/app/Moo.xcodeproj" -scheme Moo -configuration Debug \
  -destination "generic/platform=iOS Simulator" -derivedDataPath "$WORK/build" CODE_SIGNING_IDENTITY=- build
xcrun simctl install "$sim" "$WORK/build/Build/Products/Debug-iphonesimulator/Moo.app"
group=$(xcrun simctl get_app_container "$sim" si.wlkr.moo group.si.wlkr.moo)

# Seven Dinner bell times, every three hours, passed in as the app's saved setting.
bells=$(printf '%s' '[{"id":"00000000-0000-4000-8000-000000000000","hour":2,"minute":30,"isOn":true},{"id":"00000001-0000-4000-8000-000000000001","hour":5,"minute":30,"isOn":true},{"id":"00000002-0000-4000-8000-000000000002","hour":8,"minute":30,"isOn":true},{"id":"00000003-0000-4000-8000-000000000003","hour":11,"minute":30,"isOn":true},{"id":"00000004-0000-4000-8000-000000000004","hour":14,"minute":30,"isOn":true},{"id":"00000005-0000-4000-8000-000000000005","hour":17,"minute":30,"isOn":true},{"id":"00000006-0000-4000-8000-000000000006","hour":20,"minute":30,"isOn":true}]' | xxd -p | tr -d '\n')
xcrun simctl status_bar "$sim" override --time 9:41 --dataNetwork wifi --wifiMode active --wifiBars 3 \
  --cellularMode active --cellularBars 4 --batteryState discharging --batteryLevel 100

# launch APPEARANCE SCENE am|pm [STAGE]: seeds a believable day of feeds and makes it 9:41 AM or PM in the app.
launch() {
  xcrun simctl terminate "$sim" si.wlkr.moo 2>/dev/null || true
  xcrun simctl ui "$sim" appearance "$1"
  node "$HERE/seed.mjs" "$2" > "$group/feedings.json"
  local hour=9; [[ $3 == pm ]] && hour=21
  local offset=$(( $(date -v${hour}H -v41M -v3S +%s) - $(date +%s) ))
  xcrun simctl launch "$sim" si.wlkr.moo -MooClockOffset "$offset" -MooStageLarge YES -MooStageAlarmsAllowed YES \
    -moo.milestone.shown 1000 -bell.times "<$bells>" ${4:+-MooStage "$4"} >/dev/null
}

# shot NAME APPEARANCE SCENE am|pm STAGE SECONDS
shot() {
  launch "$2" "$3" "$4" "$5"
  sleep "$6"
  xcrun simctl io "$sim" screenshot "$DESIGN/screens/$1.png" >/dev/null 2>&1
  echo "screens/$1.png"
}

shot day        light day   am ""                                  4
shot day-after  light day   am "wait:1.5,right"                    3.5
shot night      dark  night pm ""                                  4
shot menu       light day   am "wait:1,menu"                       4
shot menu-dark  dark  night pm "wait:1,menu"                       4
shot history    light night pm "wait:1,menu,wait:0.8,history"      5
shot bell-light light day   am "wait:1,menu,wait:0.8,bell"         5
shot bell-dark  dark  night pm "wait:1,menu,wait:0.8,bell"         5
shot nightlight dark  night pm "wait:1,night"                      4

# The App Preview: logging a feed, the menu, History, the Dinner bell and the night light, recorded from the app.
stage="wait:3.5,right,wait:3,menu,wait:2.6,history,wait:4,dismiss,wait:1.3,bell,wait:4,dismiss,wait:1.3,night,wait:3.6,day,wait:1.4,close,wait:3"
xcrun simctl terminate "$sim" si.wlkr.moo 2>/dev/null || true
xcrun simctl io "$sim" recordVideo --codec=h264 --force "$WORK/rec.mp4" >/dev/null 2>&1 &
recorder=$!
sleep 1.5
launch light day am "$stage"
sleep 31
kill -INT "$recorder"
wait "$recorder" || true
mkdir -p "$REPO/appstore/preview"
ffmpeg -v error -y -ss 2.4 -i "$WORK/rec.mp4" -f lavfi -i anullsrc=channel_layout=stereo:sample_rate=44100 \
  -vf "fps=30,scale=886:1926:flags=lanczos,crop=886:1920:0:3,format=yuv420p,setsar=1" \
  -c:v libx264 -profile:v high -level 4.0 -preset slow -crf 15 -r 30 -c:a aac -b:a 256k -t 26.6 \
  -movflags +faststart "$REPO/appstore/preview/moo-preview.mp4"
echo "appstore/preview/moo-preview.mp4"

xcrun simctl status_bar "$sim" clear
xcrun simctl terminate "$sim" si.wlkr.moo 2>/dev/null || true

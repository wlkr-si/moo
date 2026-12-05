#!/bin/bash
# Renders the App Store art from the sources in this folder with headless Chrome:
# the Lock Screen (screens/lock.png), seven screenshots at 6.9 and 6.3 inch, and the header.
# Usage: bash appstore/design/render.sh   (needs Google Chrome and ImageMagick; macOS for the system fonts)
set -euo pipefail
cd "$(dirname "$0")"
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
SHOTS=../screenshots

# shoot PAGE WIDTH HEIGHT SCALE OUT
shoot() {
  "$CHROME" --headless --disable-gpu --hide-scrollbars --allow-file-access-from-files \
    --force-device-scale-factor="$4" --window-size="$2,$3" --virtual-time-budget=3000 \
    --screenshot="$5" "file://$PWD/$1" >/dev/null 2>&1
  # App Store wants RGB without alpha.
  magick "$5" -alpha off -colorspace sRGB -strip -define png:color-type=2 "$5"
  echo "$5 $(magick identify -format '%wx%h' "$5")"
}

shoot lockscreen.html 402 874 3 screens/lock.png

names=(1-lock-screen 2-one-tap 3-dinner-bell 4-night 5-history 6-night-light 7-no-bull)
mkdir -p "$SHOTS/6.3" ../header
for i in "${!names[@]}"; do
  n=$((i + 1))
  shoot "shots.html?shot=$n&w=1320" 1320 2868 1 "$SHOTS/${names[$i]}.png"
  shoot "shots.html?shot=$n&w=1206" 1206 2622 1 "$SHOTS/6.3/${names[$i]}.png"
done

shoot header.html 3840 1646 1 ../header/moo-header.png

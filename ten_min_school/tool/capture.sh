#!/bin/bash
# Runs the app tour on a booted iOS simulator and saves the screenshots and the
# screen recording in docs/. Usage: tool/capture.sh <simulator id>
set -eo pipefail
cd "$(dirname "$0")/.."
device="${1:?Pass a simulator id from: xcrun simctl list devices booted}"
video=docs/tour.mp4

xcrun simctl status_bar "$device" override --time 9:41 --batteryState charged \
  --batteryLevel 100 --cellularBars 4 --wifiBars 3
trap 'xcrun simctl status_bar "$device" clear' EXIT

flutter drive -d "$device" --driver=test_driver/integration_test.dart \
  --target=integration_test/app_tour_test.dart 2>&1 |
  while IFS= read -r line; do
    echo "$line"
    case "$line" in
      *"TOUR record start"*)
        xcrun simctl io "$device" recordVideo --codec h264 --force "$video" &
        recorder=$!
        ;;
      *"TOUR record stop"*)
        kill -INT "$recorder"
        wait "$recorder" || true
        ;;
      *"TOUR shot "*)
        name="${line##*TOUR shot }"
        xcrun simctl io "$device" screenshot "docs/screenshots/${name%%[[:space:]]*}.png"
        ;;
    esac
  done

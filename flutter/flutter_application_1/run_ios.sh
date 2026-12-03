#!/bin/bash
# Run the app on an iOS Simulator.
#
#   ./run_ios.sh                       uses a booted simulator, or boots "iPhone 16 Pro Max"
#   ./run_ios.sh "iPhone 17"           boots/uses that simulator instead
#
# Once running: r = hot reload, R = hot restart, q = quit.
set -e
cd "$(dirname "$0")"

DEVICE_NAME="${1:-iPhone 16 Pro Max}"

# The app reads its API address from config.env (gitignored).
if [ ! -f config.env ]; then
  cp config.env.example config.env
  echo "Created config.env from config.env.example (BASE_URL=$(grep '^BASE_URL=' config.env | cut -d= -f2-))"
fi

# Find the simulator's ID: an already-booted one with that name, else any available one with that name.
udid=$(xcrun simctl list devices booted | grep -F "$DEVICE_NAME (" | head -1 | sed -E 's/.*\(([0-9A-F-]{36})\).*/\1/')
if [ -z "$udid" ]; then
  udid=$(xcrun simctl list devices available | grep -F "    $DEVICE_NAME (" | head -1 | sed -E 's/.*\(([0-9A-F-]{36})\).*/\1/')
  if [ -z "$udid" ]; then
    echo "No simulator named \"$DEVICE_NAME\". Available iPhones:"
    xcrun simctl list devices available | grep -i "iphone" | sed -E 's/ \([0-9A-F-]{36}\).*//'
    exit 1
  fi
  echo "Booting $DEVICE_NAME..."
  xcrun simctl boot "$udid"
fi

# Show the simulator window (Device Hub in Xcode 27+, Simulator in older Xcode).
dev_dir=$(xcode-select -p)
if [ -d "$dev_dir/../Applications/DeviceHub.app" ]; then
  open "$dev_dir/../Applications/DeviceHub.app"
elif [ -d "$dev_dir/Applications/Simulator.app" ]; then
  open "$dev_dir/Applications/Simulator.app"
fi

xcrun simctl bootstatus "$udid" >/dev/null
echo "Running on $DEVICE_NAME ($udid)"
exec flutter run -d "$udid"

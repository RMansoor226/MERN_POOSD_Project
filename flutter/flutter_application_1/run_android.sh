#!/bin/bash
# Run the app on an Android emulator.
#
#   ./run_android.sh                   uses a running emulator, or launches "Pixel_API_36"
#   ./run_android.sh My_Other_AVD      launches that emulator instead (see: flutter emulators)
#
# Once running: r = hot reload, R = hot restart, q = quit.
set -e
cd "$(dirname "$0")"

AVD_NAME="${1:-Pixel_API_36}"

# The app reads its API address from config.env (gitignored).
# Note: if BASE_URL points at a backend on this Mac, use http://10.0.2.2:5000, not localhost.
if [ ! -f config.env ]; then
  cp config.env.example config.env
  echo "Created config.env from config.env.example (BASE_URL=$(grep '^BASE_URL=' config.env | cut -d= -f2-))"
fi

# Find adb: the SDK Flutter is configured with, then common install locations, then PATH.
sdk=$(flutter config --list 2>/dev/null | sed -nE 's/^ *android-sdk: *(.+)$/\1/p')
for dir in "$sdk" "$ANDROID_HOME" "$ANDROID_SDK_ROOT" "$HOME/Library/Android/sdk" /opt/homebrew/share/android-commandlinetools; do
  if [ -n "$dir" ] && [ -x "$dir/platform-tools/adb" ]; then ADB="$dir/platform-tools/adb"; break; fi
done
ADB="${ADB:-$(command -v adb || true)}"
if [ -z "$ADB" ]; then
  echo "Could not find adb. Run 'flutter doctor' to check the Android SDK setup."
  exit 1
fi

running_emulator() { "$ADB" devices | awk '/^emulator-[0-9]+\tdevice$/ {print $1; exit}'; }

serial=$(running_emulator)
if [ -z "$serial" ]; then
  if ! flutter emulators 2>/dev/null | grep -q "^$AVD_NAME "; then
    echo "No emulator named \"$AVD_NAME\". Available emulators:"
    flutter emulators 2>/dev/null | grep -E "• android" || echo "  (none - create one with: flutter emulators --create)"
    exit 1
  fi
  echo "Launching $AVD_NAME..."
  flutter emulators --launch "$AVD_NAME" >/dev/null
  # Wait up to 3 minutes for the emulator to appear and finish booting.
  for _ in $(seq 1 90); do
    serial=$(running_emulator)
    if [ -n "$serial" ] && [ "$("$ADB" -s "$serial" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = "1" ]; then
      break
    fi
    sleep 2
  done
  if [ -z "$serial" ]; then
    echo "The emulator did not start within 3 minutes."
    exit 1
  fi
fi

echo "Running on $serial"
exec flutter run -d "$serial"

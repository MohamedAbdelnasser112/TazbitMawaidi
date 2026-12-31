#!/usr/bin/env bash
# Turns the freshly generated ios/ folder into one that builds the
# TazbitWidget Live Activity extension alongside the Runner app.
set -euo pipefail

cd "$(dirname "$0")/.."
ROOT="$PWD"
echo "== working in $ROOT"

[ -d ios/Runner.xcodeproj ] || { echo "!! no ios/Runner.xcodeproj - run flutter create --platforms=ios first"; exit 1; }

echo "== 1/4 copying extension sources"
mkdir -p "ios/TazbitWidget"
for f in NextAppointmentAttributes.swift TazbitWidget.swift LiveActivityBridge.swift Info.plist; do
  cp "ios_ext/$f" "ios/TazbitWidget/$f"
  echo "   $f"
done

echo "== 2/4 enabling Live Activities in the app Info.plist"
PLIST="ios/Runner/Info.plist"
if /usr/libexec/PlistBuddy -c "Print :NSSupportsLiveActivities" "$PLIST" >/dev/null 2>&1; then
  /usr/libexec/PlistBuddy -c "Set :NSSupportsLiveActivities true" "$PLIST"
else
  /usr/libexec/PlistBuddy -c "Add :NSSupportsLiveActivities bool true" "$PLIST"
fi
/usr/libexec/PlistBuddy -c "Print :NSSupportsLiveActivities" "$PLIST"

echo "== 3/4 registering the bridge in AppDelegate"
python3 - <<'PY'
import io, sys

path = 'ios/Runner/AppDelegate.swift'
src = io.open(path, encoding='utf-8').read()
if 'LiveActivityBridge' in src:
    print('   already registered')
    sys.exit(0)

# Flutter changed the iOS AppDelegate template: older versions register the
# plugins with `self`, 3.50+ uses an implicit engine bridge. Support both.
candidates = [
    ('GeneratedPluginRegistrant.register(with: self)',
     'LiveActivityBridge.register(with: self)'),
    ('GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)',
     'LiveActivityBridge.register(with: engineBridge.pluginRegistry)'),
]
for anchor, call in candidates:
    if anchor in src:
        src = src.replace(anchor, anchor + '\n    ' + call, 1)
        io.open(path, 'w', encoding='utf-8').write(src)
        print('   patched after: ' + anchor)
        sys.exit(0)

sys.exit('!! AppDelegate.swift has no GeneratedPluginRegistrant.register line to hook into')
PY
sed -n '1,40p' ios/Runner/AppDelegate.swift

echo "== 4/4 wiring the Xcode project"
ruby tool/add_widget_extension.rb

echo "== targets now in the project:"
xcodebuild -project ios/Runner.xcodeproj -list

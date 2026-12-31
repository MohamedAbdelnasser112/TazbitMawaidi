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
import io, re, sys

path = 'ios/Runner/AppDelegate.swift'
src = io.open(path, encoding='utf-8').read()

if 'LiveActivityBridge' in src:
    print('   already registered')
    sys.exit(0)

# 1) الشكل اللي بيستخدم engineBridge (Flutter 3.50+).
# 2) الشكل القديم اللي بيستخدم self.
for needle, tail in (
    ('GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)',
     '\n    LiveActivityBridge.register(with: engineBridge.pluginRegistry)'),
    ('GeneratedPluginRegistrant.register(with: self)',
     '\n    LiveActivityBridge.register(with: self)'),
):
    if needle in src:
        src = src.replace(needle, needle + tail, 1)
        io.open(path, 'w', encoding='utf-8').write(src)
        print('   patched after: ' + needle)
        sys.exit(0)

# 3) أي شكل تاني: بندور على تابع الـ implicit engine ونسجّل جواه.
m = re.search(r'didInitializeImplicitFlutterEngine\(\s*_?\s*(\w+)\s*:', src)
if m:
    arg = m.group(1)
    brace = src.find('{', m.end())
    if brace != -1:
        src = src[:brace + 1] + '\n    LiveActivityBridge.register(with: ' + arg + '.pluginRegistry)' + src[brace + 1:]
        io.open(path, 'w', encoding='utf-8').write(src)
        print('   patched inside didInitializeImplicitFlutterEngine (' + arg + ')')
        sys.exit(0)

print('---- AppDelegate.swift as generated ----')
print(src)
print('----------------------------------------')
sys.exit('!! could not find where Flutter registers its plugins in AppDelegate.swift')
PY
sed -n '1,40p' ios/Runner/AppDelegate.swift

echo "== 4/4 wiring the Xcode project"
ruby tool/add_widget_extension.rb

echo "== targets now in the project:"
xcodebuild -project ios/Runner.xcodeproj -list

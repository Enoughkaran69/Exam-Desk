#!/bin/zsh
set -euo pipefail
here="${0:A:h}"
app="$here/Exam Desk.app"
cache="${TMPDIR:-/private/tmp}/exam-desk-module-cache"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$cache"
swiftc -module-cache-path "$cache" "$here/ExamDesk.swift" "$here/StudySyllabus.swift" "$here/StudyChecklist.swift" "$here/DoodleArt.swift" -framework AppKit -o "$app/Contents/MacOS/ExamDesk"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>ExamDesk</string>
<key>CFBundleIdentifier</key><string>local.examdesk.countdown</string>
<key>CFBundleName</key><string>Exam Desk</string>
<key>CFBundleDisplayName</key><string>Exam Desk</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>5</string>
<key>CFBundleShortVersionString</key><string>1.4</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>NSHighResolutionCapable</key><true/>
<key>CFBundleIconFile</key><string>ExamDesk.icns</string>
</dict></plist>
PLIST
"$here/make-icon.sh"
cp "$here/ExamDesk-icon.png" "$app/Contents/Resources/Notebook.png"
codesign --force --sign - "$app"

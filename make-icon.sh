#!/bin/zsh
set -euo pipefail
here="${0:A:h}"
work="$(mktemp -d /private/tmp/exam-desk-icon.XXXXXX)"
trap 'rm -rf "$work"' EXIT
cache="${TMPDIR:-/private/tmp}/exam-module-cache"
mkdir -p "$cache" "$work/ExamDesk.iconset"
swiftc -module-cache-path "$cache" "$here/MakeAppIcon.swift" -framework AppKit -o "$work/make-icon"
"$work/make-icon" "$work/ExamDesk-1024.png"
for size in 16 32 128 256 512; do
  sips -s format png -z "$size" "$size" "$work/ExamDesk-1024.png" --out "$work/ExamDesk.iconset/icon_${size}x${size}.png" >/dev/null
  double=$((size*2))
  sips -s format png -z "$double" "$double" "$work/ExamDesk-1024.png" --out "$work/ExamDesk.iconset/icon_${size}x${size}@2x.png" >/dev/null
done
app="$here/Exam Desk.app"
python3 - "$work/ExamDesk.iconset" "$app/Contents/Resources/ExamDesk.icns" <<'PACK'
import sys,struct,pathlib
def chunk(tag,data):
    return tag.encode()+struct.pack(">I",8+len(data))+data
items=[]
for size,tags in [(16,("icp4","ic11")),(32,("icp5","ic12")),(128,("ic07","ic13")),(256,("ic08","ic14")),(512,("ic09","ic10"))]:
    for suffix,tag in zip(["","@2x"],tags):
        items.append(chunk(tag,(pathlib.Path(sys.argv[1])/f"icon_{size}x{size}{suffix}.png").read_bytes()))
pathlib.Path(sys.argv[2]).write_bytes(chunk("icns",b"".join(items)))
PACK
cp "$work/ExamDesk-1024.png" "$here/ExamDesk-icon.png"

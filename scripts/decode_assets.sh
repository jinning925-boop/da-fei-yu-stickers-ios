#!/bin/bash
set -euo pipefail
mkdir -p App/Stickers
for f in StickersB64/*.b64; do
  base="$(basename "$f" .b64)"
  base64 -D -i "$f" -o "App/Stickers/${base}.webp"
done
base64 -D -i App/Assets.xcassets/AppIcon.appiconset/icon-1024.png.b64 \
  -o App/Assets.xcassets/AppIcon.appiconset/icon-1024.png
rm App/Assets.xcassets/AppIcon.appiconset/icon-1024.png.b64
echo "decoded $(ls App/Stickers | wc -l) stickers"

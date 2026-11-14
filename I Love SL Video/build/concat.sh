#!/usr/bin/env bash
set -euo pipefail

FFMPEG="C:/Users/jbalda/AppData/Local/Microsoft/WinGet/Packages/Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe/ffmpeg-8.1-full_build/bin/ffmpeg.exe"
BUILD="C:/Users/jbalda/ILoveSeniorLiving/I Love SL Video/build"
SEG="$BUILD/segments"
LIST="$BUILD/concat.txt"
OUT="C:/Users/jbalda/ILoveSeniorLiving/I Love SL Video/I_Love_Senior_Living_Video.mp4"

# Build the list in slide order, then the closing card last.
: > "$LIST"
for f in "$SEG"/slide_*.mp4; do
  # ffmpeg concat demuxer needs forward slashes are fine on Windows; quote and escape single quotes.
  echo "file '$f'" >> "$LIST"
done
echo "file '$SEG/zz_closing.mp4'" >> "$LIST"

cat "$LIST"

# All segments share the same codec params (H.264 1920x1080 yuv420p 30fps, AAC 48k stereo),
# so the concat demuxer with -c copy is safe and fast.
"$FFMPEG" -y -hide_banner -loglevel error \
  -f concat -safe 0 -i "$LIST" \
  -c copy -movflags +faststart \
  "$OUT"
echo "DONE: $OUT"

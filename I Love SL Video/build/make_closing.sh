#!/usr/bin/env bash
set -euo pipefail

FFMPEG="C:/Users/jbalda/AppData/Local/Microsoft/WinGet/Packages/Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe/ffmpeg-8.1-full_build/bin/ffmpeg.exe"
FFPROBE="C:/Users/jbalda/AppData/Local/Microsoft/WinGet/Packages/Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe/ffmpeg-8.1-full_build/bin/ffprobe.exe"
BUILD="C:/Users/jbalda/ILoveSeniorLiving/I Love SL Video/build"
SEG="$BUILD/segments"
LOGO="C:/Users/jbalda/ILoveSeniorLiving/I Love Senior Living Logo/I Love Senior Living Logo/Stacked/Color/Arg_ILoveSeniorLiving_Logo_Stacked.png"
SONG="C:/Users/jbalda/ILoveSeniorLiving/I Love SL Video/Where I Want to Be.mp3"
OUT="$SEG/zz_closing.mp4"

SONG_DUR=$("$FFPROBE" -v error -show_entries format=duration -of csv=p=0 "$SONG")
TOTAL=$(awk -v d="$SONG_DUR" 'BEGIN{printf "%.3f", d+1.0}')
VFADE_OUT_ST=$(awk -v T="$TOTAL" 'BEGIN{printf "%.3f", T-1.2}')
AFADE_OUT_ST=$(awk -v T="$TOTAL" 'BEGIN{printf "%.3f", T-2.0}')
echo "Song duration ${SONG_DUR}s; closing card total ${TOTAL}s; video fade-out st=${VFADE_OUT_ST}; audio fade-out st=${AFADE_OUT_ST}"

FILTER="[1:v]scale=-1:720:flags=lanczos[logo];[0:v][logo]overlay=(W-w)/2:(H-h)/2,format=yuv420p,fade=t=in:st=0:d=0.6:color=white,fade=t=out:st=${VFADE_OUT_ST}:d=1.2:color=white[v];[2:a]afade=t=in:st=0:d=1.5,afade=t=out:st=${AFADE_OUT_ST}:d=2.0,aresample=48000,aformat=channel_layouts=stereo[a]"

"$FFMPEG" -y -hide_banner -loglevel error \
  -f lavfi -t "$TOTAL" -i "color=c=white:s=1920x1080:r=30" \
  -loop 1 -t "$TOTAL" -i "$LOGO" \
  -i "$SONG" \
  -filter_complex "$FILTER" \
  -map "[v]" -map "[a]" \
  -t "$TOTAL" \
  -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p -r 30 \
  -c:a aac -b:a 192k -ar 48000 -ac 2 \
  -movflags +faststart \
  "$OUT"
echo "DONE: $OUT"

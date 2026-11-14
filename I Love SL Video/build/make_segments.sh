#!/usr/bin/env bash
set -euo pipefail

FFMPEG="C:/Users/jbalda/AppData/Local/Microsoft/WinGet/Packages/Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe/ffmpeg-8.1-full_build/bin/ffmpeg.exe"
FFPROBE="C:/Users/jbalda/AppData/Local/Microsoft/WinGet/Packages/Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe/ffmpeg-8.1-full_build/bin/ffprobe.exe"
BUILD="C:/Users/jbalda/ILoveSeniorLiving/I Love SL Video/build"
SLIDES="$BUILD/slides"
AUDIO="$BUILD/audio"
SEG="$BUILD/segments"
mkdir -p "$SEG"

LEAD=0.5   # seconds of silence before narration
TAIL=1.0   # seconds of silence after narration

for slide in "$SLIDES"/slide_*.png; do
  base=$(basename "$slide" .png)        # slide_NN
  wav="$AUDIO/$base.wav"
  out="$SEG/$base.mp4"
  dur=$("$FFPROBE" -v error -show_entries format=duration -of csv=p=0 "$wav")
  # total segment duration
  total=$(awk -v d="$dur" -v l="$LEAD" -v t="$TAIL" 'BEGIN{printf "%.3f", d+l+t}')
  echo "Segment $base: narration=${dur}s total=${total}s"

  # Pad audio with silence at start and end, then mux with the image looped for the total duration.
  # Re-encode video as H.264 1920x1080 30fps yuv420p; audio AAC 48k stereo.
  "$FFMPEG" -y -hide_banner -loglevel error \
    -loop 1 -framerate 30 -t "$total" -i "$slide" \
    -i "$wav" \
    -filter_complex "[0:v]scale=1920:1080:force_original_aspect_ratio=decrease,pad=1920:1080:(ow-iw)/2:(oh-ih)/2:color=white,setsar=1,format=yuv420p,fps=30[v];[1:a]adelay=${LEAD}s:all=1,apad=pad_dur=${TAIL},atrim=duration=${total},aresample=48000,aformat=channel_layouts=stereo[a]" \
    -map "[v]" -map "[a]" \
    -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p \
    -c:a aac -b:a 192k -ar 48000 -ac 2 \
    -shortest -movflags +faststart \
    "$out"
done
echo "DONE"

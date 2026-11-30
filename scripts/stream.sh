#!/usr/bin/env bash
# Loop-stream one broadcast segment.
# One run = one YouTube broadcast: ffmpeg connects (auto-start begins the
# broadcast), loops the source video LOOP_COUNT+1 times, then exits
# (auto-stop ends the broadcast, YouTube archives it as a public video,
# < 12h, so its watch hours qualify).
set -euo pipefail

: "${YOUTUBE_STREAM_KEY:?missing YOUTUBE_STREAM_KEY}"

VIDEO_FILE="${VIDEO_FILE:-video.mp4}"
# Source is 3236s (~54 min). 5 = 6 plays = ~5h24m per broadcast.
LOOP_COUNT="${LOOP_COUNT:-5}"
RTMP_URL="rtmp://a.rtmp.youtube.com/live2/${YOUTUBE_STREAM_KEY}"

# Source: 480x854 vertical. Upscale to 1080x1920 so YouTube assigns the HD
# bitrate ladder. Stream-time re-encode, x264 veryfast, 2s keyframes
# (YouTube live requirement), 6000 kbps (inside the 1080p30 live range).
ffmpeg -hide_banner -loglevel warning -stats \
  -re -stream_loop "${LOOP_COUNT}" -i "${VIDEO_FILE}" \
  -vf "scale=1080:1920:flags=lanczos,fps=30,format=yuv420p" \
  -c:v libx264 -preset veryfast -b:v 6000k -maxrate 6000k -bufsize 12000k \
  -g 60 -keyint_min 60 -sc_threshold 0 \
  -c:a aac -b:a 128k -ar 44100 \
  -f flv "${RTMP_URL}"

echo "Broadcast segment finished cleanly."

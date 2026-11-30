#!/usr/bin/env bash
# Stream one broadcast = exactly ONE play of the source video.
# HABL'S CORRECTED RULE (2026-11-30 ~17:52): every broadcast is a single
# play of the ~54-min video — when the play ends, ffmpeg exits, auto-stop
# ends the broadcast, and the workflow's handover step immediately
# dispatches the next run, which is born as a fresh broadcast starting on
# the hook and ending on the climax. No looping inside a broadcast, ever.
set -euo pipefail

: "${YOUTUBE_STREAM_KEY:?missing YOUTUBE_STREAM_KEY}"

VIDEO_FILE="${VIDEO_FILE:-video.mp4}"
# Source is 3236s (~54 min). LOOP_COUNT 0 = play the input exactly once;
# ffmpeg exits at end of input. SEGMENT_SECONDS is only a safety cap set
# just above one play (3600s) in case anything hangs — a normal broadcast
# ends at ~3236s, long before it.
LOOP_COUNT="${LOOP_COUNT:-0}"
SEGMENT_SECONDS="${SEGMENT_SECONDS:-3600}"
RTMP_URL="rtmp://a.rtmp.youtube.com/live2/${YOUTUBE_STREAM_KEY}"

# Source: 480x854 vertical. Upscale to 1080x1920 so YouTube assigns the HD
# bitrate ladder. Stream-time re-encode, x264 veryfast, 2s keyframes
# (YouTube live requirement), 6000 kbps (inside the 1080p30 live range).
ffmpeg -hide_banner -loglevel warning -stats \
  -re -stream_loop "${LOOP_COUNT}" -i "${VIDEO_FILE}" -t "${SEGMENT_SECONDS}" \
  -vf "scale=1080:1920:flags=lanczos,fps=30,format=yuv420p" \
  -c:v libx264 -preset veryfast -b:v 6000k -maxrate 6000k -bufsize 12000k \
  -g 60 -keyint_min 60 -sc_threshold 0 \
  -c:a aac -b:a 128k -ar 44100 \
  -f flv "${RTMP_URL}"

echo "Broadcast segment finished cleanly."

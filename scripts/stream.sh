#!/usr/bin/env bash
# Loop-stream one broadcast segment.
# One run = one YouTube broadcast: ffmpeg connects (auto-start begins the
# broadcast), loops the source video LOOP_COUNT+1 times, then exits
# (auto-stop ends the broadcast, YouTube archives it as a public video,
# < 12h, so its watch hours qualify). Whether a broadcast actually runs
# the full segment or is cut at a ~54-min loop boundary is the trial
# watcher's decision (Habl's final rule, 2026-11-30 ~17:54): at each
# boundary, >10 watching = keep riding, <=10 = end and rebirth.
#
# Resilience (added 2026-11-30 ~18:25): if ffmpeg dies mid-segment (RTMP
# drop, transient network failure), retry it inside the SAME run after a
# 10s pause. YouTube's grace window reattaches a quick reconnect to the
# SAME broadcast, so a drop no longer ends the broadcast early. Elapsed
# time is tracked across attempts so the total never exceeds the cap.
#
# SINGLE-PUSH (restored 2026-12-01 ~17:05, Habl's order): back to the
# founding design that segments 1-6 ran on - ONE stream key, ONE RTMP
# push, vertical source = Canvas in Studio. The dual-push/Encoder detour
# of 2026-12-01 afternoon is shelved: Habl created a fresh key ("test
# muse"), set the setup back to Canvas, and put the new key's value in
# YOUTUBE_STREAM_KEY himself. This script needs that one secret only.
set -euo pipefail

: "${YOUTUBE_STREAM_KEY:?missing YOUTUBE_STREAM_KEY}"

VIDEO_FILE="${VIDEO_FILE:-video.mp4}"
# Material is looped LOOP_COUNT+1 times (plenty for either video), and
# -t caps the broadcast at exactly 7,200s = 2h (Habl's session law,
# 2026-12-01: sessions run 1-2h like the winning loop channels, never a
# 5h30 marathon). 120 min streaming + setup/handover stays far under the
# workflow's 355-min timeout and GitHub's 360-min wall.
LOOP_COUNT="${LOOP_COUNT:-6}"
SEGMENT_SECONDS="${SEGMENT_SECONDS:-7200}"
RTMP_URL="rtmp://a.rtmp.youtube.com/live2/${YOUTUBE_STREAM_KEY}"
MAX_ATTEMPTS="${MAX_ATTEMPTS:-6}"

# Integrity gate (added 2026-11-30): never stream a corrupt stitch.
# The proven video 1 is ~195 MB and 3236s; refuse loudly if either is off.
# Gate bounds are per-video envs set by stream.yml from video-choice.txt
# (added 2026-12-01 for the video 2 test); the defaults are video 1's.
GATE_MIN_BYTES="${GATE_MIN_BYTES:-100000000}"
GATE_DUR_MIN="${GATE_DUR_MIN:-3100}"
GATE_DUR_MAX="${GATE_DUR_MAX:-3400}"
if [ ! -f "${VIDEO_FILE}" ]; then echo "FAIL: ${VIDEO_FILE} missing"; exit 1; fi
SIZE=$(stat -c%s "${VIDEO_FILE}")
echo "video size: ${SIZE} bytes"
if [ "${SIZE}" -lt "${GATE_MIN_BYTES}" ]; then echo "FAIL: video too small - corrupt download/stitch"; exit 1; fi
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "${VIDEO_FILE}")
echo "video duration: ${DUR}s"
awk "BEGIN{exit !(${DUR} > ${GATE_DUR_MIN} && ${DUR} < ${GATE_DUR_MAX})}" || { echo "FAIL: unexpected duration"; exit 1; }

START_TS=$(date +%s)
ATTEMPT=0
while true; do
  NOW_TS=$(date +%s)
  ELAPSED=$(( NOW_TS - START_TS ))
  REMAINING=$(( SEGMENT_SECONDS - ELAPSED ))
  if [ "${REMAINING}" -le 0 ]; then
    echo "Segment cap reached across attempts. Broadcast segment finished."
    break
  fi
  ATTEMPT=$(( ATTEMPT + 1 ))
  echo "ffmpeg attempt ${ATTEMPT}/${MAX_ATTEMPTS}: streaming ${REMAINING}s of this segment."
  # Source: 480x854 vertical. Upscale to 1080x1920 so YouTube assigns the HD
  # bitrate ladder. Stream-time re-encode, x264 veryfast, 2s keyframes
  # (YouTube live requirement), 6000 kbps (inside the 1080p30 live range).
  # One encode, ONE push (the founding design): the single stream key.
  FFMPEG_RC=0
  ffmpeg -hide_banner -loglevel warning -stats \
    -re -stream_loop "${LOOP_COUNT}" -i "${VIDEO_FILE}" -t "${REMAINING}" \
    -vf "scale=1080:1920:flags=lanczos,fps=30,format=yuv420p" \
    -c:v libx264 -preset veryfast -b:v 6000k -maxrate 6000k -bufsize 12000k \
    -g 60 -keyint_min 60 -sc_threshold 0 \
    -c:a aac -b:a 128k -ar 44100 \
    -f flv "${RTMP_URL}" || FFMPEG_RC=$?
  if [ "${FFMPEG_RC}" -eq 0 ]; then
    echo "Broadcast segment finished cleanly."
    break
  fi
  echo "ffmpeg exited with code ${FFMPEG_RC} on attempt ${ATTEMPT}."
  if [ "${ATTEMPT}" -ge "${MAX_ATTEMPTS}" ]; then
    echo "All ${MAX_ATTEMPTS} attempts failed - giving up this segment (handover still fires)."
    exit 1
  fi
  echo "Retrying in 10s - inside YouTube's reconnect grace window, so the same broadcast should reattach."
  sleep 10
done

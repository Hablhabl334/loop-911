# Loop Channel Machine

One ready video (~54 min, vertical 480x854) played on loop as a YouTube
live stream, 24/7, $0 forever, code only. No AI in the loop.

## Design (why it is built this way)

- **Segments, not one endless stream.** A stream that never ends is never
  saved by YouTube, and unsaved streams earn **zero** Partner Program watch
  hours. Streams over 12h may not be archived at all. So each GitHub run is
  ONE broadcast of ~5h24m (the video looped 6 times) that ends cleanly,
  archives as a public video, and banks every watch hour it earned.
- **GitHub Actions is the server.** One job maxes at 6h, which fits one
  segment. When a run ends it dispatches the next run; a watchdog checks
  every 30 min and restarts the chain if a handoff ever fails.
- **One secret only:** `YOUTUBE_STREAM_KEY` (the channel's persistent
  encoder stream key). No OAuth, no API project.
- **The video lives in a GitHub Release** (`assets` tag, file `video.mp4`)
  because at ~260 MB it is over the 100 MB repo file limit. Each run
  downloads it in seconds.
- **Vertical-first.** The source is already 9:16. It is upscaled at stream
  time to 1080x1920 so YouTube assigns the HD ladder, and the broadcasts
  are created the instant way (persistent key + auto-start), NOT scheduled,
  because scheduled streams do not appear in the vertical live / Shorts feed.

## One-time Studio settings (on the chosen channel)

1. Verify the channel and enable live streaming (24h activation wait for a
   brand-new channel; an already-live channel skips this).
2. Studio -> Go Live -> Stream: create a **persistent (reusable) stream key**.
3. On that stream: **Auto-start ON, Auto-stop ON** (the broadcast starts
   when our encoder connects and ends/archives when it disconnects).
4. Set the stream's default title + description (used by every segment):
   title/description live in STUDIO-SETUP.md.
5. Latency: Normal. DVR: On. Subtitles: Off.
6. After monetization opens: channel-level live ad defaults = monetization
   ON, mid-rolls Automatic (medium). Do NOT tick "notify subscribers" for
   the recurring segments if Studio offers the choice.

## Morning launch checklist (~15 min, account-holder steps marked)

1. [Habl] Channel DECIDED: the clip factory channel, used as-is —
   change nothing inside the channel; only add the live (see DECISION.md).
2. [Habl] In Studio on that channel: persistent stream key created,
   auto-start/auto-stop set, defaults saved. Copy the stream key.
3. Create the GitHub repo from this folder (public, like the other
   machines, for unlimited Actions minutes).
4. Add repo secret `YOUTUBE_STREAM_KEY` = the stream key. [Habl pastes it
   in repo Settings, same as the other channels' secrets.]
5. Create release tag `assets` and upload `video.mp4` (the verified source
   file) as its asset.
6. Dispatch `loop-stream` once by hand. Verify in Studio: broadcast live,
   vertical, title correct.
7. Watch the first handoff (~5h24m later): segment 1 archived public,
   segment 2 live. After that the watchdog owns it.

## Files

- `.github/workflows/stream.yml` — one segment per run, self-chaining.
- `.github/workflows/watchdog.yml` — 30-min guardian.
- `scripts/stream.sh` — the FFmpeg loop/upscale/encode command.
- `STUDIO-SETUP.md` — title, description, settings for the channel.
- `DECISION.md` — which channel: clip factory vs new.

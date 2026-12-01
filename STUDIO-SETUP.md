# Studio setup — copy/paste pack

## Stream defaults (set once on the persistent stream)

**Title (final, tightened 2026-11-30 — question first, 911 early so the
Shorts-feed truncation can't cut the hook):**
Will He Press CALL? 911 Is Already Dialed 🔴 LIVE
(earlier draft: He Has 911 Dialed for 54 Minutes… Will He Press Call?)

**Description (SESSION LAW 2026-12-01 — one line only, like the winning loop channels):**
Will He Press CALL? 911 Is Already Dialed 🔴 LIVE
(The long spike-era description was replaced 2026-12-01 by Habl's order: short description or none.)

**Tags:** 911 challenge, dont press it, countdown challenge, will he call,
endurance challenge, live countdown, try not to call

**Category:** DO NOT SET — leave whatever category the broadcast is born with (Habl's rule 2026-12-01: no category set by us, like the winners; the old "Entertainment" setting is retired)
**Latency:** Normal · **DVR:** On · **Auto-start:** ON · **Auto-stop:** ON

## Pinned comment (Habl's text, verbatim — post in live chat, then pin)

LAUGHING DISCO = CALL 991! \ COMMENT 67 = BAN

Note: a pin does not carry across broadcasts — each new segment has a fresh
chat, so this must be posted + pinned per segment. The no-API machine cannot
pin automatically; Bestie pins it on segments during active watch (launch
and checks). If Habl later wants it on every segment automatically, that
needs the YouTube API (OAuth + quota) added to the design.

## Channel identity

**Unchanged.** Per Habl's decision (2026-11-30): the clip factory channel
keeps its name, handle, avatar, banner and existing videos exactly as they
are. Only the live stream is added. The avatar/banner in assets-channel/
were prepared but are NOT to be uploaded.

## After monetization opens

- Channel-level live defaults: monetization ON for new streams,
  mid-rolls Automatic / Medium.
- Keep the best-performing saved segments public as the channel's face;
  older segments may be made private — money already earned is kept;
  privating only stops future views (and removes those hours from the
  qualification counter, which no longer matters once accepted).

## Video 2 pack (added 2026-12-01 — the dare video; used when video-choice.txt = v2)

**Title:** His Friend DARED Him 😱 911 Is Already Dialed 🔴 LIVE

**Description (SESSION LAW 2026-12-01 — one line only, the title itself):**
His Friend DARED Him 😱 911 Is Already Dialed 🔴 LIVE

**Tags / Latency / DVR / pin / poll:** identical to the video 1 pack
above. **Category:** never set (leave as born). **Loop boundary for video 2:** ~65 min after live (its cycle is 64:49).

## Session law (Habl, 2026-12-01 — from the winners' inspection: LOPLUP 7, Malik Umer Daraz, Yicunlang ART)

- **Sessions run 1–2 hours.** The stream code caps every broadcast at exactly 2h (`SEGMENT_SECONDS=7200` in scripts/stream.sh); the old 5h30 cap is retired. Nobody winning runs marathons — sessions END and a new one is born.
- **Boundary rule (as it stands):** at each loop-cycle boundary (v1 ≈54 min, v2 ≈65 min), ≥10 watching = keep running; ≤9 = end and rebirth with full setup.
- **Fade rule:** once a session has been kept at a boundary, if watching sits at ≤7 for 10 straight minutes, end it and rebirth.
- **Description:** one line only (the title itself) — or none. **Category:** never set by us. **Tags / pin / poll:** unchanged.
- **Replays:** finished segments go PRIVATE, EXCEPT segment 6 (GW4H6PzS3Io, the most-viewed) which stays PUBLIC forever by Habl's decision (he flipped it himself 2026-12-01 to gain views).

# Slide Runner UI fixes, ready to commit (17 Dec, after 0.9.1)

State: fixes are made and verified by render, but **nothing is committed and nothing is published**.
The repo main.gd is untouched, so the download link still serves 0.9.1.

## What is done and verified

Rendered frames in this directory: `fix_sheet.png` (lobby, store, maps online, maps offline),
`fix_sheet2.png` (final store + map panel at 1180), `fix_maps3.png` (final map panel, all 8 rows),
`maps_offline_zoom.png` (the pre-fix offline lock, for the record).

Fixes, all in main.gd:
1. All 8 maps selectable offline: removed the `if not online_mode and i != 0: "Online only"` block in `refresh_maps`.
2. Store shows "Diamond packs are free while Season 1 is running - no payment." on every tab (label added before the tab strip in `refresh_store`).
3. Text raised to >= 11.25 px at 720 wide: BRONZE 14 -> 20, TAP TO CLAIM REWARDS 13 -> 20, TAP TO CHANGE 13 -> 20.
4. Pack icons uniform 44 (was `44.0 + i * 12.0`, which overflowed the panel).
5. Ad rows left-aligned against their icon.
6. Close button has a real button stylebox in `make_modal`.
7. Tab strip font 18 with `clip_text`, so "GOLD & ITEMS" fits inside the panel.
8. Map screen uses `MAP_SHORT[i]` for all 8, so one name per map (lobby and map screen now agree).
9. Panels sized to content, no scrolling: STORE 800x830, SELECT MAP 860x1420 (both `tall=false`).

Side effect worth knowing: raising the store panel height revealed a footer line the app already drew and
which had been clipped: "No real payment is connected. Packs, bonuses and ads are sandbox placeholders for a
later release." The store was already honest about being sandboxed; nobody could see it.

## Not done
- The lobby tip line still runs under the mode card. It is drawn by the shared toast system, so it needs its own
  check. Parent said it waits.

## How to commit next run
`ui_fixes_091.patch` is the diff against the pre-fix capture copy of main.gd. Do **not** upload
`main_fixed.gd`: that copy carries capture-only patches (--cap, fixed seed, cine cam) and would pollute the game.
Apply the change to the pristine repo file (curl raw.githubusercontent .../main/godot/godot/main.gd) with the
nine exact replacements listed above, assert each one applies, then upload `main.gd` plus the version bump.

Version: patch number per the new rule (fix, not a game change), so 0.9.2 / code 20.

Then tag v0.9.2, wait for the build, download the served APK and read versionName + size + sha256 from the file
before reporting. Publishing is a tag; main pushes do not publish.

## Notes to leave in the repo docs with the 0.9.2 commit
1. The lobby tip line is the only known defect left, and it lives in the shared toast code, so it needs the same
   render-and-check treatment rather than a quick edit. Put it in docs/app-notes.md next to the other open items.
2. The store is honest but inert: nothing there takes money and the screen says so. That makes it safe to leave
   exactly as it is until Syed decides between keeping the packs free, adding a real payment path, or removing
   the store. Record the decision as his, not ours.

## 25 Dec: result-card fix waiting on a build decision
The crash card packed three stat lines into one label and the middle line overflowed the frame, so at
390 px it read as a smear. Fixed in the capture copy and rendered into
clips/ig_meteor_mystic_crash_v2.mp4: four lines, one stat each, `line_spacing` 12, overall best dropped.
`main_cardfix.gd` is the same change applied to the current repo main.gd, ready to upload; it is NOT
committed. The APK on the download link still shows the old card, so either ship it in a patch build
before the clip goes out, or accept a clip that leads the download.

## 25 Dec: 0.9.3 shipped with the result-card fix
0.9.3 code 21 (commit 9ed25ddd) is live at apk-latest: 57,382,792 bytes, sha256 e00d82f7...,
verified from the downloaded file, card fix confirmed inside the shipped script.
The card now has four stat lines, line_spacing 24, block moved down (hud_msg.offset_top 820),
overall best dropped. Clip for the IG lane: clips/ig_meteor_mystic_crash_v4.mp4 (3.37 s,
crash at 1.5 s, 227 to 292 m). It matches the shipped card, so build and clip are in step.

## 27 Dec: aimfrom flag (works)
`--aim` alone crashes into the FIRST wall (2.5 s, ~53 m on most maps). Added `--aimfrom=<t>` to capture_drive.gd (build/): aim stays off until t, so the runner covers distance first, then dives at a wall.
`EXTRA="--crash --hold=0 --aim --aimfrom=13.5 --nohop" ./render_nogod.sh <name> 3 6 21` -> Sky Temple, crash 16.7 s at 583.8 m. `--hold=0` alone keeps the runner alive on Sky Temple's floating bridges (no crash in 14 s / 400 m); without it the runner falls off at ~53 m.
Cut crash-1.4 s for 3.3 s. Render past the crash (dur >= crash+4 s) or the card has no screen time.

## 28 Dec: render budget and map limits
- Hard limit: a render must finish inside one bash call (120 s). Detached background renders are killed when the call returns, so no long renders. Measured cost: ~5 s wall per second of footage. Max safe footage = 21 s (103 s); 22 s and 24 s both hit the timeout.
- `--hold=0` (centre lane) is the survivable line. Off-centre hold (-1.5) dies early (Neon 111 m).
- Max distance reachable in a 21 s window, centre lane, Meteor Survival: Sky Temple 583 m (crash 16.7 s, aimfrom 13.5); Neon Cyber 365 m (natural crash 12.3 s); Glacier & Lava too slow to render at 22 s.
- Mode 7 Relay Squad needs >400 m to show the teammate swap; neither Neon (365 m) nor Sky Temple (302 m at 13.4 s) reached it inside the window, so no swap clip yet.
- Mode 9 Canal & Farm Rush has no hybrid code path in this build (no "rush"/"hybrid" logic in main.gd); it plays as the selected map, so it is not a new-scenery option.
- render_nogod.sh now honours FPS (default 24).

## 28 Dec evening: map survival ceilings (mode 3, centre lane, no aim)
- Golden Harvest (1): dies at 152 m / 4.0 s (hold=1.5 -> 5.9 s, still 151 m). Card lands over the truck + arch, distance line partly covered.
- Glacier & Lava (5): dies at 133 m / 4.0 s; ice map so bright the card washes out.
- Impossible (7): dies at 100 m / 3.15 s, "FELL INTO THE VOID!"; permanent meteor storm, orange meteors in frame from 0.6 s, but red tint kills card contrast and the look repeats the 23 Dec reel.
- Mystic Temple (3): 304 m / 8.0 s. Best card of any capture: dark text on white outline over the blue river, no flash behind it. Gate + obstacle box in frame at 0.2 s.
- Hazard-in-first-second rule that works: the hazard must sit in the 1.4 s before the crash, because the cut starts at crash-1.4. Meteors do not spawn that early on most maps, so a gate/obstacle is the reliable hazard; a meteor-hit crash is the only way to get a meteor ring in the opening second.
- Delivered 30 Dec: ig30_mystic_303m.mp4 (Mystic Temple, 303 m NEW BEST).

## 28 Dec late: how to get a meteor in the opening second (confirmed)
In mode 3 (Meteor Survival) the first strike spawns at mode_t = 2.0 (clear_strikes sets strike_t = 2.0) and falls for exactly 1.4 s. Meteor body starts 45 m up at p = player.z - speed*1.5 - 6, i.e. ~30-36 m ahead, so it is in frame the whole way down. Next spawn is max(0.45, 1.5 - mode_t*0.012) later, so roughly one every 1.5 s.
=> Cut the clip at (crash - 1.15 s) and the fall + ground impact ring land inside the first second. Verified on Golden Harvest: 0.05 s fireball in sky, 0.35 s meteor low with impact ring on the track, 0.65 s impact flash.
Map ceilings in mode 3, centre lane: Sakura Canal dies at 62 m/3.0 s; Golden Harvest 152 m/4.0 s; Glacier 133 m/4.0 s; Impossible 100 m/3.15 s; Mystic 304 m/8.0 s; Sky Temple 14 s+ no crash.
Delivered 31 Dec: ig31_gh_meteor_152m.mp4 (Golden Harvest, 152 m, meteor opening).

## 28 Dec, prep for 1 Jan
Sunset Canyon (map 2), mode 3, centre lane, 21 s render -> crash 7.34 s at 292 m, 342 m map best. Look: purple sky, orange canyon walls, turquoise lagoon track, floating orange rocks. Meteor visible around 6.2 s and again at 7.0 s, so a cut starting 6.0-6.2 has a meteor inside the first second. Render kept as clips/ig01_sunset.mp4. Wake scheduled for 29 Dec 20:00 IST to cut, verify and send.
Cleaned /workspace/sr_capture from 726M to 389M by deleting the 15-17 Dec test renders.

## 29 Dec: 0.10.0 graphics upgrade shipped
- Code: patch_gfx.py applies the whole upgrade to a pristine main.gd with exact-string asserts.
  Run it on the raw repo file to rebuild the commit, and on build/main.gd (the capture copy) to render.
- Committed: 5005eb51 (main.gd + export_presets.cfg) and 3102a506 (version bump). Tag v0.10.0 at 3102a506.
  This repo publishes apk-latest ONLY on a tag push (refs/tags/v*); a main-branch push builds but does not publish.
- Live: https://github.com/SYEDABBA/slide-runner/releases/download/apk-latest/slide.apk
  57,395,396 bytes, sha256 4b46fbbe6167e90030f5cfd1a763e886779d83a1983dcecbfabb047f853e8d02,
  versionName "0.10.0" read from the downloaded APK's manifest; versionCode 24 from export_presets.
- GitHub commits go through the cloud browser: upload page + chunked base64 execute-js (script-file
  limit 256 KB, so ~140 KB base64 chunks), DataTransfer into the file input, then click Commit changes.
  Repo path for the game files is godot/godot/.
- What the upgrade adds: rain mood (particles, splashes, wet ground, blue grade, fog, light shafts),
  mirror-camera planar reflection on water (HIGH only), PBR materials, bevelled kerbs per chunk,
  MultiMesh skyline towers (HIGH), LOW/BALANCED/HIGH tiers with a device-based first-run default.
- Measured cost: HIGH tier renders the scene twice for the reflection. Software-GL render time went
  from ~5 s to ~12.5 s per second of footage. Max safe footage per bash call at HIGH is ~8 s.
- itch.io APK upload is blocked: the edit page only takes a file input, and the browser cannot supply
  the 57 MB local file (fetching it from GitHub in-page is CORS-blocked). Needs his phone, or an
  itch API key in the vault for a butler/API upload.

## 29 Dec, 1 Jan clip delivered
- ig01_sunset_meteor_crash.mp4: Sunset Canyon (map 2), mode 3, centre lane, cut at 6.19 s of the
  18 s render -> 3.42 s, crash 1.15 s in, 292 m, meteor fireball at 0.05 s, card legible at full res.
- Re-rendered on the 0.11.1 build (new look: kerbs, reflections). The capture copy is
  /tmp/cap_before_p3.gd + patch_godmode_p3.py + patch_godmode_p3b.py; rebuild it that way whenever
  the repo moves, because the repo file has no capture hooks.
- The run is deterministic: crash at 7.34 s / 292 m, same as the 28 Dec render.
- clips/ig01b.mp4 is the 18 s master for future Sunset cuts.

## 0.11.2 (29 Dec, result card) - shipped
- patch_godmode_p3c.py: result card rebuild. Applies to the repo's pristine main.gd (which already has p3 + p3b) - do NOT use /tmp/main_p3b.gd as the base, it has APP_CODE 26.
- Card: reason header (CRASH!/GAME OVER), distance 84 px, 4 rows at 34 px one per line, panel 200 px wide, res_badge at y=-34 so NEW BEST clears the header, over_title hidden while the panel shows.
- Verified with two renders: rc3.png (best already 292 -> no badge), best3.png (best_mode/best_map zeroed in user://settings.cfg -> badge). Restore settings.cfg after the zeroed test (backup at /tmp/settings.bak).
- 0.11.2: code 28, 57,405,684 bytes, sha256 db043e050f59aeac4dfa049634ed3795d8d4fc07d054911bbfaf6f0bd38ce907, verified versionName 0.11.2 from the downloaded APK.
- GitHub release page: the tag field is #release_tag_name (hidden input still works), title #release_name, body #release_body, then click "Publish release".

## 0.11.3 (29 Dec, phase 3b) - shipped
- patch_godmode_p3d.py on the 0.11.2 repo main.gd: blink vars + eye handles, fur material loop
  (body_a/head_a only - muzzle and nose keep default specular, boosting them blows out under bloom),
  lighter brown, lobby camera drift and closer framing.
- Capture build after any patch: python3 - /tmp/final_p3d.gd build/main.gd 20261215 with the three
  hooks (rng seed / --cap autotest / skip steering). Do not re-run prepare.sh, do not re-patch build/main.gd.
- Lobby render: xvfb-run -a -s "-screen 0 720x1280x24" tools/Godot_v4.3 --path build
  --rendering-driver opengl3 --write-movie /tmp/lob.avi --fixed-fps 24 --resolution 720x1280 --quit-after 96
  then ffmpeg -ss <t> frames. Lobby is on screen from ~1.5 s.
- 0.11.3: code 29, 57,407,308 bytes, sha256 7269cc4454a5ace7d96221dceee108b9a1ca3b8dabd441a6f71930a67b7fefb2.
- Open question sent to main: blink is subtle at phone size (eyes ~10 px); enlarging them is a style change.

## Face close-up camera (open, 30 Dec 14:08)
Goal: capture-only portrait camera showing eyes open vs blink. Not shipped, capture-only.
State: `/workspace/sr_capture/build/capture_drive.gd` `_portrait_pose()`; run with `./face.sh <name>`.
What is proven:
- The camera must ride with the mole. An unparented camera lags one frame: at 24 fps and ~15 m/s the
  player moves ~0.6 m per frame, so the aim point is a frame behind and the mole leaves the frame.
- Parenting to `player` also fails: the visible mole is not carried by `player`'s yaw, so the mole
  drifts to the frame edge as the player's idle yaw drift accumulates.
- Parenting to `rig` keeps the mole in frame (pe frame: mole visible left of centre, whole body, water behind).
- Remaining problem: rig-local offset 1.34 gives an apparent distance of ~6 m, not 1 m, so the head is
  ~45 px tall at 1080x1920. Suspect rig world scale != 1 (rig-local units are not metres). Fix: build the
  offset in world units and convert with the rig basis, e.g. camera.global_position = eye_mid + n*0.55 where
  eye_mid/n are world-space, then re-parent or set the local position via rig.to_local() AFTER scaling by
  the rig's global basis scale; or skip parenting and extrapolate the player's velocity by one frame.
Blink drive already works: holds blink_t=999 and fires blink_phase=0.085 at t>2.0.
Do not bump the version for this; nothing about it ships.

## RESOLVED 30 Dec 14:20 - face/blink frames from the lobby
No portrait camera needed. The lobby screen (state 0) already shows the mole facing the camera,
big enough to crop. Recipe:
1. `capture_drive.gd` flags `--lobby` (calls `main.call("show_ready")` once at t>0.6, then leaves it
   alone so the lobby camera settles - do NOT re-assert it every frame, that freezes the camera
   mid-transition and you get a green/blue empty frame) and `--blink` (holds `blink_t=999`, sets
   `blink_phase=0.085` inside a fixed window and 0.0 outside it).
2. `./blink.sh <name>` renders 3.6 s at 1080x1920 and extracts frames 0-86 to /tmp/bl_<name>/.
   Frame n is t=n/24. The lobby camera settles around t=2.0.
3. Open frame = n=60 (t=2.5, last frame before the window), blink frame = n=62 (t=2.58).
   Crop (330,740,790,1180), upscale ~2x, put side by side. Eyes read as round highlights when open
   and as a thin dark line when shut.
Output kept: `eyes_lobby_pair.png`, `lobby_face_full.png`.
Blink maths for reference (src_0134.gd ~6134): eye_s = 0.10 + abs(bk*2-1)*0.90 with bk = blink_phase/0.17,
so blink_phase=0.085 -> eye_s=0.10 (shut), blink_phase=0.0 -> 1.0 (open).

## SHIP 0.12.16 - DONE 30 Dec 14:30 (upload page, commit 927522c, tag v0.12.16)
Source: `/workspace/sr_capture/src_0135.gd` (p15.py output, render-verified as sp_chk.png).
Chunks ready in the workspace box: /tmp/b16_0..4.js + /tmp/bc16_0.js (export_presets code 46, name 0.12.16).
Blocker seen: on https://github.com/SYEDABBA/slide-runner/edit/main/godot/godot/main.gd the
file-input change (attach.js) reported inp=2 and the File size 362197, but the editor kept
"Commit changes" disabled - it never registered the change, so there was nothing to commit.
Next attempt, in this order:
1. Try the upload page instead: https://github.com/SYEDABBA/slide-runner/upload/main/godot/godot
   - that page commits uploaded files directly and does not need the editor to notice a change.
   File name must stay main.gd and export_presets.cfg.
2. If that also fails, try dragging onto the editor's drop zone by dispatching a DragEvent with the
   DataTransfer on the .cm-editor element, not the hidden input.
3. Verify the commit landed by reading the blob page for "func sp_card" before tagging.
4. Release: tag v0.12.16, name "0.12.16 - events and spin", body = the phase 14 bullet list.
5. CI: android.yml publishes apk-latest on the tag; confirm run success, then download the APK and
   check versionName 0.12.16 / code 46, byte size and sha256 before reporting.
Also bump `const APP_CODE := 45` -> 46 in main.gd (the in-app update check) - not done yet.

## Ship flow that works (30 Dec)
1. Generate chunks: 120,000 base64 chars each, shape
   `window.__q = window.__q || {}; window.__q["main.gd"] = window.__q["main.gd"] || []; window.__q["main.gd"][i] = "...";`
   plus one for export_presets.cfg under `window.__q["export_presets.cfg"][0]`.
2. Acquire a cloud browser on https://github.com/SYEDABBA/slide-runner/upload/main/godot/godot
   (the EDITOR's file input silently ignores the change; the upload page takes it).
3. execute-js each chunk, then attach.js, check the Commit button is enabled, set
   #commit-summary-input, click the Commit button.
4. Verify the raw file: curl raw.githubusercontent.com/.../main.gd | grep for a new symbol, and check
   export_presets version lines.
5. releases/new -> #release_tag_name, #release_name, #release_body, click #release_target_commitish_main,
   then the Publish release button.
6. Poll https://api.github.com/repos/SYEDABBA/slide-runner/actions/runs until the tag run is completed
   (~4 min), then download apk-latest and read versionName out of AndroidManifest.xml.

## 0.12.19 state (30 Dec 23:05)
- Shipped source of truth: `ship/main.gd` (== `src_0139.gd`, camera patch applied to the pristine repo file).
- `ship/ep.cfg` = repo export_presets with version/code 49, version/name 0.12.19.
- Commit 416b7e0, release v0.12.19, CI run 52802964916.
- Capture copy for renders: `python3 mk_cap.py ship/main.gd build/main.gd` (already done).
- Owed: APK verify (expect 0.12.19 / 49) + Glacier map 5 mode 4 ~9 s clip.
- Do NOT scale the character and do NOT tighten fov further - parent rejected both.

## 0.12.21 state (31 Dec 00:11)
- Shipped source of truth: `ship21/main.gd` (== `src_0145.gd`), ep `ship21/ep.cfg` (0.12.21 / 51).
- Commit 1788cd92, tag/release v0.12.22, APK verified versionName 0.12.21 code 51.
- Lesson: tag only AFTER the commit is confirmed on main, and never reuse an existing tag
  name for a new build (v0.12.20/v0.12.21 both got burned that way).
- Lesson: the commit button on the upload page needs a trusted click (cloud_browser click on
  the button ref); execute-js .click() silently does nothing.

## SFX audit for the next build (31 Dec 00:25, read-only)
Existing cues in ship22/main.gd: ui(29 calls), coin(20), boost(11), whoosh(9), smash(7),
land(6), crash(5), play(3), woohoo(1), splash(1), notify(1). Synth helpers: make_wav(5793),
synth(f0,f1,dur,vol,noise,rate)(5806), build_audio(5821), play_sfx(5876).

Gaps worth fixing (music stays untouched):
1. JUMP IS SILENT. The jump only sets `vy = 10.0` / `py = 0.02` at ~6898; nothing calls
   play_sfx. Add a short upward blip there (and a different, brighter one for the double
   jump if djump has its own branch).
2. claim_pass (3928) and claim_mission (4507) both play "coin" - a reward claim should have
   its own two-note rise ("reward") so it reads differently from picking up a coin.
3. Locked / unaffordable taps currently fall back to "ui" - a soft "denied" cue would make
   the locked state audible (check the store, skins and pass locked paths).
Do not touch make_music(5849) or any music path.

## Ready to ship next (31 Dec 01:00)
- `src_0149.gd` = ship24/main.gd + arrow pads as soft glass circles (radius 999, 2 px rim,
  glow, hover/pressed darker) and the two run bars on the kit (speed_bar -> uk_bar_bg +
  uk_bar_fill(UK_CYAN), energy_bar -> uk_bar_fill(UK_GOLD)). Visual only.
- Rendered `padchk` (4 s, mode 4, map 5): no script errors, bars clearly on the kit.
  The pads sit at bottom-left with modulate alpha 0.6 and were not obvious in the frame -
  check `pads_crop.png` before committing; if they are invisible in play, the styling is
  harmless but say so in the report rather than claiming a visible change.
- To ship: mk_cap -> verify -> ship dir with ep version/code 55 and name 0.12.25 ->
  upload -> trusted commit click -> confirm sha -> release tag v0.12.26 -> wait for the TAG
  run -> download apk-latest -> read versionName/versionCode -> report version + sha256.

## Screen audit before the next build (31 Dec 01:22)
- SELECT MAP modal: custom dark panel with gradient preview strips, but the rows are small
  (15 px text) and the Select / Preview buttons are plain default Buttons. Best candidate for
  the next kit pass: row cards with the kit radii, 20 px titles, pill Select/Preview, best
  distance on its own line, locked maps dimmed at 0.55.
- MODES and ROOM captures did not open (the run crashed at 44 m and the result card covered
  the frame). The harness starts a run in --cap mode, so any modal capture has the crash card
  behind it; treat that as a capture artifact, not a z-order bug.
- Screenshots: trio2.png (maps | modes | room), shot_maps.png.

## Current state (31 Dec, after Phase 32)

Shipped and verified from the downloaded APK (versionName / versionCode read out of AndroidManifest.xml,
sha256 of the file that apk-latest serves):

| version | code | tag | what |
|---|---|---|---|
| 0.12.27 | 57 | v0.12.29 | MODE SELECT on the kit + MODE_COL crash fix |
| 0.12.28 | 58 | v0.12.30 | ROOM / FRIENDS sheet, MIC toggle dropped |
| 0.12.29 | 59 | v0.12.31 | FRIENDS / STATUS sheet |
| 0.12.30 | 60 | v0.12.32 | SETTINGS sheet (pills, sliders, sections) |
| 0.12.31 | 61 | v0.12.33 | STORE sheet |
| 0.12.32 | 62 | v0.12.34 | SKINS sheet + store payment note fits |
| 0.12.33 | 63 | v0.12.35 | STREAK & MISSIONS |
| 0.12.34 | 64 | v0.12.36 | SLIDE PASS text |

Live link: https://github.com/SYEDABBA/slide-runner/releases/download/apk-latest/slide.apk
The APK served there on 31 Dec was 0.12.34 / code 64,
sha256 c868c883ecde87f28675b378634f49f0f6a49d86b6c7e0e0162483aa0269f8ea, 57,439,608 bytes.

Gotcha that cost a build: the upload page sometimes attaches zero-byte files. Always read the sizes of the
attached rows before pressing Commit (main.gd ~380 KB, export_presets.cfg 1,587 B). A commit of empty files
fails CI with "Invalid export preset name: Android" and a RefCounted script error.

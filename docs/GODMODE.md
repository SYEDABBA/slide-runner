# Project God Mode - Slide Runner UI/UX overhaul

Syed's brief: agent_chat 29 Dec 19:24 (7.5 KB). Nine phases; main wants Phase 3 first
(lobby + profile HUD + PLAY button + matchmaking transition) as the first deliverable,
then phases 4-7 one build at a time. Hard rules from him: never break gameplay, no fake
buttons, no fake matchmaking, no mockups - real implementation. Size is free up to 300 MB.

## Phase 1 audit (done 29 Dec)
Every system in the brief already exists as real code in main.gd (8.6k lines, 292 funcs):
- lobby: build_lobby (3D scene) + build_lobby_ui (control layer)
- profile: build_profile/open_profile/refresh_profile; level_info() and rank_tier() already
  compute level/XP/rank from total_dist, runs_total and best
- loadout, maps, modes, skins, store, Slide Pass (open_pass/refresh_pass), streak + missions
  (build_streak, roll_missions, mission_claimable), spin/events (open_spin), board,
  multiplayer room (build_room/refresh_room, net_connect), emote wheel, settings, login
- 62 Button.new(), 83 Label.new(), 20 StyleBoxFlat, 14 Panel.new(), 91 play_sfx() calls
- existing helpers to build on: glass_box(), glass_style(), nav_card(), ulabel(),
  icon_dot(), diamond_icon(), tap_area(), make_modal(), make_toggle_row(), make_slider_row()

So this is a visual/UX overhaul, not new screens. Nothing in the brief needs a new system,
except matchmaking presentation around the existing net_connect path.

## Phase 2 design system (tokens to use everywhere)
- Base #0B1020, panel glass #121A2E at 0.72 alpha, hairline #FFFFFF at 0.08
- Accent orange #FF7A1A (PLAY / primary), cyan #35E0FF (secondary), gold #FFC24B (rewards),
  magenta #FF4FD8 (emotes), text #EAF0FF, muted #9AA8C7, success #3BE08A, danger #FF4D6D
- Type scale 15 / 20 / 26 / 34 / 46; headings use the same face, weight via size only
- Radii: panels 22, cards 18, pills 999; shadow 12 px at 0.35 alpha, no hard outlines
- Spacing grid 8 px; touch targets >= 48 px; safe-area insets respected
- Motion: 180 ms ease-out for taps, 320 ms for panel transitions, 900 ms XP bar fill

## Phase 3 targets (next build)
1. Profile card top-left: avatar in a rank ring, name, level chip, XP bar that animates on
   change, rank badge with a soft glow, online dot.
2. PLAY button as the hero element: full-width gradient pill with depth, press animation,
   glow pulse; on press -> matchmaking overlay (real net_connect path, real status text,
   real cancel), then a smooth transition into start_game().
3. Lobby 3D: character idle (breathing, blink, slow turn), key light + rim light, floating
   particles, gentle camera drift.
4. Entrance animation for the HUD cards; keep every existing button wired as it is now.

## How to see the lobby while building
render_nogod.sh always passes --cap (straight into gameplay). For a lobby frame, run Godot
directly: xvfb-run -a -s "-screen 0 720x1280x24" tools/Godot_v4.3 --path build
--rendering-driver opengl3 --write-movie /tmp/lob.avi --fixed-fps 24 --resolution 720x1280
then ffmpeg a frame out of /tmp/lob.avi. The lobby is the boot screen, so frames from
~1.5 s show it. Verified 29 Dec: it renders, but the SIGN IN modal sits on top of the lobby
on a fresh profile. To see the lobby HUD itself, either write signed_in=true into
user://settings.cfg (section e) before the run, or add a driver step that presses
"Play as Guest". The 3D lobby behind the modal is already visible this way.

## Phase 3 shipped (29 Dec)
- 0.11.0 (code 26) and 0.11.1 (code 27) are live at apk-latest. 0.11.1 size 57,402,396,
  sha256 5464ba6e2f37ad3526fbaeb90de5e354658f433197a45462bb0a83fe8cf1077a, versionName read
  from the downloaded APK.
- In the build: uk_* design kit, new profile card, Slide Pass vertical stack, hero PLAY at full
  width, matchmaking transition card (reads live net_status), vignette, lobby dim, hero key/rim
  lights plus a glow pool, slow idle rotation, deeper breathing, entrance animation.
- Patches: patch_godmode_p3.py (phase 3) and patch_godmode_p3b.py (hero lighting, PLAY width,
  text sizes, dim) both run from the current repo main.gd with exact-string asserts.
- LESSON: an unasserted str.replace in patch_godmode_p3.py silently skipped the PLAY resize, so
  0.11.0 shipped with the old small button while the local render showed the new one. Every
  replacement in a patch must assert. And always render the frame from the file that will be
  committed, not from a sibling copy.

## Next (phase 3b+)
1. Character: blink, better materials, subtle camera drift, emote preview on the hero.
2. Phase 4: Slide Pass, missions, events, store, vault, emotes screens onto the uk_ kit.
3. Phase 5: room/matchmaking screens, friends/status.
4. Phase 6/7: animation polish, then performance pass (draw calls, particle budgets).

## Phase 3b shipped (29 Dec, 0.11.3)
- patch_godmode_p3d.py: blink (eye scale dip every 2.4-5.3 s), softer fur material, lighter
  fur colour (0.31,0.22,0.17), gentle lobby camera drift, hero framed closer (cam z 4.35, y 1.58).
- Verified: lobby renders with `--quit-after N` (Godot movie maker) then ffmpeg frames; blink
  proven by a capture-only print showing eye_s 1.0 -> 0.12 at t=2.24 and t=5.87.
- 0.11.3: code 29, 57,407,308 bytes, sha256 7269cc4454a5ace7d96221dceee108b9a1ca3b8dabd441a6f71930a67b7fefb2.
- LESSON: after patching build/main.gd, rebuild it from the patched REPO file with the three
  capture hooks (rng seed, --cap autotest, steering skip) instead of re-running prepare.sh
  (2 min) or re-patching an already patched copy (anchor asserts fail).
- LESSON: GitHub upload page - the DataTransfer script only stages files when the adds are
  separate statements with intermediate length checks; a one-liner inside try/catch staged 0
  files and a second dispatch duplicated the entries (remove extras before committing).

## Phase 4 plan (next build)
Screens to move onto the uk_ kit, in this order (each one render-checked before commit):
1. Slide Pass (refresh_pass, 46 lines, 3504): vertical tier stack already shipped in phase 3;
   add tier progress bar + claim button states on uk_card, locked tiers dimmed.
2. Missions/streak (refresh_streak, 4669): mission rows on uk_card, claim pill, progress bars.
3. Store (refresh_store, 163 lines, 3579): item cards on uk_card, price pills, owned state.
4. Vault/emotes (build_emotes 1181 / refresh_emotes 1192, emote wheel 8602): grid cards.
Rules: every Button keeps its existing signal wiring; no fake states; render the frame from the
file that will be committed; patch with asserted anchors only.

## Phase 4a shipped (29 Dec, 0.12.0)
- patch_godmode_p4a.py on the 0.11.3 repo main.gd: Slide Pass header card (SLIDE PASS kicker,
  TIER n/30 at 34 px, XP/coins/diamonds chips), styled progress bar (uk_bar_bg/uk_bar_fill),
  premium unlock pill, track cards with kit radii + locked tiers at modulate 0.55, claim buttons
  as pills with gold CLAIM, real claimed-count footer (pass_cf/pass_cp sizes).
- LESSON: a Panel in a VBox needs custom_minimum_size; with 0 height its child VBox draws over
  the next sibling (the first render had TIER 1/30 overlapping the premium button).
- Modal render hook: build/capture_drive.gd now honours --open=<name> and calls open_<name>()
  after 1.2 s, so any modal can be captured: --quit-after 120 -- --open=pass (no --cap).
- 0.12.0: code 30, 57,409,784 bytes, sha256 2c5b715e5d3c6373b730ca8c7972ba85f2a8ca4460c0157b76bc7febbb316491.
- Gameplay smoke render with the patch: 295 m run, result card + NEW BEST (best was 292) correct.

## Phase 4 remaining
2. Missions/streak (refresh_streak, 4669): rows on uk_card, claim pill, progress bars.
3. Store (refresh_store, 3579): item cards, price pills, owned state.
4. Vault/emotes (build_emotes 1181 / refresh_emotes 1192, wheel 8602): grid cards.

## Phase 4a.1 (29 Dec, 0.12.1) - Slide Pass readability, parent feedback
- patch_godmode_p4b.py on /tmp/p4a.gd: tier cards 276x250 (3 per screen instead of 4.5),
  TIER label 26, reward label 20, icon 56, claim pill 160x48 font 18, scroll height 262,
  NEXT REWARD card from pass_reward(t+1, false) (real data), pass panel anchors 0.045-0.63 so
  the modal fits its content instead of leaving an empty block.
- 0.12.1: code 31, 57,410,640 bytes, sha256 012d8fe18440f1930add8cdacbe524c0442dccdc2de9c303fceb2de60eeb9fd4.
- Parent still wants: missions/streak, store, vault/emotes on the kit.

## Phase 4b shipped (29 Dec, 0.12.2)
- patch_godmode_p4c.py on the 0.12.1 repo main.gd: streak card (dark glass, tier colour border,
  "%d day streak" at 34 px), info + section labels at 15 px muted, milestone rewards as four
  cards (real reward text, claimed highlighted), recover-streak pill, mission cards with name,
  progress bar (cyan, success green when complete), reward line, and honest pills
  (CLAIM gold / In progress / Claimed). streak_panel anchors 0.045-0.735 so it fits content.
- LESSON: a plain Panel does not lay out its child; a wrapping Label inside it collapses to a
  1-character column. Use PanelContainer for any card that holds wrapping text.
- 0.12.2: code 32, 57,413,140 bytes, sha256 bf3ee8b9b47768ae8236dae3db204bea7dce218c17070f6e1a9b6b7b0b6b4b8d.
- Gameplay smoke render on the same build: no script errors.
- Left in phase 4: store, vault/emotes.

## Phase 4c shipped (29 Dec, 0.12.3)
- patch_godmode_p4d.py on the 0.12.2 repo main.gd: wallet card (YOUR WALLET / COINS / DIAMONDS),
  tabs as pills with the active one in orange, ad rows with cyan and green hairline cards,
  store_btn restyled once so every pack, weekly and gold row matches, headings + footer at 15 px.
- 0.12.3: code 33, 57,415,340 bytes, sha256 1b16579b6e7f13cba05e1f267838f3eeba18d6640b6f6cbbfcda00e68cc0948d.
- Left in phase 4: vault/emotes.

## Phase 4d shipped (29 Dec, 0.12.4) - phase 4 complete
- patch_godmode_p4e.py on the 0.12.3 repo main.gd: emote cards with each emote's colour as the
  border and a PLAY pill, entry cards with honest ACTIVE / SELECT / Locked states (locked dimmed
  at 0.62, lock reason kept), panel anchors 0.045-0.655 so the right-side panel fits its content.
- Emote panel opener is emote_pressed(), not open_emotes(); capture_drive.gd now falls back from
  open_<name> to <name> so --open=emote_pressed works.
- 0.12.4: code 34, 57,417,140 bytes, sha256 c3d4f7a344f46e6122d80613640fde3b6dde2b8454b297bea912ccb93e05617f.
- Phase 4 done: Slide Pass, missions/streak, store, emotes all on the kit. Next: phase 5 (room /
  matchmaking / friends), phase 6 animation polish, phase 7 performance.

## Phase 5a - room / friends screen (0.12.5)

- `patch_godmode_p4f.py` on the 0.12.4 repo file. Same recipe as p4a-e: raw file in, exact-string
  anchors out, every replacement asserted.
- Panel anchors 0.045-0.56 so the modal hugs its content instead of a fixed 0.6 tall box. If LAN
  rows or chat lines grow later, raise the bottom anchor or the content will clip.
- What changed: room-code field + JOIN / CREATE ROOM pills, RACE WITH ROOM + MIC + SHARE CODE on the
  kit, in-room card, NEARBY header, chat log and send row.
- What did NOT change: every button still calls the same relay / LAN function as before. This was a
  restyle only, no networking logic touched.
- Lesson: the panel's own height is the thing that breaks first on a phone. Check the anchor pair
  against real content, not against the previous phase's numbers.

## Phase 6a shipped (29 Dec, 0.12.6)
- patch_godmode_p6.py on src_0125.gd (pristine repo file) -> src_0126.gd. Three asserted anchors:
  1. chase camera: after `var want := Vector3(curve(bz) + lat, wy, bz)` add `want.x += sin(run_time*0.83)*0.13`
     and `want.y += sin(run_time*1.21+0.7)*0.08` (drift, then the existing lerp absorbs it).
  2. ring sheen: before `var bob := sin(run_time * 2.0) * 0.06` pulse
     `ring_mat.emission_energy_multiplier = 0.20 + 0.10 * (0.5 + 0.5 * sin(run_time * 1.7))`.
  3. room modal: `room_panel.anchor_bottom = 0.56` -> `0.34` so Close sits under the send row.
- Render recipe for the room modal: `--open=room_force` (capture_drive calls open_modal(room_panel));
  plain `--open=room` does nothing because there is no `open_room` method.
- LESSON: `room_box.get_combined_minimum_size().y` returns ~3548 design px (autowrap label + scroll
  container), so measuring content to size the modal does not work. Tune the anchor and read the render.
- LESSON: with anchors 0.045-0.34 the modal hugs content; chat log scrolls inside, so more messages do not
  push Close off screen.
- 0.12.6: code 36, 57,419,644 bytes, sha256 f29a0ec89822cc4e548e76f9a350e9fe6bef5870b01c75dcb0875c96a03ba171, run 159.

## Phase 7 shipped (29 Dec, 0.12.7)
- patch_godmode_p7.py on src_0126.gd -> src_0127.gd. Three asserted anchors, one line each in
  add_box / add_sphere / add_cyl: `mi.visibility_range_end = 130.0 if <small> else 220.0`
  (box: size.length() < 4.0, sphere: r < 1.0, cyl: h < 5.0).
- Measured on the real build, same seed, 4 s runs (PERF lines from build/capture_drive.gd, capture-only):
  Neon draw calls 415-461 -> 242-268; Sakura 456-505 -> 285-289. Primitives 19-22k -> 14-16k (Neon),
  40-43k -> 30-31k (Sakura). Frame diff vs before: mean 1.2-1.7 of 255, <1.5% pixels differ (fog/glow only).
- A blanket 130 m range on every mesh gives ~50% fewer draw calls but risks landmarks popping in, so
  small props got 130 m and everything else 220 m. Checked on Neon and Sakura, both clean.
- capture_drive.gd now prints `PERF t=.. draw_calls=.. objects=.. nodes=.. primitives=..` twice a second.
  That file lives only in build/ and is never committed.
- 0.12.7: code 37, 57,419,896 bytes, sha256 a848e8411713521080ece379a11ae3a842619cc070fd93f4b2fcf5e395a72e6f, run 161.

## Phase 7b - MultiMesh measurement (29 Dec, not shipped)
- Probe (capture-only, build/capture_drive.gd `_probe()`): 657 MeshInstance3D in the Neon scene at t=3 s,
  134 of them the gold coin colour (1.00,0.85,0.10). Next biggest groups: cyan 115, pink 103, dark 72.
- Direct A/B: same run with `coin.visible = false` (measure only, never shipped) gives 203-221 draw calls
  against 242-268 with coins, so coins cost about 45 draw calls in frame (~17%), not the ~40% first guessed.
- Coins are gameplay obstacles: each one is an entry in `obstacles` with w/d, it spins via `spinners`, it is
  collected on contact and smashed on a smash hit. Batching them into a MultiMesh means rewriting spawn,
  spin, collect and removal - gameplay code, which is off limits.
- Decision: not worth it. ~17% is small for touching coin logic. Remaining bigger lever is the planar
  water reflection pass (renders the world twice), but that is a visible look change and needs main's call.

## Phase 8a shipped (30 Dec, 0.12.8)
- patch_godmode_p8.py on src_0127.gd -> src_0128.gd. Two asserted anchors:
  1. lobby mode pill: badge 228 -> 222 wide, `card_mode` font 20 -> 17, `clip_text = true`, size 198x28.
     Long names (Meteor Survival, Open World Social, Canal & Farm Rush) used to run to the pill edge.
  2. profile card: XP label y 98 -> 104 so its outline no longer sits on the progress bar's bottom edge.
- LESSON: both defects were invisible in the 390 px frame and obvious in a 3x crop of the full 720x1280
  render. Crop and upscale the card you changed before calling it done.
- Cross-map check of the 0.12.7 culling (same seed, 4 s runs, no script errors):
  Sunset 392 -> 242 draw calls, Glacier 380 -> 232, Sky Temple 440 -> 277, frame diff 0.68-1.31 of 255.
- 0.12.8: code 38, 57,420,216 bytes, sha256 6a44bb258843a04d996eacdc4fa694570c092b058203a11ff9d16e3bcb0df4c0, run 163.

## Phase 9a shipped (30 Dec, 0.12.9)
- patch_godmode_p9.py on src_0128.gd -> src_0129.gd. Six asserted anchors:
  1. LAN row wrapped in a kit PanelContainer (cyan 25% border, radius 16), name font 20 -> 17, INVITE
     becomes a 110x44 cyan pill at font 15 instead of a default-theme button.
  2. In-room card shows the count: "IN ROOM (2): ..." instead of "IN ROOM: ...".
  3. Chat gets a "CHAT" header and its own card (black 28%, radius 14); placeholder lives inside the card.
  4. LAN list sits in a fixed 104 px ScrollContainer; chat in a fixed 76 px one, so the modal height no
     longer depends on how many friends or messages exist.
  5. lan_refresh collapses the LAN block (0 px) and drops the panel anchor to 0.40 when nobody is found,
     and opens it to 104 px / 0.48 when someone is. No empty band either way.
- Capture hook: `--open=room_demo` in build/capture_drive.gd injects two fake LAN peers and three chat
  lines before refresh_room, so the populated state can be rendered. Capture-only, never committed.
- LESSON: `csb` was already taken in refresh_room (the chat input stylebox from phase 4f) - a second
  `var csb` is a parse error, and the render shows 131 script errors. Name every new stylebox uniquely.
- 0.12.9: code 39, 57,421,908 bytes, sha256 221c26a88c81e469fc02578f1c82240b91be55f8ccb69f393288d334cb532328, run 165.

## Phase 10a shipped (30 Dec, 0.12.10)
- patch_godmode_p10.py on src_0129.gd -> src_0130.gd. Four asserted anchors:
  1. `friends_panel` / `friends_box` vars next to the room vars.
  2. `build_friends(layer)` called from the room builder, panel anchor 0.05-0.38.
  3. The NEARBY header becomes an HBox: the label on the left, a "FRIENDS / STATUS" pill (cyan, radius 12)
     on the right that calls `open_friends()`.
  4. `build_friends` / `open_friends` / `friends_section` / `refresh_friends` inserted before `func room_pressed()`.
- Honest-data rule: the screen reads only state the game already keeps - `net_peers`, `net_lan`
  (with last-seen age), `level_info`, `rank_tier`, the room code. Nothing is invented, and a plain line
  says an account-based friends list is not connected yet. No networking code was touched: read-only view.
- Capture hook: `--open=friends_demo` in build/capture_drive.gd seeds two demo peers (Aman 2 s, Riya 5 s)
  before refresh_friends. Capture-only, never committed.
- LESSON: an anchor picked before the content exists leaves a large empty band. Render the panel both empty
  (`friendsc.png`) and populated (`friends_democ.png`) every time, then crop and upscale the card to judge it.
- 0.12.10: code 40, 57,424,264 bytes, sha256 c51786d90a16a6f0458f2c08953640e6118de206f143204e8507ebddde40fc7b, run 167.

## Phase 11a/11b shipped (30 Dec, 0.12.11 + 0.12.12)
- Sweep: rendered every screen that had never been checked at full resolution - loadout, mode select,
  maps, skins, settings, profile, spin, ranking - at 720x1280, then cropped and upscaled the changed card.
- Found: loadout / settings / ranking / spin pinned to 88% of the screen with a dead band under short
  content; skins rows clipped their right-hand buttons ("Equipped", "Buy 150" cut off) because the name
  label's minimum width was the whole string; a 40 px badge drew at 56 px (IconArt ships a 56 px min size)
  and overlapped the label; the profile panel was a fixed 680 tall so CLOSE hung below its bottom edge.
- 11a: `fit_modal(p, content)` + `fit_apply`. Measures the content, sizes the panel, still capped at 0.88
  so long lists scroll. Re-fits on `content.resized`, so it settles after the first layout pass.
  GOTCHA: the modals hang off a CanvasLayer, so there is no parent Control to ask for the screen height -
  derive it from the panel's own anchored span (`size.y / (anchor_bottom - anchor_top)`), never assume 720.
  GOTCHA: `Control.size` can never go below `get_combined_minimum_size()`, so an IconArt child set to
  56 px min inside a 40 px panel overflows and overlaps its neighbour. Zero it in badge_icon.
- 11b: profile sizes to its content, takes the full width in portrait, name field has a visible box,
  one caption per achievement badge instead of a run-on line, rows use the width they are given.
- 0.12.11: code 41. 0.12.12: code 42, 57,426,932 bytes, sha256 62565f1de0f590e76e5c5f5f41b07f92753ef3a80102a2a3ccd3af74c565cb12, run 171.
  The 0.12.11 tag's build was superseded (concurrency), so apk-latest is 0.12.12 and carries both changes.

## Phase 12 shipped (0.12.13)
- Swept the modals that were never checked at full resolution: slide pass, store, streak, sign-in,
  island ranks, mode select. Pass / store / streak / sign-in / mode are fine; island ranks was the outlier.
- ISLAND RANKS was a full-height panel with ~70% dead band under six rows -> `fit_modal(ow_lb_panel, ow_lb_box)`.
- `fit_modal` default cap 0.88 -> 0.86, so Close clears the phone's gesture bar with ~7% margin each side.
- Skins rows: the middle button showed the raw variant name ("Original") with no explanation; it now reads
  "Colour n/3" and the equipped state reads "Equipped" instead of "On". GUARD: `skin_var` can be shorter than
  SKINS, so the text must test `i < skin_var.size()` or it indexes out of bounds (that render failed once).
- 0.12.13: code 43, 57,426,860 bytes, sha256 88bf2cdce1d394087a614e2511785ff98d6ceca830b37e8e54ab46b8003a2081, run 173.

## Phase 13 shipped (0.12.15)
- Eyes: whites 0.070 -> 0.078, pupils 0.035 -> 0.038 (~11%). Same centres, same proportions.
  There is no close-up camera in the pipeline: the chase camera looks at the mole's back, so a face
  before/after still has to be produced with a capture-only portrait camera if it is ever needed.
- Water reflection: SubViewport 0.5 -> 0.34 of the screen, refreshed every other frame, refl_amt 1.0 -> 0.55.
  Measured per frame over a 4 s Sakura run at HIGH tier: 517.8 -> 397.4 draw calls, 62,751 -> 47,769 primitives.
- GOTCHA: `SubViewport.UPDATE_ONCE` set from _process did not render at all here (the mirror silently
  stopped; draw calls fell to the no-reflection baseline). Drive the mode explicitly on both parities:
  UPDATE_ALWAYS on even ticks, UPDATE_DISABLED on odd ticks.
- GOTCHA: sampling draw calls at a fixed 0.5 s / 0.25 s cadence always lands on the same frame parity, so a
  half-rate pass looks like it is off. Sample every frame inside a 1 s window to get a true average.
- GOTCHA: the upload chunks are 120 KB of base64 each; a 360 KB main.gd needs FIVE chunk files. Uploading
  four truncated the file at 360,000 bytes, the export failed (run 174/175), and the tag had to move on.
  Count the chunks the generator prints and upload exactly that many.
- 0.12.14: build failed (truncated upload, my mistake). 0.12.15: code 45, 57,426,728 bytes,
  sha256 7a57888698f63913792b7fde671d4eb75fa1f6e18b004fb5b5e41047038e4638, run 177.

## Phase 14 built, NOT shipped (30 Dec 14:30)
- `p15.py` on src_0134.gd -> src_0135.gd. `refresh_spin()` rewritten onto the kit with three new
  helpers (`sp_card`, `sp_pill`, `sp_label`); every anchor asserted. Gameplay, wheel logic, spin
  rewards and audio untouched - this is the screen's look only.
- What changed: LUCK ROYALE header card with voucher/diamond chips, royale wheel in its own cyan card
  with two pills (1 voucher / 40 diamonds, dimmed when unaffordable), FREE DAILY SPIN as an orange hero
  card with a big pill, POSSIBLE REWARDS card, and the events placeholder kept word for word.
- Render check: `--open=spin`, frame 60, 720x1280, zero script errors. Kept as `sp_chk.png`.
- SHIP BLOCKED: the GitHub web editor did not take the uploaded file in this session - after the
  file-input change the editor's "Commit changes" button stayed disabled, so there was no diff to
  commit. Nothing was committed; apk-latest is still 0.12.15. Chunks for the retry are in the
  workspace box at /tmp/b16_0..4.js (main.gd, `window.__q["main.gd"][i]` shape) and
  /tmp/bc16_0.js (export_presets, code 46 / 0.12.16); the plain editor flow is in NEXT_RUN.md.
- SHIPPED 30 Dec 14:30 via the upload page (NOT the editor): commit 927522c, tag v0.12.16, release
  https://github.com/SYEDABBA/slide-runner/releases/tag/v0.12.16. CI runs #178 (main) and #179 (tag).
  LESSON: the file editor's hidden file input silently ignored the change (Commit stayed disabled);
  https://github.com/SYEDABBA/slide-runner/upload/main/godot/godot accepts the same DataTransfer and
  commits straight away. Use that page from now on for every main.gd upload.
- Verified 30 Dec 14:37: Actions run 52716714164 (v0.12.16) success 09:03Z; committed main.gd is
  362,197 bytes and contains `func sp_card` + `LUCK ROYALE`; apk-latest is 57,428,380 bytes,
  sha256 ef3064aabf7f81444a9e2ead768cffe221a2238d2d02465f7d4a8e3888e61282, versionName 0.12.16 read
  from AndroidManifest.xml (versionCode 46 is configured, not read from the binary).

## Phase 15 shipped (0.12.17) - reward pop, rank up, nearby cue
- `p16.py` on src_0135.gd -> src_0136.gd, eight asserted anchors:
  1. `reward_pop(txt, col)`: label at screen centre, scale 0.6 -> 1.12 with BACK/EASE_OUT over 0.18 s,
     then drifts 74 px up while fading over ~1.1 s, then frees itself.
  2. `rank_up_pop(tier, col)`: 460x190 card, tier-coloured border + shadow glow, RANK UP kicker at 15 px,
     tier at 40 px, scales in over 0.26 s, holds 1.7 s, fades 0.45 s, plays `play`.
  3. `reward_pop` wired into claim_pass (coins + diamonds text built from the real reward dict),
     claim_mission, do_spin and do_royale.
  4. rank-up check at run end: `old_rank` captured before the best-distance block, compared after
     `check_milestones()`, so it fires only when rank_tier() actually changes.
  5. two new synth cues: `match` (520->980 Hz) and `notify` (1050->1500 Hz).
  6. `notify` plays when `lan_poll` sees a peer IP it has not seen before, with a toast naming them.
- Sound audit: the matchmaking cue already existed (`play_sfx("play")` in mm_start) - left alone.
  There was no notification cue at all; that is the one added here.
- Render check: capture-only `--pop` flag calls reward_pop at t=1.4 and rank_up_pop at t=2.6 in the lobby;
  frames 36/48/66/72 show the gold "+200 coins" pop and the RANK UP / GOLD card. Zero script errors.
  Kept as `popgrid.png`. NOT verified by claiming a real pass tier on a phone.
- 0.12.17: code 47, 57,431,948 bytes, sha256 58075afd03ca6191c3f57e9c4c5ebd9b6a833f11636fa99f27a8a70f7f2669d0,
  versionName read from the downloaded APK, Actions run 52718967031 success.

## Phase 16 shipped (0.12.18) - inspection and preview were already there; preview is now labelled
- Audit before building: character inspection ALREADY exists (`_unhandled_input`, state 0 and no modal:
  a horizontal drag sets `hero_vel` and `hero_yaw`, so the mole turns). Cosmetic preview ALSO exists:
  the row's Try button calls `try_skin(i)` -> `view_pre = i` -> `apply_skin()` -> `view_skin()` picks the
  previewed skin, and `close_modal()` reverts it. Neither needed new mechanics.
- What was missing was the wording: the previewed row only got a "> " prefix, so nothing said "preview".
- `p17.py` + `p17b.py` on src_0136.gd -> src_0137.gd:
  1. row name reads "PREVIEW  <name>" in UK_GOLD when `view_skin() == i and i != equipped`,
  2. its Try button reads "Previewing" in UK_GOLD.
  3. one line added to the TIPS rotation: "Drag the character in the lobby to turn it and see your skin
     from the front." A floating hint label was tried first and dropped: anchored above PLAY it landed
     on top of the map card ("TAP TO CHANGE MAPS").
- Render check: capture-only `--prev` opens the skins drawer and calls try_skin(2); the row reads
  PREVIEW Panda Pal / Previewing in gold, everything else unchanged. Kept as `skin_crop.png`.
- 0.12.18: code 48, 57,431,264 bytes, sha256 e9a61547de142175a19a492c3aa36ee19f2a940e5a494095ab9cdc1b4c2b2dc8,
  versionName read from the downloaded APK, Actions run 52720512646 success.

## Phase 17 - chase camera reads the character (0.12.19, code 49)
Commit 416b7e0, release v0.12.19. Camera only; physics, difficulty, scoring untouched.

**The real bug (map 1, Golden Harvest):** the chase camera did not follow the player.
It sat far back and high and looked ~14 m ahead, so on Golden Harvest the mole fell
outside the frame entirely - the clip showed an empty track. Same root cause made the
character read tiny everywhere else.

**What changed (chase camera block only):**
- `back` 9.5 -> 2.9 (tunnel 6.5 -> 6.0)
- camera follow lerp `delta * 7` -> `delta * 12` (less lag behind a fast player)
- camera height `hgt(bz) + 4.6 + py * 0.5` -> `+ 1.9 + py * 0.35`
- look-at distance `pz - 14.0 - speed * 0.2` -> `pz - 4.2 - speed * 0.04`
- look-at height `hgt(az) + 1.4 + py * 0.3` -> `+ 1.05 + py * 0.3`
- fov 75 -> 56, speed fov drift `75 + (speed-24)*0.22 (max 8)` -> `56 + (speed-24)*0.15 (max 5)`

**Measured:** mole is 4.1% -> 8.5% of frame height on Glacier (map 5, mode 4, frame n=84,
dark-pixel bbox 107 px of 1280). Map 1 now shows the mole. Parent approved 8.5% and said
no character scaling (1.8x probe made it 8.4%, looked cartoonish) and no tighter fov
(side lanes crop).

**Not done:** the 9 s Glacier clip from this build (owed).

## Phase 18 - camera tracks lane changes (0.12.20, code 50)
Commit 9339eb84 (tag v0.12.21, because v0.12.20 was tagged a minute before the commit
landed and its run was cancelled; the APK inside is versionName 0.12.20 / code 50).
- `lat` `u * 0.75` -> `u * 0.92` and follow lerp `delta * 12` -> `delta * 16`.
- Reason: in motion the mole slid to the frame edge on lane changes (clip rejected).
- Tested and rejected: near clip 0.55 (no visible change), camera height 1.9 -> 2.3
  (coins still pass the lens as big yellow shapes, mole gets smaller). Coins close to
  the lens are inherent at this camera distance; left as the parent approved.
- Clip 0.12.20: Glacier map 5, mode 4, source 3-12 s of a 13 s run, 9.00 s, 1080x1920,
  audio -14.5 dB, 109 m -> 486 m.

## Phase 19 - honest ranking (0.12.21, code 51)
Commit 1788cd92, release tag v0.12.22 (v0.12.21 was already the camera build; APK inside
is versionName 0.12.21 / code 51).
- `lb_players()` no longer invents PLAYER_NAMES rows when the online leaderboard is empty;
  it returns only the player's own best for the selected map and mode.
- Board title "RANKING (sample data)" -> "RANKING".
- Note is honest: "Only your own best is shown. Other players' scores need the online
  leaderboard, which is not connected yet." (or "Synced with the online leaderboard." when
  remote rows exist).
- Panel switched from the tall 0.88-screen modal to a compact one that fits the content,
  so the screen no longer leaves a dead band.
- Empty-state sweep result: friends (room/Wi-Fi lines), events/spin ("nothing is scheduled
  yet"), store ("no real payment is connected") and matchmaking (live net_state, never a
  fake search) were already honest. Ranking was the only screen with invented data.

## Phase 20 - run HUD on the design kit (0.12.22, code 52)
Commit bdb4c29c, release tag v0.12.23 (v0.12.22 was the ranking build; APK inside is
versionName 0.12.22 / code 52).
- Distance/coins/speed/mode readouts: dark outline (9 px, #080D1C at 0.92) so they read over
  bright snow and sky; distance 40 -> 46 px, coins 40 -> 44 px.
- pause / restart: glass pills, cyan rim, 2 px border, radius 18, 6 px glow, font 32.
- BOOST: orange hero pill (UK_ORANGE at 0.30 fill, 3 px rim, radius 999, 10 px glow), font 32.
- New helper `hud_pill(col, alpha, hero)` next to the uk_* kit.
- Visual only: no gameplay values, no scoring, no physics, no wiring changed.
- Checked at 1080x1920 from the render (hud_top.png / hud_bottom.png).

## Phase 21 - sound pass (0.12.23, code 53)
Commit ea3e3749, release tag v0.12.24 (v0.12.23 was the HUD build; APK inside is
versionName 0.12.23 / code 53). Music untouched.
- New cues in build_audio(): jump (420->780 Hz, 0.13 s), djump (640->1120, 0.16),
  reward (720->1560, 0.34), denied (330->170 with noise, 0.17).
- The ground jump was playing the landing thud (`play_sfx("land", -10.0)` in do_hop) -
  now `play_sfx("jump", -6.0)`. Double jump was playing the boost sweep - now "djump".
- claim_pass and claim_mission played "coin" - now "reward", so a claim reads differently
  from picking up a coin.
- buy_skin (insufficient coins) and exchange_dia (fewer than 10 diamonds) were silent -
  they now answer with "denied".
- Verified: no script errors in a 4 s render; the four new cues were re-synthesised in Python
  from the same formula and are non-silent at the same level as the existing cues
  (peak 0.37-0.50, rms 0.10-0.18 vs coin 0.50/0.177, ui 0.45/0.159).

## Phase 22 - pause sheet (0.12.24, code 54)
Commit d068c77f, release tag v0.12.25 (v0.12.24 was the sound build; APK inside is
versionName 0.12.24 / code 54).
- Before: pausing only flipped the glyph to ">" and wrote PAUSED into hud_msg. No panel.
- Now: `pause_sheet` Control in build_ui - dim ColorRect (0.02,0.03,0.08,0.72) + centred
  PanelContainer (520x500, cyan rim, radius 26, glow) with PAUSED, "The run waits for you.",
  RESUME (orange hero pill) and RESTART / SETTINGS / LOBBY (glass pills).
- `pause_action(which)` does the work: restart -> start_game(), settings -> open_settings(),
  lobby -> show_ready(); RESUME just calls toggle_pause().
- toggle_pause() shows/hides the sheet; get_tree().paused is unchanged, so the run freezes
  exactly as before. No gameplay, scoring or physics change.
- Capture note: with get_tree().paused = true the Godot movie writer stops advancing frames,
  so a paused state cannot be filmed directly. Verified by a build-only hook that only sets
  pause_sheet.visible = true (never committed) - frame in pause_sheet.png.
- Also checked: settings and login screens are already on the kit; the crash card drawing over
  the sign-in modal in the capture is a harness artifact (the login modal is only reachable at
  boot, when no result card exists), not a user-facing bug.

## Phase 23 - run meters on the kit (0.12.25, code 55)
Commit 0991b45b, release tag v0.12.26 (v0.12.25 was the pause sheet; APK inside is
versionName 0.12.25 / code 55).
- speed_bar and energy_bar were default grey ProgressBars. Now: uk_bar_bg() background,
  uk_bar_fill(UK_CYAN) for speed and uk_bar_fill(UK_GOLD) for energy.
- Checked at 1080x1920 (bars_final.png): rounded ends, cyan and gold fills.
- DROPPED from this build: the arrow pads (pad_l/pad_r). They are hidden unless the player
  turns on-screen pads on (visible = play and pads_on and free_ui), so a default capture
  cannot show them; forcing pads_on in a build-only hook still did not draw them. Their
  styling is not shipped rather than shipped unverified.

## Phase 24 - SELECT MAP on the kit (0.12.26, code 56)
Commit 1879de40, release tag v0.12.27 (v0.12.26 was the run-bars build; APK inside is
versionName 0.12.26 / code 56).
- Each map is a PanelContainer card: fill 0.04/0.06/0.13 at 0.55, 2 px border in the map's own
  accent (alpha 0.40), radius 18, 8 px glow, 10 px padding.
- Map name 24 -> 26 px in UK_TEXT with a 36 px min height (it was clipped before the fix),
  description 18 px UK_MUTED with a 48 px min height, best distance on its own line in UK_GOLD.
- Select is an orange hero pill; the current map's button is a quiet disabled pill ("Selected").
  Preview is a glass cyan pill at 22 px.
- Card width 380 -> 360 so two columns fit inside the modal padding.
- select_map / preview_map, map order, best values: untouched. Checked at 720x1280
  (maps_new2.png). Note: the crash card behind the modal is the capture harness starting a run,
  not a z-order bug.

## Phase 25 - MODE SELECT on the kit (0.12.27, code 57)
Commit d5f4e00, release tag v0.12.29 (the v0.12.28 release was an empty failed build and was deleted).
- Each mode is a PanelContainer card with its own MODE_COL accent border and glow, name 28 px UK_TEXT,
  description 19 px UK_MUTED autowrap, Select = orange hero pill, Preview = glass cyan pill, and a quiet
  disabled "Selected" pill on the current mode. Buttons 58 px tall.
- Crash fixed: MODE_COL has 6 colours but MODES has 10 entries, so cine_tint_mode() indexed out of bounds and
  opening a preview on mode 7 or later crashed the game. Both call sites now use i % MODE_COL.size().
- Capture lesson: --open=modes did not open the modal; a build-only --modetest hook calling open_mode() did.

## Phase 26 - ROOM / FRIENDS sheet (0.12.28, code 58)
Commit 99ba6d6, release tag v0.12.30.
- Type raised to 20-21 px, ROOM CODE field 66 px with JOIN beside it, CREATE ROOM as a full-width orange hero,
  RACE WITH ROOM + SHARE CODE as a glass row, panel anchored to its content.
- Dropped the MIC toggle: voice chat was never wired to a server, so the control only existed to show a toast.
- Fixed the copy that told the player to "Tap SCAN" when no SCAN button existed.

## Phase 27 - FRIENDS / STATUS sheet (0.12.29, code 59)
Commit fd6e1a5, release tag v0.12.31.
- Section headers 18 px, card lines 21 px, 12 px spacing between sections, panel tightened to 0.06-0.33.

## Phase 28 - SETTINGS sheet (0.12.30, code 60)
Commit 728f824, release tag v0.12.32.
- Default grey CheckButtons replaced with kit ON/OFF pills (orange when on), sliders given a kit track with a
  cyan fill, Low/Mid/High segmented on orange pills, Graphics on a glass cyan pill, section headers
  AUDIO / SPEED & GRAPHICS / GAME / CONTROLS / FEEDBACK. Values, ranges and callbacks untouched.

## Phase 29 - STORE sheet (0.12.31, code 61)
Commit 573b2a3, release tag v0.12.33.
- Tabs 20 px pills, wallet line 24 px, row labels 24 px (were 18 px, about 10 px on a phone), rows 68 px,
  bigger ad and pack buttons, footer note legible.

## Phase 30 - SKINS sheet + store note fix (0.12.32, code 62)
Commit 1c65738, release tag v0.12.34.
- Skin names 24 px, Try / Colour / Buy buttons 64 px tall, roomier row cards, Preview-Emote as a glass pill.
- Store: the "No real payment is connected..." note was clipped mid-sentence. It now sits under the wallet as
  two explicit lines and the STORE panel is 1010 tall, so all three packs show without a half-cut row.

## Phase 31 - STREAK & MISSIONS (0.12.33, code 63)
Commit 89848d5, release tag v0.12.35.
- Mission titles 22 px, progress lines 17 px, milestone day/reward 18/17 px, Claim pills 18 px and 50 tall.
- The tier label read as a squashed "SILVERTIER" on a phone; 19 px plus the real space fixed it.

## Phase 32 - SLIDE PASS text (0.12.34, code 64)
Commit 0325f3a, release tag v0.12.36.
- Tier card labels 15 -> 18 px, reward values 20 -> 22 px, track headers and footer note 18 px.
- Tiers, rewards and XP untouched.

## God Mode status (31 Dec)
The first-ten-seconds surfaces (lobby, PLAY, HUD, pause sheet, run meters) and every sheet listed above are on
the design kit. Nothing on the list is left; gameplay, physics, scoring, difficulty and music were never touched.

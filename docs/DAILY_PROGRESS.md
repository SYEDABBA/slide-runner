# Daily progress

## 31 Dec 2026

Shipped (each verified from the downloaded APK: versionName + versionCode read out of
AndroidManifest.xml, sha256 of the file apk-latest serves):

| version | code | tag | what |
|---|---|---|---|
| 0.12.27 | 57 | v0.12.29 | MODE SELECT on the design kit; fixed a crash when previewing mode 7+ (MODE_COL had 6 colours, MODES has 10) |
| 0.12.28 | 58 | v0.12.30 | ROOM / FRIENDS sheet on the kit; dropped the MIC toggle (voice chat was never wired) and the "tap SCAN" copy for a button that did not exist |
| 0.12.29 | 59 | v0.12.31 | FRIENDS / STATUS sheet on the kit |
| 0.12.30 | 60 | v0.12.32 | SETTINGS sheet: ON/OFF pills, kit sliders, section headers |
| 0.12.31 | 61 | v0.12.33 | STORE sheet: tabs, wallet line, 24 px row labels, bigger buttons |
| 0.12.32 | 62 | v0.12.34 | SKINS sheet on the kit; store payment note no longer clipped |
| 0.12.33 | 63 | v0.12.35 | STREAK & MISSIONS: bigger type, fixed the squashed "SILVERTIER" label |
| 0.12.34 | 64 | v0.12.36 | SLIDE PASS text on the kit |
| 0.12.35 | 65 | v0.12.37 | Arena result card shows placement instead of metres; open world MIC button removed |
| 0.12.36 | 66 | - | Boss Rush (mode 11) built: looming boss, telegraphed meteor strikes, cores, boss HP bar. Tag v0.12.36 was already taken by build 0.12.34, so this build shipped as 0.12.38 |
| 0.12.38 | 68 | v0.12.38 | Boss Rush shipped; tag now equals the app version |
| 0.12.39 | 69 | v0.12.39 | Update popup shows once per version (seen version kept in user://upd.cfg) and can be closed; version.json moved off 0.9.5 to 0.12.39 |
| 0.12.40 | 70 | v0.12.40 | Boss Rush strikes fixed: they were placed 4-13 m ahead of the player and could never hit; they now land where the player will be at the end of the 1.4 s telegraph |
| 0.12.41 | 71 | v0.12.41 | Boss Rush balance: cores 4 HP each every 2.6 s, spawned 26 m ahead and drifting to the player (25/26 collected), strikes every 2.0 s aimed at the player |
| 0.12.42 | 72 | v0.12.42 | Mode 12 Time Attack (40 s clock, +0.03 s per coin, +1 s per 250 m, score = distance + 2x coins) and Mode 13 Treasure Hunt (five chests, 50/75/100/125/150 coin payouts, boost per chest) |
| 0.12.43 | 73 | v0.12.43 | Map 9 Celestial Aqua: night river, aqua water, crystal shard pillars, star pools (procedural, no third-party assets); fixed the obstacle colour table going out of bounds for a ninth map |
| 0.12.44 | 74 | v0.12.44 | Map 9 Celestial Aqua finished: floating islands (16-40 m, aqua tops, crystal shards), waterfalls (24 m sheet off a cliff lip, splash pool and mist, spawned 55 m ahead near the track), crystal bridges across the track. Process time 21.9 ms before / 21.7 ms after, so no measurable cost |
| 0.12.45 | 75 | v0.12.45 | Map 10 Jungle Tempest: canopy, hanging vines, rain curtains, fireflies, green water. Process time 23.1 ms vs 21.7 ms on Celestial Aqua after trimming canopy/vines/rain/fireflies |
| 0.12.46 | 76 | v0.12.46 | Map 10 Jungle Tempest visual rework: layered canopy, thin oval leaves on thin stems, thin transparent slanted rain, river on both sides with a shoreline band, deeper green-teal water, fireflies, jungle-green tunnel (was blue), hazard blocks with bands. Process time 20.6 ms median (seed 29, 11 samples, 160x284) vs 20.3-21.1 ms on the shipped 0.12.45 |

## Mode 11 (Boss Rush) - done

- Boss kill 65.0 / 66.9 / 67.0 s across three seeds (spread 2 s), 100 HP drained by cores.
- Cores: 25 of 26 collected per run, so the drain is deterministic rather than luck.
- Strikes: 45-48 per run, every one aimed within 2.0 m of a straight-line player, telegraph 1.4 s.
- Fairness measured on the real build: fence density 1.13 per 100 m, and a fence is on screen
  1.83 s (worst case) to 3.85 s (median) before it can hit you. Nothing in the mode needs tuning.
## Modes 12 and 13 - built, tested with the god-off bot

- Time Attack: TIME UP! at 57.2 s / 3464 m / 798 coins (seed 11) and 40.9 s / 2384 m / 365 coins
  (earlier 30 s clock). Clock survives on coins and 250 m milestones.
- Treasure Hunt: TREASURE HAUL! at 35.1 s / 2144 m / 846 coins with five chests (seed 11), and
  30.1 s / 1901 m / 800 coins with the faster 5.5 s chest cadence.
- Both screenshots read off the real build: "TIME 30.6  92 m" and "CHEST 1/5  94 m" with the
  "+75" chest toast.
- Not tested: a human playing either mode, and the mode-select card for the two new entries was
  only exercised through the QA mode index, not by tapping the list.

- QA-only bot fix (not shipped in the game): 170 m lookahead with lane commitment plus a hard
  strike dodge. With it, a god-off run reached 67.5 s / 4103 m with the boss at 8 HP and died to a
  meteor, so the fight is close rather than a cakewalk or impossible.

Gameplay QA (all ten modes, real build, QA harness with a bot and per-second logging):

- 0 Solo Run: crash at 822 m, result card matches the logged values.
- 1 Race: bots join, "RACE FINISHED: place 1 of 4"; with no bots "TIME TRIAL FINISHED".
- 2 Knock-Out Arena: "KNOCKED OUT" and "VICTORY! Last one standing" both trigger.
- 3 Meteor Survival, 6 Rising Hazard, 9 Canal & Farm Rush: crash and card correct.
- 4 Coin & Combo Frenzy and 8 Trick Combo: full 60 s runs, "TIME UP!", double coin payout.
- 5 Open World Social: runs, no death state, no crash.
- 7 Relay Squad: leg handover registers (400 -> 800).
- Not exercised: the 20 s matchmaking countdown through the UI (code path read only).

Found and fixed today: arena crash condition (already correct in code, verified), arena result card
showing runner metrics, fake MIC button in the open world, MODE_COL out-of-bounds crash.

Remaining: maps 9-12 (Celestial Aqua,
Jungle Tempest, Crystal Kingdom, Ocean Titan), and the premium visual/audio work in the 30-day spec.
| 0.12.47 | 77 | 31 Dec 2026 | Map 11 Crystal Kingdom first build: tapered faceted spires with glow tips, crystal arch, geode clusters at the track edge, prism light shafts; perf 19.2-20.4 ms |
| 0.12.48 | 78 | 31 Dec 2026 | Map 12 Ocean Titan first build: storm sea, colossal titan with glowing eyes, curling wave walls with foam crests, rain streaks, storm clouds; perf 19.5-19.9 ms |
| 0.12.49 | 79 | 31 Dec 2026 | Map 12 polish (titan contrast, wave faces, lightning) + map 11 geode shading |
| 0.12.50 | 80 | 31 Dec 2026 | Per-map ambience layers under the existing music (music untouched); docs refresh shipped as commit e7086e2 |
| 0.12.51 | 81 | 31 Dec 2026 | SFX bus -4 dB trim: clipping gone (was 1057 samples at 0 dB from stacked SFX, music-only peaks at -20.2 dB). Music untouched. |
| 0.12.52 | 82 | 31 Dec 2026 | 8 premium skins with their own geometry (horns/spines, halo+stars, beak+flippers+crown, helmet+visor+katana, crown+cape+medallion, shards+gem, hat+backpack, hood+scarf), --skin=N debug arg for captures |
| 0.12.53 | 83 | 31 Dec 2026 | Premium skin readability pass: Galaxy Mole antenna orb + halo enlarged and recoloured, Crystal Guardian shards moved outboard so both read in one frame |
| 0.12.54 | 84 | 31 Dec 2026 | Time Attack depth: checkpoint arches every 200 m (+1.5 s), speed gates every 80 m (+1 s and a short boost), and bronze/silver/gold medals at 300/550/800 m shown on the HUD and on the result card |
| 0.12.55 | 85 | 31 Dec 2026 | Mode picker fix: the Time Attack, Treasure Hunt and Boss Rush cards started the wrong mode (the run dispatcher still used the old numbering) |
| 0.12.56 | 86 | 31 Dec 2026 | Treasure Hunt depth: a real fork every ~240 m. A green side lane leaves the main track, ramps out to the side with white lips and chevrons, a gold post with a green arrow marks the mouth, and two chests sit on the lane. Taking it pays +35 m, +40 coins and a "SHORTCUT +35 m" callout, and the HUD keeps a shortcut counter (SC n). Obstacles no longer spawn inside the fork window on the branch side. |
| 0.12.57 | 87 | 31 Dec 2026 | Graphics ULTRA preset: a fourth tier on the Graphics button (4x MSAA, shadows, stronger bloom, 45% longer draw distance for props and landmarks, more wheat/petals/rain). Speed/difficulty presets untouched; every speed value ULTRA uses is identical to HIGH. |
| 0.12.58 | 88 | 31 Dec 2026 | Map picker previews: every map card now shows a real in-game frame instead of a colour gradient (12 frames captured from the build, cropped, stored as small JPEGs inside main.gd so no import step is needed), and the sheet lists all 12 maps instead of only the first 8. |

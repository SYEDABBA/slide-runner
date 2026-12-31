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

Remaining: modes 11-13 (Boss Rush, Time Attack, Treasure Hunt), maps 9-12 (Celestial Aqua,
Jungle Tempest, Crystal Kingdom, Ocean Titan), and the premium visual/audio work in the 30-day spec.

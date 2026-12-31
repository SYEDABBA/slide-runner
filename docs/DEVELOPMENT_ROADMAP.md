# Development roadmap

Current build: 0.12.35 / code 65. Maps 8, modes 10. The 30-day spec asks for 12 maps and 13 modes.

Order agreed with the product owner (31 Dec):

1. Finish the gameplay QA pass on the ten existing modes. DONE (see DAILY_PROGRESS.md).
2. Modes 11-13 on the existing maps: Boss Rush, Time Attack Championship, Treasure Hunt.
   They reuse the current track generation, so they land first.
3. Maps 9-12, one at a time: Celestial Aqua, Jungle Tempest, Crystal Kingdom, Ocean Titan.
   Each needs its own environment assets, sky, lighting, music, obstacles, atmosphere and events.
   Where a good CC0/licensed asset cannot be found, stop and report rather than reusing an old asset
   and calling it a new map.
4. Visual and audio work from the spec: water effects, lighting, per-map music, UI transitions.
5. Performance: extend the existing LOW / BALANCED / HIGH presets with ULTRA, add LOD and pooling
   where the counters show it matters.

Rules carried from the existing project:

- Gameplay, physics, difficulty, scoring and music are not changed without asking.
- Renderer stays on Compatibility.
- A feature is complete only when its gameplay has been run and the result read back.
- Every build is verified from the downloaded APK (versionName, versionCode, sha256).
- Release tag must equal the version from 0.12.36 onward.

Milestones map onto the spec's schedule:

| spec days | work | status |
|---|---|---|
| 1-3 audit | source audit, bug list, roadmap, baseline counters | done |
| 4-6 visual foundation | design kit across lobby, HUD, sheets | done (25-32) |
| 7-10 character and animation | mole expressiveness, skins | not started |
| 11-15 maps | improve 8, build 4 new | not started |
| 16-19 gameplay | modes 11-13, obstacles, collectibles | next |
| 20-22 multiplayer and progression | stability, missions, pass | partly exists, not audited |
| 23-25 polish | water, lighting, audio, transitions | partly done (UI) |
| 26-27 performance and QA | profiling, regression | QA harness exists |
| 28-30 integration and release | RC build, notes, backups | not started |

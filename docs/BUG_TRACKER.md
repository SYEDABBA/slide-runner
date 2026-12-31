# Bug tracker

Status values: open, fixed (shipped), verified (tested in a build), wontfix, blocked.

| # | area | what | status | where |
|---|---|---|---|---|
| 1 | modes | Previewing mode 7 or later crashed: \`MODE_COL[i]\` with 10 modes and 6 colours | fixed + verified | 0.12.27 / code 57 |
| 2 | store | "No real payment is connected..." footer was clipped mid-sentence | fixed + verified | 0.12.32 / code 62 |
| 3 | arena | Result card showed "0 m" and "Map best" for a mode with no distance | fixed + verified | 0.12.35 / code 65 |
| 4 | open world | MIC button existed but voice chat is not wired to any server | fixed + verified | 0.12.35 / code 65 |
| 5 | room sheet | Copy said "Tap SCAN" when no SCAN button existed | fixed + verified | 0.12.28 / code 58 |
| 6 | streak | Tier label rendered as a squashed "SILVERTIER" on a phone | fixed + verified | 0.12.33 / code 63 |
| 7 | upload pipeline | The GitHub upload page sometimes attaches zero-byte files; CI then fails with "Invalid export preset name: Android" | mitigated (attached sizes are checked before every commit) | build process |
| 8 | race | Matchmaking countdown (20 s then bots) not exercised through the UI | open (test gap, not a known defect) | mode 1 |
| 9 | arena | No knockouts counter exists, so the result card cannot show knockouts | wontfix for now (new tracking = new bug surface; product owner said skip) | mode 2 |
| 10 | map 11 | Crystal spires rendered as flat pale rectangles (no taper, no facets, no tilt) | fixed + verified | 0.12.47 / code 77 |
| 11 | map 11 | Geode clusters existed in code but did not read at 500 m; looked like one white ball | fixed + verified | 0.12.49 / code 79 |
| 12 | map 11 | Player looked pink-lavender: not a lighting bug, the save had the Berry Bunny skin equipped | not a bug (captures force skin 0) | 0.12.47 onward |
| 13 | map 12 | Titan silhouette invisible against the dark storm sky | fixed + verified | 0.12.49 / code 79 |
| 14 | map 12 | Titan head went off the top of the frame at 45 m distance | fixed + verified | 0.12.49 / code 79 |
| 15 | map 12 | Pale blue blobs in the track foreground | not a bug: they are the boost trail particles of the equipped skin | map 12 |
| 16 | build process | Interstitial test ad covered QA capture frames | mitigated (QA copy skips \`open_modal(ad_panel)\`) | QA harness |
| 17 | build process | \`sed\` map patch hit the wrong \`cur_map = 0\` line in the QA copy; captures silently ran the previous map | fixed (use \`--map=N\` on the command line) | QA harness |
| 18 | modes | The Time Attack, Treasure Hunt and Boss Rush cards started the wrong mode: `MODES` lists 10/11/12 but the run dispatcher still used the old internal order (10 boss, 11 time attack, 12 treasure hunt) | fixed + verified | 0.12.55 / code 85 |
| 19 | mode 11 | Main-track obstacles spawned inside the new branch lane, so choosing the fork crashed the run instead of paying the shortcut | fixed + verified | 0.12.56 / code 86 |
| 20 | settings | A fourth graphics tier crashed the lobby: `lobby_aura.amount` indexed an inline three-entry array with `gfx` | fixed + verified | 0.12.57 / code 87 |
| 21 | map picker | The SELECT MAP sheet only built cards for the first 8 maps, so Celestial Aqua, Jungle Tempest, Crystal Kingdom and Ocean Titan could not be picked from it | fixed + verified | 0.12.58 / code 88 |

Rules: a bug is only "verified" when the fixed build was run and the result was read back
(screenshot, log line or downloaded APK), not when the code was changed.


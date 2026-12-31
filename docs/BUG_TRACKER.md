# Bug tracker

Status values: open, fixed (shipped), verified (tested in a build), wontfix, blocked.

| # | area | what | status | where |
|---|---|---|---|---|
| 1 | modes | Previewing mode 7 or later crashed: `MODE_COL[i]` with 10 modes and 6 colours | fixed + verified | 0.12.27 / code 57 |
| 2 | store | "No real payment is connected..." footer was clipped mid-sentence | fixed + verified | 0.12.32 / code 62 |
| 3 | arena | Result card showed "0 m" and "Map best" for a mode with no distance | fixed + verified | 0.12.35 / code 65 |
| 4 | open world | MIC button existed but voice chat is not wired to any server | fixed + verified | 0.12.35 / code 65 |
| 5 | room sheet | Copy said "Tap SCAN" when no SCAN button existed | fixed + verified | 0.12.28 / code 58 |
| 6 | streak | Tier label rendered as a squashed "SILVERTIER" on a phone | fixed + verified | 0.12.33 / code 63 |
| 7 | upload pipeline | The GitHub upload page sometimes attaches zero-byte files; CI then fails with "Invalid export preset name: Android" | mitigated (attached sizes are checked before every commit) | build process |
| 8 | race | Matchmaking countdown (20 s then bots) not exercised through the UI | open (test gap, not a known defect) | mode 1 |
| 9 | arena | No knockouts counter exists, so the result card cannot show knockouts | wontfix for now (new tracking = new bug surface; product owner said skip) | mode 2 |

Rules: a bug is only "verified" when the fixed build was run and the result was read back
(screenshot, log line or downloaded APK), not when the code was changed.

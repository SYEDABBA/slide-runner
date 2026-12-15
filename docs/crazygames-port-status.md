# CrazyGames web port: branch status

Written 2026-12-15, after the 0.8.7 Android build shipped. This file exists so nobody has to rediscover the state of the web port.

## Where the branch is

- Branch: `crazygames-web-port`
- Head: `f31219e1ad85561ae59a222c662f171c93851697` ("Update WEB-PORT.md")
- Branched from main at `4ec4f270`, the 0.8.6 version bump.
- Main has moved on: it is now `1848758d` (0.8.7, tunnel mouth frames) and the branch does **not** contain that work.

So the branch is behind main, not ahead of it. **Do not merge it.** Merging it would revert the tunnel mouth fix and the version bump. It is a throwaway feasibility branch; the APK builds from main only.

## What the branch contains

1. `54717ff3` — AdMob stubbed for web, plus web guest mode. The plugin's types (`MobileAds`, `RewardedAd`, `AdRequest` and about a dozen more) do not exist in a web export, and GDScript parses the whole file before running it, so the page is a black canvas with around twenty parse errors. `admob_init`, `admob_preload_inter`, `admob_preload_rewarded` become no-ops and `start_ad` returns immediately. Guest mode exists because the SIGN IN modal offered "Continue with Google" on boot, which CrazyGames does not allow.
2. `b3d8f5f8` — Web export preset. Thread support off, so no SharedArrayBuffer and no COOP/COEP headers needed. `exclude_filter="assets/firebase/*"` so `google-services.json` is never published to a public host.
3. `a65eeb27`, `e2c3f027`, `f31219e1` — `WEB-PORT.md` at the branch root: the AdMob surgery warning, rebuild steps, measured payload sizes and the ad wiring spec.

## What is not wired

- No CrazyGames SDK calls in the branch code. `cg_init`, `cg_gameplay_start` and `cg_gameplay_stop` existed only in a throwaway build and were never committed. Adding them is about fifteen lines.
- No ad calls anywhere. `start_ad` returns immediately, so the web build earns nothing as it stands.
- No account, no terms accepted, nothing submitted. The developer terms cover hosting and monetising the game, which is the owner's decision and not an agent's.

## The one real bug the port work found

`finish_arena(place)` does not go through `game_over`, so an arena round that ends in a win never fires the run-ended path. On the portal that leaves the platform believing gameplay is still running, which holds back its ad scheduling. It is not portal-specific: anything that hangs off run end, analytics included, misses arena wins. Line 7570 on the branch; on main it has shifted to line 7735 because the tunnel portal block added about 110 lines above it, so search `func finish_arena`.

## Where the detail lives

`WEB-PORT.md` on the branch, ad wiring spec from line 41. The call sites it names, on the branch: `start_ad` line 1625, `grant_ad_reward` line 1628, the revive button at 3088 and its visibility rule at 3823, `start_game` 5397, `game_over` 5432, `finish_arena` 7570. On main every one of those has moved down by roughly 165 lines since the portal block landed; search the function names, do not trust the numbers.

## Known wart

A new-file flow left a duplicate copy of the notes at `docs/web-port-notes.md/docs/web-port-notes.md` on the branch. The real notes are `WEB-PORT.md` at the branch root. The stray path is harmless and can be deleted in two clicks.

## Next step, if this is picked up

1. The owner decides on the CrazyGames developer terms. Nothing else moves before that.
2. Then: add the three bridge calls, wire `start_ad` to `SDK.ad.requestAd`, call `grant_ad_reward` from the reward callback, gate the revive button on the SDK reporting a rewarded ad available, and add one interstitial on the transition out of the result card into the lobby, never on a death.
3. Re-export and confirm the pck contains neither `firebase` nor `google-services.json` before anything is uploaded anywhere.

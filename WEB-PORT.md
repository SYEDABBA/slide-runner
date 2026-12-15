# Web port notes (throwaway branch, not main)

Purpose: a CrazyGames feasibility build. Nothing here ships to the Android app, and this branch must not be merged while main is what the APK builds from.

## Read this first: AdMob is surgery, not a flag

`main.gd` references the Poing AdMob plugin's types directly: `MobileAds`, `OnInitializationCompleteListener`, `InitializationStatus`, `InterstitialAdLoader`, `InterstitialAdLoadCallback`, `InterstitialAd`, `RewardedAdLoader`, `RewardedAdLoadCallback`, `RewardedAd`, `AdRequest`, `AdError`, `LoadAdError`, `OnUserEarnedRewardListener`, `RewardedItem`.

In a web export those types do not exist. GDScript parses the whole file before running it, so the script fails to load and the page is a black canvas with about twenty parse errors in the console. Nothing works, not even the menu.

The fix is to stub the functions: `admob_init`, `admob_preload_inter`, `admob_preload_rewarded`, and make `start_ad` return immediately. Any other Android-only plugin will behave the same way, so budget for this on every plugin before planning a port.

## What changed on this branch
- AdMob stubbed out as above.
- Guest mode on web: the SIGN IN modal opened on boot with "Continue with Google", which CrazyGames does not allow (no external login options). On web the modal is skipped and login finishes as guest.
- Web export preset added, with `exclude_filter="assets/firebase/*"` so `google-services.json` is never shipped to a public host. Verify after any export that the pck contains neither `firebase` nor `google-services.json`.
- Thread support off, so no SharedArrayBuffer and no COOP/COEP headers are needed.

## Rebuild
1. Godot 4.3 stable export templates in `~/.local/share/godot/export_templates/4.3.stable/`.
2. `godot --headless --path godot/godot --export-release "Web" OUT/index.html`
3. Inject the CrazyGames bridge into `OUT/index.html`, before the index.js script tag: their SDK script plus a `window.CG_BRIDGE` object exposing `init`, `gameplayStart`, `gameplayStop`.
4. GDScript calls `cg_init()` at boot on web, `cg_gameplay_start()` in `start_game()`, `cg_gameplay_stop()` in `game_over()`.

## Measured sizes (SDK bridge in, firebase out)
- index.wasm 35,376,909 raw / 7,997,635 gzip
- index.pck 267,312 raw / 263,850 gzip
- index.js 331,495 raw / 84,148 gzip
- index.html 5,580 raw / 2,268 gzip
- index.audio.worklet.js 7,298 raw / 2,217 gzip
- total 35,988,594 raw (34.32 MiB) / 8,350,118 gzip (7.96 MiB)

The engine is 98 percent of the payload. The game itself is 267 KB.

## Ads on the portal
`window.CrazyGames.SDK.ad.requestAd` is a function on the live page (probed, not assumed), so rewarded and interstitial ads are reachable through the bridge. Banner ads are not supported for Godot per their feature table. Without those calls the web build earns nothing.

## Not done here
No CrazyGames account was created, no terms accepted, nothing submitted. Submission needs the owner's decision.

## Ad wiring spec (not implemented, designed only)

Line numbers are from `godot/godot/main.gd` on this branch, which is 8,364 lines. If the file moves, search the function names.

### The single funnel that already exists
`start_ad(kind: String)` at **line 1625** is where every ad request in the game already goes: the store's gem and coin buttons, the shield offer and the revive button all call it. On this branch it returns immediately. That is the one place a CrazyGames ad call has to be added, and nothing else in the game needs to know which provider served the ad.

`grant_ad_reward(kind: String, mock: bool)` at **line 1628** is the other half: it is what actually pays out, +25 gems, +100 coins, +1 shield, and it sets `revive_used`. It is already called from the mock-ad path. The SDK's reward callback must call this function with the same `kind` string, or the player watches an ad and gets nothing.

### Rewarded, at the revive offer
- The button is built at **line 3088**, `revive_btn = menu_button("REVIVE + SHIELD (watch ad)", 320, ...)`, and its handler calls `start_ad("shield")`.
- Its visibility is driven at **line 3823**: `revive_btn.visible = (state == 2 and not revive_used and admob_on and admob_rw != null)`. With AdMob stubbed, `admob_rw` is always null, so the button never appears on this branch. For the portal, the third and fourth conditions become "the CrazyGames SDK reports a rewarded ad available".
- The reward for it already exists: `grant_ad_reward("shield", false)` at line 1628 increments `shields` and sets `revive_used`.

### Rewarded, everywhere else
Same funnel: the store's gem and coin buttons call `start_ad("gems")` and `start_ad("coins")`, so wiring `start_ad` covers them with no per-button work.

### Interstitial
There is no interstitial call site today. The only defensible one is after the run result has been read and the player is leaving the result screen, not on the death itself. `game_over(why: String, bonus := 0, extra := "")` at **line 5432** is the wrong hook for that: it fires the instant the run ends, before the player has seen anything. Put the interstitial on the transition out of state 2 (the result card) into the lobby, and gate it with a cooldown.

### Gameplay start and stop
- `start_game()` at **line 5397** is the run start, and that is where `gameplayStart` belongs.
- `game_over(...)` at **line 5432** is where `gameplayStop` belongs for a crash.
- **`finish_arena(place: int)` at line 7570 does not go through `game_over` on a win.** Arena rounds that end in a win leave the SDK believing gameplay is still running. `gameplayStop` has to be called there too, or the platform sees a game that never stops playing and holds back its ad scheduling.
- The three bridge calls themselves (`cg_init`, `cg_gameplay_start`, `cg_gameplay_stop`) are described in the rebuild section above but are **not** in this branch's code: they were only in the throwaway build. They are about fifteen lines to add.

### Where an interstitial is defensible, and where it is not
- Defensible: once the player has seen their score and is going back to the lobby; no more than one every few minutes of play; never on the first run of a session.
- Not defensible, and this is what gets a submission rejected or a game delisted: on every death. In a runner, deaths come every twenty to forty seconds, so an interstitial per death means the game is more ad than game. Also not on the revive offer (that slot is the rewarded one, and stacking both there is double-dipping), and never mid-run.
- Rewarded is player-initiated and safe to place at the three places above, because the player chose it.

## Known wart
A new-file flow left a duplicate copy of these notes at `docs/web-port-notes.md/docs/web-port-notes.md`. The real notes are this file, `WEB-PORT.md` at the branch root. The stray path is harmless and can be deleted in two clicks.

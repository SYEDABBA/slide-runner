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

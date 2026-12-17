# App notes: what the shipped app needs next

Written 2026-12-17 against 0.8.8. Findings from the first-five-minutes audit, the APK size breakdown, and two proposals that are the owner's decisions, not an agent's.

## 1. The APK is 147 MB. Here is where it goes.

Measured from the downloaded 0.8.8 APK (147,438,964 bytes), not estimated:

| what | size | note |
| --- | --- | --- |
| native libraries | 72.4 MB | `libgodot_android.so` 65.5 MB plus `libc++_shared.so` 6.9 MB, arm64 only, stored uncompressed in the APK |
| textures (`.ctex`) | 38.9 MB | dominated by eight `ground0..7.png` imports at 3.6 to 5.4 MB each, about 35.5 MB of the total |
| music (`.oggvorbisstr`) | 24.8 MB | nine tracks at roughly 2.7 to 3.1 MB each |
| Java/Kotlin (`.dex`) | 23.6 MB | AdMob, Firebase and Google Sign-In libraries |
| everything else | about 5 MB | png icons, scripts, resources |

For a thirty second runner on a cheap phone over a metered connection this is the biggest barrier to someone downloading the game at all.

### What could come out, in order of value for the effort

1. **The ground textures, about 35 MB.** Eight large ground images imported lossless. Two levers, both quality-neutral for flat-colour terrain seen at speed: import them at a lower resolution, or turn on VRAM compression (ETC2/ASTC) for them. Realistic saving 25 to 30 MB.
2. **The music, about 25 MB.** Nine full tracks. Any the game does not actually play can go; the rest can be re-encoded at a lower bitrate, which for a mobile speaker is inaudible. Realistic saving 10 to 20 MB.
3. **The native library, 65 MB, stored uncompressed.** Zipping the `.so` inside the APK, and confirming no debug symbols are in it, typically saves 15 to 20 MB of download with no behavioural change at all.
4. **The Java/Kotlin libraries, 23.6 MB.** Firebase and Google Sign-In are only needed for account sign-in. Android shrinking (R8) would cut a lot of this, but it is the riskiest item: reflection-based libraries can break in ways that only show on a device, and nothing here can run an APK.

A realistic first pass, items 1 to 3, should land in the 70 to 90 MB range. Nothing here has been changed: export settings are untouched until the owner says what the quality cost is acceptable at.

Done on 2026-12-17, shipped as 0.9.1: **118,220,596 bytes down to 57,382,048**. Two changes did it, and both are now in the build: the native libs are stored deflated instead of uncompressed (48.4 MB off the download) and the eight ground textures are generated at 1024 instead of 2048 (12.4 MB off the download, 16.8 MB of image data less, indistinguishable at phone size in a side-by-side render).

**The install-size trade, in one line: the download halves and the phone stores about 12 MB more, because the libs are extracted at install instead of mapped out of the APK, roughly 118 MB installed before and 130 MB after. That is a deliberate trade, not a free win.** Keeping the libs compressed is the right side of it: the download is what stops someone, the storage is what annoys them afterwards.

## 2. The interstitial lands on the result card

On every third run the ad fires the instant the run ends, so it covers the result card before the player has read their score. In a capture it is the mock test-ad panel; in a shipped build it is a real ad at the same moment.

This is worth telling the owner in product terms, not technical ones: the moment after a run is the moment a player decides whether to go again, and an ad there is the placement most likely to make them put the phone down. The defensible placement is after the result has been read, on the way back to the lobby, gated by a cooldown. That is also what the web-port notes concluded for the CrazyGames build.

Not changed: it is ad behaviour and it is the owner's call.

## 3. Proposal: a designed end frame for covers

Status: proposal only, nothing built.

The Instagram grid and the reels list need a still per clip. Every frame of a run shares one palette and one chase angle, so no frame stands out: the arena clip and the meteor clip read as flat colour tiles side by side.

The proposal is to give every run one designed frame at the end: the result card, carrying the map name, the distance and the character, in a fixed layout. The card already exists and is already legible; it only needs composing as a picture so any run produces a frame that reads at grid size.

Why this one: it is the cheapest fix that works, it needs no new art or scene or capture work, it makes the grid look like one account instead of unrelated colour fields, and it protects the result card, which matters more now that an ad currently lands on it.

The alternative, a brief distinct moment inside each run such as a colour flash on a combo milestone, is more fun and more work, and it is art direction rather than layout. Separate decision.

Not decided here: whether the card is the cover at all, what it should look like, and whether the character should appear on it.

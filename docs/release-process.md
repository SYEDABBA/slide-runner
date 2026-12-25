# Release process

## Publishing is a tag, not a push

A push to `main` builds the APK and does **not** publish it. The workflow prints what it did and stops. The public link keeps serving the last tagged release.

To publish:

```
git tag v0.8.9
git push origin v0.8.9
```

That rebuilds from the tag and replaces the `apk-latest` release. The release note carries the commit it was built from, so any served file can be traced back to a commit.

Why it works this way: the workflow used to delete and recreate the release on every push to `main`, so every commit was a public release whether or not anyone had decided it should be, and the workflow reported success either way. On 2026-12-17 that published a size-reduction build automatically, which was benign only because the change had been checked first. A tag is a deliberate act, it is recorded in the repository, and it cannot happen by accident from an ordinary commit.

Do not put the publish step back on push. If a release must be cut from an existing commit, tag that commit.

## Version numbers

Three places must move together in the same commit, or the in-app update check misbehaves:

1. `godot/godot/export_presets.cfg` - `version/name` and `version/code`.
2. `godot/godot/main.gd` - `const APP_CODE`, which must equal `version/code`.
3. `version.json` at the repo root - `version` and `code`, which is what installed builds read.

If `version.json` is ahead of the build, the popup appears on the current build. If `APP_CODE` is
behind the build, the popup appears every launch. If `version.json` is behind, nobody is ever told
about an update. The update check fetches `version.json` from
`https://raw.githubusercontent.com/SYEDABBA/slide-runner/main/version.json`, which raw caches for
about five minutes, so a release note may take a few minutes to reach phones.



Patch numbers are for fixes. Bump the minor only when the game itself changes, never for a size or build change. On 2026-12-17 the version went 0.8.9 to 0.9.1 in one afternoon and 0.9.0 was a build that did not do what it claimed, which left the version number telling the owner nothing about how much had changed.

## Verifying what the link actually serves

The release page and the served file can disagree, so check the file:

```
curl -sL -o /tmp/slide.apk https://github.com/SYEDABBA/slide-runner/releases/download/apk-latest/slide.apk
sha256sum /tmp/slide.apk
```

Compare that hash with the asset digest from the releases API (`assets[].digest`), and read `versionName` out of the APK's `AndroidManifest.xml` rather than trusting the page. Checked this way on 2026-12-17: 0.8.9, 118,220,596 bytes, sha256 `c642fa80dbdac91992b783315a47edd11d88c164b7978470ebeafa24ecf2be4f`, matching the asset digest exactly.

Latest check, 2026-12-17: 0.9.1, 57,382,048 bytes, sha256 `ea82051c221d1fcdff16ac15364460629935c932cc7ef3d543c916003376459e`, matching the asset digest, `versionName` 0.9.1 in the manifest. The build now also fails if any `.so` in the produced APK is stored uncompressed, so the lib compression cannot silently regress.

## What the build does not do

It cannot run the APK. There is no device, emulator, adb or KVM in the agent environment, so the Android-only paths (AdMob, Google sign-in) are unverified by anything except the owner installing it. Engine-level behaviour can be verified by running the same project source locally.

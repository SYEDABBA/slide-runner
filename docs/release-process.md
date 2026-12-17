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

## Verifying what the link actually serves

The release page and the served file can disagree, so check the file:

```
curl -sL -o /tmp/slide.apk https://github.com/SYEDABBA/slide-runner/releases/download/apk-latest/slide.apk
sha256sum /tmp/slide.apk
```

Compare that hash with the asset digest from the releases API (`assets[].digest`), and read `versionName` out of the APK's `AndroidManifest.xml` rather than trusting the page. Checked this way on 2026-12-17: 0.8.9, 118,220,596 bytes, sha256 `c642fa80dbdac91992b783315a47edd11d88c164b7978470ebeafa24ecf2be4f`, matching the asset digest exactly.

## What the build does not do

It cannot run the APK. There is no device, emulator, adb or KVM in the agent environment, so the Android-only paths (AdMob, Google sign-in) are unverified by anything except the owner installing it. Engine-level behaviour can be verified by running the same project source locally.

# Performance report

## What can and cannot be measured here

The build machine has no GPU: Godot renders with software OpenGL under Xvfb. Frame rate measured
there says nothing about a phone, so this report does NOT quote FPS. What it does quote is the
engine's own per-frame process time (the QA harness prints it as `QA_FPS`), which is comparable
between builds on the same machine, and the APK size.

## Per-map process time (160x284 software GL, QA bot, 11-15 samples)

Budget: stay under ~23 ms per frame.

| map | build | median ms |
|---|---|---|
| 9 Celestial Aqua | 0.12.4x | 21.7 |
| 10 Jungle Tempest | 0.12.45 | 20.3 - 21.1 |
| 10 Jungle Tempest | 0.12.46 | 20.55 |
| 11 Crystal Kingdom | 0.12.47 | 19.2 (seed 3) / 20.4 (seed 29) |
| 12 Ocean Titan | 0.12.48 | 19.5 (seed 29) / 19.9 (seed 3) |

Map 11's first cut measured 30-32 ms and had to be trimmed: the prism-shaft shader was being
compiled once per shaft, spires were built four per chunk and nothing had a cull distance. Caching
one shader, two spires per chunk and `visibility_range_end` on the new geometry brought it back
under budget.

## Baseline scene counters (0.12.34 / code 64, first zone, running)

| metric | value |
|---|---|
| draw calls | 283 - 334 |
| objects | 312 - 363 |
| nodes | 1179 - 1302 |
| primitives | 27,030 - 41,022 |

## APK size

| version | bytes |
|---|---|
| 0.12.35 | 57,439,744 |
| 0.12.46 | 57,452,988 |
| 0.12.47 | 57,456,660 |
| 0.12.48 | 57,461,948 |
| 0.12.49 | 57,462,204 |

The four new maps added about 22 KB in total: they are pure GDScript geometry, no new art files.

## Open performance work (from the 30-day spec)

- Graphics presets: LOW / BALANCED / HIGH exist today; ULTRA is not implemented.
- No LOD, occlusion culling or object pooling yet; water is a shader on a small mesh set.
- A real FPS measurement needs a device or an emulator with hardware GL; not available in this
  environment, so any FPS claim in a report would be invented. It is not made here.

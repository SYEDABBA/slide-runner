# Performance report

## What can and cannot be measured here

The build machine has no GPU: Godot renders with software OpenGL under Xvfb. Frame rate measured
there says nothing about a phone, so this report does NOT quote FPS. What it does quote are the
engine's own scene counters, which are device independent, and the APK size.

Measurements are taken from the running game (capture driver, 720x1280, software renderer) with the
engine's Performance monitors: draw calls, objects, nodes, primitives.

## Baseline (0.12.34 / code 64, first zone, running)

| metric | value |
|---|---|
| draw calls | 283 - 334 |
| objects | 312 - 363 |
| nodes | 1179 - 1302 |
| primitives | 27,030 - 41,022 |

The range covers the first zone plus its first transition; the low end is right after the start.

## APK size

| version | bytes |
|---|---|
| 0.12.32 | 57,439,628 |
| 0.12.33 | 57,439,608 |
| 0.12.34 | 57,439,608 |
| 0.12.35 | 57,439,744 |

Size is flat across the UI work, as expected: those builds change GDScript only.

## Open performance work (from the 30-day spec)

- Graphics presets: LOW / BALANCED / HIGH exist today; ULTRA is not implemented.
- No LOD, occlusion culling or object pooling yet; water is a shader on a small mesh set.
- A real FPS measurement needs a device or an emulator with hardware GL; not available in this
  environment, so any FPS claim in a report would be invented. It is not made here.

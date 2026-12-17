# Capture pipeline: how gameplay clips are made

Written 2026-12-17. This exists so the clip pipeline is documented somewhere other than an agent's memory. It is a capture tool, not part of the game.

## The short version

Clips are rendered from the real Godot project, on a virtual display, with software OpenGL, driven by scripted touch input. No phone, no emulator, no APK, no screen recording. The frames are the game rendering itself; nothing is composited, mocked up or post-processed beyond an H.264 encode.

## Where it lives

The pipeline is not in this repository and must not be added to it. It lives in the capture workspace:

- `tools/Godot_v4.3` — the engine binary. There is no GPU, so it runs under `xvfb-run` with the software OpenGL driver (llvmpipe). Godot cannot render with `--headless`: that gives a dummy renderer and no frames, so the virtual display is not optional.
- `build/` — a throwaway copy of the Godot project, patched for capture (fixed RNG seed, god-mode support, the capture driver). This copy is what renders. The shipping project is untouched by it.
- `build/capture_drive.gd` — the driver, reproduced at the bottom of this file.
- `render.sh` — one clip, god mode on. `render.sh <name> <mode> <map> <seconds> [v|h]`, where `v` is 720x1280 rendered and upscaled to 1080x1920, `h` is 1280x720 to 1920x1080.
- `render_nogod.sh` — the same without god mode, for crash clips.
- `clips/` — finished mp4s.

Modes: 0 Solo, 1 Race, 2 Arena, 3 Meteor, 4 Coin Frenzy, 5 Open World, 6 Rising Hazard, 7 Relay, 8 Trick Combo, 9 Canal and Farm Rush. Maps: 0 Sakura, 1 Golden Harvest, 2 Sunset Canyon, 3 Mystic Temple, 4 Neon Cyber, 5 Glacier and Lava, 6 Sky Temple, 7 Impossible.

## Why this is not a security question

The driver injects input by calling `Input.parse_input_event` with synthetic `InputEventScreenTouch` and `InputEventScreenDrag` events. That is legitimate inside a capture harness and it is the whole point: the game receives the same events a finger produces, so its own input handling, physics, camera, particles, HUD and audio generate every frame.

It is safe only because it is not in the game. `capture_drive.gd` is never added to the shipped project, is never an autoload there, and is never committed to this repository. If a build that ships to players ever contains input injection, a fixed RNG seed or a capture driver, that is a red flag and should be treated as one.

## Determinism

The capture copy patches a fixed RNG seed into `_ready`, and Godot's movie-maker mode renders at a fixed 24 fps with a fixed timestep. The same scenario therefore re-renders the same run, which is what makes a frame-by-frame diff between two builds meaningful.

## Making a clip

1. Pick mode, map and duration. Render. 60 to 80 seconds per clip at 720x1280 on software rendering.
2. Read the capture telemetry the patched build prints (`CAP_T` lines with run time, distance, player z and speed) to find the moment of interest. A crash shows up as the distance counter freezing.
3. Cut the clip around that moment with ffmpeg, keeping audio: `-c:v libx264 -crf 27 -pix_fmt yuv420p -c:a aac -b:a 128k`. Dropping `-c:a` is how a silent clip happens; check the result with ffprobe.
4. Verify from the file, not from the render log: pull frames at chosen timestamps, read the HUD, confirm the distance counter moves the way it should, confirm the first frame is not blank, confirm the stream list includes both video and audio.

## What this costs, realistically

Ten seconds to cut a clip once the interesting moment is known. The expensive part is finding a run that fails in the right place: one render per map attempt at 60 to 80 seconds, and the crash time is only knowable afterwards. Seven maps were attempted to get six crash clips; Mystic Temple, Neon Cyber and Sunset Canyon in solo mode ran twelve seconds without crashing at all.

## The driver, verbatim

Kept here for reference only. Never add this file to the Godot project or to the shipped build.

```gdscript
extends Node
# Capture-only driver for the Slide Runner clip pipeline.
# Not part of the shipped build and never committed to the repo.
#
# It feeds real InputEventScreenTouch / Drag events into the running game, so the
# game's own input handling, physics, camera, particles and HUD produce every
# frame. No stills, no mockups, no post effects: the clip is the game playing.
#
# Determinism: the project is patched to a fixed RNG seed and movie-maker mode
# renders at a fixed 24 fps with a fixed timestep, so re-rendering the same
# clip name reproduces the same run.

var main: Node = null
var dur := 15.0
var t := 0.0
var pressing := false
var pos := Vector2(360.0, 1000.0)
var phase := 0.0
var next_hop := 3.0
var next_slide := 7.0
var restart_at := 0.0
var crash_mode := false

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--capdur="):
			dur = float(a.substr(9))
		if a == "--crash":
			crash_mode = true
	await get_tree().process_frame
	main = get_tree().current_scene

func _touch(pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 0
	e.pressed = pressed
	e.position = pos
	Input.parse_input_event(e)
	pressing = pressed

func _drag(rel: Vector2) -> void:
	pos = (pos + rel).clamp(Vector2(40.0, 120.0), Vector2(680.0, 1240.0))
	var e := InputEventScreenDrag.new()
	e.index = 0
	e.position = pos
	e.relative = rel
	Input.parse_input_event(e)

func _process(delta: float) -> void:
	if main == null:
		return
	t += delta
	if t > dur:
		get_tree().quit()
		return
	var st := int(main.get("state"))
	if crash_mode and st == 2:
		# hold on the crash card instead of restarting the run
		return
	if st == 2:
		# crashed: let the game-over card land, then start the next run
		if restart_at == 0.0:
			restart_at = t + 1.2
		elif t > restart_at:
			restart_at = 0.0
			if pressing:
				_touch(false)
			main.call("start_game")
		return
	if st != 1:
		return
	if not pressing:
		_touch(true)
		return
	# steering: a slow wander plus a correction toward the wanted lane offset
	phase += delta
	var want: float = sin(phase * 0.55) * 1.5 + sin(phase * 1.7) * 0.7
	var cur: float = float(main.get("u"))
	_drag(Vector2(clampf((want - cur) * 42.0, -70.0, 70.0), 0.0))
	# hops and slides travel through the same gesture path a finger uses
	if t > next_hop:
		next_hop = t + 3.4
		_drag(Vector2(0.0, -46.0))
		_drag(Vector2(0.0, 30.0))
	if t > next_slide:
		next_slide = t + 8.0
		_drag(Vector2(0.0, 60.0))
		_drag(Vector2(0.0, -40.0))
```

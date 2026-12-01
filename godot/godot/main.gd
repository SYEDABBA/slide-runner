extends Node3D
# Slide Runner: 3-lane 3D arcade runner. Swipe left/right = lane, up = jump, down = slide.

const LANE_W := 3.0
const CHUNK_LEN := 40.0
const BASE_SPEED := 22.0
const GRAVITY := 38.0
const JUMP_V := 14.0

var state := 0 # 0 ready, 1 playing, 2 game over
var player: Node3D
var body: MeshInstance3D
var cam: Camera3D
var lane := 0
var px := 0.0
var py := 0.0
var vy := 0.0
var slide_t := 0.0
var speed := BASE_SPEED
var boost_t := 0.0
var dist := 0.0
var coins := 0
var best := 0
var next_z := 20.0
var over_t := 0.0
var chunks: Array = []
var obstacles: Array = []
var rng := RandomNumberGenerator.new()
var score_label: Label
var msg_label: Label
var touch_start := Vector2.ZERO
var touch_active := false
var swiped := false
var hue := 0.0
var autotest := false
var auto_t := 0.0
var run_time := 0.0


func _ready() -> void:
	rng.randomize()
	autotest = OS.get_cmdline_user_args().has("--autotest")
	load_best()
	build_world()
	build_ui()
	reset_game()
	show_ready()
	if autotest:
		start_game()


func load_best() -> void:
	var cf := ConfigFile.new()
	if cf.load("user://best.cfg") == OK:
		best = int(cf.get_value("s", "best", 0))


func save_best() -> void:
	var cf := ConfigFile.new()
	cf.set_value("s", "best", best)
	cf.save("user://best.cfg")


func mat(c: Color, glow := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	if glow:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = 0.6
	return m


func add_box(parent: Node, size: Vector3, pos: Vector3, c: Color, glow := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat(c, glow)
	mi.position = pos
	parent.add_child(mi)
	return mi


func build_world() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.04, 0.04, 0.14)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.65, 0.85)
	env.ambient_light_energy = 0.9
	env.fog_enabled = true
	env.fog_light_color = Color(0.04, 0.04, 0.14)
	env.fog_density = 0.012
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55.0, -30.0, 0.0)
	sun.light_energy = 1.1
	add_child(sun)

	player = Node3D.new()
	add_child(player)
	body = MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.5
	cm.height = 1.8
	body.mesh = cm
	body.material_override = mat(Color(0.2, 0.8, 1.0), true)
	body.position = Vector3(0, 0.9, 0)
	player.add_child(body)

	cam = Camera3D.new()
	cam.fov = 70.0
	cam.far = 400.0
	add_child(cam)
	cam.position = Vector3(0, 4.2, 7.5)
	cam.look_at(Vector3(0, 1.0, -10.0))


func build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	score_label = Label.new()
	score_label.position = Vector2(24, 12)
	score_label.add_theme_font_size_override("font_size", 40)
	layer.add_child(score_label)
	msg_label = Label.new()
	msg_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	msg_label.add_theme_font_size_override("font_size", 52)
	layer.add_child(msg_label)


func reset_game() -> void:
	for ch in chunks:
		if is_instance_valid(ch):
			ch.queue_free()
	chunks.clear()
	obstacles.clear()
	lane = 0
	px = 0.0
	py = 0.0
	vy = 0.0
	slide_t = 0.0
	speed = BASE_SPEED
	boost_t = 0.0
	dist = 0.0
	coins = 0
	next_z = 20.0
	player.position = Vector3(0, 0, 0)
	body.scale = Vector3.ONE
	body.position = Vector3(0, 0.9, 0)
	extend_track()
	update_score()


func show_ready() -> void:
	state = 0
	msg_label.text = "SLIDE RUNNER\nSwipe left/right: lane\nSwipe up: jump, down: slide\nTap to start\nBest: %d" % best


func start_game() -> void:
	reset_game()
	state = 1
	msg_label.text = ""
	run_time = 0.0


func game_over() -> void:
	state = 2
	over_t = 0.0
	var sc := get_score()
	if sc > best:
		best = sc
		save_best()
	msg_label.text = "GAME OVER\nScore: %d   Best: %d\nTap to play again" % [sc, best]


func get_score() -> int:
	return int(dist / 3.0) + coins * 10


func update_score() -> void:
	score_label.text = "Score %d   Coins %d" % [get_score(), coins]


func extend_track() -> void:
	var pz := player.position.z
	while next_z > pz - 170.0:
		spawn_chunk(next_z)
		next_z -= CHUNK_LEN


func spawn_chunk(z0: float) -> void:
	var ch := Node3D.new()
	ch.position = Vector3(0, 0, z0 - CHUNK_LEN / 2.0)
	add_child(ch)
	hue = fmod(hue + 0.04, 1.0)
	var c := Color.from_hsv(hue, 0.7, 0.95)
	add_box(ch, Vector3(LANE_W * 3.0 + 1.0, 0.5, CHUNK_LEN), Vector3(0, -0.25, 0), Color.from_hsv(hue, 0.5, 0.35))
	add_box(ch, Vector3(0.25, 0.6, CHUNK_LEN), Vector3(-5.2, 0.1, 0), c, true)
	add_box(ch, Vector3(0.25, 0.6, CHUNK_LEN), Vector3(5.2, 0.1, 0), c, true)
	add_box(ch, Vector3(0.12, 0.05, CHUNK_LEN), Vector3(-1.5, 0.03, 0), c, true)
	add_box(ch, Vector3(0.12, 0.05, CHUNK_LEN), Vector3(1.5, 0.03, 0), c, true)
	chunks.append(ch)
	if z0 > -30.0:
		return
	for r in range(4):
		var z := z0 - 5.0 - float(r) * 9.0
		spawn_row(ch, z)


func spawn_row(ch: Node3D, z: float) -> void:
	var lz := z - ch.position.z
	var kind := rng.randi_range(0, 5)
	var free_lane := rng.randi_range(-1, 1)
	if kind == 0:
		for l in range(-1, 2):
			if l != free_lane:
				var n := add_box(ch, Vector3(2.4, 2.2, 1.5), Vector3(float(l) * LANE_W, 1.1, lz), Color(0.9, 0.2, 0.3), true)
				obstacles.append({"n": n, "t": 0, "z": z, "l": l, "d": 0.75, "used": false})
	elif kind == 1:
		var n1 := add_box(ch, Vector3(9.4, 0.8, 0.8), Vector3(0, 0.4, lz), Color(1.0, 0.7, 0.1), true)
		obstacles.append({"n": n1, "t": 1, "z": z, "l": 99, "d": 0.4, "used": false})
	elif kind == 2:
		var n2 := add_box(ch, Vector3(9.4, 0.9, 0.8), Vector3(0, 2.0, lz), Color(0.6, 0.3, 1.0), true)
		obstacles.append({"n": n2, "t": 2, "z": z, "l": 99, "d": 0.4, "used": false})
	elif kind == 3:
		var n3 := add_box(ch, Vector3(2.4, 0.15, 4.0), Vector3(float(free_lane) * LANE_W, 0.08, lz), Color(0.2, 1.0, 0.4), true)
		obstacles.append({"n": n3, "t": 3, "z": z, "l": free_lane, "d": 2.0, "used": false})
	else:
		for i in range(5):
			var cz := z - float(i) * 1.8
			var coin := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.45
			cyl.bottom_radius = 0.45
			cyl.height = 0.12
			coin.mesh = cyl
			coin.material_override = mat(Color(1.0, 0.85, 0.1), true)
			coin.rotation_degrees = Vector3(90, 0, 0)
			coin.position = Vector3(float(free_lane) * LANE_W, 1.0, cz - ch.position.z)
			ch.add_child(coin)
			obstacles.append({"n": coin, "t": 4, "z": cz, "l": free_lane, "d": 0.5, "used": false})


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_start = event.position
			touch_active = true
			swiped = false
		else:
			if touch_active and not swiped:
				on_tap()
			touch_active = false
	elif event is InputEventScreenDrag:
		if touch_active and not swiped:
			var d: Vector2 = event.position - touch_start
			if d.length() > 50.0:
				swiped = true
				if state != 1:
					on_tap()
				elif absf(d.x) > absf(d.y):
					move_lane(1 if d.x > 0.0 else -1)
				elif d.y < 0.0:
					do_jump()
				else:
					do_slide()
	elif event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode == KEY_LEFT or event.keycode == KEY_A:
				move_lane(-1)
			elif event.keycode == KEY_RIGHT or event.keycode == KEY_D:
				move_lane(1)
			elif event.keycode == KEY_UP or event.keycode == KEY_W or event.keycode == KEY_SPACE:
				if state == 1:
					do_jump()
				else:
					on_tap()
			elif event.keycode == KEY_DOWN or event.keycode == KEY_S:
				do_slide()


func on_tap() -> void:
	if state == 0:
		start_game()
	elif state == 2 and over_t > 0.6:
		start_game()


func move_lane(dir: int) -> void:
	if state != 1:
		return
	lane = clampi(lane + dir, -1, 1)


func do_jump() -> void:
	if state == 1 and py <= 0.05:
		vy = JUMP_V
		slide_t = 0.0


func do_slide() -> void:
	if state != 1:
		return
	slide_t = 0.7
	if py > 0.05:
		vy = -22.0


func die() -> void:
	game_over()


func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	if autotest:
		run_autotest(delta)
	if state == 1:
		update_play(delta)
	elif state == 2:
		over_t += delta
	for o in obstacles:
		if o["t"] == 4 and is_instance_valid(o["n"]):
			o["n"].rotate_y(delta * 4.0)
	update_camera(delta)


func run_autotest(delta: float) -> void:
	auto_t += delta
	if auto_t > 0.4:
		auto_t = 0.0
		var r := rng.randi_range(0, 3)
		if r == 0:
			move_lane(-1)
		elif r == 1:
			move_lane(1)
		elif r == 2:
			do_jump()
		else:
			do_slide()
	if state == 2 and over_t > 0.8:
		start_game()
	run_time += delta
	if run_time > 400.0:
		get_tree().quit()


func update_play(delta: float) -> void:
	boost_t = maxf(0.0, boost_t - delta)
	var target := BASE_SPEED + minf(dist * 0.01, 25.0)
	if boost_t > 0.0:
		target *= 1.6
	speed = lerpf(speed, target, minf(1.0, delta * 3.0))
	player.position.z -= speed * delta
	dist += speed * delta
	px = lerpf(px, float(lane) * LANE_W, minf(1.0, delta * 12.0))
	player.position.x = px
	vy -= GRAVITY * delta
	py += vy * delta
	if py <= 0.0:
		py = 0.0
		vy = 0.0
	slide_t = maxf(0.0, slide_t - delta)
	player.position.y = py
	var sy := 0.45 if slide_t > 0.0 else 1.0
	body.scale = Vector3(1.0, sy, 1.0)
	body.position = Vector3(0, 0.9 * sy, 0)
	extend_track()
	cull()
	check_collisions()
	update_score()


func cull() -> void:
	var pz := player.position.z
	var keep: Array = []
	for ch in chunks:
		if is_instance_valid(ch):
			if ch.position.z > pz + 60.0:
				ch.queue_free()
			else:
				keep.append(ch)
	chunks = keep
	var ok: Array = []
	for o in obstacles:
		if is_instance_valid(o["n"]) and float(o["z"]) < pz + 60.0:
			ok.append(o)
	obstacles = ok


func check_collisions() -> void:
	var pz := player.position.z
	for o in obstacles:
		if o["used"] or not is_instance_valid(o["n"]):
			continue
		if absf(float(o["z"]) - pz) > float(o["d"]) + 0.5:
			continue
		var in_lane: bool = (int(o["l"]) == 99) or absf(px - float(o["l"]) * LANE_W) < 1.3
		if not in_lane:
			continue
		var t: int = int(o["t"])
		if t == 0:
			die()
			return
		elif t == 1:
			if py < 0.8:
				die()
				return
		elif t == 2:
			if slide_t <= 0.0:
				die()
				return
		elif t == 3:
			o["used"] = true
			boost_t = 1.8
		elif t == 4:
			o["used"] = true
			o["n"].visible = false
			coins += 1


func update_camera(delta: float) -> void:
	var pz := player.position.z
	var want := Vector3(px * 0.6, 4.2, pz + 7.5)
	cam.position = cam.position.lerp(want, minf(1.0, delta * 8.0))
	cam.look_at(Vector3(px * 0.4, 1.0, pz - 10.0))
	var tf := 85.0 if boost_t > 0.0 else 70.0
	cam.fov = lerpf(cam.fov, tf, minf(1.0, delta * 4.0))

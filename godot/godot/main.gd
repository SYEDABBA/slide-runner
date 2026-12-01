extends Node3D
# Slide Runner v2: stylised 3D slide and ramp runner. Mole in a blue swim ring.
# Zone 1: Cherry Blossom Canal and Railway Town. Zone 2: Autumn Harvest Farm.

const CHUNK_LEN := 40.0
const ZONE_CHUNKS := 14
const GRAVITY := 30.0
const NAMES := ["ZONE 1: CHERRY BLOSSOM CANAL", "ZONE 2: AUTUMN HARVEST FARM"]

var state := 0 # 0 ready, 1 playing, 2 over
var player: Node3D
var rig: Node3D
var cam: Camera3D
var env: Environment
var sky_mat: ProceduralSkyMaterial
var sun: DirectionalLight3D
var fx: CPUParticles3D
var petals: CPUParticles3D

var u := 0.0            # lateral offset from track centre
var u_target := 0.0
var py := 0.0           # height above ground
var vy := 0.0
var speed := 24.0
var boost_t := 0.0
var dist := 0.0
var coins := 0
var smashed := 0
var best := 0
var shake := 0.0
var cam_roll := 0.0
var over_t := 0.0
var zone := 0
var last_zone := -1
var banner_t := 0.0
var next_idx := -1
var chunks: Dictionary = {}   # idx -> Node3D
var obstacles: Array = []
var debris: Array = []
var spinners: Array = []
var movers: Array = []
var wheat: Dictionary = {}    # idx -> {mm, pos}
var rng := RandomNumberGenerator.new()
var touch_start := Vector2.ZERO
var touch_moved := 0.0
var touching := false
var touch_t := 0.0

var hud_dist: Label
var hud_coin: Label
var hud_speed: Label
var hud_msg: Label
var hud_banner: Label

var sfx: Dictionary = {}
var sfx_players: Array = []
var sfx_i := 0
var music: AudioStreamPlayer

var autotest := false
var auto_t := 0.0
var run_time := 0.0
var shot_path := ""
var shot_at := 4.0
var shot_taken := false
var god := false
var start_idx := 0
var paused := false
var pause_btn: Button
var zone_btns: Array = []
var splashed: Dictionary = {}
var swayers: Array = []
var drifters: Array = []
var menu_row: HBoxContainer
var speed_btn: Button
var set_btn: Button
var settings_panel: Panel
var speed_bar: ProgressBar
var boost_fx: CPUParticles3D
var splash_fx: CPUParticles3D
var water_shader: Shader
var wheat_shader: Shader
var in_water := false
var music_on := true
var music_vol := 0.6
var sfx_vol := 0.9
var sfx_mute := false
var preset := 1
var gfx := 0
var speed_group_btns: Array = []
var restart_btn: Button
const PM := [0.72, 1.0, 1.4]
const MAXS := [55.0, 75.0, 100.0]
const LAUNCH := [12.5, 15.0, 19.0]
const FOVB := [88.0, 95.0, 104.0]
const SHK := [0.7, 1.0, 1.3]
const PRESET_NAMES := ["LOW", "MID", "HIGH"]
const GFX_NAMES := ["BALANCED", "HIGH", "ULTRA"]
const WHEAT_N := [260, 380, 520]
const PETAL_N := [14, 30, 50]


# ---------------------------------------------------------------- terrain math
func amp(z: float) -> float:
	return clampf(-z / 150.0, 0.0, 1.0)


func curve(z: float) -> float:
	return amp(z) * (12.0 * sin(z * 0.012) + 5.0 * sin(z * 0.031 + 1.0))


func dcurve(z: float) -> float:
	return (curve(z - 1.0) - curve(z + 1.0)) / -2.0


func hgt(z: float) -> float:
	return z * 0.03 + 2.0 * sin(z * 0.04) * amp(z)


func idx_of(z: float) -> int:
	return int(floor(-z / CHUNK_LEN))


func is_tunnel(idx: int) -> bool:
	return idx >= 3 and idx % 6 == 4


func zone_of(idx: int) -> int:
	return (maxi(idx, 0) / ZONE_CHUNKS) % 2


const TR := 7.0

func prof(uu: float, z: float) -> float:
	if is_tunnel(idx_of(z)):
		var c := clampf(uu, -TR * 0.82, TR * 0.82)
		return TR - sqrt(TR * TR - c * c)
	return 0.0


func wpos(uu: float, z: float, dy := 0.0) -> Vector3:
	return Vector3(curve(z) + uu, hgt(z) + prof(uu, z) + dy, z)


# ---------------------------------------------------------------- setup
func _ready() -> void:
	rng.randomize()
	var args := OS.get_cmdline_user_args()
	autotest = args.has("--autotest")
	for a in args:
		if a.begins_with("--shot="):
			shot_path = a.substr(7)
		if a == "--god":
			god = true
		if a.begins_with("--startidx="):
			start_idx = int(a.substr(11))
		if a.begins_with("--shotat="):
			shot_at = float(a.substr(9))
	load_best()
	load_settings()
	build_world()
	build_player()
	build_ui()
	build_audio()
	apply_settings()
	get_viewport().size_changed.connect(on_resize)
	on_resize()
	reset_game()
	show_ready()
	if autotest:
		start_game()


func on_resize() -> void:
	var s := get_viewport().get_visible_rect().size
	if s.y > s.x:
		cam.keep_aspect = Camera3D.KEEP_WIDTH
	else:
		cam.keep_aspect = Camera3D.KEEP_HEIGHT


func load_best() -> void:
	var cf := ConfigFile.new()
	if cf.load("user://best.cfg") == OK:
		best = int(cf.get_value("s", "best", 0))


func load_settings() -> void:
	var cf := ConfigFile.new()
	if cf.load("user://settings.cfg") == OK:
		music_on = bool(cf.get_value("a", "music_on", true))
		music_vol = float(cf.get_value("a", "music_vol", 0.6))
		sfx_vol = float(cf.get_value("a", "sfx_vol", 0.9))
		sfx_mute = bool(cf.get_value("a", "sfx_mute", false))
		preset = clampi(int(cf.get_value("g", "preset", 1)), 0, 2)
		gfx = clampi(int(cf.get_value("g", "gfx", 0)), 0, 2)


func save_settings() -> void:
	var cf := ConfigFile.new()
	cf.set_value("a", "music_on", music_on)
	cf.set_value("a", "music_vol", music_vol)
	cf.set_value("a", "sfx_vol", sfx_vol)
	cf.set_value("a", "sfx_mute", sfx_mute)
	cf.set_value("g", "preset", preset)
	cf.set_value("g", "gfx", gfx)
	cf.save("user://settings.cfg")


func apply_settings() -> void:
	if music:
		music.volume_db = linear_to_db(maxf(music_vol, 0.0001)) - 10.0
		if music_on and not music.playing:
			music.play()
		if not music_on:
			music.stop()
	if sun:
		sun.shadow_enabled = (gfx == 2)
		sun.directional_shadow_max_distance = 70.0
	if petals:
		petals.amount = PETAL_N[gfx]
	if speed_btn:
		speed_btn.text = "Speed: " + PRESET_NAMES[preset]


func save_best() -> void:
	var cf := ConfigFile.new()
	cf.set_value("s", "best", best)
	cf.save("user://best.cfg")


func mat(c: Color, glow := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.8
	m.rim_enabled = true
	m.rim = 0.25
	m.rim_tint = 0.5
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = glow
	return m


func add_box(parent: Node, size: Vector3, pos: Vector3, c: Color, glow := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat(c, glow)
	mi.position = pos
	parent.add_child(mi)
	return mi


func add_sphere(parent: Node, r: float, pos: Vector3, c: Color, sc := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 12
	sm.rings = 6
	mi.mesh = sm
	mi.material_override = mat(c)
	mi.position = pos
	mi.scale = sc
	parent.add_child(mi)
	return mi


func add_cyl(parent: Node, r1: float, r2: float, h: float, pos: Vector3, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r2
	cm.bottom_radius = r1
	cm.height = h
	cm.radial_segments = 10
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = mat(c)
	mi.position = pos
	parent.add_child(mi)
	return mi


func make_shaders() -> void:
	water_shader = Shader.new()
	water_shader.code = """shader_type spatial;
render_mode cull_disabled;
uniform vec4 c1 : source_color = vec4(0.08, 0.62, 0.95, 1.0);
uniform vec4 c2 : source_color = vec4(0.1, 0.88, 0.9, 1.0);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float r = sin(wp.x * 1.7 + TIME * 1.5) * sin(wp.z * 0.6 - TIME * 2.5) + sin(wp.z * 2.3 - TIME * 3.0 + wp.x) * 0.5;
	vec3 col = mix(c1.rgb, c2.rgb, r * 0.25 + 0.5);
	float e = abs(UV.x - 0.5) * 2.0;
	float foam = smoothstep(0.8, 0.96, e + 0.04 * sin(wp.z * 3.0 + TIME * 2.0));
	float spark = pow(max(sin(wp.x * 9.0 + TIME * 4.0) * sin(wp.z * 7.0 - TIME * 3.0), 0.0), 8.0);
	ALBEDO = mix(col, vec3(1.0), foam);
	EMISSION = col * 0.15 + vec3(spark * 0.8);
	ROUGHNESS = 0.25;
	SPECULAR = 0.8;
}
"""
	wheat_shader = Shader.new()
	wheat_shader.code = """shader_type spatial;
varying vec3 wp;
varying float hy;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wp = w;
	hy = clamp(VERTEX.y / 1.5 + 0.5, 0.0, 1.0);
	float wave = sin(TIME * 2.0 + w.z * 0.25 + w.x * 0.15) * 0.5 + sin(TIME * 3.1 + w.z * 0.6) * 0.2;
	VERTEX.x += wave * 0.25 * hy;
}
void fragment() {
	float n = sin(wp.x * 3.7) * sin(wp.z * 2.9) * 0.5 + 0.5;
	vec3 base = mix(vec3(0.85, 0.5, 0.1), vec3(1.0, 0.82, 0.28), hy);
	ALBEDO = mix(base, base * vec3(1.1, 0.9, 0.8), n * 0.5);
	EMISSION = base * 0.1;
	ROUGHNESS = 0.7;
}
"""


func water_mat() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = water_shader
	return m


func build_world() -> void:
	make_shaders()
	var we := WorldEnvironment.new()
	env = Environment.new()
	var sky := Sky.new()
	sky_mat = ProceduralSkyMaterial.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.9, 1.0)
	env.ambient_light_energy = 0.75
	env.fog_enabled = true
	env.fog_density = 0.006
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, -35.0, 0.0)
	sun.light_energy = 1.0
	add_child(sun)
	cam = Camera3D.new()
	cam.fov = 75.0
	cam.far = 500.0
	cam.current = true
	add_child(cam)
	set_zone_look(0, 1.0)

	petals = CPUParticles3D.new()
	petals.amount = 50
	petals.lifetime = 4.0
	petals.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	petals.emission_box_extents = Vector3(14, 1, 14)
	petals.direction = Vector3(0, -1, 0)
	petals.spread = 30.0
	petals.gravity = Vector3(0.5, -1.2, 0.0)
	petals.initial_velocity_min = 0.5
	petals.initial_velocity_max = 1.5
	var pq := QuadMesh.new()
	pq.size = Vector2(0.22, 0.22)
	petals.mesh = pq
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.albedo_color = Color(1.0, 0.7, 0.8)
	pm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	pm.cull_mode = BaseMaterial3D.CULL_DISABLED
	petals.material_override = pm
	cam.add_child(petals)
	petals.position = Vector3(0, 7, -10)


func set_zone_look(z: int, _t: float) -> void:
	if z == 0:
		sky_mat.sky_top_color = Color(0.25, 0.55, 0.95)
		sky_mat.sky_horizon_color = Color(0.8, 0.92, 1.0)
		sky_mat.ground_horizon_color = Color(0.8, 0.92, 1.0)
		sky_mat.ground_bottom_color = Color(0.6, 0.8, 0.95)
		env.fog_light_color = Color(0.8, 0.92, 1.0)
		sun.light_color = Color(1.0, 0.97, 0.92)
	else:
		sky_mat.sky_top_color = Color(0.9, 0.5, 0.25)
		sky_mat.sky_horizon_color = Color(1.0, 0.82, 0.55)
		sky_mat.ground_horizon_color = Color(1.0, 0.82, 0.55)
		sky_mat.ground_bottom_color = Color(0.9, 0.7, 0.4)
		env.fog_light_color = Color(1.0, 0.82, 0.55)
		sun.light_color = Color(1.0, 0.85, 0.65)
	if petals:
		var m := petals.material_override as StandardMaterial3D
		m.albedo_color = Color(1.0, 0.7, 0.8) if z == 0 else Color(0.95, 0.5, 0.15)


func build_player() -> void:
	player = Node3D.new()
	add_child(player)
	rig = Node3D.new()
	player.add_child(rig)
	var ring := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.62
	t.outer_radius = 1.08
	t.rings = 20
	t.ring_segments = 10
	ring.mesh = t
	ring.material_override = mat(Color(0.1, 0.5, 1.0), 0.25)
	ring.position = Vector3(0, 0.3, 0)
	rig.add_child(ring)
	var stripe := MeshInstance3D.new()
	var t2 := TorusMesh.new()
	t2.inner_radius = 0.9
	t2.outer_radius = 1.09
	t2.rings = 20
	t2.ring_segments = 6
	stripe.mesh = t2
	stripe.material_override = mat(Color(1, 1, 1))
	stripe.position = Vector3(0, 0.3, 0)
	stripe.scale = Vector3(1, 0.5, 1)
	rig.add_child(stripe)
	var brown := Color(0.22, 0.15, 0.12)
	add_sphere(rig, 0.55, Vector3(0, 0.62, 0.05), brown, Vector3(1.0, 0.9, 1.0))
	add_sphere(rig, 0.4, Vector3(0, 1.2, -0.1), brown)
	add_sphere(rig, 0.1, Vector3(0, 1.15, -0.5), Color(1.0, 0.55, 0.65))
	add_sphere(rig, 0.07, Vector3(-0.15, 1.35, -0.34), Color(1, 1, 1))
	add_sphere(rig, 0.07, Vector3(0.15, 1.35, -0.34), Color(1, 1, 1))
	add_sphere(rig, 0.035, Vector3(-0.15, 1.35, -0.4), Color(0, 0, 0))
	add_sphere(rig, 0.035, Vector3(0.15, 1.35, -0.4), Color(0, 0, 0))
	add_sphere(rig, 0.12, Vector3(-0.3, 1.55, 0.0), brown)
	add_sphere(rig, 0.12, Vector3(0.3, 1.55, 0.0), brown)
	add_sphere(rig, 0.13, Vector3(-0.5, 0.8, -0.45), Color(0.95, 0.7, 0.6))
	add_sphere(rig, 0.13, Vector3(0.5, 0.8, -0.45), Color(0.95, 0.7, 0.6))

	fx = CPUParticles3D.new()
	fx.amount = 40
	fx.lifetime = 0.8
	fx.direction = Vector3(0, 1, 1)
	fx.spread = 40.0
	fx.initial_velocity_min = 2.0
	fx.initial_velocity_max = 5.0
	fx.gravity = Vector3(0, -9, 0)
	var fm := SphereMesh.new()
	fm.radius = 0.12
	fm.height = 0.24
	fm.radial_segments = 6
	fm.rings = 3
	fx.mesh = fm
	fx.material_override = mat(Color(0.75, 0.9, 1.0))
	player.add_child(fx)
	fx.position = Vector3(0, 0.2, 0.9)
	boost_fx = CPUParticles3D.new()
	boost_fx.amount = 36
	boost_fx.lifetime = 0.5
	boost_fx.direction = Vector3(0, 0.2, 1)
	boost_fx.spread = 15.0
	boost_fx.initial_velocity_min = 6.0
	boost_fx.initial_velocity_max = 10.0
	boost_fx.gravity = Vector3.ZERO
	var bm := SphereMesh.new()
	bm.radius = 0.16
	bm.height = 0.32
	bm.radial_segments = 6
	bm.rings = 3
	boost_fx.mesh = bm
	boost_fx.material_override = mat(Color(1.0, 0.85, 0.2), 2.0)
	boost_fx.emitting = false
	player.add_child(boost_fx)
	boost_fx.position = Vector3(0, 0.6, 0.9)
	splash_fx = CPUParticles3D.new()
	splash_fx.amount = 28
	splash_fx.lifetime = 0.7
	splash_fx.one_shot = true
	splash_fx.explosiveness = 1.0
	splash_fx.direction = Vector3(0, 1, 0)
	splash_fx.spread = 70.0
	splash_fx.initial_velocity_min = 4.0
	splash_fx.initial_velocity_max = 9.0
	splash_fx.gravity = Vector3(0, -14, 0)
	splash_fx.mesh = fm
	splash_fx.material_override = mat(Color(0.8, 0.95, 1.0), 0.6)
	splash_fx.emitting = false
	player.add_child(splash_fx)
	splash_fx.position = Vector3(0, 0.3, 0)


func build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud_dist = make_label(layer, 40, Control.PRESET_TOP_LEFT)
	hud_dist.position = Vector2(24, 14)
	hud_coin = make_label(layer, 40, Control.PRESET_TOP_RIGHT)
	hud_coin.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hud_coin.size = Vector2(300, 60)
	hud_coin.position = Vector2(-324, 14)
	hud_speed = make_label(layer, 30, Control.PRESET_BOTTOM_LEFT)
	hud_speed.position = Vector2(24, -64)
	hud_banner = make_label(layer, 44, Control.PRESET_CENTER_TOP)
	hud_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_banner.size = Vector2(1000, 70)
	hud_banner.position = Vector2(-500, 110)
	pause_btn = Button.new()
	pause_btn.text = "II"
	pause_btn.add_theme_font_size_override("font_size", 34)
	pause_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause_btn.size = Vector2(80, 70)
	pause_btn.position = Vector2(-104, 80)
	pause_btn.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_btn.pressed.connect(toggle_pause)
	layer.add_child(pause_btn)
	restart_btn = Button.new()
	restart_btn.text = "R"
	restart_btn.add_theme_font_size_override("font_size", 34)
	restart_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	restart_btn.size = Vector2(80, 70)
	restart_btn.position = Vector2(-194, 80)
	restart_btn.pressed.connect(func() -> void:
		if state == 1:
			start_game())
	layer.add_child(restart_btn)
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	menu_row = HBoxContainer.new()
	menu_row.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	menu_row.grow_horizontal = Control.GROW_DIRECTION_BOTH
	menu_row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	menu_row.position = Vector2(-400, -130)
	menu_row.size = Vector2(800, 80)
	menu_row.add_theme_constant_override("separation", 14)
	layer.add_child(menu_row)
	for z in range(2):
		var b := Button.new()
		b.text = "Zone %d" % (z + 1)
		b.add_theme_font_size_override("font_size", 32)
		b.custom_minimum_size = Vector2(170, 76)
		b.pressed.connect(pick_zone.bind(z))
		menu_row.add_child(b)
	speed_btn = Button.new()
	speed_btn.add_theme_font_size_override("font_size", 32)
	speed_btn.custom_minimum_size = Vector2(230, 76)
	speed_btn.pressed.connect(cycle_speed)
	menu_row.add_child(speed_btn)
	set_btn = Button.new()
	set_btn.text = "Settings"
	set_btn.add_theme_font_size_override("font_size", 32)
	set_btn.custom_minimum_size = Vector2(190, 76)
	set_btn.pressed.connect(open_settings)
	menu_row.add_child(set_btn)
	speed_bar = ProgressBar.new()
	speed_bar.show_percentage = false
	speed_bar.size = Vector2(260, 16)
	speed_bar.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	speed_bar.position = Vector2(24, -90)
	layer.add_child(speed_bar)
	build_settings(layer)
	hud_msg = make_label(layer, 50, Control.PRESET_FULL_RECT)
	hud_msg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


func make_toggle_row(parent: Node, text: String, on: bool, cb: Callable) -> void:
	var cbtn := CheckButton.new()
	cbtn.text = text
	cbtn.button_pressed = on
	cbtn.add_theme_font_size_override("font_size", 30)
	cbtn.custom_minimum_size = Vector2(0, 56)
	cbtn.toggled.connect(cb)
	parent.add_child(cbtn)


func make_slider_row(parent: Node, text: String, v: float, cb: Callable) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 28)
	parent.add_child(l)
	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.05
	sl.value = v
	sl.custom_minimum_size = Vector2(0, 40)
	sl.value_changed.connect(cb)
	parent.add_child(sl)


func build_settings(layer: Node) -> void:
	settings_panel = Panel.new()
	settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	settings_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	settings_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	settings_panel.size = Vector2(640, 620)
	settings_panel.position = Vector2(-320, -310)
	settings_panel.visible = false
	layer.add_child(settings_panel)
	var vb := VBoxContainer.new()
	vb.position = Vector2(30, 20)
	vb.size = Vector2(580, 580)
	vb.add_theme_constant_override("separation", 6)
	settings_panel.add_child(vb)
	var title := Label.new()
	title.text = "SETTINGS"
	title.add_theme_font_size_override("font_size", 40)
	vb.add_child(title)
	make_toggle_row(vb, "Music", music_on, func(v: bool) -> void:
		music_on = v
		apply_settings()
		save_settings())
	make_slider_row(vb, "Music volume", music_vol, func(v: float) -> void:
		music_vol = v
		apply_settings()
		save_settings())
	make_toggle_row(vb, "SFX mute", sfx_mute, func(v: bool) -> void:
		sfx_mute = v
		save_settings())
	make_slider_row(vb, "SFX volume", sfx_vol, func(v: float) -> void:
		sfx_vol = v
		save_settings())
	var sl_title := Label.new()
	sl_title.text = "Speed"
	sl_title.add_theme_font_size_override("font_size", 28)
	vb.add_child(sl_title)
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 10)
	vb.add_child(srow)
	var grp := ButtonGroup.new()
	for i in range(3):
		var sb := Button.new()
		sb.toggle_mode = true
		sb.button_group = grp
		sb.text = ["Low", "Mid", "High"][i]
		sb.add_theme_font_size_override("font_size", 30)
		sb.custom_minimum_size = Vector2(180, 62)
		sb.button_pressed = (i == preset)
		sb.pressed.connect(set_preset.bind(i))
		srow.add_child(sb)
		speed_group_btns.append(sb)
	var gb := Button.new()
	gb.add_theme_font_size_override("font_size", 30)
	gb.custom_minimum_size = Vector2(0, 62)
	gb.text = "Graphics: " + GFX_NAMES[gfx]
	gb.pressed.connect(func() -> void:
		gfx = (gfx + 1) % 3
		apply_settings()
		save_settings()
		gb.text = "Graphics: " + GFX_NAMES[gfx])
	vb.add_child(gb)
	var cl := Button.new()
	cl.add_theme_font_size_override("font_size", 32)
	cl.custom_minimum_size = Vector2(0, 66)
	cl.text = "Close"
	cl.pressed.connect(close_settings)
	vb.add_child(cl)


func cycle_speed() -> void:
	set_preset((preset + 1) % 3)


func set_preset(i: int) -> void:
	preset = i
	for k in range(speed_group_btns.size()):
		speed_group_btns[k].set_pressed_no_signal(k == preset)
	apply_settings()
	save_settings()


func open_settings() -> void:
	settings_panel.visible = true


func close_settings() -> void:
	settings_panel.visible = false


func make_label(parent: Node, fs: int, preset: int) -> Label:
	var l := Label.new()
	l.set_anchors_preset(preset)
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.1, 0.3))
	l.add_theme_constant_override("outline_size", 10)
	l.add_theme_color_override("font_color", Color(1, 1, 1))
	parent.add_child(l)
	return l


# ---------------------------------------------------------------- audio
func make_wav(data: PackedByteArray, rate: int, loop := false) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = data.size() / 2
	return w


func synth(f0: float, f1: float, dur: float, vol: float, noise: float, rate := 22050) -> AudioStreamWAV:
	var n := int(dur * rate)
	var d := PackedByteArray()
	d.resize(n * 2)
	var ph := 0.0
	for i in range(n):
		var t := float(i) / float(n)
		var f := lerpf(f0, f1, t)
		ph += f / float(rate)
		var env_a := pow(1.0 - t, 1.5)
		var s := sin(ph * TAU) * (1.0 - noise) + (rng.randf() * 2.0 - 1.0) * noise
		d.encode_s16(i * 2, int(clampf(s * env_a * vol, -1.0, 1.0) * 32000.0))
	return make_wav(d, rate)


func build_audio() -> void:
	sfx["smash"] = synth(200.0, 60.0, 0.35, 0.8, 0.8)
	sfx["boost"] = synth(300.0, 1100.0, 0.5, 0.6, 0.0)
	sfx["coin"] = synth(880.0, 1320.0, 0.18, 0.5, 0.0)
	sfx["crash"] = synth(120.0, 40.0, 0.7, 0.9, 0.7)
	sfx["splash"] = synth(900.0, 300.0, 0.4, 0.5, 0.9)
	sfx["land"] = synth(120.0, 70.0, 0.15, 0.6, 0.3)
	if FileAccess.file_exists("res://woohoo.b64"):
		var txt := FileAccess.get_file_as_string("res://woohoo.b64").strip_edges()
		var raw := Marshalls.base64_to_raw(txt)
		if raw.size() > 100:
			sfx["woohoo"] = make_wav(raw, 16000)
	for i in range(6):
		var p := AudioStreamPlayer.new()
		add_child(p)
		sfx_players.append(p)
	music = AudioStreamPlayer.new()
	music.volume_db = -12.0
	add_child(music)
	music.stream = make_music()
	music.play()


func make_music() -> AudioStreamWAV:
	var rate := 11025
	var notes := [0, 4, 7, 12, 7, 4, 0, 4, 2, 5, 9, 14, 9, 5, 2, 5, 4, 7, 11, 16, 11, 7, 4, 7, 5, 9, 12, 17, 12, 9, 7, 4]
	var per := int(rate * 0.25)
	var n: int = per * notes.size()
	var d := PackedByteArray()
	d.resize(n * 2)
	for k in range(notes.size()):
		var f := 261.63 * pow(2.0, float(notes[k]) / 12.0)
		for i in range(per):
			var t := float(i) / float(per)
			var s := sin(TAU * f * float(i) / float(rate)) * 0.5 + sin(TAU * f * 2.0 * float(i) / float(rate)) * 0.15
			s *= (1.0 - t) * 0.6 + 0.2
			d.encode_s16((k * per + i) * 2, int(s * 9000.0))
	return make_wav(d, rate, true)


func play_sfx(name: String, vol := 0.0) -> void:
	if not sfx.has(name) or sfx_mute:
		return
	var p: AudioStreamPlayer = sfx_players[sfx_i % sfx_players.size()]
	sfx_i += 1
	p.stream = sfx[name]
	p.volume_db = vol + linear_to_db(maxf(sfx_vol, 0.0001))
	p.play()


# ---------------------------------------------------------------- game flow
func reset_game() -> void:
	for k in chunks.keys():
		if is_instance_valid(chunks[k]):
			chunks[k].queue_free()
	chunks.clear()
	wheat.clear()
	obstacles.clear()
	spinners.clear()
	movers.clear()
	for d in debris:
		if is_instance_valid(d["n"]):
			d["n"].queue_free()
	debris.clear()
	u = 0.0
	u_target = 0.0
	py = 0.0
	vy = 0.0
	speed = 24.0 * PM[preset]
	boost_t = 0.0
	dist = 0.0
	coins = 0
	smashed = 0
	shake = 0.0
	zone = 0
	last_zone = -1
	next_idx = start_idx * ZONE_CHUNKS - 1
	splashed.clear()
	player.position = Vector3(0, 0, -2 - float(start_idx * ZONE_CHUNKS) * CHUNK_LEN)
	extend_track()
	update_player_xform(0.0)
	update_camera(1.0)


func toggle_pause() -> void:
	if state != 1:
		return
	paused = not paused
	get_tree().paused = paused
	pause_btn.text = ">" if paused else "II"
	menu_row.visible = paused
	if paused:
		for c in menu_row.get_children():
			c.visible = (c == set_btn or c == speed_btn)
		hud_msg.text = "PAUSED"
	else:
		for c in menu_row.get_children():
			c.visible = true
		hud_msg.text = ""
		settings_panel.visible = false


func pick_zone(z: int) -> void:
	start_idx = z
	start_game()


func show_ready() -> void:
	state = 0
	menu_row.visible = true
	hud_msg.text = "SLIDE RUNNER\nDrag left/right to steer, swipe up or tap to hop\nTap to start\nBest: %dm" % best


func start_game() -> void:
	menu_row.visible = false
	reset_game()
	state = 1
	hud_msg.text = ""
	run_time = 0.0
	play_sfx("boost", -6.0)


func game_over(why: String) -> void:
	state = 2
	over_t = 0.0
	shake = 1.0
	menu_row.visible = true
	play_sfx("crash")
	var sc := int(dist)
	if sc > best:
		best = sc
		save_best()
	hud_msg.text = "%s\n%d m   Coins %d   Smashed %d\nBest %d m\nTap to play again" % [why, sc, coins, smashed, best]


func on_tap() -> void:
	if state == 0:
		start_game()
	elif state == 2 and over_t > 0.7:
		start_game()
	elif state == 1:
		do_hop()


func do_hop() -> void:
	if state == 1 and py <= 0.1:
		vy = 10.0
		play_sfx("land", -10.0)


# ---------------------------------------------------------------- input
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			touching = true
			touch_start = event.position
			touch_moved = 0.0
			touch_t = 0.0
		else:
			if touching and touch_moved < 25.0 and touch_t < 0.35:
				on_tap()
			touching = false
	elif event is InputEventScreenDrag:
		if touching:
			touch_moved += event.relative.length()
			if state == 1:
				u_target += event.relative.x * 0.035
				if event.relative.y < -28.0:
					do_hop()
					touch_moved = 100.0
	elif event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode == KEY_SPACE or event.keycode == KEY_UP or event.keycode == KEY_W:
				if state == 1:
					do_hop()
				else:
					on_tap()


# ---------------------------------------------------------------- loop
func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	run_time += delta
	if touching:
		touch_t += delta
	if autotest:
		run_autotest(delta)
	if state == 1:
		update_play(delta)
	elif state == 2:
		over_t += delta
	animate(delta)
	update_camera(delta)
	if shot_path != "" and not shot_taken and run_time > shot_at:
		shot_taken = true
		var img := get_viewport().get_texture().get_image()
		img.save_png(shot_path)
		get_tree().quit()


func run_autotest(delta: float) -> void:
	auto_t += delta
	if auto_t > 0.5 and state == 1:
		auto_t = 0.0
		var r := rng.randi_range(0, 4)
		if r < 2:
			u_target += rng.randf_range(-2.5, 2.5)
		elif r == 2:
			do_hop()
	if state == 2 and over_t > 0.8:
		start_game()
	if run_time > 300.0:
		get_tree().quit()


func update_play(delta: float) -> void:
	var pz := player.position.z
	var idx := idx_of(pz)
	zone = zone_of(idx)
	if zone != last_zone:
		last_zone = zone
		set_zone_look(zone, 1.0)
		banner_t = 3.0
		hud_banner.text = NAMES[zone]
		petals.emitting = (zone == 0)
	boost_t = maxf(0.0, boost_t - delta)
	var base: float = (24.0 + minf(dist * 0.004, 16.0)) * PM[preset]
	var slope := (hgt(pz - 1.0) - hgt(pz + 1.0)) / 2.0   # >0 means going down
	speed += slope * GRAVITY * 0.9 * delta
	speed += (base - speed) * 0.35 * delta
	if boost_t > 0.0:
		speed += 40.0 * PM[preset] * delta
	speed = clampf(speed, 12.0, MAXS[preset])
	player.position.z -= speed * delta
	dist += speed * delta
	var lim := 5.8 if is_tunnel(idx) else (7.5 if zone == 0 else 9.0)
	u_target = clampf(u_target, -lim, lim)
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		u_target -= 14.0 * delta
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		u_target += 14.0 * delta
	u_target = clampf(u_target, -lim, lim)
	u = lerpf(u, u_target, minf(1.0, delta * 9.0))
	var was_air := py > 0.05
	vy -= GRAVITY * delta
	py += vy * delta
	if py <= 0.0:
		if was_air and vy < -9.0:
			shake = maxf(shake, 0.35)
			play_sfx("land", -4.0)
		py = 0.0
		vy = 0.0
	extend_track()
	cull()
	carve_wheat()
	check_water(idx, pz)
	check_hits()
	update_player_xform(delta)
	fx.emitting = py < 0.1
	var wheat_zone := zone == 1
	var fm := fx.material_override as StandardMaterial3D
	fm.albedo_color = Color(0.55, 0.38, 0.2) if wheat_zone else Color(0.75, 0.92, 1.0)
	hud_dist.text = "%d m" % int(dist)
	hud_coin.text = "Coins %d" % coins
	hud_speed.text = "%d km/h" % int(speed * 3.6)
	speed_bar.max_value = MAXS[preset]
	speed_bar.value = speed
	boost_fx.emitting = boost_t > 0.0
	var wet := zone == 0 or is_tunnel(idx)
	if wet and was_air and py <= 0.0:
		burst(Color(0.75, 0.95, 1.0))
	if not was_air and py > 0.05 and wet:
		burst(Color(0.75, 0.95, 1.0))


func burst(c: Color) -> void:
	var m := splash_fx.material_override as StandardMaterial3D
	m.albedo_color = c
	m.emission = c
	splash_fx.restart()
	splash_fx.emitting = true


func update_player_xform(delta: float) -> void:
	var pz := player.position.z
	var pos := wpos(u, pz, py)
	player.position = pos
	var lean := clampf((u_target - u) * 0.12, -0.5, 0.5)
	var yaw := atan(dcurve(pz)) - lean * 0.6
	player.rotation = Vector3(0, yaw, 0)
	var tilt := 0.0
	if is_tunnel(idx_of(pz)):
		var c := clampf(u, -TR * 0.82, TR * 0.82)
		tilt = asin(clampf(c / TR, -0.95, 0.95)) * 0.8
	rig.rotation = Vector3(clampf(-vy * 0.02, -0.4, 0.4), 0, -lean + tilt)
	rig.position.y = sin(run_time * 9.0) * 0.04 if py < 0.05 else 0.0


func animate(delta: float) -> void:
	for s in spinners:
		if is_instance_valid(s["n"]):
			s["n"].rotate_object_local(s["axis"], delta * s["w"])
	for m in movers:
		if is_instance_valid(m):
			m.position.z -= 30.0 * delta
			if m.position.z < -90.0:
				m.position.z += 180.0
	var keep: Array = []
	for d in debris:
		var n: Node3D = d["n"]
		if not is_instance_valid(n):
			continue
		d["life"] -= delta
		if d["life"] <= 0.0:
			n.queue_free()
			continue
		d["v"].y -= 20.0 * delta
		n.position += d["v"] * delta
		n.rotate_x(d["w"].x * delta)
		n.rotate_z(d["w"].z * delta)
		keep.append(d)
	debris = keep
	for sw in swayers:
		if is_instance_valid(sw["n"]):
			sw["n"].rotation.z = sin(run_time * 1.1 + sw["ph"]) * 0.04
			sw["n"].rotation.x = sin(run_time * 0.9 + sw["ph"] * 1.7) * 0.03
	for dr in drifters:
		if is_instance_valid(dr["n"]):
			dr["n"].position.x = dr["x"] + sin(run_time * 0.15 + dr["ph"]) * 10.0
	banner_t = maxf(0.0, banner_t - delta)
	hud_banner.modulate.a = clampf(banner_t, 0.0, 1.0)
	shake = maxf(0.0, shake - delta * 1.8)
	if state == 0:
		player.position.z -= 6.0 * delta
		update_player_xform(delta)
		extend_track()
		cull()


func update_camera(delta: float) -> void:
	var pz := player.position.z
	var k := minf(1.0, delta * 7.0)
	var bz := pz + 9.5
	var want := Vector3(curve(bz) + u * 0.75, hgt(bz) + 4.6 + py * 0.5, bz)
	cam.position = cam.position.lerp(want, k)
	if shake > 0.0:
		cam.position += Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), 0) * shake * 0.35 * SHK[preset]
	var az := pz - 14.0
	cam.look_at(Vector3(curve(az) + u * 0.6, hgt(az) + 1.4 + py * 0.3, az))
	var turn := dcurve(az) - dcurve(pz)
	var roll_t := clampf(-turn * 1.6 - (u_target - u) * 0.02, -0.18, 0.18)
	cam_roll = lerpf(cam_roll, roll_t, minf(1.0, delta * 3.0))
	cam.rotate_object_local(Vector3(0, 0, 1), cam_roll)
	var tf := 75.0
	if boost_t > 0.0:
		tf = FOVB[preset]
	elif py > 0.5:
		tf = 84.0
	cam.fov = lerpf(cam.fov, tf, minf(1.0, delta * 4.0))


# ---------------------------------------------------------------- track building
func extend_track() -> void:
	var pz := player.position.z
	while float(next_idx) * CHUNK_LEN < -pz + 260.0:
		spawn_chunk(next_idx)
		next_idx += 1


func cull() -> void:
	var pz := player.position.z
	var cur := idx_of(pz)
	for k in chunks.keys():
		if k < cur - 2:
			if is_instance_valid(chunks[k]):
				chunks[k].queue_free()
			chunks.erase(k)
			wheat.erase(k)
	var ok: Array = []
	for o in obstacles:
		if is_instance_valid(o["n"]) and float(o["z"]) < pz + 40.0:
			ok.append(o)
	obstacles = ok


func spawn_chunk(idx: int) -> void:
	var z0 := -float(idx) * CHUNK_LEN
	var z1 := z0 - CHUNK_LEN
	var ch := Node3D.new()
	add_child(ch)
	chunks[idx] = ch
	var zn := zone_of(idx)
	var tun := is_tunnel(idx)
	ch.add_child(build_ground(z0, z1, zn, tun))
	if tun:
		ch.add_child(build_tunnel(z0, z1))
		if idx > 0:
			for i in range(8):
				add_obstacle(ch, 3, 0.0, z0 - 5.0 - float(i) * 4.0)
		return
	decorate(ch, idx, zn, z0, z1)
	if idx < 1:
		return
	for r in range(4):
		var z := z0 - 7.0 - float(r) * 9.0
		var roll := rng.randf()
		var uu := rng.randf_range(-5.0, 5.0)
		if roll < 0.14:
			add_obstacle(ch, 1, uu, z)
		elif roll < 0.34:
			add_obstacle(ch, 2, uu, z)
		elif roll < 0.54:
			for i in range(5):
				add_obstacle(ch, 3, uu, z - float(i) * 1.8)
		else:
			add_obstacle(ch, 0, uu, z)


func build_ground(z0: float, z1: float, zn: int, tun: bool) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var xs: Array
	var cols: Array
	var hs: Array
	if tun:
		xs = [-9.0, -6.0, -4.0, -2.0, 0.0, 2.0, 4.0, 6.0, 9.0]
		hs = []
		for x in xs:
			hs.append(prof(float(x), z0) + 0.0)
	elif zn == 0:
		xs = [-45.0, -12.0, -8.0, -6.5, 6.5, 8.0, 12.0, 45.0]
		hs = [0.3, 0.3, 0.3, -0.2, -0.2, 0.3, 0.3, 0.3]
		cols = [Color(0.45, 0.78, 0.4), Color(0.5, 0.82, 0.45), Color(0.75, 0.72, 0.65), Color(0.15, 0.55, 0.95), Color(0.15, 0.55, 0.95), Color(0.75, 0.72, 0.65), Color(0.5, 0.82, 0.45), Color(0.45, 0.78, 0.4)]
	else:
		xs = [-45.0, -10.0, -2.8, 2.8, 10.0, 45.0]
		hs = [0.0, 0.0, -0.05, -0.05, 0.0, 0.0]
		cols = [Color(0.85, 0.6, 0.25), Color(0.8, 0.55, 0.2), Color(0.5, 0.33, 0.18), Color(0.5, 0.33, 0.18), Color(0.8, 0.55, 0.2), Color(0.85, 0.6, 0.25)]
	var rows := 20
	for r in range(rows):
		var za := lerpf(z0, z1, float(r) / float(rows))
		var zb := lerpf(z0, z1, float(r + 1) / float(rows))
		for i in range(xs.size() - 1):
			var xa: float = xs[i]
			var xb: float = xs[i + 1]
			var verts: Array = []
			for q in [[xa, za, i], [xb, za, i + 1], [xb, zb, i + 1], [xa, zb, i]]:
				var xx: float = q[0]
				var zz: float = q[1]
				var ci: int = q[2]
				var hh: float = hs[ci] if not tun else prof(xx, zz)
				var col: Color
				if tun:
					col = Color(0.2, 0.6, 1.0) if (int(floor(zz / 2.0)) + int(floor(xx / 2.0))) % 2 == 0 else Color(0.35, 0.75, 1.0)
				else:
					col = cols[ci]
				verts.append([Vector3(curve(zz) + xx, hgt(zz) + hh, zz), col])
			for t in [0, 1, 2, 0, 2, 3]:
				st.set_color(verts[t][1])
				st.add_vertex(verts[t][0])
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.9
	mi.material_override = m
	if zn == 0 and not tun:
		mi.add_child(build_water(z0, z1))
	return mi


func build_water(z0: float, z1: float) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := 10
	for r in range(rows):
		var za := lerpf(z0, z1, float(r) / float(rows))
		var zb := lerpf(z0, z1, float(r + 1) / float(rows))
		var q: Array = [[-6.6, za, 0.0], [6.6, za, 1.0], [6.6, zb, 1.0], [-6.6, zb, 0.0]]
		for t in [0, 1, 2, 0, 2, 3]:
			var v: Array = q[t]
			st.set_uv(Vector2(float(v[2]), 0.0))
			st.add_vertex(Vector3(curve(float(v[1])) + float(v[0]), hgt(float(v[1])) - 0.12, float(v[1])))
	st.generate_normals()
	var wm := MeshInstance3D.new()
	wm.mesh = st.commit()
	wm.material_override = water_mat()
	return wm


func build_tunnel(z0: float, z1: float) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := 10
	var segs := 14
	for r in range(rows):
		var za := lerpf(z0, z1, float(r) / float(rows))
		var zb := lerpf(z0, z1, float(r + 1) / float(rows))
		for s in range(segs):
			var a0 := PI * (0.12 + 0.76 * float(s) / float(segs)) + PI
			var a1 := PI * (0.12 + 0.76 * float(s + 1) / float(segs)) + PI
			var col := Color(0.25, 0.65, 1.0) if (r + s) % 2 == 0 else Color(0.5, 0.82, 1.0)
			# upper arc from left wall over the top to the right wall (angle 0.. PI going over)
			var p: Array = []
			for q in [[a0, za], [a1, za], [a1, zb], [a0, zb]]:
				var ang: float = q[0]
				var zz: float = q[1]
				var ux := cos(ang - PI) * TR * 1.02
				var uy := TR - sin(ang - PI + PI) * 0.0
				uy = TR + sin(ang - PI) * TR * 1.02
				p.append(Vector3(curve(zz) + ux, hgt(zz) + uy, zz))
			for t in [0, 1, 2, 0, 2, 3]:
				st.set_color(col)
				st.add_vertex(p[t])
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.emission_enabled = true
	m.emission = Color(0.1, 0.3, 0.6)
	mi.material_override = m
	return mi


func decorate(ch: Node3D, idx: int, zn: int, z0: float, _z1: float) -> void:
	if zn == 0:
		for i in range(4):
			var z := z0 - 4.0 - float(i) * 10.0
			var side := 1.0 if i % 2 == 0 else -1.0
			make_sakura(ch, wpos(side * rng.randf_range(11.0, 17.0), z, 0.3))
			if i == 1:
				make_vending(ch, wpos(-side * 9.5, z - 3.0, 0.3))
			if i == 0 or i == 2:
				make_lantern(ch, wpos(side * 9.0, z - 2.0, 0.3))
		if idx % 3 == 0:
			make_bridge(ch, z0 - 20.0)
		if idx % 4 == 1:
			make_train(ch, z0 - 20.0)
			make_platform(ch, z0 - 20.0)
		if idx % 4 == 3:
			var st := add_box(ch, Vector3(10, 6, 14), wpos(-24.0, z0 - 20.0, 3.3), Color(0.95, 0.92, 0.85))
			add_box(ch, Vector3(11, 1, 15), wpos(-24.0, z0 - 20.0, 6.5), Color(0.75, 0.25, 0.2))
			st.rotation.y = 0.0
		for i in range(3):
			var cz := z0 - rng.randf_range(0.0, 40.0)
			var c := add_sphere(ch, 5.0, Vector3(curve(cz) + rng.randf_range(-60, 60), 45.0 + rng.randf_range(0, 25), cz), Color(1, 1, 1), Vector3(2.0, 0.7, 1.0))
			c.material_override = mat(Color(1, 1, 1), 0.4)
			drifters.append({"n": c, "x": c.position.x, "ph": rng.randf() * 6.0})
	else:
		build_wheat(ch, idx, z0)
		if idx % 5 == 2:
			var wz := z0 - 20.0
			var wp := wpos(0.0, wz, 0.02)
			var wcross := add_box(ch, Vector3(26, 0.08, 7.0), wp, Color(0.2, 0.6, 1.0), 0.3)
			wcross.material_override = water_mat()
			for i in range(10):
				add_box(ch, Vector3(rng.randf_range(0.8, 2.0), 0.1, 0.18), wpos(rng.randf_range(-10, 10), wz + rng.randf_range(-3, 3), 0.08), Color(1, 1, 1), 0.6)
			splashed[idx] = false
		for i in range(2):
			var z := z0 - 6.0 - float(i) * 20.0
			var side := 1.0 if (idx + i) % 2 == 0 else -1.0
			if rng.randf() < 0.6:
				make_barn(ch, wpos(side * rng.randf_range(16.0, 22.0), z, 0.0))
			else:
				make_windmill(ch, wpos(side * rng.randf_range(17.0, 24.0), z, 0.0))
		for i in range(3):
			var cz := z0 - rng.randf_range(0.0, 40.0)
			var c := add_sphere(ch, 5.0, Vector3(curve(cz) + rng.randf_range(-60, 60), 45.0 + rng.randf_range(0, 25), cz), Color(1.0, 0.9, 0.8), Vector3(2.0, 0.7, 1.0))
			c.material_override = mat(Color(1.0, 0.9, 0.8), 0.4)
			drifters.append({"n": c, "x": c.position.x, "ph": rng.randf() * 6.0})


func make_sakura(ch: Node3D, p: Vector3) -> void:
	add_cyl(ch, 0.35, 0.25, 3.2, p + Vector3(0, 1.6, 0), Color(0.4, 0.27, 0.2))
	var can := Node3D.new()
	can.position = p + Vector3(0, 3.2, 0)
	ch.add_child(can)
	add_sphere(can, 2.3, Vector3(0, 1.0, 0), Color(1.0, 0.7, 0.82), Vector3(1.2, 0.9, 1.2))
	add_sphere(can, 1.6, Vector3(1.4, 0.3, 0.6), Color(1.0, 0.62, 0.78))
	add_sphere(can, 1.5, Vector3(-1.3, 0.5, -0.5), Color(1.0, 0.78, 0.88))
	add_sphere(can, 1.2, Vector3(0.2, 1.9, 0.8), Color(1.0, 0.82, 0.9))
	swayers.append({"n": can, "ph": rng.randf() * 6.0})


func make_lantern(ch: Node3D, p: Vector3) -> void:
	add_box(ch, Vector3(0.14, 2.6, 0.14), p + Vector3(0, 1.3, 0), Color(0.25, 0.18, 0.15))
	add_sphere(ch, 0.38, p + Vector3(0, 2.8, 0), Color(1.0, 0.55, 0.2), Vector3(0.8, 1.1, 0.8)).material_override = mat(Color(1.0, 0.55, 0.2), 1.6)


func make_platform(ch: Node3D, z: float) -> void:
	var base := wpos(17.2, z, 0.0)
	add_box(ch, Vector3(4.0, 0.7, 34.0), base + Vector3(0, 0.35, 0), Color(0.82, 0.8, 0.75))
	add_box(ch, Vector3(0.3, 0.1, 34.0), base + Vector3(1.6, 0.72, 0), Color(0.95, 0.8, 0.1))
	add_box(ch, Vector3(5.0, 0.3, 30.0), base + Vector3(0, 5.0, 0), Color(0.7, 0.22, 0.2))
	for i in range(4):
		var pz := -13.0 + float(i) * 8.7
		add_box(ch, Vector3(0.3, 4.4, 0.3), base + Vector3(-1.8, 2.9, pz), Color(0.9, 0.9, 0.88))
		add_sphere(ch, 0.3, base + Vector3(0, 4.4, pz), Color(1.0, 0.5, 0.2)).material_override = mat(Color(1.0, 0.5, 0.2), 1.8)


func make_vending(ch: Node3D, p: Vector3) -> void:
	var cols := [Color(0.9, 0.2, 0.2), Color(0.2, 0.5, 0.9), Color(0.95, 0.8, 0.2)]
	var c: Color = cols[rng.randi_range(0, 2)]
	add_box(ch, Vector3(1.2, 2.2, 1.0), p + Vector3(0, 1.1, 0), c, 0.2)
	add_box(ch, Vector3(0.9, 1.0, 0.1), p + Vector3(0, 1.4, -0.52), Color(1, 1, 0.9), 0.8)


func make_bridge(ch: Node3D, z: float) -> void:
	var c := curve(z)
	var y := hgt(z) + 8.0
	add_box(ch, Vector3(22, 0.6, 5.0), Vector3(c, y, z), Color(0.55, 0.35, 0.2))
	add_box(ch, Vector3(22, 0.2, 0.3), Vector3(c, y + 1.0, z - 2.3), Color(0.7, 0.2, 0.15))
	add_box(ch, Vector3(22, 0.2, 0.3), Vector3(c, y + 1.0, z + 2.3), Color(0.7, 0.2, 0.15))
	for sx in [-10.0, 10.0]:
		add_box(ch, Vector3(1.0, 8.0, 1.0), Vector3(c + sx, y - 4.0, z - 2.0), Color(0.6, 0.2, 0.15))
		add_box(ch, Vector3(1.0, 8.0, 1.0), Vector3(c + sx, y - 4.0, z + 2.0), Color(0.6, 0.2, 0.15))


func make_train(ch: Node3D, z: float) -> void:
	var holder := Node3D.new()
	ch.add_child(holder)
	var base := wpos(21.0, z, 0.0)
	holder.position = Vector3(base.x, base.y, 0.0)
	add_box(ch, Vector3(3.5, 0.2, 40.0), Vector3(base.x, base.y + 0.1, z), Color(0.35, 0.35, 0.38))
	for i in range(4):
		var car := Node3D.new()
		holder.add_child(car)
		car.position = Vector3(0, 0, z - float(i) * 9.0)
		add_box(car, Vector3(3.0, 3.2, 8.5), Vector3(0, 2.2, 0), Color(0.95, 0.93, 0.8))
		add_box(car, Vector3(3.05, 1.0, 8.55), Vector3(0, 1.3, 0), Color(0.2, 0.65, 0.35))
		add_box(car, Vector3(3.1, 0.8, 7.0), Vector3(0, 2.9, 0), Color(0.3, 0.5, 0.7), 0.3)
	movers.append(holder)


func make_barn(ch: Node3D, p: Vector3) -> void:
	add_box(ch, Vector3(9, 6, 11), p + Vector3(0, 3, 0), Color(0.75, 0.15, 0.12))
	var roof := add_box(ch, Vector3(10.4, 0.5, 6.6), p + Vector3(-2.6, 7.2, 0), Color(0.35, 0.2, 0.15))
	roof.rotation.z = 0.7
	var roof2 := add_box(ch, Vector3(10.4, 0.5, 6.6), p + Vector3(2.6, 7.2, 0), Color(0.35, 0.2, 0.15))
	roof2.rotation.z = -0.7
	add_box(ch, Vector3(3.2, 4.0, 0.2), p + Vector3(0, 2.0, 5.55), Color(0.95, 0.9, 0.8))


func make_windmill(ch: Node3D, p: Vector3) -> void:
	add_cyl(ch, 1.8, 1.0, 10.0, p + Vector3(0, 5, 0), Color(0.95, 0.93, 0.88))
	add_cyl(ch, 1.3, 0.2, 2.0, p + Vector3(0, 11, 0), Color(0.6, 0.2, 0.15))
	var hub := Node3D.new()
	ch.add_child(hub)
	hub.position = p + Vector3(0, 10, 1.4)
	for i in range(4):
		var blade := add_box(hub, Vector3(0.7, 6.0, 0.1), Vector3(0, 3.0, 0), Color(0.95, 0.95, 0.9))
		blade.rotation.z = float(i) * PI / 2.0
		blade.position = Vector3(-sin(blade.rotation.z) * 3.0 * -1.0, cos(blade.rotation.z) * 3.0, 0)
	spinners.append({"n": hub, "axis": Vector3(0, 0, 1), "w": 1.2})


func build_wheat(ch: Node3D, idx: int, z0: float) -> void:
	var count: int = WHEAT_N[gfx]
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var bm := BoxMesh.new()
	bm.size = Vector3(0.18, 1.5, 0.18)
	mm.mesh = bm
	mm.instance_count = count
	var pos: Array = []
	for i in range(count):
		var z := z0 - rng.randf() * CHUNK_LEN
		var uu := rng.randf_range(-11.0, 11.0)
		var wp := wpos(uu, z, 0.7)
		pos.append(Vector3(uu, z, 0.0))
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, wp))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var wmat := ShaderMaterial.new()
	wmat.shader = wheat_shader
	mi.material_override = wmat
	ch.add_child(mi)
	wheat[idx] = {"mm": mm, "pos": pos}


func check_water(idx: int, pz: float) -> void:
	if splashed.has(idx) and not splashed[idx]:
		var wz := -float(idx) * CHUNK_LEN - 20.0
		if absf(pz - wz) < 3.0 and py < 0.5:
			splashed[idx] = true
			play_sfx("splash")
			shake = maxf(shake, 0.2)


func carve_wheat() -> void:
	if zone != 1:
		return
	var pz := player.position.z
	var idx := idx_of(pz)
	if not wheat.has(idx):
		return
	var w: Dictionary = wheat[idx]
	var mm: MultiMesh = w["mm"]
	var arr: Array = w["pos"]
	for i in range(arr.size()):
		var p: Vector3 = arr[i]
		if p.z > pz - 2.0 and p.z < pz + 2.0 and absf(p.x - u) < 1.5 and p.z != 99999.0:
			var wp := wpos(p.x, p.z, 0.08)
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(1.0, 0.1, 1.0)), wp))
			arr[i] = Vector3(p.x, 99999.0, 0.0)
	if rng.randf() < 0.5:
		pass


# ---------------------------------------------------------------- obstacles
func add_obstacle(ch: Node3D, kind: int, uu: float, z: float) -> void:
	var p := wpos(uu, z, 0.0)
	var n := Node3D.new()
	n.position = p
	n.rotation.y = atan(dcurve(z))
	ch.add_child(n)
	var o := {"n": n, "k": kind, "z": z, "u": uu, "w": 1.0, "d": 0.8, "used": false, "c": Color(0.6, 0.4, 0.2)}
	if kind == 0:
		var variety := rng.randi_range(0, 2)
		if zone_of(idx_of(z)) == 1 and rng.randf() < 0.55:
			variety = rng.randi_range(3, 4)
		if variety == 0:
			add_box(n, Vector3(1.6, 1.6, 1.6), Vector3(0, 0.8, 0), Color(0.62, 0.42, 0.22))
			add_box(n, Vector3(1.7, 0.2, 1.7), Vector3(0, 0.8, 0), Color(0.45, 0.3, 0.15))
			o["w"] = 0.9
			o["c"] = Color(0.62, 0.42, 0.22)
		elif variety == 1:
			for fx_ in [-2.6, 0.0, 2.6]:
				add_box(n, Vector3(0.25, 1.5, 0.25), Vector3(fx_, 0.75, 0), Color(0.5, 0.33, 0.18))
			add_box(n, Vector3(6.0, 0.25, 0.2), Vector3(0, 1.1, 0), Color(0.7, 0.5, 0.3))
			add_box(n, Vector3(6.0, 0.25, 0.2), Vector3(0, 0.55, 0), Color(0.7, 0.5, 0.3))
			o["w"] = 3.0
			o["d"] = 0.3
			o["c"] = Color(0.7, 0.5, 0.3)
		elif variety == 3:
			add_sphere(n, 0.7, Vector3(0, 0.6, 0), Color(1.0, 0.5, 0.1), Vector3(1.2, 0.9, 1.2))
			add_box(n, Vector3(0.12, 0.3, 0.12), Vector3(0, 1.3, 0), Color(0.2, 0.5, 0.15))
			o["w"] = 0.9
			o["c"] = Color(1.0, 0.5, 0.1)
		elif variety == 4:
			for i in range(3):
				var sx := float(i - 1) * 1.1
				add_sphere(n, 0.55, Vector3(sx, 0.65, float(i % 2) * 0.5), Color(0.97, 0.97, 0.95), Vector3(1.0, 0.85, 1.2))
				add_sphere(n, 0.2, Vector3(sx, 0.8, -0.6 + float(i % 2) * 0.5), Color(0.15, 0.12, 0.12))
			o["w"] = 1.8
			o["c"] = Color(0.97, 0.97, 0.95)
		else:
			var hb := add_cyl(n, 0.9, 0.9, 1.8, Vector3(0, 0.9, 0), Color(0.95, 0.8, 0.3))
			hb.rotation.z = PI / 2.0
			o["w"] = 1.1
			o["c"] = Color(0.95, 0.8, 0.3)
	elif kind == 1:
		if zone_of(idx_of(z)) == 0:
			add_box(n, Vector3(3.2, 3.0, 1.6), Vector3(0, 1.5, 0), Color(0.5, 0.5, 0.55))
			add_box(n, Vector3(3.3, 0.5, 1.7), Vector3(0, 2.4, 0), Color(0.95, 0.8, 0.1))
		else:
			add_box(n, Vector3(1.8, 1.2, 3.0), Vector3(0, 1.3, 0.3), Color(0.2, 0.6, 0.25))
			add_box(n, Vector3(1.6, 1.4, 1.2), Vector3(0, 2.4, 0.9), Color(0.85, 0.85, 0.8))
			for wx in [-1.0, 1.0]:
				var w1 := add_cyl(n, 0.9, 0.9, 0.5, Vector3(wx, 0.9, 1.0), Color(0.1, 0.1, 0.1))
				w1.rotation.z = PI / 2.0
				var w2 := add_cyl(n, 0.55, 0.55, 0.4, Vector3(wx, 0.55, -0.9), Color(0.1, 0.1, 0.1))
				w2.rotation.z = PI / 2.0
		o["w"] = 1.6
		o["d"] = 1.6
	elif kind == 2:
		var ramp := add_box(n, Vector3(3.4, 0.3, 5.0), Vector3(0, 0.5, 0), Color(1.0, 0.8, 0.1), 0.5)
		ramp.rotation.x = deg_to_rad(14.0)
		for i in range(3):
			var cz := 1.2 - float(i) * 1.5
			var a := add_box(n, Vector3(1.3, 0.06, 0.3), Vector3(-0.55, 0.5 + (1.2 - cz) * 0.1 + 0.18, cz), Color(0.2, 0.15, 0.05))
			a.rotation.y = 0.6
			var b := add_box(n, Vector3(1.3, 0.06, 0.3), Vector3(0.55, 0.5 + (1.2 - cz) * 0.1 + 0.18, cz), Color(0.2, 0.15, 0.05))
			b.rotation.y = -0.6
		o["w"] = 1.7
		o["d"] = 2.0
	else:
		var coin := add_cyl(n, 0.45, 0.45, 0.1, Vector3(0, 1.2 + py * 0.0, 0), Color(1.0, 0.85, 0.1))
		coin.material_override = mat(Color(1.0, 0.85, 0.1), 0.8)
		coin.rotation.x = PI / 2.0
		o["w"] = 0.8
		o["d"] = 0.6
		spinners.append({"n": coin, "axis": Vector3(0, 0, 1), "w": 4.0})
	obstacles.append(o)


func smash(o: Dictionary) -> void:
	var n: Node3D = o["n"]
	var base := n.global_position
	for i in range(9):
		var piece := add_box(self, Vector3(0.3, 0.3, 0.3) * rng.randf_range(0.6, 1.4), base + Vector3(rng.randf_range(-0.7, 0.7), 0.8, 0), o["c"])
		var v := Vector3(rng.randf_range(-5, 5), rng.randf_range(4, 9), -speed * 0.5 + rng.randf_range(-3, 3))
		debris.append({"n": piece, "v": v, "w": Vector3(rng.randf_range(-8, 8), 0, rng.randf_range(-8, 8)), "life": 1.6})
	n.visible = false


func check_hits() -> void:
	var pz := player.position.z
	for o in obstacles:
		if o["used"] or not is_instance_valid(o["n"]):
			continue
		if absf(float(o["z"]) - pz) > float(o["d"]) + 0.8:
			continue
		if absf(u - float(o["u"])) > float(o["w"]) + 0.7:
			continue
		var k: int = int(o["k"])
		if k == 0:
			if py > 1.3:
				continue
			o["used"] = true
			smash(o)
			smashed += 1
			speed *= 0.96
			shake = maxf(shake, 0.5)
			play_sfx("smash")
			burst(Color(0.8, 0.6, 0.35))
			Input.vibrate_handheld(30)
		elif k == 1:
			if py > 3.2:
				continue
			if god:
				continue
			game_over("CRASH!")
			return
		elif k == 2:
			o["used"] = true
			vy = LAUNCH[preset]
			boost_t = 1.6
			speed = minf(speed * 1.2, MAXS[preset] - 3.0)
			burst(Color(1.0, 0.9, 0.4))
			shake = maxf(shake, 0.3)
			play_sfx("boost")
			if sfx.has("woohoo"):
				play_sfx("woohoo", 2.0)
		else:
			o["used"] = true
			o["n"].visible = false
			coins += 1
			play_sfx("coin", -6.0)

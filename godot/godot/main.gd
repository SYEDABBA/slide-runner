extends Node3D
# Slide Runner v2: stylised 3D slide and ramp runner. Mole in a blue swim ring.
# Zone 1: Cherry Blossom Canal and Railway Town. Zone 2: Autumn Harvest Farm.

const CHUNK_LEN := 40.0
const ZONE_CHUNKS := 14
const GRAVITY := 30.0
const NAMES := ["SAKURA CANAL & RAILWAY", "GOLDEN HARVEST VALLEY", "SUNSET CANYON & WATERFALL LAGOON", "MYSTIC TEMPLE RIVER & LANTERN FALLS", "NEON CYBER CANAL", "GLACIER & LAVA RIFT", "SKY TEMPLE CLOUDS", "IMPOSSIBLE: METEOR STORM"]
const MAP_SHORT := ["Sakura Canal", "Golden Harvest", "Sunset Canyon", "Mystic Temple", "Neon Cyber", "Glacier & Lava", "Sky Temple", "IMPOSSIBLE"]
const STEER := [14.0, 18.0, 22.0]
const RESP := [8.0, 10.0, 13.0]
const DRAGK := [0.032, 0.035, 0.04]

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
var cur_map := 0
var map_arg := -1
var mode_arg := -1
var wallet := 0
var total_dist := 0.0
var best_combo := 0
var unlocked: Array = [0]
var equipped := 0
var best_map: Array = [0, 0, 0, 0, 0, 0, 0, 0]
var tilt_on := false
var pads_on := false
var streak := 0
var last_day := 0
var shields := 0
var claimed: Array = []
var country := "IN"
var combo := 0
var combo_t := 0.0
var dash_e := 0.5
var jump_buf := 0.0
var coyote := 0.0
var slide_t := 0.0
var slam := false
var pad_dir := 0
var gesture_cd := 0.0
var streak_msg := ""
var modals: Array = []
var cur_modal: Control = null
var menu_box: Control
var pause_row: HBoxContainer
var play_btn: Button
var maps_panel: Panel
var skins_panel: Panel
var streak_panel: Panel
var board_panel: Panel
var maps_box: VBoxContainer
var skins_box: VBoxContainer
var streak_box: VBoxContainer
var board_box: VBoxContainer
var hud_combo: Label
var energy_bar: ProgressBar
var boost_btn: Button
var pad_l: Button
var pad_r: Button
var ui_open := ""
var lb_map := 0
var lb_tab := 0
var lb_region := 0
var ring_mat: StandardMaterial3D
var stripe_mat: StandardMaterial3D
var body_a: MeshInstance3D
var head_a: MeshInstance3D
var muzzle_a: MeshInstance3D
var nose_a: MeshInstance3D
var paws: Array = []
var ear_nodes: Array = []
var trail_col := Color(0.75, 0.92, 1.0)
var gfx_btn: Button
const MODES := [["Solo Run", "Endless distance on your selected map. The classic."], ["Race (bots)", "Race 3 AI racers to the 1200 m finish. Slipstream behind rivals, overtake for a boost, podium rewards."], ["Knock-Out Arena", "Round floating platform with a shrinking safe zone. Dash and bump rivals off. Last one standing wins."], ["Meteor Survival", "Endless meteor waves and speed surges. Telegraph rings show where they land. Survive for distance."], ["Coin & Combo Frenzy", "60 seconds. Dense coin lines and ramps, double coin payout, chain combos."]]
const RACE_LEN := 1200.0
const ARENA := Vector3(-300, 60, 300)
var cur_mode := 0
var mode_run := 0
var mode_t := 0.0
var mode_score := -1
var freeze_t := 0.0
var mode_room := ""
var last_wave := 0
var best_mode: Array = [0, 0, 0, 0, 0]
var bots: Array = []
var race_z0 := 0.0
var hud_mode: Label
var mode_box: VBoxContainer
var arena: Node3D = null
var arena_safe: MeshInstance3D
var a_ent: Array = []
var arena_t := 0.0
var arena_r := 13.0
var arena_in := Vector2.ZERO
var arena_end := -1.0
var arena_place := 0
var hit_cd := 0.0
var strikes: Array = []
var strike_t := 2.0
var lobby: Node3D = null
var dia := 0
var pass_xp := 0
var pass_prem := false
var pass_cf: Array = []
var pass_cp: Array = []
var ms: Dictionary = {"day": 0, "week": 0, "prog": {}, "done": []}
var lost_streak := 0
var lost_claimed: Array = []
var api = null
var lb_mode := 0
var runs_total := 0
var wins_total := 0
var pass_box: VBoxContainer
var store_box: VBoxContainer
var store_msg := ""
var pass_scroll_tier := 0
var lobby_ang := 2.6
var lobby_light: OmniLight3D
var lobby_glow: Array = []
var lobby_items: Array = []
var nav_col: VBoxContainer
var lobby_btn: Button
var lobby_title: Label
var mode_panel: Panel
var pass_panel: Panel
var store_panel: Panel
const LOBBY := Vector3(300, 80, 300)
var LOOKS := [
	[Color(0.12, 0.02, 0.3), Color(1.0, 0.25, 0.7), Color(0.2, 0.05, 0.35), Color(0.5, 0.1, 0.6), 0.01, Color(0.7, 0.5, 1.0), 0.8, Color(1.0, 0.5, 0.9), 0.8, Color(0.2, 1.0, 1.0)],
	[Color(0.45, 0.7, 0.95), Color(0.9, 0.97, 1.0), Color(0.7, 0.85, 1.0), Color(0.85, 0.95, 1.0), 0.009, Color(0.85, 0.92, 1.0), 0.9, Color(1.0, 0.95, 0.9), 1.0, Color(1.0, 1.0, 1.0)],
	[Color(0.2, 0.45, 0.9), Color(0.75, 0.88, 1.0), Color(0.6, 0.75, 0.95), Color(0.7, 0.84, 1.0), 0.004, Color(0.8, 0.88, 1.0), 0.5, Color(1.0, 0.92, 0.75), 0.7, Color(1.0, 1.0, 0.8)],
	[Color(0.05, 0.02, 0.04), Color(0.9, 0.2, 0.05), Color(0.2, 0.05, 0.03), Color(0.45, 0.12, 0.06), 0.014, Color(1.0, 0.5, 0.4), 0.7, Color(1.0, 0.45, 0.25), 1.1, Color(1.0, 0.45, 0.1)],
]
var PLAYER_NAMES := ["Kenji", "Aiko", "Rahul", "Priya", "Lucas", "Sofia", "Mia", "Jonas", "Arjun", "Hana", "Noah", "Camila", "Yuki", "Ravi", "Emma", "Leo", "Sana", "Tomas", "Ananya", "Mateo", "Zoe", "Dev", "Ines", "Kai"]
var PLAYER_CC := ["JP", "JP", "IN", "IN", "BR", "BR", "US", "DE", "IN", "JP", "US", "BR", "JP", "IN", "US", "DE", "IN", "DE", "IN", "BR", "US", "IN", "FR", "DE"]
var REGIONS := ["ALL", "IN", "JP", "US", "BR", "DE", "FR"]
var SKINS := [
	{"n": "Classic Mole", "body": Color(0.22, 0.15, 0.12), "belly": Color(0.95, 0.7, 0.6), "nose": Color(1.0, 0.55, 0.65), "ear": Color(0.22, 0.15, 0.12), "ring": Color(0.1, 0.5, 1.0), "stripe": Color(1, 1, 1), "trail": Color(0.75, 0.92, 1.0), "ears": 0, "cost": 0, "how": "Free"},
	{"n": "Sunny Fox", "body": Color(0.95, 0.5, 0.15), "belly": Color(1.0, 0.95, 0.85), "nose": Color(0.1, 0.08, 0.08), "ear": Color(0.95, 0.5, 0.15), "ring": Color(1.0, 0.8, 0.1), "stripe": Color(1.0, 0.4, 0.1), "trail": Color(1.0, 0.7, 0.2), "ears": 1, "cost": 150, "how": "150 coins"},
	{"n": "Panda Pal", "body": Color(0.95, 0.95, 0.95), "belly": Color(1, 1, 1), "nose": Color(0.1, 0.1, 0.1), "ear": Color(0.08, 0.08, 0.08), "ring": Color(0.2, 0.85, 0.55), "stripe": Color(1, 1, 1), "trail": Color(0.5, 1.0, 0.6), "ears": 2, "cost": 300, "how": "300 coins"},
	{"n": "Berry Bunny", "body": Color(1.0, 0.78, 0.85), "belly": Color(1.0, 0.95, 0.97), "nose": Color(1.0, 0.4, 0.55), "ear": Color(1.0, 0.78, 0.85), "ring": Color(0.7, 0.35, 0.95), "stripe": Color(1.0, 0.8, 0.95), "trail": Color(1.0, 0.55, 0.8), "ears": 3, "cost": 600, "how": "600 coins or combo x10"},
	{"n": "Galaxy Cat", "body": Color(0.2, 0.15, 0.4), "belly": Color(0.5, 0.4, 0.8), "nose": Color(0.4, 1.0, 0.9), "ear": Color(0.2, 0.15, 0.4), "ring": Color(0.1, 0.9, 1.0), "stripe": Color(0.8, 0.4, 1.0), "trail": Color(0.6, 0.4, 1.0), "ears": 4, "cost": 900, "how": "900 coins or 5000 m total"},
	{"n": "Golden Legend", "body": Color(1.0, 0.8, 0.2), "belly": Color(1.0, 0.95, 0.7), "nose": Color(0.9, 0.3, 0.2), "ear": Color(1.0, 0.8, 0.2), "ring": Color(1.0, 0.75, 0.1), "stripe": Color(1.0, 1.0, 0.6), "trail": Color(1.0, 0.9, 0.3), "ears": 5, "cost": 1500, "how": "1500 coins or 7-day streak"},
	{"n": "Neon Samurai", "body": Color(0.1, 0.1, 0.18), "belly": Color(0.3, 0.9, 1.0), "nose": Color(1.0, 0.2, 0.6), "ear": Color(0.1, 0.1, 0.18), "ring": Color(1.0, 0.2, 0.6), "stripe": Color(0.2, 1.0, 1.0), "trail": Color(1.0, 0.3, 0.7), "ears": 0, "cost": -1, "dia": 0, "how": "Slide Pass premium, tier 6"},
	{"n": "Phoenix", "body": Color(0.95, 0.3, 0.1), "belly": Color(1.0, 0.8, 0.2), "nose": Color(0.2, 0.05, 0.0), "ear": Color(1.0, 0.45, 0.1), "ring": Color(1.0, 0.5, 0.0), "stripe": Color(1.0, 0.9, 0.3), "trail": Color(1.0, 0.55, 0.15), "ears": 0, "cost": -1, "dia": 0, "how": "Slide Pass premium, tier 15"},
	{"n": "Slide Legend", "body": Color(0.85, 0.9, 1.0), "belly": Color(1.0, 1.0, 1.0), "nose": Color(0.3, 0.5, 1.0), "ear": Color(0.6, 0.7, 1.0), "ring": Color(0.5, 0.8, 1.0), "stripe": Color(1.0, 1.0, 1.0), "trail": Color(0.7, 0.9, 1.0), "ears": 0, "cost": -1, "dia": 0, "how": "Slide Pass premium, tier 30"},
	{"n": "Diamond Dragon", "body": Color(0.1, 0.55, 0.45), "belly": Color(0.8, 1.0, 0.9), "nose": Color(1.0, 0.8, 0.1), "ear": Color(0.1, 0.7, 0.55), "ring": Color(0.2, 1.0, 0.8), "stripe": Color(0.7, 1.0, 0.95), "trail": Color(0.3, 1.0, 0.85), "ears": 0, "cost": -1, "dia": 300, "how": "300 diamonds"}
]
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


func zone_of(_idx: int) -> int:
	return cur_map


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
		if a.begins_with("--map="):
			map_arg = int(a.substr(6))
		if a.begins_with("--mode="):
			mode_arg = int(a.substr(7))
		if a.begins_with("--ui="):
			ui_open = a.substr(5)
		if a == "--god":
			god = true
		if a.begins_with("--startidx="):
			start_idx = int(a.substr(11))
		if a.begins_with("--shotat="):
			shot_at = float(a.substr(9))
	api = APIManager.new()
	api.load_queue()
	load_best()
	load_settings()
	api.guest_login()
	if map_arg >= 0:
		cur_map = clampi(map_arg, 0, 7)
	if mode_arg >= 0:
		cur_mode = clampi(mode_arg, 0, 4)
	build_world()
	build_player()
	build_ui()
	build_audio()
	apply_settings()
	get_viewport().size_changed.connect(on_resize)
	on_resize()
	build_lobby()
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
		tilt_on = bool(cf.get_value("g", "tilt", false))
		pads_on = bool(cf.get_value("g", "pads", false))
		cur_map = clampi(int(cf.get_value("p", "map", 0)), 0, 7)
		cur_mode = clampi(int(cf.get_value("p", "mode", 0)), 0, 4)
		best_mode = cf.get_value("p", "best_mode", [0, 0, 0, 0, 0])
		wallet = int(cf.get_value("p", "wallet", 0))
		total_dist = float(cf.get_value("p", "total_dist", 0.0))
		best_combo = int(cf.get_value("p", "best_combo", 0))
		unlocked = cf.get_value("p", "unlocked", [0])
		equipped = int(cf.get_value("p", "equipped", 0))
		best_map = cf.get_value("p", "best_map", [0, 0, 0, 0])
		streak = int(cf.get_value("p", "streak", 0))
		last_day = int(cf.get_value("p", "last_day", 0))
		shields = int(cf.get_value("p", "shields", 0))
		claimed = cf.get_value("p", "claimed", [])
		country = str(cf.get_value("p", "country", ""))
		dia = int(cf.get_value("e", "dia", 0))
		pass_xp = int(cf.get_value("e", "pass_xp", 0))
		pass_prem = bool(cf.get_value("e", "pass_prem", false))
		pass_cf = cf.get_value("e", "pass_cf", [])
		pass_cp = cf.get_value("e", "pass_cp", [])
		ms = cf.get_value("e", "ms", {"day": 0, "week": 0, "prog": {}, "done": []})
		lost_streak = int(cf.get_value("e", "lost_streak", 0))
		lost_claimed = cf.get_value("e", "lost_claimed", [])
		runs_total = int(cf.get_value("e", "runs_total", 0))
		wins_total = int(cf.get_value("e", "wins_total", 0))
	if country == "":
		var loc := OS.get_locale()
		country = loc.get_slice("_", 1).to_upper() if loc.contains("_") else "IN"
		if country.length() != 2:
			country = "IN"
	if not unlocked.has(0):
		unlocked.append(0)
	while best_map.size() < 8:
		best_map.append(0)
	while best_mode.size() < 5:
		best_mode.append(0)
	for b in best_map:
		best = maxi(best, int(b))


func save_settings() -> void:
	var cf := ConfigFile.new()
	cf.set_value("a", "music_on", music_on)
	cf.set_value("a", "music_vol", music_vol)
	cf.set_value("a", "sfx_vol", sfx_vol)
	cf.set_value("a", "sfx_mute", sfx_mute)
	cf.set_value("g", "preset", preset)
	cf.set_value("g", "gfx", gfx)
	cf.set_value("g", "tilt", tilt_on)
	cf.set_value("g", "pads", pads_on)
	cf.set_value("p", "map", cur_map)
	cf.set_value("p", "mode", cur_mode)
	cf.set_value("p", "best_mode", best_mode)
	cf.set_value("p", "wallet", wallet)
	cf.set_value("p", "total_dist", total_dist)
	cf.set_value("p", "best_combo", best_combo)
	cf.set_value("p", "unlocked", unlocked)
	cf.set_value("p", "equipped", equipped)
	cf.set_value("p", "best_map", best_map)
	cf.set_value("p", "streak", streak)
	cf.set_value("p", "last_day", last_day)
	cf.set_value("p", "shields", shields)
	cf.set_value("p", "claimed", claimed)
	cf.set_value("p", "country", country)
	cf.set_value("e", "dia", dia)
	cf.set_value("e", "pass_xp", pass_xp)
	cf.set_value("e", "pass_prem", pass_prem)
	cf.set_value("e", "pass_cf", pass_cf)
	cf.set_value("e", "pass_cp", pass_cp)
	cf.set_value("e", "ms", ms)
	cf.set_value("e", "lost_streak", lost_streak)
	cf.set_value("e", "lost_claimed", lost_claimed)
	cf.set_value("e", "runs_total", runs_total)
	cf.set_value("e", "wins_total", wins_total)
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
	if gfx_btn:
		gfx_btn.text = "Graphics: " + GFX_NAMES[gfx]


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
	if cur_map == 2:
		m.set_shader_parameter("c1", Color(0.05, 0.68, 0.82))
		m.set_shader_parameter("c2", Color(0.35, 0.98, 0.78))
	elif cur_map == 3:
		m.set_shader_parameter("c1", Color(0.22, 0.18, 0.75))
		m.set_shader_parameter("c2", Color(0.2, 0.92, 0.85))
	elif cur_map == 4:
		m.set_shader_parameter("c1", Color(1.0, 0.1, 0.75))
		m.set_shader_parameter("c2", Color(0.1, 1.0, 1.0))
	elif cur_map == 5:
		m.set_shader_parameter("c1", Color(0.55, 0.85, 1.0))
		m.set_shader_parameter("c2", Color(0.95, 1.0, 1.0))
	elif cur_map == 6:
		m.set_shader_parameter("c1", Color(0.3, 0.6, 0.95))
		m.set_shader_parameter("c2", Color(0.8, 0.9, 1.0))
	elif cur_map == 7:
		m.set_shader_parameter("c1", Color(0.9, 0.15, 0.03))
		m.set_shader_parameter("c2", Color(1.0, 0.65, 0.1))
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
	set_zone_look(cur_map, 1.0)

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
	var pc := Color(1.0, 0.7, 0.8)
	if z == 0:
		sky_mat.sky_top_color = Color(0.25, 0.55, 0.95)
		sky_mat.sky_horizon_color = Color(0.8, 0.92, 1.0)
		sky_mat.ground_horizon_color = Color(0.8, 0.92, 1.0)
		sky_mat.ground_bottom_color = Color(0.6, 0.8, 0.95)
		env.fog_light_color = Color(0.8, 0.92, 1.0)
		env.fog_density = 0.006
		env.ambient_light_color = Color(0.85, 0.9, 1.0)
		env.ambient_light_energy = 0.75
		sun.light_color = Color(1.0, 0.97, 0.92)
		sun.light_energy = 1.0
	elif z == 1:
		sky_mat.sky_top_color = Color(0.9, 0.5, 0.25)
		sky_mat.sky_horizon_color = Color(1.0, 0.82, 0.55)
		sky_mat.ground_horizon_color = Color(1.0, 0.82, 0.55)
		sky_mat.ground_bottom_color = Color(0.9, 0.7, 0.4)
		env.fog_light_color = Color(1.0, 0.82, 0.55)
		env.fog_density = 0.006
		env.ambient_light_color = Color(1.0, 0.9, 0.8)
		env.ambient_light_energy = 0.75
		sun.light_color = Color(1.0, 0.85, 0.65)
		sun.light_energy = 1.0
		pc = Color(0.95, 0.5, 0.15)
	elif z == 2:
		sky_mat.sky_top_color = Color(0.3, 0.18, 0.5)
		sky_mat.sky_horizon_color = Color(1.0, 0.55, 0.3)
		sky_mat.ground_horizon_color = Color(1.0, 0.55, 0.3)
		sky_mat.ground_bottom_color = Color(0.7, 0.35, 0.3)
		env.fog_light_color = Color(1.0, 0.6, 0.4)
		env.fog_density = 0.008
		env.ambient_light_color = Color(0.95, 0.75, 0.7)
		env.ambient_light_energy = 0.7
		sun.light_color = Color(1.0, 0.65, 0.4)
		sun.light_energy = 1.1
		pc = Color(1.0, 0.75, 0.35)
	elif z == 3:
		sky_mat.sky_top_color = Color(0.04, 0.08, 0.22)
		sky_mat.sky_horizon_color = Color(0.3, 0.35, 0.65)
		sky_mat.ground_horizon_color = Color(0.3, 0.35, 0.65)
		sky_mat.ground_bottom_color = Color(0.1, 0.12, 0.3)
		env.fog_light_color = Color(0.18, 0.22, 0.45)
		env.fog_density = 0.012
		env.ambient_light_color = Color(0.55, 0.6, 0.95)
		env.ambient_light_energy = 0.85
		sun.light_color = Color(0.65, 0.75, 1.0)
		sun.light_energy = 0.7
		pc = Color(0.6, 1.0, 0.85)
	else:
		var L: Array = LOOKS[z - 4]
		sky_mat.sky_top_color = L[0]
		sky_mat.sky_horizon_color = L[1]
		sky_mat.ground_horizon_color = L[1]
		sky_mat.ground_bottom_color = L[2]
		env.fog_light_color = L[3]
		env.fog_density = L[4]
		env.ambient_light_color = L[5]
		env.ambient_light_energy = L[6]
		sun.light_color = L[7]
		sun.light_energy = L[8]
		pc = L[9]
	if petals:
		var m := petals.material_override as StandardMaterial3D
		m.albedo_color = pc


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
	ring_mat = mat(Color(0.1, 0.5, 1.0), 0.25)
	ring.material_override = ring_mat
	ring.position = Vector3(0, 0.3, 0)
	rig.add_child(ring)
	var stripe := MeshInstance3D.new()
	var t2 := TorusMesh.new()
	t2.inner_radius = 0.9
	t2.outer_radius = 1.09
	t2.rings = 20
	t2.ring_segments = 6
	stripe.mesh = t2
	stripe_mat = mat(Color(1, 1, 1))
	stripe.material_override = stripe_mat
	stripe.position = Vector3(0, 0.3, 0)
	stripe.scale = Vector3(1, 0.5, 1)
	rig.add_child(stripe)
	var brown := Color(0.22, 0.15, 0.12)
	body_a = add_sphere(rig, 0.55, Vector3(0, 0.62, 0.05), brown, Vector3(1.0, 0.9, 1.0))
	head_a = add_sphere(rig, 0.4, Vector3(0, 1.2, -0.1), brown)
	muzzle_a = add_sphere(rig, 0.2, Vector3(0, 1.1, -0.36), Color(0.95, 0.7, 0.6), Vector3(1.0, 0.8, 0.9))
	nose_a = add_sphere(rig, 0.1, Vector3(0, 1.15, -0.54), Color(1.0, 0.55, 0.65))
	add_sphere(rig, 0.07, Vector3(-0.15, 1.35, -0.34), Color(1, 1, 1))
	add_sphere(rig, 0.07, Vector3(0.15, 1.35, -0.34), Color(1, 1, 1))
	add_sphere(rig, 0.035, Vector3(-0.15, 1.35, -0.4), Color(0, 0, 0))
	add_sphere(rig, 0.035, Vector3(0.15, 1.35, -0.4), Color(0, 0, 0))
	paws.append(add_sphere(rig, 0.13, Vector3(-0.5, 0.8, -0.45), Color(0.95, 0.7, 0.6)))
	paws.append(add_sphere(rig, 0.13, Vector3(0.5, 0.8, -0.45), Color(0.95, 0.7, 0.6)))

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
	apply_skin()


func set_col(mi: MeshInstance3D, c: Color) -> void:
	var m := mi.material_override as StandardMaterial3D
	m.albedo_color = c


func apply_skin() -> void:
	var sk: Dictionary = SKINS[equipped]
	set_col(body_a, sk["body"])
	set_col(head_a, sk["body"])
	set_col(muzzle_a, sk["belly"])
	set_col(nose_a, sk["nose"])
	for p in paws:
		set_col(p, sk["belly"])
	ring_mat.albedo_color = sk["ring"]
	ring_mat.emission = sk["ring"]
	stripe_mat.albedo_color = sk["stripe"]
	trail_col = sk["trail"]
	lobby_recolor()
	var bmat := boost_fx.material_override as StandardMaterial3D
	bmat.albedo_color = trail_col
	bmat.emission = trail_col
	for e in ear_nodes:
		if is_instance_valid(e):
			e.queue_free()
	ear_nodes.clear()
	var st: int = int(sk["ears"])
	var ec: Color = sk["ear"]
	for side in [-1.0, 1.0]:
		var sx: float = float(side)
		if st == 0:
			ear_nodes.append(add_sphere(rig, 0.12, Vector3(sx * 0.3, 1.55, 0.0), ec))
		elif st == 1 or st == 4:
			var cone := add_cyl(rig, 0.15, 0.0, 0.42, Vector3(sx * 0.25, 1.65, 0.0), ec)
			cone.rotation.z = -sx * 0.25
			ear_nodes.append(cone)
		elif st == 2:
			ear_nodes.append(add_sphere(rig, 0.16, Vector3(sx * 0.34, 1.52, 0.0), ec))
		elif st == 3:
			ear_nodes.append(add_sphere(rig, 0.12, Vector3(sx * 0.15, 1.9, 0.0), ec, Vector3(0.8, 3.2, 0.7)))
		else:
			ear_nodes.append(add_sphere(rig, 0.11, Vector3(sx * 0.3, 1.52, 0.0), ec))
	if st == 5:
		var crown := add_cyl(rig, 0.3, 0.34, 0.16, Vector3(0, 1.62, -0.05), Color(1.0, 0.9, 0.2))
		crown.material_override = mat(Color(1.0, 0.9, 0.2), 1.2)
		ear_nodes.append(crown)


func build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	hud_dist = make_label(layer, 40, Control.PRESET_TOP_LEFT)
	hud_dist.position = Vector2(24, 14)
	hud_coin = make_label(layer, 40, Control.PRESET_TOP_RIGHT)
	hud_coin.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hud_coin.size = Vector2(420, 60)
	hud_coin.position = Vector2(-444, 14)
	hud_speed = make_label(layer, 28, Control.PRESET_BOTTOM_LEFT)
	hud_speed.position = Vector2(24, -64)
	hud_banner = make_label(layer, 40, Control.PRESET_CENTER_TOP)
	hud_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_banner.anchor_left = 0.0
	hud_banner.anchor_right = 1.0
	hud_banner.offset_left = 0.0
	hud_banner.offset_right = 0.0
	hud_banner.offset_top = 110.0
	hud_banner.offset_bottom = 180.0
	hud_combo = make_label(layer, 40, Control.PRESET_CENTER_TOP)
	hud_combo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_combo.anchor_left = 0.0
	hud_combo.anchor_right = 1.0
	hud_combo.offset_left = 0.0
	hud_combo.offset_right = 0.0
	hud_combo.offset_top = 170.0
	hud_combo.offset_bottom = 230.0
	hud_combo.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
	hud_mode = make_label(layer, 28, Control.PRESET_TOP_LEFT)
	hud_mode.position = Vector2(24, 66)
	pause_btn = Button.new()
	pause_btn.text = "II"
	pause_btn.add_theme_font_size_override("font_size", 34)
	pause_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause_btn.size = Vector2(80, 70)
	pause_btn.position = Vector2(-104, 80)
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
	speed_bar = ProgressBar.new()
	speed_bar.show_percentage = false
	speed_bar.size = Vector2(260, 16)
	speed_bar.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	speed_bar.position = Vector2(24, -90)
	layer.add_child(speed_bar)
	energy_bar = ProgressBar.new()
	energy_bar.show_percentage = false
	energy_bar.max_value = 1.0
	energy_bar.size = Vector2(260, 12)
	energy_bar.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	energy_bar.position = Vector2(24, -106)
	energy_bar.modulate = Color(1.0, 0.85, 0.3)
	layer.add_child(energy_bar)
	boost_btn = Button.new()
	boost_btn.text = "BOOST"
	boost_btn.add_theme_font_size_override("font_size", 34)
	boost_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	boost_btn.size = Vector2(190, 110)
	boost_btn.position = Vector2(-214, -140)
	boost_btn.button_down.connect(do_dash)
	layer.add_child(boost_btn)
	pad_l = Button.new()
	pad_l.text = "<"
	pad_r = Button.new()
	pad_r.text = ">"
	var pi := 0
	for pb in [pad_l, pad_r]:
		pb.add_theme_font_size_override("font_size", 50)
		pb.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		pb.size = Vector2(150, 150)
		pb.position = Vector2(24 + float(pi) * 170, -280)
		pb.modulate = Color(1, 1, 1, 0.6)
		layer.add_child(pb)
		pi += 1
	pad_l.button_down.connect(func() -> void:
		pad_dir = -1)
	pad_l.button_up.connect(func() -> void:
		if pad_dir == -1:
			pad_dir = 0)
	pad_r.button_down.connect(func() -> void:
		pad_dir = 1)
	pad_r.button_up.connect(func() -> void:
		if pad_dir == 1:
			pad_dir = 0)
	hud_msg = make_label(layer, 46, Control.PRESET_FULL_RECT)
	hud_msg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hud_msg.offset_bottom = -170.0
	build_menu(layer)
	build_settings(layer)
	build_maps(layer)
	build_skins(layer)
	build_streak(layer)
	build_board(layer)


func menu_button(text: String, w: float, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 32)
	b.custom_minimum_size = Vector2(w, 76)
	b.pressed.connect(cb)
	return b


func build_menu(layer: Node) -> void:
	menu_box = Control.new()
	menu_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(menu_box)
	nav_col = VBoxContainer.new()
	nav_col.add_theme_constant_override("separation", 6)
	nav_col.position = Vector2(40, 96)
	menu_box.add_child(nav_col)
	var items := [["Mode", open_mode], ["Maps", open_maps], ["Skins & Bundles", open_skins], ["Slide Pass", open_pass], ["Store", open_store], ["Streak", open_streak], ["Ranking", open_board], ["Settings", open_settings]]
	for it in items:
		var nb := menu_button(it[0], 270, it[1])
		nb.custom_minimum_size = Vector2(270, 58)
		nb.add_theme_font_size_override("font_size", 26)
		nav_col.add_child(nb)
	play_btn = menu_button("PLAY", 320, start_game)
	play_btn.add_theme_font_size_override("font_size", 52)
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.95, 0.5, 0.1)
	psb.set_corner_radius_all(26)
	psb.border_color = Color(1.0, 0.9, 0.5)
	psb.set_border_width_all(4)
	play_btn.add_theme_stylebox_override("normal", psb)
	play_btn.add_theme_stylebox_override("hover", psb)
	play_btn.add_theme_stylebox_override("pressed", psb)
	play_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	play_btn.offset_left = -370.0
	play_btn.offset_top = -170.0
	play_btn.offset_right = -40.0
	play_btn.offset_bottom = -40.0
	menu_box.add_child(play_btn)
	lobby_btn = menu_button("LOBBY", 240, show_ready)
	lobby_btn.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	lobby_btn.offset_left = 40.0
	lobby_btn.offset_top = -130.0
	lobby_btn.offset_right = 290.0
	lobby_btn.offset_bottom = -40.0
	menu_box.add_child(lobby_btn)
	lobby_title = Label.new()
	lobby_title.add_theme_font_size_override("font_size", 30)
	lobby_title.add_theme_constant_override("outline_size", 8)
	lobby_title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	lobby_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lobby_title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	lobby_title.offset_left = 330.0
	lobby_title.offset_right = -330.0
	lobby_title.offset_top = 18.0
	lobby_title.offset_bottom = 110.0
	menu_box.add_child(lobby_title)
	pause_row = HBoxContainer.new()
	pause_row.add_theme_constant_override("separation", 14)
	layer.add_child(pause_row)
	pause_row.add_child(menu_button("Resume", 220, toggle_pause))
	pause_row.add_child(menu_button("Settings", 220, open_settings))
	pause_row.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 40)
	build_mode(layer)
	var rp := make_modal(layer, "SLIDE PASS", 900, 660)
	pass_panel = rp[0]
	pass_box = rp[1]
	var rs := make_modal(layer, "STORE (SANDBOX)", 800, 660)
	store_panel = rs[0]
	store_box = rs[1]


func build_stub(layer: Node, title: String, lines: Array) -> Panel:
	var r := make_modal(layer, title, 760, 520)
	var vb: VBoxContainer = r[1]
	for t in lines:
		var l := Label.new()
		l.text = str(t)
		l.add_theme_font_size_override("font_size", 28)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(l)
	return r[0]


func build_mode(layer: Node) -> void:
	var r := make_modal(layer, "MODE SELECT", 820, 660)
	mode_panel = r[0]
	mode_box = r[1]


func open_mode() -> void:
	refresh_mode()
	open_modal(mode_panel)


func refresh_mode() -> void:
	clear_box(mode_box)
	for i in range(MODES.size()):
		var row := VBoxContainer.new()
		var t := Label.new()
		t.text = MODES[i][0]
		t.add_theme_font_size_override("font_size", 30)
		row.add_child(t)
		var d := Label.new()
		d.text = MODES[i][1]
		d.add_theme_font_size_override("font_size", 21)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size = Vector2(740, 0)
		row.add_child(d)
		var b := Button.new()
		b.text = "Selected" if i == cur_mode else "Select"
		b.disabled = (i == cur_mode)
		b.add_theme_font_size_override("font_size", 26)
		b.custom_minimum_size = Vector2(0, 54)
		b.pressed.connect(select_mode.bind(i))
		row.add_child(b)
		mode_box.add_child(row)


func select_mode(i: int) -> void:
	cur_mode = i
	save_settings()
	refresh_mode()
	refresh_hud()


func open_pass() -> void:
	refresh_pass()
	open_modal(pass_panel)


func open_store() -> void:
	store_msg = ""
	refresh_store()
	open_modal(store_panel)


func pass_tier() -> int:
	return mini(30, pass_xp / 100)


func pass_reward(t: int, prem: bool) -> Dictionary:
	if not prem:
		return {"coins": 40 + t * 10, "dia": 0, "skin": -1, "label": "%d coins" % (40 + t * 10)}
	if t == 6:
		return {"coins": 0, "dia": 0, "skin": 6, "label": "Skin: Neon Samurai"}
	if t == 15:
		return {"coins": 0, "dia": 0, "skin": 7, "label": "Skin: Phoenix"}
	if t == 30:
		return {"coins": 0, "dia": 0, "skin": 8, "label": "Skin: Slide Legend"}
	if t % 5 == 0:
		return {"coins": 0, "dia": 20, "skin": -1, "label": "20 diamonds"}
	return {"coins": 100 + t * 15, "dia": 0, "skin": -1, "label": "%d coins" % (100 + t * 15)}


func add_pass_xp(n: int) -> void:
	pass_xp = mini(pass_xp + n, 3000)


func claim_pass(t: int, prem: bool) -> void:
	var lst: Array = pass_cp if prem else pass_cf
	if t > pass_tier() or lst.has(t) or (prem and not pass_prem):
		return
	var r := pass_reward(t, prem)
	wallet += int(r["coins"])
	dia += int(r["dia"])
	if int(r["skin"]) >= 0 and not unlocked.has(int(r["skin"])):
		unlocked.append(int(r["skin"]))
	lst.append(t)
	api.track("pass_claim", {"tier": t, "prem": prem})
	play_sfx("coin")
	save_settings()
	refresh_pass()


func buy_pass() -> void:
	if not pass_prem and dia >= 500:
		var v: Dictionary = api.verify_purchase("premium_pass", 500)
		if bool(v.get("ok", false)):
			dia -= 500
			pass_prem = true
			save_settings()
	refresh_pass()


func refresh_pass() -> void:
	clear_box(pass_box)
	var t := pass_tier()
	var hd := Label.new()
	hd.text = "Tier %d / 30     XP %d     Coins %d   Diamonds %d" % [t, pass_xp, wallet, dia]
	hd.add_theme_font_size_override("font_size", 26)
	pass_box.add_child(hd)
	var pb := ProgressBar.new()
	pb.custom_minimum_size = Vector2(0, 30)
	pb.max_value = 100.0
	pb.value = 100.0 if t >= 30 else float(pass_xp % 100)
	pb.show_percentage = false
	pass_box.add_child(pb)
	var nx := Label.new()
	nx.text = "MAX TIER" if t >= 30 else "%d XP to tier %d. Earn XP from every run, mission and streak milestone." % [100 - pass_xp % 100, t + 1]
	nx.add_theme_font_size_override("font_size", 20)
	pass_box.add_child(nx)
	var pbtn := Button.new()
	pbtn.add_theme_font_size_override("font_size", 24)
	pbtn.custom_minimum_size = Vector2(0, 54)
	if pass_prem:
		pbtn.text = "PREMIUM UNLOCKED"
		pbtn.disabled = true
	else:
		pbtn.text = "Unlock Premium track: 500 diamonds (sandbox)"
		pbtn.disabled = dia < 500
		pbtn.pressed.connect(buy_pass)
	pass_box.add_child(pbtn)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 12)
	pass_box.add_child(grid)
	for h in ["Tier", "Free", "", "Premium", ""]:
		grid.add_child(board_cell(str(h), Color(0.7, 0.85, 1.0)))
	for i in range(1, 31):
		var reached := i <= t
		var col := Color(1, 1, 1) if reached else Color(0.55, 0.6, 0.7)
		grid.add_child(board_cell(str(i), col))
		var fr := pass_reward(i, false)
		grid.add_child(board_cell(str(fr["label"]), col))
		grid.add_child(pass_claim_btn(i, false))
		var pr := pass_reward(i, true)
		grid.add_child(board_cell(str(pr["label"]), col if pass_prem else Color(0.6, 0.5, 0.3)))
		grid.add_child(pass_claim_btn(i, true))
	var note := Label.new()
	note.text = "Sandbox build: premium unlock uses mock diamonds, no real payment."
	note.add_theme_font_size_override("font_size", 18)
	pass_box.add_child(note)


func pass_claim_btn(i: int, prem: bool) -> Button:
	var b := Button.new()
	b.add_theme_font_size_override("font_size", 20)
	b.custom_minimum_size = Vector2(110, 44)
	var lst: Array = pass_cp if prem else pass_cf
	if lst.has(i):
		b.text = "Claimed"
		b.disabled = true
	elif i > pass_tier():
		b.text = "Locked"
		b.disabled = true
	elif prem and not pass_prem:
		b.text = "Premium"
		b.disabled = true
	else:
		b.text = "CLAIM"
		b.pressed.connect(claim_pass.bind(i, prem))
	return b


# ---- store (mock)
const PACKS := [[100, "Starter"], [550, "Value"], [1200, "Mega"]]


func refresh_store() -> void:
	clear_box(store_box)
	var hd := Label.new()
	hd.text = "Coins %d     Diamonds %d" % [wallet, dia]
	hd.add_theme_font_size_override("font_size", 30)
	store_box.add_child(hd)
	if store_msg != "":
		var m := Label.new()
		m.text = store_msg
		m.add_theme_font_size_override("font_size", 22)
		m.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
		store_box.add_child(m)
	var t1 := Label.new()
	t1.text = "DIAMOND PACKS (SANDBOX: free test packs, no real money)"
	t1.add_theme_font_size_override("font_size", 24)
	store_box.add_child(t1)
	for pk in PACKS:
		store_box.add_child(store_btn("%s: %d diamonds" % [pk[1], pk[0]], buy_pack.bind(int(pk[0]))))
	var t2 := Label.new()
	t2.text = "GOLD COINS"
	t2.add_theme_font_size_override("font_size", 24)
	store_box.add_child(t2)
	store_box.add_child(store_btn("Watch rewarded ad (mock): +60 coins", watch_ad))
	var ex := store_btn("Exchange 10 diamonds for 100 coins", exchange_dia)
	ex.disabled = dia < 10
	store_box.add_child(ex)
	var nt := Label.new()
	nt.text = "No real payment is connected. Packs and ads are placeholders for a later release; ads fall back to a free reward when offline."
	nt.add_theme_font_size_override("font_size", 18)
	nt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	store_box.add_child(nt)


func store_btn(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 26)
	b.custom_minimum_size = Vector2(0, 62)
	b.pressed.connect(cb)
	return b


func buy_pack(n: int) -> void:
	var v: Dictionary = api.verify_purchase("diamonds_%d" % n, n)
	if bool(v.get("ok", false)):
		dia += n
		store_msg = "Sandbox pack added: +%d diamonds." % n
		save_settings()
	refresh_store()


func watch_ad() -> void:
	var a: Dictionary = api.rewarded_ad()
	wallet += int(a.get("coins", 60))
	store_msg = "Mock ad finished: +%d coins." % int(a.get("coins", 60))
	save_settings()
	refresh_store()


func exchange_dia() -> void:
	if dia >= 10:
		dia -= 10
		wallet += 100
		store_msg = "Exchanged 10 diamonds for 100 coins."
		save_settings()
	refresh_store()


# ---- missions
const DAILY := [["d_dist", "Slide 1500 m", 1500, 120, 30], ["d_smash", "Smash 20 obstacles", 20, 100, 30], ["d_coin", "Collect 100 coins", 100, 100, 30], ["d_runs", "Play 3 runs", 3, 80, 20]]
const WEEKLY := [["w_dist", "Slide 10000 m", 10000, 500, 100], ["w_runs", "Play 15 runs", 15, 300, 80], ["w_wins", "Win 3 race or arena matches", 3, 400, 100]]


func roll_missions() -> void:
	var today := int(Time.get_unix_time_from_system() / 86400.0)
	var wk := today / 7
	if int(ms.get("day", 0)) != today:
		for m in DAILY:
			ms["prog"].erase(m[0])
			ms["done"].erase(m[0])
		ms["day"] = today
	if int(ms.get("week", 0)) != wk:
		for m in WEEKLY:
			ms["prog"].erase(m[0])
			ms["done"].erase(m[0])
		ms["week"] = wk


func mission_add(id: String, n: int) -> void:
	ms["prog"][id] = int(ms["prog"].get(id, 0)) + n


func claim_mission(id: String) -> void:
	for lst in [DAILY, WEEKLY]:
		for m in lst:
			if m[0] == id and not ms["done"].has(id) and int(ms["prog"].get(id, 0)) >= int(m[2]):
				ms["done"].append(id)
				wallet += int(m[3])
				add_pass_xp(int(m[4]))
				play_sfx("coin")
	save_settings()
	refresh_streak()


func recover_streak() -> void:
	if lost_streak > 0 and dia >= 50:
		dia -= 50
		streak = lost_streak + 1
		claimed = lost_claimed.duplicate()
		lost_streak = 0
		streak_msg = "Streak recovered with 50 diamonds!"
		save_settings()
	refresh_streak()


func make_modal(layer: Node, title: String, w: float, h: float) -> Array:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(w, h)
	p.visible = false
	layer.add_child(p)
	p.anchor_left = 0.5
	p.anchor_right = 0.5
	p.anchor_top = 0.5
	p.anchor_bottom = 0.5
	p.offset_left = -w / 2.0
	p.offset_right = w / 2.0
	p.offset_top = -h / 2.0
	p.offset_bottom = h / 2.0
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.07, 0.09, 0.16, 0.96)
	psb.set_corner_radius_all(22)
	psb.border_color = Color(0.4, 0.7, 1.0)
	psb.set_border_width_all(3)
	p.add_theme_stylebox_override("panel", psb)
	var vb := VBoxContainer.new()
	p.add_child(vb)
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 20)
	vb.add_theme_constant_override("separation", 8)
	var t := Label.new()
	t.text = title
	t.add_theme_font_size_override("font_size", 36)
	vb.add_child(t)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 8)
	sc.add_child(content)
	var cl := Button.new()
	cl.text = "Close"
	cl.add_theme_font_size_override("font_size", 32)
	cl.custom_minimum_size = Vector2(0, 64)
	cl.pressed.connect(close_modal)
	vb.add_child(cl)
	modals.append(p)
	return [p, content]


func open_modal(p: Control) -> void:
	for m in modals:
		m.visible = false
	p.visible = true
	cur_modal = p
	refresh_hud()


func close_modal() -> void:
	if cur_modal:
		cur_modal.visible = false
	cur_modal = null
	refresh_hud()


func refresh_hud() -> void:
	var play := state == 1
	var free_ui := cur_modal == null
	for c in [pause_btn, restart_btn, boost_btn, speed_bar, energy_bar, hud_combo, hud_banner, hud_mode]:
		c.visible = play and free_ui
	pad_l.visible = play and pads_on and free_ui
	pad_r.visible = play and pads_on and free_ui
	hud_dist.visible = (play or state == 2) and free_ui
	hud_coin.visible = free_ui
	hud_speed.visible = play and free_ui
	menu_box.visible = (state != 1) and free_ui and not paused
	pause_row.visible = paused and free_ui
	hud_msg.visible = free_ui
	nav_col.visible = state == 0
	lobby_btn.visible = state == 2
	lobby_title.visible = state == 0
	var sm := ""
	if streak_msg != "":
		sm = "\n" + streak_msg
	lobby_title.text = "%s  |  %s\nBest here %d m   Streak %d%s" % [MODES[cur_mode][0], NAMES[cur_map], int(best_map[cur_map]), streak, sm]
	if state == 0:
		hud_coin.text = "Coins %d   Gems %d" % [wallet, dia]
	if play_btn:
		play_btn.text = "RETRY" if state == 2 else "PLAY"


func clear_box(box: Control) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()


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
	var r := make_modal(layer, "SETTINGS", 700, 660)
	settings_panel = r[0]
	var vb: VBoxContainer = r[1]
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
		sb.custom_minimum_size = Vector2(170, 62)
		sb.button_pressed = (i == preset)
		sb.pressed.connect(set_preset.bind(i))
		srow.add_child(sb)
		speed_group_btns.append(sb)
	gfx_btn = Button.new()
	gfx_btn.add_theme_font_size_override("font_size", 30)
	gfx_btn.custom_minimum_size = Vector2(0, 62)
	gfx_btn.text = "Graphics: " + GFX_NAMES[gfx]
	gfx_btn.pressed.connect(func() -> void:
		gfx = (gfx + 1) % 3
		apply_settings()
		save_settings())
	vb.add_child(gfx_btn)
	make_toggle_row(vb, "Tilt steering (gyro)", tilt_on, func(v: bool) -> void:
		tilt_on = v
		save_settings())
	make_toggle_row(vb, "On-screen steer pads", pads_on, func(v: bool) -> void:
		pads_on = v
		save_settings()
		refresh_hud())


func set_preset(i: int) -> void:
	preset = i
	for k in range(speed_group_btns.size()):
		speed_group_btns[k].set_pressed_no_signal(k == preset)
	apply_settings()
	save_settings()


func open_settings() -> void:
	open_modal(settings_panel)


# ---- maps
func build_maps(layer: Node) -> void:
	var r := make_modal(layer, "SELECT MAP", 860, 660)
	maps_panel = r[0]
	maps_box = r[1]


func map_colors(i: int) -> Array:
	if i == 0:
		return [Color(0.25, 0.55, 0.95), Color(0.8, 0.92, 1.0), Color(0.5, 0.82, 0.45), Color(0.15, 0.7, 0.95)]
	if i == 1:
		return [Color(0.9, 0.5, 0.25), Color(1.0, 0.82, 0.55), Color(0.9, 0.7, 0.25), Color(0.5, 0.33, 0.18)]
	if i == 2:
		return [Color(0.3, 0.18, 0.5), Color(1.0, 0.55, 0.3), Color(0.85, 0.4, 0.25), Color(0.1, 0.8, 0.85)]
	if i == 4:
		return [Color(0.12, 0.02, 0.3), Color(1.0, 0.25, 0.7), Color(0.1, 0.05, 0.25), Color(0.1, 1.0, 1.0)]
	if i == 5:
		return [Color(0.45, 0.7, 0.95), Color(0.9, 0.97, 1.0), Color(0.85, 0.93, 1.0), Color(1.0, 0.35, 0.05)]
	if i == 6:
		return [Color(0.3, 0.6, 1.0), Color(1.0, 0.95, 0.85), Color(0.95, 0.95, 1.0), Color(0.9, 0.8, 0.4)]
	if i == 7:
		return [Color(0.05, 0.02, 0.04), Color(0.9, 0.2, 0.05), Color(0.2, 0.1, 0.08), Color(1.0, 0.5, 0.1)]
	return [Color(0.04, 0.08, 0.22), Color(0.3, 0.35, 0.65), Color(0.12, 0.3, 0.28), Color(0.3, 0.25, 0.85)]


func open_maps() -> void:
	refresh_maps()
	open_modal(maps_panel)


func refresh_maps() -> void:
	clear_box(maps_box)
	var info := Label.new()
	info.text = "Overall best: %d m" % best
	info.add_theme_font_size_override("font_size", 26)
	maps_box.add_child(info)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	maps_box.add_child(grid)
	var descs := ["Pink sakura, sparkling canal, trains", "Wheat waves, barns, windmills", "Canyon walls, lagoon, waterfalls", "Temple gates, lanterns, night river", "Neon grid, laser gates, synth sky", "Ice slides, lava pools, geysers", "Floating bridges, cloud river", "EXTREME: falling meteors, narrow lanes"]
	for i in range(8):
		var cols: Array = map_colors(i)
		var card := VBoxContainer.new()
		card.custom_minimum_size = Vector2(380, 0)
		var g := Gradient.new()
		g.colors = PackedColorArray([cols[0], cols[1], cols[2], cols[3]])
		g.offsets = PackedFloat32Array([0.0, 0.5, 0.55, 1.0])
		g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_LINEAR
		var gt := GradientTexture2D.new()
		gt.gradient = g
		gt.fill_from = Vector2(0, 0)
		gt.fill_to = Vector2(0, 1)
		gt.width = 128
		gt.height = 64
		var tr := TextureRect.new()
		tr.texture = gt
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.custom_minimum_size = Vector2(380, 90)
		card.add_child(tr)
		var nm := Label.new()
		nm.text = NAMES[i] if i < 2 else MAP_SHORT[i]
		nm.add_theme_font_size_override("font_size", 24)
		card.add_child(nm)
		var ds := Label.new()
		ds.text = "%s\nBest: %d m" % [descs[i], int(best_map[i])]
		ds.add_theme_font_size_override("font_size", 20)
		card.add_child(ds)
		var pb := Button.new()
		pb.text = "Selected" if i == cur_map else "Select"
		pb.disabled = (i == cur_map)
		pb.add_theme_font_size_override("font_size", 28)
		pb.custom_minimum_size = Vector2(0, 56)
		pb.pressed.connect(select_map.bind(i))
		card.add_child(pb)
		grid.add_child(card)


func select_map(i: int) -> void:
	cur_map = i
	save_settings()
	set_zone_look(cur_map, 1.0)
	reset_game()
	show_ready()
	close_modal()


# ---- skins
func build_skins(layer: Node) -> void:
	var r := make_modal(layer, "SKINS & BUNDLES", 860, 640)
	skins_panel = r[0]
	skins_box = r[1]


func open_skins() -> void:
	refresh_skins()
	open_modal(skins_panel)


func swatch(c: Color) -> ColorRect:
	var cr := ColorRect.new()
	cr.color = c
	cr.custom_minimum_size = Vector2(36, 36)
	return cr


func milestone_ok(i: int) -> bool:
	if i == 3:
		return best_combo >= 10
	if i == 4:
		return total_dist >= 5000.0
	if i == 5:
		return streak >= 7
	return false


func check_milestones() -> String:
	var out := ""
	for i in range(SKINS.size()):
		if not unlocked.has(i) and milestone_ok(i):
			unlocked.append(i)
			out += "Unlocked %s! " % SKINS[i]["n"]
	return out


func refresh_skins() -> void:
	clear_box(skins_box)
	var w := Label.new()
	w.text = "Coins: %d   Diamonds: %d" % [wallet, dia]
	w.add_theme_font_size_override("font_size", 24)
	skins_box.add_child(w)
	for i in range(SKINS.size()):
		var sk: Dictionary = SKINS[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.add_child(swatch(sk["body"]))
		row.add_child(swatch(sk["ring"]))
		row.add_child(swatch(sk["trail"]))
		var nl := Label.new()
		nl.text = "%s\n%s" % [sk["n"], sk["how"]]
		nl.add_theme_font_size_override("font_size", 22)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(nl)
		var b := Button.new()
		b.add_theme_font_size_override("font_size", 26)
		b.custom_minimum_size = Vector2(190, 60)
		if unlocked.has(i):
			b.text = "Equipped" if i == equipped else "Equip"
			b.disabled = (i == equipped)
			b.pressed.connect(equip_skin.bind(i))
		elif int(sk["cost"]) < 0 and int(sk.get("dia", 0)) == 0:
			b.text = "Pass only"
			b.disabled = true
		elif int(sk["cost"]) < 0:
			b.text = "%d gems" % int(sk["dia"])
			b.disabled = dia < int(sk["dia"])
			b.pressed.connect(buy_skin_dia.bind(i))
		else:
			b.text = "Buy %d" % int(sk["cost"])
			b.disabled = wallet < int(sk["cost"])
			b.pressed.connect(buy_skin.bind(i))
		row.add_child(b)
		skins_box.add_child(row)


func equip_skin(i: int) -> void:
	equipped = i
	apply_skin()
	save_settings()
	refresh_skins()


func buy_skin_dia(i: int) -> void:
	var c: int = int(SKINS[i]["dia"])
	if dia >= c and not unlocked.has(i):
		dia -= c
		unlocked.append(i)
		equipped = i
		apply_skin()
		save_settings()
	refresh_skins()


func buy_skin(i: int) -> void:
	var c: int = int(SKINS[i]["cost"])
	if wallet >= c and not unlocked.has(i):
		wallet -= c
		unlocked.append(i)
		equipped = i
		apply_skin()
		save_settings()
	refresh_skins()


# ---- streak
func build_streak(layer: Node) -> void:
	var r := make_modal(layer, "STREAK & MISSIONS", 820, 680)
	streak_panel = r[0]
	streak_box = r[1]


func open_streak() -> void:
	refresh_streak()
	open_modal(streak_panel)


func streak_tier() -> String:
	if streak >= 7:
		return "GOLD"
	if streak >= 3:
		return "SILVER"
	return "BRONZE"


func refresh_streak() -> void:
	clear_box(streak_box)
	var tier := streak_tier()
	var tc := Color(0.8, 0.5, 0.25)
	if tier == "SILVER":
		tc = Color(0.8, 0.85, 0.9)
	elif tier == "GOLD":
		tc = Color(1.0, 0.85, 0.2)
	var badge := PanelContainer.new()
	var sbx := StyleBoxFlat.new()
	sbx.bg_color = tc
	sbx.set_corner_radius_all(24)
	badge.add_theme_stylebox_override("panel", sbx)
	badge.custom_minimum_size = Vector2(0, 110)
	streak_box.add_child(badge)
	var bl := Label.new()
	bl.text = "%s STREAK: %d day%s" % [tier, streak, "" if streak == 1 else "s"]
	bl.add_theme_font_size_override("font_size", 40)
	bl.add_theme_color_override("font_color", Color(0.1, 0.1, 0.15))
	bl.add_theme_constant_override("outline_size", 0)
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(bl)
	var lines := "Play at least one run every day to grow your streak.\nShields: %d (a shield saves your streak if you miss one day).\nBest run combo: x%d   Total distance: %d m" % [shields, best_combo, int(total_dist)]
	if streak_msg != "":
		lines = streak_msg + "\n" + lines
	var info := Label.new()
	info.text = lines
	info.add_theme_font_size_override("font_size", 24)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	streak_box.add_child(info)
	var rt := Label.new()
	rt.text = "MILESTONE REWARDS"
	rt.add_theme_font_size_override("font_size", 28)
	streak_box.add_child(rt)
	var rewards := {3: "100 coins", 5: "200 coins + 1 shield", 7: "Golden Legend bundle + 1 shield", 10: "400 coins"}
	for m in [3, 5, 7, 10]:
		var l := Label.new()
		var mark := "[x]" if claimed.has(m) else "[ ]"
		l.text = "%s Day %d: %s" % [mark, m, rewards[m]]
		l.add_theme_font_size_override("font_size", 26)
		streak_box.add_child(l)
	if lost_streak > 0:
		var rb := Button.new()
		rb.text = "Recover lost %d-day streak: 50 diamonds (you have %d)" % [lost_streak, dia]
		rb.disabled = dia < 50
		rb.add_theme_font_size_override("font_size", 24)
		rb.custom_minimum_size = Vector2(0, 58)
		rb.pressed.connect(recover_streak)
		streak_box.add_child(rb)
	roll_missions()
	for grp in [["DAILY MISSIONS", DAILY], ["WEEKLY MISSIONS", WEEKLY]]:
		var gt := Label.new()
		gt.text = grp[0]
		gt.add_theme_font_size_override("font_size", 28)
		streak_box.add_child(gt)
		for m in grp[1]:
			var row := HBoxContainer.new()
			var pg := int(ms["prog"].get(m[0], 0))
			var ml := Label.new()
			ml.text = "%s  (%d/%d)  +%d coins, +%d XP" % [m[1], mini(pg, int(m[2])), int(m[2]), int(m[3]), int(m[4])]
			ml.add_theme_font_size_override("font_size", 22)
			ml.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(ml)
			var cb := Button.new()
			cb.add_theme_font_size_override("font_size", 22)
			cb.custom_minimum_size = Vector2(150, 50)
			if ms["done"].has(m[0]):
				cb.text = "Claimed"
				cb.disabled = true
			elif pg >= int(m[2]):
				cb.text = "CLAIM"
				cb.pressed.connect(claim_mission.bind(str(m[0])))
			else:
				cb.text = "In progress"
				cb.disabled = true
			row.add_child(cb)
			streak_box.add_child(row)


func update_streak() -> void:
	var today := int(Time.get_unix_time_from_system() / 86400.0)
	if last_day == today:
		return
	streak_msg = ""
	if last_day == 0:
		streak = 1
	elif today - last_day == 1:
		streak += 1
	elif today - last_day == 2 and shields > 0:
		shields -= 1
		streak += 1
		streak_msg = "A shield saved your streak!"
	else:
		if streak > 1:
			streak_msg = "Streak reset. Start again today!"
			lost_streak = streak
			lost_claimed = claimed.duplicate()
		streak = 1
		claimed.clear()
	last_day = today
	for m in [3, 5, 7, 10]:
		if streak >= m and not claimed.has(m):
			claimed.append(m)
			if m == 3:
				wallet += 100
			elif m == 5:
				wallet += 200
				shields += 1
			elif m == 7:
				shields += 1
				if not unlocked.has(5):
					unlocked.append(5)
			else:
				wallet += 400
			add_pass_xp(60)
			streak_msg += "Streak reward day %d claimed! " % m
	save_settings()


# ---- ranking (mock data; replace lb_players / lb_countries with API calls later)
func lb_players(map_i: int) -> Array:
	var out: Array = []
	var remote: Array = api.leaderboard(map_i, lb_mode)
	if remote.size() > 0:
		return remote
	var r := RandomNumberGenerator.new()
	r.seed = 1000 + map_i * 77 + lb_mode * 13
	for i in range(PLAYER_NAMES.size()):
		var d := int(2500.0 + r.randf() * 7500.0)
		out.append({"name": PLAYER_NAMES[i], "cc": PLAYER_CC[i], "dist": d, "skin": r.randi_range(0, 5), "streak": r.randi_range(1, 40), "you": false})
	var mine := int(best_map[map_i]) if lb_mode == 0 else int(best_mode[lb_mode])
	out.append({"name": "You", "cc": country, "dist": mine, "skin": equipped, "streak": streak, "you": true})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["dist"] > b["dist"])
	return out


func lb_countries(map_i: int) -> Array:
	var agg: Dictionary = {}
	for p in lb_players(map_i):
		var cc: String = p["cc"]
		if not agg.has(cc):
			agg[cc] = {"cc": cc, "total": 0, "top": 0, "top_name": "", "n": 0}
		var a: Dictionary = agg[cc]
		a["total"] += int(p["dist"])
		a["n"] += 1
		if int(p["dist"]) > int(a["top"]):
			a["top"] = int(p["dist"])
			a["top_name"] = p["name"]
	var out: Array = agg.values()
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["total"] > b["total"])
	return out


func build_board(layer: Node) -> void:
	var r := make_modal(layer, "RANKING (sample data)", 860, 640)
	board_panel = r[0]
	board_box = r[1]


func open_board() -> void:
	refresh_board()
	open_modal(board_panel)


func board_btn(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 24)
	b.custom_minimum_size = Vector2(0, 52)
	b.pressed.connect(cb)
	return b


func refresh_board() -> void:
	clear_box(board_box)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	board_box.add_child(bar)
	bar.add_child(board_btn("View: " + ("Players" if lb_tab == 0 else "Countries"), func() -> void:
		lb_tab = 1 - lb_tab
		refresh_board()))
	bar.add_child(board_btn("Map: " + MAP_SHORT[lb_map], func() -> void:
		lb_map = (lb_map + 1) % 8
		refresh_board()))
	bar.add_child(board_btn("Mode: " + str(MODES[lb_mode][0]), func() -> void:
		lb_mode = (lb_mode + 1) % 5
		refresh_board()))
	if lb_tab == 0:
		bar.add_child(board_btn("Region: " + REGIONS[lb_region], func() -> void:
			lb_region = (lb_region + 1) % REGIONS.size()
			refresh_board()))
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 16)
	board_box.add_child(grid)
	var heads: Array = ["#", "Player", "Ctry", "Score", "Badge"] if lb_tab == 0 else ["#", "Top player", "Ctry", "Total", "Players"]
	for h in heads:
		grid.add_child(board_cell(str(h), Color(0.7, 0.85, 1.0)))
	if lb_tab == 0:
		var rank := 0
		var shown := 0
		for p in lb_players(lb_map):
			rank += 1
			var reg: String = REGIONS[lb_region]
			if reg != "ALL" and p["cc"] != reg:
				continue
			if shown >= 10 and not p["you"]:
				continue
			shown += 1
			var col := Color(1, 1, 1)
			if p["you"]:
				col = Color(1.0, 0.9, 0.3)
			grid.add_child(board_cell(str(rank), col))
			grid.add_child(board_cell(str(p["name"]), col))
			grid.add_child(board_cell(str(p["cc"]), col))
			grid.add_child(board_cell(str(p["dist"]), col))
			grid.add_child(board_cell("%s S%d" % [str(SKINS[int(p["skin"])]["n"]).substr(0, 5), int(p["streak"])], col))
	else:
		var rank2 := 0
		for c in lb_countries(lb_map):
			rank2 += 1
			var col2 := Color(1, 1, 1)
			if c["cc"] == country:
				col2 = Color(1.0, 0.9, 0.3)
			grid.add_child(board_cell(str(rank2), col2))
			grid.add_child(board_cell("%s (%d m)" % [c["top_name"], c["top"]], col2))
			grid.add_child(board_cell(str(c["cc"]), col2))
			grid.add_child(board_cell(str(c["total"]), col2))
			grid.add_child(board_cell(str(c["n"]), col2))
	var note := Label.new()
	note.text = "Your row is highlighted. Offline sample data; your best score for this map and mode is inserted. Sync is a stub."
	note.add_theme_font_size_override("font_size", 18)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	board_box.add_child(note)


func board_cell(text: String, c: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 24)
	l.add_theme_color_override("font_color", c)
	return l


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
	combo = 0
	combo_t = 0.0
	dash_e = 0.5
	jump_buf = 0.0
	coyote = 0.0
	slide_t = 0.0
	slam = false
	pad_dir = 0
	last_zone = -1
	next_idx = start_idx * ZONE_CHUNKS - 1
	splashed.clear()
	clear_strikes()
	clear_bots()
	player.visible = true
	freeze_t = 0.0
	mode_t = 0.0
	last_wave = 0
	arena_end = -1.0
	hit_cd = 0.0
	hud_mode.text = ""
	player.position = Vector3(0, 0, -2 - float(start_idx * ZONE_CHUNKS) * CHUNK_LEN)
	if state != 0:
		extend_track()
		update_player_xform(0.0)
		update_camera(1.0)


func toggle_pause() -> void:
	if state != 1:
		return
	paused = not paused
	get_tree().paused = paused
	pause_btn.text = ">" if paused else "II"
	hud_msg.text = "PAUSED" if paused else ""
	refresh_hud()


func show_ready() -> void:
	state = 0
	paused = false
	get_tree().paused = false
	reset_game()
	set_zone_look(cur_map, 1.0)
	hud_msg.text = ""
	player.position = LOBBY + Vector3(0, 0.15, 0)
	player.rotation = Vector3.ZERO
	rig.rotation = Vector3.ZERO
	rig.position = Vector3.ZERO
	rig.scale = Vector3.ONE
	fx.emitting = false
	boost_fx.emitting = false
	refresh_hud()


func build_lobby() -> void:
	lobby = Node3D.new()
	lobby.position = LOBBY
	add_child(lobby)
	add_cyl(lobby, 7.0, 7.0, 0.3, Vector3(0, -0.9, 0), Color(0.1, 0.12, 0.2))
	add_cyl(lobby, 3.6, 3.6, 0.6, Vector3(0, -0.3, 0), Color(0.18, 0.2, 0.3))
	var rm := MeshInstance3D.new()
	var tr := TorusMesh.new()
	tr.inner_radius = 3.4
	tr.outer_radius = 3.75
	tr.rings = 40
	tr.ring_segments = 6
	rm.mesh = tr
	rm.material_override = mat(Color(0.2, 0.8, 1.0), 2.5)
	rm.position = Vector3(0, 0.03, 0)
	lobby.add_child(rm)
	lobby_glow.append(rm)
	for i in range(6):
		var a := float(i) * TAU / 6.0
		var pp := Vector3(sin(a) * 5.4, 0, cos(a) * 5.4)
		add_cyl(lobby, 0.3, 0.35, 3.2, pp + Vector3(0, 0.6, 0), Color(0.2, 0.22, 0.32))
		var top := add_sphere(lobby, 0.4, pp + Vector3(0, 2.4, 0), Color(0.2, 0.8, 1.0))
		top.material_override = mat(Color(0.2, 0.8, 1.0), 2.5)
		lobby_glow.append(top)
	for i in range(10):
		var a2 := float(i) * TAU / 10.0
		var cube := add_box(lobby, Vector3(0.4, 0.4, 0.4), Vector3(sin(a2) * 7.5, 1.5, cos(a2) * 7.5), Color(0.2, 0.8, 1.0), 2.0)
		lobby_glow.append(cube)
		lobby_items.append({"n": cube, "ph": float(i), "y": 1.0 + float(i % 3) * 0.8})
	var sp := CPUParticles3D.new()
	sp.amount = 36
	sp.lifetime = 3.0
	sp.direction = Vector3(0, 1, 0)
	sp.spread = 20.0
	sp.initial_velocity_min = 0.6
	sp.initial_velocity_max = 1.4
	sp.gravity = Vector3.ZERO
	sp.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	sp.emission_sphere_radius = 4.0
	var sm := SphereMesh.new()
	sm.radius = 0.06
	sm.height = 0.12
	sm.radial_segments = 6
	sm.rings = 3
	sp.mesh = sm
	sp.material_override = mat(Color(1.0, 1.0, 1.0), 2.5)
	sp.position = Vector3(0, 0.2, 0)
	lobby.add_child(sp)
	lobby_light = OmniLight3D.new()
	lobby_light.position = Vector3(0, 3.0, 2.5)
	lobby_light.omni_range = 14.0
	lobby_light.light_energy = 1.5
	lobby.add_child(lobby_light)
	lobby_recolor()


func lobby_recolor() -> void:
	if lobby == null:
		return
	var c: Color = SKINS[equipped]["ring"]
	for g in lobby_glow:
		var m := g.material_override as StandardMaterial3D
		m.albedo_color = c
		m.emission = c
	lobby_light.light_color = c


func animate_lobby(delta: float) -> void:
	lobby_ang += delta * 0.3
	lobby_light.light_energy = 1.5 + sin(run_time * 2.0) * 0.5
	for it in lobby_items:
		var n: Node3D = it["n"]
		n.position.y = float(it["y"]) + sin(run_time * 1.2 + float(it["ph"])) * 0.4
		n.rotate_y(delta)
	player.position = LOBBY + Vector3(0, 0.15 + sin(run_time * 2.0) * 0.05, 0)
	player.rotation.y = sin(run_time * 0.8) * 0.2


func lobby_camera(delta: float) -> void:
	var want := LOBBY + Vector3(sin(lobby_ang) * 5.4, 2.3, cos(lobby_ang) * 5.4)
	cam.position = cam.position.lerp(want, minf(1.0, delta * 6.0))
	cam.look_at(LOBBY + Vector3(0, 1.0, 0))
	cam.fov = lerpf(cam.fov, 52.0, minf(1.0, delta * 4.0))


func start_game() -> void:
	get_tree().paused = false
	paused = false
	pause_btn.text = "II"
	update_streak()
	state = 1
	mode_run = cur_mode
	mode_score = -1
	reset_game()
	if mode_run == 1:
		mode_room = "R-%04d" % rng.randi_range(1000, 9999)
		setup_race()
		freeze_t = 3.4
	elif mode_run == 2:
		mode_room = "R-%04d" % rng.randi_range(1000, 9999)
		setup_arena()
		freeze_t = 3.4
	hud_msg.text = ""
	run_time = 0.0
	play_sfx("boost", -6.0)
	refresh_hud()


func game_over(why: String, bonus := 0, extra := "") -> void:
	state = 2
	over_t = 0.0
	shake = 1.0
	play_sfx("crash" if bonus == 0 else "coin")
	var sc := int(dist)
	wallet += coins + bonus
	total_dist += dist
	var tag := ""
	if mode_run == 0 or mode_run == 3:
		if sc > int(best_map[cur_map]):
			best_map[cur_map] = sc
			tag = "  NEW BEST!"
		if sc > best:
			best = sc
	var score := mode_score
	if score < 0:
		score = coins if mode_run == 4 else sc
	if mode_run != 0 and score > int(best_mode[mode_run]):
		best_mode[mode_run] = score
	var unl := check_milestones()
	run_end_hooks(bonus)
	save_settings()
	mode_score = -1
	hud_msg.text = "%s\n%d m%s\nCoins +%d (total %d)   Smashed %d   Best combo x%d\nBest on this map %d m   Overall %d m\n%s%s" % [why, sc, tag, coins + bonus, wallet, smashed, best_combo, int(best_map[cur_map]), best, extra, unl]
	refresh_hud()


func run_end_hooks(bonus: int) -> void:
	roll_missions()
	runs_total += 1
	var won := bonus > 0 and (mode_run == 1 or mode_run == 2)
	if won:
		wins_total += 1
		mission_add("w_wins", 1)
	mission_add("d_dist", int(dist))
	mission_add("w_dist", int(dist))
	mission_add("d_smash", smashed)
	mission_add("d_coin", coins)
	mission_add("d_runs", 1)
	mission_add("w_runs", 1)
	var xp := int(dist / 20.0) + smashed * 2 + coins + (20 if won else 0)
	add_pass_xp(xp)
	api.track("run_end", {"mode": mode_run, "map": cur_map, "dist": int(dist)})
	api.cloud_save({"wallet": wallet, "dia": dia, "xp": pass_xp})
	api.leaderboard(cur_map, mode_run)


func on_tap() -> void:
	if cur_modal != null or paused:
		return
	if state == 0:
		return
	elif state == 2 and over_t > 0.7:
		start_game()
	elif state == 1:
		do_hop()


func do_hop() -> void:
	if state != 1 or mode_run == 2 or freeze_t > 0.0:
		return
	if py <= 0.1 or coyote > 0.0:
		vy = 10.0
		coyote = 0.0
		play_sfx("land", -10.0)
	else:
		jump_buf = 0.15


func do_slam() -> void:
	if state != 1 or mode_run == 2 or freeze_t > 0.0:
		return
	if py > 0.3:
		vy = -30.0
		slam = true
	else:
		slide_t = 0.5
		speed = minf(speed + 2.0, MAXS[preset])


func do_dash() -> void:
	if state != 1 or freeze_t > 0.0:
		return
	if mode_run == 2:
		arena_dash()
		return
	if dash_e >= 0.35:
		dash_e -= 0.35
		boost_t = maxf(boost_t, 0.9)
		speed = minf(speed + 5.0, MAXS[preset])
		play_sfx("boost", -4.0)
		burst(trail_col)
		shake = maxf(shake, 0.15)


func add_combo(n: int) -> int:
	combo += n
	combo_t = 3.0
	best_combo = maxi(best_combo, combo)
	dash_e = minf(1.0, dash_e + 0.04)
	return clampi(1 + combo / 5, 1, 5)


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
		if touching and state == 0 and cur_modal == null:
			lobby_ang -= event.relative.x * 0.012
		if touching and state == 1 and cur_modal == null:
			touch_moved += event.relative.length()
			if mode_run == 2:
				arena_in += event.relative * 0.07
			u_target += event.relative.x * DRAGK[preset]
			if gesture_cd <= 0.0:
				if event.relative.y < -28.0:
					do_hop()
					gesture_cd = 0.3
					touch_moved = 100.0
				elif event.relative.y > 30.0:
					do_slam()
					gesture_cd = 0.3
					touch_moved = 100.0
	elif event is InputEventKey:
		if event.pressed and not event.echo:
			var k: int = event.keycode
			if k == KEY_UP or k == KEY_W:
				if state == 1:
					do_hop()
				else:
					on_tap()
			elif k == KEY_DOWN or k == KEY_S:
				do_slam()
			elif k == KEY_SHIFT or k == KEY_SPACE:
				if state == 1:
					do_dash()
				else:
					on_tap()
			elif k == KEY_ENTER or k == KEY_KP_ENTER:
				if state != 1 and cur_modal == null:
					start_game()
			elif k == KEY_ESCAPE or k == KEY_P:
				toggle_pause()


# ---------------------------------------------------------------- loop
func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	gesture_cd = maxf(0.0, gesture_cd - delta)
	if ui_open != "" and run_time > 0.3 and not autotest:
		var which := ui_open
		ui_open = ""
		if which == "settings":
			open_settings()
		elif which == "maps":
			open_maps()
		elif which == "skins":
			open_skins()
		elif which == "streak":
			update_streak()
			open_streak()
		elif which == "board":
			open_board()
		elif which == "board2":
			lb_tab = 1
			open_board()
		elif which == "pass":
			pass_xp = 1250
			pass_prem = true
			dia = 600
			open_pass()
		elif which == "store":
			dia = 120
			open_store()
		elif which == "streak2":
			lost_streak = 6
			dia = 90
			open_streak()
		elif which == "over":
			game_over("CRASH!")
		elif which == "pause":
			start_game()
			toggle_pause()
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
	if freeze_t > 0.0:
		freeze_t -= delta
		hud_banner.text = "GO!" if freeze_t < 0.4 else str(int(ceil(freeze_t - 0.4)))
		banner_t = 1.0
		if mode_run == 2:
			update_arena_visuals(delta)
		return
	if mode_run == 2:
		update_arena(delta)
		return
	var pz := player.position.z
	var idx := idx_of(pz)
	zone = zone_of(idx)
	if zone != last_zone:
		last_zone = zone
		set_zone_look(zone, 1.0)
		banner_t = 3.0
		hud_banner.text = NAMES[zone]
		petals.emitting = true
	boost_t = maxf(0.0, boost_t - delta)
	combo_t -= delta
	if combo_t <= 0.0 and combo > 0:
		combo = 0
	dash_e = minf(1.0, dash_e + 0.1 * delta)
	jump_buf = maxf(0.0, jump_buf - delta)
	coyote = maxf(0.0, coyote - delta)
	slide_t = maxf(0.0, slide_t - delta)
	var base: float = (24.0 + minf(dist * 0.004, 16.0)) * PM[preset] * (1.25 if cur_map == 7 else 1.0) * (1.0 + minf(mode_t * 0.004, 0.4) if mode_run == 3 else 1.0)
	var slope := (hgt(pz - 1.0) - hgt(pz + 1.0)) / 2.0
	speed += slope * GRAVITY * 0.9 * delta
	speed += (base - speed) * 0.35 * delta
	if boost_t > 0.0:
		speed += 40.0 * PM[preset] * delta
	speed = clampf(speed, 12.0, MAXS[preset])
	player.position.z -= speed * delta
	dist += speed * delta
	var lim := 5.8 if is_tunnel(idx) else (9.0 if zone == 1 else 7.5)
	if cur_map == 7:
		lim = minf(lim, 4.5)
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		u_target -= STEER[preset] * delta
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		u_target += STEER[preset] * delta
	if pad_dir != 0:
		u_target += float(pad_dir) * STEER[preset] * delta
	if tilt_on:
		var ac := Input.get_accelerometer()
		var tl := clampf(-ac.x / 5.0, -1.0, 1.0)
		if absf(tl) > 0.12:
			u_target += tl * STEER[preset] * delta
	u_target = clampf(u_target, -lim, lim)
	var resp: float = RESP[preset]
	if cur_map == 5:
		resp *= 0.45
	if py > 0.05:
		resp *= 0.85
	u = lerpf(u, u_target, minf(1.0, delta * resp))
	var was_air := py > 0.05
	vy -= GRAVITY * delta
	py += vy * delta
	if py <= 0.0:
		if was_air:
			if slam:
				slam = false
				shake = maxf(shake, 0.6)
				burst(trail_col)
				play_sfx("smash", -4.0)
				speed = minf(speed + 3.0, MAXS[preset])
			elif vy < -9.0:
				shake = maxf(shake, 0.35)
				play_sfx("land", -4.0)
		py = 0.0
		vy = 0.0
		if jump_buf > 0.0:
			jump_buf = 0.0
			vy = 10.0
			py = 0.02
	if py <= 0.05:
		coyote = 0.1
	mode_t += delta
	if cur_map == 7 or cur_map == 5 or mode_run == 3:
		strike_t -= delta
		if strike_t <= 0.0:
			if mode_run == 3:
				strike_t = maxf(0.45, 1.5 - mode_t * 0.012)
			else:
				strike_t = rng.randf_range(0.9, 1.7) if cur_map == 7 else rng.randf_range(2.0, 3.2)
			spawn_strike(cur_map == 7 or mode_run == 3, lim)
	if mode_run == 3:
		var wv := int(mode_t / 15.0)
		if wv != last_wave:
			last_wave = wv
			hud_banner.text = "WAVE %d" % (wv + 1)
			banner_t = 2.5
		if int(mode_t) % 15 == 14 and boost_t <= 0.0:
			boost_t = 1.4
	if mode_run == 4 and mode_t >= 60.0:
		mode_score = coins
		game_over("TIME UP!")
		return
	update_strikes(delta)
	if state != 1:
		return
	if mode_run == 1:
		update_bots(delta)
		if state != 1:
			return
	extend_track()
	cull()
	carve_wheat()
	check_water(idx, pz)
	check_hits()
	update_player_xform(delta)
	fx.emitting = py < 0.1
	var fm := fx.material_override as StandardMaterial3D
	fm.albedo_color = Color(0.55, 0.38, 0.2) if zone == 1 else trail_col
	hud_dist.text = "%d m" % int(dist)
	hud_coin.text = "Coins %d" % coins
	hud_speed.text = "%d km/h" % int(speed * 3.6)
	speed_bar.max_value = MAXS[preset]
	speed_bar.value = speed
	energy_bar.value = dash_e
	if mode_run == 3:
		hud_mode.text = "Wave %d   %ds" % [last_wave + 1, int(mode_t)]
	elif mode_run == 4:
		hud_mode.text = "Time %d   Coins %d" % [maxi(0, 60 - int(mode_t)), coins]
	if combo >= 2:
		hud_combo.text = "COMBO x%d  (%d)" % [clampi(1 + combo / 5, 1, 5), combo]
	else:
		hud_combo.text = ""
	boost_fx.emitting = boost_t > 0.0
	var wet := zone != 1 or is_tunnel(idx)
	if wet and was_air and py <= 0.0:
		burst(trail_col)
	if not was_air and py > 0.05 and wet:
		burst(trail_col)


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
	rig.scale = Vector3(1.0, 0.7 if slide_t > 0.0 else 1.0, 1.0)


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
		animate_lobby(delta)


func update_camera(delta: float) -> void:
	if state == 0:
		lobby_camera(delta)
		return
	if mode_run == 2:
		arena_camera(delta)
		return
	var pz := player.position.z
	var k := minf(1.0, delta * 7.0)
	var bz := pz + 9.5
	var want := Vector3(curve(bz) + u * 0.75, hgt(bz) + 4.6 + py * 0.5, bz)
	cam.position = cam.position.lerp(want, k)
	if shake > 0.0:
		cam.position += Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), 0) * shake * 0.35 * SHK[preset]
	var az := pz - 14.0 - speed * 0.2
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
		if cur_map == 7 and mode_run != 4:
			var gr := rng.randf()
			if gr < 0.16:
				add_obstacle(ch, 4, 0.0, z)
				continue
			elif gr < 0.26:
				add_obstacle(ch, 5, rng.randf_range(-3.0, 3.0), z)
				continue
		if mode_run == 4:
			var fr := rng.randf()
			var fu := rng.randf_range(-4.0, 4.0)
			if fr < 0.6:
				for ci in range(7):
					add_obstacle(ch, 3, fu + sin(float(ci) * 0.6) * 1.4, z - float(ci) * 1.6)
			elif fr < 0.8:
				add_obstacle(ch, 2, fu, z)
			else:
				add_obstacle(ch, 0, fu, z)
			continue
		var roll := rng.randf()
		var uu := rng.randf_range(-5.0, 5.0)
		if cur_map == 7:
			uu = rng.randf_range(-3.6, 3.6)
		if roll < (0.3 if cur_map == 7 else 0.14):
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
	elif zn != 1:
		xs = [-45.0, -12.0, -8.0, -6.5, 6.5, 8.0, 12.0, 45.0]
		hs = [0.3, 0.3, 0.3, -0.2, -0.2, 0.3, 0.3, 0.3]
		cols = map_cols(zn)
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
					col = tun_cols()[(int(floor(zz / 2.0)) + int(floor(xx / 2.0))) % 2]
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
	if zn != 1 and not tun:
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
			var col: Color = tun_cols()[(r + s) % 2]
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


func map_cols(zn: int) -> Array:
	if zn == 4:
		return [Color(0.08, 0.04, 0.18), Color(0.15, 0.08, 0.3), Color(0.1, 0.9, 0.95), Color(0.9, 0.1, 0.8), Color(0.9, 0.1, 0.8), Color(0.1, 0.9, 0.95), Color(0.15, 0.08, 0.3), Color(0.08, 0.04, 0.18)]
	if zn == 5:
		return [Color(0.88, 0.95, 1.0), Color(0.72, 0.86, 0.98), Color(0.55, 0.72, 0.9), Color(0.5, 0.8, 1.0), Color(0.5, 0.8, 1.0), Color(0.55, 0.72, 0.9), Color(0.72, 0.86, 0.98), Color(0.88, 0.95, 1.0)]
	if zn == 6:
		return [Color(0.7, 0.78, 0.9), Color(0.65, 0.74, 0.88), Color(0.8, 0.62, 0.3), Color(0.35, 0.6, 0.9), Color(0.35, 0.6, 0.9), Color(0.8, 0.62, 0.3), Color(0.65, 0.74, 0.88), Color(0.7, 0.78, 0.9)]
	if zn == 7:
		return [Color(0.1, 0.08, 0.08), Color(0.2, 0.12, 0.1), Color(0.55, 0.18, 0.05), Color(0.9, 0.25, 0.05), Color(0.9, 0.25, 0.05), Color(0.55, 0.18, 0.05), Color(0.2, 0.12, 0.1), Color(0.1, 0.08, 0.08)]
	if zn == 2:
		return [Color(0.85, 0.5, 0.32), Color(0.9, 0.58, 0.36), Color(0.95, 0.75, 0.5), Color(0.1, 0.72, 0.85), Color(0.1, 0.72, 0.85), Color(0.95, 0.75, 0.5), Color(0.9, 0.58, 0.36), Color(0.85, 0.5, 0.32)]
	if zn == 3:
		return [Color(0.1, 0.28, 0.25), Color(0.14, 0.34, 0.3), Color(0.4, 0.4, 0.5), Color(0.25, 0.2, 0.7), Color(0.25, 0.2, 0.7), Color(0.4, 0.4, 0.5), Color(0.14, 0.34, 0.3), Color(0.1, 0.28, 0.25)]
	return [Color(0.45, 0.78, 0.4), Color(0.5, 0.82, 0.45), Color(0.75, 0.72, 0.65), Color(0.15, 0.55, 0.95), Color(0.15, 0.55, 0.95), Color(0.75, 0.72, 0.65), Color(0.5, 0.82, 0.45), Color(0.45, 0.78, 0.4)]


func tun_cols() -> Array:
	if cur_map == 4:
		return [Color(0.9, 0.1, 0.8), Color(0.1, 0.9, 0.95)]
	if cur_map == 5:
		return [Color(0.6, 0.85, 1.0), Color(0.9, 0.97, 1.0)]
	if cur_map == 6:
		return [Color(0.95, 0.9, 0.6), Color(0.7, 0.85, 1.0)]
	if cur_map == 7:
		return [Color(0.9, 0.25, 0.05), Color(0.25, 0.1, 0.08)]
	if cur_map == 2:
		return [Color(0.95, 0.5, 0.3), Color(0.2, 0.8, 0.85)]
	if cur_map == 3:
		return [Color(0.3, 0.25, 0.8), Color(0.2, 0.7, 0.8)]
	return [Color(0.2, 0.6, 1.0), Color(0.35, 0.75, 1.0)]


func decorate(ch: Node3D, idx: int, zn: int, z0: float, _z1: float) -> void:
	if zn >= 2:
		decorate_wild(ch, idx, zn, z0)
		return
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
		elif cur_map == 2:
			variety = 5 if rng.randf() < 0.5 else 0
		elif cur_map == 3:
			variety = 6 if rng.randf() < 0.5 else 0
		elif cur_map >= 4:
			variety = 7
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
		elif variety == 7:
			var bc: Color = [Color(0.1, 1.0, 1.0), Color(0.6, 0.85, 1.0), Color(0.95, 0.8, 0.3), Color(1.0, 0.4, 0.1)][cur_map - 4]
			add_box(n, Vector3(1.5, 1.5, 1.5), Vector3(0, 0.75, 0), Color(0.15, 0.15, 0.25))
			add_box(n, Vector3(1.1, 1.1, 1.6), Vector3(0, 0.75, 0), bc, 1.8)
			o["w"] = 0.9
			o["c"] = bc
		elif variety == 5:
			var lg := add_cyl(n, 0.7, 0.7, 4.0, Vector3(0, 0.7, 0), Color(0.5, 0.32, 0.18))
			lg.rotation.z = PI / 2.0
			o["w"] = 2.1
			o["c"] = Color(0.5, 0.32, 0.18)
		elif variety == 6:
			add_box(n, Vector3(1.5, 1.5, 1.5), Vector3(0, 0.75, 0), Color(0.55, 0.15, 0.2))
			add_box(n, Vector3(1.0, 1.0, 1.55), Vector3(0, 0.75, 0), Color(1.0, 0.7, 0.3), 1.6)
			o["w"] = 0.9
			o["c"] = Color(1.0, 0.6, 0.3)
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
		if cur_map == 2:
			add_sphere(n, 1.5, Vector3(0, 1.3, 0), Color(0.55, 0.38, 0.3), Vector3(1.1, 0.9, 1.0))
			add_sphere(n, 0.9, Vector3(0.8, 0.8, 0.5), Color(0.62, 0.44, 0.34))
		elif cur_map == 3:
			add_box(n, Vector3(1.6, 4.0, 1.6), Vector3(0, 2.0, 0), Color(0.3, 0.3, 0.38))
			add_box(n, Vector3(1.9, 0.4, 1.9), Vector3(0, 4.1, 0), Color(0.2, 0.2, 0.28))
			add_box(n, Vector3(0.8, 0.5, 0.8), Vector3(0, 4.5, 0), Color(0.4, 1.0, 0.9), 2.0)
		elif cur_map == 4:
			add_box(n, Vector3(0.5, 3.0, 0.5), Vector3(-1.4, 1.5, 0), Color(0.1, 0.1, 0.2))
			add_box(n, Vector3(0.5, 3.0, 0.5), Vector3(1.4, 1.5, 0), Color(0.1, 0.1, 0.2))
			glow_box(n, Vector3(2.8, 0.25, 0.25), Vector3(0, 1.3, 0), Color(1.0, 0.1, 0.3))
			glow_box(n, Vector3(2.8, 0.25, 0.25), Vector3(0, 2.2, 0), Color(1.0, 0.1, 0.3))
		elif cur_map == 5:
			var lp := add_cyl(n, 1.7, 1.7, 0.4, Vector3(0, 0.2, 0), Color(1.0, 0.35, 0.05))
			lp.material_override = mat(Color(1.0, 0.4, 0.05), 2.4)
			add_sphere(n, 0.9, Vector3(1.4, 0.7, 0), Color(0.2, 0.15, 0.15))
		elif cur_map == 6:
			add_box(n, Vector3(1.6, 4.5, 1.6), Vector3(0, 2.25, 0), Color(0.92, 0.9, 0.85))
			add_box(n, Vector3(2.0, 0.5, 2.0), Vector3(0, 4.7, 0), Color(0.95, 0.8, 0.3))
		elif cur_map == 7:
			add_cyl(n, 1.3, 0.0, 4.5, Vector3(0, 2.2, 0), Color(0.12, 0.1, 0.11))
			var core := add_cyl(n, 0.5, 0.0, 2.0, Vector3(0, 1.0, 0.0), Color(1.0, 0.4, 0.05))
			core.material_override = mat(Color(1.0, 0.4, 0.05), 2.5)
		elif cur_map == 0:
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
	elif kind == 4:
		add_box(n, Vector3(24.0, 0.2, 7.0), Vector3(0, 0.6, 0), Color(0.02, 0.0, 0.0))
		glow_box(n, Vector3(24.0, 0.3, 0.3), Vector3(0, 0.75, 3.4), Color(1.0, 0.2, 0.05))
		glow_box(n, Vector3(24.0, 0.3, 0.3), Vector3(0, 0.75, -3.4), Color(1.0, 0.2, 0.05))
		for gi in range(5):
			glow_box(n, Vector3(0.4, 0.1, 5.5), Vector3(-8.0 + float(gi) * 4.0, 0.72, 0), Color(0.5, 0.05, 0.02))
		o["w"] = 12.0
		o["d"] = 3.5
	elif kind == 5:
		glow_box(n, Vector3(2.6, 0.12, 3.0), Vector3(0, 0.16, 0), Color(0.2, 1.0, 0.4))
		glow_box(n, Vector3(1.4, 0.14, 0.4), Vector3(0, 0.2, 0.6), Color(1.0, 1.0, 1.0))
		glow_box(n, Vector3(1.4, 0.14, 0.4), Vector3(0, 0.2, -0.4), Color(1.0, 1.0, 1.0))
		o["w"] = 1.5
		o["d"] = 1.5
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
			add_combo(1)
			speed *= 0.96
			shake = maxf(shake, 0.5)
			play_sfx("smash")
			burst(Color(0.8, 0.6, 0.35))
			Input.vibrate_handheld(30)
		elif k == 1:
			if py > 3.2:
				continue
			if mode_run == 1:
				o["used"] = true
				smash(o)
				speed *= 0.45
				shake = maxf(shake, 0.6)
				play_sfx("crash", -6.0)
				continue
			if god:
				continue
			game_over("CRASH!")
			return
		elif k == 4:
			if py > 0.45 or god:
				continue
			if mode_run == 1:
				o["used"] = true
				speed *= 0.5
				shake = maxf(shake, 0.6)
				continue
			game_over("FELL INTO THE VOID!")
			return
		elif k == 5:
			o["used"] = true
			boost_t = maxf(boost_t, 1.2)
			speed = minf(speed * 1.15, MAXS[preset])
			burst(Color(0.3, 1.0, 0.5))
			shake = maxf(shake, 0.2)
			play_sfx("boost", -4.0)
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
			coins += add_combo(1) * (2 if mode_run == 4 else 1)
			play_sfx("coin", -6.0)


func rock_tower(ch: Node3D, p: Vector3, h: float, c1: Color, c2: Color, c3: Color) -> void:
	add_box(ch, Vector3(9.0, h * 0.5, 9.0), p + Vector3(0, h * 0.25, 0), c1)
	add_box(ch, Vector3(8.0, h * 0.35, 8.0), p + Vector3(0, h * 0.5 + h * 0.175, 0), c2)
	add_box(ch, Vector3(7.0, h * 0.2, 7.0), p + Vector3(0, h * 0.85 + h * 0.1, 0), c3)


func make_waterfall(ch: Node3D, p: Vector3, rock: Color) -> void:
	add_box(ch, Vector3(8.0, 18.0, 6.0), p + Vector3(0, 9.0, 0), rock)
	var f := add_box(ch, Vector3(3.2, 17.0, 0.5), p + Vector3(0, 8.6, 3.2), Color(0.6, 0.9, 1.0), 0.3)
	f.material_override = water_mat()
	add_box(ch, Vector3(6.5, 0.4, 5.0), p + Vector3(0, 0.3, 4.5), Color(0.9, 0.98, 1.0), 0.6)


func decorate_wild(ch: Node3D, idx: int, zn: int, z0: float) -> void:
	if zn >= 4:
		decorate_new(ch, idx, zn, z0)
		return
	if zn == 2:
		for i in range(3):
			var z := z0 - 6.0 - float(i) * 13.0
			for sd in [-1.0, 1.0]:
				var h := rng.randf_range(10.0, 22.0)
				var uu: float = float(sd) * rng.randf_range(17.0, 24.0)
				rock_tower(ch, wpos(uu, z, 0.0), h, Color(0.78, 0.36, 0.22), Color(0.92, 0.55, 0.3), Color(0.98, 0.75, 0.4))
		for i in range(2):
			var z2 := z0 - 10.0 - float(i) * 18.0
			var sd2 := 1.0 if (idx + i) % 2 == 0 else -1.0
			var cp := wpos(sd2 * rng.randf_range(10.0, 13.0), z2, 0.0)
			add_cyl(ch, 0.4, 0.4, 3.0, cp + Vector3(0, 1.5, 0), Color(0.2, 0.55, 0.25))
			var arm := add_cyl(ch, 0.25, 0.25, 1.2, cp + Vector3(0.7, 2.0, 0), Color(0.2, 0.55, 0.25))
			arm.rotation.z = 0.0
		if idx % 3 == 1:
			var sdw := 1.0 if idx % 2 == 0 else -1.0
			make_waterfall(ch, wpos(sdw * 20.0, z0 - 20.0, 0.0), Color(0.62, 0.3, 0.2))
		for i in range(3):
			var cz := z0 - rng.randf_range(0.0, 40.0)
			var c := add_sphere(ch, 5.0, Vector3(curve(cz) + rng.randf_range(-60, 60), 40.0 + rng.randf_range(0, 20), cz), Color(1.0, 0.7, 0.55), Vector3(2.2, 0.6, 1.0))
			c.material_override = mat(Color(1.0, 0.65, 0.5), 0.5)
			drifters.append({"n": c, "x": c.position.x, "ph": rng.randf() * 6.0})
	else:
		if idx % 3 == 0:
			var gz := z0 - 20.0
			var gc := curve(gz)
			var gy := hgt(gz)
			for sx in [-9.5, 9.5]:
				add_cyl(ch, 0.7, 0.7, 10.0, Vector3(gc + float(sx), gy + 5.0, gz), Color(0.75, 0.15, 0.15))
			add_box(ch, Vector3(26.0, 0.9, 1.4), Vector3(gc, gy + 10.2, gz), Color(0.75, 0.15, 0.15))
			add_box(ch, Vector3(22.0, 0.5, 1.1), Vector3(gc, gy + 8.6, gz), Color(1.0, 0.75, 0.3), 0.6)
			add_sphere(ch, 0.5, Vector3(gc, gy + 7.6, gz), Color(1.0, 0.7, 0.3)).material_override = mat(Color(1.0, 0.7, 0.3), 2.0)
		for i in range(3):
			var z := z0 - 5.0 - float(i) * 12.0
			var sd := 1.0 if i % 2 == 0 else -1.0
			var lp := wpos(sd * 9.5, z, 0.0)
			add_box(ch, Vector3(0.9, 1.6, 0.9), lp + Vector3(0, 0.8, 0), Color(0.45, 0.45, 0.52))
			add_box(ch, Vector3(1.3, 0.3, 1.3), lp + Vector3(0, 1.8, 0), Color(0.35, 0.35, 0.42))
			add_box(ch, Vector3(0.7, 0.7, 0.7), lp + Vector3(0, 2.3, 0), Color(1.0, 0.7, 0.3), 2.0)
		for i in range(7):
			var fz := z0 - rng.randf_range(0.0, 40.0)
			var fl := add_sphere(ch, 0.3, Vector3(curve(fz) + rng.randf_range(-13.0, 13.0), hgt(fz) + rng.randf_range(2.5, 9.0), fz), Color(1.0, 0.75, 0.35))
			fl.material_override = mat(Color(1.0, 0.75, 0.35), 2.5)
			drifters.append({"n": fl, "x": fl.position.x, "ph": rng.randf() * 6.0})
		if idx % 4 == 2:
			var pz2 := z0 - 22.0
			var pp := wpos(21.0, pz2, 0.0)
			for k in range(3):
				var w := 7.0 - float(k) * 1.6
				add_box(ch, Vector3(w, 3.0, w), pp + Vector3(0, 1.5 + float(k) * 3.6, 0), Color(0.55, 0.2, 0.2))
				add_box(ch, Vector3(w + 2.2, 0.5, w + 2.2), pp + Vector3(0, 3.2 + float(k) * 3.6, 0), Color(0.2, 0.15, 0.22))
				add_box(ch, Vector3(w * 0.5, 1.2, 0.1), pp + Vector3(0, 1.6 + float(k) * 3.6, w * 0.5 + 0.05), Color(1.0, 0.75, 0.3), 1.5)
		if idx % 3 == 1:
			var sdw := -1.0 if idx % 2 == 0 else 1.0
			make_waterfall(ch, wpos(sdw * 21.0, z0 - 15.0, 0.0), Color(0.18, 0.22, 0.3))
		for i in range(4):
			var tz := z0 - rng.randf_range(0.0, 40.0)
			var tsd := 1.0 if rng.randf() < 0.5 else -1.0
			var tp := wpos(tsd * rng.randf_range(12.0, 18.0), tz, 0.0)
			add_cyl(ch, 0.3, 0.3, 1.5, tp + Vector3(0, 0.75, 0), Color(0.3, 0.2, 0.15))
			add_cyl(ch, 1.9, 0.0, 6.0, tp + Vector3(0, 4.0, 0), Color(0.08, 0.3, 0.28))


func glow_box(ch: Node3D, size: Vector3, p: Vector3, c: Color) -> void:
	add_box(ch, size, p, c, 2.5)


func decorate_new(ch: Node3D, idx: int, zn: int, z0: float) -> void:
	if zn == 4:
		for i in range(4):
			var z := z0 - 4.0 - float(i) * 10.0
			for sd in [-1.0, 1.0]:
				var h := rng.randf_range(10.0, 26.0)
				var pp := wpos(float(sd) * rng.randf_range(15.0, 22.0), z, 0.0)
				add_box(ch, Vector3(3.0, h, 3.0), pp + Vector3(0, h * 0.5, 0), Color(0.1, 0.08, 0.22))
				var neon := Color(0.1, 1.0, 1.0) if (i + idx) % 2 == 0 else Color(1.0, 0.2, 0.8)
				glow_box(ch, Vector3(0.3, h, 0.3), pp + Vector3(1.6 * float(sd) * -1.0, h * 0.5, 0), neon)
				glow_box(ch, Vector3(3.1, 0.3, 3.1), pp + Vector3(0, h * 0.6, 0), neon)
		if idx % 2 == 0:
			var gz := z0 - 20.0
			var gc := curve(gz)
			var gy := hgt(gz)
			for sx in [-9.0, 9.0]:
				glow_box(ch, Vector3(0.7, 9.0, 0.7), Vector3(gc + float(sx), gy + 4.5, gz), Color(0.1, 1.0, 1.0))
			glow_box(ch, Vector3(19.0, 0.6, 0.6), Vector3(gc, gy + 9.0, gz), Color(1.0, 0.2, 0.8))
			glow_box(ch, Vector3(17.0, 0.2, 0.2), Vector3(gc, gy + 7.5, gz), Color(0.1, 1.0, 1.0))
		for i in range(6):
			var fz := z0 - rng.randf_range(0.0, 40.0)
			var fc := Color(0.1, 1.0, 1.0) if i % 2 == 0 else Color(1.0, 0.2, 0.8)
			var cube := add_box(ch, Vector3(0.9, 0.9, 0.9), Vector3(curve(fz) + rng.randf_range(-14.0, 14.0), hgt(fz) + rng.randf_range(3.0, 10.0), fz), fc, 2.0)
			drifters.append({"n": cube, "x": cube.position.x, "ph": rng.randf() * 6.0})
	elif zn == 5:
		for i in range(3):
			var z := z0 - 5.0 - float(i) * 13.0
			for sd in [-1.0, 1.0]:
				var pp := wpos(float(sd) * rng.randf_range(15.0, 24.0), z, 0.0)
				var h := rng.randf_range(8.0, 20.0)
				add_cyl(ch, 3.5, 0.0, h, pp + Vector3(0, h * 0.5, 0), Color(0.75, 0.9, 1.0))
				add_cyl(ch, 1.5, 0.0, h * 0.6, pp + Vector3(3.0, h * 0.3, 1.0), Color(0.6, 0.85, 1.0))
		for i in range(3):
			var lz := z0 - 6.0 - float(i) * 12.0
			var lsd := 1.0 if (i + idx) % 2 == 0 else -1.0
			var lp := wpos(lsd * rng.randf_range(10.0, 13.0), lz, 0.0)
			var pool := add_cyl(ch, 2.6, 2.6, 0.2, lp + Vector3(0, 0.1, 0), Color(1.0, 0.35, 0.05))
			pool.material_override = mat(Color(1.0, 0.4, 0.05), 2.2)
			add_sphere(ch, 1.2, lp + Vector3(3.2, 0.6, 0.5), Color(0.2, 0.15, 0.15), Vector3(1.0, 0.7, 1.0))
		for i in range(3):
			var cz := z0 - rng.randf_range(2.0, 38.0)
			var cp := wpos(rng.randf_range(-12.0, 12.0) + 12.0 * (1.0 if i % 2 == 0 else -1.0), cz, 0.0)
			var cr := add_cyl(ch, 0.5, 0.0, 2.4, cp + Vector3(0, 1.2, 0), Color(0.5, 0.95, 1.0))
			cr.material_override = mat(Color(0.5, 0.95, 1.0), 1.5)
	elif zn == 6:
		for i in range(3):
			var z := z0 - 5.0 - float(i) * 13.0
			for sd in [-1.0, 1.0]:
				var pp := wpos(float(sd) * rng.randf_range(14.0, 22.0), z, rng.randf_range(-2.0, 8.0))
				add_box(ch, Vector3(9.0, 1.5, 9.0), pp, Color(0.85, 0.82, 0.78))
				add_box(ch, Vector3(1.0, 6.0, 1.0), pp + Vector3(-3, 3.7, -3), Color(0.9, 0.88, 0.8))
				add_box(ch, Vector3(1.0, 6.0, 1.0), pp + Vector3(3, 3.7, 3), Color(0.9, 0.88, 0.8))
				add_box(ch, Vector3(8.0, 0.6, 8.0), pp + Vector3(0, 7.0, 0), Color(0.85, 0.35, 0.3))
		if idx % 2 == 0:
			var gz := z0 - 18.0
			var gc := curve(gz)
			var gy := hgt(gz)
			for sx in [-8.5, 8.5]:
				add_box(ch, Vector3(1.2, 9.0, 1.2), Vector3(gc + float(sx), gy + 4.5, gz), Color(0.92, 0.9, 0.85))
			add_box(ch, Vector3(20.0, 1.0, 1.6), Vector3(gc, gy + 9.4, gz), Color(0.95, 0.8, 0.3))
		for i in range(7):
			var cz := z0 - rng.randf_range(0.0, 40.0)
			var cl := add_sphere(ch, rng.randf_range(3.0, 6.0), Vector3(curve(cz) + rng.randf_range(-40.0, 40.0), hgt(cz) + rng.randf_range(-12.0, 14.0), cz), Color(1.0, 1.0, 1.0), Vector3(1.8, 0.6, 1.0))
			cl.material_override = mat(Color(1.0, 1.0, 1.0), 0.4)
			drifters.append({"n": cl, "x": cl.position.x, "ph": rng.randf() * 6.0})
	else:
		for i in range(4):
			var z := z0 - 4.0 - float(i) * 10.0
			for sd in [-1.0, 1.0]:
				var pp := wpos(float(sd) * rng.randf_range(14.0, 24.0), z, 0.0)
				var h := rng.randf_range(6.0, 18.0)
				add_cyl(ch, 2.5, 0.0, h, pp + Vector3(0, h * 0.5, 0), Color(0.12, 0.1, 0.11))
				var ember := add_cyl(ch, 0.5, 0.0, h * 0.4, pp + Vector3(0, h * 0.2, 0), Color(1.0, 0.4, 0.05))
				ember.material_override = mat(Color(1.0, 0.4, 0.05), 2.0)
		var moon := add_sphere(ch, 9.0, Vector3(curve(z0 - 20.0) + (60.0 if idx % 2 == 0 else -60.0), 55.0, z0 - 20.0), Color(1.0, 0.3, 0.1))
		moon.material_override = mat(Color(1.0, 0.3, 0.1), 1.5)
		for i in range(8):
			var ez := z0 - rng.randf_range(0.0, 40.0)
			var em := add_sphere(ch, 0.2, Vector3(curve(ez) + rng.randf_range(-14.0, 14.0), hgt(ez) + rng.randf_range(2.0, 12.0), ez), Color(1.0, 0.5, 0.1))
			em.material_override = mat(Color(1.0, 0.5, 0.1), 3.0)
			drifters.append({"n": em, "x": em.position.x, "ph": rng.randf() * 6.0})


# ---------------------------------------------------------------- meteors and geysers (telegraphed)
func clear_strikes() -> void:
	for st in strikes:
		for k in ["ring", "body"]:
			var nd = st[k]
			if nd != null and is_instance_valid(nd):
				nd.queue_free()
	strikes.clear()
	strike_t = 2.0


func spawn_strike(meteor: bool, lim: float) -> void:
	var z := player.position.z - speed * 1.5 - 6.0
	var uu := clampf(u_target + rng.randf_range(-2.8, 2.8), -lim, lim)
	var p := wpos(uu, z, 0.1)
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 1.25
	tm.outer_radius = 1.9
	tm.rings = 24
	tm.ring_segments = 6
	ring.mesh = tm
	ring.material_override = mat(Color(1.0, 1.0, 0.5), 4.0)
	ring.position = p
	add_child(ring)
	var body: Node3D = null
	if meteor:
		body = Node3D.new()
		add_child(body)
		add_sphere(body, 1.1, Vector3.ZERO, Color(0.25, 0.18, 0.15))
		var core := add_sphere(body, 0.8, Vector3(0, 0, 0.4), Color(1.0, 0.5, 0.1))
		core.material_override = mat(Color(1.0, 0.5, 0.1), 2.5)
		body.position = p + Vector3(0, 45, -10)
	strikes.append({"ring": ring, "body": body, "p": p, "t": 0.0, "hit": false, "meteor": meteor, "u": uu, "z": z})


func update_strikes(delta: float) -> void:
	var keep: Array = []
	for st in strikes:
		st["t"] += delta
		var t: float = st["t"]
		var ring: MeshInstance3D = st["ring"]
		var p: Vector3 = st["p"]
		var meteor: bool = st["meteor"]
		if not st["hit"]:
			var f := clampf(t / 1.4, 0.0, 1.0)
			ring.scale = Vector3.ONE * (1.35 - 0.35 * f + 0.08 * sin(t * 20.0))
			if meteor:
				var bd: Node3D = st["body"]
				bd.position = p + Vector3(0, lerpf(45.0, 0.8, f * f), lerpf(-10.0, 0.0, f))
			if t >= 1.4:
				st["hit"] = true
				st["t"] = 0.0
				shake = maxf(shake, 0.9)
				play_sfx("smash", -2.0)
				if meteor:
					var bd2: Node3D = st["body"]
					bd2.visible = false
				else:
					var col := add_cyl(self, 1.0, 0.7, 1.0, p + Vector3(0, 0.5, 0), Color(1.0, 0.5, 0.1))
					col.material_override = mat(Color(1.0, 0.5, 0.1), 2.5)
					st["body"] = col
				for i in range(8):
					var piece := add_box(self, Vector3(0.35, 0.35, 0.35) * rng.randf_range(0.6, 1.5), p + Vector3(0, 0.6, 0), Color(0.35, 0.2, 0.12) if meteor else Color(1.0, 0.5, 0.1), 0.0 if meteor else 2.0)
					var v := Vector3(rng.randf_range(-7, 7), rng.randf_range(5, 12), rng.randf_range(-7, 7))
					debris.append({"n": piece, "v": v, "w": Vector3(rng.randf_range(-8, 8), 0, rng.randf_range(-8, 8)), "life": 1.4})
				var dx := absf(u - float(st["u"]))
				var dz := absf(player.position.z - float(st["z"]))
				var ymax := 1.8 if meteor else 3.5
				if dx < 2.0 and dz < 2.3 and py < ymax and boost_t <= 0.0 and not god:
					clear_strikes()
					game_over("METEOR HIT!" if meteor else "LAVA GEYSER!")
					return
		else:
			ring.scale = Vector3.ONE * (1.0 + t * 7.0)
			if not meteor:
				var cl: MeshInstance3D = st["body"]
				var hh := minf(1.0 + t * 30.0, 9.0)
				cl.scale = Vector3(1.0, hh, 1.0)
				cl.position = p + Vector3(0, hh * 0.5, 0)
			if t > 0.45:
				ring.queue_free()
				if st["body"] != null and is_instance_valid(st["body"]):
					st["body"].queue_free()
				continue
		keep.append(st)
	strikes = keep


# ---------------------------------------------------------------- bots (race)
func bot_rig(skin_i: int) -> Node3D:
	var sk: Dictionary = SKINS[skin_i]
	var n := Node3D.new()
	var ring := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.62
	t.outer_radius = 1.08
	t.rings = 16
	t.ring_segments = 8
	ring.mesh = t
	ring.material_override = mat(sk["ring"], 0.25)
	ring.position = Vector3(0, 0.3, 0)
	n.add_child(ring)
	add_sphere(n, 0.55, Vector3(0, 0.62, 0.05), sk["body"], Vector3(1.0, 0.9, 1.0))
	add_sphere(n, 0.4, Vector3(0, 1.2, -0.1), sk["body"])
	add_sphere(n, 0.2, Vector3(0, 1.1, -0.36), sk["belly"], Vector3(1.0, 0.8, 0.9))
	add_sphere(n, 0.12, Vector3(-0.3, 1.55, 0.0), sk["ear"])
	add_sphere(n, 0.12, Vector3(0.3, 1.55, 0.0), sk["ear"])
	return n


func clear_bots() -> void:
	for b in bots:
		if is_instance_valid(b["n"]):
			b["n"].queue_free()
	bots.clear()
	for e in a_ent:
		if not e["you"] and is_instance_valid(e["n"]):
			e["n"].queue_free()
	a_ent.clear()


func pick_name(used: Array) -> String:
	for k in range(30):
		var nm: String = PLAYER_NAMES[rng.randi_range(0, PLAYER_NAMES.size() - 1)]
		if not used.has(nm):
			used.append(nm)
			return nm
	return "Bot"


func setup_race() -> void:
	race_z0 = player.position.z
	var used: Array = []
	var lanes := [-4.0, 4.0, -2.0]
	for i in range(3):
		var n := bot_rig(rng.randi_range(0, 5))
		add_child(n)
		bots.append({"n": n, "name": pick_name(used), "lane": lanes[i], "u": lanes[i], "dist": 0.0, "sp": 20.0, "skill": 0.93 + rng.randf() * 0.07, "ph": rng.randf() * 6.0, "t": 0.0, "surge": 0.0, "ahead": false})
	hud_mode.text = "Room %s (bots)" % mode_room


func update_bots(delta: float) -> void:
	var base: float = (24.0 + minf(dist * 0.004, 16.0)) * PM[preset]
	var rank := 1
	var slip := false
	for b in bots:
		b["t"] += delta
		b["surge"] = maxf(0.0, float(b["surge"]) - delta)
		if rng.randf() < delta * 0.15:
			b["surge"] = 1.0
		var tgt: float = base * float(b["skill"]) * (1.2 if float(b["surge"]) > 0.0 else 1.0)
		var gap: float = float(b["dist"]) - dist
		if gap > 50.0:
			tgt *= 0.93
		elif gap < -50.0:
			tgt *= 1.08
		b["sp"] = lerpf(float(b["sp"]), tgt, minf(1.0, delta * 1.5))
		b["dist"] += float(b["sp"]) * delta
		var bz: float = race_z0 - float(b["dist"])
		var bu: float = clampf(float(b["lane"]) + sin(float(b["t"]) * 0.8 + float(b["ph"])) * 1.5, -6.0, 6.0)
		b["u"] = bu
		var nd: Node3D = b["n"]
		nd.position = wpos(bu, bz, 0.0)
		nd.rotation.y = atan(dcurve(bz))
		var ahead: float = float(b["dist"]) - dist
		if ahead > 0.0:
			rank += 1
		if ahead > 2.0 and ahead < 16.0 and absf(u - bu) < 2.0:
			slip = true
		var was: bool = b["ahead"]
		if was and ahead <= 0.0:
			boost_t = maxf(boost_t, 0.6)
			hud_banner.text = "OVERTAKE!"
			banner_t = 1.5
		b["ahead"] = ahead > 0.0
	if slip:
		speed = minf(speed + 16.0 * delta, MAXS[preset])
		hud_banner.text = "SLIPSTREAM!"
		banner_t = 0.4
	hud_mode.text = "Place %d/4   %d m to go" % [rank, maxi(0, int(RACE_LEN - dist))]
	if dist >= RACE_LEN:
		var rows: Array = [{"name": "You", "d": RACE_LEN}]
		for b in bots:
			rows.append({"name": b["name"], "d": minf(float(b["dist"]), RACE_LEN)})
		rows.sort_custom(func(a: Dictionary, c: Dictionary) -> bool: return a["d"] > c["d"])
		var place := 1
		for b in bots:
			if float(b["dist"]) > RACE_LEN:
				place += 1
		var lines := ""
		var k := 1
		for r in rows:
			lines += "%d. %s   " % [k, r["name"]]
			k += 1
		var bonus: int = [120, 70, 40, 20][place - 1]
		if place == 1:
			mode_score = int(best_mode[1]) + 1
		else:
			mode_score = 0
		game_over("RACE FINISHED: place %d of 4" % place, bonus, "Podium: " + lines + "\n")


# ---------------------------------------------------------------- knock-out arena
func build_arena() -> void:
	arena = Node3D.new()
	arena.position = ARENA
	add_child(arena)
	add_cyl(arena, 14.0, 14.0, 1.0, Vector3(0, -0.5, 0), Color(0.22, 0.25, 0.35))
	var dz := add_cyl(arena, 14.0, 14.0, 0.06, Vector3(0, 0.03, 0), Color(0.9, 0.15, 0.1))
	dz.material_override = mat(Color(0.9, 0.15, 0.1), 1.2)
	arena_safe = add_cyl(arena, 14.0, 14.0, 0.06, Vector3(0, 0.07, 0), Color(0.2, 0.75, 1.0))
	arena_safe.material_override = mat(Color(0.2, 0.75, 1.0), 0.8)
	var rm := MeshInstance3D.new()
	var tr := TorusMesh.new()
	tr.inner_radius = 14.0
	tr.outer_radius = 14.4
	tr.rings = 48
	tr.ring_segments = 6
	rm.mesh = tr
	rm.material_override = mat(Color(1.0, 1.0, 1.0), 2.0)
	rm.position = Vector3(0, 0.05, 0)
	arena.add_child(rm)
	for i in range(8):
		var a := float(i) * TAU / 8.0
		var pl := add_cyl(arena, 0.4, 0.4, 4.0, Vector3(sin(a) * 15.5, 1.0, cos(a) * 15.5), Color(0.2, 0.2, 0.3))
		pl.rotation.x = 0.0
		var tp := add_sphere(arena, 0.5, Vector3(sin(a) * 15.5, 3.2, cos(a) * 15.5), Color(1.0, 0.8, 0.2))
		tp.material_override = mat(Color(1.0, 0.8, 0.2), 2.5)


func setup_arena() -> void:
	if arena == null:
		build_arena()
	arena_t = 0.0
	arena_r = 13.0
	arena_in = Vector2.ZERO
	arena_end = -1.0
	arena_place = 0
	var used: Array = []
	a_ent.clear()
	a_ent.append({"p": Vector2(0, 7.0), "v": Vector2.ZERO, "alive": true, "n": player, "out_t": 0.0, "fall": 0.0, "dash_t": 0.0, "cd": 0.0, "name": "You", "you": true})
	for i in range(5):
		var ang := TAU * float(i + 1) / 6.0
		var n := bot_rig(rng.randi_range(0, 5))
		arena.add_child(n)
		a_ent.append({"p": Vector2(sin(ang), cos(ang)) * 7.0, "v": Vector2.ZERO, "alive": true, "n": n, "out_t": 0.0, "fall": 0.0, "dash_t": 0.0, "cd": rng.randf_range(0.5, 3.0), "name": pick_name(used), "you": false})
	rig.rotation = Vector3.ZERO
	rig.position = Vector3.ZERO
	rig.scale = Vector3.ONE
	fx.emitting = false
	boost_fx.emitting = false
	update_arena_visuals(0.0)
	update_camera(1.0)
	hud_dist.text = "ARENA"
	hud_mode.text = "Room %s (bots)" % mode_room


func arena_dash() -> void:
	if a_ent.is_empty():
		return
	var pe: Dictionary = a_ent[0]
	if not pe["alive"] or dash_e < 0.35:
		return
	dash_e -= 0.35
	var dir: Vector2 = Vector2(0, -1)
	var v: Vector2 = pe["v"]
	if v.length() > 0.5:
		dir = v.normalized()
	pe["v"] = v + dir * 15.0
	pe["dash_t"] = 0.35
	play_sfx("boost", -4.0)
	shake = maxf(shake, 0.15)


func update_arena_visuals(delta: float) -> void:
	for e in a_ent:
		var nd: Node3D = e["n"]
		if not is_instance_valid(nd):
			continue
		var p: Vector2 = e["p"]
		if e["you"]:
			nd.position = ARENA + Vector3(p.x, 0.5 - float(e["fall"]) * 8.0, p.y)
		else:
			nd.position = Vector3(p.x, 0.5 - float(e["fall"]) * 8.0, p.y)
		var v: Vector2 = e["v"]
		if v.length() > 0.6:
			nd.rotation.y = atan2(-v.x, -v.y)
	if arena_safe:
		arena_safe.scale = Vector3(arena_r / 14.0, 1.0, arena_r / 14.0)
	update_camera(delta)


func arena_camera(delta: float) -> void:
	var p := Vector2.ZERO
	if not a_ent.is_empty():
		p = a_ent[0]["p"]
	var want := ARENA + Vector3(p.x * 0.35, 15.5, 13.0 + p.y * 0.35)
	cam.position = cam.position.lerp(want, minf(1.0, delta * 5.0))
	if shake > 0.0:
		cam.position += Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), 0) * shake * 0.35 * SHK[preset]
	cam.look_at(ARENA + Vector3(p.x * 0.35, 0.0, p.y * 0.35))
	cam.fov = lerpf(cam.fov, 60.0, minf(1.0, delta * 4.0))


func update_arena(delta: float) -> void:
	arena_t += delta
	hit_cd = maxf(0.0, hit_cd - delta)
	shake = maxf(0.0, shake - delta * 1.8)
	arena_r = lerpf(13.0, 3.6, clampf(arena_t / 70.0, 0.0, 1.0))
	dash_e = minf(1.0, dash_e + 0.12 * delta)
	var pe: Dictionary = a_ent[0]
	if pe["alive"]:
		var inp := Vector2.ZERO
		if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
			inp.x -= 1.0
		if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
			inp.x += 1.0
		if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
			inp.y -= 1.0
		if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
			inp.y += 1.0
		inp.x += float(pad_dir)
		if tilt_on:
			var ac := Input.get_accelerometer()
			inp.x += clampf(-ac.x / 5.0, -1.0, 1.0)
			inp.y += clampf(ac.y / 5.0 - 1.0, -1.0, 1.0) * 0.0
		inp += arena_in
		arena_in *= 0.8
		inp = inp.limit_length(1.0)
		pe["v"] += inp * 30.0 * delta
	# bot AI
	for e in a_ent:
		if e["you"] or not e["alive"]:
			continue
		var tgt: Dictionary = {}
		var bd := 9999.0
		for o in a_ent:
			if o == e or not o["alive"]:
				continue
			var dd: float = (o["p"] as Vector2).distance_to(e["p"])
			if dd < bd:
				bd = dd
				tgt = o
		var dir := Vector2.ZERO
		if not tgt.is_empty():
			dir = ((tgt["p"] as Vector2) - (e["p"] as Vector2)).normalized()
		var r: float = (e["p"] as Vector2).length()
		if r > arena_r - 2.0:
			dir = (-(e["p"] as Vector2)).normalized()
		elif bd < 3.8 and float(e["cd"]) <= 0.0 and rng.randf() < 0.04:
			e["v"] = (e["v"] as Vector2) + dir * 13.0
			e["dash_t"] = 0.35
			e["cd"] = rng.randf_range(2.5, 4.5)
		e["v"] = (e["v"] as Vector2) + dir * 19.0 * delta
	# physics
	var alive := 0
	for e in a_ent:
		e["cd"] = float(e["cd"]) - delta
		e["dash_t"] = float(e["dash_t"]) - delta
		if not e["alive"]:
			e["fall"] = float(e["fall"]) + delta
			continue
		alive += 1
		var v: Vector2 = e["v"]
		v *= maxf(0.0, 1.0 - 1.8 * delta)
		if float(e["dash_t"]) <= 0.0:
			v = v.limit_length(9.0)
		e["v"] = v
		e["p"] = (e["p"] as Vector2) + v * delta
	for i in range(a_ent.size()):
		var a: Dictionary = a_ent[i]
		if not a["alive"]:
			continue
		for j in range(i + 1, a_ent.size()):
			var b: Dictionary = a_ent[j]
			if not b["alive"]:
				continue
			var d: Vector2 = (b["p"] as Vector2) - (a["p"] as Vector2)
			var dl := d.length()
			if dl < 1.7 and dl > 0.001:
				var nrm := d / dl
				var ov := 1.7 - dl
				a["p"] = (a["p"] as Vector2) - nrm * ov * 0.5
				b["p"] = (b["p"] as Vector2) + nrm * ov * 0.5
				var pb := 6.0 + (12.0 if float(a["dash_t"]) > 0.0 else 0.0)
				var pa := 6.0 + (12.0 if float(b["dash_t"]) > 0.0 else 0.0)
				b["v"] = (b["v"] as Vector2) + nrm * pb
				a["v"] = (a["v"] as Vector2) - nrm * pa
				if hit_cd <= 0.0 and (a["you"] or b["you"]):
					hit_cd = 0.2
					shake = maxf(shake, 0.45)
					play_sfx("smash", -4.0)
					Input.vibrate_handheld(30)
	# eliminations
	for e in a_ent:
		if not e["alive"]:
			continue
		var rr: float = (e["p"] as Vector2).length()
		var out := false
		if rr > 14.4:
			out = true
		elif rr > arena_r:
			e["out_t"] = float(e["out_t"]) + delta
			if float(e["out_t"]) > 1.4:
				out = true
		else:
			e["out_t"] = maxf(0.0, float(e["out_t"]) - delta)
		if out:
			e["alive"] = false
			e["fall"] = 0.0
			alive -= 1
			e["place"] = alive + 1
			if e["you"]:
				arena_place = alive + 1
				arena_end = 1.0
				shake = 0.8
				play_sfx("crash")
	if pe["alive"] and float(pe["out_t"]) > 0.0:
		hud_banner.text = "OUTSIDE ZONE!"
		banner_t = 0.3
	hud_dist.text = "ARENA"
	hud_mode.text = "Alive %d/6   Zone %dm" % [alive, int(arena_r)]
	update_arena_visuals(delta)
	if arena_end >= 0.0:
		arena_end -= delta
		if arena_end <= 0.0:
			finish_arena(arena_place)
			return
	elif pe["alive"] and alive <= 1:
		finish_arena(1)


func finish_arena(place: int) -> void:
	var bonus: int = [150, 90, 60, 40, 30, 25][clampi(place - 1, 0, 5)]
	if place == 1:
		mode_score = int(best_mode[2]) + 1
		game_over("VICTORY! Last one standing", bonus, "Arena place 1 of 6\n")
	else:
		mode_score = 0
		game_over("KNOCKED OUT", bonus, "Arena place %d of 6\n" % place)


# ---- APIManager: every call has a mock/offline fallback. No real transport is wired.
class APIManager extends RefCounted:
	const BASE_URL := "https://api.example.invalid/v1"
	var online := false
	var queue: Array = []
	var token := ""

	func load_queue() -> void:
		var f := FileAccess.open("user://api_queue.json", FileAccess.READ)
		if f:
			var d: Variant = JSON.parse_string(f.get_as_text())
			if d is Array:
				queue = d

	func save_queue() -> void:
		while queue.size() > 50:
			queue.pop_front()
		var f := FileAccess.open("user://api_queue.json", FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(queue))

	func send(ep: String, payload: Dictionary, queued: bool) -> Dictionary:
		# Placeholder transport: always offline. Writes are queued for a future sync.
		if queued:
			queue.append({"ep": ep, "p": payload})
			save_queue()
		return {"ok": false, "offline": true, "ep": ep}

	func guest_login() -> Dictionary:
		var r := send("auth/guest", {}, false)
		token = "mock-guest"
		return {"ok": true, "mock": true, "id": "guest", "src": r}

	func cloud_save(data: Dictionary) -> Dictionary:
		send("profile/save", data, true)
		return {"ok": true, "mock": true}

	func cloud_load() -> Dictionary:
		send("profile/load", {}, false)
		return {"ok": false, "mock": true}

	func verify_purchase(sku: String, amount: int) -> Dictionary:
		# Sandbox only: approves test packs locally. No money, no store, no keys.
		send("pay/verify", {"sku": sku, "amount": amount}, true)
		return {"ok": true, "mock": true, "sandbox": true}

	func find_match(mode: int) -> Dictionary:
		send("match/find", {"mode": mode}, false)
		return {"ok": true, "mock": true, "room": "bots-%d" % mode}

	func leaderboard(map_i: int, mode: int) -> Array:
		send("lb/get", {"map": map_i, "mode": mode}, false)
		return []

	func rewarded_ad() -> Dictionary:
		send("ads/rewarded", {}, false)
		return {"ok": true, "mock": true, "coins": 60}

	func track(ev: String, data: Dictionary) -> void:
		send("analytics/event", {"e": ev, "d": data}, true)

	func live_config() -> Dictionary:
		return {"mock": true, "double_coins": false}

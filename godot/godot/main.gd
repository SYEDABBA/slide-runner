extends Node3D
# Slide Runner v2: stylised 3D slide and ramp runner. Mole in a blue swim ring.
# Zone 1: Cherry Blossom Canal and Railway Town. Zone 2: Autumn Harvest Farm.

const CHUNK_LEN := 40.0
const ZONE_CHUNKS := 14
const GRAVITY := 30.0
const NAMES := ["SAKURA CANAL & RAILWAY", "GOLDEN HARVEST VALLEY", "SUNSET CANYON & WATERFALL LAGOON", "MYSTIC TEMPLE RIVER & LANTERN FALLS", "NEON CYBER CANAL", "GLACIER & LAVA RIFT", "SKY TEMPLE CLOUDS", "IMPOSSIBLE: METEOR STORM", "CELESTIAL AQUA: STARFALL RIVER", "JUNGLE TEMPEST: CANOPY STORM", "CRYSTAL KINGDOM: PRISM SPIRES", "OCEAN TITAN: STORM SEA"]
const MAP_SHORT := ["Sakura Canal", "Golden Harvest", "Sunset Canyon", "Mystic Temple", "Neon Cyber", "Glacier & Lava", "Sky Temple", "IMPOSSIBLE", "Celestial Aqua", "Jungle Tempest", "Crystal Kingdom", "Ocean Titan"]


# Update check: reads a small file from the web once per launch. Silent on failure.
const APP_CODE := 35
const VERSION_URL := "https://raw.githubusercontent.com/SYEDABBA/slide-runner/main/version.json"
var upd_shown := false
var ui_layer: CanvasLayer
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
var near_skip: Array = []   # wide flat track pieces hidden once they are right under the camera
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
var over_title: Label
var hud_banner: Label

var sfx: Dictionary = {}
var sfx_players: Array = []
var sfx_i := 0
# fixed trim on the SFX bus so stacked cues stop hitting 0 dB (music bus untouched)
const SFX_TRIM := -4.0
var music: AudioStreamPlayer
var amb: AudioStreamPlayer
var amb_zone := -1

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
var pause_sheet: Control
var zone_btns: Array = []
var splashed: Dictionary = {}
var swayers: Array = []
var drifters: Array = []
var menu_row: HBoxContainer
var speed_btn: Button
var set_btn: Button
var settings_panel: Panel
var settings_box: VBoxContainer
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
var vis_mul := 1.0
var speed_group_btns: Array = []
var restart_btn: Button
var cur_map := 0
var map_arg := -1
var skin_arg := -1
var pu_arg := -1
var mode_arg := -1
var wallet := 0
var total_dist := 0.0
var best_combo := 0
var unlocked: Array = [0]
var equipped := 0
var skin_var := []
var online_mode := true
var online_lbl: Label
var ads_mock := true
var over_count := 0
var fb_cfg := {}
var fb_token := ""
var fb_uid := ""
var fb_status := "off"
var fb_msg := ""
var fb_lbl: Label = null
var gsi = null
var gsi_connected := false
var gsi_busy := false
var best_map: Array = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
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
const MODES := [["Solo Run", "Endless distance on your selected map. The classic."], ["Race (online)", "Race real players to the 1200 m finish. If nobody is found in 20 seconds, labelled bots join. Slipstream, overtake, podium rewards. Time Trial option too."], ["Knock-Out Arena", "Round floating platform with a shrinking safe zone. Dash and bump rivals off. Last one standing wins."], ["Meteor Survival", "Endless meteor waves and speed surges. Telegraph rings show where they land. Survive for distance."], ["Coin & Combo Frenzy", "60 seconds. Dense coin lines and ramps, double coin payout, chain combos."], ["Open World Social", "Roam a sunny social island with the squad: dance at the Club, chill at the Beach, run Delivery Jobs for coins and Pass XP, and play Police vs Chor tag."], ["Rising Hazard", "Endless run where the speed keeps climbing and meteors join in. Survive the rising hazard for distance."], ["Relay Squad", "Squad relay: a fresh teammate takes over every 400 m. How far can the squad chain go?"], ["Trick Combo", "60 seconds. Chain tricks, smashes and coins into a huge combo, double coin payout."], ["Canal & Farm Rush", "One seamless hybrid run: sakura canal, railway bridges and blue waterslide tunnels flow into golden wheat fields with barns, windmills, sheep, hay bales and boost ramps."], ["Time Attack", "40 seconds on the clock. Every coin you grab adds 0.03 s and every 250 m adds 1 s, so a clean fast line keeps the clock alive. Score is distance plus twice your coins."], ["Treasure Hunt", "Chests drop on the track. Grab five of them to finish the hunt; every chest pays coins and the payout grows with each one. Score is your total coin haul."], ["Boss Rush", "A giant boss looms over the slide and hammers it with telegraphed meteor strikes. Grab the glowing cores to break it and bring its health to zero before one of its strikes takes you out."]]
const RACE_LEN := 1200.0
const ARENA := Vector3(-300, 60, 300)
var cur_mode := 0
var mode_run := 0
var relay_leg := 400
var mode_t := 0.0
var mode_score := -1
var freeze_t := 0.0
var mode_room := ""
var last_wave := 0
var ta_time := 40.0
var ta_mark := 250.0
var ta_cp_nodes: Array = []
var ta_gate_nodes: Array = []
var ta_cp_count := 0
var ta_gate_count := 0
var ta_next_cp := 200.0
var ta_next_gate := 80.0
var ta_medal := ""
var th_chests := 0
var th_t := 0.0
var th_nodes: Array = []
var th_br: Array = []
var th_br_next := 150.0
var th_short := 0
var best_mode: Array = [0, 0, 0, 0, 0]
var bots: Array = []
var race_z0 := 0.0
var race_slots := 3
var rt_go := false
var rt_bots := false
var rt_players: Array = []
var rt_active := false
var rt_t := 0.0
var rt_online := 0
var rt_queued := 0
var rt_key := ""
var rt_send_t := 0.0
var rt_match := false
var rt_panel: Panel
var rt_lbl: Label
var custom_race := false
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
var boss_hp := 100
var boss_node: Node3D = null
var boss_bar: ProgressBar = null
var boss_cores: Array = []
var boss_core_t := 0.0
var boss_atk_t := 3.0
var strike_t := 2.0
var lobby: Node3D = null
var hud_call: Label
var call_t := 0.0
var land_t := 0.0
var crash_t := 0.0
var crash_slam := false
var step_t := 0.0
var dust_fx: CPUParticles3D = null
var flash_rect: ColorRect = null
var near_count := 0
const TIPS := ["Grab glowing orbs for power-ups. Equip a starter in LOADOUT.", "Double Jump lets you flip again in mid-air.", "Sky Glide flies over meteors and void gaps.", "Skim past obstacles for CLOSE CALL bonus coins.", "Aegis Shield blocks one hit, keep it for meteors.", "Smash 5 crates in a row for a SMASH bonus.", "Drag the character in the lobby to turn it and see your skin from the front."]
var pu := {"turbo": 0.0, "magnet": 0.0, "djump": 0.0, "fly": 0.0, "shield": 0.0, "mega": 0.0}
const PU_KEYS := ["turbo", "magnet", "djump", "fly", "shield", "mega"]
const PU_NAMES := ["TURBO SURGE", "COIN MAGNET", "DOUBLE JUMP", "SKY GLIDE", "AEGIS SHIELD", "MEGA SMASH"]
const PU_GLY := ["TU", "MG", "2X", "GL", "SH", "MS"]
const PU_ICON := ["rocket", "magnet", "boot", "glider", "shield", "hammer"]
const PU_DUR := [6.0, 10.0, 12.0, 5.0, 20.0, 0.8]
const PU_COL := [Color(1.0, 0.55, 0.1), Color(1.0, 0.85, 0.1), Color(0.5, 1.0, 0.5), Color(0.5, 0.8, 1.0), Color(0.3, 0.9, 1.0), Color(1.0, 0.3, 0.4)]
const PU_DESC := ["Speed burst, wider view, smash through crates and fences.", "Pulls nearby coins to you.", "Jump again in mid-air.", "Glide above ground hazards for a few seconds.", "Blocks one crash or meteor hit.", "Shockwave that shatters nearby obstacles for bonus coins."]
var starter_pu := -1
var pu_lvl: Array = [0, 0, 0, 0, 0, 0]
var pname := "You"
var signed_in := false
var login_provider := ""
var steer_sens := 1.0
var haptics_on := true
var login_panel: Panel = null
var login_name_in: LineEdit = null
var cine_t := 0.0
var cine_dur := 6.0
var cine_prev: Control = null
var cine_bars: Array = []
var cine_label: Label = null
var cine_prev_map := -1
var cine_mode_i := -1
var ad_panel: Panel = null
var ad_claim: Button = null
var ad_t := 0.0
var ad_kind := ""
# Real ads (AdMob via Poing plugin) with mock fallback.
const AD_UNIT_INTER := "ca-app-pub-2179424147023024/5854515686"
const AD_UNIT_REWARD := "ca-app-pub-2179424147023024/8633169371"
var admob_on := false
var admob_inter = null
var admob_inter_loading := false
var admob_rw = null
var admob_rw_loading := false
var ad_rw_kind := ""
var revive_btn: Button = null
var revive_used := false
var lan_udp: PacketPeerUDP = null
var net_lan := {}
var lan_beacon_t := 0.0
var lan_list_box: VBoxContainer = null
var lan_status: Label = null
var likes := 0
var title_eq := 0
var prof_panel: Panel = null
var prof_box: VBoxContainer = null
var prof_name_in: LineEdit = null
var emote_wheel: Control = null
var store_tab := 0
var first_bonus: Array = []
var weekly_till := 0
var weekly_day := 0
const TITLES := [["ROOKIE", 0], ["SLIDER", 500], ["SKY RIDER", 2000], ["LEGEND", 6000]]
var djump_ready := true
var flip_t := 0.0
var view_pre := -1
var emote_t := 0.0
var emote_id := 0
var emote_dur := 1.6
var emote_panel: Panel
var emote_box: VBoxContainer
var entry_eq := 0
var entries_unl: Array = [0]
var entry_t := 0.0
var entry_pop := false
var squad_entry: Array = [0.0, 0.0]
var squad_pop: Array = [false, false]
var ws := WebSocketPeer.new()
var net_state := 0  # 0 idle, 1 connecting, 2 online, 3 failed
var net_room := ""
var net_id := 0
var net_status := ""
var net_peers: Dictionary = {}
var net_send_t := 0.0
var room_panel: Panel
var friends_panel: Panel
var friends_box: VBoxContainer
var room_box: VBoxContainer
var chat_log: Array = []
var mic_on := false
var cine_map := -1
var cine_mode := -1
const MODE_COL := [Color(0.3, 0.8, 1.0), Color(1.0, 0.8, 0.2), Color(1.0, 0.3, 0.3), Color(0.8, 0.4, 1.0), Color(0.4, 1.0, 0.5), Color(1.0, 0.45, 0.8)]
const OW := Vector3(600, 0, -600)
const OW_ZONES := [["THE CLUB", Vector3(0, 0, -40), 16.0], ["THE BEACH", Vector3(0, 0, 40), 16.0], ["DELIVERY HUB", Vector3(-40, 0, 0), 8.0], ["POLICE vs CHOR", Vector3(40, 0, 0), 9.0], ["PHOTO POINT", Vector3(-24, 0, 26), 5.0]]
var ow: Node3D = null
var ow_bots: Array = []
var ow_lights: Array = []
var ow_disco: MeshInstance3D = null
var ow_pads: Array = []
var ow_tramps: Array = []
var ow_zone := ""
var ow_in := Vector2.ZERO
var ow_boost_t := 0.0
var ow_earned := 0
var ow_job := {"active": false, "target": Vector3.ZERO, "name": "", "t": 0.0, "marker": null, "reward": 0}
var ow_tag := {"active": false, "t": 0.0, "tags": 0, "bots": []}
var ow_ui: Control = null
var ow_info: Label = null
var ow_mic_btn: Button = null
var ow_wave: Array = []
var mic_hint := false
var ow_lb_panel: Panel = null
var ow_lb_box: VBoxContainer = null
var ow_photo_done := false
const RELAY := "wss://slide-runner-relay.onrender.com"
const APK_URL := "https://github.com/SYEDABBA/slide-runner/releases/download/apk-latest/slide.apk"
const GTEX := ["res://assets/tex/ground0.png", "res://assets/tex/ground1.png", "res://assets/tex/ground2.png", "res://assets/tex/ground3.png", "res://assets/tex/ground4.png", "res://assets/tex/ground5.png", "res://assets/tex/ground6.png", "res://assets/tex/ground7.png"]
const PEER_POS := [Vector3(-3.2, 0.1, -1.8), Vector3(3.2, 0.1, -1.8), Vector3(-5.2, 0.1, -3.2), Vector3(5.2, 0.1, -3.2), Vector3(-2.0, 0.1, -3.8), Vector3(2.0, 0.1, -3.8), Vector3(0.0, 0.1, -4.6)]
const EMOTES := [["VICTORY POSE", "Leap up and strike a champion pose."], ["VIBE DANCE", "Groovy side-to-side steps."], ["WAVE / HYPE", "A big excited wave at the squad."], ["BACKFLIP", "Full mid-air backflip."], ["CELEBRATE", "Double-spin celebration."], ["LAUGH / FLEX", "Belly laugh into a flex."]]
const EMOTE_DUR := [1.6, 2.4, 1.8, 1.4, 2.0, 2.0]
const EMOTE_COL := [Color(1.0, 0.85, 0.2), Color(1.0, 0.4, 0.9), Color(0.4, 0.9, 1.0), Color(0.5, 1.0, 0.5), Color(1.0, 0.6, 0.1), Color(0.7, 0.5, 1.0)]
const EMOTE_SFX := ["coin", "play", "ui", "whoosh", "boost", "land"]
const EMOTE_GLY := ["VP", "VD", "HI", "BF", "CE", "LF"]
const EMOTE_ICON := ["pvictory", "pdance", "pwave", "pflip", "pcele", "pflex"]
const ENTRY_A := [["SKY-DROP IMPACT", "Fall from the sky and slam the pedestal."], ["NEON RING BURST", "Pop in with an exploding neon ring."], ["DRIFT-IN", "Slide in sideways like a drift star."], ["GOLDEN FLASH", "Arrive in a flash of gold."]]
const ENTRY_DUR := 1.3
var cam_off := 0.0
var pu_box: VBoxContainer
var pu_bars: Array = []
var shield_mesh: MeshInstance3D
var load_panel: Panel
var load_box: VBoxContainer
var skin_note: Label
var ins_l := 20.0
var ins_r := 20.0
var ins_t := 14.0
var ins_b := 16.0
var hero_yaw := 0.0
var hero_vel := 0.0
var blink_t := 2.2
var blink_phase := 0.0
var eye_whites: Array = []
var eye_pupils: Array = []
var pf_name: Label
var pf_lvl: Label
var pf_bar: ProgressBar
var pf_cc: Label
var pf_rank: Label
var pf_rank_ic: ColorRect
var pf_avatar: Panel
var pf_av_in: Panel
var cur_coins: Label
var cur_dia: Label
var pass_lbl: Label
var pass_bar2: ProgressBar
var dot_streak: Panel
var dot_spin: Panel
var thumb_a: ColorRect
var thumb_b: ColorRect
var thumb_c: ColorRect
var card_map: Label
var card_mode: Label
var squad: Array = [null, null]
var squad_nm: Array = ["", ""]
var squad_btns: Array = []
var shine: ColorRect
var fade_rect: ColorRect
var fading := false
var toast_lbl: Label
var toast_t := 0.0
var spin_day := 0
var spin_panel: Panel
var spin_box: VBoxContainer
var spin_lbl: Label
var spinning := false
var spin_msg := ""
var royale_vouchers := 0
var royale_msg := ""
var royale_lbl: Label
var spin_wheel: Control
var royale_wheel: Control
var royaling := false
var lobby_aura: CPUParticles3D
var holo: MeshInstance3D
var lobby_beams: Array = []
var lobby_fall: Array = []
const SQUAD_POS := [Vector3(-2.5, 0.0, -1.6), Vector3(2.5, 0.0, -1.6)]
const SPIN_R := [["50 coins", 0], ["100 coins", 1], ["200 coins", 2], ["5 diamonds", 3], ["40 pass XP", 4], ["1 streak shield", 5]]
const SPIN_ICONS := ["coins", "coins", "coins", "diamond", "xpstar", "shield"]
const SPIN_COLS := [Color(1.0, 0.8, 0.2), Color(1.0, 0.8, 0.2), Color(1.0, 0.8, 0.2), Color(0.4, 0.8, 1.0), Color(0.6, 0.9, 0.4), Color(0.5, 0.7, 1.0)]
const ROYALE_ICONS := ["diamond", "diamond", "coins", "coins", "xpstar", "shield", "voucher", "skin"]
const ROYALE_COLS := [Color(0.4, 0.8, 1.0), Color(0.4, 0.8, 1.0), Color(1.0, 0.8, 0.2), Color(1.0, 0.8, 0.2), Color(0.6, 0.9, 0.4), Color(0.5, 0.7, 1.0), Color(1.0, 0.5, 0.8), Color(0.9, 0.6, 0.3)]
const ROYALE_R := [["30 diamonds", 0], ["80 diamonds", 1], ["150 coins", 2], ["400 coins", 3], ["80 pass XP", 4], ["1 streak shield", 5], ["1 voucher", 6], ["a locked skin", 7]]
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
var nav_col: Control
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
	[Color(0.02, 0.04, 0.16), Color(0.45, 0.98, 0.95), Color(0.06, 0.30, 0.42), Color(0.30, 0.60, 0.75), 0.009, Color(0.55, 0.80, 0.95), 0.9, Color(0.75, 0.90, 1.0), 0.9, Color(0.55, 0.95, 1.0)],
	[Color(0.10, 0.22, 0.14), Color(0.42, 0.62, 0.34), Color(0.16, 0.34, 0.18), Color(0.30, 0.48, 0.30), 0.016, Color(0.55, 0.70, 0.50), 0.8, Color(0.85, 0.95, 0.75), 0.85, Color(0.60, 0.90, 0.45)],
	[Color(0.05, 0.03, 0.13), Color(0.38, 0.30, 0.78), Color(0.10, 0.06, 0.24), Color(0.22, 0.15, 0.42), 0.011, Color(0.58, 0.58, 0.82), 0.80, Color(0.92, 0.90, 1.0), 0.85, Color(0.55, 0.95, 1.0)],
	[Color(0.07, 0.11, 0.17), Color(0.34, 0.46, 0.52), Color(0.06, 0.13, 0.19), Color(0.18, 0.30, 0.36), 0.014, Color(0.48, 0.60, 0.66), 0.78, Color(0.85, 0.93, 1.0), 0.95, Color(0.60, 0.85, 1.0)],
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
	{"n": "Diamond Dragon", "body": Color(0.1, 0.55, 0.45), "belly": Color(0.8, 1.0, 0.9), "nose": Color(1.0, 0.8, 0.1), "ear": Color(0.1, 0.7, 0.55), "ring": Color(0.2, 1.0, 0.8), "stripe": Color(0.7, 1.0, 0.95), "trail": Color(0.3, 1.0, 0.85), "ears": 0, "cost": -1, "dia": 300, "how": "300 diamonds"},
	{"n": "Shadow Shinobi", "body": Color(0.12, 0.12, 0.2), "belly": Color(0.2, 0.2, 0.3), "nose": Color(0.05, 0.05, 0.08), "ear": Color(0.12, 0.12, 0.2), "ring": Color(0.9, 0.15, 0.2), "stripe": Color(0.9, 0.2, 0.25), "trail": Color(1.0, 0.3, 0.3), "ears": 0, "gear": 1, "cost": 800, "how": "800 coins"},
	{"n": "Cyber Street Runner", "body": Color(0.15, 0.16, 0.22), "belly": Color(0.1, 0.9, 0.9), "nose": Color(0.05, 0.05, 0.1), "ear": Color(0.15, 0.16, 0.22), "ring": Color(0.0, 0.9, 1.0), "stripe": Color(0.0, 1.0, 0.9), "trail": Color(0.2, 0.95, 1.0), "ears": 0, "gear": 2, "cost": 1100, "how": "1100 coins"},
	{"n": "Sun Surfer", "body": Color(0.9, 0.7, 0.45), "belly": Color(1.0, 0.9, 0.7), "nose": Color(0.4, 0.2, 0.1), "ear": Color(0.9, 0.7, 0.45), "ring": Color(1.0, 0.8, 0.1), "stripe": Color(1.0, 0.6, 0.1), "trail": Color(1.0, 0.85, 0.3), "ears": 0, "gear": 3, "cost": 450, "how": "450 coins"},
	{"n": "Mystic Kitsune", "body": Color(0.95, 0.93, 0.88), "belly": Color(1.0, 0.98, 0.95), "nose": Color(0.5, 0.2, 0.6), "ear": Color(0.95, 0.93, 0.88), "ring": Color(0.7, 0.3, 1.0), "stripe": Color(0.85, 0.6, 1.0), "trail": Color(0.8, 0.5, 1.0), "ears": 1, "gear": 4, "cost": 1300, "how": "1300 coins"},
	{"n": "Royal Nomad", "body": Color(0.55, 0.35, 0.2), "belly": Color(0.85, 0.7, 0.5), "nose": Color(0.2, 0.1, 0.05), "ear": Color(0.55, 0.35, 0.2), "ring": Color(1.0, 0.7, 0.2), "stripe": Color(0.9, 0.6, 0.2), "trail": Color(1.0, 0.75, 0.35), "ears": 0, "gear": 5, "cost": 700, "how": "700 coins"},
	{"n": "Robo-Scout", "body": Color(0.55, 0.6, 0.65), "belly": Color(0.75, 0.8, 0.85), "nose": Color(0.2, 1.0, 0.5), "ear": Color(0.5, 0.55, 0.6), "ring": Color(0.3, 1.0, 0.5), "stripe": Color(0.4, 1.0, 0.6), "trail": Color(0.4, 1.0, 0.6), "ears": 0, "gear": 6, "cost": 950, "how": "950 coins"},
	{"n": "Aqua Dragon", "body": Color(0.06, 0.42, 0.58), "belly": Color(0.62, 0.95, 0.92), "nose": Color(0.95, 0.75, 0.25), "ear": Color(0.10, 0.62, 0.72), "ring": Color(0.15, 0.85, 0.95), "stripe": Color(0.55, 1.0, 0.95), "trail": Color(0.35, 0.95, 1.0), "ears": 0, "gear": 0, "prem": 0, "cost": -1, "dia": 250, "how": "250 diamonds"},
	{"n": "Galaxy Mole", "body": Color(0.14, 0.10, 0.34), "belly": Color(0.55, 0.42, 0.85), "nose": Color(0.95, 0.55, 0.95), "ear": Color(0.20, 0.14, 0.42), "ring": Color(0.45, 0.35, 1.0), "stripe": Color(0.95, 0.85, 1.0), "trail": Color(0.70, 0.60, 1.0), "ears": 0, "gear": 0, "prem": 1, "cost": -1, "dia": 250, "how": "250 diamonds"},
	{"n": "Royal Penguin", "body": Color(0.10, 0.12, 0.18), "belly": Color(0.97, 0.97, 1.0), "nose": Color(1.0, 0.62, 0.12), "ear": Color(0.10, 0.12, 0.18), "ring": Color(0.95, 0.80, 0.20), "stripe": Color(1.0, 0.92, 0.55), "trail": Color(0.90, 0.95, 1.0), "ears": 0, "gear": 0, "prem": 2, "cost": -1, "dia": 250, "how": "250 diamonds"},
	{"n": "Cyber Ninja Mole", "body": Color(0.10, 0.11, 0.16), "belly": Color(0.30, 0.36, 0.45), "nose": Color(0.2, 0.95, 1.0), "ear": Color(0.10, 0.11, 0.16), "ring": Color(0.15, 0.95, 1.0), "stripe": Color(0.9, 0.15, 0.35), "trail": Color(0.2, 0.95, 1.0), "ears": 0, "gear": 0, "prem": 3, "cost": -1, "dia": 250, "how": "250 diamonds"},
	{"n": "Golden Emperor", "body": Color(0.88, 0.70, 0.22), "belly": Color(1.0, 0.94, 0.70), "nose": Color(0.75, 0.45, 0.15), "ear": Color(0.92, 0.76, 0.28), "ring": Color(1.0, 0.85, 0.25), "stripe": Color(1.0, 0.96, 0.75), "trail": Color(1.0, 0.88, 0.40), "ears": 0, "gear": 0, "prem": 4, "cost": -1, "dia": 300, "how": "300 diamonds"},
	{"n": "Crystal Guardian", "body": Color(0.30, 0.36, 0.52), "belly": Color(0.72, 0.92, 1.0), "nose": Color(0.55, 1.0, 0.95), "ear": Color(0.34, 0.42, 0.60), "ring": Color(0.45, 0.90, 1.0), "stripe": Color(0.85, 1.0, 1.0), "trail": Color(0.60, 0.95, 1.0), "ears": 0, "gear": 0, "prem": 5, "cost": -1, "dia": 300, "how": "300 diamonds"},
	{"n": "Tropical Explorer", "body": Color(0.72, 0.52, 0.28), "belly": Color(0.98, 0.90, 0.72), "nose": Color(0.85, 0.55, 0.35), "ear": Color(0.62, 0.44, 0.24), "ring": Color(0.30, 0.75, 0.45), "stripe": Color(0.95, 0.85, 0.35), "trail": Color(0.55, 0.95, 0.55), "ears": 0, "gear": 0, "prem": 6, "cost": -1, "dia": 250, "how": "250 diamonds"},
	{"n": "Shadow Phantom", "body": Color(0.07, 0.06, 0.12), "belly": Color(0.16, 0.14, 0.22), "nose": Color(0.85, 0.20, 0.95), "ear": Color(0.07, 0.06, 0.12), "ring": Color(0.55, 0.15, 0.85), "stripe": Color(0.35, 0.10, 0.55), "trail": Color(0.75, 0.30, 1.0), "ears": 0, "gear": 0, "prem": 7, "cost": -1, "dia": 350, "how": "350 diamonds"},
]
const PM := [0.72, 1.0, 1.4]
const MAXS := [55.0, 75.0, 100.0]
const LAUNCH := [12.5, 15.0, 19.0]
const FOVB := [88.0, 95.0, 104.0]
const SHK := [0.7, 1.0, 1.3]
const PRESET_NAMES := ["LOW", "MID", "HIGH"]
const GFX_NAMES := ["LOW", "BALANCED", "HIGH", "ULTRA"]
const WHEAT_N := [260, 380, 520, 620]
const PETAL_N := [14, 30, 50, 64]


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
	if mode_run == 9:
		return (idx / 5) % 2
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
	var upd_t := Timer.new()
	upd_t.wait_time = 3.0
	upd_t.one_shot = true
	upd_t.timeout.connect(check_update)
	add_child(upd_t)
	upd_t.start()
	for a in args:
		if a.begins_with("--shot="):
			shot_path = a.substr(7)
		if a.begins_with("--map="):
			map_arg = int(a.substr(6))
		if a.begins_with("--pu="):
			pu_arg = int(a.substr(5))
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
		if a.begins_with("--skin="):
			skin_arg = int(a.substr(7))
	api = APIManager.new()
	api.load_queue()
	load_best()
	load_settings()
	api.guest_login()
	fb_init()
	if online_mode:
		call_deferred("fb_connect")
	if pu_arg >= 0:
		starter_pu = pu_arg
		wallet = maxi(wallet, 100)
	if skin_arg >= 0:
		equipped = clampi(skin_arg, 0, SKINS.size() - 1)
		view_pre = -1
		if player != null:
			apply_skin()
	if map_arg >= 0:
		cur_map = clampi(map_arg, 0, 11)
	if mode_arg >= 0:
		cur_mode = clampi(mode_arg, 0, MODES.size() - 1)
	build_world()
	build_player()
	build_ui()
	build_audio()
	apply_settings()
	admob_init()
	if not signed_in and ui_open == "" and not autotest:
		open_login()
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
	var _sf_ok := cf.load("user://settings.cfg") == OK
	if _sf_ok:
		music_on = bool(cf.get_value("a", "music_on", true))
		music_vol = float(cf.get_value("a", "music_vol", 0.6))
		sfx_vol = float(cf.get_value("a", "sfx_vol", 0.9))
		sfx_mute = bool(cf.get_value("a", "sfx_mute", false))
		preset = clampi(int(cf.get_value("g", "preset", 1)), 0, 2)
		gfx = clampi(int(cf.get_value("g", "gfx", 0)), 0, 3)
		rain_force = bool(cf.get_value("g", "rain", false))
		tilt_on = bool(cf.get_value("g", "tilt", false))
		pads_on = bool(cf.get_value("g", "pads", false))
		steer_sens = clampf(float(cf.get_value("g", "steer_sens", 1.0)), 0.4, 2.0)
		haptics_on = bool(cf.get_value("g", "haptics", true))
		cur_map = clampi(int(cf.get_value("p", "map", 0)), 0, 11)
		cur_mode = clampi(int(cf.get_value("p", "mode", 0)), 0, MODES.size() - 1)
		best_mode = cf.get_value("p", "best_mode", [0, 0, 0, 0, 0])
		wallet = int(cf.get_value("p", "wallet", 0))
		total_dist = float(cf.get_value("p", "total_dist", 0.0))
		best_combo = int(cf.get_value("p", "best_combo", 0))
		unlocked = cf.get_value("p", "unlocked", [0])
		equipped = int(cf.get_value("p", "equipped", 0))
		skin_var = cf.get_value("p", "skin_var", [])
		online_mode = bool(cf.get_value("p", "online", true))
		ads_mock = bool(cf.get_value("a", "ads_mock", true))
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
		spin_day = int(cf.get_value("e", "spin_day", 0))
		royale_vouchers = int(cf.get_value("e", "royale_vouchers", 0))
		starter_pu = int(cf.get_value("e", "starter_pu", -1))
		pu_lvl = cf.get_value("e", "pu_lvl", [0, 0, 0, 0, 0, 0])
		pname = str(cf.get_value("e", "pname", "You"))
		signed_in = bool(cf.get_value("e", "signed_in", false))
		login_provider = str(cf.get_value("e", "login_provider", ""))
		likes = int(cf.get_value("e", "likes", 0))
		title_eq = int(cf.get_value("e", "title_eq", 0))
		first_bonus = cf.get_value("e", "first_bonus", [])
		weekly_till = int(cf.get_value("e", "weekly_till", 0))
		weekly_day = int(cf.get_value("e", "weekly_day", 0))
		wins_total = int(cf.get_value("e", "wins_total", 0))
		entries_unl = cf.get_value("e", "entries_unl", [0])
		entry_eq = clampi(int(cf.get_value("e", "entry_eq", 0)), 0, 3)
	if not _sf_ok:
		gfx = gfx_auto_tier()
	if country == "":
		var loc := OS.get_locale()
		country = loc.get_slice("_", 1).to_upper() if loc.contains("_") else "IN"
		if country.length() != 2:
			country = "IN"
	if not unlocked.has(0):
		unlocked.append(0)
	while best_map.size() < 12:
		best_map.append(0)
	while best_mode.size() < 13:
		best_mode.append(0)
	while pu_lvl.size() < 6:
		pu_lvl.append(0)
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
	cf.set_value("g", "rain", rain_force)
	cf.set_value("g", "tilt", tilt_on)
	cf.set_value("g", "pads", pads_on)
	cf.set_value("g", "steer_sens", steer_sens)
	cf.set_value("g", "haptics", haptics_on)
	cf.set_value("p", "map", cur_map)
	cf.set_value("p", "mode", cur_mode)
	cf.set_value("p", "best_mode", best_mode)
	cf.set_value("p", "wallet", wallet)
	cf.set_value("p", "total_dist", total_dist)
	cf.set_value("p", "best_combo", best_combo)
	cf.set_value("p", "unlocked", unlocked)
	cf.set_value("p", "equipped", equipped)
	cf.set_value("p", "skin_var", skin_var)
	cf.set_value("p", "online", online_mode)
	cf.set_value("a", "ads_mock", ads_mock)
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
	cf.set_value("e", "spin_day", spin_day)
	cf.set_value("e", "royale_vouchers", royale_vouchers)
	cf.set_value("e", "starter_pu", starter_pu)
	cf.set_value("e", "pu_lvl", pu_lvl)
	cf.set_value("e", "pname", pname)
	cf.set_value("e", "signed_in", signed_in)
	cf.set_value("e", "login_provider", login_provider)
	cf.set_value("e", "likes", likes)
	cf.set_value("e", "title_eq", title_eq)
	cf.set_value("e", "first_bonus", first_bonus)
	cf.set_value("e", "weekly_till", weekly_till)
	cf.set_value("e", "weekly_day", weekly_day)
	cf.set_value("e", "wins_total", wins_total)
	cf.set_value("e", "entries_unl", entries_unl)
	cf.set_value("e", "entry_eq", entry_eq)
	cf.save("user://settings.cfg")


func apply_settings() -> void:
	if music:
		music.volume_db = linear_to_db(maxf(music_vol, 0.0001)) - 10.0
		if music_on and not music.playing:
			music.play()
		if not music_on:
			music.stop()
	if sun:
		sun.shadow_enabled = (gfx >= 2)
		sun.directional_shadow_max_distance = 70.0
	get_viewport().msaa_3d = Viewport.MSAA_4X if gfx >= 3 else (Viewport.MSAA_2X if gfx == 2 else Viewport.MSAA_DISABLED)
	if petals:
		petals.amount = PETAL_N[gfx]
	if gfx_btn:
		gfx_btn.text = "Graphics: " + GFX_NAMES[gfx]
	gfx_apply()


func save_best() -> void:
	var cf := ConfigFile.new()
	cf.set_value("s", "best", best)
	cf.save("user://best.cfg")


func mat(c: Color, glow := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.70
	m.metallic = 0.06
	m.metallic_specular = 0.5
	m.rim_enabled = true
	m.rim = 0.25
	m.rim_tint = 0.5
	if gfx >= 2 and gfx_norm_tex == null:
		gfx_norm()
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
	# phase 7: small props cull at 130 m, landmarks stay to 220 m
	mi.visibility_range_end = (130.0 if size.length() < 4.0 else 220.0) * vis_mul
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
	# phase 7: small props cull at 130 m, landmarks stay to 220 m
	mi.visibility_range_end = 130.0 if r < 1.0 else 220.0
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
	# phase 7: small props cull at 130 m, landmarks stay to 220 m
	mi.visibility_range_end = 130.0 if h < 5.0 else 220.0
	parent.add_child(mi)
	return mi


func make_shaders() -> void:
	water_shader = Shader.new()
	water_shader.code = """shader_type spatial;
render_mode cull_disabled;
uniform vec4 c1 : source_color = vec4(0.08, 0.62, 0.95, 1.0);
uniform vec4 c2 : source_color = vec4(0.1, 0.88, 0.9, 1.0);
uniform sampler2D refl_tex : hint_default_black, filter_linear;
uniform float refl_amt = 0.0;
uniform float wet = 0.0;
uniform float spark_amt = 1.0;
uniform vec4 sky_hi : source_color = vec4(0.55, 0.75, 1.0, 1.0);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float r = sin(wp.x * 1.7 + TIME * 1.5) * sin(wp.z * 0.6 - TIME * 2.5) + sin(wp.z * 2.3 - TIME * 3.0 + wp.x) * 0.5;
	vec3 col = mix(c1.rgb, c2.rgb, r * 0.25 + 0.5);
	float e = abs(UV.x - 0.5) * 2.0;
	float foam = smoothstep(0.8, 0.96, e + 0.04 * sin(wp.z * 3.0 + TIME * 2.0));
	float spark = pow(max(sin(wp.x * 9.0 + TIME * 4.0) * sin(wp.z * 7.0 - TIME * 3.0), 0.0), 8.0);
	ALBEDO = mix(col, vec3(1.0), foam);
	EMISSION = col * 0.15 + vec3(spark * 0.8 * spark_amt);
	ROUGHNESS = mix(0.25, 0.08, wet);
	SPECULAR = 0.8;
	// planar reflection: the mirror camera renders the world upside down from
	// under the water plane, so the sample is flipped on both axes
	vec3 V = normalize(CAMERA_POSITION_WORLD - wp);
	float fres = pow(1.0 - clamp(V.y, 0.0, 1.0), 5.0);
	vec3 sky = mix(sky_hi.rgb, col, 0.75);
	vec2 ruv = vec2(1.0 - SCREEN_UV.x, 1.0 - SCREEN_UV.y);
	vec3 rs = texture(refl_tex, ruv).rgb * 0.65;
	vec3 refl = mix(sky, rs, refl_amt);
	float ra = clamp(fres * (0.15 + 0.45 * wet) + refl_amt * 0.10, 0.0, 0.35);
	ALBEDO = mix(ALBEDO, refl, ra);
	EMISSION += refl * ra * 0.06;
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
	m.set_shader_parameter("refl_amt", REFL_AMT if (gfx >= 2 and refl_vp != null) else 0.0)
	m.set_shader_parameter("wet", 0.9 if gfx_wet() else 0.25)
	if refl_vp != null:
		m.set_shader_parameter("refl_tex", refl_vp.get_texture())
	gfx_water_mats.append(m)
	while gfx_water_mats.size() > 64:
		gfx_water_mats.pop_front()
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
	elif cur_map == 8:
		m.set_shader_parameter("c1", Color(0.06, 0.32, 0.55))
		m.set_shader_parameter("c2", Color(0.45, 0.98, 0.95))
	elif cur_map == 9:
		m.set_shader_parameter("c1", Color(0.04, 0.17, 0.14))
		m.set_shader_parameter("c2", Color(0.19, 0.47, 0.37))
		m.set_shader_parameter("spark_amt", 0.12)
		m.set_shader_parameter("sky_hi", Color(0.13, 0.27, 0.20))
	elif cur_map == 10:
		m.set_shader_parameter("c1", Color(0.05, 0.09, 0.26))
		m.set_shader_parameter("c2", Color(0.34, 0.72, 0.95))
		m.set_shader_parameter("spark_amt", 0.45)
		m.set_shader_parameter("sky_hi", Color(0.30, 0.26, 0.55))
	elif cur_map == 11:
		m.set_shader_parameter("c1", Color(0.02, 0.10, 0.14))
		m.set_shader_parameter("c2", Color(0.28, 0.70, 0.78))
		m.set_shader_parameter("spark_amt", 0.55)
		m.set_shader_parameter("sky_hi", Color(0.16, 0.26, 0.32))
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
	if preset >= 1:
		env.glow_enabled = true
		env.glow_intensity = 0.7
		env.glow_bloom = 0.08
		env.glow_hdr_threshold = 0.9
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.15
	env.adjustment_contrast = 1.07
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, -35.0, 0.0)
	sun.light_energy = 1.0
	add_child(sun)
	cam = Camera3D.new()
	cam.fov = 56.0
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
	amb_update(z)
	gfx_zone(z)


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
	var brown := Color(0.31, 0.22, 0.17)
	body_a = add_sphere(rig, 0.55, Vector3(0, 0.62, 0.05), brown, Vector3(1.0, 0.9, 1.0))
	head_a = add_sphere(rig, 0.4, Vector3(0, 1.2, -0.1), brown)
	muzzle_a = add_sphere(rig, 0.2, Vector3(0, 1.1, -0.36), Color(0.95, 0.7, 0.6), Vector3(1.0, 0.8, 0.9))
	for mm in [body_a, head_a]:
		if mm.material_override is StandardMaterial3D:
			var fsm := mm.material_override as StandardMaterial3D
			fsm.roughness = 0.46
			fsm.metallic_specular = 0.72
			fsm.rim = 0.42
			fsm.rim_tint = 0.62
	if muzzle_a.material_override is StandardMaterial3D:
		var mzm := muzzle_a.material_override as StandardMaterial3D
		mzm.roughness = 0.62
		mzm.metallic_specular = 0.34
	nose_a = add_sphere(rig, 0.1, Vector3(0, 1.15, -0.54), Color(1.0, 0.55, 0.65))
	# eyes: 0.078 / 0.038 instead of 0.07 / 0.035, so a blink still reads at phone size.
	# Same centres and same proportions; only the spheres are a touch bigger.
	eye_whites = [
		add_sphere(rig, 0.078, Vector3(-0.15, 1.35, -0.34), Color(1, 1, 1)),
		add_sphere(rig, 0.078, Vector3(0.15, 1.35, -0.34), Color(1, 1, 1)),
	]
	eye_pupils = [
		add_sphere(rig, 0.038, Vector3(-0.15, 1.35, -0.40), Color(0, 0, 0)),
		add_sphere(rig, 0.038, Vector3(0.15, 1.35, -0.40), Color(0, 0, 0)),
	]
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
	dust_fx = CPUParticles3D.new()
	dust_fx.amount = 10
	dust_fx.lifetime = 0.45
	dust_fx.one_shot = true
	dust_fx.explosiveness = 1.0
	dust_fx.direction = Vector3(0, 1, 0)
	dust_fx.spread = 55.0
	dust_fx.initial_velocity_min = 1.5
	dust_fx.initial_velocity_max = 4.0
	dust_fx.gravity = Vector3(0, -5, 0)
	dust_fx.mesh = fm
	dust_fx.material_override = mat(Color(0.85, 0.78, 0.62), 0.0)
	dust_fx.emitting = false
	player.add_child(dust_fx)
	dust_fx.position = Vector3(0, 0.1, -0.5)
	apply_skin()


func set_col(mi: MeshInstance3D, c: Color) -> void:
	var m := mi.material_override as StandardMaterial3D
	m.albedo_color = c


func view_skin() -> int:
	return view_pre if view_pre >= 0 else equipped


func try_skin(i: int) -> void:
	view_pre = i
	apply_skin()
	lobby_recolor()
	emote_id = 4
	emote_dur = 2.0
	emote_t = 2.0
	play_sfx("coin", -4.0)
	refresh_skins()


func emote_pressed() -> void:
	play_sfx("ui")
	refresh_emotes()
	open_modal(emote_panel)


func play_emote(i: int) -> void:
	emote_id = i
	emote_dur = EMOTE_DUR[i]
	emote_t = emote_dur
	burst(Color(1.0, 0.6, 1.0))
	dust()
	shake = maxf(shake, 0.25)
	if cur_modal == emote_panel:
		close_modal()
	play_sfx(EMOTE_SFX[i], -3.0)
	burst(EMOTE_COL[i])
	if net_state == 2:
		ws.send_text(JSON.stringify({"t": "state", "pos": [0, 0, 0], "yaw": 0.0, "anim": "emote", "emote": i}))


func entry_lock_label(i: int) -> String:
	match i:
		1:
			return "Slide Pass free tier 10"
		2:
			return "Slide Pass free tier 20"
		3:
			return "Slide Pass PREMIUM tier 3"
	return ""


func build_emotes(layer: Node) -> void:
	var r := make_modal(layer, "EMOTES & ENTRY", 860, 660, true)
	emote_panel = r[0]
	emote_box = r[1]
	emote_panel.anchor_left = 1.0
	emote_panel.anchor_right = 1.0
	emote_panel.offset_right = -ins_r
	emote_panel.offset_left = -ins_r - 640.0
	emote_panel.custom_minimum_size = Vector2(640, 640)
	emote_panel.anchor_top = 0.045
	emote_panel.anchor_bottom = 0.655


func refresh_emotes() -> void:
	clear_box(emote_box)
	var h := Label.new()
	h.text = "Pick an emote. It plays live on your character."
	h.add_theme_font_size_override("font_size", 15)
	h.add_theme_color_override("font_color", UK_MUTED)
	emote_box.add_child(h)
	for i in range(EMOTES.size()):
		var card := PanelContainer.new()
		var csb := StyleBoxFlat.new()
		csb.bg_color = Color(1, 1, 1, 0.05)
		csb.border_color = Color(EMOTE_COL[i].r, EMOTE_COL[i].g, EMOTE_COL[i].b, 0.35)
		csb.set_border_width_all(1)
		csb.set_corner_radius_all(18)
		csb.content_margin_left = 12
		csb.content_margin_right = 12
		csb.content_margin_top = 10
		csb.content_margin_bottom = 10
		card.add_theme_stylebox_override("panel", csb)
		emote_box.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)
		row.add_child(badge_icon(EMOTE_COL[i], EMOTE_ICON[i]))
		var l := Label.new()
		l.text = "%s\n%s" % [EMOTES[i][0], EMOTES[i][1]]
		l.add_theme_font_size_override("font_size", 18)
		l.add_theme_color_override("font_color", UK_TEXT)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(l)
		var b := Button.new()
		b.text = "PLAY"
		b.add_theme_font_size_override("font_size", 15)
		b.custom_minimum_size = Vector2(120, 44)
		var bsb := StyleBoxFlat.new()
		bsb.bg_color = Color(EMOTE_COL[i].r, EMOTE_COL[i].g, EMOTE_COL[i].b, 0.18)
		bsb.border_color = Color(EMOTE_COL[i].r, EMOTE_COL[i].g, EMOTE_COL[i].b, 0.55)
		bsb.set_border_width_all(1)
		bsb.set_corner_radius_all(999)
		b.add_theme_stylebox_override("normal", bsb)
		b.add_theme_stylebox_override("hover", bsb)
		b.add_theme_color_override("font_color", UK_TEXT)
		b.pressed.connect(play_emote.bind(i))
		row.add_child(b)
	var h2 := Label.new()
	h2.text = "SQUAD ENTRY ANIMATION - plays when you or a teammate joins the room"
	h2.add_theme_font_size_override("font_size", 15)
	h2.add_theme_color_override("font_color", UK_MUTED)
	emote_box.add_child(h2)
	for i in range(ENTRY_A.size()):
		var card2 := PanelContainer.new()
		var csb2 := StyleBoxFlat.new()
		var unl2 := entries_unl.has(i)
		csb2.bg_color = Color(1, 1, 1, 0.05) if unl2 else Color(1, 1, 1, 0.03)
		csb2.border_color = Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.45) if entry_eq == i else Color(1, 1, 1, 0.10)
		csb2.set_border_width_all(1)
		csb2.set_corner_radius_all(18)
		csb2.content_margin_left = 12
		csb2.content_margin_right = 12
		csb2.content_margin_top = 10
		csb2.content_margin_bottom = 10
		card2.add_theme_stylebox_override("panel", csb2)
		if not unl2:
			card2.modulate = Color(1, 1, 1, 0.62)
		emote_box.add_child(card2)
		var row2 := HBoxContainer.new()
		row2.add_theme_constant_override("separation", 10)
		card2.add_child(row2)
		var l2 := Label.new()
		var lock := ""
		if not unl2:
			lock = "  [locked: " + entry_lock_label(i) + "]"
		l2.text = "%s\n%s%s" % [ENTRY_A[i][0], ENTRY_A[i][1], lock]
		l2.add_theme_font_size_override("font_size", 18)
		l2.add_theme_color_override("font_color", UK_TEXT)
		l2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row2.add_child(l2)
		var b2 := Button.new()
		b2.add_theme_font_size_override("font_size", 15)
		b2.custom_minimum_size = Vector2(120, 44)
		var b2s := StyleBoxFlat.new()
		b2s.bg_color = Color(1, 1, 1, 0.06)
		b2s.border_color = Color(1, 1, 1, 0.10)
		b2s.set_border_width_all(1)
		b2s.set_corner_radius_all(999)
		b2.add_theme_stylebox_override("normal", b2s)
		b2.add_theme_stylebox_override("hover", b2s)
		b2.add_theme_stylebox_override("disabled", b2s)
		b2.add_theme_color_override("font_disabled_color", UK_MUTED)
		if entry_eq == i:
			b2.text = "ACTIVE"
			b2.disabled = true
			var b2a := StyleBoxFlat.new()
			b2a.bg_color = Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.22)
			b2a.border_color = Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.55)
			b2a.set_border_width_all(1)
			b2a.set_corner_radius_all(999)
			b2.add_theme_stylebox_override("disabled", b2a)
			b2.add_theme_color_override("font_disabled_color", UK_CYAN)
		elif unl2:
			b2.text = "SELECT"
			var b2g := StyleBoxFlat.new()
			b2g.bg_color = UK_GOLD
			b2g.set_corner_radius_all(999)
			b2g.shadow_color = Color(UK_GOLD.r, UK_GOLD.g, UK_GOLD.b, 0.45)
			b2g.shadow_size = 6
			b2.add_theme_stylebox_override("normal", b2g)
			b2.add_theme_stylebox_override("hover", b2g)
			b2.add_theme_color_override("font_color", Color(0.1, 0.08, 0.0))
			b2.pressed.connect(func() -> void:
				entry_eq = i
				save_settings()
				play_sfx("ui")
				refresh_emotes())
		else:
			b2.text = "Locked"
			b2.disabled = true
		row2.add_child(b2)


func entry_start() -> void:
	entry_t = ENTRY_DUR
	entry_pop = false
	match entry_eq:
		0:
			play_sfx("whoosh", -4.0)
		1:
			play_sfx("boost", -6.0)
		2:
			play_sfx("whoosh", -4.0)
		3:
			play_sfx("coin", -4.0)


const SKIN_VAR_NAMES := ["Original", "Frost", "Sunset"]


func skin_variant_col(c: Color, v: int) -> Color:
	if v <= 0:
		return c
	var h: float = c.h
	var s: float = c.s
	var val: float = c.v
	if v == 1:
		h = fposmod(h + 0.52, 1.0)
		s = clampf(s * 0.85, 0.0, 1.0)
		val = clampf(val * 1.08, 0.05, 1.0)
	else:
		h = fposmod(h + 0.08, 1.0)
		s = clampf(s * 1.1, 0.0, 1.0)
	return Color.from_hsv(h, s, val)


func skin_at(i: int) -> Dictionary:
	var sk: Dictionary = SKINS[i].duplicate()
	var v := 0
	if i < skin_var.size():
		v = int(skin_var[i]) % 3
	if v > 0:
		sk["body"] = skin_variant_col(sk["body"], v)
		sk["belly"] = skin_variant_col(sk["belly"], v)
		sk["ear"] = skin_variant_col(sk["ear"], v)
		sk["n"] = str(sk["n"]) + " (" + SKIN_VAR_NAMES[v] + ")"
	return sk


func apply_skin() -> void:
	var sk: Dictionary = skin_at(view_skin())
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
	var gr: int = int(sk.get("gear", 0))
	if gr == 1:
		ear_nodes.append(add_box(rig, Vector3(0.85, 0.14, 0.6), Vector3(0, 1.42, -0.05), Color(0.9, 0.15, 0.2)))
		var t1 := add_box(rig, Vector3(0.1, 0.4, 0.05), Vector3(0.18, 1.35, 0.42), Color(0.9, 0.15, 0.2))
		t1.rotation.x = 0.6
		ear_nodes.append(t1)
		var t2 := add_box(rig, Vector3(0.1, 0.34, 0.05), Vector3(-0.14, 1.32, 0.44), Color(0.7, 0.1, 0.15))
		t2.rotation.x = 0.75
		ear_nodes.append(t2)
	elif gr == 2:
		var visor := add_box(rig, Vector3(0.62, 0.16, 0.12), Vector3(0, 1.32, -0.42), Color(0.0, 0.9, 1.0))
		visor.material_override = mat(Color(0.0, 0.9, 1.0), 1.8)
		ear_nodes.append(visor)
	elif gr == 3:
		ear_nodes.append(add_box(rig, Vector3(0.24, 0.14, 0.08), Vector3(-0.16, 1.32, -0.4), Color(0.08, 0.08, 0.1)))
		ear_nodes.append(add_box(rig, Vector3(0.24, 0.14, 0.08), Vector3(0.16, 1.32, -0.4), Color(0.08, 0.08, 0.1)))
		var tuft := add_cyl(rig, 0.16, 0.02, 0.3, Vector3(0, 1.62, -0.05), Color(1.0, 0.9, 0.4))
		tuft.rotation.z = 0.3
		ear_nodes.append(tuft)
	elif gr == 4:
		for ti in range(3):
			var ang := (float(ti) - 1.0) * 0.5
			var tail := add_cyl(rig, 0.16, 0.03, 0.7, Vector3(sin(ang) * 0.5, 0.75, 0.55 + absf(ang) * 0.1), Color(0.95, 0.93, 0.88))
			tail.rotation.x = -1.1
			tail.rotation.z = -ang * 0.7
			ear_nodes.append(tail)
	elif gr == 5:
		ear_nodes.append(add_sphere(rig, 0.5, Vector3(0, 1.3, 0.14), Color(0.45, 0.28, 0.15), Vector3(1.0, 0.9, 0.9)))
		ear_nodes.append(add_box(rig, Vector3(0.7, 0.16, 0.5), Vector3(0, 0.98, 0.1), Color(1.0, 0.7, 0.2)))
	elif gr == 6:
		var ant := add_cyl(rig, 0.02, 0.02, 0.35, Vector3(0.2, 1.75, 0.0), Color(0.4, 0.45, 0.5))
		ear_nodes.append(ant)
		var tip := add_sphere(rig, 0.06, Vector3(0.2, 1.95, 0.0), Color(0.2, 1.0, 0.5))
		tip.material_override = mat(Color(0.2, 1.0, 0.5), 2.0)
		ear_nodes.append(tip)
		ear_nodes.append(add_box(rig, Vector3(0.4, 0.3, 0.1), Vector3(0, 0.7, -0.5), Color(0.3, 0.35, 0.4)))
	var pm_id: int = int(sk.get("prem", -1))
	var bsc := Vector3(1.0, 0.9, 1.0)
	var hsc := Vector3.ONE
	match pm_id:
		0:
			bsc = Vector3(1.06, 0.92, 1.14)
		1:
			bsc = Vector3(1.0, 0.94, 1.0)
			hsc = Vector3(1.02, 1.02, 1.02)
		2:
			bsc = Vector3(1.10, 1.0, 1.02)
			hsc = Vector3(0.94, 0.94, 0.94)
		3:
			bsc = Vector3(1.0, 0.94, 1.0)
		4:
			bsc = Vector3(1.08, 0.96, 1.04)
		5:
			bsc = Vector3(1.04, 0.98, 1.02)
		6:
			bsc = Vector3(1.02, 0.98, 1.06)
		7:
			bsc = Vector3(0.96, 1.02, 1.0)
			hsc = Vector3(1.04, 1.04, 1.04)
	body_a.scale = bsc
	head_a.scale = hsc
	if pm_id >= 0:
		premium_parts(pm_id, sk)


func premium_parts(mid: int, sk: Dictionary) -> void:
	var acc: Color = sk["stripe"]
	var acc2: Color = sk["nose"]
	var dark := Color(0.08, 0.08, 0.12)
	match mid:
		0:
			# Aqua Dragon: head horns, dorsal spines, tail fin, snout, cheek fins
			for sd in [-1.0, 1.0]:
				var horn := add_cyl(rig, 0.09, 0.0, 0.48, Vector3(float(sd) * 0.26, 1.68, 0.02), acc)
				horn.rotation.z = -float(sd) * 0.30
				ear_nodes.append(horn)
				var cheek := add_box(rig, Vector3(0.26, 0.08, 0.18), Vector3(float(sd) * 0.40, 1.12, 0.06), acc)
				cheek.rotation.y = float(sd) * 0.5
				ear_nodes.append(cheek)
			for i in range(3):
				var spn := add_cyl(rig, 0.13 - float(i) * 0.02, 0.0, 0.44 - float(i) * 0.07, Vector3(0, 1.02 - float(i) * 0.22, 0.46), acc)
				spn.rotation.x = -0.55
				ear_nodes.append(spn)
			var tailf := add_box(rig, Vector3(0.62, 0.08, 0.36), Vector3(0, 0.46, 0.68), acc)
			tailf.rotation.x = -0.45
			ear_nodes.append(tailf)
			var snout := add_cyl(rig, 0.15, 0.05, 0.30, Vector3(0, 1.05, -0.52), sk["belly"])
			snout.rotation.x = PI * 0.5
			ear_nodes.append(snout)
		1:
			# Galaxy Mole: antenna with a glowing orb, flat halo ring, star specks
			var ant2 := add_cyl(rig, 0.040, 0.040, 0.40, Vector3(0, 1.78, 0.0), Color(0.75, 0.45, 0.95))
			ear_nodes.append(ant2)
			var orb := add_sphere(rig, 0.155, Vector3(0, 2.06, 0.0), Color(1.0, 0.30, 0.95))
			orb.material_override = mat(Color(1.0, 0.30, 0.95), 3.2)
			ear_nodes.append(orb)
			var halo := add_cyl(rig, 0.62, 0.46, 0.070, Vector3(0, 1.70, 0), Color(0.50, 0.10, 1.0))
			halo.material_override = mat(Color(0.50, 0.10, 1.0), 2.6)
			ear_nodes.append(halo)
			var stars := [Vector3(-0.30, 0.95, -0.38), Vector3(0.26, 0.78, -0.42), Vector3(-0.18, 0.52, -0.44), Vector3(0.34, 1.06, -0.24), Vector3(-0.40, 0.66, -0.16), Vector3(0.10, 0.40, -0.40)]
			for sp in stars:
				var st2 := add_sphere(rig, 0.035, sp, Color(1.0, 0.95, 1.0))
				st2.material_override = mat(Color(1.0, 0.95, 1.0), 2.4)
				ear_nodes.append(st2)
		2:
			# Royal Penguin: beak, white belly patch, flippers, crown, feet
			var beak := add_cyl(rig, 0.11, 0.0, 0.24, Vector3(0, 1.10, -0.50), acc2)
			beak.rotation.x = PI * 0.5
			ear_nodes.append(beak)
			var patch := add_sphere(rig, 0.44, Vector3(0, 0.60, -0.14), sk["belly"], Vector3(0.80, 0.88, 0.46))
			ear_nodes.append(patch)
			for sd2 in [-1.0, 1.0]:
				var flip := add_box(rig, Vector3(0.10, 0.52, 0.30), Vector3(float(sd2) * 0.60, 0.62, 0.04), sk["body"])
				flip.rotation.z = float(sd2) * 0.22
				ear_nodes.append(flip)
				var foot := add_box(rig, Vector3(0.22, 0.07, 0.30), Vector3(float(sd2) * 0.22, 0.20, -0.28), acc2)
				ear_nodes.append(foot)
			for ck in range(3):
				var spike := add_cyl(rig, 0.07, 0.0, 0.18, Vector3((float(ck) - 1.0) * 0.14, 1.66, -0.04), acc)
				ear_nodes.append(spike)
		3:
			# Cyber Ninja Mole: helmet, glowing visor, shoulder pads, katana, belt
			var helm := add_sphere(rig, 0.42, Vector3(0, 1.24, 0.02), sk["body"], Vector3(1.04, 0.98, 1.04))
			ear_nodes.append(helm)
			var visor2 := add_box(rig, Vector3(0.52, 0.12, 0.06), Vector3(0, 1.26, -0.42), Color(0.2, 0.95, 1.0))
			visor2.material_override = mat(Color(0.2, 0.95, 1.0), 2.4)
			ear_nodes.append(visor2)
			for sd3 in [-1.0, 1.0]:
				var pad := add_box(rig, Vector3(0.26, 0.14, 0.34), Vector3(float(sd3) * 0.50, 1.00, 0.0), dark)
				pad.rotation.z = -float(sd3) * 0.18
				ear_nodes.append(pad)
			var blade := add_box(rig, Vector3(0.05, 0.92, 0.05), Vector3(0.30, 1.06, 0.44), Color(0.85, 0.90, 1.0))
			blade.rotation.z = 0.52
			ear_nodes.append(blade)
			var hilt := add_box(rig, Vector3(0.07, 0.22, 0.07), Vector3(0.06, 0.62, 0.44), acc)
			hilt.rotation.z = 0.52
			ear_nodes.append(hilt)
			var belt := add_box(rig, Vector3(0.92, 0.10, 0.72), Vector3(0, 0.50, 0.05), acc)
			ear_nodes.append(belt)
		4:
			# Golden Emperor: crown with spikes, cape, medallion, collar
			var band := add_cyl(rig, 0.30, 0.34, 0.14, Vector3(0, 1.66, -0.02), acc)
			band.material_override = mat(acc, 1.4)
			ear_nodes.append(band)
			for ck2 in range(5):
				var pk := add_cyl(rig, 0.055, 0.0, 0.20, Vector3((float(ck2) - 2.0) * 0.12, 1.80, -0.02), acc)
				pk.material_override = mat(acc, 1.4)
				ear_nodes.append(pk)
			var cape := add_box(rig, Vector3(0.94, 0.86, 0.07), Vector3(0, 0.68, 0.52), Color(0.62, 0.08, 0.14))
			cape.rotation.x = 0.16
			ear_nodes.append(cape)
			var med := add_sphere(rig, 0.10, Vector3(0, 0.94, -0.46), acc)
			med.material_override = mat(acc, 2.0)
			ear_nodes.append(med)
			var collar := add_box(rig, Vector3(1.02, 0.12, 0.56), Vector3(0, 1.00, 0.04), acc)
			ear_nodes.append(collar)
		5:
			# Crystal Guardian: shoulder and back shards, chest gem, helm ridge
			var spots := [Vector3(-0.64, 1.02, 0.10), Vector3(0.64, 1.02, 0.10), Vector3(0, 1.06, 0.56)]
			for sp2 in spots:
				var shard := add_cyl(rig, 0.175, 0.0, 0.86, sp2, Color(0.45, 0.90, 1.0))
				shard.rotation.z = (sp2.x) * 0.55
				shard.material_override = mat(Color(0.45, 0.90, 1.0), 1.5)
				ear_nodes.append(shard)
			var gem := add_sphere(rig, 0.12, Vector3(0, 0.90, -0.48), Color(0.70, 1.0, 1.0))
			gem.material_override = mat(Color(0.70, 1.0, 1.0), 2.6)
			ear_nodes.append(gem)
			var ridge := add_box(rig, Vector3(0.10, 0.34, 0.52), Vector3(0, 1.44, -0.10), Color(0.65, 0.95, 1.0))
			ridge.material_override = mat(Color(0.65, 0.95, 1.0), 1.8)
			ear_nodes.append(ridge)
		6:
			# Tropical Explorer: safari hat, backpack, necklace, shorts
			var brim := add_cyl(rig, 0.44, 0.44, 0.05, Vector3(0, 1.54, 0), Color(0.82, 0.72, 0.48))
			ear_nodes.append(brim)
			var crown2 := add_cyl(rig, 0.26, 0.24, 0.20, Vector3(0, 1.64, 0), Color(0.86, 0.76, 0.52))
			ear_nodes.append(crown2)
			var bandh := add_cyl(rig, 0.27, 0.27, 0.05, Vector3(0, 1.57, 0), Color(0.45, 0.32, 0.18))
			ear_nodes.append(bandh)
			var pack := add_box(rig, Vector3(0.52, 0.52, 0.32), Vector3(0, 0.78, 0.50), Color(0.42, 0.32, 0.20))
			ear_nodes.append(pack)
			for sd4 in [-1.0, 1.0]:
				var strap := add_box(rig, Vector3(0.09, 0.62, 0.06), Vector3(float(sd4) * 0.26, 0.92, -0.34), Color(0.36, 0.27, 0.17))
				strap.rotation.x = 0.12
				ear_nodes.append(strap)
			for nk in range(3):
				var bead := add_sphere(rig, 0.055, Vector3((float(nk) - 1.0) * 0.16, 1.02 - absf(float(nk) - 1.0) * 0.05, -0.44), Color(0.30, 0.80, 0.45))
				ear_nodes.append(bead)
			var shorts := add_cyl(rig, 0.58, 0.60, 0.20, Vector3(0, 0.34, 0.02), Color(0.55, 0.48, 0.32))
			ear_nodes.append(shorts)
		7:
			# Shadow Phantom: hood, floating scarf, wisp tail, glowing eyes
			var hood := add_sphere(rig, 0.47, Vector3(0, 1.22, 0.10), Color(0.17, 0.13, 0.26), Vector3(1.06, 1.02, 1.06))
			ear_nodes.append(hood)
			var scarf := add_box(rig, Vector3(0.72, 0.11, 0.14), Vector3(0, 1.02, 0.44), Color(0.62, 0.20, 0.90))
			ear_nodes.append(scarf)
			var scarf2 := add_box(rig, Vector3(0.26, 0.10, 0.12), Vector3(0.34, 1.06, 0.60), Color(0.52, 0.16, 0.80))
			scarf2.rotation.z = 0.35
			ear_nodes.append(scarf2)
			for i2 in range(2):
				var wisp := add_cyl(rig, 0.18 - float(i2) * 0.05, 0.0, 0.42, Vector3((float(i2) - 0.5) * 0.30, 0.42 - float(i2) * 0.10, 0.44), Color(0.14, 0.10, 0.20))
				wisp.rotation.x = -0.7
				ear_nodes.append(wisp)
			for sd5 in [-1.0, 1.0]:
				var eyeg := add_sphere(rig, 0.088, Vector3(float(sd5) * 0.15, 1.35, -0.37), Color(0.85, 0.25, 1.0))
				eyeg.material_override = mat(Color(0.85, 0.25, 1.0), 2.8)
				ear_nodes.append(eyeg)


func build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	ui_layer = layer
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
	# the run HUD sits over bright snow and sky, so every readout gets a dark edge
	for hl in [hud_dist, hud_coin, hud_speed, hud_mode]:
		hl.add_theme_constant_override("outline_size", 9)
		hl.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.11, 0.92))
	hud_dist.add_theme_font_size_override("font_size", 46)
	hud_coin.add_theme_font_size_override("font_size", 44)
	pause_btn = Button.new()
	pause_btn.text = "II"
	pause_btn.add_theme_font_size_override("font_size", 32)
	pause_btn.add_theme_color_override("font_color", Color(0.92, 0.95, 1.0))
	pause_btn.add_theme_stylebox_override("normal", hud_pill(UK_CYAN, 0.10))
	pause_btn.add_theme_stylebox_override("hover", hud_pill(UK_CYAN, 0.18))
	pause_btn.add_theme_stylebox_override("pressed", hud_pill(UK_CYAN, 0.26))
	pause_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause_btn.size = Vector2(80, 70)
	pause_btn.position = Vector2(-104, 80)
	pause_btn.pressed.connect(toggle_pause)
	layer.add_child(pause_btn)
	restart_btn = Button.new()
	restart_btn.text = "R"
	restart_btn.add_theme_font_size_override("font_size", 32)
	restart_btn.add_theme_color_override("font_color", Color(0.92, 0.95, 1.0))
	restart_btn.add_theme_stylebox_override("normal", hud_pill(UK_CYAN, 0.10))
	restart_btn.add_theme_stylebox_override("hover", hud_pill(UK_CYAN, 0.18))
	restart_btn.add_theme_stylebox_override("pressed", hud_pill(UK_CYAN, 0.26))
	restart_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	restart_btn.size = Vector2(80, 70)
	restart_btn.position = Vector2(-194, 80)
	restart_btn.pressed.connect(func() -> void:
		if state == 1:
			start_game())
	layer.add_child(restart_btn)
	speed_bar = ProgressBar.new()
	speed_bar.show_percentage = false
	speed_bar.add_theme_stylebox_override("background", uk_bar_bg())
	speed_bar.add_theme_stylebox_override("fill", uk_bar_fill(UK_CYAN))
	speed_bar.size = Vector2(260, 16)
	speed_bar.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	speed_bar.position = Vector2(24, -90)
	layer.add_child(speed_bar)
	energy_bar = ProgressBar.new()
	energy_bar.show_percentage = false
	energy_bar.add_theme_stylebox_override("background", uk_bar_bg())
	energy_bar.add_theme_stylebox_override("fill", uk_bar_fill(UK_GOLD))
	energy_bar.max_value = 1.0
	energy_bar.size = Vector2(260, 12)
	energy_bar.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	energy_bar.position = Vector2(24, -106)
	energy_bar.modulate = Color(1.0, 0.85, 0.3)
	layer.add_child(energy_bar)
	boost_btn = Button.new()
	boost_btn.text = "BOOST"
	boost_btn.add_theme_font_size_override("font_size", 32)
	boost_btn.add_theme_color_override("font_color", Color(1.0, 0.97, 0.90))
	boost_btn.add_theme_stylebox_override("normal", hud_pill(UK_ORANGE, 0.34, true))
	boost_btn.add_theme_stylebox_override("hover", hud_pill(UK_ORANGE, 0.44, true))
	boost_btn.add_theme_stylebox_override("pressed", hud_pill(UK_ORANGE, 0.56, true))
	boost_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	boost_btn.size = Vector2(190, 110)
	boost_btn.position = Vector2(-214, -140)
	boost_btn.button_down.connect(do_dash)
	layer.add_child(boost_btn)
	# pause sheet: the run freezes behind a dim layer with the real controls
	pause_sheet = Control.new()
	pause_sheet.visible = false
	pause_sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(pause_sheet)
	var pdim := ColorRect.new()
	pdim.color = Color(0.02, 0.03, 0.08, 0.72)
	pdim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pdim.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_sheet.add_child(pdim)
	var pcard := PanelContainer.new()
	pcard.anchor_left = 0.5
	pcard.anchor_right = 0.5
	pcard.anchor_top = 0.5
	pcard.anchor_bottom = 0.5
	pcard.offset_left = -270
	pcard.offset_right = 270
	pcard.offset_top = -250
	pcard.offset_bottom = 250
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.07, 0.09, 0.16, 0.96)
	psb.border_color = UK_CYAN
	psb.set_border_width_all(3)
	psb.set_corner_radius_all(26)
	psb.shadow_color = Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.22)
	psb.shadow_size = 14
	psb.content_margin_left = 28
	psb.content_margin_right = 28
	psb.content_margin_top = 26
	psb.content_margin_bottom = 26
	pcard.add_theme_stylebox_override("panel", psb)
	pause_sheet.add_child(pcard)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 14)
	pcard.add_child(pv)
	var pttl := Label.new()
	pttl.text = "PAUSED"
	pttl.add_theme_font_size_override("font_size", 42)
	pttl.add_theme_color_override("font_color", UK_TEXT)
	pttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pv.add_child(pttl)
	var psub := Label.new()
	psub.text = "The run waits for you."
	psub.add_theme_font_size_override("font_size", 18)
	psub.add_theme_color_override("font_color", UK_MUTED)
	psub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pv.add_child(psub)
	var pres := Button.new()
	pres.text = "RESUME"
	pres.add_theme_font_size_override("font_size", 30)
	pres.add_theme_color_override("font_color", Color(1.0, 0.97, 0.90))
	pres.add_theme_stylebox_override("normal", hud_pill(UK_ORANGE, 0.34, true))
	pres.add_theme_stylebox_override("hover", hud_pill(UK_ORANGE, 0.44, true))
	pres.add_theme_stylebox_override("pressed", hud_pill(UK_ORANGE, 0.56, true))
	pres.custom_minimum_size = Vector2(0, 84)
	pres.pressed.connect(func() -> void:
		if paused:
			toggle_pause())
	pv.add_child(pres)
	for pr in [["RESTART", 1], ["SETTINGS", 2], ["LOBBY", 3]]:
		var pb: Button = Button.new()
		pb.text = str(pr[0])
		pb.add_theme_font_size_override("font_size", 26)
		pb.add_theme_color_override("font_color", UK_TEXT)
		pb.add_theme_stylebox_override("normal", hud_pill(UK_CYAN, 0.10))
		pb.add_theme_stylebox_override("hover", hud_pill(UK_CYAN, 0.18))
		pb.add_theme_stylebox_override("pressed", hud_pill(UK_CYAN, 0.26))
		pb.custom_minimum_size = Vector2(0, 70)
		pb.pressed.connect(pause_action.bind(int(pr[1])))
		pv.add_child(pb)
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
	hud_msg.add_theme_constant_override("line_spacing", 24)
	hud_msg.offset_top = 820.0
	hud_msg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hud_msg.offset_bottom = -170.0
	# the result headline gets its own label: at 46 px the reason line was the smallest
	# text on the crash card, which is the one screen every player sees every run
	over_title = make_label(layer, 96, Control.PRESET_FULL_RECT)
	over_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	over_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	over_title.offset_bottom = -520.0
	over_title.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.12))
	over_title.add_theme_constant_override("outline_size", 24)
	over_title.visible = false
	build_menu(layer)
	build_settings(layer)
	build_maps(layer)
	build_skins(layer)
	build_streak(layer)
	build_board(layer)
	build_emotes(layer)
	build_room(layer)
	build_friends(layer)
	build_ow_ui(layer)
	build_profile(layer)
	build_emote_wheel(layer)
	build_cine(layer)
	build_ad(layer)
	build_login(layer)


func buzz(ms: int) -> void:
	if haptics_on:
		Input.vibrate_handheld(ms)


func build_cine(layer: Node) -> void:
	for k in range(2):
		var bar := ColorRect.new()
		bar.color = Color(0, 0, 0, 0.92)
		bar.anchor_left = 0.0
		bar.anchor_right = 1.0
		if k == 0:
			bar.anchor_top = 0.0
			bar.anchor_bottom = 0.0
			bar.offset_top = 0.0
			bar.offset_bottom = 64.0
		else:
			bar.anchor_top = 1.0
			bar.anchor_bottom = 1.0
			bar.offset_top = -64.0
			bar.offset_bottom = 0.0
		bar.offset_left = 0.0
		bar.offset_right = 0.0
		bar.visible = false
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(bar)
		cine_bars.append(bar)
	cine_label = Label.new()
	cine_label.add_theme_font_size_override("font_size", 40)
	cine_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
	cine_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cine_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cine_label.anchor_left = 0.0
	cine_label.anchor_right = 1.0
	cine_label.anchor_top = 1.0
	cine_label.anchor_bottom = 1.0
	cine_label.offset_left = 0.0
	cine_label.offset_right = 0.0
	cine_label.offset_top = -150.0
	cine_label.offset_bottom = -80.0
	cine_label.visible = false
	cine_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(cine_label)


func start_cine(label: String, map_i := -1, mode_i := -1) -> void:
	cine_prev = cur_modal
	if cine_prev:
		cine_prev.visible = false
		cur_modal = null
	if map_i >= 0 and map_i != cur_map:
		cine_prev_map = cur_map
		cur_map = map_i
	cine_mode_i = mode_i
	reset_game()
	if map_i >= 0:
		set_zone_look(map_i, 1.0)
	for ci in range(6):
		if not chunks.has(ci):
			spawn_chunk(ci)
	cine_t = cine_dur
	for b in cine_bars:
		b.visible = true
	if cine_label:
		cine_label.text = label
		cine_label.visible = true


func cine_camera(delta: float) -> void:
	var p := 1.0 - cine_t / cine_dur
	if cine_mode_i == 2:
		var ang := p * TAU * 0.75 - PI * 0.5
		cam.position = ARENA + Vector3(sin(ang) * 26.0, 11.0 + sin(p * PI) * 4.0, cos(ang) * 26.0)
		cam.look_at(ARENA + Vector3(0, 1.5, 0))
	elif cine_mode_i == 5:
		var ang2 := p * TAU * 0.75 - PI * 0.5
		cam.position = OW + Vector3(sin(ang2) * 34.0, 12.0 + sin(p * PI) * 5.0, cos(ang2) * 34.0)
		cam.look_at(OW + Vector3(0, 1.5, 0))
	else:
		var z := -6.0 - p * 150.0
		cam.position = Vector3(curve(z), hgt(z) + 5.0, z + 9.0)
		cam.look_at(Vector3(curve(z - 10.0), hgt(z - 10.0) + 1.6, z - 10.0))


func lan_start() -> void:
	if lan_udp == null:
		lan_udp = PacketPeerUDP.new()
		lan_udp.set_broadcast_enabled(true)
		lan_udp.bind(47475)
	lan_beacon_t = 0.0
	lan_refresh()


func lan_refresh() -> void:
	if lan_status == null or lan_list_box == null:
		return
	clear_box(lan_list_box)
	var found := false
	var now := Time.get_unix_time_from_system()
	for ip in net_lan.keys():
		var e: Dictionary = net_lan[ip]
		if now - float(e["t"]) > 12.0:
			continue
		found = true
		var rcard := PanelContainer.new()
		var rsb := StyleBoxFlat.new()
		rsb.bg_color = Color(1, 1, 1, 0.05)
		rsb.border_color = Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.25)
		rsb.set_border_width_all(1)
		rsb.set_corner_radius_all(16)
		rsb.content_margin_left = 14
		rsb.content_margin_right = 10
		rsb.content_margin_top = 6
		rsb.content_margin_bottom = 6
		rcard.add_theme_stylebox_override("panel", rsb)
		var r := HBoxContainer.new()
		rcard.add_child(r)
		var l := Label.new()
		l.text = String(e["name"])
		l.add_theme_font_size_override("font_size", 17)
		l.add_theme_color_override("font_color", UK_TEXT)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		r.add_child(l)
		var b := Button.new()
		b.text = "INVITE"
		b.add_theme_font_size_override("font_size", 15)
		b.custom_minimum_size = Vector2(110, 44)
		var isb := StyleBoxFlat.new()
		isb.bg_color = Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.16)
		isb.border_color = Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.55)
		isb.set_border_width_all(1)
		isb.set_corner_radius_all(999)
		b.add_theme_stylebox_override("normal", isb)
		b.add_theme_stylebox_override("hover", isb)
		b.add_theme_color_override("font_color", UK_TEXT)
		var nm := String(e["name"])
		b.pressed.connect(func() -> void:
			play_sfx("ui")
			toast("Ask " + nm + " to join your room code (top of this panel)."))
		r.add_child(b)
		lan_list_box.add_child(rcard)
	lan_status.text = "Friends on your Wi-Fi will appear here:" if found else "No nearby players found yet. Both phones must be on the same Wi-Fi with this panel open."
	var lsc2 := lan_list_box.get_parent() as ScrollContainer
	if lsc2 != null:
		lsc2.custom_minimum_size = Vector2(0, 104 if found else 0)
	if room_panel != null:
		room_panel.anchor_bottom = 0.48 if found else 0.40


func lan_poll(delta: float) -> void:
	if lan_udp == null:
		return
	lan_beacon_t -= delta
	if lan_beacon_t <= 0.0:
		lan_beacon_t = 2.0
		lan_udp.set_dest_address("255.255.255.255", 47475)
		lan_udp.put_packet(("SLIDERUNNER:" + pname).to_utf8_buffer())
	while lan_udp.get_available_packet_count() > 0:
		var msg := lan_udp.get_packet().get_string_from_utf8()
		if msg.begins_with("SLIDERUNNER:"):
			var nm := msg.substr(12)
			if nm != pname:
				var _pip := lan_udp.get_packet_ip()
				if not net_lan.has(_pip):
					play_sfx("notify")
					toast("%s is nearby" % nm)
				net_lan[_pip] = {"name": nm, "t": Time.get_unix_time_from_system()}
	lan_refresh()


func build_ad(layer: Node) -> void:
	var r := make_modal(layer, "TEST AD", 560, 440)
	ad_panel = r[0]
	var vb: VBoxContainer = r[1]
	var art := Panel.new()
	art.custom_minimum_size = Vector2(0, 190)
	art.add_theme_stylebox_override("panel", glass_style(Color(0.4, 0.8, 1.0), Color(0.08, 0.12, 0.28, 0.98)))
	var at := Label.new()
	at.text = "SAMPLE GAME\n-  test ad, not a real ad  -"
	at.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	at.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	at.add_theme_font_size_override("font_size", 30)
	at.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0))
	at.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.add_child(at)
	vb.add_child(art)
	var note := Label.new()
	note.text = "No real ad loaded right now, so this is the built-in test slot. No ad network, no data collected."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 18)
	note.add_theme_color_override("font_color", Color(0.7, 0.8, 0.95))
	vb.add_child(note)
	ad_claim = Button.new()
	ad_claim.text = "Reward in 5s"
	ad_claim.disabled = true
	ad_claim.add_theme_font_size_override("font_size", 28)
	ad_claim.custom_minimum_size = Vector2(0, 64)
	ad_claim.pressed.connect(ad_claim_pressed)
	vb.add_child(ad_claim)


func admob_init() -> void:
	if OS.get_name() != "Android":
		return
	if not Engine.has_singleton("PoingGodotAdMob"):
		return
	var icb := OnInitializationCompleteListener.new()
	icb.on_initialization_complete = func(_status: InitializationStatus) -> void:
		admob_preload_inter()
		admob_preload_rewarded()
	MobileAds.initialize(icb)
	admob_on = true


func admob_preload_inter() -> void:
	if not admob_on or admob_inter_loading or admob_inter != null:
		return
	admob_inter_loading = true
	var cb := InterstitialAdLoadCallback.new()
	cb.on_ad_loaded = func(ad: InterstitialAd) -> void:
		admob_inter_loading = false
		admob_inter = ad
		ad.full_screen_content_callback.on_ad_dismissed_full_screen_content = func() -> void:
			admob_inter = null
			admob_preload_inter()
		ad.full_screen_content_callback.on_ad_failed_to_show_full_screen_content = func(_e: AdError) -> void:
			admob_inter = null
			admob_preload_inter()
	cb.on_ad_failed_to_load = func(_e: LoadAdError) -> void:
		admob_inter_loading = false
	InterstitialAdLoader.new().load(AD_UNIT_INTER, AdRequest.new(), cb)


func admob_preload_rewarded() -> void:
	if not admob_on or admob_rw_loading or admob_rw != null:
		return
	admob_rw_loading = true
	var cb := RewardedAdLoadCallback.new()
	cb.on_ad_loaded = func(ad: RewardedAd) -> void:
		admob_rw_loading = false
		admob_rw = ad
		ad.full_screen_content_callback.on_ad_dismissed_full_screen_content = func() -> void:
			admob_rw = null
			admob_preload_rewarded()
		ad.full_screen_content_callback.on_ad_failed_to_show_full_screen_content = func(_e: AdError) -> void:
			admob_rw = null
			admob_preload_rewarded()
	cb.on_ad_failed_to_load = func(_e: LoadAdError) -> void:
		admob_rw_loading = false
	RewardedAdLoader.new().load(AD_UNIT_REWARD, AdRequest.new(), cb)


func start_ad(kind: String) -> void:
	ad_kind = kind
	if admob_on:
		if kind == "interstitial" and admob_inter != null:
			admob_inter.show()
			return
		if kind != "interstitial" and admob_rw != null:
			ad_rw_kind = kind
			var lis := OnUserEarnedRewardListener.new()
			lis.on_user_earned_reward = func(_item: RewardedItem) -> void:
				grant_ad_reward(ad_rw_kind, false)
			admob_rw.show(lis)
			return
	ad_t = 5.0
	if ad_claim:
		ad_claim.text = "Close ad in 5s" if kind == "interstitial" else "Reward in 5s"
		ad_claim.disabled = true
	open_modal(ad_panel)


func grant_ad_reward(kind: String, mock: bool) -> void:
	var tag := " (test ad)" if mock else ""
	if kind == "gems":
		dia += 25
		toast("+25 diamonds" + tag)
	elif kind == "coins":
		wallet += 100
		toast("+100 coins" + tag)
	elif kind == "shield":
		shields += 1
		revive_used = true
		toast("+1 shield for next run" + tag)
	elif kind == "interstitial" and mock:
		toast("Test ad done (mock)")
	save_settings()
	play_sfx("coin")
	refresh_hud()
	refresh_store()


func ad_claim_pressed() -> void:
	if ad_t > 0.0:
		return
	var k := ad_kind
	ad_kind = ""
	grant_ad_reward(k, true)
	close_modal()


func build_login(layer: Node) -> void:
	# tall enough that Play as Guest is visible without scrolling: on a phone the only
	# visible options were Google and Close
	var r := make_modal(layer, "SIGN IN", 620, 900)
	login_panel = r[0]
	var vb: VBoxContainer = r[1]
	if ResourceLoader.exists("res://assets/brand/splash.png"):
		var ban := TextureRect.new()
		ban.texture = load("res://assets/brand/splash.png")
		ban.custom_minimum_size = Vector2(0, 130)
		ban.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ban.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		vb.add_child(ban)
	var h := Label.new()
	h.text = "Sign in to keep your name, coins, skins and progress safe on this device."
	h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_theme_font_size_override("font_size", 22)
	vb.add_child(h)
	login_name_in = LineEdit.new()
	login_name_in.placeholder_text = "Your player name"
	login_name_in.text = pname
	login_name_in.custom_minimum_size = Vector2(0, 56)
	login_name_in.add_theme_font_size_override("font_size", 26)
	vb.add_child(login_name_in)
	var g := Button.new()
	g.text = "G   Continue with Google"
	g.add_theme_font_size_override("font_size", 28)
	g.custom_minimum_size = Vector2(0, 64)
	var gsb := StyleBoxFlat.new()
	gsb.bg_color = Color(0.95, 0.96, 1.0)
	gsb.set_corner_radius_all(14)
	g.add_theme_stylebox_override("normal", gsb)
	g.add_theme_color_override("font_color", Color(0.1, 0.12, 0.2))
	g.add_theme_color_override("font_hover_color", Color(0.1, 0.12, 0.2))
	g.add_theme_color_override("font_pressed_color", Color(0.1, 0.12, 0.2))
	g.add_theme_color_override("font_focus_color", Color(0.3, 0.6, 1.0))
	g.pressed.connect(google_signin_start)
	vb.add_child(g)
	fb_lbl = Label.new()
	# nothing: this line showed the player "Cloud save ON (Firebase free plan)", which is
	# infrastructure status and means nothing to them on a store build
	fb_lbl.text = ""
	fb_lbl.add_theme_font_size_override("font_size", 0)
	fb_lbl.add_theme_color_override("font_color", Color(0.6, 0.9, 1.0))
	fb_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(fb_lbl)
	var gst := Button.new()
	gst.text = "Play as Guest"
	gst.add_theme_font_size_override("font_size", 28)
	gst.custom_minimum_size = Vector2(0, 64)
	# without a frame this read as plain text next to the white Google button, so the
	# only path that needs no account looked like a caption
	var gsb2 := StyleBoxFlat.new()
	gsb2.bg_color = Color(0.1, 0.16, 0.3, 0.9)
	gsb2.set_corner_radius_all(14)
	gsb2.border_color = Color(0.4, 0.7, 1.0)
	gsb2.set_border_width_all(2)
	gst.add_theme_stylebox_override("normal", gsb2)
	gst.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
	gst.pressed.connect(func() -> void:
		finish_login("guest"))
	vb.add_child(gst)
	var info := Label.new()
	info.text = "Google sign-in saves your name, coins, skins and progress to your Google account. Guest keeps progress on this device only."
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_theme_font_size_override("font_size", 18)
	info.add_theme_color_override("font_color", Color(0.7, 0.8, 0.95))
	vb.add_child(info)


func google_signin_start() -> void:
	if OS.get_name() == "Android" and Engine.has_singleton("GodotGoogleSignIn") and str(fb_cfg.get("webcid", "")) != "":
		if gsi_busy:
			return
		gsi_busy = true
		gsi = Engine.get_singleton("GodotGoogleSignIn")
		if not gsi_connected:
			gsi.sign_in_success.connect(google_signin_ok)
			gsi.sign_in_failed.connect(google_signin_fail)
			gsi_connected = true
		gsi.initialize(str(fb_cfg["webcid"]))
		fb_msg = "Choose your Google account..."
		fb_refresh_lbl()
		gsi.signInWithAccountChooser()
	else:
		finish_login("google")


func google_signin_ok(id_token: String, email: String, dname: String) -> void:
	var url := "https://identitytoolkit.googleapis.com/v1/accounts:signInWithIdp?key=" + str(fb_cfg["key"])
	var payload := {"postBody": "id_token=" + id_token + "&providerId=google.com", "requestUri": "http://localhost", "returnSecureToken": true}
	fb_request(url, payload, func(code: int, body: String) -> void:
		gsi_busy = false
		var j = JSON.parse_string(body)
		if code == 200 and j != null and j.has("idToken"):
			fb_token = str(j["idToken"])
			fb_uid = str(j["localId"])
			fb_status = "on"
			fb_msg = "Google: " + email
			if dname != "":
				pname = dname.left(14)
			login_provider = "google"
			signed_in = true
			save_settings()
			play_sfx("coin", -6.0)
			toast("Signed in as " + email)
			close_modal()
			refresh_hud()
			fb_save_profile()
			fb_refresh_lbl()
		else:
			var emsg := "HTTP " + str(code)
			if j != null and j.has("error") and j["error"].has("message"):
				emsg = str(j["error"]["message"])
			fb_msg = "Firebase: " + emsg.left(90)
			fb_refresh_lbl()
			toast("Sign-in failed: " + emsg.left(60)), HTTPClient.METHOD_POST, false)


func google_signin_fail(err: String) -> void:
	gsi_busy = false
	fb_msg = "Google sign-in: " + err.left(80)
	fb_refresh_lbl()
	toast("Google sign-in failed")


func finish_login(provider: String) -> void:
	if online_mode:
		call_deferred("fb_connect")
	var np := login_name_in.text.strip_edges().left(14)
	pname = np if np != "" else "You"
	login_provider = provider
	signed_in = true
	save_settings()
	play_sfx("coin", -6.0)
	toast("Welcome, " + pname + "!")
	close_modal()
	refresh_hud()


func open_login() -> void:
	if login_panel == null:
		return
	login_name_in.text = pname
	open_modal(login_panel)


func menu_button(text: String, w: float, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 32)
	b.custom_minimum_size = Vector2(w, 76)
	b.pressed.connect(cb)
	return b


func compute_insets() -> void:
	var win := DisplayServer.window_get_size()
	var sa := DisplayServer.get_display_safe_area()
	var vp := get_viewport().get_visible_rect().size
	var k := vp.x / maxf(float(win.x), 1.0)
	var l := 0.0
	var r := 0.0
	var t := 0.0
	var b := 0.0
	if sa.size.x > 0 and sa.size.y > 0:
		l = float(sa.position.x) * k
		r = maxf(0.0, float(win.x) - float(sa.end.x)) * k
		t = float(sa.position.y) * k
		b = maxf(0.0, float(win.y) - float(sa.end.y)) * k
	ins_l = clampf(l, 0.0, 90.0) + 20.0
	ins_r = clampf(r, 0.0, 90.0) + 20.0
	ins_t = clampf(t, 0.0, 60.0) + 14.0
	ins_b = clampf(b, 0.0, 60.0) + 16.0


func open_loadout() -> void:
	refresh_loadout()
	fit_modal(load_panel, load_box)
	open_modal(load_panel)


func refresh_loadout() -> void:
	clear_box(load_box)
	var h := Label.new()
	h.text = "Grab glowing orbs on the track to trigger power-ups. Upgrades here are permanent, and your equipped starter is FREE."
	h.add_theme_font_size_override("font_size", 20)
	h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	load_box.add_child(h)
	for i in range(6):
		var row := HBoxContainer.new()
		row.add_child(badge_icon(PU_COL[i], PU_ICON[i]))
		var l := Label.new()
		l.text = "%s  Lv %d/5\n%s" % [PU_NAMES[i], int(pu_lvl[i]), PU_DESC[i]]
		l.add_theme_font_size_override("font_size", 20)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var b := Button.new()
		b.add_theme_font_size_override("font_size", 22)
		b.custom_minimum_size = Vector2(150, 60)
		b.text = "STARTER" if starter_pu == i else "Equip"
		b.pressed.connect(func() -> void:
			starter_pu = -1 if starter_pu == i else i
			save_settings()
			refresh_loadout())
		row.add_child(b)
		var up := Button.new()
		up.add_theme_font_size_override("font_size", 22)
		up.custom_minimum_size = Vector2(170, 60)
		var lv: int = int(pu_lvl[i])
		if lv >= 5:
			up.text = "MAX"
			up.disabled = true
		else:
			up.text = "UP %dc" % (150 * (lv + 1))
			up.disabled = wallet < 150 * (lv + 1)
			up.pressed.connect(func() -> void:
				var lv2: int = int(pu_lvl[i])
				var cost := 150 * (lv2 + 1)
				if wallet >= cost and lv2 < 5:
					wallet -= cost
					pu_lvl[i] = lv2 + 1
					save_settings()
					play_sfx("coin")
					refresh_loadout())
		row.add_child(up)
		load_box.add_child(row)
func call_out(text: String, c: int, xp: int) -> void:
	coins += c
	add_pass_xp(xp)
	hud_call.text = "%s  +%d" % [text, c]
	call_t = 1.3
	hud_call.scale = Vector2(1.4, 1.4)
	play_sfx("coin", -3.0)


func build_pu_hud(layer: Node) -> void:
	hud_call = Label.new()
	hud_call.add_theme_font_size_override("font_size", 40)
	hud_call.add_theme_color_override("font_color", Color(0.5, 1.0, 0.8))
	hud_call.add_theme_color_override("font_outline_color", Color(0, 0.1, 0.2, 0.95))
	hud_call.add_theme_constant_override("outline_size", 10)
	hud_call.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_call.set_anchors_preset(Control.PRESET_CENTER_TOP)
	hud_call.offset_left = -300.0
	hud_call.offset_right = 300.0
	hud_call.offset_top = 270.0
	hud_call.offset_bottom = 330.0
	hud_call.pivot_offset = Vector2(300, 30)
	hud_call.modulate.a = 0.0
	hud_call.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hud_call)
	pu_box = VBoxContainer.new()
	pu_box.add_theme_constant_override("separation", 4)
	pu_box.position = Vector2(ins_l, 120.0)
	pu_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(pu_box)
	for i in range(6):
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ic := IconArt.new(PU_ICON[i], PU_COL[i], Color(1, 1, 1))
		ic.custom_minimum_size = Vector2(24, 24)
		row.add_child(ic)
		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(150, 18)
		bar.show_percentage = false
		bar.max_value = 1.0
		var fill := StyleBoxFlat.new()
		fill.bg_color = PU_COL[i]
		bar.add_theme_stylebox_override("fill", fill)
		row.add_child(bar)
		var lb := Label.new()
		lb.text = PU_NAMES[i]
		lb.add_theme_font_size_override("font_size", 16)
		lb.add_theme_constant_override("outline_size", 4)
		lb.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		row.add_child(lb)
		row.visible = false
		pu_box.add_child(row)
		pu_bars.append([row, bar])
	shield_mesh = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.5
	sm.height = 3.0
	sm.radial_segments = 20
	sm.rings = 10
	shield_mesh.mesh = sm
	var smt := StandardMaterial3D.new()
	smt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smt.albedo_color = Color(0.3, 0.9, 1.0, 0.25)
	smt.emission_enabled = true
	smt.emission = Color(0.3, 0.9, 1.0)
	smt.emission_energy_multiplier = 1.2
	smt.cull_mode = BaseMaterial3D.CULL_DISABLED
	shield_mesh.material_override = smt
	shield_mesh.position = Vector3(0, 0.8, 0)
	shield_mesh.visible = false
	player.add_child(shield_mesh)


func activate_pu(i: int) -> void:
	var key: String = PU_KEYS[i]
	pu[key] = PU_DUR[i] * (1.0 + 0.1 * float(pu_lvl[i]))
	hud_banner.text = PU_NAMES[i] + "!"
	banner_t = 1.6
	play_sfx("boost" if i == 0 else "coin", -3.0)
	burst(PU_COL[i])
	if i == 0:
		boost_t = maxf(boost_t, float(pu[key]))
	elif i == 2:
		djump_ready = true
	elif i == 3:
		vy = maxf(vy, 6.0)
	elif i == 5:
		mega_pulse()


func mega_pulse() -> void:
	var pz := player.position.z
	var n := 0
	for o in obstacles:
		if o["used"] or not is_instance_valid(o["n"]):
			continue
		var k: int = int(o["k"])
		if (k == 0 or k == 1) and absf(float(o["z"]) - pz) < 16.0 and absf(float(o["u"]) - u) < 9.0:
			o["used"] = true
			smash(o)
			smashed += 1
			n += 1
	coins += n * 3
	add_pass_xp(n * 2)
	shake = maxf(shake, 1.0)
	play_sfx("smash", -2.0)
	var ring := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.9
	t.outer_radius = 1.0
	ring.mesh = t
	ring.material_override = mat(Color(1.0, 0.3, 0.4), 3.0)
	ring.position = player.position + Vector3(0, 0.6, 0)
	add_child(ring)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(ring, "scale", Vector3(14, 14, 14), 0.5)
	tw.tween_property(ring, "position:y", ring.position.y + 0.1, 0.5)
	tw.chain().tween_callback(ring.queue_free)
	if n > 0:
		hud_banner.text = "MEGA SMASH x%d  +%d coins" % [n, n * 3]
		banner_t = 1.8


func try_shield() -> bool:
	if pu["shield"] <= 0.0:
		return false
	pu["shield"] = 0.0
	shake = maxf(shake, 0.9)
	play_sfx("smash", -2.0)
	burst(Color(0.3, 0.9, 1.0))
	for i in range(14):
		var piece := add_box(self, Vector3(0.25, 0.25, 0.25), player.position + Vector3(0, 0.8, 0), Color(0.3, 0.9, 1.0), 2.0)
		var v := Vector3(rng.randf_range(-8, 8), rng.randf_range(3, 10), rng.randf_range(-8, 8))
		debris.append({"n": piece, "v": v, "w": Vector3(rng.randf_range(-8, 8), 0, rng.randf_range(-8, 8)), "life": 1.2})
	hud_banner.text = "SHIELD SAVED YOU!"
	banner_t = 1.8
	return true


func update_pu(delta: float) -> void:
	for key in PU_KEYS:
		if key != "shield" or true:
			pu[key] = maxf(0.0, float(pu[key]) - delta)
	if pu["turbo"] > 0.0:
		boost_t = maxf(boost_t, 0.2)
		speed = minf(speed + 25.0 * delta, MAXS[preset] + 12.0)
	if pu["magnet"] > 0.0:
		var pz := player.position.z
		for o in obstacles:
			if int(o["k"]) != 3 or o["used"] or not is_instance_valid(o["n"]):
				continue
			var dz := float(o["z"]) - pz
			var du := float(o["u"]) - u
			if absf(dz) < 11.0 and absf(du) < 8.0:
				var kk := minf(1.0, 9.0 * delta)
				o["u"] = lerpf(float(o["u"]), u, kk)
				o["z"] = lerpf(float(o["z"]), pz - 0.3, kk)
				o["n"].position = wpos(float(o["u"]), float(o["z"]), 0.3 + py)
	if pu["fly"] > 0.0:
		py = lerpf(py, 5.0 + sin(run_time * 3.0) * 0.3, minf(1.0, delta * 4.0))
		vy = 0.0
	if not djump_ready and py <= 0.05:
		djump_ready = true
	flip_t = maxf(0.0, flip_t - delta)
	if call_t > 0.0:
		call_t -= delta
		hud_call.modulate.a = clampf(call_t * 3.0, 0.0, 1.0)
		hud_call.scale = hud_call.scale.lerp(Vector2.ONE, minf(1.0, delta * 12.0))
	if boost_t > 0.0:
		shake = maxf(shake, 0.12)
	shield_mesh.visible = pu["shield"] > 0.0
	shield_mesh.scale = Vector3.ONE * (1.0 + 0.04 * sin(run_time * 8.0))
	for i in range(6):
		var key2: String = PU_KEYS[i]
		var row: HBoxContainer = pu_bars[i][0]
		var bar: ProgressBar = pu_bars[i][1]
		row.visible = pu[key2] > 0.0
		bar.value = float(pu[key2]) / float(PU_DUR[i])


func ui_click() -> void:
	play_sfx("ui")


var rank_last := ""


func reward_pop(txt: String, col: Color) -> void:
	# Small reward feedback: the text pops in, drifts up and fades. Display only.
	if ui_layer == null:
		return
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 34)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.10, 0.9))
	l.add_theme_constant_override("outline_size", 8)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_preset(Control.PRESET_CENTER)
	l.size = Vector2(460, 64)
	l.position = Vector2(-230, -110)
	l.pivot_offset = Vector2(230, 32)
	ui_layer.add_child(l)
	l.scale = Vector2(0.6, 0.6)
	l.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "scale", Vector2(1.12, 1.12), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate", Color(1, 1, 1, 1), 0.14)
	var tw2 := create_tween()
	tw2.tween_interval(0.55)
	tw2.tween_property(l, "position:y", l.position.y - 74.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw2.parallel().tween_property(l, "modulate", Color(1, 1, 1, 0), 0.55)
	tw2.tween_callback(l.queue_free)


func rank_up_pop(tier: String, col: Color) -> void:
	# Rank-up celebration card. Reads the same rank_tier() the profile card uses.
	if ui_layer == null:
		return
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.06, 0.13, 0.92)
	sb.border_color = col
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(24)
	sb.shadow_color = Color(col.r, col.g, col.b, 0.55)
	sb.shadow_size = 24
	p.add_theme_stylebox_override("panel", sb)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.size = Vector2(460, 190)
	p.position = Vector2(-230, -95)
	p.pivot_offset = Vector2(230, 95)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	var a := Label.new()
	a.text = "RANK UP"
	a.add_theme_font_size_override("font_size", 15)
	a.add_theme_color_override("font_color", UK_MUTED)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var b := Label.new()
	b.text = tier
	b.add_theme_font_size_override("font_size", 40)
	b.add_theme_color_override("font_color", col)
	b.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.10, 0.9))
	b.add_theme_constant_override("outline_size", 8)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(a)
	v.add_child(b)
	p.add_child(v)
	ui_layer.add_child(p)
	p.scale = Vector2(0.7, 0.7)
	p.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(p, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(p, "modulate", Color(1, 1, 1, 1), 0.2)
	var tw2 := create_tween()
	tw2.tween_interval(1.7)
	tw2.tween_property(p, "modulate", Color(1, 1, 1, 0), 0.45)
	tw2.tween_callback(p.queue_free)
	play_sfx("play")


func toast(t: String) -> void:
	toast_lbl.text = t
	toast_t = 2.4


func play_pressed() -> void:
	if fading:
		return
	if state == 2:
		play_sfx("ui")
		start_game()
		return
	mm_start()


func place(c: Control, ax: int, ay: int, x: float, y: float, w: float, h: float) -> void:
	c.anchor_left = float(ax)
	c.anchor_right = float(ax)
	c.anchor_top = float(ay)
	c.anchor_bottom = float(ay)
	var l := (x + ins_l) if ax == 0 else (-(x + ins_r) - w)
	var t := (y + ins_t) if ay == 0 else (-(y + ins_b) - h)
	c.offset_left = l
	c.offset_right = l + w
	c.offset_top = t
	c.offset_bottom = t + h


func glass_style(col: Color, bg := Color(0.04, 0.06, 0.13, 0.84)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = col
	sb.set_border_width_all(3)
	sb.corner_radius_top_left = 4
	sb.corner_radius_top_right = 20
	sb.corner_radius_bottom_right = 4
	sb.corner_radius_bottom_left = 20
	sb.shadow_color = Color(col.r, col.g, col.b, 0.35)
	sb.shadow_size = 8
	return sb


func glass_box(parent: Node, ax: int, ay: int, x: float, y: float, w: float, h: float, col: Color) -> Panel:
	var pn := Panel.new()
	pn.add_theme_stylebox_override("panel", glass_style(col))
	place(pn, ax, ay, x, y, w, h)
	parent.add_child(pn)
	return pn


func ulabel(parent: Node, text: String, fs: int, pos: Vector2, col := Color(1, 1, 1)) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func tap_area(parent: Control, cb: Callable) -> Button:
	var b := Button.new()
	b.flat = true
	b.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.focus_mode = Control.FOCUS_NONE
	var hov := StyleBoxFlat.new()
	hov.bg_color = Color(1, 1, 1, 0.08)
	hov.set_corner_radius_all(14)
	b.add_theme_stylebox_override("hover", hov)
	b.add_theme_stylebox_override("pressed", hov)
	b.pressed.connect(func() -> void:
		ui_click()
		cb.call())
	parent.add_child(b)
	return b


func icon_dot(parent: Node, pos: Vector2, size: float, col: Color, r: float) -> Panel:
	var d := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(int(r))
	sb.border_color = Color(1, 1, 1, 0.8)
	sb.set_border_width_all(2)
	d.add_theme_stylebox_override("panel", sb)
	d.position = pos
	d.size = Vector2(size, size)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(d)
	return d


func diamond_icon(parent: Node, pos: Vector2, size: float, col: Color) -> ColorRect:
	var d := ColorRect.new()
	d.color = col
	d.size = Vector2(size, size)
	d.pivot_offset = Vector2(size, size) / 2.0
	d.rotation = PI / 4.0
	d.position = pos
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(d)
	return d


func nav_card(root: Node, ax: int, ay: int, x: float, y: float, w: float, h: float, col: Color, title: String, sub: String, cb: Callable) -> Panel:
	var pn := glass_box(root, ax, ay, x, y, w, h, col)
	icon_dot(pn, Vector2(10, (h - 46.0) / 2.0), 46.0, Color(col.r * 0.8, col.g * 0.8, col.b * 0.8), 12.0)
	diamond_icon(pn, Vector2(23, (h - 20.0) / 2.0), 20.0, Color(1, 1, 1, 0.9))
	ulabel(pn, title, 22, Vector2(66, h / 2.0 - 30.0), Color(1, 1, 1))
	ulabel(pn, sub, 15, Vector2(66, h / 2.0 + 2.0), col)
	tap_area(pn, cb)
	return pn


func level_info() -> Array:
	var xp := int(total_dist / 10.0) + runs_total * 25
	return [1 + xp / 200, xp % 200]


func rank_tier() -> Array:
	if best >= 8000:
		return ["DIAMOND", Color(0.4, 0.95, 1.0)]
	if best >= 4000:
		return ["PLATINUM", Color(0.6, 1.0, 0.85)]
	if best >= 1500:
		return ["GOLD", Color(1.0, 0.85, 0.2)]
	if best >= 300:
		return ["SILVER", Color(0.8, 0.85, 0.9)]
	return ["BRONZE", Color(0.8, 0.5, 0.25)]


func mission_claimable() -> bool:
	roll_missions()
	for lst in [DAILY, WEEKLY]:
		for m in lst:
			if not ms["done"].has(m[0]) and int(ms["prog"].get(m[0], 0)) >= int(m[2]):
				return true
	return false


func build_lobby_ui(root: Control) -> void:
	var gold := Color(1.0, 0.8, 0.2)
	var cyan := Color(0.2, 0.85, 1.0)
	var orange := Color(1.0, 0.55, 0.15)
	var purple := Color(0.75, 0.4, 1.0)
	# ---- profile card (God Mode) ----
	var pf := uk_card(root, 0, 0, 0, 0, 432, 156, UK_GOLD)
	pf_avatar = Panel.new()
	pf_avatar.add_theme_stylebox_override("panel", uk_ring_style(UK_GOLD, 3))
	pf_avatar.position = Vector2(14, 18)
	pf_avatar.size = Vector2(88, 88)
	pf.add_child(pf_avatar)
	pf_av_in = icon_dot(pf_avatar, Vector2(12, 12), 64.0, Color(0.3, 0.2, 0.2), 32.0)
	pf_name = ulabel(pf, "You", 26, Vector2(118, 8), UK_TEXT)
	pf_lvl = ulabel(pf, "LV 1", 17, Vector2(118, 44), UK_GOLD)
	pf_bar = ProgressBar.new()
	pf_bar.position = Vector2(118, 78)
	pf_bar.size = Vector2(196, 14)
	pf_bar.max_value = 200.0
	pf_bar.show_percentage = false
	pf_bar.add_theme_stylebox_override("background", uk_bar_bg())
	pf_bar.add_theme_stylebox_override("fill", uk_bar_fill(UK_CYAN))
	pf.add_child(pf_bar)
	ulabel(pf, "XP", 14, Vector2(118, 104), UK_MUTED)
	var chip := uk_card(pf, 0, 0, 0, 0, 64, 30, UK_CYAN)
	chip.position = Vector2(350, 12)
	chip.size = Vector2(64, 30)
	pf_cc = ulabel(chip, "IN", 18, Vector2(16, 0), UK_CYAN)
	pf_rank_ic = diamond_icon(pf, Vector2(366, 52), 24.0, Color(0.8, 0.5, 0.25))
	pf_rank = ulabel(pf, "BRONZE", 19, Vector2(330, 84), UK_TEXT)
	tap_area(pf, open_profile)
	# currency bar
	var cb := glass_box(root, 1, 0, 0, 0, 380, 64, cyan)
	icon_dot(cb, Vector2(12, 15), 34.0, Color(1.0, 0.8, 0.1), 17.0)
	cur_coins = ulabel(cb, "0", 26, Vector2(54, 12), Color(1.0, 0.9, 0.4))
	diamond_icon(cb, Vector2(168, 19), 24.0, Color(0.3, 0.95, 1.0))
	cur_dia = ulabel(cb, "0", 26, Vector2(206, 12), Color(0.6, 1.0, 1.0))
	var plus := Button.new()
	plus.text = "+"
	plus.add_theme_font_size_override("font_size", 32)
	plus.position = Vector2(322, 10)
	plus.size = Vector2(46, 44)
	plus.add_theme_stylebox_override("normal", glass_style(orange, Color(0.9, 0.45, 0.1, 0.95)))
	plus.add_theme_stylebox_override("pressed", glass_style(gold, Color(1.0, 0.6, 0.15, 1.0)))
	plus.add_theme_stylebox_override("hover", glass_style(gold, Color(1.0, 0.55, 0.12, 1.0)))
	plus.pressed.connect(func() -> void:
		ui_click()
		open_store())
	cb.add_child(plus)
	var qs := [["RANKING", open_board, 250.0], ["ROOM", room_pressed, 125.0], ["SETTINGS", open_settings, 0.0]]
	for q in qs:
		var qb := glass_box(root, 1, 0, float(q[2]), 74.0, 112.0, 48.0, cyan)
		var ql := ulabel(qb, str(q[0]), 17, Vector2(0, 11), Color(1, 1, 1))
		ql.custom_minimum_size = Vector2(112, 0)
		ql.size = Vector2(112, 26)
		ql.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tap_area(qb, q[1])
	var onb := glass_box(root, 1, 0, 375.0, 74.0, 112.0, 48.0, gold)
	online_lbl = ulabel(onb, "ONLINE" if online_mode else "OFFLINE", 17, Vector2(0, 11), Color(1, 1, 1))
	online_lbl.custom_minimum_size = Vector2(112, 0)
	online_lbl.size = Vector2(112, 26)
	online_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tap_area(onb, toggle_online)
	# right nav
	nav_card(root, 1, 0, 0.0, 138.0, 190.0, 100.0, orange, "STORE", "Gems & coins", open_store)
	nav_card(root, 1, 0, 0.0, 250.0, 190.0, 100.0, purple, "VAULT", "Skins & bundles", open_skins)
	nav_card(root, 1, 0, 0.0, 362.0, 190.0, 100.0, Color(1.0, 0.4, 0.9), "EMOTES", "Radial wheel", open_emote_wheel)
	# left nav: slide pass card, one thing per line
	var pc := uk_card(root, 0, 0, 0, 172, 330, 196, UK_GOLD)
	ulabel(pc, "SLIDE PASS", 26, Vector2(18, 10), UK_GOLD)
	ulabel(pc, "SEASON 1  |  NEON DAWN", 16, Vector2(18, 46), UK_CYAN)
	pass_lbl = ulabel(pc, "Tier 0 / 30", 22, Vector2(18, 72), UK_TEXT)
	pass_bar2 = ProgressBar.new()
	pass_bar2.position = Vector2(18, 104)
	pass_bar2.size = Vector2(294, 14)
	pass_bar2.max_value = 100.0
	pass_bar2.show_percentage = false
	pass_bar2.add_theme_stylebox_override("background", uk_bar_bg())
	pass_bar2.add_theme_stylebox_override("fill", uk_bar_fill(UK_GOLD))
	pc.add_child(pass_bar2)
	ulabel(pc, "FREE + PREMIUM REWARDS", 16, Vector2(18, 126), UK_MUTED)
	ulabel(pc, "TAP TO CLAIM", 20, Vector2(18, 156), UK_ORANGE)
	tap_area(pc, open_pass)
	var sc := nav_card(root, 0, 0, 0, 380, 330, 78, orange, "STREAK / MISSIONS", "Daily + weekly rewards", open_streak)
	dot_streak = icon_dot(sc, Vector2(304, -6), 22.0, Color(1.0, 0.15, 0.2), 11.0)
	var ev := nav_card(root, 0, 0, 0, 470, 330, 78, cyan, "EVENTS / SPIN", "Free daily spin", open_spin)
	dot_spin = icon_dot(ev, Vector2(304, -6), 22.0, Color(1.0, 0.15, 0.2), 11.0)
	uk_lobby_dim()
	uk_vignette(root)
	uk_entrance(root)
	# mode + map card (above PLAY)
	var mc := glass_box(root, 1, 1, 0, 214, 390, 118, gold)
	var th := Panel.new()
	var tsb := StyleBoxFlat.new()
	tsb.bg_color = Color(0, 0, 0, 1)
	tsb.border_color = Color(1, 1, 1, 0.9)
	tsb.set_border_width_all(3)
	tsb.set_corner_radius_all(8)
	th.add_theme_stylebox_override("panel", tsb)
	th.position = Vector2(12, 12)
	th.size = Vector2(124, 94)
	th.clip_contents = true
	th.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_child(th)
	thumb_a = ColorRect.new()
	thumb_a.position = Vector2(3, 3)
	thumb_a.size = Vector2(118, 46)
	thumb_a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	th.add_child(thumb_a)
	thumb_b = ColorRect.new()
	thumb_b.position = Vector2(3, 49)
	thumb_b.size = Vector2(118, 42)
	thumb_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	th.add_child(thumb_b)
	thumb_c = ColorRect.new()
	thumb_c.position = Vector2(3, 40)
	thumb_c.size = Vector2(118, 10)
	thumb_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	th.add_child(thumb_c)
	card_map = ulabel(mc, "Sakura Canal", 26, Vector2(150, 6))
	var badge := Panel.new()
	badge.add_theme_stylebox_override("panel", glass_style(orange, Color(0.9, 0.4, 0.1, 0.95)))
	badge.position = Vector2(150, 48)
	badge.size = Vector2(222, 34)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_child(badge)
	card_mode = ulabel(badge, "Solo Run", 17, Vector2(12, 3))
	card_mode.clip_text = true
	card_mode.size = Vector2(198, 28)
	ulabel(mc, "TAP TO CHANGE", 20, Vector2(150, 84), Color(0.7, 0.8, 1.0))
	tap_area(mc, open_mode)
	var mp := Button.new()
	mp.text = "MAPS"
	mp.add_theme_font_size_override("font_size", 16)
	mp.position = Vector2(296, 80)
	mp.size = Vector2(84, 30)
	mp.pressed.connect(func() -> void:
		ui_click()
		open_maps())
	mc.add_child(mp)
	var eb := glass_box(root, 0, 1, 0, 0, 150, 52, orange)
	var el := ulabel(eb, "EMOTE", 20, Vector2(0, 10))
	el.size = Vector2(150, 30)
	el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tap_area(eb, emote_pressed)
	var lb := glass_box(root, 0, 1, 160, 0, 170, 52, cyan)
	var ll := ulabel(lb, "LOADOUT", 20, Vector2(0, 10))
	ll.size = Vector2(170, 30)
	ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tap_area(lb, open_loadout)
	# squad invite buttons (positioned over the 3D slots each frame)
	for i in range(2):
		var sb := Button.new()
		sb.text = "+"
		sb.add_theme_font_size_override("font_size", 34)
		sb.size = Vector2(70, 70)
		sb.add_theme_stylebox_override("normal", glass_style(cyan, Color(0.05, 0.2, 0.3, 0.8)))
		sb.add_theme_stylebox_override("hover", glass_style(gold, Color(0.1, 0.3, 0.4, 0.9)))
		sb.add_theme_stylebox_override("pressed", glass_style(gold, Color(0.1, 0.3, 0.4, 0.9)))
		sb.pressed.connect(toggle_squad.bind(i))
		root.add_child(sb)
		squad_btns.append(sb)


func toggle_squad(i: int) -> void:
	play_sfx("ui")
	if squad[i] == null:
		var rg := bot_rig(rng.randi_range(1, 5))
		lobby.add_child(rg)
		rg.position = SQUAD_POS[i] + Vector3(0, 0.1, 0)
		rg.rotation.y = PI + (0.4 if i == 0 else -0.4)
		squad[i] = rg
		squad_nm[i] = pick_name(squad_nm)
		squad_entry[i] = ENTRY_DUR
		squad_pop[i] = false
		play_sfx("whoosh", -5.0)
		toast("%s joined your room (simulated teammate, no server)" % squad_nm[i])
	else:
		squad[i].queue_free()
		squad[i] = null
		squad_nm[i] = ""
		squad_entry[i] = 0.0
		toast("Teammate left the room")


func toggle_online() -> void:
	play_sfx("ui")
	online_mode = not online_mode
	save_settings()
	if is_instance_valid(online_lbl):
		online_lbl.text = "ONLINE" if online_mode else "OFFLINE"
	if not online_mode:
		if net_state != 0:
			ws.close()
			net_state = 0
			net_status = "Offline mode"
		if cur_map != 0:
			cur_map = 0
			set_zone_look(cur_map, 1.0)
			reset_game()
			show_ready()
		toast("OFFLINE mode: sirf Sakura Canal, rooms band.")
	else:
		toast("ONLINE mode: saare maps aur rooms, mobile data ya Wi-Fi se.")
	refresh_hud()


func build_friends(layer: Node) -> void:
	var r := make_modal(layer, "FRIENDS / STATUS", 880, 760, true)
	friends_panel = r[0]
	friends_panel.anchor_top = 0.06
	friends_panel.anchor_bottom = 0.33
	friends_box = r[1]


func open_friends() -> void:
	refresh_friends()
	open_modal(friends_panel)


func friends_section(box: VBoxContainer, title: String, lines: Array) -> void:
	var h := Label.new()
	h.text = title
	h.add_theme_font_size_override("font_size", 18)
	h.add_theme_color_override("font_color", UK_MUTED)
	box.add_child(h)
	var card := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.05)
	sb.border_color = Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.25)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(18)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	card.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	for line in lines:
		var l := Label.new()
		l.text = String(line)
		l.add_theme_font_size_override("font_size", 21)
		l.add_theme_color_override("font_color", UK_TEXT)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
	card.add_child(v)
	box.add_child(card)


func refresh_friends() -> void:
	if friends_box == null:
		return
	clear_box(friends_box)
	friends_box.add_theme_constant_override("separation", 12)
	var li := level_info()
	var rt := rank_tier()
	friends_section(friends_box, "YOU", [
		pname,
		"Level %d    Rank: %s" % [int(li[0]), str(rt[0])],
		"Mode: %s" % ("online" if online_mode else "offline")])
	var room_lines: Array = []
	if net_peers.size() == 0:
		room_lines.append("Nobody else in a room right now.")
	else:
		for pid in net_peers:
			room_lines.append(String(net_peers[pid]["name"]))
	if net_room != "":
		room_lines.append("Room code: " + net_room)
	friends_section(friends_box, "IN YOUR ROOM (%d)" % net_peers.size(), room_lines)
	var now := Time.get_unix_time_from_system()
	var near: Array = []
	for ip in net_lan.keys():
		var e: Dictionary = net_lan[ip]
		var age := int(now - float(e["t"]))
		if age <= 12:
			near.append("%s - seen %ds ago" % [String(e["name"]), age])
	var near_n := near.size()
	if near_n == 0:
		near.append("Nobody found on this Wi-Fi yet.")
		near.append("Both phones need this game open on the same Wi-Fi.")
	friends_section(friends_box, "ON YOUR WI-FI (%d)" % near_n, near)
	var note := Label.new()
	note.text = "An account-based friends list is not connected yet. This screen only shows who is in your room or on your Wi-Fi right now, so nothing here is a placeholder."
	note.add_theme_font_size_override("font_size", 18)
	note.add_theme_color_override("font_color", UK_MUTED)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	friends_box.add_child(note)


func room_pressed() -> void:
	play_sfx("ui")
	if not online_mode:
		toast("Rooms ONLINE mode me chalte hain. Lobby me ONLINE dabao.")
		return
	refresh_room()
	lan_start()
	open_modal(room_panel)


func build_room(layer: Node) -> void:
	var r := make_modal(layer, "ROOM / FRIENDS", 880, 680, true)
	room_panel = r[0]
	room_panel.anchor_top = 0.045
	room_panel.anchor_bottom = 0.47
	room_box = r[1]


func refresh_room() -> void:
	if room_box == null:
		return
	clear_box(room_box)
	room_box.add_theme_constant_override("separation", 10)
	var st := Label.new()
	st.text = "Online via relay: mobile data ya Wi-Fi, dono se khel sakte ho."
	st.add_theme_font_size_override("font_size", 21)
	st.add_theme_color_override("font_color", UK_MUTED)
	st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	room_box.add_child(st)
	var st2 := Label.new()
	st2.text = "Status: " + (net_status if net_status != "" else "Not connected. Bot teammates work without internet.")
	st2.add_theme_font_size_override("font_size", 21)
	st2.add_theme_color_override("font_color", UK_CYAN if net_state == 2 else UK_MUTED)
	st2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	room_box.add_child(st2)
	# ROOM CODE + JOIN
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var edit := LineEdit.new()
	edit.placeholder_text = "ROOM CODE"
	edit.max_length = 6
	edit.custom_minimum_size = Vector2(0, 66)
	edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	edit.add_theme_font_size_override("font_size", 24)
	var esb := StyleBoxFlat.new()
	esb.bg_color = Color(0, 0, 0, 0.45)
	esb.border_color = Color(1, 1, 1, 0.16)
	esb.set_border_width_all(1)
	esb.set_corner_radius_all(20)
	esb.content_margin_left = 18
	esb.content_margin_right = 18
	edit.add_theme_stylebox_override("normal", esb)
	edit.add_theme_color_override("font_color", UK_TEXT)
	row.add_child(edit)
	var jb := Button.new()
	jb.text = "JOIN"
	jb.add_theme_font_size_override("font_size", 21)
	jb.custom_minimum_size = Vector2(170, 66)
	var jsb := StyleBoxFlat.new()
	jsb.bg_color = UK_GOLD
	jsb.set_corner_radius_all(999)
	jsb.shadow_color = Color(UK_GOLD.r, UK_GOLD.g, UK_GOLD.b, 0.4)
	jsb.shadow_size = 6
	jb.add_theme_stylebox_override("normal", jsb)
	jb.add_theme_stylebox_override("hover", jsb)
	jb.add_theme_color_override("font_color", Color(0.1, 0.08, 0.0))
	jb.pressed.connect(func() -> void:
		var code := edit.text.strip_edges().to_upper()
		if code.length() < 3:
			toast("Enter a room code (3-6 chars) or tap CREATE ROOM")
		else:
			play_sfx("ui")
			net_connect(code))
	row.add_child(jb)
	room_box.add_child(row)
	# CREATE ROOM
	var cb := Button.new()
	cb.text = "CREATE ROOM"
	cb.add_theme_font_size_override("font_size", 21)
	cb.custom_minimum_size = Vector2(0, 66)
	var csb := StyleBoxFlat.new()
	csb.bg_color = UK_ORANGE
	csb.set_corner_radius_all(999)
	csb.shadow_color = Color(UK_ORANGE.r, UK_ORANGE.g, UK_ORANGE.b, 0.4)
	csb.shadow_size = 6
	cb.add_theme_stylebox_override("normal", csb)
	cb.add_theme_stylebox_override("hover", csb)
	cb.add_theme_color_override("font_color", Color(0.08, 0.05, 0.0))
	cb.pressed.connect(func() -> void:
		play_sfx("ui")
		net_connect(""))
	room_box.add_child(cb)
	# RACE WITH ROOM + SHARE CODE
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 10)
	var bb := Button.new()
	bb.text = "RACE WITH ROOM"
	bb.add_theme_font_size_override("font_size", 20)
	bb.custom_minimum_size = Vector2(0, 62)
	bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.16)
	bsb.border_color = Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.55)
	bsb.set_border_width_all(1)
	bsb.set_corner_radius_all(999)
	bb.add_theme_stylebox_override("normal", bsb)
	bb.add_theme_stylebox_override("hover", bsb)
	bb.add_theme_color_override("font_color", UK_TEXT)
	bb.pressed.connect(room_race_pressed)
	row2.add_child(bb)
	var shb := Button.new()
	shb.text = "SHARE CODE"
	shb.add_theme_font_size_override("font_size", 20)
	shb.custom_minimum_size = Vector2(0, 62)
	shb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var shs := StyleBoxFlat.new()
	shs.bg_color = Color(1, 1, 1, 0.06)
	shs.border_color = Color(1, 1, 1, 0.16)
	shs.set_border_width_all(1)
	shs.set_corner_radius_all(999)
	shb.add_theme_stylebox_override("normal", shs)
	shb.add_theme_stylebox_override("hover", shs)
	shb.add_theme_color_override("font_color", UK_TEXT)
	shb.pressed.connect(share_room_code)
	row2.add_child(shb)
	room_box.add_child(row2)
	var ct := Label.new()
	ct.text = "ROOM RACE: har friend RACE WITH ROOM dabaye (2+ log chahiye)."
	ct.add_theme_font_size_override("font_size", 18)
	ct.add_theme_color_override("font_color", UK_MUTED)
	ct.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	room_box.add_child(ct)
	var who := Label.new()
	var names: Array = []
	for i in range(2):
		if squad[i] != null:
			names.append(squad_nm[i] + " (bot)")
	for pid in net_peers:
		names.append(String(net_peers[pid]["name"]))
	who.text = ("IN ROOM (%d):  " % names.size() if names.size() > 0 else "IN ROOM:  ") + (", ".join(names) if names.size() > 0 else "just you")
	who.add_theme_font_size_override("font_size", 20)
	who.add_theme_color_override("font_color", UK_TEXT)
	var wcard := PanelContainer.new()
	var wsb := StyleBoxFlat.new()
	wsb.bg_color = Color(1, 1, 1, 0.05)
	wsb.border_color = Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.30)
	wsb.set_border_width_all(1)
	wsb.set_corner_radius_all(18)
	wsb.content_margin_left = 16
	wsb.content_margin_right = 16
	wsb.content_margin_top = 12
	wsb.content_margin_bottom = 12
	wcard.add_theme_stylebox_override("panel", wsb)
	wcard.add_child(who)
	room_box.add_child(wcard)
	var lrow := HBoxContainer.new()
	lrow.add_theme_constant_override("separation", 10)
	var lt := Label.new()
	lt.text = "NEARBY - same Wi-Fi"
	lt.add_theme_font_size_override("font_size", 18)
	lt.add_theme_color_override("font_color", UK_MUTED)
	lt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lrow.add_child(lt)
	var fbtn := Button.new()
	fbtn.text = "FRIENDS"
	fbtn.add_theme_font_size_override("font_size", 18)
	fbtn.custom_minimum_size = Vector2(160, 48)
	var fsb := StyleBoxFlat.new()
	fsb.bg_color = Color(1, 1, 1, 0.06)
	fsb.border_color = Color(1, 1, 1, 0.16)
	fsb.set_border_width_all(1)
	fsb.set_corner_radius_all(999)
	fbtn.add_theme_stylebox_override("normal", fsb)
	fbtn.add_theme_stylebox_override("hover", fsb)
	fbtn.add_theme_color_override("font_color", UK_TEXT)
	fbtn.pressed.connect(func() -> void:
		play_sfx("ui")
		open_friends())
	lrow.add_child(fbtn)
	room_box.add_child(lrow)
	lan_status = Label.new()
	lan_status.text = "Wi-Fi scan chalta hai: dono phones pe game khula ho."
	lan_status.add_theme_font_size_override("font_size", 18)
	lan_status.add_theme_color_override("font_color", UK_CYAN)
	lan_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	room_box.add_child(lan_status)
	lan_list_box = VBoxContainer.new()
	lan_list_box.add_theme_constant_override("separation", 4)
	lan_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lsc := ScrollContainer.new()
	lsc.custom_minimum_size = Vector2(0, 56)
	lsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lsc.add_child(lan_list_box)
	room_box.add_child(lsc)
	var chh := Label.new()
	chh.text = "CHAT"
	chh.add_theme_font_size_override("font_size", 18)
	chh.add_theme_color_override("font_color", UK_MUTED)
	room_box.add_child(chh)
	var ccard := PanelContainer.new()
	var chsb := StyleBoxFlat.new()
	chsb.bg_color = Color(0, 0, 0, 0.28)
	chsb.border_color = Color(1, 1, 1, 0.08)
	chsb.set_border_width_all(1)
	chsb.set_corner_radius_all(14)
	chsb.content_margin_left = 14
	chsb.content_margin_right = 14
	chsb.content_margin_top = 10
	chsb.content_margin_bottom = 10
	ccard.add_theme_stylebox_override("panel", chsb)
	var cl := Label.new()
	cl.text = "\n".join(chat_log) if chat_log.size() > 0 else "Messages from your room appear here."
	cl.add_theme_font_size_override("font_size", 19)
	cl.add_theme_color_override("font_color", UK_TEXT if chat_log.size() > 0 else UK_MUTED)
	cl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var csc := ScrollContainer.new()
	csc.custom_minimum_size = Vector2(0, 84)
	csc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	csc.add_child(cl)
	ccard.add_child(csc)
	room_box.add_child(ccard)
	var row3 := HBoxContainer.new()
	row3.add_theme_constant_override("separation", 10)
	var ce := LineEdit.new()
	ce.placeholder_text = "Type a message"
	ce.custom_minimum_size = Vector2(0, 62)
	ce.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ce.add_theme_font_size_override("font_size", 20)
	var cesb := StyleBoxFlat.new()
	cesb.bg_color = Color(0, 0, 0, 0.45)
	cesb.border_color = Color(1, 1, 1, 0.14)
	cesb.set_border_width_all(1)
	cesb.set_corner_radius_all(20)
	cesb.content_margin_left = 16
	cesb.content_margin_right = 16
	ce.add_theme_stylebox_override("normal", cesb)
	ce.add_theme_color_override("font_color", UK_TEXT)
	row3.add_child(ce)
	var sb := Button.new()
	sb.text = "SEND"
	sb.add_theme_font_size_override("font_size", 20)
	sb.custom_minimum_size = Vector2(140, 62)
	var ssb := StyleBoxFlat.new()
	ssb.bg_color = Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.18)
	ssb.border_color = Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.55)
	ssb.set_border_width_all(1)
	ssb.set_corner_radius_all(999)
	sb.add_theme_stylebox_override("normal", ssb)
	sb.add_theme_stylebox_override("hover", ssb)
	sb.add_theme_color_override("font_color", UK_TEXT)
	sb.pressed.connect(func() -> void:
		var msg := ce.text.strip_edges()
		if msg == "":
			return
		if net_state == 2:
			ws.send_text(JSON.stringify({"t": "chat", "msg": msg}))
			ce.text = ""
		else:
			toast("Not connected. Join or create a room first."))
	row3.add_child(sb)
	room_box.add_child(row3)


func room_race_pressed() -> void:
	if net_state != 2 or net_room == "":
		toast("First CREATE or JOIN a room.")
		return
	rt_key = net_room
	cur_mode = 1
	close_modal()
	start_game()


func rt_send_queue() -> void:
	rt_t = 0.0
	ws.send_text(JSON.stringify({"t": "queue", "key": rt_key, "name": "Player", "skin": equipped}))


func rt_search() -> void:
	if rt_panel == null:
		var r := make_modal(room_panel.get_parent(), "FINDING REAL PLAYERS", 880, 520, true)
		rt_panel = r[0]
		rt_lbl = Label.new()
		rt_lbl.add_theme_font_size_override("font_size", 26)
		rt_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r[1].add_child(rt_lbl)
		var tb := Button.new()
		tb.text = "TIME TRIAL (solo, vs the clock)"
		tb.add_theme_font_size_override("font_size", 24)
		tb.custom_minimum_size = Vector2(0, 64)
		tb.pressed.connect(rt_time_trial)
		r[1].add_child(tb)
	rt_active = true
	rt_t = 0.0
	rt_players = []
	rt_bots = false
	rt_lbl.text = "Connecting..."
	open_modal(rt_panel)
	if net_state == 2:
		rt_send_queue()
	else:
		net_connect("")


func rt_cancel() -> void:
	if rt_active and net_state == 2:
		ws.send_text(JSON.stringify({"t": "unqueue"}))
	rt_active = false


func rt_time_trial() -> void:
	rt_cancel()
	rt_players = []
	rt_bots = false
	rt_go = true
	close_modal()
	start_game()


func rt_start_bots() -> void:
	rt_cancel()
	rt_players = []
	rt_bots = true
	rt_go = true
	close_modal()
	start_game()


func rt_tick(delta: float) -> void:
	if not rt_active:
		return
	if cur_modal != rt_panel:
		rt_cancel()
		return
	rt_t += delta
	var left := maxi(0, 20 - int(rt_t))
	var st := "Searching for real players..."
	if net_state == 1:
		st = "Connecting (the free server can take up to a minute to wake)..."
	elif net_state == 3:
		st = "Server not reachable right now."
	rt_lbl.text = "%s\nOnline now: %d    Waiting: %d\n\nIf nobody joins, labelled bots (not real players) join the race in %d s.\nOr pick Time Trial." % [st, rt_online, rt_queued, left]
	if rt_t >= 20.0 and net_state != 1:
		rt_start_bots()
	elif rt_t >= 75.0:
		rt_start_bots()


func room_bot_pressed() -> void:
	play_sfx("ui")
	if squad[0] == null:
		toggle_squad(0)
	elif squad[1] == null:
		toggle_squad(1)
	else:
		toast("Room full (2 bot slots)")
	refresh_room()


func share_room_code() -> void:
	if net_state != 2 or net_room == "":
		toast("Pehle CREATE ROOM karo: uska code yahan se share hoga.")
		return
	var txt := "Slide Runner me mere room me aa! Room code: %s  |  Free APK: %s" % [net_room, APK_URL]
	DisplayServer.clipboard_set(txt)
	play_sfx("ui")
	toast("Room code copied! Ab WhatsApp pe bhej do.")


func start_custom_race(bots_n: int) -> void:
	play_sfx("ui")
	custom_race = true
	race_slots = bots_n
	cur_mode = 1
	save_settings()
	close_modal()
	if net_state != 2:
		net_connect("")
	start_game()


func net_connect(code: String) -> void:
	if net_state == 1 or net_state == 2:
		return
	net_room = code.to_upper()
	net_status = "Connecting to relay (free server can take ~1 min to wake)..."
	net_state = 1
	var err := ws.connect_to_url(RELAY)
	if err != OK:
		net_state = 3
		net_status = "Connection failed."
	refresh_room()


func net_poll(delta: float) -> void:
	ws.poll()
	var st := ws.get_ready_state()
	if net_state == 1:
		if st == WebSocketPeer.STATE_OPEN:
			net_state = 2
			ws.send_text(JSON.stringify({"t": "join", "room": net_room, "name": "Player", "skin": equipped}))
		elif st == WebSocketPeer.STATE_CLOSED:
			net_state = 3
			net_status = "Server asleep or unreachable. Tap JOIN/CREATE to retry."
			refresh_room()
	elif net_state == 2:
		if st != WebSocketPeer.STATE_OPEN:
			net_state = 3
			net_status = "Disconnected. Tap JOIN/CREATE to retry."
			var ids := net_peers.keys()
			for pid in ids:
				net_drop_peer(int(pid))
			refresh_room()
			return
		while ws.get_available_packet_count() > 0:
			net_handle(ws.get_packet().get_string_from_utf8())
		net_send_t -= delta
		if net_send_t <= 0.0:
			net_send_t = 5.0
			ws.send_text(JSON.stringify({"t": "ping"}))


func net_add_peer(pid: int, pname: String, pskin: int) -> void:
	if net_peers.has(pid) or lobby == null:
		return
	var rg2 := bot_rig(clampi(pskin, 0, SKINS.size() - 1))
	lobby.add_child(rg2)
	rg2.position = PEER_POS[net_peers.size() % PEER_POS.size()]
	rg2.rotation.y = PI
	net_peers[pid] = {"rig": rg2, "name": pname, "yaw": PI, "emote_t": 0.0, "emote_d": 1.0}
	if cur_modal == room_panel:
		refresh_room()


func net_drop_peer(pid: int) -> void:
	if not net_peers.has(pid):
		return
	var pr: Dictionary = net_peers[pid]
	if is_instance_valid(pr["rig"]):
		pr["rig"].queue_free()
	net_peers.erase(pid)
	if cur_modal == room_panel:
		refresh_room()


func net_handle(txt: String) -> void:
	var m = JSON.parse_string(txt)
	if typeof(m) != TYPE_DICTIONARY:
		return
	var tt := String(m.get("t", ""))
	if tt == "joined":
		if rt_active:
			rt_send_queue()
		net_id = int(m.get("id", 0))
		net_room = String(m.get("room", ""))
		net_status = "Online. Room code: " + net_room + " (share it with friends)"
		for p in m.get("peers", []):
			net_add_peer(int(p.get("id", 0)), String(p.get("name", "Player")), int(p.get("skin", 0)))
		toast("Joined room " + net_room)
		refresh_room()
	elif tt == "peer_join":
		var p2: Dictionary = m.get("peer", {})
		net_add_peer(int(p2.get("id", 0)), String(p2.get("name", "Player")), int(p2.get("skin", 0)))
		toast(String(p2.get("name", "Player")) + " joined the room")
	elif tt == "peer_leave":
		net_drop_peer(int(m.get("id", 0)))
	elif tt == "peer_state":
		var pid := int(m.get("id", -1))
		if net_peers.has(pid):
			var pr2: Dictionary = net_peers[pid]
			var em2 := int(m.get("emote", -1))
			if em2 >= 0 and em2 < EMOTE_DUR.size():
				pr2["emote_d"] = EMOTE_DUR[em2]
				pr2["emote_t"] = EMOTE_DUR[em2]
	elif tt == "chat":
		chat_log.append(String(m.get("name", "?")) + ": " + String(m.get("msg", "")))
		if chat_log.size() > 6:
			chat_log.pop_front()
		if cur_modal == room_panel:
			refresh_room()
	elif tt == "online":
		rt_online = int(m.get("n", 0))
		rt_queued = int(m.get("q", 0))
	elif tt == "race_start":
		if rt_active:
			var me := int(m.get("you", 0))
			rt_players = []
			for rp in m.get("players", []):
				if int(rp.get("id", 0)) != me:
					rt_players.append(rp)
			rt_bots = false
			rt_active = false
			rt_go = true
			close_modal()
			start_game()
	elif tt == "rpos":
		for rb in bots:
			if rb.has("nid") and int(rb["nid"]) == int(m.get("id", -2)):
				rb["tgt"] = float(m.get("d", 0.0))
				rb["tu"] = float(m.get("u", 0.0))
	elif tt == "rleft":
		for rb2 in bots:
			if rb2.has("nid") and int(rb2["nid"]) == int(m.get("id", -2)):
				rb2["left"] = true
				toast(str(rb2["name"]) + " left the race")
	elif tt == "full":
		net_status = "Room is full (8 players)."
		refresh_room()


func update_lobby_ui() -> void:
	if pf_name == null:
		return
	var li := level_info()
	pf_name.text = pname
	pf_lvl.text = "LV %d" % int(li[0])
	pf_bar.value = float(li[1])
	pf_cc.text = country
	var rt := rank_tier()
	pf_rank.text = str(rt[0])
	pf_rank_ic.color = rt[1]
	var skn: Dictionary = SKINS[equipped]
	pf_av_in.get_theme_stylebox("panel").bg_color = skn["body"]
	cur_coins.text = str(wallet)
	cur_dia.text = str(dia)
	var t := pass_tier()
	pass_lbl.text = "Tier %d / 30   %s" % [t, "PREMIUM" if pass_prem else "FREE"]
	pass_bar2.value = 100.0 if t >= 30 else float(pass_xp % 100)
	var mc := map_colors(cur_map)
	thumb_a.color = mc[0]
	thumb_b.color = mc[2]
	thumb_c.color = mc[3]
	card_map.text = MAP_SHORT[cur_map]
	card_mode.text = str(MODES[cur_mode][0])
	dot_streak.visible = mission_claimable() or streak_msg != ""
	dot_spin.visible = spin_day != int(Time.get_unix_time_from_system() / 86400.0)


func update_lobby_anim(delta: float) -> void:
	if shine:
		var ph := fmod(run_time, 2.4) / 2.4
		shine.position = Vector2(-80.0 + ph * 560.0, -60.0)
	play_btn.scale = Vector2.ONE * (1.0 + 0.025 * sin(run_time * 4.0))
	if toast_t > 0.0:
		toast_t -= delta
		toast_lbl.modulate.a = clampf(toast_t * 2.0, 0.0, 1.0)
	lan_poll(delta)
	if ad_t > 0.0:
		ad_t -= delta
		if is_instance_valid(ad_claim):
			if ad_t <= 0.0:
				ad_claim.text = "CLAIM REWARD"
				ad_claim.disabled = false
			else:
				ad_claim.text = "Reward in %ds" % int(ceil(ad_t))
	if dot_streak:
		dot_streak.scale = Vector2.ONE * (1.0 + 0.15 * sin(run_time * 6.0))
		dot_spin.scale = dot_streak.scale
	var vis := state == 0 and cur_modal == null
	for i in range(squad_btns.size()):
		var b: Button = squad_btns[i]
		b.visible = vis
		var wp: Vector3 = LOBBY + SQUAD_POS[i] + Vector3(0, 2.3 if squad[i] != null else 1.0, 0)
		if cam.is_position_behind(wp):
			b.visible = false
			continue
		var sp := cam.unproject_position(wp)
		b.position = sp - b.size / 2.0
		if squad[i] != null:
			b.text = str(squad_nm[i])
			b.add_theme_font_size_override("font_size", 16)
			b.size = Vector2(110, 36)
		else:
			b.text = "+"
			b.add_theme_font_size_override("font_size", 34)
			b.size = Vector2(70, 70)


# ---- daily spin (free, once per day, no money)
func open_spin() -> void:
	spin_msg = ""
	refresh_spin()
	fit_modal(spin_panel, spin_box)
	open_modal(spin_panel)


func sp_card(accent: Color) -> PanelContainer:
	var c := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.05)
	sb.border_color = Color(accent.r, accent.g, accent.b, 0.30)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(18)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	c.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	c.add_child(v)
	return c


func sp_pill(b: Button, col: Color, big := false) -> void:
	var n := StyleBoxFlat.new()
	n.bg_color = Color(col.r * 0.30, col.g * 0.30, col.b * 0.30, 0.92)
	n.border_color = col
	n.set_border_width_all(2)
	n.set_corner_radius_all(26)
	n.content_margin_top = 12
	n.content_margin_bottom = 12
	var h := n.duplicate() as StyleBoxFlat
	h.bg_color = Color(col.r * 0.45, col.g * 0.45, col.b * 0.45, 0.95)
	var p := n.duplicate() as StyleBoxFlat
	p.bg_color = col
	p.border_color = Color(1, 1, 1, 0.85)
	var d := n.duplicate() as StyleBoxFlat
	d.bg_color = Color(1, 1, 1, 0.04)
	d.border_color = Color(1, 1, 1, 0.12)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("disabled", d)
	b.add_theme_color_override("font_color", UK_TEXT)
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	b.add_theme_color_override("font_disabled_color", Color(UK_MUTED.r, UK_MUTED.g, UK_MUTED.b, 0.55))
	b.add_theme_font_size_override("font_size", 22 if big else 18)
	b.custom_minimum_size = Vector2(0, 60 if big else 48)


func sp_label(txt: String, sz: int, col: Color, wrap := true) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func refresh_spin() -> void:
	clear_box(spin_box)
	var today := int(Time.get_unix_time_from_system() / 86400.0)
	var head := sp_card(UK_GOLD)
	var hv: VBoxContainer = head.get_child(0)
	hv.add_child(sp_label("EVENTS", 15, UK_MUTED))
	hv.add_child(sp_label("LUCK ROYALE", 34, UK_TEXT, false))
	hv.add_child(sp_label("Spins use vouchers or diamonds earned in game - never real money.", 15, UK_MUTED))
	var chips := HBoxContainer.new()
	chips.add_theme_constant_override("separation", 10)
	var c1 := sp_card(UK_GOLD)
	(c1.get_child(0) as VBoxContainer).add_child(sp_label("%d VOUCHERS" % royale_vouchers, 18, UK_GOLD, false))
	var c2 := sp_card(UK_CYAN)
	(c2.get_child(0) as VBoxContainer).add_child(sp_label("%d DIAMONDS" % dia, 18, UK_CYAN, false))
	chips.add_child(c1)
	chips.add_child(c2)
	hv.add_child(chips)
	spin_box.add_child(head)

	var rc := sp_card(UK_CYAN)
	var rv: VBoxContainer = rc.get_child(0)
	rv.add_child(sp_label("ROYALE WHEEL", 20, UK_CYAN, false))
	var rw := make_wheel(ROYALE_ICONS, ROYALE_COLS)
	royale_wheel = rw.get_child(0)
	rv.add_child(rw)
	royale_lbl = sp_label(royale_msg if royale_msg != "" else "Royale pool: diamonds, coins, pass XP, streak shields, vouchers, locked skins.", 20, UK_TEXT)
	royale_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	royale_lbl.custom_minimum_size = Vector2(0, 84)
	rv.add_child(royale_lbl)
	var rb := Button.new()
	rb.text = "SPIN ROYALE - 1 VOUCHER"
	rb.disabled = royale_vouchers < 1 or royaling
	sp_pill(rb, UK_CYAN)
	rb.pressed.connect(do_royale.bind(false))
	rv.add_child(rb)
	var rb2 := Button.new()
	rb2.text = "SPIN ROYALE - 40 DIAMONDS"
	rb2.disabled = dia < 40 or royaling
	sp_pill(rb2, UK_GOLD)
	rb2.pressed.connect(do_royale.bind(true))
	rv.add_child(rb2)
	spin_box.add_child(rc)

	var fc := sp_card(UK_ORANGE)
	var fv: VBoxContainer = fc.get_child(0)
	fv.add_child(sp_label("FREE DAILY SPIN", 20, UK_ORANGE, false))
	var dw := make_wheel(SPIN_ICONS, SPIN_COLS)
	spin_wheel = dw.get_child(0)
	fv.add_child(dw)
	spin_lbl = sp_label(spin_msg if spin_msg != "" else "Spin once a day for a free reward.", 24, UK_GOLD)
	spin_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	spin_lbl.custom_minimum_size = Vector2(0, 92)
	fv.add_child(spin_lbl)
	var sb := Button.new()
	if spin_day == today:
		sb.text = "COME BACK TOMORROW"
		sb.disabled = true
	else:
		sb.text = "SPIN - FREE"
		sb.disabled = spinning
		sb.pressed.connect(do_spin)
	sp_pill(sb, UK_ORANGE, true)
	fv.add_child(sb)
	spin_box.add_child(fc)

	var pc := sp_card(UK_MUTED)
	var pv: VBoxContainer = pc.get_child(0)
	pv.add_child(sp_label("POSSIBLE REWARDS", 15, UK_MUTED, false))
	pv.add_child(sp_label("50 / 100 / 200 coins, 5 diamonds, 40 pass XP, 1 streak shield.", 15, UK_TEXT))
	spin_box.add_child(pc)

	var ec := sp_card(UK_MUTED)
	var ev: VBoxContainer = ec.get_child(0)
	ev.add_child(sp_label("EVENTS", 15, UK_MUTED, false))
	ev.add_child(sp_label("Weekend events are still a placeholder - nothing is scheduled yet. The spin is free only: no paid spins, no real money.", 15, UK_MUTED))
	spin_box.add_child(ec)


func do_spin() -> void:
	var today := int(Time.get_unix_time_from_system() / 86400.0)
	if spin_day == today or spinning:
		return
	spin_day = today
	spinning = true
	var pick := rng.randi_range(0, SPIN_R.size() - 1)
	play_sfx("whoosh")
	if is_instance_valid(spin_lbl):
		spin_lbl.text = "Spinning..."
	if is_instance_valid(spin_wheel):
		spin_wheel.rotation = 0.0
		var tws := create_tween()
		tws.tween_property(spin_wheel, "rotation", TAU * 4.0 - (float(pick) + 0.5) * TAU / SPIN_R.size(), 1.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		await tws.finished
	var tw := create_tween()
	tw.tween_callback(func() -> void:
		spinning = false
		var kind: int = int(SPIN_R[pick][1])
		if kind == 0:
			wallet += 50
		elif kind == 1:
			wallet += 100
		elif kind == 2:
			wallet += 200
		elif kind == 3:
			dia += 5
		elif kind == 4:
			add_pass_xp(40)
		else:
			shields += 1
		spin_msg = "You won: " + str(SPIN_R[pick][0])
		play_sfx("coin")
		reward_pop(str(SPIN_R[pick][0]), UK_ORANGE)
		save_settings()
		refresh_spin()
		refresh_hud())

func do_royale(use_dia: bool) -> void:
	if royaling:
		return
	if use_dia:
		if dia < 40:
			return
		dia -= 40
	else:
		if royale_vouchers < 1:
			return
		royale_vouchers -= 1
	royaling = true
	var pick := rng.randi_range(0, ROYALE_R.size() - 1)
	play_sfx("whoosh")
	if is_instance_valid(royale_lbl):
		royale_lbl.text = "Spinning..."
	if is_instance_valid(royale_wheel):
		royale_wheel.rotation = 0.0
		var twr := create_tween()
		twr.tween_property(royale_wheel, "rotation", TAU * 4.0 - (float(pick) + 0.5) * TAU / ROYALE_R.size(), 1.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		await twr.finished
	var tw := create_tween()
	tw.tween_callback(func() -> void:
		royaling = false
		var kind: int = int(ROYALE_R[pick][1])
		royale_msg = "Won " + str(ROYALE_R[pick][0]) + "!"
		reward_pop(str(ROYALE_R[pick][0]), UK_CYAN)
		if kind == 0:
			dia += 30
		elif kind == 1:
			dia += 80
		elif kind == 2:
			wallet += 150
		elif kind == 3:
			wallet += 400
		elif kind == 4:
			pass_xp += 80
		elif kind == 5:
			shields += 1
		elif kind == 6:
			royale_vouchers += 1
		elif kind == 7:
			var locked: Array = []
			for i in range(SKINS.size()):
				if not unlocked.has(i):
					locked.append(i)
			if locked.is_empty():
				wallet += 300
				royale_msg = "All skins owned - won 300 coins instead!"
			else:
				var si: int = int(locked[rng.randi_range(0, locked.size() - 1)])
				unlocked.append(si)
				royale_msg = "Won skin: " + str(SKINS[si]["n"]) + "!"
		play_sfx("coin")
		save_settings()
		refresh_spin())


func build_lobby_stub_end() -> void:
	pass


func build_menu_unused() -> void:
	pass


func build_menu(layer: Node) -> void:
	menu_box = Control.new()
	menu_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(menu_box)
	compute_insets()
	nav_col = Control.new()
	nav_col.set_anchors_preset(Control.PRESET_FULL_RECT)
	nav_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_box.add_child(nav_col)
	build_lobby_ui(nav_col)
	play_btn = menu_button("PLAY", 320, play_pressed)
	play_btn.add_theme_font_size_override("font_size", 64)
	var psb := uk_play_style()
	play_btn.clip_contents = true
	for fc in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		play_btn.add_theme_color_override(fc, Color(1, 1, 1))
	play_btn.add_theme_color_override("font_outline_color", Color(0.5, 0.2, 0.0))
	play_btn.add_theme_constant_override("outline_size", 8)
	shine = ColorRect.new()
	shine.color = Color(1, 1, 1, 0.38)
	shine.size = Vector2(46, 260)
	shine.rotation = 0.45
	shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	play_btn.add_child(shine)
	play_btn.add_theme_stylebox_override("normal", psb)
	play_btn.add_theme_stylebox_override("hover", psb)
	play_btn.add_theme_stylebox_override("pressed", psb)
	play_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	play_btn.offset_left = -(ins_r + 700.0)
	play_btn.offset_top = -(ins_b + 186.0)
	play_btn.offset_right = -ins_r
	play_btn.offset_bottom = -(ins_b + 34.0)
	play_btn.pivot_offset = Vector2(350, 76)
	menu_box.add_child(play_btn)
	revive_btn = menu_button("REVIVE + SHIELD (watch ad)", 320, func() -> void:
		if not admob_on or admob_rw == null:
			return
		start_ad("shield"))
	revive_btn.add_theme_font_size_override("font_size", 24)
	revive_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	revive_btn.offset_left = -(ins_r + 390.0)
	revive_btn.offset_top = -(ins_b + 216.0)
	revive_btn.offset_right = -ins_r
	revive_btn.offset_bottom = -(ins_b + 156.0)
	revive_btn.visible = false
	menu_box.add_child(revive_btn)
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
	lobby_title.visible = false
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
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(fade_rect)
	flash_rect = ColorRect.new()
	flash_rect.color = Color(1, 1, 1, 0)
	flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(flash_rect)
	# keep the full-screen flash under the HUD text: on the crash card the tint was drawn
	# over the result text and made it unreadable
	layer.move_child(flash_rect, 0)
	toast_lbl = Label.new()
	toast_lbl.add_theme_font_size_override("font_size", 26)
	toast_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	toast_lbl.add_theme_constant_override("outline_size", 8)
	toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_lbl.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	toast_lbl.offset_left = -400.0
	toast_lbl.offset_right = 400.0
	toast_lbl.offset_top = -200.0
	toast_lbl.offset_bottom = -150.0
	toast_lbl.modulate.a = 0.0
	toast_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(toast_lbl)
	var rsp := make_modal(layer, "EVENTS & DAILY SPIN", 700, 560, true)
	spin_panel = rsp[0]
	spin_box = rsp[1]
	var rp := make_modal(layer, "SLIDE PASS", 900, 660, true)
	pass_panel = rp[0]
	pass_panel.anchor_top = 0.045
	pass_panel.anchor_bottom = 0.63
	pass_box = rp[1]
	var rs := make_modal(layer, "STORE", 800, 1010)
	store_panel = rs[0]
	store_box = rs[1]
	var rl := make_modal(layer, "LOADOUT & POWER-UPS", 820, 640, true)
	load_panel = rl[0]
	load_box = rl[1]
	build_pu_hud(layer)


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
	var r := make_modal(layer, "MODE SELECT", 820, 660, true)
	mode_panel = r[0]
	mode_box = r[1]


func cine_tint(i: int) -> void:
	cine_map = i
	cine_mode = -1
	var cols: Array = map_colors(i)
	set_zone_look(i, 1.0)
	lobby_light.light_color = cols[3]
	for g in lobby_glow:
		var m := g.material_override as StandardMaterial3D
		m.albedo_color = cols[3]
		m.emission = cols[3]
	play_sfx("whoosh", -8.0)
	toast("Previewing " + MAP_SHORT[i])


func cine_tint_mode(i: int) -> void:
	cine_mode = i
	cine_map = -1
	# MODE_COL has 6 colours but MODES has 10 entries - indexing it directly crashed the
	# game when a preview was opened on mode 7 and up
	var c: Color = MODE_COL[i % MODE_COL.size()]
	lobby_light.light_color = c
	for g in lobby_glow:
		var m := g.material_override as StandardMaterial3D
		m.albedo_color = c
		m.emission = c
	play_sfx("whoosh", -8.0)
	toast("Previewing " + str(MODES[i][0]))


func preview_map(i: int) -> void:
	cine_tint(i)
	start_cine(MAP_SHORT[i] + "  -  GAMEPLAY PREVIEW", i, -1)


func preview_mode(i: int) -> void:
	cine_tint_mode(i)
	start_cine(str(MODES[i][0]) + "  -  GAMEPLAY PREVIEW", -1, i)


func open_mode() -> void:
	refresh_mode()
	fit_modal(mode_panel, mode_box)
	open_modal(mode_panel)
	cine_tint_mode(cur_mode)


func refresh_mode() -> void:
	clear_box(mode_box)
	for i in range(MODES.size()):
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var t := Label.new()
		t.text = MODES[i][0]
		t.add_theme_font_size_override("font_size", 28)
		t.add_theme_color_override("font_color", UK_TEXT)
		t.custom_minimum_size = Vector2(0, 38)
		row.add_child(t)
		var d := Label.new()
		d.text = MODES[i][1]
		d.add_theme_font_size_override("font_size", 19)
		d.add_theme_color_override("font_color", UK_MUTED)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size = Vector2(720, 44)
		row.add_child(d)
		var hr := HBoxContainer.new()
		hr.add_theme_constant_override("separation", 8)
		var b := Button.new()
		b.text = "Selected" if i == cur_mode else "Select"
		b.disabled = (i == cur_mode)
		b.add_theme_font_size_override("font_size", 24)
		b.add_theme_stylebox_override("normal", hud_pill(UK_ORANGE, 0.30, true))
		b.add_theme_stylebox_override("hover", hud_pill(UK_ORANGE, 0.42, true))
		b.add_theme_stylebox_override("pressed", hud_pill(UK_ORANGE, 0.54, true))
		b.add_theme_stylebox_override("disabled", hud_pill(UK_MUTED, 0.05))
		b.add_theme_color_override("font_color", Color(1.0, 0.97, 0.90))
		b.add_theme_color_override("font_disabled_color", UK_MUTED)
		b.custom_minimum_size = Vector2(360, 58)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(select_mode.bind(i))
		hr.add_child(b)
		var pv := Button.new()
		pv.text = "Preview"
		pv.add_theme_font_size_override("font_size", 22)
		pv.custom_minimum_size = Vector2(200, 58)
		pv.add_theme_stylebox_override("normal", hud_pill(UK_CYAN, 0.10))
		pv.add_theme_stylebox_override("hover", hud_pill(UK_CYAN, 0.18))
		pv.add_theme_stylebox_override("pressed", hud_pill(UK_CYAN, 0.26))
		pv.add_theme_color_override("font_color", UK_TEXT)
		pv.pressed.connect(preview_mode.bind(i))
		hr.add_child(pv)
		row.add_child(hr)
		var mcol: Color = MODE_COL[i % MODE_COL.size()]
		var cardw := PanelContainer.new()
		var csb := StyleBoxFlat.new()
		csb.bg_color = Color(0.04, 0.06, 0.13, 0.55)
		csb.border_color = Color(mcol.r, mcol.g, mcol.b, 0.40)
		csb.set_border_width_all(2)
		csb.set_corner_radius_all(18)
		csb.shadow_color = Color(mcol.r, mcol.g, mcol.b, 0.18)
		csb.shadow_size = 8
		csb.content_margin_left = 12
		csb.content_margin_right = 12
		csb.content_margin_top = 10
		csb.content_margin_bottom = 10
		cardw.add_theme_stylebox_override("panel", csb)
		cardw.add_child(row)
		mode_box.add_child(cardw)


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
		if t == 10:
			return {"coins": 0, "dia": 0, "skin": -1, "entry": 1, "label": "Entry: Neon Ring Burst"}
		if t == 20:
			return {"coins": 0, "dia": 0, "skin": -1, "entry": 2, "label": "Entry: Drift-In"}
		return {"coins": 40 + t * 10, "dia": 0, "skin": -1, "entry": -1, "label": "%d coins" % (40 + t * 10)}
	if t == 3:
		return {"coins": 0, "dia": 0, "skin": -1, "entry": 3, "label": "Entry: Golden Flash"}
	if t == 6:
		return {"coins": 0, "dia": 0, "skin": 6, "entry": -1, "label": "Skin: Neon Samurai"}
	if t == 15:
		return {"coins": 0, "dia": 0, "skin": 7, "entry": -1, "label": "Skin: Phoenix"}
	if t == 30:
		return {"coins": 0, "dia": 0, "skin": 8, "entry": -1, "label": "Skin: Slide Legend"}
	if t % 5 == 0:
		return {"coins": 0, "dia": 20, "skin": -1, "entry": -1, "label": "20 diamonds"}
	return {"coins": 100 + t * 15, "dia": 0, "skin": -1, "entry": -1, "label": "%d coins" % (100 + t * 15)}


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
	if int(r["entry"]) >= 0 and not entries_unl.has(int(r["entry"])):
		entries_unl.append(int(r["entry"]))
	lst.append(t)
	api.track("pass_claim", {"tier": t, "prem": prem})
	play_sfx("reward")
	var rmsg := "+%d coins" % int(r["coins"])
	if int(r["dia"]) > 0:
		rmsg += "  +%d diamonds" % int(r["dia"])
	reward_pop(rmsg, UK_GOLD)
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


func pass_track(prem: bool, t: int) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 262)
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	sc.add_child(row)
	for i in range(1, 31):
		var reached := i <= t
		var r := pass_reward(i, prem)
		var card := Panel.new()
		card.custom_minimum_size = Vector2(276, 250)
		var sb := StyleBoxFlat.new()
		if prem:
			sb.bg_color = Color(0.3, 0.22, 0.05, 0.95) if pass_prem else Color(0.1, 0.09, 0.06, 0.95)
			sb.border_color = Color(1.0, 0.8, 0.2) if pass_prem else Color(0.45, 0.38, 0.2)
		else:
			sb.bg_color = Color(0.08, 0.12, 0.2, 0.95) if reached else Color(0.06, 0.07, 0.1, 0.95)
			sb.border_color = Color(0.4, 0.6, 1.0) if reached else Color(0.3, 0.33, 0.4)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(18)
		sb.shadow_color = Color(0, 0, 0, 0.3)
		sb.shadow_size = 8
		card.add_theme_stylebox_override("panel", sb)
		if not reached:
			card.modulate = Color(1, 1, 1, 0.55)
		var vb := VBoxContainer.new()
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(vb)
		var tl := Label.new()
		tl.text = "TIER %d" % i
		tl.add_theme_font_size_override("font_size", 26)
		tl.add_theme_color_override("font_color", Color(1, 1, 1) if reached else Color(0.55, 0.6, 0.7))
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(tl)
		var ik := "coins"
		var icol := Color(1.0, 0.85, 0.3)
		if int(r["dia"]) > 0:
			ik = "diamond"
			icol = Color(0.4, 0.8, 1.0)
		elif int(r["skin"]) >= 0:
			ik = "skin"
			icol = Color(0.9, 0.6, 0.3)
		elif int(r["entry"]) >= 0:
			ik = "portal"
			icol = Color(0.8, 0.5, 1.0)
		var icn := IconArt.new(ik, icol, Color(1, 1, 1))
		icn.custom_minimum_size = Vector2(56, 56)
		vb.add_child(icn)
		var rl := Label.new()
		rl.text = str(r["label"])
		rl.add_theme_font_size_override("font_size", 20)
		rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rl.custom_minimum_size = Vector2(250, 78)
		vb.add_child(rl)
		vb.add_child(pass_claim_btn(i, prem))
		row.add_child(card)
	return sc


func refresh_pass() -> void:
	clear_box(pass_box)
	var t := pass_tier()
	var hcard := Panel.new()
	var hsb := StyleBoxFlat.new()
	hsb.bg_color = Color(UK_PANEL.r, UK_PANEL.g, UK_PANEL.b, 0.72)
	hsb.border_color = Color(UK_ORANGE.r, UK_ORANGE.g, UK_ORANGE.b, 0.35)
	hsb.set_border_width_all(1)
	hsb.set_corner_radius_all(22)
	hsb.shadow_color = Color(0, 0, 0, 0.35)
	hsb.shadow_size = 12
	hsb.content_margin_left = 18
	hsb.content_margin_right = 18
	hsb.content_margin_top = 14
	hsb.content_margin_bottom = 14
	hcard.add_theme_stylebox_override("panel", hsb)
	hcard.custom_minimum_size = Vector2(0, 172)
	pass_box.add_child(hcard)
	var hb := VBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	hcard.add_child(hb)
	var trow := HBoxContainer.new()
	trow.add_theme_constant_override("separation", 10)
	hb.add_child(trow)
	var kick := Label.new()
	kick.text = "SLIDE PASS"
	kick.add_theme_font_size_override("font_size", 18)
	kick.add_theme_color_override("font_color", UK_MUTED)
	trow.add_child(kick)
	var spc := Control.new()
	spc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	trow.add_child(spc)
	var chipl := Label.new()
	chipl.text = "XP %d   COINS %d   DIAMONDS %d" % [pass_xp, wallet, dia]
	chipl.add_theme_font_size_override("font_size", 18)
	chipl.add_theme_color_override("font_color", UK_MUTED)
	trow.add_child(chipl)
	var tl2 := Label.new()
	tl2.text = "TIER %d / 30" % t
	tl2.add_theme_font_size_override("font_size", 34)
	tl2.add_theme_color_override("font_color", UK_TEXT)
	hb.add_child(tl2)
	var pb := ProgressBar.new()
	pb.custom_minimum_size = Vector2(0, 22)
	pb.max_value = 100.0
	pb.value = 100.0 if t >= 30 else float(pass_xp % 100)
	pb.show_percentage = false
	pb.add_theme_stylebox_override("background", uk_bar_bg())
	pb.add_theme_stylebox_override("fill", uk_bar_fill(UK_ORANGE))
	hb.add_child(pb)
	var nx := Label.new()
	nx.text = "MAX TIER" if t >= 30 else "%d XP to tier %d - every run, mission and streak adds XP" % [100 - pass_xp % 100, t + 1]
	nx.add_theme_font_size_override("font_size", 18)
	nx.add_theme_color_override("font_color", UK_MUTED)
	hb.add_child(nx)
	var pbtn := Button.new()
	pbtn.add_theme_font_size_override("font_size", 22)
	pbtn.custom_minimum_size = Vector2(0, 56)
	var pst := StyleBoxFlat.new()
	pst.bg_color = Color(UK_ORANGE.r, UK_ORANGE.g, UK_ORANGE.b, 0.16)
	pst.border_color = Color(UK_ORANGE.r, UK_ORANGE.g, UK_ORANGE.b, 0.55)
	pst.set_border_width_all(1)
	pst.set_corner_radius_all(18)
	pbtn.add_theme_stylebox_override("normal", pst)
	var pst_h := pst.duplicate() as StyleBoxFlat
	pst_h.bg_color = Color(UK_ORANGE.r, UK_ORANGE.g, UK_ORANGE.b, 0.28)
	pbtn.add_theme_stylebox_override("hover", pst_h)
	var pst_d := pst.duplicate() as StyleBoxFlat
	pst_d.bg_color = Color(0.1, 0.12, 0.18, 0.8)
	pst_d.border_color = Color(1, 1, 1, 0.10)
	pbtn.add_theme_stylebox_override("disabled", pst_d)
	pbtn.add_theme_color_override("font_color", UK_TEXT)
	pbtn.add_theme_color_override("font_disabled_color", UK_MUTED)
	if pass_prem:
		pbtn.text = "PREMIUM UNLOCKED"
		pbtn.disabled = true
	else:
		pbtn.text = "Unlock Premium track: 500 diamonds"
		pbtn.disabled = dia < 500
		pbtn.pressed.connect(buy_pass)
	pass_box.add_child(pbtn)
	var fl := Label.new()
	fl.text = "FREE TRACK - slide the row"
	fl.add_theme_font_size_override("font_size", 18)
	fl.add_theme_color_override("font_color", UK_CYAN)
	pass_box.add_child(fl)
	pass_box.add_child(pass_track(false, t))
	var pl2 := Label.new()
	pl2.text = "PREMIUM TRACK - slide the row" if pass_prem else "PREMIUM TRACK - locked, unlock above"
	pl2.add_theme_font_size_override("font_size", 18)
	pl2.add_theme_color_override("font_color", UK_GOLD)
	pass_box.add_child(pl2)
	pass_box.add_child(pass_track(true, t))
	var ncard := Panel.new()
	var nsb := StyleBoxFlat.new()
	nsb.bg_color = Color(UK_ORANGE.r, UK_ORANGE.g, UK_ORANGE.b, 0.10)
	nsb.border_color = Color(UK_ORANGE.r, UK_ORANGE.g, UK_ORANGE.b, 0.35)
	nsb.set_border_width_all(1)
	nsb.set_corner_radius_all(18)
	nsb.content_margin_left = 16
	nsb.content_margin_right = 16
	nsb.content_margin_top = 12
	nsb.content_margin_bottom = 12
	ncard.add_theme_stylebox_override("panel", nsb)
	ncard.custom_minimum_size = Vector2(0, 92)
	pass_box.add_child(ncard)
	var nv := VBoxContainer.new()
	nv.add_theme_constant_override("separation", 4)
	ncard.add_child(nv)
	var nk := Label.new()
	nk.text = "ALL FREE TIERS COMPLETE" if t >= 30 else "NEXT REWARD - TIER %d" % (t + 1)
	nk.add_theme_font_size_override("font_size", 18)
	nk.add_theme_color_override("font_color", UK_ORANGE)
	nv.add_child(nk)
	var nv2 := Label.new()
	nv2.text = "Premium track still has 30 rewards" if t >= 30 else str(pass_reward(t + 1, false)["label"])
	nv2.add_theme_font_size_override("font_size", 22)
	nv2.add_theme_color_override("font_color", UK_TEXT)
	nv2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nv.add_child(nv2)
	var fcard := Panel.new()
	var fsb := StyleBoxFlat.new()
	fsb.bg_color = Color(1, 1, 1, 0.05)
	fsb.border_color = Color(1, 1, 1, 0.10)
	fsb.set_border_width_all(1)
	fsb.set_corner_radius_all(18)
	fsb.content_margin_left = 16
	fsb.content_margin_right = 16
	fsb.content_margin_top = 12
	fsb.content_margin_bottom = 12
	fcard.add_theme_stylebox_override("panel", fsb)
	fcard.custom_minimum_size = Vector2(0, 58)
	pass_box.add_child(fcard)
	var frow := HBoxContainer.new()
	fcard.add_child(frow)
	var f1 := Label.new()
	f1.text = "CLAIMED  FREE %d / 30    PREMIUM %d / 30" % [pass_cf.size(), pass_cp.size()]
	f1.add_theme_font_size_override("font_size", 18)
	f1.add_theme_color_override("font_color", UK_MUTED)
	frow.add_child(f1)
	var note := Label.new()
	note.text = "Sandbox build: premium unlock uses mock diamonds, no real payment."
	note.add_theme_font_size_override("font_size", 18)
	note.add_theme_color_override("font_color", UK_MUTED)
	pass_box.add_child(note)


func pass_claim_btn(i: int, prem: bool) -> Button:
	var b := Button.new()
	b.add_theme_font_size_override("font_size", 18)
	b.custom_minimum_size = Vector2(160, 48)
	var bst := StyleBoxFlat.new()
	bst.bg_color = Color(1, 1, 1, 0.06)
	bst.border_color = Color(1, 1, 1, 0.10)
	bst.set_border_width_all(1)
	bst.set_corner_radius_all(999)
	b.add_theme_stylebox_override("normal", bst)
	b.add_theme_stylebox_override("hover", bst)
	b.add_theme_stylebox_override("disabled", bst)
	b.add_theme_color_override("font_disabled_color", UK_MUTED)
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
		b.text = "CLAIM!"
		var sb := StyleBoxFlat.new()
		sb.bg_color = UK_GOLD
		sb.set_corner_radius_all(999)
		sb.shadow_color = Color(UK_GOLD.r, UK_GOLD.g, UK_GOLD.b, 0.45)
		sb.shadow_size = 6
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_stylebox_override("hover", sb)
		b.add_theme_color_override("font_color", Color(0.1, 0.08, 0.0))
		b.pressed.connect(claim_pass.bind(i, prem))
	return b


# ---- store (mock)
const PACKS := [[100, "Starter"], [550, "Value"], [1200, "Mega"]]


func refresh_store() -> void:
	clear_box(store_box)
	var wcard := PanelContainer.new()
	var wsb := StyleBoxFlat.new()
	wsb.bg_color = Color(UK_PANEL.r, UK_PANEL.g, UK_PANEL.b, 0.72)
	wsb.border_color = Color(UK_GOLD.r, UK_GOLD.g, UK_GOLD.b, 0.35)
	wsb.set_border_width_all(1)
	wsb.set_corner_radius_all(22)
	wsb.shadow_color = Color(0, 0, 0, 0.35)
	wsb.shadow_size = 12
	wsb.content_margin_left = 18
	wsb.content_margin_right = 18
	wsb.content_margin_top = 14
	wsb.content_margin_bottom = 14
	wcard.add_theme_stylebox_override("panel", wsb)
	store_box.add_child(wcard)
	# pinned above the list so it is always on screen, never clipped by the scroll area
	var nt := Label.new()
	nt.text = "No real payment is connected.\nPacks, bonuses and ads are sandbox placeholders for a later release."
	nt.add_theme_font_size_override("font_size", 17)
	nt.add_theme_color_override("font_color", UK_MUTED)
	nt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nt.custom_minimum_size = Vector2(0, 0)
	nt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	store_box.add_child(nt)
	var wrow := HBoxContainer.new()
	wrow.add_theme_constant_override("separation", 10)
	wcard.add_child(wrow)
	var wk := Label.new()
	wk.text = "YOUR WALLET"
	wk.add_theme_font_size_override("font_size", 18)
	wk.add_theme_color_override("font_color", UK_MUTED)
	wk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wrow.add_child(wk)
	var wc := Label.new()
	wc.text = "COINS %d" % wallet
	wc.add_theme_font_size_override("font_size", 24)
	wc.add_theme_color_override("font_color", UK_GOLD)
	wrow.add_child(wc)
	var wd := Label.new()
	wd.text = "DIAMONDS %d" % dia
	wd.add_theme_font_size_override("font_size", 24)
	wd.add_theme_color_override("font_color", UK_CYAN)
	wrow.add_child(wd)
	if store_msg != "":
		var m := Label.new()
		m.text = store_msg
		m.add_theme_font_size_override("font_size", 18)
		m.add_theme_color_override("font_color", UK_GOLD)
		store_box.add_child(m)
	var tabs := ["BONUS", "DIAMONDS", "WEEKLY", "GOLD & ITEMS"]
	var freeline := Label.new()
	freeline.text = "Diamond packs are free while Season 1 is running - no payment."
	freeline.add_theme_font_size_override("font_size", 18)
	freeline.add_theme_color_override("font_color", UK_SUCCESS)
	store_box.add_child(freeline)
	var tb := HBoxContainer.new()
	tb.add_theme_constant_override("separation", 8)
	store_box.add_child(tb)
	for i in range(tabs.size()):
		var b := Button.new()
		b.text = tabs[i]
		b.clip_text = true
		b.add_theme_font_size_override("font_size", 20)
		b.custom_minimum_size = Vector2(0, 58)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var tbs := StyleBoxFlat.new()
		tbs.bg_color = Color(1, 1, 1, 0.05)
		tbs.border_color = Color(1, 1, 1, 0.10)
		tbs.set_border_width_all(1)
		tbs.set_corner_radius_all(999)
		b.add_theme_stylebox_override("normal", tbs)
		b.add_theme_stylebox_override("hover", tbs)
		b.add_theme_color_override("font_color", UK_MUTED)
		if i == store_tab:
			var sb := StyleBoxFlat.new()
			sb.bg_color = UK_ORANGE
			sb.set_corner_radius_all(999)
			b.add_theme_stylebox_override("normal", sb)
			b.add_theme_stylebox_override("hover", sb)
			b.add_theme_color_override("font_color", Color(0.08, 0.05, 0.0))
		b.pressed.connect(func() -> void:
			store_tab = i
			play_sfx("ui")
			refresh_store())
		tb.add_child(b)
	var adr := HBoxContainer.new()
	adr.add_theme_constant_override("separation", 8)
	adr.add_child(badge_icon(Color(1.0, 0.85, 0.2), "diamond", Color(1, 1, 1), 44.0))
	var adb := Button.new()
	adb.text = "FREE 25 DIAMONDS  -  watch an ad"
	adb.add_theme_font_size_override("font_size", 22)
	adb.custom_minimum_size = Vector2(0, 66)
	var adbs := StyleBoxFlat.new()
	adbs.bg_color = Color(1, 1, 1, 0.05)
	adbs.border_color = Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.35)
	adbs.set_border_width_all(1)
	adbs.set_corner_radius_all(18)
	adb.add_theme_stylebox_override("normal", adbs)
	adb.add_theme_stylebox_override("hover", adbs)
	adb.add_theme_color_override("font_color", UK_TEXT)
	adb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	adb.alignment = HORIZONTAL_ALIGNMENT_LEFT
	adb.pressed.connect(func() -> void:
		start_ad("gems"))
	adr.add_child(adb)
	store_box.add_child(adr)
	var vdr := HBoxContainer.new()
	vdr.add_theme_constant_override("separation", 8)
	vdr.add_child(badge_icon(Color(0.4, 1.0, 0.6), "coins", Color(1, 1, 1), 44.0))
	var vdb := Button.new()
	vdb.text = "FREE 100 COINS  -  watch an ad"
	vdb.add_theme_font_size_override("font_size", 22)
	vdb.custom_minimum_size = Vector2(0, 66)
	var vdbs := StyleBoxFlat.new()
	vdbs.bg_color = Color(1, 1, 1, 0.05)
	vdbs.border_color = Color(UK_SUCCESS.r, UK_SUCCESS.g, UK_SUCCESS.b, 0.35)
	vdbs.set_border_width_all(1)
	vdbs.set_corner_radius_all(18)
	vdb.add_theme_stylebox_override("normal", vdbs)
	vdb.add_theme_stylebox_override("hover", vdbs)
	vdb.add_theme_color_override("font_color", UK_TEXT)
	vdb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vdb.alignment = HORIZONTAL_ALIGNMENT_LEFT
	vdb.pressed.connect(func() -> void:
		start_ad("coins"))
	vdr.add_child(vdb)
	store_box.add_child(vdr)
	if store_tab == 0:
		var pr := Panel.new()
		pr.custom_minimum_size = Vector2(0, 84)
		pr.add_theme_stylebox_override("panel", glass_style(Color(1.0, 0.8, 0.2), Color(0.25, 0.16, 0.05, 0.95)))
		var pl := Label.new()
		pl.text = "WELCOME BONUS: double diamonds, once per pack!"
		pl.add_theme_font_size_override("font_size", 22)
		pl.add_theme_color_override("font_color", UK_GOLD)
		pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		pl.set_anchors_preset(Control.PRESET_FULL_RECT)
		pr.add_child(pl)
		store_box.add_child(pr)
		var fp := [[80, "Mini"], [300, "Super"], [980, "Royal"]]
		for i in range(fp.size()):
			var lbl := "%s pack: %d + %d BONUS diamonds" % [fp[i][1], int(fp[i][0]), int(fp[i][0])]
			var hr2 := HBoxContainer.new()
			hr2.add_theme_constant_override("separation", 8)
			hr2.add_child(badge_icon(Color(0.4, 0.8, 1.0), "diamond", Color(1, 1, 1), 44.0))
			var b2 := store_btn(lbl, func() -> void:
				if not first_bonus.has(i):
					first_bonus.append(i)
					dia += int(fp[i][0]) * 2
					store_msg = "Bonus pack claimed: +%d diamonds!" % (int(fp[i][0]) * 2)
					play_sfx("coin")
					save_settings()
					refresh_store())
			if first_bonus.has(i):
				b2.text = lbl + "  -  CLAIMED"
				b2.disabled = true
			b2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hr2.add_child(b2)
			store_box.add_child(hr2)
	elif store_tab == 1:
		var t1 := Label.new()
		t1.text = "DIAMOND PACKS (free while Season 1 is running)"
		t1.add_theme_font_size_override("font_size", 18)
		t1.add_theme_color_override("font_color", UK_MUTED)
		store_box.add_child(t1)
		for pk in PACKS:
			var hr3 := HBoxContainer.new()
			hr3.add_theme_constant_override("separation", 8)
			hr3.add_child(badge_icon(Color(0.4, 0.8, 1.0), "diamond", Color(1, 1, 1), 52.0))
			var pb2 := store_btn("%s: %d diamonds" % [pk[1], pk[0]], buy_pack.bind(int(pk[0])))
			pb2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hr3.add_child(pb2)
			store_box.add_child(hr3)
	elif store_tab == 2:
		var t2 := Label.new()
		t2.text = "WEEKLY PASS"
		t2.add_theme_font_size_override("font_size", 18)
		t2.add_theme_color_override("font_color", UK_MUTED)
		store_box.add_child(t2)
		var today := int(Time.get_unix_time_from_system() / 86400.0)
		if weekly_till >= today:
			var lb := Label.new()
			lb.text = "Active for %d more day(s). Daily claim: +40 diamonds." % (weekly_till - today + 1)
			lb.add_theme_font_size_override("font_size", 15)
			lb.add_theme_color_override("font_color", UK_MUTED)
			store_box.add_child(lb)
			var cl := store_btn("Claim daily +40 diamonds", func() -> void:
				if weekly_day != today:
					weekly_day = today
					dia += 40
					store_msg = "+40 diamonds claimed!"
					play_sfx("coin")
					save_settings()
					refresh_store())
			cl.disabled = weekly_day == today
			if weekly_day == today:
				cl.text = "Claimed today - come back tomorrow"
			store_box.add_child(cl)
		else:
			store_box.add_child(store_btn("Buy Weekly Pass: 200 diamonds - instant 120 + 40 daily x7", func() -> void:
				if dia >= 200:
					dia -= 200
					dia += 120
					weekly_till = today + 6
					weekly_day = 0
					store_msg = "Weekly Pass active! Claim 40 diamonds daily."
					play_sfx("coin")
					save_settings()
					refresh_store()
				else:
					store_msg = "Not enough diamonds."
					refresh_store()))
	else:
		var t3 := Label.new()
		t3.text = "GOLD COINS"
		t3.add_theme_font_size_override("font_size", 15)
		t3.add_theme_color_override("font_color", UK_MUTED)
		store_box.add_child(t3)
		store_box.add_child(store_btn("Watch rewarded ad (mock): +60 coins", watch_ad))
		var ex := store_btn("Exchange 10 diamonds for 100 coins", exchange_dia)
		ex.disabled = dia < 10
		store_box.add_child(ex)

func store_btn(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 24)
	b.custom_minimum_size = Vector2(0, 68)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var sbn := StyleBoxFlat.new()
	sbn.bg_color = Color(1, 1, 1, 0.05)
	sbn.border_color = Color(UK_GOLD.r, UK_GOLD.g, UK_GOLD.b, 0.30)
	sbn.set_border_width_all(1)
	sbn.set_corner_radius_all(18)
	b.add_theme_stylebox_override("normal", sbn)
	var sbh := sbn.duplicate() as StyleBoxFlat
	sbh.bg_color = Color(1, 1, 1, 0.09)
	b.add_theme_stylebox_override("hover", sbh)
	var sbd := sbn.duplicate() as StyleBoxFlat
	sbd.bg_color = Color(0.1, 0.12, 0.18, 0.8)
	sbd.border_color = Color(1, 1, 1, 0.08)
	b.add_theme_stylebox_override("disabled", sbd)
	b.add_theme_color_override("font_color", UK_TEXT)
	b.add_theme_color_override("font_disabled_color", UK_MUTED)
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
	else:
		play_sfx("denied", -4.0)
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
				play_sfx("reward")
				reward_pop("+%d coins" % int(m[3]), UK_GOLD)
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


func make_modal(layer: Node, title: String, w: float, h: float, tall := false) -> Array:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(w, h)
	p.visible = false
	layer.add_child(p)
	p.anchor_left = 0.5
	p.anchor_right = 0.5
	p.anchor_top = 0.5
	p.anchor_bottom = 0.5
	if tall:
		# list-heavy panels take the height the screen gives them (portrait phones)
		var fw: float = minf(w / 1280.0, 0.94)
		var fh: float = minf(h / 720.0, 0.88)
		p.anchor_left = 0.5 - fw * 0.5
		p.anchor_right = 0.5 + fw * 0.5
		p.anchor_top = 0.5 - fh * 0.5
		p.anchor_bottom = 0.5 + fh * 0.5
	else:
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
	cl.add_theme_stylebox_override("normal", glass_style(Color(0.4, 0.7, 1.0), Color(0.10, 0.16, 0.30, 0.95)))
	cl.add_theme_stylebox_override("hover", glass_style(Color(1.0, 0.8, 0.2), Color(0.16, 0.22, 0.36, 1.0)))
	cl.add_theme_stylebox_override("pressed", glass_style(Color(1.0, 0.8, 0.2), Color(0.20, 0.26, 0.40, 1.0)))
	cl.pressed.connect(close_modal)
	vb.add_child(cl)
	modals.append(p)
	return [p, content]


func fit_modal(p: Panel, content: VBoxContainer, max_frac := 0.86) -> void:
	# Tall modals take 88% of the screen whatever is inside, so a short list leaves a dead
	# band under the content. Measure what the list really needs and centre that instead.
	# The content height is only true after a layout pass, so re-fit whenever it changes.
	if not p.has_meta("fit_hooked"):
		p.set_meta("fit_hooked", true)
		content.resized.connect(func() -> void: fit_apply(p, content, max_frac))
	fit_apply(p, content, max_frac)


func fit_apply(p: Panel, content: VBoxContainer, max_frac: float) -> void:
	# The modals hang off a CanvasLayer, so there is no parent Control to ask for the screen
	# height. Derive it from the panel's own anchored span instead (it starts at 0.88 of it).
	var screen_h := 0.0
	var par: Node = p.get_parent()
	if par is Control:
		screen_h = (par as Control).size.y
	if screen_h < 1.0:
		var span: float = p.anchor_bottom - p.anchor_top
		if span > 0.05:
			screen_h = p.size.y / span
	if screen_h < 1.0:
		return
	var body: float = content.size.y
	if body < 1.0:
		body = content.get_combined_minimum_size().y
	var hh: float = clampf(body + 176.0, 260.0, screen_h * max_frac)
	if absf(p.size.y - hh) < 4.0:
		return
	var fh: float = hh / screen_h
	p.anchor_top = 0.5 - fh * 0.5
	p.anchor_bottom = 0.5 + fh * 0.5
	p.offset_top = 0.0
	p.offset_bottom = 0.0


func open_modal(p: Control) -> void:
	for m in modals:
		m.visible = false
	p.visible = true
	toast_t = 0.0
	if is_instance_valid(toast_lbl):
		toast_lbl.modulate.a = 0.0
	cur_modal = p
	p.pivot_offset = p.custom_minimum_size / 2.0
	p.scale = Vector2(0.88, 0.88)
	p.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(p, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(p, "modulate:a", 1.0, 0.14)
	play_sfx("whoosh", -6.0)
	refresh_hud()


func close_modal() -> void:
	play_sfx("ui")
	if view_pre >= 0 and view_pre != equipped:
		view_pre = -1
		apply_skin()
		lobby_recolor()
	view_pre = -1
	if cur_modal:
		cur_modal.visible = false
	cur_modal = null
	if cine_map >= 0 or cine_mode >= 0:
		cine_map = -1
		cine_mode = -1
		set_zone_look(cur_map, 1.0)
		lobby_recolor()
	refresh_hud()


func refresh_hud() -> void:
	var play := state == 1
	var free_ui := cur_modal == null
	for c in [pause_btn, restart_btn, boost_btn, speed_bar, energy_bar, hud_combo, hud_banner, hud_mode]:
		c.visible = play and free_ui
	pad_l.visible = play and pads_on and free_ui
	pad_r.visible = play and pads_on and free_ui
	hud_dist.visible = (play or state == 2) and free_ui
	hud_coin.visible = free_ui and state != 0
	hud_speed.visible = play and free_ui
	menu_box.visible = (state != 1) and free_ui and not paused
	pause_row.visible = paused and free_ui
	pu_box.visible = play and free_ui
	if ow_ui:
		ow_ui.visible = play and free_ui and mode_run == 5
	hud_msg.visible = free_ui
	nav_col.visible = state == 0
	lobby_btn.visible = state == 2
	lobby_title.visible = false
	if state == 0:
		update_lobby_ui()
	var sm := ""
	if streak_msg != "":
		sm = "\n" + streak_msg
	lobby_title.text = "%s  |  %s\nBest here %d m   Streak %d%s" % [MODES[cur_mode][0], NAMES[cur_map], int(best_map[cur_map]), streak, sm]
	if state == 0:
		hud_coin.text = "Coins %d   Gems %d" % [wallet, dia]
	if play_btn:
		play_btn.text = "RETRY" if state == 2 else "PLAY"
		if revive_btn:
			revive_btn.visible = (state == 2 and not revive_used and admob_on and admob_rw != null)


func clear_box(box: Control) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()


func uk_pill_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(999)
	return sb


func settings_head(parent: Node, text: String) -> void:
	var h := Label.new()
	h.text = text
	h.add_theme_font_size_override("font_size", 17)
	h.add_theme_color_override("font_color", UK_MUTED)
	h.custom_minimum_size = Vector2(0, 34)
	h.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	parent.add_child(h)


func make_toggle_row(parent: Node, text: String, on: bool, cb: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.custom_minimum_size = Vector2(0, 56)
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 26)
	l.add_theme_color_override("font_color", UK_TEXT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(l)
	var b := Button.new()
	b.toggle_mode = true
	b.button_pressed = on
	b.add_theme_font_size_override("font_size", 22)
	b.custom_minimum_size = Vector2(120, 52)
	b.add_theme_stylebox_override("normal", uk_pill_style(Color(1, 1, 1, 0.07), Color(1, 1, 1, 0.18)))
	b.add_theme_stylebox_override("hover", uk_pill_style(Color(1, 1, 1, 0.10), Color(1, 1, 1, 0.22)))
	b.add_theme_stylebox_override("pressed", uk_pill_style(UK_ORANGE, UK_ORANGE))
	b.add_theme_stylebox_override("hover_pressed", uk_pill_style(UK_ORANGE, UK_ORANGE))
	b.add_theme_color_override("font_color", UK_MUTED)
	b.add_theme_color_override("font_pressed_color", Color(0.08, 0.05, 0.0))
	b.add_theme_color_override("font_hover_pressed_color", Color(0.08, 0.05, 0.0))
	b.text = "ON" if on else "OFF"
	b.toggled.connect(func(v: bool) -> void:
		b.text = "ON" if v else "OFF"
		play_sfx("ui")
		cb.call(v))
	row.add_child(b)
	parent.add_child(row)


func make_slider_row(parent: Node, text: String, v: float, cb: Callable) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 26)
	l.add_theme_color_override("font_color", UK_TEXT)
	parent.add_child(l)
	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.05
	sl.value = v
	sl.custom_minimum_size = Vector2(0, 44)
	var track := StyleBoxFlat.new()
	track.bg_color = Color(1, 1, 1, 0.12)
	track.set_corner_radius_all(999)
	track.content_margin_top = 6
	track.content_margin_bottom = 6
	sl.add_theme_stylebox_override("slider", track)
	var fill := StyleBoxFlat.new()
	fill.bg_color = UK_CYAN
	fill.set_corner_radius_all(999)
	fill.content_margin_top = 6
	fill.content_margin_bottom = 6
	sl.add_theme_stylebox_override("grabber_area", fill)
	var fill_hi := StyleBoxFlat.new()
	fill_hi.bg_color = UK_CYAN.lightened(0.25)
	fill_hi.set_corner_radius_all(999)
	fill_hi.content_margin_top = 6
	fill_hi.content_margin_bottom = 6
	sl.add_theme_stylebox_override("grabber_area_highlight", fill_hi)
	sl.value_changed.connect(cb)
	parent.add_child(sl)


func build_settings(layer: Node) -> void:
	var r := make_modal(layer, "SETTINGS", 700, 660, true)
	settings_panel = r[0]
	var vb: VBoxContainer = r[1]
	settings_box = vb
	vb.add_theme_constant_override("separation", 10)
	settings_head(vb, "AUDIO")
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
	settings_head(vb, "SPEED & GRAPHICS")
	var sl_title := Label.new()
	sl_title.text = "Speed"
	sl_title.add_theme_font_size_override("font_size", 26)
	sl_title.add_theme_color_override("font_color", UK_TEXT)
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
		sb.add_theme_font_size_override("font_size", 24)
		sb.custom_minimum_size = Vector2(0, 58)
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.add_theme_stylebox_override("normal", uk_pill_style(Color(1, 1, 1, 0.07), Color(1, 1, 1, 0.18)))
		sb.add_theme_stylebox_override("hover", uk_pill_style(Color(1, 1, 1, 0.10), Color(1, 1, 1, 0.22)))
		sb.add_theme_stylebox_override("pressed", uk_pill_style(UK_ORANGE, UK_ORANGE))
		sb.add_theme_stylebox_override("hover_pressed", uk_pill_style(UK_ORANGE, UK_ORANGE))
		sb.add_theme_color_override("font_color", UK_MUTED)
		sb.add_theme_color_override("font_pressed_color", Color(0.08, 0.05, 0.0))
		sb.add_theme_color_override("font_hover_pressed_color", Color(0.08, 0.05, 0.0))
		sb.button_pressed = (i == preset)
		sb.pressed.connect(set_preset.bind(i))
		srow.add_child(sb)
		speed_group_btns.append(sb)
	gfx_btn = Button.new()
	gfx_btn.add_theme_font_size_override("font_size", 24)
	gfx_btn.custom_minimum_size = Vector2(0, 58)
	gfx_btn.add_theme_stylebox_override("normal", uk_pill_style(Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.14), Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.5)))
	gfx_btn.add_theme_stylebox_override("hover", uk_pill_style(Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.2), Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.6)))
	gfx_btn.add_theme_color_override("font_color", UK_TEXT)
	gfx_btn.text = "Graphics: " + GFX_NAMES[gfx]
	gfx_btn.pressed.connect(func() -> void:
		gfx = (gfx + 1) % GFX_NAMES.size()
		apply_settings()
		save_settings())
	vb.add_child(gfx_btn)
	settings_head(vb, "GAME")
	make_toggle_row(vb, "Rain mood (weather)", rain_force, func(v: bool) -> void:
		rain_force = v
		save_settings()
		gfx_zone(cur_map))
	make_toggle_row(vb, "Tilt steering (gyro)", tilt_on, func(v: bool) -> void:
		tilt_on = v
		save_settings())
	make_toggle_row(vb, "On-screen steer pads", pads_on, func(v: bool) -> void:
		pads_on = v
		save_settings()
		refresh_hud())
	make_slider_row(vb, "Steer sensitivity", (steer_sens - 0.4) / 1.6, func(v: float) -> void:
		steer_sens = 0.4 + v * 1.6
		save_settings())
	settings_head(vb, "CONTROLS")
	var cfl := Label.new()
	cfl.text = "Control feel"
	cfl.add_theme_font_size_override("font_size", 24)
	cfl.add_theme_color_override("font_color", UK_TEXT)
	vb.add_child(cfl)
	var cfrow := HBoxContainer.new()
	cfrow.add_theme_constant_override("separation", 8)
	for cpair in [["CHILL", 0.75], ["NORMAL", 1.0], ["PRO", 1.4]]:
		var cb2 := Button.new()
		cb2.text = String(cpair[0])
		cb2.add_theme_font_size_override("font_size", 22)
		cb2.custom_minimum_size = Vector2(0, 54)
		cb2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cb2.add_theme_stylebox_override("normal", uk_pill_style(Color(1, 1, 1, 0.07), Color(1, 1, 1, 0.18)))
		cb2.add_theme_stylebox_override("hover", uk_pill_style(Color(1, 1, 1, 0.10), Color(1, 1, 1, 0.22)))
		cb2.add_theme_color_override("font_color", UK_TEXT)
		cb2.pressed.connect(set_control_feel.bind(float(cpair[1]), String(cpair[0])))
		cfrow.add_child(cb2)
	vb.add_child(cfrow)
	settings_head(vb, "FEEDBACK")
	make_toggle_row(vb, "Vibration (haptics)", haptics_on, func(v: bool) -> void:
		haptics_on = v
		save_settings())
	make_toggle_row(vb, "Ads (support the dev)", ads_mock, func(v: bool) -> void:
		ads_mock = v
		save_settings()
		toast("Ads " + ("ON" if v else "OFF")))


func set_control_feel(sv: float, nm: String) -> void:
	steer_sens = sv
	save_settings()
	play_sfx("ui")
	toast("Control feel: " + nm)


func set_preset(i: int) -> void:
	preset = i
	for k in range(speed_group_btns.size()):
		speed_group_btns[k].set_pressed_no_signal(k == preset)
	apply_settings()
	save_settings()


func open_settings() -> void:
	fit_modal(settings_panel, settings_box)
	open_modal(settings_panel)


# ---- maps
func build_maps(layer: Node) -> void:
	var r := make_modal(layer, "SELECT MAP", 860, 1420, false)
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
	if i == 8:
		return [Color(0.03, 0.05, 0.20), Color(0.45, 0.98, 0.95), Color(0.06, 0.30, 0.42), Color(0.55, 0.85, 1.0)]
	if i == 9:
		return [Color(0.08, 0.18, 0.10), Color(0.42, 0.62, 0.34), Color(0.16, 0.34, 0.18), Color(0.55, 0.90, 0.45)]
	if i == 11:
		return [Color(0.03, 0.06, 0.10), Color(0.22, 0.34, 0.40), Color(0.05, 0.14, 0.18), Color(0.35, 0.80, 0.90)]
	return [Color(0.04, 0.08, 0.22), Color(0.3, 0.35, 0.65), Color(0.12, 0.3, 0.28), Color(0.3, 0.25, 0.85)]


func open_maps() -> void:
	refresh_maps()
	open_modal(maps_panel)
	cine_tint(cur_map)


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
	var descs := ["Pink sakura, sparkling canal, trains", "Wheat waves, barns, windmills", "Canyon walls, lagoon, waterfalls", "Temple gates, lanterns, night river", "Neon grid, laser gates, synth sky", "Ice slides, lava pools, geysers", "Floating bridges, cloud river", "EXTREME: falling meteors, narrow lanes", "Star pools, crystal shards, night river", "Canopy, vines, rain curtains, fireflies", "Crystal spires, arches, geodes, prism light", "Titan, wave walls, storm rain, foam rings"]
	for i in range(8):
		var cols: Array = map_colors(i)
		var card := VBoxContainer.new()
		card.custom_minimum_size = Vector2(360, 0)
		card.add_theme_constant_override("separation", 8)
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
		nm.text = MAP_SHORT[i]
		nm.add_theme_font_size_override("font_size", 26)
		nm.add_theme_color_override("font_color", UK_TEXT)
		nm.custom_minimum_size = Vector2(0, 36)
		card.add_child(nm)
		var ds := Label.new()
		ds.text = "%s" % descs[i]
		ds.add_theme_font_size_override("font_size", 18)
		ds.add_theme_color_override("font_color", UK_MUTED)
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ds.custom_minimum_size = Vector2(340, 48)
		var bs := Label.new()
		bs.text = "Best %d m" % int(best_map[i])
		bs.add_theme_font_size_override("font_size", 18)
		bs.add_theme_color_override("font_color", UK_GOLD)
		card.add_child(ds)
		card.add_child(bs)
		var hr2 := HBoxContainer.new()
		hr2.add_theme_constant_override("separation", 8)
		var pb := Button.new()
		pb.text = "Selected" if i == cur_map else "Select"
		pb.disabled = (i == cur_map)
		pb.add_theme_font_size_override("font_size", 24)
		pb.add_theme_stylebox_override("normal", hud_pill(UK_ORANGE, 0.30, true))
		pb.add_theme_stylebox_override("hover", hud_pill(UK_ORANGE, 0.42, true))
		pb.add_theme_stylebox_override("pressed", hud_pill(UK_ORANGE, 0.54, true))
		pb.add_theme_stylebox_override("disabled", hud_pill(UK_MUTED, 0.05))
		pb.add_theme_color_override("font_color", Color(1.0, 0.97, 0.90))
		pb.add_theme_color_override("font_disabled_color", UK_MUTED)
		pb.custom_minimum_size = Vector2(0, 56)
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.pressed.connect(select_map.bind(i))
		hr2.add_child(pb)
		var pv2 := Button.new()
		pv2.text = "Preview"
		pv2.add_theme_font_size_override("font_size", 22)
		pv2.custom_minimum_size = Vector2(130, 56)
		pv2.add_theme_stylebox_override("normal", hud_pill(UK_CYAN, 0.10))
		pv2.add_theme_stylebox_override("hover", hud_pill(UK_CYAN, 0.18))
		pv2.add_theme_stylebox_override("pressed", hud_pill(UK_CYAN, 0.26))
		pv2.add_theme_color_override("font_color", UK_TEXT)
		pv2.pressed.connect(preview_map.bind(i))
		hr2.add_child(pv2)
		card.add_child(hr2)
		var cardw := PanelContainer.new()
		var csb := StyleBoxFlat.new()
		csb.bg_color = Color(0.04, 0.06, 0.13, 0.55)
		csb.border_color = Color(cols[3].r, cols[3].g, cols[3].b, 0.40)
		csb.set_border_width_all(2)
		csb.set_corner_radius_all(18)
		csb.shadow_color = Color(cols[3].r, cols[3].g, cols[3].b, 0.18)
		csb.shadow_size = 8
		csb.content_margin_left = 10
		csb.content_margin_right = 10
		csb.content_margin_top = 10
		csb.content_margin_bottom = 10
		cardw.add_theme_stylebox_override("panel", csb)
		cardw.add_child(card)
		grid.add_child(cardw)


func select_map(i: int) -> void:
	if not online_mode and i != 0:
		toast("Ye map ONLINE mode me hai. Lobby me ONLINE dabao.")
		return
	cur_map = i
	save_settings()
	set_zone_look(cur_map, 1.0)
	reset_game()
	show_ready()
	close_modal()


# ---- skins
func build_skins_side(r: Array) -> void:
	var pn: Panel = r[0]
	pn.anchor_left = 1.0
	pn.anchor_right = 1.0
	pn.offset_right = -ins_r
	pn.offset_left = -ins_r - 520.0
	var psb := glass_style(Color(0.4, 0.8, 1.0), Color(0.04, 0.06, 0.13, 0.62))
	pn.add_theme_stylebox_override("panel", psb)
	pn.custom_minimum_size = Vector2(520, 640)
	pn.pivot_offset = Vector2(260, 320)


func build_skins(layer: Node) -> void:
	var r := make_modal(layer, "SKINS & BUNDLES", 860, 640, true)
	skins_panel = r[0]
	build_skins_side(r)
	skins_box = r[1]


func fit_skins_drawer() -> void:
	# the skins screen is a side drawer on a wide screen; on a portrait phone it takes the full width
	var vs := get_viewport().get_visible_rect().size
	if vs.y > vs.x:
		skins_panel.anchor_left = 0.0
		skins_panel.anchor_right = 1.0
		skins_panel.offset_left = 0.0
		skins_panel.offset_right = 0.0
	else:
		skins_panel.anchor_left = 1.0
		skins_panel.anchor_right = 1.0
		skins_panel.offset_right = -ins_r
		skins_panel.offset_left = -ins_r - 520.0


func open_skins() -> void:
	refresh_skins()
	fit_skins_drawer()
	fit_modal(skins_panel, skins_box)
	open_modal(skins_panel)


func swatch(c: Color) -> ColorRect:
	var cr := ColorRect.new()
	cr.color = c
	cr.custom_minimum_size = Vector2(36, 36)
	return cr

func badge(col: Color, glyph: String) -> Panel:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(56, 56)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.15, 0.95)
	sb.border_color = col
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(14)
	p.add_theme_stylebox_override("panel", sb)
	var l := Label.new()
	l.text = glyph
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	p.add_child(l)
	return p


class IconArt:
	extends Control
	var kind := "star"
	var col := Color(1.0, 0.85, 0.3)
	var col2 := Color(1.0, 1.0, 1.0)
	func _init(k: String = "star", c: Color = Color(1.0, 0.85, 0.3), c2: Color = Color(1.0, 1.0, 1.0)) -> void:
		kind = k
		col = c
		col2 = c2
		custom_minimum_size = Vector2(56, 56)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var s: float = minf(size.x, size.y)
		var c: Vector2 = size * 0.5
		var r: float = s * 0.5
		match kind:
			"star", "estar":
				_star(c, r * 0.9, col)
				if kind == "estar":
					draw_line(c + Vector2(-r * 0.75, r * 0.55), c + Vector2(-r * 0.2, r * 0.1), col2, r * 0.12)
					draw_line(c + Vector2(r * 0.75, r * 0.55), c + Vector2(r * 0.2, r * 0.1), col2, r * 0.12)
			"note":
				draw_circle(c + Vector2(-r * 0.28, r * 0.5), r * 0.26, col)
				draw_circle(c + Vector2(r * 0.42, r * 0.34), r * 0.26, col)
				draw_line(c + Vector2(-r * 0.05, r * 0.48), c + Vector2(-r * 0.05, -r * 0.6), col, r * 0.12)
				draw_line(c + Vector2(r * 0.65, r * 0.32), c + Vector2(r * 0.65, -r * 0.72), col, r * 0.12)
				draw_line(c + Vector2(-r * 0.05, -r * 0.6), c + Vector2(r * 0.65, -r * 0.72), col, r * 0.12)
			"wave":
				draw_arc(c, r * 0.42, 0.0, TAU, 24, col, r * 0.16)
				draw_arc(c, r * 0.72, -0.6, 0.6, 12, col2, r * 0.1)
				draw_arc(c, r * 0.72, PI - 0.6, PI + 0.6, 12, col2, r * 0.1)
				draw_circle(c + Vector2(r * 0.12, -r * 0.1), r * 0.18, col2)
			"flip":
				draw_arc(c, r * 0.62, -PI * 0.35, PI * 1.15, 28, col, r * 0.14)
				var tip := c + Vector2(cos(-PI * 0.35), sin(-PI * 0.35)) * r * 0.62
				draw_colored_polygon(PackedVector2Array([tip + Vector2(-r * 0.28, -r * 0.05), tip + Vector2(r * 0.1, -r * 0.3), tip + Vector2(r * 0.16, r * 0.16)]), col)
			"confetti":
				for i in range(8):
					var a := i * TAU / 8.0
					var d := Vector2(cos(a), sin(a))
					draw_line(c + d * r * 0.28, c + d * r * 0.62, col, r * 0.09)
					var p := c + d * r * 0.8
					draw_colored_polygon(PackedVector2Array([p + Vector2(-r * 0.1, -r * 0.1), p + Vector2(r * 0.1, -r * 0.1), p + Vector2(r * 0.1, r * 0.1), p + Vector2(-r * 0.1, r * 0.1)]), col2)
			"pvictory", "pdance", "pwave", "pflip", "pcele", "pflex":
				_pose_icon(c, r, kind)
			"flex":
				draw_circle(c + Vector2(-r * 0.1, r * 0.05), r * 0.42, col)
				draw_circle(c + Vector2(r * 0.34, -r * 0.34), r * 0.26, col)
				draw_line(c + Vector2(r * 0.28, -r * 0.14), c + Vector2(-r * 0.02, r * 0.1), col2, r * 0.1)
			"rocket":
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r * 0.85), c + Vector2(r * 0.32, -r * 0.1), c + Vector2(r * 0.32, r * 0.3), c + Vector2(-r * 0.32, r * 0.3), c + Vector2(-r * 0.32, -r * 0.1)]), col)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.32, r * 0.05), c + Vector2(-r * 0.6, r * 0.55), c + Vector2(-r * 0.32, r * 0.45)]), col2)
				draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.32, r * 0.05), c + Vector2(r * 0.6, r * 0.55), c + Vector2(r * 0.32, r * 0.45)]), col2)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.16, r * 0.4), c + Vector2(r * 0.16, r * 0.4), c + Vector2(0, r * 0.9)]), Color(1.0, 0.6, 0.1))
				draw_circle(c + Vector2(0, -r * 0.15), r * 0.14, col2)
			"magnet":
				draw_arc(c + Vector2(0, -r * 0.1), r * 0.5, 0.0, PI, 20, Color(0.9, 0.2, 0.2), r * 0.24)
				draw_line(c + Vector2(-r * 0.5, -r * 0.1), c + Vector2(-r * 0.5, r * 0.4), Color(0.9, 0.2, 0.2), r * 0.24)
				draw_line(c + Vector2(r * 0.5, -r * 0.1), c + Vector2(r * 0.5, r * 0.4), Color(0.9, 0.2, 0.2), r * 0.24)
				draw_line(c + Vector2(-r * 0.5, r * 0.4), c + Vector2(-r * 0.5, r * 0.62), Color(0.85, 0.85, 0.9), r * 0.24)
				draw_line(c + Vector2(r * 0.5, r * 0.4), c + Vector2(r * 0.5, r * 0.62), Color(0.85, 0.85, 0.9), r * 0.24)
				draw_circle(c + Vector2(-r * 0.15, r * 0.78), r * 0.1, Color(1.0, 0.85, 0.2))
				draw_circle(c + Vector2(r * 0.18, r * 0.76), r * 0.08, Color(1.0, 0.85, 0.2))
			"boot":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.25, -r * 0.7), c + Vector2(r * 0.1, -r * 0.7), c + Vector2(r * 0.1, r * 0.15), c + Vector2(r * 0.55, r * 0.15), c + Vector2(r * 0.55, r * 0.45), c + Vector2(-r * 0.25, r * 0.45)]), col)
				_chev(c + Vector2(r * 0.45, -r * 0.35), r * 0.26, col2)
				_chev(c + Vector2(r * 0.45, -r * 0.6), r * 0.26, col2)
			"glider":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.85, -r * 0.15), c + Vector2(0, -r * 0.55), c + Vector2(r * 0.85, -r * 0.15), c + Vector2(r * 0.4, r * 0.1), c + Vector2(0, -r * 0.1), c + Vector2(-r * 0.4, r * 0.1)]), col)
				draw_circle(c + Vector2(0, r * 0.25), r * 0.16, col2)
				draw_line(c + Vector2(-r * 0.4, r * 0.1), c + Vector2(0, r * 0.2), col2, r * 0.08)
				draw_line(c + Vector2(r * 0.4, r * 0.1), c + Vector2(0, r * 0.2), col2, r * 0.08)
			"shield":
				_hex(c, r * 0.85, col)
				_hex(c, r * 0.55, Color(col2, 0.85))
			"hammer":
				draw_line(c + Vector2(-r * 0.1, -r * 0.05), c + Vector2(-r * 0.45, r * 0.7), Color(0.6, 0.45, 0.3), r * 0.16)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.3, -r * 0.45), c + Vector2(r * 0.55, -r * 0.45), c + Vector2(r * 0.55, r * 0.05), c + Vector2(-r * 0.3, r * 0.05)]), col)
				draw_line(c + Vector2(r * 0.05, -r * 0.4), c + Vector2(r * 0.25, -r * 0.1), col2, r * 0.06)
				draw_line(c + Vector2(r * 0.25, -r * 0.4), c + Vector2(r * 0.4, -r * 0.12), col2, r * 0.06)
			"diamond":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.6, -r * 0.25), c + Vector2(-r * 0.3, -r * 0.65), c + Vector2(r * 0.3, -r * 0.65), c + Vector2(r * 0.6, -r * 0.25), c + Vector2(0, r * 0.7)]), col)
				draw_line(c + Vector2(-r * 0.6, -r * 0.25), c + Vector2(r * 0.6, -r * 0.25), col2, r * 0.06)
				draw_line(c + Vector2(-r * 0.3, -r * 0.65), c + Vector2(-r * 0.1, r * 0.35), col2, r * 0.05)
				draw_line(c + Vector2(r * 0.3, -r * 0.65), c + Vector2(r * 0.1, r * 0.35), col2, r * 0.05)
			"coins":
				draw_circle(c + Vector2(-r * 0.28, r * 0.3), r * 0.3, col)
				draw_circle(c + Vector2(r * 0.28, r * 0.34), r * 0.3, col)
				draw_circle(c + Vector2(0, -r * 0.15), r * 0.34, col)
				draw_circle(c + Vector2(0, -r * 0.15), r * 0.2, col2)
			"portal":
				draw_arc(c, r * 0.7, 0.0, TAU, 28, col, r * 0.1)
				draw_arc(c, r * 0.45, PI * 0.3, PI * 1.6, 20, col2, r * 0.09)
				draw_arc(c, r * 0.2, PI * 1.1, PI * 2.6, 16, col, r * 0.09)
			"trophy":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.4, -r * 0.6), c + Vector2(r * 0.4, -r * 0.6), c + Vector2(r * 0.28, r * 0.0), c + Vector2(-r * 0.28, r * 0.0)]), col)
				draw_arc(c + Vector2(-r * 0.42, -r * 0.42), r * 0.2, PI * 0.5, PI * 1.5, 12, col, r * 0.08)
				draw_arc(c + Vector2(r * 0.42, -r * 0.42), r * 0.2, -PI * 0.5, PI * 0.5, 12, col, r * 0.08)
				draw_line(c + Vector2(0, r * 0.0), c + Vector2(0, r * 0.35), col, r * 0.14)
				draw_line(c + Vector2(-r * 0.28, r * 0.5), c + Vector2(r * 0.28, r * 0.5), col, r * 0.14)
			"medal":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.25, -r * 0.85), c + Vector2(0, -r * 0.35), c + Vector2(r * 0.25, -r * 0.85), c + Vector2(r * 0.12, -r * 0.85), c + Vector2(0, -r * 0.5), c + Vector2(-r * 0.12, -r * 0.85)]), Color(0.85, 0.3, 0.35))
				draw_circle(c + Vector2(0, r * 0.2), r * 0.42, col)
				_star(c + Vector2(0, r * 0.2), r * 0.22, col2)
			"crown":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.6, r * 0.4), c + Vector2(-r * 0.6, -r * 0.25), c + Vector2(-r * 0.3, r * 0.05), c + Vector2(0, -r * 0.5), c + Vector2(r * 0.3, r * 0.05), c + Vector2(r * 0.6, -r * 0.25), c + Vector2(r * 0.6, r * 0.4)]), col)
				draw_circle(c + Vector2(0, -r * 0.55), r * 0.08, col2)
			"voucher":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.7, -r * 0.4), c + Vector2(r * 0.7, -r * 0.4), c + Vector2(r * 0.7, r * 0.4), c + Vector2(-r * 0.7, r * 0.4)]), col)
				draw_circle(c + Vector2(-r * 0.7, 0), r * 0.14, Color(0.06, 0.08, 0.15))
				draw_circle(c + Vector2(r * 0.7, 0), r * 0.14, Color(0.06, 0.08, 0.15))
				_star(c, r * 0.22, col2)
			"xpstar":
				_star(c, r * 0.85, col)
				draw_circle(c, r * 0.3, col2)
			"flame":
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r * 0.8), c + Vector2(r * 0.35, -r * 0.2), c + Vector2(r * 0.28, r * 0.3), c + Vector2(0, r * 0.7), c + Vector2(-r * 0.28, r * 0.3), c + Vector2(-r * 0.35, -r * 0.2)]), col)
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r * 0.2), c + Vector2(r * 0.16, r * 0.2), c + Vector2(0, r * 0.45), c + Vector2(-r * 0.16, r * 0.2)]), col2)
			"ptr":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.5, -r * 0.5), c + Vector2(r * 0.5, -r * 0.5), c + Vector2(0, r * 0.6)]), col)
			"check":
				draw_line(c + Vector2(-r * 0.5, r * 0.05), c + Vector2(-r * 0.1, r * 0.45), col, r * 0.16)
				draw_line(c + Vector2(-r * 0.1, r * 0.45), c + Vector2(r * 0.55, -r * 0.45), col, r * 0.16)
			"lock":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.4, -r * 0.05), c + Vector2(r * 0.4, -r * 0.05), c + Vector2(r * 0.4, r * 0.6), c + Vector2(-r * 0.4, r * 0.6)]), col)
				draw_arc(c + Vector2(0, -r * 0.1), r * 0.28, PI, TAU, 14, col, r * 0.14)
				draw_circle(c + Vector2(0, r * 0.25), r * 0.09, col2)
			"skin":
				draw_circle(c + Vector2(-r * 0.3, -r * 0.62), r * 0.2, col)
				draw_circle(c + Vector2(r * 0.3, -r * 0.62), r * 0.2, col)
				draw_circle(c + Vector2(0, -r * 0.1), r * 0.52, col)
				draw_circle(c + Vector2(0, r * 0.12), r * 0.28, col2)
				draw_arc(c, r * 0.82, 0.0, TAU, 26, Color(col.r, col.g, col.b, 0.6), r * 0.08)
	func _star(c: Vector2, r: float, cc: Color) -> void:
		var pts := PackedVector2Array()
		for i in range(10):
			var rr := r if i % 2 == 0 else r * 0.45
			var a := -PI / 2.0 + i * PI / 5.0
			pts.append(c + Vector2(cos(a), sin(a)) * rr)
		draw_colored_polygon(pts, cc)
	func _hex(c: Vector2, r: float, cc: Color) -> void:
		var pts := PackedVector2Array()
		for i in range(6):
			var a := -PI / 2.0 + i * TAU / 6.0
			pts.append(c + Vector2(cos(a), sin(a)) * r)
		draw_colored_polygon(pts, cc)
	func _chev(c: Vector2, r: float, cc: Color) -> void:
		draw_colored_polygon(PackedVector2Array([c + Vector2(-r, r * 0.4), c + Vector2(0, -r * 0.4), c + Vector2(r, r * 0.4), c + Vector2(r, r * 0.9), c + Vector2(0, r * 0.1), c + Vector2(-r, r * 0.9)]), cc)


	func _pose_icon(c: Vector2, r: float, k: String) -> void:
		var head_c := c + Vector2(0, -r * 0.34)
		var neck := c + Vector2(0, -r * 0.12)
		var hip := c + Vector2(0, r * 0.42)
		draw_circle(head_c, r * 0.22, col)
		draw_line(neck, hip, col, r * 0.16)
		match k:
			"pvictory":
				draw_line(neck, neck + Vector2(-r * 0.5, -r * 0.55), col2, r * 0.14)
				draw_line(neck, neck + Vector2(r * 0.5, -r * 0.55), col2, r * 0.14)
				draw_line(hip, hip + Vector2(-r * 0.35, r * 0.45), col2, r * 0.14)
				draw_line(hip, hip + Vector2(r * 0.35, r * 0.45), col2, r * 0.14)
			"pdance":
				draw_line(neck, neck + Vector2(-r * 0.55, -r * 0.15), col2, r * 0.14)
				draw_line(neck, neck + Vector2(r * 0.5, -r * 0.5), col2, r * 0.14)
				draw_line(hip, hip + Vector2(-r * 0.2, r * 0.5), col2, r * 0.14)
				draw_line(hip, hip + Vector2(r * 0.5, r * 0.3), col2, r * 0.14)
			"pwave":
				draw_line(neck, neck + Vector2(-r * 0.4, r * 0.2), col2, r * 0.14)
				draw_line(neck, neck + Vector2(r * 0.45, -r * 0.5), col2, r * 0.14)
				draw_arc(neck + Vector2(r * 0.62, -r * 0.62), r * 0.22, -1.2, 0.5, 8, col2, r * 0.08)
				draw_line(hip, hip + Vector2(-r * 0.3, r * 0.5), col2, r * 0.14)
				draw_line(hip, hip + Vector2(r * 0.3, r * 0.5), col2, r * 0.14)
			"pflip":
				draw_arc(c, r * 0.6, -PI * 0.4, PI * 1.1, 24, col, r * 0.12)
				draw_circle(c + Vector2(r * 0.15, -r * 0.1), r * 0.28, col2)
			"pcele":
				draw_line(neck, neck + Vector2(-r * 0.55, -r * 0.3), col2, r * 0.14)
				draw_line(neck, neck + Vector2(r * 0.55, -r * 0.3), col2, r * 0.14)
				draw_line(hip, hip + Vector2(-r * 0.3, r * 0.5), col2, r * 0.14)
				draw_line(hip, hip + Vector2(r * 0.3, r * 0.5), col2, r * 0.14)
				for j in range(6):
					var a := TAU * float(j) / 6.0
					draw_circle(c + Vector2(cos(a), sin(a)) * r * 0.78, r * 0.06, col)
			"pflex":
				draw_line(neck, neck + Vector2(-r * 0.45, r * 0.05), col2, r * 0.14)
				draw_line(neck + Vector2(-r * 0.45, r * 0.05), neck + Vector2(-r * 0.5, -r * 0.38), col2, r * 0.14)
				draw_line(neck, neck + Vector2(r * 0.45, r * 0.05), col2, r * 0.14)
				draw_line(neck + Vector2(r * 0.45, r * 0.05), neck + Vector2(r * 0.5, -r * 0.38), col2, r * 0.14)
				draw_line(hip, hip + Vector2(-r * 0.3, r * 0.5), col2, r * 0.14)
				draw_line(hip, hip + Vector2(r * 0.3, r * 0.5), col2, r * 0.14)


class IconWheel:
	extends Control
	var items: Array = []
	var cols: Array = []
	func _init(it: Array = [], cl: Array = []) -> void:
		items = it
		cols = cl
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _ready() -> void:
		var n := items.size()
		for i in range(n):
			var ic := IconArt.new(items[i], Color(1, 1, 1), Color(1, 1, 1))
			ic.custom_minimum_size = Vector2(40, 40)
			var am := (i + 0.5) * TAU / n - PI / 2.0
			ic.anchor_left = 0.5
			ic.anchor_right = 0.5
			ic.anchor_top = 0.5
			ic.anchor_bottom = 0.5
			var rr := 130.0 * 0.62
			ic.offset_left = cos(am) * rr - 20
			ic.offset_right = cos(am) * rr + 20
			ic.offset_top = sin(am) * rr - 20
			ic.offset_bottom = sin(am) * rr + 20
			add_child(ic)
	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var r: float = minf(size.x, size.y) * 0.5
		var n := items.size()
		if n == 0:
			return
		for i in range(n):
			var a0 := i * TAU / n - PI / 2.0
			var pts := PackedVector2Array([c])
			for k in range(9):
				var a := a0 + TAU / n * k / 8.0
				pts.append(c + Vector2(cos(a), sin(a)) * r)
			var cc: Color = cols[i % cols.size()] if cols.size() > 0 else Color(0.3, 0.3, 0.4)
			cc.a = 0.35
			draw_colored_polygon(pts, cc)
		draw_arc(c, r - 2, 0.0, TAU, 40, Color(1, 1, 1, 0.6), 3.0)
		draw_circle(c, r * 0.12, Color(1.0, 0.9, 0.3))


func make_wheel(items: Array, cols: Array) -> Control:
	var wrap := Control.new()
	wrap.custom_minimum_size = Vector2(0, 280)
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var w := IconWheel.new(items, cols)
	w.anchor_left = 0.5
	w.anchor_right = 0.5
	w.anchor_top = 0.5
	w.anchor_bottom = 0.5
	w.offset_left = -130
	w.offset_right = 130
	w.offset_top = -130
	w.offset_bottom = 130
	w.pivot_offset = Vector2(130, 130)
	wrap.add_child(w)
	var ptr := IconArt.new("ptr", Color(1.0, 0.9, 0.3), Color(1, 1, 1))
	ptr.custom_minimum_size = Vector2(40, 40)
	ptr.anchor_left = 0.5
	ptr.anchor_right = 0.5
	ptr.offset_left = -20
	ptr.offset_right = 20
	ptr.offset_top = 0
	ptr.offset_bottom = 40
	wrap.add_child(ptr)
	return wrap


func badge_icon(col: Color, kind: String, c2: Color = Color(1, 1, 1), sz: float = 56.0) -> Panel:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(sz, sz)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.15, 0.95)
	sb.border_color = col
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(14)
	p.add_theme_stylebox_override("panel", sb)
	var ic := IconArt.new(kind, col, c2)
	ic.custom_minimum_size = Vector2.ZERO
	ic.set_anchors_preset(Control.PRESET_FULL_RECT)
	p.add_child(ic)
	return p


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
	w.text = "Coins %d   Diamonds %d" % [wallet, dia]
	w.add_theme_font_size_override("font_size", 24)
	w.add_theme_color_override("font_color", UK_TEXT)
	skins_box.add_child(w)
	var em := Button.new()
	em.text = "Preview / Emote"
	em.add_theme_font_size_override("font_size", 24)
	em.custom_minimum_size = Vector2(0, 58)
	em.add_theme_stylebox_override("normal", uk_pill_style(Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.14), Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.5)))
	em.add_theme_stylebox_override("hover", uk_pill_style(Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.2), Color(UK_CYAN.r, UK_CYAN.g, UK_CYAN.b, 0.6)))
	em.add_theme_color_override("font_color", UK_TEXT)
	em.pressed.connect(emote_pressed)
	skins_box.add_child(em)
	for i in range(SKINS.size()):
		var sk: Dictionary = skin_at(i)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var rc := Color(0.9, 0.75, 0.2) if int(sk["cost"]) >= 600 or int(sk.get("dia", 0)) > 0 else (Color(0.3, 0.85, 1.0) if int(sk["cost"]) > 0 else Color(0.6, 0.65, 0.75))
		row.add_child(badge_icon(sk["body"], "skin", sk["belly"]))
		row.add_child(badge_icon(rc, "check" if unlocked.has(i) else "lock", Color(1, 1, 1), 40.0))
		var nl := Label.new()
		var is_prev := view_skin() == i and i != equipped
		nl.text = "%s%s\n%s" % ["PREVIEW  " if is_prev else ("> " if view_skin() == i else ""), sk["n"], sk["how"]]
		if is_prev:
			nl.add_theme_color_override("font_color", UK_GOLD)
		nl.add_theme_font_size_override("font_size", 24)
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(nl)
		var tb := Button.new()
		tb.text = "Previewing" if is_prev else "Try"
		if is_prev:
			tb.add_theme_color_override("font_color", UK_GOLD)
		tb.add_theme_font_size_override("font_size", 22)
		tb.custom_minimum_size = Vector2(66, 64)
		tb.pressed.connect(try_skin.bind(i))
		row.add_child(tb)
		if unlocked.has(i):
			var cvb := Button.new()
			cvb.text = ("Colour %d/3" % (int(skin_var[i]) % 3 + 1)) if i < skin_var.size() else "Colour 1/3"
			cvb.add_theme_font_size_override("font_size", 18)
			cvb.custom_minimum_size = Vector2(108, 64)
			cvb.tooltip_text = "Tap to cycle the colour variant"
			cvb.pressed.connect(cycle_skin_variant.bind(i))
			row.add_child(cvb)
		var b := Button.new()
		b.add_theme_font_size_override("font_size", 23)
		b.custom_minimum_size = Vector2(126, 64)
		if unlocked.has(i):
			b.text = "Equipped" if i == equipped else "Equip"
			b.disabled = (i == equipped)
			b.pressed.connect(equip_skin.bind(i))
		elif int(sk["cost"]) < 0 and int(sk.get("dia", 0)) == 0:
			b.text = "Pass tier"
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
		var rsb := glass_style(Color(0.35, 0.6, 0.95), Color(0.05, 0.07, 0.13, 0.78))
		rsb.set_corner_radius_all(12)
		rsb.content_margin_left = 12.0
		rsb.content_margin_right = 12.0
		rsb.content_margin_top = 8.0
		rsb.content_margin_bottom = 8.0
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", rsb)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_child(row)
		skins_box.add_child(card)


func cycle_skin_variant(i: int) -> void:
	while skin_var.size() < SKINS.size():
		skin_var.append(0)
	skin_var[i] = (int(skin_var[i]) + 1) % 3
	play_sfx("ui")
	if view_skin() == i:
		apply_skin()
	save_settings()
	refresh_skins()


func equip_skin(i: int) -> void:
	equipped = i
	view_pre = i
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
	elif not unlocked.has(i):
		play_sfx("denied", -4.0)
	refresh_skins()


# ---- streak
func build_streak(layer: Node) -> void:
	var r := make_modal(layer, "STREAK & MISSIONS", 820, 680, true)
	streak_panel = r[0]
	streak_panel.anchor_top = 0.045
	streak_panel.anchor_bottom = 0.735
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
	sbx.bg_color = Color(UK_PANEL.r, UK_PANEL.g, UK_PANEL.b, 0.72)
	sbx.border_color = Color(tc.r, tc.g, tc.b, 0.55)
	sbx.set_border_width_all(1)
	sbx.set_corner_radius_all(22)
	sbx.shadow_color = Color(0, 0, 0, 0.35)
	sbx.shadow_size = 12
	sbx.content_margin_left = 18
	sbx.content_margin_right = 18
	sbx.content_margin_top = 14
	sbx.content_margin_bottom = 14
	badge.add_theme_stylebox_override("panel", sbx)
	badge.custom_minimum_size = Vector2(0, 120)
	streak_box.add_child(badge)
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 4)
	badge.add_child(bv)
	var btier := Label.new()
	btier.text = "%s TIER" % tier
	btier.add_theme_font_size_override("font_size", 19)
	btier.add_theme_color_override("font_color", tc)
	bv.add_child(btier)
	var bl := Label.new()
	bl.text = "%d day%s streak" % [streak, "" if streak == 1 else "s"]
	bl.add_theme_font_size_override("font_size", 34)
	bl.add_theme_color_override("font_color", UK_TEXT)
	bv.add_child(bl)
	var lines := "Play at least one run every day to grow your streak.\nShields: %d (a shield saves your streak if you miss one day).\nBest run combo: x%d   Total distance: %d m" % [shields, best_combo, int(total_dist)]
	if streak_msg != "":
		lines = streak_msg + "\n" + lines
	var info := Label.new()
	info.text = lines
	info.add_theme_font_size_override("font_size", 18)
	info.add_theme_color_override("font_color", UK_MUTED)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	streak_box.add_child(info)
	var rt := Label.new()
	rt.text = "MILESTONE REWARDS"
	rt.add_theme_font_size_override("font_size", 18)
	rt.add_theme_color_override("font_color", UK_MUTED)
	streak_box.add_child(rt)
	var rewards := {3: "100 coins", 5: "200 coins + 1 shield", 7: "Golden Legend bundle + 1 shield", 10: "400 coins"}
	var mrow := HBoxContainer.new()
	mrow.add_theme_constant_override("separation", 8)
	streak_box.add_child(mrow)
	for m in [3, 5, 7, 10]:
		var got: bool = claimed.has(m)
		var mp := PanelContainer.new()
		var msb := StyleBoxFlat.new()
		msb.bg_color = Color(1, 1, 1, 0.07) if got else Color(1, 1, 1, 0.035)
		msb.border_color = Color(UK_GOLD.r, UK_GOLD.g, UK_GOLD.b, 0.55) if got else Color(1, 1, 1, 0.10)
		msb.set_border_width_all(1)
		msb.set_corner_radius_all(18)
		msb.content_margin_left = 12
		msb.content_margin_right = 12
		msb.content_margin_top = 10
		msb.content_margin_bottom = 10
		mp.add_theme_stylebox_override("panel", msb)
		mp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mp.custom_minimum_size = Vector2(0, 124)
		mrow.add_child(mp)
		var mv := VBoxContainer.new()
		mv.add_theme_constant_override("separation", 4)
		mp.add_child(mv)
		var md := Label.new()
		md.text = "DAY %d" % m
		md.add_theme_font_size_override("font_size", 18)
		md.add_theme_color_override("font_color", UK_GOLD if got else UK_MUTED)
		mv.add_child(md)
		var mr := Label.new()
		mr.text = str(rewards[m])
		mr.add_theme_font_size_override("font_size", 17)
		mr.add_theme_color_override("font_color", UK_TEXT if got else UK_MUTED)
		mr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		mv.add_child(mr)
	if lost_streak > 0:
		var rb := Button.new()
		rb.text = "Recover lost %d-day streak: 50 diamonds (you have %d)" % [lost_streak, dia]
		rb.disabled = dia < 50
		rb.add_theme_font_size_override("font_size", 18)
		rb.custom_minimum_size = Vector2(0, 56)
		var rbs := StyleBoxFlat.new()
		rbs.bg_color = Color(UK_MAGENTA.r, UK_MAGENTA.g, UK_MAGENTA.b, 0.16)
		rbs.border_color = Color(UK_MAGENTA.r, UK_MAGENTA.g, UK_MAGENTA.b, 0.55)
		rbs.set_border_width_all(1)
		rbs.set_corner_radius_all(18)
		rb.add_theme_stylebox_override("normal", rbs)
		rb.add_theme_stylebox_override("hover", rbs)
		rb.add_theme_color_override("font_color", UK_TEXT)
		rb.pressed.connect(recover_streak)
		streak_box.add_child(rb)
	roll_missions()
	for grp in [["DAILY MISSIONS", DAILY], ["WEEKLY MISSIONS", WEEKLY]]:
		var gt := Label.new()
		gt.text = grp[0]
		gt.add_theme_font_size_override("font_size", 18)
		gt.add_theme_color_override("font_color", UK_MUTED)
		streak_box.add_child(gt)
		for m in grp[1]:
			var pg := int(ms["prog"].get(m[0], 0))
			var need := int(m[2])
			var row := PanelContainer.new()
			var rsb := StyleBoxFlat.new()
			rsb.bg_color = Color(1, 1, 1, 0.05)
			rsb.border_color = Color(1, 1, 1, 0.10)
			rsb.set_border_width_all(1)
			rsb.set_corner_radius_all(18)
			rsb.content_margin_left = 14
			rsb.content_margin_right = 14
			rsb.content_margin_top = 10
			rsb.content_margin_bottom = 10
			row.add_theme_stylebox_override("panel", rsb)
			row.custom_minimum_size = Vector2(0, 100)
			streak_box.add_child(row)
			var rv := VBoxContainer.new()
			rv.add_theme_constant_override("separation", 6)
			row.add_child(rv)
			var top := HBoxContainer.new()
			top.add_theme_constant_override("separation", 10)
			rv.add_child(top)
			var ml := Label.new()
			ml.text = str(m[1])
			ml.add_theme_font_size_override("font_size", 22)
			ml.add_theme_color_override("font_color", UK_TEXT)
			ml.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			top.add_child(ml)
			var cb := Button.new()
			cb.add_theme_font_size_override("font_size", 18)
			cb.custom_minimum_size = Vector2(160, 50)
			var cbs := StyleBoxFlat.new()
			cbs.bg_color = Color(1, 1, 1, 0.06)
			cbs.border_color = Color(1, 1, 1, 0.10)
			cbs.set_border_width_all(1)
			cbs.set_corner_radius_all(999)
			cb.add_theme_stylebox_override("normal", cbs)
			cb.add_theme_stylebox_override("hover", cbs)
			cb.add_theme_stylebox_override("disabled", cbs)
			cb.add_theme_color_override("font_disabled_color", UK_MUTED)
			if ms["done"].has(m[0]):
				cb.text = "Claimed"
				cb.disabled = true
			elif pg >= need:
				cb.text = "CLAIM"
				var cbg := StyleBoxFlat.new()
				cbg.bg_color = UK_GOLD
				cbg.set_corner_radius_all(999)
				cbg.shadow_color = Color(UK_GOLD.r, UK_GOLD.g, UK_GOLD.b, 0.45)
				cbg.shadow_size = 6
				cb.add_theme_stylebox_override("normal", cbg)
				cb.add_theme_stylebox_override("hover", cbg)
				cb.add_theme_color_override("font_color", Color(0.1, 0.08, 0.0))
				cb.pressed.connect(claim_mission.bind(str(m[0])))
			else:
				cb.text = "In progress"
				cb.disabled = true
			top.add_child(cb)
			var bar := ProgressBar.new()
			bar.custom_minimum_size = Vector2(0, 14)
			bar.max_value = float(maxi(need, 1))
			bar.value = float(mini(pg, need))
			bar.show_percentage = false
			bar.add_theme_stylebox_override("background", uk_bar_bg())
			bar.add_theme_stylebox_override("fill", uk_bar_fill(UK_SUCCESS if pg >= need else UK_CYAN))
			rv.add_child(bar)
			var pl := Label.new()
			pl.text = "%d / %d    +%d coins, +%d XP" % [mini(pg, need), need, int(m[3]), int(m[4])]
			pl.add_theme_font_size_override("font_size", 17)
			pl.add_theme_color_override("font_color", UK_MUTED)
			rv.add_child(pl)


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
	# no invented players: with the online leaderboard not connected, the only
	# honest row is the player's own best for this map and mode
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
	var r := make_modal(layer, "RANKING", 860, 470, false)
	board_panel = r[0]
	board_box = r[1]


func open_board() -> void:
	refresh_board()
	fit_modal(board_panel, board_box)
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
		if shown == 0:
			board_box.add_child(board_cell("No scores for this map, mode and region yet.", Color(0.7, 0.85, 1.0)))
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
	var synced: bool = api.leaderboard(lb_map, lb_mode).size() > 0
	note.text = "Synced with the online leaderboard." if synced else "Only your own best is shown. Other players' scores need the online leaderboard, which is not connected yet."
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


func amb_stream(zn: int) -> AudioStreamWAV:
	var sr := 22050
	var dur := 4.0
	var n := int(sr * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var r2 := RandomNumberGenerator.new()
	r2.seed = 7717 + zn
	var lp := 0.0
	for i in range(n):
		var t := float(i) / float(sr)
		var white := r2.randf_range(-1.0, 1.0)
		lp = lp * 0.93 + white * 0.07
		var v := 0.0
		match zn:
			11:
				# ocean: slow swell over filtered noise, plus a soft wash
				v = lp * (0.50 + 0.50 * sin(t * TAU * 0.13)) + 0.06 * sin(t * TAU * 90.0) * (0.5 + 0.5 * sin(t * TAU * 0.21))
			10:
				# crystal: quiet airy hiss with a high shimmer
				v = lp * 0.45 + 0.05 * sin(t * TAU * 660.0) + 0.04 * sin(t * TAU * 990.0)
			9:
				# jungle: rain hiss with a low canopy rumble
				v = lp * 0.65 + 0.05 * sin(t * TAU * 120.0)
			8:
				# celestial: soft star wash
				v = lp * 0.40 + 0.05 * sin(t * TAU * 520.0)
			_:
				v = lp * 0.35
		var s16 := int(clampf(v, -1.0, 1.0) * 11000.0)
		data.encode_s16(i * 2, s16)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = sr
	w.stereo = false
	w.data = data
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = n
	return w


func amb_update(zn: int) -> void:
	if amb == null:
		amb = AudioStreamPlayer.new()
		amb.volume_db = -28.0
		add_child(amb)
	if not music_on:
		if amb.playing:
			amb.stop()
		return
	if amb_zone == zn and amb.playing:
		return
	amb_zone = zn
	amb.stream = amb_stream(zn)
	amb.volume_db = -28.0
	amb.play()


func build_audio() -> void:
	sfx["smash"] = synth(200.0, 60.0, 0.35, 0.8, 0.8)
	sfx["boost"] = synth(300.0, 1100.0, 0.5, 0.6, 0.0)
	sfx["coin"] = synth(880.0, 1320.0, 0.18, 0.5, 0.0)
	sfx["crash"] = synth(120.0, 40.0, 0.7, 0.9, 0.7)
	sfx["splash"] = synth(900.0, 300.0, 0.4, 0.5, 0.9)
	sfx["land"] = synth(120.0, 70.0, 0.15, 0.6, 0.3)
	sfx["ui"] = synth(700.0, 1150.0, 0.07, 0.45, 0.0)
	sfx["whoosh"] = synth(1400.0, 250.0, 0.22, 0.35, 0.9)
	sfx["play"] = synth(260.0, 900.0, 0.35, 0.6, 0.1)
	sfx["match"] = synth(520.0, 980.0, 0.30, 0.35, 0.0)
	sfx["notify"] = synth(1050.0, 1500.0, 0.16, 0.40, 0.0)
	sfx["jump"] = synth(420.0, 780.0, 0.13, 0.42, 0.0)
	sfx["djump"] = synth(640.0, 1120.0, 0.16, 0.45, 0.0)
	sfx["reward"] = synth(720.0, 1560.0, 0.34, 0.50, 0.0)
	sfx["denied"] = synth(330.0, 170.0, 0.17, 0.38, 0.25)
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
	music.stream = load_music()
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


func load_music() -> AudioStream:
	var p := "res://assets/music/track%d.ogg" % clampi(cur_map, 0, 7)
	if ResourceLoader.exists(p):
		var s: AudioStreamOggVorbis = load(p)
		if s != null:
			s.loop = true
			return s
	return make_music()


func play_sfx(name: String, vol := 0.0) -> void:
	if not sfx.has(name) or sfx_mute:
		return
	var p: AudioStreamPlayer = sfx_players[sfx_i % sfx_players.size()]
	sfx_i += 1
	p.stream = sfx[name]
	p.volume_db = vol + linear_to_db(maxf(sfx_vol, 0.0001)) + SFX_TRIM
	p.play()


# ---------------------------------------------------------------- firebase cloud save
func fb_init() -> void:
	if not ResourceLoader.exists("res://assets/firebase/google-services.json"):
		fb_status = "off"
		fb_msg = "No Firebase config bundled."
		return
	var f := FileAccess.open("res://assets/firebase/google-services.json", FileAccess.READ)
	if f == null:
		return
	var j = JSON.parse_string(f.get_as_text())
	if j == null:
		return
	var pid := str(j.get("project_info", {}).get("project_id", ""))
	var key := ""
	var cl: Array = j.get("client", [])
	if cl.size() > 0:
		var ak: Array = cl[0].get("api_key", [])
		if ak.size() > 0:
			key = str(ak[0].get("current_key", ""))
	if pid == "" or key == "":
		return
	var webcid := ""
	if cl.size() > 0:
		for oc in cl[0].get("oauth_client", []):
			if int(oc.get("client_type", 0)) == 3:
				webcid = str(oc.get("client_id", ""))
	fb_cfg = {"pid": pid, "key": key, "webcid": webcid}
	fb_status = "needs setup"
	fb_msg = "Config loaded. Enable Anonymous sign-in + Firestore in Firebase console."


func fb_request(url: String, payload: Dictionary, cb: Callable, method := HTTPClient.METHOD_POST, auth := true) -> void:
	var r := HTTPRequest.new()
	add_child(r)
	r.request_completed.connect(func(_res: int, code: int, _h: PackedStringArray, body: PackedByteArray) -> void:
		r.queue_free()
		cb.call(code, body.get_string_from_utf8()))
	var headers := ["Content-Type: application/json"]
	if auth and fb_token != "":
		headers.append("Authorization: Bearer " + fb_token)
	var err := r.request(url, headers, method, JSON.stringify(payload))
	if err != OK:
		r.queue_free()


func fb_connect() -> void:
	if fb_cfg.is_empty() or fb_status == "on" or fb_status == "connecting":
		return
	fb_status = "connecting"
	fb_refresh_lbl()
	var url := "https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=" + str(fb_cfg["key"])
	fb_request(url, {"returnSecureToken": true}, func(code: int, body: String) -> void:
		var j = JSON.parse_string(body)
		if code == 200 and j != null and j.has("idToken"):
			fb_token = str(j["idToken"])
			fb_uid = str(j["localId"])
			fb_status = "on"
			fb_msg = "Cloud save ON (Firebase free plan)"
			fb_save_profile()
		else:
			fb_status = "needs setup"
			fb_msg = "Console: Authentication > Sign-in method > Anonymous enable karo (free)."
		fb_refresh_lbl())


func fb_save_profile() -> void:
	if fb_status != "on" or fb_cfg.is_empty():
		return
	var url := "https://firestore.googleapis.com/v1/projects/%s/databases/(default)/documents/players/%s?key=%s" % [str(fb_cfg["pid"]), fb_uid, str(fb_cfg["key"])]
	var doc := {"fields": {
		"name": {"stringValue": pname},
		"coins": {"integerValue": str(wallet)},
		"diamonds": {"integerValue": str(dia)},
		"best": {"integerValue": str(best)},
		"total_dist": {"doubleValue": total_dist},
		"updated": {"integerValue": str(int(Time.get_unix_time_from_system()))},
	}}
	fb_request(url, doc, func(code: int, _body: String) -> void:
		if code != 200:
			fb_status = "needs setup"
			fb_msg = "Console: Firestore Database > Create database (test mode, free) enable karo."
			fb_refresh_lbl()
	, HTTPClient.METHOD_PATCH)


func fb_refresh_lbl() -> void:
	if is_instance_valid(fb_lbl):
		fb_lbl.text = "Cloud: " + fb_status + (" - " + fb_msg if fb_msg != "" else "")


# ---------------------------------------------------------------- game flow
func reset_game() -> void:
	revive_used = false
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
	if ow != null:
		ow_cleanup()
	player.visible = true
	freeze_t = 0.0
	mode_t = 0.0
	last_wave = 0
	arena_end = -1.0
	hit_cd = 0.0
	hud_mode.text = ""
	for k in PU_KEYS:
		pu[k] = 0.0
	djump_ready = true
	flip_t = 0.0
	land_t = 0.0
	crash_t = 0.0
	crash_slam = false
	Engine.time_scale = 1.0
	call_t = 0.0
	near_count = 0
	if hud_call:
		hud_call.modulate.a = 0.0
	if shield_mesh:
		shield_mesh.visible = false
	for pr in pu_bars:
		pr[0].visible = false
	player.position = Vector3(0, 0, -2 - float(start_idx * ZONE_CHUNKS) * CHUNK_LEN)
	if state != 0:
		extend_track()
		update_player_xform(0.0)
		update_camera(1.0)


func pause_action(which: int) -> void:
	if paused:
		toggle_pause()
	if which == 1:
		start_game()
	elif which == 2:
		open_settings()
	elif which == 3:
		show_ready()


func toggle_pause() -> void:
	if state != 1:
		return
	paused = not paused
	get_tree().paused = paused
	if pause_sheet != null:
		pause_sheet.visible = paused
	pause_btn.text = ">" if paused else "II"
	hud_msg.text = "PAUSED" if paused else ""
	if over_title != null:
		over_title.visible = false
	refresh_hud()


func show_ready() -> void:
	state = 0
	paused = false
	get_tree().paused = false
	reset_game()
	set_zone_look(cur_map, 1.0)
	hud_msg.text = ""
	uk_result_hide()
	if over_title != null:
		over_title.visible = false
	player.position = LOBBY + Vector3(0, 0.15, 0)
	player.rotation = Vector3.ZERO
	rig.rotation = Vector3.ZERO
	rig.position = Vector3.ZERO
	rig.scale = Vector3.ONE
	fx.emitting = false
	boost_fx.emitting = false
	refresh_hud()
	entry_start()
	if toast_lbl:
		toast("TIP: " + TIPS[rng.randi() % TIPS.size()])


func build_lobby() -> void:
	lobby = Node3D.new()
	lobby.position = LOBBY
	add_child(lobby)
	var lr := RandomNumberGenerator.new()
	lr.seed = 77
	# ground + pedestal
	add_cyl(lobby, 40.0, 40.0, 0.3, Vector3(0, -1.25, 0), Color(0.26, 0.5, 0.3))
	add_cyl(lobby, 7.0, 7.0, 0.3, Vector3(0, -0.9, 0), Color(0.12, 0.14, 0.22))
	add_cyl(lobby, 4.3, 4.3, 0.35, Vector3(0, -0.55, 0), Color(0.2, 0.22, 0.32))
	add_cyl(lobby, 3.6, 3.6, 0.6, Vector3(0, -0.3, 0), Color(0.18, 0.2, 0.3))
	var rings := [[3.4, 3.75, Color(0.2, 0.8, 1.0), true, -0.28], [2.55, 2.75, Color(1.0, 0.8, 0.2), false, 0.04], [3.05, 3.2, Color(1.0, 0.5, 0.1), false, 0.04], [4.2, 4.4, Color(1.0, 0.8, 0.2), false, -0.36]]
	for rd in rings:
		var rm := MeshInstance3D.new()
		var tr := TorusMesh.new()
		tr.inner_radius = rd[0]
		tr.outer_radius = rd[1]
		tr.rings = 48
		tr.ring_segments = 6
		rm.mesh = tr
		rm.material_override = mat(rd[2], 2.5)
		rm.position = Vector3(0, rd[4] + 0.05, 0)
		lobby.add_child(rm)
		if rd[3]:
			lobby_glow.append(rm)
	holo = MeshInstance3D.new()
	var ht := TorusMesh.new()
	ht.inner_radius = 1.9
	ht.outer_radius = 1.96
	ht.rings = 48
	ht.ring_segments = 4
	holo.mesh = ht
	holo.material_override = mat(Color(0.2, 0.8, 1.0), 3.0)
	holo.position = Vector3(0, 1.2, 0)
	lobby.add_child(holo)
	lobby_glow.append(holo)
	for i in range(5):
		var a := PI + (float(i) - 2.0) * 0.55
		var pp := Vector3(sin(a) * 5.6, 0, cos(a) * 5.6)
		add_cyl(lobby, 0.3, 0.35, 3.2, pp + Vector3(0, 0.6, 0), Color(0.2, 0.22, 0.32))
		var top := add_sphere(lobby, 0.4, pp + Vector3(0, 2.4, 0), Color(0.2, 0.8, 1.0))
		top.material_override = mat(Color(0.2, 0.8, 1.0), 2.5)
		lobby_glow.append(top)
	# squad slots
	for sp_pos in SQUAD_POS:
		add_cyl(lobby, 1.3, 1.4, 0.4, sp_pos + Vector3(0, -0.5, 0), Color(0.2, 0.22, 0.32))
		var sr := MeshInstance3D.new()
		var st := TorusMesh.new()
		st.inner_radius = 1.05
		st.outer_radius = 1.25
		st.rings = 32
		st.ring_segments = 5
		sr.mesh = st
		sr.material_override = mat(Color(0.2, 0.8, 1.0), 2.0)
		sr.position = sp_pos + Vector3(0, -0.25, 0)
		lobby.add_child(sr)
		lobby_glow.append(sr)
	# floating lanterns
	for i in range(14):
		var la := PI + lr.randf_range(-1.7, 1.7)
		var lrad := lr.randf_range(5.0, 12.0)
		var ln := add_sphere(lobby, 0.2, Vector3(sin(la) * lrad, 2.0, cos(la) * lrad), Color(1.0, 0.65, 0.2))
		ln.material_override = mat(Color(1.0, 0.65, 0.2), 3.0)
		lobby_items.append({"n": ln, "ph": float(i) * 1.7, "y": lr.randf_range(1.5, 6.0)})
	# trees
	for i in range(22):
		var ta := PI + lr.randf_range(-1.6, 1.6)
		var trad := lr.randf_range(11.0, 26.0)
		var tp := Vector3(sin(ta) * trad, -1.1, cos(ta) * trad)
		var th := lr.randf_range(2.5, 4.5)
		add_cyl(lobby, 0.25, 0.4, th, tp + Vector3(0, th / 2.0, 0), Color(0.35, 0.22, 0.14))
		var pink := lr.randf() < 0.4
		var cc := Color(1.0, 0.65, 0.78) if pink else Color(0.2, 0.55 + lr.randf() * 0.2, 0.3)
		add_sphere(lobby, 1.9, tp + Vector3(0, th + 0.8, 0), cc, Vector3(1.0, 0.85, 1.0))
		add_sphere(lobby, 1.3, tp + Vector3(0.9, th + 0.2, 0.4), cc)
	# rock wall, waterfall and pond
	add_box(lobby, Vector3(18, 16, 5), Vector3(0, 6.0, -30), Color(0.3, 0.27, 0.3))
	add_box(lobby, Vector3(8, 12, 3), Vector3(-9, 5.0, -26), Color(0.34, 0.3, 0.32))
	add_box(lobby, Vector3(8, 10, 3), Vector3(10, 4.0, -26), Color(0.34, 0.3, 0.32))
	var wf := add_box(lobby, Vector3(3.4, 13.0, 0.5), Vector3(0, 6.5, -27.2), Color(0.55, 0.85, 1.0), 1.4)
	lobby_fall.append(wf)
	var pond := add_cyl(lobby, 9.0, 9.0, 0.1, Vector3(0, -1.05, -22), Color(0.2, 0.6, 0.9))
	pond.material_override = mat(Color(0.25, 0.65, 0.95), 0.6)
	var mist := CPUParticles3D.new()
	mist.amount = 40
	mist.lifetime = 2.5
	mist.direction = Vector3(0, 1, 0.3)
	mist.spread = 40.0
	mist.initial_velocity_min = 0.5
	mist.initial_velocity_max = 1.5
	mist.gravity = Vector3.ZERO
	mist.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	mist.emission_box_extents = Vector3(2.5, 0.2, 0.5)
	var msm := SphereMesh.new()
	msm.radius = 0.25
	msm.height = 0.5
	msm.radial_segments = 6
	msm.rings = 3
	mist.mesh = msm
	mist.material_override = mat(Color(0.9, 0.97, 1.0), 1.0)
	mist.position = Vector3(0, -0.8, -26.0)
	lobby.add_child(mist)
	# sun beams
	for i in range(5):
		var bm := MeshInstance3D.new()
		var bx := BoxMesh.new()
		bx.size = Vector3(1.0 + lr.randf() * 1.2, 26.0, 0.05)
		bm.mesh = bx
		var bmat := StandardMaterial3D.new()
		bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		bmat.albedo_color = Color(1.0, 0.95, 0.7, 0.10)
		bmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		bm.material_override = bmat
		bm.position = Vector3(-8.0 + float(i) * 4.5, 9.0, -8.0 - lr.randf() * 6.0)
		bm.rotation = Vector3(0, lr.randf_range(-0.3, 0.3), 0.45)
		lobby.add_child(bm)
		lobby_beams.append(bm)
	# fireflies + aura
	var ff := CPUParticles3D.new()
	ff.amount = 50
	ff.lifetime = 4.0
	ff.direction = Vector3(0, 1, 0)
	ff.spread = 60.0
	ff.initial_velocity_min = 0.2
	ff.initial_velocity_max = 0.8
	ff.gravity = Vector3.ZERO
	ff.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	ff.emission_sphere_radius = 9.0
	var fm := SphereMesh.new()
	fm.radius = 0.05
	fm.height = 0.1
	fm.radial_segments = 6
	fm.rings = 3
	ff.mesh = fm
	ff.material_override = mat(Color(1.0, 1.0, 0.6), 3.0)
	ff.position = Vector3(0, 2.0, -6.0)
	lobby.add_child(ff)
	lobby_aura = CPUParticles3D.new()
	lobby_aura.amount = [12, 30, 44, 60][gfx]
	lobby_aura.lifetime = 1.8
	lobby_aura.direction = Vector3(0, 1, 0)
	lobby_aura.spread = 15.0
	lobby_aura.initial_velocity_min = 0.6
	lobby_aura.initial_velocity_max = 1.4
	lobby_aura.gravity = Vector3.ZERO
	lobby_aura.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	lobby_aura.emission_sphere_radius = 1.3
	var am := SphereMesh.new()
	am.radius = 0.07
	am.height = 0.14
	am.radial_segments = 6
	am.rings = 3
	lobby_aura.mesh = am
	lobby_aura.material_override = mat(Color(1, 1, 1), 3.0)
	lobby_aura.position = Vector3(0, 0.2, 0)
	lobby.add_child(lobby_aura)
	lobby_light = OmniLight3D.new()
	lobby_light.position = Vector3(0, 3.0, 4.0)
	lobby_light.omni_range = 16.0
	lobby_light.light_energy = 1.6
	lobby.add_child(lobby_light)
	var key := SpotLight3D.new()
	key.position = Vector3(1.6, 4.2, 3.4)
	key.rotation_degrees = Vector3(-52.0, 22.0, 0.0)
	key.spot_range = 16.0
	key.spot_angle = 34.0
	key.light_energy = 2.4
	key.light_color = Color(1.0, 0.94, 0.86)
	lobby.add_child(key)
	var rim := OmniLight3D.new()
	rim.position = Vector3(-2.0, 2.6, -3.2)
	rim.omni_range = 11.0
	rim.light_energy = 1.5
	rim.light_color = Color(0.45, 0.78, 1.0)
	lobby.add_child(rim)
	var pool := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 1.5
	pm.bottom_radius = 1.5
	pm.height = 0.02
	pm.radial_segments = 28
	pool.mesh = pm
	var pmat := StandardMaterial3D.new()
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pmat.albedo_color = Color(1.0, 0.86, 0.55, 0.16)
	pmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	pool.material_override = pmat
	pool.position = Vector3(0, 0.03, 0)
	lobby.add_child(pool)
	lobby_recolor()


func lobby_recolor() -> void:
	if lobby == null:
		return
	var c: Color = SKINS[view_skin()]["ring"]
	for g in lobby_glow:
		var m := g.material_override as StandardMaterial3D
		m.albedo_color = c
		m.emission = c
	lobby_light.light_color = c
	if lobby_aura:
		var tc: Color = SKINS[view_skin()]["trail"]
		var am2 := lobby_aura.material_override as StandardMaterial3D
		am2.albedo_color = tc
		am2.emission = tc


func animate_lobby(delta: float) -> void:
	lobby_light.light_energy = 1.6 + sin(run_time * 2.0) * 0.4
	for it in lobby_items:
		var n: Node3D = it["n"]
		n.position.y = float(it["y"]) + sin(run_time * 1.2 + float(it["ph"])) * 0.4
	if holo:
		holo.rotation = Vector3(0.3 * sin(run_time), run_time * 1.2, 0.2)
	hero_yaw += hero_vel
	hero_vel *= 0.92
	if emote_t <= 0.0:
		hero_yaw += 0.22 * delta
	blink_t -= delta
	if blink_t <= 0.0:
		blink_t = 2.4 + fmod(run_time * 7.13, 2.9)
		blink_phase = 0.17
	var eye_s := 1.0
	if blink_phase > 0.0:
		blink_phase -= delta
		var bk := clampf(blink_phase / 0.17, 0.0, 1.0)
		eye_s = 0.10 + absf(bk * 2.0 - 1.0) * 0.90
	for eb in eye_whites:
		if is_instance_valid(eb):
			eb.scale = Vector3(1.0, eye_s, 1.0)
	for eb in eye_pupils:
		if is_instance_valid(eb):
			eb.scale = Vector3(1.0, maxf(eye_s, 0.14), 1.0)
	# phase 6: gentle sheen on the swim ring so the character reads as lit
	if ring_mat != null:
		ring_mat.emission_energy_multiplier = 0.20 + 0.10 * (0.5 + 0.5 * sin(run_time * 1.7))
	var bob := sin(run_time * 2.0) * 0.06
	var hop := 0.0
	var spin := 0.0
	var flip := 0.0
	var tilt := 0.0
	var es := 1.0 + sin(run_time * 2.1) * 0.040 + sin(run_time * 3.7) * 0.012
	if emote_t > 0.0:
		emote_t -= delta
		var k := clampf(1.0 - emote_t / emote_dur, 0.0, 1.0)
		match emote_id:
			0:
				hop = sin(k * PI) * 1.3
				es += sin(k * PI) * 0.25
			1:
				hop = absf(sin(k * TAU * 2.0)) * 0.3
				tilt = sin(k * TAU * 3.0) * 0.28
				spin = sin(k * TAU * 1.5) * 0.35
			2:
				hop = absf(sin(k * TAU)) * 0.18
				tilt = 0.35 + sin(k * TAU * 2.0) * 0.2
			3:
				hop = sin(k * PI) * 1.5
				flip = -TAU * k
			4:
				hop = absf(sin(k * TAU)) * 0.6
				spin = TAU * 2.0 * k
			5:
				es += sin(k * TAU * 4.0) * 0.12
				spin = sin(k * TAU * 6.0) * 0.12
				hop = absf(sin(k * TAU * 2.0)) * 0.12
	var edx := 0.0
	var edy := 0.0
	var esc := 1.0
	if entry_t > 0.0:
		entry_t -= delta
		var ek := clampf(1.0 - entry_t / ENTRY_DUR, 0.0, 1.0)
		match entry_eq:
			0:
				edy = (1.0 - ek) * (1.0 - ek) * 14.0
				if ek >= 0.92 and not entry_pop:
					entry_pop = true
					shake = 0.35
					burst(Color(0.8, 0.7, 0.5))
					play_sfx("land")
			1:
				esc = 0.2 + ek * 0.8 + sin(ek * PI) * 0.25
				spin += TAU * ek
				if not entry_pop:
					entry_pop = true
					burst(Color(0.2, 0.9, 1.0))
			2:
				edx = (1.0 - ek) * (1.0 - ek) * 7.0
				tilt += (1.0 - ek) * 0.5
			3:
				esc = 0.3 + ek * 0.7
				if not entry_pop:
					entry_pop = true
					burst(Color(1.0, 0.85, 0.2))
	player.position = LOBBY + Vector3(edx, 0.15 + bob + hop + edy, 0)
	player.rotation.y = PI - 0.55 + hero_yaw + sin(run_time * 0.7) * 0.06 + spin
	rig.scale = Vector3(esc, es * esc, esc)
	rig.rotation = Vector3(flip, 0.0, tilt)
	for i in range(2):
		if squad[i] != null:
			var sb := 0.1 + sin(run_time * 2.0 + float(i)) * 0.05
			var sdy := 0.0
			var sdx := 0.0
			var ssc := 1.0
			var srot := 0.0
			if squad_entry[i] > 0.0:
				squad_entry[i] -= delta
				var sk2 := clampf(1.0 - squad_entry[i] / ENTRY_DUR, 0.0, 1.0)
				match entry_eq:
					0:
						sdy = (1.0 - sk2) * (1.0 - sk2) * 12.0
					1:
						ssc = 0.2 + sk2 * 0.8 + sin(sk2 * PI) * 0.25
						srot = TAU * sk2
					2:
						sdx = (1.0 - sk2) * (1.0 - sk2) * 6.0 * (1.0 if i == 0 else -1.0)
					3:
						ssc = 0.3 + sk2 * 0.7
				if sk2 >= 0.9 and not squad_pop[i]:
					squad_pop[i] = true
					play_sfx("land", -6.0)
			squad[i].position = SQUAD_POS[i] + Vector3(sdx, sb + sdy, 0)
			squad[i].scale = Vector3.ONE * ssc
			squad[i].rotation.y = PI + (0.4 if i == 0 else -0.4) + srot
	for pid in net_peers:
		var pr3: Dictionary = net_peers[pid]
		var rg3: Node3D = pr3["rig"]
		if not is_instance_valid(rg3):
			continue
		var b3 := 0.1 + sin(run_time * 2.0 + float(pid % 7)) * 0.05
		var h3 := 0.0
		var s3 := 0.0
		if pr3["emote_t"] > 0.0:
			pr3["emote_t"] -= delta
			var k3 := clampf(1.0 - pr3["emote_t"] / pr3["emote_d"], 0.0, 1.0)
			h3 = absf(sin(k3 * TAU)) * 0.6
			s3 = TAU * 2.0 * k3
		rg3.position.y = b3 + h3
		rg3.rotation.y = float(pr3["yaw"]) + s3
	update_lobby_anim(delta)


func lobby_camera(delta: float) -> void:
	cam_off = lerpf(cam_off, 1.7 if cur_modal == skins_panel else 0.0, minf(1.0, delta * 5.0))
	if cur_modal == maps_panel or cur_modal == mode_panel or cur_modal == prof_panel:
		var a := run_time * 0.35
		var rad := 6.2 + sin(run_time * 0.22) * 1.6
		var h := 1.6 + (sin(run_time * 0.28) * 0.5 + 0.5) * 2.4
		var want2 := LOBBY + Vector3(sin(a) * rad, h, cos(a) * rad)
		cam.position = cam.position.lerp(want2, minf(1.0, delta * 2.2))
		cam.look_at(LOBBY + Vector3(0, 1.0 + sin(run_time * 0.5) * 0.3, 0))
		cam.fov = lerpf(cam.fov, 46.0 + sin(run_time * 0.18) * 8.0, minf(1.0, delta * 2.0))
		return
	var want := LOBBY + Vector3(sin(run_time * 0.19) * 0.46 + cam_off, 1.58 + sin(run_time * 0.23) * 0.08, 4.35 + cos(run_time * 0.16) * 0.22)
	cam.position = cam.position.lerp(want, minf(1.0, delta * 3.0))
	cam.look_at(LOBBY + Vector3(cam_off + sin(run_time * 0.12) * 0.16, 1.08 + sin(run_time * 0.5) * 0.05, 0))
	cam.fov = lerpf(cam.fov, 50.0 + sin(run_time * 0.14) * 1.6, minf(1.0, delta * 4.0))


func start_game() -> void:
	if cur_mode == 1 and not rt_go and not autotest:
		rt_search()
		return
	get_tree().paused = false
	paused = false
	pause_btn.text = "II"
	update_streak()
	state = 1
	mode_run = cur_mode
	# The per-mode blocks below still use the old internal numbering (10 boss, 11 time attack,
	# 12 treasure hunt) while MODES lists 10 Time Attack, 11 Treasure Hunt, 12 Boss Rush.
	# Map once here so the card a player picks is the mode they actually get.
	if cur_mode == 10:
		mode_run = 11
	elif cur_mode == 11:
		mode_run = 12
	elif cur_mode == 12:
		mode_run = 10
	relay_leg = 400
	mode_score = -1
	reset_game()
	if mode_run == 1:
		if not custom_race:
			race_slots = 3
		custom_race = false
		mode_room = "R-%04d" % rng.randi_range(1000, 9999)
		setup_race()
		rt_go = false
		freeze_t = 3.4
	elif mode_run == 2:
		mode_room = "R-%04d" % rng.randi_range(1000, 9999)
		setup_arena()
		freeze_t = 3.4
	elif mode_run == 5:
		setup_ow()
	elif mode_run == 10:
		boss_start()
	elif mode_run == 11:
		ta_time = 40.0
		ta_mark = 250.0
		ta_start()
	elif mode_run == 12:
		th_start()
	hud_msg.text = ""
	uk_result_hide()
	if over_title != null:
		over_title.visible = false
	run_time = 0.0
	if starter_pu >= 0 and mode_run != 2 and mode_run != 5:
		activate_pu(starter_pu)
	play_sfx("boost", -6.0)
	refresh_hud()


func game_over(why: String, bonus := 0, extra := "") -> void:
	state = 2
	if boss_bar != null:
		boss_bar.visible = false
	if boss_node != null and is_instance_valid(boss_node):
		boss_node.visible = false
	clear_boss_cores()
	over_count += 1
	if ads_mock and over_count % 3 == 0:
		call_deferred("start_ad", "interstitial")
	fb_save_profile()
	if ow != null:
		ow_cleanup()
	if mode_run == 5:
		mode_score = ow_earned
	over_t = 0.0
	crash_t = 0.0 if mode_run == 5 else (1.0 if bonus == 0 else 0.0)
	if mode_run != 5:
		if bonus == 0:
			crash_fx()
		else:
			win_fx()
	else:
		shake = 1.0
	for pr in pu_bars:
		pr[0].visible = false
	play_sfx("crash" if bonus == 0 else "coin")
	var sc := int(dist)
	wallet += coins + bonus
	total_dist += dist
	var tag := ""
	var old_rank := String(rank_tier()[0])
	if mode_run == 0 or mode_run == 3 or mode_run == 6 or mode_run == 7:
		if sc > int(best_map[cur_map]):
			best_map[cur_map] = sc
			# a brand new profile beats its own empty record on the first run;
			# that is not a personal best and must not be shown as one
			if runs_total > 1:
				tag = "  NEW BEST!"
		if sc > best:
			best = sc
	var score := mode_score
	if score < 0:
		score = coins if (mode_run == 4 or mode_run == 8) else sc
	if mode_run != 0 and score > int(best_mode[mode_run]):
		best_mode[mode_run] = score
	var unl := check_milestones()
	if String(rank_tier()[0]) != old_rank:
		rank_up_pop(String(rank_tier()[0]), rank_tier()[1])
	run_end_hooks(bonus)
	save_settings()
	mode_score = -1
	over_title.text = why
	over_title.visible = true
	refresh_hud()
	hud_msg.text = ""
	uk_result_hide()
	over_title.visible = false
	if mode_run == 11:
		var mline := ("MEDAL " + ta_medal) if ta_medal != "" else "No medal - bronze needs 300 m"
		extra = mline + ("\n" + extra if extra != "" else "")
	var disp_sc := sc
	if mode_run == 2:
		disp_sc = arena_place if arena_place > 0 else 1
	uk_result(why, disp_sc, tag != "", coins + bonus, wallet, smashed, best_combo, int(best_map[cur_map]), extra, unl, mode_run == 2)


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
		play_sfx("jump", -6.0)
		buzz(25)
		dust()
		burst(Color(0.9, 0.95, 1.0))
	elif pu["djump"] > 0.0 and djump_ready and pu["fly"] <= 0.0:
		djump_ready = false
		vy = 10.5
		flip_t = 0.5
		play_sfx("djump", -6.0)
		burst(Color(0.4, 0.9, 1.0))
		fx_label("DOUBLE JUMP!", Color(0.5, 0.95, 1.0))
		burst(PU_COL[2])
		call_out("DOUBLE JUMP!", 3, 2)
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
		dust()
		burst(Color(1.0, 0.7, 0.2))


func do_dash() -> void:
	if state != 1 or freeze_t > 0.0:
		return
	if mode_run == 2:
		arena_dash()
		return
	if mode_run == 5:
		if dash_e >= 0.35:
			dash_e -= 0.35
			ow_boost_t = maxf(ow_boost_t, 0.9)
			play_sfx("boost", -4.0)
			burst(trail_col)
			shake = maxf(shake, 0.15)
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
			var vsz := get_viewport().get_visible_rect().size
			if event.position.x > vsz.x * 0.2 and event.position.x < vsz.x * 0.8 and event.position.y > vsz.y * 0.12:
				hero_vel = clampf(event.relative.x * 0.004, -0.3, 0.3)
				hero_yaw += event.relative.x * 0.01
		if touching and state == 1 and cur_modal == null:
			touch_moved += event.relative.length()
			if mode_run == 2:
				arena_in += event.relative * 0.07 * steer_sens
			elif mode_run == 5:
				ow_in += event.relative * 0.045 * steer_sens
			else:
				u_target += event.relative.x * DRAGK[preset] * steer_sens
			if gesture_cd <= 0.0 and mode_run != 5:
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
	gfx_tick(delta)
	mm_tick(delta)
	gesture_cd = maxf(0.0, gesture_cd - delta)
	if net_state != 0:
		net_poll(delta)
	rt_tick(delta)
	if ui_open != "" and run_time > 0.3 and not autotest:
		var which := ui_open
		ui_open = ""
		if which == "ow" or which == "owclub" or which == "owjob" or which == "owtag":
			cur_mode = 5
			start_game()
			if which == "owclub":
				player.position = OW + Vector3(0, 0, -30)
			elif which == "owjob":
				player.position = OW + Vector3(-32, 0, 0)
			elif which == "owtag":
				player.position = OW + Vector3(32, 0, 0)
		elif which == "emote":
			emote_pressed()
		elif which == "dance":
			play_emote(1)
		elif which == "room":
			room_pressed()
		elif which.begins_with("cmap"):
			open_maps()
			cine_tint(clampi(int(which.substr(4)), 0, 7))
		elif which == "backflip":
			play_emote(3)
		elif which == "die":
			start_game()
			game_over("SMASHED!")
		elif which.begins_with("c"):
			try_skin(clampi(int(which.substr(1)), 0, SKINS.size() - 1))
		elif which.begins_with("prev"):
			preview_map(clampi(int(which.substr(4)), 0, 7))
		elif which.begins_with("join"):
			net_connect(which.substr(4).to_upper())
		elif which == "modes":
			refresh_mode()
			open_modal(mode_panel)
		elif which == "settings":
			open_settings()
		elif which == "maps":
			open_maps()
		elif which == "login":
			open_login()
		elif which == "film":
			cine_tint_mode(0)
			start_cine("Solo Run  -  GAMEPLAY PREVIEW", 0, 0)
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
		elif which == "vault":
			open_skins()
			try_skin(7)
		elif which == "loadout":
			open_loadout()
		elif which == "profile":
			open_profile()
		elif which == "wheel":
			open_emote_wheel()
		elif which == "spin":
			open_spin()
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
	update_near_skip()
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
	if mode_run == 5:
		update_ow(delta)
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
	update_pu(delta)
	combo_t -= delta
	if combo_t <= 0.0 and combo > 0:
		combo = 0
	dash_e = minf(1.0, dash_e + 0.1 * delta)
	jump_buf = maxf(0.0, jump_buf - delta)
	coyote = maxf(0.0, coyote - delta)
	slide_t = maxf(0.0, slide_t - delta)
	var base: float = (24.0 + minf(dist * 0.004, 16.0)) * PM[preset] * (1.25 if cur_map == 7 else 1.0) * (1.0 + minf(mode_t * 0.004, 0.4) if mode_run == 3 else (1.0 + minf(mode_t * 0.009, 0.9) if mode_run == 6 else 1.0))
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
			land_t = 0.18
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
	if cur_map == 7 or cur_map == 5 or mode_run == 3 or mode_run == 6:
		strike_t -= delta
		if strike_t <= 0.0:
			if mode_run == 3 or mode_run == 6:
				strike_t = maxf(0.45, 1.5 - mode_t * 0.012)
			else:
				strike_t = rng.randf_range(0.9, 1.7) if cur_map == 7 else rng.randf_range(2.0, 3.2)
			spawn_strike(cur_map == 7 or mode_run == 3 or mode_run == 6, lim)
	if mode_run == 3:
		var wv := int(mode_t / 15.0)
		if wv != last_wave:
			last_wave = wv
			hud_banner.text = "WAVE %d" % (wv + 1)
			banner_t = 2.5
		if int(mode_t) % 15 == 14 and boost_t <= 0.0:
			boost_t = 1.4
	if mode_run == 10:
		boss_follow()
		boss_atk_t -= delta
		if boss_atk_t <= 0.0:
			boss_atk_t = maxf(1.0, 2.0 - mode_t * 0.02)
			spawn_strike(true, lim)
		boss_core_t -= delta
		if boss_core_t <= 0.0:
			boss_core_t = 2.6
			spawn_boss_core(lim)
		update_boss_cores(delta)
		if boss_bar != null:
			boss_bar.value = boss_hp
		if boss_hp <= 0:
			game_over("BOSS DEFEATED!", 200, "Boss down at %d m\n" % int(dist))
			return
	if mode_run == 11:
		ta_tick(delta)
		ta_time -= delta
		if dist >= ta_mark:
			ta_mark += 250.0
			ta_time += 1.0
			call_out("+1 s", 8, 4)
			play_sfx("coin", -4.0)
		if ta_time <= 0.0:
			ta_time = 0.0
			mode_score = int(dist) + coins * 2
			game_over("TIME UP!")
			return
	if mode_run == 12:
		th_tick(delta)
		if th_chests >= 5:
			mode_score = coins
			game_over("TREASURE HAUL!")
			return
	if (mode_run == 4 or mode_run == 8) and mode_t >= 60.0:
		mode_score = coins
		game_over("TIME UP!")
		return
	if mode_run == 7 and dist >= relay_leg:
		relay_leg += 400
		hud_banner.text = "LEG %d" % int(relay_leg / 400)
		banner_t = 2.0
		var squad := unlocked.duplicate()
		if squad.size() > 1:
			var ci := squad.find(equipped)
			equipped = int(squad[(ci + 1) % squad.size()])
			apply_skin()
			toast("Leg %d: %s takes over!" % [int(relay_leg / 400), str(SKINS[equipped]["n"])])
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
	elif mode_run == 6:
		hud_mode.text = "HAZARD %ds   %d m" % [int(mode_t), int(dist)]
	elif mode_run == 7:
		hud_mode.text = "LEG %d   %d m" % [maxi(1, int(relay_leg / 400)), int(dist)]
	elif mode_run == 8:
		hud_mode.text = "Time %d   Combo x%d" % [maxi(0, 60 - int(mode_t)), clampi(1 + combo / 5, 1, 5)]
	elif mode_run == 10:
		hud_mode.text = "BOSS %d%%   %d m" % [boss_hp, int(dist)]
	elif mode_run == 11:
		hud_mode.text = "TIME %.1f   %d m   %s" % [maxf(0.0, ta_time), int(dist), ta_medal if ta_medal != "" else "%d m to BRONZE" % maxi(0, 300 - int(dist))]
	elif mode_run == 12:
		hud_mode.text = "CHEST %d/5   %d m%s" % [th_chests, int(dist), ("   SC %d" % th_short) if th_short > 0 else ""]
	if combo >= 2:
		hud_combo.text = "COMBO x%d  (%d)" % [clampi(1 + combo / 5, 1, 5), combo]
	else:
		hud_combo.text = ""
	boost_fx.emitting = boost_t > 0.0 or pu["fly"] > 0.0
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


func dust() -> void:
	if dust_fx == null:
		return
	dust_fx.restart()
	dust_fx.emitting = true


func flash(c: Color, peak := 0.5, dur := 0.4) -> void:
	if flash_rect == null:
		return
	flash_rect.color = Color(c.r, c.g, c.b, peak)
	var tw := create_tween()
	tw.tween_property(flash_rect, "color:a", 0.0, dur)


func fx_label(txt: String, c: Color, big := false) -> void:
	var l := Label3D.new()
	l.text = txt
	l.font_size = 110 if big else 70
	l.modulate = c
	l.outline_size = 18
	l.outline_modulate = Color(0, 0, 0, 0.9)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(l)
	l.position = player.position + Vector3(rng.randf_range(-0.4, 0.4), 1.7, 0)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y + 2.0, 0.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.7).set_delay(0.2)
	tw.chain().tween_callback(l.queue_free)


func crash_fx() -> void:
	crash_slam = false
	crash_t = 1.7
	shake = 1.8
	buzz(140)
	flash(Color(1.0, 0.15, 0.1), 0.55, 0.55)
	burst(Color(1.0, 0.4, 0.15))
	for i in range(16):
		var piece := add_box(self, Vector3(0.22, 0.22, 0.22), player.position + Vector3(0, 0.6, 0), Color(1.0, rng.randf_range(0.2, 0.55), 0.1), 2.5)
		var v := Vector3(rng.randf_range(-9, 9), rng.randf_range(4, 13), rng.randf_range(-6, 10))
		debris.append({"n": piece, "v": v, "w": Vector3(rng.randf_range(-10, 10), 0, rng.randf_range(-10, 10)), "life": 1.8})
	fx_label("CRASH!", Color(1.0, 0.25, 0.15), true)
	Engine.time_scale = 0.22
	get_tree().create_timer(0.5, true, false, true).timeout.connect(func() -> void: Engine.time_scale = 1.0)


func win_fx() -> void:
	shake = 1.0
	flash(Color(0.3, 1.0, 0.5), 0.35, 0.5)
	for i in range(22):
		var piece := add_box(self, Vector3(0.16, 0.16, 0.05), player.position + Vector3(0, 1.2, 0), Color.from_hsv(rng.randf(), 0.9, 1.0), 1.5)
		var v := Vector3(rng.randf_range(-6, 6), rng.randf_range(5, 12), rng.randf_range(-4, 8))
		debris.append({"n": piece, "v": v, "w": Vector3(rng.randf_range(-12, 12), 0, rng.randf_range(-12, 12)), "life": 2.2})
	fx_label("FINISH!", Color(0.4, 1.0, 0.6), true)


func update_player_xform(delta: float) -> void:
	var pz := player.position.z
	var pos := wpos(u, pz, py)
	player.position = pos
	var lean := clampf((u_target - u) * 0.12, -0.5, 0.5)
	var yaw := atan(dcurve(pz)) - lean * 0.6
	player.rotation = Vector3(0, yaw, -lean * 1.1)
	land_t = maxf(0.0, land_t - delta)
	var sq := Vector3.ONE
	if land_t > 0.0:
		var f := land_t / 0.18
		sq = Vector3(1.0 + 0.25 * f, 1.0 - 0.3 * f, 1.0 + 0.25 * f)
	elif absf(vy) > 3.0 and py > 0.1:
		var st := clampf(absf(vy) * 0.012, 0.0, 0.18)
		sq = Vector3(1.0 - st * 0.5, 1.0 + st, 1.0 - st * 0.5)
	rig.scale = rig.scale.lerp(sq, minf(1.0, delta * 20.0)) if delta > 0.0 else sq
	if flip_t > 0.0:
		player.rotation.x = -(1.0 - flip_t / 0.5) * TAU
	elif pu["fly"] > 0.0:
		player.rotation.x = -0.3
		player.rotation.z = -lean * 0.9
	var tilt := 0.0
	if is_tunnel(idx_of(pz)):
		var c := clampf(u, -TR * 0.82, TR * 0.82)
		tilt = asin(clampf(c / TR, -0.95, 0.95)) * 0.8
	rig.rotation = Vector3(clampf(-vy * 0.02, -0.4, 0.4), 0, -lean + tilt)
	rig.position.y = sin(run_time * 9.0) * 0.04 if py < 0.05 else 0.0
	if state == 1 and py < 0.05 and freeze_t <= 0.0:
		step_t -= delta
		if step_t <= 0.0:
			step_t = clampf(3.2 / maxf(speed, 5.0), 0.13, 0.45)
			dust()
	else:
		step_t = 0.0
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
	elif state == 2 and crash_t > 0.0:
		crash_t -= delta
		player.rotation.y += 22.0 * crash_t * delta
		player.rotation.x += 9.0 * crash_t * delta
		player.position.y += (crash_t - 0.6) * 9.0 * delta
		rig.scale = Vector3(1.0 + crash_t * 0.15, 1.0 - crash_t * 0.1, 1.0 + crash_t * 0.15)
		if crash_t < 0.9 and not crash_slam:
			crash_slam = true
			shake = maxf(shake, 1.3)
			flash(Color(1.0, 0.5, 0.2), 0.35, 0.3)
			burst(Color(0.95, 0.95, 1.0))
			play_sfx("land", -2.0)


func update_camera(delta: float) -> void:
	if cine_t > 0.0:
		cine_t -= delta
		cine_camera(delta)
		if cine_t <= 0.0:
			for b in cine_bars:
				b.visible = false
			if cine_label:
				cine_label.visible = false
			if cine_prev_map >= 0:
				cur_map = cine_prev_map
				cine_prev_map = -1
			cine_mode_i = -1
			reset_game()
			set_zone_look(cur_map, 1.0)
			show_ready()
			if cine_prev:
				var prev_m: Control = cine_prev
				cine_prev = null
				open_modal(prev_m)
		return
	if state == 0:
		lobby_camera(delta)
		return
	if mode_run == 2:
		arena_camera(delta)
		return
	if mode_run == 5:
		ow_camera(delta)
		return
	var pz := player.position.z
	var k := minf(1.0, delta * 16.0)
	# in a waterslide tube the chase camera has to stay inside the shell, otherwise
	# the tube's own wall is drawn between the camera and the player
	var in_tun := is_tunnel(idx_of(pz)) or is_tunnel(idx_of(pz + 6.5))
	var back := 6.0 if in_tun else 2.9
	var bz := pz + back
	if in_tun:
		# pull the camera past the tunnel mouth so it never sits outside the shell
		bz = minf(bz, -float(idx_of(pz)) * CHUNK_LEN - 2.5)
	var lat := u * 0.92
	var wy := hgt(bz) + 1.9 + py * 0.35
	if in_tun:
		lat = clampf(lat, -TR * 0.5, TR * 0.5)
		var fy := hgt(bz) + prof(lat, bz) + 1.0
		var cy := hgt(bz) + TR + sqrt(maxf(0.0, 1.0 - pow(lat / (TR * 1.02), 2.0))) * TR * 1.02 - 1.6
		wy = clampf(wy, fy, cy)
	var want := Vector3(curve(bz) + lat, wy, bz)
	# phase 6: slow drift so the chase camera breathes instead of sitting rigid
	want.x += sin(run_time * 0.83) * 0.13
	want.y += sin(run_time * 1.21 + 0.7) * 0.08
	cam.position = cam.position.lerp(want, k)
	if shake > 0.0:
		cam.position += Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), 0) * shake * 0.35 * SHK[preset]
	var az := pz - 4.2 - speed * 0.04
	cam.look_at(Vector3(curve(az) + u * 0.6, hgt(az) + 1.05 + py * 0.3, az))
	var turn := dcurve(az) - dcurve(pz)
	var roll_t := clampf(-turn * 1.6 - (u_target - u) * 0.02, -0.18, 0.18)
	cam_roll = lerpf(cam_roll, roll_t, minf(1.0, delta * 3.0))
	cam.rotate_object_local(Vector3(0, 0, 1), cam_roll)
	var tf := 56.0 + clampf((speed - 24.0) * 0.15, 0.0, 5.0)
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
		ch.add_child(build_tunnel_portal(z0, -1.0))
		ch.add_child(build_tunnel_portal(z1, 1.0))
		if idx > 0:
			for i in range(8):
				add_obstacle(ch, 3, 0.0, z0 - 5.0 - float(i) * 4.0)
		return
	decorate(ch, idx, zn, z0, z1)
	gfx_decorate(ch, idx, zn, z0, z1)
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
		if idx > 1 and rng.randf() < 0.1 and mode_run != 4 and r == 1:
			add_obstacle(ch, 6, rng.randf_range(-4.0, 4.0), z)
			continue
		if idx > 1 and rng.randf() < 0.08 and mode_run != 4 and r == 2:
			add_obstacle(ch, 7, rng.randf_range(-4.0, 4.0), z)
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


var gtex_cache := {}


func ground_tex(zn: int) -> Texture2D:
	if gtex_cache.has(zn):
		return gtex_cache[zn]
	var tx: Texture2D = null
	if zn >= 0 and zn < GTEX.size() and ResourceLoader.exists(GTEX[zn]):
		tx = load(GTEX[zn])
	gtex_cache[zn] = tx
	return tx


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
		hs = [-0.15, -0.15, -0.15, -0.2, -0.2, -0.15, -0.15, -0.15]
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
				verts.append([Vector3(curve(zz) + xx, hgt(zz) + hh, zz), col, Vector2(xx * 0.06, zz * 0.06)])
			for t in [0, 1, 2, 0, 2, 3]:
				st.set_uv(verts[t][2])
				st.set_color(verts[t][1])
				st.add_vertex(verts[t][0])
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.9
	gfx_ground_mat(m)
	var gt := ground_tex(zn)
	if gt != null:
		m.albedo_texture = gt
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


# NOTE (0.8.7): the tunnel tube is deliberately a canopy, not a closed pipe. Its arch
# springs about 9.6 m above the road and the sides stay open; that is the intended
# covered-lane look and the chase camera is tuned against it. build_tunnel_portal gives
# each mouth a real entrance frame so the tunnel no longer reads as a shell floating in
# the sky from outside. Do not "fix" the open sides by dropping the arch to the ground.
# Cosmetic items noted in 0.8.7 and left alone: the tunnel ground is a trough that starts
# as a hard-edged sheet at the mouth, and the dark throat wall fills part of the frame for
# about one frame at the crossing.
func put_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	st.set_color(ca)
	st.add_vertex(a)
	st.set_color(cb)
	st.add_vertex(b)
	st.set_color(cc)
	st.add_vertex(c)


func put_quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, ca: Color, cb: Color, cc: Color, cd: Color) -> void:
	put_tri(st, a, b, c, ca, cb, cc)
	put_tri(st, a, c, d, ca, cc, cd)


func tunnel_prof(rad: float) -> Array:
	# outline of a tunnel mouth: two legs standing on the road, an arch over them,
	# following the same arc the tube shell uses so the frame meets it exactly
	var pts: Array = []
	var a0 := PI * 0.12
	var sx := cos(a0) * rad
	var sy := TR + sin(a0) * rad
	pts.append(Vector2(-sx, -1.6))
	pts.append(Vector2(-sx, sy))
	var segs := 14
	for s in range(segs - 1, 0, -1):
		var th := PI * (0.12 + 0.76 * float(s) / float(segs))
		pts.append(Vector2(cos(th) * rad, TR + sin(th) * rad))
	pts.append(Vector2(sx, sy))
	pts.append(Vector2(sx, -1.6))
	return pts


func build_tunnel_portal(zm: float, inward: float) -> MeshInstance3D:
	# Frame around a tunnel mouth: legs on the road, an arch band in the tube's own
	# colours, a short collar standing out of the mouth, and a throat that fades from
	# dark to the tube colour so the entrance reads as a dark opening with depth from
	# outside. Drawn double sided so it is visible from outside; the tube shell itself
	# stays cull-front so the inside and the chase camera keep working.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ri := TR * 1.02 - 0.06
	var rm := ri + 0.34
	var ro := ri + 1.15
	var pin := tunnel_prof(ri)
	var pmd := tunnel_prof(rm)
	var pout := tunnel_prof(ro)
	var cx := curve(zm)
	var cy := hgt(zm)
	var cols: Array = tun_cols()
	var reveal := Color(0.03, 0.05, 0.09)
	var casing: Color = (cols[0] as Color).lerp(Color(0.3, 0.34, 0.42), 0.6)
	var dark := Color(0.02, 0.03, 0.05)
	var th := 1.5
	var td := 9.0
	var rows := 6
	var zf := zm - inward * th
	for i in range(pin.size() - 1):
		var a: Vector2 = pin[i]
		var b: Vector2 = pin[i + 1]
		var m: Vector2 = pmd[i]
		var m2: Vector2 = pmd[i + 1]
		var c: Vector2 = pout[i + 1]
		var d: Vector2 = pout[i]
		var fc: Color = cols[i % 2]
		var f0 := Vector3(cx + a.x, cy + a.y, zf)
		var f1 := Vector3(cx + b.x, cy + b.y, zf)
		var f2 := Vector3(cx + m2.x, cy + m2.y, zf)
		var f3 := Vector3(cx + m.x, cy + m.y, zf)
		put_quad(st, f0, f1, f2, f3, reveal, reveal, reveal, reveal)
		var g0 := Vector3(cx + m.x, cy + m.y, zf)
		var g1 := Vector3(cx + m2.x, cy + m2.y, zf)
		var g2 := Vector3(cx + c.x, cy + c.y, zf)
		var g3 := Vector3(cx + d.x, cy + d.y, zf)
		put_quad(st, g0, g1, g2, g3, fc, fc, fc, fc)
		var n0 := Vector3(cx + d.x, cy + d.y, zm)
		var n1 := Vector3(cx + c.x, cy + c.y, zm)
		put_quad(st, g3, g2, n1, n0, casing, casing, casing, casing)
	for r in range(rows):
		var t0 := float(r) / float(rows)
		var t1 := float(r + 1) / float(rows)
		var za := zf + inward * td * t0
		var zb := zf + inward * td * t1
		var c0: Color = dark.lerp(cols[r % 2], t0 * t0)
		var c1: Color = dark.lerp(cols[(r + 1) % 2], t1 * t1)
		for i in range(pin.size() - 1):
			var a: Vector2 = pin[i]
			var b: Vector2 = pin[i + 1]
			put_quad(st, Vector3(cx + a.x, cy + a.y, za), Vector3(cx + b.x, cy + b.y, za),
				Vector3(cx + b.x, cy + b.y, zb), Vector3(cx + a.x, cy + a.y, zb), c0, c0, c1, c1)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.emission_enabled = true
	m.emission = Color(0.08, 0.22, 0.45)
	m.emission_energy_multiplier = 0.3
	mi.material_override = m
	return mi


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
	# the tube's faces are only wanted from inside, so draw the back faces: the shell
	# shows as a tunnel around the camera and never as a wall between camera and player
	m.cull_mode = BaseMaterial3D.CULL_FRONT
	m.emission_enabled = true
	m.emission = Color(0.1, 0.3, 0.6)
	if cur_map == 9:
		m.emission = Color(0.05, 0.16, 0.08)
	if cur_map == 10:
		m.emission = Color(0.14, 0.10, 0.30)
	if cur_map == 11:
		m.emission = Color(0.05, 0.16, 0.20)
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
	if zn == 10:
		return [Color(0.10, 0.08, 0.18), Color(0.16, 0.13, 0.26), Color(0.22, 0.18, 0.34), Color(0.30, 0.24, 0.45), Color(0.30, 0.24, 0.45), Color(0.22, 0.18, 0.34), Color(0.16, 0.13, 0.26), Color(0.10, 0.08, 0.18)]
	if zn == 11:
		return [Color(0.05, 0.12, 0.16), Color(0.08, 0.17, 0.22), Color(0.12, 0.24, 0.30), Color(0.20, 0.42, 0.50), Color(0.20, 0.42, 0.50), Color(0.12, 0.24, 0.30), Color(0.08, 0.17, 0.22), Color(0.05, 0.12, 0.16)]
	if zn == 2:
		return [Color(0.85, 0.5, 0.32), Color(0.9, 0.58, 0.36), Color(0.95, 0.75, 0.5), Color(0.1, 0.72, 0.85), Color(0.1, 0.72, 0.85), Color(0.95, 0.75, 0.5), Color(0.9, 0.58, 0.36), Color(0.85, 0.5, 0.32)]
	if zn == 3:
		return [Color(0.1, 0.28, 0.25), Color(0.14, 0.34, 0.3), Color(0.4, 0.4, 0.5), Color(0.25, 0.2, 0.7), Color(0.25, 0.2, 0.7), Color(0.4, 0.4, 0.5), Color(0.14, 0.34, 0.3), Color(0.1, 0.28, 0.25)]
	return [Color(0.45, 0.78, 0.4), Color(0.5, 0.82, 0.45), Color(0.75, 0.72, 0.65), Color(0.15, 0.55, 0.95), Color(0.15, 0.55, 0.95), Color(0.75, 0.72, 0.65), Color(0.5, 0.82, 0.45), Color(0.45, 0.78, 0.4)]


func tun_cols() -> Array:
	if mode_run == 9:
		return [Color(0.2, 0.6, 1.0), Color(0.35, 0.75, 1.0)]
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
	if cur_map == 9:
		return [Color(0.10, 0.25, 0.14), Color(0.13, 0.30, 0.17)]
	if cur_map == 10:
		return [Color(0.22, 0.16, 0.42), Color(0.34, 0.26, 0.60)]
	if cur_map == 11:
		return [Color(0.07, 0.16, 0.20), Color(0.10, 0.24, 0.30)]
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
	var y := hgt(z) + 9.2
	add_box(ch, Vector3(22, 0.6, 5.0), Vector3(c, y, z), Color(0.55, 0.35, 0.2))
	# plank detail under the deck: it used to read as one flat brown wall filling the
	# top of the frame as the chase camera passed beneath it
	for pi in range(7):
		add_box(ch, Vector3(22, 0.16, 0.42), Vector3(c, y - 0.38, z - 2.0 + float(pi) * 0.66), Color(0.42, 0.26, 0.15))
	add_box(ch, Vector3(22, 0.2, 0.3), Vector3(c, y + 1.0, z - 2.3), Color(0.7, 0.2, 0.15))
	add_box(ch, Vector3(22, 0.2, 0.3), Vector3(c, y + 1.0, z + 2.3), Color(0.7, 0.2, 0.15))
	for sx in [-10.0, 10.0]:
		add_box(ch, Vector3(1.0, 9.2, 1.0), Vector3(c + sx, y - 4.6, z - 2.0), Color(0.6, 0.2, 0.15))
		add_box(ch, Vector3(1.0, 9.2, 1.0), Vector3(c + sx, y - 4.6, z + 2.0), Color(0.6, 0.2, 0.15))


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
			add_box(n, Vector3(1.74, 0.18, 1.74), Vector3(0, 1.5, 0), Color(0.88, 0.7, 0.44), 0.5)
			add_box(n, Vector3(1.68, 0.22, 1.68), Vector3(0, 0.78, 0), Color(0.36, 0.23, 0.11))
			for cx in [-1.0, 1.0]:
				for cz2 in [-1.0, 1.0]:
					add_box(n, Vector3(0.13, 1.64, 0.13), Vector3(cx * 0.78, 0.8, cz2 * 0.78), Color(0.88, 0.7, 0.44))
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
			var bc: Color = [Color(0.1, 1.0, 1.0), Color(0.6, 0.85, 1.0), Color(0.95, 0.8, 0.3), Color(1.0, 0.4, 0.1), Color(0.45, 0.95, 1.0), Color(0.45, 0.85, 0.35), Color(0.80, 0.88, 1.0), Color(0.42, 0.78, 0.95)][clampi(cur_map - 4, 0, 7)]
			# body takes the map's own rock/ice tone instead of a hard near-black navy,
			# so these blocks sit in the level instead of reading as placeholders
			var rockc := bc.darkened(0.45)
			add_box(n, Vector3(1.5, 1.5, 1.5), Vector3(0, 0.75, 0), rockc)
			add_box(n, Vector3(1.1, 1.1, 1.6), Vector3(0, 0.75, 0), bc, 0.30)
			# hazard read: a lighter bevelled cap and two dark bands, so the block reads as
			# an obstacle instead of a random coloured cube (hitbox unchanged)
			add_box(n, Vector3(1.24, 0.14, 1.24), Vector3(0, 1.57, 0), bc.lightened(0.35))
			add_box(n, Vector3(1.56, 0.16, 1.56), Vector3(0, 1.36, 0), Color(0.10, 0.10, 0.12))
			add_box(n, Vector3(1.56, 0.12, 1.56), Vector3(0, 0.16, 0), Color(0.10, 0.10, 0.12))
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
		var ksz := {2: Vector2(1.2, 1.1), 3: Vector2(0.8, 0.8), 4: Vector2(1.5, 0.4), 5: Vector2(1.5, 1.0), 6: Vector2(0.8, 0.8), 7: Vector2(1.1, 1.1), 0: Vector2(1.5, 0.7)}
		var kv: Vector2 = ksz.get(cur_map, Vector2(0.9, 1.4))
		o["w"] = kv.x
		o["d"] = kv.y
	elif kind == 2:
		var deck := Color(1.0, 0.82, 0.16)
		var under := add_box(n, Vector3(3.6, 0.26, 5.12), Vector3(0, 0.36, 0), Color(0.4, 0.25, 0.08))
		under.rotation.x = deg_to_rad(14.0)
		var ramp := add_box(n, Vector3(3.4, 0.24, 5.0), Vector3(0, 0.52, 0), deck, 0.35)
		ramp.rotation.x = deg_to_rad(14.0)
		var lip := add_box(n, Vector3(3.44, 0.1, 0.4), Vector3(0, 0.66, 2.3), Color(1.0, 0.98, 0.78), 1.9)
		lip.rotation.x = deg_to_rad(14.0)
		for sx in [-1.0, 1.0]:
			var rail := add_box(n, Vector3(0.15, 0.13, 5.0), Vector3(sx * 1.7, 0.62, 0), Color(0.96, 0.96, 1.0), 1.0)
			rail.rotation.x = deg_to_rad(14.0)
		for i in range(3):
			var cz := 1.2 - float(i) * 1.5
			var a := add_box(n, Vector3(1.25, 0.09, 0.3), Vector3(-0.55, 0.5 + (1.2 - cz) * 0.1 + 0.2, cz), Color(0.16, 0.12, 0.04))
			a.rotation.y = 0.6
			var b := add_box(n, Vector3(1.25, 0.09, 0.3), Vector3(0.55, 0.5 + (1.2 - cz) * 0.1 + 0.2, cz), Color(0.16, 0.12, 0.04))
			b.rotation.y = -0.6
		o["w"] = 1.7
		o["d"] = 2.0
		near_skip.append(n)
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
	elif kind == 6:
		var pi_: int = rng.randi_range(0, 5)
		o["pu"] = pi_
		var orb := add_sphere(n, 0.55, Vector3(0, 1.5, 0), PU_COL[pi_])
		orb.material_override = mat(PU_COL[pi_], 2.5)
		var ringp := MeshInstance3D.new()
		var tp := TorusMesh.new()
		tp.inner_radius = 0.75
		tp.outer_radius = 0.85
		ringp.mesh = tp
		ringp.material_override = mat(Color(1, 1, 1), 2.0)
		ringp.position = Vector3(0, 1.5, 0)
		n.add_child(ringp)
		spinners.append({"n": ringp, "axis": Vector3(1, 0, 0), "w": 3.0})
		o["w"] = 1.1
		o["d"] = 1.0
	elif kind == 7:
		add_box(n, Vector3(1.3, 1.3, 1.3), Vector3(0, 1.1, 0), Color(0.85, 0.6, 0.15)).material_override = mat(Color(0.85, 0.6, 0.15), 0.9)
		glow_box(n, Vector3(1.7, 0.14, 1.7), Vector3(0, 0.2, 0), Color(1.0, 0.8, 0.2))
		add_box(n, Vector3(0.5, 0.14, 0.14), Vector3(0, 1.1, 0.66), Color(1, 1, 1)).material_override = mat(Color(1, 1, 1), 2.0)
		add_box(n, Vector3(0.14, 0.5, 0.14), Vector3(0, 1.1, 0.66), Color(1, 1, 1)).material_override = mat(Color(1, 1, 1), 2.0)
		o["w"] = 1.0
		o["d"] = 1.0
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


func update_near_skip() -> void:
	if cam == null or near_skip.is_empty():
		return
	var cp: Vector3 = cam.global_position
	var bad := 0
	for m in near_skip:
		if not is_instance_valid(m):
			bad += 1
			continue
		(m as Node3D).visible = (m as Node3D).global_position.distance_to(cp) > 8.0
	if bad > 40:
		var live: Array = []
		for m in near_skip:
			if is_instance_valid(m):
				live.append(m)
		near_skip = live


func check_update() -> void:
	if autotest:
		return
	fb_request(VERSION_URL, {}, _on_version, HTTPClient.METHOD_GET, false)


func _on_version(code: int, body: String) -> void:
	if upd_shown or code != 200:
		return
	var d = JSON.parse_string(body)
	if typeof(d) != TYPE_DICTIONARY:
		return
	var c := int(d.get("code", 0))
	if c <= APP_CODE:
		return
	var v := str(d.get("version", ""))
	# one popup per version, not one per launch: the version we already told them about
	# is remembered on disk, so a user who closes it is not nagged every time they open the game
	var uc := ConfigFile.new()
	if uc.load("user://upd.cfg") == OK and v != "" and str(uc.get_value("u", "seen", "")) == v:
		return
	if v != "":
		uc.set_value("u", "seen", v)
		uc.save("user://upd.cfg")
	upd_shown = true
	show_update_popup(v, str(d.get("url", "")))


func show_update_popup(ver: String, url: String) -> void:
	var r := make_modal(ui_layer, "NEW VERSION", 820, 440)
	var box: Node = r[1]
	var l := Label.new()
	l.text = "Version %s is out.\nUpdate to get the new maps." % ver
	l.add_theme_font_size_override("font_size", 32)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(l)
	if url != "":
		var b := Button.new()
		b.text = "Get the update"
		b.custom_minimum_size = Vector2(0, 84)
		b.add_theme_font_size_override("font_size", 34)
		b.add_theme_stylebox_override("normal", glass_style(Color(1.0, 0.8, 0.2), Color(0.9, 0.5, 0.1, 0.95)))
		b.pressed.connect(func() -> void:
			OS.shell_open(url))
		box.add_child(b)
	open_modal(r[0])


func check_hits() -> void:
	var pz := player.position.z
	for o in obstacles:
		if o["used"] or not is_instance_valid(o["n"]):
			continue
		if int(o["k"]) == 1 and not o.get("near", false) and absf(float(o["z"]) - pz) < float(o["d"]) and py < 3.2:
			var ndu := absf(u - float(o["u"]))
			if ndu > float(o["w"]) + 0.4 and ndu < float(o["w"]) + 1.5:
				o["near"] = true
				near_count += 1
				call_out("CLOSE CALL!", 5, 3)
		if absf(float(o["z"]) - pz) > float(o["d"]) + 0.45:
			continue
		if absf(u - float(o["u"])) > float(o["w"]) + 0.4:
			continue
		var k: int = int(o["k"])
		if k == 0:
			if py > 1.3:
				continue
			o["used"] = true
			smash(o)
			smashed += 1
			add_combo(1)
			if smashed % 5 == 0:
				call_out("SMASH x%d!" % smashed, 5, 3)
			speed *= 0.96
			shake = maxf(shake, 0.5)
			play_sfx("smash")
			burst(Color(0.8, 0.6, 0.35))
			buzz(30)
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
			if pu["turbo"] > 0.0:
				o["used"] = true
				smash(o)
				smashed += 1
				add_combo(2)
				shake = maxf(shake, 0.5)
				play_sfx("smash")
				continue
			if try_shield():
				o["used"] = true
				smash(o)
				speed *= 0.85
				continue
			game_over("CRASH!")
			return
		elif k == 6:
			o["used"] = true
			o["n"].visible = false
			activate_pu(int(o["pu"]))
		elif k == 7:
			o["used"] = true
			smash(o)
			var roll2 := rng.randf()
			if roll2 < 0.45:
				activate_pu(rng.randi_range(0, 5))
				call_out("MYSTERY CRATE!", 2, 5)
			elif roll2 < 0.8:
				coins += 50
				call_out("CRATE: +50 COINS!", 2, 5)
				play_sfx("coin")
			else:
				add_pass_xp(40)
				call_out("CRATE: +40 PASS XP!", 2, 5)
				play_sfx("coin")
		elif k == 4:
			if py > 0.45 or god or pu["fly"] > 0.0:
				continue
			if try_shield():
				o["used"] = true
				vy = 9.0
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
			var cg := add_combo(1) * (2 if (mode_run == 4 or mode_run == 8) else 1)
			coins += cg
			if mode_run == 11:
				ta_time += 0.03
			burst(Color(1.0, 0.85, 0.2))
			fx_label("+%d" % cg, Color(1.0, 0.87, 0.25))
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


func crystal_spire(ch: Node3D, base: Vector3, h: float, r: float, tilt: float, shade: float) -> void:
	var col := Color(0.26 + shade, 0.22 + shade * 0.8, 0.52 + shade)
	var body := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r * 0.30
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 5
	cm.rings = 1
	body.mesh = cm
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.18
	m.metallic = 0.25
	body.material_override = m
	body.position = base + Vector3(0, h * 0.5, 0)
	body.rotation.z = tilt
	body.visibility_range_end = 170.0
	ch.add_child(body)
	var tipm := MeshInstance3D.new()
	var tc := CylinderMesh.new()
	tc.top_radius = 0.0
	tc.bottom_radius = r * 0.30
	tc.height = h * 0.22
	tc.radial_segments = 5
	tc.rings = 1
	tipm.mesh = tc
	tipm.material_override = mat(Color(0.72, 0.88, 1.0), 0.5)
	tipm.position = base + Vector3(-sin(tilt) * h, h + h * 0.11, 0)
	tipm.rotation.z = tilt
	tipm.visibility_range_end = 170.0
	ch.add_child(tipm)
	var glow := add_sphere(ch, r * 0.34, base + Vector3(-sin(tilt) * h * 1.3, h + h * 0.24, 0), Color(0.75, 0.95, 1.0))
	glow.material_override = mat(Color(0.75, 0.95, 1.0), 2.6)
	glow.visibility_range_end = 170.0
	var basec := add_cyl(ch, r * 1.12, r * 1.02, h * 0.10, base + Vector3(0, h * 0.05, 0), Color(0.14, 0.12, 0.24))
	basec.material_override = mat(Color(0.14, 0.12, 0.24), 0.0)


var prism_shd: Shader


func prism_shaft(ch: Node3D, base: Vector3, h: float, tilt: float, yaw: float) -> void:
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(1.6, h)
	q.mesh = qm
	var sh := ShaderMaterial.new()
	if prism_shd == null:
		prism_shd = Shader.new()
		prism_shd.code = """shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 tint : source_color = vec4(0.60, 0.95, 1.0, 1.0);
uniform float power = 0.20;
void fragment() {
	float x = abs(UV.x - 0.5) * 2.0;
	float edge = smoothstep(1.0, 0.1, x);
	float v = smoothstep(0.0, 0.85, UV.y);
	ALBEDO = tint.rgb;
	ALPHA = edge * v * power;
}
"""
	sh.shader = prism_shd
	q.material_override = sh
	q.position = base + Vector3(0, h * 0.5, 0)
	q.rotation.z = tilt
	q.rotation.y = yaw
	q.visibility_range_end = 100.0
	ch.add_child(q)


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
	elif zn == 8:
		# crystal shards and star pools: a night river under a starfield
		for i in range(4):
			var cz := z0 - 4.0 - float(i) * 10.0
			for sd in [-1.0, 1.0]:
				var cp := wpos(float(sd) * rng.randf_range(13.0, 20.0), cz, 0.0)
				var hh := rng.randf_range(6.0, 16.0)
				var shard := add_box(ch, Vector3(1.6, hh, 1.6), cp + Vector3(0, hh * 0.5, 0), Color(0.35, 0.75, 0.95), 0.6)
				shard.rotation.z = rng.randf_range(-0.22, 0.22)
				glow_box(ch, Vector3(0.4, hh * 0.7, 0.4), cp + Vector3(0, hh * 0.55, 0.9), Color(0.55, 1.0, 0.98))
		for i in range(3):
			var spz := z0 - 6.0 - float(i) * 12.0
			var spd := 1.0 if (i + idx) % 2 == 0 else -1.0
			var pool := add_cyl(ch, 2.4, 2.4, 0.16, wpos(spd * rng.randf_range(9.0, 12.0), spz, 0.08), Color(0.45, 0.95, 1.0))
			pool.material_override = mat(Color(0.45, 0.95, 1.0), 2.4)
		for i in range(6):
			var sz := z0 - rng.randf_range(0.0, 40.0)
			var star := add_box(ch, Vector3(0.5, 0.5, 0.5), Vector3(curve(sz) + rng.randf_range(-16.0, 16.0), hgt(sz) + rng.randf_range(8.0, 20.0), sz), Color(0.7, 0.95, 1.0), 2.5)
			drifters.append({"n": star, "x": star.position.x, "ph": rng.randf() * 6.0})
		# floating islands: the signature of this map, drifting outside the track at mixed heights
		if idx % 2 == 0:
			for i in range(2):
				var iz := z0 - 8.0 - float(i) * 18.0
				var isd := 1.0 if (i + idx) % 2 == 0 else -1.0
				var iy := rng.randf_range(16.0, 40.0)
				var ip := Vector3(curve(iz) + isd * rng.randf_range(26.0, 46.0), iy, iz)
				var island := add_cyl(ch, rng.randf_range(6.0, 10.0), 0.6, 2.2, ip, Color(0.10, 0.28, 0.34))
				var top := add_cyl(ch, 7.6, 7.0, 0.5, ip + Vector3(0, 1.2, 0), Color(0.30, 0.85, 0.80))
				top.material_override = mat(Color(0.30, 0.85, 0.80), 0.5)
				glow_box(ch, Vector3(0.6, 5.0, 0.6), ip + Vector3(0, 3.6, 0), Color(0.55, 1.0, 0.95))
				for k in range(3):
					var cq := add_box(ch, Vector3(1.0, rng.randf_range(2.0, 4.5), 1.0), ip + Vector3(rng.randf_range(-3.0, 3.0), 2.0, rng.randf_range(-3.0, 3.0)), Color(0.35, 0.75, 0.95), 0.8)
					cq.rotation.y = rng.randf_range(0.0, 3.0)
		# waterfalls: a bright sheet pouring into the river close to the track, so it reads in play
		if idx % 2 == 0:
			var wfz := player.position.z - 55.0
			var wfsd := 1.0 if (idx / 2) % 2 == 0 else -1.0
			var wfx := curve(wfz) + wfsd * 9.0
			var wfh := 24.0
			# the sheet itself, bright and wide enough to read from the track
			var sheet := add_box(ch, Vector3(8.0, wfh, 0.7), Vector3(wfx, wfh * 0.5 + 1.0, wfz), Color(0.62, 0.98, 1.0), 1.8)
			sheet.material_override = mat(Color(0.62, 0.98, 1.0), 1.6)
			# the cliff lip it pours over, so the fall has a source
			add_box(ch, Vector3(7.6, 3.0, 4.6), Vector3(wfx, wfh + 1.4, wfz - 2.0), Color(0.14, 0.38, 0.48))
			add_box(ch, Vector3(7.8, 0.6, 4.8), Vector3(wfx, wfh + 2.9, wfz - 2.0), Color(0.30, 0.80, 0.78))
			# splash pool and mist where it lands
			var pool2 := add_cyl(ch, 4.2, 4.2, 0.2, Vector3(wfx, 0.1, wfz + 1.4), Color(0.70, 1.0, 1.0))
			pool2.material_override = mat(Color(0.70, 1.0, 1.0), 1.8)
			for k in range(6):
				var mist := add_sphere(ch, rng.randf_range(1.0, 2.0), Vector3(wfx + rng.randf_range(-3.0, 3.0), 1.4 + float(k) * 0.7, wfz + 1.4 + rng.randf_range(-2.0, 2.0)), Color(0.85, 1.0, 1.0), Vector3(1.0, 0.45, 1.0))
				mist.material_override = mat(Color(0.85, 1.0, 1.0), 2.0)
		# crystal bridges: glowing translucent spans the player slides through
		if idx % 3 == 1:
			var bz := z0 - 16.0
			var bcx := curve(bz)
			var by := hgt(bz)
			var span := add_box(ch, Vector3(20.0, 0.7, 2.6), Vector3(bcx, by + 6.4, bz), Color(0.45, 0.95, 1.0), 1.8)
			span.material_override = mat(Color(0.45, 0.95, 1.0), 1.8)
			for sd2 in [-1.0, 1.0]:
				add_cyl(ch, 1.1, 0.5, 6.4, Vector3(bcx + float(sd2) * 9.2, by + 3.2, bz), Color(0.20, 0.55, 0.70))
				glow_box(ch, Vector3(0.5, 5.6, 0.5), Vector3(bcx + float(sd2) * 8.4, by + 3.0, bz), Color(0.55, 1.0, 0.95))
	elif zn == 9:
		# canopy overhead: layered rounded crowns, darker green, set further back
		for i in range(2):
			var cz := z0 - 8.0 - float(i) * 16.0
			for sd in [-1.0, 1.0]:
				var cxo := float(sd) * rng.randf_range(20.0, 28.0)
				var cy := hgt(cz) + rng.randf_range(15.0, 18.0)
				for q in range(3):
					var qr := rng.randf_range(2.6, 4.2)
					var qp := Vector3(curve(cz) + cxo + rng.randf_range(-3.5, 3.5), cy + rng.randf_range(-1.2, 1.8), cz + rng.randf_range(-3.5, 3.5))
					var crown := add_sphere(ch, qr, qp, Color(0.10, 0.26, 0.13), Vector3(1.0, 0.82, 1.0))
					crown.material_override = mat(Color(0.10, 0.26, 0.13), 0.0)
					crown.visibility_range_end = 150.0
				add_cyl(ch, 1.1, 0.9, 12.0, Vector3(curve(cz) + cxo, hgt(cz) + 6.0, cz), Color(0.17, 0.12, 0.08))
			# vines hanging down INTO the corridor: thin stem, flat oval leaves
			for k in range(2):
				var vx := rng.randf_range(-4.2, 4.2)
				var vz := cz + rng.randf_range(-5.0, 5.0)
				var vh := rng.randf_range(8.0, 11.0)
				var vtop := hgt(vz) + 15.0
				var stem := add_box(ch, Vector3(0.20, vh, 0.20), Vector3(curve(vz) + vx, vtop - vh * 0.5, vz), Color(0.19, 0.36, 0.17))
				stem.material_override = mat(Color(0.19, 0.36, 0.17), 0.0)
				stem.visibility_range_end = 90.0
				stem.visibility_range_begin = 7.0
				stem.rotation.z = rng.randf_range(-0.08, 0.08)
				for m in range(3):
					var lr := rng.randf_range(0.45, 0.78)
					var leaf := add_sphere(ch, lr, Vector3(curve(vz) + vx + rng.randf_range(-1.1, 1.1), vtop - vh * (0.10 + 0.10 * float(m)), vz + rng.randf_range(-1.0, 1.0)), Color(0.30, 0.74, 0.28), Vector3(1.0, 0.30, 0.72))
					leaf.material_override = mat(Color(0.30, 0.74, 0.28), 0.0)
					leaf.visibility_range_end = 90.0
					leaf.visibility_range_begin = 7.0
					leaf.rotation.y = rng.randf_range(0.0, 3.1)
					leaf.rotation.z = rng.randf_range(-0.35, 0.35)
		# river: grass banks either side, deeper water beyond, so the water reads as a body
		for sd in [-1.0, 1.0]:
			var shore := add_box(ch, Vector3(1.3, 0.10, CHUNK_LEN + 2.0), Vector3(curve(z0 - CHUNK_LEN * 0.5) + float(sd) * 8.6, hgt(z0 - CHUNK_LEN * 0.5) + 0.05, z0 - CHUNK_LEN * 0.5), Color(0.64, 0.68, 0.50))
			shore.material_override = mat(Color(0.64, 0.68, 0.50), 0.0)
			var deep := add_box(ch, Vector3(18.0, 0.4, CHUNK_LEN + 2.0), Vector3(curve(z0 - CHUNK_LEN * 0.5) + float(sd) * 30.0, hgt(z0 - CHUNK_LEN * 0.5) - 0.45, z0 - CHUNK_LEN * 0.5), Color(0.03, 0.15, 0.13))
			deep.material_override = mat(Color(0.03, 0.15, 0.13), 0.0)
		# rain: long slanted streaks across the corridor
		for i in range(4):
			var rz := z0 - rng.randf_range(0.0, CHUNK_LEN)
			var rx := curve(rz) + rng.randf_range(-11.0, 11.0)
			var rl := rng.randf_range(7.0, 12.0)
			var streak := add_box(ch, Vector3(0.16, rl, 0.16), Vector3(rx, hgt(rz) + rng.randf_range(6.0, 12.0), rz), Color(0.82, 0.92, 1.0), 0.0)
			var sm := mat(Color(0.82, 0.92, 1.0), 0.0)
			sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			sm.albedo_color = Color(0.82, 0.92, 1.0, 0.42)
			sm.emission_enabled = true
			sm.emission = Color(0.75, 0.88, 1.0)
			sm.emission_energy_multiplier = 0.22
			streak.material_override = sm
			streak.rotation.z = 0.26
			streak.rotation.x = 0.10
		# fireflies over the water, mixed sizes and heights
		for i in range(6):
			var fz := z0 - rng.randf_range(0.0, CHUNK_LEN)
			var fsd := 1.0 if i % 2 == 0 else -1.0
			var fly := add_sphere(ch, rng.randf_range(0.30, 0.55), Vector3(curve(fz) + fsd * rng.randf_range(3.0, 9.0), hgt(fz) + rng.randf_range(2.0, 7.0), fz), Color(0.95, 1.0, 0.60))
			fly.material_override = mat(Color(0.95, 1.0, 0.60), 1.5)
			fly.visibility_range_end = 70.0
			fly.visibility_range_begin = 8.0
			drifters.append({"n": fly, "x": fly.position.x, "ph": rng.randf() * 6.0})
	elif zn == 10:
		# giant faceted crystal spires: tapered body, cone tip, glowing point, darker base
		for i in range(1):
			var sz2 := z0 - 8.0 - float(i) * 16.0
			for sd in [-1.0, 1.0]:
				var hh := rng.randf_range(16.0, 32.0)
				var rr := rng.randf_range(1.3, 2.6)
				var px := curve(sz2) + float(sd) * rng.randf_range(17.0, 27.0)
				crystal_spire(ch, Vector3(px, hgt(sz2), sz2), hh, rr, rng.randf_range(-0.10, 0.10), rng.randf_range(0.0, 0.14))
		# crystal arch over the track
		if idx % 2 == 0:
			var az := z0 - 16.0
			var ax := curve(az)
			var ay := hgt(az)
			for sx in [-9.0, 9.0]:
				crystal_spire(ch, Vector3(ax + float(sx), ay, az), 8.0, 0.85, float(sx) * 0.004, 0.05)
			var span := add_box(ch, Vector3(19.0, 0.8, 1.2), Vector3(ax, ay + 9.2, az), Color(0.55, 0.85, 1.0))
			span.material_override = mat(Color(0.55, 0.85, 1.0), 1.8)
		# glowing geode clusters at the track edge, big enough to read at 500 m
		for i in range(1):
			var gz2 := z0 - 12.0 - float(i) * 18.0
			var gsd := 1.0 if idx % 2 == 0 else -1.0
			var gx := curve(gz2) + gsd * rng.randf_range(4.9, 6.1)
			var gbase := add_cyl(ch, 2.4, 2.0, 1.0, Vector3(gx, hgt(gz2) + 0.5, gz2), Color(0.16, 0.14, 0.28))
			gbase.material_override = mat(Color(0.16, 0.14, 0.28), 0.0)
			var gshade := [Color(0.80, 0.98, 1.0), Color(0.42, 0.86, 1.0), Color(0.62, 0.96, 0.96), Color(0.30, 0.74, 0.94)]
			var goff := [Vector3(-1.5, 0.0, 0.6), Vector3(1.4, 0.0, -0.5), Vector3(0.2, 0.0, 1.5), Vector3(-0.4, 0.0, -1.4)]
			for k in range(4):
				var gr := rng.randf_range(0.55, 0.95) * (1.0 if k > 0 else 1.15)
				var gp: Vector3 = goff[k]
				var gc: Color = gshade[k]
				var geo := add_sphere(ch, gr, Vector3(gx + gp.x, hgt(gz2) + 1.0 + gr + float(k) * 0.35, gz2 + gp.z), gc)
				geo.material_override = mat(gc, 2.1 - float(k) * 0.28)
				geo.visibility_range_end = 130.0
		# prism light shafts: thin additive cards, bright at the top and fading down
		for i in range(2):
			var lz := z0 - rng.randf_range(0.0, CHUNK_LEN)
			prism_shaft(ch, Vector3(curve(lz) + rng.randf_range(-7.0, 7.0), hgt(lz) + 2.0, lz), rng.randf_range(14.0, 24.0), rng.randf_range(-0.26, 0.26), rng.randf_range(0.0, PI))
	elif zn == 11:
		# OCEAN TITAN: storm sea. Titan in the water, wave walls, foam rings, rain, storm clouds.
		var tit_col := Color(0.27, 0.35, 0.41)
		if idx % 2 == 0:
			var tz := z0 - 58.0
			var tsd := 1.0 if int(idx / 2) % 2 == 0 else -1.0
			var tx := curve(tz) + tsd * rng.randf_range(11.5, 16.0)
			var ty := hgt(tz) - 10.0
			var torso := add_box(ch, Vector3(16.0, 32.0, 11.0), Vector3(tx, ty + 29.0, tz), tit_col)
			torso.material_override = mat(tit_col, 0.0)
			var shoulders := add_sphere(ch, 8.8, Vector3(tx, ty + 44.0, tz), tit_col, Vector3(1.45, 0.6, 0.92))
			shoulders.material_override = mat(tit_col, 0.0)
			var head := add_sphere(ch, 5.4, Vector3(tx, ty + 51.5, tz), tit_col)
			head.material_override = mat(tit_col, 0.0)
			for esd in [-1.0, 1.0]:
				var eye := add_sphere(ch, 1.1, Vector3(tx + float(esd) * 2.1, ty + 52.2, tz + 4.8), Color(0.45, 1.0, 1.0))
				eye.material_override = mat(Color(0.45, 1.0, 1.0), 4.5)
			var arm := add_box(ch, Vector3(4.4, 25.0, 4.4), Vector3(tx - tsd * 10.2, ty + 45.5, tz), tit_col)
			arm.material_override = mat(tit_col, 0.0)
			arm.rotation.z = tsd * 0.5
			var fist := add_sphere(ch, 3.1, Vector3(tx - tsd * 15.6, ty + 57.0, tz), tit_col)
			fist.material_override = mat(tit_col, 0.0)
			# storm backlight behind the titan so the silhouette reads
			var halo := add_sphere(ch, 12.0, Vector3(tx, ty + 34.0, tz - 8.0), Color(0.60, 0.85, 1.0), Vector3(1.5, 1.15, 0.5))
			var hm := mat(Color(0.60, 0.85, 1.0), 1.0)
			hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			hm.albedo_color = Color(0.60, 0.85, 1.0, 0.45)
			halo.material_override = hm
			halo.visibility_range_end = 360.0
			# teal rim light so the silhouette reads against the storm sky
			var rim := add_box(ch, Vector3(19.0, 0.9, 1.1), Vector3(tx, ty + 46.0, tz + 5.7), Color(0.40, 0.98, 1.0))
			rim.material_override = mat(Color(0.40, 0.98, 1.0), 3.2)
			var rim2 := add_box(ch, Vector3(10.0, 0.7, 0.9), Vector3(tx, ty + 55.5, tz + 4.2), Color(0.40, 0.98, 1.0))
			rim2.material_override = mat(Color(0.40, 0.98, 1.0), 2.6)
			rim2.visibility_range_end = 360.0
			for ck in range(2):
				var crack := add_box(ch, Vector3(0.7, rng.randf_range(6.0, 12.0), 0.5), Vector3(tx + rng.randf_range(-5.0, 5.0), ty + rng.randf_range(22.0, 34.0), tz + 6.1), Color(0.30, 0.90, 1.0))
				crack.material_override = mat(Color(0.30, 0.90, 1.0), 1.6)
			for w in range(3):
				var fl := rng.randf_range(8.0, 16.0)
				var fall := add_box(ch, Vector3(1.2, fl, 1.2), Vector3(tx + rng.randf_range(-6.0, 6.0), ty + 26.0, tz + 4.0), Color(0.55, 0.85, 0.95))
				var fm := mat(Color(0.55, 0.85, 0.95), 0.0)
				fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				fm.albedo_color = Color(0.55, 0.85, 0.95, 0.34)
				fall.material_override = fm
			# splash rings where the titan stands in the sea
			for sr in range(2):
				var ring := add_cyl(ch, 6.0 + float(sr) * 3.0, 5.6 + float(sr) * 3.0, 0.12, Vector3(tx, ty + 1.0, tz), Color(0.70, 0.95, 1.0))
				ring.material_override = mat(Color(0.70, 0.95, 1.0), 1.2)
			torso.visibility_range_end = 360.0
			shoulders.visibility_range_end = 360.0
			head.visibility_range_end = 360.0
			arm.visibility_range_end = 360.0
			fist.visibility_range_end = 360.0
		# wave walls at the track edge, foam crest on top
		for i in range(2):
			var wz2 := z0 - 6.0 - float(i) * 18.0
			var wsd := 1.0 if (i + idx) % 2 == 0 else -1.0
			var wx := curve(wz2) + wsd * rng.randf_range(9.6, 12.6)
			var wh := rng.randf_range(8.0, 12.0)
			var wcol := Color(0.11, 0.32, 0.42)
			# three stacked segments, each leaning further back: reads as a curling wave
			for seg in range(3):
				var sh := wh / 3.0
				var sy := hgt(wz2) + sh * (float(seg) + 0.5)
				var sx := wx - wsd * float(seg) * 0.9
				var sdepth := 11.0 - float(seg) * 2.2
				var segm := add_box(ch, Vector3(1.0 + float(seg) * 0.25, sh, sdepth), Vector3(sx, sy, wz2), wcol)
				segm.material_override = mat(wcol, 0.12)
				segm.rotation.z = wsd * (-0.10 - float(seg) * 0.13)
				segm.visibility_range_end = 170.0
			# foam crest curling over the top
			var crest := add_box(ch, Vector3(1.4, 0.8, 9.0), Vector3(wx - wsd * 2.4, hgt(wz2) + wh, wz2), Color(0.78, 0.95, 1.0))
			crest.material_override = mat(Color(0.78, 0.95, 1.0), 1.2)
			crest.rotation.z = wsd * -0.36
			crest.visibility_range_end = 170.0
			# foam streaks running down the face
			for fs in range(4):
				var stk := add_box(ch, Vector3(0.32, rng.randf_range(1.6, 3.6), 0.8), Vector3(wx - wsd * rng.randf_range(0.3, 1.6), hgt(wz2) + wh * rng.randf_range(0.30, 0.85), wz2 + rng.randf_range(-4.5, 4.5)), Color(0.85, 0.98, 1.0))
				stk.material_override = mat(Color(0.85, 0.98, 1.0), 1.8)
				stk.visibility_range_end = 130.0
			# foam ring on the water at the wave foot
			var foam := add_cyl(ch, 2.6, 2.2, 0.10, Vector3(wx + wsd * 1.4, hgt(wz2) + 0.06, wz2), Color(0.75, 0.95, 1.0))
			foam.material_override = mat(Color(0.75, 0.95, 1.0), 0.9)
			foam.visibility_range_end = 90.0
		# storm clouds overhead
		for i in range(2):
			var cz2 := z0 - rng.randf_range(0.0, CHUNK_LEN)
			var cl := add_sphere(ch, rng.randf_range(9.0, 14.0), Vector3(curve(cz2) + rng.randf_range(-26.0, 26.0), hgt(cz2) + rng.randf_range(30.0, 42.0), cz2), Color(0.09, 0.13, 0.18), Vector3(1.6, 0.5, 1.4))
			cl.material_override = mat(Color(0.09, 0.13, 0.18), 0.0)
			cl.visibility_range_end = 200.0
		# lightning bolts in the storm sky
		if idx % 3 == 0:
			var lz2 := z0 - 30.0
			var lsd := 1.0 if idx % 2 == 0 else -1.0
			var lx := curve(lz2) + lsd * rng.randf_range(26.0, 40.0)
			var ly := hgt(lz2) + rng.randf_range(26.0, 34.0)
			for lb in range(3):
				var bolt := add_box(ch, Vector3(0.5, rng.randf_range(7.0, 11.0), 0.5), Vector3(lx + float(lb) * lsd * 1.6, ly - float(lb) * 8.0, lz2), Color(0.85, 0.95, 1.0))
				bolt.material_override = mat(Color(0.85, 0.95, 1.0), 4.0)
				bolt.rotation.z = lsd * (0.18 if lb % 2 == 0 else -0.18)
				bolt.visibility_range_end = 260.0
		# rain streaks
		for i in range(3):
			var rz := z0 - rng.randf_range(0.0, CHUNK_LEN)
			var rx := curve(rz) + rng.randf_range(-11.0, 11.0)
			var rl := rng.randf_range(8.0, 13.0)
			var streak := add_box(ch, Vector3(0.16, rl, 0.16), Vector3(rx, hgt(rz) + rng.randf_range(7.0, 13.0), rz), Color(0.82, 0.92, 1.0))
			var sm2 := mat(Color(0.82, 0.92, 1.0), 0.0)
			sm2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			sm2.albedo_color = Color(0.82, 0.92, 1.0, 0.40)
			sm2.emission_enabled = true
			sm2.emission = Color(0.75, 0.88, 1.0)
			sm2.emission_energy_multiplier = 0.25
			streak.material_override = sm2
			streak.rotation.z = 0.24
			streak.rotation.x = 0.08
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


# ---------------------------------------------------------------- treasure hunt (mode 12)
func th_start() -> void:
	th_chests = 0
	th_t = 2.0
	th_short = 0
	th_br_next = 150.0
	for b in th_br:
		var bg = b["grp"]
		if bg != null and is_instance_valid(bg):
			bg.queue_free()
	th_br.clear()
	for c in th_nodes:
		var nd = c["n"]
		if nd != null and is_instance_valid(nd):
			nd.queue_free()
	th_nodes.clear()


func th_spawn() -> void:
	var z := player.position.z - 42.0
	var uu := clampf(u + rng.randf_range(-3.4, 3.4), -5.0, 5.0)
	var box := add_box(self, Vector3(1.3, 1.3, 1.3), wpos(uu, z, 1.3), Color(0.95, 0.72, 0.22), 1.6)
	var lid := add_box(self, Vector3(1.5, 0.25, 1.5), wpos(uu, z, 2.1), Color(1.0, 0.88, 0.45), 2.4)
	th_nodes.append({"n": box, "lid": lid, "u": uu, "z": z, "t": 0.0})


func th_branch_free() -> void:
	for b in th_br:
		var bg = b["grp"]
		if bg != null and is_instance_valid(bg):
			bg.queue_free()
	th_br.clear()


func th_spawn_branch() -> void:
	var side := 1.0 if rng.randf() < 0.5 else -1.0
	var z0 := player.position.z - 40.0
	# slide the fork along the track until both the mouth and the far end sit in the open
	var placed := false
	for k in range(14):
		var cand := player.position.z - 40.0 - float(k) * 10.0
		if not is_tunnel(idx_of(cand)) and not is_tunnel(idx_of(cand - 104.0)):
			z0 = cand
			placed = true
			break
	if not placed:
		return
	var grp := Node3D.new()
	add_child(grp)
	var lane := Color(0.30, 1.0, 0.50)
	var lip := Color(0.92, 1.0, 0.96)
	# the lane leaves the main track near the centre and slides out to the side, so the fork reads
	for i in range(18):
		var zz := z0 - float(i) * 6.0
		var ramp := clampf(float(i) / 5.0, 0.0, 1.0)
		var uu := side * lerpf(1.0, 5.9, ramp)
		var yaw := atan2(curve(zz - 1.0) - curve(zz + 1.0), 2.0) + side * (1.0 - ramp) * 0.42
		var tile := add_box(grp, Vector3(5.0, 0.22, 6.6), wpos(uu, zz, 0.14), lane, 1.1)
		tile.rotation.y = yaw
		for e in [-1.0, 1.0]:
			var edge := add_box(grp, Vector3(0.40, 0.40, 6.6), wpos(uu + float(e) * 2.6, zz, 0.26), lip, 1.8)
			edge.rotation.y = yaw
		if i % 2 == 0:
			var chev := add_box(grp, Vector3(1.7, 0.40, 1.7), wpos(uu, zz, 0.40), lip, 1.6)
			chev.rotation.y = yaw + PI * 0.25
	# big ground arrow at the mouth of the fork
	for k in range(4):
		var az := z0 + 6.0 - float(k) * 3.2
		var arrow := add_box(grp, Vector3(1.4, 0.30, 3.0), wpos(side * (0.6 + float(k) * 0.9), az, 0.30), lip, 1.8)
		arrow.rotation.y = side * 0.35
	# sign post with a green arrow head
	var post := add_cyl(grp, 0.40, 0.40, 7.4, wpos(side * 3.2, z0 + 8.0, 3.7), Color(1.0, 0.85, 0.20))
	post.material_override = mat(Color(1.0, 0.85, 0.20), 1.8)
	var shaft := add_box(grp, Vector3(3.4, 0.6, 0.30), wpos(side * 4.2, z0 + 8.0, 7.6), lane)
	shaft.material_override = mat(lane, 2.6)
	var head := add_box(grp, Vector3(1.2, 1.2, 0.30), wpos(side * 6.0, z0 + 8.0, 7.6), lane)
	head.rotation.z = PI * 0.25
	head.material_override = mat(lane, 2.6)
	for j in range(2):
		var cz := z0 - 26.0 - float(j) * 32.0
		var cu := side * 5.9
		var box := add_box(self, Vector3(1.3, 1.3, 1.3), wpos(cu, cz, 1.3), Color(0.95, 0.72, 0.22), 1.6)
		var lid := add_box(self, Vector3(1.5, 0.25, 1.5), wpos(cu, cz, 2.1), Color(1.0, 0.88, 0.45), 2.4)
		th_nodes.append({"n": box, "lid": lid, "u": cu, "z": cz, "t": 0.0})
	th_br.append({"grp": grp, "z0": z0, "z1": z0 - 104.0, "side": side, "done": false})


func th_branch_tick() -> void:
	if dist >= th_br_next:
		th_br_next += 240.0
		th_spawn_branch()
	# keep the fork lane clear: no obstacles on the branch side inside the fork window
	var keepo: Array = []
	for o in obstacles:
		var drop := false
		for b in th_br:
			if bool(b["done"]):
				continue
			var oz: float = float(o["z"])
			if oz <= float(b["z0"]) + 10.0 and oz >= float(b["z1"]) - 6.0 and float(o["u"]) * float(b["side"]) > 2.0:
				drop = true
				break
		if drop:
			if o.has("n") and is_instance_valid(o["n"]):
				o["n"].queue_free()
			continue
		keepo.append(o)
	obstacles = keepo
	var pz := player.position.z
	var keep: Array = []
	for b in th_br:
		if bool(b["done"]):
			continue
		if pz <= float(b["z1"]):
			b["done"] = true
			var on_branch: bool = (u * float(b["side"])) > 3.2
			if on_branch:
				th_short += 1
				dist += 35.0
				player.position.z -= 35.0
				coins += 40
				add_combo(4)
				boost_t = maxf(boost_t, 1.4)
				shake = maxf(shake, 0.4)
				burst(Color(0.4, 1.0, 0.6))
				fx_label("SHORTCUT +35 m", Color(0.45, 1.0, 0.6))
				call_out("SHORTCUT  +35 m  +40 coins", 9, 3)
				play_sfx("boost")
			var bg = b["grp"]
			if bg != null and is_instance_valid(bg):
				bg.queue_free()
			continue
		keep.append(b)
	th_br = keep


func th_tick(delta: float) -> void:
	th_branch_tick()
	th_t -= delta
	if th_t <= 0.0 and th_nodes.size() < 2:
		th_t = 8.0
		th_spawn()
	var pz := player.position.z
	var keep: Array = []
	for c in th_nodes:
		var nd = c["n"]
		if nd == null or not is_instance_valid(nd):
			continue
		c["t"] = float(c["t"]) + delta
		var lift := 1.3 + 0.15 * sin(float(c["t"]) * 3.0)
		nd.position = wpos(float(c["u"]), float(c["z"]), lift)
		var lid = c["lid"]
		if lid != null and is_instance_valid(lid):
			lid.position = wpos(float(c["u"]), float(c["z"]), lift + 0.8)
			lid.rotation.y += delta * 2.0
		var dz := absf(pz - float(c["z"]))
		var du := absf(u - float(c["u"]))
		if dz < 2.6 and du < 2.0:
			th_chests += 1
			var pay := 50 + 25 * th_chests
			coins += pay
			add_combo(3)
			boost_t = maxf(boost_t, 1.2)
			shake = maxf(shake, 0.35)
			burst(Color(1.0, 0.85, 0.3))
			fx_label("+%d" % pay, Color(1.0, 0.88, 0.3))
			call_out("CHEST %d/5  +%d" % [th_chests, pay], 8, 4)
			play_sfx("coin")
			if lid != null and is_instance_valid(lid):
				lid.queue_free()
			nd.queue_free()
			continue
		if dz > 90.0:
			if lid != null and is_instance_valid(lid):
				lid.queue_free()
			nd.queue_free()
			continue
		keep.append(c)
	th_nodes = keep


# ---------------------------------------------------------------- time attack depth (mode 11)
func ta_start() -> void:
	ta_cp_count = 0
	ta_gate_count = 0
	ta_next_cp = 200.0
	ta_next_gate = 80.0
	ta_medal = ""
	for c in ta_cp_nodes:
		var nd = c["n"]
		if nd != null and is_instance_valid(nd):
			nd.queue_free()
	ta_cp_nodes.clear()
	for c in ta_gate_nodes:
		var nd2 = c["n"]
		if nd2 != null and is_instance_valid(nd2):
			nd2.queue_free()
	ta_gate_nodes.clear()


func ta_spawn_checkpoint(z: float) -> void:
	var col := Color(1.0, 0.82, 0.25)
	var grp := Node3D.new()
	add_child(grp)
	for sd in [-1.0, 1.0]:
		var post := add_cyl(grp, 1.15, 1.15, 11.0, wpos(float(sd) * 8.4, z, 5.5), col)
		post.material_override = mat(col, 2.0)
		var cap := add_sphere(grp, 1.35, wpos(float(sd) * 8.4, z, 11.4), col)
		cap.material_override = mat(col, 3.0)
		var flag := add_box(grp, Vector3(2.6, 3.4, 0.35), wpos(float(sd) * 7.0, z, 9.2), Color(1.0, 0.45, 0.10), 2.0)
		flag.material_override = mat(Color(1.0, 0.45, 0.10), 2.0)
	var beam := add_box(grp, Vector3(19.2, 2.4, 1.8), wpos(0.0, z, 11.4), col, 2.4)
	beam.material_override = mat(col, 2.4)
	ta_cp_nodes.append({"n": grp, "z": z, "hit": false})


func ta_spawn_gate(z: float) -> void:
	var uu := rng.randf_range(-3.2, 3.2)
	var col := Color(0.25, 1.0, 0.80)
	var grp := Node3D.new()
	add_child(grp)
	for sd2 in [-1.0, 1.0]:
		var post := add_cyl(grp, 0.52, 0.52, 6.2, wpos(uu + float(sd2) * 2.6, z, 3.1), col)
		post.material_override = mat(col, 2.2)
		var knob := add_sphere(grp, 0.66, wpos(uu + float(sd2) * 2.6, z, 6.4), col)
		knob.material_override = mat(col, 2.8)
	var bar := add_box(grp, Vector3(6.2, 0.55, 0.55), wpos(uu, z, 6.4), col)
	bar.material_override = mat(col, 2.8)
	var pad := add_box(grp, Vector3(5.0, 0.20, 5.0), wpos(uu, z, 0.10), col)
	pad.material_override = mat(col, 1.4)
	ta_gate_nodes.append({"n": grp, "z": z, "u": uu, "hit": false})


func ta_tick(delta: float) -> void:
	if dist >= ta_next_cp:
		ta_next_cp += 200.0
		ta_spawn_checkpoint(player.position.z - 58.0)
	if dist >= ta_next_gate:
		ta_next_gate += 80.0
		ta_spawn_gate(player.position.z - 55.0)
	ta_medal = "GOLD" if dist >= 800.0 else ("SILVER" if dist >= 550.0 else ("BRONZE" if dist >= 300.0 else ""))
	var pz := player.position.z
	var keep: Array = []
	for c in ta_cp_nodes:
		var nd = c["n"]
		if nd == null or not is_instance_valid(nd):
			continue
		if not bool(c["hit"]) and pz <= float(c["z"]):
			c["hit"] = true
			ta_cp_count += 1
			ta_time += 1.5
			call_out("CHECKPOINT  +1.5 s", 9, 3)
			play_sfx("coin", -3.0)
			burst(Color(1.0, 0.85, 0.3))
		if pz < float(c["z"]) - 60.0:
			nd.queue_free()
			continue
		keep.append(c)
	ta_cp_nodes = keep
	keep = []
	for c2 in ta_gate_nodes:
		var nd2 = c2["n"]
		if nd2 == null or not is_instance_valid(nd2):
			continue
		if not bool(c2["hit"]) and pz <= float(c2["z"]):
			c2["hit"] = true
			if absf(u - float(c2["u"])) < 2.2:
				ta_gate_count += 1
				ta_time += 1.0
				boost_t = maxf(boost_t, 0.9)
				call_out("SPEED GATE  +1 s", 9, 3)
				play_sfx("boost", -4.0)
				burst(Color(0.3, 1.0, 0.85))
		if pz < float(c2["z"]) - 60.0:
			nd2.queue_free()
			continue
		keep.append(c2)
	ta_gate_nodes = keep


# ---------------------------------------------------------------- boss rush (mode 10)
func clear_boss_cores() -> void:
	for c in boss_cores:
		var nd = c["n"]
		if nd != null and is_instance_valid(nd):
			nd.queue_free()
	boss_cores.clear()


func boss_start() -> void:
	boss_hp = 100
	boss_core_t = 0.6
	boss_atk_t = 3.0
	clear_boss_cores()
	if boss_node == null or not is_instance_valid(boss_node):
		boss_node = Node3D.new()
		add_child(boss_node)
		add_sphere(boss_node, 3.4, Vector3.ZERO, Color(0.34, 0.24, 0.5))
		add_sphere(boss_node, 0.55, Vector3(-1.25, 0.7, -2.7), Color(1.0, 0.4, 0.2)).material_override = mat(Color(1.0, 0.4, 0.2), 3.0)
		add_sphere(boss_node, 0.55, Vector3(1.25, 0.7, -2.7), Color(1.0, 0.4, 0.2)).material_override = mat(Color(1.0, 0.4, 0.2), 3.0)
		add_sphere(boss_node, 1.5, Vector3(0, -2.6, -1.2), Color(0.18, 0.12, 0.28))
	boss_node.visible = true
	boss_bar_show()


func boss_bar_show() -> void:
	if boss_bar == null:
		boss_bar = ProgressBar.new()
		boss_bar.max_value = 100
		boss_bar.show_percentage = false
		boss_bar.add_theme_stylebox_override("background", uk_bar_bg())
		boss_bar.add_theme_stylebox_override("fill", uk_bar_fill(UK_MAGENTA))
		boss_bar.anchor_left = 0.5
		boss_bar.anchor_right = 0.5
		boss_bar.offset_left = -190.0
		boss_bar.offset_right = 190.0
		boss_bar.offset_top = 150.0
		boss_bar.offset_bottom = 178.0
		if ui_layer != null:
			ui_layer.add_child(boss_bar)
	boss_bar.visible = true
	boss_bar.value = boss_hp


func boss_follow() -> void:
	if boss_node == null or not is_instance_valid(boss_node):
		return
	var ahead := 30.0 + minf(12.0, mode_t * 0.25)
	boss_node.position = wpos(clampf(u * 0.45, -3.0, 3.0), player.position.z - ahead, 12.5)
	boss_node.rotation.y = 0.0


func spawn_boss_core(lim: float) -> void:
	var z := player.position.z - 26.0
	var uu := clampf(u + rng.randf_range(-1.2, 1.2), -lim, lim)
	var core := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.72
	sm.height = 1.44
	core.mesh = sm
	core.material_override = mat(Color(1.0, 0.35, 0.55), 3.2)
	core.position = wpos(uu, z, 1.5)
	add_child(core)
	boss_cores.append({"n": core, "u": uu, "z": z, "t": 0.0})


func update_boss_cores(delta: float) -> void:
	var pz := player.position.z
	var keep: Array = []
	for c in boss_cores:
		var nd = c["n"]
		if nd == null or not is_instance_valid(nd):
			continue
		c["t"] = float(c["t"]) + delta
		nd.rotation.y += delta * 3.0
		if absf(u - float(c["u"])) < 5.0:
			c["u"] = move_toward(float(c["u"]), u, delta * 6.0)
		nd.position = wpos(float(c["u"]), float(c["z"]), 1.5 + 0.25 * sin(float(c["t"]) * 4.0))
		var dz := absf(pz - float(c["z"]))
		var du := absf(u - float(c["u"]))
		if dz < 3.2 and du < 3.0:
			boss_hp = maxi(0, boss_hp - 4)
			coins += 25
			smashed += 1
			add_combo(2)
			play_sfx("coin")
			call_out("CORE HIT!  -4", 8, 4)
			nd.queue_free()
			continue
		if dz > 70.0:
			nd.queue_free()
			continue
		keep.append(c)
	boss_cores = keep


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
	# land the strike where the player will be when the 1.4 s telegraph runs out, not far ahead of it
	var z := player.position.z - speed * 1.4
	var uu := clampf(u + rng.randf_range(-1.0, 1.0), -lim, lim)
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
				if dx >= 2.0 and dx < 3.4 and dz < 3.5 and py < ymax and state == 1:
					call_out("METEOR DODGE!", 8, 4)
				if dx < 2.0 and dz < 2.3 and py < ymax and boost_t <= 0.0 and not god and pu["fly"] <= 0.0:
					if try_shield():
						st["hit"] = true
					else:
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
	var lanes := [-4.0, 4.0, -2.0, 2.0, 0.0, -5.2, 5.2]
	var li := 0
	for rp in rt_players:
		var rn := bot_rig(clampi(int(rp["skin"]), 0, SKINS.size() - 1))
		add_child(rn)
		var pn := str(rp["name"])
		if pn == "Player" or pn == "":
			pn = "Player %d" % int(rp["id"])
		bots.append({"n": rn, "name": pn, "nid": int(rp["id"]), "lane": lanes[li % lanes.size()], "u": lanes[li % lanes.size()], "tu": lanes[li % lanes.size()], "tgt": 0.0, "dist": 0.0, "sp": 0.0, "skill": 1.0, "ph": 0.0, "t": 0.0, "surge": 0.0, "ahead": false, "left": false})
		li += 1
	if rt_bots:
		for i in range(3):
			var n := bot_rig(rng.randi_range(0, 5))
			add_child(n)
			bots.append({"n": n, "name": "Bot %d" % (i + 1), "lane": lanes[i], "u": lanes[i], "dist": 0.0, "sp": 20.0, "skill": 0.93 + rng.randf() * 0.07, "ph": rng.randf() * 6.0, "t": 0.0, "surge": 0.0, "ahead": false})
	if rt_players.size() > 0:
		hud_mode.text = "Online race: %d players" % (rt_players.size() + 1)
	elif rt_bots:
		hud_mode.text = "Race vs bots (no players online)"
	else:
		hud_mode.text = "Time Trial"
	rt_match = rt_players.size() > 0
	rt_key = ""


func update_bots(delta: float) -> void:
	if rt_match and net_state == 2:
		rt_send_t -= delta
		if rt_send_t <= 0.0:
			rt_send_t = 0.1
			ws.send_text(JSON.stringify({"t": "rpos", "d": snappedf(dist, 0.1), "u": snappedf(u, 0.01)}))
	var base: float = (24.0 + minf(dist * 0.004, 16.0)) * PM[preset]
	var rank := 1
	var slip := false
	for b in bots:
		b["t"] += delta
		var bu: float = 0.0
		if b.has("nid"):
			b["dist"] = lerpf(float(b["dist"]), float(b["tgt"]), minf(1.0, delta * 8.0))
			bu = clampf(lerpf(float(b["u"]), float(b["tu"]), minf(1.0, delta * 8.0)), -6.0, 6.0)
		else:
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
			bu = clampf(float(b["lane"]) + sin(float(b["t"]) * 0.8 + float(b["ph"])) * 1.5, -6.0, 6.0)
		var bz: float = race_z0 - float(b["dist"])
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
	hud_mode.text = "Place %d/%d   %d m to go" % [rank, bots.size() + 1, maxi(0, int(RACE_LEN - dist))]
	if dist >= RACE_LEN:
		if rt_match and net_state == 2:
			ws.send_text(JSON.stringify({"t": "rpos", "d": RACE_LEN + 5.0, "u": u}))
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
		if bots.size() == 0:
			bonus = 10
			mode_score = 0
			var tt := ConfigFile.new()
			tt.load("user://tt.cfg")
			var prev := float(tt.get_value("t", "best", 0.0))
			var tnote := "Time %.1f s" % run_time
			if prev <= 0.0 or run_time < prev:
				tt.set_value("t", "best", run_time)
				tt.save("user://tt.cfg")
				tnote += "  (new personal best!)"
			else:
				tnote += "  (best %.1f s)" % prev
			game_over("TIME TRIAL FINISHED", bonus, tnote + "\n")
		else:
			if place == 1:
				mode_score = int(best_mode[1]) + 1
			else:
				mode_score = 0
			game_over("RACE FINISHED: place %d of %d" % [place, bots.size() + 1], bonus, "Podium: " + lines + "\n")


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
	var safe_edge := MeshInstance3D.new()
	var setr := TorusMesh.new()
	setr.inner_radius = 13.8
	setr.outer_radius = 14.3
	setr.rings = 48
	setr.ring_segments = 6
	safe_edge.mesh = setr
	safe_edge.material_override = mat(Color(0.75, 1.0, 1.0), 2.4)
	safe_edge.position = Vector3(0, 0.09, 0)
	arena_safe.add_child(safe_edge)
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
	a_ent.append({"p": Vector2(0, 7.0), "v": Vector2.ZERO, "alive": true, "n": player, "out_t": 0.0, "fall": 0.0, "dash_t": 0.0, "cd": 0.0, "stun": 0.0, "mass": 1.6, "name": "You", "you": true})
	for i in range(5):
		var ang := TAU * float(i + 1) / 6.0
		var n := bot_rig(rng.randi_range(0, 5))
		arena.add_child(n)
		a_ent.append({"p": Vector2(sin(ang), cos(ang)) * 7.0, "v": Vector2.ZERO, "alive": true, "n": n, "out_t": 0.0, "fall": 0.0, "dash_t": 0.0, "cd": rng.randf_range(0.5, 3.0), "stun": 0.0, "mass": 1.0, "name": pick_name(used), "you": false})
	rig.rotation = Vector3.ZERO
	rig.position = Vector3.ZERO
	rig.scale = Vector3.ONE
	fx.emitting = false
	boost_fx.emitting = false
	update_arena_visuals(0.0)
	update_camera(1.0)
	hud_dist.text = "ARENA"
	hud_mode.text = "Room %s (%d bot rivals)" % [mode_room, race_slots]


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
		if float(e["stun"]) > 0.0:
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
		e["stun"] = maxf(0.0, float(e["stun"]) - delta)
		if not e["alive"]:
			e["fall"] = float(e["fall"]) + delta
			continue
		alive += 1
		var v: Vector2 = e["v"]
		if float(e["stun"]) > 0.0:
			v = v.limit_length(10.0 / float(e["mass"]))
		else:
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
				var pb := (6.0 + (16.0 if float(a["dash_t"]) > 0.0 else 0.0)) / float(b["mass"])
				var pa := (6.0 + (16.0 if float(b["dash_t"]) > 0.0 else 0.0)) / float(a["mass"])
				b["v"] = (b["v"] as Vector2) + nrm * pb
				a["v"] = (a["v"] as Vector2) - nrm * pa
				if float(a["dash_t"]) > 0.0:
					b["stun"] = maxf(float(b["stun"]), 0.5)
				if float(b["dash_t"]) > 0.0:
					a["stun"] = maxf(float(a["stun"]), 0.5)
				if hit_cd <= 0.0 and (a["you"] or b["you"]):
					hit_cd = 0.2
					shake = maxf(shake, 0.45)
					play_sfx("smash", -4.0)
					buzz(30)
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
	var pr_now: float = (pe["p"] as Vector2).length()
	if pe["alive"] and pr_now > arena_r:
		hud_banner.text = "OUTSIDE ZONE!"
		hud_banner.add_theme_font_size_override("font_size", 40)
		banner_t = 1.0
	elif pe["alive"] and float(pe["out_t"]) > 0.0:
		hud_banner.text = "OUTSIDE ZONE"
		hud_banner.add_theme_font_size_override("font_size", 24)
		banner_t = 0.34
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


# ---------------------------------------------------------------- open world social
func build_open_world() -> void:
	ow = Node3D.new()
	ow.position = OW
	add_child(ow)
	var g := add_cyl(ow, 60.0, 64.0, 2.0, Vector3(0, -1.0, 0), Color(0.32, 0.62, 0.32))
	g.material_override = mat(Color(0.32, 0.62, 0.32))
	var w := MeshInstance3D.new()
	var wm := CylinderMesh.new()
	wm.top_radius = 220.0
	wm.bottom_radius = 220.0
	wm.height = 0.5
	wm.radial_segments = 48
	w.mesh = wm
	w.material_override = water_mat()
	w.position = Vector3(0, -1.4, 0)
	ow.add_child(w)
	var sand := add_cyl(ow, 22.0, 24.0, 0.3, Vector3(0, 0.05, 42), Color(0.92, 0.82, 0.55))
	sand.material_override = mat(Color(0.92, 0.82, 0.55))
	for i in range(6):
		add_box(ow, Vector3(2.4, 0.25, 6.0), Vector3(-14 + i * 5.6, 0.2, 28), Color(0.55, 0.38, 0.24))
	for i in range(4):
		var a := -0.5 + i * 0.7
		var up := Vector3(sin(a) * 14.0, 0, 40 + cos(a) * 6.0)
		add_cyl(ow, 0.09, 0.09, 3.2, up + Vector3(0, 1.6, 0), Color(0.9, 0.9, 0.9))
		var uc: Color = [Color(1.0, 0.4, 0.4), Color(0.4, 0.8, 1.0), Color(1.0, 0.9, 0.3), Color(0.5, 1.0, 0.5)][i]
		add_cyl(ow, 0.05, 2.2, 1.2, up + Vector3(0, 3.6, 0), uc).material_override = mat(uc, 0.35)
	var cp := add_cyl(ow, 15.0, 15.0, 0.5, Vector3(0, 0.2, -40), Color(0.14, 0.1, 0.24))
	cp.material_override = mat(Color(0.14, 0.1, 0.24), 0.25)
	add_cyl(ow, 0.1, 0.1, 7.0, Vector3(0, 4.0, -40), Color(0.3, 0.3, 0.35))
	ow_disco = add_sphere(ow, 1.4, Vector3(0, 8.0, -40), Color(0.9, 0.95, 1.0))
	ow_disco.material_override = mat(Color(0.9, 0.95, 1.0), 2.2)
	for i in range(6):
		var a2 := TAU * float(i) / 6.0
		var lp2 := Vector3(sin(a2) * 13.0, 0, -40 + cos(a2) * 13.0)
		add_cyl(ow, 0.12, 0.12, 4.6, lp2 + Vector3(0, 2.3, 0), Color(0.2, 0.2, 0.28))
		var lc := Color.from_hsv(float(i) / 6.0, 0.85, 1.0)
		var lb2 := add_sphere(ow, 0.5, lp2 + Vector3(0, 5.0, 0), lc)
		lb2.material_override = mat(lc, 1.8)
		ow_lights.append({"n": lb2, "ph": float(i)})
	add_box(ow, Vector3(10.0, 5.0, 8.0), Vector3(-40, 2.5, 0), Color(0.75, 0.5, 0.2))
	add_box(ow, Vector3(11.0, 1.0, 9.0), Vector3(-40, 5.4, 0), Color(0.85, 0.3, 0.2))
	add_box(ow, Vector3(2.2, 1.8, 1.0), Vector3(-36, 1.0, -2), Color(0.9, 0.7, 0.3))
	add_box(ow, Vector3(1.6, 1.4, 1.0), Vector3(-36.5, 1.0, 1.5), Color(0.8, 0.6, 0.25))
	var tr2 := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 8.6
	tm.outer_radius = 9.2
	tm.rings = 40
	tm.ring_segments = 6
	tr2.mesh = tm
	tr2.material_override = mat(Color(0.4, 0.7, 1.0), 1.5)
	tr2.position = Vector3(40, 0.15, 0)
	ow.add_child(tr2)
	for i in range(3):
		var a3 := TAU * float(i) / 3.0 + 0.5
		var pp2 := Vector3(sin(a3) * 24.0, 0.12, cos(a3) * 24.0)
		add_box(ow, Vector3(3.0, 0.2, 3.0), pp2, Color(1.0, 0.55, 0.1)).material_override = mat(Color(1.0, 0.55, 0.1), 1.4)
		ow_pads.append(pp2)
	for i in range(3):
		var a4 := TAU * float(i) / 3.0 + 1.6
		var tp2 := Vector3(sin(a4) * 30.0, 0.3, cos(a4) * 30.0)
		add_cyl(ow, 2.0, 2.2, 0.6, tp2, Color(0.3, 0.9, 1.0)).material_override = mat(Color(0.3, 0.9, 1.0), 1.0)
		ow_tramps.append(tp2)
	add_cyl(ow, 0.12, 0.12, 3.4, Vector3(-24, 1.7, 26), Color(0.8, 0.8, 0.85))
	add_box(ow, Vector3(3.2, 1.6, 0.2), Vector3(-24, 3.8, 26), Color(1.0, 0.6, 0.8)).material_override = mat(Color(1.0, 0.6, 0.8), 0.8)
	for i in range(8):
		var a5 := TAU * float(i) / 8.0 + 0.25
		var tp3 := Vector3(sin(a5) * 50.0, 0, cos(a5) * 50.0)
		if tp3.z > 30.0:
			tp3.z -= 12.0
		make_sakura(ow, tp3)
	for z in OW_ZONES:
		var lb3 := Label3D.new()
		lb3.text = z[0]
		lb3.font_size = 96
		lb3.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lb3.outline_size = 16
		lb3.position = z[1] + Vector3(0, 7.5, 0)
		ow.add_child(lb3)


func ow_cleanup() -> void:
	if ow == null:
		return
	for b in ow_bots:
		if is_instance_valid(b["n"]):
			b["n"].queue_free()
	ow_bots.clear()
	for pb in ow_tag["bots"]:
		if is_instance_valid(pb["n"]):
			pb["n"].queue_free()
	ow_tag = {"active": false, "t": 0.0, "tags": 0, "bots": []}
	if is_instance_valid(ow_job["marker"]):
		ow_job["marker"].queue_free()
	ow_job = {"active": false, "target": Vector3.ZERO, "name": "", "t": 0.0, "marker": null, "reward": 0}


func setup_ow() -> void:
	if ow == null:
		build_open_world()
	ow_cleanup()
	ow_earned = 0
	ow_zone = ""
	ow_in = Vector2.ZERO
	ow_boost_t = 0.0
	ow_photo_done = false
	rig.rotation = Vector3.ZERO
	rig.position = Vector3.ZERO
	rig.scale = Vector3.ONE
	player.rotation = Vector3.ZERO
	player.position = OW + Vector3(0, 0.2, 10)
	fx.emitting = false
	boost_fx.emitting = false
	var used: Array = []
	used.append("You")
	for i in range(6):
		var n := bot_rig(rng.randi_range(0, 5))
		ow.add_child(n)
		var home := Vector3(sin(TAU * i / 6.0) * 20.0, 0.2, cos(TAU * i / 6.0) * 20.0)
		n.position = home
		var nl := Label3D.new()
		nl.text = pick_name(used)
		nl.font_size = 48
		nl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		nl.outline_size = 10
		nl.position = Vector3(0, 2.1, 0)
		n.add_child(nl)
		ow_bots.append({"n": n, "home": home, "tgt": Vector2(home.x, home.z), "t": rng.randf_range(1.0, 4.0), "spd": rng.randf_range(3.0, 5.0), "ph": rng.randf() * 6.0})
	hud_dist.text = "SOCIAL"
	hud_speed.text = ""
	hud_mode.text = "Open World Social"
	update_camera(1.0)
	toast("Welcome to SOCIAL ISLAND! Explore the zones.")


func ow_tag_end(win: bool) -> void:
	for pb in ow_tag["bots"]:
		if is_instance_valid(pb["n"]):
			pb["n"].queue_free()
	ow_tag = {"active": false, "t": 0.0, "tags": 0, "bots": []}
	if win:
		ow_earned += 150
		add_pass_xp(40)
		call_out("ESCAPED! +150", 2, 40)
		play_sfx("coin")
	else:
		ow_earned += 40
		add_pass_xp(10)
		call_out("BUSTED! +40", 1, 10)
		play_sfx("crash", -2.0)


func update_ow(delta: float) -> void:
	mode_t += delta
	shake = maxf(0.0, shake - delta * 1.8)
	hit_cd = maxf(0.0, hit_cd - delta)
	dash_e = minf(1.0, dash_e + 0.12 * delta)
	ow_boost_t = maxf(0.0, ow_boost_t - delta)
	var inp := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		inp.x -= 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		inp.x += 1.0
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		inp.y -= 1.0
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		inp.y += 1.0
	inp += ow_in
	ow_in = ow_in.lerp(Vector2.ZERO, minf(1.0, delta * 6.0))
	var lp := Vector2(player.position.x - OW.x, player.position.z - OW.z)
	var sp := 9.0 + (7.0 if ow_boost_t > 0.0 else 0.0)
	if inp.length() > 1.0:
		inp = inp.normalized()
	lp += inp * sp * delta
	if lp.length() > 56.0:
		lp = lp.normalized() * 56.0
	player.position.x = OW.x + lp.x
	player.position.z = OW.z + lp.y
	speed = sp * inp.length()
	if inp.length() > 0.1:
		rig.rotation.y = lerpf(rig.rotation.y, atan2(inp.x, inp.y), minf(1.0, delta * 8.0))
	rig.position.y = sin(run_time * 9.0) * 0.04 if py < 0.05 and inp.length() > 0.1 else 0.0
	var was_air := py > 0.05
	vy -= GRAVITY * delta
	py += vy * delta
	if py <= 0.0:
		if was_air and vy < -9.0:
			shake = maxf(shake, 0.3)
			play_sfx("land", -4.0)
		py = 0.0
		vy = 0.0
	player.position.y = OW.y + py
	for tp2 in ow_tramps:
		if lp.distance_to(Vector2(tp2.x, tp2.z)) < 2.2 and py <= 0.2:
			vy = 17.0
			py = 0.25
			play_sfx("boost", -5.0)
			shake = maxf(shake, 0.2)
			call_out("BOING!", 3, 0)
	for pp2 in ow_pads:
		if lp.distance_to(Vector2(pp2.x, pp2.z)) < 2.0 and ow_boost_t <= 0.0:
			ow_boost_t = 1.2
			play_sfx("boost", -4.0)
			burst(PU_COL[0])
	var zn := ""
	for z in OW_ZONES:
		if lp.distance_to(Vector2(z[1].x, z[1].z)) < float(z[2]):
			zn = z[0]
	if zn != ow_zone:
		ow_zone = zn
		if zn != "":
			hud_banner.text = zn
			banner_t = 2.2
			if zn == "THE CLUB":
				play_emote(1)
			elif zn == "PHOTO POINT" and not ow_photo_done:
				ow_photo_done = true
				ow_earned += 15
				add_pass_xp(5)
				call_out("PHOTO SPOT! +15", 2, 5)
				play_sfx("ui")
	for i in range(ow_lights.size()):
		var li: Dictionary = ow_lights[i]
		if is_instance_valid(li["n"]):
			var m2: StandardMaterial3D = li["n"].material_override
			var c := Color.from_hsv(fmod(run_time * 0.35 + float(li["ph"]) * 0.17, 1.0), 0.85, 1.0)
			m2.albedo_color = c
			m2.emission = c
	if ow_disco:
		ow_disco.rotation.y += delta * 1.2
	for b in ow_bots:
		var n: Node3D = b["n"]
		if not is_instance_valid(n):
			continue
		var bp := Vector2(n.position.x, n.position.z)
		var bt: Vector2 = b["tgt"]
		b["t"] = float(b["t"]) - delta
		var dd := Vector2(bt.x - bp.x, bt.y - bp.y)
		if dd.length() < 1.0 or float(b["t"]) <= 0.0:
			b["t"] = rng.randf_range(2.0, 6.0)
			if rng.randf() < 0.4:
				b["tgt"] = Vector2(sin(rng.randf() * TAU) * 12.0, -40 + cos(rng.randf() * TAU) * 12.0)
			else:
				b["tgt"] = Vector2(sin(rng.randf() * TAU) * 34.0, cos(rng.randf() * TAU) * 34.0)
		else:
			bp += dd.normalized() * float(b["spd"]) * delta
			n.position.x = bp.x
			n.position.z = bp.y
			n.rotation.y = atan2(dd.x, dd.y)
		if Vector2(n.position.x, n.position.z).distance_to(Vector2(0, -40)) < 14.0:
			n.position.y = 0.2 + absf(sin(run_time * 6.0 + float(b["ph"]))) * 0.5
		else:
			n.position.y = 0.2
	if ow_job["active"]:
		ow_job["t"] = float(ow_job["t"]) - delta
		hud_mode.text = "DELIVER to %s  %ds  (earned %d)" % [ow_job["name"], int(maxf(0.0, float(ow_job["t"]))), ow_earned]
		if lp.distance_to(Vector2(ow_job["target"].x, ow_job["target"].z)) < 4.0:
			var rw: int = ow_job["reward"]
			ow_earned += rw
			add_pass_xp(25)
			call_out("DELIVERED! +%d" % rw, 2, 25)
			play_sfx("coin")
			if is_instance_valid(ow_job["marker"]):
				ow_job["marker"].queue_free()
			ow_job = {"active": false, "target": Vector3.ZERO, "name": "", "t": 0.0, "marker": null, "reward": 0}
		elif float(ow_job["t"]) <= 0.0:
			toast("Delivery timed out. Grab another at the HUB!")
			if is_instance_valid(ow_job["marker"]):
				ow_job["marker"].queue_free()
			ow_job = {"active": false, "target": Vector3.ZERO, "name": "", "t": 0.0, "marker": null, "reward": 0}
	elif not ow_tag["active"] and lp.distance_to(Vector2(-40, 0)) < 8.0:
		var spots := [["THE CLUB", Vector3(0, 0, -40)], ["THE BEACH", Vector3(0, 0, 40)], ["PHOTO POINT", Vector3(-24, 0, 26)], ["TAG ARENA", Vector3(40, 0, 0)]]
		var pick: Array = spots[rng.randi_range(0, spots.size() - 1)]
		ow_job["active"] = true
		ow_job["target"] = pick[1]
		ow_job["name"] = pick[0]
		ow_job["t"] = 60.0
		ow_job["reward"] = 40 + int(lp.distance_to(Vector2(pick[1].x, pick[1].z)) / 3.0)
		var mk := add_cyl(ow, 1.2, 1.2, 30.0, pick[1] + Vector3(0, 15, 0), Color(1.0, 0.85, 0.2))
		mk.material_override = mat(Color(1.0, 0.85, 0.2), 1.6)
		ow_job["marker"] = mk
		toast("Package picked up! Deliver to %s" % pick[0])
		play_sfx("ui")
	if ow_tag["active"]:
		ow_tag["t"] = float(ow_tag["t"]) - delta
		hud_mode.text = "CHOR RUN! survive %ds  tags %d/3  (earned %d)" % [int(maxf(0.0, float(ow_tag["t"]))), int(ow_tag["tags"]), ow_earned]
		for pb2 in ow_tag["bots"]:
			var pn: Node3D = pb2["n"]
			if not is_instance_valid(pn):
				continue
			var to := Vector2(player.position.x - pn.position.x, player.position.z - pn.position.z)
			if to.length() > 0.01:
				pn.position.x += to.normalized().x * 8.4 * delta
				pn.position.z += to.normalized().y * 8.4 * delta
				pn.rotation.y = atan2(to.x, to.y)
			if to.length() < 1.7 and hit_cd <= 0.0:
				hit_cd = 1.5
				ow_tag["tags"] = int(ow_tag["tags"]) + 1
				play_sfx("crash", -6.0)
				shake = maxf(shake, 0.5)
				call_out("TAGGED %d/3!" % int(ow_tag["tags"]), 1, 0)
				pn.position = OW + Vector3(40, 0.2, 0)
		if int(ow_tag["tags"]) >= 3:
			ow_tag_end(false)
		elif float(ow_tag["t"]) <= 0.0:
			ow_tag_end(true)
	elif not ow_job["active"] and lp.distance_to(Vector2(40, 0)) < 9.0:
		ow_tag["active"] = true
		ow_tag["t"] = 45.0
		ow_tag["tags"] = 0
		for i in range(3):
			var pn2 := bot_rig(3)
			ow.add_child(pn2)
			pn2.position = OW + Vector3(40 + sin(TAU * i / 3.0) * 7.0, 0.2, cos(TAU * i / 3.0) * 7.0)
			var nl2 := Label3D.new()
			nl2.text = "POLICE"
			nl2.font_size = 44
			nl2.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			nl2.outline_size = 10
			nl2.modulate = Color(0.5, 0.8, 1.0)
			nl2.position = Vector3(0, 2.1, 0)
			pn2.add_child(nl2)
			ow_tag["bots"].append({"n": pn2})
		toast("POLICE vs CHOR! Survive 45s, dash to juke!")
		play_sfx("play")
	if not ow_job["active"] and not ow_tag["active"]:
		hud_mode.text = "Explore: CLUB  BEACH  JOBS  TAG   (earned %d)" % ow_earned
	hud_coin.text = "Coins %d   Gems %d" % [wallet + ow_earned, dia]
	for i in range(ow_wave.size()):
		var wv2: ColorRect = ow_wave[i]
		if wv2.visible:
			wv2.offset_bottom = wv2.offset_top + 10.0 + absf(sin(run_time * 8.0 + float(i) * 1.3)) * 34.0


func ow_camera(delta: float) -> void:
	var want := player.position + Vector3(0, 9.5, 12.0)
	cam.position = cam.position.lerp(want, minf(1.0, delta * 5.0))
	if shake > 0.0:
		cam.position += Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), 0) * shake * 0.35 * SHK[preset]
	cam.look_at(player.position + Vector3(0, 1.2, 0))
	cam.fov = lerpf(cam.fov, 62.0, minf(1.0, delta * 4.0))


func mic_toggle() -> void:
	mic_on = not mic_on
	ow_mic_btn.text = "MIC ON" if mic_on else "MIC OFF"
	play_sfx("ui")
	for wv in ow_wave:
		wv.visible = mic_on
	if mic_on and not mic_hint:
		mic_hint = true
		toast("Mic is local-only for now, real voice chat is not in this build.")
	elif mic_on:
		toast("Mic on (local only)")
	else:
		toast("Mic off")


func ow_exit() -> void:
	play_sfx("ui")
	game_over("SESSION DONE", ow_earned)


func open_ow_lb() -> void:
	play_sfx("ui")
	refresh_ow_lb()
	fit_modal(ow_lb_panel, ow_lb_box)
	open_modal(ow_lb_panel)


func refresh_ow_lb() -> void:
	clear_box(ow_lb_box)
	var h := Label.new()
	h.text = "Island delivery and tag earnings, with mock rivals."
	h.add_theme_font_size_override("font_size", 20)
	ow_lb_box.add_child(h)
	var rows := [["Kenji", 420], ["Priya", 360], ["Lucas", 300], ["You", ow_earned], ["Mia", 210], ["Arjun", 160]]
	rows.sort_custom(func(a: Array, b: Array) -> bool: return int(a[1]) > int(b[1]))
	for i in range(rows.size()):
		var l := Label.new()
		l.text = "%d. %s   %d coins" % [i + 1, rows[i][0], int(rows[i][1])]
		l.add_theme_font_size_override("font_size", 26)
		if rows[i][0] == "You":
			l.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
		ow_lb_box.add_child(l)
	var h2 := Label.new()
	h2.text = "Best session here: %d coins" % int(best_mode[5])
	h2.add_theme_font_size_override("font_size", 22)
	ow_lb_box.add_child(h2)


func build_ow_ui(layer: Node) -> void:
	ow_ui = Control.new()
	ow_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	ow_ui.visible = false
	ow_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ow_ui)
	ow_info = make_label(ow_ui, 26, Control.PRESET_CENTER_TOP)
	ow_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ow_info.anchor_left = 0.0
	ow_info.anchor_right = 1.0
	ow_info.offset_left = 0.0
	ow_info.offset_right = 0.0
	ow_info.offset_top = 240.0
	ow_info.offset_bottom = 300.0
	ow_info.text = ""
	# voice chat is not wired to any server, so the open world has no MIC button
	for i in range(3):
		var wv := ColorRect.new()
		wv.color = Color(0.4, 1.0, 0.6)
		place(wv, 1, 1, 290 - i * 18, 160, 10, 44)
		wv.visible = false
		ow_ui.add_child(wv)
		ow_wave.append(wv)
	var ex := Button.new()
	ex.text = "EXIT"
	ex.add_theme_font_size_override("font_size", 26)
	place(ex, 1, 1, 220, 90, 190, 64)
	ex.pressed.connect(ow_exit)
	ow_ui.add_child(ex)
	var emb := Button.new()
	emb.text = "EMOTE"
	emb.add_theme_font_size_override("font_size", 26)
	place(emb, 0, 1, 30, 170, 190, 64)
	emb.pressed.connect(open_emote_wheel)
	ow_ui.add_child(emb)
	var rk := Button.new()
	rk.text = "RANKS"
	rk.add_theme_font_size_override("font_size", 26)
	place(rk, 0, 1, 30, 90, 190, 64)
	rk.pressed.connect(open_ow_lb)
	ow_ui.add_child(rk)
	var r := make_modal(layer, "ISLAND RANKS", 760, 560, true)
	ow_lb_panel = r[0]
	ow_lb_box = r[1]


# ---------------------------------------------------------------- profile (9a)
func build_profile(layer: Node) -> void:
	prof_panel = Panel.new()
	prof_panel.custom_minimum_size = Vector2(580, 680)
	prof_panel.visible = false
	layer.add_child(prof_panel)
	prof_panel.anchor_left = 0.02
	prof_panel.anchor_right = 0.02
	prof_panel.anchor_top = 0.5
	prof_panel.anchor_bottom = 0.5
	prof_panel.offset_left = 0.0
	prof_panel.offset_right = 580.0
	prof_panel.offset_top = -340.0
	prof_panel.offset_bottom = 340.0
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.09, 0.07, 0.05, 0.95)
	psb.set_corner_radius_all(22)
	psb.border_color = Color(1.0, 0.8, 0.2)
	psb.set_border_width_all(3)
	prof_panel.add_theme_stylebox_override("panel", psb)
	prof_box = VBoxContainer.new()
	prof_panel.add_child(prof_box)
	prof_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 18)
	prof_box.add_theme_constant_override("separation", 8)
	modals.append(prof_panel)


func prof_row(text: String, fs: int, col := Color(1, 1, 1)) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(0, 0)
	prof_box.add_child(l)
	return l


func open_profile() -> void:
	play_sfx("ui")
	refresh_profile()
	open_modal(prof_panel)
	play_emote(0)


func refresh_profile() -> void:
	clear_box(prof_box)
	var gold := Color(1.0, 0.8, 0.2)
	var cyan := Color(0.3, 0.9, 1.0)
	prof_row("PLAYER PROFILE", 32, gold)
	var r0 := HBoxContainer.new()
	r0.add_theme_constant_override("separation", 14)
	prof_box.add_child(r0)
	var sk: Dictionary = SKINS[view_skin()]
	r0.add_child(badge_icon(sk["body"], "skin", sk["belly"]))
	var ncol := VBoxContainer.new()
	ncol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r0.add_child(ncol)
	var nl := Label.new()
	nl.text = pname
	nl.add_theme_font_size_override("font_size", 30)
	ncol.add_child(nl)
	var li := level_info()
	var ll := Label.new()
	ll.text = "LEVEL %d   XP %d / 200" % [int(li[0]), int(li[1])]
	ll.add_theme_font_size_override("font_size", 20)
	ll.add_theme_color_override("font_color", gold)
	ncol.add_child(ll)
	var xpb := ProgressBar.new()
	xpb.custom_minimum_size = Vector2(0, 18)
	xpb.max_value = 200.0
	xpb.value = float(li[1])
	xpb.show_percentage = false
	ncol.add_child(xpb)
	var r1 := HBoxContainer.new()
	r1.add_theme_constant_override("separation", 10)
	prof_box.add_child(r1)
	prof_name_in = LineEdit.new()
	prof_name_in.text = pname
	prof_name_in.custom_minimum_size = Vector2(280, 48)
	prof_name_in.add_theme_font_size_override("font_size", 22)
	prof_name_in.add_theme_stylebox_override("normal", glass_style(Color(0.4, 0.7, 1.0), Color(0.04, 0.06, 0.12, 0.9)))
	prof_name_in.add_theme_stylebox_override("focus", glass_style(Color(1.0, 0.8, 0.2), Color(0.07, 0.10, 0.18, 0.95)))
	prof_name_in.add_theme_color_override("font_color", Color(1, 1, 1))
	prof_name_in.add_theme_color_override("caret_color", Color(1.0, 0.8, 0.2))
	r1.add_child(prof_name_in)
	var sv := Button.new()
	sv.text = "SAVE NAME"
	sv.add_theme_font_size_override("font_size", 20)
	sv.custom_minimum_size = Vector2(160, 48)
	sv.pressed.connect(func() -> void:
		var np := prof_name_in.text.strip_edges().left(14)
		pname = np if np != "" else "You"
		save_settings()
		play_sfx("ui")
		toast("Name saved")
		refresh_profile()
		refresh_hud())
	r1.add_child(sv)
	var uid := "%08d" % (absi(hash(pname + country)) % 100000000)
	var r2 := HBoxContainer.new()
	r2.add_theme_constant_override("separation", 10)
	prof_box.add_child(r2)
	var ul := Label.new()
	ul.text = "UID: %s   Region: %s" % [uid, country]
	ul.add_theme_font_size_override("font_size", 20)
	ul.add_theme_color_override("font_color", cyan)
	r2.add_child(ul)
	var cp := Button.new()
	cp.text = "COPY UID"
	cp.add_theme_font_size_override("font_size", 18)
	cp.custom_minimum_size = Vector2(140, 44)
	cp.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(uid)
		play_sfx("ui")
		toast("UID copied"))
	r2.add_child(cp)
	var r3 := HBoxContainer.new()
	r3.add_theme_constant_override("separation", 10)
	prof_box.add_child(r3)
	var hl := Label.new()
	hl.text = "HYPE: %d" % likes
	hl.add_theme_font_size_override("font_size", 24)
	hl.add_theme_color_override("font_color", Color(1.0, 0.5, 0.8))
	r3.add_child(hl)
	var hb := Button.new()
	hb.text = "+ HYPE"
	hb.add_theme_font_size_override("font_size", 20)
	hb.custom_minimum_size = Vector2(140, 44)
	hb.pressed.connect(func() -> void:
		likes += 1
		save_settings()
		play_sfx("coin")
		refresh_profile())
	r3.add_child(hb)
	prof_row("Squad: %s" % (("Room " + net_room) if net_room != "" else "no guild yet - open ROOM to squad up"), 18, cyan)
	var rt := rank_tier()
	prof_row("Rank emblems:  %s (overall)   |   Race best %d   |   Arena best %d   |   Impossible %d m" % [str(rt[0]), int(best_mode[1]), int(best_mode[2]), int(best_map[7])], 18)
	var unr: Array = []
	for t in TITLES:
		if best >= int(t[1]):
			unr.append(str(t[0]))
	if unr.is_empty():
		unr.append("ROOKIE")
	title_eq = clampi(title_eq, 0, unr.size() - 1)
	var r4 := HBoxContainer.new()
	r4.add_theme_constant_override("separation", 10)
	prof_box.add_child(r4)
	var tl := Label.new()
	tl.text = "TITLE:  %s" % unr[title_eq]
	tl.add_theme_font_size_override("font_size", 24)
	tl.add_theme_color_override("font_color", gold)
	r4.add_child(tl)
	var tb := Button.new()
	tb.text = "CHANGE"
	tb.add_theme_font_size_override("font_size", 18)
	tb.custom_minimum_size = Vector2(130, 44)
	tb.pressed.connect(func() -> void:
		var unr2: Array = []
		for t2 in TITLES:
			if best >= int(t2[1]):
				unr2.append(str(t2[0]))
		if unr2.is_empty():
			unr2.append("ROOKIE")
		title_eq = (title_eq + 1) % unr2.size()
		save_settings()
		play_sfx("ui")
		refresh_profile())
	r4.add_child(tb)
	prof_row("ACHIEVEMENTS", 22, gold)
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	prof_box.add_child(grid)
	var ach := [["trophy", wins_total > 0, "FIRST WIN"], ["medal", runs_total >= 10, "10 RUNS"], ["coins", total_dist >= 1000.0, "1 KM"], ["crown", pass_tier() >= 10, "TIER 10"], ["flame", streak >= 7, "7 DAY STREAK"], ["estar", likes >= 25, "25 HYPE"]]
	for a in ach:
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 2)
		var bd := badge_icon(Color(0.9, 0.75, 0.2) if bool(a[1]) else Color(0.35, 0.35, 0.45), str(a[0]), Color(1, 1, 1), 64.0)
		bd.custom_minimum_size = Vector2(64, 64)
		bd.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cell.add_child(bd)
		var cap := Label.new()
		cap.text = str(a[2])
		cap.add_theme_font_size_override("font_size", 13)
		cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cap.add_theme_color_override("font_color", Color(1.0, 0.8, 0.2) if bool(a[1]) else Color(0.6, 0.62, 0.72))
		cell.add_child(cap)
		grid.add_child(cell)
	var cb2 := Button.new()
	cb2.text = "CLOSE"
	cb2.add_theme_font_size_override("font_size", 24)
	cb2.custom_minimum_size = Vector2(0, 56)
	cb2.pressed.connect(close_modal)
	prof_box.add_child(cb2)
	fit_profile()


func fit_profile() -> void:
	# The profile panel was a fixed 680 tall, so CLOSE sat below its bottom edge. Size it to the
	# content, and on a portrait phone give it the full width instead of a 45% column.
	var vs := get_viewport().get_visible_rect().size
	var body: float = prof_box.size.y
	if body < 1.0:
		body = prof_box.get_combined_minimum_size().y
	var need: float = body + 44.0
	prof_panel.anchor_top = 0.5
	prof_panel.anchor_bottom = 0.5
	prof_panel.offset_top = -need * 0.5
	prof_panel.offset_bottom = need * 0.5
	if vs.y > vs.x:
		prof_panel.anchor_left = 0.03
		prof_panel.anchor_right = 0.97
		prof_panel.offset_left = 0.0
		prof_panel.offset_right = 0.0
	else:
		prof_panel.anchor_left = 0.02
		prof_panel.anchor_right = 0.02
		prof_panel.offset_left = 0.0
		prof_panel.offset_right = 580.0


# ---------------------------------------------------------------- radial emote wheel (9b)
func build_emote_wheel(layer: Node) -> void:
	emote_wheel = Control.new()
	emote_wheel.set_anchors_preset(Control.PRESET_FULL_RECT)
	emote_wheel.visible = false
	layer.add_child(emote_wheel)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.06, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	emote_wheel.add_child(dim)
	var tap := Button.new()
	tap.set_anchors_preset(Control.PRESET_FULL_RECT)
	tap.flat = true
	tap.pressed.connect(close_modal)
	emote_wheel.add_child(tap)
	var hub := Panel.new()
	var hsb := StyleBoxFlat.new()
	hsb.bg_color = Color(0.08, 0.1, 0.18, 0.95)
	hsb.border_color = Color(1.0, 0.8, 0.2)
	hsb.set_border_width_all(4)
	hsb.set_corner_radius_all(60)
	hub.add_theme_stylebox_override("panel", hsb)
	hub.anchor_left = 0.5
	hub.anchor_right = 0.5
	hub.anchor_top = 0.5
	hub.anchor_bottom = 0.5
	hub.offset_left = -70
	hub.offset_right = 70
	hub.offset_top = -70
	hub.offset_bottom = 70
	emote_wheel.add_child(hub)
	var hl := Label.new()
	hl.text = "EMOTE"
	hl.add_theme_font_size_override("font_size", 24)
	hl.add_theme_color_override("font_color", Color(1.0, 0.8, 0.2))
	hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hl.set_anchors_preset(Control.PRESET_FULL_RECT)
	hub.add_child(hl)
	for i in range(EMOTES.size()):
		var ang := TAU * float(i) / float(EMOTES.size()) - PI / 2.0
		var b := Panel.new()
		var bsb := StyleBoxFlat.new()
		bsb.bg_color = Color(0.08, 0.1, 0.18, 0.96)
		bsb.border_color = EMOTE_COL[i]
		bsb.set_border_width_all(4)
		bsb.set_corner_radius_all(20)
		b.add_theme_stylebox_override("panel", bsb)
		b.anchor_left = 0.5
		b.anchor_right = 0.5
		b.anchor_top = 0.5
		b.anchor_bottom = 0.5
		var rad := 190.0
		b.offset_left = cos(ang) * rad - 52
		b.offset_right = cos(ang) * rad + 52
		b.offset_top = sin(ang) * rad - 52
		b.offset_bottom = sin(ang) * rad + 52
		emote_wheel.add_child(b)
		var gi := IconArt.new(EMOTE_ICON[i], EMOTE_COL[i], Color(1, 1, 1))
		gi.anchor_left = 0.15
		gi.anchor_right = 0.85
		gi.anchor_top = 0.08
		gi.anchor_bottom = 0.62
		gi.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(gi)
		var gl := Label.new()
		gl.text = String(EMOTES[i][0]).left(8)
		gl.add_theme_font_size_override("font_size", 18)
		gl.add_theme_color_override("font_color", EMOTE_COL[i])
		gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		gl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		gl.set_anchors_preset(Control.PRESET_FULL_RECT)
		gl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(gl)
		var tb := Button.new()
		tb.set_anchors_preset(Control.PRESET_FULL_RECT)
		tb.flat = true
		tb.pressed.connect(func() -> void:
			play_emote(i)
			close_modal())
		b.add_child(tb)
	modals.append(emote_wheel)


func open_emote_wheel() -> void:
	play_sfx("whoosh", -5.0)
	open_modal(emote_wheel)
 


# ======================= graphics upgrade (0.10.0) ===========================
# Everything here runs inside the GL Compatibility renderer the shipped APK
# already uses: no Vulkan, no Forward+ only feature. Volumetric fog and the
# engine's built-in planar reflections do not exist in this renderer, so the
# fog is depth fog plus additive light shafts, and the reflection is a mirror
# camera rendering the same World3D into a half resolution SubViewport that the
# water shader samples.

var gfx_ready := false
var refl_vp: SubViewport
var refl_cam: Camera3D
var refl_on := false
var refl_tick := 0
const REFL_AMT := 0.55   # how much of the mirror image the water takes; was 1.0
var rain_root: Node3D
var rain_p: CPUParticles3D
var rain_splash: CPUParticles3D
var shafts: Node3D
var grade_layer: CanvasLayer
var grade_rect: ColorRect
var rain_force := false
var rain_amt := 0.0
var gfx_norm_tex: ImageTexture
var gfx_water_mats: Array = []
var gfx_ground_mats: Array = []

const RAIN_ZONES := [3, 6]      # Mystic Temple, Sky Temple: built in weather
const ZONE_GRADE := [
	Color(1.0, 1.0, 1.0),       # 0 Sakura
	Color(1.02, 0.99, 0.94),    # 1 Golden Harvest
	Color(1.04, 0.97, 0.95),    # 2 Sunset Canyon
	Color(0.88, 0.92, 1.06),    # 3 Mystic Temple
	Color(0.97, 0.95, 1.06),    # 4 Neon Cyber
	Color(0.94, 0.98, 1.05),    # 5 Glacier & Lava
	Color(0.94, 0.97, 1.05),    # 6 Sky Temple
	Color(1.05, 0.94, 0.9),     # 7 Impossible
	Color(0.94, 0.99, 1.06),    # 8 Celestial Aqua
	Color(0.96, 1.02, 0.94),    # 9 Jungle Tempest
	Color(0.97, 0.95, 1.07),    # 10 Crystal Kingdom
	Color(0.94, 0.99, 1.05),    # 11 Ocean Titan
]
const RAIN_GRADE := Color(0.78, 0.85, 1.0)


func gfx_auto_tier() -> int:
	var cores := OS.get_processor_count()
	var mem_mb := 0
	var mi := OS.get_memory_info()
	if mi.has("physical"):
		mem_mb = int(int(mi["physical"]) / 1048576)
	# HIGH (2) stays opt-in: the mirror-camera reflection roughly doubles what the
	# GPU has to draw, and on a mid-range phone that is where the frame rate goes.
	# Auto-detect never picks it; the player can switch it on in Settings.
	if mem_mb >= 3000 and cores >= 6:
		return 1
	return 0


func gfx_wet() -> bool:
	return rain_force or RAIN_ZONES.has(cur_map)


func gfx_norm() -> void:
	if gfx_norm_tex != null:
		return
	var n := FastNoiseLite.new()
	n.frequency = 0.06
	n.fractal_octaves = 3
	var sz := 96
	var h := PackedFloat32Array()
	h.resize(sz * sz)
	var lo := 1e9
	var hi := -1e9
	for y in range(sz):
		for x in range(sz):
			var v := n.get_noise_2d(float(x), float(y))
			h[y * sz + x] = v
			lo = minf(lo, v)
			hi = maxf(hi, v)
	var rng2 := 1.0 / maxf(0.0001, hi - lo)
	var img := Image.create(sz, sz, false, Image.FORMAT_RGB8)
	for y in range(sz):
		for x in range(sz):
			var xl := h[y * sz + ((x - 1 + sz) % sz)]
			var xr := h[y * sz + ((x + 1) % sz)]
			var yu := h[((y - 1 + sz) % sz) * sz + x]
			var yd := h[((y + 1) % sz) * sz + x]
			var nx := (xl - xr) * 2.2
			var ny := (yu - yd) * 2.2
			var v3 := Vector3(nx, ny, 1.0).normalized()
			img.set_pixel(x, y, Color(v3.x * 0.5 + 0.5, v3.y * 0.5 + 0.5, v3.z * 0.5 + 0.5))
	img.generate_mipmaps()
	gfx_norm_tex = ImageTexture.create_from_image(img)


func gfx_ground_mat(m: StandardMaterial3D) -> void:
	gfx_ground_mats.append(m)
	while gfx_ground_mats.size() > 64:
		gfx_ground_mats.pop_front()
	if gfx >= 2:
		if gfx_norm_tex == null:
			gfx_norm()
		m.normal_enabled = true
		m.normal_texture = gfx_norm_tex
		m.normal_scale = 0.35
		m.uv1_scale = Vector3(6.0, 6.0, 6.0)
	if gfx_wet():
		m.roughness = 0.22
		m.metallic = 0.45
		m.metallic_specular = 0.85


func gfx_build() -> void:
	gfx_ready = true
	refl_vp = SubViewport.new()
	refl_vp.size = Vector2i(maxi(160, int(get_viewport().size.x * 0.34)), maxi(240, int(get_viewport().size.y * 0.34)))
	refl_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	refl_vp.msaa_3d = Viewport.MSAA_DISABLED
	refl_vp.world_3d = get_world_3d()
	add_child(refl_vp)
	refl_cam = Camera3D.new()
	refl_cam.fov = 75.0
	refl_cam.far = 500.0
	refl_cam.current = true
	refl_vp.add_child(refl_cam)
	refl_on = false
	# rain
	rain_root = Node3D.new()
	add_child(rain_root)
	rain_p = CPUParticles3D.new()
	rain_p.amount = 320
	rain_p.lifetime = 0.85
	rain_p.local_coords = false
	rain_p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain_p.emission_box_extents = Vector3(24, 1.0, 26)
	rain_p.direction = Vector3(0.10, -1.0, 0.04)
	rain_p.spread = 2.0
	rain_p.gravity = Vector3(0, -46, 0)
	rain_p.initial_velocity_min = 24.0
	rain_p.initial_velocity_max = 32.0
	rain_p.scale_amount_min = 0.7
	rain_p.scale_amount_max = 1.3
	var rq := QuadMesh.new()
	rq.size = Vector2(0.028, 0.85)
	rain_p.mesh = rq
	var rmat := StandardMaterial3D.new()
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.albedo_color = Color(0.78, 0.87, 1.0, 0.5)
	rmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	rmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	rmat.no_depth_test = false
	rain_p.material_override = rmat
	rain_root.add_child(rain_p)
	rain_splash = CPUParticles3D.new()
	rain_splash.amount = 48
	rain_splash.lifetime = 0.42
	rain_splash.local_coords = false
	rain_splash.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain_splash.emission_box_extents = Vector3(11, 0.05, 16)
	rain_splash.direction = Vector3(0, 1, 0)
	rain_splash.spread = 55.0
	rain_splash.gravity = Vector3(0, -14, 0)
	rain_splash.initial_velocity_min = 1.2
	rain_splash.initial_velocity_max = 2.6
	rain_splash.scale_amount_min = 0.5
	rain_splash.scale_amount_max = 1.0
	var sq := QuadMesh.new()
	sq.size = Vector2(0.16, 0.16)
	rain_splash.mesh = sq
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = Color(0.85, 0.93, 1.0, 0.4)
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	smat.cull_mode = BaseMaterial3D.CULL_DISABLED
	rain_splash.material_override = smat
	rain_root.add_child(rain_splash)
	# light shafts: additive cards standing in for volumetric light
	shafts = Node3D.new()
	add_child(shafts)
	for i in range(3):
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(5.0 + float(i) * 2.0, 26.0)
		q.mesh = qm
		var sh := ShaderMaterial.new()
		var shd := Shader.new()
		shd.code = """shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 tint : source_color = vec4(1.0, 0.97, 0.86, 1.0);
uniform float power = 0.16;
void fragment() {
	float x = abs(UV.x - 0.5) * 2.0;
	float edge = smoothstep(1.0, 0.15, x);
	float v = smoothstep(0.0, 0.35, UV.y) * smoothstep(1.0, 0.45, UV.y);
	ALBEDO = tint.rgb;
	ALPHA = edge * v * power;
}
"""
		sh.shader = shd
		sh.set_shader_parameter("tint", Color(1.0, 0.97, 0.88))
		q.material_override = sh
		q.rotation_degrees = Vector3(-18.0, 0.0, -12.0 + float(i) * 12.0)
		q.position = Vector3(-9.0 + float(i) * 9.0, 8.0, -6.0)
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shafts.add_child(q)
	# colour grade overlay, under the HUD layer
	grade_layer = CanvasLayer.new()
	grade_layer.layer = -1
	add_child(grade_layer)
	grade_rect = ColorRect.new()
	grade_rect.color = Color(1, 1, 1, 0)
	grade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	var cm := CanvasItemMaterial.new()
	cm.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	grade_rect.material = cm
	grade_layer.add_child(grade_rect)
	gfx_apply()


func gfx_apply() -> void:
	# ULTRA keeps props and landmarks in view further out; this only affects what is
	# drawn, never what is spawned or how fast anything moves.
	vis_mul = 1.45 if gfx >= 3 else 1.0
	if env != null:
		var hi: bool = gfx >= 1
		env.glow_enabled = hi
		env.glow_intensity = 1.15 if gfx >= 3 else (0.70 if gfx >= 2 else 0.55)
		env.glow_bloom = 0.22 if gfx >= 3 else (0.08 if gfx >= 2 else 0.05)
		env.glow_hdr_threshold = 0.75 if gfx >= 3 else (0.95 if gfx >= 2 else 1.05)
		env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
		env.adjustment_enabled = true
		env.adjustment_contrast = 1.08
		env.adjustment_saturation = 1.26 if gfx >= 3 else (1.18 if gfx >= 1 else 1.1)
		env.adjustment_brightness = 0.99
	if rain_p != null:
		rain_p.amount = 420 if gfx >= 3 else (320 if gfx >= 2 else (200 if gfx >= 1 else 90))
		rain_splash.amount = 48 if gfx >= 2 else (24 if gfx >= 1 else 0)
	if refl_vp != null:
		# the mirror camera is refreshed from gfx_tick every other frame, not every frame
		refl_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		refl_on = gfx >= 2
		var amt := REFL_AMT if refl_on else 0.0
		for wm in gfx_water_mats:
			if is_instance_valid(wm):
				wm.set_shader_parameter("refl_amt", amt)
				if refl_vp != null:
					wm.set_shader_parameter("refl_tex", refl_vp.get_texture())
	if shafts != null:
		shafts.visible = gfx >= 1 and rain_amt > 0.5
		shafts.scale = Vector3.ONE * (1.0 if gfx >= 2 else 0.8)


func gfx_zone(z: int) -> void:
	if not gfx_ready:
		rain_amt = 1.0 if gfx_wet() else 0.0
		return
	rain_amt = 1.0 if gfx_wet() else 0.0
	var g: Color = ZONE_GRADE[clampi(z, 0, ZONE_GRADE.size() - 1)]
	if rain_amt > 0.5:
		g = g * RAIN_GRADE
	if grade_rect != null:
		grade_rect.color = Color(g.r, g.g, g.b, 1.0)
	if env != null:
		var base_fog := env.fog_density
		if rain_amt > 0.5:
			env.fog_density = maxf(base_fog, 0.014) * 1.6
			env.fog_light_color = env.fog_light_color.lerp(Color(0.42, 0.5, 0.68), 0.55)
			env.ambient_light_color = env.ambient_light_color.lerp(Color(0.5, 0.6, 0.85), 0.5)
			env.ambient_light_energy = maxf(env.ambient_light_energy, 0.6)
			if sky_mat != null:
				sky_mat.sky_top_color = sky_mat.sky_top_color.lerp(Color(0.16, 0.2, 0.3), 0.6)
				sky_mat.sky_horizon_color = sky_mat.sky_horizon_color.lerp(Color(0.5, 0.57, 0.68), 0.55)
				sky_mat.ground_horizon_color = sky_mat.ground_horizon_color.lerp(Color(0.5, 0.57, 0.68), 0.55)
		env.adjustment_saturation = 0.92 if rain_amt > 0.5 else (1.18 if gfx >= 1 else 1.1)
		env.adjustment_contrast = 1.14 if rain_amt > 0.5 else 1.08
	if rain_root != null:
		rain_root.visible = rain_amt > 0.01
		rain_p.emitting = rain_amt > 0.01
		rain_splash.emitting = rain_amt > 0.01
		if rain_amt > 0.01 and sun != null:
			sun.light_energy *= 0.72
	for wm in gfx_water_mats:
		if is_instance_valid(wm):
			wm.set_shader_parameter("wet", 0.9 if rain_amt > 0.5 else 0.25)
	for gm in gfx_ground_mats:
		if is_instance_valid(gm):
			if rain_amt > 0.5:
				gm.roughness = 0.18
				gm.metallic = 0.5
				gm.albedo_color = Color(0.72, 0.76, 0.86)
			else:
				gm.roughness = 0.9
				gm.metallic = 0.0


func gfx_tick(delta: float) -> void:
	if not gfx_ready:
		if cam != null and player != null:
			gfx_build()
		return
	if cam == null or player == null:
		return
	var pz: float = player.position.z
	if rain_root != null:
		rain_root.global_position = Vector3(cam.global_position.x, hgt(pz) + 7.0, cam.global_position.z - 13.0)
	if shafts != null:
		shafts.global_position = Vector3(cam.global_position.x, hgt(pz) + 7.0, cam.global_position.z - 20.0)
		shafts.visible = (gfx >= 1) and rain_amt > 0.5
	if refl_on and refl_cam != null:
		refl_tick += 1
		var py: float = hgt(pz)
		var t := cam.global_transform
		var b := t.basis
		var mb := Basis(Vector3(b.x.x, -b.x.y, b.x.z), Vector3(b.y.x, -b.y.y, b.y.z), Vector3(b.z.x, -b.z.y, b.z.z))
		refl_cam.global_transform = Transform3D(mb, Vector3(t.origin.x, 2.0 * py - t.origin.y, t.origin.z))
		# half rate: a water reflection does not need a new frame every frame.
		# Drive the mode explicitly on both parities; UPDATE_ONCE set from _process
		# does not render reliably here.
		if refl_tick % 2 == 0:
			refl_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		else:
			refl_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED


# Extra geometry: bevelled lane trim, cable rails and skyline blocks per chunk.
# Uses its own RNG so the gameplay obstacle sequence (which uses rng) never moves.
func gfx_decorate(ch: Node3D, idx: int, zn: int, z0: float, z1: float) -> void:
	if gfx <= 0:
		return
	var r2 := RandomNumberGenerator.new()
	r2.seed = 991771 + idx * 7919
	var steps := 8
	# kerb: a bevelled lip on both sides of the track
	var lip := Color(0.92, 0.95, 1.0)
	if zn >= 0 and zn < map_cols(zn).size():
		lip = map_cols(zn)[0].lightened(0.25)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(steps):
		var za := lerpf(z0, z1, float(i) / float(steps))
		var zb := lerpf(z0, z1, float(i + 1) / float(steps))
		for side in [-1.0, 1.0]:
			var x0: float = side * 6.4
			var x1: float = side * 7.1
			var y0: float = hgt(za) + 0.18
			var y1: float = hgt(zb) + 0.18
			var a := Vector3(curve(za) + x0, y0, za)
			var b := Vector3(curve(za) + x1, y0, za)
			var c := Vector3(curve(zb) + x1, y1, zb)
			var d := Vector3(curve(zb) + x0, y1, zb)
			put_quad(st, a, b, c, d, lip, lip.darkened(0.15), lip.darkened(0.15), lip)
	st.generate_normals()
	var lipm := MeshInstance3D.new()
	lipm.mesh = st.commit()
	var lm := StandardMaterial3D.new()
	lm.vertex_color_use_as_albedo = true
	lm.roughness = 0.35
	lm.metallic = 0.35
	lipm.material_override = lm
	ch.add_child(lipm)
	if gfx < 2:
		return
	# skyline blocks: one MultiMesh of bevelled towers per chunk, kept out of the lane
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = 14
	var bm := BoxMesh.new()
	bm.size = Vector3(1.0, 1.0, 1.0)
	mm.mesh = bm
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	var tower := StandardMaterial3D.new()
	tower.albedo_color = Color(0.36, 0.4, 0.58)
	tower.roughness = 0.45
	tower.metallic = 0.3
	if zn >= 0 and zn < map_cols(zn).size():
		tower.albedo_color = map_cols(zn)[0].darkened(0.45)
	mmi.material_override = tower
	for i in range(14):
		var side := -1.0 if (i % 2 == 0) else 1.0
		var x: float = side * r2.randf_range(13.0, 34.0)
		var zz: float = lerpf(z0, z1, r2.randf())
		var hgt2: float = r2.randf_range(4.0, 15.0)
		var w: float = r2.randf_range(1.6, 4.2)
		var t2 := Transform3D()
		t2 = t2.scaled(Vector3(w, hgt2, w))
		t2.origin = Vector3(curve(zz) + x, hgt(zz) + hgt2 * 0.5 - 0.4, zz)
		mm.set_instance_transform(i, t2)
	ch.add_child(mmi)


# ======================= Project God Mode: phase 3 ==========================
# One design system for every screen: one palette, one radius scale, one shadow,
# one motion feel. Everything below is real UI on top of the existing systems -
# the matchmaking card reads the live net_state/net_status, never a fake search.

const UK_BG := Color(0.043, 0.063, 0.125)
const UK_PANEL := Color(0.071, 0.102, 0.180)
const UK_ORANGE := Color(1.0, 0.478, 0.102)
const UK_CYAN := Color(0.208, 0.878, 1.0)
const UK_GOLD := Color(1.0, 0.761, 0.294)
const UK_MAGENTA := Color(1.0, 0.310, 0.847)
const UK_TEXT := Color(0.918, 0.941, 1.0)
const UK_MUTED := Color(0.604, 0.659, 0.780)
const UK_SUCCESS := Color(0.231, 0.878, 0.541)
const UK_DANGER := Color(1.0, 0.302, 0.427)

var mm_panel: Panel
var mm_title: Label
var mm_status: Label
var mm_dots: Label
var mm_bar: ProgressBar
var mm_t := 0.0
var mm_on := false
var mm_started := false


func uk_card(parent: Node, ax: int, ay: int, x: float, y: float, w: float, h: float, accent: Color) -> Panel:
	var pn := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UK_PANEL.r, UK_PANEL.g, UK_PANEL.b, 0.72)
	sb.border_color = Color(accent.r, accent.g, accent.b, 0.35)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(22)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 12
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	pn.add_theme_stylebox_override("panel", sb)
	place(pn, ax, ay, x, y, w, h)
	parent.add_child(pn)
	return pn


func hud_pill(col: Color, alpha: float, hero := false) -> StyleBoxFlat:
	# shared look for the in-run buttons: glass fill, bright rim, soft glow
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.06, 0.13, 0.55) if not hero else Color(col.r * 0.30, col.g * 0.30, col.b * 0.30, 0.92)
	sb.border_color = Color(col.r, col.g, col.b, 0.55 + alpha)
	sb.set_border_width_all(3 if hero else 2)
	sb.set_corner_radius_all(999 if hero else 18)
	sb.shadow_color = Color(col.r, col.g, col.b, 0.30 + alpha * 0.4)
	sb.shadow_size = 10 if hero else 6
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


func uk_ring_style(col: Color, w: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.15, 0.9)
	sb.border_color = col
	sb.set_border_width_all(w)
	sb.set_corner_radius_all(45)
	return sb


func uk_bar_bg() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.45)
	sb.set_corner_radius_all(9)
	return sb


func uk_bar_fill(col: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(9)
	sb.shadow_color = Color(col.r, col.g, col.b, 0.55)
	sb.shadow_size = 6
	return sb


func uk_play_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.98, 0.48, 0.08)
	sb.corner_radius_top_left = 34
	sb.corner_radius_top_right = 34
	sb.corner_radius_bottom_right = 34
	sb.corner_radius_bottom_left = 34
	sb.border_color = Color(1.0, 0.80, 0.35)
	sb.set_border_width_all(3)
	sb.shadow_color = Color(1.0, 0.55, 0.10, 0.60)
	sb.shadow_size = 18
	return sb


func uk_glow(parent: Node, pos: Vector2, size: Vector2, col: Color) -> ColorRect:
	var g := ColorRect.new()
	g.color = Color(col.r, col.g, col.b, 0.10)
	g.position = pos
	g.size = size
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	g.material = m
	parent.add_child(g)
	return g


var res_panel: Panel
var res_big: Label
var res_rows: Array = []
var res_badge: Panel


func uk_result(why: String, sc: int, is_best: bool, gained: int, wallet_now: int, smashed_n: int, combo_n: int, mapbest: int, extra: String, unl: String, arena_mode := false) -> void:
	if res_panel == null:
		res_panel = Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(UK_PANEL.r, UK_PANEL.g, UK_PANEL.b, 0.90)
		sb.border_color = Color(UK_GOLD.r, UK_GOLD.g, UK_GOLD.b, 0.45)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(26)
		sb.shadow_color = Color(0, 0, 0, 0.5)
		sb.shadow_size = 18
		res_panel.add_theme_stylebox_override("panel", sb)
		res_panel.set_anchors_preset(Control.PRESET_CENTER)
		res_panel.size = Vector2(600, 430)
		res_panel.position = Vector2(-300, -250)
		res_panel.pivot_offset = Vector2(300, 215)
		var lay: Node = ui_layer
		if lay == null:
			lay = self
		lay.add_child(res_panel)
		var head := Label.new()
		head.name = "head"
		head.add_theme_font_size_override("font_size", 30)
		head.add_theme_color_override("font_color", UK_ORANGE)
		head.position = Vector2(0, 14)
		head.size = Vector2(600, 40)
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		res_panel.add_child(head)
		res_big = Label.new()
		res_big.add_theme_font_size_override("font_size", 84)
		res_big.add_theme_color_override("font_color", UK_TEXT)
		res_big.position = Vector2(0, 56)
		res_big.size = Vector2(600, 92)
		res_big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		res_panel.add_child(res_big)
		for i in range(4):
			var row := Label.new()
			row.add_theme_font_size_override("font_size", 34)
			row.add_theme_color_override("font_color", UK_TEXT)
			row.position = Vector2(34, 166 + float(i) * 50)
			row.size = Vector2(532, 40)
			row.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			res_panel.add_child(row)
			res_rows.append(row)
		var note := Label.new()
		note.name = "note"
		note.add_theme_font_size_override("font_size", 24)
		note.add_theme_color_override("font_color", UK_CYAN)
		note.position = Vector2(34, 372)
		note.size = Vector2(532, 34)
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		res_panel.add_child(note)
		res_badge = Panel.new()
		var bsb := StyleBoxFlat.new()
		bsb.bg_color = Color(UK_GOLD.r, UK_GOLD.g, UK_GOLD.b, 0.92)
		bsb.set_corner_radius_all(18)
		res_badge.add_theme_stylebox_override("panel", bsb)
		res_badge.position = Vector2(200, -34)
		res_badge.size = Vector2(200, 40)
		var bl := Label.new()
		bl.text = "NEW BEST"
		bl.add_theme_font_size_override("font_size", 24)
		bl.add_theme_color_override("font_color", Color(0.15, 0.1, 0.02))
		bl.position = Vector2(0, 6)
		bl.size = Vector2(200, 30)
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		res_badge.add_child(bl)
		res_panel.add_child(res_badge)
	var hd := res_panel.get_node_or_null("head") as Label
	if hd != null:
		hd.text = why
	res_rows[0].text = "Coins   +%d   (total %d)" % [gained, wallet_now]
	res_rows[1].text = "Best combo   x%d" % combo_n
	if arena_mode:
		# the arena has no distance: show the placement instead of metres and map best
		res_big.text = "PLACE %d" % sc
		res_rows[2].text = ""
		res_rows[2].visible = false
		res_rows[3].text = ""
		res_rows[3].visible = false
	else:
		res_big.text = "%d m" % sc
		res_rows[2].text = "Smashed   %d" % smashed_n
		res_rows[3].text = "Map best   %d m" % mapbest
		res_rows[3].visible = true
		res_rows[2].visible = true
	var nt := res_panel.get_node_or_null("note") as Label
	if nt != null:
		var t := (extra + unl).strip_edges()
		nt.text = t.substr(0, 40) if t.length() > 40 else t
	res_badge.visible = is_best
	res_panel.visible = true
	res_panel.scale = Vector2(0.9, 0.9)
	res_panel.modulate.a = 0.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_interval(0.3)
	tw.tween_property(res_panel, "modulate:a", 1.0, 0.25)
	tw.tween_property(res_panel, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func uk_result_hide() -> void:
	if res_panel != null:
		res_panel.visible = false


func uk_lobby_dim() -> void:
	if env == null:
		return
	env.ambient_light_energy = maxf(0.35, env.ambient_light_energy * 0.72)
	if sun != null:
		sun.light_energy = sun.light_energy * 0.8


func uk_vignette(root: Node) -> void:
	var gr := Gradient.new()
	gr.set_color(0, Color(0.02, 0.03, 0.07, 0.0))
	gr.set_color(1, Color(0.02, 0.03, 0.07, 0.72))
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.42)
	gt.fill_to = Vector2(1.05, 1.0)
	gt.width = 128
	gt.height = 128
	var tr := TextureRect.new()
	tr.texture = gt
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(tr)
	root.move_child(tr, 0)


func uk_entrance(root: Node) -> void:
	var i := 0
	for c in root.get_children():
		if not (c is Control):
			continue
		var cc: Control = c
		var target_y: float = cc.position.y
		cc.position.y = target_y + 26.0
		cc.modulate.a = 0.0
		var tw := create_tween()
		tw.set_parallel(true)
		tw.tween_property(cc, "modulate:a", 1.0, 0.26).set_delay(0.03 * float(i))
		tw.tween_property(cc, "position:y", target_y, 0.34).set_delay(0.03 * float(i)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		i += 1


# ---- matchmaking transition -------------------------------------------------

func mm_build() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 40
	add_child(layer)
	mm_panel = Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UK_BG.r, UK_BG.g, UK_BG.b, 0.94)
	sb.border_color = Color(UK_ORANGE.r, UK_ORANGE.g, UK_ORANGE.b, 0.55)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(26)
	sb.shadow_color = Color(0, 0, 0, 0.55)
	sb.shadow_size = 22
	mm_panel.add_theme_stylebox_override("panel", sb)
	mm_panel.set_anchors_preset(Control.PRESET_CENTER)
	mm_panel.size = Vector2(560, 300)
	mm_panel.position = Vector2(-280, -150)
	mm_panel.pivot_offset = Vector2(280, 150)
	layer.add_child(mm_panel)
	mm_title = Label.new()
	mm_title.text = "STARTING"
	mm_title.add_theme_font_size_override("font_size", 44)
	mm_title.add_theme_color_override("font_color", UK_TEXT)
	mm_title.position = Vector2(0, 34)
	mm_title.size = Vector2(560, 56)
	mm_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mm_panel.add_child(mm_title)
	mm_status = Label.new()
	mm_status.add_theme_font_size_override("font_size", 22)
	mm_status.add_theme_color_override("font_color", UK_MUTED)
	mm_status.position = Vector2(24, 104)
	mm_status.size = Vector2(512, 32)
	mm_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mm_panel.add_child(mm_status)
	mm_bar = ProgressBar.new()
	mm_bar.position = Vector2(64, 152)
	mm_bar.size = Vector2(432, 12)
	mm_bar.max_value = 1.0
	mm_bar.show_percentage = false
	mm_bar.add_theme_stylebox_override("background", uk_bar_bg())
	mm_bar.add_theme_stylebox_override("fill", uk_bar_fill(UK_ORANGE))
	mm_panel.add_child(mm_bar)
	mm_dots = Label.new()
	mm_dots.text = ""
	mm_dots.add_theme_font_size_override("font_size", 20)
	mm_dots.add_theme_color_override("font_color", UK_CYAN)
	mm_dots.position = Vector2(24, 176)
	mm_dots.size = Vector2(512, 26)
	mm_dots.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mm_panel.add_child(mm_dots)
	var cancel := Button.new()
	cancel.text = "CANCEL"
	cancel.add_theme_font_size_override("font_size", 24)
	var csb := StyleBoxFlat.new()
	csb.bg_color = Color(1, 1, 1, 0.06)
	csb.border_color = Color(1, 1, 1, 0.18)
	csb.set_border_width_all(1)
	csb.set_corner_radius_all(22)
	cancel.add_theme_stylebox_override("normal", csb)
	cancel.add_theme_stylebox_override("hover", csb)
	cancel.add_theme_stylebox_override("pressed", csb)
	cancel.position = Vector2(190, 220)
	cancel.size = Vector2(180, 54)
	cancel.pressed.connect(mm_cancel)
	mm_panel.add_child(cancel)
	mm_panel.visible = false


func mm_start() -> void:
	if mm_on:
		return
	if mm_panel == null:
		mm_build()
	mm_on = true
	mm_t = 0.0
	mm_started = false
	play_sfx("play")
	var mn := "Solo Run"
	if cur_mode >= 0 and cur_mode < MODES.size():
		mn = str(MODES[cur_mode][0])
	var mp := "Sakura Canal"
	if cur_map >= 0 and cur_map < NAMES.size():
		mp = str(NAMES[cur_map])
	mm_title.text = "STARTING RUN"
	mm_status.text = mn + "  |  " + mp
	mm_dots.text = ""
	mm_bar.value = 0.0
	mm_panel.visible = true
	mm_panel.modulate.a = 0.0
	mm_panel.scale = Vector2(0.94, 0.94)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(mm_panel, "modulate:a", 1.0, 0.18)
	tw.tween_property(mm_panel, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func mm_cancel() -> void:
	if not mm_on:
		return
	mm_on = false
	mm_panel.visible = false
	play_sfx("ui")
	if net_state == 1:
		ws.close()
		net_state = 0


func mm_tick(delta: float) -> void:
	if not mm_on:
		return
	mm_t += delta
	var dots := int(mm_t * 3.0) % 4
	mm_dots.text = ".".repeat(dots)
	if online_mode and net_state == 1:
		mm_title.text = "FINDING A MATCH"
		mm_status.text = net_status
		mm_bar.value = clampf(mm_t / 20.0, 0.0, 0.95)
		return
	if online_mode and net_state == 2:
		mm_title.text = "ROOM READY"
		mm_status.text = net_status
		mm_bar.value = 1.0
		if not mm_started and mm_t > 0.4:
			mm_started = true
			mm_go()
		return
	mm_bar.value = clampf(mm_t / 0.55, 0.0, 1.0)
	if not mm_started and mm_t >= 0.55:
		mm_started = true
		mm_go()


func mm_go() -> void:
	fading = true
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(mm_panel, "modulate:a", 0.0, 0.16)
	tw.tween_property(fade_rect, "color:a", 1.0, 0.16)
	tw.chain().tween_callback(func() -> void:
		mm_on = false
		mm_panel.visible = false
		start_game()
		fading = false)
	tw.chain().tween_property(fade_rect, "color:a", 0.0, 0.28)

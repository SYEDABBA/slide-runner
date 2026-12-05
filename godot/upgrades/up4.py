import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
if "func rt_search" in s:
    print("up4 already applied"); sys.exit(0)

def rep(old, new):
    global s
    assert s.count(old) == 1, old
    s = s.replace(old, new)

rep('["Race (bots)", "Race 3 AI racers to the 1200 m finish. Slipstream behind rivals, overtake for a boost, podium rewards."]',
    '["Race (online)", "Race real players to the 1200 m finish. If nobody is found in 20 seconds, labelled bots join. Slipstream, overtake, podium rewards. Time Trial option too."]')

rep('var race_slots := 3\n', '''var race_slots := 3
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
''')

rep('''func start_game() -> void:
''', '''func start_game() -> void:
	if cur_mode == 1 and not rt_go and not autotest:
		rt_search()
		return
''')

rep('''		setup_race()
		freeze_t = 3.4''', '''		setup_race()
		rt_go = false
		freeze_t = 3.4''')

rep('''	if net_state != 0:
		net_poll(delta)
	if ui_open != ""''', '''	if net_state != 0:
		net_poll(delta)
	rt_tick(delta)
	if ui_open != ""''')

# setup_race
rep('''	var used: Array = []
	var lanes := [-4.0, 4.0, -2.0, 2.0, 0.0, -5.2, 5.2]
	for i in range(race_slots):
		var n := bot_rig(rng.randi_range(0, 5))
		add_child(n)
		bots.append({"n": n, "name": pick_name(used), "lane": lanes[i], "u": lanes[i], "dist": 0.0, "sp": 20.0, "skill": 0.93 + rng.randf() * 0.07, "ph": rng.randf() * 6.0, "t": 0.0, "surge": 0.0, "ahead": false})
	hud_mode.text = "Room %s (%d bot rivals)" % [mode_room, race_slots]''', '''	var lanes := [-4.0, 4.0, -2.0, 2.0, 0.0, -5.2, 5.2]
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
	rt_key = ""''')

# update_bots sim vs net
rep('''		b["t"] += delta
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
		var bu: float = clampf(float(b["lane"]) + sin(float(b["t"]) * 0.8 + float(b["ph"])) * 1.5, -6.0, 6.0)''', '''		b["t"] += delta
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
		var bz: float = race_z0 - float(b["dist"])''')

rep('''func update_bots(delta: float) -> void:
''', '''func update_bots(delta: float) -> void:
	if rt_match and net_state == 2:
		rt_send_t -= delta
		if rt_send_t <= 0.0:
			rt_send_t = 0.1
			ws.send_text(JSON.stringify({"t": "rpos", "d": snappedf(dist, 0.1), "u": snappedf(u, 0.01)}))
''')

rep('''	hud_mode.text = "Place %d/4   %d m to go" % [rank, maxi(0, int(RACE_LEN - dist))]
	if dist >= RACE_LEN:''', '''	hud_mode.text = "Place %d/%d   %d m to go" % [rank, bots.size() + 1, maxi(0, int(RACE_LEN - dist))]
	if dist >= RACE_LEN:
		if rt_match and net_state == 2:
			ws.send_text(JSON.stringify({"t": "rpos", "d": RACE_LEN + 5.0, "u": u}))''')

rep('''		var bonus: int = [120, 70, 40, 20][place - 1]
		if place == 1:
			mode_score = int(best_mode[1]) + 1
		else:
			mode_score = 0
		game_over("RACE FINISHED: place %d of 4" % place, bonus, "Podium: " + lines + "\\n")''', '''		var bonus: int = [120, 70, 40, 20][place - 1]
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
			game_over("TIME TRIAL FINISHED", bonus, tnote + "\\n")
		else:
			if place == 1:
				mode_score = int(best_mode[1]) + 1
			else:
				mode_score = 0
			game_over("RACE FINISHED: place %d of %d" % [place, bots.size() + 1], bonus, "Podium: " + lines + "\\n")''')

# net handle
rep('''	elif tt == "full":
		net_status = "Room is full (8 players)."''', '''	elif tt == "online":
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
		net_status = "Room is full (8 players)."''')

rep('''	if tt == "joined":
		net_id = int(m.get("id", 0))''', '''	if tt == "joined":
		if rt_active:
			rt_send_queue()
		net_id = int(m.get("id", 0))''')

# room panel: remove bot teammate + bot custom match
rep('bb.text = "ADD BOT TEAMMATE"', 'bb.text = "RACE WITH ROOM"')
rep('bb.pressed.connect(room_bot_pressed)', 'bb.pressed.connect(room_race_pressed)')
rep('ct.text = "CUSTOM MATCH (bots fill empty slots; friends join by code):"', 'ct.text = "ROOM RACE: every friend taps RACE WITH ROOM (needs 2+ people in the room)."')
rep('''	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 6)
	for sz in [["SOLO", 0], ["1V1", 1], ["2V2", 3], ["4V4", 7]]:
		var b2 := Button.new()
		b2.text = String(sz[0])
		b2.add_theme_font_size_override("font_size", 20)
		b2.custom_minimum_size = Vector2(120, 52)
		b2.pressed.connect(start_custom_race.bind(int(sz[1])))
		crow.add_child(b2)
	room_box.add_child(crow)
''', '')

rep('net_status = "Connection failed. Bots mode."', 'net_status = "Connection failed."')
rep('net_status = "Server asleep or unreachable. Bots mode. Tap JOIN/CREATE to retry."', 'net_status = "Server asleep or unreachable. Tap JOIN/CREATE to retry."')
rep('net_status = "Disconnected. Bots mode. Tap JOIN/CREATE to retry."', 'net_status = "Disconnected. Tap JOIN/CREATE to retry."')

rep('''func room_bot_pressed() -> void:''', '''func room_race_pressed() -> void:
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
		var r := make_modal(room_panel.get_parent(), "FINDING REAL PLAYERS", 880, 520)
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
	rt_lbl.text = "%s\\nOnline now: %d    Waiting: %d\\n\\nIf nobody joins, labelled bots (not real players) join the race in %d s.\\nOr pick Time Trial." % [st, rt_online, rt_queued, left]
	if rt_t >= 20.0 and net_state != 1:
		rt_start_bots()
	elif rt_t >= 75.0:
		rt_start_bots()


func room_bot_pressed() -> void:''')

open(p, "w", encoding="utf-8").write(s)
print("up4 applied")

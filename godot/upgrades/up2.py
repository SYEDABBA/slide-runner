import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
if "func topup_fetch_cfg" in s:
    print("up2 already applied"); sys.exit(0)

def rep(old, new):
    global s
    assert s.count(old) == 1, old
    s = s.replace(old, new)

rep('''func open_store() -> void:
	store_msg = ""
	refresh_store()
	open_modal(store_panel)
''', '''func open_store() -> void:
	store_msg = ""
	refresh_store()
	open_modal(store_panel)
	topup_fetch_cfg()
''')

rep('''		var t1 := Label.new()
		t1.text = "DIAMOND PACKS (sandbox test packs, no real money)"
		t1.add_theme_font_size_override("font_size", 22)
		store_box.add_child(t1)
		for pk in PACKS:''', '''		var t1 := Label.new()
		t1.text = "DIAMOND PACKS (sandbox test packs, no real money)"
		if topup_on:
			t1.text = "BUY DIAMONDS (UPI / cards, secure checkout)"
		t1.add_theme_font_size_override("font_size", 22)
		store_box.add_child(t1)
		if topup_on:
			for tp in topup_packs:
				var thr := HBoxContainer.new()
				thr.add_theme_constant_override("separation", 8)
				thr.add_child(badge_icon(Color(0.4, 0.8, 1.0), "diamond", Color(1, 1, 1), 52.0))
				var tpb := store_btn("%s: %d diamonds  -  Rs %d" % [str(tp["name"]), int(tp["dia"]), int(tp["inr"])], topup_buy.bind(str(tp["id"])))
				tpb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				thr.add_child(tpb)
				store_box.add_child(thr)
			var chk := store_btn("I have paid - check my payment", topup_check)
			chk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			store_box.add_child(chk)
			var tnote := Label.new()
			tnote.text = "Diamonds are for in-game use only. No cash-out, no transfer."
			tnote.add_theme_font_size_override("font_size", 16)
			store_box.add_child(tnote)
		for pk in ([] if topup_on else PACKS):''')

rep('''func buy_pack(n: int) -> void:''', '''# ---- real top-up (Cashfree via relay server). OFF unless the server says enabled.
const TOPUP_BASE := "https://slide-runner-relay.onrender.com"
var topup_on := false
var topup_packs: Array = []
var topup_pending := ""
var topup_dev := ""


func topup_load() -> void:
	var c := ConfigFile.new()
	if c.load("user://topup.cfg") == OK:
		topup_pending = str(c.get_value("t", "pending", ""))
		topup_dev = str(c.get_value("t", "dev", ""))
	if topup_dev == "":
		topup_dev = "d%d%d" % [Time.get_ticks_usec(), randi() % 100000]
		topup_save()


func topup_save() -> void:
	var c := ConfigFile.new()
	c.set_value("t", "pending", topup_pending)
	c.set_value("t", "dev", topup_dev)
	c.save("user://topup.cfg")


func topup_req(path: String, method: int, body: String, cb: Callable) -> void:
	var h := HTTPRequest.new()
	h.timeout = 25.0
	add_child(h)
	h.request_completed.connect(func(_r: int, code: int, _hd: PackedStringArray, data: PackedByteArray) -> void:
		var j: Variant = JSON.parse_string(data.get_string_from_utf8())
		h.queue_free()
		cb.call(code, j if j is Dictionary else {}))
	var hd2 := PackedStringArray(["Content-Type: application/json"])
	if h.request(TOPUP_BASE + path, hd2, method, body) != OK:
		h.queue_free()
		cb.call(0, {})


func topup_fetch_cfg() -> void:
	topup_load()
	topup_req("/topup/config", HTTPClient.METHOD_GET, "", func(code: int, j: Dictionary) -> void:
		if code != 200:
			return
		var on := bool(j.get("enabled", false))
		var pk: Variant = j.get("packs", [])
		if on != topup_on and pk is Array:
			topup_on = on
			topup_packs = pk
			if is_instance_valid(store_box) and store_tab == 1:
				refresh_store())


func topup_buy(pack: String) -> void:
	store_msg = "Opening secure payment..."
	refresh_store()
	var uid := fb_uid if fb_uid != "" else topup_dev
	topup_req("/topup/create", HTTPClient.METHOD_POST, JSON.stringify({"pack": pack, "uid": uid}), func(code: int, j: Dictionary) -> void:
		if code == 200 and bool(j.get("ok", false)):
			topup_pending = str(j.get("order_id", ""))
			topup_save()
			store_msg = "Finish payment in the browser, then come back and tap 'I have paid'."
			OS.shell_open(str(j.get("pay_url", "")))
		else:
			store_msg = "Payment is not available right now. Try later."
		if is_instance_valid(store_box):
			refresh_store())


func topup_check() -> void:
	if topup_pending == "":
		store_msg = "No payment waiting."
		refresh_store()
		return
	store_msg = "Checking payment..."
	refresh_store()
	topup_req("/topup/claim?order_id=" + topup_pending.uri_encode(), HTTPClient.METHOD_GET, "", func(code: int, j: Dictionary) -> void:
		if code == 200 and bool(j.get("paid", false)):
			var n := int(j.get("dia", 0))
			if n > 0:
				dia += n
				save_settings()
			store_msg = "Payment received: +%d diamonds." % n if n > 0 else "That payment was already added."
			topup_pending = ""
			topup_save()
		elif code == 200:
			store_msg = "Payment not completed yet (%s)." % str(j.get("status", ""))
		else:
			store_msg = "Could not check right now. Try again."
		if is_instance_valid(store_box):
			refresh_store())


func buy_pack(n: int) -> void:''')
open(p, "w", encoding="utf-8").write(s)
print("up2 applied")

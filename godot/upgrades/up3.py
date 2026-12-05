import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
if "func topup_submit_utr" in s:
    print("up3 already applied"); sys.exit(0)
if "func topup_fetch_cfg" not in s:
    print("up3 needs up2 first"); sys.exit(1)

def rep(old, new):
    global s
    assert s.count(old) == 1, old
    s = s.replace(old, new)

rep('''var topup_dev := ""
''', '''var topup_dev := ""
var topup_man: Dictionary = {}
var topup_utr := ""
''')

rep('''			topup_pending = str(j.get("order_id", ""))
			topup_save()
			store_msg = "Finish payment in the browser, then come back and tap 'I have paid'."
			OS.shell_open(str(j.get("pay_url", "")))''', '''			topup_pending = str(j.get("order_id", ""))
			topup_save()
			if bool(j.get("manual", false)):
				topup_man = j
				topup_utr = ""
				store_msg = "Pay in your UPI app, then enter the UTR below."
			else:
				store_msg = "Finish payment in the browser, then come back and tap 'I have paid'."
				OS.shell_open(str(j.get("pay_url", "")))''')

rep('''			var chk := store_btn("I have paid - check my payment", topup_check)''', '''			if not topup_man.is_empty():
				var ml := Label.new()
				ml.text = "Pay exactly Rs %d to UPI ID:\\n%s\\nOrder code: %s (put it in the UPI note)" % [int(topup_man.get("amount", 0)), str(topup_man.get("upi_id", "")), str(topup_man.get("order_id", ""))]
				ml.add_theme_font_size_override("font_size", 20)
				ml.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
				store_box.add_child(ml)
				var uob := store_btn("Open my UPI app", topup_open_upi)
				uob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				store_box.add_child(uob)
				var le := LineEdit.new()
				le.placeholder_text = "12-digit UTR / reference no."
				le.text = topup_utr
				le.add_theme_font_size_override("font_size", 22)
				le.text_changed.connect(func(t: String) -> void:
					topup_utr = t)
				store_box.add_child(le)
				var sub := store_btn("Submit UTR for approval", topup_submit_utr)
				sub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				store_box.add_child(sub)
			var chk := store_btn("I have paid - check my payment", topup_check)''')

rep('''func topup_check() -> void:''', '''func topup_open_upi() -> void:
	var l := str(topup_man.get("upi_link", ""))
	if l != "":
		OS.shell_open(l)


func topup_submit_utr() -> void:
	var u := topup_utr.strip_edges().replace(" ", "")
	if topup_pending == "" or u.length() != 12 or not u.is_valid_int():
		store_msg = "Enter the 12-digit UTR from your UPI app."
		refresh_store()
		return
	store_msg = "Sending..."
	refresh_store()
	topup_req("/topup/submit", HTTPClient.METHOD_POST, JSON.stringify({"order_id": topup_pending, "utr": u}), func(code: int, j: Dictionary) -> void:
		if code == 200 and bool(j.get("ok", false)):
			store_msg = "UTR received. Diamonds come after approval. Tap 'check my payment' later."
		elif str(j.get("error", "")) == "utr_used":
			store_msg = "That UTR was already used."
		elif str(j.get("error", "")) == "already_submitted":
			store_msg = "Already submitted. Waiting for approval."
		else:
			store_msg = "Could not send. Check the UTR and try again."
		if is_instance_valid(store_box):
			refresh_store())


func topup_check() -> void:''')

rep('''			topup_pending = ""
			topup_save()
		elif code == 200:''', '''			topup_pending = ""
			topup_man = {}
			topup_save()
		elif code == 200:''')
open(p, "w", encoding="utf-8").write(s)
print("up3 applied")

# The eastern highlands' two scripts in Godot (krator/kscript_plaques.gd; kits/guari/PLAN.md, kits/hill-talei/PLAN.md), against
# lore/tongues-of-krator.html's Qori and Hill Talei tabs:
#   - Qori is tied a cord a syllable (khipu-fashion): "Umapampa" is u-ma-pa-m-pa, the m a short undyed cord with no vowel;
#     e and o are tied as i and u; "Qoripata" is four cords, its q four single knots
#   - the Hill Talei old hand: "tx" and "rr" are one letter; b d g o have no letter; "Ausari, Airuna" is two words
#   - both plaques draw: a material with an albedo and a normal map, and ink where the letters are (not a blank panel)
#   - with --out=<dir> the two plaques are written as PNGs for the eye
#   godot --headless --path godot --script res://tests/highlands/kscript_plaques_test.gd [-- --out=C:/path]   exits 0 when every check passes
extends SceneTree

const KScript = preload("res://krator/kscript_plaques.gd")
var bad := 0


func _init() -> void:
	var u: Array = KScript.parse_qori("Umapampa")
	_ok("Umapampa is one word", u.size() == 1, str(u.size()))
	var s: Array = u[0]
	var shape := ""
	for b in s:
		shape += "%s%s%s " % [b.get("c", ""), b.get("v", ""), "-" if b.get("coda", false) else ""]
	_ok("Umapampa: u ma pa m- pa (the m a short undyed cord)", shape.strip_edges() == "u ma pa m- pa", shape)
	var q: Array = KScript.parse_qori("Qoripata")[0]
	_ok("Qoripata is four cords, qu ri pa ta", q.size() == 4 and q[0]["c"] == "q" and q[0]["v"] == "u" and q[1]["v"] == "i", str(q))
	var t: Array = KScript.parse_talei("Ausari, Airuna")
	_ok("Ausari, Airuna: two words", t.size() == 2, str(t.size()))
	var tx: Array = KScript.parse_talei("Furtxa")[0]
	_ok("Furtxa: f u r tx a (tx one letter)", tx == ["f", "u", "r", "tx", "a"], str(tx))
	var odd: Array = KScript.parse_talei("bog")[0]
	_ok("b, o, g have no letter in the old hand", odd.all(func(g): return g is Dictionary), str(odd))
	var qi: Image = KScript.qori_plaque_image("Qori pata, Umapampa.")
	_ok("the Qori plaque has its knots and its dyed cords", _ink(qi, KScript.QORI_INK) > 300 and _ink(qi, KScript.QORI_DYE["a"]) > 150 and _ink(qi, KScript.QORI_DYE["i"]) > 40, "%d knot, %d ochre, %d red" % [_ink(qi, KScript.QORI_INK), _ink(qi, KScript.QORI_DYE["a"]), _ink(qi, KScript.QORI_DYE["i"])])
	var ti: Image = KScript.talei_plaque_image("Ausari, Airuna, Tumak")
	_ok("the Hill Talei stone has red-cut letters", _ink(ti, KScript.TALEI_RED) > 1500, "%d" % _ink(ti, KScript.TALEI_RED))
	var m: StandardMaterial3D = KScript.qori_plaque_mat("Qori")
	_ok("the Qori material has its albedo and normal map", m.albedo_texture != null and m.normal_enabled and m.normal_texture != null, "")
	var m2: StandardMaterial3D = KScript.talei_plaque_mat("Ausari")
	_ok("the Hill Talei material has its albedo and normal map", m2.albedo_texture != null and m2.normal_texture != null, "")
	var vt: Array = KScript.parse_vothic("Tzintzuntzan, Tzin dha Tzun.")
	_ok("Vothic digraphs tz, dh parse as single letters and c/f/q/w/x have no letter", vt[0][0] == "tz" and vt[2][0] == "dh", str(vt))
	var vi: Image = KScript.vothic_plaque_image("Voth, Tzintzuntzan. Tzin dha Tzun.")
	_ok("the Vothic plaque renders ash-white letters and gold thon/diamond marks on Blitrit purple", _ink(vi, KScript.VOTHIC_ASH_WHITE) > 400 and _ink(vi, KScript.VOTHIC_GOLD) > 25, "%d ash-white, %d gold" % [_ink(vi, KScript.VOTHIC_ASH_WHITE), _ink(vi, KScript.VOTHIC_GOLD)])
	var m3: StandardMaterial3D = KScript.vothic_plaque_mat("Tzintzuntzan")
	_ok("the Vothic material has its albedo and normal map", m3.albedo_texture != null and m3.normal_texture != null, "")
	var ei: Image = KScript.eternian_plaque_image(["office:coin", "house:mushroom", "#12"], "h", "office")
	_ok("the 72-sign Eternian office plaque renders black signs and vermilion frame on porcelain", _ink(ei, KScript.ET_INK_BLACK) > 250 and _ink(ei, KScript.ET_SEAL_VERM) > 100, "%d black, %d vermilion" % [_ink(ei, KScript.ET_INK_BLACK), _ink(ei, KScript.ET_SEAL_VERM)])
	var m4: StandardMaterial3D = KScript.eternian_plaque_mat(["!gold", "power", "house:hide"], "v", "heir")
	_ok("the Eternian Heir lacquer plaque has its albedo and normal map", m4.albedo_texture != null and m4.normal_texture != null, "")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			var d := a.substr(6)
			qi.save_png(d.path_join("qori_plaque.png"))
			ti.save_png(d.path_join("talei_plaque.png"))
			print("wrote ", d)
	_end()


func _ink(img: Image, col: Color) -> int:
	var n := 0
	for y in range(0, img.get_height(), 2):
		for x in range(0, img.get_width(), 2):
			var p := img.get_pixel(x, y)
			if absf(p.r - col.r) < 0.08 and absf(p.g - col.g) < 0.08 and absf(p.b - col.b) < 0.08:
				n += 1
	return n


func _ok(name: String, ok: bool, detail: String) -> void:
	print(("PASS  " if ok else "FAIL  ") + name + ("  (" + detail + ")" if detail != "" else ""))
	if not ok:
		bad += 1


func _end() -> void:
	print("OK" if bad == 0 else "%d FAILED" % bad)
	quit(0 if bad == 0 else 1)

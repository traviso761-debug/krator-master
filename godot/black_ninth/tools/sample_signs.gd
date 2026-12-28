extends RefCounted
## THE HOUSE'S WRITING, on the turntable: every kind of board a sign can stand on, and two pages (tools/see.sh, or
## godot --script res://sanctum/tools/see_part.gd -- --of=res://black_ninth/tools/sample_signs.gd:wall --zone=res://black_ninth/bn_orn.gd). For checking that it can be read.

const Kit := preload("res://sanctum/sn_kit.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")


static func wall(k: Kit) -> void:
	var m: RefCounted = Engine.get_meta("bn_mats")
	var on: Array = ["wood", "stone", "bone", "cloth", "paper", "red"]
	var words: Array = ["library", "counting", "sande", "mande", "nainth", "tea"]
	k.bx("n.bas", -1.6, -0.1, -0.1, 1.6, 1.7, 0.0, 0.0)
	for j in 6:
		var x := -1.05 + 1.05 * (j % 3)
		var y := 0.15 + 0.42 * (j / 3)
		k.panel(BnMats.sign(m, words[j], Vector2(0.92, 0.30), on[j]), Vector3(x - 0.46, y, 0.02), Vector3(x + 0.46, y, 0.02), Vector3(x + 0.46, y + 0.30, 0.02), Vector3(x - 0.46, y + 0.30, 0.02), Vector3.BACK)
	for j in 3:
		var x := -0.8 + 0.8 * j
		k.panel(BnMats.page(m, "try%d" % j, Vector2(0.36, 0.52), 9 + 4 * j, 11.0 + j, {}), Vector3(x - 0.18, 1.0, 0.02), Vector3(x + 0.18, 1.0, 0.02), Vector3(x + 0.18, 1.52, 0.02), Vector3(x - 0.18, 1.52, 0.02), Vector3.BACK)

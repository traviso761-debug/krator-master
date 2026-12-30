extends RefCounted
## STRONGBOW DELVE GEAR & SALVAGE GOODS (2026-12-30).
## Weights are real and govern the Burned Run's weight-breaking floor crust (70 kg body + inv.gross_kg() vs 95 kg crust!).

const Kit := preload("res://sanctum/sn_kit.gd")
const Goods := preload("res://sanctum/sn_goods.gd")
const SbiMats := preload("res://strongbow/inside/sbi_mats.gd")
const Words := preload("res://strongbow/inside/sbi_words.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KItemModels := preload("res://krator/items/kitem_models.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")

const PRE := "sb_"
const KEYS := ["brz", "wood", "iron", "parch"]
const BROUGHT := ["sb_oil_lantern", "sb_rope_coil", "sb_bean_ration"]
static var ITEMS := _items()

## [id, name, kg, category, stuff, stack, description, {read}]
const LIST := [
	["oil_lantern", "brass oil lantern", 0.9, "tool", "metal", 1, "Tin hood, sesame oil, braided wick. In stale air the flame drops to a low blue bead before your lungs notice."],
	["cold_lamp", "devisers' cold lamp", 0.7, "tool", "glass", 1, "A hired splinter of moonglass in a brass cage. Steady in any draught, and it will not tell you when the air has gone bad."],
	["deviser_mask", "devisers' felt hat & mask", 0.6, "gear", "cloth", 1, "Boiled felt steeped in vinegar and lime. Signed out against a bond at the Licence Gate. Lets you breathe across a stale gallery."],
	["rope_coil", "coiled yak-hair rope", 3.2, "tool", "cloth", 2, "Thirty metres of three-strand black hair, knotted every span for wet stone and burned shafts."],
	["bean_ration", "sack of yellow beans", 1.2, "food", "food", 4, "Grown in the narrow strip on T3 where the brink mirrors hit the soil. Tastes of dust and warm stone."],
	["licence_chit", "stamped licence chit", 0.02, "paper", "paper", 1, "Stiff linen card stamped with the Rare Devisers' iron mark and the Sultan's Fifth. Without it the lift guards keep your boots on the deck.", {"title": "Terrace Three Salvage Licence", "pages": ["GRANTED AT THE LICENCE GATE · TERRACE THREE\n\nOne bearer, one lantern, one pack. All sealed pieces from the drums below must pass the Register before the lift. The Sultan takes a fifth; the House takes the reading of it.\n\nNo iron may be broken off the white stack."], "note": "Fourteen names on the page ahead of yours have been crossed out with one dry stroke — all listed as bound for Godshearth."}],
	["glaze_cup", "washed celadon cup", 0.18, "salvage", "clay", 1, "Turned thin and washed clean before it was set upside down on the white stack's table. Eight hundred years of soot outside; not a speck on the glaze."],
	["silver_ewer", "gihon silver ewer", 14.5, "salvage", "metal", 1, "Cast thick in the old mint weight of Gihon, dented on one shoulder where a crate pinned it during the flight back into the cliff."],
	["gihon_bullion", "sealed bullion box", 42.0, "salvage", "metal", 1, "Forty-two kilos of hammered silver bars wrapped in oiled linen inside an iron-strapped box. Too heavy by itself for any charred joist."],
	["bronze_standard", "cast bronze standard", 22.0, "salvage", "metal", 1, "No crest left — only the socket and three ring collars of heavy bronze, carried up from the plain when Gihon ran for the rock."],
	["cold_cell", "frosted ancient cell", 12.0, "salvage", "metal", 1, "Seamless pale casing, cold enough to numb bare knuckles through wool. The Register pays a year's wages for one unbroken."],
	["carter_ledger", "carter's waybill", 0.3, "paper", "paper", 1, "Oiled cloth book pulled from a crushed carriage locker. Lists salt, hides, and three crates for the paymaster's stove that were never lit.", {"title": "Terminus Locker Waybill", "pages": ["SOUTH LINE · LAST CLEARANCE\n\nFourteen carts unloaded at Platform Two. Two bales of yak wool, six casks of oil, one sealed box for the Third Terrace.\n\nNote in the margin: The paymaster's stove in the cliff post was laid with dry cedar and never had a match put to it."], "note": "Written in the small straight hand of the Terminus clerks before the west arch came down."}],
	["brass_seal", "terminus brass stamp", 4.5, "salvage", "metal", 1, "Heavy cast bronze freight stamp from the carters' locker, worn smooth on the handle."],
	["yak_line", "length of king's rope", 2.4, "salvage", "cloth", 1, "Black yak-hair braid, three fingers thick — the same weave the Black Ninth sells down the pass, worn flat on one side."],
	["gihon_dispatch", "sealed Gihon dispatch tube", 0.25, "paper", "paper", 1, "A waxed copper-capped reed tube sealed with the council mark of Gihon, addressed to the Rare Devisers' Factor on Terrace Three. Only carried when the `quest.gihon_messenger` quest flag is active.", {"title": "Sealed Dispatch From Gihon", "pages": ["TO THE FACTOR OF THE RARE DEVISERS · STRONGBOW TERRACE THREE\n\nBy hand of bearer. The eastern caravan accounts are settled through the autumn toll; confirm receipt of the tenth brink-mirror tally and keep the upper register open for our spring assay."], "note": "The wax is still sharp; this tube is only issued when the Gihon Messenger quest flag is set."}],
]


static func _items() -> Dictionary:
	var out := {}
	for q: Array in LIST:
		out[PRE + str(q[0])] = {"n": q[1], "kg": q[2], "cat": q[3], "mat": q[4], "stack": q[5], "say": q[6]}
		if q.size() > 7:
			out[PRE + str(q[0])]["read"] = q[7]
	return out


static func materials(mats: Object) -> void:
	Goods.materials(mats)
	SbiMats.materials(mats)


static func register(mats: Object) -> void:
	Goods._mats = mats
	for id: String in ITEMS:
		var q: Dictionary = ITEMS[id]
		KItems.register(id, {"n": q["n"], "kg": q["kg"], "cat": q["cat"], "mat": q["mat"], "stack": q["stack"], "say": q["say"]})
		KItemModels.register(id, model.bind(id, mats))


static func furnish(z: Node3D) -> void:
	var id := str(z.get("id"))
	var holds: Array = []
	for q: Dictionary in Words.table(id, "HOLDS", []):
		var p: Vector3 = q["p"]
		holds.append(q.merged({"p": [p.x, p.y, p.z]}, true))
	if not holds.is_empty():
		Goods.furnish_list(z, holds)
	for q: Array in Words.table(id, "LIES", []):
		lay(z, PRE + str(q[0]), int(q[6]) if q.size() > 6 else 1, Vector3(q[1], q[2], q[3]), deg_to_rad(float(q[4])), str(q[5]) if q.size() > 5 else "")


static func open_up(zones: Dictionary, wood: Node) -> void:
	Goods.open_up(zones, wood, PRE)


static func lay(z: Node3D, item: String, n: int, at: Vector3, yaw: float, sub := "", up := Vector3.UP) -> Dictionary:
	return Goods.lay(z, item, n, at, yaw, sub, up)


static func model(id: String, mats: Object) -> Node3D:
	var k := Kit.new()
	draw(id.trim_prefix(PRE), k)
	var n := Node3D.new()
	n.name = id
	k.build(n, mats, null, 1)
	var foot := KItemThumbs.bounds(n).position.y
	for c: Node in n.get_children():
		if c is GeometryInstance3D:
			(c as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		(c as Node3D).position.y -= foot
	return n


static func draw(id: String, k: Kit) -> void:
	match id:
		"oil_lantern":
			k.lathe("sb.brz", PackedVector2Array([Vector2(0, 0), Vector2(0.075, 0), Vector2(0.08, 0.04), Vector2(0.055, 0.05), Vector2(0.055, 0.16), Vector2(0.09, 0.19), Vector2(0, 0.24)]), 12)
			k.lathe("sb.flame", PackedVector2Array([Vector2(0, 0.06), Vector2(0.032, 0.09), Vector2(0, 0.14)]), 8)
		"cold_lamp":
			k.lathe("sb.brz", PackedVector2Array([Vector2(0, 0), Vector2(0.06, 0), Vector2(0.06, 0.03), Vector2(0.05, 0.17), Vector2(0, 0.21)]), 10)
			k.lathe("sb.coldlamp", PackedVector2Array([Vector2(0, 0.04), Vector2(0.038, 0.07), Vector2(0.036, 0.14), Vector2(0, 0.16)]), 10)
		"deviser_mask":
			k.lathe("sb.felt", PackedVector2Array([Vector2(0, 0), Vector2(0.16, 0.01), Vector2(0.11, 0.04), Vector2(0.10, 0.14), Vector2(0, 0.16)]), 14)
			k.bx("sb.brz", -0.05, 0.04, 0.08, 0.05, 0.10, 0.13, 0.005)
		"rope_coil", "yak_line":
			var key := "sb.rope.y" if id == "yak_line" else "sb.rope.m"
			for r in 3:
				var rad := 0.07 + float(r) * 0.025
				var pts := PackedVector3Array()
				for j in 13:
					var a := TAU * float(j) / 12.0
					pts.append(Vector3(cos(a) * rad, 0.016, sin(a) * rad))
				k.tube(key, pts, 0.012, 5)
		"bean_ration":
			k.lathe("sb.sack", PackedVector2Array([Vector2(0, 0), Vector2(0.11, 0.02), Vector2(0.12, 0.14), Vector2(0.05, 0.24), Vector2(0, 0.26)]), 10)
		"glaze_cup":
			# Inverted washed celadon cup — rim resting cleanly on the boards!
			k.lathe("sb.cup", PackedVector2Array([Vector2(0.048, 0.0), Vector2(0.046, 0.050), Vector2(0.032, 0.078), Vector2(0.0, 0.080)]), 16)
		"silver_ewer":
			k.lathe("sb.silver", PackedVector2Array([Vector2(0, 0), Vector2(0.11, 0), Vector2(0.16, 0.16), Vector2(0.08, 0.30), Vector2(0.10, 0.38), Vector2(0.06, 0.42), Vector2(0, 0.40)]), 16)
		"gihon_bullion":
			k.bx("sb.iron", -0.22, 0.0, -0.15, 0.22, 0.18, 0.15, 0.012)
			k.bx("sb.silver", -0.18, 0.17, -0.11, 0.18, 0.21, 0.11, 0.008)
		"bronze_standard":
			k.lathe("sb.brz", PackedVector2Array([Vector2(0, 0), Vector2(0.06, 0), Vector2(0.04, 0.26), Vector2(0.14, 0.34), Vector2(0.14, 0.40), Vector2(0.04, 0.44), Vector2(0, 0.56)]), 14)
		"cold_cell":
			k.lathe("sb.frost.vessel", PackedVector2Array([Vector2(0, 0), Vector2(0.12, 0), Vector2(0.13, 0.26), Vector2(0.09, 0.32), Vector2(0, 0.34)]), 16)
		"brass_seal":
			k.lathe("sb.brz", PackedVector2Array([Vector2(0, 0), Vector2(0.08, 0), Vector2(0.08, 0.03), Vector2(0.03, 0.06), Vector2(0.035, 0.16), Vector2(0, 0.18)]), 12)
		_:
			k.bx("sb.parch", -0.10, 0.0, -0.14, 0.10, 0.025, 0.14, 0.003)

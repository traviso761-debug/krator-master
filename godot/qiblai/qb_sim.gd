extends Node
## Embodied Qiblai Prismarchy Kora Pilgrimage, Avenues, Monasteries & Oilfield Sim (`godot/qiblai/qb_sim.gd`).
## Populates Qiblai's Sacred Precinct & Gate Markets with ~110 living monks, pilgrims, healers, guards & citizens!

const Kit := preload("res://sanctum/sn_kit.gd")
const QbMats := preload("res://qiblai/qb_mats.gd")
const Parts := preload("res://qiblai/qb_parts.gd")

var money := {"decree_treasury": 9500.0, "monasteries": 3200.0, "oil_guild": 2400.0, "pilgrim_waqf": 1800.0}
var initial_sum := 0.0
var kora_turns := 0
var oil_barrels := 0.0
var population := 480
var sim_time := 0.0
var crowd: KratorSimCrowd = null
var _acc := 0.0
var _kora_cits: Array = []
var _robed_walkers: Array = []
var _robed_root: Node3D = null

const VENUE_PLACES := {
	"transshipment_caravanserai": {"name": "Catch Tank-Wagon & Camel Transshipment Caravanserai", "kind": "transshipment_yard",
		"role": "warehouse", "store": "oil_barrels", "tiers": ["caravaneer", "town"]},
	"magistrate_court": {"name": "Prismatic Council Magistrate Tribunal", "kind": "magistrate_court", "role": "civic",
		"tiers": ["priest", "town"]},
	"order_chapterhouse": {"name": "Order of Historians HM-03 Saffron Spoke Monastery", "kind": "order_chapterhouse",
		"role": "religious", "tiers": ["monk_gold", "monk_gold"]},
	"mercenary_bourse": {"name": "Two Horns Muster Court (Mercenary Bourse #6-South)", "kind": "mercenary_bourse", "role": "hall",
		"tiers": ["hired_musketeer", "askari"]},
}
var places: Array = []


func setup(host: Node3D, base_y: float) -> void:
	initial_sum = 0.0
	for v: Variant in money.values():
		initial_sum += float(v)
	_kora_cits.clear()
	var y_pr := base_y - 2.20   # Y_PRECINCT = -1898.40
	var tiers := ["monk_red", "monk_gold", "monk_teal", "monk_violet", "priest", "town"]

	# 1. Kora Square Circumambulation Pilgrims & Monks (32 walkers along Kora ring & Temple approach!)
	for i in range(32):
		var a := float(i) * TAU / 32.0
		var r := 49.5 + float(i % 4) * 2.2
		var p0 := Vector3(sin(a) * r, base_y + 0.1, cos(a) * r)
		var a_next := a + 0.52
		var p1 := Vector3(sin(a_next) * r, base_y + 0.1, cos(a_next) * r)
		_kora_cits.append({"tier": tiers[i % tiers.size()], "home": p0, "work": p1})

	# 2. Hero Sightline Monks, Pilgrims & Healers (clearly visible walking the Temple approach, Kora Hero Wheels, South Avenue, Saffron Gate & White Lily Court!)
	var hero_walkers := [
		# Rainbow Temple South Approach & Kora Square (visible in shots 03, 04, 08, 09!)
		[Vector3(3.5, base_y + 0.1, 42.0),  Vector3(-3.5, base_y + 0.1, 36.5), "monk_red"],
		[Vector3(-4.2, base_y + 0.1, 45.5), Vector3(2.8, base_y + 0.1, 39.0),  "monk_gold"],
		[Vector3(9.5, base_y + 0.1, 46.0),  Vector3(16.0, base_y + 0.1, 49.0), "priest"],
		[Vector3(-9.5, base_y + 0.1, 59.5), Vector3(-2.0, base_y + 0.1, 61.5), "monk_teal"],
		[Vector3(-15.5, base_y + 0.1, 60.5),Vector3(-7.0, base_y + 0.1, 62.5), "monk_gold"],
		[Vector3(6.0, base_y + 0.1, 62.0),  Vector3(18.0, base_y + 0.1, 62.5), "monk_violet"],
		# South Cardinal Avenue under Parabolic Arch (visible in shots 10, 11!)
		[Vector3(-2.2, y_pr + 0.1, 198.0),  Vector3(-2.2, y_pr + 0.1, 178.0),  "monk_teal"],
		[Vector3(2.4, y_pr + 0.1, 192.0),   Vector3(2.4, y_pr + 0.1, 170.0),   "monk_gold"],
		[Vector3(-3.8, y_pr + 0.1, 184.0),  Vector3(-1.2, y_pr + 0.1, 162.0),  "town"],
		[Vector3(1.6, y_pr + 0.1, 172.0),   Vector3(1.6, y_pr + 0.1, 152.0),   "priest"],
		# Saffron Parabolic Gate Approach (visible in shots 18, 19!)
		[Vector3(92.0, y_pr + 0.1, -92.0),  Vector3(99.0, y_pr + 0.1, -99.0),  "monk_gold"],
		[Vector3(96.5, y_pr + 0.1, -94.0),  Vector3(103.0, y_pr + 0.1, -101.0),"monk_red"],
		# White Lily Hospital Physic Garden Courtyard (visible in shots 20, 30!)
		[Vector3(-114.0, y_pr + 1.0, -114.0), Vector3(-118.0, y_pr + 1.0, -121.0), "priest"],
		[Vector3(-119.0, y_pr + 1.0, -113.0), Vector3(-113.0, y_pr + 1.0, -119.0), "town"],
	]
	for hw: Array in hero_walkers:
		_kora_cits.append({"tier": str(hw[2]), "home": hw[0], "work": hw[1]})
	for wi in range(8):
		var side := float(wi % 4) * PI * 0.5
		var b := Basis(Vector3.UP, side)
		var sx := -1.0 if wi < 4 else 1.0
		var p0 := b * Vector3(sx * 16.5, base_y + 0.1, 61.5)
		var p1 := b * Vector3(sx * 32.0, base_y + 0.1, 63.5)
		_kora_cits.append({"tier": tiers[wi % 4], "home": p0, "work": p1})

	# 3. All 4 Cardinal Processional Avenues (24 monks, pilgrims & merchants walking toward the Rainbow Temple!)
	var ave_tiers := ["monk_teal", "monk_gold", "monk_red", "monk_violet"]
	for side_i in range(4):
		var b := Basis(Vector3.UP, float(side_i) * PI * 0.5)
		for k_i in range(6):
			var lane_x := (-3.6 + float(k_i % 3) * 3.6) + (0.6 if k_i >= 3 else -0.6)
			var z0 := 102.0 + float(k_i) * 18.0
			var z1 := z0 + (18.0 if k_i % 2 == 0 else -16.0)
			var p0 := b * Vector3(lane_x, y_pr + 0.1, z0)
			var p1 := b * Vector3(lane_x, y_pr + 0.1, z1)
			_kora_cits.append({"tier": ave_tiers[side_i] if k_i % 2 == 0 else "town", "home": p0, "work": p1})

	# 4. All 8 Monastery Courtyards & Thresholds (24 Order-matched monks, healers & scholars!)
	var mon_spots := [
		# Saffron History Monks Gate (+116, -116): golden-saffron historians walking the approach & courtyard!
		[Vector3(98.0, y_pr + 0.1, -98.0), Vector3(106.0, y_pr + 0.1, -106.0), "monk_gold"],
		[Vector3(114.0, y_pr + 1.0, -112.0), Vector3(120.0, y_pr + 1.0, -118.0), "monk_gold"],
		[Vector3(104.0, y_pr + 0.1, -100.0), Vector3(92.0, y_pr + 0.1, -90.0), "priest"],
		# White Lily Hospital (-116, -116): healers & patients walking the Physic Garden courtyard!
		[Vector3(-112.0, y_pr + 1.0, -112.0), Vector3(-120.0, y_pr + 1.0, -114.0), "priest"],
		[Vector3(-118.0, y_pr + 1.0, -120.0), Vector3(-112.0, y_pr + 1.0, -122.0), "priest"],
		[Vector3(-106.0, y_pr + 0.1, -106.0), Vector3(-96.0, y_pr + 0.1, -96.0), "town"],
		# Green Viridian Tea (+116, +116): viridian tea monks tending courtyard paths!
		[Vector3(114.0, y_pr + 1.0, 114.0), Vector3(122.0, y_pr + 1.0, 122.0), "monk_green"],
		[Vector3(119.0, y_pr + 1.0, 112.0), Vector3(113.0, y_pr + 1.0, 118.0), "monk_green"],
		# Blue Azure Dream (-116, +116): lapis dream-monks walking the solid side cloister walks cleanly OUTSIDE the cobalt reflecting pool!
		[Vector3(-124.0, y_pr + 1.0, 108.0), Vector3(-130.0, y_pr + 1.0, 114.0), "monk_blue"],
		[Vector3(-108.0, y_pr + 1.0, 124.0), Vector3(-114.0, y_pr + 1.0, 130.0), "monk_blue"],
		# Turquoise South (0, +144): monks walking courtyard & bridge!
		[Vector3(-16.0, y_pr + 1.0, 134.0), Vector3(-22.0, y_pr + 1.0, 148.0), "monk_teal"],
		[Vector3(16.0, y_pr + 1.0, 134.0), Vector3(22.0, y_pr + 1.0, 148.0), "monk_teal"],
		# Gold East (+144, 0): monks turning the great prayer wheel!
		[Vector3(134.0, y_pr + 1.0, 16.0), Vector3(148.0, y_pr + 1.0, 22.0), "monk_gold"],
		[Vector3(134.0, y_pr + 1.0, -16.0), Vector3(148.0, y_pr + 1.0, -22.0), "monk_gold"],
		# Crimson North (0, -144): vigil monks!
		[Vector3(16.0, y_pr + 1.0, -134.0), Vector3(22.0, y_pr + 1.0, -148.0), "monk_red"],
		[Vector3(-16.0, y_pr + 1.0, -134.0), Vector3(-22.0, y_pr + 1.0, -148.0), "monk_red"],
		# Violet West (-144, 0): martial brothers drilling in West court!
		[Vector3(-136.0, y_pr + 1.0, -18.0), Vector3(-148.0, y_pr + 1.0, -12.0), "monk_violet"],
		[Vector3(-136.0, y_pr + 1.0, 18.0), Vector3(-148.0, y_pr + 1.0, 12.0), "monk_violet"],
	]
	for ms: Array in mon_spots:
		_kora_cits.append({"tier": str(ms[2]), "home": ms[0], "work": ms[1]})

	# 5. All 4 Corner Meditation Gardens (quiet contemplative walkers strictly on SOLID paved walkways — ZERO walking in water!)
	var garden_walkers := [
		[Vector3(162.0, y_pr + 0.1, -158.0), Vector3(178.0, y_pr + 0.1, -158.0), "monk_red"],
		# SE Lotus Water Garden: strictly along the wide West & North paved stone lakeside promenades (`x = 156.0` & `z = 156.0`)!
		[Vector3(156.2, y_pr + 0.1, 162.0),  Vector3(156.2, y_pr + 0.1, 188.0),  "monk_gold"],
		[Vector3(162.0, y_pr + 0.1, 156.2),  Vector3(188.0, y_pr + 0.1, 156.2),  "monk_teal"],
		[Vector3(-176.0, y_pr + 0.1, 165.0), Vector3(-165.0, y_pr + 0.1, 176.0), "monk_violet"],
		[Vector3(-168.0, y_pr + 0.1, -168.0), Vector3(-176.0, y_pr + 0.1, -166.0), "monk_violet"],
		[Vector3(-172.0, y_pr + 0.1, 186.0), Vector3(-186.0, y_pr + 0.1, 176.0), "monk_teal"],
	]
	for gw: Array in garden_walkers:
		_kora_cits.append({"tier": str(gw[2]), "home": gw[0], "work": gw[1]})

	# 6. Outer Lay Ring Avenues & Gate Markets (12 bustling lay townsfolk & merchants!)
	for side_i in range(4):
		var b := Basis(Vector3.UP, float(side_i) * PI * 0.5)
		for mi in range(3):
			var p0 := b * Vector3(-4.0 + float(mi) * 4.0, -1899.9, 244.0 + float(mi) * 32.0)
			var p1 := b * Vector3(-4.0 + float(mi) * 4.0, -1899.9, 266.0 + float(mi) * 30.0)
			_kora_cits.append({"tier": "town" if mi != 1 else "caravaneer", "home": p0, "work": p1})

	var city: Variant = host.get("city")
	_register_places(city.get("placed_lots") as Array if city is RefCounted else [], base_y)
	crowd = host.call("spawn_xanadu_crowd", _kora_cits, "QB")
	if crowd == null and bool(host.get("enable_crowd")) and city is RefCounted:
		var pr: RefCounted = city.get("precinct")
		if pr != null and pr.get("mats") is QbMats:
			_spawn_robed_pilgrims(host, pr.get("mats") as QbMats)


## Graceful, 100% PBR-textured sculpted robed monks, pilgrims, healers & townsfolk when full character `pieces/` are absent.
## Gives authentic human scale, Order robes, peaked pandit hats, staffs, prayer wheels & warm handheld night lanterns across the city!
func _spawn_robed_pilgrims(host: Node3D, mats: QbMats) -> void:
	_robed_root = Node3D.new()
	_robed_root.name = "QiblaiRobedPilgrims"
	add_child(_robed_root)
	_robed_walkers.clear()

	# Tier -> [robe_mat, shawl_mat, hat_mat, has_staff, has_lantern]
	var tier_style := {
		"monk_red":    ["w.cr", "qb.rug.go",    "b.cr",        true,  true],
		"monk_gold":   ["w.sf", "qb.order.blue","qb.gilt.m",   true,  true],
		"monk_green":  ["w.gr", "qb.rug.go",    "b.gr",        true,  false],
		"monk_teal":   ["w.tq", "qb.linen",     "b.tq",        false, true],
		"monk_blue":   ["w.bl", "qb.linen",     "b.bl",        false, true],
		"monk_violet": ["w.vi", "qb.rug.go",    "b.vi",        true,  false],
		"priest":      ["qb.linen", "qb.jade.cloth", "qb.wash",false, true],
		"town":        ["qb.timber", "qb.azure.cloth", "qb.plinth", false, false],
		"caravaneer":  ["qb.banco", "qb.rug.cr", "qb.timber",  true,  true],
	}
	# Pre-bake 1 mesh array per tier using `SnKit` + `QbMats` (100% PBR textured, ZERO untextured StandardMaterial3D!)
	var baked := {}
	for t_key: String in tier_style.keys():
		var st: Array = tier_style[t_key]
		var k := Kit.new()
		var robe_k := str(st[0])
		var shawl_k := str(st[1])
		var hat_k := str(st[2])
		# Graceful flared monastic chuba robe with organic waist cinch & wider draped hem (not a rigid pawn!)
		var robe_prof := PackedVector2Array([
			Vector2(0.36, 0.01), Vector2(0.31, 0.34), Vector2(0.24, 0.86),
			Vector2(0.20, 1.00), Vector2(0.25, 1.28), Vector2(0.22, 1.38), Vector2(0.085, 1.44),
		])
		k.lathe(robe_k, robe_prof, 12)
		# Asymmetrical draped monastic kasaya mantle over left shoulder + woven waist sash
		k.push(Transform3D(Basis(Vector3.BACK, 0.14), Vector3(-0.02, 0.0, 0.0)))
		k.taper(shawl_k, Parts.reg_poly(12, 0.26), 0.96, Parts.reg_poly(12, 0.23), 1.36, {"top": true})
		k.pop()
		k.prism("qb.gilt.m", Parts.reg_poly(12, 0.235), 0.92, 1.00)
		# Sleeved arms angled naturally (holding walking staff / brass prayer wheel / warm night lantern!)
		for sx: float in [-1.0, 1.0]:
			k.tube(robe_k, PackedVector3Array([
				Vector3(sx * 0.21, 1.32, -0.01),
				Vector3(sx * 0.24, 1.08, 0.08),
				Vector3(sx * 0.18, 0.96, 0.22),
			]), [0.072, 0.064, 0.050], 6, true)
			k.ball("qb.skin", Vector3(sx * 0.18, 0.96, 0.24), 0.048, 6)
		# Slender neck, sculpted head & organic hair/ceremonial headgear
		k.prism("qb.skin", Parts.reg_poly(8, 0.058), 1.41, 1.50, {"smooth": true})
		k.ball("qb.skin", Vector3(0.0, 1.58, 0.01), 0.112, 8, 1.12)
		if t_key.begins_with("monk_"):
			# Softly curved Himalayan monastic pandit hood/cap (organic silhouette!)
			var hood_prof := PackedVector2Array([
				Vector2(0.125, 1.62), Vector2(0.132, 1.69), Vector2(0.095, 1.78), Vector2(0.032, 1.83), Vector2(0.0, 1.85),
			])
			k.lathe(hat_k, hood_prof, 10)
		else:
			# Wide-brimmed Xanadu woven traveler hat
			var hat_prof := PackedVector2Array([
				Vector2(0.24, 1.65), Vector2(0.13, 1.69), Vector2(0.10, 1.77), Vector2(0.0, 1.79),
			])
			k.lathe(hat_k, hat_prof, 10)
		# Pilgrim walking staff (right hand) or brass hand prayer wheel / lantern (left hand)
		if bool(st[3]):
			k.prism("qb.timber", Parts.reg_poly(6, 0.022, 0.0, Vector2(0.24, 0.26)), 0.0, 1.78)
			k.ball("qb.gilt", Vector3(0.24, 1.82, 0.26), 0.042, 6)
		if bool(st[4]):
			k.ball("qb.lamp", Vector3(-0.22, 0.90, 0.30), 0.068, 6)
			k.prism("qb.bronze", Parts.reg_poly(6, 0.05, 0.0, Vector2(-0.22, 0.30)), 0.96, 1.00)
		var tmp := Node3D.new()
		k.build(tmp, mats, null, 1)
		var parts_arr: Array = []
		for ch in tmp.get_children():
			if ch is MeshInstance3D:
				parts_arr.append({"mesh": (ch as MeshInstance3D).mesh, "mat": (ch as MeshInstance3D).material_override})
		tmp.free()
		baked[t_key] = parts_arr

	# Place ~90 living pilgrims, monks & healers across ALL key precinct vistas, avenues, gardens & monasteries!
	for i in range(_kora_cits.size()):
		var it: Dictionary = _kora_cits[i]
		var t_key := str(it.get("tier", "town"))
		if not baked.has(t_key):
			t_key = "town"
		var p0: Vector3 = it["home"]
		var p1: Vector3 = it["work"]
		var phase := fposmod(float(i) * 0.37, 1.0)
		var pos := p0.lerp(p1, phase)
		# Ground accurately on Kora / Precinct / Monastery Plinth surface (feet flush on stone — ZERO floating!)
		var gy := float(host.call("surface_height_at", pos.x, pos.z))
		if absf(pos.y - gy) < 1.35:
			pos.y = maxf(pos.y - 0.10, gy)
		else:
			pos.y = gy
		var dir := (p1 - p0)
		dir.y = 0.0
		var ry := atan2(dir.x, dir.z) if dir.length() > 0.05 else 0.0
		var fig := Node3D.new()
		fig.name = "Pilgrim_%03d" % i
		var sc := 0.96 + 0.10 * sin(float(i) * 2.1)
		fig.transform = Transform3D(Basis(Vector3.UP, ry).scaled(Vector3(sc, sc, sc)), pos)
		for pd: Dictionary in (baked[t_key] as Array):
			var mi := MeshInstance3D.new()
			mi.mesh = pd["mesh"] as Mesh
			mi.material_override = pd["mat"] as Material
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			fig.add_child(mi)
		_robed_root.add_child(fig)
		_robed_walkers.append({"node": fig, "p0": Vector3(p0.x, pos.y, p0.z), "p1": Vector3(p1.x, pos.y, p1.z), "t": phase, "dir": 1.0, "spd": 0.045 + 0.02 * float(i % 4), "sc": sc})


func _register_places(lots: Array, base_y: float) -> void:
	places.clear()
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var vid := str(L.get("venue", ""))
		if vid == "" or not VENUE_PLACES.has(vid):
			continue
		var spec: Dictionary = VENUE_PLACES[vid]
		var fwd := Vector3(sin(float(L["ry"])), 0.0, cos(float(L["ry"])))
		var pos := Vector3(float(L["x"]), float(L["y"]), float(L["z"]))
		var door := pos + fwd * (float(L["d"]) * 0.5 + 3.0)
		var P := {"id": vid, "name": spec["name"], "kind": spec["kind"], "role": spec["role"], "key": L["key"], "kit": L["kit"],
			"lot_id": L["id"], "pos": pos, "door": door}
		if spec.has("store"):
			P["store"] = {str(spec["store"]): 0.0}
		places.append(P)
		for t_v: Variant in (spec["tiers"] as Array):
			_kora_cits.append({"tier": str(t_v), "home": Vector3(door.x + fwd.x * 10.0, base_y + 1.5, door.z + fwd.z * 10.0),
				"work": Vector3(door.x, base_y + 1.5, door.z)})


func place(vid: String) -> Dictionary:
	for P_v: Variant in places:
		if str((P_v as Dictionary)["id"]) == vid:
			return P_v
	return {}


func place_for_lot(lot_id: String) -> Dictionary:
	for P_v: Variant in places:
		if str((P_v as Dictionary)["lot_id"]) == lot_id:
			return P_v
	return {}


func step_sim(dt: float) -> void:
	sim_time += dt
	# Gentle living motion for sculpted pilgrims & monks walking Kora, avenues, gardens & monastery courtyards!
	for w_v: Variant in _robed_walkers:
		var w: Dictionary = w_v
		var nd: Node3D = w["node"] as Node3D
		if nd == null:
			continue
		var nt := float(w["t"]) + float(w["dir"]) * float(w["spd"]) * dt
		if nt >= 1.0:
			nt = 1.0
			w["dir"] = -1.0
		elif nt <= 0.0:
			nt = 0.0
			w["dir"] = 1.0
		w["t"] = nt
		var p0: Vector3 = w["p0"]
		var p1: Vector3 = w["p1"]
		var pos := p0.lerp(p1, nt)
		var dv := (p1 - p0) * float(w["dir"])
		var ry := atan2(dv.x, dv.z) if dv.length() > 0.05 else 0.0
		var sc := float(w["sc"])
		nd.transform = Transform3D(Basis(Vector3.UP, ry).scaled(Vector3(sc, sc, sc)), pos)
	_acc += dt
	if _acc >= 4.0:
		_acc -= 4.0
		kora_turns += 12
		oil_barrels += 3.5
		var yard := place("transshipment_caravanserai")
		if yard.has("store"):
			(yard["store"] as Dictionary)["oil_barrels"] = oil_barrels
		var tithe := 22.0
		var alms := 14.0
		var lamp_oil := 8.0
		money["oil_guild"] = float(money["oil_guild"]) - tithe - lamp_oil
		money["decree_treasury"] = float(money["decree_treasury"]) + tithe - alms
		money["monasteries"] = float(money["monasteries"]) + alms + lamp_oil * 0.5
		money["pilgrim_waqf"] = float(money["pilgrim_waqf"]) + lamp_oil * 0.5


func get_ledger_report() -> Dictionary:
	var s := 0.0
	for v: Variant in money.values():
		s += float(v)
	var err := absf(s - initial_sum)
	return {"ok": err <= 0.05, "max_err": err, "sum": s, "initial": initial_sum}

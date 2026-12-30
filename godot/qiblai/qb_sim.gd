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

	# 6. Populated Ceremonial Interiors: Quiet Attending Monks in the Grand Prismatic Council Chamber (`05`–`07`)
	#    & Tending White Lily Healers in the Luminous Patient Ward (`21`)! (Sultan's 9th Seat stays canonically EMPTY!)
	var y_cc := base_y + 3.62   # Council Chamber floor (-1892.58)
	var cc_monks := [
		# Attending Crimson, Gold, Turquoise, Blue, Violet & Green Order monks beside their thrones/prayer wheels!
		[Vector3(-7.4, y_cc, -6.2), Vector3(-6.2, y_cc, -5.0), "monk_red"],
		[Vector3(7.6, y_cc, -6.0),  Vector3(6.4, y_cc, -4.8),  "monk_gold"],
		[Vector3(-10.2, y_cc, 2.2), Vector3(-9.2, y_cc, 1.2),  "monk_violet"],
		[Vector3(10.2, y_cc, 2.4),  Vector3(9.0, y_cc, 1.4),   "monk_teal"],
		[Vector3(-5.8, y_cc, 8.8),  Vector3(-4.2, y_cc, 8.2),  "monk_blue"],
		[Vector3(5.8, y_cc, 8.6),   Vector3(4.4, y_cc, 8.0),   "monk_green"],
	]
	for cm: Array in cc_monks:
		_kora_cits.append({"tier": str(cm[2]), "home": cm[0], "work": cm[1], "interior_y": y_cc})

	# White Lily Hospital West Patient Ward (-116, -116 rotated +45°, local aisle x = -19.2, z = -10..+10 -> world coords!)
	var wh_basis := Basis(Vector3.UP, atan2(116.0, 116.0))
	var wh_orig := Vector3(-116.0, y_pr + 0.92, -116.0)
	for wi_h: Array in [[Vector3(-19.4, 0.0, -7.5), Vector3(-19.4, 0.0, -2.5), "priest"],
		[Vector3(-19.2, 0.0, 1.0), Vector3(-19.2, 0.0, 6.5), "priest"],
		[Vector3(-19.6, 0.0, 8.0), Vector3(-19.6, 0.0, 12.0), "town"]]:
		var wp0 := wh_orig + wh_basis * (wi_h[0] as Vector3)
		var wp1 := wh_orig + wh_basis * (wi_h[1] as Vector3)
		_kora_cits.append({"tier": str(wi_h[2]), "home": wp0, "work": wp1, "interior_y": y_pr + 0.92})

	# 7. Outer Lay Ring Avenues & Gate Markets (12 bustling lay townsfolk & merchants!)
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
		# Graceful articulated humanoid monk / healer / pilgrim silhouette (pleated skirt, cinched waist, slanted shoulder stole, bent arms, dark hair crown — ZERO Playmobil cones!)
		# Pleated lower monastic skirt with subtle vertical fold silhouette
		var skirt_prof := PackedVector2Array([
			Vector2(0.30, 0.01), Vector2(0.26, 0.30), Vector2(0.21, 0.68), Vector2(0.16, 0.92),
		])
		k.lathe(robe_k, skirt_prof, 12)
		# Tailored upper tunic torso widening cleanly at the shoulders & tapering to neck
		var torso_prof := PackedVector2Array([
			Vector2(0.165, 0.92), Vector2(0.195, 1.12), Vector2(0.235, 1.32), Vector2(0.185, 1.40), Vector2(0.068, 1.44),
		])
		k.lathe(robe_k, torso_prof, 12)
		# Woven gilt waist sash + asymmetrical slanted monastic kasaya shawl draped diagonally across chest & left shoulder!
		k.prism("qb.gilt.m", Parts.reg_poly(12, 0.185), 0.89, 0.97)
		k.tube(shawl_k, PackedVector3Array([
			Vector3(-0.17, 1.38, 0.02), Vector3(-0.12, 1.24, 0.15), Vector3(0.04, 1.08, 0.18), Vector3(0.17, 0.96, 0.06),
		]), [0.085, 0.095, 0.090, 0.075], 8, true)
		k.tube(shawl_k, PackedVector3Array([
			Vector3(-0.17, 1.38, -0.02), Vector3(-0.10, 1.22, -0.15), Vector3(0.06, 1.06, -0.16), Vector3(0.17, 0.96, -0.06),
		]), [0.082, 0.090, 0.085, 0.072], 8, true)
		# Articulated bent sleeved arms in natural ritual posture (praying palms or holding staff/lantern — ZERO blocky rectangles!)
		for sx: float in [-1.0, 1.0]:
			var elbow := Vector3(sx * 0.25, 1.12, 0.05)
			var hand := Vector3(sx * (0.20 if (bool(st[3]) and sx > 0.0) or (bool(st[4]) and sx < 0.0) else 0.07), 1.06, 0.21)
			k.tube(robe_k, PackedVector3Array([Vector3(sx * 0.20, 1.33, 0.0), elbow, hand]), [0.065, 0.056, 0.044], 6, true)
			k.ball("qb.skin", hand + Vector3(0.0, 0.0, 0.03), 0.040, 6)
		# Natural slender neck, sculpted head, dark hair crown & subtle monastic cap/traveler hat!
		k.prism("qb.skin", Parts.reg_poly(8, 0.048), 1.42, 1.50, {"smooth": true})
		k.ball("qb.skin", Vector3(0.0, 1.57, 0.01), 0.098, 10, 1.14)
		k.ball("qb.lacq.k", Vector3(0.0, 1.61, -0.02), 0.094, 8, 1.02)
		if t_key.begins_with("monk_"):
			# Soft folded Himalayan scholar cowl cap (lower, dignified silhouette — not a pointy gnome cone!)
			var hood_prof := PackedVector2Array([
				Vector2(0.105, 1.62), Vector2(0.112, 1.68), Vector2(0.088, 1.74), Vector2(0.035, 1.77), Vector2(0.0, 1.78),
			])
			k.lathe(hat_k, hood_prof, 10)
		elif t_key == "town" or t_key == "caravaneer":
			var hat_prof := PackedVector2Array([
				Vector2(0.22, 1.64), Vector2(0.11, 1.68), Vector2(0.085, 1.74), Vector2(0.0, 1.76),
			])
			k.lathe(hat_k, hat_prof, 10)
		# Slender walking staff (right hand) or delicate hanging brass lantern (left hand)
		if bool(st[3]):
			k.prism("qb.timber", Parts.reg_poly(6, 0.018, 0.0, Vector2(0.22, 0.24)), 0.0, 1.76)
			k.ball("qb.gilt", Vector3(0.22, 1.79, 0.24), 0.034, 6)
		if bool(st[4]):
			k.prism("qb.iron", Parts.reg_poly(6, 0.008, 0.0, Vector2(-0.20, 0.26)), 0.90, 1.05)
			k.ball("qb.lamp", Vector3(-0.20, 0.85, 0.26), 0.056, 6)
			k.prism("qb.bronze", Parts.reg_poly(6, 0.042, 0.0, Vector2(-0.20, 0.26)), 0.90, 0.93)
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
		# Ground accurately on Interior floor (Council Chamber / Hospital Ward) OR Kora / Precinct / Monastery Plinth!
		if it.has("interior_y"):
			pos.y = float(it["interior_y"])
		else:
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

extends RefCounted
## A lake town's buildings, colliders, plinths and ways built into a node, on any thread: the one builder the lake towns' scene
## (godot/xanadu_lake_town.gd) and the open world's mount (xsphere/xs_lake_towns_mount.gd) both run (godot/CLAUDE.md rule 8: a
## biome in the open world runs its own builders). Everything is in the town's frame, towns.json's (the page's turned a
## half-turn, heights the page's over the lake's level); the ground is a Callable on that frame: the scene's own grid, or the
## open world's ground carried into the town's frame.

const XsLakePlinths := preload("res://xsphere/xs_lake_plinths.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const EsTown := preload("res://esper/es_town.gd")

const LAKE_LVL := -520.0
const KIT_DIR := "res://data/erewhon/kits"
const LAKE_KIT_DIR := "res://data/xanadu-lake/kits"


## the lake towns' own pack (the fixed pieces they use, the modular menu with its option entries, the Orders' temples:
## tools/kit_pack.py --export-glb ... --out godot/data/xanadu-lake/kits, git-ignored) when it is there, else Erewhon's
static func kit_dir() -> String:
	return LAKE_KIT_DIR if FileAccess.file_exists(LAKE_KIT_DIR + "/xanadu.glb.json") else KIT_DIR


## the page's lots (export_godot_lake_towns.js), their floors and bases from over the lake to the frame's heights
static func page_lots(town: Dictionary) -> Array:
	var out: Array = []
	for L_v: Variant in (town.get("lots", []) as Array):
		var L: Dictionary = (L_v as Dictionary).duplicate()
		L["y"] = LAKE_LVL + float(L.get("y", 0.0))
		if L.has("base"):
			L["base"] = LAKE_LVL + float(L["base"])
		out.append(L)
	return out


## a city holding the protos of every lot given (one for many towns: the lake pack is 0.5 GB, parsed once)
static func new_city(kdir: String, lots: Array) -> KratorMultikitCity:
	var city := KratorMultikitCity.new(kdir, "xanadu")
	var kits := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		city.only_protos["%s:%s#%d" % [str(L["kit"]), str(L["key"]), int(L["v"])]] = true
		kits[str(L["kit"])] = true
	for k_v: Variant in kits.keys():
		city.ensure_kit(str(k_v))
	return city


## the buildings (the city's plan), a box collider each, and the plinths down to `height` (the frame's ground): the stats
static func build_buildings(parent: Node3D, lots: Array, city: KratorMultikitCity, height: Callable, ways: Array = []) -> Dictionary:
	var st := {}
	var city_root := city.build_plan({"lots": lots}, {})
	city_root.name = "Buildings"
	parent.add_child(city_root)
	var rep: Dictionary = city_root.get_meta("report", {})
	st["lots_placed"] = int(rep.get("standing_lots", 0))
	st["massing_lots"] = int(rep.get("massing_lots", 0))
	st["kit_lots"] = int(st["lots_placed"]) - int(st["massing_lots"])
	# volumetric BoxShape3D colliders per building
	var body := StaticBody3D.new()
	body.name = "TownColliders"
	parent.add_child(body)
	var nb := 0
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var y0 := float(L.get("base", L["y"]))
		var y1 := float(L["y"]) + float(L["h"])
		var basis := Basis(Vector3.UP, float(L["ry"]))
		var pos0 := Vector3(float(L["x"]), 0.0, float(L["z"]))
		if bool(L.get("bridge", false)):
			var widths := [6.0, 10.0, 13.0]
			var bw := float(widths[clampi(int(L.get("v", 1)), 0, 2)])
			var bd := float(L["d"])
			var deck_cs := CollisionShape3D.new()
			var deck_bs := BoxShape3D.new()
			deck_bs.size = Vector3(bw, 0.85, bd)
			deck_cs.shape = deck_bs
			deck_cs.transform = Transform3D(basis, pos0 + Vector3(0.0, float(L["y"]) - 0.425, 0.0))
			body.add_child(deck_cs)
			var ramp_len := 3.2
			var ramp_th := 0.60
			var ramp_ang := deg_to_rad(20.0)
			for s_end: float in [-1.0, 1.0]:
				var rb := Basis(Vector3.RIGHT, s_end * ramp_ang)
				var r_local := Vector3(0.0, float(L["y"]), s_end * (bd * 0.5 - 0.15)) + rb * Vector3(0.0, -ramp_th * 0.5, s_end * ramp_len * 0.5)
				var rp_cs := CollisionShape3D.new()
				var rp_bs := BoxShape3D.new()
				rp_bs.size = Vector3(bw, ramp_th, ramp_len)
				rp_cs.shape = rp_bs
				rp_cs.transform = Transform3D(basis * rb, pos0 + basis * r_local)
				body.add_child(rp_cs)
			for s_rail: float in [-1.0, 1.0]:
				var r_cs := CollisionShape3D.new()
				var r_bs := BoxShape3D.new()
				r_bs.size = Vector3(0.55, 1.15, bd)
				r_cs.shape = r_bs
				r_cs.transform = Transform3D(basis, pos0 + basis * Vector3(s_rail * (bw * 0.5 - 0.25), float(L["y"]) + 0.575, 0.0))
				body.add_child(r_cs)
			nb += 1
			continue
		if bool(L.get("gate", false)):
			var th_cs := CollisionShape3D.new()
			var th_bs := BoxShape3D.new()
			th_bs.size = Vector3(24.0, 1.0, 12.2)
			th_cs.shape = th_bs
			th_cs.transform = Transform3D(basis, pos0 + Vector3(0.0, y0 + 0.10, 0.0))
			body.add_child(th_cs)
			nb += 1
			for s_ap: float in [-1.0, 1.0]:
				var ap_cs := CollisionShape3D.new()
				var ap_bs := BoxShape3D.new()
				ap_bs.size = Vector3(10.0, 0.8, 1.4)
				ap_cs.shape = ap_bs
				ap_cs.transform = Transform3D(basis, pos0 + basis * Vector3(0.0, y0 - 0.08, s_ap * 6.5))
				body.add_child(ap_cs)
				nb += 1
			var gh := maxf(1.0, y1 - y0)
			for s_tw: float in [-1.0, 1.0]:
				var tw_cs := CollisionShape3D.new()
				var tw_bs := BoxShape3D.new()
				tw_bs.size = Vector3(8.2, gh, 11.0)
				tw_cs.shape = tw_bs
				tw_cs.transform = Transform3D(basis, pos0 + basis * Vector3(s_tw * 7.9, y0 + gh * 0.5, 0.0))
				body.add_child(tw_cs)
				nb += 1
			var lh := maxf(1.0, gh - 8.2)
			var ln_cs := CollisionShape3D.new()
			var ln_bs := BoxShape3D.new()
			ln_bs.size = Vector3(8.0, lh, 10.6)
			ln_cs.shape = ln_bs
			ln_cs.transform = Transform3D(basis, pos0 + Vector3(0.0, y0 + 8.2 + lh * 0.5, 0.0))
			body.add_child(ln_cs)
			nb += 1
			continue
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(float(L["w"]) * 0.9, maxf(1.0, y1 - y0), float(L["d"]) * 0.9)
		cs.shape = bs
		cs.transform = Transform3D(basis, Vector3(float(L["x"]), (y0 + y1) * 0.5, float(L["z"])))
		body.add_child(cs)
		nb += 1
	st["box_colliders"] = nb
	# the plinths and terraces: regular rows share continuous stepped lake-stone retaining walls crowned with flagstone coping,
	# paved terrace decks, inter-bay connecting steps and wall-hugging access stairs (xs_lake_plinths.gd)
	var pal := XaPbrMaterials.get_palette()
	var pl: Dictionary = XsLakePlinths.build(lots, height, pal["terrace_stone"] as Material, pal["flagstone"] as Material, ways)
	if pl["mesh"] != null:
		parent.add_child(pl["mesh"] as Node)
		parent.add_child(pl["body"] as Node)
	if pl.has("walk"):
		parent.set_meta("terrace_walk", pl["walk"])
	st["plinths"] = int(pl["n"])
	st["terrace_stairs"] = int(pl.get("stairs", 0))
	st["plinth_max_drop"] = snappedf(float(pl["max_drop"]), 0.1)
	return st


## the page's ways (the shore road, the side roads up the slope, the lanes along each bench, the tracks) draped on `height` in
## packed earth (EsTown.build_streets, the library's earth.floor.packed, triplanar): the strips drawn
static func build_ways(parent: Node3D, ways: Array, height: Callable, lots: Array = []) -> int:
	if ways.is_empty():
		return 0
	var bridges: Array = []
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if bool(L.get("bridge", false)):
			var widths := [6.0, 10.0, 13.0]
			var bw := float(widths[clampi(int(L.get("v", 1)), 0, 2)])
			var ry := float(L.get("ry", 0.0))
			bridges.append({
				"c": Vector2(float(L["x"]), float(L["z"])),
				"u": Vector2(cos(ry), -sin(ry)),
				"v": Vector2(sin(ry), cos(ry)),
				"hw": bw * 0.5 + 0.6,
				"hd": float(L["d"]) * 0.5,
				"y": float(L["y"]) + 0.02,
			})
	var g := Ground.new()
	if bridges.is_empty():
		g.height = height
	else:
		g.height = func(x: float, z: float) -> float:
			var h0 := float(height.call(x, z))
			var p := Vector2(x, z)
			for B_v: Variant in bridges:
				var B: Dictionary = B_v
				var d := p - (B["c"] as Vector2)
				var du := absf(d.dot(B["u"] as Vector2))
				var dv := absf(d.dot(B["v"] as Vector2))
				var hd := float(B["hd"])
				if du <= float(B["hw"]) and dv <= hd + 2.2:
					var k := clampf((hd + 2.2 - dv) / 2.2, 0.0, 1.0)
					h0 = maxf(h0, lerpf(h0, float(B["y"]), k))
			return h0
	var es: RefCounted = EsTown.new()
	es.set("repo_root", ProjectSettings.globalize_path("res://").path_join("..").simplify_path())
	es.set("ground", g)
	es.set("laid", {"ways": ways})
	es.call("build_streets", parent)
	return int((es.get("stats") as Dictionary).get("street_strips", 0))


## the ground EsTown asks (height_at, meta) on a Callable
class Ground extends RefCounted:
	var height: Callable
	var meta := {}

	func height_at(x: float, z: float) -> float:
		return float(height.call(x, z))

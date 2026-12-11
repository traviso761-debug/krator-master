extends RefCounted
## A lake town's buildings, colliders, plinths and ways built into a node, on any thread: the one builder the lake towns' scene
## (godot/xanadu_lake_town.gd) and the open world's mount (xsphere/xs_lake_towns_mount.gd) both run (godot/CLAUDE.md rule 8: a
## biome in the open world runs its own builders). Everything is in the town's frame, towns.json's (the page's turned a
## half-turn, heights the page's over the lake's level); the ground is a Callable on that frame: the scene's own grid, or the
## open world's ground carried into the town's frame.

const XsLakePlinths := preload("res://xsphere/xs_lake_plinths.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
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
			# Flanking gatehouse tower colliders + overhead lintel; central portal stays open down to the road/terrain surface
			var gw := float(L["w"])
			var gd := float(L["d"])
			var gh := maxf(1.0, y1 - y0)
			var open_w := clampf(gw * 0.36, 4.4, 8.8)
			var portal_h := clampf(gh * 0.48, 5.6, 8.4)
			var tw_w := maxf(1.2, (gw - open_w) * 0.5)
			var tw_x := open_w * 0.5 + tw_w * 0.5
			for s_tw: float in [-1.0, 1.0]:
				var tw_cs := CollisionShape3D.new()
				var tw_bs := BoxShape3D.new()
				tw_bs.size = Vector3(tw_w, gh, gd * 0.92)
				tw_cs.shape = tw_bs
				tw_cs.transform = Transform3D(basis, pos0 + basis * Vector3(s_tw * tw_x, y0 + gh * 0.5, 0.0))
				body.add_child(tw_cs)
				nb += 1
			var lh := maxf(1.0, gh - portal_h)
			var ln_cs := CollisionShape3D.new()
			var ln_bs := BoxShape3D.new()
			ln_bs.size = Vector3(open_w + 0.4, lh, gd * 0.90)
			ln_cs.shape = ln_bs
			ln_cs.transform = Transform3D(basis, pos0 + Vector3(0.0, y0 + portal_h + lh * 0.5, 0.0))
			body.add_child(ln_cs)
			nb += 1
			continue
		if bool(L.get("hollow_cave", false)):
			# Walkable cavern floor + U-shaped side & rear rock-wall colliders leaving +z cavern mouth open
			var fl_cs := CollisionShape3D.new()
			var fl_bs := BoxShape3D.new()
			fl_bs.size = Vector3(16.0, 0.44, 24.0)
			fl_cs.shape = fl_bs
			fl_cs.transform = Transform3D(basis, pos0 + basis * Vector3(0.0, y0 - 0.18, 2.0))
			body.add_child(fl_cs)
			nb += 1
			for wall_spec: Array in [
				[Vector3(-9.5, y0 + 5.0, 0.0), Vector3(3.0, 10.0, 22.0)],
				[Vector3(9.5, y0 + 5.0, 0.0), Vector3(3.0, 10.0, 22.0)],
				[Vector3(0.0, y0 + 5.0, -10.5), Vector3(18.0, 10.0, 3.0)],
			]:
				var w_cs := CollisionShape3D.new()
				var w_bs := BoxShape3D.new()
				w_bs.size = wall_spec[1] as Vector3
				w_cs.shape = w_bs
				w_cs.transform = Transform3D(basis, pos0 + basis * (wall_spec[0] as Vector3))
				body.add_child(w_cs)
				nb += 1
			continue
		if bool(L.get("walk_through", false)):
			continue
		if bool(L.get("garden", false)):
			var gkey := str(L.get("key", ""))
			if gkey == "xa_screen_wall":
				var sw_cs := CollisionShape3D.new()
				var sw_bs := BoxShape3D.new()
				sw_bs.size = Vector3(float(L["w"]), 2.4, 0.55)
				sw_cs.shape = sw_bs
				sw_cs.transform = Transform3D(basis, Vector3(float(L["x"]), y0 + 1.2, float(L["z"])))
				body.add_child(sw_cs)
				nb += 1
			elif gkey == "xa_garden_gate":
				for s_jg: float in [-1.0, 1.0]:
					var jg_cs := CollisionShape3D.new()
					var jg_bs := BoxShape3D.new()
					jg_bs.size = Vector3(2.1, 5.4, 2.8)
					jg_cs.shape = jg_bs
					jg_cs.transform = Transform3D(basis, pos0 + basis * Vector3(s_jg * 2.95, y0 + 2.7, 0.0))
					body.add_child(jg_cs)
					nb += 1
			else:
				# Walkable 8x8 garden court / walk / baradari / pergola paving deck
				var gd_cs := CollisionShape3D.new()
				var gd_bs := BoxShape3D.new()
				gd_bs.size = Vector3(float(L["w"]), 0.28, float(L["d"]))
				gd_cs.shape = gd_bs
				gd_cs.transform = Transform3D(basis, Vector3(float(L["x"]), y0 - 0.12, float(L["z"])))
				body.add_child(gd_cs)
				nb += 1
			continue
		if str(L.get("kit", "")) in ["xanadu-atitlan", "xanadu", "qiblai", "xanadu-garden"]:
			var nr := XaRooms.add_colliders(L, body)
			if nr > 0:
				nb += nr
				st["hollow_lots"] = int(st.get("hollow_lots", 0)) + 1
				continue
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		var lkey := str(L.get("key", ""))
		if lkey.begins_with("xa_atl_wall"):
			bs.size = Vector3(maxf(0.5, float(L["w"])), maxf(0.8, y1 - y0), 0.65)
			cs.transform = Transform3D(basis, Vector3(float(L["x"]), (y0 + y1) * 0.5, float(L["z"])))
		else:
			bs.size = Vector3(float(L["w"]) * 0.9, maxf(1.0, y1 - y0), float(L["d"]) * 0.9)
			cs.transform = Transform3D(basis, Vector3(float(L["x"]), (y0 + y1) * 0.5, float(L["z"])))
		cs.shape = bs
		body.add_child(cs)
		nb += 1
	st["box_colliders"] = nb
	# furnish hollow rooms & ground-floor shops/halls from the Xanadu furniture catalog (skipped only in lightweight bird's-eye mode)
	if not city.birdseye_lightweight:
		var furn_recs: Array = []
		for L_f: Variant in lots:
			var Lf: Dictionary = L_f
			if bool(Lf.get("bridge", false)) or bool(Lf.get("gate", false)) or bool(Lf.get("garden", false)) or bool(Lf.get("walk_through", false)):
				continue
			if str(Lf.get("kit", "")) in ["xanadu-atitlan", "xanadu", "qiblai", "xanadu-garden"]:
				furn_recs.append_array(XaFurnish.plan_lot(Lf)["records"])
		if not furn_recs.is_empty():
			var fz := XaFurnish.new()
			fz.draw(parent, furn_recs, "TownFurniture", false, 58.0)
			st["furniture_pieces"] = int(fz.stats.get("pieces", 0))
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

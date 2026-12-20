extends "res://esper/es_town.gd"
## THEODIGA TODAY'S TOWN ON THE EAST BENCH (the owner, 2026-12-08: A+): settlements/theodiga/world/lay_town.js's records
## (godot/data/theodiga/town-laid.json: src/40-th-town.js's town, the page's design unchanged, set down on the bench in the world
## dam frame) drawn by the laid-town drawer Esper and Erehwon share (esper/es_town.gd): the scrap Xanadu set and the Qiblai kit
## through KratorMultikitCity, a volumetric box a building, the streets as ground strips. Its ground is the bake's own
## (town-ground.bin: the region's height_at sampled in the dam frame with the dam's cut made), so every lot sits where the
## bake seated it. Built under a node in the dam frame (the dam's foot and turn, scale 1): xa_theodiga_mount.gd places it.

const GROUND := "res://data/theodiga/town-ground"
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")
const XsLakePlinths := preload("res://xsphere/xs_lake_plinths.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const GuArch := preload("res://guari/gu_arch.gd")
const KBuild := preload("res://krator/kbuild.gd")
const XaFields := preload("res://xanadu/xa_fields.gd")
const XaBridges := preload("res://xanadu/xa_bridges.gd")


static func _resolve_kit_dir() -> String:
	for d: String in ["res://data/theodiga/kits", "res://data/xanadu-lake/kits", "res://data/kits"]:
		if FileAccess.file_exists("%s/xanadu-scrap.glb.json" % d):
			return d
	return "res://data/kits"


## the town's ground: town-ground.bin, bilinear (the dam frame, y over the foot); `meta` for es_town's tracks (none here)
class TownGround:
	extends RefCounted
	var meta := {}
	var x0 := 0.0
	var z0 := 0.0
	var step := 4.0
	var nx := 0
	var nz := 0
	var h := PackedInt32Array()

	func load_from(base: String) -> bool:
		var J: Variant = JSON.parse_string(FileAccess.get_file_as_string(base + ".json"))
		if not (J is Dictionary) or not FileAccess.file_exists(base + ".bin"):
			return false
		x0 = float(J["x0"])
		z0 = float(J["z0"])
		step = float(J["step"])
		nx = int(J["nx"])
		nz = int(J["nz"])
		var b := FileAccess.get_file_as_bytes(base + ".bin")
		h.resize(nx * nz)
		for i in range(nx * nz):
			h[i] = b.decode_s16(i * 2)
		return true

	func _at(ix: int, iz: int) -> float:
		return float(h[clampi(iz, 0, nz - 1) * nx + clampi(ix, 0, nx - 1)]) * 0.1

	## the terrace streets' benches cut into the ground (lay_town.js town-cut.bin: the bake's ground with every bench cut in, float32
	## on a square grid about the benches whose nodes are the bake's, so read bilinearly it is the bake's own ground wherever no bench
	## is). The town is drawn on it and the region's ground cut with it (xa_theodiga_mount.gd), so the two agree
	var cut := PackedFloat32Array()
	var cut_meta := {}
	var cx0 := 0.0
	var cz0 := 0.0
	var cn := 0
	var ccell := 1.0

	func load_cut(dir: String, meta: Variant) -> bool:
		if not (meta is Dictionary):
			return false
		var M: Dictionary = meta
		var path := dir.path_join(str(M.get("file", "town-cut.bin")))
		if not FileAccess.file_exists(path):
			return false
		var a := FileAccess.get_file_as_bytes(path).to_float32_array()
		var n := int(M["n"])
		if a.size() != n * n:
			return false
		cut = a
		cut_meta = M
		cn = n
		ccell = float(M["cell"])
		cx0 = float(M["cx"]) - float(M["ghalf"])
		cz0 = float(M["cz"]) - float(M["ghalf"])
		return true

	## a wider bake read past this one's edge (the villages': the province's ground at 8 m, godot/tools/theodiga_town_ground.gd
	## --out province-ground; settlements/theodiga/world/lay_villages.js reads the two the same way)
	var outer: TownGround = null

	func inside(x: float, z: float) -> bool:
		return x >= x0 and z >= z0 and x <= x0 + (nx - 2) * step and z <= z0 + (nz - 2) * step

	## the bake's ground, without the benches (a wall's top, the cut's depth)
	func raw_height_at(x: float, z: float) -> float:
		if outer != null and not inside(x, z):
			return outer.raw_height_at(x, z)
		var fx := (x - x0) / step
		var fz := (z - z0) / step
		var ix := int(floor(fx))
		var iz := int(floor(fz))
		var tx := fx - ix
		var tz := fz - iz
		return lerpf(lerpf(_at(ix, iz), _at(ix + 1, iz), tx), lerpf(_at(ix, iz + 1), _at(ix + 1, iz + 1), tx), tz)

	func height_at(x: float, z: float) -> float:
		if cn > 0:
			var fx := (x - cx0) / ccell
			var fz := (z - cz0) / ccell
			var ix := int(floor(fx))
			var iz := int(floor(fz))
			if ix >= 0 and iz >= 0 and ix < cn - 1 and iz < cn - 1:
				var tx := fx - ix
				var tz := fz - iz
				var k := iz * cn + ix
				return lerpf(lerpf(cut[k], cut[k + 1], tx), lerpf(cut[k + cn], cut[k + cn + 1], tx), tz)
		return raw_height_at(x, z)


## the bake this drawer stands its lots on (another province's villages name their own: xa_viridian_mount.gd, the estate's)
var ground_base := GROUND


func _init() -> void:
	data_dir = "res://data/theodiga/"
	laid_file = "town-laid.json"
	default_kit = "xanadu-scrap"
	preload_camel_protos = false
	kit_order = ["xanadu-scrap", "qiblai", "xanadu-atitlan", "xanadu"]
	repo_root = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func load_data() -> bool:
	if not super.load_data():
		return false
	var g := TownGround.new()
	if not g.load_from(ground_base):
		push_error("xa_theodiga_town: no %s.bin (godot/tools/theodiga_town_ground.gd)" % ground_base)
		return false
	if not (laid.get("benches", []) as Array).is_empty() and not g.load_cut(data_dir, laid.get("bench_cut", null)):
		push_warning("xa_theodiga_town: the benches' cut ground (town-cut.bin, lay_town.js) did not load: the terrace streets follow the slope")
	# the villages' records name the wider ground they stand on past the town's bake (lay_villages.js `ground_outer`)
	if laid.has("ground_outer"):
		var o := TownGround.new()
		if o.load_from(data_dir.path_join(str(laid["ground_outer"]))):
			g.outer = o
		else:
			push_error("xa_theodiga_town: no %s (godot/tools/theodiga_town_ground.gd --out)" % str(laid["ground_outer"]))
			return false
	ground = g
	# the kit a lot is drawn from (its key's prefix), and the ways' points as es_town draws them ([x, z]; the bake keeps y too)
	# a variant the pack lacks is drawn as the key's #0 (multikit_city's fallback); named so here, because es_town loads only the
	# prototypes the lots name, and a key no lot asks at #0 would not load its #0 (its lots fell to massing boxes)
	var kdir := _resolve_kit_dir()
	var packs := {}
	for kid: String in kit_order:
		var mpath := "%s/%s.glb.json" % [kdir, kid]
		var M: Variant = JSON.parse_string(FileAccess.get_file_as_string(mpath)) if FileAccess.file_exists(mpath) else null
		packs[kid] = (M as Dictionary).get("prototypes", {}) if M is Dictionary else {}
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		# the hill town names its kit (hill_town.js: the Atitlan stone houses are xanadu-atitlan's); else by the key's prefix
		if not L.has("kit"):
			L["kit"] = "qiblai" if str(L["key"]).begins_with("qb_") else "xanadu-scrap"
		if not packs.has(L["kit"]):
			packs[L["kit"]] = {}
		if not (packs[L["kit"]] as Dictionary).is_empty() and not (packs[L["kit"]] as Dictionary).has(str(L["key"]) + "#" + str(int(L.get("v", 0)))):
			L["v"] = 0
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var p2: Array = []
		for p_v: Variant in (w["pts"] as Array):
			p2.append([float(p_v[0]), float(p_v[2])])
		w["pts"] = p2
	return true


func build_buildings(town_root: Node3D) -> void:
	var saved_dir := data_dir
	var kdir := _resolve_kit_dir()
	if kdir.ends_with("/kits"):
		data_dir = kdir.trim_suffix("kits")
	super.build_buildings(town_root)
	data_dir = saved_dir


func build_colliders(parent: Node3D) -> void:
	var body: StaticBody3D = XaShapeBody.new()
	body.name = "TownCollision"
	parent.add_child(body)
	var n := 0
	var hollow_n := 0
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		var nr := XaRooms.add_colliders(L, body)
		if nr > 0:
			n += nr
			hollow_n += 1
			continue
		var w := maxf(1.2, float(L.get("w", 8.0)) * 0.9)
		var d := maxf(1.2, float(L.get("d", 8.0)) * 0.9)
		var h := maxf(1.5, float(L.get("h", 6.0)))
		var bs := BoxShape3D.new()
		bs.size = Vector3(w, h, d)
		body.call("queue_shape", bs, Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L["y"]) + h * 0.5, float(L["z"]))))
		n += 1
	stats["colliders"] = n
	stats["hollow_lots"] = hollow_n


func build_furniture(parent: Node3D) -> void:
	var recs: Array = []
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		recs.append_array(XaFurnish.plan_lot(L)["records"])
	if recs.is_empty():
		return
	var fz := XaFurnish.new()
	fz.draw(parent, recs, "TownFurniture", false, 58.0)
	stats["furniture_pieces"] = int(fz.stats.get("pieces", 0))


## the hill town's plinths (settlements/theodiga/PLAN-PROVINCE.md 2d): the lake towns' builder (xsphere/xs_lake_plinths.gd, xs02's,
## by preload) under every lot on the slope, given its footprint box (hill_town.js `box`: a modular house's origin is its lot's
## centre, not its walls'). A slope house (`base`: its undercroft's floor) takes a flush stone skirt below its back wall; a fixed
## building (`podium`) a battered terrace with its coping and a stair. Lots of the bench town (no box) are left as they were
func build_plinths(parent: Node3D) -> void:
	var recs: Array = []
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		var b: Variant = L.get("box", null)
		if not (b is Dictionary):
			continue
		var B: Dictionary = b
		var r := {"id": L.get("id", ""), "key": L.get("key", ""), "kind": L.get("kind", "house"), "x": float(B["x"]), "z": float(B["z"]),
			"w": float(B["w"]), "d": float(B["d"]), "ry": float(B["ry"]), "y": float(L["y"])}
		if L.has("base") and str(L.get("form", "flat")) != "flat":
			r["base"] = float(L["base"])
			r["form"] = L.get("form", "flat")
		recs.append(r)
	if recs.is_empty():
		return
	var pal := XaPbrMaterials.get_palette()
	var h := Callable(ground, "height_at")
	var pl: Dictionary = XsLakePlinths.build(recs, h, pal["terrace_stone"] as Material, pal["flagstone"] as Material, laid.get("ways", []) as Array)
	if pl["mesh"] != null:
		parent.add_child(pl["mesh"] as Node)
		parent.add_child(pl["body"] as Node)
	stats["plinths"] = int(pl["n"])
	stats["plinth_stairs"] = int(pl.get("stairs", 0))
	stats["plinth_max_drop"] = snappedf(float(pl["max_drop"]), 0.1)


## the terrace streets' retaining walls (hill_town.js `benches`, PLAN-PROVINCE.md 2c: "a battered retaining wall a row, stairs
## between bays"): up each bench's uphill cut a dry-laid wall in the town's terrace stone, its face battered back (WALL_BATTER run a
## rise) from the street's edge to its coping WALL_T wide at the raw ground's height past it, its foot 0.3 m under the deck. Where a
## stair lane crosses the street a flight runs along the wall's face from the deck to its coping (rise 0.18, tread 0.28, 1.3 m wide),
## so the lane goes on up the slope from the wall's top. One mesh, one body: a convex hull a wall segment, a ramp a flight
const FLIGHT_W := 1.3
const FLIGHT_RISE := 0.18
const FLIGHT_TREAD := 0.28
func build_walls(parent: Node3D) -> void:
	var benches: Array = laid.get("benches", [])
	if benches.is_empty():
		return
	var pal := XaPbrMaterials.get_palette()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body := StaticBody3D.new()
	body.name = "BenchWallsBody"
	var n_seg := 0
	var wall_m := 0.0
	var tallest := 0.0
	# the stair lanes' points, to find where each crosses a bench
	var stairs: Array = []
	for w_v: Variant in (laid.get("ways", []) as Array):
		if str((w_v as Dictionary).get("cls", "")) == "stair":
			stairs.append((w_v as Dictionary)["pts"])
	var flights := 0
	for b_v: Variant in benches:
		var B: Dictionary = b_v
		var P: Array = B["pts"]
		var hw0 := float(B["w"]) * 0.5
		var ap0 := float(B.get("apron", 0.0))
		var wt := float(B["wall_t"])
		var bat := float(B["batter"])
		for i in range(1, P.size()):
			var qa: Array = P[i - 1]
			var qb: Array = P[i]
			var a := Vector2(float(qa[0]), float(qa[1]))
			var c := Vector2(float(qb[0]), float(qb[1]))
			var na := Vector2(float(qa[3]), float(qa[4]))
			var nc := Vector2(float(qb[3]), float(qb[4]))
			var da := float(qa[2])
			var dc := float(qb[2])
			var ta := float(qa[5])
			var tc := float(qb[5])
			# the wall's foot: past the street's level verge, each point's own (hill_town.js: pts [6], what stands on the terrace and
			# BACK_GAP behind it; APRON where nothing does)
			var hwa := hw0 + (float(qa[6]) if qa.size() > 6 else ap0)
			var hwc := hw0 + (float(qb[6]) if qb.size() > 6 else ap0)
			if ta - da < 0.35 and tc - dc < 0.35:
				continue
			ta = maxf(ta, da + 0.35)
			tc = maxf(tc, dc + 0.35)
			# the face's foot at the street's uphill edge, its top battered back, the coping WALL_T behind
			var fa := a - na * hwa
			var fc := c - nc * hwc
			var ua := a - na * (hwa + (ta - da) * bat)
			var uc := c - nc * (hwc + (tc - dc) * bat)
			var ka := ua - na * wt
			var kc := uc - nc * wt
			var ga := fa - na * (wt + (ta - da) * bat)
			var gc := fc - nc * (wt + (tc - dc) * bat)
			var A_f := Vector3(fa.x, da - 0.3, fa.y)
			var C_f := Vector3(fc.x, dc - 0.3, fc.y)
			var A_u := Vector3(ua.x, ta, ua.y)
			var C_u := Vector3(uc.x, tc, uc.y)
			var A_k := Vector3(ka.x, ta, ka.y)
			var C_k := Vector3(kc.x, tc, kc.y)
			var A_g := Vector3(ga.x, da - 0.3, ga.y)
			var C_g := Vector3(gc.x, dc - 0.3, gc.y)
			var out := Vector3((na.x + nc.x) * 0.5, 0.0, (na.y + nc.y) * 0.5)
			XsLakePlinths._quad(st, A_f, C_f, C_u, A_u, out + Vector3(0.0, bat, 0.0))
			XsLakePlinths._quad(st, A_u, C_u, C_k, A_k, Vector3.UP)
			XsLakePlinths._quad(st, A_k, C_k, C_g, A_g, -out)
			# the ends: a run's first and last segment closed
			if i == 1:
				XsLakePlinths._quad(st, A_f, A_u, A_k, A_g, Vector3(a.x - c.x, 0.0, a.y - c.y))
			if i == P.size() - 1:
				XsLakePlinths._quad(st, C_f, C_g, C_k, C_u, Vector3(c.x - a.x, 0.0, c.y - a.y))
			XsLakePlinths._add_convex_collider(body, ka, kc, uc, ua, ga, gc, fc, fa, (ta + tc) * 0.5, minf(da, dc) - 0.3)
			n_seg += 1
			wall_m += a.distance_to(c)
			tallest = maxf(tallest, maxf(ta - da, tc - dc))
		# the flights: where a stair lane's line comes within 3 m of the bench's line, a flight along the wall's face
		for S_v: Variant in stairs:
			var S: Array = S_v
			var best := -1
			var bd := 3.0
			for i in range(P.size()):
				var qq := Vector2(float((P[i] as Array)[0]), float((P[i] as Array)[1]))
				for s_v: Variant in S:
					var d := qq.distance_to(Vector2(float((s_v as Array)[0]), float((s_v as Array)[1])))
					if d < bd:
						bd = d
						best = i
			if best < 0 or best == 0 or best >= P.size() - 1:
				continue
			var q: Array = P[best]
			var hw := hw0 + (float(q[6]) if q.size() > 6 else ap0)
			var deck := float(q[2])
			var rise := float(q[5]) - deck
			if rise < 0.6:
				continue
			var p := Vector2(float(q[0]), float(q[1]))
			var nd := Vector2(float(q[3]), float(q[4]))
			var tg := (Vector2(float((P[best + 1] as Array)[0]), float((P[best + 1] as Array)[1])) - Vector2(float((P[best - 1] as Array)[0]), float((P[best - 1] as Array)[1]))).normalized()
			var nstep := int(ceilf(rise / FLIGHT_RISE))
			var run := nstep * FLIGHT_TREAD
			# against the face, its inner edge at the face's foot: across from -hw to -hw + FLIGHT_W (on the deck)
			var o := p - nd * (hw - FLIGHT_W * 0.5) - tg * run * 0.5
			for k in range(nstep):
				var y1 := deck + (k + 1) * rise / nstep
				var s0 := o + tg * (k * FLIGHT_TREAD)
				var s1 := s0 + tg * FLIGHT_TREAD
				var hwv := nd * (FLIGHT_W * 0.5)
				var back := nd * (FLIGHT_W * 0.5 + (y1 - deck) * bat)   # to the battered face at the step's height
				var c0 := s0 - back
				var c1 := s1 - back
				var c2 := s1 + hwv
				var c3 := s0 + hwv
				var yb := deck - 0.2
				var t3 := Vector3(tg.x, 0.0, tg.y)
				var n3 := Vector3(nd.x, 0.0, nd.y)
				XsLakePlinths._quad(st, Vector3(c0.x, y1, c0.y), Vector3(c1.x, y1, c1.y), Vector3(c2.x, y1, c2.y), Vector3(c3.x, y1, c3.y), Vector3.UP)
				XsLakePlinths._quad(st, Vector3(c0.x, yb, c0.y), Vector3(c3.x, yb, c3.y), Vector3(c3.x, y1, c3.y), Vector3(c0.x, y1, c0.y), -t3)
				XsLakePlinths._quad(st, Vector3(c3.x, yb, c3.y), Vector3(c2.x, yb, c2.y), Vector3(c2.x, y1, c2.y), Vector3(c3.x, y1, c3.y), n3)
				if k == nstep - 1:
					XsLakePlinths._quad(st, Vector3(c1.x, yb, c1.y), Vector3(c2.x, yb, c2.y), Vector3(c2.x, y1, c2.y), Vector3(c1.x, y1, c1.y), t3)
			# the flight's body: a ramp over its nosings (a walker climbs it at 33 degrees)
			var e0 := o - nd * (FLIGHT_W * 0.5)
			var e3 := o + nd * (FLIGHT_W * 0.5)
			var e1 := e0 + tg * run
			var e2 := e3 + tg * run
			var pts := PackedVector3Array([Vector3(e0.x, deck, e0.y), Vector3(e3.x, deck, e3.y), Vector3(e1.x, deck + rise, e1.y), Vector3(e2.x, deck + rise, e2.y),
				Vector3(e0.x, deck - 0.2, e0.y), Vector3(e3.x, deck - 0.2, e3.y), Vector3(e1.x, deck - 0.2, e1.y), Vector3(e2.x, deck - 0.2, e2.y)])
			var sh := ConvexPolygonShape3D.new()
			sh.points = pts
			var cs := CollisionShape3D.new()
			cs.shape = sh
			body.add_child(cs)
			flights += 1
	if n_seg == 0:
		body.free()
		return
	var mi := MeshInstance3D.new()
	mi.name = "BenchWalls"
	mi.mesh = st.commit()
	mi.material_override = pal["terrace_stone"] as Material
	parent.add_child(mi)
	parent.add_child(body)
	stats["bench_walls"] = n_seg
	stats["bench_wall_m"] = int(wall_m)
	stats["bench_wall_tallest"] = snappedf(tallest, 0.1)
	stats["bench_flights"] = flights


## the town's water (settlements/theodiga/world/leat.js, PLAN-PROVINCE.md 2b): the leat off the Āis Drāi along the contour and
## its head cistern on the shelf, drawn by Guari's stone canal and basin (guari/gu_arch.gd, by preload: the same records, a
## channel at its segment's level, a rimmed pool) into one builder, so the whole leat is one mesh a material and one body. The
## water is core/water's still surface (shaders/water_still.gdshader), the stone the town's terrace stone
func build_water(parent: Node3D) -> void:
	var W: Variant = laid.get("water", null)
	if not (W is Dictionary):
		return
	var pal := XaPbrMaterials.get_palette()
	var water := ShaderMaterial.new()
	water.shader = load("res://shaders/water_still.gdshader")
	water.set_shader_parameter("colour", Vector3(0.03, 0.08, 0.09))
	var mats := {"ashlar": pal["terrace_stone"], "water": water}
	var h := Callable(ground, "height_at")
	var B := KBuild.new()
	var n := 0
	for r_v: Variant in ((W as Dictionary).get("leat", []) as Array):
		GuArch.canal(r_v as Dictionary, mats, parent, h, B, Vector3.ZERO)
		n += 1
	var nb := 0
	for r_v: Variant in ((W as Dictionary).get("works", []) as Array):
		var r: Dictionary = r_v
		if str(r.get("kind", "")) == "basin":
			GuArch.basin(r, mats, parent, h, B, Vector3.ZERO)
			nb += 1
	if n + nb == 0:
		return
	var root := B.commit(parent, mats, "TheodigaWater")
	root.set_meta("leat_segments", n)
	root.set_meta("cisterns", nb)
	stats["leat_segments"] = n
	stats["cisterns"] = nb


## the fields (xanadu/xa_fields.gd): the town's (lay_town.js) or the villages' farmland (village_kit.js layFarmland), on the
## ground the lots stand on
func build_fields(parent: Node3D) -> void:
	var F: Array = laid.get("fields", [])
	if F.is_empty():
		return
	var st: Dictionary = XaFields.build(parent, F, Callable(ground, "height_at"), self)
	for k: String in st.keys():
		stats["field_" + k] = st[k]


## the villages' timber bridges over the streams (xanadu/xa_bridges.gd, village_kit.js bridges()), and their ways' strips stopped
## at the decks' ends (the streets step draws the split ways)
func build_bridges(parent: Node3D) -> void:
	var B: Array = laid.get("bridges", [])
	if B.is_empty():
		return
	var st: Dictionary = XaBridges.build(parent, B, Callable(ground, "height_at"), self)
	for k: String in st.keys():
		stats["bridge_" + k] = st[k]


## the open world's own heights beside its streams (XaBridges.bank_heights: the mount samples them before the worker); the strips
## take the higher of the bake's and these, so a bank the region keeps never stands through a way
var ground_over := {}
var _over_on := false


func _gy(x: float, z: float) -> float:
	var g: float = ground.height_at(x, z)
	return XaBridges.over_h(ground_over, x, z, g) if _over_on and not ground_over.is_empty() else g


func build_streets_bridged(parent: Node3D) -> void:
	_over_on = true
	if (laid.get("bridges", []) as Array).is_empty():
		build_streets(parent)
		_over_on = false
		return
	var whole: Array = laid["ways"]
	laid["ways"] = XaBridges.split_ways(whole)
	build_streets(parent)
	laid["ways"] = whole
	_over_on = false


## the town under `parent` (a node in the dam frame): its buildings, their colliders, its interiors, its fields, its streets
func build(parent: Node3D) -> void:
	for s_v: Variant in [["buildings", func(): build_buildings(parent)], ["colliders", func(): build_colliders(parent)],
			["furniture", func(): build_furniture(parent)], ["plinths", func(): build_plinths(parent)],
			["walls", func(): build_walls(parent)], ["water", func(): build_water(parent)], ["fields", func(): build_fields(parent)],
			["bridges", func(): build_bridges(parent)], ["streets", func(): build_streets_bridged(parent)]]:
		var t0 := Time.get_ticks_msec()
		((s_v as Array)[1] as Callable).call()
		stats["ms_" + str((s_v as Array)[0])] = Time.get_ticks_msec() - t0


## the lots as es_town plans them (each seated on its footprint's lowest ground), but a lot laid with `fixed_y` keeps its y: a
## village's landing (lay_villages.js) stands out over the lake at the water's level, not on the lake bed
func _plan_lots() -> Array:
	var fresh := _lots_cache.is_empty()
	var out := super._plan_lots()
	if fresh:
		var by_id := {}
		for L_v: Variant in (laid.get("lots", []) as Array):
			if (L_v as Dictionary).get("fixed_y", false):
				by_id[str((L_v as Dictionary)["id"])] = float((L_v as Dictionary)["y"])
		for L_v: Variant in out:
			var L: Dictionary = L_v
			if by_id.has(str(L.get("id", ""))):
				L["y"] = by_id[str(L["id"])]
	return out


## the census the bake wrote (the page's: people by quarter), for the sim and the tests
func census() -> Dictionary:
	return laid.get("census", {})

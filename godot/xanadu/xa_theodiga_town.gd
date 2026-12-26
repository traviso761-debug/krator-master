extends "res://esper/es_town.gd"
## THEODIGA TODAY'S TOWN ON THE EAST BENCH (the owner, 2026-12-08: A+): settlements/theodiga/world/lay_town.js's records
## (godot/data/theodiga/town-laid.json: src/40-th-town.js's town, the page's design unchanged, set down on the bench in the world
## dam frame) drawn by the laid-town drawer Esper and Erehwon share (esper/es_town.gd): the scrap Xanadu set and the Qiblai kit
## through KratorMultikitCity, a volumetric box a building, the streets as ground strips. Its ground is the bake's own
## (town-ground.bin: the region's height_at sampled in the dam frame with the dam's cut made), so every lot sits where the
## bake seated it. Built under a node in the dam frame (the dam's foot and turn, scale 1): xa_theodiga_mount.gd places it.

const GROUND := "res://data/theodiga/town-ground"
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaShore := preload("res://xanadu/xa_shore.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")
const XsLakePlinths := preload("res://xsphere/xs_lake_plinths.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const GuArch := preload("res://guari/gu_arch.gd")
const KBuild := preload("res://krator/kbuild.gd")
const XaFields := preload("res://xanadu/xa_fields.gd")
const XaBridges := preload("res://xanadu/xa_bridges.gd")
const XaBushes := preload("res://xanadu/xa_bushes.gd")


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
		if XaShore.is_quay(L):
			n += XaShore.add_quay_colliders(L, body)
			continue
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
	stats["quay_landings"] = XaShore.build_landings(parent, _plan_lots(), Callable(ground, "height_at"))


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
## rise) from its foot (the point's verge past the street, pts [6]) to its coping WALL_T wide, its foot 0.3 m under its base. A wall
## over hill_town.js STEP_MIN is two courses (the owner, 2026-12-20, "break up the walls"): the lower to the ledge's level (pts [7]),
## a level ledge behind its coping (the open world's ground, grassed; a narrow SETBACK paved here as a shelf) and the upper course
## from its foot (pts [8]) to the ground. Limewashed counterforts stand against every course's face every BUTTRESS_EVERY m, the
## copings and shelves are flagstone. Where a stair lane crosses the street a flight runs along each course's face (rise 0.18, tread
## 0.28, 1.3 m wide), the upper one turning back over the ledge, so the lane goes on up the slope from the wall's top. One mesh a
## material, one body: a convex hull a wall segment, a counterfort, a ramp a flight
const FLIGHT_W := 1.3
const FLIGHT_RISE := 0.18
const FLIGHT_TREAD := 0.28
const BUTTRESS_EVERY := 9.0     # metres of wall between counterforts
const BUTTRESS_W := 1.1          # along the wall
const BUTTRESS_OUT := 0.8        # out from the face at its foot (a house's back stands BACK_GAP 1.6 m from it)
const SHELF_W := 3.5             # a ledge narrower than this is paved (the region's 4 m cells cannot draw it as ground)


## a point's courses: [foot (m from the street's line), base, top] for each, lower first (one where the wall is not stepped)
static func _courses(q: Array, hw0: float, ap0: float) -> Array:
	var deck := float(q[2])
	var top := float(q[5])
	var f1 := hw0 + (float(q[6]) if q.size() > 6 else ap0)
	var y1 := float(q[7]) if q.size() > 7 else top
	var out := [[f1, deck, y1]]
	if q.size() > 8 and float(q[8]) > 0.0:
		out.append([float(q[8]), y1, top])
	return out


func build_walls(parent: Node3D) -> void:
	var benches: Array = laid.get("benches", [])
	if benches.is_empty():
		return
	var pal := XaPbrMaterials.get_palette()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_cap := SurfaceTool.new()
	st_cap.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_pier := SurfaceTool.new()
	st_pier.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body := StaticBody3D.new()
	body.name = "BenchWallsBody"
	var n_seg := 0
	var wall_m := 0.0
	var tallest := 0.0
	var course_max := 0.0
	var stepped := 0
	var piers := 0
	var shelves := 0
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
		# the flights' crossings first: no counterfort within a flight's run of one
		var cross: Array = []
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
			if best > 0 and best < P.size() - 1:
				cross.append(best)
		var arc := 0.0
		var next_pier := BUTTRESS_EVERY * 0.5
		var cross_s: Array = []
		var acc := 0.0
		for i in range(P.size()):
			if i > 0:
				acc += Vector2(float((P[i] as Array)[0]), float((P[i] as Array)[1])).distance_to(Vector2(float((P[i - 1] as Array)[0]), float((P[i - 1] as Array)[1])))
			if cross.has(i):
				cross_s.append([acc, float((P[i] as Array)[5]) - float((P[i] as Array)[2])])
		for i in range(1, P.size()):
			var qa: Array = P[i - 1]
			var qb: Array = P[i]
			var a := Vector2(float(qa[0]), float(qa[1]))
			var c := Vector2(float(qb[0]), float(qb[1]))
			var na := Vector2(float(qa[3]), float(qa[4]))
			var nc := Vector2(float(qb[3]), float(qb[4]))
			var CA := _courses(qa, hw0, ap0)
			var CC := _courses(qb, hw0, ap0)
			if CA.size() > 1 or CC.size() > 1:
				stepped += 1
			# a point with one course meets a stepped one: its upper course is nil (its foot at its coping's back, base and top its top)
			for C_v: Variant in [CA, CC]:
				var C: Array = C_v
				if C.size() == 1:
					var c0: Array = C[0]
					C.append([float(c0[0]) + (float(c0[2]) - float(c0[1])) * bat + wt, float(c0[2]), float(c0[2])])
			var ncourse := 2 if (_courses(qa, hw0, ap0).size() > 1 or _courses(qb, hw0, ap0).size() > 1) else 1
			var seg_len := a.distance_to(c)
			var out := Vector3((na.x + nc.x) * 0.5, 0.0, (na.y + nc.y) * 0.5)
			for k in range(ncourse):
				var ka_: Array = CA[k]
				var kc_: Array = CC[k]
				var hwa := float(ka_[0])
				var hwc := float(kc_[0])
				var da := float(ka_[1])
				var dc := float(kc_[1])
				var ta := float(ka_[2])
				var tc := float(kc_[2])
				if ta - da < 0.35 and tc - dc < 0.35:
					continue
				if k == 0:
					ta = maxf(ta, da + 0.35)
					tc = maxf(tc, dc + 0.35)
				# the face's foot, its top battered back, the coping WALL_T behind
				var fa := a - na * hwa
				var fc := c - nc * hwc
				var ua := a - na * (hwa + (ta - da) * bat)
				var uc := c - nc * (hwc + (tc - dc) * bat)
				var kka := ua - na * wt
				var kkc := uc - nc * wt
				var ga := fa - na * (wt + (ta - da) * bat)
				var gc := fc - nc * (wt + (tc - dc) * bat)
				var A_f := Vector3(fa.x, da - 0.3, fa.y)
				var C_f := Vector3(fc.x, dc - 0.3, fc.y)
				var A_u := Vector3(ua.x, ta, ua.y)
				var C_u := Vector3(uc.x, tc, uc.y)
				var A_k := Vector3(kka.x, ta, kka.y)
				var C_k := Vector3(kkc.x, tc, kkc.y)
				var A_g := Vector3(ga.x, da - 0.3, ga.y)
				var C_g := Vector3(gc.x, dc - 0.3, gc.y)
				XsLakePlinths._quad(st, A_f, C_f, C_u, A_u, out + Vector3(0.0, bat, 0.0))
				# the coping: flagstone, a hand's breadth proud of the face
				var lip_a := Vector3(ua.x + na.x * 0.12, ta + 0.12, ua.y + na.y * 0.12)
				var lip_c := Vector3(uc.x + nc.x * 0.12, tc + 0.12, uc.y + nc.y * 0.12)
				var bk_a := Vector3(kka.x, ta + 0.12, kka.y)
				var bk_c := Vector3(kkc.x, tc + 0.12, kkc.y)
				XsLakePlinths._quad(st_cap, lip_a, lip_c, bk_c, bk_a, Vector3.UP)
				XsLakePlinths._quad(st_cap, Vector3(lip_a.x, ta - 0.1, lip_a.z), Vector3(lip_c.x, tc - 0.1, lip_c.z), lip_c, lip_a, out)
				XsLakePlinths._quad(st, A_k, C_k, C_g, A_g, -out)
				# the ends: a run's first and last segment closed
				if i == 1:
					XsLakePlinths._quad(st, A_f, A_u, A_k, A_g, Vector3(a.x - c.x, 0.0, a.y - c.y))
				if i == P.size() - 1:
					XsLakePlinths._quad(st, C_f, C_g, C_k, C_u, Vector3(c.x - a.x, 0.0, c.y - a.y))
				XsLakePlinths._add_convex_collider(body, kka, kkc, uc, ua, ga, gc, fc, fa, (ta + tc) * 0.5, minf(da, dc) - 0.3)
				n_seg += 1
				tallest = maxf(tallest, maxf(ta - da, tc - dc))
				course_max = maxf(course_max, maxf(ta - da, tc - dc))
				# a narrow ledge (a SETBACK) paved as a shelf from this course's coping back to the next one's foot
				if k == 0 and ncourse == 2:
					var la := float((CA[1] as Array)[0]) - (hwa + (ta - da) * bat + wt)
					var lc := float((CC[1] as Array)[0]) - (hwc + (tc - dc) * bat + wt)
					if la > 0.05 and lc > 0.05 and minf(la, lc) < SHELF_W:
						var s0 := kka
						var s1 := kkc
						var s2 := a - na * float((CA[1] as Array)[0])
						var s3 := c - nc * float((CC[1] as Array)[0])
						XsLakePlinths._quad(st_cap, Vector3(s0.x, ta + 0.08, s0.y), Vector3(s1.x, tc + 0.08, s1.y), Vector3(s3.x, tc + 0.08, s3.y), Vector3(s2.x, ta + 0.08, s2.y), Vector3.UP)
						shelves += 1
			# the counterforts: one every BUTTRESS_EVERY m along the bench, on each course's face, none on a flight's run
			while next_pier <= arc + seg_len:
				var u := (next_pier - arc) / maxf(seg_len, 0.01)
				var on_flight := false
				for cs_v: Variant in cross_s:
					var run := ceilf(float((cs_v as Array)[1]) / FLIGHT_RISE) * FLIGHT_TREAD
					if absf(next_pier - float((cs_v as Array)[0])) < run * 0.5 + 2.5:
						on_flight = true
				next_pier += BUTTRESS_EVERY
				if on_flight:
					continue
				var p := a.lerp(c, u)
				var nd := na.lerp(nc, u).normalized()
				var tg := (c - a).normalized()
				for k in range(ncourse):
					var foot := lerpf(float((CA[k] as Array)[0]), float((CC[k] as Array)[0]), u)
					var base := lerpf(float((CA[k] as Array)[1]), float((CC[k] as Array)[1]), u)
					var top := lerpf(float((CA[k] as Array)[2]), float((CC[k] as Array)[2]), u) - 0.5
					if top - base < 2.5:
						continue
					piers += _pier(st_pier, body, p, nd, tg, foot, base, top, bat)
			arc += seg_len
			wall_m += seg_len
		# the flights: where a stair lane's line comes within 3 m of the bench's line, a flight along each course's face, the upper
		# turning back over the ledge (a switchback)
		for best: int in cross:
			var q: Array = P[best]
			var p := Vector2(float(q[0]), float(q[1]))
			var nd := Vector2(float(q[3]), float(q[4]))
			var tg := (Vector2(float((P[best + 1] as Array)[0]), float((P[best + 1] as Array)[1])) - Vector2(float((P[best - 1] as Array)[0]), float((P[best - 1] as Array)[1]))).normalized()
			var CQ := _courses(q, hw0, ap0)
			var run0 := ceilf((float((CQ[0] as Array)[2]) - float((CQ[0] as Array)[1])) / FLIGHT_RISE) * FLIGHT_TREAD
			var start := -run0 * 0.5
			var dir := 1.0
			for k in range(CQ.size()):
				var K: Array = CQ[k]
				var rise := float(K[2]) - float(K[1])
				if rise < 0.6:
					continue
				var run := ceilf(rise / FLIGHT_RISE) * FLIGHT_TREAD
				_flight(st, body, p, nd, tg * dir, float(K[0]), float(K[1]), rise, bat, start)
				flights += 1
				# the next flight starts where this one landed, climbing back the other way
				start = -(start + run)
				dir = -dir
	if n_seg == 0:
		body.free()
		return
	for m_v: Variant in [[st, "terrace_stone", "BenchWalls"], [st_cap, "flagstone", "BenchWallCopings"], [st_pier, "rubble_limewash", "BenchWallPiers"]]:
		var m: Array = m_v
		var mi := MeshInstance3D.new()
		mi.name = str(m[2])
		mi.mesh = (m[0] as SurfaceTool).commit()
		mi.material_override = pal[str(m[1])] as Material
		parent.add_child(mi)
	parent.add_child(body)
	stats["bench_walls"] = n_seg
	stats["bench_wall_m"] = int(wall_m)
	stats["bench_wall_tallest"] = snappedf(tallest, 0.1)
	stats["bench_wall_course_max"] = snappedf(course_max, 0.1)
	stats["bench_wall_stepped"] = stepped
	stats["bench_wall_piers"] = piers
	stats["bench_wall_shelves"] = shelves
	stats["bench_flights"] = flights


## a counterfort against a course's face at p (the bench's line), its foot `foot` m back along -nd: BUTTRESS_W along the wall,
## BUTTRESS_OUT out at its foot and battered twice the wall's batter to its head, a sloped weathering on top; returns 1
static func _pier(st: SurfaceTool, body: StaticBody3D, p: Vector2, nd: Vector2, tg: Vector2, foot: float, base: float, top: float, bat: float) -> int:
	var h := top - base
	var face0 := p - nd * foot                       # the wall's face at the foot
	var face1 := p - nd * (foot + h * bat)            # and at the head
	var out0 := face0 + nd * BUTTRESS_OUT
	var out1 := face1 + nd * maxf(0.2, BUTTRESS_OUT - h * bat * 2.0 + h * bat)
	var hw := tg * (BUTTRESS_W * 0.5)
	var yb := base - 0.3
	var o0l := Vector3(out0.x - hw.x, yb, out0.y - hw.y)
	var o0r := Vector3(out0.x + hw.x, yb, out0.y + hw.y)
	var o1l := Vector3(out1.x - hw.x, top, out1.y - hw.y)
	var o1r := Vector3(out1.x + hw.x, top, out1.y + hw.y)
	var w0l := Vector3(face0.x - hw.x - nd.x * 0.3, yb, face0.y - hw.y - nd.y * 0.3)
	var w0r := Vector3(face0.x + hw.x - nd.x * 0.3, yb, face0.y + hw.y - nd.y * 0.3)
	var w1l := Vector3(face1.x - hw.x - nd.x * 0.3, top + 0.45, face1.y - hw.y - nd.y * 0.3)
	var w1r := Vector3(face1.x + hw.x - nd.x * 0.3, top + 0.45, face1.y + hw.y - nd.y * 0.3)
	var n3 := Vector3(nd.x, 0.0, nd.y)
	var t3 := Vector3(tg.x, 0.0, tg.y)
	XsLakePlinths._quad(st, o0l, o0r, o1r, o1l, n3 + Vector3(0.0, 0.3, 0.0))
	XsLakePlinths._quad(st, o0r, w0r, w1r, o1r, t3)
	XsLakePlinths._quad(st, w0l, o0l, o1l, w1l, -t3)
	XsLakePlinths._quad(st, o1l, o1r, w1r, w1l, Vector3.UP + n3)
	var sh := ConvexPolygonShape3D.new()
	sh.points = PackedVector3Array([o0l, o0r, o1l, o1r, w0l, w0r, w1l, w1r])
	var cs := CollisionShape3D.new()
	cs.shape = sh
	body.add_child(cs)
	return 1


## a flight against a course's face: its inner edge at the face's foot `foot` m back from p along -nd, from `start` m along tg,
## rising `rise` from `base` (rise 0.18, tread 0.28, FLIGHT_W wide), its steps reaching back to the battered face; a ramp its body
static func _flight(st: SurfaceTool, body: StaticBody3D, p: Vector2, nd: Vector2, tg: Vector2, foot: float, base: float, rise: float, bat: float, start: float) -> void:
	var nstep := int(ceilf(rise / FLIGHT_RISE))
	var run := nstep * FLIGHT_TREAD
	var o := p - nd * (foot - FLIGHT_W * 0.5) + tg * start
	var t3 := Vector3(tg.x, 0.0, tg.y)
	var n3 := Vector3(nd.x, 0.0, nd.y)
	for k in range(nstep):
		var y1 := base + (k + 1) * rise / nstep
		var s0 := o + tg * (k * FLIGHT_TREAD)
		var s1 := s0 + tg * FLIGHT_TREAD
		var hwv := nd * (FLIGHT_W * 0.5)
		var back := nd * (FLIGHT_W * 0.5 + (y1 - base) * bat)   # to the battered face at the step's height
		var c0 := s0 - back
		var c1 := s1 - back
		var c2 := s1 + hwv
		var c3 := s0 + hwv
		var yb := base - 0.2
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
	var pts := PackedVector3Array([Vector3(e0.x, base, e0.y), Vector3(e3.x, base, e3.y), Vector3(e1.x, base + rise, e1.y), Vector3(e2.x, base + rise, e2.y),
		Vector3(e0.x, base - 0.2, e0.y), Vector3(e3.x, base - 0.2, e3.y), Vector3(e1.x, base - 0.2, e1.y), Vector3(e2.x, base - 0.2, e2.y)])
	var sh := ConvexPolygonShape3D.new()
	sh.points = pts
	var cs := CollisionShape3D.new()
	cs.shape = sh
	body.add_child(cs)


## the walls' planting (the owner, 2026-12-20: "plant the ledges"): shrubs along every ledge between two courses (the sward's own
## near bushes, xa_bushes.gd: its shapes, leaf cards and three families of colour) and creepers hanging over the copings down
## each course's face, a ragged curtain of the same leaf cards following the batter. Placed by a hash of (bench, step along it),
## kept off the flights' runs and the counterforts. Shrubs a MultiMesh a shape, the creepers one mesh; no bodies (a walker on a
## ledge walks through a shrub as through the sward's)
const SHRUB_STEP := 2.4          # metres along a ledge a shrub's chance
const SHRUB_P := 0.62
const VINE_STEP := 1.5           # metres along a coping a creeper's chance
const VINE_P := 0.6
const PLANT_RANGE := 420.0
var ledge_shrubs: Array[Transform3D] = []


func build_planting(parent: Node3D) -> void:
	var benches: Array = laid.get("benches", [])
	if benches.is_empty():
		return
	var stairs: Array = []
	for w_v: Variant in (laid.get("ways", []) as Array):
		if str((w_v as Dictionary).get("cls", "")) == "stair":
			stairs.append((w_v as Dictionary)["pts"])
	var per: Array = []
	for q in range(XaBushes.SHAPES.size()):
		per.append([[], []])
	var sv := SurfaceTool.new()
	sv.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vines := 0
	ledge_shrubs.clear()
	for bi in range(benches.size()):
		var B: Dictionary = benches[bi]
		var P: Array = B["pts"]
		var hw0 := float(B["w"]) * 0.5
		var ap0 := float(B.get("apron", 0.0))
		var wt := float(B["wall_t"])
		var bat := float(B["batter"])
		# arc length a point, and the flights' runs along it (as build_walls finds them)
		var S: Array = [0.0]
		for i in range(1, P.size()):
			S.append(float(S[i - 1]) + Vector2(float((P[i] as Array)[0]), float((P[i] as Array)[1])).distance_to(Vector2(float((P[i - 1] as Array)[0]), float((P[i - 1] as Array)[1]))))
		var keep_off: Array = []
		for W_v: Variant in stairs:
			var best := -1
			var bd := 3.0
			for i in range(P.size()):
				var qq := Vector2(float((P[i] as Array)[0]), float((P[i] as Array)[1]))
				for s_v: Variant in (W_v as Array):
					var d := qq.distance_to(Vector2(float((s_v as Array)[0]), float((s_v as Array)[1])))
					if d < bd:
						bd = d
						best = i
			if best > 0 and best < P.size() - 1:
				var h := float((P[best] as Array)[5]) - float((P[best] as Array)[2])
				keep_off.append([float(S[best]), ceilf(h / FLIGHT_RISE) * FLIGHT_TREAD * 0.5 + 3.0])
		var total := float(S[S.size() - 1])
		# a point at arc length s: [position, outward normal, its courses]
		var at := func(s: float) -> Array:
			var i := 1
			while i < P.size() - 1 and float(S[i]) < s:
				i += 1
			var qa: Array = P[i - 1]
			var qb: Array = P[i]
			var u := clampf((s - float(S[i - 1])) / maxf(float(S[i]) - float(S[i - 1]), 0.01), 0.0, 1.0)
			var CA := _courses(qa, hw0, ap0)
			var CB := _courses(qb, hw0, ap0)
			var C: Array = []
			if CA.size() == CB.size():
				for k in range(CA.size()):
					var c3: Array = []
					for m in range(3):
						c3.append(lerpf(float((CA[k] as Array)[m]), float((CB[k] as Array)[m]), u))
					C.append(c3)
			return [Vector2(float(qa[0]), float(qa[1])).lerp(Vector2(float(qb[0]), float(qb[1])), u),
				Vector2(float(qa[3]), float(qa[4])).lerp(Vector2(float(qb[3]), float(qb[4])), u).normalized(), C]
		var clear_at := func(s: float, pad: float) -> bool:
			for ko_v: Variant in keep_off:
				if absf(s - float((ko_v as Array)[0])) < float((ko_v as Array)[1]) + pad:
					return false
			# the counterforts (build_walls: every BUTTRESS_EVERY from half of it)
			var r := fposmod(s - BUTTRESS_EVERY * 0.5, BUTTRESS_EVERY)
			return minf(r, BUTTRESS_EVERY - r) > BUTTRESS_W * 0.5 + pad
		# the ledges' shrubs
		var s := SHRUB_STEP * 0.5
		var k := 0
		while s < total - 1.0:
			k += 1
			var s0 := s
			s += SHRUB_STEP
			var hk := XaBushes.hsh(float(bi * 4099 + k), 11.0)
			if hk >= SHRUB_P or not bool(clear_at.call(s0, 0.6)):
				continue
			var A: Array = at.call(s0 + (XaBushes.hsh(float(bi * 4099 + k), 23.0) - 0.5) * SHRUB_STEP * 0.6)
			var C: Array = A[2]
			if C.size() < 2:
				continue
			var lo: Array = C[0]
			var hi: Array = C[1]
			var back := float(lo[0]) + (float(lo[2]) - float(lo[1])) * bat + wt + 0.35   # behind the lower coping
			var front := float(hi[0]) - 0.45                                             # before the upper course's foot
			if front - back < 0.9:
				continue
			var r := minf(0.55 + 0.6 * XaBushes.hsh(float(bi * 4099 + k), 37.0), (front - back) * 0.5)
			var off := lerpf(back + r * 0.8, front - r * 0.8, XaBushes.hsh(float(bi * 4099 + k), 41.0))
			var pos2: Vector2 = (A[0] as Vector2) - (A[1] as Vector2) * off
			var shape := int(XaBushes.hsh(float(bi * 4099 + k), 53.0) * XaBushes.SHAPES.size()) % XaBushes.SHAPES.size()
			var sh: Vector2 = XaBushes.SHAPES[shape]
			var hgt := (0.9 + 0.8 * XaBushes.hsh(float(bi * 4099 + k), 59.0)) * sh.y
			var basis := Basis(Vector3.UP, XaBushes.hsh(float(bi * 4099 + k), 61.0) * TAU).scaled(Vector3(r * sh.x, hgt, r * sh.x * 0.9))
			var tf := Transform3D(basis, Vector3(pos2.x, float(lo[2]) - 0.15, pos2.y))
			(per[shape][0] as Array).append(tf)
			(per[shape][1] as Array).append(XaBushes.bush_colour(XaBushes.hsh(float(bi * 4099 + k), 67.0), XaBushes.hsh(float(bi * 4099 + k), 71.0)) * XaBushes.LIFT)
			ledge_shrubs.append(tf)
		# the creepers over each course's coping
		s = VINE_STEP * 0.5
		k = 0
		while s < total - 0.8:
			k += 1
			var s0 := s
			s += VINE_STEP
			var A: Array = at.call(s0)
			var C: Array = A[2]
			for ci in range(C.size()):
				var K: Array = C[ci]
				var h := float(K[2]) - float(K[1])
				if h < 2.0:
					continue
				var hv := XaBushes.hsh(float(bi * 4099 + k), 101.0 + ci * 7.0)
				if hv >= VINE_P or not bool(clear_at.call(s0, 0.9)):
					continue
				var tg := ((at.call(minf(s0 + 0.5, total)) as Array)[0] as Vector2 - (at.call(maxf(s0 - 0.5, 0.0)) as Array)[0] as Vector2).normalized()
				var vlen := minf(h - 0.4, (2.5 + 6.0 * pow(XaBushes.hsh(float(bi * 4099 + k), 103.0 + ci * 7.0), 1.4)) * minf(1.0, h / 6.0))
				var wid := 1.3 + 1.5 * XaBushes.hsh(float(bi * 4099 + k), 107.0 + ci * 7.0)
				var col := XaBushes.bush_colour(XaBushes.hsh(float(bi * 4099 + k), 109.0 + ci * 7.0), XaBushes.hsh(float(bi * 4099 + k), 113.0 + ci * 7.0)) * XaBushes.LIFT * 1.35
				vines += _creeper(sv, A[0] as Vector2, A[1] as Vector2, tg, float(K[0]), float(K[1]), float(K[2]), bat, vlen, wid, col, bi * 4099 + k + ci * 31)
	for q in range(XaBushes.SHAPES.size()):
		var tl: Array = per[q][0]
		if tl.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = XaBushes._bush_mesh(q)
		mm.instance_count = tl.size()
		for m in range(tl.size()):
			mm.set_instance_transform(m, tl[m])
			mm.set_instance_color(m, (per[q][1] as Array)[m])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "LedgeShrubs%d" % q
		mmi.multimesh = mm
		mmi.visibility_range_end = PLANT_RANGE
		parent.add_child(mmi)
	if vines > 0:
		var mi := MeshInstance3D.new()
		mi.name = "WallCreepers"
		mi.mesh = sv.commit()
		mi.material_override = XaBushes._leaf_mat()
		mi.visibility_range_end = PLANT_RANGE
		parent.add_child(mi)
	stats["ledge_shrubs"] = ledge_shrubs.size()
	stats["wall_creepers"] = vines


## a creeper over a course's coping at p (the bench's line): a curtain wid m wide hanging vlen m down the face from the coping, its
## leaf cards (one each 0.24 m across a row, rows 0.32 m apart, ragged at the sides and thinning to a few strands at the foot) 0.1 m proud of the
## battered face; returns 1
static func _creeper(st: SurfaceTool, p: Vector2, nd: Vector2, tg: Vector2, foot: float, base: float, top: float, bat: float, vlen: float, wid: float, col: Color, vseed: int) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = vseed * 2654435761 + 7
	var rows := int(ceilf(vlen / 0.32))
	for r in range(rows + 2):
		var y := top + 0.15 - r * 0.32
		var thin := float(r) / float(maxi(rows, 1))
		var width := wid * (1.0 - 0.75 * thin * thin)
		var n := maxi(1, int(ceilf(width / 0.24)))
		if r == 0:
			n += 2                                   # the coping's own fringe, spilling over its lip
		for c in range(n):
			var along := rng.randf_range(-0.5, 0.5) * width
			var yy := y + rng.randf_range(-0.1, 0.1)
			var out := 0.1 + rng.randf_range(0.0, 0.12) + (0.18 if r == 0 else 0.0)
			var face := foot + (minf(yy, top) - base) * bat           # the face's setback at that height
			var ctr2 := p - nd * (face - out) + tg * along
			var ctr := Vector3(ctr2.x, yy, ctr2.y)
			var sz := rng.randf_range(0.32, 0.48) * (1.0 - 0.3 * thin)
			var ax := Vector3(tg.x, 0.0, tg.y).rotated(Vector3(nd.x, 0.0, nd.y), rng.randf_range(-0.6, 0.6)) * sz
			var ay := Vector3(0.0, 1.0, 0.0).rotated(Vector3(tg.x, 0.0, tg.y), rng.randf_range(-0.35, 0.35) - 0.25) * sz
			var nn := Vector3(nd.x, 0.45, nd.y).normalized()
			var shade := col * lerpf(0.72, 1.08, 1.0 - thin) * rng.randf_range(0.9, 1.1)
			var cs := [ctr - ax - ay, ctr + ax - ay, ctr + ax + ay, ctr - ax + ay]
			var uv := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
			for tri in [[0, 1, 2], [0, 2, 3]]:
				for m: int in tri:
					XaBushes.st_add(st, cs[m], nn, uv[m], shade)
	return 1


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
			["walls", func(): build_walls(parent)], ["planting", func(): build_planting(parent)], ["water", func(): build_water(parent)], ["fields", func(): build_fields(parent)],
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
		XaShore.seat_quays(out, Callable(ground, "height_at"))
	return out


## the census the bake wrote (the page's: people by quarter), for the sim and the tests
func census() -> Dictionary:
	return laid.get("census", {})

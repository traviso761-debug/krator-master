extends "res://esper/es_town.gd"
## MIṢṬ-GĀRḌAN, THE ORDER OF VIRIDIAN THOUGHT'S HEAD HOUSE AND TEA ESTATE (settlements/theodiga/PLAN-PROVINCE.md P6; settlements/
## viridian/PLAN.md V8): settlements/viridian/world/lay_estate.js's records (godot/data/viridian/estate-laid.json: the page's site,
## run unchanged on the ground Godot draws) drawn by the laid-town drawer (esper/es_town.gd), as Theodiga's town is:
##   buildings  the Qiblai kit (the great monastery, the colleges, the court, the stores, the lay lines) and the estate's own pieces
##              (the viridian pack: the withering lofts, the rolling and firing hall, the still-room, the physic garden ...)
##   pads       each pad's level blended into the bake's ground over its skirt (the page's terrainH, without the terraces' treads),
##              a battered stone terrace where a pad stands off the slope (xsphere/xs_lake_plinths.gd, xs02's, by preload)
##   tea        every hedge row on every tread (VTE.hedges on the fine ground), a clipped block every 1.6 m along its row,
##              MultiMeshes in 120 m cells, drawn to HEDGE_RANGE
##   ways       the road up the hollow, the way to the Green Gate, the paths on up to the spring, the High Garden and the hermitages
## Built under a node in the estate's frame (xa_viridian_mount.gd places it: the pin, y the datum).

const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")
const XsLakePlinths := preload("res://xsphere/xs_lake_plinths.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const KTexWire := preload("res://krator/ktex_wire.gd")
const XaTown := preload("res://xanadu/xa_theodiga_town.gd")
## the bake resampled in the estate's placed frame (lay_estate.js writePlaced)
const GROUND := "res://data/viridian/estate-placed"
const HEDGE_CHUNK := 120.0
const HEDGE_RANGE := 520.0
const HEDGE_SIZE := Vector3(0.95, 0.85, 1.7)   # a clipped tea hedge's block: across the row, high, along it (one 1.6 m step)


## the estate's ground: the bake's (estate-ground.bin, bilinear), each pad's level blended in over its skirt (89zva's terrainH)
class EstateGround:
	extends RefCounted
	var meta := {}
	var base: RefCounted = null
	var pads: Array = []

	func raw_height_at(x: float, z: float) -> float:
		return float(base.call("raw_height_at", x, z))

	func height_at(x: float, z: float) -> float:
		# inside a pad its level stands outright: a neighbour's skirt never reaches into a pad (the caravanserai's yard ends 3 m
		# from the court, 8 m above it; the step between them is the yard's retaining wall, not a slope across the court)
		for p_v: Variant in pads:
			var q: Dictionary = p_v
			if x >= float(q["x0"]) and x <= float(q["x1"]) and z >= float(q["z0"]) and z <= float(q["z1"]):
				return float(q["y"])
		var h := raw_height_at(x, z)
		for p_v: Variant in pads:
			var p: Dictionary = p_v
			var sk := float(p["skirt"])
			var dx := maxf(maxf(float(p["x0"]) - x, 0.0), x - float(p["x1"]))
			var dz := maxf(maxf(float(p["z0"]) - z, 0.0), z - float(p["z1"]))
			if dx >= sk or dz >= sk:
				continue
			var d := sqrt(dx * dx + dz * dz)
			if d >= sk:
				continue
			var t := clampf(d / sk, 0.0, 1.0)
			h += (float(p["y"]) - h) * (1.0 - t * t * (3.0 - 2.0 * t))
		return h


func _init() -> void:
	data_dir = "res://data/viridian/"
	laid_file = "estate-laid.json"
	default_kit = "qiblai"
	preload_camel_protos = false
	kit_order = ["qiblai", "viridian"]
	repo_root = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


## the kits' folder: the one that holds both the estate's pack and Qiblai's
static func kit_dir() -> String:
	for d: String in ["res://data/viridian/kits", "res://data/xanadu-lake/kits", "res://data/kits"]:
		if FileAccess.file_exists("%s/viridian.glb.json" % d) and FileAccess.file_exists("%s/qiblai.glb.json" % d):
			return d
	return "res://data/kits"


func load_data() -> bool:
	if not super.load_data():
		return false
	var g := XaTown.TownGround.new()
	if not g.load_from(GROUND):
		push_error("xa_viridian_estate: no %s.bin (godot/tools/viridian_ground.gd)" % GROUND)
		return false
	var eg := EstateGround.new()
	eg.base = g
	eg.pads = laid.get("pads", [])
	ground = eg
	# a variant the pack lacks is drawn as the key's #0 (as Theodiga's town); the ways' points as es_town draws them ([x, z])
	var kdir := kit_dir()
	var packs := {}
	for kid: String in kit_order:
		var mpath := "%s/%s.glb.json" % [kdir, kid]
		var M: Variant = JSON.parse_string(FileAccess.get_file_as_string(mpath)) if FileAccess.file_exists(mpath) else null
		packs[kid] = (M as Dictionary).get("prototypes", {}) if M is Dictionary else {}
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		var P: Dictionary = packs.get(str(L.get("kit", "qiblai")), {})
		if not P.is_empty() and not P.has(str(L["key"]) + "#" + str(int(L.get("v", 0)))):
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
	data_dir = kit_dir().trim_suffix("kits")
	super.build_buildings(town_root)
	data_dir = saved_dir


func build_colliders(parent: Node3D) -> void:
	var body: StaticBody3D = XaShapeBody.new()
	body.name = "EstateCollision"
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
		recs.append_array(XaFurnish.plan_lot(L_v as Dictionary)["records"])
	if recs.is_empty():
		return
	var fz := XaFurnish.new()
	fz.draw(parent, recs, "EstateFurniture", false, 58.0)
	stats["furniture_pieces"] = int(fz.stats.get("pieces", 0))


## the pads' terraces: each pad (89zva VT_PADS) a civic footprint to the lake towns' plinth builder, so where its level stands
## off the slope it gets a battered stone terrace with its coping and a stair
func build_plinths(parent: Node3D) -> void:
	var recs: Array = []
	for p_v: Variant in (laid.get("pads", []) as Array):
		var p: Dictionary = p_v
		var x0 := float(p["x0"])
		var z0 := float(p["z0"])
		var x1 := float(p["x1"])
		var z1 := float(p["z1"])
		recs.append({"id": p["id"], "key": "pad", "kind": "civic", "x": 0.5 * (x0 + x1), "z": 0.5 * (z0 + z1), "w": x1 - x0, "d": z1 - z0,
			"ry": 0.0, "y": float(p["y"])})
	if recs.is_empty():
		return
	var pal := XaPbrMaterials.get_palette()
	var pl: Dictionary = XsLakePlinths.build(recs, Callable(ground, "raw_height_at"), pal["terrace_stone"] as Material, pal["flagstone"] as Material, laid.get("ways", []) as Array)
	if pl["mesh"] != null:
		parent.add_child(pl["mesh"] as Node)
		parent.add_child(pl["body"] as Node)
	stats["plinths"] = int(pl["n"])
	stats["plinth_max_drop"] = snappedf(float(pl["max_drop"]), 0.1)


## the tea's leaf: the library's tea card (card.crop.tea, its albedo only: an alpha card) laid over a dense leaf-green ground and
## tiled triplanar over the block, an opaque leafy skin (cut out, the sprig card leaves the block mostly empty). The clipped-bush
## surface set (foliage.tea.clipped) draws it, laid in metres; the card stays for a checkout without the set, and for
## KRATOR_TEXWIRE=0
func _tea_mat() -> Material:
	var tea := {}
	KTexWire.put_library(tea, "tea", repo_root, "foliage.tea.clipped", Vector3(0.80, 0.92, 0.66), {"tile": Vector2(1.2, 1.2)})
	if tea.has("tea"):
		return tea["tea"]
	var m := StandardMaterial3D.new()
	var img := Image.new()
	if img.load(repo_root + "/core/materials/library/card.crop.tea/albedo.png") == OK:
		img.convert(Image.FORMAT_RGBA8)
		img.resize(512, 512, Image.INTERPOLATE_BILINEAR)
		var under := Color(0.13, 0.24, 0.09)
		for y in range(img.get_height()):
			for x in range(img.get_width()):
				var c := img.get_pixel(x, y)
				img.set_pixel(x, y, Color(under.r + (c.r - under.r) * c.a, under.g + (c.g - under.g) * c.a, under.b + (c.b - under.b) * c.a, 1.0))
		img.generate_mipmaps()
		m.albedo_texture = ImageTexture.create_from_image(img)
		m.uv1_triplanar = true
		m.uv1_scale = Vector3(4.0, 4.0, 4.0)
	else:
		push_warning("xa_viridian_estate: no card.crop.tea albedo; the tea is drawn flat green")
		m.albedo_color = Color(0.2, 0.34, 0.14)
	m.roughness = 0.8
	return m


## the tea: a clipped block every step along every row (lay_estate.js `hedges`: [x, z, y, a], a the row's bearing), a MultiMesh
## a 120 m cell so the camera and the sun's cascades cull them, drawn to HEDGE_RANGE
func build_tea(parent: Node3D) -> void:
	var mesh := BoxMesh.new()
	mesh.size = HEDGE_SIZE
	mesh.material = _tea_mat()
	var cells := {}
	var n := 0
	for row_v: Variant in (laid.get("hedges", []) as Array):
		for h_v: Variant in (row_v as Array):
			var q: Array = h_v
			var x := float(q[0])
			var z := float(q[1])
			var y := float(ground.call("height_at", x, z))
			var k := Vector2i(floori(x / HEDGE_CHUNK), floori(z / HEDGE_CHUNK))
			if not cells.has(k):
				cells[k] = []
			(cells[k] as Array).append(Transform3D(Basis(Vector3.UP, float(q[3])), Vector3(x, y + HEDGE_SIZE.y * 0.42, z)))
			n += 1
	var tea := Node3D.new()
	tea.name = "Tea"
	parent.add_child(tea)
	for k_v: Variant in cells.keys():
		var kc: Vector2i = k_v
		var mmi := _mm(tea, "Tea_%d_%d" % [kc.x, kc.y], mesh, cells[k_v] as Array, false)
		mmi.visibility_range_end = HEDGE_RANGE
		mmi.visibility_range_end_margin = 40.0
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	stats["tea_hedges"] = n
	stats["tea_cells"] = cells.size()


## the estate under `parent` (a node in the estate's frame)
func build(parent: Node3D) -> void:
	for s_v: Variant in [["buildings", func(): build_buildings(parent)], ["colliders", func(): build_colliders(parent)],
			["furniture", func(): build_furniture(parent)], ["plinths", func(): build_plinths(parent)],
			["tea", func(): build_tea(parent)], ["streets", func(): build_streets(parent)]]:
		var t0 := Time.get_ticks_msec()
		((s_v as Array)[1] as Callable).call()
		stats["ms_" + str((s_v as Array)[0])] = Time.get_ticks_msec() - t0

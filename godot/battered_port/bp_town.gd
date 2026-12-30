extends "res://esper/es_town.gd"
## Bè-tõ-pò's town (settlements/battered-port/PLAN-GODOT.md section 2), built from godot/data/battered-port/battered-port-laid.json
## (krator-laid-town: settlements/battered-port/bake_bp.js on core/city). Esper's town module (es_town.gd) where it fits, the
## Esper-only steps (the mudbrick wall, the date gardens, the leat's tanks) replaced by the isle's own:
##   buildings   the Eternian kit (eternian.glb) through KratorMultikitCity, one MultiMesh a proto surface, chunked by 120 m
##               cells (es_town._cull_ready); dressed for the exiles (_exile_dress: every ancestor door-mask cut off its
##               lintel and a chiselled blank basalt slab set in its place; no gold leaf: gold surfaces take the piece's stone)
##   seating     every lot set on its footprint's ground with at most 0.5 m of it cut into the slope; the rest of the fall is a
##               terrace: a battered masonry plinth (scoria, or columnar basalt on Bare-Stone Head) from below the lowest
##               ground up to the floor. The vault's lots stand on the cave's gallery, its wharf on a pier out of the cave's bed;
##               the boom towers on piers out of the sea
##   landings    the quays, docks and stages, collided by their own drawn solids (krator/kit_solids.gd), so one walks on the decks,
##               the steps and the low parts as they are drawn. The quays, the ferry's stage and the fishers' jetties are given the
##               steps up on to them that the kit does not draw (FLIGHTS); tests/landing_walk_test.gd walks over each
##   streets     ground-hugging strips along core/city's ways (flagstones on the avenues and main streets, packed earth on the
##               lanes), an alley ending where it would run into the vault; the Hoist 2 cliff stair as stone flights on its own
##               graded profile, with parapets
##   hoists      four inclined cliff hoists: graded rail beds on piers where the line stands off the cliff, iron rails and
##               sleepers, parapets either side, twin chains, a cradle at the foot and a winding house at the head with the
##               tsunami-hoist hero rig (data/stations/eternian_state/battered_port_tsunami_cliff_hoist_rig.glb)
##   the gong    the seamount watch's tsunami gong on its basalt frame beside the beacon tower
##   cisterns    the four tuff-contact springs' cisterns: a basalt ring round still water (core/water's still shader)
##   the vault   Da-wò-hò, the sea cave under the west rim: its vaulted shell, the mouth (the ground's triangles inside the cave
##               cut away, its collision replaced) and the bolt-hole tunnel west to the sea from its back wall
##   the shore   what people walk on where the ground does not do (bp_shore.gd, the laid extras.shore): the vault's quays, the
##               postern to its south beach, the causeways and stairs to the boom's towers
##   colliders   volumetric: a box a building (a wall ring with a door gap for the two walked-in interiors), a landing's solids, a
##               box a plinth, the stair's flights, the hoists' beds and parapets, the winding houses, the cradles, the gong's posts
## No English text in the world; every surface a library PBR set at world-metre scale (es_triplanar.gdshader).

const KKitSolids := preload("res://krator/kit_solids.gd")

const DIG_M := 0.5            # the most a building's floor is cut into its slope; the rest is terrace
const PLINTH_FOOT := 0.8      # how far a plinth runs under the lowest ground
const CELL_M := 240.0         # the procedural meshes' cells (culling and shadow cascades)
const STAIR_W := 3.4
const BpShore := preload("res://battered_port/bp_shore.gd")
const RAIL_GAUGE := 3.2
const BED_W := 5.6
## the pieces that are walked on: they are collided by their own drawn solids
const LANDINGS := ["et_quay", "et_dock", "et_canal_landing", "et_fish_landing", "et_ferry_landing"]
## and the way up on to one the kit draws none for, from the landward side (KKitSolids.add_flight): a jetty stands 1.18 m up, with a gap
## between it and its bank. (The quays and the ferry's stage have gangways laid to them from the street: extras.shore, bp_shore.gd)
const FLIGHTS := {
	"et_fish_landing": {"of": "timber", "x": [-1.4, 1.4], "z": -1.1, "y": 1.18, "steps": 2, "rise": 0.26, "run": -0.45, "foot": 0.0},
}

var walk_in_lots := {}        # lot id -> true: the interiors (bp_interiors.gd) the walker goes into: a wall ring, not a box
var vault: Dictionary = {}
var bolt: Dictionary = {}
var hoist_recs: Array = []    # per hoist: {id, x, zb, zt, ybot, ytop, prof: _hoist_bed, house: Vector3, cradle: Vector3}
var stair_prof: Array = []    # the cliff stair's own profile [[x, z, y]...]
var mask_sites := 0
var harbour: RefCounted = null # bp_harbour.gd's node (battered_port.gd sets it): the boom it draws is raised and lowered here
var burnt := {}               # lot id -> true once burn_lot charred it
var faults: Array = []        # the laid data's own disagreements with the ground (reported, not hidden)

var _cells := {}              # "mat|cx|cz" -> MeshBuild
var _cell_mat := {}           # "mat" -> Material
var _body: StaticBody3D = null


func _init() -> void:
	default_kit = "eternian"
	kit_order = ["eternian"]
	preload_camel_protos = false
	laid_file = "battered-port-laid.json"
	data_dir = "res://data/battered-port/"
	laid_down = []
	stats = {"lots_placed": 0, "kit_lots": 0, "massing_lots": 0, "plinths": 0, "street_strips": 0, "colliders": 0,
		"hoists": 0, "masks_blanked": 0, "gold_surfaces": 0, "cisterns": 0, "stair_steps": 0}


func load_data() -> bool:
	if not super.load_data():
		return false
	var ex: Dictionary = laid.get("extras", {}) if laid.get("extras") is Dictionary else {}
	vault = ex.get("vault", {}) if ex.get("vault") is Dictionary else {}
	bolt = ex.get("bolt_hole", {}) if ex.get("bolt_hole") is Dictionary else {}
	_add_venue_lots()
	for f_v: Variant in (laid.get("fixed", []) as Array):
		var f: Dictionary = f_v
		if str(f.get("kind", "")) == "council_hall" and f.has("lot"):
			walk_in_lots[str(f["lot"])] = true
	_clear_stairs()
	var fac := factor_lot()
	if not fac.is_empty():
		walk_in_lots[str(fac["id"])] = true
	return true


## a laid lot whose footprint covers the cliff stair (the bake put the Kettle's tally shed, cove:8, across its last
## flight) is moved square off the flight until it clears it by a metre, at most 9 m; one that would need more is a fault.
## The move is written into `laid`, so the sim, the interiors and the map all read the same place.
func _clear_stairs() -> void:
	var moved: Array = []
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		if str(L.get("key", "")) in LANDINGS:
			continue   # a landing stage is walked on: the stair may come down onto it
		var fd := _foot_dims(L)
		var ry: float = float(L.get("ry", 0.0))
		var ux := Vector2(cos(ry), -sin(ry))
		var uz := Vector2(sin(ry), cos(ry))
		var total := 0.0
		for _it in range(3):
			var c := Vector2(float(L["x"]), float(L["z"]))
			var push := Vector2.ZERO
			for w_v: Variant in (laid.get("ways", []) as Array):
				var w: Dictionary = w_v
				if str(w.get("cls", "")) != "stair":
					continue
				var pts: Array = w["pts"]
				for i in range(pts.size() - 1):
					var a := Vector2(float(pts[i][0]), float(pts[i][1]))
					var b := Vector2(float(pts[i + 1][0]), float(pts[i + 1][1]))
					var q := Geometry2D.get_closest_point_to_segment(c, a, b)
					var t := (b - a).normalized()
					var n := Vector2(-t.y, t.x)
					var off := (c - q).dot(n)
					var along := (c - q).dot(t)
					var ext_t := absf(ux.dot(t)) * fd.x * 0.5 + absf(uz.dot(t)) * fd.y * 0.5
					if absf(along) > ext_t:
						continue
					var ext_n := absf(ux.dot(n)) * fd.x * 0.5 + absf(uz.dot(n)) * fd.y * 0.5
					var need := ext_n + STAIR_W * 0.5 + 1.0
					if absf(off) < need:
						push += n * (signf(off) if absf(off) > 0.01 else 1.0) * (need - absf(off))
			if push.length() < 0.01:
				break
			L["x"] = float(L["x"]) + push.x
			L["z"] = float(L["z"]) + push.y
			total += push.length()
		if total > 0.01:
			moved.append("%s %.1f m" % [L["id"], total])
			if total > 9.0:
				faults.append("%s %s laid across the cliff stair, moved %.1f m off it" % [L["id"], L["key"], total])
	stats["lots_off_stairs"] = moved


## the systemic venues (settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3 and its appendix row for Battered Isle: BT-07, the
## Western-Pincer contraband transshipment cove, and a bonded warehouse; the customs house, et_customs_house, is the bake's),
## laid here so a re-bake keeps them: the bonded warehouse (the Eternian wooden hex warehouse of the harbour sheds) on the
## rim's Nine-Hull terrace (D2) by the Hexagonal Prize-Bazaar and Bullion Court (rim:13), and the BT-07 water-gate house (the
## Marr smuggler's water-gate house: no Eternian smuggler piece) at the west end of the Kettle quays under the cliff, toward
## the vault's mouth. Each on free ground (2026-12-15 probe: no lot, way, hoist bed, cistern, berth, the vault or the
## bolt-hole within 2.5 m), seated on its ground and terraced like every lot (_plan_lots). Each is a sim place by the lots'
## own kind table (bp_sim_layer.gd LOT_KIND "storage": a factors' store). (A bonded store on the cove, an et_warehouse there
## or a hex warehouse at the coal-barge landing, turned the sim test's cart checks red: clips at rim:1, then headway 2.6 m.)
const VENUE_LOTS := [
	{"id": "rim:venue:bonded", "kind": "storage", "key": "et_wood_hex_warehouse", "v": 0, "cls": "civic", "tier": "rim", "district": "D2", "venue": "bonded_warehouse",
		"role": "Nine-Hull Bonded Warehouse", "x": 41.0, "z": -420.0, "ry": 0.3, "w": 14.0, "d": 14.0, "h": 11.4, "people": 0, "households": 0},
	{"id": "cove:venue:smuggler", "kit": "marr", "kind": "storage", "key": "mar_smuggler_cellar", "v": 0, "cls": "civic", "tier": "cove", "district": "D6", "venue": "smuggler_cellar",
		"role": "BT-07 Western-Pincer Transshipment Water-Gate", "x": -188.0, "z": -100.0, "ry": 0.0, "w": 12.0, "d": 13.0, "h": 8.2, "people": 0, "households": 0},
]


func _add_venue_lots() -> void:
	var lots: Array = laid.get("lots", [])
	var have := {}
	for L_v: Variant in lots:
		have[str((L_v as Dictionary)["id"])] = true
	for V_v: Variant in VENUE_LOTS:
		if not have.has(str((V_v as Dictionary)["id"])):
			lots.append((V_v as Dictionary).duplicate(true))
	laid["lots"] = lots


## the factor's counting house the interiors furnish: the first lot whose role names a Factor House (the four trade lines'
## houses on the rim), else the first official villa on Nine-Hull Terrace
func factor_lot() -> Dictionary:
	var first := {}
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		if str(L.get("role", "")).contains("Factor House") and _room_ok(str(L.get("key", ""))):
			return L
		if first.is_empty() and str(L.get("role", "")).contains("Tally") and _room_ok(str(L.get("key", ""))):
			first = L
	if first.is_empty():
		for L_v: Variant in (laid.get("lots", []) as Array):
			var L: Dictionary = L_v
			if str(L.get("key", "")) == "et_customs_house" and _room_ok("et_customs_house"):
				return L
	return first


## a kit piece whose interior box can hold a room (the official villa's is its gate's, 0.4 m by 0.4 m)
func _room_ok(key: String) -> bool:
	var b: Array = (load("res://esper/es_interiors.gd") as GDScript).call("interior_box", "eternian", key)
	if b.size() < 6:
		return false
	return minf(absf(float(b[3]) - float(b[0])), absf(float(b[5]) - float(b[2]))) >= 4.0


func council_lot() -> Dictionary:
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		if walk_in_lots.has(str(L["id"])) and str(L.get("interior", "")) == "counting_court":
			return L
	return {}


# ------------------------------------------------------------------------------------------------------------ cells
func _mat_for(name: String) -> Material:
	if _cell_mat.has(name):
		return _cell_mat[name]
	var m: Material = null
	match name:
		"basalt":
			m = lib_mat("rock.basalt.flowbanded", 2.6)
		"scoria":
			# scoria blocks laid as masonry (the oxidised basalt set read as a pink and blue camouflage at plinth size)
			m = lib_mat("stone.tuff.hewn", 2.4, Vector3(0.52, 0.44, 0.42), 0.35)
		"tuff":
			m = lib_mat("stone.ashlar.tuff", 2.4)
		"flag":
			m = lib_mat("paving.flagstone", 3.0)
		"earth":
			m = lib_mat("earth.floor.packed", 2.4)
		"timber":
			m = lib_mat("wood.timber", 1.2)
		"planks":
			m = lib_mat("wood.weathered_brown_planks", 1.6)
		"iron":
			m = lib_mat("metal.iron.pitted", 1.0)
		"bronze":
			m = lib_mat("metal.bronze.verdigris", 1.2)
			if m.get_shader_parameter("normal_tex") == null:
				m.set_shader_parameter("normal_tex", _lib_tex("metal.bronze.verdigris", "normal.jpg", true))
		"cave":
			m = lib_mat("rock.palagonite", 3.2, Vector3(0.62, 0.62, 0.66), 0.5)
		"rope":
			m = lib_mat("fibre.rope", 0.6)
		_:
			m = lib_mat("stone.cut", 2.4)
	_cell_mat[name] = m
	return m


## the MeshBuild for a material in the 240 m cell over (x, z): the procedural parts are cut into cells so the camera and the
## sun's cascades cull them (es_town's perf rule)
func _mb(mat: String, x: float, z: float) -> MeshBuild:
	var k := "%s|%d|%d" % [mat, int(floor(x / CELL_M)), int(floor(z / CELL_M))]
	if not _cells.has(k):
		_cells[k] = MeshBuild.new()
	return _cells[k]


func _flush_cells(parent: Node3D, group: String) -> void:
	var root := Node3D.new()
	root.name = group
	parent.add_child(root)
	for k: String in _cells.keys():
		var mb: MeshBuild = _cells[k]
		var mat_name: String = k.get_slice("|", 0)
		var mi := _mi(root, k.replace("|", "_"), mb.mesh(_mat_for(mat_name)), true)
		_keep(mb)
		if mi != null:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_cells.clear()


func _box(mat: String, c: Vector3, half: Vector3, ry: float = 0.0) -> void:
	_mb(mat, c.x, c.z).box(c, half, Basis(Vector3.UP, ry))


## a box between two points (a beam, a rail, a chain bar): `w` across, `t` thick, its long axis a -> b
func _beam(mat: String, a: Vector3, b: Vector3, w: float, t: float) -> void:
	var d := b - a
	var L := d.length()
	if L < 1e-3:
		return
	var z := d / L
	var up := Vector3.UP if absf(z.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	var x := up.cross(z).normalized()
	var y := z.cross(x).normalized()
	_mb(mat, (a.x + b.x) * 0.5, (a.z + b.z) * 0.5).box((a + b) * 0.5, Vector3(w * 0.5, t * 0.5, L * 0.5), Basis(x, y, z))


func _col_box(c: Vector3, size: Vector3, basis: Basis = Basis.IDENTITY) -> void:
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.transform = Transform3D(basis, c)
	_body.add_child(cs)
	stats["colliders"] = int(stats.get("colliders", 0)) + 1


## a collider box along a -> b (an inclined flight or a rail bed's parapet), `w` across, `t` thick, its top on the line
func _col_beam(a: Vector3, b: Vector3, w: float, t: float) -> void:
	var d := b - a
	var L := d.length()
	if L < 1e-3:
		return
	var z := d / L
	var x := Vector3.UP.cross(z).normalized() if absf(z.y) < 0.95 else Vector3.RIGHT
	var y := z.cross(x).normalized()
	_col_box((a + b) * 0.5 - y * (t * 0.5), Vector3(w, t, L + 0.05), Basis(x, y, z))


## a collider round points of the world (a convex solid)
func _col_hull(pts: PackedVector3Array) -> void:
	var cs := CollisionShape3D.new()
	var hull := ConvexPolygonShape3D.new()
	hull.points = pts
	cs.shape = hull
	_body.add_child(cs)
	stats["colliders"] = int(stats.get("colliders", 0)) + 1


# ------------------------------------------------------------------------------------------------------------ seating
## a lot's footprint (the larger of the laid box and the kit piece's own: the two disagree for some keys, laid notes)
func _foot_dims(L: Dictionary) -> Vector2:
	var dims: Dictionary = _kit_dims(str(L.get("kit", default_kit)), str(L["key"]))
	return Vector2(maxf(float(L.get("w", 8.0)), float(dims.get("w", 0.0))), maxf(float(L.get("d", 8.0)), float(dims.get("d", 0.0))))


## whether (x, z) lies in a laid lot's footprint (grown by `pad` metres): a view or a walk does not start inside a house
func in_lot(x: float, z: float, pad := 0.0) -> bool:
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		var dx: float = x - float(L["x"])
		var dz: float = z - float(L["z"])
		if dx * dx + dz * dz > 900.0:
			continue
		var ry: float = float(L.get("ry", 0.0))
		var u: float = dx * cos(ry) - dz * sin(ry)
		var v: float = dx * sin(ry) + dz * cos(ry)
		var fd := _foot_dims(L)
		if absf(u) < fd.x * 0.5 + pad and absf(v) < fd.y * 0.5 + pad:
			return true
	return false


## the ground under a footprint on a 3 x 3 lattice (corners, edges, centre): [lo, hi]
func _foot_range(x: float, z: float, ry: float, w: float, d: float) -> Vector2:
	var c := cos(ry)
	var s := sin(ry)
	var lo := INF
	var hi := -INF
	for iu in range(3):
		for iv in range(3):
			var u: float = (float(iu) * 0.5 - 0.5) * w
			var v: float = (float(iv) * 0.5 - 0.5) * d
			var h: float = _gy(x + u * c + v * s, z - u * s + v * c)
			lo = minf(lo, h)
			hi = maxf(hi, h)
	return Vector2(lo, hi)


func in_vault(x: float, z: float, margin := 0.0) -> bool:
	if vault.is_empty():
		return false
	var dx: float = (x - float(vault["cx"])) / (float(vault["rx"]) + margin)
	var dz: float = (z - float(vault["cz"])) / (float(vault["rz"]) + margin)
	return dx * dx + dz * dz < 1.0


## the floor one stands on under the rock at (x, z): the vault's gallery (galleryY, its ledge round the cave; the cave's water
## between is no floor, so the gallery's height stands for the whole cave), the bolt-hole's towpath (y 1.0); NAN elsewhere
func floor_at(x: float, z: float) -> float:
	if in_vault(x, z):
		return float(vault.get("galleryY", 5.2))
	if not bolt.is_empty():
		var pts: Array = bolt["pts"]
		var q := Vector2(x, z)
		for i in range(pts.size() - 1):
			var a := Vector2(float(pts[i][0]), float(pts[i][1]))
			var c := Vector2(float(pts[i + 1][0]), float(pts[i + 1][1]))
			if q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, c)) < float(bolt.get("widthM", 11.0)) * 0.5:
				return 1.0
	return NAN


## every lot seated: y the floor; lo/hi the ground under it; plinth the terrace's height under the floor (0 none);
## seat "ground" (on the slope), "vault" (the cave's gallery, under the rock), "pier" (a tower on a pier out of the sea)
func _plan_lots() -> Array:
	if not _lots_cache.is_empty():
		return _lots_cache
	var out: Array = []
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = (L_v as Dictionary).duplicate()
		var fd := _foot_dims(L)
		var x: float = float(L["x"])
		var z: float = float(L["z"])
		var ry: float = float(L.get("ry", 0.0))
		var r := _foot_range(x, z, ry, fd.x, fd.y)
		L["fw"] = fd.x
		L["fd"] = fd.y
		L["lo"] = r.x
		L["hi"] = r.y
		var laid_y: float = float(L.get("y", r.x))
		if str(L.get("district", "")) == "D7" or (in_vault(x, z) and laid_y < r.y - 6.0):
			L["seat"] = "vault"
			L["y"] = laid_y
			L["lo"] = minf(r.x, laid_y)
			L["plinth"] = 0.0
			if laid_y < float(vault.get("galleryY", 5.2)) - 1.0:
				# lower than the gallery, over the cave's water: the wharf, on a pier out of the cave's bed
				L["lo"] = vault_bed()
				L["plinth"] = laid_y - vault_bed()
		elif laid_y > r.y + 3.0:
			# laid above the water on its own pier (the boom's towers on the jaws' tips)
			L["seat"] = "pier"
			L["y"] = laid_y
			L["plinth"] = laid_y - r.x
		else:
			L["seat"] = "ground"
			var y: float = maxf(r.x, r.y - DIG_M)
			L["y"] = y
			L["plinth"] = y - r.x
			if str(L.get("district", "")) == "D6" and r.y - r.x > 12.0:
				faults.append("%s %s laid on the quay bench stands on a %.0f m cliff in the ground (%.1f..%.1f m)" % [L["id"], L["key"], r.y - r.x, r.x, r.y])
		out.append(L)
	_lots_cache = out
	return out


# ------------------------------------------------------------------------------------------------------------ buildings
## Esper's kit folk stripped, then the exile dress (settlements/battered-port/src/48-bp-exile-dress.js: no closed-eyed
## ancestor mask above any door, no Heirs' gold): kits/eternian's etMask hangs a face over each door at the door's top + 0.62 m,
## 0.1 m proud of the face, in the piece's mask metal (terracotta or lead); those triangles go and a chiselled blank
## basalt slab takes the place. The gold leaf takes the piece's own stone.
func _strip_kit_folk() -> void:
	super._strip_kit_folk()
	_exile_dress()
	for pid: String in city.protos:
		var key := pid.get_slice(":", 1).get_slice("#", 0)
		if FLIGHTS.has(key):
			KKitSolids.add_flight(city.protos[pid], FLIGHTS[key])


func _exile_dress() -> void:
	var blanked := 0
	var gold := 0
	for pk: String in city.protos.keys():
		var P: Dictionary = city.protos[pk]
		var lm: Dictionary = (P.get("meta", {}) as Dictionary).get("lighting", {})
		var sites: Array = []
		for po_v: Variant in (lm.get("portals", []) as Array):
			var po: Dictionary = po_v
			if str(po.get("kind", "door")) != "door":
				continue
			var p := _v3(po.get("pos", "0 0 0"))
			sites.append(Vector3(p.x, p.y + float(po.get("h", 2.4)), p.z))
		var stone_mat: Material = null
		var stone_i := -1
		var surfs: Array = P["surfaces"]
		for si in range(surfs.size()):
			var fam := _fam(surfs[si])
			if fam in ["stone", "block", "paving", "lime", "brick"] and stone_i < 0:
				stone_i = si
				stone_mat = (surfs[si] as Dictionary).get("material")
		var cut_at: Array = []
		for si in range(surfs.size()):
			var S: Dictionary = surfs[si]
			var fam := _fam(S)
			if (fam == "gold" or fam == "gilt") and stone_mat != null:
				S["material"] = stone_mat
				gold += 1
			if sites.is_empty() or not (fam in ["terracotta", "lead"]):
				continue
			var got: Array = _cut_masks(S, sites)
			for g_v: Variant in got:
				if not cut_at.has(g_v):
					cut_at.append(g_v)
		for si in range(surfs.size() - 1, -1, -1):
			if bool((surfs[si] as Dictionary).get("empty", false)):
				surfs.remove_at(si)
				if si < stone_i:
					stone_i -= 1
		if cut_at.is_empty() or stone_i < 0:
			continue
		for site_v: Variant in cut_at:
			var st: Vector3 = site_v
			if KKitSolids.add_box(surfs[stone_i], Vector3(st.x, st.y + 0.62, st.z + 0.07), Vector3(0.48, 0.32, 0.07)):
				blanked += 1
	mask_sites = blanked
	stats["masks_blanked"] = blanked
	stats["gold_surfaces"] = gold


func _fam(S: Variant) -> String:
	var f: Variant = (S as Dictionary).get("fam", "")
	return str(f) if f != null else ""


## a kit json position: "x y z" (the pack's string form) or [x, y, z]
static func _v3(v: Variant) -> Vector3:
	if v is String:
		var p := (v as String).split(" ", false)
		if p.size() >= 3:
			return Vector3(float(p[0]), float(p[1]), float(p[2]))
		return Vector3.ZERO
	if v is Array and (v as Array).size() >= 3:
		return Vector3(float(v[0]), float(v[1]), float(v[2]))
	if v is Vector3:
		return v
	return Vector3.ZERO


## the triangles of a mask-metal surface that lie in a mask's box over a door; returns the door tops cut
func _cut_masks(S: Dictionary, sites: Array) -> Array:
	var arr: Array = S["arrays"]
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
	if I.is_empty():
		return []
	var keep := PackedInt32Array()
	var hit: Array = []
	for t in range(0, I.size(), 3):
		var c: Vector3 = (V[I[t]] + V[I[t + 1]] + V[I[t + 2]]) / 3.0
		var cut := false
		for s_v: Variant in sites:
			var s: Vector3 = s_v
			if Vector2(c.x - s.x, c.z - s.z).length() < 0.62 and c.y > s.y + 0.12 and c.y < s.y + 1.3:
				cut = true
				if not hit.has(s):
					hit.append(s)
				break
		if not cut:
			keep.append_array([I[t], I[t + 1], I[t + 2]])
	if keep.size() == I.size():
		return []
	if keep.is_empty():
		# the whole surface was masks: it goes (an empty index array cannot make a surface)
		S["empty"] = true
	arr[Mesh.ARRAY_INDEX] = keep
	S["arrays"] = arr
	S["tris"] = keep.size() / 3
	return hit


# ------------------------------------------------------------------------------------------------------------ terraces
## the terraces: a battered plinth under every lot that stands over its lowest ground (its dress names the stone), and the
## piers of the boom's towers out of the sea
func build_plinths() -> void:
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		var ph: float = float(L.get("plinth", 0.0))
		if ph < 0.15:
			continue
		var dress: Dictionary = L.get("dress", {}) if L.get("dress") is Dictionary else {}
		var mat := "basalt" if str(dress.get("plinth", "")) == "plinth_basalt" or str(L.get("seat", "")) in ["pier", "vault"] else "scoria"
		var x: float = float(L["x"])
		var z: float = float(L["z"])
		var ry: float = float(L.get("ry", 0.0))
		var y: float = float(L["y"])
		var lo: float = float(L["lo"]) - PLINTH_FOOT
		var hw: float = float(L["fw"]) * 0.5 + 0.35
		var hd: float = float(L["fd"]) * 0.5 + 0.35
		_battered(mat, Vector3(x, 0.0, z), ry, hw, hd, lo, y, minf(0.06 * (y - lo), 1.2))
		_col_box(Vector3(x, (lo + y) * 0.5, z), Vector3(hw * 2.0, y - lo, hd * 2.0), Basis(Vector3.UP, ry))
		stats["plinths"] += 1


## a battered block (a terrace's retaining walls): its top hw x hd at y1, its foot `batter` wider at y0
func _battered(mat: String, c: Vector3, ry: float, hw: float, hd: float, y0: float, y1: float, batter: float) -> void:
	var mb := _mb(mat, c.x, c.z)
	var B := Basis(Vector3.UP, ry)
	var p := func(u: float, v: float, y: float) -> Vector3: return Vector3(c.x, y, c.z) + B * Vector3(u, 0.0, v)
	var top := [p.call(-hw, -hd, y1), p.call(hw, -hd, y1), p.call(hw, hd, y1), p.call(-hw, hd, y1)]
	var bw := hw + batter
	var bd := hd + batter
	var bot := [p.call(-bw, -bd, y0), p.call(bw, -bd, y0), p.call(bw, bd, y0), p.call(-bw, bd, y0)]
	mb.quad(top[0], top[1], top[2], top[3], Vector3.UP)
	for i in range(4):
		var j := (i + 1) % 4
		var out_n: Vector3 = ((top[i] + top[j]) * 0.5 - Vector3(c.x, (y0 + y1) * 0.5, c.z))
		out_n.y = 0.0
		mb.quad(bot[i], bot[j], top[j], top[i], out_n.normalized())


# ------------------------------------------------------------------------------------------------------------ streets
func build_streets(town_root: Node3D) -> void:
	var flag := lib_mat("paving.flagstone", 3.0)
	var earth := lib_mat("earth.floor.packed", 2.4, Vector3(0.78, 0.70, 0.66), 0.5)
	var mb := MeshBuild.new()
	var eb := MeshBuild.new()
	var lift := {"avenue": 0.1, "main": 0.085, "side": 0.07, "lane": 0.06, "alley": 0.055, "path": 0.05}
	var wi := 0
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var cls := str(w.get("cls", "side"))
		if cls in ["stair", "tunnel", "walk"]:
			continue                                  # (a `walk` is built: bp_shore.gd)
		var pts: Array = w["pts"]
		var lf: float = float(lift.get(cls, 0.06)) + 0.0015 * (wi % 7)
		if cls == "path":
			_trodden(eb, pts, float(w["w"]), lf)
		else:
			_strip(mb if cls in ["avenue", "main"] else eb, pts, float(w.get("w", 5.0)), lf)
		wi += 1
		stats["street_strips"] += 1
	_mi(town_root, "Streets", mb.mesh(flag), false)
	_mi(town_root, "Lanes", eb.mesh(earth), false)
	_keep(mb)
	_keep(eb)


## a `path`, trodden earth, lies on the ground just as that is drawn, `lift` over it: it is cut along the ground's triangles, and its
## edges go in. (A strip takes the ground's height in rows two metres apart: on the spits the rock stood up through a tenth of it.)
## Its bends are gentle, its ends round
func _trodden(mb: MeshBuild, pts: Array, w: float, lift: float) -> void:
	var line := PackedVector2Array(pts.map(func(p: Array) -> Vector2: return Vector2(p[0], p[1])))
	var last := line.size() - 1
	var ahead: Array = range(last).map(func(i: int) -> Vector2: return (line[i + 1] - line[i]).normalized())
	var side: Array = range(last + 1).map(func(i: int) -> Vector2:          # half its width, to one side of each point
		var on: Vector2 = ahead[mini(i, last - 1)]
		var n: Vector2 = (ahead[maxi(i - 1, 0)] + on).normalized()
		return n.orthogonal() * w * 0.5 / n.dot(on))
	for i in last:
		for t: Vector2 in [Vector2(-1.0, 1.0), Vector2(1.0, 1.0 + VERGE), Vector2(-1.0, -1.0 - VERGE)]:
			var a: Vector2 = line[i] + side[i] * t.x
			var b: Vector2 = line[i] + side[i] * t.y
			var c: Vector2 = line[i + 1] + side[i + 1] * t.y
			var d: Vector2 = line[i + 1] + side[i + 1] * t.x
			var out := lift if absf(t.y) <= 1.0 else -0.18
			_lay(mb, [a, b, c], Vector3(lift, out, out))
			_lay(mb, [a, c, d], Vector3(lift, out, lift))
	for e in [0, last]:
		var r: Vector2 = side[e] * (1.0 if e == 0 else -1.0)                  # (from one side of its end round to the other)
		for k in 6:
			var p := r.rotated(-PI * k / 6.0)
			var q := r.rotated(-PI * (k + 1) / 6.0)
			_lay(mb, [line[e], line[e] + p, line[e] + q], Vector3(lift, lift, lift))
			_lay(mb, [line[e] + p, line[e] + p * (1.0 + VERGE), line[e] + q * (1.0 + VERGE)], Vector3(lift, -0.18, -0.18))
			_lay(mb, [line[e] + p, line[e] + q * (1.0 + VERGE), line[e] + q], Vector3(lift, -0.18, lift))


const VERGE := 0.08           # of half its width: how far out a path's edge goes into the ground


## a triangle of the plan laid on the ground as that is drawn, its corners so much over it
func _lay(mb: MeshBuild, tri: Array, over: Vector3) -> void:
	var T := PackedVector2Array(tri)
	var between := func(q: Vector2, C: PackedVector2Array, v: Vector3) -> float:
		return Geometry3D.get_triangle_barycentric_coords(Vector3(q.x, q.y, 0.0), Vector3(C[0].x, C[0].y, 0.0), Vector3(C[1].x, C[1].y, 0.0), Vector3(C[2].x, C[2].y, 0.0)).dot(v)
	for g: PackedVector3Array in ground.call("drawn_triangles", Rect2(T[0], Vector2.ZERO).expand(T[1]).expand(T[2])):
		var G := PackedVector2Array([Vector2(g[0].x, g[0].z), Vector2(g[1].x, g[1].z), Vector2(g[2].x, g[2].z)])
		for P: PackedVector2Array in Geometry2D.intersect_polygons(T, G):
			var top := Array(P).map(func(q: Vector2) -> Vector3:
				return Vector3(q.x, between.call(q, G, Vector3(g[0].y, g[1].y, g[2].y)) + between.call(q, T, over), q.y))
			for k in range(1, top.size() - 1):
				mb.tri(top[0], top[k], top[k + 1], Vector3.UP)


## the Hoist 2 cliff stair (the laid way `stair:*`): its profile follows the ground, smoothed and never cut more than a
## step under it; flights of 0.17 m risers on that profile, a parapet on either side, an inclined collider a flight, a landing at each
## turn. Its line runs on into the streets at its head and its foot: nothing of it is built there (its parapets stood across the
## promenade)
func build_stairs() -> void:
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		if str(w.get("cls", "")) != "stair":
			continue
		var pts: Array = w["pts"]
		var line: Array = []
		for i in range(pts.size() - 1):
			var a := Vector2(float(pts[i][0]), float(pts[i][1]))
			var b := Vector2(float(pts[i + 1][0]), float(pts[i + 1][1]))
			var n: int = maxi(1, int(ceil(a.distance_to(b) / 2.0)))
			for s in range(n):
				line.append(a.lerp(b, float(s) / n))
		line.append(Vector2(float(pts[-1][0]), float(pts[-1][1])))
		var ys: Array = []
		for p_v: Variant in line:
			ys.append(_gy((p_v as Vector2).x, (p_v as Vector2).y))
		# smoothed over 5 samples (10 m), kept within 0.35 m over the ground and never more than 0.15 m under it;
		# then raise any steep cliff flight whose middle dips into a convex shoulder so rock never pokes through treads
		var sm: Array = []
		for i in range(ys.size()):
			var acc := 0.0
			var k := 0
			for j in range(maxi(0, i - 2), mini(ys.size(), i + 3)):
				acc += float(ys[j])
				k += 1
			sm.append(clampf(acc / k, float(ys[i]) - 0.15, float(ys[i]) + 0.35) + 0.12)
		for _pass in range(3):
			for i in range(1, line.size() - 2):
				var a_c: Vector2 = line[i]
				var b_c: Vector2 = line[i + 1]
				if on_street(a_c, 3.0) or on_street(b_c, 3.0):
					continue
				for t_c: float in [0.25, 0.5, 0.75]:
					var p_c := a_c.lerp(b_c, t_c)
					var need_c: float = _gy(p_c.x, p_c.y) + 0.08 - lerpf(float(sm[i]), float(sm[i + 1]), t_c)
					if need_c > 0.0:
						sm[i] = float(sm[i]) + need_c
						sm[i + 1] = float(sm[i + 1]) + need_c
		stair_prof = []
		for i in range(line.size()):
			stair_prof.append([(line[i] as Vector2).x, (line[i] as Vector2).y, sm[i]])
		# (no parapet stands on the rails of a hoist that crosses on the level)
		var beds: Array = ((laid.get("extras", {}) as Dictionary).get("hoists", []) as Array).map(func(H: Dictionary) -> Array: return [H["x"], _hoist_bed(H)])
		var on_rails := func(p: Vector2) -> bool: return beds.any(func(bed: Array) -> bool: return absf(p.x - bed[0]) < RAIL_GAUGE * 0.5 + 0.3 \
			and bed[1].any(func(q: Array) -> bool: return q[2] == 1 and absf(p.y - q[0]) < 3.1))
		for i in range(line.size() - 1):
			var a2: Vector2 = line[i]
			var b2: Vector2 = line[i + 1]
			if on_street((a2 + b2) * 0.5, 0.3):
				continue
			var ya: float = sm[i]
			var yb: float = sm[i + 1]
			var dir := (b2 - a2).normalized()
			var ry := atan2(dir.x, dir.y)
			var L2: float = a2.distance_to(b2)
			var steps: int = maxi(1, int(ceil(absf(yb - ya) / 0.17)))
			for s in range(steps):
				var t0 := float(s) / steps
				var t1 := float(s + 1) / steps
				var pa := a2.lerp(b2, t0)
				var pb := a2.lerp(b2, t1)
				var yt: float = lerpf(ya, yb, t1) if yb > ya else lerpf(ya, yb, t0)
				var cy: float = yt - 0.35
				var cm := (pa + pb) * 0.5
				_box("tuff", Vector3(cm.x, cy, cm.y), Vector3(STAIR_W * 0.5, 0.35, maxf(L2 / steps, 0.12) * 0.5 + 0.01), ry)
				stats["stair_steps"] += 1
			# the stringers under the flight down to the ground, and the parapets either side
			var side := Vector2(-dir.y, dir.x) * (STAIR_W * 0.5 + 0.2)
			for sg: float in [-1.0, 1.0]:
				if not on_rails.call((a2 + b2) * 0.5 + side * sg):
					_stair_wall(a2 + side * sg, b2 + side * sg, ya, yb, side * sg)
			# Walkable hull through the middle of the drawn treads (BpShore.tread_line, matching bp_shore.gd),
			# so feet never sink a full 17 cm riser below the treads
			var hw := STAIR_W * 0.5 + 0.2
			var perp := Vector2(-dir.y, dir.x) * hw
			var base := minf(ya, yb) - 0.6
			var solid := PackedVector3Array([
				Vector3(a2.x + perp.x, base, a2.y + perp.y),
				Vector3(b2.x + perp.x, base, b2.y + perp.y),
				Vector3(b2.x - perp.x, base, b2.y - perp.y),
				Vector3(a2.x - perp.x, base, a2.y - perp.y),
			])
			for q: Vector2 in BpShore.tread_line(ya, yb, steps if absf(yb - ya) > 0.01 else 0):
				var p2 := a2.lerp(b2, q.x)
				solid.append(Vector3(p2.x + perp.x, q.y, p2.y + perp.y))
				solid.append(Vector3(p2.x - perp.x, q.y, p2.y - perp.y))
			_col_hull(solid)
			# where the line turns the square ends of two flights leave a wedge open on the outer side: a landing, and its parapet
			if i > 0 and not on_street((line[i - 1] + a2) * 0.5, 0.3):
				var d0: Vector2 = (a2 - line[i - 1]).normalized()
				var turn := d0.cross(dir)
				if absf(turn) > 0.01:
					var out0 := Vector2(-d0.y, d0.x) * -signf(turn) * (STAIR_W * 0.5 + 0.2)
					var out1 := side * -signf(turn)
					var top: Array = [a2, a2 + out0, a2 + out1].map(func(q: Vector2) -> Vector3: return Vector3(q.x, ya, q.y))
					_mb("tuff", a2.x, a2.y).tri(top[0], top[1], top[2], Vector3.UP)
					if not on_rails.call(a2 + (out0 + out1) * 0.5):
						_stair_wall(a2 + out0, a2 + out1, ya, ya, out0 + out1)
					var hull := PackedVector3Array()
					for q: Vector3 in top:
						hull.append(q)
						hull.append(q - Vector3(0.0, 0.6, 0.0))
					_col_hull(hull)
					stats["stair_landings"] = int(stats.get("stair_landings", 0)) + 1


## a wall along a side of the stair, from the ground to 0.95 m over the treads (ya and yb at its ends); `out` is away from the stair
func _stair_wall(a: Vector2, b: Vector2, ya: float, yb: float, out: Vector2) -> void:
	var n3 := Vector3(out.x, 0.0, out.y).normalized()
	var o := n3 * 0.2
	var A := Vector3(a.x, minf(_gy(a.x, a.y), ya - 0.4) - 0.6, a.y)
	var B := Vector3(b.x, minf(_gy(b.x, b.y), yb - 0.4) - 0.6, b.y)
	var At := Vector3(a.x, ya + 0.95, a.y)
	var Bt := Vector3(b.x, yb + 0.95, b.y)
	var mb := _mb("tuff", a.x, a.y)
	mb.quad(A + o, B + o, Bt + o, At + o, n3)
	mb.quad(B - o, A - o, At - o, Bt - o, -n3)
	mb.quad(At + o, Bt + o, Bt - o, At - o, Vector3.UP)
	mb.quad(A - o, A + o, At + o, At - o, (A - B).normalized())
	mb.quad(B + o, B - o, Bt - o, Bt + o, (B - A).normalized())
	_col_beam(At, Bt, 0.4, 1.6)


## the stair's tread height at (x, z): its smoothed profile at the nearest sample (the ground if no stair is built)
func stair_y(x: float, z: float) -> float:
	var best := INF
	var y := _gy(x, z)
	for r_v: Variant in stair_prof:
		var r: Array = r_v
		var d := Vector2(float(r[0]) - x, float(r[1]) - z).length_squared()
		if d < best:
			best = d
			y = float(r[2])
	return y


## the distance in plan from (x, z) to the nearest laid stair (the ways of class `stair`), INF if none
func stair_dist(x: float, z: float) -> float:
	var best := INF
	var p := Vector2(x, z)
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		if str(w.get("cls", "")) != "stair":
			continue
		var pts: Array = w["pts"]
		for i in range(pts.size() - 1):
			var a := Vector2(float(pts[i][0]), float(pts[i][1]))
			var b := Vector2(float(pts[i + 1][0]), float(pts[i + 1][1]))
			best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)))
	return best


# ------------------------------------------------------------------------------------------------------------ hoists
## a hoist's bed up the cliff by even steps of 3 m at most, from its foot to its head: [[z, how high its top is, what crosses it on the
## level there: 1 the cliff stair, 2 a street, 0 nothing], ...]
func _hoist_bed(H: Dictionary) -> Array:
	var x: float = float(H["x"])
	var zb: float = float((H["lift"] as Dictionary)["z"])
	var zt: float = float((H["top"] as Dictionary)["z"])
	var yb: float = _gy(x, zb) + 0.45
	var yt: float = float((H["top"] as Dictionary)["y"]) + 0.3
	var prof: Array = []
	var n: int = int(ceil(absf(zt - zb) / 3.0))
	var far := -1                             # the last point on a street at the foot
	for i in range(8):
		if on_street(Vector2(x, lerpf(zb, zt, float(i) / n)), 1.0):
			far = i
	for i in range(n + 1):
		var z: float = lerpf(zb, zt, float(i) / n)
		var yl: float = lerpf(yb, yt, float(i) / n)
		if far >= 0:
			yl = minf(yl, _gy(x, lerpf(zb, zt, float(far) / n)) + 0.76 * absf(zt - zb) * (i - far) / n) if i > far else -INF
		var yz := yl
		for px in range(-2, 3):               # (a rib of rock one node wide runs up under Hoists 2 and 3)
			yz = maxf(yz, _gy(x + px, z) + 0.45)
		# where the cliff stair crosses, the bed is sunk so the rail heads lie flush with its tread, if there is no room to walk under it
		var level := 0
		if stair_dist(x, z) < STAIR_W * 0.5 + 1.2 and yz - 0.6 < stair_y(x, z) + 2.4:
			level = 1
			yz = stair_y(x, z) - 0.28
		elif i <= far and on_street(Vector2(x, z), 1.0):
			level = 2
			yz = _gy(x, z) + 0.18 - 0.28
		prof.append([z, yz, level])
	return prof


## the four cliff hoists (laid extras.hoists): from the cradle on the quay bench (lift.z) up the cliff to the winding house at
## the head (top), the rails on the straight line between them where it stands off the cliff, on the ground plus the bed
## where the cliff bulges over it. A street across the foot is crossed on the level, the rail heads flush with its paving and the
## chains in a slot: the run lies on the ground to the far side of it and climbs back to its line from there
func build_hoists(parent: Node3D) -> void:
	var ex: Dictionary = laid.get("extras", {})
	hoist_recs = []
	for h_v: Variant in (ex.get("hoists", []) as Array):
		var H: Dictionary = h_v
		var x: float = float(H["x"])
		var prof := _hoist_bed(H)
		var zb: float = prof[0][0]
		var zt: float = prof[-1][0]
		var rec := {"id": str(H["id"]), "x": x, "zb": zb, "zt": zt, "ybot": _gy(x, zb) + 0.45, "ytop": float((H["top"] as Dictionary)["y"]) + 0.3, "prof": prof}
		for i in range(prof.size() - 1):
			var za: float = prof[i][0]
			var zb2: float = prof[i + 1][0]
			var ya: float = prof[i][1]
			var yb2: float = prof[i + 1][1]
			var level: int = maxi(prof[i][2], prof[i + 1][2])
			var A := Vector3(x, ya, za)
			var B := Vector3(x, yb2, zb2)
			# the bed: a basalt slab, its top on the line, piers under it where it stands off the ground
			var under := Vector3(0, za - zb2, yb2 - ya).normalized() * -0.3
			_beam("basalt", A + under, B + under, BED_W, 0.6)
			var gmid: float = minf(_gy(x - 2.4, (za + zb2) * 0.5), _gy(x + 2.4, (za + zb2) * 0.5))
			var ymid: float = (ya + yb2) * 0.5
			if ymid - gmid > 0.9 and i % 2 == 0:
				for sx: float in [-1.0, 1.0]:
					var px := x + sx * (BED_W * 0.5 - 0.5)
					if stair_dist(px, za) < STAIR_W * 0.5 + 0.8:
						continue                          # (nor on the stair that goes under it)
					var gp: float = _gy(px, za) - 0.6
					_box("basalt", Vector3(px, (gp + ya - 0.6) * 0.5, za), Vector3(0.45, maxf(0.2, (ya - 0.6 - gp) * 0.5), 0.45))
				_beam("basalt", Vector3(x - BED_W * 0.5 + 0.5, ya - 0.75, za), Vector3(x + BED_W * 0.5 - 0.5, ya - 0.75, za), 0.5, 0.4)
			# sleepers and the two rails
			var segL: float = A.distance_to(B)
			var sl: int = maxi(1, int(segL / 1.2))
			for s in range(sl):
				var P := A.lerp(B, (float(s) + 0.5) / sl)
				_beam("timber", P + Vector3(-RAIL_GAUGE * 0.5 - 0.4, 0.05, 0), P + Vector3(RAIL_GAUGE * 0.5 + 0.4, 0.05, 0), 0.26, 0.16)
			for sx: float in [-1.0, 1.0]:
				var o := Vector3(sx * RAIL_GAUGE * 0.5, 0.21, 0)
				_beam("iron", A + o, B + o, 0.09, 0.14)
				# the parapets either side of the bed (the shaft's walls: nobody walks across a working hoist), open where the
				# cliff stair or a street crosses the line (a crossing over the bed, the rails flush with it)
				var po := Vector3(sx * (BED_W * 0.5 - 0.2), 0.0, 0)
				var pm := (A + B) * 0.5 + po
				if level == 0 or (level == 1 and stair_dist(pm.x, pm.z) > STAIR_W * 0.5 + 1.6):
					_beam("basalt", A + po + Vector3(0, 0.55, 0), B + po + Vector3(0, 0.55, 0), 0.4, 1.1)
					_col_beam(A + po + Vector3(0, 1.1, 0), B + po + Vector3(0, 1.1, 0), 0.45, 1.8)
				else:
					stats["hoist_crossings"] = int(stats.get("hoist_crossings", 0)) + 1
				# the twin chains on their rollers, a hand over the rails (in a slot under them where the run is crossed)
				_beam("iron", A + Vector3(sx * 0.55, 0.16 if prof[i][2] else 0.62, 0), B + Vector3(sx * 0.55, 0.16 if prof[i + 1][2] else 0.62, 0), 0.05, 0.05)
			if level == 0 or stair_dist((A.x + B.x) * 0.5, (A.z + B.z) * 0.5) > STAIR_W * 0.5 + 0.6:
				_col_beam(A, B, BED_W, 0.8)
		# the cradle at the foot: a timber deck on posts with a frame over it (the lugger or skiff rides up in it), its uphill end in the
		# bank; the posts stand on the quay, and the deck on beams across from the one to the other
		var cy: float = float(prof[0][1]) + 0.55
		var cz: float = zb + 4.0
		_box("planks", Vector3(x, cy, cz), Vector3(3.0, 0.18, 9.0))
		for pz: float in [-8.5, 0.0, 8.5]:
			for px: float in [-3.6, 3.6]:
				var h2: float = (cy + 3.2 - minf(cy, _gy(x + px, cz + pz) - 0.5)) * 0.5
				_box("timber", Vector3(x + px, cy + 3.2 - h2, cz + pz), Vector3(0.16, h2, 0.16))
				_col_box(Vector3(x + px, cy + 3.2 - h2, cz + pz), Vector3(0.32, h2 * 2.0, 0.32))
			if pz >= 0.0:
				_beam("timber", Vector3(x - 3.9, cy - 0.9, cz + pz), Vector3(x + 3.9, cy - 0.9, cz + pz), 0.3, 0.3)
		for px: float in [-3.6, 3.6]:
			_beam("timber", Vector3(x + px, cy + 3.15, cz - 8.7), Vector3(x + px, cy + 3.15, cz + 8.7), 0.22, 0.22)
		_box("timber", Vector3(x, cy - 0.45, cz), Vector3(2.6, 0.3, 8.6))
		_col_box(Vector3(x, cy - 0.2, cz), Vector3(6.0, 0.8, 18.0))
		rec["cradle"] = Vector3(x, cy + 0.18, cz)
		# the winding house at the head: three basalt walls and a timber roof open to the hoist, the rig inside; stood off the
		# line to the east where the cliff stair comes down past the head
		var hz: float = zt - 5.5
		var x_line := x
		if stair_dist(x, hz) < 9.0:
			x += 9.5
			rec["house_offset"] = 9.5
		var hy: float = maxf(_gy(x, hz), maxf(_gy(x - 4.5, hz - 4.0), _gy(x + 4.5, hz - 4.0))) - 0.1
		var hy0: float = minf(_gy(x - 4.5, hz + 4.0), _gy(x + 4.5, hz + 4.0)) - 0.6
		_battered("basalt", Vector3(x, 0, hz), 0.0, 4.6, 4.2, hy0 - 0.8, hy, 0.3)
		_col_box(Vector3(x, (hy0 - 0.8 + hy) * 0.5, hz), Vector3(9.2, hy - hy0 + 0.8, 8.4))
		for w in [[Vector3(x - 4.3, hy + 2.6, hz), Vector3(0.3, 2.6, 4.2)], [Vector3(x + 4.3, hy + 2.6, hz), Vector3(0.3, 2.6, 4.2)],
				[Vector3(x, hy + 2.6, hz - 3.9), Vector3(4.6, 2.6, 0.3)]]:
			_box("basalt", w[0], w[1])
			_col_box(w[0], (w[1] as Vector3) * 2.0)
		_box("planks", Vector3(x, hy + 5.35, hz), Vector3(4.9, 0.15, 4.5))
		for bx: float in [-3.0, -1.0, 1.0, 3.0]:
			_box("timber", Vector3(x + bx, hy + 5.1, hz), Vector3(0.14, 0.12, 4.5))
		# the front posts (the roof's open side is held, not cantilevered)
		for px: float in [-4.3, 4.3]:
			_box("timber", Vector3(x + px, hy + 2.6, hz + 4.2), Vector3(0.2, 2.6, 0.2))
		rec["house"] = Vector3(x, hy, hz)
		var rig: Node3D = KratorHeroStationRig.make("battered_port_tsunami_cliff_hoist_rig", Transform3D(Basis(Vector3.UP, 0.0), Vector3(x, hy, hz + 0.6)))
		if rig != null and rig.get_child_count() > 0:
			parent.add_child(rig)
			rig.name = "HoistRig_" + str(H["id"])
			for g in rig.find_children("*", "GeometryInstance3D", true, false):
				(g as GeometryInstance3D).layers = 3
			_keep_model(rig)
			# (what stops the player there stops everybody: nobody goes between the posts, past the bucket)
			for stop: CollisionShape3D in rig.find_children("*", "CollisionShape3D", true, false):
				var box := AABB(stop.shape.points[0], Vector3.ZERO)
				for c: Vector3 in stop.shape.points:
					box = box.expand(c)
				var solid := MeshBuild.new()
				solid.box(rig.position + box.get_center(), box.size * 0.5, Basis.IDENTITY)
				_keep(solid)
			rec["rig"] = true
		elif rig != null:
			rig.free()
		# the chains from the winch down to the bed's head
		for sx: float in [-1.0, 1.0]:
			_beam("iron", Vector3(x + sx * 0.55, hy + 1.9, hz + 0.8), Vector3(x_line + sx * 0.55, float(prof[-1][1]) + 0.62, zt), 0.05, 0.05)
		hoist_recs.append(rec)
		stats["hoists"] += 1


# ------------------------------------------------------------------------------------------------------------ the gong
func build_gong() -> void:
	for f_v: Variant in (laid.get("fixed", []) as Array):
		var f: Dictionary = f_v
		if not (f.get("gong") is Dictionary):
			continue
		var g: Dictionary = f["gong"]
		var x: float = float(g["x"])
		var z: float = float(g["z"])
		var yaw: float = float(g.get("yaw", 0.0))
		var w: float = float(g.get("w", 5.4))
		var h: float = float(g.get("h", 6.8))
		var r: float = float(g.get("disc", 1.35))
		var ax := Vector3(cos(yaw), 0.0, -sin(yaw))
		var lo: float = minf(_gy(x - ax.x * w * 0.5, z - ax.z * w * 0.5), _gy(x + ax.x * w * 0.5, z + ax.z * w * 0.5))
		var hi: float = maxf(_gy(x - ax.x * w * 0.5, z - ax.z * w * 0.5), _gy(x + ax.x * w * 0.5, z + ax.z * w * 0.5))
		var y0: float = maxf(lo, hi - DIG_M)
		_battered("basalt", Vector3(x, 0, z), yaw, w * 0.5 + 0.6, 1.4, lo - 0.8, y0 + 0.3, 0.15)
		_col_box(Vector3(x, (lo - 0.8 + y0 + 0.3) * 0.5, z), Vector3(w + 1.2, y0 + 1.1 - lo, 2.8), Basis(Vector3.UP, yaw))
		for s: float in [-1.0, 1.0]:
			var p := Vector3(x, y0 + 0.3, z) + ax * (w * 0.5 * s)
			_box("basalt", p + Vector3(0, h * 0.5, 0), Vector3(0.32, h * 0.5, 0.32), yaw)
			_col_box(p + Vector3(0, h * 0.5, 0), Vector3(0.64, h, 0.64), Basis(Vector3.UP, yaw))
		var beam_y: float = y0 + 0.3 + h - 0.2
		_beam("iron", Vector3(x, beam_y, z) - ax * (w * 0.5 + 0.3), Vector3(x, beam_y, z) + ax * (w * 0.5 + 0.3), 0.3, 0.34)
		# the disc on two short chains
		var dc := Vector3(x, beam_y - 0.4 - r, z)
		for s: float in [-0.45, 0.45]:
			_beam("iron", Vector3(x, beam_y - 0.15, z) + ax * s, dc + ax * s * 0.6 + Vector3(0, r * 0.82, 0), 0.04, 0.04)
		var disc := CylinderMesh.new()
		disc.top_radius = r
		disc.bottom_radius = r
		disc.height = 0.1
		disc.radial_segments = 40
		disc.material = _mat_for("bronze")
		var dmi := MeshInstance3D.new()
		dmi.name = "TsunamiGong"
		dmi.mesh = disc
		# the disc's face toward the beacon's yaw: the cylinder's axis (y) turned onto the frame's normal
		dmi.transform = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, PI * 0.5), dc)
		_gong_parent.add_child(dmi)
		var boss := SphereMesh.new()
		boss.radius = r * 0.22
		boss.height = r * 0.2
		boss.material = _mat_for("bronze")
		var bmi := MeshInstance3D.new()
		bmi.mesh = boss
		bmi.name = "GongBoss"
		bmi.transform = dmi.transform
		_gong_parent.add_child(bmi)


var _gong_parent: Node3D = null


# ------------------------------------------------------------------------------------------------------------ cisterns
func build_cisterns(water_root: Node3D) -> void:
	var ex: Dictionary = laid.get("extras", {})
	for s_v: Variant in (ex.get("springs", []) as Array):
		var s: Dictionary = s_v
		if not (s.get("cistern") is Dictionary):
			continue
		var c: Dictionary = s["cistern"]
		var cx: float = float(c["x"])
		var cz: float = float(c["z"])
		var r: float = float(c.get("r", 6.0))
		var lo := INF
		var hi := -INF
		for k in range(16):
			var a := TAU * k / 16.0
			var h := _gy(cx + r * cos(a), cz + r * sin(a))
			lo = minf(lo, h)
			hi = maxf(hi, h)
		hi = maxf(hi, _gy(cx, cz))
		var lvl: float = hi + 0.15
		var top: float = lvl + 0.55
		var segs := 28
		for i in range(segs):
			var a0 := TAU * i / segs
			var a1 := TAU * (i + 1) / segs
			var mb := _mb("basalt", cx, cz)
			for ring in [[r, 1.0], [r - 0.6, -1.0]]:
				var rr: float = ring[0]
				var sgn: float = ring[1]
				var p0 := Vector3(cx + rr * cos(a0), lo - 1.0, cz + rr * sin(a0))
				var p1 := Vector3(cx + rr * cos(a1), lo - 1.0, cz + rr * sin(a1))
				mb.quad(p0, p1, Vector3(p1.x, top, p1.z), Vector3(p0.x, top, p0.z), Vector3(cos((a0 + a1) * 0.5), 0, sin((a0 + a1) * 0.5)) * sgn)
			mb.quad(Vector3(cx + r * cos(a0), top, cz + r * sin(a0)), Vector3(cx + r * cos(a1), top, cz + r * sin(a1)),
				Vector3(cx + (r - 0.6) * cos(a1), top, cz + (r - 0.6) * sin(a1)), Vector3(cx + (r - 0.6) * cos(a0), top, cz + (r - 0.6) * sin(a0)), Vector3.UP)
			var am := (a0 + a1) * 0.5
			_col_box(Vector3(cx + (r - 0.3) * cos(am), (lo - 1.0 + top) * 0.5, cz + (r - 0.3) * sin(am)), Vector3(0.6, top - lo + 1.0, r * TAU / segs + 0.1), Basis(Vector3.UP, -am))
		var disc := CylinderMesh.new()
		disc.top_radius = r - 0.6
		disc.bottom_radius = r - 0.6
		disc.height = 0.05
		disc.radial_segments = 32
		var wm := ShaderMaterial.new()
		wm.shader = STILL_SHADER
		disc.material = wm
		var wmi := _mi(water_root, "Cistern_" + str(c.get("id", "")), disc, false)
		wmi.position = Vector3(cx, lvl, cz)
		stats["cisterns"] += 1


## the springs' rills as the ground is to draw them (ground.json streams_lines): less what of each runs under the streets (the laid
## extras.culverts)
func open_rills(lines: Array) -> Array:
	var out: Array = []
	for L_v: Variant in lines:
		var L: Dictionary = L_v
		var pts: Array = L["pts"]
		var s := 0.0                                  # how far along the rill the point in hand is
		var run: Array = [pts[0]]
		var runs: Array = [run]
		var cuts: Array = ((laid.get("extras", {}) as Dictionary).get("culverts", []) as Array).filter(func(c: Dictionary) -> bool: return str(c["rill"]) == str(L["id"]))
		for i in range(pts.size() - 1):
			var a: Array = pts[i]
			var b: Array = pts[i + 1]
			var d := Vector2(float(a[0]), float(a[1])).distance_to(Vector2(float(b[0]), float(b[1])))
			var stops: Array = []                 # [metres along, does the water go under there]
			for c: Dictionary in cuts:
				for e: Array in [[float(c["s0"]) + MOUTH, true], [float(c["s1"]) - MOUTH, false]]:
					if e[0] > s and e[0] <= s + d:
						stops.append(e)
			for e: Array in stops:
				var t: float = (e[0] - s) / d
				run.append([lerpf(a[0], b[0], t), lerpf(a[1], b[1], t), lerpf(a[2], b[2], t)])
				if e[1]:
					run = []                      # (under the street: nobody's)
				else:
					run = [run[-1]]
					runs.append(run)
			run.append(b)
			s += d
		for k in runs.size():
			if (runs[k] as Array).size() > 1:
				var R := L.duplicate()
				R["id"] = "%s_%d" % [L["id"], k]
				R["pts"] = runs[k]
				out.append(R)
	return out


const MOUTH := 0.3                    # m: how far into its mouth a rill is drawn


## where a rill goes under a street and comes out of it again: a slab on two cheeks, dark behind
func build_culverts() -> void:
	for c_v: Variant in ((laid.get("extras", {}) as Dictionary).get("culverts", []) as Array):
		var c: Dictionary = c_v
		var a := Vector2(float(c["a"][0]), float(c["a"][1]))
		var b := Vector2(float(c["b"][0]), float(c["b"][1]))
		var u := (b - a).normalized()
		for e: Array in [[a, u], [b, -u]]:
			var in_: Vector2 = e[1]                   # into the street
			var p: Vector2 = e[0] + in_ * 0.3
			var g := _gy(p.x, p.y)
			var ry := atan2(in_.x, in_.y)
			for sg: float in [-1.0, 1.0]:
				var q: Vector2 = p + in_.orthogonal() * 0.92 * sg
				_box("basalt", Vector3(q.x, g + 0.12, q.y), Vector3(0.17, 0.52, 0.3), ry)
			_box("basalt", Vector3(p.x, g + 0.74, p.y), Vector3(1.17, 0.1, 0.36), ry)
			var back := p + in_ * 0.2
			_box("basalt", Vector3(back.x, g + 0.12, back.y), Vector3(0.75, 0.52, 0.08), ry)
			_col_box(Vector3(p.x, g + 0.3, p.y), Vector3(2.34, 1.08, 0.72), Basis(Vector3.UP, ry))
			stats["culvert_mouths"] = int(stats.get("culvert_mouths", 0)) + 1


# ------------------------------------------------------------------------------------------------------------ the vault
## the dome's height over (x, z) inside the cave (its floor at floorY, or `down` under that; its crown at crownY), -INF outside it
func vault_roof_y(x: float, z: float, down: float = 0.0) -> float:
	if vault.is_empty():
		return -INF
	var dx: float = (x - float(vault["cx"])) / float(vault["rx"])
	var dz: float = (z - float(vault["cz"])) / float(vault["rz"])
	var q: float = 1.0 - (dx * dx + dz * dz)
	if q <= 0.0:
		return -INF
	var f0: float = float(vault.get("floorY", -6.5)) - down
	return f0 + (float(vault.get("crownY", 18.0)) - f0) * sqrt(q)


## how deep the cave goes down
func vault_bed() -> float:
	return float(vault.get("floorY", -6.5)) - 1.0


## the mouth: the cave's east end past the cliff, open where the dome would close it
func _vault_open(x: float, y: float) -> bool:
	var m: Dictionary = vault.get("mouth", {})
	var mx: float = float(m.get("x", float(vault["cx"]) + float(vault["rx"])))
	return x > mx - 20.0 and y < float(m.get("crownY", 14.0))


## Da-wò-hò's shell (a vault of palagonite over the water, drawn from inside and out: inside the cave, and where it stands
## out of the cliff as the mouth's hood), the mouth's arch, the bolt-hole from its back wall. Its quays are bp_shore.gd's
func build_vault(parent: Node3D) -> void:
	if vault.is_empty():
		return
	var cx: float = float(vault["cx"])
	var cz: float = float(vault["cz"])
	var rx: float = float(vault["rx"])
	var rz: float = float(vault["rz"])
	var f0: float = vault_bed()
	var crown: float = float(vault.get("crownY", 18.0))
	var NU := 64
	var NV := 10
	var inner := MeshBuild.new()
	var outer := MeshBuild.new()
	var col := PackedVector3Array()
	var P := func(u: int, v: int) -> Vector3:
		var a := TAU * float(u) / NU
		var b := (PI * 0.5) * float(v) / NV
		return Vector3(cx + rx * cos(b) * cos(a), f0 + (crown - f0) * sin(b), cz + rz * cos(b) * sin(a))
	var holes: Array = BpShore.new(self).shell_holes()
	if not bolt.is_empty():
		holes.append(_bolt_mouth())
	for v in range(NV):
		for u in range(NU):
			var p00: Vector3 = P.call(u, v)
			var p10: Vector3 = P.call(u + 1, v)
			var p11: Vector3 = P.call(u + 1, v + 1)
			var p01: Vector3 = P.call(u, v + 1)
			var c := (p00 + p10 + p11 + p01) * 0.25
			if _vault_open(c.x, c.y):
				continue
			var n_in := (Vector3(cx, f0, cz) - c).normalized()
			for part: PackedVector3Array in BpShore.less_all(PackedVector3Array([p00, p10, p11, p01]), holes):
				for i in range(1, part.size() - 1):
					inner.tri(part[0], part[i], part[i + 1], n_in)
					outer.tri(part[0], part[i], part[i + 1], -n_in)
					col.append_array([part[0], part[i], part[i + 1]])
	var cave_mat := _mat_for("cave")
	_mi(parent, "VaultShell", inner.mesh(cave_mat), false)
	_keep(inner)
	_mi(parent, "VaultHood", outer.mesh(_mat_for("basalt")), true)
	var cbody := StaticBody3D.new()
	cbody.name = "VaultCollision"
	parent.add_child(cbody)
	var cs := CollisionShape3D.new()
	var cps := ConcavePolygonShape3D.new()
	cps.backface_collision = true
	cps.set_faces(col)
	cs.shape = cps
	cbody.add_child(cs)
	# its bed, deep under the water: who falls off the wharf stands on it, and walks out over the sea's floor, up to which it comes
	# at the mouth
	var bed := PackedVector3Array()
	for u in range(NU):
		var rim: Vector3 = P.call(u, 0)
		if _vault_open(rim.x, rim.y):
			rim.y = clampf(_gy(rim.x, rim.z) + 0.2, f0, -5.0)
		bed.append_array([rim, rim + Vector3.DOWN * 2.0])
	_col_hull(bed)
	# the mouth's arch: basalt voussoirs on the cave's east end
	var m: Dictionary = vault.get("mouth", {})
	var mx: float = float(m.get("x", cx + rx)) - 18.0
	var mw: float = float(m.get("w", 22.0))
	var mc: float = float(m.get("crownY", 14.5))
	for k in range(13):
		var t := PI * float(k) / 12.0
		var p := Vector3(mx, mc - 6.0 + 6.0 * sin(t), float(vault["cz"]) - cos(t) * mw * 0.5)
		_box("basalt", p, Vector3(1.2, 1.1, 1.3), 0.0)
	# the bolt-hole: a tube west from the vault's back wall, a towpath on its north side (from the basin on, by the boats' arch)
	if not bolt.is_empty():
		var bp: Array = bolt["pts"]
		var bw: float = float(bolt.get("widthM", 11.0))
		var bf: float = float(bolt.get("floorY", -5.2))
		var bc: float = float(bolt.get("crownY", 9.5))
		var tube := MeshBuild.new()
		var tcol := PackedVector3Array()
		var NA := 10
		var prev: Array = []
		var started := false
		for i in range(bp.size()):
			var p2 := Vector2(float(bp[i][0]), float(bp[i][1]))
			var nxt := Vector2(float(bp[mini(i + 1, bp.size() - 1)][0]), float(bp[mini(i + 1, bp.size() - 1)][1]))
			var prv := Vector2(float(bp[maxi(i - 1, 0)][0]), float(bp[maxi(i - 1, 0)][1]))
			var d := (nxt - prv).normalized()
			var nrm := Vector3(-d.y, 0.0, d.x)
			var ring: Array = []
			for k in range(NA + 1):
				var t := PI * float(k) / NA
				var rp := Vector3(p2.x, bf + (bc - bf) * sin(t), p2.y) + nrm * (cos(t) * bw * 0.5)
				ring.append(rp if i > 0 else rp + Vector3(d.x, 0.0, d.y) * (_shell_ahead(rp, d) - 0.4))
			if started:
				for k in range(NA):
					var a: Vector3 = prev[k]
					var b: Vector3 = prev[k + 1]
					var c3: Vector3 = ring[k + 1]
					var d3: Vector3 = ring[k]
					var mid := (a + b + c3 + d3) * 0.25
					var n_in := (Vector3(mid.x, bf, mid.z) - mid)
					n_in.y = maxf(n_in.y, -0.0)
					tube.quad(a, b, c3, d3, (Vector3(p2.x, bf + 1.0, p2.y) - mid).normalized())
					tcol.append_array([a, b, c3, a, c3, d3])
			prev = ring
			started = true
			# the towpath ledge along the north wall, a hand over the high water
			if i < bp.size() - 1:
				var q := Vector2(float(bp[i + 1][0]), float(bp[i + 1][1]))
				var side := Vector3(-(q - p2).normalized().y, 0.0, (q - p2).normalized().x) * (bw * 0.5 - 1.6)
				var ch: Dictionary = ((laid.get("extras", {}) as Dictionary).get("shore", {}) as Dictionary).get("channel", {})
				if i == 0 and ch.has("x0"):
					p2 = p2.lerp(q, clampf((float(ch["x0"]) - p2.x) / (q.x - p2.x), 0.0, 1.0))
				_beam("basalt", Vector3(p2.x, 0.6, p2.y) + side, Vector3(q.x, 0.6, q.y) + side, 2.6, 0.8)
				_col_beam(Vector3(p2.x, 1.0, p2.y) + side, Vector3(q.x, 1.0, q.y) + side, 2.6, 1.2)
		_mi(parent, "BoltHole", tube.mesh(cave_mat), false)
		_keep(tube)
		var tcs := CollisionShape3D.new()
		var tps := ConcavePolygonShape3D.new()
		tps.backface_collision = true
		tps.set_faces(tcol)
		tcs.shape = tps
		cbody.add_child(tcs)


## how far along `d` from a point inside it the vault's shell is
func _shell_ahead(p: Vector3, d: Vector2) -> float:
	var f0: float = float(vault.get("floorY", -6.5)) - 1.0
	var h: float = (p.y - f0) / (float(vault.get("crownY", 18.0)) - f0)
	var o := Vector2((p.x - float(vault["cx"])) / float(vault["rx"]), (p.z - float(vault["cz"])) / float(vault["rz"]))
	var e := Vector2(d.x / float(vault["rx"]), d.y / float(vault["rz"]))
	var b := o.dot(e)
	return (-b + sqrt(maxf(b * b - e.length_squared() * (o.length_squared() - 1.0 + h * h), 0.0))) / e.length_squared()


## the bolt-hole's section where it leaves the vault, as the sides of a hole through the shell's back wall (bp_shore.gd prism)
func _bolt_mouth() -> Array:
	var bp: Array = bolt["pts"]
	var a := Vector2(float(bp[0][0]), float(bp[0][1]))
	var d := (Vector2(float(bp[1][0]), float(bp[1][1])) - a).normalized()
	var bf: float = float(bolt.get("floorY", -5.2))
	var ring := PackedVector3Array()
	for k in range(11):
		var t := PI * float(k) / 10.0
		var o: float = cos(t) * float(bolt.get("widthM", 11.0)) * 0.5
		ring.append(Vector3(a.x - d.y * o, bf + (float(bolt.get("crownY", 9.5)) - bf) * sin(t), a.y + d.x * o))
	var d3 := Vector3(d.x, 0.0, d.y)
	var P: Array = BpShore.prism(ring, d3)
	P.append([-d3, -d3.dot(ring[0])])                 # (the back wall, not the mouth on the harbour)
	return P


## the ground's own triangles inside the cave cut away (the near ring's chunks over the vault), so the mouth opens on the cave
## and the cave is not roofed by the hill's underside; returns the triangles cut. A triangle that stays may have a corner that hangs
## in the cave, under its ceiling and over who walks on the quay (the rock over it is thinner there than the ground's cells are
## wide): that corner is lifted clear of the shell, in the mesh and in the ground's own heights
func cut_ground_for_vault(terrain_root: Node3D) -> int:
	if vault.is_empty():
		return 0
	var cx: float = float(vault["cx"])
	var cz: float = float(vault["cz"])
	var rx: float = float(vault["rx"])
	var rz: float = float(vault["rz"])
	var box := AABB(Vector3(cx - rx - 8.0, -200.0, cz - rz - 8.0), Vector3(2.0 * rx + 16.0, 600.0, 2.0 * rz + 16.0))
	var cut := 0
	var parts: Array = []                             # [chunk, its mesh's arrays]
	var lift := {}                                    # node of the near ring -> [its height, the height it is lifted to]
	var cell: float = float(ground.get("c_near"))
	var half: float = float(ground.get("h_near"))
	var node := func(p: Vector3) -> Vector2i: return Vector2i(((Vector2(p.x, p.z) + Vector2(half, half)) / cell).round())
	# es_ground's near chunks are TerrainRoot's own children, Near_<ci>_<cj>
	for ch in terrain_root.get_children():
		var mi := ch as MeshInstance3D
		if mi == null or mi.mesh == null or not str(mi.name).begins_with("Near_"):
			continue
		var ab: AABB = mi.mesh.get_aabb()
		ab.position += mi.position
		if not ab.intersects(box):
			continue
		var arrays: Array = mi.mesh.surface_get_arrays(0)
		parts.append([mi, arrays])
		var V0: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var I0: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		for t in range(0, I0.size(), 3):
			if _in_vault_rock((V0[I0[t]] + V0[I0[t + 1]] + V0[I0[t + 2]]) / 3.0 + mi.position):
				continue
			for k in 3:
				var p := V0[I0[t + k]] + mi.position
				var over := vault_roof_y(p.x, p.z, 1.0) + 0.35
				if p.y > float(vault["galleryY"]) + 1.5 and p.y < over and not _vault_open(p.x, over):
					lift[node.call(p)] = [p.y, over]
	var near: PackedFloat32Array = ground.get("near")
	for k: Vector2i in lift:
		near[k.y * int(ground.get("n_near")) + k.x] = lift[k][1]
	ground.set("near", near)
	stats["vault_ground_lifted"] = lift.size()
	for part: Array in parts:
		var mi: MeshInstance3D = part[0]
		var am := mi.mesh as ArrayMesh
		var fmt: int = am.surface_get_format(0)
		var arr: Array = part[1]
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		var lifted := false
		for i in V.size():
			var up: Array = lift.get(node.call(V[i] + mi.position), [])
			if not up.is_empty() and absf(V[i].y + mi.position.y - up[0]) < 0.01:      # (not a skirt's foot)
				V[i].y = up[1] - mi.position.y
				lifted = true
		arr[Mesh.ARRAY_VERTEX] = V
		var keep := PackedInt32Array()
		for t in range(0, I.size(), 3):
			var c: Vector3 = (V[I[t]] + V[I[t + 1]] + V[I[t + 2]]) / 3.0 + mi.position
			if _in_vault_rock(c):
				cut += 1
				continue
			keep.append_array([I[t], I[t + 1], I[t + 2]])
		if keep.size() == I.size() and not lifted:
			continue
		if keep.is_empty():
			mi.visible = false
			continue
		arr[Mesh.ARRAY_INDEX] = keep
		var flags := 0
		for ci in range(4):
			var sh: int = Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT + ci * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= fmt & (Mesh.ARRAY_FORMAT_CUSTOM_MASK << sh)
		var nm := ArrayMesh.new()
		nm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, flags)
		nm.surface_set_material(0, am.surface_get_material(0))
		mi.mesh = nm
	stats["vault_ground_cut"] = cut
	ground.set("cut_out", _in_vault_rock)
	return cut


## whether a triangle of the ground with this middle is in the cave's way
func _in_vault_rock(c: Vector3) -> bool:
	return vault_roof_y(c.x, c.z) > c.y - 0.5


## the collision the ground's hole over the vault leaves (es_ground's meta.holes): the ground's own triangles there as its mesh
## has them (es_ground._triangle), less those cut_ground_for_vault cuts, as a two-sided trimesh
func vault_hole() -> Dictionary:
	if vault.is_empty():
		return {}
	return {"x": float(vault["cx"]), "z": float(vault["cz"]), "r": float(vault["rx"]) + 2.0}


func build_vault_hole_collision(parent: Node3D) -> void:
	var H := vault_hole()
	if H.is_empty():
		return
	var c: float = float(ground.get("c_near"))
	var half: float = float(ground.get("h_near"))
	var n: int = int(ground.get("n_near"))
	var pad: float = float(H["r"]) + c
	var i0 := clampi(int(floor((float(H["x"]) - pad + half) / c)), 1, n - 2)
	var i1 := clampi(int(ceil((float(H["x"]) + pad + half) / c)), 1, n - 2)
	var j0 := clampi(int(floor((float(H["z"]) - pad + half) / c)), 1, n - 2)
	var j1 := clampi(int(ceil((float(H["z"]) + pad + half) / c)), 1, n - 2)
	var faces := PackedVector3Array()
	var gp := func(i: int, j: int) -> Vector3:
		var x := -half + i * c
		var z := -half + j * c
		return Vector3(x, float(ground.call("_near_at", x, z)), z)
	for j in range(j0, j1):
		for i in range(i0, i1):
			var a: Vector3 = gp.call(i, j)
			var b: Vector3 = gp.call(i + 1, j)
			var cc: Vector3 = gp.call(i + 1, j + 1)
			var d: Vector3 = gp.call(i, j + 1)
			var cell: Array[Vector3] = [a, cc, b, a, d, cc]
			if not (bool(ground.call("_adaptive")) and absf(b.y - d.y) > absf(a.y - cc.y)):
				cell = [a, d, b, b, d, cc]
			for t in [0, 3]:
				if not _in_vault_rock((cell[t] + cell[t + 1] + cell[t + 2]) / 3.0):
					faces.append_array(cell.slice(t, t + 3))
	var body := StaticBody3D.new()
	body.name = "VaultHoleGround"
	parent.add_child(body)
	var cs := CollisionShape3D.new()
	var cps := ConcavePolygonShape3D.new()
	cps.backface_collision = true
	cps.set_faces(faces)
	cs.shape = cps
	body.add_child(cs)


# ------------------------------------------------------------------------------------------------------------ the shore
## the walks round the harbour and in the vault (bp_shore.gd)
func build_shore() -> void:
	var shore := BpShore.new(self)
	shore.build()
	for k: String in shore.stats:
		stats["shore_" + k] = shore.stats[k]


# ------------------------------------------------------------------------------------------------------------ quay
## the quay's sea wall: a basalt face along the bench's edge where the bench stands over the water, bollards every 12 m; open where a
## landing's yard lies against it
func build_quay() -> void:
	var ex: Dictionary = laid.get("extras", {})
	var q: Dictionary = ex.get("quay", {})
	if not q.has("edge"):
		return
	var e: Array = q["edge"]
	var a := Vector2(float(e[0][0]), float(e[0][1]))
	var b := Vector2(float(e[1][0]), float(e[1][1]))
	var n: int = int(ceil(a.distance_to(b) / 4.0))
	var dir := (b - a).normalized()
	var out := Vector2(-dir.y, dir.x)
	# outward: toward the water (the lower side)
	var mid := (a + b) * 0.5
	if _gy(mid.x + out.x * 12.0, mid.y + out.y * 12.0) > _gy(mid.x - out.x * 12.0, mid.y - out.y * 12.0):
		out = -out
	for i in range(n):
		var p := a.lerp(b, (float(i) + 0.5) / n)
		var inb := p - out * 3.0
		var top: float = _gy(inb.x, inb.y)
		if top > 9.0 or top < 1.0:
			continue
		var c := p + out * 0.6
		if in_lot(c.x, c.y, 1.3):
			continue   # (the ferry's: one walks on to it from the street, and back)
		if on_street(c, 1.6):
			continue                                  # a lane goes through it down to the beach
		_box("basalt", Vector3(c.x, (top - 6.0) * 0.5 + 0.05, c.y), Vector3(2.05, (top + 6.0) * 0.5, 0.9), atan2(dir.x, dir.y) + PI * 0.5)
		_col_box(Vector3(c.x, (top - 6.0) * 0.5, c.y), Vector3(4.1, top + 6.0, 1.8), Basis(Vector3.UP, atan2(dir.x, dir.y) + PI * 0.5))
		if i % 3 == 0:
			_box("iron", Vector3(c.x - out.x * 0.4, top + 0.4, c.y - out.y * 0.4), Vector3(0.22, 0.4, 0.22))


var _streets: Array = []               # [the box a street lies in, its line, half its width], ...


## is a point on a street, or no more than `m` off one (the stair, the passage and the built walks are none)
func on_street(p: Vector2, m: float) -> bool:
	if _streets.is_empty():
		for w: Dictionary in laid.get("ways", []):
			if str(w.get("cls", "")) in ["stair", "tunnel", "walk"]:
				continue
			var L := PackedVector2Array((w["pts"] as Array).map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])))
			var box := Rect2(L[0], Vector2.ZERO)
			for q: Vector2 in L:
				box = box.expand(q)
			_streets.append([box, L, float(w.get("w", 4.0)) * 0.5])
	for S: Array in _streets:
		if (S[0] as Rect2).grow(S[2] + m).has_point(p):
			for i in range(S[1].size() - 1):
				if p.distance_to(Geometry2D.get_closest_point_to_segment(p, S[1][i], S[1][i + 1])) < S[2] + m:
					return true
	return false


# ------------------------------------------------------------------------------------------------------------ colliders
func build_colliders(parent: Node3D) -> void:
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		var key: String = str(L["key"])
		var ry: float = float(L.get("ry", 0.0))
		var y: float = float(L["y"])
		var dims: Dictionary = _kit_dims(str(L.get("kit", default_kit)), key)
		var w: float = float(dims.get("w", L.get("w", 8.0)))
		var d: float = float(dims.get("d", L.get("d", 8.0)))
		var h: float = float(dims.get("h", L.get("h", 6.0)))
		if walk_in_lots.has(str(L["id"])):
			_walk_in_colliders(L)
			continue
		if key in LANDINGS:
			# a landing stage is walked on: its decks, steps and low parts, each as it is drawn
			stats["colliders"] = int(stats.get("colliders", 0)) + KKitSolids.collide(_body, Transform3D(Basis(Vector3.UP, ry), Vector3(float(L["x"]), y, float(L["z"]))), _proto(L))
			continue
		# down to the footprint's low ground (the plinth under a house on a slope), so nothing walks in under its floor
		var yb: float = y if str(L.get("seat", "ground")) != "ground" else minf(y, float(L.get("lo", y))) - 0.3
		_col_box(Vector3(float(L["x"]), (yb + y + h) * 0.5, float(L["z"])), Vector3(w * 0.92, y + h - yb, d * 0.92), Basis(Vector3.UP, ry))


## a building the walker goes into: four walls round its interior box with a gap at its main door, the floor at the
## kit's habitable height, steps up to it at the door (risers under the walker's 0.42 m step)
func _walk_in_colliders(L: Dictionary) -> void:
	var ib: Array = _interior_box(L)
	if ib.size() < 6:
		return
	var x0: float = float(ib[0])
	var y0: float = float(ib[1])
	var z0: float = float(ib[2])
	var x1: float = float(ib[3])
	var y1: float = float(ib[4])
	var z1: float = float(ib[5])
	var door := main_door(L)
	var B := Basis(Vector3.UP, float(L.get("ry", 0.0)))
	var O := Vector3(float(L["x"]), float(L["y"]), float(L["z"]))
	var wall_h: float = minf(y1, y0 + 6.0) + 0.5
	var wt := 0.6
	var add := func(u0: float, u1: float, v0: float, v1: float, ya: float, yb: float) -> void:
		var c := O + B * Vector3((u0 + u1) * 0.5, (ya + yb) * 0.5, (v0 + v1) * 0.5)
		_col_box(c, Vector3(absf(u1 - u0), yb - ya, absf(v1 - v0)), B)
	# the floor slab, and the walls
	add.call(x0, x1, z0, z1, -1.0, y0)
	add.call(x0 - wt, x0, z0 - wt, z1 + wt, -1.0, wall_h)
	add.call(x1, x1 + wt, z0 - wt, z1 + wt, -1.0, wall_h)
	add.call(x0, x1, z0 - wt, z0, -1.0, wall_h)
	var dx0: float = float(door.get("u0", -1.2))
	var dx1: float = float(door.get("u1", 1.2))
	add.call(x0, dx0, z1, z1 + wt, -1.0, wall_h)
	add.call(dx1, x1, z1, z1 + wt, -1.0, wall_h)
	add.call(dx0, dx1, z1, z1 + wt, y0 + float(door.get("h", 3.0)), wall_h)
	# the steps: risers of y0 / 3 out from the door
	var nst: int = maxi(1, int(ceil(y0 / 0.36)))
	for s in range(nst):
		var top: float = y0 * float(nst - s) / nst
		add.call(dx0 - 0.4, dx1 + 0.4, z1 + float(s) * 0.5, z1 + float(s + 1) * 0.5 + (0.0 if s < nst - 1 else 0.5), -1.0, top)


## a lot's kit piece as the city keeps it
func _proto(L: Dictionary) -> Dictionary:
	return city.protos.get("eternian:%s#%d" % [str(L["key"]), int(L.get("v", 0))], city.protos.get("eternian:%s#0" % str(L["key"]), {})) if city != null else {}


func _interior_box(L: Dictionary) -> Array:
	var lm: Dictionary = (_proto(L).get("meta", {}) as Dictionary).get("lighting", {})
	return lm.get("interiorBox", []) as Array


## the main door of a piece (its portal furthest to the front, +z), as the span [u0, u1] along the front wall and its height
func main_door(L: Dictionary) -> Dictionary:
	var P: Dictionary = city.protos.get("eternian:%s#0" % str(L["key"]), {}) if city != null else {}
	var lm: Dictionary = (P.get("meta", {}) as Dictionary).get("lighting", {})
	var best_z := -INF
	for po_v: Variant in (lm.get("portals", []) as Array):
		var po: Dictionary = po_v
		if str(po.get("kind", "door")) == "door":
			best_z = maxf(best_z, _v3(po["pos"]).z)
	var u0 := INF
	var u1 := -INF
	var hh := 3.0
	for po_v: Variant in (lm.get("portals", []) as Array):
		var po: Dictionary = po_v
		var p := _v3(po["pos"])
		if str(po.get("kind", "door")) == "door" and absf(p.z - best_z) < 0.6:
			u0 = minf(u0, p.x - float(po.get("w", 1.2)) * 0.5)
			u1 = maxf(u1, p.x + float(po.get("w", 1.2)) * 0.5)
			hh = float(po.get("h", 3.0))
	if u0 == INF:
		return {"u0": -1.3, "u1": 1.3, "h": 3.0, "z": 0.0}
	return {"u0": u0 - 0.3, "u1": u1 + 0.3, "h": hh, "z": best_z}


# ------------------------------------------------------------------------------------------------------------ build
func build_all(town_root: Node3D, _wall_root: Node3D, _flora_root: Node3D, water_root: Node3D) -> void:
	_body = StaticBody3D.new()
	_body.name = "TownCollision"
	town_root.add_child(_body)
	_gong_parent = Node3D.new()
	_gong_parent.name = "Gong"
	town_root.add_child(_gong_parent)
	var fixtures := Node3D.new()
	fixtures.name = "Works"
	town_root.add_child(fixtures)
	var steps := [["buildings", func(): build_buildings(town_root)], ["plinths", func(): build_plinths()],
		["colliders", func(): build_colliders(town_root)], ["streets", func(): build_streets(town_root)],
		["stairs", func(): build_stairs()], ["hoists", func(): build_hoists(fixtures)], ["gong", func(): build_gong()],
		["cisterns", func(): build_cisterns(water_root)], ["culverts", func(): build_culverts()], ["quay", func(): build_quay()], ["vault", func(): build_vault(fixtures)],
		["shore", func(): build_shore()]]
	for s_v: Variant in steps:
		var t0 := Time.get_ticks_msec()
		((s_v as Array)[1] as Callable).call()
		stats["ms_" + str((s_v as Array)[0])] = Time.get_ticks_msec() - t0
	_flush_cells(town_root, "Masonry")
	var walls_left := 0
	for L_v: Variant in _plan_lots():
		if float((L_v as Dictionary).get("plinth", 0.0)) > 8.0:
			walls_left += 1
	stats["tall_plinths"] = walls_left
	stats["faults"] = faults.size()


# ------------------------------------------------------------------------------------------------------------ the sim's calls
## the chain boom across the jaws' throat raised (up: taut at the waterline, the throat shut) or lowered (sunk to the bed for
## a ship to pass); bp_sim_layer.gd calls it as the boom is worked
func set_boom(up: bool) -> void:
	if harbour != null and harbour.has_method("set_boom"):
		harbour.call("set_boom", up)


## a lot fired (es_town's burn: the fired range's look): its kit piece's instances hidden, and in their place the piece
## drawn to 72 % of its build order (the roofs and upper courses gone) under soot. -> false if unknown or burnt already
func burn_lot(id: String) -> bool:
	if burnt.has(id) or city_root == null:
		return false
	var L: Dictionary = {}
	for L_v: Variant in _plan_lots():
		if str((L_v as Dictionary)["id"]) == id:
			L = L_v
			break
	if L.is_empty():
		return false
	var at := Vector3(float(L["x"]), float(L["y"]), float(L["z"]))
	var pid := ""
	var hidden := 0
	var stack: Array = [city_root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch in n.get_children():
			stack.append(ch)
		var mmi := n as MultiMeshInstance3D
		if mmi == null or mmi.multimesh == null or not mmi.has_meta("krator_proto"):
			continue
		var mm := mmi.multimesh
		for i in range(mm.instance_count):
			var xf := mm.get_instance_transform(i)
			var o := (mmi.global_transform if mmi.is_inside_tree() else mmi.transform) * xf.origin
			if Vector2(o.x - at.x, o.z - at.z).length() < 0.05 and absf(o.y - at.y) < 3.0:
				mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), xf.origin))
				pid = str(mmi.get_meta("krator_proto"))
				hidden += 1
	# the lot's piece by its key (headless the renderer keeps no instance transforms, so none is found by place there)
	if pid == "" or not city.protos.has(pid):
		var want := "%s#%d" % [str(L["key"]), int(L.get("v", 0))]
		for pk: String in city.protos.keys():
			if pk == want or pk.ends_with(":" + want):
				pid = pk
				break
	stats["burn_hidden"] = hidden
	# a burnt-out shell is open: its occluder goes
	KratorOccluders.remove_building(city_root, id)
	if pid == ""or not city.protos.has(pid):
		return false
	var g := Node3D.new()
	g.name = ("Burnt_" + id).validate_node_name()
	g.transform = Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), at)
	for surf_v: Variant in (city.protos[pid]["surfaces"] as Array):
		var sm: ArrayMesh = KratorMultikitCity._slice_surface_mesh(surf_v, 0.72)
		if sm == null:
			continue
		var mi := MeshInstance3D.new()
		mi.mesh = sm
		mi.material_overlay = _soot_overlay()
		g.add_child(mi)
	city_root.add_child(g)
	burnt[id] = true
	stats["lots_burnt"] = burnt.size()
	return true

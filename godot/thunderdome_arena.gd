extends Node3D
## THE THUNDERDOME, a working arena (job D of the asset-pack study, HANDOFF-PACK-LESSONS-2026-12-16.md; the owner chose the
## post-apoc kit's `arena`). A scene of its own: the building from the post-apoc kit pack, and on it the show that
## arena/arena_plan.gd keeps (KArenaPlan: the timetable, the cards, the stage sets, the places and the crowd's schedule).
##   <godot> --path godot res://thunderdome_arena.tscn
##   ... '--' --cam=seat|floor|box|high          where the camera stands (default high); keys 1-4 the same, Space pauses
##   ... '--' --shots=<prefix> --at=30,80,...    a PNG at each show second (fixed 1/30 s steps), then quit
##   ... '--' --perf=<seconds> --perf-at=<s>     frame times measured for `perf` seconds from show second `perf-at`
##   ... '--' --pace=<k>                         every show time scaled by k (0.25: a session in about 2.5 minutes)
##   ... '--' --pool=<n>                         the most spectators (the plan's pool_max, default 240)
##
## What is drawn here, over the kit's building:
##   the stands   the kit's own stands cut out of its mesh (_strip_stands; their first tier saw no floor over the cage's
##                ring) and the plan's re-raked rows drawn in their place, every place seeing the whole fighting circle
##   the stairs   steel stairs: one up the podium's face in the ring corridor, then up an aisle in each quadrant
##   the box      on the north axis between the gates, raised so its guests see the floor itself: a deck, a purple drape,
##                canopy and chairs (BOX_COLOUR, used nowhere else in the arena), its own stair behind; its guests walk
##                in by the W gate and round the outer lane like everyone else
##   banners      hung at even steps from the cage's iron ring on the pit side, both ends on the ring
##   the gates    a portcullis in the E and W gate corridors (arena/arena_gate.gd), wide and high enough for every set piece on its
##                sledge, its bars drawn up into a frame over the lintel for whoever passes and down while a bout is fought
##                (_step_bars), its gong struck as each bout's fighters come out; beast cages by the E (beast) gate. The pit's own
##                gates before them, which the kit has too low for the set, are raised as high (arena/arena_pit_gate.gd)
##   the stage    each card's pieces (props packs: rocks, a felled tree, barricades, stakes, braziers) hauled in on a sledge
##                through the E or W gate by two hands before the bout, and out after, outside the fighting circle
##   the bouts    each card's fighters (the captives_and_arena people, their tier's outfit and weapon) and beasts walk out of
##                their gates and fight on the combat engine (krator/party/kparty_combat.gd); its result ends the bout
##   the crowd    the plan's spectators on the shared crowd (krator/sim_crowd.gd's external pool): they walk in, sit,
##                clap, rise and cheer when a fighter falls, and walk out; nobody sits where the floor cannot be seen

const Plan := preload("res://arena/arena_plan.gd")
const Gate := preload("res://arena/arena_gate.gd")
const PitGate := preload("res://arena/arena_pit_gate.gd")
const PartyCombat := preload("res://krator/party/kparty_combat.gd")
const Room := preload("res://krator/combat/kbody_room.gd")
const SkyScript := preload("res://krator/sky.gd")

const BOX_COLOUR := "5b2a86"            # the box's purple: nothing else in the arena is this colour
const BANNER_COLOURS := ["8a3a2c", "3b7f6e", "c99a2e"]   # the kit's own three (its emblem plates)
const SPECTATOR_PEOPLES := [["hazmat_and_trades", 0.35], ["frogmen", 0.25], ["izani", 0.25], ["bandits", 0.15]]
const HAULERS := 12
const DRAGGERS := 10                   # five pairs of attendants who drag the fallen off: the most there are in a bout
const FALL_S := 1.0                    # one who is struck down has fallen, and lies still, this long after
const ROUND_S := 1.5                   # a body taken up is brought round to the way it is drawn in this long
const SALUTE_S := 3.0                  # a bout's survivors stand this long, and then walk out
const WIN_CLIPS := ["fist_pump", "cheer_hands_up", "cheer_rally"]

@export var show_pace := 1.0
@export var headless_test := false

var plan: KArenaPlan = null
var sky: Node3D = null
var cam: Camera3D = null
var cam_mode := "high"
var arena_root: Node3D = null
var crowd: KratorSimCrowd = null
var spawner: KratorCaravanSpawner = null
var combat: Node = null
var fighters: Array = []                 # [{node, side, kind, home (gate), creature}]
var portcullis := {}                     # gate -> its portcullis (arena/arena_gate.gd)
var piece_nodes := {}                    # piece id -> {node, sledge}
var _glb_cache := {}
var _slots := {}
var paused := false
var shots: Array = []
var shot_prefix := ""
var perf_s := 0.0
var perf_at := -1.0
var _perf_proc: Array = []
var _perf_far := 0
var _sect: Array = [0.0, 0.0, 0.0]
var _pool_ms := 0.0
var _perf_pool := 0.0
var _perf_sect: Array = [0.0, 0.0, 0.0]
var _perf_ms: Array = []
var _perf_draws: Array = []
var _perf_prims: Array = []
var pool_max := 240
var stats := {"arena_tris": 0, "pieces_drawn": 0, "bouts": [], "bouts_engine": 0, "crowd_max": 0, "fighters_missing": 0}
var _after_walk := false
var drag_hands := {}                     # attendant slot -> actor, this frame (the plan's `pairs`: the two of pair n are 2n and 2n+1)


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shot_prefix = a.trim_prefix("--shots=")
		elif a.begins_with("--at="):
			for s: String in a.trim_prefix("--at=").split(","):
				shots.append(float(s))
		elif a.begins_with("--cam="):
			cam_mode = a.trim_prefix("--cam=")
		elif a.begins_with("--perf="):
			perf_s = float(a.trim_prefix("--perf="))
		elif a.begins_with("--perf-at="):
			perf_at = float(a.trim_prefix("--perf-at="))
		elif a.begins_with("--pace="):
			show_pace = float(a.trim_prefix("--pace="))
		elif a.begins_with("--pool="):
			pool_max = int(a.trim_prefix("--pool="))
	if headless_test:
		pool_max = mini(pool_max, 60)
	plan = Plan.new(5610, show_pace)
	plan.set_pool(pool_max)
	_stage()
	_build_arena()
	_build_stands()
	_build_stairs()
	_build_box_and_banners()
	_build_gates()
	spawner = KratorCaravanSpawner.new()
	add_child(spawner)
	_build_crowd()
	_place_camera()
	print("THUNDERDOME census=%s pool=%d" % [plan.census(), pool_max])


func phase_name() -> String:
	return plan.phase


func report() -> Dictionary:
	var r := stats.duplicate(true)
	r["census"] = plan.census()
	r["log"] = plan.history
	return r


# ---------------------------------------------------------------------------- the place

func _ground(_x: float, _z: float) -> float:
	return 0.0


func _stage() -> void:
	sky = SkyScript.new()
	sky.set("hour", 15.5)
	sky.set("running", false)
	add_child(sky)
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(240, 240)
	g.mesh = pm
	g.material_override = KProcMesh.lib_mat("earth.floor.packed", 3.0, "b49a76")
	g.name = "Ground"
	add_child(g)
	# the pit's sand, in place of the kit's pit discs (cut out with the stands: their "plain" family comes out of the pack
	# as a dark green ground in Godot; the kit draws them sand, 0xd8c088 to 0xc8a86a): inside the pit wall, flush with the
	# kit's plaza disc (0.04 m)
	var sand := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = WALL_SAND + 0.3
	cm.bottom_radius = WALL_SAND + 0.3
	cm.height = 0.02
	cm.radial_segments = 96
	cm.rings = 1
	sand.mesh = cm
	sand.position = Vector3(0, 0.035, 0)
	# the kit's sand colour itself (0xd8c088) with the set's normal and roughness for grain (its albedo, a dark brown,
	# would not lift to sand without blowing out under AgX)
	var sm2 := (KProcMesh.lib_mat("earth.floor.packed", 2.5, "ffffff", 0.0, 0.95) as StandardMaterial3D).duplicate() as StandardMaterial3D
	sm2.albedo_texture = null
	sm2.albedo_color = Color.html("d8c088")
	sm2.metallic_specular = 0.2
	sand.material_override = sm2
	sand.name = "PitSand"
	add_child(sand)
	cam = Camera3D.new()
	cam.fov = 60.0
	cam.far = 900.0
	add_child(cam)


func _build_arena() -> void:
	var city := KratorMultikitCity.new("res://data/kits", "post-apoc")
	city.enable_lighting = false
	city.only_protos["post-apoc:arena#0"] = true
	if not city.ensure_kit("post-apoc"):
		push_warning("thunderdome: the post-apoc kit pack is missing (godot/data/kits/post-apoc.glb)")
		return
	arena_root = city.build_plan({"lots": [{"id": "arena", "key": "arena", "kit": "post-apoc", "x": 0.0, "y": 0.0, "z": 0.0, "ry": 0.0}]}, {})
	arena_root.name = "Thunderdome"
	add_child(arena_root)
	chains = 0
	# the chain-link's materials, by the pack's surface families (the materials themselves carry no names)
	chain_mats.clear()
	var other_mats := {}
	var fam := {_chain_mat(): "chain"}
	var P: Dictionary = city.protos.get("post-apoc:arena#0", {})
	for sd: Dictionary in P.get("surfaces", []):
		var mt: Variant = sd.get("material")
		if mt == null:
			continue
		fam[mt] = str(sd.get("fam", ""))
		if str(sd.get("fam", "")) == "chain":
			chain_mats[(mt as Object).get_instance_id()] = true
		else:
			other_mats[(mt as Object).get_instance_id()] = true
	for k: int in chain_mats.keys():
		if other_mats.has(k):
			push_warning("thunderdome: the chain-link's material is shared with another family; left as it is")
			chain_mats.erase(k)
	stats["stands_tris_cut"] = _strip_stands(arena_root, Transform3D.IDENTITY)
	PitGate.raise(arena_root, fam)
	stats["chain_surfaces"] = chains
	stats["chain_mats"] = chain_mats.size()
	stats["arena_surfaces"] = surf_info.duplicate()
	stats["arena_tris"] = _count_tris(arena_root)


## the kit's stands, cut out of its mesh: every triangle whose middle lies between the pit wall's tyres and the rear screen
## (r 12.3-24.2) and above the ground, except the S tunnel's (containers, roof, arches), the E and W gate corridors' and
## the gates' own lamps. What stays: the pit, its wall and gates, the cage, the screen, the light poles and the plaza.
## The re-raked stands and the box (arena_plan.gd) are drawn in their place. Returns the triangles cut
static func _stand_tri(c: Vector3) -> bool:
	var r := Vector2(c.x, c.z).length()
	if r < WALL_SAND and c.y < 0.15:
		return true                        # the kit's pit discs and its ring line: the scene's sand is laid in their place
	if r < 12.3 or r > 24.2 or c.y < 0.08:
		return false
	if absf(c.x) < 4.7 and c.z > 11.6:
		return false                       # the tunnel
	if absf(c.z) < 3.4 and absf(c.x) > 10.5:
		return false                       # the E and W corridors
	return true


func _strip_stands(n: Node, xf: Transform3D) -> int:
	var cut := 0
	var here := xf * (n as Node3D).transform if n is Node3D else xf
	if n is MeshInstance3D and (n as MeshInstance3D).mesh is ArrayMesh:
		var res := _strip_mesh((n as MeshInstance3D).mesh as ArrayMesh, here)
		(n as MeshInstance3D).mesh = res[0]
		cut += int(res[1])
	elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null and (n as MultiMeshInstance3D).multimesh.mesh is ArrayMesh:
		var mm := (n as MultiMeshInstance3D).multimesh
		if mm.instance_count == 1:
			var res2 := _strip_mesh(mm.mesh as ArrayMesh, here * mm.get_instance_transform(0))
			mm.mesh = res2[0]
			cut += int(res2[1])
	for c in n.get_children():
		cut += _strip_stands(c, here)
	return cut


## the kit's chain-link surface: its material is named for it, or (a merged pack's material renamed) every triangle of
## it lies in the cage: on the wall's ring above the pit wall, or on the roof
static func _is_chain(m: Material, v: PackedVector3Array, idx: PackedInt32Array, xf: Transform3D) -> bool:
	if m != null and (chain_mats.has(m.get_instance_id()) or String(m.resource_name).to_lower().contains("chain")):
		return true
	if idx.size() < 3 * 50:
		return false
	for t in range(0, idx.size(), 3):
		var c := xf * ((v[idx[t]] + v[idx[t + 1]] + v[idx[t + 2]]) / 3.0)
		var r := Vector2(c.x, c.z).length()
		var on_wall := r > 10.6 and r < 12.0 and c.y > 3.1 and c.y < 9.4
		var on_roof := r < 12.0 and c.y > 8.5 and c.y < 11.5
		if not (on_wall or on_roof):
			return false
	return true


static var _chain_cache: ShaderMaterial = null


static func _chain_mat() -> ShaderMaterial:
	if _chain_cache == null:
		_chain_cache = ShaderMaterial.new()
		_chain_cache.shader = load("res://arena/chainlink.gdshader")
		_chain_cache.resource_name = "arena.chainlink"
	return _chain_cache


static var chains := 0
const WALL_SAND := 11.0                # the kit's pit discs cut out inside this radius (the pit wall's inner face is 11.2)
static var chain_mats := {}
static var surf_info: Array = []


static func _strip_mesh(src: ArrayMesh, xf: Transform3D) -> Array:
	var out := ArrayMesh.new()
	var cut := 0
	for si in range(src.get_surface_count()):
		var arr := src.surface_get_arrays(si)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx_v: Variant = arr[Mesh.ARRAY_INDEX]
		var idx := PackedInt32Array()
		if idx_v != null and (idx_v as PackedInt32Array).size() > 0:
			idx = idx_v
		else:
			idx.resize(v.size())
			for i in range(v.size()):
				idx[i] = i
		var keep := PackedInt32Array()
		for t in range(0, idx.size(), 3):
			var c := xf * ((v[idx[t]] + v[idx[t + 1]] + v[idx[t + 2]]) / 3.0)
			if _stand_tri(c):
				cut += 1
			else:
				keep.append(idx[t])
				keep.append(idx[t + 1])
				keep.append(idx[t + 2])
		if keep.is_empty():
			continue
		arr[Mesh.ARRAY_INDEX] = keep
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var smat := src.surface_get_material(si)
		var sinfo := "%s|%s|%d" % [String(smat.resource_name) if smat != null else "-", smat.get_class() if smat != null else "-", keep.size() / 3]
		if smat is BaseMaterial3D:
			sinfo += "|tr%d" % int((smat as BaseMaterial3D).transparency)
		elif smat is ShaderMaterial and (smat as ShaderMaterial).shader != null:
			sinfo += "|" + (smat as ShaderMaterial).shader.resource_path.get_file()
		surf_info.append(sinfo)
		if _is_chain(smat, v, keep, xf):
			smat = _chain_mat()
			chains += 1
		out.surface_set_material(out.get_surface_count() - 1, smat)
		out.surface_set_name(out.get_surface_count() - 1, src.surface_get_name(si))
	return [out, cut]


static func _count_tris(n: Node) -> int:
	var t := 0
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var m := (n as MeshInstance3D).mesh
		for s in range(m.get_surface_count()):
			var arr := m.surface_get_arrays(s)
			var idx: Variant = arr[Mesh.ARRAY_INDEX]
			t += (idx as PackedInt32Array).size() / 3 if idx != null else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null:
		var mm := (n as MultiMeshInstance3D).multimesh
		if mm.mesh != null:
			for s2 in range(mm.mesh.get_surface_count()):
				var arr2 := mm.mesh.surface_get_arrays(s2)
				var idx2: Variant = arr2[Mesh.ARRAY_INDEX]
				var per := (idx2 as PackedInt32Array).size() / 3 if idx2 != null else (arr2[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
				t += per * mm.instance_count
	for c in n.get_children():
		t += _count_tris(c)
	return t


## THE STANDS (the plan's re-raked rows, drawn in the kit's manner: plank treads, risers of painted corrugated sheet in
## the kit's five colours, plank benches, an iron frame of posts on every row's front line with a stringer under each
## tread). Row 0's riser is the podium's face, from the ground; a guard rail runs along its top (open at each aisle's
## landing). Each quadrant's ends are closed by stepped side sheets with a rail; the back row has a rail.
const RISER_COLOURS := ["8a3a2c", "3b7f6e", "7a7a72", "c99a2e", "2f5f8f"]


## a curved slab between radii r0 and r1, angles a0 and a1, heights y0 and y1, in `seg` pieces (each face wound outward)
static func _sector(m: KProcMesh, key: String, r0: float, r1: float, a0: float, a1: float, y0: float, y1: float, seg: int) -> void:
	for i in range(seg):
		var aa := lerpf(a0, a1, float(i) / float(seg))
		var ab := lerpf(a0, a1, float(i + 1) / float(seg))
		var ca := Vector3(cos(aa), 0, sin(aa))
		var cb := Vector3(cos(ab), 0, sin(ab))
		var up0 := Vector3(0, y0, 0)
		var up1 := Vector3(0, y1, 0)
		var i0a := ca * r0 + up0
		var i0b := cb * r0 + up0
		var i1a := ca * r0 + up1
		var i1b := cb * r0 + up1
		var o0a := ca * r1 + up0
		var o0b := cb * r1 + up0
		var o1a := ca * r1 + up1
		var o1b := cb * r1 + up1
		_quad(m, key, i1a, i1b, o1b, o1a, Vector3.UP)
		_quad(m, key, i0a, i0b, o0b, o0a, Vector3.DOWN)
		_quad(m, key, i0a, i0b, i1b, i1a, -(ca + cb).normalized())
		_quad(m, key, o0a, o0b, o1b, o1a, (ca + cb).normalized())
		if i == 0:
			var ta := Vector3(-sin(aa), 0, cos(aa))
			_quad(m, key, i0a, o0a, o1a, i1a, -ta)
		if i == seg - 1:
			var tb := Vector3(-sin(ab), 0, cos(ab))
			_quad(m, key, i0b, o0b, o1b, i1b, tb)


static func _quad(m: KProcMesh, key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	m.tri(key, a, b, c, n, n, n)
	m.tri(key, a, c, d, n, n, n)


## a beam (a square post or rail) from a to b, `t` thick
static func _beam(m: KProcMesh, key: String, a: Vector3, b: Vector3, t: float) -> void:
	var L := a.distance_to(b)
	if L < 0.01:
		return
	var d := (b - a) / L
	var up := Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT
	var x := up.cross(d).normalized()
	var y := d.cross(x).normalized()
	m.box(key, Vector3(t, t, L), Transform3D(Basis(x, y, d), (a + b) * 0.5))


func _build_stands() -> void:
	var m := KProcMesh.new()
	var rows: Array = plan.rows
	for qi in range(Plan.QUADS.size()):
		var a0: float = Plan.QUADS[qi][0]
		var a1: float = Plan.QUADS[qi][1]
		var am: float = plan.aisle_angle[qi]
		var below := 0.0
		for ri in range(rows.size()):
			var row: Array = rows[ri]
			var r0: float = row[2]
			var w: float = row[3]
			var top: float = row[4]
			var seg := maxi(4, int(ceil((a1 - a0) * (r0 + w) / 1.2)))
			# the tread, its riser (row 0's: the podium face from the ground) and the stringers and posts under it
			_sector(m, "tread", r0, r0 + w, a0, a1, top - 0.1, top, seg)
			_sector(m, "riser%d" % ((qi * 3 + ri) % RISER_COLOURS.size()), r0, r0 + 0.04, a0, a1, below, top - 0.1, seg)
			var np := maxi(2, int(round((a1 - a0) * r0 / 2.4)))
			for k in range(np + 1):
				var a := lerpf(a0, a1, float(k) / float(np))
				var c := Vector3(cos(a), 0, sin(a))
				_beam(m, "iron", c * (r0 + 0.08), c * (r0 + 0.08) + Vector3(0, top - 0.12, 0), 0.09)
				_beam(m, "iron", c * (r0 + 0.04) + Vector3(0, top - 0.17, 0), c * (r0 + w) + Vector3(0, top - 0.17, 0), 0.08)
			if String(row[5]) != "walk":
				# the bench, in lengths (the aisle's strip left open), its seat at BENCH_H
				var rb := r0 + Plan.SEAT_IN
				var gap := Plan.AISLE_HALF / rb
				for span: Array in [[a0, am - gap], [am + gap, a1]]:
					var s0: float = span[0]
					var s1: float = span[1]
					var nb := maxi(1, int(ceil((s1 - s0) * rb / 4.0)))
					for b in range(nb):
						var b0 := lerpf(s0, s1, float(b) / float(nb)) + 0.01
						var b1 := lerpf(s0, s1, float(b + 1) / float(nb)) - 0.01
						_sector(m, "bench%d" % ((qi + ri + b) % 3), rb - 0.17, rb + 0.17, b0, b1, top + Plan.BENCH_H - 0.05, top + Plan.BENCH_H, 3)
						for bb: float in [b0 + 0.02, b1 - 0.02]:
							var cb := Vector3(cos(bb), 0, sin(bb))
							m.box("iron", Vector3(0.05, Plan.BENCH_H - 0.05, 0.3), Transform3D(Basis(Vector3.UP, atan2(cb.x, cb.z)), cb * rb + Vector3(0, top + (Plan.BENCH_H - 0.05) * 0.5, 0)))
			# the quadrant's ends: a stepped side sheet from the ground to the tread, and a rail on it
			for ae: float in [a0, a1]:
				var ce := Vector3(cos(ae), 0, sin(ae))
				var te := Vector3(-sin(ae), 0, cos(ae))
				var mid := ce * (r0 + w * 0.5)
				m.box("side", Vector3(0.05, top, w), Transform3D(Basis(te, Vector3.UP, ce), mid + Vector3(0, top * 0.5, 0)))
				_beam(m, "rail", ce * r0 + Vector3(0, top + 1.0, 0), ce * (r0 + w) + Vector3(0, top + 1.0, 0), 0.05)
				_beam(m, "rail", ce * (r0 + w * 0.5) + Vector3(0, top, 0), ce * (r0 + w * 0.5) + Vector3(0, top + 1.0, 0), 0.05)
			below = top
		# the podium's guard rail (open at the aisle's landing) and the back row's rail
		var rg := Plan.PODIUM_R + 0.06
		var top0: float = rows[0][4]
		var gap0 := 0.55 / rg
		for span2: Array in [[a0, am - gap0], [am + gap0, a1]]:
			_rail_arc(m, rg, float(span2[0]), float(span2[1]), top0)
		var last: Array = rows[rows.size() - 1]
		_rail_arc(m, float(last[2]) + float(last[3]) - 0.06, a0, a1, float(last[4]))
	var mi := m.finish("Stands", Callable(self, "_stands_mat"))
	add_child(mi)


## a guard rail along an arc: posts every 1.6 m, a top rail at 1.0 m and a mid rail, each straight from post to post
func _rail_arc(m: KProcMesh, r: float, a0: float, a1: float, y: float) -> void:
	var n := maxi(1, int(ceil((a1 - a0) * r / 1.6)))
	var prev := Vector3.ZERO
	for k in range(n + 1):
		var a := lerpf(a0, a1, float(k) / float(n))
		var p := Vector3(cos(a) * r, y, sin(a) * r)
		_beam(m, "rail", p, p + Vector3(0, 1.0, 0), 0.05)
		if k > 0:
			_beam(m, "rail", prev + Vector3(0, 1.0, 0), p + Vector3(0, 1.0, 0), 0.05)
			_beam(m, "rail", prev + Vector3(0, 0.5, 0), p + Vector3(0, 0.5, 0), 0.035)
		prev = p


func _stands_mat(k: String) -> Material:
	if k == "tread":
		return KProcMesh.lib_mat("wood.reclaimed", 1.2, "8a7a5e", 0.0, 0.9)
	if k.begins_with("bench"):
		return KProcMesh.lib_mat("wood.reclaimed", 1.0, ["b89a6a", "a08a68", "c8a878"][int(k.trim_prefix("bench"))], 0.0, 0.85)
	if k.begins_with("riser"):
		return KProcMesh.lib_mat("metal.corrugated.rusty", 1.5, RISER_COLOURS[int(k.trim_prefix("riser"))], 0.3, 0.7)
	if k == "side":
		return KProcMesh.lib_mat("metal.corrugated.rusty", 1.5, "9a9a92", 0.3, 0.7)
	if k == "rail":
		return KProcMesh.lib_mat("metal.iron", 1.0, "5c4630", 0.3, 0.7)
	return KProcMesh.lib_mat("metal.iron", 1.5, "4a4038", 0.4, 0.65)


## the aisle and podium stairs: each step a steel block from the level below to its tread, a steel tread on it, and a
## handrail on posts along both sides, a straight length from each step to the next (the podium flights curve)
func _build_stairs() -> void:
	var m := KProcMesh.new()
	var by_flight := {}
	for s: Dictionary in plan.stair_list:
		var top: Vector3 = s["pos"]
		var base: float = s["base"]
		var size: Vector3 = s["size"]
		var b := Basis(Vector3.UP, float(s["yaw"]))
		var centre := Vector3(top.x, (top.y + base) * 0.5, top.z)
		m.box("steel", Vector3(size.x, size.y, size.z), Transform3D(b, centre))
		m.box("tread", Vector3(size.x + 0.04, 0.03, size.z + 0.02), Transform3D(b, Vector3(top.x, top.y + 0.015, top.z)))
		var key := "%d.%d" % [int(s["quad"]), int(s["row"])]
		if not by_flight.has(key):
			by_flight[key] = []
		(by_flight[key] as Array).append(s)
	for key: String in by_flight:
		var fl: Array = by_flight[key]
		var podium := key.ends_with(".-1")
		for sg: float in ([1.0] if podium else [-1.0, 1.0]):
			var prev := Vector3.ZERO
			for i in range(fl.size()):
				var s1: Dictionary = fl[i]
				var b2 := Basis(Vector3.UP, float(s1["yaw"]))
				# a podium flight's rail on its open side only (toward the pit; its other side is the podium face)
				var side := b2 * Vector3(-0.47 if podium else 0.55 * sg, 0, 0)
				var p: Vector3 = (s1["pos"] as Vector3) + side
				if i == 0 or i == fl.size() - 1 or (podium and i % 4 == 0):
					_beam(m, "rail", p, p + Vector3(0, 0.95, 0), 0.05)
				if i > 0:
					_beam(m, "rail", prev + Vector3(0, 0.92, 0), p + Vector3(0, 0.92, 0), 0.05)
				prev = p
	var mi := m.finish("AisleStairs", Callable(self, "_stair_mat"))
	add_child(mi)


func _stair_mat(k: String) -> Material:
	if k == "tread":
		return KProcMesh.lib_mat("metal.steel.brushed", 1.0, "8a8a86", 0.6, 0.55)
	if k == "rail":
		return KProcMesh.lib_mat("metal.iron", 1.0, "4a4038", 0.4, 0.6)
	return KProcMesh.lib_mat("metal.iron", 1.5, "5a5048", 0.3, 0.7)


## THE BOX (the plan's BOX_*): on the north axis between the gates, at the deck the plan reckons (box_deck), a steel deck on
## columns with a purple velvet drape over its front rail, a purple canopy on four posts, a purple back cloth, six
## upholstered chairs (the front four, two behind on a step), and its own stair down behind it to the outer lane. The
## only thing in the arena in BOX_COLOUR. Banners at even steps on the cage's ring (pit side), clear of the gates.
func _build_box_and_banners() -> void:
	var m := KProcMesh.new()
	var dy := Plan.box_deck()
	var zf := -Plan.BOX_R0
	var zb := -(Plan.BOX_R0 + Plan.BOX_D)
	var zc := (zf + zb) * 0.5
	var hw := Plan.BOX_W * 0.5
	m.box("steel", Vector3(Plan.BOX_W, 0.2, Plan.BOX_D), Transform3D(Basis.IDENTITY, Vector3(0, dy - 0.1, zc)))
	m.box("deck", Vector3(Plan.BOX_W - 0.1, 0.03, Plan.BOX_D - 0.1), Transform3D(Basis.IDENTITY, Vector3(0, dy + 0.015, zc)))
	for x: float in [-hw + 0.15, 0.0, hw - 0.15]:
		for z: float in [zf - 0.15, zb + 0.15]:
			_beam(m, "steel", Vector3(x, 0, z), Vector3(x, dy - 0.2, z), 0.2)
	for x2: float in [-hw + 0.15, hw - 0.15]:
		_beam(m, "iron", Vector3(x2, 0.2, zf - 0.15), Vector3(x2, dy - 0.3, zb + 0.15), 0.08)
	# front and side rails, the drape hung over the front one, the side cloths
	# a low parapet in front (BOX_RAIL: the guests' line to the floor's near edge clears it), padded, the drape over it
	var rh := Plan.BOX_RAIL
	_beam(m, "rail", Vector3(-hw, dy + rh, zf), Vector3(hw, dy + rh, zf), 0.07)
	for x3: float in [-hw, -hw / 2.0, 0.0, hw / 2.0, hw]:
		_beam(m, "rail", Vector3(x3, dy, zf), Vector3(x3, dy + rh, zf), 0.05)
	m.box("box", Vector3(Plan.BOX_W + 0.1, 0.12, 0.3), Transform3D(Basis.IDENTITY, Vector3(0, dy + rh + 0.06, zf - 0.05)))   # the padded top
	m.box("box", Vector3(Plan.BOX_W + 0.1, rh + 1.3, 0.03), Transform3D(Basis.IDENTITY, Vector3(0, dy + rh - (rh + 1.3) * 0.5 + 0.1, zf + 0.12)))
	for sx: float in [-1.0, 1.0]:
		_beam(m, "rail", Vector3(sx * hw, dy + 1.0, zf), Vector3(sx * hw, dy + 1.0, zb), 0.06)
		m.box("box", Vector3(0.03, 1.0, Plan.BOX_D), Transform3D(Basis.IDENTITY, Vector3(sx * (hw + 0.03), dy + 0.5, zc)))
	# the canopy on four posts, sloping down to the back; the back cloth under it
	var y_f := dy + 3.0
	var y_b := dy + 2.6
	for x4: float in [-hw + 0.1, hw - 0.1]:
		_beam(m, "rail", Vector3(x4, dy, zf - 0.1), Vector3(x4, y_f, zf - 0.1), 0.1)
		_beam(m, "rail", Vector3(x4, dy, zb + 0.1), Vector3(x4, y_b, zb + 0.1), 0.1)
	var canopy_n := Vector3(0, Plan.BOX_D, 0.4).normalized()
	var cp := [Vector3(-hw - 0.3, y_f + 0.05, zf + 0.4), Vector3(hw + 0.3, y_f + 0.05, zf + 0.4), Vector3(hw + 0.3, y_b, zb - 0.2), Vector3(-hw - 0.3, y_b, zb - 0.2)]
	_quad(m, "box", cp[0], cp[1], cp[2], cp[3], canopy_n)
	_quad(m, "box", cp[0] - Vector3(0, 0.04, 0), cp[1] - Vector3(0, 0.04, 0), cp[2] - Vector3(0, 0.04, 0), cp[3] - Vector3(0, 0.04, 0), -canopy_n)
	m.box("box", Vector3(Plan.BOX_W * 1.02 + 0.6, 0.35, 0.03), Transform3D(Basis.IDENTITY, Vector3(0, y_f - 0.15, zf + 0.42)))   # valance
	m.box("box", Vector3(Plan.BOX_W - 0.3, y_b - dy - 0.1, 0.03), Transform3D(Basis.IDENTITY, Vector3(0, dy + (y_b - dy) * 0.5, zb + 0.05)))
	# the chairs: an iron frame, a purple seat and back
	for bp: Dictionary in plan.box_places:
		var feet: Vector3 = bp["pos"]
		var deck: float = bp["deck"]
		var yaw: float = bp["yaw"]
		var bb := Basis(Vector3.UP, yaw)
		var seat := Vector3(feet.x, deck, feet.z)
		m.box("box", Vector3(0.56, 0.12, 0.5), Transform3D(bb, seat + Vector3(0, Plan.BENCH_H - 0.06, 0)))
		m.box("box", Vector3(0.56, 0.62, 0.1), Transform3D(bb, seat + bb * Vector3(0, 0, -0.24) + Vector3(0, Plan.BENCH_H + 0.31, 0)))
		for lx: float in [-0.24, 0.24]:
			for lz: float in [-0.2, 0.2]:
				m.box("iron", Vector3(0.04, Plan.BENCH_H - 0.12, 0.04), Transform3D(bb, seat + bb * Vector3(lx, 0, lz) + Vector3(0, (Plan.BENCH_H - 0.12) * 0.5, 0)))
	# its stair: straight down behind it to the outer lane (the plan's box_stair)
	var prev := {}
	for s: Dictionary in plan.box_stair:
		var top: Vector3 = s["pos"]
		var size: Vector3 = s["size"]
		m.box("steel", Vector3(size.x, top.y, size.z), Transform3D(Basis.IDENTITY, Vector3(top.x, top.y * 0.5, top.z)))
		m.box("deck", Vector3(size.x + 0.04, 0.03, size.z + 0.02), Transform3D(Basis.IDENTITY, Vector3(top.x, top.y + 0.015, top.z)))
		for sx2: float in [-1.0, 1.0]:
			var p := top + Vector3(sx2 * (size.x * 0.5 + 0.03), 0, 0)
			if prev.has(sx2):
				_beam(m, "rail", (prev[sx2] as Vector3) + Vector3(0, 0.92, 0), p + Vector3(0, 0.92, 0), 0.05)
			if int(s["i"]) % 6 == 0:
				_beam(m, "rail", p, p + Vector3(0, 0.95, 0), 0.05)
			prev[sx2] = p
	# banners on the cage's ring
	var n := 16
	var k := 0
	for i in range(n):
		var a := TAU * (float(i) + 0.5) / float(n)
		var near_gate := false
		for g: float in [0.0, PI / 2, PI, TAU]:
			if absf(a - g) < 0.3:
				near_gate = true
		if near_gate:
			continue
		var r := 10.81
		var pb := Vector3(cos(a) * r, 0, sin(a) * r)
		var yaw2 := atan2(-pb.x, -pb.z)
		var b := Basis(Vector3.UP, yaw2)
		var key := "ban%d" % (k % BANNER_COLOURS.size())
		# hung from the ring's lower edge (2.65 m to 3.15 m): a rod under the ring, the cloth 1.4 m down over the fence
		m.box("rod", Vector3(1.2, 0.05, 0.05), Transform3D(b, pb + Vector3(0, 3.05, 0)))
		m.box(key, Vector3(1.0, 1.4, 0.02), Transform3D(b, pb + b * Vector3(0, 0, 0.03) + Vector3(0, 3.05 - 0.72, 0)))
		k += 1
	var mi := m.finish("BoxAndBanners", Callable(self, "_box_mat"))
	add_child(mi)


func _box_mat(key2: String) -> Material:
	if key2 == "box":
		return KProcMesh.lib_mat("cloth.velvet", 0.6, BOX_COLOUR, 0.0, 0.85)
	if key2 == "rod" or key2 == "iron":
		return KProcMesh.lib_mat("metal.iron", 1.0, "3a3532", 0.4, 0.6)
	if key2 == "rail":
		return KProcMesh.lib_mat("metal.iron", 1.0, "4a4038", 0.4, 0.6)
	if key2 == "steel":
		return KProcMesh.lib_mat("metal.iron", 1.5, "5a5048", 0.3, 0.7)
	if key2 == "deck":
		return KProcMesh.lib_mat("metal.steel.brushed", 1.0, "8a8a86", 0.6, 0.55)
	return KProcMesh.lib_mat("cloth.canvas", 0.8, BANNER_COLOURS[int(key2.trim_prefix("ban"))], 0.0, 0.9)


## the portcullises in the E and W gate corridors, facing the pit; small beast cages by the E gate
func _build_gates() -> void:
	for g: String in ["E", "W"]:
		var sg := 1.0 if g == "E" else -1.0
		var gate := Gate.make(sg)
		gate.name = "Portcullis" + g
		gate.transform = Transform3D(Basis(Vector3.UP, -sg * PI / 2), Vector3(sg * 13.6, 0, 0))
		add_child(gate)
		portcullis[g] = gate
	var cage := _glb_node("res://data/props/trade/ironwood_arena_beast_cage.glb", "")
	if cage != null:
		for i in range(3):
			var c := cage.duplicate() as Node3D
			c.position = Vector3(15.6 + 0.7 * float(i), 0.0 if i < 2 else 0.46, 2.2 if i < 2 else 2.2)
			if i == 2:
				c.position = Vector3(15.95, 0.46, 2.2)
			c.rotation.y = -PI / 2
			add_child(c)


const MAN := Vector3(0.6, 2.0, 0.6)    # the room a man takes in a gateway, helmet and all

## how wide, high and long a fighter is
static func _size(node: Node3D) -> Vector3:
	return (node as KCombatCreature).drawn_box().size if node is KCombatCreature else MAN


## the gates' bars (KArenaPlan.step_bars draws them up and lets them down). The plan knows when the set and its hands pass, and the
## attendants with the fallen; it is told here of the others: a fighter or a beast by the path it has before it, and at a bout's end by the
## one it will take when it has saluted. Bars that are down stop a fighter (KArenaPlan.barred)
func _step_bars(step: float) -> void:
	var due := {"E": INF, "W": INF}
	var up_and_about: Array = []
	for f: Dictionary in fighters:
		var node: Node3D = f["node"] if is_instance_valid(f["node"]) else null
		if node == null:
			continue
		var g := String(f["home"])
		var beast := node as KCombatCreature
		var size := _size(node)
		if _is_down(node):
			# (one who falls in the gateway holds the bars up until it has been dragged clear)
			g = "E" if node.position.x > 0.0 else "W"
			due[g] = minf(due[g], Plan.gate_ahead(g, node.position, [], maxf(size.z, 1.8) * 0.5))
			continue
		up_and_about.append([node, size])
		var mps := (KCombatCreature.RUN if beast != null else KFightBody.RUN) * maxf(1.0, float(node.get("pace")))
		var way: Array = node.get("path")
		var wait := 0.0
		if plan.phase != "fight":
			mps /= plan.pace                      # (in and out they go at the show's own pace)
		if plan.phase == "after" and _waits(node):
			wait = maxf(0.0, SALUTE_S * plan.pace - plan.t)
			way = plan.way_out(g, node.position, size.z * 0.5)
		due[g] = minf(due[g], wait + Plan.gate_ahead(g, node.position, way, size.z * 0.5) / mps)
	plan.step_bars(step, due)
	for u: Array in up_and_about:
		(u[0] as Node3D).position = plan.barred((u[0] as Node3D).position, (u[1] as Vector3).z * 0.5, (u[1] as Vector3).y)
	for g2: String in portcullis:
		portcullis[g2].call("draw_bars", plan.bars_lift(g2))


# ---------------------------------------------------------------------------- props from the packs

## a glb's scene. The packs carry their props' colliders as meshes named *-convcolonly, which the editor's import turns into shapes; read
## at run time they are meshes like the rest and would be drawn as solid blocks. Nothing in the arena asks the physics about a prop (the
## pieces stand clear of the fighting circle, and everyone walks the plan's own ways), so here they are dropped, not made into bodies
## that would have to be moved with every haul
func _glb_scene(path: String) -> Node3D:
	if _glb_cache.has(path):
		return _glb_cache[path]
	var root: Node3D = null
	if FileAccess.file_exists(path):
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_file(path, st) == OK:
			root = doc.generate_scene(st) as Node3D
			for mi: Node in root.find_children("*colonly*", "MeshInstance3D", true, false):
				mi.free()
	_glb_cache[path] = root
	return root


## a copy of the node named `node_name` under a glb's scene (the whole scene when "")
func _glb_node(path: String, node_name: String) -> Node3D:
	var sc := _glb_scene(path)
	if sc == null:
		return null
	if node_name == "":
		return sc.duplicate() as Node3D
	var n := sc.find_child(node_name, true, false) as Node3D
	if n == null:
		return null
	var c := n.duplicate() as Node3D
	c.transform = Transform3D.IDENTITY
	return c


func _piece_node(s: Dictionary) -> Dictionary:
	var id := String(s["id"])
	if piece_nodes.has(id):
		return piece_nodes[id]
	var pc: Array = Plan.PIECES[s["kind"]]
	var holder := Node3D.new()
	holder.name = ("Piece_" + id).validate_node_name()
	var n := _glb_node("res://data/props/" + String(pc[0]), String(pc[1]))
	if n != null:
		holder.add_child(n)
		stats["pieces_drawn"] = int(stats["pieces_drawn"]) + 1
	# the sledge it is hauled on: planks on two runners, the piece's footprint
	var m := KProcMesh.new()
	var w := float(pc[2]) * 2.0 + 0.2
	var d := float(pc[3]) * 2.0 + 0.2
	# the runners along its long side, the way it is hauled
	for sz: float in [-1.0, 1.0]:
		m.box("runner", Vector3(w + 0.3, 0.1, 0.12), Transform3D(Basis.IDENTITY, Vector3(0, 0.05, sz * (d * 0.5 - 0.15))))
	m.box("deck", Vector3(w, 0.05, d), Transform3D(Basis.IDENTITY, Vector3(0, 0.125, 0)))
	var sledge := m.finish("Sledge", Callable(self, "_sledge_mat"))
	holder.add_child(sledge)
	add_child(holder)
	var rec := {"node": holder, "prop": n, "sledge": sledge}
	piece_nodes[id] = rec
	return rec


func _sledge_mat(k: String) -> Material:
	return KProcMesh.lib_mat("wood.reclaimed", 1.2, "8a7050" if k == "deck" else "5c4630")


## the set's pieces where the plan says, and their hands: {crew slot: actor}. A piece's two hands are crew 2i and 2i+1
## (its place in its set), the same two people hauling it in and out again
func _step_stage() -> Dictionary:
	var haul := {}
	var live := {}
	for s: Dictionary in plan.stage_now:
		var id := String(s["id"])
		live[id] = true
		var at: Dictionary = plan.piece_at(s)
		var rec := _piece_node(s)
		var holder := rec["node"] as Node3D
		holder.visible = bool(at["shown"])
		var moving := bool(at["moving"])
		(rec["sledge"] as Node3D).visible = moving
		if rec["prop"] != null:
			(rec["prop"] as Node3D).position.y = 0.15 if moving else 0.0
		holder.position = at["pos"]
		holder.rotation.y = float(at["yaw"])
		var hands: Array = at["hands"]
		for k in range(hands.size()):
			var slot := int(s.get("hand", 0)) * 2 + k
			if slot < HAULERS:
				var hd: Dictionary = hands[k]
				haul[slot] = {"id": "haul.%d" % slot, "pos": hd["pos"], "yaw": hd["yaw"], "moving": hd["moving"], "clip": hd["clip"]}
	for id2: String in piece_nodes.keys():
		if not live.has(id2):
			(piece_nodes[id2]["node"] as Node3D).queue_free()
			piece_nodes.erase(id2)
	return haul


# ---------------------------------------------------------------------------- the crowd

func _build_crowd() -> void:
	if not KratorSimCrowd.has_character_pieces():
		push_warning("thunderdome: no character pieces; the stands stay empty")
		return
	crowd = KratorSimCrowd.new()
	crowd.name = "ArenaCrowd"
	crowd.ground_fn = Callable(self, "_ground")
	crowd.set("cloth_hero_dist", 0.0)
	# (the stands are 14-22 m from the middle: past 12 m a spectator is its far mesh, past 16 m on a pose shared by every
	# far figure playing its clip; nearer, its middle meshes past 7 m. Sharing from 10.5 m measured slower, 70 ms against
	# 50 ms a frame in the pool's step, with the house on its feet)
	crowd.set("mid_mesh_dist", 7.0)
	crowd.set("far_mesh_dist", 12.0)
	crowd.set("far_share_dist", 16.0)
	crowd.set("cull_dist", 120.0)
	crowd.set("near_ik_max", 6)
	var specs: Array[Dictionary] = []
	var n := plan.seated.size() + plan.box_places.size() + HAULERS + DRAGGERS
	for i in range(n):
		var people := "voth_arcologies" if i >= plan.seated.size() and i < plan.seated.size() + plan.box_places.size() else _people_for(i)
		if i >= plan.seated.size() + plan.box_places.size():
			people = "hazmat_and_trades"
		specs.append({"id": "Arena_%03d" % i, "people": people, "body": "mpfb_female" if KArenaPlan.h01(77, i) < 0.42 else "mpfb_male",
			"seed": 5610 + 37 * i, "group": "arena", "schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}})
	crowd.set("spawn_specs", specs)
	crowd.set("external_sim_driven", true)
	crowd.set("spawn_batch_per_frame", 6)
	add_child(crowd)


func _people_for(i: int) -> String:
	var u := KArenaPlan.h01(5610, i, 909)
	var acc := 0.0
	for p: Array in SPECTATOR_PEOPLES:
		acc += float(p[1])
		if u < acc:
			return String(p[0])
	return String(SPECTATOR_PEOPLES[0][0])


func _step_crowd(dt: float, haul: Dictionary) -> void:
	if crowd == null:
		return
	var npcs: Array = crowd.get("npcs")
	_slots = {}
	var acts: Array = plan.crowd_actors()
	stats["crowd_max"] = maxi(int(stats["crowd_max"]), acts.size())
	for a: Dictionary in acts:
		var si: int = a["si"]
		if si < npcs.size():
			_bind(npcs[si], a, si)
	for h: int in haul:
		var slot2 := plan.seated.size() + plan.box_places.size() + h
		if slot2 < npcs.size():
			_bind(npcs[slot2], haul[h], slot2)
	for d: int in drag_hands:
		var slot3 := plan.seated.size() + plan.box_places.size() + HAULERS + d
		if slot3 < npcs.size():
			_bind(npcs[slot3], drag_hands[d], slot3)
	var t_p := Time.get_ticks_usec()
	crowd.call("step_external_pool", dt, cam.global_position, _slots)
	_pool_ms = float(Time.get_ticks_usec() - t_p) / 1000.0


func _bind(e: Dictionary, a: Dictionary, slot: int) -> void:
	_slots[slot] = true
	e["exact_y"] = true
	e["world_pos"] = a["pos"]
	e["yaw"] = float(a["yaw"])
	var moving := bool(a["moving"])
	e["moving"] = moving
	if moving:
		e["move_clip"] = String(a.get("clip", "walk"))
	else:
		e["idle_clip"] = String(a.get("clip", "idle"))


# ---------------------------------------------------------------------------- the bouts

func _spawn_fighters(c: Dictionary) -> void:
	_clear_fighters()
	_after_walk = false
	var n_in := 0
	for side_key: String in ["a", "b"]:
		var gate := "W" if side_key == "a" else "E"
		var list: Array = c[side_key]
		# (they come in file, each as far behind the one before as the two of them are long: a beetle takes 3.7 m of the road)
		var behind := -0.5 * float(list.size() - 1) * (MAN.z + Plan.FILE_M)
		var before := 0.0
		for i in range(list.size()):
			var kind := String(list[i])
			var spec: Dictionary = Plan.KINDS.get(kind, {})
			var sgn := -1.0 if gate == "W" else 1.0
			var spot := Vector3(sgn * (3.2 + 0.4 * float(i % 2)), 0, (float(i) - float(list.size() - 1) * 0.5) * 2.2)
			var node: Node3D = null
			if spec.has("fauna"):
				var cr := KCombatCreature.fauna(spawner, String(spec["fauna"]), Callable(self, "_ground"))
				if cr != null:
					cr.who = "%s %d" % [kind, i + 1]
					add_child(cr)
					node = cr
			else:
				node = _gladiator(kind, String(spec.get("tier", "")), Plan.offstage(gate), 7000 + plan.n_bouts * 13 + i * 3 + (0 if side_key == "a" else 50))
			if node == null:
				stats["fighters_missing"] = int(stats["fighters_missing"]) + 1
				continue
			var half := _size(node).z * 0.5
			if before > 0.0:
				behind += before + Plan.FILE_M + half
			before = half
			node.position = Plan.offstage(gate) + Vector3(0, 0, -sgn * behind)
			# the walk graph's road from off stage to the gate's mouth, then out onto the sand to the mark
			node.call("go_to", plan.gate_road(gate).slice(1) + [spot])
			fighters.append({"node": node, "side": "party" if side_key == "a" else "foe", "kind": kind, "home": gate, "creature": spec.has("fauna"),
				"skill": float((c.get("skill", {}) as Dictionary).get(side_key, 1.0))})
			n_in += 1
	for gate2: Node3D in portcullis.values():
		(gate2.get("rig") as Node).call("trigger_interaction")


func _gladiator(kind: String, tier: String, at: Vector3, seed_v: int) -> Node3D:
	if not KratorSimCrowd.has_character_pieces():
		return null
	var fig := KratorSimCrowd.create_cached_figure("mpfb_male" if seed_v % 5 != 0 else "mpfb_female")
	var rec := KratorSimCrowd.build_cultural_record(seed_v, fig.kit, Plan.FIGHTER_PEOPLE, tier)
	if not rec.is_empty():
		fig.apply(rec)
		if rec.get("hold") is Dictionary and fig.has_method("hold"):
			var want := {}
			for sd: String in ["R", "L"]:
				var pid: Variant = (rec["hold"] as Dictionary).get(sd)
				if pid != null and FileAccess.file_exists("res://data/characters/pieces/props/%s.glb" % String(pid)):
					want[sd] = pid
			if not want.is_empty():
				fig.call("hold", want)
	var holder := Node3D.new()
	holder.name = ("Gladiator_%s_%d" % [kind, seed_v]).validate_node_name()
	add_child(holder)
	holder.position = at
	holder.add_child(fig)
	var b := KFightBody.new().take(holder, fig, "%s %d" % [kind, seed_v], Callable(self, "_ground"))
	add_child(b)
	return b


func _start_fight() -> void:
	if fighters.is_empty():
		plan.external_fights = false
		return
	combat = PartyCombat.new()
	combat.name = "Bout%d" % plan.n_bouts
	add_child(combat)
	combat.call("setup", null, false)
	combat.set("routs", false)                    # (nobody leaves the pit: a side that breaks fights on, as each of them does)
	combat.set("solid", true)                     # (and nobody stands in anybody: krator/combat/kbody_room.gd)
	var sides := {"party": 0, "foe": 0}
	for f: Dictionary in fighters:
		var node: Node3D = f["node"] if is_instance_valid(f["node"]) else null
		var rec: Dictionary
		if bool(f["creature"]):
			rec = combat.call("add_creature", node, f["side"], f["skill"])
		else:
			rec = combat.call("add_body", node, f["side"], f["skill"], _skills(String(f["kind"])))
		if not rec.is_empty():
			(rec["stats"] as KCombatStats).cornered = true
			(rec["ai"] as KCombatAI).bounds = Plan.in_circle.bind(_size(node).z * 0.5)
		sides[f["side"]] = int(sides[f["side"]]) + 1
	if int(sides["party"]) == 0 or int(sides["foe"]) == 0:
		plan.external_fights = false
		return
	plan.external_fights = true
	combat.connect("fight_over", Callable(self, "_on_fight_over"))
	combat.connect("fighter_down", Callable(self, "_on_fighter_down"))
	stats["bouts_engine"] = int(stats["bouts_engine"]) + 1


## a step of the bout. The pit's wall holds everyone in it, whatever carried them there, until the survivors walk out
func _step_fight(step: float) -> void:
	combat.call("step", step)
	if _after_walk:
		return
	var thrown: Dictionary = combat.get("ragdolls")
	for f: Dictionary in fighters:
		var node: Node3D = f["node"] if is_instance_valid(f["node"]) else null
		if node == null:
			continue
		if thrown.has(node):
			(thrown[node] as KRagdoll).bounds = Plan.held.bind(0.0, Vector2(0.1, 0.1))     # (each part of a tumbling body)
			continue
		var size := _size(node)
		var at := Plan.held(node.position, node.rotation.y, Vector2(size.x, size.z) * 0.5)
		if at != node.position:
			node.position = at
			if node is KFightBody:
				(node as KFightBody).sync_holder()


## once the bout is over the fight's step goes at the show's own pace, as they came in: no longer at a time than a frame of it
func _step_after(step: float) -> void:
	var n := ceili(1.0 / plan.pace)
	for i in range(n if combat != null else 0):
		_step_fight(step / plan.pace / n)


func _on_fight_over(w: String) -> void:
	plan.bout_over("a" if w == "party" else "b")


func _on_fighter_down(m: Node3D, _by: Node3D, _z: String) -> void:
	plan.fighter_down()
	for f: Dictionary in fighters:
		if f["node"] == m:
			f["fell"] = plan.clock


static func _skills(kind: String) -> Dictionary:
	match kind:
		"champion":
			return {"melee_atk": 72.0, "melee_def": 66.0, "dodge": 55.0, "toughness": 70.0, "strength": 70.0}
		"unarmed":
			return {"melee_atk": 28.0, "melee_def": 22.0, "dodge": 35.0, "toughness": 35.0, "strength": 45.0}
		"netter":
			return {"melee_atk": 58.0, "melee_def": 52.0, "dodge": 60.0, "toughness": 50.0, "strength": 55.0}
	return {"melee_atk": 56.0, "melee_def": 54.0, "dodge": 45.0, "toughness": 58.0, "strength": 60.0}


func _clear_fighters() -> void:
	if combat != null:
		combat.queue_free()
		combat = null
	for f: Dictionary in fighters:
		var node: Node3D = f["node"] if is_instance_valid(f["node"]) else null
		if is_instance_valid(node):
			var hold: Variant = node.get("holder")
			if hold is Node3D and is_instance_valid(hold):
				(hold as Node3D).queue_free()
			node.queue_free()
	fighters.clear()


## (the fight engine's word for the fallen, whole: one who stands may be "unhurt, worn out")
func _is_down(node: Node3D) -> bool:
	return combat != null and is_instance_valid(node) and String(combat.call("condition", node)) == "down"


## has one who fell come to lie still? (A fall is played in under a second; whoever was thrown loose tumbles until he is at rest)
func _lies(f: Dictionary) -> bool:
	var loose: KRagdoll = (combat.get("ragdolls") as Dictionary).get(f["node"])
	return plan.clock - float(f.get("fell", -INF)) > FALL_S * plan.pace and (loose == null or loose.settled)


## a fallen fighter as the attendants find it: `at` its middle on the ground, `room` what it takes up as it lies, `hold` how far before its
## middle, on the way out, they take hold of it, `reach` how far it trails behind that when they draw it, `half` half as wide, and `off` from
## its node to its middle, in the node's own space. (A man they take by the shoulders, and `head` is where he has his: that way round, against
## his node. A beast, on its side, they take by its near end)
func _laid(f: Dictionary) -> Dictionary:
	var node: Node3D = f["node"]
	var out := {"who": f}
	if node is KCombatCreature:
		out["room"] = Room.of(node)
	else:
		# (by his bones, for each fall leaves him another way about his node: from the crown of his head to his feet)
		(node as KFightBody).sync_holder()
		var sk := (node as KFightBody).fig.skeleton
		var spot := func(id: String) -> Vector3: return (sk.global_transform * sk.get_bone_global_pose(sk.find_bone(id)).origin) * Vector3(1, 0, 1)
		var hips: Vector3 = spot.call("Hips")
		var head: Vector3 = spot.call("Head")
		var on := hips.direction_to(head) if hips.distance_to(head) > 0.2 else node.global_basis * Vector3.FORWARD
		var feet := maxf(on.dot(hips - (spot.call("LeftFoot") as Vector3)), on.dot(hips - (spot.call("RightFoot") as Vector3)))
		out["room"] = Room.between(head - on * 0.1, hips - on * maxf(0.0, feet - 0.15), 0.3)
		out["head"] = atan2(on.x, on.z) - node.global_rotation.y
	var room: Dictionary = out["room"]
	var half := (room["a"] as Vector2).distance_to(room["b"]) * 0.5 + float(room["r"])
	var mid := Vector3(Room.middle(room).x, 0.0, Room.middle(room).y)
	out.merge({"at": mid, "hold": half + 0.4, "reach": half, "half": float(room["r"]), "off": ((mid - node.position) * Vector3(1, 0, 1)).rotated(Vector3.UP, -node.rotation.y)})
	return out


## the fallen: a pair of attendants is called for each when the bout is over (or he falls, walking out), by the gate he lies nearer to; they are
## sent in to him when he lies still and nobody who walks out is in their way; and he is drawn off behind them as the plan has them go
## (KArenaPlan, "the fallen go first")
func _step_fallen() -> void:
	drag_hands = {}
	if combat == null or not plan.phase in ["after", "change", "empty"]:
		return
	var lying := {"E": [], "W": []}                # those whose pairs have not been sent in to them yet
	for f: Dictionary in fighters:
		if not is_instance_valid(f["node"]) or f.has("sent") or not _is_down(f["node"]):
			continue
		var at := (f["node"] as Node3D).position
		if not bool(f.get("down", false)):
			f["down"] = true
			f["by"] = "E" if at.x > 0.0 else "W"
			(combat.call("fighter", f["node"]) as Dictionary)["ko"] = ""     # (out cold, he is not to come to in their hands)
			if at.length() < Plan.OFFSTAGE_R:                               # (nobody comes for one who is off stage already)
				plan.call_pair(f["by"], at)
				stats["dragged"] = int(stats.get("dragged", 0)) + 1
			else:
				f["sent"] = true
		if not f.has("sent"):
			(lying[f["by"]] as Array).append(f)
	for g: String in lying:
		if (lying[g] as Array).is_empty() or not (lying[g] as Array).all(_lies):
			continue
		var bodies: Array = (lying[g] as Array).map(_laid)
		if _way_is_clear(g, bodies):
			plan.send_in(g, bodies, (lying["W" if g == "E" else "E"] as Array).filter(func(f: Dictionary) -> bool: return not f.has("sent")).map(func(f: Dictionary) -> Dictionary: return _laid(f)["room"]))
			for f2: Dictionary in lying[g]:
				f2["sent"] = true
	for p: Dictionary in plan.pairs.duplicate():
		var now := plan.pair_at(p)
		for k in range(2):
			if bool(now["hands"][k]["here"]):
				drag_hands[int(p["n"]) * 2 + k] = now["hands"][k]
		if now.has("at") and is_instance_valid(p["who"]["node"]):
			_draw_off(p, now)


## one of the fallen, where his pair have him now
func _draw_off(p: Dictionary, now: Dictionary) -> void:
	var node: Node3D = p["who"]["node"]
	if bool(now["gone"]) and plan.phase != "after":
		# off stage, behind the screen: gone from the show
		var hold: Variant = node.get("holder")
		if hold is Node3D and is_instance_valid(hold):
			(hold as Node3D).queue_free()
		node.queue_free()
		plan.pairs.erase(p)
		return
	var dy := float(now["yaw"])
	if not p.has("lay"):
		p["lay"] = node.rotation.y
		p["round"] = -float(p["head"]) if p.has("head") else (0.0 if absf(angle_difference(node.rotation.y, dy)) < PI / 2 else PI)
		(combat.get("ragdolls") as Dictionary).erase(node)             # (thrown loose, he was held where he came to rest)
	# (they go by the road, and it comes after them: brought round to the way it is drawn as they set off)
	var yaw := lerp_angle(float(p["lay"]), dy + float(p["round"]), smoothstep(0.0, ROUND_S, plan.clock / plan.pace - float(p["from"])))
	node.set("yaw", yaw)
	node.rotation = Vector3(0.0, yaw, 0.0)
	node.position = (now["at"] as Vector3) - (p["off"] as Vector3).rotated(Vector3.UP, yaw)


## may those who wait by a gate go in to these: whoever walks out by it has come past them all, and whoever goes out by the other is on its side
func _way_is_clear(g: String, bodies: Array) -> bool:
	var sg := signf(Plan.gate_pos(g).x)
	var past := Plan.WAIT_X
	for b: Dictionary in bodies:
		past = maxf(past, (b["at"] as Vector3).x * sg + float(b["hold"]) + 0.5)
	for f: Dictionary in fighters:
		var node: Node3D = f["node"] if is_instance_valid(f["node"]) else null
		if node == null or _is_down(node):
			continue
		var u := node.position.x * sg
		var reach := _size(node).z * 0.5
		if f["home"] != g:
			if u + reach > 0.0:
				return false
		elif u - reach < past and not (node.position.length() > Plan.OFFSTAGE_R and (node.get("path") as Array).is_empty()):
			return false
	return true


## after the bout: the ones still standing turn to the box and salute, then walk back out through their own gate, each as soon as the
## last of their own blow is over (sent off in the middle of it, one is stopped again by the fight's step, and stays) and the road is theirs
func _walk_out() -> void:
	for f: Dictionary in fighters:
		var node: Node3D = f["node"] if is_instance_valid(f["node"]) else null
		if node != null and not _is_down(node) and _waits(node) and _is_done(node) and _may_go(f):
			node.call("go_to", _way_out(f, node.position, float(Room.of(node)["r"])))


## a survivor who has not set out yet
static func _waits(node: Node3D) -> bool:
	return (node.get("path") as Array).is_empty() and Vector2(node.position.x, node.position.z).length() < Plan.PIT_R


## the last of their own blow is over
func _is_done(node: Node3D) -> bool:
	var rec: Dictionary = combat.call("fighter", node) if combat != null and plan.phase == "after" else {}
	return rec.is_empty() or (rec["brain"] as KCombatBrain).state == KCombatBrain.State.IDLE


## the way out from where one stands or lies, `half` as wide to either side, round the other beasts that lie in it
func _way_out(f: Dictionary, from: Vector3, half: float) -> Array:
	var lying: Array = []
	for o: Dictionary in fighters:
		if o != f and is_instance_valid(o["node"]) and o["node"] is KCombatCreature and _is_down(o["node"]):
			lying.append(Room.of(o["node"]))
	return Room.way_round(from, plan.way_out(String(f["home"]), from, _size(f["node"]).z * 0.5, half), half, lying, Plan.clear_of_set.bind(half))


## those who leave by one gate go in file: the one who will be off soonest goes first, and the next when there is room behind that one all
## the way. (Hurt, one walks slower: who only let a comrade get ahead would run up on them in the gate)
func _may_go(f: Dictionary) -> bool:
	var node: Node3D = f["node"]
	var mps := _run_mps(node)
	var left := _left(f)
	for o: Dictionary in fighters:
		var on: Node3D = o["node"] if is_instance_valid(o["node"]) else null
		if on == null or on == node or o["home"] != f["home"] or _is_down(on):
			continue
		var o_left := _left(o)
		var o_mps := _run_mps(on)
		if _waits(on):
			# (of two who are ready, one goes: at a tie, the one who came in first)
			if _is_done(on) and (o_left / o_mps < left / mps or (is_equal_approx(o_left / o_mps, left / mps) and fighters.find(o) < fighters.find(f))):
				return false
		elif minf(left - o_left, left - o_left / o_mps * mps) < (_size(node).z + _size(on).z) * 0.5 + Plan.FILE_M:
			return false
	return true


## how far one still has to go to be off stage
func _left(f: Dictionary) -> float:
	var node: Node3D = f["node"]
	return Plan.path_len([node.position] + (plan.way_out(String(f["home"]), node.position, _size(node).z * 0.5) if _waits(node) else node.get("path") as Array))


static func _run_mps(node: Node3D) -> float:
	return (KCombatCreature.RUN if node is KCombatCreature else KFightBody.RUN) * maxf(0.1, float(node.get("pace")))


# ---------------------------------------------------------------------------- the clock

func _process(dt: float) -> void:
	if paused:
		return
	var step := 1.0 / 30.0 if shot_prefix != "" or headless_test else minf(dt, 0.05)
	var t_a := Time.get_ticks_usec()
	plan.step(step)
	for ev: Dictionary in plan.take_events():
		match String(ev["kind"]):
			"enter":
				_spawn_fighters(plan.card)
				stats["bouts"].append(plan.card["key"])
			"gong":
				_start_fight()
			"bout_over":
				if String(ev["winner"]) == "draw" and combat != null:
					combat.call("call_off")               # (its time is up: whoever still stands stops, and walks out as a winner does)
	if plan.phase == "enter":
		# (at the show's own pace, as the set and its hands: they are through the gates, and the bars down, before the gong)
		for f: Dictionary in fighters:
			if is_instance_valid(f["node"]):
				(f["node"] as Node3D).call("step", step / plan.pace)
	elif combat != null and plan.phase == "fight":
		_step_fight(step)
	elif plan.phase == "after":
		_after_walk = plan.t > SALUTE_S * plan.pace
		if _after_walk:
			if combat != null:
				combat.set("solid", false)                # (they go by ways that lead round the fallen: nothing holds up one with no way round)
			_walk_out()
		_step_after(step)
	elif plan.phase in ["change", "empty"]:
		# the bout's survivors keep walking off. (And whoever fell in the last second of it falls all the way: the fight's step plays that)
		_walk_out()
		if fighters.any(func(f: Dictionary) -> bool: return is_instance_valid(f["node"]) and _is_down(f["node"]) and not _lies(f)):
			_step_after(step)
		else:
			for f: Dictionary in fighters:
				if is_instance_valid(f["node"]) and not _is_down(f["node"]):
					(f["node"] as Node3D).call("step", step / plan.pace)
	var t_b := Time.get_ticks_usec()
	_step_fallen()
	for gate: Node3D in portcullis.values():
		(gate.get("rig") as Node).call("step_station", step)
	_step_bars(step)
	var haul := _step_stage()
	var t_c := Time.get_ticks_usec()
	_step_crowd(step, haul)
	var t_d := Time.get_ticks_usec()
	_sect = [float(t_b - t_a) / 1000.0, float(t_c - t_b) / 1000.0, float(t_d - t_c) / 1000.0]
	_perf(dt)
	if shot_prefix != "" and not shots.is_empty() and plan.clock >= float(shots[0]):
		var at := float(shots.pop_front())
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var p := "%s_%s_%05.1f.png" % [shot_prefix, cam_mode, at]
		img.save_png(p)
		print("WROTE_SHOT ", p, " phase=", plan.phase, " card=", plan.card.get("key", ""), " crowd=", _slots.size(), " arousal=%.2f" % plan.arousal)
		if shots.is_empty() and perf_s <= 0.0:
			get_tree().quit()


func _perf(dt: float) -> void:
	if perf_s <= 0.0 or perf_at < 0.0:
		return
	if plan.clock < perf_at:
		return
	if _perf_ms.is_empty() and crowd != null:
		_perf_far = crowd.build_far_meshes()
	if plan.clock < perf_at + perf_s:
		_perf_ms.append(dt * 1000.0)
		_perf_proc.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
		for k5 in range(3):
			_perf_sect[k5] += float(_sect[k5])
		_perf_pool += _pool_ms
		_perf_draws.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		_perf_prims.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		return
	var ms := _perf_ms.duplicate()
	ms.sort()
	var n := ms.size()
	if n == 0:
		return
	var d := _perf_draws.duplicate()
	d.sort()
	var pr := _perf_prims.duplicate()
	pr.sort()
	var pc := _perf_proc.duplicate()
	pc.sort()
	var n_far := 0
	var n_none := 0
	if crowd != null:
		for e7: Dictionary in crowd.get("npcs"):
			if e7.get("far_mesh") != null:
				n_far += 1
			if bool(e7.get("far_none", false)):
				n_none += 1
	print("PERF_SECTIONS ms_per_frame plan+fight=%.2f stage+drags=%.2f crowd_bind+pool=%.2f of_which_pool=%.2f far_meshes=%d far_none=%d" % [_perf_sect[0] / n,
		_perf_sect[1] / n, _perf_sect[2] / n, _perf_pool / n, n_far, n_none])
	print("PERF phase=%s crowd=%d frames=%d p50=%.2fms p95=%.2fms process_p50=%.2fms draws_p50=%d prims_p50=%d far_built=%d cam=%s" % [plan.phase,
		_slots.size(), n, float(ms[n / 2]), float(ms[int(n * 0.95)]), float(pc[n / 2]), int(d[n / 2]), int(pr[n / 2]), _perf_far, cam_mode])
	perf_s = 0.0
	if shots.is_empty():
		get_tree().quit()


# ---------------------------------------------------------------------------- the camera

func _place_camera() -> void:
	match cam_mode:
		"seat":
			# a seated spectator's eye, the fourth row, the south-east quadrant, looking at the floor
			# (a place nobody of the pool takes, so the eye is not inside a spectator)
			var pl: Dictionary = {}
			var taken := {}
			for i5: int in plan.seated:
				taken[i5] = true
			for i6 in range(plan.places.size()):
				var p: Dictionary = plan.places[i6]
				if not taken.has(i6) and int(p["quad"]) == 0 and int(p["row"]) == 3 and float(p["aisle_d"]) > 2.0:
					pl = p
					break
			var e: Vector3 = (pl.get("pos", Vector3(14, 5, 12)) as Vector3) + Vector3(0, Plan.EYE_SEATED, 0)
			cam.position = e
			cam.look_at(Vector3(-2, 0.8, -3), Vector3.UP)
		"floor":
			cam.position = Vector3(-7.5, 1.65, 4.0)
			cam.look_at(Vector3(4, 2.4, -6), Vector3.UP)
		"box":
			# a box guest's eye, front chairs, between the middle two
			cam.position = Vector3(0.0, Plan.box_deck() + Plan.BENCH_H - Plan.SEAT_UP + Plan.EYE_SEATED + 0.1, -(Plan.BOX_R0 + Plan.BOX_SEAT_IN + 0.35))
			cam.look_at(Vector3(0, 0.8, 1.0), Vector3.UP)
		"gate":
			cam.position = Vector3(-9.0, 1.7, -0.8)
			cam.look_at(Vector3(12, 1.5, 0), Vector3.UP)
		_:
			cam.position = Vector3(0, 26, 38)
			cam.look_at(Vector3(0, 1, -2), Vector3.UP)


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and (ev as InputEventKey).pressed:
		var k := (ev as InputEventKey).keycode
		if k == KEY_SPACE:
			paused = not paused
		elif k >= KEY_1 and k <= KEY_5:
			cam_mode = ["high", "seat", "floor", "box", "gate"][k - KEY_1]
			_place_camera()

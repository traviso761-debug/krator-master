extends SceneTree
## The third-party intake's proof shots (godot/assets/third-party/INTAKE.md). Windowed, on a GPU lane:
##   godot --path godot --resolution 1600x900 -s res://tests/third_party/third_party_shots.gd -- --out=<dir> [--before=<dir>]
## --before: the packs' pieces as extracted with their own trim-sheet maps (tools/extract_gltf.py), for the "before"
## half; without it the before half is the committed map-less pieces. Shots: <set>-before / -after (a row of pieces),
## vermin (the row with its first clip playing), xanadu-wall-before / -after (a Xanadu house from the kit pack, the city
## decals cast onto its drawn wall and the ground before it: each wall decal seated by a ray against the house's own
## triangles, so it lands on the wall as drawn).

const KTP := preload("res://krator/kthirdparty.gd")

var out_dir := ""
var before_dir := ""
var cam: Camera3D
var stage: Node3D
var _steps: Array[Callable] = []
var _wait := 0
var _busy := false


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
		elif a.begins_with("--before="):
			before_dir = a.trim_prefix("--before=")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var root3 := Node3D.new()
	root.add_child(root3)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	sky.sky_material = psm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	we.environment = env
	root3.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.light_energy = 1.4
	sun.rotation_degrees = Vector3(-38, -35, 0)
	root3.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(200, 200)
	ground.mesh = pm
	ground.material_override = KTP.lib_material({"lib": "stone.flag.basalt", "tile": 2.4})
	root3.add_child(ground)
	stage = Node3D.new()
	root3.add_child(stage)
	cam = Camera3D.new()
	cam.fov = 40.0
	root3.add_child(cam)
	cam.current = true
	for set_id in ["medieval", "scifi"]:
		_steps.append(_row.bind(set_id, false))
		_steps.append(_shot.bind(set_id + "-before"))
		_steps.append(_row.bind(set_id, true))
		_steps.append(_shot.bind(set_id + "-after"))
	for rs in ["godot-rock-pack-1", "psx", "dark-isles"]:
		_steps.append(_rocks.bind(rs, false))
		_steps.append(_shot.bind("rocks-" + rs + "-before"))
		_steps.append(_rocks.bind(rs, true))
		_steps.append(_shot.bind("rocks-" + rs + "-after"))
	_steps.append(_rocks_close.bind(false))
	_steps.append(_shot.bind("rocks-psx-close-before"))
	_steps.append(_rocks_close.bind(true))
	_steps.append(_shot.bind("rocks-psx-close-after"))
	for v in ["silver", "grey"]:
		_steps.append(_row_variant.bind("scifi", v))
		_steps.append(_shot.bind("scifi-" + v))
	_steps.append(_row_list.bind("egypt-harbour", HARBOUR_A))
	_steps.append(_shot.bind("egypt-harbour-a"))
	_steps.append(_row_list.bind("egypt-harbour", HARBOUR_B))
	_steps.append(_shot.bind("egypt-harbour-b"))
	_steps.append(_vermin)
	_steps.append(_shot.bind("vermin"))
	_steps.append(_house.bind(false))
	_steps.append(_shot.bind("xanadu-wall-before"))
	_steps.append(_house.bind(true))
	_steps.append(_shot.bind("xanadu-wall-after"))
	_steps.append(_wall_close)
	_steps.append(_shot.bind("xanadu-wall-after-close"))


func _process(_dt: float) -> bool:
	if _busy:
		return false
	if _wait > 0:
		_wait -= 1
		return false
	if _steps.is_empty():
		print("THIRD-PARTY SHOTS DONE ", out_dir)
		quit(0)
		return true
	var f: Callable = _steps.pop_front()
	_busy = true
	f.call()
	_busy = false
	_wait = 12
	return false


func _clear() -> void:
	for c in stage.get_children():
		c.free()


func _shot(name: String) -> void:
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(out_dir.path_join(name + ".png"))
	print("shot ", name)


## a piece as the pack drew it: its own glTF with its trim-sheet maps (the extracted copy), collision meshes hidden
func _raw(set_id: String, pid: String) -> Node3D:
	if before_dir != "":
		var sub := "medieval" if set_id == "medieval" else "scifi"
		var found := _find_file(before_dir.path_join(sub), pid + ".gltf")
		if found != "":
			var doc := GLTFDocument.new()
			var st := GLTFState.new()
			if doc.append_from_file(found, st) == OK:
				var n := doc.generate_scene(st) as Node3D
				_hide_colliders(n)
				return n
	return KTP.piece(set_id, pid, false)


func _find_file(dir: String, file: String) -> String:
	if FileAccess.file_exists(dir.path_join(file)):
		return dir.path_join(file)
	for d in DirAccess.get_directories_at(dir):
		var f := _find_file(dir.path_join(d), file)
		if f != "":
			return f
	return ""


func _hide_colliders(n: Node) -> void:
	for c in n.get_children():
		if "convcolonly" in c.name:
			(c as Node3D).visible = false
		_hide_colliders(c)


func _aabb(n: Node) -> AABB:
	var box := AABB()
	var first := true
	var stack: Array[Node] = [n]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		for k in c.get_children():
			stack.append(k)
		var vi := c as VisualInstance3D
		if vi != null and (vi as Node3D).is_visible_in_tree() and c is GeometryInstance3D:
			var b := (vi as Node3D).global_transform * vi.get_aabb()
			box = b if first else box.merge(b)
			first = false
	return box


func _row(set_id: String, after: bool) -> void:
	_clear()
	var S := KTP.set_of(set_id)
	var x := 0.0
	var tall := 0.0
	var gap := 0.6
	for pid: String in S["pieces"]:
		var n: Node3D = KTP.piece(set_id, pid, true) if after else _raw(set_id, pid)
		if n == null:
			continue
		stage.add_child(n)
		var b := _aabb(n)
		n.position = Vector3(x - b.position.x, -b.position.y, -b.get_center().z)
		x += b.size.x + gap
		tall = maxf(tall, b.size.y)
	var mid := x * 0.5
	var dist := maxf(x * 0.82, tall * 2.2)
	cam.position = Vector3(mid, tall * 0.75 + dist * 0.18, dist)
	cam.look_at(Vector3(mid, tall * 0.4, 0.0))


const ROCK_PICKS := {
	"godot-rock-pack-1": ["cliff_a", "cliff_e", "boulder_a", "boulder_c", "rock_a", "rock_c", "pile_a", "pile_b"],
	"psx": ["ROCK_Lrg_Granite_Hero_A", "ROCK_Med_Basalt_Jagged_A", "ROCK_Med_Sandstone_Layered_A", "ROCK_Her_Hoodoo_Desert_A",
		"ROCK_Her_Pillar_HexBasalt_A", "ROCK_Med_Limestone_Karst_B", "ROCK_Sml_Mossy_Stone_A", "ROCK_Slb_Tilted_Granite_A"],
	"dark-isles": ["Cliff_Wall_Tall_A", "Cliff_Overhang_Ledge_A", "Cliff_Pillar_Tall_A", "Cliff_Boulder_Crag", "Cliff_Bastion_Cluster"],
}
const ROCK_LOOK_ORDER := ["granite_moss", "basalt_snow", "sandstone_sand", "limestone_lichen", "basalt_bare", "red_sandstone"]


## a rock as the pack drew it: its own file and maps (the Godot pack's GLB carries none: it shows grey)
func _rock_raw(rs: String, rid: String) -> Node3D:
	var R: Dictionary = KTP.cfg()["rock_sets"][rs]
	if R.has("file"):
		var whole := (load(KTP.ROOT + "/" + str(R["file"])) as PackedScene).instantiate()
		var n := whole.find_child(rid, true, false) as Node3D
		if n == null:
			whole.free()
			return null
		n.get_parent().remove_child(n)
		whole.free()
		n.transform = Transform3D.IDENTITY
		var holder := Node3D.new()
		holder.add_child(n)
		return holder
	var ps := load("%s/%s/%s.%s" % [KTP.ROOT, R["dir"], rid, R["ext"]]) as PackedScene
	return ps.instantiate() as Node3D if ps != null else null


func _rocks(rs: String, after: bool) -> void:
	_clear()
	var x := 0.0
	var tall := 0.0
	var i := 0
	for rid: String in ROCK_PICKS[rs]:
		var n: Node3D = KTP.rock(rs, rid, ROCK_LOOK_ORDER[i % ROCK_LOOK_ORDER.size()], false) if after else _rock_raw(rs, rid)
		i += 1
		if n == null:
			print("rock missing ", rs, "/", rid)
			continue
		stage.add_child(n)
		var b := _aabb(n)
		n.position = Vector3(x - b.position.x, -b.position.y, -b.get_center().z)
		x += b.size.x + 0.8
		tall = maxf(tall, b.size.y)
	var mid := x * 0.5
	var dist := maxf(x * 0.82, tall * 2.2)
	cam.position = Vector3(mid, tall * 0.75 + dist * 0.2, dist)
	cam.look_at(Vector3(mid, tall * 0.4, 0.0))


## one PSX rock up close: its facets and arrises, before (its own low-res map, flat facets) and after (welded, bevelled)
func _rocks_close(after: bool) -> void:
	_clear()
	var rid := "ROCK_Med_Basalt_Jagged_A"
	var n: Node3D = KTP.rock("psx", rid, "granite_moss", false) if after else _rock_raw("psx", rid)
	if n == null:
		return
	stage.add_child(n)
	var b := _aabb(n)
	n.position = Vector3(-b.get_center().x, -b.position.y, -b.get_center().z)
	var r := b.size.length()
	cam.position = Vector3(r * 0.55, b.size.y * 0.9, r * 0.75)
	cam.look_at(Vector3(0, b.size.y * 0.45, 0))


const HARBOUR_A := ["Dock_Stone_Pier_End", "Dock_Wood_Pier_Large_Posts", "Stairs_Stone_3M", "Wall_4X4_Warehouse_Door",
	"Wall_3x3_Arched_Window_1", "Wall_Ornate_3X4", "Column_3M_Round"]
const HARBOUR_B := ["Roof_Dome", "Balcony_Wood_Corner", "Canopy", "Clock_Sun_Dial", "Crane", "Boat", "Ship_Small_Merchant"]


## a row of named pieces of a set, in their own maps
func _row_list(set_id: String, ids: Array) -> void:
	_clear()
	var x := 0.0
	var tall := 0.0
	for pid: String in ids:
		var n := KTP.piece(set_id, pid, true)
		if n == null:
			continue
		stage.add_child(n)
		var b := _aabb(n)
		n.position = Vector3(x - b.position.x, -b.position.y, -b.get_center().z)
		x += b.size.x + 0.8
		tall = maxf(tall, b.size.y)
	var mid := x * 0.5
	var dist := maxf(x * 0.82, tall * 2.2)
	cam.position = Vector3(mid, tall * 0.75 + dist * 0.18, dist)
	cam.look_at(Vector3(mid, tall * 0.4, 0.0))


## a row of a set in one of its variants (pieces.json "variants")
func _row_variant(set_id: String, variant: String) -> void:
	_clear()
	var S := KTP.set_of(set_id)
	var x := 0.0
	var tall := 0.0
	for pid: String in S["pieces"]:
		var n := KTP.piece(set_id, pid, true, variant)
		if n == null:
			continue
		stage.add_child(n)
		var b := _aabb(n)
		n.position = Vector3(x - b.position.x, -b.position.y, -b.get_center().z)
		x += b.size.x + 0.6
		tall = maxf(tall, b.size.y)
	var mid := x * 0.5
	var dist := maxf(x * 0.82, tall * 2.2)
	cam.position = Vector3(mid, tall * 0.75 + dist * 0.18, dist)
	cam.look_at(Vector3(mid, tall * 0.4, 0.0))


func _vermin() -> void:
	_clear()
	var S := KTP.set_of("vermin")
	var x := 0.0
	var tall := 0.0
	for pid: String in S["pieces"]:
		var n := KTP.piece("vermin", pid, true)
		if n == null:
			continue
		stage.add_child(n)
		for ap: AnimationPlayer in n.find_children("*", "AnimationPlayer", true, false):
			var l := ap.get_animation_list()
			if l.size() > 0:
				ap.play(l[0])
		var b := _aabb(n)
		n.position = Vector3(x - b.position.x, -b.position.y, -b.get_center().z)
		x += b.size.x + 0.4
		tall = maxf(tall, b.size.y)
	var mid := x * 0.5
	var dist := maxf(x * 0.85, tall * 3.0)
	cam.position = Vector3(mid, tall + dist * 0.25, dist)
	cam.look_at(Vector3(mid, tall * 0.35, 0.0))


var _house_tris := PackedVector3Array()
var _house_root: Node3D


func _house(with_decals: bool) -> void:
	if _house_root == null:
		_clear()
		var city := KratorMultikitCity.new()
		var pid := "xanadu:xa_house_turk_a#0"
		city.only_protos = {pid: true}
		if not city.ensure_kit("xanadu") or not city.protos.has(pid):
			push_error("no xanadu kit pack (godot/data/kits/xanadu.glb)")
			return
		_house_root = Node3D.new()
		stage.add_child(_house_root)
		for s: Dictionary in city.protos[pid]["surfaces"]:
			var mi := MeshInstance3D.new()
			mi.mesh = KratorMultikitCity._surface_mesh(s)
			_house_root.add_child(mi)
			var a: Array = s["arrays"]
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			if a[Mesh.ARRAY_INDEX] is PackedInt32Array and (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() > 0:
				for i: int in a[Mesh.ARRAY_INDEX]:
					_house_tris.append(v[i])
			else:
				_house_tris.append_array(v)
	if with_decals:
		_decorate()
	var b := _aabb(_house_root)
	var c := b.get_center()
	cam.fov = 45.0
	cam.position = Vector3(c.x - 3.0, 2.6, b.end.z + 15.0)
	cam.look_at(Vector3(c.x, 3.2, b.end.z - 2.0))


## the nearest hit of a ray on the house's own triangles: {at, n} or {}
func _hit(from: Vector3, dir: Vector3) -> Dictionary:
	var best := INF
	var out := {}
	for i in range(0, _house_tris.size() - 2, 3):
		var p: Variant = Geometry3D.ray_intersects_triangle(from, dir, _house_tris[i], _house_tris[i + 1], _house_tris[i + 2])
		if p != null:
			var d := from.distance_to(p as Vector3)
			if d < best:
				best = d
				var nn := (_house_tris[i + 1] - _house_tris[i]).cross(_house_tris[i + 2] - _house_tris[i]).normalized()
				out = {"at": p, "n": nn if nn.dot(dir) < 0.0 else -nn}
	return out


func _place_wall(name: String, x: float, y: float) -> void:
	var b := _aabb(_house_root)
	y = KTP.wall_decal_y(name, y)
	var h := _hit(Vector3(x, y, b.end.z + 5.0), Vector3(0, 0, -1))
	if h.is_empty():
		print("no wall at ", x, ",", y, " for ", name)
		return
	var d := KTP.decal(name)
	_house_root.add_child(d)
	var nrm: Vector3 = h["n"]
	# a wall decal's scene turns the Decal +90 degrees about X, so it projects along -Z onto a wall facing +Z: turn -Z into
	# the wall (-n)
	var yaw := atan2(nrm.x, nrm.z)
	d.global_transform = Transform3D(Basis(Vector3.UP, yaw) * d.transform.basis, (h["at"] as Vector3) + nrm * 0.05)


func _place_ground(name: String, x: float, z: float, yaw: float) -> void:
	var d := KTP.decal(name)
	_house_root.add_child(d)
	d.global_transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(x, 0.05, z))


func _decorate() -> void:
	var b := _aabb(_house_root)
	var c := b.get_center()
	var w := b.size.x
	_place_wall("Decal_Wall_RisingDamp_02", c.x - w * 0.28, 0.55)
	_place_wall("Decal_Wall_RisingDamp_03", c.x + w * 0.22, 0.5)
	_place_wall("Decal_Wall_PlasterPeelBrickL_02", c.x - w * 0.2, 2.1)
	_place_wall("Decal_Wall_PlasterCrack_02", c.x + w * 0.3, 2.6)
	_place_wall("Decal_Wall_WaterStain_02", c.x + w * 0.08, 5.6)
	_place_wall("Decal_Wall_Moss_02", c.x - w * 0.4, 0.6)
	_place_wall("Decal_Wall_StructuralCrack_02", c.x + w * 0.38, 3.8)
	_place_wall("Decal_Wall_WallScuffs_03", c.x - w * 0.05, 1.0)
	_place_wall("Decal_Wall_ExhaustSoot_02", c.x - w * 0.33, 6.2)
	var z0 := b.end.z + 1.5
	_place_ground("Decal_Sidewalk_MudSplash_02", c.x - 2.0, z0, 0.3)
	_place_ground("Decal_Sidewalk_LeafScatter_02", c.x + 3.0, z0 + 1.0, 1.1)
	_place_ground("Decal_Asphalt_PotholeMud_03", c.x + 0.5, z0 + 4.0, -0.4)
	_place_ground("Decal_Sidewalk_PaverCracked_02", c.x - 4.5, z0 + 3.0, 0.0)
	_place_ground("Decal_Utility_DrainChannel_02", c.x + 5.0, z0 - 0.6, 0.0)


func _wall_close() -> void:
	var b := _aabb(_house_root)
	var c := b.get_center()
	cam.fov = 40.0
	cam.position = Vector3(c.x - b.size.x * 0.18, 1.7, b.end.z + 6.5)
	cam.look_at(Vector3(c.x - b.size.x * 0.22, 1.5, b.end.z - 1.0))

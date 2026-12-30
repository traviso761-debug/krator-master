extends RefCounted
## THE MONASTERY (the owner, 2026-12-01: "let's render the monastery itself ... making sure its layout is coherent and fully
## navigable and readable as a monastery"). Longsong, the History Monks' head house, is already built: settlements/longsong
## is its page (the walled lower ward, the granite rock, the White Palace on it and the Red Palace over that, the Vault
## under the rock and the Procrastinator in it), and its Godot case is
## godot/data/world-oidong-highrift/places/sq80bzd7ep-monastery (openworld/oidong-highrift/tools/godot_case.py: 700 rooms,
## their shells, doors and furniture, 113,000 placed pieces; interiors.json: every room's box and doors, the rooms' light,
## 25 named views). The streamed world (walk.tscn, krator/world_stream.gd monastery()) seats it on the web region's land.
## THIS seats the same case in the Godot-native valley (godot/oidong.gd), at the station's seat:
##   the ground   the station's bake lays the case's own site into the valley's ground (bake_valley.py, 'monastery':
##                ground.json `monastery` {case, ry, y, box}); the case's terrain is drawn over it, and `terrain_h` is the
##                height the scene reads inside the box (the valley's ground is kept 1.5 m under it there)
##   the shafts   the case's terrain is opened over the Deep Stair and the White Palace's base, as the stream opens it
##   the light    krator/kinteriors_light.gd: the rooms' own light on their indoor surfaces, kept out of the sun (the indoor
##                layer; the scene's sun lights layer 1 only)
##   the solids   KratorWorldStream.collide_case: the terrain and every structural shell a trimesh, so a walker climbs
##                the Great Stair and walks the floors
## Frames: the case's own frame is the page's (metres; the origin the rock's foot on its north face, +z uphill and south
## on the page, y 0 the avenue's head; the rock's top y 40). A page point p stands in the world at basis * p + (0, y, 0).
## `room_at` names the room a world point is in (interiors.json's boxes), `views` gives the case's named views in the world.

const KInteriorsLight := preload("res://krator/kinteriors_light.gd")
const MonasteryProps := preload("res://oidong/ov_monastery_props.gd")
const MonasteryVault := preload("res://oidong/ov_monastery_vault.gd")
const MonasteryRamps := preload("res://oidong/ov_monastery_ramps.gd")
const KitPiece := preload("res://oidong/ov_kit_piece.gd")
var _snap_frames := 0
const LAMP_POOL_SIZE := 16

var node: Node3D = null
var M: Dictionary = {}
var imeta: Dictionary = {}
var basis := Basis.IDENTITY
var y := 0.0
var grid := PackedFloat32Array()
var gx0 := 0.0
var gz0 := 0.0
var gstep := 2.0
var gnx := 0
var gnz := 0
var _meadow_mask := PackedByteArray() # 1 = unpaved, non-rock, non-building meadow cell on terrain grid
var _lamp_pool: Array = []            # Array[OmniLight3D] in page frame
var _lamp_accum := 0.0
var _last_lamp_pos := Vector3(INF, INF, INF)
var _furn_cells := {}                 # FURN_CELL cell of the page frame -> the furniture nodes with a piece in it
var _furn_casting := {}               # the furniture nodes that cast now: those by the room's shadowed lamps
var props: RefCounted = null
var vault: RefCounted = null
var stats := {}


static func present(meta: Dictionary) -> bool:
	var c := str(meta.get("case", ""))
	return c != "" and FileAccess.file_exists(c + "/world.json") and FileAccess.file_exists(c + "/world.glb")


## the case built and seated under `parent`; false if the case is not in the checkout
func build(parent: Node3D, meta: Dictionary) -> bool:
	if not build_shell(parent, meta):
		return false
	dress()
	return true


## the building alone, its rooms' light and its solids: safe on a worker while `parent` is outside the tree (the open world's
## mount, xanadu/xa_longsong_mount.gd). `dress` then puts in its props, its Vault and its ramps: with `defer_figures` the
## Vault's sealed ones wait for its `spawn_next` on the main thread, and it is a worker's too
func build_shell(parent: Node3D, meta: Dictionary) -> bool:
	M = meta
	if not present(M):
		return false
	var t0 := Time.get_ticks_msec()
	var case := str(M["case"])
	y = float(M["y"])
	basis = Basis(Vector3.UP, float(M["ry"]))
	node = KratorWorld.build(case + "/world.json")
	if node == null:
		return false
	node.name = "Monastery"
	var atm := node.get_node_or_null("Atmos")
	if atm != null:
		node.remove_child(atm)
		atm.free()
	node.transform = Transform3D(basis, Vector3(0.0, y, 0.0))
	node.set_meta("monastery", {"at": [0.0, y, 0.0], "ry": float(M["ry"]), "box": M.get("box", [])})
	var im: Variant = KData.read_json(case + "/interiors.json")
	if im is Dictionary:
		imeta = im
		node.set_meta("interiors_meta", imeta)
	_read_grid(case + "/world.json")
	stats["shaft_tris"] = _open_shafts()
	stats["deep_stair_verts"] = _trim_deep_stair_collar()
	stats["paved_cells"] = _retexture()
	stats["doors_opened"] = _open_doors()
	parent.add_child(node)
	if not imeta.is_empty():
		KInteriorsLight.setup_monastery(node, imeta)
		# the rooms' light as emission, never set_room_ambient: where SDFGI is on (the high tier, a discrete card) the engine
		# puts its own ambient in place of a surface's IRRADIANCE, and in a closed room that is near black
		KInteriorsLight.set_room_ambient(node, false)
	KratorWorldStream.collide_case(node)
	_build_meadow_mask()
	_setup_lamp_pool()
	stats["ms"] = Time.get_ticks_msec() - t0
	return true


func dress(defer_figures := false) -> void:
	var t0 := Time.get_ticks_msec()
	props = MonasteryProps.new()
	stats["props"] = props.call("build", node)
	vault = MonasteryVault.new()
	vault.set("defer_figures", defer_figures)
	stats["vault"] = vault.call("build", node)
	stats["ramps"] = MonasteryRamps.new().build(node)
	stats["furn_quiet"] = _quiet_furniture()
	var items := node.get_node_or_null("Items")
	stats["items"] = items.get_child_count() if items != null else 0
	stats["rooms"] = (imeta.get("rooms", []) as Array).size()
	stats["ms"] = int(stats["ms"]) + Time.get_ticks_msec() - t0


## the case's terrain grid (world.json terrain.grid: 2 m cells, row j column i from x0, z0), for `terrain_h`
func _read_grid(path: String) -> void:
	var d: Variant = KData.read_json(path)
	if not (d is Dictionary) or not ((d as Dictionary).get("terrain") is Dictionary):
		return
	var g: Dictionary = ((d as Dictionary)["terrain"] as Dictionary).get("grid", {})
	if not (g.get("heights") is Dictionary):
		return
	grid = Marshalls.base64_to_raw(str((g["heights"] as Dictionary)["b64"])).to_float32_array()
	gx0 = float(g["x0"])
	gz0 = float(g["z0"])
	gstep = float(g["step"])
	gnx = int(g["nx"])
	gnz = int(g["nz"])


## the terrain's triangles over the Deep Stair's shaft and the White Palace's base taken out (the stream's own two boxes:
## krator/world_stream.gd monastery()), so the stair and the hall of pillars are open to walk into; returns how many
func _open_shafts() -> int:
	var g: Variant = node.get_meta("ground") if node.has_meta("ground") else null
	var mi: MeshInstance3D = g as MeshInstance3D if g is MeshInstance3D else ((g as Node3D).get_node_or_null("Terrain") as MeshInstance3D if g is Node3D else null)
	if mi == null or mi.mesh == null:
		return 0
	var mo: Array = node.get_meta("origin", [0.0, 0.0, 0.0])
	var ds: Array = imeta.get("deep_stair", [40.0, 96.0, 48.0, 150.0])
	var arr := mi.mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	if I.is_empty():
		return 0
	var keep := PackedInt32Array()
	var dropped := 0
	for t in range(0, I.size(), 3):
		var cx := (V[I[t]].x + V[I[t + 1]].x + V[I[t + 2]].x) / 3.0 + float(mo[0])
		var cz := (V[I[t]].z + V[I[t + 1]].z + V[I[t + 2]].z) / 3.0 + float(mo[2])
		if (ds.size() == 4 and cx >= float(ds[0]) + 0.1 and cx <= float(ds[2]) - 0.1 and cz >= float(ds[1]) + 0.1 and cz <= float(ds[3]) - 0.1) \
				or (cx >= -90.5 and cx <= 90.5 and cz >= 8.8 and cz <= 20.6):
			dropped += 1
			continue
		keep.append_array([I[t], I[t + 1], I[t + 2]])
	if dropped > 0:
		arr[Mesh.ARRAY_INDEX] = keep
		arr[Mesh.ARRAY_TANGENT] = null
		var mat := mi.mesh.surface_get_material(0)
		var nm := ArrayMesh.new()
		nm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		nm.surface_set_material(0, mat)
		mi.mesh = nm
	return dropped


## lv.deep-stair's shaft walls run from y=-14 to y=44 (66-ls-vault.js) with no door at y=40, rising 4 m into
## rp.k0.deep-stair and sealing its doorways at x=40/48. Clamping those shaft-wall vertices to y=39.95 keeps
## the underground shaft watertight while opening the y=40 entry to physical walkers and the navmesh.
func _trim_deep_stair_collar() -> int:
	var mo: Array = node.get_meta("origin", [0.0, 0.0, 0.0])
	var clamped := 0
	for grp in ["Buckets", "IndoorShells"]:
		var g := node.get_node_or_null(grp)
		if g == null:
			continue
		for bk in g.get_children():
			var mi := bk as MeshInstance3D
			if mi == null or mi.mesh == null or mi.mesh.get_surface_count() != 1:
				continue
			var arr := mi.mesh.surface_get_arrays(0)
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			if V.is_empty():
				continue
			var off := mi.position + Vector3(float(mo[0]), float(mo[1]), float(mo[2]))
			var changed := false
			for i in range(V.size()):
				var p := V[i] + off
				if p.y > 40.05 and p.y < 44.3 and p.x >= 40.05 and p.x <= 47.95 and p.z >= 96.05 and p.z <= 149.95:
					var on_shaft_wall := absf(p.x - 40.14) < 0.08 or absf(p.x - 47.86) < 0.08 or absf(p.z - 96.14) < 0.08 or absf(p.z - 149.86) < 0.08
					if on_shaft_wall:
						V[i].y = 39.95 - off.y
						changed = true
						clamped += 1
			if not changed:
				continue
			arr[Mesh.ARRAY_VERTEX] = V
			var mat := mi.mesh.surface_get_material(0)
			var fmt: int = mi.mesh.surface_get_format(0)
			var nm := ArrayMesh.new()
			var cflags := 0
			for ch in range(4):
				var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
				cflags |= fmt & (Mesh.ARRAY_FORMAT_CUSTOM_MASK << sh)
			nm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, cflags)
			nm.surface_set_material(0, mat)
			for mk in mi.mesh.get_meta_list():
				nm.set_meta(mk, mi.mesh.get_meta(mk))
			mi.mesh = nm
	return clamped


## THE DOORS STAND OPEN. The case draws every door closed: a wooden leaf in the opening (the page swings them as people
## pass; a baked case cannot), and the collision made each one a wall (950 of the walk graph's door links stopped at a
## leaf). Every door of interiors.json is an opening: its centre on its room's wall, its width, from the room's floor.
## Every triangle of the case's shells whose middle lies in an opening (along the wall inside its width less 4 cm, 35 cm
## either side of the wall, from 5 cm to 2.4 m over the floor) is taken out of the drawing and so of the collision; the
## frame and the lintel stand. Returns the doors opened (a door two rooms share is one)
func _open_doors() -> int:
	var cell := 4.0
	var hash := {}
	var seen := {}
	var n_doors := 0
	for r_v: Variant in (imeta.get("rooms", []) as Array):
		var r: Dictionary = r_v
		var b: Array = r["box"]
		for d_v: Variant in (r.get("doors", []) as Array):
			var d: Dictionary = d_v
			var x := float(d["x"])
			var z := float(d["z"])
			var key := "%.2f,%.2f,%.2f" % [x, float(b[1]), z]
			if seen.has(key):
				continue
			seen[key] = true
			var ax := absf(x - float(b[0])) < 0.6 or absf(x - float(b[3])) < 0.6
			var o := [x, float(b[1]), z, ax, float(d.get("w", 1.0)) * 0.5 - 0.04]
			n_doors += 1
			for gj in range(int(floor((z - 1.5) / cell)), int(floor((z + 1.5) / cell)) + 1):
				for gi in range(int(floor((x - 1.5) / cell)), int(floor((x + 1.5) / cell)) + 1):
					var k := Vector2i(gi, gj)
					if not hash.has(k):
						hash[k] = []
					(hash[k] as Array).append(o)
	var mo: Array = node.get_meta("origin", [0.0, 0.0, 0.0])
	var cut := 0
	for grp in ["Buckets", "IndoorShells"]:
		var g := node.get_node_or_null(grp)
		if g == null:
			continue
		for bk in g.get_children():
			var mi := bk as MeshInstance3D
			if mi == null or mi.mesh == null or mi.mesh.get_surface_count() != 1:
				continue
			var arr := mi.mesh.surface_get_arrays(0)
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			if I.is_empty():
				continue
			var off := mi.position + Vector3(float(mo[0]), float(mo[1]), float(mo[2]))
			var keep := PackedInt32Array()
			keep.resize(I.size())
			var nk := 0
			var dropped := 0
			for t in range(0, I.size(), 3):
				var c := (V[I[t]] + V[I[t + 1]] + V[I[t + 2]]) / 3.0 + off
				var hit := false
				var lst: Variant = hash.get(Vector2i(int(floor(c.x / cell)), int(floor(c.z / cell))))
				if lst != null:
					for o_v: Variant in (lst as Array):
						var o: Array = o_v
						var dy := c.y - float(o[1])
						if dy < 0.05 or dy > 2.4:
							continue
						var along := absf((c.z if bool(o[3]) else c.x) - (float(o[2]) if bool(o[3]) else float(o[0])))
						var across := absf((c.x if bool(o[3]) else c.z) - (float(o[0]) if bool(o[3]) else float(o[2])))
						if along < float(o[4]) and across < 0.35:
							hit = true
							break
				if hit:
					dropped += 1
					continue
				keep[nk] = I[t]
				keep[nk + 1] = I[t + 1]
				keep[nk + 2] = I[t + 2]
				nk += 3
			if dropped == 0:
				continue
			keep.resize(nk)
			arr[Mesh.ARRAY_INDEX] = keep
			var mat := mi.mesh.surface_get_material(0)
			var fmt: int = mi.mesh.surface_get_format(0)
			var nm := ArrayMesh.new()
			# the surface's own custom-channel formats kept (a CUSTOM0 the library shader reads)
			var cflags := 0
			for ch in range(4):
				var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
				cflags |= fmt & (Mesh.ARRAY_FORMAT_CUSTOM_MASK << sh)
			nm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, cflags)
			nm.surface_set_material(0, mat)
			for mk in mi.mesh.get_meta_list():
				nm.set_meta(mk, mi.mesh.get_meta(mk))
			mi.mesh = nm
			cut += dropped
	stats["door_tris_cut"] = cut
	return n_doors


## THE GROUND'S LOOK. The case's terrain carries the page's own colours a cell (albedo and a rock weight, a normal and a
## wetness), and the page paints the whole of its square the pale of a swept court: in the valley that is a sand
## rectangle 700 m across. The stream repaints it (krator/world_stream.gd monastery(): meadow, the rock's granite by
## slope, and paving only where the plan paves: the avenue, the rock's top court, the pilgrims' square, the drill
## ground, the raked court, the kora's path); this is that repaint, without the stream's blend into the web region's
## ground (the valley's own meadow lies round this one). Returns the cells paved or gravelled
func _retexture() -> int:
	var g: Variant = node.get_meta("ground") if node.has_meta("ground") else null
	var mi: MeshInstance3D = g as MeshInstance3D if g is MeshInstance3D else ((g as Node3D).get_node_or_null("Terrain") as MeshInstance3D if g is Node3D else null)
	if mi == null or not mi.has_meta("grid"):
		return 0
	var gd: Dictionary = mi.get_meta("grid")
	var nx := int(gd["nx"])
	var nz := int(gd["nz"])
	var step := float(gd["step"])
	var x0 := float(gd["x0"])
	var z0 := float(gd["z0"])
	var h: PackedFloat32Array = gd["h"]
	var ar: PackedByteArray = gd.get("ar", PackedByteArray())
	var nc: PackedByteArray = gd.get("nc", PackedByteArray())
	if ar.size() != nx * nz * 4 or nc.size() != nx * nz * 4 or h.size() != nx * nz:
		return 0
	var mo: Array = node.get_meta("origin", [0.0, 0.0, 0.0])
	var pz := PackedByteArray()
	pz.resize(nx * nz * 4)
	var paved := 0
	var c_gran := Vector3(0.29, 0.28, 0.26)
	var c_grav := Vector3(0.35, 0.31, 0.24)
	var c_pave := Vector3(0.38, 0.36, 0.33)
	for j in range(nz):
		var lz := z0 + float(j) * step + float(mo[2])
		for i in range(nx):
			var lx := x0 + float(i) * step + float(mo[0])
			var s := j * nx + i
			var o := s * 4
			var ly := h[s] + float(mo[1])
			var fnx := (float(nc[o]) / 255.0) * 2.0 - 1.0
			var fnz := (float(nc[o + 1]) / 255.0) * 2.0 - 1.0
			var slp := 1.0 - clampf(sqrt(maxf(0.02, 1.0 - fnx * fnx - fnz * fnz)), 0.0, 1.0)
			var rk := smoothstep(0.22, 0.50, slp)
			var pv := 0.0
			var gv := 0.0
			if absf(lx) <= 13.5 and lz >= -208.0 and lz <= 22.0:
				pv = 1.0
				rk = 0.0
			elif absf(lx) <= 100.0 and lz >= 8.0 and lz <= 160.0 and ly >= 38.0:
				pv = 1.0
				rk = 0.0
			elif Vector2(lx, lz + 168.0).length() <= 27.5 and slp < 0.18:
				pv = 0.95
				rk = 0.0
			elif lx >= -60.5 and lx <= -23.5 and lz >= -150.5 and lz <= -119.5 and slp < 0.18:
				gv = 0.95
				rk = 0.0
			elif absf(lx + 50.0) <= 22.5 and absf(lz + 30.0) <= 15.5 and slp < 0.18:
				gv = 0.92
				rk = 0.0
			else:
				var kora_d := absf(Vector2(lx / 230.0, (lz - 10.0) / 235.0).length() - 1.0) * 230.0
				if kora_d < 3.0 and slp < 0.25:
					gv = 1.0 - smoothstep(1.4, 3.0, kora_d)
			var wet := float(nc[o + 3]) / 255.0
			if ly < -7.2 and lz < -205.0:
				wet = maxf(wet, smoothstep(-7.2, -9.8, ly))
			var c := Vector3(0.17, 0.25, 0.10).lerp(Vector3(0.12, 0.18, 0.08), wet * 0.55).lerp(c_gran, rk * 0.88).lerp(c_grav, gv * 0.85).lerp(c_pave, pv * 0.92)
			var sr := Color(c.x, c.y, c.z, 1.0).linear_to_srgb()
			ar[o] = clampi(int(roundf(sr.r * 255.0)), 0, 255)
			ar[o + 1] = clampi(int(roundf(sr.g * 255.0)), 0, 255)
			ar[o + 2] = clampi(int(roundf(sr.b * 255.0)), 0, 255)
			ar[o + 3] = clampi(int(roundf(rk * 255.0)), 0, 255)
			nc[o + 3] = clampi(int(roundf(wet * 255.0)), 0, 255)
			pz[o] = clampi(int(roundf(pv * 255.0)), 0, 255)
			pz[o + 1] = clampi(int(roundf(gv * 255.0)), 0, 255)
			pz[o + 2] = 0
			pz[o + 3] = 255
			if pv > 0.5 or gv > 0.5:
				paved += 1
	gd["ar"] = ar
	gd["nc"] = nc
	gd["pz"] = pz
	mi.set_meta("grid", gd)
	var sm := mi.mesh.surface_get_material(0) as ShaderMaterial
	if sm != null:
		var org := Vector3(0.0, y, 0.0) + basis * Vector3(float(mo[0]), float(mo[1]), float(mo[2]))
		sm.set_shader_parameter("case_ry", float(M["ry"]))
		sm.set_shader_parameter("case_origin", org)
		sm.set_shader_parameter("macro_origin", Vector2(fposmod(org.x, 32000.0), fposmod(org.z, 32000.0)))
		sm.set_shader_parameter("detail_origin", Vector2(fposmod(org.x, 4000.0), fposmod(org.z, 4000.0)))
		sm.set_shader_parameter("ar_dims", Vector2(float(nx), float(nz)))
		sm.set_shader_parameter("nc_dims", Vector2(float(nx), float(nz)))
		sm.set_shader_parameter("albedo_rock_tex", ImageTexture.create_from_image(Image.create_from_data(nx, nz, false, Image.FORMAT_RGBA8, ar)))
		sm.set_shader_parameter("normal_cav_tex", ImageTexture.create_from_image(Image.create_from_data(nx, nz, false, Image.FORMAT_RGBA8, nc)))
		sm.set_shader_parameter("pave_zone_tex", ImageTexture.create_from_image(Image.create_from_data(nx, nz, false, Image.FORMAT_RGBA8, pz)))
		sm.set_shader_parameter("has_pave_zone", true)
	return paved


## THE VALLEY'S GROUND COLLISION OUT OF THE GROUNDS. The valley's ground collides as heightmaps (esper/es_ground.gd: the
## near ring at 4 m, the mid at 32 m, the wide at 160 m, each a hand under the one inside it). Inside the case's box the
## case's own terrain and buildings are walked; the mid and wide maps' long triangles bridged the ward's terraces and
## stood up through them (554 of the walk graph's links blocked by them). Every sample of a map whose cell lies in the
## box (the near map's from 6 m inside) is let down 40 m. Returns the samples lowered
func punch_ground(collision: Node) -> int:
	if collision == null:
		return 0
	var n_low := 0
	for b in collision.get_children():
		var cs := b.get_node_or_null("CollisionShape3D") as CollisionShape3D
		if cs == null:
			for c in b.get_children():
				if c is CollisionShape3D:
					cs = c
		if cs == null or not (cs.shape is HeightMapShape3D):
			continue
		var hm := cs.shape as HeightMapShape3D
		var cell := cs.scale.x
		var n := hm.map_width
		var data := hm.map_data
		var reach := -cell if str(b.name) != "NearHeightMap" else 6.0
		var x0 := (b as Node3D).global_position.x - float(n - 1) * 0.5 * cell
		var z0 := (b as Node3D).global_position.z - float(hm.map_depth - 1) * 0.5 * cell
		var bx: Array = M.get("box", [])
		var span := Vector2(float(bx[2]) - float(bx[0]), float(bx[3]) - float(bx[1])).length() * 0.5 + 2.0 * cell
		var c := to_world(Vector3((float(bx[0]) + float(bx[2])) * 0.5, 0.0, (float(bx[1]) + float(bx[3])) * 0.5))
		var i0 := maxi(0, int((c.x - span - x0) / cell))
		var i1 := mini(n - 1, int((c.x + span - x0) / cell) + 1)
		var j0 := maxi(0, int((c.z - span - z0) / cell))
		var j1 := mini(hm.map_depth - 1, int((c.z + span - z0) / cell) + 1)
		for j in range(j0, j1 + 1):
			for i in range(i0, i1 + 1):
				if inside(x0 + float(i) * cell, z0 + float(j) * cell) > reach:
					data[j * n + i] -= 40.0 / cell
					n_low += 1
		hm.map_data = data
	return n_low


## THE NAVMESH (openworld/oidong-highrift/PLAN-MONASTERY.md M1, M3): what an embodied walker walks on, baked from the case's
## own collision (its terrain, shells and stairs, the doors open, the valley's ground let down out of the box) in the case's
## own frame. Godot's Recast bakes nothing from one 692 x 556 m field at 0.1 m, so it is TILED: 160 m tiles laid so no edge
## crosses the Great Stair (a tile edge on a slope does not join), each baked inside its box grown by the border (the border
## is never walkable: grown by it, what is walkable is the tile), each its own region, joined at their edges. The agent is
## a person (0.2 m radius, 1.75 m high, a 0.4 m step, 46 degrees): at 0.15 m cells the 0.9 m doors of the cells closed.
## A path on it must be asked with no cap on the polygons searched (`path`): the default stops a long climb half way
const NAV_DIR := "res://data/oidong-valley/longsong/monastery-nav"
const NAV := {"cell": 0.1, "cell_h": 0.1, "radius": 0.2, "height": 1.75, "climb": 0.4, "slope": 46.0, "tile": 80.0, "border": 1.0,
	"x0": -390.0, "x1": 340.0, "z0": -332.0, "z1": 268.0, "y0": -70.0, "y1": 100.0}


static func nav_settings(nm: NavigationMesh) -> void:
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	nm.cell_size = NAV["cell"]
	nm.cell_height = NAV["cell_h"]
	nm.agent_radius = NAV["radius"]
	nm.agent_height = NAV["height"]
	nm.agent_max_climb = NAV["climb"]
	nm.agent_max_slope = NAV["slope"]
	nm.region_min_size = 4.0
	nm.edge_max_error = 1.0


## the map's own cells as the navmesh's, and its edges joined (called before any region is added)
static func nav_map(map: RID) -> void:
	NavigationServer3D.map_set_cell_size(map, NAV["cell"])
	NavigationServer3D.map_set_cell_height(map, NAV["cell_h"])
	NavigationServer3D.map_set_edge_connection_margin(map, 1.0)
	NavigationServer3D.map_set_merge_rasterizer_cell_scale(map, 0.1)


## the tiles baked from the case's colliders (seconds; the tool godot/tools/bake_monastery_nav.gd saves them)
func bake_nav() -> Array:
	var nm := NavigationMesh.new()
	nav_settings(nm)
	var src := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nm, src, node)
	var tiles: Array = []
	var T := float(NAV["tile"])
	var B := float(NAV["border"])
	var tx := float(NAV["x0"])
	while tx < float(NAV["x1"]):
		var tz := float(NAV["z0"])
		while tz < float(NAV["z1"]):
			var tm := nm.duplicate() as NavigationMesh
			tm.border_size = B
			tm.filter_baking_aabb = AABB(Vector3(tx - B, float(NAV["y0"]), tz - B), Vector3(T + 2.0 * B, float(NAV["y1"]) - float(NAV["y0"]), T + 2.0 * B))
			NavigationServer3D.bake_from_source_geometry_data(tm, src)
			if tm.get_polygon_count() > 0:
				tm.set_meta("tile", [tx, tz])
				tiles.append(tm)
			tz += T
		tx += T
	return tiles


## the saved tiles, if the checkout has them ([] if not)
static func load_nav() -> Array:
	var out: Array = []
	if not DirAccess.dir_exists_absolute(NAV_DIR):
		return out
	var names := DirAccess.get_files_at(NAV_DIR)
	names.sort()
	for f in names:
		if f.ends_with(".res"):
			var r := ResourceLoader.load(NAV_DIR.path_join(f), "NavigationMesh", ResourceLoader.CACHE_MODE_IGNORE)
			if r is NavigationMesh:
				out.append(r)
	return out


## the tiles as regions under the case (its own frame), on the map; returns the polygons
func add_nav(tiles: Array) -> int:
	if node == null or tiles.is_empty():
		return 0
	nav_map(node.get_world_3d().navigation_map)
	var holder := Node3D.new()
	holder.name = "Navigation"
	node.add_child(holder)
	var n := 0
	for t_v: Variant in tiles:
		var rg := NavigationRegion3D.new()
		rg.navigation_mesh = t_v
		holder.add_child(rg)
		n += (t_v as NavigationMesh).get_polygon_count()
	stats["nav_links"] = _add_nav_links(holder)
	stats["nav_tiles"] = tiles.size()
	stats["nav_polygons"] = n
	return n


## Bridge narrow interior staircases, the Deep Stair entry, and the Assembly Hall porch with NavigationLink3D
## so the navmesh connects every storey and the Vault seamlessly without requiring a coarser agent radius.
const SIM_PATH := "res://data/oidong-valley/longsong/monastery-sim.json"


func _add_nav_links(holder: Node3D) -> int:
	var cnt := [0]
	var add_link := func(a: Vector3, b: Vector3) -> void:
		var lk := NavigationLink3D.new()
		lk.bidirectional = true
		lk.start_position = a
		lk.end_position = b
		holder.add_child(lk)
		cnt[0] = int(cnt[0]) + 1
	# Deep Stair top entry (rp.k0.front-e.lobby -> Deep Stair top -> bottom at y=-14), Long Stair (y=-14 -> y=-62), and Assembly Hall porch
	add_link.call(Vector3(38.5, 40.0, 100.0), Vector3(44.0, 40.0, 98.2))
	add_link.call(Vector3(44.0, 40.0, 98.2), Vector3(45.5, -14.0, 98.2))
	add_link.call(Vector3(-9.0, -14.0, 117.8), Vector3(0.0, -62.0, 132.0))
	add_link.call(Vector3(0.0, 40.0, 64.5), Vector3(0.0, 40.0, 71.0))
	# Interior stair & landing transitions from monastery-sim.json
	if FileAccess.file_exists(SIM_PATH):
		var doc: Variant = KData.read_json(SIM_PATH)
		if doc is Dictionary:
			var nodes: Array = (doc as Dictionary).get("nodes", [])
			var edges: Array = (doc as Dictionary).get("edges", [])
			for e_v: Variant in edges:
				var e: Array = e_v
				var kind := str(e[2])
				if kind != "stair" and kind != "landing":
					continue
				var na: Array = nodes[int(e[0])]
				var nb: Array = nodes[int(e[1])]
				var ida := str(na[0])
				var idb := str(nb[0])
				# Skip the Great Stair (already continuous on the navmesh) and abstract vault shortcut
				if ida.begins_with("s") or idb.begins_with("s") or ida == "deep-stair" or idb == "deep-stair":
					continue
				var pa := Vector3(float(na[1]), float(na[2]), float(na[3]))
				var pb := Vector3(float(nb[1]), float(nb[2]), float(nb[3]))
				if pa.distance_to(pb) > 0.3:
					add_link.call(pa, pb)
	return int(cnt[0])


## a path on the navmesh between two world points, the polygons searched uncapped
static func path(map: RID, a: Vector3, b: Vector3) -> PackedVector3Array:
	var q := NavigationPathQueryParameters3D.new()
	q.map = map
	q.start_position = a
	q.target_position = b
	q.path_search_max_polygons = 0
	var r := NavigationPathQueryResult3D.new()
	NavigationServer3D.query_path(q, r)
	return r.path


## a world point in the case's own frame, and back
func to_page(p: Vector3) -> Vector3:
	return basis.inverse() * (p - Vector3(0.0, y, 0.0))


func to_world(p: Vector3) -> Vector3:
	return basis * p + Vector3(0.0, y, 0.0)


## how far inside the case's box a world point stands (metres; negative outside)
func inside(x: float, z: float) -> float:
	var b: Array = M.get("box", [])
	if b.size() != 4:
		return -INF
	var p := to_page(Vector3(x, y, z))
	return minf(minf(p.x - float(b[0]), float(b[2]) - p.x), minf(p.z - float(b[1]), float(b[3]) - p.z))


## the case's own ground at a world point (metres above sea level), NAN outside its box
func terrain_h(x: float, z: float) -> float:
	if grid.is_empty() or inside(x, z) < 0.0:
		return NAN
	var p := to_page(Vector3(x, y, z))
	var fi := clampf((p.x - gx0) / gstep, 0.0, float(gnx) - 1.001)
	var fj := clampf((p.z - gz0) / gstep, 0.0, float(gnz) - 1.001)
	var i := int(fi)
	var j := int(fj)
	var u := fi - float(i)
	var v := fj - float(j)
	var h := lerpf(lerpf(grid[j * gnx + i], grid[j * gnx + i + 1], u), lerpf(grid[(j + 1) * gnx + i], grid[(j + 1) * gnx + i + 1], u), v)
	return y + h


## the room a world point is in: {"id", "vault"} or empty (interiors.json's boxes, a circle where a room is round)
func room_at(p: Vector3, slack: float = 0.55) -> Dictionary:
	var lp := to_page(p)
	for r_v: Variant in (imeta.get("rooms", []) as Array):
		var r: Dictionary = r_v
		if not (r.get("box") is Array):
			continue
		var b: Array = r["box"]
		if lp.y < float(b[1]) - slack or lp.y > float(b[4]) + slack or lp.x < float(b[0]) - slack or lp.x > float(b[3]) + slack or lp.z < float(b[2]) - slack or lp.z > float(b[5]) + slack:
			continue
		if r.get("circle") is Array:
			var c: Array = r["circle"]
			if Vector2(lp.x - float(c[0]), lp.z - float(c[1])).length() > float(c[2]) + slack:
				continue
		return {"id": str(r.get("id", "")), "vault": bool(r.get("vault", false)), "box": b}
	return {}


## the case's named views in the world: [{label, kind, eye, target, room}]; then the views of what this scene adds to the
## case (the dojo, the Radio Room, the sealed things, the hero stations, the lodge: data/game/monastery_views.json, keyed by
## the case's folder, in the page frame). A view with `ground` stands on the valley's ground, not the case's: its eye and
## target y are heights over that ground, given back as `ground_dy` [eye, target] for the scene to put its height under
const EXTRA_VIEWS := "res://data/game/monastery_views.json"


func views() -> Array:
	var out: Array = []
	var extra: Variant = KData.read_json(EXTRA_VIEWS) if FileAccess.file_exists(EXTRA_VIEWS) else null
	var ev: Array = []
	if extra is Dictionary and M.has("case"):
		ev = (extra as Dictionary).get(str(M["case"]).get_file(), [])
	for v_v: Variant in (imeta.get("views", []) as Array) + ev:
		var v: Dictionary = v_v
		var e: Array = v["eye"]
		var t: Array = v["target"]
		var V := {"label": str(v.get("label", "")), "kind": str(v.get("kind", "")), "room": v.get("room"),
			"eye": to_world(Vector3(float(e[0]), float(e[1]), float(e[2]))), "target": to_world(Vector3(float(t[0]), float(t[1]), float(t[2])))}
		if bool(v.get("ground", false)):
			V["ground_dy"] = [float(e[1]), float(t[1])]
		out.append(V)
	return out


## the rooms' light, live lamp pool, and Procrastinator wheel (called each frame by the scene)
func update(sun_up: float, eye_world: Vector3 = Vector3(INF, INF, INF), dt: float = 0.0) -> void:
	if node == null:
		return
	# the kit pieces drop onto the floors under them once the case's colliders are in the physics space (a few frames in)
	if _snap_frames >= 0:
		_snap_frames += 1
		if _snap_frames >= 3 and node.is_inside_tree():
			stats["kit_snap"] = KitPiece.snap_all(node.get_world_3d().direct_space_state)
			print("MONASTERY_KIT_SNAP ", stats["kit_snap"])
			_snap_frames = -1
	KInteriorsLight.update_uniforms(node, sun_up * 1.4, 1.85 + 0.6 * (1.0 - sun_up), true, true)
	if vault != null and dt > 0.0:
		var lp_v := to_page(eye_world) if eye_world.x != INF else Vector3(INF, INF, INF)
		vault.call("update", dt, lp_v)
	if eye_world.x != INF:
		_lamp_accum += dt
		if _lamp_accum >= 0.25 or eye_world.distance_squared_to(_last_lamp_pos) > 4.0:
			_lamp_accum = 0.0
			_last_lamp_pos = eye_world
			_update_lamp_pool(eye_world, sun_up)


## THE ROOMS' FURNITURE CASTS NO SUN SHADOW (2026-12-29). It stands in closed rooms on the indoor layer, which the sun does not
## light, yet its 18,000 nodes were three quarters of the frame's 13,000 draws, in the sun's shadow maps. A room's shadowed
## lamps (two, _update_lamp_pool) still want the pieces about them, so those alone cast (_lamp_casters). What stands outdoors
## (the Debate Court's) casts as it did. Returns the nodes put to rest. (walk.gd's Longsong has all of them off)
const FURN_CELL := 8.0


func _quiet_furniture() -> int:
	var items := node.get_node_or_null("Items")
	if items == null:
		return 0
	var mo: Array = node.get_meta("origin", [0.0, 0.0, 0.0])
	var org := Vector3(float(mo[0]), float(mo[1]), float(mo[2]))
	var n := 0
	for ch: Node in items.get_children():
		var f := ch as MultiMeshInstance3D
		if f == null or not f.has_meta("furn_pts") or f.layers != KInteriorsLight.INDOOR_LAYER \
				or f.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			continue
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n += 1
		var seen := {}
		for p: Vector3 in (f.get_meta("furn_pts") as PackedVector3Array):
			var c := Vector3i(((p + org) / FURN_CELL).floor())
			if not seen.has(c):
				seen[c] = true
				if not _furn_cells.has(c):
					_furn_cells[c] = []
				(_furn_cells[c] as Array).append(f)
	return n


## the furniture within reach of the shadowed lamps casts, and what cast before and is not there any more stops
func _lamp_casters(lamps: Array) -> void:
	var now := {}
	for c_v: Variant in lamps:
		var c: Dictionary = c_v
		if not bool(c.get("shadow", false)):
			continue
		var r := Vector3.ONE * float(c["range"])
		var lo := Vector3i((((c["pos"] as Vector3) - r) / FURN_CELL).floor())
		var hi := Vector3i((((c["pos"] as Vector3) + r) / FURN_CELL).floor())
		for x in range(lo.x, hi.x + 1):
			for yy in range(lo.y, hi.y + 1):
				for z in range(lo.z, hi.z + 1):
					for f: MultiMeshInstance3D in _furn_cells.get(Vector3i(x, yy, z), []):
						now[f] = true
	for f_v: Variant in _furn_casting:
		if not now.has(f_v) and is_instance_valid(f_v):
			(f_v as MultiMeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for f_v: Variant in now:
		if not _furn_casting.has(f_v):
			(f_v as MultiMeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_furn_casting = now


func _setup_lamp_pool() -> void:
	var holder := Node3D.new()
	holder.name = "MonasteryLampPool"
	node.add_child(holder)
	_lamp_pool.clear()
	for i in range(LAMP_POOL_SIZE):
		var ol := OmniLight3D.new()
		ol.name = "MonLamp%02d" % i
		ol.visible = false
		ol.light_energy = 0.0
		ol.shadow_enabled = false
		ol.light_cull_mask = KInteriorsLight.INDOOR_LAYER | 1
		holder.add_child(ol)
		_lamp_pool.append(ol)


func _update_lamp_pool(eye_world: Vector3, sun_up: float) -> void:
	if _lamp_pool.is_empty() or imeta.is_empty():
		return
	var lp := to_page(eye_world)
	var rinfo := room_at(eye_world, 0.55)
	var rid := str(rinfo.get("id", ""))
	var in_vault := bool(rinfo.get("vault", false)) or lp.y < -9.5
	var Ldict: Dictionary = imeta.get("lights", {})
	var chosen := []
	var night_k := 1.0 - smoothstep(0.15, 0.72, sun_up)
	if in_vault:
		var pulse := 0.88 + 0.18 * sin(Time.get_ticks_msec() * 0.0012)
		var v_cand := []
		for vl_v: Variant in (Ldict.get("vault", []) as Array):
			var vl: Array = vl_v
			var vp := Vector3(float(vl[0]), float(vl[1]), float(vl[2]))
			var d := vp.distance_to(lp)
			if d <= 165.0:
				var col := KData.colour(str(vl[3]), true)
				var raw_k := float(vl[4])
				var raw_r := float(vl[5])
				var vfade := 1.0 - smoothstep(125.0, 165.0, d)
				var en := raw_k * 2.55 * (pulse if vp.y < -30.0 else 1.0) * vfade
				var rng := maxf(11.0, raw_r * 1.4)
				var score := (d + 3.5) / maxf(0.35, raw_k * (raw_r / 11.0))
				v_cand.append({"score": score, "pos": vp, "color": col, "energy": en, "range": rng, "shadow": false})
		v_cand.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["score"]) < float(b["score"]))
		for vi in range(mini(LAMP_POOL_SIZE, v_cand.size())):
			var vd: Dictionary = v_cand[vi]
			if vi < 2:
				vd["shadow"] = true
			chosen.append(vd)
	elif rid != "":
		var raw_c: Array = KInteriorsLight.pick_pool(imeta, {"at": [0.0, 0.0, 0.0], "ry": 0.0}, lp, rid, sun_up, LAMP_POOL_SIZE, 2)
		for rc_v: Variant in raw_c:
			var rc: Dictionary = rc_v
			chosen.append({
				"pos": rc["reg_pos"], "color": rc["color"], "energy": float(rc["energy"]),
				"range": float(rc["range"]), "shadow": bool(rc.get("shadow", false)), "lamp": str(rc.get("kind", "")) == "lamp",
			})
	else:
		var o_cand := []
		for rl_v: Variant in (Ldict.get("lamps", []) as Array):
			var rl: Array = rl_v
			if rl.size() < 6:
				continue
			var rp := Vector3(float(rl[0]), float(rl[1]), float(rl[2]))
			var ld2 := rp.distance_squared_to(lp)
			if ld2 > 110.0 * 110.0:
				continue
			var ld := sqrt(ld2)
			var ofade := 1.0 - smoothstep(80.0, 110.0, ld)
			var amp := float(rl[3])
			o_cand.append({
				"score": ld2 / maxf(0.35, amp), "pos": rp,
				"color": Color(1.0, 0.76, 0.44),
				"energy": amp * (0.65 + 1.1 * night_k) * ofade,
				"range": maxf(7.5, float(rl[4]) * 1.15), "shadow": false,
			})
		o_cand.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["score"]) < float(b["score"]))
		for oi in range(mini(LAMP_POOL_SIZE / 2, o_cand.size())):
			chosen.append(o_cand[oi])

	_lamp_casters(chosen.slice(0, _lamp_pool.size()))
	for i in range(_lamp_pool.size()):
		var ol := _lamp_pool[i] as OmniLight3D
		if i < chosen.size():
			var c: Dictionary = chosen[i]
			ol.position = c["pos"] as Vector3
			ol.light_color = c["color"] as Color
			ol.light_energy = float(c["energy"])
			ol.omni_range = float(c["range"])
			ol.omni_attenuation = 0.92 if in_vault else 1.55
			ol.light_specular = 0.14 if in_vault else 0.03
			# a room's lamps light its people too (they are on layer 1); a window's fill, 15 m of it, would show on the walls outside
			ol.light_cull_mask = (KInteriorsLight.INDOOR_LAYER | 1) if in_vault or bool(c.get("lamp", false)) else KInteriorsLight.INDOOR_LAYER
			ol.shadow_enabled = bool(c.get("shadow", false))
			ol.visible = true
		else:
			ol.visible = false
			ol.shadow_enabled = false
			ol.light_energy = 0.0


## Precompute a read-only meadow mask on the terrain grid (1 = unpaved, non-rock, non-building grass cell)
## so ov_sampler.gd can restore valley sward on the monastery's lawns, orchards, and gardens from worker threads.
func _build_meadow_mask() -> void:
	if gnx <= 0 or gnz <= 0 or grid.is_empty():
		return
	var mask := PackedByteArray()
	mask.resize(gnx * gnz)
	var g: Variant = node.get_meta("ground") if node.has_meta("ground") else null
	var mi: MeshInstance3D = g as MeshInstance3D if g is MeshInstance3D else ((g as Node3D).get_node_or_null("Terrain") as MeshInstance3D if g is Node3D else null)
	var pz := PackedByteArray()
	var ar := PackedByteArray()
	if mi != null and mi.has_meta("grid"):
		var gd: Dictionary = mi.get_meta("grid")
		pz = gd.get("pz", PackedByteArray())
		ar = gd.get("ar", PackedByteArray())
	for j in range(gnz):
		for i in range(gnx):
			var s := j * gnx + i
			var is_m := true
			if pz.size() == gnx * gnz * 4:
				if pz[s * 4] > 40 or pz[s * 4 + 1] > 40:
					is_m = false
			if is_m and ar.size() == gnx * gnz * 4:
				if ar[s * 4 + 3] > 90:
					is_m = false
			mask[s] = 1 if is_m else 0
	# Clear every room/building footprint (with 1.5 m margin)
	for r_v: Variant in (imeta.get("rooms", []) as Array):
		var r: Dictionary = r_v
		if bool(r.get("vault", false)):
			continue
		var b: Array = r.get("box", [])
		if b.size() != 6:
			continue
		var i0 := clampi(int(floor((float(b[0]) - 1.5 - gx0) / gstep)), 0, gnx - 1)
		var i1 := clampi(int(ceil((float(b[3]) + 1.5 - gx0) / gstep)), 0, gnx - 1)
		var j0 := clampi(int(floor((float(b[2]) - 1.5 - gz0) / gstep)), 0, gnz - 1)
		var j1 := clampi(int(ceil((float(b[5]) + 1.5 - gz0) / gstep)), 0, gnz - 1)
		for jj in range(j0, j1 + 1):
			for ii in range(i0, i1 + 1):
				mask[jj * gnx + ii] = 0
	_meadow_mask = mask


func is_meadow_world(x: float, z: float) -> bool:
	if _meadow_mask.is_empty():
		return false
	var p := to_page(Vector3(x, y, z))
	var i := int(roundf((p.x - gx0) / gstep))
	var j := int(roundf((p.z - gz0) / gstep))
	if i < 0 or i >= gnx or j < 0 or j >= gnz:
		return false
	return _meadow_mask[j * gnx + i] == 1

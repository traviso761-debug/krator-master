extends RefCounted
## Qiblai's eight grand chapels and the History Monks' two houses, lit (`res://grand_chapels.tscn`;
## kits/qiblai/PLAN-GRAND-CHAPELS.md sections 10 and 11).
##
## The eight stand in a row, a spoke a place, their doors to the south (+z); behind each, 120 m north, stands its hall:
## the chapels' own walls are still solid (the plan's step G3), so a hall is entered on its own, as the kit's page draws it.
## Everything comes from three exports of the kit (kits/xanadu/tools/godot_chapels.py --packs):
##   data/qiblai/chapels/kits/xanadu-temples.glb   the chapels (xa_temple_grand#spoke) and halls (xa_temple_grand_hall#spoke)
##   data/qiblai/chapels/props/catalog-props.glb   the catalog pieces a hall's layout places
##   data/qiblai/chapels/chapels.json              the layout, the lights and the Library's shelves, as records
##
## Lighting: the sun and the sky's ambient light reach layer 1 only (KratorKitLighting.configure_exterior_sun). A hall's
## inside faces and its furniture are on the indoor layer with the interior shader (no sun, no sky: KratorKitLighting's room
## ambience, which follows the sun's height), and every lamp, wheel, wall of lamps, shaft of daylight and beacon is a light
## from the hall's own record (KratorTempleLights). `update()` runs them from the sky's clock.

const KitLighting := preload("res://krator/kit_lighting.gd")
const TempleLights := preload("res://krator/temple_lights.gd")

const DATA := "res://data/qiblai/chapels"
const KIT := "xanadu-temples"
const COL := "catalog-props"
const PITCH := 52.0      # between two chapels along the row
const HALL_Z := -120.0   # a hall's origin, north of its chapel
const WALL_T := 0.7

var doc: Dictionary = {}
var kit_rig: Dictionary = {}
var chapels: Array = []     # {order, name, x, hall: Vector3, chapel: Vector3, rig_hall, rig_out, rec}
var pane_mats: Array = []   # the halls' window panes: white with the day, a dim warm glass by night
var window_mats: Array = []   # the chapels' window panes from the street: dark glass by day, the lamps' glow by night
var stats := {"chapels": 0, "halls": 0, "pieces": 0, "missing": [], "lights": 0, "flames": 0, "indoor_tris": 0, "colliders": 0, "error": ""}


## a building's place in the row: the eight chapels by spoke, then the Order's two houses (kits/xanadu/extra/88we)
static func row_x(slot: int, count := 10) -> float:
	return (float(slot) - float(count - 1) * 0.5) * PITCH


func build(host: Node3D) -> void:
	var d: Variant = KData.read_json(DATA + "/chapels.json")
	if not (d is Dictionary):
		stats["error"] = "chapels.json not read"
		return
	doc = d
	var town_root: Node3D = host.get("town_root")
	var interiors_root: Node3D = host.get("interiors_root")
	var body: StaticBody3D = host.get("static_body")
	var floor_y := float(doc.get("hallFloor", 0.3))
	var n_all := (doc["chapels"] as Array).size()

	# ---- the chapels, as kit lots (their doors, their generic window glow and their colliders are the kit's)
	var lots: Array = []
	for c_v: Variant in (doc["chapels"] as Array):
		var c: Dictionary = c_v
		var ch: Dictionary = c["chapel"]
		var lot: Dictionary = ch["lot"]
		var x := row_x(int(c["slot"]), n_all)
		lots.append({"id": "qb_grand_%s" % str(c["key"]), "kit": KIT, "key": str(ch["key"]), "v": int(ch["v"]),
			"x": x, "y": 0.0, "z": 0.0, "ry": 0.0, "w": float(lot["w"]), "d": float(lot["d"]), "h": float(ch["top"])})
	host.call("place_multidir_kit_lots", {KIT: DATA + "/kits"}, lots, "GrandChapels")
	# the chapels are solid, so the kit's generic room lights would burn inside stone: the records' own lights stand outside
	# (porch lanterns, a crown's lantern, the beacon), and the window panes glow by night
	for n: Node in town_root.get_children():
		if not str(n.name).begins_with("GrandChapels_"):
			continue
		var ln := n.get_node_or_null("Lights")
		if ln != null:
			ln.queue_free()
		if n.has_meta("lighting_rig"):
			n.remove_meta("lighting_rig")
		for m: Node in n.find_children("*", "GeometryInstance3D", true, false):
			var mesh: Mesh = (m as MultiMeshInstance3D).multimesh.mesh if m is MultiMeshInstance3D and (m as MultiMeshInstance3D).multimesh != null else ((m as MeshInstance3D).mesh if m is MeshInstance3D else null)
			if mesh == null:
				continue
			for si in mesh.get_surface_count():
				var sm: Material = mesh.surface_get_material(si)
				if sm is BaseMaterial3D and (sm as BaseMaterial3D).shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED and (sm as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and not window_mats.has(sm):
					window_mats.append(sm)

	# ---- the halls: the kit's prototypes split into outside and inside faces
	var city := KratorMultikitCity.new(DATA + "/kits", KIT)
	city.enable_lighting = false
	for c_v: Variant in (doc["chapels"] as Array):
		var hd: Dictionary = (c_v as Dictionary)["hall"]
		city.only_protos["%s:%s#%d" % [KIT, str(hd["key"]), int(hd["v"])]] = true
	if not city.ensure_kit(KIT):
		stats["error"] = "the kit pack did not load: " + DATA + "/kits/" + KIT + ".glb"
		return
	kit_rig = KitLighting.create_rig(interiors_root, "HallRoomLight")
	var loader := KratorVehiclesLoader.new(DATA + "/props")
	for k_v: Variant in (doc.get("keys", []) as Array):
		loader.only_protos["%s:%s#0" % [COL, str(k_v)]] = true
	var have_props := loader.ensure_collection(COL)
	if not have_props:
		stats["error"] = "the props pack did not load"

	for c_v: Variant in (doc["chapels"] as Array):
		var c: Dictionary = c_v
		var x := row_x(int(c["slot"]), n_all)
		var origin := Vector3(x, 0.0, HALL_Z)
		var hall: Dictionary = c["hall"]
		var node := Node3D.new()
		node.name = "Hall_%s" % str(c["key"])
		node.position = origin
		interiors_root.add_child(node)
		var pid := "%s:%s#%d" % [KIT, str(hall["key"]), int(hall["v"])]
		var bounds := AABB(Vector3(-11.0, 0.0, -34.0), Vector3(22.0, 15.0, 52.0))
		if city.protos.has(pid):
			var P: Dictionary = city.protos[pid]
			var lmeta: Dictionary = (P.get("meta", {}) as Dictionary).get("lighting", {})
			var b: Array = lmeta.get("bounds", [])
			if b.size() >= 6:
				bounds = AABB(Vector3(float(b[0]), float(b[1]), float(b[2])), Vector3(float(b[3]) - float(b[0]), float(b[4]) - float(b[1]), float(b[5]) - float(b[2])))
			_add_shell(node, P.get("surfaces", []), hall, floor_y, bool(c.get("electric", false)))
			stats["halls"] += 1
		if have_props:
			_add_pieces(host, node, origin, loader, hall.get("pieces", []), floor_y, body)
		_add_colliders(host, origin, hall, floor_y, body)
		# the lights
		var L: Dictionary = c["lights"]
		var rig_hall := TempleLights.build(node, {"hall": L.get("hall", []), "flames": L.get("flames", [])}, Transform3D.IDENTITY,
			{"name": "Lights", "floor_y": floor_y, "bounds": bounds})
		# the hall's bounced light where the look asks for it (photo, --voxel-gi): baked from the hall's own shell
		KitLighting.look_voxel_gi(node, [bounds.position.x, bounds.position.y, bounds.position.z, bounds.end.x, bounds.end.y, bounds.end.z], node)
		var ch: Dictionary = c["chapel"]
		var lot: Dictionary = ch["lot"]
		var out_holder := Node3D.new()
		out_holder.name = "ChapelLights_%s" % str(c["key"])
		out_holder.position = Vector3(x, 0.0, 0.0)
		town_root.add_child(out_holder)
		var rig_out := TempleLights.build(out_holder, {"outside": L.get("outside", [])}, Transform3D.IDENTITY,
			{"name": "Lights", "bounds": AABB(Vector3(-float(lot["w"]) * 0.5, 0.0, -float(lot["d"]) * 0.5), Vector3(float(lot["w"]), float(ch["top"]), float(lot["d"])))})
		stats["lights"] += (rig_hall["lights"] as Array).size() + (rig_out["lights"] as Array).size()
		stats["flames"] += int(rig_hall["flames"])
		chapels.append({"order": str(c["key"]), "colour": str(c["colour"]), "name": str(c["name"]), "monks": str(c["monks"]), "x": x,
			"hall": origin, "chapel": Vector3(x, 0.0, 0.0), "rig_hall": rig_hall, "rig_out": rig_out, "rec": c, "floor_y": floor_y})
		stats["chapels"] += 1


## A hall's shell: the faces inside its rooms go to the indoor layer under the interior shader, the rest stay outside.
## The rooms are the record's own (the nave, the sanctum and the portal between them), so a wall's inner face is indoors and
## its outer face is not; KratorKitLighting.split_indoor_surface reads the pack's estimated box, which a hall of two widths
## does not fit.
func _add_shell(node: Node3D, surfs: Array, hall: Dictionary, floor_y: float, electric: bool) -> void:
	var rooms := _room_boxes(hall, floor_y)
	var room_u := float(kit_rig["u_elec"]) if electric else float(kit_rig["u_trad"])
	for si in surfs.size():
		var surf: Dictionary = surfs[si]
		var arrays: Array = surf.get("arrays", [])
		if arrays.is_empty():
			continue
		var mat: Material = surf.get("material", null)
		var glow := bool(surf.get("glass", false)) or bool(surf.get("emissive", false)) or _glows(mat)
		if bool(surf.get("glass", false)) and mat is BaseMaterial3D:
			mat = (mat as BaseMaterial3D).duplicate()   # this hall's panes follow the sky (update)
			(mat as BaseMaterial3D).vertex_color_is_srgb = true   # the Light Wall's glass keeps its Orders' colours
			pane_mats.append(mat)
		var V: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var has_idx: bool = arrays[Mesh.ARRAY_INDEX] is PackedInt32Array and (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() > 0
		var IDX: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if has_idx else PackedInt32Array()
		var n_tri := int(IDX.size() / 3) if has_idx else int(V.size() / 3)
		var ext_idx := PackedInt32Array()
		var ind_idx := PackedInt32Array()
		if glow:
			ext_idx = IDX if has_idx else PackedInt32Array(range(V.size()))
		else:
			for ti in n_tri:
				var i0 := IDX[ti * 3] if has_idx else ti * 3
				var i1 := IDX[ti * 3 + 1] if has_idx else ti * 3 + 1
				var i2 := IDX[ti * 3 + 2] if has_idx else ti * 3 + 2
				var c := (V[i0] + V[i1] + V[i2]) / 3.0
				var inside := false
				for r: AABB in rooms:
					if r.has_point(c):
						inside = true
						break
				if inside:
					ind_idx.append(i0); ind_idx.append(i1); ind_idx.append(i2)
				else:
					ext_idx.append(i0); ext_idx.append(i1); ext_idx.append(i2)
		if ext_idx.size() > 0:
			var ea := arrays.duplicate()
			ea[Mesh.ARRAY_INDEX] = ext_idx
			var em := ArrayMesh.new()
			em.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ea)
			if mat != null:
				em.surface_set_material(0, mat)
			var mi := MeshInstance3D.new()
			mi.name = "ext_%d" % si
			mi.layers = 3 if glow else 1
			mi.mesh = em
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if glow else GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			node.add_child(mi)
		if ind_idx.size() > 0:
			var ia := arrays.duplicate()
			ia[Mesh.ARRAY_INDEX] = ind_idx
			var uv2 := PackedVector2Array()
			uv2.resize(V.size())
			uv2.fill(Vector2(room_u, 0.0))
			ia[Mesh.ARRAY_TEX_UV2] = uv2
			var im := ArrayMesh.new()
			im.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ia)
			var sm := KitLighting.make_indoor_shader_material(mat, kit_rig["room_tex"], kit_rig["indoor_mats"])
			sm.set_shader_parameter("use_corner_ao", false)
			im.surface_set_material(0, sm)
			var imi := MeshInstance3D.new()
			imi.name = "ind_%d" % si
			imi.layers = KitLighting.INDOOR_LAYER
			imi.mesh = im
			# a hall's columns throw the chandelier's and the shaft's shadows; a wall of 365 lamps does not need to
			imi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if n_tri <= 35000 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.add_child(imi)
			stats["indoor_tris"] += int(ind_idx.size() / 3)


## The hall's rooms as boxes in its own frame: the nave, the sanctum, and the passage of the portal between them.
func _room_boxes(hall: Dictionary, floor_y: float) -> Array:
	var e := 0.04
	var out: Array = []
	var N: Dictionary = hall["nave"]
	var A: Dictionary = hall["sanctum"]
	for R: Dictionary in [N, A]:
		out.append(AABB(Vector3(float(R["x0"]) - e, floor_y - e, float(R["z0"]) - e),
			Vector3(float(R["x1"]) - float(R["x0"]) + 2.0 * e, float(R["h"]) + 2.0 * e, float(R["z1"]) - float(R["z0"]) + 2.0 * e)))
	var P: Dictionary = hall["portal"]
	var pw := float(P["w"])
	out.append(AABB(Vector3(-pw * 0.5 - e, floor_y - e, float(A["z1"]) - e), Vector3(pw + 2.0 * e, float(P["h"]) + 2.0 * e, float(N["z0"]) - float(A["z1"]) + 2.0 * e)))
	return out


## The catalog pieces of a hall's layout: one MultiMesh a piece a hall, indoors, under the interior shader.
func _add_pieces(host: Node3D, node: Node3D, origin: Vector3, loader: KratorVehiclesLoader, pieces: Array, floor_y: float, body: StaticBody3D) -> void:
	var by_key := {}
	for r_v: Variant in pieces:
		var r: Dictionary = r_v
		var k := str(r["key"])
		if not by_key.has(k):
			by_key[k] = []
		(by_key[k] as Array).append(Transform3D(Basis(Vector3.UP, float(r.get("ry", 0.0))), Vector3(float(r["x"]), floor_y + float(r["y"]), float(r["z"]))))
	for k: String in by_key.keys():
		var P: Dictionary = loader.get_proto(COL, k, 0)
		if P.is_empty():
			if not (stats["missing"] as Array).has(k):
				(stats["missing"] as Array).append(k)
			continue
		var xfs: Array = by_key[k]
		var si := 0
		for s_v: Variant in (P["surfaces"] as Array):
			var am: ArrayMesh = (s_v as Dictionary)["array_mesh"]
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = am
			mm.instance_count = xfs.size()
			for i in range(xfs.size()):
				mm.set_instance_transform(i, xfs[i])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_s%d" % [k, si]
			mmi.multimesh = mm
			var src: Material = am.surface_get_material(0) if am.get_surface_count() > 0 else null
			if _glows(src):
				mmi.layers = 3   # a lamp's flame keeps its own unlit material
			else:
				var sm := KitLighting.make_indoor_shader_material(src, kit_rig["room_tex"], kit_rig["indoor_mats"])
				sm.set_shader_parameter("use_corner_ao", false)
				mmi.material_override = sm
				mmi.layers = KitLighting.INDOOR_LAYER
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.visibility_range_end = 180.0
			node.add_child(mmi)
			si += 1
		stats["pieces"] += xfs.size()
		# a box a piece that stands on the floor in the way; what hangs, and what is walked on, has none
		var m: Dictionary = P["meta"]
		var sz := Vector3(maxf(0.2, float(m.get("w", 1.0))), float(m.get("h", 1.0)), maxf(0.2, float(m.get("d", 1.0))))
		if sz.y < 0.45:
			continue
		for xf_v: Variant in xfs:
			var xf: Transform3D = xf_v
			if xf.origin.y > floor_y + 1.2:
				continue
			host.call("add_box_collider", origin + xf.origin + Vector3(0.0, sz.y * 0.5, 0.0), sz, xf.basis.get_euler().y, body)
			stats["colliders"] += 1


func _glows(m: Material) -> bool:
	if m is BaseMaterial3D:
		var b := m as BaseMaterial3D
		return b.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED or (b.emission_enabled and b.emission_energy_multiplier > 0.2)
	if m is ShaderMaterial:
		var s := m as ShaderMaterial
		var un: Variant = s.get_shader_parameter("unlit")
		var em: Variant = s.get_shader_parameter("emission")
		return (un is bool and bool(un)) or (em is Vector3 and (em as Vector3).length() > 0.2) or (em is Color and (em as Color).v > 0.2)
	return false


## A hall's walls, floor and columns as volumes: the walls gapped at the street door and at the sanctum's portal.
func _add_colliders(host: Node3D, o: Vector3, hall: Dictionary, floor_y: float, body: StaticBody3D) -> void:
	var N: Dictionary = hall["nave"]
	var A: Dictionary = hall["sanctum"]
	var door: Dictionary = hall["door"]
	var portal: Dictionary = hall["portal"]
	var t := WALL_T
	var nx0 := float(N["x0"]); var nx1 := float(N["x1"]); var nz0 := float(N["z0"]); var nz1 := float(N["z1"]); var nh := float(N["h"])
	var ax0 := float(A["x0"]); var ax1 := float(A["x1"]); var az0 := float(A["z0"]); var az1 := float(A["z1"]); var ah := float(A["h"])
	var x0 := minf(nx0, ax0) - t; var x1 := maxf(nx1, ax1) + t
	var boxes: Array = []   # [cx, cy, cz, sx, sy, sz]
	# the podium the hall stands on, its top the floor
	boxes.append([(x0 + x1) * 0.5, floor_y - 0.5, (az0 - t + nz1 + t) * 0.5, x1 - x0, 1.0, (nz1 + t) - (az0 - t)])
	var fy := floor_y
	# the nave's side walls and the sanctum's side and back walls
	boxes.append([nx0 - t * 0.5, fy + nh * 0.5, (nz0 + nz1) * 0.5, t, nh, nz1 - nz0 + 2.0 * t])
	boxes.append([nx1 + t * 0.5, fy + nh * 0.5, (nz0 + nz1) * 0.5, t, nh, nz1 - nz0 + 2.0 * t])
	boxes.append([ax0 - t * 0.5, fy + ah * 0.5, (az0 + az1) * 0.5, t, ah, az1 - az0 + 2.0 * t])
	boxes.append([ax1 + t * 0.5, fy + ah * 0.5, (az0 + az1) * 0.5, t, ah, az1 - az0 + 2.0 * t])
	boxes.append([(ax0 + ax1) * 0.5, fy + ah * 0.5, az0 - t * 0.5, ax1 - ax0 + 2.0 * t, ah, t])
	# the front wall, either side of the street door, and over it
	var dw := float(door["w"]); var dh := float(door["h"])
	for s: float in [-1.0, 1.0]:
		var a := dw * 0.5; var b := (nx1 if s > 0.0 else -nx0) + t
		boxes.append([s * (a + b) * 0.5, fy + nh * 0.5, nz1 + t * 0.5, b - a, nh, t])
	boxes.append([0.0, fy + dh + (nh - dh) * 0.5, nz1 + t * 0.5, dw, nh - dh, t])
	# the wall between the nave and the sanctum, either side of the portal
	var pw := float(portal["w"]); var wz := (az1 + nz0) * 0.5; var wt := maxf(0.3, nz0 - az1)
	for s2: float in [-1.0, 1.0]:
		var a2 := pw * 0.5; var b2 := maxf(nx1, ax1) + t
		if b2 - a2 > 0.05:
			boxes.append([s2 * (a2 + b2) * 0.5, fy + maxf(nh, ah) * 0.5, wz, b2 - a2, maxf(nh, ah), wt])
	for bx_v: Variant in boxes:
		var bx: Array = bx_v
		host.call("add_box_collider", o + Vector3(float(bx[0]), float(bx[1]), float(bx[2])), Vector3(float(bx[3]), float(bx[4]), float(bx[5])), 0.0, body)
		stats["colliders"] += 1
	# the columns
	for c_v: Variant in (hall.get("cols", []) as Array):
		var c: Array = c_v
		var cs := CollisionShape3D.new()
		var cy := CylinderShape3D.new()
		cy.radius = float(c[2]) + 0.05
		cy.height = float(c[3])
		cs.shape = cy
		cs.position = o + Vector3(float(c[0]), fy + float(c[3]) * 0.5, float(c[1]))
		body.add_child(cs)
		stats["colliders"] += 1
	# a library's gallery: each walk a deck with a rail at its open edge, each flight a ramp up to it
	for w_v: Variant in (hall.get("walks", []) as Array):
		var w: Array = w_v
		var wx0 := float(w[0]); var wx1 := float(w[1]); var wy := fy + float(w[2]); var wz0 := float(w[3]); var wz1 := float(w[4])
		host.call("add_box_collider", o + Vector3((wx0 + wx1) * 0.5, wy - 0.12, (wz0 + wz1) * 0.5), Vector3(wx1 - wx0, 0.24, wz1 - wz0), 0.0, body)
		stats["colliders"] += 1
		if wx1 - wx0 < 3.0:   # a side walk: the rail on the side away from its wall
			var rx := wx0 if absf(wx0) < absf(wx1) else wx1
			host.call("add_box_collider", o + Vector3(rx, wy + 0.5, (wz0 + wz1) * 0.5), Vector3(0.08, 1.0, wz1 - wz0), 0.0, body)
			stats["colliders"] += 1
	for s_v: Variant in (hall.get("stairs", []) as Array):
		var st: Array = s_v
		var sx0 := float(st[0]); var sx1 := float(st[1]); var sz0 := float(st[2]); var sz1 := float(st[3]); var sy1 := float(st[4])
		var srun := sz1 - sz0
		var sl := atan2(sy1, srun)
		var sc := CollisionShape3D.new()
		var sb := BoxShape3D.new()
		sb.size = Vector3(sx1 - sx0, 0.24, Vector2(srun, sy1).length() + 0.3)
		sc.shape = sb
		# rising toward +z: the box's +z end is the higher one
		sc.transform = Transform3D(Basis(Vector3.RIGHT, -sl), o + Vector3((sx0 + sx1) * 0.5, fy + sy1 * 0.5 - 0.12 * cos(sl), (sz0 + sz1) * 0.5))
		body.add_child(sc)
		stats["colliders"] += 1
	# a ramp from the street to the door's sill
	var ramp := CollisionShape3D.new()
	var rb := BoxShape3D.new()
	var run := 2.4
	var slope := atan2(floor_y, run)
	rb.size = Vector3(dw + 1.2, 0.2, Vector2(run, floor_y).length())
	ramp.shape = rb
	ramp.transform = Transform3D(Basis(Vector3.RIGHT, slope), o + Vector3(0.0, floor_y * 0.5 - 0.1 * cos(slope), nz1 + t + run * 0.5))
	body.add_child(ramp)
	stats["colliders"] += 1


## Run every light from the sky's clock. Returns {lights_on, lamps_on, day, night, noon}.
func update(sun_alt_rad: float, hour: float, t: float, cam_pos: Vector3) -> Dictionary:
	var on := 0
	var lamps := 0
	var last := {"day": 0.0, "night": 0.0, "noon": 0.0}
	for e_v: Variant in chapels:
		var e: Dictionary = e_v
		for rk: String in ["rig_hall", "rig_out"]:
			var r: Dictionary = TempleLights.update(e[rk], sun_alt_rad, hour, t, cam_pos)
			on += int(r["active"])
			lamps += int(r["lamps"])
			last = r
	# a pane seen from inside: the day's white light, or by night a dim glass holding the lamps' colour
	var d := float(last["day"])
	var pane := Color(0.10, 0.075, 0.045).lerp(Color(1.0, 0.97, 0.9), d)
	for m_v: Variant in pane_mats:
		var pm := m_v as BaseMaterial3D
		pm.albedo_color = Color(pane.r, pane.g, pane.b, 0.92)   # times the pane's own colour (the Light Wall's glass)
		pm.emission_enabled = false
	# a chapel's pane from the street: grey glass by day, by night the glow of the lamps behind it
	var wn := float(last["night"])
	var wcol := Color(0.16, 0.18, 0.21).lerp(Color(1.0, 0.70, 0.36) * 0.62, wn)
	for w_v: Variant in window_mats:
		var wm := w_v as BaseMaterial3D
		wm.albedo_color = Color(wcol.r, wcol.g, wcol.b, 0.95)
		wm.emission_enabled = false
	if not kit_rig.is_empty():
		KitLighting.update_rig(kit_rig, cam_pos, sun_alt_rad, KitLighting.MODE_AUTO, t)
	return {"lights_on": on, "lamps_on": lamps, "day": float(last["day"]), "night": float(last["night"]), "noon": float(last["noon"])}


## The Library's shelf within reach of a point in the world, or {} (a book of lore is read at each shelf).
func shelf_near(p: Vector3, reach := 1.4) -> Dictionary:
	for e_v: Variant in chapels:
		var e: Dictionary = e_v
		var o: Vector3 = e["hall"]
		for s_v: Variant in (((e["rec"] as Dictionary)["hall"] as Dictionary).get("shelves", []) as Array):
			var s: Dictionary = s_v
			var rd: Array = s["read"]
			if Vector2(p.x - o.x - float(rd[0]), p.z - o.z - float(rd[1])).length() <= reach and absf(p.y - float(e["floor_y"]) - float(s.get("y", 0.0))) < 1.7:
				return s
	return {}

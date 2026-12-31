extends RefCounted
## BESPOKE SCULPTED ARCHITECTURAL & BATHHOUSE HERO PROPS FOR MĀITI-PHĀUNTAN (2026-12-30).
## Craft discipline:
##   - Smooth tapered curved-hull vessels (noble_launch & smugglers_skiff), open-ring armillary
##     astrolabe, equatorial brass telescope, recessed arched chevron Salsabil waterfall, circular
##     spoked brass diverter handwheels, glowing pierced brass incense braziers, and organic
##     columnar Xanadui cypresses!
##   - ZERO horizontal cyl(): horizontal pipes use k.pipe_h() / k.bx() only!
##   - STRICT ZERO ENGLISH IN 3D!

const MeshyProp := preload("res://xanadu/xa_meshy_prop.gd")
const CdFlow := preload("res://citadel/cd_flow.gd")
const KitFountains := preload("res://krator/kit_fountains.gd")
const KWaterBake := preload("res://krator/water_bake.gd")

## Canonical carved brass pressure/temperature dial bezel with iron indicator needle (ZERO modern English/sans-serif!).
static func num_medallion(parent: Node3D, pos: Vector3, rot_deg: Vector3, _txt: String, layer_mask: int, _fg := Color(0.98, 0.88, 0.48), scale_k := 1.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)
	# Turquoise enamel dial face
	var plate := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.21 * scale_k; pm.bottom_radius = 0.23 * scale_k; pm.height = 0.032; pm.radial_segments = 16
	plate.mesh = pm
	plate.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	plate.layers = layer_mask
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.14, 0.34, 0.36)
	sm.metallic = 0.38; sm.roughness = 0.36
	plate.material_override = sm
	root.add_child(plate)
	# Burnished gold outer bezel ring
	var rim := MeshInstance3D.new()
	var rm := CylinderMesh.new()
	rm.top_radius = 0.26 * scale_k; rm.bottom_radius = 0.26 * scale_k; rm.height = 0.024; rm.radial_segments = 16
	rim.mesh = rm
	rim.position = Vector3(0.0, 0.0, -0.008)
	rim.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	rim.layers = layer_mask
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.84, 0.64, 0.26)
	rmat.metallic = 0.88; rmat.roughness = 0.24
	rim.material_override = rmat
	root.add_child(rim)
	# Raised brass dial hand & cardinal bronze tick pips (diegetic analog dial — zero modern Western digits!)
	var hand := MeshInstance3D.new()
	var hm := BoxMesh.new()
	hm.size = Vector3(0.028 * scale_k, 0.16 * scale_k, 0.02)
	hand.mesh = hm
	hand.position = Vector3(0.03 * scale_k, 0.04 * scale_k, 0.024)
	hand.rotation_degrees = Vector3(0.0, 0.0, -34.0)
	hand.layers = layer_mask
	hand.material_override = rmat
	root.add_child(hand)
	for ti in 4:
		var a := float(ti) * PI * 0.5
		var pip := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.032 * scale_k, 0.032 * scale_k, 0.02)
		pip.mesh = bm
		pip.position = Vector3(cos(a) * 0.165 * scale_k, sin(a) * 0.165 * scale_k, 0.022)
		pip.layers = layer_mask
		pip.material_override = rmat
		root.add_child(pip)
	return root


## Carved Turquoise & Gilt Fountain-Wheel Rosette Crest (strictly reserved for Pishtaq & Grand Hammam axis!).
static func fountain_emblem(k: RefCounted, pos: Vector3, axis := "z", radius := 0.85, face_sign := 1.0) -> void:
	var n := 8
	if axis == "z":
		k.call("bx", "mb.brass",  pos, Vector3(radius * 1.48, radius * 1.48, 0.08), false)
		k.call("bx", "mb.kashi",  pos + Vector3(0, 0, face_sign * 0.045), Vector3(radius * 1.24, radius * 1.24, 0.05), false)
		k.call("bx", "mb.gilt",   pos + Vector3(0, 0, face_sign * 0.080), Vector3(radius * 0.56, radius * 0.56, 0.04), false)
		k.call("bx", "mb.jade",   pos + Vector3(0, 0, face_sign * 0.110), Vector3(radius * 0.24, radius * 0.24, 0.03), false)
		for i in n:
			var a := TAU * float(i) / float(n)
			k.call("bx", "mb.gilt", pos + Vector3(cos(a) * radius * 0.82, sin(a) * radius * 0.82, face_sign * 0.05), Vector3(0.12, 0.12, 0.06), false)
	else:
		k.call("bx", "mb.brass",  pos, Vector3(0.08, radius * 1.48, radius * 1.48), false)
		k.call("bx", "mb.kashi",  pos + Vector3(face_sign * 0.045, 0, 0), Vector3(0.05, radius * 1.24, radius * 1.24), false)
		k.call("bx", "mb.gilt",   pos + Vector3(face_sign * 0.080, 0, 0), Vector3(0.04, radius * 0.56, radius * 0.56), false)
		k.call("bx", "mb.jade",   pos + Vector3(face_sign * 0.110, 0, 0), Vector3(0.03, radius * 0.24, radius * 0.24), false)
		for i in n:
			var a := TAU * float(i) / float(n)
			k.call("bx", "mb.gilt", pos + Vector3(face_sign * 0.05, sin(a) * radius * 0.82, cos(a) * radius * 0.82), Vector3(0.06, 0.12, 0.12), false)


## Bold suspended pierced-brass octagonal lantern (r >= 0.036 m rod + ceiling collar — NEVER floats!).
static func hanging_lantern(k: RefCounted, pos: Vector3, ceil_y: float, glow_key := "mb.glow.amber") -> void:
	var rod_h := maxf(0.25, ceil_y - (pos.y + 0.34))
	k.call("cyl", "mb.brass",  Vector3(pos.x, ceil_y - 0.05, pos.z), 0.14, 0.10, 10, false)
	k.call("cyl", "mb.brass",  Vector3(pos.x, pos.y + 0.34 + rod_h * 0.5, pos.z), 0.036, rod_h, 8, false)
	k.call("cyl", "mb.gilt",   pos + Vector3(0, 0.36, 0), 0.16, 0.09, 8, false)
	k.call("cyl", "mb.brass",  pos + Vector3(0, 0.26, 0), 0.28, 0.12, 8, false)
	k.call("cyl", glow_key,    pos,                       0.20, 0.38, 8, false)
	k.call("cyl", "mb.brass",  pos - Vector3(0, 0.24, 0), 0.24, 0.09, 8, false)
	k.call("cyl", "mb.gilt",   pos - Vector3(0, 0.36, 0), 0.06, 0.18, 8, false)
	for i in 4:
		var a := float(i) * PI * 0.5 + PI * 0.25
		k.call("cyl", "mb.bronze.d", pos + Vector3(cos(a) * 0.23, 0.0, sin(a) * 0.23), 0.022, 0.42, 6, false)


## Sculpted Pierced-Brass Pedestal Incense & Charcoal Brazier with Glowing Coals (replaces plain drum stumps!).
static func incense_brazier(k: RefCounted, pos: Vector3, glow_key := "mb.glow.amber", scale_k := 1.0) -> void:
	var prof: Array[Vector2] = [
		Vector2(0.30 * scale_k, 0.00),
		Vector2(0.26 * scale_k, 0.12 * scale_k),
		Vector2(0.11 * scale_k, 0.42 * scale_k),
		Vector2(0.14 * scale_k, 0.68 * scale_k),
		Vector2(0.34 * scale_k, 0.88 * scale_k),
		Vector2(0.38 * scale_k, 1.02 * scale_k),
		Vector2(0.30 * scale_k, 1.04 * scale_k),
	]
	k.call("lathe_at", "mb.bronze.d", Vector2(pos.x, pos.z), prof, 14, pos.y)
	k.call("sol_cyl", pos + Vector3(0.0, 0.62 * scale_k, 0.0), 0.42 * scale_k, 1.24 * scale_k)
	k.call("cyl", "mb.gilt", pos + Vector3(0, 1.03 * scale_k, 0), 0.37 * scale_k, 0.06 * scale_k, 14, false)
	k.call("cyl", glow_key,  pos + Vector3(0, 1.06 * scale_k, 0), 0.26 * scale_k, 0.10 * scale_k, 12, false)
	for i in 6:
		var a := TAU * float(i) / 6.0
		k.call("bx", "mb.brass", pos + Vector3(cos(a) * 0.32 * scale_k, 1.14 * scale_k, sin(a) * 0.32 * scale_k), Vector3(0.05, 0.18, 0.05) * scale_k, false)


## Iconic `xanadu_court_lamp_tree` (h = 3.2 m): fluted brass trunk branching into 5 glowing amber globes!
static func lamp_tree(k: RefCounted, pos: Vector3) -> void:
	k.call("cyl", "mb.verdigris", pos + Vector3(0, 0.18, 0), 0.44, 0.36, 12, true)
	k.call("cyl", "mb.brass",     pos + Vector3(0, 0.42, 0), 0.28, 0.14, 12, false)
	k.call("cyl", "mb.brass",     pos + Vector3(0, 1.72, 0), 0.09, 2.52, 10, true)
	k.call("cyl", "mb.gilt",      pos + Vector3(0, 3.04, 0), 0.22, 0.16, 12, false)
	k.call("cyl", "mb.glow.amber",pos + Vector3(0, 3.30, 0), 0.19, 0.34, 12, false)
	k.call("cyl", "mb.gilt",      pos + Vector3(0, 3.52, 0), 0.08, 0.14, 8, false)
	for i in 4:
		var a := float(i) * PI * 0.5 + PI * 0.25
		var dx := cos(a) * 0.52; var dz := sin(a) * 0.52
		var by := 2.38 if i % 2 == 0 else 2.66
		k.call("bx",  "mb.brass",     pos + Vector3(dx * 0.5, by, dz * 0.5), Vector3(absf(dx) + 0.08, 0.07, absf(dz) + 0.08), false)
		k.call("cyl", "mb.gilt",      pos + Vector3(dx, by + 0.12, dz), 0.16, 0.08, 10, false)
		k.call("cyl", "mb.glow.amber",pos + Vector3(dx, by + 0.32, dz), 0.14, 0.28, 10, false)
		k.call("cyl", "mb.gilt",      pos + Vector3(dx, by + 0.49, dz), 0.06, 0.10, 8, false)


## Helper: Smooth Curved-Hull Wooden Vessel built from multi-station strake quads (ZERO boxy pontoon or voxel hull!).
static func _curved_hull(k: RefCounted, pos: Vector3, stations: Array, axis: String, hull_mat: String, trim_mat: String, deck_mat: String) -> void:
	# Each station: [u, half_w_top, half_w_bot, y_top, y_bot] along axis ("x" or "z")
	for i in range(stations.size() - 1):
		var s0: Array = stations[i]; var s1: Array = stations[i + 1]
		var u0 := float(s0[0]); var wt0 := float(s0[1]); var wb0 := float(s0[2]); var yt0 := float(s0[3]); var yb0 := float(s0[4])
		var u1 := float(s1[0]); var wt1 := float(s1[1]); var wb1 := float(s1[2]); var yt1 := float(s1[3]); var yb1 := float(s1[4])
		for side: float in [-1.0, 1.0]:
			var p0t := pos + (Vector3(u0, yt0, side * wt0) if axis == "x" else Vector3(side * wt0, yt0, u0))
			var p1t := pos + (Vector3(u1, yt1, side * wt1) if axis == "x" else Vector3(side * wt1, yt1, u1))
			var p0b := pos + (Vector3(u0, yb0, side * wb0) if axis == "x" else Vector3(side * wb0, yb0, u0))
			var p1b := pos + (Vector3(u1, yb1, side * wb1) if axis == "x" else Vector3(side * wb1, yb1, u1))
			# Exterior hull strake quad + narrow trim rail
			k.call("quad", hull_mat, p0b, p1b, p1t, p0t, Vector3.ZERO)
			var g0 := p0t + Vector3(0, 0.14, 0)
			var g1 := p1t + Vector3(0, 0.14, 0)
			k.call("quad", trim_mat, p0t, p1t, g1, g0, Vector3.ZERO)
		# Planked recessed deck bridging port & starboard between stations!
		var yd0 := yt0 - 0.08; var yd1 := yt1 - 0.08
		var dl0 := pos + (Vector3(u0, yd0, -wt0 * 0.92) if axis == "x" else Vector3(-wt0 * 0.92, yd0, u0))
		var dr0 := pos + (Vector3(u0, yd0,  wt0 * 0.92) if axis == "x" else Vector3( wt0 * 0.92, yd0, u0))
		var dl1 := pos + (Vector3(u1, yd1, -wt1 * 0.92) if axis == "x" else Vector3(-wt1 * 0.92, yd1, u1))
		var dr1 := pos + (Vector3(u1, yd1,  wt1 * 0.92) if axis == "x" else Vector3( wt1 * 0.92, yd1, u1))
		k.call("quad", deck_mat, dl0, dr0, dr1, dl1, Vector3.UP)


## Monumental Moored Xanadui Aristocratic Launch (smooth curved double-ended wooden hull — ZERO barge cubes!).
static func noble_launch(k: RefCounted, pos: Vector3) -> void:
	# 9-station smoothly sweeping mahogany royal launch hull with upswept curved prow & sternpost!
	var st := [
		[-7.3, 0.06, 0.02, 1.38, 0.30],
		[-6.2, 0.72, 0.36, 0.92, -0.20],
		[-4.5, 1.38, 0.96, 0.68, -0.35],
		[-2.2, 1.66, 1.24, 0.60, -0.38],
		[ 0.0, 1.72, 1.30, 0.58, -0.38],
		[ 2.2, 1.66, 1.24, 0.60, -0.38],
		[ 4.5, 1.36, 0.94, 0.68, -0.35],
		[ 6.1, 0.76, 0.40, 0.94, -0.18],
		[ 7.1, 0.08, 0.03, 1.32, 0.28],
	]
	_curved_hull(k, pos, st, "x", "mb.mahogany", "mb.gilt", "mb.plank")
	k.call("bx", "mb.mahogany", pos + Vector3(0.0, 0.15, 0.0), Vector3(8.5, 0.72, 2.20), true)     # hull solid collider
	# Carved gilded swan-neck prow stem & stern finial (slender curved spires, ZERO yellow cubes!)
	var prow_p: Array[Vector2] = [Vector2(0.14, 0.0), Vector2(0.10, 0.48), Vector2(0.16, 0.78), Vector2(0.04, 1.15)]
	k.call("lathe_at", "mb.gilt", Vector2(pos.x - 7.15, pos.z), prow_p, 10, pos.y + 1.18)
	k.call("lathe_at", "mb.gilt", Vector2(pos.x + 6.95, pos.z), prow_p, 10, pos.y + 1.12)
	k.call("bx", "mb.rug", pos + Vector3(0.0, 0.54, 0.0), Vector3(5.6, 0.04, 1.85), false)
	for sz: float in [-0.95, 0.95]:
		k.call("bx", "mb.cedar",     pos + Vector3(0.0, 0.80, sz), Vector3(4.8, 0.44, 0.52), false)
		k.call("bx", "mb.silk.teal", pos + Vector3(0.0, 1.06, sz), Vector3(4.6, 0.12, 0.48), false)
	# Four carved cedar stanchions supporting pitched crimson-and-gold brocade baldachin!
	for sx: float in [-2.6, 2.6]:
		for sz: float in [-1.20, 1.20]:
			k.call("cyl", "mb.cedar", pos + Vector3(sx, 1.72, sz), 0.08, 2.38, 8, false)
			k.call("cyl", "mb.gilt",  pos + Vector3(sx, 2.96, sz), 0.11, 0.14, 8, false)
	k.call("bx", "mb.silk.red",  pos + Vector3(0.0, 2.95, 0.0), Vector3(5.80, 0.16, 2.90), false)
	k.call("bx", "mb.silk.gold", pos + Vector3(0.0, 3.12, 0.0), Vector3(4.40, 0.16, 2.10), false)
	var fin_l: Array[Vector2] = [Vector2(0.32, 0.0), Vector2(0.24, 0.22), Vector2(0.10, 0.48), Vector2(0.03, 0.72)]
	k.call("lathe_at", "mb.gilt", Vector2(pos.x, pos.z), fin_l, 12, pos.y + 3.20)
	for sz: float in [-1.38, 1.38]:
		k.call("bx", "mb.silk.gold", pos + Vector3(0.0, 2.68, sz), Vector3(5.60, 0.32, 0.06), false)
	k.call("cyl", "mb.cedar",    pos + Vector3(4.6, 2.55, 0.0), 0.075, 4.10, 8, false)
	k.call("bx",  "mb.silk.red", pos + Vector3(5.5, 3.95, 0.0), Vector3(1.75, 0.72, 0.06), false)
	k.call("bx",  "mb.gilt",     pos + Vector3(5.5, 3.95, 0.0), Vector3(0.55, 0.35, 0.09), false)
	k.call("cyl", "mb.brass",      pos + Vector3(-5.0, 1.35, 0.0), 0.05, 1.45, 8, false)
	k.call("cyl", "mb.glow.amber", pos + Vector3(-5.0, 2.18, 0.0), 0.15, 0.28, 8, false)


## Smooth Curved-Hull Wooden Smugglers' Skiff moored in Hidden Sea-Cave (ZERO voxel steps, with oars & crystal casks!).
static func smugglers_skiff(k: RefCounted, pos: Vector3) -> void:
	# 9-station smoothly tapered double-ended wooden skiff hull along Z!
	var st := [
		[-4.3, 0.05, 0.02, 0.72, 0.12],
		[-3.4, 0.46, 0.24, 0.52, -0.14],
		[-2.2, 0.84, 0.56, 0.44, -0.22],
		[-1.0, 0.98, 0.72, 0.42, -0.24],
		[ 0.0, 1.00, 0.74, 0.41, -0.24],
		[ 1.0, 0.98, 0.72, 0.42, -0.24],
		[ 2.2, 0.84, 0.56, 0.44, -0.22],
		[ 3.4, 0.46, 0.24, 0.54, -0.14],
		[ 4.3, 0.05, 0.02, 0.76, 0.12],
	]
	_curved_hull(k, pos, st, "z", "mb.beam", "mb.mahogany", "mb.plank")
	k.call("bx", "mb.beam", pos + Vector3(0.0, 0.08, 0.0), Vector3(1.50, 0.50, 4.60), true)
	# Cross rowing thwarts & pair of resting wooden oars!
	k.call("bx", "mb.plank", pos + Vector3(0.0, 0.52, -2.1), Vector3(1.54, 0.07, 0.34), false)
	k.call("bx", "mb.plank", pos + Vector3(0.0, 0.52,  2.2), Vector3(1.50, 0.07, 0.34), false)
	for ox: float in [-0.74, 0.74]:
		k.call("bx", "mb.plank", pos + Vector3(ox, 0.60, -0.3), Vector3(0.06, 0.05, 3.60), false)
		k.call("bx", "mb.plank", pos + Vector3(ox, 0.60, -2.2), Vector3(0.18, 0.035, 0.64), false)
	# Waxed stave-hooped sulfur casks with burlap covers & jagged sulfur crystal chunks (ZERO neon cheese discs!)
	for cz: float in [-0.95, 0.22, 1.32]:
		var cask_p: Array[Vector2] = [Vector2(0.34, 0.0), Vector2(0.42, 0.42), Vector2(0.34, 0.86)]
		k.call("lathe_at", "mb.plank", Vector2(pos.x + 0.04, pos.z + cz), cask_p, 12, pos.y + 0.34)
		k.call("cyl", "mb.iron",   pos + Vector3(0.04, 0.54, cz), 0.41, 0.05, 12, false)
		k.call("cyl", "mb.iron",   pos + Vector3(0.04, 0.98, cz), 0.41, 0.05, 12, false)
		k.call("cyl", "mb.canvas", pos + Vector3(0.04, 1.22, cz), 0.33, 0.05, 10, false)
		var cr_p: Array[Vector2] = [Vector2(0.14, 0.0), Vector2(0.10, 0.14), Vector2(0.02, 0.24)]
		k.call("lathe_at", "mb.sulfur", Vector2(pos.x + 0.08, pos.z + cz), cr_p, 5, pos.y + 1.22)
	k.call("bx", "mb.canvas", pos + Vector3(0.18, 0.60, -1.62), Vector3(0.84, 0.44, 0.70), false)
	# Shuttered brass contraband signal lantern on curved bow stem!
	k.call("cyl", "mb.iron",        pos + Vector3(0.0, 1.06, 3.65), 0.04, 1.05, 8, false)
	k.call("cyl", "mb.brass",       pos + Vector3(0.0, 1.70, 3.65), 0.16, 0.08, 8, false)
	k.call("cyl", "mb.glow.sulfur", pos + Vector3(0.0, 1.54, 3.65), 0.11, 0.22, 8, false)


## Sculpted `xanadu_court_palanquin` awaiting visiting nobles at the foot of the Palanquin Ramp!
static func palanquin(k: RefCounted, pos: Vector3, parent: Node3D = null, lmask := 1) -> void:
	if parent != null and MeshyProp.place(parent, "res://data/maiti_bathhouse/props/mb_court_palanquin.glb", pos, PI * 0.5, 2.68, lmask, {"max_span": 4.60}) != null:
		k.call("bx", "mb.poche", pos + Vector3(0.0, 0.45, 0.0), Vector3(1.50, 0.90, 2.10), true)
		return
	for sx: float in [-0.72, 0.72]:
		k.call("bx",  "mb.basalt",   pos + Vector3(sx, 0.22, -1.2), Vector3(0.32, 0.44, 0.36), true)
		k.call("bx",  "mb.basalt",   pos + Vector3(sx, 0.22,  1.2), Vector3(0.32, 0.44, 0.36), true)
		k.call("bx",  "mb.rosewood", pos + Vector3(sx, 0.54,  0.0), Vector3(0.11, 0.11, 4.85), false)
		k.call("bx",  "mb.gilt",     pos + Vector3(sx, 0.54, -2.46), Vector3(0.15, 0.15, 0.18), false)
		k.call("bx",  "mb.gilt",     pos + Vector3(sx, 0.54,  2.46), Vector3(0.15, 0.15, 0.18), false)
	k.call("bx", "mb.mahogany",  pos + Vector3(0.0, 0.68, 0.0), Vector3(1.52, 0.34, 1.96), true)
	k.call("bx", "mb.silk.teal", pos + Vector3(0.0, 0.92, -0.15), Vector3(1.26, 0.18, 1.38), false)
	for sx: float in [-0.66, 0.66]:
		for sz: float in [-0.86, 0.86]:
			k.call("cyl", "mb.rosewood", pos + Vector3(sx, 1.54, sz), 0.055, 1.48, 8, false)
			k.call("cyl", "mb.gilt",     pos + Vector3(sx, 2.28, sz), 0.075, 0.10, 8, false)
	k.call("bx",  "mb.silk.red",  pos + Vector3(0.0, 2.34, 0.0), Vector3(1.64, 0.18, 2.10), false)
	k.call("bx",  "mb.silk.gold", pos + Vector3(0.0, 2.52, 0.0), Vector3(1.26, 0.20, 1.66), false)
	k.call("cyl", "mb.gilt",      pos + Vector3(0.0, 2.74, 0.0), 0.18, 0.28, 12, false)
	for sx: float in [-0.70, 0.70]:
		k.call("bx", "mb.silk.red",  pos + Vector3(sx, 1.62, -0.52), Vector3(0.06, 1.34, 0.56), false)
		k.call("bx", "mb.silk.gold", pos + Vector3(sx, 2.16,  0.00), Vector3(0.08, 0.24, 1.72), false)


## Helper: builds a refractive caustic `water_still.gdshader` fountain basin/bowl disc or rectangle on `z` with `lmask`.
static func fountain_water_surface(z: Node3D, nm: String, local_pos: Vector3, r: float, lmask: int, opts := {}) -> MeshInstance3D:
	var sh_still: Shader = load(KitFountains.SHADER_STILL)
	if sh_still == null:
		return null
	var shape_str := str(opts.get("shape", "circle"))
	var sides := int(opts.get("sides", 32))
	var w_rect := float(opts.get("w", r * 2.0))
	var d_rect := float(opts.get("d", r * 2.0))
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.position = local_pos
	mi.mesh = KitFountains._build_basin_disc(r, sides, w_rect, d_rect, shape_str)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.layers = lmask
	var sm := ShaderMaterial.new()
	sm.shader = sh_still
	sm.set_shader_parameter("colour", opts.get("colour", Vector3(0.012, 0.088, 0.096)))
	sm.set_shader_parameter("roughness", float(opts.get("roughness", 0.038)))
	sm.set_shader_parameter("metal", 0.10)
	sm.set_shader_parameter("shore", true)
	sm.set_shader_parameter("shore_foam", float(opts.get("shore_foam", 0.55)))
	KWaterBake.clear_material(sm, float(opts.get("clarity", 2.2)))
	sm.set_shader_parameter("caustic_k", float(opts.get("caustic_k", 0.72)))
	sm.set_shader_parameter("fountain_local", true)
	sm.set_shader_parameter("wk_still_count", 3)
	sm.set_shader_parameter("wk_still", [
		Vector4(0.020, 0.72, 0.34, 0.45),
		Vector4(0.016, -0.48, 0.81, 0.62),
		Vector4(0.013, 0.25, -0.92, 0.80),
		Vector4.ZERO,
	])
	sm.set_shader_parameter("wk_still_d", [
		Vector4(0.90, 0.43, 0.0, 0.0),
		Vector4(-0.51, 0.86, 0.0, 0.0),
		Vector4(0.26, -0.96, 0.0, 0.0),
		Vector4.ZERO,
	])
	if bool(opts.get("has_rings", true)):
		var ring_wl := clampf(r * 0.20, 0.18, 0.62)
		sm.set_shader_parameter("wk_fountain", Vector4(0.0, 0.0, 1.0, 0.0))
		sm.set_shader_parameter("wk_fountain_k", Vector4(1.0 / ring_wl, float(opts.get("ring_amp", 0.95)), 1.15 / maxf(r, 0.45), 0.0))
	mi.material_override = sm
	z.add_child(mi)
	return mi


## Helper: builds an expanding white-water `water_plunge.gdshader` ring disc on `z` with `lmask`.
static func fountain_plunge_ring(z: Node3D, nm: String, local_pos: Vector3, splash_r: float, lmask: int, cull_dist := 180.0) -> MeshInstance3D:
	var sh_plunge: Shader = load(KitFountains.SHADER_PLUNGE)
	if sh_plunge == null:
		return null
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.position = local_pos
	mi.mesh = KitFountains._build_basin_disc(splash_r, 28, splash_r * 2.0, splash_r * 2.0, "circle")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.layers = lmask
	mi.visibility_range_end = cull_dist
	mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	var pm := ShaderMaterial.new()
	pm.shader = sh_plunge
	pm.set_shader_parameter("plunge_local", true)
	pm.set_shader_parameter("wk_plunge", Vector4(0.0, 0.0, splash_r * 0.72, 0.0))
	pm.set_shader_parameter("wk_plunge_k", Vector2(1.0 / clampf(splash_r * 0.28, 0.16, 0.58), 0.82))
	pm.set_shader_parameter("plunge_fade", Vector3(0.0, 0.0, splash_r))
	mi.material_override = pm
	z.add_child(mi)
	return mi


## Centerpiece Custom Sculpted 3-Tier Xanadui Mighty Fountain (Opaline Travertine, Turquoise Kashi,
## Nephrite Jade & Gilded Bronze) driven by Krator's Real-Time Water & Ballistic Jet Shaders (`water_still.gdshader`,
## `water_plunge.gdshader`, and `cd_flow.gd` -> `cd_jet.gdshader`).
static func mighty_fountain(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> void:
	var p2 := Vector2(pos.x, pos.z)
	# ---- 1. OUTER 36-SEG MOULDED OPALINE TRAVERTINE & TURQUOISE-KASHI CATCH-BASIN (r = 4.35 m, water y = +0.68 m)
	var step_prof: Array[Vector2] = [
		Vector2(4.48, 0.00), Vector2(4.44, 0.14), Vector2(4.24, 0.16),
		Vector2(4.20, 0.30), Vector2(4.02, 0.32),
	]
	k.call("lathe_at", "mb.sinter", p2, step_prof, 36, pos.y)
	# Glazed turquoise kashi dado frieze + carved Calacatta travertine ogee coping rim + recessed inner basin wall
	var kashi_dado: Array[Vector2] = [
		Vector2(4.00, 0.31), Vector2(3.96, 0.62), Vector2(4.02, 0.66),
	]
	k.call("lathe_at", "mb.kashi", p2, kashi_dado, 36, pos.y)
	var coping_prof: Array[Vector2] = [
		Vector2(4.04, 0.65), Vector2(4.12, 0.75), Vector2(4.06, 0.84),
		Vector2(3.76, 0.86), Vector2(3.58, 0.80), Vector2(3.52, 0.24),
	]
	k.call("lathe_at", "mb.trav", p2, coping_prof, 36, pos.y)
	# Solid curb collider (box/cylinder primitives only -> 0 trimesh)
	k.call("cyl", "mb.sinter.wet", pos + Vector3(0.0, 0.40, 0.0), 3.68, 0.76, 18, true)
	# Tiled submerged mosaic bed (seen clearly through refractive `water_still.gdshader` caustics!)
	k.call("cyl", "mb.basalt.d", pos + Vector3(0.0, 0.24, 0.0), 3.56, 0.06, 32, false)
	k.call("cyl", "mb.kashi",    pos + Vector3(0.0, 0.275, 0.0), 3.12, 0.04, 32, false)
	k.call("cyl", "mb.pietra",   pos + Vector3(0.0, 0.295, 0.0), 2.28, 0.04, 24, false)
	for si_st in 8:
		var ast := TAU * float(si_st) / 8.0
		var c_st := pos + Vector3(cos(ast) * 2.68, 0.30, sin(ast) * 2.68)
		k.call("cyl", "mb.turq", c_st, 0.36, 0.04, 8, false)
		# 8 carved travertine & gilt-bronze rim nozzle finials around the outer coping (shooting inward arcs!)
		var r_fin := pos + Vector3(cos(ast) * 3.90, 0.85, sin(ast) * 3.90)
		var fin_p: Array[Vector2] = [
			Vector2(0.18, 0.00), Vector2(0.14, 0.10), Vector2(0.19, 0.18), Vector2(0.09, 0.28), Vector2(0.04, 0.34),
		]
		k.call("lathe_at", "mb.gilt", Vector2(r_fin.x, r_fin.z), fin_p, 12, r_fin.y)

	# ---- 2. LOWER OCTAGONAL/FLUTED PEDESTAL, 8 BRONZE MAKARA/SWAN SPOUTS & TIER-1 LOTUS BOWL (r = 2.34 m, y = +2.08 m)
	var ped1_base: Array[Vector2] = [
		Vector2(1.56, 0.26), Vector2(1.48, 0.72), Vector2(1.30, 0.92),
		Vector2(1.16, 1.18), Vector2(1.24, 1.38), Vector2(1.04, 1.56),
	]
	k.call("lathe_at", "mb.trav", p2, ped1_base, 32, pos.y)
	var ped1_turq: Array[Vector2] = [
		Vector2(1.27, 0.90), Vector2(1.22, 1.24), Vector2(1.26, 1.34),
	]
	k.call("lathe_at", "mb.turq", p2, ped1_turq, 24, pos.y)
	k.call("cyl", "mb.gilt", pos + Vector3(0.0, 1.38, 0.0), 1.28, 0.08, 24, false)

	# 8 Sculpted Dark-Bronze & Gilt Swan-Neck Spouts emerging from the pedestal collar at y = 1.26 m
	for bi in 8:
		var ab := TAU * float(bi) / 8.0 + PI / 8.0
		var dir_b := Vector3(cos(ab), 0.0, sin(ab))
		var b0 := pos + dir_b * 1.18 + Vector3(0.0, 1.18, 0.0)
		var b1 := pos + dir_b * 1.46 + Vector3(0.0, 1.36, 0.0)
		var b2 := pos + dir_b * 1.64 + Vector3(0.0, 1.30, 0.0)
		_angled_tube(k, "mb.bronze.d", b0, b1, 0.115, 0.082, 10)
		_angled_tube(k, "mb.gilt",     b1, b2, 0.086, 0.052, 10)
		k.call("cyl", "mb.gilt", b0, 0.135, 0.10, 10, false)

	# Wide Ogee-Moulded Tier-1 Calacatta Travertine Catch-Bowl (`r = 2.34 m`, inner water at `y = 2.04 m`, lip `y = 2.10 m`)
	var bowl1_prof: Array[Vector2] = [
		Vector2(0.98, 1.54), Vector2(1.28, 1.72), Vector2(1.86, 1.88),
		Vector2(2.26, 2.00), Vector2(2.36, 2.10), Vector2(2.24, 2.12),
		Vector2(2.14, 1.90), Vector2(0.76, 1.88),
	]
	k.call("lathe_at", "mb.trav", p2, bowl1_prof, 36, pos.y)
	k.call("cyl", "mb.kashi", pos + Vector3(0.0, 1.90, 0.0), 2.12, 0.04, 32, false)
	# 16 Carved Alabaster & Gilded-Rib Lotus Petals cupping the underside of Tier 1!
	for pi_1 in 16:
		var ap := TAU * float(pi_1) / 16.0
		var dp := Vector3(cos(ap), 0.0, sin(ap))
		_angled_tube(k, "mb.alabaster", pos + dp * 1.06 + Vector3(0.0, 1.60, 0.0), pos + dp * 2.24 + Vector3(0.0, 2.03, 0.0), 0.16, 0.24, 8)
		_angled_tube(k, "mb.gilt",      pos + dp * 1.10 + Vector3(0.0, 1.58, 0.0), pos + dp * 2.32 + Vector3(0.0, 2.08, 0.0), 0.038, 0.028, 6)

	# ---- 3. MIDDLE BALUSTER SHAFT, 12 GILT SPOUTS & TIER-2 NEPHRITE-JADE LOTUS BOWL (r = 1.34 m, y = +3.48 m)
	var shaft2_prof: Array[Vector2] = [
		Vector2(0.68, 1.90), Vector2(0.54, 2.18), Vector2(0.38, 2.46),
		Vector2(0.52, 2.74), Vector2(0.36, 3.00), Vector2(0.46, 3.18),
	]
	k.call("lathe_at", "mb.celadon", p2, shaft2_prof, 28, pos.y)
	var ring2_prof: Array[Vector2] = [
		Vector2(0.48, 2.66), Vector2(0.58, 2.74), Vector2(0.48, 2.82),
	]
	k.call("lathe_at", "mb.gilt", p2, ring2_prof, 24, pos.y)
	for mi_sp in 12:
		var am_s := TAU * float(mi_sp) / 12.0
		var dm_s := Vector3(cos(am_s), 0.0, sin(am_s))
		_angled_tube(k, "mb.gilt", pos + dm_s * 0.52 + Vector3(0.0, 2.74, 0.0), pos + dm_s * 0.72 + Vector3(0.0, 2.78, 0.0), 0.048, 0.028, 8)

	var bowl2_prof: Array[Vector2] = [
		Vector2(0.44, 3.16), Vector2(0.84, 3.30), Vector2(1.24, 3.42),
		Vector2(1.36, 3.52), Vector2(1.26, 3.54), Vector2(1.18, 3.36), Vector2(0.34, 3.34),
	]
	k.call("lathe_at", "mb.jade", p2, bowl2_prof, 32, pos.y)
	var bowl2_gilt_lip: Array[Vector2] = [
		Vector2(1.32, 3.50), Vector2(1.38, 3.54), Vector2(1.28, 3.55),
	]
	k.call("lathe_at", "mb.gilt", p2, bowl2_gilt_lip, 32, pos.y)
	for pi_2 in 12:
		var ap2 := TAU * float(pi_2) / 12.0 + PI / 12.0
		var dp2 := Vector3(cos(ap2), 0.0, sin(ap2))
		_angled_tube(k, "mb.gilt", pos + dp2 * 0.48 + Vector3(0.0, 3.20, 0.0), pos + dp2 * 1.30 + Vector3(0.0, 3.49, 0.0), 0.042, 0.026, 6)

	# ---- 4. CROWN BLOOMING GILT-BRONZE & ALABASTER LOTUS FINIAL SPIRE (y = 3.36..4.52 m)
	var crown_prof: Array[Vector2] = [
		Vector2(0.36, 3.36), Vector2(0.24, 3.68), Vector2(0.34, 3.96),
		Vector2(0.20, 4.22), Vector2(0.26, 4.36), Vector2(0.11, 4.50), Vector2(0.05, 4.54),
	]
	k.call("lathe_at", "mb.gilt", p2, crown_prof, 24, pos.y)
	for ci_p in 8:
		var ac := TAU * float(ci_p) / 8.0
		var dc := Vector3(cos(ac), 0.0, sin(ac))
		_angled_tube(k, "mb.alabaster", pos + dc * 0.20 + Vector3(0.0, 3.94, 0.0), pos + dc * 0.40 + Vector3(0.0, 4.20, 0.0), 0.070, 0.036, 8)

	# ---- 5. REAL-TIME KRATOR WATER SHADERS: REFRACTIVE BASINS, PLUNGE FOAM, PARABOLIC ARCS, TORN SHEETS & GEYSER JET!
	var y_main := pos.y + 0.68
	var y_b1   := pos.y + 2.04
	var y_b2   := pos.y + 3.48
	fountain_water_surface(z, "MightyBasinWater", Vector3(pos.x, y_main, pos.z), 3.52, lmask, {
		"sides": 36, "colour": Vector3(0.010, 0.086, 0.098), "clarity": 2.4, "caustic_k": 0.78, "ring_amp": 1.05,
	})
	fountain_water_surface(z, "MightyTier1Water", Vector3(pos.x, y_b1, pos.z), 2.18, lmask, {
		"sides": 32, "colour": Vector3(0.014, 0.098, 0.108), "clarity": 1.6, "caustic_k": 0.68, "ring_amp": 1.15,
	})
	fountain_water_surface(z, "MightyTier2Water", Vector3(pos.x, y_b2, pos.z), 1.22, lmask, {
		"sides": 28, "colour": Vector3(0.016, 0.106, 0.092), "clarity": 1.2, "caustic_k": 0.65, "ring_amp": 1.20,
	})
	fountain_plunge_ring(z, "MightyMainPlunge",  Vector3(pos.x, y_main + 0.012, pos.z), 3.18, lmask, 210.0)
	fountain_plunge_ring(z, "MightyTier1Plunge", Vector3(pos.x, y_b1 + 0.010, pos.z),   1.85, lmask, 180.0)
	fountain_plunge_ring(z, "MightyTier2Plunge", Vector3(pos.x, y_b2 + 0.010, pos.z),   0.98, lmask, 160.0)

	# Physics-integrated multi-tier live water mesh (`cd_flow.gd` -> `res://citadel/shaders/cd_jet.gdshader`)
	var flow := CdFlow.new()
	# A) Central high-pressure thermal geyser spire (`y = 4.54 -> 6.85 m`) breaking into aerated veil & hundreds of drops
	flow.jet(pos + Vector3(0.0, 4.54, 0.0), 2.32, y_b2, {"r": 0.14, "n": 24, "wide": 0.80})
	# B) 8 Crown lotus-petal arching jets (`y = 4.20 m`) leaping into Tier-2 jade bowl
	for ci_j in 8:
		var aj := TAU * float(ci_j) / 8.0
		var dj := Vector3(cos(aj), 0.0, sin(aj))
		flow.arc(pos + dj * 0.38 + Vector3(0.0, 4.20, 0.0), dj * 0.95 + Vector3(0.0, 1.55, 0.0), y_b2, 0.013, 0.032, 6, 14, 0.90, 0.18)
	# C) 4 Scalloped quadrants of torn overflowing water sheets spilling 360° off Tier-2 jade lip (`r = 1.35 m, y = 3.51 m`) into Tier-1
	for qi2 in 4:
		var edge2 := PackedVector3Array()
		for si2 in 10:
			var a2 := (float(qi2) + float(si2) / 9.0) * PI * 0.5
			edge2.append(pos + Vector3(cos(a2) * 1.35, 3.51, sin(a2) * 1.35))
		var mid_a2 := (float(qi2) + 0.5) * PI * 0.5
		flow.sheet(edge2, Vector3(cos(mid_a2) * 0.42, 0.08, sin(mid_a2) * 0.42), y_b1, {"seg": 10, "dense": 0.72, "air": 0.22, "reach": 0.26})
	# D) 12 Middle baluster brass-spout parabolic threads arcing into Tier-1 travertine bowl
	for mi_j in 12:
		var am_j := TAU * float(mi_j) / 12.0
		var dm_j := Vector3(cos(am_j), 0.0, sin(am_j))
		flow.arc(pos + dm_j * 0.72 + Vector3(0.0, 2.78, 0.0), dm_j * 1.95 + Vector3(0.0, 1.35, 0.0), y_b1, 0.014, 0.034, 6, 14, 0.92, 0.14)
	# E) 8 Scalloped octants of torn overflowing water veil spilling off Tier-1 lotus rim (`r = 2.33 m, y = 2.09 m`) into Main Basin
	for qi1 in 8:
		var edge1 := PackedVector3Array()
		for si1 in 7:
			var a1 := (float(qi1) + float(si1) / 6.0) * (TAU / 8.0)
			edge1.append(pos + Vector3(cos(a1) * 2.33, 2.09, sin(a1) * 2.33))
		var mid_a1 := (float(qi1) + 0.5) * (TAU / 8.0)
		flow.sheet(edge1, Vector3(cos(mid_a1) * 0.48, 0.06, sin(mid_a1) * 0.48), y_main, {"seg": 10, "dense": 0.68, "air": 0.24, "reach": 0.34})
	# F) 8 Lower bronze swan-spout glass-clear water ropes (`pour`: clear core breaking into 7 strands & drops)
	for bi_j in 8:
		var ab_j := TAU * float(bi_j) / 8.0 + PI / 8.0
		var db_j := Vector3(cos(ab_j), 0.0, sin(ab_j))
		flow.pour(pos + db_j * 1.64 + Vector3(0.0, 1.30, 0.0), db_j * 2.35 + Vector3(0.0, 1.62, 0.0), y_main, 0.030, 7, 1700 + bi_j * 37)
	# G) 8 Outer basin-coping gilt finials throwing inward-arching counter-jets into the main ring!
	for oi_j in 8:
		var ao_j := TAU * float(oi_j) / 8.0
		var do_j := Vector3(cos(ao_j), 0.0, sin(ao_j))
		flow.arc(pos + do_j * 3.86 + Vector3(0.0, 1.18, 0.0), -do_j * 1.85 + Vector3(0.0, 2.15, 0.0), y_main, 0.014, 0.032, 6, 14, 0.90, 0.16)
	var flow_mi := flow.build(z, "MightyFountainJets", {"rate": 1.55, "flutter": 0.013, "opacity": 0.88, "far": 280.0})
	if flow_mi != null:
		flow_mi.layers = lmask
	var sp := CdFlow.spray(z, pos + Vector3(0.0, 4.48, 0.0), 2.1, {"amount": 64, "far": 165.0})
	if sp != null:
		sp.layers = lmask

	# ---- 6. BRONZE SPRING-HEAD PRESSURE GAUGE PEDESTAL ON SOUTH RIM
	var gp := pos + Vector3(0.0, 0.0, 4.62)
	k.call("cyl", "mb.sandstone", gp + Vector3(0, 0.52, 0), 0.34, 1.04, 12, true)
	k.call("cyl", "mb.brass",     gp + Vector3(0, 1.14, 0), 0.26, 0.22, 14, false)
	num_medallion(z, gp + Vector3(0, 1.42, 0.14), Vector3(0, 0, 0), "68", lmask, Color(1.0, 0.88, 0.44), 0.95)


## Hammered Copper Samovar & Porcelain Tea Counter (Public Tea Arbor).
static func samovar_station(k: RefCounted, pos: Vector3) -> void:
	k.call("bx", "mb.cedar",  pos + Vector3(0, 0.48, 0), Vector3(3.20, 0.96, 1.05), true)
	k.call("bx", "mb.marble", pos + Vector3(0, 0.99, 0), Vector3(3.32, 0.08, 1.14), false)
	var sam_prof: Array[Vector2] = [
		Vector2(0.28, 1.03), Vector2(0.18, 1.22), Vector2(0.34, 1.54),
		Vector2(0.36, 1.88), Vector2(0.24, 2.12), Vector2(0.14, 2.38), Vector2(0.19, 2.48),
	]
	k.call("lathe_at", "mb.copper", Vector2(pos.x, pos.z), sam_prof, 16, pos.y)
	k.call("cyl", "mb.brass", pos + Vector3(0.0, 1.38, 0.36), 0.05, 0.12, 8, false)
	for sx: float in [-1.05, -0.68, 0.72, 1.08]:
		k.call("cyl", "mb.brass",   pos + Vector3(sx, 1.05, 0.08), 0.22, 0.04, 12, false)
		k.call("cyl", "mb.celadon", pos + Vector3(sx, 1.14, 0.08), 0.09, 0.14, 10, false)


## Heated Octagonal Gold-Veined Travertine *Göbek Taşı* Navel-Stone (with brass bath bowls & folded linens!).
static func gobek_tasi(k: RefCounted, pos: Vector3) -> void:
	k.call("cyl", "mb.marble.d", pos + Vector3(0, 0.32, 0), 3.45, 0.56, 8, true)
	k.call("cyl", "mb.trav",     pos + Vector3(0, 0.66, 0), 3.18, 0.24, 8, true)
	k.call("cyl", "mb.pietra",   pos + Vector3(0, 0.80, 0), 2.55, 0.04, 8, false)
	k.call("cyl", "mb.kashi",    pos + Vector3(0, 0.83, 0), 1.48, 0.03, 8, false)
	k.call("cyl", "mb.gilt",     pos + Vector3(0, 0.855, 0), 0.62, 0.025, 8, false)
	# Shallow hammered copper hammam washing bowls & neatly folded white bath cloths (ZERO yellow barrels!)
	for i in 4:
		var a := float(i) * PI * 0.5 + PI * 0.25
		var cp := pos + Vector3(cos(a) * 2.65, 0.80, sin(a) * 2.65)
		var bowl_p: Array[Vector2] = [Vector2(0.14, 0.0), Vector2(0.24, 0.11), Vector2(0.20, 0.12), Vector2(0.12, 0.04)]
		k.call("lathe_at", "mb.copper", Vector2(cp.x, cp.z), bowl_p, 12, cp.y)
		k.call("bx", "mb.linen", cp + Vector3(cos(a + 0.4) * 0.34, 0.05, sin(a + 0.4) * 0.34), Vector3(0.32, 0.07, 0.26), false)


## Carved Marble *Kurna* Wall Basin with Twin Burnished-Copper Hot/Cold Mixing Spigots & Copper Washing Bowl!
static func kurna_basin(k: RefCounted, pos: Vector3, face_axis := "x", face_sign := 1.0) -> void:
	var prof: Array[Vector2] = [
		Vector2(0.34, 0.00), Vector2(0.24, 0.44), Vector2(0.58, 0.78),
		Vector2(0.62, 0.98), Vector2(0.50, 1.00), Vector2(0.44, 0.74),
	]
	k.call("lathe_at", "mb.marble", Vector2(pos.x, pos.z), prof, 14, pos.y)
	k.call("cyl", "mb.water.pool", pos + Vector3(0, 0.88, 0), 0.46, 0.06, 12, false)
	k.call("cyl", "mb.marble",     pos + Vector3(0, 0.50, 0), 0.54, 0.84, 8, true)
	# Ornate carved marble & kashi wall surround + twin copper spigots!
	var off := Vector3(-face_sign * 0.54, 0.0, 0.0) if face_axis == "x" else Vector3(0.0, 0.0, -face_sign * 0.54)
	var bsz := Vector3(0.14, 1.65, 1.30) if face_axis == "x" else Vector3(1.30, 1.65, 0.14)
	k.call("bx", "mb.trav",  pos + off + Vector3(0, 1.24, 0), bsz, false)
	k.call("bx", "mb.kashi", pos + off * 0.90 + Vector3(0, 1.24, 0), bsz * Vector3(0.4, 0.82, 0.82) if face_axis == "x" else bsz * Vector3(0.82, 0.82, 0.4), false)
	for side: float in [-0.26, 0.26]:
		var sp := pos + off * 0.72 + (Vector3(0, 1.26, side) if face_axis == "x" else Vector3(side, 1.26, 0))
		k.call("bx", "mb.copper", sp, Vector3(0.28, 0.08, 0.08) if face_axis == "x" else Vector3(0.08, 0.08, 0.28), false)
		k.call("cyl","mb.brass",  sp + Vector3(0, 0.08, 0), 0.055, 0.08, 8, false)


## White Lily Copper Herbal Infusion Alembic (brick hearth, lathed copper boiler, condenser receiver).
static func herbal_alembic(k: RefCounted, pos: Vector3, parent: Node3D = null, lmask := 1) -> void:
	if parent != null and MeshyProp.place(parent, "res://data/maiti_bathhouse/props/mb_herbal_swan_alembic.glb", pos + Vector3(0.0, 0.0, 0.52), PI * 0.5, 2.38, lmask, {"max_span": 2.45}) != null:
		k.call("bx",  "mb.poche", pos + Vector3(0, 0.44, 0), Vector3(1.28, 0.86, 1.28), true)
		k.call("cyl", "mb.poche", pos + Vector3(0.0, 0.54, 1.28), 0.40, 1.00, 10, true)
		return
	k.call("bx",  "mb.brick",      pos + Vector3(0, 0.44, 0), Vector3(1.36, 0.88, 1.36), true)
	k.call("bx",  "mb.glow.amber", pos + Vector3(-0.69, 0.34, 0), Vector3(0.06, 0.34, 0.48), false)
	var boil_prof: Array[Vector2] = [
		Vector2(0.46, 0.88), Vector2(0.56, 1.28), Vector2(0.48, 1.66),
		Vector2(0.24, 1.94), Vector2(0.32, 2.24), Vector2(0.16, 2.48),
	]
	k.call("lathe_at", "mb.copper", Vector2(pos.x, pos.z), boil_prof, 16, pos.y)
	k.call("pipe_h", "mb.copper", pos + Vector3(0.0, 2.34, 0.0), pos + Vector3(0.0, 2.34, 1.35), 0.065, "mb.brass")
	k.call("cyl", "mb.copper",  pos + Vector3(0.0, 1.78, 1.35), 0.055, 1.12, 8, false)
	k.call("cyl", "mb.celadon", pos + Vector3(0.0, 0.72, 1.35), 0.44, 1.08, 14, true)
	k.call("cyl", "mb.water.cure", pos + Vector3(0.0, 1.26, 1.35), 0.36, 0.06, 12, false)


## Ornate Recessed Pointed-Arch *Salsabil* Angled Marble Waterfall Chute (replaces flat door-like panel!).
static func salsabil_chute(k: RefCounted, pos: Vector3, face_axis := "z", face_sign := 1.0) -> void:
	# Deep carved jade-and-turquoise arched niche surround (z = pos.z .. pos.z + 0.44)
	var side_x := 1.48
	for sx: float in [-side_x, side_x]:
		k.call("bx", "mb.jade", pos + Vector3(sx, 1.95, face_sign * 0.22), Vector3(0.38, 3.90, 0.56), true)
		k.call("bx", "mb.gilt", pos + Vector3(sx, 3.94, face_sign * 0.24), Vector3(0.46, 0.14, 0.62), false)
	k.call("bx", "mb.kashi", pos + Vector3(0.0, 1.95, 0.0), Vector3(2.60, 3.90, 0.14), false)          # recessed deep teal tile back!
	# Sculpted gilded pointed-arch vault crown over the waterfall alcove!
	k.call("vault_arch", "mb.trav", pos + Vector3(-1.32, 0.0, face_sign * 0.36), pos + Vector3(1.32, 0.0, face_sign * 0.36), 3.15, 3.85, 0.28, 10)
	# Upper carved bronze lotus water spout pouring from the arched niche apex!
	k.call("cyl", "mb.brass", pos + Vector3(0.0, 3.04, face_sign * 0.28), 0.24, 0.18, 12, false)
	k.call("bx",  "mb.gilt",  pos + Vector3(0.0, 2.98, face_sign * 0.46), Vector3(0.22, 0.12, 0.36), false)
	# Continuous ANGLED carved dark-marble waterfall trough (inclined 32° directly into the recessed emerald pool!)
	var p_top_l := pos + Vector3(-0.74, 2.86, face_sign * 0.24)
	var p_top_r := pos + Vector3( 0.74, 2.86, face_sign * 0.24)
	var p_bot_l := pos + Vector3(-0.88, 0.68, face_sign * 1.48)
	var p_bot_r := pos + Vector3( 0.88, 0.68, face_sign * 1.48)
	k.call("quad", "mb.marble.d", p_bot_l, p_bot_r, p_top_r, p_top_l, Vector3.ZERO)
	# Carved marble side splash rails framing the inclined waterfall chute
	for sx_r: float in [-1.0, 1.0]:
		var tl := pos + Vector3(sx_r * 0.80, 2.92, face_sign * 0.24)
		var bl := pos + Vector3(sx_r * 0.94, 0.76, face_sign * 1.48)
		k.call("quad", "mb.trav", bl, bl + Vector3(0, -0.22, 0), tl + Vector3(0, -0.22, 0), tl, Vector3.ZERO)
	# Shimmering translucent emerald water sheet cascading down the inclined marble chute + delicate carved water ripples!
	var w_off := Vector3(0.0, 0.05, face_sign * 0.05)
	k.call("quad", "mb.water.rose", p_bot_l + w_off, p_bot_r + w_off, p_top_r + w_off, p_top_l + w_off, Vector3.ZERO)
	for i in 9:
		var t := (float(i) + 0.5) / 9.0
		var ry := lerpf(2.74, 0.86, t)
		var rz := face_sign * lerpf(0.35, 1.42, t)
		var rw := lerpf(1.22, 1.44, t)
		k.call("bx", "mb.jade",      pos + Vector3(0.0, ry, rz), Vector3(rw, 0.035, 0.08), false)
		k.call("bx", "mb.water.jet", pos + Vector3(0.0, ry + 0.035, rz + face_sign * 0.04), Vector3(rw * 0.90, 0.025, 0.06), false)
	# Dedicated brass floor standpipe & spoked valve wheel neatly beside the alcove (ZERO doorknob!)
	var vp := pos + Vector3(1.88, 0.0, face_sign * 0.65)
	k.call("cyl", "mb.copper", vp + Vector3(0, 0.66, 0), 0.07, 1.32, 10, true)
	k.call("cyl", "mb.brass",  vp + Vector3(0, 1.34, 0), 0.22, 0.06, 12, false)
	k.call("bx",  "mb.gilt",   vp + Vector3(0, 1.38, 0), Vector3(0.40, 0.04, 0.04), false)
	k.call("bx",  "mb.gilt",   vp + Vector3(0, 1.38, 0), Vector3(0.04, 0.04, 0.40), false)


## Deep Hammered Burnished-Copper Aristocratic Soaking Tub (`xanadu_bath_copper_tub`) with steps & gooseneck spigots!
static func copper_bath_tub(k: RefCounted, pos: Vector3, parent: Node3D = null, lmask := 1) -> void:
	k.call("cyl", "mb.marble.d",  pos + Vector3(0, 0.16, 0), 1.68, 0.32, 16, true)
	if parent != null and MeshyProp.place(parent, "res://data/maiti_bathhouse/props/mb_repousse_copper_tub.glb", pos + Vector3(0.0, 0.32, 0.0), 0.0, 1.16, lmask, {"max_span": 2.85}) != null:
		k.call("cyl", "mb.poche", pos + Vector3(0, 0.72, 0), 1.05, 0.76, 12, true)
		k.call("bx", "mb.trav", pos + Vector3(0, 0.14, 1.88), Vector3(1.15, 0.28, 0.56), true)
		k.call("bx", "mb.trav", pos + Vector3(0, 0.42, 1.58), Vector3(0.98, 0.28, 0.42), true)
		return
	var tub_prof: Array[Vector2] = [
		Vector2(1.12, 0.30), Vector2(1.36, 0.65), Vector2(1.48, 1.06),
		Vector2(1.56, 1.16), Vector2(1.42, 1.18), Vector2(1.28, 0.74),
	]
	k.call("lathe_at", "mb.copper", Vector2(pos.x, pos.z), tub_prof, 20, pos.y)
	k.call("cyl", "mb.copper",     pos + Vector3(0, 0.78, 0), 1.08, 0.80, 12, true)
	k.call("cyl", "mb.jade",       pos + Vector3(0, 0.90, 0), 1.24, 0.08, 16, false)
	k.call("cyl", "mb.water.rose", pos + Vector3(0, 1.06, 0), 1.38, 0.08, 20, false)
	k.call("cyl", "mb.gilt",       pos + Vector3(0, 1.18, 0), 1.54, 0.06, 20, false)
	k.call("bx", "mb.trav", pos + Vector3(0, 0.14, 1.88), Vector3(1.15, 0.28, 0.56), true)
	k.call("bx", "mb.trav", pos + Vector3(0, 0.42, 1.58), Vector3(0.98, 0.28, 0.42), true)
	for sx: float in [-0.34, 0.34]:
		k.call("cyl", "mb.brass", pos + Vector3(sx, 0.82, -1.68), 0.055, 1.58, 10, false)
		k.call("bx",  "mb.gilt",  pos + Vector3(sx, 1.58, -1.46), Vector3(0.08, 0.08, 0.46), false)
		k.call("cyl", "mb.gilt",  pos + Vector3(sx, 1.46, -1.24), 0.045, 0.22, 8, false)
		k.call("cyl", "mb.brass", pos + Vector3(sx, 1.22, -1.68), 0.11, 0.05, 10, false)


## Intricate Fine Xanadui *Jali* / *Mashrabiya* Rosewood Lattice Screen (dense delicate diamond fretwork + gilt medallions!).
static func harem_lattice_screen(k: RefCounted, pos: Vector3, length: float, h: float, axis := "z") -> void:
	var n_bays := maxi(6, int(length / 0.58))
	var step := length / float(n_bays)
	var base_sz := Vector3(0.22, 0.86, length) if axis == "z" else Vector3(length, 0.86, 0.22)
	var top_sz  := Vector3(0.26, 0.32, length + 0.12) if axis == "z" else Vector3(length + 0.12, 0.32, 0.26)
	k.call("bx", "mb.rosewood", pos + Vector3(0, 0.43, 0), base_sz, true)
	k.call("bx", "mb.rosewood", pos + Vector3(0, h - 0.16, 0), top_sz, true)
	k.call("bx", "mb.gilt",     pos + Vector3(0, 0.88, 0), base_sz * Vector3(1.10, 0.09, 1.01), false)
	k.call("bx", "mb.gilt",     pos + Vector3(0, h - 0.34, 0), top_sz * Vector3(1.06, 0.22, 1.00), false)
	for i in range(n_bays):
		var um := -length * 0.5 + (float(i) + 0.5) * step
		var dp := pos + (Vector3(0, 0.44, um) if axis == "z" else Vector3(um, 0.44, 0))
		k.call("bx", "mb.turq", dp, Vector3(0.24, 0.46, step * 0.66) if axis == "z" else Vector3(step * 0.66, 0.46, 0.24), false)
	for i in range(n_bays + 1):
		var u := -length * 0.5 + float(i) * step
		var is_major := (i == 0 or i == n_bays or i % 3 == 0)
		var w_p := 0.10 if is_major else 0.045
		var pp := pos + (Vector3(0, h * 0.5, u) if axis == "z" else Vector3(u, h * 0.5, 0))
		k.call("bx", "mb.rosewood", pp, Vector3(0.14 if is_major else 0.07, h, w_p) if axis == "z" else Vector3(w_p, h, 0.14 if is_major else 0.07), i == 0 or i == n_bays)
		if i < n_bays:
			var um := u + step * 0.5
			for sf: float in [-0.24, 0.0, 0.24]:
				var sp := pos + (Vector3(0, 0.90 + (h - 1.24) * 0.5, um + sf * step) if axis == "z" else Vector3(um + sf * step, 0.90 + (h - 1.24) * 0.5, 0))
				k.call("bx", "mb.rosewood", sp, Vector3(0.05, h - 1.24, 0.028) if axis == "z" else Vector3(0.028, h - 1.24, 0.05), false)
			for ry in 7:
				var yy := lerpf(1.12, h - 0.52, float(ry) / 6.0)
				var tp := pos + (Vector3(0, yy, um) if axis == "z" else Vector3(um, yy, 0))
				k.call("bx", "mb.rosewood", tp, Vector3(0.05, 0.032, step - 0.04) if axis == "z" else Vector3(step - 0.04, 0.032, 0.05), false)
				if ry % 2 == 1:
					k.call("bx", "mb.gilt", tp, Vector3(0.075, 0.075, 0.075), false)


## Ornate Carved Rosewood Hammered Dulcimer (`xanadu_court_dulcimer`) on Arched Palace Stand!
static func hammered_dulcimer(k: RefCounted, pos: Vector3) -> void:
	for sx: float in [-0.64, 0.64]:
		k.call("bx", "mb.rosewood", pos + Vector3(sx, 0.38, 0.0), Vector3(0.10, 0.76, 0.68), false)
		k.call("bx", "mb.gilt",     pos + Vector3(sx, 0.14, 0.0), Vector3(0.13, 0.08, 0.74), false)
	k.call("bx", "mb.rosewood", pos + Vector3(0.0, 0.24, 0.0), Vector3(1.24, 0.10, 0.16), false)   # carved stretcher rail!
	k.call("bx", "mb.mahogany", pos + Vector3(0.0, 0.78, 0.0), Vector3(1.56, 0.16, 0.86), true)
	k.call("bx", "mb.gilt",     pos + Vector3(0.0, 0.78, 0.44), Vector3(1.50, 0.08, 0.04), false)   # inlaid brass skirt trim!
	k.call("bx", "mb.rosewood", pos + Vector3(0.0, 0.88, 0.0), Vector3(1.38, 0.04, 0.68), false)
	k.call("bx", "mb.gilt",     pos + Vector3(-0.34, 0.92, 0.0), Vector3(0.06, 0.06, 0.62), false)
	k.call("bx", "mb.gilt",     pos + Vector3( 0.34, 0.92, 0.0), Vector3(0.06, 0.06, 0.62), false)
	k.call("bx", "mb.brass",    pos + Vector3( 0.00, 0.91, 0.0), Vector3(1.22, 0.015, 0.56), false)


## Inlaid *Nard* Backgammon & Mountain-Snow Sorbet Table (real under-table knee space + 4 stools!).
static func nard_sorbet_table(k: RefCounted, pos: Vector3) -> void:
	for sx: float in [-0.66, 0.66]:
		for sz: float in [-0.66, 0.66]:
			k.call("cyl", "mb.mahogany", pos + Vector3(sx, 0.36, sz), 0.055, 0.72, 8, false)
	k.call("cyl", "mb.mahogany", pos + Vector3(0, 0.74, 0), 1.04, 0.10, 8, true)
	k.call("bx",  "mb.rosewood", pos + Vector3(0, 0.81, 0), Vector3(0.92, 0.05, 0.72), false)
	k.call("bx",  "mb.alabaster",pos + Vector3(0, 0.845, 0), Vector3(0.74, 0.02, 0.56), false)
	for sx: float in [-0.64, 0.64]:
		k.call("cyl", "mb.brass",     pos + Vector3(sx, 0.84, 0.20), 0.14, 0.12, 10, false)
		k.call("cyl", "mb.alabaster", pos + Vector3(sx, 0.92, 0.20), 0.11, 0.08, 10, false)
		k.call("cyl", "mb.silk.red",  pos + Vector3(sx, 0.96, 0.20), 0.06, 0.04, 8, false)
	for sp: Vector3 in [Vector3(-1.42, 0, 0), Vector3(1.42, 0, 0), Vector3(0, 0, -1.42), Vector3(0, 0, 1.42)]:
		k.call("cyl", "mb.mahogany", pos + sp + Vector3(0, 0.22, 0), 0.30, 0.44, 10, true)
		k.call("cyl", "mb.silk.red", pos + sp + Vector3(0, 0.47, 0), 0.32, 0.10, 10, false)


## Carved Cedar & Silk Cushioned Bench with sturdy legs & clean seat offset (0 seated clipping!).
static func cushioned_bench(k: RefCounted, pos: Vector3, length := 2.4, axis := "x", silk_key := "mb.silk.teal", back_dir := -1.0) -> void:
	var half_l := length * 0.5 - 0.24
	for u: float in [-half_l, half_l]:
		var lp := pos + (Vector3(u, 0.22, 0) if axis == "x" else Vector3(0, 0.22, u))
		k.call("bx", "mb.cedar", lp, Vector3(0.16, 0.44, 0.62) if axis == "x" else Vector3(0.62, 0.44, 0.16), true)
	var ssz := Vector3(length, 0.12, 0.72) if axis == "x" else Vector3(0.72, 0.12, length)
	k.call("bx", "mb.cedar", pos + Vector3(0, 0.46, 0), ssz, true)
	k.call("bx", silk_key,   pos + Vector3(0, 0.56, 0), ssz * Vector3(0.94, 0.85, 0.90), false)
	if absf(back_dir) > 0.1:
		var boff := Vector3(0, 0.84, back_dir * 0.34) if axis == "x" else Vector3(back_dir * 0.34, 0.84, 0)
		var bsz  := Vector3(length, 0.62, 0.10) if axis == "x" else Vector3(0.10, 0.62, length)
		k.call("bx", "mb.rosewood", pos + boff, bsz, true)


## Helper: True Smooth 3D Continuous Solid Circular Hoop in any plane (u_ax, v_ax) — ZERO Minecraft cubes!
static func _smooth_hoop(k: RefCounted, key: String, ctr: Vector3, u_ax: Vector3, v_ax: Vector3, r_in: float, r_out: float, half_t: float, segs := 20) -> void:
	var u := u_ax.normalized()
	var v := v_ax.normalized()
	var w := u.cross(v).normalized()
	for i in segs:
		var a0 := TAU * float(i) / float(segs)
		var a1 := TAU * float(i + 1) / float(segs)
		var d0 := u * cos(a0) + v * sin(a0)
		var d1 := u * cos(a1) + v * sin(a1)
		var dm := (d0 + d1).normalized()
		var o0p := ctr + d0 * r_out + w * half_t; var o0m := ctr + d0 * r_out - w * half_t
		var o1p := ctr + d1 * r_out + w * half_t; var o1m := ctr + d1 * r_out - w * half_t
		var i0p := ctr + d0 * r_in  + w * half_t; var i0m := ctr + d0 * r_in  - w * half_t
		var i1p := ctr + d1 * r_in  + w * half_t; var i1m := ctr + d1 * r_in  - w * half_t
		k.call("quad", key, o0m, o0p, o1p, o1m,  dm)
		k.call("quad", key, i0p, i0m, i1m, i1p, -dm)
		k.call("quad", key, i0p, o0p, o1p, i1p,  w)
		k.call("quad", key, o0m, i0m, i1m, o1m, -w)


## Helper: True Smooth Tapered 3D Angled Cylindrical Tube along ANY axis p0 -> p1 (ZERO stair-stepped blocks!)
static func _angled_tube(k: RefCounted, key: String, p0: Vector3, p1: Vector3, r0: float, r1: float, segs := 12) -> void:
	var dv := p1 - p0
	if dv.length() < 0.01:
		return
	var ax := dv.normalized()
	var ref := Vector3.UP if absf(ax.y) < 0.92 else Vector3.RIGHT
	var u := ax.cross(ref).normalized()
	var v := ax.cross(u).normalized()
	for i in segs:
		var a0 := TAU * float(i) / float(segs)
		var a1 := TAU * float(i + 1) / float(segs)
		var d0 := u * cos(a0) + v * sin(a0)
		var d1 := u * cos(a1) + v * sin(a1)
		var dm := (d0 + d1).normalized()
		k.call("quad", key, p0 + d0 * r0, p0 + d1 * r0, p1 + d1 * r1, p1 + d0 * r1, dm)


## Hypocaust Geothermal Spring-Head Diverter Manifold (split bedplate, FULL FLOOR-TO-CEILING COLLARED risers, SMOOTH spoked brass wheels!).
static func diverter_manifold(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> void:
	# Split volcanic basalt bedplate strictly across X = 0.0 so Shot 19 NEVER culls the west foundation!
	k.call("bx", "mb.basalt.d", Vector3(-1.66, pos.y + 0.36, pos.z), Vector3(3.30, 0.72, 2.20), true)
	k.call("bx", "mb.basalt.d", Vector3( 2.66, pos.y + 0.36, pos.z), Vector3(5.30, 0.72, 2.20), true)
	k.call("bx", "mb.iron",     Vector3(-1.66, pos.y + 0.76, pos.z), Vector3(3.16, 0.10, 1.90), false)
	k.call("bx", "mb.iron",     Vector3( 2.66, pos.y + 0.76, pos.z), Vector3(5.16, 0.10, 1.90), false)
	# Heavy riveted horizontal copper collector drums + upper collector manifold tying ALL 3 risers together (0 severed stubs!)
	k.call("pipe_h", "mb.copper", pos + Vector3(-3.8, 1.48, -0.25), pos + Vector3(3.8, 1.48, -0.25), 0.36, "mb.brass")
	k.call("pipe_h", "mb.copper", pos + Vector3(-3.8, 2.65, -0.35), pos + Vector3(3.8, 2.65, -0.35), 0.22, "mb.brass")
	k.call("pipe_h", "mb.copper", pos + Vector3(-2.6, 3.25, -0.25), pos + Vector3(2.6, 3.25, -0.25), 0.20, "mb.brass")
	# Flanged cast-brass T-junction collars joining ALL 3 risers into the upper collector header!
	for tx_j: float in [-2.6, 0.0, 2.6]:
		k.call("cyl", "mb.brass", pos + Vector3(tx_j, 3.25, -0.25), 0.36, 0.50, 14, false)
	# Three towering FLOOR-TO-CEILING copper pressure risers collared cleanly INTO the basalt vault ceiling!
	for i in 3:
		var wx := -2.6 + float(i) * 2.6
		k.call("cyl", "mb.brass",  pos + Vector3(wx, 0.88, -0.25), 0.36, 0.22, 12, false)     # bolted floor base flange!
		k.call("cyl", "mb.copper", pos + Vector3(wx, 2.52, -0.25), 0.24, 3.68, 14, true)      # y=0.68..4.36 (bedded inside plinth & +0.76 m inside ceiling slab!)
		k.call("cyl", "mb.brass",  pos + Vector3(wx, 3.74, -0.25), 0.38, 0.20, 14, false)     # bolted cast-brass vault-arch ceiling collar flange!
		k.call("cyl", "mb.brass",  pos + Vector3(wx, 1.48, -0.25), 0.33, 0.38, 12, false)
		k.call("bx",  "mb.iron",   pos + Vector3(wx, 1.48,  0.22), Vector3(0.11, 0.11, 0.62), false)
		# True machined circular 18-segment brass handwheel rim + 6 angled cylindrical spokes!
		var wc := pos + Vector3(wx, 1.48, 0.54)
		_smooth_hoop(k, "mb.brass", wc, Vector3.RIGHT, Vector3.UP, 0.36, 0.48, 0.042, 18)
		for si in 6:
			var a := TAU * float(si) / 6.0
			var sp_end := wc + Vector3(cos(a) * 0.39, sin(a) * 0.39, 0.0)
			_angled_tube(k, "mb.gilt", wc, sp_end, 0.028, 0.024, 6)
		_angled_tube(k, "mb.copper", wc - Vector3(0, 0, 0.06), wc + Vector3(0, 0, 0.08), 0.10, 0.09, 10)
		num_medallion(z, pos + Vector3(wx, 2.38, 0.05), Vector3(0, 0, 0), "", lmask, Color(1.0, 0.88, 0.44), 0.90)


## Sculpted Columnar Mediterranean/Xanadui Flame Cypress in Travertine Planter (organic 12-station silhouette!).
static func cypress_planter(k: RefCounted, pos: Vector3, scale_k := 1.0) -> void:
	k.call("bx",  "mb.sinter", pos + Vector3(0, 0.40, 0), Vector3(1.45, 0.80, 1.45), true)
	k.call("bx",  "mb.turf",   pos + Vector3(0, 0.82, 0), Vector3(1.18, 0.08, 1.18), false)
	k.call("cyl", "mb.bark",   pos + Vector3(0, 0.82 + 0.65 * scale_k, 0), 0.14 * scale_k, 1.30 * scale_k, 10, false)
	var prof: Array[Vector2] = [
		Vector2(0.18 * scale_k, 0.00),
		Vector2(0.56 * scale_k, 0.32 * scale_k),
		Vector2(0.68 * scale_k, 0.78 * scale_k),
		Vector2(0.60 * scale_k, 1.24 * scale_k),
		Vector2(0.64 * scale_k, 1.68 * scale_k),
		Vector2(0.52 * scale_k, 2.18 * scale_k),
		Vector2(0.54 * scale_k, 2.58 * scale_k),
		Vector2(0.40 * scale_k, 3.05 * scale_k),
		Vector2(0.26 * scale_k, 3.48 * scale_k),
		Vector2(0.12 * scale_k, 3.84 * scale_k),
		Vector2(0.03 * scale_k, 4.10 * scale_k),
	]
	k.call("lathe_at", "mb.leaf", Vector2(pos.x, pos.z), prof, 12, pos.y + 1.22 * scale_k)


## Sculpted Bare-Ground Columnar Landscape Flame Cypress for Lake Erehwon shores & hills!
static func landscape_cypress(k: RefCounted, pos: Vector3, scale_k := 1.4) -> void:
	k.call("cyl", "mb.bark", pos + Vector3(0, 0.95 * scale_k, 0), 0.22 * scale_k, 1.90 * scale_k, 10, false)
	var prof: Array[Vector2] = [
		Vector2(0.26 * scale_k, 0.00),
		Vector2(0.92 * scale_k, 0.45 * scale_k),
		Vector2(1.12 * scale_k, 1.15 * scale_k),
		Vector2(0.98 * scale_k, 1.85 * scale_k),
		Vector2(1.04 * scale_k, 2.48 * scale_k),
		Vector2(0.84 * scale_k, 3.18 * scale_k),
		Vector2(0.64 * scale_k, 3.85 * scale_k),
		Vector2(0.40 * scale_k, 4.45 * scale_k),
		Vector2(0.18 * scale_k, 4.98 * scale_k),
		Vector2(0.04 * scale_k, 5.40 * scale_k),
	]
	k.call("lathe_at", "mb.leaf", Vector2(pos.x, pos.z), prof, 12, pos.y + 1.25 * scale_k)


## Wall-Mounted Pierced Brass Sconce Fixture (guarantees EVERY wall light has an authentic physical fixture!).
static func wall_sconce(k: RefCounted, pos: Vector3, normal_dir: Vector3, glow_key := "mb.glow.amber") -> void:
	var n := normal_dir.normalized()
	var back_sz := Vector3(0.08, 0.52, 0.26) if absf(n.x) > 0.5 else Vector3(0.26, 0.52, 0.08)
	k.call("bx",  "mb.brass",  pos, back_sz, false)
	k.call("bx",  "mb.brass",  pos + n * 0.14 - Vector3(0, 0.12, 0), Vector3(0.24, 0.06, 0.08) if absf(n.x) > 0.5 else Vector3(0.08, 0.06, 0.24), false)
	var lp := pos + n * 0.26 + Vector3(0, 0.06, 0)
	k.call("cyl", "mb.brass",  lp - Vector3(0, 0.16, 0), 0.13, 0.06, 10, false)
	k.call("cyl", glow_key,    lp, 0.11, 0.28, 10, false)
	k.call("cyl", "mb.gilt",   lp + Vector3(0, 0.18, 0), 0.14, 0.08, 10, false)


## True Smooth Open-Ring Gilded Brass Armillary Astrolabe (3 intersecting machined brass hoops — ZERO cubes!).
static func armillary_astrolabe(k: RefCounted, pos: Vector3) -> void:
	var ped_p: Array[Vector2] = [Vector2(0.42, 0.0), Vector2(0.22, 0.36), Vector2(0.16, 0.78), Vector2(0.28, 0.94), Vector2(0.10, 1.06)]
	k.call("lathe_at", "mb.brass", Vector2(pos.x, pos.z), ped_p, 14, pos.y)
	var ctr := pos + Vector3(0.0, 1.82, 0.0)
	var R := 0.86
	# 1) Outer vertical meridian hoop (Z-Y plane)
	_smooth_hoop(k, "mb.brass", ctr, Vector3.BACK, Vector3.UP, R - 0.08, R, 0.032, 24)
	# 2) Horizontal gilded horizon / celestial equator ring (X-Z plane)
	_smooth_hoop(k, "mb.gilt", ctr, Vector3.RIGHT, Vector3.BACK, R - 0.12, R - 0.04, 0.038, 24)
	# 3) Tilted ecliptic zodiac band (inclined 26° around Z!)
	var u_ec := Vector3(cos(0.45), sin(0.45), 0.0)
	_smooth_hoop(k, "mb.gilt", ctr, u_ec, Vector3.BACK, R - 0.18, R - 0.10, 0.055, 24)
	# 4) Perpendicular inner colure ring (X-Y plane)
	_smooth_hoop(k, "mb.brass", ctr, Vector3.RIGHT, Vector3.UP, R - 0.24, R - 0.18, 0.024, 20)
	# Inclined polar axis arrow spindle + sculpted terrestrial brass sphere at center
	var ax_p := Vector3(-sin(0.45), cos(0.45), 0.0)
	_angled_tube(k, "mb.brass", ctr - ax_p * (R * 1.12), ctr + ax_p * (R * 1.18), 0.026, 0.022, 8)
	var orb_p: Array[Vector2] = [Vector2(0.04, 0.0), Vector2(0.14, 0.07), Vector2(0.17, 0.15), Vector2(0.14, 0.23), Vector2(0.04, 0.30)]
	k.call("lathe_at", "mb.gilt", Vector2(ctr.x, ctr.z), orb_p, 12, ctr.y - 0.15)


## Prominent Smooth Tapered Brass Equatorial Sighting Telescope on Splayed Mahogany Tripod (ZERO stair blocks!).
static func brass_telescope(k: RefCounted, pos: Vector3) -> void:
	var head := pos + Vector3(0.0, 1.44, 0.0)
	# 3 genuinely angled splayed mahogany tripod legs with brass foot ferrules!
	for i in 3:
		var a := TAU * float(i) / 3.0 + 0.45
		var foot := pos + Vector3(cos(a) * 0.56, 0.0, sin(a) * 0.56)
		_angled_tube(k, "mb.mahogany", foot, head, 0.048, 0.042, 8)
		k.call("cyl", "mb.brass", foot + Vector3(0, 0.06, 0), 0.058, 0.12, 8, false)
	k.call("cyl", "mb.brass", head, 0.20, 0.18, 12, true)
	k.call("cyl", "mb.gilt",  head + Vector3(0, 0.26, 0), 0.12, 0.34, 12, false)
	# Sleek continuous tapered multi-draw-tube brass refractor aimed smoothly skyward!
	var p_eye := head + Vector3(-0.78, 0.06,  0.42)
	var p_mid := head + Vector3( 0.20, 0.54, -0.06)
	var p_obj := head + Vector3( 1.24, 1.06, -0.58)
	var p_dew := head + Vector3( 1.54, 1.21, -0.73)
	_angled_tube(k, "mb.brass", p_eye, p_mid, 0.072, 0.108, 12)
	_angled_tube(k, "mb.gilt",  p_mid, p_obj, 0.118, 0.148, 12)
	_angled_tube(k, "mb.brass", p_obj, p_dew, 0.162, 0.168, 12)         # flared objective dew shield!
	# Brass brass focus knob & parallel side finder scope!
	var up_f := Vector3(0.0, 0.22, 0.0)
	_angled_tube(k, "mb.gilt", p_eye + up_f + (p_mid - p_eye) * 0.35, p_mid + up_f + (p_obj - p_mid) * 0.45, 0.036, 0.044, 8)
	_angled_tube(k, "mb.brass", p_eye - (p_mid - p_eye).normalized() * 0.22, p_eye, 0.042, 0.056, 10)

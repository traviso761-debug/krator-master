extends RefCounted
## BESPOKE SCULPTED ARCHITECTURAL & BIOTECH PROPS FOR THE DALAB MISSION IN THALABA (2026-12-30).
## Zero plain boxes: sculpted lathe vessels, curved pleached root arches, smooth multi-lobe
## caldera canopies, Sveshtari 4-arm Telamon reliefs, dark-bezel God-Terminal stele,
## non-English numeric brass plaques ("09", "11", "217"), and readable cultural boots.

const KMeshyProps := preload("res://data/props/xanadu_landmarks/kmeshy_props.gd")


## Crisp non-English numeric brass/slate plaque (ONLY numerals "09", "11", "217" — zero English prose!).
static func num_plaque(parent: Node3D, pos: Vector3, rot_deg: Vector3, txt: String, layer_mask: int, fg := Color(0.98, 0.88, 0.46), scale_k := 1.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)
	var plate := MeshInstance3D.new()
	var pm := BoxMesh.new()
	var pw := (0.28 + 0.14 * float(txt.length())) * scale_k
	var ph := 0.28 * scale_k
	pm.size = Vector3(pw, ph, 0.03)
	plate.mesh = pm
	plate.layers = layer_mask
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.11, 0.12, 0.13)
	sm.metallic = 0.55
	sm.roughness = 0.42
	plate.material_override = sm
	root.add_child(plate)
	var rim := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(pw + 0.04, ph + 0.04, 0.02)
	rim.mesh = rm
	rim.position = Vector3(0.0, 0.0, -0.008)
	rim.layers = layer_mask
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.76, 0.56, 0.24)
	rmat.metallic = 0.88
	rmat.roughness = 0.28
	rim.material_override = rmat
	root.add_child(rim)
	var lbl := Label3D.new()
	lbl.text = txt
	lbl.position = Vector3(0.0, 0.0, 0.022)
	lbl.pixel_size = 0.0044 * scale_k
	lbl.font_size = 44
	lbl.outline_size = 5
	lbl.modulate = fg
	lbl.outline_modulate = Color(0.05, 0.04, 0.03)
	lbl.shaded = false
	lbl.layers = layer_mask
	root.add_child(lbl)
	return root


## Radiating All-Seeing Eye wall medallion (turquoise kashi disk + copper sun-rays + carved iris).
static func rayed_eye(k: RefCounted, pos: Vector3, normal_axis := "z", radius := 0.85, solid := false, face_sign := 1.0) -> void:
	var n := 12
	if normal_axis == "z":
		k.call("bx", "td.bronze.d", pos, Vector3(radius * 1.45, radius * 1.45, 0.08), solid)
		k.call("bx", "td.kashi", pos + Vector3(0, 0, face_sign * 0.05), Vector3(radius * 1.12, radius * 0.68, 0.05), false)
		k.call("bx", "td.gilt", pos + Vector3(0, 0, face_sign * 0.09), Vector3(radius * 0.34, radius * 0.34, 0.04), false)
		k.call("bx", "td.andesite.d", pos + Vector3(0, 0, face_sign * 0.12), Vector3(radius * 0.15, radius * 0.15, 0.03), false)
		for i in n:
			var a := TAU * float(i) / float(n)
			var rx := cos(a) * radius * 0.86
			var ry := sin(a) * radius * 0.86
			k.call("bx", "td.copper", pos + Vector3(rx, ry, face_sign * 0.04), Vector3(0.11, 0.11, 0.06), false)
	else:
		k.call("bx", "td.bronze.d", pos, Vector3(0.08, radius * 1.45, radius * 1.45), solid)
		k.call("bx", "td.kashi", pos + Vector3(face_sign * 0.05, 0, 0), Vector3(0.05, radius * 0.68, radius * 1.12), false)
		k.call("bx", "td.gilt", pos + Vector3(face_sign * 0.09, 0, 0), Vector3(0.04, radius * 0.34, radius * 0.34), false)
		k.call("bx", "td.andesite.d", pos + Vector3(face_sign * 0.12, 0, 0), Vector3(0.03, radius * 0.15, radius * 0.15), false)
		for i in n:
			var a := TAU * float(i) / float(n)
			var rz := cos(a) * radius * 0.86
			var ry := sin(a) * radius * 0.86
			k.call("bx", "td.copper", pos + Vector3(face_sign * 0.04, ry, rz), Vector3(0.06, 0.11, 0.11), false)


## Monumental Tiwanaku Toll Trilithon straddling an east-west avenue (4.8 m H x 3.4 m W clear).
static func trilithon_gate(k: RefCounted, x: float, y: float, z: float) -> void:
	for s: float in [-1.0, 1.0]:
		var pz := z + s * 2.75
		k.call("bx", "td.andesite.d", Vector3(x, y + 0.35, pz), Vector3(2.45, 0.70, 2.25), true)
		k.call("bx", "td.andesite", Vector3(x, y + 2.75, pz), Vector3(1.90, 4.15, 1.75), true)
		k.call("bx", "td.carved", Vector3(x, y + 4.95, pz), Vector3(2.15, 0.42, 1.95), true)
		for sx: float in [-1.0, 1.0]:
			k.call("bx", "td.copper", Vector3(x + sx * 0.99, y + 3.10, pz), Vector3(0.08, 1.60, 0.92), false)
			k.call("bx", "td.kashi", Vector3(x + sx * 1.04, y + 3.10, pz), Vector3(0.05, 1.05, 0.54), false)
	k.call("bx", "td.andesite", Vector3(x, y + 5.75, z), Vector3(2.05, 1.30, 8.20), true)
	k.call("bx", "td.shumar", Vector3(x, y + 6.58, z), Vector3(2.30, 0.40, 8.60), true)
	k.call("bx", "td.carved", Vector3(x, y + 7.12, z), Vector3(1.75, 0.72, 4.80), true)
	k.call("bx", "td.copper", Vector3(x, y + 7.62, z), Vector3(1.20, 0.32, 2.80), false)
	rayed_eye(k, Vector3(x - 0.90, y + 7.05, z), "x", 0.72, false, -1.0)
	rayed_eye(k, Vector3(x + 0.90, y + 7.05, z), "x", 0.72, false, 1.0)
	for s: float in [-1.0, 1.0]:
		var bz := z + s * 4.25
		k.call("bx", "td.bronze.d", Vector3(x, y + 5.20, z + s * 3.85), Vector3(0.16, 0.16, 1.65), false)
		k.call("bx", "td.banner.eye", Vector3(x, y + 3.45, bz), Vector3(0.06, 3.25, 0.95), false)
		k.call("bx", "td.gilt", Vector3(x, y + 1.80, bz), Vector3(0.10, 0.12, 1.02), false)
		k.call("bx", "td.gilt", Vector3(x, y + 3.65, bz), Vector3(0.10, 0.56, 0.56), false)


## Sveshtari Four-Arm Giant Telamon Pier (sculpted tapered relief + bronze solar discs + stepped capital).
static func telamon_pier(k: RefCounted, pos: Vector3, face_dir: float = 1.0, h: float = 10.6) -> void:
	# Stepped octagonal basalt plinth
	k.call("bx", "td.andesite.d", pos + Vector3(0, 0.42, 0), Vector3(1.92, 0.84, 1.92), true)
	k.call("bx", "td.andesite",   pos + Vector3(0, 1.08, 0), Vector3(1.56, 0.48, 1.56), true)
	# Main battered load-bearing stone shaft with vertical corner chamfers
	var shaft_h := h - 2.30
	k.call("bx", "td.shumar.d", pos + Vector3(0, 1.34 + shaft_h * 0.5, 0), Vector3(1.16, shaft_h, 1.16), true)
	k.call("bx", "td.andesite", pos + Vector3(0, 1.34 + shaft_h * 0.5, 0), Vector3(1.26, shaft_h - 0.5, 0.68), false)
	k.call("bx", "td.andesite", pos + Vector3(0, 1.34 + shaft_h * 0.5, 0), Vector3(0.68, shaft_h - 0.5, 1.26), false)
	# Carved Sveshtari 4-Arm Giant figure emerging proudly on the inward face
	var fz := face_dir * 0.64
	# Tapered fluted ceremonial kilt & wide bronze waist belt
	k.call("cyl", "td.carved", pos + Vector3(0, 2.52, fz * 0.92), 0.50, 2.15, 10, false)
	k.call("bx",  "td.copper", pos + Vector3(0, 3.62, fz * 1.04), Vector3(1.06, 0.24, 0.46), false)
	# Sculpted broad chest, pectoral plates & tapered collar
	k.call("bx",  "td.shumar", pos + Vector3(0, 4.62, fz * 1.06), Vector3(1.14, 1.58, 0.48), false)
	for sx: float in [-0.26, 0.26]:
		k.call("bx", "td.carved", pos + Vector3(sx, 4.88, fz * 1.28), Vector3(0.42, 0.54, 0.16), false)
	# Sculpted ovoid bearded Giant head, brow ridge & stepped Tiwanaku copper crown
	k.call("cyl", "td.carved", pos + Vector3(0, 5.88, fz * 1.10), 0.34, 0.86, 12, false)
	k.call("bx",  "td.andesite.d", pos + Vector3(0, 5.56, fz * 1.34), Vector3(0.44, 0.44, 0.22), false) # carved braided beard
	k.call("bx",  "td.shumar", pos + Vector3(0, 6.06, fz * 1.34), Vector3(0.56, 0.16, 0.22), false)      # stern brow ridge
	k.call("cyl", "td.copper", pos + Vector3(0, 6.46, fz * 1.10), 0.42, 0.26, 12, false)
	k.call("cyl", "td.gilt",   pos + Vector3(0, 6.70, fz * 1.10), 0.28, 0.16, 10, false)
	# Sculpted tapered 4-arm reliefs (curved cylindrical upper & lower arms + round bronze solar discs!)
	for sx: float in [-1.0, 1.0]:
		# Upper arms sweeping gracefully upward to brace the carved corbel capital
		k.call("cyl", "td.shumar", pos + Vector3(sx * 0.64, 5.45, fz * 0.94), 0.18, 0.72, 10, false)
		k.call("cyl", "td.shumar", pos + Vector3(sx * 0.78, 6.18, fz * 0.90), 0.16, 0.82, 10, false)
		k.call("cyl", "td.carved", pos + Vector3(sx * 0.82, 6.74, fz * 0.86), 0.20, 0.36, 10, false)
		# Lower arms flexing out to hold ceremonial cast-bronze sun discs with kashi eye cores!
		k.call("cyl", "td.shumar", pos + Vector3(sx * 0.68, 4.30, fz * 0.96), 0.16, 0.56, 10, false)
		k.call("cyl", "td.carved", pos + Vector3(sx * 0.90, 4.78, fz * 1.04), 0.14, 0.76, 10, false)
		k.call("bx",  "td.copper", pos + Vector3(sx * 0.94, 5.30, fz * 1.12), Vector3(0.42, 0.42, 0.12), false)
		k.call("bx",  "td.kashi",  pos + Vector3(sx * 0.94, 5.30, fz * 1.19), Vector3(0.20, 0.20, 0.05), false)
	# Stepped carved impost capital meeting ceiling truss cleanly
	k.call("bx", "td.carved",   pos + Vector3(0, h - 0.82, 0), Vector3(1.52, 0.44, 1.52), true)
	k.call("bx", "td.copper",   pos + Vector3(0, h - 0.52, 0), Vector3(1.68, 0.14, 1.68), false)
	k.call("bx", "td.andesite", pos + Vector3(0, h - 0.22, 0), Vector3(1.96, 0.44, 1.96), true)


## Ribbed Glazed Celadon Stoneware Biogel Fermentation Tun (h = 4.9 m, 24-seg smooth glaze, copper hoops, graduated sight-glass).
static func biogel_tun(k: RefCounted, pos: Vector3, glowing := true, z: Node3D = null, lmask := -1, yaw := 0.0) -> void:
	k.call("cyl", "td.andesite.d", pos + Vector3(0, 0.28, 0), 1.82, 0.56, 24, true)
	var _meshy_vat: Node3D = null
	if z != null:
		_meshy_vat = KMeshyProps.place(z, "meshy_thalaba_biogel_vat", pos + Vector3(0, 0.56, 0), yaw, 4.30, true, true, lmask)
	if _meshy_vat == null:
		var prof: Array[Vector2] = [
			Vector2(1.42, 0.54), Vector2(1.68, 1.15), Vector2(1.74, 2.35),
			Vector2(1.62, 3.65), Vector2(1.30, 4.28), Vector2(0.82, 4.65), Vector2(0.42, 4.88),
		]
		k.call("lathe_at", "td.celadon", Vector2(pos.x, pos.z), prof, 24, pos.y)
		# Strictly interior collision cylinder (r=1.32 < min lathe r=1.42 -> zero dark sawtooth bleed through glaze!)
		k.call("cyl", "td.celadon.d", pos + Vector3(0, 2.40, 0), 1.32, 3.50, 12, true)
		for hy: float in [1.15, 2.05, 2.95, 3.80]:
			var hr := 1.76 if hy < 3.5 else 1.56
			k.call("cyl", "td.copper", pos + Vector3(0, hy, 0), hr, 0.14, 24, false)
		for i in 6:
			var a := TAU * float(i) / 6.0
			k.call("cyl", "td.celadon.d", pos + Vector3(cos(a) * 1.76, 2.38, sin(a) * 1.76), 0.085, 2.36, 8, false)
		for sz: float in [-1.0, 1.0]:
			k.call("bx", "td.bronze.d", pos + Vector3(0, 2.45, sz * 1.75), Vector3(0.48, 2.25, 0.12), false)
			k.call("bx", "td.glow.biogel" if glowing else "td.celadon.d", pos + Vector3(0, 2.45, sz * 1.80), Vector3(0.32, 2.00, 0.05), false)
			for gy: float in [1.75, 2.20, 2.65, 3.10]:
				k.call("bx", "td.bronze.d", pos + Vector3(0, gy, sz * 1.835), Vector3(0.36, 0.045, 0.03), false)
	k.call("cyl", "td.copper", pos + Vector3(0, 5.10, 0), 0.36, 0.56, 16, false)
	k.call("cyl", "td.copper.w", pos + Vector3(0, 6.85, 0), 0.16, 3.10, 12, false)


## Centerpiece Flesh-Shaper's Grafting Vat-Couch Rig (sculpted twin copper arches + cylindrical glowing biogel column!).
static func vat_couch_rig(k: RefCounted, pos: Vector3) -> void:
	# Stepped circular celadon & basalt dais (top = pos.y + 0.48 = +0.88 m!)
	k.call("cyl", "td.andesite.d", pos + Vector3(0, 0.14, 0), 3.65, 0.28, 24, true)
	k.call("cyl", "td.celadon",    pos + Vector3(0, 0.38, 0), 3.05, 0.20, 24, true)
	k.call("cyl", "td.copper",     pos + Vector3(0, 0.49, 0), 2.95, 0.04, 24, false)
	# Sculpted glazed-stoneware surgical pedestal & contoured leather cradle
	var ped_prof: Array[Vector2] = [
		Vector2(0.88, 0.48), Vector2(0.72, 0.72), Vector2(0.64, 1.02), Vector2(0.82, 1.24),
	]
	k.call("lathe_at", "td.celadon.d", Vector2(pos.x, pos.z), ped_prof, 16, pos.y)
	k.call("bx", "td.celadon.d", pos + Vector3(0, 0.86, 0), Vector3(1.10, 0.74, 2.30), true)
	k.call("bx", "td.glaze",     pos + Vector3(0, 1.32, 0), Vector3(1.30, 0.20, 2.76), true)
	k.call("bx", "td.copper",    pos + Vector3(0, 1.32, 0), Vector3(1.36, 0.08, 2.82), false)
	k.call("bx", "td.leather",   pos + Vector3(0, 1.48, -0.06), Vector3(1.04, 0.14, 2.36), false)
	k.call("bx", "td.glaze",     pos + Vector3(0, 1.62, -1.04), Vector3(0.86, 0.26, 0.46), false)
	k.call("cyl", "td.copper",   pos + Vector3(0, 1.56,  0.72), 0.56, 0.06, 12, false) # chest restraint arc
	# Twin sleek continuous bronze-and-celadon surgical stanchion columns & overhead gilt cantilever arms (ZERO staircase artifacts!)
	for sx: float in [-1.0, 1.0]:
		k.call("cyl", "td.celadon.d", pos + Vector3(sx * 2.38, 0.88, 0), 0.28, 0.80, 14, true)
		k.call("cyl", "td.copper",    pos + Vector3(sx * 2.38, 1.32, 0), 0.30, 0.12, 14, false)
		k.call("cyl", "td.bronze",    pos + Vector3(sx * 2.38, 3.00, 0), 0.12, 3.32, 12, false)
		for cy: float in [2.10, 3.10, 4.10]:
			k.call("cyl", "td.gilt", pos + Vector3(sx * 2.38, cy, 0), 0.16, 0.10, 12, false)
		k.call("cyl", "td.copper",    pos + Vector3(sx * 2.38, 4.66, 0), 0.20, 0.22, 12, false)
		# Horizontal bronze-and-gilt cantilever arm locking column cleanly into the overhead halo ring!
		k.call("bx",  "td.bronze",    pos + Vector3(sx * 1.92, 4.66, 0), Vector3(0.96, 0.18, 0.20), false)
		k.call("bx",  "td.gilt",      pos + Vector3(sx * 1.92, 4.78, 0), Vector3(0.84, 0.06, 0.14), false)
		# Diagonal gusset brace & sculpted brass surgical tray beside couch
		k.call("bx",  "td.copper",    pos + Vector3(sx * 2.08, 4.30, 0), Vector3(0.56, 0.14, 0.14), false)
		k.call("cyl", "td.bronze",    pos + Vector3(sx * 1.42, 0.92, 0.52), 0.05, 0.88, 8, false)
		k.call("cyl", "td.gilt",      pos + Vector3(sx * 1.42, 1.38, 0.52), 0.34, 0.05, 14, false)
		k.call("cyl", "td.glow.god",  pos + Vector3(sx * 1.36, 1.48, 0.46), 0.04, 0.18, 8, false)
		k.call("cyl", "td.glow.biogel", pos + Vector3(sx * 1.50, 1.48, 0.58), 0.04, 0.18, 8, false)
		# Suspended surgical spot-lamp arm hanging from the cantilever
		k.call("cyl", "td.copper",    pos + Vector3(sx * 1.52, 3.92, -0.32), 0.038, 1.36, 8, false)
		k.call("cyl", "td.glow.god",  pos + Vector3(sx * 1.52, 3.20, -0.32), 0.15, 0.12, 12, false)
	# Overhead sculpted cold teal-white God's Light surgical halo ring (lathe_at!)
	var halo_prof: Array[Vector2] = [
		Vector2(1.22, 4.42), Vector2(1.64, 4.54), Vector2(1.64, 4.78), Vector2(1.18, 4.92),
	]
	k.call("lathe_at", "td.anc.trim", Vector2(pos.x, pos.z), halo_prof, 24, pos.y)
	k.call("cyl", "td.copper",   pos + Vector3(0, 4.66, 0), 1.68, 0.08, 24, false)
	k.call("cyl", "td.glow.god", pos + Vector3(0, 4.40, 0), 1.18, 0.12, 24, false)
	# Cylindrical glowing emerald-teal biogel suspension column framed by 6 sleek vertical copper flutes + collar rings!
	# (ZERO opaque glass boxes hiding the glowing core!)
	var col_y0 := 4.86
	var col_h := 6.00
	k.call("cyl", "td.glow.biogel", pos + Vector3(0, col_y0 + col_h * 0.5, 0), 0.42, col_h, 18, false)
	for fi in 6:
		var a := float(fi) * TAU / 6.0
		k.call("cyl", "td.copper", pos + Vector3(cos(a) * 0.52, col_y0 + col_h * 0.5, sin(a) * 0.52), 0.036, col_h + 0.12, 8, false)
	for ry: float in [5.5, 7.0, 8.5, 10.0]:
		k.call("cyl", "td.gilt", pos + Vector3(0, ry, 0), 0.56, 0.10, 18, false)
	# Sculpted celadon-and-copper collector bell joining the dome oculus overhead!
	var bell_prof: Array[Vector2] = [
		Vector2(0.58, 10.75), Vector2(0.95, 11.08), Vector2(1.42, 11.45), Vector2(1.62, 11.82),
	]
	k.call("lathe_at", "td.celadon", Vector2(pos.x, pos.z), bell_prof, 20, pos.y)
	k.call("cyl", "td.copper", pos + Vector3(0, 11.12, 0), 1.02, 0.10, 20, false)


## Pre-Cataclysm God-Terminal Relay Shrine (smooth white Ancient alloy + dark-bezel sacred English stele!).
static func god_terminal_shrine(k: RefCounted, parent: Node3D, pos: Vector3, layer_mask: int) -> Dictionary:
	k.call("bx", "td.anc.trim",  pos + Vector3(0, 0.25, 0), Vector3(4.60, 0.50, 3.60), true)
	k.call("bx", "td.anc.white", pos + Vector3(0, 0.58, 0), Vector3(3.80, 0.16, 2.90), true)
	k.call("bx", "td.anc.white", pos + Vector3(0.55, 2.18, 0), Vector3(1.50, 3.42, 2.46), true)
	k.call("bx", "td.anc.trim",  pos + Vector3(0.55, 3.98, 0), Vector3(1.68, 0.24, 2.64), true)
	# Recessed dark magnetic tape-reel bay & glowing cold teal optical iris
	k.call("bx", "td.andesite.d", pos + Vector3(-0.22, 2.52, 0), Vector3(0.16, 1.48, 1.84), false)
	k.call("bx", "td.glow.god",   pos + Vector3(-0.28, 2.10, 0), Vector3(0.06, 0.36, 0.36), false)
	# Dark anodized bezel header plate right above tape reels so sacred High-Tongue prompt pops with generous margins!
	k.call("bx", "td.anc.trim",   pos + Vector3(-0.20, 3.54, 0), Vector3(0.14, 0.66, 2.48), false)
	k.call("bx", "td.andesite.d", pos + Vector3(-0.26, 3.54, 0), Vector3(0.10, 0.54, 2.36), false)
	# Sloped punch-card desk & keyboard console projecting toward visitor (-X)
	k.call("bx", "td.anc.trim",   pos + Vector3(-0.55, 1.05, 0), Vector3(0.86, 0.22, 1.74), true)
	k.call("bx", "td.andesite.d", pos + Vector3(-0.62, 1.20, 0), Vector3(0.54, 0.08, 1.36), false)
	k.call("bx", "td.glow.god",   pos + Vector3(-0.48, 1.24, 0.48), Vector3(0.14, 0.04, 0.28), false)
	var reels: Array[Node3D] = []
	for sz: float in [-0.46, 0.46]:
		var pivot := Node3D.new()
		pivot.position = pos + Vector3(-0.32, 2.80, sz)
		parent.add_child(pivot)
		var rim := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.34; cm.bottom_radius = 0.34; cm.height = 0.07; cm.radial_segments = 18
		rim.mesh = cm
		rim.rotation.z = PI * 0.5
		rim.layers = layer_mask
		var rm := StandardMaterial3D.new()
		rm.albedo_color = Color(0.76, 0.72, 0.62); rm.metallic = 0.85; rm.roughness = 0.30
		rim.material_override = rm
		pivot.add_child(rim)
		for sp in 3:
			var bar := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.09, 0.58, 0.06)
			bar.mesh = bm
			bar.rotation.x = float(sp) * PI / 3.0
			bar.layers = layer_mask
			var sm := StandardMaterial3D.new()
			sm.albedo_color = Color(0.16, 0.20, 0.22); sm.roughness = 0.5
			bar.material_override = sm
			pivot.add_child(bar)
		reels.append(pivot)
	# Canonical fixed-width English sacred High-Tongue prompt stele on dark bezel (ONLY English in Mission!)
	var lbl := Label3D.new()
	lbl.text = "PLEASE ANSWER CAREFULLY\nMAKE NO MISTAKES"
	lbl.position = pos + Vector3(-0.34, 3.54, 0.0)
	lbl.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	lbl.pixel_size = 0.0038
	lbl.font_size = 36
	lbl.outline_size = 5
	lbl.modulate = Color(0.76, 1.00, 1.00)
	lbl.outline_modulate = Color(0.02, 0.08, 0.12)
	lbl.shaded = false
	lbl.layers = layer_mask
	parent.add_child(lbl)
	return {"reels": reels, "stele": lbl}


## Sculpted Living Pleached Root-Arch Footbridge spanning cleanly over the steaming mineral rill.
static func root_arch_bridge(k: RefCounted, x: float, y: float, z_center: float, span_z := 5.6, width_x := 2.6) -> void:
	for s: float in [-1.0, 1.0]:
		k.call("bx", "td.andesite", Vector3(x, y - 0.04, z_center + s * (span_z * 0.5 + 0.35)), Vector3(width_x + 0.45, 0.24, 0.90), true)
	k.call("stair_flight", "td.cedar", Vector3(x, y, z_center - span_z * 0.5 - 0.15), Vector3(x, y + 0.46, z_center - 0.35), width_x, 5)
	k.call("bx", "td.cedar", Vector3(x, y + 0.38, z_center), Vector3(width_x, 0.18, 0.95), true)
	k.call("stair_flight", "td.cedar", Vector3(x, y + 0.46, z_center + 0.35), Vector3(x, y, z_center + span_z * 0.5 + 0.15), width_x, 5)
	# Pleached organic cylindrical rootwood balustrades curving smoothly along both sides
	var steps := 9
	for i in steps:
		var t := (float(i) + 0.5) / float(steps)
		var u := (t - 0.5) * 2.0
		var pz := z_center + u * (span_z * 0.5)
		var arch_y := y + 0.06 + 0.42 * (1.0 - u * u)
		var dz := span_z / float(steps) + 0.08
		for sx: float in [-1.0, 1.0]:
			var bx := x + sx * (width_x * 0.5 - 0.08)
			k.call("cyl", "td.root", Vector3(bx, arch_y + 0.50, pz), 0.075, 0.94, 8, false)
			k.call("bx",  "td.root", Vector3(bx, arch_y + 0.98, pz), Vector3(0.16, 0.15, dz), false)
	# Solid grounded living pleached root-pergola bower (continuous root columns + stepped timber-root crown — ZERO floating beads!)
	var half_w := width_x * 0.5 + 0.10
	var dome_prof: Array[Vector2] = [
		Vector2(0.08, 0.00), Vector2(0.52, 0.08), Vector2(0.76, 0.24),
		Vector2(0.68, 0.44), Vector2(0.36, 0.58), Vector2(0.04, 0.64),
	]
	for bz: float in [z_center - 1.05, z_center, z_center + 1.05]:
		var top_y := y + (3.24 if absf(bz - z_center) < 0.2 else 3.06)
		for sx: float in [-1.0, 1.0]:
			# Continuous gnarled cylindrical rootwood column from bridge deck straight to pergola lintel!
			var post_h := top_y - (y + 0.36)
			k.call("cyl", "td.root", Vector3(x + sx * half_w, y + 0.36 + post_h * 0.5, bz), 0.13, post_h, 10, false)
			# Curved inward knee-brace locking post into lintel
			k.call("bx",  "td.root", Vector3(x + sx * (half_w - 0.34), top_y - 0.28, bz), Vector3(0.66, 0.22, 0.22), false)
			# Anchored hanging botanical tendrils dropping straight from underside of pergola beam!
			k.call("cyl", "td.leaf",           Vector3(x + sx * (half_w - 0.52), top_y - 0.40, bz), 0.05, 0.52, 8, false)
			k.call("cyl", "td.leaf.ember",     Vector3(x + sx * (half_w - 0.52), top_y - 0.70, bz), 0.055, 0.18, 8, false)
		# Continuous horizontal curved-shoulder rootwood lintel spanning cleanly post to post!
		k.call("bx", "td.root", Vector3(x, top_y, bz), Vector3(width_x + 0.52, 0.24, 0.26), false)
		# Smooth organic domed moss/leaf canopy resting directly atop the continuous lintel!
		k.call("lathe_at", "td.leaf",       Vector2(x, bz),        dome_prof, 12, top_y + 0.08)
		k.call("lathe_at", "td.leaf",       Vector2(x - 0.85, bz), dome_prof, 10, top_y + 0.02)
		k.call("lathe_at", "td.leaf",       Vector2(x + 0.85, bz), dome_prof, 10, top_y + 0.02)
	# Twin continuous longitudinal rootwood pergola purlins tying all 3 arches solidly together!
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "td.root", Vector3(x + sx * half_w, y + 3.06, z_center), Vector3(0.22, 0.22, 2.36), false)
	k.call("bx", "td.root", Vector3(x, y + 3.24, z_center), Vector3(0.24, 0.22, 2.36), false)


## Sculpted Godshearth caldera flora sapling (tapered lathe trunk + smooth ellipsoid organic domes + flared pitchers!).
static func hearth_sapling(k: RefCounted, pos: Vector3, scale_k := 1.0, ember_lit := true) -> void:
	# Tapered buttressed curving trunk using lathe_at
	var trunk_prof: Array[Vector2] = [
		Vector2(0.30 * scale_k, 0.00),
		Vector2(0.21 * scale_k, 0.24 * scale_k),
		Vector2(0.15 * scale_k, 0.72 * scale_k),
		Vector2(0.11 * scale_k, 1.26 * scale_k),
		Vector2(0.06 * scale_k, 1.62 * scale_k),
	]
	k.call("lathe_at", "td.root", Vector2(pos.x, pos.z), trunk_prof, 12, pos.y)
	# Three outward-branching bough limbs
	for bi in 3:
		var a := float(bi) * TAU / 3.0 + 0.45
		k.call("cyl", "td.root", pos + Vector3(cos(a) * 0.34 * scale_k, 1.22 * scale_k, sin(a) * 0.34 * scale_k),
			0.065 * scale_k, 0.56 * scale_k, 8, false)
	# Smooth multi-segment rounded organic canopy domes (ZERO flat-topped cylinders or Minecraft blocks!)
	var boughs := [
		[Vector3( 0.00, 1.48,  0.00), 0.86, 0.72, "td.leaf"],
		[Vector3( 0.54, 1.24,  0.24), 0.62, 0.54, "td.leaf"],
		[Vector3(-0.50, 1.30, -0.28), 0.64, 0.56, "td.leaf"],
		[Vector3( 0.20, 1.36, -0.50), 0.54, 0.48, "td.leaf.ember" if ember_lit else "td.leaf"],
		[Vector3(-0.24, 1.32,  0.48), 0.56, 0.48, "td.leaf.ember" if ember_lit else "td.leaf"],
		[Vector3( 0.04, 1.88, -0.04), 0.54, 0.52, "td.leaf"],
		[Vector3( 0.00, 2.22,  0.00), 0.30, 0.34, "td.glow.emberleaf" if ember_lit else "td.leaf.ember"],
	]
	for b: Array in boughs:
		var off: Vector3 = (b[0] as Vector3) * scale_k
		var r: float = float(b[1]) * scale_k
		var h: float = float(b[2]) * scale_k
		var prof: Array[Vector2] = [
			Vector2(r * 0.24, 0.00), Vector2(r * 0.74, h * 0.14), Vector2(r * 1.00, h * 0.38),
			Vector2(r * 0.94, h * 0.62), Vector2(r * 0.72, h * 0.84), Vector2(r * 0.36, h * 0.96),
			Vector2(r * 0.05, h),
		]
		k.call("lathe_at", str(b[3]), Vector2(pos.x + off.x, pos.z + off.z), prof, 14, pos.y + off.y - h * 0.30)
	# Flared sculpted volcanic boil_cup pitcher bowls around base
	var cup_prof: Array[Vector2] = [
		Vector2(0.06 * scale_k, 0.00), Vector2(0.14 * scale_k, 0.12 * scale_k),
		Vector2(0.12 * scale_k, 0.28 * scale_k), Vector2(0.18 * scale_k, 0.38 * scale_k),
	]
	for i in 3:
		var a := float(i) * TAU / 3.0 + 0.6
		var bp := pos + Vector3(cos(a) * 0.58 * scale_k, 0.0, sin(a) * 0.58 * scale_k)
		k.call("lathe_at", "td.celadon.d", Vector2(bp.x, bp.z), cup_prof, 10, bp.y)
		k.call("cyl", "td.glow.emberleaf" if ember_lit else "td.sulfur", bp + Vector3(0, 0.39 * scale_k, 0), 0.11 * scale_k, 0.07 * scale_k, 8, false)


## Sculpted organic horned Dalab pack-lizard (dalab-lizard) hitched at the Toll Trilithon.
static func pack_lizard(k: RefCounted, pos: Vector3, yaw := 0.0) -> void:
	var c := cos(yaw); var s := sin(yaw)
	var xf := func(lx: float, ly: float, lz: float) -> Vector3:
		return pos + Vector3(lx * c - lz * s, ly, lx * s + lz * c)
	# Smooth sculpted organic reptile barrel (overlapping rounded lathe domes -> sleek tapered profile!)
	var barrel_segs := [
		[-0.78, 0.56, 0.38, 0.56],
		[-0.30, 0.54, 0.48, 0.68],
		[ 0.22, 0.55, 0.49, 0.70],
		[ 0.72, 0.58, 0.40, 0.60],
	]
	for seg: Array in barrel_segs:
		var bp: Vector3 = xf.call(float(seg[0]), float(seg[1]), 0.0)
		var r: float = float(seg[2]); var h: float = float(seg[3])
		var prof: Array[Vector2] = [
			Vector2(r * 0.28, 0.00), Vector2(r * 0.84, h * 0.18), Vector2(r * 1.00, h * 0.50),
			Vector2(r * 0.86, h * 0.82), Vector2(r * 0.32, h),
		]
		k.call("lathe_at", "td.lizard", Vector2(bp.x, bp.z), prof, 12, bp.y)
	# Solid interior torso collision hull
	k.call("cyl", "td.lizard", xf.call(0.0, 0.88, 0.0), 0.44, 0.52, 8, true)
	# Carved dark basalt-grey dorsal ridge scutes running along spine
	for ri in 5:
		var rx := -0.78 + float(ri) * 0.38
		var sc_p: Vector3 = xf.call(rx, 1.24, 0.0)
		var sc_prof: Array[Vector2] = [Vector2(0.11, 0.00), Vector2(0.07, 0.09), Vector2(0.015, 0.16)]
		k.call("lathe_at", "td.andesite.d", Vector2(sc_p.x, sc_p.z), sc_prof, 8, sc_p.y)
	# Four stout splayed reptile legs (muscular thigh + tapering shin + wide clawed foot + pale toe claws!)
	for lx: float in [-0.66, 0.66]:
		for sz: float in [-1.0, 1.0]:
			k.call("cyl", "td.lizard",     xf.call(lx, 0.66, sz * 0.44), 0.17, 0.40, 10, false)
			k.call("cyl", "td.lizard",     xf.call(lx, 0.30, sz * 0.50), 0.13, 0.44, 10, false)
			k.call("cyl", "td.andesite.d", xf.call(lx, 0.06, sz * 0.52), 0.18, 0.12, 10, false)
			for ci in 3:
				var cl: Vector3 = xf.call(lx + 0.14, 0.04, sz * 0.52 + (float(ci) - 1.0) * 0.08)
				k.call("cyl", "td.wax", cl, 0.032, 0.08, 6, false)
	# Arched muscular neck, sculpted oval reptile head, tapered snout & twin curved pale-horn cones!
	var neck_p: Vector3 = xf.call(1.06, 0.72, 0.0)
	var neck_prof: Array[Vector2] = [Vector2(0.28, 0.00), Vector2(0.24, 0.24), Vector2(0.21, 0.46), Vector2(0.16, 0.58)]
	k.call("lathe_at", "td.lizard", Vector2(neck_p.x, neck_p.z), neck_prof, 10, neck_p.y)
	var head_p: Vector3 = xf.call(1.34, 0.98, 0.0)
	var head_prof: Array[Vector2] = [Vector2(0.14, 0.00), Vector2(0.27, 0.12), Vector2(0.26, 0.26), Vector2(0.16, 0.38), Vector2(0.06, 0.42)]
	k.call("lathe_at", "td.lizard", Vector2(head_p.x, head_p.z), head_prof, 12, head_p.y)
	var snout_p: Vector3 = xf.call(1.64, 0.96, 0.0)
	var snout_prof: Array[Vector2] = [Vector2(0.10, 0.00), Vector2(0.19, 0.09), Vector2(0.17, 0.20), Vector2(0.08, 0.28)]
	k.call("lathe_at", "td.lizard", Vector2(snout_p.x, snout_p.z), snout_prof, 10, snout_p.y)
	# Twin tapered ivory crest horns + recessed dark eyes + brow ridge
	var horn_prof: Array[Vector2] = [Vector2(0.075, 0.00), Vector2(0.055, 0.14), Vector2(0.030, 0.28), Vector2(0.008, 0.38)]
	for hz: float in [-0.18, 0.18]:
		var hp: Vector3 = xf.call(1.26, 1.32, hz)
		k.call("lathe_at", "td.wax", Vector2(hp.x, hp.z), horn_prof, 8, hp.y)
		k.call("cyl", "td.andesite.d", xf.call(1.48, 1.20, hz * 1.15), 0.042, 0.06, 8, false)
	# 5-segment curving tapering tail sweeping cleanly down toward the stone courtyard!
	var tail_segs := [
		[-1.12, 0.80, -0.04, 0.24, 0.24],
		[-1.44, 0.70, -0.10, 0.19, 0.22],
		[-1.74, 0.56, -0.14, 0.15, 0.20],
		[-2.02, 0.40, -0.14, 0.11, 0.18],
		[-2.28, 0.26, -0.10, 0.07, 0.15],
	]
	for ts: Array in tail_segs:
		var tp: Vector3 = xf.call(float(ts[0]), float(ts[1]), float(ts[2]))
		var tr: float = float(ts[3]); var th: float = float(ts[4])
		var tprof: Array[Vector2] = [Vector2(tr * 0.45, 0.00), Vector2(tr, th * 0.50), Vector2(tr * 0.45, th)]
		k.call("lathe_at", "td.lizard", Vector2(tp.x, tp.z), tprof, 10, tp.y - th * 0.5)
	# Woven highland saddle-blanket, leather girth straps & twin rounded leather cargo panniers with copper clasps!
	k.call("cyl", "td.cloth.tartan", xf.call(-0.04, 1.26, 0.0), 0.54, 0.14, 12, false)
	k.call("cyl", "td.hide.sewn",    xf.call(-0.04, 1.35, 0.0), 0.46, 0.10, 12, false)
	for pz: float in [-0.56, 0.56]:
		var pp: Vector3 = xf.call(-0.04, 0.86, pz)
		var bag_prof: Array[Vector2] = [Vector2(0.18, 0.00), Vector2(0.32, 0.10), Vector2(0.34, 0.34), Vector2(0.28, 0.48), Vector2(0.14, 0.54)]
		k.call("lathe_at", "td.leather", Vector2(pp.x, pp.z), bag_prof, 12, pp.y)
		k.call("cyl", "td.copper", pp + Vector3(0, 0.28, 0), 0.355, 0.065, 12, false)
		k.call("cyl", "td.gilt",   xf.call(-0.04, 1.14, pz + signf(pz) * 0.34), 0.06, 0.08, 8, false)


## Tiered Seed Amphora Rack (sculpted tapered lathe amphorae with necks, flared lips & wax seals!).
static func amphora_rack(k: RefCounted, pos: Vector3, along_z := true, has_jar_217 := false) -> void:
	var sx := 0.85 if along_z else 4.20
	var sz := 4.20 if along_z else 0.85
	for e: float in [-1.95, 0.0, 1.95]:
		var off := Vector3(0, 1.55, e) if along_z else Vector3(e, 1.55, 0)
		k.call("bx", "td.beam", pos + off, Vector3(0.14, 3.10, 0.14), false)
	var amp_prof: Array[Vector2] = [
		Vector2(0.08, 0.00), Vector2(0.15, 0.14), Vector2(0.19, 0.34),
		Vector2(0.15, 0.48), Vector2(0.08, 0.58), Vector2(0.11, 0.66),
	]
	for sy: float in [0.35, 1.32, 2.28]:
		k.call("bx", "td.cedar", pos + Vector3(0, sy, 0), Vector3(sx, 0.10, sz), true)
		for j in 7:
			var u := -1.68 + float(j) * 0.56
			var jp := pos + (Vector3(0, sy + 0.05, u) if along_z else Vector3(u, sy + 0.05, 0))
			var is_217 := has_jar_217 and absf(sy - 1.32) < 0.1 and j == 3
			var jmat := "td.celadon" if (j % 3 == 0 or is_217) else "td.terra"
			k.call("lathe_at", jmat, Vector2(jp.x, jp.z), amp_prof, 10, jp.y)
			# Twin ceramic loop handles on neck shoulder
			for hs: float in [-0.15, 0.15]:
				var hoff := Vector3(hs, 0.48, 0) if not along_z else Vector3(0, 0.48, hs)
				k.call("bx", jmat, jp + hoff, Vector3(0.04, 0.14, 0.04), false)
			if is_217:
				k.call("bx",  "td.soil",           jp + Vector3(0, 0.67, 0), Vector3(0.16, 0.06, 0.16), false)
				k.call("cyl", "td.glow.emberleaf", jp + Vector3(0.02, 0.86, 0), 0.08, 0.34, 8, false)
				k.call("cyl", "td.leaf",           jp + Vector3(-0.04, 0.82, 0.04), 0.14, 0.16, 8, false)
			else:
				k.call("cyl", "td.wax", jp + Vector3(0, 0.69, 0), 0.09, 0.06, 8, false)


## Hero Cracked Sprouting Seed Amphora #217 on Basalt Plinth with Creeping Ember-Vine & Brass "217" Plaque!
static func sprouting_jar_217_plinth(k: RefCounted, parent: Node3D, pos: Vector3, layer_mask: int) -> void:
	# Stepped carved basalt altar plinth
	k.call("bx", "td.andesite.d", pos + Vector3(0, 0.46, 0), Vector3(1.18, 0.92, 1.18), true)
	k.call("bx", "td.trav",       pos + Vector3(0, 0.97, 0), Vector3(1.26, 0.09, 1.26), false)
	k.call("bx", "td.copper",     pos + Vector3(0, 0.85, 0), Vector3(1.24, 0.04, 1.24), false)
	# Oversized cracked turquoise celadon amphora #217 (lathe_at 16 segs!)
	var hero_prof: Array[Vector2] = [
		Vector2(0.18, 0.00), Vector2(0.32, 0.22), Vector2(0.38, 0.56),
		Vector2(0.30, 0.86), Vector2(0.18, 1.02), Vector2(0.24, 1.14),
	]
	k.call("lathe_at", "td.kashi", Vector2(pos.x, pos.z), hero_prof, 16, pos.y + 1.01)
	# Glowing amber fissure crack down the front belly & spilling dark soil!
	k.call("bx",  "td.glow.emberleaf", pos + Vector3(0.18, 1.56, 0.32), Vector3(0.08, 0.56, 0.08), false)
	k.call("cyl", "td.soil",           pos + Vector3(0.0,  2.14, 0.0),  0.22, 0.08, 10, false)
	# Lush deep-moss & warm volcanic orange-ember caldera sprout erupting out of the mouth!
	var s_prof: Array[Vector2] = [
		Vector2(0.08, 0.00), Vector2(0.32, 0.12), Vector2(0.36, 0.30), Vector2(0.20, 0.46), Vector2(0.04, 0.52),
	]
	k.call("lathe_at", "td.leaf",       Vector2(pos.x, pos.z),              s_prof, 12, pos.y + 2.12)
	k.call("lathe_at", "td.leaf.ember", Vector2(pos.x + 0.14, pos.z + 0.12), s_prof, 12, pos.y + 2.28)
	k.call("cyl", "td.glow.emberleaf",  pos + Vector3(0.14, 2.66, 0.12), 0.08, 0.14, 8, false)
	# Tightly-hugging creeping organic vine tendrils cascading down the front-right shoulder onto the plinth!
	var vine_pts := [
		Vector3(0.22, 2.02, 0.22), Vector3(0.34, 1.80, 0.30), Vector3(0.38, 1.56, 0.36),
		Vector3(0.42, 1.32, 0.42), Vector3(0.48, 1.10, 0.48), Vector3(0.54, 0.88, 0.58), Vector3(0.52, 0.66, 0.60),
	]
	for vi in vine_pts.size():
		var vp: Vector3 = pos + (vine_pts[vi] as Vector3)
		k.call("cyl", "td.leaf" if vi % 3 != 2 else "td.leaf.ember", vp, 0.068, 0.22, 8, false)
	# Crisp brass "217" numeric plaque mounted on the front face of the stone plinth!
	num_plaque(parent, pos + Vector3(0.0, 0.58, 0.62), Vector3(0.0, 0.0, 0.0), "217", layer_mask, Color(1.0, 0.88, 0.44), 1.05)


## Frost-rimmed bronze cage holding three pre-Cataclysm white-alloy ancient-biogel Cryo-Dewars.
static func cryo_dewar_cage(k: RefCounted, pos: Vector3) -> void:
	k.call("bx", "td.anc.trim", pos + Vector3(0, 0.24, 0), Vector3(3.40, 0.48, 1.55), true)
	for dx: float in [-1.05, 0.0, 1.05]:
		k.call("cyl", "td.anc.white", pos + Vector3(dx, 1.38, 0), 0.38, 1.82, 16, true)
		k.call("cyl", "td.glow.god",  pos + Vector3(dx, 1.42, 0), 0.40, 0.22, 16, false)
		k.call("cyl", "td.anc.trim",  pos + Vector3(dx, 2.34, 0), 0.26, 0.18, 12, false)
	k.call("bx", "td.bronze.d", pos + Vector3(0, 2.68, 0), Vector3(3.52, 0.14, 1.66), false)
	for bx_i in 9:
		var bx := -1.60 + float(bx_i) * 0.40
		for sz: float in [-0.74, 0.74]:
			k.call("cyl", "td.bronze", pos + Vector3(bx, 1.58, sz), 0.032, 2.20, 6, false)


## Six numbered wooden cubbies holding #09 teal Giant-hormone glass phials (along X or Z!).
static func hormone_cubby_rack(k: RefCounted, pos: Vector3, along_z := false) -> void:
	if not along_z:
		k.call("bx", "td.andesite.d", pos + Vector3(0, 0.08, 0), Vector3(2.34, 0.16, 0.68), true)
		k.call("bx", "td.beam",       pos + Vector3(0, 0.60, 0), Vector3(2.22, 0.88, 0.58), true)
		k.call("bx", "td.cedar",      pos + Vector3(0, 1.10, 0), Vector3(2.32, 0.12, 0.64), false)
		k.call("bx", "td.beam",       pos + Vector3(0, 1.78, 0), Vector3(2.32, 0.12, 0.60), false)
		k.call("bx", "td.beam",       pos + Vector3(0, 1.44, -0.27), Vector3(2.22, 0.64, 0.06), false)
		for i in 7:
			var dx := -1.08 + float(i) * 0.36
			k.call("bx", "td.cedar", pos + Vector3(dx, 1.44, 0), Vector3(0.05, 0.62, 0.52), false)
			if i < 6:
				var px := dx + 0.18
				k.call("cyl", "td.glow.god", pos + Vector3(px, 1.34, 0.06), 0.055, 0.30, 10, false)
				k.call("cyl", "td.copper",   pos + Vector3(px, 1.52, 0.06), 0.042, 0.07, 8, false)
				k.call("bx",  "td.gilt",     pos + Vector3(px, 1.18, 0.28), Vector3(0.18, 0.08, 0.03), false)
	else:
		# East-wall variant facing -X into the Dispensary so Shot 12 captures glowing #09 cubbies + hatch + Giant!
		k.call("bx", "td.andesite.d", pos + Vector3(0, 0.08, 0), Vector3(0.68, 0.16, 2.34), true)
		k.call("bx", "td.beam",       pos + Vector3(0, 0.60, 0), Vector3(0.58, 0.88, 2.22), true)
		k.call("bx", "td.cedar",      pos + Vector3(0, 1.10, 0), Vector3(0.64, 0.12, 2.32), false)
		k.call("bx", "td.beam",       pos + Vector3(0, 1.78, 0), Vector3(0.60, 0.12, 2.32), false)
		k.call("bx", "td.beam",       pos + Vector3(0.27, 1.44, 0), Vector3(0.06, 0.64, 2.22), false)
		for i in 7:
			var dz := -1.08 + float(i) * 0.36
			k.call("bx", "td.cedar", pos + Vector3(0, 1.44, dz), Vector3(0.52, 0.62, 0.05), false)
			if i < 6:
				var pz := dz + 0.18
				k.call("cyl", "td.glow.god", pos + Vector3(-0.06, 1.34, pz), 0.062, 0.34, 10, false)
				k.call("cyl", "td.copper",   pos + Vector3(-0.06, 1.54, pz), 0.046, 0.08, 8, false)
				k.call("bx",  "td.gilt",     pos + Vector3(-0.28, 1.18, pz), Vector3(0.03, 0.08, 0.18), false)


## Confiscated Travelers' Boot Rack (open cedar frame, distinct sculpted cultural boots, brass "11" tag!).
static func confiscated_boot_rack(k: RefCounted, pos: Vector3, parent: Node3D = null, layer_mask := 1) -> void:
	# Open-frame slatted dark-timber boot rack (NEVER a solid brown wall block!)
	for ez: float in [-1.55, 0.0, 1.55]:
		for ex: float in [-0.26, 0.26]:
			k.call("bx", "td.beam", pos + Vector3(ex, 0.96, ez), Vector3(0.09, 1.92, 0.09), false)
	k.call("bx", "td.beam",  pos + Vector3(0, 1.90, 0), Vector3(0.62, 0.12, 3.24), true)
	k.call("bx", "td.andesite.d", pos + Vector3(0, 0.10, 0), Vector3(0.64, 0.20, 3.24), true)
	for sy: float in [0.42, 1.14]:
		k.call("bx", "td.cedar", pos + Vector3(0.02, sy, 0), Vector3(0.56, 0.08, 3.12), true)
	var boot_mats := ["td.cloth.tartan", "td.leather", "td.cloth.ochre", "td.leather", "td.banner.eye", "td.hide.sewn", "td.terra"]
	var cuff_mats := ["td.cloth.ochre",  "td.hide.sewn", "td.leather",   "td.andesite.d", "td.gilt",   "td.cloth.tartan", "td.leather"]
	for i in 7:
		var row := 0 if i < 4 else 1
		var col := i if i < 4 else (i - 4)
		var sy := 0.46 if row == 0 else 1.18
		var bz := -1.16 + float(col) * 0.74 + (0.32 if row == 1 else 0.0)
		var bm := str(boot_mats[i])
		var cm := str(cuff_mats[i])
		var shaft_h := 0.36 if i % 2 == 0 else 0.28
		for side: float in [-0.12, 0.12]:
			# Dark sole tread + curved toe cap + heel + tapered tall boot shaft + folded cuff!
			k.call("bx",  "td.andesite.d", pos + Vector3(0.09, sy + 0.03, bz + side), Vector3(0.36, 0.05, 0.14), false)
			k.call("bx",  bm,              pos + Vector3(0.07, sy + 0.10, bz + side), Vector3(0.30, 0.11, 0.13), false)
			k.call("cyl", bm,              pos + Vector3(0.21, sy + 0.09, bz + side), 0.065, 0.10, 8, false)  # rounded toe!
			k.call("cyl", bm,              pos + Vector3(-0.04, sy + 0.14 + shaft_h * 0.5, bz + side), 0.072, shaft_h, 10, false)
			k.call("cyl", cm,              pos + Vector3(-0.04, sy + 0.14 + shaft_h, bz + side), 0.082, 0.07, 10, false)
			# Pair #3 (slot #11 missing muleteer): gleaming brass double-crescent buckle ONLY on right boot!
			if i == 3:
				if side > 0.0:
					k.call("bx", "td.gilt", pos + Vector3(0.10, sy + 0.18, bz + side), Vector3(0.08, 0.09, 0.16), false)
				else:
					# Visibly torn dark leather strap stub with missing buckle gap on left boot #11!
					k.call("bx", "td.andesite.d", pos + Vector3(0.10, sy + 0.18, bz + side), Vector3(0.04, 0.04, 0.15), false)
		k.call("bx", "td.gilt", pos + Vector3(0.29, sy - 0.04, bz), Vector3(0.03, 0.07, 0.22), false)
		if i == 3 and parent != null:
			num_plaque(parent, pos + Vector3(0.34, sy - 0.06, bz), Vector3(0.0, 90.0, 0.0), "11", layer_mask, Color(1.0, 0.88, 0.44), 1.15)


## Skinchanger's Disguise Mirror, Warm Brass Vanity Lamp & Sculpted Wax-Cast Facial Mask Shelf.
static func skinchanger_bench(k: RefCounted, pos: Vector3) -> void:
	for lx: float in [-0.98, 0.98]:
		for lz: float in [-0.38, 0.38]:
			k.call("bx", "td.iron", pos + Vector3(lx, 0.44, lz), Vector3(0.09, 0.88, 0.09), false)
	k.call("bx", "td.trav", pos + Vector3(0, 0.90, 0), Vector3(2.20, 0.10, 0.90), true)
	# Framed bevelled silvered mirror mounted onto rear wall rail
	k.call("bx", "td.bronze.d", pos + Vector3(0, 1.78, -0.38), Vector3(1.32, 1.32, 0.10), false)
	k.call("bx", "td.gilt",     pos + Vector3(0, 1.78, -0.34), Vector3(1.18, 1.18, 0.06), false)
	k.call("bx", "td.anc.trim", pos + Vector3(0, 1.78, -0.30), Vector3(1.06, 1.06, 0.04), false)
	# Three eerily lifelike sculpted ovoid pale-wax facial casts on turned brass neck stands!
	var head_prof: Array[Vector2] = [
		Vector2(0.05, 0.00), Vector2(0.11, 0.08), Vector2(0.125, 0.18),
		Vector2(0.11, 0.27), Vector2(0.06, 0.33), Vector2(0.02, 0.35),
	]
	for mx: float in [-0.66, 0.0, 0.66]:
		k.call("cyl", "td.bronze", pos + Vector3(mx, 1.04, 0.08), 0.08, 0.04, 10, false)
		k.call("cyl", "td.bronze", pos + Vector3(mx, 1.16, 0.08), 0.03, 0.20, 8, false)
		k.call("lathe_at", "td.wax", Vector2(pos.x + mx, pos.z + 0.08), head_prof, 14, pos.y + 1.24)
		# Subtle dark brow/eye sockets & nose bridge
		k.call("bx", "td.andesite.d", pos + Vector3(mx - 0.045, 1.44, 0.195), Vector3(0.036, 0.022, 0.02), false)
		k.call("bx", "td.andesite.d", pos + Vector3(mx + 0.045, 1.44, 0.195), Vector3(0.036, 0.022, 0.02), false)
		k.call("bx", "td.wax",        pos + Vector3(mx,       1.40, 0.205), Vector3(0.024, 0.065, 0.028), false)
	# Warm glowing brass vanity oil-lamp, colorful pigment vials & folded dark cloak
	k.call("cyl", "td.copper",    pos + Vector3(-0.92, 1.04, 0.12), 0.08, 0.18, 10, false)
	k.call("cyl", "td.glow.fire", pos + Vector3(-0.92, 1.22, 0.12), 0.06, 0.18, 10, false)
	k.call("cyl", "td.glow.biogel", pos + Vector3(-0.82, 1.06, -0.14), 0.045, 0.22, 8, false)
	k.call("cyl", "td.kashi",     pos + Vector3(-0.68, 1.05, -0.16), 0.045, 0.18, 8, false)
	k.call("cyl", "td.terra",     pos + Vector3(-0.56, 1.04, -0.16), 0.042, 0.16, 8, false)
	k.call("bx",  "td.andesite.d", pos + Vector3(0.86, 1.02, -0.06), Vector3(0.42, 0.14, 0.52), false)


## Carved Dalab Cedar Sun-Basking Bench (open leg clearance underneath + solid mortised timber backrest stiles!).
static func sun_bench(k: RefCounted, pos: Vector3, length := 2.8, face_south := true) -> void:
	for sx: float in [-length * 0.42, length * 0.42]:
		k.call("bx", "td.andesite", pos + Vector3(sx, 0.23, 0), Vector3(0.24, 0.46, 0.62), true)
	k.call("bx", "td.cedar", pos + Vector3(0, 0.48, 0), Vector3(length, 0.08, 0.66), true)
	var bz := -0.28 if face_south else 0.28
	var back_z := -0.355 if face_south else 0.355
	k.call("bx", "td.carv.w", pos + Vector3(0, 0.86, bz), Vector3(length, 0.44, 0.09), false)
	# Three solid vertical mortised cedar stiles tying stone legs, seat back & backrest top solidly together!
	for px: float in [-length * 0.42, 0.0, length * 0.42]:
		k.call("bx", "td.beam", pos + Vector3(px, 0.68, back_z), Vector3(0.11, 0.82, 0.075), false)
		k.call("bx", "td.beam", pos + Vector3(px, 0.58, bz), Vector3(0.12, 0.14, 0.105), false)


## Equal-arm Brass Assay / Tithe Balance Scales on travertine table (with real knee space!).
static func tithe_table(k: RefCounted, pos: Vector3) -> void:
	for lx: float in [-1.25, 1.25]:
		for lz: float in [-0.48, 0.48]:
			k.call("bx", "td.beam", pos + Vector3(lx, 0.42, lz), Vector3(0.14, 0.84, 0.14), false)
	k.call("bx", "td.trav", pos + Vector3(0, 0.88, 0), Vector3(2.80, 0.12, 1.18), true)
	k.call("cyl", "td.bronze.d", pos + Vector3(0, 1.02, 0), 0.18, 0.16, 12, false)
	k.call("cyl", "td.gilt",     pos + Vector3(0, 1.48, 0), 0.04, 0.84, 10, false)
	k.call("bx",  "td.gilt",     pos + Vector3(0, 1.86, 0), Vector3(0.96, 0.05, 0.05), false)
	for sx: float in [-0.44, 0.44]:
		k.call("cyl", "td.bronze", pos + Vector3(sx, 1.54, 0), 0.025, 0.62, 6, false)
		k.call("cyl", "td.gilt",   pos + Vector3(sx, 1.22, 0), 0.18, 0.05, 12, false)
	k.call("bx",  "td.wax",      pos + Vector3(-0.44, 1.30, 0), Vector3(0.18, 0.12, 0.16), false)
	k.call("cyl", "td.celadon",  pos + Vector3( 0.44, 1.34, 0), 0.10, 0.22, 10, false)
	k.call("bx",  "td.cloth.ochre", pos + Vector3(0.95, 0.98, 0.14), Vector3(0.48, 0.06, 0.34), false)


## Bold bronze hanging pendant lantern anchored cleanly to ceiling by solid r=0.036 rod.
static func hanging_lamp(k: RefCounted, pos: Vector3, ceil_y: float, glow_mat := "td.glow.fire") -> void:
	var rod_h := maxf(0.25, ceil_y - (pos.y + 0.34))
	k.call("cyl", "td.bronze.d", Vector3(pos.x, pos.y + 0.34 + rod_h * 0.5, pos.z), 0.036, rod_h, 8, false)
	k.call("cyl", "td.copper",   Vector3(pos.x, ceil_y - 0.05, pos.z), 0.14, 0.10, 10, false)
	k.call("cyl", "td.bronze",   pos + Vector3(0, 0.26, 0), 0.26, 0.14, 10, false)
	k.call("cyl", glow_mat,      pos, 0.19, 0.38, 10, false)
	k.call("cyl", "td.bronze.d", pos + Vector3(0, -0.22, 0), 0.22, 0.10, 10, false)


## Cold-chain copper-bound shipping chest (dalab_genecraft_coldchain_chest style).
static func coldchain_chest(k: RefCounted, pos: Vector3, open_phials := false) -> void:
	k.call("bx", "td.celadon.d", pos + Vector3(0, 0.34, 0), Vector3(1.16, 0.68, 0.72), true)
	k.call("bx", "td.copper",    pos + Vector3(0, 0.66, 0), Vector3(1.22, 0.08, 0.78), false)
	k.call("bx", "td.copper",    pos + Vector3(0, 0.10, 0), Vector3(1.22, 0.08, 0.78), false)
	for sx: float in [-0.42, 0.42]:
		k.call("bx", "td.bronze.d", pos + Vector3(sx, 0.38, 0.38), Vector3(0.08, 0.54, 0.04), false)
	if open_phials:
		k.call("bx", "td.anc.trim", pos + Vector3(0, 0.72, 0), Vector3(0.96, 0.06, 0.54), false)
		for i in 4:
			var px := -0.36 + float(i) * 0.24
			k.call("cyl", "td.glow.god", pos + Vector3(px, 0.86, 0), 0.048, 0.26, 8, false)
			k.call("cyl", "td.copper",   pos + Vector3(px, 1.00, 0), 0.038, 0.05, 8, false)


## Multi-tiered Apothecary & Ledger Wall Shelving stocked with celadon jars, wax cakes, scrolls & mortars.
static func wall_apothecary_shelf(k: RefCounted, pos: Vector3, along_z := false) -> void:
	var sx := 0.56 if along_z else 3.40
	var sz := 3.40 if along_z else 0.56
	k.call("bx", "td.beam", pos + Vector3(0, 0.14, 0), Vector3(sx, 0.28, sz), true)
	for e: float in [-1.58, 0.0, 1.58]:
		var off := Vector3(0, 1.38, e) if along_z else Vector3(e, 1.38, 0)
		k.call("bx", "td.beam", pos + off, Vector3(0.10, 2.48, 0.10), false)
	for sy: float in [0.76, 1.42, 2.08, 2.58]:
		k.call("bx", "td.cedar", pos + Vector3(0, sy, 0), Vector3(sx - 0.04, 0.08, sz - 0.04), true)
	for s_i in 3:
		var sy: float = float([0.76, 1.42, 2.08][s_i])
		for j in 6:
			var u := -1.30 + float(j) * 0.52
			var jp := pos + (Vector3(0, sy + 0.05, u) if along_z else Vector3(u, sy + 0.05, 0))
			var kind := (s_i * 5 + j) % 4
			if kind == 0:
				k.call("cyl", "td.celadon", jp + Vector3(0, 0.18, 0), 0.12, 0.34, 10, false)
				k.call("cyl", "td.wax",     jp + Vector3(0, 0.37, 0), 0.07, 0.06, 8, false)
			elif kind == 1:
				k.call("cyl", "td.copper",  jp + Vector3(0, 0.16, 0), 0.11, 0.30, 10, false)
			elif kind == 2:
				k.call("bx",  "td.wax",     jp + Vector3(0, 0.12, 0), Vector3(0.24, 0.20, 0.20), false)
			else:
				k.call("cyl", "td.terra",   jp + Vector3(0, 0.20, 0), 0.13, 0.38, 10, false)


## Sculpted Cast-Iron & Bronze Cold-Chain Carboy Corking Screw Press.
static func screw_press(k: RefCounted, pos: Vector3) -> void:
	k.call("bx",  "td.andesite.d", pos + Vector3(0, 0.12, 0), Vector3(1.10, 0.24, 1.10), true)
	for sz: float in [-0.42, 0.42]:
		k.call("cyl", "td.bronze", pos + Vector3(0, 0.88, sz), 0.06, 1.32, 10, false)
	k.call("bx",  "td.iron",     pos + Vector3(0, 1.54, 0), Vector3(0.28, 0.20, 1.04), false)
	k.call("cyl", "td.gilt",     pos + Vector3(0, 1.38, 0), 0.055, 0.92, 10, false)
	k.call("cyl", "td.iron",     pos + Vector3(0, 0.92, 0), 0.28, 0.10, 12, false)
	k.call("cyl", "td.copper",   pos + Vector3(0, 1.88, 0), 0.42, 0.07, 16, false)
	k.call("bx",  "td.bronze.d", pos + Vector3(0, 1.88, 0), Vector3(0.80, 0.05, 0.07), false)
	k.call("bx",  "td.bronze.d", pos + Vector3(0, 1.88, 0), Vector3(0.07, 0.05, 0.80), false)
	k.call("cyl", "td.celadon.d",pos + Vector3(0, 0.54, 0), 0.24, 0.60, 12, false)
	k.call("cyl", "td.wax",      pos + Vector3(0, 0.86, 0), 0.10, 0.08, 8, false)


## Sculpted Giant-Scale Cyclopean Basalt Hearth Ring with charred logs, glowing embers & tripod cauldron!
static func giant_hearth(k: RefCounted, pos: Vector3) -> void:
	k.call("bx", "td.andesite.d", pos + Vector3(0, 0.18, 0), Vector3(3.60, 0.36, 3.60), true)
	for s: float in [-1.0, 1.0]:
		k.call("bx", "td.andesite", pos + Vector3(0, 0.52, s * 1.48), Vector3(3.40, 0.42, 0.48), true)
		k.call("bx", "td.andesite", pos + Vector3(s * 1.48, 0.52, 0), Vector3(0.48, 0.42, 2.48), true)
	k.call("bx",  "td.ember",    pos + Vector3(0, 0.40, 0), Vector3(2.35, 0.12, 2.35), false)
	k.call("cyl", "td.beam",     pos + Vector3(-0.32, 0.54, 0.10), 0.14, 1.65, 8, false)
	k.call("bx",  "td.beam",     pos + Vector3( 0.25, 0.56, -0.15), Vector3(1.55, 0.22, 0.24), false)
	k.call("bx",  "td.beam",     pos + Vector3( 0.05, 0.66,  0.28), Vector3(0.24, 0.20, 1.48), false)
	# Warm glowing flame tongues licking around logs beneath Giant kettle
	for fi in 4:
		var a := float(fi) * TAU / 4.0 + 0.4
		k.call("cyl", "td.glow.fire", pos + Vector3(cos(a) * 0.42, 0.78, sin(a) * 0.42), 0.14, 0.48, 8, false)
	for i in 3:
		var a := float(i) * TAU / 3.0 + 0.3
		k.call("cyl", "td.iron", pos + Vector3(cos(a) * 1.15, 1.48, sin(a) * 1.15), 0.055, 2.40, 8, false)
	k.call("cyl", "td.bronze.d", pos + Vector3(0, 2.66, 0), 0.28, 0.12, 10, false)
	k.call("cyl", "td.iron",     pos + Vector3(0, 2.15, 0), 0.035, 0.96, 6, false)
	k.call("cyl", "td.bronze.d", pos + Vector3(0, 1.42, 0), 0.62, 0.64, 14, false)
	k.call("cyl", "td.copper",   pos + Vector3(0, 1.72, 0), 0.66, 0.10, 14, false)

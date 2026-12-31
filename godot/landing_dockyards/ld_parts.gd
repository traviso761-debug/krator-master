extends RefCounted
## BESPOKE SCULPTED MARITIME, INDUSTRIAL & TROPICAL XANADU PROPS FOR THE LANDING DOCKYARDS (2026-12-30).
## Zero plain boxes & zero English/Latin text in 3D:
##   - Animated Opal & Bullion Wharf Derrick Crane (Cross-Zone Link #1)
##   - Sculpted 18-22 m Xanadui Lake Cargo Barges (floating moored + drydock hull w/ exposed ribs & bilge-shores!)
##   - Sculpted 8 m Fishing Skiff on greased timber launch slipway
##   - Rotating Bronze & Tungang-Glass Lighthouse Fresnel Oil-Beacon Lens (Cross-Zone Link #2)
##   - Persian-Xanadui Badgir Tropical Wind-Catcher Towers (+13.8 m)
##   - One Object Met Three Times: Iron-Strapped Gihon Fifth Opal-and-Bullion Coffer (intact & smashed!)
##   - Heavy Double-Braked 22 km Rift Portage Ox-Wagons with spoked iron-tired wheels
##   - Drydock Sluice & Capstan Bilge-Pump (Cross-Zone Link #3), Boiling Pine-Pitch Furnace, Plank Steam-Box
##   - 44 m Hemp Rope-Walk Twisting Jack, Bullion Assay Balance, Harbor Flag-Hoist, Tropical Palms
## STRICT INVARIANT: kit.cyl() is ALWAYS vertical Y-axis; every horizontal axle, barrel, spar, or pipe
## uses oriented MeshInstance3D nodes or box prisms!

const KScript := preload("res://krator/kscript_plaques.gd")
const MeshyProp := preload("res://xanadu/xa_meshy_prop.gd")
const WATER_SHADER := preload("res://shaders/water_still.gdshader")


## Pure embossed Arabic-numeral brass plaque (ONLY numerals / +/- depth marks — ZERO English/Latin letters!).
static func num_plaque(parent: Node3D, pos: Vector3, rot_deg: Vector3, txt: String, layer_mask: int, fg := Color(0.98, 0.88, 0.46), scale_k := 1.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)
	var plate := MeshInstance3D.new()
	var pm := BoxMesh.new()
	var pw := (0.28 + 0.145 * float(txt.length())) * scale_k
	var ph := 0.28 * scale_k
	pm.size = Vector3(pw, ph, 0.028)
	plate.mesh = pm
	plate.layers = layer_mask
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.08, 0.10, 0.12)
	sm.metallic = 0.55
	sm.roughness = 0.38
	plate.material_override = sm
	root.add_child(plate)
	var rim := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(pw + 0.046, ph + 0.046, 0.018)
	rim.mesh = rm
	rim.position = Vector3(0.0, 0.0, -0.008)
	rim.layers = layer_mask
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.86, 0.66, 0.26)
	rmat.metallic = 0.82
	rmat.roughness = 0.28
	rim.material_override = rmat
	root.add_child(rim)
	var lbl := Label3D.new()
	lbl.text = txt
	lbl.position = Vector3(0.0, 0.0, 0.022)
	lbl.pixel_size = 0.0036 * scale_k
	lbl.font_size = 64
	lbl.outline_size = 10
	lbl.modulate = fg
	lbl.outline_modulate = Color(0.04, 0.03, 0.02)
	lbl.shaded = false
	lbl.layers = layer_mask
	root.add_child(lbl)
	return root


## Canonical Krator Non-Latin Carved Script Plaque (uses kscript_plaques.gd order_sign_mat — ZERO English/Latin!).
static func script_plaque(parent: Node3D, mats: RefCounted, pos: Vector3, rot_deg: Vector3, title_seed: String, line_seed: String, lmask: int, size_xy := Vector2(1.85, 0.92), bg := Color(0.11, 0.16, 0.20)) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)
	var m_frame: Material = mats.call("mat", "ld.teak")
	var m_gilt: Material = mats.call("mat", "ld.brass")
	_mi_box(root, m_frame, Vector3(0, 0, -0.032), Vector3(size_xy.x + 0.16, size_xy.y + 0.16, 0.056), lmask)
	_mi_box(root, m_gilt,  Vector3(0, 0, -0.014), Vector3(size_xy.x + 0.06, size_xy.y + 0.06, 0.024), lmask, Vector3.ZERO, false)
	var face := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = size_xy
	face.mesh = qm
	face.position = Vector3(0, 0, 0.008)
	face.layers = lmask
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	face.material_override = KScript.order_sign_mat(title_seed, line_seed, bg)
	root.add_child(face)
	return root


## Real Shader-Driven Still/Rippling Water Sheet (water_still.gdshader — Fresnel sky glint, normal ripples & fountain rings!).
static func water_sheet(parent: Node3D, pos: Vector3, size_xz: Vector2, lmask: int, colour := Vector3(0.014, 0.062, 0.076), fountain_local := false, opacity := 0.96, rough := 0.055) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = size_xz
	pm.subdivide_width = 1
	pm.subdivide_depth = 1
	mi.mesh = pm
	mi.position = pos
	mi.layers = lmask
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sm := ShaderMaterial.new()
	sm.shader = WATER_SHADER
	sm.set_shader_parameter("colour", colour)
	sm.set_shader_parameter("roughness", rough)
	sm.set_shader_parameter("metal", 0.16)
	sm.set_shader_parameter("opacity", opacity)
	sm.set_shader_parameter("fountain_local", fountain_local)
	sm.set_shader_parameter("shore", false)
	sm.set_shader_parameter("vary_k", 0.0 if fountain_local else 0.52)
	mi.material_override = sm
	parent.add_child(mi)
	return mi


## Shaded glossy dark water sheet for enclosed underground basalt vaults (under-pier tide trench & bilge sump) — avoids daytime sky Fresnel bleed!
static func dark_water_sheet(parent: Node3D, pos: Vector3, size_xz: Vector2, lmask: int, col := Color(0.03, 0.08, 0.10, 0.78)) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = size_xz
	mi.mesh = pm
	mi.position = pos
	mi.layers = lmask
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = 0.09
	mat.metallic = 0.22
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = mat
	parent.add_child(mi)
	return mi


## Volumetric Soft-Edged Golden Louver Sunlight Beam (Sail Loft & Customs shafts — zero hard edges!).
static var _sunbeam_shader: Shader = null
static func sunbeam_shaft(parent: Node3D, pos: Vector3, size_xy: Vector2, rot_deg: Vector3, lmask: int, col := Color(1.00, 0.88, 0.56), alpha_k := 0.16) -> MeshInstance3D:
	if _sunbeam_shader == null:
		_sunbeam_shader = Shader.new()
		_sunbeam_shader.code = """
shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;
uniform vec3 beam_col = vec3(1.0, 0.88, 0.56);
uniform float alpha_k = 0.16;
void fragment() {
	float side_fade = pow(clamp(sin(UV.x * 3.14159265), 0.0, 1.0), 1.8);
	float len_fade = smoothstep(0.0, 0.18, UV.y) * smoothstep(1.0, 0.06, UV.y);
	float view_soft = mix(0.35, 1.0, abs(dot(normalize(NORMAL), normalize(VIEW))));
	ALBEDO = beam_col;
	ALPHA = side_fade * len_fade * view_soft * alpha_k;
}
"""
	var mi := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = size_xy
	mi.mesh = qm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.layers = lmask
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sm := ShaderMaterial.new()
	sm.shader = _sunbeam_shader
	sm.set_shader_parameter("beam_col", Vector3(col.r, col.g, col.b))
	sm.set_shader_parameter("alpha_k", alpha_k)
	mi.material_override = sm
	parent.add_child(mi)
	return mi


## Sculpted Multi-Crown Equatorial Af Rainforest Hardwood Tree (dresses Lake Qiblai ridges, north shore & 58 m buffer meadow!).
static func rainforest_tree(parent: Node3D, mats: RefCounted, pos: Vector3, scale_k: float, lmask: int, seed_i := 0) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = float(seed_i) * 1.37
	parent.add_child(root)
	var m_bark: Material = mats.call("mat", "ld.bark")
	var m_fa: Material = mats.call("mat", "ld.foliage.a")
	var m_fb: Material = mats.call("mat", "ld.foliage.b")
	var m_fc: Material = mats.call("mat", "ld.foliage.c")
	var f_mats := [m_fa, m_fb, m_fc]
	_mi_cyl(root, m_bark, Vector3(0, 3.6 * scale_k, 0), 0.34 * scale_k, 0.72 * scale_k, 7.2 * scale_k, lmask, Vector3.ZERO, 8, false)
	var crowns := [
		[Vector3( 0.0,  7.6,  0.0), 3.4, 2.3, f_mats[seed_i % 3]],
		[Vector3(-1.8,  6.8,  1.2), 2.5, 1.8, f_mats[(seed_i + 1) % 3]],
		[Vector3( 1.9,  6.9, -1.1), 2.6, 1.9, f_mats[(seed_i + 2) % 3]],
		[Vector3( 0.4,  8.6,  0.5), 2.2, 1.6, f_mats[(seed_i + 1) % 3]],
	]
	for cr: Array in crowns:
		var sp := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = float(cr[1]) * scale_k
		sm.height = float(cr[2]) * 2.0 * scale_k
		sm.radial_segments = 10
		sm.rings = 5
		sp.mesh = sm
		sp.material_override = cr[3] as Material
		sp.position = (cr[0] as Vector3) * scale_k
		sp.layers = lmask
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(sp)
	return root


## Sculpted Xanadui Hump-Shouldered Mountain Draft Ox hitched beside the 22 km Rift Portage Wagons!
static func draft_ox(parent: Node3D, mats: RefCounted, pos: Vector3, lmask: int, rot_y := 0.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	parent.add_child(root)
	var m_hide: Material = mats.call("mat", "ld.ox.hide")
	var m_dark: Material = mats.call("mat", "ld.tarwood")
	var m_horn: Material = mats.call("mat", "ld.horn")
	var m_oak: Material = mats.call("mat", "ld.oak")
	var m_rope: Material = mats.call("mat", "ld.rope")
	# Barrel torso & broad zebu shoulder hump
	_mi_box(root, m_hide, Vector3(0, 1.18, 0.0), Vector3(0.84, 0.88, 1.96), lmask)
	_mi_box(root, m_hide, Vector3(0, 1.56, -0.52), Vector3(0.68, 0.42, 0.62), lmask, Vector3(0.18, 0, 0))
	# Four sturdy legs & dark hooves
	for lx: float in [-0.28, 0.28]:
		for lz: float in [-0.68, 0.68]:
			_mi_cyl(root, m_hide, Vector3(lx, 0.44, lz), 0.11, 0.09, 0.86, lmask, Vector3.ZERO, 8)
			_mi_cyl(root, m_dark, Vector3(lx, 0.06, lz), 0.10, 0.11, 0.12, lmask, Vector3.ZERO, 8)
	# Heavy neck, lowered head, snout & wide curving ivory mountain-ox horns!
	_mi_box(root, m_hide, Vector3(0, 1.32, -1.12), Vector3(0.48, 0.56, 0.56), lmask, Vector3(-0.32, 0, 0))
	_mi_box(root, m_hide, Vector3(0, 1.18, -1.52), Vector3(0.40, 0.42, 0.52), lmask, Vector3(0.28, 0, 0))
	_mi_box(root, m_dark, Vector3(0, 1.05, -1.76), Vector3(0.32, 0.24, 0.20), lmask)
	for side: float in [-1.0, 1.0]:
		_mi_cyl(root, m_horn, Vector3(side * 0.34, 1.44, -1.36), 0.035, 0.065, 0.46, lmask, Vector3(0.22, 0, -side * 1.12), 8)
		_mi_cyl(root, m_horn, Vector3(side * 0.56, 1.62, -1.44), 0.020, 0.038, 0.32, lmask, Vector3(-0.30, 0, -side * 0.45), 8)
	# Tail & heavy carved wooden draft collar/harness trace
	_mi_cyl(root, m_dark, Vector3(0, 0.92, 1.06), 0.03, 0.04, 0.78, lmask, Vector3(0.22, 0, 0), 6, false)
	_mi_box(root, m_oak,  Vector3(0, 1.42, -0.82), Vector3(0.96, 0.16, 0.18), lmask)
	_mi_box(root, m_rope, Vector3(0, 1.24, -0.82), Vector3(0.92, 0.44, 0.08), lmask, Vector3.ZERO, false)
	return root


static func _mi_box(parent: Node3D, mat: Material, pos: Vector3, size: Vector3, lmask: int, rot := Vector3.ZERO, cast := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.layers = lmask
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func _mi_cyl(parent: Node3D, mat: Material, pos: Vector3, r_top: float, r_bot: float, h: float, lmask: int, rot := Vector3.ZERO, segs := 14, cast := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top; cm.bottom_radius = r_bot; cm.height = h; cm.radial_segments = segs
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.layers = lmask
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## ONE OBJECT MET THREE TIMES: Iron-Strapped Gihon Fifth Opal-and-Bullion Coffer!
## Appears (1) suspended in the South Pier Wharf Crane sling, (2) locked inside Customs Strongroom,
## and (3) smashed open with snapped iron hasp, glinting opals/gold & chalk 3-claw talisman in Drydock Pump-Cellar!
static func bullion_coffer(parent: Node3D, mats: RefCounted, pos: Vector3, lmask: int, rot_y := 0.0, smashed := false) -> Node3D:
	var root := Node3D.new()
	root.name = "GihonFifthCoffer"
	root.position = pos
	root.rotation.y = rot_y
	parent.add_child(root)
	if not smashed and MeshyProp.place(root, "res://data/landing_dockyards/props/ld_gihon_fifth_coffer.glb", Vector3.ZERO, 0.0, 0.72, lmask, {"max_span": 1.24}) != null:
		return root
	var m_wood: Material = mats.call("mat", "ld.tarwood")
	var m_iron: Material = mats.call("mat", "ld.iron")
	var m_gilt: Material = mats.call("mat", "ld.gilt")
	var m_opal: Material = mats.call("mat", "ld.opal")
	# Heavy tarred-timber chest body
	if not smashed:
		_mi_box(root, m_wood, Vector3(0, 0.28, 0), Vector3(1.18, 0.56, 0.72), lmask)
	else:
		# Open hollow chest walls revealing gleaming leftover gold ingots & luminous Lightwall opals inside!
		_mi_box(root, m_wood, Vector3(0, 0.08, 0),     Vector3(1.18, 0.16, 0.72), lmask)
		_mi_box(root, m_wood, Vector3(0, 0.34, 0.31),  Vector3(1.18, 0.44, 0.10), lmask)
		_mi_box(root, m_wood, Vector3(0, 0.34, -0.31), Vector3(1.18, 0.44, 0.10), lmask)
		_mi_box(root, m_wood, Vector3(-0.54, 0.34, 0), Vector3(0.10, 0.44, 0.52), lmask)
		_mi_box(root, m_wood, Vector3( 0.54, 0.34, 0), Vector3(0.10, 0.44, 0.52), lmask)
		for gi in 3:
			_mi_box(root, m_gilt, Vector3(-0.30 + float(gi) * 0.26, 0.24, -0.05), Vector3(0.19, 0.12, 0.32), lmask, Vector3(0, 0.15 * float(gi - 1), 0), false)
		_mi_box(root, m_opal, Vector3( 0.28, 0.26,  0.10), Vector3(0.16, 0.14, 0.16), lmask, Vector3(0.2, 0.5, 0.1), false)
		_mi_box(root, m_opal, Vector3(-0.14, 0.26,  0.12), Vector3(0.13, 0.12, 0.13), lmask, Vector3(0.1, -0.4, 0.2), false)
	# Riveted wrought-iron perimeter straps (offset 1.5 cm proud -> zero coplanar!)
	for sx: float in [-0.46, 0.0, 0.46]:
		_mi_box(root, m_iron, Vector3(sx, 0.28,  0.37), Vector3(0.08, 0.56, 0.03), lmask)
		_mi_box(root, m_iron, Vector3(sx, 0.28, -0.37), Vector3(0.08, 0.56, 0.03), lmask)
	_mi_box(root, m_iron, Vector3(0, 0.05, 0), Vector3(1.22, 0.08, 0.76), lmask)
	# Gilded lockplate & glowing turquoise-opal Fifth corner seals
	_mi_box(root, m_gilt, Vector3(0, 0.34, 0.39), Vector3(0.22, 0.18, 0.03), lmask)
	for cx: float in [-0.54, 0.54]:
		for cz: float in [-0.32, 0.32]:
			_mi_box(root, m_opal, Vector3(cx, 0.48, cz), Vector3(0.11, 0.11, 0.11), lmask, Vector3.ZERO, false)
	# Lid (cleanly latched or wrenched wide open with snapped iron hasp & bold chalk 3-claw talisman slab!)
	if not smashed:
		_mi_box(root, m_wood, Vector3(0, 0.62, 0), Vector3(1.22, 0.14, 0.76), lmask)
		for sx: float in [-0.46, 0.0, 0.46]:
			_mi_box(root, m_iron, Vector3(sx, 0.63, 0), Vector3(0.09, 0.17, 0.80), lmask)
		_mi_box(root, m_gilt, Vector3(0, 0.54, 0.405), Vector3(0.08, 0.16, 0.04), lmask)
	else:
		# Pried-open askew lid + snapped iron hasp + bold bright white chalked 3-claw tally slab in front!
		_mi_box(root, m_wood, Vector3(0.08, 0.86, -0.44), Vector3(1.22, 0.13, 0.76), lmask, Vector3(-1.18, 0.12, 0.06))
		for sx: float in [-0.46, 0.0, 0.46]:
			_mi_box(root, m_iron, Vector3(0.08 + sx, 0.86, -0.48), Vector3(0.08, 0.16, 0.78), lmask, Vector3(-1.18, 0.12, 0.06))
		_mi_box(root, m_gilt, Vector3(0.28, 0.04, 0.68), Vector3(0.14, 0.05, 0.24), lmask, Vector3(0, 0.48, 0))
		var m_chalk: Material = mats.call("mat", "ld.chalk")
		_mi_box(root, m_chalk, Vector3(-0.24, 0.045, 0.74), Vector3(0.56, 0.04, 0.42), lmask, Vector3(0, -0.22, 0))
		for ti in 3:
			_mi_box(root, m_iron, Vector3(-0.34 + float(ti) * 0.10, 0.072, 0.74), Vector3(0.028, 0.018, 0.32), lmask, Vector3(0, -0.22, 0))
	return root


## HERO GADGET #1 (CROSS-ZONE LINK #1): Animated Opal & Bullion Wharf Derrick Crane!
## Pivots smoothly between Barge Berth #2 (north, z=-15) and Customs Hand-Truck on South Pier!
static func wharf_crane_rig(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats: RefCounted = z.get("mats")
	var m_tim: Material = mats.call("mat", "ld.timbar")
	var m_teak: Material = mats.call("mat", "ld.teak")
	var m_iron: Material = mats.call("mat", "ld.iron")
	var m_brz: Material = mats.call("mat", "ld.bronze")
	var m_bas: Material = mats.call("mat", "ld.basalt.d")
	var m_rope: Material = mats.call("mat", "ld.rope")

	# Massive bolted basalt & iron turntable plinth on the South Pier deck (solid collision!)
	k.call("cyl", "ld.basalt.d", pos + Vector3(0, 0.45, 0), 2.15, 0.90, 12, true)
	k.call("cyl", "ld.iron",     pos + Vector3(0, 0.96, 0), 1.85, 0.14, 16, true)
	k.call("cyl", "ld.brass",    pos + Vector3(0, 1.07, 0), 1.62, 0.08, 16, false)

	var piv := Node3D.new()
	piv.name = "WharfCranePivot"
	piv.position = pos + Vector3(0, 1.12, 0)
	z.add_child(piv)

	# Heavy timber turntable sill & A-frame king-post mast (6.8 m tall!)
	_mi_box(piv, m_tim,  Vector3(0, 0.24, 0.0), Vector3(2.20, 0.48, 3.80), lmask)
	_mi_box(piv, m_iron, Vector3(0, 0.50, 0.0), Vector3(2.28, 0.08, 3.86), lmask)
	for sx: float in [-0.72, 0.72]:
		_mi_box(piv, m_tim,  Vector3(sx, 3.45, -0.35), Vector3(0.36, 6.20, 0.36), lmask)
		_mi_box(piv, m_tim,  Vector3(sx, 3.15,  1.25), Vector3(0.32, 6.60, 0.32), lmask, Vector3(-0.28, 0, 0))
		_mi_box(piv, m_iron, Vector3(sx, 6.35, -0.35), Vector3(0.44, 0.42, 0.46), lmask)
	_mi_box(piv, m_teak, Vector3(0, 6.45, -0.35), Vector3(2.05, 0.38, 0.42), lmask)

	# Stone-ballasted timber counterweight box at the tail (+Z)
	_mi_box(piv, m_tim, Vector3(0, 1.25, 1.65), Vector3(2.15, 1.55, 1.35), lmask)
	_mi_box(piv, m_bas, Vector3(0, 1.80, 1.65), Vector3(1.85, 0.72, 1.08), lmask)
	for band_y: float in [0.75, 1.30, 1.85]:
		_mi_box(piv, m_iron, Vector3(0, band_y, 1.65), Vector3(2.22, 0.08, 1.42), lmask)

	# Spoked iron winch drum, geared ratchet wheel & wooden hand-crank (horizontal axis via rotated CylinderMesh!)
	_mi_cyl(piv, m_teak, Vector3(0, 1.35, 0.25), 0.34, 0.34, 1.36, lmask, Vector3(0, 0, PI * 0.5), 14)
	_mi_cyl(piv, m_iron, Vector3(0.76, 1.35, 0.25), 0.56, 0.56, 0.12, lmask, Vector3(0, 0, PI * 0.5), 16)
	_mi_cyl(piv, m_brz,  Vector3(-0.76, 1.35, 0.25), 0.46, 0.46, 0.12, lmask, Vector3(0, 0, PI * 0.5), 14)
	var lever := Node3D.new()
	lever.position = Vector3(1.06, 1.10, 0.55)
	piv.add_child(lever)
	_mi_box(lever, m_iron, Vector3(0, 0.55, 0), Vector3(0.08, 1.15, 0.08), lmask, Vector3(0.22, 0, 0))
	_mi_cyl(lever, m_brz,  Vector3(0, 1.12, 0.12), 0.07, 0.07, 0.24, lmask, Vector3(0, 0, PI * 0.5), 10)

	# Towering angled 11.2 m Boom Jib reaching north (-Z) straight over Berth #2 Gihon Bullion Barge!
	var jib_a := Vector3(0.0, 0.65, -1.20)
	var jib_b := Vector3(0.0, 7.80, -8.85)
	var jib_mid := (jib_a + jib_b) * 0.5
	var jib_len := jib_a.distance_to(jib_b)
	var jib_pitch := atan2(jib_b.y - jib_a.y, -(jib_b.z - jib_a.z))
	for sx: float in [-0.36, 0.36]:
		_mi_box(piv, m_tim, jib_mid + Vector3(sx, 0, 0), Vector3(0.26, 0.34, jib_len), lmask, Vector3(jib_pitch, 0, 0))
	for bi in 5:
		var bt := float(bi + 1) / 6.0
		var bp := jib_a.lerp(jib_b, bt)
		_mi_box(piv, m_iron, bp, Vector3(1.02, 0.38, 0.16), lmask, Vector3(jib_pitch, 0, 0))
	# Twin iron tie-rods from Mast Head (0, 6.45, -0.35) to Jib Tip (0, 7.80, -8.85)
	var tie_a := Vector3(0.0, 6.45, -0.35)
	var tie_mid := (tie_a + jib_b) * 0.5
	var tie_len := tie_a.distance_to(jib_b)
	var tie_pitch := atan2(jib_b.y - tie_a.y, -(jib_b.z - tie_a.z))
	for sx: float in [-0.42, 0.42]:
		_mi_box(piv, m_iron, tie_mid + Vector3(sx, 0, 0), Vector3(0.06, 0.06, tie_len), lmask, Vector3(tie_pitch, 0, 0), false)
	# Overhead sheave pulley wheel at Jib Tip
	_mi_cyl(piv, m_brz, jib_b, 0.38, 0.38, 0.22, lmask, Vector3(0, 0, PI * 0.5), 14)

	# Hoist chain & suspended Iron-Strapped Gihon Fifth Coffer #1!
	var hoist := Node3D.new()
	hoist.name = "WharfCraneHoist"
	hoist.position = jib_b
	piv.add_child(hoist)
	var chain_mi := _mi_cyl(hoist, m_iron, Vector3(0, -2.40, 0), 0.042, 0.042, 4.80, lmask, Vector3.ZERO, 8)
	var load_n := Node3D.new()
	load_n.position = Vector3(0, -4.80, 0)
	hoist.add_child(load_n)
	# Iron sling spreader bar & rope straps cradling Coffer #1
	_mi_box(load_n, m_iron, Vector3(0, 0.72, 0), Vector3(1.36, 0.10, 0.12), lmask)
	for sx: float in [-0.54, 0.54]:
		_mi_box(load_n, m_rope, Vector3(sx, 0.36, 0.38), Vector3(0.05, 0.78, 0.05), lmask, Vector3(-0.08, 0, 0), false)
		_mi_box(load_n, m_rope, Vector3(sx, 0.36, -0.38), Vector3(0.05, 0.78, 0.05), lmask, Vector3(0.08, 0, 0), false)
	bullion_coffer(load_n, mats, Vector3(0, -0.02, 0), lmask, 0.0, false)

	return {"pivot": piv, "load": load_n, "chain": chain_mi, "lever": lever}


## Sculpted 18-22 m Xanadui Lake Cargo Barge (warm terracotta cabin roof, connected stempost, standing shrouds & exposed drydock ribs!).
static func xanadu_barge(parent: Node3D, mats: RefCounted, pos: Vector3, lmask: int, rot_y := 0.0, for_drydock := false, length := 20.0) -> Node3D:
	var root := Node3D.new()
	root.name = "XanaduDrydockBarge" if for_drydock else "XanaduLakeBarge"
	root.position = pos
	root.rotation.y = rot_y
	parent.add_child(root)
	var m_hull: Material = mats.call("mat", "ld.timbar")
	var m_tar: Material = mats.call("mat", "ld.tarwood")
	var m_teak: Material = mats.call("mat", "ld.teak")
	var m_pine: Material = mats.call("mat", "ld.pine")
	var m_roof: Material = mats.call("mat", "ld.roof.tile")
	var m_kashi: Material = mats.call("mat", "ld.kashi")
	var m_gilt: Material = mats.call("mat", "ld.gilt")
	var m_iron: Material = mats.call("mat", "ld.iron")
	var m_sail: Material = mats.call("mat", "ld.sail")
	var m_rope: Material = mats.call("mat", "ld.rope")

	var half_l := length * 0.5
	var base_y := 1.10 if for_drydock else -0.35

	# Drydock heavy oak keel-blocks & angled diagonal timber bilge-shores!
	if for_drydock:
		for ki in 7:
			var kz := lerpf(-half_l + 2.4, half_l - 2.4, float(ki) / 6.0)
			_mi_box(root, m_teak, Vector3(0, 0.52, kz), Vector3(1.45, 1.04, 0.72), lmask)
			_mi_box(root, m_tar,  Vector3(0, 1.06, kz), Vector3(1.10, 0.14, 0.80), lmask)
		# Heavy diagonal bilge-shores bracing both flanks of the propped hull!
		for si in 5:
			var sz := lerpf(-half_l + 3.4, half_l - 3.4, float(si) / 4.0)
			for side: float in [-1.0, 1.0]:
				_mi_box(root, m_pine, Vector3(side * 3.15, 1.35, sz), Vector3(0.24, 2.95, 0.24), lmask, Vector3(0, 0, side * 0.44))
				_mi_box(root, m_teak, Vector3(side * 3.85, 0.14, sz), Vector3(0.75, 0.28, 0.65), lmask)

	# Heavy continuous central Timbar keel timber (running along local Z!)
	_mi_box(root, m_tar, Vector3(0, base_y + 0.18, 0), Vector3(0.54, 0.38, length - 0.8), lmask)

	# Tapered double-ended layered curved barge hull sections (7 longitudinal stations)
	var stations := [
		[-0.48, 0.55, 1.6], [-0.38, 1.85, 2.25], [-0.22, 2.55, 2.5],
		[ 0.00, 2.75, 2.6], [ 0.22, 2.55, 2.5],  [ 0.38, 1.85, 2.25], [ 0.48, 0.55, 1.6],
	]
	for si in stations.size() - 1:
		var z0 := float(stations[si][0]) * length
		var z1 := float(stations[si + 1][0]) * length
		var zm := (z0 + z1) * 0.5
		var seg_l := absf(z1 - z0) + 0.18
		var lap := 0.018 * float(si % 2)
		var hw := (float(stations[si][1]) + float(stations[si + 1][1])) * 0.5 + lap
		var hh := (float(stations[si][2]) + float(stations[si + 1][2])) * 0.5 + lap
		var y_off := 0.016 * float(si % 2)
		# Lower tarred bilge hull (inset 0.04 in Z vs upper strake -> zero coplanar!)
		_mi_box(root, m_tar,  Vector3(0, base_y + hh * 0.24 + y_off, zm), Vector3(hw * 1.68, hh * 0.44, seg_l - 0.04), lmask)
		# Upper planked freeboard hull (on drydock, leave starboard midship stripped to expose curved ribs!)
		var is_stripped := for_drydock and (si == 2 or si == 3)
		if not is_stripped:
			_mi_box(root, m_hull, Vector3(0, base_y + hh * 0.68 + y_off * 1.2, zm), Vector3(hw * 1.96, hh * 0.54, seg_l), lmask)
		else:
			_mi_box(root, m_hull, Vector3(-hw * 0.48, base_y + hh * 0.68 + y_off * 1.2, zm), Vector3(hw * 1.00, hh * 0.54, seg_l), lmask)
			_mi_box(root, m_teak, Vector3( 0.0,       base_y + hh * 0.50 + y_off * 1.4, zm), Vector3(hw * 1.72, 0.24, seg_l - 0.06), lmask)
			for ri in 4:
				var rz := lerpf(z0 + 0.35, z1 - 0.35, float(ri) / 3.0)
				_mi_box(root, m_pine, Vector3(hw * 0.86, base_y + hh * 0.72, rz), Vector3(0.22, hh * 0.68, 0.20), lmask, Vector3(0, 0, -0.22))
			_mi_box(root, m_pine, Vector3(hw * 0.96 + lap * 0.5, base_y + hh * 0.48 + y_off, zm), Vector3(0.12, 0.30, seg_l + 0.12), lmask)
			_mi_box(root, m_tar,  Vector3(hw * 0.98, base_y + hh * 0.36, zm), Vector3(0.08, 0.06, seg_l + 0.1), lmask)
		# Teak sheer strake gunwale & understated turquoise Xanadui painted waterline trim
		_mi_box(root, m_teak,  Vector3(-hw * 0.96, base_y + hh * 0.98, zm), Vector3(0.22, 0.26, seg_l), lmask)
		if not is_stripped:
			_mi_box(root, m_teak,  Vector3( hw * 0.96, base_y + hh * 0.98, zm), Vector3(0.22, 0.26, seg_l), lmask)
			_mi_box(root, m_kashi, Vector3( hw * 0.99, base_y + hh * 0.84, zm), Vector3(0.08, 0.14, seg_l - 0.1), lmask)
		_mi_box(root, m_kashi, Vector3(-hw * 0.99, base_y + hh * 0.84, zm), Vector3(0.08, 0.14, seg_l - 0.1), lmask)

	# Connected Swept Xanadui Prow & Stern Stemposts with carved knee & gilded finials!
	_mi_box(root, m_hull, Vector3(0, base_y + 1.25, -half_l + 0.18), Vector3(0.95, 1.85, 1.35), lmask)
	_mi_box(root, m_teak, Vector3(0, base_y + 2.38, -half_l - 0.18), Vector3(0.36, 2.75, 0.44), lmask, Vector3(-0.34, 0, 0))
	_mi_box(root, m_gilt, Vector3(0, base_y + 3.74, -half_l - 0.62), Vector3(0.24, 0.40, 0.24), lmask)
	_mi_box(root, m_hull, Vector3(0, base_y + 1.15,  half_l - 0.18), Vector3(0.95, 1.65, 1.25), lmask)
	_mi_box(root, m_teak, Vector3(0, base_y + 2.10,  half_l + 0.16), Vector3(0.36, 2.25, 0.40), lmask, Vector3(0.26, 0, 0))

	# Recessed deck planking (8 cm below sheer strake -> 0 coplanar!), raised aft steering cabin w/ TERRACOTTA pitched roof!
	_mi_box(root, m_pine, Vector3(0, base_y + 2.30, 0), Vector3(4.30, 0.16, length * 0.72), lmask)
	_mi_box(root, m_teak, Vector3(0, base_y + 3.22, half_l * 0.46), Vector3(3.60, 1.56, 3.80), lmask)
	_mi_box(root, m_roof, Vector3(0, base_y + 4.06, half_l * 0.46), Vector3(3.92, 0.18, 4.12), lmask)
	_mi_box(root, m_roof, Vector3(0, base_y + 4.24, half_l * 0.46), Vector3(2.90, 0.20, 3.70), lmask)
	_mi_box(root, m_gilt, Vector3(0, base_y + 4.38, half_l * 0.46), Vector3(0.16, 0.12, 3.82), lmask, Vector3.ZERO, false)
	_mi_box(root, m_iron, Vector3(0, base_y + 2.56, -1.2), Vector3(2.80, 0.36, 4.80), lmask)
	# Vertical lateen mast + standing hemp shrouds + angled furled lateen sail spar!
	var mast_h := 7.6 if for_drydock else 9.8
	_mi_cyl(root, m_teak, Vector3(0, base_y + 2.4 + mast_h * 0.5, -1.6), 0.14, 0.22, mast_h, lmask, Vector3.ZERO, 12)
	for side: float in [-1.0, 1.0]:
		_mi_box(root, m_rope, Vector3(side * 1.15, base_y + 2.4 + mast_h * 0.42, -1.6), Vector3(0.04, mast_h * 0.86, 0.04), lmask, Vector3(0, 0, side * 0.27), false)
	if not for_drydock:
		_mi_cyl(root, m_pine, Vector3(0.18, base_y + 7.6, -1.6), 0.08, 0.10, 11.4, lmask, Vector3(1.18, 0, 0), 10)
		_mi_cyl(root, m_sail, Vector3(0.24, base_y + 7.45, -1.6), 0.20, 0.18, 9.6, lmask, Vector3(1.18, 0, 0), 10)
		bullion_coffer(root, mats, Vector3(-0.75, base_y + 2.76, -1.8), lmask, 0.12, false)
		bullion_coffer(root, mats, Vector3( 0.75, base_y + 2.76, -0.4), lmask, -0.08, false)
		_mi_cyl(root, m_rope, Vector3(-1.35, base_y + 2.60, -5.2), 0.42, 0.42, 0.28, lmask, Vector3.ZERO, 12)
	else:
		# Shipwright's wooden scaffolding stage & replacement planks along open starboard side!
		for pz: float in [-3.2, 0.0, 3.2]:
			_mi_box(root, m_pine, Vector3(3.65, 1.40, pz), Vector3(0.16, 2.80, 0.16), lmask)
			_mi_box(root, m_pine, Vector3(4.55, 1.40, pz), Vector3(0.16, 2.80, 0.16), lmask)
			_mi_box(root, m_pine, Vector3(4.10, 2.15, pz), Vector3(1.05, 0.14, 0.16), lmask)
		_mi_box(root, m_teak, Vector3(4.10, 2.28, 0.0), Vector3(0.95, 0.10, 7.20), lmask)
	return root


## Freshly Framed Open-Ribbed 8 m Xanadui Fishing Skiff on Inclined Greased Launch Slipway Skids!
static func framed_fishing_skiff(parent: Node3D, mats: RefCounted, pos: Vector3, lmask: int, rot_y := 0.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	parent.add_child(root)
	var m_tim: Material = mats.call("mat", "ld.timbar")
	var m_pine: Material = mats.call("mat", "ld.pine")
	var m_teak: Material = mats.call("mat", "ld.teak")
	var m_tar: Material = mats.call("mat", "ld.tarwood")
	# Inclined greased launch slipway rails & cross-ties
	for sx: float in [-0.95, 0.95]:
		_mi_box(root, m_tar, Vector3(sx, 0.24, 0), Vector3(0.28, 0.24, 9.20), lmask, Vector3(-0.075, 0, 0))
	for sz: float in [-3.6, -2.0, -0.4, 1.2, 2.8, 4.0]:
		_mi_box(root, m_tim, Vector3(0, 0.10, sz), Vector3(2.60, 0.18, 0.28), lmask)
	# Central heavy keel + garboard bottom strakes + 11 curved flared hull ribs + thwarts!
	_mi_box(root, m_teak, Vector3(0, 0.52, 0), Vector3(0.24, 0.26, 7.80), lmask, Vector3(-0.075, 0, 0))
	for ri in 11:
		var t := (float(ri) - 5.0) / 5.0
		var rz := t * 3.35
		var w_k := sqrt(maxf(0.14, 1.0 - t * t * 0.86))
		var rw := 1.22 * w_k
		var y_base := 0.64 + rz * 0.075
		# Bottom floor timber + flared port/starboard bent ribs
		_mi_box(root, m_pine, Vector3(0, y_base, rz), Vector3(rw * 1.45, 0.10, 0.13), lmask)
		for side: float in [-1.0, 1.0]:
			_mi_box(root, m_pine, Vector3(side * rw * 0.86, y_base + 0.48, rz), Vector3(0.11, 0.96, 0.13), lmask, Vector3(0, 0, -side * 0.34))
			_mi_box(root, m_pine, Vector3(side * rw * 1.04, y_base + 1.02, rz), Vector3(0.11, 0.52, 0.13), lmask, Vector3(0, 0, -side * 0.14))
	# Three freshly fitted clinker bilge strakes along the lower hull + rowing thwarts + sweeping bow/stern posts!
	for side: float in [-1.0, 1.0]:
		_mi_box(root, m_oak_mat(mats), Vector3(side * 0.62, 0.86, 0.0), Vector3(0.08, 0.30, 6.20), lmask, Vector3(-0.075, 0, -side * 0.52))
		_mi_box(root, m_teak,          Vector3(side * 1.08, 1.78, 0.0), Vector3(0.14, 0.15, 6.60), lmask, Vector3(-0.075, 0, 0))
	for tz: float in [-1.6, 0.2, 1.9]:
		_mi_box(root, m_oak_mat(mats), Vector3(0, 1.40 + tz * 0.075, tz), Vector3(1.85, 0.09, 0.36), lmask)
	_mi_box(root, m_teak, Vector3(0, 1.42, -3.72), Vector3(0.20, 1.88, 0.26), lmask, Vector3(-0.36, 0, 0))
	_mi_box(root, m_teak, Vector3(0, 1.62,  3.70), Vector3(0.20, 1.60, 0.24), lmask, Vector3( 0.28, 0, 0))
	return root


static func m_oak_mat(mats: RefCounted) -> Material:
	return mats.call("mat", "ld.oak") as Material


## HERO GADGET #4 (CROSS-ZONE LINK #2): Rotating Bronze & Tungang-Glass Fresnel Oil-Beacon Lens (+18.5 m)!
## Uses a custom Fresnel-attenuated volumetric additive ShaderMaterial beam (zero opaque hard edges; strictly night-only!).
static var _beacon_beam_shader: Shader = null
static func fresnel_beacon_rig(z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats: RefCounted = z.get("mats")
	var m_brz: Material = mats.call("mat", "ld.bronze.d")
	var m_brass: Material = mats.call("mat", "ld.brass")
	var m_gilt: Material = mats.call("mat", "ld.gilt")
	var m_cop: Material = mats.call("mat", "ld.copper")

	var base := Node3D.new()
	base.name = "FresnelBeaconRig"
	base.position = pos
	z.add_child(base)
	# Molded cast-bronze pedestal, geared brass clockwork drive ring & twin copper Qiblai-oil feed pipes!
	_mi_cyl(base, m_brz,   Vector3(0, 0.60, 0), 0.96, 1.18, 1.20, lmask, Vector3.ZERO, 16)
	_mi_cyl(base, m_brass, Vector3(0, 1.24, 0), 1.08, 1.08, 0.12, lmask, Vector3.ZERO, 20)
	# Geared clockwork tooth collar around pedestal top
	for gi in 16:
		var ga := float(gi) * TAU / 16.0
		_mi_box(base, m_gilt, Vector3(cos(ga) * 1.10, 1.24, sin(ga) * 1.10), Vector3(0.08, 0.10, 0.08), lmask, Vector3(0, -ga, 0), false)
	_mi_cyl(base, m_cop,   Vector3(0, 1.62, 0), 0.66, 0.72, 0.60, lmask, Vector3.ZERO, 16)
	for sx: float in [-0.88, 0.88]:
		_mi_cyl(base, m_cop,   Vector3(sx, 0.88, 0.0), 0.045, 0.045, 1.56, lmask, Vector3.ZERO, 10, false)
		_mi_cyl(base, m_brass, Vector3(sx, 1.64, 0.0), 0.075, 0.075, 0.10, lmask, Vector3.ZERO, 10, false)

	# Rotating clockwork Fresnel lens carriage!
	var rotor := Node3D.new()
	rotor.name = "FresnelLensRotor"
	rotor.position = Vector3(0, 2.40, 0)
	base.add_child(rotor)
	var lens_mat := StandardMaterial3D.new()
	lens_mat.albedo_color = Color(1.00, 0.90, 0.56)
	lens_mat.roughness = 0.10; lens_mat.metallic = 0.15
	lens_mat.emission_enabled = true
	lens_mat.emission = Color(1.00, 0.78, 0.34)
	lens_mat.emission_energy_multiplier = 4.60
	# Concentric stepped Tungang glass Fresnel drum + twin brass bullseye optics rings!
	if MeshyProp.place(rotor, "res://data/landing_dockyards/props/ld_fresnel_beacon_lens.glb", Vector3(0.0, -0.68, 0.0), 0.0, 1.56, lmask, {"max_span": 1.35, "keep_emission": true}) == null:
		_mi_cyl(rotor, lens_mat, Vector3(0, 0.0, 0), 0.54, 0.54, 1.14, lmask, Vector3.ZERO, 20, false)
		for ry: float in [-0.46, -0.22, 0.0, 0.22, 0.46]:
			var tm := TorusMesh.new(); tm.inner_radius = 0.56; tm.outer_radius = 0.64; tm.rings = 24
			var tmi := MeshInstance3D.new()
			tmi.mesh = tm; tmi.material_override = m_gilt; tmi.position = Vector3(0, ry, 0); tmi.layers = lmask
			tmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rotor.add_child(tmi)
		# Twin opposite brass bullseye lens frames facing along +/-X beam axes!
		for bsgn: float in [-1.0, 1.0]:
			var bm_t := TorusMesh.new(); bm_t.inner_radius = 0.28; bm_t.outer_radius = 0.36; bm_t.rings = 20
			var bmi := MeshInstance3D.new()
			bmi.mesh = bm_t; bmi.material_override = m_gilt; bmi.position = Vector3(bsgn * 0.61, 0.0, 0.0)
			bmi.rotation = Vector3(0.0, 0.0, PI * 0.5); bmi.layers = lmask
			bmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			rotor.add_child(bmi)
		for ri in 6:
			var ra := float(ri) * TAU / 6.0
			_mi_box(rotor, m_brass, Vector3(cos(ra) * 0.62, 0, sin(ra) * 0.62), Vector3(0.06, 1.24, 0.06), lmask, Vector3(0, -ra, 0), false)
		_mi_cyl(rotor, m_brz, Vector3(0, 0.74, 0), 0.34, 0.68, 0.36, lmask, Vector3.ZERO, 16, false)

	# Dual SOFT FRESNEL-ATTENUATED VOLUMETRIC ADDITIVE LIGHTHOUSE BEAMS (strictly outside cage, tilted -3.5 deg down, night-only!)
	if _beacon_beam_shader == null:
		_beacon_beam_shader = Shader.new()
		_beacon_beam_shader.code = """
shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;
uniform vec3 beam_col = vec3(1.0, 0.80, 0.36);
uniform float beam_alpha = 0.34;
void fragment() {
	float edge = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 2.8);
	// CylinderMesh UV.y = 0 at top (far flared end), UV.y = 1 at bottom (near lens end)
	float near_soft = smoothstep(1.0, 0.90, UV.y);
	float far_fade = pow(clamp(UV.y, 0.0, 1.0), 1.65);
	ALBEDO = beam_col * (0.85 + 0.55 * UV.y);
	ALPHA = edge * near_soft * far_fade * beam_alpha;
}
"""
	var beam_mat := ShaderMaterial.new()
	beam_mat.shader = _beacon_beam_shader
	beam_mat.set_shader_parameter("beam_col", Vector3(1.00, 0.78, 0.32))
	beam_mat.set_shader_parameter("beam_alpha", 0.34)
	var beams: Array[MeshInstance3D] = []
	var beam_len := 44.0
	var tilt := 0.062   # ~3.5 deg downward sweep across Lake Qiblai
	var start_r := 1.85
	var center_r := start_r + beam_len * 0.5
	for sgn: float in [-1.0, 1.0]:
		var cm := CylinderMesh.new()
		cm.top_radius = 4.20      # far flared end (+Y in local cylinder space -> UV.y = 0)
		cm.bottom_radius = 0.52   # near lens end (-Y in local cylinder space -> UV.y = 1)
		cm.height = beam_len
		cm.radial_segments = 24
		cm.rings = 4
		cm.cap_top = false
		cm.cap_bottom = false
		var bm := MeshInstance3D.new()
		bm.mesh = cm
		bm.material_override = beam_mat
		bm.layers = lmask
		bm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bm.position = Vector3(sgn * center_r * cos(tilt), -center_r * sin(tilt), 0.0)
		bm.rotation = Vector3(0.0, 0.0, -sgn * (PI * 0.5 + tilt))
		rotor.add_child(bm)
		beams.append(bm)

	return {"root": base, "rotor": rotor, "lens_mat": lens_mat, "beam_mat": beam_mat, "beams": beams}


## Towering Persian-Xanadui Tropical Badgir Wind-Catcher Tower crowning Customs Hall (+9.10 -> +16.50 m)!
static func badgir_tower(k: RefCounted, pos: Vector3, width := 4.2, depth := 3.4, height := 7.4) -> void:
	var hw := width * 0.5
	var hd := depth * 0.5
	# Corner masonry piers & deep shadowed horizontal cedar wind-louvers on all four faces!
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.call("bx", "ld.lime.d", pos + Vector3(sx * (hw - 0.34), height * 0.5, sz * (hd - 0.34)), Vector3(0.68, height, 0.68), true)
	# Lower stone plinth collar & internal cross-baffle shafts catching cool lake breezes from any azimuth
	k.call("bx", "ld.lime",    pos + Vector3(0, 0.40, 0), Vector3(width + 0.14, 0.88, depth + 0.14), false)
	k.call("bx", "ld.plaster", pos + Vector3(0, height * 0.48, 0), Vector3(width - 0.96, height * 0.86, 0.24), false)
	k.call("bx", "ld.plaster", pos + Vector3(0, height * 0.48, 0), Vector3(0.24, height * 0.86, depth - 0.96), false)
	# Vertical masonry mullions splitting each wind-scoop bay into slender twin Persian badgir vents!
	k.call("bx", "ld.lime", pos + Vector3(0, height * 0.52,  hd - 0.20), Vector3(0.28, height - 1.2, 0.28), false)
	k.call("bx", "ld.lime", pos + Vector3(0, height * 0.52, -hd + 0.20), Vector3(0.28, height - 1.2, 0.28), false)
	k.call("bx", "ld.lime", pos + Vector3( hw - 0.20, height * 0.52, 0), Vector3(0.28, height - 1.2, 0.28), false)
	k.call("bx", "ld.lime", pos + Vector3(-hw + 0.20, height * 0.52, 0), Vector3(0.28, height - 1.2, 0.28), false)
	# Stacked louvered cedar breeze-slats recessed cleanly inside the masonry piers (7 rows -> crisp tropical silhouette!)
	var n_louv := int((height - 1.6) / 0.72)
	for li in n_louv:
		var ly := 1.15 + float(li) * 0.72
		k.call("bx", "ld.teak", pos + Vector3(0, ly,  hd - 0.26), Vector3(width - 1.36, 0.14, 0.22), false)
		k.call("bx", "ld.teak", pos + Vector3(0, ly, -hd + 0.26), Vector3(width - 1.36, 0.14, 0.22), false)
		k.call("bx", "ld.teak", pos + Vector3( hw - 0.26, ly, 0), Vector3(0.22, 0.14, depth - 1.36), false)
		k.call("bx", "ld.teak", pos + Vector3(-hw + 0.26, ly, 0), Vector3(0.22, 0.14, depth - 1.36), false)
	# Glazed turquoise kashi cornice band, stepped overhanging wind-scoop hood, terracotta cap & projecting scaffold poles!
	k.call("bx", "ld.kashi",     pos + Vector3(0, height - 0.34, 0), Vector3(width + 0.18, 0.42, depth + 0.18), false)
	k.call("bx", "ld.lime.d",    pos + Vector3(0, height + 0.14, 0), Vector3(width + 0.58, 0.36, depth + 0.58), false)
	k.call("bx", "ld.roof.tile", pos + Vector3(0, height + 0.44, 0), Vector3(width + 0.08, 0.26, depth + 0.08), false)
	k.call("bx", "ld.roof.tile", pos + Vector3(0, height + 0.72, 0), Vector3(width - 0.90, 0.28, depth - 0.90), false)
	k.call("cyl","ld.gilt",      pos + Vector3(0, height + 1.10, 0), 0.10, 0.52, 8, false)
	for px: float in [-hw * 0.52, hw * 0.52]:
		k.call("bx", "ld.timbar", pos + Vector3(px, height - 0.92, 0), Vector3(0.12, 0.12, depth + 1.45), false)
		k.call("bx", "ld.timbar", pos + Vector3(px, height - 2.35, 0), Vector3(0.12, 0.12, depth + 1.25), false)


## Sculpted 22 km Rift Portage Heavy Double-Braked Mountain Ox-Wagon (horizontal axles via rotated cylinders!).
static func ox_wagon(parent: Node3D, mats: RefCounted, pos: Vector3, lmask: int, rot_y := 0.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	parent.add_child(root)
	var m_oak: Material = mats.call("mat", "ld.oak")
	var m_tim: Material = mats.call("mat", "ld.timbar")
	var m_iron: Material = mats.call("mat", "ld.iron")
	var m_awn: Material = mats.call("mat", "ld.awning")
	var m_sack: Material = mats.call("mat", "ld.sack")
	var m_saf: Material = mats.call("mat", "ld.saffron")

	# Heavy oak chassis bed & side plank rails
	_mi_box(root, m_tim, Vector3(0, 0.94, 0), Vector3(2.10, 0.22, 4.40), lmask)
	for sx: float in [-1.02, 1.02]:
		_mi_box(root, m_oak, Vector3(sx, 1.42, 0), Vector3(0.10, 0.82, 4.30), lmask)
	_mi_box(root, m_oak, Vector3(0, 1.42, -2.14), Vector3(2.12, 0.82, 0.10), lmask)
	_mi_box(root, m_oak, Vector3(0, 1.42,  2.14), Vector3(2.12, 0.82, 0.10), lmask)
	# Twin horizontal axles & four big spoked iron-tired wheels!
	for wz: float in [-1.45, 1.45]:
		_mi_cyl(root, m_iron, Vector3(0, 0.68, wz), 0.08, 0.08, 2.52, lmask, Vector3(0, 0, PI * 0.5), 10)
		for side: float in [-1.22, 1.22]:
			var tm := TorusMesh.new(); tm.inner_radius = 0.58; tm.outer_radius = 0.68; tm.rings = 18
			var wmi := MeshInstance3D.new()
			wmi.mesh = tm; wmi.material_override = m_iron; wmi.position = Vector3(side, 0.68, wz)
			wmi.rotation = Vector3(0, 0, PI * 0.5); wmi.layers = lmask
			root.add_child(wmi)
			_mi_cyl(root, m_oak, Vector3(side, 0.68, wz), 0.14, 0.14, 0.18, lmask, Vector3(0, 0, PI * 0.5), 10)
			for sp_i in 4:
				_mi_box(root, m_oak, Vector3(side, 0.68, wz), Vector3(0.08, 1.18, 0.08), lmask, Vector3(float(sp_i) * PI * 0.25, 0, 0))
	# Canvas portage tilt cover & stacked salt/saffron crates inside!
	_mi_box(root, m_sack, Vector3(-0.36, 1.38, -0.5), Vector3(0.84, 0.62, 1.35), lmask)
	_mi_box(root, m_saf,  Vector3( 0.42, 1.34,  0.4), Vector3(0.76, 0.54, 1.10), lmask)
	_mi_box(root, m_awn,  Vector3(0, 2.42, 0.15), Vector3(2.26, 0.14, 3.60), lmask)
	for side: float in [-1.06, 1.06]:
		_mi_box(root, m_awn, Vector3(side, 2.02, 0.15), Vector3(0.08, 0.78, 3.55), lmask)
	# Forward draft pole & double ox yoke!
	_mi_box(root, m_tim, Vector3(0, 0.90, -3.45), Vector3(0.14, 0.14, 2.65), lmask)
	_mi_box(root, m_oak, Vector3(0, 0.94, -4.45), Vector3(2.20, 0.14, 0.18), lmask)
	return root


## HERO GADGET #13 (CROSS-ZONE LINK #3): Graving Drydock Sluice & Capstan Bilge-Pump Rig!
static func drydock_capstan_pump(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats: RefCounted = z.get("mats")
	var m_tim: Material = mats.call("mat", "ld.timbar")
	var m_oak: Material = mats.call("mat", "ld.oak")
	var m_iron: Material = mats.call("mat", "ld.iron")
	var m_brz: Material = mats.call("mat", "ld.bronze")
	var m_cop: Material = mats.call("mat", "ld.copper")

	k.call("cyl", "ld.basalt.d", pos + Vector3(0, 0.18, 0), 1.35, 0.36, 12, true)
	var capstan := Node3D.new()
	capstan.position = pos + Vector3(0, 0.36, 0)
	z.add_child(capstan)
	# Hourglass timber-and-iron marine capstan barrel + 4 removable oak capstan bars!
	_mi_cyl(capstan, m_tim,  Vector3(0, 0.56, 0), 0.38, 0.48, 1.12, lmask, Vector3.ZERO, 12)
	_mi_cyl(capstan, m_iron, Vector3(0, 1.16, 0), 0.52, 0.46, 0.24, lmask, Vector3.ZERO, 12)
	_mi_cyl(capstan, m_brz,  Vector3(0, 1.32, 0), 0.36, 0.46, 0.10, lmask, Vector3.ZERO, 12)
	for bi in 4:
		var ba := float(bi) * PI * 0.5
		_mi_box(capstan, m_oak, Vector3(cos(ba) * 1.15, 1.15, sin(ba) * 1.15), Vector3(1.55, 0.11, 0.11), lmask, Vector3(0, -ba, 0))
	# Adjacent twin copper-bound leather-piston bilge pump barrels & timber discharge chute!
	for px: float in [-0.45, 0.45]:
		_mi_cyl(z, m_cop,  pos + Vector3(px, 0.72, 1.65), 0.22, 0.24, 1.44, lmask, Vector3.ZERO, 12)
		_mi_cyl(z, m_iron, pos + Vector3(px, 1.56, 1.65), 0.05, 0.05, 0.56, lmask, Vector3.ZERO, 8)
	_mi_box(z, m_tim, pos + Vector3(0, 1.25, 2.25), Vector3(1.15, 0.24, 1.10), lmask)
	return {"capstan": capstan}


## Glowing Boiling Pine-Pitch Caulking Kettle over Brick Charcoal Hearth (Zone VII)!
static func pitch_kettle_furnace(k: RefCounted, pos: Vector3) -> void:
	k.call("cyl", "ld.brick.d", pos + Vector3(0, 0.44, 0), 1.22, 0.88, 12, true)
	k.call("cyl", "ld.ember",   pos + Vector3(0, 0.42, 0), 0.76, 0.56, 10, false)
	k.call("cyl", "ld.iron",    pos + Vector3(0, 1.04, 0), 0.92, 0.68, 14, true)
	k.call("cyl", "ld.pitch",   pos + Vector3(0, 1.36, 0), 0.86, 0.08, 14, false)
	# Brick hearth firebox mouth facing east + stacked firewood billets
	k.call("bx", "ld.brick",    pos + Vector3(1.06, 0.28, 0), Vector3(0.42, 0.56, 0.78), false)
	k.call("bx", "ld.ember",    pos + Vector3(1.22, 0.24, 0), Vector3(0.18, 0.34, 0.46), false)


## Long Iron-Banded Hardwood Plank Steam-Box with Toggleable White Steam Clouds (Zone VII)!
static func plank_steam_box(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats: RefCounted = z.get("mats")
	var m_steam: Material = mats.call("mat", "ld.steam")
	# Brick boiler firebox & three masonry trestle piers
	k.call("bx", "ld.brick.d", pos + Vector3(0, 0.46, -2.1), Vector3(1.45, 0.92, 1.50), true)
	k.call("bx", "ld.ember",   pos + Vector3(0.68, 0.30, -2.1), Vector3(0.14, 0.36, 0.56), false)
	for sz: float in [-0.4, 1.2, 2.8]:
		k.call("bx", "ld.lime.d", pos + Vector3(0, 0.46, sz), Vector3(1.10, 0.92, 0.45), true)
	# Long 6.2 m iron-banded cedar steam chamber + emerging bent Timbar plank + brass valve wheel!
	k.call("bx", "ld.teak", pos + Vector3(0, 1.24, 0.4), Vector3(0.96, 0.68, 6.20), true)
	for bz: float in [-2.0, -0.4, 1.2, 2.8]:
		k.call("bx", "ld.iron", pos + Vector3(0, 1.24, bz), Vector3(1.04, 0.74, 0.12), false)
	k.call("bx", "ld.pine", pos + Vector3(0, 1.24, 4.10), Vector3(0.32, 0.10, 1.85), true)
	k.call("cyl", "ld.brass", pos + Vector3(0.56, 1.24, -1.6), 0.18, 0.08, 10, false)
	# Soft translucent billowing steam plume rising clearly out of the cedar steam-box end & brass valve!
	var puffs := Node3D.new()
	puffs.position = pos + Vector3(0.0, 1.85, 2.2)
	z.add_child(puffs)
	for pi in 6:
		var sp := MeshInstance3D.new()
		var sm := SphereMesh.new(); sm.radius = 0.34 + float(pi) * 0.13; sm.height = sm.radius * 1.45; sm.radial_segments = 12; sm.rings = 6
		sp.mesh = sm; sp.material_override = m_steam; sp.layers = lmask
		sp.position = Vector3(sin(float(pi) * 1.1) * 0.30, float(pi) * 0.36, 1.4 - float(pi) * 0.25)
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		puffs.add_child(sp)
	return {"puffs": puffs}


## Tall Twin-Pan Brass Customs Bullion & Opal Assay Balance (Zone III)!
static func assay_balance(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Node3D:
	var mats: RefCounted = z.get("mats")
	var m_brass: Material = mats.call("mat", "ld.brass")
	var m_gilt: Material = mats.call("mat", "ld.gilt")
	var m_opal: Material = mats.call("mat", "ld.opal")
	# Carved cedar assay counter
	k.call("bx", "ld.teak",   pos + Vector3(0, 0.48, 0), Vector3(2.80, 0.96, 1.10), true)
	k.call("bx", "ld.lime.d", pos + Vector3(0, 0.98, 0), Vector3(2.90, 0.08, 1.20), false)
	var rig := Node3D.new()
	rig.position = pos
	z.add_child(rig)
	if MeshyProp.place(rig, "res://data/landing_dockyards/props/ld_assay_bullion_balance.glb", Vector3(0.0, 1.02, 0.0), 0.0, 1.05, lmask, {"max_span": 1.55}) == null:
		# Central vertical brass pillar & balance beam
		_mi_cyl(rig, mats.call("mat", "ld.bronze.d"), Vector3(0, 1.06, 0), 0.22, 0.24, 0.12, lmask, Vector3.ZERO, 12, false)
		_mi_cyl(rig, m_brass, Vector3(0, 1.54, 0), 0.045, 0.052, 0.94, lmask, Vector3.ZERO, 10, false)
		_mi_box(rig, m_brass, Vector3(0, 1.94, 0), Vector3(1.22, 0.055, 0.055), lmask)
		for sx: float in [-0.54, 0.54]:
			_mi_cyl(rig, m_brass, Vector3(sx, 1.62, 0), 0.012, 0.012, 0.62, lmask, Vector3.ZERO, 6, false)
			_mi_cyl(rig, m_gilt,  Vector3(sx, 1.29, 0), 0.24, 0.15, 0.07, lmask, Vector3.ZERO, 12, false)
		# Gold qud bars on left pan, glowing Lightwall opals on right pan!
		_mi_box(rig, m_gilt, Vector3(-0.54, 1.36, 0), Vector3(0.22, 0.08, 0.12), lmask, Vector3.ZERO, false)
		_mi_box(rig, m_opal, Vector3( 0.54, 1.36, 0), Vector3(0.15, 0.13, 0.15), lmask, Vector3(0, 0.4, 0), false)
	return rig


## 44 m Hemp Rope-Walk Twisting Jack & Stretched Three-Strand Hawser Lines (Zone VIII)!
static func rope_walk_jack(k: RefCounted, z: Node3D, pos: Vector3, rope_len: float, lmask: int) -> Dictionary:
	var mats: RefCounted = z.get("mats")
	var m_oak: Material = mats.call("mat", "ld.oak")
	var m_iron: Material = mats.call("mat", "ld.iron")
	var m_rope: Material = mats.call("mat", "ld.rope")
	# Heavy timber anchor A-frame
	if MeshyProp.place(z, "res://data/landing_dockyards/props/ld_rope_walk_jack.glb", pos, PI * 0.5, 1.84, lmask, {"max_span": 1.68}) != null:
		k.call("sol_box", pos + Vector3(0.0, 0.92, 0.0), Vector3(0.75, 1.84, 1.65))
	else:
		for sz: float in [-0.62, 0.62]:
			k.call("bx", "ld.timbar", pos + Vector3(0, 0.92, sz), Vector3(0.24, 1.84, 0.24), true)
		k.call("bx", "ld.teak", pos + Vector3(0, 1.35, 0), Vector3(0.32, 0.90, 1.65), true)
	var crank := Node3D.new()
	crank.position = pos + Vector3(0.20, 1.35, 0)
	z.add_child(crank)
	_mi_cyl(crank, m_iron, Vector3(0, 0, 0), 0.34, 0.34, 0.10, lmask, Vector3(0, 0, PI * 0.5), 14)
	_mi_box(crank, m_oak,  Vector3(0.08, 0.24, 0), Vector3(0.08, 0.56, 0.08), lmask)
	# Three taut braided hemp hawser lines running East (+X) along the entire rope-walk!
	for sz: float in [-0.36, 0.0, 0.36]:
		_mi_cyl(z, m_rope, pos + Vector3(rope_len * 0.5 + 0.2, 1.35, sz), 0.036, 0.036, rope_len, lmask, Vector3(0, 0, PI * 0.5), 8, false)
	# Continuous solid timber rope-walk guide bench beneath the stretched hawsers (keeps walkways crisp & collision-clean!)
	k.call("bx", "ld.teak", pos + Vector3(rope_len * 0.5 + 0.2, 0.58, 0.0), Vector3(rope_len, 1.16, 0.88), true)
	# Support trestles spaced every 6.5 m down the 36 m rope-walk
	var n_t := int(rope_len / 6.5)
	for ti in range(1, n_t):
		var tx := pos.x + float(ti) * 6.5
		k.call("bx", "ld.oak",  Vector3(tx, 1.24, pos.z), Vector3(0.24, 0.14, 1.34), true)
	return {"crank": crank}


## Nautical Signal-Flag Hoist Mast with Live Switchable Colored Pennants (Zone I)!
static func flag_hoist_mast(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats: RefCounted = z.get("mats")
	k.call("cyl", "ld.basalt.d", pos + Vector3(0, 0.28, 0), 0.64, 0.56, 10, true)
	k.call("cyl", "ld.teak",     pos + Vector3(0, 4.90, 0), 0.14, 9.20, 10, true)
	k.call("cyl", "ld.gilt",     pos + Vector3(0, 9.64, 0), 0.18, 0.26, 10, false)
	# Horizontal yardarm (oriented BoxMesh — NOT cyl!)
	_mi_box(z, mats.call("mat", "ld.teak"), pos + Vector3(0, 7.60, 0), Vector3(0.12, 0.12, 3.20), lmask)
	var flag_mi := _mi_box(z, mats.call("mat", "ld.teal.flag"), pos + Vector3(1.15, 7.90, 0), Vector3(2.15, 0.96, 0.05), lmask, Vector3.ZERO, false)
	var pen_mi  := _mi_box(z, mats.call("mat", "ld.saffron"),   pos + Vector3(0.95, 6.70, 0), Vector3(1.65, 0.58, 0.05), lmask, Vector3.ZERO, false)
	return {"flag": flag_mi, "pennant": pen_mi}


## Sculpted Tropical Lake Qiblai Coconut / Date Palm (curved bark trunk, coconut cluster & 2-tier 14-frond arching crown!).
static func tropical_palm(k: RefCounted, z: Node3D, pos: Vector3, scale_k := 1.0, lmask := 1) -> void:
	var mats: RefCounted = z.get("mats")
	var m_bark: Material = mats.call("mat", "ld.bark")
	var m_leaf: Material = mats.call("mat", "ld.palm")
	var m_leaf_d: Material = mats.call("mat", "ld.palm.d")
	var m_leaf_b: Material = mats.call("mat", "ld.foliage.b")
	var trunk_prof: Array[Vector2] = [
		Vector2(0.32 * scale_k, 0.0), Vector2(0.24 * scale_k, 1.5 * scale_k),
		Vector2(0.20 * scale_k, 3.3 * scale_k), Vector2(0.17 * scale_k, 5.0 * scale_k),
		Vector2(0.26 * scale_k, 5.6 * scale_k),
	]
	k.call("lathe_at", "ld.bark", Vector2(pos.x, pos.z), trunk_prof, 10, pos.y)
	k.call("cyl", "ld.bark", pos + Vector3(0, 1.1 * scale_k, 0), 0.20 * scale_k, 2.2 * scale_k, 8, true)
	var crown := pos + Vector3(0, 5.50 * scale_k, 0)
	# Clustered coconuts nestled under the palm crown
	for ci in 5:
		var ca := float(ci) * TAU / 5.0
		var csp := MeshInstance3D.new()
		var csm := SphereMesh.new(); csm.radius = 0.16 * scale_k; csm.height = 0.28 * scale_k; csm.radial_segments = 8; csm.rings = 4
		csp.mesh = csm; csp.material_override = m_bark; csp.layers = lmask
		csp.position = crown + Vector3(cos(ca) * 0.28 * scale_k, -0.22 * scale_k, sin(ca) * 0.28 * scale_k)
		csp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(csp)
	# Lower sweeping 2-segment arching frond ring (8 wide segmented drooping emerald fronds)
	for fi in 8:
		var fa := float(fi) * TAU / 8.0 + 0.12
		var mat_f := m_leaf if fi % 2 == 0 else m_leaf_d
		var fr_n := Node3D.new()
		fr_n.position = crown
		fr_n.rotation.y = fa
		z.add_child(fr_n)
		_mi_box(fr_n, mat_f,  Vector3(0,  0.18 * scale_k, 0.92 * scale_k), Vector3(0.76 * scale_k, 0.07 * scale_k, 1.75 * scale_k), lmask, Vector3(0.18, 0, 0), false)
		_mi_box(fr_n, mat_f,  Vector3(0, -0.44 * scale_k, 2.38 * scale_k), Vector3(0.58 * scale_k, 0.06 * scale_k, 1.65 * scale_k), lmask, Vector3(0.64, 0, 0), false)
		_mi_box(fr_n, m_bark, Vector3(0,  0.22 * scale_k, 0.88 * scale_k), Vector3(0.08 * scale_k, 0.07 * scale_k, 1.65 * scale_k), lmask, Vector3(0.18, 0, 0), false)
	# Upper sunlit rising inner crown tier (6 lively young fronds)
	for ui in 6:
		var ua := float(ui) * TAU / 6.0 + 0.52
		var fr_u := Node3D.new()
		fr_u.position = crown + Vector3(0, 0.22 * scale_k, 0)
		fr_u.rotation.y = ua
		z.add_child(fr_u)
		_mi_box(fr_u, m_leaf_b, Vector3(0, 0.56 * scale_k, 0.78 * scale_k), Vector3(0.58 * scale_k, 0.07 * scale_k, 1.55 * scale_k), lmask, Vector3(-0.42, 0, 0), false)
		_mi_box(fr_u, m_leaf,   Vector3(0, 0.68 * scale_k, 1.88 * scale_k), Vector3(0.42 * scale_k, 0.06 * scale_k, 1.15 * scale_k), lmask, Vector3( 0.26, 0, 0), false)


## Zone-authentic non-shadow-casting hanging pendant fixtures ("brass" Customs/Taproom | "iron" Shipyard/Warehouse!).
static func hanging_lamp(z: Node3D, pos: Vector3, ceil_y: float, glow_mat := "ld.glow.fire", style := "brass") -> void:
	var mats: RefCounted = z.get("mats")
	var lmask := int(z.call("layers"))
	var root := Node3D.new()
	root.position = pos
	z.add_child(root)
	var rod_h := maxf(0.24, ceil_y - (pos.y + 0.34))
	var m_frame: Material = mats.call("mat", "ld.iron" if style == "iron" else "ld.bronze.d")
	var m_accent: Material = mats.call("mat", "ld.iron" if style == "iron" else "ld.gilt")
	var m_glow: Material = mats.call("mat", glow_mat)
	_mi_cyl(root, m_frame,  Vector3(0, 0.32 + rod_h * 0.5, 0), 0.022, 0.022, rod_h, lmask, Vector3.ZERO, 8, false)
	_mi_cyl(root, m_accent, Vector3(0, ceil_y - pos.y - 0.04, 0), 0.12, 0.14, 0.08, lmask, Vector3.ZERO, 10, false)
	_mi_cyl(root, m_frame,  Vector3(0, 0.24, 0), 0.08, 0.24, 0.14, lmask, Vector3.ZERO, 10, false)
	_mi_cyl(root, m_glow,   Vector3(0, 0.00, 0), 0.15, 0.13, 0.30, lmask, Vector3.ZERO, 12, false)
	for ri in 4:
		var ra := float(ri) * TAU * 0.25 + PI * 0.25
		_mi_cyl(root, m_frame, Vector3(cos(ra) * 0.17, 0, sin(ra) * 0.17), 0.015, 0.015, 0.36, lmask, Vector3.ZERO, 6, false)
	_mi_cyl(root, m_frame,  Vector3(0, -0.19, 0), 0.20, 0.14, 0.06, lmask, Vector3.ZERO, 10, false)


## Hourglass-worn Bronze Pier Mooring Bollard + Coiled Hemp Hawser!
static func pier_bollard(k: RefCounted, pos: Vector3) -> void:
	k.call("cyl", "ld.basalt.d", pos + Vector3(0, 0.08, 0), 0.44, 0.16, 10, true)
	k.call("cyl", "ld.verdigris",pos + Vector3(0, 0.44, 0), 0.22, 0.58, 12, true)
	k.call("cyl", "ld.bronze",   pos + Vector3(0, 0.78, 0), 0.30, 0.14, 12, false)
	k.call("cyl", "ld.rope",     pos + Vector3(0, 0.30, 0), 0.34, 0.24, 12, false)


## Pierhead Oil-Fed Lantern Post (vertical iron stanchion + warm oil glass dome)!
static func pier_lantern_post(k: RefCounted, pos: Vector3, glow_key := "ld.glow.fire") -> void:
	k.call("cyl", "ld.basalt.d", pos + Vector3(0, 0.24, 0), 0.36, 0.48, 10, true)
	k.call("cyl", "ld.iron",     pos + Vector3(0, 1.85, 0), 0.08, 2.80, 10, true)
	k.call("cyl", "ld.bronze.d", pos + Vector3(0, 3.26, 0), 0.24, 0.10, 10, false)
	k.call("cyl", glow_key,      pos + Vector3(0, 3.52, 0), 0.18, 0.42, 12, false)
	k.call("cyl", "ld.verdigris",pos + Vector3(0, 3.82, 0), 0.30, 0.16, 10, false)


## Bonded Cargo Stack (Timbar beams / Salt sacks / Saffron & Silk chests)!
static func cargo_stack(k: RefCounted, pos: Vector3, kind := "crates") -> void:
	if kind == "timber":
		for ly in 3:
			for bx_i in 4:
				k.call("bx", "ld.timbar" if (ly + bx_i) % 2 == 0 else "ld.teak",
					pos + Vector3((float(bx_i) - 1.5) * 0.44, 0.20 + float(ly) * 0.38, 0),
					Vector3(0.36, 0.34, 4.40), ly == 0)
	elif kind == "sacks":
		for sx: float in [-0.65, 0.0, 0.65]:
			for sz: float in [-0.45, 0.45]:
				k.call("cyl", "ld.sack", pos + Vector3(sx, 0.34, sz), 0.30, 0.68, 10, true)
		k.call("cyl", "ld.salt", pos + Vector3(-0.30, 0.96, 0.0), 0.28, 0.56, 10, false)
		k.call("cyl", "ld.sack", pos + Vector3( 0.32, 0.96, 0.0), 0.28, 0.56, 10, false)
	elif kind == "oil":
		for sx: float in [-0.75, 0.0, 0.75]:
			for sz: float in [-0.45, 0.45]:
				k.call("cyl", "ld.drum",  pos + Vector3(sx, 0.48, sz), 0.32, 0.96, 12, true)
				k.call("cyl", "ld.brass", pos + Vector3(sx, 0.97, sz), 0.06, 0.05, 8, false)
	else:
		k.call("bx", "ld.oak",     pos + Vector3(-0.55, 0.44, 0.0),  Vector3(1.05, 0.88, 0.92), true)
		k.call("bx", "ld.teak",    pos + Vector3( 0.55, 0.38, 0.06), Vector3(0.95, 0.76, 0.86), true)
		k.call("bx", "ld.saffron", pos + Vector3(-0.10, 1.18, 0.0),  Vector3(0.88, 0.56, 0.74), false)
		k.call("bx", "ld.indigo",  pos + Vector3( 0.45, 1.02, 0.05), Vector3(0.72, 0.48, 0.68), false)


## Carved Teak Waterfront Bench (facing "n", "s", "e", "w" — generous backrest clearance so seated NPCs never clip!).
static func wood_bench(k: RefCounted, pos: Vector3, length := 2.4, facing_dir := "n") -> void:
	var along_x := (facing_dir == "n" or facing_dir == "s")
	var back_sgn := 1.0 if (facing_dir == "n" or facing_dir == "w") else -1.0
	if along_x:
		for sx: float in [-length * 0.40, length * 0.40]:
			k.call("bx", "ld.timbar", pos + Vector3(sx, 0.23, 0), Vector3(0.18, 0.46, 0.64), true)
			k.call("bx", "ld.timbar", pos + Vector3(sx, 0.68, back_sgn * 0.33), Vector3(0.10, 0.42, 0.10), false)
		k.call("bx", "ld.teak",   pos + Vector3(0, 0.48, 0), Vector3(length, 0.08, 0.66), true)
		k.call("bx", "ld.carv.w", pos + Vector3(0, 0.88, back_sgn * 0.34), Vector3(length, 0.34, 0.07), false)
	else:
		for sz: float in [-length * 0.40, length * 0.40]:
			k.call("bx", "ld.timbar", pos + Vector3(0, 0.23, sz), Vector3(0.64, 0.46, 0.18), true)
			k.call("bx", "ld.timbar", pos + Vector3(back_sgn * 0.33, 0.68, sz), Vector3(0.10, 0.42, 0.10), false)
		k.call("bx", "ld.teak",   pos + Vector3(0, 0.48, 0), Vector3(0.66, 0.08, length), true)
		k.call("bx", "ld.carv.w", pos + Vector3(back_sgn * 0.34, 0.88, 0), Vector3(0.07, 0.34, length), false)


## Boatmen's Taproom Low Teak Table with Flanking Benches, Copper Tea Pot & Cups (Zone V)!
static func taproom_table(k: RefCounted, pos: Vector3) -> void:
	k.call("bx", "ld.timbar", pos + Vector3(-0.95, 0.36, 0), Vector3(0.16, 0.72, 0.90), true)
	k.call("bx", "ld.timbar", pos + Vector3( 0.95, 0.36, 0), Vector3(0.16, 0.72, 0.90), true)
	k.call("bx", "ld.teak",   pos + Vector3( 0.00, 0.76, 0), Vector3(2.40, 0.09, 1.06), true)
	k.call("cyl", "ld.copper",pos + Vector3(-0.35, 0.96, 0.0), 0.13, 0.28, 10, false)
	k.call("cyl", "ld.celadon",pos + Vector3( 0.25, 0.88, 0.18), 0.06, 0.14, 8, false)
	k.call("cyl", "ld.celadon",pos + Vector3( 0.55, 0.88,-0.16), 0.06, 0.14, 8, false)


## Harbourmaster's Lake Qiblai & Cataract Chart Table (Zone VIII)!
static func chart_table(k: RefCounted, pos: Vector3) -> void:
	for sx: float in [-1.15, 1.15]:
		for sz: float in [-0.65, 0.65]:
			k.call("bx", "ld.timbar", pos + Vector3(sx, 0.44, sz), Vector3(0.16, 0.88, 0.16), true)
	k.call("bx", "ld.teak",  pos + Vector3(0, 0.92, 0), Vector3(2.60, 0.10, 1.60), true)
	k.call("bx", "ld.parch", pos + Vector3(0, 0.99, 0), Vector3(2.05, 0.03, 1.20), false)
	k.call("bx", "ld.kashi", pos + Vector3(-0.25, 1.015, -0.05), Vector3(0.96, 0.015, 0.58), false)
	k.call("cyl", "ld.brass",pos + Vector3( 0.82, 1.06, 0.38), 0.09, 0.12, 10, false)
	k.call("cyl", "ld.gilt", pos + Vector3(-0.84, 1.04, -0.36), 0.07, 0.08, 10, false)

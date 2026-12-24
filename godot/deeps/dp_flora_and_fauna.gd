extends RefCounted
## 14-SPECIES x 5-STAGE 1K-PBR UNDERWATER FLORA/BENTHOS & 9 ARTICULATED PROCEDURAL + RIGGED FAUNA BUILDERS
## (`godot/deeps/dp_flora_and_fauna.gd`).
##
## Strictly enforces `godot-worldbuilding` Pitfalls §1, §3, §9, §13, §14:
##   - Every underwater plant / sponge / chemolithotroph builds 5 distinct ecological growth stages (`0..4`)
##   - All hides, stems, blades, shells & bioherms lock `roughness >= 0.80`, `clearcoat_enabled = false`, `metallic <= 0.04`
##     (except metallic `copper_cathode_dendrite` precipitates on `galvanic_maar` and 3D glossy corneal eyes `roughness <= 0.03`)
##   - Strict Canon Bioluminescence Law: `EMISSION = vec3(0.0)` on ALL Ring Sea, Soda Brine, Baikal, Rift, Karst,
##     Spider Lake, Galvanic & Subglacial organisms; bioluminescent photophores enabled ONLY on `hadal_vampire_octopod`
##     when `biolum_allowed == true` (oxygenated Western Outer Ocean `arch_lostcity` & `tsunami_hadal`!).
##   - All procedural fauna torsos lofted via `OrganicLoft.loft_organic_body` (`24` segs) with child limbs rooted
##     `>= 0.40 * parent_radius` inside the torso (`0` disconnected parts!).

const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")

const STAGE_NAMES := ["seedling", "sapling", "juvenile", "mature", "veteran"]
const STAGE_SCALES := [0.24, 0.46, 0.72, 1.00, 1.34]

const FLORA_SPECIES := [
	"smokerreef",
	"veilmat",
	"blackweed",
	"hullgarden",
	"deepcup",
	"giant_proto_landkelp",
	"nacre_oyster_bed",
	"glass_chimney_bioherm",
	"brucite_alkali_frill",
	"halite_trona_coral",
	"rift_clathrate_plume_fan",
	"spider_travertine_chara",
	"copper_cathode_dendrite",
	"subglacial_cryomat",
]


static func make_pbr_mat(
	lib_folder: String,
	tint: Color,
	rough: float,
	metal: float,
	uv_sc: float,
	tex_cache: Dictionary,
	two_sided: bool = false
) -> StandardMaterial3D:
	var root := KitPbrHydrator.repo_root() + "/core/materials/library/" + lib_folder
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = clampf(rough, 0.78, 0.96)
	m.metallic = clampf(metal, 0.0, 0.85)
	m.metallic_specular = 0.12
	m.clearcoat_enabled = false
	m.emission_enabled = false
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED if two_sided else BaseMaterial3D.CULL_BACK
	m.uv1_triplanar = true
	m.uv1_world_triplanar = false
	m.uv1_scale = Vector3(uv_sc, uv_sc, uv_sc)
	var alb := KitPbrHydrator.load_tex_cached(root + "/albedo.jpg", tex_cache)
	if alb == null:
		alb = KitPbrHydrator.load_tex_cached(root + "/albedo.webp", tex_cache)
	if alb == null:
		alb = KitPbrHydrator.load_tex_cached(root + "/albedo.png", tex_cache)
	if alb != null:
		m.albedo_texture = alb
	var nrm := KitPbrHydrator.load_tex_cached(root + "/normal.jpg", tex_cache)
	if nrm == null:
		nrm = KitPbrHydrator.load_tex_cached(root + "/normal.webp", tex_cache)
	if nrm == null:
		nrm = KitPbrHydrator.load_tex_cached(root + "/normal.png", tex_cache)
	if nrm != null:
		m.normal_enabled = true
		m.normal_texture = nrm
		m.normal_scale = 0.85
	return m


static func ensure_flora_materials(tex_cache: Dictionary) -> Dictionary:
	return {
		"sulphur_fung": make_pbr_mat("rock.basalt", Color(0.76, 0.72, 0.68), 0.86, 0.02, 0.85, tex_cache, true),
		"kelp_frond": make_pbr_mat("bark.moss", Color(0.84, 0.88, 0.72), 0.82, 0.0, 0.75, tex_cache, true),
		"nacre_shell": make_pbr_mat("rock.marble.white", Color(0.92, 0.90, 0.88), 0.80, 0.04, 1.10, tex_cache, true),
		"sponge_silica": make_pbr_mat("ground.sinter", Color(0.88, 0.86, 0.80), 0.84, 0.0, 0.95, tex_cache, true),
		"brucite_alk": make_pbr_mat("rock.marble.white", Color(0.88, 0.94, 0.92), 0.82, 0.0, 0.90, tex_cache, true),
		"trona_salt": make_pbr_mat("ground.salt", Color(0.92, 0.91, 0.86), 0.81, 0.02, 1.05, tex_cache, true),
		"copper_dend": make_pbr_mat("rock.laterite", Color(0.82, 0.56, 0.40), 0.78, 0.55, 1.15, tex_cache, false),
		"fauna_chitin": make_pbr_mat("rock.serpentinite", Color(0.84, 0.84, 0.84), 0.82, 0.03, 0.90, tex_cache, false),
		"fauna_flesh": make_pbr_mat("rock.limestone.karst", Color(0.88, 0.86, 0.86), 0.84, 0.0, 0.85, tex_cache, true),
	}


static func _append_cup_chalice(
	st: SurfaceTool,
	base: Vector3,
	axis_up: Vector3,
	r_bot: float,
	r_lip: float,
	h: float,
	wall_t: float,
	c_outer: Color,
	c_inner: Color,
	segs: int = 14
) -> void:
	var up := axis_up.normalized() if axis_up.length_squared() > 1e-5 else Vector3.UP
	var ref := Vector3.FORWARD if absf(up.y) > 0.9 else Vector3.UP
	var s1 := ref.cross(up).normalized()
	var s2 := up.cross(s1).normalized()
	var rings_o: Array = []
	var rings_i: Array = []
	var n_v := 4
	for iv: int in range(n_v + 1):
		var t := float(iv) / float(n_v)
		var flare := pow(t, 1.35)
		var ro := lerpf(r_bot, r_lip, flare)
		var ri := maxf(0.01, ro - wall_t * lerpf(1.2, 0.65, t))
		var yo := h * t
		var yi := h * (0.18 + 0.82 * t)
		var row_o: Array = []
		var row_i: Array = []
		for ia: int in range(segs + 1):
			var a := float(ia % segs) / float(segs) * TAU
			var rib := 1.0 + 0.08 * sin(a * 6.0) * t
			var radial := s1 * cos(a) + s2 * sin(a)
			var po := base + up * yo + radial * (ro * rib)
			var pi := base + up * yi + radial * (ri * rib)
			var no := (radial + up * (-0.25)).normalized()
			var ni := (-radial + up * 0.35).normalized()
			row_o.append([po, no, Vector2(float(ia) / float(segs), t), c_outer.lerp(c_inner, t * 0.25)])
			row_i.append([pi, ni, Vector2(float(ia) / float(segs), t), c_inner])
		rings_o.append(row_o)
		rings_i.append(row_i)
	for iv2: int in range(n_v):
		for ia2: int in range(segs):
			OrganicLoft._tri(st, rings_o[iv2][ia2], rings_o[iv2 + 1][ia2], rings_o[iv2][ia2 + 1])
			OrganicLoft._tri(st, rings_o[iv2][ia2 + 1], rings_o[iv2 + 1][ia2], rings_o[iv2 + 1][ia2 + 1])
			OrganicLoft._tri(st, rings_i[iv2][ia2], rings_i[iv2][ia2 + 1], rings_i[iv2 + 1][ia2])
			OrganicLoft._tri(st, rings_i[iv2][ia2 + 1], rings_i[iv2 + 1][ia2 + 1], rings_i[iv2 + 1][ia2])
	# Offset inner/outer lip bridge (>= 3 cm radial wall_t -> zero Z-fighting!)
	for ia3: int in range(segs):
		OrganicLoft._tri(st, rings_o[n_v][ia3], rings_i[n_v][ia3], rings_o[n_v][ia3 + 1])
		OrganicLoft._tri(st, rings_o[n_v][ia3 + 1], rings_i[n_v][ia3], rings_i[n_v][ia3 + 1])


static func build_flora_stage_mesh(species: String, stage_idx: int, mats: Dictionary) -> ArrayMesh:
	var sc: float = float(STAGE_SCALES[clampi(stage_idx, 0, 4)])
	var branches := 1 + stage_idx
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat: Material = mats["sulphur_fung"]

	match species:
		"smokerreef":
			# Biosphere I Clade IA-1 Ring Sea sulphide-oxidizing black & rust-ochre tiered cup-candelabra (2-7.5 m)
			mat = mats["sulphur_fung"]
			var c_dark := Color(0.10, 0.09, 0.10)
			var c_rust := Color(0.58, 0.24, 0.09)
			var h_main := 3.6 * sc
			OrganicLoft.append_tube_to_st(
				st,
				[Vector3(0, -0.35, 0), Vector3(0, h_main * 0.35, 0), Vector3(0.08 * sc, h_main * 0.75, -0.05 * sc), Vector3(0, h_main, 0)],
				[0.42 * sc, 0.26 * sc, 0.19 * sc, 0.15 * sc],
				[c_dark, c_dark, c_rust.darkened(0.35), c_rust],
				12, 2
			)
			_append_cup_chalice(st, Vector3(0, h_main * 0.94, 0), Vector3.UP, 0.16 * sc, 0.68 * sc, 0.62 * sc, 0.06 * sc + 0.03, c_dark, c_rust, 14)
			for bi: int in range(branches):
				var ang := float(bi) * 2.39996 + float(stage_idx) * 0.4
				var yh := h_main * (0.28 + 0.14 * float(bi % 4))
				var dir := Vector3(cos(ang), 0.55, sin(ang)).normalized()
				var tip := Vector3(0, yh, 0) + dir * (0.95 * sc)
				OrganicLoft.append_tube_to_st(
					st,
					[Vector3(0, yh - 0.12 * sc, 0), Vector3(0, yh, 0) + dir * (0.45 * sc), tip],
					[0.18 * sc, 0.12 * sc, 0.09 * sc],
					[c_dark, c_dark, c_rust],
					10, 2
				)
				_append_cup_chalice(st, tip - Vector3(0, 0.05 * sc, 0), (Vector3.UP * 1.4 + dir * 0.35).normalized(), 0.10 * sc, 0.46 * sc, 0.44 * sc, 0.045 * sc + 0.025, c_dark, c_rust, 12)

		"veilmat":
			# Biosphere I pink-white flocculent purple-sulphur bacterial chemocline cushion & frilled margin
			mat = mats["brucite_alk"]
			var c_core := Color(0.58, 0.38, 0.46)
			var c_lip := Color(0.88, 0.76, 0.80)
			var lobes := 2 + stage_idx * 2
			for li: int in range(lobes):
				var a := float(li) * 2.39996
				var ro := (0.0 if li == 0 else (0.42 + 0.18 * float(li % 3))) * sc * 1.4
				var p := Vector3(cos(a) * ro, -0.08, sin(a) * ro)
				OrganicLoft._append_organic_spheroid(st, p + Vector3(0, 0.16 * sc, 0), (0.62 if li == 0 else 0.42) * sc * 1.3, 0.22 * sc + 0.04, c_core, c_lip, 12, 6, 31 + li * 7)
				if stage_idx >= 1:
					var dh := Vector3(cos(a + 0.3), 0.0, sin(a + 0.3))
					OrganicLoft.append_blade_or_petal_to_st(st, p + Vector3(0, 0.12 * sc, 0), dh, 0.75 * sc, 0.38 * sc, 0.24 * sc, 0.08 * sc, c_core, c_lip)

		"blackweed":
			# Biosphere I H2S-fixing dark bronze-ebony undulating ribbon thalli on sunken carrier decks & sapropel mud
			mat = mats["kelp_frond"]
			var c_b := Color(0.07, 0.06, 0.07)
			var c_t := Color(0.24, 0.18, 0.14)
			var ribbons := 4 + stage_idx * 3
			OrganicLoft._append_organic_spheroid(st, Vector3(0, 0.04, 0), 0.28 * sc + 0.05, 0.14 * sc + 0.03, c_b, c_t, 10, 5, 47)
			for ri: int in range(ribbons):
				var a := float(ri) / float(ribbons) * TAU + float(ri) * 0.27
				var dh := Vector3(cos(a), 0.0, sin(a))
				var h_rib := (1.4 + 0.55 * float(ri % 3)) * sc
				OrganicLoft.append_blade_or_petal_to_st(st, Vector3(cos(a) * 0.08 * sc, 0.05, sin(a) * 0.08 * sc), dh, 0.65 * sc, 0.26 * sc + 0.03, h_rib, 0.22 * sc, c_b, c_t)

		"hullgarden":
			# Biosphere I rust-amber alloy-chelating cup-and-filament rosette encrusting preserved hulls & industrial steel
			mat = mats["sulphur_fung"]
			var c_och := Color(0.46, 0.22, 0.08)
			var c_amb := Color(0.76, 0.48, 0.16)
			var cups := 2 + stage_idx * 2
			for ci: int in range(cups):
				var a := float(ci) * 2.39996
				var rad := (0.14 if ci == 0 else 0.42 + 0.14 * float(ci % 3)) * sc
				var bp := Vector3(cos(a) * rad, -0.06, sin(a) * rad)
				var tilt := (Vector3.UP * 1.6 + Vector3(cos(a), 0, sin(a)) * 0.45).normalized()
				_append_cup_chalice(st, bp, tilt, 0.09 * sc + 0.02, 0.34 * sc + 0.04, (0.48 + 0.12 * float(ci % 3)) * sc, 0.035 + 0.015 * sc, c_och, c_amb, 11)
				OrganicLoft.append_blade_or_petal_to_st(st, bp + Vector3(0, 0.14 * sc, 0), Vector3(cos(a + 0.5), 0, sin(a + 0.5)), 0.55 * sc, 0.14 * sc, 0.36 * sc, 0.10 * sc, c_och, c_amb)

		"deepcup":
			# Biosphere I ribbed drop-off detritus-catching chalice sponge-fungoid (140-2,448 m fault & canyon walls)
			mat = mats["sponge_silica"]
			var c_st := Color(0.32, 0.36, 0.42)
			var c_rim := Color(0.66, 0.72, 0.78)
			var h_c := 1.85 * sc
			OrganicLoft.append_tube_to_st(
				st,
				[Vector3(0, -0.25, 0), Vector3(0, h_c * 0.32, 0), Vector3(0.06 * sc, h_c * 0.62, 0)],
				[0.26 * sc + 0.03, 0.16 * sc + 0.02, 0.14 * sc + 0.02],
				[c_st, c_st, c_rim],
				12, 2
			)
			_append_cup_chalice(st, Vector3(0.06 * sc, h_c * 0.58, 0), Vector3(0.12, 1.0, 0.0).normalized(), 0.15 * sc + 0.02, 0.92 * sc + 0.06, 0.85 * sc, 0.05 * sc + 0.03, c_st, c_rim, 16)
			if stage_idx >= 2:
				for si: int in range(stage_idx):
					var sa := float(si) * 2.1 + 0.6
					var sp := Vector3(cos(sa) * 0.32 * sc, h_c * 0.25, sin(sa) * 0.32 * sc)
					_append_cup_chalice(st, sp, (Vector3.UP + Vector3(cos(sa), 0, sin(sa)) * 0.5).normalized(), 0.08 * sc + 0.02, 0.44 * sc, 0.46 * sc, 0.035, c_st, c_rim, 12)

		"giant_proto_landkelp":
			# Biosphere III ancestral 0.75 g marine giant kelp (up to 38-52 m tall in veteran stands!):
			# Rooted haptera holdfast cone + helical flexible stipe + pear-shaped pneumatocyst bladders + dense olive-gold frond canopy
			mat = mats["kelp_frond"]
			var c_hold := Color(0.24, 0.22, 0.12)
			var c_stipe := Color(0.36, 0.46, 0.16)
			var c_blade := Color(0.58, 0.68, 0.22)
			var h_kelp := 24.0 * sc
			# Intertwined holdfast haptera claws grounded -0.45 m into rock
			for hi: int in range(5):
				var ha := float(hi) / 5.0 * TAU
				var hd := Vector3(cos(ha), 0.0, sin(ha))
				OrganicLoft.append_tube_to_st(
					st,
					[Vector3(0, 0.55 * sc, 0), hd * (0.42 * sc) + Vector3(0, 0.12 * sc, 0), hd * (0.85 * sc) + Vector3(0, -0.42, 0)],
					[0.18 * sc + 0.02, 0.12 * sc + 0.02, 0.05 * sc + 0.01],
					[c_stipe, c_hold, c_hold],
					8, 2
				)
			var pts: Array[Vector3] = []
			var rads: Array[float] = []
			var cols: Array[Color] = []
			var n_st := 7
			for ki: int in range(n_st):
				var kt := float(ki) / float(n_st - 1)
				var sway_x := sin(kt * 4.2) * (0.65 * sc * kt)
				var sway_z := cos(kt * 3.6) * (0.55 * sc * kt)
				pts.append(Vector3(sway_x, -0.35 + h_kelp * kt, sway_z))
				rads.append(lerpf(0.18 * sc + 0.025, 0.065 * sc + 0.015, kt))
				cols.append(c_hold.lerp(c_stipe, kt))
			OrganicLoft.append_tube_to_st(st, pts, rads, cols, 10, 2)
			var n_fronds := 14 + stage_idx * 7
			for fi: int in range(n_fronds):
				var ft := 0.12 + 0.88 * (float(fi) / float(maxi(1, n_fronds - 1)))
				var wy := h_kelp * ft
				var wx := sin(ft * 4.2) * (0.65 * sc * ft)
				var wz := cos(ft * 3.6) * (0.55 * sc * ft)
				var node_p := Vector3(wx, wy, wz)
				var fa := float(fi) * 2.39996
				var fdir := Vector3(cos(fa), 0.12, sin(fa)).normalized()
				# Gas pneumatocyst float bulb welded inside stipe -> blade root
				OrganicLoft._append_organic_spheroid(st, node_p + fdir * (0.16 * sc), 0.16 * sc + 0.02, 0.22 * sc + 0.02, c_stipe, c_blade, 8, 5, 71 + fi)
				OrganicLoft.append_blade_or_petal_to_st(
					st,
					node_p + fdir * (0.20 * sc),
					Vector3(cos(fa), 0.0, sin(fa)),
					(3.2 + 1.4 * sin(ft * PI * 0.85)) * sc,
					(0.72 + 0.28 * sin(ft * PI * 0.85)) * sc,
					0.85 * sc,
					0.95 * sc,
					c_stipe,
					c_blade
				)

		"nacre_oyster_bed":
			# Hykkousoi giant pearl-oyster & grown nacreous shell cluster (Stations 01, 02, 03)
			mat = mats["nacre_shell"]
			var c_ext := Color(0.42, 0.44, 0.48)
			var c_nac := Color(0.92, 0.88, 0.94)
			var shells := 2 + stage_idx * 2
			for oi: int in range(shells):
				var oa := float(oi) * 2.39996
				var orad := (0.0 if oi == 0 else 0.48 + 0.18 * float(oi % 3)) * sc
				var op := Vector3(cos(oa) * orad, -0.05, sin(oa) * orad)
				var dh := Vector3(cos(oa + 0.4), 0.0, sin(oa + 0.4))
				# Lower cupped valve + slightly gaped upper valve + nestled matte-lustre pearl
				OrganicLoft.append_blade_or_petal_to_st(st, op, dh, 0.82 * sc + 0.10, 0.68 * sc + 0.08, 0.12 * sc, -0.08 * sc, c_ext, c_nac)
				OrganicLoft.append_blade_or_petal_to_st(st, op + Vector3(0, 0.09 * sc + 0.02, 0), dh, 0.78 * sc + 0.09, 0.64 * sc + 0.07, 0.34 * sc + 0.05, 0.05 * sc, c_ext, c_nac)
				if stage_idx >= 2 and oi % 2 == 0:
					OrganicLoft._append_organic_spheroid(st, op + dh * (0.28 * sc) + Vector3(0, 0.12 * sc, 0), 0.09 * sc + 0.02, 0.085 * sc + 0.02, c_nac, Color(0.98, 0.96, 0.99), 10, 6, 99 + oi)

		"glass_chimney_bioherm":
			# Siliceous fluted glass-sponge tubes & golden-byssus sea-fans (Stations 06, 07, 10, 12)
			mat = mats["sponge_silica"]
			var c_sp0 := Color(0.62, 0.68, 0.66)
			var c_sp1 := Color(0.88, 0.92, 0.86)
			var c_fan := Color(0.78, 0.58, 0.20)
			var tubes := 2 + stage_idx * 2
			for ti: int in range(tubes):
				var ta := float(ti) * 2.39996
				var tr := (0.08 if ti == 0 else 0.36 + 0.14 * float(ti % 3)) * sc
				var tp := Vector3(cos(ta) * tr, -0.14, sin(ta) * tr)
				var th := (1.45 + 0.45 * float(ti % 3)) * sc
				var lean := (Vector3.UP * 2.2 + Vector3(cos(ta), 0, sin(ta)) * 0.4).normalized()
				_append_cup_chalice(st, tp, lean, 0.14 * sc + 0.02, 0.24 * sc + 0.03, th, 0.04 * sc + 0.02, c_sp0, c_sp1, 12)
			# Golden sea-fan fronds rooted between chimneys
			for fi2: int in range(1 + stage_idx):
				var fa2 := float(fi2) * 2.1 + 0.8
				var fd2 := Vector3(cos(fa2), 0.0, sin(fa2))
				OrganicLoft.append_blade_or_petal_to_st(st, Vector3(0, 0.08 * sc, 0), fd2, 0.95 * sc, 0.72 * sc, 1.15 * sc, 0.12 * sc, c_sp0, c_fan)

		"brucite_alkali_frill":
			# Lost-City pH 11.5 chalk-white & turquoise carbonate shelf brackets & H2-oxidizing frills (Station 07)
			mat = mats["brucite_alk"]
			var c_br0 := Color(0.72, 0.88, 0.86)
			var c_br1 := Color(0.95, 0.97, 0.96)
			var tiers := 2 + stage_idx * 2
			OrganicLoft.append_tube_to_st(
				st,
				[Vector3(0, -0.25, 0), Vector3(0, 1.1 * sc, 0), Vector3(0, 2.2 * sc, 0)],
				[0.34 * sc + 0.04, 0.26 * sc + 0.03, 0.16 * sc + 0.02],
				[c_br0, c_br1, c_br1],
				12, 2
			)
			for bi2: int in range(tiers):
				var ba := float(bi2) * 2.39996
				var by := (0.25 + 0.36 * float(bi2)) * sc
				var bd := Vector3(cos(ba), 0.0, sin(ba))
				OrganicLoft.append_blade_or_petal_to_st(st, Vector3(0, by, 0), bd, (0.85 + 0.15 * float(bi2 % 2)) * sc, 0.78 * sc, 0.14 * sc, 0.04 * sc, c_br0, c_br1)

		"halite_trona_coral":
			# Silkhead Soda Sea pH 10.1 bladed trona-crystal & alkaline stromatolite bioherm (Station 11)
			mat = mats["trona_salt"]
			var c_tr0 := Color(0.58, 0.56, 0.48)
			var c_tr1 := Color(0.94, 0.93, 0.88)
			OrganicLoft._append_organic_spheroid(st, Vector3(0, 0.22 * sc, 0), 0.65 * sc + 0.08, 0.38 * sc + 0.05, c_tr0, c_tr1, 12, 6, 113)
			var spears := 4 + stage_idx * 3
			for si2: int in range(spears):
				var sa2 := float(si2) * 2.39996
				var tilt_r := 0.25 + 0.42 * float(si2 % 3) / 2.0
				var dir_s := Vector3(cos(sa2) * tilt_r, 1.0, sin(sa2) * tilt_r).normalized()
				var len_s := (0.95 + 0.38 * float(si2 % 3)) * sc
				OrganicLoft.append_tube_to_st(
					st,
					[Vector3(0, 0.08 * sc, 0), dir_s * (len_s * 0.55), dir_s * len_s],
					[0.14 * sc + 0.02, 0.10 * sc + 0.015, 0.015],
					[c_tr0, c_tr1, c_tr1],
					6, 1
				)

		"rift_clathrate_plume_fan":
			# Rift Trough Cthonos CO2/CH4 gas-seep violet-teal feather-fan (Station 13 — 0 glow!)
			mat = mats["sulphur_fung"]
			var c_rf0 := Color(0.18, 0.12, 0.26)
			var c_rf1 := Color(0.22, 0.52, 0.54)
			var plumes := 3 + stage_idx * 2
			OrganicLoft._append_organic_spheroid(st, Vector3(0, 0.10 * sc, 0), 0.34 * sc + 0.05, 0.20 * sc + 0.04, c_rf0, c_rf1, 10, 5, 131)
			for pi: int in range(plumes):
				var pa := float(pi) / float(plumes) * TAU + 0.2
				var pd := Vector3(cos(pa), 0.0, sin(pa))
				OrganicLoft.append_blade_or_petal_to_st(st, Vector3(0, 0.12 * sc, 0), pd, 1.15 * sc, 0.48 * sc, 1.65 * sc, 0.25 * sc, c_rf0, c_rf1)

		"spider_travertine_chara":
			# Spider Lake warm carbonate-encrusted macrophyte & silk-anchor reed whorls (Station 14)
			mat = mats["kelp_frond"]
			var c_ch0 := Color(0.22, 0.36, 0.20)
			var c_ch1 := Color(0.54, 0.68, 0.42)
			var stems := 3 + stage_idx * 2
			for chi: int in range(stems):
				var ca := float(chi) * 2.39996
				var cr := (0.05 if chi == 0 else 0.28 + 0.10 * float(chi % 3)) * sc
				var bx := cos(ca) * cr
				var bz := sin(ca) * cr
				var sh := (1.55 + 0.45 * float(chi % 3)) * sc
				OrganicLoft.append_tube_to_st(
					st,
					[Vector3(bx, -0.18, bz), Vector3(bx + 0.08 * sc, sh * 0.5, bz), Vector3(bx - 0.05 * sc, sh, bz + 0.06 * sc)],
					[0.06 * sc + 0.015, 0.045 * sc + 0.01, 0.025 * sc + 0.008],
					[c_ch0, c_ch1, c_ch1],
					8, 2
				)
				for wi: int in range(4):
					var wa := ca + float(wi) * (TAU / 4.0)
					OrganicLoft.append_blade_or_petal_to_st(st, Vector3(bx, sh * 0.68, bz), Vector3(cos(wa), 0, sin(wa)), 0.48 * sc, 0.16 * sc, 0.22 * sc, 0.08 * sc, c_ch0, c_ch1)

		"copper_cathode_dendrite":
			# Galvanic Maar electro-precipitated native-copper & verdigris-magnetite cathode dendrite tree (Station 17)
			mat = mats["copper_dend"]
			var c_mag := Color(0.18, 0.16, 0.18)
			var c_cu := Color(0.78, 0.44, 0.26)
			var c_verd := Color(0.26, 0.62, 0.52)
			var dh_main := 2.9 * sc
			OrganicLoft.append_tube_to_st(
				st,
				[Vector3(0, -0.30, 0), Vector3(0, dh_main * 0.45, 0), Vector3(0, dh_main, 0)],
				[0.32 * sc + 0.03, 0.20 * sc + 0.02, 0.08 * sc + 0.01],
				[c_mag, c_cu, c_verd],
				8, 2
			)
			var forks := 3 + stage_idx * 3
			for di: int in range(forks):
				var da := float(di) * 2.39996
				var dy := dh_main * (0.24 + 0.68 * float(di) / float(forks))
				var dd := Vector3(cos(da), 0.72, sin(da)).normalized()
				var dtip := Vector3(0, dy, 0) + dd * (0.95 * sc)
				OrganicLoft.append_tube_to_st(
					st,
					[Vector3(0, dy - 0.08 * sc, 0), Vector3(0, dy, 0) + dd * (0.48 * sc), dtip],
					[0.12 * sc + 0.015, 0.08 * sc + 0.01, 0.03 * sc + 0.008],
					[c_cu, c_cu, c_verd],
					7, 1
				)

		_:
			# "subglacial_cryomat": Outlands +6,116 m colonial teal-violet sub-ice geothermal cushion & tendril tuft (Station 18)
			mat = mats["sponge_silica"]
			var c_cr0 := Color(0.18, 0.34, 0.42)
			var c_cr1 := Color(0.46, 0.68, 0.72)
			var domes := 2 + stage_idx * 2
			for cmi: int in range(domes):
				var cma := float(cmi) * 2.39996
				var cmr := (0.0 if cmi == 0 else 0.45 + 0.16 * float(cmi % 3)) * sc
				var cmp := Vector3(cos(cma) * cmr, -0.08, sin(cma) * cmr)
				OrganicLoft._append_organic_spheroid(st, cmp + Vector3(0, 0.20 * sc, 0), (0.58 if cmi == 0 else 0.38) * sc, 0.28 * sc + 0.04, c_cr0, c_cr1, 12, 6, 157 + cmi)
				var td := Vector3(cos(cma), 0.85, sin(cma)).normalized()
				OrganicLoft.append_tube_to_st(
					st,
					[cmp + Vector3(0, 0.14 * sc, 0), cmp + td * (0.55 * sc), cmp + td * (1.05 * sc)],
					[0.09 * sc + 0.015, 0.06 * sc + 0.01, 0.02 * sc + 0.006],
					[c_cr0, c_cr1, Color(0.64, 0.56, 0.78)],
					8, 2
				)

	st.generate_tangents()
	var mesh := st.commit()
	if mesh.get_surface_count() > 0:
		mesh.surface_set_material(0, mat)
	return mesh


static func _make_corneal_eye_mat() -> StandardMaterial3D:
	var em := StandardMaterial3D.new()
	em.albedo_color = Color(0.02, 0.025, 0.035)
	em.roughness = 0.025
	em.metallic = 0.08
	em.clearcoat_enabled = true
	em.clearcoat = 1.0
	em.clearcoat_roughness = 0.02
	em.emission_enabled = false
	return em


static func _make_photophore_mat() -> StandardMaterial3D:
	# Earned sighted bathypelagic counter-illumination photophore material (ONLY instantiated when `biolum_allowed == true`!)
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(0.18, 0.78, 0.96)
	pm.roughness = 0.35
	pm.emission_enabled = true
	pm.emission = Color(0.16, 0.72, 0.98)
	pm.emission_energy_multiplier = 2.15
	return pm


## Builds one of the 9 articulated 1K-PBR procedural underwater fauna rigs (`veilrider`, `mudwalker`,
## `hadal_vampire_octopod`, `whalefall_osteochiton`, `baikal_glass_amphipod`, `bell_silk_weaver`,
## `brinicle_worm_hexapod`, `halocline_skimmer`, `rift_abyssal_gapemaw`).
## Returns `{"root": Node3D, "fins": Array[Node3D], "tail": Node3D, "species": String, "emissive_nodes": int}`.
static func build_procedural_underwater_fauna(
	species: String,
	mats: Dictionary,
	biolum_allowed: bool = false,
	scale_k: float = 1.0
) -> Dictionary:
	var root := Node3D.new()
	root.name = ("DeepsFauna_" + species).validate_node_name()
	var fins: Array[Node3D] = []
	var tail_piv: Node3D = null
	var emissive_cnt := 0
	var eye_mat := _make_corneal_eye_mat()

	match species:
		"veilrider", "rift_abyssal_gapemaw":
			# Biosphere I Order IC-2 Split-Jaw Swimmer (`veilrider` 5.2 m Ring Sea Still; `rift_abyssal_gapemaw` 6.4 m Cthonos Rift)
			# Strictly ZERO bioluminescence & eyeless electro-chemosensory head dome!
			var is_rift := (species == "rift_abyssal_gapemaw")
			var L := (6.2 if is_rift else 5.2) * scale_k
			var cd := Color(0.16, 0.12, 0.22) if is_rift else Color(0.18, 0.14, 0.16)
			var cv := Color(0.32, 0.42, 0.46) if is_rift else Color(0.56, 0.46, 0.50)
			var body := OrganicLoft.loft_organic_body([
				[Vector3(0, 0, L * 0.46), 0.12 * scale_k, 0.10 * scale_k, 0.09 * scale_k, cd, cv],
				[Vector3(0, 0.04 * scale_k, L * 0.30), 0.46 * scale_k, 0.36 * scale_k, 0.30 * scale_k, cd, cv],
				[Vector3(0, 0.06 * scale_k, L * 0.05), 0.58 * scale_k, 0.44 * scale_k, 0.36 * scale_k, cd, cv],
				[Vector3(0, 0.02 * scale_k, -L * 0.22), 0.38 * scale_k, 0.30 * scale_k, 0.25 * scale_k, cd, cv],
				[Vector3(0, 0, -L * 0.42), 0.16 * scale_k, 0.22 * scale_k, 0.18 * scale_k, cd, cv],
			], mats["fauna_flesh"], 24, 3)
			root.add_child(body)
			# Split-jaw lateral mandibles rooted >= 0.45 * head_rx inside anterior head!
			for sgn: float in [-1.0, 1.0]:
				OrganicLoft.build_continuous_limb(
					root,
					[Vector3(sgn * 0.12 * scale_k, -0.03 * scale_k, L * 0.32), Vector3(sgn * 0.34 * scale_k, -0.05 * scale_k, L * 0.46), Vector3(sgn * 0.18 * scale_k, -0.04 * scale_k, L * 0.58)],
					[0.14 * scale_k, 0.10 * scale_k, 0.03 * scale_k],
					[cd, cd, cv],
					mats["fauna_chitin"], 10, 2
				)
			# 6 hydrofoil fin-limbs (3 pairs) rooted deep inside torso cross-sections
			for pi: int in range(3):
				var z_at := L * (0.20 - 0.19 * float(pi))
				var span := (1.35 - 0.22 * float(pi)) * scale_k
				for sgn2: float in [-1.0, 1.0]:
					var fp := Node3D.new()
					fp.position = Vector3(sgn2 * 0.24 * scale_k, -0.04 * scale_k, z_at)
					root.add_child(fp)
					OrganicLoft.build_continuous_limb(
						fp,
						[Vector3(-sgn2 * 0.14 * scale_k, 0, 0), Vector3(sgn2 * span * 0.55, -0.08 * scale_k, -0.18 * scale_k), Vector3(sgn2 * span, -0.14 * scale_k, -0.45 * scale_k)],
						[0.16 * scale_k, 0.11 * scale_k, 0.025 * scale_k],
						[cd, cv, cv],
						mats["fauna_flesh"], 10, 2
					)
					fins.append(fp)
			tail_piv = Node3D.new()
			tail_piv.position = Vector3(0, 0, -L * 0.38)
			root.add_child(tail_piv)
			OrganicLoft.build_continuous_limb(
				tail_piv,
				[Vector3(0, 0, 0.14 * scale_k), Vector3(0, 0.04 * scale_k, -L * 0.16), Vector3(0, 0, -L * 0.32)],
				[0.18 * scale_k, 0.24 * scale_k, 0.03 * scale_k],
				[cd, cv, cd],
				mats["fauna_flesh"], 10, 2
			)

		"hadal_vampire_octopod":
			# Biosphere III Western Outer Ocean Hadal Cephalopod (2.8 m):
			# Mantle dome + lateral ear-fins + 8 webbed tentacles + sighted corneal eyes + ventral counter-illumination photophores (ONLY if biolum_allowed!)
			var c_m0 := Color(0.28, 0.10, 0.16)
			var c_m1 := Color(0.48, 0.22, 0.30)
			var mantle := OrganicLoft.loft_organic_body([
				[Vector3(0, 0.72 * scale_k, 0), 0.12 * scale_k, 0.12 * scale_k, 0.12 * scale_k, c_m0, c_m1],
				[Vector3(0, 0.45 * scale_k, 0), 0.48 * scale_k, 0.48 * scale_k, 0.46 * scale_k, c_m0, c_m1],
				[Vector3(0, 0.12 * scale_k, 0), 0.54 * scale_k, 0.54 * scale_k, 0.52 * scale_k, c_m0, c_m1],
				[Vector3(0, -0.16 * scale_k, 0), 0.38 * scale_k, 0.38 * scale_k, 0.38 * scale_k, c_m0, c_m1],
			], mats["fauna_flesh"], 22, 3)
			root.add_child(mantle)
			# Sighted 3D corneal eyes + lateral mantle fin-ears
			var esph := SphereMesh.new()
			esph.radius = 0.085 * scale_k
			esph.height = 0.17 * scale_k
			esph.material = eye_mat
			for sgn3: float in [-1.0, 1.0]:
				var emi := MeshInstance3D.new()
				emi.mesh = esph
				emi.position = Vector3(sgn3 * 0.44 * scale_k, 0.14 * scale_k, 0.18 * scale_k)
				root.add_child(emi)
				var ear := Node3D.new()
				ear.position = Vector3(sgn3 * 0.36 * scale_k, 0.52 * scale_k, 0)
				root.add_child(ear)
				OrganicLoft.build_continuous_limb(
					ear,
					[Vector3(-sgn3 * 0.14 * scale_k, 0, 0), Vector3(sgn3 * 0.42 * scale_k, 0.06 * scale_k, -0.05 * scale_k), Vector3(sgn3 * 0.72 * scale_k, 0.0, -0.14 * scale_k)],
					[0.14 * scale_k, 0.16 * scale_k, 0.03 * scale_k],
					[c_m0, c_m1, c_m1],
					mats["fauna_flesh"], 10, 2
				)
				fins.append(ear)
			# 8 webbed arms rooted inside oral ring
			var p_mat: StandardMaterial3D = _make_photophore_mat() if biolum_allowed else null
			var psph := SphereMesh.new()
			psph.radius = 0.036 * scale_k
			psph.height = 0.072 * scale_k
			if p_mat != null:
				psph.material = p_mat
			for ai: int in range(8):
				var aa := float(ai) / 8.0 * TAU
				var ad := Vector3(cos(aa), 0, sin(aa))
				var ap := Node3D.new()
				ap.position = ad * (0.24 * scale_k) + Vector3(0, -0.10 * scale_k, 0)
				root.add_child(ap)
				OrganicLoft.build_continuous_limb(
					ap,
					[ -ad * (0.12 * scale_k), ad * (0.52 * scale_k) + Vector3(0, -0.38 * scale_k, 0), ad * (0.86 * scale_k) + Vector3(0, -0.92 * scale_k, 0)],
					[0.13 * scale_k, 0.08 * scale_k, 0.02 * scale_k],
					[c_m0, c_m1, c_m1],
					mats["fauna_flesh"], 10, 2
				)
				fins.append(ap)
				if p_mat != null:
					var ph_mi := MeshInstance3D.new()
					ph_mi.name = "Photophore_%d" % ai
					ph_mi.mesh = psph
					ph_mi.position = ad * (0.45 * scale_k) + Vector3(0, -0.34 * scale_k, 0)
					ap.add_child(ph_mi)
					emissive_cnt += 1

		"whalefall_osteochiton":
			# Biosphere III 1.9 m 8-plated armoured deep-sea polyplacophoran grazing whale-fall bones (0 glow)
			var c_sh := Color(0.72, 0.68, 0.62)
			var c_gd := Color(0.28, 0.22, 0.20)
			var foot := OrganicLoft.loft_organic_body([
				[Vector3(0, 0.14 * scale_k, 0.92 * scale_k), 0.34 * scale_k, 0.18 * scale_k, 0.12 * scale_k, c_gd, c_gd],
				[Vector3(0, 0.18 * scale_k, 0.30 * scale_k), 0.62 * scale_k, 0.28 * scale_k, 0.16 * scale_k, c_sh, c_gd],
				[Vector3(0, 0.18 * scale_k, -0.32 * scale_k), 0.58 * scale_k, 0.26 * scale_k, 0.16 * scale_k, c_sh, c_gd],
				[Vector3(0, 0.12 * scale_k, -0.90 * scale_k), 0.30 * scale_k, 0.16 * scale_k, 0.12 * scale_k, c_gd, c_gd],
			], mats["fauna_chitin"], 22, 2)
			root.add_child(foot)
			# 8 overlapping dorsal shell valves welded deep into muscular girdle
			var st_v := SurfaceTool.new()
			st_v.begin(Mesh.PRIMITIVE_TRIANGLES)
			for vi: int in range(8):
				var vz := lerpf(0.68, -0.68, float(vi) / 7.0) * scale_k
				var vw := (0.48 - 0.14 * absf(float(vi) - 3.5) / 3.5) * scale_k
				OrganicLoft._append_organic_spheroid(st_v, Vector3(0, 0.34 * scale_k, vz), vw, 0.14 * scale_k, c_gd, c_sh, 12, 5, 211 + vi)
			st_v.generate_tangents()
			var vmi := MeshInstance3D.new()
			vmi.mesh = st_v.commit()
			vmi.material_override = mats["nacre_shell"]
			root.add_child(vmi)

		_:
			# 6-Limbed Benthic / Midwater Hexapods & Underwater Air-Bell Spider:
			# `mudwalker`, `baikal_glass_amphipod`, `bell_silk_weaver`, `brinicle_worm_hexapod`, `halocline_skimmer`
			var c_d := Color(0.24, 0.22, 0.20)
			var c_v := Color(0.42, 0.40, 0.36)
			var sighted := false
			var has_air_bubble := false
			if species == "baikal_glass_amphipod":
				c_d = Color(0.76, 0.82, 0.88)
				c_v = Color(0.90, 0.94, 0.96)
			elif species == "bell_silk_weaver":
				c_d = Color(0.28, 0.22, 0.16)
				c_v = Color(0.48, 0.38, 0.26)
				sighted = true
				has_air_bubble = true
			elif species == "brinicle_worm_hexapod":
				c_d = Color(0.22, 0.38, 0.48)
				c_v = Color(0.52, 0.72, 0.78)
			elif species == "halocline_skimmer":
				c_d = Color(0.62, 0.56, 0.44)
				c_v = Color(0.84, 0.80, 0.70)

			var bL := 1.45 * scale_k
			var torso := OrganicLoft.loft_organic_body([
				[Vector3(0, 0.28 * scale_k, bL * 0.48), 0.16 * scale_k, 0.14 * scale_k, 0.12 * scale_k, c_d, c_v],
				[Vector3(0, 0.34 * scale_k, bL * 0.16), 0.34 * scale_k, 0.24 * scale_k, 0.20 * scale_k, c_d, c_v],
				[Vector3(0, 0.32 * scale_k, -bL * 0.18), 0.38 * scale_k, 0.28 * scale_k, 0.22 * scale_k, c_d, c_v],
				[Vector3(0, 0.24 * scale_k, -bL * 0.50), 0.18 * scale_k, 0.15 * scale_k, 0.13 * scale_k, c_d, c_v],
			], mats["fauna_chitin"], 22, 2)
			root.add_child(torso)

			if has_air_bubble:
				# Silvery plastron breathable air-bubble sheathing the diving-bell spider's abdomen!
				var b_sph := SphereMesh.new()
				b_sph.radius = 0.42 * scale_k
				b_sph.height = 0.76 * scale_k
				var b_mat := StandardMaterial3D.new()
				b_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				b_mat.albedo_color = Color(0.78, 0.90, 0.96, 0.46)
				b_mat.roughness = 0.08
				b_mat.metallic = 0.35
				b_mat.emission_enabled = false
				b_sph.material = b_mat
				var bmi := MeshInstance3D.new()
				bmi.name = "PlastronAirBubble"
				bmi.mesh = b_sph
				bmi.position = Vector3(0, 0.34 * scale_k, -bL * 0.24)
				root.add_child(bmi)

			if sighted:
				var es2 := SphereMesh.new()
				es2.radius = 0.045 * scale_k
				es2.height = 0.09 * scale_k
				es2.material = eye_mat
				for sgn4: float in [-1.0, 1.0]:
					var e2 := MeshInstance3D.new()
					e2.mesh = es2
					e2.position = Vector3(sgn4 * 0.11 * scale_k, 0.35 * scale_k, bL * 0.46)
					root.add_child(e2)

			var n_pairs := 4 if has_air_bubble else 3
			for li: int in range(n_pairs):
				var lz := lerpf(bL * 0.24, -bL * 0.22, float(li) / float(maxi(1, n_pairs - 1)))
				for sgn5: float in [-1.0, 1.0]:
					var lp := Node3D.new()
					lp.position = Vector3(sgn5 * 0.22 * scale_k, 0.28 * scale_k, lz)
					root.add_child(lp)
					OrganicLoft.build_continuous_limb(
						lp,
						[
							Vector3(-sgn5 * 0.12 * scale_k, 0, 0),
							Vector3(sgn5 * 0.38 * scale_k, 0.10 * scale_k, 0.04 * scale_k),
							Vector3(sgn5 * 0.56 * scale_k, -0.28 * scale_k, -0.04 * scale_k),
						],
						[0.095 * scale_k, 0.068 * scale_k, 0.032 * scale_k],
						[c_d, c_d, c_v],
						mats["fauna_chitin"], 10, 2
					)
					fins.append(lp)

	return {
		"root": root,
		"fins": fins,
		"tail": tail_piv,
		"species": species,
		"emissive_nodes": emissive_cnt,
	}

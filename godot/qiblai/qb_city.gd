extends RefCounted
## Qiblai — Holy Mandala City of the Decree, Citadel-Grade Sacred Precinct, Dense Nested-Squares
## Lay Mandala City (with Concentric Walled Rings, Cardinal Gate Towers, Hash-Varied Tight Blocks
## Wrapping 36 Enclosed Chahar-Bagh Gardens & Verdant Parks), Continuous Fortified Outer Wall,
## GPU-Instanced Lush Vale Flora, East Pilgrim Ghat Way & Qiblai Oilfield (`godot/qiblai/qb_city.gd`).
## Canonical `settlements/qiblai/PLAN.md` (`px 922, 1595`, `-1,900 m` Vale flat).

const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const Kit := preload("res://sanctum/sn_kit.gd")
const QbMats := preload("res://qiblai/qb_mats.gd")
const Parts := preload("res://qiblai/qb_parts.gd")
const QbPrecinct := preload("res://qiblai/qb_precinct.gd")
const QbFlora := preload("res://qiblai/qb_flora.gd")

const BASE_Y := -1900.0
const RIVER_Y := -1904.5

## Native prototype dimensions [w, d, h] from qiblai.glb.json & erewhon/xanadu.glb.json
const PROTO_DIMS := {
	"qb_row_rich":     [13.0, 16.0, 19.0],
	"qb_row_mid":      [9.0,  12.0, 15.0],
	"qb_row_poor":     [7.2,  10.0, 9.0],
	"qb_great_wheel":  [34.0, 28.0, 28.0],
	"qb_gate_market":  [44.0, 48.0, 11.0],
	"qb_hall_decree":  [42.0, 42.0, 26.0],
	"qb_chorten":      [12.0, 12.0, 12.0],
	"qb_wall":         [30.0, 14.0, 12.0],
	"qb_wall_corner":  [12.0, 12.0, 17.0],
	"qb_wall_gate":    [40.0, 16.0, 26.0],
	"xa_mod_rich":     [22.0, 22.0, 17.0],
	"xa_mod_middle":   [16.0, 16.0, 13.0],
	"xa_mod_poor":     [12.0, 12.0, 9.0],
	"xa_rich_a":       [26.0, 30.0, 19.0],
	"xa_rich_c":       [32.0, 18.0, 15.0],
	"xa_mid_a":        [14.0, 14.0, 14.0],
	"xa_mid_b":        [19.0, 19.0, 8.0],
	"xa_mid_c":        [19.0, 16.0, 17.0],
	"xa_poor_a":       [18.0, 16.0, 8.0],
	"xa_poor_b":       [20.0, 14.0, 10.5],
	"xa_poor_c":       [14.0, 13.0, 6.5],
	"xa_shops":        [22.0, 16.0, 9.0],
	"xa_teahouse":     [16.0, 16.0, 8.0],
	"xa_saffron_house":[14.0, 13.0, 8.0],
	"xa_granary":      [16.0, 16.0, 8.0],
	"xa_workshop":     [22.0, 18.0, 8.0],
	"xa_garden":       [42.0, 36.0, 9.0],
	"xa_rill_garden":  [28.0, 44.0, 9.0],
	"xa_parterre":     [8.0,  8.0,  5.0],
	"xa_wayside_shrine":[6.0, 6.0,  4.0],
	"xa_ghat":         [24.0, 16.0, 4.0],
	"xa_caravanserai": [54.0, 56.0, 17.0],
}

var placed_lots: Array = []
var precinct: RefCounted = null
var metrics := {"derricks": 0, "oil_seeps": 0, "prayer_wheels": 0, "interiors": 0, "props": 0}


func _add_pbr_box(parent: Node3D, body: StaticBody3D, nm: String, pos: Vector3, sz: Vector3, mat: Material, rot_z: float = 0.0, rot_x: float = 0.0, collide := true) -> void:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = Vector3(rot_x, 0.0, rot_z)
	parent.add_child(mi)
	if collide and body != null:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = sz
		cs.shape = bs
		cs.transform = Transform3D(Basis.from_euler(Vector3(rot_x, 0.0, rot_z)), pos)
		body.add_child(cs)


## Concentric cobbled ring streets, flagstone outer cardinal avenues, INNER LAY MANDALA RING WALL (±282 m)
## with 4 Cardinal Gate Towers & 4 Corner Bastions, East Ghat Way, and electrified outer street lamps!
## Leaves interior garden plots & park blocks as LUSH GREEN VALE TURF instead of a flat tan stone desert!
func _build_outer_mandala_streets_and_inner_wall(host: Node3D, parent: Node3D, pr_mats: QbMats, lights_out: Array) -> void:
	var root := Node3D.new()
	root.name = "OuterMandalaStreetsAndInnerWall"
	root.position = Vector3(0.0, BASE_Y, 0.0)
	parent.add_child(root)

	var k := Kit.new()

	# 1. Three Concentric Cobbled Outer Ring Streets (`half = 230, 282, 332`, width 9.6 m) + 8 Radial Cross-Streets!
	#    Interior blocks remain verdant lush Vale earth/turf overflowing with chahar-bagh gardens & MultiMesh trees!
	for rr: float in [230.0, 282.0, 332.0]:
		var hw := 4.8
		k.flat("qb.ave.floor", Parts.rect2(-rr - hw, -rr - hw, rr + hw, -rr + hw), 0.055, true)
		k.flat("qb.ave.floor", Parts.rect2(-rr - hw, rr - hw, rr + hw, rr + hw), 0.055, true)
		k.flat("qb.ave.floor", Parts.rect2(-rr - hw, -rr + hw, -rr + hw, rr - hw), 0.055, true)
		k.flat("qb.ave.floor", Parts.rect2(rr - hw, -rr + hw, rr + hw, rr - hw), 0.055, true)
	# Radial cobbled cross-lanes knitting the nested blocks (`x = ±108, ±198` and `z = ±108, ±198` between r = 226..336)!
	for u_ln: float in [-198.0, -108.0, 108.0, 198.0]:
		for sgn: float in [-1.0, 1.0]:
			var za := minf(sgn * 226.0, sgn * 336.0)
			var zb := maxf(sgn * 226.0, sgn * 336.0)
			k.flat("qb.ave.floor", Parts.rect2(u_ln - 3.2, za, u_ln + 3.2, zb), 0.048, true)
			k.flat("qb.ave.floor", Parts.rect2(za, u_ln - 3.2, zb, u_ln + 3.2), 0.048, true)

	# 2. CONCENTRIC INNER LAY RING WALL (`half = 272.0 m`, clear of all systemic venues & Ring Street 282!)
	#    Whitewashed maroon-banded Tibetan wall with 4 Cardinal Ring Gate Towers, 4 Corner Turrets & arched cross-lane wickets!
	var RW := 272.0
	var card_spokes := [4, 2, 0, 6]
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		var oid: String = str(QbMats.ORDERS[card_spokes[side_i]]["id"])
		k.push(k.at(Vector3.ZERO, yaw))
		# Wall segments along z = +RW, leaving openings cleanly at Cardinal Avenue (|x|<11) & cross-lanes (|x| near 108 & 198)!
		var wall_runs := [
			[-276.0, -203.0], [-193.0, -113.0], [-103.0, -11.5],
			[11.5, 103.0], [113.0, 193.0], [203.0, 276.0],
		]
		for wr: Array in wall_runs:
			var xa: float = wr[0]
			var xb: float = wr[1]
			k.bx("qb.ashlar", xa, -0.1, RW - 0.65, xb, 0.85, RW + 0.65, 0.02)
			k.bx("qb.wash", xa, 0.85, RW - 0.58, xb, 3.25, RW + 0.58, 0.02)
			k.bx("qb.band", xa, 2.65, RW - 0.64, xb, 3.12, RW + 0.64, 0.01)
			k.bx("qb.ashlar", xa, 3.25, RW - 0.70, xb, 3.50, RW + 0.70, 0.01)
			k.sol_box(xa, 0.0, RW - 0.62, xb, 3.50, RW + 0.62)
			# Periodic pilasters every ~24 m
			var u := xa + 12.0
			while u < xb - 8.0:
				k.bx("qb.ashlar", u - 0.45, -0.1, RW - 0.78, u + 0.45, 3.72, RW + 0.78, 0.02)
				u += 24.0
		# Arched cross-lane wicket towers at x = ±108 & ±198!
		for ux: float in [-198.0, -108.0, 108.0, 198.0]:
			for sx: float in [-1.0, 1.0]:
				k.bx("qb.ashlar", ux + sx * 4.4 - 0.8, -0.1, RW - 1.1, ux + sx * 4.4 + 0.8, 5.2, RW + 1.1, 0.02)
			k.bx("qb.wash", ux - 5.2, 4.4, RW - 1.0, ux + 5.2, 5.8, RW + 1.0, 0.02)
			k.bx("qb.band", ux - 5.3, 5.3, RW - 1.05, ux + 5.3, 5.75, RW + 1.05, 0.01)
			Parts.gilt_hip_roof(k, ux, 5.8, RW, 10.6, 2.4, 1.45, "qb.roof.tq" if absf(ux) > 150.0 else "qb.roof.gilt", 0.48)
		# Monumental Inner Lay Ring Cardinal Gate Tower at (0, +RW)!
		for sx: float in [-1.0, 1.0]:
			var tx := sx * 11.4
			Parts.battered_cube(k, "qb.ashlar", tx, -0.1, RW, 4.2, 2.0, 4.8, 0.025)
			var tt := Parts.battered_cube(k, "qb.wash", tx, 1.9, RW, 4.0, 6.0, 4.6, 0.025)
			var py := Parts.parapet_crown(k, tx, 7.9, RW, tt.x, tt.y, "qb.wash", "qb.band", true, 0.62)
			Parts.gilt_hip_roof(k, tx, py, RW, tt.x * 0.82, tt.y * 0.82, 1.85, "qb.roof.gilt", 0.52)
		Parts.parabolic_voussoir_arch(k, Vector3(0.0, 0.0, RW), 0.0, 9.2, 7.2, 3.2, oid, 0.2, 16)
		k.bx("qb.wash", -9.4, 7.2, RW - 1.65, 9.4, 9.2, RW + 1.65, 0.02)
		k.bx("qb.band", -9.6, 8.6, RW - 1.75, 9.6, 9.22, RW + 1.75, 0.01)
		var gtop := Parts.gilt_hip_roof(k, 0.0, 9.22, RW, 13.8, 3.8, 2.1, "qb.roof.gilt", 0.68)
		Parts.wheel_finial(k, Vector3(0.0, gtop, RW), 0.0, 0.88)

		# 3. Four Outer Flagstone Cardinal Avenues (r = 222..374 m, w = 18 m) with cut-stone carpet, MATTE Order strips & Electrified Lamps!
		k.flat("qb.kora.floor", Parts.rect2(-9.0, 222.0, 9.0, 374.0), 0.085, true)
		k.quad("qb.cut.stone", Vector3(-2.6, 0.095, 222.0), Vector3(2.6, 0.095, 222.0), Vector3(2.6, 0.095, 374.0), Vector3(-2.6, 0.095, 374.0), Vector3.UP)
		for sx: float in [-1.0, 1.0]:
			k.quad("mp." + oid, Vector3(sx * 2.9 - 0.28, 0.098, 222.0), Vector3(sx * 2.9 + 0.28, 0.098, 222.0), Vector3(sx * 2.9 + 0.28, 0.098, 374.0), Vector3(sx * 2.9 - 0.28, 0.098, 374.0), Vector3.UP)
		for rz: float in [242.0, 272.0, 304.0, 336.0]:
			for sx: float in [-1.0, 1.0]:
				Parts.electric_lamp_post(k, Vector3(sx * 7.8, 0.08, rz), 0.0 if sx < 0.0 else PI, 5.2, true)
		# Bustling colorful lay-quarter market awnings & wooden tea stalls along Ring Streets 230 & 282 (visible in shot 32!)
		var cloth_k := ["qb.rug.cr", "qb.rug.go", "qb.azure.cloth", "qb.jade.cloth"]
		for mk_i in range(4):
			var mk_u := -185.0 + float(mk_i) * 124.0
			if absf(mk_u) > 22.0:
				Parts.market_awning(k, Vector3(mk_u, 0.06, 236.2), PI, 4.6, 2.6, cloth_k[(side_i + mk_i) % 4])
				Parts.market_awning(k, Vector3(mk_u + 16.0, 0.06, 276.6), 0.0, 4.4, 2.5, cloth_k[(side_i + mk_i + 1) % 4])
		k.pop()

		# Corner Bastion Turret at (±RW, ±RW)
		var ca := yaw + PI * 0.25
		var cx := signf(sin(ca)) * RW
		var cz := signf(cos(ca)) * RW
		Parts.battered_cube(k, "qb.ashlar", cx, -0.1, cz, 6.8, 2.0, 6.8, 0.03)
		var ct := Parts.battered_cube(k, "qb.wash", cx, 1.9, cz, 6.4, 4.4, 6.4, 0.025)
		var cpy := Parts.parapet_crown(k, cx, 6.3, cz, ct.x, ct.y, "qb.wash", "qb.band", true, 0.60)
		Parts.gilt_hip_roof(k, cx, cpy, cz, 5.2, 5.2, 1.9, "qb.roof.gilt", 0.58)

		# Radiant Electrified Night Illumination across ALL Lay Quarters, Markets & Outer Rings (fixes dark outer city in `02`!)
		var b := Basis(Vector3.UP, yaw)
		var warm := Color(1.0, 0.76, 0.38)
		var amber := Color(1.0, 0.70, 0.32)
		Parts.add_light(root, lights_out, b * Vector3(0.0, 7.2, 252.0), warm, 0.0, 6.4, 44.0, false, 1.42)
		Parts.add_light(root, lights_out, b * Vector3(0.0, 8.6, 282.0), warm, 0.0, 6.8, 46.0, false, 1.40)
		Parts.add_light(root, lights_out, b * Vector3(0.0, 7.4, 324.0), warm, 0.0, 6.4, 46.0, false, 1.42)
		Parts.add_light(root, lights_out, b * Vector3(0.0, 9.5, 365.0), Color(1.0, 0.78, 0.42), 0.0, 7.8, 48.0, false, 1.38)
		for u_l: float in [-245.0, -145.0, -68.0, 68.0, 145.0, 245.0]:
			Parts.add_light(root, lights_out, b * Vector3(u_l, 7.2, 246.0), amber, 0.0, 5.8, 48.0, false, 1.44)
		for u_l2: float in [-295.0, -165.0, 165.0, 295.0]:
			Parts.add_light(root, lights_out, b * Vector3(u_l2, 7.8, 314.0), amber, 0.0, 6.0, 52.0, false, 1.44)
		# Warm golden night wash on outer corner watch bastions (`±362, ±362`) so the outer mandala silhouette shines in `02`!
		Parts.add_light(root, lights_out, b * Vector3(362.0, 16.0, 362.0), Color(1.0, 0.80, 0.44), 0.0, 7.2, 46.0, false, 1.42)

	# 4. Continuous Extramural Trade Roads Hugging Terrain Smoothly (ZERO floating pale rectangular hill spots or diamond strips in `01`/`31`!)
	# East Pilgrim Ghat Way -> Nahr ash-Shalalat River (warm cobbled road + stone kerbs + parallel turquoise mountain canal!)
	k.flat("qb.ave.floor", Parts.rect2(374.0, -5.6, 526.0, 5.6), 0.07, true)
	k.bx("qb.plinth", 374.0, 0.0, -6.1, 526.0, 0.26, -5.5, 0.01)
	k.bx("qb.plinth", 374.0, 0.0, 5.5, 526.0, 0.26, 6.1, 0.01)
	k.bx("qb.wet", 365.0, -0.05, 11.2, 530.0, 0.55, 14.8, 0.02)
	k.flat("qb.water.flow", Parts.rect2(365.5, 11.7, 529.5, 14.3), 0.42, true)
	# West Caravan Road + dark gravel industrial spur tracks linking the West Gate into the Qiblai Oilfield (NO stark concrete pad!)
	k.flat("qb.ave.floor", Parts.rect2(-590.0, -5.2, -374.0, 5.2), 0.06, true)
	for spur_x: float in [-460.0, -518.0, -576.0]:
		k.flat("qb.ave.floor", Parts.rect2(spur_x - 2.6, -102.0, spur_x + 2.6, 98.0), 0.05, true)
	for wx_l: float in [-410.0, -455.0, -505.0, -555.0]:
		Parts.electric_lamp_post(k, Vector3(wx_l, 0.06, 6.2), PI, 4.8, false)
	# Terrain-conforming vertex-sloped South & North Valley Trade Roads (terminating cleanly at a Wayside Chorten Terrace at r = 490 m!)
	for dir_s: float in [-1.0, 1.0]:
		for seg_r in range(11):
			var z0 := dir_s * (374.0 + float(seg_r) * 10.5)
			var z1 := dir_s * (374.0 + float(seg_r + 1) * 10.5)
			var w0 := lerpf(5.2, 3.2, float(seg_r) / 11.0)
			var w1 := lerpf(5.2, 3.2, float(seg_r + 1) / 11.0)
			var y0 := float(host.call("height_at", 0.0, z0)) - BASE_Y + 0.14
			var y1 := float(host.call("height_at", 0.0, z1)) - BASE_Y + 0.14
			if dir_s > 0.0:
				k.quad("qb.ave.floor", Vector3(-w0, y0, z0), Vector3(w0, y0, z0), Vector3(w1, y1, z1), Vector3(-w1, y1, z1), Vector3.UP)
			else:
				k.quad("qb.ave.floor", Vector3(-w1, y1, z1), Vector3(w1, y1, z1), Vector3(w0, y0, z0), Vector3(-w0, y0, z0), Vector3.UP)
		var ch_z := dir_s * 494.0
		var ch_y := float(host.call("height_at", 0.0, ch_z)) - BASE_Y
		Parts.chorten(k, Vector3(8.5 * dir_s, ch_y, ch_z), 0.92)
		Parts.chorten(k, Vector3(-8.5 * dir_s, ch_y, ch_z), 0.92)

	k.build(root, pr_mats, Parts.make_body(root, "OuterStreetCol"), 1)


func build(host: Node3D) -> void:
	var mats: Dictionary = XaPbrMaterials.get_palette()
	var town_root: Node3D = host.get("town_root")
	var interiors_root: Node3D = host.get("interiors_root")
	var flora_root: Node3D = host.get("flora_root")
	var static_body: StaticBody3D = host.get("static_body")

	# 1. Nahr ash-Shalalat River & Cataracts along east bank (x = 530..810 m)
	host.call("add_water_plane", "NahrAshShalalat", Vector3(670.0, RIVER_Y, 0.0), Vector2(280.0, 2400.0), Vector3(0.020, 0.078, 0.115), 0.04)

	# 2. Citadel-Grade Sacred Precinct
	var ibody := StaticBody3D.new()
	ibody.name = "QiblaiInteriorColliders"
	interiors_root.add_child(ibody)

	precinct = QbPrecinct.new()
	var pm: Dictionary = precinct.build(interiors_root, ibody)
	metrics["prayer_wheels"] = int(pm.get("prayer_wheels", 0))
	metrics["interiors"] = 10
	metrics["precinct"] = pm

	# 2b. Concentric Ring Streets, Inner Lay Ring Wall (±272 m), Valley Trade Roads, Canal & Radiant Outer Night Pools
	_build_outer_mandala_streets_and_inner_wall(host, interiors_root, precinct.mats, precinct.lights)
	precinct.update_time(0.0, 28.0, 10.4)

	# 3. Dense HTML-Qiblai Nested-Squares Lay Mandala City (`r = 228..365 m`) + Continuous Outer Wall
	#    + 36 Symmetrical Enclosed Chahar-Bagh Courtyard Gardens + Hash-Varied Non-Repeating Housing!
	var lots: Array = []
	var garden_lots: Array = []
	var placed_boxes: Array = []
	var kit_dirs := {
		"qiblai": "res://data/qiblai/kits",
		"xanadu": "res://data/erewhon/kits",
	}

	var keep_clear := [
		Vector3(-310.0, -32.0, 44.0),   # transshipment_caravanserai
		Vector3(60.0,   290.0, 38.0),   # magistrate_court
		Vector3(-290.0,  50.0, 34.0),   # mercenary_bourse
		Vector3(232.0,   42.0, 14.0),   # xg_prayer_wheel_lathe_rig
		Vector3(17.0,   338.0, 14.0),   # xg_spice_quern_rig
		Vector3(-234.0,  34.0, 14.0),   # tempest_archery_butts_and_target_wheel
		Vector3(-232.0, -228.0, 14.0),  # lily_opium_cake_press
	]

	var dims_of := func(key: String) -> Array:
		if PROTO_DIMS.has(key):
			return PROTO_DIMS[key] as Array
		return [14.0, 14.0, 10.0]

	var aabb_of := func(x: float, z: float, w: float, d: float, ry: float) -> Array:
		var c := absf(cos(ry))
		var s := absf(sin(ry))
		var hx := (w * c + d * s) * 0.5
		var hz := (w * s + d * c) * 0.5
		return [x - hx, z - hz, x + hx, z + hz]

	var try_add_lot := func(kit: String, key: String, v_idx: int, x: float, z: float, ry: float, margin := 1.2, check_clear := true) -> bool:
		var dm: Array = dims_of.call(key)
		var lw := float(dm[0])
		var ld := float(dm[1])
		var lh := float(dm[2])
		var ab: Array = aabb_of.call(x, z, lw, ld, ry)
		if check_clear:
			# Keep Sacred Precinct (±222), Cardinal Avenues (|x|<13 or |z|<13), Inner Ring Wall (282±5) & Outer Wall clear!
			if ab[0] < 222.0 and ab[2] > -222.0 and ab[1] < 222.0 and ab[3] > -222.0:
				return false
			if (ab[0] < 13.5 and ab[2] > -13.5) or (ab[1] < 13.5 and ab[3] > -13.5):
				return false
			if ab[0] < -354.0 or ab[2] > 354.0 or ab[1] < -354.0 or ab[3] > 354.0:
				return false
			# Keep Inner Ring Wall at x = ±272 & z = ±272 strictly clear of building intersections!
			if (ab[0] < 275.5 and ab[2] > 268.5 and ab[1] < 275.5 and ab[3] > -275.5) or (ab[0] < -268.5 and ab[2] > -275.5 and ab[1] < 275.5 and ab[3] > -275.5):
				return false
			if (ab[1] < 275.5 and ab[3] > 268.5 and ab[0] < 275.5 and ab[2] > -275.5) or (ab[1] < -268.5 and ab[3] > -275.5 and ab[0] < 275.5 and ab[2] > -275.5):
				return false
			for kc: Vector3 in keep_clear:
				var cx := clampf(kc.x, ab[0], ab[2])
				var cz := clampf(kc.y, ab[1], ab[3])
				if Vector2(cx - kc.x, cz - kc.y).length() < kc.z:
					return false
			for pb: Array in placed_boxes:
				if ab[0] < pb[2] + margin and ab[2] > pb[0] - margin and ab[1] < pb[3] + margin and ab[3] > pb[1] - margin:
					return false
		var hy := float(host.call("height_at", x, z)) - 0.1
		var rec := {
			"id": "qb.lot.%d" % lots.size(),
			"kit": kit, "key": key, "v": v_idx, "x": x, "y": hy, "z": z, "ry": ry, "w": lw, "d": ld, "h": lh,
		}
		lots.append(rec)
		if key in ["xa_garden", "xa_rill_garden"]:
			garden_lots.append(rec)
		if check_clear:
			placed_boxes.append(ab)
		return true

	# --- 3A. 36 SYMMETRICAL ENCLOSED CHAHAR-BAGH COURTYARD GARDENS & CORNER GARDEN ESTATES! ---
	# Exact 4-way nested-squares HTML Qiblai rhythm: lush tree-filled enclosed gardens nestled INSIDE both Lay Rings!
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			# Outer Corner Estate Chahar-Bagh Gardens (4 corners of the outer mandala!)
			try_add_lot.call("xanadu", "xa_garden", 0, sx * 316.0, sz * 316.0, atan2(-sx, -sz), 1.4, true)
			try_add_lot.call("xanadu", "xa_rill_garden", 0, sx * 248.0, sz * 318.0, 0.0 if sz < 0.0 else PI, 1.4, true)
			try_add_lot.call("xanadu", "xa_rill_garden", 0, sx * 318.0, sz * 248.0, -PI * 0.5 if sx > 0.0 else PI * 0.5, 1.4, true)
			# Inner Ring Corner Courtyard Gardens (nested cleanly inside the ±272 Inner Ring Wall corners!)
			try_add_lot.call("xanadu", "xa_garden", 0, sx * 248.0, sz * 248.0, atan2(-sx, -sz), 1.4, true)
			# Enclosed Chahar-Bagh Gardens woven symmetrically inside the Rich Ring (half = 248) & Middle Ring (half = 314)!
			try_add_lot.call("xanadu", "xa_garden", 0, sx * 150.0, sz * 248.0, 0.0 if sz < 0.0 else PI, 1.4, true)
			try_add_lot.call("xanadu", "xa_garden", 0, sx * 248.0, sz * 150.0, -PI * 0.5 if sx > 0.0 else PI * 0.5, 1.4, true)
			try_add_lot.call("xanadu", "xa_garden", 0, sx * 150.0, sz * 314.0, 0.0 if sz < 0.0 else PI, 1.4, true)
			try_add_lot.call("xanadu", "xa_garden", 0, sx * 314.0, sz * 150.0, -PI * 0.5 if sx > 0.0 else PI * 0.5, 1.4, true)
			try_add_lot.call("xanadu", "xa_rill_garden", 0, sx * 68.0, sz * 314.0, 0.0 if sz < 0.0 else PI, 1.4, true)

	# --- 3B. FOUR CARDINAL GATE MARKETS & GREAT WHEEL HOUSES ---
	for side_i in range(4):
		var a := float(side_i) * PI * 0.5
		var nrm := Vector2(sin(a), cos(a))
		var tan_v := Vector2(cos(a), -sin(a))
		for s: float in [-1.0, 1.0]:
			var mp := nrm * 326.0 + tan_v * (s * 40.0)
			try_add_lot.call("qiblai", "qb_gate_market", 0, mp.x, mp.y, a + (PI * 0.5 * -s), 1.4, true)
		for s: float in [-1.0, 1.0]:
			var wp := nrm * 254.0 + tan_v * (s * 84.0)
			try_add_lot.call("qiblai", "qb_great_wheel", 0, wp.x, wp.y, a + PI, 1.4, true)
		for rr_c: float in [232.0, 294.0]:
			for s: float in [-1.0, 1.0]:
				var cp := nrm * rr_c + tan_v * (s * 22.0)
				try_add_lot.call("qiblai", "qb_chorten", 0, cp.x, cp.y, a, 0.9, true)

	# --- 3C. DENSE PARTY-WALL NESTED BLOCKS (ZERO blank windowless boxes -> richly articulated Tibetan-Xanadui townhouses, teahouses & bazaars in `01`, `31`, `32`!) ---
	var ring_rows := [
		# Inner Rich Ring (inside Inner Ring Wall ±272): dense double-row frontage wrapping the enclosed courtyard gardens!
		{"half": 242.0, "face_in": true,  "u_max": 226.0, "pool": [
			["xanadu", "xa_saffron_house", 0], ["xanadu", "xa_teahouse", 0], ["xanadu", "xa_mod_rich", 2],
			["xanadu", "xa_shops", 0], ["xanadu", "xa_mod_rich", 0], ["xanadu", "xa_mid_b", 0],
			["xanadu", "xa_mod_middle", 0], ["xanadu", "xa_mod_rich", 1]]},
		{"half": 260.0, "face_in": false, "u_max": 226.0, "pool": [
			["xanadu", "xa_saffron_house", 0], ["xanadu", "xa_teahouse", 0], ["xanadu", "xa_mid_b", 0],
			["xanadu", "xa_shops", 0], ["xanadu", "xa_mod_middle", 0], ["xanadu", "xa_mod_rich", 3],
			["xanadu", "xa_poor_c", 0], ["xanadu", "xa_mod_rich", 1]]},
		# Middle Artisan & Merchant Ring (outside Inner Ring Wall ±272 -> Ring Street 332): tightly woven 3-row blocks!
		{"half": 292.0, "face_in": true,  "u_max": 286.0, "pool": [
			["xanadu", "xa_saffron_house", 0], ["xanadu", "xa_teahouse", 0], ["xanadu", "xa_shops", 0],
			["xanadu", "xa_mod_middle", 0], ["xanadu", "xa_poor_c", 0], ["xanadu", "xa_poor_b", 0],
			["xanadu", "xa_mid_b", 0], ["xanadu", "xa_mod_poor", 0]]},
		{"half": 307.0, "face_in": false, "u_max": 298.0, "pool": [
			["xanadu", "xa_teahouse", 0], ["xanadu", "xa_saffron_house", 0], ["xanadu", "xa_poor_c", 0],
			["xanadu", "xa_shops", 0], ["xanadu", "xa_poor_b", 0], ["xanadu", "xa_mid_b", 0],
			["xanadu", "xa_mod_middle", 0], ["xanadu", "xa_mod_poor", 0]]},
		{"half": 322.0, "face_in": false, "u_max": 310.0, "pool": [
			["xanadu", "xa_poor_a", 0], ["xanadu", "xa_mod_poor", 1], ["xanadu", "xa_saffron_house", 0],
			["xanadu", "xa_mod_middle", 0], ["xanadu", "xa_mid_b", 0], ["xanadu", "xa_shops", 0],
			["xanadu", "xa_poor_c", 0],   ["xanadu", "xa_teahouse", 0], ["xanadu", "xa_poor_b", 0]]},
		# Outer Wall Quarters (Ring Street 332 <-> Outer Fortified Wall 365): dense terraced artisan quarters!
		{"half": 344.0, "face_in": true,  "u_max": 336.0, "pool": [
			["xanadu", "xa_mod_poor", 1], ["xanadu", "xa_mid_b", 0], ["xanadu", "xa_poor_c", 0],
			["xanadu", "xa_poor_a", 0], ["xanadu", "xa_saffron_house", 0], ["xanadu", "xa_mod_poor", 0],
			["xanadu", "xa_poor_b", 0], ["xanadu", "xa_teahouse", 0]]},
	]
	for ri in range(ring_rows.size()):
		var rr_d: Dictionary = ring_rows[ri]
		var half := float(rr_d["half"])
		var u_max := float(rr_d["u_max"])
		var face_in := bool(rr_d["face_in"])
		var pool: Array = rr_d["pool"] as Array
		for side_i in range(4):
			var a := float(side_i) * PI * 0.5
			var nrm := Vector2(sin(a), cos(a))
			var tan_v := Vector2(cos(a), -sin(a))
			var u := -u_max
			var slot_i := 0
			var last_key := ""
			while u <= u_max + 0.1:
				# Leave clean clear passages at Cardinal Avenue (|u|<20) and cross-streets (|u| near 108 & 198)!
				if absf(u) >= 20.5 and absf(absf(u) - 108.0) >= 6.5 and absf(absf(u) - 198.0) >= 6.5:
					var h_idx := int(abs(ri * 37 + side_i * 53 + slot_i * 19 + int(u * 0.3))) % pool.size()
					var pick: Array = pool[h_idx] as Array
					if str(pick[1]) == last_key:
						pick = pool[(h_idx + 1) % pool.size()] as Array
					var kit := str(pick[0])
					var key := str(pick[1])
					var v_idx := int(pick[2])
					# Cycle through 6 genuinely distinct modular Xanadu architectural variants (kills identical white-cube clones in `01`, `31`, `32`!)
					if key in ["xa_mod_rich", "xa_mod_middle", "xa_mod_poor"]:
						v_idx = int(abs(ri * 11 + side_i * 7 + slot_i * 5)) % 6
					var dm: Array = dims_of.call(key)
					var w_lot := float(dm[0])
					var p2 := nrm * half + tan_v * u
					var ry := (a + PI) if face_in else a
					if try_add_lot.call(kit, key, v_idx, p2.x, p2.y, ry, 0.35, true):
						last_key = key
						u += w_lot + 0.55
					elif last_key != "xa_saffron_house" and try_add_lot.call("xanadu", "xa_saffron_house", 0, p2.x, p2.y, ry, 0.30, true):
						last_key = "xa_saffron_house"
						u += 14.5
					elif last_key != "xa_poor_c" and try_add_lot.call("xanadu", "xa_poor_c", 0, p2.x, p2.y, ry, 0.30, true):
						last_key = "xa_poor_c"
						u += 14.5
					elif last_key != "xa_mod_poor" and try_add_lot.call("xanadu", "xa_mod_poor", int(abs(slot_i * 3 + side_i)) % 6, p2.x, p2.y, ry, 0.30, true):
						last_key = "xa_mod_poor"
						u += 12.5
					elif last_key != "qb_row_poor" and try_add_lot.call("qiblai", "qb_row_poor", 0, p2.x, p2.y, ry, 0.25, true):
						last_key = "qb_row_poor"
						u += 7.8
					else:
						u += 8.2
					slot_i += 1
				else:
					u += 9.0

	# --- 3D. CONTINUOUS GAP-FREE FORTIFIED OUTER MANDALA WALL (`half = 365 m`) ---
	var wall_r := 365.0
	for s in range(4):
		var a := float(s) * PI * 0.5
		var nrm := Vector2(sin(a), cos(a))
		var tan_v := Vector2(cos(a), -sin(a))
		try_add_lot.call("qiblai", "qb_wall_gate", 0, nrm.x * wall_r, nrm.y * wall_r, a + PI, 0.0, false)
		for sgn: float in [-1.0, 1.0]:
			var u := 35.0
			while u <= 346.0:
				var wp := nrm * wall_r + tan_v * (sgn * u)
				try_add_lot.call("qiblai", "qb_wall", 0, wp.x, wp.y, a, 0.0, false)
				u += 29.5
			var ct := nrm * wall_r + tan_v * (sgn * 180.0)
			try_add_lot.call("qiblai", "qb_wall_corner", 0, ct.x, ct.y, a, 0.0, false)
		var ca := a + PI * 0.25
		try_add_lot.call("qiblai", "qb_wall_corner", 0, sin(ca) * wall_r * 1.4142, cos(ca) * wall_r * 1.4142, a, 0.0, false)

	# --- 3E. EAST PILGRIM GHAT WAY & NAHR ASH-SHALALAT RIVERFRONT GHATS ---
	for gi in range(4):
		var gx := 406.0 + float(gi) * 32.0
		var gz := 14.0 if gi % 2 == 0 else -14.0
		var gry := PI if gz > 0.0 else 0.0
		if gi % 2 == 0:
			try_add_lot.call("qiblai", "qb_chorten", 0, gx, gz, gry, 0.0, false)
		else:
			try_add_lot.call("xanadu", "xa_wayside_shrine", 0, gx, gz, gry, 0.0, false)
	try_add_lot.call("xanadu", "xa_ghat", 0, 526.0, 0.0, PI * 0.5, 0.0, false)

	# --- 3F. SYSTEMIC VENUES (Strict exact placement & > 10 m clearance verified by `qiblai_test.gd`!) ---
	try_add_lot.call("xanadu", "xa_caravanserai", 0, -310.0, -32.0, PI * 0.5, 0.0, false)
	lots[lots.size() - 1]["venue"] = "transshipment_caravanserai"
	lots[lots.size() - 1]["w"] = 28.0
	lots[lots.size() - 1]["d"] = 22.0
	lots[lots.size() - 1]["h"] = 9.0

	var venue_lots: Array = []
	var add_venue := func(venue: String, kit: String, key: String, x: float, z: float, ry: float, w: float, d: float, h: float) -> void:
		var hy := float(host.call("height_at", x, z)) - 0.1
		venue_lots.append({
			"id": "qb.venue.%s" % venue,
			"venue": venue,
			"kit": kit, "key": key, "v": 0, "x": x, "y": hy, "z": z, "ry": ry, "w": w, "d": d, "h": h,
		})
	add_venue.call("magistrate_court", "qiblai", "qb_court_house", 60.0, 290.0, -PI * 0.5, 26.0, 30.0, 17.0)
	add_venue.call("mercenary_bourse", "highlands-rustic", "hl_rus_mercenary_bourse", -290.0, 50.0, PI, 19.0, 16.0, 23.0)

	host.call("place_multidir_kit_lots", kit_dirs, lots, "QiblaiMandala")
	host.call("place_multidir_kit_lots", {"qiblai": "res://data/kits", "highlands-rustic": "res://data/kits"}, venue_lots, "QiblaiVenues")

	# Register our bespoke Saffron History Monks Monastery (Order of Longsong, HM-03) at (+116, -116)
	var saf_x := 116.0
	var saf_z := -116.0
	var saf_lot := {
		"id": "qb.monastery.saffron",
		"venue": "order_chapterhouse",
		"kit": "qiblai", "key": "qb_monastery", "v": 0,
		"x": saf_x, "y": float(host.call("height_at", saf_x, saf_z)) - 0.1, "z": saf_z,
		"ry": atan2(-saf_x, -saf_z),
		"w": 52.0, "d": 52.0, "h": 14.0,
	}
	placed_lots = lots + venue_lots + [saf_lot]

	# 3G. Batched Lay-Quarter Architectural Life: Upgrade ALL native kit glass windows to varied night-lit `qb.win`
	#     + lively timber-and-cloth merchant bazaar awnings & low courtyard walls across the Lay Rings (`02`, `16`, `24`, `30`, `32`)!
	_build_lay_quarter_life_and_windows(town_root, interiors_root, precinct.mats, lots)

	# 3H. GPU-Instanced MultiMesh Lush Vale of Xanadu Flora & Mountain Cliff Outcrops!
	var flora_res: Dictionary = QbFlora.build_all(host, flora_root, precinct.mats, QbPrecinct.Y_PRECINCT, garden_lots, placed_boxes)
	(host.get("stats") as Dictionary)["trees"] = int(flora_res.get("trees", 0))

	# 4. Qiblai Oilfield Industrial Guild Quarter outside West Gate (ZERO stark concrete pads — dark earth tracks, derricks, brick stills, cooperage sheds & barrel stacks!)
	var oil_root := Node3D.new()
	oil_root.name = "QiblaiOilfield"
	town_root.add_child(oil_root)
	var m_beam := mats["raw_beam"] as Material
	var m_slate := mats["slate_wall"] as Material
	var m_bronze := mats["bronze_trim"] as Material
	var m_sand := mats["sandstone_ashlar"] as Material
	var oy := float(host.call("height_at", -500.0, 0.0))
	# Organic multi-pad earthwork aprons, compacted dirt haul tracks from West Gate & low timber-post perimeter fencing (kills monolithic stark brown rectangle in `01`/`31`!)
	var m_soil := precinct.mats.mat("qb.soil") as Material
	var m_roof_sl := precinct.mats.mat("qb.roof.slate") as Material
	_add_pbr_box(oil_root, static_body, "OilHaulRoadMain", Vector3(-470.0, oy - 0.14, 0.0), Vector3(196.0, 0.34, 14.0), m_soil)
	_add_pbr_box(oil_root, static_body, "OilHaulRoadCross1", Vector3(-448.0, oy - 0.14, 0.0), Vector3(11.0, 0.34, 174.0), m_soil)
	_add_pbr_box(oil_root, static_body, "OilHaulRoadCross2", Vector3(-522.0, oy - 0.14, 0.0), Vector3(11.0, 0.34, 168.0), m_soil)
	for fz_o: float in [-106.0, 106.0]:
		for fx_o: float in [-418.0, -458.0, -498.0, -538.0, -578.0]:
			var fy_f := float(host.call("height_at", fx_o, fz_o))
			_add_pbr_box(oil_root, static_body, "OilFencePost_%.0f_%.0f" % [fx_o, fz_o], Vector3(fx_o, fy_f + 1.0, fz_o), Vector3(0.45, 2.0, 0.45), m_beam)
			if fx_o > -570.0:
				_add_pbr_box(oil_root, static_body, "OilFenceRail_%.0f_%.0f" % [fx_o, fz_o], Vector3(fx_o - 20.0, fy_f + 1.35, fz_o), Vector3(40.0, 0.24, 0.22), m_beam)
	for sh_spec: Array in [[-428.0, -24.0, 24.0, 13.0], [-428.0, 24.0, 24.0, 13.0], [-490.0, 48.0, 22.0, 12.0], [-544.0, -44.0, 22.0, 12.0], [-544.0, 36.0, 20.0, 11.0], [-490.0, -56.0, 20.0, 11.0]]:
		var sx_o := float(sh_spec[0])
		var sz_o := float(sh_spec[1])
		var sw_o := float(sh_spec[2])
		var sd_o := float(sh_spec[3])
		var sy_o := float(host.call("height_at", sx_o, sz_o))
		_add_pbr_box(oil_root, static_body, "RefineryShed_%.0f_%.0f" % [sx_o, sz_o], Vector3(sx_o, sy_o + 2.8, sz_o), Vector3(sw_o, 5.6, sd_o), m_sand)
		_add_pbr_box(oil_root, static_body, "RefineryRoof_%.0f_%.0f" % [sx_o, sz_o], Vector3(sx_o, sy_o + 6.1, sz_o), Vector3(sw_o + 1.8, 1.4, sd_o + 1.8), m_roof_sl)
		_add_pbr_box(oil_root, static_body, "RefineryChimney_%.0f_%.0f" % [sx_o, sz_o], Vector3(sx_o - sw_o * 0.35, sy_o + 7.6, sz_o), Vector3(1.8, 7.8, 1.8), m_slate)
	for di in range(8):
		var dx := -448.0 - float(di % 4) * 44.0
		var dz := -82.0 + float(int(di / 4)) * 118.0 + float(di % 2) * 24.0
		var dy := float(host.call("height_at", dx, dz))
		_add_pbr_box(oil_root, static_body, "DerrickPad_%d" % di, Vector3(dx, dy - 0.3, dz), Vector3(9.6, 1.4, 9.6), m_slate)
		# Towering 22 m unmistakable cross-braced lattice oil derrick towers (`01`, `02`, `31`!)
		for sx: float in [-3.1, 3.1]:
			for sz: float in [-3.1, 3.1]:
				_add_pbr_box(oil_root, static_body, "DerrickLeg_%d" % di, Vector3(dx + sx * 0.58, dy + 11.0, dz + sz * 0.58),
					Vector3(0.46, 22.0, 0.46), m_beam, sx * 0.048, -sz * 0.048)
		for lvl_y: float in [5.0, 10.5, 16.0]:
			var lw := lerpf(5.2, 2.8, (lvl_y - 5.0) / 11.0)
			_add_pbr_box(oil_root, static_body, "DerrickBraceA_%d_%.0f" % [di, lvl_y], Vector3(dx, dy + lvl_y, dz + lw * 0.5), Vector3(lw, 0.34, 0.34), m_beam)
			_add_pbr_box(oil_root, static_body, "DerrickBraceB_%d_%.0f" % [di, lvl_y], Vector3(dx, dy + lvl_y, dz - lw * 0.5), Vector3(lw, 0.34, 0.34), m_beam)
			_add_pbr_box(oil_root, static_body, "DerrickBraceC_%d_%.0f" % [di, lvl_y], Vector3(dx + lw * 0.5, dy + lvl_y, dz), Vector3(0.34, 0.34, lw), m_beam)
			_add_pbr_box(oil_root, static_body, "DerrickBraceD_%d_%.0f" % [di, lvl_y], Vector3(dx - lw * 0.5, dy + lvl_y, dz), Vector3(0.34, 0.34, lw), m_beam)
		_add_pbr_box(oil_root, static_body, "DerrickCrown_%d" % di, Vector3(dx, dy + 22.0, dz), Vector3(3.4, 1.1, 3.4), m_bronze)
		_add_pbr_box(oil_root, static_body, "WalkingBeam_%d" % di, Vector3(dx + 2.4, dy + 5.6, dz), Vector3(7.6, 0.56, 0.58), m_beam, 0.14 if di % 2 == 0 else -0.14)
		metrics["derricks"] += 1
		if di < 4:
			host.call("add_water_plane", "OilSeep_%d" % di, Vector3(dx + 16.0, dy + 0.12, dz + 12.0), Vector2(14.0, 11.0), Vector3(0.012, 0.010, 0.008), 0.03)
			_add_pbr_box(oil_root, static_body, "PitchCistern_%d" % di, Vector3(dx - 11.0, dy + 0.9, dz + 10.0), Vector3(6.2, 2.2, 6.2), m_sand)
			metrics["oil_seeps"] += 1
	# Cylindrical Iron Oil Storage Tanks, Pipeline Runs & Burning Refinery Flare Stacks glowing visibly at night (`01`, `02`, `31`!)
	var k_oil := Kit.new()
	for ti_o in range(6):
		var tx_o := -446.0 - float(ti_o % 3) * 26.0
		var tz_o := -16.0 if ti_o < 3 else 16.0
		var ty_o := float(host.call("height_at", tx_o, tz_o))
		k_oil.prism("qb.iron", Parts.reg_poly(18, 6.2, 0.0, Vector2(tx_o, tz_o)), ty_o, ty_o + 6.4, {"smooth": true})
		k_oil.taper("qb.bronze", Parts.reg_poly(18, 6.4, 0.0, Vector2(tx_o, tz_o)), ty_o + 6.4, Parts.reg_poly(18, 0.4, 0.0, Vector2(tx_o, tz_o)), ty_o + 8.0, {"top": true})
		k_oil.bx("qb.iron", tx_o - 13.0, ty_o + 1.8, tz_o - 0.35, tx_o + 13.0, ty_o + 2.4, tz_o + 0.35, 0.01)
	for fl_z: float in [-74.0, 74.0]:
		var fy_o := float(host.call("height_at", -526.0, fl_z))
		k_oil.taper("qb.iron", Parts.reg_poly(12, 1.35, 0.0, Vector2(-526.0, fl_z)), fy_o, Parts.reg_poly(12, 0.58, 0.0, Vector2(-526.0, fl_z)), fy_o + 18.5, {"top": true})
		Parts.flame_plume(k_oil, Vector3(-526.0, fy_o + 18.5, fl_z), 2.8, 5.2, true)
		Parts.add_light(oil_root, precinct.lights, Vector3(-526.0, fy_o + 20.5, fl_z), Color(1.0, 0.52, 0.14), 0.0, 9.5, 65.0, false, 1.38, 0.15)
	# Visible cast-iron surface oil pipeline linking the refinery tank battery straight toward Qiblai's West Gate depot (`01`, `31`!)
	for pz_pipe: float in [-4.5, 4.5]:
		k_oil.bx("qb.iron", -518.0, oy + 1.1, pz_pipe - 0.32, -372.0, oy + 1.72, pz_pipe + 0.32, 0.02)
		for px_sup: float in [-500.0, -470.0, -440.0, -410.0, -382.0]:
			k_oil.bx("qb.ashlar", px_sup - 0.45, oy - 0.2, pz_pipe - 0.55, px_sup + 0.45, oy + 1.15, pz_pipe + 0.55, 0.01)
	# Mountain-Fed Elevated Stone Sacred Aqueduct Canal entering Qiblai from the North Himalayan Foothills (hydrological source for Lotus Pond & Chahar-Baghs in `01`, `31`!)
	var aq_x := 196.0
	k_oil.bx("qb.ashlar", aq_x - 2.6, BASE_Y - 0.6, -540.0, aq_x + 2.6, BASE_Y + 4.8, -214.0, 0.04)
	k_oil.bx("qb.wet", aq_x - 2.2, BASE_Y + 4.8, -540.0, aq_x - 1.65, BASE_Y + 5.75, -214.0, 0.02)
	k_oil.bx("qb.wet", aq_x + 1.65, BASE_Y + 4.8, -540.0, aq_x + 2.2, BASE_Y + 5.75, -214.0, 0.02)
	k_oil.flat("qb.water.flow", Parts.rect2(aq_x - 1.70, -540.0, aq_x + 1.70, -214.0), BASE_Y + 5.45, true)
	for aq_z: float in [-520.0, -480.0, -440.0, -400.0, -340.0, -300.0, -255.0]:
		k_oil.bx("qb.plinth", aq_x - 3.1, BASE_Y - 0.6, aq_z - 1.8, aq_x + 3.1, BASE_Y + 5.1, aq_z + 1.8, 0.03)
	# Internal Sacred Water Distribution Feeder Canal continuing cleanly from North Aqueduct entry along the East Precinct margin to the SE Lotus Water Garden (`01`, `31`!)
	k_oil.bx("qb.wet", 206.5, BASE_Y + 0.02, -216.0, 210.5, BASE_Y + 0.72, 178.0, 0.02)
	k_oil.flat("qb.water.flow", Parts.rect2(207.2, -215.0, 209.8, 177.0), BASE_Y + 0.58, true)
	k_oil.bx("qb.wet", 192.0, BASE_Y + 0.02, 174.5, 210.5, BASE_Y + 0.72, 178.0, 0.02)
	k_oil.flat("qb.water.flow", Parts.rect2(192.5, 175.1, 209.8, 177.4), BASE_Y + 0.58, true)
	k_oil.build(oil_root, precinct.mats, static_body, 1)

	var still_y := float(host.call("height_at", -490.0, -12.0))
	var pump: Node3D = KratorHeroStationRig.make("qiblai_oilfield_pump_and_still",
		Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-490.0, still_y, -12.0)))
	if pump != null:
		oil_root.add_child(pump)

	var guild_st := [
		["xg_prayer_wheel_lathe_rig", Vector3(232.0, 0.0, 42.0), -PI * 0.5],
		["xg_spice_quern_rig", Vector3(17.0, 0.0, 338.0), PI],
		["tempest_archery_butts_and_target_wheel", Vector3(-234.0, 0.0, 34.0), PI * 0.5],
		["lily_opium_cake_press", Vector3(-232.0, 0.0, -228.0), PI * 0.25],
	]
	for gs_v: Variant in guild_st:
		var gs: Array = gs_v
		var gp: Vector3 = gs[1]
		gp.y = float(host.call("height_at", gp.x, gp.z)) - 0.02
		var grig: Node3D = KratorHeroStationRig.make(str(gs[0]), Transform3D(Basis(Vector3.UP, float(gs[2])), gp))
		if grig != null:
			town_root.add_child(grig)

	host.call("place_runtime_glb", town_root, "res://data/vehicles/xanadu_palanquin.glb",
		"DecreePalanquin", Vector3(24.0, QbPrecinct.Y_KORA, 56.0), 0.35, 1.0, Vector3(2.4, 2.2, 3.4), static_body)

	# 5. MUSEUM-GRADE MESHY HERO 3D PROPS (embedded 1K PBR, glb_lint verified 0 errors, exact floor grounding + colliders!):
	#    A. Prismatic Council Altar centered on the Broken Wheel Hub inside the Grand Prismatic Council Chamber (`05`, `06`, `07`)!
	host.call("place_runtime_glb", interiors_root, "res://data/qiblai/props/qb_prismatic_council_altar.glb",
		"PrismaticCouncilAltar", Vector3(0.0, QbPrecinct.Y_KORA + 3.60 + 0.048, 0.0), 0.0, 0.96, Vector3(1.68, 2.30, 1.46), ibody)
	#    B. Flanking Sculpted Tibetan-Himalayan Guardian Snow Lions at all 4 Rainbow Temple Ceremonial Stairways (`03`, `04`) + South Kora Gate!
	for side_l in range(4):
		var lyaw := float(side_l) * PI * 0.5
		var lb := Basis(Vector3.UP, lyaw)
		for sx_l: float in [-1.0, 1.0]:
			var lpos := lb * Vector3(sx_l * 9.8, 0.0, 39.2) + Vector3(0.0, QbPrecinct.Y_KORA, 0.0)
			host.call("place_runtime_glb", interiors_root, "res://data/qiblai/props/qb_monastic_guardian_lion.glb",
				"TempleGuardianLion_%d_%d" % [side_l, 0 if sx_l < 0.0 else 1],
				lpos, lyaw + sx_l * 0.14, 1.15, Vector3(1.63, 2.47, 1.63), ibody)
	for sx_kg: float in [-1.0, 1.0]:
		host.call("place_runtime_glb", interiors_root, "res://data/qiblai/props/qb_monastic_guardian_lion.glb",
			"KoraSouthGuardianLion_%d" % (0 if sx_kg < 0.0 else 1),
			Vector3(sx_kg * 9.2, QbPrecinct.Y_KORA, 79.2), sx_kg * 0.12, 1.12, Vector3(1.58, 2.40, 1.58), ibody)

	# 5B. Distant Himalayan Horizon Peaks now sculpted organically into the continuous 321x321 heightfield terrain in `qiblai.gd` (ZERO low-poly pyramid cones!)

	var qb_pts := PackedVector3Array([
		Vector3(-410.0, BASE_Y, -32.0),
		Vector3(-348.0, BASE_Y, -28.0),
		Vector3(-288.0, BASE_Y, -24.0),
		Vector3(-238.0, BASE_Y, -14.0),
	])
	host.call("add_caravan_train", "bactrian-camel", 4, 5.5, qb_pts, 1.35)


## Upgrade native glass windows across ALL placed lay-quarter kit buildings to hour-coupled varied warm hearth light (`qb.win`)
## + dress the Lay Ring Streets with lively 4-post woven-cloth bazaar awnings, crates & warm street life (`02`, `16`, `24`, `30`, `32`)!
func _build_lay_quarter_life_and_windows(town_root: Node3D, parent: Node3D, pr_mats: QbMats, _lots: Array) -> void:
	var win_mat: Material = pr_mats.mat("qb.win")
	if win_mat != null and town_root != null:
		var stack: Array = [town_root]
		var lit_batches := 0
		while not stack.is_empty():
			var nd: Node = stack.pop_back() as Node
			if nd == null:
				continue
			for ch in nd.get_children():
				stack.append(ch)
			if nd is MultiMeshInstance3D:
				var mmi := nd as MultiMeshInstance3D
				var nm_lo := mmi.name.to_lower()
				if nm_lo.contains("water") or nm_lo.contains("garden"):
					continue
				var is_win := nm_lo.ends_with("_imap")
				if not is_win and mmi.multimesh != null and mmi.multimesh.mesh != null and mmi.multimesh.mesh.get_surface_count() > 0:
					var sm: Material = mmi.material_override if mmi.material_override != null else mmi.multimesh.mesh.surface_get_material(0)
					if sm is BaseMaterial3D:
						var bm := sm as BaseMaterial3D
						if bm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA and bm.next_pass != null:
							is_win = true
				if is_win:
					mmi.material_override = win_mat
					lit_batches += 1
		print("QbCity: upgraded %d native lay-quarter glass batches to hour-coupled warm night windows" % lit_batches)

	# Batched lively 4-post woven-cloth bazaar awnings, merchant cargo stalls, neighborhood flagstone plazas,
	# prayer-flag catenaries across Ring Streets & lush extramural stepped agricultural terraces (`01`, `31`, `32`)!
	var root := Node3D.new()
	root.name = "LayQuarterBazaarLife"
	root.position = Vector3(0.0, BASE_Y, 0.0)
	parent.add_child(root)
	var k := Kit.new()
	var cloth_k := ["qb.rug.cr", "qb.rug.go", "qb.azure.cloth", "qb.jade.cloth"]
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		k.push(k.at(Vector3.ZERO, yaw))
		# Dense bustling colorful woven merchant stalls, carpet displays & wooden handcarts lining Ring Streets 230, 282 & 332 (`01`, `31`, `32`!)
		for mk_u: float in [-218.0, -196.0, -172.0, -148.0, -124.0, -86.0, -56.0, -34.0, 34.0, 56.0, 86.0, 124.0, 148.0, 172.0, 196.0, 218.0]:
			var ci := int(abs(side_i * 7 + int(mk_u)))
			Parts.market_awning(k, Vector3(mk_u, 0.06, 226.4), 0.0, 4.6, 2.8, cloth_k[ci % 4])
			if absf(mk_u) < 212.0:
				Parts.market_awning(k, Vector3(mk_u + 10.0, 0.06, 286.6), PI, 4.8, 2.8, cloth_k[(ci + 1) % 4])
				Parts.market_awning(k, Vector3(mk_u - 8.0, 0.06, 328.0), 0.0, 4.6, 2.8, cloth_k[(ci + 2) % 4])
			# Woven bazaar rugs, stacked spice crates, ceramic amphorae & wooden merchant handcart along the Ring Street verge (`32`!)
			if ci % 2 == 0 and absf(mk_u) < 208.0:
				k.bx("qb.timber", mk_u + 5.2, 0.42, 278.4, mk_u + 7.2, 0.96, 279.6, 0.02)
				k.bx("qb.rug.go" if ci % 4 == 0 else "qb.rug.cr", mk_u + 5.3, 0.96, 278.5, mk_u + 7.1, 1.32, 279.5, 0.02)
				for wx_c: float in [5.5, 6.9]:
					k.lathe_z("qb.timber.r", Vector3(mk_u + wx_c, 0.36, 279.68), 0.36, 0.08, 12, true)
					k.lathe_z("qb.timber.r", Vector3(mk_u + wx_c, 0.36, 278.32), 0.36, 0.08, 12, true)
				k.bx("qb.plank", mk_u + 2.8, 0.06, 284.6, mk_u + 3.8, 0.72, 285.5, 0.02)
				k.bx("qb.rug.go", mk_u + 3.9, 0.06, 284.8, mk_u + 4.8, 0.58, 285.5, 0.02)
				k.lathe_at("qb.terra", Vector2(mk_u + 2.3, 285.1), PackedVector2Array([Vector2(0.18, 0.06), Vector2(0.32, 0.44), Vector2(0.16, 0.82), Vector2(0.22, 0.88)]), 10)
		# Dressed stone pedestrian curbs framing Ring Streets 230 & 282 cleanly (`32`)!
		for rk_z: float in [225.2, 234.8, 277.4, 286.6]:
			for kx_seg: Array in [[-216.0, -14.0], [14.0, 216.0]]:
				k.bx("qb.plinth", float(kx_seg[0]), 0.02, rk_z - 0.22, float(kx_seg[1]), 0.22, rk_z + 0.22, 0.01)
		# Overhead festive 5-color prayer-flag catenaries strung across Ring Streets 230 & 282 (`32`)!
		for pf_u: float in [-180.0, -132.0, -64.0, 64.0, 132.0, 180.0]:
			Parts.prayer_flag_line(k, Vector3(pf_u, 6.2, 225.0), Vector3(pf_u, 6.2, 236.5), 0.9, 11)
			Parts.prayer_flag_line(k, Vector3(pf_u + 18.0, 6.2, 276.0), Vector3(pf_u + 18.0, 6.2, 288.0), 0.9, 11)
		# Flagged stone neighborhood bazaar squares & dense contiguous Silk-Road bazaar shop rows, rooftop pergolas & alley awnings (`01`, `31`, `32`!)
		for sq_u: float in [-164.0, -118.0, -64.0, 64.0, 118.0, 164.0]:
			k.flat("qb.court.floor", Parts.rect2(sq_u - 12.0, 236.0, sq_u + 12.0, 266.0), 0.036, true)
			k.flat("qb.court.floor", Parts.rect2(sq_u - 13.0, 288.0, sq_u + 13.0, 324.0), 0.036, true)
			# Articulated ochre/wash courtyard bazaar shop row with carved timber balconies, framed windows, awnings & pitched roofs (`32`!)
			var sh_col := "qb.ochre" if int(absf(sq_u)) % 2 == 0 else "qb.wash"
			var r_col := "qb.roof.tq" if int(absf(sq_u)) % 3 == 0 else "qb.roof.gilt"
			k.bx(sh_col, sq_u - 9.5, 0.0, 238.0, sq_u + 9.5, 4.6, 244.5, 0.02)
			k.bx("qb.ashlar", sq_u - 9.6, 0.0, 237.9, sq_u + 9.6, 0.85, 244.6, 0.01)
			k.bx("qb.band", sq_u - 9.6, 4.02, 237.9, sq_u + 9.6, 4.52, 244.6, 0.01)
			for bwx: float in [-6.0, -2.0, 2.0, 6.0]:
				Parts.tibetan_window(k, Vector3(sq_u + bwx, 2.25, 237.96), PI, 0.92, 1.25, "qb.timber.r", "qb.win")
				Parts.tibetan_window(k, Vector3(sq_u + bwx, 2.25, 244.54), 0.0, 0.92, 1.25, "qb.timber.r", "qb.win")
			Parts.gilt_hip_roof(k, sq_u, 4.6, 241.25, 19.4, 7.0, 1.45, r_col, 0.48)
			Parts.market_awning(k, Vector3(sq_u - 4.2, 0.06, 236.0), PI, 5.2, 2.6, cloth_k[int(absf(sq_u)) % 4])
			Parts.market_awning(k, Vector3(sq_u + 4.2, 0.06, 236.0), PI, 5.2, 2.6, cloth_k[(int(absf(sq_u)) + 2) % 4])
			# Second contiguous 2-storey merchant courtyard house row on Ring 282 with cantilevered timber balcony & shaded rooftop trellis (`32`!)
			var sh2_col := "qb.banco" if int(absf(sq_u)) % 3 == 1 else "qb.wash"
			k.bx(sh2_col, sq_u - 10.5, 0.0, 289.5, sq_u + 10.5, 5.4, 296.5, 0.02)
			k.bx("qb.ashlar", sq_u - 10.6, 0.0, 289.4, sq_u + 10.6, 0.95, 296.6, 0.01)
			k.bx("qb.timber.r", sq_u - 10.7, 2.95, 288.4, sq_u + 10.7, 3.25, 289.6, 0.01)
			k.bx("qb.timber", sq_u - 10.7, 3.25, 288.4, sq_u + 10.7, 4.05, 288.58, 0.01)
			k.bx("qb.band", sq_u - 10.6, 4.82, 289.4, sq_u + 10.6, 5.34, 296.6, 0.01)
			for bwx2: float in [-6.8, -2.2, 2.2, 6.8]:
				Parts.tibetan_window(k, Vector3(sq_u + bwx2, 3.35, 289.46), PI, 0.96, 1.25, "qb.timber.r", "qb.win")
			for rx_p: float in [-8.2, -2.8, 2.8, 8.2]:
				for rz_p: float in [290.5, 295.5]:
					k.bx("qb.timber", sq_u + rx_p - 0.12, 5.4, rz_p - 0.12, sq_u + rx_p + 0.12, 7.1, rz_p + 0.12, 0.0)
			k.quad(cloth_k[(side_i + int(absf(sq_u))) % 4], Vector3(sq_u - 8.6, 7.12, 290.3), Vector3(sq_u + 8.6, 7.12, 290.3), Vector3(sq_u + 8.6, 7.12, 295.7), Vector3(sq_u - 8.6, 7.12, 295.7), Vector3.UP)
			Parts.market_awning(k, Vector3(sq_u, 0.06, 287.2), PI, 6.2, 2.6, cloth_k[(side_i + 1) % 4])
		# Integrated Extramural Terraced Farmsteads with Irrigation Canals, Fieldstone Boundary Walls, Small Threshing Barns & Dirt Farm Lanes (`01`, `31` — ZERO pasted-on bare rectangles!)
		# Narrow stone-lined irrigation feeder canal running parallel outside the outer wall!
		if side_i != 3:
			k.bx("qb.wet", -310.0, -0.1, 381.0, -14.0, 0.34, 383.2, 0.01)
			k.flat("qb.water.flow", Parts.rect2(-309.5, 381.4, -14.5, 382.8), 0.26, true)
			k.bx("qb.wet", 14.0, -0.1, 381.0, 310.0, 0.34, 383.2, 0.01)
			k.flat("qb.water.flow", Parts.rect2(14.5, 381.4, 309.5, 382.8), 0.26, true)
		for tf_i in range(2):
			var tz0 := 386.0 + float(tf_i) * 24.0
			var tz1 := tz0 + 18.0
			for sx_f: float in [-1.0, 1.0]:
				if side_i == 3 and sx_f < 0.0:
					continue   # Keep West Oilfield & caravan spur clear!
				for seg_f in range(3):
					var seg_a := 36.0 + float(seg_f) * 92.0 + float(tf_i) * 14.0
					var seg_b := seg_a + 64.0
					var tx0 := minf(sx_f * seg_a, sx_f * seg_b)
					var tx1 := maxf(sx_f * seg_a, sx_f * seg_b)
					var fk := "qb.soil" if (tf_i + seg_f) % 2 == 0 else "qb.moss"
					k.flat(fk, Parts.rect2(tx0, tz0, tx1, tz1), 0.04 + float(tf_i) * 0.06, true)
					# Low dry-stone retaining terrace walls wrapping field perimeter + cross-bund irrigation furrow!
					k.bx("qb.ashlar", tx0, -0.4, tz0 - 0.38, tx1, 0.34 + float(tf_i) * 0.06, tz0 + 0.30, 0.01)
					k.bx("qb.ashlar", tx0, -0.4, tz1 - 0.28, tx1, 0.24 + float(tf_i) * 0.06, tz1 + 0.32, 0.01)
					k.bx("qb.ashlar", tx0 - 0.28, -0.4, tz0, tx0 + 0.28, 0.28 + float(tf_i) * 0.06, tz1, 0.01)
					k.bx("qb.ashlar", tx1 - 0.28, -0.4, tz0, tx1 + 0.28, 0.28 + float(tf_i) * 0.06, tz1, 0.01)
					# Small adobe/whitewashed farmstead cottage & straw-roofed barn anchoring every outer farmstead cluster!
					if tf_i == 0 and seg_f < 2:
						var bx_f := tx0 + 8.5
						var bz_f := tz0 + 5.5
						k.bx("qb.banco", bx_f - 4.2, -0.2, bz_f - 3.2, bx_f + 4.2, 3.2, bz_f + 3.2, 0.02)
						k.bx("qb.band", bx_f - 4.3, 2.75, bz_f - 3.3, bx_f + 4.3, 3.12, bz_f + 3.3, 0.01)
						Parts.gilt_hip_roof(k, bx_f, 3.2, bz_f, 8.8, 6.8, 1.35, "qb.timber", 0.42)
						# Dusty gravel farm lane linking farmstead cottage back toward the gate road
						k.flat("qb.sand.pit", Parts.rect2(tx0 - 3.6, 374.0, tx0 - 0.4, tz1), 0.045, true)
		k.pop()
	k.build(root, pr_mats, Parts.make_body(root, "BazaarCol"), 1)

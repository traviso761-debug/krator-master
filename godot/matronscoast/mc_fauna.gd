extends RefCounted
## MATRON'S COAST 7 ENDEMIC 100%-TERRESTRIAL FAUNA (`0` HEXAPODS, `0` BIOLUMINESCENCE)
## (`godot/matronscoast/mc_fauna.gd`):
##   1. `matron_towersnail` (*Archachatina regina*, `0.78-1.12 m` 3D Raup spiral conch: `98%` dextral + `2%` sacred
##      sinistral *Queen-Shells* gliding along sunken Mucus Silver-Highways)
##   2. `skerry_megachiton` (`0.55 m` 8-valve articulated intertidal granite rasper)
##   3. `velvet_keelslug` (`0.48 m` shell-less keeled rainforest & wrack slug)
##   4. `harpoon_conesnail` (*Terraconus*, `0.38 m` venomous cone-snail in coquina `harpoonHollow` crevices)
##   5. `lantern_treesnail` (`0.24 m` non-emissive saffron-ivory arboreal snail under *Sister-Cup* rims)
##   6. `shagshell_snail` (`0.64 m` furry-periostracum mountain snail — `cloudslope` `+2,150 m` ONLY!)
##   7. `anvil_stork` (`1.28 m` heavy-billed shell-cracker wading bird beside granite anvil boulders & shell shards)

const KRand := preload("res://tests/rand/krand.gd")
const KSnailPhys := preload("res://krator/biome/snail_phys.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const McFloraAndLandforms := preload("res://matronscoast/mc_flora_and_landforms.gd")

const ALL_FAUNA_SPECIES: Array[String] = [
	"matron_towersnail",
	"skerry_megachiton",
	"velvet_keelslug",
	"harpoon_conesnail",
	"lantern_treesnail",
	"shagshell_snail",
	"anvil_stork",
]

var _snails: Array[Dictionary] = []
var _storks: Array[Dictionary] = []
var placed_fauna: Array[Dictionary] = []
var chirality_counts: Dictionary = {"dextral": 0, "sinistral": 0}


func clear_state() -> void:
	_snails.clear()
	_storks.clear()
	placed_fauna.clear()
	chirality_counts = {"dextral": 0, "sinistral": 0}


static func _make_eye_mi(pos: Vector3, rad: float, eye_mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = rad
	sph.height = rad * 2.0
	sph.radial_segments = 10
	sph.rings = 6
	mi.mesh = sph
	mi.material_override = eye_mat
	mi.position = pos
	return mi


static func _build_gastropod_actor(
	species: String,
	shell_len: float,
	spiral_sign: int,
	mats: Dictionary
) -> Node3D:
	var actor := Node3D.new()
	var is_queen := (spiral_sign < 0 and species == "matron_towersnail")
	var is_shag := (species == "shagshell_snail")
	var is_cone := (species == "harpoon_conesnail")
	var is_slug := (species == "velvet_keelslug")

	# Continuous `OrganicLoft` muscular pedal sole, neck & head (`0` disconnected cylinders!)
	var c_dors := Color(0.28, 0.24, 0.20)
	var c_vent := Color(0.56, 0.52, 0.46)
	if is_queen:
		c_dors = Color(0.36, 0.30, 0.38)
		c_vent = Color(0.72, 0.68, 0.74)
	elif is_slug:
		c_dors = Color(0.16, 0.14, 0.18)
		c_vent = Color(0.42, 0.36, 0.30)
	elif is_cone:
		c_dors = Color(0.38, 0.16, 0.22)

	var body_l := shell_len * (1.35 if not is_slug else 1.55)
	var body_w := shell_len * 0.28
	var body_mi := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.03 * shell_len, -body_l * 0.56), body_w * 0.18, body_w * 0.14, 0.02 * shell_len, c_dors, c_vent],
		[Vector3(0.0, 0.06 * shell_len, -body_l * 0.28), body_w * 0.74, body_w * 0.48, 0.05 * shell_len, c_dors, c_vent],
		[Vector3(0.0, 0.08 * shell_len, 0.04 * body_l), body_w * 0.98, body_w * 0.68, 0.07 * shell_len, c_dors, c_vent],
		[Vector3(0.0, 0.14 * shell_len, body_l * 0.34), body_w * 0.56, body_w * 0.52, 0.10 * shell_len, c_dors, c_vent],
		[Vector3(0.0, 0.20 * shell_len, body_l * 0.48), body_w * 0.34, body_w * 0.32, 0.12 * shell_len, c_dors, c_vent],
	], mats["snail_flesh"], 20, 3)
	body_mi.name = "MuscularPedalFoot"
	actor.add_child(body_mi)

	# 4 tentacles (`2` upper optic eyestalks with 3D glossy corneal spheres + `2` lower tactile tentacles; proboscis on `harpoon_conesnail`)
	var st_t := SurfaceTool.new()
	st_t.begin(Mesh.PRIMITIVE_TRIANGLES)
	var head_p := Vector3(0.0, 0.20 * shell_len, body_l * 0.46)
	for side_f: float in [-1.0, 1.0]:
		var eye_tip := head_p + Vector3(side_f * 0.14 * shell_len, 0.22 * shell_len, 0.18 * shell_len)
		OrganicLoft.append_tube_to_st(
			st_t,
			[head_p + Vector3(side_f * 0.05 * shell_len, 0.02 * shell_len, 0.0), head_p.lerp(eye_tip, 0.5) + Vector3(0.0, 0.04 * shell_len, 0.0), eye_tip],
			[0.032 * shell_len, 0.020 * shell_len, 0.016 * shell_len],
			[c_dors, c_dors, c_dors * 1.15], 8, 2
		)
		actor.add_child(_make_eye_mi(eye_tip, maxf(0.012, 0.022 * shell_len), mats["cornea_eye"]))

		var feel_tip := head_p + Vector3(side_f * 0.12 * shell_len, -0.06 * shell_len, 0.15 * shell_len)
		OrganicLoft.append_tube_to_st(
			st_t,
			[head_p + Vector3(side_f * 0.04 * shell_len, -0.02 * shell_len, 0.0), feel_tip],
			[0.022 * shell_len, 0.010 * shell_len],
			[c_dors, c_vent], 6, 1
		)
	if is_cone:
		OrganicLoft.append_tube_to_st(
			st_t,
			[head_p, head_p + Vector3(0.0, 0.05 * shell_len, 0.28 * shell_len)],
			[0.032 * shell_len, 0.016 * shell_len],
			[Color(0.68, 0.14, 0.24), Color(0.86, 0.22, 0.34)], 8, 1
		)
	st_t.generate_tangents()
	var tent_mi := MeshInstance3D.new()
	tent_mi.name = "OpticAndSensoryTentacles"
	var tent_m := st_t.commit()
	if tent_m.get_surface_count() > 0:
		tent_m.surface_set_material(0, mats["snail_flesh"])
	tent_mi.mesh = tent_m
	actor.add_child(tent_mi)

	# 3D Raup logarithmic helicospiral shell (`spiral_sign = +1` dextral vs `-1` sinistral Queen-Shell!)
	if not is_slug:
		var st_s := SurfaceTool.new()
		st_s.begin(Mesh.PRIMITIVE_TRIANGLES)
		var c_ap := Color(0.46, 0.30, 0.18)
		var c_lp := Color(0.82, 0.72, 0.58)
		if is_queen:
			# Sacred Lone-Born sinistral Queen-Shell: pearlescent ivory-rose banded conch (non-emissive!)
			c_ap = Color(0.76, 0.64, 0.70)
			c_lp = Color(0.94, 0.90, 0.88)
		elif species == "lantern_treesnail":
			c_ap = Color(0.74, 0.48, 0.16)
			c_lp = Color(0.92, 0.82, 0.54)
		elif is_shag:
			c_ap = Color(0.32, 0.26, 0.18)
			c_lp = Color(0.48, 0.40, 0.28)
		elif is_cone:
			c_ap = Color(0.24, 0.14, 0.18)
			c_lp = Color(0.78, 0.66, 0.58)

		var sh_basis := Basis(Vector3.RIGHT, -0.78) * Basis(Vector3.UP, PI)
		McFloraAndLandforms.append_raup_shell_to_st(
			st_s,
			Vector3(0.0, 0.12 * shell_len, -0.18 * shell_len),
			sh_basis,
			shell_len,
			spiral_sign,
			not is_cone,
			c_ap,
			c_lp,
			3.75 if not is_cone else 2.8,
			10,
			12
		)
		st_s.generate_tangents()
		var sh_mi := MeshInstance3D.new()
		sh_mi.name = "RaupSpiralShell_" + ("SinistralQueen" if spiral_sign < 0 else "Dextral")
		var sm := st_s.commit()
		var mat_key := "shag_shell" if is_shag else ("nacre_shell" if is_queen else "conch_shell")
		if sm.get_surface_count() > 0 and mats.has(mat_key):
			sm.surface_set_material(0, mats[mat_key])
		sh_mi.mesh = sm
		actor.add_child(sh_mi)

	return actor


static func _build_megachiton_actor(mats: Dictionary) -> Node3D:
	## 0.55 m 8-valve articulated intertidal Skerry Megachiton (`0` hexapod limbs!).
	var actor := Node3D.new()
	var girdle := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.02, -0.28), 0.10, 0.04, 0.02, Color(0.24, 0.28, 0.26), Color(0.46, 0.42, 0.36)],
		[Vector3(0.0, 0.03, -0.14), 0.19, 0.06, 0.03, Color(0.24, 0.28, 0.26), Color(0.46, 0.42, 0.36)],
		[Vector3(0.0, 0.03, 0.14), 0.19, 0.06, 0.03, Color(0.24, 0.28, 0.26), Color(0.46, 0.42, 0.36)],
		[Vector3(0.0, 0.02, 0.28), 0.10, 0.04, 0.02, Color(0.24, 0.28, 0.26), Color(0.46, 0.42, 0.36)],
	], mats["snail_flesh"], 18, 2)
	girdle.name = "MuscularGirdle"
	actor.add_child(girdle)

	var st_v := SurfaceTool.new()
	st_v.begin(Mesh.PRIMITIVE_TRIANGLES)
	for vi: int in range(8):
		var t := float(vi) / 7.0
		var zv := lerpf(-0.20, 0.20, t)
		var wv := 0.15 * sin(clampf(t * 0.84 + 0.08, 0.1, 0.95) * PI) + 0.04
		OrganicLoft.append_blade_or_petal_to_st(
			st_v, Vector3(-wv, 0.065, zv), Vector3.RIGHT, wv * 2.0, 0.085, 0.045, 0.045,
			Color(0.36, 0.42, 0.38), Color(0.64, 0.66, 0.60)
		)
	st_v.generate_tangents()
	var v_mi := MeshInstance3D.new()
	v_mi.name = "EightArticulatedShellValves"
	var vm := st_v.commit()
	if vm.get_surface_count() > 0:
		vm.surface_set_material(0, mats["conch_shell"])
	v_mi.mesh = vm
	actor.add_child(v_mi)
	return actor


static func _build_anvil_stork_actor(mats: Dictionary) -> Dictionary:
	## 1.28 m heavy-billed Shell-Cracker Anvil Stork (`2` stilt legs, feathered `OrganicLoft` body, articulated neck/head pivot).
	var actor := Node3D.new()
	var c_pl := Color(0.84, 0.83, 0.80)
	var c_wg := Color(0.18, 0.20, 0.24)
	var torso := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.68, -0.34), 0.06, 0.05, 0.04, c_wg, c_wg],
		[Vector3(0.0, 0.72, -0.12), 0.17, 0.15, 0.13, c_wg, c_pl],
		[Vector3(0.0, 0.78, 0.14), 0.18, 0.16, 0.14, c_pl, c_pl],
		[Vector3(0.0, 0.84, 0.28), 0.11, 0.10, 0.09, c_pl, c_pl],
	], mats["stork_plumage"], 18, 2)
	torso.name = "StorkTorso"
	actor.add_child(torso)

	var st_l := SurfaceTool.new()
	st_l.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side_s: float in [-1.0, 1.0]:
		var hip := Vector3(side_s * 0.09, 0.68, 0.04)
		var knee := Vector3(side_s * 0.10, 0.36, -0.03)
		var foot := Vector3(side_s * 0.10, 0.0, 0.05)
		OrganicLoft.append_tube_to_st(
			st_l, [hip, knee, foot], [0.028, 0.020, 0.016],
			[Color(0.58, 0.34, 0.22), Color(0.62, 0.36, 0.22), Color(0.54, 0.30, 0.20)], 7, 1
		)
	st_l.generate_tangents()
	var leg_mi := MeshInstance3D.new()
	leg_mi.name = "BipedalStiltLegs"
	var lm := st_l.commit()
	if lm.get_surface_count() > 0:
		lm.surface_set_material(0, mats["snail_flesh"])
	leg_mi.mesh = lm
	actor.add_child(leg_mi)

	var neck_piv := Node3D.new()
	neck_piv.name = "NeckAndHammerBillPivot"
	neck_piv.position = Vector3(0.0, 0.84, 0.26)
	actor.add_child(neck_piv)

	var neck_mi := OrganicLoft.loft_organic_body([
		[Vector3(0.0, -0.02, -0.02), 0.075, 0.075, 0.070, c_pl, c_pl],
		[Vector3(0.0, 0.20, 0.08), 0.052, 0.052, 0.048, c_pl, c_pl],
		[Vector3(0.0, 0.36, 0.18), 0.068, 0.065, 0.060, c_pl, c_pl],
		[Vector3(0.0, 0.35, 0.32), 0.046, 0.050, 0.038, Color(0.62, 0.46, 0.18), Color(0.52, 0.38, 0.16)],
		[Vector3(0.0, 0.32, 0.56), 0.012, 0.016, 0.012, Color(0.32, 0.26, 0.16), Color(0.28, 0.22, 0.14)],
	], mats["stork_plumage"], 14, 2)
	neck_piv.add_child(neck_mi)
	for side_e: float in [-1.0, 1.0]:
		neck_piv.add_child(_make_eye_mi(Vector3(side_e * 0.055, 0.38, 0.21), 0.014, mats["cornea_eye"]))

	return {"actor": actor, "neck": neck_piv}


func populate_station_fauna(
	parent: Node3D,
	station_id: String,
	site: Dictionary,
	sampler: RefCounted,
	tree_anchors: Array[Dictionary],
	mats: Dictionary
) -> Dictionary:
	clear_state()
	var fauna_root := Node3D.new()
	fauna_root.name = "MatronsCoastEndemicFauna"
	parent.add_child(fauna_root)

	var base_seed := int(site.get("seed", 9201))
	var ways: Array = site.get("highways", [])

	# 1. Giant `matron_towersnail` herds along Mucus Silver-Highways (`98%` dextral + guaranteed `>= 1` sinistral Queen-Shell!)
	var n_towers := 18 if station_id != "cloudslope" else 10
	var sinistral_spawned := 0
	for ti: int in range(n_towers):
		var ch := KSnailPhys.chirality_of(base_seed + ti * 131 + 17, 0x51A1)
		# Guarantee at least 1 sacred Lone-Born sinistral Queen-Shell on every station if pure 2% draw missed in small N
		if ti == n_towers - 1 and sinistral_spawned == 0:
			ch = {"sinistral": true, "handed": "sinistral", "spiralSign": -1, "queenShell": true, "bucketPermil": 7}
		var sp_sign := int(ch["spiralSign"])
		if sp_sign < 0:
			sinistral_spawned += 1
			chirality_counts["sinistral"] = int(chirality_counts["sinistral"]) + 1
		else:
			chirality_counts["dextral"] = int(chirality_counts["dextral"]) + 1

		var st_r := KRand.Stream.new(KRand.hash_ints(base_seed, [ti, 701]))
		var way: Dictionary = ways[ti % ways.size()] if not ways.is_empty() else {"pts": [Vector2(-40.0, 0.0), Vector2(40.0, 0.0)]}
		var pts: Array = way["pts"]
		var u0 := lerpf(0.08, 0.92, st_r.next())
		var lat_off := lerpf(-1.35, 1.35, st_r.next())
		var ceil_rec := KSnailPhys.pulmonate_ceiling_at(float(site.get("baseElevM", 60.0)), 0.97)
		var max_sh := float(ceil_rec["maxShellM"])
		var sh_len := clampf(max_sh * lerpf(0.76, 1.04 if sp_sign < 0 else 0.98, st_r.next()), 0.56, 1.14)

		var actor := _build_gastropod_actor("matron_towersnail", sh_len, sp_sign, mats)
		actor.name = ("MatronQueenShell_%d" % ti) if sp_sign < 0 else ("MatronTowerSnail_%d" % ti)
		fauna_root.add_child(actor)
		var rec := {
			"node": actor,
			"pts": pts,
			"u": u0,
			"dir": 1.0 if (ti % 2 == 0) else -1.0,
			"speed_u": 0.0085 + 0.003 * st_r.next(),
			"lat": lat_off,
			"sampler": sampler,
		}
		_pose_highway_snail(rec)
		_snails.append(rec)
		placed_fauna.append({
			"species": "matron_towersnail",
			"pos": actor.position,
			"spiralSign": sp_sign,
			"queenShell": sp_sign < 0,
			"shellLenM": sh_len,
			"clade": "pulmonate_gastropod",
		})

	# 2. `skerry_megachiton` on intertidal granite skerries (`skerry` & `kelpfront`)
	if station_id in ["skerry", "kelpfront"]:
		var sks: Array = site.get("skerries", [])
		for ci: int in range(8):
			var st_c := KRand.Stream.new(KRand.hash_ints(base_seed, [ci, 711]))
			var cx := -46.0 + st_c.range_f(-18.0, 18.0)
			var cz := -18.0 + st_c.range_f(-55.0, 55.0)
			if not sks.is_empty():
				var sk_rec := sks[ci % sks.size()] as Dictionary
				var ca := st_c.next() * TAU
				cx = float(sk_rec["x"]) + cos(ca) * (float(sk_rec["rx"]) * 0.78)
				cz = float(sk_rec["z"]) + sin(ca) * (float(sk_rec["rz"]) * 0.78)
			var cy := maxf(0.12, float(sampler.call("terrain_h", cx, cz)))
			var chiton := _build_megachiton_actor(mats)
			chiton.name = "SkerryMegachiton_%d" % ci
			chiton.position = Vector3(cx, cy - 0.01, cz)
			chiton.rotation.y = st_c.next() * TAU
			fauna_root.add_child(chiton)
			placed_fauna.append({"species": "skerry_megachiton", "pos": chiton.position, "clade": "polyplacophora"})

	# 3. `velvet_keelslug` along damp rainforest / wrack margins (`all` 4 stations)
	for ki: int in range(6):
		var st_k := KRand.Stream.new(KRand.hash_ints(base_seed, [ki, 723]))
		var kx := st_k.range_f(-110.0, 110.0)
		var kz := st_k.range_f(-95.0, 95.0)
		var ky := float(sampler.call("terrain_h", kx, kz))
		var kw := float(sampler.call("water_h", kx, kz))
		if ky <= maxf(0.35, kw + 0.15):
			kx = 32.0 + float(ki) * 7.5
			kz = -24.0 + float(ki) * 6.0
			ky = float(sampler.call("terrain_h", kx, kz))
		var slug := _build_gastropod_actor("velvet_keelslug", 0.42, 1, mats)
		slug.name = "VelvetKeelSlug_%d" % ki
		slug.position = Vector3(kx, ky - 0.01, kz)
		slug.rotation.y = st_k.next() * TAU
		fauna_root.add_child(slug)
		placed_fauna.append({"species": "velvet_keelslug", "pos": slug.position, "clade": "pulmonate_gastropod"})

	# 4. `harpoon_conesnail` at `harpoonHollow` coquina midden crevices (`skerry`, `browsewood`, `kelpfront`)
	for m_v: Variant in site.get("middens", []):
		var m_rec := m_v as Dictionary
		if not bool(m_rec.get("harpoonHollow", false)):
			continue
		for hi: int in range(3):
			var ha := float(hi) * 2.1 + 0.4 + float(m_rec.get("yaw", 0.0))
			var hx := float(m_rec["x"]) + cos(ha) * float(m_rec["rx"]) * 0.68
			var hz := float(m_rec["z"]) + sin(ha) * float(m_rec["rz"]) * 0.68
			var hy := float(sampler.call("terrain_h", hx, hz))
			var cone := _build_gastropod_actor("harpoon_conesnail", 0.36, 1, mats)
			cone.name = "HarpoonConeSnail_%s_%d" % [str(m_rec["id"]), hi]
			cone.position = Vector3(hx, hy - 0.01, hz)
			cone.rotation.y = ha + PI * 0.5
			fauna_root.add_child(cone)
			placed_fauna.append({"species": "harpoon_conesnail", "pos": cone.position, "clade": "neogastropod"})

	# 5. `lantern_treesnail` clinging to upper tree trunks below Sister-Cup cisterns (non-emissive!)
	var n_arb := mini(8, tree_anchors.size())
	for li: int in range(n_arb):
		var ta := tree_anchors[li]
		var tp: Vector3 = ta["trunk_pos"]
		var tr_r := float(ta.get("trunk_r", 0.30))
		var la := float(li) * 1.9
		var l_actor := _build_gastropod_actor("lantern_treesnail", 0.24, 1, mats)
		l_actor.name = "LanternTreeSnail_%d" % li
		l_actor.position = tp + Vector3(cos(la) * tr_r * 0.92, 2.55 + float(li % 3) * 0.42, sin(la) * tr_r * 0.92)
		l_actor.basis = Basis(Vector3.UP, -la + PI * 0.5) * Basis(Vector3.RIGHT, -PI * 0.5)
		fauna_root.add_child(l_actor)
		placed_fauna.append({"species": "lantern_treesnail", "pos": l_actor.position, "clade": "pulmonate_gastropod"})

	# 6. `shagshell_snail` (`cloudslope` `+2,150 m` ONLY — strictly `0` on lowland stations!)
	if station_id == "cloudslope":
		for si2: int in range(9):
			var st_s := KRand.Stream.new(KRand.hash_ints(base_seed, [si2, 757]))
			var sx := lerpf(-68.0, 74.0, st_s.next())
			var sz := (18.0 + st_s.range_f(0.0, 22.0)) * (1.0 if si2 % 2 == 0 else -1.0)
			var sy := float(sampler.call("terrain_h", sx, sz))
			var sw := float(sampler.call("water_h", sx, sz))
			if sw > sy - 0.1:
				sz += 16.0
				sy = float(sampler.call("terrain_h", sx, sz))
			var shag := _build_gastropod_actor("shagshell_snail", 0.62, 1, mats)
			shag.name = "ShagShellMountainSnail_%d" % si2
			shag.position = Vector3(sx, sy - 0.01, sz)
			shag.rotation.y = st_s.next() * TAU
			fauna_root.add_child(shag)
			placed_fauna.append({"species": "shagshell_snail", "pos": shag.position, "clade": "pulmonate_gastropod"})

	# 7. `anvil_stork` + bevelled granite Anvil Boulders & shattered shell shards (`skerry`, `browsewood`, `kelpfront`)
	if station_id != "cloudslope":
		var anvil_spots: Array[Vector2] = [Vector2(-46.0, -14.0), Vector2(62.0, -24.0), Vector2(18.0, 42.0)]
		if station_id == "kelpfront":
			anvil_spots = [Vector2(28.0, -32.0), Vector2(54.0, 48.0), Vector2(18.0, 22.0)]
		for ai: int in range(anvil_spots.size()):
			var ap := anvil_spots[ai]
			var ay := float(sampler.call("terrain_h", ap.x, ap.y))
			var aw := float(sampler.call("water_h", ap.x, ap.y))
			if ay <= maxf(0.5, aw + 0.25):
				ap += Vector2(24.0, 18.0)
				ay = float(sampler.call("terrain_h", ap.x, ap.y))

			# Granite anvil boulder + 7 shattered shell fragments around its base!
			var anv_mi := MeshInstance3D.new()
			anv_mi.name = "StorkAnvilBoulder_%d" % ai
			anv_mi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.85, 0.52, 0.72), 0.14, mats["granite"], 301 + ai, 14, 10)
			anv_mi.position = Vector3(ap.x, ay - 0.12, ap.y)
			fauna_root.add_child(anv_mi)

			var st_shd := SurfaceTool.new()
			st_shd.begin(Mesh.PRIMITIVE_TRIANGLES)
			for fi2: int in range(7):
				var fa2 := float(fi2) / 7.0 * TAU + 0.3
				var fp := Vector3(ap.x + cos(fa2) * 1.05, float(sampler.call("terrain_h", ap.x + cos(fa2) * 1.05, ap.y + sin(fa2) * 1.05)) + 0.02, ap.y + sin(fa2) * 1.05)
				OrganicLoft.append_blade_or_petal_to_st(
					st_shd, fp, Vector3(cos(fa2 + 0.8), 0.0, sin(fa2 + 0.8)),
					0.24, 0.16, 0.07, 0.05, Color(0.80, 0.74, 0.64), Color(0.92, 0.88, 0.82)
				)
			st_shd.generate_tangents()
			var shd_mi := MeshInstance3D.new()
			shd_mi.name = "ShatteredShellShards_%d" % ai
			var shd_m := st_shd.commit()
			if shd_m.get_surface_count() > 0:
				shd_m.surface_set_material(0, mats["conch_shell"])
			shd_mi.mesh = shd_m
			fauna_root.add_child(shd_mi)

			var stork_pkg := _build_anvil_stork_actor(mats)
			var st_node := stork_pkg["actor"] as Node3D
			st_node.name = "ShellCrackerAnvilStork_%d" % ai
			var sx2 := ap.x - 1.18
			var sz2 := ap.y - 0.42
			st_node.position = Vector3(sx2, float(sampler.call("terrain_h", sx2, sz2)), sz2)
			st_node.rotation.y = atan2(ap.x - sx2, ap.y - sz2)
			fauna_root.add_child(st_node)
			_storks.append({"neck": stork_pkg["neck"], "phase": float(ai) * 2.1})
			placed_fauna.append({"species": "anvil_stork", "pos": st_node.position, "clade": "aves"})

	return {
		"total_fauna": placed_fauna.size(),
		"dextral": int(chirality_counts["dextral"]),
		"sinistral": int(chirality_counts["sinistral"]),
	}


static func _pose_highway_snail(rec: Dictionary) -> void:
	var pts: Array = rec["pts"]
	if pts.size() < 2:
		return
	var u := clampf(float(rec["u"]), 0.0, 0.9999)
	var seg_f := u * float(pts.size() - 1)
	var idx := mini(pts.size() - 2, int(floor(seg_f)))
	var frac := seg_f - float(idx)
	var a: Vector2 = pts[idx]
	var b: Vector2 = pts[idx + 1]
	var dir2 := (b - a).normalized() if b.distance_to(a) > 1e-4 else Vector2(1.0, 0.0)
	var perp := Vector2(-dir2.y, dir2.x)
	var p2 := a.lerp(b, frac) + perp * float(rec["lat"])
	var sampler: RefCounted = rec["sampler"]
	var ty := float(sampler.call("terrain_h", p2.x, p2.y)) if sampler != null else 0.0
	var nd := rec["node"] as Node3D
	nd.position = Vector3(p2.x, ty - 0.015, p2.y)
	var move_d := dir2 * float(rec["dir"])
	nd.rotation.y = atan2(move_d.x, move_d.y)


func tick_fauna(delta: float, clock: float) -> void:
	for rec: Dictionary in _snails:
		var nd: Variant = rec.get("node")
		if nd == null or not is_instance_valid(nd):
			continue
		var u := float(rec["u"]) + float(rec["dir"]) * float(rec["speed_u"]) * delta
		if u > 0.96:
			u = 0.96
			rec["dir"] = -1.0
		elif u < 0.04:
			u = 0.04
			rec["dir"] = 1.0
		rec["u"] = u
		_pose_highway_snail(rec)
	for s_rec: Dictionary in _storks:
		var nk: Variant = s_rec.get("neck")
		if nk != null and is_instance_valid(nk):
			var ph := clock * 2.4 + float(s_rec["phase"])
			(nk as Node3D).rotation.x = 0.22 + 0.34 * maxf(0.0, sin(ph))

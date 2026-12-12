extends RefCounted
## BATTERED ISLE 6-SPECIES ENDEMIC FAUNA GUILD (`godot/batteredisle/bi_fauna.gd`):
##   - 3 Rigged Vertebrates from `res://data/vehicles/farside_battered_fauna_rigged.glb`:
##       `battered_sound_seal`, `battered_stack_petrel`, `farside_kelp_goat`
##   - 3 Sculpted Continuous-Spline `OrganicLoft` Species (with glossy 3D corneal eyes `roughness = 0.03`):
##       `archcormorant`, `dikechiton`, `cindergecko`
##   - Strictly `0` giant insects/ants/beetles, `0` bioluminescence, matte hides (`roughness >= 0.80`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")

const RIGGED_GLB := "res://data/vehicles/farside_battered_fauna_rigged.glb"
const ALL_FAUNA: Array[String] = [
	"battered_sound_seal",
	"battered_stack_petrel",
	"farside_kelp_goat",
	"archcormorant",
	"dikechiton",
	"cindergecko",
]

var _rigged_protos: Dictionary = {}
var _rigged_loaded: bool = false
var _mats: Dictionary = {}
var _live_agents: Array[Dictionary] = []
var species_counts: Dictionary = {}


func clear_state() -> void:
	_live_agents.clear()
	species_counts.clear()


func _ensure_loaded(tex_cache: Dictionary) -> void:
	if _rigged_loaded:
		return
	var repo := KitPbrHydrator.repo_root()
	var tex_fn := func(p: String, _kind: String = "") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, tex_cache)

	var m_feather := OhSereneFauna.make_pbr(
		repo + "/core/materials/library/rock.basalt.vesicular", tex_fn,
		Color(0.76, 0.78, 0.82), 0.82, 0.0, Vector3(1.2, 1.2, 1.2), true
	)
	m_feather.vertex_color_use_as_albedo = true
	m_feather.emission_enabled = false
	m_feather.clearcoat_enabled = false
	_mats["feather"] = m_feather

	var m_shell := OhSereneFauna.make_pbr(
		repo + "/core/materials/library/rock.serpentinite", tex_fn,
		Color(0.80, 0.84, 0.80), 0.80, 0.0, Vector3(1.4, 1.4, 1.4), true
	)
	m_shell.vertex_color_use_as_albedo = true
	m_shell.emission_enabled = false
	m_shell.clearcoat_enabled = false
	_mats["shell"] = m_shell

	var m_eye := StandardMaterial3D.new()
	m_eye.albedo_color = Color(0.025, 0.035, 0.04)
	m_eye.roughness = 0.03
	m_eye.metallic = 0.06
	m_eye.emission_enabled = false
	_mats["eye"] = m_eye

	var abs_p := ProjectSettings.globalize_path(RIGGED_GLB)
	if FileAccess.file_exists(abs_p) and FileAccess.get_size(abs_p) > 2048:
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_file(abs_p, st) == OK:
			var root := doc.generate_scene(st)
			if root != null:
				for sp_nm: String in ["battered_sound_seal", "battered_stack_petrel", "farside_kelp_goat"]:
					var found := root.find_child(sp_nm, true, false) as Node3D
					if found != null:
						var dup := found.duplicate() as Node3D
						_sanitize_rigged_materials(dup, m_feather)
						_rigged_protos[sp_nm] = dup
				root.free()
	_rigged_loaded = true


static func _sanitize_rigged_materials(n: Node, fallback_mat: Material) -> void:
	var nm := n.name.to_lower()
	if nm.begins_with("slot_tack") or nm.ends_with("-convcolonly"):
		if n is Node3D:
			(n as Node3D).visible = false
		return
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var m := mi.get_surface_override_material(si)
				if m == null:
					m = mi.mesh.surface_get_material(si)
				if m is StandardMaterial3D:
					var sm := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
					sm.emission_enabled = false
					sm.clearcoat_enabled = false
					if not nm.contains("eye"):
						sm.roughness = maxf(sm.roughness, 0.78)
					if sm.albedo_texture == null and sm.albedo_color.r > 0.90 and sm.albedo_color.g > 0.90 and sm.albedo_color.b > 0.90:
						mi.set_surface_override_material(si, fallback_mat)
					else:
						mi.set_surface_override_material(si, sm)
				elif m == null:
					mi.set_surface_override_material(si, fallback_mat)
	for ch: Node in n.get_children():
		_sanitize_rigged_materials(ch, fallback_mat)


func _build_sculpted_species(sp: String) -> Node3D:
	var root := Node3D.new()
	root.name = sp
	if sp == "archcormorant":
		var cd := Color(0.10, 0.13, 0.14)
		var cv := Color(0.18, 0.22, 0.21)
		var body := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.24, -0.34), 0.04, 0.03, 0.03, cd, cd],
			[Vector3(0.0, 0.28, -0.14), 0.11, 0.11, 0.10, cd, cv],
			[Vector3(0.0, 0.36, 0.10), 0.12, 0.12, 0.11, cd, cv],
			[Vector3(0.0, 0.54, 0.22), 0.055, 0.055, 0.05, cd, cv],
			[Vector3(0.0, 0.62, 0.30), 0.048, 0.046, 0.042, cd, Color(0.72, 0.56, 0.18)],
			[Vector3(0.0, 0.60, 0.44), 0.015, 0.016, 0.014, Color(0.55, 0.50, 0.36), Color(0.55, 0.50, 0.36)],
		], _mats["feather"], 18, 2)
		root.add_child(body)
		for s: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(root, [
				Vector3(s * 0.10, 0.36, 0.06),
				Vector3(s * 0.24, 0.38, -0.04),
				Vector3(s * 0.34, 0.32, -0.20),
			], [0.045, 0.038, 0.014], [cd, cd, cd], _mats["feather"], 10, 2)
			OrganicLoft.build_continuous_limb(root, [
				Vector3(s * 0.06, 0.22, -0.02),
				Vector3(s * 0.06, 0.09, 0.01),
				Vector3(s * 0.07, 0.0, 0.06),
			], [0.026, 0.018, 0.030], [cd, cd, Color(0.16, 0.16, 0.16)], _mats["feather"], 8, 2)
			var eye := MeshInstance3D.new()
			var es := SphereMesh.new()
			es.radius = 0.013; es.height = 0.026
			eye.mesh = es; eye.material_override = _mats["eye"]
			eye.position = Vector3(s * 0.038, 0.625, 0.31)
			root.add_child(eye)
		return root

	if sp == "dikechiton":
		# Armored 8-plate giant wave-bench chiton (`0.48 m` long) clinging flush to basalt dike ribs
		var c_top := Color(0.22, 0.32, 0.28)
		var c_girdle := Color(0.36, 0.28, 0.24)
		var shell := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.02, -0.24), 0.08, 0.04, 0.02, c_top, c_girdle],
			[Vector3(0.0, 0.04, -0.10), 0.15, 0.08, 0.04, c_top, c_girdle],
			[Vector3(0.0, 0.045, 0.08), 0.16, 0.085, 0.04, Color(0.28, 0.42, 0.34), c_girdle],
			[Vector3(0.0, 0.02, 0.24), 0.09, 0.04, 0.02, c_top, c_girdle],
		], _mats["shell"], 20, 3)
		root.add_child(shell)
		return root

	# `cindergecko`: Agile mottled garnierite-and-scoria rock gecko (`0.56 m`)
	var cg_d := Color(0.26, 0.46, 0.32)
	var cg_v := Color(0.54, 0.48, 0.36)
	var gbody := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.04, -0.32), 0.012, 0.012, 0.010, cg_d, cg_v],
		[Vector3(0.0, 0.06, -0.14), 0.042, 0.036, 0.030, cg_d, cg_v],
		[Vector3(0.0, 0.075, 0.06), 0.056, 0.044, 0.036, cg_d, cg_v],
		[Vector3(0.0, 0.08, 0.20), 0.048, 0.040, 0.032, cg_d, cg_v],
		[Vector3(0.0, 0.07, 0.30), 0.028, 0.024, 0.020, cg_d, cg_v],
	], _mats["shell"], 18, 2)
	root.add_child(gbody)
	for zp: float in [0.12, -0.09]:
		for s2: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(root, [
				Vector3(s2 * 0.045, 0.065, zp),
				Vector3(s2 * 0.11, 0.04, zp + 0.03),
				Vector3(s2 * 0.13, 0.0, zp + 0.05),
			], [0.020, 0.014, 0.018], [cg_d, cg_d, cg_v], _mats["shell"], 8, 2)
	for s3: float in [-1.0, 1.0]:
		var geye := MeshInstance3D.new()
		var ges := SphereMesh.new()
		ges.radius = 0.011; ges.height = 0.022
		geye.mesh = ges; geye.material_override = _mats["eye"]
		geye.position = Vector3(s3 * 0.034, 0.092, 0.24)
		root.add_child(geye)
	return root


func spawn_station_fauna(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	tex_cache: Dictionary,
	sea_level_m: float
) -> int:
	clear_state()
	_ensure_loaded(tex_cache)
	var holder := Node3D.new()
	holder.name = "BatteredIsleFauna"
	parent.add_child(holder)

	var cb: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (cb.x + cb.z)
	var cz := 0.5 * (cb.y + cb.w)
	var seed_f := KRand.hash_ints(0x42494641, [station_id.hash(), 23])

	var roster: Array[String] = []
	if station_id == "plug":
		roster = ["farside_kelp_goat", "farside_kelp_goat", "farside_kelp_goat", "battered_stack_petrel", "battered_stack_petrel", "cindergecko", "cindergecko", "cindergecko"]
	elif station_id == "rampart":
		roster = ["battered_stack_petrel", "battered_stack_petrel", "battered_stack_petrel", "archcormorant", "archcormorant", "dikechiton", "dikechiton", "dikechiton", "battered_sound_seal"]
	elif station_id == "strait":
		roster = ["battered_sound_seal", "battered_sound_seal", "battered_sound_seal", "archcormorant", "archcormorant", "battered_stack_petrel", "dikechiton", "dikechiton", "farside_kelp_goat"]
	else:
		roster = ["battered_sound_seal", "battered_sound_seal", "farside_kelp_goat", "farside_kelp_goat", "battered_stack_petrel", "battered_stack_petrel", "archcormorant", "dikechiton", "cindergecko"]

	var placed := 0
	for i: int in range(roster.size()):
		var sp := roster[i]
		var inst: Node3D = null
		if _rigged_protos.has(sp):
			inst = (_rigged_protos[sp] as Node3D).duplicate()
		else:
			inst = _build_sculpted_species(sp)
		if inst == null:
			continue

		var best_p := Vector3(cx, float(sampler.call("terrain_h", cx, cz)), cz)
		var is_flyer := (sp == "battered_stack_petrel")
		var wants_shore := sp in ["battered_sound_seal", "dikechiton", "archcormorant"]
		for att: int in range(28):
			var px := lerpf(cb.x + 28.0, cb.z - 28.0, KRand.unit(KRand.hash_ints(seed_f, [i * 41 + att, 1])))
			var pz := lerpf(cb.y + 28.0, cb.w - 28.0, KRand.unit(KRand.hash_ints(seed_f, [i * 41 + att, 2])))
			var py := float(sampler.call("terrain_h", px, pz))
			if is_flyer:
				best_p = Vector3(px, maxf(py, sea_level_m) + 11.0 + 7.0 * float(i % 3), pz)
				break
			if wants_shore and station_id != "plug":
				if py >= sea_level_m + 0.35 and py <= sea_level_m + 9.5:
					best_p = Vector3(px, py, pz)
					break
			else:
				if py >= sea_level_m + 6.0:
					best_p = Vector3(px, py, pz)
					break

		holder.add_child(inst)
		inst.position = best_p
		inst.rotation.y = KRand.unit(KRand.hash_ints(seed_f, [i, 9])) * TAU
		species_counts[sp] = int(species_counts.get(sp, 0)) + 1
		_live_agents.append({
			"node": inst,
			"species": sp,
			"anchor": best_p,
			"flyer": is_flyer,
			"phase": float(i) * 1.21,
		})
		placed += 1
	return placed


func step_fauna(clock: float) -> void:
	for ag: Dictionary in _live_agents:
		var n: Node3D = ag["node"]
		if n == null or not is_instance_valid(n):
			continue
		var anc: Vector3 = ag["anchor"]
		var ph := float(ag["phase"])
		if bool(ag["flyer"]):
			var r := 16.0
			var ang := clock * 0.32 + ph
			n.position = anc + Vector3(cos(ang) * r, 1.4 * sin(clock * 0.9 + ph), sin(ang) * r)
			n.rotation.y = ang + PI * 0.5
			n.rotation.z = -0.22
		else:
			n.rotation.y += 0.002 * sin(clock * 0.7 + ph)

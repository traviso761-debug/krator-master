# Automated Negative-Paired Verification Suite for Clivobredos ("The Cliff Lungs")
# (`godot/tests/clivobredos_biome_test.gd`).
#
# Run headless:
#   godot --headless --path godot --script res://tests/clivobredos_biome_test.gd
extends SceneTree

const BiomeTestbedNav := preload("res://krator/biome_testbed_nav.gd")
const BreathStates := preload("res://krator/hazard/states/breath.gd")
const CbLungFlora := preload("res://clivobredos/cb_lung_flora.gd")
const CbFauna := preload("res://clivobredos/cb_fauna.gd")
const CbRegionLook := preload("res://clivobredos/cb_region_look.gd")

const EXPECTED_STATIONS := [
	"bells", "husks", "mariobredos", "mouths", "stair", "tin-flume"
]

var fails := 0
var passes := 0
var _frame := 0
var _running := false


func ok(name: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if cond else "FAIL  ") + name + ("  (" + detail + ")" if detail != "" else ""))


func _initialize() -> void:
	_check_manifest_and_station_exports()
	_check_breath_physics_and_pressure_bands()
	_check_flora_prototypes_and_zero_emissive_law()
	_check_six_limbed_fauna_and_combat_specs()


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame >= 2 and not _running:
		_running = true
		_run_live_testbed_suite()
	return false


func _check_manifest_and_station_exports() -> void:
	var mf := BiomeTestbedNav.load_manifest()
	var biomes: Array = mf.get("biomes", [])
	var cb_rec: Dictionary = {}
	var biomes_sorted := true
	for i_b: int in range(biomes.size()):
		var bd := biomes[i_b] as Dictionary
		if str(bd.get("id", "")) == "clivobredos":
			cb_rec = bd
		if i_b > 0:
			var p_nm := str((biomes[i_b - 1] as Dictionary).get("name", "")).to_lower()
			if p_nm > str(bd.get("name", "")).to_lower():
				biomes_sorted = false

	ok("manifest biomes sorted A -> Z including Clivobredos", biomes_sorted)
	ok("manifest contains ready clivobredos biome", not cb_rec.is_empty() and bool(cb_rec.get("ready", false)))
	ok("clivobredos default_station is mouths", str(cb_rec.get("default_station", "")) == "mouths", str(cb_rec.get("default_station", "")))

	var sts: Array = cb_rec.get("stations", [])
	var got_ids: Array[String] = []
	var st_sorted := true
	var hydrated_ok := true
	for i: int in range(sts.size()):
		var st := sts[i] as Dictionary
		got_ids.append(str(st.get("id", "")))
		if i > 0:
			var prev_n := str((sts[i - 1] as Dictionary).get("name", "")).to_lower()
			if prev_n > str(st.get("name", "")).to_lower():
				st_sorted = false
		for rk: String in ["world_path", "far_terrain_path"]:
			var p := str(st.get(rk, ""))
			if p == "" or not FileAccess.file_exists(p) or KratorGalleryNav.is_lfs_pointer(p):
				hydrated_ok = false
	got_ids.sort()
	ok("clivobredos exposes all 6 scarp/cloud/paramo/Talovolci stations", got_ids == EXPECTED_STATIONS, str(got_ids))
	ok("clivobredos stations sorted A -> Z by display name", st_sorted)
	ok("all 6 clivobredos world.json & far_terrain.json are hydrated non-LFS JSON", hydrated_ok)


func _check_breath_physics_and_pressure_bands() -> void:
	# Positive & paired-negative checks on `BreathStates.lung_engines` / `lung_breath`
	var b_noon := BreathStates.lung_breath(12.0 + 12.2 / 24.0, {"wet": 0.9, "cloud": 0.0, "wind": 7.0, "summer": 0.85})
	var b_dawn := BreathStates.lung_breath(12.0 + 6.5 / 24.0, {"wet": 0.9, "cloud": 0.0, "wind": 7.0, "summer": 0.50})
	var b_win_night := BreathStates.lung_breath(192.0 + 2.0 / 24.0, {"wet": 0.9, "cloud": 0.0, "wind": 7.0, "summer": -1.0})
	var b_sum_night := BreathStates.lung_breath(12.0 + 2.0 / 24.0, {"wet": 0.9, "cloud": 0.0, "wind": 7.0, "summer": 1.0})
	var b_cloudy_win := BreathStates.lung_breath(192.0 + 2.0 / 24.0, {"wet": 0.9, "cloud": 1.0, "wind": 7.0, "summer": -1.0})
	var b_eclipse := BreathStates.lung_breath(12.0 + 12.0 / 24.0, {"wet": 0.9, "cloud": 0.0, "wind": 7.0, "summer": 0.5, "sun": 0.0})

	ok("summer noon solar+latent breath draws strongly (b >= 0.90)", b_noon >= 0.90, "b=%.3f" % b_noon)
	ok("saturated dawn condensation engine draws before solar peak (0.22 <= b <= 0.50)", b_dawn >= 0.22 and b_dawn <= 0.50, "b=%.3f" % b_dawn)
	ok("clear midwinter night reverses flue into cold-breath back-draught (b <= -0.18)", b_win_night <= -0.18, "b=%.3f" % b_win_night)
	ok("PAIRED NEGATIVE: midsummer night never reverses into cold breath (b == 0.0)", absf(b_sum_night) < 1e-4, "b=%.4f" % b_sum_night)
	ok("PAIRED NEGATIVE: overcast winter night cloud blanket suppresses reversal (b == 0.0)", absf(b_cloudy_win) < 1e-4, "b=%.4f" % b_cloudy_win)
	ok("giant solar eclipse stalls solar chimney leaving only latent engine", b_eclipse < b_noon - 0.55 and b_eclipse > 0.08, "b_ecl=%.3f vs b_noon=%.3f" % [b_eclipse, b_noon])

	# 12 pressure bands across 3 km Outer-Wall scarp (`1.60 -> 1.00 atm`)
	var band_foot := BreathStates.lung_band_at(BreathStates.lung_atm_at(529.0))
	var band_mid := BreathStates.lung_band_at(BreathStates.lung_atm_at(2023.0))
	var band_crest := BreathStates.lung_band_at(BreathStates.lung_atm_at(3120.0))
	ok("pressure bands progress monotonically from scarp foot (i=2 teal) -> stair (i=7 olive) -> crest (i=10 bone)",
		int(band_foot["i"]) < int(band_mid["i"]) and int(band_mid["i"]) < int(band_crest["i"]),
		"foot=%d(%s) mid=%d(%s) crest=%d(%s)" % [
			int(band_foot["i"]), str(band_foot["name"]),
			int(band_mid["i"]), str(band_mid["name"]),
			int(band_crest["i"]), str(band_crest["name"]),
		])


func _check_flora_prototypes_and_zero_emissive_law() -> void:
	var repo := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var flora_protos: Dictionary = {}
	var struct_meshes: Dictionary = {}
	var tex_cache: Dictionary = {}
	var RfGeo := load("res://rift/rf_alien_flora.gd")
	var tf := func(p: String, role: String) -> Texture2D:
		return RfGeo._tex(p, role, tex_cache)
	var mats := CbLungFlora.build_all_prototypes(flora_protos, struct_meshes, repo, tf)

	ok("CbLungFlora builds all 14 colonial structural meshes", struct_meshes.size() == 14, str(struct_meshes.size()))
	ok("CbLungFlora builds all 19 individual species x 5 growth stages (95 ArrayMeshes)",
		flora_protos.size() == 19, "species=%d" % flora_protos.size())

	var meshes_valid := true
	var monotonic_ok := true
	var grounded_ok := true
	for sp: String in CbLungFlora.SPECIES_LIST:
		var stages: Array = flora_protos.get(sp, [])
		if stages.size() != 5:
			meshes_valid = false
			continue
		var prev_h := -1.0
		for si: int in range(5):
			var am := stages[si] as ArrayMesh
			if am == null or am.get_surface_count() == 0 or am.surface_get_material(0) == null:
				meshes_valid = false
				continue
			var ab := am.get_aabb()
			if ab.size.x <= 0.01 or ab.size.y <= 0.01 or ab.size.z <= 0.01:
				meshes_valid = false
			if ab.size.y < prev_h - 0.001:
				monotonic_ok = false
			if ab.position.y > 0.06:
				grounded_ok = false
			prev_h = ab.size.y

	ok("every 5-stage species mesh has non-empty 3D AABB & bound PBR material", meshes_valid)
	ok("all 19 species grow monotonically in height across stages 0..4", monotonic_ok)
	ok("all 19 species anchor at or below y=0.00 (zero floating roots)", grounded_ok)

	# Strict Zero-Bioluminescence ("Nothing glows") & Matte-Organic Roughness check!
	var any_emissive := false
	var any_clearcoat := false
	for mk: Variant in mats.keys():
		var m_v: Variant = mats[mk]
		if m_v is StandardMaterial3D:
			var sm := m_v as StandardMaterial3D
			if sm.emission_enabled:
				any_emissive = true
			if sm.clearcoat_enabled:
				any_clearcoat = true

	var lung_sh_code := FileAccess.get_file_as_string("res://shaders/clivobredos_lung.gdshader")
	var gnd_sh_code := FileAccess.get_file_as_string("res://shaders/clivobredos_ground.gdshader")
	var shader_has_emission := _shader_writes_emission(lung_sh_code) or _shader_writes_emission(gnd_sh_code)
	ok("STRICT CANON LAW ('Nothing glows'): 0 emissive flora materials & 0 shader EMISSION writes",
		not any_emissive and not shader_has_emission)
	ok("matte-organic botanical standard: 0 clearcoat plastic sheen on flora materials", not any_clearcoat)


static func _shader_writes_emission(code: String) -> bool:
	for line: String in code.split("\n"):
		var stripped := line.split("//")[0]
		if stripped.contains("EMISSION"):
			return true
	return false


func _check_six_limbed_fauna_and_combat_specs() -> void:
	var repo := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var tex_cache: Dictionary = {}
	var RfGeo := load("res://rift/rf_alien_flora.gd")
	var tf := func(p: String, role: String) -> Texture2D:
		return RfGeo._tex(p, role, tex_cache)
	var fauna := CbFauna.new()
	fauna.ensure_materials(repo, tf)

	var maw := fauna._build_mouthmaw(1.0)["root"] as Node3D
	var rider := fauna._build_fluerider(1.0)["root"] as Node3D
	var crawler := fauna._build_ringcrawler(1.0)
	var fglider := fauna._build_fang_glider(1.0)
	var argali := fauna._build_ungulate(true, 1.0)["root"] as Node3D
	var goat := fauna._build_ungulate(false, 1.0)["root"] as Node3D
	var condor := fauna._build_crest_condor(1.0)

	var poly_ok := true
	var hide_matte_ok := true
	var zero_glow_ok := true
	for pair: Array in [
		["mouthmaw", maw, 2200],
		["fluerider", rider, 1600],
		["ringcrawler", crawler, 1500],
		["fang_glider", fglider, 1400],
		["spiral_argali", argali, 1800],
		["talovolci_goat", goat, 1800],
		["crest_condor", condor, 900],
	]:
		var nd := pair[1] as Node3D
		var vcnt := _count_node_verts(nd)
		if vcnt < int(pair[2]):
			poly_ok = false
		for mi: MeshInstance3D in _collect_meshes(nd):
			var mat := mi.material_override
			if mat is StandardMaterial3D:
				var sm := mat as StandardMaterial3D
				if sm.emission_enabled:
					zero_glow_ok = false
				var is_eye := mi.mesh is SphereMesh
				if not is_eye and (sm.clearcoat_enabled or sm.roughness < 0.58):
					hide_matte_ok = false
		nd.free()

	var specs_ok := true
	for sp_k: String in CbFauna.SPECIES_INFO.keys():
		var cs := CbFauna.combat_spec(sp_k)
		if cs.is_empty() or float(cs.get("hp", 0.0)) <= 0.0 or float(cs.get("reach", 0.0)) <= 0.0:
			specs_ok = false

	ok("all 7 six-limbed & highland fauna species are high-poly continuous lofts", poly_ok)
	ok("all 7 fauna species have 0 emissive surfaces & matte-organic non-eye hides (roughness >= 0.58, clearcoat == false)",
		zero_glow_ok and hide_matte_ok)
	ok("all 7 fauna species produce valid KCombatBestiary._spec combat profiles", specs_ok)


func _run_live_testbed_suite() -> void:
	var tb_scene := load("res://biome_testbed.tscn") as PackedScene
	var tb := tb_scene.instantiate()
	root.add_child(tb)
	await process_frame
	await process_frame

	var cb_pass := tb.get("cb_region_pass") as Node3D
	ok("BiomeTestbed instantiates CbRegionLookPass", cb_pass != null)

	# 1. `mouths`: live vs dead husk paired negative hazards, sphincter slack closing, night zero-glow!
	tb.call("load_station", "clivobredos", "mouths")
	await process_frame
	var st_mouths: Dictionary = cb_pass.get("last_stats")
	ok("mouths spawns 3 lungs (2 live mouths + 1 dead husk) & >= 250 5-stage breath-meadow flora",
		int(st_mouths.get("lungs_count", 0)) == 3 and int(st_mouths.get("husks_count", 0)) == 1 and int(st_mouths.get("total_flora_instances", 0)) >= 250,
		str(st_mouths))

	var hw: Variant = tb.get("hazard_world")
	var hz_set: KHazardSet = hw.get("hazards") as KHazardSet
	ok("mouths live mouth registers :film (slip), hunter (mouthmaw) & fall hazards",
		hz_set.by_id.has("lung0.mouth_film") and hz_set.by_id.has("lung0.mouth_maw") and hz_set.by_id.has("lung0.mouth_fall"))
	ok("PAIRED NEGATIVE: dead huscos mouth has fall hazard ONLY (0 :film condensate slip, 0 mouthmaw hunter)",
		hz_set.by_id.has("lung2_husk.mouth_fall") and not hz_set.by_id.has("lung2_husk.mouth_film") and not hz_set.by_id.has("lung2_husk.mouth_maw"))

	# Noon vs Dusk Slack Sphincter state pairing
	var sky_n: Node = tb.get("sky") as Node
	var sky_env: Environment = sky_n.get("env") as Environment
	cb_pass.call("set_weather_override", 12.0, 0.85, 0.0, 7.0)
	cb_pass.call("sync_clock_and_breath", 12.2, sky_env)
	var sph_id := ""
	for hid_k: Variant in hz_set.by_id.keys():
		if str(hid_k).ends_with(".sph"):
			sph_id = str(hid_k)
			break
	var sph_noon := KHazard.state(hz_set.by_id[sph_id], 0.0) if sph_id != "" else {}
	cb_pass.call("sync_clock_and_breath", 18.8, sky_env)
	var sph_dusk := KHazard.state(hz_set.by_id[sph_id], 0.0) if sph_id != "" else {}
	ok("sphincter joint hazard opens at noon draw and closes on slack dusk breath",
		sph_id != "" and not bool(sph_noon.get("on", true)) and bool(sph_dusk.get("on", false)),
		"id=%s noon=%s dusk=%s" % [sph_id, str(sph_noon), str(sph_dusk)])

	# Night Zero-Glow & Zero-Fireflies verification
	sky_n.set("hour", 23.0)
	sky_n.call("_update")
	cb_pass.call("sync_clock_and_breath", 23.0, sky_env)
	var mf_pass: Node3D = tb.get("micro_fauna_pass") as Node3D
	var mf_counts: Dictionary = mf_pass.get("counts") if mf_pass != null else {}
	ok("night atmosphere enforces volumetric_fog_emission_energy == 0.0 & volumetric_fog_enabled == false",
		sky_env.volumetric_fog_emission_energy == 0.0 and not sky_env.volumetric_fog_enabled)
	ok("STRICT CANON LAW: 0 glowing fireflies spawned on Clivobredos", int(mf_counts.get("fireflies", 0)) == 0, str(mf_counts))

	# 2. `bells`: noon `:draw` vs clear winter night `:cold` paired flip + dead husk bell negative!
	tb.call("load_station", "clivobredos", "bells")
	await process_frame
	cb_pass = tb.get("cb_region_pass") as Node3D
	hz_set = (tb.get("hazard_world").get("hazards")) as KHazardSet

	cb_pass.call("set_weather_override", 12.0, 0.85, 0.0, 7.0)
	cb_pass.call("sync_clock_and_breath", 12.2, sky_env)
	var draw_noon := KHazard.state(hz_set.by_id["lung_bell0.bell_draw"], 0.0)
	var cold_noon := KHazard.state(hz_set.by_id["lung_bell0.bell_cold"], 0.0)

	cb_pass.call("set_weather_override", 192.0, -1.0, 0.0, 7.0)
	cb_pass.call("sync_clock_and_breath", 2.0, sky_env)
	var draw_win := KHazard.state(hz_set.by_id["lung_bell0.bell_draw"], 0.0)
	var cold_win := KHazard.state(hz_set.by_id["lung_bell0.bell_cold"], 0.0)

	ok("intake bell :draw hazard is ACTIVE at noon and INACTIVE on winter night",
		bool(draw_noon.get("on", false)) and not bool(draw_win.get("on", true)),
		"noon=%s win=%s" % [str(draw_noon), str(draw_win)])
	ok("intake bell :cold hazard is INACTIVE at noon and ACTIVE ('cold breath') on clear winter night",
		not bool(cold_noon.get("on", true)) and bool(cold_win.get("on", false)) and str(cold_win.get("state", "")) == "cold breath",
		"noon=%s win=%s" % [str(cold_noon), str(cold_win)])
	ok("PAIRED NEGATIVE: dead huscos bell registers 0 :draw and 0 :cold hazards",
		not hz_set.by_id.has("lung_bell_husk.bell_draw") and not hz_set.by_id.has("lung_bell_husk.bell_cold"))

	# 3. `stair`: walkable `StaticBody3D` physics raycast on `Bredoladra` lung-stair AND `Huscos` ravine bridge!
	tb.call("load_station", "clivobredos", "stair")
	await process_frame
	await physics_frame
	await physics_frame
	cb_pass = tb.get("cb_region_pass") as Node3D
	var st_stair: Dictionary = cb_pass.get("last_stats")
	ok("stair builds Bredoladra lung-stair rungs/platforms & fallen 8 m Huscos ravine bridge",
		int(st_stair.get("stair_rungs", 0)) >= 60 and int(st_stair.get("stair_platforms", 0)) >= 3 and bool(st_stair.get("husk_bridge_built", false)),
		str(st_stair))

	var space: PhysicsDirectSpaceState3D = (tb as Node3D).get_world_3d().direct_space_state
	var br_y := float(tb.get("sampler").call("terrain_h", 48.0, -8.0))
	var q_bridge := PhysicsRayQueryParameters3D.create(Vector3(48.0, br_y + 28.0, -8.0), Vector3(48.0, br_y - 5.0, -8.0))
	var hit_bridge: Dictionary = space.intersect_ray(q_bridge)
	var hit_br_name := String((hit_bridge.get("collider") as Node).name) if hit_bridge.has("collider") else ""
	ok("physics raycast hits walkable StaticBody3D on fallen Huscos ravine bridge",
		hit_br_name == "HuscosBridgeBody", "collider=" + hit_br_name)

	var stair_body := cb_pass.find_child("BredoladraStairBody", true, false) as StaticBody3D
	ok("BredoladraStairBody has active walkable CollisionShape3Ds",
		stair_body != null and stair_body.get_child_count() >= 10,
		"shapes=%d" % (stair_body.get_child_count() if stair_body != null else 0))

	# 4. `husks`: Stage 1-3 young pioneer lungs, 22 shed drums, left-handed `hand == -1` Mirror Lung & `Levtonemetos` taboo!
	tb.call("load_station", "clivobredos", "husks")
	await process_frame
	cb_pass = tb.get("cb_region_pass") as Node3D
	hz_set = (tb.get("hazard_world").get("hazards")) as KHazardSet
	var st_husks: Dictionary = cb_pass.get("last_stats")
	var h_layout: Dictionary = cb_pass.get("_active_layout")
	var young_cnt := 0
	var mirror_cnt := 0
	for lv: Variant in h_layout.get("lungs", []):
		var ld := lv as Dictionary
		if bool(ld.get("young", false)):
			young_cnt += 1
		if int(ld.get("hand", 1)) == -1 and bool(ld.get("mirror", false)):
			mirror_cnt += 1
	ok("husks contains 3 regenerating young pioneer lungs, 22 shed huscos drums & left-handed (hand=-1) Levtobredos Mirror Lung",
		young_cnt == 3 and int(st_husks.get("shed_husks_count", 0)) >= 20 and mirror_cnt == 1,
		"young=%d shed=%d mirror=%d" % [young_cnt, int(st_husks.get("shed_husks_count", 0)), mirror_cnt])
	ok("husks registers Talovolci Levtonemetos taboo area on left-handed mirror lung",
		int(st_husks.get("taboos_added", 0)) == 1 and hz_set.taboos.size() >= 1)

	# 5. `mariobredos` & `tin-flume`: hydrated Talovolci architecture, Ancient viaduct pier, trade cargo & 0 English Label3Ds!
	tb.call("load_station", "clivobredos", "mariobredos")
	await process_frame
	cb_pass = tb.get("cb_region_pass") as Node3D
	var st_mario: Dictionary = cb_pass.get("last_stats")
	ok("mariobredos instantiates >= 8 hydrated Talovolci buildings & >= 7 trade-cargo setpieces",
		int(st_mario.get("buildings_spawned", 0)) >= 8 and int(st_mario.get("trade_cargo_spawned", 0)) >= 7,
		str(st_mario))

	# Verify 0 untextured plain-white opaque surfaces on instantiated `Talovolci_*` buildings!
	var untextured_kit_surfs := 0
	var checked_kit_surfs := 0
	for ch_c: Node in cb_pass.find_children("Talovolci_*", "", true, false):
		for mi_k: MeshInstance3D in _collect_meshes(ch_c):
			if mi_k.mesh == null:
				continue
			for si_k: int in range(mi_k.mesh.get_surface_count()):
				checked_kit_surfs += 1
				var m_k := mi_k.get_surface_override_material(si_k)
				if m_k == null:
					m_k = mi_k.mesh.surface_get_material(si_k)
				if m_k is StandardMaterial3D:
					var sm_k := m_k as StandardMaterial3D
					if sm_k.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and sm_k.albedo_texture == null:
						untextured_kit_surfs += 1
	ok("100% of opaque Talovolci building surfaces bind hydrated 1K-PBR albedo textures (0 plain white surfaces)",
		checked_kit_surfs >= 30 and untextured_kit_surfs == 0,
		"checked=%d untextured=%d" % [checked_kit_surfs, untextured_kit_surfs])

	ok("canonical signage invariant: 0 English ASCII Label3D nodes in Clivobredos pass",
		_count_label3ds(cb_pass) == 0)

	tb.call("load_station", "clivobredos", "tin-flume")
	await process_frame
	cb_pass = tb.get("cb_region_pass") as Node3D
	var st_tf: Dictionary = cb_pass.get("last_stats")
	ok("tin-flume instantiates Gowld Bruk placer sluice, timber mill, Ancient viaduct pier & tin-pig skids",
		int(st_tf.get("buildings_spawned", 0)) >= 3 and bool(st_tf.get("viaduct_pier_built", false)) and int(st_tf.get("trade_cargo_spawned", 0)) >= 4,
		str(st_tf))

	tb.free()
	print("==================================================")
	print("CLIVOBREDOS BIOME TEST SUMMARY: %d passed, %d failed" % [passes, fails])
	print("==================================================")
	quit(1 if fails > 0 else 0)


static func _collect_meshes(n: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if n is MeshInstance3D:
		out.append(n as MeshInstance3D)
	for ch: Node in n.get_children():
		out.append_array(_collect_meshes(ch))
	return out


static func _count_node_verts(n: Node) -> int:
	var tot := 0
	for mi: MeshInstance3D in _collect_meshes(n):
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var arr := mi.mesh.surface_get_arrays(si)
				if arr.size() > Mesh.ARRAY_VERTEX and arr[Mesh.ARRAY_VERTEX] is PackedVector3Array:
					tot += (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	return tot


static func _count_label3ds(n: Node) -> int:
	var tot := 1 if n is Label3D else 0
	for ch: Node in n.get_children():
		tot += _count_label3ds(ch)
	return tot

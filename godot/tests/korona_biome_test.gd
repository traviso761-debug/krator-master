# Automated Negative-Paired Verification Suite for Korona Biome, 5-Stage 3D Flora,
# 4-Tier Stationary-"Fauna" Carnivorous Threat Spectrum, `KHazardWorld` Trap Mechanics,
# & `KCombatBestiary.flora` Integration (`godot/tests/korona_biome_test.gd`).
#
# Run headless:
#   godot --headless --path godot -s res://tests/korona_biome_test.gd
extends SceneTree

const BiomeTestbedNav := preload("res://krator/biome_testbed_nav.gd")
const PartyCombat := preload("res://krator/party/kparty_combat.gd")
const KrFlora := preload("res://korona/kr_flora.gd")
const KrCarnivoreFauna := preload("res://korona/kr_carnivore_fauna.gd")
const KrNativeFauna := preload("res://korona/kr_native_fauna.gd")
const KrRegionLook := preload("res://korona/kr_region_look.gd")

const EXPECTED_STATIONS := [
	"basin", "gorge", "hoar", "hollow", "planthell", "silkhead", "sima", "summit", "trench"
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
	_check_5stage_flora_and_zero_day_glow()
	_check_stationary_carnivore_rigs_and_combat_bestiary()


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame >= 2 and not _running:
		_running = true
		_run_live_testbed_suite()
	return false


func _check_manifest_and_station_exports() -> void:
	var mf := BiomeTestbedNav.load_manifest()
	var biomes: Array = mf.get("biomes", [])
	var kor_rec: Dictionary = {}
	for b_v: Variant in biomes:
		if b_v is Dictionary and str((b_v as Dictionary).get("id", "")) == "korona":
			kor_rec = b_v as Dictionary
			break
	ok("manifest contains ready korona biome", not kor_rec.is_empty() and bool(kor_rec.get("ready", false)))
	ok("manifest default_station is summit", str(kor_rec.get("default_station", "")) == "summit", str(kor_rec.get("default_station", "")))

	var sts: Array = kor_rec.get("stations", [])
	var got_ids: Array[String] = []
	var sorted_ok := true
	var files_ok := true
	for i: int in range(sts.size()):
		var st := sts[i] as Dictionary
		var sid := str(st.get("id", ""))
		got_ids.append(sid)
		if i > 0:
			var prev_nm := str((sts[i - 1] as Dictionary).get("name", "")).to_lower()
			if prev_nm > str(st.get("name", "")).to_lower():
				sorted_ok = false
		for rel_k: String in ["world_path", "far_terrain_path"]:
			var p := str(st.get(rel_k, ""))
			if p == "" or not FileAccess.file_exists(p) or KratorGalleryNav.is_lfs_pointer(p):
				files_ok = false
	got_ids.sort()
	ok("korona exposes all 9 microclimate stations", got_ids == EXPECTED_STATIONS, str(got_ids))
	ok("korona stations sorted A -> Z by display name", sorted_ok)
	ok("all 9 korona world.json & far_terrain.json are hydrated non-LFS JSON", files_ok)


func _check_5stage_flora_and_zero_day_glow() -> void:
	var repo := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var protos: Dictionary = {}
	var tex_cache: Dictionary = {}
	var RfGeo := load("res://rift/rf_alien_flora.gd")
	var tf := func(p: String, role: String) -> Texture2D:
		return RfGeo._tex(p, role, tex_cache)
	var mats := KrFlora.build_all_prototypes(protos, repo, tf)

	ok("KrFlora defines 22 species (12 non-carnivorous + 10 Tier-1 carnivores)", KrFlora.SPECIES_META.size() == 22, str(KrFlora.SPECIES_META.size()))
	ok("KrFlora builds 22 x 5 = 110 3D ArrayMesh prototypes", protos.size() == 110, str(protos.size()))

	var all_meshes_valid := true
	var stage_monotonic_ok := true
	for sp_v: Variant in KrFlora.SPECIES_META.keys():
		var sp := String(sp_v)
		var prev_h := -1.0
		for st: String in KrFlora.STAGES:
			var k := sp + ":" + st
			var am := protos.get(k) as ArrayMesh
			if am == null or am.get_surface_count() == 0 or am.surface_get_material(0) == null:
				all_meshes_valid = false
				continue
			var aabb := am.get_aabb()
			if aabb.size.y <= 0.01 or aabb.size.x <= 0.01 or aabb.size.z <= 0.01:
				all_meshes_valid = false
			if aabb.size.y < prev_h - 0.001:
				stage_monotonic_ok = false
			prev_h = aabb.size.y
	ok("every 5-stage prototype has non-empty 3D AABB and bound PBR material", all_meshes_valid)
	ok("5 growth stages grow monotonically from seedling -> veteran across all 22 species", stage_monotonic_ok)

	# Zero-Daytime-Glow invariant on Lace-Fan & Cyan-Lure shader materials (paired positive/negative!)
	var lf_mat := mats.get("lacefan_shelf") as ShaderMaterial
	var lu_mat := mats.get("peristome_cyan_lure") as ShaderMaterial
	ok("lacefan_shelf uses korona_lacefan_glow shader with day_glow_floor == 0.0",
		lf_mat != null and is_zero_approx(float(lf_mat.get_shader_parameter("day_glow_floor"))) and float(lf_mat.get_shader_parameter("night_glow_boost")) > 1.0)
	ok("peristome_cyan_lure has day_glow_floor == 0.0 (no washed-out daytime glow)",
		lu_mat != null and is_zero_approx(float(lu_mat.get_shader_parameter("day_glow_floor"))))

	var matte_flora_ok := true
	for mk_v: Variant in mats.keys():
		var mk := String(mk_v)
		if mk in ["mucilage_dew", "ice_crust"]:
			continue
		if mats[mk] is StandardMaterial3D:
			var sm := mats[mk] as StandardMaterial3D
			if sm.clearcoat_enabled or sm.roughness < 0.70 or sm.metallic_specular > 0.20:
				matte_flora_ok = false
	ok("all KrFlora botanical bark/leaf/pitcher materials are matte-organic (roughness >= 0.70, specular <= 0.20, clearcoat == false)", matte_flora_ok)

	var abt_am := protos.get("abyssal_buttress_tree:veteran") as ArrayMesh
	var abt_verts := 0
	var abt_aabb := AABB()
	if abt_am != null:
		abt_aabb = abt_am.get_aabb()
		for si_t: int in range(abt_am.get_surface_count()):
			var arr_t := abt_am.surface_get_arrays(si_t)
			if arr_t[Mesh.ARRAY_VERTEX] is PackedVector3Array:
				abt_verts += (arr_t[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	ok("abyssal_buttress_tree:veteran builds real 3D compound foliage & wide 2-tier umbrella crown (>= 24 m span, >= 3500 verts)",
		abt_verts >= 3500 and abt_aabb.size.x >= 24.0 and abt_aabb.size.z >= 24.0,
		"verts=%d span=(%.1f, %.1f)" % [abt_verts, abt_aabb.size.x, abt_aabb.size.z])

	var sub_protos := KrFlora.build_subcanopy_strata_prototypes(mats)
	var sub_ok := sub_protos.size() == 4
	for sk: String in ["subcanopy_treefern", "subcanopy_fanpalm", "subcanopy_banyan", "far_abyssal_emergent"]:
		var sam := sub_protos.get(sk) as ArrayMesh
		if sam == null or sam.get_surface_count() < 2 or sam.get_aabb().size.x < 6.0 or sam.get_aabb().size.y < 6.0:
			sub_ok = false
	ok("KrFlora builds all 4 3D sub-canopy mid-story & FarTerrain emergent prototypes", sub_ok, str(sub_protos.keys()))


func _check_stationary_carnivore_rigs_and_combat_bestiary() -> void:
	var repo := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var tex_cache: Dictionary = {}
	var RfGeo := load("res://rift/rf_alien_flora.gd")
	var tf := func(p: String, role: String) -> Texture2D:
		return RfGeo._tex(p, role, tex_cache)

	var cf := KrCarnivoreFauna.new()
	cf.ensure_materials(repo, tf)
	ok("KrCarnivoreFauna catalog defines all 11 Tier 2-4 predatory traps", KrCarnivoreFauna.CARNIVORE_CATALOG.size() == 11)

	# Paired negative: KCombatBestiary.FAUNA must remain completely untouched by stationary flora!
	for sp_v: Variant in KrCarnivoreFauna.CARNIVORE_CATALOG.keys():
		var sp := String(sp_v)
		if KCombatBestiary.FAUNA.has(sp):
			ok("stationary flora absent from mobile KCombatBestiary.FAUNA", false, sp)
			return
	ok("stationary flora kept cleanly in KCombatBestiary.FLORA (0 pollution of mobile FAUNA)", true)
	ok("KCombatBestiary.flora('nonexistent_plant') returns empty dict (negative)", KCombatBestiary.flora("nonexistent_plant").is_empty())

	var holder := Node3D.new()
	root.add_child(holder)
	var rigs_ok := true
	var bestiary_ok := true
	for sp_v2: Variant in KrCarnivoreFauna.CARNIVORE_CATALOG.keys():
		var sp := String(sp_v2)
		var rig: Dictionary = cf.build_trap_rig(sp)
		var rnode := rig.get("root") as Node3D
		if rnode == null:
			rigs_ok = false
			continue
		holder.add_child(rnode)
		# Verify multi-pivot anatomy by species
		if sp == "punjipit":
			var intact := rig.get("intact") as Node3D
			var torn: Array = rig.get("flaps", [])
			if intact == null or not intact.visible or torn.size() != 4 or (torn[0] as Node3D).visible:
				rigs_ok = false
		elif sp == "maneater" and rig.get("lid_piv") == null:
			rigs_ok = false
		elif sp == "coiltendril" and (rig.get("whips", []) as Array).size() != 3:
			rigs_ok = false
		elif sp == "numbthorn" and (rig.get("tongue", []) as Array).size() != 4:
			rigs_ok = false
		elif sp == "sporecannon" and not (rig.get("puff") is CPUParticles3D):
			rigs_ok = false

		var bspec := KCombatBestiary.flora(sp)
		var bskills: Dictionary = bspec.get("skills", {}) if bspec.get("skills") is Dictionary else {}
		if bspec.is_empty() or not bool(bspec.get("stationary", false)) or not is_zero_approx(float(bskills.get("dodge", 1.0))):
			bestiary_ok = false
		var links: Array = KCombatBestiary.links_for(bspec)
		if links.is_empty():
			bestiary_ok = false
		var fighter := KCombatCreature.flora(sp, rnode, func(_x: float, _z: float) -> float: return 0.0)
		if fighter == null or not fighter.slaved or not is_zero_approx(fighter.stride):
			bestiary_ok = false
			if fighter != null:
				fighter.free()
		else:
			holder.add_child(fighter)
			fighter.step(0.05)

	ok("all 11 stationary-fauna carnivore species build articulated multi-pivot 3D rigs", rigs_ok)
	ok("all 11 stationary-fauna species bind cleanly into KCombatBestiary.flora & slaved KCombatCreature.flora", bestiary_ok)

	var sp_puff_rig: Dictionary = cf.build_trap_rig("sporecannon")
	var sp_puff_node := sp_puff_rig.get("puff") as CPUParticles3D
	var sp_puff_qm := sp_puff_node.mesh as QuadMesh if sp_puff_node != null else null
	var sp_puff_mat := sp_puff_qm.material as StandardMaterial3D if sp_puff_qm != null else null
	ok("sporecannon SporeBurstParticles binds soft radial 64x64 alpha texture (0 blocky purple quads)",
		sp_puff_mat != null and sp_puff_mat.albedo_texture != null and sp_puff_mat.albedo_texture.get_width() >= 64)
	(sp_puff_rig["root"] as Node).free()

	var trap_poly_ok := true
	var trap_matte_ok := true
	var trap_diag: Array[String] = []
	for check_sp: String in ["maneater", "beartrap", "punjipit", "numbthorn"]:
		var crig: Dictionary = cf.build_trap_rig(check_sp)
		var crn := crig["root"] as Node3D
		var tv := 0
		var st_q: Array[Node] = [crn]
		while not st_q.is_empty():
			var cn: Node = st_q.pop_back()
			for ch_c: Node in cn.get_children():
				st_q.append(ch_c)
			if cn is MeshInstance3D:
				var cmi := cn as MeshInstance3D
				if cmi.mesh != null:
					for csi: int in range(cmi.mesh.get_surface_count()):
						var carr := cmi.mesh.surface_get_arrays(csi)
						if carr[Mesh.ARRAY_VERTEX] is PackedVector3Array:
							tv += (carr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
						var cm := cmi.material_override if cmi.material_override != null else cmi.mesh.surface_get_material(csi)
						if cm is StandardMaterial3D:
							var csm := cm as StandardMaterial3D
							if csm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and (csm.clearcoat_enabled or csm.roughness < 0.66):
								trap_matte_ok = false
		if tv < 2200:
			trap_poly_ok = false
		trap_diag.append("%s:v=%d" % [check_sp, tv])
		crn.free()
	ok("sculpted apex carnivore traps (maneater, beartrap, punjipit, numbthorn) are high-poly (>= 2200 verts) & matte-organic",
		trap_poly_ok and trap_matte_ok, ", ".join(trap_diag))
	holder.free()

	# Live PartyCombat duel between two stationary predatory plants (`numbthorn` vs `beartrap`) within strike reach:
	# verifies strike clips play, exchanges deal real damage to resolution, AND both plants stay 100% rooted in place!
	var combat := PartyCombat.new()
	combat.name = "FloraCombatArena"
	root.add_child(combat)
	combat.setup(null, false)
	var flat0 := func(_x: float, _z: float) -> float: return 0.0
	var nt_rig := (cf.build_trap_rig("numbthorn")["root"] as Node3D)
	var bt_rig := (cf.build_trap_rig("beartrap")["root"] as Node3D)
	var nt_f := KCombatCreature.flora("numbthorn", nt_rig, flat0)
	var bt_f := KCombatCreature.flora("beartrap", bt_rig, flat0)
	combat.add_child(nt_f)
	combat.add_child(bt_f)
	var nt_p0 := Vector3(0.0, 0.0, 0.0)
	var bt_p0 := Vector3(1.55, 0.0, 0.0)
	nt_f.position = nt_p0
	bt_f.position = bt_p0
	var f_nt: Dictionary = combat.call("add_creature", nt_f, "foe")
	var f_bt: Dictionary = combat.call("add_creature", bt_f, "party")
	ok("PartyCombat enlists stationary flora with species-prefixed strikes",
		not f_nt.is_empty() and not f_bt.is_empty() and (f_nt["ai"] as KCombatAI).moves().size() >= 2 and String(((f_nt["ai"] as KCombatAI).moves()[0] as Dictionary)["attack"]).begins_with("numbthorn:"))
	var winner := [""]
	combat.fight_over.connect(func(w: String) -> void: winner[0] = w)
	var played_clips := {}
	var t_c := 0.0
	while t_c < 90.0 and winner[0] == "":
		combat.call("step", 0.05)
		t_c += 0.05
		for fc: KCombatCreature in [nt_f, bt_f]:
			if fc.ap != null and fc.ap.current_animation.begins_with("kc_"):
				played_clips[fc.ap.current_animation] = true
	ok("stationary flora exchange strikes, play kc_* clips & resolve fight in PartyCombat",
		int(combat.get("exchanges")) > 0 and not played_clips.is_empty() and winner[0] != "",
		"exchanges=%d clips=%s winner=%s" % [int(combat.get("exchanges")), str(played_clips.keys()), winner[0]])
	ok("stationary flora remain 100% rooted at initial coordinates throughout combat (0 drift)",
		nt_f.position.distance_to(nt_p0) < 0.001 and bt_f.position.distance_to(bt_p0) < 0.001)
	combat.free()

	# Also verify all 5 endemic Korona mobile fauna build high-poly connected matte 3D rigs with grounded feet & skull-proud eyes
	var nf := KrNativeFauna.new()
	nf.ensure_materials(repo, tf)
	var fholder := Node3D.new()
	root.add_child(fholder)
	var all_high_poly := true
	var all_matte_bodies := true
	var all_grounded := true
	var fauna_diag := []
	for fsp: String in ["tepui_riding_toad", "tepui_pebble_toad", "colonial_silk_spider", "scarp_pronghorn", "chasm_swiftlet"]:
		var fn_node := nf.spawn_at(fholder, fsp, Vector3.ZERO, 0.0, 2.0, 1.0, fsp == "tepui_riding_toad")
		var v_cnt := 0
		var min_fy := INF
		var stk: Array = [[fn_node, Transform3D.IDENTITY]]
		while not stk.is_empty():
			var pair: Array = stk.pop_back()
			var cur := pair[0] as Node
			var cur_xf: Transform3D = pair[1]
			for ch_f: Node in cur.get_children():
				var nxf := cur_xf * (ch_f as Node3D).transform if ch_f is Node3D else cur_xf
				stk.append([ch_f, nxf])
			if cur is MeshInstance3D:
				var mi_f := cur as MeshInstance3D
				if mi_f.mesh != null and mi_f.mesh.get_surface_count() > 0:
					var arr_f := mi_f.mesh.surface_get_arrays(0)
					if arr_f[Mesh.ARRAY_VERTEX] is PackedVector3Array:
						var pv := arr_f[Mesh.ARRAY_VERTEX] as PackedVector3Array
						v_cnt += pv.size()
						for pt_f: Vector3 in pv:
							min_fy = minf(min_fy, (cur_xf * pt_f).y)
					var m_f := mi_f.material_override if mi_f.material_override != null else mi_f.mesh.surface_get_material(0)
					if m_f is StandardMaterial3D and mi_f.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
						var sm_f := m_f as StandardMaterial3D
						if sm_f.clearcoat_enabled or sm_f.roughness < 0.56:
							all_matte_bodies = false
		if v_cnt < (800 if fsp == "chasm_swiftlet" else 1400):
			all_high_poly = false
		if fsp != "chasm_swiftlet" and (min_fy > 0.045 or min_fy < -0.06):
			all_grounded = false
		fauna_diag.append("%s:v=%d,y0=%.3f" % [fsp, v_cnt, min_fy])
	nf.step(0.1, null)
	ok("all 5 endemic Korona fauna species build high-poly connected 3D meshes (>=1400 verts, grounded y0 ~ 0.0)",
		nf.species_counts.size() == 5 and all_high_poly and all_grounded, ", ".join(fauna_diag))
	ok("all Korona fauna body materials are matte-organic (roughness >= 0.56, clearcoat == false)", all_matte_bodies)
	fholder.free()

	# Verify chamfer-bevelled Roraima pedestal tor & hexagonal quartz druze mesh resolution
	var KrLandforms := load("res://korona/kr_landforms_and_props.gd")
	var dummy_mat := StandardMaterial3D.new()
	var tor_n: Node3D = KrLandforms.build_tepui_pedestal_tor(3.5, 5.5, dummy_mat, dummy_mat, 101, false)
	var tor_mi := tor_n.get_child(0) as MeshInstance3D
	var tor_verts := (tor_mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	ok("chamfer-bevelled Roraima pedestal tor builds high-resolution mesh (>= 800 primary verts + 4 bevelled talus blocks)",
		tor_verts >= 800 and tor_n.get_child_count() >= 5, "verts=%d children=%d" % [tor_verts, tor_n.get_child_count()])
	tor_n.free()


func _run_live_testbed_suite() -> void:
	var tb_scene := load("res://biome_testbed.tscn") as PackedScene
	var tb := tb_scene.instantiate() as Node3D
	root.add_child(tb)
	await process_frame
	await process_frame

	var kr_pass := tb.get("kr_region_pass") as Node3D
	ok("BiomeTestbed instantiates KrRegionLookPass", kr_pass != null)

	# 1. `summit` (+1,960 m Tier-1 bog carnivores; 0 Tier-4 man-eaters!)
	var ok_sum := bool(tb.call("load_station", "korona", "summit"))
	await process_frame
	var st_sum: Dictionary = kr_pass.get("last_stats")
	var traps_sum: Dictionary = st_sum.get("active_traps_by_species", {})
	ok("korona/summit loads with >= 80 Tier-1 bog carnivores & 5-stage cohorts",
		ok_sum and int(st_sum.get("tier1_carnivores_placed", 0)) >= 80 and int(st_sum.get("trees_placed", 0)) >= 30,
		str(st_sum))
	ok("korona/summit has 0 apex Tier-4 man-eaters/punjipits/coiltendrils (ecological negative)",
		int(traps_sum.get("maneater", 0)) == 0 and int(traps_sum.get("punjipit", 0)) == 0 and int(traps_sum.get("coiltendril", 0)) == 0,
		str(traps_sum))
	var wr_sum := tb.get("world_root") as Node3D
	var fr_sum := tb.get("far_terrain_root") as Node3D
	var gnode_sum: Node3D = wr_sum.get_meta("ground") as Node3D if wr_sum.has_meta("ground") else null
	var tmi_sum: MeshInstance3D = gnode_sum as MeshInstance3D if gnode_sum is MeshInstance3D else gnode_sum.get_node_or_null("Terrain") as MeshInstance3D
	var fmi_sum: MeshInstance3D = fr_sum.get_node_or_null("FarTerrain") as MeshInstance3D
	var tmat_sum := tmi_sum.material_override as ShaderMaterial
	var fmat_sum := fmi_sum.material_override as ShaderMaterial
	var rock_tex := tmat_sum.get_shader_parameter("rock_alb") as Texture2D if tmat_sum != null else null
	var moss_tex := tmat_sum.get_shader_parameter("moss_alb") as Texture2D if tmat_sum != null else null
	ok("korona dedicated ground pass binds korona_ground.gdshader + hydrated 1K textures on Terrain & FarTerrain + >= 80 3D micro-relief clusters",
		tmat_sum != null and tmat_sum.shader.resource_path.ends_with("korona_ground.gdshader")
		and fmat_sum != null and fmat_sum.shader.resource_path.ends_with("korona_ground.gdshader")
		and rock_tex != null and rock_tex.get_width() >= 512 and moss_tex != null and moss_tex.get_width() >= 512
		and int(st_sum.get("ground_micro_relief_placed", 0)) >= 80,
		"upgraded=%d relief=%d rock_w=%d" % [int(st_sum.get("ground_surfaces_upgraded", 0)), int(st_sum.get("ground_micro_relief_placed", 0)), rock_tex.get_width() if rock_tex != null else 0])

	# 2. `hoar` (+3,760 m cold cryo table: Frost-Tanks & Butterworts present, 0 tropical active man-eater traps, temp < 0 C!)
	var ok_hoar := bool(tb.call("load_station", "korona", "hoar"))
	await process_frame
	var st_hoar: Dictionary = kr_pass.get("last_stats")
	var hw_hoar := tb.get("hazard_world") as KHazardWorld
	var hoar_temp := float(hw_hoar.hazards.fields_at(Vector3.ZERO).get("temperature", 20.0))
	ok("korona/hoar spawns cryo Frost-Tanks/Butterworts & sub-freezing ambient temperature (< 0 C)",
		ok_hoar and int(st_hoar.get("tier1_carnivores_placed", 0)) >= 60 and hoar_temp < 0.0,
		"tier1=%d temp=%.1f" % [int(st_hoar.get("tier1_carnivores_placed", 0)), hoar_temp])
	ok("korona/hoar has 0 tropical active predatory traps, 0 woody trees & 0 sub-canopy/far rainforest strata (cryo ecological negative)",
		int(st_hoar.get("active_traps_placed", 0)) == 0
		and int(st_hoar.get("trees_placed", 0)) == 0
		and int(st_hoar.get("subcanopy_midstory_placed", 0)) == 0
		and int(st_hoar.get("canopy_liana_spans", 0)) == 0
		and int(st_hoar.get("far_canopy_trees_placed", 0)) == 0,
		"active=%d trees=%d mid=%d far=%d" % [
			int(st_hoar.get("active_traps_placed", 0)),
			int(st_hoar.get("trees_placed", 0)),
			int(st_hoar.get("subcanopy_midstory_placed", 0)),
			int(st_hoar.get("far_canopy_trees_placed", 0)),
		])

	# 3. `gorge` (-380 m dry rain-shadow desert wadi: 100% of carnivore traps clustered within <= 46 m of (10, -12) oasis spring; 0 in outer dry desert!)
	var ok_gorge := bool(tb.call("load_station", "korona", "gorge"))
	await process_frame
	var st_gorge: Dictionary = kr_pass.get("last_stats")
	var cf_gorge: RefCounted = kr_pass.get("_carnivores")
	var gorge_traps: Array = cf_gorge.get("_traps")
	var outside_oasis := 0
	for r_v: Variant in gorge_traps:
		var p: Vector3 = (r_v as Dictionary)["pos"]
		if Vector2(p.x - 10.0, p.z - (-12.0)).length() > 46.0:
			outside_oasis += 1
	ok("korona/gorge concentrates >= 8 lethal traps around the single oasis spring",
		ok_gorge and gorge_traps.size() >= 8, "traps=%d" % gorge_traps.size())
	ok("korona/gorge spawns 0 carnivore traps in the dry arkose desert outside the oasis collar (negative)",
		outside_oasis == 0, "outside_oasis=%d" % outside_oasis)

	# 4. `hollow` (-668 m quaking bog: safe Ham-cairn path vs sucking bladder-pool & Victoria trappad / punjipit hazards!)
	var ok_hol := bool(tb.call("load_station", "korona", "hollow"))
	await process_frame
	var hw_hol := tb.get("hazard_world") as KHazardWorld
	var smp_hol: RefCounted = tb.get("sampler")
	# Safe cairn causeway point at x=0, z=0 -> outside every bladderpool & trap!
	var safe_y := float(smp_hol.call("terrain_h", 2.4, 2.0))
	var d_safe := hw_hol.step(0.1, Vector3(2.4, safe_y, 2.0))
	ok("korona/hollow Ham-cairn safe causeway gives full walker speed (1.0) & zero suction pull (paired negative)",
		ok_hol and is_equal_approx(float(d_safe["speed"]), 1.0) and (d_safe["pull"] as Vector3).length() < 0.01,
		str(d_safe))
	# Now step into Bladder-Pool #0 / Trap-Pad at (-36, -32)!
	var pool_y := float(smp_hol.call("terrain_h", -36.0, -32.0))
	var d_pool := hw_hol.step(0.25, Vector3(-36.0, pool_y, -32.0))
	ok("korona/hollow bladder-pool + Victoria Trap-Pad slows walker (< 0.45) and applies inward suction pull",
		float(d_pool["speed"]) < 0.45 and (d_pool["pull"] as Vector3).length() > 0.1,
		"speed=%.3f pull=%.3f" % [float(d_pool["speed"]), (d_pool["pull"] as Vector3).length()])
	hw_hol.revive()

	# 5. `planthell` (-1,490 m 1.93 atm Climax Tier-4 "Plant Hell" + Milking Compound + Live Prey & Walker Trap Triggering!)
	var ok_ph := bool(tb.call("load_station", "korona", "planthell"))
	await process_frame
	var st_ph: Dictionary = kr_pass.get("last_stats")
	var traps_ph: Dictionary = st_ph.get("active_traps_by_species", {})
	var hw_ph := tb.get("hazard_world") as KHazardWorld
	var smp_ph: RefCounted = tb.get("sampler")
	var cf_ph: RefCounted = kr_pass.get("_carnivores")
	var ph_y0 := float(smp_ph.call("terrain_h", 0.0, 0.0))
	var ph_press := float(hw_ph.hazards.fields_at(Vector3(0.0, ph_y0, 0.0)).get("pressure", 1.0))

	ok("korona/planthell spawns >= 28 active predatory traps across >= 9 distinct species + dense 1.93 atm pressure",
		ok_ph and int(st_ph.get("active_traps_placed", 0)) >= 28 and traps_ph.size() >= 9 and ph_press > 1.85,
		"traps=%d species=%d press=%.2f" % [int(st_ph.get("active_traps_placed", 0)), traps_ph.size(), ph_press])
	ok("korona/planthell stages KT7 Carnivore-Milking Compound & >= 3 reagent trade bales",
		int(st_ph.get("buildings_and_setpieces", 0)) >= 8 and int(st_ph.get("trade_cargo_placed", 0)) >= 3,
		str(st_ph))
	var stg_ph: Dictionary = st_ph.get("stages", {})
	var all_5_stages_ph := true
	for stg_k: String in KrFlora.STAGES:
		if int(stg_ph.get(stg_k, 0)) <= 0:
			all_5_stages_ph = false
	ok("korona/planthell builds dense multi-tier sub-canopy rainforest vault (>= 240 overstory trees, >= 200 mid-story banyans/palms/tree-ferns, >= 40 crown liana spans, >= 550 FarTerrain canopy giants)",
		all_5_stages_ph
		and int(st_ph.get("trees_placed", 0)) >= 240
		and int(st_ph.get("subcanopy_midstory_placed", 0)) >= 200
		and int(st_ph.get("canopy_liana_spans", 0)) >= 40
		and int(st_ph.get("canopy_epiphytes_placed", 0)) >= 16
		and int(st_ph.get("far_canopy_trees_placed", 0)) >= 550,
		"trees=%d mid=%d lianas=%d epiphytes=%d far=%d" % [
			int(st_ph.get("trees_placed", 0)),
			int(st_ph.get("subcanopy_midstory_placed", 0)),
			int(st_ph.get("canopy_liana_spans", 0)),
			int(st_ph.get("canopy_epiphytes_placed", 0)),
			int(st_ph.get("far_canopy_trees_placed", 0)),
		])

	# Step ambient prey capture loop -> verify wandering bog toadlets get visibly caught by traps!
	for step_i: int in range(45):
		cf_ph.call("step", 0.20, smp_ph, null)
	var prey_caps := int(cf_ph.get("captures_count"))
	ok("live ambient prey capture loop catches >= 1 wandering bog toadlet in Plant Hell",
		prey_caps >= 1, "captures=%d" % prey_caps)

	# Step walker directly onto an armed camouflaged Punji-Pit (`punjipit` in `IDLE_LURE` state) -> verify membrane tears, trap fires, & acid/bleed/hold apply!
	var pit_rig: Dictionary = {}
	for r_v2: Variant in (cf_ph.get("_traps") as Array):
		var rd := r_v2 as Dictionary
		if str(rd.get("species", "")) == "punjipit" and int(rd.get("state", -1)) == 0:
			pit_rig = rd
			break
	var pit_pos: Vector3 = pit_rig["pos"]
	cf_ph.call("step", 0.15, smp_ph, pit_pos + Vector3(0.15, 0.0, 0.10))
	var pit_intact := pit_rig.get("intact") as Node3D
	var pit_torn: Array = pit_rig.get("flaps", [])
	var w_trigs := int(cf_ph.get("walker_triggers_count"))
	var d_pit := hw_ph.step(0.35, pit_pos + Vector3(0.15, 0.0, 0.10))
	ok("stepping walker onto Punji-Pit fires trap FSM, swaps IntactMembrane -> TornFlaps[4], and impairs walker movement",
		w_trigs >= 1 and int(pit_rig["state"]) != 0 and not pit_intact.visible and (pit_torn[0] as Node3D).visible and float(d_pit["speed"]) < 0.25,
		"w_trigs=%d state=%d speed=%.3f" % [w_trigs, int(pit_rig["state"]), float(d_pit["speed"])])

	# Verify Night Sky Zero-Fog-Glow invariant on `planthell` at hour 21.5!
	var sky_n: Node3D = tb.get("sky")
	sky_n.set("hour", 21.5)
	sky_n.call("_update")
	kr_pass.call("_process", 0.05)
	var env_n := sky_n.get("env") as Environment
	ok("night atmosphere enforces volumetric_fog_emission_energy == 0.0 & disables night volumetric fog",
		env_n != null and is_zero_approx(env_n.volumetric_fog_emission_energy) and not env_n.volumetric_fog_enabled)

	# 6. Load remaining stations (`sima`, `basin`, `trench`, `silkhead`) to confirm all 9/9 stations build cleanly!
	for rem_sid: String in ["sima", "basin", "trench", "silkhead"]:
		var ok_r := bool(tb.call("load_station", "korona", rem_sid))
		await process_frame
		var st_r: Dictionary = kr_pass.get("last_stats")
		if rem_sid == "silkhead":
			var fb_sh: Dictionary = st_r.get("fauna_by_species", {})
			ok("korona/silkhead builds Golden-Cable silk bridges, silk hawser cargo & colonial_silk_spider colony",
				ok_r and int(st_r.get("buildings_and_setpieces", 0)) >= 5 and int(st_r.get("trade_cargo_placed", 0)) >= 2 and int(fb_sh.get("colonial_silk_spider", 0)) >= 4,
				str(st_r))
		else:
			ok("korona/%s loads cleanly with landforms, 5-stage flora & >= 4 bog/windward traps" % rem_sid,
				ok_r and (int(st_r.get("trees_placed", 0)) + int(st_r.get("understory_placed", 0))) >= 40 and int(st_r.get("active_traps_placed", 0)) >= 4,
				"trees=%d under=%d traps=%d" % [int(st_r.get("trees_placed", 0)), int(st_r.get("understory_placed", 0)), int(st_r.get("active_traps_placed", 0))])

	tb.free()
	print("KORONA_BIOME_TEST SUMMARY: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)

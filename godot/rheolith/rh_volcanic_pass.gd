extends Node3D
## RHEOLITH MINERAL-SILOXANE BIOSPHERE & VOLCANIC PLUMBING PASS (`godot/rheolith/rh_volcanic_pass.gd`).
##
## Integrates Krator's canonical Four-Day panspermia mineral-and-polysiloxane biosphere (`biomes/rheolith/PLAN.md`,
## `180-550 C` dry vitriolic fumarole & sub-crust window, **strictly zero bioluminescence**) across the standalone
## `rheolith/throat` showcase AND all volcanic & ring-fault hydrothermal biomes (`throne`, `firebliss`, `godthrone`,
## `twins`, `geyser`, `nwbay`):
##
##   1. DETERMINISTIC `RHEO_PHYS` GDSCRIPT TWIN:
##      - `window_at(temp_c, water_activity, acid_ph)` (`180-550 C`, `aw < 0.15`, `pH <= 3.8` -> `active`)
##      - `choke(vent_rec, t_hours, doses)` (`blowout`, `salted-surge`, `poisoned`, `gagged`, `throttled`, `open`)
##      - `buoyancy(crust_age_days, reef_cover, doses)` (`180 Hz` bronze bell-ring vs `55 Hz` foundering knock)
##      - `seal(crack_rec, t_hours, doses)` (`sealed01`, `gasLeakK`, `brittle`)
##      - `byproduct_at(...)` & `ranj_viability(...)` (volatile cyclic-methylsiloxane / selenium fruiting link)
##
##   2. FOUR LIVE SUBSURFACE GUILDS (placed strictly where `window_at(...).viable == true`):
##      - `chokecoral` (5-fluted inward-curving kalsilite-zeolite chimney baffles)
##      - `wirevein`   (Seebeck thermoelectric silver-bismuth-telluride dendritic needle fans)
##      - `foamreef`   (closed-cell hexagonal zeolite gas-vesicle crust-buoyancy keels)
##      - `fluxcreeper`(motile 6-lobed siloxane heterotroph cushions secreting `HF`/`SiF4` flux)
##
##   3. ALL EIGHT SURFACE BYPRODUCTS (strictly non-emissive 1K PBR + dielectric oxide sheen):
##      - `staregg`     (split mullite volcanic bomb + 5-fold spiral bronze-violet `GeSe` core)
##      - `throatcollar`(6-fold spiral-ribbed hexagonal zeolite sinter chimney ring)
##      - `bismuthnest` (silver-bismuth-telluride whisker fans + abiotic stepped rainbow bismuth hoppers)
##      - `scarplug`    (dark-amber conchoidal siloxane fracture callus / `roddo`)
##      - `bellblister` (blue-tarnished buoyant pahoehoe dome over Foam-Reef gas keel)
##      - `combplate`   (ultralight hexagonal-celled shed zeolite raft-slag)
##      - `throatskin`  (live steam-fluttering amber siloxane sheets >110 C + brittle grey shards downslope)
##      - `etchhalo`    (snow-white `SiF4` silica frost + blood-red native selenium rime)
##
##   4. REAGENTS, RIGS, TRADE GOODS & `KHAZARD`S:
##      - All 4 canonical reagents (`gagCake`, `fluxSalt`, `heavyDross`, `vitriolBath` keeping-flask retort),
##      - Real `.glb` station rigs & cargo (`andaru_rheolith_fume_condenser_rig.glb`,
##        `throne_fumarole_ranj_steam_kiln_rig.glb`, `seer_bismuth_anomaly_pendulum_shrine_rig.glb`,
##        `throne_wild_ranj_resin_fardel.glb`, `sulfur_block_stack.glb`, `zeijani_silbaru_silver_tuff_coffer.glb`),
##      - `heat`, `acid`, and `crust` `KHazard` volumes.

const KRand := preload("res://tests/rand/krand.gd")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")

const RHEOLITH_STATIONS := {
	"rheolith/throat": "breached_throat",
	"rheolith/blister-bench": "blister_bench",
	"throne/rift-vents": "fissure_throat",
	"throne/caldera-rim": "caldera_ring",
	"throne/lava-tube": "tube_hot_reach",
	"throne/shoulder-flows": "flow_bench",
	"throne/kipuka-frontier": "kipuka_ranj",
	"throne/blast": "phreatic_blowout",
	"throne/geyser-spice-isle": "ring_fault_ranj",
	"throne/ash-plume": "ballistic_apron",
	"firebliss/glen": "solfatara_wild",
	"firebliss/mons": "crater_xenoliths",
	"firebliss/glass": "dome_scarplugs",
	"godthrone/summit": "high_caldera",
	"godthrone/tube": "high_tube_reach",
	"godthrone/scarp": "scarp_fissures",
	"twins/trap-red-cistern": "cistern_crust",
	"twins/route-b-brimstone-tarn": "brimstone_vents",
	"geyser/corona": "geyser_nozzles",
	"geyser/basin": "geyser_nozzles",
	"geyser/steampits": "geyser_nozzles",
	"nwbay/stacks-jetty": "hykkousoi_mulch",
}

var _root: Node3D = null
var _assets_ready := false
var _tex_cache := {}
var _gltf_cache := {}
var _mats := {}
var _protos := {}

var _active_key := ""
var _active_subkind := ""
var _flutter_skins: Array[Node3D] = []
var _flutter_phases := PackedFloat32Array()
var _flutter_base_bas: Array[Basis] = []
var _steam_wisps: Array[Node3D] = []
var _throat_jaws: Array[Node3D] = []
var _throat_creepers: Array[Node3D] = []
var _throat_frosts: Array[Node3D] = []

var reagent_mode := "natural" # "natural" | "gag" | "salt" | "dross"
var _doses := {"gagCake": 0.0, "fluxSalt": 0.0, "heavyDross": 0.0}
var _t_hours := 0.6
var _throat_state := {}
var last_stats := {}


static func handles_station(biome_id: String, station_id: String) -> bool:
	return RHEOLITH_STATIONS.has(biome_id + "/" + station_id)


# ==============================================================================
# 1. PURE `RHEO_PHYS` ARITHMETIC (`biomes/rheolith/src/40-rheolith-phys.js` TWIN)
# ==============================================================================

static func _sm(a: float, b: float, x: float) -> float:
	if absf(b - a) < 1e-6:
		return 1.0 if x >= b else 0.0
	var t := clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func window_at(temp_c: float, water_activity := 0.05, acid_ph := 1.0) -> Dictionary:
	if temp_c > 600.0:
		return {"viable": false, "state": "calcined", "k": 0.0, "tempC": temp_c, "waterActivity": water_activity, "acidPh": acid_ph}
	if temp_c < 140.0 and water_activity >= 0.25:
		return {"viable": false, "state": "hydrolysed", "k": 0.0, "tempC": temp_c, "waterActivity": water_activity, "acidPh": acid_ph}
	if temp_c >= 180.0 and temp_c <= 550.0 and water_activity < 0.15 and acid_ph <= 3.8:
		var kt := (0.18 + 0.82 * _sm(180.0, 310.0, temp_c)) if temp_c <= 310.0 else (0.18 + 0.82 * _sm(550.0, 310.0, temp_c))
		var kw := 1.0 - 0.85 * _sm(0.05, 0.15, water_activity)
		var kp := 1.0 if acid_ph <= 1.5 else (1.0 - 0.85 * _sm(1.5, 3.8, acid_ph))
		var k := clampf(kt * kw * kp, 0.02, 1.0)
		return {"viable": true, "state": "active", "k": k, "tempC": temp_c, "waterActivity": water_activity, "acidPh": acid_ph}
	if temp_c > 550.0:
		return {"viable": false, "state": "scorched", "k": 0.0, "tempC": temp_c, "waterActivity": water_activity, "acidPh": acid_ph}
	if water_activity >= 0.25:
		return {"viable": false, "state": "hydrolysed", "k": 0.0, "tempC": temp_c, "waterActivity": water_activity, "acidPh": acid_ph}
	return {"viable": false, "state": "vitrified", "k": 0.0, "tempC": temp_c, "waterActivity": water_activity, "acidPh": acid_ph}


static func choke(vent_rec: Dictionary, t_hours: float, doses: Dictionary) -> Dictionary:
	var t := maxf(0.0, t_hours)
	var ap0 := clampf(float(vent_rec.get("aperture", 0.48)), 0.02, 1.0)
	var p0 := clampf(float(vent_rec.get("pressure", 0.18)), 0.0, 1.5)
	var heat_mw := float(vent_rec.get("heatMW", 12.0))
	var temp_c := float(vent_rec.get("tempC", 340.0))
	var graze := float(vent_rec.get("graze", 0.2))
	var gag := maxf(0.0, float(doses.get("gagCake", 0.0)))
	var salt := maxf(0.0, float(doses.get("fluxSalt", 0.0)))
	var dross := maxf(0.0, float(doses.get("heavyDross", 0.0)))
	var win := window_at(temp_c, 0.04, 1.1)
	var live_k := (float(win["k"]) if bool(win["viable"]) else 0.0) * exp(-2.4 * dross)
	var grow := live_k * (0.04 + 0.44 * gag) * (1.0 - exp(-t / 4.5))
	var rot := (0.62 * salt + 0.04 * live_k * graze) * (1.0 - exp(-t / 0.16))
	var ap_raw := clampf(ap0 - grow + rot, 0.02, 1.0)
	var p_build := (p0 + (heat_mw / 12.0) * (0.26 - ap_raw) * 0.082 * t) if ap_raw < 0.24 else (p0 * exp(-t * (ap_raw - 0.18) * 1.6))
	if p_build >= 1.0:
		return {"aperture": 0.92, "pressure": p_build, "periodScale": 0.45, "heightScale": 2.45, "state": "blowout", "blast": true, "frost": clampf(0.35 + 0.5 * salt, 0.0, 1.0)}
	var primed := ap0 < 0.34 or gag > 0.2 or p0 > 0.34
	if salt >= 0.25 and primed and t >= 0.04 and t <= 1.5:
		var head := clampf(p0 + 0.48 * gag + 0.35 * (1.0 - ap0), 0.35, 1.2)
		return {"aperture": clampf(ap_raw + 0.34, 0.46, 0.96), "pressure": head, "periodScale": 0.5, "heightScale": 1.6 + 0.8 * clampf(head, 0.0, 1.0), "state": "salted-surge", "blast": true, "frost": clampf(0.55 + 0.45 * salt, 0.0, 1.0)}
	if dross >= 0.45 and live_k < 0.35:
		return {"aperture": ap_raw, "pressure": clampf(p_build, 0.0, 0.99), "periodScale": clampf(0.75 / maxf(0.14, ap_raw), 0.7, 3.6), "heightScale": clampf(0.7 + 0.4 * (1.0 - ap_raw), 0.65, 1.3), "state": "poisoned", "blast": false, "frost": clampf(0.15 * salt, 0.0, 1.0)}
	if ap_raw < 0.08:
		return {"aperture": ap_raw, "pressure": clampf(p_build, 0.0, 0.99), "periodScale": 8.0, "heightScale": 0.0, "state": "gagged", "blast": false, "frost": clampf(0.18 * salt, 0.0, 1.0)}
	var throttled := ap_raw < 0.34
	return {
		"aperture": ap_raw,
		"pressure": clampf(p_build, 0.0, 0.99),
		"periodScale": clampf(0.66 / maxf(0.12, ap_raw), 0.65, 4.2),
		"heightScale": clampf(0.76 + 0.58 * (1.0 - ap_raw), 0.76, 1.58),
		"state": "throttled" if throttled else "open",
		"blast": false,
		"frost": clampf(0.85 * salt + 0.45 * graze, 0.0, 1.0),
	}


static func buoyancy(crust_age_days: float, reef_cover: float, doses: Dictionary) -> Dictionary:
	var age := maxf(0.25, crust_age_days)
	var cover0 := clampf(reef_cover, 0.0, 1.0)
	var salt := maxf(0.0, float(doses.get("fluxSalt", 0.0)))
	var dross := maxf(0.0, float(doses.get("heavyDross", 0.0)))
	var hours := maxf(0.0, float(doses.get("hours", 12.0)))
	var h0 := 0.075 * sqrt(age)
	var abio := clampf(1.0 - 0.62 * _sm(28.0, 95.0, age), 0.32, 1.0)
	var eff_cover := clampf(cover0 * exp(-hours / 8.5 * (1.35 * salt + 1.15 * dross)), 0.0, 1.0)
	var weight_k := clampf(1.0 - 0.46 * dross, 0.35, 1.0)
	var load_kg := maxf(12.0, 220.0 * h0 * abio * weight_k * (1.0 + 2.5 * eff_cover))
	var pitch_hz := int(round(55.0 + 125.0 * eff_cover * clampf(h0 / 0.34, 0.65, 1.12)))
	var st := "buoyant" if eff_cover >= 0.45 else ("foundering" if load_kg < 105.0 else "thin")
	return {"effCover": eff_cover, "thicknessM": h0 * (1.0 + 0.45 * eff_cover), "loadKg": load_kg, "ringPitchHz": pitch_hz, "state": st}


static func byproduct_at(dist_m: float, temp_c: float, wind_dot := 0.0, recent_flux := 0.0, slope := 0.2, crust := 0.0) -> Dictionary:
	var d := maxf(0.0, dist_m)
	var w := clampf(wind_dot, -1.0, 1.0)
	var fl := clampf(recent_flux, 0.0, 1.0)
	var sl := clampf(slope, 0.0, 1.0)
	var cr := clampf(crust, 0.0, 1.0)
	return {
		"throatcollar": _sm(6.5, 1.0, d) * _sm(85.0, 195.0, temp_c),
		"throatskin": _sm(1.4, 3.4, d) * _sm(15.0, 6.0, d) * _sm(75.0, 130.0, temp_c) * _sm(290.0, 225.0, temp_c),
		"etchhalo": _sm(16.0, 2.2, d) * _sm(0.18, 0.55, fl),
		"bismuthnest": _sm(18.0, 2.5, d) * _sm(115.0, 220.0, temp_c) * (0.35 + 0.65 * _sm(0.22, 0.65, sl)),
		"scarplug": _sm(32.0, 4.5, d) * _sm(60.0, 155.0, temp_c) * (0.38 + 0.62 * _sm(0.2, 0.6, sl)),
		"bellblister": cr * _sm(0.75, 0.2, fl),
		"combplate": cr * (0.35 + 0.65 * _sm(0.15, 0.65, fl)),
		"staregg": _sm(10.0, 26.0, d) * _sm(280.0, 55.0, d) * (0.28 + 0.72 * clampf(0.5 + 0.5 * w, 0.0, 1.0)),
	}


static func ranj_viability(throat_temp_c: float, throat_dist_m: float, zeolite_mulch := 0.0, rain_mm := 1050.0) -> Dictionary:
	var src := window_at(throat_temp_c, 0.04, 1.2)
	if not bool(src["viable"]):
		return {"fruiting": false, "vapour01": 0.0}
	var reach := 85.0 + 195.0 * clampf(zeolite_mulch, 0.0, 1.0)
	var wash := 1.0 - 0.78 * _sm(1850.0, 3400.0, rain_mm) * (1.0 - 0.82 * clampf(zeolite_mulch, 0.0, 1.0))
	var vap := clampf(float(src["k"]) * exp(-maxf(0.0, throat_dist_m) / reach) * wash, 0.0, 1.0)
	return {"fruiting": vap >= 0.22, "vapour01": vap}


# ==============================================================================
# 2. LIFECYCLE, 1K PBR MATERIALS & CANONICAL PROCEDURAL GEOMETRY
# ==============================================================================

func _ready() -> void:
	_root = Node3D.new()
	_root.name = "RheolithVolcanicPass"
	add_child(_root)
	set_process(true)


func _exit_tree() -> void:
	for v_n: Variant in _gltf_cache.values():
		if is_instance_valid(v_n) and v_n is Node and (v_n as Node).get_parent() == null:
			(v_n as Node).free()
	_gltf_cache.clear()
	_tex_cache.clear()
	_mats.clear()
	_protos.clear()


func clear_pass() -> void:
	_active_key = ""
	_active_subkind = ""
	_flutter_skins.clear()
	_flutter_phases = PackedFloat32Array()
	_flutter_base_bas.clear()
	_steam_wisps.clear()
	_throat_jaws.clear()
	_throat_creepers.clear()
	_throat_frosts.clear()
	if _root != null:
		for ch: Node in _root.get_children():
			_root.remove_child(ch)
			ch.free()
		_root.visible = false


func set_reagent_mode(mode_name: String) -> Dictionary:
	reagent_mode = mode_name
	match mode_name:
		"gag":
			_doses = {"gagCake": 1.35, "fluxSalt": 0.0, "heavyDross": 0.0}
			_t_hours = 8.5
		"salt":
			_doses = {"gagCake": 0.45, "fluxSalt": 0.92, "heavyDross": 0.0}
			_t_hours = 0.22
		"dross":
			_doses = {"gagCake": 0.1, "fluxSalt": 0.0, "heavyDross": 1.20}
			_t_hours = 2.5
		_:
			reagent_mode = "natural"
			_doses = {"gagCake": 0.0, "fluxSalt": 0.0, "heavyDross": 0.0}
			_t_hours = 0.6
	_throat_state = choke({"aperture": 0.46, "pressure": 0.22, "heatMW": 15.0, "tempC": 380.0, "graze": 0.15}, _t_hours, _doses)
	sync_now()
	return _throat_state


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	return RfGeo._tex(abs_path, role, _tex_cache)


func _load_glb_template(res_path: String) -> Node3D:
	if _gltf_cache.has(res_path):
		return _gltf_cache[res_path]
	var abs_p := ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_p) or KratorGalleryNav.is_lfs_pointer(abs_p):
		_gltf_cache[res_path] = null
		return null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	st.base_path = abs_p.get_base_dir()
	if doc.append_from_file(abs_p, st) != OK:
		_gltf_cache[res_path] = null
		return null
	var root := doc.generate_scene(st) as Node3D
	if root != null:
		_strip_emissive_recursive(root)
	_gltf_cache[res_path] = root
	return root


static func _strip_emissive_recursive(n: Node) -> void:
	var to_drop: Array[Node] = []
	for ch0: Node in n.get_children():
		var cl := ch0.name.to_lower()
		if cl.ends_with("-convcolonly") or cl.ends_with("-colonly") or cl.contains("_convcolonly"):
			to_drop.append(ch0)
	for dn: Node in to_drop:
		n.remove_child(dn)
		dn.free()
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.mesh != null:
			for si: int in mi.mesh.get_surface_count():
				var m := mi.mesh.surface_get_material(si)
				if m is StandardMaterial3D:
					(m as StandardMaterial3D).emission_enabled = false
		if mi.material_override is StandardMaterial3D:
			(mi.material_override as StandardMaterial3D).emission_enabled = false
	for ch: Node in n.get_children():
		_strip_emissive_recursive(ch)


func _spawn_glb(parent: Node3D, res_path: String, pos: Vector3, yaw_rad: float, scale_u := 1.0) -> Node3D:
	var tpl := _load_glb_template(res_path)
	if tpl == null:
		return null
	var inst := tpl.duplicate() as Node3D
	if inst == null:
		return null
	inst.transform = Transform3D(Basis(Vector3.UP, yaw_rad).scaled(Vector3.ONE * scale_u), pos)
	parent.add_child(inst)
	return inst


func _ensure_assets() -> void:
	if _assets_ready:
		return
	_assets_ready = true
	var lib_dir := _repo_root() + "/core/materials/library/"
	var tf := Callable(self, "_tex")

	# Strictly non-emissive 1K PBR mineral-siloxane & dielectric-oxide materials (`PLAN.md` §5: zero bioluminescence!)
	_mats["zeolite_sinter"] = OhFauna.make_pbr(lib_dir + "stone.geyserite", tf, Color(0.82, 0.78, 0.68), 0.80, 0.03, Vector3(0.75, 0.75, 0.75), true)
	_mats["flux_creeper"] = OhFauna.make_pbr(lib_dir + "organic.crust.thermal", tf, Color(0.62, 0.27, 0.13), 0.42, 0.06, Vector3(0.95, 0.95, 0.95), true)
	_mats["siloxane_skin_live"] = OhFauna.make_pbr(lib_dir + "organic.pleat.skin", tf, Color(0.82, 0.65, 0.40), 0.44, 0.04, Vector3(1.1, 1.1, 1.1), false)
	(_mats["siloxane_skin_live"] as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats["siloxane_skin_shard"] = OhFauna.make_pbr(lib_dir + "mineral.sinter.opaline", tf, Color(0.62, 0.59, 0.53), 0.56, 0.05, Vector3(1.2, 1.2, 1.2), false)
	(_mats["siloxane_skin_shard"] as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats["scar_plug"] = OhFauna.make_pbr(lib_dir + "mineral.sinter.opaline", tf, Color(0.30, 0.18, 0.10), 0.22, 0.08, Vector3(0.9, 0.9, 0.9), true)
	_mats["mullite_shell"] = OhFauna.make_pbr(lib_dir + "rock.basalt", tf, Color(0.20, 0.18, 0.16), 0.86, 0.05, Vector3(0.85, 0.85, 0.85), true)
	(_mats["mullite_shell"] as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED

	# Dielectric / metallic oxide thin-film sheen (`GeSe` bronze-violet & `Bi2Te3`/`Bi2O3` peacock gold-blue, zero emission!)
	var gese := OhFauna.make_pbr(lib_dir + "mineral.sinter.opaline", tf, Color(0.66, 0.54, 0.72), 0.20, 0.88, Vector3(1.4, 1.4, 1.4), false)
	gese.clearcoat_enabled = true
	gese.clearcoat = 0.82
	gese.clearcoat_roughness = 0.16
	_mats["gese_metal_irid"] = gese

	var bism := OhFauna.make_pbr(lib_dir + "mineral.sinter.opaline", tf, Color(0.62, 0.74, 0.84), 0.18, 0.92, Vector3(1.6, 1.6, 1.6), false)
	bism.clearcoat_enabled = true
	bism.clearcoat = 0.88
	bism.clearcoat_roughness = 0.14
	_mats["bismuth_hopper"] = bism

	var blist := OhFauna.make_pbr(lib_dir + "rock.basalt.vesicular", tf, Color(0.24, 0.22, 0.25), 0.88, 0.02, Vector3(0.95, 0.95, 0.95), true)
	blist.metallic_specular = 0.14
	blist.clearcoat_enabled = false
	_mats["bell_blister"] = blist

	_mats["etch_frost"] = OhFauna.make_pbr(lib_dir + "stone.geyserite", tf, Color(0.95, 0.94, 0.91), 0.90, 0.0, Vector3(1.1, 1.1, 1.1), true)
	_mats["selenium_rime"] = OhFauna.make_pbr(lib_dir + "stone.geyserite", tf, Color(0.66, 0.15, 0.10), 0.84, 0.04, Vector3(1.1, 1.1, 1.1), true)

	# Reagents & Vitriol Keeping-Flask Retort materials
	_mats["gag_cake"] = OhFauna.make_pbr(lib_dir + "stone.geyserite", tf, Color(0.76, 0.58, 0.16), 0.82, 0.14, Vector3(1.4, 1.4, 1.4), true)
	_mats["flux_salt"] = OhFauna.make_pbr(lib_dir + "mineral.sinter.opaline", tf, Color(0.88, 0.90, 0.96), 0.48, 0.04, Vector3(1.4, 1.4, 1.4), true)
	_mats["heavy_dross"] = OhFauna.make_pbr(lib_dir + "rock.basalt", tf, Color(0.32, 0.34, 0.38), 0.44, 0.72, Vector3(1.2, 1.2, 1.2), true)
	var glass_m := StandardMaterial3D.new()
	glass_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_m.albedo_color = Color(0.76, 0.84, 0.78, 0.36)
	glass_m.roughness = 0.08
	glass_m.metallic = 0.12
	_mats["retort_glass"] = glass_m
	var vit_m := StandardMaterial3D.new()
	vit_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vit_m.albedo_color = Color(0.74, 0.68, 0.22, 0.78)
	vit_m.roughness = 0.16
	_mats["hot_vitriol"] = vit_m
	_mats["brass_frame"] = OhFauna.make_pbr(lib_dir + "rock.basalt", tf, Color(0.68, 0.52, 0.24), 0.34, 0.85, Vector3(1.0, 1.0, 1.0), true)

	var wisp_img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for py_i: int in 64:
		for px_i: int in 64:
			var dx_p := (float(px_i) - 31.5) / 31.5
			var dy_p := (float(py_i) - 31.5) / 31.5
			var a_p := pow(clampf(1.0 - sqrt(dx_p * dx_p + dy_p * dy_p), 0.0, 1.0), 2.2)
			wisp_img.set_pixel(px_i, py_i, Color(1.0, 1.0, 1.0, a_p))
	var wisp_tex := ImageTexture.create_from_image(wisp_img)

	var wisp_m := StandardMaterial3D.new()
	wisp_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wisp_m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	wisp_m.albedo_color = Color(0.92, 0.93, 0.88, 0.24)
	wisp_m.albedo_texture = wisp_tex
	wisp_m.roughness = 1.0
	wisp_m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	wisp_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats["acid_steam"] = wisp_m

	# Build canonical prototype `ArrayMesh`es matching `biomes/rheolith/src/50-rheolith-species.js`
	_protos["chokecoral"] = _build_choke_coral_mesh()
	_protos["wirevein"] = _build_wire_fan_mesh(9, 1.9, 0.88)
	_protos["foamreef"] = _build_hex_comb_mesh(2, 0.14, 0.16, _mats["zeolite_sinter"])
	_protos["fluxcreeper"] = _build_crust_pad_mesh(6, 0.18, 0.12, 0.22, _mats["flux_creeper"])
	_protos["staregg_shell"] = _build_egg_shell_mesh()
	_protos["staregg_core"] = _build_egg_core_mesh()
	_protos["throatcollar"] = _build_throat_collar_mesh()
	_protos["bismuthwire"] = _build_wire_fan_mesh(11, 2.3, 1.0)
	_protos["bismuth_hopper"] = _build_abiotic_bismuth_hopper_mesh()
	_protos["scarplug"] = _build_scar_plug_mesh()
	_protos["bellblister"] = _build_blister_dome_mesh()
	_protos["combplate"] = _build_hex_comb_mesh(2, 0.13, 0.11, _mats["zeolite_sinter"])
	_protos["throatskin_live"] = _build_throat_skin_mesh(_mats["siloxane_skin_live"])
	_protos["throatskin_shard"] = _build_throat_skin_mesh(_mats["siloxane_skin_shard"])
	_protos["etchfrost"] = _build_crust_pad_mesh(7, 0.16, 0.07, 0.20, _mats["etch_frost"])
	_protos["selrime"] = _build_crust_pad_mesh(5, 0.20, 0.08, 0.20, _mats["selenium_rime"])


func _build_choke_coral_mesh() -> ArrayMesh:
	var B := RfGeo._new_buf()
	for k: int in 5:
		var a0 := float(k) / 5.0 * TAU + float(k) * 0.11
		var rad := 0.0 if k == 0 else (0.14 + 0.03 * float(k % 2))
		var h := 0.62 + 0.07 * float(k % 3)
		var lean := 0.18 + 0.04 * float(k % 2)
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		var cols: Array[Color] = []
		for j: int in 8:
			var t := float(j) / 7.0
			var y := -0.24 + t * (h + 0.24)
			var vt := maxf(0.0, float(j - 1) / 6.0)
			var bend := sin(vt * PI * 0.85) * lean
			var rr := rad * (0.85 + 0.15 * vt) + bend
			pts.append(Vector3(cos(a0) * rr, y, sin(a0) * rr))
			rads.append(0.14 * (1.0 - 0.54 * t) * (0.88 + 0.18 * sin(t * 9.0)))
			cols.append(Color(0.78, 0.74, 0.65).lerp(Color(0.90, 0.86, 0.78), t))
		RfGeo._add_tube(B, pts, rads, cols, 10, 1.2, 0.4, 1.0, 0.45, a0, 5, 0.22, true)
	var am := RfGeo._commit_mesh(B, false)
	am.surface_set_material(0, _mats["zeolite_sinter"])
	return am


func _build_wire_fan_mesh(branches: int, spread: float, len_scale: float) -> ArrayMesh:
	var B := RfGeo._new_buf()
	var rng := KRand.Stream.new(5102 + branches * 37)
	for k: int in branches:
		var a := (float(k) / float(maxi(1, branches - 1)) - 0.5) * spread + (rng.next() - 0.5) * 0.20
		var pitch := 0.22 + 0.50 * rng.next()
		var length := (0.46 + 0.48 * rng.next()) * len_scale
		var pts: Array[Vector3] = [Vector3(0.0, -0.14, 0.0)]
		var rads: Array[float] = [0.030]
		var cols: Array[Color] = [Color(0.68, 0.66, 0.62)]
		for j: int in range(1, 5):
			var t := float(j) / 4.0
			var zig := (1.0 if (j % 2) == 1 else -1.0) * 0.022 * t
			pts.append(Vector3(sin(a) * cos(pitch) * length * t + zig, sin(pitch) * length * t - 0.02, cos(a) * cos(pitch) * length * t))
			rads.append(0.028 * (1.0 - 0.76 * t))
			cols.append(Color(0.84, 0.80, 0.76))
		RfGeo._add_tube(B, pts, rads, cols, 5, 1.0, 0.3, 1.0, 1.0, a, 0, 0.0, true)
	var am := RfGeo._commit_mesh(B, false)
	am.surface_set_material(0, _mats["gese_metal_irid"])
	return am


func _build_abiotic_bismuth_hopper_mesh() -> ArrayMesh:
	## Stepped rectangular spiral native-bismuth hopper pocket (`KGEODE` contrast beside biogenic `bismuthnest` whiskers).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for step_i: int in 4:
		var u := float(step_i) / 4.0
		var s_out := 0.34 * (1.0 - u * 0.62)
		var y0 := -0.14 + float(step_i) * 0.085
		var y1 := y0 + 0.095
		var corners := [
			Vector3(-s_out, y0, -s_out), Vector3(s_out, y0, -s_out),
			Vector3(s_out, y0, s_out), Vector3(-s_out, y0, s_out),
			Vector3(-s_out * 0.84, y1, -s_out * 0.84), Vector3(s_out * 0.84, y1, -s_out * 0.84),
			Vector3(s_out * 0.84, y1, s_out * 0.84), Vector3(-s_out * 0.84, y1, s_out * 0.84),
		]
		for f: Array in [[0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7], [4, 5, 6, 7]]:
			var p0: Vector3 = corners[int(f[0])]; var p1: Vector3 = corners[int(f[1])]
			var p2: Vector3 = corners[int(f[2])]; var p3: Vector3 = corners[int(f[3])]
			var n := (p1 - p0).cross(p3 - p0).normalized()
			for idx_q: int in [0, 1, 2, 0, 2, 3]:
				var vq: Vector3 = corners[int(f[idx_q])]
				st.set_normal(n); st.set_uv(Vector2(vq.x * 2.0, vq.z * 2.0)); st.add_vertex(vq)
	var am := st.commit()
	am.surface_set_material(0, _mats["bismuth_hopper"])
	return am


func _build_hex_comb_mesh(rings: int, cell_r: float, h: float, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := KRand.Stream.new(5103 + rings * 19)
	var dx := cell_r * 1.72
	var dz := cell_r * 1.50
	var y_base := -0.20
	for q: int in range(-rings, rings + 1):
		for r: int in range(-rings, rings + 1):
			if absi(q + r) > rings:
				continue
			var cx := (float(q) + float(r) * 0.5) * dx
			var cz := float(r) * dz
			var ch := h * (0.74 + 0.44 * rng.next())
			var ri := cell_r * 0.78
			for s: int in 6:
				var a0 := float(s) / 6.0 * TAU
				var a1 := float(s + 1) / 6.0 * TAU
				var o0 := Vector3(cx + cos(a0) * cell_r * 1.04, y_base, cz + sin(a0) * cell_r * 1.04)
				var o1 := Vector3(cx + cos(a1) * cell_r * 1.04, y_base, cz + sin(a1) * cell_r * 1.04)
				var t0 := Vector3(cx + cos(a0) * cell_r, ch, cz + sin(a0) * cell_r)
				var t1 := Vector3(cx + cos(a1) * cell_r, ch, cz + sin(a1) * cell_r)
				var i0 := Vector3(cx + cos(a0) * ri, ch, cz + sin(a0) * ri)
				var i1 := Vector3(cx + cos(a1) * ri, ch, cz + sin(a1) * ri)
				var b0 := Vector3(cx + cos(a0) * ri, ch * 0.24, cz + sin(a0) * ri)
				var b1 := Vector3(cx + cos(a1) * ri, ch * 0.24, cz + sin(a1) * ri)
				var pit := Vector3(cx, ch * 0.20, cz)
				for quad: Array in [[o0, o1, t1, t0], [t0, t1, i1, i0], [i0, i1, b1, b0]]:
					var n := ((quad[1] as Vector3) - (quad[0] as Vector3)).cross((quad[3] as Vector3) - (quad[0] as Vector3)).normalized()
					for qi: int in [0, 1, 2, 0, 2, 3]:
						var vq := quad[qi] as Vector3
						st.set_normal(n); st.set_uv(Vector2(vq.x, vq.z)); st.add_vertex(vq)
				var np := (b1 - b0).cross(pit - b0).normalized()
				for vp: Vector3 in [b0, b1, pit]:
					st.set_normal(np); st.set_uv(Vector2(vp.x, vp.z)); st.add_vertex(vp)
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


func _build_crust_pad_mesh(lobes: int, lobe_a: float, h_top: float, skirt_d: float, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 24
	var top_c := Vector3(0.0, h_top, 0.0)
	var rings_v: Array = [[], [], []]
	for ring_i: int in 3:
		for i: int in range(seg + 1):
			var a := float(i) / float(seg) * TAU
			var rad := 0.62 * (1.0 + lobe_a * cos(float(lobes) * a + 0.7) + 0.08 * cos(float(lobes + 3) * a + 1.9))
			var rr := (rad * 0.56) if ring_i == 0 else (rad if ring_i == 1 else rad * 1.06)
			var yy := (h_top * 0.68) if ring_i == 0 else (0.015 if ring_i == 1 else -skirt_d)
			(rings_v[ring_i] as Array).append(Vector3(cos(a) * rr, yy, sin(a) * rr))
	for i: int in seg:
		var m0: Vector3 = rings_v[0][i]; var m1: Vector3 = rings_v[0][i + 1]
		var l0: Vector3 = rings_v[1][i]; var l1: Vector3 = rings_v[1][i + 1]
		var s0: Vector3 = rings_v[2][i]; var s1: Vector3 = rings_v[2][i + 1]
		var nt := (m1 - top_c).cross(m0 - top_c).normalized()
		for vt: Vector3 in [top_c, m1, m0]:
			st.set_normal(nt); st.set_uv(Vector2(vt.x + 0.5, vt.z + 0.5)); st.add_vertex(vt)
		for quad: Array in [[m0, m1, l1, l0], [l0, l1, s1, s0]]:
			var nq := ((quad[1] as Vector3) - (quad[0] as Vector3)).cross((quad[3] as Vector3) - (quad[0] as Vector3)).normalized()
			for qi: int in [0, 1, 2, 0, 2, 3]:
				var vq := quad[qi] as Vector3
				st.set_normal(nq); st.set_uv(Vector2(vq.x + 0.5, vq.z + 0.5)); st.add_vertex(vq)
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


func _build_egg_shell_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 18
	var prof := [[0.52, -0.22], [0.50, 0.05], [0.45, 0.22], [0.35, 0.19], [0.20, 0.05]]
	var rows: Array = []
	for j: int in prof.size():
		var r0 := float(prof[j][0]); var y0 := float(prof[j][1])
		var row: Array[Vector3] = []
		for i: int in range(seg + 1):
			var a := float(i) / float(seg) * TAU
			var wob := 1.0 + 0.07 * cos(5.0 * a + 0.4)
			var lip := (0.055 * cos(5.0 * a) + 0.02 * sin(10.0 * a)) if (j == 2 or j == 3) else 0.0
			row.append(Vector3(cos(a) * r0 * wob, y0 + lip, sin(a) * r0 * wob))
		rows.append(row)
	for j: int in range(prof.size() - 1):
		for i: int in seg:
			var a0: Vector3 = rows[j][i]; var a1: Vector3 = rows[j][i + 1]
			var b0: Vector3 = rows[j + 1][i]; var b1: Vector3 = rows[j + 1][i + 1]
			var n := (a1 - a0).cross(b0 - a0).normalized()
			if j >= 2:
				n = -n
			for vq: Vector3 in [a0, a1, b1, a0, b1, b0]:
				st.set_normal(n); st.set_uv(Vector2(vq.x + 0.5, vq.z + 0.5)); st.add_vertex(vq)
	var am := st.commit()
	am.surface_set_material(0, _mats["mullite_shell"])
	return am


func _build_egg_core_mesh() -> ArrayMesh:
	## Five-fold vortex-twinned `GeSe` metallic propagule core (`biomes/rheolith/src/50-rheolith-species.js` `geoEggCore`).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 25
	var rings := 10
	var rows: Array = []
	for j: int in range(rings + 1):
		var v := float(j) / float(rings)
		var th := v * PI * 0.88 + 0.06
		var r_base := sin(th) * 0.28
		var y := cos(th) * 0.20 + 0.13
		var row: Array[Vector3] = []
		for i: int in range(seg + 1):
			var a := float(i) / float(seg) * TAU
			var r := r_base * (1.0 + 0.24 * cos(5.0 * a + v * 4.4))
			row.append(Vector3(cos(a) * r, y, sin(a) * r))
		rows.append(row)
	for j: int in rings:
		for i: int in seg:
			var a0: Vector3 = rows[j][i]; var a1: Vector3 = rows[j][i + 1]
			var b0: Vector3 = rows[j + 1][i]; var b1: Vector3 = rows[j + 1][i + 1]
			var n := (b0 - a0).cross(a1 - a0).normalized()
			for vq: Vector3 in [a0, b0, b1, a0, b1, a1]:
				st.set_normal(n); st.set_uv(Vector2(vq.x * 2.0, vq.z * 2.0)); st.add_vertex(vq)
	var am := st.commit()
	am.surface_set_material(0, _mats["gese_metal_irid"])
	return am


func _build_throat_collar_mesh() -> ArrayMesh:
	## Six-fold spiral-ribbed hexagonal zeolite sinter chimney ring (`y = -0.38..+0.50`).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 18
	var rings := 7
	var out_rows: Array = []
	var in_rows: Array = []
	for j: int in range(rings + 1):
		var v := float(j) / float(rings)
		var y := -0.38 + v * 0.88
		var vt := maxf(0.0, (v - 0.32) / 0.68)
		var r_out := (0.68 - 0.06 * minf(1.0, v / 0.32)) - 0.22 * vt
		var r_in := 0.32 - 0.09 * vt
		var ro: Array[Vector3] = []
		var ri: Array[Vector3] = []
		for i: int in range(seg + 1):
			var a := float(i) / float(seg) * TAU + vt * 0.52
			var hex := 1.0 + 0.11 * cos(6.0 * a)
			ro.append(Vector3(cos(a) * r_out * hex, y, sin(a) * r_out * hex))
			ri.append(Vector3(cos(a) * r_in * hex, y - 0.04, sin(a) * r_in * hex))
		out_rows.append(ro)
		in_rows.append(ri)
	for j: int in rings:
		for i: int in seg:
			var oa0: Vector3 = out_rows[j][i]; var oa1: Vector3 = out_rows[j][i + 1]
			var ob0: Vector3 = out_rows[j + 1][i]; var ob1: Vector3 = out_rows[j + 1][i + 1]
			var no := (oa1 - oa0).cross(ob0 - oa0).normalized()
			for vo: Vector3 in [oa0, oa1, ob1, oa0, ob1, ob0]:
				st.set_normal(no); st.set_uv(Vector2(vo.x, vo.y)); st.add_vertex(vo)
			var ia0: Vector3 = in_rows[j][i]; var ia1: Vector3 = in_rows[j][i + 1]
			var ib0: Vector3 = in_rows[j + 1][i]; var ib1: Vector3 = in_rows[j + 1][i + 1]
			var ni := (ib0 - ia0).cross(ia1 - ia0).normalized()
			for vi: Vector3 in [ia0, ib0, ib1, ia0, ib1, ia1]:
				st.set_normal(ni); st.set_uv(Vector2(vi.x, vi.y)); st.add_vertex(vi)
	for i: int in seg:
		var t0: Vector3 = out_rows[rings][i]; var t1: Vector3 = out_rows[rings][i + 1]
		var c0: Vector3 = in_rows[rings][i]; var c1: Vector3 = in_rows[rings][i + 1]
		var nt := (t1 - t0).cross(c0 - t0).normalized()
		for vt2: Vector3 in [t0, t1, c1, t0, c1, c0]:
			st.set_normal(nt); st.set_uv(Vector2(vt2.x, vt2.z)); st.add_vertex(vt2)
	var am := st.commit()
	am.surface_set_material(0, _mats["zeolite_sinter"])
	return am


func _build_throat_skin_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 5
	var ny := 8
	var w := 0.38
	var h := 0.78
	var curl := 0.66
	var grid: Array = []
	for j: int in range(ny + 1):
		var v := float(j) / float(ny)
		var ang := v * curl * 1.6
		var y := -0.10 + sin(v * PI * 0.66) * (h + 0.10)
		var z := v * 0.38 * (1.0 + 0.28 * cos(ang))
		var taper := (1.0 - 0.55 * v * v) * (0.68 + 0.32 * sin(v * PI * 0.85 + 0.25))
		var row: Array[Vector3] = []
		for i: int in range(nx + 1):
			var u := float(i) / float(nx) - 0.5
			var arch := cos(u * PI) * 0.05 * v
			row.append(Vector3(u * w * taper, y + arch, z + absf(u) * 0.06 * v))
		grid.append(row)
	for j: int in ny:
		for i: int in nx:
			var a0: Vector3 = grid[j][i]; var a1: Vector3 = grid[j][i + 1]
			var b0: Vector3 = grid[j + 1][i]; var b1: Vector3 = grid[j + 1][i + 1]
			var n := (b0 - a0).cross(a1 - a0).normalized()
			for vq: Vector3 in [a0, b0, b1, a0, b1, a1]:
				st.set_normal(n); st.set_uv(Vector2(vq.x + 0.5, vq.y)); st.add_vertex(vq)
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


func _build_scar_plug_mesh() -> ArrayMesh:
	var B := RfGeo._new_buf()
	var pts: Array[Vector3] = []
	var rads: Array[float] = []
	var cols: Array[Color] = []
	for j: int in 9:
		var v := float(j) / 8.0
		var t := v - 0.5
		pts.append(Vector3(t * 1.45, -0.14 + 0.24 * cos(t * PI), sin(v * 7.0) * 0.05))
		rads.append(0.16 * sin(v * PI * 0.88 + 0.18) * (1.0 + 0.14 * sin(v * 16.0)))
		cols.append(Color(0.32, 0.20, 0.11))
	RfGeo._add_tube(B, pts, rads, cols, 8, 1.0, 0.4, 1.0, 0.65, 0.3, 3, 0.12, true)
	var am := RfGeo._commit_mesh(B, false)
	am.surface_set_material(0, _mats["scar_plug"])
	return am


func _build_blister_dome_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 20
	var rings := 5
	var top_c := Vector3(0.0, 0.30, 0.0)
	var rows: Array = []
	for j: int in range(1, rings + 1):
		var v := float(j) / float(rings)
		var is_skirt := (j == rings)
		var r_base := 1.04 if is_skirt else sin(v * PI * 0.52)
		var y := -0.24 if is_skirt else cos(v * PI * 0.52) * 0.30
		var row: Array[Vector3] = []
		for i: int in range(seg + 1):
			var a := float(i) / float(seg) * TAU
			var rr := r_base * (1.0 + 0.08 * cos(3.0 * a + 0.8) + 0.05 * sin(5.0 * a - 0.8))
			row.append(Vector3(cos(a) * rr, y, sin(a) * rr))
		rows.append(row)
	for i: int in seg:
		var r0a: Vector3 = rows[0][i]; var r0b: Vector3 = rows[0][i + 1]
		var nt := (r0b - top_c).cross(r0a - top_c).normalized()
		for vt: Vector3 in [top_c, r0b, r0a]:
			st.set_normal(nt); st.set_uv(Vector2(vt.x * 0.5 + 0.5, vt.z * 0.5 + 0.5)); st.add_vertex(vt)
	for j: int in range(rows.size() - 1):
		for i: int in seg:
			var a0: Vector3 = rows[j][i]; var a1: Vector3 = rows[j][i + 1]
			var b0: Vector3 = rows[j + 1][i]; var b1: Vector3 = rows[j + 1][i + 1]
			var n := (a1 - a0).cross(b0 - a0).normalized()
			for vq: Vector3 in [a0, a1, b1, a0, b1, b0]:
				st.set_normal(n); st.set_uv(Vector2(vq.x * 0.5 + 0.5, vq.z * 0.5 + 0.5)); st.add_vertex(vq)
	var am := st.commit()
	am.surface_set_material(0, _mats["bell_blister"])
	return am


# ==============================================================================
# 3. GROUNDED SLOPE SEATING, EXPORT DRESSING & VOLCANIC STATION PLACEMENT
# ==============================================================================

static func _seat_transform(sampler: RefCounted, x: float, z: float, r_foot: float, up_blend: float, yaw: float, scale_v: Vector3, base_sink := 0.04, max_sink := 0.30) -> Transform3D:
	var y0: float = float(sampler.call("terrain_h", x, z))
	var nrm: Vector3 = sampler.call("terrain_normal", x, z, 0.55)
	if nrm.length_squared() < 0.1:
		nrm = Vector3.UP
	var n_use := Vector3(nrm.x * (1.0 - up_blend), nrm.y * (1.0 - up_blend) + up_blend, nrm.z * (1.0 - up_blend)).normalized()
	var t1 := Vector3(-n_use.z, 0.0, n_use.x)
	if t1.length_squared() < 1e-5:
		t1 = Vector3.RIGHT
	else:
		t1 = t1.normalized()
	var t2 := n_use.cross(t1).normalized()
	var denom := maxf(0.35, n_use.dot(nrm))
	var need := 0.0
	if r_foot > 0.01:
		for k: int in 6:
			var th := float(k) * (TAU / 6.0)
			var c := cos(th) * r_foot
			var s := sin(th) * r_foot
			var q := Vector3(x, y0, z) + t1 * c + t2 * s
			var qg: float = float(sampler.call("terrain_h", q.x, q.z))
			var gap := (q.y - qg) * nrm.y / denom
			if gap > need:
				need = gap
	var sink := clampf(base_sink + need, 0.0, max_sink)
	var pos := Vector3(x, y0, z) - n_use * sink
	var fwd := (t1 * sin(yaw) + t2 * cos(yaw)).normalized()
	var right := n_use.cross(fwd).normalized()
	fwd = right.cross(n_use).normalized()
	var bas := Basis(right * scale_v.x, n_use * scale_v.y, fwd * scale_v.z)
	return Transform3D(bas, pos)


func _add_multimesh(mm_name: String, mesh: ArrayMesh, xfs: Array[Transform3D]) -> MultiMeshInstance3D:
	if mesh == null or xfs.is_empty():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i: int in xfs.size():
		mm.set_instance_transform(i, xfs[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = mm_name
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	mmi.set_meta("rheolith_pass", true)
	_root.add_child(mmi)
	return mmi


func _dress_exported_rheolith_nodes(world_root: Node3D) -> int:
	if world_root == null:
		return 0
	var dressed := 0
	for n: Node in world_root.find_children("*", "GeometryInstance3D", true, false):
		var gi := n as GeometryInstance3D
		if gi == null:
			continue
		var low := String(gi.name).to_lower()
		if gi.has_meta("krator"):
			var km: Variant = gi.get_meta("krator")
			if km is Dictionary:
				low += " " + String((km as Dictionary).get("id", "")).to_lower() + " " + String((km as Dictionary).get("label", "")).to_lower()
		var mat_pick: Material = null
		if low.contains("rh_chokecoral") or low.contains("rh_collar") or low.contains("rh_foamreef") or low.contains("rh_combplate"):
			mat_pick = _mats["zeolite_sinter"]
		elif low.contains("rh_wirevein") or low.contains("rh_staregg_core") or low.contains("rh_bismuthwire"):
			mat_pick = _mats["gese_metal_irid"]
		elif low.contains("bismuth") and low.contains("hopper"):
			mat_pick = _mats["bismuth_hopper"]
		elif low.contains("rh_fluxcreeper"):
			mat_pick = _mats["flux_creeper"]
		elif low.contains("rh_staregg_shell"):
			mat_pick = _mats["mullite_shell"]
		elif low.contains("rh_scarplug"):
			mat_pick = _mats["scar_plug"]
		elif low.contains("rh_blister"):
			mat_pick = _mats["bell_blister"]
		elif low.contains("rh_throatskin_flutter"):
			mat_pick = _mats["siloxane_skin_live"]
		elif low.contains("rh_throatskin"):
			mat_pick = _mats["siloxane_skin_shard"]
		elif low.contains("rh_etchfrost"):
			mat_pick = _mats["etch_frost"]
		elif low.contains("rh_selrime"):
			mat_pick = _mats["selenium_rime"]
		if mat_pick != null:
			gi.material_override = mat_pick
			dressed += 1
	return dressed


func _build_reagent_and_retort_setpiece(pos: Vector3, yaw: float) -> Node3D:
	## Canonical 4-Reagent Craft Table (`PLAN.md` §4.1 & §6.1):
	##   1) Brimstone-Iron Gag-Cakes, 2) Alkali-Fluorite Flux-Salt jar, 3) Galena/Barite Heavy Dross ingots,
	##   4) Geomancer `Hot Vitriol Bath` keeping-flask glass retort (`260 C` `H2SO4` holding a live 5-fold `staregg` core!).
	var grp := Node3D.new()
	grp.name = "RheolithReagentAndVitriolRetortSet"
	grp.transform = Transform3D(Basis(Vector3.UP, yaw), pos)

	# Basalt slab bench
	var bench := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.2, 0.52, 1.05)
	bench.mesh = bm
	bench.material_override = _mats["mullite_shell"]
	bench.position = Vector3(0.0, 0.18, 0.0)
	grp.add_child(bench)

	# 1. Brimstone-Iron Gag-Cakes (3 hexagonal pressed sulfur-ochre cakes)
	for gi: int in 3:
		var cake := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.14; cm.bottom_radius = 0.15; cm.height = 0.09; cm.radial_segments = 6
		cake.mesh = cm
		cake.material_override = _mats["gag_cake"]
		cake.position = Vector3(-0.72 + float(gi % 2) * 0.18, 0.49 + float(gi / 2) * 0.09, -0.14 + float(gi % 2) * 0.16)
		grp.add_child(cake)

	# 2. Alkali-Fluorite Flux-Salt open ceramic basin
	var salt_pot := MeshInstance3D.new()
	var spm := CylinderMesh.new()
	spm.top_radius = 0.20; spm.bottom_radius = 0.16; spm.height = 0.22; spm.radial_segments = 12
	salt_pot.mesh = spm
	salt_pot.material_override = _mats["flux_salt"]
	salt_pot.position = Vector3(-0.22, 0.55, 0.10)
	grp.add_child(salt_pot)

	# 3. Heavy Dross (lead-silver galena / barite trapezoid ingots)
	for di: int in 2:
		var dr := MeshInstance3D.new()
		var dm := BoxMesh.new()
		dm.size = Vector3(0.28, 0.10, 0.14)
		dr.mesh = dm
		dr.material_override = _mats["heavy_dross"]
		dr.position = Vector3(0.24, 0.49 + float(di) * 0.10, -0.16)
		dr.rotation.y = float(di) * 0.25
		grp.add_child(dr)

	# 4. Geomancer `Hot Vitriol Bath` Keeping-Flask (`loiv-staun` live 5-fold GeSe core suspended in 260 C H2SO4!)
	var tripod := MeshInstance3D.new()
	var trm := CylinderMesh.new()
	trm.top_radius = 0.22; trm.bottom_radius = 0.26; trm.height = 0.24; trm.radial_segments = 8
	tripod.mesh = trm
	tripod.material_override = _mats["brass_frame"]
	tripod.position = Vector3(0.72, 0.56, 0.04)
	grp.add_child(tripod)

	var acid := MeshInstance3D.new()
	var acm := CylinderMesh.new()
	acm.top_radius = 0.17; acm.bottom_radius = 0.17; acm.height = 0.28; acm.radial_segments = 14
	acid.mesh = acm
	acid.material_override = _mats["hot_vitriol"]
	acid.position = Vector3(0.72, 0.80, 0.04)
	grp.add_child(acid)

	var core_live := MeshInstance3D.new()
	core_live.mesh = _protos["staregg_core"] as ArrayMesh
	core_live.scale = Vector3.ONE * 0.42
	core_live.position = Vector3(0.72, 0.76, 0.04)
	grp.add_child(core_live)

	var flask := MeshInstance3D.new()
	var flm := CylinderMesh.new()
	flm.top_radius = 0.09; flm.bottom_radius = 0.20; flm.height = 0.46; flm.radial_segments = 16
	flask.mesh = flm
	flask.material_override = _mats["retort_glass"]
	flask.position = Vector3(0.72, 0.88, 0.04)
	grp.add_child(flask)

	_root.add_child(grp)
	return grp


func _spawn_acid_steam_wisp(pos: Vector3, h_m: float, rad_m: float) -> void:
	var grp := Node3D.new()
	grp.name = "RheolithVitriolicSteam"
	grp.position = pos
	for i: int in 4:
		var u := float(i) / 3.0
		var mi := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(rad_m * (0.9 + u * 1.3), h_m * 0.44)
		mi.mesh = qm
		var sm := (_mats["acid_steam"] as StandardMaterial3D).duplicate() as StandardMaterial3D
		sm.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		sm.albedo_color.a = lerpf(0.22, 0.05, u)
		mi.material_override = sm
		mi.position = Vector3(sin(float(i) * 1.7) * rad_m * 0.18, (0.20 + u * 0.78) * h_m, cos(float(i) * 2.1) * rad_m * 0.18)
		grp.add_child(mi)
	_root.add_child(grp)
	_steam_wisps.append(grp)


func _find_volcanic_throat_sites(biome_id: String, station_id: String, sampler: RefCounted) -> Array[Vector3]:
	## Deterministically locates dry fumarolic/conduit sites (`terrain_h > water_h + 0.8`) tailored to each station's relief:
	## pit rims, fissure scarps, caldera ring shelves, tube hot-reach ledges, or geyser apron margins.
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var span_x := maxf(60.0, (bx.z - bx.x) * 0.36)
	var span_z := maxf(60.0, (bx.w - bx.y) * 0.36)
	var want_low := station_id in ["lava-tube", "tube", "trap-red-cistern", "glen", "rift-vents", "throat"]
	var cands: Array = []
	for j: int in 9:
		for i: int in 9:
			var tx := cx + (float(i) / 8.0 - 0.5) * 2.0 * span_x
			var tz := cz + (float(j) / 8.0 - 0.5) * 2.0 * span_z
			var gh: float = float(sampler.call("terrain_h", tx, tz))
			var wh: float = float(sampler.call("water_h", tx, tz))
			if not is_finite(gh) or gh < wh + 0.75:
				continue
			var sl: float = float(sampler.call("slope", tx, tz))
			if sl > 0.72:
				continue
			var score := (-gh * 0.04 if want_low else gh * 0.02) + sl * 18.0 - Vector2(tx - cx, tz - cz).length() * 0.025
			if biome_id == "twins" and station_id == "trap-red-cistern":
				var dr := absf(Vector2(tx, tz).length() - 33.5)
				score = -dr
			cands.append([score, Vector3(tx, gh, tz)])
	cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	var picked: Array[Vector3] = []
	for c: Array in cands:
		var pt := c[1] as Vector3
		var ok := true
		for ex: Vector3 in picked:
			if Vector2(pt.x - ex.x, pt.z - ex.z).length() < 26.0:
				ok = false
				break
		if ok:
			picked.append(pt)
			if picked.size() >= 4:
				break
	if picked.is_empty():
		var gy: float = float(sampler.call("terrain_h", cx, cz))
		picked.append(Vector3(cx, gy, cz))
	return picked


func apply_station(biome_id: String, station_id: String, world_root: Node3D, sampler: RefCounted, _cam: Camera3D, hazard_world = null) -> Dictionary:
	clear_pass()
	var key := biome_id + "/" + station_id
	if not RHEOLITH_STATIONS.has(key) or sampler == null:
		return {}
	_ensure_assets()
	_active_key = key
	_active_subkind = str(RHEOLITH_STATIONS[key])
	_root.visible = true
	_throat_state = choke({"aperture": 0.46, "pressure": 0.22, "heatMW": 15.0, "tempC": 380.0, "graze": 0.15}, _t_hours, _doses)

	var stats := {
		"subkind": _active_subkind,
		"exported_dressed": 0,
		"live_guilds": 0,
		"chokecoral": 0,
		"wirevein": 0,
		"foamreef": 0,
		"fluxcreeper": 0,
		"surface_byproducts": 0,
		"staregg": 0,
		"throatcollar": 0,
		"bismuthnest": 0,
		"scarplug": 0,
		"bellblister": 0,
		"combplate": 0,
		"throatskin": 0,
		"etchhalo": 0,
		"flutter_skins": 0,
		"reagent_sets": 0,
		"trade_rigs_and_goods": 0,
		"hazards_added": 0,
		"ranj_fruiting_sites": 0,
	}

	stats["exported_dressed"] = _dress_exported_rheolith_nodes(world_root)

	var bx: Vector4 = sampler.get("core_box")
	var rng := KRand.Stream.new(0x5248454F + key.hash())
	var vents := _find_volcanic_throat_sites(biome_id, station_id, sampler)
	if key == "rheolith/throat":
		var y_main: float = float(sampler.call("terrain_h", 0.0, 0.0))
		vents[0] = Vector3(0.0, y_main, 0.0)
	elif key == "rheolith/blister-bench":
		var y_bench: float = float(sampler.call("terrain_h", 64.0, -16.0))
		vents[0] = Vector3(64.0, y_bench, -16.0)

	var coral_xfs: Array[Transform3D] = []
	var wire_xfs: Array[Transform3D] = []
	var foam_xfs: Array[Transform3D] = []
	var creep_xfs: Array[Transform3D] = []
	var collar_xfs: Array[Transform3D] = []
	var bism_xfs: Array[Transform3D] = []
	var hopper_xfs: Array[Transform3D] = []
	var scar_xfs: Array[Transform3D] = []
	var blister_xfs: Array[Transform3D] = []
	var comb_xfs: Array[Transform3D] = []
	var shard_xfs: Array[Transform3D] = []
	var frost_xfs: Array[Transform3D] = []
	var sel_xfs: Array[Transform3D] = []
	var egg_shell_xfs: Array[Transform3D] = []
	var egg_core_xfs: Array[Transform3D] = []

	var is_showcase := (biome_id == "rheolith")
	var q_mult := 0.45 if is_showcase else 1.0 # `rheolith/*` already carries exported instances; supplement & add dynamic jaws/rigs!

	for vi: int in vents.size():
		var vpt: Vector3 = vents[vi]
		var r_mouth := (7.4 if vi == 0 else 2.6) if is_showcase else (3.6 if vi == 0 else 2.2)

		# 1. LIVE SUBSURFACE GUILDS strictly inside `window_at(temp_c, aw, ph).viable == true` (`180-550 C`, `aw < 0.15`, `pH <= 3.8`)
		var n_live := maxi(4, int(round(14.0 * q_mult))) if vi == 0 else maxi(3, int(round(7.0 * q_mult)))
		for li: int in n_live:
			var ang := float(li) / float(n_live) * TAU + rng.next() * 0.28
			var rr := r_mouth * (0.42 + 0.44 * rng.next())
			var lx := clampf(vpt.x + cos(ang) * rr, bx.x + 8.0, bx.z - 8.0)
			var lz := clampf(vpt.z + sin(ang) * rr, bx.y + 8.0, bx.w - 8.0)
			var ly: float = float(sampler.call("terrain_h", lx, lz))
			var lw: float = float(sampler.call("water_h", lx, lz))
			if ly < lw + 0.15:
				continue
			var t_throat := 235.0 + 240.0 * rng.next()
			var aw_throat := 0.04 + 0.06 * rng.next()
			var ph_throat := 1.1 + 1.4 * rng.next()
			var win := window_at(t_throat, aw_throat, ph_throat)
			if not bool(win["viable"]):
				continue
			var s_live := (0.58 + 0.48 * rng.next()) * (0.72 + 0.35 * float(win["k"]))
			var roll := li % 4
			if roll == 0:
				var xf_c := _seat_transform(sampler, lx, lz, 0.24 * s_live, 0.24, ang + PI, Vector3(s_live, s_live * 1.05, s_live), 0.10, 0.28)
				coral_xfs.append(xf_c)
				if vi == 0 and _throat_jaws.size() < 8:
					var jn := MeshInstance3D.new()
					jn.name = "LiveChokeCoralJaw_" + str(_throat_jaws.size())
					jn.mesh = _protos["chokecoral"] as ArrayMesh
					jn.transform = xf_c
					_root.add_child(jn)
					_throat_jaws.append(jn)
			elif roll == 1:
				wire_xfs.append(_seat_transform(sampler, lx, lz, 0.14 * s_live, 0.08, ang, Vector3.ONE * s_live, 0.06, 0.20))
			elif roll == 2:
				foam_xfs.append(_seat_transform(sampler, lx, lz, 0.36 * s_live, 0.12, rng.next() * TAU, Vector3.ONE * s_live, 0.08, 0.24))
			else:
				var xf_cr := _seat_transform(sampler, lx, lz, 0.42 * s_live, 0.10, ang, Vector3(s_live, s_live * 0.85, s_live), 0.05, 0.20)
				creep_xfs.append(xf_cr)
				if vi == 0 and _throat_creepers.size() < 8:
					var cn := MeshInstance3D.new()
					cn.name = "LiveFluxCreeperGrazer_" + str(_throat_creepers.size())
					cn.mesh = _protos["fluxcreeper"] as ArrayMesh
					cn.transform = xf_cr
					_root.add_child(cn)
					_throat_creepers.append(cn)

		# 2. SURFACE BYPRODUCTS zoned by `byproduct_at(...)`
		var r_lip := (25.0 if vi == 0 else 3.4) if is_showcase else (r_mouth * 1.25)
		var n_col := 8 if vi == 0 else 5
		for ci: int in n_col:
			var ca := float(ci) / float(n_col) * TAU + rng.next() * 0.18
			var cx_l := clampf(vpt.x + cos(ca) * r_lip, bx.x + 8.0, bx.z - 8.0)
			var cz_l := clampf(vpt.z + sin(ca) * r_lip, bx.y + 8.0, bx.w - 8.0)
			if float(sampler.call("terrain_h", cx_l, cz_l)) < float(sampler.call("water_h", cx_l, cz_l)) + 0.15:
				continue
			var sc := (0.95 + 0.38 * rng.next()) if vi == 0 else (0.62 + 0.28 * rng.next())
			collar_xfs.append(_seat_transform(sampler, cx_l, cz_l, 0.52 * sc, 0.22, ca, Vector3(sc, sc * (0.85 + 0.30 * rng.next()), sc), 0.06, 0.32))

		# Live steam-fluttering Throat-Skins (`>110 C` inner steam halo) + cool hydrolysed shards downslope
		var n_skins := 10 if vi == 0 else 5
		for si: int in n_skins:
			var sa := float(si) / float(n_skins) * TAU + rng.next() * 0.35
			var is_hot_skin := (si % 2 == 0) and _flutter_skins.size() < 28
			var sd := (r_lip * (1.02 + 0.24 * rng.next())) if is_hot_skin else (r_lip * (1.35 + 0.85 * rng.next()))
			var sx := clampf(vpt.x + cos(sa) * sd, bx.x + 8.0, bx.z - 8.0)
			var sz := clampf(vpt.z + sin(sa) * sd, bx.y + 8.0, bx.w - 8.0)
			if float(sampler.call("terrain_h", sx, sz)) < float(sampler.call("water_h", sx, sz)) + 0.12:
				continue
			var ss := 0.58 + 0.52 * rng.next()
			if is_hot_skin:
				var xf_sk := _seat_transform(sampler, sx, sz, 0.16 * ss, 0.18, sa + PI * 0.5, Vector3.ONE * ss, 0.04, 0.16)
				var sk_mi := MeshInstance3D.new()
				sk_mi.name = "FlutteringThroatSkin_" + str(_flutter_skins.size())
				sk_mi.mesh = _protos["throatskin_live"] as ArrayMesh
				sk_mi.transform = xf_sk
				_root.add_child(sk_mi)
				_flutter_skins.append(sk_mi)
				_flutter_phases.append(rng.next() * TAU)
				_flutter_base_bas.append(xf_sk.basis)
			else:
				var xf_sh := _seat_transform(sampler, sx, sz, 0.24 * ss, 0.05, sa, Vector3(ss * 0.88, ss * 0.55, ss * 0.88), 0.03, 0.16)
				shard_xfs.append(xf_sh)

		# Etch-Halos (`SiF4` white frost + blood-red native selenium rime) + Bismuth Hair-Nests + Abiotic Bismuth Hoppers + Scar-Plugs
		var n_etch := 10 if (_active_subkind in ["solfatara_wild", "phreatic_blowout", "brimstone_vents"] or vi == 1) else 6
		for ei: int in n_etch:
			var ea := float(ei) / float(n_etch) * TAU + rng.next() * 0.4
			var ed := r_lip * (1.05 + 0.65 * rng.next())
			var ex := clampf(vpt.x + cos(ea) * ed, bx.x + 8.0, bx.z - 8.0)
			var ez := clampf(vpt.z + sin(ea) * ed, bx.y + 8.0, bx.w - 8.0)
			if float(sampler.call("terrain_h", ex, ez)) < float(sampler.call("water_h", ex, ez)) + 0.10:
				continue
			var es := 0.62 + 0.68 * rng.next()
			var xf_e := _seat_transform(sampler, ex, ez, 0.46 * es, 0.06, ea, Vector3(es, es * 0.82, es), 0.03, 0.18)
			if (ei % 3) == 0:
				sel_xfs.append(xf_e)
			else:
				frost_xfs.append(xf_e)
				if vi == 0 and _throat_frosts.size() < 6:
					var fn := MeshInstance3D.new()
					fn.name = "LiveEtchHaloBloom_" + str(_throat_frosts.size())
					fn.mesh = _protos["etchfrost"] as ArrayMesh
					fn.transform = xf_e
					_root.add_child(fn)
					_throat_frosts.append(fn)

		for bi: int in 6:
			var ba := rng.next() * TAU
			var bd := r_lip * (0.90 + 0.55 * rng.next())
			var bpx := clampf(vpt.x + cos(ba) * bd, bx.x + 8.0, bx.z - 8.0)
			var bpz := clampf(vpt.z + sin(ba) * bd, bx.y + 8.0, bx.w - 8.0)
			if float(sampler.call("terrain_h", bpx, bpz)) < float(sampler.call("water_h", bpx, bpz)) + 0.12:
				continue
			var bs := 0.60 + 0.55 * rng.next()
			bism_xfs.append(_seat_transform(sampler, bpx, bpz, 0.14 * bs, 0.10, ba, Vector3.ONE * bs, 0.04, 0.16))
			if bi % 2 == 0:
				hopper_xfs.append(_seat_transform(sampler, bpx + 0.45, bpz - 0.35, 0.20 * bs, 0.14, ba + 0.6, Vector3.ONE * (bs * 0.92), 0.05, 0.18))
			var scs := 0.68 + 0.62 * rng.next()
			scar_xfs.append(_seat_transform(sampler, clampf(bpx + 2.4, bx.x + 8.0, bx.z - 8.0), clampf(bpz - 1.8, bx.y + 8.0, bx.w - 8.0), 0.54 * scs, 0.08, ba + 0.34, Vector3.ONE * scs, 0.04, 0.22))

		# Acid-steam plume rising from each live rheolith vent mouth
		var vy_top: float = float(sampler.call("terrain_h", vpt.x, vpt.z))
		_spawn_acid_steam_wisp(Vector3(vpt.x, vy_top + 0.35, vpt.z), 6.4 if vi == 0 else 4.2, 2.2 if vi == 0 else 1.35)

	# 3. CRUST BENCH BYPRODUCTS (`bellblister` domes & `combplate` zeolite raft-slag) + DOWNWIND `staregg` BALLISTIC APRON
	var v0: Vector3 = vents[0]
	for k_bl: int in 14:
		var bla := float(k_bl) * 2.39996 + rng.next() * 0.25
		var blr := 16.0 + 38.0 * sqrt(float(k_bl + 1) / 14.0)
		var blx := clampf(v0.x + 28.0 + cos(bla) * blr, bx.x + 12.0, bx.z - 12.0)
		var blz := clampf(v0.z - 16.0 + sin(bla) * blr, bx.y + 12.0, bx.w - 12.0)
		if float(sampler.call("terrain_h", blx, blz)) < float(sampler.call("water_h", blx, blz)) + 0.20:
			continue
		if float(sampler.call("slope", blx, blz)) > 0.38:
			continue
		var bls := 1.02 + 0.88 * rng.next()
		blister_xfs.append(_seat_transform(sampler, blx, blz, 0.88 * bls, 0.18, bla, Vector3(bls, bls * (0.58 + 0.28 * rng.next()), bls), 0.05, 0.26))
		var cms := 0.72 + 0.65 * rng.next()
		comb_xfs.append(_seat_transform(sampler, clampf(blx + 1.8, bx.x + 10.0, bx.z - 10.0), clampf(blz + 1.4, bx.y + 10.0, bx.w - 10.0), 0.32 * cms, 0.10, rng.next() * TAU, Vector3.ONE * cms, 0.03, 0.18))

	for k_eg: int in 18:
		var spread := (rng.next() * 2.0 - 1.0) * 1.25
		var eag := atan2(0.57, 0.82) + spread
		var edist := 22.0 + 96.0 * pow(rng.next(), 0.75)
		var egx := clampf(v0.x + cos(eag) * edist, bx.x + 10.0, bx.z - 10.0)
		var egz := clampf(v0.z + sin(eag) * edist, bx.y + 10.0, bx.w - 10.0)
		if float(sampler.call("terrain_h", egx, egz)) < float(sampler.call("water_h", egx, egz)) + 0.18:
			continue
		if float(sampler.call("slope", egx, egz)) > 0.44:
			continue
		var egs := 0.46 + 0.44 * rng.next()
		var exf := _seat_transform(sampler, egx, egz, 0.44 * egs, 0.18, rng.next() * TAU, Vector3.ONE * egs, 0.04, 0.20)
		egg_shell_xfs.append(exf)
		egg_core_xfs.append(exf)

	# Commit MultiMeshes
	_add_multimesh("RheoChokeCoral", _protos["chokecoral"] as ArrayMesh, coral_xfs)
	_add_multimesh("RheoWireVein", _protos["wirevein"] as ArrayMesh, wire_xfs)
	_add_multimesh("RheoFoamReef", _protos["foamreef"] as ArrayMesh, foam_xfs)
	_add_multimesh("RheoFluxCreeper", _protos["fluxcreeper"] as ArrayMesh, creep_xfs)
	_add_multimesh("RheoThroatCollars", _protos["throatcollar"] as ArrayMesh, collar_xfs)
	_add_multimesh("RheoBismuthHairNests", _protos["bismuthwire"] as ArrayMesh, bism_xfs)
	_add_multimesh("RheoAbioticBismuthHoppers", _protos["bismuth_hopper"] as ArrayMesh, hopper_xfs)
	_add_multimesh("RheoGlassyScarPlugs", _protos["scarplug"] as ArrayMesh, scar_xfs)
	_add_multimesh("RheoRingingLavaBlisters", _protos["bellblister"] as ArrayMesh, blister_xfs)
	_add_multimesh("RheoZeoliteCombPlates", _protos["combplate"] as ArrayMesh, comb_xfs)
	_add_multimesh("RheoThroatSkinShards", _protos["throatskin_shard"] as ArrayMesh, shard_xfs)
	_add_multimesh("RheoEtchHaloFrost", _protos["etchfrost"] as ArrayMesh, frost_xfs)
	_add_multimesh("RheoSeleniumRime", _protos["selrime"] as ArrayMesh, sel_xfs)
	_add_multimesh("RheoStarEggShells", _protos["staregg_shell"] as ArrayMesh, egg_shell_xfs)
	_add_multimesh("RheoStarEggCores", _protos["staregg_core"] as ArrayMesh, egg_core_xfs)

	stats["chokecoral"] = coral_xfs.size() + _throat_jaws.size()
	stats["wirevein"] = wire_xfs.size()
	stats["foamreef"] = foam_xfs.size()
	stats["fluxcreeper"] = creep_xfs.size() + _throat_creepers.size()
	stats["live_guilds"] = int(stats["chokecoral"]) + int(stats["wirevein"]) + int(stats["foamreef"]) + int(stats["fluxcreeper"])

	stats["staregg"] = egg_core_xfs.size()
	stats["throatcollar"] = collar_xfs.size()
	stats["bismuthnest"] = bism_xfs.size()
	stats["scarplug"] = scar_xfs.size()
	stats["bellblister"] = blister_xfs.size()
	stats["combplate"] = comb_xfs.size()
	stats["flutter_skins"] = _flutter_skins.size()
	stats["throatskin"] = _flutter_skins.size() + shard_xfs.size()
	stats["etchhalo"] = frost_xfs.size() + sel_xfs.size() + _throat_frosts.size()
	stats["surface_byproducts"] = int(stats["staregg"]) + int(stats["throatcollar"]) + int(stats["bismuthnest"]) + int(stats["scarplug"]) + int(stats["bellblister"]) + int(stats["combplate"]) + int(stats["throatskin"]) + int(stats["etchhalo"])

	# 4. REAGENT SETPIECE, REAL `.GLB` RIGS & WILD RANJ TRADE GOODS (`PLAN.md` §§4.1, 6.1-6.3a)
	var camp_off := Vector2(-30.0, -24.0) if is_showcase else Vector2(18.0, 14.0)
	var rx := clampf(v0.x + camp_off.x, bx.x + 18.0, bx.z - 18.0)
	var rz := clampf(v0.z + camp_off.y, bx.y + 18.0, bx.w - 18.0)
	var ry: float = float(sampler.call("terrain_h", rx, rz))
	if ry > float(sampler.call("water_h", rx, rz)) + 0.35:
		_build_reagent_and_retort_setpiece(Vector3(rx, ry, rz), 0.45)
		stats["reagent_sets"] = 1

		# Andaru Rheolith Fume Condenser Rig / Ranj Steam Kiln / Bismuth Pendulum Shrine + Trade Cargo
		var rig_path := "res://data/stations/andaru_dzagh_kulanewa/andaru_rheolith_fume_condenser_rig.glb"
		if _active_subkind in ["ring_fault_ranj", "kipuka_ranj", "hykkousoi_mulch"]:
			rig_path = "res://data/stations/ringsea_throne/throne_fumarole_ranj_steam_kiln_rig.glb"
		elif biome_id in ["godthrone", "firebliss"]:
			rig_path = "res://data/stations/seers_amber/seer_bismuth_anomaly_pendulum_shrine_rig.glb"
		if not ResourceLoader.exists(rig_path):
			rig_path = "res://data/stations/andaru_dzagh_kulanewa/andaru_rheolith_fume_condenser_rig.glb"
		var rig_x := clampf(rx + 4.8, bx.x + 14.0, bx.z - 14.0)
		var rig_z := clampf(rz - 2.6, bx.y + 14.0, bx.w - 14.0)
		var rig_y: float = float(sampler.call("terrain_h", rig_x, rig_z))
		var rig_lo := rig_y
		for k4: int in 4:
			var a4 := float(k4) * PI * 0.5 + 0.35
			rig_lo = minf(rig_lo, float(sampler.call("terrain_h", rig_x + cos(a4) * 1.45, rig_z + sin(a4) * 1.45)))
		var rig_node := _spawn_glb(_root, rig_path, Vector3(rig_x, rig_lo - 0.12, rig_z), -0.55, 1.0)
		if rig_node != null:
			stats["trade_rigs_and_goods"] = int(stats["trade_rigs_and_goods"]) + 1
			if rig_y - rig_lo > 0.35:
				var pl := MeshInstance3D.new()
				var pl_bm := BoxMesh.new()
				var pl_h := (rig_y - rig_lo) + 0.18
				pl_bm.size = Vector3(2.75, pl_h, 2.75)
				pl.mesh = pl_bm
				pl.material_override = _mats["mullite_shell"]
				pl.position = Vector3(rig_x, rig_lo - 0.10 - pl_h * 0.5 + 0.08, rig_z)
				pl.rotation.y = -0.55
				_root.add_child(pl)

		var ranj_check := ranj_viability(380.0, Vector2(rx - v0.x, rz - v0.z).length(), 0.65 if _active_subkind == "hykkousoi_mulch" else 0.25, 1150.0)
		if bool(ranj_check["fruiting"]):
			stats["ranj_fruiting_sites"] = 1
		for cg_spec: Array in [
			["res://data/props/trade/sulfur_block_stack.glb", Vector2(-2.4, 1.8), 0.2],
			["res://data/props/trade/throne_wild_ranj_resin_fardel.glb", Vector2(2.2, 1.9), -0.4],
			["res://data/props/trade/zeijani_silbaru_silver_tuff_coffer.glb", Vector2(0.4, 2.4), 0.7],
		]:
			var gx := clampf(rx + (cg_spec[1] as Vector2).x, bx.x + 12.0, bx.z - 12.0)
			var gz := clampf(rz + (cg_spec[1] as Vector2).y, bx.y + 12.0, bx.w - 12.0)
			var gy_c: float = float(sampler.call("terrain_h", gx, gz))
			if _spawn_glb(_root, str(cg_spec[0]), Vector3(gx, gy_c - 0.03, gz), float(cg_spec[2]), 1.0) != null:
				stats["trade_rigs_and_goods"] = int(stats["trade_rigs_and_goods"]) + 1

	# 5. `KHAZARD` WIRING (`heat` on vitriolic throat, `acid` on `SiF4` etch-halo vent, `crust` on lava-blister bench)
	if hazard_world != null:
		var hy0: float = float(sampler.call("terrain_h", v0.x, v0.z))
		hazard_world.hazards.add(KHazard.record("rheolith_vitriolic_throat_heat_" + station_id, Vector3(v0.x, hy0, v0.z), {
			"kind": "heat", "danger": 0.92, "dose": 0.85, "shape": {"type": "cyl", "r": 11.0, "h": 12.0}, "look": false,
		}))
		stats["hazards_added"] = int(stats["hazards_added"]) + 1
		if vents.size() > 1:
			var v1: Vector3 = vents[1]
			var hy1: float = float(sampler.call("terrain_h", v1.x, v1.z))
			hazard_world.hazards.add(KHazard.record("rheolith_sif4_etchhalo_acid_" + station_id, Vector3(v1.x, hy1, v1.z), {
				"kind": "acid", "danger": 0.68, "dose": 0.60, "shape": {"type": "cyl", "r": 9.5, "h": 5.5}, "look": false,
			}))
			stats["hazards_added"] = int(stats["hazards_added"]) + 1

	last_stats = stats
	sync_now()
	return stats


func sync_now() -> void:
	if _active_key.is_empty():
		return
	var ap := float(_throat_state.get("aperture", 0.46))
	var fr := float(_throat_state.get("frost", 0.18))
	var h_scale := float(_throat_state.get("heightScale", 1.0))
	var poisoned := str(_throat_state.get("state", "")) == "poisoned"
	var jaw_s := 0.85 + 1.15 * (1.0 - ap)
	var creep_s := (0.55 + 0.95 * clampf(float(_doses.get("fluxSalt", 0.0)) + 0.22, 0.0, 1.2)) * (0.48 if poisoned else 1.0)
	var frost_s := 0.45 + 1.05 * fr

	for jn: Node3D in _throat_jaws:
		if jn != null:
			jn.scale = Vector3(jaw_s, jaw_s * (0.76 if poisoned else 1.08), jaw_s)
	for cn: Node3D in _throat_creepers:
		if cn != null:
			cn.scale = Vector3.ONE * creep_s
	for fn: Node3D in _throat_frosts:
		if fn != null:
			fn.scale = Vector3.ONE * frost_s
	for wi: int in _steam_wisps.size():
		var w := _steam_wisps[wi]
		if w != null:
			var s_jet := clampf(h_scale, 0.12, 2.4) if wi == 0 else 1.0
			w.scale = Vector3(lerpf(0.75, 1.25, clampf(s_jet * 0.5, 0.0, 1.0)), s_jet, lerpf(0.75, 1.25, clampf(s_jet * 0.5, 0.0, 1.0)))


func _process(_delta: float) -> void:
	if _active_key.is_empty() or _flutter_skins.is_empty():
		return
	var t_sec := float(Time.get_ticks_msec()) * 0.001
	var h_scale := float(_throat_state.get("heightScale", 1.0))
	var amp := 0.13 + 0.09 * minf(2.0, h_scale)
	for i: int in _flutter_skins.size():
		var sk := _flutter_skins[i]
		if sk == null:
			continue
		var fl := amp * sin(t_sec * 4.2 + _flutter_phases[i])
		var bas0: Basis = _flutter_base_bas[i]
		sk.basis = bas0 * Basis.from_euler(Vector3(0.14 + fl, 0.0, fl * 0.55))

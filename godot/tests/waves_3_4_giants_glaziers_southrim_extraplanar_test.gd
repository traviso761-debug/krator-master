# Waves 3 & 4, Giants (Talovolci & Vrivolci), Glaziers, South Rim (Warden & Kraghoul) & Extraplanar:
# runtime wiring and structural checks (`godot/tests/waves_3_4_giants_glaziers_southrim_extraplanar_test.gd`).
# Run headless:
#   KRATOR_VRAM=none godot --headless --path godot --script res://tests/waves_3_4_giants_glaziers_southrim_extraplanar_test.gd
extends SceneTree

const STATION_DIRS := ["iziz_vassals", "hykkousoi_scyvoi", "giants", "glaziers", "south_rim", "extraplanar"]
const KIT_GLBS := [
	"res://data/props/world/iziz_vassals_trailside_kit.glb",
	"res://data/props/world/hykkousoi_scyvoi_trailside_kit.glb",
	"res://data/props/world/giants_glaziers_trailside_kit.glb",
	"res://data/props/world/south_rim_extraplanar_trailside_kit.glb",
]
const CARGO := [
	"marr_rrom_puncheon_cask", "dilihan_potash_salt_cask", "eidolon_sky_poppy_ampoule_crate",
	"hykkousoi_murex_nacre_amphora_crate", "scyvoi_myrrh_and_felt_bale",
	"talovolci_scinropos_hawser_coil", "vrivolci_nitre_saltpeter_cask", "glazier_leaded_moonglass_crate",
	"warden_mist_tea_and_saffron_pannier", "kraghoul_melinbru_and_obsidian_cask",
]
const MANIFESTS := [
	"res://tools/godot_native_garments/out/iziz_vassals_props_manifest.json",
	"res://tools/godot_native_garments/out/hykkousoi_scyvoi_props_manifest.json",
	"res://tools/godot_native_garments/out/talovolci_glaziers_props_manifest.json",
	"res://tools/godot_native_garments/out/south_rim_extraplanar_props_manifest.json",
]
const WORLD_KEYS := {
	"iziz": 3, "marr": 3, "pylon": 1, "talia": 2, "shell": 1, "hykkousoi": 9, "scyvoi": 7,
	"talovolci": 4, "vrivolci": 4, "laitwal": 6, "warden": 4, "kraghoul": 3, "anomaly": 8,
}
const ALIAS_CHECKS := {
	"world-ys": "hykkousoi", "borunsa": "scyvoi", "free_giants": "vrivolci", "glaziers": "laitwal",
	"south-rim": "warden", "sunstep": "kraghoul", "extraplanar": "anomaly", "xedaz": "marr",
}
const FAUNA := ["scyvoi_fire_salamander_riding", "scyvoi_fire_salamander_war_barded", "scyvoi_fire_salamander_draught_yoke"]

var fails := 0


func ok(name: String, pass_: bool, detail: String = "") -> void:
	if not pass_:
		fails += 1
	print(("PASS  " if pass_ else "FAIL  ") + name + (("  (" + detail + ")") if detail != "" else ""))


func _initialize() -> void:
	_check_stations()
	_check_world_placements()
	_check_setpieces()
	_check_cargo()
	_check_props_and_edibles()
	_check_fauna()
	print("%s: %d failed" % ["FAIL" if fails > 0 else "PASS", fails])
	quit(1 if fails > 0 else 0)


func _station_ids() -> Array:
	var ids: Array = []
	for d: String in STATION_DIRS:
		var dir := DirAccess.open("res://data/stations/" + d)
		if dir == null:
			continue
		for f: String in dir.get_files():
			if f.ends_with(".glb"):
				ids.append(f.get_basename())
	ids.sort()
	return ids


func _check_stations() -> void:
	var ids := _station_ids()
	ok("55 new hero-station GLBs on disk", ids.size() == 55, "found %d" % ids.size())
	var unregistered: Array = []
	var bad: Array = []
	for sid: String in ids:
		if not KratorHeroStationRig.STATION_SPECS.has(sid):
			unregistered.append(sid)
			continue
		var spec: Dictionary = KratorHeroStationRig.STATION_SPECS[sid]
		if not FileAccess.file_exists(String(spec["glb_path"])):
			bad.append(sid + ":glb")
			continue
		var rig := KratorHeroStationRig.make(sid) as KratorHeroStationRig
		if rig == null:
			bad.append(sid + ":make")
			continue
		var cols := rig.get_collider_count()
		var piv := rig._pivots.size()
		var meshes := rig.find_children("*", "MeshInstance3D", true, false).size()
		if cols <= 0 or piv <= 0 or meshes <= 0:
			bad.append("%s:cols=%d,pivots=%d,meshes=%d" % [sid, cols, piv, meshes])
		for k: String in ["title", "prompt", "lore", "npc_clip", "audio_kind"]:
			if String(spec.get(k, "")) == "":
				bad.append(sid + ":no " + k)
		rig.free()
	ok("every new station is registered in STATION_SPECS (zero orphans)", unregistered.is_empty(), str(unregistered))
	ok("every new station instantiates with colliders, animated pivots, meshes and full text", bad.is_empty(), str(bad))


func _check_world_placements() -> void:
	var placed_ids := {}
	for wk: String in KratorHeroStationRig.WORLD_STATION_PLACEMENTS.keys():
		for p: Dictionary in KratorHeroStationRig.WORLD_STATION_PLACEMENTS[wk]:
			placed_ids[String(p.get("station_id", ""))] = wk
	var unplaced: Array = []
	for sid: String in _station_ids():
		if not placed_ids.has(sid):
			unplaced.append(sid)
	ok("every new station has a world placement", unplaced.is_empty(), str(unplaced))
	var wrong: Array = []
	for wk: String in WORLD_KEYS.keys():
		var root := Node3D.new()
		var got := KratorHeroStationRig.place_world_stations(root, wk)
		if got.size() != int(WORLD_KEYS[wk]):
			wrong.append("%s:%d/%d" % [wk, got.size(), int(WORLD_KEYS[wk])])
		root.free()
	ok("place_world_stations spawns every new world's stations", wrong.is_empty(), str(wrong))
	var amiss: Array = []
	for a: String in ALIAS_CHECKS.keys():
		var r := KratorHeroStationRig.resolve_world_key(a)
		if r != String(ALIAS_CHECKS[a]):
			amiss.append("%s->%s" % [a, r])
	ok("world-key aliases resolve to the new worlds", amiss.is_empty(), str(amiss))


func _check_setpieces() -> void:
	for k: String in KIT_GLBS:
		ok("kit listed in KIT_GLBS: " + k.get_file(), KratorTrailsideSetpieces.KIT_GLBS.has(k))
	KratorTrailsideSetpieces.ensure_prototypes_loaded()
	var mine: Array = []
	for key: String in KratorTrailsideSetpieces.SETPIECE_SPECS.keys():
		if KIT_GLBS.has(String((KratorTrailsideSetpieces.SETPIECE_SPECS[key] as Dictionary).get("glb", ""))):
			mine.append(key)
	ok("34 new setpieces specified", mine.size() == 34, "found %d" % mine.size())
	var bad: Array = []
	for key: String in mine:
		if not KratorTrailsideSetpieces.has_root(key):
			bad.append(key + ":no root")
			continue
		var n := KratorTrailsideSetpieces.instantiate_setpiece(key)
		if n == null:
			bad.append(key + ":null")
			continue
		var bodies := n.find_children("*", "StaticBody3D", true, false).size()
		var meshes := n.find_children("*", "MeshInstance3D", true, false).size() + (1 if n is MeshInstance3D else 0)
		if bodies <= 0 or meshes <= 0:
			bad.append("%s:bodies=%d,meshes=%d" % [key, bodies, meshes])
		n.free()
	ok("every new setpiece instantiates with colliders and meshes", bad.is_empty(), str(bad))
	var routes := {
		"marr": "Marr_CistalEstuaryGaritaBeacon", "scyvoi": "Scyvoi_KopjeTamgaBoundaryBoulder",
		"talovolci": "Talovolci_OghamSpiralStandingStone", "vrivolci": "Vrivolci_FirstRiserBrokenFetterPillar",
		"laitwal": "Laitwal_StairFootFifthTreatyStele", "warden": "Warden_BenchLipOctagonWayshrine",
		"kraghoul": "Kraghoul_ObsidianAndCarapaceSaddleBarricade", "extraplanar": "Extraplanar_OphanimBrassEyedMonolith",
	}
	var miss: Array = []
	for c: String in routes.keys():
		var r := KratorTrailsideSetpieces.resolve_wfix_root({"culture": c, "kind": "milestone"}, "")
		if r != String(routes[c]):
			miss.append("%s->%s" % [c, r])
	ok("WFIX fixtures of the new cultures resolve to their own setpieces", miss.is_empty(), str(miss))


func _check_cargo() -> void:
	var bad: Array = []
	for pid: String in CARGO:
		if not FileAccess.file_exists("res://data/props/trade/%s.glb" % pid):
			bad.append(pid + ":glb")
		if not KratorItemCatalog.BASE_CONTAINER_SPECS.has(pid):
			bad.append(pid + ":spec")
		if KratorItemCatalog.cargo_rule(pid).is_empty():
			bad.append(pid + ":amounts")
	ok("10 new trade cargo props: GLB, container spec and cargo amounts", bad.is_empty(), str(bad))
	var pk: Array = []
	for c: String in ["marr", "scyvoi", "talovolci", "vrivolci", "glaziers", "warden", "kraghoul", "extraplanar"]:
		if KratorItemCatalog.resolve_packaging_culture(c) == "" or not KratorItemCatalog.PACKAGING_CULTURE_ALIASES.has(c):
			pk.append(c)
	ok("packaging aliases for the new cultures", pk.is_empty(), str(pk))


func _check_props_and_edibles() -> void:
	var gnp: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/godot_native_props.json"))
	var have := {}
	for p: Dictionary in gnp["props"]:
		have[String(p["id"])] = String(p.get("glb", ""))
	var expected := 0
	var missing: Array = []
	for m: String in MANIFESTS:
		var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(m))
		for p: Dictionary in doc["props"]:
			expected += 1
			var pid := String(p["id"])
			if not have.has(pid):
				missing.append(pid)
			elif not FileAccess.file_exists("res://data/characters/" + have[pid]):
				missing.append(pid + ":glb")
	ok("185 new hand props and edibles registered with GLBs", expected == 185 and missing.is_empty(), "expected=%d missing=%s" % [expected, str(missing)])
	var acts: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/activities.json"))
	var orphans: Array = []
	var wanted := ["hykkousoi", "scyvoi", "talovolci", "free_giants", "glaziers", "warden", "kraghoul"]
	for act: String in ["EAT", "DRINK", "TEA"]:
		var bp: Dictionary = (acts["activities"][act] as Dictionary).get("by_people", {})
		for ppl: String in wanted:
			if not bp.has(ppl):
				continue
			for hand: String in (bp[ppl]["prop"] as Dictionary).keys():
				var pid := String(bp[ppl]["prop"][hand])
				if not have.has(pid):
					orphans.append("%s/%s:%s" % [act, ppl, pid])
	ok("the new peoples' EAT/DRINK/TEA props all resolve", orphans.is_empty(), str(orphans))
	var eat_bp: Dictionary = (acts["activities"]["EAT"] as Dictionary)["by_people"]
	var no_eat: Array = []
	for ppl: String in wanted:
		if not eat_bp.has(ppl):
			no_eat.append(ppl)
	ok("every new people has an EAT activity", no_eat.is_empty(), str(no_eat))


func _check_fauna() -> void:
	var sp := KratorCaravanSpawner.make()
	get_root().add_child(sp)
	var bad: Array = []
	for f: String in FAUNA:
		var r: Dictionary = sp.spawn_fauna(f, (KratorCaravanSpawner.FAUNA_SPECS[f] as Dictionary)["tack_slots"])
		if r.is_empty() or r.get("root") == null:
			bad.append(f + ":spawn")
			continue
		var ap := r.get("anim_player") as AnimationPlayer
		if ap == null or not ap.has_animation(String(r["move_clip"])) or String(r["move_clip"]) != "walk":
			bad.append(f + ":clips")
		(r["root"] as Node).free()
	sp.queue_free()
	ok("3 Scyvoi fire-salamander mounts spawn with tack slots and walk/idle clips", bad.is_empty(), str(bad))

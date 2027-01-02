extends Node3D
## GOD'S HEARTH'S STATIONS IN THE XANADU SPHERE (2026-12-09; xanadu/xa_godshearth.gd has the biome's mask and heat). Each of
## the five stations (biomes/godshearth PLAN.md section 7) is built by the station's OWN builder, called in place
## (godot/CLAUDE.md rule 8): godot/godshearth/gh_station_look.gd apply_station, the same call the biome testbed makes, here on
## the drawn ground through a sampler that reads the open world's region (RegionSampler: terrain_h is region.height_at, water_h
## its lakes), its station box centred on the station's drawn point. So the station's own pieces stand where it stands: the Grand
## Prismatic Spring and its hot pools and mud-cauldrons with their geyserite and bacterial aprons (gh_prismatic_spring.gdshader),
## the geyserite cone and its eruption, the sulfur fumarole collars and fallen opalized logs, the steam plumes, the hearth trees
## in their five stages round the springs, and the seven endemic fauna, stepped by the station's own _process.
## What the open world adds:
##   - an empty world root: the station's page items and water (its _dress_buckets, _dress_items and its Water nodes) belong to
##     the page's own ground, so only what the station builds from its sampler is drawn (its synthetic pools, the hero spring)
##   - each pool it draws is registered as a vent (XaGodsHearth.add_vent), so the soil's heat the open world's placer grows trees
##     by is the station's own pools'. The pools are not dug (region.add_basin): the station seats its discs and their sinter
##     aprons on the ground it reads, 0.14 m over it, as on its page; a bowl dug after would leave them standing over a hole
##   - the station's shared assets (its flora prototypes, dressed once, and its steam texture) are built by the first station and
##     handed to the others: five builds of the same library cost 5x for nothing
## No lighter copy is written: the station's builder runs as it is. The one lightening is the fauna's own: its step skips any
## animal over 720 m from the camera (gh_fauna.gd step).

const GhStationLook := preload("res://godshearth/gh_station_look.gd")
const XaGH := preload("res://xanadu/xa_godshearth.gd")
const SamplerScript := preload("res://krator/biome_testbed_sampler.gd")

const WANT := ["stations", "springs", "grand_prismatic", "geysers", "hearth_trees", "fauna"]
const SiteGate := preload("res://xanadu/xa_site_gate.gd")
const BOX := 240.0                     # the station box's half size (the testbed's core box)
const POOL_T := {"prismatic": 82.0, "pool": 70.0, "mud": 88.0, "terrace": 52.0}   # a pool's rim temperature, C


## the station's sampler on the open world's ground: station-local x, z (the node's frame) to the scene's by OFF
class RegionSampler extends "res://krator/biome_testbed_sampler.gd":
	var region: RefCounted = null
	var off := Vector2.ZERO

	func terrain_h(x: float, z: float) -> float:
		return float(region.call("height_at", x + off.x, z + off.y))

	func water_h(x: float, z: float) -> float:
		var L: Dictionary = region.call("lake_at", x + off.x, z + off.y)
		return float(L["level"]) if not L.is_empty() else -1e9


var region: RefCounted = null
var sky: Object = null                 # the station's _process reads its host's sky (the dusk glow)
var looks := {}                        # station -> its GhStationLook
var records: Array = []                # [G data] {station, at: [x, y, z] (scene frame), springs: [...], stats}
var placed := {}                       # WANT kind -> count
var outside := 0                       # stations whose point the caldera's mask does not hold
var notes: Array = []
var defer := false                     # xanadu_open defer_stations: defer 3D station builds until within SiteGate.BUILD
var _first: Node3D = null              # first built station look, sharing flora prototypes and steam/radiator assets to later ones


func report() -> Dictionary:
	return {"want": WANT, "placed": placed, "outside": outside, "records": records, "notes": notes}


func place(p_region: RefCounted, p_sky: Object = null) -> void:
	region = p_region
	sky = p_sky
	for k: String in WANT:
		placed[k] = 0
	if not XaGH.load_mask():
		notes.append("no God's Hearth mask")
		return
	XaGH.vents.clear()
	var st := XaGH.stations()
	_first = null
	for i in XaGH.STATIONS.size():
		var sid: String = XaGH.STATIONS[i]
		var sp := st[i]
		if XaGH.d_at(sp.x, sp.y) >= 0.0:
			outside += 1
		var sc: Vector2 = region.call("sphere_to_scene", sp.x, sp.y)
		var look: Node3D = GhStationLook.new()
		look.name = "GodsHearth_" + sid
		look.position = Vector3(sc.x, 0.0, sc.y)
		add_child(look)
		var smp := RegionSampler.new()
		smp.region = region
		smp.off = sc
		smp.biome_id = "godshearth"
		smp.station_id = sid
		smp.core_box = Vector4(-BOX, -BOX, BOX, BOX)
		looks[sid] = look
		var rec := {"station": sid, "at": [sc.x, smp.terrain_h(0.0, 0.0), sc.y], "springs": [], "stats": {}}
		records.append(rec)
		placed["stations"] += 1
		if defer:
			SiteGate.register_deferred(look, smp.core_box, _build_look.bind(look, sid, sc, smp, rec))
		else:
			SiteGate.register(look, smp.core_box)
			_build_look(look, sid, sc, smp, rec)
	set_process(true)


func _build_look(look: Node3D, sid: String, sc: Vector2, smp: RegionSampler, rec: Dictionary) -> void:
	var t0 := Time.get_ticks_msec()
	if _first != null:
		_share_assets(_first, look)
	var empty := Node3D.new()
	empty.name = "EmptyPage"
	look.add_child(empty)
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	var stats: Dictionary = look.call("apply_station", sid, empty, smp, cam)
	empty.queue_free()
	if _first == null:
		_first = look
	var springs := _pools(look, sc)
	rec["springs"] = springs
	rec["stats"] = stats
	placed["springs"] += springs.size()
	placed["grand_prismatic"] += 1 if look.find_child("GrandPrismaticHeroSpring", true, false) != null else 0
	placed["geysers"] += 1 if look.find_child("HeroGeyseriteCone", true, false) != null else 0
	placed["hearth_trees"] += int(stats.get("hearth_trees", 0))
	placed["fauna"] += int(stats.get("fauna_total", 0))
	if defer:
		print("[stations] godshearth/%s built in %d ms" % [sid, Time.get_ticks_msec() - t0])


## the station's shared assets from the first station's look (its flora prototypes, dressed; its steam texture; its radiator
## material for the dusk glow): the station builds them once, in _ensure_shared_assets, when its flag is unset
func _share_assets(src: Node3D, dst: Node3D) -> void:
	for k: String in ["_flora_protos", "_flora_by_species", "_tex_cache", "_radiator_mat", "_steam_tex"]:
		dst.set(k, src.get(k))
	dst.set("_flora_ready", true)


## the pools the station drew (its spring discs and hot pools, by their nodes' names): each registered as a vent. Returns their
## records (scene frame; "ground" the drawn ground under the disc's centre)
func _pools(look: Node3D, sc: Vector2) -> Array:
	var out: Array = []
	var root := look.get_node_or_null("GodsHearthClimaxPass")
	if root == null:
		return out
	for ch: Node in root.get_children():
		var mi := ch as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var nm := str(mi.name)
		var kind := ""
		if nm.begins_with("GrandPrismaticHeroSpring") or nm.begins_with("PrismaticSpringDisc"):
			kind = "prismatic"
		elif nm.begins_with("CalderaHotPool"):
			var sm := mi.material_override as ShaderMaterial
			var mode := int(sm.get_shader_parameter("spring_mode")) if sm != null and sm.get_shader_parameter("spring_mode") != null else 0
			kind = "mud" if mode == 2 else ("pool" if mode == 1 else "prismatic")
		else:
			continue
		var bb := mi.mesh.get_aabb()
		var r := 0.5 * maxf(bb.size.x, bb.size.z)
		var p := look.position + mi.position
		var sp: Vector2 = region.call("scene_to_sphere", p.x, p.z)
		XaGH.add_vent(sp.x, sp.y, r, float(POOL_T.get(kind, 70.0)))
		out.append({"kind": kind, "at": [p.x, p.y, p.z], "r": r, "ground": float(region.call("height_at", p.x, p.z))})
	return out


## the stations' fauna step on the camera (gh_station_look.gd _process steps them; it takes the camera it was given, and at
## place time the open world's camera may not be in yet)
func _process(_dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	for look_v: Variant in looks.values():
		var look := look_v as Node3D
		if look.get("_active_cam") != cam:
			look.set("_active_cam", cam)

extends Node3D
## OIDONG AND THE HIGH RIFT'S STATIONS IN THE XANADU SPHERE (2026-12-10; the owner: "reconcile our oidong, high rift, godshearth
## implementations to its upgrades", Gemini's biome pass, claude/charming-rubin-aa913c). The nine stations of the two biomes
## (biomes/oidong/PLAN-STATIONS.md: the valley's headwall, the passes, the Cold Hearths, the Lotus Mirror; biomes/highrift/PLAN.md
## section 6: the Caldron, the Mirror, the Dorsal Wedge, the Coulee, the Singing Gjar) are each built by the stations' OWN builder,
## called in place (godot/CLAUDE.md rule 8): godot/oidong_highrift/oh_region_look.gd apply_station, the call the biome testbed
## makes, here on the drawn ground. Its crags and ranges, the 300 m headwall cataract, Longsong's Rock's buttresses, the Cold
## Hearths' spring, the tors and mani walls, the sinter staircase, the fault mirror, the coulee's lobes and aufeis, the Singing
## Gjar's chasm, the shrines, the stations' own trees in their five stages (oh_flora.gd) and their animals (oh_serene_fauna.gd,
## xanadu/xa_fauna.gd), stepped by the station's own _process.
##
## The frame. The station builds in its PAGE's frame: its pieces at the page's metres (the station's box, from the testbed's
## manifest, e.g. the valley's 1580..2180 x -236..364), at the page's heights (a few seats are absolute: the valley's cataract
## foot over 1,928 m, the Caldron's pool at 2,580 m, the Gjar's beck at 3,394 m). Its sampler here (RegionSampler) reads the open
## world's ground through two shifts, and its node carries the inverse, so every piece lands on the drawn ground:
##   - across: the box's centre is the station's drawn point (its pin on the map, baked into the biome's mask by
##     openworld/xanadu-sphere/tools/bake_biome_mask.py), so page (x, z) is scene (x, z) + off
##   - up: dy, the page's ground at the box's centre (its far terrain, the station's export) less the drawn ground at the pin; the
##     sampler reads the drawn ground + dy, the node stands dy lower. A piece the page seats at its own absolute height stands as
##     far over the drawn ground as it stood over the page's
## What the open world leaves out:
##   - the page's own items and water (apply_station's world root is empty here, as in xa_godshearth_sites.gd): they belong to the
##     page's ground
##   - the station's sky: oh_region_look.gd tunes its host's sky (get_parent().get("sky")); this node offers none, so one station
##     does not re-fog the whole world
## No lighter copy is written. The station's shared assets (its flora prototypes and 1K materials, the mountain shader) are built
## by the first station and handed to the others, as God's Hearth's are.
## Between the stations the placer (xa_flora.gd) still plants the Xanadu library's species: OhFlora's species in the valleys at
## large are the next step (the masks are baked for it).

const OhRegionLook := preload("res://oidong_highrift/oh_region_look.gd")
const SamplerScript := preload("res://krator/biome_testbed_sampler.gd")

const MANIFEST := "res://data/biome-testbed/manifest.json"
const BIOMES := {
	"oidong": {"mask": "res://data/xanadu-sphere/biomes/oidong_valley.json", "stations": ["valley", "passes", "hearths", "lotus-mirror"]},
	"highrift": {"mask": "res://data/xanadu-sphere/biomes/high_rift.json", "stations": ["valley", "mirror", "wedge", "coulee", "gjar"]},
}
const WANT := ["stations", "landmarks", "shrines", "trees", "understory", "fauna"]


## the station's sampler on the open world's ground: page (x, z) to the scene's by off, heights lifted by dy
class RegionSampler extends "res://krator/biome_testbed_sampler.gd":
	var region: RefCounted = null
	var off := Vector2.ZERO
	var dy := 0.0

	func terrain_h(x: float, z: float) -> float:
		return float(region.call("height_at", x + off.x, z + off.y)) + dy

	func water_h(x: float, z: float) -> float:
		var L: Dictionary = region.call("lake_at", x + off.x, z + off.y)
		return float(L["level"]) + dy if not L.is_empty() else -1e9


var region: RefCounted = null
var looks := {}                        # "biome/station" -> its OhRegionLook
var records: Array = []                # [G data] {biome, station, at: [x, y, z] (scene frame, the pin on the ground), off, dy, stats}
var placed := {}                       # WANT kind -> count
var notes: Array = []


func report() -> Dictionary:
	return {"want": WANT, "placed": placed, "records": records, "notes": notes}


## the testbed's station records (its manifest: each station's box, its far terrain)
static func _stations_of(biome: String) -> Dictionary:
	var out := {}
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST)) if FileAccess.file_exists(MANIFEST) else null
	if not (doc is Dictionary):
		return out
	for b_v: Variant in ((doc as Dictionary).get("biomes", []) as Array):
		var b: Dictionary = b_v
		if str(b.get("id", "")) != biome:
			continue
		out["_biome"] = b
		for s_v: Variant in (b.get("stations", []) as Array):
			out[str((s_v as Dictionary).get("id", ""))] = s_v
	return out


## the station's pin in the sphere's frame (the biome's mask, its stations' drawn points)
static func _pin(mask_json: String, sid: String) -> Variant:
	if not FileAccess.file_exists(mask_json):
		return null
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(mask_json))
	if not (doc is Dictionary):
		return null
	var st: Dictionary = (doc as Dictionary).get("stations", {})
	if not st.has(sid):
		return null
	var dr: Array = (st[sid] as Dictionary)["drawn"]
	return Vector2(float(dr[0]), float(dr[1]))


## the page's ground at the box's centre (the station's far terrain only: the core's world.json is 2-10 MB, and its centre is
## what the shift needs)
static func page_h(biome_rec: Dictionary, st: Dictionary, c: Vector2) -> float:
	var smp := SamplerScript.new()
	var far := str(st.get("far_terrain_path", ""))
	smp.setup(biome_rec, st, null, far, far)
	return float(smp.terrain_h(c.x, c.y))


func place(p_region: RefCounted, only: Array = []) -> void:
	region = p_region
	for k: String in WANT:
		placed[k] = 0
	var first: Node3D = null
	for biome: String in BIOMES.keys():
		var srec := _stations_of(biome)
		if srec.is_empty():
			notes.append("%s: not in the testbed's manifest" % biome)
			continue
		for sid: String in (BIOMES[biome]["stations"] as Array):
			var key := biome + "/" + sid
			if not only.is_empty() and not only.has(key):
				continue
			var pin: Variant = _pin(str(BIOMES[biome]["mask"]), sid)
			if pin == null or not srec.has(sid):
				notes.append("%s: no pin or no station record" % key)
				continue
			var st: Dictionary = srec[sid]
			var bx: Array = st.get("box", [-240, -240, 240, 240])
			var c := Vector2(0.5 * (float(bx[0]) + float(bx[2])), 0.5 * (float(bx[1]) + float(bx[3])))
			var sc: Vector2 = region.call("sphere_to_scene", (pin as Vector2).x, (pin as Vector2).y)
			var gy := float(region.call("height_at", sc.x, sc.y))
			var dy := page_h(srec["_biome"], st, c) - gy
			var look: Node3D = OhRegionLook.new()
			look.name = ("OH_%s_%s" % [biome, sid]).validate_node_name()
			look.position = Vector3(sc.x - c.x, -dy, sc.y - c.y)
			add_child(look)
			if first != null:
				_share_assets(first, look)
			var smp := RegionSampler.new()
			smp.region = region
			smp.off = sc - c
			smp.dy = dy
			smp.biome_id = biome
			smp.station_id = sid
			smp.core_box = Vector4(float(bx[0]), float(bx[1]), float(bx[2]), float(bx[3]))
			var empty := Node3D.new()
			empty.name = "EmptyPage"
			look.add_child(empty)
			var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
			var stats: Dictionary = look.call("apply_station", biome, sid, empty, smp, cam)
			empty.queue_free()
			if first == null:
				first = look
			look.set_meta("sampler", smp)
			looks[key] = look
			records.append({"biome": biome, "station": sid, "at": [sc.x, gy, sc.y], "off": [sc.x - c.x, sc.y - c.y], "dy": dy,
				"stats": stats})
			placed["stations"] += 1
			placed["landmarks"] += int(stats.get("landmarks_built", 0))
			placed["shrines"] += int(stats.get("shrines_placed", 0))
			placed["trees"] += int(stats.get("trees_placed", 0))
			placed["understory"] += int(stats.get("understory_placed", 0))
			placed["fauna"] += int(stats.get("fauna_total", 0))


## the first station's shared assets (oh_region_look.gd _ensure_shared_assets builds them when _assets_ready is unset): its flora
## prototypes and their 1K materials, its PBR rock and sinter materials, the mountain shader, the texture cache. Each station keeps
## its own fauna (they hold its animals)
func _share_assets(src: Node3D, dst: Node3D) -> void:
	for k: String in ["_tex_cache", "_flora_protos", "_flora_mats", "_pbr_mats", "_mtn_shader"]:
		dst.set(k, src.get(k))
	dst.set("_assets_ready", true)

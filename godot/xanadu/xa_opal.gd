class_name XaOpal
extends RefCounted
## OPAL VALLEY IN THE XANADU SPHERE (2026-12-08). The biome's polygon on the map (regions.json "opal valley", baked by
## openworld/xanadu-sphere/tools/bake_biome_mask.py into a signed-distance mask in the sphere's drawn frame) says where the
## valley's own flora grows; its five stations (biomes/opalvalley PLAN.md section 6: glacier ET, upper bed Dfc, middle bed Cfb,
## lower bed Cfa, rift mouth Af), strung down the valley from the glacier to the rift's mouth, say which of its species.
##   the trees    godot/opalvalley/ov_opal_flora.gd's five natives in their five stages, by the station's own pools
##                (ov_station_look.gd _populate_opal_flora), a share left to Xanadu's kin of them (the agate tree's opal-bark...)
##   the floor    every own floor species the station pages grow (godot/data/biome-testbed/opalvalley/<station>/world.json's
##                op* items, Oidong's poppy and snow lotus on the cold beds), each in the station's own mix, plus the three
##                native ground species
##   the border   the valley's weight falls from 1 to 0 across BAND metres either side of the polygon's edge, the edge moved by
##                JITTER metres of noise and each plant drawn against the weight: a dithered ecotone, never a line
## [G data] except build_protos, which reads the station exports.

const KRand := preload("res://tests/rand/krand.gd")
const Smp := preload("res://krator/biome_testbed_sampler.gd")
const OvOpalFlora := preload("res://opalvalley/ov_opal_flora.gd")

const MASK_PNG := "res://data/xanadu-sphere/biomes/opal_valley.png"
const MASK_JSON := "res://data/xanadu-sphere/biomes/opal_valley.json"
const ST_DIR := "res://data/biome-testbed/opalvalley/"
const STATIONS := ["glacier", "upperbed", "middlebed", "lowerbed", "riftmouth"]
const BAND := 150.0                 # the border's half width, metres
const JITTER := 110.0               # the noise moving the edge, metres
const OWN_SHARE := 0.72             # of the trees inside, the share the valley's natives take (the rest Xanadu's kin)
const FLOOR_SHARE := 0.85           # of the floor's cells inside, the share the valley's own floor takes

## the station's tree pools (ov_station_look.gd _populate_opal_flora's, the repeats its weights)
const TREES := {
	"glacier": ["cryospire", "cryospire", "prismkrummholz"],
	"upperbed": ["prismkrummholz", "cryospire", "nacrepagoda"],
	"middlebed": ["opalbark_hero", "opalbark_hero", "sintercandelabra", "nacrepagoda", "prismkrummholz"],
	"lowerbed": ["opalbark_hero", "nacrepagoda", "nacrepagoda", "sintercandelabra"],
	"riftmouth": ["nacrepagoda", "nacrepagoda", "opalbark_hero", "prismkrummholz"],
}
const NATIVE_UG := {
	"glacier": ["ov_hyalitecushion", "ov_hyalitecushion", "ov_nacrelily"],
	"upperbed": ["ov_hyalitecushion", "ov_prismfern", "ov_nacrelily"],
	"middlebed": ["ov_prismfern", "ov_nacrelily", "ov_nacrelily"],
	"lowerbed": ["ov_prismfern", "ov_prismfern", "ov_nacrelily"],
	"riftmouth": ["ov_prismfern", "ov_prismfern", "ov_nacrelily"],
}
## the station pages' items taken as floor species besides the op* ones (whole plants, one item each)
const TREE_SPECIES := ["opalbark_hero", "nacrepagoda", "sintercandelabra", "cryospire", "prismkrummholz"]
## the floor species of the water's edge (the beds' pools and streams): placed only where the ground is damp
const WET := ["opreed", "opsedge", "oppad", "opcurtain", "opsundew", "ophorsetail", "opmistbegonia"]
## the floor species on the water itself (on the lakes, in place of Xanadu's lotus: xa_flora._opal_cluster)
const WATER := ["oppad"]
const FLOOR_EXTRA := ["poppy", "snowlotus"]
## the glacier's seracs: a station feature, placed by xa_opal_sites.gd, not by the floor
const FEATURE_ITEMS := ["serac"]

static var band := BAND            # the test's negative sets both to 0: a hard edge
static var jitter := JITTER
static var _mask := {}              # the baked mask: {img, box, cell, n, scale, stations (sphere frame)}
static var floor_mix := {}          # station -> [[species, cumulative weight]...]


static func load_mask() -> bool:
	if not _mask.is_empty():
		return true
	if not FileAccess.file_exists(MASK_JSON):
		return false
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(MASK_JSON))
	var img := Image.load_from_file(ProjectSettings.globalize_path(MASK_PNG))
	if not (doc is Dictionary) or img == null:
		return false
	img.convert(Image.FORMAT_L8)
	var st := PackedVector2Array()
	for s: String in STATIONS:
		var dr: Array = ((doc["stations"] as Dictionary)[s] as Dictionary)["drawn"]
		st.append(Vector2(float(dr[0]), float(dr[1])))
	var bx: Array = doc["box"]
	_mask = {"img": img, "data": img.get_data(), "box": Vector4(bx[0], bx[1], bx[2], bx[3]), "cell": float(doc["cell"]),
		"nx": int((doc["n"] as Array)[0]), "nz": int((doc["n"] as Array)[1]), "scale": float(doc["scale"]), "stations": st}
	return true


static func loaded() -> bool:
	return not _mask.is_empty()


## the signed distance to the valley's edge at a point of the sphere's frame, metres (negative inside); far outside the box, its
## distance to the box plus the mask's clamp
static func d_at(sx: float, sz: float) -> float:
	if _mask.is_empty():
		return 1e9
	var b: Vector4 = _mask["box"]
	var c: float = _mask["cell"]
	var nx: int = _mask["nx"]
	var nz: int = _mask["nz"]
	var fx := (sx - b.x) / c - 0.5
	var fz := (sz - b.y) / c - 0.5
	if fx < 0.0 or fz < 0.0 or fx > float(nx - 1) or fz > float(nz - 1):
		var ox := maxf(maxf(b.x - sx, sx - b.z), 0.0)
		var oz := maxf(maxf(b.y - sz, sz - b.w), 0.0)
		return 2048.0 + Vector2(ox, oz).length()
	var i := int(fx)
	var j := int(fz)
	var tx := fx - float(i)
	var tz := fz - float(j)
	var i1 := mini(i + 1, nx - 1)
	var j1 := mini(j + 1, nz - 1)
	var D: PackedByteArray = _mask["data"]
	var a := lerpf(float(D[j * nx + i]), float(D[j * nx + i1]), tx)
	var bb := lerpf(float(D[j1 * nx + i]), float(D[j1 * nx + i1]), tx)
	return (lerpf(a, bb, tz) - 128.0) * float(_mask["scale"])


## the valley's weight at a point: 1 inside, 0 outside, the border band's edge moved by noise (smooth, ~0.4 km features)
static func weight(sx: float, sz: float) -> float:
	var d := d_at(sx, sz)
	if d > band + jitter + 10.0:
		return 0.0
	if d < -(band + jitter + 10.0):
		return 1.0
	if band <= 0.0:
		return 1.0 if d < 0.0 else 0.0
	var n := Smp.vnoise2(sx / 420.0, sz / 420.0, 7701) * 0.7 + Smp.vnoise2(sx / 130.0, sz / 130.0, 7703) * 0.3
	return 1.0 - smoothstep(-band, band, d + (n - 0.5) * 2.0 * jitter)


## where a point stands along the valley: 0 at the glacier's station .. 4 at the rift mouth's, from its nearest point on the
## stations' line (beyond the ends held at them)
static func along(sx: float, sz: float) -> float:
	if _mask.is_empty():
		return 2.0
	var st: PackedVector2Array = _mask["stations"]
	var p := Vector2(sx, sz)
	var best := INF
	var t_best := 0.0
	for k in st.size() - 1:
		var a := st[k]
		var ab := st[k + 1] - a
		var u := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var dd := p.distance_squared_to(a + ab * u)
		if dd < best:
			best = dd
			t_best = float(k) + u
	return t_best


## the station a plant at a point takes: its place along the valley, dithered so neighbouring stations' species interleave over
## ~600 m rather than switching at a line
static func station_at(sx: float, sz: float, u: float) -> String:
	var t := along(sx, sz) + (u - 0.5) * 0.9
	return STATIONS[clampi(int(round(t)), 0, 4)]


static func pick(list: Array, u: float) -> String:
	return str(list[int(u * list.size()) % list.size()]) if not list.is_empty() else ""


## the station's floor species, drawn by the station page's own mix (each item's count, square-rooted so the rare ones show)
static func floor_species(station: String, u: float) -> String:
	var mix: Array = floor_mix.get(station, [])
	if mix.is_empty():
		return ""
	var tot := float((mix[mix.size() - 1] as Array)[1])
	var r := u * tot
	for e: Array in mix:
		if r <= float(e[1]):
			return str(e[0])
	return str((mix[mix.size() - 1] as Array)[0])


## the valley's prototypes into the placer's library: the five native trees in their stages and three ground species
## (ov_opal_flora.gd), then the stations' floor species read from their exports, one prototype each ("ug|op<name>"), its
## instances' median scale kept as the record's ug_scale. Returns the counts. Runs on the placer's worker.
static func build_protos(protos: Dictionary, by_species: Dictionary) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var st := OvOpalFlora.build_prototypes(protos, by_species)
	for sp: String in TREE_SPECIES + NATIVE_UG["upperbed"]:
		if by_species.has(sp):
			(by_species[sp] as Dictionary)["opal"] = true
	var nf := 0
	var nfeat := 0
	var counts := {}                # station -> {species: count}
	var have := {}                  # species -> [count, station] of the station where it is commonest
	for s: String in STATIONS:
		counts[s] = {}
		var wj := ST_DIR + s + "/world.json"
		if not FileAccess.file_exists(wj):
			continue
		# its items only: its weather replaced the open world's from this worker, under the main thread's reads (Atmos.W freed
		# in use: the crash on the first frames after a load, 2026-12-22)
		var w := KratorWorld.build(wj, false)
		if w == null:
			continue
		var items := w.get_node_or_null("Items")
		if items != null:
			for child in items.get_children():
				if not (child is MultiMeshInstance3D):
					continue
				var mmi := child as MultiMeshInstance3D
				var km: Dictionary = mmi.get_meta("krator", {})
				var nm := str(km.get("name", mmi.name)).get_file()
				var is_feat := FEATURE_ITEMS.has(nm)
				if not (nm.begins_with("op") or FLOOR_EXTRA.has(nm) or is_feat):
					continue
				var mm := mmi.multimesh
				if mm == null or mm.mesh == null or mm.instance_count < 1:
					continue
				var sp := ("ov_" if not nm.begins_with("op") else "") + nm
				(counts[s] as Dictionary)[sp] = int((counts[s] as Dictionary).get(sp, 0)) + mm.instance_count
				if have.has(sp) and int((have[sp] as Array)[0]) >= mm.instance_count:
					continue
				have[sp] = [mm.instance_count, s]
				var sc := PackedFloat32Array()
				for k in mm.instance_count:
					sc.append(mm.get_instance_transform(k).basis.get_scale().y)
				sc.sort()
				var med := sc[sc.size() / 2]
				var ab := mm.mesh.get_aabb()
				var pkey := "ug|%s|a" % sp
				var mat := mmi.material_override
				if mat == null and mm.mesh.get_surface_count() > 0:
					mat = mm.mesh.surface_get_material(0)
				protos[pkey] = {"H": ab.size.y * med, "crown_r": 0.5 * maxf(ab.size.x, ab.size.z) * med,
					"parts": [{"mesh": mm.mesh, "material": mat, "use_colors": mm.use_colors, "opal_dressed": true}]}
				by_species[sp] = {"hero": [], "mid": [], "ug": [pkey], "ug_scale": med, "opal": true, "feature": is_feat}
		w.free()
	for sp: String in have.keys():
		if bool((by_species[sp] as Dictionary).get("feature", false)):
			nfeat += 1
		else:
			nf += 1
	# each station's floor mix: its own items (sqrt of their counts), the natives' ground species a fixed share
	floor_mix.clear()
	for s: String in STATIONS:
		var c: Dictionary = counts[s]
		var mix := []
		var acc := 0.0
		var names := c.keys()
		names.sort()
		for sp: String in names:
			if bool((by_species.get(sp, {}) as Dictionary).get("feature", true)) or WATER.has(sp):
				continue
			acc += sqrt(float(c[sp]))
			mix.append([sp, acc])
		var own := acc
		for ug: String in NATIVE_UG[s]:
			if by_species.has(ug):
				acc += 0.12 * own / 3.0 + 1.0
				mix.append([ug, acc])
		floor_mix[s] = mix
	return {"protos": int(st["protos"]) + nf + nfeat, "trees": TREES.size(), "native": int(st["species"]), "floor": nf,
		"features": nfeat, "ms": Time.get_ticks_msec() - t0}


## every species the valley places, by station (the audit's list)
static func species_by_station() -> Dictionary:
	var out := {}
	for s: String in STATIONS:
		var L := {}
		for sp: String in TREES[s]:
			L[sp] = "tree"
		for e: Array in (floor_mix.get(s, []) as Array):
			L[str(e[0])] = "floor"
		if s in ["middlebed", "lowerbed"]:
			L["oppad"] = "water"
		out[s] = L
	return out

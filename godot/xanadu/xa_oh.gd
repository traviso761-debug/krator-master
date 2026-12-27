class_name XaOidongHighRift
extends RefCounted
## OIDONG VALLEY AND THE HIGH RIFT'S FLORA IN THE XANADU SPHERE (2026-12-10; the owner: "plant that next", after the stations were
## fitted). The two biomes' polygons on the map (regions.json, baked by openworld/xanadu-sphere/tools/bake_biome_mask.py into
## signed-distance masks in the sphere's drawn frame, 1:20) say where their own flora grows; their nine stations are sited by
## xanadu/xa_oh_sites.gd, which runs each station's own builder (oidong_highrift/oh_region_look.gd) in place. Between them the open
## world's placer (xa_flora.gd) grows the stations' own species (oidong_highrift/oh_flora.gd, Gemini's five-stage flora: its six
## woody species and four floor species), each point taking the pools of its nearest station (dithered over ~300 m so neighbours
## interleave), as the station pages place them (oh_region_look.gd _populate_oh_flora):
##   Oidong:    the Lotus Mirror's and the valley's cherries, jade bamboo and temple cedars; the passes treeless (snow lotuses,
##              blue poppies); the Cold Hearths' spindles over bead-caps; the giant lotus on the valley's lakes
##   High Rift: the valley's opal canes; the Mirror's and the Coulee's golden larches; the Wedge treeless; the Gjar's opal canes
## Over the treeline (the placer's alpine zone) the woody species give way, but for the cold-hearth spindle, which stands on the
## ground's own heat. The border is a dithered ecotone BAND wide, as God's Hearth's and Opal Valley's.
## [G data] except build_protos, which builds and dresses meshes (on the placer's worker, into a library of its own that the
## placer merges between lattices: xa_flora.gd _merge_oh).

const KRand := preload("res://tests/rand/krand.gd")
const Smp := preload("res://krator/biome_testbed_sampler.gd")
const OhFlora := preload("res://oidong_highrift/oh_flora.gd")

const BIOMES := {
	"oidong": {"json": "res://data/xanadu-sphere/biomes/oidong_valley.json", "png": "res://data/xanadu-sphere/biomes/oidong_valley.png"},
	"highrift": {"json": "res://data/xanadu-sphere/biomes/high_rift.json", "png": "res://data/xanadu-sphere/biomes/high_rift.png"},
}
## the stations' pools (oh_region_look.gd _populate_oh_flora's, as they are), and the share of a cell's points with a tree
const POOLS := {
	"oidong/lotus-mirror": {"wood": ["shangri_cherry", "shangri_cherry", "jade_bamboo", "temple_cedar"], "floor": ["himalayan_blue_poppy"], "p": 0.34},
	"oidong/valley": {"wood": ["shangri_cherry", "jade_bamboo", "temple_cedar", "rift_larch"], "floor": ["himalayan_blue_poppy", "geyserite_beadcap"], "p": 0.32},
	"oidong/passes": {"wood": [], "floor": ["snow_lotus_rosette", "snow_lotus_rosette", "himalayan_blue_poppy"], "p": 0.0},
	"oidong/hearths": {"wood": ["cold_hearth_spindle"], "floor": ["geyserite_beadcap", "snow_lotus_rosette"], "p": 0.2},
	"highrift/valley": {"wood": ["opal_cane", "opal_cane", "cold_hearth_spindle"], "floor": ["geyserite_beadcap", "himalayan_blue_poppy"], "p": 0.3},
	"highrift/mirror": {"wood": ["rift_larch", "rift_larch", "rift_larch", "opal_cane"], "floor": ["geyserite_beadcap", "himalayan_blue_poppy"], "p": 0.36},
	"highrift/wedge": {"wood": [], "floor": ["snow_lotus_rosette", "himalayan_blue_poppy"], "p": 0.0},
	"highrift/coulee": {"wood": ["rift_larch", "opal_cane"], "floor": ["geyserite_beadcap", "snow_lotus_rosette"], "p": 0.26},
	"highrift/gjar": {"wood": ["opal_cane"], "floor": ["snow_lotus_rosette", "himalayan_blue_poppy"], "p": 0.2},
}
const LOTUS := "giant_lotus_cluster"
const BAND := 400.0                 # the border's half width, metres
const JITTER := 150.0               # the noise moving the edge, metres
const DITHER := 300.0               # metres over which neighbouring stations' pools interleave
const OWN_SHARE := 0.84             # of the trees inside, the share the biomes' own take (the rest Xanadu's)
const FLOOR_SHARE := 0.72           # of the floor's cells inside, the share their own floor takes
const MAX_SLOPE := 0.34             # no own tree or floor plant on steeper ground (no trees on cliffs)
const KEY := "0|oh:%s|s%d|%s"       # a prototype's key: species, stage, h (the whole mesh) or the surface index

static var band := BAND
static var jitter := JITTER
static var _masks := {}             # biome -> {data, box, cell, nx, nz, scale}
static var _stations: Array = []    # [{key: "biome/station", p: Vector2 (sphere frame)}]


static func load_masks() -> bool:
	if not _masks.is_empty():
		return true
	var st: Array = []
	var ms := {}
	for b: String in BIOMES.keys():
		var rec: Dictionary = BIOMES[b]
		if not FileAccess.file_exists(rec["json"]):
			return false
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(rec["json"]))
		var img := Image.load_from_file(ProjectSettings.globalize_path(rec["png"]))
		if not (doc is Dictionary) or img == null:
			return false
		img.convert(Image.FORMAT_L8)
		var bx: Array = doc["box"]
		ms[b] = {"data": img.get_data(), "box": Vector4(bx[0], bx[1], bx[2], bx[3]), "cell": float(doc["cell"]),
			"nx": int((doc["n"] as Array)[0]), "nz": int((doc["n"] as Array)[1]), "scale": float(doc["scale"])}
		var sd: Dictionary = doc["stations"]
		for s: String in sd.keys():
			var dr: Array = (sd[s] as Dictionary)["drawn"]
			st.append({"key": b + "/" + s, "p": Vector2(float(dr[0]), float(dr[1]))})
	_masks = ms
	_stations = st
	return true


static func loaded() -> bool:
	return not _masks.is_empty()


## the stations' drawn points (sphere frame): [{key, p}]
static func stations() -> Array:
	return _stations


## the signed distance to a biome's edge at a point of the sphere's frame, metres (negative inside)
static func d_at(biome: String, sx: float, sz: float) -> float:
	if not _masks.has(biome):
		return 1e9
	var M: Dictionary = _masks[biome]
	var b: Vector4 = M["box"]
	var c: float = M["cell"]
	var nx: int = M["nx"]
	var nz: int = M["nz"]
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
	var D: PackedByteArray = M["data"]
	var a := lerpf(float(D[j * nx + i]), float(D[j * nx + i1]), tx)
	var bb := lerpf(float(D[j1 * nx + i]), float(D[j1 * nx + i1]), tx)
	return (lerpf(a, bb, tz) - 128.0) * float(M["scale"])


## the biomes' weight at a point (the larger of the two): 1 inside, 0 outside, the border band's edge moved by noise
static func weight(sx: float, sz: float) -> float:
	var d := minf(d_at("oidong", sx, sz), d_at("highrift", sx, sz))
	if d > band + jitter + 10.0:
		return 0.0
	if d < -(band + jitter + 10.0):
		return 1.0
	if band <= 0.0:
		return 1.0 if d < 0.0 else 0.0
	var n := Smp.vnoise2(sx / 460.0, sz / 460.0, 8811) * 0.7 + Smp.vnoise2(sx / 140.0, sz / 140.0, 8813) * 0.3
	return 1.0 - smoothstep(-band, band, d + (n - 0.5) * 2.0 * jitter)


## Oidong Valley's weight alone (400 m ecotone, excluding High Rift's dry axial steppe)
static func oidong_weight(sx: float, sz: float) -> float:
	var d := d_at("oidong", sx, sz)
	if d > band + jitter + 10.0:
		return 0.0
	if d < -(band + jitter + 10.0):
		return 1.0
	if band <= 0.0:
		return 1.0 if d < 0.0 else 0.0
	var n := Smp.vnoise2(sx / 460.0, sz / 460.0, 8811) * 0.7 + Smp.vnoise2(sx / 140.0, sz / 140.0, 8813) * 0.3
	return 1.0 - smoothstep(-band, band, d + (n - 0.5) * 2.0 * jitter)


## the station whose pools a point takes: the nearest, its distance dithered by u over DITHER
static func station_at(sx: float, sz: float, u: float) -> String:
	var p := Vector2(sx, sz)
	var best := INF
	var key := ""
	var k := 0
	for s_v: Variant in _stations:
		var s: Dictionary = s_v
		var dd := p.distance_to(s["p"]) + DITHER * KRand.unit(KRand.mix32(int(u * 65536.0) + k * 7919))
		if dd < best:
			best = dd
			key = s["key"]
		k += 1
	return key


## the biomes' tree at a point ("" no tree, "?" Xanadu's placer's). u_sp picks the species, alpine is the placer's zone
static func tree_at(sx: float, sz: float, u_sp: float, u_st: float, alpine: float) -> String:
	var key := station_at(sx, sz, u_st)
	if not POOLS.has(key):
		return "?"
	var pool: Dictionary = POOLS[key]
	var wood: Array = pool["wood"]
	if wood.is_empty():
		return ""
	var sp := str(wood[int(u_sp * float(wood.size())) % wood.size()])
	if alpine > 0.55 and sp != "cold_hearth_spindle":
		return ""
	return sp


static func tree_p(sx: float, sz: float, u_st: float) -> float:
	var key := station_at(sx, sz, u_st)
	return float((POOLS[key] as Dictionary)["p"]) if POOLS.has(key) else 0.0


## the biomes' floor plant at a point ("" bare)
static func floor_at(sx: float, sz: float, u_sp: float, u_st: float) -> String:
	var key := station_at(sx, sz, u_st)
	if not POOLS.has(key):
		return "?"
	var fl: Array = (POOLS[key] as Dictionary)["floor"]
	return str(fl[int(u_sp * float(fl.size())) % fl.size()]) if not fl.is_empty() else ""


## the giant lotus on Oidong's lakes (inside Oidong's mask only)
static func lotus_at(sx: float, sz: float) -> bool:
	return d_at("oidong", sx, sz) < 0.0


## the stations' prototypes into the placer's library: oh_flora.gd's own build (every species in its five stages, dressed with
## its 1K library cards and barks), each mesh cut into one part per surface (the placer draws one multimesh per part, with the
## part's material as its override). Its parts are marked so the placer's own dresser passes them by. Runs on a
## worker: it touches only the dictionaries it is handed.
static func build_protos(protos: Dictionary, by_species: Dictionary, repo: String, tex_cache: Dictionary) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var built := {}
	OhFlora.build_and_dress_prototypes(built, repo, tex_cache, false)
	var n_protos := 0
	var verts := 0
	for sp: String in OhFlora.WOODY_SPECIES + OhFlora.UNDERSTORY_SPECIES:
		var stg_map := {}
		var all: Array = []
		for si in OhFlora.STAGES.size():
			var sname: String = OhFlora.STAGES[si]
			var m := built.get(sp + ":" + sname) as ArrayMesh
			if m == null:
				continue
			var parts: Array = []
			for s in m.get_surface_count():
				var arr := m.surface_get_arrays(s)
				var one := ArrayMesh.new()
				one.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
				verts += (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
				parts.append({"mesh": one, "material": m.surface_get_material(s), "use_colors": false, "oh_dressed": true})
			var pk := KEY % [sp, si, "h"]
			protos[pk] = {"parts": parts}
			n_protos += 1
			stg_map[sname] = [pk]
			if si >= 2:
				stg_map[sname + "_mid"] = [pk]
			all.append(pk)
		if OhFlora.WOODY_SPECIES.has(sp):
			by_species[sp] = {"stages": stg_map, "hero": all.slice(3), "mid": all.slice(3), "oh": true}
		else:
			# the floor's young to old as the cluster's variants (its size is the cluster's own spread)
			by_species[sp] = {"ug": all.slice(2), "oh": true}
	return {"protos": n_protos, "species": OhFlora.WOODY_SPECIES.size() + OhFlora.UNDERSTORY_SPECIES.size(),
		"stages": OhFlora.STAGES.size(), "vertices": verts, "ms": Time.get_ticks_msec() - t0}


## THEIR TREES NEAR AND FAR (2026-12-27): build_protos gives a tree one mesh a stage, keyed "|h", and it stands for the middle distance too. That was right
## for the kit's own trees (620 triangles on the average); a grown one (krator/lplant) has 8,000 to 9,000, and they stood so to 1.5 km. And the placer lets
## only a key ending "|2" cast a shadow, so none of them did. Here they get the keys the other trees have: "|2" near, "|1" from 90 m on (the swap gives
## that its middle shape, its far card past 320 m, and the near one's shadow), and from the juvenile on three prototypes a stage instead of one, which the
## swap makes three different trees. A species that is not grown keeps its one mesh in all. After the build cache, which holds build_protos' own. Returns
## how many trees have a middle one
const TREES_A_STAGE := 3
static func give_tiers(protos: Dictionary, by_species: Dictionary) -> int:
	var n := 0
	for sp: String in OhFlora.WOODY_SPECIES:
		var rec: Dictionary = by_species.get(sp, {})
		var stg: Dictionary = rec.get("stages", {})
		var near: Array = []
		var mid: Array = []
		for si in OhFlora.STAGES.size():
			var sname: String = OhFlora.STAGES[si]
			var was := KEY % [sp, si, "h"]
			if not protos.has(was):
				continue
			var pr: Dictionary = protos[was]
			protos.erase(was)
			stg[sname] = []
			for tier: String in (["2"] if si < 2 else ["2", "1"]):
				var ks: Array = []
				for v in (1 if si < 2 else TREES_A_STAGE):
					var parts: Array = []
					for pt: Dictionary in pr["parts"]:
						parts.append(pt.duplicate())
					var own := pr.duplicate()
					own["parts"] = parts
					var k := str(v) + (KEY % [sp, si, tier]).substr(1)
					protos[k] = own
					ks.append(k)
				stg[sname if tier == "2" else sname + "_mid"] = ks
				if si >= 3:
					(near if tier == "2" else mid).append_array(ks)
				n += ks.size() if tier == "1" else 0
		if not near.is_empty():
			rec["hero"] = near
			rec["mid"] = mid
	return n


## every species the biomes place (the audit's list)
static func species() -> Array:
	return OhFlora.WOODY_SPECIES + OhFlora.UNDERSTORY_SPECIES

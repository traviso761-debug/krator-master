extends Node3D
## OIDONG AND THE HIGH RIFT'S STATIONS IN THE XANADU SPHERE (2026-12-10; the owner: "reconcile our oidong, high rift, godshearth
## implementations to its upgrades", Gemini's biome pass, claude/charming-rubin-aa913c). The nine stations of the two biomes
## (biomes/oidong/PLAN-STATIONS.md: the valley's headwall, the passes, the Cold Hearths, the Lotus Mirror; biomes/highrift/PLAN.md
## section 6: the Caldron, the Mirror, the Dorsal Wedge, the Coulee, the Singing Gjar) are each built by the stations' OWN builder,
## called in place (godot/CLAUDE.md rule 8): godot/oidong_highrift/oh_region_look.gd apply_station, the call the biome testbed
## makes, here on the drawn ground. Its crags, Longsong's Rock's buttresses, the Cold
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
##   - the page's own items (apply_station's world root is empty here, as in xa_godshearth_sites.gd): they belong to the page's
##     ground. Its water too, except at the FITTED stations, whose pieces need their page's ground (the Gjar's chasm, Longsong's
##     pool, Lake Verdigris's shore): there the page's core ground is laid in and its water drawn (FIT, _fit, _draw_water)
##   - the station's sky: oh_region_look.gd tunes its host's sky (get_parent().get("sky")); this node offers none, so one station
##     does not re-fog the whole world
##   - the ranges behind a station (the owner, 2026-12-28: "take those ten backdrop mountains out of the open world"): a page has no
##     land past its box and puts a mountain there; here the drawn ground is the mountains, and a range stood on it as a second one,
##     125 to 241 m high beside a meadow. Nine of them, and the headwall cataract with the range it came down; the tenth piece that builder
##     makes is the Coulee's own lava lobe (42 m), and stays. `--station-ranges` brings them back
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
const WANT := ["stations", "landmarks", "shrines", "trees", "understory", "fauna", "fitted", "water_cells"]
## THE FITTED STATIONS: their pieces are their page's ground's (the Singing Gjar's columns rise out of the beck in its 310 m chasm,
## the Lotus Mirror's lotuses float on Longsong's pool, the Mirror's shore and fault wall stand over Lake Verdigris), so the page's
## own ground (its core grid in the box, its far ground FIT_PAD round it) is laid into the region as a shape (xa_region_ground
## add_shape: the page's heights less dy, whole to FIT_PAD - FIT_RAMP past the box, eased into the drawn ground over FIT_RAMP)
## before the station builds, and the page's water drawn on it (the still-water shader, where it stands over the laid ground)
const FIT := {"highrift/gjar": Vector3(0.10, 0.30, 0.30), "oidong/lotus-mirror": Vector3(0.16, 0.34, 0.30),
	"highrift/mirror": Vector3(0.08, 0.30, 0.32)}    # the water's colour
const FIT_PAD := 600.0                 # the laid ground runs this far past the station's box (the page's far ground)
const FIT_RAMP := 360.0                # over its outer part it eases into the drawn ground (whole inside FIT_PAD - FIT_RAMP)
const FIT_CELL := 4.0
const STILL := preload("res://shaders/water_still.gdshader")
const SiteGate := preload("res://xanadu/xa_site_gate.gd")


## the station's sampler on the open world's ground: page (x, z) to the scene's by off, heights lifted by dy
class RegionSampler extends "res://krator/biome_testbed_sampler.gd":
	var region: RefCounted = null
	var off := Vector2.ZERO
	var dy := 0.0

	func terrain_h(x: float, z: float) -> float:
		return float(region.call("height_at", x + off.x, z + off.y)) + dy

	var page: RefCounted = null        # a fitted station's page sampler: its water inside the laid ground
	var fit_in := Vector4.ZERO         # the box the page's ground holds whole (the laid ground less its ramp)

	func water_h(x: float, z: float) -> float:
		if page != null and x >= fit_in.x and x <= fit_in.z and z >= fit_in.y and z <= fit_in.w:
			return float(page.call("water_h", x, z))
		var L: Dictionary = region.call("lake_at", x + off.x, z + off.y)
		return float(L["level"]) + dy if not L.is_empty() else -1e9


var region: RefCounted = null
var looks := {}                        # "biome/station" -> its OhRegionLook
var ranges_out := 0                    # the stations' own mountains that were left out
var records: Array = []                # [G data] {biome, station, at: [x, y, z] (scene frame, the pin on the ground), off, dy, stats}
var placed := {}                       # WANT kind -> count
var notes: Array = []
var defer := false                     # xanadu_open defer_stations: each look's build waits for the eye (xa_site_gate.gd BUILD)
var build_ms := {}                     # "biome/station" -> its build's ms (apply_station), as it ran
var _first: Node3D = null              # the first look built: its shared assets go to the rest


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


const KBuildCache := preload("res://krator/kbuild_cache.gd")


func place(p_region: RefCounted, only: Array = []) -> void:
	region = p_region
	for k: String in WANT:
		placed[k] = 0
	var oh_ck := ""
	var oh_cached := {}
	var oh_write := {}
	if defer and only.is_empty() and KBuildCache.enabled():
		oh_ck = KBuildCache.key(["xa_oh_fit_v1", region.get("off"), KBuildCache.dir_stat("res://data/xanadu-sphere/biomes"), KBuildCache.args()], ["res://xanadu/xa_oh_sites.gd"])
		var cr := KBuildCache.load_entry("xa_oh_fit", oh_ck)
		if cr != null and cr.has_meta("d") and cr.get_meta("d") is Dictionary:
			oh_cached = cr.get_meta("d")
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
			var c_hit: Dictionary = oh_cached.get(key, {}) if oh_cached.has(key) else {}
			var dy := 0.0
			var page: RefCounted = null
			var fit_shape: Dictionary = {}
			if not c_hit.is_empty():
				dy = float(c_hit["dy"])
				if c_hit.get("shape") is Dictionary and not (c_hit["shape"] as Dictionary).is_empty():
					fit_shape = c_hit["shape"]
					region.call("add_shape", fit_shape)
			else:
				var gy := float(region.call("height_at", sc.x, sc.y))
				dy = page_h(srec["_biome"], st, c) - gy
				if FIT.has(key):
					page = _load_page(srec["_biome"], st)
					if page == null:
						notes.append("%s: no page ground to fit" % key)
					else:
						var bx4 := Vector4(float(bx[0]), float(bx[1]), float(bx[2]), float(bx[3]))
						dy = _rim_dy(page, sc - c, bx4)
						fit_shape = _fit_make(key, page, sc - c, dy, bx4)
						region.call("add_shape", fit_shape)
			var look: Node3D = OhRegionLook.new()
			look.name = ("OH_%s_%s" % [biome, sid]).validate_node_name()
			look.position = Vector3(sc.x - c.x, -dy, sc.y - c.y)
			look.set("no_ranges", not OS.get_cmdline_user_args().has("--station-ranges"))
			add_child(look)
			var smp := RegionSampler.new()
			smp.region = region
			smp.off = sc - c
			smp.dy = dy
			smp.biome_id = biome
			smp.station_id = sid
			smp.core_box = Vector4(float(bx[0]), float(bx[1]), float(bx[2]), float(bx[3]))
			if not c_hit.is_empty() and FIT.has(key) and not fit_shape.is_empty():
				var whole_c := FIT_PAD - FIT_RAMP
				smp.fit_in = Vector4(float(bx[0]) - whole_c, float(bx[1]) - whole_c, float(bx[2]) + whole_c, float(bx[3]) + whole_c)
				var wv: PackedVector3Array = c_hit.get("wv", PackedVector3Array())
				var wi: PackedInt32Array = c_hit.get("wi", PackedInt32Array())
				var nw_c := _add_water_mesh(look, wv, wi, FIT[key])
				placed["water_cells"] += nw_c
				placed["fitted"] += 1
			elif page != null:
				smp.page = page
				var whole := FIT_PAD - FIT_RAMP
				smp.fit_in = Vector4(float(bx[0]) - whole, float(bx[1]) - whole, float(bx[2]) + whole, float(bx[3]) + whole)
				look.set_meta("page", page)
				var wpair := _water_arrays(look, page, smp.core_box)
				var nw := _add_water_mesh(look, wpair[0], wpair[1], FIT[key])
				placed["water_cells"] += nw
				placed["fitted"] += 1
				if oh_ck != "":
					oh_write[key] = {"dy": dy, "shape": fit_shape, "wv": wpair[0], "wi": wpair[1]}
			elif oh_ck != "" and c_hit.is_empty():
				oh_write[key] = {"dy": dy}
			look.set_meta("sampler", smp)
			looks[key] = look
			var rec := {"biome": biome, "station": sid, "at": [sc.x, float(region.call("height_at", sc.x, sc.y)), sc.y], "off": [sc.x - c.x, sc.y - c.y], "dy": dy,
				"stats": {}}
			records.append(rec)
			placed["stations"] += 1
			# Defer all 9 distant stations via SiteGate when defer is enabled (the first station entering within BUILD
			# populates _first and shares assets to any later station; in headless tests defer is false so all 9 build immediately)
			if defer:
				SiteGate.register_deferred(look, smp.core_box, _build_look.bind(look, key, biome, sid, smp, rec))
			else:
				SiteGate.register(look, smp.core_box)
				_build_look(look, key, biome, sid, smp, rec)
	if oh_ck != "" and oh_cached.is_empty() and not oh_write.is_empty():
		var sr := Resource.new()
		sr.set_meta("d", oh_write)
		KBuildCache.save_entry("xa_oh_fit", oh_ck, sr)


## a station's own build (oh_region_look.gd apply_station) on its placed look: in place, or when the gate first finds the eye near
## it (defer)
func _build_look(look: Node3D, key: String, biome: String, sid: String, smp: RegionSampler, rec: Dictionary) -> void:
	var t0 := Time.get_ticks_msec()
	if FIT.has(key) and smp.page == null:
		var srec_l := _stations_of(biome)
		if srec_l.has(sid):
			smp.page = _load_page(srec_l["_biome"], srec_l[sid])
			if smp.page != null:
				look.set_meta("page", smp.page)
	if _first != null:
		_share_assets(_first, look)
	var empty := Node3D.new()
	empty.name = "EmptyPage"
	look.add_child(empty)
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	var stats: Dictionary = look.call("apply_station", biome, sid, empty, smp, cam)
	empty.queue_free()
	if _first == null:
		_first = look
	rec["stats"] = stats
	placed["landmarks"] += int(stats.get("landmarks_built", 0))
	ranges_out += int(stats.get("ranges_out", 0))
	placed["shrines"] += int(stats.get("shrines_placed", 0))
	placed["trees"] += int(stats.get("trees_placed", 0))
	placed["understory"] += int(stats.get("understory_placed", 0))
	placed["fauna"] += int(stats.get("fauna_total", 0))
	build_ms[key] = Time.get_ticks_msec() - t0
	if defer:
		print("[stations] %s built in %d ms" % [key, build_ms[key]])


## the first station's shared assets (oh_region_look.gd _ensure_shared_assets builds them when _assets_ready is unset): its flora
## prototypes and their 1K materials, its PBR rock and sinter materials, the mountain shader, the texture cache. Each station keeps
## its own fauna (they hold its animals)
func _share_assets(src: Node3D, dst: Node3D) -> void:
	for k: String in ["_tex_cache", "_flora_protos", "_flora_mats", "_pbr_mats", "_mtn_shader"]:
		dst.set(k, src.get(k))
	dst.set("_assets_ready", true)


## a fitted station's page sampler (its core grid, world.json, and far grid), or null when it has no core grid
static func _load_page(biome_rec: Dictionary, st: Dictionary) -> RefCounted:
	var page := SamplerScript.new()
	page.setup(biome_rec, st, null, str(st.get("world_path", "")), str(st.get("far_terrain_path", "")))
	var nx := int(page.get("c_nx"))
	var nz := int(page.get("c_nz"))
	if nx < 2 or nz < 2 or (page.get("c_h") as PackedFloat32Array).size() < nx * nz:
		return null
	return page


## the laid grid over the station's box and FIT_PAD round it, in the page's frame: [x0, z0, nx, nz]
static func _fit_grid(bx: Vector4) -> Array:
	var x0 := bx.x - FIT_PAD
	var z0 := bx.y - FIT_PAD
	return [x0, z0, int((bx.z + FIT_PAD - x0) / FIT_CELL) + 1, int((bx.w + FIT_PAD - z0) / FIT_CELL) + 1]


## a fitted station's dy from the laid ground's OUTER edge, not the box's centre: the median, round its outermost ring (the
## first 48 m in), of the page's ground less the drawn ground. The centre is the station's own feature (the Gjar's beck at its
## chasm's floor, 300 m under the plateau): matched there, the plateau stood 300 m out of the meadow; matched at the edge, the
## page's surroundings meet the drawn ground and the feature is cut down into it
func _rim_dy(page: RefCounted, off: Vector2, bx: Vector4) -> float:
	var G := _fit_grid(bx)
	var ds: Array = []
	for j in range(0, int(G[3]), 4):
		for i in range(0, int(G[2]), 4):
			var d := float(mini(mini(i, int(G[2]) - 1 - i), mini(j, int(G[3]) - 1 - j))) * FIT_CELL
			if d > 48.0:
				continue
			var x := float(G[0]) + float(i) * FIT_CELL
			var z := float(G[1]) + float(j) * FIT_CELL
			ds.append(float(page.call("terrain_h", x, z)) - float(region.call("height_at", x + off.x, z + off.y)))
	if ds.is_empty():
		return 0.0
	ds.sort()
	return float(ds[ds.size() / 2])


## the page's ground laid into the region: its core inside the box and its far ground round it (the page sampler's own
## terrain_h: the core, blended into the far over 28 m), FIT_PAD past the box, heights less dy, whole to FIT_PAD - FIT_RAMP past
## it and eased into the drawn ground over FIT_RAMP. Where the page's water reaches the ramp (Lake Verdigris runs on), the ground
## there rises to a bank over its level, so the lake ends on a shore, not at the grid's straight edge
func _fit_make(key: String, page: RefCounted, off: Vector2, dy: float, bx: Vector4) -> Dictionary:
	var G := _fit_grid(bx)
	var nx: int = G[2]
	var nz: int = G[3]
	var H := PackedFloat32Array()
	var W := PackedFloat32Array()
	H.resize(nx * nz)
	W.resize(nx * nz)
	for j in nz:
		for i in nx:
			var k := j * nx + i
			var x := float(G[0]) + float(i) * FIT_CELL
			var z := float(G[1]) + float(j) * FIT_CELL
			var d := float(mini(mini(i, nx - 1 - i), mini(j, nz - 1 - j))) * FIT_CELL
			var h := float(page.call("terrain_h", x, z))
			var w := smoothstep(0.0, FIT_RAMP, d)
			if d < FIT_RAMP and w > 0.02:
				var lv := float(page.call("water_h", x, z))
				if lv > -1e6 and lv > h:
					# the bank: the FINISHED ground (the drawn ground and this, mixed by w) from 0.4 m under the water at the ramp's
					# inner edge to 1.5 m over it at the grid's edge: this height solved for it, never lower than the page's
					var f := lv + lerpf(1.5, -0.4, d / FIT_RAMP)
					var drawn := float(region.call("height_at", x + off.x, z + off.y)) + dy
					h = maxf(h, (f - (1.0 - w) * drawn) / w)
			H[k] = h - dy
			W[k] = w
	return {"c": off, "ax": Vector2(1, 0), "az": Vector2(0, 1), "gx0": float(G[0]), "gz0": float(G[1]),
		"cell": FIT_CELL, "nx": nx, "nz": nz, "H": H, "W": W, "id": "oh." + key}


func _fit(key: String, page: RefCounted, off: Vector2, dy: float, bx: Vector4) -> void:
	region.call("add_shape", _fit_make(key, page, off, dy, bx))


## the page's water on the laid ground: one flat quad per grid cell whose water stands over the laid ground at its centre (the
## bank in the ease ends it),
## at that water's level (the page's frame: the look's node carries it to the scene). Returns the cells drawn
func _water_arrays(look: Node3D, page: RefCounted, bx: Vector4) -> Array:
	var G := _fit_grid(bx)
	var cell := 2.0 * FIT_CELL
	var V := PackedVector3Array()
	var I := PackedInt32Array()
	for j in int(float(int(G[3]) - 1) * FIT_CELL / cell):
		for i in int(float(int(G[2]) - 1) * FIT_CELL / cell):
			var x := float(G[0]) + (float(i) + 0.5) * cell
			var z := float(G[1]) + (float(j) + 0.5) * cell
			var lv := float(page.call("water_h", x, z))
			if lv < -1e6:
				continue
			var de := minf(minf(x - float(G[0]), float(G[0]) + float(int(G[2]) - 1) * FIT_CELL - x),
				minf(z - float(G[1]), float(G[1]) + float(int(G[3]) - 1) * FIT_CELL - z))
			if de < 0.8 * FIT_RAMP:
				continue    # past the bank's crest (lerp 1.5 to -0.4 crosses the level at 0.79 of the ramp): the drawn ground's
			var gp := look.transform * Vector3(x, 0.0, z)
			if lv + look.position.y <= float(region.call("height_at", gp.x, gp.z)) + 0.02:   # (the scene's level over the laid ground)
				continue
			var b := V.size()
			var hx := 0.5 * cell + 0.05
			V.append(Vector3(x - hx, lv, z - hx))
			V.append(Vector3(x + hx, lv, z - hx))
			V.append(Vector3(x + hx, lv, z + hx))
			V.append(Vector3(x - hx, lv, z + hx))
			I.append_array(PackedInt32Array([b, b + 2, b + 1, b, b + 3, b + 2]))
	return [V, I]


func _add_water_mesh(look: Node3D, V: PackedVector3Array, I: PackedInt32Array, col: Vector3) -> int:
	if V.is_empty():
		return 0
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	var N := PackedVector3Array()
	N.resize(V.size())
	N.fill(Vector3.UP)
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat := ShaderMaterial.new()
	mat.shader = STILL
	mat.set_shader_parameter("colour", col)
	mat.set_shader_parameter("roughness", 0.05)
	KWaterBake.shore_material(mat)   # the shore (krator/water_bake.gd; --no-water-shore off)
	var mi := MeshInstance3D.new()
	mi.name = "PageWater"
	mi.mesh = m
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	look.add_child(mi)
	return V.size() / 4


func _draw_water(look: Node3D, page: RefCounted, bx: Vector4, col: Vector3) -> int:
	var wp := _water_arrays(look, page, bx)
	return _add_water_mesh(look, wp[0], wp[1], col)

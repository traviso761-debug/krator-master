extends RefCounted
## THE TWINS' MOUNTAIN RELIEF IN THE OPEN WORLD (2026-12-14; the owner: "overhaul the twins open world in general. It needs to feel
## like a rugged, mountainous region but currently reads as too flat"). The Catch-Bowl region's relief (krator/catch_bowl_relief.gd:
## the ridged range, the NW and SE stratocones, the two fissure vents, Traps F1 and F2, none of it near a route, a stop, a site or
## water) is built here exactly as the Catch-Bowl host builds it (krator/catch_bowl_coast.gd from res://data/catch-bowl/, the same
## inputs as tests/catchbowl/catch_bowl_test.gd section 27), and laid on the open world's ground through the world map:
##   - the drawn world (xanadu_open --drawn; openworld/xanadu-sphere/tools/world_map.py, 1:20 across, heights version c:
##     BASE + (h - BASE) / sqrt(K) about Lake Erehwon): a drawn point is carried to its real point by the inverse map baked beside
##     the Twins' mask (bake_biome_mask.py --biome=twins --inverse: twins.inv.f32, 128 m drawn nodes, exact to the bake's round
##     trip), the relief read there in real metres, and drawn by the same version: offset / sqrt(K) (version c is linear over BASE,
##     so the real ground plus the relief draws as the drawn ground plus this);
##   - the 1:1 sphere ground (xanadu_open without --drawn): the real point is the scene's, the offset the relief's.
## The routes, the stops and the sites keep the scale model's height (the relief is zero within their reach, as in its region), so
## nothing placed on them moves. krator/xa_region_ground.gd adds offset_at() to every height first in its carves (the chunks,
## the collision, height_at), so the basins, rivers and trails cut what the range makes. [G data]: no node is made here.
## Test: tests/xanadu_twins_test.gd.

const CoastScript := preload("res://krator/catch_bowl_coast.gd")
const CB_DATA := "res://data/catch-bowl/"
const MASK_JSON := "res://data/xanadu-sphere/biomes/twins.json"
const BASE := -520.0                    # version c's level (bake_drawn_ground.py CALDERA_LEVEL, Lake Erehwon)

var relief: RefCounted = null           # KratorCatchBowlRelief, in the Catch-Bowl region's frame (metres from its box_px corner)
var coast: RefCounted = null            # the Catch-Bowl coast it was built with (its shaped_height_at is the region's ground)
var cb_box := Vector2(913.0, 1042.0)    # the Catch-Bowl region's box corner, px
var cb_m := 2000.0
var drawn := true
var k := 20.0                           # the drawn world's factor (index.json world.k)
var v_div := sqrt(20.0)                 # version c's height divisor
var off := Vector2.ZERO                 # the region's scene -> sphere offset (xa_region_ground.gd off)
# the inverse map (drawn, sphere frame -> 5.1 px)
var inv := PackedFloat32Array()
var inv_x0 := 0.0
var inv_z0 := 0.0
var inv_cell := 128.0
var inv_nx := 0
var inv_nz := 0
var box := Rect2()                      # the scene-frame box the offset can be non-zero in (the mask's box)
var stats := {}
var md_cache := {}                      # the Catch-Bowl export's meta.json (its routes, stops and sites: the relief's keep)
# THE DRAWN OFFSET (1:20): the drawn world's heights shrink by sqrt(K) where its ground shrinks by K, so the relief read whole
# at R / sqrt(K) stood its 500 m grid's 2.3 km ridges up as needles 4.5 times steeper than they are (the first GPU shots,
# 2026-12-15). So the relief is split on its own grid: its broad part (a low-pass, LOW_R cells of box blur three times, about
# 2.7 km sigma: the cones, the spine, the vales) takes the drawn world's heights (/ sqrt(K)), its detail (the rest: the
# ridges, spurs and crags) the ground's own scale (/ K, its real slopes). The low-pass is weighted by the relief's keep, so a
# kept route or stop still takes no offset at all.
const LOW_R := 5
## THE BUILD CACHE (krator/kbuild_cache.gd; 2026-12-17: 5-10 s of Xanadu's load): on the drawn world the offset is the composed grid
## alone (offset_at reads nothing else), so the grid, the inverse map and the frame are kept on disk, keyed by the mask, its
## inverse, the Catch-Bowl export, the frame and the scripts. Read back, the relief and its coast are not made (relief stays null,
## from_cache true); the 1:1 ground reads the relief itself and is not cached
const KBuildCache := preload("res://krator/kbuild_cache.gd")
const CACHED_VARS := ["cb_box", "cb_m", "drawn", "k", "v_div", "off", "inv", "inv_x0", "inv_z0", "inv_cell", "inv_nx", "inv_nz", "box",
	"off_grid", "og_nx", "og_nz", "og_x0", "og_z0", "og_res", "stats"]
var from_cache := false
var off_grid := PackedFloat32Array()    # drawn metres, on the relief's grid (relief.rnx x rnz, its x0_m, z0_m, RES_M)
var og_nx := 0
var og_nz := 0
var og_x0 := 0.0
var og_z0 := 0.0
var og_res := 500.0


## build from the Catch-Bowl data and the Twins' mask. p_off: the region's off (scene -> sphere); p_drawn and p_k from the region's
## bake. Returns false (and the offset stays zero) when either is missing
func build(p_off: Vector2, p_drawn: bool, p_k: float) -> bool:
	var t0 := Time.get_ticks_msec()
	off = p_off
	drawn = p_drawn
	k = p_k if p_drawn else 1.0
	v_div = sqrt(k)
	if not FileAccess.file_exists(MASK_JSON) or not FileAccess.file_exists(CB_DATA + "meta.json"):
		stats = {"error": "missing %s or %smeta.json" % [MASK_JSON, CB_DATA]}
		return false
	var ck := ""
	if drawn and KBuildCache.enabled():
		ck = KBuildCache.key(["xa_twins", KBuildCache.dir_stat(MASK_JSON.get_base_dir()), KBuildCache.dir_stat(CB_DATA), off, drawn, k], ["res://xanadu/xa_twins.gd"])
		var r := KBuildCache.load_entry("xa_twins", ck)
		if r != null and r.has_meta("d"):
			var d: Dictionary = r.get_meta("d")
			for nm: String in CACHED_VARS:
				set(nm, d[nm])
			from_cache = true
			stats["cached_ms"] = Time.get_ticks_msec() - t0
			return true
	var mask: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MASK_JSON))
	var iv: Dictionary = mask.get("inverse", {})
	if drawn:
		if iv.is_empty():
			stats = {"error": "the Twins' mask has no inverse map (bake_biome_mask.py --biome=twins --inverse)"}
			return false
		var fb := FileAccess.get_file_as_bytes(MASK_JSON.get_base_dir() + "/" + str(iv["file"]))
		inv = fb.to_float32_array()
		inv_x0 = float(iv["x0"])
		inv_z0 = float(iv["z0"])
		inv_cell = float(iv["cell"])
		inv_nx = int((iv["n"] as Array)[0])
		inv_nz = int((iv["n"] as Array)[1])
		if inv.size() != inv_nx * inv_nz * 2:
			stats = {"error": "twins.inv.f32 holds %d floats, not %d" % [inv.size(), inv_nx * inv_nz * 2]}
			return false
	var mb: Array = mask["box"]
	var b0 := sphere_to_scene_v(Vector2(float(mb[0]), float(mb[1])))
	var b1 := sphere_to_scene_v(Vector2(float(mb[2]), float(mb[3])))
	if not drawn:
		# the 1:1 ground: the mask's box is drawn metres; its real box is the inverse's corners, carried out from the Twins
		b0 = Vector2((935.0 - 960.0) * cb_m - 30000.0, (1419.0 - 1540.0) * cb_m - 30000.0) - off
		b1 = Vector2((1095.0 - 960.0) * cb_m + 30000.0, (1570.0 - 1540.0) * cb_m + 30000.0) - off
	box = Rect2(b0, b1 - b0)
	var t_c := Time.get_ticks_msec()
	if not _build_relief():
		return false
	if drawn:
		_compose(md_cache)
	stats = {"ms": Time.get_ticks_msec() - t0, "coast_ms": Time.get_ticks_msec() - t_c, "relief": relief.get("stats"),
		"drawn": drawn, "k": k, "box": [box.position.x, box.position.y, box.end.x, box.end.y]}
	if ck != "":
		var rs := Resource.new()
		var d2 := {}
		for nm2: String in CACHED_VARS:
			d2[nm2] = get(nm2)
		rs.set_meta("d", d2)
		KBuildCache.save_entry("xa_twins", ck, rs)
	return true


## the build state the region's chunk cache hashes (krator/kbuild_cache.gd state_hash): what offset_at reads, the same built or read back
func cache_state() -> Array:
	var a: Array = []
	for nm: String in CACHED_VARS:
		if nm != "stats":
			a.append(get(nm))
	a.append(relief != null or from_cache)
	# (the 1:1 ground reads the relief itself: its inputs)
	a.append(KBuildCache.dir_stat(CB_DATA))
	return a


func sphere_to_scene_v(p: Vector2) -> Vector2:
	return p - off


## the Catch-Bowl host's own inputs (catch_bowl.gd, catch_bowl_test.gd section 27): height, water, water level, polygons
func _build_relief() -> bool:
	var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(CB_DATA + "meta.json"))
	if not (meta is Dictionary):
		stats = {"error": "catch-bowl meta.json"}
		return false
	var md: Dictionary = meta
	md_cache = md
	var img := Image.new()
	if img.load(CB_DATA + "height.png") != OK:
		stats = {"error": "catch-bowl height.png"}
		return false
	var nx := img.get_width()
	var nz := img.get_height()
	var lo := float(md["height"]["lo"])
	var hi := float(md["height"]["hi"])
	cb_m = float(md.get("m_per_sample", 2000.0))
	var bp: Array = md.get("box_px", [913, 1042, 1555, 1571])
	cb_box = Vector2(float(bp[0]), float(bp[1]))
	var wi := Image.new()
	var li := Image.new()
	var pi := Image.new()
	var has_w := wi.load(CB_DATA + "water.png") == OK
	var has_l := li.load(CB_DATA + "wlevel.png") == OK
	var has_p := pi.load(CB_DATA + "polygons.png") == OK
	var n := nx * nz
	var hts := PackedFloat32Array(); hts.resize(n)
	var raw_w := PackedFloat32Array(); raw_w.resize(n)
	var wl := PackedFloat32Array(); wl.resize(n)
	var rain := PackedFloat32Array(); rain.resize(n); rain.fill(35.0)
	var temp := PackedFloat32Array(); temp.resize(n); temp.fill(10.0)
	var geol := PackedByteArray(); geol.resize(n)
	var poly := PackedByteArray(); poly.resize(n)
	for z: int in nz:
		for x: int in nx:
			var i := z * nx + x
			hts[i] = lo + img.get_pixel(x, z).r * (hi - lo)
			raw_w[i] = (1.0 if wi.get_pixel(x, z).r > 0.5 else 0.0) if has_w else 0.0
			wl[i] = (lo + li.get_pixel(x, z).r * (hi - lo)) if (has_l and raw_w[i] > 0.5) else hts[i]
			poly[i] = int(roundf(pi.get_pixel(x, z).r * 255.0)) if has_p else 0
	coast = CoastScript.new()
	coast.call("build", hts, raw_w, wl, rain, temp, geol, poly, nx, nz, cb_m, md)
	relief = coast.get("relief")
	if relief == null or int(relief.get("rnx")) < 2:
		stats = {"error": "the Catch-Bowl coast built no relief"}
		return false
	return true


## the real point (5.1 px) under a scene point
func real_px(x: float, z: float) -> Vector2:
	var sx := x + off.x
	var sz := z + off.y
	if not drawn:
		return Vector2(960.0 + sx / cb_m, 1540.0 + sz / cb_m)
	var fx := clampf((sx - inv_x0) / inv_cell, 0.0, float(inv_nx - 1))
	var fz := clampf((sz - inv_z0) / inv_cell, 0.0, float(inv_nz - 1))
	var ix := mini(int(fx), inv_nx - 2)
	var iz := mini(int(fz), inv_nz - 2)
	var tx := fx - float(ix)
	var tz := fz - float(iz)
	var a := (iz * inv_nx + ix) * 2
	var b := a + 2
	var c := a + inv_nx * 2
	var d := c + 2
	return Vector2(
		lerpf(lerpf(inv[a], inv[b], tx), lerpf(inv[c], inv[d], tx), tz),
		lerpf(lerpf(inv[a + 1], inv[b + 1], tx), lerpf(inv[c + 1], inv[d + 1], tx), tz))


## the real point in the Catch-Bowl region's frame (its metres, what relief.at reads)
func cb_point(x: float, z: float) -> Vector2:
	var p := real_px(x, z)
	return Vector2((p.x - cb_box.x) * cb_m, (p.y - cb_box.y) * cb_m)


## the relief's real offset at a scene point, metres (what the Catch-Bowl region adds there)
func real_offset_at(x: float, z: float) -> float:
	if relief == null or not box.has_point(Vector2(x, z)):
		return 0.0
	var q := cb_point(x, z)
	return float(relief.call("at", q.x, q.y))


## the offset the open world's ground takes at a scene point (drawn metres: the real offset by the height version). Pure: the
## chunk workers call it
func offset_at(x: float, z: float) -> float:
	if not drawn or off_grid.is_empty():
		return real_offset_at(x, z) / v_div
	if relief == null and not from_cache or not box.has_point(Vector2(x, z)):
		return 0.0
	var q := cb_point(x, z)
	var fx := (q.x - og_x0) / og_res
	var fz := (q.y - og_z0) / og_res
	if fx < 0.0 or fz < 0.0 or fx > float(og_nx - 1) or fz > float(og_nz - 1):
		return 0.0
	var ix := mini(int(fx), og_nx - 2)
	var iz := mini(int(fz), og_nz - 2)
	var tx := fx - float(ix)
	var tz := fz - float(iz)
	var b := iz * og_nx + ix
	var h00 := off_grid[b]
	var h10 := off_grid[b + 1]
	var h01 := off_grid[b + og_nx]
	var h11 := off_grid[b + og_nx + 1]
	# the relief's own triangles (catch_bowl_relief.gd at)
	if tx + tz <= 1.0:
		return h00 + tx * (h10 - h00) + tz * (h01 - h00)
	return h11 + (1.0 - tx) * (h01 - h11) + (1.0 - tz) * (h10 - h11)


## the drawn offset grid (see THE DRAWN OFFSET above)
func _compose(md: Dictionary) -> void:
	var rnx: int = relief.get("rnx")
	var rnz: int = relief.get("rnz")
	var dh: PackedFloat32Array = relief.get("dh")
	var consts: Dictionary = (relief.get_script() as GDScript).get_script_constant_map()
	og_nx = rnx
	og_nz = rnz
	og_x0 = float(relief.get("x0_m"))
	og_z0 = float(relief.get("z0_m"))
	og_res = float(consts["RES_M"])
	# the relief's keep, rebuilt as catch_bowl_relief.gd build() step 2 builds it (its lines and points, its _keep_field)
	var bx := cb_box.x
	var by := cb_box.y
	var segs: Array[PackedVector2Array] = []
	for r_any in md.get("routes", []):
		var rd: Dictionary = r_any
		if bool(rd.get("underground", false)):
			continue
		segs.append(relief.call("_px_line", rd.get("px", []), bx, by, cb_m))
	for c_any in md.get("caravans", []):
		segs.append(relief.call("_px_line", (c_any as Dictionary).get("px", []), bx, by, cb_m))
	var pts := PackedVector2Array()
	for key: String in ["stops", "sites", "bothies"]:
		for s_any in md.get(key, []):
			var sd: Dictionary = s_any
			if sd.has("px") and sd.has("py"):
				pts.append(Vector2((float(sd["px"]) - bx) * cb_m, (float(sd["py"]) - by) * cb_m))
	for kp: Vector2 in consts["PLANNED_KEEP_PX"]:
		pts.append(Vector2((kp.x - bx) * cb_m, (kp.y - by) * cb_m))
	var keep: PackedFloat32Array = relief.call("_keep_field", segs, pts)
	var low := dh.duplicate()
	for _p: int in 3:
		low = _box_blur(low, rnx, rnz, LOW_R)
	off_grid.resize(rnx * rnz)
	for i: int in rnx * rnz:
		var kl := keep[i] * low[i]
		off_grid[i] = kl / v_div + (dh[i] - kl) / k


## one pass of a (2r+1) box blur, x then z, edges clamped (running sums)
static func _box_blur(src: PackedFloat32Array, nx: int, nz: int, r: int) -> PackedFloat32Array:
	var tmp := PackedFloat32Array()
	tmp.resize(nx * nz)
	var inv := 1.0 / float(2 * r + 1)
	for j: int in nz:
		var row := j * nx
		var acc := 0.0
		for d: int in range(-r, r + 1):
			acc += src[row + clampi(d, 0, nx - 1)]
		for i: int in nx:
			tmp[row + i] = acc * inv
			acc += src[row + clampi(i + r + 1, 0, nx - 1)] - src[row + clampi(i - r, 0, nx - 1)]
	var out := PackedFloat32Array()
	out.resize(nx * nz)
	for i: int in nx:
		var acc2 := 0.0
		for d: int in range(-r, r + 1):
			acc2 += tmp[clampi(d, 0, nz - 1) * nx + i]
		for j: int in nz:
			out[j * nx + i] = acc2 * inv
			acc2 += tmp[clampi(j + r + 1, 0, nz - 1) * nx + i] - tmp[clampi(j - r, 0, nz - 1) * nx + i]
	return out


## the offset on a grid over the box, for the ground's shader (twr_*: es_ground.gdshader): R32F, `cell` scene metres
func offset_texture(cell: float = 64.0) -> Dictionary:
	var nx := int(ceil(box.size.x / cell)) + 1
	var nz := int(ceil(box.size.y / cell)) + 1
	var bytes := PackedByteArray()
	bytes.resize(nx * nz * 4)
	for j: int in nz:
		for i: int in nx:
			bytes.encode_float((j * nx + i) * 4, offset_at(box.position.x + float(i) * cell, box.position.y + float(j) * cell))
	var im := Image.create_from_data(nx, nz, false, Image.FORMAT_RF, bytes)
	return {"tex": ImageTexture.create_from_image(im), "box": Vector4(box.position.x, box.position.y,
		box.position.x + float(nx - 1) * cell, box.position.y + float(nz - 1) * cell), "n": Vector2(nx, nz)}

extends SceneTree
## OPAL VALLEY IN THE OPEN WORLD (xanadu/xa_opal.gd; the owner, 2026-12-08: "implement this biome including all its station
## elements; all biome elements must be audited after implementation to make sure they showed up in the open world ... the border
## of the two biomes ... seamless"). Headless, on the drawn Xanadu sphere:
##   & <godot> --headless --path godot --script res://tests/xanadu_opal_test.gd '--' --drawn --no-grass
## Checks, each with a negative:
##   - the mask reads inside at every station and outside away from the valley (negative: a point 3 km off reads outside)
##   - every species the valley places (the natives' trees, each station's floor) is picked inside it, and each station's own
##     species within its stretch of the valley (negative: the same sampling 4 km outside the valley picks none)
##   - the lattice the placer draws holds them: at each station the drawn pools carry Opal prototypes (negative: a lattice
##     centred outside the valley carries none)
##   - the border is an ecotone: across it the valley's share of the picks falls through intermediate values, no step between
##     neighbouring 60 m bins over 0.45 (negative: with the band at 0 the edge is a step)
##   - the station features stand (xa_opal_sites.gd) where they are recorded (negative: none outside the valley)

const KRand := preload("res://tests/rand/krand.gd")
var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
const OFF := Vector2(-238000.0, -64200.0)     # scene = sphere - OFF


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 3:
		return false
	var fl: Node = scene.get("flora")
	if (fl == null or not bool(fl.get("lib_ok")) or bool(fl.call("stale"))) and Time.get_ticks_msec() < 1500000:
		return false
	_audit(fl)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


var _bs := {}


func _is_opal(sp: String) -> bool:
	return bool((_bs.get(sp, {}) as Dictionary).get("opal", false))


## picks at n points round a sphere-frame point (radius r), the tree and floor choice each
func _picks(fl: Node, region: RefCounted, c: Vector2, r: float, n: int, seed: int, counts: Dictionary) -> Array:
	var tot := 0
	var op := 0
	for k in n:
		var h := KRand.cell(seed, k, 17)
		var a := TAU * KRand.unit(h)
		var rr := r * sqrt(KRand.unit(KRand.mix32(h + 1)))
		var sx := c.x + cos(a) * rr
		var sz := c.y + sin(a) * rr
		var p: Vector2 = region.call("sphere_to_scene", sx, sz)
		var y := float(region.call("height_at", p.x, p.y))
		if not (region.call("lake_at", p.x, p.y) as Dictionary).is_empty():
			counts["_lake"] = int(counts.get("_lake", 0)) + 1
		for sp: String in [fl.call("_tree_species", p.x, p.y, y, KRand.unit(KRand.mix32(h + 2)) * 0.25, KRand.unit(KRand.mix32(h + 3))),
				fl.call("_cluster_species", p.x, p.y, y, KRand.unit(KRand.mix32(h + 4)) * 0.6, KRand.unit(KRand.mix32(h + 5)))]:
			if sp == "":
				continue
			tot += 1
			counts[sp] = int(counts.get(sp, 0)) + 1
			if _is_opal(sp):
				op += 1
	return [tot, op]


func _audit(fl: Node) -> void:
	# xanadu_open builds its flora only on the drawn world: run with '--' --drawn (PowerShell drops an unquoted --)
	if fl == null:
		ok("the drawn world's flora is built (run with '--' --drawn --no-grass)", false, "no flora node: were the arguments passed?")
		return
	var region: RefCounted = scene.get("region")
	var st: Dictionary = fl.get("opal_stats")
	ok("the Opal library read", not st.is_empty() and XaOpal.loaded(), str(st))
	if st.is_empty():
		return
	var by_species: Dictionary = fl.get("by_species")
	_bs = by_species
	var protos: Dictionary = fl.get("protos")
	# every Opal prototype drawable: a mesh and a material on each part
	var bad := []
	var n_op := 0
	for pkey: String in protos.keys():
		var sp := pkey.get_slice("|", 1)
		var opk := pkey.begins_with("0|6") or sp.begins_with("op") or sp.begins_with("ov_")
		if not opk:
			continue
		n_op += 1
		for pt: Dictionary in (protos[pkey]["parts"] as Array):
			if pt.get("mesh") == null or pt.get("material") == null:
				bad.append(pkey)
	ok("every Opal prototype has its meshes and materials", bad.is_empty() and n_op > 40, "%d prototypes, bad %s" % [n_op, str(bad.slice(0, 6))])

	# 1. the mask
	var sts: Dictionary = {}
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(XaOpal.MASK_JSON))
	for s: String in XaOpal.STATIONS:
		var dr: Array = (((doc as Dictionary)["stations"] as Dictionary)[s] as Dictionary)["drawn"]
		sts[s] = Vector2(float(dr[0]), float(dr[1]))
	var inside := true
	for s: String in XaOpal.STATIONS:
		inside = inside and XaOpal.d_at(sts[s].x, sts[s].y) < 0.0 and XaOpal.weight(sts[s].x, sts[s].y) > 0.99
	ok("every station reads inside the valley", inside)
	var mid: Vector2 = sts["middlebed"]
	ok("  negative: 3 km north of the middle bed reads outside", XaOpal.weight(mid.x, mid.y - 3000.0) == 0.0, "d %.0f" % XaOpal.d_at(mid.x, mid.y - 3000.0))

	# 2. every species picked inside, each station's own in its stretch
	var want := XaOpal.species_by_station()
	var all := {}
	var miss_st := []
	for s: String in XaOpal.STATIONS:
		var counts := {}
		_picks(fl, region, sts[s], 900.0, 2400, 9100 + XaOpal.STATIONS.find(s), counts)
		for sp: String in counts.keys():
			all[sp] = int(all.get(sp, 0)) + int(counts[sp])
		var miss := []
		for sp: String in (want[s] as Dictionary).keys():
			if by_species.has(sp) and int(counts.get(sp, 0)) == 0 and not (str((want[s] as Dictionary)[sp]) == "water" and int(counts.get("_lake", 0)) == 0):
				miss.append(sp)
		var line := []
		for sp: String in (want[s] as Dictionary).keys():
			line.append("%s %d" % [sp, int(counts.get(sp, 0))])
		print("  %-10s (%d lake points) %s" % [s, int(counts.get("_lake", 0)), ", ".join(line)])
		if not miss.is_empty():
			miss_st.append("%s: %s" % [s, ", ".join(miss)])
	ok("each station's own species are picked within its stretch", miss_st.is_empty(), "; ".join(miss_st))
	var never := []
	var lib := []
	for sp: String in by_species.keys():
		if _is_opal(sp) and not bool((by_species[sp] as Dictionary).get("feature", false)):
			lib.append(sp)
			if int(all.get(sp, 0)) == 0:
				never.append(sp)
	lib.sort()
	ok("every Opal species of the library is picked in the valley", never.is_empty() and lib.size() >= 25, "%d species; never: %s" % [lib.size(), ", ".join(never)])
	var out_c := {}
	var r_out: Array = _picks(fl, region, mid + Vector2(0.0, -4000.0), 900.0, 1200, 9201, out_c)
	var out_op := []
	for sp: String in out_c.keys():
		if _is_opal(sp):
			out_op.append("%s %d" % [sp, out_c[sp]])
	ok("  negative: 4 km outside the valley none is picked", int(r_out[1]) == 0 and int(r_out[0]) > 0, "%d of %d picks %s" % [int(r_out[1]), int(r_out[0]), ", ".join(out_op)])

	# 3. the lattice actually drawn
	var drawn_miss := []
	for s: String in XaOpal.STATIONS:
		var p: Vector2 = region.call("sphere_to_scene", sts[s].x, sts[s].y)
		var R: Dictionary = fl.call("_compute_staged_lattice", p)
		var tally: Dictionary = R.get("opal", {})
		var pools: Dictionary = R["pools"]
		var n_pool := 0
		for pkey: String in pools.keys():
			var sp := pkey.get_slice("|", 1)
			if (pkey.begins_with("0|6") or _is_opal(sp)) and (pools[pkey] as PackedFloat32Array).size() > 0:
				n_pool += 1
		var n_tr := 0
		var n_fl := 0
		for sp: String in tally.keys():
			if XaOpal.TREE_SPECIES.has(sp):
				n_tr += int(tally[sp])
			else:
				n_fl += int(tally[sp])
		print("  drawn at %-10s %d Opal trees, %d floor plants, %d prototypes, %d species" % [s, n_tr, n_fl, n_pool, tally.size()])
		if n_tr == 0 or n_fl == 0 or n_pool < 6:
			drawn_miss.append(s)
	ok("the drawn lattice at every station holds Opal trees and floor", drawn_miss.is_empty(), ", ".join(drawn_miss))
	var po: Vector2 = region.call("sphere_to_scene", mid.x, mid.y - 4000.0)
	var Ro: Dictionary = fl.call("_compute_staged_lattice", po)
	ok("  negative: a lattice 4 km outside holds none", (Ro.get("opal", {}) as Dictionary).is_empty(), str(Ro.get("opal", {})).left(120))

	# 4. the border: the valley's share across the edge, bins of signed distance along the Xanadu side's normal (the shares are rounded to 0.01: 0.47 less
	# 0.17 is a hair over 0.3)
	# (how the two floras take turns, with the cold set aside: 700 m past the rim the year's mean is -14 C, the country's plants thin out there
	# (xa_flora.gd, _too_cold: xanadu_flora_test.gd holds that), and a share of the few that are left steps where the ground does not)
	var bare: bool = fl.get("_cold_bare")
	fl.set("_cold_bare", false)
	var prof := _border_profile(fl, region)
	ok("across the border the share falls through an ecotone (no step over 0.3 between 60 m bins; 3+ bins between 0.1 and 0.7)",
		float(prof[0]) <= 0.305 and int(prof[1]) >= 3, "max step %.2f, mixed bins %d: %s" % [float(prof[0]), int(prof[1]), str(prof[2])])
	XaOpal.band = 0.0
	XaOpal.jitter = 0.0
	var hard := _border_profile(fl, region)
	XaOpal.band = XaOpal.BAND
	XaOpal.jitter = XaOpal.JITTER
	fl.set("_cold_bare", bare)
	ok("  negative: with no band the edge is a step", float(hard[0]) > 0.4 and int(hard[1]) <= 1, "max step %.2f: %s" % [float(hard[0]), str(hard[2])])

	# 5. the station features (xa_opal_sites.gd)
	var sites: Node = scene.get("opal_sites")
	if sites == null:
		ok("the station features stand", false, "no opal_sites node")
		return
	var rep: Dictionary = sites.call("report")
	var missing := []
	for k: String in (rep["want"] as Array):
		if int((rep["placed"] as Dictionary).get(k, 0)) == 0:
			missing.append(k)
	ok("the station features stand (%s)" % ", ".join(rep["want"]), missing.is_empty(), "placed %s; missing %s" % [str(rep["placed"]), str(missing)])
	ok("  every feature stands inside the valley", int(rep["outside"]) == 0, "%d outside" % int(rep["outside"]))
	ok("  negative: a feature moved 4 km out reads outside", XaOpal.weight(mid.x, mid.y - 4000.0) == 0.0)
	# the valley's cliffs: the ground's shader holds the mask over a box in the scene frame that holds every station, and the mask
	# it reads (L8: 128 + d / 16) says inside at each station (negative: 4 km north it says outside)
	var mg: ShaderMaterial = region.get("mat_ground")
	var box: Vector4 = mg.get_shader_parameter("opal_box")
	var mtex: Texture2D = mg.get_shader_parameter("opal_mask")
	var on_ok := float(mg.get_shader_parameter("opal_on")) > 0.5 and mtex != null
	var st_in := 0
	var mimg: Image = XaOpal._mask["img"]
	var read_d := func(sx: float, sz: float) -> float:
		var u := (sx - box.x) / (box.z - box.x)
		var v := (sz - box.y) / (box.w - box.y)
		if u <= 0.0 or u >= 1.0 or v <= 0.0 or v >= 1.0:
			return 9999.0
		return (mimg.get_pixel(int(u * mimg.get_width()), int(v * mimg.get_height())).r * 255.0 - 128.0) * 16.0
	for spt: Vector2 in XaOpal._mask["stations"]:
		var sc: Vector2 = region.call("sphere_to_scene", spt.x, spt.y)
		if float(read_d.call(sc.x, sc.y)) < 0.0:
			st_in += 1
	ok("the valley's cliffs: the ground shader's mask reads inside at every station", on_ok and st_in == 5, "on %s, %d of 5, box %s" % [str(on_ok), st_in, str(box)])
	var scm: Vector2 = region.call("sphere_to_scene", mid.x, mid.y - 4000.0)
	ok("  negative: 4 km north of the middle bed it reads outside", float(read_d.call(scm.x, scm.y)) > 0.0)
	_cave_walk(sites)


## the glacier cave can be walked into on its colliders (xa_opal_sites.gd _convex_colliders: the station's trimesh face and
## vault in small hulls; a convex decomposition of the face closed the mouth): rays at knee and head height (1.0 and 1.7 m
## over the cave's floor) from 25 m in front of the mouth straight in along its axis reach 10 m inside it unblocked; the
## negative, the same knee-height ray 10 m to either side of the axis, meets the face's hulls (the mouth is 9.8 m wide)
func _cave_walk(sites: Node) -> void:
	var look := sites.find_child("OpalStationGlacierCave", true, false) as Node3D
	if look == null or not look.has_meta("cave_site"):
		ok("the glacier cave can be walked into (its colliders leave the mouth open)", false, "no cave or no site")
		return
	var st: Dictionary = look.get_meta("cave_site")
	var fwd: Vector2 = st["fwd"]
	var right: Vector2 = st["right"]
	var al := float(st["al_mouth"])
	var fy := float(st["floor_y"])
	var space := look.get_world_3d().direct_space_state
	var cast := func(pp: float, y_up: float) -> float:
		var a := look.to_global(Vector3(float(st["cx"]) + fwd.x * (al + 25.0) + right.x * pp, fy + y_up, float(st["cz"]) + fwd.y * (al + 25.0) + right.y * pp))
		var b := look.to_global(Vector3(float(st["cx"]) + fwd.x * (al - 10.0) + right.x * pp, fy + y_up, float(st["cz"]) + fwd.y * (al - 10.0) + right.y * pp))
		var q := PhysicsRayQueryParameters3D.create(a, b)
		var hit := space.intersect_ray(q)
		return 35.0 if hit.is_empty() else a.distance_to(hit["position"])
	var knee: float = cast.call(0.0, 1.0)
	var head: float = cast.call(0.0, 1.7)
	var side_l: float = cast.call(-10.0, 1.0)
	var side_r: float = cast.call(10.0, 1.0)
	ok("the glacier cave can be walked into: from 25 m out, knee and head height reach 10 m inside its mouth", knee >= 35.0 and head >= 35.0,
		"knee %.1f m, head %.1f m of 35" % [knee, head])
	ok("  negative: the same knee-height ray 10 m to either side of the axis meets the ice face", side_l < 30.0 and side_r < 30.0,
		"left %.1f m, right %.1f m" % [side_l, side_r])


## sample points along the border's edge (cells where |d| < 20 m), step out along the gradient; share of Opal picks per bin
func _border_profile(fl: Node, region: RefCounted) -> Array:
	var bins := {}
	var tot := {}
	var M: Dictionary = XaOpal._mask
	var b: Vector4 = M["box"]
	var c: float = M["cell"]
	var found := 0
	var k := 0
	while found < 70 and k < 200000:
		k += 1
		var h := KRand.cell(9301, k, 3)
		var sx := lerpf(b.x, b.z, KRand.unit(h))
		var sz := lerpf(b.y, b.w, KRand.unit(KRand.mix32(h + 1)))
		if absf(XaOpal.d_at(sx, sz)) > 20.0:
			continue
		# only the border with Xanadu's own ground (the land round it is drawn everywhere in this region)
		var g := Vector2(XaOpal.d_at(sx + c, sz) - XaOpal.d_at(sx - c, sz), XaOpal.d_at(sx, sz + c) - XaOpal.d_at(sx, sz - c))
		if g.length() < 1e-3:
			continue
		g = g.normalized()
		found += 1
		for bi in range(-8, 9):
			var o := float(bi) * 60.0
			for q in 6:
				var hq := KRand.cell(9311, k * 7 + q, bi + 20)
				var t := Vector2(-g.y, g.x) * (KRand.unit(hq) - 0.5) * 60.0
				var sp2 := Vector2(sx, sz) + g * (o + (KRand.unit(KRand.mix32(hq + 1)) - 0.5) * 60.0) + t
				var p: Vector2 = region.call("sphere_to_scene", sp2.x, sp2.y)
				var y := float(region.call("height_at", p.x, p.y))
				for sp: String in [fl.call("_tree_species", p.x, p.y, y, KRand.unit(KRand.mix32(hq + 2)) * 0.2, KRand.unit(KRand.mix32(hq + 3))),
						fl.call("_cluster_species", p.x, p.y, y, KRand.unit(KRand.mix32(hq + 4)) * 0.5, KRand.unit(KRand.mix32(hq + 5)))]:
					if sp == "":
						continue
					tot[bi] = int(tot.get(bi, 0)) + 1
					if _is_opal(sp):
						bins[bi] = int(bins.get(bi, 0)) + 1
	var share := []
	for bi in range(-8, 9):
		share.append(snappedf(float(bins.get(bi, 0)) / maxf(float(tot.get(bi, 0)), 1.0), 0.01))
	var max_step := 0.0
	var mixed := 0
	for i in share.size():
		if i > 0:
			max_step = maxf(max_step, absf(float(share[i]) - float(share[i - 1])))
		if float(share[i]) > 0.1 and float(share[i]) < 0.7:
			mixed += 1
	return [max_step, mixed, share]

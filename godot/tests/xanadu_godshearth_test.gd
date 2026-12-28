extends SceneTree
## GOD'S HEARTH IN THE OPEN WORLD (xanadu/xa_godshearth.gd and xa_godshearth_sites.gd; the owner, 2026-12-09: "gods hearth once
## we have xanadu rebaked"; the checks godot/BIOME_OPENWORLD_HANDOFF.md section 1 sets, on Opal Valley's pattern). Headless, on
## the drawn Xanadu sphere at 1:20:
##   & <godot> --headless --path godot --script res://tests/xanadu_godshearth_test.gd '--' --drawn --no-grass --no-opal
## Checks, each with a negative:
##   - the mask reads inside at every station (negative: 8 km west of the Grove reads outside)
##   - the stations are their own builder's (gh_station_look.gd) on the drawn ground: each station, its pools, the Grand Prismatic
##     Spring, a geyser, hearth trees and fauna placed, every station inside the caldera, each pool within 0.5 m of the ground
##     across it (negative: a pool record moved 4 km out reads outside)
##   - the soil's heat: boiling at the pools, nothing 8 km out; no caldera tree where the soil boils (negative: with the vents
##     cleared the same point grows one)
##   - every species the caldera places is picked inside it (negative: 8 km outside none is)
##   - the drawn lattice at the Hot Lake and the Grove holds the caldera's trees and floor (negative: a lattice 8 km out holds none)
##   - the border is an ecotone (no step over 0.3 between 60 m bins, 3+ mixed bins; negative: with no band it is a step)

const KRand := preload("res://tests/rand/krand.gd")
const XaGH := preload("res://xanadu/xa_godshearth.gd")
var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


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
	# (by the clock as well: with nothing to draw 20,000 frames pass in seconds, and where no built library is kept a slow machine is at it for minutes)
	if (fl == null or not bool(fl.get("lib_ok")) or bool(fl.call("stale"))) and (frame < 20000 or Time.get_ticks_msec() < 1500000):
		return false
	_audit(fl)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _is_gh(sp: String) -> bool:
	return XaGH.species().has(sp)


## picks at n points round a sphere-frame point (radius r): the tree and floor choice each
func _picks(fl: Node, region: RefCounted, c: Vector2, r: float, n: int, seed: int, counts: Dictionary) -> Array:
	var tot := 0
	var gh := 0
	for k in n:
		var h := KRand.cell(seed, k, 17)
		var a := TAU * KRand.unit(h)
		var rr := r * sqrt(KRand.unit(KRand.mix32(h + 1)))
		var p: Vector2 = region.call("sphere_to_scene", c.x + cos(a) * rr, c.y + sin(a) * rr)
		var y := float(region.call("height_at", p.x, p.y))
		for sp: String in [fl.call("_tree_species", p.x, p.y, y, KRand.unit(KRand.mix32(h + 2)) * 0.25, KRand.unit(KRand.mix32(h + 3))),
				fl.call("_cluster_species", p.x, p.y, y, KRand.unit(KRand.mix32(h + 4)) * 0.6, KRand.unit(KRand.mix32(h + 5)))]:
			if sp == "":
				continue
			tot += 1
			counts[sp] = int(counts.get(sp, 0)) + 1
			if _is_gh(sp):
				gh += 1
	return [tot, gh]


func _audit(fl: Node) -> void:
	var region: RefCounted = scene.get("region")
	var st: Dictionary = fl.get("gh_stats")
	ok("God's Hearth's library read (the station's own: gh_hearth_flora.gd)", not st.is_empty() and XaGH.loaded(), str(st))
	if st.is_empty():
		return
	var protos: Dictionary = fl.get("protos")
	var by_species: Dictionary = fl.get("by_species")
	var bad := []
	var n_gh := 0
	for pkey: String in protos.keys():
		if not _is_gh(pkey.get_slice("|", 1)):
			continue
		n_gh += 1
		for pt: Dictionary in (protos[pkey]["parts"] as Array):
			if pt.get("mesh") == null or pt.get("material") == null:
				bad.append(pkey)
	ok("every God's Hearth prototype has its meshes and materials", bad.is_empty() and n_gh >= 60, "%d prototypes, bad %s" % [n_gh, str(bad.slice(0, 6))])

	# 1. the mask
	var S := XaGH.stations()
	var inside := S.size() == XaGH.STATIONS.size()
	for p: Vector2 in S:
		inside = inside and XaGH.d_at(p.x, p.y) < 0.0
	ok("every station reads inside the caldera", inside)
	var grove: Vector2 = S[XaGH.STATIONS.find("ventgrove")]
	var lake: Vector2 = S[XaGH.STATIONS.find("prismbasin")]
	# 8 km west of the Grove: the picks round it (900 m) and the lattice round it (the placer's radius) both clear of the edge
	var outp := grove + Vector2(-8000.0, 0.0)
	# (and where things do grow outside it: on Xanadu's plain. 8 km west is the Godthrone, 1,200 to 2,700 m up, bare by the land's rules: --soils)
	var plain := grove + Vector2(0.0, 8000.0)
	ok("  negative: 8 km west of the Grove reads outside, over 2 km from the edge", XaGH.weight(outp.x, outp.y) == 0.0 and XaGH.d_at(outp.x, outp.y) > 2000.0,
		"d %.0f" % XaGH.d_at(outp.x, outp.y))

	# 2. the stations, by their own builder
	var sites: Node = scene.get("gh_sites")
	if sites == null:
		ok("the stations stand", false, "no gh_sites node")
		return
	var rep: Dictionary = sites.call("report")
	var missing := []
	for k: String in (rep["want"] as Array):
		if int((rep["placed"] as Dictionary).get(k, 0)) == 0:
			missing.append(k)
	ok("the stations stand by their own builder (%s)" % ", ".join(rep["want"]), missing.is_empty() and int(rep["placed"]["stations"]) == 5,
		"placed %s; missing %s" % [str(rep["placed"]), str(missing)])
	ok("  every station inside the caldera", int(rep["outside"]) == 0, "%d outside" % int(rep["outside"]))
	var worst := 0.0
	var n_pool := 0
	var hot_pt := Vector2.ZERO
	for R: Dictionary in (rep["records"] as Array):
		for P: Dictionary in (R["springs"] as Array):
			var at: Array = P["at"]
			# the station seats a disc on the higher of its centre's and its rim's ground (the Grand Prismatic: max(h(c), h(c + 38 m
			# east)) + 0.24): within 0.5 m of the ground's range across the disc
			var gs: Array = []
			for o: Vector2 in [Vector2.ZERO, Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
				gs.append(float(region.call("height_at", float(at[0]) + o.x * float(P["r"]), float(at[2]) + o.y * float(P["r"]))))
			var y := float(at[1])
			worst = maxf(worst, maxf(float(gs.min()) - y, y - float(gs.max())))
			n_pool += 1
			if hot_pt == Vector2.ZERO:
				hot_pt = region.call("scene_to_sphere", float(at[0]), float(at[2]))
	ok("  each pool sits on the drawn ground (within 0.5 m of the ground across it)", n_pool >= 10 and worst < 0.5,
		"%d pools, worst %.2f m" % [n_pool, worst])
	ok("  negative: a pool moved 4 km out reads outside", XaGH.weight(hot_pt.x - 4000.0, hot_pt.y) == 0.0)

	# 3. the soil's heat
	var t_hot := XaGH.heat_at(hot_pt.x, hot_pt.y)
	ok("the soil boils at a pool (%.0f C) and is cold 8 km out" % t_hot, t_hot >= XaGH.T_BOIL and XaGH.heat_at(outp.x, outp.y) == 0.0)
	ok("  no caldera tree where the soil boils", XaGH.tree_at(hot_pt.x, hot_pt.y, 0.3, 0.5) == "")
	var keep: Array = XaGH.vents.duplicate()
	XaGH.vents.clear()
	var cold_tree := XaGH.tree_at(hot_pt.x, hot_pt.y, 0.3, 0.5)
	XaGH.vents = keep
	ok("  negative: with the vents cleared the same point is not left bare", cold_tree != "", "'%s'" % cold_tree)
	# the heat bands: over 3000 points inside, every tree the caldera picks stands in its band
	var band_bad := []
	for k in 3000:
		var h := KRand.cell(9601, k, 5)
		var q := lake + Vector2((KRand.unit(h) - 0.5) * 3000.0, (KRand.unit(KRand.mix32(h + 1)) - 0.5) * 3000.0)
		var sp := XaGH.tree_at(q.x, q.y, KRand.unit(KRand.mix32(h + 2)), KRand.unit(KRand.mix32(h + 3)))
		var t := XaGH.heat_at(q.x, q.y)
		if (sp == "cathedral_siphon" and t < XaGH.T_BELT) or (sp == "bobbysock_ghost" and (t < XaGH.T_FRINGE or t >= XaGH.T_BELT)) or (sp != "" and sp != "?" and t >= XaGH.T_BOIL):
			band_bad.append("%s at %.0f C" % [sp, t])
	ok("every caldera tree stands in its heat band (3000 points)", band_bad.is_empty(), ", ".join(band_bad.slice(0, 5)))

	# 4. every species picked inside, none outside
	var all := {}
	for i in S.size():
		_picks(fl, region, S[i], 900.0, 2400, 9700 + i, all)
	var never := []
	for sp: String in XaGH.species():
		if sp == "boil_cup":
			continue
		if by_species.has(sp) and int(all.get(sp, 0)) == 0:
			never.append(sp)
	var line := []
	for sp: String in XaGH.species():
		line.append("%s %d" % [sp, int(all.get(sp, 0))])
	print("  picked: ", ", ".join(line))
	ok("every species the caldera's placer grows is picked in it (the boil cup is the station's, at its pools)", never.is_empty(), "never: " + ", ".join(never))
	var out_c := {}
	var r_out: Array = _picks(fl, region, plain, 900.0, 1200, 9801, out_c)
	ok("  negative: 8 km outside none is picked", XaGH.weight(plain.x, plain.y) == 0.0 and int(r_out[1]) == 0 and int(r_out[0]) > 0, "%d of %d picks" % [int(r_out[1]), int(r_out[0])])

	# 5. the lattice actually drawn
	var drawn_miss := []
	for s: String in ["prismbasin", "ventgrove"]:
		var c: Vector2 = S[XaGH.STATIONS.find(s)]
		var p: Vector2 = region.call("sphere_to_scene", c.x, c.y)
		var R: Dictionary = fl.call("_compute_staged_lattice", p)
		var tally: Dictionary = R.get("gh", {})
		var n_tr := 0
		var n_fl := 0
		for sp: String in tally.keys():
			if sp.begins_with("gh_"):
				n_fl += int(tally[sp])
			else:
				n_tr += int(tally[sp])
		print("  drawn at %-10s %d caldera trees, %d floor plants: %s" % [s, n_tr, n_fl, str(tally)])
		if n_tr == 0 or n_fl == 0:
			drawn_miss.append(s)
	ok("the drawn lattice at the Hot Lake and the Grove holds the caldera's trees and floor", drawn_miss.is_empty(), ", ".join(drawn_miss))
	var po: Vector2 = region.call("sphere_to_scene", plain.x, plain.y)
	var Ro: Dictionary = fl.call("_compute_staged_lattice", po)
	ok("  negative: a lattice 8 km outside holds none", (Ro.get("gh", {}) as Dictionary).is_empty(), str(Ro.get("gh", {})).left(120))

	# 6. the border
	var prof := _border_profile(fl, region)
	ok("across the border the share falls through an ecotone (no step over 0.3 between 60 m bins; 3+ bins between 0.1 and 0.7)",
		float(prof[0]) <= 0.3 and int(prof[1]) >= 3, "max step %.2f, mixed bins %d: %s" % [float(prof[0]), int(prof[1]), str(prof[2])])
	XaGH.band = 0.0
	XaGH.jitter = 0.0
	var hard := _border_profile(fl, region)
	XaGH.band = XaGH.BAND
	XaGH.jitter = XaGH.JITTER
	ok("  negative: with no band the edge is a step", float(hard[0]) > 0.4 and int(hard[1]) <= 1, "max step %.2f: %s" % [float(hard[0]), str(hard[2])])


## points on the border (|d| < 20 m), stepped out along its normal: the caldera's share of the picks per 60 m bin
func _border_profile(fl: Node, region: RefCounted) -> Array:
	var bins := {}
	var tot := {}
	var M: Dictionary = XaGH._mask
	var b: Vector4 = M["box"]
	var c: float = M["cell"]
	var found := 0
	var k := 0
	while found < 70 and k < 200000:
		k += 1
		var h := KRand.cell(9901, k, 3)
		var sx := lerpf(b.x, b.z, KRand.unit(h))
		var sz := lerpf(b.y, b.w, KRand.unit(KRand.mix32(h + 1)))
		if absf(XaGH.d_at(sx, sz)) > 20.0:
			continue
		var g := Vector2(XaGH.d_at(sx + c, sz) - XaGH.d_at(sx - c, sz), XaGH.d_at(sx, sz + c) - XaGH.d_at(sx, sz - c))
		if g.length() < 1e-3:
			continue
		g = g.normalized()
		found += 1
		for bi in range(-8, 9):
			var o := float(bi) * 60.0
			for q in 6:
				var hq := KRand.cell(9911, k * 7 + q, bi + 20)
				var t := Vector2(-g.y, g.x) * (KRand.unit(hq) - 0.5) * 60.0
				var sp2 := Vector2(sx, sz) + g * (o + (KRand.unit(KRand.mix32(hq + 1)) - 0.5) * 60.0) + t
				var p: Vector2 = region.call("sphere_to_scene", sp2.x, sp2.y)
				var y := float(region.call("height_at", p.x, p.y))
				for sp: String in [fl.call("_tree_species", p.x, p.y, y, KRand.unit(KRand.mix32(hq + 2)) * 0.2, KRand.unit(KRand.mix32(hq + 3))),
						fl.call("_cluster_species", p.x, p.y, y, KRand.unit(KRand.mix32(hq + 4)) * 0.5, KRand.unit(KRand.mix32(hq + 5)))]:
					if sp == "":
						continue
					tot[bi] = int(tot.get(bi, 0)) + 1
					if _is_gh(sp):
						bins[bi] = int(bins.get(bi, 0)) + 1
	# the share normalised by the inside's plateau (the caldera's own take about half the picks well inside: Xanadu's trees
	# keep the cool ground), so the step and the mixed bins read the edge, not the plateau
	var raw := []
	for bi in range(-8, 9):
		raw.append(float(bins.get(bi, 0)) / maxf(float(tot.get(bi, 0)), 1.0))
	var plateau := maxf((float(raw[0]) + float(raw[1]) + float(raw[2])) / 3.0, 0.01)
	var share := []
	for v in raw:
		share.append(snappedf(minf(float(v) / plateau, 1.0), 0.01))
	var max_step := 0.0
	var mixed := 0
	for i in share.size():
		if i > 0:
			max_step = maxf(max_step, absf(float(share[i]) - float(share[i - 1])))
		if float(share[i]) > 0.1 and float(share[i]) < 0.7:
			mixed += 1
	return [max_step, mixed, share]

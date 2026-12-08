extends SceneTree
## THE BIOME AUDIT (the owner, 2026-12-08: "audit biome to make sure all species and features actually show up in the open world.
## Make note of bare regions where unexpected"). Headless, on the drawn Xanadu sphere:
##   & <godot> --headless --path godot --script res://tests/xanadu_flora_audit.gd '--' --drawn --no-grass --no-life [--out=<json>] [--step=250]
## Samples the drawn region on a grid (the tiles' box, scene frame) with xa_flora's own species choice (_tree_species and
## _cluster_species, the lattice's draws at several unit values a cell): each species' share of the samples, every library species
## that no sample picks (a species that never shows), and per cell the trees' and the floor's density with what explains a bare
## cell (water, a cliff, snow, a town, dry ground). --out writes the grid for openworld/xanadu-sphere/tools/flora_audit.py, which
## adds the scale model's biome polygons (bare ground inside another biome is that biome's, undeployed) and draws the map.
## Checks, each with a negative:
##   - every species the library holds is picked somewhere (negative: a species added to the library under no zone is caught);
##   - the stations' species are picked (negative: KRATOR_XA_STATIONS=0 picks none of them)

const KRand := preload("res://tests/rand/krand.gd")
var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
const STATION_SP := ["agatepine", "mistspruce", "krummholz", "xa_dwarfwillow", "cloudtrumpet", "cloudhaze", "mistfern", "cloudcherry",
	"talldawnredwood", "tallwingnut", "tallhazeblossom", "talllotustrumpet", "tallwisteria", "tallagatetree", "tallhyrcanoak",
	"tallcloudfern", "tallcacao", "tallvioletplantain"]
## the drawn tiles' box in the scene frame (index tile i -16..-14, j -5..-4 at 16 km, less the frame's offset)
const BOX := [-18000.0, -15800.0, 30000.0, 16200.0]
const DRAWS := 8


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _arg(name: String, d: String) -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with(name + "="):
			return a.substr(name.length() + 1)
	return d


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 3:
		return false
	var fl: Node = scene.get("flora")
	if (fl == null or not bool(fl.get("lib_ok")) or bool(fl.call("stale"))) and frame < 20000:
		return false
	_audit(fl)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _sample(fl: Node, region: RefCounted, step: float, counts: Dictionary, cells: Array) -> void:
	var snow: float = fl.get("snow_m")
	var nx := int((float(BOX[2]) - float(BOX[0])) / step)
	var nz := int((float(BOX[3]) - float(BOX[1])) / step)
	for j in nz:
		for i in nx:
			var x := float(BOX[0]) + (float(i) + 0.5) * step
			var z := float(BOX[1]) + (float(j) + 0.5) * step
			var y := float(region.call("height_at", x, z))
			var t_n := 0
			var c_n := 0
			for k in DRAWS:
				var h := KRand.cell(7177, i * 31 + k, j)
				# the draws jitter inside the cell, as the lattice's do
				var px := x + (KRand.unit(h) - 0.5) * step * 0.8
				var pz := z + (KRand.unit(KRand.mix32(h + 1)) - 0.5) * step * 0.8
				var py := float(region.call("height_at", px, pz))
				var sp: String = fl.call("_tree_species", px, pz, py, KRand.unit(KRand.mix32(h + 2)), KRand.unit(KRand.mix32(h + 3)))
				if sp != "":
					t_n += 1
					counts[sp] = int(counts.get(sp, 0)) + 1
				var sc: String = fl.call("_cluster_species", px, pz, py, KRand.unit(KRand.mix32(h + 4)), KRand.unit(KRand.mix32(h + 5)))
				if sc != "":
					c_n += 1
					counts[sc] = int(counts.get(sc, 0)) + 1
			if cells != null:
				var Z: Dictionary = fl.call("zones", x, z, y)
				var lake := not (region.call("lake_at", x, z) as Dictionary).is_empty()
				var town := bool(fl.call("_in_house", x, z, 0.0)) or bool(fl.call("_in_ring", x, z))
				cells.append([snappedf(x, 1.0), snappedf(z, 1.0), snappedf(y, 0.1), t_n, c_n, 1 if lake else 0, snappedf(float(Z["sl"]), 0.01),
					snappedf(float(Z.get("rain", -1.0)), 1.0), snappedf(float(Z.get("temp", 0.0)), 0.1), snappedf(float(Z.get("arid", 0.0)), 0.01),
					snappedf(float(Z["dry"]), 0.01), snappedf(float(Z.get("alpine", 0.0)), 0.01), 1 if y > snow else 0, 1 if town else 0,
					snappedf(float(Z["wet"]), 0.01)])


func _audit(fl: Node) -> void:
	var region: RefCounted = scene.get("region")
	ok("the library read", fl != null and bool(fl.get("lib_ok")))
	if fl == null or not bool(fl.get("lib_ok")):
		return
	var step := float(_arg("--step", "250"))
	var by_species: Dictionary = fl.get("by_species")
	var counts := {}
	var cells: Array = []
	var t0 := Time.get_ticks_msec()
	_sample(fl, region, step, counts, cells)
	var total := 0
	for v: Variant in counts.values():
		total += int(v)
	print("sampled %d cells x %d draws in %d ms; %d picks" % [cells.size(), DRAWS, Time.get_ticks_msec() - t0, total])
	var sp_list: Array = by_species.keys()
	sp_list.sort()
	var never: Array = []
	for sp: String in sp_list:
		var c := int(counts.get(sp, 0))
		print("  %-20s %7d  %.3f%%" % [sp, c, 100.0 * c / maxf(total, 1.0)])
		if c == 0:
			never.append(sp)
	# the cherry a cloud cherry: oidong's own species left in by_species are not this scene's
	ok("every species the library holds is picked somewhere", never.is_empty(), "never: %s" % ", ".join(never))
	var st_never: Array = []
	for sp2: String in STATION_SP:
		if int(counts.get(sp2, 0)) == 0:
			st_never.append(sp2)
	ok("the stations' species are picked (the ranges' conifers and willow, the cloud forest's kin, the floor's tall cousins)",
		st_never.is_empty(), "missing: %s" % ", ".join(st_never))
	# the negative: the stations switched off, a coarse pass picks none of them
	OS.set_environment("KRATOR_XA_STATIONS", "0")
	var neg := {}
	_sample(fl, region, step * 4.0, neg, [])
	OS.set_environment("KRATOR_XA_STATIONS", "1")
	var neg_n := 0
	for sp3: String in STATION_SP:
		neg_n += int(neg.get(sp3, 0))
	ok("  negative: with the stations off none of their species is picked", neg_n == 0, "%d picks" % neg_n)
	var out := _arg("--out", "")
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string(JSON.stringify({"step": step, "draws": DRAWS, "box": BOX, "off": [-238000.0, -64200.0],
			"cols": ["x", "z", "y", "trees", "floor", "lake", "sl", "rain", "temp", "arid", "dry", "alpine", "snow", "town", "wet"],
			"cells": cells, "counts": counts, "never": never}))
		f.close()
		print("wrote %s" % out)

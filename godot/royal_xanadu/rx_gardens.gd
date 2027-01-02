extends RefCounted
## ROYAL XANADU SPRINKLED GARDENS, GREAT CHAR-BAGHS, WHITE WATER & SQUARES (`godot/royal_xanadu/rx_gardens.gd`)
## Brings the Citadel build's beloved urban greenery & waterworks onto Erehwon City's open-world terrain:
##   1. The 6 Walled Four-Quarter Great Char-Bagh Gardens + Axial Canal, Lotus Fountain Pool, Baradaris,
##      Marble Chadar Slope & Still Pool (`cd_quarters.gd`);
##   2. The White Water Marble Chadar Cascade, Giant Lily Terraces & Nine-Spout Harbour Drum (`cd_white.gd`);
##   3. The Two Hillside Squares — Dyers' Vat Square & Plane-Tree Tea Square (`cd_squares.gd`);
##   4. The Eight-Orders Wheel Hub & Flagged Processional Avenues (`cd_town.gd::_hub`, `_avenues`) + Flower Banks;
##   5. Sprinkled Ward Pocket Gardens & Terraced Orchards across all `garden: true` & `xa_orchard_plot` lots
##      nestled among the colorful Royal Xanadu wards (raised stone/sawtooth-brick kerbs, lush lawn parterres,
##      pebble-mosaic walks, low clipped boxwood hedges, stone benches, water basins, flower drifts & flowering
##      ward trees `wisteria`, `cherry`, `ginkgo`, `shangri`, `flame`, `maple`, `parrotia`, `cypress`, `pagfir`).

const Cd := preload("res://citadel/cd_kit.gd")
const CdZone := preload("res://citadel/cd_zone.gd")
const CdMats := preload("res://citadel/cd_mats.gd")
const CdGarden := preload("res://citadel/cd_garden.gd")
const CdFlow := preload("res://citadel/cd_flow.gd")
const Quarters := preload("res://citadel/cd_quarters.gd")
const White := preload("res://citadel/cd_white.gd")
const Squares := preload("res://citadel/cd_squares.gd")
const Town := preload("res://citadel/cd_town.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const RxBuildings := preload("res://royal_xanadu/rx_buildings.gd")

const CITADEL_TO_EREHWON := Vector3(0.0, -350.0, 404.0)
const POCKET_CLUSTER_M := 24.0


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func _ensure_fieldstones(k: Cd) -> void:
	for j in 4:
		var nm := "fieldstone_%d" % j
		if k.has_part(nm):
			continue
		var p := k.piece(nm, 90.0)
		var ns := FastNoiseLite.new()
		ns.seed = 70 + j
		ns.frequency = 0.9
		var rows: Array = []
		for r in 6:
			var a := -0.50 + (PI * 0.5 + 0.50) * r / 5.0
			var row := PackedVector3Array()
			for c in 11:
				var b := TAU * c / 10.0
				var d := Vector3(cos(b) * cos(a), sin(a), sin(b) * cos(a))
				var out := 1.0 + 0.55 * ns.get_noise_3dv(d * 1.4 + Vector3(j * 3.0, 0, 0))
				row.append(Vector3(d.x * 0.29, d.y * 0.17, d.z * 0.19) * out)
			rows.append(row)
		p.rock("boul", rows)


static func build(parent: Node3D, garden_lots: Array, orchard_lots: Array = [], _h_fn: Callable = Callable()) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var mats: RefCounted = RxBuildings.get_cd_mats()

	var holder := Node3D.new()
	holder.name = "RoyalXanaduGardens"
	parent.add_child(holder)

	var static_root := Node3D.new()
	static_root.name = "RxGardenColliders"
	holder.add_child(static_root)

	var z: Node3D = CdZone.new()
	z.name = "RxCitadelLandscape"
	z.setup("rx_gardens", Transform3D(Basis.IDENTITY, CITADEL_TO_EREHWON), mats, null, 0)
	z.set_meta("plants_off", 1450.0)
	z.set_meta("plants_far", 3.2)
	holder.add_child(z)

	var k: Cd = z.k

	# 1. Great Char-Baghs & Axial Water Canal (cd_quarters.gd)
	Quarters.draw(z, k)
	# Remove SubViewport Twin on StillPool so open-world worker build stays 100% thread-safe & lightweight
	var twin_n := z.get_node_or_null("StillPoolTwin")
	if twin_n != null:
		z.remove_child(twin_n)
		twin_n.free()

	# 2. The White Water Marble Chadar Cascade & Nine-Spout Drum (cd_white.gd)
	White.draw(z, k)

	# 3. Dyers' Square, Plane-Tree Tea Square & Stepping-Stone Paths (cd_squares.gd)
	_ensure_fieldstones(k)
	Squares.draw(z, k)

	# 4. Flagged & Kerbed Processional Avenues + Eight-Orders Wheel Hub (cd_town.gd)
	var aves := Town._avenues()
	for j in range(aves.size()):
		Town._avenue(k, j)
	Town._hub(z, k)

	# 5. Sprinkled Ward Pocket Gardens & Terraced Orchards across all wards!
	var pocket_stats := _build_sprinkled_pocket_gardens(z, k, garden_lots, orchard_lots)

	# Ensure all referenced CdMats textures/shaders are loaded before building meshes
	var want_keys := _collect_zone_material_keys(z, k)
	mats.call("load_all", want_keys)

	# Place hero GLB figures requested by Quarters (e.g. cd_lotus_fountain_hero.glb)
	var figs_placed := _place_zone_figures(z)

	# Finish CdZone (builds all CdKit meshes, MultiMesh parts, Flow water meshes, CdPlants MultiMeshes, and StaticBody3D colliders!)
	z.finish(static_root)
	if z.body != null:
		z.body.transform = Transform3D(Basis.IDENTITY, CITADEL_TO_EREHWON)

	return {
		"pocket_gardens": int(pocket_stats.get("pockets", 0)),
		"pocket_trees": int(pocket_stats.get("trees", 0)),
		"pocket_flowers": int(pocket_stats.get("flowers", 0)),
		"fountain_figures": figs_placed,
		"gardens_ms": Time.get_ticks_msec() - t0,
	}


static func _build_sprinkled_pocket_gardens(z: Node3D, k: Cd, garden_lots: Array, orchard_lots: Array) -> Dictionary:
	var gr: RefCounted = z.grow()
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261231

	var brick := Quarters._teeth(k)
	var hedge := Quarters._clipped(k)
	var bench_nm := CdGarden.bench(k, 1.45, "cal")

	var pockets := 0
	var trees_n := 0
	var flowers_n := 0

	var flower_palettes := [
		["bl.cr", "cup.wh", "quin.go", "daisy"],
		["bl.pk", "cup.vi", "firelily", "osmanthus"],
		["bl.go", "cup.cr", "lupin", "saffron"],
		["bl.vi", "cup.go", "cornlily", "poppy"],
		["bl.wh", "cup.pk", "osmanthus", "edel"],
		["bl.or", "cup.tq", "fireweed", "aster"],
	]

	for idx in range(garden_lots.size()):
		var L: Dictionary = garden_lots[idx]
		var x := float(L.get("x", 0.0))
		var zz := float(L.get("z", 0.0)) - 404.0
		var gw := clampf(float(L.get("w", 8.0)), 5.0, 18.0)
		var gd := clampf(float(L.get("d", 8.0)), 5.0, 18.0)
		var gkey := str(L.get("key", "xa_parterre"))
		var hw := gw * 0.47
		var hd := gd * 0.47
		# Skip garden tiles that lie inside one of the 6 Great Char-Baghs, White Water, or the River Alph stream!
		if Quarters.over(x, zz, 2.0) or White.over(x, zz) or Town.on_avenue(x, zz, 1.2) or Town.on_alph(x, zz, maxf(hw, hd) + 1.5):
			continue
		if v2(x, zz - 122.0).length() > 1150.0:
			continue
		var y := Ground.town(x, zz)
		if y < Ground.LAKE + 0.8:
			continue

		# Sample corners so raised stone garden terrace skirt sits flush with zero floating edges!
		var y_hi := y
		var y_lo := y
		for ox: float in [-hw, hw]:
			for oz: float in [-hd, hd]:
				var gh := Ground.town(x + ox, zz + oz)
				y_hi = maxf(y_hi, gh)
				y_lo = minf(y_lo, gh)
		if y_hi - y_lo > 4.8:
			# Steep hillside bank: plant natural flowering shrubs & trees directly on the slope!
			var bank_trees := Town.blossom(x, zz)
			gr.put(bank_trees[rng.randi() % bank_trees.size()], Vector3(x, y - 0.12, zz), INF, rng.randf_range(0.65, 0.98))
			trees_n += 1
			for bi in 4:
				var bx_p := x + rng.randf_range(-hw * 0.7, hw * 0.7)
				var bz_p := zz + rng.randf_range(-hd * 0.7, hd * 0.7)
				var fp: Array = flower_palettes[(idx + bi) % flower_palettes.size()]
				gr.put(fp[bi % fp.size()], Vector3(bx_p, Ground.town(bx_p, bz_p) - 0.06, bz_p), INF, rng.randf_range(0.55, 0.90))
				flowers_n += 1
			continue

		var y_top := lerpf(y_lo, y_hi, 0.72) + 0.16
		var foot := y_lo - 0.55
		pockets += 1

		# Stone-kerbed garden parterre terrace
		k.bx("cu.#a89f8e", x - hw, foot, zz - hd, x + hw, y_top, zz + hd, 0.02, "tb")
		k.sol_box(x - hw, foot, zz - hd, x + hw, y_top, zz + hd)

		var is_water_tile := gkey.contains("pond") or gkey.contains("pool") or gkey.contains("rill")
		var is_walk_tile := gkey.contains("walk") or gkey.contains("court") or gkey.contains("pergola") or gkey.contains("kiosk")

		if is_water_tile:
			# Pebble walk deck with turquoise-tiled octagonal lotus water basin!
			k.flat("pb.star", Cd.rect2(x - hw + 0.08, zz - hd + 0.08, x + hw - 0.08, zz + hd - 0.08), y_top)
			var br := minf(hw, hd) * 0.54
			var oct := Cd.ring(8, br, v2(x, zz), PI / 8.0)
			var oct_in := Cd.ring(8, br - 0.24, v2(x, zz), PI / 8.0)
			k.prism("kash", oct, y_top, y_top + 0.34, {"top": false})
			k.band("cal", oct, oct_in, y_top + 0.34, true)
			k.flat("wa.lotus", oct_in, y_top + 0.24)
			for li in 3:
				var la := TAU * float(li) / 3.0 + float(idx)
				gr.put("lotus" if li == 0 else "pad", Vector3(x + cos(la) * br * 0.36, y_top + 0.25, zz + sin(la) * br * 0.36), INF, rng.randf_range(0.75, 1.05))
				flowers_n += 1
		elif is_walk_tile:
			# River-pebble mosaic walk court with stone bench & corner blossom planters
			var walk_mat := "pb.rose" if (idx % 2 == 0) else "pb.scale"
			k.flat(walk_mat, Cd.rect2(x - hw + 0.06, zz - hd + 0.06, x + hw - 0.06, zz + hd - 0.06), y_top)
			if idx % 3 == 0:
				var byaw := (PI * 0.5) if (idx % 2 == 0) else 0.0
				k.put(bench_nm, Transform3D(Basis(Vector3.UP, byaw), Vector3(x, y_top, zz)))
			var fp_w: Array = flower_palettes[idx % flower_palettes.size()]
			for sx: float in [-1.0, 1.0]:
				for sz: float in [-1.0, 1.0]:
					if rng.randf() < 0.72:
						gr.put(fp_w[rng.randi() % fp_w.size()], Vector3(x + sx * (hw - 0.72), y_top - 0.02, zz + sz * (hd - 0.72)), INF, rng.randf_range(0.50, 0.78))
						flowers_n += 1
			if rng.randf() < 0.45:
				var wtrees := Town.blossom(x, zz)
				gr.put(wtrees[rng.randi() % wtrees.size()], Vector3(x + rng.randf_range(-1.1, 1.1), y_top - 0.05, zz + rng.randf_range(-1.1, 1.1)), INF, rng.randf_range(0.58, 0.86))
				trees_n += 1
		else:
			# Lush green lawn parterre framed by pebble border, clipped boxwood hedges, flower drifts & a flowering ward tree!
			k.flat("pb.scale", Cd.rect2(x - hw + 0.05, zz - hd + 0.05, x + hw - 0.05, zz + hd - 0.05), y_top)
			var in_w := maxf(1.2, hw - 0.68)
			var in_d := maxf(1.2, hd - 0.68)
			k.flat("lawn", Cd.rect2(x - in_w, zz - in_d, x + in_w, zz + in_d), y_top + 0.015)

			# Clipped boxwood hedge or sawtooth brick border on nearby pockets (within 520 m for crisp detail!)
			if v2(x, zz - 122.0).length() < 520.0 and idx % 2 == 0:
				var h_part := hedge if (idx % 4 == 0) else brick
				for s_e: float in [-1.0, 1.0]:
					k.put(h_part, Transform3D(Basis.from_scale(Vector3(in_w * 1.6, 1.0, 1.0)), Vector3(x, y_top + 0.02, zz + s_e * in_d)))

			var fp: Array = flower_palettes[idx % flower_palettes.size()]
			var n_fl := 14 if v2(x, zz - 122.0).length() < 650.0 else 4
			for fi in range(n_fl):
				var side_i := fi % 4
				var t_fl := (float(fi / 4) + 0.5) / maxf(1.0, ceilf(float(n_fl) / 4.0))
				var bx_f := lerpf(-in_w * 0.82, in_w * 0.82, t_fl) if (side_i % 2 == 0) else ((-1.0 if side_i == 1 else 1.0) * in_w * 0.76)
				var bz_f := ((-1.0 if side_i == 0 else 1.0) * in_d * 0.76) if (side_i % 2 == 0) else lerpf(-in_d * 0.82, in_d * 0.82, t_fl)
				bx_f += rng.randf_range(-0.22, 0.22)
				bz_f += rng.randf_range(-0.22, 0.22)
				gr.put(fp[fi % fp.size()], Vector3(x + bx_f, y_top - 0.02, zz + bz_f), INF, rng.randf_range(0.58, 0.92))
				flowers_n += 1

			if rng.randf() < 0.76:
				var trees := Town.blossom(x, zz)
				var tkey: String = str(trees[(idx + rng.randi()) % trees.size()])
				gr.put(tkey, Vector3(x + rng.randf_range(-0.9, 0.9), y_top - 0.06, zz + rng.randf_range(-0.9, 0.9)), INF, rng.randf_range(0.62, 0.96))
				trees_n += 1

	# Terraced orchard plots (`xa_orchard_plot`)
	for o_v: Variant in orchard_lots:
		var OL: Dictionary = o_v
		var ox := float(OL.get("x", 0.0))
		var ozz := float(OL.get("z", 0.0)) - 404.0
		var ow := float(OL.get("w", 18.0))
		var od := float(OL.get("d", 18.0))
		var rows := maxi(2, int(ow / 4.8))
		var cols := maxi(2, int(od / 4.8))
		for ri in range(rows):
			for ci in range(cols):
				var tx := ox + (float(ri) - float(rows - 1) * 0.5) * 4.4
				var tz := ozz + (float(ci) - float(cols - 1) * 0.5) * 4.4
				if Town.on_alph(tx, tz, 2.8):
					continue
				var ty := Ground.town(tx, tz)
				var sp_t: String = ["cherry", "shangri", "orange", "parrotia"][(ri + ci) % 4]
				gr.put(sp_t, Vector3(tx, ty - 0.1, tz), INF, rng.randf_range(0.72, 0.98))
				trees_n += 1

	return {"pockets": pockets, "trees": trees_n, "flowers": flowers_n}


static func _collect_zone_material_keys(z: Node3D, k: Cd) -> Array:
	var set_k := {}
	for q_v: Variant in z.kits():
		var q: Cd = q_v
		for bk: String in q.bufs.keys():
			set_k[bk] = true
		for pk_v: Variant in q.parts.values():
			for pbk: String in ((pk_v as Cd).bufs.keys()):
				set_k[pbk] = true
	for w_k: String in (z.wants as Array):
		set_k[w_k] = true
	# Standard Flow & Squares shader keys
	for fk: String in ["wa.canal", "wa.lotus", "wa.white", "wa.whitep", "wa.clear", "wa.basin", "wa.black", "vat.lime", "vat.red", "vat.blue", "vat.yel", "li.tea", "lime"]:
		set_k[fk] = true
	return set_k.keys()


static func _place_zone_figures(z: Node3D) -> int:
	var figs: Array = z.get("figures") if z.get("figures") is Array else []
	var n := 0
	for f_v: Variant in figs:
		var fd: Dictionary = f_v
		var path := str(fd.get("path", ""))
		if path == "" or not ResourceLoader.exists(path):
			continue
		var res := load(path)
		var inst: Node3D = null
		if res is PackedScene:
			inst = (res as PackedScene).instantiate() as Node3D
		if inst == null:
			continue
		var sc := float(fd.get("size", 1.0))
		inst.transform = Transform3D(Basis(Vector3.UP, float(fd.get("yaw", 0.0))).scaled(Vector3.ONE * sc), fd.get("p", Vector3.ZERO) as Vector3)
		z.add_child(inst)
		n += 1
	return n

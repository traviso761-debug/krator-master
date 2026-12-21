extends Node3D
## KLPLANT's placer: a preset's baked variants scattered on the ground round a point, drawn as MultiMeshes in square
## tiles, each tile one MultiMeshInstance3D per (variant, LOD) with visibility ranges (LOD 0 near, 1 mid, 2 far, faded),
## so the draw count is tiles x variants and only the near tiles pay for the fine twigs.
## Placement keeps core/rand's rule: a cell (cell_m square) holds a plant with chance `density`, its offset, variant,
## turn and size hashed from (the world's seed, the preset, the cell, a salt), never from a draw order.
##   var f := KLPlantField.new()
##   f.setup("bush", 7, centre_xz, 60.0, func(x, z): return ground_y, func(x, z): return keep_out)
##   add_child(f); f.rebuild()

const KLPlantLib := preload("res://krator/lplant/lplant_lib.gd")
const KRand := preload("res://tests/rand/krand.gd")

var preset_name := "bush"
var world_seed := 7
var k_variants := 4
var centre := Vector2.ZERO
var radius := 60.0
var cell_m := 3.0
var density := 0.35
var tile_m := 24.0
var lod_end := [14.0, 40.0, 120.0]       # where LOD 0, 1 and 2 stop drawing
var lod_fade := 3.0
var scale_rng := Vector2(0.75, 1.25)
var height_fn: Callable
var keep_out_fn: Callable
var placed: Array[Transform3D] = []
var placed_variant: PackedInt32Array = []
var stats := {}


func setup(p_preset: String, p_seed: int, p_centre: Vector2, p_radius: float, p_height: Callable, p_keep_out: Callable = Callable()) -> void:
	preset_name = p_preset
	world_seed = p_seed
	centre = p_centre
	radius = p_radius
	height_fn = p_height
	keep_out_fn = p_keep_out


## the plants of every cell within the radius: transforms and variants, from the cells' hashes alone
func place() -> void:
	placed.clear()
	placed_variant = PackedInt32Array()
	var sd := KRand.child(world_seed, "lplant/" + preset_name)
	var c0 := Vector2i(floori((centre.x - radius) / cell_m), floori((centre.y - radius) / cell_m))
	var c1 := Vector2i(floori((centre.x + radius) / cell_m), floori((centre.y + radius) / cell_m))
	for iz in range(c0.y, c1.y + 1):
		for ix in range(c0.x, c1.x + 1):
			if KRand.unit(KRand.hash_ints(sd, [ix, iz, 0])) >= density:
				continue
			var x := (float(ix) + 0.15 + 0.7 * KRand.unit(KRand.hash_ints(sd, [ix, iz, 1]))) * cell_m
			var z := (float(iz) + 0.15 + 0.7 * KRand.unit(KRand.hash_ints(sd, [ix, iz, 2]))) * cell_m
			if Vector2(x, z).distance_to(centre) > radius:
				continue
			if keep_out_fn.is_valid() and bool(keep_out_fn.call(x, z)):
				continue
			var y: float = float(height_fn.call(x, z)) if height_fn.is_valid() else 0.0
			if is_nan(y) or y < -9000.0:
				continue
			var v := int(KRand.unit(KRand.hash_ints(sd, [ix, iz, 3])) * float(k_variants)) % k_variants
			var turn := KRand.unit(KRand.hash_ints(sd, [ix, iz, 4])) * TAU
			var s := lerpf(scale_rng.x, scale_rng.y, KRand.unit(KRand.hash_ints(sd, [ix, iz, 5])))
			# sunk a little, so the root crown never hangs over a slope
			placed.append(Transform3D(Basis(Vector3.UP, turn).scaled(Vector3(s, s, s)), Vector3(x, y - 0.06 * s, z)))
			placed_variant.append(v)


## the nodes: one per (tile, variant, LOD)
func rebuild() -> void:
	for ch in get_children():
		ch.free()
	var t0 := Time.get_ticks_usec()
	var lib := KLPlantLib.variants(preset_name, world_seed, k_variants, lod_end.size())
	var t1 := Time.get_ticks_usec()
	place()
	var tiles := {}
	for i in range(placed.size()):
		var p := placed[i].origin
		var tk := Vector2i(floori(p.x / tile_m), floori(p.z / tile_m))
		if not tiles.has(tk):
			tiles[tk] = []
		(tiles[tk] as Array).append(i)
	var nodes := 0
	for tk_v: Variant in tiles.keys():
		var tk: Vector2i = tk_v
		var ids: Array = tiles[tk]
		var by_v := {}
		for i_v: Variant in ids:
			var v := placed_variant[int(i_v)]
			if not by_v.has(v):
				by_v[v] = []
			(by_v[v] as Array).append(int(i_v))
		var tile := Node3D.new()
		tile.name = "LPTile_%d_%d" % [tk.x, tk.y]
		# the tile stands at its plants' mean height, so a visibility range is measured from them and not from y = 0
		var ty := 0.0
		for i_v: Variant in ids:
			ty += placed[int(i_v)].origin.y
		ty /= float(ids.size())
		var tc := Vector3((float(tk.x) + 0.5) * tile_m, ty, (float(tk.y) + 0.5) * tile_m)
		tile.position = tc
		add_child(tile)
		for v_v: Variant in by_v.keys():
			var v := int(v_v)
			var vd: Dictionary = lib[v]
			var ms: Array = vd["meshes"]
			var fms: Array = vd.get("fruit_meshes", [])
			var lst: Array = by_v[v_v]
			for li in range(ms.size()):
				var mmi := MultiMeshInstance3D.new()
				mmi.name = "V%d_L%d" % [v, li]
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = ms[li]
				mm.instance_count = lst.size()
				var ymin := INF
				var ymax := -INF
				for q in range(lst.size()):
					var xf := placed[int(lst[q])]
					xf.origin -= tc
					ymin = minf(ymin, xf.origin.y)
					ymax = maxf(ymax, xf.origin.y)
					mm.set_instance_transform(q, xf)
				mmi.multimesh = mm
				mmi.material_override = vd["material"]
				var h := float(vd["height"]) * scale_rng.y + 1.0
				var box := AABB(Vector3(-tile_m * 0.5 - 2.0, ymin - 1.0, -tile_m * 0.5 - 2.0), Vector3(tile_m + 4.0, ymax - ymin + h + 2.0, tile_m + 4.0))
				mmi.custom_aabb = box
				mmi.visibility_range_begin = 0.0 if li == 0 else float(lod_end[li - 1])
				mmi.visibility_range_end = float(lod_end[li])
				mmi.visibility_range_begin_margin = 0.0 if li == 0 else lod_fade
				mmi.visibility_range_end_margin = lod_fade
				mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
				mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if li == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				tile.add_child(mmi)
				nodes += 1
				# Hero (li == 0) and Mid (li == 1) fruit tiers match KLPLANT's LOD switch; Far (li >= 2) draws no fruit mesh
				if li < 2 and li < fms.size() and (fms[li] as ArrayMesh).get_surface_count() > 0:
					var fmmi := MultiMeshInstance3D.new()
					fmmi.name = "V%d_FL%d" % [v, li]
					var fmm := MultiMesh.new()
					fmm.transform_format = MultiMesh.TRANSFORM_3D
					fmm.mesh = fms[li]
					fmm.instance_count = lst.size()
					for q in range(lst.size()):
						var xf2 := placed[int(lst[q])]
						xf2.origin -= tc
						fmm.set_instance_transform(q, xf2)
					fmmi.multimesh = fmm
					fmmi.material_override = vd.get("fruit_material" if li == 0 else "fruit_mid_material")
					fmmi.custom_aabb = box
					fmmi.visibility_range_begin = mmi.visibility_range_begin
					fmmi.visibility_range_end = mmi.visibility_range_end
					fmmi.visibility_range_begin_margin = mmi.visibility_range_begin_margin
					fmmi.visibility_range_end_margin = mmi.visibility_range_end_margin
					fmmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
					fmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					tile.add_child(fmmi)
					nodes += 1
	stats = {"plants": placed.size(), "tiles": tiles.size(), "nodes": nodes,
		"bake_ms": float(t1 - t0) / 1000.0, "place_ms": float(Time.get_ticks_usec() - t1) / 1000.0}

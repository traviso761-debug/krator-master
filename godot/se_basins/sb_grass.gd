extends "res://krator/biome_testbed_grass.gd"
## THE SE BASINS' 3D GRASS (PLAN issue 8): the shared sward (krator/biome_testbed_grass.gd, as Greater Xanadu's meadow) over
## se_basins/sb_sampler.gd. One thing differs: the bulk build knows two palettes, the lush valley's and the sedge's, whose
## tips are green whatever the root. A blade on a straw root (redder than green) takes the shader's steppe palette here


## the grass's materials take the ranges' shade, as the ground under them does
func shade_by_ranges() -> void:
	for m: ShaderMaterial in [_near_mat, _mid_mat, _far_mat, _plume_mat, _fill_mat]:
		if m != null and m.shader == GRASS_SHADER:
			m.set_shader_parameter("range_shade", 1.0)


func _cell_job(k: Vector3i, g: int, smp: RefCounted, ctx: Dictionary) -> void:
	var t0 := Time.get_ticks_usec()
	var cell := _build_cell(smp, ctx, k.x, k.y, k.z)
	if k.x < 4 and smp.get("lie") == null:      # (by the biomes' rules a blade has its own colour already)
		_dry_tips(cell)
	_sub_sort(cell, k.x, k.y, k.z)
	var us := Time.get_ticks_usec() - t0
	_mutex.lock()
	_done.append([k, g, cell, us])
	_mutex.unlock()


## INSTANCE_CUSTOM.a is eco * 4 + phase (shaders/grass_sward.gdshader): 2 is the steppe's tussock
static func _dry_tips(cell: Dictionary) -> void:
	for o: String in cell.keys():
		var buf: PackedFloat32Array = cell[o]
		for q in range(0, buf.size(), 16):
			if buf[q + 12] > buf[q + 13]:
				buf[q + 15] = 8.0 + fmod(buf[q + 15], 4.0)
		cell[o] = buf

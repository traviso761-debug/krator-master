class_name KratorHorizonMarch
extends Node
## The ranges' shadows past the sun's shadow map (SHADER-PARITY.md row 3; the HTML pages' KHORIZON.shade,
## core/terrain/host/45-core-horizon-shade.js). The sun's shadow map ends a few hundred metres out (look.gd), so at a low sun
## a mountain's shadow stopped there and the far slopes behind a ridge stayed lit. The HTML baked eight horizon angles a
## texel; Godot-native here, with nothing baked: the region's 128 m height layer (eh_region_ground.gd wide_h) goes up as
## one texture, and lib/klight's klight_horizon marches it from each point toward the sun's azimuth (22 steps, 256 m to
## 46 km), so the shadow follows the sun at any hour. The texture's box is kept in the local frame across a rebase.
##   var hz := KratorHorizonMarch.new(); add_child(hz); hz.setup(region)   # after region.load_data()
## Globals (project.godot): k_hz_h, k_hz_box (x0, z0 local, 1 / cell, 1 on), k_hz_on.

const MAX_SIDE := 2048        # a bigger layer (the undrawn sphere's 6251 x 5313) is taken every k-th sample

var region: Object = null
var stats := {}
var _x0 := 0.0                # the texture's first texel centre, region metres
var _z0 := 0.0
var _cell := 128.0
var _off := Vector2.ZERO      # region = scene + off
var _last_o := Vector2(INF, INF)
var _tex: ImageTexture = null
var _task := -1
var _img: Image = null


func setup(p_region: Object) -> void:
	region = p_region
	var wide: PackedByteArray = region.get("wide_h")
	var nx := int(region.get("w_nx"))
	var nz := int(region.get("w_nz"))
	if wide.size() != nx * nz * 2 or nx < 2:
		stats["error"] = "no wide layer"
		return
	var off_v: Variant = region.get("off")
	_off = off_v if off_v is Vector2 else Vector2.ZERO
	_x0 = float(region.get("w_x0"))
	_z0 = float(region.get("w_z0"))
	var step := maxi(1, ceili(float(maxi(nx, nz)) / float(MAX_SIDE)))
	_cell = float(region.get("w_cell")) * step
	var lo := float(region.get("w_lo"))
	var k := float(region.get("w_k"))
	_task = WorkerThreadPool.add_task(_build.bind(wide, nx, nz, step, lo, k))


func _build(wide: PackedByteArray, nx: int, nz: int, step: int, lo: float, k: float) -> void:
	var t0 := Time.get_ticks_msec()
	var mx := (nx - 1) / step + 1
	var mz := (nz - 1) / step + 1
	var f := PackedFloat32Array()
	f.resize(mx * mz)
	var o := 0
	for j in mz:
		var row := j * step * nx
		for i in mx:
			f[o] = lo + float(wide.decode_u16((row + i * step) * 2)) * k
			o += 1
	var img := Image.create_from_data(mx, mz, false, Image.FORMAT_RF, f.to_byte_array())
	img.convert(Image.FORMAT_RH)
	_img = img
	stats["size"] = [mx, mz]
	stats["cell"] = _cell
	stats["build_ms"] = Time.get_ticks_msec() - t0


func _process(_dt: float) -> void:
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		if _img == null:
			return
		_tex = ImageTexture.create_from_image(_img)
		_img = null
		RenderingServer.global_shader_parameter_set("k_hz_h", _tex)
		RenderingServer.global_shader_parameter_set("k_hz_on", 0.0 if OS.get_cmdline_user_args().has("--no-horizon") else 1.0)
	if _tex == null or region == null:
		return
	var org: Vector2 = region.get("origin")
	if org == _last_o:
		return
	_last_o = org
	# local = scene - origin = region - off - origin
	RenderingServer.global_shader_parameter_set("k_hz_box",
		Vector4(_x0 - _off.x - org.x, _z0 - _off.y - org.y, 1.0 / _cell, 1.0))


## what is left of the sun at a point of the scene frame, as lib/klight_horizon works it out on the card (for a worker or a test; `to`: the way to the sun)
func shade_at(p: Vector3, to: Vector3) -> float:
	var hl := Vector2(to.x, to.z).length()
	if region == null or to.y <= 0.0 or hl < 1e-4:
		return 1.0
	var sun_tan := to.y / hl
	if sun_tan > 1.2:
		return 1.0
	var best := -1.0
	var d := 256.0
	for i in 22:
		best = maxf(best, (float(region.call("_wide_flat", p.x + _off.x + to.x / hl * d, p.z + _off.y + to.z / hl * d)) - p.y) / d)
		d *= 1.28
	var soft := 0.027 * (1.0 + minf(sun_tan * sun_tan, 4.0))
	return smoothstep(best - soft, best + soft, sun_tan)


func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
	RenderingServer.global_shader_parameter_set("k_hz_on", 0.0)

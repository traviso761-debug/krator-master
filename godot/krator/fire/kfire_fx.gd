class_name KFireFX
extends Node3D
## A wildfire on an imported world, and the land's burn-regrowth cycle after it (krator/fire/BURN-CYCLE.md; the page's
## biomes/crater-drylands 52-biome-craterdry-fire.js and 89-host-fire.js). The fire model is core/biome's KFIRE, whose
## GDScript twin (tests/fire/kfire.gd, vendored from core/biome/kfire.gd) matches the page bit for bit: a fire spreads
## through the fuel the burn history left, under the wind, and gives every 20 m cell an arrival time.
##
## What it draws (all from one map, lib/fire.gdshaderinc's globals, so nothing is rebuilt):
##   the ground, the leaves and the wood   the flame line, char, embers; leaves below the flame height burning away,
##                                         crowns above it scorched; then the cycle by years: char, bloom, regrowth
##   the air                               flame tongues along the active front, smoke columns leaning downwind, a light
## What it does: the fire is a core/hazard record (kind fire, KFIRE.run from its front) in the world's KHazardSet, so a
## walker in it burns (KHazardExposure: the burning status) and a side's paths go round it once it is seen; every cell it
## finishes burning is aged 0 again, so a fresh burn carries no new fire until it has grown back (KFIRE.fuelK).
##
##   var fx := KFireFX.new(); add_child(fx)
##   fx.setup(rec, height, hazards)     rec: the export's fire record (godot/tools/craterdry_fire_export.js: front, history)
##   fx.light_front(rec)                the page's own preset fire, as it ran there;  fx.light(x, z) one lit here
##   fx.step(dt)                        speed: the fire's seconds a real second; years_per_s: the cycle's
##   fx.state(x, z)                     {fire: unburnt | burning | smouldering | burnt, age (years since burnt, -1), stages}

const KFire := preload("res://tests/fire/kfire.gd")
const BURN_S := 30.0              # a cell burns (KFire.Run.state)
const SMOULDER_S := 400.0         # and smoulders, then it is burnt: its year is set and its cycle starts
const NONE_YEAR := -100000.0
const MAX_FLAMES := 3600
const MAX_SMOKE := 900

var hist: KFire.History = null    # the fuel: the export's mosaic over the tile, aged on the world's clock
var height: Callable = Callable()
var hazards: KHazardSet = null
var N := 0
var cs := 20.0
var x0 := 0.0
var z0 := 0.0
var flame_h := 12.0
var wind := Vector2(-0.56, -0.83)
var burn_year := PackedFloat32Array()   # per cell: the world year it last burnt (the export's ages carried forward)
var live_year := PackedFloat32Array()   # per cell: the year THIS session's fire finished it (NONE_YEAR: not burnt here)
var arrive := PackedFloat32Array()      # the live fire's arrival (s), INF where it never comes
var ground := PackedFloat32Array()      # the cells' ground heights
var order := PackedInt32Array()         # the live fire's cells, by arrival
var t := 0.0                             # the fire's clock (s since ignition)
var year := 0.0                          # the world's clock (years)
var speed := 1.0
var years_per_s := 0.0
var on := false
var rec_id := ""
var _img: Image = null
var _tex: ImageTexture = null
var _dirty := false
var _acc := 0.0
var _done := 0                           # cells of `order` whose smoulder is over (their year is set)
var _flames: MultiMeshInstance3D = null
var _smoke: MultiMeshInstance3D = null
var _light: OmniLight3D = null


## the fuel and the map from the export's record; height(x, z) the world's ground
func setup(rec: Dictionary, p_height: Callable, hz: KHazardSet = null) -> KFireFX:
	height = p_height
	hazards = hz
	var Hs: Dictionary = rec["history"]
	var fr: Dictionary = rec.get("front", {})
	flame_h = float(fr.get("flameH", 12.0))
	var w: Array = (rec["hazard"] as Dictionary).get("fire", {}).get("wind", [-0.56, -0.83])
	wind = Vector2(float(w[0]), float(w[1]))
	cs = float(Hs["cs"])
	x0 = float(Hs["x0"])
	z0 = float(Hs["z0"])
	var ni := int(Hs["ni"])
	var nj := int(Hs["nj"])
	N = maxi(ni, nj)
	hist = KFire.History.new()
	hist.cs = cs
	hist.N = N
	hist.x0 = x0
	hist.z0 = z0
	hist.R = N * cs * 0.5
	hist.wind = [wind.x, wind.y]
	var NN := N * N
	hist.H.resize(NN)
	hist.base.resize(NN)
	hist.last.resize(NN)
	hist.front.resize(NN)
	burn_year.resize(NN)
	live_year.resize(NN)
	arrive.resize(NN)
	ground.resize(NN)
	hist.id.resize(NN)
	var never := float(Hs.get("never", 60.0))
	# (with no ground given: the front's own cell heights where it has them, else the record's height)
	var fh := {}
	if not height.is_valid() and fr.get("H") is Array:
		var fN := int(fr["N"])
		for n in (fr["cells"] as Array).size():
			var c := int(fr["cells"][n])
			fh[Vector2i(floori((float(fr["x0"]) + (c % fN) * float(fr["cs"]) - x0) / cs + 0.5), floori((float(fr["z0"]) + (c / fN) * float(fr["cs"]) - z0) / cs + 0.5))] = float(fr["H"][n])
	var y_rec := float(rec["at"][1]) if rec.get("at") is Array else 0.0
	# (the record's band is the whole relief of the tile: a burning cell is in it whatever its ground's height)
	var lo_y := INF
	var hi_y := -INF
	if fr.get("H") is Array:
		for v: Variant in fr["H"]:
			lo_y = minf(lo_y, float(v))
			hi_y = maxf(hi_y, float(v))
	if lo_y < INF:
		var shp: Dictionary = (rec["hazard"] as Dictionary)["shape"]
		shp["y0"] = lo_y - y_rec - 2.0
		shp["h"] = hi_y - y_rec + 14.0 - float(shp["y0"])
		shp.erase("y1")
		rec.erase("_shape")
	for j in N:
		for i in N:
			var k := j * N + i
			var inside := i < ni and j < nj
			var a := float(Hs["age"][j * ni + i]) if inside else never
			hist.base[k] = float(Hs["base"][j * ni + i]) if inside else 0.0
			hist.last[k] = a
			hist.front[k] = -1.0
			hist.id[k] = -1
			burn_year[k] = year - a
			live_year[k] = NONE_YEAR
			arrive[k] = INF
			var gy := float(height.call(x0 + i * cs, z0 + j * cs)) if height.is_valid() else float(fh.get(Vector2i(i, j), y_rec))
			hist.H[k] = gy
			ground[k] = gy
	_img = Image.create(N, N, false, Image.FORMAT_RGBAF)
	_tex = ImageTexture.create_from_image(_img)
	_redraw()
	_make_pools()
	RenderingServer.global_shader_parameter_set("fire_map", _tex)
	RenderingServer.global_shader_parameter_set("fire_grid", Vector4(x0, z0, cs, N))
	RenderingServer.global_shader_parameter_set("fire_flame_h", flame_h)
	return self


## the page's own fire as it ran there: the record's front (its cells and their arrival times)
func light_front(rec: Dictionary) -> void:
	var fr: Dictionary = rec["front"]
	var fN := int(fr["N"])
	var fx0 := float(fr["x0"])
	var fz0 := float(fr["z0"])
	var fcs := float(fr["cs"])
	_reset_live()
	var cells: Array = fr["cells"]
	var arr: Array = fr["arrive"]
	var pairs: Array = []
	for n in cells.size():
		var c := int(cells[n])
		var i := c % fN
		var j := c / fN
		var x := fx0 + i * fcs
		var z := fz0 + j * fcs
		var k := _cell_of(x, z)
		if k < 0:
			continue
		arrive[k] = float(arr[n])
		pairs.append([float(arr[n]), k])
	_take_order(pairs)
	rec_id = String(rec["id"])
	if hazards != null and not hazards.by_id.has(rec_id):
		var r1: Dictionary = rec.duplicate(true)
		r1["look"] = false                 # (drawn here, cell by cell: not KHazardLook's box)
		hazards.add(r1)
	elif hazards != null:
		(hazards.by_id[rec_id] as Dictionary)["look"] = false   # (the imported record: before its first step)
	_start()


## a fire lit here and now, through the fuel as it stands this year (a fresh burn will not carry it)
func light(x: float, z: float, max_t: float = 2400.0) -> bool:
	for k in N * N:
		hist.last[k] = maxf(0.0, year - burn_year[k])
	var r: KFire.Run = KFire.run(hist, {"x": x, "z": z, "wind": [wind.x, wind.y], "maxT": max_t})
	if not r.ok:
		return false
	_reset_live()
	var pairs: Array = []
	for c in r.order:
		arrive[c] = r.arrive[c]
		pairs.append([r.arrive[c], c])
	_take_order(pairs)
	# its hazard record: the front as the export writes one, so KHazard's KFIRE.run reads it the same way
	if hazards != null:
		if rec_id != "" and hazards.by_id.has(rec_id):
			hazards.remove(rec_id)
		rec_id = "fire:%d:%d" % [int(x), int(z)]
		var cells: Array = []
		var arr: Array = []
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for c in order:
			cells.append(c)
			arr.append(arrive[c])
			var p := Vector2(x0 + (c % N) * cs, z0 + (c / N) * cs)
			lo = lo.min(p)
			hi = hi.max(p)
		var mid := (lo + hi) * 0.5
		var at := Vector3(mid.x, float(height.call(mid.x, mid.y)) if height.is_valid() else 0.0, mid.y)
		var r2 := KHazard.record(rec_id, at, {"kind": "fire", "stateFn": "KFIRE.run", "fire": {"lit": 0.0, "burn": BURN_S, "smoulder": SMOULDER_S, "smoulderK": 0.3},
			"shape": {"type": "box", "w": hi.x - lo.x + cs, "d": hi.y - lo.y + cs, "h": 400.0, "y0": -200.0}})
		r2["front"] = {"N": N, "cs": cs, "x0": x0, "z0": z0, "cells": cells, "arrive": arr}
		r2["look"] = false
		hazards.add(r2)
	_start()
	return true


func _reset_live() -> void:
	for k in N * N:
		arrive[k] = INF
	order = PackedInt32Array()
	_done = 0


func _take_order(pairs: Array) -> void:
	pairs.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	order = PackedInt32Array()
	for p: Array in pairs:
		order.append(int(p[1]))


func _start() -> void:
	t = 0.0
	on = true
	_redraw()
	RenderingServer.global_shader_parameter_set("fire_on", 1.0)


func _cell_of(x: float, z: float) -> int:
	var i := floori((x - x0) / cs + 0.5)
	var j := floori((z - z0) / cs + 0.5)
	if i < 0 or j < 0 or i >= N or j >= N:
		return -1
	return j * N + i


## the map: R the live fire's arrival, G the ground, B the year THIS fire finished the cell
func _redraw() -> void:
	for j in N:
		for i in N:
			var k := j * N + i
			_img.set_pixel(i, j, Color(arrive[k] if arrive[k] < INF else 60000.0, ground[k], live_year[k], 1.0))
	_tex.update(_img)
	_dirty = false


## how a point stands: the live fire, and the cycle (years since it burnt, here or in the history)
func state(x: float, z: float) -> Dictionary:
	var k := _cell_of(x, z)
	if k < 0:
		return {"fire": "unburnt", "age": -1.0, "stages": {}}
	var f := "unburnt"
	if arrive[k] < INF and t >= arrive[k]:
		f = "burning" if t < arrive[k] + BURN_S else ("smouldering" if t < arrive[k] + BURN_S + SMOULDER_S else "burnt")
	var age := year - burn_year[k]
	return {"fire": f, "age": age, "stages": KFire.stages(age), "fuel": hist.base[k] * KFire.fuel_k(age), "live": live_year[k] > NONE_YEAR}


func step(dt: float) -> void:
	year += dt * years_per_s
	RenderingServer.global_shader_parameter_set("fire_year", year)
	if not on:
		return
	t += dt * speed
	RenderingServer.global_shader_parameter_set("fire_t", t)
	if hazards != null:
		hazards.t = t
	# cells whose smoulder is over: burnt this year, their cycle starts, their fuel spent
	while _done < order.size() and t > arrive[order[_done]] + BURN_S + SMOULDER_S:
		var k := order[_done]
		live_year[k] = year
		burn_year[k] = year
		_done += 1
		_dirty = true
	_acc += dt
	if _acc > 0.25:
		_acc = 0.0
		if _dirty:
			_redraw()
		_refresh_pools()
	_animate_pools(dt)


# ---- the air: flame tongues and smoke over the active cells ------------------------------------------------------------

func _make_pools() -> void:
	# kind 4, mixed: three hard-edged licks a quad (puff.gdshaderinc); the soft additive tongue (kind 0) read as a pale column
	_flames = _pool(MAX_FLAMES, 4, Vector2(4.5, 8.0), [KCombatFx.FLAME[0], KCombatFx.FLAME[1], KCombatFx.FLAME[2]], true)
	_smoke = _pool(MAX_SMOKE, 1, Vector2(16.0, 16.0), [Color(0.3, 0.28, 0.26), Color(0.32, 0.3, 0.28, 0.5), Color(0.55, 0.53, 0.5)], true)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.55, 0.2)
	_light.omni_range = 120.0
	_light.light_energy = 0.0
	add_child(_light)


func _pool(n: int, kind: int, size: Vector2, c: Array, mixb: bool) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var q := QuadMesh.new()
	q.size = size
	q.center_offset = Vector3(0.0, size.y * 0.5, 0.0)
	var m := ShaderMaterial.new()
	m.shader = KCombatFx.PUFF_MIX if mixb else KCombatFx.PUFF_ADD
	m.set_shader_parameter("kind", kind)
	m.set_shader_parameter("c_birth", c[0])
	m.set_shader_parameter("c_mid", c[1])
	m.set_shader_parameter("c_death", c[2])
	m.set_shader_parameter("energy", 1.2 if kind == 0 or kind == 4 else 1.0)
	q.material = m
	mm.mesh = q
	mm.instance_count = n
	mm.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 4000.0
	add_child(mi)
	return mi


static func _h(k: int, s: int) -> float:
	var v := (k * 73856093) ^ (s * 19349663) ^ 0x2545F491
	v = ((v ^ (v >> 13)) * 1274126177) & 0x7fffffff
	return float((v ^ (v >> 16)) & 0xffff) / 65535.0


const WALL_N := 7                 # tongues across a cell in the front's wall
const RESID_S := BURN_S * 1.6     # the last residual flame of a cell is out by then

# [cell, tongue, 0 wall | 1 residual, spread x, spread z, cross s] chosen at the last refresh
var _flame_cells: Array = []
var _smoke_cells: Array = []


## the way the fire crosses cell c (unit, along rising arrival) and the seconds it takes: from its neighbours' arrivals
func _spread(c: int) -> Array:
	var ix := c % N
	var iz := c / N
	var a := arrive[c]
	var g := Vector2.ZERO
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var jx := ix + d.x
		var jz := iz + d.y
		if jx < 0 or jz < 0 or jx >= N or jz >= N:
			continue
		var b := arrive[jz * N + jx]
		if b > 1.0e8 or b < -1.0e8:
			continue
		g += Vector2(d.x, d.y) * clampf(b - a, -600.0, 600.0)
	if g.length() < 0.001:
		return [Vector2(1.0, 0.0), 12.0]
	# g sums two one-sided differences an axis: about 2 x (s a cell) along the spread
	return [g.normalized(), clampf(g.length() * 0.5, 4.0, 60.0)]


## which cells burn now and how: the wall where the fire has just come (a line of tongues across the cell, moving with
## it), a few residual tongues behind it (0 to 4 a cell, scattered, each out at its own time); smoke the last seven minutes
func _refresh_pools() -> void:
	_flame_cells = []
	_smoke_cells = []
	var cx := 0.0
	var cz := 0.0
	var n := 0
	for c in order:
		var tt := t - arrive[c]
		if tt < -1.0:
			break
		if tt <= RESID_S:
			var sp := _spread(c)
			var cross: float = sp[1]
			if tt <= cross:
				for g in WALL_N:
					if _flame_cells.size() < MAX_FLAMES:
						_flame_cells.append([c, g, 0, sp[0].x, sp[0].y, cross])
				cx += x0 + (c % N) * cs
				cz += z0 + (c / N) * cs
				n += 1
			var k := mini(int(floor(pow(_h(c, 5), 1.4) * 5.0)), 4)
			for g in k:
				if tt <= cross + (RESID_S - cross) * _h(c, 51 + g) and _flame_cells.size() < MAX_FLAMES:
					_flame_cells.append([c, g, 1, sp[0].x, sp[0].y, cross])
		if tt > 8.0 and tt <= 420.0 and _h(c, 3) < 0.3 and _smoke_cells.size() < MAX_SMOKE / 3:
			_smoke_cells.append(c)
	if n > 0:
		_light.position = Vector3(cx / n, float(height.call(cx / n, cz / n)) + 22.0 if height.is_valid() else 22.0, cz / n)
	_light.light_energy = clampf(0.4 + float(n) / 60.0, 0.0, 6.0) if n > 0 else 0.0


func _animate_pools(_dt: float) -> void:
	var fm := _flames.multimesh
	var i := 0
	var fh := flame_h / 12.0
	for e: Array in _flame_cells:
		var c := int(e[0])
		var g := int(e[1])
		var dir := Vector2(float(e[3]), float(e[4]))
		var cross := float(e[5])
		var tt := t - arrive[c]
		var ctr := Vector2(x0 + (c % N) * cs, z0 + (c / N) * cs)
		var p := ctr
		var sx := 1.0
		var sy := 1.0
		if int(e[2]) == 0:
			# the wall: a line across the spread, crossing the cell as the fire does; wide tongues that overlap
			var along := (-0.5 + clampf(tt / cross, 0.0, 1.0)) * cs + (_h(c, 13 + g) - 0.5) * 2.5
			var across := (-0.6 + 1.2 * (float(g) + 0.5) / float(WALL_N) + (_h(c, 19 + g) - 0.5) * 0.08) * cs
			p = ctr + dir * along + Vector2(-dir.y, dir.x) * across
			var rise := clampf((tt + 1.0) / 2.5, 0.0, 1.0) * (1.0 - 0.35 * smoothstep(cross * 0.7, cross, tt))
			sy = (1.0 + 0.6 * _h(c, 23 + g)) * rise * fh
			sx = sy * (1.4 + 0.5 * _h(c, 27 + g))
		else:
			# a residual tongue: clustered round a spot of the cell or loose in it, small to large, out at its own time
			var spot := ctr + (Vector2(_h(c, 61), _h(c, 62)) - Vector2(0.5, 0.5)) * cs * 0.7
			var loose := _h(c, 63 + g) < 0.4
			var off := (Vector2(_h(c, 11 + g), _h(c, 17 + g)) - Vector2(0.5, 0.5)) * cs * (1.0 if loose else 0.35)
			p = (ctr if loose else spot) + off
			var die := cross + (RESID_S - cross) * _h(c, 51 + g)
			var r := _h(c, 23 + g)
			sy = (0.2 + 1.0 * r * r) * (1.0 - smoothstep(die - 6.0, die, tt)) * fh
			sx = sy * (0.7 + 0.7 * _h(c, 27 + g))
		var gy := float(height.call(p.x, p.y)) if height.is_valid() else ground[c]
		# (each quad sunk by its own share of its height: the feet of neighbouring quads never line up)
		fm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(sx, sy, sx)), Vector3(p.x, gy - 0.3 - sy * 8.0 * 0.12 * _h(c, 37 + g), p.y)))
		fm.set_instance_custom_data(i, Color(0.0, fposmod(Time.get_ticks_msec() * 0.0011 + _h(c, 29 + g), 1.0), _h(c, 31 + g + 7 * int(e[2])), 1.0 if int(e[2]) == 0 else 0.0))
		i += 1
	fm.visible_instance_count = i
	var sm := _smoke.multimesh
	var j := 0
	var drift := Vector3(wind.x, 0.0, wind.y)
	for c: int in _smoke_cells:
		var tt := t - arrive[c]
		var strength := 1.0 - smoothstep(60.0, 420.0, tt)
		for g in 3:
			var life := fposmod(Time.get_ticks_msec() * 0.00012 + float(g) / 3.0 + _h(c, 41), 1.0)
			var base := Vector3(x0 + (c % N) * cs, ground[c], z0 + (c / N) * cs)
			var p := base + Vector3(0.0, 6.0 + life * 70.0, 0.0) + drift * life * 45.0
			var s := (0.7 + 1.6 * life) * (0.5 + 0.5 * strength)
			sm.set_instance_transform(j, Transform3D(Basis().scaled(Vector3(s, s, s)), p))
			sm.set_instance_custom_data(j, Color(0.0, life, _h(c, 43 + g), 0.0))
			j += 1
	sm.visible_instance_count = j


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("fire_on", 0.0)

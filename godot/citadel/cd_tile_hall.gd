extends RefCounted
## THE HALL OF TILES (2026-12-28), where people wait who have come to sell something. Its walls are stars and vines of glaze, over it is a dome of night. On its floor lies a garden carpet, as
## the plain knots them: a garden seen from above, whose trees and beasts lie on their sides along the water. The water had been knotted too, in blue wool; and a Sultan said of it that
## it did not look wet. It has been taken out since, and a stream put in.
## It comes down a slab cut in scales, runs from under the basin, takes two bends and a half each way, as a river does in a plain, and goes out under the threshold into the garden.
## Whoever sells sits on the red land, and whoever buys on the blue one, and their tea comes by water. What nobody takes goes out under the door. After dark it is lamps.
## The picture and the stream's line: tools/make_garden_carpet.py (data/art/rg_garden.png, data/garden.json). Axes: the zone's.

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const X0 := -16.8
const X1 := -1.8
const Z0 := -8.8
const Z1 := 5.0
const WOOL := 0.014         # the carpet's face
const LIP := 0.024          # the stone banks'
const LEVEL := -0.034       # the water's
const BED := -0.180
const DROP := 0.90          # so far before the threshold it begins to fall
const OUT := -0.300         # ... to here
const SPEED := 0.105        # metres a second
const BOWLS := 26
const STONE := "step.w"
const WAYS := [Vector4(-9.3, -8.8, -10.6, 5.0), Vector4(-16.8, -2.7, -10.0, -2.6), Vector4(-1.9, 3.5, -10.2, 2.6), Vector4(-16.6, -1.2, -11.0, 3.8), Vector4(-9.3, -8.4, -16.2, -3.2)]      # from door to door
static var _data := {}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func v3(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string("res://citadel/data/garden.json"))
	return _data


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "waiting.tile")
	var S := _line()
	_floor(z, k, S)
	_walls(z, k, r)
	_source(z, k, r)
	_bowls(z, k, S)
	_places(z, k, r)
	# light: the drum's blue glass, and day by the loggia's door
	z.area(v3(-9.3, 11.4, -1.9), Vector3.DOWN, 7.0, 7.0, Color(0.82, 0.93, 1.0), 0.58, 15.0, {"role": "day", "gi": 1.1, "fog": 0.3, "spec": 0.0})
	Sets.hung(z, r, "wheel", 0.0, 0.0, 13.5, 8.9, 1.9, 11.0, {"r": 1.5, "n": 24, "shadow": false, "wheel": true})
	for q: Array in [[0, -4.6], [0, 4.6], [2, -4.6], [2, 4.6]]:
		Sets.arm(z, r, q[0], q[1], 2.10, 0.7, 5.0, {"key": "brass"})
	z.probe(v3(-9.3, 5.0, -1.9), Vector3(15.2, 13.0, 14.0), {"box": true, "interior": true, "off": v3(0, -2.6, 2.0)})
	z.thing({"id": "waiting.salsabil", "p": v3(-2.4, 1.2, -2.0), "kind": "look"})
	z.thing({"id": "waiting.tiles", "p": v3(-9.3, 1.6, -8.5), "kind": "look"})
	z.thing({"id": "waiting.carpet", "p": v3(-11.6, WOOL, 3.4), "kind": "look", "reach": 2.6})


# ------------------------------------------------------------------ the stream
## [[the middle (x, z), half its breadth, how far it has come]...], a little further than the room at both ends
static func _line() -> Array:
	var out: Array = []
	var J: Array = data()["line"]
	out.append([v2(-2.30, float(J[0][1])), float(J[0][2]), -0.6])
	var gone := 0.0
	for j in J.size():
		var p := v2(J[j][0], J[j][1])
		if j > 0:
			gone += p.distance_to(out[-1][0])
		out.append([p, float(J[j][2]), gone])
	out.append([v2(-16.90, float(J[-1][1])), float(J[-1][2]), gone + 0.1])
	return out


static func _across(S: Array, j: int) -> Vector2:
	var t: Vector2 = ((S[mini(j + 1, S.size() - 1)][0] as Vector2) - (S[maxi(j - 1, 0)][0] as Vector2)).normalized()
	return v2(-t.y, t.x)


static func _level(gone: float, whole: float) -> float:
	var t := clampf((gone - (whole - DROP)) / (DROP * 0.62), 0.0, 1.0)
	return lerpf(LEVEL, OUT, t * t * (3.0 - 2.0 * t))


static func _floor(z: Node3D, k: Cd, S: Array) -> void:
	var kerb: float = data()["kerb"]
	var whole: float = S[-2][2]
	# the two lands
	var gap := PackedVector2Array()
	for s: float in [1.0, -1.0]:
		var side := PackedVector2Array()
		for j in S.size():
			side.append((S[j][0] as Vector2) + _across(S, j) * s * (float(S[j][1]) + kerb - 0.004))
		if s < 0.0:
			side.reverse()
		gap.append_array(side)
	gap[0].x = -1.7
	gap[gap.size() - 1].x = -1.7
	for q: PackedVector2Array in Geometry2D.clip_polygons(Cd.rect2(X0, Z0, X1, Z1), gap):
		if absf(Cd.area2(q)) > 0.02:
			k.flat("wool", q, WOOL, true)
	var m: ShaderMaterial = z.mats.mat("wool")
	m.set_shader_parameter("way", WAYS)
	m.set_shader_parameter("ways", WAYS.size())
	k.sol_floor(Rooms.rec(z, "waiting.tile")["poly"], 0.0)
	# its banks
	for s: float in [1.0, -1.0]:
		var top: Array = []
		var side: Array = []
		for j in S.size():
			var p: Vector2 = S[j][0]
			var n := _across(S, j) * s
			var h: float = S[j][1]
			var row := PackedVector3Array()
			for q: Array in [[0.0, LIP - 0.014], [0.004, LIP - 0.004], [0.013, LIP], [kerb - 0.013, LIP], [kerb - 0.004, LIP - 0.004], [kerb, WOOL - 0.006]]:
				var e := p + n * (h + float(q[0]))
				row.append(v3(e.x, q[1], e.y))
			top.append(row)
			var e := p + n * h
			side.append(PackedVector3Array([v3(e.x, LIP - 0.014, e.y), v3(e.x, minf(BED, _level(S[j][2], whole) - 0.06), e.y)]))
		_sheet(k, STONE, top, Vector3.UP)
		k.sheet("gz.tq", side, false, _sign(side, _across(S, 1) * -s))
	# the water: across it u, down it v
	var rows: Array = []
	for j in S.size():
		var p: Vector2 = S[j][0]
		var n := _across(S, j) * (float(S[j][1]) + 0.004)
		var y := _level(S[j][2], whole)
		rows.append(PackedVector3Array([v3(p.x - n.x, y, p.y - n.y), v3(p.x, y, p.y), v3(p.x + n.x, y, p.y + n.y)]))
	var b := k.buf("wa.tea")
	var from := b.v.size()
	_sheet(k, "wa.tea", rows, Vector3.UP)
	for j in S.size():
		for i in 3:
			b.u[from + j * 3 + i] = v2((i - 1) * float(S[j][1]), -float(S[j][2]))
	# where it goes out: under the threshold's stone, into the dark
	var e: Vector2 = S[-1][0]
	var w: float = float(S[-1][1]) + kerb
	k.quad("void", v3(X0 + 0.002, -0.42, e.y - w), v3(X0 + 0.002, -0.42, e.y + w), v3(X0 + 0.002, -0.045, e.y + w), v3(X0 + 0.002, -0.045, e.y - w), Vector3.RIGHT)
	k.bx(STONE, X0 - 0.10, -0.05, e.y - w - 0.16, X0 + 0.16, LIP + 0.002, e.y + w + 0.16, 0.008, "bw")


static func _sign(rows: Array, want: Vector2) -> float:
	var a: PackedVector3Array = rows[1]
	var c: PackedVector3Array = rows[2]
	return 1.0 if (a[1] - a[0]).cross(c[0] - a[0]).dot(v3(want.x, 0, want.y)) > 0.0 else -1.0


static func _sheet(k: Cd, key: String, rows: Array, want: Vector3) -> void:
	var a: PackedVector3Array = rows[1]
	var c: PackedVector3Array = rows[2]
	var i := a.size() / 2
	k.sheet(key, rows, false, 1.0 if (a[i] - a[i - 1]).cross(c[i - 1] - a[i - 1]).dot(want) > 0.0 else -1.0)


# ------------------------------------------------------------------ the walls
static func _walls(z: Node3D, k: Cd, r: Dictionary) -> void:
	var y := 8.0
	var st := {
		"bands": [[0.0, 0.16, "basp"], [0.16, 2.46, "zel.b"], [2.46, 2.56, STONE, 0.03], [2.56, 5.5, "kash"], [5.5, 5.58, STONE, 0.03], [5.58, 6.5, "ink.b"], [6.5, 6.58, STONE, 0.03], [6.58, 99.0, "bann"]],
		"frieze": {"ids": [["alph", "caverns", "sea", "miles"], ["rills", "momently", "girdled"], ["mazy", "fragments", "tumult", "waning"], ["shadow", "midway", "mingled"]], "y": 5.60, "h": 0.88, "key": "ink.b", "mark": "star"},
		"door": {"g": {"orders": [[0.09, -0.05, STONE], [0.26, 0.06, "haft"], [0.05, 0.05, STONE]], "rev": "zel.b"}, "secret": {"rev": "beam.k"}},
		"wall": [{"what": "niche", "w": 1.15, "h": 2.3, "y": 2.90, "head": "persian", "gap": 0.8, "orders": [[0.08, -0.03, STONE], [0.12, 0.04, "gz.nv"], [0.03, 0.04, "gilt"]], "niche": {"back": "gz.#571b1a", "hood": ["gz.wh", "gz.tq"], "edge": "gilt", "deep": 0.13, "tiers": 4, "cells": 5, "floor": STONE}}],
		"corn": {"honey": ["gz.#123b41", "gz.#182650", "gz.#123b41"], "edge": "gilt", "tiers": 3, "wide": 0.5, "hi": 0.34, "out": 0.22},
		"ceil": {"k": "dome", "r": 4.7, "soffit": "tl.nv", "keys": ["tl.nv"], "gores": 16, "lobe": 0.04, "ring": ["gz.#123b41", "gz.#182650"], "tiers": 4, "out": 0.20, "hi": 0.36, "drum": 1.5, "dkey": "gz.nv", "glass": "gl.river", "panes": 16, "h": 4.3, "rib": "gilt", "rw": 0.05, "eye": "gilt", "eye_r": 0.45}}
	var spring := {"x": -0.1, "y": 0.32, "w": 2.7, "h": 4.9, "head": "persian", "orders": [[0.09, -0.05, STONE], [0.32, 0.05, "haft"], [0.05, 0.06, STONE], [0.16, 0.04, "gz.nv"], [0.03, 0.05, "gilt"]],
		"niche": {"back": "zel.b", "hood": ["gz.wh", "gz.tq", "gz.wh"], "edge": "gilt", "deep": 0.30, "tiers": 6, "cells": 9, "floor": STONE}}
	r["walls"] = Rooms.walls(z, r, st, {"more": {1: [spring]}})
	# one to a niche, and no two alike
	Sets.niches(z, r, func(j: int, op: Dictionary) -> void:
		if float(op["w"]) < 2.0:
			k.put(vase(k, j % 6, ["gz.wh", "ja.b", "gz.#2f8f88", "gz.#a9bba2", "gz.nv", "ja.b"][(j * 5 + j / 6) % 6]), Transform3D(Basis(Vector3.UP, j * 1.3), v3(0, 0, -0.38))))
	var top := Rooms.cornice(k, r["poly"], y, st["corn"])
	Rooms.ceiling(z, r, top, y, st["ceil"])


## a vase as tall as a child: a bottle, one with high shoulders, a gourd, one for a druggist, one with a lid, a beaker
static func vase(k: Cd, kind: int, key: String) -> String:
	var nm := "vase_%d_%s" % [kind, key]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var F: Array = [
		[1.52, [[0.125, 0.0], [0.130, 0.02], [0.118, 0.05], [0.20, 0.13], [0.275, 0.25], [0.285, 0.33], [0.24, 0.43], [0.13, 0.52], [0.062, 0.60], [0.046, 0.72], [0.043, 0.86], [0.052, 0.94], [0.082, 1.0]]],
		[1.26, [[0.130, 0.0], [0.135, 0.02], [0.128, 0.10], [0.150, 0.28], [0.215, 0.50], [0.288, 0.70], [0.302, 0.79], [0.262, 0.88], [0.150, 0.935], [0.085, 0.955], [0.080, 0.975], [0.108, 1.0]]],
		[1.40, [[0.135, 0.0], [0.140, 0.02], [0.205, 0.10], [0.285, 0.23], [0.290, 0.33], [0.225, 0.45], [0.128, 0.535], [0.112, 0.565], [0.150, 0.625], [0.182, 0.70], [0.172, 0.77], [0.105, 0.85], [0.052, 0.905], [0.044, 0.95], [0.062, 1.0]]],
		[1.12, [[0.165, 0.0], [0.170, 0.02], [0.205, 0.09], [0.208, 0.14], [0.165, 0.26], [0.152, 0.48], [0.165, 0.70], [0.208, 0.82], [0.205, 0.88], [0.140, 0.935], [0.128, 0.96], [0.155, 1.0]]],
		[1.18, [[0.150, 0.0], [0.155, 0.02], [0.200, 0.14], [0.280, 0.36], [0.300, 0.52], [0.270, 0.67], [0.195, 0.75], [0.185, 0.765]]],
		[1.34, [[0.160, 0.0], [0.165, 0.03], [0.095, 0.13], [0.072, 0.28], [0.080, 0.36], [0.112, 0.41], [0.112, 0.46], [0.080, 0.51], [0.078, 0.62], [0.110, 0.80], [0.180, 0.94], [0.225, 1.0]]]][kind]
	var h: float = F[0]
	var prof: Array = []
	for q: Array in F[1]:
		prof.append([q[0], float(q[1]) * h])
	var at := p.buf(key).u.size()
	Parts.turn(p, key, prof, 36)
	if key.begins_with("ja."):
		Parts._wrap(p, key, at, 0.29)
	var lip: float = (F[1] as Array)[-1][0]
	var trim := "gilt" if key != "gz.wh" else "gz.nv"
	if kind == 4:
		Parts.turn(p, key if not key.begins_with("ja.") else "gz.wh", [[0.215, 0.762 * h], [0.222, 0.775 * h], [0.205, 0.83 * h], [0.120, 0.895 * h], [0.030, 0.918 * h], [0.022, 0.935 * h], [0.040, 0.955 * h], [0.034, 0.985 * h], [0.0, 1.0 * h]], 32)
		Parts.turn(p, trim, [[0.196, 0.744 * h], [0.204, 0.752 * h], [0.196, 0.760 * h]], 32)
	else:
		Parts.turn(p, key if not key.begins_with("ja.") else "gz.wh", [[lip, h], [lip - 0.010, h + 0.002], [lip - 0.022, h * 0.985], [lip * 0.55, h * 0.93]], 32)
		p.flat("obs", Cd.ring(18, lip * 0.62), h * 0.94)
	for q: Array in [[1, 0.006], [(F[1] as Array).size() / 2, 0.005]]:
		var e: Array = (F[1] as Array)[q[0]]
		var rr: float = e[0]
		Parts.turn(p, trim, [[rr - 0.002, float(e[1]) * h - 0.008], [rr + float(q[1]), float(e[1]) * h], [rr - 0.002, float(e[1]) * h + 0.008]], 36)
	return nm


# ------------------------------------------------------------------ where the water comes from: a slab of carved scales that it runs down, and a basin it runs out from under
static func _source(z: Node3D, k: Cd, r: Dictionary) -> void:
	Sets.on(z, r, 1, func(_L: float) -> void:
		k.push(Transform3D(Basis.IDENTITY, v3(-0.1, 0, -0.10)))
		var slab: Array = []
		for j in 49:
			var t := j / 48.0
			var row := PackedVector3Array()
			for i in 25:
				var x := lerpf(-0.46, 0.46, i / 24.0)
				var line := t * 11.0
				var n := floorf(line)
				var sc := fposmod(x / 0.115 + 0.5 * fposmod(n, 2.0), 1.0) - 0.5      # (scales, each row half a scale on)
				var f := line - n
				row.append(v3(x, 1.95 - 1.55 * t, 0.10 + 0.34 * t + 0.030 * f * (1.0 - 1.6 * sc * sc)))
			slab.append(row)
		k.sheet(STONE, slab, false, -1.0)
		var wet: Array = []
		for q: PackedVector3Array in slab:
			var row := PackedVector3Array()
			for e in q:
				row.append(v3(e.x * 0.94, e.y + 0.004, e.z + 0.012))
			wet.append(row)
		k.sheet("wa.fall", wet, false, -1.0)
		for s: float in [-1.0, 1.0]:
			k.bx(STONE, minf(s * 0.46, s * 0.56), 0.0, 0.0, maxf(s * 0.46, s * 0.56), 2.02, 0.50, 0.01, "bn")
		k.sol_box(-0.56, 0.0, 0.0, 0.56, 2.0, 0.5)
		k.pop())
	# the basin, hollow: in its front a low arch, and out of that comes the stream
	var c := v3(X1 + 0.10, 0.0, -2.0)      # (the wall's face, behind it)
	var arch := Cd.moved(Cd.outline("round", 0.46, 0.44, 14), v2(0.0, -0.20))
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), v3(-2.94, 0.0, -2.0)))      # (its front looks west: +z of this frame)
	k.skin(STONE, -0.75, 0.75, 0.0, 0.34, [arch], 0.0)
	k.pop()
	k.bx(STONE, -2.94, 0.0, -2.75, X1, 0.34, -2.65, 0.0, "bwe")
	k.bx(STONE, -2.94, 0.0, -1.35, X1, 0.34, -1.25, 0.0, "bwe")
	for q: Array in [[-2.96, -2.77, -2.84, -1.23], [-2.84, -2.77, -2.20, -2.65], [-2.84, -1.35, -2.20, -1.23]]:
		k.bx(STONE, q[0], 0.34, q[1], q[2], 0.375, q[3], 0.008, "b")
	k.flat("wa.pool", Cd.rect2(-2.84, -2.65, -2.18, -1.35), 0.352)
	k.quad("void", v3(-2.36, -0.3, -2.6), v3(-2.36, -0.3, -1.4), v3(-2.36, 0.33, -1.4), v3(-2.36, 0.33, -2.6), Vector3.LEFT)
	k.quad("void", v3(-2.93, 0.33, -2.6), v3(-2.36, 0.33, -2.6), v3(-2.36, 0.33, -1.4), v3(-2.93, 0.33, -1.4), Vector3.DOWN)
	for s: float in [-1.0, 1.0]:
		k.quad("void", v3(-2.92, -0.3, -2.0 + s * 0.30), v3(-2.36, -0.3, -2.0 + s * 0.30), v3(-2.36, 0.33, -2.0 + s * 0.30), v3(-2.92, 0.33, -2.0 + s * 0.30), v3(0, 0, -s))
	k.sol_box(-2.95, 0.0, -2.76, c.x, 0.375, -1.24)


# ------------------------------------------------------------------ what comes by water
static func _bowls(z: Node3D, k: Cd, S: Array) -> void:
	# a boat of beaten brass; on it by day a bowl of tea, by night a flame
	var day := Cd.new()
	_boat(day)
	day.lathe("gz.wh", PackedVector2Array([v2(0.017, 0.006), v2(0.019, 0.012), v2(0.036, 0.026), v2(0.044, 0.050)]), 18)
	day.lathe("gz.nv", PackedVector2Array([v2(0.044, 0.050), v2(0.0455, 0.053), v2(0.0425, 0.053)]), 18)
	day.lathe("gz.wh", PackedVector2Array([v2(0.0425, 0.053), v2(0.0405, 0.044)]), 18, 0.0, TAU, true)
	day.flat("li.tea", Cd.ring(18, 0.0412), 0.0445)
	for q: Vector2 in [v2(0.058, 0.020), v2(0.052, -0.034)]:      # (two dates with it)
		day.ball("lq.br", v3(q.x, 0.013, q.y), 0.0085, 8, 0.8)
	var eve := Cd.new()
	_boat(eve)
	Parts.oil_cup(eve, v3(0, 0.052, 0), 0.92, "g.oil", "bron")
	var sets: Array = []
	for q: Array in [["TeaBowl", day], ["TeaLamp", eve]]:
		var one: Node3D = z.mover(q[0], q[1], Transform3D.IDENTITY, false)
		var got: Array = []
		for c: Node in one.get_children():
			var g := c as MeshInstance3D
			if g == null or g.mesh == null or g.has_meta("shade"):
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = g.mesh
			mm.instance_count = BOWLS
			var n := MultiMeshInstance3D.new()
			n.name = "%s%d" % [q[0], got.size()]
			n.multimesh = mm
			n.material_override = g.material_override
			n.layers = z.call("layers")
			n.custom_aabb = AABB(v3(X0, -0.5, Z0), v3(X1 - X0, 1.0, Z1 - Z0))
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			n.set_meta("moves", true)
			z.add_child(n)
			got.append(n)
		one.visible = false
		sets.append(got)
	var glow: Array = []
	for j in 6:
		glow.append(z.omni(v3(-9.0, 0.25, -2.0), Color(1.0, 0.72, 0.44), 1.05, 3.8, {"role": "eve", "by": 0.0, "spec": 0.25, "nogi": true, "fog": 0.0, "size": 0.02}))
	var whole: float = S[-2][2]
	var span := whole + 1.0
	var at := PackedVector2Array()      # (its middle every 5 cm)
	var side := PackedVector2Array()
	var j := 0
	var u := -0.5
	while u < whole + 0.1:
		while j < S.size() - 2 and float(S[j + 1][2]) < u:
			j += 1
		var t := clampf((u - float(S[j][2])) / maxf(1e-4, float(S[j + 1][2]) - float(S[j][2])), 0.0, 1.0)
		at.append((S[j][0] as Vector2).lerp(S[j + 1][0], t))
		side.append(_across(S, j).lerp(_across(S, j + 1), t) * (lerpf(S[j][1], S[j + 1][1], t) - 0.085))
		u += 0.05
	var clock := [0.0, -1]
	z.tick(func(dt: float) -> void:
		clock[0] = fmod(float(clock[0]) + dt, 36000.0)
		var T: float = clock[0]
		var d: Dictionary = z.host.get("daylight") if z.host != null else {}
		var night := 1 if not d.is_empty() and float(d["dark"]) > 0.5 else 0
		if night != int(clock[1]):
			clock[1] = night
			for q in 2:
				for n: Node3D in sets[q]:
					n.visible = q == night
		for i in BOWLS:
			var s := fposmod(T * SPEED + span * (i + 0.32 * sin(i * 2.4)) / BOWLS, span) - 0.5
			var e := clampf((s + 0.5) / 0.05, 0.0, at.size() - 1.001)
			var a := int(e)
			var p := at[a].lerp(at[a + 1], e - a)
			var w := side[a].lerp(side[a + 1], e - a) * (0.62 * sin(s * 0.83 + i * 1.9) + 0.30 * sin(s * 2.1 + i * 4.1))
			var y := _level(s, whole) + 0.004 + 0.0025 * sin(T * 1.7 + i * 2.0)
			var falling := clampf((s - whole + DROP) / 0.4, 0.0, 1.0)
			var B := Basis(Vector3.UP, i * 2.1 + 0.55 * sin(s * 0.6 + i) + s * 0.12) 
			if falling > 0.0:
				B = Basis(Vector3.BACK, 0.42 * sin(falling * PI)) * B
			var xf := Transform3D(B, v3(p.x + w.x, y, p.y + w.y))
			for n: MultiMeshInstance3D in sets[night]:
				n.multimesh.set_instance_transform(i, xf)
			if night == 1 and i % 4 == 1 and i / 4 < glow.size():
				(glow[i / 4] as Node3D).position = xf.origin + v3(0, 0.24, 0))
	z.thing({"id": "waiting.tea", "p": v3(-4.3, 0.05, -2.0), "kind": "use", "reach": 2.6})


static func _boat(p: Cd) -> void:
	p.lathe("brass", PackedVector2Array([v2(0.0, -0.016), v2(0.040, -0.014), v2(0.070, -0.002), v2(0.084, 0.012), v2(0.086, 0.016)]), 24)
	p.lathe("brass", PackedVector2Array([v2(0.086, 0.016), v2(0.080, 0.013), v2(0.066, 0.002), v2(0.038, -0.004), v2(0.0, -0.005)]), 24, 0.0, TAU, true)


# ------------------------------------------------------------------ where they sit
static func _places(z: Node3D, k: Cd, r: Dictionary) -> void:
	var J: Array = data()["counters"]
	for j in J.size():
		var at: Array = J[j]["at"]
		var out: Array = J[j]["out"]
		var o := v3(out[0], 0, out[1])
		k.put(_counter(k, j), Transform3D(Basis(o, Vector3.UP, o.cross(Vector3.UP)), v3(at[0], WOOL, at[1])))
	var n := 0
	for q: Array in data()["seats"]:
		var sells := str(q[0]) == "sells"
		var key: String = (["kl.brown", "kl.hen"] if sells else ["rp.#5a2018", "kl.hen", "rp.#3d2430"])[n % (2 if sells else 3)]
		k.put(Parts.cushion(k, key, 0.62, 0.56, 0.10, "wo.#451814"), Transform3D(Basis(Vector3.UP, atan2(float(q[3]), float(q[4])) + 0.12 * sin(n * 2.3)), v3(q[1], WOOL, q[2])))
		n += 1


## a merchant's low table: a pair of scales, and what he has brought for them, a little of each kind in little heaps on squares of cloth. He sits at its +x
static func _counter(k: Cd, j: int) -> String:
	var nm := "wait_counter_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.bx("wal", -0.30, 0.30, -0.66, 0.30, 0.345, 0.66, 0.010)
	p.bx("brass", -0.285, 0.3452, -0.645, 0.285, 0.3470, 0.645, 0.0, "b")
	p.bx("wal", -0.27, 0.3465, -0.63, 0.27, 0.3485, 0.63, 0.0, "b")
	for e: float in [-1.0, 1.0]:      # two boards on edge, each with an arch cut in it, and a rail between
		var l := PackedVector2Array([v2(-0.26, 0.0), v2(-0.26, 0.30), v2(0.26, 0.30), v2(0.26, 0.0), v2(0.17, 0.0)])
		for i in 11:
			l.append(v2(0.17 * cos(PI * i / 10.0), 0.02 + 0.17 * sin(PI * i / 10.0)))
		l.append(v2(-0.17, 0.0))
		for s: float in [-1.0, 1.0]:
			p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * (1.0 - s) + 0.0), v3(0, 0, e * 0.55 + s * 0.014)))
			p.plate("wal", l, 0.0)
			p.pop()
		for i in l.size():
			var a := l[i]
			var c := l[(i + 1) % l.size()]
			var m := v2(-(c - a).y, (c - a).x).normalized()
			p.quad("wal", v3(a.x, a.y, e * 0.55 - 0.014), v3(c.x, c.y, e * 0.55 - 0.014), v3(c.x, c.y, e * 0.55 + 0.014), v3(a.x, a.y, e * 0.55 + 0.014), v3(m.x, m.y, 0))
	p.bx("wal", -0.022, 0.235, -0.55, 0.022, 0.275, 0.55, 0.004)
	var goods: Array = [["sd.#b5452a", "sd.#d9982f", "sd.#5a3a22", "sd.#8a8f3a"], ["sd.#e9e2d0", "sd.#c9a86a", "sd.#7a2f22", "sd.#3b2a20"], ["sd.#2b3a5c", "sd.#a5382c", "sd.#c89a3c", "sd.#4d5c33"], ["sd.#cdbb94", "sd.#6b4a2c", "sd.#a85a2a", "sd.#e6d9b4"]][j % 4]
	for i in 6:
		var c := v3(-0.12 + 0.24 * (i % 2), 0.3495, 0.0 + 0.215 * (i / 2))
		p.bx(["da.#5a1f33", "vt.nv"][(i + j) % 2], c.x - 0.085, c.y, c.z - 0.085, c.x + 0.085, c.y + 0.003, c.z + 0.085, 0.0, "b")
		p.lathe_at(goods[(i + j) % 4], v2(c.x, c.z), PackedVector2Array([v2(0.060, c.y + 0.003), v2(0.042, c.y + 0.017), v2(0.017, c.y + 0.034), v2(0.0, c.y + 0.038)]), 14)
	# the scales
	p.lathe_at("brass", v2(0.0, -0.36), PackedVector2Array([v2(0.070, 0.349), v2(0.070, 0.358), v2(0.03, 0.372), v2(0.010, 0.40), v2(0.008, 0.70), v2(0.016, 0.712), v2(0.0, 0.73)]), 16)
	var tip := 0.05 * (1.0 if j % 2 == 0 else -1.0)
	p.tube("brass", PackedVector3Array([v3(-0.18, 0.70 - tip, -0.36), v3(0, 0.704, -0.36), v3(0.18, 0.70 + tip, -0.36)]), 0.005, 6)
	for s: float in [-1.0, 1.0]:
		var y := 0.70 + tip * s
		for a: float in [0.4, 2.5, 4.6]:
			p.tube("brass", PackedVector3Array([v3(s * 0.18, y, -0.36), v3(s * 0.18 + 0.055 * cos(a), y - 0.21, -0.36 + 0.055 * sin(a))]), 0.0013, 3)
		p.lathe_at("brass", v2(s * 0.18, -0.36), PackedVector2Array([v2(0.0, y - 0.222), v2(0.035, y - 0.220), v2(0.060, y - 0.208), v2(0.058, y - 0.207), v2(0.030, y - 0.216), v2(0.0, y - 0.217)]), 18)
	p.sol_box(-0.30, 0.0, -0.66, 0.30, 0.36, 0.66)
	return nm

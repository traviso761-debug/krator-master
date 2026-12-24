extends SceneTree
## A SHEET OF THE KIT'S PARTS, to be looked at (a tool, not a test): columns, heads, a tiled front with its opening, honeycomb, a dome, a parapet, a net.
##   python3 tools/harness.py lock --priority --lane rtx --stall 10 --desc "kit sheet" -- xvfb-run -a -s "-screen 0 1920x1200x24" godot
##     --rendering-driver vulkan --audio-driver Dummy --path godot --resolution 1400x860 -s res://citadel/tools/sheet.gd -- <out folder> [set ...]
const Kit := preload("res://citadel/cd_kit.gd")
const Mats := preload("res://citadel/cd_mats.gd")
const SETS := ["cols", "front", "honey", "dome", "tiles", "cloth"]
var mats: RefCounted
var out := "."
var want: Array = []
var step := 0
var cam: Camera3D
var holder: Node3D
var shots: Array = []


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0] if a.size() > 0 else "."
	want = Array(a.slice(1)) if a.size() > 1 else SETS.duplicate()
	mats = Mats.new()
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.55, 0.66, 0.78)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.62, 0.70, 0.82)
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.ssao_enabled = true
	we.environment = e
	root.add_child(we)
	var s := DirectionalLight3D.new()
	s.rotation = Vector3(deg_to_rad(-42), deg_to_rad(-35), 0)
	s.light_energy = 1.6
	s.light_color = Color(1.0, 0.94, 0.84)
	s.shadow_enabled = true
	s.directional_shadow_max_distance = 60.0
	root.add_child(s)
	var sky := StandardMaterial3D.new()
	sky.albedo_color = Color(0.4, 0.4, 0.4)
	var p := ReflectionProbe.new()
	p.size = Vector3(60, 40, 60)
	p.position.y = 6
	root.add_child(p)
	cam = Camera3D.new()
	cam.fov = 45
	root.add_child(cam)


func _process(_d: float) -> bool:
	step += 1
	if step == 1:
		return false
	if holder == null or (step % 12) == 0:
		if holder != null:
			var im := root.get_texture().get_image()
			im.save_png(out.path_join("kit_%s.png" % shots[0]))
			print("shot ", shots[0])
			holder.queue_free()
			holder = null
			shots.pop_front()
			if want.is_empty():
				return true
		var nm: String = want.pop_front()
		shots.append(nm)
		holder = Node3D.new()
		root.add_child(holder)
		var k: Kit = Kit.new()
		k.flat("cu.cm", Kit.rect2(-30, -30, 30, 30), 0.0, true)
		call("_" + nm, k)
		mats.load_all(k.bufs.keys())
		for q: String in k.parts:
			mats.load_all((k.parts[q] as Kit).bufs.keys())
		var body := StaticBody3D.new()
		holder.add_child(body)
		k.build(holder, mats, body, 1)
		step = 2
		if not mats.missing.is_empty():
			print("missing ", mats.missing)
		var n := 0
		for q: String in k.bufs:
			n += (k.bufs[q] as Kit.Buf).i.size() / 3
		for q: String in k.parts:
			var m := 0
			for b: String in (k.parts[q] as Kit).bufs:
				m += ((k.parts[q] as Kit).bufs[b] as Kit.Buf).i.size() / 3
			print("  part %s: %d triangles x %d" % [q, m, (k.puts.get(q, []) as Array).size()])
			n += m * (k.puts.get(q, []) as Array).size()
		print(nm, ": ", n, " triangles")
	return false


func _look(from: Vector3, to: Vector3) -> void:
	cam.look_at_from_position(from, to)


func _cols(k: Kit) -> void:
	k.put(k.column("talar", 9.5, 0.30, {"bands": ["lq.cr", "lq.tq", "lq.or"], "cells": ["lq.tq", "lq.go", "lq.cr"], "base": "cal", "abacus": "lq.cr"}), Transform3D(Basis.IDENTITY, Vector3(-9, 0, 0)))
	k.put(k.column("talar", 9.5, 0.30, {"name": "b", "bands": ["lq.nv", "lq.nv", "lq.mg", "lq.sf"], "cells": ["lq.sf", "lq.mg"], "base": "cal", "abacus": "lq.nv"}), Transform3D(Basis.IDENTITY, Vector3(-6, 0, 0)))
	k.put(k.column("twist", 5.0, 0.28, {"key": "mb.tq", "bell": "cal", "base": "cal"}), Transform3D(Basis.IDENTITY, Vector3(-3, 0, 0)))
	k.put(k.column("flute", 5.0, 0.28, {"key": "cal", "base": "blk"}), Transform3D(Basis.IDENTITY, Vector3(-0.8, 0, 0)))
	k.put(k.column("andes", 6.0, 0.42, {"bands": ["pt.or", "pt.mg", "pt.li", "pt.sy"], "base": "pt.nv", "bell": "pt.mg"}), Transform3D(Basis.IDENTITY, Vector3(1.8, 0, 0)))
	k.put(k.column("drum", 5.0, 0.42, {"key": "red", "base": "red", "bell": "cu.cm"}), Transform3D(Basis.IDENTITY, Vector3(4.6, 0, 0)))
	k.put(k.wheel_part("gilt", 8), Transform3D(Basis.from_scale(Vector3(1.2, 1.2, 1.2)), Vector3(7, 2, 0)))
	k.put(k.wheel_part("lq.cr", 16), Transform3D(Basis.from_scale(Vector3(1.2, 1.2, 1.2)), Vector3(7, 4.8, 0)))
	_look(Vector3(-1, 4.2, 15.5), Vector3(-1, 4.4, 0))


func _front(k: Kit) -> void:
	# a tiled front, seen from +z: one big Persian arch between little ones, every head once
	var ops := [
		{"s": 9.0, "w": 5.0, "h": 8.0, "head": "persian", "deep": 1.6, "orders": [[0.45, 0.0, "gz.tq"], [0.12, 0.10, "gilt"], [0.35, 0.16, "haft"], [0.10, 0.10, "gilt"]], "rev": "zell"},
		{"s": 2.2, "w": 1.3, "h": 2.7, "head": "ogee", "deep": 0.5, "orders": [[0.14, 0.05, "gz.nv"]], "rev": "pt.cr"},
		{"s": 4.6, "w": 1.3, "h": 2.7, "head": "cusp", "deep": 0.5, "orders": [[0.14, 0.05, "gz.nv"]], "rev": "pt.cr"},
		{"s": 13.4, "w": 1.3, "h": 2.7, "head": "horse", "deep": 0.5, "orders": [[0.14, 0.05, "gz.nv"]], "rev": "pt.cr"},
		{"s": 15.8, "w": 1.3, "h": 2.7, "head": "trap", "deep": 0.5, "orders": [[0.14, 0.05, "gz.nv"]], "rev": "pt.cr"},
		{"s": 2.2, "y": 4.4, "w": 1.6, "h": 1.6, "head": "circle", "deep": 0.5, "orders": [[0.16, 0.06, "gilt"]], "fill": "gl.warm", "fill_d": 0.3, "n": 12},
		{"s": 4.6, "y": 4.2, "w": 1.2, "h": 2.2, "head": "step", "deep": 0.5, "orders": [[0.12, 0.06, "gz.cr"]], "fill": "gl.river", "fill_d": 0.3},
		{"s": 13.4, "y": 4.2, "w": 1.2, "h": 2.2, "head": "almond", "deep": 0.5, "orders": [[0.12, 0.06, "gz.cr"]], "fill": "gl.tree", "fill_d": 0.3},
		{"s": 15.8, "y": 4.4, "w": 1.6, "h": 1.6, "head": "foil", "deep": 0.5, "orders": [[0.16, 0.06, "gilt"]], "fill": "gl.cool", "fill_d": 0.3},
	]
	k.wall2(Vector2(-9, 0), Vector2(9, 0), Vector2(0, 5), 0.0, 10.0, ops, [[0.0, 1.2, "mbro", 0.05], [1.2, 3.7, "gz.bl"], [3.7, 4.0, "gilt", 0.03], [4.0, 10.0, "zell"]])
	k.on_wall(Vector2(-9, 0), Vector2(9, 0), Vector2(0, 5))
	k.frieze("ink.b", ["decree"] if not k.Song.LINES.is_empty() else [], 0.3, 17.4, 8.95, 0.7, 0.03)
	k.mould("gilt", Kit.line_of(ops[0]), Kit.prof_rope(0.12, 0.08), false)
	k.pop()
	k.crest("gz.tq", PackedVector2Array([Vector2(-9, -0.3), Vector2(9, -0.3)]), 10.0, 0.9, 1.1)
	k.parapet("cal", "ja.w", PackedVector3Array([Vector3(-9, 0, 4), Vector3(-3, 0, 4), Vector3(-1, 0.0, 6)]), 1.05, {"gold": "gilt"})
	_look(Vector3(0, 4.6, 17.5), Vector3(0, 4.9, 0))


func _honey(k: Kit) -> void:
	# a cornice round a square room seen from inside it, and two niches with their hoods
	var r := Kit.rect2(-5, -5, 5, 5)
	for q: Array in [[r[1], r[2]], [r[3], r[0]]]:
		k.wall2(q[0], q[1], Vector2.ZERO, 0.0, 4.4, [], [[0.0, 4.4, "pt.wh"]])
	var ops := [{"s": 3.0, "w": 2.6, "h": 3.4, "head": "persian", "shut": true, "orders": [[0.16, 0.05, "gz.nv"], [0.05, 0.03, "gilt"]], "rev": "gz.tq"},
		{"s": 7.2, "y": 0.9, "w": 1.5, "h": 2.3, "head": "cusp", "shut": true, "orders": [[0.12, 0.05, "gz.nv"]], "rev": "gz.cr"}]
	k.on_wall(r[0], r[1], Vector2.ZERO)
	k.skin("pt.wh", 0, 10, 0, 4.4, [Kit.hole(ops[0]), Kit.hole(ops[1])])
	k.niche(ops[0], {"back": "zell", "hood": ["gz.tq", "gz.wh", "gz.nv"], "span": "pt.wh"})
	k.niche(ops[1], {"back": "haft", "hood": ["pt.cr", "pt.sf"], "span": "gilt"})
	k.pop()
	var e: PackedVector2Array = k.honey(["pt.bl", "pt.cr", "pt.tq"], "gilt", r, 4.4, 5, 0.62, 0.42, 0.31, {"span": "pt.wh"})
	k.flat("gceil", e, 6.5, false)
	_look(Vector3(0.8, 1.7, 4.6), Vector3(-0.4, 3.1, -5))


func _dome(k: Kit) -> void:
	k.dome(["gz.bk", "gz.wh"], Vector3(-8, 3, 0), Kit.dome_prof("onion", 4.0, 6.4), 16, {"lobe": 0.10, "rib": "gilt", "rw": 0.14})
	k.lathe_at("gz.tq", Vector2(-8, 0), PackedVector2Array([Vector2(3.6, 0), Vector2(3.6, 3)]), 48)
	k.dome(["rf.tq"], Vector3(2, 2, 0), Kit.dome_prof("persian", 3.4, 4.6), 32, {"lobe": 0.16, "per": 5})
	k.lathe_at("bann", Vector2(2, 0), PackedVector2Array([Vector2(3.4, 0), Vector2(3.4, 2)]), 48)
	k.dome(["gilt"], Vector3(9, 1, 0), Kit.dome_prof("hemi", 2.4, 2.4), 24, {"lobe": 0.0})
	_look(Vector3(0, 6.0, 19), Vector3(0, 4.2, 0))


func _tiles(k: Kit) -> void:
	var ks := ["haft", "zell", "mbro", "opart", "moon", "bath", "bann", "kash", "mtur", "tabi", "amaz", "laz", "ammo", "pdur", "st.cr", "gn.wh", "cv.go", "poly", "red", "ablaq", "gz.tq", "gz.cr", "lq.cr", "pt.ma", "pt.gr", "ta.mg", "gceil", "coff", "nstar", "cedar", "br.wheel", "br.horn", "br.eight", "br.pea", "br.pang", "sk.mg", "vt.em", "da.cr", "gilt", "copp", "ja.w", "ja.r", "ja.c", "mi", "mi.h", "mi.g", "kale", "sfret"]
	for j in ks.size():
		var x := -9.6 + (j % 12) * 1.75
		var y := 0.2 + (3 - j / 12) * 1.75
		k.quad(ks[j], Vector3(x, y, 0), Vector3(x + 1.65, y, 0), Vector3(x + 1.65, y + 1.65, 0), Vector3(x, y + 1.65, 0), Vector3.BACK)
	_look(Vector3(0.8, 4.0, 13.5), Vector3(0.8, 3.7, 0))


func _cloth(k: Kit) -> void:
	var xs := -9.0
	for q: Array in [["hg.ice", 2.0, 3.0], ["hg.dome", 2.0, 3.0], ["po.poet", 1.6, 2.4], ["tp.rills", 3.0, 2.0], ["pi.vase", 1.2, 2.4], ["pi.dawn", 3.0, 3.0], ["pi.ink", 3.0, 3.0]]:
		k.panel(mats.pic(q[0], q[1], q[2]), Vector3(xs, 1.5, 0), Vector3(xs + q[1], 1.5, 0), Vector3(xs + q[1], 1.5 + q[2], 0), Vector3(xs, 1.5 + q[2], 0), Vector3.BACK)
		xs += q[1] + 0.3
	k.panel(mats.pic("pi.peacock", 4.0, 4.8), Vector3(-9, 5, -0.2), Vector3(-5, 5, -0.2), Vector3(-5, 9.8, -0.2), Vector3(-9, 9.8, -0.2), Vector3.BACK)
	k.panel(mats.pic("pi.mount", 6.0, 3.0), Vector3(-4.6, 5, -0.2), Vector3(1.4, 5, -0.2), Vector3(1.4, 8, -0.2), Vector3(-4.6, 8, -0.2), Vector3.BACK)
	k.panel(mats.pic("pi.glypt", 6.0, 3.0), Vector3(1.8, 5, -0.2), Vector3(7.8, 5, -0.2), Vector3(7.8, 8, -0.2), Vector3(1.8, 8, -0.2), Vector3.BACK)
	var z := 2.0
	for q: Array in [["rg.river", 4.0, 6.0, -8.0], ["rg.eye", 3.0, 4.5, -3.0], ["rg.andes", 2.0, 3.0, 0.8], ["fi.rose", 4.0, 4.0, 3.6]]:
		k.panel(mats.pic(q[0], q[1], q[2]), Vector3(q[3], 0.02, z + q[2]), Vector3(q[3] + q[1], 0.02, z + q[2]), Vector3(q[3] + q[1], 0.02, z), Vector3(q[3], 0.02, z), Vector3.UP)
	_look(Vector3(0, 7.0, 16), Vector3(0, 3.6, 0))

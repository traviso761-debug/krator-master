extends "res://kyrene_fall/kf_scrap.gd"
## What was fitted inside Kyrene and is still where it was bolted: lockers, desks, racks. In metres, standing on y = 0, its front to +z, its back at z = 0 or a
## little behind. The rusted steel is kf_steel.gdshader's, as everywhere; COLOR.r 0.4 is sheet that has kept some of its enamel.

const SIZE := {                                                                 # across, high, deep
	"locker": Vector3(1.8, 2.1, 0.55), "console": Vector3(2.4, 1.35, 1.0), "cabinet": Vector3(1.6, 2.3, 0.6), "memory": Vector3(1.5, 3.2, 0.9),
	"crate": Vector3(1.3, 0.95, 0.9), "bunk": Vector3(2.1, 2.0, 0.95), "pump": Vector3(3.6, 2.3, 2.0), "safe": Vector3(0.95, 1.3, 0.6), "heart": Vector3(3.4, 17.5, 3.4),
}

static var _made := {}


static func fit(kind: String) -> ArrayMesh:
	if not _made.has(kind):
		var s = new()
		s._kind = 60 + SIZE.keys().find(kind)
		s.call("_fit_" + kind)
		_made[kind] = s.mesh()
	return _made[kind]


## a box by its corners
func box(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, col := THIN) -> void:
	bar(Vector3(x0, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3(x1, (y0 + y1) * 0.5, (z0 + z1) * 0.5), Vector3.UP, z1 - z0, y1 - y0, col)


## a case open at the front: back, sides, top, bottom
func _case(w: float, y0: float, y1: float, d: float) -> void:
	var x := w * 0.5
	box(-x, y0, 0.0, x, y1, 0.03)
	box(-x, y0, 0.03, -x + 0.03, y1, d)
	box(x - 0.03, y0, 0.03, x, y1, d)
	box(-x + 0.03, y1 - 0.03, 0.03, x - 0.03, y1, d)
	box(-x + 0.03, y0, 0.03, x - 0.03, y0 + 0.03, d)


func _fit_locker() -> void:                                                     # three doors on a plinth, one hanging open
	box(-0.88, 0.0, 0.04, 0.88, 0.12, 0.50, FRAME)
	_case(1.8, 0.12, 2.1, 0.52)
	for k in 3:
		var x := -0.885 + 0.59 * k
		if k > 0:
			box(x, 0.15, 0.03, x + 0.02, 2.07, 0.50)
		box(x + 0.05, 1.72, 0.05, x + 0.55, 1.745, 0.48)                          # a shelf, and the rail under it
		tube(PackedVector3Array([Vector3(x + 0.05, 1.62, 0.26), Vector3(x + 0.55, 1.62, 0.26)]), 0.014, 6)
		if k == 1:
			var o := Vector3(x + 0.02, 0, 0.52)
			var way := Vector3(cos(-1.9), 0, -sin(-1.9))
			bar(o + way * 0.02 + Vector3(0, 1.11, 0), o + way * 0.57 + Vector3(0, 1.11, 0), Vector3.UP, 0.025, 1.92, THIN)
			box(x + 0.10, 0.16, 0.10, x + 0.44, 0.42, 0.40)                      # something still in it
			continue
		box(x + 0.02, 0.15, 0.50, x + 0.57, 2.07, 0.525)
		box(x + 0.47, 1.02, 0.525, x + 0.51, 1.22, 0.56, FRAME)
		for m in 5:
			box(x + 0.14, 1.78 + 0.045 * m, 0.525, x + 0.45, 1.80 + 0.045 * m, 0.537, FRAME)
			box(x + 0.14, 0.28 + 0.045 * m, 0.525, x + 0.45, 0.30 + 0.045 * m, 0.537, FRAME)


func _fit_console() -> void:                                                    # a sloped desk with a screen hood behind it
	box(-1.2, 0.0, 0.10, -1.08, 0.72, 0.85)
	box(1.08, 0.0, 0.10, 1.2, 0.72, 0.85)
	box(-1.08, 0.0, 0.10, 1.08, 0.72, 0.16)
	bar(Vector3(0, 0.95, 0.30), Vector3(0, 0.74, 1.0), Vector3.UP, 2.4, 0.07, THIN)
	box(-1.2, 0.90, 0.0, 1.2, 1.35, 0.12)
	for k in 3:
		var x := -1.12 + 0.76 * k
		for q in [[x, 0.95, x + 0.70, 0.98], [x, 1.28, x + 0.70, 1.31], [x, 0.98, x + 0.03, 1.28], [x + 0.67, 0.98, x + 0.70, 1.28]]:
			box(q[0], q[1], 0.12, q[2], q[3], 0.19, FRAME)
	var slope := Vector3(0, -0.21, 0.70).normalized()
	var over := Vector3(0, 0.70, 0.21).normalized()
	for a in 14:                                                                # keys and switches, some gone
		for b in 5:
			if _at(a, b, 3) < 0.25:
				continue
			var p := Vector3(-1.0 + 0.155 * a, 0.95, 0.30) + slope * (0.12 + 0.12 * b) + over * 0.045
			bar(p - Vector3(0.035, 0, 0), p + Vector3(0.035, 0, 0), over, 0.05, 0.03 + 0.03 * _at(a, b, 4), FRAME)
	for k in 4:
		var x := -0.8 + 0.5 * k
		tube(PackedVector3Array([Vector3(x, 0.72, 0.2), Vector3(x + 0.05, 0.4, 0.32), Vector3(x + 0.12, 0.05, 0.28 + 0.05 * k)]), 0.018, 5)


func _fit_cabinet() -> void:                                                    # relays in rows behind a door that has gone
	box(-0.8, 0.0, 0.0, 0.8, 0.10, 0.58, FRAME)
	_case(1.6, 0.10, 2.3, 0.58)
	for a in 5:
		var y := 0.28 + 0.40 * a
		box(-0.76, y, 0.05, 0.76, y + 0.03, 0.40, FRAME)
		for b in 7:
			if _at(a, b, 5) < 0.22:
				continue
			var x := -0.70 + 0.205 * b
			box(x, y + 0.03, 0.08, x + 0.15, y + 0.03 + 0.16 + 0.10 * _at(a, b, 6), 0.34)
			tube(PackedVector3Array([Vector3(x + 0.075, y + 0.12, 0.34), Vector3(x + 0.075, y + 0.10, 0.43), Vector3(x + 0.09, y - 0.08, 0.45)]), 0.012, 5)
	for k in 3:
		tube(PackedVector3Array([Vector3(-0.5 + 0.4 * k, 2.3, 0.25), Vector3(-0.5 + 0.4 * k, 2.75, 0.2)]), 0.05, 8)


func _fit_memory() -> void:                                                     # slabs of store in a frame
	for x: float in [-0.75, 0.67]:
		for z: float in [0.0, 0.82]:
			box(x, 0.0, z, x + 0.08, 3.2, z + 0.08, FRAME)
	box(-0.75, 0.0, 0.0, 0.75, 0.14, 0.9, FRAME)
	box(-0.75, 3.1, 0.0, 0.75, 3.2, 0.9, FRAME)
	for a in 4:
		var y := 0.18 + 0.73 * a
		box(-0.70, y, 0.05, 0.70, y + 0.03, 0.86, FRAME)
		for b in 9:
			if _at(a, b, 7) < 0.18:
				continue
			var x := -0.62 + 0.142 * b
			var out := 0.10 * _at(a, b, 8) if _at(a, b, 9) < 0.3 else 0.0
			box(x, y + 0.03, 0.10 + out, x + 0.09, y + 0.62, 0.84 + out)
			box(x + 0.02, y + 0.50, 0.84 + out, x + 0.07, y + 0.54, 0.87 + out, FRAME)


func _fit_crate() -> void:
	box(-0.62, 0.10, 0.03, 0.62, 0.90, 0.87)
	for x: float in [-0.65, -0.05, 0.55]:
		box(x, 0.0, 0.0, x + 0.10, 0.95, 0.90, FRAME)
	box(-0.60, 0.42, 0.87, 0.60, 0.50, 0.895, FRAME)
	box(-0.36, 0.60, 0.87, -0.12, 0.72, 0.93, FRAME)
	box(0.14, 0.60, 0.87, 0.38, 0.72, 0.93, FRAME)


func _fit_bunk() -> void:                                                       # two berths, a locker under
	for x: float in [-1.05, 0.98]:
		for z: float in [0.0, 0.88]:
			box(x, 0.0, z, x + 0.07, 2.0, z + 0.07, FRAME)
	for y: float in [0.45, 1.40]:
		box(-1.0, y, 0.05, 1.0, y + 0.05, 0.90, THIN)
		box(-1.0, y + 0.05, 0.88, 0.45, y + 0.24, 0.92, THIN)
		bar(Vector3(-0.95, y + 0.11, 0.46), Vector3(0.93, y + 0.09, 0.46), Vector3.UP, 0.74, 0.10, Color(0, 0.7, 0))      # what is left of the bedding, under dust
	box(-0.9, 0.02, 0.12, 0.35, 0.43, 0.88)
	for k in 5:
		box(1.0, 0.55 + 0.30 * k, 0.12, 1.03, 0.58 + 0.30 * k, 0.86, FRAME)


func _fit_pump() -> void:                                                       # a motor and its pump on one bed
	box(-1.8, 0.0, 0.0, 1.8, 0.22, 2.0, FRAME)
	for x: float in [-1.2, -0.2, 1.1]:
		box(x, 0.22, 0.55, x + 0.18, 0.80, 1.45, FRAME)
	tube(PackedVector3Array([Vector3(-1.6, 1.2, 1.0), Vector3(0.25, 1.2, 1.0)]), 0.66, 20, 0.0, THIN)
	for k in 12:
		var a := TAU * k / 12.0
		bar(Vector3(-1.4, 1.2 + 0.70 * sin(a), 1.0 + 0.70 * cos(a)), Vector3(0.0, 1.2 + 0.70 * sin(a), 1.0 + 0.70 * cos(a)), Vector3(0, sin(a), cos(a)), 0.04, 0.10)
	for x: float in [-1.66, 0.2]:
		tube(PackedVector3Array([Vector3(x, 1.2, 1.0), Vector3(x + 0.08, 1.2, 1.0)]), 0.78, 20)
	tube(PackedVector3Array([Vector3(0.28, 1.2, 1.0), Vector3(0.95, 1.2, 1.0)]), 0.11, 10)
	tube(PackedVector3Array([Vector3(0.90, 1.2, 1.0), Vector3(1.45, 1.2, 1.0)]), 0.82, 20, 0.0, THIN)
	tube(PackedVector3Array([Vector3(1.18, 1.9, 1.0), Vector3(1.18, 2.30, 1.0)]), 0.30, 14, 0.05)
	tube(PackedVector3Array([Vector3(1.45, 1.2, 1.0), Vector3(1.75, 1.2, 1.0)]), 0.34, 14, 0.05)


func _fit_safe() -> void:                                                       # a small strong box on the wall's foot, its door ajar
	box(-0.40, 0.0, 0.05, 0.40, 0.45, 0.50, FRAME)
	for q in [[-0.47, 0.45, 0.0, 0.47, 1.3, 0.10], [-0.47, 0.45, 0.10, -0.37, 1.3, 0.55], [0.37, 0.45, 0.10, 0.47, 1.3, 0.55], [-0.37, 1.2, 0.10, 0.37, 1.3, 0.55], [-0.37, 0.45, 0.10, 0.37, 0.55, 0.55]]:
		box(q[0], q[1], q[2], q[3], q[4], q[5])
	var o := Vector3(-0.42, 0.875, 0.59)
	var way := Vector3(cos(0.9), 0, sin(0.9))
	bar(o, o + way * 0.86, Vector3.UP, 0.07, 0.80, THIN)
	tube(PackedVector3Array([o + way * 0.5 + Vector3(way.z, 0, -way.x) * -0.04, o + way * 0.5 + Vector3(way.z, 0, -way.x) * -0.12]), 0.11, 12)


func _fit_heart() -> void:                                                      # the memory itself: a column of plates round a stem, floor to roof
	tube(PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 17.5, 0)]), 0.55, 16)
	tube(PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0.45, 0)]), 1.7, 24)
	tube(PackedVector3Array([Vector3(0, 0.45, 0), Vector3(0, 0.65, 0)]), 1.45, 24)
	for a in 21:
		var y := 1.1 + 0.76 * a
		for b in 12:
			if _at(a, b, 10) < 0.14:
				continue
			var d := Vector3(cos(TAU * b / 12.0), 0, sin(TAU * b / 12.0))
			bar(Vector3(0, y, 0) + d * 0.55, Vector3(0, y, 0) + d * (1.15 + 0.10 * _at(a, b, 11)), Vector3.UP, 0.10, 0.58, THIN)
	for b in 6:
		var d := Vector3(cos(TAU * (b + 0.25) / 6.0), 0, sin(TAU * (b + 0.25) / 6.0)) * 1.42
		tube(PackedVector3Array([d + Vector3(0, 0.6, 0), d + Vector3(0, 17.5, 0)]), 0.06, 8)

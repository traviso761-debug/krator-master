extends RefCounted
## THE VALLEY'S HOUSES: what the fifteen hamlets are built of, beside the one thing that each of them has and no other. A farmhouse here is a stable of stone with a house of lime on its
## back. The beasts live below and the people above, hay and firewood on top of both. Its walls lean, its back is to the wind, half of its upper floor is open to the sky, and that is
## where one lives. Every hamlet builds it out of what it has got (`STYLES`), and no two are alike (`seed`).
##
##   Farm.house(z, k, g, "jang", {"at": [x, z], "az": 90.0, "w": 10.0, "d": 8.0, "up": "left", ...}) -> {"fr", "y", "top", "door", ...}
##   Farm.door_of(lot)                     where one stands before its door (or its gate), for `homes()` and `ways()`, before anything is built
##   Farm.dry(k, g, line, {...})           a wall of loose stones along a line, up and down with the ground
##   Farm.field(k, g, poly, {...})         a field: rows of green, or bare furrows          Farm.terrace(...)   the same, level, on a wall of its own
##   Farm.paved(k, g, line, half, {...})   a street
##   logs, ladder, hay, trough, pot, flag, rack, bench, smoke, win, bay, door                parts, by name: k.put(Farm.logs(k), xf)
## The face of a house looks to its +z, its left hand (as one stands before it) is -x. `az`: which way the face looks, degrees from north eastward.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const F := preload("res://longsong/ls_face.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Flora := preload("res://longsong/ls_tree.gd")

const STUFF := {
	"fm.river": {"lib": "wall.drystone.gorge", "tile": 2.7, "tint": "ece6de", "gain": 1.55, "sat": 0.75, "nscale": 1.0, "macro_k": 0.45, "spec": 0.35},      # stones out of the river, with lime between
	"fm.dry": {"lib": "wall.stone.dry", "tile": 2.2, "tint": "e6e2da", "gain": 1.15, "nscale": 1.0, "macro_k": 0.5, "spec": 0.3},
	"fm.slate": {"lib": "wall.slate.coursed", "tile": 1.9, "tint": "dfe2e4", "gain": 1.2, "nscale": 1.0, "macro_k": 0.45, "spec": 0.4},
	"fm.tufa": {"lib": "stone.travertine.tufa", "tile": 1.7, "tint": "f6eedf", "gain": 1.10, "sat": 0.6, "nscale": 0.9, "macro_k": 0.35, "spec": 0.25},
	"fm.tuff": {"lib": "rock.tuff", "tile": 3.0, "tint": "eadfd2", "gain": 1.0, "sat": 0.55, "nscale": 0.9, "macro_k": 0.5, "spec": 0.2},
	"fm.marble": {"lib": "rock.marble.white", "tile": 1.5, "tint": "f6f3ee", "gain": 1.05, "sat": 0.6, "nscale": 0.6, "macro_k": 0.3, "spec": 0.45},
	"fm.clay": {"lib": "earth.floor.packed", "tile": 2.6, "tint": "f0e2cc", "gain": 1.9, "sat": 0.7, "nscale": 0.7, "macro_k": 0.7, "spec": 0.15},      # a flat roof: lime and clay, rolled after rain
	"fm.shingle": {"lib": "roof.shingle", "tile": 2.3, "tint": "ece4da", "gain": 1.35, "sat": 0.75, "nscale": 1.1, "macro_k": 0.5, "spec": 0.2},
	"fm.slates": {"lib": "roof.scale.slate", "tile": 1.5, "tint": "e6e2dc", "gain": 1.5, "sat": 0.35, "nscale": 1.0, "macro_k": 0.45, "spec": 0.45},
	"fm.reeds": {"lib": "reed.layers", "tile": 1.7, "tint": "d9c08c", "gain": 1.15, "nscale": 1.1, "macro_k": 0.5, "spec": 0.12},
	"fm.turf": {"lib": "roof.turf", "tile": 2.2, "tint": "98a45c", "gain": 0.85, "nscale": 1.0, "macro_k": 0.7, "spec": 0.1},
	"fm.straw": {"lib": "straw.bedding", "tile": 0.9, "tint": "f4dda6", "gain": 1.25, "nscale": 1.1, "macro_k": 0.35, "spec": 0.12},
	"fm.plait": {"lib": "straw.plaited", "tile": 0.45, "tint": "dcc288", "gain": 1.1, "nscale": 0.9, "both": true, "spec": 0.15},
	"fm.bark": {"lib": "bark.bark_willow_02", "tile": 0.7, "tint": "e8dccb", "gain": 1.3, "nscale": 1.0, "macro_k": 0.3, "spec": 0.15},
	"fm.cut": {"lib": "wood.softwood", "tile": 0.5, "tint": "f6e2c0", "gain": 1.05, "nscale": 0.5, "macro_k": 0.2, "spec": 0.2},      # where an axe has been
	"fm.redlog": {"lib": "wood.log.carved", "tile": 1.6, "tint": "8a2e20", "gain": 1.7, "sat": 0.35, "nscale": 0.7, "macro_k": 0.5, "spec": 0.25},      # logs, painted red every other spring
	"fm.grey": {"lib": "wood.silver", "tile": 1.6, "tint": "ece6dc", "gain": 1.15, "nscale": 0.8, "macro_k": 0.4, "spec": 0.2},      # timber that has stood in the weather
	"fm.tent": {"lib": "cloth.tent.black", "tile": 1.5, "tint": "ffffff", "gain": 1.5, "nscale": 1.0, "both": true, "spec": 0.1},
	"fm.tentb": {"lib": "cloth.tent.brown", "tile": 1.8, "tint": "f0e2d4", "gain": 0.95, "sat": 0.8, "nscale": 1.0, "both": true, "spec": 0.1},
	"fm.fleece": {"lib": "wool.fleece", "tile": 0.7, "tint": "f4ead6", "gain": 1.25, "nscale": 1.0, "both": true, "spec": 0.08},
	"fm.bread": {"lib": "food.crust", "tile": 0.6, "tint": "f6e6cc", "gain": 1.0, "nscale": 0.8, "spec": 0.2},
	"fm.cobble": {"lib": "paving.cobblestone_01", "tile": 2.4, "tint": "e8e4dc", "gain": 1.25, "sat": 0.7, "nscale": 1.1, "macro_k": 0.5, "spec": 0.35},
	"fm.flag": {"lib": "paving.flagstone", "tile": 2.2, "tint": "e6e2da", "gain": 1.2, "sat": 0.7, "nscale": 0.9, "macro_k": 0.5, "spec": 0.35},
	"fm.soil": {"lib": "ground.tilled", "tile": 2.6, "tint": "e8dccc", "gain": 1.1, "nscale": 1.1, "macro_k": 0.4, "spec": 0.15},
	"fm.iron": {"lib": "metal.iron.pitted", "tile": 0.6, "tint": "e6ddd4", "gain": 1.0, "metal": 0.55, "rough_mul": 0.85, "nscale": 0.6, "spec": 0.5},
	"fm.copper": {"lib": "metal.brass.burnished", "tile": 0.5, "tint": "f0a878", "gain": 0.75, "metal": 1.0, "rough_mul": 0.8, "nscale": 0.4},
}

## low, up: the walls of the ground floor and of what stands on it; skin: the border painted round a window ("" for none); ends: the colours of the beam ends over it, from below; roof; rim:
## the slabs along its edge; wood, dark: timber that shows, and that frames; line: the band painted under the roof; lid: a second roof on posts over the flat one ("gable", key)
const STYLES := {
	"jang": {"low": "fm.river", "up": "o.lime", "skin": "o.black", "ends": ["m.mold", "o.red"], "roof": "fm.clay", "rim": "m.gran", "wood": "m.timb", "dark": "m.beamd", "panel": "o.red", "line": "o.red", "lean": 0.055, "horns": true, "cabin": "fm.redlog"},
	"shingkha": {"low": "o.lime", "up": "o.lime", "skin": "", "ends": ["m.mold", "o.red", "m.mold"], "roof": "fm.clay", "rim": "m.gran", "wood": "m.timb", "dark": "m.beam", "panel": "m.pale", "line": "", "lean": 0.05, "lid": "fm.shingle"},
	"serpo": {"low": "fm.gold", "up": "fm.gold", "skin": "fm.chalk", "ends": ["m.mold", "m.beamd"], "roof": "fm.clay", "rim": "fm.straw", "wood": "m.timb", "dark": "m.beamd", "panel": "m.pale", "line": "fm.chalk", "lean": 0.06},
	"shar": {"low": "fm.dry", "up": "o.lime", "skin": "fm.redoc", "ends": ["m.mold", "o.black"], "roof": "fm.clay", "rim": "m.gran", "wood": "fm.grey", "dark": "m.beamd", "panel": "fm.redoc", "line": "fm.redoc", "lean": 0.05},
	"nub": {"low": "o.lime", "up": "o.lime", "skin": "o.black", "ends": ["m.beamd"], "roof": "o.roof", "rim": "o.lime", "wood": "fm.grey", "dark": "m.beamd", "panel": "fm.grey", "line": "", "lean": 0.08},
	"lho": {"low": "fm.slate", "up": "fm.slate", "skin": "fm.chalk", "ends": ["fm.chalk", "m.beamd"], "roof": "fm.clay", "rim": "fm.chalk", "wood": "m.beam", "dark": "m.beamd", "panel": "m.beam", "line": "fm.chalk", "lean": 0.06},
	"tsomo": {"low": "o.limed", "up": "o.lime", "skin": "", "ends": ["m.beamd"], "roof": "fm.clay", "rim": "fm.grey", "wood": "fm.grey", "dark": "fm.grey", "panel": "fm.plait", "line": "", "lean": 0.04, "lid": "fm.reeds"},
	"nyima": {"low": "fm.dry", "up": "o.lime", "skin": "fm.chalk", "ends": ["m.brass2", "m.beamd"], "roof": "fm.clay", "rim": "m.gran", "wood": "m.timb", "dark": "m.beamd", "panel": "fm.gold", "line": "fm.gold", "lean": 0.055},
	"dzoling": {"low": "fm.dry", "up": "fm.dry", "skin": "", "ends": ["fm.grey"], "roof": "fm.turf", "rim": "fm.dry", "wood": "fm.grey", "dark": "fm.grey", "panel": "fm.grey", "line": "", "lean": 0.07},
	"ngonpo": {"low": "fm.tufa", "up": "o.lime", "skin": "o.black", "ends": ["m.mold", "m.beamd"], "roof": "o.roof", "rim": "fm.tufa", "wood": "m.timb", "dark": "m.beamd", "panel": "m.pale", "line": "", "lean": 0.05},
	"drokri": {"low": "fm.dry", "up": "fm.dry", "skin": "", "ends": ["fm.grey"], "roof": "fm.turf", "rim": "fm.dry", "wood": "fm.grey", "dark": "fm.grey", "panel": "fm.grey", "line": "", "lean": 0.08},
	"dongkar": {"low": "fm.marble", "up": "fm.marble", "skin": "o.black", "ends": ["o.red", "m.beamd"], "roof": "o.roof", "rim": "fm.marble", "wood": "m.beam", "dark": "m.beamd", "panel": "m.beam", "line": "", "lean": 0.045},
	"ribo": {"low": "fm.slate", "up": "fm.slate", "skin": "", "ends": ["m.beamd", "m.timb"], "roof": "fm.slates", "rim": "fm.slate", "wood": "m.beam", "dark": "m.beamd", "panel": "m.beam", "line": "", "lean": 0.04, "lid": "fm.slates"},
	"chumig": {"low": "o.limed", "up": "o.lime", "skin": "o.black", "ends": ["m.mold", "o.red"], "roof": "fm.clay", "rim": "m.gran", "wood": "m.timb", "dark": "m.beamd", "panel": "m.pale", "line": "o.black", "lean": 0.055},
	"darling": {"low": "fm.dry", "up": "p.wall", "skin": "", "ends": ["m.timb"], "roof": "fm.shingle", "rim": "m.timb", "wood": "m.timb", "dark": "m.beam", "panel": "m.pale", "line": "", "lean": 0.0},
}
const H1 := 2.55                       # from the threshold to the floor above
const H2 := 2.65                       # and from floor to floor
const PAR := 0.42                      # what stands up round a roof


static func V(x: float, y: float) -> Vector2: return Vector2(x, y)


static func rnd(a: int, b: int) -> float: return F.rnd(a, b)


static func materials(m: RefCounted) -> void:
	F.materials(m)
	for key: String in STUFF:
		if (m.get("added") as Dictionary).has(key):
			LsMats.again(m, key)
		else:
			m.call("add", key, STUFF[key])
	LsMats.variant(m, "o.lime", "fm.gold", {"coat": Vector3(0.66, 0.42, 0.145), "old": Vector3(0.44, 0.27, 0.11), "run": Vector3(0.74, 0.50, 0.20), "wear": 0.65})
	LsMats.variant(m, "o.lime", "fm.chalk", {"coat": Vector3(0.84, 0.81, 0.75), "old": Vector3(0.62, 0.57, 0.49), "run": Vector3(0.89, 0.87, 0.82), "wear": 0.6})
	LsMats.variant(m, "o.red", "fm.redoc", {"coat": Vector3(0.30, 0.095, 0.050), "old": Vector3(0.22, 0.12, 0.085), "run": Vector3(0.36, 0.13, 0.075), "wear": 0.8})
	LsMats.variant(m, "p.pane", "fm.pane", {"energy": 0.0, "skin": Vector3(0.40, 0.35, 0.27), "glow": Vector3(1.0, 0.60, 0.27)})      # paper with a lamp behind it, some nights
	LsMats.variant(m, "p.pane", "fm.dim", {"energy": 0.0, "skin": Vector3(0.30, 0.265, 0.205)})      # paper, and nobody in
	for q: Array in [["h.wash", Vector3(0.66, 0.62, 0.53)], ["h.wool", Vector3(0.20, 0.145, 0.105)], ["h.wool2", Vector3(0.36, 0.30, 0.225)]]:      # what is on a washing line: undyed, brown, grey
		if (m.get("added") as Dictionary).has(q[0]):
			LsMats.again(m, q[0])
		else:
			m.call("add", q[0], LsMats.hang(m, "cloth.wool.fulled" if q[0] != "h.wash" else "cloth.cotton.muslin", q[1], {"sway": 0.07, "gusts": 1.0, "back": 0.45}))
	if not (m.get("added") as Dictionary).has("fm.leaves"):
		var s := ShaderMaterial.new()
		s.shader = load("res://longsong/shaders/ls_grass.gdshader")
		for q: Array in [["foot", Vector3(0.030, 0.050, 0.014)], ["tip", Vector3(0.105, 0.170, 0.050)], ["share_dry", 0.0], ["sway", 0.012], ["from", 34.0], ["to", 58.0]]:
			s.set_shader_parameter(q[0], q[1])
		m.call("add", "fm.leaves", {"mat": s, "gi": Color(0.06, 0.10, 0.03), "lit": 1.0, "cast": false})
	if not (m.get("added") as Dictionary).has("fm.smoke"):
		var s := ShaderMaterial.new()
		s.shader = load("res://longsong/shaders/ls_smoke.gdshader")
		m.call("add", "fm.smoke", {"mat": s, "gi": Color(0, 0, 0), "cast": false, "lit": 0.0})


# ------------------------------------------------------------------ outlines
## a polygon wound as F.box winds it, every side moved out by `by`
static func grown(p: PackedVector2Array, by: float) -> PackedVector2Array:
	var n := p.size()
	var o := PackedVector2Array()
	for j in n:
		var a := (p[j] - p[(j + n - 1) % n]).normalized()
		var b := (p[(j + 1) % n] - p[j]).normalized()
		var na := V(-a.y, a.x)
		var nb := V(-b.y, b.x)
		o.append(p[j] + (na + nb) / maxf(0.2, 1.0 + na.dot(nb)) * by)
	return o


## the walls of a storey between y0 and y1, a run to a side. p: its outline at y 0; it leans in as it rises
static func runs(p: PackedVector2Array, lean: float, y0: float, y1: float) -> Array:
	var foot := grown(p, -lean * y0)
	var top := grown(p, -lean * y1)
	var o: Array = []
	for j in p.size():
		var i := (j + 1) % p.size()
		var e := (foot[i] - foot[j]).normalized()
		o.append(F.Slope.new(foot[j], foot[i], y0, lean, (top[j] - foot[j]).dot(e) / (y1 - y0), (foot[i] - top[i]).dot(e) / (y1 - y0)))
	return o


## which way the side of a polygon looks: "f" the face (+z), "b" the back, "l", "r"
static func way(run: Variant) -> String:
	var m: Vector3 = run.m
	return "f" if m.z > 0.7 else ("b" if m.z < -0.7 else ("r" if m.x > 0.0 else "l"))


## the upper floor's outline over a house w by d
static func plan(up: String, w: float, d: float, xc: float, zc: float) -> PackedVector2Array:
	var x0 := -w * 0.5
	var x1 := w * 0.5
	var z0 := -d * 0.5
	var z1 := d * 0.5
	match up:
		"left": return PackedVector2Array([V(x1, z0), V(x0, z0), V(x0, z1), V(xc, z1), V(xc, zc), V(x1, zc)])
		"right": return PackedVector2Array([V(x1, z0), V(x0, z0), V(x0, zc), V(-xc, zc), V(-xc, z1), V(x1, z1)])
		"back": return F.box(x0, z0, x1, zc)
		"u": return PackedVector2Array([V(x1, z0), V(x0, z0), V(x0, z1), V(-xc, z1), V(-xc, zc), V(xc, zc), V(xc, z1), V(x1, z1)])
	return F.box(x0, z0, x1, z1)


# ------------------------------------------------------------------ what a wall has in it
const SIZE := {"s": Vector2(0.48, 0.68), "m": Vector2(0.86, 1.16), "l": Vector2(1.24, 1.46)}


static func win(k: Kit, sn: String, size: String, lit := true) -> String:
	var st: Dictionary = STYLES[sn]
	var nm := "fm_win_%s_%s%d" % [sn, size, int(lit)]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 170.0)
	var w: float = (SIZE[size] as Vector2).x
	var h: float = (SIZE[size] as Vector2).y
	var hw := w * 0.5
	if str(st["skin"]) != "":      # the border: wider at its foot
		border(q, st["skin"], hw + 0.05, -0.04, h + 0.06, 0.20 + 0.06 * w, 0.13 + 0.03 * w, 0.18, 0.10)
	q.quad("fm.pane" if lit else "fm.dim", Vector3(-hw, 0, 0.02), Vector3(hw, 0, 0.02), Vector3(hw, h, 0.02), Vector3(-hw, h, 0.02), Vector3.BACK)
	lattice(q, st["dark"], -hw, hw, 0.0, h, 0.022, 0.05)
	for e: float in [-1.0, 1.0]:
		q.bx(st["dark"], e * hw - (0.0 if e > 0.0 else 0.075), -0.02, -0.02, e * hw + (0.075 if e > 0.0 else 0.0), h + 0.05, 0.11, 0.0, "b")
	q.bx(st["dark"], -hw - 0.075, h, -0.02, hw + 0.075, h + 0.08, 0.11, 0.0, "")
	q.bx(st["wood"], -hw - 0.17, -0.085, -0.02, hw + 0.17, 0.0, 0.17, 0.0, "")
	hood(q, st, hw + 0.10, h + 0.08, 0.30 if size != "s" else 0.20)
	return nm


## a painted border round an opening: hw, y0, y1 its inner edge; f, t how wide at the foot and at the head; dn, up how far it goes below and above
static func border(q: Kit, key: String, hw: float, y0: float, y1: float, f: float, t: float, dn: float, up: float) -> void:
	var d := 0.012
	q.quad(key, Vector3(-hw - f, y0 - dn, d), Vector3(hw + f, y0 - dn, d), Vector3(hw, y0, d), Vector3(-hw, y0, d), Vector3.BACK)
	q.quad(key, Vector3(-hw, y1, d), Vector3(hw, y1, d), Vector3(hw + t, y1 + up, d), Vector3(-hw - t, y1 + up, d), Vector3.BACK)
	q.quad(key, Vector3(-hw - f, y0 - dn, d), Vector3(-hw, y0, d), Vector3(-hw, y1, d), Vector3(-hw - t, y1 + up, d), Vector3.BACK)
	q.quad(key, Vector3(hw, y0, d), Vector3(hw + f, y0 - dn, d), Vector3(hw + t, y1 + up, d), Vector3(hw, y1, d), Vector3.BACK)


## laths before paper: upright ones close together, and across them in the middle and near either end
static func lattice(q: Kit, key: String, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> void:
	var n := maxi(2, roundi((x1 - x0) / 0.155))
	for i in range(1, n):
		var x := lerpf(x0, x1, float(i) / n)
		q.bx(key, x - 0.011, y0, z0, x + 0.011, y1, z1, 0.0, "btn")
	var h := y1 - y0
	for y: float in ([0.14, 0.5, 0.86] if h > 0.9 else [0.5]):
		q.bx(key, x0, y0 + h * y - 0.011, z0, x1, y0 + h * y + 0.011, z1 + 0.006, 0.0, "nwe")


## the ends of small beams over an opening, a row for each colour of the style, each further out than the one below it, and slabs on top
static func hood(q: Kit, st: Dictionary, hw: float, y: float, out: float) -> void:
	var rows: Array = st["ends"]
	for r in rows.size():
		var o := out * (r + 1.0) / rows.size()
		var b := hw + 0.055 * r
		var n := maxi(3, roundi(2.0 * b / 0.185))
		for i in n:
			var x := lerpf(-b + 0.045, b - 0.045, float(i) / (n - 1))
			q.bx(rows[r], x - 0.04, y, -0.02, x + 0.04, y + 0.085, o, 0.0, "bn" if r > 0 else "n")
		q.bx(st["dark"], -b - 0.03, y + 0.085, -0.02, b + 0.03, y + 0.115, o + 0.035, 0.0, "n")
		y += 0.115
	var c := hw + 0.055 * rows.size() + 0.06
	q.quad(st["rim"], Vector3(-c, y + 0.03, out + 0.10), Vector3(c, y + 0.03, out + 0.10), Vector3(c - 0.03, y + 0.13, 0.0), Vector3(-c + 0.03, y + 0.13, 0.0), Vector3(0, 1.0, 0.3).normalized())
	q.quad(st["rim"], Vector3(-c, y - 0.005, out + 0.10), Vector3(c, y - 0.005, out + 0.10), Vector3(c, y + 0.03, out + 0.10), Vector3(-c, y + 0.03, out + 0.10), Vector3.BACK)
	q.quad(st["rim"], Vector3(-c, y - 0.005, 0.0), Vector3(c, y - 0.005, 0.0), Vector3(c, y - 0.005, out + 0.10), Vector3(-c, y - 0.005, out + 0.10), Vector3.DOWN)
	for e: float in [-1.0, 1.0]:
		q.face(st["rim"], PackedVector3Array([Vector3(e * c, y - 0.005, out + 0.10), Vector3(e * c, y + 0.03, out + 0.10), Vector3(e * (c - 0.03), y + 0.13, 0.0), Vector3(e * (c - 0.03), y - 0.005, 0.0)]), Vector3(e, 0, 0))


## The bay: a room's whole breadth of timber and paper, hung out over the door on three rows of beam ends. n: how many lights. Its foot is at its origin, on the wall
static func bay(k: Kit, sn: String, n := 4, lit := true) -> String:
	var st: Dictionary = STYLES[sn]
	var nm := "fm_bay_%s_%d%d" % [sn, n, int(lit)]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 200.0)
	var each := 0.62
	var hw := n * each * 0.5
	var o := 0.46
	var ends: Array = st["ends"]
	# what it hangs on
	for r in 2:
		var b := hw - 0.10 + 0.07 * r
		var m := maxi(3, roundi(2.0 * b / 0.34))
		for i in m:
			var x := lerpf(-b + 0.05, b - 0.05, float(i) / (m - 1))
			q.bx(st["dark"] if r == 0 else ends[0], x - 0.055, -0.27 + 0.13 * r, -0.02, x + 0.055, -0.15 + 0.13 * r, o * (0.55 + 0.45 * r), 0.0, "n")
		q.bx(st["wood"], -b - 0.04, -0.15 + 0.13 * r, -0.02, b + 0.04, -0.12 + 0.13 * r, o * (0.55 + 0.45 * r) + 0.02, 0.0, "n")
	q.bx(st["dark"], -hw - 0.05, 0.0, -0.02, hw + 0.05, 0.13, o + 0.05, 0.0, "n")
	# panels, and over them the lights
	var y0 := 0.13
	var y1 := 0.62
	var y2 := 1.72
	for i in n + 1:
		var x := -hw + each * i
		q.bx(st["dark"], x - 0.045, y0, o - 0.05, x + 0.045, y2, o + 0.045, 0.0, "tb")
	for i in n:
		var x0 := -hw + each * i + 0.045
		var x1 := x0 + each - 0.09
		q.quad(st["panel"], Vector3(x0, y0, o), Vector3(x1, y0, o), Vector3(x1, y1, o), Vector3(x0, y1, o), Vector3.BACK)
		q.bx(st["wood"], x0 + 0.07, y0 + 0.09, o, x1 - 0.07, y1 - 0.09, o + 0.018, 0.0, "nb")
		q.quad("fm.pane" if lit else "fm.dim", Vector3(x0, y1 + 0.07, o - 0.015), Vector3(x1, y1 + 0.07, o - 0.015), Vector3(x1, y2, o - 0.015), Vector3(x0, y2, o - 0.015), Vector3.BACK)
		lattice(q, st["dark"], x0, x1, y1 + 0.07, y2, o - 0.012, o + 0.012)
	q.bx(st["wood"], -hw - 0.05, y1, o - 0.06, hw + 0.05, y1 + 0.07, o + 0.07, 0.0, "")
	for e: float in [-1.0, 1.0]:      # its two cheeks
		var x := e * (hw + 0.03)
		q.quad(st["panel"], Vector3(x, y0, 0), Vector3(x, y0, o), Vector3(x, y1, o), Vector3(x, y1, 0), Vector3(e, 0, 0))
		q.quad("fm.dim", Vector3(x, y1, 0), Vector3(x, y1, o), Vector3(x, y2, o), Vector3(x, y2, 0), Vector3(e, 0, 0))
		q.bx(st["dark"], x - 0.02, (y1 + y2) * 0.5 - 0.02, 0.0, x + 0.02, (y1 + y2) * 0.5 + 0.02, o, 0.0, "ns")
		q.bx(st["dark"], x - 0.03, y0, o * 0.5 - 0.02, x + 0.03, y2, o * 0.5 + 0.02, 0.0, "tb")
	# its head
	q.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0)))
	q.bx(st["dark"], -hw - 0.07, y2, -0.02, hw + 0.07, y2 + 0.10, o + 0.07, 0.0, "n")
	hood(q, st, hw + 0.08, y2 + 0.10, o + 0.34)
	q.pop()
	return nm


## A door in a wall as thick as an arm is long: its opening is DW by DH, cut 0.30 deep (`door_op`); the part fills it. Its foot is at its origin
const DW := 1.04
const DH := 1.96


static func door_op(s: float) -> Dictionary:
	return {"s": s, "w": DW, "h": DH, "y": 0.0, "deep": 0.31}


static func door(k: Kit, sn: String, kind := 0) -> String:
	var st: Dictionary = STYLES[sn]
	var nm := "fm_door_%s_%d" % [sn, kind]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 150.0)
	var hw := DW * 0.5
	if str(st["skin"]) != "":
		border(q, st["skin"], hw, 0.0, DH, 0.26, 0.17, 0.0, 0.12)
	for e: float in [-1.0, 1.0]:      # the frame, and what is carved out of it
		var x := e * (hw - 0.055)
		q.bx(st["dark"], x - 0.055, 0.0, -0.31, x + 0.055, DH, 0.05, 0.0, "b")
		q.bx(st["wood"], x - e * 0.075 - 0.02, 0.0, -0.31, x - e * 0.075 + 0.02, DH - 0.11, -0.06, 0.0, "b")
	q.bx(st["dark"], -hw - 0.14, DH - 0.11, -0.31, hw + 0.14, DH + 0.06, 0.09, 0.0, "n")
	# its leaf: boards, two straps, a ring
	var w := hw - 0.15
	var n := 4
	for i in n:
		var a := lerpf(-w, w, float(i) / n) + 0.004
		var b := lerpf(-w, w, float(i + 1) / n) - 0.004
		q.quad("m.plank" if kind % 2 == 0 else st["wood"], Vector3(a, 0.03, -0.245), Vector3(b, 0.03, -0.245), Vector3(b, DH - 0.11, -0.245), Vector3(a, DH - 0.11, -0.245), Vector3.BACK)
		q.quad("o.dark", Vector3(b, 0.03, -0.252), Vector3(b + 0.008, 0.03, -0.252), Vector3(b + 0.008, DH - 0.11, -0.252), Vector3(b, DH - 0.11, -0.252), Vector3.BACK)
	for y: float in [0.42, 1.42]:
		q.bx("fm.iron", -w, y, -0.245, w * 0.72, y + 0.055, -0.232, 0.0, "n")
		for i in 5:
			q.lathe_z("fm.iron", Vector3(lerpf(-w + 0.06, w * 0.66, i / 4.0), y + 0.0275, -0.232), 0.013, 0.010, 6)
	q.lathe_z("fm.iron", Vector3(w - 0.12, 0.98, -0.245), 0.055, 0.012, 12)
	var ring := PackedVector3Array()
	for i in 13:
		ring.append(Vector3(w - 0.12 + 0.052 * sin(TAU * i / 12.0), 0.925 + 0.052 * cos(TAU * i / 12.0), -0.222))
	q.tube("fm.iron", ring, 0.008, 5)
	hood(q, st, hw + 0.16, DH + 0.06, 0.42)
	# the stone one steps on
	q.bx("m.chis", -hw - 0.20, -0.16, -0.30, hw + 0.20, 0.0, 0.34, 0.02, "b")
	return nm


# ------------------------------------------------------------------ what lies about on roofs and before doors
## split logs, their ends to the front: w metres of them, so many rows high, 0.42 deep, standing on y 0 with its back at z 0
static func logs(k: Kit, w := 1.6, rows := 3, n := 0) -> String:
	var nm := "fm_logs_%d_%d_%d" % [int(w * 10.0), rows, n]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 75.0)
	var r := 0.088
	var m := int(w / (2.0 * r))
	for j in rows:
		var c := m - (j % 2)
		for i in c:
			var x := -w * 0.5 + r * (2.0 * i + 1.0 + (j % 2)) + 0.012 * (rnd(i + 31 * j, n) - 0.5)
			var y := r * (1.0 + 1.72 * j)
			var t := TAU * rnd(i * 7 + j, n + 3)
			var s := 3 + int(3.0 * rnd(i + j * 5, n + 7))
			var z1 := 0.42 + 0.05 * (rnd(i + j, n + 9) - 0.5)
			var f := PackedVector3Array()
			var b := PackedVector3Array()
			for e in s:
				var a := t + TAU * e / s
				var rr := r * (1.12 if s == 3 else 1.02)
				f.append(Vector3(x + rr * cos(a), maxf(0.0, y + rr * sin(a)), z1))
				b.append(Vector3(x + rr * cos(a), maxf(0.0, y + rr * sin(a)), 0.02))
			q.face("fm.cut", f, Vector3.BACK)
			q.face("fm.cut", b, Vector3.FORWARD)
			if j == rows - 1 or i == 0 or i == c - 1:      # (nobody sees the others from the side)
				for e in s:
					var e1 := (e + 1) % s
					var a := t + TAU * (e + 0.5) / s
					q.quad("fm.bark" if s > 4 or e == 0 else "fm.cut", f[e], f[e1], b[e1], b[e], Vector3(cos(a), sin(a), 0))
	return nm


## a trunk with steps cut into it, h metres high; it stands at its origin and leans back
static func ladder(k: Kit, h := 2.9) -> String:
	var nm := "fm_ladder_%d" % int(h * 10.0)
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 75.0)
	q.push(Transform3D(Basis(Vector3.RIGHT, -0.30), Vector3.ZERO))
	var n := int(h / 0.29)
	var pf := PackedVector3Array()
	var x := 0.13
	for i in n:
		var y := h * i / n
		var y1 := h * (i + 1) / n
		q.quad("fm.cut", Vector3(-x, y, 0.02), Vector3(x, y, 0.02), Vector3(x, y1, 0.10), Vector3(-x, y1, 0.10), Vector3(0, -0.3, 1).normalized())
		q.quad("fm.grey", Vector3(-x, y1, 0.10), Vector3(x, y1, 0.10), Vector3(x, y1, 0.02), Vector3(-x, y1, 0.02), Vector3.UP)
		for e: float in [-1.0, 1.0]:
			q.face("fm.grey", PackedVector3Array([Vector3(e * x, y, 0.02), Vector3(e * x, y1, 0.10), Vector3(e * x, y1, -0.07), Vector3(e * x, y, -0.07)]), Vector3(e, 0, 0))
	q.quad("fm.grey", Vector3(-x, 0, -0.07), Vector3(x, 0, -0.07), Vector3(x, h, -0.07), Vector3(-x, h, -0.07), Vector3.FORWARD)
	q.quad("fm.cut", Vector3(-x, h, 0.10), Vector3(x, h, 0.10), Vector3(x, h, -0.07), Vector3(-x, h, -0.07), Vector3.UP)
	q.pop()
	return nm


## a heap of hay, or of straw; about r metres to either side
static func hay(k: Kit, n := 0, r := 0.95, key := "fm.straw") -> String:
	var nm := "fm_hay_%s_%d_%d" % [key.replace(".", ""), n, int(r * 100.0)]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 110.0)
	var rows: Array = []
	for j in 7:
		var a := PI * 0.5 * j / 6.0
		var l := PackedVector3Array()
		for i in 15:
			var t := TAU * (i % 14) / 14.0
			var u := 1.0 + 0.24 * (rnd((i % 14) * 3 + j * 17, n + 41) - 0.5) + 0.10 * sin(3.0 * t + n)
			l.append(Vector3(sin(t) * r * cos(a) * u, 0.62 * r * pow(sin(a), 0.85) * (0.94 + 0.12 * rnd(i % 14, n + 5) * float(j < 6)), -cos(t) * r * cos(a) * u))
		rows.append(l)
	q.sheet(key, rows, true, -1.0)
	return nm


static func trough(k: Kit, l := 1.7) -> String:
	var nm := "fm_trough_%d" % int(l * 10.0)
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 90.0)
	var h := l * 0.5
	q.bx("m.chis", -h, 0.0, -0.32, h, 0.34, 0.32, 0.03, "bt")
	for e: Array in [[-h, -0.32, h, -0.21], [-h, 0.21, h, 0.32], [-h, -0.21, -h + 0.13, 0.21], [h - 0.13, -0.21, h, 0.21]]:
		q.bx("m.chis", e[0], 0.30, e[1], e[2], 0.46, e[3], 0.015, "b")
	q.flat("water", F.box(-h + 0.12, -0.22, h - 0.12, 0.22), 0.40)
	return nm


## a long narrow cloth on a pole, made fast above and below: it cannot fly away, only swell
static func flag(k: Kit, h := 5.2, key := "c.white", w := 0.42) -> String:
	var nm := "fm_flag_%s_%d" % [key.replace(".", ""), int(h * 10.0)]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 260.0)
	q.tube("fm.grey", PackedVector3Array([Vector3(0, -0.4, 0), Vector3(0.012, h * 0.5, 0), Vector3(0, h, 0)]), [0.045, 0.036, 0.022], 6, true)
	q.lathe_at("m.brass2", V(0, 0), PackedVector2Array([V(0.0, h), V(0.05, h + 0.02), V(0.06, h + 0.07), V(0.02, h + 0.11), V(0.035, h + 0.15), V(0.0, h + 0.24)]), 8)
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	var n := 9
	for i in n + 1:
		var y := lerpf(h * 0.30, h * 0.96, float(i) / n)
		var s := 0.05 * sin(2.6 * y + 0.6)
		a.append(Vector3(0.03, y, 0.0))
		b.append(Vector3(0.03 + w * (0.96 + 0.05 * sin(3.1 * y)), y, s))
	q.sheet(key, [a, b], false, 1.0, true)
	for i in 4:
		q.tube("m.rope", PackedVector3Array([Vector3(0.0, lerpf(h * 0.30, h * 0.96, i / 3.0), 0.045), Vector3(0.05, lerpf(h * 0.30, h * 0.96, i / 3.0), 0.0), Vector3(0.0, lerpf(h * 0.30, h * 0.96, i / 3.0), -0.045)]), 0.008, 4)
	return nm


## the frame on which sheaves are hung to dry, four metres high: at the edge of every field. full: 0 bare, 1 last year's straw left on two of its bars
static func rack(k: Kit, w := 5.0, full := 0) -> String:
	var nm := "fm_rack_%d_%d" % [int(w * 10.0), full]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 240.0)
	var h := 4.1
	var n := 3
	for i in n:
		var x := lerpf(-w * 0.5, w * 0.5, float(i) / (n - 1))
		q.tube("fm.grey", PackedVector3Array([Vector3(x, -0.4, 0), Vector3(x + 0.03, h * 0.5, 0.0), Vector3(x, h, 0)]), [0.085, 0.072, 0.05], 7, true)
		q.tube("fm.grey", PackedVector3Array([Vector3(x, -0.3, -1.35), Vector3(x, h * 0.62, -0.06)]), 0.05, 6, true)
	for j in 7:
		var y := 0.75 + 0.52 * j
		q.tube("fm.grey", PackedVector3Array([Vector3(-w * 0.5 - 0.35, y + 0.03 * sin(j), 0.10), Vector3(0, y - 0.03, 0.105), Vector3(w * 0.5 + 0.35, y + 0.02 * cos(j), 0.10)]), 0.032, 5, true)
		if full > 0 and j in [3, 4, 6]:      # sheaves, over the bar
			var m := int(w / 0.17)
			for i in m:
				if rnd(i + 11 * j, 7) < 0.30:
					continue
				var x := -w * 0.5 + w * (i + 0.5) / m
				var l := 0.40 + 0.16 * rnd(i, j)
				for e: float in [-1.0, 1.0]:
					q.sheet("fm.straw", [PackedVector3Array([Vector3(x - 0.05, y + 0.035, 0.10), Vector3(x + 0.05, y + 0.035, 0.10)]), PackedVector3Array([Vector3(x - 0.085, y - l * 0.4, 0.10 + e * 0.10), Vector3(x + 0.085, y - l * 0.4, 0.10 + e * 0.10)]),
							PackedVector3Array([Vector3(x - 0.10, y - l, 0.10 + e * 0.08), Vector3(x + 0.10, y - l, 0.10 + e * 0.08)])], false, 1.0, true)
	return nm


## a slab on two stones
static func bench(k: Kit, l := 1.5, key := "m.chis") -> String:
	var nm := "fm_bench_%d" % int(l * 10.0)
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 80.0)
	for e: float in [-1.0, 1.0]:
		q.bx("m.gran", e * l * 0.34 - 0.13, -0.1, -0.15, e * l * 0.34 + 0.13, 0.36, 0.15, 0.02, "bt")
	q.bx(key, -l * 0.5, 0.36, -0.20, l * 0.5, 0.45, 0.20, 0.02)
	return nm


## a stone of the field, n of six; about r metres
static func stone(k: Kit, n := 0, r := 0.30, key := "m.gran") -> String:
	var nm := "fm_stone_%s_%d_%d" % [key.replace(".", ""), n, int(r * 100.0)]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 60.0 if r < 0.4 else 160.0)
	var rows: Array = []
	for j in 6:
		var a := lerpf(-0.9, PI * 0.5, j / 5.0)
		var l := PackedVector3Array()
		for i in 10:
			var t := TAU * (i % 9) / 9.0
			var u := 0.80 + 0.40 * rnd((i % 9) * 5 + j * 3, n + 17)
			l.append(Vector3(sin(t) * r * cos(a) * u * 1.15, r * (0.42 + 0.55 * sin(a)) * (0.85 + 0.2 * rnd(i % 9, n)), -cos(t) * r * cos(a) * u))
		rows.append(l)
	q.sheet(key, rows, true, -1.0)
	return nm


# ------------------------------------------------------------------ the house
## the frame of a lot, level with its threshold: +z is where its face looks
static func frame(lot: Dictionary, y := 0.0) -> Transform3D:
	var at: Array = lot["at"]
	return Transform3D(Basis(Vector3.UP, P.face(float(lot["az"]))), Vector3(at[0], y, at[1]))


static func ground_of(lot: Dictionary, x: float, zz: float) -> Vector2:
	var p := frame(lot) * Vector3(x, 0, zz)
	return V(p.x, p.z)


## where one stands before its door: [x, z, azimuth of whoever looks at the door]
static func door_of(lot: Dictionary, off := 1.15) -> Array:
	var q := ground_of(lot, float(lot.get("door", 0.0)), float(lot["d"]) * 0.5 + off)
	return [q.x, q.y, fposmod(float(lot["az"]) + 180.0, 360.0)]


## the outline of it on the ground, `by` metres larger
static func outline(lot: Dictionary, by := 0.0) -> PackedVector2Array:
	var hw := float(lot["w"]) * 0.5 + by
	var hd := float(lot["d"]) * 0.5 + by
	return PackedVector2Array([ground_of(lot, hw, -hd), ground_of(lot, -hw, -hd), ground_of(lot, -hw, hd), ground_of(lot, hw, hd)])


## how high the ground is to lie under these houses (for Vale.ground's "shape"): each stands on a level of its own, and the slope begins again a few steps from its walls.
##   var lie := Farm.levels(lots(), func(x, zz) -> float: return <the ground there by itself>)        ... {"shape": func(x, zz, y) -> float: return lie.call(x, zz, y)}
static func levels(lots: Array, by_itself: Callable, soft := 5.0) -> Callable:
	var rows: Array = []
	for lot: Dictionary in lots:
		if lot.get("level", true):
			var d := door_of(lot, 0.4)
			var xf := frame(lot).affine_inverse()
			rows.append([xf, float(lot["w"]) * 0.5 + 1.6, float(lot["d"]) * 0.5 + 1.6, float(lot.get("y", by_itself.call(d[0], d[1])))])
	return func(x: float, zz: float, y: float) -> float:
		var sum := 0.0
		var all := 0.0
		var most := 0.0
		for q: Array in rows:
			var p := (q[0] as Transform3D) * Vector3(x, 0, zz)
			var o := V(maxf(0.0, absf(p.x) - float(q[1])), maxf(0.0, absf(p.z) - float(q[2]))).length()
			if o < soft:
				var k := 1.0 - smoothstep(0.0, soft, o)
				most = maxf(most, k)
				sum += k * k * float(q[3])
				all += k * k
		return y if all < 1e-5 else lerpf(y, sum / all, most)


## the piece of a polygon's side j from t0 to t1 metres (measured at y 0), from the height y0 on up
static func _cut(p: PackedVector2Array, j: int, t0: float, t1: float, lean: float, y0: float) -> F.Slope:
	var n := p.size()
	var a := p[j]
	var b := p[(j + 1) % n]
	var e := (b - a).normalized()
	var before := (a - p[(j + n - 1) % n]).normalized()
	var after := (p[(j + 2) % n] - b).normalized()
	var out := V(-e.y, e.x)
	var c0 := (lean if e.dot(V(-before.y, before.x)) < 0.0 else -lean) if t0 < 0.01 else 0.0
	var c1 := (lean if after.dot(out) < 0.0 else -lean) if t1 > a.distance_to(b) - 0.01 else 0.0
	return F.Slope.new(a + e * (t0 + c0 * y0) - out * lean * y0, a + e * (t1 - c1 * y0) - out * lean * y0, y0, lean, c0, c1)


## which stretches of a polygon's side j have a side of the storey above standing on them: [[from, to], ...]
static func _borne(p: PackedVector2Array, j: int, up: PackedVector2Array) -> Array:
	var a := p[j]
	var b := p[(j + 1) % p.size()]
	var e := (b - a).normalized()
	var o: Array = []
	for i in up.size():
		var c := up[i]
		var d := up[(i + 1) % up.size()]
		if absf((c - a).cross(e)) < 0.02 and absf((d - a).cross(e)) < 0.02 and (d - c).dot(e) > 0.0:
			o.append([(c - a).dot(e), (d - a).dot(e)])
	o.sort()
	return o


## A HOUSE. lot: "at" [x, z], "az", "w", "d", and what else may be said of it:
##   "up"     what stands on the ground floor: "full" "left" "right" "back" "u" (the rest is a terrace), "none"; "third" the same again for a third storey
##   "seed", "y" its threshold, if not the ground's; "door" metres along its face (0 the middle); "bay" how many lights hang over the door (0 none); "deep" how far down its foot goes
##   "knock"  who answers: a line or several; "name" whose it is; "logs" 0..1; "hay" "flag" "smoke" "lid" bool; "cabin" true: its upper rooms are of logs (a style with "cabin")
## Everything a passer-by sees of a house that is shut. Returns {"fr" its frame, "y", "top" the roof's height over the threshold, "roof" polygon, "terrace" [[polygon, height], ...], "door" [x, z, azimuth]}
static func house(z: Node3D, k: Kit, g: Variant, sn: String, lot: Dictionary) -> Dictionary:
	var st: Dictionary = STYLES[sn]
	var w: float = lot["w"]
	var d: float = lot["d"]
	var seed_: int = lot.get("seed", hash(lot["at"]) & 0xffff)
	var lean: float = st["lean"]
	var dx: float = lot.get("door", 0.0)
	var foot := outline(lot)
	var lie: Vector2 = g.call("under", foot)
	var dp := door_of(lot, 0.3)
	var y: float = lot.get("y", float(g.call("at", dp[0], dp[1])) + 0.15)
	var fr := frame(lot, y)
	g.call("keep", foot, 0.35)
	var deep: float = lot.get("deep", maxf(0.5, y - lie.x + 0.45))
	var box := F.box(-w * 0.5, -d * 0.5, w * 0.5, d * 0.5)
	var up: String = lot.get("up", "left")
	var xc: float = lot.get("xc", w * lerpf(0.02, 0.16, rnd(seed_, 1)))
	var zc: float = lot.get("zc", d * lerpf(-0.10, 0.06, rnd(seed_, 2)))
	# storeys: [outline, foot, head, stuff, logs?]
	var st_: Array = [[box, -deep, H1, st["low"], false]]
	if up != "none":
		var logs_: bool = lot.get("cabin", false) and st.has("cabin")
		st_.append([plan(up, w, d, xc, zc), H1, H1 + H2, st["cabin"] if logs_ else st["up"], logs_])
		if str(lot.get("third", "")) != "":
			var q: PackedVector2Array = st_[1][0]
			st_.append([plan(lot["third"], w, d, xc, zc) if up == "full" else q, H1 + H2, H1 + H2 * 2.0, st["up"], false])
	k.push(fr)
	var out := {"fr": fr, "y": y, "terrace": [], "door": door_of(lot)}
	for i in st_.size():
		var p: PackedVector2Array = st_[i][0]
		var y0: float = st_[i][1]
		var y1: float = st_[i][2]
		var above: PackedVector2Array = st_[i + 1][0] if i + 1 < st_.size() else PackedVector2Array()
		var ln := 0.0 if st_[i][4] else lean
		if st_[i][4]:
			p = grown(p, -lean * y0)      # (logs stand plumb)
			above = PackedVector2Array()
		for j in p.size():
			var L := p[j].distance_to(p[(j + 1) % p.size()])
			var borne := _borne(p, j, above) if above.size() > 0 else []
			var t := 0.0
			var bits: Array = []
			for b: Array in borne:
				if float(b[0]) > t + 0.02:
					bits.append([t, b[0], false])
				bits.append([b[0], b[1], true])
				t = b[1]
			if t < L - 0.02:
				bits.append([t, L, false])
			for b: Array in bits:
				_side(z, k, sn, lot, seed_, i, j, _cut(p, j, b[0], b[1], ln, y0), way_of(p, j), y0, y1, b[2], st_[i], p[j] + (p[(j + 1) % p.size()] - p[j]).normalized() * float(b[0]), st_.size())
		# what one walks on up there
		var inner := grown(p, -ln * y1 - 0.30)
		var lay: Array = [inner]
		if above.size() > 0:
			lay = Geometry2D.clip_polygons(inner, grown(above, -lean * y1 + 0.01))
		for q: PackedVector2Array in lay:
			if not Geometry2D.is_polygon_clockwise(q) and absf(_area(q)) > 0.3:
				k.flat(st["roof"], q, y1 + 0.02, true)
				(out["terrace"] as Array).append([q, y1 + 0.02])
			elif absf(_area(q)) > 0.3:
				q.reverse()
				k.flat(st["roof"], q, y1 + 0.02, true)
				(out["terrace"] as Array).append([q, y1 + 0.02])
		k.sol_floor(grown(p, -ln * lerpf(maxf(0.0, y0), y1, 0.5)), y1 + 0.02, y1 - y0)
	var last: Array = st_[-1]
	var ln_ := 0.0 if last[4] else lean
	var top: PackedVector2Array = grown(last[0], -(lean * float(last[1]) if last[4] else 0.0) - ln_ * float(last[2]))
	out["roof"] = top
	out["top"] = last[2]
	_crown(z, k, sn, lot, seed_, st_, top, last[2], out)
	k.pop()
	_answer(z, sn, lot, fr, seed_, out)
	return out


static func _area(p: PackedVector2Array) -> float:
	var a := 0.0
	for i in p.size():
		a += p[i].cross(p[(i + 1) % p.size()])
	return a * 0.5


static func way_of(p: PackedVector2Array, j: int) -> String:
	var e := (p[(j + 1) % p.size()] - p[j]).normalized()
	var m := V(-e.y, e.x)
	return "f" if m.y > 0.7 else ("b" if m.y < -0.7 else ("r" if m.x > 0.0 else "l"))


## one piece of one side of one storey. a: where it begins (at y 0, in the house's metres); borne: another storey stands on it
static func _side(z: Node3D, k: Kit, sn: String, lot: Dictionary, seed_: int, i: int, j: int, run: F.Slope, side: String, y0: float, y1: float, borne: bool, sto: Array, a: Vector2, n: int) -> void:
	var st: Dictionary = STYLES[sn]
	var key: String = sto[3]
	var L := run.L
	var top := y1 if borne else y1 + PAR
	var d: float = lot["d"]
	var dx: float = lot.get("door", 0.0)
	var ops: Array = []
	var lit := func(q: int) -> bool: return rnd(seed_ + q, 40 + i) < float(lot.get("lit", 0.55))
	var front := side == "f" and absf(a.y - d * 0.5) < 0.25      # (the house's own face, not the wall of its terrace)
	# where the door is on this piece
	var ds := dx - run.a.x if side == "f" else INF
	if i == 0:
		if front:
			if ds > 0.7 and ds < L - 0.7:
				ops.append(door_op(ds))
				if not lot.get("open", false):
					k.put(door(k, sn, seed_ % 2), run.on(ds, 0.0))
			for s: float in [ds - 2.5, ds + 2.5, ds + 4.6, ds - 4.6]:
				if s > 0.8 and s < L - 0.8 and rnd(seed_ + int(s * 3.0), 3) < 0.75:
					ops.append(slit(s, 1.30))
		else:
			for q in int(L / 3.4):
				if rnd(seed_ + 7 * q + j, 5) < (0.55 if side != "b" else 0.3):
					ops.append(slit((q + 0.5) * L / int(L / 3.4), 1.35 + 0.2 * rnd(q, seed_)))
	if sto[4]:
		_cabin(k, st, key, run, y0, top if not borne else y1, borne)
	else:
		M.wall(k, key, run, 0.42, y0, top, ops, {"solid": false, "revkey": key})
	if i > 0:
		var h := y0 + 0.78
		var size := "m"
		if front:
			var bay_n: int = lot.get("bay", 0 if L < 3.4 else (3 if L < 4.6 else (4 if L < 6.4 else 5)))
			if bay_n > 0 and i == 1 and L > bay_n * 0.62 + 0.7:
				var bw := bay_n * 0.31 + 0.55
				var s := clampf(ds if ds > 0.0 and ds < L else L * 0.5, bw, L - bw)
				var bf := run.on(s, y0 + 0.30, 0.0)
				bf.basis = Basis(run.e, Vector3.UP, run.m)
				k.put(bay(k, sn, bay_n, lit.call(1)), bf)
				for q: Array in [[s - bw - 0.75, 2], [s + bw + 0.75, 3], [s - bw - 2.6, 4], [s + bw + 2.6, 5]]:
					if float(q[0]) > 0.95 and float(q[0]) < L - 0.95:
						k.put(win(k, sn, "m", lit.call(q[1])), run.on(q[0], h))
			else:
				var m := maxi(1, int(L / 2.1))
				for q in m:
					if L > 1.9:
						k.put(win(k, sn, "l" if i > 1 or L / m > 2.6 else "m", lit.call(10 + q)), run.on((q + 0.5) * L / m, h))
		elif side == "f" and L > 2.4:      # (the wall of the terrace: a door, and a window beside it)
			k.put(door(k, sn, 1 + seed_ % 2), Transform3D(run.on(0.95, y0 + 0.03, -0.30).basis, run.p(0.95, y0 + 0.03, -0.30)))
			k.put(win(k, sn, "l" if L > 3.4 else "m", lit.call(20)), run.on(minf(L - 1.1, 0.95 + 1.9), h))
		elif side == "b":
			for q in int(L / 3.6):
				if rnd(seed_ + q, 6 + i) < 0.4:
					k.put(win(k, sn, "s", lit.call(30 + q)), run.on((q + 0.5) * L / int(L / 3.6), h + 0.35))
		elif L > 2.2:
			var m := int(L / 2.7)
			for q in maxi(1, m):
				if rnd(seed_ + 3 * q + j, 8 + i) < 0.72:
					k.put(win(k, sn, "m", lit.call(24 + q + j)), run.on((q + 0.5) * L / maxi(1, m), h))
	if not borne:
		_rim(k, st, run, key, y1, top)
	elif i == 0 and str(sto[3]) != str(st["up"]):
		P.strip(k, st["rim"], run, y1 - 0.05, y1 + 0.03, 0.055)      # (flat stones, where the one stuff ends and the other begins)


static func slit(s: float, y: float) -> Dictionary:
	return {"s": s, "w": 0.17, "h": 0.46, "y": y, "deep": 0.36, "fill": "o.dark", "fill_d": 0.34}


## the head of a wall: its inner side, a painted line, slabs
static func _rim(k: Kit, st: Dictionary, run: F.Slope, key: String, y1: float, top: float) -> void:
	var L := run.L
	var was := run.full
	if str(st["line"]) != "":
		P.strip(k, st["line"], run, top - 0.27, top - 0.045, 0.014)
	run.full = true
	k.quad(key, run.p(0.0, y1 - 0.05, 0.30), run.p(L, y1 - 0.05, 0.30), run.p(L, top, 0.30), run.p(0.0, top, 0.30), -run.m)
	var o := -0.10
	var i := 0.36
	M.q4(k, st["rim"], [run.p(0.0, top + 0.045, o), run.p(L, top + 0.045, o), run.p(L, top + 0.075, i), run.p(0.0, top + 0.075, i)], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [V(0, 0), V(L, 0), V(L, 0.46), V(0, 0.46)])
	for q: Array in [[o, run.m, 0.045], [i, -run.m, 0.075]]:
		k.quad(st["rim"], run.p(0.0, top - 0.02, q[0]), run.p(L, top - 0.02, q[0]), run.p(L, top + float(q[2]), q[0]), run.p(0.0, top + float(q[2]), q[0]), q[1])
	k.quad(st["rim"], run.p(0.0, top - 0.02, o), run.p(L, top - 0.02, o), run.p(L, top - 0.02, 0.0), run.p(0.0, top - 0.02, 0.0), Vector3.DOWN)
	for e: float in [0.0, L]:      # (where it was cut off against the storey above)
		if (run.c0 if e == 0.0 else run.c1) == 0.0:
			k.face(st["rim"], PackedVector3Array([run.p(e, top - 0.02, o), run.p(e, top + 0.045, o), run.p(e, top + 0.075, i), run.p(e, top - 0.02, i)]), run.e * (1.0 if e > 0.0 else -1.0))
	run.full = was


const LOG := 0.115                     # half a log


static func _cabin(k: Kit, st: Dictionary, key: String, run: F.Slope, y0: float, y1: float, _borne_: bool) -> void:
	log_wall(k, st, key, run, y0, y1)


## a wall of logs laid one on another, their ends crossing at the corners, sawn off and painted white. ops: what is open in it: {"s", "w", "h", "y"} (y over the run's own zero)
static func log_wall(k: Kit, _st: Dictionary, key: String, run: F.Slope, y0: float, y1: float, ops := []) -> void:
	var r := LOG
	var xs := [0.0, run.L]
	for q: Dictionary in ops:
		xs.append(float(q["s"]) - float(q["w"]) * 0.5)
		xs.append(float(q["s"]) + float(q["w"]) * 0.5)
	xs.sort()
	for i in xs.size() - 1:
		var s0: float = xs[i]
		var s1: float = xs[i + 1]
		if s1 - s0 < 0.02:
			continue
		var at := y0
		var holes: Array = []
		for q: Dictionary in ops:
			if absf((s0 + s1) * 0.5 - float(q["s"])) < float(q["w"]) * 0.5:
				holes.append([float(q["y"]), float(q["y"]) + float(q["h"])])
		holes.sort()
		for h: Array in holes:
			_log_rows(k, key, run, s0, s1, at, h[0], y0)
			at = h[1]
		_log_rows(k, key, run, s0, s1, at, y1, y0)
	if not k.has_part("fm_logend_" + key):
		var p := k.part("fm_logend_" + key, 120.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		p.lathe(key, PackedVector2Array([V(0.105, 0.0), V(0.105, 0.30)]), 9)
		p.pop()
		p.lathe_z("fm.chalk", Vector3(0, 0, 0.30), 0.105, 0.0, 9)
	var n := int((y1 - y0) / (2.0 * r)) + 1
	for e: float in [0.0, run.L]:
		if (run.k0 if e == 0.0 else run.k1) >= 0.0:
			for j in n - 1:
				var side := -1.0 if e == 0.0 else 1.0
				var c := run.p(e, y0 + 2.0 * r * j + r * (1.0 if e == 0.0 else 1.98), 0.06) - run.e * side * 0.10
				if c.y < y1:
					k.put("fm_logend_" + key, Transform3D(Basis(Vector3.UP.cross(run.e * side), Vector3.UP, run.e * side), c))


## the logs of it between two heights, laid from y0 up
static func _log_rows(k: Kit, key: String, run: F.Slope, s0: float, s1: float, ya: float, yb: float, y0: float) -> void:
	if yb - ya < 0.01:
		return
	var r := LOG
	var rows: Array = []
	var ys := [ya]
	for j in range(int((ya - y0) / (2.0 * r)), int((yb - y0) / (2.0 * r)) + 1):
		for q in 5:
			var a := PI * (0.06 + 0.88 * q / 4.0)
			var y := y0 + 2.0 * r * j + r - r * cos(a)
			if y > ya + 0.004 and y < yb - 0.004:
				ys.append(y)
	ys.append(yb)
	ys.reverse()
	for y: float in ys:
		var u := fposmod((y - y0) / (2.0 * r), 1.0)      # how high up its own log
		var out := 0.055 * sqrt(maxf(0.0, 1.0 - pow(2.0 * u - 1.0, 2.0)))
		rows.append(PackedVector3Array([run.p(s0, y, -out), run.p(s1, y, -out)]))
	var d: Vector3 = ((rows[0][1] as Vector3) - (rows[0][0] as Vector3)).cross((rows[1][0] as Vector3) - (rows[0][0] as Vector3))
	k.sheet(key, rows, false, 1.0 if d.dot(run.m) > 0.0 else -1.0)


## what is on top of it
static func _crown(z: Node3D, k: Kit, sn: String, lot: Dictionary, seed_: int, _sto: Array, top: PackedVector2Array, y: float, out: Dictionary) -> void:
	var st: Dictionary = STYLES[sn]
	var yr := y + PAR + 0.07
	# firewood along the edge: a year's, stacked to dry, and never less than half of it burnt
	var much: float = lot.get("logs", lerpf(0.35, 1.0, rnd(seed_, 21)))
	for j in top.size():
		var a := top[j]
		var b := top[(j + 1) % top.size()]
		var e := (b - a).normalized()
		var L := a.distance_to(b)
		var m := V(-e.y, e.x)
		var n := int((L - 0.9) / 1.62)
		for i in n:
			if rnd(seed_ + i + 9 * j, 22) < much * (0.95 if way_of(top, j) != "f" else 0.5):
				var c := a + e * (L * 0.5 + (i - (n - 1) * 0.5) * 1.62) - m * 0.34
				k.put(logs(k, 1.6, 2 + int(2.6 * rnd(i, seed_ + j)), (seed_ + i) % 3), Transform3D(Basis(Vector3(e.x, 0, e.y), Vector3.UP, Vector3(m.x, 0, m.y)), Vector3(c.x, yr, c.y)))
	if st.get("horns", false):      # white stones at the corners
		for j in top.size():
			var e := (top[(j + 1) % top.size()] - top[j]).normalized()
			var before := (top[j] - top[(j + top.size() - 1) % top.size()]).normalized()
			if e.dot(V(-before.y, before.x)) < 0.0:
				var c := top[j] + e * 0.20 - V(-e.y, e.x) * 0.20
				k.taper(st["up"], F.box(c.x - 0.24, c.y - 0.24, c.x + 0.24, c.y + 0.24), yr - 0.05, F.box(c.x - 0.15, c.y - 0.15, c.x + 0.15, c.y + 0.15), yr + 0.42)
				k.put(stone(k, (seed_ + j) % 4, 0.17, "fm.chalk"), Transform3D(Basis(Vector3.UP, seed_ + j), Vector3(c.x, yr + 0.38, c.y)))
	var mid := V(0, 0)
	for q in top:
		mid += q / top.size()
	if lot.get("flag", rnd(seed_, 23) < 0.45):
		var c := top[1] + (mid - top[1]).normalized() * 0.55
		k.put(flag(k, 3.4 + 0.9 * int(3.0 * rnd(seed_, 24)), "c.white" if rnd(seed_, 25) < 0.75 else "c.maro"), Transform3D(Basis(Vector3.UP, TAU * rnd(seed_, 26)), Vector3(c.x, y, c.y)))
	if lot.get("hay", rnd(seed_, 27) < 0.4):
		var c := mid.lerp(top[0], 0.45)
		k.put(hay(k, seed_ % 3, 0.95, "fm.straw"), Transform3D(Basis(Vector3.UP, seed_), Vector3(c.x, y + 0.01, c.y)))
	if lot.get("lid", false) and str(st.get("lid", "")) != "":
		gable(k, st, top, y, str(st["lid"]), float(lot.get("pitch", 0.30)))
	# the smoke's own hole, with a slab over it
	var c := mid.lerp(top[2 % top.size()], 0.30)
	k.bx("m.gran", c.x - 0.24, y - 0.02, c.y - 0.24, c.x + 0.24, y + 0.52, c.y + 0.24, 0.02, "b")
	for e: float in [-1.0, 1.0]:
		k.bx("m.gran", c.x + e * 0.17 - 0.06, y + 0.52, c.y - 0.2, c.x + e * 0.17 + 0.06, y + 0.66, c.y + 0.2, 0.0, "tb")
	k.bx("m.chis", c.x - 0.31, y + 0.66, c.y - 0.31, c.x + 0.31, y + 0.73, c.y + 0.31, 0.015)
	out["chimney"] = (out["fr"] as Transform3D) * Vector3(c.x, y + 0.70, c.y)
	if lot.get("smoke", rnd(seed_, 28) < 0.35):
		smoke(z, k, Vector3(c.x, y + 0.66, c.y), seed_)
	# and on the terraces: a ladder to the roof, pots, somebody's hay
	for i in (out["terrace"] as Array).size() - 1:
		var t: PackedVector2Array = out["terrace"][i][0]
		var ty: float = out["terrace"][i][1]
		var tm := V(0, 0)
		for q in t:
			tm += q / t.size()
		k.put(hay(k, (seed_ + i) % 3, 0.75, "fm.straw"), Transform3D(Basis(Vector3.UP, seed_ * 0.7), Vector3(tm.x + 0.9, ty, tm.y + 0.2)))
		k.put(ladder(k, H2 + 0.9), Transform3D(Basis(Vector3.UP, 0.12), Vector3(tm.x - 0.7, ty, _back_of(t) + 0.95)))


static func _back_of(p: PackedVector2Array) -> float:
	var o := INF
	for q in p:
		o = minf(o, q.y)
	return o


## a roof on posts over the flat one: shingles with stones on them, reeds, slates. pitch: how much it rises for a metre
static func gable(k: Kit, st: Dictionary, top: PackedVector2Array, y: float, key: String, pitch: float) -> void:
	var b := Rect2(top[0], Vector2.ZERO)
	for q in top:
		b = b.expand(q)
	var over := 0.95
	var x0 := b.position.x - over
	var x1 := b.end.x + over
	var c := b.get_center()
	var hw := b.size.y * 0.5 + over
	var ye := y + PAR + 0.42                 # the eaves
	var yr := ye + hw * pitch                # the ridge
	var t := 0.09 if key != "fm.reeds" else 0.34
	var n := Vector3(0, hw, hw * pitch).normalized()
	for e: float in [-1.0, 1.0]:
		var nn := Vector3(0, n.y, n.z * e)
		var a := Vector3(x0, ye, c.y + e * hw)
		var q := Vector3(x1, ye, c.y + e * hw)
		var r0 := Vector3(x0, yr, c.y)
		var r1 := Vector3(x1, yr, c.y)
		var up := Vector3(0, t / nn.y, 0)
		var sl := (r0 - a).length()
		M.q4(k, key, [a + up, q + up, r1 + up, r0 + up], [nn, nn, nn, nn], [V(0, 0), V(x1 - x0, 0), V(x1 - x0, -sl), V(0, -sl)])
		M.q4(k, st["wood"], [a, q, r1, r0], [-nn, -nn, -nn, -nn], [V(0, 0), V(x1 - x0, 0), V(x1 - x0, -sl), V(0, -sl)])
		k.quad(key if key == "fm.reeds" else st["dark"], a, q, q + up, a + up, Vector3(0, 0, e))
		for x: float in [x0, x1]:
			k.quad(key if key == "fm.reeds" else st["dark"], Vector3(x, ye, c.y + e * hw), Vector3(x, yr, c.y), Vector3(x, yr, c.y) + up, Vector3(x, ye, c.y + e * hw) + up, Vector3(signf(x - c.x), 0, 0))
		# what holds it down: laths, and stones on them
		if key != "fm.reeds":
			for j in 3:
				var f := 0.16 + 0.32 * j
				var m := a.lerp(r0, f) + up * 1.0
				k.bx(st["dark"], x0 + 0.05, m.y, m.z - 0.045, x1 - 0.05, m.y + 0.055, m.z + 0.045, 0.0, "b")
				var cnt := int((x1 - x0) / 1.15)
				for i in cnt:
					k.put(stone(k, (i + j) % 4, 0.16), Transform3D(Basis(Vector3.UP, i * 2.1 + j), Vector3(x0 + 0.6 + 1.15 * i + 0.3 * rnd(i, j), m.y + 0.03 - pitch * 0.12, m.z + e * 0.12)))
		# rafters' ends and the plate they lie on
		for j in int((x1 - x0) / 0.9):
			var x := x0 + 0.5 + 0.9 * j
			k.tube(st["wood"], PackedVector3Array([Vector3(x, ye - 0.05, c.y + e * (hw - 0.06)), Vector3(x, yr - 0.07, c.y)]), 0.045, 5, true)
	for q: Vector2 in [V(b.position.x + 0.3, b.position.y + 0.3), V(b.end.x - 0.3, b.position.y + 0.3), V(b.position.x + 0.3, b.end.y - 0.3), V(b.end.x - 0.3, b.end.y - 0.3), V(b.position.x + 0.3, c.y), V(b.end.x - 0.3, c.y)]:
		var h := ye + (hw - absf(q.y - c.y)) * pitch - 0.05
		var on := y if Geometry2D.is_point_in_polygon(q, top) else y - H2      # (over a terrace they come down to it)
		k.bx(st["wood"], q.x - 0.07, on, q.y - 0.07, q.x + 0.07, h, q.y + 0.07, 0.0, "b")
	for zz: float in [b.position.y + 0.3, c.y, b.end.y - 0.3]:
		var h := ye + (hw - absf(zz - c.y)) * pitch - 0.05
		k.bx(st["wood"], x0 + 0.25, h - 0.13, zz - 0.06, x1 - 0.25, h, zz + 0.06, 0.0, "")


# ------------------------------------------------------------------ smoke
static func smoke(z: Node3D, k: Kit, at: Vector3, seed_: int) -> void:
	var nm := "fm_smoke"
	if not k.has_part(nm):
		var q := k.part(nm, 0.0)
		k.shadeless(nm)
		var b := q.buf("fm.smoke")
		var n := 14
		for i in n + 1:      # (a ribbon: which way its breadth goes the shader says)
			for e in 2:
				b.v.append(Vector3(0, 9.0 * i / n, 0))
				b.n.append(Vector3.BACK)
				b.t.append_array(PackedFloat32Array([1, 0, 0, 1]))
				b.u.append(V(e, float(i) / n))
		for i in n:
			b.i.append_array(PackedInt32Array([2 * i, 2 * i + 2, 2 * i + 1, 2 * i + 1, 2 * i + 2, 2 * i + 3]))
	k.put(nm, Transform3D(Basis(Vector3.UP, TAU * rnd(seed_, 31)), at))


# ------------------------------------------------------------------ somebody at home
## what is said through a shut door, if the hamlet has nothing of its own
const KNOCKS := ["\"In a minute.\" It is said with great conviction. Nobody comes.", "Something with four feet comes to the other side of the door, listens, and goes away again.", "\"He is in the field.\" A pause. \"So am I.\"",
	"A bolt is drawn, thought about, and pushed back.", "\"Is it about the well?\"", "Someone inside stops singing.", "\"It is open!\" It is not.", "The door is opened a hand's breadth. A bowl of dried apricots is held out, and when one has taken one it is shut again."]
const KNOCKS_NIGHT := ["Somebody turns over in bed, loudly.", "\"Is it on fire?\" ... \"Then in the morning.\"", "A light goes on, and out."]


static func _answer(z: Node3D, sn: String, lot: Dictionary, fr: Transform3D, seed_: int, _out: Dictionary) -> void:
	if lot.has("knock") and not (lot["knock"] is String or lot["knock"] is Array) or lot.get("open", false):
		return
	var host: Node = z.get("host")
	var said: Array = lot["knock"] if lot.get("knock") is Array else ([lot["knock"]] if lot.has("knock") else [KNOCKS[seed_ % KNOCKS.size()]])
	var whose: String = lot.get("name", "A door")
	var dx: float = lot.get("door", 0.0)
	var at := fr * Vector3(dx + 0.30, 1.05, float(lot["d"]) * 0.5 - 0.15)
	var mark := {"n": 0, "until": 0.0}
	var b := AABB(fr * Vector3(dx - DW * 0.5, 0.0, float(lot["d"]) * 0.5 - 0.34), Vector3.ZERO)
	for q: Vector3 in [Vector3(DW * 0.5, 0.0, -0.34), Vector3(-DW * 0.5, DH, 0.02), Vector3(DW * 0.5, DH, 0.02)]:
		b = b.expand(fr * Vector3(dx + q.x, q.y, float(lot["d"]) * 0.5 + q.z))
	z.call("use", at, "Knock", func() -> void:
		host.call("sound", "knock", z.global_transform * at)
		var h: float = host.get("sim_hour")
		if h > 21.0 or h < 4.5:
			host.call("toast", whose, KNOCKS_NIGHT[(seed_ + int(mark["n"])) % KNOCKS_NIGHT.size()])
		else:
			host.call("toast", whose, said[int(mark["n"]) % said.size()])
		mark["n"] = int(mark["n"]) + 1,
		{"id": "knock_%s_%d" % [sn, seed_], "name": whose, "sub": "shut", "reach": 1.9, "toward": fr.basis.z, "box": [b.position.x, b.position.y, b.position.z, b.end.x, b.end.y, b.end.z]})


# ------------------------------------------------------------------ between the houses. (all of these in the zone's own metres: call them with nothing pushed)
static func _along(line: PackedVector2Array, each: float) -> PackedVector2Array:
	var o := PackedVector2Array([line[0]])
	for i in line.size() - 1:
		var n := maxi(1, ceili(line[i].distance_to(line[i + 1]) / each))
		for j in n:
			o.append(line[i].lerp(line[i + 1], (j + 1.0) / n))
	return o


## which way is left of a line at its point i (its two sides' mean, stretched so that an edge beside it keeps its distance)
static func _left(line: PackedVector2Array, i: int) -> Vector2:
	var a := (line[i] - line[maxi(0, i - 1)]).normalized()
	var b := (line[mini(line.size() - 1, i + 1)] - line[i]).normalized()
	if a == Vector2.ZERO:
		a = b
	if b == Vector2.ZERO:
		b = a
	var n := V(a.y, -a.x) + V(b.y, -b.x)
	return n / maxf(0.5, n.length_squared() * 0.5)


## A WALL OF LOOSE STONES along a line, up and down with the ground. o: "h" 1.05, "t" 0.52 at its foot, "key", "cope" "m.gran" ("" none), "solid" true, "deep" 0.3,
## "gaps" [[from, to], ...] metres along it, "level" true: its head runs level from point to point of the line instead of with the ground
static func dry(k: Kit, g: Variant, line: PackedVector2Array, o := {}) -> void:
	var h: float = o.get("h", 1.05)
	var t: float = o.get("t", 0.52)
	var key: String = o.get("key", "fm.dry")
	var deep: float = o.get("deep", 0.30)
	var cope: String = o.get("cope", "m.gran")
	var p := _along(line, 1.6)
	var hi := PackedFloat32Array()
	var lo := PackedFloat32Array()
	var acc := PackedFloat32Array([0.0])
	for i in p.size():
		var y: float = g.call("at", p[i].x, p[i].y)
		lo.append(y - deep)
		hi.append(y + h + 0.05 * sin(i * 1.7 + p[0].x))
		if i > 0:
			acc.append(acc[-1] + p[i].distance_to(p[i - 1]))
	g.call("keep", _ribbon(p, t * 0.5 + 0.1), 0.05)
	var open := func(s: float) -> bool:
		for q: Array in o.get("gaps", []):
			if s > float(q[0]) and s < float(q[1]):
				return true
		return false
	for i in p.size() - 1:
		if open.call((acc[i] + acc[i + 1]) * 0.5):
			continue
		var n0 := _left(p, i)
		var n1 := _left(p, i + 1)
		var e3 := Vector3(p[i + 1].x - p[i].x, 0, p[i + 1].y - p[i].y).normalized()
		var ends: Array = [i == 0 or open.call((acc[i] + acc[i - 1]) * 0.5), i == p.size() - 2 or open.call((acc[i + 1] + acc[mini(i + 2, p.size() - 1)]) * 0.5)]
		for s: float in [1.0, -1.0]:
			var f := t * 0.5 * s
			var c := t * 0.34 * s
			var a0 := p[i] + n0 * f
			var a1 := p[i + 1] + n1 * f
			var b0 := p[i] + n0 * c
			var b1 := p[i + 1] + n1 * c
			var nn := Vector3(n0.x + n1.x, 0.18, n0.y + n1.y) * Vector3(s, 1, s)
			nn = nn.normalized()
			M.q4(k, key, [Vector3(a0.x, lo[i], a0.y), Vector3(a1.x, lo[i + 1], a1.y), Vector3(b1.x, hi[i + 1], b1.y), Vector3(b0.x, hi[i], b0.y)], [nn, nn, nn, nn],
					[V(acc[i] * s, -lo[i]), V(acc[i + 1] * s, -lo[i + 1]), V(acc[i + 1] * s, -hi[i + 1]), V(acc[i] * s, -hi[i])])
		for e in 2:
			if ends[e]:
				var q := p[i + e]
				var n := n0 if e == 0 else n1
				var y0 := lo[i + e]
				var y1 := hi[i + e]
				k.quad(key, Vector3(q.x + n.x * t * 0.5, y0, q.y + n.y * t * 0.5), Vector3(q.x - n.x * t * 0.5, y0, q.y - n.y * t * 0.5), Vector3(q.x - n.x * t * 0.34, y1, q.y - n.y * t * 0.34), Vector3(q.x + n.x * t * 0.34, y1, q.y + n.y * t * 0.34),
						e3 * (-1.0 if e == 0 else 1.0))
		# slabs on its head, no two alike; without them a line of rounded stones
		var len_ := p[i].distance_to(p[i + 1])
		var m := (p[i] + p[i + 1]) * 0.5
		var my := (hi[i] + hi[i + 1]) * 0.5
		var tilt := atan2(hi[i + 1] - hi[i], len_)
		var b := Basis(e3, Vector3.UP, e3.cross(Vector3.UP)) * Basis(Vector3(0, 0, 1), tilt)
		if cope != "":
			k.put(_cope(k, cope, (i * 7 + int(absf(p[0].x))) % 4, t * 0.68), Transform3D(b.scaled_local(Vector3(len_ / 1.6, 1, 1)), Vector3(m.x, my - 0.02, m.y)))
		else:
			M.q4(k, key, [Vector3(p[i].x + n0.x * t * 0.34, hi[i], p[i].y + n0.y * t * 0.34), Vector3(p[i + 1].x + n1.x * t * 0.34, hi[i + 1], p[i + 1].y + n1.y * t * 0.34), Vector3(p[i + 1].x - n1.x * t * 0.34, hi[i + 1], p[i + 1].y - n1.y * t * 0.34),
					Vector3(p[i].x - n0.x * t * 0.34, hi[i], p[i].y - n0.y * t * 0.34)], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [V(acc[i], 0), V(acc[i + 1], 0), V(acc[i + 1], t * 0.68), V(acc[i], t * 0.68)])
		if o.get("solid", true):
			k.push(Transform3D(b, Vector3(m.x, my, m.y)))
			k.sol_box(-len_ * 0.5 - 0.02, minf(lo[i], lo[i + 1]) - my, -t * 0.5, len_ * 0.5 + 0.02, 0.06 if cope != "" else 0.0, t * 0.5)
			k.pop()


static func _ribbon(p: PackedVector2Array, half: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in p.size():
		o.append(p[i] + _left(p, i) * half)
	for i in range(p.size() - 1, -1, -1):
		o.append(p[i] - _left(p, i) * half)
	return o


static func _cope(k: Kit, key: String, n: int, t: float) -> String:
	var nm := "fm_cope_%s_%d_%d" % [key.replace(".", ""), n, int(t * 100.0)]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 95.0)
	var x := -0.8
	var j := 0
	while x < 0.79:
		var l := minf(0.8 - x, 0.30 + 0.38 * rnd(j, n + 51))
		if 0.8 - x - l < 0.14:
			l = 0.8 - x
		var h := 0.055 + 0.05 * rnd(j, n + 52)
		var o := t * 0.5 + 0.02 + 0.06 * rnd(j, n + 53)
		var sh := 0.03 * (rnd(j, n + 54) - 0.5)
		q.bx(key, x + 0.006, 0.0, -o + sh, x + l - 0.006, h, o + sh, 0.014, "")
		x += l
		j += 1
	return nm


## A GATE in a wall: two posts, a lintel, slabs on it. az: which way whoever goes out looks. o: "w" 1.5, "h" 2.25, "leaf" true (it stands open), "flag" true
static func gate(k: Kit, g: Variant, sn: String, at: Vector2, az: float, o := {}) -> void:
	var st: Dictionary = STYLES[sn]
	var w: float = float(o.get("w", 1.5)) * 0.5
	var h: float = o.get("h", 2.25)
	var fr := Transform3D(Basis(Vector3.UP, P.face(az)), Vector3(at.x, float(g.call("at", at.x, at.y)), at.y))
	k.push(fr)
	for e: float in [-1.0, 1.0]:
		var x0 := e * w if e > 0.0 else e * w - 0.55
		k.taper(st["low"], F.box(x0, -0.32, x0 + 0.55, 0.32), -0.5, F.box(x0 + 0.03, -0.29, x0 + 0.52, 0.29), h)
		k.sol_box(x0, -0.5, -0.32, x0 + 0.55, h, 0.32)
	k.bx(st["dark"], -w - 0.62, h, -0.24, w + 0.62, h + 0.17, 0.24, 0.0, "")
	for i in int((2.0 * w + 1.0) / 0.24) + 1:
		k.bx(st["ends"][0], -w - 0.5 + 0.24 * i - 0.04, h + 0.17, -0.36, -w - 0.5 + 0.24 * i + 0.04, h + 0.25, 0.36, 0.0, "b")
	k.bx(st["rim"], -w - 0.72, h + 0.25, -0.46, w + 0.72, h + 0.33, 0.46, 0.015, "")
	k.bx(st["rim"], -w - 0.55, h + 0.33, -0.26, w + 0.55, h + 0.42, 0.26, 0.02, "b")
	k.sol_box(-w - 0.62, h, -0.3, w + 0.62, h + 0.4, 0.3)
	if o.get("leaf", true):
		var b := Basis(Vector3.UP, deg_to_rad(96.0))
		k.push(Transform3D(b, Vector3(-w + 0.02, 0, -0.20)))
		var lw := 2.0 * w - 0.06
		for i in 5:
			k.bx("m.plank", lw * i / 5.0 + 0.006, 0.07, -0.025, lw * (i + 1.0) / 5.0 - 0.006, h - 0.1, 0.025, 0.0, "")
		for y: float in [0.45, h - 0.55]:
			k.bx(st["dark"], 0.0, y, 0.025, lw, y + 0.13, 0.075, 0.0, "")
		k.sol_box(0.0, 0.0, -0.06, lw, h - 0.1, 0.08)
		k.pop()
	k.pop()


## a yard before a house: a wall round it with a gate. out: how far it goes out before the house's face; o: "gate" metres along its front, "h", "side" how far it stands out beyond the house's ends
static func court(k: Kit, g: Variant, sn: String, lot: Dictionary, out: float, o := {}) -> void:
	var hw := float(lot["w"]) * 0.5
	var z1 := float(lot["d"]) * 0.5
	var sd: float = o.get("side", 0.0)
	var gx: float = o.get("gate", 0.0)
	var h: float = o.get("h", 1.55)
	var st: Dictionary = STYLES[sn]
	var a := PackedVector2Array([ground_of(lot, -hw + 0.3, z1 - 0.2), ground_of(lot, -hw - sd + 0.3, z1 + (0.6 if sd > 0.0 else 0.0)), ground_of(lot, -hw - sd + 0.3, z1 + out), ground_of(lot, gx - 1.05, z1 + out)])
	var b := PackedVector2Array([ground_of(lot, gx + 1.05, z1 + out), ground_of(lot, hw + sd - 0.3, z1 + out), ground_of(lot, hw + sd - 0.3, z1 + (0.6 if sd > 0.0 else 0.0)), ground_of(lot, hw - 0.3, z1 - 0.2)])
	for q: PackedVector2Array in [a, b]:
		dry(k, g, q, {"h": h, "key": st["low"], "cope": st["rim"], "t": 0.50})
	gate(k, g, sn, ground_of(lot, gx, z1 + out), float(lot["az"]))
	g.call("yard", PackedVector2Array([ground_of(lot, -hw - sd + 0.5, z1), ground_of(lot, -hw - sd + 0.5, z1 + out), ground_of(lot, hw + sd - 0.5, z1 + out), ground_of(lot, hw + sd - 0.5, z1)]), 0.92)
	g.call("tread", PackedVector2Array([ground_of(lot, gx, z1 + out - 0.5), ground_of(lot, gx, z1 + out + 1.8)]), 0.9)


## A STREET with stones laid in it: `line`, as wide as twice `half`. o: "key", "kerb" key ("" none), "crown" how much higher its middle is, "gutter" true: a channel down its middle instead
static func paved(k: Kit, g: Variant, line: PackedVector2Array, half: float, o := {}) -> void:
	var key: String = o.get("key", "fm.cobble")
	var kerb: String = o.get("kerb", "m.gran")
	var p := _along(line, 1.0)
	var crown: float = o.get("crown", 0.05)
	var cols := [-1.0, -0.72, -0.36, 0.0, 0.36, 0.72, 1.0]
	var rows: Array = []
	var edge: Array = [PackedVector3Array(), PackedVector3Array()]
	for i in p.size():
		var n := _left(p, i)
		var row := PackedVector3Array()
		for c: float in cols:
			var q := p[i] + n * half * c
			row.append(Vector3(q.x, float(g.call("at", q.x, q.y)) + 0.05 + (crown * (1.0 - c * c) if not o.get("gutter", false) else 0.05 * absf(c)), q.y))
		rows.append(row)
		(edge[0] as PackedVector3Array).append(row[0])
		(edge[1] as PackedVector3Array).append(row[cols.size() - 1])
	var a0: Vector3 = rows[0][0]
	var up := ((rows[0][1] as Vector3) - a0).cross((rows[1][0] as Vector3) - a0).y
	k.sheet(key, rows, false, 1.0 if up > 0.0 else -1.0)
	g.call("keep", _ribbon(p, half + 0.1), 0.05)
	g.call("tread", line, half + 0.5, 0.8)
	if kerb != "":
		for e in 2:
			var l: PackedVector3Array = edge[e]
			for i in l.size() - 1:
				var d := l[i + 1] - l[i]
				if rnd(i, 61 + e) < 0.10:
					continue
				var x := d.normalized()
				k.put(_kerb(k, kerb, (i + e) % 3), Transform3D(Basis(x, x.cross(Vector3.UP).normalized().cross(x), x.cross(Vector3.UP).normalized()), (l[i] + l[i + 1]) * 0.5))


static func _kerb(k: Kit, key: String, n: int) -> String:
	var nm := "fm_kerb_%s_%d" % [key.replace(".", ""), n]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 80.0)
	var x := -0.5
	for j in 2 + n % 2:
		var l := (0.5 - x) / (2 + n % 2 - j) * (0.8 + 0.4 * rnd(j, n))
		if j == 1 + n % 2:
			l = 0.5 - x
		q.bx(key, x + 0.008, -0.16, -0.11, x + l - 0.008, 0.045 + 0.035 * rnd(j, n + 4), 0.11, 0.018, "b")
		x += l
	return nm


## A FIELD on the slope as it lies: tilled ground in rows, and what comes up in them. o: "crop" "barley" "greens" "bare" "stubble", "az" which way its rows run, "wall" height of a dry wall round it (0 none),
## "each" metres between two rows of green (0.42)
static func field(k: Kit, g: Variant, poly: PackedVector2Array, o := {}) -> void:
	g.call("field", poly)
	g.call("keep", poly, 0.1)
	var crop: String = o.get("crop", "barley")
	if float(o.get("wall", 0.0)) > 0.0:
		var l := poly.duplicate()
		l.append(poly[0])
		dry(k, g, l, {"h": o["wall"], "gaps": o.get("gaps", []), "t": 0.45, "key": o.get("key", "fm.dry"), "cope": o.get("cope", "")})
	if crop == "bare":
		return
	_sow(k, func(x: float, zz: float) -> float: return g.call("at", x, zz), poly, crop, float(o.get("az", 0.0)), 0.9)


## the same, dug level into a slope: y its height (left out: that of its upper edge), with a wall of dry stone where the ground falls away under it. Its own floor to walk on.
static func terrace(k: Kit, g: Variant, poly: PackedVector2Array, o := {}) -> float:
	var hi := -INF
	for q in poly:
		hi = maxf(hi, float(g.call("at", q.x, q.y)))
	var y: float = o.get("y", hi + 0.05)
	g.call("keep", poly, 0.35)
	k.flat("fm.soil", poly, y, true)
	k.sol_floor(poly, y, 0.6)
	var key: String = o.get("key", "fm.dry")
	var cw := _area(poly) > 0.0
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var n := maxi(1, ceili(a.distance_to(b) / 2.0))
		var out := V(b.y - a.y, a.x - b.x).normalized() * (1.0 if cw else -1.0)
		var acc := 0.0
		for j in n:
			var p := a.lerp(b, float(j) / n)
			var q := a.lerp(b, (j + 1.0) / n)
			var yp: float = minf(y, g.call("at", p.x + out.x * 0.5, p.y + out.y * 0.5))
			var yq: float = minf(y, g.call("at", q.x + out.x * 0.5, q.y + out.y * 0.5))
			var l := p.distance_to(q)
			if y - minf(yp, yq) > 0.06:
				var nn := Vector3(out.x, 0.16, out.y).normalized()
				var f := out * 0.16
				M.q4(k, key, [Vector3(p.x + f.x, yp - 0.4, p.y + f.y), Vector3(q.x + f.x, yq - 0.4, q.y + f.y), Vector3(q.x, y + 0.06, q.y), Vector3(p.x, y + 0.06, p.y)], [nn, nn, nn, nn], [V(acc, -yp + 0.4), V(acc + l, -yq + 0.4), V(acc + l, -y), V(acc, -y)])
				var e3 := Vector3(q.x - p.x, 0, q.y - p.y).normalized()
				var mm := (p + q) * 0.5 - out * 0.12
				k.put(_cope(k, "m.gran", (i + j) % 4, 0.34), Transform3D(Basis(e3, Vector3.UP, e3.cross(Vector3.UP)).scaled_local(Vector3(l / 1.6, 1, 1)), Vector3(mm.x, y + 0.02, mm.y)))
			acc += l
	var crop: String = o.get("crop", "barley")
	if crop != "bare":
		_sow(k, func(_x: float, _z: float) -> float: return y, poly, crop, float(o.get("az", 0.0)), 0.6)
	return y


static func _sow(k: Kit, on: Callable, poly: PackedVector2Array, crop: String, az: float, inside: float) -> void:
	var b := Basis(Vector3.UP, P.face(az))
	var c := V(0, 0)
	var r := 0.0
	for q in poly:
		c += q / poly.size()
	for q in poly:
		r = maxf(r, q.distance_to(c))
	var m := int(r / 2.0) + 1
	for j in range(-m, m + 1):
		for i in range(-m, m + 1):
			var p := b * Vector3(2.0 * i, 0, 2.0 * j)
			var q := V(c.x + p.x, c.y + p.z)
			if not Geometry2D.is_point_in_polygon(q, poly):
				continue
			var d := INF
			for e in poly.size():
				d = minf(d, q.distance_to(Geometry2D.get_closest_point_to_segment(q, poly[e], poly[(e + 1) % poly.size()])))
			if d < inside:
				continue
			var y: float = on.call(q.x, q.y)
			var up := Vector3(float(on.call(q.x - 0.8, q.y)) - float(on.call(q.x + 0.8, q.y)), 1.6, float(on.call(q.x, q.y - 0.8)) - float(on.call(q.x, q.y + 0.8))).normalized()
			k.put(rows_of(k, crop, posmod(i * 3 + j, 4)), Transform3D(Basis(Quaternion(Vector3.UP, up)) * b, Vector3(q.x, y - 0.01, q.y)))


## two metres by two of what grows in rows: "barley" a hand high, "greens" in clumps, "stubble"
static func rows_of(k: Kit, crop: String, n: int) -> String:
	var nm := "fm_rows_%s_%d" % [crop, n]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 46.0)
	k.shadeless(nm)
	var g := RandomNumberGenerator.new()
	g.seed = hash(crop) + n * 31
	var key := {"barley": "l.grass", "greens": "fm.leaves", "stubble": "l.long"}.get(crop, "l.grass") as String
	var b := q.buf(key)
	var h: float = {"barley": 0.15, "greens": 0.17, "stubble": 0.09}.get(crop, 0.15)
	var each := 0.25 if crop != "greens" else 0.50
	for r in int(2.0 / each):
		var x := -1.0 + each * (r + 0.5)
		var zz := -1.0
		while zz < 1.0:
			zz += g.randf_range(0.07, 0.14) if crop != "greens" else g.randf_range(0.24, 0.34)
			for i in (2 if crop != "greens" else 8):
				var a := g.randf_range(0, TAU)
				var out := Vector3(cos(a), 0, sin(a))
				var p := Vector3(x + g.randf_range(-0.02, 0.02), -0.01, zz + g.randf_range(-0.02, 0.02))
				var l := h * g.randf_range(0.7, 1.2)
				var w := (0.0080 if crop != "greens" else 0.030) * g.randf_range(0.8, 1.3)
				var side := Vector3(-out.z, 0, out.x) * w
				var bow := out * l * (g.randf_range(0.10, 0.45) if crop != "greens" else g.randf_range(0.6, 1.0))
				var base := b.v.size()
				var id := g.randf()
				var nn := (out * 0.6 + Vector3(0, 0.8, 0)).normalized()
				for t: Array in [[p - side * 0.5, 0.0], [p + side * 0.5, 0.0], [p + bow * 0.45 + Vector3(0, l * 0.70, 0) - side, 0.6], [p + bow * 0.45 + Vector3(0, l * 0.70, 0) + side, 0.6], [p + bow + Vector3(0, l * (1.0 if crop != "greens" else 0.78), 0), 1.0]]:
					b.v.append(t[0])
					b.n.append(nn)
					b.t.append_array(PackedFloat32Array([side.x / w, 0.0, side.z / w, 1.0]))
					b.u.append(V(id, t[1]))
				b.i.append_array(PackedInt32Array([base, base + 1, base + 2, base + 1, base + 3, base + 2, base + 2, base + 3, base + 4]))
	return nm


## washing on a line between two points (in the zone's metres, or whatever frame is pushed)
static func washing(k: Kit, a: Vector3, b: Vector3, seed_ := 0) -> void:
	P.flags(k, a, b, 0.10 + 0.012 * a.distance_to(b), {"gap": 0.92, "w": 0.70, "h": 0.86 + 0.2 * rnd(seed_, 71), "keys": ["h.wash", "h.wool", "h.wash", "h.maro", "h.wool2"]})


## flags of the valley's own colours (saffron is the house's)
static func flags(k: Kit, a: Vector3, b: Vector3, sag := 0.8) -> void:
	P.flags(k, a, b, sag, {"keys": ["h.white", "h.wool", "h.maro", "h.white", "h.wool2"]})


## a sheet of some stuff on the ground as it lies, over a polygon: the same squares the ground is made of, so that neither comes up through the other
static func drape(k: Kit, g: Variant, key: String, poly: PackedVector2Array, lift := 0.05, each := 2.0) -> void:
	var b := Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		b = b.expand(q)
	for j in range(floori(b.position.y / each), ceili(b.end.y / each)):
		for i in range(floori(b.position.x / each), ceili(b.end.x / each)):
			for q: PackedVector2Array in Geometry2D.intersect_polygons(poly, PackedVector2Array([V(i, j) * each, V(i + 1, j) * each, V(i + 1, j + 1) * each, V(i, j + 1) * each])):
				var pts := PackedVector3Array()
				for p in q:
					pts.append(Vector3(p.x, float(g.call("at", p.x, p.y)) + lift, p.y))
				var tri := Geometry2D.triangulate_polygon(q)
				var f := k.buf(key)
				var n0 := f.v.size()
				for p in pts:
					f.v.append(k.xf * p)
					f.n.append((g.call("lean", p.x, p.z) as Vector3))
					f.t.append_array(PackedFloat32Array([1, 0, 0, 1]))
					f.u.append(V(p.x, p.z))
				for t in range(0, tri.size(), 3):
					var a := tri[t]
					var c := tri[t + 1]
					var d := tri[t + 2]
					if (pts[c] - pts[a]).cross(pts[d] - pts[a]).y > 0.0:      # (front faces wind clockwise)
						var w := c
						c = d
						d = w
					f.i.append_array(PackedInt32Array([n0 + a, n0 + c, n0 + d]))
	g.call("keep", poly, 0.1)

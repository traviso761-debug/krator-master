extends RefCounted
## THE HOUSE OF FORMS (PLAN.md section 5; ZONES.md, `school`): first lesson, one drop.
##   WET FEET. Where one comes in from the Round: a trough, small sandals, prints on the flags, and a row of clay tiles with a child's foot in each, one to a class, for two hundred and forty years.
##   THE ROOM OF SLOW WATER. A grey ceiling that hangs down in the middle to a point, as water does before it lets go, with the crest of the ring it will make already standing round it.
##   At the point is a lip of bronze, and on the lip a drop that takes an hour. One blade of light comes through a slot and passes the point; the drop, being a lens, throws a round
##   of it on the wall over the door, and the round grows for an hour, and goes out.
##   THE LONG BOARD. Forty-five metres of slate that nothing interrupts: the doors in it are slate too, and when one opens a piece of the argument swings away with it. The vault goes along
##   over it in waves, seven and a half metres each; on the other side people sit in the windows.
##   FIRST FORMS has three naves and light from the north, low over the sand. EVIDENCE is dark, but for what may not be touched. THE SMALL HALL is a boat keel upwards. In THE STUDY
##   ROOMS there are six umbrellas, and eight under each. THE MASTER has the lower chair. THE HALL OF FORMS has a roof of brick that is straight along every joist and waves at both ends.
## Axes: x east, z south, y up from the floor.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Rd := preload("res://longsong/ls_z_readers.gd")      # (its books, one by one)

# the corridor
const BX0 := -16.0
const BX1 := 29.0
const TROUGHS := [25.25, 17.75, 10.25, 2.75, -4.75, -12.25]
const LOW := 2.85
const HIGH := 1.70
const W_FIRST := {"w": 2.66, "h": 3.22, "y": 0.66, "rise": 2.2, "n": 26}
const W_MESS := {"w": 1.36, "h": 1.42, "y": 0.92, "rise": 0.92, "n": 20}
const W_STUDY := {"w": 2.7, "h": 3.85, "y": 0.62, "rise": 2.7, "n": 26}
const W_TEN := {"w": 1.9, "h": 2.40, "y": 0.92, "rise": 1.62, "n": 24}
const W_SEAT := {"w": 2.2, "h": 1.78, "y": 0.46, "rise": 1.05, "n": 24}
const W_WEST := {"w": 3.1, "h": 6.35, "y": 0.44, "rise": 4.9, "n": 30}
const NOW := 24.55                     # how far the argument has got, from the lobby's end
const OUT := -0.05                     # the lamps of the day are out in the Dark, not at a twenty-fifth: each would still have its shadow drawn, beside those of the night
const SEATS := [27.2, 19.6, 12.4, 4.6, -2.4, -10.2, -14.2]      # the windows one sits in
const D_L1 := {"x": 22.7, "w": 1.4, "h": 2.4, "rise": 0.95, "n": 18}
const D_L2 := {"x": 8.9, "w": 1.4, "h": 2.4, "rise": 0.95, "n": 18}
const D_MESS := {"x": -7.0, "w": 1.8, "h": 2.5, "rise": 1.05, "n": 24}
const D_STUDY := {"x": 19.0, "w": 1.4, "h": 2.4}
const D_SLOW := {"x": 0.4, "w": 1.2, "h": 2.3}
const D_MASTER := {"x": -11.6, "w": 1.1, "h": 2.3}
# slow water
const S0 := Vector2(-6.0, -0.8)
const S1 := Vector2(6.8, 16.0)
const C := Vector2(0.4, 8.6)           # the basin
const TIP := 5.10                      # the ceiling's point
const LIP := 5.005                     # where the drop hangs
const WALL := 6.05                     # where the ceiling leaves the walls
const INN := 4.0                       # from the middle to the first step; three steps; the round corner's radius
const TREAD := 0.80
const RISE := 0.30
const CORNER := 1.6
const UEND := 3.9                      # where the steps begin
# the others
const FX := -23.6                      # the Hall of Forms' middle
const TREES := [Vector2(11.5, 3.3), Vector2(18.5, 3.3), Vector2(25.5, 3.3), Vector2(11.5, 11.9), Vector2(18.5, 11.9), Vector2(25.5, 11.9)]

const NOTES := [
	{"kind": "look", "id": "doorpost", "name": "The doorpost", "say": "Look at the doorpost", "sub": "Small cuts, and names", "p": Vector3(30.75, 1.45, -5.28), "reach": 1.9, "toward": Vector3(29.99, 1.18, -5.80), "box": [29.90, 0.70, -5.92, 30.09, 1.72, -5.66],
		"title": "Everybody, once a year", "text": "The cuts go up by a finger a year, and stop. One name has stood at the same height for thirty-one years. The knife has made a hole there."},
	{"kind": "look", "id": "feet", "name": "A row of feet", "say": "Look at the feet", "sub": "They all walk in", "p": Vector3(31.15, 1.62, -6.62), "reach": 2.2, "toward": Vector3(30.01, 1.99, -6.72), "box": [29.98, 1.885, -8.0, 30.03, 2.095, -5.40],
		"title": "Small feet", "text": "One to a class, pressed into the clay on the first day by whoever had the smallest. They go round the room over the racks, and all of them walk in.\n\nOne walks out. It is not a small foot."},
	{"kind": "look", "id": "trays", "name": "Trays of sand", "say": "Look at a tray", "sub": "One writes, one looks, one shakes the tray", "p": Vector3(22.75, 1.30, -8.75), "reach": 2.2, "toward": Vector3(22.85, 0.36, -9.65), "box": [22.58, 0.0, -10.10, 23.12, 0.42, -9.20],
		"title": "One word", "text": "Somebody has written it, and somebody has looked at it. It is about to be shaken. The sand is from two floors down. It is sent up when it has grown too fine to keep time."},
	{"kind": "read", "id": "primer", "name": "The primer", "say": "Read the primer", "sub": "Every page has been turned a great many times", "p": Vector3(18.72, 1.40, -12.1), "reach": 2.0, "toward": Vector3(17.92, 0.80, -12.1), "box": [17.70, 0.755, -12.36, 18.14, 0.84, -11.84], "book": "sch.primer"},
	{"kind": "look", "id": "handle", "name": "A handle", "say": "Look at the handle", "sub": "Under the slit", "p": Vector3(1.524, 1.55, S1.y - 1.45), "reach": 2.4, "toward": Vector3(1.524, 1.58, S1.y - 0.08), "box": [1.34, 1.46, S1.y - 0.16, 1.62, 1.68, S1.y],
		"title": "Keeping it on", "text": "A small bronze handle, worn to three fingers. It turns a mirror on the other side of the wall, a finger's breadth to the hour, and keeps the light on the drop. The cushion under it is for whoever has the turn. It faces the wall."},
	{"kind": "look", "id": "evidence", "name": "What nobody may touch", "say": "Look at it", "sub": "There is a rope", "p": Vector3(8.9, 1.45, -9.72), "reach": 2.3, "toward": Vector3(8.9, 0.75, -11.6), "box": [7.0, 0.12, -13.7, 10.8, 1.95, -10.5],
		"title": "Evidence", "text": "A cup on its side. A knife. A window, open, with nothing on either side of it. One footprint. It is wet. It has been wet since the class was founded."},
	{"kind": "read", "id": "accounts", "name": "Nineteen accounts", "say": "Read what they wrote", "sub": "No two alike", "p": Vector3(11.7, 1.55, -16.10), "reach": 2.0, "toward": Vector3(11.94, 1.55, -16.96), "box": [3.30, 1.30, -17.02, 14.52, 1.80, -16.94],
		"title": "What happened, by nineteen novices", "text": "In eleven somebody has gone out by the window. In five somebody has come in by it. Two have a cat.\n\nThe shortest has a ring round it:\n\nThere is a cup on its side. There is a knife. One foot was wet. I was not there."},
	{"kind": "read", "id": "essays", "name": "Three essays, marked", "say": "Read the essays", "sub": "Somebody has been over them twice", "p": Vector3(19.72, 1.40, 1.35), "reach": 1.9, "toward": Vector3(18.95, 0.79, 2.24), "box": [18.66, 0.74, 1.98, 19.24, 0.86, 2.50], "book": "sch.essays"},
	{"kind": "look", "id": "taken", "name": "What was taken away", "say": "Look along the shelf", "sub": "It will be given back", "p": Vector3(-8.45, 1.45, 4.24), "reach": 2.0, "toward": Vector3(-7.40, 1.22, 4.24), "box": [-7.62, 1.06, 3.08, -7.18, 1.56, 5.40],
		"title": "What was taken away", "text": "Tops, a whistle, a box with a beetle in it. Each has a name on it, and the day on which it may be fetched. Most of the days have passed."},
	{"kind": "look", "id": "lower", "name": "Two chairs", "say": "Look at the two chairs", "sub": "Brother Tenzin's, and the other", "p": Vector3(-10.35, 1.35, 10.6), "reach": 2.2, "toward": Vector3(-11.6, 0.55, 12.4), "box": [-12.75, 0.0, 11.7, -10.45, 1.16, 13.1],
		"title": "Two chairs", "text": "The lower one is Brother Tenzin's. It has been mended twice. The other is as good as new: nobody has ever sat back in it."},
	{"kind": "look", "id": "lastline", "name": "The end of the wall", "say": "Look at the last line", "sub": "It stops in the middle of a word", "p": Vector3(-14.9, 1.55, -3.0), "reach": 1.9, "toward": Vector3(-15.8, 1.35, -2.03), "box": [-15.91, 0.79, -2.068, -15.79, 0.82, -2.032],
		"title": "Where it goes on", "text": "The line stops in the middle of a word, and the chalk has been laid down under it. It goes on at the other end, forty-five metres away, over what has been wiped. Nobody now in the house was here when it began."},
	{"kind": "look", "id": "worn", "name": "The other way round", "say": "Look between the feet", "sub": "The boards are worn there too", "p": Vector3(-23.6, 1.35, -3.25), "reach": 2.2, "toward": Vector3(-23.6, 0.02, -2.6), "box": [-24.9, 0.0, -5.3, -22.3, 0.012, -1.2],
		"title": "Worn", "text": "Between the brass feet the boards have been worn as well, by somebody without shoes. The places are the same, the other way round."},
	{"kind": "read", "id": "notice", "name": "A sheet by the door", "say": "Read what is asked", "sub": "It has been added to", "p": Vector3(-5.45, 1.50, -8.0), "reach": 1.9, "toward": Vector3(-5.45, 1.46, -7.22), "box": [-5.60, 1.26, -7.225, -5.30, 1.68, -7.195],
		"title": "Pinned beside the door", "text": "Speaking is allowed in this room. It has been asked that it be done one at a time.\n\nAsked again, second week.\n\nAsked again, fourth week. The table by the vat is thanked for its silence, and is asked to eat."},
	{"kind": "read", "id": "origins", "name": "A book on the sill", "say": "Read what is not known", "sub": "It has more white in it than most", "p": Vector3(-11.6, 1.40, 14.85), "reach": 1.9, "toward": Vector3(-11.6, 0.97, 16.18), "box": [-11.85, 0.92, 15.98, -11.35, 1.00, 16.38], "book": "sch.origins"},
]
const HOLDS := [
	{"is": "press", "id": "sch.lost", "p": Vector3(1.4, 0.0, -15.0), "yaw": -90.0, "w": 1.3, "d": 0.42, "h": 1.7, "name": "The bowl cupboard", "sub": "Eighty, and some over", "says": "The one at the back is chipped. It is always the last to be taken, and always by the same hand.",
		"in": [{"name": "Behind the doors", "sub": "Whoever eats washes up", "with": [["bowl", 4], ["tsampa", 2], ["salt", 1]]}]},
]
const LIES := [["slip", -8.30, 0.7605, 7.42, 20.0, "Somebody has begun a list on it, and thought better", 1]]
const HINTS := {
	"Take the chalk": {"kind": "use", "id": "chalk", "name": "The next line", "sub": "Whoever has it, writes it"},
	"Sit down and watch it": {"kind": "use", "id": "watch", "name": "The drop", "sub": "It takes an hour"},
	"Stand in the first print": {"kind": "use", "id": "form", "name": "The first form", "sub": "Twenty-four steps"},
}


static func R(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func smin(a: float, b: float, k: float) -> float:
	var h := maxf(k - absf(a - b), 0.0) / k
	return minf(a, b) - h * h * k * 0.25


## the azimuth of whoever at p looks at q
static func az(p: Vector2, q: Vector2) -> float:
	return fposmod(rad_to_deg(atan2(q.x - p.x, -(q.y - p.y))), 360.0)


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	Rd.books(m)
	m.call("add", "m.sch.ash", {"lib": "wood.timber", "tile": 1.5, "tint": "f6dab2", "gain": 1.75, "sat": 0.9, "nscale": 0.20, "macro_k": 0.35, "rough_mul": 0.75})
	m.call("add", "m.sch.oak", {"lib": "wood.plank.smoked", "tile": 1.7, "tint": "e2cfb8", "gain": 0.95, "sat": 0.6, "nscale": 0.24, "macro_k": 0.35, "rough_mul": 0.7})
	m.call("add", "x.sch.red", {"lib": "plaster.limewash.red", "tile": 2.6, "tint": "ff8468", "gain": 1.55, "sat": 1.35, "nscale": 0.0, "spec": 0.15, "cast": false})      # (red ink, seen by an amber lamp)
	m.call("add", "x.sch.one", {"s": "sn_page", "lib": "paper.parchment", "tint": "efe6d2", "written": 0.05, "cast": false})      # (a sheet with one line on it)
	LsMats.variant(m, "m.timb", "m.sch.timb", {"nscale": 0.22})      # (wood that a lamp looks along would have hairs)
	LsMats.variant(m, "m.beamd", "m.sch.beam", {"nscale": 0.35})
	LsMats.variant(m, "m.lime", "m.sch.lime", {"nscale": 0.20, "calm": 0.45})
	LsMats.variant(m, "m.limeg", "m.sch.grey", {"tint": "e8e2d8", "gain": 1.08, "calm": 0.72, "nscale": 0.13, "rough_mul": 0.85, "spec": 0.35})
	m.call("add", "c.sch.wool", {"both": true, "lib": "cloth.felt", "tile": 0.7, "tint": "b9b2a3", "gain": 0.95, "sat": 0.25, "nscale": 0.7, "rough_add": 0.2, "spec": 0.06, "macro_k": 0.4})
	var w := PackedVector4Array()
	for line: Array in [[[31.0, -4.0, 0.9], [22.7, -3.7, 0.8], [8.9, -3.9, 0.75], [-7.0, -4.1, 0.75], [-16.6, -4.0, 0.8]], [[22.7, -3.8, 0.6], [22.7, -7.0, 0.6]], [[19.0, -3.8, 0.6], [19.0, -1.0, 0.6]], [[8.9, -4.0, 0.6], [8.9, -7.0, 0.6]], [[0.4, -4.0, 0.7], [0.4, -1.0, 0.6]], [[-7.0, -4.1, 0.8], [-7.0, -7.0, 0.8]], [[-11.6, -4.0, 0.5], [-11.6, -1.0, 0.5]]]:
		for j in line.size():
			w.append(Vector4(line[j][0], line[j][1], 1.0 if j == line.size() - 1 else 0.0, line[j][2]))
	var n := w.size()
	w.resize(36)
	LsMats.variant(m, "f.gran", "f.sch", {"tint": "d9cdbb", "gain": 0.90, "worn": w, "worn_n": n, "worn_k": 0.8, "worn_to": Vector2(1.35, -0.10), "worn_rag": 0.7})
	LsMats.variant(m, "f.shell", "f.sch.grey", {"lib": "stone.chiselled", "tile": 2.2, "slab": Vector2(1.6, 1.6), "tint": "b4b2ac", "gain": 0.72, "sat": 0.3, "vary": 0.10, "joint": 0.006, "joint_metal": 0.0, "joint_col": Vector3(0.07, 0.068, 0.064), "rough_mul": 0.55, "nscale": 0.35})
	LsMats.variant(m, "m.bas", "m.sch.black", {"gain": 0.75, "rough_mul": 0.40, "nscale": 0.12})
	LsMats.variant(m, "m.bas", "m.sch.wetp", {"gain": 0.40, "rough_mul": 0.10, "nscale": 0.04})
	LsMats.variant(m, "m.lime", "m.sch.dark", {"tint": "6f6a62", "gain": 0.62, "sat": 0.5})
	LsMats.variant(m, "m.brick", "m.sch.brick", {"gain": 0.92, "sat": 0.72})
	m.call("add", "m.sch.scrub", {"lib": "wood.timber", "tile": 1.5, "tint": "f8f2e6", "gain": 2.05, "sat": 0.34, "nscale": 0.14, "macro_k": 0.35, "rough_mul": 0.95})
	Rd.walked(m, "f.honey", "f.sch.clay", Rd.ways([
			[[-7.0, -6.9, 0.75], [-7.0, -8.8, 0.70], [-7.35, -10.6, 0.55], [-7.35, -16.2, 0.50]], [[-15.4, -8.7, 0.50], [-7.0, -8.6, 0.55], [0.6, -8.7, 0.50]], [[-15.2, -12.45, 0.42], [0.8, -12.45, 0.42]]], 0.9, Vector2(1.5, 0.03)), {"tint": "f4e6d2", "gain": 1.62, "sat": 0.40})
	Rd.walked(m, "f.wood", "f.sch.wood", Rd.ways([
			[[19.0, -1.2, 0.65], [19.2, -0.2, 0.60], [21.6, 1.0, 0.55], [22.0, 4.4, 0.55], [22.0, 13.8, 0.42]], [[19.0, -0.4, 0.50], [15.6, 1.0, 0.55], [15.0, 4.4, 0.55], [15.0, 13.8, 0.42]],
			[[9.6, 7.6, 0.45], [15.0, 7.6, 0.55], [22.0, 7.6, 0.55], [27.4, 7.6, 0.45]]], 0.95, Vector2(1.8, 0.05)))
	LsMats.variant(m, "f.flag", "f.sch.flag", Rd.ways([
			[[34.8, -4.0, 0.85], [29.8, -4.0, 0.80]], [[32.6, -4.2, 0.45], [32.3, -6.7, 0.55]], [[32.6, -3.8, 0.45], [32.3, -1.3, 0.55]],
			[[8.9, -6.9, 0.65], [8.9, -9.8, 0.60], [11.8, -9.8, 0.42], [11.8, -14.4, 0.42], [6.0, -14.4, 0.42], [6.0, -9.8, 0.42], [8.9, -9.8, 0.50]], [[3.4, -16.1, 0.42], [14.4, -16.1, 0.42]]], 0.85, Vector2(1.55, -0.22)))
	LsMats.variant(m, "f.brick", "f.sch.tile", {"tint": "cdbca8", "gain": 0.92, "sat": 0.26, "nscale": 0.6, "rough_mul": 0.8})
	LsMats.variant(m, "f.woodl", "f.sch.board", {"lib": "wood.old_wooden_floor_02", "tile": 2.7, "tint": "fff0da", "gain": 3.15, "sat": 0.36, "nscale": 0.30, "rough_mul": 0.62, "rough_add": 0.02})
	LsMats.variant(m, "f.woodl", "f.sch.hollow", {"lib": "wood.old_wooden_floor_02", "tile": 2.7, "tint": "ffe4c4", "gain": 1.70, "sat": 0.48, "nscale": 0.12, "rough_mul": 0.40, "rough_add": 0.0})
	LsMats.variant(m, "g.oil", "g.sch.oil", {})
	LsMats.variant(m, "m.bas", "m.sch.slatee", {"gain": 0.45, "rough_add": 0.25})
	LsMats.variant(m, "p.day", "p.sch.slot", {"energy": 3.4, "glow": Vector3(1.0, 0.96, 0.88), "lattice": 0.0, "day": 0.0, "flick": 0.0})
	LsMats.variant(m, "p.oil", "p.sch.shade", {"energy": 0.62, "glow": Vector3(1.0, 0.70, 0.40), "skin": Vector3(0.60, 0.50, 0.34), "ribs": 0.0, "flick": 0.10, "spot": Vector3(0.0, 0.0, 1.9), "low": 0.16})
	LsMats.variant(m, "p.oil", "p.sch.band", {"energy": 0.12, "glow": Vector3(1.0, 0.50, 0.24), "skin": Vector3(0.15, 0.105, 0.075), "ribs": 0.0, "flick": 0.10, "spot": Vector3(0.0, 0.0, 1.9), "low": 0.16})
	LsMats.variant(m, "p.bone", "p.sch.hood", {"energy": 1.0, "lattice": 0.0, "flick": 0.0, "glow": Vector3(1.0, 0.90, 0.74)})
	for q: Array in [["p.sch.first", W_FIRST], ["p.sch.mess", W_MESS], ["p.sch.study", W_STUDY], ["p.sch.ten", W_TEN], ["p.sch.west", W_WEST], ["p.sch.seat", W_SEAT]]:
		var o: Dictionary = q[1]
		var p := ShaderMaterial.new()
		p.shader = load("res://longsong/shaders/ls_school_window.gdshader")
		p.set_shader_parameter("alb", m.call("tex", "paper.parchment", "albedo"))
		p.set_shader_parameter("mean_l", (m.call("avg", "paper.parchment") as Color).get_luminance())
		p.set_shader_parameter("open", Vector4(o["w"], o["h"], o["rise"], o["y"]))
		m.call("add", q[0], {"mat": p, "cast": false, "lit": 0.0, "gi": Color(0.52, 0.47, 0.38)})
	var signs: Variant = m.call("signs")
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_school_slate.gdshader")
	s.set_shader_parameter("alb", m.call("tex", "stone.basalt.polished", "albedo"))
	s.set_shader_parameter("mean_l", (m.call("avg", "stone.basalt.polished") as Color).get_luminance())
	s.set_shader_parameter("signs", signs)
	s.set_shader_parameter("now", NOW)
	s.set_shader_parameter("whole", BX1 - BX0)
	m.call("add", "m.sch.slate", {"mat": s, "gi": Color(0.09, 0.09, 0.09)})
	var a := ShaderMaterial.new()
	a.shader = load("res://longsong/shaders/ls_school_sand.gdshader")
	a.set_shader_parameter("alb", m.call("tex", "ground.sand.dune", "albedo"))
	a.set_shader_parameter("mean_l", (m.call("avg", "ground.sand.dune") as Color).get_luminance())
	a.set_shader_parameter("signs", signs)
	m.call("add", "m.sch.sand", {"mat": a, "gi": Color(0.5, 0.38, 0.25)})
	LsMats.variant(m, "m.red", "m.sch.wash", {"tint": "ecd6bc", "sat": 0.40, "gain": 0.92, "nscale": 0.25})
	var feet := ShaderMaterial.new()
	feet.shader = load("res://longsong/shaders/ls_school_feet.gdshader")
	feet.set_shader_parameter("alb", m.call("tex", "plaster.white_stucco_02", "albedo"))
	feet.set_shader_parameter("mean_l", (m.call("avg", "plaster.white_stucco_02") as Color).get_luminance())
	m.call("add", "m.sch.feet", {"mat": feet, "gi": Color(0.42, 0.25, 0.16)})
	var wt := ShaderMaterial.new()      # (sixty pairs of feet have been in it. The spout over the trough drips)
	wt.shader = load("res://sanctum/shaders/sn_water.gdshader")
	for u: Array in [["deep", Vector3(0.075, 0.068, 0.050)], ["ripple", 0.012], ["scale", 1.7], ["rough", 0.05], ["drop", Vector4(-29.76, 94.45, 0.55, 0.30)], ["ring", Vector3(0.40, 2.5, 0.30)], ["ringk", Vector2(90.0, 14.0)]]:
		wt.set_shader_parameter(u[0], u[1])
	m.call("add", "water.sch", {"mat": wt, "gi": Color(0.07, 0.065, 0.05), "cast": false})
	for q: Array in [["x.sch.blade", "blade"], ["x.sch.moon", "moon"], ["x.sch.drop", "drop"], ["x.sch.wet", "wet"], ["x.sch.print", "print"]]:
		var o := ShaderMaterial.new()
		o.shader = load("res://longsong/shaders/ls_school_%s.gdshader" % q[1])
		if q[1] == "moon":
			o.set_shader_parameter("alb", m.call("tex", "plaster.white_stucco_02", "albedo"))
		m.call("add", q[0], {"mat": o, "cast": false, "lit": 0.0, "gi": Color(0, 0, 0)})


# ------------------------------------------------------------------ who sits where
## the edge of the steps in the Room of Slow Water, d out from the first one: a U that is open to the door. [length of it, the point at s, which way is in]
static func _u_len(d: float) -> float:
	return 2.0 * _u_leg() + (2.0 * INN - 2.0 * CORNER) + PI * (CORNER + d)


static func _u_leg() -> float:
	return (S1.y - 3.0 * TREAD) - CORNER - UEND


static func _u(d: float, s: float) -> Array:
	var leg := _u_leg()
	var arc := PI * 0.5 * (CORNER + d)
	var back := 2.0 * INN - 2.0 * CORNER
	var zb := S1.y - 3.0 * TREAD
	if s <= leg:
		return [Vector2(C.x - INN - d, UEND + s), Vector2(1, 0)]
	s -= leg
	if s < arc:
		var a := s / (CORNER + d)
		var n := Vector2(-cos(a), sin(a))
		return [Vector2(C.x - INN + CORNER, zb - CORNER) + n * (CORNER + d), -n]
	s -= arc
	if s <= back:
		return [Vector2(C.x - INN + CORNER + s, zb + d), Vector2(0, -1)]
	s -= back
	if s < arc:
		var a := s / (CORNER + d)
		var n := Vector2(sin(a), cos(a))
		return [Vector2(C.x + INN - CORNER, zb - CORNER) + n * (CORNER + d), -n]
	s -= arc
	return [Vector2(C.x + INN + d, zb - CORNER - s), Vector2(-1, 0)]


static func _forty() -> Array:
	var out: Array = []
	for r in 3:
		var d := TREAD * r + 0.44
		var n: int = [13, 13, 14][r]
		var l := _u_len(d) - 0.9
		for j in n:
			var q := _u(d, 0.45 + l * (j + 0.5) / n)
			var p: Vector2 = q[0]
			out.append([p.x, RISE * (r + 1), p.y, az(p, C)])
	return out


static func _thirty() -> Array:
	var out: Array = []
	for q: Vector2 in _desks():
		out.append([q.x + 0.58, 0.0, q.y, 270.0])
	return out


static func _desks() -> Array:
	var out: Array = []
	for i in 6:
		for j in 5:
			out.append(Vector2(19.75 + 1.55 * i, -9.65 - 1.6333 * j))
	return out


static func _round_it() -> Array:
	var out: Array = []
	for j in 7:
		var t := (j - 3) * 0.58
		out.append([8.9 + t, 0.0, -15.05, 180.0])
		out.append([8.9 + t, 0.0, -9.15, 0.0])
		out.append([5.65, 0.0, -12.1 + t, 90.0])
		out.append([12.15, 0.0, -12.1 + t, 270.0])
	return out


static func _tables() -> Array:
	return [Vector2(-11.7, -14.35), Vector2(-11.7, -10.55), Vector2(-3.0, -14.35), Vector2(-3.0, -10.55)]


static func _eighty() -> Array:
	var out: Array = []
	for c: Vector2 in _tables():
		for j in 10:
			for s: float in [-1.0, 1.0]:
				out.append([c.x - 2.79 + 0.62 * j, 0.0, c.y + s * 0.72, 180.0 if s < 0.0 else 0.0])
	return out


static func _grove() -> Array:
	var out: Array = []
	for c: Vector2 in TREES:
		for j in 8:
			var a := TAU * (j + 0.5) / 8.0
			var p := c + Vector2(sin(a), cos(a)) * 1.92
			out.append([p.x, 0.0, p.y, az(p, c)])
	return out


static func _drill() -> Array:
	var out: Array = []
	for i in 4:
		for j in 9:
			out.append([FX - 3.6 + 2.4 * i, 0.0, -13.2 + 1.5 * j + (6.4 if j > 4 else 0.0), 0.0])
	return out


static func places() -> Array:
	return [
		{"id": "sand", "room": "sch.l1", "name": "a tray of sand", "acts": ["STUDY"], "pose": "cushion", "h": 0.10, "at": _thirty()},
		{"id": "evidence", "room": "sch.l2", "name": "a bench by the rope", "acts": ["STUDY"], "pose": "sit", "h": 0.455, "at": _round_it()},
		{"id": "mess", "room": "sch.mess", "name": "the Small Hall", "acts": ["EAT"], "pose": "sit", "h": 0.455, "at": _eighty()},
		{"id": "study", "room": "sch.study", "name": "a place under an umbrella", "acts": ["STUDY"], "pose": "sit", "h": 0.45, "at": _grove()},
		{"id": "slow", "room": "sch.slow", "name": "a cushion before the drop", "acts": ["PRAY"], "pose": "cushion", "h": 0.10, "at": _forty()},
		{"id": "forms", "room": "sch.forms", "name": "the Hall of Forms", "acts": ["DRILL"], "pose": "stand", "h": 0.0, "at": _drill()},
		{"id": "teacher", "room": "sch.l1", "name": "the teacher's table", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.45, "at": [[17.22, 0.0, -12.1, 90.0]]},
		{"id": "marking", "room": "sch.l2", "name": "the pinned sheets", "acts": ["WORK"], "work": "clerk", "pose": "stand", "h": 0.0, "at": [[6.4, 0.0, -16.3, 0.0]]},
		{"id": "tenzin", "room": "sch.master", "name": "the lower chair", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.36, "at": [[-12.35, 0.0, 12.5, 90.0]]},
	]


static func stores() -> Array:
	return [
		{"id": "vat", "room": "sch.mess", "kind": "vat", "good": "butter_tea", "kg": 300.0, "m3": 0.40, "p": [-15.15, 0.0, -8.45], "n": 1},
		{"id": "arks", "room": "sch.mess", "kind": "ark", "good": "tsampa", "kg": 190.0, "m3": 0.29, "p": [-15.35, 0.0, -15.6], "n": 2},
	]


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(33.0, 0.1, -4.0), 90.0])
	k.flat("m.sch.dark", R(-30.6, -17.7, 34.6, 16.7), -0.02)      # (a dark bed: where two faces only meet, it is this that shows between them)
	_lobby(k, z)
	_board(k, z)
	_slow(k, z)
	_first(k, m)
	_evidence(k, m)
	_mess(k, z)
	_study(k, m)
	_master(k, m)
	_forms(k, z)
	_doors(k, z)
	_light(k, z)


# ------------------------------------------------------------------ the Long Board
static func wave(x: float) -> float:
	var u := fposmod(x - 2.75, 7.5) / 3.75 - 1.0
	return LOW + HIGH * (1.0 - u * u)


static func _nw(x: float, side: float) -> Vector3:      # the vault's normal, at a trough from its east (1) or west (-1) side
	var u := fposmod(x + side * 1e-4 - 2.75, 7.5) / 3.75 - 1.0
	return Vector3(-2.0 * HIGH * u / 3.75, -1.0, 0).normalized()


static func _seat(x: float) -> Dictionary:
	return {"s": x - BX0, "w": W_SEAT["w"], "h": W_SEAT["h"], "y": W_SEAT["y"], "rise": W_SEAT["rise"], "n": W_SEAT["n"], "shut": true, "fill": "p.sch.seat", "fill_d": 0.56}


static func _board(k: Kit, z: Variant) -> void:
	var mid := Vector2(6.5, -4.0)
	k.flat("f.sch", R(BX0, -6.0, BX1, -2.0), 0.0)
	k.sol_floor(R(BX0 - 0.7, -6.7, BX1 + 0.6, -1.3), 0.0, 0.5)
	var ops: Array = []
	for x: float in SEATS:
		ops.append(_seat(x))
	for d: Dictionary in [D_L1, D_L2, D_MESS]:
		ops.append({"s": float(d["x"]) - BX0, "w": d["w"], "h": d["h"], "rise": d["rise"], "n": d.get("n", 10), "foot": -0.026})
	ops.append({"s": 1.45 - BX0, "w": 0.96, "h": 1.30, "y": 0.80, "rise": 0.60, "deep": 0.42, "shut": true, "fill": "m.sch.lime", "fill_d": 0.42})      # (where the sponges are wrung out)
	var nr := M.Flat.new(Vector2(BX0, -6.0), Vector2(BX1, -6.0), mid)
	M.wall(k, "m.sch.lime", nr, 0.6, 0.0, LOW + 0.01, ops, {"sillkey": "m.hone"})
	Rd.foot(k, "m.hone", nr, ops)
	for op: Dictionary in ops:
		if op.has("foot"):      # (as far as the door)
			Rd.foot_in(k, "m.hone", nr, op, 1.12, false)
	for x: float in SEATS:
		_bars(k, "m.sch.oak", nr, _seat(x), 3, 0.44, 0.535, 0.026)
	var south: Array = []
	for d: Dictionary in [D_STUDY, D_SLOW, D_MASTER]:
		south.append({"s": float(d["x"]) - BX0, "w": d["w"], "h": d["h"], "rise": 0.0, "head": "flat"})
	M.wall(k, "m.sch.lime", M.Flat.new(Vector2(BX0, -2.0), Vector2(BX1, -2.0), mid), 0.6, 0.0, LOW + 0.01, south, {"sillkey": "m.hone"})
	for d: Dictionary in [D_L1, D_L2, D_MESS]:
		_haunch(k, Vector3(d["x"], 0, 0), -7.2, -6.0, d["w"], d["h"], d["rise"])
	# the vault, and what of the walls stands up into it
	var n := 120
	var acc := 0.0
	for j in n:
		var x0 := lerpf(BX0, BX1, float(j) / n)
		var x1 := lerpf(BX0, BX1, float(j + 1) / n)
		var y0 := wave(x0)
		var y1 := wave(x1)
		var l := Vector2(x1 - x0, y1 - y0).length()
		var n0 := _nw(x0, 1.0)
		var n1 := _nw(x1, -1.0)
		M.q4(k, "m.brick", [Vector3(x0, y0, -6), Vector3(x0, y0, -2), Vector3(x1, y1, -2), Vector3(x1, y1, -6)], [n0, n0, n1, n1], [V(0, -acc), V(4, -acc), V(4, -acc - l), V(0, -acc - l)])
		acc += l
		for q: Array in [[-6.0, 1.0], [-2.0, -1.0]]:
			var zz: float = q[0]
			k.face("m.sch.lime", PackedVector3Array([Vector3(x0, LOW, zz), Vector3(x1, LOW, zz), Vector3(x1, y1, zz), Vector3(x0, y0, zz)]), Vector3(0, 0, q[1]))
	for x: float in TROUGHS:
		M.rib(k, "m.hone", Vector3(x, 2.68, -4.0), Vector3(0, 0, 1), 3.99, 0.34, 0.46, 0.22, {"solid": false})
		k.bx("m.hone", x - 0.23, 0.0, -6.0, x + 0.23, 2.70, -5.80, 0.02, "nb")
		k.bx("m.hone", x - 0.29, 0.0, -6.0, x + 0.29, 0.16, -5.74, 0.02, "nb")
		k.bx("m.hone", x - 0.29, 2.56, -6.0, x + 0.29, 2.72, -5.72, 0.03, "n")
		k.bx("m.hone", x - 0.27, 2.70, -2.24, x + 0.27, 2.80, -2.0, 0.03, "s")
		k.sol_box(x - 0.27, 0.0, -6.0, x + 0.27, 2.7, -5.76)
	# the slate, from end to end
	var cuts: Array = []
	for d: Dictionary in [D_STUDY, D_SLOW, D_MASTER]:
		cuts.append([float(d["x"]) - float(d["w"]) * 0.5, float(d["x"]) + float(d["w"]) * 0.5, d["h"]])
	var x := BX1 - 0.02
	for q: Array in cuts + [[BX0 + 0.02, BX0 + 0.02, 0.0]]:
		_slate(k, float(q[1]), x, 0.80, 2.60, -2.035, 0.0)
		for e: Array in [[0.0, 0.74, 0.030], [0.74, 0.80, 0.085], [2.60, 2.67, 0.055]]:
			k.bx("m.sch.oak", q[1], e[0], -2.0 - float(e[2]), x, e[1], -2.0, 0.006 if float(e[0]) > 0.1 else 0.0, "s")
		if float(q[2]) > 0.0:
			_slate(k, q[0], q[1], q[2], 2.60, -2.035, 0.0)
			k.quad("m.sch.oak", Vector3(q[0], q[2], -2.035), Vector3(q[1], q[2], -2.035), Vector3(q[1], q[2], -2.0), Vector3(q[0], q[2], -2.0), Vector3.DOWN)
			k.bx("m.sch.oak", q[0], 2.60, -2.055, q[1], 2.67, -2.0, 0.006, "s")
			for e: float in [q[0], q[1]]:
				k.quad("m.black", Vector3(e, 0.0, -2.036), Vector3(e, 0.0, -2.0), Vector3(e, 2.6, -2.0), Vector3(e, 2.6, -2.036), Vector3(1.0 if e == q[1] else -1.0, 0, 0) * -1.0)
		x = q[0]
	# what has been let fall
	var g := RandomNumberGenerator.new()
	g.seed = 45
	for j in 70:
		var px := g.randf_range(BX0 + 0.5, BX1 - 0.5)
		if px > 18.2 and px < 19.8 or absf(px - 0.4) < 0.7 or absf(px + 11.6) < 0.65 or px < -15.1:
			continue
		var on := g.randf() < 0.7
		var l := g.randf_range(0.014, 0.055)
		k.push(k.at(Vector3(px, 0.8035 if on else 0.004, -2.050 if on else -2.0 - g.randf_range(0.12, 0.4)), g.randf_range(-0.5, 0.5) + (PI * 0.5 if on else g.randf() * 3.0)))
		k.lathe_z("m.white" if g.randf() < 0.85 else "m.sand", Vector3.ZERO, 0.0055, l, 7, true)
		k.pop()
	k.push(k.at(Vector3(-15.82, 0.8045, -2.050), PI * 0.5))      # (and one that was put down)
	k.lathe_z("m.white", Vector3.ZERO, 0.0065, 0.060, 9, true)
	k.pop()
	for px: float in [26.0, 16.6, 5.7, -5.8, -14.6]:      # sponges, on strings
		k.tube("m.thread", PackedVector3Array([Vector3(px, 0.75, -2.088), Vector3(px + 0.02, 0.60, -2.10), Vector3(px + 0.05, 0.52, -2.075)]), 0.0022, 5)
		k.push(k.at(Vector3(px + 0.05, 0.47, -2.085), 0.3))
		k.bx("c.sch.wool", -0.055, -0.035, -0.035, 0.055, 0.035, 0.035, 0.016)
		k.pop()
	# the wringing place: a bowl of stone, a jug, a cloth
	k.push(k.at(Vector3(1.45, 0.80, -6.20)))
	k.lathe("m.hone", PackedVector2Array([V(0.16, 0.0), V(0.24, 0.07), V(0.27, 0.14), V(0.255, 0.142), V(0.20, 0.06), V(0.0, 0.045)]), 30)
	k.pop()
	k.tube("m.brassd", PackedVector3Array([Vector3(1.45, 1.42, -6.42), Vector3(1.45, 1.46, -6.32), Vector3(1.45, 1.43, -6.24), Vector3(1.45, 1.36, -6.235)]), 0.013, 8, true)
	for q: Array in [[1.12, "c.sch.wool"], [1.78, "c.white"]]:
		k.bx(q[1], float(q[0]) - 0.10, 0.34, -5.985, float(q[0]) + 0.10, 0.74, -5.965, 0.006)
	# those who sit in the windows have made them comfortable
	for j in SEATS.size():
		var c: float = SEATS[j]
		k.bx(["c.maro", "c.sch.wool", "c.dark"][j % 3], c - 1.02, 0.463, -6.50, c + 1.02, 0.525, -6.03, 0.024)
		k.sol_box(c - 1.1, 0.0, -6.6, c + 1.1, 0.50, -6.0)
	k.put(P.open_book(k), k.at(Vector3(4.05, 0.527, -6.24), 0.35))
	k.put(P.open_book(k), k.at(Vector3(-10.75, 0.527, -6.26), -0.25))
	k.bx("c.maro", 19.95, 0.527, -6.44, 20.25, 0.60, -6.12, 0.02)
	# steps, to reach the top line with; they stand where they were wanted
	k.push(k.at(Vector3(6.15, 0, -2.42), PI))
	for j in 2:
		k.bx("m.sch.ash", -0.30, 0.20 * (j + 1) - 0.03, -0.26 + 0.24 * j, 0.30, 0.20 * (j + 1), 0.0 + 0.24 * j, 0.006)
	for s: float in [-1.0, 1.0]:
		P.slab(k, "m.sch.ash", PackedVector2Array([V(s * 0.285 - 0.012, 0.0), V(s * 0.285 + 0.012, 0.0), V(s * 0.285 + 0.012, 0.18), V(s * 0.285 - 0.012, 0.18)]), -0.24, 0.23)
		k.bx("m.sch.ash", s * 0.285 - 0.012, 0.18, -0.01, s * 0.285 + 0.012, 0.38, 0.23, 0.0, "b")
	k.pop()
	k.sol_box(5.84, 0.0, -2.67, 6.46, 0.38, -2.14)
	# the chalk that is being used, on a cord by the place
	var cx := BX1 - NOW - 0.16
	k.tube("m.thread", PackedVector3Array([Vector3(cx, 2.62, -2.06), Vector3(cx + 0.012, 1.9, -2.075), Vector3(cx, 1.40, -2.08)]), 0.0022, 5)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.UP, 0.0), Vector3(cx, 1.365, -2.08)))
	k.lathe_z("m.white", Vector3.ZERO, 0.0075, 0.075, 9, true)
	k.pop()
	_z_chalk(z, cx)


static func _slate(k: Kit, xa: float, xb: float, y0: float, y1: float, zz: float, _d: float) -> void:
	M.q4(k, "m.sch.slate", [Vector3(xb, y0, zz), Vector3(xa, y0, zz), Vector3(xa, y1, zz), Vector3(xb, y1, zz)], [Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD],
		[V(BX1 - xb, y0), V(BX1 - xa, y0), V(BX1 - xa, y1), V(BX1 - xb, y1)])


static func _z_chalk(z: Variant, cx: float) -> void:
	var host: Node = z.host
	var mat := (z.mats as RefCounted).call("mat", "m.sch.slate") as ShaderMaterial
	var st := {"more": 0.0, "want": 0.0}
	z.tick(func(dt: float) -> void:
		if float(st["more"]) != float(st["want"]):
			st["more"] = move_toward(float(st["more"]), float(st["want"]), dt * 0.5)
			mat.set_shader_parameter("more", st["more"]))
	z.use(Vector3(cx, 1.45, -2.75), "Take the chalk", func(_c: Dictionary) -> bool:
		if float(st["want"]) > 0.0:
			host.call("toast", "The next line", "It is for somebody else.", 6.0)
			return true
		st["want"] = 1.0
		host.call("sound", "stone", z.transform * Vector3(cx, 1.4, -2.1), 0.25)
		host.call("toast", "The next line", "It is there already. One knows the hand.", 8.0)
		return true, {"sub": "The argument has got as far as this", "reach": 2.0, "toward": Vector3(cx, 1.45, -2.05), "box": [cx - 0.03, 1.30, -2.11, cx + 0.05, 2.62, -2.05]})


## the shoulders of a curved opening are solid too (its middle at c on the floor, z going through)
static func _haunch(k: Kit, c: Vector3, z0: float, z1: float, w: float, h: float, r: float) -> void:
	var hw := w * 0.5
	for q: Array in [[1.0, 0.86], [0.86, 0.71], [0.71, 0.55]]:
		var y := h - r * float(q[1]) * float(q[1])
		for s: float in [-1.0, 1.0]:
			k.sol_box(c.x + s * hw * float(q[0]), y, z0, c.x + s * hw * float(q[1]), h + 0.1, z1)


# ------------------------------------------------------------------ Wet Feet
## THE WAY THROUGH TO THE ROUND. Its arch is given 1.72 m here, and is drawn, and solid, for one (ls_mason.gd, `_fit`: an opening goes no deeper than its wall): for 75 cm there was nothing, neither
## a floor nor an arch. So that is laid from this side: a stone to walk on, a lining that passes from this arch into that one, which is lower in its shoulders, and a rib of stone over the joint
const HUB := Vector2(60.0, -4.0)     # its middle, from here
static func _through(k: Kit, mid: Vector2) -> void:
	var there := func(u: float, y: float, r: float) -> Vector3: return Vector3(HUB.x - cos(u / 23.6) * r, y, HUB.y + sin(u / 23.6) * r)
	# (the lining begins on the very points on which the wall's own reveal ends, and ends under the rib)
	var run := M.Flat.new(Vector2(34, -4) - Vector2(0, 1) * 8.06 * 0.5, Vector2(34, -4) + Vector2(0, 1) * 8.06 * 0.5, mid)
	var way := {"w": 3.0, "h": 3.8, "rise": 2.4, "n": 14}
	var l0 := M.line({"s": 4.03, "w": 3.0, "h": 3.8, "rise": 2.0, "n": 28}, 4.03, 0.0, 0.0)
	var l1 := M.line(way, 0.0, 0.015, 0.0)
	var at0 := PackedVector3Array()
	var at1 := PackedVector3Array()
	var n0 := PackedVector3Array()
	var n1 := PackedVector3Array()
	for j in l0.size():
		var f := 0.0 if j == 0 else (float(l1.size() - 1) if j == l0.size() - 1 else 1.0 + (j - 1) * 0.5)
		var i := mini(int(f), l1.size() - 2)
		var q: Vector2 = (l1[i][0] as Vector2).lerp(l1[i + 1][0], f - i)
		var e: Vector2 = (l1[i][1] as Vector2).lerp(l1[i + 1][1], f - i).normalized()
		var d: Vector2 = l0[j][1]
		at0.append(run.p((l0[j][0] as Vector2).x, (l0[j][0] as Vector2).y, 0.7))
		at1.append(there.call(q.x, q.y, 24.56))
		n0.append(Vector3(0, -d.y, -d.x))
		n1.append(Vector3(0, -e.y, -e.x))
	var acc := 0.0
	for j in at0.size() - 1:
		var ln := at0[j].distance_to(at0[j + 1])
		var n := [n0[j], n0[j + 1], n1[j + 1], n1[j]]
		if j == 0 or j == at0.size() - 2:      # (a jamb is flat)
			var flat := Vector3(0, 0, 1.0 if j == 0 else -1.0)
			n = [flat, flat, flat, flat]
		M.q4(k, "m.sch.lime", [at0[j], at0[j + 1], at1[j + 1], at1[j]], n, [V(0.7, -acc), V(0.7, -acc - ln), V(1.44, -acc - ln), V(1.44, -acc)])
		acc += ln
	# (the rib: its section, how far from the Round's middle and how far out of the line, and which way each face of it looks)
	var sec := PackedVector2Array([V(24.46, 0.07), V(24.46, -0.028), V(24.472, -0.040), V(24.648, -0.040), V(24.66, -0.028), V(24.66, 0.07)])
	var along := 0.0
	for i in sec.size() - 1:
		var a := M.line(way, 0.0, sec[i].y, 0.0)
		var b := M.line(way, 0.0, sec[i + 1].y, 0.0)
		var d := (sec[i + 1] - sec[i]).normalized()
		acc = 0.0
		for j in a.size() - 1:
			var c := [a[j], a[j + 1], b[j + 1], b[j]]
			var pt: Array = []
			var nt: Array = []
			for m in 4:
				var u: Vector2 = c[m][0]
				var e: Vector2 = c[m][1]
				if j == 0 or j == a.size() - 2:
					e = Vector2(-1.0 if j == 0 else 1.0, 0)
				pt.append(there.call(u.x, u.y, sec[i if m < 2 else i + 1].x))
				nt.append(Vector3(cos(u.x / 23.6), 0, -sin(u.x / 23.6)) * -d.y - Vector3(0, e.y, e.x).normalized() * d.x)
			var ln: float = (a[j][0] as Vector2).distance_to(a[j + 1][0])
			M.q4(k, "m.hone", pt, nt, [V(acc, along), V(acc + ln, along), V(acc + ln, along + sec[i].distance_to(sec[i + 1])), V(acc, along + sec[i].distance_to(sec[i + 1]))])
			acc += ln
		along += sec[i].distance_to(sec[i + 1])
	for j in 8:
		var u0 := lerpf(-1.62, 1.62, j / 8.0)
		var u1 := lerpf(-1.62, 1.62, (j + 1) / 8.0)
		k.quad("m.hone", Vector3(34.695, 0.0035, HUB.y + u0), there.call(u0, 0.0035, 24.56), there.call(u1, 0.0035, 24.56), Vector3(34.695, 0.0035, HUB.y + u1), Vector3.UP)
	k.bx("m.hone", 35.34, -0.02, HUB.y - 1.53, 35.58, 0.014, HUB.y + 1.53, 0.006, "b")
	k.sol_floor(R(34.3, -5.9, 35.65, -2.1), 0.0, 0.5)
	for e: float in [-1.0, 1.0]:
		k.sol_box(34.6, 0.0, minf(HUB.y + e * 1.5, HUB.y + e * 1.95), 35.5, 3.9, maxf(HUB.y + e * 1.5, HUB.y + e * 1.95))


static func _lobby(k: Kit, _z: Variant) -> void:
	var mid := Vector2(32, -4)
	k.flat("f.sch.flag", R(30, -8, 34, 0), 0.0)
	k.flat("f.sch", R(29, -5.4, 30, -2.6), 0.0)
	k.sol_floor(R(29.4, -8.4, 34.4, 0.4), 0.0, 0.5)
	_through(k, mid)
	M.vault(k, "m.brick", Vector2(29.99, -4), Vector2(34.01, -4), 8.0, 2.10, 2.45)
	M.wall(k, "m.sch.lime", M.Flat.new(Vector2(30, -8), Vector2(34, -8), mid), 0.5, 0.0, 2.12)
	M.wall(k, "m.sch.lime", M.Flat.new(Vector2(30, 0), Vector2(34, 0), mid), 0.5, 0.0, 2.12)
	_end(k, "m.sch.lime", Vector2(34, -4), Vector2(0, 1), mid, 8.0, 2.10, 2.45, [{"s": 4.0, "w": 3.0, "h": 3.8, "rise": 2.0, "n": 28}], {"t": 0.7, "sillkey": "m.hone"})
	_end(k, "m.sch.lime", Vector2(30, -4), Vector2(0, 1), mid, 8.0, 2.10, 2.45, [{"s": 4.0, "w": 2.8, "h": 3.4, "rise": 1.7, "n": 28}], {"t": 0.5, "sillkey": "m.hone"})
	# (the corridor's end of it)
	M.wall(k, "m.sch.lime", M.Flat.new(Vector2(BX1, -6), Vector2(BX1, -2), Vector2(20, -4)), 0.5, 0.0, LOW + HIGH + 0.02, [{"s": 2.0, "w": 2.8, "h": 3.4, "rise": 1.7, "n": 28}], {"sillkey": "m.hone"})
	Rd.foot(k, "m.hone", M.Flat.new(Vector2(BX1, -6), Vector2(BX1, -2), Vector2(20, -4)), [{"s": 2.0, "w": 2.8}])
	for q: Array in [[29.0, 30.0, 2.8, 3.4, 1.7], [34.0, 34.7, 3.0, 3.8, 2.0]]:
		k.push(k.at(Vector3(0, 0, -4), PI * 0.5))
		_haunch(k, Vector3.ZERO, float(q[0]), float(q[1]), q[2], q[3], q[4])
		k.pop()
	M.band(k, "m.hone", M.Flat.new(Vector2(34, -8), Vector2(34, 0), mid), {"s": 4.0, "w": 3.0, "h": 3.8, "rise": 2.0, "n": 28}, 0.0, 0.16, -0.04, 0.0)
	M.band(k, "m.hone", M.Flat.new(Vector2(30, -8), Vector2(30, 0), mid), {"s": 4.0, "w": 2.8, "h": 3.4, "rise": 1.7, "n": 28}, 0.0, 0.16, -0.04, 0.0)
	# the walls: a foot of stone, and a wash as high as those who lean on it
	for q: Array in [[Vector2(30, -8), Vector2(34, -8), 0.0, 0.0], [Vector2(30, 0), Vector2(34, 0), 0.0, 0.0], [Vector2(30, -8), Vector2(30, 0), 1.55, 1.36], [Vector2(34, -8), Vector2(34, 0), 1.65, 1.50]]:
		var run := M.Flat.new(q[0], q[1], mid)
		var gaps: Array = [V(4.0 - float(q[2]), 4.0 + float(q[2]))] if float(q[2]) > 0.0 else []
		var high: Array = [V(4.0 - float(q[3]), 4.0 + float(q[3]))] if float(q[3]) > 0.0 else []
		P.mould(k, "m.hone", run, 0.0, P.skirting(0.14, 0.025), gaps)
		P.strip(k, "m.sch.wash", run, 0.12, 0.90, 0.003, gaps)
		P.strip(k, "m.sch.wash", run, 0.935, 0.952, 0.003, gaps)
		for y: float in [1.885, 2.075]:
			P.strip(k, "m.hone", run, y, y + 0.020, 0.020, high)
	# under the vault a row of tiles, and a small foot in each: 78, one to a class and one to come. From the door to the Round they go round either half of the room, and in at the arch
	for e: float in [-1.0, 1.0]:
		var no := 0 if e < 0.0 else 100
		_feet(k, V(34, -4.0 + e * 1.50), V(34, -4.0 + e * 4.0), mid, 11, no)
		_feet(k, V(34, -4.0 + e * 4.0), V(30, -4.0 + e * 4.0), mid, 17, no + 11)
		_feet(k, V(30, -4.0 + e * 4.0), V(30, -4.0 + e * 1.36), mid, 11, no + 28)
	# and what the room is called after: one has walked, and one has run
	M.q4(k, "x.sch.print", [Vector3(30.50, 0.0058, -2.48), Vector3(31.60, 0.0058, -2.48), Vector3(31.60, 0.0058, -1.38), Vector3(30.50, 0.0058, -1.38)], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [V(1999.45, -0.55), V(2000.55, -0.55), V(2000.55, 0.55), V(1999.45, 0.55)])      # (the puddle)
	_trail(k, PackedVector2Array([V(31.06, -1.92), V(30.98, -2.62), V(30.48, -3.36), V(29.60, -3.72), V(28.20, -3.86), V(24.80, -3.70)]), 0.365, 17, 0.215, 0.058, false)
	_trail(k, PackedVector2Array([V(31.30, -2.12), V(30.92, -3.30), V(30.00, -4.24), V(28.00, -4.72), V(21.00, -4.62)]), 0.76, 13, 0.230, 0.045, true)
	# the racks: small sandals, in pairs. A bench before each, to sit on while one does it
	var g := RandomNumberGenerator.new()
	g.seed = 160
	for s: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(32, 0, -4.0 + s * 4.0), 0.0 if s < 0.0 else PI))
		for y: float in [0.62, 0.86, 1.10, 1.34, 1.58]:
			k.bx("m.sch.ash", -1.72, y, 0.0, 1.72, y + 0.020, 0.25, 0.004, "n")
		for x: float in [-1.74, -0.58, 0.58, 1.74]:
			k.bx("m.sch.ash", x - 0.016, 0.0, 0.0, x + 0.016, 1.66, 0.26, 0.004, "n")
		k.sol_box(-1.76, 0.0, 0.0, 1.76, 1.66, 0.27)
		for r in 5:
			for c in 12:
				if g.randf() < 0.30:
					continue
				var x := -1.58 + 0.275 * c + 0.035 * float(c / 4)
				for e: float in [-1.0, 1.0]:
					k.put(_sandal(k, r % 2), k.at(Vector3(x + e * 0.048, 0.64 + 0.24 * r, 0.135 + g.randf_range(-0.012, 0.012)), g.randf_range(-0.12, 0.12)))
		k.put(P.bench(k, 2.9, "m.sch.ash", 0.30), k.at(Vector3(0, 0, 0.72)))
		k.sol_box(-1.45, 0.0, 0.56, 1.45, 0.455, 0.88)
		k.pop()
	for q: Array in [[31.35, -6.55, 0.4], [31.52, -6.42, 0.9], [33.0, -1.15, 3.3], [33.13, -1.32, 2.6]]:      # (these were in a hurry)
		k.put(_sandal(k, 0), k.at(Vector3(q[0], 0.002, q[1]), q[2]))
	# the post: every novice, every year, a cut
	var px := 30.0
	var pz := -5.80
	k.bx("m.sch.ash", px - 0.01, 0.0, pz - 0.10, px + 0.050, 1.845, pz + 0.12, 0.008)
	for c in 9:      # nine who have grown since
		var x := px + 0.0505
		var y := g.randf_range(0.82, 1.02)
		for t in g.randi_range(6, 11):
			var zz := pz - 0.082 + 0.0215 * c
			k.bx("m.black", x, y, zz - 0.0085, x + 0.0006, y + 0.0020, zz + 0.0085, 0.0, "w")
			y += maxf(0.004, 0.060 - 0.0052 * t + g.randf_range(-0.008, 0.008))
	k.bx("m.black", px + 0.0504, 1.166, pz - 0.085, px + 0.0516, 1.190, pz + 0.10, 0.0, "w")      # and one who has not
	k.bx("m.parch", px + 0.051, 1.20, pz + 0.004, px + 0.0522, 1.222, pz + 0.095, 0.0, "w")
	for j in 4:      # (a name)
		k.put(P.sigil(k, [3, 0, 6, 2][j], "m.black", false), Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(0.017, 0.017, 0.020)), Vector3(px + 0.0522, 1.211, pz + 0.0835 - 0.0225 * j)))
	# a trough to wash them in, and a towel that is always wet
	k.push(k.at(Vector3(30.36, 0, -1.55), PI * 0.5))
	k.bx("m.hone", -0.62, 0.0, -0.33, 0.62, 0.30, 0.33, 0.0, "bt")
	k.band("m.hone", R(-0.622, -0.332, 0.622, 0.332), R(-0.497, -0.217, 0.497, 0.217), 0.30)
	for e: Array in [[Vector3(-0.5, 0, -0.22), Vector3(0.5, 0, -0.22), Vector3.BACK], [Vector3(0.5, 0, 0.22), Vector3(-0.5, 0, 0.22), Vector3.FORWARD], [Vector3(0.5, 0, -0.22), Vector3(0.5, 0, 0.22), Vector3.LEFT], [Vector3(-0.5, 0, 0.22), Vector3(-0.5, 0, -0.22), Vector3.RIGHT]]:
		k.quad("m.hone", (e[0] as Vector3) + Vector3(0, 0.10, 0), (e[1] as Vector3) + Vector3(0, 0.10, 0), (e[1] as Vector3) + Vector3(0, 0.30, 0), (e[0] as Vector3) + Vector3(0, 0.30, 0), e[2])
	k.flat("m.hone", R(-0.5, -0.22, 0.5, 0.22), 0.10)
	k.flat("water.sch", R(-0.5, -0.22, 0.5, 0.22), 0.215)
	k.tube("m.brassd", PackedVector3Array([Vector3(0, 0.72, -0.345), Vector3(0, 0.76, -0.24), Vector3(0, 0.74, -0.14), Vector3(0, 0.67, -0.12)]), 0.014, 8, true)
	k.sol_box(-0.62, 0.0, -0.33, 0.62, 0.34, 0.33)
	k.pop()
	k.tube("m.brassd", PackedVector3Array([Vector3(30.0, 1.42, -0.95), Vector3(30.10, 1.42, -0.95), Vector3(30.10, 1.42, -0.45), Vector3(30.0, 1.42, -0.45)]), 0.009, 7)
	k.bx("c.white", 30.085, 0.80, -0.90, 30.115, 1.435, -0.52, 0.008)


## a row of n tiles along a wall, from p0 to p1, which is the way the feet in them walk; from: the first one's number (ls_school_feet.gdshader)
static func _feet(k: Kit, p0: Vector2, p1: Vector2, toward: Vector2, n: int, from: int) -> void:
	var run := M.Flat.new(p0, p1, toward)
	var u0 := float(from)
	var u1 := float(from + n)
	if Vector3.UP.cross(run.n(0.0)).dot(run.t(0.0)) < 0.0:      # (to the left, as one looks at them)
		u0 = 1000.0 - u0
		u1 = 1000.0 - u1
	var nn := run.n(0.0)
	M.q4(k, "m.sch.feet", [run.p(0.0, 1.904, -0.012), run.p(run.L, 1.904, -0.012), run.p(run.L, 2.076, -0.012), run.p(0.0, 2.076, -0.012)], [nn, nn, nn, nn], [V(u0, 1), V(u1, 1), V(u1, 0), V(u0, 0)])


## wet feet across a floor, n of them, away from the water: each is drier than the one before (ls_school_print.gdshader)
static func _trail(k: Kit, way: PackedVector2Array, step: float, n: int, long: float, wide: float, ran: bool) -> void:
	var c := Curve2D.new()
	for p: Vector2 in way:
		c.add_point(p)
	for i in n:
		var d := 0.28 + step * i
		var q := (c.sample_baked(d + 0.28) - c.sample_baked(d - 0.28)).normalized()      # the way they go
		var left := 1.0 if i % 2 == 0 else -1.0
		var o := (c.sample_baked(d - 0.28) + c.sample_baked(d) * 2.0 + c.sample_baked(d + 0.28)) * 0.25 - V(-q.y, q.x) * wide * left
		var f := q.rotated(-0.10 * left)      # (toes out)
		var x := V(-f.y, f.x)
		var pt: Array = []
		var uv: Array = []
		for e: Vector2 in [V(-0.36, -0.60), V(0.36, -0.60), V(0.36, 0.60), V(-0.36, 0.60)]:
			var w := o + (x * e.x + f * e.y) * long
			pt.append(Vector3(w.x, 0.0062, w.y))
			uv.append(V(20.0 * i + (1000.0 if ran else 0.0) + e.x * left, e.y))
		M.q4(k, "x.sch.print", pt, [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], uv)


## a small sandal (part): a sole, and a strap
static func _sandal(k: Kit, v: int) -> String:
	var nm := "sch_sandal_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 22.0)
	var sole := PackedVector2Array()
	for j in 14:
		var a := TAU * j / 14.0
		var zz := cos(a) * 0.098
		sole.append(V(sin(a) * (0.034 if zz > 0.0 else 0.028) - (0.004 if absf(zz) < 0.04 else 0.0), zz))
	p.prism("m.sch.timb" if v == 0 else "c.dark", sole, 0.0, 0.013, {"bot": false})
	p.tube("c.maro" if v == 0 else "m.rope", PackedVector3Array([Vector3(-0.031, 0.010, 0.022), Vector3(-0.018, 0.034, 0.036), Vector3(0.0, 0.040, 0.044), Vector3(0.018, 0.034, 0.036), Vector3(0.031, 0.010, 0.022)]), 0.0055, 5)
	return nm


# ------------------------------------------------------------------ slow water
## the ceiling: on three sides it begins behind the last row of heads, bends over, crests, and comes down to a point; and it has the rings in it that a drop makes, eight of them,
## going out from there. The fourth side, where the door is, stands up straight, for the light to fall on
const SPRING := 3.30
const CREST := 7.50
const SPAN := 3.70


const ROUND := 4.0                    # the wall goes round behind the last step, as the steps do: there are no corners to look into


## how far one is from the wall (but for the north one, which is flat)
static func _within(x: float, zz: float) -> float:
	var cz := S1.y - ROUND
	if zz > cz and (x < S0.x + ROUND or x > S1.x - ROUND):
		return ROUND - Vector2(x - clampf(x, S0.x + ROUND, S1.x - ROUND), zz - cz).length()
	return minf(minf(x - S0.x, S1.x - x), S1.y - zz)


static func _shell(x: float, zz: float) -> float:
	var dw := maxf(0.0, _within(x, zz))
	var q := 1.0 - minf(dw, SPAN) / SPAN
	var cove := SPRING + (CREST - SPRING) * (1.0 - q * q)
	var qn := 1.0 - minf(maxf(zz - S0.y, 0.0), 2.6) / 2.6
	return smin(cove, WALL + (CREST - WALL) * (1.0 - qn * qn), 0.25)


static func hang(x: float, zz: float) -> float:
	var r := Vector2(x, zz).distance_to(C)
	var tip := TIP + 2.75 * (1.0 - exp(-pow(r / 1.30, 1.22)))
	var y := smin(_shell(x, zz), tip, 0.85)
	var edge := smoothstep(0.0, 1.2, minf(_within(x, zz), zz - S0.y))
	return y - 0.050 * cos(23.0 * log(1.0 + r / 1.5)) * smoothstep(0.5, 1.4, r) * exp(-r / 6.0) * edge


static func _nh(x: float, zz: float) -> Vector3:
	var e := 0.012
	return Vector3((hang(x + e, zz) - hang(x - e, zz)) / (2.0 * e), -1.0, (hang(x, zz + e) - hang(x, zz - e)) / (2.0 * e)).normalized()


const HAND := 1.524                   # the handle stands over a cushion of the last row
const SLOT := {"w": 0.13, "y": 4.93, "h": 1.05}      # one hand wide
const FALLS := 0.1117                 # what the light comes down by in a metre


## where the ceiling's south side is at this height, over the middle
static func _slit(y: float) -> float:
	var a := S1.y - 3.0
	var b := S1.y
	for j in 26:
		var m := (a + b) * 0.5
		if hang(C.x, m) > y:
			a = m
		else:
			b = m
	return (a + b) * 0.5


## where the wall one comes in by, and the two beside it, meet the floor they go round into it, a hand high: there is no corner there either.
## (And a sharp one would sparkle: along the line where two dark faces meet, the bounced light is reckoned for a face half way between them, and that one looks at the bright vault)
static func _cove(k: Kit, key: String) -> void:
	const R0 := 0.075
	const N := 9
	var jamb := [float(D_SLOW["x"]) - float(D_SLOW["w"]) * 0.5, float(D_SLOW["x"]) + float(D_SLOW["w"]) * 0.5]
	for e in 2:
		var x: float = [S0.x, S1.x][e]
		var in_ := 1.0 if e == 0 else -1.0
		var side: Array = []
		var front: Array = []
		for i in N + 1:
			var a := PI * 0.5 * i / N
			var o := R0 * (1.0 - cos(a))
			var y := R0 * (1.0 - sin(a))
			side.append(PackedVector3Array([Vector3(x + in_ * o, y, UEND), Vector3(x + in_ * o, y, S0.y + o)]))
			front.append(PackedVector3Array([Vector3(x + in_ * o, y, S0.y + o), Vector3(jamb[e], y, S0.y + o)]))
		k.sheet(key, side, false, -in_)
		k.sheet(key, front, false, -in_)
		for i in N:      # (what one sees of it in the doorway)
			var p0: Vector3 = (front[i] as PackedVector3Array)[1]
			var p1: Vector3 = (front[i + 1] as PackedVector3Array)[1]
			k.face(key, PackedVector3Array([Vector3(jamb[e], 0.0, S0.y), p0, p1]), Vector3(in_, 0, 0))


static func _slow(k: Kit, z: Variant) -> void:
	var key := "m.sch.grey"
	k.flat("f.sch.grey", R(S0.x - 0.04, S0.y - 0.04, S1.x + 0.04, S1.y + 0.04), 0.0)      # (it goes under the walls: a floor that only touches them shows a bright thread there)
	k.sol_floor(R(S0.x - 0.3, S0.y - 0.7, S1.x + 0.3, S1.y + 0.3), 0.0, 0.5)
	M.wall(k, key, M.Flat.new(Vector2(S0.x, S0.y), Vector2(S1.x, S0.y), C), 0.6, 0.0, SPRING, [{"s": D_SLOW["x"] - S0.x, "w": D_SLOW["w"], "h": D_SLOW["h"], "rise": 0.0, "head": "flat"}], {"sillkey": "m.hone"})
	_cove(k, key)
	M.wall(k, key, M.Flat.new(Vector2(S0.x + ROUND, S1.y), Vector2(S1.x - ROUND, S1.y), C), 0.7, 0.0, SPRING + 0.02)
	for x: float in [S0.x, S1.x]:
		M.wall(k, key, M.Flat.new(Vector2(x, S0.y), Vector2(x, S1.y - ROUND), C), 0.5, 0.0, SPRING + 0.02)
		var e := -1.0 if x < 0.0 else 1.0
		var c := Vector2(x - e * ROUND, S1.y - ROUND)
		for j in 24:
			var a0 := PI * 0.5 * j / 24.0
			var a1 := PI * 0.5 * (j + 1) / 24.0
			var d0 := Vector2(e * cos(a0), sin(a0))
			var d1 := Vector2(e * cos(a1), sin(a1))
			var p0 := c + d0 * ROUND
			var p1 := c + d1 * ROUND
			var n0 := Vector3(-d0.x, 0, -d0.y)
			var n1 := Vector3(-d1.x, 0, -d1.y)
			M.q4(k, key, [Vector3(p0.x, 0, p0.y), Vector3(p1.x, 0, p1.y), Vector3(p1.x, SPRING + 0.02, p1.y), Vector3(p0.x, SPRING + 0.02, p0.y)], [n0, n1, n1, n0], [V(a0 * ROUND, 0.0), V(a1 * ROUND, 0.0), V(a1 * ROUND, -SPRING - 0.02), V(a0 * ROUND, -SPRING - 0.02)])
		for j in 8:
			var hull := PackedVector3Array()
			for q: float in [ROUND, ROUND + 0.5]:
				for i in 2:
					var a := PI * 0.5 * (j + i) / 8.0
					for y: float in [0.0, SPRING]:
						hull.append(Vector3(c.x + e * cos(a) * q, y, c.y + sin(a) * q))
			k.sol_hull(hull)
	# the ceiling, on rays from its point
	var ends: Array = []
	for e: Array in [[Vector2(S0.x, S0.y), Vector2(S1.x, S0.y), 56], [Vector2(S1.x, S0.y), Vector2(S1.x, S1.y - ROUND), 24]]:
		for j in int(e[2]):
			ends.append((e[0] as Vector2).lerp(e[1], float(j) / float(e[2])))
	for j in 24:
		var a := PI * 0.5 * j / 24.0
		ends.append(Vector2(S1.x - ROUND + cos(a) * ROUND, S1.y - ROUND + sin(a) * ROUND))
	for j in 14:
		ends.append(Vector2(lerpf(S1.x - ROUND, S0.x + ROUND, j / 14.0), S1.y))
	for j in 24:
		var a := PI * 0.5 * (1.0 - j / 24.0)
		ends.append(Vector2(S0.x + ROUND - cos(a) * ROUND, S1.y - ROUND + sin(a) * ROUND))
	for j in 24:
		ends.append(Vector2(S0.x, lerpf(S1.y - ROUND, S0.y, j / 24.0)))
	for j in 56:
		var a: Vector2 = ends[j]
		var b: Vector2 = ends[j + 1]
		var ya := hang(a.x, a.y)
		var yb := hang(b.x, b.y)
		M.q4(k, key, [Vector3(a.x, SPRING, a.y), Vector3(b.x, SPRING, b.y), Vector3(b.x, maxf(yb, SPRING), b.y), Vector3(a.x, maxf(ya, SPRING), a.y)], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK], [V(a.x - S0.x, -SPRING), V(b.x - S0.x, -SPRING), V(b.x - S0.x, -yb), V(a.x - S0.x, -ya)])
	var rows := 74
	var pts: Array = []
	var nor: Array = []
	var far: Array = []
	for e: Vector2 in ends:
		var row := PackedVector3Array()
		var rn := PackedVector3Array()
		var ru := PackedFloat32Array([0.0])
		for j in rows + 1:
			var f := float(j) / rows
			var p := C.lerp(e, 0.0040 + 0.9960 * pow(f, 1.42))
			row.append(Vector3(p.x, hang(p.x, p.y), p.y))
			rn.append(_nh(p.x, p.y))
			if j > 0:
				ru.append(ru[j - 1] + row[j].distance_to(row[j - 1]))
		pts.append(row)
		nor.append(rn)
		far.append(ru)
	for a in pts.size():
		var b := (a + 1) % pts.size()
		for j in rows:
			var p := [pts[a][j], pts[b][j], pts[b][j + 1], pts[a][j + 1]]
			var u: Array = []
			for q: Array in [[a, j], [b, j], [b, j + 1], [a, j + 1]]:      # (the plaster was laid on from the point outwards, and is not stretched where it stands steep)
				var pp: Vector3 = pts[q[0]][q[1]]
				var d := (Vector2(pp.x, pp.z) - C).normalized() * float(far[q[0]][q[1]])
				u.append(d)
			M.q4(k, key, p, [nor[a][j], nor[b][j], nor[b][j + 1], nor[a][j + 1]], u)
	# where the light comes in: a slit, bronze along its edges, and one cannot see out of it
	var was := Vector3.ZERO
	var left := PackedVector3Array()
	var right := PackedVector3Array()
	for j in 15:
		var y := float(SLOT["y"]) + float(SLOT["h"]) * j / 14.0
		var q := Vector3(C.x, y, _slit(y))
		var n := _nh(C.x, q.z)
		q += n * 0.012
		left.append(q - Vector3(float(SLOT["w"]) * 0.5, 0, 0))
		right.append(q + Vector3(float(SLOT["w"]) * 0.5, 0, 0))
		if j > 0:
			var h := Vector3(float(SLOT["w"]) * 0.5, 0, 0)
			M.q4(k, "p.sch.slot", [was - h, was + h, q + h, q - h], [n, n, n, n], [V(-0.065, was.y), V(0.065, was.y), V(0.065, q.y), V(-0.065, q.y)])
		was = q
	k.tube("m.brzd", left, 0.015, 7, true)
	k.tube("m.brzd", right, 0.015, 7, true)
	for j: int in [0, 14]:
		k.tube("m.brzd", PackedVector3Array([left[j], right[j]]), 0.015, 7, true)
	# who keeps it on the drop: a handle, and a rod that goes up to it
	var hx := HAND
	k.push(k.at(Vector3(hx, 1.58, S1.y), PI))
	k.lathe_z("m.brzd", Vector3(0, 0, 0), 0.075, 0.022, 26)
	k.tube("m.brzd", PackedVector3Array([Vector3(0, 0, 0.02), Vector3(0, 0, 0.075)]), 0.012, 10, true)
	k.tube("m.brassl", Kit.bend(PackedVector3Array([Vector3(0, 0, 0.066), Vector3(0.115, -0.045, 0.066), Vector3(0.115, -0.045, 0.150)]), 0.02, 4), PackedFloat32Array([0.0085, 0.008, 0.008, 0.008, 0.010, 0.013, 0.014, 0.012]).slice(0, Kit.bend(PackedVector3Array([Vector3(0, 0, 0.066), Vector3(0.115, -0.045, 0.066), Vector3(0.115, -0.045, 0.150)]), 0.02, 4).size()), 9, true)
	k.pop()
	var rod := PackedVector3Array([Vector3(hx, 1.58, S1.y - 0.030), Vector3(hx, SPRING - 0.02, S1.y - 0.030)])
	for j in 8:
		var zz := _slit(lerpf(SPRING + 0.12, 5.45, j / 7.0))
		rod.append(Vector3(hx, hang(hx, zz), zz) + _nh(hx, zz) * 0.035)
	var bend := _slit(5.45)
	for j in 3:
		var x := lerpf(hx - 0.30, C.x + 0.09, j / 2.0)
		rod.append(Vector3(x, hang(x, bend), bend) + _nh(x, bend) * 0.030)
	k.tube("m.brzd", rod, 0.0075, 7, true)
	for j: int in [1, 5, 9]:
		k.ball("m.brzd", rod[j], 0.017, 8)
	# the steps
	var line := PackedVector2Array()
	var total := _u_len(0.0)
	var cut: Array = [0.0]
	for j in 12:
		cut.append(_u_leg() + PI * 0.5 * CORNER * j / 11.0)
	for j in 12:
		cut.append(total - _u_leg() - PI * 0.5 * CORNER * (11 - j) / 11.0)
	cut.append(total)
	for s: float in cut:
		line.append(_u(0.0, s)[0])
	for i in line.size() - 1:
		var a := line[i]
		var b := line[i + 1]
		var na: Vector2 = -(_u(0.0, cut[i])[1] as Vector2)
		var nb: Vector2 = -(_u(0.0, cut[i + 1])[1] as Vector2)
		for r in 3:
			var d := TREAD * r
			var y := RISE * r
			var A := a + na * d
			var B := b + nb * d
			var n0 := Vector3(-na.x, 0, -na.y)
			var n1 := Vector3(-nb.x, 0, -nb.y)
			var u0 := float(cut[i]) * (1.0 + 0.3 * r)
			var u1 := float(cut[i + 1]) * (1.0 + 0.3 * r)
			M.q4(k, key, [Vector3(A.x, y, A.y), Vector3(B.x, y, B.y), Vector3(B.x, y + RISE - 0.02, B.y), Vector3(A.x, y + RISE - 0.02, A.y)], [n0, n1, n1, n0], [V(u0, -y), V(u1, -y), V(u1, -y - RISE), V(u0, -y - RISE)])
			var A1 := a + na * (d + 0.02)
			var B1 := b + nb * (d + 0.02)
			M.q4(k, key, [Vector3(A.x, y + RISE - 0.02, A.y), Vector3(B.x, y + RISE - 0.02, B.y), Vector3(B1.x, y + RISE, B1.y), Vector3(A1.x, y + RISE, A1.y)], [(n0 + Vector3.UP).normalized(), (n1 + Vector3.UP).normalized(), (n1 + Vector3.UP).normalized(), (n0 + Vector3.UP).normalized()], [V(u0, 0.0), V(u1, 0.0), V(u1, 0.03), V(u0, 0.03)])
			var A2 := a + na * (d + TREAD + (0.03 if r == 2 else 0.0))
			var B2 := b + nb * (d + TREAD + (0.03 if r == 2 else 0.0))
			k.face(key, PackedVector3Array([Vector3(A1.x, y + RISE, A1.y), Vector3(B1.x, y + RISE, B1.y), Vector3(B2.x, y + RISE, B2.y), Vector3(A2.x, y + RISE, A2.y)]), Vector3.UP)
			if A.distance_to(B) > 1e-3 or A2.distance_to(B2) > 1e-3:
				k.sol_hull(PackedVector3Array([Vector3(A.x, 0, A.y), Vector3(B.x, 0, B.y), Vector3(B2.x, 0, B2.y), Vector3(A2.x, 0, A2.y), Vector3(A.x, y + RISE, A.y), Vector3(B.x, y + RISE, B.y), Vector3(B2.x, y + RISE, B2.y), Vector3(A2.x, y + RISE, A2.y)]))
	for s: float in [-1.0, 1.0]:      # their ends, toward the door: a low wall each
		var xa := C.x + s * INN
		var xb := S0.x if s < 0.0 else S1.x
		k.bx(key, minf(xa, xb), 0.0, UEND - 0.24, maxf(xa, xb), 1.18, UEND, 0.03, "b" + ("w" if s < 0.0 else "e"))
		k.sol_box(minf(xa, xb), 0.0, UEND - 0.24, maxf(xa, xb), 1.18, UEND)
	for q: Array in _forty():
		var his := float(q[1]) > 0.8 and float(q[2]) > S1.y - 0.7 and absf(float(q[0]) - HAND) < 0.45      # (under the handle)
		k.put(P.cushion(k, "c.maro" if his else "c.sch.wool", true), k.at(Vector3(q[0], q[1], q[2]), P.face(q[3])))
	# the basin: black, and dry
	k.push(k.at(Vector3(C.x, 0, C.y)))
	k.lathe("m.sch.black", PackedVector2Array([V(0.46, 0.0), V(0.44, 0.10), V(0.52, 0.20), V(0.78, 0.33), V(1.12, 0.415), V(1.17, 0.44), V(1.17, 0.465), V(1.17, 0.465), V(1.12, 0.470), V(1.06, 0.452)]), 72)
	var dish := PackedVector2Array()
	for j in 17:
		var r := 1.06 * (1.0 - j / 16.0)
		dish.append(V(r, 0.235 + 0.217 * (r / 1.06) * (r / 1.06)))
	k.lathe("m.sch.black", dish, 72)
	k.pop()
	k.sol_cyl(Vector3(C.x, 0, C.y), 1.12, 0.46)
	# and the lip: no larger than a leaf
	k.push(k.at(Vector3(C.x, 0, C.y)))
	k.lathe("m.brzd", PackedVector2Array([V(0.0, 5.092), V(0.018, 5.094), V(0.040, 5.112), V(0.062, 5.145), V(0.084, 5.180), V(0.112, 5.218)]), 26)
	var leaf: Array = []
	for i in 13:
		var t := i / 12.0
		var w := 0.035 * sin(PI * (0.36 + 0.64 * t)) + 0.0008
		var back := 1.0 - t
		var row := PackedVector3Array()
		for j in 7:
			var u := j / 3.0 - 1.0
			row.append(Vector3(u * w, LIP + 0.004 + 0.150 * pow(back, 1.30) + 0.012 * u * u * sin(PI * t), 0.064 * pow(back, 1.05)))
		leaf.append(row)
	k.sheet("m.brzd", leaf, false, 1.0, true)
	k.pop()
	_water(k, z)


## the hour. (host.sim_hour goes round once in seventy-two minutes; an hour of it is three)
static func _water(_k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var mats: RefCounted = z.mats
	var moon := mats.call("mat", "x.sch.moon") as ShaderMaterial
	var wet := mats.call("mat", "x.sch.wet") as ShaderMaterial
	var q := Kit.new()
	var prof := PackedVector2Array()
	for j in 9:      # a drop that hangs: a round belly, and a neck over it. Its top is at nought
		var a := PI * 0.5 * j / 8.0
		prof.append(V(sin(a), -1.36 - cos(a)))
	for j in range(1, 10):
		var t := j / 9.0
		prof.append(V(0.30 + 0.70 * pow(cos(t * PI * 0.5), 1.35) - 0.03 * t, -1.36 + 1.36 * t))
	q.lathe("x.sch.drop", prof, 28)
	var hang_: Node3D = z.mover("sch.drop", q, Transform3D(Basis.IDENTITY, Vector3(C.x, LIP, C.y)), false)
	var b := Kit.new()
	b.ball("x.sch.drop", Vector3.ZERO, 1.0, 16, 1.25)
	var fall: Node3D = z.mover("sch.falls", b, Transform3D(Basis.IDENTITY, Vector3(C.x, LIP, C.y)), false)
	fall.visible = false
	var s := Kit.new()
	s.push(k_at(Vector3(C.x, 0.2395, C.y)))
	for j in 28:
		var a0 := TAU * j / 28.0
		var a1 := TAU * (j + 1) / 28.0
		var e0 := Vector2(cos(a0), sin(a0))
		var e1 := Vector2(cos(a1), sin(a1))
		M.q4(s, "x.sch.wet", [Vector3.ZERO, Vector3.ZERO, Vector3(e1.x * 0.24, 0.0112, e1.y * 0.24), Vector3(e0.x * 0.24, 0.0112, e0.y * 0.24)], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [Vector2.ZERO, Vector2.ZERO, e1, e0])
	s.pop()
	z.mover("sch.wet", s, Transform3D.IDENTITY, false)
	var st := {"was": -1.0, "since": -1.0, "t": -1.0, "wet": 0.0, "size": 0.015, "drawn": -1.0}
	z.tick(func(dt: float) -> void:
		var h: float = host.get("sim_hour")
		var f := fposmod(h, 1.0)
		var was: float = st["was"]
		var gone := fposmod(h - was, 24.0) if was >= 0.0 else 0.0
		var inside := _in_there(z)
		if was >= 0.0 and gone > 0.0 and gone < 0.10:
			if floorf(h) != floorf(was):      # on the hour
				st["t"] = 0.0
				if inside and float(st["since"]) >= 0.0 and fposmod(h - float(st["since"]), 24.0) > 0.96:
					host.call("deed", "novice", "One drop", "Nobody says anything. Somebody moves over on the step, to make room.")
				st["since"] = h if inside else -1.0
		elif was >= 0.0 and gone >= 0.10:      # (time was passed, not watched)
			st["since"] = -1.0
		if not inside:
			st["since"] = -1.0
		st["was"] = h
		if absf(f - float(st["drawn"])) > 0.0008:
			st["drawn"] = f
			var size := 0.006 + 0.0125 * pow(f, 0.45)
			var long := lerpf(0.50, 0.96, smoothstep(0.0, 0.7, f)) + 0.50 * smoothstep(0.965, 1.0, f)
			st["size"] = size
			hang_.transform = Transform3D(Basis.from_scale(Vector3(size, size * long, size)), Vector3(C.x, LIP + 0.004, C.y))
			moon.set_shader_parameter("grow", f)
		var t: float = st["t"]
		if t >= 0.0:
			t += dt
			var y := LIP - 0.06 - 4.9 * t * t
			fall.visible = y > 0.25
			fall.transform = Transform3D(Basis.from_scale(Vector3(0.015, 0.019, 0.015)), Vector3(C.x, y, C.y))
			if y <= 0.25:
				host.call("sound", "drop", z.transform * Vector3(C.x, 0.3, C.y), 1.0)
				st["wet"] = 1.0
				t = -1.0
			st["t"] = t
		if float(st["wet"]) > 0.0:
			st["wet"] = maxf(0.0, float(st["wet"]) - dt / 2.4)
			wet.set_shader_parameter("wet", st["wet"])
			wet.set_shader_parameter("ring", minf(1.0, (1.0 - float(st["wet"])) * 6.0)))
	z.lean(Vector3(C.x + 1.7, 1.15, S1.y - 3.0 * TREAD - 0.55), Vector3(C.x + 1.35, RISE + 0.92, S1.y - 3.0 * TREAD + 0.30), Vector3(C.x + 0.10, 4.75, C.y - 0.6), "Sit down and watch it", "It takes an hour", "It takes an hour", "Nobody has said when it began. There is nothing to be done about it but to stay.",
		{"reach": 2.0, "toward": Vector3(C.x + 1.35, RISE + 0.05, S1.y - 3.0 * TREAD + 0.42), "view": 40.0})


static func k_at(p: Vector3) -> Transform3D:
	return Transform3D(Basis.IDENTITY, p)


static func _in_there(z: Variant) -> bool:
	var host: Node = z.host
	if not bool(host.get("walk_mode")):
		return false
	var p: Vector3 = (z.transform as Transform3D).affine_inverse() * (host.call("eye_feet") as Vector3)
	return p.x > S0.x and p.x < S1.x and p.z > S0.y and p.z < S1.y and p.y > -0.5 and p.y < 3.0


# ------------------------------------------------------------------ what several rooms need
## a cross vault over a bay: four parts, meeting along its diagonals (as the Reading Room's Cloaks)
static func _groin(k: Kit, key: String, x0: float, x1: float, z0: float, z1: float, s: float, h: float) -> void:
	var c := Vector3((x0 + x1) * 0.5, 0, (z0 + z1) * 0.5)
	var n := 18
	for along in 2:
		var hw := (x1 - x0) * 0.5 if along == 0 else (z1 - z0) * 0.5
		var hd := (z1 - z0) * 0.5 if along == 0 else (x1 - x0) * 0.5
		var A := Vector3(1, 0, 0) if along == 0 else Vector3(0, 0, 1)
		var B := Vector3(0, 0, 1) if along == 0 else Vector3(1, 0, 0)
		for sd: float in [-1.0, 1.0]:
			var acc := 0.0
			for j in n:
				var q0 := -1.0 + 2.0 * j / n
				var q1 := -1.0 + 2.0 * (j + 1) / n
				var y0 := s + h * (1.0 - q0 * q0)
				var y1 := s + h * (1.0 - q1 * q1)
				var n0 := (A * (-2.0 * h * q0 / hw) - Vector3.UP).normalized()
				var n1 := (A * (-2.0 * h * q1 / hw) - Vector3.UP).normalized()
				var l := Vector2(hw * (q1 - q0), y1 - y0).length()
				var pt := func(q: float, y: float, f: float) -> Vector3: return c + A * hw * q + B * sd * hd * f + Vector3(0, y, 0)
				var u := func(f: float) -> float: return sd * hd * f
				M.q4(k, key, [pt.call(q0, y0, absf(q0)), pt.call(q0, y0, 1.0), pt.call(q1, y1, 1.0), pt.call(q1, y1, absf(q1))], [n0, n0, n1, n1],
					[Vector2(u.call(absf(q0)), -acc), Vector2(u.call(1.0), -acc), Vector2(u.call(1.0), -acc - l), Vector2(u.call(absf(q1)), -acc - l)])
				acc += l


## the bars of a window: `up` of them standing, one lying every `dy`; d: how far back, w: how broad
static func _bars(k: Kit, key: String, run: M.Run, op: Dictionary, up: int, dy: float, d: float, w := 0.032) -> void:
	var n := run.n(0.0)
	var x := Vector3.UP.cross(n)
	var sg := signf(x.dot(run.t(0.0)))
	var c: float = op["s"]
	var hw := float(op["w"]) * 0.5
	var y0 := float(op.get("y", 0.0))
	var crown := y0 + float(op["h"])
	var r := M.rise(op)
	k.push(Transform3D(Basis(x, Vector3.UP, n), run.p(0.0, 0.0, 0.0)))
	for i in up:
		var s := c - hw + 2.0 * hw * (i + 1) / (up + 1)
		k.bx(key, s * sg - w * 0.5, y0, -d - 0.022, s * sg + w * 0.5, M.top(op, c, s) + 0.02, -d + 0.022, 0.003, "tb")
	var y := y0 + dy
	while y < crown - 0.12:
		var h := hw if y < crown - r else hw * sqrt(maxf(0.0, (crown - y) / r))
		k.bx(key, c * sg - h - 0.01, y - w * 0.4, -d - 0.016, c * sg + h + 0.01, y + w * 0.4, -d + 0.016, 0.003, "ew")
		y += dy
	k.pop()


## a lantern (P.lantern), its caps closed beneath
static func _lant(k: Kit, drop: float, r: float, h: float) -> String:
	var nm := P.lantern(k, drop, r, h, "p.oil")
	var p := k.part(nm, 0.0)
	if not p.has_meta("shut"):
		p.set_meta("shut", true)
		p.lathe("m.brassl", PackedVector2Array([V(r * 0.96, -drop - 0.018), V(r * 1.021, -drop - 0.018)]), 20)
		p.lathe("m.brassl", PackedVector2Array([V(r * 1.021, -drop - h + 0.018), V(r * 0.96, -drop - h + 0.018)]), 20)
	return nm


static func _sheets(k: Kit, p: Vector3, yaw: float, n: int, w := 0.20, h := 0.29) -> void:
	for j in n:
		k.push(k.at(p + Vector3(0.004 * sin(j * 5.1), 0.0011 * j, 0.004 * cos(j * 3.7)), yaw + 0.05 * sin(j * 2.3 + p.x)))
		k.bx("m.parch", -w * 0.5, 0.0, -h * 0.5, w * 0.5, 0.0010, h * 0.5, 0.0, "b")
		if j == n - 1:
			k.panel("page.h", Vector3(-w * 0.5, 0.0014, h * 0.5), Vector3(w * 0.5, 0.0014, h * 0.5), Vector3(w * 0.5, 0.0014, -h * 0.5), Vector3(-w * 0.5, 0.0014, -h * 0.5), Vector3.UP)
		k.pop()


## a sheet that hangs, or is pinned: its top's middle at p, on what faces +z after `yaw`
static func _pinned(k: Kit, p: Vector3, yaw: float, w: float, h: float, lean := 0.0) -> void:
	k.push(k.at(p, yaw) * Transform3D(Basis(Vector3.BACK, lean), Vector3.ZERO))
	k.bx("m.parch", -w * 0.5, -h, 0.0, w * 0.5, 0.0, 0.0012, 0.0)
	k.panel("page.h", Vector3(-w * 0.5, -h, 0.0017), Vector3(w * 0.5, -h, 0.0017), Vector3(w * 0.5, 0.0, 0.0017), Vector3(-w * 0.5, 0.0, 0.0017), Vector3.BACK)
	k.pop()


static func _inkpot(k: Kit, p: Vector3) -> void:
	k.push(k.at(p))
	k.lathe("m.pot", PackedVector2Array([V(0.030, 0.0), V(0.034, 0.012), V(0.030, 0.036), V(0.016, 0.046), V(0.016, 0.054), V(0.013, 0.054), V(0.012, 0.030), V(0.0, 0.030)]), 16)
	k.tube("m.reed", PackedVector3Array([Vector3(0.004, 0.034, 0.0), Vector3(-0.045, 0.20, -0.02)]), 0.0032, 5, true)
	k.pop()


## a bowl (part)
static func _bowl(k: Kit) -> String:
	if k.has_part("sch_bowl"):
		return "sch_bowl"
	var p := k.part("sch_bowl", 24.0)
	p.lathe("m.sch.ash", PackedVector2Array([V(0.0, 0.0), V(0.034, 0.0), V(0.036, 0.010), V(0.058, 0.026), V(0.071, 0.056), V(0.068, 0.057), V(0.052, 0.028), V(0.0, 0.014)]), 18)
	return "sch_bowl"


# ------------------------------------------------------------------ First Forms
const FCX := [16.4, 20.6, 24.8, 29.0]
const FCZ := [-17.0, -13.7333, -10.4667, -7.2]
const FS := 1.75
const FH := 3.25


static func _first(k: Kit, _m: RefCounted) -> void:
	var mid := Vector2(22.7, -12.1)
	k.flat("f.reed", R(16.4, -17.0, 29.0, -8.62), 0.0)
	k.flat("f.sch", R(16.4, -8.5, 29.0, -7.2), 0.0)
	k.flat("m.sch.oak", R(16.4, -8.62, 29.0, -8.5), 0.0)
	k.sol_floor(R(16.0, -17.4, 29.4, -6.5), 0.0, 0.5)
	# nine bays of it on four stalks: the vault begins where a novice's head ends
	for i in 3:
		for j in 3:
			_groin(k, "m.sch.lime", FCX[i], FCX[i + 1], FCZ[j], FCZ[j + 1], FS, FH)
	for j in 4:
		for i in 3:
			var on := j == 0 or j == 3
			M.rib(k, "m.sch.brick", Vector3((float(FCX[i]) + float(FCX[i + 1])) * 0.5, FS, FCZ[j]), Vector3(1, 0, 0), 3.90, FH - 0.13, 0.30 if on else 0.24, 0.15, {"solid": false, "n": 26})
	for i in 4:
		for j in 3:
			var on := i == 0 or i == 3
			M.rib(k, "m.sch.brick", Vector3(FCX[i], FS, (float(FCZ[j]) + float(FCZ[j + 1])) * 0.5), Vector3(0, 0, 1), 2.967, FH - 0.13, 0.30 if on else 0.24, 0.15, {"solid": false, "n": 26})
	for x: float in [FCX[1], FCX[2]]:
		for zz: float in [FCZ[1], FCZ[2]]:
			k.push(k.at(Vector3(x, 0, zz)))
			k.lathe("m.hone", PackedVector2Array([V(0.215, 0.0), V(0.215, 0.09), V(0.215, 0.09), V(0.205, 0.105), V(0.150, 0.125), V(0.128, 0.165), V(0.120, 0.24), V(0.106, 1.36), V(0.106, 1.36), V(0.122, 1.375), V(0.122, 1.405), V(0.108, 1.42), V(0.116, 1.50), V(0.150, 1.60), V(0.212, 1.685), V(0.212, 1.685), V(0.232, 1.690), V(0.232, FS), V(0.232, FS), V(0.0, FS + 0.004)]), 28)
			k.pop()
			k.sol_cyl(Vector3(x, 0, zz), 0.15, 2.3)
	for i in 4:
		for j in 4:
			if i % 3 == 0 or j % 3 == 0:
				k.push(k.at(Vector3(FCX[i], 0, FCZ[j])))
				k.lathe("m.hone", PackedVector2Array([V(0.0, 1.30), V(0.030, 1.305), V(0.042, 1.34), V(0.030, 1.37), V(0.060, 1.43), V(0.130, 1.56), V(0.215, 1.66), V(0.215, 1.66), V(0.240, 1.668), V(0.240, FS), V(0.240, FS), V(0.0, FS + 0.004)]), 24)
				k.pop()
	# the walls. North, a window to a bay, low down: the light goes along over the sand
	for i in 3:
		var cx: float = (float(FCX[i]) + float(FCX[i + 1])) * 0.5
		var win := {"s": 2.1, "w": W_FIRST["w"], "h": W_FIRST["h"], "y": W_FIRST["y"], "rise": W_FIRST["rise"], "n": W_FIRST["n"], "shut": true, "fill": "p.sch.first", "fill_d": 0.44, "frame": ["m.sch.oak", 0.06, 0.09, 0.36]}
		M.tympanum(k, "m.sch.lime", Vector2(cx, -17.0), Vector2(1, 0), mid, 4.2, FS, FH, 0.0, [win], {"t": 0.6, "sillkey": "m.hone"})
		_bars(k, "m.sch.oak", M.Flat.new(Vector2(cx - 2.1, -17.0), Vector2(cx + 2.1, -17.0), mid), win, 3, 0.62, 0.37)
		var ops: Array = [{"s": 2.1, "w": D_L1["w"], "h": D_L1["h"], "rise": D_L1["rise"], "n": D_L1["n"]}] if i == 1 else []
		M.tympanum(k, "m.sch.lime", Vector2(cx, -7.2), Vector2(1, 0), mid, 4.2, FS, FH, 0.0, ops, {"t": 0.6, "sillkey": "m.hone"})
	for j in 3:
		var cz: float = (float(FCZ[j]) + float(FCZ[j + 1])) * 0.5
		var nic := {"s": 1.6333, "w": 1.9, "h": 1.92, "y": 0.42, "rise": 1.25, "shut": true, "deep": 0.34, "fill": "m.sch.lime", "fill_d": 0.34}
		M.tympanum(k, "m.sch.lime", Vector2(16.4, cz), Vector2(0, 1), mid, 3.2667, FS, FH, 0.0, [] if j == 1 else [nic], {"t": 0.5, "sillkey": "m.sch.oak"})
		M.tympanum(k, "m.sch.lime", Vector2(29.0, cz), Vector2(0, 1), mid, 3.2667, FS, FH, 0.0, [nic] if j == 0 else [], {"t": 0.5, "sillkey": "m.sch.oak"})
	for q: Array in [[Vector2(16.4, -17.0), Vector2(29.0, -17.0), []], [Vector2(16.4, -7.2), Vector2(29.0, -7.2), [{"s": D_L1["x"] - 16.4, "w": D_L1["w"]}]], [Vector2(16.4, -17.0), Vector2(16.4, -7.2), []], [Vector2(29.0, -17.0), Vector2(29.0, -7.2), []]]:
		Rd.foot(k, "m.sch.oak", M.Flat.new(q[0], q[1], mid), q[2], 0.04)
	# thirty of them: a low desk, a tray let into it, sand
	var ds := _desks()
	for j in ds.size():
		var q: Vector2 = ds[j]
		k.put(_tray(k, [0, 1, 0, 2, 1, 0, 1][(j * 5 + 2) % 7]), k.at(Vector3(q.x, 0, q.y), PI * 0.5))
		k.sol_box(q.x - 0.25, 0.0, q.y - 0.43, q.x + 0.25, 0.36, q.y + 0.43)
	P.seats(k, P.cushion(k, "c.maro", true), _thirty(), 0.2, 0.1)
	# whoever teaches it
	k.put(P.table(k, 1.30, 0.60, {"key": "m.sch.oak"}), k.at(Vector3(17.92, 0, -12.1), PI * 0.5))
	k.sol_box(17.62, 0.0, -12.76, 18.22, 0.76, -11.44)
	k.put(P.stool(k, "m.sch.oak"), k.at(Vector3(17.22, 0, -12.1)))
	k.sol_cyl(Vector3(17.22, 0, -12.1), 0.17, 0.45)
	k.put(P.open_book(k), k.at(Vector3(17.92, 0.761, -12.1), -PI * 0.5))
	_inkpot(k, Vector3(18.10, 0.76, -11.62))
	k.push(k.at(Vector3(18.02, 0.76, -12.58)))      # (a bell, for when it is enough)
	k.lathe("m.brass", PackedVector2Array([V(0.052, 0.0), V(0.047, 0.012), V(0.036, 0.030), V(0.028, 0.055), V(0.010, 0.066), V(0.010, 0.066), V(0.007, 0.075), V(0.013, 0.112), V(0.0, 0.120)]), 18)
	k.pop()
	k.put(P.sigil(k, 14, "m.hone"), Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3.ONE * 1.02), Vector3(16.405, 2.62, -12.1)))
	# mats and cushions that are not wanted, in the two niches beside
	var g := RandomNumberGenerator.new()
	g.seed = 30
	for j in 9:
		var row := j / 4
		var w := [4, 4, 1][row] as int
		k.push(k.at(Vector3(16.23, 0.42 + 0.075 + 0.142 * row, -15.37 - 0.27 + 0.165 * (j % 4) + 0.08 * row + (0.0 if w > 1 else 0.24)), PI * 0.5))
		k.lathe_z("m.reed", Vector3(0, 0, -0.16), 0.078, 0.34, 14, true)
		k.pop()
	for j in 5:
		k.put(P.cushion(k, "c.maro", true), k.at(Vector3(16.24, 0.422 + 0.150 * (j % 3), -8.83 - 0.28 + 0.52 * (j / 3) + g.randf_range(-0.02, 0.02)), j))
	# where the sand is kept: a bin, a scoop, a sieve that nothing passes any more
	k.push(k.at(Vector3(28.42, 0, -15.45), -PI * 0.5))
	for e: Array in [[-0.62, -0.32, 0.62, -0.28], [-0.62, 0.28, 0.62, 0.32], [-0.62, -0.28, -0.58, 0.28], [0.58, -0.28, 0.62, 0.28]]:
		k.bx("m.sch.oak", e[0], 0.0, e[1], e[2], 0.56, e[3], 0.006, "b")
	var heap: Array = []
	for a in 8:
		var row := PackedVector3Array()
		for b in 13:
			var x := -0.585 + 1.17 * b / 12.0
			var zz := -0.285 + 0.57 * a / 7.0
			row.append(Vector3(x, 0.40 + 0.13 * exp(-((x - 0.18) * (x - 0.18) * 7.0 + zz * zz * 9.0)) + 0.012 * sin(x * 13.0) * cos(zz * 11.0), zz))
		heap.append(row)
	k.sheet("m.days", heap, false, -1.0)
	k.sol_box(-0.62, 0.0, -0.32, 0.62, 0.56, 0.32)
	k.push(Transform3D(Basis(Vector3.UP, 0.6) * Basis(Vector3.RIGHT, 0.45), Vector3(-0.18, 0.50, 0.02)))
	k.bx("m.sch.ash", -0.055, -0.012, -0.09, 0.055, 0.0, 0.09, 0.004)
	k.bx("m.sch.ash", -0.055, 0.0, -0.09, -0.047, 0.035, 0.09, 0.002, "b")
	k.bx("m.sch.ash", 0.047, 0.0, -0.09, 0.055, 0.035, 0.09, 0.002, "b")
	k.tube("m.sch.ash", PackedVector3Array([Vector3(0, 0.012, 0.085), Vector3(0, 0.030, 0.24)]), 0.012, 7, true)
	k.pop()
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis(Vector3.RIGHT, -0.22), Vector3(28.80, 0.285, -14.42)))
	k.lathe_z("m.sch.ash", Vector3.ZERO, 0.28, 0.09, 26)
	k.lathe_z("m.reed", Vector3(0, 0, 0.06), 0.272, 0.004, 26, true)
	k.pop()
	# the first they ever did with ink, hung up to dry along the wall
	for j in 2:
		var za := -13.55 + 3.2667 * j
		var zb := za + 2.90
		var line := PackedVector3Array()
		for i in 13:
			var t := i / 12.0
			line.append(Vector3(28.86, 1.98 - 0.10 * 4.0 * t * (1.0 - t), lerpf(za, zb, t)))
		k.tube("m.thread", line, 0.0028, 5)
		for i in 9:
			if j == 1 and i == 5:
				continue
			var t := (i + 0.75) / 9.6
			var y := 1.98 - 0.10 * 4.0 * t * (1.0 - t)
			var p := Vector3(28.852, y + 0.004, lerpf(za, zb, t))
			_pinned(k, p, -PI * 0.5, g.randf_range(0.19, 0.24), g.randf_range(0.27, 0.34), g.randf_range(-0.04, 0.04))
			k.bx("m.pale", p.x - 0.010, y - 0.030, p.z - 0.006, p.x + 0.006, y + 0.022, p.z + 0.006, 0.002)
	# pegs by the door, a hand lower than elsewhere, and what hangs on them
	for s: float in [-1.0, 1.0]:
		var cx := 22.7 + s * 3.9
		k.bx("m.sch.oak", cx - 1.55, 1.18, -7.232, cx + 1.55, 1.27, -7.2, 0.006, "s")
		for j in 11:
			var x := cx - 1.40 + 0.28 * j
			k.lathe_z("m.sch.oak", Vector3(x, 1.225, -7.32), 0.013, 0.09, 8, true)
			if g.randf() < 0.68:
				_bag(k, Vector3(x, 1.215, -7.30), g.randi_range(0, 3))


## a novice's bag, on its peg
static func _bag(k: Kit, p: Vector3, v: int) -> void:
	var key: String = ["c.sch.wool", "c.maro", "c.dark", "c.wool"][v]
	k.push(Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.BACK, 0.05 * sin(p.x * 9.0)), p))
	k.tube(key, PackedVector3Array([Vector3(-0.085, -0.27, 0.035), Vector3(-0.05, -0.10, 0.03), Vector3(0.0, 0.018, 0.03), Vector3(0.05, -0.10, 0.03), Vector3(0.085, -0.27, 0.035)]), 0.006, 5)
	k.bx(key, -0.105, -0.50 - 0.03 * (v % 2), 0.0, 0.105, -0.27, 0.075, 0.024)
	k.pop()


## a low desk with a tray of sand in it (part). Whoever writes sits at +z. v 0: the smoothing board lies across the rim; 1: it is on the floor; 2: the tray has been taken up and put back crooked
static func _tray(k: Kit, v: int) -> String:
	var nm := "sch_tray_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	for s: float in [-1.0, 1.0]:
		P.slab_leg(p, "m.sch.oak", s * 0.33, 0.42, 0.285)
	p.bx("m.sch.oak", -0.33, 0.10, -0.012, 0.33, 0.145, 0.012, 0.003, "ew")
	p.bx("m.sch.oak", -0.42, 0.285, -0.25, 0.42, 0.312, 0.25, 0.006)
	p.push(Transform3D(Basis(Vector3.UP, 0.11 if v == 2 else 0.0), Vector3(0.012 if v == 2 else 0.0, 0.312, 0.0)))
	for e: Array in [[-0.40, -0.23, 0.40, -0.212], [-0.40, 0.212, 0.40, 0.23], [-0.40, -0.212, -0.382, 0.212], [0.382, -0.212, 0.40, 0.212]]:
		p.bx("m.sch.ash", e[0], 0.0, e[1], e[2], 0.036, e[3], 0.003, "b")
	M.q4(p, "m.sch.sand", [Vector3(-0.383, 0.020, 0.213), Vector3(0.383, 0.020, 0.213), Vector3(0.383, 0.020, -0.213), Vector3(-0.383, 0.020, -0.213)], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [V(-0.383, 0.213), V(0.383, 0.213), V(0.383, -0.213), V(-0.383, -0.213)])
	if v == 0:
		p.push(p.at(Vector3(0.31, 0.036, 0.0), 0.06))
		p.bx("m.sch.oak", -0.022, 0.0, -0.225, 0.022, 0.010, 0.225, 0.003)
		p.pop()
	p.pop()
	if v == 1:
		p.push(p.at(Vector3(0.52, 0.0, 0.14), 0.5))
		p.bx("m.sch.oak", -0.022, 0.0, -0.225, 0.022, 0.010, 0.225, 0.003)
		p.pop()
	return nm


# ------------------------------------------------------------------ Evidence
const EV := Vector3(8.9, 0.0, -12.1)
const ACC := 11.94                     # where the one with the ring round it hangs


static func _evidence(k: Kit, _m: RefCounted) -> void:
	var mid := Vector2(EV.x, EV.z)
	var dark := "m.sch.dark"
	k.flat("f.sch.flag", R(2.6, -17.0, 15.2, -13.66), 0.0)
	k.flat("f.sch.flag", R(2.6, -10.54, 15.2, -7.2), 0.0)
	k.flat("f.sch.flag", R(2.6, -13.66, 7.04, -10.54), 0.0)
	k.flat("f.sch.flag", R(10.76, -13.66, 15.2, -10.54), 0.0)
	k.flat("f.sch.grey", R(7.04, -13.66, 10.76, -10.54), 0.0)
	k.sol_floor(R(2.2, -17.4, 15.6, -6.5), 0.0, 0.5)
	M.wall(k, dark, M.Flat.new(Vector2(2.6, -17.0), Vector2(15.2, -17.0), mid), 0.5, 0.0, 3.31)
	M.wall(k, dark, M.Flat.new(Vector2(2.6, -7.2), Vector2(15.2, -7.2), mid), 0.6, 0.0, 3.31, [{"s": 6.3, "w": D_L2["w"], "h": D_L2["h"], "rise": D_L2["rise"], "n": D_L2["n"]}], {"sillkey": "m.hone"})
	for x: float in [2.6, 15.2]:
		M.wall(k, dark, M.Flat.new(Vector2(x, -17.0), Vector2(x, -7.2), mid), 0.4, 0.0, 3.31)
	for q: Array in [[Vector2(2.6, -17.0), Vector2(15.2, -17.0), []], [Vector2(2.6, -7.2), Vector2(15.2, -7.2), [{"s": 6.3, "w": D_L2["w"]}]], [Vector2(2.6, -17.0), Vector2(2.6, -7.2), []], [Vector2(15.2, -17.0), Vector2(15.2, -7.2), []]]:
		Rd.foot(k, "m.sch.oak", M.Flat.new(q[0], q[1], mid), q[2], 0.04)
	# the ceiling: a square of beams, and in it one that is turned, and in that one that is turned back. It gets smaller, and higher, and there is the lamp
	var a := 4.75
	var y := 2.95
	for j in 6:
		var h: float = [0.34, 0.34, 0.32, 0.30, 0.28, 0.26][j]
		var b: float = [0.32, 0.28, 0.26, 0.24, 0.22, 0.20][j]
		k.push(k.at(EV, PI * 0.25 * (j % 2)))
		var o := a + b * 0.5
		var i := a - b * 0.5
		for s: float in [-1.0, 1.0]:
			k.bx("m.sch.timb", -o - 0.10, y, minf(s * i, s * o), o + 0.10, y + h, maxf(s * i, s * o), 0.018)
			k.bx("m.sch.timb", minf(s * i, s * o), y, -i, maxf(s * i, s * o), y + h, i, 0.018, "ns")
		y += h
		if j < 5:
			for q in 4:      # the boards in its corners
				var e := k.at(Vector3.ZERO, PI * 0.5 * q)
				k.face("m.plank", PackedVector3Array([e * Vector3(a, y + 0.004, a), e * Vector3(0.0, y + 0.004, a), e * Vector3(a, y + 0.004, 0.0)]), Vector3.DOWN)
		else:
			k.flat("m.plank", R(-o, -o, o, o), y + 0.002, false)
		k.pop()
		a /= sqrt(2.0)
	for s: float in [-1.0, 1.0]:      # an aisle on either side, and posts between
		var x0 := minf(EV.x + s * 4.75, EV.x + s * 6.3)
		var x1 := maxf(EV.x + s * 4.75, EV.x + s * 6.3)
		k.flat("m.plank", R(x0, -17.0, x1, -7.2), 3.292, false)
		for zz: float in [-16.84, -13.72, -10.48, -7.36]:
			var x := EV.x + s * 4.75
			k.bx("m.sch.timb", x - 0.10, 0.12, zz - 0.10, x + 0.10, 2.78, zz + 0.10, 0.016, "tb")
			k.bx("m.hone", x - 0.15, 0.0, zz - 0.15, x + 0.15, 0.13, zz + 0.15, 0.02, "b")
			k.bx("m.sch.timb", x - 0.09, 2.70, zz - 0.44, x + 0.09, 2.95, zz + 0.44, 0.03)
			k.bx("m.sch.timb", x - 0.44, 2.72, zz - 0.085, x + 0.44, 2.95, zz + 0.085, 0.03)
			k.sol_box(x - 0.12, 0.0, zz - 0.12, x + 0.12, 2.9, zz + 0.12)
			var xw := EV.x + s * 6.3
			k.bx("m.sch.timb", minf(x, xw), 3.05, zz - 0.09, maxf(x, xw), 3.29, zz + 0.09, 0.012, "ew")
	# the lamp: all of its light goes down
	k.push(k.at(EV))
	k.tube("m.rope", PackedVector3Array([Vector3(0, 4.80, 0), Vector3(0, 3.12, 0)]), 0.013, 7)
	k.lathe("m.iron", PackedVector2Array([V(0.66, 2.66), V(0.665, 2.68), V(0.655, 2.70), V(0.30, 2.98), V(0.12, 3.07), V(0.12, 3.07), V(0.10, 3.12), V(0.0, 3.13)]), 40)
	k.lathe("p.sch.hood", PackedVector2Array([V(0.64, 2.675), V(0.0, 2.675)]), 40)
	k.lathe("m.iron", PackedVector2Array([V(0.638, 2.668), V(0.662, 2.660)]), 40)
	k.pop()
	# what nobody may touch, and the rope
	var c0 := Vector2(7.14, -13.56)
	var c1 := Vector2(10.66, -10.64)
	var cs := [Vector3(c0.x, 0, c0.y), Vector3(c1.x, 0, c0.y), Vector3(c1.x, 0, c1.y), Vector3(c0.x, 0, c1.y)]
	for j in 4:
		var p: Vector3 = cs[j]
		var q: Vector3 = cs[(j + 1) % 4]
		k.push(k.at(p))
		k.lathe("m.brassd", PackedVector2Array([V(0.13, 0.0), V(0.13, 0.018), V(0.10, 0.034), V(0.024, 0.055), V(0.017, 0.09), V(0.017, 0.80), V(0.026, 0.82), V(0.040, 0.845), V(0.036, 0.875), V(0.0, 0.89)]), 18)
		k.pop()
		var line := PackedVector3Array()
		for i in 15:
			var t := i / 14.0
			line.append(p.lerp(q, t) + Vector3(0, 0.80 - 0.15 * 4.0 * t * (1.0 - t), 0))
		k.tube("m.rope", line, 0.012, 7)
	k.sol_box(c0.x - 0.05, 0.0, c0.y - 0.05, c1.x + 0.05, 0.86, c0.y + 0.05)
	k.sol_box(c0.x - 0.05, 0.0, c1.y - 0.05, c1.x + 0.05, 0.86, c1.y + 0.05)
	k.sol_box(c0.x - 0.05, 0.0, c0.y, c0.x + 0.05, 0.86, c1.y)
	k.sol_box(c1.x - 0.05, 0.0, c0.y, c1.x + 0.05, 0.86, c1.y)
	k.push(k.at(Vector3(9.42, 0, -12.30), 0.12))
	k.put(P.table(k, 0.95, 0.62, {"key": "m.sch.oak"}), k.at(Vector3.ZERO))
	# (the cup, and what was in it)
	k.push(Transform3D(Basis(Vector3.UP, 0.7) * Basis(Vector3.RIGHT, PI * 0.5 + 0.10), Vector3(-0.20, 0.800, 0.02)))
	k.lathe("m.pot", PackedVector2Array([V(0.0, 0.0), V(0.026, 0.0), V(0.028, 0.008), V(0.040, 0.030), V(0.043, 0.078), V(0.040, 0.079), V(0.036, 0.032), V(0.0, 0.012)]), 20)
	k.pop()
	var pool := PackedVector2Array()
	for j in 22:
		var t := TAU * j / 22.0
		pool.append(Vector2(-0.33, 0.13) + Vector2(cos(t) * (0.115 + 0.030 * sin(t * 3.0 + 1.0)), sin(t) * (0.080 + 0.022 * cos(t * 2.0))))
	k.flat("m.sch.wetp", pool, 0.7615)
	k.push(k.at(Vector3(0.22, 0.762, 0.10), 2.1))      # the knife
	k.bx("m.brz", -0.014, 0.0, -0.13, 0.014, 0.018, 0.0, 0.005)
	k.face("m.iron2", PackedVector3Array([Vector3(-0.012, 0.010, 0.0), Vector3(0.012, 0.004, 0.0), Vector3(0.010, 0.004, 0.13), Vector3(-0.010, 0.008, 0.19)]), Vector3.UP)
	k.pop()
	k.pop()
	_window(k, Transform3D(Basis(Vector3.UP, 0.42), Vector3(7.95, 0, -12.75)))
	_foot(k, "m.sch.wetp", Vector3(8.62, 0.0022, -11.42), 1.95, -1.0, 1.0, true)
	# benches, on four sides of it
	for q: Array in [[Vector3(8.9, 0, -15.05), 0.0], [Vector3(8.9, 0, -9.15), 0.0], [Vector3(5.65, 0, -12.1), PI * 0.5], [Vector3(12.15, 0, -12.1), PI * 0.5]]:
		k.put(P.bench(k, 4.2, "m.sch.oak", 0.34), k.at(q[0], q[1]))
		k.push(k.at(q[0], q[1]))
		k.sol_box(-2.1, 0.0, -0.17, 2.1, 0.455, 0.17)
		k.pop()
	# nineteen of them were asked to write down what happened
	k.bx("c.dark", 3.12, 1.10, -17.0, 14.68, 2.02, -16.985, 0.004, "n")
	for y1: float in [1.06, 2.02]:
		k.bx("m.sch.oak", 3.08, y1, -17.0, 14.72, y1 + 0.045, -16.962, 0.006, "n")
	var g := RandomNumberGenerator.new()
	g.seed = 19
	for j in 19:
		var x := 3.4467 + 0.60667 * j
		var hh := 0.30 if j == 14 else g.randf_range(0.36, 0.56)
		_pinned(k, Vector3(x, 1.90 - g.randf_range(0.0, 0.05), -16.983), 0.0, g.randf_range(0.28, 0.34) if j != 14 else 0.26, hh, g.randf_range(-0.03, 0.03))
		k.lathe_z("m.brassd", Vector3(x, 1.872, -16.983), 0.007, 0.012, 8)
	var ring := PackedVector3Array()
	for j in 33:
		var t := TAU * j / 31.0
		ring.append(Vector3(ACC + cos(t) * (0.185 + 0.010 * sin(t * 2.0)), 1.735 + sin(t) * (0.215 + 0.008 * t), -16.9795))
	k.tube("m.redd", ring, 0.0042, 4)
	# in the aisles: older cases. One thing to a shelf, and a label
	for s: float in [-1.0, 1.0]:
		for b in 3:
			k.push(k.at(Vector3(EV.x + s * 6.3, 0, -15.28 + 3.18 * b), -s * PI * 0.5))
			for y1: float in [0.42, 0.86, 1.30, 1.74]:
				k.bx("m.sch.oak", -1.12, y1 - 0.024, 0.0, 1.12, y1, 0.30, 0.004, "n")
			for x: float in [-1.13, -0.375, 0.375, 1.13]:
				k.bx("m.sch.oak", x - 0.014, 0.0, 0.0, x + 0.014, 2.16, 0.31, 0.004, "n")
			k.bx("m.sch.oak", -1.16, 2.14, 0.0, 1.16, 2.19, 0.33, 0.006, "n")
			for i in 12:
				var x := -0.752 + 0.752 * (i % 3)
				var y1: float = [0.42, 0.86, 1.30, 1.74][i / 3]
				k.bx("m.parch", x - 0.055, y1 - 0.020, 0.3005, x + 0.055, y1 + 0.014, 0.3025, 0.0, "n")
				if g.randf() < 0.86:
					_exhibit(k, Vector3(x + g.randf_range(-0.06, 0.06), y1, 0.16), g.randi_range(0, 9), g.randf_range(-0.8, 0.8))
			k.sol_box(-1.15, 0.0, 0.0, 1.15, 2.19, 0.33)
			k.pop()


## a window, open, in its own frame on two feet: it looks from this room into this room
static func _window(k: Kit, xf: Transform3D) -> void:
	k.push(xf)
	for s: float in [-1.0, 1.0]:
		k.bx("m.sch.ash", s * 0.52 - 0.035, 0.05, -0.045, s * 0.52 + 0.035, 1.92, 0.045, 0.006, "b")
		k.bx("m.sch.ash", s * 0.52 - 0.04, 0.0, -0.32, s * 0.52 + 0.04, 0.07, 0.32, 0.010)
		k.tube("m.sch.ash", PackedVector3Array([Vector3(s * 0.52, 0.06, 0.28), Vector3(s * 0.52, 0.46, 0.03)]), 0.016, 6)
		k.tube("m.sch.ash", PackedVector3Array([Vector3(s * 0.52, 0.06, -0.28), Vector3(s * 0.52, 0.46, -0.03)]), 0.016, 6)
	k.bx("m.sch.ash", -0.62, 0.86, -0.10, 0.62, 0.92, 0.10, 0.010)
	k.bx("m.sch.ash", -0.58, 1.85, -0.055, 0.58, 1.93, 0.055, 0.010)
	for s: float in [-1.0, 1.0]:      # two casements. The one has been thrown open
		k.push(Transform3D(Basis(Vector3.UP, 1.32 if s < 0.0 else 0.0), Vector3(s * 0.483, 0, 0.0)))
		var l := -s * 0.478
		var a := minf(0.0, l)
		var b := maxf(0.0, l)
		for e: Array in [[a, 0.925, b, 0.965], [a, 1.805, b, 1.845], [a, 0.965, a + 0.036, 1.805], [b - 0.036, 0.965, b, 1.805]]:
			k.bx("m.sch.oak", e[0], e[1], -0.016, e[2], e[3], 0.016, 0.003)
		k.bx("m.sch.oak", a + 0.036, 1.375, -0.010, b - 0.036, 1.395, 0.010, 0.002, "ew")
		k.bx("m.sch.oak", (a + b) * 0.5 - 0.010, 0.965, -0.010, (a + b) * 0.5 + 0.010, 1.805, 0.010, 0.002, "tb")
		k.quad("m.parch", Vector3(a + 0.03, 0.96, 0.0), Vector3(b - 0.03, 0.96, 0.0), Vector3(b - 0.03, 1.81, 0.0), Vector3(a + 0.03, 1.81, 0.0), Vector3.BACK)
		k.pop()
	k.pop()


## the print of a foot, or one cut out of brass: its middle at p, the toes the way `yaw` looks; side: -1 the left one
static func _foot(k: Kit, key: String, p: Vector3, yaw: float, side: float, s := 1.0, bare := false, more := 0.0) -> void:
	k.push(k.at(p, yaw))
	var out: PackedVector2Array = PackedVector2Array()
	for q: Vector2 in [V(-0.026, -0.118), V(-0.002, -0.127), V(0.022, -0.117), V(0.033, -0.092), V(0.031, -0.055), V(0.034, -0.015), V(0.043, 0.030), V(0.046, 0.066), V(0.034, 0.092), V(0.008, 0.103), V(-0.020, 0.106), V(-0.040, 0.092), V(-0.046, 0.062), V(-0.034, 0.028), V(-0.016, -0.010), V(-0.020, -0.050), V(-0.034, -0.088)]:
		out.append(Vector2(q.x * -side, q.y) * s)      # (the hollow of it is on the other foot's side)
	if side > 0.0:
		out.reverse()
	if more > 0.0:
		var was := out.duplicate()
		var m := out.size()
		var mid := Vector2.ZERO
		for q: Vector2 in was:
			mid += q / m
		for j in m:
			var t := (was[(j + 1) % m] - was[(j - 1 + m) % m]).normalized()
			var n := Vector2(t.y, -t.x)
			out[j] = was[j] + n * more * (1.0 if n.dot(was[j] - mid) > 0.0 else -1.0)
	k.flat(key, out, 0.0)
	if bare:
		for t: Array in [[-0.033, 0.125, 0.0155], [-0.010, 0.133, 0.0115], [0.009, 0.129, 0.0105], [0.026, 0.119, 0.0098], [0.040, 0.105, 0.0090]]:
			var c := PackedVector2Array()
			for j in 10:
				var a := TAU * j / 10.0
				c.append(Vector2((float(t[0]) + cos(a) * float(t[2])) * -side, float(t[1]) + sin(a) * float(t[2]) * 1.2) * s)
			k.flat(key, c, 0.0)
	k.pop()


## one thing, on its shelf
static func _exhibit(k: Kit, p: Vector3, v: int, yaw: float) -> void:
	k.push(k.at(p, yaw))
	match v:
		0:
			k.lathe("m.pot", PackedVector2Array([V(0.0, 0.0), V(0.05, 0.0), V(0.075, 0.05), V(0.070, 0.12), V(0.036, 0.16), V(0.040, 0.18), V(0.034, 0.18), V(0.028, 0.15), V(0.0, 0.10)]), 18)
		1:
			k.put(_sandal(k, 1), k.at(Vector3(0, 0, 0)))
		2:      # half a plate
			k.lathe("m.white", PackedVector2Array([V(0.0, 0.002), V(0.07, 0.002), V(0.105, 0.022), V(0.103, 0.026), V(0.068, 0.008), V(0.0, 0.008)]), 16, 0.0, PI)
		3:      # rope, with the knot still in it
			for j in 3:
				var ring := PackedVector3Array()
				for i in 17:
					var a := TAU * i / 16.0
					ring.append(Vector3(cos(a) * (0.085 - 0.006 * j), 0.012 + 0.018 * j, sin(a) * (0.080 - 0.004 * j)))
				k.tube("m.rope", ring, 0.010, 6)
			k.ball("m.rope", Vector3(0.09, 0.03, 0.02), 0.026, 8)
		4:      # a key
			k.lathe_z("m.iron", Vector3(-0.06, 0.006, 0.0), 0.022, 0.008, 12, true)
			k.bx("m.iron", -0.04, 0.003, 0.0, 0.07, 0.011, 0.008, 0.001)
			k.bx("m.iron", 0.05, 0.003, 0.0, 0.068, 0.011, 0.030, 0.001)
		5:
			k.ball("m.gran", Vector3(0, 0.050, 0), 0.062, 12, 0.8)
		6:      # a book that has been wet
			k.bx("c.dark", -0.075, 0.0, -0.10, 0.075, 0.010, 0.10, 0.002)
			k.bx("m.parch", -0.070, 0.010, -0.095, 0.072, 0.048, 0.095, 0.004)
			k.push(Transform3D(Basis(Vector3.BACK, 0.10), Vector3(0, 0.050, 0)))
			k.bx("c.dark", -0.075, 0.0, -0.10, 0.075, 0.006, 0.10, 0.002)
			k.pop()
		7:
			k.lathe("m.brassd", PackedVector2Array([V(0.0, 0.0), V(0.040, 0.0), V(0.042, 0.010), V(0.012, 0.020), V(0.010, 0.13), V(0.022, 0.14), V(0.034, 0.15), V(0.0, 0.155)]), 14)
		8:      # a glass, and nothing has run through it
			for s: float in [0.0, 1.0]:
				k.lathe("m.sch.oak", PackedVector2Array([V(0.0, 0.17 * s), V(0.045, 0.17 * s), V(0.045, 0.17 * s + 0.012), V(0.0, 0.17 * s + 0.012)]), 14)
			k.lathe("m.white", PackedVector2Array([V(0.0, 0.012), V(0.034, 0.014), V(0.036, 0.045), V(0.006, 0.092), V(0.036, 0.135), V(0.034, 0.168), V(0.0, 0.170)]), 14)
		_:
			k.tube("m.sch.ash", PackedVector3Array([Vector3(-0.13, 0.010, 0.02), Vector3(0.02, 0.016, 0.0), Vector3(0.14, 0.010, -0.03)]), 0.009, 7, true)
	k.pop()


# ------------------------------------------------------------------ the Small Hall
const UE := 0.975                      # how much of its length is drawn: at the very end it has no width
const HX := -7.3
const HZ := -12.1
const HY := 2.52                       # the gunwale


static func _gun(u: float) -> float:
	return 4.86 * pow(maxf(0.0, 1.0 - pow(absf(u), 2.7)), 0.58)


static func _keel(u: float) -> float:
	return 2.62 * pow(maxf(0.0, 1.0 - pow(absf(u), 4.2)), 0.50)


## the hull, seen from below: u along it (-1..1), a round it (0 the gunwale .. 1 the keel), side
static func _hull(u: float, a: float, sd: float) -> Vector3:
	var t := a * PI * 0.5
	return Vector3(HX + 8.7 * u, HY + _keel(u) * (0.86 * pow(sin(t), 0.90) + 0.14 * a), HZ + sd * _gun(u) * pow(maxf(0.0, cos(t)), 0.86))


static func _hull_in(u: float, a: float, sd: float) -> Vector3:
	var e := 0.012
	var u0 := clampf(u, -0.985, 0.985)
	var a0 := clampf(a, 0.03, 0.97)
	var d := (_hull(u0 + e, a0, sd) - _hull(u0 - e, a0, sd)).cross(_hull(u0, a0 + e, sd) - _hull(u0, a0 - e, sd)).normalized()
	var c := Vector3(HX + 8.7 * u0 * 0.8, HY, HZ) - _hull(u0, a0, sd)
	return d if d.dot(c) > 0.0 else -d


static func _mess(k: Kit, _z: Variant) -> void:
	var mid := Vector2(HX, HZ)
	k.flat("f.sch.clay", R(-16.0, -17.0, 1.4, -7.2), 0.0)
	k.sol_floor(R(-16.4, -17.4, 1.8, -6.5), 0.0, 0.5)
	var wins: Array = []
	for j in 5:
		wins.append({"s": 2.7 + 3.0 * j, "w": W_MESS["w"], "h": W_MESS["h"], "y": W_MESS["y"], "rise": W_MESS["rise"], "n": W_MESS["n"], "shut": true, "fill": "p.sch.mess", "fill_d": 0.40, "frame": ["m.sch.oak", 0.05, 0.08, 0.32]})
	var nr := M.Flat.new(Vector2(-16.0, -17.0), Vector2(1.4, -17.0), mid)
	M.wall(k, "m.sch.lime", nr, 0.55, 0.0, HY + 0.02, wins, {"sillkey": "m.sch.oak"})
	for op: Dictionary in wins:
		_bars(k, "m.sch.oak", nr, op, 2, 0.47, 0.33)
	M.wall(k, "m.sch.lime", M.Flat.new(Vector2(-16.0, -7.2), Vector2(1.4, -7.2), mid), 0.6, 0.0, HY + 0.02, [{"s": 9.0, "w": D_MESS["w"], "h": D_MESS["h"], "rise": D_MESS["rise"], "n": D_MESS["n"]}], {"sillkey": "m.hone"})
	for x: float in [-16.0, 1.4]:
		M.wall(k, "m.sch.lime", M.Flat.new(Vector2(x, -17.0), Vector2(x, -7.2), mid), 0.4, 0.0, HY + 0.02)
	for q: Array in [[Vector2(-16.0, -17.0), Vector2(1.4, -17.0), []], [Vector2(-16.0, -7.2), Vector2(1.4, -7.2), [{"s": 9.0, "w": D_MESS["w"]}]], [Vector2(-16.0, -17.0), Vector2(-16.0, -7.2), []], [Vector2(1.4, -17.0), Vector2(1.4, -7.2), []]]:
		Rd.foot(k, "m.hone", M.Flat.new(q[0], q[1], mid), q[2])
	_pinned(k, Vector3(-5.45, 1.66, -7.204), PI, 0.27, 0.38, 0.015)
	k.ball("m.brassd", Vector3(-5.45, 1.645, -7.208), 0.006, 8)
	# the hull. Boards lapped one over the other, frames across them, a keel
	var us: Array = []
	for j in 53:
		us.append((sin(lerpf(-1.0, 1.0, j / 52.0) * PI * 0.5) * 0.55 + lerpf(-1.0, 1.0, j / 52.0) * 0.45) * UE)
	var rows := 11
	for sd: float in [-1.0, 1.0]:
		for j in us.size() - 1:
			var u0: float = us[j]
			var u1: float = us[j + 1]
			var l0 := HX + 8.7 * u0
			var l1 := HX + 8.7 * u1
			for i in rows:
				var a0 := float(i) / rows
				var a1 := float(i + 1) / rows
				var n0 := _hull_in(u0, a0, sd)
				var n1 := _hull_in(u1, a0, sd)
				var m0 := _hull_in(u0, a1, sd)
				var m1 := _hull_in(u1, a1, sd)
				var A := _hull(u0, a0, sd) + n0 * 0.026
				var B := _hull(u1, a0, sd) + n1 * 0.026
				var D := _hull(u0, a1, sd)
				var E := _hull(u1, a1, sd)
				var h := 0.42
				M.q4(k, "m.sch.ash", [A, B, E, D], [n0, n1, m1, m0], [V(i * 0.61, l0 + i * 3.7), V(i * 0.61, l1 + i * 3.7), V(i * 0.61 + h, l1 + i * 3.7), V(i * 0.61 + h, l0 + i * 3.7)])
				if i > 0:
					var A0 := _hull(u0, a0, sd)
					var B0 := _hull(u1, a0, sd)
					var dn := (_hull(u0, a0 - 0.02, sd) - A0).normalized()
					M.q4(k, "m.sch.beam", [A0, B0, B, A], [dn, dn, dn, dn], [V(l0, 0.0), V(l1, 0.0), V(l1, 0.026), V(l0, 0.026)])
			# the gunwale, and the plaster round it
			var g0 := _gun(u0)
			var g1 := _gun(u1)
			var N := Vector3(0, 0, -sd)
			var za := HZ + sd * g0
			var zb := HZ + sd * g1
			M.q4(k, "m.sch.timb", [Vector3(l0, HY - 0.13, za), Vector3(l1, HY - 0.13, zb), Vector3(l1, HY + 0.05, zb), Vector3(l0, HY + 0.05, za)], [N, N, N, N], [V(l0, 0), V(l1, 0), V(l1, 0.18), V(l0, 0.18)])
			var oa := minf(4.90, g0 + 0.17)
			var ob := minf(4.90, g1 + 0.17)
			M.q4(k, "m.sch.timb", [Vector3(l0, HY - 0.13, za), Vector3(l1, HY - 0.13, zb), Vector3(l1, HY - 0.13, HZ + sd * ob), Vector3(l0, HY - 0.13, HZ + sd * oa)], [Vector3.DOWN, Vector3.DOWN, Vector3.DOWN, Vector3.DOWN], [V(l0, 0), V(l1, 0), V(l1, 0.17), V(l0, 0.17)])
			if minf(oa, ob) < 4.899:
				M.q4(k, "m.sch.timb", [Vector3(l0, HY - 0.13, HZ + sd * oa), Vector3(l1, HY - 0.13, HZ + sd * ob), Vector3(l1, HY, HZ + sd * ob), Vector3(l0, HY, HZ + sd * oa)], [-N, -N, -N, -N], [V(l0, 0), V(l1, 0), V(l1, 0.13), V(l0, 0.13)])
				M.q4(k, "m.sch.lime", [Vector3(l0, HY, HZ + sd * oa), Vector3(l1, HY, HZ + sd * ob), Vector3(l1, HY, HZ + sd * 4.9), Vector3(l0, HY, HZ + sd * 4.9)], [Vector3.DOWN, Vector3.DOWN, Vector3.DOWN, Vector3.DOWN], [V(l0, oa), V(l1, ob), V(l1, 4.9), V(l0, 4.9)])
	for e: float in [-1.0, 1.0]:      # a board closes it at either end; and the plaster goes on from there to the wall
		var x := HX + 8.7 * UE * e
		var xw := 1.4 if e > 0.0 else -16.0
		var N := Vector3(-e, 0, 0)
		var ring := PackedVector3Array()
		for j in 13:
			ring.append(_hull(UE * e, j / 12.0, -1.0) - N * 0.004)
		for j in range(11, -1, -1):
			ring.append(_hull(UE * e, j / 12.0, 1.0) - N * 0.004)
		k.face("m.sch.timb", ring, N)
		var g := _gun(UE)
		k.quad("m.sch.timb", Vector3(x, HY - 0.13, HZ - g - 0.17), Vector3(x, HY - 0.13, HZ + g + 0.17), Vector3(x, HY + 0.05, HZ + g + 0.17), Vector3(x, HY + 0.05, HZ - g - 0.17), N)
		k.flat("m.sch.timb", R(minf(x, xw), HZ - g - 0.17, maxf(x, xw), HZ + g + 0.17), HY - 0.13, false)
		for q: float in [-1.0, 1.0]:
			k.flat("m.sch.lime", R(minf(x, xw), minf(HZ + q * (g + 0.17), HZ + q * 4.9), maxf(x, xw), maxf(HZ + q * (g + 0.17), HZ + q * 4.9)), HY, false)
			k.quad("m.sch.timb", Vector3(minf(x, xw), HY - 0.13, HZ + q * (g + 0.17)), Vector3(maxf(x, xw), HY - 0.13, HZ + q * (g + 0.17)), Vector3(maxf(x, xw), HY, HZ + q * (g + 0.17)), Vector3(minf(x, xw), HY, HZ + q * (g + 0.17)), Vector3(0, 0, q))
	# (the gunwale goes across the head of the door, and is seen from the passage)
	k.bx("m.sch.timb", -8.3, HY - 0.132, -7.335, -5.7, HY + 0.06, -7.19, 0.0)
	for j in 15:      # the frames
		var u := lerpf(-0.93, 0.93, j / 14.0)
		for sd: float in [-1.0, 1.0]:
			var was: Array = []
			for i in 19:
				var a := i / 18.0
				var p := _hull(u, a, sd)
				var n := _hull_in(u, a, sd)
				n.x = 0.0
				n = n.normalized()
				if not was.is_empty():
					var p0: Vector3 = was[0]
					var n0: Vector3 = was[1]
					var X := Vector3(0.040, 0, 0)
					var l := p.distance_to(p0)
					M.q4(k, "m.sch.timb", [p0 + n0 * 0.115 - X, p + n * 0.115 - X, p + n * 0.115 + X, p0 + n0 * 0.115 + X], [n0, n, n, n0], [V(a * 4.0, 0), V(a * 4.0 + l, 0), V(a * 4.0 + l, 0.08), V(a * 4.0, 0.08)])
					for s: float in [-1.0, 1.0]:
						var S := Vector3(s, 0, 0)
						M.q4(k, "m.sch.timb", [p0 + X * s, p + X * s, p + n * 0.115 + X * s, p0 + n0 * 0.115 + X * s], [S, S, S, S], [V(a * 4.0, 0), V(a * 4.0 + l, 0), V(a * 4.0 + l, 0.12), V(a * 4.0, 0.12)])
				was = [p, n]
	for j in us.size() - 1:      # the keel
		var p := _hull(us[j], 1.0, 1.0)
		var q := _hull(us[j + 1], 1.0, 1.0)
		var dn := Vector3(0, -0.19, 0)
		var W := Vector3(0, 0, 0.075)
		M.q4(k, "m.sch.timb", [p + dn - W, q + dn - W, q + dn + W, p + dn + W], [Vector3.DOWN, Vector3.DOWN, Vector3.DOWN, Vector3.DOWN], [V(p.x, 0), V(q.x, 0), V(q.x, 0.15), V(p.x, 0.15)])
		for s: float in [-1.0, 1.0]:
			var S := Vector3(0, 0, s)
			M.q4(k, "m.sch.timb", [p + dn + W * s, q + dn + W * s, q + W * s, p + W * s], [S, S, S, S], [V(p.x, 0), V(q.x, 0), V(q.x, 0.19), V(p.x, 0.19)])
	# its thwarts, which hold it together, and hold the lamps
	for x: float in [-13.2, -10.2, -4.5, -1.5]:
		var g := _gun((x - HX) / 8.7) + 0.06
		k.bx("m.sch.timb", x - 0.13, HY - 0.06, HZ - g, x + 0.13, HY + 0.02, HZ + g, 0.012, "ns")
		for s: float in [-1.0, 1.0]:      # (a knee at either end)
			var zz := HZ + s * (g - 0.06)
			k.tube("m.sch.timb", Kit.bend(PackedVector3Array([Vector3(x, HY + 0.02, zz - s * 0.62), Vector3(x, HY + 0.07, zz - s * 0.10), Vector3(x, HY + 0.60, zz - s * 0.06)]), 0.16, 5), 0.034, 7, true)
			k.put(_lant(k, 0.34, 0.16, 0.36), k.at(Vector3(x, HY - 0.06, HZ + s * 1.9)))
	# four tables. One is loud
	for c: Vector2 in _tables():
		for s: float in [-1.0, 1.0]:
			k.put(P.table(k, 3.12, 0.78, {"key": "m.sch.scrub"}), k.at(Vector3(c.x + s * 1.565, 0, c.y)))
			for e: float in [-1.0, 1.0]:
				k.put(P.bench(k, 3.08, "m.sch.ash", 0.30), k.at(Vector3(c.x + s * 1.565, 0, c.y + e * 0.72)))
		k.sol_box(c.x - 3.125, 0.0, c.y - 0.39, c.x + 3.125, 0.76, c.y + 0.39)
		for e: float in [-1.0, 1.0]:
			k.sol_box(c.x - 3.10, 0.0, c.y + e * 0.72 - 0.15, c.x + 3.10, 0.455, c.y + e * 0.72 + 0.15)
	var g := RandomNumberGenerator.new()
	g.seed = 80
	for q: Array in _eighty():
		if g.randf() < 0.42:
			var s := 1.0 if float(q[3]) < 90.0 else -1.0
			k.put(_bowl(k), k.at(Vector3(float(q[0]) + g.randf_range(-0.05, 0.05), 0.7605, float(q[2]) - s * g.randf_range(0.44, 0.52)), g.randf() * TAU))
	for c: Vector2 in _tables():      # (salt, and a pot of spoons)
		k.push(k.at(Vector3(c.x + 0.35, 0.7605, c.y + 0.04)))
		k.lathe("m.pot", PackedVector2Array([V(0.0, 0.0), V(0.045, 0.0), V(0.055, 0.05), V(0.048, 0.10), V(0.052, 0.115), V(0.046, 0.115), V(0.040, 0.06), V(0.0, 0.02)]), 16)
		for j in 6:
			var a := j * 1.1
			k.tube("m.sch.oak", PackedVector3Array([Vector3(cos(a) * 0.01, 0.03, sin(a) * 0.01), Vector3(cos(a) * 0.075, 0.23 + 0.01 * (j % 3), sin(a) * 0.075)]), 0.0042, 5, true)
		k.pop()
	# what there is: a vat, two arks
	k.push(k.at(Vector3(-15.15, 0, -8.45), PI * 0.5))
	k.lathe("m.brickr", PackedVector2Array([V(0.50, 0.0), V(0.50, 0.30), V(0.50, 0.30), V(0.47, 0.34), V(0.30, 0.34)]), 26)
	k.lathe("m.mantra", PackedVector2Array([V(0.30, 0.34), V(0.40, 0.42), V(0.455, 0.60), V(0.465, 0.82), V(0.44, 1.02), V(0.38, 1.13), V(0.38, 1.13), V(0.415, 1.15), V(0.41, 1.17), V(0.36, 1.17)]), 34)
	k.lathe("m.brassd", PackedVector2Array([V(0.385, 1.17), V(0.34, 1.21), V(0.20, 1.265), V(0.06, 1.29), V(0.03, 1.31), V(0.045, 1.345), V(0.0, 1.365)]), 28)
	k.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(0, 0.52, 0.42), Vector3(0, 0.52, 0.60), Vector3(0, 0.43, 0.60)]), 0.03, 4), 0.018, 8, true)
	k.tube("m.brass", PackedVector3Array([Vector3(-0.045, 0.565, 0.53), Vector3(0.045, 0.565, 0.53)]), 0.008, 6, true)
	k.sol_cyl(Vector3.ZERO, 0.52, 1.35)
	k.pop()
	for j in 2:
		k.push(k.at(Vector3(-15.62, 0, -15.95 + 1.16 * j), PI * 0.5))
		k.bx("m.sch.oak", -0.50, 0.06, -0.32, 0.50, 0.74, 0.32, 0.012)
		k.bx("m.sch.oak", -0.53, 0.74, -0.35, 0.53, 0.80, 0.35, 0.014)
		for x: float in [-0.40, 0.40]:
			k.bx("m.sch.oak", x - 0.06, 0.0, -0.31, x + 0.06, 0.06, 0.31, 0.004, "t")
			k.bx("m.brassd", x - 0.02, 0.055, -0.328, x + 0.02, 0.806, 0.328, 0.003, "b")
		if j == 1:
			k.put(_bowl(k), k.at(Vector3(0.12, 0.8005, 0.05)))
		k.sol_box(-0.53, 0.0, -0.35, 0.53, 0.80, 0.35)
		k.pop()
	# whoever eats washes up: a trough of stone, a rack
	k.push(k.at(Vector3(0.55, 0, -7.2), PI))
	k.bx("m.hone", -0.62, 0.0, 0.0, 0.70, 0.66, 0.56, 0.02, "nbt")
	k.band("m.hone", R(-0.62, 0.0, 0.70, 0.56), R(-0.52, 0.09, 0.60, 0.47), 0.66)
	for e: Array in [[Vector3(-0.52, 0, 0.09), Vector3(0.60, 0, 0.09), Vector3.BACK], [Vector3(0.60, 0, 0.47), Vector3(-0.52, 0, 0.47), Vector3.FORWARD], [Vector3(0.60, 0, 0.09), Vector3(0.60, 0, 0.47), Vector3.LEFT], [Vector3(-0.52, 0, 0.47), Vector3(-0.52, 0, 0.09), Vector3.RIGHT]]:
		k.quad("m.hone", (e[0] as Vector3) + Vector3(0, 0.42, 0), (e[1] as Vector3) + Vector3(0, 0.42, 0), (e[1] as Vector3) + Vector3(0, 0.66, 0), (e[0] as Vector3) + Vector3(0, 0.66, 0), e[2])
	k.flat("m.hone", R(-0.52, 0.09, 0.60, 0.47), 0.42)
	k.flat("water.sch", R(-0.52, 0.09, 0.60, 0.47), 0.575)
	k.tube("m.brassd", Kit.bend(PackedVector3Array([Vector3(0.05, 1.02, 0.0), Vector3(0.05, 1.02, 0.22), Vector3(0.05, 0.90, 0.24)]), 0.05, 4), 0.014, 8, true)
	k.sol_box(-0.62, 0.0, 0.0, 0.70, 0.70, 0.56)
	for y: float in [1.22, 1.50]:
		k.bx("m.sch.ash", -0.62, y, 0.0, 0.70, y + 0.02, 0.17, 0.004, "n")
		k.bx("m.sch.ash", -0.62, y + 0.075, 0.150, 0.70, y + 0.090, 0.165, 0.003)
		for j in 13:
			if g.randf() < 0.75:
				k.put(_bowl(k), Transform3D(Basis(Vector3.RIGHT, 1.22), Vector3(-0.56 + 0.0985 * j, y + 0.088, 0.062)))
	k.pop()
	# aprons
	k.bx("m.sch.oak", -5.2, 1.50, -7.232, -3.2, 1.58, -7.2, 0.006, "s")
	for j in 5:
		var x := -5.0 + 0.40 * j
		k.lathe_z("m.sch.oak", Vector3(x, 1.54, -7.32), 0.014, 0.09, 8, true)
		if j != 2:
			k.push(k.at(Vector3(x, 1.54, -7.29), PI + 0.06 * sin(j * 3.0)))
			k.bx(["c.white", "c.sch.wool", "c.white", "c.white", "c.dark"][j], -0.15, -0.72, 0.0, 0.15, -0.02, 0.045, 0.018)
			k.pop()


# ------------------------------------------------------------------ the Study Rooms
const UMB := 3.05


static func _paper_y(r: float) -> float:
	return 4.06 - 0.16 * r - 0.078 * r * r


## an umbrella of oiled paper on a stem (part). v: where its dark rings go
static func _umbrella(k: Kit, v: int) -> String:
	var nm := "sch_umb_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var ribs := 16
	var sub := 4
	var rs := [0.10, 0.32, 0.62, 0.95, 1.30, 1.62, 1.78, 2.05, 2.36, 2.52, 2.80, 3.05]
	var dark := [[4, 7], [8, 9], [2, 9]][v] as Array
	var at := func(i: int, c: int) -> Vector3:
		var a := TAU * c / (ribs * sub)
		var f := absf(fposmod(float(c) / sub, 1.0) - 0.5) * 2.0      # 1 on a rib, 0 between two
		var r: float = rs[i]
		var rr := r * (1.0 - (0.034 * (1.0 - f * f) if i == rs.size() - 1 else 0.0))
		return Vector3(sin(a) * rr, _paper_y(rr) + 0.014 - 0.034 * (1.0 - f * f) * r / UMB, cos(a) * rr)
	for i in rs.size() - 1:
		var key := "p.sch.band" if dark.has(i) or i == rs.size() - 2 else "p.sch.shade"
		for c in ribs * sub:
			var q := [at.call(i, c), at.call(i, c + 1), at.call(i + 1, c + 1), at.call(i + 1, c)]
			var n: Vector3 = ((q[1] as Vector3) - (q[3] as Vector3)).cross((q[2] as Vector3) - (q[0] as Vector3)).normalized()
			if n.y > 0.0:
				n = -n
			if key == "p.sch.band":
				M.q4(p, "p.sch.band", q, [n, n, n, n], [V(q[0].x, q[0].z), V(q[1].x, q[1].z), V(q[2].x, q[2].z), V(q[3].x, q[3].z)])
			else:
				M.q4(p, "p.sch.shade", q, [n, n, n, n], [V(q[0].x, q[0].z), V(q[1].x, q[1].z), V(q[2].x, q[2].z), V(q[3].x, q[3].z)])
	for j in ribs:
		var a := TAU * j / ribs
		var d := Vector3(sin(a), 0, cos(a))
		var pts := PackedVector3Array()
		for r: float in [0.07, 0.6, 1.15, 1.7, 2.25, 2.7, 3.08]:
			pts.append(d * r + Vector3(0, _paper_y(r) - 0.006, 0))
		p.tube("m.sch.ash", pts, PackedFloat32Array([0.013, 0.015, 0.016, 0.016, 0.014, 0.012, 0.009]), 6, true)
		p.tube("m.sch.ash", PackedVector3Array([d * 0.12 + Vector3(0, 2.62, 0), d * 1.62 + Vector3(0, _paper_y(1.62) - 0.020, 0)]), 0.010, 6, true)
	p.lathe("m.sch.oak", PackedVector2Array([V(0.045, 0.7), V(0.045, 2.46), V(0.045, 2.46), V(0.075, 2.48), V(0.125, 2.56), V(0.130, 2.66), V(0.110, 2.70), V(0.046, 2.72), V(0.042, 3.92), V(0.042, 3.92), V(0.09, 3.94), V(0.10, 4.02), V(0.10, 4.12), V(0.05, 4.18), V(0.030, 4.30), V(0.045, 4.36), V(0.0, 4.43)]), 20)
	p.lathe("m.redd", PackedVector2Array([V(0.0465, 1.92), V(0.0475, 1.925), V(0.0475, 2.045), V(0.0465, 2.05)]), 20)
	return nm


## a round table for eight, each between two boards (part)
static func _eight(k: Kit) -> String:
	if k.has_part("sch_eight"):
		return "sch_eight"
	var p := k.part("sch_eight", 0.0)
	p.lathe("m.sch.oak", PackedVector2Array([V(0.10, 0.716), V(1.43, 0.716), V(1.45, 0.728), V(1.45, 0.750), V(1.438, 0.760), V(0.0, 0.760)]), 64)
	p.lathe("m.brassd", PackedVector2Array([V(1.10, 0.7595), V(1.10, 0.7604), V(1.092, 0.7604), V(1.092, 0.7595)]), 56)      # (let into the top: whatever lies on it lies over it)
	p.lathe("m.sch.oak", PackedVector2Array([V(0.60, 0.0), V(0.60, 0.05), V(0.60, 0.05), V(0.585, 0.065), V(0.36, 0.105), V(0.20, 0.17), V(0.145, 0.26), V(0.140, 0.40), V(0.17, 0.60), V(0.24, 0.716)]), 40)
	for j in 8:
		p.push(p.at(Vector3.ZERO, TAU * j / 8.0))
		P.slab(p, "m.sch.ash", PackedVector2Array([V(0.16, 0.7605), V(1.20, 0.7605), V(1.22, 0.79), V(1.19, 0.86), V(1.09, 0.925), V(0.90, 0.965), V(0.16, 0.995)]), -0.010, 0.010)
		P.slab(p, "m.sch.oak", PackedVector2Array([V(0.10, 0.34), V(0.20, 0.47), V(0.46, 0.60), V(1.10, 0.686), V(1.22, 0.716), V(0.10, 0.716)]), -0.017, 0.017)
		p.pop()
	return "sch_eight"


## a small lamp of paper on a foot of brass (part): one to a place
static func _glim(k: Kit) -> String:
	if k.has_part("sch_glim"):
		return "sch_glim"
	var p := k.part("sch_glim", 0.0)
	p.lathe("m.brassl", PackedVector2Array([V(0.0, 0.0), V(0.052, 0.0), V(0.054, 0.008), V(0.016, 0.018), V(0.007, 0.034), V(0.007, 0.17), V(0.0, 0.17)]), 16)
	p.lathe("p.sch.hood", PackedVector2Array([V(0.072, 0.165), V(0.040, 0.290)]), 18)
	p.lathe("m.brassl", PackedVector2Array([V(0.0745, 0.160), V(0.0755, 0.166), V(0.0725, 0.170), V(0.0705, 0.165), V(0.0745, 0.160)]), 18)
	p.lathe("m.brassl", PackedVector2Array([V(0.042, 0.286), V(0.042, 0.294), V(0.0, 0.296)]), 14)
	return "sch_glim"


## a case of books on a wall, every one of them by itself (ls_z_readers.gd has cut them out of their picture). one: they are registers, all in that binding, and not yet at the end
static func _bookcase(k: Kit, w: float, h: float, d: float, sd: int, one := -1) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = sd * 331 + 17
	var key := "m.sch.oak"
	var n := maxi(1, roundi((h - 0.26) / 0.40))
	var ch := (h - 0.26) / n
	var m := maxi(1, roundi(w / 1.2))
	k.bx(key, -w * 0.5, 0.0, 0.0, w * 0.5, 0.14, d, 0.006, "nb")
	k.quad("m.sch.beam", Vector3(-w * 0.5, 0.14, 0.006), Vector3(w * 0.5, 0.14, 0.006), Vector3(w * 0.5, h - 0.12, 0.006), Vector3(-w * 0.5, h - 0.12, 0.006), Vector3.BACK)
	for i in m + 1:
		var x := -w * 0.5 + w * i / m
		k.bx(key, maxf(x - 0.017, -w * 0.5), 0.14, 0.0, minf(x + 0.017, w * 0.5), h - 0.12, d - 0.004, 0.004, "nbt")
	for j in range(1, n):
		k.bx(key, -w * 0.5 + 0.017, 0.14 + ch * j - 0.014, 0.0, w * 0.5 - 0.017, 0.14 + ch * j + 0.014, d - 0.010, 0.003, "new")
	k.bx(key, -w * 0.5 - 0.04, h - 0.12, 0.0, w * 0.5 + 0.04, h, d + 0.045, 0.012, "n")
	k.sol_box(-w * 0.5, 0.0, 0.0, w * 0.5, h, d)
	for j in n:
		var y := 0.14 + ch * j + (0.014 if j > 0 else 0.0)
		for i in m:
			var x0 := -w * 0.5 + w * i / m + 0.018
			var x1 := -w * 0.5 + w * (i + 1) / m - 0.018
			if one < 0:
				Rd._shelf(k, g, x0, x1, y, ch - 0.034, d)
				continue
			var x := x0 + 0.004      # (they begin at the top on the left)
			var to := x1 if j > 0 or i < m - 1 else lerpf(x0, x1, 0.56)
			while x + 0.046 < to:
				Rd._tome(k, Rd.FINE[one], x, x + 0.045, y, 0.31, 0.03, d - 0.045)
				x += 0.045
			if to < x1:
				k.push(Transform3D(Basis(Vector3.BACK, 0.30), Vector3(x + 0.092, y, 0)))
				Rd._tome(k, Rd.FINE[one], -0.0225, 0.0225, 0.0, 0.31, 0.03, d - 0.045)
				k.pop()


## Three essays (`sch.essays`), side by side, and in the margins what two people thought of them: one in black, one in red, who is not known. The second essay is one line long.
## Beside the third there is nothing in the margin, in either colour: at its foot stand two sets of initials, and next to them a third, in pencil
static func _essays(k: Kit, at: Transform3D) -> void:
	k.push(at)
	var note := func(key: String, x: float, z: float, w: float) -> void:      # (two hands: the black is upright and keeps to the point, the red does not)
		Rd.running(k, key, Vector3(x, 0.0018, z), w, 0.0033 if key == "m.black" else 0.0036, 0.00024 if key == "m.black" else 0.00036, 3 if key == "m.black" else 6)
	for e in 3:
		k.push(k.at(Vector3(-0.225 + 0.222 * e, 0.0, [0.012, -0.004, 0.006][e]), [0.05, -0.03, 0.025][e]))
		k.bx("m.parch", -0.10, 0.0, -0.145, 0.10, 0.0010, 0.145, 0.0, "b")
		k.panel("page.h" if e != 1 else "x.sch.one", Vector3(-0.10, 0.0014, 0.145), Vector3(0.10, 0.0014, 0.145), Vector3(0.10, 0.0014, -0.145), Vector3(-0.10, 0.0014, -0.145), Vector3.UP)
		if e == 0:
			note.call("m.black", 0.050, -0.056, 0.044)
			note.call("m.black", 0.050, -0.045, 0.028)
			note.call("x.sch.red", 0.056, -0.126, 0.026)
			k.tube("x.sch.red", PackedVector3Array([Vector3(-0.080, 0.0018, -0.1095), Vector3(-0.050, 0.0018, -0.1088), Vector3(-0.034, 0.0018, -0.1098)]), 0.0005, 4)      # ("Of course"?)
		elif e == 1:
			note.call("m.black", -0.070, -0.075, 0.058)
			for q: Array in [[-0.052, 0.134], [-0.039, 0.140], [-0.026, 0.122], [-0.013, 0.062]]:
				note.call("x.sch.red", -0.066, q[0], q[1])
			note.call("m.black", -0.060, 0.016, 0.046)
			note.call("x.sch.red", -0.050, 0.034, 0.112)
		else:
			for q: Array in [["m.black", 0.026, 0.134, 3], ["x.sch.red", 0.047, 0.133, 6], ["m.iron2", 0.069, 0.135, 9]]:
				Rd.running(k, q[0], Vector3(q[1], 0.0018, q[2]), 0.0125, 0.0038, 0.00028, q[3], 1.7, false)
		k.pop()
	k.pop()


static func _study(k: Kit, m: RefCounted) -> void:
	var mid := Vector2(18.5, 7.6)
	var top := 5.10
	k.flat("f.sch.wood", R(8.0, -0.8, 29.0, 16.0), 0.0)
	k.sol_floor(R(7.6, -1.5, 29.4, 16.4), 0.0, 0.5)
	M.wall(k, "m.sch.lime", M.Flat.new(Vector2(8.0, -0.8), Vector2(29.0, -0.8), mid), 0.6, 0.0, top, [{"s": D_STUDY["x"] - 8.0, "w": D_STUDY["w"], "h": D_STUDY["h"], "rise": 0.0, "head": "flat"}], {"sillkey": "m.hone"})
	var sr := M.Flat.new(Vector2(8.0, 16.0), Vector2(29.0, 16.0), mid)
	var wins: Array = []
	for x: float in [11.5, 18.5, 25.5]:
		wins.append({"s": x - 8.0, "w": W_STUDY["w"], "h": W_STUDY["h"], "y": W_STUDY["y"], "rise": W_STUDY["rise"], "n": W_STUDY["n"], "shut": true, "fill": "p.sch.study", "fill_d": 0.52, "frame": ["m.sch.oak", 0.06, 0.10, 0.43]})
	M.wall(k, "m.sch.lime", sr, 0.7, 0.0, top, wins, {"sillkey": "m.sch.oak"})
	for op: Dictionary in wins:
		_bars(k, "m.sch.oak", sr, op, 3, 0.70, 0.44)
	for x: float in [8.0, 29.0]:
		M.wall(k, "m.sch.lime", M.Flat.new(Vector2(x, -0.8), Vector2(x, 16.0), mid), 0.5, 0.0, top)
	for q: Array in [[Vector2(8.0, -0.8), Vector2(29.0, -0.8), [{"s": D_STUDY["x"] - 8.0, "w": D_STUDY["w"]}]], [Vector2(8.0, 16.0), Vector2(29.0, 16.0), []], [Vector2(8.0, -0.8), Vector2(8.0, 16.0), []], [Vector2(29.0, -0.8), Vector2(29.0, 16.0), []]]:
		Rd.foot(k, "m.sch.oak", M.Flat.new(q[0], q[1], mid), q[2])
	# the ceiling: one does not look at it. Joists, and boards
	k.flat("m.plank", R(8.0, -0.8, 29.0, 16.0), top, false)
	for j in 13:
		var x := 8.75 + 1.625 * j
		k.bx("m.sch.beam", x - 0.09, top - 0.24, -0.8, x + 0.09, top + 0.01, 16.0, 0.012, "tns")
	for zz: float in [3.3, 11.9]:
		k.bx("m.sch.beam", 8.0, top - 0.44, zz + 1.6 - 0.12, 29.0, top - 0.20, zz + 1.6 + 0.12, 0.016, "ew")
	# six umbrellas
	var g := RandomNumberGenerator.new()
	g.seed = 48
	for j in TREES.size():
		var c: Vector2 = TREES[j]
		k.put(_umbrella(k, j % 3), k.at(Vector3(c.x, 0, c.y), 0.196 * j))
		k.put(_eight(k), k.at(Vector3(c.x, 0, c.y)))
		k.sol_cyl(Vector3(c.x, 0, c.y), 1.44, 1.10)
		for i in 8:
			var a := TAU * (i + 0.5) / 8.0
			var d := Vector3(sin(a), 0, cos(a))
			var t := Vector3(cos(a), 0, -sin(a))
			var o := Vector3(c.x, 0.7605, c.y)
			k.put(_glim(k), k.at(o + d * 0.40))
			if j == 1 and i == 3:
				_essays(k, k.at(o + d * 1.13, a))
				continue
			var what := g.randf()
			if what < 0.30:
				k.put(P.open_book(k), k.at(o + d * (1.12 + g.randf_range(-0.03, 0.05)) + t * g.randf_range(-0.08, 0.08), a + g.randf_range(-0.15, 0.15)))
			elif what < 0.62:
				_sheets(k, o + d * 1.14 + t * g.randf_range(-0.12, 0.05), a + g.randf_range(-0.2, 0.2), g.randi_range(1, 6))
				_inkpot(k, o + d * 0.86 + t * g.randf_range(0.10, 0.20))
			if g.randf() < 0.55:
				var n := g.randi_range(1, 4)
				for q in n:
					var w := g.randf_range(0.075, 0.10)
					k.push(k.at(o + d * 0.78 - t * 0.15 + Vector3(0, 0.034 * q, 0), a + g.randf_range(-0.18, 0.18)))
					k.bx(["c.dark", "c.maro", "c.wool", "c.sch.wool"][g.randi_range(0, 3)], -w, 0.0, -0.13, w, 0.033, 0.13, 0.004)
					k.bx("m.parch", -w + 0.004, 0.005, -0.126, w + 0.002, 0.028, 0.133, 0.001)
					k.pop()
	P.seats(k, P.stool(k, "m.sch.oak"), _grove(), 0.17, 0.45)
	# books along the ends, a box for each of the forty-eight along the north
	for x: float in [8.0, 29.0]:
		for i in 2:
			k.push(k.at(Vector3(x, 0, 3.55 + 8.1 * i), PI * 0.5 if x < 18.0 else -PI * 0.5))
			_bookcase(k, 6.6, 2.62, 0.36, int(x) + i * 3)
			k.pop()
	for s: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(18.5 + s * 5.75, 0, -0.8)))
		var w := 0.98
		k.bx("m.sch.oak", -4.0, 0.0, 0.0, 4.0, 0.12, 0.40, 0.004, "nb")
		k.bx("m.sch.oak", -4.03, 1.74, 0.0, 4.03, 1.79, 0.44, 0.008, "n")
		k.quad("m.sch.beam", Vector3(-4.0, 0.12, 0.012), Vector3(4.0, 0.12, 0.012), Vector3(4.0, 1.74, 0.012), Vector3(-4.0, 1.74, 0.012), Vector3.BACK)
		for i in 9:
			k.bx("m.sch.oak", -4.0 + 1.0 * i - 0.016, 0.12, 0.0, -4.0 + 1.0 * i + 0.016, 1.74, 0.40, 0.003, "ntb")
		for r in 3:
			var y := 0.12 + 0.54 * r
			if r > 0:
				k.bx("m.sch.oak", -4.0, y - 0.012, 0.0, 4.0, y + 0.012, 0.392, 0.002, "new")
			for i in 8:
				var x := -4.0 + 1.0 * i + 0.022
				var open := g.randf() < 0.10
				if open:
					k.push(Transform3D(Basis(Vector3.UP, -g.randf_range(0.10, 0.38)), Vector3(x, 0, 0.392)))      # (not shut)
					k.bx("m.sch.ash", 0.0, y + 0.018, -0.018, w - 0.03, y + 0.522, 0.0, 0.004)
					k.sol_box(0.0, 0.0, -0.03, w - 0.03, y + 0.522, 0.03)
					k.pop()
					k.bx(["c.maro", "c.sch.wool"][i % 2], x + 0.10, y + 0.014, 0.08, x + 0.62, y + 0.20, 0.34, 0.03)
				else:
					k.bx("m.sch.ash", x, y + 0.018, 0.374, x + w - 0.03, y + 0.522, 0.394, 0.004, "n")
				if not open:
					k.lathe_z("m.sch.oak", Vector3(x + 0.86, y + 0.27, 0.394), 0.016, 0.024, 10)
					k.bx("m.parch", x + 0.36, y + 0.38, 0.394, x + 0.58, y + 0.445, 0.3955, 0.0, "n")
		k.sol_box(-4.0, 0.0, 0.0, 4.0, 1.79, 0.42)
		k.pop()
	# seats under the windows, and between them something red to look at
	for x: float in [11.5, 18.5, 25.5]:
		k.bx("c.maro", x - 1.26, 0.623, 16.04, x + 1.26, 0.70, 16.46, 0.03)
		k.sol_box(x - 1.35, 0.0, 16.0, x + 1.35, 0.66, 16.7)
	for x: float in [15.0, 22.0]:
		P.hanging(k, m, "h.maro", 1.25, 3.3, {"p": Vector3(x, 4.30, 15.985), "yaw": PI, "mat": {"sway": 0.012}})


# ------------------------------------------------------------------ the Master of Novices
const NAVE := 2.3
const CELLS := [0.88, 4.24, 7.60, 10.96, 14.32]


## The flat end of a barrel, a little larger than the barrel's own line. The two are drawn with different numbers of points: where they only met, a thread of light showed between them
static func _end(k: Kit, key: String, c: Vector2, across: Vector2, toward: Vector2, w: float, y0: float, h: float, ops: Array, o: Dictionary) -> void:
	var more: Array = []
	for op: Dictionary in ops:
		var q := op.duplicate()
		q["s"] = float(op["s"]) + 0.03
		more.append(q)
	M.tympanum(k, key, c, across, toward, w + 0.06, y0, h + 0.04, 0.0, more, o)


static func _master(k: Kit, _m: RefCounted) -> void:
	var mid := Vector2(-11.6, 7.6)
	var key := "m.sch.lime"
	k.flat("f.sch.tile", R(-16.0, -0.8, -7.2, 16.0), 0.0)
	k.sol_floor(R(-16.4, -1.5, -6.8, 16.4), 0.0, 0.5)
	k.flat("f.reed", R(-12.62, 0.10, -10.58, 11.25), 0.009)
	k.band("c.maro", R(-12.68, 0.04, -10.52, 11.31), R(-12.62, 0.10, -10.58, 11.25), 0.0095)
	M.vault(k, "m.sch.brick", Vector2(-11.6, -0.81), Vector2(-11.6, 16.01), 2.0 * NAVE, 2.45, 1.40)
	_end(k, key, Vector2(-11.6, -0.8), Vector2(1, 0), mid, 2.0 * NAVE, 2.45, 1.40, [{"s": NAVE, "w": D_MASTER["w"], "h": D_MASTER["h"], "rise": 0.0, "head": "flat"}], {"t": 0.6, "sillkey": "m.hone"})
	var win := {"s": NAVE, "w": W_TEN["w"], "h": W_TEN["h"], "y": W_TEN["y"], "rise": W_TEN["rise"], "n": W_TEN["n"], "shut": true, "fill": "p.sch.ten", "fill_d": 0.56, "frame": ["m.sch.oak", 0.05, 0.09, 0.47]}
	_end(k, key, Vector2(-11.6, 16.0), Vector2(1, 0), mid, 2.0 * NAVE, 2.45, 1.40, [win], {"t": 0.7, "sillkey": "m.sch.oak"})
	_bars(k, "m.sch.oak", M.Flat.new(Vector2(-11.6 - NAVE, 16.0), Vector2(-11.6 + NAVE, 16.0), mid), win, 2, 0.60, 0.48)
	Rd.foot(k, "m.sch.oak", M.Flat.new(Vector2(-11.6 - NAVE, -0.8), Vector2(-11.6 + NAVE, -0.8), mid), [{"s": NAVE, "w": D_MASTER["w"]}])
	Rd.foot(k, "m.sch.oak", M.Flat.new(Vector2(-11.6 - NAVE, 16.0), Vector2(-11.6 + NAVE, 16.0), mid))
	for s: float in [-1.0, 1.0]:
		var xn := -11.6 + s * NAVE
		var xb := -11.6 + s * 4.4
		var ops: Array = []
		for c: float in CELLS:
			ops.append({"s": c + 0.8, "w": 2.46, "h": 2.38, "rise": 1.70, "n": 26})
		M.wall(k, key, M.Flat.new(Vector2(xn, -0.8), Vector2(xn, 16.0), mid), 0.36, 0.0, 2.47, ops, {"back": true, "sillkey": "f.sch.tile"})
		var pier := M.Flat.new(Vector2(xn, -0.8), Vector2(xn, 16.0), mid)
		Rd.foot(k, "m.sch.oak", pier, ops, -0.026)
		for op: Dictionary in ops:
			Rd.foot_in(k, "m.sch.oak", pier, op, 0.36, false)
		for c: float in CELLS:
			M.vault(k, key, Vector2(xn + s * 0.345, c), Vector2(xb + s * 0.01, c), 2.70, 0.92, 1.62)
			_end(k, key, Vector2(xb, c), Vector2(0, 1), Vector2(-11.6, c), 2.70, 0.92, 1.62, [], {"t": 0.4})
			Rd.foot_in(k, "m.sch.oak", M.Flat.new(Vector2(xn + s * 0.36, c - 1.35), Vector2(xn + s * 0.36, c + 1.35), Vector2(-11.6, c)), {"s": 1.35, "w": 2.70}, absf(xb - xn) - 0.36)
			for q: float in [-1.0, 1.0]:
				M.wall(k, key, M.Flat.new(Vector2(xn + s * 0.36, c + q * 1.35), Vector2(xb, c + q * 1.35), Vector2(xn + s, c)), 0.33, 0.0, 0.94)
			k.push(k.at(Vector3(0, 0, c), PI * 0.5))
			_haunch(k, Vector3.ZERO, minf(xn, xn + s * 0.36), maxf(xn, xn + s * 0.36), 2.46, 2.38, 1.70)
			k.pop()
			# (nobody is meant to stand where the vault comes down)
			k.sol_box(minf(xn + s * 0.36, xb), 1.70, c - 1.36, maxf(xn + s * 0.36, xb), 2.2, c - 1.05)
			k.sol_box(minf(xn + s * 0.36, xb), 1.70, c + 1.05, maxf(xn + s * 0.36, xb), 2.2, c + 1.36)
	var g := RandomNumberGenerator.new()
	g.seed = 31
	# the first pair: two low benches, for whoever has been sent
	for s: float in [-1.0, 1.0]:
		var x := -11.6 + s * 4.12
		k.bx("m.sch.oak", x - 0.17, 0.27, CELLS[0] - 1.1, x + 0.17, 0.31, CELLS[0] + 1.1, 0.008)
		for q: float in [-0.8, 0.8]:
			k.bx("m.sch.oak", x - 0.14, 0.0, float(CELLS[0]) + q - 0.03, x + 0.14, 0.27, float(CELLS[0]) + q + 0.03, 0.004, "tb")
		k.sol_box(x - 0.17, 0.0, float(CELLS[0]) - 1.1, x + 0.17, 0.31, float(CELLS[0]) + 1.1)
	# west: the registers of all of them; a stove; where he washes; where he sleeps
	k.push(k.at(Vector3(-16.0, 0, CELLS[1]), PI * 0.5))
	_bookcase(k, 2.2, 1.62, 0.32, 5, 12)
	k.pop()
	k.push(k.at(Vector3(-15.35, 0, CELLS[2]), PI * 0.5))
	k.bx("m.shell", -0.52, 0.0, -0.50, 0.52, 0.16, 0.44, 0.02, "b")
	k.bx("m.mold", -0.46, 0.16, -0.46, 0.46, 1.36, 0.38, 0.05, "b")
	k.bx("m.shell", -0.50, 1.36, -0.50, 0.50, 1.44, 0.43, 0.02)
	k.bx("m.mold", -0.26, 1.44, -0.44, 0.26, 2.30, 0.06, 0.05, "b")
	k.bx("m.black", -0.17, 0.40, 0.30, 0.17, 0.74, 0.382, 0.02, "n")
	k.quad("g.oil", Vector3(-0.125, 0.445, 0.3835), Vector3(0.125, 0.445, 0.3835), Vector3(0.125, 0.60, 0.3835), Vector3(-0.125, 0.60, 0.3835), Vector3.BACK)
	for x: float in [-0.06, 0.0, 0.06]:
		k.bx("m.iron", x - 0.007, 0.43, 0.383, x + 0.007, 0.72, 0.394, 0.0)
	k.push(k.at(Vector3(0.20, 1.44, 0.20), 0.5))      # (the kettle)
	k.lathe("m.iron", PackedVector2Array([V(0.0, 0.0), V(0.085, 0.0), V(0.115, 0.05), V(0.105, 0.11), V(0.05, 0.145), V(0.05, 0.145), V(0.045, 0.155), V(0.012, 0.165), V(0.018, 0.185), V(0.0, 0.19)]), 20)
	k.tube("m.iron", PackedVector3Array([Vector3(0.09, 0.055, 0), Vector3(0.155, 0.09, 0), Vector3(0.175, 0.135, 0)]), PackedFloat32Array([0.022, 0.014, 0.010]), 7, true)
	k.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(-0.09, 0.12, 0), Vector3(-0.07, 0.25, 0), Vector3(0.07, 0.25, 0), Vector3(0.09, 0.12, 0)]), 0.05, 4), 0.007, 6)
	k.pop()
	k.sol_box(-0.52, 0.0, -0.65, 0.52, 1.5, 0.44)
	k.pop()
	k.push(k.at(Vector3(-15.68, 0, CELLS[3]), PI * 0.5))
	k.put(P.table(k, 0.95, 0.50, {"key": "m.sch.oak"}), k.at(Vector3.ZERO))
	k.lathe("m.white", PackedVector2Array([V(0.0, 0.762), V(0.10, 0.762), V(0.21, 0.86), V(0.20, 0.862), V(0.09, 0.775), V(0.0, 0.772)]), 26)
	k.put(P.jar(k, 0.10, 0.26, "m.white", false), k.at(Vector3(-0.34, 0.76, 0.02)))
	k.bx("c.white", 0.27, 0.761, -0.12, 0.44, 0.80, 0.14, 0.014)
	k.sol_box(-0.48, 0.0, -0.27, 0.48, 0.80, 0.27)
	k.pop()
	for s: float in [-1.0, 1.0]:      # his bed; and across from it a shorter one, made up, for whoever cannot sleep
		var l := 1.94 if s < 0.0 else 1.46
		k.push(k.at(Vector3(-11.6 + s * 3.93, 0, float(CELLS[4]) + 0.10)))
		k.bx("m.sch.oak", -0.40, 0.18, -l * 0.5, 0.40, 0.27, l * 0.5, 0.008)
		for q: Array in [[-0.36, -l * 0.5 + 0.05], [0.36, -l * 0.5 + 0.05], [-0.36, l * 0.5 - 0.05], [0.36, l * 0.5 - 0.05]]:
			k.bx("m.sch.oak", float(q[0]) - 0.035, 0.0, float(q[1]) - 0.035, float(q[0]) + 0.035, 0.34, float(q[1]) + 0.035, 0.006, "b")
		k.bx("c.white", -0.375, 0.27, -l * 0.5 + 0.02, 0.375, 0.36, l * 0.5 - 0.02, 0.03)
		k.bx("c.maro" if s < 0.0 else "c.sch.wool", -0.395, 0.30, -l * 0.5 + 0.46, 0.395, 0.395, l * 0.5 - 0.005, 0.03)
		k.bx("c.white", -0.24, 0.35, -l * 0.5 + 0.06, 0.24, 0.44, -l * 0.5 + 0.38, 0.035)
		k.sol_box(-0.40, 0.0, -l * 0.5, 0.40, 0.42, l * 0.5)
		k.pop()
	# east: what was taken away, with a name on each; his table; a chest
	k.push(k.at(Vector3(-7.2, 0, CELLS[1]), -PI * 0.5))
	for y: float in [0.62, 1.06]:
		k.bx("m.sch.oak", -1.16, y - 0.028, 0.0, 1.16, y, 0.34, 0.005, "n")
	for x: float in [-1.10, 0.0, 1.10]:
		k.bx("m.sch.oak", x - 0.016, 0.0, 0.0, x + 0.016, 1.06, 0.32, 0.004, "nt")
	k.sol_box(-1.16, 0.0, 0.0, 1.16, 1.10, 0.35)
	for y: float in [0.62, 1.06]:
		for j in 8:
			var x := -1.00 + 0.285 * j
			if y < 1.0 and j % 3 == 2:
				continue
			_taken(k, Vector3(x, y, 0.16 + g.randf_range(-0.03, 0.04)), (j * 3 + int(y * 10.0)) % 6, g.randf() * TAU)
			k.tube("m.thread", PackedVector3Array([Vector3(x, y + 0.02, 0.24), Vector3(x + 0.03, y + 0.004, 0.30), Vector3(x + 0.03, y - 0.02, 0.342)]), 0.0016, 4)
			k.quad("m.parch", Vector3(x + 0.004, y - 0.078, 0.3425), Vector3(x + 0.056, y - 0.078, 0.3425), Vector3(x + 0.056, y - 0.018, 0.3425), Vector3(x + 0.004, y - 0.018, 0.3425), Vector3.BACK)
	k.pop()
	k.push(k.at(Vector3(-8.05, 0, CELLS[2]), -PI * 0.5))
	k.put(P.table(k, 1.36, 0.66, {"key": "m.sch.oak"}), k.at(Vector3.ZERO))
	k.sol_box(-0.68, 0.0, -0.33, 0.68, 0.76, 0.33)
	k.put(_glim(k), k.at(Vector3(-0.42, 0.7605, -0.16)))
	_inkpot(k, Vector3(0.44, 0.7605, -0.12))
	for j in 3:
		k.bx(["c.dark", "c.wool", "c.maro"][j], 0.28 - 0.02 * j, 0.7605 + 0.036 * j, -0.10 + 0.02 * j, 0.50 - 0.01 * j, 0.7955 + 0.036 * j, 0.22, 0.004)
	k.pop()
	k.put(P.stool(k, "m.sch.oak"), k.at(Vector3(-8.72, 0, CELLS[2])))
	k.sol_cyl(Vector3(-8.72, 0, CELLS[2]), 0.17, 0.45)
	k.put(P.chest(k, 1.15, 0.52, 0.52, "m.sch.oak"), k.at(Vector3(-7.52, 0, CELLS[3]), -PI * 0.5))
	k.sol_box(-7.80, 0.0, float(CELLS[3]) - 0.6, -7.2, 0.53, float(CELLS[3]) + 0.6)
	# the two chairs
	P.rug(k, Vector3(-11.6, 0.0, 12.5), 2.9, 1.9, 0.0, "c.rug")
	k.put(P.chair(k, "m.sch.oak", "c.maro"), k.at(Vector3(-10.85, 0.004, 12.5), -PI * 0.5))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(1.0, 0.745, 1.0)), Vector3(-12.35, 0.004, 12.5)))
	k.put(P.chair(k, "m.sch.oak", "c.dark"), k.at(Vector3.ZERO))
	k.pop()
	for q: Array in [[Vector3(-12.59, 0.14, 12.265), 0.026], [Vector3(-12.125, 0.40, 12.74), 0.025]]:      # (mended, with cord)
		for j in 5:
			k.push(k.at((q[0] as Vector3) + Vector3(0, 0.0095 * j, 0)))
			k.lathe("m.rope", PackedVector2Array([V(q[1], -0.005), V(float(q[1]) + 0.004, 0.0), V(q[1], 0.005)]), 10)
			k.pop()
	for x: float in [-10.85, -12.35]:
		var e := 1.0 if x > -11.0 else -1.0
		var f := 1.0 if x > -11.0 else 0.745
		k.sol_box(x - 0.27, 0.0, 12.23, x + 0.27, 0.70 * f, 12.77)
		k.sol_box(minf(x + e * 0.16, x + e * 0.29), 0.0, 12.23, maxf(x + e * 0.16, x + e * 0.29), 1.10 * f, 12.77)
	k.push(k.at(Vector3(-11.60, 0, 13.05)))      # (a kettle's stand between them, two cups)
	k.lathe("m.sch.oak", PackedVector2Array([V(0.0, 0.0), V(0.13, 0.0), V(0.13, 0.02), V(0.03, 0.05), V(0.025, 0.36), V(0.19, 0.39), V(0.19, 0.41), V(0.0, 0.412)]), 22)
	for x: float in [-0.08, 0.08]:
		k.push(k.at(Vector3(x, 0.412, 0.0)))
		k.lathe("m.white", PackedVector2Array([V(0.0, 0.0), V(0.020, 0.0), V(0.036, 0.040), V(0.034, 0.041), V(0.018, 0.006), V(0.0, 0.005)]), 14)
		k.pop()
	k.put(_glim(k), k.at(Vector3(0.0, 0.412, 0.09)))
	k.sol_cyl(Vector3.ZERO, 0.19, 0.42)
	k.pop()
	# the sill, and the book that is on it
	k.put(P.open_book(k), k.at(Vector3(-11.6, 0.925, 15.0 + 0.77 + 0.41), PI + 0.10))
	k.sol_box(-11.6 - 0.95, 0.0, 16.0, -11.6 + 0.95, 0.92, 16.7)


## a thing somebody has had to do without for a month
static func _taken(k: Kit, p: Vector3, v: int, yaw: float) -> void:
	k.push(k.at(p, yaw))
	match v:
		0:      # a top
			k.push(Transform3D(Basis(Vector3.BACK, 0.62), Vector3(0, 0.034, 0)))
			k.lathe("m.sch.ash", PackedVector2Array([V(0.0, -0.044), V(0.006, -0.036), V(0.038, 0.004), V(0.040, 0.014), V(0.012, 0.022), V(0.006, 0.050), V(0.0, 0.052)]), 18)
			k.lathe("m.redd", PackedVector2Array([V(0.0385, 0.003), V(0.0412, 0.008), V(0.0408, 0.014)]), 18)
			k.pop()
		1:      # a whistle
			k.tube("m.reed", PackedVector3Array([Vector3(-0.055, 0.011, 0), Vector3(0.055, 0.011, 0)]), 0.011, 10, true)
			k.bx("m.black", 0.018, 0.019, -0.004, 0.030, 0.0235, 0.004, 0.0)
		2:      # the box with the beetle in it. There are holes in the lid
			k.bx("m.sch.ash", -0.045, 0.0, -0.034, 0.045, 0.036, 0.034, 0.003)
			for j in 6:
				k.bx("m.black", -0.030 + 0.012 * j, 0.0361, -0.002 + 0.010 * (j % 2), -0.027 + 0.012 * j, 0.0364, 0.001 + 0.010 * (j % 2), 0.0, "b")
		3:      # marbles
			for j in 5:
				k.ball(["m.alab", "m.neph", "m.terra", "m.white", "m.bas"][j], Vector3(0.024 * cos(j * 1.3) * (1.0 + 0.3 * j), 0.011, 0.024 * sin(j * 1.3) * (1.0 + 0.3 * j)), 0.011, 9)
		4:      # a sling
			k.tube("m.rope", PackedVector3Array([Vector3(-0.08, 0.006, 0.01), Vector3(-0.02, 0.008, -0.03), Vector3(0.03, 0.008, 0.02), Vector3(0.08, 0.006, -0.01)]), 0.004, 5)
			k.bx("c.dark", -0.022, 0.004, -0.018, 0.026, 0.012, 0.014, 0.004)
		_:      # an animal of some kind, whittled
			k.bx("m.sch.ash", -0.040, 0.020, -0.012, 0.030, 0.046, 0.012, 0.007)
			k.bx("m.sch.ash", 0.022, 0.036, -0.010, 0.050, 0.062, 0.010, 0.006)
			for q: float in [-0.030, 0.020]:
				k.bx("m.sch.ash", q - 0.005, 0.0, -0.010, q + 0.005, 0.024, 0.010, 0.002)
	k.pop()


# ------------------------------------------------------------------ the Hall of Forms
const F0 := Vector2(-30.0, -17.0)
const F1 := Vector2(-17.2, 16.0)
const RIDGE := 6.62
const AMP := 1.10
const BAY := 5.5


## the roof: straight across, and a wave along either side; where the one goes up the other goes down
static func roof(x: float, zz: float) -> float:
	return RIDGE + (x - FX) / 6.4 * AMP * cos(TAU * (zz + 17.0) / BAY)


static func _roof_n(x: float, zz: float) -> Vector3:
	var t := TAU * (zz + 17.0) / BAY
	return Vector3(AMP * cos(t) / 6.4, -1.0, -(x - FX) / 6.4 * AMP * sin(t) * TAU / BAY).normalized()


## the first form: twenty-four steps, and they go round a glass. [where, which way, which foot]
static func steps() -> Array:
	var W := 1.36
	var T := 1.95
	var line := PackedVector2Array()
	for j in 13:
		line.append(Vector2(lerpf(-W, W, j / 12.0), -T))
	for j in range(1, 41):
		var t := -1.0 + 2.0 * j / 40.0
		line.append(Vector2(0.17 + (W - 0.17) * pow(absf(t), 1.7), T * t))
	for j in range(1, 13):
		line.append(Vector2(lerpf(W, -W, j / 12.0), T))
	for j in range(1, 41):
		var t := 1.0 - 2.0 * j / 40.0
		line.append(Vector2(-0.17 - (W - 0.17) * pow(absf(t), 1.7), T * t))
	var L := 0.0
	for j in line.size() - 1:
		L += line[j].distance_to(line[j + 1])
	var out: Array = []
	for i in 24:
		var want := L * (i + 0.35) / 24.0
		var j := 0
		while j < line.size() - 2 and want > line[j].distance_to(line[j + 1]):
			want -= line[j].distance_to(line[j + 1])
			j += 1
		var d := (line[j + 1] - line[j]).normalized()
		var side := -1.0 if i % 2 == 0 else 1.0
		var p := line[j] + d * want + Vector2(-d.y, d.x) * side * 0.085
		out.append([Vector2(FX, -3.25) + p, atan2(d.x, d.y) - side * 0.13, side])
	return out


static func _forms(k: Kit, z: Variant) -> void:
	var mid := Vector2(FX, -0.5)
	var key := "m.sch.lime"
	k.flat("f.sch.board", R(F0.x, F0.y, F1.x, F1.y), 0.0)
	k.sol_floor(R(F0.x - 0.4, F0.y - 0.4, F1.x + 0.5, F1.y + 0.4), 0.0, 0.5)
	var wr := M.Flat.new(Vector2(F0.x, F0.y), Vector2(F0.x, F1.y), mid)
	var wins: Array = []
	for j in 6:
		wins.append({"s": BAY * (j + 0.5), "w": W_WEST["w"], "h": W_WEST["h"], "y": W_WEST["y"], "rise": W_WEST["rise"], "n": W_WEST["n"], "shut": true, "fill": "p.sch.west", "fill_d": 0.60, "frame": ["m.sch.oak", 0.07, 0.12, 0.50]})
	M.wall(k, key, wr, 0.8, 0.0, 7.85, wins, {"back": true, "sillkey": "m.sch.oak"})
	for op: Dictionary in wins:
		_bars(k, "m.sch.oak", wr, op, 3, 0.92, 0.51, 0.040)
	var er := M.Flat.new(Vector2(F1.x, F0.y), Vector2(F1.x, F1.y), mid)
	var nis: Array = [{"s": 13.0, "w": 2.0, "h": 3.0, "rise": 1.5, "n": 26}]
	for zz: float in [-11.5, -0.5, 5.0, 10.5]:
		nis.append({"s": zz + 17.0, "w": 2.5, "h": 5.9, "rise": 4.4, "n": 28, "deep": 0.32, "shut": true, "fill": key, "fill_d": 0.32})
	M.wall(k, key, er, 0.6, 0.0, 7.85, nis, {"sillkey": "m.hone"})
	Rd.foot(k, "m.sch.oak", wr)
	var low: Array = []
	for op: Dictionary in nis:
		low.append({"s": op["s"], "w": op["w"], "foot": -0.026 if op.has("fill") else 0.0})
		if op.has("fill"):
			Rd.foot_in(k, "m.sch.oak", er, op, 0.32)
	Rd.foot(k, "m.sch.oak", er, low)
	Rd.foot(k, "m.hone", M.Flat.new(Vector2(BX0, -6.0), Vector2(BX0, -2.0), Vector2(0, -4)), [{"s": 2.0, "w": 2.0}])
	M.wall(k, key, M.Flat.new(Vector2(BX0, -6.0), Vector2(BX0, -2.0), Vector2(0, -4)), 0.6, 0.0, LOW + HIGH + 0.02, [{"s": 2.0, "w": 2.0, "h": 3.0, "rise": 1.5, "n": 26}], {"sillkey": "m.hone"})
	k.push(k.at(Vector3(0, 0, -4), PI * 0.5))
	_haunch(k, Vector3.ZERO, F1.x, BX0, 2.0, 3.0, 1.5)
	k.pop()
	var end := {"s": 6.4, "w": 3.5, "h": 4.7, "rise": 3.3, "n": 30, "deep": 0.62, "shut": true, "fill": key, "fill_d": 0.62}
	for zz: float in [F0.y, F1.y]:
		M.wall(k, key, M.Flat.new(Vector2(F0.x, zz), Vector2(F1.x, zz), mid), 0.7, 0.0, 7.85, [end], {"sillkey": "f.sch.board", "back": true})
		Rd.foot(k, "m.sch.oak", M.Flat.new(Vector2(F0.x, zz), Vector2(F1.x, zz), mid), [end], -0.026)
		Rd.foot_in(k, "m.sch.oak", M.Flat.new(Vector2(F0.x, zz), Vector2(F1.x, zz), mid), end, 0.62)
	# the roof: brick laid on joists, and every joist is straight
	var n := 132
	var acc := 0.0
	for j in n:
		var z0 := lerpf(F0.y, F1.y, float(j) / n)
		var z1 := lerpf(F0.y, F1.y, float(j + 1) / n)
		var l := Vector2(z1 - z0, roof(F0.x, z1) - roof(F0.x, z0)).length()
		for i in 4:
			var x0 := F0.x + 3.2 * i
			var x1 := x0 + 3.2
			M.q4(k, "m.sch.brick", [Vector3(x0, roof(x0, z0), z0), Vector3(x1, roof(x1, z0), z0), Vector3(x1, roof(x1, z1), z1), Vector3(x0, roof(x0, z1), z1)], [_roof_n(x0, z0), _roof_n(x1, z0), _roof_n(x1, z1), _roof_n(x0, z1)],
				[V(x0, acc), V(x1, acc), V(x1, acc + l), V(x0, acc + l)])
		acc += l
	for j in 60:
		var zz := F0.y + 0.275 + 0.55 * j
		var a := Vector3(F0.x, roof(F0.x, zz), zz)
		var b := Vector3(F1.x, roof(F1.x, zz), zz)
		var X := (b - a).normalized()
		k.push(Transform3D(Basis(X, Vector3.BACK.cross(X), Vector3.BACK), (a + b) * 0.5))
		var hl := a.distance_to(b) * 0.5
		k.bx("m.sch.ash", -hl, -0.150, -0.032, hl, 0.02, 0.032, 0.005, "ewt")
		k.pop()
	k.bx("m.sch.timb", FX - 0.11, RIDGE - 0.50, F0.y, FX + 0.11, RIDGE - 0.145, F1.y, 0.014, "ns")
	# what the ridge lies on: five trees of iron
	for zz: float in [-11.5, -6.0, -0.5, 5.0, 10.5]:
		k.push(k.at(Vector3(FX, 0, zz)))
		k.lathe("m.iron", PackedVector2Array([V(0.19, 0.0), V(0.19, 0.022), V(0.19, 0.022), V(0.180, 0.030), V(0.110, 0.036), V(0.092, 0.060), V(0.084, 0.14), V(0.092, 0.20), V(0.100, 0.215), V(0.092, 0.232), V(0.0, 0.232)]), 26)
		k.tube("m.iron", PackedVector3Array([Vector3(0, 0.2, 0), Vector3(0, 2.4, 0), Vector3(0, 4.30, 0)]), PackedFloat32Array([0.066, 0.058, 0.050]), 14)
		for y: float in [0.24, 1.42, 4.28]:
			k.lathe("m.iron", PackedVector2Array([V(0.055, y - 0.035), V(0.084, y - 0.022), V(0.084, y + 0.022), V(0.055, y + 0.035)]), 16)
		for s: float in [-1.0, 1.0]:
			var arm := Kit.bend(PackedVector3Array([Vector3(0, 4.26, 0), Vector3(0, 4.85, s * 0.10), Vector3(0, 5.62, s * 0.86), Vector3(0, RIDGE - 0.50, s * 1.72)]), 0.5, 6)
			var thin := PackedFloat32Array()
			for i in arm.size():
				thin.append(lerpf(0.046, 0.028, float(i) / (arm.size() - 1)))
			k.tube("m.iron", arm, thin, 9, true)
		k.tube("m.iron", PackedVector3Array([Vector3(0, 4.28, 0), Vector3(0, RIDGE - 0.50, 0)]), 0.022, 8)
		k.sol_cyl(Vector3.ZERO, 0.20, 0.24)
		k.sol_cyl(Vector3.ZERO, 0.10, 4.4)
		k.pop()
	# twenty-four steps in brass. And, between them, where the boards have been worn the other way about
	var st := steps()
	for j in 24:
		var q: Array = st[j]
		var p: Vector2 = q[0]
		_foot(k, "m.sch.slatee", Vector3(p.x, 0.0030, p.y), q[1], q[2], 1.06, false, 0.009)
		_foot(k, "m.brass" if float(q[2]) < 0.0 else "m.brassd", Vector3(p.x, 0.0062, p.y), q[1], q[2], 1.06)
		var e: Array = st[(j + 1) % 24]
		var h := (p + (e[0] as Vector2)) * 0.5
		_foot(k, "f.sch.hollow", Vector3(2.0 * FX - h.x, 0.0018, h.y), PI - lerp_angle(q[1], e[1], 0.5) + PI, -float(q[2]), 1.04)
	# along the inner wall: staves, benches, sashes; and in the ends a drum, and a glass
	var g := RandomNumberGenerator.new()
	g.seed = 24
	for zz: float in [-11.5, 5.0, 10.5]:
		k.push(k.at(Vector3(F1.x + 0.32, 0, zz), -PI * 0.5))
		for y: float in [0.34, 1.30]:
			k.bx("m.sch.oak", -1.16, y - 0.05, 0.0, 1.16, y + 0.05, 0.10, 0.008, "n")
			k.bx("m.sch.oak", -1.16, y - 0.05, 0.155, 1.16, y + 0.05, 0.19, 0.008)
			for x: float in [-1.15, 0.0, 1.13]:
				k.bx("m.sch.oak", x - 0.01, y - 0.045, 0.09, x + 0.03, y + 0.045, 0.16, 0.0)
		k.bx("m.sch.oak", -1.16, 0.0, 0.03, 1.16, 0.06, 0.23, 0.01, "b")
		for j in 11:
			if g.randf() < 0.80:
				var x := -1.02 + 0.205 * j
				k.tube("m.sch.ash", PackedVector3Array([Vector3(x, 0.06, 0.128), Vector3(x + g.randf_range(-0.03, 0.03), 1.86 + g.randf_range(-0.06, 0.06), 0.128)]), 0.0165, 8, true)
		k.sol_box(-1.18, 0.0, 0.0, 1.18, 1.9, 0.24)
		k.pop()
	for zz: float in [-14.25, -8.35, 2.25, 7.75, 13.25]:
		k.put(P.bench(k, 2.1, "m.sch.oak", 0.36), k.at(Vector3(F1.x - 0.24, 0, zz), PI * 0.5))
		k.sol_box(F1.x - 0.42, 0.0, zz - 1.05, F1.x - 0.06, 0.455, zz + 1.05)
	k.bx("m.sch.oak", F1.x - 0.03, 1.62, -1.55, F1.x, 1.70, 0.55, 0.006, "e")
	k.push(k.at(Vector3(F1.x + 0.32, 0, -0.5), -PI * 0.5))
	k.bx("m.sch.oak", -1.0, 1.60, 0.0, 1.0, 1.70, 0.028, 0.006, "n")
	for j in 9:
		var x := -0.88 + 0.22 * j
		k.lathe_z("m.sch.oak", Vector3(x, 1.65, 0.028), 0.013, 0.085, 8)
		if j != 5:
			var w := g.randf_range(0.040, 0.055)
			for s: float in [-1.0, 1.0]:
				var l := g.randf_range(0.85, 1.15)
				var rows: Array = []
				for i in 7:
					var t := i / 6.0
					rows.append(PackedVector3Array([Vector3(x + s * 0.030 - w * 0.5, 1.672 - l * t, 0.070 + 0.012 * sin(t * 5.0 + j)), Vector3(x + s * 0.030 + w * 0.5, 1.672 - l * t, 0.076 + 0.012 * cos(t * 4.0 + j))]))
				k.sheet("c.saff" if j != 2 else "c.white", rows, false, 1.0, true)
	k.pop()
	_drum(k, z)
	_ends(k, z)


static func _drum(k: Kit, z: Variant) -> void:
	var c := Vector3(FX, 1.55, F0.y - 0.02)
	k.push(k.at(Vector3(FX, 0, F0.y - 0.02)))
	for s: float in [-1.0, 1.0]:
		k.bx("m.sch.oak", s * 0.86 - 0.07, 0.10, -0.09, s * 0.86 + 0.07, 2.62, 0.09, 0.014, "b")
		k.bx("m.sch.oak", s * 0.86 - 0.10, 0.0, -0.44, s * 0.86 + 0.10, 0.12, 0.44, 0.02, "b")
		k.sol_box(s * 0.86 - 0.12, 0.0, -0.44, s * 0.86 + 0.12, 2.6, 0.44)
	k.bx("m.sch.oak", -1.06, 2.60, -0.10, 1.06, 2.74, 0.10, 0.02)
	k.bx("m.sch.oak", -0.80, 0.34, -0.05, 0.80, 0.44, 0.05, 0.01, "ew")
	for s: float in [-1.0, 1.0]:
		k.tube("m.rope", PackedVector3Array([Vector3(s * 0.42, 2.62, 0.0), Vector3(s * 0.36, 2.14, 0.10)]), 0.013, 6)
		k.tube("m.rope", PackedVector3Array([Vector3(s * 0.42, 2.62, 0.0), Vector3(s * 0.36, 2.14, -0.10)]), 0.013, 6)
	k.sol_box(-0.72, 0.85, -0.42, 0.72, 2.25, 0.42)
	k.pop()
	var prof := PackedVector2Array()
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), c))      # (its axis goes along the hall)
	for j in 13:
		var t := -1.0 + j / 6.0
		prof.append(V(0.60 + 0.085 * (1.0 - t * t), 0.36 * t))
	k.lathe("m.lacr", prof, 40)
	for s: float in [-1.0, 1.0]:
		var pr := PackedVector2Array([V(0.0, s * 0.366), V(0.55, s * 0.366), V(0.605, s * 0.362), V(0.612, s * 0.30), V(0.606, s * 0.29)])
		if s > 0.0:
			pr.reverse()
		k.lathe("m.parch", pr, 40)
		for j in 30:
			var a := TAU * j / 30.0
			k.ball("m.brassd", Vector3(cos(a) * 0.618, s * 0.325, sin(a) * 0.618), 0.016, 6)
	k.pop()
	k.tube("m.sch.ash", PackedVector3Array([Vector3(FX + 1.02, 0.13, F0.y + 0.24), Vector3(FX + 1.02, 0.80, F0.y + 0.13)]), 0.016, 8, true)
	k.ball("c.dark", Vector3(FX + 1.02, 0.84, F0.y + 0.125), 0.055, 10)
	var host: Node = z.host
	z.use(Vector3(FX, 1.5, F0.y + 1.15), "Strike the drum", func() -> void:
		host.call("sound", "drum", z.transform * c, 1.0)
		host.call("toast", "Once", "Overhead somebody stops, and goes on.", 6.0),
		{"sub": "Once is the beginning. Twice is the end", "reach": 2.0, "toward": Vector3(FX, 1.55, F0.y + 0.32), "box": [FX - 0.72, 0.85, F0.y - 0.42, FX + 0.72, 2.25, F0.y + 0.40]})


static func _ends(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	# a step across the south end, for whoever is teaching; on it, in the niche, a glass that is as long as the form
	k.bx("m.sch.oak", FX - 3.6, 0.0, F1.y - 1.9, FX + 3.6, 0.20, F1.y, 0.012, "bs")
	k.flat("f.sch.board", R(FX - 3.58, F1.y - 1.88, FX + 3.58, F1.y), 0.2035)
	k.flat("f.sch.board", R(FX - 1.75, F1.y, FX + 1.75, F1.y + 0.62), 0.2035)
	k.sol_box(FX - 3.6, 0.0, F1.y - 1.9, FX + 3.6, 0.20, F1.y + 0.62)
	k.push(k.at(Vector3(FX, 0.2035, F1.y + 0.10), PI))
	k.bx("m.sch.oak", -0.44, 0.0, -0.24, 0.44, 0.60, 0.24, 0.02, "b")
	k.bx("m.sch.oak", -0.48, 0.60, -0.28, 0.48, 0.65, 0.28, 0.012)
	k.sol_box(-0.48, 0.0, -0.28, 0.48, 1.9, 0.28)
	k.push(k.at(Vector3(0, 0.65, 0)))
	P.hourglass(k, 1.05, 0.25, {})
	k.pop()
	k.pop()
	# ---- stand in it. The house walks one round
	var st := steps()
	var first: Vector2 = st[0][0]
	var way: Array = []
	for j in range(0, 24, 1):
		var p: Vector2 = st[j][0]
		var q: Vector2 = st[(j + 1) % 24][0]
		var c := (p + q) * 0.5
		way.append(Vector3(c.x, 0.02, c.y))
	var ww: Array = way.slice(1)
	z.use(Vector3(first.x, 1.1, first.y), "Stand in the first print", func() -> void:
		var from: Vector3 = (z.transform as Transform3D).affine_inverse() * (host.call("eye_feet") as Vector3)
		var look := Vector3(-29.6, 2.2, -3.25)
		var third := func() -> void:
			host.call("haul_in", "school", ww.slice(11) + [way[0]], 9.0, {"look": look, "then": func() -> void:
				host.call("pass_time", 1.0, "The first form", "The feet are smaller than one's own. After the ninth time one has stopped looking down. After the twentieth somebody else is doing it, a little to the left.", func() -> void: host.call("set_flag", "novice"))})
		var second := func() -> void:
			host.call("sound", "wood", z.transform * Vector3(FX, 0.0, -3.25), 0.25)
			host.call("haul_in", "school", [way[0]] + ww.slice(0, 12), 9.0, {"look": look, "then": third})
		host.call("haul_in", "school", [from, way[0]], 1.4, {"look": look, "then": second}),
		{"sub": "It is a left one", "reach": 2.0, "toward": Vector3(first.x, 0.03, first.y), "plate": [first.x - 0.20, 0.03, first.y - 0.20, first.x + 0.20, first.y + 0.20]})


# ------------------------------------------------------------------ doors
static func _near(z: Variant, xf: Transform3D, w: float, st: Dictionary, dt: float, out := 2.1) -> bool:
	var host: Node = z.host
	var lp: Vector3 = (z.transform * xf).affine_inverse() * (host.call("eye_feet") as Vector3)
	st["look"] = float(st["look"]) - dt
	if float(st["look"]) <= 0.0:
		st["look"] = 0.22
		st["folk"] = host.call("someone_near", z.transform * xf, w * 0.5 + 0.35, minf(out, 1.6))
	return bool(st["folk"]) or absf(lp.x) < w * 0.5 + (0.7 if out > 2.0 else 0.35) and lp.z < 2.1 and lp.z > -out and lp.y > -1.0 and lp.y < 2.6


## two leaves under a curved head: they open one way only, into the room at +z (as the Reading Room's)
static func _gate(z: Variant, name: String, xf: Transform3D, w: float, h: float, r: float, key: String, strap: String) -> void:
	var leaves: Array = []
	var hinge: Array = []
	for s in 2:
		var q := Kit.new()
		var lw := w * 0.5 - 0.006
		if s == 1:
			q.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
		P.leaf(q, lw, h, {"full": w, "rise": r, "t": 0.06, "key": key, "strap": strap})
		if s == 1:
			q.pop()
		q.sol_box(0.0 if s == 0 else -lw, 0.0, -0.06, lw if s == 0 else 0.0, h, 0.06)
		hinge.append(xf * Transform3D(Basis.IDENTITY, Vector3((s - 0.5) * w, 0, 0)))
		leaves.append(z.mover("%s%s" % [name, "LR"[s]], q, hinge[s], true))
	var st := {"look": 0.0, "folk": false, "held": 0.0, "open": 0.0}
	z.tick(func(dt: float) -> void:
		if _near(z, xf, w, st, dt):
			st["held"] = 1.1
		st["held"] = maxf(0.0, float(st["held"]) - dt)
		var was: float = st["open"]
		var now := move_toward(was, 1.0 if float(st["held"]) > 0.0 else 0.0, dt * 1.1)
		if now == was:
			return
		if was == 0.0:
			(z.host as Node).call("sound", "door", z.transform * xf.origin, 0.6)
		st["open"] = now
		var e := now * now * (3.0 - 2.0 * now)
		for s in 2:
			(leaves[s] as Node3D).transform = (hinge[s] as Transform3D) * Transform3D(Basis(Vector3.UP, -(1.0 - 2.0 * s) * 1.5 * e), Vector3.ZERO)
			for c: Node in (leaves[s] as Node).get_children():
				if c is CollisionShape3D:
					(c as CollisionShape3D).disabled = e > 0.02)


## a door in the Long Board: it is slate as far as the slate goes, and what is written on it goes with it when it opens. It opens inward, against the side of the opening
static func _slate_door(z: Variant, name: String, d: Dictionary) -> void:
	var w: float = d["w"]
	var h: float = d["h"]
	var x0 := float(d["x"]) - w * 0.5
	var g := 0.004
	var q := Kit.new()
	q.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.050)))      # (the hinge is at its inner face)
	q.bx("m.sch.oak", g, 0.008, -0.026, w - g, h - g, 0.034, 0.003)
	q.bx("m.sch.oak", g, 0.008, -0.030, w - g, 0.74, -0.020, 0.0)
	q.bx("m.sch.oak", g, 0.74, -0.085, w - g, 0.80, -0.020, 0.006)
	M.q4(q, "m.sch.slate", [Vector3(w - g, 0.80, -0.035), Vector3(g, 0.80, -0.035), Vector3(g, h - g, -0.035), Vector3(w - g, h - g, -0.035)], [Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD],
		[V(BX1 - x0 - w + g, 0.80), V(BX1 - x0 - g, 0.80), V(BX1 - x0 - g, h - g), V(BX1 - x0 - w + g, h - g)])
	for e: Array in [[g, 0.030], [w - 0.030, w - g]]:
		q.bx("m.sch.slatee", e[0], 0.80, -0.0345, e[1], h - g, -0.024, 0.0, "n")
	for y: float in [0.24, 1.20, 2.02]:
		q.bx("m.sch.oak", g, y - 0.06, 0.030, w - 0.02, y + 0.06, 0.050, 0.006, "n")
	q.tube("m.brassd", Kit.bend(PackedVector3Array([Vector3(w - 0.11, 0.98, 0.034), Vector3(w - 0.11, 0.98, 0.085), Vector3(w - 0.11, 1.16, 0.085), Vector3(w - 0.11, 1.16, 0.034)]), 0.03, 4), 0.010, 7)
	q.tube("m.brassd", Kit.bend(PackedVector3Array([Vector3(w - 0.10, 0.60, -0.030), Vector3(w - 0.10, 0.60, -0.075), Vector3(w - 0.10, 0.48, -0.075), Vector3(w - 0.10, 0.48, -0.030)]), 0.02, 4), 0.008, 7)
	q.sol_box(0.0, 0.0, -0.05, w, h, 0.05)
	q.pop()
	var xf := Transform3D(Basis.IDENTITY, Vector3(d["x"], 0, -2.0))
	var hinge := Transform3D(Basis.IDENTITY, Vector3(x0, 0, -1.950))
	var leaf: Node3D = z.mover(name, q, hinge, true)
	var st := {"look": 0.0, "folk": false, "held": 0.0, "open": 0.0}
	z.tick(func(dt: float) -> void:
		if _near(z, xf, w, st, dt, 1.15):
			st["held"] = 1.0
		st["held"] = maxf(0.0, float(st["held"]) - dt)
		var was: float = st["open"]
		var now := move_toward(was, 1.0 if float(st["held"]) > 0.0 else 0.0, dt * 1.35)
		if now == was:
			return
		if was == 0.0:
			(z.host as Node).call("sound", "stone", z.transform * xf.origin, 0.35)
		st["open"] = now
		var e := now * now * (3.0 - 2.0 * now)
		leaf.transform = hinge * Transform3D(Basis(Vector3.UP, -1.53 * e), Vector3.ZERO)
		for c: Node in leaf.get_children():
			if c is CollisionShape3D:
				(c as CollisionShape3D).disabled = e > 0.02)


static func _doors(_k: Kit, z: Variant) -> void:
	_gate(z, "sch.round", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(34.0, 0, -4.0)), 3.0, 3.8, 2.0, "m.beam", "m.brassd")
	_gate(z, "sch.first", Transform3D(Basis(Vector3.UP, PI), Vector3(D_L1["x"], 0, -7.2)), D_L1["w"], D_L1["h"], D_L1["rise"], "m.sch.oak", "m.brassd")
	_gate(z, "sch.evid", Transform3D(Basis(Vector3.UP, PI), Vector3(D_L2["x"], 0, -7.2)), D_L2["w"], D_L2["h"], D_L2["rise"], "m.sch.oak", "m.brassd")
	_slate_door(z, "sch.d.study", D_STUDY)
	_slate_door(z, "sch.d.slow", D_SLOW)
	_slate_door(z, "sch.d.master", D_MASTER)


# ------------------------------------------------------------------ light
const DAY := Color(1.0, 0.965, 0.90)
const TALLOW := Color(1.0, 0.76, 0.48)


static func _light(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	host.call("with_day", "p.sch.seat", "up", 0.72, 0.02)
	host.call("with_day", "p.sch.first", "up", 1.0, 0.015)
	host.call("with_day", "p.sch.mess", "up", 1.0, 0.015)
	host.call("with_day", "p.sch.study", "up", 1.0, 0.015)
	host.call("with_day", "p.sch.ten", "up", 1.0, 0.015)
	host.call("with_day", "p.sch.west", "up", 1.0, 0.02)
	host.call("with_day", "g.sch.oil", "energy", 0.0, 2.6)
	host.call("with_day", "p.sch.hood", "energy", 0.55, 1.15)
	host.call("with_day", "p.sch.shade", "energy", 0.26, 0.66)
	host.call("with_day", "p.sch.band", "energy", 0.05, 0.13)
	_suns(z)
	# (a zone may have eighteen lamps whose light goes round its walls. So of the windows, or the lanterns, of a room one is given the light of them all to throw back: `gi`)
	# Wet Feet
	for zz: float in [-6.0, -2.0]:
		k.put(_lant(k, 0.85, 0.15, 0.34), k.at(Vector3(32, 4.40 - 0.62, zz)))
		z.omni(Vector3(32, 2.45, zz), TALLOW, 1.5, 6.0, {"att": 1.2, "fog": 0.5, "shadow": true, "cube": true, "gi": 1.5 if zz < -4.0 else 0.0})
	# (what falls into the way through from the Round's own wells and lamps: a zone is lit by its own only)
	z.lit(z.spot(Vector3(37.7, 3.3, -3.4), Vector3(34.0, 1.2, -4.0), DAY, 2.4, 6.0, 40.0, {"att": 0.8, "edge": 0.8, "spec": 0.3, "fog": 0.0, "shadow": true, "nogi": true, "name": "FromRound"}), "day", OUT)
	z.lit(z.spot(Vector3(37.6, 3.1, -4.3), Vector3(34.0, 1.3, -4.0), TALLOW, 2.0, 6.0, 42.0, {"att": 0.8, "edge": 0.8, "spec": 0.3, "fog": 0.0, "shadow": true, "nogi": true, "name": "FromRoundLate"}), "night", 0.4)
	z.omni(Vector3(35.2, 1.2, -4.0), Color(1.0, 0.90, 0.76), 0.24, 2.7, {"att": 1.0, "fog": 0.0, "spec": 0.0, "nogi": true, "name": "FromRoundFill"})
	# the Long Board: light comes over the shoulders of whoever sits in the windows
	for x: float in SEATS:
		z.lit(z.area(Vector3(x, 1.35, -6.42), Vector3(0, -0.10, 1), 1.9, 1.3, DAY, 2.6, 5.6, {"att": 0.80, "fog": 0.5, "spec": 0.2, "gi": 2.0 if x == 19.6 or x == -2.4 else 0.0}), "day", OUT)      # (no shadow: behind the light is the paper, and one that throws shadows gives a room nothing back from there)
	for x: float in TROUGHS:
		k.put(P.sconce(k, "g.sch.oil"), k.at(Vector3(x, 1.92, -5.80)))
		z.lit(z.omni(Vector3(x, 2.10, -5.50), TALLOW, 1.25, 5.4, {"att": 1.15, "fog": 0.5, "shadow": true, "gi": 0.0}), "night", 0.0)
	_runner(k, z)
	# slow water
	host.call("with_day", "x.sch.blade", "up", 1.0, 0.42)
	host.call("with_day", "x.sch.moon", "up", 1.0, 0.45)
	host.call("with_day", "x.sch.drop", "up", 1.0, 0.55)
	host.call("with_day", "p.sch.slot", "energy", 3.4, 1.5)
	z.spot(Vector3(C.x, 5.62, 14.70), Vector3(C.x, 5.10, C.y), DAY, 16.0, 8.4, 4.8, {"att": 0.4, "edge": 0.7, "shadow": true, "nogi": true, "fog": 0.0, "spec": 0.6})
	z.lit(z.area(Vector3(C.x, 4.0, S0.y + 0.10), Vector3(0, -0.02, 1), 2.6, 2.4, DAY, 1.50, 19.0, {"att": 0.80, "fog": 0.0, "spec": 0.10, "gi": 0.0, "shadow": true, "nbias": 3.2, "bias": 0.09}), "day", 0.42)      # (it grazes the whole vault: with the house's bias the plaster had a weave)
	z.lit(z.area(Vector3(C.x, 2.9, S0.y + 4.0), Vector3(0, 0.02, -1), 8.0, 2.6, DAY, 0.055, 5.3, {"att": 0.6, "fog": 0.0, "spec": 0.0, "nogi": true, "shadow": false}), "day", 0.42)      # (what the vault gives back to the wall one came in by)
	z.lit(z.omni(Vector3(C.x, 4.86, C.y), DAY, 0.30, 4.6, {"att": 1.0, "fog": 0.0, "spec": 0.0, "nogi": true}), "day", 0.42)
	z.lit(z.area(Vector3(C.x, 0.95, C.y), Vector3.UP, 8.0, 8.0, DAY, 0.010, 7.5, {"att": 0.6, "fog": 0.0, "spec": 0.0, "nogi": true, "name": "BackSlow"}), "night", 0.0)      # (and by night the floor and the steps give some back to the vault: behind the point it was as black as a hole)
	_blade(k)
	# First Forms
	for j in 3:
		z.lit(z.area(Vector3(18.5 + 4.2 * j, 1.95, -16.72), Vector3(0, -0.22, 1), 2.4, 2.4, DAY, 1.2, 12.5, {"att": 0.85, "fog": 0.4, "spec": 0.25, "shadow": true, "gi": 2.6 if j == 1 else 0.0}), "day", OUT)
	for q: Array in [[18.5, -10.4], [26.9, -10.4], [22.7, -13.8]]:
		k.put(_lant(k, 1.35, 0.15, 0.34), k.at(Vector3(q[0], 4.86, q[1])))
		z.lit(z.omni(Vector3(q[0], 2.95, q[1]), TALLOW, 1.9, 7.5, {"att": 1.15, "fog": 0.5, "shadow": true, "cube": true, "gi": 1.2 if float(q[0]) == 22.7 else 0.0}), "night", 0.0)
	# Evidence
	z.spot(EV + Vector3(0, 2.60, 0), EV, Color(1.0, 0.86, 0.64), 9.0, 5.6, 58.0, {"att": 0.8, "edge": 0.9, "shadow": true, "fog": 1.0, "size": 0.12, "gi": 0.8})
	z.omni(EV + Vector3(0, 3.55, 0), Color(1.0, 0.80, 0.54), 0.42, 4.8, {"att": 1.2, "fog": 0.0, "shadow": false, "nogi": true})
	z.area(Vector3(EV.x, 2.95, -15.9), Vector3(0, -0.75, -1), 10.8, 0.24, Color(1.0, 0.88, 0.68), 1.6, 3.4, {"att": 1.0, "fog": 0.0, "spec": 0.0, "nogi": true})
	# the Small Hall
	for j in 5:
		z.lit(z.area(Vector3(-13.3 + 3.0 * j, 1.62, -16.72), Vector3(0, 0.05, 1), 1.2, 1.2, DAY, 1.75, 9.5, {"att": 0.95, "fog": 0.5, "spec": 0.2, "gi": 5.0 if j == 2 else 0.0, "shadow": j == 2}), "day", OUT)
	for x: float in [-13.2, -10.2, -4.5, -1.5]:
		for s: float in [-1.0, 1.0]:
			var on := x == -10.2 or x == -4.5
			z.lit(z.omni(Vector3(x, HY - 0.10 - 0.72, HZ + s * 1.9), TALLOW, 1.25, 6.4 if on else 4.7, {"att": 1.2, "fog": 0.4, "shadow": on, "gi": 1.7 if on and s * (x + 7.0) > 0.0 else 0.0}), "night", 0.30)
	z.lit(z.area(Vector3(HX, 0.95, HZ), Vector3.UP, 13.0, 4.6, TALLOW, 0.045, 5.0, {"att": 0.6, "fog": 0.0, "spec": 0.0, "nogi": true, "name": "BackMess"}), "night", 0.0)      # (what the tables give back to the hull)
	# the Study Rooms
	for x: float in [11.5, 18.5, 25.5]:
		z.lit(z.area(Vector3(x, 2.25, 15.72), Vector3(0, -0.12, -1), 2.4, 2.9, DAY, 2.2, 12.0, {"att": 0.95, "fog": 0.6, "spec": 0.25, "shadow": true, "gi": 3.0 if x == 18.5 else 0.0}), "day", OUT)
	for j in TREES.size():
		var c: Vector2 = TREES[j]
		z.lit(z.omni(Vector3(c.x, 2.92, c.y), Color(1.0, 0.78, 0.50), 2.1, 5.6, {"att": 1.1, "fog": 0.6, "shadow": j == 1 or j == 4, "gi": 0.7 if j == 1 or j == 4 else 0.0}), "night", 0.30)
		z.lit(z.area(Vector3(c.x, 1.02, c.y), Vector3.DOWN, 1.9, 1.9, Color(1.0, 0.88, 0.70), 1.1, 1.6, {"att": 0.8, "fog": 0.0, "spec": 0.1, "nogi": true}), "night", 0.45)
	# the Master of Novices
	z.lit(z.area(Vector3(-11.6, 2.05, 15.72), Vector3(0, -0.08, -1), 1.7, 2.0, DAY, 3.2, 17.0, {"att": 0.8, "fog": 0.7, "spec": 0.25, "shadow": true}), "day", OUT)
	z.omni(Vector3(-14.62, 0.62, CELLS[2]), Color(1.0, 0.60, 0.30), 0.85, 3.2, {"att": 1.2, "fog": 0.4, "shadow": false, "nogi": true})
	z.omni(Vector3(-8.35, 1.12, float(CELLS[2]) + 0.42), TALLOW, 0.8, 3.4, {"att": 1.2, "fog": 0.4, "shadow": false, "nogi": true})
	z.lit(z.omni(Vector3(-11.6, 1.02, 13.00), TALLOW, 1.15, 5.5, {"att": 1.15, "fog": 0.5, "shadow": true, "gi": 0.0}), "night", 0.0)
	z.lit(z.omni(Vector3(-11.6, 1.02, 13.00), TALLOW, 0.15, 6.5, {"att": 1.0, "fog": 0.0, "spec": 0.0, "nogi": true, "name": "BackMaster"}), "night", 0.0)      # (and what the walls give back into the shadows of the two chairs)
	k.put(_lant(k, 0.62, 0.14, 0.32), k.at(Vector3(-11.6, 3.83, 2.56)))
	z.lit(z.omni(Vector3(-11.6, 2.40, 2.56), TALLOW, 1.45, 14.0, {"att": 1.3, "fog": 0.5, "shadow": true, "cube": true, "gi": 1.2, "nbias": 2.6, "bias": 0.08}), "night", 0.55)      # (it reaches the other end: the arches that look this way were black)
	# the Hall of Forms
	for j in 6:
		z.lit(z.area(Vector3(-29.55, 3.35, F0.y + BAY * (j + 0.5)), Vector3(1, -0.16, 0), 2.7, 5.2, Color(1.0, 0.95, 0.85), 1.05, 17.0, {"att": 0.85, "fog": 0.7, "spec": 0.35, "shadow": j % 3 == 1, "gi": 2.6 if j % 3 == 1 else 0.0}), "day", OUT)
	for zz: float in [-14.2, -3.25, 2.25, 13.2]:
		var y := RIDGE - 0.50
		k.put(_lant(k, 1.75, 0.20, 0.48), k.at(Vector3(FX, y, zz)))
		z.lit(z.omni(Vector3(FX, y - 2.62, zz), TALLOW, 2.4, 10.5, {"att": 1.1, "fog": 0.6, "shadow": true, "cube": true, "gi": 3.0 if zz == -3.25 else 0.0}), "night", 0.0)
	# one box round it all: a face of the kit goes through the whole house, and the engine gives it the light of two boxes at the most
	z.bounce(Vector3(2.0, 3.8, -0.5), Vector3(65.8, 9.2, 34.9), {"energy": 1.30, "prop": 0.60, "sub": VoxelGI.SUBDIV_256, "without": ["m.brass", "m.brassd", "m.brassl", "x.sch.blade", "x.sch.moon", "m.rope", "c.rug", "p.oil", "m.iron", "p.sch.hood"]})
	Rd.thin(z, ["lant_"], ["sch_umb_"])
	Rd.fine(z, 0.45)
	z.probe(Vector3(6.5, 2.0, -4.0), Vector3(45.0, 4.8, 4.2), {"far": 46.0})
	z.probe(Vector3(32.0, 2.0, -4.0), Vector3(4.0, 4.6, 8.0), {"far": 12.0})
	z.probe(Vector3(22.7, 2.2, -12.1), Vector3(12.6, 5.2, 9.8), {"far": 18.0})
	z.probe(Vector3(8.9, 2.2, -12.1), Vector3(12.6, 5.2, 9.8), {"far": 18.0, "off": Vector3(0, -0.4, 2.2)})
	z.probe(Vector3(-7.3, 2.2, -12.1), Vector3(17.4, 5.2, 9.8), {"far": 22.0})
	z.probe(Vector3(18.5, 2.2, 7.6), Vector3(21.0, 5.2, 16.8), {"far": 26.0, "off": Vector3(0, -0.6, 0)})
	z.probe(Vector3(0.4, 3.4, 7.6), Vector3(12.8, 7.6, 16.8), {"far": 22.0, "off": Vector3(0, -2.5, 1.0)})
	z.probe(Vector3(-11.6, 1.8, 7.6), Vector3(8.8, 4.0, 16.8), {"far": 20.0})
	z.probe(Vector3(FX, 3.6, -0.5), Vector3(12.8, 7.8, 33.0), {"far": 40.0, "off": Vector3(1.2, -1.2, 1.4)})


## where the sun's light comes to on each window's paper. [stuff, which way it looks out, which way is right as one sees it from inside, how deep the wall is before the paper]
static func _suns(z: Variant) -> void:
	var host: Node = z.host
	var mats: RefCounted = z.mats
	var rows: Array = [[mats.call("mat", "p.sch.first"), Vector3.FORWARD, Vector3.RIGHT, 0.42], [mats.call("mat", "p.sch.mess"), Vector3.FORWARD, Vector3.RIGHT, 0.42], [mats.call("mat", "p.sch.west"), Vector3.LEFT, Vector3.BACK, 0.55]]
	var st := {"t": 0.0}
	z.tick(func(dt: float) -> void:
		st["t"] = float(st["t"]) - dt
		if float(st["t"]) > 0.0:
			return
		st["t"] = 0.7
		var d: Vector3 = host.get("sun_dir")
		var e: float = host.get("sun_k")
		var c: Color = host.get("sun_col")
		for q: Array in rows:
			var n := d.dot(q[1])
			var m := q[0] as ShaderMaterial
			if n < 0.03 or e < 0.002:
				m.set_shader_parameter("sun", Vector3.ZERO)
				continue
			m.set_shader_parameter("sun", Vector3(d.dot(q[2]) / n * float(q[3]), d.y / n * float(q[3]), e * smoothstep(0.03, 0.55, n)))
			m.set_shader_parameter("hot", Vector3(c.r, c.g, c.b)))


## the lamp that goes with the argument: it hangs from a rail over the slate, and is pushed on when somebody has finished
static func _runner(k: Kit, z: Variant) -> void:
	for q: Array in [[BX0 + 0.02, BX1 - 0.02]]:
		k.tube("m.brassd", PackedVector3Array([Vector3(q[0], 2.775, -2.20), Vector3(q[1], 2.775, -2.20)]), 0.011, 8)
	for j in 23:
		var x := BX0 + 0.75 + 1.98 * j
		k.tube("m.brassd", PackedVector3Array([Vector3(x, 2.775, -2.20), Vector3(x, 2.775, -2.10), Vector3(x, 2.735, -2.0)]), 0.006, 6)
	var x := BX1 - NOW + 0.42
	k.push(k.at(Vector3(x, 0, 0)))
	k.lathe_z("m.brass", Vector3(0, 2.775, -2.222), 0.026, 0.044, 14, true)
	k.tube("m.brass", Kit.bend(PackedVector3Array([Vector3(0, 2.775, -2.215), Vector3(0, 2.68, -2.215), Vector3(0, 2.68, -2.62)]), 0.06, 5), 0.008, 7, true)
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.52), Vector3(0, 2.66, -2.62)))
	k.lathe("m.brass", PackedVector2Array([V(0.105, -0.085), V(0.098, -0.060), V(0.060, -0.015), V(0.020, 0.010), V(0.0, 0.012)]), 22)
	k.lathe("g.wax", PackedVector2Array([V(0.0, -0.084), V(0.030, -0.080), V(0.034, -0.055), V(0.0, -0.030)]), 14)
	k.lathe("m.brass", PackedVector2Array([V(0.0, 0.008), V(0.050, -0.026), V(0.092, -0.070), V(0.1045, -0.0855)]), 22)
	k.pop()
	k.pop()
	z.spot(Vector3(x, 2.52, -2.72), Vector3(x + 0.15, 1.72, -2.03), Color(1.0, 0.86, 0.62), 5.5, 3.2, 48.0, {"att": 0.9, "edge": 0.8, "shadow": false, "fog": 0.3, "spec": 0.2, "gi": 0.0})


## what one sees of it in the air, and what it does on the wall over the door
static func _blade(k: Kit) -> void:
	var n := 52
	var slope := FALLS
	var ya := float(SLOT["y"])
	var yb := ya + float(SLOT["h"])
	var za := _slit(ya) - 0.012
	var zb := _slit(yb)
	var z1 := S0.y + 0.02
	var was: Array = []
	for j in n + 1:
		var f := float(j) / n
		var zz := lerpf(za, z1, f)
		var lo := ya - slope * (za - zz)
		var hi := minf(yb - slope * (zb - zz), hang(C.x, zz) - 0.012) if zz > C.y else 5.02 - slope * (C.y - zz)
		hi = maxf(hi, lo)
		if not was.is_empty():
			M.q4(k, "x.sch.blade", [Vector3(C.x, was[1], was[0]), Vector3(C.x, lo, zz), Vector3(C.x, hi, zz), Vector3(C.x, was[2], was[0])], [Vector3.RIGHT, Vector3.RIGHT, Vector3.RIGHT, Vector3.RIGHT], [V(float(j - 1) / n, 0), V(f, 0), V(f, 1), V(float(j - 1) / n, 1)])
		was = [zz, lo, hi]
	var cy := LIP - slope * (C.y - S0.y)
	var r := 1.95
	var u := WALL - cy
	M.q4(k, "x.sch.moon", [Vector3(C.x - r, cy - 1.62, S0.y + 0.006), Vector3(C.x + r, cy - 1.62, S0.y + 0.006), Vector3(C.x + r, cy + u, S0.y + 0.006), Vector3(C.x - r, cy + u, S0.y + 0.006)], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK], [V(-r, -1.62), V(r, -1.62), V(r, u), V(-r, u)])

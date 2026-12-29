extends RefCounted
## THE HALL OF TESTIMONY (PLAN.md section 5; ZONES.md, `testimony`): seen, said, inferred. A dark room hung with felt, three pools of light in it, and one worn stone to stand on.
##   THREE THROATS. The ceiling is one vault of smoked brick. Over each desk it comes down, narrows, and opens again as a bell, so that what is said there goes up and does not come
##   back. Its courses go round them as rings go out from where something has dropped (ls_testimony_vault). There was a fourth: one can see where.
##   THE DISTANCES from the stone are three metres, six and ten. The next would be fifteen, and is, under a cloth.
##   SEEN is an open desk under clear glass. SAID sits under a paper lantern. INFERRED sits inside one, and of that clerk one sees a hand (ls_testimony_hand).
##   THE BENCH: a long low barrel, eleven metres of one plank, and a window on to a wall. THE SECRETARY: a ceiling that rises toward the letters, and daylight that comes down on them.
## Axes: x east, z south, y up from the floor. Whoever testifies looks north.

const Rd := preload("res://longsong/ls_z_readers.gd")      # (how it keeps its light by night)
const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const LsMats := preload("res://longsong/ls_mats.gd")

const X := 14.0
const ZN := -7.0
const ZS := 9.0
const SPR := 3.55                      # where the vault leaves the walls, and its crown
const CROWN := 7.65
const STONE := Vector2(0.0, 6.5)
const DESK := [Vector2(-1.15, 3.72), Vector2(1.90, 0.82), Vector2(-0.50, -3.48)]      # seen, said, inferred
const WISHED := Vector2(8.86, -5.60)
const WY := 4.05                       # a throat: how high, how wide (half); how fast it opens above it and below (ls_testimony_vault has the same)
const WR := 0.60
const SB := 0.15
const SC := 0.3413
const MY := 2.50                       # the mouth of the bell
const MR := 1.42
const TURN := 0.675                    # which way the third clerk looks: so that the hand's shadow falls toward the stone
const DRUM := 1.25                     # and the screen round that desk
const WAIT := {"s": 4.0, "w": 1.8, "h": 2.28, "rise": 0.95, "n": 24}
const HAL := {"s": 1.6, "w": 2.6, "h": 3.3, "rise": 1.75}
const SEC := {"s": 8.0, "w": 1.2, "h": 2.4, "rise": 0.0, "head": "flat"}
# the Secretary's
const EX := 30.0
const SLOT := 28.70                    # the ceiling ends here; the daylight comes down between this and the wall
const SKY := 8.40

const NOTES := [
	{"kind": "look", "id": "pebble", "name": "Something to hold", "say": "Take it in one's hand", "sub": "A stone from a river", "p": Vector3(0.62, 1.40, 6.30), "reach": 2.0, "toward": Vector3(0.80, 1.03, 6.02), "box": [0.70, 1.0, 5.94, 0.90, 1.05, 6.10],
		"title": "A pebble", "text": "It is hollow on one side, where a thumb goes. It is warm. Somebody has been holding it since the Opening."},
	{"kind": "look", "id": "first", "name": "The first desk", "say": "Look at the sheet", "sub": "Under clear glass", "p": Vector3(-0.92, 1.45, 4.30), "reach": 2.2, "toward": Vector3(-1.19, 0.78, 3.62), "box": [-1.32, 0.765, 3.44, -1.04, 0.80, 3.78], "till": "answered",
		"title": "Today's sheet", "text": "It is ruled, and dated. There is a line on it already: one person, by the west door, who has not said anything."},
	{"kind": "read", "id": "seen", "name": "The first sheet", "say": "Read what was seen", "sub": "The ink is wet", "p": Vector3(-0.92, 1.45, 4.30), "reach": 2.2, "toward": Vector3(-1.07, 0.78, 3.90), "box": [-1.21, 0.768, 3.72, -0.93, 0.79, 4.08], "after": "answered",
		"title": "Seen", "text": "One person. Worn shoes.\n\nBy the north gate, for some time. The dust before the door was trodden flat, and there was no dust on the knocker.\n\nIn here: took up the pebble; put it down; took it up. Stood with the weight on the left foot."},
	{"kind": "read", "id": "said", "name": "The second sheet", "say": "Read what was said", "sub": "The ink is wet", "p": Vector3(1.72, 1.45, 1.42), "reach": 2.2, "toward": Vector3(1.84, 0.78, 1.02), "box": [1.70, 0.768, 0.84, 1.98, 0.79, 1.20], "after": "answered",
		"title": "Said", "text": "To the porter: that they had come to remember, and that the road was long. That the road was long was said twice.\n\nAsked by the porter what it was, they said they would know it.\n\nTo us the same, in another order. The road was left out."},
	{"kind": "look", "id": "wished", "name": "A table under a cloth", "say": "Read the card", "sub": "It is pinned to the cloth", "p": Vector3(8.28, 1.40, -4.84), "reach": 2.2, "toward": Vector3(8.58, 0.60, -5.23), "box": [8.05, 0.0, -6.2, 9.65, 1.0, -4.95],
		"title": "Wished", "text": "The card says: WISHED. Given up after the first century. There was no end to it."},
	{"kind": "read", "id": "depositions", "name": "What has been testified", "say": "Read the depositions", "sub": "This year's", "p": Vector3(-12.15, 1.50, 3.40), "reach": 2.0, "toward": Vector3(-12.45, 1.08, 3.40), "box": [-12.75, 0.95, 3.05, -12.10, 1.30, 3.75], "book": "tes.depositions"},
	{"kind": "look", "id": "years", "name": "A row of books", "say": "Look along the row", "sub": "A volume to a year", "p": Vector3(-12.72, 1.50, 4.72), "reach": 2.0, "toward": Vector3(-13.60, 1.18, 4.52), "box": [-13.64, 1.03, 4.36, -13.55, 1.34, 4.68],
		"title": "What has been said before", "text": "Each is as thick as what was said in it. One sees from the door which years were bad.\n\nThe two hundred and third is two boards with nothing between them. It has been dusted like the others."},
	{"kind": "read", "id": "questions", "name": "A card by the curtain", "say": "Read the card", "sub": "It has been lettered with a ruler", "p": Vector3(-11.42, 1.55, -9.55), "reach": 1.9, "toward": Vector3(-11.42, 1.56, -9.02), "box": [-11.56, 1.45, -9.04, -11.28, 1.67, -8.99],
		"title": "To whoever is waiting", "text": "Testimonies are numbered. So are those who give them, and the days they have waited.\n\nQuestions may be asked by anybody.\n\nThere are four things in this house that nobody counts. This is one."},
	{"kind": "look", "id": "window", "name": "A window", "say": "Look out", "sub": "The glass is clean", "p": Vector3(-4.50, 1.55, -12.30), "reach": 2.2, "toward": Vector3(-3.40, 1.90, -12.30), "box": [-4.05, 0.92, -13.16, -3.44, 3.17, -11.44],
		"title": "The window", "text": "It looks on to a wall. It used to look on to a court. Whoever had waited here testified about the court."},
	{"kind": "look", "id": "nineteen", "name": "Nineteen pigeonholes", "say": "Look along them", "sub": "One to a house", "p": Vector3(28.90, 1.62, 0.0), "reach": 2.4, "toward": Vector3(30.15, 1.50, 0.0), "box": [29.90, 0.50, -5.40, 30.42, 2.76, 5.40],
		"title": "The nineteen houses", "text": "Eighteen have letters in them, some a great many. The one in the middle has been dusted. The flower in it is this morning's. There was one yesterday."},
	{"kind": "look", "id": "chairs", "name": "Two chairs", "say": "Look at the two chairs", "sub": "For whoever has come about something", "p": Vector3(23.0, 1.35, 0.0), "reach": 2.2, "toward": Vector3(23.75, 0.55, 0.70), "box": [23.28, -0.02, -1.18, 24.18, 1.16, 1.18],
		"title": "Two chairs", "text": "One is a hand lower than the other. Nobody is told which to take, and it is written down."},
	{"kind": "read", "id": "letters", "name": "The letter book", "say": "Read the letter book", "sub": "Copies of what has been sent", "p": Vector3(21.2, 1.45, 4.45), "reach": 2.0, "toward": Vector3(21.2, 0.78, 4.93), "box": [20.95, 0.755, 4.74, 21.45, 0.84, 5.12], "book": "tes.letters"},
]
const LIES := [
	["pen", 20.02, 0.7602, 4.86, 63.0, "It has just been cut", 1],
	["seal", 25.30, 0.7602, -0.42, 23.0, "The Secretary's second best", 1],
]
const HOLDS := [
	{"is": "casket", "id": "tes.seals", "p": Vector3(19.55, 0.7605, 5.16), "yaw": 180.0, "w": 0.34, "d": 0.22, "h": 0.112, "name": "A box of seals", "sub": "One for each house", "says": "Eighteen of them are worn nearly flat. One is as sharp as on the day it was cut.",
		"in": [{"name": "Under the lid", "sub": "The wax is new", "with": [["seal", 3], ["card", 2]]}]},
]
const HINTS := {
	"Testify": {"kind": "use", "id": "testify", "name": "The witness's stone", "sub": "Two hollows. The left is the deeper"},
}


static func R(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func to_stone(c: Vector2) -> float:
	return atan2(STONE.x - c.x, STONE.y - c.y)


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	# (what wood, brick and cloth give back is a little greyer than they are: the lamps are amber enough)
	# the couriers' way: in at the door and to the desk, or to the letters' table, or to the cords. And his own, from his chair along the holes
	Rd.walked(m, "f.wood", "f.tes.wood", Rd.ways([
			[[15.0, 1.0, 0.60], [17.6, 0.9, 0.60], [20.6, 0.5, 0.60], [22.6, 0.1, 0.80]], [[17.8, 0.9, 0.45], [19.0, 2.8, 0.45], [20.3, 4.0, 0.55], [21.4, 4.1, 0.45]],
			[[20.8, 0.3, 0.40], [21.6, -3.2, 0.45], [21.4, -6.3, 0.50]], [[18.0, -6.3, 0.38], [26.4, -6.3, 0.38]], [[26.9, -0.6, 0.40], [28.9, -1.8, 0.48], [28.9, 2.2, 0.48]]], 0.95, Vector2(1.75, 0.04)), {"gi": Color(0.082, 0.082, 0.080)})
	# and in the room where one waits: past the bench, and to the window
	LsMats.variant(m, "f.flag", "f.tes.flag", Rd.ways([
			[[-17.4, -14.0, 0.80], [-14.6, -12.9, 0.70], [-11.2, -11.2, 0.70], [-10.0, -8.4, 0.75]], [[-15.4, -14.50, 0.34], [-5.0, -14.50, 0.34]],
			[[-10.6, -11.9, 0.45], [-7.0, -12.5, 0.50], [-5.0, -12.3, 0.60]]], 0.85, Vector2(1.55, -0.22)))
	LsMats.variant(m, "c.maro", "c.tes.seat", {"gi": Color(0.054, 0.051, 0.049)})
	LsMats.variant(m, "m.bricks", "m.tes.brick", {"sat": 0.30, "tint": "a89684", "gi": Color(0.085, 0.074, 0.065)})
	m.call("add", "m.tes.oak", {"gi": Color(0.064, 0.062, 0.060), "lib": "wood.plank.smoked", "tile": 1.7, "tint": "dccab6", "gain": 0.85, "sat": 0.55, "nscale": 0.26, "macro_k": 0.35, "rough_mul": 0.7})
	m.call("add", "c.tes.felt", {"both": true, "lib": "cloth.felt", "tile": 0.9, "tint": "8f8b84", "gain": 0.95, "sat": 0.15, "nscale": 0.8, "rough_add": 0.2, "spec": 0.06, "macro_k": 0.45})
	m.call("add", "c.tes.vol", {"lib": "cloth.canvas", "tile": 0.5, "tint": "a89c88", "gain": 1.15, "sat": 0.32, "nscale": 0.5, "rough_add": 0.15, "spec": 0.14, "macro_k": 0.6})
	m.call("add", "c.tes.pale", {"both": true, "lib": "cloth.cotton.muslin", "tile": 0.7, "tint": "cfc8ba", "gain": 0.80, "sat": 0.3, "nscale": 0.8, "rough_add": 0.2, "spec": 0.08, "macro_k": 0.6})
	# where eight hundred years of people have crossed it: from the door round to the stone, and back
	var w := PackedVector4Array()
	for line: Array in [[[-10.0, -7.0, 0.9], [-9.4, -3.0, 0.8], [-7.6, 1.8, 0.8], [-4.4, 5.2, 0.8], [0.0, 6.6, 0.9]], [[-9.6, -5.0, 0.6], [-6.8, -4.3, 0.6], [2.0, -4.35, 0.5], [5.6, -4.3, 0.5]], [[0.6, 6.6, 0.6], [6.0, 5.0, 0.6], [14.0, 1.0, 0.7]]]:
		for j in line.size():
			w.append(Vector4(line[j][0], line[j][1], 1.0 if j == line.size() - 1 else 0.0, line[j][2]))
	var n := w.size()
	w.resize(36)
	LsMats.variant(m, "f.shell", "f.tes", {"lib": "cloth.felt.boiled", "tile": 1.5, "tint": "8b877f", "gain": 0.75, "sat": 0.15, "nscale": 0.7, "rough_mul": 1.0, "rough_add": 0.15, "macro_k": 0.4, "slab": Vector2(1.75, 5.4), "vary": 0.16, "joint": 0.011, "joint_metal": 0.0, "joint_col": Vector3(0.060, 0.056, 0.052), "worn": w, "worn_n": n, "worn_k": 0.75, "worn_to": Vector2(1.45, -0.05), "worn_rag": 1.0})
	m.call("add", "c.tes.petal", {"both": true, "lib": "cloth.cotton.muslin", "tile": 0.3, "tint": "f4f0e6", "gain": 1.25, "sat": 0.2, "nscale": 0.3, "spec": 0.1})
	LsMats.variant(m, "m.lime", "m.tes.lime", {"gain": 0.95})
	LsMats.variant(m, "m.redd", "m.tes.wash", {"gain": 0.40, "sat": 0.62, "nscale": 0.35, "gi": Color(0.060, 0.034, 0.030)})
	m.call("add", "m.tes.peb", {"lib": "stone.basalt.polished", "tile": 0.35, "tint": "b9c0b4", "gain": 2.6, "sat": 0.5, "rough_mul": 0.8, "rough_add": 0.10, "macro_k": 0.8})
	LsMats.variant(m, "m.limeg", "m.tes.grey", {"gain": 0.80})
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_testimony_vault.gdshader")
	for q: Array in [["alb", "albedo"], ["nrm", "normal"]]:
		s.set_shader_parameter(q[0], m.call("tex", "brick.dark", q[1]))
	s.set_shader_parameter("mean_l", (m.call("avg", "brick.dark") as Color).get_luminance())
	s.set_shader_parameter("site", PackedVector2Array([DESK[0], DESK[1], DESK[2], WISHED]))
	m.call("add", "m.tes.vault", {"mat": s, "gi": Color(0.17, 0.125, 0.10)})
	var h := ShaderMaterial.new()
	h.shader = load("res://longsong/shaders/ls_testimony_hand.gdshader")
	h.set_shader_parameter("alb", m.call("tex", "paper.parchment", "albedo"))
	h.set_shader_parameter("mean_l", (m.call("avg", "paper.parchment") as Color).get_luminance())
	m.call("add", "p.tes.hand", {"mat": h, "cast": false, "lit": 1.0, "gi": Color(0.5, 0.42, 0.32), "emit": Color(1.0, 0.62, 0.30), "e": 0.30})


static func places() -> Array:
	var bench: Array = []
	for j in 12:
		bench.append([bench_x(j), 0.0, -15.27, 180.0])
	var watch: Array = []
	for c: Vector2 in [Vector2(-4.60, -6.42), Vector2(-4.60, -5.32), Vector2(3.60, -6.42), Vector2(3.60, -5.32)]:
		for j in 6:
			watch.append([c.x - 1.45 + 0.58 * j, 0.0, c.y, 180.0])
	var clerks: Array = []
	for i in 3:
		var yaw := TURN if i == 2 else to_stone(DESK[i])
		var d := Vector2(sin(yaw), cos(yaw)) * (-0.62 if i == 2 else -0.72)
		clerks.append([DESK[i].x + d.x, 0.0, DESK[i].y + d.y, fposmod(180.0 - rad_to_deg(yaw), 360.0)])
	return [
		{"id": "bench", "room": "tes.wait", "name": "the bench", "acts": ["AUDIENCE"], "pose": "sit", "h": 0.44, "at": bench},
		{"id": "watch", "room": "tes.hall", "name": "a bench behind the desks", "acts": ["WATCH"], "pose": "sit", "h": 0.455, "at": watch},
		{"id": "clerks", "room": "tes.hall", "name": "a clerk's desk", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.45, "at": [clerks[0], clerks[1]]},
		{"id": "third", "room": "tes.hall", "name": "the third desk", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.64, "at": [clerks[2]]},
		{"id": "stone", "room": "tes.hall", "name": "the witness's stone", "acts": ["TALK"], "pose": "stand", "h": 0.0, "at": [[STONE.x, 0.0, STONE.y, 0.0]]},
		{"id": "secretary", "room": "tes.secretary", "name": "the Secretary's desk", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.485, "at": [[26.55, 0.0, 0.0, 270.0]]},
		{"id": "letters", "room": "tes.secretary", "name": "the letters' table", "acts": ["WORK"], "work": "clerk", "pose": "sit", "h": 0.45, "at": [[20.0, 0.0, 5.85, 0.0], [21.5, 0.0, 5.85, 0.0]]},
	]


static func bench_x(j: int) -> float:
	return -15.35 + 11.0 * (j + 0.5) / 12.0


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(-16.2, 0.1, -14.0), 270.0])
	(m.call("mat", "m.tes.vault") as ShaderMaterial).set_shader_parameter("org", z.transform.origin)
	(m.call("mat", "p.tes.hand") as ShaderMaterial).set_shader_parameter("org", z.transform.origin + Vector3(DESK[2].x, 0, DESK[2].y))
	(m.call("mat", "p.tes.hand") as ShaderMaterial).set_shader_parameter("turn", TURN)
	_hall(k)
	_vault(k)
	_bells(k)
	_drapes(k)
	_stone(k)
	_seen(k, m)
	_said(k, m)
	_inferred(k, m, z)
	_wished(k, m)
	_watchers(k)
	_years(k)
	_bench(k, z)
	_secretary(k, m, z)
	_doors(k, z)
	_light(k, m, z)


# ------------------------------------------------------------------ the vault
static func smin(a: float, b: float, k: float) -> float:
	var h := maxf(k - absf(a - b), 0.0) / k
	return minf(a, b) - h * h * k * 0.25


static func vault(x: float, z: float) -> float:
	var q := (z - 1.0) / 8.0
	var y := SPR + (CROWN - SPR) * (1.0 - q * q)
	for c: Vector2 in DESK:
		y = smin(y, WY + sqrt(maxf(0.0, (Vector2(x, z).distance_to(c) - WR) / SB)), 1.1)
	return y


static func _down(x: float, z: float) -> Vector3:
	var e := 0.012
	return Vector3((vault(x + e, z) - vault(x - e, z)) / (2.0 * e), -1.0, (vault(x, z + e) - vault(x, z - e)) / (2.0 * e)).normalized()


## each throat has as much of the ceiling as is nearer to it than to the next; its piece is drawn on rays, and those to the line between two are the same from either side of it
static func _vault(k: Kit) -> void:
	var sites := [DESK[0], DESK[1], DESK[2], WISHED]
	for i in 4:
		var c: Vector2 = sites[i]
		var poly: Array = [Vector2(-X, ZN), Vector2(X, ZN), Vector2(X, ZS), Vector2(-X, ZS)]
		for j in 4:
			if j == i:
				continue
			var mid: Vector2 = (c + (sites[j] as Vector2)) * 0.5
			var n: Vector2 = ((sites[j] as Vector2) - c).normalized()
			var next: Array = []
			for q in poly.size():
				var a: Vector2 = poly[q]
				var b: Vector2 = poly[(q + 1) % poly.size()]
				var da := (a - mid).dot(n)
				var db := (b - mid).dot(n)
				if da <= 0.0:
					next.append(a)
				if da * db < 0.0:
					next.append(a.lerp(b, da / (da - db)))
			poly = next
		var ends: Array = []
		for q in poly.size():
			var a: Vector2 = poly[q]
			var b: Vector2 = poly[(q + 1) % poly.size()]
			var t := (b - a).normalized()
			var foot := a + t * (c - a).dot(t)
			var h := foot.distance_to(c)
			var n := (foot - c) / maxf(h, 1e-5)
			var f0 := atan2((a - foot).dot(t), h)
			var f1 := atan2((b - foot).dot(t), h)
			ends.append(a)
			var step := deg_to_rad(4.0)
			var j := ceili(f0 / step + 0.05)
			while j * step < f1 - 0.2 * step:
				ends.append(foot + t * h * tan(j * step))
				j += 1
			n = n
		var rows := 20
		var pts: Array = []
		var nrm: Array = []
		for e: Vector2 in ends:
			var p1 := e.snapped(Vector2(1e-4, 1e-4))
			var d := (p1 - c).normalized()
			var l := p1.distance_to(c)
			var row := PackedVector3Array()
			var rn := PackedVector3Array()
			for j in rows + 1:
				var f := float(j) / rows
				var p := c + d * (WR + (l - WR) * f * f) if j < rows else p1
				row.append(Vector3(p.x, vault(p.x, p.y), p.y))
				rn.append(_down(p.x, p.y) if i == 3 or j > 0 else Vector3(d.x, -0.02, d.y).normalized())
			pts.append(row)
			nrm.append(rn)
		for a in pts.size():
			var b := (a + 1) % pts.size()
			for j in rows:
				var p := [pts[a][j], pts[b][j], pts[b][j + 1], pts[a][j + 1]]
				M.q4(k, "m.tes.vault", p, [nrm[a][j], nrm[b][j], nrm[b][j + 1], nrm[a][j + 1]], [V(p[0].x, p[0].z), V(p[1].x, p[1].z), V(p[2].x, p[2].z), V(p[3].x, p[3].z)])
			if i == 3:      # (the one that was bricked up)
				var o := Vector3(c.x, vault(c.x, c.y) + 0.012, c.y)
				var up := Vector3(0, 0.012, 0)
				k.quad("m.tes.vault", o, pts[a][0] + up, pts[b][0] + up, o, _down(c.x, c.y))
				var ra := Vector3(c.x - pts[a][0].x, 0, c.y - pts[a][0].z).normalized()      # (and the step round it: it was open, and the sky stood in it)
				var rb := Vector3(c.x - pts[b][0].x, 0, c.y - pts[b][0].z).normalized()
				M.q4(k, "m.tes.vault", [pts[a][0], pts[b][0], pts[b][0] + up, pts[a][0] + up], [ra, rb, rb, ra], [V(pts[a][0].x, 0.0), V(pts[b][0].x, 0.0), V(pts[b][0].x, 0.012), V(pts[a][0].x, 0.012)])


static func _bells(k: Kit) -> void:
	for i in 3:
		var c: Vector2 = DESK[i]
		var prof := PackedVector2Array()
		var inner := PackedVector2Array()
		for j in 19:
			var y := lerpf(MY, WY, j / 18.0)
			prof.append(V(WR + SC * (WY - y) * (WY - y), y))
			inner.append(V(WR - 0.075 + SC * (WY - y) * (WY - y), y))
		k.lathe_at("m.tes.vault", c, prof, 72)
		for j in range(1, 9):
			var y := WY + 2.6 * j / 8.0
			inner.append(V(WR - 0.075 + SB * (y - WY) * (y - WY) * 0.5, y))
		k.push(k.at(Vector3(c.x, 0, c.y)))
		k.lathe("m.tes.lime", inner, 56, 0.0, TAU, true)
		k.face("m.black", P.circle(1.3, WY + 2.55, 24), Vector3.DOWN)
		k.lathe("m.iron", PackedVector2Array([V(MR - 0.085, MY - 0.022), V(MR + 0.020, MY - 0.022), V(MR + 0.020, MY + 0.050), V(MR - 0.085, MY + 0.050), V(MR - 0.085, MY - 0.022)]), 72)
		for j in 4:      # (what carries it: four rods, up through the vault)
			var a := PI * 0.25 + PI * 0.5 * j
			var p := Vector2(sin(a), cos(a)) * (MR + 0.034)
			k.tube("m.iron", PackedVector3Array([Vector3(p.x, MY - 0.03, p.y), Vector3(p.x, vault(c.x + p.x, c.y + p.y) + 0.05, p.y)]), 0.0085, 7)
			k.ball("m.iron", Vector3(p.x, MY - 0.035, p.y), 0.020, 8)
		k.pop()
	# and the ring that is left of the fourth
	var w := WISHED
	var n := _down(w.x, w.y)
	var ring := PackedVector3Array()
	for j in 49:
		var a := TAU * j / 48.0
		var q := w + Vector2(sin(a), cos(a)) * (WR + 0.02)
		ring.append(Vector3(q.x, vault(q.x, q.y) - 0.010, q.y))
	k.tube("m.iron", ring, 0.022, 7)
	n = n


# ------------------------------------------------------------------ floor and walls
## The flat end of a barrel, a little larger than the barrel's own line. The two are drawn with different numbers of points: where they only met, a thread of light showed between them
static func _end(k: Kit, key: String, c: Vector2, across: Vector2, toward: Vector2, w: float, y0: float, h: float, ops: Array, o: Dictionary) -> void:
	var more: Array = []
	for op: Dictionary in ops:
		var q := op.duplicate()
		q["s"] = float(op["s"]) + 0.03
		more.append(q)
	M.tympanum(k, key, c, across, toward, w + 0.06, y0, h + 0.04, 0.0, more, o)


static func _hall(k: Kit) -> void:
	var mid := Vector2(0, 1)
	k.flat("f.tes", R(-X, ZN, X, ZS), 0.0)
	k.sol_floor(R(-X - 1.0, ZN - 1.0, X + 1.0, ZS + 0.6), 0.0, 0.5)
	M.wall(k, "m.limes", M.Flat.new(Vector2(-X, ZN), Vector2(X, ZN), mid), 1.0, 0.0, SPR + 0.02, [WAIT], {"revkey": "m.limes", "sillkey": "m.hone"})
	M.wall(k, "m.limes", M.Flat.new(Vector2(-X, ZS), Vector2(X, ZS), mid), 0.6, 0.0, SPR + 0.02)
	_end(k, "m.tes.brick", Vector2(-X, 1.0), Vector2(0, 1), mid, 16.0, SPR, CROWN - SPR, [], {"t": 0.5})
	_end(k, "m.tes.brick", Vector2(X, 1.0), Vector2(0, 1), mid, 16.0, SPR, CROWN - SPR, [SEC], {"t": 1.0, "revkey": "m.tes.oak", "sillkey": "m.hone"})
	_haunch(k, Vector3(-10, 0, 0), -9.0, -7.0, 1.8, 2.28, 0.95)
	# what the felt hangs from
	var prof := PackedVector2Array([V(0.13, 3.36), V(0.13, 3.44), V(0.17, 3.48), V(0.19, 3.55), V(0.19, 3.55), V(0.0, 3.575)])
	k.sweep("m.tes.oak", R(-X, ZN, X, ZS), prof, 0.0, {"closed": true})
	k.band("m.tes.oak", R(-X, ZN, X, ZS), R(-X + 0.13, ZN + 0.13, X - 0.13, ZS - 0.13), 3.36, false)


## the shoulders of a curved opening are solid too (its middle at c on the floor, z going through)
static func _haunch(k: Kit, c: Vector3, z0: float, z1: float, w: float, h: float, r: float) -> void:
	var hw := w * 0.5
	for q: Array in [[1.0, 0.86], [0.86, 0.71], [0.71, 0.55]]:
		var y := h - r * float(q[1]) * float(q[1])
		for s: float in [-1.0, 1.0]:
			k.sol_box(c.x + s * hw * float(q[0]), y, z0, c.x + s * hw * float(q[1]), h + 0.1, z1)


# ------------------------------------------------------------------ felt
## a breadth of it, hung along a wall from a to b: heavy, gathered, never twice alike
static func _drape(k: Kit, a: Vector2, b: Vector2, inward: Vector2, y0: float, y1: float, sd: float, key := "c.tes.felt", deep := 1.0) -> void:
	var l := a.distance_to(b)
	var n := maxi(8, roundi(l / 0.046))
	var t := (b - a) / l
	var rows: Array = []
	for f: float in [0.0, 0.015, 0.10, 0.34, 0.66, 0.94, 1.0]:
		var y := lerpf(y1, y0, f)
		var row := PackedVector3Array()
		for j in n + 1:
			var s := l * j / n
			var w := 1.5 * sin(s * 0.83 + sd) + 0.9 * sin(s * 2.17 + sd * 1.7)      # (here they are close, and there wide)
			var ph := s * TAU / 0.50 + w
			var d := 0.082 + (0.040 + 0.034 * f) * sin(ph + 0.55 * f * sin(s * 1.63 + sd)) + 0.016 * (1.0 - f) * sin(ph * 2.0 + 1.3) + 0.014 * f * sin(s * 4.3 + sd * 3.0)
			var p := a + t * s + inward * maxf(0.012, d * deep)
			row.append(Vector3(p.x, y + (0.010 * sin(ph + 0.8) if f == 1.0 else 0.0), p.y))
		rows.append(row)
	k.sheet(key, rows, false, 1.0 if t.y * inward.x - t.x * inward.y > 0.0 else -1.0)


static func _drapes(k: Kit) -> void:
	var top := 3.38
	_drape(k, Vector2(-X, ZN), Vector2(-11.12, ZN), Vector2(0, 1), -0.012, top, 0.4)
	_drape(k, Vector2(-8.88, ZN), Vector2(X, ZN), Vector2(0, 1), -0.012, top, 2.1)
	_drape(k, Vector2(-11.16, ZN), Vector2(-8.84, ZN), Vector2(0, 1), 2.40, top, 5.2)
	_drape(k, Vector2(-X, ZS), Vector2(X, ZS), Vector2(0, -1), -0.012, top, 3.3)
	_drape(k, Vector2(-X, ZN), Vector2(-X, ZS), Vector2(1, 0), -0.012, top, 1.2)
	_drape(k, Vector2(X, ZN), Vector2(X, 0.22), Vector2(-1, 0), -0.012, top, 4.4)
	_drape(k, Vector2(X, 1.78), Vector2(X, ZS), Vector2(-1, 0), -0.012, top, 0.9)
	_drape(k, Vector2(X, 0.18), Vector2(X, 1.82), Vector2(-1, 0), 2.52, top, 2.9)
	for q: Array in [[-X, ZN, -11.10, ZN + 0.17], [-8.90, ZN, X, ZN + 0.17], [-X, ZS - 0.17, X, ZS], [-X, ZN, -X + 0.17, ZS], [X - 0.17, ZN, X, 0.24], [X - 0.17, 1.76, X, ZS]]:
		k.sol_box(q[0], 0.0, q[1], q[2], 3.3, q[3])


# ------------------------------------------------------------------ the stone
## how deep it is worn at a place, from its middle: two feet, and what goes on round them
static func hollow(p: Vector2) -> float:
	var out := 0.0
	for s: float in [-1.0, 1.0]:
		var q := p - Vector2(s * 0.125, 0.0)
		q = q.rotated(s * 0.13)
		var ball := Vector2(q.x / 0.058, (q.y + 0.070) / 0.082).length_squared()
		var heel := Vector2(q.x / 0.044, (q.y - 0.085) / 0.062).length_squared()
		var arch := Vector2((q.x - s * 0.006) / 0.040, q.y / 0.11).length_squared()
		var d := maxf(maxf(exp(-ball * ball * 0.75), exp(-heel * heel * 0.75) * 0.94), exp(-arch * arch * 0.8) * 0.86)
		out = maxf(out, d * (0.036 if s < 0.0 else 0.029))      # (the left is the deeper)
	return out + 0.0060 * exp(-p.length_squared() / 0.09)


static func _stone(k: Kit) -> void:
	var hw := 0.62
	k.push(k.at(Vector3(STONE.x, 0, STONE.y)))
	var n := 96
	var rows: Array = []
	for i in n + 1:
		var row := PackedVector3Array()
		for j in n + 1:
			var p := Vector2(-hw + 2.0 * hw * j / n, -hw + 2.0 * hw * i / n)
			var e := minf(hw - absf(p.x), hw - absf(p.y))
			row.append(Vector3(p.x, 0.046 - hollow(p) - 0.016 * pow(1.0 - clampf(e / 0.03, 0.0, 1.0), 2.0), p.y))
		rows.append(row)
	k.sheet("m.hone", rows, false, -1.0)
	for q: Array in [[Vector3(-hw, 0, hw), Vector3(hw, 0, hw), Vector3.BACK], [Vector3(hw, 0, -hw), Vector3(-hw, 0, -hw), Vector3.FORWARD], [Vector3(hw, 0, hw), Vector3(hw, 0, -hw), Vector3.RIGHT], [Vector3(-hw, 0, -hw), Vector3(-hw, 0, hw), Vector3.LEFT]]:
		var up := Vector3(0, 0.0302, 0)
		k.quad("m.hone", q[0], q[1], (q[1] as Vector3) + up, (q[0] as Vector3) + up, q[2])
	k.pop()
	# something to hold, on a stand
	var s := Vector3(0.80, 0, 6.02)
	k.push(k.at(s))
	var prof := PackedVector2Array([V(0.17, 0.0), V(0.17, 0.030), V(0.17, 0.030), V(0.155, 0.042)])
	for j in 14:
		var t := j / 13.0
		prof.append(V(0.026 + 0.076 * pow(absf(t - 0.55) / 0.55, 2.2), 0.044 + 0.95 * t))
	prof.append(V(0.106, 1.010))
	prof.append(V(0.106, 1.010))
	prof.append(V(0.090, 1.016))
	prof.append(V(0.070, 1.010))
	prof.append(V(0.0, 1.006))
	k.lathe("m.tes.lime", prof, 28)
	k.pop()
	k.sol_cyl(s, 0.16, 1.0)
	k.push(Transform3D(Basis(Vector3.UP, 0.7).scaled(Vector3(1.0, 1.0, 0.74)), s + Vector3(0, 1.031, 0)))
	var peb := PackedVector2Array([V(0.0, -0.024), V(0.036, -0.021), V(0.056, -0.008), V(0.059, 0.005), V(0.050, 0.019), V(0.030, 0.021), V(0.0, 0.0135)])      # (the top is hollow: a thumb goes there)
	k.lathe("m.tes.peb", peb, 30)
	k.pop()


# ------------------------------------------------------------------ three desks, and a fourth
## a clerk's table (its front at +z, toward the stone; whoever writes sits at -z)
static func _table(k: Kit, w := 1.34, d := 0.70) -> void:
	k.bx("m.tes.oak", -w * 0.5, 0.735, -d * 0.5, w * 0.5, 0.770, d * 0.5, 0.007)
	k.bx("m.tes.oak", -w * 0.5 + 0.05, 0.655, d * 0.5 - 0.075, w * 0.5 - 0.05, 0.735, d * 0.5 - 0.050, 0.002, "t")
	k.bx("m.tes.oak", -w * 0.5 + 0.13, 0.305, d * 0.5 - 0.085, w * 0.5 - 0.13, 0.660, d * 0.5 - 0.064, 0.004, "t")
	for s: float in [-1.0, 1.0]:
		var x := s * (w * 0.5 - 0.10)
		var prof := PackedVector2Array()
		for j in 9:
			var t := j / 8.0
			prof.append(V(x - (0.030 + 0.055 * pow(absf(t - 0.5) * 2.0, 2.0)), 0.735 * t))
		for j in range(8, -1, -1):
			var t := j / 8.0
			prof.append(V(x + (0.030 + 0.055 * pow(absf(t - 0.5) * 2.0, 2.0)), 0.735 * t))
		for zz: float in [-d * 0.5 + 0.06, d * 0.5 - 0.10]:
			P.slab(k, "m.tes.oak", prof, zz, zz + 0.045)
		k.bx("m.tes.oak", x - 0.075, 0.0, -d * 0.5 + 0.01, x + 0.075, 0.045, d * 0.5 - 0.01, 0.006, "b")
	k.sol_box(-w * 0.5, 0.0, -d * 0.5, w * 0.5, 0.77, d * 0.5)


## the house's paper lantern, with its caps closed underneath (seen from straight below there was a slit)
static func _lant(k: Kit, drop: float, r: float, h: float) -> String:
	var nm := P.lantern(k, drop, r, h, "p.oil")
	var p := k.part(nm, 0.0)
	if not p.has_meta("shut"):
		p.set_meta("shut", true)
		p.lathe("m.brassl", PackedVector2Array([V(r * 0.96, -drop - 0.018), V(r * 1.021, -drop - 0.018)]), 20)
		p.lathe("m.brassl", PackedVector2Array([V(r * 1.021, -drop - h + 0.018), V(r * 0.96, -drop - h + 0.018)]), 20)
	return nm


## sheets, not squared up
static func _sheets(k: Kit, p: Vector3, yaw: float, n: int, w := 0.20, h := 0.29) -> void:
	for j in n:
		k.push(k.at(p + Vector3(0.004 * sin(j * 5.1), 0.0011 * j, 0.004 * cos(j * 3.7)), yaw + 0.05 * sin(j * 2.3 + p.x)))
		k.bx("m.parch", -w * 0.5, 0.0, -h * 0.5, w * 0.5, 0.0010, h * 0.5, 0.0, "b")
		if j == n - 1:
			k.panel("page.f", Vector3(-w * 0.5, 0.0014, h * 0.5), Vector3(w * 0.5, 0.0014, h * 0.5), Vector3(w * 0.5, 0.0014, -h * 0.5), Vector3(-w * 0.5, 0.0014, -h * 0.5), Vector3.UP)
		k.pop()


static func _inkpot(k: Kit, p: Vector3) -> void:
	k.push(k.at(p))
	k.lathe("m.pot", PackedVector2Array([V(0.030, 0.0), V(0.034, 0.012), V(0.030, 0.036), V(0.016, 0.046), V(0.016, 0.054), V(0.013, 0.054), V(0.012, 0.030), V(0.0, 0.030)]), 16)
	k.tube("m.reed", PackedVector3Array([Vector3(0.004, 0.034, 0.0), Vector3(-0.045, 0.20, -0.02)]), 0.0032, 5, true)
	k.pop()


static func _seen(k: Kit, m: RefCounted) -> void:
	var c: Vector2 = DESK[0]
	k.push(k.at(Vector3(c.x, 0, c.y), to_stone(c)))
	_table(k)
	_sheets(k, Vector3(-0.02, 0.771, -0.12), PI, 3)
	_sheets(k, Vector3(-0.44, 0.771, -0.06), PI + 0.12, 14)
	_inkpot(k, Vector3(-0.24, 0.770, 0.10))
	# a glass on an arm, a rule, a pair of compasses: whatever is seen is seen to the millimetre
	k.push(k.at(Vector3(0.44, 0.770, 0.12), 2.5))
	k.lathe("m.brassd", PackedVector2Array([V(0.0, 0.0), V(0.055, 0.0), V(0.055, 0.010), V(0.012, 0.018), V(0.007, 0.18), V(0.0, 0.18)]), 16)
	k.tube("m.brassd", PackedVector3Array([Vector3(0, 0.175, 0), Vector3(0, 0.205, 0.09), Vector3(0, 0.150, 0.20)]), 0.0045, 6)
	k.push(Transform3D(Basis(Vector3.RIGHT, 1.15), Vector3(0, 0.135, 0.255)))
	k.lathe_z("m.brassd", Vector3(0, 0, -0.005), 0.064, 0.010, 26, true)
	k.lathe_z("glass", Vector3(0, 0, -0.0062), 0.057, 0.0124, 26, true)
	k.pop()
	k.pop()
	k.bx("m.brass", 0.05, 0.770, 0.17, 0.40, 0.7735, 0.195, 0.0, "b")
	k.tube("m.brassd", PackedVector3Array([Vector3(0.24, 0.772, 0.02), Vector3(0.285, 0.776, -0.12), Vector3(0.33, 0.772, 0.00)]), 0.0036, 5, true)
	k.push(k.at(Vector3(0, 0, -0.72)))
	k.put(P.stool(k, "m.tes.oak"), Transform3D.IDENTITY)
	k.sol_cyl(Vector3.ZERO, 0.17, 0.45)
	k.pop()
	P.tablet(k, m, Vector3(0, 0.50, 0.70 * 0.5 - 0.064), 0.34, "Seen")
	k.pop()
	# clear glass, on three chains out of the throat
	k.push(k.at(Vector3(c.x, 2.40, c.y)))
	for j in 3:
		var a := TAU * j / 3.0
		k.tube("m.brassd", PackedVector3Array([Vector3(sin(a) * 0.105, 0.10, cos(a) * 0.105), Vector3(sin(a) * 0.02, 2.4, cos(a) * 0.02)]), 0.0032, 4)
	k.lathe("m.brassl", PackedVector2Array([V(0.108, 0.085), V(0.118, 0.092), V(0.118, 0.108), V(0.108, 0.114), V(0.100, 0.108), V(0.100, 0.092), V(0.108, 0.085)]), 28)
	k.lathe("glass", PackedVector2Array([V(0.0, -0.13), V(0.05, -0.118), V(0.092, -0.075), V(0.108, -0.01), V(0.104, 0.05), V(0.100, 0.10)]), 28)
	k.ball("m.bulb", Vector3(0, -0.015, 0), 0.030, 12, 1.35)
	k.pop()


static func _said(k: Kit, m: RefCounted) -> void:
	var c: Vector2 = DESK[1]
	k.push(k.at(Vector3(c.x, 0, c.y), to_stone(c)))
	_table(k, 1.30, 0.72)
	_sheets(k, Vector3(-0.04, 0.771, -0.13), PI, 5)
	_sheets(k, Vector3(0.40, 0.771, -0.02), PI - 0.2, 22)
	_inkpot(k, Vector3(-0.28, 0.770, 0.06))
	# a horn, for those who speak low
	k.push(k.at(Vector3(0.28, 0.770, 0.22), 0.5))
	var tr := PackedVector3Array()
	var rr := PackedFloat32Array()
	for j in 13:
		var t := j / 12.0
		tr.append(Vector3(0.17 - 0.34 * t, 0.058 + 0.016 * sin(t * 5.0), 0.035 * sin(t * 4.0)))
		rr.append(0.0085 + 0.047 * pow(t, 4.0))
	k.tube("m.brass2", tr, rr, 16)
	k.pop()
	k.push(k.at(Vector3(0, 0, -0.72)))
	k.put(P.stool(k, "m.tes.oak"), Transform3D.IDENTITY)
	k.sol_cyl(Vector3.ZERO, 0.17, 0.45)
	k.pop()
	P.tablet(k, m, Vector3(0, 0.50, 0.72 * 0.5 - 0.064), 0.34, "Said")
	k.pop()
	k.put(_lant(k, 2.0, 0.27, 0.58), k.at(Vector3(c.x, 4.55, c.y)))


## a round screen of paper: twelve leaves, and one of them ajar
static func _inferred(k: Kit, m: RefCounted, z: Variant) -> void:
	var c: Vector2 = DESK[2]
	var h0 := 0.10
	var h1 := 2.06
	var n := 12
	var a0 := to_stone(c)
	var hw := DRUM * tan(PI / n)
	k.push(k.at(Vector3(c.x, 0, c.y)))
	for j in n:
		var a := a0 + TAU * j / n
		var ajar := j == 5
		var xf := Transform3D(Basis(Vector3.UP, a), Vector3(sin(a), 0, cos(a)) * DRUM)
		if ajar:      # (hinged at its one edge, a third open, on the side where nobody sits)
			xf = xf * Transform3D(Basis.IDENTITY, Vector3(-hw, 0, 0)) * Transform3D(Basis(Vector3.UP, -0.95), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(hw, 0, 0))
		k.push(xf)
		k.panel("p.tes.hand", Vector3(-hw + 0.012, h0 + 0.03, 0), Vector3(hw - 0.012, h0 + 0.03, 0), Vector3(hw - 0.012, h1 - 0.03, 0), Vector3(-hw + 0.012, h1 - 0.03, 0), Vector3.BACK)
		for s: float in [-1.0, 1.0]:
			k.bx("m.tes.oak", s * (hw - 0.010) - 0.011, 0.0, -0.013, s * (hw - 0.010) + 0.011, h1, 0.013, 0.003)
		for y: float in [h0, 0.72, h1 - 0.032]:
			k.bx("m.tes.oak", -hw + 0.012, y, -0.010, hw - 0.012, y + (0.032 if y != 0.72 else 0.014), 0.010, 0.002)
		k.sol_box(-hw, 0.0, -0.03, hw, h1, 0.03)
		k.pop()
	# a sill outside, where the sheets are put when they are done
	k.push(k.at(Vector3.ZERO, a0))
	k.bx("m.tes.oak", -0.27, 0.955, DRUM + 0.012, 0.27, 0.975, DRUM + 0.30, 0.004)
	for s: float in [-1.0, 1.0]:
		k.bx("m.tes.oak", s * 0.22 - 0.010, 0.80, DRUM + 0.012, s * 0.22 + 0.010, 0.956, DRUM + 0.035, 0.003)
		P.slope(k, "m.tes.oak", Vector3(s * 0.22, 0.815, DRUM + 0.025), Vector3(s * 0.22, 0.945, DRUM + 0.24), 0.016, 0.016)
	P.tablet(k, m, Vector3(0, 0.50, DRUM + 0.012), 0.34, "Inferred")
	k.sol_box(-0.27, 0.80, DRUM, 0.27, 0.975, DRUM + 0.30)
	k.pop()
	# within: a high slope, a high stool, and the lamp
	k.push(k.at(Vector3.ZERO, TURN))
	k.push(Transform3D(Basis(Vector3.RIGHT, -atan(0.08)), Vector3(0, 1.082, 0)))
	k.bx("m.tes.oak", -0.52, -0.030, -0.355, 0.52, 0.0, 0.335, 0.005)
	k.pop()
	for sx: float in [-1.0, 1.0]:
		for q: Array in [[-0.28, 1.030], [0.26, 1.072]]:
			k.bx("m.tes.oak", sx * 0.44 - 0.019, 0.0, float(q[0]) - 0.019, sx * 0.44 + 0.019, float(q[1]) - 0.02, float(q[0]) + 0.019, 0.003)
		k.bx("m.tes.oak", sx * 0.44 - 0.010, 0.20, -0.28, sx * 0.44 + 0.010, 0.235, 0.26, 0.002)
	k.push(Transform3D(Basis(Vector3.RIGHT, -atan(0.08)), Vector3(-0.02, 1.0852, 0.03)))
	k.bx("m.parch", -0.13, 0.0, -0.17, 0.13, 0.0012, 0.15, 0.0, "b")
	k.pop()
	k.lathe_at("m.pot", Vector2(0.18, 0.17), PackedVector2Array([V(0.022, 1.090), V(0.024, 1.112), V(0.012, 1.134), V(0.0, 1.134)]), 14)
	k.lathe_at("m.brassd", Vector2(0.26, -0.30), PackedVector2Array([V(0.040, 1.056), V(0.044, 1.070), V(0.032, 1.084), V(0.010, 1.090), V(0.008, 1.097), V(0.0, 1.098)]), 16)
	k.put(P.flame(k, 0.016, 0.050, "flame"), k.at(Vector3(0.26, 1.097, -0.30)))
	k.sol_box(-0.52, 0.0, -0.34, 0.52, 1.1, 0.34)
	k.push(k.at(Vector3(0, 0, -0.62)))
	k.lathe("m.tes.oak", PackedVector2Array([V(0.0, 0.600), V(0.165, 0.600), V(0.170, 0.612), V(0.165, 0.638), V(0.0, 0.630)]), 24)
	for j in 3:
		var a := TAU * j / 3.0
		k.tube("m.tes.oak", PackedVector3Array([Vector3(sin(a) * 0.19, 0.0, cos(a) * 0.19), Vector3(sin(a) * 0.09, 0.605, cos(a) * 0.09)]), 0.016, 7)
	k.sol_cyl(Vector3.ZERO, 0.18, 0.62)
	k.pop()
	k.pop()
	k.pop()
	var mat := (z.mats as RefCounted).call("mat", "p.tes.hand") as ShaderMaterial
	_act(k, z, mat)


# ------------------------------------------------------------------ what happens on the stone
## Whoever steps on to it: the third pen stops, and waits. Whoever steps off again without a word: it writes something down all the same
static func _act(_k: Kit, z: Variant, mat: ShaderMaterial) -> void:
	var host: Node = z.host
	var st := {"t": 3.0, "on": false, "hold": 0.0, "burst": 0.0, "spoke": false, "ask": 0.0}
	var desk := Vector3(DESK[2].x, 1.1, DESK[2].y)
	var sheets: Array = []
	for i in 3:
		var q := Kit.new()
		var c := Vector3(DESK[i].x, 0, DESK[i].y)
		var xf := Transform3D(Basis(Vector3.UP, to_stone(DESK[i])), c) * Transform3D(Basis(Vector3.UP, [0.05, -0.08, 0.03][i]), [Vector3(0.0, 0.7755, 0.20), Vector3(0.0, 0.7775, 0.20), Vector3(0.0, 0.976, DRUM + 0.16)][i])
		q.bx("m.parch", -0.105, 0.0, -0.148, 0.105, 0.0010, 0.148, 0.0, "b")
		q.panel("page.h", Vector3(-0.10, 0.0014, 0.143), Vector3(0.10, 0.0014, 0.143), Vector3(0.10, 0.0014, -0.143), Vector3(-0.10, 0.0014, -0.143), Vector3.UP)
		var n: Node3D = z.mover("tes.sheet%d" % i, q, xf, false)
		n.visible = host.call("has", "answered")
		sheets.append(n)
	z.tick(func(dt: float) -> void:
		st["hold"] = move_toward(float(st["hold"]), 1.0 if bool(st["on"]) and float(st["burst"]) <= 0.0 else 0.0, dt * 3.5)
		var pace := 1.0 - float(st["hold"])
		if float(st["burst"]) > 0.0:
			st["burst"] = float(st["burst"]) - dt
			pace = 2.3
		st["t"] = fmod(float(st["t"]) + dt * pace, 9000.0)
		mat.set_shader_parameter("pen", st["t"])
		mat.set_shader_parameter("hold", smoothstep(0.0, 1.0, float(st["hold"])))
		st["ask"] = float(st["ask"]) - dt
		if float(st["ask"]) < 0.0:
			st["ask"] = 0.4
			for n: Node3D in sheets:
				n.visible = host.call("has", "answered"))
	z.snare(Vector3(STONE.x, 0, STONE.y), 0.60, func() -> void: st["on"] = true, {"again": true, "out": func() -> void:
		st["on"] = false
		if not bool(st["spoke"]):
			st["burst"] = 3.2
			host.call("sound", "paper", z.transform * desk, 0.18)
		st["spoke"] = false})
	var here := Vector3(STONE.x, 0.02, STONE.y)
	var testify := func(first: bool) -> void:
		st["spoke"] = true
		var from: Vector3 = (z.transform as Transform3D).affine_inverse() * (host.call("eye_feet") as Vector3)
		# one stands; the first pen is heard, and then the second; the third one sees
		var third := func() -> void:
			st["burst"] = 6.0
			host.call("sound", "paper", z.transform * desk, 0.25)
			host.call("haul_in", "testimony", [here, here], 2.6, {"look": Vector3(DESK[2].x, 1.45, DESK[2].y), "then": func() -> void:
				if first:
					host.call("pass_time", 0.3, "Testified", "One says what one came to say. Nobody nods. When one has stopped the pens go on: the first for a line, the second for two. The third has to have its lamp filled.", func() -> void: host.call("set_flag", "answered"))
				else:
					host.call("pass_time", 0.3, "Testified again", "It is taken down again, and laid beside the first. Nobody remarks on what has changed.")})
		var second := func() -> void:
			host.call("sound", "paper", z.transform * Vector3(DESK[1].x, 0.8, DESK[1].y), 0.35)
			host.call("haul_in", "testimony", [here, here], 2.0, {"look": Vector3(DESK[1].x, 1.0, DESK[1].y), "then": third})
		host.call("sound", "paper", z.transform * Vector3(DESK[0].x, 0.8, DESK[0].y), 0.45)
		host.call("haul_in", "testimony", [from, here], 2.0, {"look": Vector3(DESK[0].x, 0.9, DESK[0].y), "then": second})
	var spot := {"sub": "Two hollows. The left is the deeper", "reach": 2.0, "toward": Vector3(STONE.x, 0.03, STONE.y), "plate": [STONE.x - 0.62, 0.03, STONE.y - 0.62, STONE.x + 0.62, STONE.y + 0.62]}
	z.use(Vector3(STONE.x, 1.1, STONE.y), "Testify", func() -> void: testify.call(true), spot.merged({"when": func() -> bool: return not bool(host.call("has", "answered"))}))
	z.use(Vector3(STONE.x, 1.1, STONE.y), "Say it again", func() -> void: testify.call(false), spot.merged({"sub": "Three sheets are lying ready", "when": func() -> bool: return bool(host.call("has", "answered"))}))
	# what the third desk has: nobody told them
	z.use(Vector3(-0.42, 1.50, -1.72), "Read what was inferred", func() -> void:
		var t := "That they came a long way for something small.  (The shoes; what they looked at first.)\n\n"
		if bool(host.call("has", "swept")):
			t += "That they have swept a floor in this house, and thought it was finished.  (The palms.)\n\n"
		elif bool(host.call("has", "ate")):
			t += "That they have eaten with us, and washed the bowl.  (The cuffs.)\n\n"
		else:
			t += "That they have not eaten, and were not going to say so.  (The road, twice.)\n\n"
		t += "That they leave room on their left, as for somebody.  (The stone.)  We have not asked."
		((host.get("touch")) as Node).call("tell", {"kind": "read", "name": "The third sheet", "title": "Inferred", "pages": [t]}),
		{"sub": "It has been put out to dry", "reach": 2.0, "toward": Vector3(-0.43, 0.98, -2.07), "box": [-0.72, 0.95, -2.24, -0.14, 1.00, -1.90], "when": func() -> bool: return bool(host.call("has", "answered"))})
	z.use(Vector3(-10.4, 1.20, -14.75), "Sit down and wait", func() -> void:
		host.call("sound", "wood", z.transform * Vector3(-10.4, 0.45, -15.2), 0.3)
		host.call("pass_time", 0.5, "Half an hour", "Nobody calls. After a time one finds one has been putting what one saw on one side, and what one was told on the other."),
		{"sub": "There is a place where somebody has just got up", "reach": 2.2, "toward": Vector3(-10.4, 0.45, -15.22), "box": [-15.35, 0.0, -15.55, -4.35, 0.47, -15.02]})
	z.use(Vector3(23.84, 1.45, -6.45), "Pull the cord", func() -> void:
		host.call("sound", "rope", z.transform * Vector3(23.84, 1.5, -6.95), 0.4)
		host.call("sound", "bell", z.transform * Vector3(23.84, -26.0, -6.95), 0.5)
		host.call("toast", "The cord without a sign", "Nothing rings in here. A long way under the floor, once, something does.", 8.0),
		{"sub": "It has no sign over it", "reach": 1.9, "toward": Vector3(23.84, 1.55, -6.95), "box": [23.79, 1.10, -7.0, 23.89, 2.55, -6.92]})


## the fourth: a table under a cloth
static func _wished(k: Kit, _m: RefCounted) -> void:
	k.push(k.at(Vector3(WISHED.x, 0, WISHED.y), to_stone(WISHED)))
	var hw := 0.69
	var hd := 0.37
	var rows: Array = []
	var ring := func(e: float, y: float, fold: float) -> PackedVector3Array:
		var row := PackedVector3Array()
		var per := 4.0 * (hw + hd)
		for j in 97:
			var s := per * j / 96.0
			var p: Vector2
			var o: Vector2
			if s < 2.0 * hw:
				p = Vector2(-hw + s, hd); o = Vector2(0, 1)
			elif s < 2.0 * hw + 2.0 * hd:
				p = Vector2(hw, hd - (s - 2.0 * hw)); o = Vector2(1, 0)
			elif s < 4.0 * hw + 2.0 * hd:
				p = Vector2(hw - (s - 2.0 * hw - 2.0 * hd), -hd); o = Vector2(0, -1)
			else:
				p = Vector2(-hw, -hd + (s - 4.0 * hw - 2.0 * hd)); o = Vector2(-1, 0)
			var corner := maxf(0.0, 1.0 - (hw - absf(p.x)) / 0.16) * maxf(0.0, 1.0 - (hd - absf(p.y)) / 0.16)
			o = o.lerp(Vector2(signf(p.x), signf(p.y)) * 0.75, corner)
			var f := fold * (0.5 + 0.5 * sin(s * 19.0 + 1.3 * sin(s * 5.0))) + fold * 1.6 * corner
			var q := p + o * (e + f)
			row.append(Vector3(q.x, y + 0.012 * sin(s * 3.1) * fold * 14.0, q.y))
		return row
	for q: Array in [[-0.37, 0.812, 0.0], [-0.12, 0.806, 0.0], [-0.02, 0.795, 0.0], [0.022, 0.775, 0.004], [0.034, 0.68, 0.014], [0.050, 0.42, 0.036], [0.066, 0.17, 0.055]]:
		if float(q[0]) < -0.3:      # (its middle: one line along the top)
			var row := PackedVector3Array()
			for p: Vector3 in (ring.call(0.0, 0.812, 0.0) as PackedVector3Array):
				row.append(Vector3(p.x * 0.45, 0.815 + 0.006 * sin(p.x * 9.0), 0.0))
			rows.append(row)
		else:
			rows.append(ring.call(q[0], q[1], q[2]))
	k.sheet("c.tes.pale", rows, true, -1.0, true)
	# something was left on it, and is under there still
	k.push(k.at(Vector3(0.28, 0.79, 0.04)))
	k.lathe("c.tes.pale", PackedVector2Array([V(0.17, 0.0), V(0.10, 0.03), V(0.055, 0.10), V(0.048, 0.155), V(0.030, 0.172), V(0.0, 0.176)]), 22)
	k.pop()
	for s: float in [-1.0, 1.0]:
		for e: float in [-1.0, 1.0]:
			k.bx("m.tes.oak", s * 0.58 - 0.03, 0.0, e * 0.27 - 0.025, s * 0.58 + 0.03, 0.40, e * 0.27 + 0.025, 0.004, "t")
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.10) * Basis(Vector3.BACK, 0.04), Vector3(0.0, 0.60, 0.448)))      # (a card, pinned to it)
	k.bx("m.parch", -0.075, -0.050, 0.0, 0.075, 0.050, 0.0016, 0.0, "n")
	k.panel("page.h", Vector3(-0.068, -0.044, 0.0020), Vector3(0.068, -0.044, 0.0020), Vector3(0.068, 0.030, 0.0020), Vector3(-0.068, 0.030, 0.0020), Vector3.BACK)
	k.ball("m.brassd", Vector3(0, 0.040, 0.003), 0.006, 8)
	k.pop()
	k.sol_box(-0.75, 0.0, -0.43, 0.75, 0.86, 0.43)
	k.pop()


static func _watchers(k: Kit) -> void:
	for c: Vector2 in [Vector2(-4.60, -6.42), Vector2(-4.60, -5.32), Vector2(3.60, -6.42), Vector2(3.60, -5.32)]:
		k.put(P.bench(k, 3.5, "m.tes.oak", 0.36), k.at(Vector3(c.x, 0, c.y)))
		k.sol_box(c.x - 1.75, 0.0, c.y - 0.18, c.x + 1.75, 0.455, c.y + 0.18)
	# what has been testified: this year's, on a slope by the west wall, and a lamp to it
	var at := k.at(Vector3(-12.55, 0, 3.4), PI * 0.5)
	k.push(at)
	var prof := PackedVector2Array([V(0.26, 0.0), V(0.26, 0.05), V(0.26, 0.05), V(0.245, 0.062)])
	for j in 13:
		var t := j / 12.0
		prof.append(V(0.050 + 0.12 * pow(absf(t - 0.5) / 0.5, 2.0), 0.064 + 0.78 * t))
	prof.append_array(PackedVector2Array([V(0.170, 0.844), V(0.170, 0.866), V(0.170, 0.866), V(0.0, 0.868)]))
	k.lathe("m.tes.oak", prof, 26)
	k.bx("m.tes.oak", -0.055, 0.86, -0.155, 0.055, 1.030, -0.02, 0.006, "b")
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.52), Vector3(0, 0.92, 0.17)))
	k.bx("m.tes.oak", -0.33, 0.0, -0.46, 0.33, 0.026, 0.0, 0.006)
	k.bx("m.tes.oak", -0.33, 0.026, -0.024, 0.33, 0.060, 0.0, 0.005, "b")
	k.put(P.open_book(k), Transform3D(Basis.IDENTITY.scaled(Vector3(1.2, 1.5, 1.2)), Vector3(0, 0.026, -0.235)))
	k.pop()
	k.sol_cyl(Vector3.ZERO, 0.27, 1.05)
	k.pop()
	k.put(P.stand_lamp(k, 1.50, 0.13, "p.oil"), k.at(Vector3(-13.15, 0, 4.15)))
	k.sol_cyl(Vector3(-13.15, 0, 4.15), 0.16, 1.5)


# ------------------------------------------------------------------ what has been said before
## Along the west wall, before the felt: the testimony of every year there has been, twenty-five volumes to a shelf, four shelves to a century, eight centuries from south to
## north. A volume is as thick as what was said in it. So the shelves are a picture of eight hundred years, which nobody has drawn: where they are full to the uprights there was
## something to say. This year's lies on the slope, and has its place at the end of the last shelf
const NOW := 797
const BAY := 1.80
const SHELF := 0.315


static func _thick(year: int, g: RandomNumberGenerator) -> float:
	var t := 0.047 * g.randf_range(0.70, 1.26)
	if year > 160 and year < 263:      # (there was an abbot then in whose time nothing happened that could be prevented)
		t *= 0.50
	for q: Array in [[2.0, 5.0, 0.044], [401.0, 4.0, 0.050], [498.0, 5.0, 0.042], [588.0, 1.3, 0.052], [619.0, 2.0, 0.022], [694.0, 3.0, 0.044], [797.0, 9.0, 0.026]]:
		t += float(q[2]) * exp(-pow((year - float(q[0])) / float(q[1]), 2.0))
	return 0.0165 if year == 203 else t


## one of them, its left foot at (x, y), its back at z
static func _volume(k: Kit, x: float, y: float, t: float, h: float, z: float, left: bool, right: bool, empty := false) -> void:
	var key := "c.tes.vol"
	if empty:      # (two boards, and the label: it goes from the one to the other over nothing)
		k.bx(key, x + 0.001, y, 0.02, x + 0.0055, y + h, z, 0.0008, "nb")
		k.bx(key, x + t - 0.0055, y, 0.02, x + t - 0.001, y + h, z, 0.0008, "nb")
		k.bx("m.parch", x + 0.0012, y + h * 0.62, z - 0.0004, x + t - 0.0012, y + h * 0.78, z + 0.0010, 0.0, "n")
		return
	var x1 := x + t - 0.0006
	var b := minf(0.008, t * 0.26)
	k.quad(key, Vector3(x + b, y, z), Vector3(x1 - b, y, z), Vector3(x1 - b, y + h, z), Vector3(x + b, y + h, z), Vector3.BACK)
	k.quad(key, Vector3(x, y, z - b), Vector3(x + b, y, z), Vector3(x + b, y + h, z), Vector3(x, y + h, z - b), Vector3(-1, 0, 1))
	k.quad(key, Vector3(x1, y, z - b), Vector3(x1 - b, y, z), Vector3(x1 - b, y + h, z), Vector3(x1, y + h, z - b), Vector3(1, 0, 1))
	k.quad(key, Vector3(x, y + h, 0.02), Vector3(x1, y + h, 0.02), Vector3(x1, y + h, z - b * 0.6), Vector3(x, y + h, z - b * 0.6), Vector3.UP)
	k.quad("m.parch", Vector3(x + 0.0035, y + h + 0.0005, 0.02), Vector3(x1 - 0.0035, y + h + 0.0005, 0.02), Vector3(x1 - 0.0035, y + h + 0.0005, z - b - 0.004), Vector3(x + 0.0035, y + h + 0.0005, z - b - 0.004), Vector3.UP)
	if left:
		k.quad(key, Vector3(x, y, 0.02), Vector3(x, y, z - b), Vector3(x, y + h, z - b), Vector3(x, y + h, 0.02), Vector3.LEFT)
	if right:
		k.quad(key, Vector3(x1, y, 0.02), Vector3(x1, y, z - b), Vector3(x1, y + h, z - b), Vector3(x1, y + h, 0.02), Vector3.RIGHT)
	if t > 0.013:
		k.quad("m.parch", Vector3(x + b + 0.001, y + h * 0.62, z + 0.0008), Vector3(x1 - b - 0.001, y + h * 0.62, z + 0.0008), Vector3(x1 - b - 0.001, y + h * 0.78, z + 0.0008), Vector3(x + b + 0.001, y + h * 0.78, z + 0.0008), Vector3.BACK)


static func _years(k: Kit) -> void:
	var key := "m.tes.oak"
	var hw := BAY * 4.0
	var d := 0.25
	var y0 := 0.10
	var h := y0 + SHELF * 4.0
	k.push(k.at(Vector3(-13.82, 0, 1.0), PI * 0.5))
	k.bx(key, -hw, 0.0, 0.0, hw, y0 - 0.010, d - 0.03, 0.0, "nbt")
	k.quad(key, Vector3(-hw, 0.0, 0.006), Vector3(hw, 0.0, 0.006), Vector3(hw, h, 0.006), Vector3(-hw, h, 0.006), Vector3.BACK)
	for i in 9:
		var x := -hw + BAY * i
		k.bx(key, maxf(x - 0.015, -hw), 0.0, 0.0, minf(x + 0.015, hw), h, d, 0.003, "nbt")
	for j in 4:
		k.bx(key, -hw + 0.010, y0 + SHELF * j - 0.012, 0.0, hw - 0.010, y0 + SHELF * j + 0.012, d - 0.006, 0.002, "new")
	k.bx(key, -hw - 0.02, h - 0.004, 0.0, hw + 0.02, h + 0.030, d + 0.018, 0.006, "n")
	k.sol_box(-hw - 0.02, 0.0, 0.0, hw + 0.02, h + 0.03, d)
	var g := RandomNumberGenerator.new()
	g.seed = 41
	var year := 0
	for c in 8:
		for q in 4:      # (they begin at the top)
			var y := y0 + SHELF * (3 - q) + 0.012
			var x := -hw + BAY * c + 0.018
			var from := x
			var w: Array = []
			var sum := 0.0
			for j in 25:
				year += 1
				if year < NOW:
					w.append(_thick(year, g))
					sum += float(w[j])
			var room := BAY - 0.036
			var f := minf(1.0, room / sum)
			var stand := x
			for j in w.size():
				var t: float = float(w[j]) * f
				var bh := 0.252 + 0.004 * float((j * 7 + c + q) % 4)
				var zf := d - 0.022 - 0.004 * float((j * 5 + c * 3 + q) % 3)
				if j == w.size() - 1 and sum < room - 0.10:      # (the last has nobody to lean on but the one before)
					var a := 0.13 + 0.05 * float((c * 3 + q * 5) % 4)
					k.push(Transform3D(Basis(Vector3.BACK, a), Vector3(x + bh * sin(a) + 0.001, y, 0.0)))
					_volume(k, 0.0, 0.0, t, bh, zf, true, true)
					k.pop()
				else:
					_volume(k, x, y, t, bh, zf, j == 0, j >= w.size() - 2, c == 2 and q == 0 and j == 2)
					stand = x + t
				x += t
			k.quad("m.black", Vector3(from + 0.004, y, d - 0.045), Vector3(stand - 0.012, y, d - 0.045), Vector3(stand - 0.012, y + 0.248, d - 0.045), Vector3(from + 0.004, y + 0.248, d - 0.045), Vector3.BACK)      # (what one sees between two of them: nothing)
	k.pop()


# ------------------------------------------------------------------ the bench
const B0 := Vector2(-16.8, -15.6)
const B1 := Vector2(-4.0, -9.0)
const LOOK := {"s": 3.3, "w": 1.7, "h": 2.25, "y": 0.92, "rise": 1.45, "n": 26}      # the window


## four places in the wall opposite: one for the water, and three to sit in for those who would rather not sit in a row
static func _alcoves() -> Array:
	var out: Array = []
	for x: float in [-14.95, -12.70, -7.30, -5.15]:
		out.append({"s": x - B0.x, "w": 1.44, "h": 1.62, "y": 0.44, "rise": 0.86, "n": 22, "deep": 0.46, "shut": true, "fill": "m.tes.grey", "fill_d": 0.46})
	return out


static func _bench(k: Kit, _z: Variant) -> void:
	var zc := (B0.y + B1.y) * 0.5
	var mid := Vector2(-10.4, zc)
	k.flat("f.tes.flag", R(B0.x, B0.y, B1.x, B1.y), 0.0)
	k.sol_floor(R(B0.x - 0.3, B0.y - 0.5, B1.x + 0.4, B1.y + 1.0), 0.0, 0.5)
	M.wall(k, "m.tes.grey", M.Flat.new(Vector2(B0.x, B0.y), Vector2(B1.x, B0.y), mid), 0.4, 0.0, 2.3)
	M.wall(k, "m.tes.grey", M.Flat.new(Vector2(B0.x, B1.y), Vector2(B1.x, B1.y), mid), 1.0, 0.0, 2.3, [{"s": 6.8, "w": 1.8, "h": 2.28, "rise": 0.95, "n": 24}] + _alcoves(), {"sillkey": "m.hone"})
	M.vault(k, "m.tes.grey", Vector2(B0.x - 0.01, zc), Vector2(B1.x + 0.01, zc), 6.6, 2.3, 1.85)
	_end(k, "m.tes.grey", Vector2(B0.x, zc), Vector2(0, 1), mid, 6.6, 2.3, 1.85, [HAL], {"t": 0.30, "sillkey": "m.hone"})
	_end(k, "m.tes.grey", Vector2(B1.x, zc), Vector2(0, 1), mid, 6.6, 2.3, 1.85, [LOOK], {"t": 0.55, "sillkey": "m.hone"})
	for q: Array in [[Vector2(B0.x, B0.y), Vector2(B1.x, B0.y), []], [Vector2(B0.x, B1.y), Vector2(B1.x, B1.y), [{"s": 6.8, "w": 1.8}]], [Vector2(B0.x, B0.y), Vector2(B0.x, B1.y), [HAL.merged({"foot": 0.15})]], [Vector2(B1.x, B0.y), Vector2(B1.x, B1.y), []]]:
		Rd.foot(k, "m.hone", M.Flat.new(q[0], q[1], mid), q[2])
	M.band(k, "m.hone", M.Flat.new(Vector2(B1.x, B0.y), Vector2(B1.x, B1.y), mid), LOOK, 0.0, 0.13, -0.035, 0.0, true)
	# and what one sees from it
	var w0 := B1.x + 0.55
	var w1 := w0 + 0.72
	var a := zc - 1.35
	var b := zc + 1.35
	k.quad("m.tes.lime", Vector3(w1, 0.4, a), Vector3(w1, 0.4, b), Vector3(w1, SKY, b), Vector3(w1, SKY, a), Vector3.LEFT)
	k.quad("m.tes.lime", Vector3(w0, 0.4, a), Vector3(w1, 0.4, a), Vector3(w1, SKY, a), Vector3(w0, SKY, a), Vector3.BACK)
	k.quad("m.tes.lime", Vector3(w0, 0.4, b), Vector3(w1, 0.4, b), Vector3(w1, SKY, b), Vector3(w0, SKY, b), Vector3.FORWARD)
	k.quad("m.tes.lime", Vector3(w0, 3.185, a), Vector3(w0, 3.185, b), Vector3(w0, SKY, b), Vector3(w0, SKY, a), Vector3.RIGHT)
	k.flat("m.tes.grey", R(w0, a, w1, b), 0.4)
	k.flat("p.sky", R(w0, a, w1, b), SKY, false)
	k.sol_box(w0, 0.0, a, w1 + 0.2, 4.0, b)
	k.sol_box(B1.x, 0.0, zc - 0.85, B1.x + 0.55, 0.92, zc + 0.85)
	# a cushion on the sill, for whoever wants to
	k.push(k.at(Vector3(B1.x + 0.27, 0.935, zc)))
	k.bx("c.maro", -0.21, 0.0, -0.62, 0.21, 0.075, 0.62, 0.032)
	k.pop()
	# eleven metres of one plank, and where twelve people sit on it
	var z0 := B0.y + 0.055
	var z1 := B0.y + 0.575
	var x0 := -15.35
	var rows: Array = []
	var cols := 221
	for i in 13:
		var f := i / 12.0
		var row := PackedVector3Array()
		for j in cols + 1:
			var x := x0 + 11.0 * j / cols
			var y := 0.452
			for q in 12:
				var u := (x - bench_x(q)) / 0.185
				if absf(u) < 3.0:
					y -= (0.012 + 0.024 * pow(q / 11.0, 1.4)) * exp(-u * u * u * u * 0.6 - u * u * 0.3) * exp(-pow((f - 0.56) / 0.42, 4.0))
			y -= 0.006 * sin(f * PI)
			var e := maxf(0.0, (f - 0.90) / 0.10)
			row.append(Vector3(x, y - 0.020 * e * e, lerpf(z0, z1, f)))
		rows.append(row)
	k.sheet("m.tes.oak", rows, false, -1.0)
	k.quad("m.tes.oak", Vector3(x0, 0.352, z1), Vector3(x0 + 11.0, 0.352, z1), Vector3(x0 + 11.0, 0.4315, z1), Vector3(x0, 0.4315, z1), Vector3.BACK)
	k.quad("m.tes.oak", Vector3(x0, 0.352, z0), Vector3(x0 + 11.0, 0.352, z0), Vector3(x0 + 11.0, 0.352, z1), Vector3(x0, 0.352, z1), Vector3.DOWN)
	for s: float in [0.0, 11.0]:
		k.quad("m.tes.oak", Vector3(x0 + s, 0.352, z0), Vector3(x0 + s, 0.352, z1), Vector3(x0 + s, 0.445, z1), Vector3(x0 + s, 0.448, z0), Vector3(-1.0 if s == 0.0 else 1.0, 0, 0))
	for j in 7:
		var x := x0 + 0.55 + 9.9 * j / 6.0
		var prof := PackedVector2Array()
		for q in 9:
			var t := q / 8.0
			prof.append(V(-(0.13 + 0.09 * pow(absf(t - 0.5) * 2.0, 2.0)), 0.352 * t))
		for q in range(8, -1, -1):
			var t := q / 8.0
			prof.append(V(0.13 + 0.09 * pow(absf(t - 0.5) * 2.0, 2.0), 0.352 * t))
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, (z0 + z1) * 0.5 + 0.01)))
		P.slab(k, "m.tes.oak", prof, -0.045, 0.045)
		k.pop()
	k.sol_box(x0, 0.0, B0.y, x0 + 11.0, 0.445, z1)
	# whose turn it is: over each place a stick, with as many notches as the place is from the first
	k.bx("m.tes.oak", x0 + 0.1, 1.74, B0.y, x0 + 10.9, 1.82, B0.y + 0.022, 0.005, "n")
	for j in 12:
		var x := bench_x(j)
		k.tube("m.brassd", PackedVector3Array([Vector3(x, 1.78, B0.y + 0.02), Vector3(x, 1.785, B0.y + 0.055), Vector3(x, 1.80, B0.y + 0.062)]), 0.006, 6, true)
		if j == 6:
			continue      # (somebody has it in their hand)
		k.push(Transform3D(Basis(Vector3.BACK, 0.05 * sin(j * 2.4)), Vector3(x, 1.795, B0.y + 0.045)))
		k.bx("m.pale", -0.017, -0.245, -0.004, 0.017, 0.012, 0.005, 0.002)
		for q in j + 1:
			k.bx("m.black", 0.004, -0.228 + 0.0165 * q, 0.0052, 0.0175, -0.2225 + 0.0165 * q, 0.0062, 0.0, "nb")
		k.pop()
	# water, and something warm
	k.put(P.jar(k, 0.17, 0.50, "m.pot", true), k.at(Vector3(-15.12, 0.44, B1.y + 0.22)))
	for q: Array in [[-14.72, 0.12, 0.0], [-14.58, 0.20, 0.0], [-14.66, 0.24, 0.052]]:
		k.lathe_at("m.pot", Vector2(q[0], B1.y + float(q[1])), PackedVector2Array([V(0.020, 0.44 + float(q[2])), V(0.030, 0.452 + float(q[2])), V(0.038, 0.50 + float(q[2])), V(0.035, 0.50 + float(q[2])), V(0.027, 0.458 + float(q[2])), V(0.0, 0.452 + float(q[2]))]), 16)
	for x: float in [-12.70, -7.30, -5.15]:
		k.bx("c.maro" if x != -7.30 else "c.wool", x - 0.60, 0.443, B1.y + 0.03, x + 0.60, 0.505, B1.y + 0.43, 0.026)
	k.push(k.at(Vector3(-11.42, 1.56, B1.y), PI))
	k.bx("m.tes.oak", -0.135, -0.105, 0.0, 0.135, 0.105, 0.012, 0.003, "n")
	k.panel("page.f", Vector3(-0.12, -0.09, 0.0124), Vector3(0.12, -0.09, 0.0124), Vector3(0.12, 0.09, 0.0124), Vector3(-0.12, 0.09, 0.0124), Vector3.BACK)
	k.pop()
	# behind the bench a strip of felt, at the height of a head. It has gone thin in twelve places
	var band: Array = []
	for i in 6:
		var y := 1.02 + 0.40 * i / 5.0
		var row := PackedVector3Array()
		for j in 177:
			var x := x0 + 11.0 * j / 176.0
			var d := 0.030 * (1.0 - pow(absf(i / 2.5 - 1.0), 6.0) * 0.8)
			for q in 12:
				d -= 0.016 * exp(-pow((x - bench_x(q) + 0.03 * sin(q * 2.6)) / 0.115, 2.0) - pow((y - 1.22) / 0.105, 2.0))
			row.append(Vector3(x, y, B0.y + maxf(0.004, d)))
		band.append(row)
	k.sheet("c.tes.felt", band, false, 1.0)
	k.bx("m.tes.oak", x0 - 0.02, 1.42, B0.y, x0 + 11.02, 1.445, B0.y + 0.036, 0.004, "n")
	k.bx("m.tes.oak", x0 - 0.02, 0.995, B0.y, x0 + 11.02, 1.02, B0.y + 0.036, 0.004, "n")
	var at := Vector3(-6.3, 0, B1.y - 1.0)
	P.brazier(k, at, 0.36, 0.62)
	# (what throws their shadows, inside them: the bench and the brazier are one piece with the room, and the window's light is not to draw the whole room)
	var p := k.part("tes_wait_in", 0.0)
	p.bx("m.tes.oak", x0 + 0.02, 0.362, z0 + 0.02, x0 + 10.98, 0.404, z1 - 0.02, 0.0)
	for j in 7:
		var x := x0 + 0.55 + 9.9 * j / 6.0
		p.bx("m.tes.oak", x - 0.035, 0.008, (z0 + z1) * 0.5 - 0.11, x + 0.035, 0.362, (z0 + z1) * 0.5 + 0.13, 0.0, "t")
	p.push(p.at(at))
	p.lathe("m.brz2", PackedVector2Array([V(0.0, 0.436), V(0.11, 0.446), V(0.26, 0.545), V(0.33, 0.598), V(0.0, 0.600)]), 16)
	for j in 3:
		var leg := Vector3(cos(TAU * j / 3.0 + 0.5), 0, sin(TAU * j / 3.0 + 0.5)) * 0.36
		p.tube("m.brz", Kit.bend(PackedVector3Array([leg * 1.12, leg * 0.86 + Vector3(0, 0.62 * 0.42, 0), leg * 0.98 + Vector3(0, 0.62 * 0.98, 0)]), 0.12, 4), 0.013, 6)
	p.pop()
	k.put(k.stands("tes_wait_in"), Transform3D.IDENTITY)


# ------------------------------------------------------------------ the Secretary
static func rise(x: float) -> float:
	var q := (SLOT - x) / (SLOT - 16.0)
	return 5.0 - 2.25 * q * q


## the nineteen: six, seven, six, and the middle one before one's eyes. [z, y, which]
static func _nineteen() -> Array:
	var out: Array = []
	for r in 3:
		var n: int = [6, 7, 6][r]
		for c in n:
			out.append([(c - (n - 1) * 0.5) * 1.62, 0.52 + 0.80 * r, out.size()])
	return out


const RIBS := [-7.0, -4.2, -1.4, 1.4, 4.2, 7.0]
const SWELL := 0.44


static func lid(x: float, zz: float) -> float:
	var u := fposmod(zz + 7.0, 2.8) / 1.4 - 1.0
	return rise(x) + SWELL * (1.0 - u * u)


static func _secretary(k: Kit, _m: RefCounted, _z: Variant) -> void:
	var mid := Vector2(23, 0)
	k.flat("f.tes.wood", R(16, -7, EX, 7), 0.0)
	k.sol_floor(R(15, -7.4, EX + 0.5, 7.4), 0.0, 0.5)
	M.wall(k, "m.tes.lime", M.Flat.new(Vector2(16, -7), Vector2(16, 7), mid), 1.0, 0.0, 3.30, [{"s": 8.0, "w": 1.2, "h": 2.4, "rise": 0.0, "head": "flat"}], {"revkey": "m.tes.oak", "sillkey": "m.hone"})
	M.wall(k, "m.tes.lime", M.Flat.new(Vector2(16, -7), Vector2(EX, -7), mid), 0.5, 0.0, 5.05)
	M.wall(k, "m.tes.lime", M.Flat.new(Vector2(16, 7), Vector2(EX, 7), mid), 0.5, 0.0, 5.05)
	var ops: Array = []
	for q: Array in _nineteen():
		# (washed red inside: letters are pale, and in white holes in a white wall nobody saw them. The one in the middle is white)
		var wash := "m.tes.lime" if int(q[2]) == 9 else "m.tes.wash"
		ops.append({"s": 7.0 + float(q[0]), "w": 0.92, "h": 0.62, "y": q[1], "rise": 0.40, "n": 18, "deep": 0.38, "shut": true, "rev": wash, "fill": wash, "fill_d": 0.38})
	M.wall(k, "m.tes.lime", M.Flat.new(Vector2(EX, -7), Vector2(EX, 7), mid), 0.5, 0.0, 5.0, ops, {"revkey": "m.tes.lime", "sillkey": "m.hone"})
	for q: Array in [[Vector2(16, -7), Vector2(16, 7), [{"s": 8.0, "w": 1.2}]], [Vector2(28.68, -7), Vector2(EX, -7), []], [Vector2(16, 7), Vector2(EX, 7), []], [Vector2(EX, -7), Vector2(EX, 7), []]]:
		Rd.foot(k, "m.tes.oak", M.Flat.new(q[0], q[1], mid), q[2])
	# the ceiling is half of a parabola that has got up, and swells between its ribs
	var n := 24
	var c := 10
	var nor := func(x: float, zz: float) -> Vector3:
		var u := fposmod(zz + 7.0, 2.8) / 1.4 - 1.0
		return Vector3(2.0 * 2.25 * (SLOT - x) / pow(SLOT - 16.0, 2.0), -1.0, -2.0 * SWELL * u / 1.4).normalized()
	for b in 5:
		for i in c:
			var z0 := -7.0 + 2.8 * b + 2.8 * i / c
			var z1 := z0 + 2.8 / c
			var a0 := z0 + (1e-4 if i == 0 else 0.0)
			var a1 := z1 - (1e-4 if i == c - 1 else 0.0)
			for j in n:
				var x0 := lerpf(16.0, SLOT, float(j) / n)
				var x1 := lerpf(16.0, SLOT, float(j + 1) / n)
				M.q4(k, "m.tes.lime", [Vector3(x0, lid(x0, a1), z1), Vector3(x0, lid(x0, a0), z0), Vector3(x1, lid(x1, a0), z0), Vector3(x1, lid(x1, a1), z1)], [nor.call(x0, a1), nor.call(x0, a0), nor.call(x1, a0), nor.call(x1, a1)], [V(-z1, -x0), V(-z0, -x0), V(-z0, -x1), V(-z1, -x1)])
			# its edge, and the slot over it, up to the day
			k.quad("m.tes.lime", Vector3(SLOT, lid(SLOT, a0), z0), Vector3(SLOT, lid(SLOT, a1), z1), Vector3(SLOT, SKY, z1), Vector3(SLOT, SKY, z0), Vector3.RIGHT)
	k.quad("m.tes.lime", Vector3(EX, 5.0, -7), Vector3(EX, 5.0, 7), Vector3(EX, SKY, 7), Vector3(EX, SKY, -7), Vector3.LEFT)
	for s: float in [-1.0, 1.0]:
		k.quad("m.tes.lime", Vector3(SLOT, 5.0, s * 7), Vector3(EX, 5.0, s * 7), Vector3(EX, SKY, s * 7), Vector3(SLOT, SKY, s * 7), Vector3(0, 0, -s))
	k.flat("p.sky", R(SLOT, -7, EX, 7), SKY, false)
	# the ribs go on across the slot, and into the wall
	for zz: float in RIBS:
		var hw := 0.085
		var lo := PackedVector3Array()
		for i in 21:
			var x := lerpf(16.0, SLOT, i / 20.0)
			lo.append(Vector3(x, rise(x) - 0.20 - 0.10 * (1.0 - i / 20.0), zz))
		lo.append(Vector3(EX, 4.80, zz))
		var acc := 0.0
		for i in lo.size() - 1:
			var p0 := lo[i]
			var p1 := lo[i + 1]
			var l := p0.distance_to(p1)
			var d0 := (lo[i + 1] - lo[maxi(i - 1, 0)]).normalized()
			var d1 := (lo[mini(i + 2, lo.size() - 1)] - lo[i]).normalized()
			var u0 := Vector3(-d0.y, d0.x, 0)
			var u1 := Vector3(-d1.y, d1.x, 0)
			var t0 := 0.36 if i < 20 else 0.30
			M.q4(k, "m.tes.oak", [p0 + Vector3(0, 0, hw), p0 - Vector3(0, 0, hw), p1 - Vector3(0, 0, hw), p1 + Vector3(0, 0, hw)], [-u0, -u0, -u1, -u1], [V(0.0, -acc), V(2.0 * hw, -acc), V(2.0 * hw, -acc - l), V(0.0, -acc - l)])
			for s: float in [-1.0, 1.0]:
				var o := Vector3(0, 0, s * hw)
				var N := Vector3(0, 0, s)
				if s > 0.0:
					M.q4(k, "m.tes.oak", [p0 + o, p0 + o + u0 * t0, p1 + o + u1 * t0, p1 + o], [N, N, N, N], [V(0.4, -acc), V(0.4 + t0, -acc), V(0.4 + t0, -acc - l), V(0.4, -acc - l)])
				else:
					M.q4(k, "m.tes.oak", [p0 + o + u0 * t0, p0 + o, p1 + o, p1 + o + u1 * t0], [N, N, N, N], [V(0.4 + t0, -acc), V(0.4, -acc), V(0.4, -acc - l), V(0.4 + t0, -acc - l)])
			acc += l
		k.quad("m.tes.oak", Vector3(SLOT, 5.10, zz - hw), Vector3(EX, 5.10, zz - hw), Vector3(EX, 5.10, zz + hw), Vector3(SLOT, 5.10, zz + hw), Vector3.UP)
	k.bx("m.tes.oak", 16.0, 2.44, -7.0, 16.20, 2.62, 7.0, 0.015, "nsw")
	_press(k)
	# boards along the cords' wall, as high as a hand
	k.quad("m.black", Vector3(16.0, 0.0, -6.988), Vector3(28.672, 0.0, -6.988), Vector3(28.672, 0.965, -6.988), Vector3(16.0, 0.965, -6.988), Vector3.BACK)      # (what one sees between them: it was the white wall)
	for j in 45:
		var x := 16.0 + 12.68 / 45.0 * j
		k.bx("m.tes.oak", x + 0.0015, 0.0, -7.0, x + 12.68 / 45.0 - 0.0015, 0.96, -6.974, 0.005, "nb")
	k.bx("m.tes.oak", 16.0, 0.96, -7.0, 28.68, 1.00, -6.945, 0.008, "n")
	k.bx("m.tes.oak", 17.5, 2.42, -7.0, 26.95, 2.56, -6.972, 0.008, "n")
	# what goes out with whoever is going that way
	k.bx("m.tes.oak", 16.0, 1.62, -5.6, 16.03, 1.76, -1.9, 0.008, "w")
	for j in 5:
		var zz := -5.25 + 0.74 * j
		k.tube("m.brassd", PackedVector3Array([Vector3(16.03, 1.68, zz), Vector3(16.10, 1.69, zz), Vector3(16.115, 1.72, zz)]), 0.009, 7, true)
		if j == 3:
			continue
		_satchel(k, Vector3(16.04, 1.69, zz), j)
	_letters(k)
	_cords(k)
	# the desk, and two chairs that are not of one height
	k.push(k.at(Vector3(25.55, 0, 0), -PI * 0.5))
	k.put(k.stands(P.table(k, 2.1, 0.95, {"key": "m.tes.oak"})), Transform3D.IDENTITY)
	k.sol_box(-1.05, 0.0, -0.48, 1.05, 0.76, 0.48)
	_sheets(k, Vector3(0.05, 0.762, -0.18), PI, 4)
	_sheets(k, Vector3(0.62, 0.762, -0.10), PI + 0.1, 26)
	_inkpot(k, Vector3(-0.28, 0.761, -0.05))
	k.put(P.desk_lamp(k), k.at(Vector3(-0.72, 0.761, -0.12)))
	for j in 5:      # sealed, and waiting for whoever goes that way
		k.push(k.at(Vector3(0.30 + 0.05 * j, 0.761 + 0.014 * j, 0.22 - 0.01 * j), 0.12 * j - 0.2))
		k.bx("m.parch", -0.11, 0.0, -0.065, 0.11, 0.013, 0.065, 0.003, "b")
		k.lathe("c.maro", PackedVector2Array([V(0.017, 0.013), V(0.016, 0.018), V(0.0, 0.018)]), 12)
		k.pop()
	k.pop()
	P.rug(k, Vector3(24.7, 0.0, 0.0), 2.6, 3.9, PI * 0.5, "c.rug")
	var ch := P.chair(k, "m.tes.oak", "c.tes.seat")
	k.stands(ch)
	k.put(ch, k.at(Vector3(26.55, 0, 0.0), -PI * 0.5))
	k.put(ch, k.at(Vector3(23.75, 0, -0.72), PI * 0.5 + 0.10))
	k.put(ch, k.at(Vector3(23.75, 0, 0.72), PI * 0.5 - 0.10) * Transform3D(Basis.from_scale(Vector3(1.0, 0.76, 1.0)), Vector3.ZERO))
	for q: Vector3 in [Vector3(26.55, 0, 0), Vector3(23.75, 0, -0.72), Vector3(23.75, 0, 0.72)]:
		k.sol_cyl(q, 0.23, 0.9)
	# the letters' table, along the south wall
	k.push(k.at(Vector3(20.75, 0, 5.05), PI))
	k.put(k.stands(P.table(k, 3.2, 0.82, {"key": "m.tes.oak"})), Transform3D.IDENTITY)
	k.sol_box(-1.6, 0.0, -0.41, 1.6, 0.76, 0.41)
	for j in 6:
		if j != 2 and j != 5:      # (where the letter book lies, and the seals)
			_sheets(k, Vector3(-1.25 + 0.5 * j, 0.762, -0.08 + 0.05 * sin(j * 2.0)), PI + 0.2 * sin(j * 3.0), 3 + (j * 7) % 13)
	_inkpot(k, Vector3(-0.98, 0.761, 0.12))
	_inkpot(k, Vector3(0.50, 0.761, 0.12))
	k.put(P.desk_lamp(k), k.at(Vector3(0.02, 0.761, 0.22)))
	k.pop()
	k.put(P.open_book(k), k.at(Vector3(21.2, 0.7625, 4.93), PI + 0.06) * Transform3D(Basis.from_scale(Vector3(1.05, 1.3, 1.1)), Vector3.ZERO))
	for x: float in [20.0, 21.5]:
		k.put(k.stands(P.stool(k, "m.tes.oak")), k.at(Vector3(x, 0, 5.85)))
		k.sol_cyl(Vector3(x, 0, 5.85), 0.17, 0.45)


## a courier's bag, by its strap
static func _satchel(k: Kit, p: Vector3, j: int) -> void:
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.BACK, 0.04 * sin(j * 2.0)), p))
	var key: String = ["c.dark", "c.maro", "c.wool", "c.tes.felt", "c.dark"][j]
	k.tube(key, PackedVector3Array([Vector3(-0.15, -0.46, 0.05), Vector3(-0.10, -0.20, 0.05), Vector3(0.0, 0.035, 0.07), Vector3(0.10, -0.20, 0.05), Vector3(0.15, -0.46, 0.05)]), 0.011, 6)
	k.bx(key, -0.18, -0.80, 0.005, 0.18, -0.46, 0.115, 0.03)
	k.bx(key, -0.187, -0.66, 0.012, 0.187, -0.452, 0.125, 0.02)
	k.bx("m.brassd", -0.018, -0.685, 0.122, 0.018, -0.640, 0.130, 0.003)
	k.pop()


## copies of what has been sent: a press along the south wall, a house to a door, and boxes over it to the height of an arm
static func _press(k: Kit) -> void:
	var x0 := 22.95
	var n := 6
	var w := 0.94
	k.push(k.at(Vector3(x0 + n * w * 0.5, 0, 7.0), PI))
	var L := n * w
	k.bx("m.tes.oak", -L * 0.5 - 0.02, 0.0, 0.0, L * 0.5 + 0.02, 0.08, 0.40, 0.004, "nb")
	k.bx("m.tes.oak", -L * 0.5 - 0.03, 0.86, 0.0, L * 0.5 + 0.03, 0.90, 0.45, 0.008, "n")
	k.bx("m.tes.oak", -L * 0.5 - 0.04, 2.66, 0.0, L * 0.5 + 0.04, 2.76, 0.38, 0.016, "n")
	k.quad("m.beamd", Vector3(-L * 0.5, 0.90, 0.012), Vector3(L * 0.5, 0.90, 0.012), Vector3(L * 0.5, 2.66, 0.012), Vector3(-L * 0.5, 2.66, 0.012), Vector3.BACK)
	for j in n + 1:
		var x := -L * 0.5 + w * j
		k.bx("m.tes.oak", x - 0.020, 0.08, 0.0, x + 0.020, 0.86, 0.412, 0.004, "ntb")
		k.bx("m.tes.oak", x - 0.018, 0.90, 0.0, x + 0.018, 2.66, 0.330, 0.004, "ntb")
	for y: float in [1.34, 1.78, 2.22]:
		k.bx("m.tes.oak", -L * 0.5, y - 0.012, 0.0, L * 0.5, y + 0.012, 0.322, 0.002, "new")
	for j in n:
		var a := -L * 0.5 + w * j + 0.022
		k.bx("m.tes.oak", a, 0.09, 0.36, a + w - 0.044, 0.85, 0.400, 0.006, "ntb")
		k.bx("m.tes.oak", a + 0.09, 0.18, 0.398, a + w - 0.134, 0.76, 0.409, 0.008, "n")
		k.lathe_z("m.brassd", Vector3(a + (0.055 if j % 2 == 0 else w - 0.10), 0.50, 0.400), 0.017, 0.026, 12)
		for i in 4:
			k.put(_boxes(k, (j * 3 + i * 5) % 4), k.at(Vector3(a + w * 0.5 - 0.022, [0.90, 1.352, 1.792, 2.232][i], 0.0)))
	k.sol_box(-L * 0.5, 0.0, 0.0, L * 0.5, 2.7, 0.42)
	k.pop()


## a shelf of them (part): seven boxes and what is written on them; one has been pulled out a little, or is not there
static func _boxes(k: Kit, v: int) -> String:
	var nm := "tes_boxes_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	for j in 7:
		if v == 1 and j == 4 or v == 3 and j > 5:
			continue
		var x := -0.434 + 0.1245 * j
		var zf := 0.292 + (0.035 if v == 2 and j == 2 else 0.0) - 0.004 * ((j * 3 + v) % 3)
		p.bx(["c.dark", "c.tes.felt", "c.wool", "c.dark"][(j + v) % 4 if v == 0 else v], x, 0.0, 0.02, x + 0.1205, 0.375, zf, 0.004, "nb")
		p.quad("m.parch", Vector3(x + 0.025, 0.235, zf + 0.0009), Vector3(x + 0.0955, 0.235, zf + 0.0009), Vector3(x + 0.0955, 0.315, zf + 0.0009), Vector3(x + 0.025, 0.315, zf + 0.0009), Vector3.BACK)
		p.lathe_z("m.brassd", Vector3(x + 0.060, 0.12, zf), 0.013, 0.007, 10)
	return nm


static func _letters(k: Kit) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 19
	for q: Array in _nineteen():
		k.push(k.at(Vector3(EX + 0.03, q[1], q[0]), -PI * 0.5))      # (its +z looks out into the room)
		# whose it is: a card in a brass frame, under it
		k.bx("m.brassd", -0.085, -0.105, 0.026, 0.085, -0.045, 0.038, 0.003, "n")
		k.panel("page.h", Vector3(-0.075, -0.098, 0.0384), Vector3(0.075, -0.098, 0.0384), Vector3(0.075, -0.052, 0.0384), Vector3(-0.075, -0.052, 0.0384), Vector3.BACK)
		if int(q[2]) == 9:      # the middle one
			_flower(k)
			k.pop()
			continue
		var x := -0.40
		var end: float = x + 0.80 * [0.9, 0.35, 0.7, 1.0, 0.55, 0.8, 0.6, 0.95, 0.25, 0.0, 0.85, 0.5, 0.75, 1.0, 0.4, 0.65, 0.9, 0.3, 0.7][int(q[2])]
		while x < end - 0.05:
			var kind := g.randf()
			if kind < 0.30:      # rolls, one on another
				var r := g.randf_range(0.022, 0.034)
				for j in (3 if x + 4.2 * r < end else 1):
					k.push(k.at(Vector3(x + r + (2.05 * r * (j % 2)) + (r if j == 2 else 0.0) * 1.0 - (0.0 if j != 2 else 0.0), r + (1.75 * r if j == 2 else 0.0), -0.22 + g.randf_range(-0.02, 0.02))))
					k.lathe_z("m.parch", Vector3.ZERO, r, 0.24 + g.randf_range(-0.03, 0.03), 14, true)
					k.lathe_z("c.maro", Vector3(0, 0, 0.0), r + 0.0008, 0.014, 14)
					k.pop()
				x += (4.2 if x + 4.2 * r < end else 2.1) * r + 0.008
			elif kind < 0.62:      # a heap laid flat
				var n := 1 + g.randi() % 7
				var y := 0.0
				for j in n:
					var t := g.randf_range(0.010, 0.030)
					k.push(k.at(Vector3(x + 0.095 + g.randf_range(-0.006, 0.006), y, -0.20 + g.randf_range(-0.02, 0.02)), g.randf_range(-0.10, 0.10)))
					k.bx("m.parch", -0.082, 0.0, -0.115, 0.082, t, 0.115, 0.002, "b" if j > 0 else "")
					k.bx("c.maro", -0.006, 0.0, 0.1145, 0.006, t + 0.0006, 0.1160, 0.0, "n")
					k.pop()
					y += t + 0.0008
				x += 0.20
			else:      # a bundle on end
				var t := g.randf_range(0.035, 0.075)
				var h := g.randf_range(0.21, 0.27)
				k.bx("m.parch", x, 0.0, -0.33, x + t, h, -0.10 + g.randf_range(-0.02, 0.02), 0.003, "b")
				k.bx("c.maro", x - 0.001, h * 0.45, -0.332, x + t + 0.001, h * 0.45 + 0.010, -0.077, 0.0, "n")
				x += t + 0.004
		k.pop()


## this morning's, in a little jar
static func _flower(k: Kit) -> void:
	k.lathe_at("m.alab", Vector2(0.0, -0.10), PackedVector2Array([V(0.036, 0.0), V(0.046, 0.02), V(0.052, 0.06), V(0.034, 0.105), V(0.014, 0.135), V(0.017, 0.155), V(0.013, 0.155), V(0.010, 0.11)]), 22)
	k.tube("m.moss", PackedVector3Array([Vector3(0.0, 0.12, -0.10), Vector3(0.008, 0.21, -0.092), Vector3(-0.016, 0.300, -0.070)]), 0.0030, 6)
	k.push(Transform3D(Basis(Vector3.UP, 0.6) * Basis(Vector3.RIGHT, -0.4), Vector3(0.006, 0.20, -0.094)))
	k.face("m.moss", PackedVector3Array([Vector3(0, 0, 0), Vector3(-0.016, 0.004, 0.035), Vector3(0, 0.006, 0.085), Vector3(0.016, 0.004, 0.035)]), Vector3.UP)
	k.pop()
	k.push(Transform3D(Basis(Vector3.RIGHT, 1.0), Vector3(-0.016, 0.304, -0.066)))
	for ring in 2:
		for j in 8:
			var a := TAU * (j + 0.5 * ring) / 8.0
			var l := 0.060 - 0.016 * ring
			k.push(k.at(Vector3(0, 0.004 * ring, 0), a))
			k.face("c.tes.petal", PackedVector3Array([Vector3(-0.005, 0.002, 0.005), Vector3(-0.016, 0.012, l * 0.55), Vector3(-0.008, 0.017, l), Vector3(0.008, 0.017, l), Vector3(0.016, 0.012, l * 0.55), Vector3(0.005, 0.002, 0.005)]), Vector3(0, 0.95, -0.25).normalized())
			k.pop()
	k.ball("m.gilt", Vector3(0, 0.010, 0), 0.0115, 10, 0.7)
	k.pop()
	P.light_butter(k, Vector3(0.20, 0.0, -0.13), 0.3, 0.8)


static func _cords(k: Kit) -> void:
	var bare := 11
	for j in 17:
		var x := 17.9 + 0.54 * j
		var top := 2.62
		var s := j if j < bare else j - 1
		if j != bare:
			k.push(k.at(Vector3(x, top + 0.10, -7.0)))
			k.put(P.sigil(k, s, "m.terra", true), Transform3D(Basis.from_scale(Vector3(0.27, 0.27, 0.6)), Vector3.ZERO))
			k.pop()
		k.lathe_z("m.brassd", Vector3(x, top - 0.12, -7.0), 0.030, 0.020, 16)
		var worn := j == bare
		var y1 := 1.18 + 0.05 * sin(j * 2.7)
		k.tube("c.maro" if not worn else "m.rope", PackedVector3Array([Vector3(x, top - 0.12, -6.985), Vector3(x, top - 0.20, -6.955), Vector3(x + 0.004 * sin(j * 1.7), y1 + 0.16, -6.955)]), 0.0085, 7)
		k.lathe_at("c.maro" if not worn else "m.rope", Vector2(x + 0.004 * sin(j * 1.7), -6.955), PackedVector2Array([V(0.0, y1 + 0.17), V(0.020, y1 + 0.155), V(0.020, y1 + 0.135), V(0.012, y1 + 0.125), V(0.020, y1 + 0.09), V(0.026, y1), V(0.0, y1 + 0.004)]), 12)


# ------------------------------------------------------------------ doors
static func _near(z: Variant, xf: Transform3D, w: float, st: Dictionary, dt: float) -> bool:
	var host: Node = z.host
	var lp: Vector3 = (z.transform * xf).affine_inverse() * (host.call("eye_feet") as Vector3)
	st["look"] = float(st["look"]) - dt
	if float(st["look"]) <= 0.0:
		st["look"] = 0.22
		st["folk"] = host.call("someone_near", z.transform * xf, w * 0.5 + 0.5, 2.0)
	return bool(st["folk"]) or absf(lp.x) < w * 0.5 + 0.7 and absf(lp.z) < 2.1 and lp.y > -1.0 and lp.y < 2.6


## two leaves under a curved head: they open one way only, into the room at +z, where there is space for a head like that (as the Reading Room's)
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


## the hall's own felt goes on over the door, and draws itself back
static func _felt(z: Variant, name: String, xf: Transform3D, w: float, h: float) -> void:
	var halves: Array = []
	for s: float in [-1.0, 1.0]:
		var q := Kit.new()
		_drape(q, Vector2(0, 0), Vector2(-s * (w * 0.5 + 0.13), 0), Vector2(0, 1), 0.03, h, 2.0 + s)
		_drape(q, Vector2(0, 0), Vector2(-s * (w * 0.5 + 0.13), 0), Vector2(0, -1), 0.03, h, 2.4 + s, "c.tes.felt", -0.9)
		halves.append(z.mover("%s%s" % [name, "LR"[int(s > 0.0)]], q, xf * Transform3D(Basis.IDENTITY, Vector3(s * (w * 0.5 + 0.12), 0, 0.02)), false))
	var st := {"look": 0.0, "folk": false, "held": 0.0, "open": 0.0}
	z.tick(func(dt: float) -> void:
		if _near(z, xf, w, st, dt):
			st["held"] = 1.4
		st["held"] = maxf(0.0, float(st["held"]) - dt)
		var was: float = st["open"]
		var now := move_toward(was, 1.0 if float(st["held"]) > 0.0 else 0.0, dt * 0.95)
		if now == was:
			return
		if was == 0.0:
			(z.host as Node).call("sound", "cloth", z.transform * xf.origin, 0.4)
		st["open"] = now
		var e := now * now * (3.0 - 2.0 * now)
		for i in 2:
			var s := -1.0 if i == 0 else 1.0
			(halves[i] as Node3D).transform = xf * Transform3D(Basis.from_scale(Vector3(lerpf(1.0, 0.20, e), 1.0, lerpf(1.0, 1.25, e))), Vector3(s * (w * 0.5 + 0.12), 0, 0.02)))


static func _doors(k: Kit, z: Variant) -> void:
	var mid := Vector2(-10.4, -12.3)
	M.band(k, "m.tes.oak", M.Flat.new(Vector2(B0.x, B0.y), Vector2(B0.x, B1.y), mid), HAL, 0.0, 0.15, -0.045, 0.0)
	_gate(z, "tes.door", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(B0.x, 0, -14.0)), 2.6, 3.3, 1.75, "m.tes.oak", "m.brassd")
	_felt(z, "tes.felt", Transform3D(Basis.IDENTITY, Vector3(-10.0, 0, ZN + 0.02)), 1.8, 2.44)
	P.door(z, "tes.sec", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(15.0, 0, 1.0)), 1.2, 2.4, {"one": true, "key": "m.tes.oak", "strap": "m.brassd", "ring": 3, "name": "the Secretary's door", "sound": 0.3,
		"no": ["The Secretary's door", "A voice, not loud: \"Is it a letter?\"\n\nIt waits. Then the pen goes on."]})


# ------------------------------------------------------------------ light
const TALLOW := Color(1.0, 0.76, 0.48)
const CLEAR := Color(1.0, 0.92, 0.78)
const DAY := Color(0.95, 0.96, 0.98)
const PALE := Color(1.0, 0.965, 0.90)


static func _light(k: Kit, _m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	host.call("with_day", "p.sky", "up", 1.0, 0.02)
	# seen
	var c := Vector3(DESK[0].x, 0, DESK[0].y)
	z.spot(c + Vector3(0, 2.36, 0), c, CLEAR, 4.6, 6.5, 51.0, {"att": 0.9, "edge": 0.7, "shadow": true, "fog": 1.2, "size": 0.04})
	z.omni(c + Vector3(0, 2.62, 0), CLEAR, 1.5, 2.3, {"att": 0.9, "fog": 0.3, "gi": 0.0})
	# said
	c = Vector3(DESK[1].x, 0, DESK[1].y)
	z.omni(c + Vector3(0, 1.86, 0), TALLOW, 2.6, 5.6, {"att": 1.3, "fog": 0.9, "shadow": true})
	z.omni(c + Vector3(0, 2.75, 0), TALLOW, 0.9, 2.0, {"att": 0.9, "fog": 0.0, "gi": 0.0})
	# inferred: what comes through the paper
	c = Vector3(DESK[2].x, 0, DESK[2].y)
	z.omni(c + Vector3(0, 1.45, 0), Color(1.0, 0.64, 0.34), 1.5, 4.6, {"att": 1.2, "fog": 0.7})
	# (and what the pools give back to the vault: the floor is pale, and it is the only thing in here that is)
	# (as far as the haunches over the walls: where a lamp's reach ends in the open, the vault stops at a black edge)
	for q: Array in [[DESK[0], CLEAR, 0.32, 17.0], [DESK[1], TALLOW, 0.205, 17.0], [DESK[2], Color(1.0, 0.66, 0.38), 0.15, 15.0]]:
		var d: Vector2 = q[0]
		z.area(Vector3(d.x, 0.06, d.y), Vector3.UP, 4.4, 4.4, q[1], q[2], q[3], {"att": 0.7, "fog": 0.0, "spec": 0.0, "nogi": true})
	z.area(Vector3(0, 5.2, 1.0), Vector3.DOWN, 22.0, 11.0, Color(1.0, 0.84, 0.70), 0.034, 9.0, {"att": 0.5, "fog": 0.0, "spec": 0.0, "nogi": true})
	# the book by the west wall
	z.omni(Vector3(-13.0, 1.66, 4.0), TALLOW, 0.95, 4.6, {"att": 1.35, "fog": 0.5, "shadow": false, "gi": 0.0})
	# (and what the backs of eight hundred books give back of it, up and down the row)
	for q: float in [8.6, -1.4]:
		z.omni(Vector3(-12.3, 1.2, q), TALLOW, 0.34, 6.5, {"att": 0.7, "fog": 0.0, "spec": 0.0, "shadow": false, "gi": 0.0})
	# the bench
	z.lit(z.area(Vector3(-3.09, SKY - 0.1, -12.3), Vector3.DOWN, 0.68, 2.6, DAY, 5.0, 9.0, {"att": 0.8, "fog": 0.2, "spec": 0.0}), "day", 0.012)
	z.lit(z.area(Vector3(-3.35, 2.05, -12.3), Vector3.LEFT, 1.5, 2.0, DAY, 1.3, 9.0, {"att": 1.1, "fog": 0.5, "spec": 0.2, "shadow": true, "casts": Kit.STANDS, "size": 0.5, "blur": 2.4}), "day", 0.012)
	k.put(_lant(k, 1.45, 0.14, 0.32), k.at(Vector3(-13.2, 4.13, -12.3)))
	# (0.3 under its lantern: any nearer and it stands in the lantern's own voxel, and nothing in the room gives any of its light back)
	z.omni(Vector3(-13.2, 2.06, -12.3), TALLOW, 1.4, 9.5, {"att": 1.3, "fog": 0.5, "shadow": true, "cube": true})
	z.omni(Vector3(-6.3, 0.95, -10.0), Color(1.0, 0.56, 0.28), 0.9, 3.4, {"att": 1.3, "fog": 0.3, "gi": 0.0})
	# the Secretary's
	z.lit(z.area(Vector3(29.35, SKY - 0.1, 0), Vector3.DOWN, 1.2, 13.6, PALE, 3.0, 4.4, {"att": 0.6, "fog": 0.0, "spec": 0.0}), "day", 0.012)
	z.lit(z.area(Vector3(28.95, 4.74, 0), Vector3(0.62, -1.0, 0), 13.4, 0.8, PALE, 2.5, 7.5, {"att": 0.85, "fog": 0.30, "spec": 0.05, "shadow": true, "size": 0.3, "blur": 1.8, "nbias": 2.4}), "day", 0.012)      # (it falls so steeply that a pigeonhole has only its sill in it)
	z.lit(z.area(Vector3(28.40, 4.62, 0), Vector3(-0.85, -1.0, 0), 13.0, 0.7, PALE, 1.15, 12.0, {"att": 0.9, "fog": 0.0, "spec": 0.05, "nogi": true, "shadow": true, "size": 0.6, "blur": 2.6, "nbias": 2.4}), "day", 0.0)
	k.put(_lant(k, 1.75, 0.15, 0.36), k.at(Vector3(20.8, rise(20.8), 1.4)))
	z.lit(z.omni(Vector3(20.8, rise(20.8) - 2.38, 1.4), TALLOW, 2.6, 13.0, {"att": 1.3, "fog": 0.5, "shadow": true, "cube": true}), "night", 0.30)      # (as far as the bell cords: with a shorter reach a third of the room was black by night)
	z.lit(z.omni(Vector3(25.3, 1.25, -0.72), TALLOW, 1.9, 4.2, {"att": 1.2, "fog": 0.3, "shadow": false, "gi": 0.5}), "night", 0.35)      # (over a red rug)
	z.lit(z.omni(Vector3(20.75, 1.25, 4.8), TALLOW, 1.9, 4.2, {"att": 1.2, "fog": 0.3, "shadow": false}), "night", 0.35)
	z.lit(z.omni(Vector3(EX + 0.17, 1.62, 0.20), Color(1.0, 0.68, 0.38), 1.7, 3.6, {"att": 1.1, "fog": 0.4, "shadow": true, "gi": 0.0}), "night", 0.12)
	# one box round it all (as the House of Forms has it): a face goes through all three rooms, and takes light from two boxes at the most
	z.bounce(Vector3(6.5, 4.1, -3.3), Vector3(48.4, 9.0, 25.6), {"energy": 1.45, "prop": 0.62, "sub": VoxelGI.SUBDIV_256, "without": ["c.rug", "p.oil", "m.brassl", "m.brassd", "glass", "m.bulb"]})
	Rd.thin(z, ["lant_"])
	Rd.fine(z, 0.40, 2.0, Rect2(-14.0, -7.0, 28.0, 16.0))      # (no day ever comes into the hall)
	z.probe(Vector3(0, 3.2, 1.0), Vector3(28.0, 7.7, 16.0), {"far": 32.0, "off": Vector3(-4.0, -1.2, 1.0)})
	z.probe(Vector3(-10.4, 2.0, -12.3), Vector3(12.8, 4.3, 6.6), {"far": 14.0})
	z.probe(Vector3(23.0, 2.6, 0), Vector3(14.0, 5.2, 14.0), {"far": 18.0})

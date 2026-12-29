extends RefCounted
## THE ASSEMBLY (PLAN.md section 4): a brick drum thirty-four metres across, and in the middle of it a day's sand coming down on a thread of light. Seven hundred and forty
## sit round it, morning and night. There is one lamp: the light that the sun-turner throws through the ring of lenses round the hanging glass, which narrows as it falls, and goes
## down the hole in the floor with the sand.
##   Who looks straight up sees what is on every door in the house: a wheel of eight spokes with a glass in the middle of it.
##   The floor is the same wheel: eight ways between the cushions.
## The zone's origin is the middle of the floor. North (-z) is the way in; azimuths are degrees from there, eastward. ls_stairs.gd's `turn(az)` is a frame whose -z looks out
## along an azimuth, so what stands in it at (0, y, -r) faces the middle.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const S := preload("res://longsong/ls_stairs.gd")
const LsMats := preload("res://longsong/ls_mats.gd")

const R := 17.0                        # the drum, within
const RB := 18.8                       # ... its back: the Upper Round's inner wall
const RG := 23.6                       # the Upper Round's outer wall
const RO := 24.6
const HUB := 4.42                      # the floor's hub, which is laid in wedges
const WELL := 0.95
const KERB := 1.42
const SEAT := 0.46                     # the bench round the wall
const SEATD := 0.65
const G := 9.0                         # the Upper Round's floor
const GH := 5.4
const SP := 16.0                       # where the cone springs
const VA := 0.0368                     # the cone's inside is the parabola y = TIP - VA r2
const TIP := 26.63
const RC := 3.40                       # the hole in it, where the glass hangs
const CR := 26.6                       # the crown's floor
const LENS := 26.12
const EYE := Vector3(0, 13.1, -24.6)
const ROWS := [3, 4, 6, 7, 8, 9, 11, 12, 13, 15]      # cushions between two ways, from the hub outward: 88; eight times that, less the four that would stand in the great door's way, is 700
const ROW0 := 4.90
const PITCH := 1.13
const NONE := [0, 5, 6, 13, 23]        # the hooks that have nothing on them (of 24, with the sun from the great door)

const NOTES := [
	{"kind": "look", "id": "jars", "name": "Jars in the wall", "say": "Look at the wall", "sub": "It is full of mouths", "p": Vector3(4.55, 2.6, -15.9), "reach": 4.2, "toward": Vector3(4.9, 3.6, -16.7), "wide": 2.4, "like": "as_jar", "seek": Vector3(4.5, 3.62, -16.73), "r": 1.3,
		"title": "Seven hundred and forty", "text": "Clay jars, laid in the brick with their mouths to the room: one for every seat. They drink the echo.\n\nWhat is said in here is said once."},
	{"kind": "look", "id": "wax", "name": "A jar that has been stopped", "say": "Look at the one that is shut", "sub": "Wax, and a thumb", "p": Vector3(-15.0, 2.3, 4.0), "reach": 3.4, "toward": Vector3(-16.73, 2.62, 4.6), "wide": 0.9, "box": [-16.95, 2.45, 4.35, -16.55, 2.80, 4.85],
		"title": "Shut", "text": "This one has been stopped with wax, and pressed flat with a thumb. The dust on the wax is sixty years deep.\n\nWhoever sits under it has not needed it since."},
	{"kind": "look", "id": "hook", "name": "An empty hook", "say": "Look at the hook", "sub": "Nothing hangs on it now", "p": Vector3(15.6, 2.6, 2.05), "reach": 4.6, "toward": Vector3(16.4, 6.6, 2.15), "wide": 1.0, "box": [16.2, 2.7, 1.8, 16.75, 7.3, 2.45],
		"title": "One that hung here", "text": "Under the hook the brick is paler, in the shape of a banner.\n\nThere are nineteen banners in this room, and four places like this."},
	{"kind": "look", "id": "never", "name": "A hook by the great door", "say": "Look at the last hook", "sub": "It shines", "p": Vector3(-2.05, 2.6, -15.6), "reach": 4.6, "toward": Vector3(-2.15, 6.6, -16.4), "wide": 1.0, "like": "as_hook", "seek": Vector3(-2.17, 7.05, -16.5), "r": 0.5,
		"title": "Nothing yet", "text": "The brick under this one is the same colour all the way down.\n\nIt is polished with the others, once a year, by whoever polishes them."},
	{"kind": "look", "id": "inner", "name": "The innermost cushions", "say": "Look at the first row", "sub": "Saffron, and a good deal smaller in the seat", "p": Vector3(1.9, 0.6, -4.7), "reach": 2.6, "toward": Vector3(2.4, 0.1, -4.3), "wide": 1.2, "like": "cush", "seek": Vector3(2.6, 0.0, -4.15), "r": 1.1,
		"title": "Twenty-four", "text": "The row next to the light belongs to the novices. It is the warmest, and somebody can always see whether they are awake.\n\nThe Abbot sits where there is room."},
	{"kind": "look", "id": "undyed", "name": "Undyed cushions", "say": "Look at the pale ones", "sub": "Nearest to the great door", "p": Vector3(3.4, 0.5, -13.6), "reach": 2.8, "toward": Vector3(4.2, 0.1, -13.3), "wide": 1.2, "like": "cush", "seek": Vector3(4.3, 0.0, -13.3), "r": 1.3,
		"title": "For whoever comes", "text": "These are for visitors. They are beaten on the same day as the others, with the same stick.\n\nOne may leave when one likes. It is noticed that people like to about twenty minutes in."},
	{"kind": "look", "id": "close", "name": "Two cushions", "say": "Look at these two", "sub": "In the last row", "p": Vector3(-11.6, 0.5, 9.4), "reach": 2.6, "toward": Vector3(-11.75, 0.1, 9.45), "wide": 0.8, "like": "cush", "seek": Vector3(-11.8, 0.0, 9.4), "r": 0.6,
		"title": "Less than a hand", "text": "There is a hand's breadth between one cushion and the next, everywhere but here."},
	{"kind": "look", "id": "line", "name": "A line of brass", "say": "Look along the line", "sub": "It has strokes across it, one to a day", "p": Vector3(0.0, 0.3, 6.6), "reach": 2.6, "toward": Vector3(0.0, 0.0, 6.9), "plate": [-0.24, 0.02, 1.6, 0.24, 17.6],
		"title": "The Halving", "text": "At noon the sun comes through a hole in the wall upstairs, and its disc crosses this line. Where it crosses is the date.\n\nIn summer it does not get as far as the floor. In winter it goes out by that door."},
	{"kind": "look", "id": "tea", "name": "A copper with a tap", "say": "Look at the copper", "sub": "It is never quite cold", "p": Vector3(11.4, 1.3, -11.4), "reach": 2.6, "toward": Vector3(11.8, 1.2, -11.8), "wide": 1.0, "like": "as_vat", "seek": Vector3(11.75, 0.95, -11.75), "r": 0.9,
		"title": "Four coppers", "text": "Two hundred and sixty kilograms of tea at an Opening, and a hundred and eleven of tsampa. It is carried round. Nobody gets up.\n\nThe last row is served first. They have the draught."},
	{"kind": "read", "id": "desk", "name": "The Hearing", "say": "Read what is on the desk", "sub": "This week's, in seven leaves", "p": Vector3(-2.86, 1.05, 1.65), "reach": 2.2, "toward": Vector3(-2.86, 0.8, 1.65), "wide": 0.8, "box": [-3.2, 0.62, 1.3, -2.5, 1.02, 2.0],
		"title": "The Hearing", "pages": [
			"Manḍē. A salt carrier, of the southern road.\n\nSeen: a light, standing in the pass. Seen: the same light behind me.\nSaid, by my brother: there was no light.\n\nMy brother was carrying the lamp.",
			"The second day. A midwife, of Nyima.\n\nSeen: a child born with its eyes open. It looked at each of us in turn, and then once more.\n\nThere were five of us. It looked six times.",
			"The third day. A roofer, of Voth, who asks that it be read quickly.\n\nSeen: nothing. Said, by the soldiers: that I had seen it.\n\nI put my name to that. I left the same night. I have walked for two years to say that I saw nothing.",
			"The fourth day. No Hearing. The room is sat in instead.",
			"The fifth day. A child, of Tsomo, nine years old.\n\nSeen: my goat, on the far side of the lake. Seen: my goat, on this side.\nInferred: two goats.\n\nWe have one. We have asked everybody.",
			"The sixth day. A captain of the Ring Sea, in his own words, less some.\n\nSeen: an island. Said, by the chart: an island. Seen, next morning: no island.\n\nThe chart was right the day before, and I will not have it blamed.",
			"Sanḍē. A woman who gave no place.\n\nSeen: my husband, coming up the path as he always did.\n\nThat is the whole of it. I wanted it written down that he was seen."]},
	{"kind": "look", "id": "joints", "name": "The floor round the well", "say": "Look at the joints", "sub": "Brass, in wedges", "p": Vector3(3.2, 0.3, -0.4), "reach": 2.0, "toward": Vector3(2.9, 0.0, 0.3), "wide": 0.8, "plate": [1.5, 0.02, -2.0, 4.3, 2.2],
		"title": "Sixteen and sixteen", "text": "On this side of the well the brass between the stones is worn round. On the other side it is as sharp as when it was laid."},
	{"kind": "look", "id": "eye", "name": "A hole in the wall", "say": "Look at the hole", "sub": "As wide as two hands", "p": Vector3(0.0, 10.9, -22.6), "reach": 4.0, "toward": Vector3(0.0, 13.1, -24.1), "wide": 1.0, "box": [-0.6, 12.5, -24.3, 0.6, 13.7, -23.6],
		"title": "The eye", "text": "A plate of brass with a hole in it. The sun has been coming in by it for eight hundred years.\n\nIt has not worn it at all."},
	{"kind": "look", "id": "summer", "name": "A stroke in the floor", "say": "Look at the stroke", "sub": "The last one there is, on this side", "p": Vector3(0.0, 9.4, -20.6), "reach": 2.6, "toward": Vector3(0.0, 9.0, -21.26), "plate": [-0.5, 9.02, -21.5, 0.5, -21.0],
		"title": "The longest day", "text": "The disc comes as far as this, and stands for a moment, and goes back.\n\nSomebody has always put a cup of water here for it."},
	{"kind": "look", "id": "below", "name": "Glass in the floor", "say": "Look at the glass", "sub": "Green, and as thick as a hand", "p": Vector3(14.7, 9.4, 14.7), "reach": 2.4, "toward": Vector3(15.0, 9.0, 15.0), "wide": 1.0, "plate": [14.0, 9.03, 14.0, 16.0, 16.0],
		"title": "How the day gets down", "text": "There is one of these over each of the eight doors of the Round. There are no windows down there.\n\nOne is asked to walk round them. It gets dark, below, when somebody stops to think."},
	{"kind": "look", "id": "paws", "name": "A brick with feet in it", "say": "Look at this brick", "sub": "It was walked on", "p": Vector3(14.6, 15.4, 13.2), "reach": 2.6, "toward": Vector3(13.6, 15.4, 12.5), "wide": 0.8, "box": [13.55, 15.05, 12.35, 14.05, 15.65, 12.95],
		"title": "Before it was fired", "text": "A cat went over it while it was wet, eight hundred years ago. Four steps, and then a place where it stood on three.\n\nIt turned round here."},
	{"kind": "look", "id": "names", "name": "The back of the vault", "say": "Look at the brick", "sub": "There is a name scratched on it", "p": Vector3(1.15, 24.2, 11.4), "reach": 2.6, "toward": Vector3(1.9, 22.7, 10.9), "wide": 1.0, "box": [1.2, 22.3, 10.3, 2.2, 22.95, 11.2],
		"title": "Drawn by lot", "text": "One brick is gilded every year, on the side that shows. On this side it has a name: somebody who died that year. It is drawn by lot.\n\nThere are no titles. There are two cooks here, side by side."},
	{"kind": "look", "id": "hands", "name": "The last course", "say": "Look at the mortar", "sub": "Hands", "p": Vector3(-0.9, 27.1, 6.6), "reach": 2.4, "toward": Vector3(-0.95, 26.95, 5.88), "wide": 0.8, "box": [-1.42, 26.70, 5.70, -0.50, 27.20, 5.96],
		"title": "Where nobody would look", "text": "When the ring was closed, every mason who had worked on it set one hand in the mortar.\n\nOne of them did it twice, or had six fingers."},
	{"kind": "look", "id": "sieve", "name": "A sieve and a tray", "say": "Look at the tray", "sub": "What the sieve kept", "p": Vector3(-3.2, 27.7, 3.2), "reach": 2.2, "toward": Vector3(-3.55, 27.5, 3.55), "wide": 0.9, "box": [-4.1, 27.35, 3.0, -3.0, 27.75, 4.1],
		"title": "What was in the day", "text": "A bead. The tooth of a comb. Eleven hairs, grey. The fingertip of a glove, the left.\n\nIt all goes down again tomorrow. It is not ours."},
	{"kind": "look", "id": "turner", "name": "The sun-turner", "say": "Look at the works", "sub": "It turns a mirror after the sun", "p": Vector3(4.2, 27.9, 0.0), "reach": 2.4, "toward": Vector3(5.1, 28.0, 0.0), "wide": 1.0, "box": [4.75, 26.8, -0.6, 5.55, 29.0, 0.6],
		"title": "A tooth at a time", "text": "All day it follows the sun, and all night it goes back to meet it.\n\nThrough the Dark it goes on turning, after something nobody can see. It has not been wrong yet about where that would be."},
	{"kind": "read", "id": "slate", "name": "A slate", "say": "Read the slate", "sub": "By the door, in chalk", "p": Vector3(1.6, 28.1, 4.5), "reach": 2.4, "toward": Vector3(1.75, 28.1, 5.1), "wide": 0.8, "box": [1.35, 27.75, 4.95, 2.15, 28.5, 5.4],
		"title": "Carried up", "pages": ["Carried up: eighteen.\nPoured: eighteen, the last not full.\nThe turner oiled. The north glass wiped, both sides.\n\nOne pigeon let out. It did not want to go."]},
]
const HOLDS := [
	{"is": "press", "id": "ass.lost", "p": Vector3(-13.55, 9.0, 18.9), "yaw": 144.4, "w": 1.1, "d": 0.42, "h": 1.75, "name": "Found among the cushions", "sub": "Kept for a year and a day", "says": "Beads, mostly. A slip of paper folded very small. Eleven gloves, and all of them left ones.",
		"in": [{"name": "The upper shelf", "sub": "Things people held on to until they forgot to", "with": [["beads", 2], ["slip", 1]]}, {"name": "The lower shelf", "sub": "Things they sat on", "with": [["chip", 1], ["honey", 1]]}]},
	{"is": "casket", "id": "ass.pens", "p": Vector3(-3.25, 0.0, 2.35), "yaw": 60.0, "w": 0.50, "d": 0.36, "h": 0.20, "name": "The reader's box", "sub": "For after the Hearing", "says": "A pen, ink, and lozenges for the throat. The reader may not change a word. The reader may cough.",
		"in": [{"name": "In the box", "sub": "", "with": [["pen", 1], ["ink", 1], ["slip", 1]]}]},
	{"is": "coffer", "id": "ass.turner", "p": Vector3(4.55, 26.6, 2.15), "yaw": -115.0, "w": 0.8, "d": 0.42, "h": 0.46, "name": "The turner's coffer", "sub": "Oil, and patience", "says": "Whoever sits up here all day has a cushion, a rug, and one book, which is about fishing.",
		"in": [{"name": "Under the rug", "sub": "", "with": [["lens", 1], ["gear", 2], ["apricots", 1]]}]},
]
const LIES := [["bowl", 11.35, 0.957, -12.55, 30.0, "It has been put down for a moment, some time ago", 1], ["butter", -11.385, 0.957, -12.585, 10.0, "For the tea", 1], ["lamp", -23.152, 9.457, 2.342, 0.0, "Trimmed, for tonight", 1]]
const LINES := {"stairb": ["Chain"]}
const HINTS := {
	"Look straight up": {"kind": "look", "id": "up", "name": "The well-head", "sub": "Everything in the room is round it"},
	"Look down after it": {"kind": "look", "id": "down", "name": "The well-head", "sub": "It goes on down"},
	"Shut the lid": {"kind": "use", "id": "lid", "name": "A lever at the well", "sub": "Eight leaves of bronze, on one spring"},
	"Sit until the next bell": {"kind": "use", "id": "sit", "name": "A cushion for whoever comes", "sub": "It has been sat on by better people"},
	"Strike the gong": {"kind": "use", "id": "gong", "name": "The noon gong", "sub": "One stroke a day"},
	"Blow the horn": {"kind": "use", "id": "horn", "name": "A horn, longer than its player", "sub": "For the Opening and the Closing"},
	"Put an ear to the wall": {"kind": "use", "id": "ear", "name": "The wall of the Upper Round", "sub": "It is worn, at the height of a head"},
	"Let the stair down": {"kind": "use", "id": "stair", "name": "Sixteen stones", "sub": "They are not laid in anything"},
	"Look down the glass": {"kind": "look", "id": "level", "name": "The mouth of the glass", "sub": "There are scratches on it"},
	"Pour it in": {"kind": "use", "id": "pour", "name": "The mouth of the glass", "sub": "This is where the day goes in"},
}


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	if (m.get("added") as Dictionary).has("as.floor"):
		return
	var f := ShaderMaterial.new()
	f.shader = load("res://longsong/shaders/ls_rings.gdshader")
	for q: Array in [["alb", "stone.basalt.polished", "albedo"], ["rgh", "stone.basalt.polished", "roughness"], ["alb2", "stone.chiselled", "albedo"], ["rgh2", "stone.chiselled", "roughness"]]:
		f.set_shader_parameter(q[0], m.call("tex", q[1], q[2]))
	f.set_shader_parameter("tint", Vector3(1.25, 1.15, 1.05))
	f.set_shader_parameter("tint2", Vector3(0.62, 0.55, 0.46))
	m.call("add", "as.floor", {"mat": f, "gi": Color(0.10, 0.085, 0.07)})
	var l := ShaderMaterial.new()
	l.shader = load("res://longsong/shaders/ls_lens.gdshader")
	m.call("add", "as.lens", {"mat": l, "cast": false, "lit": 1.0, "gi": Color(0.4, 0.4, 0.4)})
	var u := ShaderMaterial.new()      # ... from above, where one looks through it at the hall
	u.shader = load("res://longsong/shaders/ls_lensup.gdshader")
	m.call("add", "as.lensup", {"mat": u, "cast": false, "lit": 1.0, "gi": Color(0.3, 0.3, 0.3)})
	LsMats.variant(m, "m.thread", "as.thread", {"lit": Vector3(3.4, 3.2, 2.8)})      # (what is above the lid does not go out when the lid is shut)
	LsMats.variant(m, "m.brick", "as.attic", {"gain": 0.46, "sat": 0.55})      # (behind the vault: smoked)
	LsMats.variant(m, "p.pane", "as.lip", {"day": 1.0, "energy": 2.6, "glow": Vector3(1.0, 0.80, 0.46), "skin": Vector3(0.50, 0.35, 0.13), "lattice": 0.0, "ribs": 0.0})      # the brass that catches the edge of it
	((m.get("added") as Dictionary)["as.lip"] as Dictionary)["e"] = 0.0
	LsMats.variant(m, "p.bone", "as.paper", {"day": 1.0, "energy": 2.6, "glow": Vector3(1.0, 0.76, 0.46)})
	((m.get("added") as Dictionary)["as.paper"] as Dictionary)["e"] = 0.0
	LsMats.variant(m, "m.brick", "as.ghost", {"gain": 1.02, "sat": 0.5, "macro_k": 0.2})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(0, 0.1, -16.2), 180.0])
	_floor(k, z)
	_trap(z)
	_drum(k, m)
	_jars(k)
	_banners(k, m)
	_cushions(k)
	_counters(k)
	_desk(k)
	_upper(k, m)
	_round(k, z)
	_cone(k)
	_glass(k)
	_attic(k, z)
	_crown(k, z)
	_well(k, z)
	_line(k)
	_eye(k)
	_doors(k, z)
	_light(k, m, z)
	_night(k, z)
	_things(z)


static func _pol(r: float, az: float, y := 0.0) -> Vector3:
	return S.pol(r, az, y)


static func drum_run(step := 3.75) -> M.Bow:
	return M.Bow.new(Vector2.ZERO, R, -7.5, 352.5, true, step)


static func shell(r: float) -> float:      # the cone's inside
	return TIP - VA * r * r


# ------------------------------------------------------------------ the floor
static func _floor(k: Kit, _z: Node3D) -> void:
	k.band("as.floor", P._disc(R + 0.02, 192), P._disc(HUB, 192), 0.0)
	# the hub: two landings and two half rings of wedges, one of which is not what it looks like (_trap)
	for q: Vector2 in [Vector2(-29.5, 29.5), Vector2(150.5, 209.5), Vector2(209.5, 330.5)]:
		k.flat("as.floor", S.sector(KERB - 0.02, HUB, q.x, q.y, ceili((q.y - q.x) / 3.78)), 0.0)
	for j in 24:
		var a := 15.0 * j - 7.5
		_deck(k, HUB, R + 0.96, a, a + 15.0, 0.0, 0.5)
	for i in 16:
		_deck(k, KERB - 0.1, HUB, 150.5 + 14.94 * i, 150.5 + 14.94 * (i + 1), 0.0, 0.4)


# ------------------------------------------------------------------ the drum
static func door(j: int) -> Dictionary:
	return {"az": 15.0 * j, "w": 3.6 if j == 0 else 2.4, "h": 5.4 if j == 0 else 4.4, "y": 0.0, "rise": 3.4 if j == 0 else 2.8, "rev": "m.lime"}


static func blind(j: int) -> Dictionary:
	return {"az": 15.0 * j, "w": 3.1, "y": SEAT, "h": 6.3, "rise": 3.7, "deep": 0.32, "fill": "m.brickr", "fill_d": 0.32, "shut": true, "rev": "m.brick"}


static func _drum(k: Kit, _m: RefCounted) -> void:
	var run := drum_run()
	var ops: Array = []
	var gaps: Array = []
	for j in 24:
		if j % 6 == 0:
			ops.append(door(j))
			var hw: float = float(door(j)["w"]) * 0.5
			gaps.append(Vector2(run.at(15.0 * j) - hw, run.at(15.0 * j) + hw))
		else:
			ops.append(blind(j))
	M.wall(k, "m.brick", run, 0.9, 0.0, 8.3, ops, {"revkey": "m.lime", "sillkey": "m.hone"})
	for j in 24:
		var op: Dictionary = ops[j]
		if j % 6 == 0:
			M.band(k, "m.terra", run, op, 0.0, 0.14, -0.08, 0.0)
			if j > 0:
				M.band(k, "m.black", run, op, 0.14, 0.40, -0.03, 0.0)
				M.band(k, "m.terra", run, op, 0.40, 0.48, -0.06, 0.0)
		else:
			M.band(k, "m.brickr", run, op, 0.0, 0.12, -0.045, 0.0)
	# ... its last courses, cut over the great door for the sun
	var cut := rad_to_deg(0.45 / R)
	var ring := M.Bow.new(Vector2.ZERO, R, cut, 360.0 - cut, true, 3.75)
	M.wall(k, "m.brick", ring, 0.9, 8.3, G, [], {"solid": false})
	var n := S.turn(0.0) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -R))
	k.push(n)
	k.quad("m.brass", Vector3(-0.45, 8.3, 0), Vector3(0.45, 8.3, 0), Vector3(0.45, 8.3, -0.9), Vector3(-0.45, 8.3, -0.9), Vector3.UP)
	k.quad("m.brass", Vector3(-0.45, 8.3, -0.9), Vector3(0.45, 8.3, -0.9), Vector3(0.45, G, -0.9), Vector3(-0.45, G, -0.9), Vector3.BACK)
	for e: float in [-1.0, 1.0]:
		k.quad("m.brass", Vector3(e * 0.45, 8.3, 0.5), Vector3(e * 0.45, 8.3, -0.9), Vector3(e * 0.45, G, -0.9), Vector3(e * 0.45, G, 0.5), Vector3(-e, 0, 0))
	k.pop()
	# the bench, the band of signs, the cornice
	P.mould(k, "m.hone", run, 0.0, PackedVector2Array([Vector2(SEATD - 0.04, 0), Vector2(SEATD - 0.04, 0.36), Vector2(SEATD, 0.40), Vector2(SEATD, SEAT), Vector2(0, SEAT)]), gaps)
	P.strip(k, "m.glyphs", run, 7.05, 7.95, 0.03)
	for y: float in [7.02, 7.95]:
		P.strip(k, "m.terra", run, y - 0.03, y + 0.05, 0.05)
	var c := R * deg_to_rad(cut)
	P.mould(k, "m.terra", run, 8.05, P.cornice(0.95, 0.55), [Vector2(run.at(0.0) - c, run.at(0.0) + c)])
	for j in 24:
		if j % 6 != 0:
			k.push(S.turn(15.0 * j))
			k.sol_box(-2.2, 0.0, -R, 2.2, SEAT, -R + SEATD)
			k.pop()
		else:      # (and the bench's two ends beside a door)
			var hw: float = float(door(j)["w"]) * 0.5
			for e: float in [-1.0, 1.0]:
				k.push(S.turn(15.0 * j + e * rad_to_deg((hw + 2.24) * 0.5 / R)))
				k.sol_box(-(2.24 - hw) * 0.5, 0.0, -R, (2.24 - hw) * 0.5, SEAT, -R + SEATD)
				k.pop()
	# the piers, from the bench to the cone
	var p := k.part("as_pier")
	p.bx("m.gran", -0.47, 0.0, -0.05, 0.47, 1.30, 0.46, 0.03, "bn")
	p.bx("m.brick", -0.40, 1.30, -0.05, 0.40, 7.55, 0.36, 0.05, "btn")
	p.bx("m.terra", -0.44, 7.55, -0.05, 0.44, 7.72, 0.40, 0.015, "n")
	p.bx("m.terra", -0.49, 7.72, -0.05, 0.49, 8.06, 0.46, 0.03, "nt")
	p.bx("m.gran", -0.42, G, -0.05, 0.42, G + 0.95, 0.30, 0.02, "bn")
	p.bx("m.brick", -0.34, G + 0.95, -0.05, 0.34, 14.55, 0.24, 0.05, "btn")
	p.bx("m.terra", -0.38, 14.55, -0.05, 0.38, 14.70, 0.28, 0.015, "n")
	p.bx("m.terra", -0.44, 14.70, -0.05, 0.44, 15.0, 0.36, 0.03, "nt")
	p.bx("m.brick", -0.40, 15.0, -0.05, 0.40, SP + 0.10, 0.42, 0.04, "bn")
	for j in 24:
		k.put("as_pier", S.turn(7.5 + 15.0 * j) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -R)))
		k.push(S.turn(7.5 + 15.0 * j))
		k.sol_box(-0.47, 0.0, -R, 0.47, 3.0, -R + 0.46)
		k.pop()


## a jar's mouth let into the wall, looking along +z
static func _jars(k: Kit) -> void:
	var p := k.part("as_jar", 60.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe("m.terra", PackedVector2Array([Vector2(0.092, 0.0), Vector2(0.092, 0.065), Vector2(0.115, 0.095), Vector2(0.115, 0.112), Vector2(0.098, 0.118), Vector2(0.080, 0.095), Vector2(0.072, 0.002)]), 18)
	p.lathe("m.black", PackedVector2Array([Vector2(0.074, 0.006), Vector2(0.0, 0.006)]), 12)
	p.pop()
	var wx := k.part("as_wax", 40.0)
	wx.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	wx.lathe("m.limes", PackedVector2Array([Vector2(0.084, 0.080), Vector2(0.080, 0.100), Vector2(0.055, 0.108), Vector2(0.030, 0.100), Vector2(0.0, 0.094)]), 18)
	wx.pop()
	for j in 24:
		if j % 6 == 0:
			continue
		for r in range(-3, 4):
			for q in range(maxi(-3, -r - 3), mini(3, 3 - r) + 1):
				var x := 0.385 * (q + r * 0.5)
				var f := S.turn(15.0 * j + rad_to_deg(x / (R + 0.32))) * Transform3D(Basis.IDENTITY, Vector3(0, 3.62 + 0.385 * 0.866 * r, -R - 0.32))
				k.put("as_jar", f)
				if j == 17 and r == -3 and q == 1:      # (Brother Silence's)
					k.put("as_wax", f)


static func _banners(k: Kit, m: RefCounted) -> void:
	var h := k.part("as_hook")
	h.tube("m.iron", PackedVector3Array([Vector3(0, 0.10, -0.02), Vector3(0, 0.10, 0.10), Vector3(0, 0.06, 0.15), Vector3(0, 0.0, 0.16)]), 0.014, 6, true)
	h.bx("m.iron", -0.05, 0.03, -0.01, 0.05, 0.17, 0.012, 0.004, "n")
	for j in 24:
		var f := S.turn(7.5 + 15.0 * j) * Transform3D(Basis.IDENTITY, Vector3(0, 7.05, -R + 0.36))
		k.put("as_hook", f)
		if NONE.has(j):
			if j != 23:
				k.push(f)
				k.quad("as.ghost", Vector3(-0.27, -4.3, 0.004), Vector3(0.27, -4.3, 0.004), Vector3(0.27, -0.05, 0.004), Vector3(-0.27, -0.05, 0.004), Vector3.BACK)
				k.pop()
			continue
		k.push(f)
		P.hanging(k, m, "h.saff", 0.56, 4.2, {"p": Vector3(0, -0.03, 0.13), "rod": "m.brass", "mat": {"sway": 0.012}})
		k.pop()


# ------------------------------------------------------------------ seven hundred on the floor, forty on the bench
## [where, azimuth it stands at, stuff, row, place in the row]
static func floor_seats() -> Array:
	var out: Array = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 740
	for sct in 8:
		for i in ROWS.size():
			var r := ROW0 + PITCH * i
			var n: int = ROWS[i]
			var side := rad_to_deg(asin(0.78 / r))
			var a0 := 45.0 * sct + side
			var a1 := 45.0 * (sct + 1) - side
			for c in n:
				if i >= 8 and (sct == 0 and c == 0 or sct == 7 and c == n - 1):
					continue      # (the great door is wider than a way)
				var az := lerpf(a0, a1, (c + 0.5) / n) + rng.randf_range(-0.35, 0.35) * 5.0 / r
				var rr := r + rng.randf_range(-0.03, 0.03)
				if i == 9 and sct == 5 and c == 2:      # (two that have come closer)
					az = lerpf(a0, a1, 1.5 / n) + rad_to_deg(0.47 / r)
					rr = r
				var guest := i >= 8 and (sct == 0 or sct == 7)
				out.append([_pol(rr, az, 0.0), az, "c.wool" if guest else ("c.saff" if i < 1 else "c.maro"), i, sct * 100 + c])
	return out


static func bench_seats() -> Array:
	var out: Array = []
	var t := 0
	for j in 24:
		if j % 6 == 0 or j % 6 == 3:
			continue
		var n := 3 if t % 2 == 0 else 2
		t += 1
		for c in n:
			var x := (c - (n - 1) * 0.5) * 0.92
			out.append([_pol(R - 0.16, 15.0 * j + rad_to_deg(x / R), SEAT), 15.0 * j + rad_to_deg(x / R)])
	return out


static func _cushions(k: Kit) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 741
	for q: Array in floor_seats():
		k.put(P.cushion(k, q[2], true), k.at(q[0], rng.randf() * TAU))
	var b := P.cushion(k, "c.maro", false)
	for q: Array in bench_seats():
		k.put(b, Transform3D(Basis(Vector3.UP, -deg_to_rad(q[1])), q[0]))


# ------------------------------------------------------------------ the Upper Round
static func arch(j: int) -> Dictionary:
	var o := {"az": 15.0 * j, "w": 3.1, "y": G, "h": 4.4, "rise": 3.1, "rev": "m.lime"}
	if j == 0:
		o["nosill"] = true
	return o


static func _upper(k: Kit, _m: RefCounted) -> void:
	var run := drum_run()
	var ops: Array = []
	for j in 24:
		ops.append(arch(j))
	M.wall(k, "m.brick", run, RB - R, G, SP, ops, {"back": true, "backkey": "m.lime", "revkey": "m.lime", "sillkey": "m.hone", "cap": "m.brick"})
	for j in 24:
		M.band(k, "m.terra", run, ops[j], 0.0, 0.13, -0.05, 0.0)
	P.strip(k, "m.terra", run, 14.82, 14.95, 0.05)
	P.mould(k, "m.terra", run, 15.35, P.cornice(0.65, 0.38))
	# the sill of the north bay, either side of the cut
	k.push(S.turn(0.0))
	for e: float in [-1.0, 1.0]:
		k.quad("m.hone", Vector3(e * 0.45, G + 0.004, -R), Vector3(e * 1.56, G + 0.004, -R + 0.07), Vector3(e * 1.72, G + 0.004, -RB), Vector3(e * 0.45, G + 0.004, -RB), Vector3.UP)
	k.quad("m.brass", Vector3(-0.45, G + 0.004, -R - 0.9), Vector3(0.45, G + 0.004, -R - 0.9), Vector3(0.45, G + 0.004, -RB), Vector3(-0.45, G + 0.004, -RB), Vector3.UP)
	k.pop()
	# the floor, the ceiling and its beams
	k.band("f.wood", P._disc(RG + 0.02, 96), P._disc(RB - 0.02, 96), G)
	k.flat("m.plank", S.sector(RB - 0.02, RG + 0.02, G0 + 12.5, 360.0 + G0, 88), G + GH, false)
	k.flat("m.plank", S.sector(RB - 0.02, 22.32, G0, G0 + 12.5, 5), G + GH, false)
	var bm := k.part("as_beam")
	bm.bx("m.beam", -0.13, -0.34, -RG - 0.05, 0.13, 0.02, -RB + 0.05, 0.02, "tns")
	bm.bx("m.beam", -0.10, -0.62, -RG - 0.02, 0.10, -0.34, -RG + 0.55, 0.02, "tn")
	bm.bx("m.beam", -0.10, -0.62, -RB - 0.55, 0.10, -0.34, -RB + 0.02, 0.02, "ts")
	for j in 24:
		if j != 10:      # (where a stair goes up)
			k.put("as_beam", S.turn(7.5 + 15.0 * j) * Transform3D(Basis.IDENTITY, Vector3(0, G + GH, 0)))
	for j in 24:
		var a := 15.0 * j - 7.5
		var s := PackedVector3Array()
		for r: float in [R, (RO + 0.1) / cos(deg_to_rad(7.5))]:
			for q: float in [a, a + 15.0]:
				s.append(_pol(r, q, G))
				s.append(_pol(r, q, G - 0.45))
		k.sol_hull(s)
	# the outer wall: a window to every bay but where there is a door
	var out := M.Bow.new(Vector2.ZERO, RG, -7.5, 352.5, true, 3.75)
	var w: Array = []
	for j in 24:
		if j == 0 or j == 12 or j == 18:
			continue
		w.append({"az": 15.0 * j, "w": 2.3, "y": G + 1.0, "h": 3.5, "rise": 2.5, "fill": "as.paper", "fill_d": 0.55, "net": "x.glass", "net_d": 0.48, "net_y": G + 2.2, "shut": true, "rev": "m.lime", "trim": ["m.terra", 0.10, 0.04]})
	w.append({"az": 0.0, "w": 2.0, "y": G, "h": 2.8, "rise": 1.7, "rev": "m.lime"})
	w.append({"az": 0.0, "w": 1.1, "y": 12.55, "h": 1.1, "rise": 0.55, "head": "round", "rev": "m.lime"})
	w.append({"az": 180.0, "w": 2.0, "y": G, "h": 3.0, "rise": 1.8, "rev": "m.lime"})
	w.append({"az": 270.0, "w": 1.8, "y": G, "h": 2.8, "rise": 1.7, "rev": "m.lime"})
	for q: float in [114.08, 245.92]:
		w.append({"az": q, "w": 1.1, "y": G, "h": 2.75, "rise": 1.35, "rev": "m.lime"})
	M.wall(k, "m.lime", out, RO - RG, G, G + GH, w, {"revkey": "m.lime", "sillkey": "m.hone"})
	P.mould(k, "m.beam", out, G, P.skirting(0.28, 0.04), [Vector2(out.at(-3.2), out.at(3.2)), Vector2(out.at(176.8), out.at(183.2)), Vector2(out.at(267.2), out.at(272.8)), Vector2(out.at(112.4), out.at(115.8)), Vector2(out.at(244.2), out.at(247.6))])
	var gg := [Vector2(out.at(-3.4), out.at(3.4)), Vector2(out.at(176.4), out.at(183.6)), Vector2(out.at(267.0), out.at(273.0)), Vector2(out.at(112.2), out.at(116.0)), Vector2(out.at(244.0), out.at(247.8)), Vector2(out.at(G0 - 3.0), out.at(174.7))]
	P.strip(k, "m.saff", out, G + 0.28, G + 0.96, 0.010, gg)
	P.strip(k, "m.brassl", out, G + 0.955, G + 0.985, 0.016, gg)
	P.strip(k, "m.glyphs", out, G + 4.72, G + 5.02, 0.012)
	# what keeps one from falling: hourglasses of stone, and a rail
	var bal := P.stone_glass(k, 0.80, "m.white", "m.giltm")
	for j in 24:
		var from := -1.40
		for i in 8:
			var x := from + 2.80 * i / 7.0
			if j == 0 and absf(x) < 0.55:
				continue
			k.put(bal, S.turn(15.0 * j + rad_to_deg(x / 17.32)) * Transform3D(Basis.IDENTITY, Vector3(0, G + 0.06, -17.32)))
		var seg := 1 if j > 0 else 2
		for e in seg:
			var a0 := -1.55 if j > 0 or e == 0 else 0.45
			var a1 := 1.55 if j > 0 or e == 1 else -0.45
			var lo := S.sector(17.17, 17.47, 15.0 * j + rad_to_deg(a0 / 17.32), 15.0 * j + rad_to_deg(a1 / 17.32), 4)
			k.prism("m.hone", lo, G + 0.004, G + 0.06)
			k.prism("m.hone", lo, G + 0.86, G + 0.95, {"bot": true})
		k.push(S.turn(15.0 * j))
		k.sol_box(-1.7, G, -17.50, 1.7, G + 1.35, -17.14)
		k.pop()
	k.push(S.turn(0.0))      # (over the cut, a bar)
	k.tube("m.brass", PackedVector3Array([Vector3(-0.47, G + 0.90, -17.30), Vector3(0.47, G + 0.90, -17.30)]), 0.022, 8, true)
	k.pop()


# ------------------------------------------------------------------ the cone
static func courses() -> PackedFloat32Array:      # the radii its rings begin at, a stride of half a metre up the curve
	var out := PackedFloat32Array([R])
	var r := R
	while r > RC + 0.30:
		r -= 0.49 / sqrt(1.0 + pow(2.0 * VA * r, 2.0))
		out.append(maxf(r, RC + 0.22))
	return out


static func _cone(k: Kit) -> void:
	var rs := courses()
	for i in rs.size() - 1:
		var r0 := rs[i]
		var r1 := rs[i + 1]
		var y0 := shell(r0) if i > 0 else SP - 0.02
		var y1 := shell(r1)
		k.lathe("m.bricks", PackedVector2Array([Vector2(r0, y0), Vector2(r0, y1), Vector2(r0, y1), Vector2(r1, y1)]), 96, deg_to_rad(7.5), deg_to_rad(367.5), true)
	# twenty-four ribs
	var p := k.part("as_rib")
	var n := 22
	var acc := 0.0
	var was: Array = []
	for i in n + 1:
		var r := lerpf(R - 0.02, RC + 0.15, float(i) / n)
		var t := float(i) / n
		var nn := Vector3(0, -1.0, 2.0 * VA * r).normalized()
		var c := Vector3(0, shell(r), -r)
		var hw := lerpf(0.33, 0.13, t)
		var d := lerpf(0.42, 0.16, t)
		var now := [c, nn, hw, d]
		if i > 0:
			var l := c.distance_to(was[0])
			var a: Vector3 = was[0]
			var na: Vector3 = was[1]
			var wa: float = was[2]
			var da: float = was[3]
			var a1 := a + na * da
			var c1 := c + nn * d
			a -= na * 0.15
			c -= nn * 0.15
			M.q4(p, "m.brick", [a1 + Vector3(-wa, 0, 0), a1 + Vector3(wa, 0, 0), c1 + Vector3(hw, 0, 0), c1 + Vector3(-hw, 0, 0)], [na, na, nn, nn], [Vector2(-wa, -acc), Vector2(wa, -acc), Vector2(hw, -acc - l), Vector2(-hw, -acc - l)])
			for e: float in [-1.0, 1.0]:
				M.q4(p, "m.brick", [a + Vector3(e * wa, 0, 0), a1 + Vector3(e * wa, 0, 0), c1 + Vector3(e * hw, 0, 0), c + Vector3(e * hw, 0, 0)], [Vector3(e, 0, 0), Vector3(e, 0, 0), Vector3(e, 0, 0), Vector3(e, 0, 0)],
					[Vector2(0, -acc), Vector2(da, -acc), Vector2(d, -acc - l), Vector2(0, -acc - l)])
			acc += l
		was = now
	for j in 24:
		k.put("as_rib", S.turn(7.5 + 15.0 * j))
	# one brick is gilded every year, and which is drawn by lot
	var g := k.part("as_gilt")
	g.quad("m.giltm", Vector3(-0.12, -0.075, 0), Vector3(0.12, -0.075, 0), Vector3(0.12, 0.075, 0), Vector3(-0.12, 0.075, 0), Vector3.BACK)
	var gd := k.part("as_giltd")
	gd.quad("m.giltm", Vector3(-0.12, 0, -0.10), Vector3(0.12, 0, -0.10), Vector3(0.12, 0, 0.10), Vector3(-0.12, 0, 0.10), Vector3.DOWN)
	var rng := RandomNumberGenerator.new()
	rng.seed = 797
	var got := {}
	var done := 0
	while done < 797:
		var u := rng.randf()
		var r := sqrt(lerpf(RC * RC + 4.0, R * R, u))
		var i := 0
		while i < rs.size() - 2 and rs[i + 1] > r:
			i += 1
		var n1 := roundi(TAU * rs[i] / 0.27)
		var c := rng.randi() % n1
		var az := 360.0 * c / n1
		var off := absf(fposmod(az - 7.5 + 7.5, 15.0) - 7.5)
		var id := i * 1000 + c
		if got.has(id) or deg_to_rad(off) * rs[i] < 0.52:
			continue
		got[id] = true
		var y0 := shell(rs[i])
		var y1 := shell(rs[i + 1])
		if y1 - y0 > 0.17:
			k.put("as_gilt", S.turn(az) * Transform3D(Basis.IDENTITY, Vector3(0, lerpf(y0, y1, 0.5), -rs[i] + 0.006)))
		else:
			k.put("as_giltd", S.turn(az) * Transform3D(Basis.IDENTITY, Vector3(0, y1 - 0.006, -(rs[i] + rs[i + 1]) * 0.5)))
		done += 1


# ------------------------------------------------------------------ the Upper Glass
static func _glass(k: Kit) -> void:
	var gl := PackedVector2Array([Vector2(0.045, 22.0), Vector2(0.050, 22.12), Vector2(0.10, 22.30), Vector2(0.24, 22.50), Vector2(0.45, 22.78), Vector2(0.68, 23.18), Vector2(0.90, 23.68), Vector2(1.08, 24.22), Vector2(1.18, 24.72),
		Vector2(1.20, 25.10), Vector2(1.16, 25.48), Vector2(1.02, 25.84), Vector2(0.78, 26.16), Vector2(0.50, 26.42), Vector2(0.42, 26.62), Vector2(0.42, 26.95), Vector2(0.56, 27.24), Vector2(0.64, 27.30)])
	k.lathe("m.bulb", gl, 48)
	var sand := PackedVector2Array()
	for q: Vector2 in gl:
		if q.y < 23.75:
			sand.append(Vector2(maxf(q.x - 0.014, 0.012), q.y + 0.004))
	sand.append(Vector2(0.92, 23.80))
	sand.append(Vector2(0.92, 23.80))
	sand.append(Vector2(0.45, 23.62))
	sand.append(Vector2(0.0, 23.30))
	k.lathe("m.days", sand, 48)
	# its cage: eight rods that follow it, a collar at the neck, and the wheel it hangs in
	for j in 8:
		var pts := PackedVector3Array()
		for q: Vector2 in gl:
			if q.y > 22.45 and q.y < 26.0:
				pts.append(_pol(q.x + 0.055, 45.0 * j, q.y))
		pts.append(_pol(1.27, 45.0 * j, 26.0))
		k.tube("m.brz", pts, 0.026, 7)
		k.push(S.turn(45.0 * j))
		k.bx("m.brz", -0.13, 25.90, -RC - 0.05, 0.13, 26.34, -1.30, 0.02)
		k.pop()
	k.lathe("m.brz", PackedVector2Array([Vector2(0.075, 21.93), Vector2(0.15, 21.95), Vector2(0.17, 22.04), Vector2(0.13, 22.12), Vector2(0.13, 22.30), Vector2(0.27, 22.42), Vector2(0.32, 22.47), Vector2(0.27, 22.52)]), 32)
	k.lathe("m.brz", PackedVector2Array([Vector2(0.075, 21.93), Vector2(0.060, 22.10)]), 20, 0.0, TAU, true)
	k.lathe("m.gilt", PackedVector2Array([Vector2(1.02, 26.02), Vector2(1.02, 25.90), Vector2(1.02, 25.90), Vector2(1.34, 25.90), Vector2(1.38, 25.94), Vector2(1.38, 26.36), Vector2(1.38, 26.36), Vector2(0.90, 26.36), Vector2(0.90, 26.36), Vector2(1.02, 26.02)]), 48)
	for j in 8:
		var s := S.sector(1.36, RC + 0.02, 45.0 * j, 45.0 * (j + 1), 12)
		k.flat("as.lens", s, LENS, false)
		k.flat("as.lensup", s, LENS + 0.05)
	k.lathe("m.gilt", PackedVector2Array([Vector2(RC + 0.24, 25.60), Vector2(RC + 0.10, 25.62), Vector2(RC, 25.70), Vector2(RC, 25.98), Vector2(RC - 0.04, 26.0), Vector2(RC - 0.04, 26.04), Vector2(RC, 26.06), Vector2(RC, CR)]), 72, 0.0, TAU, true)


# ------------------------------------------------------------------ the stair that is a floor
## sixteen stones of the hub are not laid in anything: they go down together, and leave one behind at every step. It is the last flight of the way up (the Neck's): it stands
## on a landing in the south three metres down, and comes out on the hub's north
static func _trap(z: Variant) -> void:
	var host: Node = z.host
	var n := 16
	var da := (180.0 - 2.0 * S.HALF) / n
	var treads: Array = []
	var fl := Kit.new()
	for i in n:
		var a0 := S.HALF + da * i
		var poly := S.sector(KERB - 0.02, 4.385, a0, a0 + da, 3)
		var q := Kit.new()
		q.flat("as.floor", poly, 0.0)
		q.prism("m.gran", poly, -0.18, 0.0, {"top": false, "bot": true})
		treads.append(z.mover("Tread%d" % i, q))
		if i % 2 == 0:
			var h := PackedVector3Array()
			for r: float in [KERB - 0.02, HUB / cos(deg_to_rad(da))]:
				for a: float in [a0, a0 + da * 2.0]:
					h.append(_pol(r, a, 0.0))
					h.append(_pol(r, a, -0.4))
			fl.sol_hull(h)
	var sl := Kit.new()
	var to := 180.0 - S.HALF + da * 0.5
	for i in 8:
		var a := lerpf(S.HALF, to, i / 8.0)
		var b := lerpf(S.HALF, to, (i + 1) / 8.0)
		var h := PackedVector3Array()
		for r: float in [KERB - 0.02, HUB / cos(deg_to_rad((b - a) * 0.5))]:
			for e: float in [0.0, -0.28]:
				h.append(_pol(r, a, -S.FALL * i / 8.0 + e))
				h.append(_pol(r, b, -S.FALL * (i + 1) / 8.0 + e))
		sl.sol_hull(h)
	var flat_: Node3D = z.mover("TrapShut", fl, Transform3D.IDENTITY, true)
	var slope_: Node3D = z.mover("TrapOpen", sl, Transform3D.IDENTITY, true)
	var g := Kit.new()
	S.rail(g, S.fine([Vector2(31.5, 0.0), Vector2(180.0 - S.HALF, 0.0)]), 4.402, [], {"h": 0.98, "lines": [0.5], "post": 11.9})
	for y: float in [0.98, 0.5]:
		g.tube("m.brass", PackedVector3Array([_pol(1.50, 180.0 - S.HALF, y), _pol(4.402, 180.0 - S.HALF, y)]), 0.024 if y > 0.6 else 0.007, 8, true)
	g.tube("m.brass", PackedVector3Array([_pol(1.50, 180.0 - S.HALF, -0.1), _pol(1.50, 180.0 - S.HALF, 0.98)]), 0.013, 6)
	var gh := PackedVector3Array()
	for r: float in [1.44, 4.40]:
		for a: float in [149.6, 151.2]:
			gh.append(_pol(r, a, -0.1))
			gh.append(_pol(r, a, 1.3))
	g.sol_hull(gh)
	var rail: Node3D = z.mover("TrapRail", g, Transform3D(Basis.IDENTITY, Vector3(0, -1.08, 0)), true)
	var d := {"open": 0.0, "want": false, "held": 0.0}
	z.set_meta("trap", d)
	var solid := func(b: Node, on: bool) -> void:
		for c: Node in b.get_children():
			if c is CollisionShape3D:
				(c as CollisionShape3D).disabled = not on
	var set_ := func(e: float) -> void:
		var y := -S.FALL * smoothstep(0.0, 1.0, e)
		for i in n:
			(treads[i] as Node3D).position.y = maxf(y, -S.FALL * (i + 1) / S.RISERS)
		rail.position.y = -1.08 + 1.08 * smoothstep(0.0, 0.55, e)
		solid.call(flat_, e < 0.02)
		solid.call(slope_, e >= 0.02)
		solid.call(rail, e >= 0.02)
	set_.call(0.0)
	z.tick(func(dt: float) -> void:
		var h: float = host.get("sim_hour")
		if (h > 22.6 and h < 23.5) or bool(host.call("has", "pan")):      # (the carriers)
			d["want"] = true
			d["held"] = 3.0
		var was: float = d["open"]
		if bool(d["want"]):
			var lp: Vector3 = (z.transform as Transform3D).affine_inverse() * (host.call("eye_feet") as Vector3)
			if Vector2(lp.x, lp.z).length() < 5.6 and lp.y > -4.2 and lp.y < 1.0:
				d["held"] = 7.0
			d["held"] = float(d["held"]) - dt
			if float(d["held"]) <= 0.0:
				d["want"] = false
				host.call("sound", "stone", (z.transform as Transform3D) * Vector3(2.9, 0, 0), 0.7)
		var now := move_toward(was, 1.0 if bool(d["want"]) else 0.0, dt / 4.2)
		if now != was:
			d["open"] = now
			set_.call(now))
	var let := func(_c: Dictionary) -> bool:
		if bool(d["want"]):
			return false
		var lp: Vector3 = (z.transform as Transform3D).affine_inverse() * (host.call("eye_feet") as Vector3)
		var az := fposmod(rad_to_deg(atan2(lp.x, -lp.z)), 360.0)
		if absf(lp.y) < 0.6 and Vector2(lp.x, lp.z).length() < 4.6 and az > S.HALF and az < 180.0 - S.HALF:
			host.call("toast", "It does not move", "One is standing on it.", 5.0)
			return true
		d["want"] = true
		d["held"] = 12.0
		host.call("sound", "stone", (z.transform as Transform3D) * Vector3(2.9, 0, 0), 1.0)
		return true
	z.use(_pol(3.4, 24.0, 0.35), "Let the stair down", let, {"sub": "Sixteen stones, not laid in anything", "reach": 2.0, "toward": _pol(3.0, 32.0, 0.0), "wide": 1.0, "id": "stair",
		"plate": [1.0, 0.02, -3.6, 2.6, -1.6], "when": func() -> bool: return bool(host.call("may", 5)) and not bool(d["want"])})
	var ch := Kit.new()      # from below: a ring on a chain
	var cp := _pol(4.15, 172.0, 0.0)
	for i in 11:
		var y := -0.24 - 0.122 * i
		ch.push(ch.at(cp + Vector3(0, y, 0), 0.0 if i % 2 == 0 else PI * 0.5))
		ch.tube("m.iron", PackedVector3Array([Vector3(-0.016, 0.05, 0), Vector3(-0.022, 0.0, 0), Vector3(-0.016, -0.05, 0), Vector3(0.0, -0.072, 0), Vector3(0.016, -0.05, 0), Vector3(0.022, 0.0, 0), Vector3(0.016, 0.05, 0), Vector3(0.0, 0.072, 0), Vector3(-0.016, 0.05, 0)]), 0.0065, 5)
		ch.pop()
	var ring := PackedVector3Array()
	for i in 19:
		ring.append(cp + Vector3(cos(TAU * i / 18.0) * 0.075, -1.66 + sin(TAU * i / 18.0) * 0.075, 0))
	ch.tube("m.iron", ring, 0.011, 7)
	z.mover("Chain", ch)
	z.use(_pol(4.1, 172.0, -1.75), "Let the stair down", let, {"sub": "A ring on a chain", "reach": 2.4, "id": "stairb", "box": [cp.x - 0.10, -1.76, cp.z - 0.10, cp.x + 0.10, -0.2, cp.z + 0.10], "when": func() -> bool: return not bool(d["want"])})


# ------------------------------------------------------------------ tea, and what is read out
static func _counters(k: Kit) -> void:
	var p := k.part("as_vat", 70.0)
	p.lathe("m.brassd", PackedVector2Array([Vector2(0.20, 0.0), Vector2(0.23, 0.03), Vector2(0.19, 0.07), Vector2(0.19, 0.07), Vector2(0.27, 0.13), Vector2(0.305, 0.24), Vector2(0.305, 0.56), Vector2(0.27, 0.66), Vector2(0.19, 0.70), Vector2(0.17, 0.74)]), 28)
	p.lathe("m.brassl", PackedVector2Array([Vector2(0.19, 0.735), Vector2(0.195, 0.755), Vector2(0.15, 0.79), Vector2(0.05, 0.82), Vector2(0.022, 0.845), Vector2(0.034, 0.87), Vector2(0.0, 0.89)]), 24)
	for y: float in [0.22, 0.58]:
		p.lathe("m.brassl", PackedVector2Array([Vector2(0.303, y - 0.018), Vector2(0.314, y), Vector2(0.303, y + 0.018)]), 28)
	p.tube("m.brassl", PackedVector3Array([Vector3(0, 0.15, 0.24), Vector3(0, 0.15, 0.38), Vector3(0, 0.10, 0.40)]), 0.016, 8, true)
	p.bx("m.brassl", -0.035, 0.175, 0.32, 0.035, 0.188, 0.335)
	for e: float in [-1.0, 1.0]:
		p.tube("m.brassl", Kit.bend(PackedVector3Array([Vector3(e * 0.29, 0.52, 0), Vector3(e * 0.40, 0.52, 0), Vector3(e * 0.40, 0.36, 0), Vector3(e * 0.30, 0.36, 0)]), 0.04, 3), 0.010, 6)
	var b := k.part("as_bowls", 45.0)
	for j in 5:
		b.push(b.at(Vector3(0, 0.030 * j, 0), j * 1.3))
		b.lathe("m.maho", PackedVector2Array([Vector2(0.030, 0.0), Vector2(0.034, 0.012), Vector2(0.062, 0.034), Vector2(0.072, 0.062), Vector2(0.066, 0.062), Vector2(0.050, 0.032), Vector2(0.0, 0.022)]), 14)
		b.pop()
	var ch := P.chest(k, 0.62, 0.44, 0.40, "m.maho")
	for j: int in [3, 9, 15, 21]:
		k.push(S.turn(15.0 * j))
		k.sb("m.brick", -1.36, 0.0, -R - 0.04, 1.36, 0.90, -R + 0.86, 0.02, "bn")
		k.bx("m.hone", -1.42, 0.90, -R - 0.02, 1.42, 0.955, -R + 0.92, 0.012, "n")
		k.bx("m.terra", -1.39, 0.10, -R, 1.39, 0.16, -R + 0.885, 0.01, "bn")
		k.put("as_vat", k.at(Vector3(-0.72, 0.955, -R + 0.42)))
		k.put(ch, k.at(Vector3(0.74, 0.955, -R + 0.36)))
		for i in 4:
			k.put("as_bowls", k.at(Vector3(-0.18 + 0.17 * (i % 3), 0.955, -R + 0.30 + 0.20 * (i / 3) + 0.05 * (i % 2)), i * 0.7 + j))
		k.pop()


static func _desk(k: Kit) -> void:
	k.push(S.turn(240.0) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -3.30)))
	k.lathe("m.maho", PackedVector2Array([Vector2(0.24, 0.0), Vector2(0.24, 0.035), Vector2(0.20, 0.055), Vector2(0.07, 0.10), Vector2(0.045, 0.16), Vector2(0.062, 0.30), Vector2(0.040, 0.42), Vector2(0.052, 0.60), Vector2(0.036, 0.80), Vector2(0.07, 0.90)]), 20)
	k.push(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-24.0)), Vector3(0, 0.95, 0)))      # (one stands on its outer side, with the light before one)
	k.bx("m.maho", -0.31, -0.03, -0.21, 0.31, 0.0, 0.21, 0.008)
	k.bx("m.brass", -0.29, 0.0, -0.205, 0.29, 0.022, -0.19, 0.004, "b")
	k.put(P.open_leaves(k), Transform3D(Basis(Vector3.UP, PI).scaled(Vector3(0.9, 1, 0.9)), Vector3(0, 0.0, 0)))
	k.pop()
	k.sol_cyl(Vector3.ZERO, 0.28, 1.05)
	k.pop()


# ------------------------------------------------------------------ what is upstairs: glass in the floor, two horns, a gong, an ear
static func _round(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var hx := k.part("as_hex")
	hx.flat("m.neph", P._disc(0.90, 6), 0.008)
	hx.band("m.brz2", P._disc(1.03, 6), P._disc(0.90, 6), 0.012)
	for j in 3:
		hx.push(hx.at(Vector3.ZERO, TAU * j / 6.0))
		hx.bx("m.brz2", -0.90, 0.008, -0.022, 0.90, 0.018, 0.022, 0.0, "bew")
		hx.pop()
	for j in 8:
		k.put("as_hex", S.turn(45.0 * j) * Transform3D(Basis.IDENTITY, Vector3(0, G, -21.2)))
	# the longest day, on the northern one
	k.bx("m.brass", -0.42, G + 0.012, -21.285, 0.42, G + 0.022, -21.235, 0.0, "b")
	k.bx("m.brass", -0.022, G + 0.012, -21.26, 0.022, G + 0.020, -RB, 0.0, "b")
	# ... and the shortest, before the Chronicle's door
	k.push(k.at(Vector3(0, G + 0.004, 23.0)))
	k.flat("m.brass", P._disc(0.17, 32), 0.004)
	for j in 16:
		k.push(k.at(Vector3.ZERO, TAU * j / 16.0))
		k.quad("m.brass", Vector3(-0.022, 0.004, 0.20), Vector3(0.022, 0.004, 0.20), Vector3(0.004, 0.004, 0.33 if j % 2 == 0 else 0.27), Vector3(-0.004, 0.004, 0.33 if j % 2 == 0 else 0.27), Vector3.UP)
		k.pop()
	k.pop()
	# benches between the windows
	var b := P.bench(k, 2.3, "m.timb", 0.40)
	for a: float in [22.5, 52.5, 82.5, 97.5, 127.5, 202.5, 232.5, 262.5, 292.5, 322.5]:
		k.put(b, S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(0, G, -RG + 0.34)))
		k.push(S.turn(a))
		k.sol_box(-1.15, G, -RG, 1.15, G + 0.45, -RG + 0.56)
		k.pop()
	# the horns lie on the rail, and their mouths over the hall
	var h := k.part("as_horn", 0.0)
	var pts := PackedVector3Array()
	var rad := PackedFloat32Array()
	for q: Array in [[-20.9, 0.021], [-20.86, 0.014], [-20.6, 0.018], [-19.4, 0.030], [-18.2, 0.046], [-17.3, 0.062], [-16.7, 0.082], [-16.35, 0.115], [-16.12, 0.175], [-16.02, 0.225]]:
		pts.append(Vector3(0, G + 1.03 + 0.032 * (-17.32 - float(q[0])), q[0]))
		rad.append(q[1])
	h.tube("m.brassd", pts, rad, 20)
	for q: Vector2 in [Vector2(-19.4, 0.030), Vector2(-18.2, 0.046), Vector2(-16.35, 0.115)]:
		h.lathe_z("m.gilt", Vector3(0, G + 1.03 + 0.032 * (-17.32 - q.x), q.x - 0.03), q.y + 0.012, 0.06, 18)
	h.lathe_z("m.gilt", Vector3(0, G + 0.99, -16.03), 0.232, 0.012, 24, true)
	h.lathe_z("m.black", Vector3(0, G + 0.99, -16.016), 0.205, 0.002, 24)
	for e: float in [-1.0, 1.0]:      # (its rest)
		h.tube("m.timb", PackedVector3Array([Vector3(e * 0.20, G, -20.3), Vector3(e * 0.05, G + 1.06, -20.3)]), 0.018, 6, true)
	h.tube("m.timb", PackedVector3Array([Vector3(-0.07, G + 1.08, -20.3), Vector3(0.07, G + 1.08, -20.3)]), 0.018, 6, true)
	for a: float in [15.0, 345.0]:
		k.put("as_horn", S.turn(a))
		k.push(S.turn(a))
		k.sol_box(-0.22, G, -20.95, 0.22, G + 1.25, -17.3)
		k.pop()
		z.use(_pol(21.1, a, G + 1.1), "Blow the horn", func() -> void:
			host.call("sound", "horn", (z.transform as Transform3D) * _pol(16.0, a, G + 1.0), 1.0)
			host.call("toast", "It was nearly a note", "Those who blow these begin at eight years old. At ten a sound comes out.", 7.0), {"sub": "For the Opening and the Closing", "reach": 2.2, "toward": _pol(19.0, a, G + 1.0), "id": "horn", "like": "as_horn", "seek": _pol(18.6, a, G + 1.0), "r": 1.5})
	# the gong that is struck once a day
	k.push(S.turn(195.0) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -17.95)))
	k.tube("m.iron", PackedVector3Array([Vector3(-0.62, 12.98, 0), Vector3(0.62, 12.98, 0)]), 0.022, 8)
	for e: float in [-1.0, 1.0]:
		k.tube("m.iron", PackedVector3Array([Vector3(e * 0.36, 12.98, 0), Vector3(e * 0.36, 12.30, 0)]), 0.009, 5)
	k.pop()
	var gk := Kit.new()
	gk.lathe_z("m.brassd", Vector3(0, -0.62, -0.035), 0.62, 0.05, 48, true)
	gk.lathe_z("m.brass", Vector3(0, -0.62, 0.012), 0.17, 0.035, 28)
	gk.lathe_z("m.brass", Vector3(0, -0.62, -0.075), 0.17, 0.035, 28, true)
	var gong: Node3D = z.mover("Gong", gk, S.turn(195.0) * Transform3D(Basis.IDENTITY, Vector3(0, 12.32, -17.95)))
	var rest := gong.transform
	var sw := {"t": 99.0}
	z.tick(func(dt: float) -> void:
		if float(sw["t"]) > 9.0:
			return
		sw["t"] = float(sw["t"]) + dt
		gong.transform = rest * Transform3D(Basis(Vector3.RIGHT, 0.10 * exp(-0.45 * float(sw["t"])) * sin(3.1 * float(sw["t"]))), Vector3.ZERO))
	z.use(_pol(18.9, 195.0, G + 1.5), "Strike the gong", func() -> void:
		var hr: float = host.get("sim_hour")
		sw["t"] = 0.0
		host.call("sound", "gong", (z.transform as Transform3D) * _pol(17.9, 195.0, 11.7), 1.0)
		if absf(hr - 12.0) < 0.05:
			host.call("toast", "Noon", "Below, seven hundred people put down what they were holding.", 7.0)
		else:
			host.call("toast", "It is not noon", "Below, everybody looks up, and then at the line on the floor, and then at this arch.", 7.0), {"sub": "One stroke a day", "reach": 2.4, "toward": _pol(17.9, 195.0, 11.4), "wide": 1.0, "id": "gong", "box": _box(_pol(17.95, 195.0, 11.70), 0.66)})
	# where one puts an ear
	for a: float in [82.5, 262.5]:
		k.push(S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(0, G + 1.56, -RG)))
		k.lathe_z("m.hone", Vector3(0, 0, 0.0), 0.17, 0.004, 20)
		k.pop()
	z.use(_pol(22.7, 82.5, G + 1.5), "Put an ear to the wall", func() -> void:
		host.call("sound", "cloth", (z.transform as Transform3D) * _pol(23.4, 82.5, G + 1.5), 0.5)
		host.call("toast", "From the other side", "A voice, as near as one's own collar: \"He says it was open when he came.\"\n\nThere is nobody on this side. The wall has carried it round.", 9.0),
		{"sub": "It is worn, at the height of a head", "reach": 1.8, "toward": _pol(23.6, 82.5, G + 1.56), "id": "ear", "box": _box(_pol(23.58, 82.5, G + 1.56), 0.20)})


static func _box(c: Vector3, r: float) -> Array:
	return [c.x - r, c.y - r, c.z - r, c.x + r, c.y + r, c.z + r]


# ------------------------------------------------------------------ between the shells
const G0 := 146.0                      # the flight in the Upper Round's wall: its head
const G1 := 170.6                      # ... its foot
const AT := 14.9                       # the floor between the shells
const MID := 18.2                      # the landing on the wall's shoulder

static func cone_y(r: float) -> float:
	return 17.0 + (RO - r) * 0.92


## n - 1 treads from az0 (the foot, at y0) to az1; a slope for the feet
static func climb(k: Kit, nm: String, r0: float, r1: float, az0: float, az1: float, y0: float, rise: float, n: int, key: String) -> void:
	var da := (az1 - az0) / (n - 1)
	var ad := absf(da)
	if not k.has_part(nm):
		var p := k.part(nm, 60.0)
		p.prism(key, S.sector(r0, r1, -ad * 0.54, ad * 0.58, 1), -0.045, 0.0, {"bot": true})
	for i in n - 1:
		k.put(nm, S.turn(az0 + da * (i + 0.5), y0 + rise * (i + 1) / n))
	var m := maxi(1, ceili(absf(az1 - az0) / 8.0))
	var from := az0 - da * 0.5
	for i in m:
		var a := lerpf(from, az1, float(i) / m)
		var b := lerpf(from, az1, float(i + 1) / m)
		var s := PackedVector3Array()
		for r: float in [r0, r1]:
			for e: float in [0.0, -0.25]:
				s.append(_pol(r, a, y0 + rise * i / m + e))
				s.append(_pol(r, b, y0 + rise * (i + 1) / m + e))
		k.sol_hull(s)


static func _attic(k: Kit, z: Variant) -> void:
	# a flight in the thickness of the Upper Round's southern wall
	var en := M.Bow.new(Vector2.ZERO, 22.32, G0 - 3.0, 174.7, true, 3.0)
	M.wall(k, "m.lime", en, 0.16, G, G + GH, [{"az": 172.6, "w": 1.12, "y": G, "h": 2.75, "rise": 1.3, "rev": "m.lime"}], {"back": true, "backkey": "m.brick"})
	P.mould(k, "m.beam", en, G, P.skirting(0.28, 0.04), [Vector2(en.at(172.6) - 0.6, en.at(172.6) + 0.6)])
	for q: Array in [[174.7, 1.0], [G0 - 3.0, -1.0]]:      # (its ends)
		k.push(S.turn(q[0]))
		var e: float = q[1]
		k.quad("m.lime", Vector3(0, G, -22.32), Vector3(0, G, -RG), Vector3(0, G + GH, -RG), Vector3(0, G + GH, -22.32), Vector3(e, 0, 0))
		k.quad("m.brick", Vector3(-e * 0.14, G, -22.32), Vector3(-e * 0.14, G, -RG), Vector3(-e * 0.14, G + GH, -RG), Vector3(-e * 0.14, G + GH, -22.32), Vector3(-e, 0, 0))
		k.sol_box(minf(0.0, -e * 0.14), G, -RG, maxf(0.0, -e * 0.14), G + GH, -22.32)
		k.pop()
	climb(k, "as_step", 22.49, RG, G1, G0, G, AT - G, 31, "m.plank")
	for r: Vector2 in [Vector2(22.485, 22.53), Vector2(23.55, 23.595)]:
		S.plate(k, "m.beam", S.fine([Vector2(G0, AT), Vector2(G1, G + 0.19)]), r.x, r.y, 0.06, 0.34)
	k.tube("m.beam", _along(22.56, G0, G1, AT + 0.92, G + 0.92), 0.022, 7, true)
	# its floor, with a hole where the flight comes up
	var hole := G0 + 12.5
	for q: Array in [[hole, 360.0 + G0, RB - 0.02, 24.32], [G0, hole, RB - 0.02, 22.49]]:
		k.flat("m.plank", S.sector(q[2], q[3], q[0], q[1], ceili((float(q[1]) - float(q[0])) / 4.0)), AT)
	for j in 24:
		var a := 15.0 * j - 7.5
		if absf(a + 7.5 - 150.0) < 1.0:
			_deck(k, RB - 0.02, 22.49, a, a + 15.0, AT)
			_deck(k, 22.40, 24.4, a, G0, AT)
		elif absf(a + 7.5 - 165.0) < 1.0:
			_deck(k, RB - 0.02, 22.49, a, a + 15.0, AT)
			_deck(k, 22.40, 24.4, hole, a + 15.0, AT)
		else:
			_deck(k, RB - 0.02, 24.4, a, a + 15.0, AT)
	S.rail(k, S.fine([Vector2(G0 + 0.6, AT), Vector2(hole, AT)]), 22.42, [], {"key": "m.beam", "h": 0.98, "lines": [0.5], "post": 3.0})
	k.tube("m.beam", PackedVector3Array([_pol(22.42, hole, AT + 0.98), _pol(24.2, hole, AT + 0.98)]), 0.024, 7, true)
	var hr := PackedVector3Array()
	for r: float in [22.4, 24.3]:
		for a: float in [hole - 0.1, hole + 0.1]:
			hr.append(_pol(r, a, AT))
			hr.append(_pol(r, a, AT + 1.3))
	k.sol_hull(hr)
	# the outer wall's head, and the cone over everything
	var out := M.Bow.new(Vector2.ZERO, 24.3, -7.5, 352.5, true, 7.5)
	M.wall(k, "m.brick", out, 0.3, AT, cone_y(24.3) + 0.1, [])
	k.lathe("m.plank", PackedVector2Array([Vector2(24.32, cone_y(24.32)), Vector2(2.5, cone_y(2.5))]), 72, 0.0, TAU, true)
	var rf := k.part("as_raft", 0.0)
	P.slope(rf, "m.beam", Vector3(0, cone_y(24.3) - 0.10, -24.3), Vector3(0, cone_y(5.9) - 0.10, -5.9), 0.13, 0.20, false)
	for j in 48:
		k.put("as_raft", S.turn(7.5 * j + 3.75))
	for r: float in [20.6, 14.6, 9.0]:
		k.lathe("m.beam", PackedVector2Array([Vector2(r + 0.14, cone_y(r) - 0.36), Vector2(r - 0.14, cone_y(r) - 0.36), Vector2(r - 0.14, cone_y(r) - 0.36), Vector2(r - 0.14, cone_y(r) - 0.06)]), 72, 0.0, TAU, true)
	# the back of the vault, in rings; the wall's shoulder it stands on
	var back := PackedVector2Array()
	for i in 13:
		var r := lerpf(17.55, 5.6, i / 12.0)
		back.append(Vector2(r, shell(r - 0.28) + 0.42))
	k.lathe("as.attic", back, 72)
	k.lathe("as.attic", PackedVector2Array([Vector2(17.55, SP - 0.05), back[0]]), 72)
	k.lathe("as.attic", PackedVector2Array([Vector2(5.90, 25.2), Vector2(5.90, CR + 0.02)]), 72)      # (what the crown's wall stands on)
	k.lathe("m.plank", PackedVector2Array([Vector2(5.90, CR + 4.0), Vector2(2.62, 36.7)]), 48)
	k.lathe("m.brick", PackedVector2Array([Vector2(RB, AT - 0.05), Vector2(RB, SP), Vector2(RB, SP), Vector2(17.5, SP + 0.02)]), 72)
	# a brick kerb between the hole and the eaves
	k.prism("m.brick", S.sector(23.60, 24.32, G0 - 0.6, hole + 0.2, 5), AT - 0.52, AT + 0.94)
	for i in 5:
		_deck(k, 23.64, 24.4, lerpf(G0 - 0.6, hole + 0.2, i / 5.0), lerpf(G0 - 0.6, hole + 0.2, (i + 1) / 5.0), AT + 0.94, 1.46)
	for j in 24:
		k.push(S.turn(15.0 * j))
		k.sol_box(-2.55, AT, -RB, 2.55, SP + 0.9, -RB + 1.6)
		k.pop()
	# from its floor along the wall to a landing, and over the vault's back to the ring
	climb(k, "as_stepb", 18.98, 20.30, 158.6, 174.4, AT, MID - AT, 18, "m.plank")
	for r: Vector2 in [Vector2(18.93, 18.98), Vector2(20.30, 20.35)]:
		S.plate(k, "m.beam", S.fine([Vector2(158.6, AT + 0.18), Vector2(174.4, MID)]), r.x, r.y, 0.05, 0.30)
	S.rail(k, S.fine([Vector2(158.9, AT + 0.18), Vector2(174.4, MID), Vector2(185.2, MID)]), 20.31, [], {"key": "m.beam", "h": 0.98, "lines": [0.5], "post": 3.2})
	S.rail(k, S.fine([Vector2(161.5, AT + 0.18 + (MID - AT - 0.18) * 2.9 / 15.8), Vector2(174.4, MID), Vector2(185.2, MID)]), 18.955, [Vector2(178.15, 181.85)], {"key": "m.beam", "h": 0.98, "lines": [0.5], "post": 3.2})
	k.prism("m.plank", S.sector(18.3, 20.35, 174.4, 185.4, 3), MID - 0.10, MID, {"bot": true})
	_deck(k, 18.25, 20.38, 174.4, 185.4, MID)
	k.tube("m.beam", PackedVector3Array([_pol(18.3, 185.3, MID + 0.98), _pol(20.31, 185.3, MID + 0.98)]), 0.024, 7, true)
	var he := PackedVector3Array()
	for r: float in [18.2, 20.38]:
		for a: float in [185.2, 185.6]:
			he.append(_pol(r, a, MID))
			he.append(_pol(r, a, MID + 1.3))
	k.sol_hull(he)
	for q: Vector2 in [Vector2(20.28, 175.0), Vector2(20.28, 184.8), Vector2(20.28, 180.0)]:
		var f := _pol(q.x, q.y)
		k.bx("m.beam", f.x - 0.08, AT, f.z - 0.08, f.x + 0.08, MID - 0.10, f.z + 0.08, 0.01, "tb")
		k.sol_box(f.x - 0.09, AT, f.z - 0.09, f.x + 0.09, MID - 0.10, f.z + 0.09)
	var y := MID
	var zz := 18.35
	var run := 0.245
	for q: int in [16, 16, 15]:
		var rise := (CR - MID) / 47.0
		k.stair("m.plank", 0.0, y, zz, 1.0, rise, run, q, {"open": true})
		for e: float in [-1.0, 1.0]:
			P.slope(k, "m.beam", Vector3(e * 0.53, y - 0.06, zz + 0.1), Vector3(e * 0.53, y + rise * q - 0.06, zz - run * q), 0.06, 0.34)
			k.tube("m.beam", PackedVector3Array([Vector3(e * 0.53, y + 1.05, zz), Vector3(e * 0.53, y + rise * q + 0.95, zz - run * q), Vector3(e * 0.53, y + rise * q + 0.95, zz - run * q - 0.5)]), 0.024, 7, true)
			for i in 4:
				var t := i / 3.0
				k.tube("m.beam", PackedVector3Array([Vector3(e * 0.53, y + rise * q * t - 0.05, zz - run * q * t), Vector3(e * 0.53, y + rise * q * t + 1.0, zz - run * q * t)]), 0.015, 5)
			k.sol_hull(PackedVector3Array([Vector3(e * 0.50, y - 0.3, zz + 0.2), Vector3(e * 0.58, y - 0.3, zz + 0.2), Vector3(e * 0.50, y + 1.4, zz + 0.2), Vector3(e * 0.58, y + 1.4, zz + 0.2),
				Vector3(e * 0.50, y + rise * q - 0.3, zz - run * q - 0.55), Vector3(e * 0.58, y + rise * q - 0.3, zz - run * q - 0.55), Vector3(e * 0.50, y + rise * q + 1.4, zz - run * q - 0.55), Vector3(e * 0.58, y + rise * q + 1.4, zz - run * q - 0.55)]))
		y += rise * q
		zz -= run * q
		k.sb("m.plank", -0.5, y - 0.06, zz - 0.52, 0.5, y, zz, 0.0, "")
		if zz > 6.5:      # (it stands on the vault's back)
			for e: float in [-1.0, 1.0]:
				k.bx("m.beam", e * 0.5 - 0.06, shell(zz - 0.6) + 0.30, zz - 0.42, e * 0.5 + 0.06, y - 0.06, zz - 0.30, 0.01, "tb")
			zz -= 0.50
	# feet in a brick; and what was scratched on the backs of the gilded ones
	k.push(S.turn(132.6) * Transform3D(Basis.IDENTITY, Vector3(0, 15.36, -RB)))
	k.quad("m.terra", Vector3(-0.24, -0.13, 0.010), Vector3(0.24, -0.13, 0.010), Vector3(0.24, 0.13, 0.010), Vector3(-0.24, 0.13, 0.010), Vector3.FORWARD)
	k.pop()
	# a lantern somebody leaves burning
	for q: Vector3 in [_pol(21.4, 141.0, AT + 2.6), Vector3(1.35, 22.3, 16.6), Vector3(-1.35, 28.6, 7.4)]:
		k.tube("m.rope", PackedVector3Array([q, Vector3(q.x, cone_y(Vector2(q.x, q.z).length()) - 0.1, q.z)]), 0.006, 4)
		k.put(P.lantern(k, 0.04, 0.13, 0.30), k.at(q))
		z.omni(q - Vector3(0, 0.25, 0), Color(1.0, 0.70, 0.40), 1.3, 9.0, {"att": 1.1, "gi": 0.0, "fog": 0.4})


static func _along(r: float, az0: float, az1: float, y0: float, y1: float, n := 9) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in n + 1:
		out.append(_pol(r, lerpf(az0, az1, float(i) / n), lerpf(y0, y1, float(i) / n)))
	return out


static func _deck(k: Kit, r0: float, r1: float, az0: float, az1: float, y: float, h := 0.35) -> void:
	var s := PackedVector3Array()
	for r: float in [r0, r1 / cos(deg_to_rad((az1 - az0) * 0.5))]:
		for a: float in [az0, az1]:
			s.append(_pol(r, a, y))
			s.append(_pol(r, a, y - h))
	k.sol_hull(s)


# ------------------------------------------------------------------ the crown: where the day is let in, and poured in again
static func _crown(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	k.band("f.wood", P._disc(5.62, 72), P._disc(RC, 72), CR)
	k.lathe("m.brass", PackedVector2Array([Vector2(RC + 0.10, CR), Vector2(RC + 0.10, CR + 0.03), Vector2(RC, CR + 0.03)]), 72)
	for j in 16:
		_deck(k, RC, 5.95, 22.5 * j, 22.5 * (j + 1), CR, 0.4)
	var run := M.Bow.new(Vector2.ZERO, 5.6, 0.0, 360.0, true, 5.0)
	M.wall(k, "m.lime", run, 0.30, CR, CR + 4.0, [{"az": 180.0, "w": 0.95, "y": CR, "h": 2.7, "rise": 1.3, "rev": "m.lime"}], {"back": true, "backkey": "as.attic", "cap": "as.attic"})
	P.mould(k, "m.beam", run, CR, P.skirting(0.24, 0.035), [Vector2(run.at(180.0) - 0.6, run.at(180.0) + 0.6)])
	P.mould(k, "m.terra", run, CR + 3.75, P.cornice(0.25, 0.16))
	k.lathe("m.lime", PackedVector2Array([Vector2(5.6, CR + 4.0), Vector2(2.35, 36.6)]), 48, 0.0, TAU, true)
	k.lathe("p.sky", PackedVector2Array([Vector2(2.35, 36.6), Vector2(2.35, 38.6)]), 16, 0.0, TAU, true)
	k.lathe("m.brz", PackedVector2Array([Vector2(2.5, 36.42), Vector2(2.26, 36.42), Vector2(2.26, 36.42), Vector2(2.26, 36.62)]), 48, 0.0, TAU, true)
	k.flat("m.plank", P._disc(2.4, 24), 38.6, false)
	for j in 16:
		k.push(S.turn(22.5 * j))
		k.bx("m.brz", -0.03, 36.6, -2.40, 0.03, 38.6, -2.30, 0.0, "tbn")
		k.pop()
	# round the hole a rail, and a bridge of bronze to the mouth of the glass
	S.rail(k, S.fine([Vector2(0.0, CR), Vector2(360.0, CR)]), RC + 0.06, [Vector2(172.0, 188.0)], {"h": 1.0, "lines": [0.35, 0.67], "post": 11.25})
	k.sb("m.brz2", -0.44, CR - 0.10, 0.70, 0.44, CR, RC + 0.02, 0.01, "")
	for e: float in [-1.0, 1.0]:
		k.tube("m.brass", PackedVector3Array([Vector3(e * 0.46, CR + 1.0, RC + 0.06), Vector3(e * 0.46, CR + 1.0, 0.95)]), 0.022, 8, true)
		for i in 4:
			k.tube("m.brass", PackedVector3Array([Vector3(e * 0.46, CR, 0.95 + 0.83 * i), Vector3(e * 0.46, CR + 1.0, 0.95 + 0.83 * i)]), 0.012, 6)
		k.sol_box(minf(e * 0.44, e * 0.50), CR - 0.1, 0.6, maxf(e * 0.44, e * 0.50), CR + 1.3, RC + 0.1)
	k.sol_cyl(Vector3(0, CR - 0.1, 0), 0.72, 1.3)
	k.lathe("m.brass", PackedVector2Array([Vector2(0.50, 27.02), Vector2(0.66, 27.28), Vector2(0.98, 27.52), Vector2(1.02, 27.55), Vector2(0.98, 27.57), Vector2(0.64, 27.34), Vector2(0.47, 27.04)]), 40)
	for i in 14:      # where the sand has stood
		var y := 23.80 + 0.105 * pow(i / 13.0, 1.4)
		k.lathe("m.white", PackedVector2Array([Vector2(0.955 + (y - 23.8) * 0.33, y), Vector2(0.957 + (y - 23.8) * 0.33, y + 0.0022)]), 40, 0.6 + 0.2 * sin(i * 2.3), 2.7 + 0.3 * cos(i * 1.7), true)
	# the mirror and its fork
	for e: float in [-1.0, 1.0]:
		k.tube("m.brz", Kit.bend(PackedVector3Array([Vector3(e * 2.30, 36.5, 0), Vector3(e * 1.62, 36.0, 0), Vector3(e * 1.52, 34.4, 0)]), 0.3, 5), 0.045, 8, true)
	var mk := Kit.new()
	mk.lathe_z("m.brz", Vector3(0, 0, -0.05), 1.42, 0.06, 40, true)
	mk.lathe_z("m.brass2", Vector3(0, 0, 0.01), 1.34, 0.008, 40)
	mk.tube("m.brz", PackedVector3Array([Vector3(-1.54, 0, -0.02), Vector3(1.54, 0, -0.02)]), 0.035, 8, true)
	var mir: Node3D = z.mover("Mirror", mk, Transform3D(Basis.IDENTITY, Vector3(0, 34.4, 0)))
	z.tick(func(_dt: float) -> void:
		var s: Vector3 = host.get("sun_dir")
		if s.y < 0.02:
			s = Vector3(0, 0.05, -1).normalized()
		var n := (s + Vector3.DOWN).normalized()
		mir.basis = Basis.looking_at(-n, Vector3.UP if absf(n.y) < 0.99 else Vector3.BACK))
	_hands(k)
	# what turns it
	k.push(S.turn(90.0) * Transform3D(Basis.IDENTITY, Vector3(0, CR, -5.58)))
	for e: float in [-1.0, 1.0]:
		k.bx("m.iron", e * 0.52 - 0.03, 0.0, 0.02, e * 0.52 + 0.03, 2.25, 0.08, 0.005, "bn")
		k.bx("m.iron", e * 0.52 - 0.03, 0.0, 0.52, e * 0.52 + 0.03, 1.35, 0.58, 0.005, "b")
	for y: float in [0.62, 1.32]:
		k.bx("m.iron", -0.55, y, 0.02, 0.55, y + 0.05, 0.60, 0.005, "n")
	k.bx("m.timb", -0.58, 2.22, 0.0, 0.58, 2.30, 0.30, 0.01, "n")
	k.lathe_z("m.white", Vector3(0, 1.80, 0.30), 0.34, 0.02, 32)
	k.lathe_z("m.brass", Vector3(0, 1.80, 0.27), 0.38, 0.03, 32)
	for j in 24:
		k.push(Transform3D(Basis(Vector3.BACK, TAU * j / 24.0), Vector3(0, 1.80, 0.322)))
		k.quad("m.black", Vector3(-0.006, 0.26, 0), Vector3(0.006, 0.26, 0), Vector3(0.006, 0.32, 0), Vector3(-0.006, 0.32, 0), Vector3.BACK)
		k.pop()
	for e: float in [-0.30, 0.34]:
		k.tube("m.rope", PackedVector3Array([Vector3(e, 1.34, 0.30), Vector3(e, 0.45 + e * 0.4, 0.30)]), 0.007, 5)
		k.push(k.at(Vector3(e, 0.12 + e * 0.4, 0.30)))
		k.lathe("m.lead", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.065, 0.0), Vector2(0.065, 0.0), Vector2(0.065, 0.30), Vector2(0.065, 0.30), Vector2(0.012, 0.34)]), 14)
		k.pop()
	k.tube("m.brz", PackedVector3Array([Vector3(0.46, 1.30, 0.20), Vector3(0.46, 4.1, 0.24), Vector3(0.20, 8.0, 3.42), Vector3(0.0, 7.85, 3.98)]), 0.020, 7, true)
	k.sol_box(-0.60, 0, 0, 0.60, 2.4, 0.62)
	k.pop()
	var wh := Kit.new()      # its wheels
	var whb := Kit.new()
	gear(wh, "m.clock", 0.30, 30, 0.018)
	gear(whb, "m.clock", 0.17, 17, 0.018)
	var f := S.turn(90.0) * Transform3D(Basis.IDENTITY, Vector3(-0.12, CR + 1.0, -5.58 + 0.40))
	var fb := S.turn(90.0) * Transform3D(Basis.IDENTITY, Vector3(0.345, CR + 0.98, -5.58 + 0.40))
	var ga: Node3D = z.mover("WheelA", wh, f)
	var gb: Node3D = z.mover("WheelB", whb, fb)
	var tt := {"t": 0.0}
	z.tick(func(dt: float) -> void:
		tt["t"] = float(tt["t"]) + dt
		var e := (floorf(float(tt["t"])) + smoothstep(0.0, 0.12, fposmod(float(tt["t"]), 1.0))) * TAU / 60.0
		ga.transform = f * Transform3D(Basis(Vector3.BACK, e), Vector3.ZERO)
		gb.transform = fb * Transform3D(Basis(Vector3.BACK, -e * 30.0 / 17.0 + 0.11), Vector3.ZERO))
	# the sieve and its table; pegs for eighteen packs; the slate; whoever sits here
	k.push(S.turn(225.0) * Transform3D(Basis.IDENTITY, Vector3(0, CR, -5.02)))
	k.put(P.table(k, 1.1, 0.62, {"h": 0.80}), Transform3D.IDENTITY)
	k.sol_box(-0.55, 0, -0.31, 0.55, 0.82, 0.31)
	k.push(k.at(Vector3(-0.22, 0.80, 0.02), 0.3))
	k.lathe("m.pale", PackedVector2Array([Vector2(0.21, 0.0), Vector2(0.22, 0.0), Vector2(0.22, 0.10), Vector2(0.205, 0.10), Vector2(0.205, 0.0)]), 28)
	k.flat("m.days", P._disc(0.205, 28), 0.018)
	k.pop()
	k.bx("m.maho", 0.10, 0.80, -0.14, 0.46, 0.815, 0.14, 0.004, "b")
	for q: Array in [[0.18, -0.05, "m.neph", 0.011], [0.27, 0.05, "m.terra", 0.008], [0.38, -0.02, "m.bas", 0.010]]:
		k.ball(q[2], Vector3(q[0], 0.822, q[1]), q[3], 8)
	k.pop()
	var pk := P.pack(k)
	for j in 18:
		var a := 252.0 + 2.2 * j
		k.push(S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(0, CR + 1.52, -5.6)))
		k.tube("m.timb", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0.03, 0.12)]), 0.011, 6, true)
		k.pop()
	k.tube("m.timb", _along(5.585, 250.5, 291.0, CR + 1.52, CR + 1.52), 0.035, 6, true)
	for a: float in [262.0, 270.5, 280.0]:
		k.put(pk, S.turn(a, CR) * Transform3D(Basis.IDENTITY, Vector3(0, 0.0, -5.25)))
	k.push(S.turn(161.2) * Transform3D(Basis.IDENTITY, Vector3(0, CR + 1.52, -5.575)))
	k.bx("m.timb", -0.33, -0.33, -0.01, 0.33, 0.33, 0.02, 0.006, "n")
	k.bx("m.bas", -0.29, -0.29, 0.02, 0.29, 0.29, 0.026, 0.0, "n")
	for i in 5:
		k.quad("m.white", Vector3(-0.22, 0.19 - 0.09 * i, 0.0275), Vector3(-0.22 + [0.40, 0.33, 0.42, 0.24, 0.36][i], 0.19 - 0.09 * i, 0.0275), Vector3(-0.22 + [0.40, 0.33, 0.42, 0.24, 0.36][i], 0.20 - 0.09 * i, 0.0275), Vector3(-0.22, 0.20 - 0.09 * i, 0.0275), Vector3.BACK)
	k.pop()
	k.put(P.cushion(k, "c.saff", true), k.at(Vector3(4.55, CR, -1.75)))
	z.lean(Vector3(0, CR + 1.05, 1.25), Vector3(0, CR + 1.75, 0.42), Vector3(0, 23.5, -0.42), "Look down the glass", "There are scratches on it", "Midnight by midnight", "The sand of eight hundred years, less what is on its way down.\n\nEach scratch is where it stood when a day had been poured in. It ought to be one scratch, and a deep one. They go down the glass by about a hand.",
		{"id": "level", "toward": Vector3(0, 27.5, 0.6), "box": [-1.02, 26.6, -1.02, 1.02, 27.57, 1.02], "when": func() -> bool: return not bool(host.call("has", "pan"))})
	z.use(Vector3(0, CR + 1.05, 1.25), "Pour it in", func() -> void:
		host.call("set_flag", "pan", false)
		host.call("sound", "stone", (z.transform as Transform3D) * Vector3(0, 27, 0), 0.6)
		host.call("deed", "carried", "The day is back where it was", "Eighteen people came up behind and did the same, without a word. Then somebody went round and gave everybody a boiled sweet."),
		{"sub": "Slowly. It has been a long day", "reach": 2.4, "toward": Vector3(0, 27.5, 0.6), "id": "pour", "box": [-1.02, 26.6, -1.02, 1.02, 27.57, 1.02], "when": func() -> bool: return bool(host.call("has", "pan"))})


## a wheel of n teeth, standing: its face to +z
## the last course: a hand's breadth of mortar, and in it the hands of whoever laid it
static func _hands(k: Kit) -> void:
	k.push(S.turn(189.3) * Transform3D(Basis(Vector3.UP, PI), Vector3(0, CR + 0.34, -5.90)))
	var edge := PackedVector2Array([Vector2(-0.42, -0.20), Vector2(0.40, -0.21), Vector2(0.43, 0.02), Vector2(0.38, 0.21), Vector2(-0.10, 0.24), Vector2(-0.44, 0.19)])
	P.relief(k, "m.limes", edge, -0.02, 0.022, 0.010)
	for q: Array in [[-0.27, -0.07, 0.10, 1.0, 1.0], [-0.06, -0.05, -0.12, -1.0, 0.94], [0.12, -0.09, 0.22, 1.0, 1.06], [0.29, -0.06, -0.05, -1.0, 0.70]]:
		k.push(Transform3D(Basis(Vector3.BACK, q[2]).scaled(Vector3(float(q[3]) * float(q[4]), q[4], 1.0)), Vector3(q[0], q[1], 0.0235)))
		var way: float = q[3]
		for r: Array in [[-0.040, -0.05, 0.040, 0.040], [-0.040, 0.040, -0.024, 0.112], [-0.019, 0.044, -0.003, 0.130], [0.003, 0.044, 0.019, 0.122], [0.024, 0.038, 0.038, 0.098]]:
			var a := Vector3(r[0], r[1], 0)
			var b := Vector3(r[2], r[3], 0)
			var f := [a, Vector3(b.x, a.y, 0), b, Vector3(a.x, b.y, 0)]
			if way < 0.0:
				f = [f[1], f[0], f[3], f[2]]
			k.quad("m.hone", f[0], f[1], f[2], f[3], Vector3.BACK)
		var th := [Vector3(0.040, -0.030, 0), Vector3(0.082, 0.022, 0), Vector3(0.070, 0.036, 0), Vector3(0.038, 0.004, 0)]
		if way < 0.0:
			th = [th[1], th[0], th[3], th[2]]
		k.quad("m.hone", th[0], th[1], th[2], th[3], Vector3.BACK)
		k.pop()
	k.pop()


static func gear(k: Kit, key: String, r: float, n: int, d: float) -> void:
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	var p := PackedVector2Array()
	for j in n:
		for q: Array in [[-0.28, 0.95], [-0.14, 1.05], [0.14, 1.05], [0.28, 0.95]]:
			var a := TAU * (j + float(q[0])) / n
			p.append(Vector2(cos(a), sin(a)) * r * float(q[1]))
	var h := P._disc(r * 0.78, n * 4)
	k.band(key, p, h, d)
	k.band(key, p, h, 0.0, false)
	k.prism(key, p, 0.0, d, {"top": false})
	k.lathe(key, PackedVector2Array([Vector2(r * 0.78, 0.0), Vector2(r * 0.78, d)]), n * 2, 0.0, TAU, true)
	for j in 5:
		k.push(k.at(Vector3.ZERO, TAU * j / 5.0))
		k.bx(key, r * 0.12, 0.002, -r * 0.05, r * 0.80, d - 0.002, r * 0.05)
		k.pop()
	k.lathe(key, PackedVector2Array([Vector2(r * 0.16, -0.01), Vector2(r * 0.16, d + 0.012), Vector2(r * 0.16, d + 0.012), Vector2(0, d + 0.012)]), 14)
	k.pop()


# ------------------------------------------------------------------ the hole in the floor
static func _well(k: Kit, z: Variant) -> void:
	k.lathe("m.gran", PackedVector2Array([Vector2(KERB, -0.02), Vector2(KERB, 0.42), Vector2(KERB, 0.42), Vector2(KERB + 0.05, 0.46), Vector2(KERB + 0.05, 0.54), Vector2(KERB, 0.58), Vector2(KERB, 0.58), Vector2(KERB - 0.10, 0.585)]), 64)
	k.lathe("m.brass2", PackedVector2Array([Vector2(KERB - 0.10, 0.585), Vector2(KERB - 0.16, 0.61), Vector2(1.17, 0.585)]), 64)
	k.lathe("as.lip", PackedVector2Array([Vector2(1.17, 0.585), Vector2(1.06, 0.50), Vector2(0.99, 0.36), Vector2(WELL, 0.12)]), 64)
	k.lathe("m.gran", PackedVector2Array([Vector2(WELL, 0.12), Vector2(WELL, -1.4)]), 64, 0.0, TAU, true)
	k.sol_cyl(Vector3(0, -0.4, 0), KERB + 0.04, 1.0)
	var host: Node = z.host
	var leaves: Array = []
	for j in 8:
		var q := Kit.new()
		var pts := PackedVector2Array([Vector2(-WELL * tan(PI / 8.0) + 0.012, 0.015), Vector2(WELL * tan(PI / 8.0) - 0.012, 0.015), Vector2(0.004, WELL * 0.985), Vector2(-0.004, WELL * 0.985)])
		q.prism("m.brz", pts, -0.022, 0.0, {"bot": true})
		q.bx("m.brass", -0.012, 0.0, 0.03, 0.012, 0.010, WELL * 0.93, 0.0, "b")
		leaves.append([z.mover("Lid%d" % j, q), S.turn(45.0 * j + 22.5) * Transform3D(Basis.IDENTITY, Vector3(0, 0.05, -WELL + 0.005))])
	var lid := func(shut: float) -> void:
		for q: Array in leaves:
			(q[0] as Node3D).transform = (q[1] as Transform3D) * Transform3D(Basis(Vector3.RIGHT, (1.0 - shut) * deg_to_rad(88.0)), Vector3.ZERO)
	lid.call(0.0)
	var was := {"k": 0.0}
	z.tick(func(_dt: float) -> void:
		var w: float = host.get("wink")
		var e := clampf(smoothstep(0.0, 0.16, w) - smoothstep(1.35, 1.75, w), 0.0, 1.0) if w < 3.0 else 0.0
		if e != float(was["k"]):
			was["k"] = e
			lid.call(e))
	k.push(S.turn(284.0) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -1.62)))      # (its lever)
	k.bx("m.brz", -0.07, 0.0, -0.09, 0.07, 0.34, 0.09, 0.012, "b")
	k.tube("m.brass", PackedVector3Array([Vector3(0, 0.28, 0), Vector3(0.10, 0.98, 0)]), 0.017, 8, true)
	k.ball("m.brass", Vector3(0.104, 1.01, 0), 0.036, 10)
	k.pop()
	k.sol_cyl(_pol(1.62, 284.0), 0.12, 1.0)
	z.use(_pol(1.62, 284.0, 0.95), "Shut the lid", func() -> void:
		if float(host.get("wink")) > 2.5:
			host.set("wink", 0.0)
			host.call("sound", "clack", (z.transform as Transform3D) * Vector3(0, 0.3, 0), 1.0)
			host.call("toast", "A breath and a half", "In nine rooms under this one it was dark, and everybody in them stopped, and then went on.", 6.0),
		{"sub": "Eight leaves of bronze, on one spring", "reach": 2.2, "id": "lid", "box": _box(_pol(1.62, 284.0, 0.55) + Vector3(0.03, 0, 0.03), 0.42)})
	z.lean(_pol(1.95, 344.0, 0.8), _pol(1.70, 344.0, 1.62), Vector3(0, 26.0, 0), "Look straight up", "It is on every door in the house", "The wheel", "Eight bars, and a glass in the middle. It is cut over every door here, and pressed into the wax of every letter.\n\nThis is what that is a drawing of.",
		{"id": "up", "toward": Vector3(0, 0.6, -0.9), "box": [-1.47, 0.02, -1.47, 1.47, 0.62, 1.47], "reach": 1.9})
	z.lean(_pol(1.95, 200.0, 0.8), _pol(1.05, 200.0, 1.55), Vector3(0, -30.0, 0), "Look down after it", "It goes on down", "At the rim", "Here it falls as fast as sand falls. Further down, it does not.",
		{"id": "down", "toward": Vector3(0, 0.6, 0.9), "box": [-1.47, 0.02, -1.47, 1.47, 0.62, 1.47], "reach": 1.9})
	var t := Kit.new()
	t.quad("as.thread", Vector3(-0.75, -1.2, 0), Vector3(0.75, -1.2, 0), Vector3(0.75, 21.95, 0), Vector3(-0.75, 21.95, 0), Vector3.BACK)
	var n: Node3D = z.mover("Thread", t)
	for q: Node in n.get_children():
		if q is GeometryInstance3D:
			(q as GeometryInstance3D).extra_cull_margin = 1.0
			(q as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# ------------------------------------------------------------------ noon
## where the middle of the sun's disc falls at noon, on a floor at height y (z; the day counted from the spring equinox)
static func noon(day: float, y := 0.0) -> float:
	var alt := 27.83 + 23.0 * sin(TAU * (day + 0.7) / 365.0)
	return EYE.z + (EYE.y - y) / tan(deg_to_rad(alt))


static func _line(k: Kit) -> void:
	k.bx("m.brass", -0.018, 0.0, KERB + 0.06, 0.018, 0.006, R + 0.88, 0.0, "b")
	k.bx("m.brass", -0.018, 0.0, -4.6, 0.018, 0.006, -KERB - 0.06, 0.0, "b")
	for q: Vector2i in [Vector2i(182, 212), Vector2i(1, 12)]:
		for d in range(q.x, q.y):
			var y := noon(d)
			if absf(y) < KERB + 0.12 or y > R + 0.75 or y < -4.55:
				continue
			var w := 0.20 if d % 7 == 0 else 0.085
			k.bx("m.brass", -w, 0.0, y - 0.007, w, 0.0055, y + 0.007, 0.0, "b")


static func _eye(k: Kit) -> void:
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, EYE.y, -RG - 0.42)))      # (up is south in here)
	k.band("m.brass2", P._disc(0.66, 40), P._disc(0.30, 40), 0.0)
	k.band("m.brassd", P._disc(0.66, 40), P._disc(0.30, 40), -0.03, false)
	k.lathe("m.brass", PackedVector2Array([Vector2(0.30, -0.03), Vector2(0.30, 0.0)]), 40, 0.0, TAU, true)
	k.lathe("m.brass", PackedVector2Array([Vector2(0.335, 0.0), Vector2(0.330, 0.018), Vector2(0.305, 0.018), Vector2(0.300, 0.0)]), 40)
	for j in 8:
		k.ball("m.brassd", Vector3(cos(TAU * (j + 0.5) / 8.0) * 0.48, 0.0, sin(TAU * (j + 0.5) / 8.0) * 0.48), 0.018, 6)
	k.pop()


# ------------------------------------------------------------------ doors
static func _doors(k: Kit, z: Variant) -> void:
	var inward := Transform3D(Basis.IDENTITY, Vector3(0, G, -RG - 0.45))
	P.door(z, "Roof", S.turn(0.0) * inward, 1.96, 2.76, {"rise": 1.68, "name": "The door to the roof of the hall"})
	for q: Array in [["East", 114.08], ["West", 245.92]]:
		P.door(z, str(q[0]), S.turn(q[1]) * Transform3D(Basis.IDENTITY, Vector3(0, G, -RG - 0.5)), 1.06, 2.72, {"one": true, "rise": 1.33, "name": "The door at the stair's head"})
	P.door(z, "Shells", S.turn(172.6) * Transform3D(Basis.IDENTITY, Vector3(0, G, -22.40)), 1.10, 2.71, {"one": true, "ring": 5, "key": "m.timb", "strap": "m.iron", "name": "A narrow door",
		"no": ["It is not locked", "It is held, from the other side, by somebody patient."]})
	P.door(z, "Crown", Transform3D(Basis(Vector3.UP, PI), Vector3(0, CR, 5.75)), 0.93, 2.66, {"one": true, "key": "m.timb", "strap": "m.iron", "name": "The door of the crown"})
	k.push(S.turn(172.6) * Transform3D(Basis.IDENTITY, Vector3(0, G, -22.32)))
	k.pop()


# ------------------------------------------------------------------ after dark
static func _night(k: Kit, z: Variant) -> void:
	var amber := Color(1.0, 0.70, 0.40)
	var ln := P.lantern(k, 0.55, 0.20, 0.52)
	for j: int in [2, 5, 8, 11, 14, 17, 20, 23]:
		var q := _pol(17.9, 15.0 * j, 13.36)
		k.put(ln, k.at(q))
		z.lit(z.omni(q - Vector3(0, 0.85, 0), amber, 1.5, 12.0, {"att": 1.1, "fog": 0.5, "spec": 0.3, "nogi": true}), "night", 0.0)
	# a lamp on every pier, for the Opening and the Closing: eight lights stand for the four and twenty
	var m: RefCounted = z.mats
	var oil := LsMats.variant(m, "g.oil", "as.office", {})
	var sc := P.sconce(k, oil)
	var first: Light3D = null
	for j in 24:
		k.put(sc, S.turn(7.5 + 15.0 * j) * Transform3D(Basis.IDENTITY, Vector3(0, 3.05, -R + 0.362)))
	for j in 8:
		var l: Light3D = z.lit(z.omni(_pol(R - 1.9, 45.0 * j + 22.5, 3.3), amber, 2.3, 11.5, {"att": 1.0, "fog": 0.5, "spec": 0.4, "nogi": true, "name": "Pier%d" % j}), "office", 0.0)
		first = l if first == null else first
	var glow := m.call("mat", oil) as ShaderMaterial
	var was := {"k": -1.0}
	z.tick(func(_dt: float) -> void:
		var e := first.light_energy / 2.3 if first.visible else 0.0
		if absf(e - float(was["k"])) > 0.01:
			was["k"] = e
			glow.set_shader_parameter("energy", 0.03 + 2.2 * e))
	for j in 16:
		P.light_butter(k, _pol(1.36, 22.5 * j + 11.25, 0.585))
	z.lit(z.omni(Vector3(0, 1.5, 0), amber, 2.6, 20.0, {"att": 1.1, "shadow": true, "size": 0.3, "fog": 0.5, "spec": 0.4, "name": "Kerb"}), "night", 0.0)


# ------------------------------------------------------------------ what one can do
static func _things(z: Variant) -> void:
	var host: Node = z.host
	z.use(Vector3(1.86, 0.35, -13.80), "Sit until the next bell", func() -> void:
		var h: float = host.get("sim_hour")
		var to := 29.0
		for b: float in [5.0, 12.0, 16.0, 19.0, 23.0]:
			if b > h + 0.15:
				to = b
				break
		var said := {5.0: ["The Opening", "Tea has gone round, and tsampa. The person on the next cushion has left a scarf on this one."], 12.0: ["The Halving", "The disc stood on the line for as long as it takes to say so. Everybody breathed out."],
			16.0: ["The Hearing", "Somebody read from a page, and stopped, and sat down. Nobody said what they thought of it."], 19.0: ["The Closing", "The page has been signed. One horn, and then, after some thought, the other."], 23.0: ["The last bell", "Everybody has gone down to carry. The light is a lamp now, and somebody has turned it low."]}
		var k_: float = to if to < 24.0 else 5.0
		host.call("pass_time", to - h, (said[k_] as Array)[0], (said[k_] as Array)[1]),
		{"sub": "It has been sat on by all sorts", "reach": 2.2, "id": "sit", "like": "cush", "seek": Vector3(1.86, 0.0, -13.80), "r": 0.35, "toward": Vector3(1.86, 0.1, -13.80)})


# ------------------------------------------------------------------ light
static func _light(_k: Kit, _m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	host.call("with_day", "as.paper", "up", 1.0, 0.02)
	host.call("with_day", "as.lip", "up", 1.0, 0.0)
	host.call("with_day", "as.lens", "up", 1.0, 0.0)
	host.call("with_day", "as.lensup", "up", 1.0, 0.0)
	var day := Color(1.0, 0.90, 0.735)
	# the light on the glass, and what of it the brass lip of the well throws about
	var star: Light3D = z.lit(z.spot(Vector3(0, 25.7, 0), Vector3.ZERO, day, 2.6, 34.0, 5.0, {"att": 0.0, "edge": 0.8, "fog": 0.0, "name": "Star"}), "day")
	var c: MeshInstance3D = z.fall("Cone", Vector3.ZERO, Vector2(0.35, 0.70), Vector2(26.0, 3.32), star, {"k": 0.13, "e": 1.0, "streak": 0.3, "dust": 0.35, "edge": 0.10})
	if c != null:
		var cm := c.material_override as ShaderMaterial
		cm.shader = load("res://longsong/shaders/ls_cone.gdshader")
	z.lit(z.omni(Vector3(0, 1.45, 0), day, 9.5, 30.0, {"att": 1.1, "shadow": true, "size": 0.35, "spec": 0.16, "fog": 0.5, "name": "Lip"}), "day")
	z.lit(z.omni(Vector3(0, 21.0, 0), day, 0.45, 19.0, {"att": 0.9, "spec": 0.3, "fog": 0.4, "name": "Bulb"}), "day")
	# the Upper Round's windows
	for j in 8:
		var d := _pol(1.0, 45.0 * j + 22.5)
		z.lit(z.area(d * (RG - 0.25) + Vector3(0, G + 2.6, 0), -d, 9.0, 2.6, Color(1.0, 0.80, 0.56), 0.95, 8.6, {"att": 1.0, "spec": 0.3, "fog": 0.4, "name": "Paper%d" % j}), "day")
	var sun: Light3D = z.sun("Sun", EYE, 0.55, 16.0, {"az": Vector2(-24, 24), "reach": 60.0, "soft": 0.1, "bounce": 3.0})
	z.shafts("Beam", Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -RG - 0.42)), [[0.0, 0.60, 12.80, 0.60, 0.42, 0]], sun, Vector3(-11.0, 0.02, -24.0), Vector3(11.0, 13.6, 18.0), {"k": 0.010, "thick": 0.05, "grey": 0.18})
	# the crown: the day itself
	z.lit(z.omni(Vector3(0, 31.6, 0), Color(1.0, 0.97, 0.92), 2.4, 11.0, {"att": 1.0, "fog": 0.2, "gi": 0.0, "name": "Lantern"}), "day")
	var tl: Light3D = z.lit(z.spot(Vector3(0, 35.8, 0), Vector3(0, 26, 0), day, 4.0, 16.0, 17.0, {"att": 0.0, "edge": 0.5, "fog": 0.0, "gi": 0.0, "name": "Turned"}), "day")
	z.fall("Turned2", Vector3.ZERO, Vector2(CR + 0.05, 3.3), Vector2(34.6, 1.35), tl, {"k": 0.018, "e": 1.0, "streak": 0.3, "dust": 0.5, "edge": 0.2})
	z.lit(z.omni(Vector3(3.6, 28.9, 1.8), Color(1.0, 0.70, 0.40), 1.6, 9.0, {"att": 1.0, "gi": 0.0, "name": "TurnersLamp"}), "night", 0.15)
	z.set_meta("airs", [{"box": AABB(Vector3(-5.7, 26.3, -5.7), Vector3(11.4, 12.4, 11.4)), "exp": 0.62, "fog": 2.0}])
	z.probe(Vector3(0, 32.6, 0), Vector3(11.6, 12.6, 11.6), {"off": Vector3(0, -4.0, 1.5), "far": 40.0, "ambc": Color(1.0, 0.95, 0.86), "ambe": 0.35})
	z.probe(Vector3(0, 22.0, 17.0), Vector3(48.0, 14.6, 22.0), {"off": Vector3(0, -2.0, 4.0), "far": 40.0, "ambc": Color(1.0, 0.74, 0.48), "ambe": 0.06})
	z.bounce(Vector3(0, 13.0, 0), Vector3(50.0, 29.0, 50.0), {"energy": 1.0, "prop": 0.6, "without": ["m.brass", "m.brass2", "m.gilt", "m.giltm", "m.bulb", "as.lens", "as.lensup", "as.thread"]})
	z.probe(Vector3(0, 13.0, 0), Vector3(49.6, 27.4, 49.6), {"off": Vector3(0, -9.5, 0), "far": 70.0})


# ------------------------------------------------------------------ for the residents and the stores
static func places() -> Array:
	var monks: Array = []
	var novices: Array = []
	var guests: Array = []
	for q: Array in floor_seats():
		var p: Vector3 = q[0]
		var row := [p.x, 0.0, p.z, fposmod(float(q[1]) + 180.0, 360.0)]
		(novices if q[2] == "c.saff" else (guests if q[2] == "c.wool" else monks)).append(row)
	var elders: Array = []
	for q: Array in bench_seats():
		var p: Vector3 = q[0]
		elders.append([snappedf(p.x * 0.965, 0.001), 0.0, snappedf(p.z * 0.965, 0.001), fposmod(float(q[1]) + 180.0, 360.0)])
	var tea: Array = []
	for a: float in [45.0, 135.0, 225.0, 315.0]:
		for x: float in [-0.7, 0.7]:
			var p := _pol(R - 1.35, a + rad_to_deg(x / 15.6))
			tea.append([p.x, 0.0, p.z, a])
	var d := _pol(3.85, 240.0)
	var g := _pol(18.5, 195.0, G)
	return [
		{"id": "ass.monks", "room": "ass.hall", "name": "a place in the Assembly", "acts": ["PRAY", "REST"], "pose": "cushion", "h": 0.155, "at": monks},
		{"id": "ass.novices", "room": "ass.hall", "name": "the row next to the light", "acts": ["PRAY", "REST"], "pose": "cushion", "h": 0.155, "at": novices},
		{"id": "ass.guests", "room": "ass.hall", "name": "an undyed cushion", "acts": ["PRAY", "PILGRIM"], "pose": "cushion", "h": 0.155, "at": guests},
		{"id": "ass.elders", "room": "ass.hall", "name": "the bench round the wall", "acts": ["PRAY", "REST"], "pose": "sit", "h": SEAT, "at": elders},
		{"id": "ass.tea", "room": "ass.hall", "name": "one of the four coppers", "acts": ["WORK"], "work": "cook", "pose": "stand", "h": 0.0, "at": tea},
		{"id": "ass.reader", "room": "ass.hall", "name": "the reader's desk", "acts": ["RITE"], "pose": "stand", "h": 0.0, "at": [[d.x, 0.0, d.z, 60.0]]},
		{"id": "ass.gong", "room": "ass.gallery", "name": "the noon gong", "acts": ["RITE", "WATCH"], "pose": "stand", "h": 0.0, "at": [[g.x * 1.03, G, g.z * 1.03, 15.0]]},
		{"id": "ass.horns", "room": "ass.gallery", "name": "a horn", "acts": ["RITE"], "pose": "stand", "h": 0.0, "at": [[_pol(21.4, 15.0).x, G, _pol(21.4, 15.0).z, 195.0], [_pol(21.4, 345.0).x, G, _pol(21.4, 345.0).z, 165.0]]},
		{"id": "ass.turner", "room": "ass.crown", "name": "the sun-turner's seat", "acts": ["WORK", "WATCH"], "work": "repair", "pose": "cushion", "h": 0.155, "at": [[4.55, CR, -1.75, 270.0]]},
	]


static func stores() -> Array:
	var out: Array = []
	for a: float in [45.0, 135.0, 225.0, 315.0]:
		var v := _pol(R - 0.42, a - 2.4, 0.955)
		var c := _pol(R - 0.36, a + 2.5, 0.955)
		out.append({"id": "ass.tea%d" % int(a), "room": "ass.hall", "kind": "vat", "good": "butter_tea", "kg": 170.0, "m3": 0.175, "p": [v.x, v.y, v.z], "n": 1})
		out.append({"id": "ass.meal%d" % int(a), "room": "ass.hall", "kind": "chest", "good": "tsampa", "kg": 50.0, "m3": 0.10, "p": [c.x, c.y, c.z], "n": 1})
	out.append({"id": "ass.glass", "room": "ass.crown", "kind": "glass", "good": "sand", "kg": 2600.0, "m3": 1.7, "p": [0.0, 23.0, 0.0], "n": 1})
	return out

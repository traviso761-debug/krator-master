extends RefCounted
## THE SLEEPING HOUSE (cells). A street of doors, three storeys high, and a small lamp over every one of them: some lit, some not. *If the lamp is lit, the door is awake.*
##
## The section: two walls 7.2 m apart, three times eighteen doors in each. Between the doors stand posts, and out of every post, at each floor, grows a bracket: a quarter of the
## house's parabola, from the wall out to the edge of a gallery. Over the third floor the same line goes on until it meets the one from across the street, and is the roof's
## rib: an upturned boat, planked lengthwise, with a ridge of oiled paper. Three times two brackets meet lower down, and carry a bridge.
##
## In the east gable stands the Order's window, and the street runs due east: the sun comes in by it at six in the morning, goes as far as the lobby, and then comes back along the
## south side, a door at a time.
##
## A hundred and eight lamps, and every one of them keeps the hours of whoever lives under it: a small one for its own door, and every sixth a larger one for the street. The
## clapper in the lobby wakes them all, from this end to the other.
##
## West of it the lobby; south of it a warm passage with the infirmary on one hand and the baths on the other; and six of the cells, each a story told by what stands in it.
const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const TAB := preload("res://longsong/ls_z_table.gd")      # a pair of sandals, a robe: "m.reed" "m.rope"
const KIT := preload("res://longsong/ls_z_kitchen.gd")      # a bar along a line, a towel

const X0 := -30.0                      # the street
const X1 := 30.0
const ZW := 3.6                        # its walls
const GZ := 2.5                        # the galleries' edge
const F := [0.0, 3.2, 6.4]
const MOUTH := [-1.56, 0.76]           # the two posts beside the passage
const SP := 9.3                        # the roof springs
const UP := 2.7
const SLOT := 0.58                     # half the ridge
const DW := 0.95                       # a door
const DH := 2.1
const DR := 1.15                       # ... of which its head
const DB := 0.10                       # how deep in the wall a leaf stands
const LAMP := Vector2(0.17, 2.46)      # out of the wall, over the floor
const STEP := 0.29                     # a stair's going
const SX := 20.45                      # its foot; its head at 24.80

## what stands in one of the six cells is told in that cell's own axes ("cell"; lp, lt, lb: where one stands, looks, and what lights up), and placed() turns it into the house's
const NOTES := [
	{"kind": "look", "id": "roll", "name": "The street, folded flat", "say": "Look at the tags", "sub": "Who is in, and who is not", "p": Vector3(-33.7, 1.5, 2.35), "reach": 2.0, "toward": Vector3(-34.95, 1.5, 2.55), "box": [-35.02, 0.90, 1.82, -34.92, 2.10, 3.28],
		"title": "Who is in", "text": "Six rows of eighteen nails, and a tag to a nail. Eleven tags have their faces to the wall: those are away.\n\nOne nail has none. Somebody keeps it polished."},
	{"kind": "look", "id": "level", "name": "A line of brass", "say": "Look along the line", "sub": "As thin as a straw, and dead straight", "p": Vector3(-15.42, 7.95, 2.95), "reach": 1.8, "wide": 0.5, "toward": Vector3(-15.42, 7.45, 3.58), "box": [-15.95, 7.40, 3.55, -14.90, 7.47, 3.62],
		"title": "Door after door", "text": "As thin as a straw, and the length of the wall. On two mornings of the year the sun runs along it like a bead on a wire.\n\nIt was meant to wake them. The clapper goes at half past four."},
	{"kind": "read", "id": "letter", "name": "Four sheets of paper", "say": "Read the letters", "sub": "None of them has been finished", "cell": "c1", "lp": Vector3(0.30, 1.4, 2.75), "reach": 1.9, "lt": Vector3(1.12, 0.36, 3.55), "lb": [0.90, 0.335, 3.24, 1.36, 0.36, 3.93],
		"title": "Dear Mother", "text": "*Dear Mother. I am well. The food is*\n\n*Dear Mother. It is very quiet here, except at half past four.*\n\n*Dear all. They have given me a broom. I believe it is important.*\n\n*Dear Mother. I have been here eleven days, and I know where everything goes now. There is a place for*"},
	{"kind": "look", "id": "count", "name": "A stick of charcoal", "say": "Look at the strokes", "sub": "It hangs where the count has got to", "cell": "c2", "lp": Vector3(0.36, 1.5, 1.15), "reach": 1.8, "lt": Vector3(1.43, 1.02, 1.66), "lb": [1.40, 0.95, 1.60, 1.46, 1.36, 1.72],
		"title": "In fives", "text": "Strokes, in fives, on every wall and over the vault. Three lines are a day, and a day is four hundred and eighty.\n\nIn the lowest rows, which are the latest, the last five has four."},
	{"kind": "read", "id": "felt", "name": "Slips of paper", "say": "Read the slips", "sub": "Pinned to the felt, each by another hand", "cell": "c3", "lp": Vector3(0.45, 1.5, 1.35), "reach": 1.8, "lt": Vector3(1.39, 1.44, 1.62), "lb": [1.35, 1.36, 1.52, 1.45, 1.52, 1.72],
		"title": "With compliments", "text": "*From the left, with respect.*\n\n*From the right, with hope.*\n\n*From overhead. Grey was all we had.*\n\n*From across the street.*\n\nThe fifth is in the hand of whoever sleeps here. *Thank you. It has got a good deal quieter.*"},
	{"kind": "look", "id": "line", "name": "A line of chalk", "say": "Look at the line", "sub": "From the door to the window", "cell": "c4", "lp": Vector3(0.04, 1.5, 0.85), "reach": 1.9, "lt": Vector3(0.02, 0.0, 1.86), "lb": [-0.26, -0.01, 1.78, 0.36, 0.09, 2.04],
		"title": "Two beds", "text": "It runs over the floor, the table and the sill, and has been drawn more than once, by both of them.\n\nIn one place it is rubbed out, as wide as a cup."},
	{"kind": "look", "id": "ring", "name": "What is on the shelf", "say": "Look at the shelf", "sub": "The rest has been given back", "cell": "c5", "lp": Vector3(0.45, 1.5, 2.20), "reach": 1.9, "lt": Vector3(1.33, 1.28, 2.50), "lb": [1.20, 1.26, 2.26, 1.44, 1.31, 2.88],
		"title": "Two things", "text": "A ring of red wax, as wide as the foot of a lamp. A paper tied with thread, and in it hair, cut all at once.\n\nThe shelf is dusted every day. Whoever does it goes round them."},
	{"kind": "look", "id": "pairs", "name": "Sandals", "say": "Look at the sandals", "sub": "From the door round to the window, and back", "cell": "c6", "lp": Vector3(0.32, 1.4, 2.90), "reach": 1.9, "lt": Vector3(0.55, 0.05, 3.92), "lb": [-0.12, -0.02, 3.74, 1.30, 0.09, 4.12],
		"title": "Forty-three pairs", "text": "One for each year, and nothing else in the room but a mat. All but one have gone through on the same side.\n\nWhoever lives here has been asked about that year, and says that it was a good one."},
	{"kind": "look", "id": "beard", "name": "A bowl, a razor, a mirror", "say": "Look at the shaving things", "sub": "The mirror has its face to the wall", "p": Vector3(-13.05, 1.5, 19.75), "reach": 2.3, "toward": Vector3(-12.25, 0.75, 21.15), "box": [-12.55, 0.60, 20.95, -11.80, 1.62, 21.41],
		"title": "Bed eleven", "text": "Whoever has this bed came in on Firaiḍē, with a cough and a clean chin. The beard is two weeks old.\n\nThe healers have written down both."},
	{"kind": "look", "id": "spring", "name": "Hot water", "say": "Look at the water", "sub": "Nobody heats it", "p": Vector3(12.9, 1.5, 19.85), "reach": 2.2, "toward": Vector3(13.2, 0.9, 21.05), "box": [11.40, 0.40, 20.95, 13.60, 1.06, 21.41],
		"title": "In that order", "text": "It comes out of the hill hot. First it goes through a wall, for the sick; then it comes here; then it runs beside the passage, and is lukewarm at the street.\n\nThe sick, the dirty, the merely cold. The order has never been discussed."},
]

const HOLDS := [
	{"is": "press", "id": "cel.soap", "p": Vector3(1.63, 0.0, 19.45), "yaw": 90.0, "w": 1.1, "d": 0.42, "h": 1.7, "name": "The bathers' cupboard", "sub": "It smells of eight things at once", "says": "Soap, by the brick. Cloths, by the stack. The top shelf is kept for a boat, much repaired, which belongs to nobody. It is out.",
		"in": [{"name": "Soap", "sub": "One cuts off what one needs", "with": [["soap", 3]]}, {"name": "For afterwards", "sub": "Somebody sees to it that there is always some", "with": [["tea", 1], ["apricots", 3]]}]},
	{"is": "basket", "id": "cel.night", "p": Vector3(-8.76, 0.455, 16.0), "yaw": 0.0, "w": 0.40, "d": 0.28, "h": 0.24, "name": "What goes round at night", "sub": "From bed to bed, at eleven and at three", "says": "Honey, a spoon, something bitter in a very small bottle. A list of who may have two.",
		"in": [{"name": "In the basket", "sub": "The bitter thing is for the cough. The honey is for the bitter thing", "with": [["honey", 1], ["vial", 2], ["herbs", 1]]}]},
	{"is": "coffer", "id": "cel.wait", "p": Vector3(29.55, 0.0, -2.35), "yaw": 270.0, "w": 1.2, "d": 0.5, "h": 0.55, "name": "Things that are waiting", "sub": "They are aired in spring", "says": "Eleven parcels in brown cloth, each with a tag. Under them a twelfth, a small one, which has been wrapped again not long ago.",
		"in": [{"name": "On top", "sub": "It is not tied to anything", "with": [["beads", 1], ["scarf", 1]]}]},
]

const LIES := [
	["beads", -31.92, 0.455, 3.72, 82.0, "Put down for a moment, some time ago", 1],
	["apricots", -0.40, 0.455, 21.10, 20.0, "For whoever has to wait", 2],
	["soap", 21.05, 0.45, 21.12, 40.0, "It smells of nothing at all, and took somebody four years", 1],
]

const HINTS := {
	"Strike the board": {"kind": "use", "id": "strike", "name": "A plank on two ropes", "sub": "The mallet has worn a hollow in it, nearly through"},
	"Listen at the horn": {"kind": "use", "id": "listen", "name": "A horn in the wall", "sub": "It goes down into the rock", "box": [-6.27, 1.04, -6.58, -6.05, 1.33, -6.32]},
	"Give the bed a push": {"kind": "use", "id": "push", "name": "Somebody asleep", "sub": "With great conviction"},
	"Pull the cord": {"kind": "use", "id": "cord", "name": "A cord", "sub": "There is a pail at the other end of it"},
	"Lie down": {"kind": "use", "id": "lie", "name": "An empty bed", "sub": "The ceiling over it has been painted"},
	"Open a drawer": {"kind": "use", "id": "drawer", "name": "The healers' press", "sub": "Ninety-nine drawers. The tree beside it has a hundred leaves", "box": [-5.93, -0.02, 20.48, -3.54, 2.12, 21.10]},
	"Sit against the tiles": {"kind": "use", "id": "warm", "name": "A wall that is warm", "sub": "There is always room for one more", "box": [-30.05, 0.36, 13.9, -28.80, 1.60, 18.1]},
}
const LINES := {"strike": ["Clapper"], "push": ["Asleep"], "cord": ["Pail"]}


static func placed(q: Dictionary) -> Dictionary:
	if not q.has("cell"):
		return {}
	var f := within(q["cell"])
	var a: Array = q["lb"]
	var b: AABB = (f * AABB(Vector3(a[0], a[1], a[2]), Vector3(a[3] - a[0], a[4] - a[1], a[5] - a[2]))).abs()
	return {"p": f * (q["lp"] as Vector3), "toward": f * (q["lt"] as Vector3), "box": [b.position.x, b.position.y, b.position.z, b.end.x, b.end.y, b.end.z]}


# ------------------------------------------------------------------ the stuffs
static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	LsMats.variant(m, "m.lime", "m.lime.cel", {"tint": "f6e8d0", "gain": 0.86, "nscale": 0.16})
	LsMats.variant(m, "m.lime", "m.dado.cel", {"tint": "8a3428", "gain": 0.52, "rough_mul": 0.8, "nscale": 0.16})
	LsMats.variant(m, "m.lime", "m.ochre.cel", {"tint": "dca050", "gain": 0.66})
	LsMats.variant(m, "m.timb", "m.beam.cel", {"tint": "b87848", "gain": 0.62, "rough_mul": 0.75, "nscale": 0.6})
	LsMats.variant(m, "m.beam.cel", "m.beamr.cel", {"cast": false})      # (the roof's: the light over the street hangs among them, and whatever throws a shadow before a wide lamp is cut into pieces a third as long as it is far from it)
	LsMats.variant(m, "m.timb", "m.rail.cel", {"tint": "c8844c", "gain": 0.80, "rough_mul": 0.50, "nscale": 0.4})
	LsMats.variant(m, "m.timb", "m.leaf.cel", {"tint": "c08a5c", "gain": 0.86, "rough_mul": 0.7, "nscale": 0.8})
	LsMats.variant(m, "m.timb", "m.leafd.cel", {"tint": "7c5238", "gain": 0.70, "rough_mul": 0.7, "nscale": 0.8})
	LsMats.variant(m, "m.timb", "m.leafr.cel", {"tint": "a83c28", "gain": 0.62, "rough_mul": 0.7, "nscale": 0.7})
	LsMats.variant(m, "m.timb", "m.leafg.cel", {"tint": "6c7458", "gain": 0.66, "rough_mul": 0.75, "nscale": 0.7})
	LsMats.variant(m, "m.pale", "m.leafn.cel", {"tint": "e8c494", "gain": 0.92})
	m.call("add", "m.board.cel", {"lib": "wood.reclaimed", "tile": 2.2, "tint": "c08050", "gain": 0.62, "sat": 1.0, "nscale": 1.0, "macro_k": 0.4, "rough_mul": 0.8, "spec": 0.25})
	LsMats.variant(m, "m.board.cel", "m.boardr.cel", {"cast": false})
	m.call("add", "f.wood.cel", {"lib": "wood.reclaimed", "tile": 1.9, "tint": "b8875c", "gain": 0.72, "sat": 1.0, "nscale": 0.7, "macro_k": 0.3, "rough_mul": 0.55, "spec": 0.35})
	LsMats.variant(m, "f.flag", "f.flag.cel", {"tint": "ecd8bc", "gain": 1.75, "rough_mul": 0.62, "tile": 1.7, "slab": Vector2(0.80, 0.62), "joint": 0.008, "joint_col": Vector3(0.08, 0.07, 0.055), "cast": false})
	LsMats.variant(m, "f.dark", "f.dark.cel", {"rough_mul": 0.42, "nscale": 0.35, "slab": Vector2(1.6, 1.0), "joint": 0.005, "cast": false})
	LsMats.variant(m, "m.hone", "m.hone.cel", {"tint": "f0dec4", "gain": 0.86, "rough_mul": 0.7})
	var r := ShaderMaterial.new()
	r.shader = load("res://longsong/shaders/ls_cells_ridge.gdshader")
	r.set_shader_parameter("alb", m.call("tex", "paper.parchment", "albedo"))
	m.call("add", "p.ridge", {"mat": r, "cast": false, "gi": Color(0.5, 0.52, 0.56)})
	var st := ShaderMaterial.new()
	st.shader = load("res://longsong/shaders/ls_table_steam.gdshader")
	m.call("add", "m.steam.cel", {"mat": st, "cast": false, "gi": Color(0, 0, 0)})
	LsMats.variant(m, "m.steam.cel", "m.mist.cel", {"foot": 0.40, "broad": 0.47, "speed": 0.10, "dens": 0.30, "fine": 0.8})
	LsMats.variant(m, "m.lime", "m.limew.cel", {"tint": "fbf2e0", "gain": 1.0, "nscale": 0.16})
	LsMats.variant(m, "m.lime", "m.limec.cel", {"tint": "fce4be", "gain": 1.02, "nscale": 0.12})      # (a cell that somebody lives in; and one whose lamp has burnt under the same vault for forty-three years)
	LsMats.variant(m, "m.lime", "m.limeo.cel", {"tint": "f0c684", "gain": 0.86, "nscale": 0.12})
	LsMats.variant(m, "m.lime", "m.limes.cel", {"tint": "fdf0da", "gain": 1.12, "nscale": 0.12, "cast": false})      # (the infirmary: the whitest in the house)
	LsMats.variant(m, "m.lime", "m.limeg.cel", {"tint": "fbf2e0", "gain": 0.94, "nscale": 0.16})      # (the little garden's, and nobody else's: a mesh takes its bounce from two boxes at most, and a stuff is one mesh)
	LsMats.variant(m, "p.oil", "p.oil.cel", {"ribs": 0.052})      # (paper that is lit when it gets dark: `_light`)
	LsMats.variant(m, "m.lime", "m.dado.two", {"tint": "e0963c", "gain": 0.80, "nscale": 0.12, "rough_mul": 0.8})
	LsMats.variant(m, "m.lime", "m.straw.cel", {"tint": "f6cf8c", "gain": 1.04, "nscale": 0.16})
	LsMats.variant(m, "m.lime", "m.lime.wet", {"tint": "e6e0d0", "gain": 0.86, "nscale": 0.16, "rough_mul": 0.60})
	LsMats.variant(m, "m.lime", "m.dado.sick", {"tint": "b4c2a4", "gain": 0.84, "nscale": 0.12, "rough_mul": 0.7, "cast": false})
	m.call("add", "m.tadel.cel", {"lib": "plaster", "tile": 3.1, "tint": "d09470", "gain": 1.02, "sat": 0.4, "calm": 0.25, "nscale": 0.30, "macro_k": 0.45, "rough_mul": 0.52, "spec": 0.5, "cast": false})
	LsMats.variant(m, "m.hone", "m.hone.rib", {"tint": "fff0da", "gain": 1.12, "rough_mul": 0.6})
	LsMats.variant(m, "m.hone", "m.hone.slab", {"tint": "f4ead8", "gain": 1.0, "rough_mul": 0.38})
	m.call("add", "f.scrub.cel", {"lib": "wood.reclaimed", "tile": 1.9, "tint": "e6cca0", "gain": 1.02, "sat": 0.7, "nscale": 0.6, "macro_k": 0.3, "rough_mul": 0.9, "spec": 0.25, "cast": false})
	var dr := ShaderMaterial.new()
	dr.shader = load("res://longsong/shaders/ls_cells_dream.gdshader")
	dr.set_shader_parameter("alb", m.call("tex", "plaster.white_stucco_02", "albedo"))
	dr.set_shader_parameter("nrm", m.call("tex", "plaster.white_stucco_02", "normal"))
	m.call("add", "m.dream.cel", {"mat": dr, "cast": false, "gi": Color(0.40, 0.33, 0.25)})
	LsMats.variant(m, "m.lime", "m.chalk.cel", {"tint": "ffffff", "gain": 1.12, "nscale": 0.1})
	LsMats.variant(m, "m.lime", "m.smear.cel", {"tint": "f4ead8", "gain": 0.62, "nscale": 0.1})
	LsMats.variant(m, "m.lime", "m.herbp.cel", {"tint": "8a62a8", "gain": 0.34, "nscale": 0.1})
	LsMats.variant(m, "m.brick", "m.brick.cel", {"tint": "f0bc8c", "gain": 0.92, "tile": 1.1, "nscale": 0.7})
	LsMats.variant(m, "f.brick", "f.tile.cel", {"tint": "f6d0a8", "gain": 1.12, "rough_mul": 0.66, "cast": false})
	LsMats.variant(m, "f.flag", "f.bath.cel", {"tint": "cfd8c8", "gain": 1.45, "rough_mul": 0.36, "tile": 1.7, "slab": Vector2(0.92, 0.60), "joint": 0.007, "joint_col": Vector3(0.10, 0.10, 0.085), "cast": false})
	LsMats.variant(m, "c.white", "c.linen", {"tint": "f2e8d6", "gain": 2.05})
	LsMats.variant(m, "c.white", "c.sheet.cel", {"tint": "f8f0e2", "gain": 2.7})
	LsMats.variant(m, "m.brass", "m.brass.cop", {"tint": "f0a070", "gain": 0.95, "rough_add": 0.06})
	LsMats.variant(m, "m.moss", "m.leafy.cel", {"tint": "9cb45c", "gain": 0.95, "tile": 0.45, "rough_mul": 0.7})
	LsMats.variant(m, "m.lack", "m.hair.cel", {"tint": "3a2a20", "gain": 0.5})
	m.call("add", "c.quilt.cel", {"lib": "cloth.quilted", "tile": 0.55, "tint": "b06a48", "gain": 0.72, "sat": 1.0, "nscale": 1.0, "spec": 0.2, "both": true})
	m.call("add", "m.waxr.cel", {"lib": "wax.tallow", "tile": 0.3, "tint": "b8241a", "gain": 0.42, "sat": 1.0, "nscale": 0.4, "rough_mul": 0.6, "spec": 0.5})
	m.call("add", "m.gravel.cel", {"lib": "ground.gravel019", "tile": 1.3, "tint": "f0e8d8", "gain": 1.1, "sat": 0.6, "nscale": 1.0, "spec": 0.2})
	for q: Array in [["m.leaf1.cel", "a6cc98", 0.52], ["m.leaf2.cel", "f0bc58", 0.86], ["m.leaf3.cel", "d8603c", 0.50], ["m.leaf4.cel", "eef2dc", 1.05]]:      # (what the tree's leaves have been dipped in)
		m.call("add", q[0], {"lib": "ceramic.celadon.glazed", "tile": 0.6, "tint": q[1], "gain": q[2], "sat": 0.8, "nscale": 0.3, "rough_mul": 0.5, "spec": 0.6, "cast": false})
	LsMats.variant(m, "m.pot", "m.leaf0.cel", {"tint": "f0c8a0", "gain": 1.05, "rough_mul": 0.42, "spec": 0.5})
	m.call("add", "m.glaze.cel", {"lib": "ceramic.celadon.glazed", "tile": 0.6, "tint": "d8ecd4", "gain": 0.9, "sat": 1.0, "nscale": 0.4, "rough_mul": 0.6, "spec": 0.55})
	for q: Array in [["m.tile.sea", 0.105, Vector3(0.17, 0.36, 0.28), Vector3(0.045, 0.16, 0.125), Vector3(0.40, 0.44, 0.30), 17.0, Vector3(0.34, 0.34, 0.24)], ["m.tile.pale", 0.105, Vector3(0.64, 0.56, 0.42), Vector3(0.50, 0.39, 0.25), Vector3(0.42, 0.22, 0.10), 31.0, Vector3(0.46, 0.30, 0.18)],
		["m.tile.ochre", 0.105, Vector3(0.58, 0.31, 0.09), Vector3(0.30, 0.12, 0.03), Vector3(0.10, 0.21, 0.16), 19.0, Vector3(0.44, 0.26, 0.12)], ["m.tile.pool", 0.031, Vector3(0.05, 0.21, 0.36), Vector3(0.012, 0.055, 0.17), Vector3(0.42, 0.33, 0.12), 43.0, Vector3(0.12, 0.26, 0.32)]]:
		var t := ShaderMaterial.new()
		t.shader = load("res://longsong/shaders/ls_cells_tile.gdshader")
		t.set_shader_parameter("s", q[1])
		t.set_shader_parameter("jw", 0.0055 if q[1] > 0.05 else 0.0028)
		t.set_shader_parameter("pale", q[2])
		t.set_shader_parameter("deep", q[3])
		t.set_shader_parameter("odd", q[4])
		t.set_shader_parameter("few", q[5])
		t.set_shader_parameter("rim", q[6])
		t.set_shader_parameter("worn", 0.5 if q[0] == "m.tile.ochre" else 0.0)
		var me: Vector3 = (q[2] as Vector3).lerp(q[3], 0.35)
		m.call("add", q[0], {"mat": t, "gi": Color(me.x, me.y, me.z), "cast": false})
	for q: Array in [["water.hot", 0.022, 1.5, Vector2(0.0, 0.0)], ["water.run", 0.030, 3.2, Vector2(0.10, -0.16)]]:
		var w := ShaderMaterial.new()
		w.shader = load("res://longsong/shaders/ls_cells_pool.gdshader")
		w.set_shader_parameter("ripple", q[1])
		w.set_shader_parameter("scale", q[2])
		w.set_shader_parameter("run_", q[3])
		w.render_priority = -1      # (before the steam over it)
		m.call("add", q[0], {"mat": w, "cast": false, "gi": Color(0.03, 0.10, 0.13)})
	var fw := ShaderMaterial.new()
	fw.shader = load("res://longsong/shaders/ls_cells_fall.gdshader")
	m.call("add", "water.fall", {"mat": fw, "cast": false, "gi": Color(0, 0, 0)})
	var wt := ShaderMaterial.new()      # (a basin is quieter than a pond)
	wt.shader = load("res://sanctum/shaders/sn_water.gdshader")
	wt.set_shader_parameter("ripple", 0.010)
	wt.set_shader_parameter("scale", 1.7)
	wt.set_shader_parameter("rough", 0.05)
	m.call("add", "water.b", {"mat": wt, "gi": Color(0.02, 0.03, 0.04), "cast": false})
	for q: Array in [["m.count.cel", 2.2, 0.30], ["m.countv.cel", 1.2, -0.10]]:      # the walls, and the vault, of whoever counts
		var c := ShaderMaterial.new()
		c.shader = load("res://longsong/shaders/ls_cells_count.gdshader")
		c.set_shader_parameter("alb", m.call("tex", "plaster.white_stucco_02", "albedo"))
		c.set_shader_parameter("nrm", m.call("tex", "plaster.white_stucco_02", "normal"))
		c.set_shader_parameter("head", q[1])
		c.set_shader_parameter("foot", q[2])
		c.set_shader_parameter("short_", 5.0 if q[0] == "m.count.cel" else 400.0)
		m.call("add", q[0], {"mat": c, "gi": Color(0.52, 0.46, 0.38)})
	var wo := ShaderMaterial.new()
	wo.shader = load("res://longsong/shaders/ls_cells_worn.gdshader")
	for q: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
		wo.set_shader_parameter(q[0], m.call("tex", "wood.reclaimed", q[1]))
	wo.set_shader_parameter("way", PackedVector2Array(WAY))
	m.call("add", "f.worn.cel", {"mat": wo, "gi": Color(0.24, 0.16, 0.10)})
	var bo := ShaderMaterial.new()
	bo.shader = load("res://longsong/shaders/ls_cells_board.gdshader")
	for q: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
		bo.set_shader_parameter(q[0], m.call("tex", "wood.timber", q[1]))
	bo.set_shader_parameter("at", Vector2(HIT.y, HIT.x))
	m.call("add", "m.struck.cel", {"mat": bo, "gi": Color(0.16, 0.10, 0.06)})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(-33.0, 0.1, 0.6), -90.0])
	var all := doors()
	_floor(k)
	_walls(k, all)
	_galleries(k)
	for e: float in [0.0, PI]:      # the stairs: on the north side in the west, and the same turned about
		k.push(k.at(Vector3.ZERO, e))
		_stairs(k, e == 0.0)
		k.pop()
	_bridge(k, 3.2, F[1])
	for x: float in [-12.8, 12.8]:
		_bridge(k, x, F[2])
	_roof(k)
	_gables(k)
	_doors(k, all)
	_level(k, all)
	TAB.apart(k, z, ".lob", func() -> void:
		_lobby(k, z)
		_hangs(k, z, all))
	_props(k, all)
	_cells(k, z)
	TAB.apart(k, z, ".pas", func() -> void: _cross(k, z))
	TAB.apart(k, z, ".sic", func() -> void: _sick(k, z))
	TAB.apart(k, z, ".bat", func() -> void: _bath(k, z))
	_light(z)
	_lamps(z, all)
	_do(k, z)


static func box2(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func roof(z: float) -> float:
	return SP + UP * (1.0 - z * z / (ZW * ZW))


# ------------------------------------------------------------------ the doors: a hundred and eight
## x, s (-1: the north side), t (the floor), n (0..17 from the west), id (which of the six it is, "" for the others), h (its own number, for whatever is left to chance),
## away: eleven have been locked for a while; the twelfth is c5
const AWAY := [[0, -1, 4], [0, 1, 11], [1, -1, 2], [1, -1, 9], [1, -1, 15], [1, 1, 6], [1, 1, 12], [2, -1, 5], [2, -1, 11], [2, 1, 1], [2, 1, 14]]
static func doors() -> Array:
	var out: Array = []
	for t in 3:
		for s: float in [-1.0, 1.0]:
			for n in 18:
				var x := -27.2 + 3.2 * n
				var id := ""
				if t == 0:
					id = ({1: "c1", 7: "c2", 13: "c3"} if s < 0.0 else {3: "c4", 13: "c5", 16: "c6"}).get(n, "")
					if s > 0.0 and n in [8, 9]:      # (the warm passage wants its place)
						x = -2.45 if n == 8 else 1.74
				out.append({"x": x, "s": s, "t": t, "n": n, "id": id, "h": absi(hash([t, int(s) + 5, n, "door"])), "away": id == "c5" or AWAY.has([t, int(s), n])})
	return out


# ------------------------------------------------------------------ the floor
static func _floor(k: Kit) -> void:
	for s: float in [-1.0, 1.0]:
		k.flat("f.flag.cel", box2(X0, minf(s * ZW, s * 1.18), X1, maxf(s * ZW, s * 1.18)), 0.0)
		k.flat("m.hone.cel", box2(X0, minf(s * 1.18, s * 1.02), X1, maxf(s * 1.18, s * 1.02)), 0.002)
	k.flat("f.dark.cel", box2(X0, -1.02, X1, 1.02), 0.001)
	k.flat("f.flag.cel", box2(X0 - 1.0, -1.4, X0, 1.4), 0.0)
	k.flat("f.flag.cel", box2(X1, -0.6, X1 + 1.2, 0.6), 0.0)
	k.sol_floor(box2(X0 - 1.1, -ZW - 0.6, X1 + 1.3, ZW + 0.9), 0.0, 0.6)


# ------------------------------------------------------------------ the walls
static func _walls(k: Kit, all: Array) -> void:
	for t in 3:
		for s: float in [-1.0, 1.0]:
			var run := M.Flat.new(Vector2(X0, s * ZW), Vector2(X1, s * ZW), Vector2.ZERO)
			var ops: Array = []
			var gaps: Array = []
			for d: Dictionary in all:
				if d["t"] != t or d["s"] != s:
					continue
				var op := {"s": float(d["x"]) - X0, "w": DW, "y": F[t], "h": DH, "rise": DR, "n": 16, "nosill": true}
				if d["id"] == "":
					op.merge({"shut": true, "deep": DB + 0.03})
				else:
					op["deep"] = 0.25
				ops.append(op)
				gaps.append(Vector2(float(op["s"]) - 0.66, float(op["s"]) + 0.66))
			if t == 0 and s > 0.0:
				ops.append({"s": -0.4 - X0, "w": 1.8, "h": 2.6, "rise": 1.45, "n": 24, "nosill": true, "deep": 0.25, "trim": ["m.hone.cel", 0.14, 0.03]})
				gaps.append(Vector2(-0.4 - X0 - 1.04, -0.4 - X0 + 1.04))
			M.wall(k, "m.lime.cel", run, 0.5, F[t], F[t + 1] if t < 2 else SP, ops, {"solid": t > 0})
			if t == 0:
				var ways: Array = ops.filter(func(q: Dictionary) -> bool: return not q.get("shut", false)).map(func(q: Dictionary) -> Array: return [float(q["s"]) + X0, float(q["w"]) * 0.5, float(q["h"]) - 0.08])
				_piers(k, true, X0, X1, s * ZW, s * (ZW + 0.5), F[1], ways)
			P.strip(k, "m.dado.cel", run, F[t], F[t] + 0.92, 0.004, gaps)
			P.strip(k, "m.ochre.cel", run, F[t] + 0.945, F[t] + 0.965, 0.004, gaps)
	# the posts, between the doors
	for i in range(-9, 10):
		for s: float in [-1.0, 1.0]:
			var x := 3.2 * i
			var over := i == 0 and s > 0.0      # (the passage opens under it: what it carries comes down on either side)
			k.bx("m.beam.cel", x - 0.10, F[1] if over else 0.0, minf(s * ZW, s * (ZW - 0.09)), x + 0.10, SP, maxf(s * ZW, s * (ZW - 0.09)), 0.012, "n" if s < 0.0 else "s")
			for c: float in (MOUTH if over else [x]):
				var w := 0.12 if over else 0.15
				if over:
					k.bx("m.beam.cel", c - 0.10, 0.0, ZW - 0.09, c + 0.10, F[1] - 0.07, ZW, 0.012, "s")
				k.bx("m.hone.cel", c - w, 0.0, minf(s * ZW, s * (ZW - 0.15)), c + w, 0.26, maxf(s * ZW, s * (ZW - 0.15)), 0.02, "bn" if s < 0.0 else "bs")


## what one runs into where a wall has a narrow door: the mason leaves a door's collider as low as the haunches of its arch, and under this house's small ones nobody can
## stand. A wall along x (or z) from a to b, from d0 to d1 deep; ways: [the middle, half its breadth, how high] of each
static func _piers(k: Kit, along_x: bool, a: float, b: float, d0: float, d1: float, y1: float, ways: Array) -> void:
	ways = ways.duplicate()
	ways.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
	var lo := minf(d0, d1)
	var hi := maxf(d0, d1)
	var f := a
	for q: Array in ways + [[b, 0.0, 0.0]]:
		var g0: float = float(q[0]) - float(q[1])
		var g1: float = float(q[0]) + float(q[1])
		if g0 - f > 0.01:
			if along_x:
				k.sol_box(f, 0.0, lo, g0, y1, hi)
			else:
				k.sol_box(lo, 0.0, f, hi, y1, g0)
		if g1 - g0 > 0.01:
			if along_x:
				k.sol_box(g0, q[2], lo, g1, y1, hi)
			else:
				k.sol_box(lo, q[2], g0, hi, y1, g1)
		f = g1


# ------------------------------------------------------------------ the galleries
const BAR := [Vector2(-0.5, 0.0), Vector2(-0.5, 1.0), Vector2(0.5, 1.0), Vector2(0.5, 0.0), Vector2(-0.5, 0.0)]


## a bracket (part): the wall at z 0, the gallery's floor at y 0; out of the wall and up to the edge
static func _bracket(k: Kit) -> String:
	if k.has_part("cel_bracket"):
		return "cel_bracket"
	var p := k.part("cel_bracket", 0.0)
	var pts := PackedVector3Array()
	for j in 9:
		var q := 1.0 - pow(1.0 - j / 8.0, 1.6)
		pts.append(Vector3(0, -0.20 - 1.18 * (1.0 - q) * (1.0 - q), (ZW - GZ - 0.03) * q))
	KIT._along(p, "m.beam.cel", pts, Vector3.RIGHT, Vector3(0, -1, 0.4), 0.12, 0.15, PackedVector2Array(BAR))
	p.bx("m.beam.cel", -0.045, -0.20, 0.0, 0.045, -0.07, ZW - GZ, 0.0, "nst")
	p.push(p.at(Vector3(0, -0.50, ZW - GZ - 0.06)))      # what it ends in
	p.lathe("m.rail.cel", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.034, 0.016), Vector2(0.050, 0.06), Vector2(0.030, 0.10), Vector2(0.056, 0.125), Vector2(0.058, 0.30)]), 10)
	p.pop()
	return "cel_bracket"


static func _galleries(k: Kit) -> void:
	for t in [1, 2]:
		var y: float = F[t]
		for s: float in [-1.0, 1.0]:
			var a := minf(s * ZW, s * GZ)
			var b := maxf(s * ZW, s * GZ)
			_planks(k, "f.wood.cel", X0, a, X1, b, y, 1.0)
			_planks(k, "m.board.cel", X0, a, X1, b, y - 0.07, -1.0)
			k.bx("m.beam.cel", X0, y - 0.20, minf(s * (GZ + 0.10), s * GZ), X1, y + 0.006, maxf(s * (GZ + 0.10), s * GZ), 0.012, "ew")
			k.sol_box(X0, y - 0.20, a, X1, y, b)
			for i in 75:
				var x := X0 + 0.8 * i + 0.4
				if i % 4 != 1:
					k.bx("m.beam.cel", x - 0.035, y - 0.17, a, x + 0.035, y - 0.07, b, 0.0, "nst")
			for i in range(-9, 10):
				if (t == 1 and i == 1) or (t == 2 and absi(i) == 4):
					continue
				for x: float in ([3.2 * i] if t == 2 or i != 0 or s < 0.0 else MOUTH):
					k.put(_bracket(k), k.at(Vector3(x, y, s * ZW), 0.0 if s < 0.0 else PI))
			# the rail, and where it lets one through
			var open: Array = []
			if t == 1:
				open = [[-25.70, -24.80], [-20.45, -19.55], [2.65, 3.75]] if s < 0.0 else [[2.65, 3.75], [19.55, 20.45], [24.80, 25.70]]
			else:
				open = [[-25.70, -24.80], [-13.35, -12.25], [12.25, 13.35]] if s < 0.0 else [[-13.35, -12.25], [12.25, 13.35], [24.80, 25.70]]
			var from := X0
			for q: Array in open + [[X1, X1]]:
				_rail(k, Vector3(from, y, s * (GZ + 0.05)), Vector3(q[0], y, s * (GZ + 0.05)))
				from = q[1]


## boards along x, seen from above (up 1) or from below (-1)
static func _planks(k: Kit, key: String, x0: float, z0: float, x1: float, z1: float, y: float, up: float) -> void:
	var n := Vector3(0, up, 0)
	var m := maxi(1, ceili((x1 - x0) / 7.5))
	for j in m:
		var a := lerpf(x0, x1, float(j) / m)
		var b := lerpf(x0, x1, float(j + 1) / m)
		M.q4(k, key, [Vector3(a, y, z0), Vector3(b, y, z0), Vector3(b, y, z1), Vector3(a, y, z1)], [n, n, n, n], [Vector2(z0, a), Vector2(z0, b), Vector2(z1, b), Vector2(z1, a)])


## a rail from a to b (their feet; it may climb): posts, a hand's bar, staves
static func _rail(k: Kit, a: Vector3, b: Vector3, solid := true) -> void:
	var l := Vector2(b.x - a.x, b.z - a.z).length()
	if l < 0.05:
		return
	if not k.has_part("cel_stave"):
		var p := k.part("cel_stave", 0.0)
		p.bx("m.rail.cel", -0.013, 0.10, -0.013, 0.013, 0.95, 0.013, 0.0, "tb")
		p = k.part("cel_post", 0.0)
		p.bx("m.rail.cel", -0.042, 0.0, -0.042, 0.042, 1.06, 0.042, 0.0, "b")
		p.lathe("m.rail.cel", PackedVector2Array([Vector2(0.020, 1.06), Vector2(0.046, 1.085), Vector2(0.040, 1.12), Vector2(0.0, 1.14)]), 7)
	var up := Vector3.UP
	P.slope(k, "m.rail.cel", a + up * 0.985, b + up * 0.985, 0.075, 0.055)
	P.slope(k, "m.rail.cel", a + up * 0.115, b + up * 0.115, 0.045, 0.045)
	var m := maxi(1, roundi(l / 1.6))
	var d := (b - a) / m
	for j in m + 1:
		k.put("cel_post", k.at(a + d * j))
	for j in m:
		var c := maxi(1, roundi(l / m / 0.20))
		for i in range(1, c):
			k.put("cel_stave", k.at(a + d * (j + float(i) / c)))
	if solid:
		var w := Vector3(-(b.z - a.z), 0, b.x - a.x).normalized() * 0.04
		var pts := PackedVector3Array()
		for q: Vector3 in [a, b]:
			for e: float in [-1.0, 1.0]:
				pts.append(q + w * e)
				pts.append(q + w * e + up * 1.05)
		k.sol_hull(pts)


# ------------------------------------------------------------------ the stairs: two flights, one over the other
static func _stairs(k: Kit, first: bool) -> void:
	var z0 := -GZ
	var z1 := -GZ + 1.15
	for t in 2:
		var y: float = F[t]
		var foot := Vector3(-SX, y, 0)
		for i in range(1, 16):
			k.bx("f.wood.cel", -SX - STEP * i - 0.0, y + 0.2 * i - 0.045, z0 + 0.04, -SX - STEP * (i - 1) + 0.03, y + 0.2 * i, z1 - 0.04, 0.008)
			if first and t == 0 and i <= 10:      # (each has a round patch in it, where a hollow was)
				k.push(k.at(Vector3(-SX - STEP * (i - 0.5) + 0.01, y + 0.2 * i, z0 + (0.24 if i % 2 == 0 else 0.62) + 0.02 * (i % 3))))
				k.lathe("m.leafn.cel", PackedVector2Array([Vector2(0.112, 0.0005), Vector2(0.110, 0.0022)]), 22)
				k.flat("m.leafn.cel", P._disc(0.110, 22), 0.0022)
				k.pop()
			k.bx("m.board.cel", -SX - STEP * (i - 1) - 0.022, y + 0.2 * (i - 1), z0 + 0.04, -SX - STEP * (i - 1), y + 0.2 * i - 0.045, z1 - 0.04, 0.0, "ns")
		k.bx("m.board.cel", -SX - STEP * 15 - 0.022, y + 3.0, z0 + 0.04, -SX - STEP * 15, y + 3.12, z1 - 0.04, 0.0, "ns")
		var a := Vector3(-SX + 0.10, y + 0.02, 0)
		var b := Vector3(-SX - STEP * 15, y + 3.02, 0)
		for q: float in [z0 + 0.025, z1 - 0.025]:
			P.slope(k, "m.beam.cel", a + Vector3(0, 0, q), b + Vector3(0, 0, q), 0.05, 0.30)
		var n := (b - a).cross(Vector3.BACK).normalized()
		n = n if n.y < 0.0 else -n
		k.quad("m.board.cel", a + Vector3(0, -0.10, z0 + 0.04), a + Vector3(0, -0.10, z1 - 0.04), b + Vector3(0, -0.10, z1 - 0.04), b + Vector3(0, -0.10, z0 + 0.04), n)      # (from below)
		var hull := PackedVector3Array()
		for q: float in [z0, z1]:
			hull.append_array(PackedVector3Array([Vector3(-SX + STEP, y, q), Vector3(-SX - STEP * 15, y + 3.2, q), Vector3(-SX - STEP * 15, y + 2.84, q), Vector3(-SX - 0.1, y - 0.0, q)]))
		k.sol_hull(hull)
		for q: float in [z0 + 0.03, z1 - 0.03]:
			_rail(k, foot + Vector3(0.0, 0.06, q), Vector3(-SX - STEP * 15, y + 3.2, q))
		# its head, a landing; and what holds that up
		_deck(k, -25.70, z0, -24.80, z1, y + 3.2)
		_rail(k, Vector3(-24.80, y + 3.2, z1 - 0.03), Vector3(-25.67, y + 3.2, z1 - 0.03))
		_rail(k, Vector3(-25.67, y + 3.2, z1 - 0.03), Vector3(-25.67, y + 3.2, z0))
	k.bx("m.beam.cel", -25.70, 0.0, z1 - 0.10, -25.58, F[2] - 0.12, z1 + 0.02, 0.012, "bt")
	k.sol_box(-25.70, 0.0, z1 - 0.10, -25.58, F[2], z1 + 0.02)
	# where the second begins, over the foot of the first
	_deck(k, -SX, z0, -19.55, z1, F[1])
	_rail(k, Vector3(-SX, F[1], z1 - 0.03), Vector3(-19.58, F[1], z1 - 0.03))
	_rail(k, Vector3(-19.58, F[1], z1 - 0.03), Vector3(-19.58, F[1], z0))
	k.bx("m.beam.cel", -19.68, 0.0, z1 - 0.10, -19.56, F[1] - 0.12, z1 + 0.02, 0.012, "bt")
	k.sol_box(-19.68, 0.0, z1 - 0.10, -19.56, F[1], z1 + 0.02)


## a floor of boards on a frame
static func _deck(k: Kit, x0: float, z0: float, x1: float, z1: float, y: float) -> void:
	_planks(k, "f.wood.cel", x0, z0, x1, z1, y + 0.002, 1.0)
	_planks(k, "m.board.cel", x0, z0, x1, z1, y - 0.12, -1.0)
	k.bx("m.beam.cel", x0, y - 0.20, z0, x1, y, z0 + 0.06, 0.006, "t")
	k.bx("m.beam.cel", x0, y - 0.20, z1 - 0.06, x1, y, z1, 0.006, "t")
	k.bx("m.beam.cel", x0, y - 0.20, z0 + 0.06, x0 + 0.06, y, z1 - 0.06, 0.0, "tns")
	k.bx("m.beam.cel", x1 - 0.06, y - 0.20, z0 + 0.06, x1, y, z1 - 0.06, 0.0, "tns")
	k.sol_box(x0, y - 0.20, z0, x1, y, z1)


## where two brackets do not stop until they meet
static func _bridge(k: Kit, x: float, y: float) -> void:
	_deck(k, x - 0.55, -GZ - 0.02, x + 0.55, GZ + 0.02, y)
	for e: float in [-1.0, 1.0]:
		var pts := PackedVector3Array()
		for j in 25:
			var q := -1.0 + j / 12.0
			q = signf(q) * (1.0 - pow(1.0 - absf(q), 1.25))
			pts.append(Vector3(x + e * 0.46, y - 0.20 - 0.98 * q * q, ZW * q))
		KIT._along(k, "m.beam.cel", pts, Vector3.RIGHT, Vector3.DOWN, 0.13, 0.17, PackedVector2Array(BAR))
		_rail(k, Vector3(x + e * 0.52, y, -GZ), Vector3(x + e * 0.52, y, GZ))
		for s: float in [-1.0, 1.0]:      # each foot of it on a stone
			var c := x + e * 0.46
			var a := box2(c - 0.075, minf(s * (ZW - 0.05), s * ZW), c + 0.075, maxf(s * (ZW - 0.05), s * ZW))
			var b := box2(c - 0.105, minf(s * (ZW - 0.24), s * ZW), c + 0.105, maxf(s * (ZW - 0.24), s * ZW))
			k.taper("m.hone.cel", a, y - 1.70, b, y - 1.40, {"top": false, "bot": true})
			k.bx("m.hone.cel", c - 0.12, y - 1.40, minf(s * (ZW - 0.26), s * ZW), c + 0.12, y - 1.31, maxf(s * (ZW - 0.26), s * ZW), 0.012, "n" if s < 0.0 else "s")
		for q: float in [-2.45, -1.65, 1.65, 2.45]:
			k.bx("m.beam.cel", x + e * 0.46 - 0.035, y - 0.22 - 0.98 * q * q / (ZW * ZW), q - 0.035, x + e * 0.46 + 0.035, y - 0.18, q + 0.035, 0.0, "tb")


# ------------------------------------------------------------------ the roof
const INTO := 0.06                     # by so much every vault runs on into the walls at its ends: a lunette is not cut at the same points as the vault, and the sky would be seen between

static func _roof(k: Kit) -> void:
	for s: float in [-1.0, 1.0]:
		var acc := 0.0
		var was := ZW
		for j in range(1, 13):      # the planks, along the street
			var now := lerpf(ZW, SLOT, 1.0 - pow(1.0 - j / 12.0, 1.15))
			var a := Vector2(was, roof(was))
			var b := Vector2(now, roof(now))
			var l := a.distance_to(b)
			var na := -Vector3(0, 1.0, s * 2.0 * UP * was / (ZW * ZW)).normalized()
			var nb := -Vector3(0, 1.0, s * 2.0 * UP * now / (ZW * ZW)).normalized()
			for i in 8:
				var x := X0 + 7.5 * i - (INTO if i == 0 else 0.0)
				var x1 := X0 + 7.5 * (i + 1) + (INTO if i == 7 else 0.0)
				M.q4(k, "m.boardr.cel", [Vector3(x, a.y, s * a.x), Vector3(x1, a.y, s * a.x), Vector3(x1, b.y, s * b.x), Vector3(x, b.y, s * b.x)], [na, na, nb, nb],
					[Vector2(acc, x), Vector2(acc, x1), Vector2(acc + l, x1), Vector2(acc + l, x)])
			acc += l
			was = now
		k.bx("m.beamr.cel", X0, SP - 0.07, minf(s * ZW, s * (ZW - 0.13)), X1, SP + 0.10, maxf(s * ZW, s * (ZW - 0.13)), 0.014, "ew")      # what the ribs stand on
		for q: float in [2.95, 2.15, 1.30]:
			k.bx("m.beamr.cel", X0, roof(q) - 0.10, minf(s * (q - 0.03), s * (q + 0.03)), X1, roof(q) + 0.02, maxf(s * (q - 0.03), s * (q + 0.03)), 0.0, "ewt")
		# the ridge: two boards on edge, and over them the paper
		k.bx("m.beamr.cel", X0, roof(SLOT) - 0.10, minf(s * SLOT, s * (SLOT + 0.05)), X1, 12.30, maxf(s * SLOT, s * (SLOT + 0.05)), 0.0, "ewt")
		for i in 8:
			var x := X0 + 7.5 * i
			var n := Vector3(0, -SLOT, -s * 0.48).normalized()
			M.q4(k, "p.ridge", [Vector3(x, 12.28, s * (SLOT + 0.03)), Vector3(x + 7.5, 12.28, s * (SLOT + 0.03)), Vector3(x + 7.5, 12.78, 0), Vector3(x, 12.78, 0)], [n, n, n, n], [Vector2(x, 0.0), Vector2(x + 7.5, 0.0), Vector2(x + 7.5, s * 0.78), Vector2(x, s * 0.78)])
	k.bx("m.beamr.cel", X0, 12.68, -0.045, X1, 12.80, 0.045, 0.0, "ewt")
	for e: float in [-1.0, 1.0]:      # what shuts the ridge at either end
		var x := (X1 if e > 0.0 else X0) + e * 0.012
		k.quad("m.beamr.cel", Vector3(x, 11.70, -0.72), Vector3(x, 11.70, 0.72), Vector3(x, 12.86, 0.72), Vector3(x, 12.86, -0.72), Vector3(-e, 0, 0))
	for i in range(-9, 10):      # the ribs
		var pts := PackedVector3Array()
		for j in 29:
			var q := -1.0 + j / 14.0
			q = signf(q) * (1.0 - pow(1.0 - absf(q), 1.25))
			pts.append(Vector3(3.2 * i, roof(ZW * q) + 0.01, ZW * q))
		KIT._along(k, "m.beamr.cel", pts, Vector3.RIGHT, Vector3.DOWN, 0.15, 0.20, PackedVector2Array([Vector2(-0.5, -0.4), Vector2(-0.5, 0.85), Vector2(-0.36, 1.0), Vector2(0.36, 1.0), Vector2(0.5, 0.85), Vector2(0.5, -0.4)]))


# ------------------------------------------------------------------ its two ends
static func _gables(k: Kit) -> void:
	var o := {"s": ZW, "w": 2.8, "h": 3.4, "rise": 1.95, "n": 26, "nosill": true, "trim": ["m.hone.cel", 0.16, 0.03]}
	M.tympanum(k, "m.lime.cel", Vector2(X0, 0), Vector2(0, 1), Vector2.ZERO, ZW * 2.0, SP, UP, 0.0, [o], {"t": 0.5})
	var e := {"s": ZW, "w": 1.2, "h": 2.4, "rise": 1.35, "n": 20, "nosill": true, "trim": ["m.hone.cel", 0.14, 0.03]}
	var w := {"s": ZW, "w": 2.60, "y": WIN - 1.30, "h": 2.60, "rise": 0.0, "shut": true, "deep": 0.02}
	M.tympanum(k, "m.lime.cel", Vector2(X1, 0), Vector2(0, 1), Vector2.ZERO, ZW * 2.0, SP, UP, 0.0, [e, w], {"t": 1.2})
	# the Order's window, over the way out
	k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, -1, 0)), Vector3(X1 + 0.003, WIN, 0)))
	var sq := PackedVector2Array()
	var ci := PackedVector2Array()
	for j in 48:
		var a := TAU * j / 48.0      # (every twelfth of them is a corner of the square: half a step on, and all four corners are open to the night)
		var d := Vector2(cos(a), sin(a))
		ci.append(d * 1.10)
		sq.append(d * 1.31 / maxf(absf(d.x), absf(d.y)))
	k.band("m.lime.cel", sq, ci, 0.0)
	k.lathe("m.hone.cel", PackedVector2Array([Vector2(1.10, -0.55), Vector2(1.10, 0.0)]), 48, 0.0, TAU, true)
	k.lathe("m.hone.cel", PackedVector2Array([Vector2(1.26, 0.0), Vector2(1.24, 0.035), Vector2(1.12, 0.035), Vector2(1.10, 0.0)]), 48)
	k.pop()
	k.push(k.at(Vector3(X1 + 0.34, WIN, 0), -PI * 0.5))
	P.wheel(k, 1.12, {"key": "m.beam.cel", "d": 0.10, "rim": 0.11, "glass": false, "lobes": false})
	k.lathe_z("p.sky", Vector3(0, 0, -0.02), 1.11, 0.004, 40)
	k.pop()


# ------------------------------------------------------------------ what a door is
## the outline of a leaf: half its breadth, and how high it is there
static func head(x: float) -> float:
	var q := x / (DW * 0.5)
	return DH - DR * q * q


## a leaf (part): its face z 0, the middle of its foot. design: 0 straps of iron, 1 three battens, 2 a lozenge cut in it, 3 a pane of parchment, 4 mended
static func _leaf(k: Kit, design: int, key: String) -> String:
	var nm := "cel_leaf_%d_%s" % [design, key]
	if not k.has_part(nm):
		_leaf_of(k.part(nm, 0.0), design, key)
	return nm


static func _leaf_of(p: Kit, design: int, key: String, grow := 0.0) -> void:
	var hw := DW * 0.5 - 0.006 + grow
	for j in 5:
		var a := -hw + hw * 0.4 * j + 0.0018
		var b := a + hw * 0.4 - 0.0036
		var pl := PackedVector2Array([Vector2(a, 0.012), Vector2(b, 0.012)])
		for i in 4:
			var x := lerpf(b, a, i / 3.0)
			pl.append(Vector2(x, maxf(0.9, head(x * (1.0 - grow * 2.0))) - 0.006 + grow))
		P.slab(p, "m.leafn.cel" if design == 4 and j == 3 else key, pl, -0.040, 0.0)
	match design:
		0:
			for y: float in [0.34, 1.12]:
				p.bx("m.iron", -hw + 0.01, y, 0.0, hw * 0.62, y + 0.055, 0.007, 0.003, "n")
				p.lathe_z("m.iron", Vector3(hw * 0.62, y + 0.0275, 0.0), 0.045, 0.007, 10)
		1:
			for y: float in [0.22, 0.86, 1.46]:
				var w := minf(hw - 0.03, DW * 0.5 * sqrt(maxf(0.0, (DH - y - 0.12) / DR)) - 0.05)
				p.bx(key, -w, y, 0.0, w, y + 0.095, 0.026, 0.008, "n")
		2:
			p.bx(key, -hw + 0.05, 0.16, 0.0, hw - 0.05, 0.25, 0.022, 0.007, "n")
			p.bx(key, -hw + 0.05, 0.92, 0.0, hw - 0.05, 1.01, 0.022, 0.007, "n")
			P.relief(p, key, PackedVector2Array([Vector2(0.0, 1.10), Vector2(0.20, 1.40), Vector2(0.0, 1.70), Vector2(-0.20, 1.40)]), 0.0, 0.026, 0.016)
			P.relief(p, "m.brass", PackedVector2Array([Vector2(0.0, 1.32), Vector2(0.055, 1.40), Vector2(0.0, 1.48), Vector2(-0.055, 1.40)]), 0.020, 0.034, 0.008)
		3:
			for y: float in [0.30, 0.98]:
				p.bx(key, -hw + 0.04, y, 0.0, hw - 0.04, y + 0.08, 0.024, 0.007, "n")
			p.lathe_z("m.parch", Vector3(0, 1.50, 0.0), 0.150, 0.006, 24)
			p.push(p.at(Vector3(0, 1.50, 0.0)) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
			p.lathe(key, PackedVector2Array([Vector2(0.174, 0.0), Vector2(0.172, 0.024), Vector2(0.146, 0.024), Vector2(0.143, 0.004)]), 24)
			p.pop()
			for e: float in [0.0, PI * 0.5]:
				p.push(p.at(Vector3(0, 1.50, 0.0)) * Transform3D(Basis(Vector3.BACK, e), Vector3.ZERO))
				p.bx(key, -0.150, -0.009, 0.004, 0.150, 0.009, 0.018 + 0.002 * float(e > 0.0), 0.0, "new")
				p.pop()
		4:
			for q: Array in [[0.30, 0.10], [1.18, -0.06]]:
				p.push(p.at(Vector3(0, q[0], 0.0)) * Transform3D(Basis(Vector3.BACK, q[1]), Vector3.ZERO))
				p.bx("m.leafn.cel" if q[1] > 0.0 else key, -hw + 0.05, -0.05, 0.0, hw - 0.05, 0.05, 0.024, 0.006, "n")
				p.pop()
	# what one pulls it by
	p.lathe_z("m.brass", Vector3(0.335, 0.98, 0.0), 0.034, 0.008, 12)
	var pts := PackedVector3Array()
	for j in 13:
		var a := TAU * j / 12.0
		pts.append(Vector3(0.335 + sin(a) * 0.044, 0.938 + cos(a) * 0.044, 0.018))
	p.tube("m.brass", pts, 0.0055, 5)


## what is round every door (part): the black field that is broader at its foot, a worn sill, and the arm the lamp hangs from. The wall's face z 0
static func _case(k: Kit) -> String:
	if k.has_part("cel_case"):
		return "cel_case"
	var p := k.part("cel_case", 0.0)
	var op := {"s": 0.0, "w": DW, "h": DH, "rise": DR, "n": 18}
	var ln := M.line(op, 0.0, 0.0, 0.0)
	var n := ln.size()
	var out := func(j: int) -> Vector2:
		var a: Vector2 = ln[j][0]
		var y := 2.27 * minf(1.0, a.y / DH * 0.97 + (0.03 if a.y > DH - 0.01 else 0.0))
		return Vector2(0.0 if absf(a.x) < 1e-4 else signf(a.x) * 0.665 * pow(maxf(0.0, 1.0 - y / 2.27), 1.0 / 2.9), y)
	for j in n - 1:
		var a: Vector2 = ln[j][0]
		var b: Vector2 = ln[j + 1][0]
		var c: Vector2 = out.call(j + 1)
		var d: Vector2 = out.call(j)
		M.q4(p, "m.black", [Vector3(a.x, a.y, 0.0055), Vector3(b.x, b.y, 0.0055), Vector3(c.x, c.y, 0.0055), Vector3(d.x, d.y, 0.0055)], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK], [a, b, c, d])      # (paint has no edge)
	p.bx("m.hone.cel", -DW * 0.5, -0.02, -DB - 0.03, DW * 0.5, 0.014, 0.05, 0.006, "b")
	# the arm, the lamp's foot and its lid
	p.push(p.at(Vector3(0, LAMP.y, 0)))
	p.lathe_z("m.brassl", Vector3(0, 0.185, 0), 0.030, 0.008, 10)
	p.tube("m.brassl", Kit.bend(PackedVector3Array([Vector3(0, 0.185, 0), Vector3(0, 0.215, 0.10), Vector3(0, 0.190, LAMP.x), Vector3(0, 0.125, LAMP.x)]), 0.05, 2), 0.0065, 4)
	p.push(p.at(Vector3(0, 0, LAMP.x)))
	p.lathe("m.brassl", PackedVector2Array([Vector2(0.0, -0.118), Vector2(0.012, -0.108), Vector2(0.034, -0.092), Vector2(0.056, -0.080), Vector2(0.050, -0.068)]), 9)
	p.lathe("m.brassl", PackedVector2Array([Vector2(0.0, 0.071), Vector2(0.060, 0.078), Vector2(0.036, 0.098), Vector2(0.010, 0.108), Vector2(0.0, 0.128)]), 9)
	p.pop()
	p.pop()
	# a tag
	p.tube("m.rope", PackedVector3Array([Vector3(0.79, 1.60, 0.012), Vector3(0.79, 1.49, 0.014)]), 0.0025, 4)
	p.bx("m.leafn.cel", 0.752, 1.335, 0.006, 0.828, 1.49, 0.015, 0.003)
	return "cel_case"


## paint has no edge, except where one can stand in the door and look along the wall: there one saw it from behind (part)
static func _edge(k: Kit) -> String:
	if k.has_part("cel_edge"):
		return "cel_edge"
	var p := k.part("cel_edge", 0.0)
	var ln := M.line({"s": 0.0, "w": DW, "h": DH, "rise": DR, "n": 18}, 0.0, 0.0, 0.0)
	for j in ln.size() - 1:
		var a: Vector2 = ln[j][0]
		var b: Vector2 = ln[j + 1][0]
		var na := -Vector3(ln[j][1].x, ln[j][1].y, 0.0)
		var nb := -Vector3(ln[j + 1][1].x, ln[j + 1][1].y, 0.0)
		M.q4(p, "m.black", [Vector3(a.x, a.y, -0.003), Vector3(b.x, b.y, -0.003), Vector3(b.x, b.y, 0.0055), Vector3(a.x, a.y, 0.0055)], [na, nb, nb, na], [Vector2(a.y, 0.0), Vector2(b.y, 0.0), Vector2(b.y, 0.01), Vector2(a.y, 0.01)])
	return "cel_edge"


static func _doors(k: Kit, all: Array) -> void:
	var keys := ["m.leaf.cel", "m.leafd.cel", "m.leaf.cel", "m.leafr.cel", "m.leafd.cel", "m.leaf.cel", "m.leafg.cel", "m.leafr.cel"]
	for d: Dictionary in all:
		var h: int = d["h"]
		var f := k.at(Vector3(d["x"], F[d["t"]], float(d["s"]) * ZW), 0.0 if d["s"] < 0.0 else PI)
		k.put(_case(k), f)
		if d["id"] == "":
			k.put(_leaf(k, [0, 1, 2, 1, 3, 0, 4, 2, 1, 0, 3][h % 11], keys[h / 11 % 8]), f * Transform3D(Basis.IDENTITY, Vector3(0, 0, -DB)))
		else:
			k.put(_edge(k), f)


# ------------------------------------------------------------------ the lamps
static func lamp(d: Dictionary) -> Vector3:
	return Vector3(d["x"], F[d["t"]] + LAMP.y, float(d["s"]) * (ZW - LAMP.x))


## is whoever lives there awake? h: the hour; dark: the sun is away
static func awake(d: Dictionary, h: float, dark: bool) -> bool:
	if d["id"] == "c2":      # (this one always is)
		return true
	if d["away"]:      # (and here there is nobody)
		return false
	var n: int = d["h"]
	var a := float(n % 997) / 997.0
	var b := float(n / 997 % 991) / 991.0
	if h > 4.45 + 0.22 * a and h < 5.0 + 1.5 * b * b:      # the clapper; one gets up, and is gone
		return true
	if h > 19.05 + 0.75 * b and h < (20.15 + 0.95 * a if n % 9 < 7 else (21.1 + 2.6 * a)):      # after the Closing, until one has had enough; two in nine have not
		return true
	if n % 23 == 5 and (h > 1.0 + 2.0 * a and h < 2.2 + 2.0 * a):      # and once in the night
		return true
	return dark and n % 8 == 3


const GLOW := 0.34
# the doors with a larger lamp for the street: [the north side, the south side] of every floor. None of them is locked for good, and none stands next to a cell one can go into
const LARGE := [[[3, 10, 16], [0, 6, 10]], [[4, 10, 16], [0, 5, 11]], [[1, 7, 13], [3, 9, 15]]]


## how far a lamp here may reach that throws no shadow: as far as the nearest of the six cells, or the passage, which it would light through their walls
static func spare(p: Vector3) -> float:
	var far := 8.5
	var boxes: Array = [AABB(Vector3(-1.4, 0.0, 4.4), Vector3(2.0, 3.45, 17.0))]
	for id: String in ["c1", "c2", "c3", "c4", "c5", "c6"]:
		var d := door_of(id)
		boxes.append(AABB(Vector3(float(d["x"]) - CW, 0.0, CZ if d["s"] > 0.0 else -CZ - CL), Vector3(2.0 * CW, CS + CR, CL)))
	for b: AABB in boxes:
		far = minf(far, p.distance_to(p.clamp(b.position, b.end)))
	return far


static func _lamps(z: Variant, all: Array) -> void:
	var host: Node = z.host
	var n := all.size()
	var horn := CylinderMesh.new()
	horn.top_radius = 0.049
	horn.bottom_radius = 0.054
	horn.height = 0.138
	horn.radial_segments = 14
	horn.rings = 1
	horn.cap_top = false
	horn.cap_bottom = false
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = horn
	mm.instance_count = n
	mm.custom_aabb = AABB(Vector3(X0 - 3, -1, -ZW - 3), Vector3(X1 - X0 + 6, 14, ZW * 2 + 6))
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_cells_lamp.gdshader")
	var mi := MultiMeshInstance3D.new()
	mi.name = "Horns"
	mi.multimesh = mm
	mi.material_override = s
	mi.layers = z.layers()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.set_meta("moves", true)
	(z as Node3D).add_child(mi)
	var small: Array = []      # (what each does to its own door: a lamp of three metres, without a shadow but before the cells one can go into. Those who are away have none)
	var real: Array = []
	for i in n:
		var d: Dictionary = all[i]
		var b := Basis(Vector3.UP, 0.0 if d["s"] < 0.0 else PI)
		mm.set_instance_transform(i, Transform3D(b, lamp(d)))
		small.append(null if d["away"] else z.omni(lamp(d), Color(1.0, 0.71, 0.43), GLOW, 3.0, {"att": 1.6, "fog": 0.0, "spec": 0.3, "nogi": true, "shadow": d["id"] != "", "cube": true}))
		if (LARGE[d["t"]][0 if d["s"] < 0.0 else 1] as Array).has(d["n"]):
			var p := lamp(d) - Vector3(0, 0, float(d["s"]) * 0.35)
			var far := spare(p)
			var o: OmniLight3D = z.omni(p, Color(1.0, 0.64, 0.34), 1.9, 8.5 if far < 5.5 else far, {"att": 1.25, "fog": 0.55, "shadow": far < 5.5, "cube": true})
			real.append([i, o, o.light_energy])
	var by: Dictionary = z.get_meta("by", {})      # the dishes in the six cells
	var own: Array = []
	for i in n:
		for r: Array in by.get(all[i]["id"], []):
			own.append([i] + r)
	var lv := PackedFloat32Array()
	lv.resize(n)
	lv.fill(-1.0)
	var wave := {"t": -1.0}      # since when the board has sounded
	z.set_meta("wave", wave)
	var step := func(dt: float) -> void:
		var h: float = host.get("sim_hour")
		var dark: bool = host.call("in_the_dark")
		var t: float = wave["t"]
		if t >= 0.0:
			t += dt
			wave["t"] = t if t < 34.0 else -1.0
		for i in n:
			var d: Dictionary = all[i]
			var to := 1.0 if awake(d, h, dark) else 0.0
			var q := float(int(d["h"]) % 613) / 613.0
			if t >= 0.0 and not d["away"]:
				var on := (float(d["x"]) - X0) / (X1 - X0) * 5.6 + 0.5 * q
				if t > on and t < on + 11.0 + 15.0 * q:
					to = 1.0
			var was := lv[i]
			var now := to if was < 0.0 else move_toward(was, to, dt * (3.2 if to > was else 0.9))
			if now == was:
				continue
			lv[i] = now
			var c := Color(now * now * (3.0 - 2.0 * now), q, 0, 0)
			mm.set_instance_custom_data(i, c)
			var own_l: Light3D = small[i]
			if own_l != null:
				own_l.light_energy = c.r * GLOW
				own_l.visible = c.r > 0.004
		for r: Array in real:
			var e: float = lv[r[0]] * float(r[2])
			var l: Light3D = r[1]
			if l.light_energy != e:
				l.light_energy = e
				l.visible = e > 0.002
		for r: Array in own:      # (its number, the lamp, how bright, the flame)
			var e: float = lv[r[0]] * float(r[2])
			var l: Light3D = r[1]
			if l.light_energy != e:
				l.light_energy = e
				l.visible = e > 0.002
				(r[3] as Node3D).visible = lv[r[0]] > 0.12
	step.call(0.0)
	z.tick(step)


# ------------------------------------------------------------------ the lobby: one low line from floor to floor, and the board
const LX0 := -35.0
const LX1 := -31.0
const JT := 1.40                       # how thick its west wall is: as far as the Round's own arch goes, which ends 24.6 m from the middle
static func _lobby(k: Kit, z: Variant) -> void:
	k.flat("f.flag.cel", box2(LX0 - JT, -1.5, LX0, 1.5), 0.0)
	k.flat("f.flag.cel", box2(LX0, -4.0, LX1, 4.0), 0.0)
	k.sol_floor(box2(LX0 - JT - 0.4, -4.2, LX1 + 0.1, 4.2), 0.0, 0.6)
	M.vault(k, "m.lime.cel", Vector2(LX0 - INTO, 0), Vector2(LX1 + INTO, 0), 8.0, 1.2, 3.4, {"n": 34, "m": 2})
	for s: float in [-1.0, 1.0]:
		M.wall(k, "m.lime.cel", M.Flat.new(Vector2(LX0, s * 4.0), Vector2(LX1, s * 4.0), Vector2(-33, 0)), 0.5, 0.0, 1.2)
	M.tympanum(k, "m.lime.cel", Vector2(LX0, 0), Vector2(0, 1), Vector2(-33, 0), 8.0, 1.2, 3.4, 0.0, [{"s": 4.0, "w": 3.0, "h": 3.8, "rise": 2.1, "n": 28, "nosill": true, "trim": ["m.hone.cel", 0.17, 0.03]}], {"t": JT})
	# the joint with the Round: its wall is a ring and its jambs are splayed, this one is straight. A rib of stone goes round over what is left between them, and a sill under it
	var way := {"s": 4.0, "w": 3.0, "h": 3.8, "rise": 2.1, "n": 28}
	M.band(k, "m.hone.cel", M.Flat.new(Vector2(LX0, -4.0), Vector2(LX0, 4.0), Vector2(-33, 0)), way, -0.06, 0.12, JT - 0.08, JT + 0.10)
	M.band(k, "m.hone.cel", M.Flat.new(Vector2(LX0 - JT - 0.10, -4.0), Vector2(LX0 - JT - 0.10, 4.0), Vector2(-40, 0)), way, -0.06, 0.12, 0.0, 0.03)
	k.bx("m.hone.cel", LX0 - JT - 0.10, 0.0, -1.46, LX0 - JT + 0.08, 0.016, 1.46, 0.006, "b")
	M.tympanum(k, "m.lime.cel", Vector2(LX1, 0), Vector2(0, 1), Vector2(-33, 0), 8.0, 1.2, 3.4, 0.0, [{"s": 4.0, "w": 2.8, "h": 3.4, "rise": 1.95, "n": 26, "nosill": true, "trim": ["m.hone.cel", 0.17, 0.03]}], {"t": 0.5})
	# the street's own colours come in as far as the door
	for s: float in [-1.0, 1.0]:
		var low := M.Flat.new(Vector2(LX0, s * 4.0), Vector2(LX1, s * 4.0), Vector2(-33, 0))
		P.strip(k, "m.dado.cel", low, 0.0, 0.92, 0.004, [])
		P.strip(k, "m.ochre.cel", low, 0.945, 0.965, 0.004, [])
	for q: Array in [[LX0, 1.67], [LX1, 1.57]]:
		var end := M.Flat.new(Vector2(q[0], -4.0), Vector2(q[0], 4.0), Vector2(-33, 0))
		var gap: Array[Vector2] = [Vector2(4.0 - float(q[1]), 4.0 + float(q[1]))]
		P.strip(k, "m.dado.cel", end, 0.0, 0.92, 0.004, gap)
		P.strip(k, "m.ochre.cel", end, 0.945, 0.965, 0.004, gap)
	# a rib, for the lantern to hang from
	M.rib(k, "m.beam.cel", Vector3(-33.0, 1.2, 0.0), Vector3(0, 0, 1), 7.76, 3.27, 0.22, 0.16, {"solid": false, "n": 34})
	for s: float in [-1.0, 1.0]:
		k.bx("m.hone.cel", -33.17, 1.03, minf(s * 4.0, s * 3.76), -32.83, 1.205, maxf(s * 4.0, s * 3.76), 0.02, "n" if s < 0.0 else "s")
	# lamps for whoever has to go out again (three are out), and what one puts on for it
	k.push(k.at(Vector3(LX1, 0, -2.62), -PI * 0.5))      # (x runs south)
	for i in 2:
		var y := 1.12 + 0.34 * i
		k.bx("m.rail.cel", -0.80, y, 0.0, 0.80, y + 0.028, 0.19, 0.006, "n")
		for e: float in [-0.62, 0.62]:
			k.bx("m.rail.cel", e - 0.018, y - 0.12, 0.0, e + 0.018, y, 0.15, 0.0, "nt")
		for j in 6:
			if i * 6 + j in [1, 9, 10]:
				continue
			k.put(KIT._ware(k, "lamp"), k.at(Vector3(-0.66 + 0.264 * j, y + 0.028, 0.10), j))
	k.sol_box(-0.82, 1.0, 0.0, 0.82, 1.75, 0.19)
	k.pop()
	k.push(k.at(Vector3(LX1, 0, 2.62), -PI * 0.5))
	k.bx("m.rail.cel", -0.76, 1.60, 0.0, 0.76, 1.71, 0.030, 0.006, "n")
	for j in 4:
		var x := -0.57 + 0.38 * j
		k.tube("m.rail.cel", PackedVector3Array([Vector3(x, 1.645, 0.025), Vector3(x, 1.67, 0.105)]), 0.011, 6, true)
		if j != 2:
			k.put(TAB._robe(k, ["c.maro", "c.wool", "", "c.maro"][j], [2, 0, 0, 1][j]), k.at(Vector3(x, 1.655, 0.055), 0.04 * j))
	k.sol_box(-0.78, 0.40, 0.0, 0.78, 1.72, 0.16)
	k.pop()
	var d: Dictionary = P.door(z, "Sleep", k.at(Vector3(LX0 - 0.02, 0, 0), -PI * 0.5), 3.0, 3.8, {"rise": 2.1, "ring": 2, "open": 1.52, "sound": 0.35, "speed": 0.9, "key": "m.leafd.cel",
		"no": ["Asleep", "Somebody has opened it by the breadth of a hand, looked down at one's hands, and shut it again without a sound. There are a hundred and eight doors behind this one."]})
	z.tick(func(_dt: float) -> void: d["side"] = 1.0)


# ------------------------------------------------------------------ the six that one may go into
const CW := 1.45                       # half as wide as a cell is
const CZ := 4.10                       # where it begins
const CL := 4.10                       # how long it is
const CS := 1.90                       # its vault springs
const CR := 0.70


static func door_of(id: String) -> Dictionary:
	for d: Dictionary in doors():
		if d["id"] == id:
			return d
	return {}


## a cell's own axes: the middle of its door, on its floor; +z goes into it
static func within(id: String) -> Transform3D:
	var d := door_of(id)
	return Transform3D(Basis(Vector3.UP, 0.0 if d["s"] > 0.0 else PI), Vector3(d["x"], 0, float(d["s"]) * CZ))


## its floor, walls and vault. o: wall, vault (stuffs), floor (false: its own), pane (a key; "" for none), net
static func _room(k: Kit, o := {}) -> void:
	var w: String = o.get("wall", "m.lime.cel")
	if o.get("floor", true):
		k.flat("f.wood.cel", box2(-CW, 0.0, CW, CL), 0.0)
	k.sol_floor(box2(-CW - 0.1, -0.1, CW + 0.1, CL + 0.1), 0.0, 0.5)
	k.flat("m.hone.cel", box2(-DW * 0.5, -0.40, DW * 0.5, 0.012), 0.010)
	k.quad("m.hone.cel", Vector3(-DW * 0.5, 0, 0.012), Vector3(DW * 0.5, 0, 0.012), Vector3(DW * 0.5, 0.010, 0.012), Vector3(-DW * 0.5, 0.010, 0.012), Vector3.BACK)
	M.tympanum(k, w, Vector2(0, 0), Vector2(1, 0), Vector2(0, 2), CW * 2.0, CS, CR, 0.0, [{"s": CW, "w": DW, "h": DH, "rise": DR, "n": 16, "nosill": true}], {"t": 0.25, "solid": false})
	var op := {"s": CW, "w": 0.88, "y": 0.92, "h": 1.24, "rise": 0.64, "n": 16, "shut": true, "deep": 0.46, "frame": ["m.beam.cel", 0.045, 0.06, 0.30]}
	if o.get("pane", "p.day") != "":
		op.merge({"fill": o.get("pane", "p.day"), "fill_d": 0.33})
	else:
		op.merge({"fill": "p.sky", "fill_d": 0.455})
	M.tympanum(k, w, Vector2(0, CL), Vector2(1, 0), Vector2(0, 2), CW * 2.0, CS, CR, 0.0, [op], {"t": 0.5, "sillkey": "m.hone.cel"})
	for s: float in [-1.0, 1.0]:
		M.wall(k, w, M.Flat.new(Vector2(s * CW, 0), Vector2(s * CW, CL), Vector2(0, 2)), 0.3, 0.0, CS)
	M.vault(k, o.get("vault", w), Vector2(0, -INTO), Vector2(0, CL + INTO), CW * 2.0, CS, CR, {"n": 16, "m": 1})
	if o.get("bars", true):      # what the paper is pasted on
		k.push(k.at(Vector3(0, 0, CL + 0.30), PI))
		for x: float in [-0.21, 0.0, 0.21]:
			k.bx("m.beam.cel", x - 0.011, 0.93, -0.012, x + 0.011, 2.16 - 0.64 * pow(x / 0.44, 2.0), 0.012, 0.0, "tb")
		for y: float in [1.23, 1.55]:
			k.bx("m.beam.cel", -0.43, y - 0.011, -0.010, 0.43, y + 0.011, 0.010, 0.0, "ew")
		for y: float in [1.86]:
			k.bx("m.beam.cel", -0.29, y - 0.011, -0.010, 0.29, y + 0.011, 0.010, 0.0, "ew")
		k.pop()


## a bed, 0.80 by 1.96 (part): its head at z 0. how: made, left (as one gets out of it), bare (its mattress rolled), under (with nothing on it: somebody will be drawn there)
static func _cot(k: Kit, how: String, key := "c.maro") -> String:
	var nm := "cel_cot_%s_%s" % [how, key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var hw := 0.40
	for s: float in [-1.0, 1.0]:
		for q: Array in [[0.04, 0.60], [1.92, 0.40]]:
			p.bx("m.rail.cel", minf(s * hw, s * (hw - 0.055)), 0.0, float(q[0]) - 0.03, maxf(s * hw, s * (hw - 0.055)), q[1], float(q[0]) + 0.03, 0.008, "b")
		p.bx("m.rail.cel", minf(s * (hw - 0.008), s * (hw - 0.040)), 0.20, 0.07, maxf(s * (hw - 0.008), s * (hw - 0.040)), 0.30, 1.89, 0.006, "ns")
	p.bx("m.rail.cel", -hw + 0.055, 0.22, 0.025, hw - 0.055, 0.56, 0.055, 0.008, "ew")
	p.bx("m.rail.cel", -hw + 0.055, 0.20, 1.905, hw - 0.055, 0.36, 1.935, 0.008, "ew")
	for j in 9:
		p.bx("m.board.cel", -hw + 0.03, 0.272, 0.12 + 0.20 * j, hw - 0.03, 0.292, 0.24 + 0.20 * j, 0.004)
	if how == "bare":
		return nm
	p.bx("c.wool", -hw + 0.025, 0.290, 0.065, hw - 0.025, 0.385, 1.90, 0.030)
	_pillow(p, "c.linen", Vector3(0, 0.38, 0.28), 0.56, 0.32, 0.11)
	if how == "made":
		_spread(p, key, 13, 9, func(u: float, v: float) -> Vector3:
			var a := absf(u)
			var x := signf(u) * (hw - 0.012) * minf(1.0, a / 0.72)
			var y := 0.392 + 0.004 * sin(v * 9.0) if a < 0.72 else 0.392 - 0.20 * (a - 0.72) / 0.28
			return Vector3(x + signf(u) * (0.010 if a > 0.72 else 0.0), y, lerpf(0.62, 1.93, v)))
		_spread(p, "c.linen", 13, 3, func(u: float, v: float) -> Vector3:
			var a := absf(u)
			var x := signf(u) * (hw - 0.010) * minf(1.0, a / 0.74)
			return Vector3(x + signf(u) * (0.014 if a > 0.74 else 0.0), 0.400 if a < 0.74 else 0.400 - 0.17 * (a - 0.74) / 0.26, lerpf(0.60, 0.80, v)))
	elif how == "left":
		_spread(p, key, 17, 15, func(u: float, v: float) -> Vector3:
			var a := absf(u)
			var q := v + 0.10 * u + 0.05 * sin(u * 5.0)
			var x := u * (hw + 0.06) + 0.10 * sin(v * 3.0) - 0.04
			var y := 0.395 + 0.075 * exp(-pow((q - 0.12) / 0.13, 2.0)) * (1.0 + 0.4 * sin(u * 7.0)) + 0.022 * sin(u * 6.0 + v * 9.0) * (1.0 - v) + 0.02
			if absf(x) > hw - 0.01:
				y -= (absf(x) - hw + 0.01) * 2.4
			return Vector3(clampf(x, -hw - 0.030, hw + 0.030), y, lerpf(0.92, 1.93, v) + 0.12 * u * (1.0 - v)))
	return nm


## a thing of cloth from f(u -1..1, v 0..1), seen from either side
static func _spread(p: Kit, key: String, nu: int, nv: int, f: Callable) -> void:
	var rows: Array = []
	for j in nv:
		var row := PackedVector3Array()
		for i in nu:
			row.append(f.call(-1.0 + 2.0 * i / (nu - 1), float(j) / (nv - 1)))
		rows.append(row)
	p.sheet(key, rows, false, -1.0, true)


static func _pillow(p: Kit, key: String, c: Vector3, w: float, d: float, h: float) -> void:
	_spread(p, key, 11, 9, func(u: float, v: float) -> Vector3:
		var q := v * 2.0 - 1.0
		var e := sqrt(maxf(0.0, 1.0 - pow(absf(u), 3.2))) * sqrt(maxf(0.0, 1.0 - pow(absf(q), 3.2)))
		return c + Vector3(u * w * 0.5 * (1.0 - 0.06 * q * q), h * e * (0.86 + 0.14 * sin(u * 3.0 + 1.0)), q * d * 0.5 * (1.0 - 0.08 * u * u)))


## a dish of oil on a bracket (part): the wall z 0. Its flame is _burns
static func _dish(k: Kit) -> String:
	if k.has_part("cel_dish"):
		return "cel_dish"
	var p := k.part("cel_dish", 0.0)
	p.bx("m.rail.cel", -0.05, -0.14, 0.0, 0.05, 0.02, 0.022, 0.006, "n")
	p.bx("m.rail.cel", -0.075, -0.012, 0.0, 0.075, 0.012, 0.19, 0.006, "n")
	p.push(p.at(Vector3(0, 0.012, 0.115)))
	p.lathe("m.terra", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.030, 0.0), Vector2(0.056, 0.022), Vector2(0.060, 0.030), Vector2(0.055, 0.030), Vector2(0.028, 0.012), Vector2(0.0, 0.010)]), 16)
	p.lathe("m.days", PackedVector2Array([Vector2(0.050, 0.024), Vector2(0.0, 0.025)]), 14)
	p.tube("m.rope", PackedVector3Array([Vector3(0.0, 0.020, 0.0), Vector3(0.0, 0.034, 0.030), Vector3(0.0, 0.042, 0.050)]), 0.004, 4, true)
	p.pop()
	return "cel_dish"


## ... in a cell, with its flame, which goes out with whoever lives there; and its light. xf: on a wall, facing into the room
static func _burns(k: Kit, z: Variant, id: String, xf: Transform3D, e: float, r: float) -> void:
	k.put(_dish(k), xf)
	var at: Transform3D = k.xf * xf
	var q := Kit.new()
	q.put(P.flame(q, 0.016, 0.055), Transform3D.IDENTITY)
	var f: Node3D = z.mover("Flame_" + id, q, Transform3D(Basis.IDENTITY, at * Vector3(0, 0.050, 0.165)))
	var o: OmniLight3D = z.omni(at * Vector3(0, 0.16, 0.24), Color(1.0, 0.66, 0.36), e, r, {"att": 1.15, "fog": 0.5, "shadow": id in ["c1", "c2", "c4", "c6"], "cube": true, "spec": 0.4})
	var by: Dictionary = z.get_meta("by", {})
	by[id] = by.get(id, []) + [[o, e, f]]
	z.set_meta("by", by)


## what comes in by a cell's window
static func _shines(z: Variant, id: String, e := 1.7, moon := 0.55, w := 0.80, h := 1.12) -> void:
	var f := within(id)
	var d := f.basis * Vector3(0, -0.10, -1)
	z.lit(z.area(f * Vector3(0, 1.50, CL - 0.02), d, w, h, Color(0.98, 0.98, 1.0), e, 7.0, {"spec": 0.4, "fog": 0.8, "shadow": true, "blur": 1.6}), "day", 0.0)
	if moon > 0.0:
		z.lit(z.area(f * Vector3(0, 1.50, CL + 0.24), d, w * 0.9, h * 0.9, Color(0.60, 0.72, 1.0), moon, 6.5, {"spec": 0.5, "fog": 0.8, "gi": 0}), "night", 0.05)


static func _cells(k: Kit, z: Variant) -> void:
	for id: String in ["c1", "c2", "c3", "c4", "c5", "c6"]:
		var d := door_of(id)
		k.push(within(id))
		match id:
			"c1": _novice(k, z)
			"c2": _counts(k, z)
			"c3": _snorer(k, z)
			"c4": _two(k, z)
			"c5": _gone(k, z)
			"c6": _oldest(k, z)
		k.pop()
		# its leaf hangs inside, on the wall's face, and lies back against it
		var lf: Array = {"c1": [0, "m.leafn.cel"], "c2": [1, "m.leafd.cel"], "c3": [2, "m.leafr.cel"], "c4": [4, "m.leaf.cel"], "c5": [1, "m.leafg.cel"], "c6": [3, "m.leaf.cel"]}[id]
		var o: Dictionary = P.door(z, "Cell_" + id, k.at(Vector3(d["x"], 0, float(d["s"]) * ZW), 0.0 if d["s"] < 0.0 else PI), 0.97, DH + 0.01, {"one": true, "back": 0.547, "open": 2.72, "speed": 0.8, "sound": 0.4, "near": 1.7,
			"draw": func(q: Kit, lw: float, _h: float) -> void:
				q.push(q.at(Vector3(lw * 0.5, 0.012, 0.043)))
				_leaf_of(q, lf[0], lf[1], 0.010)
				q.pop()})
		z.tick(func(_dt: float) -> void: o["side"] = 1.0)


# ------------------------------------------------------------------ eleven days: everything where it was shown to them
## what a thing leaves on a wall when somebody has painted round it: a field a finger's breadth wider than the thing
static func _shade(k: Kit, pts: Array, y0 := 0.0) -> void:
	var pl := PackedVector2Array()
	for q: Array in pts:
		pl.append(Vector2(q[0], float(q[1]) + y0))
	P.slab(k, "m.ochre.cel", pl, -0.01, 0.004)


static func _novice(k: Kit, z: Variant) -> void:
	_room(k, {"wall": "m.limec.cel"})
	_shines(z, "c1", 2.7)
	# the bed, and where its feet belong
	k.put(_cot(k, "made", "c.maro"), k.at(Vector3(-0.98, 0, 3.74), PI))
	k.sol_box(-1.40, 0.0, 1.76, -0.56, 0.42, 3.78)
	for q: Array in [[-0.56, 1.76, -1.0, -1.0], [-1.40, 1.76, 1.0, -1.0], [-0.56, 3.78, -1.0, 1.0]]:
		var x: float = q[0]
		var y: float = q[1]
		k.flat("m.ochre.cel", box2(minf(x, x + float(q[2]) * 0.16), y - 0.012, maxf(x, x + float(q[2]) * 0.16), y + 0.012), 0.003)
		k.flat("m.ochre.cel", box2(x - 0.012, minf(y, y - float(q[3]) * 0.16), x + 0.012, maxf(y, y - float(q[3]) * 0.16)), 0.0035)
	# the wall of things: each hangs in its own shape
	k.push(k.at(Vector3(CW, 0, 1.55), -PI * 0.5))
	k.bx("m.leafn.cel", -0.80, 1.70, 0.0, 0.92, 1.76, 0.024, 0.005, "n")
	for x: float in [-0.62, -0.18, 0.26, 0.70]:
		k.tube("m.leafn.cel", PackedVector3Array([Vector3(x, 1.73, 0.02), Vector3(x, 1.745, 0.09)]), 0.010, 6, true)
	_shade(k, [[-0.72, 1.66], [-0.885, 0.44], [-0.355, 0.44], [-0.52, 1.66]])
	k.put(TAB._robe(k, "c.saff", 0), k.at(Vector3(-0.62, 1.68, 0.035)))
	_shade(k, [[-0.40, 1.66], [-0.40, 0.88], [0.04, 0.88], [0.04, 1.66]])
	k.put(KIT._towel(k), k.at(Vector3(-0.18, 1.72, 0.055)))
	_shade(k, [[0.225, 1.70], [0.225, 0.70], [0.085, 0.70], [0.085, 0.29], [0.435, 0.29], [0.435, 0.70], [0.295, 0.70], [0.295, 1.70]])
	k.put(_broom(k), k.at(Vector3(0.26, 0.31, 0.050)))
	var c: Array = []
	for j in 20:
		c.append([0.70 + 0.145 * cos(TAU * j / 20.0), 1.50 + 0.145 * sin(TAU * j / 20.0)])
	_shade(k, c)
	k.push(k.at(Vector3(0.70, 1.50, 0.012)) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.lathe("m.timb", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.075, 0.010), Vector2(0.115, 0.055), Vector2(0.122, 0.070), Vector2(0.114, 0.070), Vector2(0.072, 0.022), Vector2(0.0, 0.014)]), 20)
	k.pop()
	k.pop()
	# the stool in its ring, the basin in its, the sandals in theirs
	for q: Array in [[1.02, 2.92, 0.225], [-1.06, 1.18, 0.245]]:
		var a := PackedVector2Array()
		var b := PackedVector2Array()
		for j in 28:
			var e := Vector2(cos(TAU * j / 28.0), sin(TAU * j / 28.0))
			a.append(Vector2(q[0], q[1]) + e * float(q[2]))
			b.append(Vector2(q[0], q[1]) + e * (float(q[2]) - 0.022))
		k.band("m.ochre.cel", a, b, 0.003)
	k.put(P.stool(k, "m.pale"), k.at(Vector3(1.02, 0, 2.92)))
	k.sol_cyl(Vector3(1.02, 0, 2.92), 0.19, 0.45)
	k.push(k.at(Vector3(-1.06, 0, 1.18)))
	k.lathe("m.pale", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.17, 0.0), Vector2(0.17, 0.0), Vector2(0.200, 0.17), Vector2(0.200, 0.17), Vector2(0.184, 0.17), Vector2(0.160, 0.03)]), 24)
	k.lathe("m.brass", PackedVector2Array([Vector2(0.180, 0.050), Vector2(0.184, 0.050), Vector2(0.1865, 0.072), Vector2(0.182, 0.072)]), 24)
	k.flat("water.b", P._disc(0.176, 24), 0.115)
	k.pop()
	k.sol_cyl(Vector3(-1.06, 0, 1.18), 0.20, 0.17)
	var s1 := PackedVector2Array()
	for j in 24:
		var a := TAU * j / 24.0
		s1.append(Vector2(-0.36 + cos(a) * 0.150, 2.05 + sin(a) * 0.165))
	k.flat("m.ochre.cel", s1, 0.003)
	k.put(TAB._sandal(k), k.at(Vector3(-0.36, 0.003, 2.05), PI * 0.5))
	# the table, the sheets, and three that were not good enough
	k.put(P.low_table(k, 0.86, 0.44, 0.34, "m.pale"), k.at(Vector3(1.14, 0, 3.52), -PI * 0.5))
	k.sol_box(0.92, 0.0, 3.09, 1.36, 0.34, 3.95)
	k.put(P.cushion(k, "c.maro"), k.at(Vector3(0.60, 0, 3.52), PI * 0.5))
	for q: Array in [[1.10, 3.40, 0.0], [1.13, 3.73, 0.42], [1.20, 3.76, -0.25], [1.07, 3.79, 0.13]]:
		k.push(k.at(Vector3(q[0], 0.3415 + 0.0012 * absf(q[2]) * 8.0, q[1]), -PI * 0.5 + float(q[2])))
		k.flat("m.parch", box2(-0.075, -0.105, 0.075, 0.105), 0.0)
		var g := RandomNumberGenerator.new()
		g.seed = hash(q)
		for l in [2, 3, 4, 2][int(absf(float(q[2])) * 7.0) % 4]:
			var x := -0.058
			while x < 0.050 - 0.020 * g.randf():
				var w := g.randf_range(0.007, 0.018)
				k.flat("m.lack", box2(x, -0.085 + l * 0.018, x + w, -0.0815 + l * 0.018), 0.0008)
				x += w + 0.005
		k.pop()
	k.put(KIT._ware(k, "pen"), k.at(Vector3(1.02, 0.342, 3.27), 0.9))
	k.put(KIT._ware(k, "ink"), k.at(Vector3(1.26, 0.342, 3.22)))
	# a pebble a day on the sill, each in its ring; and the next ring
	for j in 12:
		var x := -0.385 + 0.070 * j
		var a := PackedVector2Array()
		var b := PackedVector2Array()
		for i in 14:
			var e := Vector2(cos(TAU * i / 14.0), sin(TAU * i / 14.0))
			a.append(Vector2(x, CL + 0.12) + e * 0.026)
			b.append(Vector2(x, CL + 0.12) + e * 0.0205)
		k.band("m.ochre.cel", a, b, 0.9225)
		if j < 11:
			k.ball(["m.chis", "m.white", "m.bas"][(j * 7 + 3) % 3], Vector3(x, 0.928, CL + 0.12), 0.0165, 9, 0.62)
	_burns(k, z, "c1", k.at(Vector3(-CW, 1.42, 3.05), PI * 0.5), 1.35, 5.5)


## a broom (part): its foot at y 0, its handle up, its back to the wall
static func _broom(k: Kit) -> String:
	if k.has_part("cel_broom"):
		return "cel_broom"
	var p := k.part("cel_broom", 40.0)
	p.tube("m.leafn.cel", PackedVector3Array([Vector3(0, 0.30, 0), Vector3(0.004, 0.86, 0.003), Vector3(0, 1.40, 0)]), PackedFloat32Array([0.013, 0.012, 0.010]), 7, true)
	for j in 26:
		var a := TAU * j / 26.0
		var r := 0.35 + 0.65 * float(j * 7 % 26) / 26.0
		p.tube("m.reed", PackedVector3Array([Vector3(cos(a) * 0.016, 0.42, sin(a) * 0.012), Vector3(cos(a) * 0.045 * r, 0.24, sin(a) * 0.020 * r), Vector3(cos(a) * 0.150 * r, 0.004, sin(a) * 0.040 * r)]), PackedFloat32Array([0.006, 0.009, 0.004]), 4, true)
	for y: float in [0.30, 0.36]:
		p.lathe("m.rope", PackedVector2Array([Vector2(0.026, y - 0.010), Vector2(0.034, y), Vector2(0.026, y + 0.010)]), 9)
	return "cel_broom"


# ------------------------------------------------------------------ the one who counts
static func _counts(k: Kit, z: Variant) -> void:
	_room(k, {"wall": "m.count.cel", "vault": "m.countv.cel"})
	_shines(z, "c2")
	k.put(_cot(k, "left", "c.grey"), k.at(Vector3(-0.98, 0, 3.80), PI))
	k.sol_box(-1.40, 0.0, 1.82, -0.56, 0.42, 3.84)
	# the horn in the wall, a stool before it, and where a head has leaned
	k.push(k.at(Vector3(CW, 1.18, 2.35), -PI * 0.5))
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.lathe("m.brass.cop", PackedVector2Array([Vector2(0.018, 0.0), Vector2(0.022, 0.05), Vector2(0.036, 0.10), Vector2(0.066, 0.145), Vector2(0.092, 0.158), Vector2(0.096, 0.163), Vector2(0.090, 0.164), Vector2(0.062, 0.150), Vector2(0.032, 0.104), Vector2(0.016, 0.05), Vector2(0.0, 0.03)]), 24)
	k.lathe("m.brass.cop", PackedVector2Array([Vector2(0.050, 0.0), Vector2(0.050, 0.006), Vector2(0.020, 0.012)]), 20)
	k.pop()
	k.lathe_z("m.pale", Vector3(0, 0.02, 0.0), 0.225, 0.003, 26)
	k.pop()
	k.put(P.stool(k, "m.timb"), k.at(Vector3(1.02, 0, 2.35)))
	k.sol_cyl(Vector3(1.02, 0, 2.35), 0.19, 0.45)
	# the stick it is written with hangs where it has got to
	k.tube("m.rope", PackedVector3Array([Vector3(CW - 0.004, 1.34, 1.66), Vector3(CW - 0.012, 1.18, 1.662), Vector3(CW - 0.014, 1.06, 1.66)]), 0.0016, 4)
	k.tube("m.lack", PackedVector3Array([Vector3(CW - 0.012, 1.070, 1.66), Vector3(CW - 0.012, 0.975, 1.664)]), PackedFloat32Array([0.0055, 0.0035]), 6, true)
	k.ball("m.iron", Vector3(CW - 0.002, 1.345, 1.66), 0.006, 6)
	# what one reaches the vault from
	k.sb("m.timb", 0.62, 0.0, 3.42, 1.30, 0.26, 4.00, 0.010, "b")
	k.sb("m.timb", 0.62, 0.26, 3.72, 1.30, 0.52, 4.00, 0.010, "b")
	# charcoal: a bowl of it, and what is left of what came before
	k.push(k.at(Vector3(0.86, 0.26, 3.57)))
	k.lathe("m.pot", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.05, 0.0), Vector2(0.092, 0.045), Vector2(0.096, 0.052), Vector2(0.086, 0.050), Vector2(0.045, 0.012), Vector2(0.0, 0.010)]), 18)
	for j in 9:
		var a := 2.4 * j
		k.tube("m.lack", PackedVector3Array([Vector3(cos(a) * 0.05, 0.030, sin(a) * 0.05), Vector3(cos(a + 2.6) * 0.08, 0.062 + 0.004 * (j % 3), sin(a + 2.6) * 0.08)]), 0.0045, 5, true)
	k.pop()
	for j in 60:
		var h := absi(hash([j, "stub"]))
		var x := 1.36 - 0.30 * pow(float(h % 997) / 997.0, 2.0)
		var y := 0.30 + 2.6 * float(h / 997 % 991) / 991.0
		k.tube("m.lack", PackedVector3Array([Vector3(x, 0.005, y), Vector3(x + 0.016 * cos(h * 0.7), 0.005, y + 0.016 * sin(h * 0.7))]), 0.0045, 4, true)
	k.put(TAB._sandal(k), k.at(Vector3(-0.30, 0.0, 2.2), 2.1))
	k.put(P.jar(k, 0.15, 0.36, "m.pot", true), k.at(Vector3(-1.16, 0, 1.18)))
	k.sol_cyl(Vector3(-1.16, 0, 1.18), 0.15, 0.36)
	_burns(k, z, "c2", k.at(Vector3(CW, 1.52, 3.0), -PI * 0.5), 1.35, 5.5)


# ------------------------------------------------------------------ the one who snores
## a piece of felt that somebody has nailed up (part): its middle, on a wall z 0
static func _felt(k: Kit, key: String, w: float, h: float, how: int) -> String:
	var nm := "cel_felt_%s_%d_%d_%d" % [key, roundi(w * 100.0), roundi(h * 100.0), how]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 30.0)
	_spread(p, key, 9, 9, func(u: float, v: float) -> Vector3:
		var q := v * 2.0 - 1.0
		var puff := (1.0 - pow(absf(u), 3.0)) * (1.0 - pow(absf(q), 3.0))
		return Vector3(u * w * 0.5 * (1.0 + 0.02 * sin(q * 4.0 + how)), q * h * 0.5 * (1.0 + 0.02 * sin(u * 5.0 + how * 2)) - 0.012 * (1.0 - u * u) * float(how % 2), 0.010 + 0.045 * puff * (0.75 + 0.25 * sin(u * 4.0 + q * 3.0 + how))))
	for e: Array in [[-1, -1], [1, -1], [1, 1], [-1, 1], [0, 1], [0, -1]]:
		p.lathe_z("m.brass", Vector3(float(e[0]) * (w * 0.5 - 0.03), float(e[1]) * (h * 0.5 - 0.03), 0.014), 0.011, 0.007, 8)
	return nm


static func _snorer(k: Kit, z: Variant) -> void:
	_room(k, {"wall": "m.limec.cel"})
	_shines(z, "c3", 1.3, 1.5)
	var keys := ["c.grey", "c.quilt.cel", "c.wool", "c.felt", "c.maro", "c.grey", "c.quilt.cel", "c.dark"]
	var n := 0
	for s: float in [-1.0, 1.0]:      # the walls, in two courses, each from another house, as it were
		for r: Array in [[0.46, 0.96, [0.78, 1.02, 0.90, 0.92]], [1.42, 1.02, [1.00, 0.84, 1.06, 0.72]]]:
			var at := 0.50 if s > 0.0 else 0.12
			for w: float in r[2]:
				var l := minf(w, CL - 0.08 - at)
				if l > 0.3:
					var g := float(absi(hash([n, "felt"])) % 100) / 100.0
					k.put(_felt(k, keys[n % 8], l + 0.06, float(r[1]) + 0.05, n % 4), k.at(Vector3(s * CW, float(r[0]) + 0.03 * (g - 0.5), at + l * 0.5), -s * PI * 0.5) * Transform3D(Basis(Vector3.BACK, 0.05 * (g - 0.5)), Vector3.ZERO))
				at += w
				n += 1
	for j in 4:      # the vault, where they had to stand on one another
		var u: float = [-0.52, 0.50, -0.50, 0.46][j]
		var t := Vector3(1.0, -2.0 * CR * u / CW, 0).normalized()
		var nn := Vector3(t.y, -t.x, 0)
		k.put(_felt(k, keys[(j * 3 + 1) % 8], 1.10, 1.62, j), Transform3D(Basis(t, nn.cross(t), nn), Vector3(u * CW, CS + CR * (1.0 - u * u) - 0.002, 1.12 + 1.86 * (j / 2))))
	for e: Array in [[-1.10, 1.05, 0.52, 1.9, 1], [1.10, 1.05, 0.52, 1.9, 4]]:      # either side of the window
		k.put(_felt(k, keys[e[4]], e[2], e[3], 2), k.at(Vector3(float(e[0]) * 0.98, e[1], CL), PI))
	k.push(k.at(Vector3(0, 0.92, CL + 0.10)))      # and in the window whatever was left over, rolled
	for q: Array in [["c.maro", 0.0, 0.105, 0.0], ["c.grey", 0.0, 0.095, 0.195], ["c.wool", 0.02, 0.10, 0.385]]:
		k.tube(q[0], PackedVector3Array([Vector3(-0.40, 0.105 + float(q[3]), 0.05), Vector3(0.0, 0.100 + float(q[3]), 0.04), Vector3(0.40, 0.108 + float(q[3]), 0.05)]), q[2], 12, true)
		for x: float in [-0.24, 0.22]:
			k.push(k.at(Vector3(x, 0.103 + float(q[3]), 0.045)) * Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO))
			k.lathe("m.rope", PackedVector2Array([Vector2(float(q[2]) - 0.002, -0.010), Vector2(float(q[2]) + 0.007, 0.0), Vector2(float(q[2]) - 0.002, 0.010)]), 12)
			k.pop()
	k.pop()
	# with their compliments
	for q: Array in [[-1.0, 1.36, 1.05, 0.10], [-1.0, 1.62, 2.24, -0.14], [-1.0, 1.30, 3.30, 0.06], [1.0, 1.44, 1.62, -0.08], [1.0, 1.62, 2.86, 0.12]]:
		k.push(k.at(Vector3(float(q[0]) * (CW - 0.058), q[1], q[2]), -float(q[0]) * PI * 0.5) * Transform3D(Basis(Vector3.BACK, q[3]), Vector3.ZERO))
		k.bx("m.parch", -0.062, -0.040, 0.0, 0.062, 0.040, 0.002, 0.0)
		for l in 3:
			k.bx("m.lack", -0.050, 0.018 - 0.018 * l, 0.002, [0.044, 0.030, -0.012][l], 0.021 - 0.018 * l, 0.0026, 0.0, "n")
		k.lathe_z("m.brass", Vector3(0, 0.032, 0.002), 0.006, 0.005, 7)
		k.pop()
	# the bed
	k.put(_cot(k, "under", "c.wool"), k.at(Vector3(-0.96, 0, 3.84), PI))
	k.sol_box(-1.40, 0.0, 1.86, -0.54, 0.42, 3.88)
	k.put(TAB._sandal(k), k.at(Vector3(-0.32, 0.0, 2.7), PI * 0.5 + 0.2))
	k.put(P.stool(k, "m.timb"), k.at(Vector3(1.08, 0, 3.42)))
	k.sol_cyl(Vector3(1.08, 0, 3.42), 0.19, 0.45)
	k.put(KIT._ware(k, "bowl"), k.at(Vector3(1.05, 0.455, 3.44)))
	var bed: Transform3D = k.xf * k.at(Vector3(-0.96, 0, 3.84), PI)
	var breath := {"hold": 0.0}
	z.set_meta("breath", breath)
	for w in 2:
		var q := Kit.new()
		if w == 0:      # somebody asleep, all of them under the blanket
			_spread(q, "c.maro", 23, 27, func(u: float, v: float) -> Vector3:
				var y := lerpf(0.24, 1.95, v)
				var x := u * 0.52
				var along := smoothstep(0.24, 0.50, y) * (1.0 - smoothstep(1.62, 1.90, y))
				var hip := 0.6 + 0.4 * exp(-pow((y - 0.98) / 0.26, 2.0)) + 0.35 * exp(-pow((y - 0.55) / 0.20, 2.0))
				var top := 0.10 + 0.20 * along * hip
				var c := 0.05 * sin(y * 4.0)
				var over := maxf(0.0, 1.0 - pow((x - c) / (0.17 + 0.13 * hip), 2.0))
				var h := 0.300 + top * sqrt(over) + 0.008 * sin(x * 30.0 + y * 17.0)
				if absf(x) > 0.40:
					h -= (absf(x) - 0.40) * 1.7
				return Vector3(clampf(x, -0.435, 0.435), maxf(h + 0.085, 0.20), y))
			_spread(q, "c.grey", 11, 7, func(u: float, v: float) -> Vector3:      # (a cap)
				var a := lerpf(-0.2, PI * 0.5, v)
				return Vector3(0.03 + 0.105 * sin(u * 1.5) * cos(a), 0.485 + 0.10 * cos(u * 1.5) * cos(a) * 0.9 - 0.02, 0.285 - 0.13 * sin(a)))
		else:
			_spread(q, "c.maro", 17, 15, func(u: float, v: float) -> Vector3:
				var y := 0.40 + 0.085 * exp(-pow((v + 0.1 * u - 0.16) / 0.14, 2.0)) * (1.0 + 0.4 * sin(u * 7.0)) + 0.020 * sin(u * 6.0 + v * 9.0) * (1.0 - v)
				var x := u * 0.47 - 0.05
				if absf(x) > 0.39:
					y -= (absf(x) - 0.39) * 2.2
				return Vector3(clampf(x, -0.43, 0.43), y, lerpf(1.05, 1.93, v) + 0.12 * u * (1.0 - v)))
		var nd: Node3D = z.mover(["Asleep", "Up"][w], q, bed)
		for g: Node in nd.get_children():
			if w == 0 and g is GeometryInstance3D:      # (it breathes, and what moves and throws a shadow has every lamp near it draw its shadows anew in every frame)
				(g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var host: Node = z.host
		z.tick(func(dt: float) -> void:
			var h: float = host.get("sim_hour")
			var on := h > 20.4 or h < 4.62
			nd.visible = on == (w == 0)
			if w == 0 and on:
				var t := fposmod(Time.get_ticks_msec() * 0.001, 5.2) / 5.2      # (in, and after a while out)
				var a := smoothstep(0.0, 0.34, t) * (1.0 - smoothstep(0.46, 0.94, t))
				if float(breath["hold"]) > 0.0:
					breath["hold"] = float(breath["hold"]) - dt
					a = 0.0
				nd.scale = Vector3(1.0, 1.0 + 0.055 * a, 1.0))
	_burns(k, z, "c3", k.at(Vector3(-0.98, 1.50, CL), PI), 1.2, 5.0)


# ------------------------------------------------------------------ two beds, and a line of chalk
static func _two(k: Kit, z: Variant) -> void:
	_room(k, {"wall": "m.limec.cel"})
	_shines(z, "c4", 2.7)
	# each has painted their own half, as high as each of them thinks right
	for q: Array in [[-1.0, "m.dado.sick", 0.89], [1.0, "m.dado.two", 0.76]]:
		var s: float = q[0]
		P.strip(k, q[1], M.Flat.new(Vector2(s * CW, 0), Vector2(s * CW, CL), Vector2(0, 2)), 0.0, q[2], 0.004)
		P.strip(k, q[1], M.Flat.new(Vector2(minf(s * CW, 0.02), CL), Vector2(maxf(s * CW, 0.02), CL), Vector2(0, 2)), 0.0, q[2], 0.004)
		P.strip(k, q[1], M.Flat.new(Vector2(minf(s * CW, s * 0.50), 0), Vector2(maxf(s * CW, s * 0.50), 0), Vector2(0, 2)), 0.0, q[2], 0.004)
	k.put(_cot(k, "made", "c.saff"), k.at(Vector3(-1.0, 0, 3.02), PI))
	k.put(_cot(k, "left", "c.maro"), k.at(Vector3(1.0, 0, 3.02), PI))
	for s: float in [-1.0, 1.0]:
		k.sol_box(minf(s * 1.42, s * 0.58), 0.0, 1.04, maxf(s * 1.42, s * 0.58), 0.42, 3.06)
	# the table stands under the window, half on either side
	k.put(P.low_table(k, 1.30, 0.50, 0.42, "m.timb"), k.at(Vector3(0, 0, 3.68)))
	k.sol_box(-0.65, 0.0, 3.43, 0.65, 0.42, 3.93)
	# the line: from the door, over the table, up the wall and the sill
	var g := RandomNumberGenerator.new()
	g.seed = 4
	var y := 0.05
	while y < 3.43:
		var l := g.randf_range(0.10, 0.24)
		if absf(y - 1.86) > 0.10 and absf(y + l - 1.86) > 0.10 and not (y < 1.76 and y + l > 1.96):
			k.flat("m.chalk.cel", box2(-0.011 + g.randf_range(-0.004, 0.004), y, 0.012 + g.randf_range(-0.004, 0.004), minf(y + l, 3.42)), 0.003 + 0.0004 * (int(y * 10.0) % 2))
		y += l - 0.004
	k.bx("m.chalk.cel", -0.010, 0.4205, 3.42, 0.011, 0.4222, 3.93, 0.0, "b")
	k.bx("m.chalk.cel", -0.011, 0.0, 4.094, 0.010, 0.921, CL, 0.0, "s")
	k.flat("m.chalk.cel", box2(-0.010, CL - 0.003, 0.011, CL + 0.26), 0.923)
	# where it is rubbed out: a cup has been pushed over it, and back
	for j in 5:
		var a := PackedVector2Array()
		var b := PackedVector2Array()
		for i in 18:
			var e := Vector2(cos(TAU * i / 18.0), sin(TAU * i / 18.0))
			var c := Vector2(-0.18 + 0.088 * j, 1.86 + 0.012 * sin(j * 2.0))
			a.append(c + e * 0.036)
			b.append(c + e * 0.031)
		k.band("m.smear.cel", a, b, 0.0022 + 0.0003 * j)
	for q: Array in [[-0.21, 1.86, "w_tea"], [0.28, 1.95, "w_tea"]]:
		k.put(KIT._ware(k, "tea"), k.at(Vector3(q[0], 0.003, q[1]), float(q[1]) * 3.0))
	k.put(TAB._steam(k, 0.16, 0.34, "m.steam.cel"), k.at(Vector3(-0.21, 0.07, 1.86), 0.4))
	# to the left
	k.put(TAB._robe(k, "c.saff", 0), k.at(Vector3(-CW + 0.045, 1.66, 0.62), PI * 0.5))
	k.put(KIT._towel(k), k.at(Vector3(-CW + 0.055, 1.66, 0.22), PI * 0.5))
	for x: float in [0.22, 0.62]:
		k.tube("m.rail.cel", PackedVector3Array([Vector3(-CW, 1.68, x), Vector3(-CW + 0.09, 1.70, x)]), 0.011, 6, true)
	k.put(TAB._sandal(k), k.at(Vector3(-0.44, 0.0, 1.18), PI * 0.5))
	for j in 4:
		k.put(P.pecha(k, 0.13, 0.055, ["c.saff", "c.maro", "c.saff", "c.maro"][j], 0.40), k.at(Vector3(-0.34, 0.42 + 0.0555 * j, 3.72), PI * 0.5))
	k.sol_box(-0.56, 0.40, 3.42, 0.64, 0.645, 3.92)
	k.put(KIT._ware(k, "pen"), k.at(Vector3(-0.09, 0.421, 3.60), 0.0))
	k.put(KIT._ware(k, "pen"), k.at(Vector3(-0.13, 0.421, 3.60), 0.0))
	# to the right
	k.put(TAB._robe(k, "c.maro", 1), k.at(Vector3(0.62, 0.36, 0.60), 0.9) * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 + 0.04), Vector3(0, -0.33, 0.45)))
	k.push(k.at(Vector3(0.30, 0.0, 0.98), 0.7))
	k.put(TAB._sandal(k), k.at(Vector3(0.0, 0.0, 0.0), 0.4))
	k.pop()
	for q: Array in [[0.22, 3.62, 0.5, 0.0], [0.40, 3.74, -0.4, 0.056], [0.44, 3.58, 1.3, 0.0]]:
		k.put(P.pecha(k, 0.13, 0.055, "c.maro", 0.36), k.at(Vector3(q[0], 0.42 + float(q[3]), q[1]), q[2]))
	for q: Array in [[0.60, 0.42, 3.86], [0.14, 0.42, 3.86], [0.42, 0.0, 3.22], [1.33, 0.0, 0.80]]:
		k.put(KIT._ware(k, "tea"), k.at(Vector3(q[0], q[1], q[2]), float(q[0]) * 5.0))
	# a lute, on the bed, where one would lie
	_lute(k, k.at(Vector3(0.94, 0.52, 2.62), 2.9) * Transform3D(Basis(Vector3.RIGHT, -0.05), Vector3.ZERO))
	_burns(k, z, "c4", k.at(Vector3(-CW, 1.36, 2.62), PI * 0.5), 1.25, 5.5)
	k.put(_dish(k), k.at(Vector3(CW, 1.36, 2.62), -PI * 0.5))


## a lute with a long neck, on its back: its body at the origin, the neck to -z
static func _lute(k: Kit, f: Transform3D) -> void:
	k.push(f)
	var o := PackedVector2Array()
	for j in 22:
		var a := TAU * j / 22.0
		o.append(Vector2(cos(a) * (0.125 - 0.030 * sin(a)), sin(a) * 0.17 + 0.03))
	k.prism("m.leaf.cel", o, -0.055, 0.0, {"top": true, "topkey": "m.leafn.cel", "smooth": true})
	k.bx("m.leafd.cel", -0.017, -0.020, -0.66, 0.017, 0.006, -0.11, 0.004)
	k.bx("m.leafd.cel", -0.026, -0.030, -0.78, 0.026, 0.004, -0.66, 0.006)
	k.lathe("m.lack", PackedVector2Array([Vector2(0.036, 0.0012), Vector2(0.0, 0.0012)]), 16)
	for x: float in [-0.009, 0.0, 0.009]:
		k.tube("m.brass", PackedVector3Array([Vector3(x, 0.012, 0.13), Vector3(x, 0.009, -0.68)]), 0.0011, 3)
	k.bx("m.leafd.cel", -0.030, 0.0, 0.124, 0.030, 0.011, 0.134, 0.002)
	k.pop()


# ------------------------------------------------------------------ gone to Voth
static func _gone(k: Kit, z: Variant) -> void:
	_room(k, {"wall": "m.limec.cel", "pane": "", "bars": false})
	_shines(z, "c5", 2.9)
	# the bed, stripped; on it what belongs to the house, folded
	k.put(_cot(k, "bare"), k.at(Vector3(-0.98, 0, 3.74), PI))
	k.sol_box(-1.40, 0.0, 1.76, -0.56, 0.42, 3.78)
	k.push(k.at(Vector3(-0.98, 0.292, 3.38)))
	var sp := PackedVector3Array()
	k.tube("c.wool", PackedVector3Array([Vector3(-0.34, 0.165, 0.0), Vector3(0.0, 0.160, 0.0), Vector3(0.34, 0.165, 0.0)]), 0.165, 18, true)
	for e: float in [-1.0, 1.0]:      # (its end shows how often it was turned)
		sp.clear()
		for j in 40:
			var a := 0.62 * j
			sp.append(Vector3(e * 0.3415, 0.165 + sin(a) * 0.0040 * j, cos(a) * 0.0040 * j))
		k.tube("c.linen", sp, 0.004, 4)
		k.push(k.at(Vector3(e * 0.20, 0.162, 0.0)) * Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO))
		k.lathe("m.rope", PackedVector2Array([Vector2(0.163, -0.011), Vector2(0.173, 0.0), Vector2(0.163, 0.011)]), 18)
		k.pop()
	k.pop()
	for j in 3:
		k.bx(["c.maro", "c.wool", "c.linen"][j], -1.26 + 0.006 * j, 0.292 + 0.062 * j, 2.34 + 0.004 * j, -0.70 - 0.004 * j, 0.352 + 0.062 * j, 2.74 - 0.007 * j, 0.022)
	# the shelf
	k.push(k.at(Vector3(CW, 0, 2.55), -PI * 0.5))
	k.bx("m.rail.cel", -0.52, 1.235, 0.0, 0.52, 1.265, 0.24, 0.006, "n")
	for x: float in [-0.40, 0.40]:
		k.prism("m.rail.cel", PackedVector2Array([Vector2(x - 0.014, 0.0), Vector2(x + 0.014, 0.0), Vector2(x + 0.014, 0.19), Vector2(x - 0.014, 0.19)]), 1.195, 1.235, {})
		k.bx("m.rail.cel", x - 0.014, 1.02, 0.0, x + 0.014, 1.20, 0.030, 0.004, "n")
	k.push(k.at(Vector3(-0.18, 1.265, 0.120)))
	k.lathe("m.waxr.cel", PackedVector2Array([Vector2(0.042, 0.0), Vector2(0.044, 0.003), Vector2(0.049, 0.0045), Vector2(0.054, 0.003), Vector2(0.057, 0.0)]), 30)
	for j in 4:
		k.ball("m.waxr.cel", Vector3(cos(j * 1.9 + 0.4) * (0.066 + 0.008 * j), 0.0005, sin(j * 1.9 + 0.4) * (0.066 + 0.008 * j)), 0.0052, 7, 0.45)
	k.pop()
	k.push(k.at(Vector3(0.17, 1.265, 0.115), 0.25))      # cut hair, in a paper
	k.bx("m.parch", -0.075, 0.0, -0.048, 0.075, 0.021, 0.048, 0.007)
	k.quad("m.parch", Vector3(-0.074, 0.0215, -0.046), Vector3(0.074, 0.0215, -0.046), Vector3(0.0, 0.0225, 0.030), Vector3(0.0, 0.0225, 0.030), Vector3.UP)
	for j in 9:
		k.tube("m.hair.cel", PackedVector3Array([Vector3(0.060, 0.012, -0.024 + 0.006 * j), Vector3(0.092, 0.011, -0.030 + 0.0075 * j), Vector3(0.112 + 0.004 * (j % 3), 0.003, -0.040 + 0.010 * j)]), 0.0022, 4, true)
	k.bx("c.maro", -0.005, -0.0005, -0.0490, 0.005, 0.0235, 0.0490, 0.0)
	k.pop()
	# what the wall has kept: it is cleaner where something hung
	for q: Array in [[-1.42, 1.02, 0.44, 0.62], [-0.86, 0.60, 0.40, 1.06], [0.86, 1.30, 0.34, 0.34]]:
		P.slab(k, "m.limew.cel", PackedVector2Array([Vector2(q[0], q[1]), Vector2(float(q[0]) + float(q[2]), q[1]), Vector2(float(q[0]) + float(q[2]) - 0.01, float(q[1]) + float(q[3])), Vector2(float(q[0]) + 0.015, float(q[1]) + float(q[3]))]), -0.01, 0.003)
		k.tube("m.iron", PackedVector3Array([Vector3(float(q[0]) + float(q[2]) * 0.5, float(q[1]) + float(q[3]) + 0.05, 0.0), Vector3(float(q[0]) + float(q[2]) * 0.5, float(q[1]) + float(q[3]) + 0.062, 0.035)]), 0.0035, 5, true)
	k.pop()
	# the window has been opened outward and hooked
	for s: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(s * 0.43, 0.94, CL + 0.33), s * 1.25))
		var w := -s * 0.40
		for q: Array in [[0.0, 0.0, w, 0.03], [0.0, 0.57, w, 0.60], [0.0, 0.0, -s * 0.03, 0.60], [w + s * 0.03, 0.0, w, 0.60], [w * 0.5 - 0.009, 0.0, w * 0.5 + 0.009, 0.60]]:
			k.bx("m.beam.cel", minf(q[0], q[2]), q[1], -0.012, maxf(q[0], q[2]), q[3], 0.012, 0.0)
		k.pop()
	# the floor has been washed
	k.put(_broom(k), k.at(Vector3(1.28, 0.0, 0.94), -PI * 0.5) * Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3(0, 0, 0.06)))
	k.put(_pail(k), k.at(Vector3(1.10, 0, 1.30), 0.6))
	k.sol_cyl(Vector3(1.10, 0, 1.30), 0.17, 0.30)


## a pail with water in it (part), a cloth over its edge
static func _pail(k: Kit) -> String:
	if k.has_part("cel_pail"):
		return "cel_pail"
	var p := k.part("cel_pail", 40.0)
	p.lathe("m.leafn.cel", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.125, 0.0), Vector2(0.125, 0.0), Vector2(0.160, 0.29), Vector2(0.160, 0.29), Vector2(0.146, 0.29), Vector2(0.128, 0.12)]), 20)
	for y: float in [0.05, 0.22]:
		var r := lerpf(0.125, 0.160, y / 0.29)
		p.lathe("m.iron", PackedVector2Array([Vector2(r - 0.002, y - 0.011), Vector2(r + 0.004, y - 0.011), Vector2(r + 0.0065, y + 0.011), Vector2(r, y + 0.011)]), 20)
	p.flat("water.b", P._disc(0.140, 20), 0.215)
	var pts := PackedVector3Array()
	for j in 11:
		var a := PI * j / 10.0
		pts.append(Vector3(cos(a) * 0.155, 0.27 + sin(a) * 0.17, 0.05 * sin(a)))
	p.tube("m.iron", pts, 0.005, 5)
	_spread(p, "c.grey", 7, 7, func(u: float, v: float) -> Vector3:
		var a := lerpf(-0.10, 0.18, v)
		return Vector3(0.155 + (0.018 if a > 0.0 else -0.018) + 0.006 * sin(u * 6.0), 0.300 - absf(a), u * 0.085 + 0.01 * sin(v * 5.0)))
	return "cel_pail"


# ------------------------------------------------------------------ the oldest: nothing in it
const WAY := [Vector2(-0.34, 1.30), Vector2(-0.20, 1.95), Vector2(0.02, 2.75), Vector2(0.03, 3.66)]      # from the bed to the window


static func _hollow(p: Vector2) -> float:
	var d := 9.0
	for j in WAY.size() - 1:
		var a: Vector2 = WAY[j]
		var b: Vector2 = WAY[j + 1]
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)))
	return exp(-pow(d / 0.17, 2.0))


static func _oldest(k: Kit, z: Variant) -> void:
	_room(k, {"wall": "m.limeo.cel", "pane": "", "bars": false, "floor": false})
	_shines(z, "c6", 2.9)
	# the floor, and the way that has been worn into it
	for i in 26:
		for j in 38:
			var c: Array = []
			var n: Array = []
			var uv: Array = []
			for e: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
				var q := Vector2(lerpf(-CW, CW, e.x / 26.0), CL * e.y / 38.0)
				c.append(Vector3(q.x, -0.016 * _hollow(q), q.y))
				n.append(Vector3((_hollow(q + Vector2(0.01, 0)) - _hollow(q - Vector2(0.01, 0))) * 0.8, 1.0, (_hollow(q + Vector2(0, 0.01)) - _hollow(q - Vector2(0, 0.01))) * 0.8).normalized())
				uv.append(q)
			M.q4(k, "f.worn.cel", c, n, uv)
	# a mat, a blanket
	k.push(k.at(Vector3(-0.66, 0.0, 1.62)))
	k.bx("f.reed", -0.36, 0.0, -0.98, 0.36, 0.030, 0.98, 0.010, "b")
	for e: float in [-1.0, 1.0]:
		k.bx("c.maro", -0.365, 0.0, minf(e * 0.985, e * 0.90), 0.365, 0.033, maxf(e * 0.985, e * 0.90), 0.011, "b")
	k.bx("c.wool", -0.27, 0.030, 0.42, 0.27, 0.115, 0.80, 0.030)
	k.pop()
	# forty-three pairs
	var ps: Array = []
	for j in 15:
		ps.append([Vector3(CW - 0.155, 0, 0.62 + 0.236 * j), -PI * 0.5])
	for j in 11:
		ps.append([Vector3(1.14 - 0.228 * j, 0, CL - 0.155), PI])
	for j in 17:
		ps.append([Vector3(-CW + 0.155, 0, 3.94 - 0.236 * j), PI * 0.5])
	for j in ps.size():
		var h := absi(hash([j, "pair"]))
		k.put(_worn(k, 1.0 if j == 28 else -1.0, h % 3), k.at(ps[j][0], float(ps[j][1]) + 0.05 * (float(h / 7 % 11) / 5.0 - 1.0)))
	_burns(k, z, "c6", k.at(Vector3(-CW, 1.12, 0.52), PI * 0.5), 0.75, 5.0)


## a pair that has been walked through (part): its toes to -z; which: the side that went first (-1 left)
static func _worn(k: Kit, which: float, age: int) -> String:
	var nm := "cel_worn_%d_%d" % [int(which), age]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 22.0)
	for e: float in [-1.0, 1.0]:
		var o := PackedVector2Array()
		var b := PackedVector2Array()
		for j in 18:
			var a := TAU * j / 18.0
			o.append(Vector2(e * 0.056 + cos(a) * (0.043 + 0.006 * sin(a)), -sin(a) * 0.125))
			var r := (0.55 + 0.10 * sin(a * 3.0 + age)) if e == which else 0.0
			b.append(Vector2(e * 0.056 + cos(a) * 0.040 * r, -0.052 - sin(a) * 0.058 * r))
		p.prism("m.reed", o, 0.0, 0.0125 - 0.0015 * age, {"top": false})
		if e == which:
			p.band("m.reed", o, b, 0.0125 - 0.0015 * age)
			p.flat("m.lack", b, 0.002)
		else:
			p.flat("m.reed", o, 0.0125 - 0.0015 * age)
		for s: float in [-1.0, 1.0]:
			if e == which and s == which and age == 2:
				continue
			p.tube("m.rope", PackedVector3Array([Vector3(e * 0.056 + s * 0.040, 0.012, 0.0), Vector3(e * 0.056 + s * 0.018, 0.036 - 0.006 * age, -0.040), Vector3(e * 0.056, 0.016, -0.088)]), 0.0055, 5)
	return nm


# ------------------------------------------------------------------ the warm passage
const PX := -0.4                       # its middle
const PA := 4.10
const PB := 21.4
const PS := 2.35
const PR := 1.10
const DITCH := Vector2(0.32, 0.48)     # the water runs along here, by the east wall
const DOOR := {"w": 1.1, "h": 2.3, "rise": 1.25, "n": 18, "nosill": true}
const SHOW := {"w": 1.70, "y": 0.50, "h": 1.70, "rise": 1.15, "n": 22, "shut": true}      # onto the garden


static func _cross(k: Kit, z: Variant) -> void:
	k.flat("f.flag.cel", box2(-1.3, ZW, 0.5, PA), 0.0)
	k.flat("f.flag.cel", box2(-1.4, PA, DITCH.x - 0.08, PB), 0.0)
	k.flat("f.flag.cel", box2(DITCH.x - 0.08, 16.2, 0.6, PB), 0.0)
	k.flat("f.flag.cel", box2(DITCH.x - 0.08, PA, 0.6, 5.0), 0.0)
	k.sol_floor(box2(-1.5, ZW, 0.7, PB + 0.1), 0.0, 0.5)
	# the ditch: what the baths have done with goes this way to the street, and warms it
	for q: Array in [[DITCH.x - 0.08, 5.0, DITCH.x, 16.2], [DITCH.y, 5.0, 0.6, 16.2], [DITCH.x, 5.0, DITCH.y, 5.08], [DITCH.x, 16.12, DITCH.y, 16.2]]:
		k.flat("m.hone.cel", box2(q[0], q[1], q[2], q[3]), 0.002)
	for q: Array in [[DITCH.x, 1.0], [DITCH.y, -1.0]]:
		k.quad("m.tile.sea", Vector3(q[0], -0.16, 5.08), Vector3(q[0], -0.16, 16.12), Vector3(q[0], 0.002, 16.12), Vector3(q[0], 0.002, 5.08), Vector3(q[1], 0, 0))
	for q: Array in [[5.08, 1.0], [16.12, -1.0]]:
		k.quad("m.tile.sea", Vector3(DITCH.x, -0.16, q[0]), Vector3(DITCH.y, -0.16, q[0]), Vector3(DITCH.y, 0.002, q[0]), Vector3(DITCH.x, 0.002, q[0]), Vector3(0, 0, q[1]))
	k.flat("m.tile.sea", box2(DITCH.x, 5.08, DITCH.y, 16.12), -0.16)
	k.flat("water.run", box2(DITCH.x, 5.08, DITCH.y, 16.12), -0.055)
	for j in 9:      # (it goes down here, before the street)
		k.bx("m.iron", DITCH.x, -0.012, 5.10 + 0.045 * j, DITCH.y, 0.0, 5.118 + 0.045 * j, 0.0, "ew")
	# its walls
	var a := M.Flat.new(Vector2(-1.4, PA), Vector2(-1.4, PB), Vector2(PX, 12))
	var b := M.Flat.new(Vector2(0.6, PA), Vector2(0.6, PB), Vector2(PX, 12))
	var show := SHOW.merged({"s": 9.4 - PA, "trim": ["m.hone.cel", 0.11, 0.025]})
	M.wall(k, "m.lime.cel", a, 0.40, 0.0, PS, [show, DOOR.merged({"s": 14.0 - PA, "trim": ["m.hone.cel", 0.12, 0.03]})], {"sillkey": "m.hone.cel", "solid": false})
	M.wall(k, "m.lime.cel", b, 0.40, 0.0, PS, [SHOW.merged({"s": 9.4 - PA, "trim": ["m.hone.cel", 0.11, 0.025], "deep": 0.30, "fill": "p.day", "fill_d": 0.22, "frame": ["m.beam.cel", 0.05, 0.06, 0.19]}), DOOR.merged({"s": 17.0 - PA, "trim": ["m.hone.cel", 0.12, 0.03]}),
		{"s": 16.0 - PA, "w": 0.20, "h": 0.17, "rise": 0.0, "nosill": true, "shut": true, "deep": 0.02, "fill": "m.lack", "fill_d": 0.015}], {"sillkey": "m.hone.cel", "solid": false})
	_piers(k, false, PA, PB, -2.2, -1.4, 4.6, [[14.0, 0.55, 2.2]])
	_piers(k, false, PA, PB, 0.6, 1.4, 4.6, [[17.0, 0.55, 2.2]])
	for x: float in [-0.44, 0.0, 0.44]:
		k.bx("m.beam.cel", 0.6 + 0.165, 0.5, 9.4 + x - 0.014, 0.6 + 0.20, 2.17 - 1.15 * pow(x / 0.85, 2.0), 9.4 + x + 0.014, 0.0, "tb")
	for y: float in [0.92, 1.34, 1.76]:
		var w := 0.83 * sqrt(clampf((2.2 - y) / 1.15, 0.0, 1.0)) - 0.03
		k.bx("m.beam.cel", 0.6 + 0.17, y - 0.014, 9.4 - w, 0.6 + 0.195, y + 0.014, 9.4 + w, 0.0, "ns")
	for run: Array in [[a, [Vector2(4.45 - 0.02, 6.17), Vector2(9.23, 10.57)]], [b, [Vector2(4.43, 6.17), Vector2(12.23, 13.57), Vector2(11.78, 12.02)]]]:
		P.strip(k, "m.tile.pale", run[0], 0.0, 1.16, 0.006, run[1])
		P.strip(k, "m.tile.ochre", run[0], 1.16, 1.26, 0.010, run[1])
		P.strip(k, "m.tile.pale", run[0], 0.0, 0.38, 0.006, [], 4.43, 6.17)
	M.tympanum(k, "m.lime.cel", Vector2(PX, PA), Vector2(1, 0), Vector2(PX, 12), PW, PS, PR, 0.0, [{"s": PW * 0.5, "w": 1.8, "h": 2.6, "rise": 1.45, "n": 24, "nosill": true}], {"t": 0.25, "solid": false})
	M.tympanum(k, "m.lime.cel", Vector2(PX, PB), Vector2(1, 0), Vector2(PX, 12), PW, PS, PR, 0.0, [{"s": PW * 0.5, "w": 1.1, "y": 0.86, "h": 1.30, "rise": 1.30, "n": 22, "shut": true, "deep": 0.26, "fill": "m.lime.cel", "fill_d": 0.26, "trim": ["m.hone.cel", 0.09, 0.02]}], {"sillkey": "m.hone.cel"})
	M.vault(k, "m.lime.cel", Vector2(PX, PA - INTO), Vector2(PX, PB + INTO), PW, PS, PR, {"n": 20, "m": 4})
	for q: float in [6.35, 8.15, 10.65, 12.45, 15.45, 18.95]:
		M.rib(k, "m.hone.cel", Vector3(PX, PS, q), Vector3.RIGHT, PW - 0.16, PR - 0.10, 0.26, 0.12, {"feet": 0.30, "solid": false, "n": 20})
		for s: float in [-1.0, 1.0]:
			k.bx("m.hone.cel", PX + minf(s, s * 0.86), PS - 0.42, q - 0.16, PX + maxf(s, s * 0.86), PS - 0.30, q + 0.16, 0.012, "w" if s < 0.0 else "e")
	# at its end one waits: the seat is warm, since the water comes by under it
	k.sb("m.tile.pale", -1.4, 0.0, 20.93, 0.6, 0.41, PB, 0.0, "bsew")
	k.bx("m.hone.cel", -1.4, 0.41, 20.90, 0.6, 0.455, PB, 0.010, "bsew")
	k.bx("m.tile.ochre", -1.4, 0.36, 20.925, 0.6, 0.41, 20.94, 0.0, "tbsew")
	k.quad("m.hone.cel", Vector3(-1.4, 0.41, 20.90), Vector3(0.6, 0.41, 20.90), Vector3(0.6, 0.41, 20.95), Vector3(-1.4, 0.41, 20.95), Vector3.DOWN)
	for q: Array in [[-1.02, 0.2], [0.24, -0.15]]:
		k.put(P.cushion(k, "c.grey"), k.at(Vector3(q[0], 0.455, 21.14), q[1]) * Transform3D(Basis.from_scale(Vector3(0.62, 0.7, 0.62)), Vector3.ZERO))
	k.push(k.at(Vector3(PX + 0.02, 0.862, 21.53)))      # (kept warm over a flame no bigger than a thumb)
	k.lathe("m.brass", PackedVector2Array([Vector2(0.060, 0.084), Vector2(0.080, 0.084), Vector2(0.080, 0.091), Vector2(0.060, 0.091), Vector2(0.060, 0.084)]), 18)
	for j in 3:
		var w := TAU * j / 3.0 + 0.5
		k.tube("m.brass", PackedVector3Array([Vector3(cos(w) * 0.074, 0.086, sin(w) * 0.074), Vector3(cos(w) * 0.092, 0.0, sin(w) * 0.092)]), 0.0045, 5)
	k.lathe("m.brass", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.022, 0.0), Vector2(0.030, 0.013), Vector2(0.026, 0.013), Vector2(0.0, 0.006)]), 12)
	k.put(P.flame(k, 0.012, 0.046), Transform3D(Basis.IDENTITY, Vector3(0, 0.010, 0)))
	k.pop()
	k.put(_kettle(k), k.at(Vector3(PX + 0.02, 0.953, 21.53), 0.7))
	for q: Array in [[Vector3(-1.4, 1.84, 12.95), 0.5], [Vector3(0.6, 1.84, 15.86), -0.5], [Vector3(-1.4, 1.84, 6.76), 0.5]]:      # a glass on a bracket beside either door, and by the way in
		k.put(P.sconce(k), k.at(q[0], PI * float(q[1])))
	for j in 3:
		k.put(KIT._ware(k, "tea"), k.at(Vector3(PX + 0.24 + 0.10 * (j % 2), 0.862, 21.50 + 0.085 * (j / 2) + 0.03 * j), j * 1.3))
	# the two leaves: a pale one with barley on it, and one that has swollen
	for q: Array in [["Sick", Vector3(-1.4, 0, 14.0), PI * 0.5, 0, "m.leafn.cel"], ["Bath", Vector3(0.6, 0, 17.0), -PI * 0.5, 1, "m.leafd.cel"]]:
		var kind: int = q[3]
		var key: String = q[4]
		var o: Dictionary = P.door(z, q[0], k.at(q[1], q[2]), 1.13, 2.31, {"one": true, "back": 0.855, "open": 1.75, "speed": 0.8, "sound": 0.45, "draw": func(p: Kit, lw: float, _h: float) -> void:
			p.push(p.at(Vector3(lw * 0.5, 0.008, 0.050)))
			_wide(p, kind, key)
			p.pop()})
		z.tick(func(_dt: float) -> void: o["side"] = 1.0)
	_garden(k, z)


const PW := 2.0


## the leaf of a broad door: its face z 0. kind 0: a panel of paper in it, 1: tarred boards and a wave cut out
static func _wide(p: Kit, kind: int, key: String) -> void:
	var hw := 0.560
	var top := func(x: float) -> float: return 2.312 - 1.25 * pow(x / 0.562, 2.0)
	for j in 6:
		var a := -hw + hw * j / 3.0 + 0.0018
		var b := a + hw / 3.0 - 0.0036
		var pl := PackedVector2Array([Vector2(a, 0.0), Vector2(b, 0.0)])
		for i in 4:
			var x := lerpf(b, a, i / 3.0)
			pl.append(Vector2(x, top.call(x)))
		P.slab(p, key, pl, -0.045, 0.0)
	for y: float in [0.20, 0.98]:
		p.bx(key, -hw + 0.04, y, 0.0, hw - 0.04, y + 0.10, 0.024, 0.007, "n")
	if kind == 0:
		var g := {"s": 0.0, "w": 0.62, "y": 1.16, "h": 0.86, "rise": 0.70, "n": 14}
		p.push(p.at(Vector3.ZERO))
		var run := M.Flat.new(Vector2(0.31, 0), Vector2(-0.31, 0), Vector2(0, 5))
		g["s"] = 0.31
		M.pane(p, "p.pane", run, g, -0.004)
		M.band(p, key, run, g, 0.0, 0.04, -0.026, 0.0, true)
		p.pop()
		p.put(P.sigil(p, 8, "m.leafd.cel", false), p.at(Vector3(0, 1.50, 0.006)) * Transform3D(Basis.from_scale(Vector3(0.34, 0.34, 0.4)), Vector3.ZERO))
	else:
		p.put(P.sigil(p, 4, "m.leafn.cel", true), p.at(Vector3(0, 1.44, 0.0)) * Transform3D(Basis.from_scale(Vector3(0.46, 0.46, 0.5)), Vector3.ZERO))
	p.bx("m.brass", 0.40, 1.00, 0.024, 0.43, 1.20, 0.050, 0.006, "n")
	for y: float in [1.01, 1.17]:
		p.bx("m.brass", 0.405, y, 0.0, 0.425, y + 0.02, 0.03, 0.0, "n")


## a kettle with a long spout (part)
static func _kettle(k: Kit) -> String:
	if k.has_part("cel_kettle"):
		return "cel_kettle"
	var p := k.part("cel_kettle", 40.0)
	p.lathe("m.brass.cop", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.075, 0.0), Vector2(0.080, 0.006), Vector2(0.108, 0.045), Vector2(0.112, 0.085), Vector2(0.090, 0.135), Vector2(0.048, 0.160), Vector2(0.046, 0.172), Vector2(0.054, 0.176), Vector2(0.050, 0.186), Vector2(0.016, 0.200), Vector2(0.012, 0.212), Vector2(0.018, 0.224), Vector2(0.0, 0.232)]), 24)
	p.tube("m.brass.cop", Kit.bend(PackedVector3Array([Vector3(0.095, 0.050, 0), Vector3(0.155, 0.080, 0), Vector3(0.170, 0.170, 0), Vector3(0.205, 0.205, 0)]), 0.04, 4), 0.019, 8)
	var pts := PackedVector3Array()
	for j in 12:
		var a := PI * j / 11.0
		pts.append(Vector3(cos(a) * 0.080, 0.145 + sin(a) * 0.165, 0))
	p.tube("m.brass", pts, 0.006, 6)
	return "cel_kettle"


## between the cells and the sick, open to the sky: what one sees from the passage
const GX := Vector2(-6.7, -1.8)
const GZ2 := Vector2(8.35, 10.45)
const GH := 4.4
static func _garden(k: Kit, z: Variant) -> void:
	var run := M.Flat.new(Vector2(GX.y, GZ2.x), Vector2(GX.y, GZ2.y), Vector2(-4, 9.4))
	M.wall(k, "m.limeg.cel", run, 0.02, 0.0, GH, [SHOW.merged({"s": 9.4 - GZ2.x})], {"solid": false})
	for q: Array in [[Vector2(GX.x, GZ2.x), Vector2(GX.y, GZ2.x)], [Vector2(GX.y, GZ2.y), Vector2(GX.x, GZ2.y)], [Vector2(GX.x, GZ2.y), Vector2(GX.x, GZ2.x)]]:
		M.wall(k, "m.limeg.cel", M.Flat.new(q[0], q[1], Vector2(-4, 9.4)), 0.1, 0.0, GH, [], {"solid": false})
	k.flat("p.sky", box2(GX.x, GZ2.x, GX.y, GZ2.y), GH, false)
	k.flat("m.gravel.cel", box2(GX.x, GZ2.x, GX.y, GZ2.y), 0.0)
	z.lit(z.area(Vector3(-4.25, GH - 0.06, 9.4), Vector3(0.12, -1, 0.0), 4.4, 1.9, Color(0.90, 0.95, 1.0), 2.4, 8.0, {"spec": 0.3, "fog": 0.7, "shadow": true, "gi": 0.22}), "day", 0.0)
	z.lit(z.area(Vector3(-4.25, GH - 0.08, 9.4), Vector3(0.12, -1, 0.0), 4.4, 1.9, Color(0.60, 0.72, 1.0), 0.42, 8.0, {"spec": 0.4, "fog": 0.7}), "night", 0.05)
	# a stone with a hollow, and a cane that lets the rain into it a drop at a time; stones; moss; bamboo
	_stone(k, Vector3(-3.15, 0.0, 9.78), Vector3(0.40, 0.42, 0.34), 3, "m.dry")
	k.push(k.at(Vector3(-3.12, 0.40, 9.76)))
	k.lathe("m.chis", PackedVector2Array([Vector2(0.24, -0.03), Vector2(0.22, 0.035), Vector2(0.20, 0.038), Vector2(0.17, 0.0), Vector2(0.0, -0.02)]), 22)
	k.flat("water.b", P._disc(0.185, 22), 0.022)
	k.pop()
	k.tube("m.leafy.cel", PackedVector3Array([Vector3(-3.25, 0.86, 10.45), Vector3(-3.16, 0.80, 10.06), Vector3(-3.12, 0.76, 9.80)]), 0.026, 9, true)
	for q: Array in [[-4.70, 0.0, 9.05, 0.52, 0.66, 0.40, 1], [-5.32, 0.0, 9.50, 0.34, 0.34, 0.30, 2], [-2.45, 0.0, 8.85, 0.26, 0.20, 0.22, 5]]:
		_stone(k, Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]), q[6], "m.dry")
	var g := RandomNumberGenerator.new()
	g.seed = 11
	for q: Array in [[-3.65, 9.35, 0.62], [-4.35, 9.80, 0.80], [-5.25, 8.85, 0.72], [-2.55, 9.95, 0.52], [-6.10, 9.70, 0.70], [-2.30, 8.62, 0.40], [-5.70, 10.15, 0.50]]:
		k.ball("m.moss", Vector3(q[0], -0.03, q[1]), q[2], 18, 0.26 + 0.05 * g.randf())
	var j := 0
	for q: Array in [[-6.28, 9.80, 1.0], [-5.78, 9.62, 1.0], [-5.30, 9.84, 1.0], [-4.72, 9.86, 1.0], [-6.42, 9.18, 0.0], [-6.02, 8.72, -1.0], [-5.42, 8.60, -1.0], [-3.92, 8.62, -1.0], [-3.44, 8.76, -1.0], [-2.86, 8.58, -1.0]]:
		var yaw := float(q[2]) * PI * 0.5 + g.randf_range(-0.7, 0.7)      # (each leans away from the wall it stands by: their leaves came through it, over the beds)
		k.put(_bamboo(k, j % 3), Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(1, g.randf_range(0.86, 1.0), 1)), Vector3(q[0], 0, q[1])))
		j += 1
	z.probe(Vector3(-4.25, 2.2, 9.4), Vector3(4.9, 4.4, 2.1), {"far": 30.0})


## a stone as it was found: half its size in every direction
static func _stone(k: Kit, c: Vector3, s: Vector3, seed_: int, key: String) -> void:
	var rows: Array = []
	for i in 9:
		var t := PI * i / 8.0
		var row := PackedVector3Array()
		for j in 15:
			var a := TAU * (j % 14) / 14.0
			var d := Vector3(sin(t) * cos(a), cos(t), sin(t) * sin(a))
			var r := 1.0 + 0.16 * sin(d.x * 3.1 + seed_) * cos(d.z * 2.7 - seed_ * 2.0) + 0.10 * sin(d.y * 4.0 + seed_ * 1.7 + d.x * 5.0)
			var q := d * r
			q.y = maxf(q.y, -0.15)
			row.append(c + Vector3(q.x * s.x, q.y * s.y, q.z * s.z))
		rows.append(row)
	k.sheet(key, rows, true, 1.0)


static func _bamboo(k: Kit, how: int) -> String:
	var nm := "cel_cane_%d" % how
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 40.0)
	var g := RandomNumberGenerator.new()
	g.seed = 77 + how
	var at := func(y: float) -> Vector3: return Vector3(0.30 * pow(y / 4.2, 2.0) * (1.0 + 0.4 * how), y, 0.05 * sin(y * 1.1 + how))
	var pts := PackedVector3Array()
	var rad := PackedFloat32Array()
	for j in 9:
		pts.append(at.call(4.25 * j / 8.0))
		rad.append(lerpf(0.021, 0.008, j / 8.0))
	p.tube("m.leafy.cel", pts, rad, 7)
	for j in 11:
		var y := 0.28 + 0.36 * j
		var c: Vector3 = at.call(y)
		p.push(p.at(c))
		p.lathe("m.leafn.cel", PackedVector2Array([Vector2(lerpf(0.0205, 0.0085, y / 4.25), -0.006), Vector2(lerpf(0.0250, 0.0115, y / 4.25), 0.0), Vector2(lerpf(0.0205, 0.0085, y / 4.25), 0.006)]), 7)
		p.pop()
		if y < 1.2:
			continue
		for i in 9:      # leaves: long, narrow, hanging
			var a := g.randf() * TAU
			var l := g.randf_range(0.13, 0.24)
			var o := c + Vector3(cos(a), g.randf_range(-0.05, 0.25), sin(a)) * g.randf_range(0.05, 0.30)
			var d := Vector3(cos(a), g.randf_range(-0.9, -0.1), sin(a)).normalized()
			var w := d.cross(Vector3.UP).normalized() * l * 0.085
			var n := w.cross(d).normalized()
			n = n if n.y > 0.0 else -n
			for e: float in [1.0, -1.0]:
				p.face("m.leafy.cel", PackedVector3Array([o, o + d * l * 0.35 + w, o + d * l, o + d * l * 0.35 - w]), n * e)
	return nm


# ------------------------------------------------------------------ the infirmary
const SA := Vector2(-30.0, 10.6)
const SB := Vector2(-2.2, 21.4)
const SQ := 16.0                       # its middle
const SW := 10.8
const SS := 2.40
const SR := 2.20
const SBAY := 3.9714


static func bay(i: int) -> float:      # 0..6 from the west: the middle of it
	return SA.x + SBAY * (i + 0.5)


static func sag(q: float) -> float:      # how high its vault is there
	return SS + SR * (1.0 - pow((q - SQ) / (SW * 0.5), 2.0))


static func _sick(k: Kit, z: Variant) -> void:
	k.flat("f.scrub.cel", box2(SA.x, SA.y + 2.4, SB.x, SB.y - 2.8), 0.0)      # boards down the middle, brick under the beds
	k.flat("f.tile.cel", box2(SA.x, SA.y, SB.x, SA.y + 2.28), 0.0)
	k.flat("f.tile.cel", box2(SA.x, SB.y - 2.68, SB.x, SB.y), 0.0)
	k.flat("m.hone.cel", box2(SA.x, SA.y + 2.28, SB.x, SA.y + 2.4), 0.001)
	k.flat("m.hone.cel", box2(SA.x, SB.y - 2.8, SB.x, SB.y - 2.68), 0.001)
	k.sol_floor(box2(SA.x - 0.1, SA.y - 0.1, SB.x + 0.5, SB.y + 0.1), 0.0, 0.5)
	k.flat("f.flag.cel", box2(SB.x, 13.4, SB.x + 0.8, 14.6), 0.0)
	# the windows are to the north, one over every bed's head, and one by the door
	var n := M.Flat.new(Vector2(SA.x, SA.y), Vector2(SB.x, SA.y), Vector2(-16, SQ))
	var ops: Array = []
	for i in 7:
		ops.append({"s": bay(i) - SA.x, "w": 1.24, "y": 0.96, "h": 1.30, "rise": 0.95, "n": 18, "shut": true, "deep": 0.46 if i < 6 else 0.14, "fill": "p.day", "fill_d": 0.34 if i < 6 else 0.12, "frame": ["m.beam.cel", 0.05, 0.06, 0.31 if i < 6 else 0.09]})      # (the last has the little garden behind it)
	M.wall(k, "m.limes.cel", n, 0.5, 0.0, SS, ops, {"sillkey": "m.hone.cel"})
	for i in 7:
		var d := 0.0 if i < 6 else 0.22
		for x: float in [-0.31, 0.0, 0.31]:
			k.bx("m.beam.cel", bay(i) + x - 0.013, 0.97, SA.y - 0.33 + d, bay(i) + x + 0.013, 2.22 - 0.95 * pow(x / 0.62, 2.0), SA.y - 0.29 + d, 0.0, "tbn")
		for y: float in [1.30, 1.66]:
			k.bx("m.beam.cel", bay(i) - 0.60 * sqrt(clampf((2.26 - y) / 0.95, 0.0, 1.0)), y - 0.012, SA.y - 0.325 + d, bay(i) + 0.60 * sqrt(clampf((2.26 - y) / 0.95, 0.0, 1.0)), y + 0.012, SA.y - 0.295 + d, 0.0, "ewn")
	M.wall(k, "m.limes.cel", M.Flat.new(Vector2(SA.x, SB.y), Vector2(SB.x, SB.y), Vector2(-16, SQ)), 0.5, 0.0, SS)
	for q: Array in [[n, []], [M.Flat.new(Vector2(SA.x, SB.y), Vector2(SB.x, SB.y), Vector2(-16, SQ)), []]]:
		P.strip(k, "m.dado.sick", q[0], 0.0, 0.90, 0.004, q[1])
		P.strip(k, "m.ochre.cel", q[0], 0.90, 0.925, 0.007, q[1])
	M.vault(k, "m.limes.cel", Vector2(SA.x - INTO, SQ), Vector2(SB.x + INTO, SQ), SW, SS, SR, {"n": 34, "m": 7})
	for i in range(1, 7):      # its ribs stand on the floor, between the beds
		var x := SA.x + SBAY * i
		M.rib(k, "m.brick.cel", Vector3(x, SS, SQ), Vector3.BACK, SW - 0.44, SR - 0.20, 0.34, 0.22, {"feet": SS - 0.30, "n": 34})
		for s: float in [-1.0, 1.0]:
			k.sb("m.hone.cel", x - 0.23, 0.0, SQ + minf(s * 5.40, s * 5.10), x + 0.23, 0.30, SQ + maxf(s * 5.40, s * 5.10), 0.016, "b" + ("n" if s < 0.0 else "s"))
	for i in 7:      # in the crown of every bay a glass, as long as somebody lying down
		var ring: Array = []
		for e: float in [0.0, 0.085]:
			var l := PackedVector2Array()
			for j in 40:
				var t := -1.0 + j / 10.0 if j < 20 else 3.0 - j / 10.0
				l.append(Vector2(bay(i) + (1.22 + e * 1.9) * t, SQ + (-1.0 if j < 20 else 1.0) * (0.36 + e) * (1.0 - t * t)))
			ring.append(l)
		var y := SS + SR - 0.012
		k.band("m.hone.rib", ring[1], ring[0], y - 0.062, false)
		k.flat("p.sky", ring[0], y - 0.016, false)
		for j in 40:
			var a: Vector2 = ring[0][j]
			var b: Vector2 = ring[0][(j + 1) % 40]
			var c: Vector2 = ring[1][j]
			var d: Vector2 = ring[1][(j + 1) % 40]
			var o := Vector3(0, 0, -1.0 if j < 20 else 1.0)
			k.quad("m.hone.rib", Vector3(a.x, y - 0.062, a.y), Vector3(b.x, y - 0.062, b.y), Vector3(b.x, y - 0.014, b.y), Vector3(a.x, y - 0.014, a.y), -o)
			k.quad("m.hone.rib", Vector3(c.x, y - 0.062, c.y), Vector3(d.x, y - 0.062, d.y), Vector3(d.x, y + 0.02, d.y), Vector3(c.x, y + 0.02, c.y), o)
		for x: float in [-0.62, 0.0, 0.62]:
			var hw := 0.36 * (1.0 - pow(x / 1.22, 2.0))
			k.bx("m.brass", bay(i) + x - 0.008, y - 0.050, SQ - hw, bay(i) + x + 0.008, y - 0.020, SQ + hw, 0.0, "tns")
	# the wall that is warm
	_warm(k)
	M.tympanum(k, "m.straw.cel", Vector2(SB.x, SQ), Vector2(0, 1), Vector2(-16, SQ), SW, SS, SR, 0.0, [DOOR.merged({"s": 14.0 - SA.y})], {"t": 0.40, "solid": false})
	# the water goes on behind the beds of the south side, in a ledge
	k.sb("m.tile.pale", SA.x, 0.0, SB.y - 0.34, SB.x, 0.56, SB.y, 0.0, "bsew")
	k.bx("m.hone.cel", SA.x, 0.56, SB.y - 0.37, SB.x, 0.61, SB.y, 0.012, "bsew")
	k.quad("m.hone.cel", Vector3(SA.x, 0.56, SB.y - 0.37), Vector3(SB.x, 0.56, SB.y - 0.37), Vector3(SB.x, 0.56, SB.y - 0.33), Vector3(SA.x, 0.56, SB.y - 0.33), Vector3.DOWN)
	# twelve beds
	for i in 6:
		for s: float in [-1.0, 1.0]:
			var f := k.at(Vector3(bay(i), 0, SA.y + 0.14), 0.0) if s < 0.0 else k.at(Vector3(bay(i), 0, SB.y - 0.42), PI)
			_bed(k, z.get("mats"), f, i, s)
	_healers(k)
	_overhead(k)
	_ends(k, z.get("mats"))
	_sick_lamps(k)
	# herbs, on five lines, where the warmth goes up
	for j in 5:
		var x := SA.x + SBAY + 1.99 * j - 0.02
		var y := 3.05 + 0.18 * (j % 2)
		var hw := 5.4 * sqrt(1.0 - (y - SS) / SR) - 0.10
		k.tube("m.rope", PackedVector3Array([Vector3(x, y, SQ - hw), Vector3(x, y - 0.10, SQ), Vector3(x, y, SQ + hw)]), 0.005, 4)
		for i in 9:
			var h := absi(hash([j, i, "herb"]))
			var q := lerpf(-hw * 0.72, hw * 0.72, (i + 0.5 + 0.5 * (float(h % 97) / 97.0 - 0.5)) / 9.0)
			k.put(_herb(k, h % 4), k.at(Vector3(x, y - 0.10 * (1.0 - absf(q) / hw) - 0.015, SQ + q), float(h % 628) * 0.01))


const WX := 1.75      # half the breadth of the warm wall's breast
static func _warm(k: Kit) -> void:
	M.tympanum(k, "m.straw.cel", Vector2(SA.x, SQ), Vector2(0, 1), Vector2(-16, SQ), SW, SS, SR, 0.0)
	# a breast of tiles as wide as three people, that leans back as it goes up; a seat round its foot
	var lv: Array = []
	for j in 15:
		var t := j / 14.0
		var y := 0.42 + (sag(SQ) - 0.42) * t
		var hw := WX * (1.0 - 0.52 * pow(t, 1.35))
		var d := 0.92 * pow(1.0 - t, 1.25) + 0.16
		lv.append([y, hw, d])
	var face := func(q: Array, u: float) -> Vector3:      # u -1..1 round its front, a flattened curve
		var hw: float = q[1]
		var d: float = q[2]
		return Vector3(SA.x + d * pow(maxf(0.0, 1.0 - pow(absf(u), 3.0)), 0.55), q[0], SQ + hw * u)
	for j in 14:
		var acc0 := 0.0
		for i in 20:
			var a := -1.0 + i / 10.0
			var b := a + 0.1
			a = signf(a) * pow(absf(a), 0.62)
			b = signf(b) * pow(absf(b), 0.62)
			var A: Vector3 = face.call(lv[j], a)
			var B: Vector3 = face.call(lv[j], b)
			var C: Vector3 = face.call(lv[j + 1], b)
			var D: Vector3 = face.call(lv[j + 1], a)
			var nn := func(l: int, u: float) -> Vector3:
				var e := 0.012
				var p: Vector3 = face.call(lv[l], clampf(u - e, -1.0, 1.0))
				var q: Vector3 = face.call(lv[l], clampf(u + e, -1.0, 1.0))
				var up: Vector3 = (face.call(lv[mini(l + 1, 14)], u) as Vector3) - (face.call(lv[maxi(l - 1, 0)], u) as Vector3)
				var o := up.cross(q - p).normalized()
				return o if o.x >= -0.02 else -o
			var l0 := A.distance_to(B)
			var v0 := -float(lv[j][0])
			var v1 := -float(lv[j + 1][0])
			M.q4(k, "m.tile.ochre", [A, B, C, D], [nn.call(j, a), nn.call(j, b), nn.call(j + 1, b), nn.call(j + 1, a)], [Vector2(acc0, v0), Vector2(acc0 + l0, v0), Vector2(acc0 + l0, v1), Vector2(acc0, v1)])
			acc0 += l0
	var hull := PackedVector3Array()
	for q: Array in [lv[0], lv[7]]:
		for u: float in [-1.0, -0.8, 0.0, 0.8, 1.0]:
			hull.append(face.call(q, u))
	k.sol_hull(hull)
	# the seat
	var o := PackedVector2Array([Vector2(SA.x, SQ - WX - 0.62), Vector2(SA.x + 1.05, SQ - WX - 0.62), Vector2(SA.x + 1.62, SQ - WX + 0.10), Vector2(SA.x + 1.62, SQ + WX - 0.10), Vector2(SA.x + 1.05, SQ + WX + 0.62), Vector2(SA.x, SQ + WX + 0.62)])
	var i_ := PackedVector2Array([Vector2(SA.x, SQ - WX - 0.58), Vector2(SA.x + 1.03, SQ - WX - 0.58), Vector2(SA.x + 1.58, SQ - WX + 0.11), Vector2(SA.x + 1.58, SQ + WX - 0.11), Vector2(SA.x + 1.03, SQ + WX + 0.58), Vector2(SA.x, SQ + WX + 0.58)])
	k.prism("m.tile.pale", i_, 0.0, 0.40, {"top": false})
	k.prism("m.hone.cel", o, 0.40, 0.45, {"top": true, "bot": true})
	k.sol_hull(PackedVector3Array(Array(o).map(func(v: Vector2) -> Vector3: return Vector3(v.x, 0, v.y)) + Array(o).map(func(v: Vector2) -> Vector3: return Vector3(v.x, 0.45, v.y))))
	# a niche in the breast with a kettle, and a hatch of bronze behind which one hears it
	k.push(k.at(Vector3(SA.x + 1.035, 0.92, SQ), PI * 0.5))
	P.wheel(k, 0.17, {"key": "m.brz", "d": 0.03, "rim": 0.03, "glass": false, "lobes": true})
	k.lathe_z("m.lack", Vector3(0, 0, -0.03), 0.165, 0.01, 24)
	k.pop()
	k.put(_kettle(k), k.at(Vector3(SA.x + 1.36, 0.45, SQ + 0.86), 2.2))
	for j in 3:
		k.put(KIT._ware(k, "tea"), k.at(Vector3(SA.x + 1.34 + 0.05 * j, 0.45, SQ + 0.56 - 0.12 * j), j))
	k.push(k.at(Vector3(SA.x + 1.21, 0.45, SQ + 0.68)))      # behind them a flame that does not go out: from it the lamps of this room are lit, with a spill out of the cup
	k.lathe("m.terra", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.036, 0.0), Vector2(0.066, 0.028), Vector2(0.071, 0.038), Vector2(0.071, 0.038), Vector2(0.065, 0.038), Vector2(0.034, 0.016), Vector2(0.0, 0.013)]), 18)
	k.lathe("m.days", PackedVector2Array([Vector2(0.060, 0.030), Vector2(0.0, 0.031)]), 16)
	k.put(P.flame(k, 0.017, 0.062), Transform3D(Basis.IDENTITY, Vector3(0, 0.034, 0)))
	k.push(k.at(Vector3(-0.005, 0.0, -0.215)))
	k.lathe("m.pot", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.030, 0.0), Vector2(0.036, 0.040), Vector2(0.033, 0.085), Vector2(0.033, 0.085), Vector2(0.027, 0.085), Vector2(0.029, 0.040), Vector2(0.0, 0.012)]), 14)
	for j in 6:
		var a := 1.05 * j + 0.4
		k.tube("m.leafn.cel", PackedVector3Array([Vector3(-0.014 * cos(a), 0.014, -0.014 * sin(a)), Vector3(0.036 * cos(a), 0.165 + 0.012 * (j % 3), 0.036 * sin(a))]), 0.0022, 4, true)
	k.pop()
	k.pop()
	k.bx("c.wool", SA.x + 0.55, 0.45, SQ - WX - 0.50, SA.x + 0.98, 0.52, SQ - WX - 0.12, 0.024)
	k.bx("c.grey", SA.x + 0.57, 0.52, SQ - WX - 0.49, SA.x + 0.96, 0.58, SQ - WX - 0.13, 0.022)


## THE TWO ENDS. In the east a tree of glazed clay, that spreads under the whole of the vault: ninety-nine leaves, and one on its trunk that everybody touches. (The press beside
## it has ninety-nine drawers.) By the door, crutches: two to a peg, and one that has lost the other (it is in the Neck). In the west, sheets that the warm wall dries
static func _ends(k: Kit, m: RefCounted) -> void:
	for q: Array in [[SA.x, [Vector2(SQ - WX + 0.06 - SA.y, SQ + WX - 0.06 - SA.y)]], [SB.x, [Vector2(2.85, 3.95)]]]:
		var r := M.Flat.new(Vector2(q[0], SA.y), Vector2(q[0], SB.y), Vector2(-16, SQ))
		P.strip(k, "m.dado.sick", r, 0.0, 0.90, 0.004, q[1])
		P.strip(k, "m.ochre.cel", r, 0.90, 0.925, 0.007, q[1])
	_tree(k)
	k.push(k.at(Vector3(SB.x, 0, 12.15), -PI * 0.5))      # (x along the wall to the south, z into the room)
	k.bx("m.timb", -1.0, 1.55, 0.0, 1.0, 1.66, 0.026, 0.006, "n")
	k.sol_box(-0.95, 0.30, 0.0, 0.95, 1.70, 0.12)
	for i in 5:
		var x := -0.80 + 0.40 * i
		k.tube("m.leafn.cel", PackedVector3Array([Vector3(x, 1.600, 0.02), Vector3(x, 1.612, 0.125)]), 0.011, 7, true)
		for j in (1 if i == 4 else 2):
			k.put(_crutch(k, [0, 1, 0, 2, 1][i]), k.at(Vector3(x, 1.614 + 0.002 * j, 0.052 + 0.042 * j)) * Transform3D(Basis(Vector3.BACK, [0.05, -0.04, 0.02, -0.06, 0.035][i] * (1.0 - 2.1 * j)), Vector3.ZERO))
	k.pop()
	for e: float in [-1.0, 1.0]:
		var c := Vector3(SA.x + 0.50, 2.90, SQ + e * 3.32)
		k.put(_rack(k, m, int(e > 0.0)), k.at(c, PI * 0.5 * e))
		for x: float in [-0.95, 0.95]:
			var y := sag(c.z + x)
			k.tube("m.rope", PackedVector3Array([c + Vector3(0, 0.26, x), Vector3(c.x, y - 0.02, c.z + x)]), 0.005, 4)
			k.ball("m.iron", Vector3(c.x, y - 0.03, c.z + x), 0.028, 8)
		var g := Vector3(SA.x + 0.055, 1.28, SQ + e * 2.24)      # the rope that lets it down, and where it is made fast
		k.tube("m.rope", PackedVector3Array([Vector3(c.x, sag(c.z - e * 0.95) - 0.04, c.z - e * 0.95), Vector3(SA.x + 0.06, sag(g.z) - 0.10, g.z), g]), 0.005, 4)
		k.bx("m.leafn.cel", SA.x, g.y - 0.05, g.z - 0.012, SA.x + 0.05, g.y + 0.05, g.z + 0.012, 0.004, "w")
		k.tube("m.leafn.cel", PackedVector3Array([g + Vector3(0, -0.085, 0), g + Vector3(0.008, 0, 0), g + Vector3(0, 0.085, 0)]), 0.011, 7, true)
		k.tube("m.rope", Kit.bend(PackedVector3Array([g + Vector3(0.012, 0.03, 0), g + Vector3(0.022, -0.16, -0.05), g + Vector3(0.022, -0.34, 0.0), g + Vector3(0.022, -0.16, 0.05), g + Vector3(0.012, 0.03, 0.006)]), 0.05, 4), 0.006, 4)


## a crutch (part): the under side of its head is the origin, and it hangs from there
static func _crutch(k: Kit, how: int) -> String:
	var nm := "cel_crutch_%d" % how
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 45.0)
	var l: float = [1.27, 1.16, 0.94][how]
	var key: String = ["m.leafn.cel", "m.leaf.cel", "m.leafn.cel"][how]
	for s: float in [-1.0, 1.0]:
		p.tube(key, PackedVector3Array([Vector3(s * 0.080, 0.010, 0), Vector3(s * 0.074, -0.22 * l, 0), Vector3(s * 0.052, -0.52 * l, 0), Vector3(s * 0.013, -0.80 * l, 0)]), 0.0100, 6)
	p.tube(key, PackedVector3Array([Vector3(0, -0.76 * l, 0), Vector3(0, -l + 0.03, 0)]), 0.0150, 8, true)
	p.tube(key, PackedVector3Array([Vector3(-0.066, -0.40 * l, 0), Vector3(0.066, -0.40 * l, 0)]), 0.0125, 7, true)
	p.tube("m.rope", PackedVector3Array([Vector3(0, -0.775 * l, 0), Vector3(0, -0.815 * l, 0)]), 0.0185, 8)
	p.tube(key, PackedVector3Array([Vector3(-0.104, 0.016, 0), Vector3(0.104, 0.016, 0)]), 0.0145, 8, true)
	p.tube(["c.grey", "c.maro", "c.wool"][how], PackedVector3Array([Vector3(-0.092, 0.018, 0), Vector3(-0.030, 0.021, 0), Vector3(0.030, 0.021, 0), Vector3(0.092, 0.018, 0)]), 0.0200, 9, true)
	p.tube("m.leafd.cel", PackedVector3Array([Vector3(0, -l + 0.055, 0), Vector3(0, -l, 0)]), 0.0190, 8, true)
	return nm


## sheets over two poles (part), let down on two ropes and pulled up again: the poles lie along x, their middle is the origin
static func _rack(k: Kit, m: RefCounted, how: int) -> String:
	var nm := "cel_rack_%d" % how
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	for e: float in [-1.0, 1.0]:
		p.tube("m.leafn.cel", PackedVector3Array([Vector3(-1.12, 0, e * 0.18), Vector3(1.12, 0, e * 0.18)]), 0.016, 7, true)
	for x: float in [-0.95, 0.95]:
		p.bx("m.leafn.cel", x - 0.014, -0.028, -0.215, x + 0.014, 0.028, 0.215, 0.004)
		p.tube("m.rope", PackedVector3Array([Vector3(x, 0.028, -0.17), Vector3(x, 0.27, 0), Vector3(x, 0.028, 0.17)]), 0.005, 4)
	for q: Array in ([[-1.0, -0.42, 0.44, 0.98, 0.70, 0], [-1.0, 0.50, 0.36, 0.84, 0.76, 1], [1.0, -0.10, 0.47, 1.05, 0.62, 0]] if how == 0 else [[1.0, 0.40, 0.46, 1.02, 0.66, 0], [1.0, -0.56, 0.32, 0.72, 0.60, 1], [-1.0, 0.16, 0.45, 0.94, 0.80, 0]]):
		var e: float = q[0]
		for side: float in [-1.0, 1.0]:      # what hangs before the pole, and what hangs behind it
			var l: float = q[3] if side == e else q[4]
			var mk := LsMats.variant(m, "h.white", "h.sheet.cel%d" % roundi(l * 100.0), {"size": Vector2(float(q[2]) * 2.0, l), "sway": 0.010, "back": 0.55, "tint": Vector3(0.84, 0.81, 0.73) if q[5] == 0 else Vector3(0.62, 0.66, 0.56)})
			var rows: Array = []
			for j in 10:
				var v := j / 9.0
				var row := PackedVector3Array()
				for i in 15:
					var u := i / 7.0 - 1.0
					var a := minf(v * 9.0, 1.0) * PI * 0.5
					var f := (0.020 * sin(u * 5.2 + l * 9.0) + 0.010 * sin(u * 11.0 + e * 2.0)) * v
					row.append(Vector3(float(q[1]) + u * float(q[2]) * (1.0 - 0.03 * v), 0.020 * cos(a) - l * maxf(0.0, v - 0.111) / 0.889, e * 0.18 + side * (0.020 * sin(a) + 0.012 * v) + f))
				rows.append(row)
			P.cloth(p, mk, rows)
	return nm


## a leaf (part): it grows along y from a stalk at the origin, and is folded a little along its rib
static func _leaf_glazed(k: Kit, key: String) -> String:
	var nm := "cel_tree_" + key
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var n := 7
	var at := func(t: float, s: float) -> Vector3: return Vector3(s * 0.070 * 4.0 * t * (1.0 - t) * (1.10 - 0.20 * t), 0.045 + 0.265 * t, 0.007 + 0.024 * sin(PI * t) * (1.0 - absf(s)))
	for s: float in [-1.0, 1.0]:
		for j in n:
			var a: Vector3 = at.call(float(j) / n, 0.0)
			var b: Vector3 = at.call(float(j) / n, s)
			var c: Vector3 = at.call(float(j + 1) / n, s)
			var d: Vector3 = at.call(float(j + 1) / n, 0.0)
			var o := (c - a).cross(d - b).normalized()
			p.quad(key, a, b, c, d, o if o.z > 0.0 else -o)
	p.tube("m.tadel.cel", PackedVector3Array([Vector3(0, -0.02, 0.006), Vector3(0, 0.055, 0.012)]), 0.0065, 5)
	return nm


const BOUGHS := [      # of one side, from the trunk: where it leaves it, what it bends toward, where it ends; and how many leaves it has
	[Vector2(0, 2.02), Vector2(1.60, 2.84), Vector2(4.42, 2.90), 15], [Vector2(0, 2.28), Vector2(1.40, 3.24), Vector2(3.78, 3.30), 14],
	[Vector2(0, 2.52), Vector2(0.95, 3.56), Vector2(2.74, 3.72), 11], [Vector2(0, 2.76), Vector2(0.42, 3.78), Vector2(1.42, 4.10), 7]]
static func _tree(k: Kit) -> void:
	k.push(k.at(Vector3(SB.x - 0.002, 0, SQ), -PI * 0.5))      # (x along the wall to the south, z into the room)
	k.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.42)), Vector3.ZERO))
	k.tube("m.tadel.cel", PackedVector3Array([Vector3(0, -0.02, 0), Vector3(0.02, 0.30, 0), Vector3(0.035, 0.80, 0), Vector3(-0.01, 1.35, 0), Vector3(0.012, 1.90, 0), Vector3(0, 2.50, 0), Vector3(0.0, 2.95, 0), Vector3(0.0, 4.02, 0)]),
		PackedFloat32Array([0.250, 0.185, 0.150, 0.134, 0.126, 0.090, 0.055, 0.012]), 16)
	for q: Array in [[-1.0, 0.44, 0.92, 0.085], [-1.0, 0.26, 0.46, 0.060], [1.0, 0.50, 1.04, 0.090], [1.0, 0.30, 0.56, 0.062], [1.0, 0.18, 0.30, 0.050]]:      # its roots
		var pts := PackedVector3Array()
		var rr := PackedFloat32Array()
		for j in 8:
			var t := j / 7.0
			pts.append(Vector3(float(q[0]) * (0.06 + float(q[2]) * pow(t, 1.15)), float(q[1]) * pow(1.0 - t, 1.9), 0))
			rr.append(lerpf(q[3], 0.016, t))
		k.tube("m.tadel.cel", pts, rr, 9)
	k.pop()
	var all := 0
	var stuff := ["m.leaf1.cel", "m.glaze.cel", "m.leaf1.cel", "m.leaf2.cel", "m.glaze.cel", "m.leaf1.cel", "m.leaf4.cel", "m.leaf2.cel", "m.glaze.cel", "m.leaf3.cel"]
	var hang := func(p: Vector2, way: float, s: float) -> void:
		var h := absi(hash([roundi(p.x * 100.0), roundi(p.y * 100.0), "leaf"]))
		k.put(_leaf_glazed(k, stuff[(h / 3 + h % 7) % 10]), k.at(Vector3(p.x, p.y, 0.008)) * Transform3D(Basis(Vector3.BACK, way) * Basis.from_scale(Vector3(s, s, 1.0)), Vector3.ZERO))
	for e: float in [-1.0, 1.0]:
		for i in BOUGHS.size():
			var b: Array = BOUGHS[i]
			var of := func(t: float) -> Vector2:
				var v: Vector2 = (b[0] as Vector2) * (1.0 - t) * (1.0 - t) + (b[1] as Vector2) * 2.0 * t * (1.0 - t) + (b[2] as Vector2) * t * t
				return Vector2(v.x * e, v.y + 0.018 * sin(t * 11.0 + i + e))
			var pts := PackedVector3Array()
			var rr := PackedFloat32Array()
			var along := PackedFloat32Array([0.0])
			for j in 25:
				var v: Vector2 = of.call(j / 24.0)
				if j > 0:
					along.append(along[j - 1] + v.distance_to(of.call((j - 1) / 24.0)))
				pts.append(Vector3(v.x, v.y, 0))
				rr.append(lerpf([0.062, 0.056, 0.048, 0.038][i], 0.009, pow(j / 24.0, 0.8)))
			k.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.55)), Vector3.ZERO))
			k.tube("m.tadel.cel", pts, rr, 8)
			k.pop()
			var n: int = b[3]
			var full := along[24]
			var from: float = [0.95, 0.80, 0.72, 0.62][i]
			for l in n:
				var want := lerpf(full, from, float(l) / (n - 1)) - (0.0 if l > 0 else 0.0)
				var t := 1.0
				for j in 24:
					if along[j + 1] >= want:
						t = (j + (want - along[j]) / (along[j + 1] - along[j])) / 24.0
						break
				var v: Vector2 = of.call(t)
				var g: Vector2 = (of.call(minf(1.0, t + 0.01)) as Vector2) - (of.call(maxf(0.0, t - 0.01)) as Vector2)
				var turn := 0.0 if l == 0 else (0.92 if l % 2 == 0 else -0.92) + 0.16 * sin(l * 2.3 + i)
				hang.call(v, g.angle() - PI * 0.5 + turn, [1.36, 1.30, 1.24, 1.16][i] + 0.10 * sin(l * 1.9 + i * 0.7))
				all += 1
	for q: Array in [[4.00, 0.0], [3.72, 0.75], [3.60, -0.75], [3.36, 0.85], [3.24, -0.85]]:
		hang.call(Vector2(0.0, q[0]), q[1], 1.10)
		all += 1
	assert(all == 99)
	# the hundredth: of bare clay, as high as a hand
	k.tube("m.tadel.cel", PackedVector3Array([Vector3(-0.09, 1.24, 0.030), Vector3(-0.17, 1.30, 0.020), Vector3(-0.23, 1.38, 0.014)]), PackedFloat32Array([0.020, 0.013, 0.008]), 7)
	k.put(_leaf_glazed(k, "m.leaf0.cel"), k.at(Vector3(-0.225, 1.37, 0.010)) * Transform3D(Basis(Vector3.BACK, 0.42), Vector3.ZERO))
	k.pop()


## one bed of the twelve: its head to the wall, a stool by it, a cloth that can be drawn. f: the middle of its head
const FREE := 3                        # of the six by the windows: whoever likes may lie down on it
static func _bed(k: Kit, m: RefCounted, f: Transform3D, i: int, s: float) -> void:
	var h := absi(hash([i, int(s), "bed"]))
	k.push(f)
	var who := s > 0.0 and i == 4      # (the one with the beard)
	k.put(_cot(k, "left" if who or h % 5 == 0 and not (s < 0.0 and i == FREE) else "made", ["c.wool", "c.wool", "c.maro", "c.grey"][h % 4]), Transform3D.IDENTITY)
	k.sol_box(-0.42, 0.0, 0.0, 0.42, 0.44, 1.96)
	# the rod, and on it the cloth, more or less drawn
	var e := 1.0 if (i + int(s > 0.0)) % 2 == 0 else -1.0
	k.tube("m.brass", PackedVector3Array([Vector3(e * 0.86, 2.02, -0.12 if s < 0.0 else -0.40), Vector3(e * 0.86, 2.02, 1.72)]), 0.009, 6, true)
	k.tube("m.brass", PackedVector3Array([Vector3(e * 0.86, 2.02, 1.70), Vector3(e * 0.86, sag(SA.y + 1.84) + 0.02, 1.70)]), 0.006, 5)
	var l: float = [0.95, 0.62, 1.40, 0.50, 1.15][h / 7 % 5]
	k.put(_drape(k, m, l), k.at(Vector3(e * 0.86, 2.02, 0.06), PI * 0.5))
	# a stool for whoever sits up, and what is on it
	k.put(P.stool(k, "m.pale"), k.at(Vector3(-e * 0.78, 0, 0.42)))
	k.sol_cyl(Vector3(-e * 0.78, 0, 0.42), 0.18, 0.45)
	match h % 4:
		0:
			k.put(KIT._ware(k, "tea"), k.at(Vector3(-e * 0.82, 0.453, 0.40), h))
			k.put(TAB._steam(k, 0.14, 0.30, "m.steam.cel"), k.at(Vector3(-e * 0.82, 0.52, 0.40)))
		1: k.put(KIT._ware(k, "bowl"), k.at(Vector3(-e * 0.78, 0.453, 0.42), h))
		2: k.put(P.pecha(k, 0.11, 0.05, "c.maro", 0.30), k.at(Vector3(-e * 0.78, 0.453, 0.42), h))
		3: k.put(KIT._ware(k, "honey"), k.at(Vector3(-e * 0.80, 0.453, 0.44), h))
	if who:      # a bowl, a razor, a mirror with its face to the wall
		k.push(k.at(Vector3(0.24, 0.61, -0.235)))
		k.lathe("m.brass.cop", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.050, 0.0), Vector2(0.052, 0.008), Vector2(0.105, 0.050), Vector2(0.112, 0.056), Vector2(0.104, 0.056), Vector2(0.050, 0.016), Vector2(0.0, 0.014)]), 24)
		k.flat("water.b", P._disc(0.092, 20), 0.046)
		k.pop()
		k.push(k.at(Vector3(0.02, 0.6125, -0.20), 0.35))
		k.bx("m.brass", -0.115, 0.0, -0.008, -0.005, 0.010, 0.008, 0.003)
		k.bx("m.iron", -0.006, 0.002, -0.004, 0.092, 0.006, 0.016, 0.0)
		k.pop()
		k.bx("c.linen", -0.26, 0.61, -0.33, -0.06, 0.640, -0.12, 0.010)
		k.push(k.at(Vector3(0.02, 1.36, -0.418)))
		k.lathe_z("m.brass", Vector3(0, 0, 0.0), 0.125, 0.012, 28)
		k.lathe_z("m.brass", Vector3(0, 0, 0.012), 0.022, 0.012, 14)
		k.tube("m.rope", PackedVector3Array([Vector3(-0.05, 0.115, 0.006), Vector3(0.0, 0.225, 0.012), Vector3(0.05, 0.115, 0.006)]), 0.0028, 4)
		k.ball("m.iron", Vector3(0, 0.228, 0.004), 0.009, 7)
		k.pop()
		# and what the ceiling is painted with: three pots, and a brush as long as a fishing rod
		for j in 3:
			k.push(k.at(Vector3(-e * (0.62 + 0.16 * j), 0.0, 0.86 + 0.05 * (j % 2))))
			k.lathe("m.pot", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.036, 0.0), Vector2(0.056, 0.030), Vector2(0.050, 0.058), Vector2(0.044, 0.058), Vector2(0.046, 0.030), Vector2(0.0, 0.014)]), 14)
			k.flat(["m.ochre.cel", "m.leafy.cel", "m.dado.cel"][j], P._disc(0.046, 14), 0.036)
			k.pop()
		var a := Vector3(-e * 0.54, 0.02, 1.30)
		var b := Vector3(-e * 0.62, 2.05, -0.37)
		k.tube("m.reed", PackedVector3Array([a, a.lerp(b, 0.5) + Vector3(0, -0.015, 0), b]), PackedFloat32Array([0.010, 0.008, 0.006]), 6, true)
		k.tube("m.brass", PackedVector3Array([b, b.lerp(a, -0.012)]), 0.0085, 7)
		k.tube("m.hair.cel", PackedVector3Array([b.lerp(a, -0.012), b.lerp(a, -0.024), b.lerp(a, -0.036)]), PackedFloat32Array([0.008, 0.011, 0.002]), 7, true)
	if h % 3 > 0 and not who:
		k.put(TAB._sandal(k), k.at(Vector3(-e * 0.60, 0.0, 1.25), PI * 0.5 * e + 0.1))
	k.pop()


## THE INFIRMARY'S LAMPS. Over the trough and over the long seat hangs a bowl of oiled paper with the flame inside it, higher than anybody's eyes who lies down: what it lights
## is the vault, and what is painted there. It is let down by a cord that runs through rings beside a rib. Three more stand on the floor, and are carried to whoever needs one
const UPLAMPS := [[3, 4], [5, 6]]      # over the middle of which bay, and beside which rib its cord comes down
static var CARRIED := [Vector3(-29.36, 0.0, 19.02), Vector3(-13.29, 0.0, 20.62), Vector3(-5.96, 0.0, 16.92)]      # by the warm wall; by bed eleven; by the healers' table
static func _sick_lamps(k: Kit) -> void:
	var p := k.part("cel_uplamp", 0.0)      # (hung from its origin: 2.0 m to its rim)
	var y := -2.0
	var pr := PackedVector2Array()
	for j in 10:
		var a := PI * 0.5 * j / 9.0
		pr.append(Vector2(0.355 * sin(a), y - 0.150 * cos(a)))
	p.lathe("p.oil.cel", pr, 28)
	p.lathe("m.brassl", PackedVector2Array([Vector2(0.349, y - 0.012), Vector2(0.366, y - 0.012), Vector2(0.366, y + 0.010), Vector2(0.349, y + 0.010), Vector2(0.349, y - 0.012)]), 28)
	p.lathe("m.brassl", PackedVector2Array([Vector2(0.0, y - 0.212), Vector2(0.015, y - 0.198), Vector2(0.007, y - 0.176), Vector2(0.040, y - 0.155), Vector2(0.052, y - 0.146)]), 12)
	for j in 3:
		var a := TAU * j / 3.0 + 0.3
		p.tube("m.brassl", PackedVector3Array([Vector3(cos(a) * 0.358, y + 0.004, sin(a) * 0.358), Vector3(cos(a) * 0.016, y + 0.66, sin(a) * 0.016)]), 0.0032, 4)
	p.lathe("m.brassl", PackedVector2Array([Vector2(0.0, y + 0.645), Vector2(0.024, y + 0.655), Vector2(0.020, y + 0.675), Vector2(0.0, y + 0.690)]), 10)
	p.tube("m.rope", PackedVector3Array([Vector3(0, y + 0.68, 0), Vector3(0, 0.0, 0)]), 0.0055, 5)
	p.lathe_z("m.brassl", Vector3(0.0, 0.012, -0.010), 0.034, 0.020, 14)      # (the wheel it runs over)
	for q: Array in UPLAMPS:
		var c := Vector3(bay(q[0]), SS + SR - 0.062, SQ)
		k.put("cel_uplamp", k.at(c))
		var x := SA.x + SBAY * float(q[1]) - 0.205
		var pts := PackedVector3Array([c + Vector3(0.0, 0.040, 0.0)])
		for o: float in [0.55, 1.9, 3.2, 4.3, 5.06]:
			pts.append(Vector3(x, sag(SQ + o) - 0.115, SQ + o))
		pts.append(Vector3(x, 1.95, SQ + 5.27))
		pts.append(Vector3(x, 1.27, SQ + 5.28))
		k.tube("m.rope", pts, 0.0055, 5)
		for j in range(1, 7):      # its rings, let into the rib
			k.tube("m.brass", PackedVector3Array([pts[j] + Vector3(0.040, 0, 0), pts[j] + Vector3(-0.012, 0, 0)]), 0.0095, 6, true)
		k.bx("m.brass", x - 0.010, 1.255, SQ + 5.20, x + 0.012, 1.275, SQ + 5.36, 0.004)      # its cleat, and what is over, in a coil
		k.bx("m.brass", x + 0.010, 1.245, SQ + 5.26, x + 0.040, 1.285, SQ + 5.30, 0.0)
		for j in 3:
			var w := 0.050 - 0.006 * j
			var l := 0.30 - 0.035 * j
			k.tube("m.rope", PackedVector3Array([Vector3(x - 0.012 - 0.006 * j, 1.262, SQ + 5.28 - w * 0.5), Vector3(x - 0.014 - 0.006 * j, 1.262 - l, SQ + 5.28 - w * 0.4), Vector3(x - 0.014 - 0.006 * j, 1.250 - l, SQ + 5.28), Vector3(x - 0.014 - 0.006 * j, 1.262 - l, SQ + 5.28 + w * 0.4), Vector3(x - 0.012 - 0.006 * j, 1.262, SQ + 5.28 + w * 0.5)]), 0.0055, 5)
	for c: Vector3 in CARRIED:
		k.put(P.stand_lamp(k, 1.25, 0.17, "p.oil.cel"), k.at(c, c.x))
		k.sol_cyl(c, 0.24, 1.25)


## what each of them has painted on the vault over the bed: its foot is towards their own feet, so that it is upside down for everybody else
const DREAM := Vector2(3.52, 4.86)      # from the crown of the vault to its foot, and to its head (which is where the pillow is)
static func _overhead(k: Kit) -> void:
	for i in 6:
		for s: float in [-1.0, 1.0]:
			var which := i + (6 if s > 0.0 else 0)
			for j in 7:
				var P4: Array = []
				var N4: Array = []
				var U4: Array = []
				for c: Array in [[-1.0, j], [1.0, j], [1.0, j + 1], [-1.0, j + 1]]:
					var v := float(c[1]) / 7.0
					var o := lerpf(DREAM.x, DREAM.y, v)
					var n := Vector3(0, -1.0, -2.0 * SR * s * o / 29.16).normalized()
					P4.append(Vector3(bay(i) + s * float(c[0]), sag(SQ + s * o), SQ + s * o) + n * 0.005)
					N4.append(n)
					U4.append(Vector2(which + 0.0005 + 0.999 * (0.5 + 0.5 * float(c[0])), v))
				M.q4(k, "m.dream.cel", P4, N4, U4)


## a white cloth on rings (part), hung along +x from its first ring: l of it is drawn
static func _drape(k: Kit, m: RefCounted, l: float) -> String:
	var nm := "cel_curtain_%d" % roundi(l * 100.0)
	if k.has_part(nm):
		return nm
	var mk := LsMats.variant(m, "h.white", "h.drape.cel%d" % roundi(l * 100.0), {"size": Vector2(l * 1.5, 1.74), "sway": 0.012, "back": 0.55, "tint": Vector3(0.80, 0.77, 0.69)})
	var p := k.part(nm, 60.0)
	var n := 5 + roundi(l * 6.0)
	var c := n * 6
	var rows: Array = []
	for j in 8:
		var v := j / 7.0
		var row := PackedVector3Array()
		for i in c + 1:
			var u := float(i) / c
			var a := TAU * (n * u + 0.20 * sin(u * 9.0 + l * 7.0) + 0.13 * v * sin(u * 23.0 + l))
			var w := 0.044 * (0.62 + 0.55 * v) * (0.66 + 0.42 * sin(u * n * 1.7 + l * 5.0))
			row.append(Vector3(-u * l - 0.013 * sin(a * 2.0 + 0.6) * (0.4 + v), -0.035 - 1.74 * v + 0.012 * sin(u * 7.0 + l) * v, w * sin(a) + 0.020 * v * sin(u * 4.0 + l * 3.0)))
		rows.append(row)
	P.cloth(p, mk, rows)
	for j in n:
		p.push(p.at(Vector3(-(j + 0.5) * l / n, 0.0, 0.0)) * Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO))
		p.lathe("m.brass", PackedVector2Array([Vector2(0.013, -0.003), Vector2(0.021, 0.0), Vector2(0.013, 0.003), Vector2(0.013, -0.003)]), 8)
		p.pop()
	return nm


static func _herb(k: Kit, how: int) -> String:
	var nm := "cel_herb_%d" % how
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 40.0)
	var g := RandomNumberGenerator.new()
	g.seed = 5 + how
	for j in 17:
		var a := j * 2.4
		var s := 0.030 + 0.075 * sqrt(float(j) / 17.0)
		var l := g.randf_range(0.30, 0.46)
		p.tube("m.leafy.cel" if how != 2 else "m.reed", PackedVector3Array([Vector3(0, 0.0, 0), Vector3(cos(a) * s * 0.45, -l * 0.45, sin(a) * s * 0.45), Vector3(cos(a) * s * 1.3, -l, sin(a) * s * 1.3)]), PackedFloat32Array([0.0025, 0.0035, 0.002]), 3)
		for i in 5:
			var t := 0.45 + 0.13 * i
			var c := Vector3(cos(a) * s * 1.3 * t, -l * t, sin(a) * s * 1.3 * t)
			if how == 1 or (how == 3 and i > 2):
				var y := p.at(c + Vector3(0.012 * cos(i * 2.0 + j), 0, 0.012 * sin(i * 2.0 + j)), i * 1.3 + j)
				p.push(y)
				var o := 0.013 if how == 1 else 0.016
				for e: float in [-1.0, 1.0]:      # (a small eight-sided bead: what is seen of it is four faces)
					for a4 in 4:
						var u := Vector3(cos(a4 * PI * 0.5), 0, sin(a4 * PI * 0.5)) * o
						var w := Vector3(cos((a4 + 1) * PI * 0.5), 0, sin((a4 + 1) * PI * 0.5)) * o
						p.face("m.herbp.cel" if how == 1 else "m.ochre.cel", PackedVector3Array([u, w, Vector3(0, e * o, 0)]), (u + w + Vector3(0, e * o, 0)).normalized())
				p.pop()
			else:
				var d := Vector3(cos(a + i * 1.7), -0.8, sin(a + i * 1.7)).normalized() * 0.055
				var w := d.cross(Vector3.UP).normalized() * 0.011
				var nn := w.cross(d).normalized()
				for e: float in [1.0, -1.0]:
					p.face("m.leafy.cel" if how != 2 else "m.reed", PackedVector3Array([c, c + d * 0.5 + w, c + d, c + d * 0.5 - w]), nn * e)
	p.lathe("m.rope", PackedVector2Array([Vector2(0.006, 0.02), Vector2(0.013, 0.0), Vector2(0.015, -0.025), Vector2(0.010, -0.045)]), 8)
	return nm


## the seventh bay is the healers': the press with its hundred drawers, the table, the scales, a mortar
static func _healers(k: Kit) -> void:
	var x := bay(6)
	k.push(k.at(Vector3(x - 0.55, 0, SB.y - 0.34), PI))      # the press, against the south wall
	k.sb("m.leafd.cel", -1.10, 0.0, 0.0, 1.10, 2.02, 0.46, 0.012, "bn")
	k.bx("m.rail.cel", -1.16, 2.02, 0.0, 1.16, 2.09, 0.52, 0.014, "bn")
	k.quad("m.rail.cel", Vector3(-1.16, 2.02, 0.46), Vector3(1.16, 2.02, 0.46), Vector3(1.16, 2.02, 0.52), Vector3(-1.16, 2.02, 0.52), Vector3.DOWN)
	for e: float in [-1.0, 1.0]:
		k.quad("m.rail.cel", Vector3(e * 1.09, 2.02, 0.0), Vector3(e * 1.16, 2.02, 0.0), Vector3(e * 1.16, 2.02, 0.46), Vector3(e * 1.09, 2.02, 0.46), Vector3.DOWN)
	k.bx("m.rail.cel", -1.14, 0.0, 0.0, 1.14, 0.10, 0.49, 0.010, "bn")
	for r in 9:
		for c in 11:
			var a := -1.045 + 0.19 * c
			var y := 0.155 + 0.205 * r
			var out := 0.012 + (0.075 if (r * 11 + c) in [38, 71] else 0.0)
			k.bx("m.leaf.cel" if (r * 7 + c * 5) % 9 > 1 else "m.leafn.cel", a + 0.006, y + 0.006, 0.46, a + 0.184, y + 0.199, 0.46 + out, 0.004, "n")
			k.lathe_z("m.brass", Vector3(a + 0.095, y + 0.105, 0.46 + out), 0.011, 0.012, 7)
	k.pop()
	# the table
	k.put(P.table(k, 2.3, 0.80, {"key": "m.timb", "top": "m.hone.cel"}), k.at(Vector3(x - 0.2, 0, 16.4)))
	k.sol_box(x - 1.35, 0.0, 16.0, x + 0.95, 0.76, 16.8)
	k.push(k.at(Vector3(x - 0.2, 0.76, 16.4)))
	k.push(k.at(Vector3(-0.72, 0, 0.02)))      # a mortar of stone
	k.lathe("m.gran", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.085, 0.0), Vector2(0.080, 0.018), Vector2(0.105, 0.060), Vector2(0.125, 0.130), Vector2(0.125, 0.138), Vector2(0.105, 0.138), Vector2(0.085, 0.070), Vector2(0.0, 0.035)]), 22)
	k.tube("m.gran", PackedVector3Array([Vector3(0.02, 0.050, 0.01), Vector3(0.09, 0.20, 0.05), Vector3(0.115, 0.255, 0.065)]), PackedFloat32Array([0.030, 0.018, 0.022]), 10, true)
	k.pop()
	for j in 6:      # jars
		k.push(k.at(Vector3(-0.30 + 0.135 * j, 0, -0.24 + 0.03 * (j % 2))))
		var r := 0.045 + 0.006 * (j % 3)
		var hh := 0.12 + 0.028 * (j * 5 % 3)
		k.lathe(["m.glaze.cel", "m.pot", "m.glaze.cel", "m.glaze.cel", "m.pot", "m.glaze.cel"][j], PackedVector2Array([Vector2(0.0, 0.0), Vector2(r * 0.8, 0.0), Vector2(r, hh * 0.25), Vector2(r, hh * 0.75), Vector2(r * 0.72, hh * 0.92), Vector2(r * 0.76, hh)]), 16)
		k.lathe("m.leafn.cel", PackedVector2Array([Vector2(r * 0.72, hh - 0.004), Vector2(r * 0.70, hh + 0.016), Vector2(0.0, hh + 0.018)]), 12)
		k.pop()
	for j in 4:
		k.put(KIT._ware(k, "vial"), k.at(Vector3(0.42 + 0.07 * j, 0.0, 0.20 - 0.05 * (j % 2)), j))
	k.put(KIT._ware(k, "herbs"), k.at(Vector3(0.10, 0.0, 0.16), 0.4))
	k.push(k.at(Vector3(0.84, 0, -0.10), 0.2))      # the scales
	k.lathe("m.brass", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.075, 0.0), Vector2(0.072, 0.012), Vector2(0.012, 0.024), Vector2(0.007, 0.05), Vector2(0.007, 0.34), Vector2(0.012, 0.352), Vector2(0.0, 0.366)]), 16)
	k.bx("m.brass", -0.17, 0.318, -0.004, 0.17, 0.328, 0.004, 0.0)
	for s: float in [-1.0, 1.0]:
		for a in 3:
			k.tube("m.brass", PackedVector3Array([Vector3(s * 0.165, 0.320, 0), Vector3(s * 0.165 + 0.052 * cos(a * 2.094), 0.125 + 0.008 * s, 0.052 * sin(a * 2.094))]), 0.0012, 3)
		k.push(k.at(Vector3(s * 0.165, 0.112 + 0.008 * s, 0)))
		k.lathe("m.brass", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.035, 0.003), Vector2(0.056, 0.014), Vector2(0.054, 0.015), Vector2(0.034, 0.006), Vector2(0.0, 0.003)]), 16)
		k.pop()
	k.pop()
	k.pop()
	for q: Array in [[x - 0.75, 17.35, 0.3], [x + 0.35, 17.35, -0.2]]:
		k.put(P.stool(k, "m.timb"), k.at(Vector3(q[0], 0, q[1]), q[2]))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.18, 0.45)
	# down the middle of the room: a trough of water one can wash one's hands in, and a long seat
	k.sb("m.hone.cel", bay(3) - 0.95, 0.0, SQ - 0.30, bay(3) + 0.95, 0.70, SQ + 0.30, 0.02, "bt")
	k.band("m.hone.cel", box2(bay(3) - 0.95, SQ - 0.30, bay(3) + 0.95, SQ + 0.30), box2(bay(3) - 0.85, SQ - 0.20, bay(3) + 0.85, SQ + 0.20), 0.70)
	for q: Array in [[bay(3) - 0.85, SQ - 0.20, bay(3) + 0.85, SQ - 0.20, Vector3.BACK], [bay(3) - 0.85, SQ + 0.20, bay(3) + 0.85, SQ + 0.20, Vector3.FORWARD], [bay(3) - 0.85, SQ - 0.20, bay(3) - 0.85, SQ + 0.20, Vector3.RIGHT], [bay(3) + 0.85, SQ - 0.20, bay(3) + 0.85, SQ + 0.20, Vector3.LEFT]]:
		k.quad("m.tile.sea", Vector3(q[0], 0.50, q[1]), Vector3(q[2], 0.50, q[3]), Vector3(q[2], 0.70, q[3]), Vector3(q[0], 0.70, q[1]), q[4])
	k.flat("m.tile.sea", box2(bay(3) - 0.85, SQ - 0.20, bay(3) + 0.85, SQ + 0.20), 0.50)
	k.flat("water.b", box2(bay(3) - 0.85, SQ - 0.20, bay(3) + 0.85, SQ + 0.20), 0.645)
	k.put(KIT._towel(k), k.at(Vector3(bay(3) + 0.70, 0.725, SQ + 0.30)) * Transform3D(Basis.from_scale(Vector3(1, 0.7, 1)), Vector3.ZERO))
	for i in [1, 5]:
		k.put(P.bench(k, 2.2, "m.timb", 0.40), k.at(Vector3(bay(i), 0, SQ)))
		k.sol_box(bay(i) - 1.1, 0.0, SQ - 0.20, bay(i) + 1.1, 0.455, SQ + 0.20)


# ------------------------------------------------------------------ the baths
const BA := Vector2(1.4, 10.6)
const BB := Vector2(29.0, 21.4)
const BQ := 16.0
const BS := 1.30
const BR := 4.30
const PC := 15.4                       # the pool: the vault's own line, laid down on the floor, and once more the other way
const PL := 5.9
const PH := 2.75
const LEVELS := [0.0, -0.28, -0.56, -0.86]
const COLD := Vector2(25.0, 13.55)
const GUT := Vector2(14.10, 14.28)     # where the hot water crosses the floor
const OUT := Vector2(15.92, 16.08)     # ... and where the pool lets it go


static func arch(q: float) -> float:      # how high this vault is
	return BS + BR * (1.0 - pow((q - BQ) / 5.4, 2.0))


static func shore(j: float, t: float) -> Vector2:      # its edge at t -1..1 (how far along), and half its breadth there; j: the steps, -1 the kerb's outer edge
	return Vector2(PC + (PL - 0.92 * j) * t if j >= 0.0 else PC + (PL + 0.40) * t, (PH - 0.44 * j if j >= 0.0 else PH + 0.30) * (1.0 - t * t))


## THE NET. Two families of ribs cross in the baths' vault, and in every mesh there is an eye of glass. Along its own line, from one foot to the other, the vault is u -1..1
const NETP := 4.6                      # from a rib to the next of its family: six to the room
const NETC := 2.0 * BR / (5.4 * 5.4)


static func _along_line(o: float) -> float:      # how long the vault's line is, from its crown to o beside it
	return 0.5 * (o * sqrt(1.0 + NETC * NETC * o * o) + asinh(NETC * o) / NETC)


static func on_vault(x: float, u: float, d := 0.0) -> Array:      # a place on it, d out of it; and which way it looks
	var want := minf(absf(u), 1.0) * _along_line(5.4)
	var lo := 0.0
	var hi := 5.4
	for j in 24:
		var mid := (lo + hi) * 0.5
		if _along_line(mid) < want:
			lo = mid
		else:
			hi = mid
	var o := hi * signf(u)
	var n := Vector3(0, -1.0, -NETC * o).normalized()
	return [Vector3(x, arch(BQ + o), BQ + o) + n * d, n]


static func eyes() -> Array:      # (x, u) of every eye, the crown's first
	var out: Array = []
	for i in 6:
		out.append(Vector2(BA.x + NETP * (i + 0.5), 0.0))
	for s: float in [-1.0, 1.0]:
		for i in 6:
			out.append(Vector2(BA.x + NETP * (i + 0.5), s * 0.5))
	for s: float in [-1.0, 1.0]:
		for i in 5:
			out.append(Vector2(BA.x + NETP * (i + 1), s * 0.25))
	return out


## an eye (part), y out of the vault. how: 0 round, 1 a star of eight points
static func _eye(k: Kit, how: int) -> String:
	var nm := "cel_eye_%d" % how
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	if how == 0:
		p.lathe("m.tile.sea", PackedVector2Array([Vector2(0.330, 0.0), Vector2(0.330, 0.028), Vector2(0.300, 0.050), Vector2(0.262, 0.056)]), 28)
		p.lathe("m.hone.cel", PackedVector2Array([Vector2(0.262, 0.056), Vector2(0.250, 0.056), Vector2(0.236, 0.046), Vector2(0.226, 0.012)]), 28)
		p.lathe("p.sky", PackedVector2Array([Vector2(0.228, 0.014), Vector2(0.200, 0.030), Vector2(0.120, 0.050), Vector2(0.0, 0.058)]), 28)
		return nm
	var star := PackedVector2Array()
	var big := PackedVector2Array()
	for j in 16:
		var a := TAU * j / 16.0
		star.append(Vector2(cos(a), sin(a)) * (0.270 if j % 2 == 0 else 0.185))
		big.append(Vector2(cos(a), sin(a)) * (0.385 if j % 2 == 0 else 0.290))
	p.band("m.hone.cel", big, star, 0.050)
	for j in 16:
		var a := star[j]
		var b := star[(j + 1) % 16]
		var c := big[j]
		var d := big[(j + 1) % 16]
		var mid := (a + b).normalized()
		p.quad("m.hone.cel", Vector3(a.x, 0.008, a.y), Vector3(b.x, 0.008, b.y), Vector3(b.x, 0.050, b.y), Vector3(a.x, 0.050, a.y), Vector3(-mid.x, 0, -mid.y))
		p.quad("m.hone.cel", Vector3(c.x, 0.0, c.y), Vector3(d.x, 0.0, d.y), Vector3(d.x, 0.050, d.y), Vector3(c.x, 0.050, c.y), Vector3(mid.x, 0, mid.y))
	p.flat("p.sky", star, 0.010)
	return nm


static func _net(k: Kit) -> void:
	for z0: float in [BA.y, BB.y - 0.24]:      # (where the vault is lower than somebody is tall)
		k.sol_box(BA.x, BS - 0.05, z0, BB.x, BS + 0.62, z0 + 0.24)
	var a := NETP * 2.0
	for way: float in [-1.0, 1.0]:
		var dp := 0.076 if way < 0.0 else 0.071
		for j in range(-2, 9):
			var x0 := BA.x + NETP * j
			var e0 := (BA.x - 0.05 - x0) / (way * a)
			var e1 := (BB.x + 0.05 - x0) / (way * a)
			var u0 := maxf(-1.0, minf(e0, e1))
			var u1 := minf(1.0, maxf(e0, e1))
			if u1 - u0 < 0.03:
				continue
			var n := maxi(3, ceili((u1 - u0) * 17.0))
			var at: Array = []
			for i in n + 1:
				var u := lerpf(u0, u1, float(i) / n)
				at.append(on_vault(x0 + way * a * u, u))
			var run := 0.0
			var ring: Array = []
			for i in n + 1:
				var p: Vector3 = at[i][0]
				var nn: Vector3 = at[i][1]
				var t: Vector3 = ((at[mini(i + 1, n)][0] as Vector3) - (at[maxi(i - 1, 0)][0] as Vector3)).normalized()
				var side := nn.cross(t).normalized()
				run += 0.0 if i == 0 else p.distance_to(at[i - 1][0])
				ring.append([p - nn * 0.01, nn, side, run])
			for i in n:
				var A: Array = ring[i]
				var B: Array = ring[i + 1]
				var f := func(q: Array, s: float, w: float, d: float) -> Vector3: return (q[0] as Vector3) + (q[2] as Vector3) * s * w + (q[1] as Vector3) * d
				var ua: float = A[3]
				var ub: float = B[3]
				M.q4(k, "m.hone.rib", [f.call(A, -1.0, 0.060, dp), f.call(B, -1.0, 0.060, dp), f.call(B, 1.0, 0.060, dp), f.call(A, 1.0, 0.060, dp)], [A[1], B[1], B[1], A[1]], [Vector2(ua, -0.06), Vector2(ub, -0.06), Vector2(ub, 0.06), Vector2(ua, 0.06)])
				for s: float in [-1.0, 1.0]:
					var na := ((A[2] as Vector3) * s + (A[1] as Vector3) * 0.45).normalized()
					var nb := ((B[2] as Vector3) * s + (B[1] as Vector3) * 0.45).normalized()
					M.q4(k, "m.hone.rib", [f.call(A, s, 0.094, 0.0), f.call(B, s, 0.094, 0.0), f.call(B, s, 0.060, dp), f.call(A, s, 0.060, dp)], [na, nb, nb, na], [Vector2(ua, s * 0.15), Vector2(ub, s * 0.15), Vector2(ub, s * 0.06), Vector2(ua, s * 0.06)])
	# a glazed boss where two of them meet
	if not k.has_part("cel_boss"):
		var p := k.part("cel_boss", 0.0)
		p.lathe("m.tile.ochre", PackedVector2Array([Vector2(0.125, 0.0), Vector2(0.125, 0.078), Vector2(0.108, 0.096), Vector2(0.050, 0.106), Vector2(0.0, 0.108)]), 16)
	for l in range(-3, 4):
		for i in (6 if l % 2 != 0 else 5):
			var q := on_vault(BA.x + NETP * (i + (0.5 if l % 2 != 0 else 1.0)), l * 0.25)
			k.put("cel_boss", Transform3D(Basis(Vector3.RIGHT, q[1], Vector3.RIGHT.cross(q[1])), q[0]))
	var n := 0
	for e: Vector2 in eyes():
		var q := on_vault(e.x, e.y)
		k.put(_eye(k, 1 if n >= 18 else 0), Transform3D(Basis(Vector3.RIGHT, q[1], Vector3.RIGHT.cross(q[1])), q[0]))
		n += 1
	# the shelf it stands on, with a small lamp at every foot
	for s: float in [-1.0, 1.0]:
		var z0 := BQ + s * 5.4
		k.bx("m.hone.cel", BA.x, BS - 0.004, minf(z0, z0 - s * 0.115), BB.x, BS + 0.046, maxf(z0, z0 - s * 0.115), 0.010, "ew" + ("s" if s > 0.0 else "n"))
		for i in 5:
			P.light_butter(k, Vector3(BA.x + NETP * (i + 1), BS + 0.046, z0 - s * 0.060), 0.0, 1.5)


## THE WARM STONE: the pool once more, a third as long and dry. What the pool lets go runs through under it, and that is all that keeps it warm
const SLAB := Vector3(5.35, 1.95, 0.98)      # its middle, half its length, half its breadth
static func _slab(k: Kit) -> void:
	var line := func(e: float, cut: float) -> PackedVector2Array:
		var out := PackedVector2Array()
		for j in 25:
			var t := (-1.0 + j / 12.0) * cut
			out.append(Vector2(SLAB.x + (SLAB.y + e) * t, BQ - (SLAB.z + e) * (1.0 - t * t)))
		for j in 25:
			var t := (1.0 - j / 12.0) * cut
			out.append(Vector2(SLAB.x + (SLAB.y + e) * t, BQ + (SLAB.z + e) * (1.0 - t * t)))
		return out
	var foot: PackedVector2Array = line.call(-0.06, 0.945)
	k.prism("m.tile.sea", foot, 0.0, 0.335, {"smooth": true})
	k.prism("m.tile.pale", line.call(-0.045, 0.95), 0.335, 0.375, {"smooth": true})
	k.prism("m.hone.slab", line.call(0.0, 0.985), 0.375, 0.440, {"smooth": true, "top": true, "bot": true})
	for e: float in [-1.0, 1.0]:      # the way in, and the way out
		var x := SLAB.x + e * (SLAB.y - 0.06) * 0.945
		k.quad("m.lack", Vector3(x + e * 0.004, 0.0, BQ - 0.088), Vector3(x + e * 0.004, 0.0, BQ + 0.088), Vector3(x + e * 0.004, 0.20, BQ + 0.088), Vector3(x + e * 0.004, 0.20, BQ - 0.088), Vector3(e, 0, 0))
	var hull := PackedVector3Array()
	for q: Vector2 in line.call(0.0, 0.985):
		hull.append(Vector3(q.x, 0.0, q.y))
		hull.append(Vector3(q.x, 0.44, q.y))
	k.sol_hull(hull)
	# on it: a cloth that somebody lay on, one folded under the head, a pot of oil; and beside it two wooden shoes
	for q: Array in [["c.sheet.cel", -1.0, 1.0, 15], ["c.maro", -1.14, -1.0, 3], ["c.maro", 1.0, 1.14, 3], ["c.sheet.cel", -1.19, -1.14, 2], ["c.sheet.cel", 1.14, 1.19, 2]]:
		_spread(k, q[0], q[3], 5, func(w: float, v: float) -> Vector3:
			var u := lerpf(q[1], q[2], w * 0.5 + 0.5)
			return Vector3(SLAB.x - 0.25 + u * 0.72 + 0.02 * sin(v * 5.0), 0.4445 + 0.004 * (1.0 + sin(u * 11.0 + v * 4.0)) + 0.006 * maxf(0.0, sin(u * 5.0 + 2.0)), BQ - 0.28 - (v - 0.5) * 0.66 + 0.012 * sin(u * 7.0)))
	k.bx("c.saff", SLAB.x - 1.06, 0.455, BQ - 0.42, SLAB.x - 0.80, 0.535, BQ - 0.12, 0.024)
	k.put(KIT._ware(k, "vial"), k.at(Vector3(SLAB.x + 0.72, 0.44, BQ + 0.16), 0.6))
	k.put(KIT._ware(k, "soap"), k.at(Vector3(SLAB.x + 0.92, 0.44, BQ + 0.05), 1.3))


static func _bath(k: Kit, z: Variant) -> void:
	for q: Array in [[BA.x, 18.6, 0.5], [BB.x, 18.4, -0.5], [BB.x, 13.2, -0.5]]:      # three glasses on the end walls, for whoever looks for the soap
		k.put(P.sconce(k), k.at(Vector3(q[0], 2.22, q[1]), PI * float(q[2])))
	# the floor: up to the pool's kerb, and with two gutters in it
	var ts: Array = []
	for j in 41:
		ts.append(-1.0 + j / 20.0)
	for x: float in [GUT.x, GUT.y]:
		ts.append((x - PC) / (PL + 0.40))
	ts.sort()
	for j in ts.size() - 1:
		var a := shore(-1.0, ts[j])
		var b := shore(-1.0, ts[j + 1])
		k.flat("f.bath.cel", PackedVector2Array([Vector2(a.x, BA.y), Vector2(b.x, BA.y), Vector2(b.x, BQ - b.y), Vector2(a.x, BQ - a.y)]), 0.0)
		if absf((a.x + b.x) * 0.5 - (GUT.x + GUT.y) * 0.5) > 0.08:
			k.flat("f.bath.cel", PackedVector2Array([Vector2(a.x, BQ + a.y), Vector2(b.x, BQ + b.y), Vector2(b.x, BB.y), Vector2(a.x, BB.y)]), 0.0)
	var w0 := PC - PL - 0.40
	var w1 := PC + PL + 0.40
	k.flat("f.bath.cel", box2(BA.x, BA.y, w0, OUT.x), 0.0)
	k.flat("f.bath.cel", box2(BA.x, OUT.y, w0, BB.y), 0.0)
	k.flat("f.bath.cel", box2(w1, BA.y, BB.x, BB.y), 0.0)
	k.flat("f.bath.cel", box2(BA.x - 0.8, 16.4, BA.x, 17.6), 0.0)
	k.flat("f.bath.cel", box2(BB.x, 15.4, BB.x + 1.7, 16.6), 0.0)
	var south := BQ + shore(-1.0, ((GUT.x + GUT.y) * 0.5 - PC) / (PL + 0.40)).y
	_gutter(k, Vector2(GUT.x, south - 0.02), Vector2(GUT.y, 20.90), false)
	_gutter(k, Vector2(BA.x - 0.02, OUT.x), Vector2(w0 + 0.02, OUT.y), true)
	for j in 14:      # what one stands on
		var a := shore(-1.0, -1.0 + j / 7.0)
		var b := shore(-1.0, -1.0 + (j + 1) / 7.0)
		k.sol_floor(PackedVector2Array([Vector2(a.x, BA.y - 0.1), Vector2(b.x, BA.y - 0.1), Vector2(b.x, BQ - b.y + 0.30 * float(absf(j - 6.5) < 6.0)), Vector2(a.x, BQ - a.y + 0.30 * float(absf(j - 6.5) < 6.0))]), 0.0, 1.0)
		k.sol_floor(PackedVector2Array([Vector2(a.x, BQ + a.y - 0.30 * float(absf(j - 6.5) < 6.0)), Vector2(b.x, BQ + b.y - 0.30 * float(absf(j - 6.5) < 6.0)), Vector2(b.x, BB.y + 0.1), Vector2(a.x, BB.y + 0.1)]), 0.0, 1.0)
		for l in 2:
			for s: float in [-1.0, 1.0]:
				var c := shore(l, -1.0 + j / 7.0)
				var d := shore(l, -1.0 + (j + 1) / 7.0)
				var e := shore(l + 1.0, -1.0 + (j + 1) / 7.0)
				var f := shore(l + 1.0, -1.0 + j / 7.0)
				k.sol_hull(_wedge([Vector2(c.x, BQ + s * c.y), Vector2(d.x, BQ + s * d.y), Vector2(e.x, BQ + s * e.y), Vector2(f.x, BQ + s * f.y)], LEVELS[l + 1]))
	k.sol_floor(box2(BA.x - 0.9, BA.y - 0.1, w0, BB.y + 0.1), 0.0, 0.5)
	k.sol_floor(box2(w1, BA.y - 0.1, BB.x + 1.8, BB.y + 0.1), 0.0, 0.5)
	k.sol_box(PC - PL, -1.3, BQ - PH, PC + PL, LEVELS[3], BQ + PH)
	for e: float in [-1.0, 1.0]:      # (its two tips)
		k.sol_box(PC + e * (PL - 0.05) - 0.40, -1.3, BQ - 0.55, PC + e * (PL - 0.05) + 0.40, 0.0, BQ + 0.55)
	# the pool
	for j in 40:
		var t0 := -1.0 + j / 20.0
		var t1 := t0 + 0.05
		for s: float in [-1.0, 1.0]:
			var P_ := func(l: float, t: float, y: float) -> Vector3:
				var q := shore(l, t)
				return Vector3(q.x, y, BQ + s * q.y)
			var up := [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP]
			var A: Vector3 = P_.call(-1.0, t0, 0.0)
			var B: Vector3 = P_.call(-1.0, t1, 0.0)
			var C: Vector3 = P_.call(0.0, t1, 0.0)
			var D: Vector3 = P_.call(0.0, t0, 0.0)
			k.flat("m.hone.cel", PackedVector2Array([Vector2(A.x, A.z), Vector2(B.x, B.z), Vector2(C.x, C.z), Vector2(D.x, D.z)]), 0.004)
			for l in 3:      # the riser, and the step at its foot
				var q0 := shore(l, t0)
				var q1 := shore(l, t1)
				var e := Vector2(q1.x - q0.x, s * (q1.y - q0.y)).normalized()
				var n := Vector3(-e.y, 0, e.x)
				n = n if n.z * s < 0.0 else -n
				var u0 := q0.x * 1.12
				var u1 := q1.x * 1.12
				var y0: float = LEVELS[l] + (0.004 if l == 0 else 0.0)
				var y1: float = LEVELS[l + 1]
				M.q4(k, "m.tile.pool", [Vector3(q0.x, y1, BQ + s * q0.y), Vector3(q1.x, y1, BQ + s * q1.y), Vector3(q1.x, y0, BQ + s * q1.y), Vector3(q0.x, y0, BQ + s * q0.y)], [n, n, n, n], [Vector2(u0, -y1), Vector2(u1, -y1), Vector2(u1, -y0), Vector2(u0, -y0)])
				if l < 2:
					var p0 := shore(l + 1.0, t0)
					var p1 := shore(l + 1.0, t1)
					var c4 := [Vector2(q0.x, BQ + s * q0.y), Vector2(q1.x, BQ + s * q1.y), Vector2(p1.x, BQ + s * p1.y), Vector2(p0.x, BQ + s * p0.y)]
					M.q4(k, "m.tile.pool", c4.map(func(v: Vector2) -> Vector3: return Vector3(v.x, y1, v.y)), up, c4)
				else:
					var c4 := [Vector2(q0.x, BQ), Vector2(q1.x, BQ), Vector2(q1.x, BQ + s * q1.y), Vector2(q0.x, BQ + s * q0.y)]
					M.q4(k, "m.tile.pool", c4.map(func(v: Vector2) -> Vector3: return Vector3(v.x, LEVELS[3], v.y)), up, c4)
			var w := shore(0.0, t0)
			var v := shore(0.0, t1)
			k.flat("water.hot", PackedVector2Array([Vector2(w.x, BQ), Vector2(v.x, BQ), Vector2(v.x, BQ + s * v.y), Vector2(w.x, BQ + s * w.y)]), -0.075)
	# the walls are as high as somebody who sits; then it is vault
	for s: float in [-1.0, 1.0]:
		var run := M.Flat.new(Vector2(BA.x, BQ + s * 5.4), Vector2(BB.x, BQ + s * 5.4), Vector2(PC, BQ))
		M.wall(k, "m.lime.wet", run, 0.5, 0.0, BS)
		P.strip(k, "m.tile.sea", run, 0.0, BS - 0.12, 0.006)
		P.strip(k, "m.tile.pale", run, BS - 0.12, BS, 0.009)
	M.vault(k, "m.tadel.cel", Vector2(BA.x - INTO, BQ), Vector2(BB.x + INTO, BQ), 10.8, BS, BR, {"n": 48, "m": 7})
	M.tympanum(k, "m.tadel.cel", Vector2(BA.x, BQ), Vector2(0, 1), Vector2(PC, BQ), 10.8, BS, BR, 0.0, [DOOR.merged({"s": 17.0 - BA.y}), {"s": OUT.x + 0.08 - BA.y, "w": 0.17, "h": 0.14, "rise": 0.0, "nosill": true, "shut": true, "deep": 0.02, "fill": "m.lack", "fill_d": 0.015}], {"t": 0.40, "solid": false})
	M.tympanum(k, "m.tadel.cel", Vector2(BB.x, BQ), Vector2(0, 1), Vector2(PC, BQ), 10.8, BS, BR, 0.0, [DOOR.merged({"s": 5.4, "trim": ["m.hone.cel", 0.12, 0.03]})], {"t": 1.70, "solid": false})
	_piers(k, false, BA.y, BB.y, BB.x, BB.x + 1.7, 5.0, [[16.0, 0.55, 2.2]])
	for e: float in [0.0, 1.0]:      # both ends are tiled as high as the walls, and have a round light each
		var x := lerpf(BA.x, BB.x, e)
		var run := M.Flat.new(Vector2(x, BA.y), Vector2(x, BB.y), Vector2(PC, BQ))
		var gaps: Array = [Vector2(5.72, 7.08)] if e == 0.0 else [Vector2(4.72, 6.08)]
		P.strip(k, "m.tile.sea", run, 0.0, BS - 0.12, 0.006, gaps)
		P.strip(k, "m.tile.pale", run, BS - 0.12, BS, 0.009, gaps)
		k.push(k.at(Vector3(x, 3.95, BQ), PI * 0.5 - PI * e))
		k.lathe_z("p.sky", Vector3(0, 0, 0.012), 0.44, 0.004, 32)
		P.wheel(k, 0.50, {"key": "m.hone.cel", "d": 0.09, "rim": 0.10, "glass": false, "lobes": true})
		k.pop()
	_net(k)
	_slab(k)
	_spring(k)
	_cold(k, z)
	# eight places to wash at, along the north wall
	k.sb("m.tile.sea", 3.0, 0.0, BA.y, 17.2, 0.40, BA.y + 0.42, 0.0, "bn")
	k.bx("m.hone.cel", 2.96, 0.40, BA.y, 17.24, 0.45, BA.y + 0.46, 0.012, "n")
	for j in 8:
		var x := 3.9 + 1.76 * j
		k.push(k.at(Vector3(x, 0.45, BA.y + 0.235)))
		k.lathe("m.leafn.cel", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.150, 0.0), Vector2(0.150, 0.0), Vector2(0.176, 0.135), Vector2(0.176, 0.135), Vector2(0.162, 0.135), Vector2(0.142, 0.03), Vector2(0.0, 0.024)]), 22)
		k.lathe("m.brass.cop", PackedVector2Array([Vector2(0.158, 0.048), Vector2(0.163, 0.048), Vector2(0.1665, 0.066), Vector2(0.161, 0.066)]), 22)
		if j != 5:
			k.flat("water.b", P._disc(0.156, 22), 0.095 + 0.006 * (j % 3))
		k.pop()
		k.put(_low_stool(k), k.at(Vector3(x + 0.04 * (j % 3 - 1), 0, BA.y + 1.02), 0.3 * (j * 5 % 7 - 3)))
		k.sol_cyl(Vector3(x, 0, BA.y + 1.02), 0.17, 0.30)
		k.put(KIT._ware(k, "soap"), k.at(Vector3(x + 0.34, 0.45, BA.y + 0.24), j * 1.1))
		if j % 3 == 1:
			k.put(_pail(k), k.at(Vector3(x + 0.62, 0, BA.y + 0.80), j))
			k.sol_cyl(Vector3(x + 0.62, 0, BA.y + 0.80), 0.17, 0.30)
		if j % 2 == 0:
			k.bx(["c.linen", "c.saff"][j / 2 % 2], x - 0.50, 0.45, BA.y + 0.08, x - 0.26, 0.485 + 0.008 * j, BA.y + 0.38, 0.014)
	# where one leaves one's things: a seat round the south-west corner, pegs over it
	k.sb("m.tile.pale", BA.x, 0.0, BA.y, BA.x + 0.44, 0.40, 15.70, 0.0, "bwn")
	k.bx("m.hone.cel", BA.x, 0.40, BA.y, BA.x + 0.48, 0.45, 15.74, 0.012, "wn")
	k.push(k.at(Vector3(BA.x, 0, 13.7), PI * 0.5))
	k.bx("m.leafn.cel", -1.50, 1.62, 0.0, 1.50, 1.69, 0.026, 0.006, "n")
	for j in 8:
		var x := -1.32 + 0.377 * j
		k.tube("m.leafn.cel", PackedVector3Array([Vector3(x, 1.66, 0.02), Vector3(x, 1.68, 0.10)]), 0.011, 6, true)
		match j:
			0, 5: k.put(TAB._robe(k, "c.saff", j % 3), k.at(Vector3(x, 1.60, 0.04)))
			1, 6: k.put(TAB._robe(k, "c.maro", j % 3), k.at(Vector3(x, 1.60, 0.04)))
			3, 4: k.put(KIT._towel(k), k.at(Vector3(x, 1.655, 0.065)))
	k.pop()
	for q: Array in [[11.6, 0.2], [12.3, -0.1], [14.55, 0.05], [15.2, 0.3]]:
		k.put(TAB._sandal(k), k.at(Vector3(BA.x + 0.70, 0.0, q[0]), PI * 0.5 + float(q[1])))
	for q: Array in [[11.25, "c.maro"], [12.75, "c.saff"], [15.0, "c.linen"]]:
		k.bx(q[1], BA.x + 0.06, 0.45, float(q[0]) - 0.17, BA.x + 0.36, 0.52, float(q[0]) + 0.17, 0.022)
	# along the south wall, past the spring, one sits and lets it dry
	k.sb("m.tile.pale", 16.4, 0.0, BB.y - 0.44, 27.6, 0.40, BB.y, 0.0, "bs")
	k.bx("m.hone.cel", 16.36, 0.40, BB.y - 0.48, 27.64, 0.45, BB.y, 0.012, "s")
	for j in 3:
		k.bx("c.linen", 17.6 + 3.6 * j, 0.45, BB.y - 0.40, 18.02 + 3.6 * j, 0.49 + 0.03 * j, BB.y - 0.10, 0.014)
	_pails(k)
	# steam
	for j in 11:
		var t := -0.80 + 0.16 * j
		k.put(TAB._steam(k, 3.10, 1.85, "m.mist.cel"), k.at(Vector3(PC + PL * t, -0.06, BQ + (0.9 if j % 2 == 0 else -1.0) * (1.0 - t * t) * 1.5)))
	for q: Array in [[4.4, 15.7], [6.2, 16.3], [13.9, 21.0], [9.0, 21.1], [4.0, 21.1]]:
		k.put(TAB._steam(k, 1.60, 1.30, "m.mist.cel"), k.at(Vector3(q[0], 0.36, q[1])))


## THE PAILS: in the corner by the way out, washed, with their feet in the air, one row on the other. The last belongs on top; it stands beside them, and there is a boat in it
static func _pails(k: Kit) -> void:
	var p := k.part("cel_tub", 40.0)
	p.lathe("m.leafn.cel", PackedVector2Array([Vector2(0.146, 0.0), Vector2(0.160, 0.0), Vector2(0.160, 0.0), Vector2(0.127, 0.285), Vector2(0.127, 0.285), Vector2(0.115, 0.285), Vector2(0.115, 0.285), Vector2(0.115, 0.262), Vector2(0.115, 0.262), Vector2(0.0, 0.262)]), 20)
	for y: float in [0.065, 0.235]:
		var r := lerpf(0.160, 0.127, y / 0.285)
		p.lathe("m.iron", PackedVector2Array([Vector2(r - 0.001, y - 0.011), Vector2(r + 0.0065, y - 0.011), Vector2(r + 0.004, y + 0.011), Vector2(r - 0.002, y + 0.011)]), 20)
	k.sb("m.tile.pale", BB.x - 0.46, 0.0, 18.50, BB.x, 0.40, BB.y, 0.0, "bes")
	k.bx("m.hone.cel", BB.x - 0.50, 0.40, 18.46, BB.x, 0.45, BB.y, 0.012, "es")
	var zc := 19.62
	for r in 4:
		for j in 5 - r:
			var h := absi(hash([r, j, "tub"]))
			k.put("cel_tub", k.at(Vector3(BB.x - 0.235 + 0.006 * (h % 3 - 1), 0.45 + 0.2855 * r, zc + 0.336 * (j - (4 - r) * 0.5)), h % 6))
	k.push(k.at(Vector3(BB.x - 0.24, 0.45, 20.82)))      # (the right way up)
	k.lathe("m.leafn.cel", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.127, 0.0), Vector2(0.127, 0.0), Vector2(0.160, 0.285), Vector2(0.160, 0.285), Vector2(0.146, 0.285), Vector2(0.146, 0.285), Vector2(0.131, 0.150)]), 22)
	for y: float in [0.050, 0.220]:
		var r := lerpf(0.127, 0.160, y / 0.285)
		k.lathe("m.iron", PackedVector2Array([Vector2(r - 0.002, y - 0.011), Vector2(r + 0.004, y - 0.011), Vector2(r + 0.0065, y + 0.011), Vector2(r, y + 0.011)]), 22)
	k.flat("water.b", P._disc(0.1425, 22), 0.235)
	k.push(k.at(Vector3(0.01, 0.233, 0.0), 0.7))      # (a hull, a mast, a leaf for a sail)
	k.prism("m.beam.cel", PackedVector2Array([Vector2(-0.066, 0.0), Vector2(-0.035, -0.021), Vector2(0.040, -0.021), Vector2(0.064, -0.012), Vector2(0.064, 0.012), Vector2(0.040, 0.021), Vector2(-0.035, 0.021)]), 0.0, 0.020, {})
	k.tube("m.pale", PackedVector3Array([Vector3(-0.004, 0.015, 0), Vector3(-0.004, 0.125, 0)]), 0.0022, 5)
	k.sheet("c.saff", [PackedVector3Array([Vector3(-0.004, 0.120, 0), Vector3(0.000, 0.119, 0.002)]), PackedVector3Array([Vector3(-0.004, 0.080, 0), Vector3(0.026, 0.080, 0.012)]), PackedVector3Array([Vector3(-0.004, 0.036, 0), Vector3(0.050, 0.036, 0.010)])], false, 1.0, true)
	k.pop()
	k.pop()
	# between them and the door, pegs once more: this is where one goes out
	k.push(k.at(Vector3(BB.x, 0, 17.58), -PI * 0.5))      # (x runs south)
	k.bx("m.leafn.cel", -0.66, 1.62, 0.0, 0.58, 1.69, 0.026, 0.006, "n")
	for j in 4:
		var x := -0.54 + 0.335 * j
		k.tube("m.leafn.cel", PackedVector3Array([Vector3(x, 1.66, 0.02), Vector3(x, 1.68, 0.10)]), 0.011, 6, true)
	k.put(KIT._towel(k), k.at(Vector3(-0.54, 1.655, 0.065)))
	k.put(TAB._robe(k, "c.maro", 1), k.at(Vector3(0.13, 1.60, 0.04)))
	k.tube("m.rope", PackedVector3Array([Vector3(0.465, 1.672, 0.070), Vector3(0.458, 1.58, 0.060), Vector3(0.465, 1.545, 0.056)]), 0.003, 4)      # (and a brush for one's back)
	k.tube("m.leafn.cel", PackedVector3Array([Vector3(0.465, 1.55, 0.056), Vector3(0.465, 1.05, 0.060)]), PackedFloat32Array([0.010, 0.013]), 7, true)
	k.bx("m.leafn.cel", 0.432, 0.86, 0.040, 0.498, 1.07, 0.062, 0.012)
	k.bx("m.reed", 0.440, 0.875, 0.062, 0.490, 1.055, 0.094, 0.004, "n")
	k.pop()
	for q: Array in [[17.05, 0.12], [17.62, -0.08]]:
		k.put(TAB._sandal(k), k.at(Vector3(BB.x - 0.30, 0.0, q[0]), -PI * 0.5 + float(q[1])))


static func _wedge(p: Array, y: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for v: Vector2 in p:
		out.append(Vector3(v.x, y, v.y))
		out.append(Vector3(v.x, -1.3, v.y))
	return out


## a gutter in the floor from a to b (a box, seen from above), lying along x or not
static func _gutter(k: Kit, a: Vector2, b: Vector2, along: bool) -> void:
	k.flat("m.tile.sea", box2(a.x, a.y, b.x, b.y), -0.14)
	k.flat("water.run", box2(a.x, a.y, b.x, b.y), -0.045)
	if along:
		for q: Array in [[a.y, 1.0], [b.y, -1.0]]:
			k.quad("m.hone.cel", Vector3(a.x, -0.14, q[0]), Vector3(b.x, -0.14, q[0]), Vector3(b.x, 0.0, q[0]), Vector3(a.x, 0.0, q[0]), Vector3(0, 0, q[1]))
	else:
		for q: Array in [[a.x, 1.0], [b.x, -1.0]]:
			k.quad("m.hone.cel", Vector3(q[0], -0.14, a.y), Vector3(q[0], -0.14, b.y), Vector3(q[0], 0.0, b.y), Vector3(q[0], 0.0, a.y), Vector3(q[1], 0, 0))


## the hot water: it comes out of the wall by the passage, runs along a trough of stone, and falls
static func _spring(k: Kit) -> void:
	var x1 := 13.50
	var y := func(x: float) -> float: return 0.99 - 0.011 * (x - BA.x)
	var za := BB.y - 0.36
	for j in 6:
		var a := lerpf(BA.x, x1, j / 6.0)
		var b := lerpf(BA.x, x1, (j + 1) / 6.0)
		var ya: float = y.call(a)
		var yb: float = y.call(b)
		for q: Array in [[za, 0.055, -1.0], [BB.y - 0.045, 0.045, 1.0]]:      # its two lips
			var z0: float = q[0]
			var z1: float = z0 + float(q[1])
			k.quad("m.hone.cel", Vector3(a, ya, z0), Vector3(b, yb, z0), Vector3(b, yb, z1), Vector3(a, ya, z1), Vector3.UP)
			k.quad("m.hone.cel", Vector3(a, ya - 0.13, z1 if float(q[2]) < 0.0 else z0), Vector3(b, yb - 0.13, z1 if float(q[2]) < 0.0 else z0), Vector3(b, yb, z1 if float(q[2]) < 0.0 else z0), Vector3(a, ya, z1 if float(q[2]) < 0.0 else z0), Vector3(0, 0, -float(q[2])))
		k.quad("m.hone.cel", Vector3(a, ya - 0.24, za), Vector3(b, yb - 0.24, za), Vector3(b, yb, za), Vector3(a, ya, za), Vector3.FORWARD)
		k.quad("m.hone.cel", Vector3(a, ya - 0.24, za), Vector3(b, yb - 0.24, za), Vector3(b, yb - 0.24, BB.y), Vector3(a, ya - 0.24, BB.y), Vector3.DOWN)
		k.quad("m.tile.sea", Vector3(a, ya - 0.13, za), Vector3(b, yb - 0.13, za), Vector3(b, yb - 0.13, BB.y), Vector3(a, ya - 0.13, BB.y), Vector3.UP)
		k.quad("water.run", Vector3(a, ya - 0.045, za + 0.055), Vector3(b, yb - 0.045, za + 0.055), Vector3(b, yb - 0.045, BB.y - 0.045), Vector3(a, ya - 0.045, BB.y - 0.045), Vector3.UP)
		if j > 0:      # what it lies on
			k.prism("m.hone.cel", box2(a - 0.09, za + 0.06, a + 0.09, BB.y), ya - 0.38, ya - 0.24, {"bot": true})
			k.prism("m.hone.cel", box2(a - 0.07, za + 0.17, a + 0.07, BB.y), ya - 0.52, ya - 0.38, {"bot": true})
	var ye: float = y.call(x1)
	k.quad("m.hone.cel", Vector3(x1, ye - 0.24, za), Vector3(x1, ye - 0.24, BB.y), Vector3(x1, ye - 0.10, BB.y), Vector3(x1, ye - 0.10, za), Vector3.RIGHT)
	for q: Array in [[za, 0.10], [BB.y - 0.10, 0.10]]:
		k.quad("m.hone.cel", Vector3(x1, ye - 0.10, q[0]), Vector3(x1, ye - 0.10, float(q[0]) + float(q[1])), Vector3(x1, ye, float(q[0]) + float(q[1])), Vector3(x1, ye, q[0]), Vector3.RIGHT)
	k.sol_box(BA.x, 0.45, za, x1, 1.0, BB.y)
	# it lets go: a sheet of it, into a basin
	var rows: Array = []
	for j in 9:
		var t := j / 8.0
		var row := PackedVector3Array()
		for i in 7:
			var u := i / 6.0
			row.append(Vector3(x1 - 0.02 + 0.30 * sqrt(t) + 0.01 * sin(i * 2.0 + j), ye - 0.045 - 0.53 * t, lerpf(za + 0.11 + 0.02 * t, BB.y - 0.11 - 0.02 * t, u)))
		rows.append(row)
	k.sheet("water.fall", rows, false, 1.0, true)
	k.bx("m.tile.sea", 13.42, 0.0, 20.86, 14.96, 0.36, BB.y, 0.0, "bts")
	k.band("m.hone.cel", box2(13.38, 20.82, 15.0, BB.y), box2(13.56, 21.00, 14.82, BB.y - 0.02), 0.40)
	k.bx("m.hone.cel", 13.38, 0.36, 20.82, 15.0, 0.40, BB.y, 0.0, "bts")
	for q: Array in [[Vector3(13.56, 0.1, 21.0), Vector3(14.82, 0.1, 21.0), Vector3.BACK], [Vector3(13.56, 0.1, 21.38), Vector3(13.56, 0.1, 21.0), Vector3.RIGHT], [Vector3(14.82, 0.1, 21.0), Vector3(14.82, 0.1, 21.38), Vector3.LEFT]]:
		k.quad("m.tile.sea", q[0], q[1], (q[1] as Vector3) + Vector3(0, 0.30, 0), (q[0] as Vector3) + Vector3(0, 0.30, 0), q[2])
	k.flat("water.hot", box2(13.56, 21.0, 14.82, BB.y), 0.355)
	k.sol_box(13.38, 0.0, 20.82, 15.0, 0.40, BB.y)
	k.bx("m.hone.cel", GUT.x - 0.07, 0.28, 20.70, GUT.y + 0.07, 0.31, 20.84, 0.0, "s")      # a lip, and what goes over it
	for e: float in [GUT.x - 0.07, GUT.y + 0.035]:
		k.bx("m.hone.cel", e, 0.31, 20.70, e + 0.035, 0.37, 20.84, 0.0, "bs")
	rows = []
	for j in 7:
		var t := j / 6.0
		var row := PackedVector3Array()
		for i in 5:
			row.append(Vector3(lerpf(GUT.x + 0.005, GUT.y - 0.005, i / 4.0), 0.325 - 0.37 * t, 20.70 - 0.11 * sqrt(t)))
		rows.append(row)
	k.sheet("water.fall", rows, false, 1.0, true)
	k.quad("water.run", Vector3(GUT.x - 0.035, 0.327, 20.70), Vector3(GUT.y + 0.035, 0.327, 20.70), Vector3(GUT.y + 0.035, 0.327, 20.86), Vector3(GUT.x - 0.035, 0.327, 20.86), Vector3.UP)


## a seat to wash on (part): low, with a hole to lift it by
static func _low_stool(k: Kit) -> String:
	if k.has_part("cel_lows"):
		return "cel_lows"
	var p := k.part("cel_lows", 50.0)
	p.bx("m.leafn.cel", -0.17, 0.255, -0.115, 0.17, 0.290, 0.115, 0.010)
	for s: float in [-1.0, 1.0]:
		p.bx("m.leafn.cel", s * 0.13 - 0.014, 0.0, -0.10, s * 0.13 + 0.014, 0.258, 0.10, 0.006, "t")
	p.bx("m.leafn.cel", -0.12, 0.10, -0.012, 0.12, 0.15, 0.012, 0.004, "ew")
	p.bx("m.lack", -0.045, 0.2895, -0.014, 0.045, 0.2908, 0.014, 0.0, "b")
	return "cel_lows"


## the cold one, and a pail over it that turns over
static func _cold(k: Kit, z: Variant) -> void:
	k.push(k.at(Vector3(COLD.x, 0, COLD.y)))
	k.lathe("m.tile.sea", PackedVector2Array([Vector2(1.46, 0.0), Vector2(1.46, 0.50)]), 48)
	k.lathe("m.hone.cel", PackedVector2Array([Vector2(1.46, 0.50), Vector2(1.52, 0.505), Vector2(1.53, 0.53), Vector2(1.52, 0.555), Vector2(1.49, 0.565), Vector2(1.28, 0.565), Vector2(1.255, 0.555), Vector2(1.25, 0.53), Vector2(1.25, 0.40)]), 48)
	k.lathe("m.tile.pool", PackedVector2Array([Vector2(1.25, 0.41), Vector2(1.25, 0.0)]), 48, 0.0, TAU, true)
	k.flat("m.tile.pool", P._disc(1.26, 48), 0.02)
	k.flat("water.b", P._disc(1.252, 48), 0.47)
	k.pop()
	k.sol_cyl(Vector3(COLD.x, 0, COLD.y), 1.52, 0.565)
	k.sb("m.hone.cel", COLD.x - 0.45, 0.0, COLD.y + 1.40, COLD.x + 0.45, 0.28, COLD.y + 1.86, 0.016, "b")      # one steps up here
	# the post, the arm, the pail
	var px := COLD.x + 1.78
	k.bx("m.beam.cel", px - 0.07, 0.0, COLD.y - 0.07, px + 0.07, 2.86, COLD.y + 0.07, 0.012, "b")
	k.sol_box(px - 0.07, 0.0, COLD.y - 0.07, px + 0.07, 2.8, COLD.y + 0.07)
	k.bx("m.beam.cel", COLD.x + 0.55, 2.70, COLD.y - 0.045, px + 0.20, 2.80, COLD.y + 0.045, 0.010)
	KIT._along(k, "m.beam.cel", PackedVector3Array([Vector3(px - 0.05, 2.02, COLD.y), Vector3(px - 0.24, 2.30, COLD.y), Vector3(px - 0.52, 2.53, COLD.y), Vector3(px - 0.86, 2.70, COLD.y)]), Vector3.BACK, Vector3(1, 1, 0), 0.07, 0.07, PackedVector2Array(BAR))
	for s: float in [-1.0, 1.0]:
		k.tube("m.iron", PackedVector3Array([Vector3(COLD.x + 0.72, 2.70, COLD.y + s * 0.20), Vector3(COLD.x + 0.72, 2.42, COLD.y + s * 0.20)]), 0.010, 6, true)
	k.bx("m.iron", COLD.x + 0.705, 2.695, COLD.y - 0.215, COLD.x + 0.735, 2.715, COLD.y + 0.215, 0.0)
	var q := Kit.new()
	q.lathe("m.leafn.cel", PackedVector2Array([Vector2(0.0, -0.20), Vector2(0.135, -0.20), Vector2(0.135, -0.20), Vector2(0.178, 0.14), Vector2(0.178, 0.14), Vector2(0.162, 0.14), Vector2(0.125, -0.17), Vector2(0.0, -0.18)]), 22)
	for y: float in [-0.13, 0.06]:
		var r := lerpf(0.135, 0.178, (y + 0.20) / 0.34)
		q.lathe("m.iron", PackedVector2Array([Vector2(r - 0.004, y - 0.012), Vector2(r + 0.003, y - 0.012), Vector2(r + 0.006, y + 0.012), Vector2(r, y + 0.012)]), 22)
	q.flat("water.b", P._disc(0.155, 22), 0.085)
	q.tube("m.iron", PackedVector3Array([Vector3(0, 0, -0.205), Vector3(0, 0, 0.205)]), 0.011, 6, true)
	var at := Vector3(COLD.x + 0.72, 2.42, COLD.y)
	var pail: Node3D = z.mover("Pail", q, k.at(at))
	k.tube("m.rope", PackedVector3Array([Vector3(px - 0.03, 2.62, COLD.y + 0.10), Vector3(px - 0.04, 1.9, COLD.y + 0.12), Vector3(px - 0.03, 1.12, COLD.y + 0.13)]), 0.008, 6, true)
	k.ball("m.leafn.cel", Vector3(px - 0.03, 1.10, COLD.y + 0.13), 0.030, 10)
	z.set_meta("pail", [pail, at])


# ------------------------------------------------------------------ what lies before a hundred doors
static func _props(k: Kit, all: Array) -> void:
	for d: Dictionary in all:
		var h: int = d["h"]
		var f := k.at(Vector3(d["x"], F[d["t"]], float(d["s"]) * ZW), 0.0 if d["s"] < 0.0 else PI)
		if d["id"] == "c1" or d["id"] == "c6":
			continue
		if d["away"]:
			continue
		if h % 10 < 7 or d["id"] != "":      # sandals, with their toes to the wall
			var e := 1.0 if h / 10 % 2 == 0 else -1.0
			k.put(TAB._sandal(k), f * Transform3D(Basis(Vector3.UP, 0.28 * (float(h / 3 % 11) / 5.0 - 1.0)), Vector3(e * (0.66 + 0.03 * (h % 5)), 0.0, 0.17)))
			if h % 10 == 3:
				k.put(TAB._sandal(k), f * Transform3D(Basis(Vector3.UP, 1.9), Vector3(e * 0.98, 0.0, 0.19)))
		if d["id"] != "" or (d["t"] == 0 and d["s"] > 0.0 and d["n"] in [8, 9]):
			continue
		match h / 100 % 9:      # and whatever else
			0, 1:
				_peg(k, f, Vector3(-0.86, 1.62, 0.0))
				k.put(KIT._towel(k), f * Transform3D(Basis.IDENTITY, Vector3(-0.86, 1.615, 0.060)))
			2:
				k.put(_broom(k), f * Transform3D(Basis(Vector3.BACK, -0.05) * Basis(Vector3.RIGHT, -0.055), Vector3(-0.90, 0.0, 0.115)))
			3:      # a mat, rolled, on its end
				k.push(f * Transform3D(Basis.IDENTITY, Vector3(-0.92, 0.0, 0.13)))
				k.lathe("f.reed", PackedVector2Array([Vector2(0.085, 0.0), Vector2(0.090, 0.36), Vector2(0.086, 0.72)]), 14)
				k.lathe("m.lack", PackedVector2Array([Vector2(0.086, 0.71), Vector2(0.0, 0.70)]), 14)
				for y: float in [0.18, 0.54]:
					k.lathe("m.rope", PackedVector2Array([Vector2(0.087, y - 0.010), Vector2(0.096, y), Vector2(0.087, y + 0.010)]), 14)
				k.pop()
			4:      # a bowl with a lid, for whoever comes late
				k.push(f * Transform3D(Basis.IDENTITY, Vector3(0.92, 0.0, 0.17)))
				k.lathe("m.timb", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.050, 0.0), Vector2(0.046, 0.012), Vector2(0.082, 0.045), Vector2(0.090, 0.075), Vector2(0.096, 0.078), Vector2(0.075, 0.098), Vector2(0.022, 0.110), Vector2(0.018, 0.126), Vector2(0.0, 0.130)]), 18)
				k.pop()
			5:      # a plant
				var p := f * Transform3D(Basis(Vector3.UP, h % 628 * 0.01), Vector3(-0.93, 0.0, 0.17))
				k.put(_plant(k, h % 3), p)
			6:
				_peg(k, f, Vector3(0.95, 1.70, 0.0))
				k.put(TAB._robe(k, ["c.maro", "c.saff"][h % 2], h % 3), f * Transform3D(Basis.IDENTITY, Vector3(0.95, 1.67, 0.030)))
		if d["t"] == 0 and h % 23 < 5 and absf(float(d["x"]) + 0.4) > 3.5:
			k.put(P.bench(k, 1.30, "m.timb", 0.30), f * Transform3D(Basis.IDENTITY, Vector3(1.60, 0.0, 0.33)))
			var c := f * Vector3(1.60, 0, 0.33)
			k.sol_box(c.x - 0.65, 0.0, c.z - 0.17, c.x + 0.65, 0.455, c.z + 0.17)
	# the neighbours of whoever snores have stopped the cracks under their doors
	for n: int in [12, 14]:
		var x := -27.2 + 3.2 * n
		k.tube(["c.grey", "c.wool"][n / 2 % 2], PackedVector3Array([Vector3(x - 0.44, 0.060, -ZW - 0.055), Vector3(x, 0.056, -ZW - 0.050), Vector3(x + 0.44, 0.060, -ZW - 0.055)]), 0.048, 9, true)
	# blankets airing over the rails
	var g := RandomNumberGenerator.new()
	g.seed = 19
	for q: Array in [[-7.4, 1, -1.0], [-22.6, 2, 1.0], [-10.9, 2, -1.0], [5.6, 1, 1.0], [7.1, 1, 1.0], [15.3, 2, -1.0], [17.2, 1, -1.0], [-15.6, 1, 1.0], [2.9, 2, 1.0], [23.1, 2, -1.0], [-3.6, 2, -1.0], [11.0, 2, 1.0]]:
		k.put(_airing(k, ["c.maro", "c.wool", "c.grey", "c.maro", "c.saff"][g.randi() % 5], g.randi() % 2), k.at(Vector3(q[0], F[q[1]] + 1.0125, float(q[2]) * (GZ + 0.05)), 0.0 if q[2] < 0.0 else PI))
	# and lines across, from rail to rail
	for q: Array in [[-17.6, 2, 0], [-8.0, 1, 1], [4.8, 2, 2], [8.0, 2, 0], [21.9, 1, 1], [-26.9, 2, 2], [17.6, 2, 1]]:
		_line(k, q[0], F[q[1]] + 0.96, q[2])
	# a stool on which somebody has sat to mend a sandal; a mop in its pail
	k.put(P.stool(k, "m.timb"), k.at(Vector3(-11.2, 0, 2.95), 0.4))
	k.sol_cyl(Vector3(-11.2, 0, 2.95), 0.19, 0.45)
	k.put(TAB._sandal(k), k.at(Vector3(-11.2, 0.452, 2.95), 2.6))
	k.put(_pail(k), k.at(Vector3(11.2, 0, -3.05), 2.0))
	k.sol_cyl(Vector3(11.2, 0, -3.05), 0.17, 0.30)
	k.put(_mop(k), k.at(Vector3(11.2, 0, -3.05)))


static func _peg(k: Kit, f: Transform3D, p: Vector3) -> void:
	k.push(f)
	k.tube("m.rail.cel", PackedVector3Array([p + Vector3(0, 0.0, 0.0), p + Vector3(0, 0.016, 0.085)]), 0.011, 6, true)
	k.pop()


static func _mop(k: Kit) -> String:
	if k.has_part("cel_mop"):
		return "cel_mop"
	var p := k.part("cel_mop", 40.0)
	p.push(p.at(Vector3(0.02, 0.10, 0.0)) * Transform3D(Basis(Vector3.BACK, -0.10), Vector3.ZERO))
	p.tube("m.leafn.cel", PackedVector3Array([Vector3(0, 0.0, 0), Vector3(0, 1.30, 0)]), 0.012, 7, true)
	for j in 22:
		var a := j * 2.4
		p.tube("c.grey", PackedVector3Array([Vector3(0, 0.12, 0), Vector3(cos(a) * 0.040, 0.10, sin(a) * 0.040), Vector3(cos(a) * 0.068, 0.01, sin(a) * 0.068)]), 0.009, 4, true)
	p.pop()
	return "cel_mop"


static func _plant(k: Kit, how: int) -> String:
	var nm := "cel_plant_%d" % how
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 45.0)
	p.lathe("m.pot", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.075, 0.0), Vector2(0.082, 0.01), Vector2(0.108, 0.13), Vector2(0.122, 0.135), Vector2(0.124, 0.165), Vector2(0.112, 0.165), Vector2(0.100, 0.13)]), 16)
	p.flat("m.gravel.cel", P._disc(0.104, 14), 0.138)
	var g := RandomNumberGenerator.new()
	g.seed = 31 + how
	for j in [26, 18, 30][how]:
		var a := g.randf() * TAU
		var l := g.randf_range(0.22, 0.46) if how != 1 else g.randf_range(0.42, 0.68)
		var o := Vector3(cos(a) * 0.03, 0.135, sin(a) * 0.03)
		var d := Vector3(cos(a), 0, sin(a))
		var bend: float = [0.42, 0.16, 0.60][how]
		var pts: Array = []
		for i in 5:
			var t := i / 4.0
			pts.append(o + d * l * bend * pow(t, 1.4) + Vector3.UP * l * (t - 0.45 * bend * t * t * t))
		var w := d.cross(Vector3.UP) * (0.011 if how != 2 else 0.018)
		for i in 4:
			var w0 := w * sin(PI * (0.12 + 0.80 * i / 4.0))
			var w1 := w * sin(PI * (0.12 + 0.80 * (i + 1) / 4.0)) * (0.05 if i == 3 else 1.0)
			var A: Vector3 = pts[i]
			var B: Vector3 = pts[i + 1]
			var n := (B - A).cross(w).normalized()
			for e: float in [1.0, -1.0]:
				M.q4(p, "m.leafy.cel", [A - w0, A + w0, B + w1, B - w1], [n * e, n * e, n * e, n * e], [Vector2(0, 0), Vector2(0.02, 0), Vector2(0.02, 0.1), Vector2(0, 0.1)])
	return nm


## a blanket over a rail (part): the rail's top is the origin, the street in front (+z)
static func _airing(k: Kit, key: String, how: int) -> String:
	var nm := "cel_airing_%s_%d" % [key, how]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var front: float = [0.86, 0.72][how]
	var back := 0.52
	_spread(p, key, 15, 17, func(u: float, v: float) -> Vector3:
		var s := lerpf(-back, front, v)
		var f := 0.016 * sin(u * 9.0 + how) * minf(1.0, absf(s) * 2.2) + 0.010 * sin(u * 4.0 + s * 3.0)
		if absf(s) < 0.055:
			var a := s / 0.055 * PI * 0.5
			return Vector3(u * 0.60, 0.012 + 0.030 * cos(a), 0.046 * sin(a))
		return Vector3(u * (0.60 + 0.012 * sin(s * 6.0)), 0.012 - (absf(s) - 0.055), signf(s) * 0.046 + f + (0.014 if s > 0.0 else -0.002)))
	return nm


## a line across the street, and what is drying on it
static func _line(k: Kit, x: float, y: float, how: int) -> void:
	var e := GZ - 0.02
	var at := func(q: float) -> float: return y - 0.13 * (1.0 - q * q / (e * e))
	var pts := PackedVector3Array()
	for j in 11:
		var q := lerpf(-e, e, j / 10.0)
		pts.append(Vector3(x, at.call(q), q))
	k.tube("m.rope", pts, 0.006, 4)
	for j in 6:
		var q := -1.80 + 0.72 * j
		if (j + how) % 5 == 4:
			continue
		var key: String = [["c.saff", "c.maro", "c.linen"], ["c.linen", "c.linen", "c.wool"], ["c.maro", "c.saff", "c.saff"]][how][j % 3]
		var l: float = [1.02, 0.66, 0.92][(j + how) % 3]
		var y0: float = at.call(q)
		_spread(k, key, 9, 8, func(u: float, v: float) -> Vector3:
			var w := 0.30 * (1.0 + 0.02 * sin(v * 5.0 + j))
			return Vector3(x + (0.035 * sin(u * 4.2 + j) + 0.018 * sin(u * 9.0)) * v + 0.004, at.call(q + u * w) - 0.004 - l * v, q + u * w + 0.012 * v * sin(j * 1.7)))
		for s: float in [-0.8, 0.8]:
			k.bx("m.leafn.cel", x - 0.008, y0 - 0.045 + (at.call(q + s * 0.3) as float) - y0, q + s * 0.30 - 0.006, x + 0.016, y0 + 0.028 + (at.call(q + s * 0.3) as float) - y0, q + s * 0.30 + 0.006, 0.0)


# ------------------------------------------------------------------ the lobby's things
const BOARD := Vector3(-33.0, 1.40, -2.70)      # the middle of the clapper
const BIG := 1.28
const HIT := Vector2(0.17, -0.01)      # where the mallet falls: out of the board's middle, for whoever stands before it holds it in the right hand


## how deep the hollow is, so far from its middle: worn, not turned, and nearly through
static func _struck(d: Vector2) -> float:
	var a := atan2(d.x, d.y)
	var r := d.length() * (1.0 + 0.05 * cos(3.0 * a + 0.7) + 0.04 * cos(5.0 * a + 2.0)) / 0.155
	return 0.083 * pow(maxf(0.0, 1.0 - r * r), 1.5)
static func _hangs(k: Kit, z: Variant, all: Array) -> void:
	# benches along both low walls, and under them what one has come in
	for s: float in [-1.0, 1.0]:
		k.bx("m.rail.cel", LX0 + 0.10, 0.415, minf(s * 4.0, s * 3.56), LX1 - 0.10, 0.455, maxf(s * 4.0, s * 3.56), 0.010, "n" if s < 0.0 else "s")
		k.bx("m.board.cel", LX0 + 0.12, 0.13, minf(s * 4.0, s * 3.62), LX1 - 0.12, 0.155, maxf(s * 4.0, s * 3.62), 0.006, "n" if s < 0.0 else "s")
		for x: float in [LX0 + 0.14, LX0 + 1.38, LX1 - 1.38, LX1 - 0.14]:
			k.bx("m.rail.cel", x - 0.025, 0.0, minf(s * 4.0, s * 3.60), x + 0.025, 0.415, maxf(s * 4.0, s * 3.60), 0.006, "bt")
		k.sol_box(LX0, 0.0, minf(s * 4.1, s * 3.56), LX1, 0.455, maxf(s * 4.1, s * 3.56))
		for j in 13:
			if absi(hash([j, s])) % 5 < 4:
				k.put(TAB._sandal(k), k.at(Vector3(LX0 + 0.34 + 0.277 * j, 0.156 if j % 4 != 2 else 0.0, s * 3.80), 0.0 if s < 0.0 else PI))
	for j in 3:      # oil for the lamps, and what it is poured with
		var c := Vector3(LX0 + 0.42 + 0.50 * j, 0.455, 3.78)
		k.put(P.jar(k, 0.17, 0.44, "m.pot", true), k.at(c, j))
	k.put(P.basket(k, 0.17, 0.20, "m.reed"), k.at(Vector3(LX1 - 0.62, 0.455, 3.78)))
	k.bx("c.maro", LX1 - 1.55, 0.455, 3.60, LX1 - 1.05, 0.55, 3.94, 0.026)
	k.bx("c.wool", LX1 - 1.53, 0.55, 3.61, LX1 - 1.07, 0.63, 3.93, 0.024)
	# the board: two ropes, the hollow
	var top := 1.2 + 3.4 * (1.0 - pow(BOARD.z / 4.0, 2.0))
	var q := Kit.new()
	var yo := top - BOARD.y
	q.push(q.at(Vector3(0, -yo, 0)) * Transform3D(Basis.from_scale(Vector3.ONE * BIG), Vector3.ZERO))
	yo /= BIG
	# its face: one plank, and the grain goes along it, through the hollow too
	var gx: Array = [-0.78]
	var gy: Array = [-0.22]
	for j in 15:
		gx.append(HIT.x - 0.176 + 0.352 * j / 14.0)
		gy.append(HIT.y - 0.176 + 0.352 * j / 14.0)
	gx.append(0.78)
	gy.append(0.21)
	for i in 16:
		for j in 16:
			var pt: Array = []
			var nn: Array = []
			var uv: Array = []
			for o: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 0)]:
				var e := Vector2(gx[i + o.x], gy[j + o.y])
				var d := e - HIT
				pt.append(Vector3(e.x, e.y, 0.05 - _struck(d)))
				nn.append(Vector3((_struck(d + Vector2(0.004, 0)) - _struck(d - Vector2(0.004, 0))) / 0.008, (_struck(d + Vector2(0, 0.004)) - _struck(d - Vector2(0, 0.004))) / 0.008, 1.0).normalized())
				uv.append(Vector2(e.y, e.x))
			M.q4(q, "m.struck.cel", pt, nn, uv)
	q.bx("m.leafd.cel", -0.78, -0.22, -0.045, 0.78, 0.21, 0.05, 0.0, "s")
	for s: float in [-1.0, 1.0]:
		q.tube("m.rope", PackedVector3Array([Vector3(s * 0.62, yo + 0.02, 0.0), Vector3(s * 0.62, 0.25, 0.0), Vector3(s * 0.62, 0.22, 0.045)]), 0.016, 8)
		q.tube("m.rope", PackedVector3Array([Vector3(s * 0.62, 0.23, 0.062), Vector3(s * 0.62, 0.0, 0.068), Vector3(s * 0.62, -0.235, 0.060), Vector3(s * 0.62, -0.240, -0.055), Vector3(s * 0.62, 0.0, -0.062), Vector3(s * 0.62, 0.23, -0.055), Vector3(s * 0.62, 0.235, 0.055)]), 0.013, 7)
	q.pop()
	var hung: Node3D = z.mover("Clapper", q, k.at(Vector3(BOARD.x, top, BOARD.z)))
	k.bx("m.beam.cel", LX0, top - 0.03, BOARD.z - 0.07, LX1, top + 0.13, BOARD.z + 0.07, 0.0, "ew")
	k.sol_box(BOARD.x - 0.78 * BIG, BOARD.y - 0.22 * BIG, BOARD.z - 0.06, BOARD.x + 0.78 * BIG, BOARD.y + 0.21 * BIG, BOARD.z + 0.08)
	KIT._hung(k, 1.15, 0.21, 0.52, Vector3(-33.0, 4.6, 0.0))
	# its mallet, on a peg in the end wall
	var ml := Kit.new()
	ml.tube("m.leafn.cel", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, -0.40, 0)]), PackedFloat32Array([0.011, 0.013]), 8, true)
	ml.tube("m.timb", PackedVector3Array([Vector3(0, 0.0, -0.095), Vector3(0, 0.0, 0.0), Vector3(0, 0.0, 0.095)]), PackedFloat32Array([0.043, 0.051, 0.043]), 14, true)
	var rest := k.at(Vector3(LX0 + 0.075, 1.30, BOARD.z + 0.05), PI * 0.5)
	var mallet: Node3D = z.mover("Mallet", ml, rest)
	for s: float in [-1.0, 1.0]:
		k.tube("m.rail.cel", PackedVector3Array([Vector3(LX0, 1.246, BOARD.z + 0.05 + s * 0.030), Vector3(LX0 + 0.13, 1.252, BOARD.z + 0.05 + s * 0.030)]), 0.009, 6, true)
	z.set_meta("board", [hung, mallet, rest, Vector3(BOARD.x, top, BOARD.z)])
	# the house, folded flat: six rows of eighteen
	k.push(k.at(Vector3(LX0, 1.0, 2.55), PI * 0.5))
	k.bx("m.black", -0.66, 0.0, 0.0, 0.66, 1.02, 0.026, 0.0, "n")
	for r: Array in [[-0.70, -0.04, 0.70, 0.0], [-0.70, 1.02, 0.70, 1.06], [-0.70, 0.0, -0.66, 1.02], [0.66, 0.0, 0.70, 1.02]]:
		k.bx("m.rail.cel", r[0], r[1], 0.0, r[2], r[3], 0.040, 0.004, "n")
	for d: Dictionary in all:
		var row: int = (2 - int(d["t"])) + (0 if d["s"] < 0.0 else 3)
		var x := -0.595 + 0.070 * int(d["n"])      # (the east is to the right for whoever looks at it: they look west, and it has been hung the wrong way round)
		var y := 0.905 - 0.150 * row - (0.05 if row > 2 else 0.0)
		k.lathe_z("m.brass", Vector3(x, y, 0.026), 0.005 if d["id"] != "c5" else 0.010, 0.010, 6 if d["id"] != "c5" else 12)
		if d["id"] == "c5":
			continue
		k.bx("m.leafd.cel" if d["away"] else "m.leafn.cel", x - 0.020, y - 0.092, 0.027, x + 0.020, y - 0.012, 0.032, 0.0, "n")
		if not d["away"]:
			for l in 1 + int(d["h"]) % 3:
				k.bx("m.lack", x - 0.012, y - 0.034 - 0.018 * l, 0.032, x + 0.012, y - 0.030 - 0.018 * l, 0.0326, 0.0, "n")
	k.pop()


# ------------------------------------------------------------------ the light
static func _light(z: Variant) -> void:
	var host: Node = z.host
	host.call("with_day", "p.ridge", "up", 1.0, 0.0)
	for q: String in ["p.sky", "p.day"]:
		host.call("with_day", q, "up", 1.0, 0.02)
	var sky := Color(0.88, 0.93, 1.0)
	var moon := Color(0.60, 0.72, 1.0)
	var amber := Color(1.0, 0.70, 0.40)
	var over: Array = []      # the sky over the ridge: it comes up some time after the sun, whose first hour has the street to itself
	for i in 3:
		# (half a metre under the paper, and none of them before a rib: the bounce looks from a cell and a half behind a lamp that throws shadows, and if it finds anything there it knows nothing of that lamp)
		over.append(z.area(Vector3([-20.0, 0.8, 20.0][i], 11.7, 0), Vector3(0, -1, 0.01), 19.0, 0.95, sky, 3.0, 19.0, {"spec": 0.25, "fog": 0.8, "shadow": true, "blur": 2.0}))
		z.lit(z.area(Vector3(-20.0 + 20.0 * i, 12.2, 0), Vector3(0, -1, 0.01), 19.0, 0.95, moon, 0.62, 19.0, {"spec": 0.25, "fog": 0.8, "gi": 0}), "night", 0.05)      # (no lamp of the night's bounces in here: the house lets one lamp stand for its neighbours and does not ask when each of them burns, and by night the moon came in with all the light of day)
	var rise := func(_dt: float) -> void:
		var e: float = 3.0 * float(host.get("day_now")) * (0.16 + 0.84 * smoothstep(2.0, 16.0, float(host.get("sun_alt"))))
		for l: Light3D in over:
			if absf(l.light_energy - e) > 0.036 or (e <= 0.003 and l.visible):      # (in steps: whatever changes here is bounced anew)
				l.light_energy = e
				l.visible = e > 0.003
	rise.call(0.0)
	z.tick(rise)
	var sun: SpotLight3D = z.sun("Morning", Vector3(X1 + 0.4, WIN, 0), 1.35, 17.0, {"az": Vector2(62, 100), "reach": 420.0, "soft": 0.06})      # (a lamp fades toward its reach, and the ring of nails is sixty metres in)
	z.shafts("Beam", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(X1, 0, 0)), [[0.0, 2.0, WIN - 1.02, 2.04, 1.1, 0]], sun, Vector3(X0, 0.02, -ZW), Vector3(X1, 11.6, ZW), {"k": 0.0060, "thick": 0.6, "grey": 0.12, "net": 0.72})
	for q: Array in [[Vector3(-0.6, 12.9, 0), Vector3(61, 0.2, 9)], [Vector3(X1 + 0.6, 4.1, 0), Vector3(1.0, 8.1, 9)], [Vector3(X1 + 0.6, 11.6, 0), Vector3(1.0, 2.3, 9)], [Vector3(X1 + 0.6, WIN, 2.95), Vector3(1.0, 2.7, 3.3)], [Vector3(X1 + 0.6, WIN, -2.95), Vector3(1.0, 2.7, 3.3)], [Vector3(0, 6, -4.3), Vector3(61, 13, 0.2)],
			[Vector3(-16.3, 2.9, 9.75), Vector3(28.2, 6.4, 0.9)], [Vector3(15.9, 2.9, 9.75), Vector3(29.0, 6.4, 0.9)]]:      # (the last two: between the cells and what lies south of them, whose own shells throw no shadow)
		z.cast_only.append([Transform3D(Basis.IDENTITY, q[0]), q[1]])
	# the lobby: one lantern over the board
	z.omni(Vector3(-33.0, 2.80, 0.0), amber, 2.3, 8.0, {"att": 1.2, "fog": 0.5, "shadow": true, "cube": true})
	# the passage, the infirmary, the baths
	for q: Array in [[Vector3(-1.05, 2.06, 12.95), 1.0, 5.0], [Vector3(0.25, 2.06, 15.86), 0.9, 4.6], [Vector3(PX, 1.45, 21.0), 0.9, 4.8], [Vector3(-1.05, 2.06, 6.76), 0.7, 4.4]]:
		z.omni(q[0], amber, q[1], q[2], {"att": 1.2, "fog": 0.5, "shadow": true, "cube": true})
	for i in 7:
		var x := bay(i)
		z.lit(z.area(Vector3(x, 1.58, SA.y - (0.25 if i < 6 else 0.08)), Vector3(0.0, -0.10, 1), 1.10, 1.16, Color(0.92, 0.94, 1.0), 3.1, 11.5, {"spec": 0.35, "fog": 0.8}), "day", 0.0)
		if i % 2 == 0:
			z.lit(z.area(Vector3(x, 1.58, SA.y - (0.22 if i < 6 else 0.06)), Vector3(0.0, -0.10, 1), 1.10, 1.16, moon, 0.95, 11.0, {"spec": 0.4, "fog": 0.8, "gi": 0}), "night", 0.05)
	z.lit(z.area(Vector3(-20.5, 0.04, SQ - 1.2), Vector3(0, 1, 0.01), 14.0, 5.0, moon, 0.24, 7.0, {"spec": 0.0, "fog": 0.0, "gi": 0}), "night", 0.05)      # (what the boards throw back of it, at the end where no bowl hangs)
	for i in 7:
		var by := 0.30 if UPLAMPS.any(func(q: Array) -> bool: return q[0] == i) else 0.0      # (beside the cord of the bowl that hangs there; and half a metre under the glass, for the bounce's sake, as over the street)
		z.lit(z.area(Vector3(bay(i) + by, SS + SR - 0.55, SQ), Vector3(0, -1, 0.01), 2.1, 0.52, Color(0.90, 0.94, 1.0), 3.9, 9.0, {"spec": 0.35, "fog": 0.8, "shadow": true, "blur": 1.6}), "day", 0.0)
	z.lit(z.area(Vector3((SA.x + SB.x) * 0.5, 0.03, SQ), Vector3(0, 1, 0.01), 26.0, 7.6, Color(1.0, 0.93, 0.82), 0.10, 7.0, {"spec": 0.0, "fog": 0.0, "gi": 0}), "day", 0.0)      # (what the boards throw back)
	for q: Array in UPLAMPS:
		z.lit(z.omni(Vector3(bay(q[0]), 2.90, SQ), amber, 2.0, 8.6, {"att": 1.15, "fog": 0.5, "shadow": q[0] == 5, "cube": true, "gi": 0.0 if q[0] == 5 else 1.5}), "dusk", 0.0)      # (the one throws the shadows, the other bounces for both: in a bowl a lamp cannot do the two)
	for j in 3:
		z.lit(z.omni(CARRIED[j] + Vector3(0, 1.0, 0), amber, [1.5, 1.0, 1.0][j], [6.5, 4.6, 4.4][j], {"att": 1.15, "fog": 0.6}), "dusk", 0.0)
	z.omni(Vector3(SA.x + 1.66, 0.96, SQ + 0.60), amber, 0.75, 4.2, {"att": 1.1, "fog": 0.4})      # (the flame on the warm wall's seat)
	if host.has_method("with_day"):
		host.call("with_day", "p.oil.cel", "energy", 0.0, 1.05)
	var n := 0
	var near: Light3D = null
	for e: Vector2 in eyes():
		var q: Vector3 = on_vault(e.x, e.y, 0.06)[0]
		if n < 18 and (n < 6 or n % 2 == 0):
			near = z.lit(z.spot(q, Vector3(q.x, 0, q.z), Color(0.96, 0.97, 1.0), 9.0, 7.0, 7.5, {"att": 0.35, "edge": 0.55, "fog": 0.0, "spec": 0.7, "gi": 0}), "day", 0.0)
		z.fall("Ray%d" % n, Vector3(q.x, 0.0, q.z), Vector2(-0.08 if absf(q.x - PC) < 5.0 and absf(q.z - BQ) < 1.8 else 0.0, 0.50), Vector2(q.y - 0.02, 0.20), near, {"k": 0.075, "e": 0.75, "edge": 0.5, "streak": 0.35, "dust": 0.6})
		n += 1
	for x: float in [8.6, 21.6]:
		z.lit(z.area(Vector3(x, 5.2, BQ), Vector3(0, -1, 0.01), 12.0, 3.6, Color(0.84, 0.93, 1.0), 0.66, 9.5, {"spec": 0.2, "fog": 0.7, "shadow": true, "blur": 2.0}), "day", 0.0)
		z.lit(z.area(Vector3(x, 5.2, BQ), Vector3(0, -1, 0.01), 12.0, 3.6, moon, 0.24, 9.5, {"spec": 0.3, "fog": 0.7, "gi": 0}), "night", 0.05)
	for q: Array in [[Vector3(BA.x + 0.40, 2.44, 18.6), 1.5], [Vector3(BB.x - 0.40, 2.44, 18.4), 1.3], [Vector3(BB.x - 0.40, 2.44, 13.2), 1.2]]:      # (their glasses: `_bath`)
		z.omni(q[0], amber, q[1], 9.0, {"att": 1.2, "fog": 0.7, "shadow": true, "cube": true, "gi": 0.0 if q[1] == 1.5 else 1.0})
	z.omni(Vector3(BA.x + 2.0, 3.0, 17.6), Color(1.0, 0.48, 0.24), 0.9, 8.5, {"att": 1.0, "fog": 0.9, "spec": 0.0, "gi": 0, "shadow": true, "cube": true})      # (what the red end wall throws back of the first of them: the room's far end is its warm one)
	for q: Array in [[2, -1.0], [4, 1.0], [2, 1.0], [4, -1.0]]:      # what the small lamps on the shelf do between them
		z.lit(z.omni(Vector3(BA.x + NETP * float(q[0]), 1.66, BQ + float(q[1]) * 5.0), amber, 1.5, 7.5, {"att": 1.15, "fog": 0.6, "gi": 0.0 if float(q[1]) < 0.0 else 1.2, "shadow": float(q[1]) < 0.0, "cube": true}), "dusk", 0.12)
	# what bounces
	# (the lobby and the street's west; its east; the passage and the infirmary; the baths. No mesh reaches into more than two, the Round's counted in: `TAB.apart`. Where two rooms lie
	# open to one another they overlap a little, and the light of the one goes over into the light of the other)
	z.bounce(Vector3(-17.35, 6.2, 0.45), Vector3(38.3, 14.0, 18.3), {"energy": 1.15, "prop": 0.62})
	z.bounce(Vector3(16.175, 6.2, 0), Vector3(29.85, 14.0, 17.4), {"energy": 1.15, "prop": 0.62, "more": true})
	z.bounce(Vector3(-14.76, 2.3, 15.73), Vector3(32.28, 5.6, 13.54), {"energy": 1.4, "prop": 0.62, "more": true})
	z.bounce(Vector3(15.71, 2.4, 16.0), Vector3(29.38, 7.4, 12.0), {"energy": 1.1, "prop": 0.62, "more": true})
	# what falls into the great door's arch from the Round, by day and in the evening (a zone is lit by its own lamps only)
	z.lit(z.spot(Vector3(LX0 - 3.7, 3.3, 0.5), Vector3(LX0, 1.2, 0), Color(1.0, 0.965, 0.88), 3.0, 6.0, 40.0, {"att": 0.8, "edge": 0.8, "spec": 0.4, "fog": 0.0, "shadow": true, "nogi": true, "name": "Porch"}), "day", 0.06)
	z.lit(z.spot(Vector3(LX0 - 3.4, 2.7, -0.4), Vector3(LX0, 1.4, 0), amber, 2.2, 6.0, 42.0, {"att": 0.8, "edge": 0.8, "spec": 0.4, "fog": 0.0, "shadow": true, "nogi": true, "name": "PorchLate"}), "night", 0.16)
	z.probe(Vector3(-15.0, 5.6, 0), Vector3(30.0, 13.0, 7.2), {"off": Vector3(0, -3.6, 0), "far": 60.0})
	z.probe(Vector3(15.0, 5.6, 0), Vector3(30.0, 13.0, 7.2), {"off": Vector3(0, -3.6, 0), "far": 60.0})
	z.probe(Vector3(-33.0, 2.3, 0), Vector3(4.0, 4.7, 8.0), {"far": 30.0})
	z.probe(Vector3(-16.1, 2.3, SQ), Vector3(27.8, 4.7, 10.8), {"far": 40.0})
	z.probe(Vector3(15.2, 2.4, BQ), Vector3(27.6, 6.6, 10.8), {"far": 40.0, "off": Vector3(0, -0.6, 0)})
	z.dust(Vector3(-16.1, 2.4, SQ), Vector3(26.0, 3.6, 9.0), 160, Color(1.0, 0.95, 0.88), 0.009)
	z.dust(Vector3(0, 6.0, 0), Vector3(58.0, 10.0, 6.6), 260, Color(1.0, 0.95, 0.88), 0.010)
	z.set_meta("airs", [
		{"box": AABB(Vector3(BA.x, -1, BA.y), Vector3(27.6, 7, 10.8)), "fog": 3.2},
		{"box": AABB(Vector3(SA.x, -1, SA.y), Vector3(27.8, 6, 10.8)), "fog": 1.6},
		{"box": AABB(Vector3(-1.5, -1, 4.0), Vector3(2.2, 5, 17.6)), "fog": 2.2}])


# ------------------------------------------------------------------ the sun's own line
const WIN := 9.36                      # the middle of the round window: at the equinox its sun runs dead level along the south wall, tan 28 times 3.6 lower
const LEVEL := WIN - 1.914


## a wire of brass along the wall, with a tooth for every ten minutes from twenty past six; and at the other end of the street a ring of nails, for sunrise
static func _level(k: Kit, all: Array) -> void:
	var run := M.Flat.new(Vector2(X0, ZW), Vector2(X1, ZW), Vector2.ZERO)
	var gaps: Array = []
	for d: Dictionary in all:
		if d["t"] == 2 and d["s"] > 0.0:
			gaps.append(Vector2(float(d["x"]) - X0 - 0.56, float(d["x"]) - X0 + 0.56))
	for i in range(-9, 10):
		gaps.append(Vector2(3.2 * i - X0 - 0.10, 3.2 * i - X0 + 0.10))
	gaps.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	P.strip(k, "m.brass", run, LEVEL - 0.004, LEVEL + 0.004, 0.006, gaps)
	k.push(k.at(Vector3(0, LEVEL, ZW), PI))
	for q: Vector2 in gaps:
		for e: float in [q.x - 0.012, q.y + 0.012]:
			if e > 0.05 and e < X1 - X0 - 0.05:
				k.lathe_z("m.brass", Vector3(-X0 - e, 0, 0), 0.0085, 0.011, 8)
	k.pop()
	for j in 19:
		var h := 6.3333 + j / 6.0
		var x := X1 - 4.077 / tan(deg_to_rad(15.0 * (h - 6.0)))
		if x < X0 + 0.2 or x > X1 - 0.2 or gaps.any(func(q: Vector2) -> bool: return x - X0 > q.x - 0.01 and x - X0 < q.y + 0.01):
			continue
		var l := 0.034 if j % 6 == 1 or j % 6 == 4 else 0.020
		k.bx("m.brass", x - 0.0035, LEVEL - l, ZW - 0.0055, x + 0.0035, LEVEL - 0.004, ZW, 0.0, "s")
	k.push(k.at(Vector3(X0, WIN, 0), PI * 0.5))
	for j in 36:
		var a := TAU * j / 36.0
		k.lathe_z("m.brass", Vector3(cos(a) * 1.10, sin(a) * 1.10, 0), 0.020 if j % 9 == 0 else 0.014, 0.014, 10)
	k.pop()


# ------------------------------------------------------------------ what there is to do
const BEAT := [0.40, 0.95, 1.50, 2.70, 3.25, 3.80]      # three and three
static func _do(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var at := func(p: Vector3) -> Vector3: return (z as Node3D).transform * p
	var asleep := func() -> bool: return float(host.get("sim_hour")) > 20.4 or float(host.get("sim_hour")) < 4.62
	# the board
	var b: Array = z.get_meta("board")
	var hung: Node3D = b[0]
	var mallet: Node3D = b[1]
	var rest: Transform3D = b[2]
	var top: Vector3 = b[3]
	var hit := Vector3(BOARD.x + 0.17 * BIG, BOARD.y - 0.01 * BIG, BOARD.z + 0.03)
	var held := Vector3(hit.x, hit.y - 0.40, hit.z + 0.002)      # where a hand is
	var st := {"t": -1.0, "n": 0, "a": 0.0, "v": 0.0}
	var wave: Dictionary = z.get_meta("wave")
	var cloth := Kit.new()
	cloth.ball("c.maro", Vector3.ZERO, 0.066, 12, 0.92)
	cloth.tube("m.rope", PackedVector3Array([Vector3(0.03, -0.058, 0.0), Vector3(0.0, -0.062, 0.03), Vector3(-0.03, -0.058, 0.0), Vector3(0.0, -0.062, -0.03), Vector3(0.03, -0.058, 0.0)]), 0.006, 5)
	var muffled: Node3D = z.mover("Muffled", cloth, rest)
	z.set_meta("week", func(wd: int, _h: float) -> void: muffled.visible = wd == 3)
	z.use(hit + Vector3(0.0, 0.06, 1.0), "Strike the board", func(_c: Dictionary) -> bool:
		if float(st["t"]) >= 0.0:
			return false
		if KIT.still(host):
			host.call("sound", "cloth", at.call(rest.origin), 0.3)
			host.call("toast", "Not today", "Somebody has tied a cloth round the mallet. One has the feeling of having been expected.", 6.0)
			return true
		st["t"] = 0.0
		st["n"] = 0
		return true, {"sub": "Three and three", "reach": 2.1, "toward": hit})
	z.tick(func(dt: float) -> void:
		var t: float = st["t"]
		if t >= 0.0:
			t += dt
			st["t"] = t
			var n: int = st["n"]
			if n < 6 and t >= float(BEAT[n]):
				st["n"] = n + 1
				st["v"] = float(st["v"]) + 0.10
				host.call("sound", "wood", at.call(hit), 1.0)
				if n == 5:
					wave["t"] = 0.0
			var a := 0.0      # how far back the mallet is
			if n < 6:
				var from: float = 0.0 if n == 0 else float(BEAT[n - 1])
				var u := clampf((t - from) / (float(BEAT[n]) - from), 0.0, 1.0)
				a = 0.80 * sin(PI * pow(u, 0.75))
			var pose := Transform3D(Basis(Vector3.RIGHT, a), held) * Transform3D(Basis.IDENTITY, Vector3(0, 0.40, 0))
			var w := smoothstep(0.0, 0.32, t) * (1.0 - smoothstep(4.05, 4.75, t))
			mallet.transform = Transform3D(Basis(rest.basis.get_rotation_quaternion().slerp(pose.basis.get_rotation_quaternion(), w)), rest.origin.lerp(pose.origin, w) + Vector3(0, 0, 0.5 * sin(PI * w)) * float(w < 1.0))
			if t > 5.6 and t - dt <= 5.6:
				var h: float = host.get("sim_hour")
				if h > 4.38 and h < 4.62:
					host.call("toast", "Half past four", "It is exactly the time for it. Somebody who had come in with a hand out for the mallet has put it back in a sleeve, and is looking at the lamps.", 8.0)
				else:
					host.call("toast", "Three and three", "Down the street the lamps come on, one after another, as far as the last. No door opens, and nobody says anything.\n\nPresently they go out again.", 8.0)
			if t > 6.0:
				st["t"] = -1.0
				mallet.transform = rest
		var g: float = st["a"]
		var v: float = st["v"]
		if absf(g) + absf(v) > 2e-4:
			v += (-6.1 * g - 0.55 * v) * minf(dt, 0.05)
			g += v * minf(dt, 0.05)
			st["a"] = g
			st["v"] = v
			hung.transform = Transform3D(Basis(Vector3.RIGHT, g), top))
	# the horn: far down, something comes round
	var c := within("c2")
	var horn := c * Vector3(CW - 0.18, 1.18, 2.35)
	z.use(c * Vector3(0.42, 1.4, 2.72), "Listen at the horn", func(_c: Dictionary) -> bool:
		host.call("sound", "clack", at.call(horn), 0.12)
		host.call("pass_time", 0.05, "Far down", "Something large comes round, and knocks, once. One waits with an ear in the brass. It knocks again, and three minutes have gone.\n\nThe stroke for it was on the wall before the sound was.", Callable())
		return true, {"sub": "It goes down into the rock", "reach": 1.9, "toward": horn})
	# whoever snores
	var f := within("c3")
	var breath: Dictionary = z.get_meta("breath")
	z.use(f * Vector3(-0.12, 1.3, 2.05), "Give the bed a push", func(_c: Dictionary) -> bool:
		breath["hold"] = 7.0
		host.call("sound", "cloth", at.call(f * Vector3(-0.9, 0.5, 2.6)), 0.4)
		host.call("toast", "A pause", "It stops. One hears the cells on either side, and the one overhead, lie quite still and hope.\n\nThen it begins again.", 8.0)
		return true, {"sub": "Gently", "reach": 1.8, "toward": f * Vector3(-0.85, 0.5, 2.35), "when": asleep})
	# the cold one
	var pl: Array = z.get_meta("pail")
	var pail: Node3D = pl[0]
	var hangs: Vector3 = pl[1]
	var q := Kit.new()
	var rows: Array = []
	for j in 9:
		var t := j / 8.0
		var row := PackedVector3Array()
		for i in 9:
			var u := i / 4.0 - 1.0
			row.append(Vector3(-0.16 - 0.30 * sqrt(t) + 0.02 * sin(i * 2.1 + j), -0.05 - 1.90 * t, u * (0.075 + 0.055 * t) + 0.012 * sin(j * 1.7 + i)))
		rows.append(row)
	q.sheet("water.fall", rows, false, 1.0, true)
	var gush: Node3D = z.mover("Gush", q, k.at(hangs))
	gush.visible = false
	var go := [-1.0]
	var cord := Vector3(COLD.x + 1.75, 1.10, COLD.y + 0.13)
	z.use(cord + Vector3(0.10, 0.25, 0.95), "Pull the cord", func(_c: Dictionary) -> bool:
		if float(go[0]) >= 0.0:
			return false
		go[0] = 0.0
		host.call("sound", "rope", at.call(cord), 0.5)
		return true, {"sub": "There is a pail over it", "reach": 2.0, "toward": cord})
	z.tick(func(dt: float) -> void:
		var t: float = go[0]
		if t < 0.0:
			return
		t += dt
		var was: float = go[0]
		go[0] = t if t < 4.2 else -1.0
		pail.transform = Transform3D(Basis(Vector3.BACK, 2.05 * smoothstep(0.10, 0.62, t) * (1.0 - smoothstep(1.9, 3.8, t))), hangs)
		gush.visible = t > 0.34 and t < 1.35
		gush.scale = Vector3(1.0, clampf((t - 0.34) / 0.52, 0.06, 1.0), 1.0 - 0.7 * smoothstep(0.95, 1.35, t))
		if t > 0.86 and was <= 0.86:
			host.call("sound", "splash", at.call(Vector3(COLD.x, 0.5, COLD.y)), 0.9)
			host.call("toast", "It is very cold", "A pailful, from higher than one would think.\n\nWhoever pulls the cord is not, as a rule, whoever stands under it.", 6.0))
	_drawers(z, host, at)
	# a bed that nobody lies in, and what its ceiling looks like from it
	var bed := Vector3(bay(FREE), 0, SA.y + 0.14)
	var over := lerpf(DREAM.x, DREAM.y, 0.5)
	z.lean(bed + Vector3(0, 1.1, 2.30), bed + Vector3(0, 0.80, 0.34), Vector3(bed.x, sag(SQ - over), SQ - over), "Lie down", "The ceiling over it has been painted", "The right way up",
		"Whoever lies here paints the piece of vault that they look at, with a brush on a cane. From the floor all twelve are upside down.", {"reach": 1.9, "toward": bed + Vector3(0, 0.5, 1.2), "id": "lie",
		"when": func() -> bool: return not bool(host.call("someone_near", z.transform * Transform3D(Basis.IDENTITY, bed + Vector3(0, 0.4, 1.0)), 0.6, 1.1))})
	z.use(Vector3(SA.x + 2.35, 1.2, SQ - 0.55), "Sit against the tiles", func(_c: Dictionary) -> bool:
		host.call("sound", "water", at.call(Vector3(SA.x + 1.0, 0.9, SQ)), 0.25)
		host.call("pass_time", 0.5, "Half an hour", "They are as warm as somebody's back, and behind them something goes by that is in no hurry.\n\nOne gets up again. Nobody has asked what is the matter with one.", Callable())
		return true, {"sub": "There is always room for one more", "reach": 2.0, "toward": Vector3(SA.x + 1.1, 0.70, SQ - 0.55)})


const PRESS := [      # row, column: what is in it
	[5, 7, "Orange peel", "Nine winters old. The healers say that it is coming along."],
	[6, 3, "Another drawer", "There is a smaller one in it, and in that one three cloves."],
	[4, 9, "A stone", "As big as a pea, in wool, with a name and a date. Whoever made it looks in on it in spring."],
	[7, 6, "Nothing at all", "It smells of mint."],
	[5, 1, "Spectacles", "Somebody has been looking for them since the thaw, in every drawer but this."],
	[4, 5, "Rhubarb root", "One shuts it again."],
	[7, 9, "A list", "Of what is in which drawer. It was drawn up before somebody rearranged them."],
	[6, 8, "Dried mulberries", "There were more of them this morning."],
	[5, 4, "Silk and a needle", "Forty threads, all cut to one length. The needle has been stuck through a slip that says: *Breathe out.*"],
]
static func _drawers(z: Variant, host: Node, at: Callable) -> void:
	var press := Transform3D(Basis(Vector3.UP, PI), Vector3(bay(6) - 0.55, 0, SB.y - 0.34))
	var d := Kit.new()
	d.bx("m.leaf.cel", -0.089, -0.0965, 0.0, 0.089, 0.0965, 0.013, 0.004)
	d.lathe_z("m.brass", Vector3(0, 0.002, 0.013), 0.011, 0.012, 9)
	for s: float in [-1.0, 1.0]:
		d.bx("m.leafn.cel", minf(s * 0.082, s * 0.074), -0.086, -0.26, maxf(s * 0.082, s * 0.074), 0.066, 0.0, 0.0, "s")
	d.flat("m.leafn.cel", box2(-0.075, -0.26, 0.075, 0.0), -0.020)      # (paper over whatever it is)
	d.bx("c.linen", -0.052, -0.020, -0.150, 0.050, -0.006, -0.035, 0.006)
	var out: Node3D = z.mover("Drawer", d, press)
	var g := Kit.new()
	g.bx("m.lack", -0.0888, -0.0963, 0.0, 0.0888, 0.0963, 0.0135, 0.0, "n")
	var gap: Node3D = z.mover("Drawer_gap", g, press)
	out.visible = false
	gap.visible = false
	var st := {"t": -1.0, "n": 0}
	var c := Vector3(bay(6) - 0.55, 1.15, SB.y - 0.80)
	z.use(c + Vector3(0, 0.15, -0.75), "Open a drawer", func(_c: Dictionary) -> bool:
		if float(st["t"]) >= 0.0:
			return false
		st["t"] = 0.0
		var q: Array = PRESS[int(st["n"]) % PRESS.size()]
		st["n"] = int(st["n"]) + 1
		var x := -1.045 + 0.19 * float(q[1]) + 0.095
		var y := 0.155 + 0.205 * float(q[0]) + 0.1025
		gap.transform = press * Transform3D(Basis.IDENTITY, Vector3(x, y, 0.4606))
		st["at"] = press * Transform3D(Basis.IDENTITY, Vector3(x, y, 0.4750))
		out.transform = st["at"]
		out.visible = true
		gap.visible = true
		host.call("sound", "wood", at.call(out.transform.origin), 0.28)
		host.call("toast", q[2], q[3], 6.5)
		return true, {"sub": "Ninety-nine of them, and no labels", "reach": 2.0, "toward": c})
	z.tick(func(dt: float) -> void:
		var t: float = st["t"]
		if t < 0.0:
			return
		t += dt
		st["t"] = t
		out.transform = (st["at"] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.19 * smoothstep(0.0, 0.45, t) * (1.0 - smoothstep(4.6, 5.0, t))))
		if t > 5.05:
			st["t"] = -1.0
			out.visible = false
			gap.visible = false
			host.call("sound", "latch", at.call(out.transform.origin), 0.22))


# ------------------------------------------------------------------ who lives here, and what is kept
static func places() -> Array:
	var sleep: Array = []
	for q: Array in [["c1", -0.98, 2.78, 0.385], ["c2", -0.98, 2.84, 0.385], ["c3", -0.96, 2.88, 0.385], ["c4", -1.0, 2.06, 0.385], ["c4", 1.0, 2.06, 0.385]]:
		var p := within(q[0]) * Vector3(q[1], 0, q[2])
		sleep.append([snappedf(p.x, 0.001), 0.0, snappedf(p.z, 0.001), 0.0 if p.z < 0.0 else 180.0])
	var mat := within("c6") * Vector3(-0.66, 0, 1.62)
	var sick: Array = []
	for i in 6:
		sick.append([snappedf(bay(i), 0.001), 0.0, snappedf(SA.y + 0.14 + 0.98, 0.001), 0.0])
	for i in 6:
		sick.append([snappedf(bay(i), 0.001), 0.0, snappedf(SB.y - 0.42 - 0.98, 0.001), 180.0])
	var basin: Array = []
	for j in 8:
		basin.append([snappedf(3.9 + 1.76 * j + 0.04 * (j % 3 - 1), 0.001), 0.0, snappedf(BA.y + 1.02, 0.001), 0.0])
	var pool: Array = []
	for q: Array in [[-1.0, [-0.5, -0.3, -0.1, 0.1, 0.3, 0.5]], [1.0, [-0.46, -0.33, -0.05, 0.12, 0.30, 0.48]]]:
		for t: float in q[1]:
			var a := shore(0.0, t)
			var c := shore(1.0, t)
			var e: float = q[0]
			var n := Vector2(2.0 * PH * t, e * PL).normalized()      # (away from the middle, across its edge)
			pool.append([snappedf((a.x + c.x) * 0.5, 0.001), LEVELS[1], snappedf(BQ + e * (a.y + c.y) * 0.5, 0.001), snappedf(fposmod(rad_to_deg(atan2(-n.x, n.y)), 360.0), 0.1)])
	return [
		{"id": "cel.sleep", "room": "cel.court", "name": "In one of the cells that stand open", "acts": ["SLEEP"], "work": "", "pose": "lie", "h": 0.385, "at": sleep},
		{"id": "cel.mat", "room": "c6", "name": "A mat, and a blanket", "acts": ["SLEEP"], "work": "", "pose": "lie", "h": 0.03, "at": [[snappedf(mat.x, 0.001), 0.0, snappedf(mat.z, 0.001), 180.0]]},
		{"id": "cel.beds", "room": "cel.sick", "name": "One of twelve beds", "acts": ["SICK"], "work": "", "pose": "lie", "h": 0.385, "at": sick},
		{"id": "cel.heal", "room": "cel.sick", "name": "The healers", "acts": ["WORK"], "work": "mend", "pose": "stand", "h": 0.0, "at": [[-4.95, 0.0, 15.55, 180.0], [-3.75, 0.0, 15.55, 180.0], [-4.74, 0.0, 20.05, 180.0]]},
		{"id": "cel.basin", "room": "cel.bath", "name": "At a basin", "acts": ["WASH"], "work": "", "pose": "sit", "h": 0.29, "at": basin},
		{"id": "cel.pool", "room": "cel.bath", "name": "In the water", "acts": ["WASH"], "work": "", "pose": "cushion", "h": 0.0, "at": pool},
		{"id": "cel.dry", "room": "cel.bath", "name": "Until one is dry", "acts": ["WASH"], "work": "", "pose": "sit", "h": 0.45, "at": [[19.0, 0.0, 21.14, 0.0], [23.0, 0.0, 21.14, 0.0], [6.2, 0.0, 15.41, 0.0], [5.0, 0.0, 16.75, 180.0]]},
		{"id": "cel.warm", "room": "cel.sick", "name": "Against the warm wall", "acts": ["REST"], "work": "", "pose": "sit", "h": 0.45, "at": [[-28.68, 0.0, 14.75, 90.0], [-28.68, 0.0, 15.45, 90.0], [-28.68, 0.0, 16.05, 90.0], [-28.68, 0.0, 17.30, 90.0]]},
		{"id": "cel.wait", "room": "cel.cross", "name": "Where one waits", "acts": ["REST"], "work": "", "pose": "sit", "h": 0.47, "at": [[-1.02, 0.0, 21.14, 0.0], [0.24, 0.0, 21.14, 0.0]]},
		{"id": "cel.bench", "room": "cel.lobby", "name": "On the bench by the board", "acts": ["REST"], "work": "", "pose": "sit", "h": 0.455, "at": [[-31.75, 0.0, -3.76, 180.0], [-33.15, 0.0, 3.76, 0.0]]},
	]


static func stores() -> Array:
	return [{"id": "cel.oil", "room": "cel.lobby", "kind": "jar", "good": "lamp_oil", "kg": 60.0, "m3": 0.072, "p": [LX0 + 0.92, 0.455, 3.78], "n": 3}]

extends RefCounted
## X. THE DEEP (PLAN.md, section 10): what lies under the house. Down the inside of the ninth vat, along a cave passage where nothing echoes and each lamp is smaller
## than the last, to a round cavern under the temple's idol. Its one image: a black ball of thorns with a grin, as large as a house, that hangs over a pit in the
## middle of a white ring; and eight great shadows of its thorns, each in another colour, that go round the walls. Its one light: the eight lenses of the ring.
## Everything upstairs is a drawing of this.
## Axes: the middle of the pit, on the floor of the rim. An angle goes from +x (east) toward +z (south). One walks against the hand: the pit on one's left.
##   dee.vat    the stair inside the ninth vat (it comes out at y 30, which is the floor of the house of vats, on the vat's east side)
##   dee.quiet  the passage: stolen carpets, lamps that shrink, the threads of everybody who sleeps here
##   dee.bed    the cavern: the rim, the pit, the Guest (krator/creature/nightmare_urchin.gd), the ring and the horn (bn_ancient.gd)
##   dee.still  where what comes up the horn is caught, and what is done with it
##   flags      guest.gone (the prism is in the ninth socket: PLAN.md says what that does upstairs), deep.eyes (one has looked it in the eyes)

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const Crag := preload("res://black_ninth/bn_crag.gd")
const Beds := preload("res://black_ninth/bn_beds.gd")
const Highlight := preload("res://krator/interact/khighlight.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const BnPlan := preload("res://black_ninth/bn_plan.gd")
const Ancient := preload("res://black_ninth/bn_ancient.gd")
const Urchin := preload("res://krator/creature/nightmare_urchin.gd")
const Glass := preload("res://black_ninth/bn_glass.gd")
const KEYS := ["rock.deep", "stone.deep", "lime.dip", "stain.dip", "stain.drip", "water.deep", "anc.horn", "anc.mouth", "void", "n.tar", "n.plank", "n.beam", "n.iron", "n.iron2", "n.rope", "n.ropek", "n.lime", "n.flag", "n.stone", "n.pale", "n.wax", "n.brz", "n.giltb", "c.rug", "c.rugt", "c.rugn", "c.saf", "c.khal", "c.black", "c.wool", "obs", "flame", "g.ember", "g.oil"]

const MID := Vector3(0, 4.0, 0)         # the middle of the Guest
const BALL := 2.6
const RIM := 9.6                        # where the floor ends
const WALL := 17.0
const POOL := -11.4
const LOW := 22.0                       # degrees: where the ring hangs low, and the iron platform under it
const DECK := 5.67                      # its floor: one looks over the ring, down into the empty place when that comes by, and past it into what is behind it
const HANDS := 6.07                     # how high the ring goes by there
const VAT := Vector2(-37.5, 23.0)
const VAT_R := 2.3
const VAT_TOP := 30.0
const DOWN := 9.0                       # how far the Quiet comes down
const WARM := Color(1.0, 0.66, 0.34)
const HALF := 1.95                      # half the Quiet's width, rock to rock
const COMBS := [4.6, 9.6, 14.6, 19.4]   # metres along it
const SCREEN := Vector3(-12.11, 0.0, 5.14)      # the middle of the carpet that hangs across its mouth
const LINE := [[-35.6, 23.05], [-34.0, 22.6], [-31.0, 21.4], [-27.3, 18.9], [-24.5, 15.6], [-22.2, 12.7], [-18.9, 9.75], [-15.7, 7.45], [-14.3, 6.55]]      # its middle

const DREAMS := [
	"A kitchen with a blue door. Somebody has left the milk on.",
	"You are late for a school that burned down.",
	"A yak explains something, patiently, for the third time.",
	"All your teeth are in your hand. They are somebody else's.",
	"The tower has ten floors. It has always had ten floors.",
	"Your mother says your name. You did not know that it was said like that.",
	"You are at the gate with a coin in your mouth, and it is raining upward.",
	"There is a room in your own house that you have never found. A lamp is on in it.",
	"Nothing. It is very comfortable.",
]

const HEAP := [[-7.0, 0.045, 12.4, -5.5, 0.62, 14.1], [-5.52, 0.03, 13.5, -4.84, 0.95, 14.22], [-7.62, 0.20, 13.88, -6.98, 1.82, 14.80]]      # (the needles, the basket, the broom)
const LINES := {"stools": ["Stool0", "Stool1"]}      # (they move: no box finds them)
const NOTES := [
	{"kind": "look", "id": "guest", "name": "No. 1", "say": "Say good evening", "sub": "It was here before the house", "at": [Vector3(-10.5, 1.4, 6.3), Vector3(-1.5, 1.4, 12.6), Vector3(12.0, 1.4, -5.5), Vector3(0.5, 1.4, -12.6), Vector3(-12.4, 1.4, -4.2)], "toward": Vector3(0, 4.0, 0), "reach": 4.2, "view": true, "till": "guest.gone",
		"each": [[-2.6, 1.4, -2.6, 2.6, 6.6, 2.6], [-2.6, 1.4, -2.6, 2.6, 6.6, 2.6], [-2.6, 1.4, -2.6, 2.6, 6.6, 2.6], [-2.6, 1.4, -2.6, 2.6, 6.6, 2.6], [-2.6, 1.4, -2.6, 2.6, 6.6, 2.6]],
		"text": "*No. 1.* It was here before the house, and it has a book of its own; I had given its number to three other things before anybody mentioned it. There is no column for it. I have put it under furniture.\n\nIt cannot turn round. It does not need to. It is not tied, and it is not in pain; I asked. It is bored, and very fond of company."},
	{"kind": "look", "id": "left", "name": "No. 1", "say": "Look down", "sub": "One can see the bottom", "at": [Vector3(-10.7, 1.0, 5.0), Vector3(0.5, 1.0, 11.8), Vector3(11.4, 1.0, -5.0)], "toward": Vector3(0, -8.0, 0), "reach": 3.4, "view": true, "after": "guest.gone",
		"each": [[-6, -11.5, -6, 6, -11.2, 6], [-6, -11.5, -6, 6, -11.2, 6], [-6, -11.5, -6, 6, -11.2, 6]],
		"text": "It is water. There are a great many pins in it, and they are going, like sugar.\n\n*No. 1* has been struck out in the book. It does not say by whom. It is my hand."},
	{"kind": "look", "id": "hand", "name": "Its hand", "say": "Look at the hand", "sub": "Somebody has brought it tea", "p": Vector3(2.7, 0.9, 13.9), "toward": Vector3(4.4, 0.6, 12.0), "reach": 2.8, "box": [2.2, 0.0, 10.2, 6.6, 1.5, 13.6], "till": "guest.gone",
		"text": "*No. 2.* Its hand. It likes to have somewhere to put it. The old man sweeps round the fingers, and it lifts them for him one at a time.\n\nThe tea is changed every morning. It has never been drunk, and it has never been refused."},
	{"kind": "look", "id": "ring", "name": "The ring", "say": "Look at the ring", "sub": "There is no name on it, no flower and no join", "at": [Vector3(8.0, 1.6, 11.0), Vector3(-9.5, 1.6, 9.0)], "toward": Vector3(4.5, 8.0, 3.0), "reach": 3.2, "view": true, "each": [[-8, 6.0, -8, 10, 10.4, 8], [-8, 6.0, -8, 10, 10.4, 8]],
		"text": "*No. 3.* They did not make it, and they will tell you so, which is how one knows that it frightens them. It hangs from nothing.\n\nEight lights, and what stands in all eight of them at once is black. He fell down a well and saw this. Everything upstairs is a drawing of it."},
	{"kind": "look", "id": "ninth", "name": "The ninth", "say": "Wait for the ninth", "sub": "Eight have a glass in them", "p": Vector3(8.1, 1.45, 8.3), "toward": Vector3(8.8, 6.1, 3.55), "reach": 2.4, "box": [8.0, 5.2, 2.6, 9.9, 6.9, 4.6], "till": "guest.gone",
		"text": "A three-sided hole, a foot to each side, and lined with something like wax. Its edge has been dusted until it shines. When it comes to this side the whole ring rests, for as long as one takes to sit down and get up again, and then goes on. Nobody has told it to.\n\nHe has what fits it. He keeps it at the other end of the house, as far from here as there is house, and looks at it in the mornings."},
	{"kind": "look", "id": "pool", "name": "What runs uphill", "say": "Look down", "sub": "Eight shadows, one upon another", "at": [Vector3(-10.4, 1.0, 4.4), Vector3(10.6, 1.0, -3.6)], "toward": Vector3(0, -9.5, 0), "reach": 2.0, "view": true, "each": [[-2.4, -11.4, -2.4, 2.4, -7.5, 2.4], [-2.4, -11.4, -2.4, 2.4, -7.5, 2.4]], "till": "guest.gone",
		"text": "*No. 15.* Where all eight of its shadows lie together the dark is thick enough to run, and it runs up. I was told that it can do so because it is not a liquid. I was told by somebody else that it is not a shadow either."},
	{"kind": "look", "id": "pins", "name": "Eleven baskets a year", "say": "Look at the heap", "sub": "It sheds", "p": Vector3(-5.8, 0.5, 12.55), "toward": Vector3(-6.0, 0.2, 13.3), "reach": 2.2, "boxes": HEAP, "till": "guest.gone",
		"text": "*No. 4.* He is down here too, with the same broom. One had wondered what there was to sweep.\n\nThey do not go blunt. One has met them upstairs: in the table that is the Sultanate, in the beads, in a turban or two. Nobody has asked me to count these, and I have been careful not to."},
	{"kind": "look", "id": "pins2", "name": "Eleven baskets a year", "say": "Look at the heap", "sub": "It has stopped", "p": Vector3(-5.8, 0.5, 12.55), "toward": Vector3(-6.0, 0.2, 13.3), "reach": 2.2, "boxes": HEAP, "after": "guest.gone",
		"text": "They still look like needles. If one takes hold of one there is a black line on one's fingers, and that is all.\n\nHe has left the broom leaning here. I do not think that he has ever put it down before without knowing where."},
	{"kind": "look", "id": "stools", "name": "Two stools", "say": "Look at the stools", "sub": "They have one leg each", "p": Vector3(-10.4, 0.6, 9.0), "toward": Vector3(-11.1, 0.35, 9.5), "reach": 2.2, "box": [-12.3, 0.045, 7.6, -9.9, 0.56, 11.1],
		"text": "*No. 14.* Whoever sits on one is awake. They are chosen because they snore: a man who snores hums all through his watch, and as long as there are two of them humming nobody is asleep.\n\nIf it stops you should go upstairs. You need not run. It would be rude."},
	{"kind": "look", "id": "rope", "name": "The end of a rope", "say": "Look at the rope", "sub": "It stops a hand above the floor", "p": Vector3(-9.9, 1.2, -10.6), "toward": Vector3(-9.9, 1.4, -9.9), "reach": 2.2, "box": [-10.3, 0.03, -10.3, -9.5, 2.6, -9.5],
		"text": "It comes down out of the dark, from the pillar behind the temple, and nobody has written down how long it is.\n\nThere is the mark of a shoe on the wall, higher than one would think. He says that he takes the stairs."},
	{"kind": "look", "id": "threads", "name": "The threads", "say": "Look at the threads", "sub": "All one way", "p": Vector3(-26.6, 6.1, 17.9), "toward": Vector3(-27.9, 6.3, 17.4), "reach": 2.4, "view": true,
		"text": "Everybody who sleeps in this house has one tied to a toe on the first night, so that the dream finds its way down. One is told that it is for the draught.\n\nThis one is mine. I know the knot. It has not moved for eleven years, and one gets used to it."},
	{"kind": "look", "id": "quiet", "name": "The Quiet", "say": "Listen", "sub": "Forty-one carpets, from eleven caravans", "p": Vector3(-33.6, 9.6, 22.6), "toward": Vector3(-29.0, 8.6, 20.2), "reach": 2.0, "view": true,
		"text": "*No. 408.* They are here so that one does not hear oneself coming. Each lamp is smaller than the one before it, and the ninth has never been lit.\n\nWhen I was first sent down I thought that it was a very long way. It is only the lamps."},
	{"kind": "look", "id": "strokes", "name": "No. 17", "say": "Look at the strokes", "sub": "One down, one up", "p": Vector3(-36.42, 21.1, 24.04), "toward": Vector3(-35.9, 21.15, 24.65), "reach": 1.9, "box": [-37.6, 20.2, 23.1, -35.1, 22.2, 25.4],
		"text": "Whoever goes down to be dipped makes a stroke down, and whoever comes up again puts one up beside it. Sixty-one have gone down. Three have nothing beside them.\n\nThat leaves fifty-eight. I have counted the ones that go up four times. There are fifty-nine."},
	{"kind": "look", "id": "vat", "name": "The ninth vat", "say": "Look up", "sub": "It is a long way for a vat", "p": Vector3(-36.4, 9.9, 22.6), "toward": Vector3(-37.5, 16.0, 23.0), "reach": 1.9, "view": true, "box": [-39.4, 12.0, 21.0, -35.6, 29.0, 25.0],
		"text": "*No. 407.* Eight vats, and one more. The eight are full. This one has never had anything in it but a stair, and in all these years nobody has put a hand in to see."},
	{"kind": "look", "id": "mouth", "name": "The horn", "say": "Look at the horn", "sub": "It came up by itself, the whole way", "p": Vector3(20.9, 1.3, -2.4), "toward": Vector3(19.85, 1.3, -3.0), "reach": 2.2, "box": [19.3, 0.0, -4.3, 20.4, 3.4, -1.8], "till": "guest.gone",
		"text": "*No. 5.* An ordinary black is eight dyes. For a coat that is not seen, there is a ninth dip, and this is what it is dipped in.\n\nIt does not wash off. Whoever wears it does not dream, and after a time one finds it hard to say who was wearing it."},
	{"kind": "look", "id": "clear", "name": "The horn", "say": "Look at the horn", "sub": "It runs clear", "p": Vector3(20.9, 1.3, -2.4), "toward": Vector3(19.85, 1.3, -3.0), "reach": 2.2, "box": [19.3, 0.0, -4.3, 20.4, 3.4, -1.8], "after": "guest.gone",
		"text": "Water. It still comes up by itself. I suppose that nobody has told it."},
	{"kind": "look", "id": "screen", "name": "The forty-second", "say": "Look at the carpet", "sub": "It hangs across the way", "p": Vector3(-13.55, 1.45, 6.05), "toward": Vector3(-12.11, 1.6, 5.14), "reach": 2.2, "box": [-13.2, 0.0, 3.5, -11.0, 4.5, 6.8],
		"text": "*No. 18.* It is not there for the draught. Whoever came out of the Quiet used to have all of it before him at once, and two had to be carried up again.\n\nNow one sees the colours on the wall first, and what goes round in them, and has thought of something to say before one is past the end of it."},
	{"kind": "look", "id": "white", "name": "One that is white", "say": "Look at the white one", "sub": "It goes no farther than this", "p": Vector3(-27.55, 7.30, 18.20), "toward": Vector3(-28.05, 7.36, 17.86), "reach": 1.9, "box": [-28.16, 7.26, 17.75, -27.94, 7.48, 17.97],
		"text": "Two hundred and thirty-six are black, and go to it. One is white, and goes as far as here, and has a bell on the end.\n\nI followed it upstairs once, as far as one may. It is the only one of them that is not tied to a toe. It is tied to a finger."},
	{"kind": "look", "id": "coats", "name": "Eight coats", "say": "Look at the coats", "sub": "Or at the wall", "p": Vector3(25.2, 1.3, 0.0), "toward": Vector3(26.5, 1.3, 0.0), "reach": 2.6, "box": [26.0, 0.3, -3.9, 26.6, 2.2, 3.2],
		"text": "*No. 6 to No. 13.* Eight coats. The pegs are on the wall and the coats are on the pegs. I touched one, to be certain. It was a coat.\n\nThey have hung over nine flames for as long as I have come here, a hand away, and are not even warm. The ninth is still white. There is a name in the collar."},
]
const HINTS := {
	"Look it in the eyes": {"sub": "It would be polite", "name": "Its eyes", "box": [-2.4, 1.6, -2.4, 2.4, 6.4, 2.4]},
	"Push it back": {"sub": "It gives a little, like a boat", "name": "The ring", "box": [8.0, 5.2, 2.6, 9.9, 6.9, 4.6]},
	"Set the prism in the ninth": {"sub": "It has begun to turn faster", "name": "The ninth", "box": [8.0, 5.2, 2.6, 9.9, 6.9, 4.6]},
	"Climb the ladder": {"sub": "Somebody comes up here with a cloth", "name": "The ladder", "round": [0.35, 1.2, 3.4]},
	"Climb down": {"sub": "", "name": "The ladder", "round": [0.35, 1.0, 0.8]},
	"Touch a thread": {"sub": "One is loose enough", "name": "A thread", "view": true},
	"Ring it": {"sub": "It is no larger than a thumb", "name": "A bell", "round": [0.12, 0.20, 0.11]},
	"Fill a phial": {"sub": "There are empty ones on the shelf", "name": "The trough", "box": [19.3, 0.0, -4.3, 20.5, 0.9, -1.8]},
	"Drink": {"sub": "It is very cold", "name": "The trough", "box": [19.3, 0.0, -4.3, 20.5, 0.9, -1.8]},
}
const LIES := [
	["quill", -8.700, 0.030, 9.200, 35.0, "It is still warm", 1],
	["quill", 7.589, 0.031, 12.889, 160.0, "As long as a finger", 1],
	["quill", 13.600, 0.033, -4.400, 250.0, "It would go through a boot", 1],
	["quill", -13.400, 0.029, -3.000, 80.0, "Somebody missed one", 1],
	["ninth", 24.950, 0.955, -4.380, 20.0, "It has a seal on it, and no label", 1],
	["cup", 6.750, 0.031, 11.550, 10.0, "The tea has gone cold", 1],
]
const HOLDS := [
	{"is": "press", "id": "deep.press", "p": Vector3(22.6, 0.0, 4.25), "yaw": 180.0, "w": 1.1, "d": 0.5, "h": 1.7, "name": "The dyer's cupboard", "sub": "The left door sticks", "says": "*No. 16.* Gloves, wax, thread, and somebody's lunch.",
		"in": [{"name": "Upper shelf", "sub": "Sealed, all of them", "says": "They are kept away from the light, though it was explained to me that it makes no difference.", "with": [["ninth", 3], "cure"]},
			{"name": "Lower shelf", "sub": "Swept up, sorted by length", "says": "The longest are for turbans.", "with": [["quill", 6], "needles"]},
			{"name": "On the floor of it", "sub": "Wrapped in a cloth", "says": "Yak and onion.", "with": [["dumpling", 2], "candle"]}]},
]


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func pol(a: float, r: float, y := 0.0) -> Vector3:
	return Vector3(cos(a) * r, y, sin(a) * r)


static func materials(m: Object) -> void:
	if not (m.get("added") as Dictionary).has("rock.deep"):      # a calm stone, so that what is thrown on it is seen: nothing in it but the marks of water
		m.call("add", "rock.deep", BnMats.rock(m, "stone.chiselled", {"tile": 5.2, "tint": Vector3(0.30, 0.285, 0.275), "worn": 0.55, "wet": 0.95, "rime": 0.0, "rough_mul": 0.80, "nscale": 1.05}))
		m.call("add", "stone.deep", BnMats.rock(m, "stone.chiselled", {"tile": 2.6, "tint": Vector3(0.54, 0.52, 0.48), "worn": 0.1, "wet": 0.0, "rime": 0.0, "rough_mul": 0.90, "nscale": 1.0}))
	BnMats.variant(m, "water", "water.deep", {"drop": Vector4(0.0, 0.0, 7.0, 0.05), "deep": Vector3(0.0010, 0.0009, 0.0014), "ripple": 0.010, "scale": 0.6, "flow": 0.02, "rough": 0.02})
	for q: Array in [["anc.horn", Vector4(-9.3, 1.5, 0.0, 1.0)], ["anc.mouth", Vector4(1.36, 0.45, 0.0, 1.0)]]:
		if not (m.get("added") as Dictionary).has(q[0]):
			var s := ShaderMaterial.new()
			s.shader = load("res://black_ninth/shaders/bn_ancient.gdshader")
			s.set_shader_parameter("stain", q[1])
			m.call("add", q[0], {"mat": s, "gi": Color(0.55, 0.52, 0.46)})
	# (the last room: three of its walls are as dark as forty years of it have made them. The fourth is limed every spring, so that the coats can be found)
	BnMats.variant(m, "n.lime", "lime.dip", {"tint": "4e463f", "gain": 1.20, "macro_k": 0.55})
	Beds.stain(m, "stain.dip", {"col": Vector3(0.0022, 0.0018, 0.0026), "r0": 0.42, "r1": 1.55, "k": 0.94, "rough": 0.10})
	Beds.stain(m, "stain.drip", {"col": Vector3(0.0022, 0.0018, 0.0026), "r0": 0.0, "r1": 0.34, "k": 0.96, "rough": 0.08})
	if not (m.get("added") as Dictionary).has("void"):
		var s := ShaderMaterial.new()
		s.shader = load("res://black_ninth/shaders/bn_void.gdshader")
		m.call("add", "void", {"mat": s, "gi": Color(0, 0, 0)})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	k.apart = [Kit.span(Vector3(-80.0, -60.0, -60.0), Vector3(-35.15, 60.0, 60.0)), Kit.span(Vector3(-35.15, -60.0, -60.0), Vector3(-14.1, 60.0, 60.0)), Kit.span(Vector3(-14.1, -60.0, -60.0), Vector3(17.82, 60.0, 60.0)), Kit.span(Vector3(17.82, -60.0, -60.0), Vector3(80.0, 60.0, 60.0))]      # (the way down, the Quiet, the bed, the ninth dip)
	z.set_meta("start", [W(-14.7, 0.1, 6.85), -58.0])
	_bed(z, k)
	_spikes(k)
	_way_in(z, k)
	_quiet(z, k)
	_screen(z, k)
	_still(z, k)
	_horn(z, k)
	_deck(z, k)
	_about(z, k)
	_light(z)
	_guest(z, k)


# ------------------------------------------------------------------ the cavern
## where the floor ends: not a circle, but near enough
static func edge(a: float) -> float:
	return RIM + 0.20 * sin(a * 3.0 + 1.0) + 0.13 * sin(a * 7.0 + 2.2) + 0.06 * sin(a * 16.0 + 0.4)


## [r, y, how rough] from the bottom of the pit up over the rim and the wall to the middle of the roof
const HUM := [Vector3(-10.6, 0.0, 10.04), Vector3(-11.66, 0.0, 8.79)]      # (where the two who hum sit, and which way: the residents' plan takes it from here)
const HUM_YAW := [2.42, 2.02]
const PROF := [[8.3, -12.7, 0.3], [9.1, -11.6, 0.6], [9.6, -9.6, 0.9], [10.0, -7.4, 1.0], [10.35, -5.0, 1.0], [10.5, -2.9, 0.9], [10.3, -1.4, 0.7], [9.95, -0.55, 0.35], [9.66, -0.12, 0.08], [9.78, 0.0, 0.02], [10.5, 0.0, 0.05], [15.0, 0.0, 0.05],
	[15.9, 0.18, 0.2], [16.5, 0.85, 0.6], [16.95, 2.1, 1.1], [17.3, 4.2, 1.4], [17.3, 6.8, 1.5], [16.9, 9.4, 1.6], [15.9, 12.2, 1.8], [14.2, 14.8, 2.1], [11.8, 17.0, 2.4], [8.8, 18.7, 2.6], [5.2, 19.8, 2.6], [2.0, 20.3, 2.4], [0.05, 20.4, 2.2]]

static func _bed(z: Node3D, k: Kit) -> void:
	# the line of it, evenly
	var pts: Array = []
	for j in PROF.size() - 1:
		var A: Array = PROF[j]
		var B: Array = PROF[j + 1]
		var d := V(A[0], A[1]).distance_to(V(B[0], B[1]))
		var n := maxi(1, roundi(d / 0.46))
		for i in n:
			var t := float(i) / n
			pts.append([lerpf(A[0], B[0], t), lerpf(A[1], B[1], t), lerpf(A[2], B[2], t)])
	pts.append(PROF[PROF.size() - 1])
	var o := {"amp": 1.0, "size": 6.5, "seed": 31, "strata": 1.3}
	var N := 208
	var rows: Array = []
	var near := PackedFloat32Array()      # how near the wall comes at the height of a person
	near.resize(N + 1)
	near.fill(WALL)
	for j in pts.size():
		var q: Array = pts[j]
		var a0: Array = pts[maxi(j - 1, 0)]
		var a1: Array = pts[mini(j + 1, pts.size() - 1)]
		var T := (V(a1[0], a1[1]) - V(a0[0], a0[1])).normalized()
		var row := PackedVector3Array()
		for c in N + 1:
			var a := TAU * (c % N) / N
			var w := exp(-pow((float(q[0]) - RIM) / 1.3, 2.0)) * smoothstep(-6.0, -1.0, q[1]) * (1.0 if float(q[1]) < 0.3 else 0.0)
			var r: float = float(q[0]) + (edge(a) - RIM) * w
			var p := pol(a, r, q[1])
			var calm := 1.0
			for g: Array in [[deg_to_rad(153.5), 0.17], [0.0, 0.13]]:      # (it is smooth where somebody has cut a way through)
				calm = minf(calm, 1.0 - 0.85 * exp(-pow(wrapf(a - float(g[0]), -PI, PI) / float(g[1]), 4.0)) * smoothstep(5.0, 3.2, q[1]) * smoothstep(12.0, 15.0, q[0]))
			var h := Crag.out(p, o) * float(q[2]) * calm
			p += pol(a, -T.y * h, T.x * h)
			if float(q[1]) > 0.3 and float(q[1]) < 3.0:
				near[c] = minf(near[c], V(p.x, p.z).length())
			row.append(p)
		rows.append(row)
	var L := _at(_len() - 1.0).origin
	Crag._grid(k, "rock.deep", rows, Vector3.RIGHT, Vector3.ZERO,
		[[W(L.x, 1.85, L.z), W(1.75, 1.75, 1.55)], [W(16.6, 1.36, 0.0), W(1.2, 1.29, 1.1)], [W(16.8, 3.1, -2.97), W(1.5, 0.45, 0.48)]])
	# (and under the floor before both ways in another one: where the rock is cut away the floor must not go with it, and for a while it did)
	k.flat("rock.deep", PackedVector2Array([V(-16.2, 4.9), V(-12.8, 4.9), V(-12.8, 8.4), V(-16.2, 8.4)]), -0.012)
	k.flat("rock.deep", PackedVector2Array([V(15.0, -1.3), V(16.4, -1.3), V(16.4, 1.3), V(15.0, 1.3)]), -0.006)
	# the way to the Dip is kerbed with dressed stone where it goes through the rock
	for s: float in [-1.0, 1.0]:
		k.bx("n.stone", 15.2, -0.05, minf(s * 1.02, s * 1.30), 16.4, 0.50, maxf(s * 1.02, s * 1.30), 0.04, "b")
		k.sol_box(15.5, 0.0, minf(s * 1.02, s * 1.9), 17.4, 3.2, maxf(s * 1.02, s * 1.9))
		k.sol_box(15.2, 0.0, minf(s * 1.02, s * 1.30), 15.5, 0.5, maxf(s * 1.02, s * 1.30))
	# what holds one up, and in
	var S := 52
	for j in S:
		var a0 := TAU * j / S
		var a1 := TAU * (j + 1) / S
		var e0 := edge(a0)
		var e1 := edge(a1)
		k.sol_floor(PackedVector2Array([V(cos(a0), sin(a0)) * e0, V(cos(a0), sin(a0)) * (WALL + 0.6), V(cos(a1), sin(a1)) * (WALL + 0.6), V(cos(a1), sin(a1)) * e1]), 0.0, 0.7)
		var am := (a0 + a1) * 0.5
		if absf(wrapf(am - deg_to_rad(153.5), -PI, PI)) < 0.15 or absf(wrapf(am, -PI, PI)) < 0.09:
			continue
		var r := WALL
		for c in range(int(floorf(float(j) / S * N)), int(ceilf(float(j + 1) / S * N)) + 1):
			r = minf(r, near[c % N])
		var h := PackedVector3Array()
		for a: float in [a0, a1]:
			for rr: float in [r - 0.05, WALL + 1.4]:
				h.append(pol(a, rr, 0.0))
				h.append(pol(a, rr, 3.4))
		k.sol_hull(h)
	# the pool: it is still, and so everything over it is in it once more. (A second camera under the water, bn_glass.gd's, that looks only while somebody stands where he
	# can see down to it)
	var g := Glass.hang(z, "Pool", Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)), W(0, POOL, 0)), [Rect2(-9.6, -9.6, 19.2, 19.2)], {"shader": "res://black_ninth/shaders/bn_pool.gdshader",
		"px": Vector2i(720, 720), "far": 40.0, "from": 24.0, "also": Glass.HIM, "fades": true, "when": func() -> bool:
			var e := _cam(z).origin
			return V(e.x, e.z).length() < 12.6 and e.y > POOL})
	var pm: ShaderMaterial = g["mat"]
	pm.set_shader_parameter("least", 0.24)      # (one looks almost straight down at it: honest water would give back a fortieth)
	pm.set_shader_parameter("reach", 14.0)
	z.set_meta("glass", func() -> bool:      # (whoever leans over the rim is down there too, looking up)
		var e := _cam(z).origin
		return V(e.x, e.z).length() < 12.6 and e.y > -2.0 and e.y < 9.0)
	var sk := SurfaceTool.new()
	sk.begin(Mesh.PRIMITIVE_TRIANGLES)
	sk.set_normal(Vector3.UP)
	for j in 64:
		for q: Vector3 in [Vector3.ZERO, pol(TAU * j / 64.0, 9.6), pol(TAU * (j + 1) / 64.0, 9.6)]:
			sk.set_uv(V(q.x, -q.z))
			sk.add_vertex(q)
	var pool := MeshInstance3D.new()
	pool.name = "PoolSkin"
	pool.mesh = sk.commit()
	pool.material_override = pm
	pool.position = W(0, POOL, 0)
	pool.layers = z.call("layers")
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pool.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(pool)
	z.set_meta("pool", pm)
	# white stones along the edge, and every ninth of them is not
	for j in 81:
		var a := TAU * j / 81.0 + 0.012 * sin(j * 5.1)
		var nm := Crag.boulder(k, 0.075 + 0.02 * (j % 3), j % 3, "obs" if j % 9 == 8 else "stone.deep", 0.62)
		k.put(nm, Transform3D(Basis(Vector3.UP, j * 2.4), pol(a, edge(a) + 0.42 + 0.05 * sin(j * 3.7), -0.02)))


## the stone hangs and stands in points, and all of them lean toward it
static func _spikes(k: Kit) -> void:
	for v in 3:
		var p := k.part("spike%d" % v, 0.0)
		var pts := PackedVector3Array()
		var rr: Array = []
		var h: float = [2.6, 1.7, 3.6][v]
		for i in 11:
			var y := i / 10.0
			pts.append(W(-0.42 * h * y * y + 0.03 * sin(y * 9.0 + v), -h * y, 0.03 * sin(y * 7.0 + v * 2.0)))
			rr.append((0.30 - 0.03 * v) * pow(1.0 - y, 0.8) * (1.0 + 0.13 * sin(y * 17.0 + v)) + 0.012)
		p.tube("rock.deep", pts, rr, 9, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 909
	for j in 74:
		var a := rng.randf() * TAU
		var r := rng.randf_range(6.5, 15.2)
		if absf(r - 14.0) < 1.6 and absf(wrapf(a + 2.356, -PI, PI)) < 0.12:
			continue      # (the rope)
		var y := 0.0
		for i in PROF.size() - 1:
			if float(PROF[i][1]) > 9.0 and float(PROF[i + 1][0]) <= r and float(PROF[i][0]) >= r:
				y = lerpf(PROF[i][1], PROF[i + 1][1], (float(PROF[i][0]) - r) / maxf(0.01, float(PROF[i][0]) - float(PROF[i + 1][0])))
		if y < 9.0:
			continue
		var s := rng.randf_range(0.55, 1.25)
		k.put("spike%d" % (j % 3), Transform3D(Basis(Vector3.UP, -a).scaled(Vector3(s, s * rng.randf_range(0.8, 1.3), s)), pol(a, r, y - 0.5)))
	for j in 26:      # and on the floor, along the wall
		var a := TAU * (j + rng.randf_range(-0.3, 0.3)) / 26.0
		if absf(wrapf(a - deg_to_rad(153.5), -PI, PI)) < 0.24 or absf(wrapf(a, -PI, PI)) < 0.30 or absf(wrapf(a - deg_to_rad(114.0), -PI, PI)) < 0.12:
			continue
		var s := rng.randf_range(0.30, 0.62)
		var T := Transform3D(Basis(Vector3.UP, -a) * Basis(Vector3(1, 0, 0), PI) * Basis.from_scale(Vector3(s, s, s)), pol(a, rng.randf_range(15.6, 16.3), -0.05))
		k.put("spike%d" % (j % 3), T)
		k.push(T)
		var h: float = [2.6, 1.7, 3.6][j % 3]
		var body := PackedVector3Array()
		for y: float in [0.0, 0.45, 0.9]:
			var r := (0.30 - 0.03 * (j % 3)) * pow(1.0 - y, 0.8)
			for q: Vector2 in [V(r, 0), V(0, r), V(-r, 0), V(0, -r)]:
				body.append(W(-0.42 * h * y * y + q.x, -h * y, q.y))
		k.sol_hull(body)
		k.pop()


# ------------------------------------------------------------------ the ninth vat, from the inside
const STEPS := 131
const FOOT_TH := 0.62                   # where the lowest step begins (radians, from the way out)
## a place in the middle of the vat's stair, by how far round it is: FOOT_TH its foot, TAU * 4 the landing at its head
static func on_stair(a: float) -> Vector3:
	return W(VAT.x, DOWN + (VAT_TOP - DOWN) * clampf((a - FOOT_TH) / (TAU * 4.0 - FOOT_TH), 0.0, 1.0), VAT.y) + pol(a, 1.30, 0.0)



static func _way_in(z: Node3D, k: Kit) -> void:
	var c := VAT
	var th0 := FOOT_TH
	var dth := (TAU * 4.0 - th0) / STEPS
	var rise := (VAT_TOP - DOWN) / STEPS
	k.push(k.at(W(c.x, 0, c.y)))
	# the staves, with a way out at the foot; the hoops. (The wood is clean: nothing has ever been in it)
	var gap := 0.40
	k.lathe("n.pale", PackedVector2Array([V(VAT_R, DOWN + 2.75), V(VAT_R, VAT_TOP)]), 48, 0.0, TAU, true)
	k.lathe("n.pale", PackedVector2Array([V(VAT_R, DOWN - 0.1), V(VAT_R, DOWN + 2.75)]), 44, gap, TAU - gap, true)
	for j in 48:
		var a := TAU * j / 48.0
		if absf(wrapf(a, -PI, PI)) > gap:
			k.push(Kit.radial(a, 0, 0))
			k.bx("n.tar", VAT_R - 0.022, DOWN, -0.012, VAT_R + 0.01, VAT_TOP, 0.012, 0.0, "etb")
			k.pop()
	for y: float in [12.4, 15.0, 17.6, 20.2, 22.8, 25.4, 28.0, 29.6]:
		k.lathe("n.iron", PackedVector2Array([V(VAT_R - 0.02, y - 0.055), V(VAT_R - 0.035, y - 0.05), V(VAT_R - 0.035, y + 0.05), V(VAT_R - 0.02, y + 0.055)]), 48, 0.0, TAU, true)
	k.lathe("n.beam", PackedVector2Array([V(0.31, DOWN - 0.1), V(0.31, VAT_TOP - 1.1), V(0.31, VAT_TOP - 1.1), V(0.20, VAT_TOP - 1.0), V(0.0, VAT_TOP - 1.0)]), 18)
	k.sol_cyl(W(0, DOWN, 0), 0.33, VAT_TOP - DOWN - 1.0)
	var ring := PackedVector2Array()
	for j in 32:
		ring.append(V(cos(TAU * j / 32.0), sin(TAU * j / 32.0)) * (VAT_R + 0.02))
	k.flat("n.flag", ring, DOWN + 0.004)
	k.sol_floor(ring, DOWN, 0.5)
	k.helix("n.plank", Vector2.ZERO, 0.30, VAT_R - 0.02, DOWN, th0, dth, rise, STEPS, {"thick": 0.055, "nose": "n.pale", "per": 1})      # (one ramp to a step: it is so tight that a hull over four of them bulges by a hand)
	# at its head a landing, as wide as the way out, and a rail between that and the hole
	var land := PackedVector2Array()
	for q: Array in [[0.30, 0.0], [VAT_R - 0.02, 0.0], [VAT_R - 0.02, 0.15], [VAT_R - 0.02, 0.30], [VAT_R - 0.02, 0.46], [0.30, 0.46]]:
		land.append(V(cos(float(q[1])), sin(float(q[1]))) * float(q[0]))
	k.prism("n.plank", land, VAT_TOP - 0.055, VAT_TOP, {"bot": true})
	k.sol_floor(land, VAT_TOP, 0.2)
	k.push(Kit.radial(0.46, VAT_TOP, 0.0))      # (it is a dyer's pole across the vat with yarn hung on it to drip: eight skeins that have been in, and one that has not)
	k.tube("n.beam", PackedVector3Array([W(-VAT_R - 0.16, 0.945, 0.0), W(0.0, 0.935, 0.0), W(VAT_R + 0.16, 0.945, 0.0)]), 0.036, 9, true)
	for j in 9:
		var r := 0.30 + 0.222 * j
		var end := -0.22 - 0.10 * P.h1(j, 3)
		for h in 5:
			var u := r + 0.034 * (h - 2) + 0.010 * sin(j * 3.0 + h)
			var q := 0.052 + 0.012 * (h % 2)
			k.tube("c.wool" if j == 8 else "c.black", Kit.bend(PackedVector3Array([W(u, 0.10 if j == 8 else end, -q * 0.6), W(u + 0.012 * sin(h * 2.0 + j), 0.62, -q), W(u, 0.955, -q * 0.8), W(u, 1.000, 0.0), W(u, 0.955, q * 0.8), W(u - 0.012 * sin(h + j), 0.55, q), W(u, 0.12 if j == 8 else end, q * 0.6)]), 0.05), 0.021, 6, true)
	k.sol_box(0.0, -0.1, -0.05, VAT_R, 1.05, 0.05)
	k.pop()
	_strokes(k, th0, dth, rise)
	# somebody has laid a red carpet down it: it begins on the floor of the vats, over the sill (bn_z_under.gd has that corner of it), and goes down as far as one sees from there
	var rug := PackedVector2Array()
	for q: Array in [[0.66, 0.045], [1.4, 0.030], [VAT_R - 0.012, 0.030], [VAT_R - 0.012, 0.13], [VAT_R - 0.012, 0.23], [VAT_R - 0.012, 0.33], [VAT_R - 0.012, 0.425], [1.4, 0.425], [0.66, 0.40]]:
		rug.append(V(cos(float(q[1])), sin(float(q[1]))) * float(q[0]))
	k.flat("c.rugn", rug, VAT_TOP + 0.009)
	var line: Array = [[0.030, VAT_TOP + 0.012], [-dth * 0.5, VAT_TOP + 0.013], [-dth + 0.008, VAT_TOP + 0.013], [-dth - 0.012, VAT_TOP - 0.003]]
	for j in range(1, 10):
		var y := VAT_TOP - rise * j
		line.append_array([[-dth * j - 0.017, y + 0.045], [-dth * j - 0.034, y + 0.014], [-dth * (j + 0.5), y + 0.013 + 0.004 * sin(j * 2.0)], [-dth * (j + 1) + 0.006, y + 0.014], [-dth * (j + 1) - 0.012, y - 0.003]])
	line.resize(line.size() - 1)
	var rows: Array = []
	for q: Array in line:
		var row := PackedVector3Array()
		for i in 7:
			row.append(pol(float(q[0]), lerpf(0.88, 1.68, i / 6.0) + 0.012 * sin(float(q[0]) * 9.0), float(q[1])))
		rows.append(row)
	k.sheet("c.rugn", rows, false, 1.0, true)      # (from under it, on the stair, one sees its back)
	for j in 40:      # what keeps one in
		var a := TAU * (j + 0.5) / 40.0
		var y0 := DOWN if absf(wrapf(a, -PI, PI)) > gap else DOWN + 2.6
		var h := PackedVector3Array()
		for b: float in [a - TAU / 80.0, a + TAU / 80.0]:
			for r: float in [VAT_R, VAT_R + 0.3]:
				h.append(pol(b, r, y0))
				h.append(pol(b, r, VAT_TOP - 0.9 if absf(wrapf(a, -PI, PI)) < 0.45 else VAT_TOP + 0.9))
		k.sol_hull(h)
	k.pop()
	# small lamps on the wall of it, each on a bracket: nine as one goes down, and there is none on the ninth
	for j in 9:
		var n := 10 + 13 * j
		var a := th0 + dth * n
		var y := DOWN + rise * n + 1.55
		var p := W(c.x, 0, c.y) + pol(a, VAT_R - 0.13, y)
		k.push(Kit.radial(a, y, 0, VAT))
		k.bx("n.iron", VAT_R - 0.20, -0.02, -0.05, VAT_R, 0.0, 0.05)
		k.pop()
		if j == 0:
			continue
		O.light_butter(k, p, 0.0, 1.1)
		var lamp: Light3D = z.call("omni", p + pol(a, -0.22, 0.20), Color(1.0, 0.80, 0.56), 2.1, 5.0, {"att": 1.0, "fog": 0.0 if y > VAT_TOP - 3.0 else 0.08, "spec": 0.4, "shadow": y > VAT_TOP - 3.0})      # (whiter than the house's fires: clean wood under those is an orange)
		if y > VAT_TOP - 3.0:
			z.call("lights_too", lamp, ["under"])      # (the rim it shines on is the vats')
	# and over all of it, level with the floor up there, a skin of black: whoever looks into the vat sees that it is full. It is not there: whoever stands at the gap and looks
	# down sees two steps through it, and a carpet. One walks on it for a step or two, and then one's feet are in it, and then it is over one's head
	var sk := SurfaceTool.new()
	sk.begin(Mesh.PRIMITIVE_TRIANGLES)
	sk.set_normal(Vector3.UP)
	for j in 64:
		for q: Vector3 in [Vector3.ZERO, pol(TAU * j / 64.0, VAT_R - 0.004), pol(TAU * (j + 1) / 64.0, VAT_R - 0.004)]:
			sk.add_vertex(q)
	var mi := MeshInstance3D.new()
	mi.name = "Brim"
	mi.mesh = sk.commit()
	var m := ShaderMaterial.new()
	m.shader = load("res://black_ninth/shaders/bn_brim.gdshader")
	m.set_shader_parameter("near", 2.9)
	m.set_shader_parameter("far", 4.7)
	mi.material_override = m
	mi.position = W(c.x, VAT_TOP + 0.014, c.y)
	mi.layers = int(z.call("layers")) | (1 << 19)      # (it lies in the light of the room above)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(mi)
	# The four lamps over the vats shine on the first steps as on all that is round them. But a lamp is its own zone's, and the stair is another: with the sky's shaft alone the
	# carpet was bright on the sill and black a hand's breadth further in. So the nearest of the four hangs here once more at half its strength, for the stair alone (people have the four already)
	var again: Light3D = z.call("spot", W(c.x + 4.45, VAT_TOP + 5.62, c.y), W(c.x + 1.35, VAT_TOP - 0.15, c.y - 0.15), Color(1.0, 0.92, 0.78), 5.0, 9.6, 13.0, {"att": 0.9, "fog": 0.0, "spec": 0.12, "nogi": true, "edge": 0.8, "name": "VatsToo"})
	again.light_cull_mask = int(z.call("layers"))


## half way down the vat somebody has kept count, in chalk: a stroke down for whoever goes down to be dipped, and one up beside it when he comes up. Sixty-one strokes, the
## oldest highest; three have no other beside them; and at the end of the row is one that goes up, by itself. (Laid across, they were sixty little crosses)
static func _strokes(k: Kit, th0: float, dth: float, rise: float) -> void:
	var q := k.part("vatmarks", 40.0)
	var stave := TAU / 48.0
	for j in 62:
		var row := j / 31
		var i := j % 31
		var a := (11.5 - i / 3) * stave - (i % 3 - 1) * 0.036
		var r := VAT_R * cos(stave * 0.5) / cos(fposmod(a, stave) - stave * 0.5) - 0.004
		var y: float = DOWN + rise * (a + TAU * 2.0 - th0) / dth + (1.44 if row == 0 else 1.17) + 0.03 * (P.h1(j, 91) - 0.5)
		q.push(Kit.radial(a, y, 0.0))
		var lean := 0.010 * (P.h1(j, 92) - 0.5)
		var h := 0.050 + 0.014 * P.h1(j, 93)
		if j < 61:      # down
			q.quad("n.lime", W(r, h, -0.040 + lean), W(r, h, -0.030 + lean), W(r, -h, -0.0045), W(r, -h, -0.0100), W(-1, 0, 0))
		if not j in [17, 40, 58]:      # and up again
			var g := h * (0.86 + 0.30 * P.h1(j, 94))
			q.quad("n.lime", W(r, g, 0.031 + lean), W(r, g, 0.040 + lean), W(r, -h * 0.94, 0.0065), W(r, -h * 0.94, 0.0010), W(-1, 0, 0))
		q.pop()
	k.put("vatmarks", Transform3D.IDENTITY)


# ------------------------------------------------------------------ the Quiet
static var _line: PackedVector3Array = PackedVector3Array()      # (x, metres along, z)
static func _mid() -> PackedVector3Array:
	if _line.is_empty():
		var c := PackedVector3Array()
		for j in LINE.size() - 1:
			var p0: Array = LINE[maxi(j - 1, 0)]
			var p1: Array = LINE[j]
			var p2: Array = LINE[j + 1]
			var p3: Array = LINE[mini(j + 2, LINE.size() - 1)]
			for i in 12:
				var t := i / 12.0
				var x := V(p1[0], p1[1]).cubic_interpolate(V(p2[0], p2[1]), V(p0[0], p0[1]), V(p3[0], p3[1]), t)
				c.append(W(x.x, 0, x.y))
		c.append(W(LINE[LINE.size() - 1][0], 0, LINE[LINE.size() - 1][1]))
		var L := 0.0
		for j in c.size():
			if j > 0:
				L += V(c[j].x, c[j].z).distance_to(V(c[j - 1].x, c[j - 1].z))
			c[j].y = L
		_line = c
	return _line


static func _len() -> float:
	return _mid()[_mid().size() - 1].y


static func _floor_y(s: float) -> float:
	return DOWN * (1.0 - clampf((s - 1.3) / (_len() - 4.0), 0.0, 1.0))


## the frame of one who stands on it, s metres along, and looks down it: x to the right hand, z behind
static func _at(s: float) -> Transform3D:
	var l := _mid()
	var j := 1
	while j < l.size() - 1 and l[j].y < s:
		j += 1
	var a := l[j - 1]
	var b := l[j]
	var t := inverse_lerp(a.y, b.y, s)
	var p := W(lerpf(a.x, b.x, t), 0, lerpf(a.z, b.z, t))
	var m := l[maxi(j - 3, 0)]
	var n := l[mini(j + 2, l.size() - 1)]
	var f := W(n.x - m.x, 0, n.z - m.z).normalized()
	return Transform3D(Basis(f.cross(Vector3.UP), Vector3.UP, -f), p + W(0, _floor_y(s), 0))


static func _quiet(z: Node3D, k: Kit) -> void:
	var L := _len()
	# the rock round it, one skin from the floor over the roof to the floor
	var arch := [[-HALF, -0.5], [-HALF - 0.05, 0.2], [-HALF - 0.12, 0.9], [-HALF - 0.05, 1.6], [-HALF + 0.12, 2.25], [-HALF + 0.42, 2.8], [-HALF + 0.90, 3.25], [-0.55, 3.55], [0.0, 3.62], [0.55, 3.55], [HALF - 0.90, 3.25], [HALF - 0.42, 2.8], [HALF - 0.12, 2.25], [HALF + 0.05, 1.6], [HALF + 0.12, 0.9], [HALF + 0.05, 0.2], [HALF, -0.5]]
	var o := {"amp": 0.62, "size": 2.6, "seed": 44, "strata": 0.9}
	var rows: Array = []
	var n := int(L / 0.42)
	for i in n + 1:
		var s := lerpf(0.42, L - 0.75, float(i) / n)
		var x := _at(s)
		var row := PackedVector3Array()
		for j in arch.size():
			for h in (3 if j < arch.size() - 1 else 1):
				var a: Array = arch[j]
				var b: Array = arch[mini(j + 1, arch.size() - 1)]
				var u := V(lerpf(a[0], b[0], h / 3.0), lerpf(a[1], b[1], h / 3.0))
				var p := x * W(u.x, u.y, 0)
				var in_ := (V(0, 1.6) - u).normalized()
				row.append(p + x.basis * W(in_.x, in_.y, 0) * (Crag.out(p, o) - 0.12))
		rows.append(row)
	Crag._grid(k, "rock.deep", rows, Vector3.DOWN, Vector3.ZERO, [])
	# between the round of the vat and the rock a bulkhead of planks, with a way through it as wide as the vat's
	var v0 := _at(0.52)
	k.push(Transform3D(v0.basis, W(v0.origin.x, DOWN, v0.origin.z)))
	for g: float in [-1.0, 1.0]:
		for j in 6:
			var u0 := 0.90 + 0.262 * j
			k.bx("n.tar", minf(g * u0, g * (u0 + 0.254)), -0.4, -0.05 + 0.006 * (j % 2), maxf(g * u0, g * (u0 + 0.254)), 4.3, 0.05, 0.006)
		k.bx("n.beam", minf(g * 0.88, g * 1.04), -0.1, -0.11, maxf(g * 0.88, g * 1.04), 2.86, 0.74, 0.012)      # (as far back as the staves: a hand's breadth between them and the planks was open)
		k.sol_box(minf(g * 0.92, g * 2.5), -0.2, -0.08, maxf(g * 0.92, g * 2.5), 3.6, 0.74)
	for j in 7:
		k.bx("n.tar", -0.90 + 0.2572 * j, 2.74, -0.05 + 0.006 * (j % 2), -0.90 + 0.2572 * j + 0.250, 4.3, 0.05, 0.006)
	k.bx("n.beam", -1.16, 2.70, -0.13, 1.16, 2.90, 0.56, 0.012)
	k.pop()
	# low steps, and the carpets that lie over them one upon another
	var N := 60
	var s0 := 1.3
	var run := (L - 4.0) / N
	for i in N + 1:
		var A := _at(s0 + run * (i - 1) + 0.001) if i > 0 else _at(0.2)
		var B := _at(s0 + run * i)
		var y := DOWN - DOWN * i / N
		var a0 := A * W(-HALF - 0.2, 0, 0)
		var a1 := A * W(HALF + 0.2, 0, 0)
		var b0 := B * W(-HALF - 0.2, 0, 0)
		var b1 := B * W(HALF + 0.2, 0, 0)
		if i == N:
			B = _at(L)
			b0 = B * W(-HALF - 0.2, 0, 0)
			b1 = B * W(HALF + 0.2, 0, 0)
		k.quad("rock.deep", W(b0.x, y, b0.z), W(b1.x, y, b1.z), W(a1.x, y, a1.z), W(a0.x, y, a0.z), Vector3.UP)
		if i < N:
			k.quad("rock.deep", W(b0.x, y - DOWN / N, b0.z), W(b1.x, y - DOWN / N, b1.z), W(b1.x, y, b1.z), W(b0.x, y, b0.z), -B.basis.z)
	var S := 18
	for i in S:      # (a slope for the feet)
		var h := PackedVector3Array()
		for s: float in [lerpf(0.0, L, float(i) / S), lerpf(0.0, L, float(i + 1) / S)]:
			var x := _at(s)
			for u: float in [-HALF - 0.3, HALF + 0.3]:
				h.append(x * W(u, 0.015, 0))
				h.append(x * W(u, -0.6, 0))
		k.sol_hull(h)
		for g: float in [-1.0, 1.0]:
			var w := PackedVector3Array()
			for s: float in [lerpf(0.55, L - 0.6, float(i) / S), lerpf(0.55, L - 0.6, float(i + 1) / S)]:
				var x := _at(s)
				for u: float in [1.52, HALF + 0.6]:
					w.append(x * W(g * u, -0.2, 0))
					w.append(x * W(g * u, 2.6, 0))
			k.sol_hull(w)
	var lay := ["c.rugt", "c.saf", "c.rug", "c.rugn", "c.khal", "c.rugt", "c.rug"]
	for j in lay.size():
		var from := 0.5 + (L - 2.0) * j / lay.size()
		var to := from + (L - 2.0) / lay.size() + 0.5
		var w: float = [1.30, 1.18, 1.36, 1.22, 1.10, 1.32, 1.26][j]
		var off: float = [0.05, -0.09, 0.03, 0.10, -0.05, 0.02, -0.04][j]
		var up := 0.020 + 0.012 * (j % 2)
		var r2: Array = []
		var s := from
		while s < to:
			var i := clampi(floori((s - s0) / run) + 1, 0, N)
			var end := minf(to, s0 + run * i if i < N else to)
			var y := DOWN - DOWN * i / N
			for q: Array in ([[s + 0.012, 0.0], [lerpf(s, end, 0.5), 0.003], [end - 0.045, 0.002], [end - 0.012, -0.004], [end + 0.012 + up * 0.3, -0.022]] if end > s + 0.06 else []):
				var x := _at(q[0])
				var row := PackedVector3Array()
				for c in 9:
					var u := lerpf(-w, w, c / 8.0) + off + 0.025 * sin(s * 1.7 + j)
					var p := x * W(u, 0, 0)
					row.append(W(p.x, y + up + float(q[1]) + 0.004 * sin(u * 5.0 + s * 3.0), p.z))
				r2.append(row)
			s = maxf(end, s + 0.02)
		k.sheet(lay[j], r2, false, 1.0)
	# carpets on the walls: nailed up along the slope of the steps, a nail to every forty centimetres; between two nails the edge hangs, and under every nail is a fold; and the
	# foot of each lies out on the tread by the width of a hand
	var hung := ["c.rug", "c.rugt", "c.saf", "c.rugn", "c.khal", "c.rugt", "c.rug", "c.saf"]
	if not k.has_part("rugnail"):
		k.part("rugnail", 16.0).ball("n.iron2", Vector3.ZERO, 0.016, 8, 0.7)
	var i2 := 0
	for g: float in [-1.0, 1.0]:
		var s := 1.9 if g < 0.0 else 2.6
		while s < L - 3.0:
			var w := 1.05 + 0.18 * P.h1(i2, 5)
			var nails := roundi(w * 2.0 / 0.40)
			var nc := nails * 8
			var rw: Array = []
			for q in 16:
				rw.append([])      # (plain arrays: a packed one that is appended to through a cast is a copy)
			for c in nc + 1:
				var sc := s - w + 2.0 * w * c / nc
				var x := _at(sc)
				var tread := DOWN - DOWN * clampi(floori((sc - s0) / run) + 1, 0, N) / N
				var u := float(c % 8) / 8.0
				var bow := 4.0 * u * (1.0 - u)
				var slack := 0.030 + 0.022 * P.h1(i2 * 31 + c / 8, 8)      # (no two spaces hang alike)
				var top := x.origin.y + 2.70 + 0.05 * (P.h1(i2, 9) - 0.5) - slack * bow
				for q in 14:
					var v := q / 13.0
					var out_ := 0.006 + 0.050 * pow(bow, 0.8) * (0.45 + 0.55 * smoothstep(0.0, 0.30, v)) * (1.0 - 0.35 * v) + 0.014 * sin(sc * 7.0 + v * 2.6 + i2) * smoothstep(0.2, 1.0, v)
					var p := x * W(g * (1.545 - out_), 0, 0)
					(rw[q] as Array).append(W(p.x, lerpf(top, tread + 0.050, v), p.z))
				var h0 := 0.012 + 0.010 * P.h1(i2 * 7 + c / 3, 4)
				var p1 := x * W(g * (1.545 - 0.055 - 0.02 * bow), 0, 0)
				(rw[14] as Array).append(W(p1.x, tread + h0 + 0.010, p1.z))
				var p2 := x * W(g * (1.545 - 0.145 - 0.025 * sin(c * 0.275 + i2)), 0, 0)
				(rw[15] as Array).append(W(p2.x, tread + h0, p2.z))
				if c % 8 == 0:
					var np := x * W(g * 1.527, 0, 0)
					k.put("rugnail", k.at(W(np.x, top - 0.018, np.z)))
			for q in 16:
				rw[q] = PackedVector3Array(rw[q])
			var key: String = hung[i2 % hung.size()]
			var mc := nc / 2
			var N3 := ((rw[4] as PackedVector3Array)[mc + 1] - (rw[4] as PackedVector3Array)[mc - 1]).cross((rw[5] as PackedVector3Array)[mc] - (rw[3] as PackedVector3Array)[mc])
			var to := _at(s).origin + W(0, 1.4, 0) - (rw[4] as PackedVector3Array)[mc]
			k.sheet(key, rw, false, 1.0 if N3.dot(to) > 0.0 else -1.0)
			s += w * 2.0 + 0.10 + 0.25 * P.h1(i2, 7)
			i2 += 1
	# nine lamps, each smaller than the one before
	for j in 9:
		var s := 2.1 + (L - 5.0) * j / 8.0
		var x := _at(s)
		var r := 0.30 * pow(0.76, j)
		var y := 2.42 + 0.10 * j / 8.0
		var p := x * W(0.42 * (1.0 if j % 2 == 0 else -1.0), y, 0)
		k.put(P.hanglamp(k, r, 1.15), k.at(p, j * 0.8))
		if j < 8:
			k.put(O.flame(k, 0.045, 0.10), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * (r / 0.30 * 1.9)), p))
			z.call("omni", p + W(0, 0.16, 0), WARM, 3.4 * pow(0.82, j), 5.2 - 0.2 * j if j < 7 else 5.6, {"att": 1.05, "fog": 0.12, "spec": 0.35})      # (the last of them reaches the frame at the end, or that is black before black)
	# the frame it ends in
	var x := _at(L - 0.95)
	k.push(Transform3D(x.basis, W(x.origin.x, 0, x.origin.z)))
	for g: float in [-1.0, 1.0]:
		k.bx("n.tar", minf(g * 1.22, g * 2.6), 0.0, -0.45, maxf(g * 1.22, g * 2.6), 3.05, 0.45, 0.05)
		k.sol_box(g * 1.22, 0.0, -0.45, g * 2.7, 3.4, 0.45)
		k.bx("n.beam", minf(g * 1.22, g * 1.46), 0.0, -0.53, maxf(g * 1.22, g * 1.46), 3.05, -0.44, 0.03)
		k.bx("n.giltb", minf(g * 1.285, g * 1.310), 0.03, 0.449, maxf(g * 1.285, g * 1.310), 3.02, 0.454, 0.0, "n")      # (one thin line round it, on the side one comes from)
	k.bx("n.tar", -2.6, 3.02, -0.52, 2.6, 3.72, 0.52, 0.06)
	k.bx("n.giltb", -1.310, 3.085, 0.519, 1.310, 3.110, 0.524, 0.0, "n")
	k.pop()
	_threads(z, k)


# ------------------------------------------------------------------ what hangs across its mouth
## the largest carpet of them all, on two posts, two metres and a half beyond the end of the Quiet: so that one has the colours on the wall first, and what goes round in
## them, then two red points, and what they belong to last. (x: to the right hand of whoever comes out; z: back to him)
static func _screen_at() -> Transform3D:
	return Transform3D(_at(_len()).basis, SCREEN)


static func _screen(z: Node3D, k: Kit) -> void:
	var T := _screen_at()
	var top := 4.28
	var w := 1.70
	var H := 4.02
	var p := k.part(k.stands("screen"), 0.0)      # (it stands in the light of the ring's eight lenses)
	for g: float in [-1.0, 1.0]:
		p.tube("n.tar", PackedVector3Array([W(g * 1.87, -0.02, 0.0), W(g * 1.845, 1.7, 0.012), W(g * 1.86, 3.3, -0.01), W(g * 1.87, top + 0.36, 0.0)]), [0.066, 0.060, 0.056, 0.050], 11, true)
		p.bx("n.stone", minf(g * 1.62, g * 2.12), -0.04, -0.27, maxf(g * 1.62, g * 2.12), 0.30, 0.25, 0.05, "b")
		for h in 5:      # (lashed)
			var ring := PackedVector3Array()
			for i in 13:
				ring.append(W(g * 1.866 + cos(TAU * i / 12.0) * 0.066, top + 0.10 + 0.024 * h + 0.012 * sin(TAU * i / 12.0), sin(TAU * i / 12.0) * 0.066))
			p.tube("n.rope", ring, 0.012, 5)
	p.tube("n.tar", PackedVector3Array([W(-2.16, top + 0.17, 0.07), W(-0.8, top + 0.150, 0.075), W(0.7, top + 0.145, 0.075), W(2.13, top + 0.175, 0.07)]), 0.044, 10, true)
	# (eight loops hold it, and there was a ninth: that corner hangs)
	var at := func(u: float, v: float) -> Vector3:
		var n := (u + 1.0) * 4.0
		var q := n - floorf(n)
		var gone := smoothstep(0.74, 1.0, u)
		var sag := 0.085 * 4.0 * q * (1.0 - q) * (1.0 - gone) * (1.0 - 0.8 * v)
		var y := top - 0.06 - sag - 0.50 * gone * gone * (1.0 - v) - v * H
		var f := (0.022 + 0.052 * v) * sin(u * 12.0 + 0.9 * sin(v * 2.4)) * smoothstep(0.0, 0.22, v) + 0.03 * sin(q * PI) * (1.0 - v) + 0.11 * gone * sin(PI * minf(1.0, v * 1.6)) + 0.075
		return W(u * w * (1.0 - 0.035 * v), y, f)
	var piece := func(key: String, u0: float, u1: float, v0: float, v1: float, nu: int, nv: int) -> void:
		var rows: Array = []
		for j in nv + 1:
			var row := PackedVector3Array()
			for i in nu + 1:
				row.append(at.call(lerpf(u0, u1, float(i) / nu), lerpf(v0, v1, float(j) / nv)))
			rows.append(row)
		p.sheet(key, rows, false, 1.0, true)
	var bu := 0.80
	var bv := 0.085
	piece.call("c.rug", -bu, bu, bv, 1.0 - bv, 36, 24)
	piece.call("c.rugt", -1.0, -bu, 0.0, 1.0, 6, 28)
	piece.call("c.rugt", bu, 1.0, 0.0, 1.0, 6, 28)
	piece.call("c.rugt", -bu, bu, 0.0, bv, 36, 4)
	piece.call("c.rugt", -bu, bu, 1.0 - bv, 1.0, 36, 4)
	for j in 8:
		var a: Vector3 = at.call(-1.0 + 0.25 * j + (0.012 if j == 0 else 0.0), 0.004)
		var lp := PackedVector3Array()
		for i in 13:
			var f := TAU * i / 12.0
			lp.append(W(a.x + 0.010 * sin(f), top + 0.060 + 0.140 * cos(f), 0.075 + 0.058 * sin(f)))
		p.tube("n.rope", lp, 0.011, 5)
	p.tube("n.rope", PackedVector3Array([W(1.70, top + 0.21, 0.09), W(1.715, top + 0.20, 0.135), W(1.72, top + 0.05, 0.14), W(1.70, top - 0.14, 0.125), W(1.715, top - 0.31, 0.13)]), [0.011, 0.011, 0.011, 0.010, 0.004], 5, true)
	k.put("screen", T)
	k.push(T)
	k.sol_box(-1.74, 0.0, -0.08, 1.74, 4.2, 0.16)
	for g: float in [-1.0, 1.0]:
		k.sol_cyl(W(g * 1.87, 0, 0), 0.09, 4.6)
		k.sol_box(minf(g * 1.62, g * 2.12), 0.0, -0.27, maxf(g * 1.62, g * 2.12), 0.30, 0.25)
	k.pop()
	# a lamp at its foot, on the side one comes from
	O.light_butter(k, T * W(-0.62, 0.035, 0.66), 0.0, 1.2)
	z.call("omni", T * W(-0.62, 0.40, 0.74), WARM, 1.7, 7.0, {"att": 1.0, "fog": 0.10, "spec": 0.15})


# ------------------------------------------------------------------ the threads
## a comb of iron: across under the roof, and down the left wall to a hand's height
static func _tooth(j: int, q: float) -> Vector3:      # where a thread crosses comb j; q: which thread, 0..1
	if j >= COMBS.size():      # the frame at the end
		var x := _at(_len() - 0.95)
		return Transform3D(x.basis, W(x.origin.x, 0, x.origin.z)) * W(lerpf(-1.12, 1.12, q), 2.93, -0.50)
	var x := _at(COMBS[j])
	if q < 0.34:
		return x * W(-1.36, lerpf(1.02, 2.50, q / 0.34), 0)
	return x * W(lerpf(-1.28, 1.30, (q - 0.34) / 0.66), 2.70 + 0.05 * sin((q - 0.34) / 0.66 * PI), 0)


static func _threads(z: Node3D, k: Kit) -> void:
	for j in COMBS.size() + 1:
		var bar := PackedVector3Array()
		for i in 15:
			bar.append(_tooth(j, 0.34 + 0.66 * i / 14.0 if j < COMBS.size() else i / 14.0) + W(0, -0.05, 0))
		k.tube("n.iron", bar, 0.016, 6, true)
		if j < COMBS.size():
			var x := _at(COMBS[j])
			k.tube("n.iron", PackedVector3Array([x * W(-1.40, 0.92, 0), x * W(-1.40, 2.62, 0), x * W(-1.32, 2.66, 0)]), 0.016, 6, true)
			for u: float in [-1.0, 1.0]:
				k.tube("n.iron", PackedVector3Array([x * W(u * 1.1, 2.68, 0), x * W(u * 1.15, 3.5, 0)]), 0.012, 5)
			k.tube("n.iron", PackedVector3Array([x * W(-1.40, 1.2, 0), x * W(-1.9, 1.2, 0)]), 0.012, 5)
		for i in 58:
			var q := (i + 0.5) / 58.0
			var p := _tooth(j, q)
			if j < COMBS.size() and q < 0.34:
				var x := _at(COMBS[j])
				k.tube("n.iron", PackedVector3Array([p + x.basis.x * -0.04, p + x.basis.x * 0.035]), [0.004, 0.0015], 4)
			else:
				k.tube("n.iron", PackedVector3Array([p + W(0, -0.05, 0), p + W(0, 0.03, 0)]), [0.004, 0.0015], 4)
	var rng := RandomNumberGenerator.new()
	rng.seed = 408
	var bits: Array = []      # [from, to, x0, x1, finger, slack, own, a, b]
	var tips: PackedVector3Array = z.get_meta("tips", PackedVector3Array([W(-6, 9, -6), W(-6.4, 9.2, -6), W(-6.8, 9.2, -5.6), W(-7, 9, -5), W(-6, 8, -5)]))
	for i in 236:
		var q := (i + 0.5 + rng.randf_range(-0.3, 0.3)) / 236.0
		var e := mini(4, int(pow(rng.randf(), 1.3) * 5.0))
		var own := rng.randf()
		var P0 := PackedVector3Array()
		var s: float = (COMBS[e] if e < COMBS.size() else _len() - 1.4) - rng.randf_range(0.4, 2.2)
		var x := _at(s)
		P0.append(x * W(clampf(lerpf(-1.4, 1.4, q) + rng.randf_range(-0.6, 0.6), -1.45, 1.45), 3.55, 0))
		for j in range(e, COMBS.size() + 1):
			P0.append(_tooth(j, q))
		var f := 1 + (i * 7) % 5
		P0.append(tips[f - 1])
		var L := 0.0
		for j in range(1, P0.size()):
			L += P0[j].distance_to(P0[j - 1])
		var d := 0.0
		for j in range(1, P0.size()):
			var l := P0[j].distance_to(P0[j - 1])
			bits.append([P0[j - 1], P0[j], d / L, (d + l) / L, float(f) if j == P0.size() - 1 else 0.0, rng.randf_range(0.5, 1.0), own, rng.randf(), rng.randf()])
			d += l
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = Ancient.ribbon(10)
	mm.instance_count = bits.size()
	for j in bits.size():
		var b: Array = bits[j]
		var y: Vector3 = b[1] - b[0]
		var side := y.cross(Vector3.UP if absf(y.normalized().y) < 0.95 else Vector3.RIGHT).normalized()
		mm.set_instance_transform(j, Transform3D(Basis(side, y, side.cross(y).normalized()), b[0]))
		mm.set_instance_custom_data(j, Color(b[2], b[3], b[4], b[5]))
		mm.set_instance_color(j, Color(b[6], b[7], b[8], 1.0))
	var mi := MultiMeshInstance3D.new()
	mi.name = "Threads"
	mi.multimesh = mm
	var m := ShaderMaterial.new()
	m.shader = load("res://black_ninth/shaders/bn_thread.gdshader")
	mi.material_override = m
	mi.layers = z.call("layers")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.custom_aabb = AABB(W(-38, -6, -12), W(50, 24, 40))
	z.add_child(mi)
	z.set_meta("threads", m)
	z.set_meta("owns", bits.map(func(b: Array) -> float: return b[6]))
	# and one that is white. It comes out of the roof with the others and goes along the left wall with them, and at the second comb it is at its end, and there is a bell on it
	var x0 := _at(COMBS[0] - 1.3)
	var B9 := _at(COMBS[1]) * W(-1.27, 1.60, 0)
	var way := [x0 * W(-1.30, 3.35, 0), _at(COMBS[0]) * W(-1.30, 1.74, 0), B9]
	var ww := MultiMesh.new()
	ww.transform_format = MultiMesh.TRANSFORM_3D
	ww.use_colors = true
	ww.use_custom_data = true
	ww.mesh = Ancient.ribbon(10)
	ww.instance_count = 2
	for j in 2:
		var y: Vector3 = way[j + 1] - way[j]
		var side := y.cross(Vector3.UP).normalized()
		ww.set_instance_transform(j, Transform3D(Basis(side, y, side.cross(y).normalized()), way[j]))
		ww.set_instance_custom_data(j, Color(0.5 * j, 0.5 * j + 0.5, 0.0, 0.4))
		ww.set_instance_color(j, Color(0.0, 0.5, 0.5, 1.0))
	var wi := MultiMeshInstance3D.new()
	wi.name = "Thread9"
	wi.multimesh = ww
	var wm := ShaderMaterial.new()
	wm.shader = m.shader
	wm.set_shader_parameter("white", 1.0)
	wm.set_shader_parameter("dreams", 0.0)
	wi.material_override = wm
	wi.layers = z.call("layers")
	wi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	wi.custom_aabb = AABB(W(-38, 0, 8), W(20, 14, 20))
	z.add_child(wi)
	z.set_meta("thread9", wm)
	k.tube("n.iron", PackedVector3Array([_at(COMBS[1]) * W(-1.40, 1.70, 0), B9 + W(0, 0.10, 0), B9 + W(0, 0.055, 0)]), 0.006, 6, true)
	var b9 := Kit.new()
	b9.lathe("n.brz", PackedVector2Array([V(0.0, -0.100), V(0.030, -0.100), V(0.046, -0.108), V(0.050, -0.112), V(0.050, -0.106), V(0.041, -0.080), V(0.034, -0.045), V(0.026, -0.022), V(0.012, -0.012), V(0.007, -0.010), V(0.008, 0.004), V(0.0, 0.008)]), 20)
	b9.tube("n.brz", PackedVector3Array([W(0, -0.03, 0), W(0, -0.112, 0)]), 0.0035, 5)
	b9.ball("n.brz", W(0, -0.118, 0), 0.010, 8)
	z.set_meta("bell9", [z.call("mover", "Bell9", b9, k.at(B9 + W(0, 0.05, 0))), k.at(B9 + W(0, 0.05, 0)), 9.0])


# ------------------------------------------------------------------ the still
static func _still(z: Node3D, k: Kit) -> void:
	var a := W(18.0, 0, -4.6)
	var b := W(26.6, 5.2, 4.6)
	var at := {"at": V(22.3, 0)}
	k.wall("lime.dip", V(18.0, -4.6), V(18.0, 4.6), 1.05, 0.0, 5.2, [{"s": 4.6, "w": 1.4, "h": 2.3}, {"s": 1.6, "w": 0.62, "h": 0.62, "y": 2.79}], at.merged({"back": true, "backkey": "n.tar"}))      # (through the hole the horn comes by one sees it from the cave)
	k.wall("n.lime", V(26.6, -4.6), V(26.6, 4.6), 0.4, 0.0, 5.2, [], at)
	if not k.has_part("blindstill"):      # (the ring's nine lamps know the Guest and the rocks, not this wall)
		var bl := k.part("blindstill", 0.0)
		for q: Array in [[-5.6, 2.74, -3.33, 3.44], [-5.6, -0.5, -0.73, 2.74], [-2.67, 2.74, 5.6, 5.4], [-0.73, 2.33, 5.6, 2.74], [0.73, -0.5, 5.6, 2.33], [-5.6, 3.44, -2.67, 5.4]]:      # [z, y, z, y]: round the door, and round the hole over the trough
			bl.bx("n.tar", 17.46, q[1], q[0], 17.52, q[3], q[2], 0.0)
		k.stands("blindstill")
		k.put("blindstill", Transform3D.IDENTITY)
	k.wall("lime.dip", V(18.0, -4.6), V(26.6, -4.6), 0.4, 0.0, 5.2, [], at)
	k.wall("lime.dip", V(18.0, 4.6), V(26.6, 4.6), 0.4, 0.0, 5.2, [], at)
	var poly := PackedVector2Array([V(a.x, a.z), V(b.x, a.z), V(b.x, b.z), V(a.x, b.z)])
	k.flat("n.flag", PackedVector2Array([V(a.x, a.z), V(GUT[0], a.z), V(GUT[0], b.z), V(a.x, b.z)]), 0.0)
	k.flat("n.flag", PackedVector2Array([V(GUT[1], a.z), V(b.x, a.z), V(b.x, b.z), V(GUT[1], b.z)]), 0.0)
	_gutter(k, a.z, b.z)
	k.sol_floor(PackedVector2Array([V(16.0, a.z), V(b.x, a.z), V(b.x, b.z), V(16.0, b.z)]), 0.0, 0.5)
	k.flat("lime.dip", poly, 5.2, false)
	for j in 5:
		var x := 19.4 + 1.6 * j
		k.bx("n.beam", x - 0.11, 4.92, a.z, x + 0.11, 5.2, b.z, 0.02, "tsn")
	# the way in, from the rim: dressed stone let into the rock, and a sill
	k.wall("n.stone", V(16.35, -1.75), V(16.35, 1.75), 0.62, -0.05, 3.2, [{"s": 1.75, "w": 1.392, "h": 2.296}], {"at": V(0, 0)})      # (into the lime by two centimetres, and four millimetres before it)
	k.bx("n.stone", 16.1, 2.30, -1.05, 16.4, 2.62, 1.05, 0.03)
	k.flat("n.flag", PackedVector2Array([V(16.2, -0.7), V(18.02, -0.7), V(18.02, 0.7), V(16.2, 0.7)]), 0.008)
	P.gates(z, "StillDoor", Transform3D(Basis(Vector3.UP, -PI * 0.5), W(17.15, 0, 0)), 1.4, 2.3, {"one": true, "hue": "none", "near": 1.7})
	# the trough, and what falls into it
	var tr := Kit.new()
	k.push(k.at(W(19.85, 0, -3.05)))
	k.bx("n.stone", -0.48, 0.0, -1.15, 0.48, 0.30, 1.15, 0.03, "b")
	for q: Array in [[-0.48, -1.15, -0.36, 1.15], [0.36, -1.15, 0.48, 1.15], [-0.36, -1.15, 0.36, -1.03], [-0.36, 1.03, 0.36, 1.15]]:
		k.bx("n.stone", q[0], 0.30, q[1], q[2], 0.80, q[3], 0.02, "b")
	k.pop()
	k.sol_box(19.35, 0.0, -4.22, 20.35, 0.82, -1.88)
	k.push(k.at(W(20.10, 0.0, -2.75), 0.6))      # (it is carried from here to the table, and to the wall)
	Beds.spill(k, "stain.dip", Beds.rect(-1.75, -1.75, 1.75, 1.75), 0.0045)
	k.pop()
	for q: Array in [[21.35, -1.75, 0.55], [22.3, -1.55, 0.9], [23.6, -1.7, 0.5], [24.4, -2.1, 0.75], [24.1, 0.9, 0.6]]:
		k.push(k.at(W(q[0], 0.0, q[1]), q[0] * 3.0).scaled_local(Vector3(q[2], 1.0, q[2])))
		Beds.spill(k, "stain.drip", Beds.rect(-0.42, -0.42, 0.42, 0.42), 0.0055)
		k.pop()
	tr.quad("water.deep", W(-0.36, 0, 1.03), W(0.36, 0, 1.03), W(0.36, 0, -1.03), W(-0.36, 0, -1.03), Vector3.UP)
	z.call("mover", "Trough", tr, k.at(W(19.85, 0.66, -3.05)))
	# eight coats, and the ninth
	k.tube("n.pale", PackedVector3Array([W(26.52, 1.93, -3.9), W(26.52, 1.93, 3.75)]), 0.028, 8, true)
	for j in 9:
		var zc := coat_z(j)
		k.tube("n.pale", PackedVector3Array([W(26.6, 1.90, zc), W(26.42, 1.95, zc)]), 0.014, 6, true)
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(26.50, 1.98, zc)))
		_coat(k, "void" if j < 8 else "c.wool", j)
		k.pop()
		if j < 8:      # (and what has run out of it, on the floor)
			k.push(k.at(W(25.84 + 0.05 * sin(j * 1.9), 0.0, zc + 0.05 * sin(j * 3.1)), j * 1.7))
			Beds.spill(k, "stain.drip", Beds.rect(-0.36, -0.36, 0.36, 0.36), 0.0055)
			k.pop()
	_wicks(z, k)
	# shelves of phials, empty and full
	k.push(k.at(W(24.0, 0, -4.6)))
	for y: float in [0.92, 1.42, 1.92]:
		k.bx("n.pale", -1.5, y, 0.0, 1.5, y + 0.035, 0.30, 0.006)
		for j in 22:
			if P.h1(j + int(y * 100.0), 3) < 0.25 or (y < 1.0 and j > 13 and j < 18):
				continue
			k.push(k.at(W(-1.40 + 0.128 * j, y + 0.035, 0.12 + 0.07 * P.h1(j, int(y * 10.0)))))
			var full := P.h1(j * 3 + int(y * 7.0), 9) > 0.45
			k.put(_phial(k, full), k.at(W(0, 0, 0), j * 1.3, ))
			k.pop()
	for x: float in [-1.42, 1.42]:
		k.bx("n.pale", x - 0.03, 0.0, 0.02, x + 0.03, 2.2, 0.28, 0.006)
	O.light_butter(k, W(-1.28, 1.955, 0.17), 0.0, 0.9)
	k.pop()
	k.sol_box(22.5, 0.0, -4.6, 25.5, 2.2, -4.25)
	# a table: funnels of copper, a lamp, gloves, and a slate that somebody has been counting on
	k.push(k.at(W(22.4, 0, -0.4)))
	k.bx("n.pale", -0.95, 0.74, -0.42, 0.95, 0.80, 0.42, 0.01)
	for x: float in [-0.86, 0.86]:
		for zz: float in [-0.34, 0.34]:
			k.bx("n.pale", x - 0.04, 0.0, zz - 0.04, x + 0.04, 0.74, zz + 0.04, 0.008, "tb")
	for q: Array in [[-0.62, 0.1, 0.13], [-0.30, -0.14, 0.09], [0.55, -0.12, 0.11]]:
		k.push(k.at(W(q[0], 0.80, q[1])))
		var r: float = q[2]
		k.lathe("n.brz", PackedVector2Array([V(r, 0.0), V(r * 1.02, 0.01), V(r * 0.30, r * 1.05), V(r * 0.16, r * 1.2), V(r * 0.14, r * 2.0), V(r * 0.10, r * 2.0)]), 20)
		k.pop()
	k.bx("n.blk", 0.02, 0.80, 0.02, 0.32, 0.812, 0.24, 0.002)
	O.light_butter(k, W(0.72, 0.80, 0.2))
	k.pop()
	k.sol_box(21.42, 0.0, -0.84, 23.38, 0.80, 0.04)
	k.put(P.hanglamp(k, 0.24, 2.2), k.at(W(22.6, 2.95, 0.9)))
	k.put(O.flame(k, 0.045, 0.10), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.6), W(22.6, 2.95, 0.9)))
	k.put(P.stool(k), k.at(W(21.7, 0, 0.55), 0.5))
	# beside the door, inside: a little light on a board, for whoever comes in out of the colours
	k.bx("n.pale", 18.0, 1.60, 1.10, 18.20, 1.63, 1.46, 0.004, "w")
	k.tube("n.iron", PackedVector3Array([W(18.0, 1.46, 1.28), W(18.15, 1.60, 1.28)]), 0.008, 5, true)
	O.light_butter(k, W(18.11, 1.63, 1.28), 0.7, 0.9)
	z.call("omni", W(18.48, 1.98, 1.28), WARM, 0.85, 4.8, {"att": 1.1, "spec": 0.06, "fog": 0.2, "nogi": true, "name": "DipDoor"})
	# three pails under a cloth line
	for j in 3:
		k.push(k.at(W(18.7, 0, -1.2 + (2.4 + 0.55 * j if j > 0 else 0.0))))
		k.lathe("n.tar", PackedVector2Array([V(0.0, 0.0), V(0.15, 0.0), V(0.19, 0.36), V(0.175, 0.36), V(0.14, 0.03), V(0.0, 0.03)]), 18)
		k.lathe("n.iron", PackedVector2Array([V(0.160, 0.07), V(0.170, 0.07), V(0.175, 0.11), V(0.165, 0.11)]), 18)
		k.lathe("water.deep" if j < 2 else "n.tar", PackedVector2Array([V(0.176, 0.27), V(0.0, 0.27)]), 18)
		k.pop()


## a gutter in the floor along the foot of the white wall, with nine wicks in it, one under each coat, and a grating over it that leaves each flame its hole. What light there
## is comes out of the ground and goes up the lime; and over every coat there stands a second one, more than half as tall again. Eight times the coat gives nothing back
const GUT := [26.21, 26.45]
const GUT_Y := -0.118


static func coat_z(j: int) -> float:
	return -3.45 + 0.86 * j


static func _gutter(k: Kit, z0: float, z1: float) -> void:
	var x0: float = GUT[0]
	var x1: float = GUT[1]
	k.quad("n.stone", W(x0, 0, z1), W(x0, 0, z0), W(x0, GUT_Y, z0), W(x0, GUT_Y, z1), Vector3.RIGHT)
	k.quad("n.stone", W(x1, 0, z0), W(x1, 0, z1), W(x1, GUT_Y, z1), W(x1, GUT_Y, z0), Vector3.LEFT)
	for s: float in [z0, z1]:      # (its two ends)
		k.quad("n.stone", W(x0, 0, s), W(x1, 0, s), W(x1, GUT_Y, s), W(x0, GUT_Y, s), W(0, 0, 1.0 if s == z0 else -1.0))
	k.flat("n.tar", Beds.rect(x0, z0, x1, z1), GUT_Y)
	for g: float in [x0 - 0.028, x1 - 0.004]:
		k.bx("n.iron", g, -0.02, z0, g + 0.032, 0.007, z1, 0.0, "bsn")
	var n := int((z1 - z0) / 0.092)
	for j in n + 1:
		var z := lerpf(z0 + 0.03, z1 - 0.03, float(j) / n)
		var free := true
		for c in 9:
			if absf(z - coat_z(c)) < 0.072:
				free = false
		if free:
			k.bx("n.iron", x0, -0.022, z - 0.008, x1, 0.005, z + 0.008, 0.0, "we")
	for j in 9:
		O.light_butter(k, W((x0 + x1) * 0.5, GUT_Y, coat_z(j)), j * 1.3, 1.25)


## what they do to the wall (bn_wicks.gdshader): their light on it, and the second coats
static func _wicks(z: Node3D, k: Kit) -> void:
	var img := Image.create(64, 128, true, Image.FORMAT_L8)
	var poly := _outline(4)
	for y in 128:
		for x in 64:
			var q := V((x + 0.5) / 64.0 - 0.5, 2.2 - 2.0 * (y + 0.5) / 128.0 - 1.98)
			if Geometry2D.is_point_in_polygon(q, poly):
				img.set_pixel(x, y, Color.WHITE)
	img.generate_mipmaps()
	var mi := MeshInstance3D.new()
	mi.name = "Wicks"
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([W(26.594, 0, -4.6), W(26.594, 5.2, -4.6), W(26.594, 5.2, 4.6), W(26.594, 0, 4.6)])
	arr[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.LEFT, Vector3.LEFT, Vector3.LEFT, Vector3.LEFT])
	arr[Mesh.ARRAY_TEX_UV] = PackedVector2Array([V(-4.6, 0), V(-4.6, 5.2), V(4.6, 5.2), V(4.6, 0)])
	arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	mi.mesh = am
	var m := ShaderMaterial.new()
	m.shader = load("res://black_ninth/shaders/bn_wicks.gdshader")
	m.set_shader_parameter("coat", ImageTexture.create_from_image(img))
	var lime := (z.get("mats") as Object).call("mat", "n.lime") as ShaderMaterial
	for t: String in ["alb", "nrm"]:
		m.set_shader_parameter(t, lime.get_shader_parameter(t))
	mi.material_override = m
	mi.layers = z.call("layers")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(mi)


static func _phial(k: Kit, full: bool) -> String:
	var nm := "phial%d" % int(full)
	if not k.has_part(nm):
		var p := k.part(nm, 14.0)
		p.lathe("obs" if full else "n.wax", PackedVector2Array([V(0.0, 0.0), V(0.022, 0.0), V(0.027, 0.006), V(0.027, 0.070), V(0.016, 0.088), V(0.010, 0.094), V(0.010, 0.112)] if full else [V(0.0, 0.0), V(0.022, 0.0), V(0.027, 0.006), V(0.027, 0.070), V(0.016, 0.088), V(0.010, 0.094), V(0.010, 0.106), V(0.007, 0.106)]), 10)
		if full:
			p.lathe("n.wax", PackedVector2Array([V(0.013, 0.106), V(0.014, 0.118), V(0.0, 0.124)]), 10)
	return nm


## a coat on its peg, seen from in front (its peg at the origin, it hangs down, its face to +z): of the ninth dye there is an outline and nothing in it
const COAT := [[0.055, 0.02], [0.10, -0.03], [0.115, -0.12], [0.10, -0.22], [0.17, -0.27], [0.245, -0.34], [0.275, -0.52], [0.315, -0.86], [0.325, -1.02], [0.262, -1.05], [0.245, -0.90], [0.222, -0.70], [0.235, -0.95], [0.262, -1.30], [0.285, -1.62]]
static func _outline(j: int) -> PackedVector2Array:
	var s := 0.02 * sin(j * 2.3)
	var poly := PackedVector2Array()
	for q: Array in COAT:
		poly.append(V(float(q[0]) + s * -float(q[1]), q[1]))
	for i in range(COAT.size() - 1, -1, -1):
		poly.append(V(-float(COAT[i][0]) + s * -float(COAT[i][1]) - 0.012 * sin(i * 1.7 + j), float(COAT[i][1]) - 0.015 * sin(i + j * 1.1)))
	return poly


static func _coat(k: Kit, key: String, j: int) -> void:
	var half := COAT
	var poly := _outline(j)
	if key == "void":
		O.slab(k, key, poly, -0.03, 0.05)
		return
	# the undyed one: folds in it, for once one can see that there are any
	var rows: Array = []
	for i in 22:
		var y := lerpf(0.02, -1.62, i / 21.0)
		var w := 0.05
		for a in half.size() - 1:
			if a < 6 or a > 10:
				if float(half[a][1]) >= y and float(half[a + 1][1]) <= y:
					w = lerpf(half[a][0], half[a + 1][0], inverse_lerp(half[a][1], half[a + 1][1], y))
		if y < -0.52:
			w = lerpf(0.235, 0.285, inverse_lerp(-0.52, -1.62, y))
		var row := PackedVector3Array()
		for c in 25:
			var u := c / 24.0 * 2.0 - 1.0
			row.append(W(u * w, y, 0.05 * sqrt(maxf(0.0, 1.0 - u * u * 0.96)) + 0.016 * sin(u * 11.0 + y * 1.5) * smoothstep(0.1, -0.9, y)))
		rows.append(row)
	k.sheet(key, rows, false, 1.0, true)
	for g: float in [-1.0, 1.0]:
		k.tube(key, PackedVector3Array([W(g * 0.19, -0.33, 0.02), W(g * 0.262, -0.58, 0.03), W(g * 0.292, -0.86, 0.045), W(g * 0.296, -1.04, 0.05)]), [0.062, 0.056, 0.058, 0.066], 12, true)


# ------------------------------------------------------------------ the horn
static func _horn(z: Node3D, k: Kit) -> void:
	var bell := [[1.40, -9.34], [1.47, -9.29], [1.44, -9.20], [1.24, -9.04], [0.98, -8.84], [0.74, -8.60], [0.55, -8.33], [0.42, -8.04], [0.335, -7.72], [0.285, -7.38], [0.262, -7.0], [0.255, -6.7]]
	var pr := PackedVector2Array()
	for q: Array in bell:
		pr.append(V(q[0], q[1]))
	k.lathe("anc.horn", pr, 56)
	var inn := PackedVector2Array()
	for q: Array in bell:
		inn.append(V(maxf(0.02, float(q[0]) - 0.055), float(q[1]) + 0.02))
	inn[0] = V(1.40, -9.34)
	k.lathe("void", inn, 40, 0.0, TAU, true)
	var line := [W(0, -7.0, 0), W(0, -6.7, 0), W(0.12, -6.15, -0.03), W(0.62, -5.78, -0.16), W(1.6, -5.68, -0.42), W(5.4, -5.62, -1.40), W(7.5, -5.42, -1.95), W(8.45, -4.75, -2.20), W(8.78, -3.4, -2.30), W(8.82, -0.6, -2.34), W(8.86, 1.3, -2.36), W(9.25, 2.5, -2.45), W(10.3, 3.04, -2.62), W(12.2, 3.10, -2.80), W(15.5, 3.10, -2.95), W(17.4, 3.10, -3.0)]
	k.tube("anc.horn", _smooth(line, 7), 0.255, 26)
	var end := [W(17.4, 3.10, -3.0), W(18.4, 3.10, -3.0), W(19.1, 3.07, -3.0), W(19.62, 2.83, -3.0), W(19.84, 2.36, -3.0), W(19.85, 1.80, -3.0), W(19.85, 1.42, -3.0)]
	var pts := _smooth(end, 7)
	var rr: Array = []
	for p in pts:
		rr.append(0.255 + 0.13 * exp(-(p.y - 1.42) / 0.16) * (1.0 if p.x > 19.7 else 0.0))
	k.tube("anc.mouth", pts, rr, 26)
	k.lathe_at("void", V(19.85, -3.0), PackedVector2Array([V(0.385, 1.42), V(0.33, 1.425), V(0.0, 1.70)]), 26)
	# what comes up, and what comes out
	var cy := CylinderMesh.new()
	cy.top_radius = 1.0
	cy.bottom_radius = 1.0
	cy.height = 1.0
	cy.radial_segments = 40
	cy.rings = 60
	cy.cap_top = false
	cy.cap_bottom = false
	var a := cy.get_mesh_arrays()
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	for j in v.size():
		v[j].y = lerpf(POOL, -8.75, v[j].y + 0.5)
	a[Mesh.ARRAY_VERTEX] = v
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	am.custom_aabb = AABB(W(-1.5, POOL, -1.5), W(3, 3, 3))
	var mi := MeshInstance3D.new()
	mi.name = "Rising"
	mi.mesh = am
	var m := ShaderMaterial.new()
	m.shader = load("res://black_ninth/shaders/bn_rise.gdshader")
	m.set_shader_parameter("y0", POOL)
	m.set_shader_parameter("y1", -8.75)
	mi.material_override = m
	mi.layers = z.call("layers")
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(mi)
	z.set_meta("rising", m)
	var fall := Kit.new()
	var fp := PackedVector3Array()
	var fr: Array = []
	for j in 16:
		var t := j / 15.0
		fp.append(W(0.006 * sin(j * 1.3), lerpf(0.92, 0.0, t), 0.006 * cos(j * 1.1)))
		fr.append(lerpf(0.060, 0.022, smoothstep(0.0, 0.35, t)) * (1.0 + 0.10 * sin(j * 2.1)))
	fall.tube("water.deep", fp, fr, 10)
	z.call("mover", "Falling", fall, k.at(W(19.85, 0.66, -3.0)))


static func _smooth(p: Array, n: int) -> PackedVector3Array:
	var r := PackedVector3Array()
	for j in p.size() - 1:
		var a: Vector3 = p[maxi(j - 1, 0)]
		var b: Vector3 = p[j]
		var c: Vector3 = p[j + 1]
		var d: Vector3 = p[mini(j + 2, p.size() - 1)]
		for i in n:
			var t := float(i) / n
			# (centripetal: long and short pieces beside each other, and no loops)
			var t1 := pow(a.distance_to(b), 0.5) if a != b else 1.0
			var t2 := maxf(1e-3, pow(b.distance_to(c), 0.5))
			var t3 := pow(c.distance_to(d), 0.5) if c != d else 1.0
			var m1 := (c - b) if a == b else ((b - a) / t1 - (c - a) / (t1 + t2) + (c - b) / t2) * t2
			var m2 := (c - b) if c == d else ((c - b) / t2 - (d - b) / (t2 + t3) + (d - c) / t3) * t2
			r.append(b * (2 * t * t * t - 3 * t * t + 1) + m1 * (t * t * t - 2 * t * t + t) + c * (-2 * t * t * t + 3 * t * t) + m2 * (t * t * t - t * t))
	r.append(p[p.size() - 1])
	return r


# ------------------------------------------------------------------ the iron platform under the low side of the ring
static func _deck_at() -> Transform3D:      # x outward, z along the rim
	return Kit.radial(deg_to_rad(LOW), 0.0, 11.15)


static func _deck(z: Node3D, k: Kit) -> void:
	var x := _deck_at()
	k.push(x)
	k.bx("n.iron", -0.80, DECK - 0.10, -1.05, 0.80, DECK - 0.04, 1.05, 0.01)
	for j in 11:
		k.bx("n.plank", -0.78, DECK - 0.04, -1.03 + 0.188 * j, 0.78, DECK, -1.03 + 0.188 * j + 0.178, 0.006, "b")
	for a: float in [-0.72, 0.72]:
		for b: float in [-0.95, 0.95]:
			k.tube("n.iron", PackedVector3Array([W(a, 0.0, b * 1.12), W(a, DECK - 0.08, b)]), 0.042, 9, true)
			k.lathe_at("n.iron", V(a, b * 1.12), PackedVector2Array([V(0.13, 0.0), V(0.10, 0.045), V(0.0, 0.05)]), 12)
	for b: float in [-1.0, 1.0]:      # (one stay a side, all leaning the same way: two of them crossed would be a sign)
		k.tube("n.iron", PackedVector3Array([W(-0.72, 0.5, b * 1.10), W(0.72, DECK - 0.7, b * 0.97)]), 0.020, 7, true)
		P.pole(k, W(-0.72, 0.5, b * 1.10), W(-0.065, 2.1, b * 1.041), 0.03)      # (as high as one's head)
	k.tube("n.iron", PackedVector3Array([W(0.72, 0.5, -1.06), W(0.72, 3.2, 1.0)]), 0.020, 7, true)
	P.pole(k, W(0.72, 0.5, -1.06), W(0.72, 2.1, 0.161), 0.03)
	# rails at its ends; toward the ring there is one bar
	for b: float in [-1.0, 1.0]:
		k.tube("n.iron", Kit.bend(PackedVector3Array([W(-0.76, DECK, b), W(-0.76, DECK + 1.02, b), W(0.76, DECK + 1.02, b), W(0.76, DECK, b)]), 0.12), 0.019, 8, true)
		k.tube("n.iron", PackedVector3Array([W(-0.76, DECK + 0.52, b), W(0.76, DECK + 0.52, b)]), 0.012, 6)
	k.tube("n.iron", PackedVector3Array([W(-0.76, DECK + 0.86, -1.0), W(-0.76, DECK + 0.86, 1.0)]), 0.019, 8)
	# a lamp on the rail by the ladder, for whoever comes up with the cloth. (It stands back: at the front it turned bone into varnished wood)
	k.bx("n.iron", 0.50, DECK + 1.032, -1.05, 0.62, DECK + 1.040, -0.95, 0.002)
	O.light_butter(k, W(0.56, DECK + 1.040, -1.0), 0.0, 1.1)
	z.call("omni", x * W(0.52, DECK + 1.30, -0.94), Color(1.0, 0.82, 0.60), 0.5, 2.3, {"att": 1.1, "fog": 0.05, "spec": 0.3})
	# and one on a crane's neck, out over the ring: here it is looked after, and whatever goes by goes by in the light
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(-0.78, DECK + 0.10, 1.075), W(-0.78, DECK + 1.95, 1.09), W(-0.84, DECK + 2.36, 1.12), W(-1.08, DECK + 2.34, 1.15), W(-1.08, DECK + 2.24, 1.15)]), 0.14), 0.015, 8, true)
	for y: float in [0.52, 1.00]:
		k.lathe_at("n.brz", V(-0.78, 1.080), PackedVector2Array([V(0.017, DECK + y - 0.025), V(0.027, DECK + y - 0.02), V(0.027, DECK + y + 0.02), V(0.017, DECK + y + 0.025)]), 10)
	k.push(Transform3D(Basis(Vector3.BACK, -0.27) * Basis(Vector3.RIGHT, 0.34), W(-1.08, DECK + 2.24, 1.15)))
	k.lathe("n.iron", PackedVector2Array([V(0.150, -0.150), V(0.154, -0.142), V(0.110, -0.060), V(0.040, -0.004), V(0.0, 0.0)]), 20)
	k.lathe("n.brz", PackedVector2Array([V(0.148, -0.150), V(0.104, -0.062), V(0.034, -0.012), V(0.0, -0.010)]), 20, 0.0, TAU, true)
	k.pop()
	k.lathe_at("n.iron", V(-1.095, 1.115), PackedVector2Array([V(0.0, DECK + 2.02), V(0.030, DECK + 2.024), V(0.042, DECK + 2.05), V(0.036, DECK + 2.05), V(0.0, DECK + 2.036)]), 12)
	k.tube("n.iron", PackedVector3Array([W(-1.095, DECK + 2.045, 1.155), W(-1.09, DECK + 2.14, 1.175)]), 0.004, 5, true)
	k.put(O.flame(k, 0.020, 0.062), k.at(W(-1.095, DECK + 2.045, 1.115)))
	z.call("spot", x * W(-1.05, DECK + 2.05, 1.10), x * W(-1.75, DECK - 0.55, -0.35), Color(1.0, 0.82, 0.60), 3.0, 5.0, 52.0, {"att": 1.0, "fog": 0.08, "spec": 0.2, "edge": 0.8})
	k.sol_box(-0.82, DECK - 0.12, -1.07, 0.82, DECK, 1.07)
	k.sol_box(-0.90, DECK, -1.07, -0.76, DECK + 1.1, 1.07)
	k.sol_box(-0.82, DECK, -1.12, 0.82, DECK + 1.1, -0.99)
	k.sol_box(-0.82, DECK, 0.99, 0.82, DECK + 1.1, 1.12)
	k.sol_box(0.80, DECK, 0.34, 0.90, DECK + 1.1, 1.07)
	k.sol_box(0.80, DECK, -1.07, 0.90, DECK + 1.1, -0.34)
	for a: float in [-0.72, 0.72]:
		for b: float in [-1.02, 1.02]:
			k.sol_cyl(W(a, 0, b), 0.07, DECK)
	# the ladder, on the side of the wall; a cloth over its top rung
	for b: float in [-0.23, 0.23]:
		k.tube("n.pale", PackedVector3Array([W(1.32, 0.0, b), W(0.88, DECK + 0.95, b)]), 0.028, 8, true)
		P.pole(k, W(1.32, 0.0, b), W(1.157, 2.1, b), 0.03)
	for j in 20:
		var y := 0.28 + (DECK + 0.04 - 0.28) * j / 19.0
		var xx := lerpf(1.32, 0.88, y / (DECK + 0.95))
		k.tube("n.pale", PackedVector3Array([W(xx, y, -0.23), W(xx, y, 0.23)]), 0.016, 6)
	var cl: Array = []
	for j in 7:
		var row := PackedVector3Array()
		for c in 5:
			row.append(W(0.925 + 0.02 * sin(j * 0.9), DECK + 0.62 - 0.055 * j, -0.05 + 0.055 * c + 0.012 * sin(j + c)))
		cl.append(row)
	k.sheet("c.wool", cl, false, 1.0, true)
	k.pop()
	var foot := x * W(1.75, 0.05, 0.0)
	var top := x * W(0.25, DECK + 0.05, 0.0)
	z.call("use", x * W(1.35, 1.35, 0), "Climb the ladder", func(_c: Dictionary) -> bool:
		(z.get("host") as Node).call("haul_in", z.get("id"), [foot, x * W(1.42, 0.4, 0), x * W(1.02, DECK + 0.1, 0), top], 3.6, {"look": MID})
		(z.get("host") as Node).call("sound", "wood", z.to_global(foot), 0.5)
		return true, {"reach": 1.9, "until": func() -> bool: return _feet(z).y > 2.0})
	z.call("use", x * W(0.62, DECK + 0.7, 0), "Climb down", func(_c: Dictionary) -> bool:
		(z.get("host") as Node).call("haul_in", z.get("id"), [top, x * W(1.02, DECK + 0.1, 0), x * W(1.42, 0.4, 0), foot], 3.2, {})
		return true, {"reach": 1.4, "toward": x * W(1.2, DECK - 0.6, 0), "until": func() -> bool: return _feet(z).y < 2.0})


static func _feet(z: Node3D) -> Vector3:
	var h: Node = z.get("host")
	if h == null:
		return Vector3.ZERO
	return z.to_local(h.call("eye_feet"))


# ------------------------------------------------------------------ what stands about
static func _thorn(k: Kit, v: int) -> String:
	var nm := "thorn%d" % v
	if not k.has_part(nm):
		var p := k.part(nm, 24.0)
		var L: float = [0.16, 0.34, 0.62, 1.05][v]
		var pts := PackedVector3Array()
		var rr: Array = []
		for i in 9:
			var y := i / 8.0
			pts.append(W(L * (y - 0.5), 0.012 + 0.10 * L * y * (1.0 - y), 0.05 * L * sin(y * 2.0)))
			rr.append((0.0035 + 0.016 * L) * pow(1.0 - y, 0.85) + 0.0005)
		p.tube("obs", pts, rr, 7, true)
	return nm


static func _about(z: Node3D, k: Kit) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	# what it sheds, all round; and the heap somebody has swept together, with the broom and the basket
	for j in 120:
		var a := rng.randf() * TAU
		var r := edge(a) + 0.5 + 5.2 * pow(rng.randf(), 1.6)
		k.put(_thorn(k, [0, 0, 1, 1, 1, 2][j % 6]), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), pol(a, minf(r, 14.9), 0.045)))
	var h := W(-6.06, 0.0, 13.23)      # (the rock lies .03 to .04 high as far as 15 m from the middle, and climbs from there: the first heap was inside it, and the broom, and both stools)
	for j in 130:
		var a := rng.randf() * TAU
		var u := pow(rng.randf(), 0.6)
		var up := 0.30 * pow(1.0 - u, 1.2) * rng.randf_range(0.5, 1.0)
		k.put(_thorn(k, [0, 1, 1, 2][j % 4]), Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3(0, 0, 1), rng.randf_range(-0.35, 0.35)), h + pol(a, u * 0.62, 0.05 + up)))
	k.put(Beds.basket(k, 0.26, 0.34), k.at(W(-5.18, 0.035, 13.86)))
	k.sol_cyl(W(-5.18, 0.0, 13.86), 0.25, 0.42)
	k.sol_cyl(h, 0.42, 0.22)
	for j in 26:
		var a := rng.randf() * TAU
		k.put(_thorn(k, 1 + int(j % 9 == 0)), Transform3D(Basis(Vector3.UP, a) * Basis(Vector3(0, 0, 1), rng.randf_range(1.10, 1.52)), W(-5.18, 0.24 + 0.06 * rng.randf(), 13.86) + pol(-a, 0.13 * sqrt(rng.randf()), 0.0)))
	k.put(P.broom(k), Transform3D(Basis(Vector3(0.891, 0.0, 0.454), 0.355), W(-7.15, 0.235, 14.03)))      # (against the wall, on the foot of the rock)
	# two stools with one leg: by day they lie on their sides, by night somebody has set each up and sits on it (bn_sim_stage.gd); a bowl beside each, and one light for both
	var stools: Array = []
	for j in 2:
		var q := Kit.new()
		var st := q.part("onelegged", 0.0)
		st.lathe("n.plank", PackedVector2Array([V(0.0, 0.41), V(0.15, 0.41), V(0.165, 0.42), V(0.165, 0.445), V(0.15, 0.455), V(0.0, 0.44)]), 20)
		st.lathe("n.pale", PackedVector2Array([V(0.0, 0.0), V(0.022, 0.004), V(0.030, 0.03), V(0.026, 0.27), V(0.040, 0.41)]), 12)
		q.put("onelegged", Transform3D.IDENTITY)
		var lies := Transform3D(Basis(Vector3.UP, [2.6, -1.823][j]) * Basis(Vector3(0, 0, 1), PI * 0.5 - 0.31), [W(-10.35, 0.045, 10.75), W(-12.1, 0.045, 8.2)][j])
		var f := W(sin(float(HUM_YAW[j])), 0, cos(float(HUM_YAW[j])))      # (which way he looks: his robe falls before the seat, and not behind it)
		stools.append([z.call("mover", "Stool%d" % j, q, lies), lies, k.at((HUM[j] as Vector3) - f * 0.17 + W(0, 0.04, 0))])
		k.put(P.bowl(k, "n.brz", 0.06), k.at([W(-10.02, 0.035, 9.86), W(-11.42, 0.035, 8.16)][j]))
	z.set_meta("stools", stools)
	O.light_butter(k, W(-10.80, 0.035, 9.12))
	z.call("omni", W(-10.80, 0.36, 9.12), WARM, 0.62, 3.2, {"att": 1.2, "fog": 0.2, "spec": 0.4})
	# its tea: a low black table that somebody has made as low as they could
	k.put(P.lowtable(k, 0.62, 0.36, 0.20), k.at(W(6.75, 0, 11.55), 0.9))
	# the end of the rope, and as much of it as was left over
	var rp := PackedVector3Array()
	for j in 34:
		var t := j / 33.0
		rp.append(W(-9.9 + 0.02 * sin(j * 1.3), lerpf(19.2, 0.12, t), -9.9 + 0.02 * cos(j * 1.1)))
	k.tube("n.rope", rp, 0.022, 7, true)
	k.ball("n.rope", W(-9.9, 0.20, -9.9), 0.055, 9, 1.3)


# ------------------------------------------------------------------ light
static func _light(z: Node3D) -> void:
	z.call("omni", W(22.6, 2.45, 0.9), WARM, 0.95, 8.0, {"shadow": true, "cube": true, "att": 0.9, "fog": 0.0, "spec": 0.4, "bias": 0.03})      # (under its bowl: from above, the bowl kept all of the floor and the coats in the dark)
	z.call("omni", W(22.6, 3.45, 0.9), WARM, 1.0, 5.5, {"att": 0.8, "fog": 0.0, "spec": 0.0})      # (and what goes up from it, to the beams)
	# (the ring's eight lamps see nothing but the Guest, the horn and the platform in their way: this keeps them out of the last room, but for its door)
	for q: Array in [[-5.2, -0.75, 0.0, 5.4], [0.75, 5.2, 0.0, 5.4], [-0.75, 0.75, 2.3, 5.4], [-0.745, 0.745, -0.1, 2.3]]:      # (the last stands behind its leaf, which throws them no shadow)
		var bx := BoxMesh.new()
		bx.size = W(0.3 if float(q[2]) >= 0.0 else 0.04, float(q[3]) - float(q[2]), float(q[1]) - float(q[0]))
		var no := MeshInstance3D.new()
		no.name = "NoRingLight%d" % int(float(q[0]) * 1000.0 + 6000.0)
		no.mesh = bx
		no.position = W(17.55 if float(q[2]) >= 0.0 else 17.30, (float(q[2]) + float(q[3])) * 0.5, (float(q[0]) + float(q[1])) * 0.5)
		no.layers = Kit.STANDS
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		no.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		z.add_child(no)
	z.call("omni", W(22.72, 2.22, -4.12), WARM, 0.6, 3.4, {"att": 1.2, "fog": 0.0, "spec": 0.4})      # (the one on the phials)
	z.call("omni", W(23.1, 1.1, -0.2), WARM, 0.45, 3.4, {"fog": 0.0, "spec": 0.4})
	z.call("area", W(26.40, 1.15, 0.0), W(-1.0, -0.10, 0.0), 8.4, 1.9, WARM, 0.85, 7.5, {"att": 1.0, "fog": 0.0, "spec": 0.0})      # what the white wall gives back of its nine wicks (bn_wicks.gdshader): the coats are holes, and one sees a hole by what is round it
	z.call("spot", W(26.02, 0.03, coat_z(8) - 0.05), W(26.47, 1.35, coat_z(8)), WARM, 1.5, 3.2, 30.0, {"att": 0.6, "fog": 0.0, "spec": 0.1, "edge": 0.7})      # (and the one coat that has folds has them from below)
	z.call("omni", W(20.95, 2.25, -2.0), WARM, 1.25, 5.0, {"fog": 0.0, "spec": 0.3})      # and by the horn's mouth
	z.call("spot", W(17.6, 2.15, 0.0), W(13.0, 0.0, 0.3), WARM, 2.2, 7.5, 34.0, {"att": 0.9, "fog": 0.25, "spec": 0.4})      # what comes out of its door
	z.call("omni", MID + W(0, -3.6, 0), Color(1.0, 0.06, 0.04), 0.35, 7.5, {"att": 1.0, "fog": 0.10, "spec": 0.2, "name": "Under"})
	z.call("spot", MID + W(0, 2.2, 0), MID + W(0, 14.0, 0), Color(0.55, 0.58, 0.72), 1.0, 20.0, 72.0, {"att": 0.6, "fog": 0.0, "spec": 0.08, "edge": 0.9, "nogi": true, "name": "Roof"})      # (the ring's eight shine inward and down, leaving the vault rock above black)
	z.call("bounce", W(0.0, 6.4, 0.0), W(35.6, 35.6, 35.6), {"energy": 1.35, "prop": 0.7, "without": ["flame", "water.deep"], "once": true})
	z.call("bounce", W(22.65, 4.6, 0.0), W(9.6, 9.6, 9.6), {"energy": 1.35, "prop": 0.6, "without": ["flame", "void"], "more": true, "sub": VoxelGI.SUBDIV_64, "once": true})
	z.call("bounce", W(-24.5, 3.4, 15.0), W(21.6, 21.6, 21.6), {"energy": 1.35, "prop": 0.6, "without": ["flame"], "more": true, "sub": VoxelGI.SUBDIV_128, "once": true})
	z.call("bounce", W(-37.7, 19.3, 23.0), W(5.2, 20.8, 5.2), {"energy": 1.35, "prop": 0.6, "without": ["flame"], "more": true, "sub": VoxelGI.SUBDIV_128, "once": true})      # the way down, inside the ninth vat
	z.call("probe", W(0, 4.0, 0), W(35.0, 33.0, 35.0), {"off": W(0, -2.4, 12.6), "far": 40.0})
	z.call("probe", W(22.3, 2.6, 0), W(8.8, 5.4, 9.4), {"far": 12.0})
	z.call("dust", W(0, 3.0, 0), W(26.0, 14.0, 26.0), 260, Color(0.75, 0.72, 0.80), 0.010)


# ------------------------------------------------------------------ the Guest and what it is kept by
const ARMS := [
	# its long hand, which lies on the rim
	{"at": Vector3(0.80, -0.62, 0.30), "up": 2.35, "fore": 2.45, "hand": 0.86, "w": 0.072, "to": Vector3(1.45, -1.13, 3.95), "pole": Vector3(1, 0.75, -0.2), "palm": Basis(Vector3(0.970, 0, -0.243), Vector3(0.243, -0.05, 0.969), Vector3(-0.012, -0.999, -0.048)), "curl": 0.12, "idle": 0.35},
	# the hand that holds the threads
	{"at": Vector3(-0.70, -0.15, -0.70), "up": 2.0, "fore": 2.0, "hand": 0.80, "w": 0.066, "to": Vector3(-2.55, 1.25, -1.75), "pole": Vector3(-0.2, -1, -0.6), "palm": Basis(Vector3(0.42, 0.25, 0.87), Vector3(-0.30, 0.95, -0.12), Vector3(-0.86, -0.21, 0.47)), "curl": 0.10, "idle": 0.5},
	# one that hangs, and trails its fingers over the pool; and one it has its chin in, when it has a chin on that side (both as they are when its face is toward +z)
	{"at": Vector3(0.80, -0.55, -0.20), "up": 1.9, "fore": 2.2, "hand": 0.82, "w": 0.066, "to": Vector3(1.30, -3.85, 0.45), "pole": Vector3(1, 0.1, -0.3), "palm": Basis(Vector3(-0.302, -0.084, -0.950), Vector3(-0.099, -0.988, 0.119), Vector3(-0.948, 0.130, 0.290)), "curl": 0.35, "idle": 1.0},
	{"at": Vector3(-0.78, -0.60, -0.10), "up": 2.0, "fore": 2.1, "hand": 0.80, "w": 0.066, "to": Vector3(-1.14, -0.98, 0.74), "pole": Vector3(-0.75, -1, -0.1), "palm": Basis(Vector3(-0.657, 0.472, -0.588), Vector3(0.400, 0.879, 0.260), Vector3(0.640, -0.065, -0.766)), "curl": 0.30, "idle": 0.6},
]


static func _guest(z: Node3D, k: Kit) -> void:
	var arms: Array = []
	for a: Dictionary in ARMS:
		var b := a.duplicate(true)
		b["palm"] = (a["palm"] as Basis).orthonormalized()
		arms.append(b)
	var lay: int = int(z.call("layers"))
	var u: Node3D = Urchin.make({"r": BALL, "arms": arms, "auto": false, "layers": lay | Kit.STANDS, "take": 0.28, "spines": [130, 380, 1200], "long": [0.95, 2.05], "mid": [0.32, 0.80], "short": [0.08, 0.20], "thick": 1.35, "column": 3.0, "teeth": 0.5})
	u.position = MID
	z.add_child(u)
	for nm: String in ["Short", "Hair"]:      # (what is too fine to be seen in a shadow is not drawn into eight of them)
		(u.get_node(nm) as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c: Node in (u.get("face") as Node).get_children():
		(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring: Node3D = Ancient.make(z, {"at": MID, "low": deg_to_rad(-LOW), "casts": Kit.STANDS, "e": 46.0, "range": 34.0, "angle": 33.0, "att": 0.75, "fog": 0.035, "spec": 0.5, "each": [1.3, 0.95, 0.8, 0.95, 0.95, 1.5, 1.5, 0.62, 1.0]})
	z.add_child(ring)
	ring.set("turn", 0.62)
	ring.call("step", 0.0)
	z.set_meta("ring", ring)
	var metal := func(only: String) -> Array:      # (what is outlined of it: the ring's own metal, or the one of its nine places that is empty; never its rays)
		return ring.get_node("Spin").get_children().filter(func(c: Node) -> bool: return str(c.name).begins_with(only))
	var hand := {"t": -9.0, "out": []}
	var lies := func() -> Array:      # (as it lies when one begins to look at it: it breathes, and hardly moves)
		var now := Time.get_ticks_msec() * 0.001
		if now - float(hand["t"]) > 1.0:
			hand["out"] = _hand(z, u)
		hand["t"] = now
		return hand["out"]
	z.set_meta("lines", {"push it back": metal.bind("Part"), "set the prism in the ninth": metal.bind("Part8"), "ninth": metal.bind("Part8"), "hand": lies})
	z.set_meta("guest", u)
	var S := {"z": z, "u": u, "ring": ring, "t": 0.0, "gaze": 0.0, "eyes": -1.0, "gone": -1.0, "was": false, "stood": false, "slack": 0.0, "up": 1.0, "on": 1.0, "drum": 6.0, "pluck": Vector4(-1, 0, 0, 0), "reach": 0.0, "clear": 0.0, "fell": null, "dream": 0, "busy": false}
	z.set_meta("deep", S)
	z.call("tick", func(dt: float) -> void: _live(S, dt))
	_uses(z, k, S)
	_state(S)


## the shape of the hand that lies on the rim: what of its one skin is there, bones and all
static func _hand(z: Node3D, u: Node3D) -> Array:
	var skin := u.find_child("ArmSkin", true, false) as MeshInstance3D
	if skin == null:
		return []
	if not skin.has_meta("arrays"):
		skin.set_meta("arrays", skin.mesh.surface_get_arrays(0))
	var A: Array = skin.get_meta("arrays")
	var P: PackedVector3Array = A[Mesh.ARRAY_VERTEX]
	var B: PackedInt32Array = A[Mesh.ARRAY_BONES]
	var H: PackedFloat32Array = A[Mesh.ARRAY_WEIGHTS]
	var X: PackedInt32Array = A[Mesh.ARRAY_INDEX]
	var sk := skin.get_parent() as Skeleton3D
	var to := z.global_transform.affine_inverse() * sk.global_transform
	var own := sk.get_bone_count() / ARMS.size()      # (the bones of the first arm, the long one)
	var bones: Array = []
	for j in own:
		bones.append(to * sk.get_bone_global_pose(j) * skin.skin.get_bind_pose(j))
	var m := B.size() / P.size()
	var box := AABB(W(1.9, -0.3, 10.0), W(5.0, 1.9, 3.8))
	var at := PackedVector3Array()
	at.resize(P.size())
	var there := PackedByteArray()
	there.resize(P.size())
	for j in P.size():
		if B[j * m] >= own:
			continue
		var p := Vector3.ZERO
		for e in m:
			var w := H[j * m + e]
			if w > 0.0:
				p += (bones[B[j * m + e]] as Transform3D) * P[j] * w
		at[j] = p
		there[j] = int(box.has_point(p))
	var v := PackedVector3Array()
	for j in range(0, X.size(), 3):
		if there[X[j]] and there[X[j + 1]] and there[X[j + 2]]:
			for e in 3:
				v.append(at[X[j + e]])
	return [Highlight.cut_ready(v, PackedInt32Array(range(v.size())), z.global_transform)] if not v.is_empty() else []


static func _cam(z: Node3D) -> Transform3D:
	var h: Node = z.get("host")
	var c: Variant = h.get("cam") if h != null else null
	return z.global_transform.affine_inverse() * (c as Node3D).global_transform if c is Node3D and (c as Node3D).is_inside_tree() and z.is_inside_tree() else Transform3D(Basis.IDENTITY, W(-13, 1.6, 6))


static func _live(S: Dictionary, dt: float) -> void:
	var z: Node3D = S["z"]
	var u: Node3D = S["u"]
	var ring: Node3D = S["ring"]
	var host: Node = z.get("host")
	S["t"] = float(S["t"]) + dt
	var t: float = S["t"]
	if float(S["gone"]) >= 0.0:
		_go(S, dt)
	ring.call("step", dt)
	var x := _cam(z)
	var p := x.origin
	var here := V(p.x, p.z).length() < WALL + 0.6 and p.y > -3.0 and p.y < 12.0
	if u.visible:
		var to := u.position - p
		var d := to.length()
		var face := u.position + u.basis * ((u.call("facing") as Vector3) * z.global_transform.basis if u.is_inside_tree() else Vector3.BACK) * BALL * 0.9
		var ang := (-x.basis.z).angle_to((face - p).normalized())
		var want: Dictionary = u.get("want")
		if float(S["eyes"]) >= 0.0:
			_held(S, dt, p)
		elif float(S["gone"]) < 0.0:
			if here:
				u.call("attend", z.to_global(p), clampf(1.0 - (d - 8.0) / 9.0, 0.0, 1.0), ang < 0.62)
			else:
				u.call("alone")
			var stops: bool = not bool(ring.get("bringing")) and float(ring.get("want")) == 0.0      # (somebody has stopped it. When it rests of itself, that is another thing)
			if here and bool(ring.get("bringing")):      # it does not breathe
				want.merge({"lid": 1.0, "grin": 0.12, "gape": 0.0, "shut": 0.0, "spread": 0.92, "quake": 0.12, "lean": 1.0}, true)
			elif stops:      # it has never been able to help itself when the lights stand still
				want.merge({"lid": 1.0, "grin": 0.0, "gape": 0.0, "shut": 1.0, "spread": 0.45, "quake": 2.6, "lean": 0.0}, true)
			elif here and _feet(z).y > 3.0:      # whoever climbs up to it is given all of it
				var n := clampf(1.0 - (d - 9.0) / 9.0, 0.0, 1.0)
				want.merge({"lid": 0.72 + 0.28 * n, "grin": 0.70 + 0.30 * n, "gape": 0.16 + 0.40 * n * (0.6 + 0.4 * sin(t * 0.31)), "shut": 0.0, "spread": 1.0, "quake": 1.0}, true)
			elif here:      # and from the floor there are two red points, and they are on one
				want.merge({"lid": 0.50 + 0.14 * clampf(1.0 - (d - 9.0) / 7.0, 0.0, 1.0), "grin": 0.0, "gape": 0.0, "shut": 1.0, "spread": 1.0, "quake": 1.0}, true)
			else:
				want.merge({"lid": 0.40, "grin": 0.10, "gape": 0.0, "shut": 1.0, "spread": 0.9, "quake": 0.7}, true)
			S["up"] = move_toward(float(S["up"]), -1.0 if stops else 1.0, dt * 0.8)
			S["on"] = move_toward(float(S["on"]), 0.0 if stops else 1.0, dt * 0.22)
			if stops != bool(S["stood"]):
				S["stood"] = stops
				if not stops and here and host != null:
					host.call("toast", "It has remembered", "The colours go on round the wall. So does the smile.", 6.0)
				if host != null:
					host.call("sound", "deep.stop" if stops else "deep.hum", z.to_global(MID), 1.0)
			# five seconds of its eyes are enough (unless it is holding its breath to bring the ninth socket round for the prism)
			if here and not bool(ring.get("bringing")) and d < 15.0 and ang < 0.10 and bool(host != null and host.get("walk_mode")) and not bool(host.call("has", "deep.eyes")):
				S["gaze"] = float(S["gaze"]) + dt
				if float(S["gaze"]) > 5.0:
					hold(S)
			else:
				S["gaze"] = maxf(0.0, float(S["gaze"]) - dt * 2.0)
		# it drums with its fingers
		S["drum"] = float(S["drum"]) - dt
		var lift := [0.0, 0.0, 0.0, 0.0, 0.0]
		var dr := 1.9 - float(S["drum"])
		if float(S["drum"]) < 1.9:
			for f in 4:
				for r in 2:
					var q := (dr - 0.13 * (3 - f) - 0.72 * r) / 0.16
					lift[f] = maxf(lift[f], maxf(0.0, 1.0 - q * q) * 0.75)
			if float(S["drum"]) < 0.0:
				S["drum"] = 7.0 + 6.0 * P.h1(int(t), 2)
		var L: Array = u.get("limbs")
		L[0]["lift"] = lift
		# (the two that have nothing to do are where they are to its face, whichever way it has turned that)
		var fc: Vector3 = u.get("_q") * Vector3.BACK
		var B := Basis(Vector3.UP, atan2(fc.x, fc.z))
		for j in ([2, 3] if not bool(S["busy"]) else [3]):
			for q: String in ["at", "to", "pole"]:
				L[j][q] = B * (ARMS[j][q] as Vector3)
			L[j]["palm"] = B * (ARMS[j]["palm"] as Basis).orthonormalized()
		var l2 := [0.0, 0.0, 0.0, 0.0, 0.0]
		for f in 5:
			l2[f] = 0.30 * pow(maxf(0.0, sin(t * (0.7 + 0.13 * f) + f * 2.1)), 14.0)
		var pl: Vector4 = S["pluck"]
		if pl.x >= 0.0 and pl.y > 1.6 and pl.y < 2.6:
			l2[int(pl.z)] = 0.9 * sin((pl.y - 1.6) * PI)
		L[1]["lift"] = l2
		u.call("step", dt)
	# the threads
	var m: ShaderMaterial = z.get_meta("threads")
	m.set_shader_parameter("t", t)
	m.set_shader_parameter("slack", S["slack"])
	m.set_shader_parameter("shake", (1.0 if bool(S["stood"]) else 0.0) * (1.0 - float(S["slack"])))
	var pk: Vector4 = S["pluck"]
	if pk.x >= 0.0:
		pk.y += dt
		if pk.y > 6.0:
			pk.x = -1.0
		S["pluck"] = pk
	m.set_shader_parameter("plucked", pk)
	if u.visible and z.is_inside_tree():
		var tips := PackedVector3Array([Vector3.ZERO])
		for f in 5:
			tips.append(u.to_global(u.call("fingertip", 1, f)))
		m.set_shader_parameter("tip", tips)
	(z.get_meta("thread9") as ShaderMaterial).set_shader_parameter("t", t)
	var b9: Array = z.get_meta("bell9")
	if float(b9[2]) < 6.0:
		b9[2] = float(b9[2]) + dt
		(b9[0] as Node3D).transform = (b9[1] as Transform3D) * Transform3D(Basis(Vector3(1, 0, 0), 0.55 * exp(-float(b9[2]) * 0.9) * sin(float(b9[2]) * 11.0)), Vector3.ZERO)
	var ri: ShaderMaterial = z.get_meta("rising")
	ri.set_shader_parameter("t", t)
	ri.set_shader_parameter("up", S["up"])
	ri.set_shader_parameter("on", S["on"])


## IT HAS ONE'S EYE. One cannot move; each time one blinks it is nearer; then it is an hour and a half later, and it is where it was
const HOLD := 7.4
const BLINKS := [1.5, 2.9, 4.2, 5.3, 6.2]

static func hold(S: Dictionary) -> void:
	var z: Node3D = S["z"]
	var host: Node = z.get("host")
	if host == null or float(S["eyes"]) >= 0.0 or float(S["gone"]) >= 0.0 or not (host.get("haul_now") as Dictionary).is_empty() or not bool(host.get("walk_mode")):
		return
	S["eyes"] = 0.0
	S["gaze"] = 0.0
	S["blink"] = 0
	host.call("set_flag", "deep.eyes")
	var at: Vector3 = z.to_local((host.get("walker") as Node3D).global_position)
	S["held"] = at
	host.call("haul_in", z.get("id"), [at, at], HOLD + 0.4, {"look": MID})
	host.call("sound", "deep.hold", z.to_global(MID), 1.0)


static func _held(S: Dictionary, dt: float, p: Vector3) -> void:
	var z: Node3D = S["z"]
	var u: Node3D = S["u"]
	var host: Node = z.get("host")
	S["eyes"] = float(S["eyes"]) + dt
	var t: float = S["eyes"]
	var want: Dictionary = u.get("want")
	want.merge({"lid": 1.0, "quake": 0.15, "grin": minf(1.0, 0.3 + t * 0.12), "gape": clampf((t - 3.6) * 0.32, 0.0, 1.0), "shut": 0.0 if t > 1.5 else 1.0, "spread": 1.0}, true)      # (from the first time one blinks it has a mouth)
	u.call("attend", z.to_global(p), clampf(t / 5.0, 0.0, 1.0), true)
	var n: int = S["blink"]
	if n < BLINKS.size() and t >= float(BLINKS[n]):
		S["blink"] = n + 1
		host.set("dark", 1.0)
		var to := p - MID
		var far := to.length() - BALL * 1.42
		u.position = MID + to.normalized() * far * [0.24, 0.48, 0.68, 0.86, 1.0][n]
		(u.get("now") as Dictionary).merge(want, true)
		host.call("sound", "deep.nearer", z.to_global(u.position), 0.6 + 0.1 * n)
	if t >= HOLD:
		S["eyes"] = -1.0
		u.position = MID
		host.set("haul_now", {})      # (it lets go: no time passes while something has hold of one)
		var back := func() -> void:
			host.call("give", "quill", 1)
			host.call("toast", "Somebody has trimmed the lamps", "It is an hour and a half later. You are standing where you stood, and there is a thorn in your pocket.", 11.0)
		if host.has_method("pass_time"):
			host.call("pass_time", 1.5, "It smiles", "There was something that you were about to say.", back)
		else:
			back.call()


# ------------------------------------------------------------------ what can be done here
static func _uses(z: Node3D, k: Kit, S: Dictionary) -> void:
	var host: Node = z.get("host")
	var ring: Node3D = S["ring"]
	var gone := func() -> bool: return host != null and bool(host.call("has", "guest.gone"))
	for a: float in [128.0, 92.0, 52.0, -28.0, -70.0, -115.0, -160.0]:
		z.call("use", pol(deg_to_rad(a), 12.4, 1.45), "Look it in the eyes", func(_c: Dictionary) -> bool:
			hold(S)
			return true, {"reach": 3.0, "toward": MID, "view": true, "wide": 1.3, "box": [-2.4, 1.6, -2.4, 2.4, 6.4, 2.4], "until": func() -> bool: return gone.call() or float(S["eyes"]) >= 0.0})
	# the ring
	var dk := _deck_at()
	var at_ring := dk * W(-0.75, HANDS, 0)
	z.call("use", at_ring, "Push it back", func(_c: Dictionary) -> bool:
		ring.call("push", 60.0)
		host.call("sound", "deep.push", z.to_global(at_ring), 1.0)
		host.call("toast", "It gives", "The colours stand still on the wall. Behind the ring somebody has stopped smiling.", 8.0)
		return true, {"reach": 1.9, "first": 0.5, "until": func() -> bool: return gone.call() or float(ring.get("want")) == 0.0 or host.call("carries", "prism") or _feet(z).y < 3.0})
	z.call("use", at_ring, "Set the prism in the ninth", func(_c: Dictionary) -> bool:
		var n: Array = ring.call("at_low")
		if int(n[0]) != 8 or absf(float(n[1])) > 0.20:
			host.call("toast", "Wait for it", "It has begun to turn faster. The empty one is on its way round.", 5.0)
			return true
		if not bool(host.call("hand_over", "prism")):
			return true
		host.call("set_flag", "guest.gone")
		S["gone"] = 0.0
		host.call("sound", "deep.set", z.to_global(at_ring), 1.0)
		return true, {"reach": 2.1, "first": 0.5, "until": func() -> bool: return gone.call() or not bool(host.call("carries", "prism")) or _feet(z).y < 3.0})
	z.call("tick", func(_dt: float) -> void:      # it knows what one has in one's bag. It brings the place for it, and holds it there
		if host != null and not gone.call():
			ring.call("bring", _feet(z).y > 3.0 and V(_feet(z).x, _feet(z).z).distance_to(V(dk.origin.x, dk.origin.z)) < 1.6 and bool(host.call("carries", "prism"))))
	# a thread
	for q: Array in [[0, 0.20], [1, 0.16], [2, 0.24]]:
		var a := _tooth(q[0], q[1])
		var b := _tooth(int(q[0]) + 1, q[1])
		var p := a.lerp(b, 0.30)
		z.call("use", p, "Touch a thread", func(_c: Dictionary) -> bool:
			var owns: Array = z.get_meta("owns")
			var n := int(S["dream"])
			S["dream"] = n + 1
			S["pluck"] = Vector4(owns[(n * 97 + 13) % owns.size()], 0.0, n % 5, 0)
			host.call("sound", "deep.thread", z.to_global(p), 0.8)
			host.call("toast", "Not yours", DREAMS[n % DREAMS.size()], 6.5)
			return true, {"reach": 1.7, "until": gone})
	# the one that is white
	var bp := _at(COMBS[1]) * W(-1.27, 1.60, 0)
	z.call("use", bp, "Ring it", func(_c: Dictionary) -> bool:
		var b9: Array = z.get_meta("bell9")
		if float(b9[2]) < 3.0:
			return true
		b9[2] = 0.0
		host.call("sound", "bell", z.to_global(bp), 0.16)
		host.call("toast", "One small note", "A long way up another answers it; and then one that is not a bell.", 7.0)
		return true, {"reach": 1.7, "until": gone})
	# the ninth dip
	var tr := W(20.45, 0.9, -2.6)
	z.call("use", tr, "Fill a phial", func(_c: Dictionary) -> bool:
		if bool(host.call("give", "ninth", 1)):
			host.call("toast", "It climbs", "It goes in by itself, and up the glass a little way, to look.", 6.0)
			host.call("sound", "water", z.to_global(tr), 0.4)
		return true, {"reach": 1.9, "until": gone})
	z.call("use", tr, "Drink", func(_c: Dictionary) -> bool:
		host.call("toast", "Water", "It tastes of a well, and a long way down in it of iron.", 6.0)
		host.call("sound", "water", z.to_global(tr), 0.5)
		return true, {"reach": 1.9, "until": func() -> bool: return not gone.call()})
	# whoever steps off is put back
	z.call("snare", W(0, -5.0, 0), W(9.4, 3.0, 9.4), func() -> void: _caught(S), {"again": true})


## a black hand, out of the dark, and quite gently
static func _caught(S: Dictionary) -> void:
	var z: Node3D = S["z"]
	var host: Node = z.get("host")
	var p: Vector3 = z.to_local((host.get("walker") as Node3D).global_position)
	var a := atan2(p.z, p.x)
	if absf(wrapf(a - deg_to_rad(68.0), -PI, PI)) < 0.35:      # (not on its own fingers)
		a = deg_to_rad(105.0)
	var to := pol(a, edge(a) + 1.7, 0.05)
	if bool(host.call("has", "guest.gone")):
		host.call("haul_in", z.get("id"), [p, W(p.x, POOL + 0.6, p.z), W(p.x, POOL + 0.6, p.z), to], 4.2, {"dark": 1.0, "then": func() -> void:
			host.call("toast", "It was only water", "There are iron rungs, if one looks for them with one's hands.", 6.0)})
		return
	var L: Dictionary = (S["u"].get("limbs") as Array)[2]
	S["busy"] = true
	L["haste"] = 7.0
	L["to"] = (p + W(0, 1.4, 0) - MID) / BALL
	host.call("haul_in", z.get("id"), [p, p + W(0, -1.6, 0), W(p.x, 1.2, p.z).lerp(to, 0.3) + W(0, 1.2, 0), to], 3.4, {"dark": 0.0, "look": MID, "then": func() -> void:
		S["busy"] = false
		L["haste"] = 0.6
		host.call("toast", "Something sets you down", "On the rim, and the right way up. It pats you on the head. Its hand is wet.", 8.0)})
	host.call("sound", "deep.catch", z.to_global(p), 1.0)


# ------------------------------------------------------------------ the ninth light
## what follows the prism, second by second
static func _go(S: Dictionary, dt: float) -> void:
	var z: Node3D = S["z"]
	var u: Node3D = S["u"]
	var ring: Node3D = S["ring"]
	var host: Node = z.get("host")
	var t0: float = S["gone"]
	var t := t0 + dt
	S["gone"] = t
	var at := func(s: float) -> bool: return t0 < s and t >= s
	ring.call("set_ninth")
	ring.set("ninth", smoothstep(0.2, 2.2, t))
	if t < 6.0:
		ring.set("want", 0.0)
		ring.set("speed", move_toward(float(ring.get("speed")), 0.0, dt * 0.6))
		(u.get("want") as Dictionary).merge({"lid": 1.0, "grin": 0.0, "gape": 0.0, "shut": 0.0, "quake": 0.0, "lean": 0.0, "spread": 0.8}, true)
		if u.visible:
			u.call("attend", z.to_global(_cam(z).origin), 0.0, false)
	else:
		ring.set("want", -6.0 if t < 11.0 else -1.0)
	if at.call(6.6):
		(u.get("want") as Dictionary).merge({"grin": 1.0, "gape": 0.25}, true)      # (it looks at one as one looks at somebody who has opened a window)
	if at.call(8.4):
		u.visible = false
		host.set("dark", 0.75)
		ring.call("meet", 1.0)
		_needles(S, false)
		host.call("sound", "deep.gone", z.to_global(MID), 1.0)
	if t > 8.4:
		S["slack"] = move_toward(float(S["slack"]), 1.0, dt * 0.45)
		S["up"] = move_toward(float(S["up"]), -1.0, dt * 1.5)
		S["on"] = move_toward(float(S["on"]), 0.0, dt * 0.35)
		S["clear"] = move_toward(float(S["clear"]), 1.0, dt * 0.16)
		_water(S)
		_needles_fall(S, dt)
	if at.call(13.5):
		host.call("toast", "There is nobody there", "The threads hang loose. Somewhere a long way up, in the Comb, somebody laughs in their sleep.", 12.0)
	if t > 18.0:
		S["gone"] = -1.0


## as it is once it has happened
static func _state(S: Dictionary) -> void:
	var z: Node3D = S["z"]
	var host: Node = z.get("host")
	if host == null or not host.has_method("has") or not bool(host.call("has", "guest.gone")):
		return
	(S["u"] as Node3D).visible = false
	var ring: Node3D = S["ring"]
	ring.call("set_ninth")
	ring.set("ninth", 1.0)
	ring.set("want", -1.0)
	ring.set("speed", -1.0)
	ring.call("meet", 1.0)
	S["slack"] = 1.0
	S["on"] = 0.0
	S["clear"] = 1.0
	_needles(S, true)
	_water(S)


static func _water(S: Dictionary) -> void:
	var m: Object = (S["z"] as Node3D).get("mats")
	var w := m.call("mat", "water.deep") as ShaderMaterial
	var c: float = S["clear"]
	for q: ShaderMaterial in [w, (S["z"] as Node3D).get_meta("pool")]:
		q.set_shader_parameter("deep", Vector3(0.0010, 0.0009, 0.0014).lerp(Vector3(0.010, 0.030, 0.034), c))
		q.set_shader_parameter("drop", Vector4(0, 0, 7, (0.05 if q == w else 0.024) * (1.0 - c)))


## a great many needles: from where they were to where they lie
static func _needles(S: Dictionary, lying: bool) -> void:
	var z: Node3D = S["z"]
	var n := 420
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Urchin._thorn_mesh(6, 8, 0.0)
	mm.instance_count = n
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var L: Array = []
	for j in n:
		var y := 1.0 - 2.0 * (j + 0.5) / n
		var a := j * 2.39996
		var d := pol(a, sqrt(1.0 - y * y), y)
		var l := rng.randf_range(0.5, 1.9) if j % 3 == 0 else rng.randf_range(0.2, 0.6)
		var out_ := j % 5 < 2      # (two of five fly as far as the rim)
		var r := rng.randf_range(10.2, 15.0) if out_ else rng.randf_range(0.5, 8.6)
		var b := atan2(d.z, d.x) + rng.randf_range(-0.2, 0.2)
		var end := pol(b, r, 0.04 if out_ else POOL + 0.03)
		L.append([MID + d * BALL * 1.05, end, d, Vector3(cos(rng.randf() * TAU), 0, sin(rng.randf() * TAU)).normalized(), l, rng.randf_range(0.0, 0.5)])
	var mi := MultiMeshInstance3D.new()
	mi.name = "Needles"
	mi.multimesh = mm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.010, 0.009, 0.011)
	m.roughness = 0.22
	mi.material_override = m
	mi.layers = z.call("layers")
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(mi)
	S["fell"] = [mm, L, 99.0 if lying else 0.0]
	_needles_fall(S, 0.0)


static func _needles_fall(S: Dictionary, dt: float) -> void:
	if S["fell"] == null:
		return
	var f: Array = S["fell"]
	var mm: MultiMesh = f[0]
	var L: Array = f[1]
	if float(f[2]) > 4.0 and dt > 0.0:
		return
	f[2] = float(f[2]) + dt
	for j in L.size():
		var q: Array = L[j]
		var a: Vector3 = q[0]
		var b: Vector3 = q[1]
		var T := sqrt(2.0 * (a.y - b.y + 0.6) / 9.8)
		var t := clampf((float(f[2]) - float(q[5])) / T, 0.0, 1.0)
		var p := a.lerp(b, t)
		p.y = lerpf(a.y, b.y, t * t)
		var y := (q[2] as Vector3).slerp(q[3], smoothstep(0.1, 1.0, t)).normalized()
		var x := y.cross(Vector3.UP if absf(y.y) < 0.9 else Vector3.RIGHT).normalized()
		var w: float = 0.012 + 0.012 * float(q[4])
		mm.set_instance_transform(j, Transform3D(Basis(x * w, y * float(q[4]), x.cross(y) * w), p))

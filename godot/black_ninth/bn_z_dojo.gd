extends RefCounted
## THE HALL OF THE WITHHELD STORM (PLAN.md, section 4; a. the dojo; violet). Its one image: fighters a hand high, and over them their own shadows, four metres
## tall. Its one light: a row of lamps on the floor along both sides. We teach the shadow first: along the west wall eight men of black hide (bn_shadows.gd),
## each on his rod before his lamp, strike once and stop a hand short, all day long, off one shaft and one weight, and the novices copy the wall.
## Along the east wall stand eight posts to be struck. On the south wall there is a ninth lamp with nothing before it, and yet somebody is sweeping there.
## In the north, over the way out to the course, lies the withheld blow: a sword nailed into its scabbard.
## Axes: x east, z south; z 0 is the south wall; one comes in from the upper court by the west door, at the south end.
##   doj.hall (-8, -34, 8, 0) h 10.4    doj.arms, the Long Wall (9.4, -16, 16, 0) h 4.2    doj.bones, the Bonesetter (9.4, -34, 16, -17.4) h 3.6
##   the masters' seats: the lowest is the highest, and the ninth is a mat by the door (it throws whoever kneels on it six metres down the hall)
##   the two doors in the east wall stand side by side: weapons, and what comes of them

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const Relics := preload("res://black_ninth/bn_relics.gd")
const A := preload("res://black_ninth/bn_arms.gd")
const Shadows := preload("res://black_ninth/bn_shadows.gd")
const Rooms := preload("res://black_ninth/bn_dojo_rooms.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const Tread := preload("res://black_ninth/bn_tread.gd")
const KEYS := ["flame", "water", "g.oil", "g.ember", "f.boardk", "f.board", "k.violet", "l.violet", "h.violet", "h.black", "h.bone", "h.raw", "tab.violet", "tab.black", "col.violet", "x.step", "p.oil", "c.violet"]

# the hall
const THROUGH := [Vector3(-11.0, 1.1, -2.2), Vector3(-8.2, 1.4, -2.2), Vector3(-1.0, 1.6, -35.0), Vector3(-1.0, 1.0, -34.2)]      # the two doors one looks in by: from the court, from the course
const NORTH := -34.0
const TOP := 8.5                     # the painted roof; the wheel goes up out of it
const SCREEN := 5.9                  # how high the plaster is that takes the shadows
const BEAMS := [-4.1, -10.6, -23.4, -29.9]
const CX := 4.5                      # the columns
const WHEEL := Vector2(0.0, -17.0)
const FELT := [-4.0, -30.4, 4.0, -4.9]      # x0, z0, x1, z1
# the shadows on the west wall
const LAMP_X := 5.05                 # where a lamp's flame stands, off the middle line, and how high
const LAMP_Y := 0.38
const HIDE_X := 5.77                 # the men of hide
const HIDE_Y := 0.33                 # the ground they stand on: their shadows' feet come out on the skirting's head
const SIZE := 0.48                   # of a man
const FIELD := 3.5375
const F0 := -4.6
const LOOKS := [1.0, 1.0, 1.0, -1.0, 1.0, 1.0, 1.0, 1.0]      # 1: south, at whoever comes in
# the posts on the east side
const POST_X := 6.25
const POSTS := [-3.0, -6.1, -9.2, -12.1, -21.4, -24.4, -27.4, -30.4]
const ARMS_Z := -14.95               # the two doors in the east wall
const BONES_Z := -18.5
const COURT_Z := -2.2                # and the one in the west
# the ninth
const NINTH := Vector3(1.2, 0.38, -3.2)
const SWEEP := Vector3(0.74, 0.25, -2.15)      # where the one who is not there stands


# ------------------------------------------------------------------ what the Keeper has written of it
const NOTES := [
	{"kind": "look", "id": "giants", "name": "The Eight Greetings", "say": "Look at the wall", "sub": "Four metres high, every one of them", "p": Vector3(-2.6, 1.5, -18.0), "toward": Vector3(-8.0, 2.6, -18.0), "reach": 5.0, "wide": 1.0, "view": true, "box": [-8.0, 0.2, -33.0, -7.9, 5.4, -4.6],
		"text": "*No. 311 to 318.* The Eight Greetings, in black hide, each as long as a forearm. *Good evening. Your servant. Somebody has dropped something. He who speaks* and *he who listens*, who are one greeting and need two. *After you. I was just leaving. There is nobody here.*\n\nWe teach the shadow first, the Abbot says, since that is what will be seen. The bodies come afterwards. They have to be fed."},
	{"kind": "look", "id": "withheld", "name": "The withheld blow", "say": "Look over the door", "sub": "A sword, and it is nailed in", "p": Vector3(0.0, 2.2, -31.4), "toward": Vector3(0.0, 4.9, -34.4), "reach": 3.4, "view": true, "box": [-2.4, 4.6, -34.6, 2.4, 5.3, -34.3],
		"text": "*No. 320.* A sword, four and a half metres, straight, as the Violet Storm carry them. Eight nails go through the scabbard into the blade, and there is a hole for a ninth.\n\nThe Abbot had it made in the week he was put out of his Order. It is not there to remind us that we do not strike. It is there to remind us that it has not happened yet."},
	{"kind": "look", "id": "seats", "name": "The masters' seats", "say": "Look at the seats", "sub": "They go down toward the door", "p": Vector3(4.0, 1.2, -31.9), "toward": Vector3(4.0, 0.9, -33.4), "reach": 2.6, "box": [2.2, 0.0, -34.0, 5.85, 1.42, -32.85],
		"text": "*No. 321.* Eight seats of black stone. The lowest is the highest, and a master works his way down for forty years. Over each hangs what he has given up, tied with the cord that he was once tied with.\n\nThe ninth is the mat by the door. People who have read something about humility sit down on it at once."},
	{"kind": "read", "id": "sayings", "name": "The nine sayings", "say": "Read the sayings", "sub": "Two to a beam, and one that is pale", "p": Vector3(0.0, 1.8, -7.6), "toward": Vector3(0.0, 5.6, -3.8), "reach": 3.6, "wide": 1.3, "view": true, "boxes": [[-3.0, 4.4, -3.9, -1.9, 7.35, -3.7], [1.9, 4.4, -3.9, 3.0, 7.35, -3.7], [-0.55, 4.4, -3.9, 0.55, 7.35, -3.7]], "title": "The nine sayings of the house",
		"pages": ["The novices have them by heart, in the wrong order.\n\n*Strike once, and let him wonder what the other hand was for.*\n\n*Mercy is a blow that is held back. Hold it where he can see it.*\n\n*There is no fair fight. There is a short one.*\n\n*Who bows first is nearest to the floor.*",
			"*Nobody has been hit by a shadow. Be one.*\n\n*Do not strike a man who is down. Help him up.*\n\n*If you are in the right, be quick.*\n\n*Fall quietly. Others are asleep.*\n\nThe ninth is the pale one in the middle, and there is nothing on it. A novice asked what it said. He was told to read it again."], "note": "Three masters have read the ninth to me. No two of them read the same thing, and all three were right, they said."},
	{"kind": "look", "id": "nobody", "name": "The ninth lamp", "say": "Look at the sweeper", "sub": "There is nothing in front of the lamp", "p": Vector3(-0.6, 1.5, -5.4), "toward": Vector3(-0.3, 2.4, 0.0), "reach": 4.0, "view": true, "box": [-2.2, 0.1, -0.12, 2.6, 5.0, 0.0],
		"text": "*No. 319.* The ninth lamp. There is nothing in front of it; I have put my hand there. The arrows are ours, a hundred and four of them, and every one is beside him.\n\nHe sweeps from the left to the right. In the morning the floor there is clean."},
	{"kind": "look", "id": "weight", "name": "The weight", "say": "Look at the weight", "sub": "It goes down as fast as a day does", "p": Vector3(-5.9, 1.2, -31.4), "toward": Vector3(-6.75, 1.4, -32.5), "reach": 2.2, "box": [-7.5, 0.0, -32.95, -5.95, 3.5, -32.1],
		"text": "*No. 323.* What drives them. It is half a pair of millstones from the Shelf; the miller has the other half.\n\nIt is wound at four in the morning by whoever was last the evening before. There is always somebody who was last. That is how it was arranged."},
	{"kind": "look", "id": "posts", "name": "The striking posts", "say": "Look at the posts", "sub": "Three arms and a leg", "p": Vector3(5.6, 1.4, -10.6), "toward": Vector3(6.25, 1.2, -9.2), "reach": 2.2, "first": 0.36, "box": [5.9, 0.0, -9.55, 6.75, 1.78, -8.85],
		"text": "*No. 324 to 331.* Eight posts, and they strike back; that is what the arms are for. Whoever is hit has hit too hard.\n\nThe ninth is next door. Something happened to his elbow."},
	{"kind": "look", "id": "roof", "name": "The storm", "say": "Look up", "sub": "It has been about to break for a long time", "p": Vector3(0.0, 1.7, -17.0), "toward": Vector3(0.0, 9.6, -17.02), "reach": 2.4, "view": true, "box": [-6.3, 8.5, -23.3, 6.3, 10.2, -10.7],
		"text": "The painter was told to stop one stroke before the lightning. He asked where it would have struck.\n\nOne notices that nobody trains here in the middle."},
	# the Long Wall
	{"kind": "look", "id": "outlines", "name": "The Long Wall", "say": "Look at the wall", "sub": "Everything on it has a shape behind it", "p": Vector3(13.6, 1.5, -11.6), "toward": Vector3(16.0, 1.9, -11.0), "reach": 3.4, "wide": 1.0, "view": true, "box": [15.95, 0.4, -15.5, 16.0, 3.7, -2.1],
		"text": "*The Long Wall*, sixteen metres. Seventy-two things hang on it, each on its own shape in bone-white, so that what is missing can be read from the door.\n\nI read it on *Ṭyūsḍē*, when the great raid is home. What is still white by noon is a man, and goes into the other book."},
	{"kind": "read", "id": "lending", "name": "The lending book", "say": "Read what has been lent", "sub": "Signed for with the left hand", "p": Vector3(11.95, 1.0, -8.95), "toward": Vector3(12.55, 0.82, -8.92), "reach": 1.9, "box": [12.2, 0.78, -9.32, 12.9, 0.88, -8.52], "title": "What has been lent", "hand": true,
		"pages": ["*Sanḍē.* Twelve sabres, to twelve riders.\n\n*Ṭyūsḍē.* Eleven sabres; and a letter from a gate on the road, to say that the twelfth has been put in a glass case and is much admired.\n\n*The same evening.* Twelve sabres. One glass case.",
			"*Vensḍē.* One spear, two metres twenty.\n\n*Tarsḍē.* One spear, one metre ten; and one spear, one metre ten. Entered as two.\n\n*Firaiḍē.* One bow, to a novice, for practice. One window.\n\n*Always.* Two hands. They are on the wall because somebody once asked what he should take if there was nothing left to take."], "note": "I go through it on the last day of the month. The hands are always there. That is the lesson, I am told."},
	{"kind": "look", "id": "harness", "name": "Eight coats of plates", "say": "Look at the harness", "sub": "It looks at the wall", "p": Vector3(10.9, 1.4, -7.2), "toward": Vector3(10.0, 1.3, -7.21), "reach": 2.0, "box": [9.72, 0.10, -7.55, 10.34, 1.82, -6.87],
		"text": "*No. 341 to 348.* Eight coats of black plates, laced in violet. The steel on the breast is polished, so that whoever strikes at it sees who is doing it. Six in ten stop to look.\n\nThe ninth is the sash on the block. It has never been pierced."},
	# the Bonesetter
	{"kind": "read", "id": "bonebook", "name": "The Bonesetter's book", "say": "Read the Bonesetter's book", "sub": "What comes in, and from where", "p": Vector3(12.05, 1.2, -18.75), "toward": Vector3(12.05, 1.05, -17.85), "reach": 1.9, "box": [11.74, 0.98, -18.05, 12.36, 1.24, -17.6], "title": "What comes in, and from where", "hand": true,
		"pages": ["*The Blink.* Thorns, in the front of the thigh. All of them were running. I have never had one in here who was standing still.\n\n*The Pages.* Ankles. It clicks, and then it turns. There is a breath between the two. They say that they heard nothing.\n\n*The Fire Road.* Eyebrows. It walks toward you, and it is always out behind itself.",
			"*The Kettle.* The back of the head. They were looking at the one in front.\n\n*The Ice.* Blankets. It is highest in the middle, and it only wants to be asked slowly.\n\n*The Dark.* Ribs. Every log has a bell on it, so that one hears where they are. One hears eight. There are nine.",
			"*The Storm.* Shins. Go round with it. Nobody has ever been hurt by somebody who was going the same way.\n\n*The Kindness.* Nothing. They come in quite rested. It is the only one I can do nothing for.\n\nWhoever has rung the bell does not come in at all. He goes past the door, slowly, so that one can hear him do it."], "note": "It is left open on purpose. In eleven years I have seen one novice read it before he went in, and he is a cook now."},
	{"kind": "look", "id": "dish", "name": "A white dish", "say": "Look into the dish", "sub": "What has been taken out of people this month", "p": Vector3(13.0, 1.2, -20.4), "toward": Vector3(13.48, 0.46, -21.18), "reach": 1.9, "box": [13.33, 0.42, -21.33, 13.63, 0.50, -21.03],
		"text": "*No. 351.* Nine thorns, black, a finger long. They are not blunt, and nobody has ever sharpened one. They are brought up from below in a basket, for the darts, the spikes and the turban pins.\n\nI asked below what. I was told: *below.*"},
	{"kind": "look", "id": "crutches", "name": "Eight crutches", "say": "Look at the crutches", "sub": "By size", "p": Vector3(10.7, 1.4, -21.6), "toward": Vector3(9.5, 1.4, -21.6), "reach": 2.2, "box": [9.42, 0.35, -23.2, 9.62, 1.98, -19.8],
		"text": "A novice is measured for his on the first day, together with his sandals.\n\nThe ninth hook has a broom on it. Somebody comes for it in the night. It is always back by morning, and it is always wet."},
	{"kind": "look", "id": "shelves", "name": "Nine shelves", "say": "Look at the shelves", "sub": "One to each Kindness, and what it usually comes to", "p": Vector3(14.6, 1.4, -20.9), "toward": Vector3(15.8, 1.4, -20.9), "reach": 2.2, "box": [15.62, 0.42, -22.7, 15.9, 2.42, -19.1],
		"text": "Tongs. Short splints. Goose fat. Padded caps. Blankets. Bands for the ribs. Long splints. On the eighth, a pillow and a bowl, for whoever has been kind to himself.\n\nOn the ninth there is wool. It is for the ears. The bell is very loud."},
]

const LINES := {      # what is outlined for these, by the names of what moves here (no box finds it)
	"posts": ["Post2"],
	"strike#0": ["Post0"], "strike#1": ["Post1"], "strike#2": ["Post2"], "strike#3": ["Post3"], "strike#4": ["Post4"], "strike#5": ["Post5"], "strike#6": ["Post6"], "strike#7": ["Post7"],
	"rope9": ["NinthRope"],
}

const HINTS := {
	"Kneel": {"sub": "Worn through at the knees", "name": "A mat by the door"},
}

const LIES := [
	["dice", 4.795, 6.274, -29.020, 30.0, "Left when somebody came in", 1],
	["apricots", 4.180, 6.240, -29.300, 0.0, "Saved up", 2],
	["sleep", 15.640, 0.424, -30.020, 0.0, "By his head. He has not needed it", 1],
	["candle", 12.711, 0.786, -6.951, 80.0, "For the late ones", 2],
]

const HOLDS := [
	{"is": "case", "id": "small", "p": Vector3(14.75, 0.0, -15.68), "yaw": 0.0, "w": 0.62, "d": 0.46, "h": 0.84, "n": 3, "name": "The case of small things", "sub": "For the pockets", "says": "What is too small to have a shape on the wall.",
		"in": [{"name": "The upper drawer", "sub": "Mind the points", "with": [["caltrop", 5], ["needles", 1]]}, {"name": "The middle drawer", "sub": "It smells of a stable", "with": [["smoke", 2]]}, {"name": "The bottom drawer", "sub": "Forty metres, wound left-handed", "with": ["hook"]}]},
	{"is": "press", "id": "physic", "p": Vector3(14.05, 0.0, -17.66), "yaw": 180.0, "w": 0.9, "d": 0.42, "h": 1.7, "name": "The physic", "sub": "The key is in it. People here know better", "says": "White wax, blue wax. There is no green. There is a note where the green should be, and it says *upstairs*.",
		"in": [{"name": "In the cupboard", "sub": "Two kinds of wax, and tea", "with": [["cure", 1], ["sleep", 1], ["salt", 1]]}]},
]


## WHERE PEOPLE STAND HERE, and what they do there: for the sim. In the zone's axes; yaw in degrees, 0 looks north (-z), 90 west (-x), 180 south.
## (Whoever stands between a floor lamp and its wall must carry Kit.STANDS in his layers: then the lamp throws him on it, four metres high)
static func marks() -> Array:
	var out: Array = []
	for j in 8:
		out.append({"id": "form%d" % j, "do": "form", "p": W(-3.25, 0.022, field(j)), "yaw": 90.0, "who": "novice", "form": j, "say": "copies the shadow before him, a beat late"})
	for j in 2:
		for s: float in [-1.0, 1.0]:
			out.append({"id": "spar%d%s" % [j, "w" if s < 0.0 else "e"], "do": "spar", "p": W(s * 0.7, 0.022, [-13.2, -20.8][j]), "yaw": s * 90.0, "who": "sworn", "with": "spar%d%s" % [j, "e" if s < 0.0 else "w"], "ring": 2.4})
	for j in 8:
		out.append({"id": "post%d" % j, "do": "strike", "p": W(POST_X, 0.0, float(POSTS[j]) + (0.86 if j % 2 == 0 else -0.86)), "yaw": 0.0 if j % 2 == 0 else 180.0, "who": "novice", "post": j})
	for s: float in [-1.0, 1.0]:
		out.append({"id": "bow%d" % int(s), "do": "shoot", "p": W(s * 0.9, 0.022, -15.6), "yaw": 180.0, "who": "shadow", "at": W(0.1, 2.4, 0.0)})
	for s in 2:
		for j in 4:
			out.append({"id": "seat%d%d" % [s, j], "do": "sit", "p": W((s * 2.0 - 1.0) * (2.66 + 0.90 * j), 0.32 * (j + 1) + 0.13, NORTH + 0.62), "yaw": 180.0, "who": "master", "rank": 8 - j * 2 - s})
	out.append({"id": "master", "do": "teach", "p": W(0.0, 0.022, -28.8), "yaw": 180.0, "who": "master", "path": [W(0, 0, -28.8), W(-1.6, 0, -24.0), W(-1.6, 0, -8.0), W(1.6, 0, -8.0), W(1.6, 0, -24.0)]})
	for j in 4:
		out.append({"id": "rope%d" % j, "do": "climb", "p": W(CX - 0.42, 0.0, -28.95 + 1.24 * j), "yaw": -90.0, "who": "novice", "up": 5.5})
	out.append({"id": "nest", "do": "sleep", "p": W(CX + 0.2, 6.24, -29.2), "yaw": 0.0, "who": "novice", "hours": [22.0, 4.0]})
	out.append({"id": "drum", "do": "drum", "p": W(6.05, 0.0, -31.75), "yaw": -41.0, "who": "novice"})
	out.append({"id": "sand", "do": "sand", "p": W(CX - 0.80, 0.0, -7.65), "yaw": -90.0, "who": "novice"})
	out.append({"id": "sweeper", "do": "sweep", "who": "old man", "p": W(-3.55, 0.0, -31.0), "yaw": 180.0, "path": [W(-3.55, 0, -31.0), W(-3.55, 0, -5.2), W(3.5, 0, -4.4), W(3.5, 0, -9.4)], "hours": [3.0, 4.0]})
	for j in 8:
		out.append({"id": "bay%d" % j, "do": "take" if j < 7 else "hang", "p": W(14.55, 0.0, Rooms.Z0 + Rooms.BAY * (j + 0.5)), "yaw": -90.0, "who": "sworn", "room": "arms"})
	out.append({"id": "bench0", "do": "hone", "p": W(11.75, 0.0, -8.6), "yaw": -90.0, "who": "armourer", "room": "arms", "sit": 0.43})
	out.append({"id": "grind", "do": "grind", "p": W(13.16, 0.0, -3.41), "yaw": 61.0, "who": "armourer", "room": "arms", "sit": 0.66})
	for j in 4:
		for s: float in [-1.0, 1.0]:
			out.append({"id": "cot%d%s" % [j, "w" if s < 0.0 else "e"], "do": "lie", "p": W(9.52 if s < 0.0 else 15.88, 0.43, Rooms.COTS[j]), "yaw": -90.0 if s < 0.0 else 90.0, "who": "hurt", "room": "bones"})
	out.append({"id": "setter", "do": "tend", "p": W(12.0, 0.0, -21.7), "yaw": -90.0, "who": "bonesetter", "room": "bones"})
	out.append({"id": "lame", "do": "walk", "p": W(12.7, 0.0, -24.5), "yaw": 0.0, "who": "hurt", "room": "bones", "path": [W(12.7, 0, -24.5), W(12.7, 0, -31.0)]})
	return out


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([V(x0, z0), V(x1, z0), V(x1, z1), V(x0, z1)])


static func field(j: int) -> float:
	return F0 - FIELD * (j + 0.5)


# ------------------------------------------------------------------ the three stuffs of the hall that nobody else has
## the wall that takes the shadows: plaster, whitened once a year as high as a man reaches off a ladder, and smoked from the top down. UV: metres
const SCREEN_CODE := """shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D soot : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint = vec3(0.60, 0.52, 0.42);
uniform float mean_l = 0.5;
uniform float top = 5.9;
uniform float smoke = 1.0;
uniform float blot = 0.5;
float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	vec2 m = vec2(UV.x, -UV.y);
	float l = dot(texture(alb, UV / 2.3).rgb, vec3(0.3333)) / mean_l;
	vec3 c = tint * mix(0.72, 1.12, clamp(l * 0.62, 0.0, 1.0));
	// where it was mended: a hand's breadth of new plaster, a shade paler, its edges showing
	vec2 g = m * vec2(0.42, 0.55) + vec2(vn(m * 0.7) * 0.5, vn(m * 0.7 + 9.0) * 0.5);
	float pt = step(0.80, h1(floor(g) + 3.0));
	vec2 e = min(fract(g), 1.0 - fract(g));
	float inn = smoothstep(0.16, 0.19, min(e.x, e.y) + 0.05 * (vn(m * 6.0) - 0.5));
	c *= 1.0 + 0.10 * pt * inn;
	float s = dot(texture(soot, UV / 4.7 + vec2(0.13, 0.41)).rgb, vec3(0.3333));
	c *= mix(1.0, clamp(s * 1.5, 0.30, 1.05), blot);
	// the smoke of a hundred years, from the head of the wall down, ragged; the last strip was never whitened at all
	float r = m.y / top + 0.16 * (vn(vec2(m.x * 0.55, m.y * 0.35)) - 0.5) + 0.05 * (vn(m * vec2(2.3, 0.9)) - 0.5);
	float up = smoothstep(0.62, 1.03, r) * smoke;
	c *= mix(vec3(1.0), vec3(0.16, 0.135, 0.125), up);
	// and where shoulders, hands and brooms come to
	float ft = smoothstep(1.35, 0.1, m.y) * (0.35 + 0.65 * vn(m * vec2(1.7, 3.3)));
	c *= mix(vec3(1.0), vec3(0.58, 0.50, 0.44), ft * 0.75);
	ALBEDO = c;
	ROUGHNESS = 0.86;
	SPECULAR = 0.22;
	NORMAL_MAP = texture(nrm, UV / 2.3).rgb;
	NORMAL_MAP_DEPTH = 0.55;
}
"""
## the felt: eight strips of it sewn together, dyed violet once and brown where feet have been. UV: metres in the hall's axes (x, z)
const FELT_CODE := """shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 dye = vec3(0.075, 0.036, 0.135);
uniform vec3 raw = vec3(0.235, 0.195, 0.160);
uniform vec3 thread = vec3(0.42, 0.36, 0.27);
uniform float mean_l = 0.4;
uniform vec4 box = vec4(-4.0, -30.4, 4.0, -4.9);
uniform vec4 disc[40];
uniform int discs = 0;
uniform vec4 way[16];
uniform float wide[16];
uniform int ways = 0;
uniform vec3 ring[2];
float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	vec2 m = UV;
	float px = max(fwidth(m.x), fwidth(m.y)) + 1e-5;
	vec2 g = vec2(m.x - box.x, m.y - box.y);
	float cx = floor(g.x);
	g.y += 1.25 * mod(cx, 2.0) + 0.3 * h1(vec2(cx, 2.0));
	vec2 id = vec2(cx, floor(g.y / 2.5));
	vec2 f = vec2(fract(g.x), fract(g.y / 2.5) * 2.5);
	vec2 e = min(f, vec2(1.0, 2.5) - f);
	float l = dot(texture(alb, m / 0.95 + h1(id) * 7.0).rgb, vec3(0.3333)) / mean_l;
	vec3 c = dye * (0.72 + 0.65 * h1(id + 5.0)) * mix(vec3(1.0), vec3(1.25, 0.95, 0.72), step(0.82, h1(id + 9.0)));
	// where feet are
	float k = 0.0;
	for (int i = 0; i < discs; i++) {
		float d = length(m - disc[i].xy) / disc[i].z;
		k = max(k, (1.0 - smoothstep(0.25, 1.0, d)) * disc[i].w);
	}
	for (int i = 0; i < ways; i++) {
		vec2 a = way[i].xy; vec2 d = way[i].zw - a;
		float t = clamp(dot(m - a, d) / max(dot(d, d), 1e-4), 0.0, 1.0);
		k = max(k, (1.0 - smoothstep(0.2, 1.0, length(m - a - d * t) / wide[i])) * 0.8);
	}
	k = clamp(k + (vn(m * 1.3) - 0.5) * 0.5 + (vn(m * 5.1) - 0.5) * 0.22, 0.0, 1.0) * (0.55 + 0.45 * h1(id + 13.0));
	c = mix(c, raw * (0.8 + 0.4 * h1(id + 21.0)), smoothstep(0.15, 0.95, k));
	c *= mix(0.62, 1.30, clamp(l * 0.55, 0.0, 1.0));
	// the rings one spars in, a cord sewn down
	for (int i = 0; i < 2; i++) {
		float r = abs(length(m - ring[i].xy) - ring[i].z);
		float an = atan(m.y - ring[i].y, m.x - ring[i].x) * ring[i].z;
		float on = 1.0 - smoothstep(0.018 - px, 0.018 + px, r);
		c = mix(c, thread * (0.65 + 0.35 * step(0.35, fract(an / 0.055 + r * 14.0))), on * 0.85);
		c *= 1.0 - 0.45 * (1.0 - smoothstep(0.018, 0.045, r)) * (1.0 - on);
	}
	// the seams: a valley, and stitches across it
	float s = min(e.x, e.y);
	float vy = 1.0 - smoothstep(0.004, 0.030, s);
	c *= 1.0 - 0.55 * vy;
	float al = e.x < e.y ? m.y : m.x;
	float st = (1.0 - smoothstep(0.016, 0.016 + px, s)) * step(fract(al / 0.052), 0.20);
	c = mix(c, thread * 0.8, st * clamp(0.012 / px, 0.0, 1.0));
	// its own edge is bound in black
	vec2 b = min(m - box.xy, box.zw - m);
	c = mix(c, vec3(0.012, 0.010, 0.014), 1.0 - smoothstep(0.055, 0.060 + px, min(b.x, b.y)));
	ALBEDO = c;
	ROUGHNESS = 0.96;
	SPECULAR = 0.10;
	NORMAL_MAP = texture(nrm, m / 0.95).rgb;
	NORMAL_MAP_DEPTH = 0.9;
}
"""
## the roof: a storm in lacquer and old gilt that has been about to break since the hall was built. UV: metres
const STORM_CODE := """shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
uniform vec3 dark = vec3(0.010, 0.008, 0.016);
uniform vec3 mid = vec3(0.060, 0.026, 0.120);
uniform vec3 pale = vec3(0.135, 0.115, 0.150);
uniform vec3 gilt = vec3(0.50, 0.33, 0.12);
uniform float cell = 0.92;
float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
void fragment() {
	vec2 m = UV / cell;
	m += 0.22 * vec2(sin(m.y * 1.7 + 0.6 * sin(m.x)), sin(m.x * 1.3 + 0.8 * sin(m.y * 0.7)));
	float px = max(fwidth(UV.x), fwidth(UV.y)) / cell + 1e-5;
	float best = -1.0; float d0 = 0.0; float r0 = 1.0; float h0 = 0.0;
	vec2 c0 = floor(m);
	for (int j = -2; j <= 2; j++) { for (int i = -2; i <= 2; i++) {      // a cloud is a heap of round ones, each before the next
		vec2 q = c0 + vec2(float(i), float(j));
		float h = h1(q + 7.0);
		vec2 c = q + 0.5 + 0.7 * (vec2(h1(q), h1(q + 31.0)) - 0.5);
		float r = mix(0.55, 1.30, h1(q + 57.0) * h1(q + 3.0) + 0.25);
		float d = length(m - c);
		if (d < r && h > best) { best = h; d0 = d; r0 = r; h0 = h1(q + 91.0); }
	} }
	float t = d0 / r0;
	float w = (r0 - d0);
	vec3 c = mix(dark, mid, smoothstep(0.35, 0.95, t) * (0.5 + 0.8 * h0));
	c = mix(c, pale, smoothstep(0.10, 0.02, w) * 0.55);
	float ln = 0.0;
	for (int i = 0; i < 4; i++) { float y = 0.035 + 0.115 * float(i); float hw = 0.0105 / (1.0 + 0.5 * float(i)); ln = max(ln, (1.0 - smoothstep(hw, hw + px, abs(w - y))) * clamp(hw * 2.0 / px, 0.0, 1.0) * step(y + 0.10, r0)); }
	float wear = 0.55 + 0.45 * h1(floor(UV * 9.0));
	ALBEDO = mix(c, gilt * wear, ln);
	METALLIC = ln * 0.55;
	ROUGHNESS = mix(0.42, 0.36, ln);
	SPECULAR = 0.4;
}
"""


static func _own(m: Object, key: String, code: String, tex: Array, par: Dictionary, gi: Color) -> void:
	var sh := Shader.new()
	sh.code = code
	var s := ShaderMaterial.new()
	s.shader = sh
	for q: Array in tex:
		s.set_shader_parameter(q[0], m.call("tex", q[1], q[2]))
	for q: String in par:
		s.set_shader_parameter(q, par[q])
	m.call("add", key, {"mat": s, "gi": gi})


static func _mean(m: Object, lib: String) -> float:
	var a: Color = m.call("avg", lib)
	return (a.r + a.g + a.b) / 3.0


static func materials(m: Object) -> void:
	BnMats.variant(m, "c.violet", "c.violets", {"tint": "4a3a9c", "gain": 4.4, "rough_add": 0.0, "spec": 0.3})      # silk, behind the sword: what the hall ends in is brighter than the wall round it
	BnMats.variant(m, "f.boardk", "f.board2", {"tint": "54463a", "rough_mul": 0.55, "rough_add": 0.08})      # the same boards in a room where one goes in socks: walked, not polished
	var plaster := [["alb", "plaster", "albedo"], ["nrm", "plaster", "normal"], ["soot", "wall.limewash.scorched", "albedo"]]
	_own(m, "d.screen", SCREEN_CODE, plaster, {"mean_l": _mean(m, "plaster")}, Color(0.40, 0.33, 0.26))
	_own(m, "d.smoked", SCREEN_CODE, plaster, {"mean_l": _mean(m, "plaster"), "tint": Vector3(0.30, 0.25, 0.21), "blot": 0.8, "top": 6.4}, Color(0.20, 0.16, 0.13))
	var disc: Array = []
	for j in 8:      # the drill stands here, one before each man on the wall
		disc.append(Vector4(-3.25, field(j), 0.85, 0.95))
	for r: float in [-13.2, -20.8]:
		disc.append(Vector4(0.0, r, 2.7, 0.62))
		disc.append(Vector4(-0.7, r, 0.75, 0.95))
		disc.append(Vector4(0.7, r, 0.75, 0.95))
	for x: float in [-1.0, 1.0]:      # those who shoot
		disc.append(Vector4(x * 0.9, -15.6, 0.5, 0.8))
	disc.append(Vector4(0.0, -30.2, 1.5, 0.95))      # and those who bow
	disc.append(Vector4(0.0, -29.0, 0.9, 0.7))
	var ways := [Vector4(-3.6, -4.9, -0.4, -9.4), Vector4(-0.4, -9.4, 0.0, -30.4), Vector4(0.0, -16.7, 4.0, -15.2), Vector4(0.0, -17.0, 4.0, -18.4), Vector4(3.7, -5.0, 3.7, -30.0)]
	var wide := [1.1, 1.0, 0.9, 0.9, 0.8]
	while disc.size() < 40:
		disc.append(Vector4.ZERO)
	var n := ways.size()
	while ways.size() < 16:
		ways.append(Vector4.ZERO)
		wide.append(1.0)
	_own(m, "d.felt", FELT_CODE, [["alb", "cloth.felt", "albedo"], ["nrm", "cloth.felt.boiled", "normal"]], {"mean_l": _mean(m, "cloth.felt"), "disc": PackedVector4Array(disc), "discs": 17, "way": PackedVector4Array(ways),
		"wide": PackedFloat32Array(wide), "ways": n, "ring": PackedVector3Array([W(0.0, -13.2, 2.4), W(0.0, -20.8, 2.4)]), "box": Vector4(FELT[0], FELT[1], FELT[2], FELT[3])}, Color(0.10, 0.08, 0.10))
	_own(m, "d.storm", STORM_CODE, [], {}, Color(0.04, 0.03, 0.06))
	var song: Texture2D = BnMats.sheet("song")
	m.call("add", "h.raw", BnMats.hang(m, "cloth.cotton.muslin", Vector3(0.52, 0.47, 0.38), {"edge_w": 0.0, "back": 0.3, "sway": 0.05}))
	BnMats.variant(m, "h.violet", "h.say", {"strip": 0.0, "song": song, "ink": Vector3(0.60, 0.40, 0.14), "ink_metal": 0.70, "edge_w": 0.03, "edge": Vector3(0.42, 0.27, 0.09), "sway": 0.04})
	BnMats.variant(m, "h.black", "h.sayk", {"sway": 0.04, "edge_w": 0.03})
	m.call("add", "d.sand", {"lib": "ground.sand.magnetite", "tile": 0.6, "tint": "8a8688", "gain": 0.8, "nscale": 0.8, "spec": 0.5, "metal": 0.35, "rough_mul": 0.8})
	Rooms.materials(m)
	Tread.materials(m)
	BnMats.variant(m, "n.hide", "d.hide", {"tint": "2a1d16", "gain": 0.8, "spec": 0.5, "rough_mul": 0.7})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	k.apart = [Kit.span(Vector3(-60.0, -60.0, -120.0), Vector3(9.18, 60.0, 60.0)), Kit.span(Vector3(9.18, -60.0, -17.2), Vector3(60.0, 60.0, 60.0)), Kit.span(Vector3(9.18, -60.0, -120.0), Vector3(60.0, 60.0, -17.2))]      # (the hall, the long wall, the bonesetter)
	z.set_meta("start", [Vector3(-1.4, 0.1, -1.5), 0.0])
	var cold := Color(0.42, 0.50, 0.72)
	z.set_meta("airs", [{"box": AABB(W(-12.0, -1.0, -37.0), W(20.9, 12.0, 38.0)), "fog": 3.0, "exp": 1.0, "amb": 0.045, "ambc": cold},      # the hall
		{"box": AABB(W(8.9, -1.0, -16.7), W(8.0, 7.0, 17.2)), "fog": 2.0, "exp": 1.05, "amb": 0.045, "ambc": cold},      # the long wall
		{"box": AABB(W(8.9, -1.0, -35.0), W(8.0, 7.0, 18.2)), "fog": 4.0, "exp": 1.0, "amb": 0.05, "ambc": cold}])      # the bonesetter's
	_floor(k)
	_walls(z, k)
	_roof(k)
	_columns(k)
	_greetings(z, k)
	_posts(z, k)
	_north(z, k)
	_ninth(z, k)
	_sayings(z, k)
	_ropes(z, k)
	_sand(z, k)
	Rooms.long_wall(z, k)
	Rooms.bonesetter(z, k)
	_light(z)


# ------------------------------------------------------------------ the shell
static func _floor(k: Kit) -> void:
	# boards all through, and out of all four doors; the felt on them
	k.flat("f.boardk", rect(-8.0, NORTH, 8.0, 0.0), 0.0)
	k.flat("f.boardk", rect(-1.2, -36.8, 1.2, NORTH), 0.0)
	k.flat("f.boardk", rect(-10.1, COURT_Z - 1.3, -8.0, COURT_Z + 1.3), 0.0)
	k.flat("f.boardk", rect(8.0, ARMS_Z - 0.8, 9.4, ARMS_Z + 0.8), 0.0)
	k.flat("f.boardk", rect(8.0, BONES_Z - 0.65, 9.4, BONES_Z + 0.65), 0.0)      # (over it the wall's own sill, and the bonesetter's boards)
	k.sol_floor(rect(-10.1, -36.8, 9.4, 0.0), 0.0, 0.5)
	var f := rect(FELT[0], FELT[1], FELT[2], FELT[3])
	k.flat("d.felt", f, 0.022)
	k.sweep("n.felt", f, PackedVector2Array([V(0.0, 0.0), V(0.0, 0.022)]), 0.0, {"closed": true, "flip": true})
	Tread.way(k, PackedVector2Array([V(-9.6, COURT_Z), V(-6.6, COURT_Z), V(-3.6, -2.6), V(-0.8, -3.6), V(-0.4, -5.0)]), 0.003)      # (three millimetres higher than on other floors: the doors' sills lie three above the boards)
	Tread.way(k, PackedVector2Array([V(3.8, -15.4), V(6.2, ARMS_Z), V(9.4, ARMS_Z)]), 0.003)
	Tread.way(k, PackedVector2Array([V(3.8, -18.0), V(6.2, BONES_Z), V(9.4, BONES_Z)]), 0.003)
	Tread.way(k, PackedVector2Array([V(0.0, -30.2), V(0.0, -33.0), V(0.0, -36.6)]), 0.003)
	for q: Array in [[7.93, -0.07, -1.7, -1.3], [-7.93, NORTH + 0.07, 1.4, 1.5], [7.93, NORTH + 0.07, -1.5, 1.4], [7.93, ARMS_Z + 0.9, -0.9, 1.6]]:
		Tread.corner(k, V(q[0], q[1]), q[2], q[3], 0.0)
	# down to the court: three steps in the thickness of the wall
	k.push(k.at(W(-11.0, -0.5, COURT_Z), -PI * 0.5))
	k.stair("n.bas", 0.0, 0.0, 0.0, 2.6, 0.1667, 0.30, 3, {})
	k.pop()


static func _walls(z: Node3D, k: Kit) -> void:
	var at := V(0.0, -17.0)
	# the west: the wall that takes the shadows, and the door from the court in its south end
	k.wall("d.screen", V(-8, 0), V(-8, NORTH), 1.0, 0.0, SCREEN, [{"s": -COURT_Z, "w": 2.6, "h": 3.4}], {"at": at, "orders": 1, "od": 0.10, "os": 0.12, "revkey": "n.lac", "sillkey": "f.boardk"})
	k.wall("d.screen", V(8, NORTH), V(8, 0), 1.4, 0.0, SCREEN, [{"s": BONES_Z - NORTH, "w": 1.3, "h": 2.3}, {"s": ARMS_Z - NORTH, "w": 1.6, "h": 2.6}], {"at": at, "revkey": "n.lac", "sillkey": "f.boardk"})
	k.wall("d.screen", V(8, 0), V(-8, 0), 1.0, 0.0, SCREEN, [], {"at": at})
	if not k.has_part("blindsides"):      # (the floor lamps' shadows know only who fights: without boards inside the two walls they light the armoury and the bonesetter's as well)
		var bl := k.part("blindsides", 0.0)
		for q: Array in [[-8.55, NORTH - 0.9, COURT_Z - 1.45, 0.0], [-8.55, COURT_Z - 1.45, COURT_Z + 1.45, 3.56], [-8.55, COURT_Z + 1.45, 0.9, 0.0],
				[8.55, NORTH - 0.9, BONES_Z - 0.68, 0.0], [8.55, BONES_Z - 0.68, BONES_Z + 0.68, 2.34], [8.55, BONES_Z + 0.68, ARMS_Z - 0.83, 0.0], [8.55, ARMS_Z - 0.83, ARMS_Z + 0.83, 2.64], [8.55, ARMS_Z + 0.83, 0.9, 0.0]]:
			bl.bx("n.tar", float(q[0]) - 0.05, float(q[3]) if float(q[3]) > 0.0 else -0.3, q[1], float(q[0]) + 0.05, SCREEN - 0.1, q[2], 0.0)
		k.stands("blindsides")
		k.put("blindsides", Transform3D.IDENTITY)
	k.wall("d.smoked", V(-8, NORTH), V(8, NORTH), 1.0, 0.0, SCREEN, [{"s": 8.0, "w": 2.4, "h": 3.0}, {"s": 8.0, "w": 5.8, "h": 1.72, "y": 4.10, "shut": true, "deep": 0.7}], {"at": at, "revkey": "n.lac", "sillkey": "f.boardk"})
	# a skirting of black stone, a string-course, the band under the roof
	for q: Array in [[V(-8, 0), V(-8, COURT_Z + 1.42)], [V(-8, COURT_Z - 1.42), V(-8, NORTH)], [V(-8, NORTH), V(-1.2, NORTH)], [V(1.2, NORTH), V(8, NORTH)], [V(8, NORTH), V(8, BONES_Z - 0.65)], [V(8, BONES_Z + 0.65), V(8, ARMS_Z - 0.8)], [V(8, ARMS_Z + 0.8), V(8, 0)], [V(8, 0), V(-8, 0)]]:
		k.sweep("n.bas", PackedVector2Array([q[0], q[1]]), PackedVector2Array([V(0.07, 0.0), V(0.07, 0.12), V(0.05, 0.145), V(0.0, 0.15)]), 0.0, {"at": at})
	var ring := rect(-8, NORTH, 8, 0)
	k.sweep("n.lac", ring, PackedVector2Array([V(0.0, 0.0), V(0.16, 0.05), V(0.16, 0.36), V(0.05, 0.42), V(0.0, 0.42)]), SCREEN, {"closed": true, "at": at})
	k.sweep("n.giltb", ring, PackedVector2Array([V(0.16, 0.0), V(0.172, 0.0), V(0.172, 0.022), V(0.16, 0.022)]), SCREEN + 0.09, {"closed": true, "at": at})
	k.sweep("l.violet", ring, PackedVector2Array([V(0.16, 0.0), V(0.166, 0.0), V(0.166, 0.13), V(0.16, 0.13)]), SCREEN + 0.13, {"closed": true, "at": at})
	k.sweep("n.giltb", ring, PackedVector2Array([V(0.16, 0.0), V(0.172, 0.0), V(0.172, 0.022), V(0.16, 0.022)]), SCREEN + 0.28, {"closed": true, "at": at})
	O.eave(k, ring, 6.36, 1.04, {"closed": true, "at": at, "deep": 0.52, "boss": 0.0, "twig": "n.twigk", "tip": "n.giltb"})
	k.walls("n.ganch", ring, 1.0, 7.40, TOP, {}, {"at": at, "solid": false})
	# the way out to the course, and the way in from the court
	for s: float in [-1.0, 1.0]:
		k.quad("n.wash", W(s * 1.2, 0, NORTH - 1.0), W(s * 1.2, 0, -36.8), W(s * 1.2, 3.0, -36.8), W(s * 1.2, 3.0, NORTH - 1.0), W(-s, 0, 0))
		k.sol_box(minf(s * 1.2, s * 2.0), 0.0, -36.8, maxf(s * 1.2, s * 2.0), 3.0, NORTH - 1.0)
		k.quad("n.wash", W(-9, -0.5, COURT_Z + s * 1.3), W(-10.652, -0.5, COURT_Z + s * 1.3), W(-10.652, 3.4, COURT_Z + s * 1.3), W(-9, 3.4, COURT_Z + s * 1.3), W(0, 0, -s))
		k.sol_box(-11.0, -0.5, minf(COURT_Z + s * 1.3, COURT_Z + s * 2.0), -9.0, 3.4, maxf(COURT_Z + s * 1.3, COURT_Z + s * 2.0))
	k.quad("n.lac", W(-1.2, 3.0, NORTH - 1.0), W(1.2, 3.0, NORTH - 1.0), W(1.2, 3.0, -36.8), W(-1.2, 3.0, -36.8), Vector3.DOWN)
	k.quad("n.lac", W(-9, 3.4, COURT_Z - 1.3), W(-11, 3.4, COURT_Z - 1.3), W(-11, 3.4, COURT_Z + 1.3), W(-9, 3.4, COURT_Z + 1.3), Vector3.DOWN)
	k.quad("n.lac", W(-10.99, 2.9, COURT_Z + 1.3), W(-10.99, 2.9, COURT_Z - 1.3), W(-10.99, 3.4, COURT_Z - 1.3), W(-10.99, 3.4, COURT_Z + 1.3), Vector3.RIGHT)      # (over the court's leaves, which are half a metre lower than this: the wall there has no back)
	k.push(k.at(W(-8, 0, COURT_Z), PI * 0.5))
	O.frame(k, 2.6, 3.4, {"hue": "violet", "thru": 0.11})
	k.pop()
	P.gates(z, "Court", Transform3D(Basis(Vector3.UP, PI * 0.5), W(-8.62, 0, COURT_Z)), 2.6, 3.4, {"hue": "violet", "near": 2.4})
	k.push(k.at(W(0, 0, NORTH)))
	O.frame(k, 2.4, 3.0, {"hue": "violet", "cloth": false})
	k.pop()
	P.gates(z, "Course", Transform3D(Basis.IDENTITY, W(0, 0, NORTH - 0.66)), 2.4, 3.0, {"hue": "violet", "near": 2.2})
	for q: Array in [[ARMS_Z, 1.6, 2.6, "Arms"], [BONES_Z, 1.3, 2.3, "Bones"]]:
		k.push(k.at(W(8, 0, q[0]), -PI * 0.5))
		O.frame(k, q[1], q[2], {"hue": "violet", "cloth": q[3] == "Arms", "out": 0.40})
		k.pop()
		P.gates(z, q[3], Transform3D(Basis(Vector3.UP, -PI * 0.5), W(8.70, 0, q[0])), q[1], q[2], {"hue": "violet", "near": 2.0, "one": q[3] == "Bones"})
		for s: float in [-1.0, 1.0]:
			var e := float(q[0]) + s * (float(q[1]) * 0.5 - 0.003)      # (three millimetres in front of the wall's own black reveal)
			k.quad("n.wash", W(8.02, 0, e), W(9.38, 0, e), W(9.38, q[2], e), W(8.02, q[2], e), W(0, 0, -s))


static func _roof(k: Kit) -> void:
	# the painted roof with the wheel's hole in it
	var hole := O.ring("sq", 6.35)
	for q: PackedVector2Array in [rect(-8, NORTH, 8, WHEEL.y - 6.35), rect(-8, WHEEL.y + 6.35, 8, 0), rect(-8, WHEEL.y - 6.35, -6.35, WHEEL.y + 6.35), rect(6.35, WHEEL.y - 6.35, 8, WHEEL.y + 6.35)]:
		k.flat("d.storm", q, TOP, false)
	k.push(k.at(W(WHEEL.x, 0, WHEEL.y)))
	O.ceiling(k, [["sq", 6.35, TOP], ["star", 4.25, 8.95], ["oct", 3.9, 9.4], ["star", 2.55, 9.8], ["circ", 1.9, 10.2]], "k.violet", {"soffits": ["d.storm", "n.lac"], "hz": 1.0, "axle": 1.4})
	k.pop()
	for z: float in BEAMS:
		O.beam(k, V(-8, z), V(8, z), 8.0, 0.6, 0.5, {"hue": "violet", "bay": 2.6})
	for x: float in [-1.0, 1.0]:      # what carries the wheel's edge between them, and the purlins
		O.beam(k, V(x * 6.35, BEAMS[2]), V(x * 6.35, BEAMS[1]), TOP + 0.02, 0.42, 0.34, {"hue": "violet", "bay": 3.2})
	for y: Array in [[NORTH, BEAMS[3]], [BEAMS[3], BEAMS[2]], [BEAMS[1], BEAMS[0]], [BEAMS[0], 0.0]]:
		for x: float in [-5.4, -2.7, 0.0, 2.7, 5.4]:
			k.bx("n.lac", x - 0.09, 8.26, y[0], x + 0.09, TOP + 0.01, y[1], 0.01, "tns")
			k.bx("n.giltb", x - 0.055, 8.250, y[0], x + 0.055, 8.262, y[1], 0.0, "tns")


static func _columns(k: Kit) -> void:
	var c := O.column(k, 7.4, 0.30, {"a": "tab.violet", "b": "tab.black", "collar": "col.violet", "span": 3.0})
	for z: float in BEAMS:
		for s: float in [-1.0, 1.0]:
			k.put(c, k.at(W(s * CX, 0, z)))
			k.sol_cyl(W(s * CX, 0, z), 0.40, 7.4)
	# tie beams from column to column at the height of a climb
	for s: float in [-1.0, 1.0]:
		for j in 3:
			O.beam(k, V(s * CX, float(BEAMS[j + 1]) + 0.26), V(s * CX, float(BEAMS[j]) - 0.26), 6.2, 0.34, 0.40, {"hue": "violet", "bay": 2.2})


# ------------------------------------------------------------------ the shadows
## a lamp that stands on the floor (part): a bowl of iron on three feet; round its back an iron screen with eight holes in a ring and a ninth in the middle.
## Its flame stands over the origin; +z is where it shines
static func floor_lamp(k: Kit) -> String:
	if not k.has_part("floorlamp"):
		var p := k.part("floorlamp", 0.0)
		p.lathe("n.iron2", PackedVector2Array([V(0.0, 0.225), V(0.05, 0.228), V(0.11, 0.255), V(0.135, 0.30), V(0.135, 0.30), V(0.146, 0.306), V(0.146, 0.318), V(0.128, 0.312), V(0.10, 0.275), V(0.0, 0.262)]), 20)
		p.lathe("obs", PackedVector2Array([V(0.122, 0.302), V(0.0, 0.302)]), 16)
		for j in 3:
			var a := TAU * j / 3.0 + PI * 0.5
			var d := W(cos(a), 0, sin(a))
			p.tube("n.iron", Kit.bend(PackedVector3Array([d * 0.10 + W(0, 0.26, 0), d * 0.155 + W(0, 0.12, 0), d * 0.150 + W(0, 0.02, 0), d * 0.21 + W(0, 0.010, 0)]), 0.04, 4), 0.0095, 6, true)
		var rows: Array = []      # the screen
		for r in 9:
			var t := r / 8.0
			var row := PackedVector3Array()
			var rr := 0.205 + 0.045 * t * t
			for c in 21:
				var a := lerpf(PI * 0.96, TAU + PI * 0.04, c / 20.0)
				row.append(W(cos(a) * rr, 0.10 + 0.52 * t + 0.045 * sin(t * PI * 0.5) * -cos(2.0 * (a - PI * 1.5)) * -1.0 * t, sin(a) * rr))
			rows.append(row)
		p.sheet("n.iron2", rows)
		for e: int in [0, 8]:
			p.tube("n.iron", rows[e], 0.0085, 6, true)
		p.tube("n.iron", PackedVector3Array([W(0, 0.60, -0.250), W(0, 0.665, -0.262), W(0.0, 0.66, -0.30)]), 0.007, 6, true)
		for j in 9:
			var o := V(0, 0) if j == 8 else Vector2.from_angle(TAU * (j + 0.5) / 8.0) * 0.078
			var a := PI * 1.5 + o.x / 0.226
			p.push(Transform3D(Basis(Vector3.UP, -(a - PI * 1.5) + PI), W(cos(a) * 0.226, 0.375 + o.y, sin(a) * 0.226)))
			p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
			p.lathe("g.oil", PackedVector2Array([V(0.0105, 0.0065), V(0.0, 0.0068)]), 10)
			p.lathe("n.iron", PackedVector2Array([V(0.0150, 0.002), V(0.0150, 0.008), V(0.0105, 0.008)]), 10)
			p.pop()
			p.pop()
		p.sol_box(-0.22, 0.0, -0.24, 0.22, 0.6, 0.16)
	return "floorlamp"


static func _lamp_at(z: Node3D, k: Kit, p: Vector3, yaw: float) -> void:
	k.put(floor_lamp(k), k.at(W(p.x, 0.0, p.z), yaw))
	k.put(O.flame(k, 0.034, 0.135), k.at(W(p.x, 0.292, p.z)))


## THE EIGHT GREETINGS. They go off one after another down the hall, a wave of them every twelve seconds; or all at once, when somebody beats the drum
static func _greetings(z: Node3D, k: Kit) -> void:
	var st := {"t": 4.0, "all": 99.0, "e": []}      # (all: how long ago all eight struck at once)
	z.set_meta("greet", st)
	var limbs: Array = []
	for j in 8:
		var zz := field(j)
		var f := Shadows.form(j)
		var yaw: float = -PI * 0.5 * float(LOOKS[j])
		var foot := Transform3D(Basis(Vector3.UP, yaw), W(-HIDE_X, HIDE_Y, zz))
		var nm := "greeting%d" % j
		var p := k.part(nm, 0.0)
		k.stands(nm)
		Shadows.cut(p, f["still"], "d.hide", 0.0, SIZE)
		# his rod, and what it stands in
		var hip: Vector2 = [V(0, 0.86), V(0, 0.62), V(-0.03, 0.52), V(0, 0.80), V(0, 0.92), V(0, 0.88), V(0, 0.88), V(-0.13, 0.52)][j] * SIZE
		p.tube("n.iron", PackedVector3Array([W(hip.x, hip.y, -0.010), W(hip.x, 0.02 - HIDE_Y, -0.010)]), 0.0050, 6)
		k.put(nm, foot)
		k.push(k.at(W(-HIDE_X, 0, zz + (hip.x * float(LOOKS[j])))))
		k.bx("n.bas", -0.12, 0.0, -0.17, 0.12, 0.045, 0.17, 0.010)
		k.lathe("n.iron", PackedVector2Array([V(0.030, 0.045), V(0.030, 0.10), V(0.012, 0.115)]), 10)
		k.pop()
		_lamp_at(z, k, W(-LAMP_X, 0, zz), -PI * 0.5)
		# the limb that strikes
		var q := Kit.new()
		var piv: Vector2 = f["piv"]
		Shadows.cut(q, f["arm"], "d.hide", 0.0, SIZE, piv)
		q.lathe_z("n.giltb", W(0, 0, 0.012), 0.012, 0.006, 10)
		var n: Node3D = z.call("mover", "Limb%d" % j, q, foot)
		_throws(n)
		limbs.append([n, foot, piv, f])
		(st["e"] as Array).append(0.0)
	var drawn := PackedFloat32Array()
	drawn.resize(8)
	var pose := func(j: int, e: float) -> void:
		var l: Array = limbs[j]
		var f: Dictionary = l[3]
		var piv: Vector2 = l[2]
		var mv: Vector2 = f["mov"]
		(l[0] as Node3D).transform = (l[1] as Transform3D) * Transform3D(Basis(Vector3.BACK, lerpf(f["a0"], f["a1"], e)), W((piv.x + mv.x * (1.0 - e)) * SIZE, (piv.y + mv.y * (1.0 - e)) * SIZE, 0.016))
	for j in 8:
		pose.call(j, 0.0)
	# the shaft they are all worked from, its cams, its bearings
	var sh := Kit.new()
	sh.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	sh.lathe("n.iron", PackedVector2Array([V(0.016, -14.45), V(0.016, 14.45)]), 8)
	sh.pop()
	for j in 8:
		var zz := field(j) + 19.0 + 0.30
		var a := j * 0.785
		sh.push(Transform3D(Basis(Vector3.BACK, a), W(0, 0, zz)))
		var egg := PackedVector2Array()
		for c in 18:
			var u := TAU * c / 18.0
			egg.append(V(cos(u) * 0.040 + 0.020 * maxf(0.0, cos(u)), sin(u) * 0.040))
		O.slab(sh, "n.iron", egg, -0.012, 0.012)
		sh.pop()
	var shaft: Node3D = z.call("mover", "Shaft", sh, Transform3D(Basis.IDENTITY, W(-HIDE_X + 0.16, 0.085, -19.0)))
	for j in 9:
		var zz := F0 - FIELD * j
		k.bx("n.lac", -HIDE_X + 0.10, 0.0, zz - 0.03, -HIDE_X + 0.22, 0.12, zz + 0.03, 0.006)
	var host: Node = z.get("host")
	z.call("tick", func(dt: float) -> void:
		st["t"] = float(st["t"]) + dt
		st["all"] = float(st["all"]) + dt
		var turning := false
		var seen: bool = z.call("watched", THROUGH)      # (what strikes where nobody looks has three lamps' shadows drawn again in every frame)
		for j in 8:
			var t := fposmod(float(st["t"]) - 0.62 * j, 12.0)
			if float(st["all"]) < 5.5:
				t = float(st["all"])
			# slowly wound up, and then at once; and it stops there, a hand short, and stands
			var e := 0.0
			if t < 0.13:
				e = clampf(t / 0.13, 0.0, 1.0)
				e = e * e
			elif t < 2.4:
				e = 1.0 - 0.035 * exp(-(t - 0.13) * 9.0) * cos((t - 0.13) * 46.0)
			elif t < 5.4:
				var u := (t - 2.4) / 3.0
				e = 1.0 - u * u * (3.0 - 2.0 * u)
				turning = true
			var was: float = (st["e"] as Array)[j]
			if absf(e - was) > 1e-4:
				if was < 0.5 and e >= 0.5 and t < 0.2 and (float(st["all"]) > 5.5 or j == 0):
					host.call("sound", "clack", z.transform * W(-HIDE_X, 1.0, field(j)), 0.35)
				(st["e"] as Array)[j] = e
			if seen and absf(e - drawn[j]) > 1e-4:
				drawn[j] = e
				pose.call(j, e)
		if turning and seen:
			shaft.rotate_z(dt * 0.5))


## THE POSTS: whoever strikes one is struck; its shadow, four metres high, goes round with it
static func _posts(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var spin: Array = []
	for j in 8:
		var zz: float = POSTS[j]
		_lamp_at(z, k, W(LAMP_X, 0, zz), PI * 0.5)
		var q := Kit.new()
		q.put(A.dummy(q), Transform3D.IDENTITY)
		var yaw: float = [0.25, PI - 0.3, 0.1, PI + 0.2, -0.2, PI, 0.3, PI - 0.15][j]
		var n: Node3D = z.call("mover", "Post%d" % j, q, Transform3D(Basis(Vector3.UP, yaw), W(POST_X, 0, zz)), true)
		_throws(n)
		var s := {"n": n, "a": yaw, "rest": yaw, "w": 0.0}
		spin.append(s)
	z.call("tick", func(dt: float) -> void:
		for s: Dictionary in spin:
			if s["w"] == 0.0:
				continue
			s["a"] = float(s["a"]) + float(s["w"]) * dt
			s["w"] = move_toward(float(s["w"]), 0.0, dt * (1.6 + 0.35 * absf(float(s["w"]))))
			(s["n"] as Node3D).rotation.y = float(s["a"]))
	z.set_meta("posts", spin)
	# whoever strikes one is answered: it goes round, his shadow on the wall behind it goes round, and an arm arrives
	var boxes: Array = []
	for zz: float in POSTS:
		boxes.append([POST_X - 0.34, 0.85, zz - 0.34, POST_X + 0.34, 1.80, zz + 0.34])
	var said := {"n": 0}
	var strike := func(_c: Dictionary) -> bool:
		var p := _me(z)
		var s: Dictionary = spin[0]
		for e: Dictionary in spin:
			if (e["n"] as Node3D).position.distance_to(p) < (s["n"] as Node3D).position.distance_to(p):
				s = e
		var n: Node3D = s["n"]
		said["n"] = int(said["n"]) + 1
		s["w"] = 9.0 if int(said["n"]) % 2 == 1 else -9.0
		host.call("sound", "clack", z.transform * (n.position + W(0, 1.2, 0)), 1.0)
		z.get_tree().create_timer(0.40).timeout.connect(func() -> void:
			var q := _me(z)
			var v := W(q.x - n.position.x, 0.0, q.z - n.position.z)
			if v.length() > 1.25 or v.length() < 0.05 or absf(q.y) > 0.5:
				return
			v = v.normalized()
			host.call("sound", "clack", z.transform * (q + W(0, 1.0, 0)), 1.4)
			host.call("haul_in", "dojo", [q, q + v * 0.6 + W(0, 0.10, 0), q + v * 1.0], 0.36, {"then": func() -> void:
				host.call("toast", "The striking post", "One, from the left. It has three, and a leg." if int(said["n"]) == 1 else "That was the leg." if int(said["n"]) == 2 else "It has all evening.", 4.0)}))
		return true
	for j in POSTS.size():
		z.call("use", W(POST_X - 0.25, 1.35, POSTS[j]), "Strike the post", strike, {"kind": "use", "id": "strike#%d" % j, "reach": 1.7, "name": "A striking post", "sub": "It has been hit there before", "box": boxes[j]})


# ------------------------------------------------------------------ the north: the withheld blow, the seats
static func _me(z: Node3D) -> Vector3:
	return z.transform.affine_inverse() * ((z.get("host") as Node).get("walker") as Node3D).global_position


static func _throws(n: Node3D) -> void:      # what moves is to be seen in the lamps' shadows
	for c: Node in n.get_children():
		if c is VisualInstance3D:
			(c as VisualInstance3D).layers |= Kit.STANDS


static func _north(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	# the niche over the door, and what lies in it: the blow that is held back. (Lying: upright it would be a sign, and somebody would kneel to it)
	var y0 := 4.10
	var y1 := 5.82
	var bk := NORTH - 0.70
	k.quad("n.lac", W(-2.9, y0, bk - 0.004), W(2.9, y0, bk - 0.004), W(2.9, y1, bk - 0.004), W(-2.9, y1, bk - 0.004), Vector3.BACK)
	var rows: Array = []      # (nothing glows in it: violet velvet, hung in folds from a rod, and nine flames on the sill before it)
	for r in 8:
		var t := r / 7.0
		var row := PackedVector3Array()
		for c in 101:
			var x := lerpf(-2.86, 2.86, c / 100.0)
			row.append(W(x, lerpf(y1 - 0.05, y0 + 0.03, t), bk + 0.075 + (0.026 + 0.018 * t) * sin(x * 13.0 + 0.9 * sin(x * 2.3) + 0.5 * t) + 0.014 * sin(x * 29.0 + 1.0)))
		rows.append(row)
	k.sheet("c.violets", rows, false, -1.0)
	k.tube("n.giltb", PackedVector3Array([W(-2.9, y1 - 0.045, bk + 0.085), W(2.9, y1 - 0.045, bk + 0.085)]), 0.016, 8)
	for s: float in [-1.0, 1.0]:
		k.bx("n.giltb", minf(s * 2.885, s * 2.900), y0 + 0.02, NORTH - 0.020, maxf(s * 2.885, s * 2.900), y1, NORTH - 0.004, 0.0, "tbn")
	k.bx("n.lac", -3.02, y0 - 0.10, NORTH - 0.10, 3.02, y0 + 0.02, NORTH + 0.17, 0.012, "n")
	k.bx("n.giltb", -3.03, y0 - 0.055, NORTH, 3.03, y0 - 0.035, NORTH + 0.178, 0.0, "n")
	for q: Array in [["n.giltb", 0.0, 0.045, 0.07], ["c.violet", 0.045, 0.115, 0.055], ["n.lac", 0.115, 0.20, 0.09]]:
		for s: float in [-1.0, 1.0]:
			k.bx(q[0], minf(s * (2.9 + float(q[1])), s * (2.9 + float(q[2]))), y0, NORTH, maxf(s * (2.9 + float(q[1])), s * (2.9 + float(q[2]))), y1 + 0.02, NORTH + float(q[3]), 0.004, "n")
	k.put(A.sword(k, true), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 4.6), W(0.0, 4.92, NORTH - 0.50)))
	for x: float in [-1.05, 1.35]:
		k.tube("n.iron", Kit.bend(PackedVector3Array([W(x, 4.86, bk), W(x, 4.62, bk + 0.12), W(x, 4.60, NORTH - 0.24), W(x, 4.80, NORTH - 0.20)]), 0.07, 5), 0.030, 8, true)
	for j in 9:
		var x := lerpf(-2.5, 2.5, j / 8.0)
		if j == 8:
			k.put(O.butter(k), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.7), W(x, y0 + 0.02, NORTH + 0.07)))
		else:
			O.light_butter(k, W(x, y0 + 0.02, NORTH + 0.07), 0.0, 1.7)
	# the masters' seats: four a side, and they go down toward the door. The lowest is the highest
	var gave := [[A.dagger(k), A.mace(k), A.sabre(k), A.spear(k)], [A.katar(k), A.axe(k), A.sword(k), A.staff(k)]]      # what each of them has given up, over his place
	for s in 2:
		var sg := float(s) * 2.0 - 1.0
		for j in 4:
			var h := 0.32 * (j + 1)
			var x := sg * (2.66 + 0.90 * j)
			k.sb("n.bas", x - 0.445, 0.0, NORTH, x + 0.445, h, NORTH + 1.15, 0.018, "n")
			k.bx("n.yes", x - 0.37, 0.06, NORTH + 1.15, x + 0.37, h - 0.07, NORTH + 1.162, 0.0, "n")
			k.bx("n.giltb", x - 0.448, h - 0.040, NORTH, x + 0.448, h - 0.024, NORTH + 1.156, 0.0, "n")
			k.push(k.at(W(x, h, NORTH + 0.62), 0.05 * (P.h1(j, s) - 0.5)))
			P.cushion(k, 0.60, 0.13, "c.violet" if j < 3 else "c.black")
			k.pop()
			var up := h + (1.30 if j < 3 else 1.35)
			var nm: String = gave[s][j]
			if j == 3:      # the two long ones stand
				k.put(nm, Transform3D(Basis(Vector3.BACK, PI * 0.5), W(x, h + 1.32, NORTH + 0.05)))
			else:
				k.put(nm, k.at(W(x, up, NORTH + 0.05)))
			for e: float in [-1.0, 1.0]:      # tied to the wall with a violet cord, and the knot sealed
				var yy := up if j < 3 else h + 1.32 + e * 0.6
				var xx := x + e * (0.17 if j < 3 else 0.0)
				k.tube("c.violet", PackedVector3Array([W(xx, yy - 0.055, NORTH + 0.02), W(xx, yy - 0.03, NORTH + 0.10), W(xx, yy + 0.03, NORTH + 0.10), W(xx, yy + 0.055, NORTH + 0.02)]), 0.0075, 5)
	# the ninth place: a mat on the floor beside the door, worn through at the knees, and a broom
	var mat := Kit.new()
	mat.bx("n.reed", -0.52, 0.004, -0.80, 0.52, 0.026, 0.0, 0.006)
	mat.bx("n.plank", -0.50, -0.016, -0.78, 0.50, 0.004, -0.02, 0.004)
	for s: float in [-1.0, 1.0]:
		mat.lathe_at("n.straw", V(s * 0.16, -0.46), PackedVector2Array([V(0.10, 0.0262), V(0.0, 0.0275)]), 14)
		mat.bx("c.black", s * 0.50 - 0.022, 0.003, -0.802, s * 0.50 + 0.022, 0.028, 0.002, 0.002)
	var mat_xf := Transform3D(Basis.IDENTITY, W(-1.92, 0.02, -31.86))
	var mover: Node3D = z.call("mover", "Mat", mat, mat_xf)
	k.put(P.broom(k), Transform3D(Basis(Vector3.BACK, 0.16) * Basis(Vector3.RIGHT, -0.20), W(-2.28, 0.0, NORTH + 1.50)))
	var st := {"t": 9.0, "n": 0}
	z.call("tick", func(dt: float) -> void:
		if float(st["t"]) > 3.0:
			return
		st["t"] = float(st["t"]) + dt
		var t: float = st["t"]
		var e := minf(1.0, t / 0.09) if t < 0.5 else 1.0 - smoothstep(0.5, 2.6, t)
		mover.transform = mat_xf * Transform3D(Basis(Vector3.RIGHT, -0.95 * e), Vector3.ZERO))
	z.call("use", W(-1.92, 0.35, -32.26), "Kneel", func(_c: Dictionary) -> bool:
		st["n"] = int(st["n"]) + 1
		if int(st["n"]) == 2:
			host.call("toast", "Under the mat", "A spring out of a mill, oiled this week; and names, cut into the board with a pin, one for everybody who has bowed lowest. There is room at the end of the list.", 9.0)
			host.call("set_flag", "dojo.mat", true)
			return true
		var a := _me(z)
		var path: Array = [a]
		for j in 15:
			var t := j / 14.0
			path.append(W(lerpf(-1.92, -1.30, t), 0.10 + 9.0 * t * (1.0 - t) * 0.92, lerpf(-32.2, -24.4, t)))
		st["t"] = 0.0
		host.call("sound", "slab", z.transform * W(-1.92, 0.2, -32.2), 1.0)
		host.call("haul_in", "dojo", path, 1.05, {"look": W(-1.2, 1.2, -33.5), "then": func() -> void:
			host.call("sound", "cloth", z.transform * W(-1.3, 0.2, -24.4), 1.0)
			host.call("set_flag", "dojo.thrown", int(host.call("flag", "dojo.thrown", 0)) + 1)
			if int(st["n"]) == 1:
				host.call("toast", "The ninth place", "It is a very old lesson, and it takes a second. Eight masters have not smiled.\n\n*The lowest seat is the highest,* they say here. Nobody had said how high.", 9.0)})
		return true, {"kind": "use", "id": "mat", "reach": 1.9, "name": "A mat by the door", "sub": "Worn through at the knees", "box": [-2.46, 0.0, -32.68, -1.38, 0.07, -31.84]})
	# the weight that drives the shaft
	k.push(k.at(W(-6.75, 0.0, -32.55)))
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", s * 0.62 - 0.07, 0.0, -0.10, s * 0.62 + 0.07, 3.55, 0.10, 0.012)
		k.bx("n.lac", s * 0.62 - 0.09, 0.0, -0.50, s * 0.62 + 0.09, 0.14, 0.50, 0.016)
		k.sol_box(s * 0.62 - 0.09, 0.0, -0.5, s * 0.62 + 0.09, 3.5, 0.5)
	k.bx("n.lac", -0.80, 3.42, -0.12, 0.80, 3.60, 0.12, 0.014)
	k.bx("n.giltb", -0.81, 3.50, -0.124, 0.81, 3.518, 0.124)
	k.push(Transform3D(Basis(Vector3.FORWARD, PI * 0.5), W(0, 2.72, -0.02)))
	k.lathe("n.beam", PackedVector2Array([V(0.13, -0.60), V(0.13, 0.60)]), 14)
	for j in 13:
		k.lathe("n.rope", PackedVector2Array([V(0.130, -0.30 + 0.036 * j), V(0.150, -0.282 + 0.036 * j), V(0.130, -0.264 + 0.036 * j)]), 14)
	k.pop()
	k.tube("n.rope", PackedVector3Array([W(0.02, 2.72, 0.145), W(0.02, 1.30, 0.145)]), 0.017, 6)
	k.push(k.at(W(0.02, 0.62, 0.145)))
	k.sol_cyl(W(0, 0, 0), 0.23, 0.56)
	k.lathe("n.stone", PackedVector2Array([V(0.0, 0.0), V(0.20, 0.0), V(0.235, 0.05), V(0.22, 0.44), V(0.16, 0.54), V(0.0, 0.56)]), 14)
	k.lathe("n.iron", PackedVector2Array([V(0.236, 0.12), V(0.244, 0.13), V(0.240, 0.20), V(0.232, 0.21)]), 14)
	k.tube("n.iron", PackedVector3Array([W(0, 0.54, 0), W(0, 0.68, 0)]), 0.018, 6)
	k.pop()
	k.pop()
	var g := Kit.new()
	var teeth := PackedVector2Array()
	for j in 64:
		teeth.append(Vector2.from_angle(TAU * j / 64.0) * (0.52 if j % 4 < 2 else 0.475))
	var hole := PackedVector2Array()
	for j in 64:
		hole.append(Vector2.from_angle(TAU * j / 64.0) * 0.415)
	for s: float in [-1.0, 1.0]:
		g.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		g.band("n.iron", teeth, hole, 0.022 * s, s > 0.0)
		g.pop()
	for j in 64:
		var a := teeth[j]
		var b := teeth[(j + 1) % 64]
		g.quad("n.iron", W(a.x, a.y, -0.022), W(b.x, b.y, -0.022), W(b.x, b.y, 0.022), W(a.x, a.y, 0.022), W((a + b).x, (a + b).y, 0).normalized())
		a = hole[j]
		b = hole[(j + 1) % 64]
		g.quad("n.iron", W(a.x, a.y, -0.022), W(b.x, b.y, -0.022), W(b.x, b.y, 0.022), W(a.x, a.y, 0.022), -W((a + b).x, (a + b).y, 0).normalized())
	for j in 8:
		g.push(Transform3D(Basis(Vector3.BACK, TAU * j / 8.0), Vector3.ZERO))
		g.bx("n.iron", 0.05, -0.016, -0.014, 0.43, 0.016, 0.014, 0.003)
		g.pop()
	g.lathe_z("n.iron", W(0, 0, -0.05), 0.075, 0.10, 16)
	var wheel: Node3D = z.call("mover", "ClockWheel", g, Transform3D(Basis.IDENTITY, W(-6.75 + 0.0, 2.72, -32.30)))
	z.call("tick", func(_dt: float) -> void:
		var t: float = (z.get_meta("greet") as Dictionary)["t"]
		wheel.rotation.z = floorf(t * 2.0) * TAU / 32.0 + TAU / 32.0 * minf(1.0, fposmod(t * 2.0, 1.0) * 6.0))
	# the drum: whoever beats it has all eight of them at once
	var dr := Transform3D(Basis(Vector3.UP, -0.72), W(6.75, 0.0, -32.35))
	k.put(P.drum(k), dr)
	k.push(dr)
	k.sol_box(-1.1, 0.0, -0.45, 1.1, 2.6, 0.45)
	k.pop()
	z.call("use", dr * W(0.0, 1.45, 0.45), "Beat the drum", func(_c: Dictionary) -> bool:
		var g2: Dictionary = z.get_meta("greet")
		g2["all"] = -0.10
		host.call("sound", "drum", z.transform * dr.origin, 1.0)
		host.call("set_flag", "dojo.drum", true)
		if not bool(z.get_meta("drummed", false)):
			z.set_meta("drummed", true)
			host.call("toast", "The drum", "All eight of them, at one stroke, and all eight a hand short. The hair on one's neck does not know about the hand.", 7.0)
		return true, {"kind": "use", "id": "drum", "reach": 2.4, "name": "A drum", "sub": "One stroke. They are all waiting for it"})


## THE NINTH LAMP: nothing stands before it, and on the wall an old man sweeps. Everybody in the house has shot at him
static func _ninth(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	_lamp_at(z, k, NINTH, 0.0)
	var f := Shadows.form(8)
	var body := Kit.new()
	Shadows.cut(body, f["still"], "d.hide")
	var arms := Kit.new()
	var piv: Vector2 = f["piv"]
	Shadows.cut(arms, f["arm"], "d.hide", 0.0, 1.0, piv)
	var at := Transform3D(Basis.IDENTITY, SWEEP)
	var nb: Node3D = z.call("mover", "Nobody", body, at)
	var na: Node3D = z.call("mover", "NobodysArms", arms, at * Transform3D(Basis.IDENTITY, W(piv.x, piv.y, 0.01)))
	for n: Node3D in [nb, na]:
		_throws(n)
		for c: Node in n.get_children():
			if c is GeometryInstance3D:
				(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	var mag := (0.0 - NINTH.z) / (SWEEP.z - NINTH.z)
	var on_wall := func(p: Vector2) -> Vector2:      # from the man's own metres to the wall
		return V(NINTH.x + (SWEEP.x + p.x - NINTH.x) * mag, NINTH.y + (SWEEP.y + p.y - NINTH.y) * mag)
	var clear := func(p: Vector2) -> float:      # how far a place on the wall is from him, in his metres
		var q := V((p.x - NINTH.x) / mag + NINTH.x - SWEEP.x, (p.y - NINTH.y) / mag + NINTH.y - SWEEP.y)
		var d := INF
		for c: Array in [[V(-0.05, 0.05), V(0.02, 1.25), 0.29], [V(0.10, 1.44), V(0.16, 1.47), 0.15], [V(0.28, 1.40), V(0.74, 0.28), 0.11], [V(0.62, 0.05), V(0.98, 0.05), 0.12], [V(0.05, 1.22), V(0.48, 0.98), 0.11]]:
			d = minf(d, q.distance_to(Geometry2D.get_closest_point_to_segment(q, c[0], c[1])) - float(c[2]))
		return d
	var arrow := k.part("arrowk", 0.0)
	k.stands("arrowk")
	A._arrow(arrow, 0.66, "c.black")
	var stick := func(p: Vector2, s: int) -> Transform3D:
		var d := W((P.h1(s, 5) - 0.5) * 0.34, -0.05 - P.h1(s, 6) * 0.20, 1.0).normalized()
		return Transform3D(Basis(Quaternion(Vector3.RIGHT, d)), W(p.x, p.y, 0.0) - d * 0.60)
	var n := 0
	var j := 0
	while n < 104 and j < 1400:
		j += 1
		var p := V(lerpf(-4.6, 4.2, P.h1(j, 1)), lerpf(0.35, 5.3, P.h1(j, 2)))
		var d: float = clear.call(p)
		if d < 0.045 or P.h1(j, 3) > exp(-d * 2.6):
			continue
		n += 1
		k.put("arrowk", stick.call(p, j))
	# a rest with the bows of those who are to try next
	k.push(k.at(W(CX, 0.0, -12.35), -PI * 0.5))
	for x: float in [-0.70, 0.70]:
		k.bx("n.lac", x - 0.045, 0.0, -0.045, x + 0.045, 1.16, 0.045, 0.008)
		k.bx("n.lac", x - 0.06, 0.0, -0.24, x + 0.06, 0.07, 0.24, 0.01)
		k.lathe_at("n.giltb", V(x, 0.0), PackedVector2Array([V(0.03, 1.16), V(0.045, 1.19), V(0.0, 1.24)]), 10)
	for y: float in [0.62, 1.02]:
		k.bx("n.lac", -0.70, y - 0.03, -0.022, 0.70, y + 0.03, 0.022, 0.006)
		k.bx("l.violet", -0.68, y - 0.012, 0.022, 0.68, y + 0.012, 0.026)
	for q: Array in [[A.bow(k), 0.0, 1.02], [A.bow(k), 0.03, 0.62]]:
		k.put(q[0], k.at(W(q[1], q[2], 0.045)))
	k.put(A.quiver(k), Transform3D(Basis(Vector3.BACK, 1.25), W(0.60, 0.72, 0.06)))
	k.sol_box(-0.75, 0.0, -0.1, 0.75, 1.1, 0.1)
	k.pop()
	# nine arrows for whoever wants to: they all go in beside him
	var beside := [V(-0.36, 1.02), V(0.36, 1.60), V(-0.30, 1.40), V(0.66, 1.05), V(0.32, 0.52), V(-0.42, 0.42), V(0.08, 1.74), V(1.12, 0.24), V(0.44, 0.16)]
	var mine: Array = []
	for q in 9:
		var one := Kit.new()
		A._arrow(one, 0.66, "c.wool")
		var to: Transform3D = stick.call(on_wall.call(beside[q]), 700 + q)
		var node: Node3D = z.call("mover", "Shot%d" % q, one, to)
		_throws(node)
		node.visible = false
		mine.append([node, to])
	var st := {"t": 0.0, "n": 0, "fly": -1.0, "from": Vector3.ZERO, "rest": 0.0}
	z.set_meta("ninth", st)
	z.call("tick", func(dt: float) -> void:
		st["rest"] = maxf(0.0, float(st["rest"]) - dt)
		if float(st["rest"]) <= 0.0:
			st["t"] = float(st["t"]) + dt
		# he pushes slowly and draws back fast, and once in a while he moves on a hand's breadth
		var u := fposmod(float(st["t"]), 2.6) / 2.6
		var e := smoothstep(0.0, 0.62, u) if u < 0.62 else 1.0 - smoothstep(0.62, 1.0, u)
		if float(st["rest"]) > 0.0:
			e = 0.42
		var a: float = lerpf(f["a0"], f["a1"], e)
		var x := 0.06 * sin(float(st["t"]) * 0.11)
		nb.transform = at * Transform3D(Basis(Vector3.BACK, 0.012 * (0.5 - e)), W(x, 0, 0))
		na.transform = at * Transform3D(Basis(Vector3.BACK, a), W(piv.x + x, piv.y, 0.01))
		if float(st["fly"]) >= 0.0:
			st["fly"] = float(st["fly"]) + dt
			var m: Array = mine[int(st["n"]) - 1]
			var to: Transform3D = m[1]
			var from: Vector3 = st["from"]
			var secs := maxf(0.12, from.distance_to(to.origin) / 42.0)
			var k2 := clampf(float(st["fly"]) / secs, 0.0, 1.0)
			var d := (to.origin - from).normalized()
			(m[0] as Node3D).transform = Transform3D(Basis(Quaternion(Vector3.RIGHT, d)), from.lerp(to.origin, k2)) if k2 < 1.0 else to
			if k2 >= 1.0:
				st["fly"] = -1.0
				host.call("sound", "slab", z.transform * to.origin, 0.6)
				var said: String = ["Beside him.", "Beside him, on the other side.", "Over his shoulder. He did not look up.", "Between his hand and his broom.", "It would have gone through him, if there were anybody.", "", "Over his head, by the thickness of a hair.", "He swept round it.", ""][int(st["n"]) - 1]
				if int(st["n"]) == 9:
					st["rest"] = 7.0
					host.call("set_flag", "dojo.shot", true)
					said = "He has stopped sweeping. He waits until you have quite finished."
				if said != "":
					host.call("toast", "", said, 4.0))
	z.call("use", W(CX, 1.0, -12.35), "Shoot at him", func(_c: Dictionary) -> bool:
		if int(st["n"]) >= 9 or float(st["fly"]) >= 0.0:
			return true
		var cam: Node3D = host.get("cam")
		st["from"] = z.transform.affine_inverse() * (cam.global_position - cam.global_transform.basis.z * 0.5 - Vector3(0, 0.12, 0))
		st["n"] = int(st["n"]) + 1
		st["fly"] = 0.0
		(mine[int(st["n"]) - 1][0] as Node3D).visible = true
		host.call("sound", "rope", z.transform * W(CX, 1.0, -12.35), 0.7)
		return true, {"kind": "use", "id": "shoot", "reach": 2.3, "name": "Two bows", "sub": "Nine arrows, and he is only a shadow", "until": func() -> bool: return int(st["n"]) >= 9})


## THE NINE SAYINGS OF THE HOUSE, on silk, two to a beam; the ninth is undyed, and there is nothing on it
static func _sayings(z: Node3D, k: Kit) -> void:
	var m: Object = z.get("mats")
	for j in 8:
		var s := -1.0 if j % 2 == 0 else 1.0
		O.hanging(k, m, "h.say" if (j + j / 2) % 2 == 0 else "h.sayk", 1.05, 2.9, {"p": W(s * 2.45, 7.34, float(BEAMS[j / 2]) + 0.30), "mat": {"strip": float(j)}, "n": 16})
	O.hanging(k, m, "h.raw", 1.05, 2.9, {"p": W(0.0, 7.34, float(BEAMS[0]) + 0.30), "n": 16})


## THE WALL OF ROPES: nine of them from the tie beam on the east side, eight to be climbed. The ninth is tied to nothing
static func _ropes(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	for j in 8:
		var zz := -28.95 + 0.62 * j
		var nm := "climb%d" % (j % 2)
		if not k.has_part(nm):
			var p := k.part(nm, 0.0)
			p.tube("n.rope", PackedVector3Array([W(0, 0.0, 0), W(0.004, -2.0, 0.004), W(-0.004, -4.0, 0), W(0.0, -5.55, 0)]), 0.0175, 7)
			for q in (9 if j % 2 == 0 else 5):
				var y := -0.62 - (0.60 if j % 2 == 0 else 1.05) * q
				p.lathe("n.rope", PackedVector2Array([V(0.012, y - 0.042), V(0.036, y - 0.020), V(0.040, y), V(0.036, y + 0.020), V(0.012, y + 0.042)]), 9)
			p.lathe("n.rope", PackedVector2Array([V(0.0, -5.62), V(0.040, -5.60), V(0.046, -5.55), V(0.014, -5.50)]), 9)
			for q in 9:
				var a := q * 0.7
				p.tube("n.rope", PackedVector3Array([W(cos(a) * 0.02, -5.58, sin(a) * 0.02), W(cos(a) * 0.045, -5.74, sin(a) * 0.045)]), 0.004, 4)
		k.put(nm, k.at(W(CX, 5.88, zz), j * 0.9))
		for q in 3:      # its turns about the beam
			var pts := PackedVector3Array()
			for c in 13:
				var a := TAU * c / 12.0
				pts.append(W(CX + 0.225 * signf(cos(a)) * pow(absf(cos(a)), 0.4), 6.03 + 0.195 * signf(sin(a)) * pow(absf(sin(a)), 0.4), zz + 0.036 * (q - 1) + 0.012 * sin(a)))
			k.tube("n.rope", pts, 0.0165, 6)
	k.sol_box(CX - 0.21, 5.86, BEAMS[3] + 0.26, CX + 0.21, 6.2, BEAMS[2] - 0.26)
	# the ninth: only laid over the beam, its end hanging down behind like the others
	var last := Kit.new()
	last.tube("n.rope", PackedVector3Array([W(0.0, -5.5, 0.0), W(0.0, -2.6, 0.004), W(0.0, 0.0, 0.0)]), 0.0175, 7)
	last.lathe("n.rope", PackedVector2Array([V(0.0, -5.57), V(0.040, -5.55), V(0.046, -5.50), V(0.014, -5.45)]), 9)
	last.tube("n.rope", Kit.bend(PackedVector3Array([W(0.0, 0.0, 0.0), W(0.0, 0.33, 0.0), W(0.42, 0.34, 0.02), W(0.43, -0.10, 0.03)]), 0.07, 5), 0.0175, 7, true)
	var home := Transform3D(Basis.IDENTITY, W(CX - 0.218, 5.88, -28.95 + 0.62 * 8))
	var ln: Node3D = z.call("mover", "NinthRope", last, home)
	var heap := Kit.new()
	heap.put(P.rope(heap, 0.26, "n.rope"), Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), W(0, 0.02, 0.27)))
	var hn: Node3D = z.call("mover", "NinthRopeDown", heap, Transform3D(Basis.IDENTITY, W(CX - 0.45, 0.02, home.origin.z)))
	hn.visible = false
	var st := {"t": -1.0}
	z.call("tick", func(dt: float) -> void:
		if float(st["t"]) < 0.0:
			return
		st["t"] = float(st["t"]) + dt
		var t: float = st["t"]
		ln.transform = home * Transform3D(Basis(Vector3.BACK, -0.10 * t), W(-0.15 * t, -9.0 * t * t, 0.0))
		if t > 0.95:
			st["t"] = -2.0
			ln.visible = false
			hn.visible = true)
	z.call("use", W(CX - 0.21, 1.5, home.origin.z), "Climb the rope", func(_c: Dictionary) -> bool:
		if not ln.visible:
			return true
		st["t"] = 0.0
		host.call("sound", "rope", z.transform * home.origin, 0.9)
		host.call("set_flag", "dojo.rope", true)
		host.call("toast", "The ninth rope", "It is tied to nothing. All of it comes down, forty pounds of it, and it takes its time.\n\nOne asks a rope first.", 7.0)
		return true, {"kind": "use", "id": "rope9", "reach": 1.7, "name": "A rope", "sub": "Newer than the others", "until": func() -> bool: return not ln.visible, "box": [CX - 0.30, 0.3, home.origin.z - 0.07, CX - 0.13, 2.4, home.origin.z + 0.07]})
	z.call("use", W(CX, 1.5, -26.78), "Climb the rope", func(_c: Dictionary) -> bool:
		var a := _me(z)
		var zz := clampf(a.z, -28.6, -24.6)
		host.call("sound", "rope", z.transform * W(CX, 1.5, zz), 0.7)
		host.call("haul_in", "dojo", [a, W(CX - 0.42, 0.25, zz), W(CX - 0.42, 5.6, zz), W(CX - 0.36, 6.35, zz), W(CX, 6.24, zz)], 3.4, {"look": W(-8.0, 3.4, zz + 3.0), "then": func() -> void:
			if not bool(host.call("flag", "dojo.beam", false)):
				host.call("set_flag", "dojo.beam", true)
				host.call("toast", "On the beam", "From here they are as tall as you are, and one sees the rods.\n\nThe novices sleep up here when there is a guest in the hall. They have left the dice.", 8.0)})
		return true, {"kind": "use", "id": "ropes", "reach": 2.0, "name": "Eight ropes", "sub": "Hands only", "boxes": [[CX - 0.14, 0.05, -29.0, CX + 0.14, 6.0, -24.3]]})
	# the novices' nest at the beam's north end: boards on the beam's head, a blanket, a stump of candle
	k.bx("n.plank", CX - 0.62, 6.205, -29.60, CX + 0.62, 6.24, -28.70, 0.006)
	k.bx("n.plank", CX - 0.60, 6.165, -29.50, CX + 0.60, 6.205, -29.40, 0.004)
	k.bx("n.plank", CX - 0.60, 6.165, -28.90, CX + 0.60, 6.205, -28.80, 0.004)
	k.sol_box(CX - 0.62, 6.17, -29.60, CX + 0.62, 6.24, -28.70)
	k.push(k.at(W(CX + 0.22, 6.24, -29.20), 0.3))
	var rows: Array = []
	for r in 7:
		var row := PackedVector3Array()
		for c in 9:
			var u := c / 8.0 - 0.5
			var v := r / 6.0 - 0.5
			row.append(W(u * 0.66, 0.012 + 0.045 * absf(sin(u * 7.0 + v * 3.0)) * (0.4 + 0.6 * absf(v)), v * 0.62))
		rows.append(row)
	k.sheet("n.felt", rows, false, -1.0, true)
	k.pop()


## THE BED OF BLACK SAND, in iron, over embers: into it with the flat hand, a thousand times. It is sifted for what people leave in it
static func _sand(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	k.push(k.at(W(CX - 0.02, 0.0, -7.65)))
	for s: float in [-1.0, 1.0]:
		k.bx("n.bas", -0.36, 0.0, s * 0.86 - 0.09, 0.36, 0.52, s * 0.86 + 0.09, 0.014)
	k.bx("n.iron", -0.40, 0.52, -1.02, 0.40, 0.55, 1.02, 0.006)
	for q: Array in [[-0.40, -1.02, -0.37, 1.02], [0.37, -1.02, 0.40, 1.02], [-0.37, -1.02, 0.37, -0.99], [-0.37, 0.99, 0.37, 1.02]]:
		k.bx("n.iron", q[0], 0.55, q[1], q[2], 0.74, q[3], 0.004)
	k.bx("n.iron", -0.33, 0.13, -0.62, 0.33, 0.16, 0.62, 0.004)
	k.lathe_at("g.ember", V(0.0, 0.0), PackedVector2Array([V(0.28, 0.165), V(0.16, 0.20), V(0.0, 0.215)]), 14)
	k.lathe_at("g.ember", V(0.02, -0.38), PackedVector2Array([V(0.23, 0.165), V(0.14, 0.19), V(0.0, 0.20)]), 12)
	var rows: Array = []
	for r in 33:
		var row := PackedVector3Array()
		for c in 13:
			var x := lerpf(-0.37, 0.37, c / 12.0)
			var zz := lerpf(-0.99, 0.99, r / 32.0)
			var y := 0.685 + 0.010 * sin(zz * 9.0 + x * 4.0) + 0.012 * sin(x * 11.0)
			for h: Array in [[-0.05, -0.50, 0.3], [0.08, 0.05, -0.2], [-0.04, 0.55, 0.1]]:      # where hands have gone in
				var d := V((x - float(h[0])) / 0.11, (zz - float(h[1])) / 0.15)
				y -= 0.085 * exp(-d.length_squared() * 1.6)
				y += 0.018 * exp(-pow(d.length() - 1.35, 2.0) * 5.0)
			row.append(W(x, y, zz))
		rows.append(row)
	k.sheet("d.sand", rows, false, -1.0)
	k.sol_box(-0.42, 0.0, -1.04, 0.42, 0.74, 1.04)
	k.pop()
	z.call("use", W(CX, 0.8, -7.65), "Put your hand in it", func(_c: Dictionary) -> bool:
		host.call("sound", "cloth", z.transform * W(CX, 0.7, -7.65), 0.7)
		if not bool(host.call("flag", "dojo.sand", false)):
			host.call("set_flag", "dojo.sand", true)
			host.call("give", "nail", 1)
			host.call("toast", "Black sand", "It is iron, and as warm as a stable. It closes over the wrist.\n\nSomething in it closes on a finger. It is a nail.", 7.0)
		else:
			host.call("toast", "Black sand", "The others do this until the skin has forgotten. You have done it twice.", 5.0)
		return true, {"kind": "use", "id": "sand", "reach": 1.9, "name": "Black sand", "sub": "Warm. A thousand times, with the flat of the hand", "box": [CX - 0.42, 0.5, -8.68, CX + 0.38, 0.76, -6.62]})


# ------------------------------------------------------------------ light
static func _light(z: Node3D) -> void:
	var fire := Color(1.0, 0.71, 0.43)
	for j in 8:
		var zz := field(j)
		z.call("spot", W(-LAMP_X, LAMP_Y, zz), W(-8.0, 1.95, zz), fire, 7.5, 9.0, 45.0, {"att": 0.7, "edge": 0.8, "shadow": true, "casts": Kit.STANDS, "spec": 0.25, "fog": 0.2, "bias": 0.02, "nbias": 0.3, "name": "Greeting%d" % j})
		z.call("omni", W(-LAMP_X - 0.05, 0.55, zz), fire, 0.5, 3.2, {"spec": 0.4, "fog": 0.0, "nogi": true})      # (not in the bake: a hand from its own screen, and standing there for four others, it was brighter than the bake can write down. What it cannot is cut off colour by colour: orange became white, and lay in the polished floor as a pale blue pool)
	for j in 8:
		var zz: float = POSTS[j]
		z.call("spot", W(LAMP_X, LAMP_Y, zz), W(8.0, 1.85, zz), fire, 6.0, 8.0, 45.0, {"att": 0.7, "edge": 0.8, "shadow": true, "casts": Kit.STANDS, "spec": 0.25, "fog": 0.2, "bias": 0.02, "nbias": 0.3, "name": "Post%d" % j})
		z.call("omni", W(LAMP_X + 0.05, 0.55, zz), fire, 0.4, 3.0, {"spec": 0.4, "fog": 0.0, "nogi": true})
	z.call("spot", NINTH, W(0.35, 2.05, 0.0), fire, 6.5, 9.0, 47.0, {"att": 0.7, "edge": 0.8, "shadow": true, "casts": Kit.STANDS, "spec": 0.25, "fog": 0.2, "bias": 0.02, "nbias": 0.3, "name": "Ninth"})
	# what comes back off the two walls that are lit, which is what one sees the rest of the hall by
	var wall := Color(1.0, 0.66, 0.40)
	z.call("area", W(-7.7, 2.7, -19.1), W(1, 0, 0), 28.0, 4.4, wall, 0.55, 17.0, {"spec": 0.0, "fog": 0.0, "name": "WestWall"})
	z.call("area", W(7.7, 2.6, -17.0), W(-1, 0, 0), 28.0, 4.0, wall, 0.45, 17.0, {"spec": 0.0, "fog": 0.0, "name": "EastWall"})
	# the north: the flames along the sill, which light the sword from below and the cloth behind it
	for x: float in [-1.75, 0.0, 1.75]:
		z.call("omni", W(x, 4.36, NORTH + 0.10), Color(1.0, 0.76, 0.50), 1.9, 4.6, {"spec": 0.08, "fog": 0.1, "shadow": true, "size": 0.12, "bias": 0.02, "nogi": true, "name": "Sill%d" % int(x * 4.0 + 8.0)})      # (none of them in the bake: a hand before blue silk, the middle one laid a pale blue pool on the boards at every lamp of the hall)
	z.call("omni", W(WHEEL.x, 8.4, WHEEL.y), BnMats.lamp("violet"), 0.9, 9.0, {"spec": 0.0, "fog": 0.0})
	z.call("bounce", W(0.1, 1.4, -17.0), W(18.0, 18.0, 36.0), {"energy": 1.35, "prop": 0.7, "without": ["flame"], "once": true})      # ("once": the lamps on the floor stood in it chalk white as well, and the polished boards showed that as pale pools)
	z.call("probe", W(0.0, 5.2, -17.0), W(16.2, 10.6, 34.4), {"off": W(0, -3.4, 0), "far": 60.0})

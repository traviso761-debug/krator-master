extends Node3D
## THE SOUND OF THE CITADEL (2026-12-27). Nothing in it was recorded: tools/make_sound.py works every sound out (data/sound/), and here is said where, when and how loud.
## WHAT IS HEARD WHERE. A sound goes the way a person would: through the plan's own doorways (cd_plan.gd LINKS). From the next room it comes out of the door, not out of the wall; through a
## shut leaf only its lower half does. Every loudness is written as one would measure it, in decibels a metre off, and a room keeps a sound up as its size and its walls allow (`_echo`: Sabine).
##   voices    whatever sounds for ever at one place: water where it falls (cd_flow.gd has written it down) or runs (the nearest point of its channel), hearths, the organ. The eight loudest
##   cues      what is struck once: `cue(name, at, k)`, by the builders, the doors, and the clock of the house (HOURS)
##   work      whoever sweeps is heard sweeping: what the people near one are doing says which (WORK), and it comes from their hands
##   birds     one call at a time, from trees that stand there; at dawn a great many, at noon hardly any, none while the sun is eclipsed
##   the Song  a phrase for every line of the Decree on the dulcimer, by whoever has to play it at that hour (`_music`)
## Off with --fx-off=cd_sound; nothing under the Dummy driver unless it is asked for (tests/citadel_sound_test.gd, tools/listen.gd).

const Workers := preload("res://krator/kworkers.gd")
const Plan := preload("res://citadel/cd_plan.gd")
const Water := preload("res://citadel/cd_water.gd")
const DIR := "res://citadel/data/sound/"

## a metre off, in decibels. (One whispers at 30, talks at 62, shouts at 84.)
const LOUD := {
	"door": 61.0, "shut": 68.0, "drip": 56.0, "bell_small": 72.0, "gong": 102.0, "drum_low": 97.0, "horn_low": 106.0, "harp": 70.0, "dulcimer": 74.0, "wood_click": 58.0, "wood_creak": 60.0,
	"wood": 60.0, "brass_turn": 60.0, "stone_drag": 70.0, "dice": 64.0, "paper": 50.0, "cloth": 44.0, "take": 54.0, "breath": 66.0, "swish": 53.0, "thump": 80.0, "slap": 60.0, "chop": 63.0,
	"step.stone": 51.0, "step.wood": 54.0, "step.gravel": 55.0, "step.soft": 40.0, "step.grass": 45.0, "step.water": 53.0,
	"clink": 60.0, "pour": 54.0, "pen": 40.0, "hammer": 80.0, "anvil": 87.0, "press": 82.0, "sticks": 80.0, "clap": 72.0, "bell_yard": 92.0, "staff": 80.0,
	"thrush": 84.0, "finch": 80.0, "warbler": 77.0, "dove": 74.0, "hoopoe": 80.0, "swallow": 74.0, "lark": 84.0, "bulbul": 87.0, "owl": 82.0, "stork": 84.0, "wings": 74.0, "glass": 76.0,
}
## what a room's walls, floor and stuffs swallow of a sound at each touch (0 a mirror, 1 a window). By room, or by the first word of its name; whatever is not here: SOAKS
const SOAKS := 0.13
const SOAK := {
	"waiting.felt": 0.55, "waiting.tile": 0.06, "waiting.glass": 0.08, "wheel.hub": 0.055, "wheel.gold": 0.22, "wheel.saffron": 0.20, "wheel.green": 0.18, "wheel.opal": 0.34, "wheel.blue": 0.46,
	"wheel.violet": 0.30, "wheel.white": 0.10, "wheel.crimson": 0.40, "sultan.robes": 0.42, "sultan.bed": 0.34, "sultan.linen": 0.40, "sultan.bath": 0.05, "sultan": 0.18, "decree.hall": 0.10,
	"dome.hall": 0.075, "dome.lattice": 0.30, "dome": 0.12, "ice": 0.035, "sea": 0.03, "temple.core": 0.10, "temple": 0.12, "harem.school": 0.15, "harem": 0.28, "bath.dress": 0.12, "bath": 0.045,
	"way": 0.07, "under.linen": 0.40, "divan.library": 0.30, "divan": 0.22, "tower.basin": 0.03, "tower": 0.07, "gate.passage": 0.06, "gate": 0.10, "spine": 0.085, "envoys": 0.18, "vizier": 0.18,
	"mint": 0.10, "seals": 0.18, "guard": 0.18, "yard": 0.24, "court": 0.16, "street": 0.20, "kitchen": 0.12, "feast": 0.12,
}
## yards that give a sound back: [how much, after how long (ms)]. Under the open sky there is no other echo
const YARDS := {"court": [0.10, 170.0], "cups": [0.16, 60.0], "harem": [0.14, 55.0], "vizier": [0.14, 45.0], "guard": [0.12, 70.0], "yard": [0.07, 130.0], "chasm": [0.26, 210.0], "gate": [0.05, 90.0], "talar": [0.08, 120.0]}
## what one treads on where nothing else has been written down
const FLOOR := {"forest": "grass", "rills": "gravel", "bowl": "gravel", "land": "grass", "wheel.blue": "soft", "waiting.felt": "soft", "waiting.tile": "soft", "sultan.ante": "soft", "yard.house": "wood", "harem.school": "wood", "wheel.violet": "wood",
	"envoys.school": "wood", "guard.hay": "soft", "guard.barrack": "wood", "under.men": "wood", "under.women": "wood"}
const STRIDE := 0.71
const ON_FOOT := ["walk", "stroll", "pace", "tray", "sack", "basket", "litter", "litter2", "kora", "push"]
const TALKS := {"sittalk": 1.0, "talk": 1.0, "tell": 1.0, "orate": 1.4, "sitdrink": 0.5, "bow": 0.5, "folded": 0.10, "behind": 0.10, "cross": 0.12, "chant": 0.0, "clap": 0.0, "sleep": 0.0, "pray": 0.0}
const STILL := 0.07                  # (whoever only sits or stands there coughs, and shifts a foot: a hall full of them is not silent)
## where one sings in a circle (figure's "chant"): the first five lines, on one note, by as many as are at it
const CHOIRS := ["temple.choir", "divan.song", "envoys.monk"]
## between two gardens there is a wall, and what falls over an edge below one is heard less: [m from which, m where all of it, decibels]
const BEHIND := [12.0, 45.0, 8.0]

## whoever does this (cd_sim_layer.gd `figure`) is heard doing it: [at a place whose name begins so, what, every so many seconds, from-to, loudness against LOUD]. The first that fits
const WORK := {
	"sweep": [["", "swish", 1.15, 1.4, 0.0]],
	"write": [["", "pen", 2.0, 4.5, 0.0]],
	"count": [["mint", "clink", 0.8, 3.0, -2.0], ["street", "clink", 3.0, 8.0, -4.0], ["harem.court", "dice", 14.0, 30.0, 0.0], ["", "wood_click", 1.0, 4.0, -8.0]],
	"stir": [["kitchen", "clink", 4.0, 11.0, -4.0], ["", "clink", 6.0, 14.0, -8.0]],
	"knead": [["kitchen", "slap", 3.0, 8.0, 0.0], ["", "slap", 3.0, 8.0, -4.0]],
	"mend": [["kitchen", "chop", 5.0, 15.0, 0.0], ["yard.shops", "hammer", 1.2, 5.0, -8.0], ["mint", "hammer", 1.0, 4.0, -8.0], ["guard", "hammer", 1.4, 6.0, -8.0], ["bath.fire", "wood_click", 2.0, 6.0, 0.0]],
	"beat": [["guard.drum", "drum_low", 1.9, 1.9, -6.0], ["bath.fire.wood", "thump", 3.0, 5.0, 0.0], ["yard.shops.smith", "anvil", 1.7, 4.2, -6.0], ["yard.shops.cooper", "hammer", 1.1, 3.4, -6.0], ["guard.stable", "hammer", 2.0, 6.0, -8.0]],
	"crank": [["mint.press", "press", 6.0, 9.0, 0.0], ["yard", "wood_creak", 2.5, 4.5, 0.0], ["ice", "wood_creak", 3.5, 7.0, 0.0], ["under", "wood_creak", 2.5, 4.5, 0.0], ["temple", "wood_creak", 3.0, 6.0, -2.0], ["", "brass_turn", 4.0, 8.0, -4.0]],
	"draw": [["", "pour", 6.0, 12.0, 0.0]], "water": [["", "pour", 5.0, 10.0, -2.0]],
	"weave": [["", "cloth", 2.0, 4.0, 0.0]],
	"spear": [["guard.drill", "sticks", 1.9, 3.0, -8.0]],
	"sitdrink": [["", "clink", 7.0, 22.0, -5.0]],
	"give": [["mint", "clink", 2.0, 5.0, -2.0], ["street", "clink", 3.0, 8.0, -4.0]],
}
const TUBS := ["yard.laundry.tubs", "yard.laundry.coppers"]      # (whatever they do there, it is wet cloth on stone)

## what a thing answers when one uses it (cd_things.gd): zone/thing -> [what, how loud as in `cue`]. Whatever is not here has its builder's own sound, or none
const HAND := {
	"walls/fore.drum.w": ["brass_turn", 0.8], "walls/fore.drum.e": ["brass_turn", 0.8], "walls/fore.spring": ["pour", 1.0], "land/trough": ["pour", 0.8], "gate/hatch": ["wood", 1.0], "gate/wheel.w": ["brass_turn", 0.9], "gate/wheel.e": ["brass_turn", 0.9],
	"gate/windlass": ["wood_creak", 1.0], "gate/horns": ["horn_low", -14.0], "court/valves": ["brass_turn", 0.7], "court/breath": ["brass_turn", 1.0], "talar/wheel": ["brass_turn", 1.0], "talar/gong": ["gong", 0.0], "talar/ewers": ["pour", 1.0],
	"waiting/bells": ["bell_small", 0.8], "waiting/tea": ["clink", 0.6], "waiting/lamp": ["brass_turn", 0.35], "feast/gong": ["gong", -3.0], "wheel/tree": ["brass_turn", 0.7], "wheel/tea": ["clink", 0.8], "wheel/hoist": ["wood_creak", 0.5], "sultan/hoist": ["wood_creak", 0.5],
	"divan/abacus": ["wood_click", 0.9], "divan/wheelso": ["wood_creak", 0.9], "divan/wheelsaid": ["wood_creak", 0.9], "upper/cake": ["cloth", 0.8], "dome/dulcimer": ["dulcimer", 1.0], "dome/moon": ["brass_turn", 0.4],
	"dome/river.water": ["pour", 1.0], "dome/river.wine": ["pour", 1.0], "dome/river.honey": ["clink", 0.4], "dome/river.milk": ["pour", 1.0], "dome/lift": ["wood_creak", 0.7], "ice/crane": ["wood_creak", 1.0], "ice/coats": ["cloth", 1.0],
	"harem/school.samyu": ["dulcimer", 0.9], "sea/boat": ["wood_creak", 0.6], "sea/lamps": ["drip", 1.0], "under/wheel": ["wood_creak", 1.0], "under/hall.urns": ["pour", 0.8], "under/men.stove": ["wood", 0.9],
	"under/wash.men": ["pour", 1.0], "under/wash.women": ["pour", 1.0], "under/linen.press": ["wood_creak", 1.0], "under/lamps.bench": ["brass_turn", 0.3], "kitchen/sinks": ["pour", 0.5], "kitchen/glass": ["clink", 0.6], "kitchen/hoist": ["wood_creak", 0.9],
	"mint/press.bars": ["clink", 1.2], "envoys/god.basin": ["drip", 1.2], "envoys/voth.lid": ["brass_turn", 0.7], "envoys/horn.1": ["cloth", 0.5], "envoys/horn.2": ["swish", 0.6], "envoys/horn.3": ["murmur", 0.5], "envoys/horn.4": ["breath", 0.8], "envoys/horn.5": ["murmur", 0.5], "envoys/horn.6": ["drip", 1.0], "envoys/back.pot": ["clink", 0.8], "bath/font": ["pour", 1.0], "bath/lines": ["cloth", 0.8], "bath/knock": ["wood", 1.1], "bath/cold": ["pour", 1.3],
	"bath/pool.crane": ["brass_turn", 0.8], "bath/fire.wood": ["thump", 0.5], "bath/fire.valves": ["brass_turn", 1.0], "yard/yard.bell": ["bell_yard", 0.0], "yard/shops.bolts": ["brass_turn", 0.9], "yard/shops.wheel": ["wood_creak", 0.9],
	"yard/laundry.mangle": ["wood_creak", 1.0], "yard/families.tap": ["pour", 1.0], "yard/fuel.kettle": ["clink", 0.7], "street/week.sweep": ["pour", 1.0], "street/baths.drink": ["pour", 0.7], "temple/wheel": ["brass_turn", 0.8],
	"temple/drums": ["wood_click", 1.0], "temple/press": ["wood_creak", 1.0], "chasm/oath": ["wood_creak", 0.5], "chasm/pail": ["wood_creak", 0.8],
}

## the clock of the house: [hour, day or -1 or several, zone, where in it, what, loudness against LOUD, how often, so many seconds apart]
const YARD_BELL := Vector3(-3.35, 2.6, 45.18)      # (yard axes: beside the Gate of Loads)
const HOURS := [
	[6.0, -1, "gate", Vector3(-17.0, 23.0, -1.0), "horn_low", 0.0, 1, 0.0], [12.0, -1, "talar", Vector3(5.75, 1.4, 4.55), "gong", 0.0, 1, 0.0], [18.0, -1, "gate", Vector3(-17.0, 23.0, -1.0), "horn_low", 0.0, 1, 0.0],
	[9.80, 0, "decree", Vector3(13.7, 1.4, 25.0), "gong", 0.0, 2, 3.4], [13.0, 0, "decree", Vector3(13.7, 1.4, 25.0), "gong", 0.0, 1, 0.0],
	[6.5, [0, 1, 2, 3, 4, 5], "yard", YARD_BELL, "bell_yard", 0.0, 1, 0.0], [7.0, [0, 2, 4], "yard", YARD_BELL, "bell_yard", 0.0, 1, 0.0], [17.75, 3, "feast", Vector3(-14.4, 1.4, 20.7), "gong", -3.0, 1, 0.0],      # (one stroke for each load that comes in: cd_sim_plan.gd CARTS)
	[10.75, 3, "gate", Vector3(-17.0, 23.0, -1.0), "horn_low", 0.0, 3, 7.5], [18.05, 3, "feast", Vector3(-2.0, 6.6, -11.0), "horn_low", 0.0, 1, 0.0], [20.9, 3, "feast", Vector3(-2.0, 6.6, -11.0), "horn_low", 0.0, 1, 0.0],
	[8.0, 2, "gate", Vector3(-17.0, 23.0, -1.0), "horn_low", 0.0, 2, 7.5],
	[22.0, -1, "cups", Vector3(-2.2, 2.0, 5.8), "bell_small", -12.0, 2, 0.9], [22.004, -1, "sultan", Vector3(3.2, 1.6, 17.0), "bell_small", -18.0, 2, 0.9],      # (it is not for anything. They ring back)
]
## what goes on while something goes on: [day, from, to, zone, where, what, how loud, least and greatest seconds between]
const WHILES := [
	[0, 10.0, 13.0, "decree", Vector3(3.6, 0.1, 10.2), "staff", 0.0, 24.0, 42.0],      # (the next one may come forward)
	[3, 10.9, 12.5, "decree", Vector3(3.6, 0.1, 10.2), "staff", 0.0, 60.0, 90.0],
	[6, 10.0, 12.5, "temple", Vector3(0.0, 1.2, 0.0), "bell_small", -8.0, 30.0, 50.0],      # (after every line of the Song)
]
const DRUM := ["court", Vector3(66.2, 1.0, -40.3), 6, 21]      # the gate company strikes every hour from six to nine in the evening, but for noon

## who sings where: garden (or what is seen of it) -> {bird: how often against the others}
const SINGS := {
	"rills": {"thrush": 3.0, "finch": 3.0, "warbler": 3.0, "glass": 1.2, "dove": 1.0}, "forest": {"thrush": 4.0, "dove": 3.0, "hoopoe": 1.6, "warbler": 2.0, "glass": 0.6}, "bowl": {"lark": 1.6, "finch": 3.0, "warbler": 3.0, "thrush": 1.0},
	"upper": {"finch": 2.0, "thrush": 1.5, "swallow": 2.5}, "court": {"swallow": 3.0, "finch": 2.0, "dove": 1.0}, "street": {"finch": 3.0, "dove": 2.0, "warbler": 1.0}, "harem": {"thrush": 2.0, "dove": 2.0, "finch": 1.0},
	"chasm": {"swallow": 2.0, "warbler": 1.0}, "vizier": {"dove": 3.0, "finch": 1.0}, "guard": {"dove": 1.0, "swallow": 1.0}, "envoys": {"thrush": 1.0, "finch": 2.0}, "yard": {"dove": 1.0, "swallow": 2.0, "finch": 1.0},
	"gate": {"swallow": 3.0}, "talar": {"swallow": 3.0}, "walls": {"swallow": 2.0, "dove": 1.0}, "temple": {"dove": 3.0}, "bath": {"finch": 2.0, "dove": 1.0}, "night": {}, "shells": {"finch": 2.0, "dove": 1.5},
}
const NIGHT_SINGS := {"night": {"bulbul": 5.0, "owl": 1.0}, "rills": {"owl": 1.0, "bulbul": 1.0}, "forest": {"owl": 2.0}, "upper": {"owl": 0.6}, "bowl": {"owl": 0.5}, "street": {"owl": 0.5}}
## how loud the air itself is out of doors: [wind, leaves, crickets at night, the town by day]
const AIRS := {"gate": [42, 24, 20, 40], "walls": [46, 0, 0, 40], "land": [40, 30, 30, 44], "tower": [44, 0, 0, 34], "talar": [36, 0, 0, 30], "court": [32, 30, 26, 30], "upper": [34, 34, 32, 22], "rills": [30, 38, 40, 20],
	"forest": [30, 42, 36, 16], "night": [30, 26, 42, 18], "bowl": [32, 34, 36, 20], "street": [30, 34, 32, 26], "chasm": [36, 26, 20, 10], "yard": [32, 20, 20, 30], "shells": [30, 26, 26, 26]}
const STANZAS := [11, 30, 36, 54]
## where a sound gets through and nobody could: [room, room, where, what is lost]
const MORE := [["decree.gongs", "decree.hall", Vector3(13.6, 9.0, 155.4), 7.0], ["divan.lattice", "divan.room", Vector3(-54.0, 12.5, 173.0), 0.0], ["dome.lattice", "dome.hall", Vector3(-108.0, 8.0, 88.0), 5.0]]

var host: Node
var on := false
var stats := {"made": 0, "ms": 0, "cues": {}, "sources": 0}
var told := {}                       # what is heard at this moment, for the tests and for tools/listen.gd
var rng := RandomNumberGenerator.new()
var _streams := {}                   # name -> AudioStreamOggVorbis
var _files := {}                     # name -> {what, sec, dB}
var _kin := {}                       # "door" -> ["door.0", …]
var _done: Array = []                # read by the worker, not yet taken
var _mx := Mutex.new()
var _task := -1
var _bus := {}                       # name -> index
var _fx := {}
var _bed := {}                       # name -> AudioStreamPlayer
var _voices: Array = []              # [{pl, src, lv, to}]
var _pool: Array = []                # [{pl, at, spl, room, until}]
var _later: Array = []               # [when, name, at, spl, pitch]
var _src: Array = []                 # {k, p, line, spl, room, node, pitch}
var _t := 0.0
var _tick := 0.0

# the plan as a sound knows it
var _rooms: Array = []               # [{id, zone, node, poly, box, y, h, vol}]
var _node := {}                      # room id -> its node (0: under the sky)
var _of: Array = []                  # node -> {id, vol, area, rt, dc, room}
var _ways: Array = []                # node -> [[other, where, kind, the door's record or null]]
var _reach := {}                     # node -> [what is lost on the way, how far between the first door and the last, the first, the last]
var _here := -1                      # the node one is in, and the room
var _room := ""
var _zone := ""
var _out := ""                       # and, indoors, the garden or yard before the nearest way out
var _ear := Vector3.INF
var _hour := -1.0

var _was := Vector3.INF
var _gone := 0.0
var _n := 0
var _busy := {}                      # person -> when they are next heard
var _paces := {}
var _choir := {}                     # place -> [how many sing, their middle, its node]
var _tread_wheel := false
var _folk := 0.0
var _bird_at := 0.0
var _perch := {}                     # zone -> PackedVector3Array
var _about := {}                     # zone -> the box round its trees
var _ground := {}                    # zone -> {cell: [index…]}
var _tread := {}
var _song := {"i": -1, "at": 0.0, "place": ""}


# ================================================================================================================ to begin with
func setup(h: Node, anyhow := false) -> void:
	host = h
	name = "Sound"
	on = KFxSwitch.on("cd_sound") and (anyhow or AudioServer.get_driver_name() != "Dummy" and DisplayServer.get_name() != "headless")
	rng.seed = 7
	_files = JSON.parse_string(FileAccess.get_file_as_string(DIR + "sound.json"))
	for n: String in _files:
		var c := n.get_slice(".", 0) if n.get_slice(".", 0) != "step" else n.get_slice(".", 0) + "." + n.get_slice(".", 1)
		if not _kin.has(c):
			_kin[c] = []
		(_kin[c] as Array).append(n)
	_lay_out()
	_gather()
	if not on:
		set_process(false)
		return
	_buses()
	for i in 8:
		_voices.append({"pl": _player(), "src": -1, "lv": 0.0, "to": 0.0})
	for i in 18:
		_pool.append({"pl": _player(), "at": Vector3.ZERO, "spl": 0.0, "until": 0.0, "n": ""})
	_task = WorkerThreadPool.add_task(_read, false, "the citadel's sound")


func _exit_tree() -> void:
	if _task >= 0:
		Workers.join(_task, "citadel sound")
		_task = -1
	for n: String in ["CitadelWall", "CitadelHall", "CitadelRoom", "Citadel"]:
		var i := AudioServer.get_bus_index(n)
		if _bus.has(n) and i > 0:
			AudioServer.remove_bus(i)


func _player() -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.bus = "CitadelRoom"
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED      # (how much of it comes to the ear is worked out here: by the door, not through the wall)
	p.attenuation_filter_cutoff_hz = 20500.0
	p.max_db = 6.0
	add_child(p)
	return p


## one for all of it, that keeps the loudest from cutting; what is near in its room; what is far off in it (mostly its echo by then); what comes through a leaf or a wall
func _buses() -> void:
	for q: Array in [["Citadel", "Master"], ["CitadelRoom", "Citadel"], ["CitadelHall", "Citadel"], ["CitadelWall", "CitadelRoom"]]:
		var i := AudioServer.get_bus_index(q[0])
		if i < 0:
			i = AudioServer.bus_count
			AudioServer.add_bus(i)
			AudioServer.set_bus_name(i, q[0])
			AudioServer.set_bus_send(i, q[1])
			match str(q[0]):
				"Citadel":
					var l := AudioEffectHardLimiter.new()
					l.ceiling_db = -0.8
					l.release = 0.25
					AudioServer.add_bus_effect(i, l)
				"CitadelRoom", "CitadelHall":
					var r := AudioEffectReverb.new()
					r.hipass = 0.06
					r.spread = 1.0
					r.wet = 0.0
					AudioServer.add_bus_effect(i, r)
				"CitadelWall":
					var f := AudioEffectLowPassFilter.new()
					f.cutoff_hz = 620.0
					f.db = AudioEffectFilter.FILTER_12DB
					AudioServer.add_bus_effect(i, f)
		_bus[q[0]] = i
		_fx[q[0]] = AudioServer.get_bus_effect(i, 0)


func _read() -> void:
	var t0 := Time.get_ticks_msec()
	for n: String in _files:
		var s := AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes(DIR + n + ".ogg"))
		if s != null:
			s.loop = str(_files[n]["what"]) in ["bed", "loop"]
		_mx.lock()
		_done.append([n, s])
		_mx.unlock()
		if Workers.cancelled():
			break
	_mx.lock()
	_done.append(["", Time.get_ticks_msec() - t0])
	_mx.unlock()


func _take() -> void:
	_mx.lock()
	var got := _done
	_done = []
	_mx.unlock()
	for q: Array in got:
		if q[0] == "":
			stats["ms"] = q[1]
			continue
		if q[1] == null:
			push_warning("citadel sound: %s cannot be read" % q[0])
			continue
		_streams[q[0]] = q[1]
		stats["made"] = int(stats["made"]) + 1
		if str(_files[q[0]]["what"]) == "bed":
			var p := AudioStreamPlayer.new()
			p.stream = q[1]
			p.bus = "Citadel"
			p.volume_db = -80.0
			add_child(p)
			p.play(rng.randf() * float(_files[q[0]]["sec"]))
			_bed[q[0]] = p


## decibels in the room -> decibels in the loudspeaker. (All of it: a pen and a gong are seventy apart. A loudspeaker that did that would be either silent or a danger)
static func mix(spl: float) -> float:
	return -15.0 + (spl - 88.0) * 0.62


# ================================================================================================================ the plan, for the ear
func _lay_out() -> void:
	_of = [{"id": "", "rt": 0.25, "dc": INF, "vol": INF, "area": INF}]
	_ways = [[]]
	var by := {}
	for r: Dictionary in host.get("rooms"):
		by[str(r["id"])] = r
	for id: String in by:
		var r: Dictionary = by[id]
		var box := Rect2((r["poly"] as PackedVector2Array)[0], Vector2.ZERO)
		for p: Vector2 in Plan.corners(r):
			box = box.expand(p)
		var a: float = Plan.area(r["poly"])
		_rooms.append({"id": id, "zone": str(r["zone"]), "poly": r["poly"], "bays": r.get("bays", []), "box": box, "y": float(r["y"]) - float(r.get("deep", 0.0)), "h": float(r["h"]) + float(r.get("deep", 0.0)), "vol": a * float(r["h"])})
	_rooms.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x["vol"] < y["vol"])
	# a gallery is a piece of the hall it looks into; whatever has no roof is all one place
	for id: String in by:
		var top := id
		for i in 4:
			if by[top].has("in") and by.has(by[top]["in"]):
				top = str(by[top]["in"])
		if bool(by[top].get("open", false)) or bool(by[id].get("open", false)):
			_node[id] = 0
		elif not _node.has(top):
			_node[top] = _of.size()
			_of.append(_echo(by[top]))
			_ways.append([])
			_node[id] = _node[top]
		else:
			_node[id] = _node[top]
	var leaves := {}
	if host.get("doors") != null:
		for d: Dictionary in (host.get("doors") as Node).get("list"):
			leaves["%s>%s" % [d["a"], d["b"]]] = d
	for l: Array in Plan.LINKS:
		if not by.has(l[0]) or not by.has(l[1]) or _node[l[0]] == _node[l[1]]:
			continue
		var o: Dictionary = l[8] if l.size() > 8 else {}
		var y := float(o.get("at_y", maxf(float(by[l[0]]["y"]), float(by[l[1]]["y"]))))
		var at := Vector3(float(l[2]), y + 1.4, float(l[3]))
		var d: Variant = leaves.get("%s>%s" % [l[0], l[1]], leaves.get("%s>%s" % [l[1], l[0]]))
		(_ways[_node[l[0]]] as Array).append([_node[l[1]], at, str(l[6]), d])
		(_ways[_node[l[1]]] as Array).append([_node[l[0]], at, str(l[6]), d])
	for q: Array in MORE:
		if by.has(q[0]) and by.has(q[1]) and _node[q[0]] != _node[q[1]]:
			(_ways[_node[q[0]]] as Array).append([_node[q[1]], q[2], "hole", q[3]])
			(_ways[_node[q[1]]] as Array).append([_node[q[0]], q[2], "hole", q[3]])


## how long a room keeps a sound (until it is a thousandth: Sabine's rule), and how far off a sound is as loud as what the room gives back of it
static func _echo(r: Dictionary) -> Dictionary:
	var a: float = Plan.area(r["poly"])
	var h := float(r["h"])
	var run := 0.0
	var P: PackedVector2Array = r["poly"]
	for i in P.size():
		run += P[i].distance_to(P[(i + 1) % P.size()])
	var id := str(r["id"])
	var soak := float(SOAK.get(id, SOAK.get(id.get_slice(".", 0), SOAKS)))
	for k: String in SOAK:
		if k.contains(".") and id.begins_with(k):
			soak = SOAK[k]
	var vol := a * h * (0.72 if h > 12.0 else 1.0)
	var S := 2.0 * a + run * h
	var rt := clampf(0.161 * vol / (S * soak + 0.0035 * vol), 0.25, 9.0)
	return {"id": id, "vol": vol, "area": a, "rt": rt, "dc": 0.057 * sqrt(vol / rt)}


## the smallest room that holds a point of the plan ("" : none, out of doors)
func room_at(p: Vector3) -> Dictionary:
	for r: Dictionary in _rooms:
		if (r["box"] as Rect2).has_point(Vector2(p.x, p.z)) and p.y > float(r["y"]) - 0.6 and p.y < float(r["y"]) + float(r["h"]) + 0.6 and Plan.holds(r, Vector2(p.x, p.z)):
			return r
	return {}


func _at(p: Vector3) -> int:
	var r := room_at(p)
	return 0 if r.is_empty() else int(_node[r["id"]])


## what is lost in a doorway
static func _loss(kind: String, d: Variant) -> float:
	if kind == "hole":
		return d
	if kind == "secret":
		return 21.0 if d == null or float((d as Dictionary)["e"]) < 0.08 else 4.0
	if d != null:
		return lerpf(17.0, 2.5, clampf(float((d as Dictionary)["e"]) * 2.5, 0.0, 1.0))
	return {"door": 6.0, "stair": 6.0, "spiral": 10.0, "hoist": 9.0, "ramp": 2.0, "gate": 2.0, "arch": 2.0, "bridge": 1.0}.get(kind, 4.0)


## from the room one is in to every other that can be heard from it
func _walk() -> void:
	_reach = {_here: [0.0, 0.0, Vector3.INF, Vector3.INF]}
	var open: Array = [_here]
	var done := {}
	while not open.is_empty():
		var best := 0
		for i in open.size():
			if float(_reach[open[i]][0]) + 0.25 * float(_reach[open[i]][1]) < float(_reach[open[best]][0]) + 0.25 * float(_reach[open[best]][1]):
				best = i
		var n: int = open[best]
		open.remove_at(best)
		if done.has(n):
			continue
		done[n] = true
		var q: Array = _reach[n]
		if float(q[0]) > 34.0:
			continue
		for w: Array in _ways[n]:
			var m: int = w[0]
			if done.has(m):
				continue
			var first: Vector3 = w[1] if q[2] == Vector3.INF else q[2]
			var step := 0.0 if q[3] == Vector3.INF else (q[3] as Vector3).distance_to(w[1])
			if n == 0 and q[3] == Vector3.INF and (w[1] as Vector3).distance_to(_ear) > 90.0:
				continue
			# (each room between is a room more to fill; and what has once come out under the sky gets less by every metre)
			var lost := float(q[0]) + _loss(w[2], w[3]) + (0.0 if q[3] == Vector3.INF else (20.0 * log(maxf(1.5, step)) / log(10.0) if n == 0 else 5.0))
			var far := float(q[1]) + (0.0 if n == 0 else step)
			if not _reach.has(m) or lost + 0.25 * far + (0.25 * first.distance_to(_ear) if n == _here else 0.0) < float(_reach[m][0]) + 0.25 * float(_reach[m][1]) + (0.25 * (_reach[m][2] as Vector3).distance_to(_ear) if n == _here else 0.0):
				_reach[m] = [lost, far, first, w[1]]
				open.append(m)


## under the sky all is one room, but not without its walls: from another garden, or from under an edge
func _between(p: Vector3, from: Vector3, zone: String, mine: String) -> float:
	var d := p.distance_to(from)
	var l := 0.0
	if zone != "" and zone != mine:
		l = float(BEHIND[2]) * smoothstep(float(BEHIND[0]), float(BEHIND[1]), d)
	return l + clampf((from.y - p.y - 6.0) * 0.45, 0.0, 9.0) * smoothstep(10.0, 40.0, Vector2(p.x - from.x, p.z - from.z).length())


## how loud something at p (in the room `node`) is at the ear: [decibels, where it seems to be, does it come through something shut, is it mostly echo, how far it has gone]
func heard(p: Vector3, node: int, spl: float, zone := "") -> Array:
	var mine: Dictionary = _of[_here]
	if node == 0:
		if _here == 0:
			spl -= _between(p, _ear, zone, _zone)
		elif _reach.has(0):
			spl -= _between(p, _reach[0][3], zone, _out)
	if node == _here:
		var d := maxf(0.8, p.distance_to(_ear))
		var back := 1.0 / (float(mine["dc"]) * float(mine["dc"])) if mine["dc"] != INF else 0.0
		return [spl + 10.0 * log(1.0 / (d * d) + back) / log(10.0), p, false, d > float(mine["dc"]), d]
	if not _reach.has(node):
		var d := maxf(1.5, p.distance_to(_ear))
		return [spl - 38.0 - 20.0 * log(d) / log(10.0), p, true, false, d]
	var q: Array = _reach[node]
	var its: Dictionary = _of[node]
	var a := maxf(0.8, p.distance_to(q[3]))
	var at_door := spl + 10.0 * log(1.0 / (a * a) + (1.0 / (float(its["dc"]) * float(its["dc"])) if its["dc"] != INF else 0.0)) / log(10.0)
	var d2 := maxf(1.0, (q[2] as Vector3).distance_to(_ear))
	var way := d2 + float(q[1])
	var back2 := 1.0 / (float(mine["dc"]) * float(mine["dc"])) if mine["dc"] != INF else 0.0
	var l := at_door - float(q[0]) - 2.0 + 10.0 * log(1.0 / (d2 * d2) + back2) / log(10.0) - 6.0 * log(1.0 + float(q[1]) * 0.1) / log(10.0)
	# (one stands in the doorway: then it is where it is)
	return [l, (q[2] as Vector3).lerp(p, clampf(1.6 - d2, 0.0, 1.0)), float(q[0]) > 11.0, d2 > float(mine["dc"]), way + a]


# ================================================================================================================ what sounds for ever
func _gather() -> void:
	_src.clear()
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		var z: Node3D = zones[id]
		var fr: Transform3D = (host.get("frames") as Dictionary).get(id, Transform3D.IDENTITY)
		for s: Array in z.get_meta("streams", []):
			var line := PackedVector3Array()
			for p: Vector3 in (s[0] as PackedVector3Array):
				line.append(fr * p)
			var wide := clampf(float(s[1]), 0.05, 5.0)
			var box := AABB(line[0], Vector3.ZERO)
			for p: Vector3 in line:
				box = box.expand(p)
			_src.append({"k": "rill" if wide < 1.6 else "sheet", "line": line, "box": box.grow(26.0), "p": line[0], "spl": 42.0 + 14.0 * log(wide / 0.36) / log(10.0), "node": null, "room": -1, "pitch": clampf(pow(0.36 / wide, 0.13), 0.78, 1.15), "zone": id})
		for s: Array in z.get_meta("hums", []):
			var p: Vector3 = fr * (s[1] as Vector3)
			_src.append({"k": s[0], "line": null, "p": p, "spl": s[2], "node": (s[3] as Dictionary).get("node"), "room": _at(p), "pitch": float((s[3] as Dictionary).get("pitch", 1.0)), "zone": id, "if": s[3]})
		for m: Node in z.find_children("*", "MeshInstance3D", true, false):
			if m.has_meta("heard"):
				var way := Transform3D.IDENTITY      # (from where it hangs up to the zone: the thing may be one that moves)
				var n := m.get_parent()
				while n != z and n is Node3D:
					way = (n as Node3D).transform * way
					n = n.get_parent()
				for s: Array in m.get_meta("heard"):
					var p: Vector3 = fr * (way * (s[1] as Vector3))
					if float(s[2]) > 30.0:
						_src.append({"k": s[0], "line": null, "p": p, "spl": s[2], "node": m if m.get_parent() != z else null, "room": _at(p + Vector3(0, 0.4, 0)), "pitch": clampf(1.12 - 0.008 * (float(s[2]) - 45.0), 0.72, 1.2), "zone": id})
		if z.has_meta("perches"):
			var l := PackedVector3Array()
			for p: Vector3 in (z.get_meta("perches") as PackedVector3Array):
				l.append(fr * p)
			_perch[id] = l
			var b := AABB(l[0], Vector3.ZERO)
			for p: Vector3 in l:
				b = b.expand(p)
			_about[id] = b
	for id: String in CHOIRS:
		if zones.has(id.get_slice(".", 0)):
			_src.append({"k": "chant", "line": null, "p": Vector3.ZERO, "spl": 0.0, "node": null, "room": 0, "pitch": 1.0, "zone": id.get_slice(".", 0), "choir": id})
	stats["sources"] = _src.size()


## how far the great court's fountain is up (cd_water.gd `breath`), wherever one is: 0 .. 1
func _siphon() -> float:
	var c: Node = (host.get("zones") as Dictionary).get("court")
	return Water.breath(float((c.get_meta("breath") as Dictionary)["t"])) if c != null and c.has_meta("breath") else 0.0


## the nearest point of a line
static func _nearest(line: PackedVector3Array, p: Vector3) -> Vector3:
	var best := line[0]
	var bd := INF
	for i in line.size() - 1:
		var q := Geometry3D.get_closest_point_to_segment(p, line[i], line[i + 1])
		var d := q.distance_squared_to(p)
		if d < bd:
			bd = d
			best = q
	return best


func _listen() -> void:
	var l: Array = []
	var held := {}
	for v: Dictionary in _voices:
		if int(v["src"]) >= 0:
			held[int(v["src"])] = true
	for i in _src.size():
		var s: Dictionary = _src[i]
		if s["node"] != null and not (s["node"] as Node3D).is_inside_tree():
			continue
		if s["node"] != null:      # (a fall that has stopped, a jet put away)
			var n: Node = s["node"]
			var shown := true
			while n != null and n is Node3D and not n.has_meta("streams"):
				shown = shown and (n as Node3D).visible
				n = n.get_parent()
			if not shown:
				continue
		var p: Vector3 = s["p"]
		var spl := float(s["spl"])
		if s.has("if"):
			if (s["if"] as Dictionary).has("breath"):
				spl += 20.0 * log(maxf(0.01, _siphon())) / log(10.0)
			if (s["if"] as Dictionary).has("tread") and not _tread_wheel:
				continue
		if s.has("choir"):
			var who: Array = _choir.get(s["choir"], [])
			if who.is_empty():
				continue
			p = who[1]
			s["p"] = p
			s["room"] = who[2]
			spl = 58.0 + 10.0 * log(float(who[0])) / log(10.0)
		if s["node"] != null and (s["node"] as Node3D).get_parent() is Node3D:      # (a fountain that is only half up)
			spl += 16.0 * log(clampf(((s["node"] as Node3D).get_parent() as Node3D).scale.y, 0.02, 1.0)) / log(10.0)
		if s["line"] != null:
			if not (s["box"] as AABB).has_point(_ear):
				continue
			p = _nearest(s["line"], _ear)
			if p.distance_to(_ear) > 26.0:
				continue
			s["p"] = p
			s["room"] = _at(p + Vector3(0, 0.5, 0))
		elif spl - 20.0 * log(maxf(1.0, p.distance_to(_ear))) / log(10.0) < 4.0 and int(s["room"]) == 0:
			continue
		var h := heard(p, int(s["room"]), spl, s["zone"])
		if float(h[0]) > 15.0:
			l.append([float(h[0]) + (3.0 if held.has(i) else 0.0), i, h])
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	l.resize(mini(l.size(), _voices.size()))
	var want := {}
	for q: Array in l:
		want[q[1]] = q[2]
	told["voices"] = l.map(func(q: Array) -> Array: return [_src[q[1]]["k"], _src[q[1]]["zone"], snappedf(float(q[2][0]), 0.1)])
	for v: Dictionary in _voices:
		var i: int = v["src"]
		if want.has(i):
			_aim(v, want[i])
			want.erase(i)
		else:
			v["to"] = 0.0
	for i: int in want:
		for v: Dictionary in _voices:
			if float(v["to"]) == 0.0 and float(v["lv"]) < 0.004 and (int(v["src"]) < 0 or not want.has(int(v["src"]))):
				var s: Dictionary = _src[i]
				if not _streams.has(s["k"]):
					break
				var pl: AudioStreamPlayer3D = v["pl"]
				v["src"] = i
				pl.stream = _streams[s["k"]]
				pl.pitch_scale = s["pitch"]
				pl.volume_db = -80.0
				_aim(v, want[i])
				pl.play(rng.randf() * float(_files[s["k"]]["sec"]))
				break


func _aim(v: Dictionary, h: Array) -> void:
	var s: Dictionary = _src[int(v["src"])]
	v["to"] = db_to_linear(mix(h[0]) - float(_files[s["k"]]["dB"]))
	_put(v["pl"], h)


func _put(pl: AudioStreamPlayer3D, h: Array) -> void:
	pl.global_position = host.call("there", h[1])
	var b := "CitadelWall" if h[2] else ("CitadelHall" if h[3] else "CitadelRoom")
	if pl.bus != b:
		pl.bus = b


# ================================================================================================================ what is struck once
## at: in the scene. k: how loud against what it is (0..1), or from 0 down in decibels
func cue(n: String, at: Vector3, k := 1.0, pitch := 1.0) -> void:
	stats["cues"][n] = int((stats["cues"] as Dictionary).get(n, 0)) + 1
	if not on:
		return
	strike(n, host.call("here", at), k if k <= 0.0 else 20.0 * log(k) / log(10.0), pitch)


## the same, at a place of the plan
func strike(n: String, p: Vector3, db := 0.0, pitch := 1.0, node := -1) -> void:
	var name_ := _one_of(n)
	if name_ == "" or not _streams.has(name_) or _here < 0:
		return
	var spl := float(LOUD.get(n, LOUD.get(n.get_slice(".", 0), 60.0))) + db
	var room := node if node >= 0 else _at(p)
	if room == 0 and not n.begins_with("step"):
		spl -= 0.0 if _here < 0 else _between(p, _ear if _here == 0 else (_reach[0][3] if _reach.has(0) else p), _outside_of(p), _zone if _here == 0 else _out)
	var h := heard(p, room, spl)
	if float(h[0]) < 14.0:
		return
	var late := float(h[4]) / 340.0      # (it takes its time to come)
	if late > 0.05:
		_later.append([_t + late, name_, p, spl, pitch, room])
	else:
		_play(name_, p, spl, pitch, room, h)


func _one_of(n: String) -> String:
	var l: Array = _kin.get(n, [n] if _files.has(n) else [])
	return "" if l.is_empty() else l[rng.randi() % l.size()]


func _play(name_: String, p: Vector3, spl: float, pitch: float, room: int, h: Array) -> void:
	var best: Dictionary = {}
	for q: Dictionary in _pool:
		if best.is_empty() or float(q["until"]) < float(best["until"]):
			best = q
	if float(best["until"]) > _t:      # (all at work: the faintest gives way, if it is fainter)
		for q: Dictionary in _pool:
			if float(q["now"]) < float(best["now"]):
				best = q
		if float(best["now"]) > float(h[0]):
			return
	best["at"] = p
	best["spl"] = spl
	best["room"] = room
	best["n"] = name_
	best["now"] = h[0]
	best["until"] = _t + float(_files[name_]["sec"]) / pitch
	var pl: AudioStreamPlayer3D = best["pl"]
	pl.stop()
	pl.stream = _streams[name_]
	pl.pitch_scale = pitch * rng.randf_range(0.975, 1.025) if spl < 90.0 else pitch
	_put(pl, h)
	pl.volume_db = clampf(mix(h[0]) - float(_files[name_]["dB"]), -70.0, 6.0)
	pl.play()
	told["last"] = [name_, snappedf(float(h[0]), 0.1), h[2]]
	if told.has("log"):
		(told["log"] as Array).append([snappedf(_t, 0.01), name_, snappedf(float(h[0]), 0.1), h[2], snappedf(float(h[4]), 0.1)])


# ================================================================================================================ a moment of it
func enter(id: String) -> void:
	_zone = id


## one has gone away from the citadel, or come back to it (cd_mounted.gd)
func hush(quiet: bool) -> void:
	if not on or quiet == not is_processing():
		return
	set_process(not quiet)
	for q: Dictionary in _voices + _pool:
		if quiet:
			(q["pl"] as AudioStreamPlayer3D).stop()
	for v: Dictionary in _voices:
		if quiet:
			v["src"] = -1
			v["lv"] = 0.0
	for n: String in _bed:
		if quiet:
			(_bed[n] as AudioStreamPlayer).volume_db = -80.0


func _process(dt: float) -> void:
	if not _done.is_empty():
		_take()
	_t += dt
	_ear = host.call("eye_at")
	_tick -= dt
	if _tick <= 0.0:
		_tick = 0.16
		_moment()
	if _here < 0:
		return
	for i in range(_later.size() - 1, -1, -1):
		var q: Array = _later[i]
		if float(q[0]) <= _t:
			_later.remove_at(i)
			_play(q[1], q[2], q[3], q[4], q[5], heard(q[2], q[5], q[3]))
	for v: Dictionary in _voices:
		if int(v["src"]) < 0:
			continue
		v["lv"] = lerpf(v["lv"], v["to"], clampf(dt * 3.2, 0.0, 1.0))
		(v["pl"] as AudioStreamPlayer3D).volume_db = clampf(linear_to_db(maxf(1e-4, float(v["lv"]))), -80.0, 6.0)
		if float(v["to"]) == 0.0 and float(v["lv"]) < 0.002:
			(v["pl"] as AudioStreamPlayer3D).stop()
			v["src"] = -1
	_answer(dt)
	_feet()
	_music()


func _moment() -> void:
	var r := room_at(_ear)
	_room = "" if r.is_empty() else str(r["id"])
	_here = 0 if r.is_empty() else int(_node[_room])
	_zone = str(r["zone"]) if not r.is_empty() else ("walls" if _ear.y < -14.0 else _outside_of(_ear - Vector3(0, 1.0, 0)))
	var t0 := Time.get_ticks_usec()
	_walk()
	_out = _outside_of(_reach[0][3]) if _here != 0 and _reach.has(0) else ""
	_listen()
	for q: Dictionary in _pool:      # (one walks while a gong still sounds)
		if float(q["until"]) > _t and (q["pl"] as AudioStreamPlayer3D).playing:
			var h := heard(q["at"], int(q["room"]), float(q["spl"]))
			q["now"] = h[0]
			_put(q["pl"], h)
			(q["pl"] as AudioStreamPlayer3D).volume_db = clampf(mix(h[0]) - float(_files[q["n"]]["dB"]), -70.0, 6.0)
	_people()
	_airs()
	_birds()
	_clock()
	stats["us"] = lerpf(float(stats.get("us", 0.0)), Time.get_ticks_usec() - t0, 0.05)


## the room one is in answers: its echo comes to meet one, a second or so from one to the next
func _answer(dt: float) -> void:
	var k := clampf(dt * 2.2, 0.0, 1.0)
	var o: Dictionary = _of[_here]
	var rt := float(o["rt"])
	var pre := 8.0
	var near := 0.0
	var far := 0.0
	if _here == 0:
		var y: Array = YARDS.get(_zone, [0.0, 20.0])
		near = float(y[0])
		far = near * 1.6
		pre = y[1]
		rt = 1.3 if near > 0.2 else 0.5
	else:
		near = clampf(0.55 / maxf(1.0, float(o["dc"])), 0.04, 0.50)
		far = clampf(0.30 + 0.09 * rt, 0.3, 0.95)
		pre = clampf(pow(float(o["vol"]), 1.0 / 3.0) * 2.2, 4.0, 90.0)
	told["room"] = [_room, snappedf(rt, 0.01), snappedf(near, 0.01), snappedf(far, 0.01)]
	# (Godot's room is eight combs of 25 to 37 thousandths of a second. What each gives back so that a sound is a thousandth after rt seconds:)
	var size := clampf((pow(10.0, -3.0 * 0.0315 / rt) - 0.7) / 0.28, 0.0, 1.0)
	for n: String in ["CitadelRoom", "CitadelHall"]:
		var e: AudioEffectReverb = _fx[n]
		e.room_size = lerpf(e.room_size, size, k)
		e.damping = lerpf(e.damping, 0.30 if rt > 2.5 else 0.55, k)
		e.wet = lerpf(e.wet, near if n == "CitadelRoom" else far, k)
		e.dry = 0.92 if n == "CitadelRoom" else lerpf(e.dry, 0.92 if _here == 0 else 0.55, k)
		if absf(e.predelay_msec - pre) > 2.0:
			e.predelay_msec = pre
			e.predelay_feedback = 0.25 if _here == 0 and near > 0.05 else 0.0


## the air: a wind in the open, leaves, crickets when it is dark, the town as far as one hears it; and indoors a room is never quite silent
func _airs() -> void:
	var want := {}
	var light: Dictionary = host.get("daylight")
	var day := clampf(float(light["day"]), 0.0, 1.0)
	var hour := float(host.get("sim_hour"))
	if _here == 0:
		var a: Array = AIRS.get(_zone, [30, 24, 24, 24])
		var up := clampf((_ear.y - 8.0) * 0.5, 0.0, 10.0)
		want = {"wind": float(a[0]) + up, "leaves": float(a[1]), "night": float(a[2]) if day < 0.12 else 0.0, "town": float(a[3]) * (1.0 if hour > 6.5 and hour < 20.0 else 0.6)}
	else:
		var id := str(_of[_here]["id"])
		want["air"] = 27.0
		if id.begins_with("under") or id.begins_with("way") or id.begins_with("kitchen"):
			want = {"under": 37.0, "air": 24.0}
		elif id.begins_with("sea"):
			want = {"cave": 47.0, "air": 26.0}
		elif id.begins_with("ice"):
			want = {"ice": 40.0, "wind": 26.0}
		if _reach.has(0):      # (what comes in from outside by the nearest way)
			var q: Array = _reach[0]
			var less := float(q[0]) + 10.0 * log(1.0 + (q[2] as Vector3).distance_to(_ear) * 0.6 + float(q[1])) / log(10.0) + 5.0
			var a: Array = AIRS.get(_out, [30, 24, 24, 24])
			for j in 4:
				var nm: String = ["wind", "leaves", "night", "town"][j]
				want[nm] = maxf(float(want.get(nm, 0.0)), (float(a[j]) if j != 2 or day < 0.12 else 0.0) - less)
	want["murmur"] = _folk
	told["beds"] = want
	for n: String in _bed:
		var p: AudioStreamPlayer = _bed[n]
		var l := float(want.get(n, 0.0))
		var to := db_to_linear(mix(l) - float(_files[n]["dB"])) if l > 14.0 else 0.0
		var a := lerpf(db_to_linear(p.volume_db), to, 0.16 * (0.9 if to > db_to_linear(p.volume_db) else 1.3))
		p.volume_db = linear_to_db(maxf(1e-4, a))


func _outside_of(p: Vector3) -> String:
	for r: Dictionary in _rooms:
		if int(_node[r["id"]]) == 0 and (r["box"] as Rect2).grow(2.5).has_point(Vector2(p.x, p.z)) and absf(p.y - float(r["y"])) < 6.0:
			return r["zone"]
	return "shells"


# ================================================================================================================ people
## who talks near one is a murmur; who works is heard at it; who walks by has feet
func _people() -> void:
	var sim: Variant = host.get("sim")
	_folk = lerpf(_folk, 0.0, 0.12) if sim == null else _folk
	if sim == null:
		return
	var power := 0.0
	var talkers := 0.0
	var steps := 0
	var mine: Dictionary = _of[_here]
	var back := 1.0 / (float(mine["dc"]) * float(mine["dc"])) if mine["dc"] != INF else 0.0
	var singing := {}
	var treading := false
	var names: Array = sim.get("rooms")
	var whose: Variant = sim.get("node_room")
	for c: Dictionary in sim.get("_near"):
		if bool(c.get("hid", false)):
			continue
		var in_room := str(names[whose[int(c["node"])]])
		var p: Vector3 = c["mv_at"] if c.get("mv_at") is Vector3 else c["spot"]
		var d := p.distance_to(_ear)
		if d > 32.0:
			continue
		var node := int(_node.get(in_room, 0))
		var lost := 0.0
		if node != _here:
			if not _reach.has(node):
				continue
			lost = float(_reach[node][0]) + 4.0
			if lost > 22.0:
				continue
		var f: Dictionary = sim.call("figure", c)
		var how := str(f["how"])
		if how == "chant" and str(c["place"]) in CHOIRS:
			var q: Array = singing.get_or_add(str(c["place"]), [0, Vector3.ZERO, node])
			q[0] = int(q[0]) + 1
			q[1] = (q[1] as Vector3) + p + Vector3(0, 1.0, 0)
		if str(f["kind"]) == "wheel" and how == "walk":
			treading = true
		var t := float(TALKS.get(how, 0.0 if how in ON_FOOT else STILL))
		if t > 0.0:
			power += t * (1.0 / maxf(1.0, d * d) + back) * pow(10.0, -lost * 0.1)
			talkers += t * pow(10.0, -lost * 0.05)
		var i := int(c["i"])
		if how in ON_FOOT:
			if d < 9.0 and float(f["went"]) >= 0.0 and steps < 4:
				var n := int(float(f["went"]) / 0.70)
				if _paces.get(i, -1) != n:
					if _paces.has(i) and n - int(_paces[i]) < 3:
						strike("step." + floor_of(p, str(c["zone"]), in_room), p, -4.0, rng.randf_range(0.94, 1.08), node)
						steps += 1
					_paces[i] = n
			if str(c["line"]).begins_with("traybearer") and str(c["zone"]) == "chasm" and float(_busy.get(i, 0.0)) < _t:      # (the one with the bell: they do not hear each other there)
				_busy[i] = _t + 1.7
				strike("bell_small", p + Vector3(0, 1.1, 0), -10.0, 1.0, node)
			continue
		_paces.erase(i)
		if d > 26.0 or float(_busy.get(i, 0.0)) > _t:
			continue
		var at := str(c["place"])
		var w: Array = []
		if at in TUBS and how != "folded":
			w = ["", "thump", 0.9, 1.5, -4.0]
		else:
			for q: Array in WORK.get(how, []):
				if at.begins_with(q[0]):
					w = q
					break
		if w.is_empty():
			_busy[i] = _t + 1.0
			continue
		if _busy.has(i):
			strike(w[1], p + Vector3(0, 0.95, 0) + Vector3(sin(float(f["yaw"])), 0, cos(float(f["yaw"]))) * 0.4, w[4], rng.randf_range(0.95, 1.05), node)
		_busy[i] = _t + rng.randf_range(w[2], w[3])
	for id: String in singing:
		singing[id][1] = (singing[id][1] as Vector3) / float(singing[id][0])
	_choir = singing
	_tread_wheel = treading
	# (three are a conversation, and one that nobody here can make up; from there on it is the sound of a room with people in it)
	var to := 0.0 if talkers < 1.5 else 57.0 + 10.0 * log(power) / log(10.0) - 4.0 * clampf(4.0 - talkers, 0.0, 2.5)
	_folk = lerpf(_folk, maxf(0.0, to), 0.12)


## what is under the feet at p: written down by the kit (cd_kit.gd `treads`), found by the square it lies in
func floor_of(p: Vector3, zone: String, room := "") -> String:
	if not _ground.has(zone):
		var g := {}
		var zones: Dictionary = host.get("zones")
		var list: Array = (zones[zone] as Node3D).get_meta("treads", []) if zones.has(zone) else []
		for i in list.size():
			var r := Rect2((list[i][1] as PackedVector2Array)[0], Vector2.ZERO)
			for q: Vector2 in (list[i][1] as PackedVector2Array):
				r = r.expand(q)
			for x in range(floori(r.position.x / 4.0), floori(r.end.x / 4.0) + 1):
				for y in range(floori(r.position.y / 4.0), floori(r.end.y / 4.0) + 1):
					var c := Vector2i(x, y)
					if not g.has(c):
						g[c] = PackedInt32Array()
					var l: PackedInt32Array = g[c]
					l.append(i)
					g[c] = l
		_ground[zone] = g
		_tread[zone] = list
	var fr: Transform3D = (host.get("frames") as Dictionary).get(zone, Transform3D.IDENTITY)
	var q := fr.affine_inverse() * p
	var best := ""
	var by := q.y - 0.4
	for i: int in (_ground[zone] as Dictionary).get(Vector2i(floori(q.x / 4.0), floori(q.z / 4.0)), PackedInt32Array()):
		var l: Array = _tread[zone][i]
		if float(l[2]) >= by and float(l[2]) < q.y + 0.16 and Geometry2D.is_point_in_polygon(Vector2(q.x, q.z), l[1]):
			by = l[2]
			best = l[0]
	if best != "":
		return best
	for k: String in FLOOR:
		if k.contains(".") and room.begins_with(k):
			return FLOOR[k]
	return FLOOR.get(zone, "stone")


func _feet() -> void:
	if not bool(host.get("walk_mode")):
		_was = Vector3.INF
		return
	var p: Vector3 = host.call("here", (host.get("walker") as Node3D).global_position)
	if _was == Vector3.INF or p.distance_to(_was) > 2.0:
		_was = p
		return
	_gone += Vector2(p.x - _was.x, p.z - _was.z).length()
	_was = p
	if _gone < STRIDE:
		return
	_gone = 0.0
	_n += 1
	var fam := floor_of(p, _zone, _room)
	told["foot"] = fam
	strike("step." + fam, p + Vector3(0.12 * (1 if _n % 2 else -1), 0.02, 0), 2.0 * sin(float(_n) * 2.3), 1.0 + 0.05 * sin(float(_n) * 1.7), _here)


# ================================================================================================================ birds
func _birds() -> void:
	if _t < _bird_at:
		return
	var day := clampf(float((host.get("daylight") as Dictionary)["day"]), 0.0, 1.0)
	var hour := float(host.get("sim_hour"))
	# at first light everybody at once, by noon hardly anybody; and nobody in the shadow of the giant
	var gap := 9.0
	if day > 0.10:
		gap = 0.9 if hour < 7.3 else (2.2 if hour < 11.0 else (5.0 if hour < 15.0 else (2.4 if hour < 18.0 else 1.5)))
	_bird_at = _t + gap * rng.randf_range(0.4, 1.7)
	if _here != 0 and (not _reach.has(0) or float(_reach[0][0]) > 14.0):
		return
	var near := {}
	var w := 0.0
	for id: String in _perch:
		var box: AABB = _about[id]
		var d := (((_ear - box.get_center()).abs() - box.size * 0.5) * Vector3(1, 0, 1)).max(Vector3.ZERO).length()
		if d < 60.0:
			for b: String in ((SINGS if day > 0.10 else NIGHT_SINGS).get(id, {}) as Dictionary):
				var q := float((SINGS if day > 0.10 else NIGHT_SINGS)[id][b]) / (1.0 + d * 0.06)
				near["%s %s" % [id, b]] = q
				w += q
	if w <= 0.0:
		return
	var x := rng.randf() * w
	for k: String in near:
		x -= float(near[k])
		if x > 0.0:
			continue
		var l: PackedVector3Array = _perch[k.get_slice(" ", 0)]
		var b := k.get_slice(" ", 1)
		var p := l[rng.randi() % l.size()]
		for i in 5:      # (one that is near enough to be told apart)
			if p.distance_to(_ear) < 55.0 and p.distance_to(_ear) > 5.0:
				break
			p = l[rng.randi() % l.size()]
		if b in ["swallow", "lark"]:
			p = _ear + Vector3(rng.randf_range(-24, 24), rng.randf_range(9, 20), rng.randf_range(-24, 24))
		strike(b, p, rng.randf_range(-6.0, 0.0), rng.randf_range(0.96, 1.05), 0)
		if b in ["thrush", "finch", "dove", "owl"] and rng.randf() < 0.45:      # (and is answered)
			var a := l[rng.randi() % l.size()]
			_later.append([_t + rng.randf_range(1.8, 5.0), _one_of(b), a, float(LOUD[b]) - 5.0, rng.randf_range(0.93, 1.0), 0])
		return


# ================================================================================================================ the hours
func _clock() -> void:
	var h := float(host.get("sim_hour"))
	var was := _hour
	_hour = h
	if was < 0.0 or h == was or fposmod(h - was, 24.0) > 0.5:
		return
	var day := posmod(int(host.get("sim_day")), 7)
	var frames: Dictionary = host.get("frames")
	for q: Array in HOURS:
		if (day in (q[1] as Array) if q[1] is Array else int(q[1]) < 0 or int(q[1]) == day) and fposmod(float(q[0]) - was, 24.0) < fposmod(h - was, 24.0) and frames.has(q[2]):
			for i in int(q[6]):
				_in(float(q[7]) * i, q[4], (frames[q[2]] as Transform3D) * (q[3] as Vector3), q[5])
	if floorf(h) != floorf(was) and int(h) >= int(DRUM[2]) and int(h) <= int(DRUM[3]) and int(h) != 12:
		_in(0.0, "drum_low", (frames[DRUM[0]] as Transform3D) * (DRUM[1] as Vector3), 4.0)
	for q: Array in WHILES:
		if day == int(q[0]) and h > float(q[1]) and h < float(q[2]) and float(_busy.get(q, 0.0)) < _t and frames.has(q[3]):
			if _busy.has(q):
				strike(q[5], (frames[q[3]] as Transform3D) * (q[4] as Vector3), q[6])
			_busy[q] = _t + rng.randf_range(q[7], q[8])
	# at night, when nobody is singing, the water wheel fills the bellows of the temple by turns, and then the whole place breathes
	if (h > 22.0 or h < 4.6) and float(_busy.get("breath", 0.0)) < _t:
		_busy["breath"] = _t + 7.5
		strike("breath", (frames["temple"] as Transform3D) * Vector3(10.4, 1.4, 22.8), 20.0, 0.5)
	# the three bellows under the great court: for a minute the leather fills and creaks, and then they are let go, one after the other, for as long as the fountain stands
	if frames.has("court") and float(_busy.get("lung", 0.0)) < _t:
		var up := _siphon() > 0.3
		_busy["lung"] = _t + (4.5 if up else rng.randf_range(8.0, 13.0))
		strike("breath" if up else "wood_creak", (frames["court"] as Transform3D) * Vector3(-7.4 + 5.2 * (int(_t) % 3), 0.95, 32.6), 0.0 if up else -14.0, 0.55 if up else 0.72)


func _in(sec: float, n: String, p: Vector3, db: float) -> void:
	var room := _at(p)
	var spl := float(LOUD[n]) + db
	var h := heard(p, room, spl)
	if float(h[0]) > 14.0:
		_later.append([_t + sec + float(h[4]) / 340.0, _one_of(n), p, spl, 1.0, room])


# ================================================================================================================ the dulcimer
## who plays, where, and from which line to which: the sim says who is at such a place. [place, whose line of the plan, first, last, how long they rest between two lines, a pupil?]
const PLAYS := [["dome.damsel", "mistress", 31, 54, 0.5, false], ["feast.music", "mistress", 1, 54, 0.6, false], ["harem.school.music", "mistress", 1, 54, 2.2, false], ["harem.school.music", "damsel", 0, 3, 5.0, true]]
func _music() -> void:
	if _t < float(_song["at"]):
		return
	_song["at"] = _t + 1.0
	var sim: Variant = host.get("sim")
	if sim == null:
		return
	for q: Array in PLAYS:
		var school: bool = q[5]
		var who: Array = []
		for c: Dictionary in sim.get("citizens"):
			if str(c["line"]) == q[1] and str(c["place"]) == q[0] and not bool(c.get("on_foot", false)) and not bool(c.get("hid", false)):
				who.append(c)
		if who.is_empty():
			continue
		var turn := "%s %s" % [q[0], q[1]]
		if str(_song["place"]) != turn:
			_song["place"] = turn
			_song["i"] = int(q[2]) - 1
		var i := int(_song["i"]) + 1
		if i > int(q[3]):
			i = q[2]
		_song["i"] = i
		var c: Dictionary = who[i % who.size()]      # (in the school one after the other has a go at the same line)
		var p: Vector3 = (c["mv_at"] if c.get("mv_at") is Vector3 else c["spot"]) + Vector3(0, 0.7, 0)
		var n := "school.%d" % i if school else "song.%02d" % i
		if not _streams.has(n) or p.distance_to(_ear) > 90.0:
			continue
		var node := _at(p)
		var h := heard(p, node, 72.0 if school else 75.0)
		if float(h[0]) > 14.0:
			_play(n, p, 72.0 if school else 75.0, 1.0, node, h)
		told["song"] = [n, q[0], snappedf(float(h[0]), 0.1)]
		_song["at"] = _t + float(_files[n]["sec"]) - 1.7 + float(q[4]) * (3.0 if not school and i in STANZAS else 1.0) * rng.randf_range(0.8, 1.2)
		return
	_song["place"] = ""
	told.erase("song")

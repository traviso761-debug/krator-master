class_name KArenaPlan
extends RefCounted
## THE ARENA AS A PLACE (HANDOFF-PACK-LESSONS-2026-12-16.md, job D; ASSET-PACK-NOTES.md ideas 35-37): the post-apoc kit's
## Thunderdome (kits/post-apoc/src/56-arena.js, building `arena`, 56 x 56 m, entry +z) run as a show. Plain data and pure
## functions: no nodes, nothing drawn. The scene (godot/thunderdome_arena.gd) draws what this says; the headless test
## (godot/tests/arena/thunderdome_timetable_test.gd) runs it on its own.
##
## WHERE (the kit's own numbers, 56-arena.js; x = cos(a) r, z = sin(a) r):
##   the floor     sand inside the pit wall (earth core r 10.9-11.6, tyres on its face, a sheet fence to 2.5 m, a timber cap
##                 to 2.65 m, the cage's iron ring 0.5 m on it, chain-link above: the wall a layered one, as Rome's)
##   the gates     E (a = 0) and W (a = PI) face each other on one axis: side A comes in by the W gate, side B (and the
##                 beasts) by the E; the S gate is the entry tunnel's. The bars in E and W rise for whoever is on the road
##                 through them and are down while a bout is fought ("the gates' bars", below)
##   the box       the VIP loge on the north (-z), midway between the two gates, deck at 3.6 m
##   the stands    four quadrants (arQ): tier 1 three rows (chair, bench, chair) at r 13.3-17.05, decks 0.9-2.2 m; a walkway
##                 at r 17.05-17.95, 3.0 m; tier 2 five rows (stool, bench, stool, bench, stool) at r 17.95-23.7, 3.9-8.1 m
##   the stairs    the kit has none (Rome's lacked them too): an aisle up the middle of each quadrant, a short steel flight
##                 at the front of each row from the level below (STAIR_RISE, STAIR_GOING), drawn by the scene from `stairs()`
##
## WHAT (Voth's 78j-life-arena.js, ported): eight weighted cards, one an even duel, the rest mismatches; a side's strength
## is the sum of its fighters' `str`, and a bout with no fight engine behind it (the headless test, or a missing rig)
## falls by Voth's roll, weighted str^1.6. Each card names its stage: the pieces brought in through the gates before the
## bout and taken out after, all outside the clear fighting circle (FIGHT_R).
##
## WHEN (one session, then the next): the house fills while the first card's stage is set; then each bout is enter (the
## fighters walk out of their gates, the gong), fight, after (the crowd on its feet; whoever is still up walks out, and the
## floor waits for him: `leaving`), change (the stage struck and the next one set); after the last bout the house empties
## while the floor is struck, and the next session begins. Every time is in seconds of the show (`pace` scales them all).
##
## THE CROWD (Voth's, rigged): each place is taken by one of the pool, its arrival and leaving hashed off the place (no
## draw order); it walks in from the nearest opening, round the ring corridor, up its aisle and along its row. Seated it
## sways between `sit`, `clap_sit`, `sit_answer` and `sit_drink`; roused (AROUSAL, bumped by the fight's events and
## decaying) a place rises and cheers past its own hashed threshold. A place that cannot see the floor (`sight`) is left
## empty: the scene seats nobody where there is nothing to watch.

const PIT_R := 10.9               # the pit wall's inner face
const WALL_IN := 10.83            # the cage's iron ring (on the wall's cap) inner face: the opaque edge a sight line crosses
const WALL_TOP := 3.15            # the cap (2.65) and the ring (0.5) on it; chain-link above is seen through
const FIGHT_R := 6.0              # the clear fighting circle: no stage piece inside it
const STAGE_R0 := 7.0             # stage pieces stand between these radii (their own half-size kept inside)
const STAGE_R1 := 9.9
const RING_R := 12.5              # the ring corridor's walking line, between the pit wall's tyres (to r 12.1) and the podium stairs
const RING_BY_ARCH := 12.36       # ... and where the posts of the S arch stand into it
const ARCH := Vector2(4.15, 11.95)    # those posts' inner corner (|x|, z)
const GATE_R := 11.4
const SEAT_UP := 0.48             # the `sit` clip's seat over the figure's feet
const EYE_SEATED := 1.26          # a seated figure's eyes over its feet (0.48 seat + 0.78)
const SEE_MIN := 0.5              # a place sees the floor if at least this share of the fighting circle is in view
const STAIR_RISE := 0.22
const STAIR_GOING := 0.27
const WALK_MPS := 1.43            # town.walk_ms (KGamePace)

## THE STANDS ARE RE-RAKED (the owner, 2026-12-17: "all seats can see the fight", the cage kept, a VIP box with the best
## view). The kit's stands (two tiers on low decks, 0.9-8.1 m) put their whole first tier under the cage's opaque ring, so
## the scene takes them out of the kit's mesh (the cage, the pit wall, the screen, the gates and the tunnel stay) and draws
## these rows instead. Each row's height comes from sight lines, as a stadium's does: a seated eye sees a fighter's knees
## (SIGHT_Y) at the near edge of the fighting circle over the cage's ring (WALL_TOP + WALL_MARGIN at WALL_IN), and over the
## eyes of the row in front by C_VALUE (the Green Guide's "good"). The front row stands on a podium (Rome's, about 4 m);
## the cage's top ring (RING2_LO up) is above every line to the floor.
const PODIUM_R := 13.9            # the podium's face: the first row's front
const ROW_D := 0.85               # a row's depth
const N_ROWS := 9                 # seat rows: five below the cross-aisle, four above it
const LOW_ROWS := 5
const WALK_W := 1.3               # the cross-aisle (Rome's praecinctio) where the lines would cross the cage's hoop
const HOOP_R := [11.39, 11.51]    # the cage's outer hoop (an iron band round its ribs, 5.7-5.86 m): no row's line to the
const HOOP_Y := [5.7, 5.86]       # floor's middle at chest height passes through it, for a short eye or a tall one
const EYE_TALL := 0.42
const SEAT_IN := 0.55             # a bench's middle (the seated figure's feet line) behind its row's front
const SIGHT_Y := 0.5              # what every seat sees: a fighter's knees at the circle's near edge
const C_VALUE := 0.09
const WALL_MARGIN := 0.05
const RING2_LO := 8.65            # the cage's top ring's underside (opaque from here to 9.2 m)
const BENCH_H := 0.45
const BENCH_SP := 0.7             # a seat's width along a bench
const AISLE_HALF := 0.75          # the aisle's strip, each side of its middle, kept clear of seats
## the box: on the north axis, midway between the E and W gates (Rome's pulvinar), in front of the stands' gap there;
## its deck as high as needs be for a seated eye at its back chairs to see the floor itself (y 0) at the circle's near
## edge, so nothing of a bout is hidden from it; reached by its own stair from behind
const BOX_A := 1.5 * PI
const BOX_R0 := 13.3              # its front rail
const BOX_D := 3.4
const BOX_W := 8.0
const BOX_CHAIRS := 6
const QUADS := [[0.2, PI / 2 - 0.34], [PI / 2 + 0.34, PI - 0.2], [PI + 0.2, 1.5 * PI - 0.42], [1.5 * PI + 0.42, TAU - 0.2]]
## each quadrant's opening: the axis angle its people come in on (SE, SW from the S tunnel; NW by the W gate; NE by the E)
const QUAD_DOOR := [PI / 2, PI / 2, PI, 0.0]

## the strength of each kind (Voth's ARENA_STR; bouts fought on the engine are tuned to it: README.md, "The odds"), the fighters' kinds and
## what each is drawn as
const STR := {"armed": 1.0, "netter": 1.1, "champion": 1.35, "unarmed": 0.42, "tiger": 1.8, "lizard": 1.2, "beetle": 1.45}
const KINDS := {
	"armed": {"tier": "span_bone_myrmillo"}, "netter": {"tier": "arena_retiarius_netter"},
	"champion": {"tier": "arena_champion"}, "pitfighter": {"tier": "drum_cauldron_pitfighter"},
	"unarmed": {"tier": "solstice_altar_captive"},
	"tiger": {"fauna": "br_arena_tiger"}, "lizard": {"fauna": "dalab-lizard"}, "beetle": {"fauna": "br_staghorn_beetle"},
}
const FIGHTER_PEOPLE := "captives_and_arena"
## the eight cards (Voth's roster: one even duel, the rest mismatches; w weights the draw); `stage` names the set
const CARDS := [
	{"key": "duel", "w": 3, "note": "matched pair, blade against blade", "a": ["armed"], "b": ["armed"], "stage": "clear"},
	{"key": "two_on_one", "w": 4, "note": "two pitfighters against a champion", "a": ["armed", "armed"], "b": ["champion"], "stage": "barricades"},
	{"key": "three_two", "w": 2, "note": "three on two, one of the two unarmed", "a": ["armed", "netter", "armed"], "b": ["champion", "unarmed"], "stage": "barricades"},
	{"key": "noxii", "w": 3, "note": "a condemned man, no blade, against a tiger", "a": ["unarmed"], "b": ["tiger"], "stage": "posts"},
	{"key": "hunt", "w": 3, "note": "two netters against a pit lizard", "a": ["netter", "netter"], "b": ["lizard"], "stage": "hunt"},
	{"key": "shell", "w": 2, "note": "one blade against a shell beetle", "a": ["armed"], "b": ["beetle"], "stage": "hunt"},
	{"key": "swarm", "w": 2, "note": "one man, two beasts", "a": ["champion"], "b": ["beetle", "lizard"], "stage": "hunt"},
	{"key": "mixed", "w": 2, "note": "an armed man and a condemned one against a tiger", "a": ["armed", "unarmed"], "b": ["tiger"], "stage": "posts"},
]
## the stage sets: [pack, node, half-size across, half-size deep] (the pack a props glb under res://data/props, the node
## its root by name; sizes measured off the glbs). A set's pieces are spread over the stage ring by `stage_spots`
const PIECES := {
	"rock_picket": ["outlaws/bdt_ddv_trailside_kit.glb", "BdtDdv_HorsePicketRock", 1.5, 1.05],
	"rock_horns": ["outlaws/bdt_ddv_trailside_kit.glb", "BdtDdv_HornsAndHandRock", 1.55, 1.05],
	"boulder": ["world/hykkousoi_scyvoi_trailside_kit.glb", "Scyvoi_KopjeTamgaBoundaryBoulder", 1.4, 1.4],
	"rockfall": ["outlaws/bdt_fg_trailside_kit.glb", "BdtFg_RockfallTripCrib", 2.3, 1.35],
	"felled_tree": ["outlaws/bdt_rv_trailside_kit.glb", "BdtRv_FelledHemlockAmbush", 2.6, 1.2],
	"bones": ["ruins/kennels.glb", "dv_beast_bones__v0", 1.2, 0.75],
	"chevaux": ["world/war_camps_fortification_kit.glb", "WarCamp_ChevauxAndMantletLine", 1.8, 0.9],
	"wagon_wreck": ["outlaws/bdt_sth_trailside_kit.glb", "BdtSth_WagonWreckBarricade", 2.6, 1.25],
	"carapace_barricade": ["world/south_rim_extraplanar_trailside_kit.glb", "Kraghoul_ObsidianAndCarapaceSaddleBarricade", 1.5, 0.8],
	"tor_breastwork": ["outlaws/bdt_ddv_trailside_kit.glb", "BdtDdv_TorBreastwork", 2.6, 1.15],
	"stake": ["outlaws/bdt_ifr_trailside_kit.glb", "BdtIfr_RedScaleStake", 1.0, 0.85],
	"skull_totem": ["outlaws/bdt_ts_trailside_kit.glb", "BdtTs_TinSkullTotem", 1.0, 0.9],
	"waterskin_pole": ["outlaws/bdt_sth_trailside_kit.glb", "BdtSth_CrackedWaterskinPole", 1.05, 0.9],
	"brazier": ["ruins/ruins_common.glb", "dv_brazier__v0", 0.42, 0.42],
}
const STAGES := {
	"clear": [],
	"hunt": ["boulder", "felled_tree", "rock_picket", "rockfall", "rock_horns", "bones"],
	"barricades": ["chevaux", "wagon_wreck", "carapace_barricade", "tor_breastwork", "chevaux"],
	"posts": ["stake", "skull_totem", "waterskin_pole", "stake", "brazier", "brazier"],
}

## the show's clock (seconds; `pace` scales them)
const FILL_S := 75.0
const ENTER_S := 14.0             # the fighters come in from outside the screen (OFFSTAGE_R) to their marks
const FIGHT_MAX_S := 75.0
const AFTER_S := 10.0             # at the least: nobody comes in by the gates while one of the bout is still on his way out (`leaving`) ...
const AFTER_MAX_S := 45.0         # ... unless something keeps him so long
## the change of the floor: the fallen dragged off and the old set struck (its first half), the next set brought in (its second). At the
## least: neither half is over, nor the emptying of the house, till the last of the hands is off the floor (`busy`)
const CHANGE_S := 140.0
const EMPTY_S := 80.0
const INTERVAL_S := 6.0
const BOUTS_PER_SESSION := 3
const HAUL_MPS := 1.2             # a sledge hauled by two hands, or one of the fallen dragged by them ...
const SWING_MPS := 1.5            # ... and in a bend no faster than the end they have it by may swing, and they walk
## where everyone not in the arena is: on the plaza just outside the rear screen (r 24.34) at an opening. No seat sees the
## ground there (the screen's top, 10.5 m, hides the plaza out to r 44 from the back row), so people come and go out of
## sight: nobody appears or vanishes in view
const OFFSTAGE_R := 27.0
const SCREEN_R := 24.34
const SCREEN_TOP := 10.5
const OPENING_TOP := 3.6          # the screen's ground openings at the E and W gates (|z| < 3.18), panels above them


## a gate's off-stage point: on the plaza behind solid screen, 7 m to one side of the gate's opening (E: -z, W: +z, clear
## of the light poles), where the fighters who come in by that gate start and those who leave by it end; the crowd's is
## north of either gate, for the sledges come and go south of it
static func offstage(g: String, of_crowd: bool = false) -> Vector3:
	return Vector3(OFFSTAGE_R if g == "E" else -OFFSTAGE_R, 0, -9.0 if g == "E" or of_crowd else 9.0)


## can an eye see a point outside the screen? The line crosses the screen's circle under its top and through a panel
## (not an opening's gap below OPENING_TOP)
static func seen_outside(eye: Vector3, p: Vector3) -> bool:
	var e2 := Vector2(eye.x, eye.z)
	var d2 := Vector2(p.x, p.z) - e2
	var A := d2.dot(d2)
	var B := 2.0 * e2.dot(d2)
	var C := e2.dot(e2) - SCREEN_R * SCREEN_R
	var disc := B * B - 4.0 * A * C
	if disc < 0.0 or A < 1e-6:
		return true
	var s := (-B + sqrt(disc)) / (2.0 * A)
	if s < 0.0 or s > 1.0:
		return true
	var y := lerpf(eye.y, p.y, s)
	var x := e2 + d2 * s
	if y > SCREEN_TOP:
		return true
	var in_opening := absf(x.y) < 3.18 or (x.y > 0.0 and absf(x.x) < 6.4)
	return in_opening and y < OPENING_TOP

var show_seed := 5610                  # the kit's own seed for the arena
var pace := 1.0
var pool_max := 240               # the most spectators seated (KratorSimCrowd's figures; the frame's budget)
var places: Array = []            # every place in the stands: {id, quad, row, pos, yaw, deck, seat, mode, see, aisle_d}
var seated: Array = []            # the places the crowd takes, best view first: indices into places
var stair_list: Array = []        # every step: {quad, pos (centre of its top), size, yaw}
var aisle_angle: Array = []       # per quadrant
var rows: Array = []              # the rows as built (make_rows)
var box_places: Array = []        # the box's chairs: {id, pos, deck, yaw, see, box}
var box_stair: Array = []         # the box's stair, its top step first: {i, pos (centre of its top), size}

var phase := "fill"
var t := 0.0                      # seconds into the phase
var clock := 0.0                  # seconds since the show began
var session := 0
var bout_i := 0                   # the bout in this session (0..BOUTS_PER_SESSION-1)
var n_bouts := 0                  # bouts begun since the show began
var card: Dictionary = {}
var next_card: Dictionary = {}    # the bout to come, once its set is in or on its way
var called: Dictionary = {}       # the card somebody has called for that bout (`call_card`); empty, it goes by lot
var winner := ""
var fight_len := 0.0              # the self-resolving bout's length (no engine)
var arousal := 0.0
var events: Array = []            # [{t, kind, ...}] since the host last took them
var history: Array = []               # every phase change: {clock, phase, session, bout, card}
var stage_now: Array = []         # the pieces of the set on the floor or coming/going: {id, kind, gate, spot, yaw, state, t0}
var external_fights := false      # a fight engine decides the bout (bout_over is called); else Voth's roll
var leaving := false              # one of the bout's fighters is still walking out, where the house can see him (its host says so)
var lying := Callable()           # its host's: those a bout has left lying, asked for when the floor is to be struck ...
var fallen: Array = []            # ... each {pos (his middle), yaw, half (his length), wide (half his breadth)}, and how he is fetched (`_fetch`)
var busy := 0.0                   # the clock when the last of those who set or strike the floor will be off it
var edge := PackedFloat32Array()  # how far from the middle the sand is open to this bout, by direction (`edge_of` its set)


func _init(p_seed: int = 5610, p_pace: float = 1.0) -> void:
	show_seed = p_seed
	pace = p_pace
	_build_places()
	_build_stairs()
	build_walk()
	card = pick_card(0)
	next_card = card
	_log()
	_set_stage(card, 0.0)


# ---------------------------------------------------------------------------- hashing (no draw order)

static func h01(a: int, b: int, c: int = 0) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ 0x68E31DA4
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


## the card of the n-th bout since the show began (weighted by w, hashed off the seed and n)
func pick_card(n: int) -> Dictionary:
	var wsum := 0.0
	for c: Dictionary in CARDS:
		wsum += float(c["w"])
	var r := h01(show_seed, n, 17) * wsum
	var acc := 0.0
	for c2: Dictionary in CARDS:
		acc += float(c2["w"])
		if r < acc:
			return c2
	return CARDS[0]


## a card of one's own: who comes in by the W gate and who by the E, on the set that such a match has in CARDS
static func own_card(a: Array, b: Array) -> Dictionary:
	var beasts := (a + b).any(func(k: String) -> bool: return (KINDS[k] as Dictionary).has("fauna"))
	var stage := ("posts" if (a + b).has("unarmed") else "hunt") if beasts else ("barricades" if a.size() + b.size() > 2 else "clear")
	return {"key": "own", "w": 0, "note": "a match of one's own", "a": a, "b": b, "stage": stage}


## the card of the bout to come: what it is to be by lot or by call, or, its set once in or on its way, what it is
func coming() -> Dictionary:
	if not next_card.is_empty():
		return next_card
	return pick_card(n_bouts) if called.is_empty() else called


## the bout to come is to be `c`, or by lot again ({}). It has its own set as long as none is on its way in; after that its fighters meet
## in the one that is there. Nothing starts sooner or later for it
func call_card(c: Dictionary) -> void:
	called = c
	if next_card.is_empty():
		return
	var there: String = next_card["stage"]
	next_card = {}
	next_card = coming().merged({"stage": there}, true)
	if phase == "fill":
		card = next_card


## how long the phase that is on has still to go, seconds (a bout is over sooner if somebody wins it): a change of the floor, and the
## filling and emptying of the house, not before the last of the hands is off it
func left() -> float:
	var whole: float = {"fill": FILL_S, "enter": ENTER_S, "fight": FIGHT_MAX_S, "after": AFTER_S, "change": CHANGE_S, "empty": EMPTY_S, "interval": INTERVAL_S}[phase]
	var most := whole * pace - t
	if phase == "change" and next_card.is_empty():
		most = maxf(most, maxf(CHANGE_S * pace * 0.5 - t, busy - clock) + _span_in())
	elif phase in ["fill", "change", "empty"]:
		most = maxf(most, busy - clock)
	return maxf(0.0, most)


## how long the set of the bout to come will take to bring in, the sand by then swept of the fallen
var _span := []                   # [the set, the bout, how long]
func _span_in() -> float:
	var of := [String(coming()["stage"]), n_bouts]
	if _span.slice(0, 2) != of:
		var down := fallen
		fallen = []
		_span = of + [set_span(stage_spots(of[0], n_bouts))]
		fallen = down
	return _span[2]


static func side_str(list: Array) -> float:
	var s := 0.0
	for k: String in list:
		s += float(STR.get(k, 1.0))
	return s


## the odds that side a of a card wins it: sa^1.6 / (sa^1.6 + sb^1.6)
static func odds(c: Dictionary) -> float:
	var wa := pow(side_str(c["a"]), 1.6)
	var wb := pow(side_str(c["b"]), 1.6)
	return wa / (wa + wb)


## Voth's roll
static func roll_winner(c: Dictionary, u: float) -> String:
	return "a" if u < odds(c) else "b"


# ---------------------------------------------------------------------------- the stands

static func _xz(r: float, a: float) -> Vector2:
	return Vector2(cos(a) * r, sin(a) * r)


## yaw that turns a figure's +z front toward the pit centre from (x, z)
static func face_centre(p: Vector3) -> float:
	return atan2(-p.x, -p.z)


## does the line from a seated eye (at radius re, height e, or EYE_TALL higher) to a fighter's chest in the floor's
## middle pass through the cage's hoop?
static func hoop_cuts(re: float, e: float) -> bool:
	for de: float in [0.0, EYE_TALL]:
		var ee := e + de
		for hr: float in HOOP_R:
			var y := ee + (1.2 - ee) * (re - hr) / re
			if y >= float(HOOP_Y[0]) - 0.03 and y <= float(HOOP_Y[1]) + 0.03:
				return true
	return false


## the rows: [tier, k, r0 (front), w (depth), deck top, mode ("bench", or "walk" for the cross-aisle)], each as high as
## its sight lines need (see PODIUM_R): over the cage's bottom ring to the near edge, C_VALUE over the eyes in front, and
## clear of its hoop
static func make_rows() -> Array:
	var out: Array = []
	var prev_r := 0.0
	var prev_e := 0.0
	var rf := PODIUM_R
	for k in range(N_ROWS):
		if k == LOW_ROWS:
			rf += WALK_W
		var re := rf + SEAT_IN
		var e := SIGHT_Y + (WALL_TOP + WALL_MARGIN - SIGHT_Y) * (re - FIGHT_R) / (WALL_IN - FIGHT_R)
		if k > 0:
			e = maxf(e, SIGHT_Y + (prev_e + C_VALUE - SIGHT_Y) * (re - FIGHT_R) / (prev_r - FIGHT_R))
		while hoop_cuts(re, e):
			e += 0.01
		var top := ceilf((e - (BENCH_H - SEAT_UP) - EYE_SEATED) * 100.0) / 100.0
		e = top + BENCH_H - SEAT_UP + EYE_SEATED
		if k == LOW_ROWS:
			# the cross-aisle: three steps up from the row below, the rest of the climb at its back
			var below: float = out[out.size() - 1][4]
			out.append([0, -1, rf - WALK_W, WALK_W, minf(below + 0.66, top - 0.22), "walk"])
		out.append([1 if k < LOW_ROWS else 2, k, rf, ROW_D, top, "bench"])
		prev_r = re
		prev_e = e
		rf += ROW_D
	return out


## the box's deck: a seated eye at its chairs (one row of six at the front, BOX_R0 + BOX_SEAT_IN) sees the floor (y 0) at
## the circle's near edge over the cage's ring, and over the box's own parapet (BOX_RAIL high at BOX_R0)
const BOX_SEAT_IN := 0.75
const BOX_RAIL := 0.6
const BOX_PITCH := 1.2


static func box_deck() -> float:
	var re := BOX_R0 + BOX_SEAT_IN
	var e := (WALL_TOP + WALL_MARGIN) * (re - FIGHT_R) / (WALL_IN - FIGHT_R)
	var d := ceilf((e - (BENCH_H - SEAT_UP) - EYE_SEATED) * 10.0) / 10.0
	# raise it until the line to the near edge also clears the parapet
	# and until every chair (the end ones too, whose lines cross the ring and the parapet aslant) sees every sample
	while d < 8.0:
		var ok_all := true
		for i in range(BOX_CHAIRS):
			var x := (float(i) - float(BOX_CHAIRS - 1) * 0.5) * BOX_PITCH
			var eye := Vector3(x, d + BENCH_H - SEAT_UP + EYE_SEATED, -re)
			if sight(eye, 0.0) < 1.0 or box_parapet_sight(eye, d) < 1.0:
				ok_all = false
				break
		if ok_all:
			break
		d += 0.1
	return d


## the share of the circle's samples (the floor itself, y 0) a box eye sees over the box's parapet (the plane z = -BOX_R0)
static func box_parapet_sight(eye: Vector3, deck: float) -> float:
	var seen := 0
	for k in range(25):
		var p := _sample(k)
		var s := (-BOX_R0 - eye.z) / (p.y - eye.z)
		var y := lerpf(eye.y, 0.0, s)
		if s <= 0.0 or s >= 1.0 or y >= deck + BOX_RAIL:
			seen += 1
	return float(seen) / 25.0


## the box's chairs (one row of six at its front), feet positions and yaw
func _build_box() -> void:
	box_places.clear()
	var dy := box_deck()
	for i in range(BOX_CHAIRS):
		var x := (float(i) - float(BOX_CHAIRS - 1) * 0.5) * BOX_PITCH
		var r := BOX_R0 + BOX_SEAT_IN
		var y := dy
		var pos := Vector3(x, y + BENCH_H - SEAT_UP, -r)
		var bp := {"id": "box.%d" % i, "pos": pos, "deck": y, "yaw": face_centre(pos), "box": true}
		var eye := pos + Vector3(0, EYE_SEATED, 0)
		bp["see"] = minf(sight(eye, 0.0), box_parapet_sight(eye, y))
		box_places.append(bp)
	# its stair: straight down from the deck's back edge, outward (-z), to the outer lane behind the stands
	box_stair.clear()
	var n := int(ceil(dy / STAIR_RISE - 0.15))
	var rise := dy / float(n)
	var zb := -(BOX_R0 + BOX_D)
	for k in range(n - 1):
		box_stair.append({"i": k, "pos": Vector3(0, dy - float(k + 1) * rise, zb - (float(k) + 0.5) * STAIR_GOING), "size": Vector3(1.2, 0, STAIR_GOING),
			"rise": rise, "going": STAIR_GOING})


## the outer lane: behind the back row, inside the rear screen
const LANE_R := 23.8


func _build_places() -> void:
	places.clear()
	aisle_angle.clear()
	rows = make_rows()
	for qi in range(QUADS.size()):
		var a0: float = QUADS[qi][0]
		var a1: float = QUADS[qi][1]
		aisle_angle.append((a0 + a1) * 0.5)
	for qi in range(QUADS.size()):
		var a0: float = QUADS[qi][0]
		var a1: float = QUADS[qi][1]
		var am: float = aisle_angle[qi]
		for ri in range(rows.size()):
			var row: Array = rows[ri]
			if String(row[5]) == "walk":
				continue
			var r0: float = row[2]
			var top: float = row[4]
			var rr := r0 + SEAT_IN
			var sp := BENCH_SP / rr
			var n := int(floor((a1 - a0 - 0.02) / sp))
			var off := ((a1 - a0) - float(n - 1) * sp) * 0.5
			for i in range(n):
				var a := a0 + off + float(i) * sp
				var d_aisle := absf(a - am) * rr
				if d_aisle < AISLE_HALF:
					continue                   # the aisle's strip is kept clear
				var p2 := _xz(rr, a)
				var pos := Vector3(p2.x, top + BENCH_H - SEAT_UP, p2.y)
				var pl := {"id": "q%d.r%d.%d" % [qi, ri, places.size()], "quad": qi, "row": ri, "tier": row[0], "pos": pos,
					"yaw": face_centre(pos), "deck": top, "mode": "bench", "r": rr, "a": a, "aisle_d": d_aisle}
				pl["see"] = sight(pos + Vector3(0, EYE_SEATED, 0))
				places.append(pl)
	_build_box()
	set_pool(pool_max)


## the crowd takes the best views first (by tenths of the circle seen); within a view, the front row first
func _sort_places(order: Array) -> void:
	order.sort_custom(func(x: int, y: int) -> bool:
		var px: Dictionary = places[x]
		var py: Dictionary = places[y]
		var sx := int(round(float(px["see"]) * 10.0))
		var sy := int(round(float(py["see"]) * 10.0))
		if sx != sy:
			return sx > sy
		return int(px["row"]) < int(py["row"]) if int(px["row"]) != int(py["row"]) else x < y)


## the pool cut to n (the frame's budget): the best n places
func set_pool(n: int) -> void:
	pool_max = n
	var order: Array = []
	for i in range(places.size()):
		if float(places[i]["see"]) >= SEE_MIN:
			order.append(i)
	_sort_places(order)
	seated = order.slice(0, mini(order.size(), pool_max))


## the share of the circle's samples where a fighter is seen: the knee (SIGHT_Y) or the chest (1.2 m) clear of the cage's
## opaque iron; the hoop, a 16 cm band, can hide a knee from the upper tier while the body above it shows
static func sight_body(eye: Vector3) -> float:
	var n := 0
	var seen := 0
	for k2 in range(25):
		n += 1
		if _clear_line(eye, _sample(k2), SIGHT_Y) or _clear_line(eye, _sample(k2), 1.2):
			seen += 1
	return float(seen) / float(n)


static func _sample(k: int) -> Vector2:
	if k == 0:
		return Vector2.ZERO
	var ring: float = [0.33, 0.66, 1.0][(k - 1) / 8]
	return _xz(FIGHT_R * ring, TAU * float((k - 1) % 8) / 8.0 + 0.2)


## does an eye see a target (`ty` up at a sample point)? The line, entering the cage (r WALL_IN), must pass over the bottom ring
## (WALL_TOP), under the top ring (RING2_LO) and clear of the hoop round the ribs (HOOP_Y); the chain-link between them is seen through.
## (The bottom ring counts as if it ran on over the E and W gates, too, where it is cut)
static func _clear_line(eye: Vector3, p: Vector2, ty: float) -> bool:
	var e2 := Vector2(eye.x, eye.z)
	var d := p - e2
	var A := d.dot(d)
	var B := 2.0 * e2.dot(d)
	var C := e2.dot(e2) - WALL_IN * WALL_IN
	var disc := B * B - 4.0 * A * C
	if disc < 0.0 or A < 1e-6:
		return true
	var s := (-B - sqrt(disc)) / (2.0 * A)
	if s < 0.0 or s > 1.0:
		return true
	var y := lerpf(eye.y, ty, s)
	if y < WALL_TOP or (y > RING2_LO and y < RING2_LO + 0.6):
		return false
	var C2 := e2.dot(e2) - 11.45 * 11.45
	var disc2 := B * B - 4.0 * A * C2
	if disc2 >= 0.0:
		var s2 := (-B - sqrt(disc2)) / (2.0 * A)
		var y2 := lerpf(eye.y, ty, s2)
		if s2 >= 0.0 and s2 <= 1.0 and y2 >= float(HOOP_Y[0]) and y2 <= float(HOOP_Y[1]):
			return false
	return true


## the share of the fighting circle an eye sees: the centre and three rings of eight samples (a fighter's knees, `ty` up)
static func sight(eye: Vector3, ty: float = SIGHT_Y) -> float:
	return range(25).filter(func(k: int) -> bool: return _clear_line(eye, _sample(k), ty)).size() / 25.0


## the stairs. To the first row, a flight up the podium's face in the ring corridor (tangential, climbing toward the
## aisle from its quadrant's door side, a landing at the top in front of the aisle); up the rows, at each quadrant's
## middle angle, a short flight at the front of each row from the row below. Each step a block from the level below
func _build_stairs() -> void:
	stair_list.clear()
	for qi in range(QUADS.size()):
		var am: float = aisle_angle[qi]
		var top0: float = rows[0][4]
		var n0 := int(ceil(top0 / STAIR_RISE - 0.15))
		var h0 := top0 / float(n0)
		var r_st := PODIUM_R - 0.5
		var sg := podium_dir(qi)
		for k in range(n0):
			var land := k == n0 - 1
			var arc := (0.0 if land else (float(n0 - 1 - k) - 0.5) * STAIR_GOING + 0.45)
			var a := am - sg * arc / r_st
			var c := _xz(r_st, a)
			var h := h0 * float(k + 1)
			stair_list.append({"quad": qi, "row": -1, "pos": Vector3(c.x, h, c.y), "base": 0.0,
				"size": Vector3(0.9, h, 0.9 if land else STAIR_GOING), "rise": h0, "going": STAIR_GOING, "yaw": -a})
		var below := top0
		for ri in range(1, rows.size()):
			var row: Array = rows[ri]
			var r0: float = row[2]
			var top: float = row[4]
			var rise := top - below
			var n := maxi(2, int(ceil(rise / STAIR_RISE - 0.15)))
			var step_h := rise / float(n)
			var going := minf(STAIR_GOING, (float(rows[ri - 1][3]) - 0.25) / float(n - 1))
			# the top step is the row's own deck: the n-1 below it stand on the back of the row below, against this row's riser
			for k in range(n - 1):
				var r_mid := r0 - (float(n - 1 - k) - 0.5) * going
				var h := below + step_h * float(k + 1)
				var c2 := _xz(r_mid, am)
				stair_list.append({"quad": qi, "row": ri, "pos": Vector3(c2.x, h, c2.y), "base": below, "size": Vector3(1.0, h - below, going),
					"rise": step_h, "going": going, "yaw": atan2(cos(am), sin(am))})
			below = top


## which way round the podium flight of quadrant qi climbs: +1 toward larger angles (its foot on the door's side)
func podium_dir(qi: int) -> float:
	return signf(wrapf(float(aisle_angle[qi]) - float(QUAD_DOOR[qi]), -PI, PI))


## THE WALK GRAPH (krator/sim/town/ktown_walk.gd, RECONCILE step 5's shared move module): everyone who moves in the arena
## routes on it, crowd, box guests, stage hands, fighters and attendants. Nodes at their real heights: the plaza's
## off-stage points and the gates' openings, the E and W corridors, the S tunnel, the ring corridor round the pit wall
## (RING_R), each quadrant's podium flight (a node a tread, "stair"), its aisle up the rows ("stair") and every row's
## walking line in front of its benches, the cross-aisles, the outer lane behind the stands (LANE_R), the box's stair
## ("stair") and its deck; and each gate's mouth on the sand. A walk is a route between two nodes, then the last straight
## step to a seat or a spot on the sand.
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
var walk = null
var walk_key := {}                 # name -> node id: "off:E" (the fighters'), "in:E" (the crowd's), "mouth:W", "tunnel", "box:chair:<i>"
var row_nodes := {}                # "q.ri" -> [ids along the row's walking line, from a0 to a1]


func _wk(p: Vector3, t: String, key: String = "") -> int:
	var i: int = walk.add(p, t, key)
	if key != "":
		walk_key[key] = i
	return i


## a chain of nodes along pts (each stretch cut every `step` m), linked in order as `kind`; returns the ids
func _wk_line(pts: Array, step: float, t: String, kind: String = "walk") -> Array:
	var ids: Array = []
	for i in range(pts.size() - 1):
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var n := maxi(1, int(ceil(a.distance_to(b) / step)))
		for k in range(n):
			ids.append(_wk(a.lerp(b, float(k) / float(n)), t))
	ids.append(_wk(pts[pts.size() - 1], t))
	for i in range(ids.size() - 1):
		walk.link(int(ids[i]), int(ids[i + 1]), kind)
	return ids


## the ring corridor's node nearest an angle (its nodes every RING_STEP rad from 0)
const RING_N := 80
const CROWD_Z := -2.2             # the crowd's line down the E and W corridors, on their north side
var ring_ids: Array = []


func _ring_at(a: float) -> int:
	return int(ring_ids[int(round(wrapf(a, 0.0, TAU) / TAU * float(RING_N))) % RING_N])


func build_walk() -> void:
	walk = KTownWalk.new(4.0, false)
	walk_key.clear()
	row_nodes.clear()
	ring_ids.clear()
	# the ring corridor: shut off at E and W by the walls of the gates' corridors
	for k in range(RING_N):
		var a := TAU * float(k) / float(RING_N)
		var p := _xz(RING_R, a)
		if Vector2(absf(p.x), p.y).distance_to(ARCH) < 0.8:
			p = _xz(RING_BY_ARCH, a)
		ring_ids.append(_wk(Vector3(p.x, 0, p.y), "ring"))
	for k in range(RING_N):
		var k1 := int(ring_ids[k])
		var k2 := int(ring_ids[(k + 1) % RING_N])
		if (absf(walk.pos[k1].z) < CORRIDOR_HALF) == (absf(walk.pos[k2].z) < CORRIDOR_HALF):
			walk.link(k1, k2, "walk")
	# the E and W gates: off stage round to the opening, in by the corridor to the ring; the mouth on the sand
	for g: String in ["E", "W"]:
		var sx := 1.0 if g == "E" else -1.0
		# the crowd keeps to the north from off stage on, goes by the portcullis between its pier and the corridor's wall, and out by the
		# doorway in that wall, into the ring corridor at the foot of the podium's stairs
		var yard := Vector3(sx * 22.6, 0, CROWD_Z)
		var round_by := [Vector3(-27.4, 0, -4.0)] if g == "W" else []
		var l2 := _wk_line([offstage(g, true)] + round_by + [Vector3(sx * 25.4, 0, CROWD_Z), yard], 1.5, "corridor")
		walk_key["in:" + g] = l2[0]
		walk_key["yard:" + g] = l2[l2.size() - 1]
		var by := (PIER_OUT + CORRIDOR_HALF) * 0.5
		var dx: float = sx * (DOORWAY[0] + DOORWAY[1]) * 0.5
		var out := Vector3(dx, 0, -CORRIDOR_HALF - 0.46)
		var l3 := _wk_line([yard, Vector3(sx * 16.0, 0, -by), Vector3(dx, 0, -by), out], 1.2, "corridor")
		walk.link(int(l2[l2.size() - 1]), int(l3[0]), "walk")
		walk_key["door:" + g] = l3[l3.size() - 1]
		walk.link(int(l3[l3.size() - 1]), _ring_at(atan2(out.z, dx) - sx * TAU / float(RING_N)), "walk")
		# the fighters' way runs down the middle and through the gate ("gate"), as the sledges', the hands' and the attendants' does
		var l1 := _wk_line([offstage(g), gate_pos(g, 25.6), gate_pos(g, 22.0)], 1.5, "corridor")
		walk_key["off:" + g] = l1[0]
		var gl := _wk_line([gate_pos(g, 22.0), gate_pos(g, 14.8), gate_pos(g, GATE_R)], 1.2, "gate", "gate")
		walk.link(int(l1[l1.size() - 1]), int(gl[0]), "gate")
		walk_key["mouth:" + g] = gl[gl.size() - 1]
		# the outer lane, from the corridor's yard (past the flanks' ends) round behind the stands on the north side
		var a_s := atan2(-3.8, sx * 23.6)
		var a_e := 1.5 * PI
		var lane: Array = []
		var n_l := 14
		for k in range(n_l + 1):
			var a := lerp_angle(a_s, a_e, float(k) / float(n_l))
			var p2 := _xz(LANE_R, a)
			lane.append(Vector3(p2.x, 0, p2.y))
		var lid := _wk_line([yard] + lane, 1.5, "lane")
		walk.link(int(walk_key["yard:" + g]), int(lid[0]), "walk")
		walk_key["lane:" + g] = lid[lid.size() - 1]
	# both lanes meet behind the box
	walk.link(int(walk_key["lane:E"]), int(walk_key["lane:W"]), "walk")
	# the S tunnel: from the plaza beside the ticket queue, in through the tunnel to the ring
	var tun := _wk_line([Vector3(0, 0, 27.0), Vector3(0, 0, 13.0)], 1.5, "tunnel")
	for sx2: float in [1.0, -1.0]:
		var tl := _wk_line([Vector3(16.0 * sx2, 0, 30.0), Vector3(1.0 * sx2, 0, 27.6)], 1.5, "plaza")
		walk.link(int(tl[tl.size() - 1]), int(tun[0]), "walk")
		walk_key["off:S%s" % ("+" if sx2 > 0.0 else "-")] = tl[0]
	walk.link(int(tun[tun.size() - 1]), _ring_at(PI / 2), "walk")
	# each quadrant: the podium flight from the ring corridor, the aisle up the rows, each row's walking line
	var top0: float = rows[0][4]
	var n0 := int(ceil(top0 / STAIR_RISE - 0.15))
	var r_st := PODIUM_R - 0.5
	for qi in range(QUADS.size()):
		var a0: float = QUADS[qi][0]
		var a1: float = QUADS[qi][1]
		var am: float = aisle_angle[qi]
		var sg := podium_dir(qi)
		var flight: Array = []
		for k in range(n0 + 1):
			var arc := 0.0 if k == n0 else (float(n0 - 1 - k) + 0.5) * STAIR_GOING + 0.45
			if k == 0:
				arc = (float(n0 - 1) + 0.3) * STAIR_GOING + 0.45
			var p3 := _xz(r_st, am - sg * arc / r_st)
			flight.append(_wk(Vector3(p3.x, top0 * float(k) / float(n0), p3.y), "stair"))
		for k in range(flight.size() - 1):
			walk.link(int(flight[k]), int(flight[k + 1]), "stair")
		# to its foot from the doorway beside it, or from the ring corridor a step short of it, round the first post of its handrail
		var foot_a := am - sg * ((float(n0 - 1) + 0.3) * STAIR_GOING + 0.45) / r_st
		var door := "" if is_equal_approx(QUAD_DOOR[qi], PI / 2) else ("door:E" if is_equal_approx(QUAD_DOOR[qi], 0.0) else "door:W")
		walk.link(int(flight[0]), _ring_at(foot_a - sg * 0.06) if door == "" else int(walk_key[door]), "walk")
		var prev_aisle := int(flight[flight.size() - 1])
		for ri in range(rows.size()):
			var row: Array = rows[ri]
			var rw := float(row[2]) + (0.235 if ri == 0 else 0.2)         # (the first: midway from the podium's rail to the bench)
			var top: float = row[4]
			var pa := _xz(rw, am)
			var aisle := _wk(Vector3(pa.x, top, pa.y), "aisle")
			# up the aisle's flight to this row, a node a tread (the plan's own steps)
			for s0: Dictionary in stair_list:
				if int(s0["quad"]) == qi and int(s0["row"]) == ri:
					var tn := _wk(s0["pos"], "stair")
					walk.link(prev_aisle, tn, "stair")
					prev_aisle = tn
			walk.link(prev_aisle, aisle, "walk" if ri == 0 else "stair")
			prev_aisle = aisle
			# the row's walking line, both ways from the aisle
			var ids: Array = []
			var n_r := maxi(2, int(ceil((a1 - a0) * rw / 0.7)))
			var k_aisle := int(round((am - a0) / (a1 - a0) * float(n_r)))
			for k in range(n_r + 1):
				if k == k_aisle:
					ids.append(aisle)
					continue
				var pr := _xz(rw, lerpf(a0, a1, float(k) / float(n_r)))
				ids.append(_wk(Vector3(pr.x, top, pr.y), "row:%d.%d" % [qi, ri]))
			for k in range(ids.size() - 1):
				walk.link(int(ids[k]), int(ids[k + 1]), "walk")
			row_nodes["%d.%d" % [qi, ri]] = ids
	# the box: its stair up from the lanes' meeting, its deck, a node behind each chair
	var dy := box_deck()
	var zb := -(BOX_R0 + BOX_D)
	var foot := zb - float(box_stair.size()) * STAIR_GOING
	var st: Array = [_wk(Vector3(0, 0, foot), "stair")]
	walk.link(int(walk_key["lane:E"]), int(st[0]), "walk")
	walk.link(int(walk_key["lane:W"]), int(st[0]), "walk")
	for k in range(box_stair.size() - 1, -1, -1):
		var s: Dictionary = box_stair[k]
		st.append(_wk(s["pos"], "stair"))
	st.append(_wk(Vector3(0, dy, zb + 0.3), "box", "box:deck"))
	for k in range(st.size() - 1):
		walk.link(int(st[k]), int(st[k + 1]), "stair")
	for i in range(box_places.size()):
		var bp: Dictionary = box_places[i]
		var p4: Vector3 = bp["pos"]
		var c := _wk(Vector3(p4.x, float(bp["deck"]), p4.z - 0.55), "box", "box:chair:%d" % i)
		walk.link(int(walk_key["box:deck"]), c, "stair" if float(bp["deck"]) > dy + 0.01 else "walk")


## a route between two nodes as points
func route_pts(a: int, b: int) -> Array:
	var out: Array = []
	for p: Vector3 in walk.ids_pts(walk.route_ids(a, b)):
		out.append(p)
	return out


## the road from off stage to a gate's mouth on the sand (the graph's route)
func gate_road(g: String) -> Array:
	return route_pts(int(walk_key["off:" + g]), int(walk_key["mouth:" + g]))


## the walk from off stage to a place: the route to the node of its row nearest it, then the step to the seat
func path_to(pl: Dictionary) -> Array:
	var qi: int = pl["quad"]
	var door: float = QUAD_DOOR[qi]
	var start := "in:E" if is_equal_approx(door, 0.0) else ("in:W" if is_equal_approx(door, PI) else ("off:S+" if qi == 0 else "off:S-"))
	var ids: Array = row_nodes["%d.%d" % [qi, int(pl["row"])]]
	var a0: float = QUADS[qi][0]
	var a1: float = QUADS[qi][1]
	var k := int(round((float(pl["a"]) - a0) / (a1 - a0) * float(ids.size() - 1)))
	var rid: PackedInt32Array = walk.route_ids(int(walk_key[start]), int(ids[clampi(k, 0, ids.size() - 1)]), ["walk", "stair"])
	pl["_ids"] = rid
	var pts: Array = []
	for q: Vector3 in walk.ids_pts(rid):
		pts.append(q)
	var ps: Vector3 = pl["pos"]
	pts.append(Vector3(ps.x, float(pl["deck"]), ps.z))
	return pts


## a box guest's walk: in by the W gate, round the outer lane, up the box's stair, to the chair
func box_path(bp: Dictionary) -> Array:
	var i := box_places.find(bp)
	var rid: PackedInt32Array = walk.route_ids(int(walk_key["in:W"]), int(walk_key["box:chair:%d" % i]), ["walk", "stair"])
	bp["_ids"] = rid
	var pts: Array = []
	for q: Vector3 in walk.ids_pts(rid):
		pts.append(q)
	var ps: Vector3 = bp["pos"]
	pts.append(Vector3(ps.x, float(bp["deck"]), ps.z))
	return pts


static func path_len(pts: Array) -> float:
	var L := 0.0
	for i in range(1, pts.size()):
		L += (pts[i] as Vector3).distance_to(pts[i - 1])
	return L


## where a walker is `d` metres along pts, and its heading: [pos, yaw]
static func along(pts: Array, d: float) -> Array:
	var rem := maxf(d, 0.0)
	for i in range(1, pts.size()):
		var a: Vector3 = pts[i - 1]
		var b: Vector3 = pts[i]
		var L := a.distance_to(b)
		if rem <= L or i == pts.size() - 1:
			var f := clampf(rem / maxf(L, 1e-4), 0.0, 1.0)
			var dir := b - a
			return [a.lerp(b, f), atan2(dir.x, dir.z) if Vector2(dir.x, dir.z).length() > 0.01 else 0.0]
		rem -= L
	return [pts[pts.size() - 1], 0.0]


# ---------------------------------------------------------------------------- the stage

## the spots of a set's pieces, laid along the stage ring (r STAGE_MID) in the three free arcs between the gates' lanes
## (LANE rad each side of E, S and W: the gates' approaches stay open; the box's side, N, is not a gate). Each piece lies
## along the ring (its long side tangential, give or take JITTER), so its radial half-depth is its deep half plus what the
## turn swings its length out by; its radius is hashed inside the band that keeps it clear of the fighting circle and the
## wall. The pieces take the arcs in order, each its own length along the ring and an even share of what is left as gaps;
## one that does not fit is left out (`dropped`)
const STAGE_MID := 8.4
const WALL_CLEAR := 10.4          # no piece past this (the wall's inner face at 10.9)
const LANE := 0.5
const JITTER := 0.22
var dropped := 0


func stage_spots(stage: String, n_card: int) -> Array:
	var ids: Array = STAGES.get(stage, [])
	var out: Array = []
	if ids.is_empty():
		return out
	var arcs := [[LANE, PI / 2 - LANE], [PI / 2 + LANE, PI - LANE], [PI + LANE, TAU - LANE]]
	# the longest pieces first, each into the arc with the most room left; then each arc's pieces laid in their own order
	# with even gaps
	var order: Array = range(ids.size())
	order.sort_custom(func(x: int, y: int) -> bool: return float(PIECES[ids[x]][2]) > float(PIECES[ids[y]][2]) if not is_equal_approx(float(PIECES[ids[x]][2]), float(PIECES[ids[y]][2])) else x < y)
	var room: Array = []
	var in_arc: Array = []
	for a3: Array in arcs:
		room.append((float(a3[1]) - float(a3[0])) * STAGE_MID)
		in_arc.append([])
	for i2: int in order:
		var plen2 := float(PIECES[ids[i2]][2]) * 2.0
		var best := -1
		for k in range(arcs.size()):
			if float(room[k]) >= plen2 + 0.4 and (best < 0 or float(room[k]) > float(room[best])):
				best = k
		if best < 0:
			dropped += 1
			continue
		room[best] = float(room[best]) - plen2 - 0.4
		(in_arc[best] as Array).append(i2)
	var place_a := {}
	for k2 in range(arcs.size()):
		var lst: Array = in_arc[k2]
		lst.sort()
		var tot := 0.0
		for i4: int in lst:
			tot += float(PIECES[ids[i4]][2]) * 2.0
		var arc_len := (float(arcs[k2][1]) - float(arcs[k2][0])) * STAGE_MID
		var gap2 := (arc_len - tot) / float(lst.size() + 1)
		var cur := float(arcs[k2][0]) * STAGE_MID + gap2
		for i5: int in lst:
			var pl5 := float(PIECES[ids[i5]][2]) * 2.0
			place_a[i5] = (cur + pl5 * 0.5) / STAGE_MID
			cur += pl5 + gap2
	for i in range(ids.size()):
		if not place_a.has(i):
			continue
		var pc: Array = PIECES[ids[i]]
		var a: float = place_a[i]
		var turn := (h01(show_seed, n_card, 60 + i) * 2.0 - 1.0) * JITTER
		var rh := float(pc[3]) + float(pc[2]) * absf(sin(turn))
		var r_lo := FIGHT_R + 0.3 + rh
		var r_hi := WALL_CLEAR - rh
		var r := lerpf(r_lo, r_hi, h01(show_seed, n_card, 30 + i)) if r_hi > r_lo else (r_lo + r_hi) * 0.5
		var p := _xz(r, a)
		# its +x (the long side) along the ring: Basis(UP, yaw) takes +x to (cos yaw, 0, -sin yaw), the tangent at a is
		# (-sin a, 0, cos a), so yaw = -a - PI/2
		var yaw := -a - PI / 2 + turn
		var gate := "E" if cos(a) >= 0.0 else "W"
		out.append({"id": "%s.%d.%d" % [ids[i], n_card, i], "kind": ids[i], "spot": Vector3(p.x, 0, p.y), "yaw": yaw, "gate": gate,
			"half": rh, "len_half": float(pc[2])})
	return out


## what holds a bout in: how far from the middle the sand is open in each of EDGE_N directions (radians, x to z), to the pit wall or to the
## near side of the set piece that stands before it. Beside a piece the edge runs out to the wall at 45 degrees and does not turn in behind
## it, so that there is a straight way back to the middle from everywhere, and a body kept in by it slides along and is never caught
const EDGE_N := 360
const BODY_HALF := 0.35           # half a man's breadth: what he keeps between himself and the wall
const GATE_HALF := 1.8            # half a gate's way through the wall
const SQUEEZE := 1.4              # ... and as much of it as a body fills at the most, going through: what is wider yet folds its wings


static func edge_of(pieces: Array) -> PackedFloat32Array:
	var bare := PackedFloat32Array()
	bare.resize(EDGE_N)
	for i in range(EDGE_N):
		var way := Vector2.from_angle(TAU * float(i) / float(EDGE_N))
		var r := PIT_R
		for s: Dictionary in pieces:
			r = minf(r, _reach_box(way, s))
		bare[i] = r
	var out := bare.duplicate()
	for i in range(EDGE_N):
		for k in range(-EDGE_N / 4, EDGE_N / 4 + 1):
			var r2 := bare[posmod(i + k, EDGE_N)]
			if r2 < out[i]:
				out[i] = minf(out[i], r2 + maxf(0.0, absf(float(k)) * TAU / float(EDGE_N) * r2 - BODY_HALF))
	return out


## how far one goes from the middle that way before the piece stops him (INF if it does not stand there)
static func _reach_box(way: Vector2, s: Dictionary) -> float:
	var yaw: float = s["yaw"]
	var spot: Vector3 = s["spot"]
	var near := 0.0
	var far := INF
	for ax: Array in [[Vector2(cos(yaw), -sin(yaw)), PIECES[s["kind"]][2]], [Vector2(sin(yaw), cos(yaw)), PIECES[s["kind"]][3]]]:
		var c: float = (ax[0] as Vector2).dot(Vector2(spot.x, spot.z))
		var v: float = (ax[0] as Vector2).dot(way)
		if absf(v) < 1e-6:
			if absf(c) > float(ax[1]):
				return INF
			continue
		near = maxf(near, minf((c - float(ax[1])) / v, (c + float(ax[1])) / v))
		far = minf(far, maxf((c - float(ax[1])) / v, (c + float(ax[1])) / v))
	return near if near <= far else INF


## the place nearest `at`, on the way back to the middle, where a body `half` a breadth wide stands clear of the wall and the set. With the
## gates open there is a way through the wall at the E and the W, and nothing holds one who has gone out by it. `side`: how far it goes to
## either side of itself, if that is less: through a gate a beast walks nose first
func hold(at: Vector3, half: float = BODY_HALF, gates_open: bool = false, side: float = INF) -> Vector3:
	var r := Vector2(at.x, at.z).length()
	if r < 0.01 or (gates_open and (r > GATE_R or (absf(at.x) > FIGHT_R and absf(at.z) < GATE_HALF - minf(minf(half, side), SQUEEZE)))):
		return at
	var most := PIT_R
	if not edge.is_empty():
		var a := fposmod(atan2(at.z, at.x), TAU) / TAU * float(EDGE_N)
		most = lerpf(edge[int(a) % EDGE_N], edge[(int(a) + 1) % EDGE_N], a - floorf(a))
	var k := minf(1.0, (most - half) / r)
	return Vector3(at.x * k, at.y, at.z * k)


# ---------------------------------------------------------------------------- the haul

## A set comes in and goes out through the gates, one sledge at a time: the widest has 3 cm on each side, between the stops. Each gate's
## pieces go in file, on the way in the farthest spot first and on the way out the nearest first, so that none is hauled past one that
## stands; the next starts when there is room for it and its hands behind the one before. Its road runs from the yard round into the
## corridor and straight on through both gates till its tail is clear of the wall, then in a bend and a straight to its spot, where it is
## turned to lie as it will stand. Its two hands go before it as far as the bend; from there they come round behind it, through the
## fighting circle, where no piece stands, and push it out to its place. Then they gather in the pit's middle, out of the way of those
## who come after, and walk home in file when the last sledge of their gate has come to rest. A set is struck the other way round: they
## walk in, wait in the circle, each pair before its piece, and haul it off by its end nearest the gate when their turn comes
const YARD_X := 28.2              # the yard outside the screen, south of each gate, clear of the light pole ...
const YARD_Z := 6.6               # ... and out of the house's sight from here on, down to the ground
const YARD_BEND := 3.4
const WALL_FREE := 10.6           # a sledge with its tail this far in may turn
const BEND := 2.5
const SETTLE := 3.2               # the last stretch, over which it is turned to lie as it will stand
const RUNNERS := 0.25             # a sledge's runners stand out this far at each end of its piece
const HANDS_OFF := 1.6            # the hands' distance from its nose
const PUSH_R := 6.2               # how far out they go at the most to push it in ...
const GATHER_X := 0.8             # ... and where they gather then: their gate's side of the middle, one pair beside the other
const GATHER_SP := 1.6
const HANDS_R := 5.4              # how far from the middle they wait to strike it ...
## ... and by the gate along here, from behind the screen to where they turn off (in the gate's own frame): close to each other between the
## screen's edge and the light pole that stands before it at the E
const HANDS_WAY := [Vector2(24.9, 4.8), Vector2(24.9, 2.6), Vector2(24.4, 1.0), Vector2(23.2, GATE_Z)]
const ABREAST := 0.5              # each of a pair to his side of the middle ...
const CLOSE := 0.32               # ... and out there
const MOUTH_X := 7.5              # whoever is this far out goes straight in or out
const SQUARE := 0.5               # the squares they find their way by on the sand
const FILE_S := 1.3               # between one pair and the next, when they walk in file
const FILE_M := 1.4               # and between a sledge and the hands of the next
const HOLD_S := 1.0               # to take hold, or to turn about
const DRAG_PAIRS := 6             # pairs of attendants, who drag the fallen off: as many as can fall, for each side has three at the most
const DRAG_OFF := 0.4             # the attendants' distance from him, or from a beast's nose
const SCRAPE := 0.16              # his far end is put aside by no more than this at a step, where the wall or a post is in its way
const HANDS_FREE := 0.8           # and to each side, from the middle of the two
const STAND_FREE := 1.45          # from those who wait by their piece to whoever goes by
const TIGHT := 0.55               # ... and so much less than either where the other way is much longer
const BY := 6.0                   # (a step so near costs them as much as so many elsewhere ...
const OVER := 60.0                # ... and one nearer still, which they take only if there is no other)
const DOOR_X := 12.0              # between the wall and the corridor: whoever is past here is out of the pit
const PAIR_FREE := 1.7            # and from one pair to another
const WAY_DS := 0.1


## what a sledge does between the yard and its spot, or on the way back (`out`): a step every WAY_DS metres, in the order it is hauled:
## {at: its middle, yaw, hands: the middle of its two hands, when: seconds since it set off (at pace 1), door: the step at the corridor's
## end, push: the step from which they push it, stand: where they wait by it}
func haul(s: Dictionary, out: bool) -> Dictionary:
	# (in the gate's own frame: x out by the gate, z south)
	var sx := 1.0 if String(s["gate"]) == "E" else -1.0
	var spot := Vector2((s["spot"] as Vector3).x * sx, (s["spot"] as Vector3).z)
	var side := signf(spot.y)
	var half := float(PIECES[s["kind"]][2]) + RUNNERS
	# the bend, and the straight from its end to the spot
	var v := Vector2(WALL_FREE - half - spot.x, side * (spot.y - GATE_Z) - BEND)
	var run := sqrt(v.length_squared() - BEND * BEND)
	var turn := v.angle() + atan2(BEND, run)
	var z0 := YARD_Z + HANDS_OFF + half
	var legs := [[z0 - GATE_Z - YARD_BEND, 0.0], [YARD_BEND * PI / 2, -PI / 2], [YARD_X - YARD_BEND - WALL_FREE + half, 0.0],
		[BEND * turn, -side * turn], [run, 0.0]]
	# how it lies in the end: with its nose, the end that comes first, away from the gate
	var nose := -PI - side * turn
	var lies := -float(s["yaw"]) if sx > 0.0 else PI + float(s["yaw"])
	var about := 0.0 if Vector2.from_angle(lies).dot(Vector2(-spot.y, spot.x) * side) > 0.0 else PI
	var rest := nose + wrapf(lies + about - nose, -PI, PI)
	# brought in, its hands come round from before it to behind its middle, each gate's in its own half of the pit
	var bent := BEND * turn + run
	var before := Vector2(WALL_FREE - 2.0 * half - HANDS_OFF, GATE_Z)
	var stand := Vector2.from_angle(side * minf(absf(spot.angle()), PI / 2 - 0.21)) * minf(spot.length() - float(s["half"]) - 0.7, PUSH_R)
	var at := PackedVector2Array()
	var yaw := PackedFloat32Array()
	var hands := PackedVector2Array()
	var ends := PackedVector2Array()
	var door := 0
	var p := Vector2(YARD_X, z0)
	var th := -PI / 2
	var left := 0.0
	for leg: Array in legs:
		left += float(leg[0])
	for i in range(legs.size()):
		var L: float = legs[i][0]
		var bow: float = legs[i][1]
		var n := maxi(1, int(ceil(L / WAY_DS)))
		var c := p + Vector2.from_angle(th + signf(bow) * PI / 2) * (L / absf(bow)) if bow != 0.0 else Vector2.ZERO
		if i == 2:
			door = at.size()
		for k in range(n + (1 if i == legs.size() - 1 else 0)):
			var d := L * float(k) / float(n)
			var q := p + Vector2.from_angle(th) * d if bow == 0.0 else c + (p - c).rotated(bow * d / L)
			var go := lerpf(th + bow * d / L, rest, smoothstep(SETTLE, 0.0, left - d))
			at.append(Vector2(q.x * sx, q.y))
			yaw.append(about - go if sx > 0.0 else go - about - PI)
			var end := q + Vector2.from_angle(go) * (-half if out else half)
			var h := end + Vector2.from_angle(go) * HANDS_OFF
			if left - d < bent:
				h = before.bezier_interpolate(before - Vector2(2.0, 0.0), stand - stand.normalized() * 2.4, stand, 1.0 - (left - d) / bent)
			hands.append(Vector2(h.x * sx, h.y))
			ends.append(Vector2(end.x * sx, end.y))
		p = p + Vector2.from_angle(th) * L if bow == 0.0 else c + (p - c).rotated(bow)
		th += bow
		left -= L
	if out:
		at.reverse()
		yaw.reverse()
		ends.reverse()
		door = at.size() - 1 - door
		# (struck, they go before it the way its end will come, and wait for it as near as the circle goes)
		var ahead := int(HANDS_OFF / WAY_DS)
		for i in range(ends.size()):
			var k := mini(i, ends.size() - 1 - ahead)
			hands[i] = ends[i] + ends[k].direction_to(ends[k + ahead]) * HANDS_OFF
	var when := PackedFloat32Array([0.0])
	for i in range(1, at.size()):
		var swung := maxf(ends[i].distance_to(ends[i - 1]), hands[i].distance_to(hands[i - 1]))
		when.append(when[i - 1] + maxf(at[i].distance_to(at[i - 1]) / HAUL_MPS, swung / SWING_MPS))
	return {"at": at, "yaw": yaw, "hands": hands, "when": when, "door": door, "half": half, "wide": float(s["half"]) + 0.1,
		"stand": Vector2(stand.x * sx, stand.y).limit_length(HANDS_R if out else PUSH_R),
		"push": at.size() if out else at.size() - int(bent / WAY_DS * 0.6)}


## the sand as those who set and strike the floor walk it, in squares: shut by a set's pieces and the wall (`open`: its `edge_of`). By the
## fallen it is not, for one of them may lie in a gate's mouth, but costly
func _floor(open: PackedFloat32Array) -> AStarGrid2D:
	var grid := AStarGrid2D.new()
	var n := int(PIT_R / SQUARE)
	grid.region = Rect2i(-n, -n, 2 * n + 1, 2 * n + 1)
	grid.cell_size = Vector2.ONE * SQUARE
	grid.offset = Vector2(0, GATE_Z)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for x in range(-n, n + 1):
		for y in range(-n, n + 1):
			var p := Vector2(x, y) * SQUARE + grid.offset
			var far := p.length()
			if far > FIGHT_R - BODY_HALF and (absi(y) > 1 or absf(p.x) < MOUTH_X) \
					and (far > PIT_R or far > open[int(fposmod(p.angle(), TAU) / TAU * EDGE_N) % EDGE_N] - HANDS_FREE + 0.2):
				grid.set_point_solid(Vector2i(x, y))
	for d: Dictionary in fallen:
		for k in range(-4, 5):
			_round(grid, _on_him(d, k * 0.25), float(d["wide"]) + HANDS_FREE)
	return grid


## ... and so far round this
static func _round(grid: AStarGrid2D, o: Vector2, r: float) -> void:
	var n := grid.region.end.x - 1
	var m := int(r / SQUARE) + 1
	var id := Vector2i(((o - grid.offset) / SQUARE).round())
	for x in range(maxi(id.x - m, -n), mini(id.x + m, n) + 1):
		for y in range(maxi(id.y - m, -n), mini(id.y + m, n) + 1):
			var far := grid.get_point_position(Vector2i(x, y)).distance_to(o)
			if far < r:
				grid.set_point_weight_scale(Vector2i(x, y), maxf(grid.get_point_weight_scale(Vector2i(x, y)), BY if far > r - TIGHT else OVER))


## how they walk from behind the screen to a place on the sand (the last of it from `past` that place): in by a gate, and by the shortest
## way that is open, its corners worn off
func hands_road(g: String, to: Vector2, ground: AStarGrid2D, stands: Array = [], past: Vector2 = Vector2.ZERO) -> Array:
	var sx := 1 if g == "E" else -1
	var half := ground.region.end.x - 1
	var square := func(p: Vector2) -> Vector2i: return Vector2i(((p - ground.offset) / SQUARE).round()).clamp(Vector2i(-half, -half), Vector2i(half, half))
	var over := func(id: Vector2i) -> bool: return ground.get_point_weight_scale(id) >= OVER
	# (or from another side of it, where somebody else is in the way there; and straight to it, if they must go over somebody all the same)
	var sides := [0.0, 0.5, -0.5, 1.0, -1.0, 1.5, -1.5].map(func(turn: float) -> Vector2i: return square.call(to + past.rotated(turn)))
	var open := sides.filter(func(id: Vector2i) -> bool: return not over.call(id) and not ground.is_point_solid(id))
	var way := ground.get_id_path(Vector2i(half * sx, 0), sides[0] if open.is_empty() else open[0], true)
	if way.any(over):
		way = ground.get_id_path(Vector2i(half * sx, 0), square.call(to), true)
	var pit := PackedVector2Array(way.map(func(id: Vector2i) -> Vector2: return ground.get_point_position(id)))
	pit.append(to)
	for pass_ in range(6):
		for i in range(1, pit.size() - 1):
			pit[i] = _off_them(pit[i] * 0.5 + (pit[i - 1] + pit[i + 1]) * 0.25, to, stands)
	return HANDS_WAY.map(func(p: Vector2) -> Vector3: return Vector3(p.x * sx, 0, p.y)) \
		+ Array(pit).map(func(p: Vector2) -> Vector3: return Vector3(p.x, 0, p.y))


## a place on the sand, or the nearest to it where two can walk clear of the fallen and of those who stand; but by where they go (`to`),
## as near to them as that is, and no nearer to the wall and a gate's posts than they can go
func _off_them(p: Vector2, to: Vector2, stands: Array) -> Vector2:
	for d: Dictionary in fallen:
		var free := float(d["wide"]) + HANDS_FREE
		if p.distance_to(Vector2((d["pos"] as Vector3).x, (d["pos"] as Vector3).z)) < float(d["half"]) + free:
			p = _off(p, _by_him(d, p), minf(free, to.distance_to(_by_him(d, to)) + p.distance_to(to)))
	for q: Vector2 in stands:
		p = _off(p, q, minf(STAND_FREE, to.distance_to(q) + p.distance_to(to)))
	var held := hold(Vector3(p.x, 0, p.y), HANDS_FREE, true)
	return Vector2(held.x, held.z)


static func _off(p: Vector2, o: Vector2, r: float) -> Vector2:
	return o + o.direction_to(p) * r if p.distance_to(o) < r else p


## a place on the line one lies along: his middle (0), or an end (-1, 1)
static func _on_him(d: Dictionary, u: float) -> Vector2:
	var pos: Vector3 = d["pos"]
	return Vector2(pos.x, pos.z) + Vector2(sin(float(d["yaw"])), cos(float(d["yaw"]))) * float(d["half"]) * u


## ... and the one nearest to a point
static func _by_him(d: Dictionary, p: Vector2) -> Vector2:
	return Geometry2D.get_closest_point_to_segment(p, _on_him(d, -1.0), _on_him(d, 1.0))


## does a pair that walks in by `road` from `t` on (seconds at pace 1) come upon one of those ahead of it ([their road, when they set
## off]) who are still on their way?
static func _comes_upon(road: Array, t: float, ahead: Array) -> bool:
	for k in range(int(path_len(road) / 0.7) + 1):
		var p: Vector3 = along(road, k * 0.7)[0]
		for o: Array in ahead:
			var gone := (t + k * 0.7 / WALK_MPS - float(o[1])) * WALK_MPS
			if gone < path_len(o[0]) and p.distance_to(along(o[0], gone)[0]) < STAND_FREE:
				return true
	return false


## where a pair waits by its piece: there, or as little to one side as leaves it clear of `others`: [a place, how far from it]
static func _stand_by(at: Vector2, others: Array) -> Vector2:
	var best := at
	var least := INF
	for r: float in [1.0, 0.8, 0.6]:
		for k in range(25):
			var turn := (k + 1) / 2 * (0.1 if k % 2 == 1 else -0.1)
			var p := at.rotated(turn) * r
			var short := absf(turn) * 0.1 + (1.0 - r) * 0.2
			for o: Array in others:
				if short >= least:
					break
				short += maxf(float(o[1]) - p.distance_to(o[0]), 0.0)
			if short < least:
				least = short
				best = p
	return best


## a gate's pieces in the order in which they are hauled: in, the farthest spot first, out, the nearest
static func _in_order(spots: Array, g: String, out: bool) -> Array:
	var line := spots.filter(func(s: Dictionary) -> bool: return String(s["gate"]) == g)
	var sx := 1.0 if g == "E" else -1.0
	var far := func(s: Dictionary) -> float: return absf(atan2((s["spot"] as Vector3).z, (s["spot"] as Vector3).x * sx))
	line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return far.call(a) < far.call(b) if out else far.call(a) > far.call(b))
	return line


## a set brought in, told off gate by gate from `at` on: `t0`, when a sledge sets off from the yard, and `t1`, when its hands go home
func order_in(spots: Array, at: float) -> void:
	var ground := _floor(edge_of(spots))
	for g: String in ["E", "W"]:
		var line := _in_order(spots, g, false)
		if line.is_empty():
			continue
		# where they gather: those of the north side north of the others, and of each side the first to come the farthest over
		var all := line.size() - 1
		var north := line.slice(0, all).filter(func(s: Dictionary) -> bool: return (s["spot"] as Vector3).z < 0.0).size()
		var lots := [range(north - 1, -1, -1), range(north, all)]
		for i in range(line.size()):
			var s: Dictionary = line[i]
			var w := haul(s, false)
			var to: Vector2 = w["stand"]
			if i < all:
				var lot: int = (lots[0 if (s["spot"] as Vector3).z < 0.0 else 1] as Array).pop_front()
				to = Vector2(GATHER_X * (1.0 if g == "E" else -1.0), GATE_Z + GATHER_SP * (lot - (all - 1) * 0.5))
			_send(s, w, to, hands_road(g, to, ground))
			var behind := _room(line[i - 1]["way"], s, false) if i > 0 else 0.0
			while i > 0 and _meet(line[i - 1], s, behind):
				behind += 0.25
			s["t0"] = at if i == 0 else float(line[i - 1]["t0"]) + behind * pace
		# (they walk home the last to come first, so that nobody goes by those who are still at work)
		var done := float(line[-1]["t0"]) + (_took(line[-1]["way"]) + HOLD_S) * pace
		var turn := 0.0                  # when the one before turns into the gate's way
		line.reverse()
		for s: Dictionary in line:
			var to_gate := (float(s["walk"]) - path_len((s["road"] as Array).slice(0, HANDS_WAY.size())) / WALK_MPS) * pace
			var there := float(s["t0"]) + (_took(s["way"]) + HOLD_S + (float(s["step"]) + HOLD_S if float(s["step"]) > 0.0 else 0.0)) * pace
			turn = maxf(turn + FILE_S * pace, maxf(done, there) + to_gate)
			s["t1"] = turn - to_gate


## a set struck, from `at` on: `t0`, when a piece's hands set off, and `t1`, when it is hauled: once the last of the fallen is out of the way
func order_out(spots: Array, at: float) -> void:
	var open := edge_of(spots)
	var ground := {"E": _floor(open), "W": _floor(open)}    # as those who come in by each gate find it
	var taken: Array = []                                   # where nobody can stand: [a place, how far from it]
	for d: Dictionary in fallen:
		_fetch(d, ground["E"])
		for k in range(9):
			taken.append([_on_him(d, k * 0.25 - 1.0), float(d["wide"]) + HANDS_FREE])
		for i in range(0, mini(140, (d["tail"] as PackedVector2Array).size()), 5):
			taken.append([(d["tail"] as PackedVector2Array)[i], float(d["wide"]) + HANDS_FREE])
			var p: Vector3 = along(d["road"], i * WAY_DS)[0]
			taken.append([Vector2(p.x, p.z), STAND_FREE])
	for g: String in ["E", "W"]:
		var past: Array = []                                # ... and the ways of the sledges that go before this one
		for s: Dictionary in _in_order(spots, g, true):
			var w := haul(s, true)
			w["stand"] = _stand_by(w["stand"], taken + past)
			for i in range(0, 100, 5):
				past.append([(w["at"] as PackedVector2Array)[i], float(w["wide"]) + HANDS_FREE])
			taken.append([w["stand"], PAIR_FREE])
			s["way"] = w
	var stands := {"E": [], "W": []}                        # who may stand in the way of them: all of the other gate's ...
	for s: Dictionary in spots:
		var other := "W" if String(s["gate"]) == "E" else "E"
		(stands[other] as Array).append(s["way"]["stand"])
		_round(ground[other], s["way"]["stand"], STAND_FREE)
	var file := {"E": [], "W": []}                          # those who walk in, one pair after another
	for g: String in ["E", "W"]:
		var line := _in_order(spots, g, true)
		line.reverse()
		for s: Dictionary in line:
			var stand: Vector2 = s["way"]["stand"]
			_send(s, s["way"], (s["way"]["hands"] as PackedVector2Array)[0], hands_road(g, stand, ground[g], stands[g]))
			s["t0"] = at + _next_in(file[g], s["road"]) * pace
			(stands[g] as Array).append(stand)              # ... and those of its own who went before
			_round(ground[g], stand, STAND_FREE)
	var clear := {"pit": 0.0, "E": 0.0, "W": 0.0}
	for g: String in ["E", "W"]:
		_drag(g, at, file[g], clear, spots)
	for g: String in ["E", "W"]:
		var line := _in_order(spots, g, true)
		for i in range(line.size()):
			var s: Dictionary = line[i]
			var w: Dictionary = s["way"]
			var from: float = float(line[i - 1]["t1"]) + _room(line[i - 1]["way"], s, true) * pace if i > 0 else float(clear[g]) - _at_door(w) * pace
			s["t1"] = maxf(from, maxf(float(s["t0"]) + (float(s["walk"]) + HOLD_S) * pace, float(clear["pit"])) + (float(s["step"]) + HOLD_S) * pace)


## the next pair of a file that walks in by a gate: when it sets off (seconds at pace 1)
static func _next_in(file: Array, road: Array) -> float:
	var t := 0.0 if file.is_empty() else float(file[-1][1]) + FILE_S
	while _comes_upon(road, t, file) and t < 60.0:
		t += 0.25
	file.append([road, t])
	return t


## a piece's hands: their road, and where they step from by it: round its corner to its end, or to where they gather
static func _send(s: Dictionary, w: Dictionary, to: Vector2, road: Array) -> void:
	var mid := ((w["stand"] as Vector2) + to) * 0.5
	s["way"] = w
	s["to"] = to
	s["via"] = mid + Vector2((s["spot"] as Vector3).x, (s["spot"] as Vector3).z).direction_to(mid)
	s["step"] = (w["stand"] as Vector2).distance_to(to) / WALK_MPS
	s["road"] = road
	s["came"] = _road_yaw(road, path_len(road))
	s["walk"] = path_len(road) / WALK_MPS


## where they are when they have stepped `u` (0..1) of the way there
static func _step(s: Dictionary, u: float) -> Vector2:
	var via: Vector2 = s["via"]
	return ((s["way"] as Dictionary)["stand"] as Vector2).lerp(via, u).lerp(via.lerp(s["to"], u), u)


## The fallen are dragged off before the set is struck, each by two attendants and by the gate nearer to him. They take him by his head or
## his feet, whichever is nearer and has him out with less scraping along the wall, and go back through the gate, then round into the yard
## as the sledges do, but turn the later the longer he is, for he trails after them and cuts the corner. How one is fetched: `gate`; `way`,
## theirs to him, `len`; `by`, which way from his middle they take him; `road`, their way out, and `tail`, where his far end is then, a
## step every WAY_DS
func _fetch(d: Dictionary, ground: AStarGrid2D) -> void:
	d["gate"] = "E" if (d["pos"] as Vector3).x >= 0.0 else "W"
	var least := INF
	for by: float in [float(d["yaw"]), float(d["yaw"]) + PI]:
		var way_by := Vector3(sin(by), 0, cos(by))
		var at := (d["pos"] as Vector3) + way_by * (float(d["half"]) + DRAG_OFF)
		var to := hold(at, 0.5)
		var way := hands_road(d["gate"], Vector2(to.x, to.z), ground, [], Vector2(way_by.x, way_by.z) * (float(d["wide"]) + 0.6))
		var road: Array = way.slice(HANDS_WAY.size())
		road.reverse()
		for k in range(6):
			var p := Vector2(YARD_X + float(d["half"]) - YARD_BEND, GATE_Z + YARD_BEND) + Vector2.from_angle((k - 5) * PI / 10) * YARD_BEND
			road.append(Vector3(p.x if d["gate"] == "E" else -p.x, 0, p.y))
		road.append(Vector3((road[-1] as Vector3).x, 0, YARD_Z + float(d["half"]) + _train(d)))
		var trail := _trail(d, road, _on_him(d, -1.0 if by == float(d["yaw"]) else 1.0))
		# (rather not by an end that lies against the wall or a piece, and least of all where they would stand in another of the fallen)
		var cost := path_len(way) + 4.0 * at.distance_to(to) + 4.0 * float(trail[1]) + 20.0 * _on_others(d, Vector2(to.x, to.z))
		if cost < least:
			least = cost
			d.merge({"by": by, "way": way, "len": path_len(way), "road": road, "tail": trail[0]}, true)


## how far a pair that stands there by one of the fallen is in the way of the others who lie there
func _on_others(d: Dictionary, p: Vector2) -> float:
	return fallen.reduce(func(m: float, o: Dictionary) -> float:
		return m if is_same(o, d) else maxf(m, float(o["wide"]) + HANDS_FREE - p.distance_to(_by_him(o, p))), 0.0)


## where his far end is, a step every WAY_DS of the road, and how far it has been put aside in all: it comes after those who have him by the
## other, and where it would go into the pit's wall or a post on the way it scrapes along that
func _trail(d: Dictionary, road: Array, end: Vector2) -> Array:
	var tail := PackedVector2Array()
	var aside := 0.0
	var most := SCRAPE / _train(d)
	for k in range(int(path_len(road) / WAY_DS) + 1):
		var at3: Vector3 = along(road, k * WAY_DS)[0]
		var at := Vector2(at3.x, at3.z)
		var back := at.direction_to(end)
		if absf(at.x) > FIGHT_R and maxf(absf(at.y - GATE_Z), absf(at.y + back.y * _train(d) - GATE_Z)) + float(d["wide"]) > PIER_IN:
			# (to that side on which the gate's middle is)
			var turn := signf(back.angle_to(Vector2(-at.x, GATE_Z - at.y)))
			var u := 0.0
			while u < most and _in_wall(d, at, back.rotated(turn * u)):
				u += most / 8.0
			back = back.rotated(turn * minf(u, most))
			aside += minf(u, most) * _train(d)
		end = at + back * _train(d)
		tail.append(end)
	return [tail, aside]


## is he in the pit's wall, or in what stands beside a gate's way, dragged `back` behind those who are at `at`?
static func _in_wall(d: Dictionary, at: Vector2, back: Vector2) -> bool:
	var side := back.orthogonal() * float(d["wide"])
	var L := _train(d)
	for u: float in [DRAG_OFF, lerpf(DRAG_OFF, L, 0.25), lerpf(DRAG_OFF, L, 0.5), lerpf(DRAG_OFF, L, 0.75), L]:
		for q: Vector2 in [at + back * u - side, at + back * u + side]:
			if absf(q.y - GATE_Z) > _gate_room(q):
				return true
	# (a post's corner between two of these)
	for c: Array in GATE_CORNERS:
		for z: float in [-c[1], c[1]]:
			var q := Vector2(c[0] * signf(at.x), GATE_Z + z) - at
			if absf(q.dot(back) - (L + DRAG_OFF) * 0.5) < (L - DRAG_OFF) * 0.5 and absf(q.dot(back.orthogonal())) < float(d["wide"]):
				return true
	return false


## how far to either side of a gate's middle there is room, so far out: all there is of the pit, then the way through its wall, then the
## corridor, with the portcullis in it
static func _gate_room(p: Vector2) -> float:
	var x := absf(p.x)
	if x < float(PIT_GATE[0]):
		return INF if p.length() < PIT_R else PIT_GATE_IN
	if x < float(PIT_GATE[1]):
		return PIT_GATE_IN
	return PIER_IN if x > float(GATEWAY[0]) and x < float(GATEWAY[1]) else (CORRIDOR_HALF if x < SCREEN_R else INF)


## a gate's fallen dragged off, from `at` on: the attendants walk in behind the last crew (`file`), the farthest-lying one's first, and go
## out the nearest first, as soon as none of the crews (of `spots`) will be in their way: `pair`, who they are; `t0`, when they set out,
## `t1`, when they set off with him. `clear`: when the last of them all is out of the pit ("pit"), and when the last by this gate is
## through the wall
func _drag(g: String, at: float, file: Array, clear: Dictionary, spots: Array) -> void:
	var line := fallen.filter(func(d: Dictionary) -> bool: return String(d["gate"]) == g)
	line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["len"]) > float(b["len"]))
	for d: Dictionary in line:
		d["pair"] = fallen.find(d)
		d["t0"] = at + _next_in(file, d["way"]) * pace
	line.reverse()
	for i in range(line.size()):
		var d: Dictionary = line[i]
		d["t1"] = float(d["t0"]) + (float(d["len"]) / WALK_MPS + HOLD_S) * pace
		if i > 0:
			var o: Dictionary = line[i - 1]
			d["t1"] = maxf(float(d["t1"]), float(o["t1"]) + (float(o["len"]) - float(d["len"]) + _train(o) + FILE_M) / HAUL_MPS * pace)
		for s: Dictionary in spots:
			d["t1"] = maxf(float(d["t1"]), _past(s, d))
		var off := float(d["len"]) - _rest(MOUTH_X) + _train(d)
		clear["pit"] = maxf(clear["pit"], float(d["t1"]) + off / HAUL_MPS * pace)
		clear[g] = float(d["t1"]) + (off + DOOR_X - MOUTH_X + FILE_M + float(d["half"])) / HAUL_MPS * pace


## when one of the fallen may set off, so that a crew on its way in has gone by wherever he is dragged through the pit
func _past(s: Dictionary, d: Dictionary) -> float:
	var road: Array = s["road"]
	var tail: PackedVector2Array = d["tail"]
	var ways := range(0, int((float(d["len"]) - _rest(MOUTH_X)) / WAY_DS), 6).map(func(k: int) -> Array:
		var p: Vector3 = along(d["road"], k * WAY_DS)[0]
		return [Vector2(p.x, p.z), tail[k], k * WAY_DS / HAUL_MPS])
	var most := 0.0
	var gone := path_len(road)
	while gone > _rest(MOUTH_X):
		var p3: Vector3 = along(road, gone)[0]
		var p := Vector2(p3.x, p3.z)
		for way: Array in ways:
			var when: float = float(s["t0"]) + (gone / WALK_MPS + HOLD_S - float(way[2])) * pace
			if when > most and Geometry2D.get_closest_point_to_segment(p, way[0], way[1]).distance_to(p) < float(d["wide"]) + HANDS_FREE:
				most = when
		gone -= 0.6
	return most


## from a place on the gate's way to the end of it, behind the screen
static func _rest(x: float) -> float:
	return path_len(HANDS_WAY.map(func(p: Vector2) -> Vector3: return Vector3(p.x, 0, p.y))) + HANDS_WAY[3].x - x


## how far behind those who drag him his far end is
static func _train(d: Dictionary) -> float:
	return 2.0 * float(d["half"]) + DRAG_OFF


## the clock when one of the fallen is off, all of him behind the screen
func drag_off(d: Dictionary) -> float:
	return float(d["t1"]) + ((d["tail"] as PackedVector2Array).size() - 1) * WAY_DS / HAUL_MPS * pace


## where one of the fallen is now, and the two who fetch him: {pos, yaw, hands, gone (he is off, and they with him)}
func drag_at(d: Dictionary) -> Dictionary:
	var got := {"pos": d["pos"], "yaw": float(d["yaw"]), "hands": [], "gone": clock >= drag_off(d)}
	var f := (clock - float(d["t0"])) / pace
	if f < 0.0 or got["gone"]:
		return got
	var way: Array = d["way"]
	var L := float(d["len"])
	var by := float(d["by"])
	var came := _road_yaw(way, minf(f * WALK_MPS, L - 3.0))
	var form := _abreast(by, _road_yaw(way, L - 3.0))        # one on each side of him
	var e := (clock - float(d["t1"])) / pace
	if e < 0.0:
		# they walk in, wait for their turn, turn about and take hold of him
		var w := minf(f * WALK_MPS, L)
		var at: Vector3 = along(way, w)[0]
		var yaw := _road_yaw(way, w)
		var u := smoothstep(-HOLD_S, 0.0, e) if w == L else 0.0
		got["hands"] = _pair(Vector2(at.x, at.z), yaw + PI * u, lerp_angle(came, form, smoothstep(L - 3.0, L, w)), "walk" if w < L else "idle")
		return got
	var tail: PackedVector2Array = d["tail"]
	var s := e * HAUL_MPS
	var k := mini(int(s / WAY_DS), tail.size() - 2)
	var h3: Vector3 = along(d["road"], s)[0]
	var h := Vector2(h3.x, h3.z)
	var end := tail[k].lerp(tail[k + 1], clampf(s / WAY_DS - k, 0.0, 1.0))
	var go := atan2(h.x - end.x, h.y - end.y)
	var mid := h + h.direction_to(end) * (float(d["half"]) + DRAG_OFF)
	got["pos"] = Vector3(mid.x, 0, mid.y)
	got["yaw"] = float(d["yaw"]) + angle_difference(by, go)
	got["hands"] = _pair(h, _road_yaw(d["road"], s), go + form - by, "pull")
	return got


static func _took(w: Dictionary) -> float:
	var when: PackedFloat32Array = w["when"]
	return when[when.size() - 1]


## where a pair that brings a sledge in is, `t` seconds after it set off, till they have gathered
static func _pair_at(s: Dictionary, t: float) -> Vector2:
	var w: Dictionary = s["way"]
	var done := _took(w)
	if t < done:
		return (w["hands"] as PackedVector2Array)[(w["when"] as PackedFloat32Array).bsearch(t)]
	return (w["stand"] as Vector2).move_toward(s["to"], maxf(t - done - HOLD_S, 0.0) * WALK_MPS)


## does the pair of the sledge `behind` seconds after come upon the pair before it (`a`), who are not gone yet?
static func _meet(a: Dictionary, b: Dictionary, behind: float) -> bool:
	var when: PackedFloat32Array = (b["way"] as Dictionary)["when"]
	return range(when.size() - 45, when.size(), 4).any(func(i: int) -> bool:
		return _pair_at(a, when[i] + behind).distance_to(((b["way"] as Dictionary)["hands"] as PackedVector2Array)[i]) < PAIR_FREE)


## when a sledge's hands go through the wall with it
static func _at_door(w: Dictionary) -> float:
	var hands: PackedVector2Array = w["hands"]
	for i in range(hands.size()):
		if absf(hands[i].x) > DOOR_X:
			return (w["when"] as PackedFloat32Array)[i]
	return 0.0


## how long after the one before (`a`) the next sledge sets off, so that it and its hands never come up with it on the road they share; and
## when they are struck (`out`), so that the way from where they wait to its end is clear of the one before by then
static func _room(a: Dictionary, s: Dictionary, out: bool) -> float:
	var b: Dictionary = s["way"]
	var wa: PackedFloat32Array = a["when"]
	var wb: PackedFloat32Array = b["when"]
	var gap := int(ceil((float(a["half"]) + float(b["half"]) + HANDS_OFF + FILE_M) / WAY_DS))
	var most := 0.0
	for i in range(wb.size()):
		var k := i - int(b["door"]) + int(a["door"]) + gap
		if k >= 0:
			most = maxf(most, wa[mini(k, wa.size() - 1)] - wb[i])
	if not out:
		return most
	var at: PackedVector2Array = a["at"]
	var yaw: PackedFloat32Array = a["yaw"]
	var hands: PackedVector2Array = b["hands"]
	var free := Vector2(float(a["half"]), float(a["wide"])) + Vector2.ONE * HANDS_FREE
	for i in range(-12, 90, 3):
		var p := hands[i] if i >= 0 else _step(s, 1.0 + i / 12.0)
		var t := wb[i] if i >= 0 else -HOLD_S + float(s["step"]) * i / 12.0
		var k := mini(130, at.size() - 1)
		while k >= 0 and wa[k] - t > most:
			var d := (p - at[k]).rotated(yaw[k])
			if absf(d.x) < free.x and absf(d.y) < free.y:
				most = wa[k] - t
			k -= 2
	return most


func _set_stage(c: Dictionary, at: float) -> void:
	var spots := stage_spots(String(c["stage"]), n_bouts)
	for i in range(spots.size()):
		spots[i]["state"] = "in"
		spots[i]["hand"] = i             # its two hands are the crew's 2i and 2i+1, in and out again
	order_in(spots, at)
	busy = _off_by(spots, false, at)
	for s: Dictionary in spots:
		s["passes"] = piece_passes(s)
	stage_now.append_array(spots)
	events.append({"t": clock, "kind": "stage_in", "stage": c["stage"], "n": spots.size()})


func _strike_stage(at: float) -> void:
	var spots := stage_now.filter(func(s: Dictionary) -> bool: return String(s["state"]) != "out")
	for s: Dictionary in spots:
		s["state"] = "out"
	if lying.is_valid():
		fallen = lying.call()
	order_out(spots, at)
	busy = fallen.reduce(func(m: float, d: Dictionary) -> float: return maxf(m, drag_off(d)), _off_by(spots, true, at))
	for s: Dictionary in spots:
		s["passes"] = piece_passes(s)
	for d: Dictionary in fallen:
		d["passes"] = drag_passes(d)
	events.append({"t": clock, "kind": "stage_out", "n": spots.size()})


## a gate's mouth (where the fighters come in), and a point outside it in its corridor
static func gate_pos(g: String, r: float = GATE_R) -> Vector3:
	return Vector3(r if g == "E" else -r, 0, 0)


## the way out by a gate from where one is. In the pit one comes before the gate first, and goes straight out through it: who made
## for its middle from beside it would cut the corner, through its post
const BEFORE_R := 9.4

func way_out(g: String, from: Vector3) -> Array:
	var out := gate_road(g)
	out.reverse()
	var beside := absf(from.z) > 0.9 or from.x * signf(gate_pos(g).x) < BEFORE_R
	return ([gate_pos(g, BEFORE_R)] if beside and Vector2(from.x, from.z).length() < PIT_R else []) + out


## where a piece is now, and its two hands: {pos, yaw, shown, moving, hands: [{pos, yaw, clip, moving}]}.
## In: hauled from the yard to its spot, then the hands step back, wait and walk home. Out: the hands walk in, wait, then haul it to the
## yard. A piece in the yard is not shown (the plaza behind the screen is out of the house's sight)
func piece_at(s: Dictionary) -> Dictionary:
	var out := String(s["state"]) == "out"
	var w: Dictionary = s["way"]
	var hands: PackedVector2Array = w["hands"]
	var when: PackedFloat32Array = w["when"]
	var got := {"pos": s["spot"], "yaw": float(s["yaw"]), "shown": true, "moving": false, "hands": []}
	var last := hands.size() - 1
	var e := (clock - float(s["t1"] if out else s["t0"])) / pace                 # since it was first pulled
	var f := (clock - float(s["t0"] if out else s["t1"])) / pace                 # since the hands set out to walk
	if e >= 0.0 and e < when[last]:
		var k := clampi(when.bsearch(e, false), 1, last)
		var u := (e - when[k - 1]) / (when[k] - when[k - 1])
		var p := (w["at"] as PackedVector2Array)[k - 1].lerp((w["at"] as PackedVector2Array)[k], u)
		var h := hands[k - 1].lerp(hands[k], u)
		var go := hands[mini(k + 3, last)] - hands[maxi(k - 4, 0)]
		got["pos"] = Vector3(p.x, 0, p.y)
		got["yaw"] = lerp_angle((w["yaw"] as PackedFloat32Array)[k - 1], (w["yaw"] as PackedFloat32Array)[k], u)
		got["moving"] = true
		var off := (w["at"] as PackedVector2Array)[0].direction_to(hands[0])
		var form := atan2(h.x - p.x, h.y - p.y) + (_abreast(atan2(off.x, off.y), float(s["came"])) - atan2(off.x, off.y) if out else 0.0)
		got["hands"] = _pair(h, atan2(go.x, go.y), form, "ual_push" if k > int(w["push"]) else "pull")
		return got
	if (e < 0.0) != out:
		# in the yard: not come yet, or gone
		got["shown"] = false
		got["pos"] = (s["road"] as Array)[0]
		return got
	# the hands by themselves: two abreast on their way in or home, or by their piece
	var road: Array = s["road"]
	var stand: Vector2 = w["stand"]
	var spot := Vector2((s["spot"] as Vector3).x, (s["spot"] as Vector3).z)
	var face := atan2(spot.x - stand.x, spot.y - stand.y)
	var came := float(s["came"])
	var step := float(s["step"])
	var to: Vector2 = s["to"]
	var over := atan2(to.x - stand.x, to.y - stand.y)
	if out and f >= float(s["walk"]):
		# they wait before it, and when their turn comes step to its end and take hold
		var off := (w["at"] as PackedVector2Array)[0].direction_to(hands[0])
		var go := hands[4] - hands[0]
		var by := e + HOLD_S                                # since they are at its end
		var u := clampf(1.0 + by / maxf(step, 0.01), 0.0, 1.0)
		var yaw := lerp_angle(came, face, smoothstep(0.0, HOLD_S, f - float(s["walk"])))
		yaw = lerp_angle(yaw, over, smoothstep(-HOLD_S, 0.0, by + step))
		yaw = lerp_angle(yaw, atan2(go.x, go.y), smoothstep(0.0, HOLD_S, by))
		got["hands"] = _pair(_step(s, u), yaw, lerp_angle(came, _abreast(atan2(off.x, off.y), came), u), "walk" if u > 0.0 and u < 1.0 else "idle")
	elif not out and f < 0.0:
		# they turn from it, walk to where they gather, turn to the gate and wait there
		var by := e - when[last] - HOLD_S                   # since they have turned from it
		var u := clampf(by / maxf(step, 0.01), 0.0, 1.0)
		var f0 := face + PI
		var f1 := _abreast(over if step > 0.0 else came, f0)
		var f2 := _abreast(came, f1)
		var u1 := smoothstep(-HOLD_S, 0.0, by)
		var u2 := smoothstep(0.0, HOLD_S, by - step) if step > 0.0 else 0.0
		var yaw := lerp_angle(lerp_angle(face, over if step > 0.0 else came + PI, u1), came + PI, u2)
		got["hands"] = _pair(_step(s, u), yaw, lerp_angle(lerp_angle(f0, f1, u1), f2, u2), "walk" if u > 0.0 and u < 1.0 else "idle")
	elif f >= 0.0 and f < float(s["walk"]):
		var d := (f if out else float(s["walk"]) - f) * WALK_MPS
		var at: Vector3 = along(road, d)[0]
		var yaw := _road_yaw(road, d)
		var form := yaw if out else yaw + _abreast(came, _abreast(over if step > 0.0 else came, face + PI)) - came
		got["hands"] = _pair(Vector2(at.x, at.z), yaw + (0.0 if out else PI), form, "walk")
	return got


## a way for two to go abreast, or the same with their places changed: the nearer to how they are
static func _abreast(way: float, now: float) -> float:
	return way + (PI if absf(angle_difference(way, now)) > PI / 2 else 0.0)


## the way a road goes `d` metres along it, its corners rounded
static func _road_yaw(road: Array, d: float) -> float:
	var go: Vector3 = (along(road, d + 1.0)[0] as Vector3) - (along(road, maxf(d - 1.0, 0.0))[0] as Vector3)
	return atan2(go.x, go.z)


## two hands abreast of a line that goes the way of `form`, neither of them in the pit's wall
static func _pair(p: Vector2, yaw: float, form: float, clip: String) -> Array:
	var apart := lerpf(ABREAST, CLOSE, smoothstep(23.0, 24.4, absf(p.x)))
	return [-1.0, 1.0].map(func(sg: float) -> Dictionary:
		var q := p + Vector2(cos(form), -sin(form)) * (apart * sg)
		if absf(q.x) < float(PIT_GATE[0]) and absf(q.y - GATE_Z) > PIT_GATE_IN - BODY_HALF:
			q = q.limit_length(WALL_IN - BODY_HALF)
		return {"pos": Vector3(q.x, 0, q.y), "yaw": wrapf(yaw, -PI, PI), "clip": clip, "moving": clip != "idle"})


## how long a set takes to bring in (or strike) to the last hand off the floor, at this pace
func set_span(spots: Array, out: bool = false) -> float:
	var own := spots.map(func(s: Dictionary) -> Dictionary: return s.duplicate())
	if out:
		order_out(own, 0.0)
	else:
		order_in(own, 0.0)
	return _off_by(own, out, 0.0)


## the clock when the last of a set's hands is off the floor (`at`, if it has none)
func _off_by(spots: Array, out: bool, at: float) -> float:
	return spots.reduce(func(m: float, s: Dictionary) -> float:
		return maxf(m, float(s["t1"]) + (_took(s["way"]) if out else float(s["walk"])) * pace), at)


## pieces on the floor and still: inside the fighting circle? (none may be)
func pieces_in_circle() -> int:
	var n := 0
	for s: Dictionary in stage_now:
		var sp: Vector3 = s["spot"]
		if Vector2(sp.x, sp.z).length() - float(s["half"]) < FIGHT_R - 0.01:
			n += 1
	return n


# ---------------------------------------------------------------------------- the gates' bars

## The E and W gates stand at |x| 13.6 in their corridors (the scene draws them: arena_gate.gd). Between the piers and under the lintel
## there is room for the widest set piece on its sledge, 3 m, and the tallest, 3.29 m; the crowd goes by on the north side.
##   The bars, down, reach the floor. Up, their points are at the lintel's underside and the rest of them stands over it: there is
## nothing but air above the corridor, and no seat's line to the floor comes as low as BARS_TOP there.
##   They rise for whoever is on the road through the gate, in or out: they are up before the first of a party is between the
## piers, stay up for one who comes close behind, and go down once the gateway is clear. While a bout is fought they are down,
## and nobody gets as far as them (`hold`).
const GATEWAY := [13.29, 14.07]   # |x| between the piers, from their pit side to their back
const GATE_Z := 0.0               # z of its middle
const PIER_IN := 1.58             # |z| to the piers' inner faces
const PIER_OUT := 2.0             # ... and to their outer ones
const CORRIDOR_HALF := 2.69       # ... and to the corridor's walls
const DOORWAY := [11.98, 13.14]   # the crowd's doorway in the corridor's N wall (arena_ways.gd): |x| from jamb to jamb ...
const DOORWAY_TOP := 2.3          # ... and how high it is
const TUNNEL_OUT := 0.9           # how far the S tunnel stands further out than the kit's
const LINTEL := 3.4               # the lintel's underside, over the floor
const BARS_POINT := 0.08          # the bars' points over the floor when they are down
const BARS_LIFT := 3.34
const BARS_TOP := 5.46            # the top of the frame over the lintel, BARS_HALF to each side of the gate's middle
const BARS_HALF := 1.92
const BARS_UP_S := 2.3            # (these four are the show's seconds: `pace` scales them)
const BARS_DOWN_S := 1.7
const BARS_LEAD_S := 3.2          # they start up this long before somebody is between the piers
const BARS_NEXT_S := 6.0          # and stay up if the next one is no further off than this
const REACH := 0.3                # a walker's stride, before and behind him
## The pit's own gates, E and W, are the ways through its wall, 2 m before the portcullises and as high as they are (the scene raises the
## kit's: arena_pit_gate.gd). What is over the opening goes up in steps, each as far back as the seats' lines to the floor ask
const PIT_GATE := [10.78, 11.86]  # |x| from its posts' pit side to their back
const PIT_GATE_IN := 1.79         # |z| to its posts' inner faces
const PIT_GATE_OUT := 2.13        # ... and to their outer ones
const GATE_CORNERS := [[PIT_GATE[0], PIT_GATE_IN], [PIT_GATE[1], PIT_GATE_IN], [GATEWAY[0], PIER_IN], [GATEWAY[1], PIER_IN]]
const PIT_STEPS := [[10.6, 3.17], [10.98, 3.45], [11.4, 3.68]]   # each step's pit side (|x|) and its top
const PIT_LEAF := [Vector2(10.64, 1.94), Vector2(10.15, 3.75)]   # its leaf, laid back on the wall: its hinge and its far end (|x|, and z: south at E, north at W)
var bars := {"E": 0.0, "W": 0.0}  # how far each gate's are up: 0 down, 1 up
var _calls := {"E": false, "W": false}


## the bars' clock, stepped after `step`. `due` is gate -> seconds until the first of those the plan does not walk itself (the
## fighters and beasts) is between its piers; the set, the fallen and those who haul them it knows (`passes`)
func step_bars(dt: float, due: Dictionary = {}) -> void:
	for g: String in bars:
		var soon: float = due.get(g, INF)
		for s: Dictionary in stage_now + fallen:
			if String(s.get("gate", "")) == g:
				soon = minf(soon, until(s.get("passes", [])))
		_calls[g] = phase != "fight" and soon <= (BARS_NEXT_S if _calls[g] else BARS_LEAD_S) * pace
		bars[g] = move_toward(float(bars[g]), 1.0 if _calls[g] else 0.0, dt / ((BARS_UP_S if _calls[g] else BARS_DOWN_S) * pace))


## how high a gate's bars are drawn up now, in metres
func bars_lift(g: String) -> float:
	return BARS_LIFT * smoothstep(0.0, 1.0, float(bars[g]))


## when two hands who walk `road` from behind the screen to its end, or home by it, are between gate g's piers: [[from, to], ...], clock
## times. They set off at t0
func walk_passes(g: String, road: Array, t0: float, home: bool) -> Array:
	var L := path_len(road)
	return gate_spans(g, road, REACH).map(func(sp: Array) -> Array:
		return [t0 + (L - float(sp[1]) if home else float(sp[0])) / WALK_MPS * pace, t0 + (L - float(sp[0]) if home else float(sp[1])) / WALK_MPS * pace])


## when a set piece or its two hands are, as `piece_at` moves them: once with the sledge, once by themselves
func piece_passes(s: Dictionary) -> Array:
	var out := String(s["state"]) == "out"
	var w: Dictionary = s["way"]
	var hauled := [INF, -INF]
	for i in range((w["when"] as PackedFloat32Array).size()):
		var x := absf((w["at"] as PackedVector2Array)[i].x)
		if _at_piers(absf((w["hands"] as PackedVector2Array)[i].x), REACH) or _at_piers(x, float(w["half"])):
			var c := float(s["t1"] if out else s["t0"]) + (w["when"] as PackedFloat32Array)[i] * pace
			hauled = [minf(hauled[0], c), maxf(hauled[1], c)]
	return [hauled] + walk_passes(s["gate"], s["road"], float(s["t0"] if out else s["t1"]), not out)


## ... and when one of the fallen and those who fetch him are (`drag_at`)
func drag_passes(d: Dictionary) -> Array:
	var tail: PackedVector2Array = d["tail"]
	var dragged := [INF, -INF]
	for k in range(tail.size()):
		if _at_piers(absf((along(d["road"], k * WAY_DS)[0] as Vector3).x), REACH) or _at_piers(absf(tail[k].x), REACH):
			var c := float(d["t1"]) + k * WAY_DS / HAUL_MPS * pace
			dragged = [minf(dragged[0], c), maxf(dragged[1], c)]
	return [dragged] + walk_passes(d["gate"], d["way"], float(d["t0"]), false)


static func _at_piers(x: float, half: float) -> bool:
	return x + half > float(GATEWAY[0]) and x - half < float(GATEWAY[1])


## seconds until the next of these passes: 0 during one, INF when they are over
func until(passes: Array) -> float:
	var soon := INF
	for p: Array in passes:
		if clock <= float(p[1]):
			soon = minf(soon, maxf(0.0, float(p[0]) - clock))
	return soon


## the stretches of a road that are between gate g's piers, or within `grow` of them: [[metres from its start, to], ...]
static func gate_spans(g: String, road: Array, grow: float = 0.0) -> Array:
	var sg := 1.0 if g == "E" else -1.0
	var out: Array = []
	var gone := 0.0
	for i in range(1, road.size()):
		var a: Vector3 = road[i - 1]
		var b: Vector3 = road[i]
		var du := (b.x - a.x) * sg
		if absf(du) < 1e-6:
			du = 1e-6
		var p := (float(GATEWAY[0]) - grow - a.x * sg) / du
		var q := (float(GATEWAY[1]) + grow - a.x * sg) / du
		var f0 := maxf(0.0, minf(p, q))
		var f1 := minf(1.0, maxf(p, q))
		var L := a.distance_to(b)
		if f0 <= f1 and absf(lerpf(a.z, b.z, f0)) < PIER_OUT:
			out.append([gone + f0 * L, gone + f1 * L])
		gone += L
	return out


## how far a body has to go down its path (from `at` through `pts`) before any of it is between a gate's piers, reaching
## `reach` ahead and behind: 0 if it is there now, INF if the path does not pass them
static func gate_ahead(g: String, at: Vector3, pts: Array, reach: float) -> float:
	var spans := gate_spans(g, [at] + (pts if not pts.is_empty() else [at]), reach)
	return INF if spans.is_empty() else float(spans[0][0])


# ---------------------------------------------------------------------------- the clock

func _log() -> void:
	history.append({"clock": snappedf(clock, 0.01), "phase": phase, "session": session, "bout": bout_i, "card": String(card.get("key", ""))})


func _go(p: String) -> void:
	phase = p
	t = 0.0
	_log()
	events.append({"t": clock, "kind": "phase", "phase": p})


func roar(amount: float) -> void:
	arousal = minf(1.35, arousal + amount)


## the bout's result from a fight engine ("a" | "b")
func bout_over(p_winner: String) -> void:
	if phase != "fight":
		return
	winner = p_winner
	roar(0.9)
	events.append({"t": clock, "kind": "bout_over", "winner": winner, "card": card["key"]})
	_go("after")


## a fighter fell (from the engine): the crowd rises
func fighter_down() -> void:
	roar(0.7)
	events.append({"t": clock, "kind": "down"})


func step(dt: float) -> void:
	clock += dt
	t += dt
	arousal = maxf(0.0, arousal - dt * 0.55 / pace)
	match phase:
		"fill":
			if t >= FILL_S * pace and clock >= busy:
				_begin_bout()
		"enter":
			if t >= ENTER_S * pace:
				edge = edge_of(stage_now)
				_go("fight")
				events.append({"t": clock, "kind": "gong"})
				roar(0.35)
				fight_len = lerpf(14.0, 30.0, h01(show_seed, n_bouts, 9)) * pace
		"fight":
			if not external_fights and t >= fight_len:
				var w := roll_winner(card, h01(show_seed, n_bouts, 11))
				fighter_down()
				bout_over(w)
			elif t >= FIGHT_MAX_S * pace:
				bout_over("draw")
		"after":
			if t >= AFTER_S * pace and (not leaving or t >= AFTER_MAX_S * pace):
				_strike_stage(clock)
				if bout_i + 1 >= BOUTS_PER_SESSION:
					_go("empty")
				else:
					_go("change")
		"change":
			# the old set out in the first half, the next card's in the second
			if t >= CHANGE_S * pace * 0.5 and clock >= busy and next_card.is_empty():
				_prune_out()
				next_card = coming()
				_set_stage(next_card, clock)
			if t >= CHANGE_S * pace and clock >= busy and not next_card.is_empty():
				bout_i += 1
				_begin_bout()
		"empty":
			if t >= EMPTY_S * pace and clock >= busy:
				_prune_out()
				_go("interval")
		"interval":
			if t >= INTERVAL_S * pace:
				session += 1
				bout_i = 0
				next_card = coming()
				card = next_card
				_go("fill")
				_set_stage(card, clock)


## what has been struck is gone, and the fallen with it
func _prune_out() -> void:
	stage_now = stage_now.filter(func(s: Dictionary) -> bool: return String(s["state"]) == "in")
	fallen = []


func _begin_bout() -> void:
	card = next_card
	next_card = {}
	called = {}
	winner = ""
	n_bouts += 1
	_go("enter")
	events.append({"t": clock, "kind": "enter", "card": card["key"], "a": card["a"], "b": card["b"]})
	roar(0.35)


## send the chosen (or next) bout's fighters out at once: its set placed on the sand, the fallen cleared, the crowd seated
func start_bout_now() -> void:
	var c := called if not called.is_empty() else (coming() if not coming().is_empty() else pick_card(n_bouts))
	fallen = []
	leaving = false
	stage_now.clear()
	var spots := stage_spots(String(c["stage"]), n_bouts)
	for i in range(spots.size()):
		spots[i]["state"] = "in"
		spots[i]["hand"] = i
	order_in(spots, clock - 600.0)
	for s: Dictionary in spots:
		s["passes"] = []
	stage_now.append_array(spots)
	busy = clock
	edge = edge_of(stage_now)
	next_card = c
	called = {}
	_begin_bout()
	bars["E"] = 1.0
	bars["W"] = 1.0
	_calls["E"] = true
	_calls["W"] = true


func take_events() -> Array:
	var e := events
	events = []
	return e


# ---------------------------------------------------------------------------- the crowd

## how full the house is meant to be now (0..1): rising through fill, full through the bouts, falling through empty
func house() -> float:
	match phase:
		"fill":
			return clampf(t / (FILL_S * pace), 0.0, 1.0)
		"empty":
			return 1.0 - clampf(t / (EMPTY_S * pace), 0.0, 1.0)
		"interval":
			return 0.0
	return 1.0


## every spectator now: [{id, pos, yaw, moving, clip, place}] (those outside, not yet come or gone, left out)
func crowd_actors() -> Array:
	var out: Array = []
	for si in range(seated.size()):
		var pl: Dictionary = places[seated[si]]
		var a := _actor(pl, si)
		if not a.is_empty():
			out.append(a)
	for k in range(box_places.size()):
		var b := _actor(box_places[k], seated.size() + k)
		if not b.is_empty():
			out.append(b)
	return out


## one place's person: walking in during fill, seated (or on their feet) through the bouts, walking out during empty
func _actor(pl: Dictionary, si: int) -> Dictionary:
	var arrive := h01(show_seed + session, si, 101)
	var leave := h01(show_seed + session, si, 202)
	var pts: Array = pl.get("_path", [])
	if pts.is_empty():
		pts = box_path(pl) if pl.has("box") else path_to(pl)
		pl["_path"] = pts
		pl["_len"] = path_len(pts)
	var L: float = pl["_len"]
	var walk_s := L / WALK_MPS
	var id := String(pl["id"])
	if phase == "interval":
		return {}
	if phase == "fill":
		var start := arrive * maxf(0.0, FILL_S * pace - walk_s - 2.0)
		if t < start:
			return {}
		var d := (t - start) * WALK_MPS
		if d < L:
			var at: Array = along(pts, d)
			return {"id": id, "pos": at[0], "yaw": at[1], "moving": true, "clip": "walk", "si": si}
	elif phase == "empty":
		var start2 := leave * maxf(0.0, EMPTY_S * pace - walk_s - 2.0)
		if t >= start2:
			var d2 := L - (t - start2) * WALK_MPS
			if d2 <= 0.0:
				return {}
			var at2: Array = along(pts, d2)
			return {"id": id, "pos": at2[0], "yaw": wrapf(float(at2[1]) + PI, -PI, PI), "moving": true, "clip": "walk", "si": si}
	return _seated(pl, si)


const SEATED_CLIPS := ["sit", "sit", "sit_answer", "sit", "sit_drink", "sit"]
const STAND_CLIPS := ["cheer_hands_up", "fist_pump", "cheer_rally", "shout", "applaud_stand", "cheer"]


func _seated(pl: Dictionary, si: int) -> Dictionary:
	var id := String(pl["id"])
	var thr := 0.35 + 0.75 * h01(show_seed, si, 303)      # how roused this one must be to get up
	var ex := arousal * (0.85 + 0.3 * sin(clock * 0.9 + float(si) * 0.37))
	var pos: Vector3 = pl["pos"]
	if ex > thr and phase in ["enter", "fight", "after"]:
		var k := int(h01(show_seed, si, 404) * STAND_CLIPS.size()) % STAND_CLIPS.size()
		return {"id": id, "pos": Vector3(pos.x, float(pl["deck"]), pos.z), "yaw": pl["yaw"], "moving": false, "clip": STAND_CLIPS[k],
			"si": si, "standing": true}
	var clip: String = "clap_sit" if ex > thr * 0.45 and phase in ["enter", "fight", "after"] else SEATED_CLIPS[int(h01(show_seed, si, 505) * SEATED_CLIPS.size()) % SEATED_CLIPS.size()]
	return {"id": id, "pos": pos, "yaw": pl["yaw"], "moving": false, "clip": clip, "si": si, "seated": true}


## counts for a report: {places, seeing, blind, seated, steps, rows' decks, the box's deck and how much of the circle it sees}
func census() -> Dictionary:
	var seeing := 0
	var full := 0
	for pl: Dictionary in places:
		if float(pl["see"]) >= SEE_MIN:
			seeing += 1
		if float(pl["see"]) >= 0.999:
			full += 1
	var decks: Array = []
	for r: Array in rows:
		decks.append(snappedf(float(r[4]), 0.01))
	var box_see := 1.0
	for bp: Dictionary in box_places:
		box_see = minf(box_see, float(bp["see"]))
	return {"places": places.size(), "seeing": seeing, "seeing_all": full, "blind": places.size() - seeing, "seated": seated.size(),
		"steps": stair_list.size(), "decks": decks, "box_deck": box_deck(), "box_see_floor": box_see}

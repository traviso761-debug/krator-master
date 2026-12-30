extends Node3D
## Longsong Monastery Simulation & Embodiment Layer (PLAN-MONASTERY.md M3), on Skywatch's rules (skywatch/sw_sim_layer.gd;
## the audit tests/longsong_sim_audit_test.gd reads both by the same rule names):
##   - Plain-data sim declared by settlements/longsong/src/40d-ls-sim.js and exported to
##     godot/data/oidong-valley/longsong/monastery-sim.json (1,494 people, 29 places, 20 roles, the walk graph, the
##     berths the interiors' bake lays: settlements/longsong/tools/export-godot-sim.js).
##   - ONE CLOCK: the host passes the sky's day and hour; the people step a sim minute at a time to it and drive the
##     economy (ov_monastery_econ.gd) on the same minute. A skip of more than MAX_CATCHUP_MIN puts everyone where they
##     would be (the clock's fast travel), never mid-walk.
##   - EVERYONE WALKS: each person walks the walk graph (AStar3D over its nodes and edges: doors, stairs, landings) to
##     its place and spot at a walking pace, near the eye or not; only the drawing is limited to the 32 embodied.
##   - A BERTH PER SLEEPER: every resident sleeps on a berth in its home (a bed, a cot, a mat, a place on a kang, a
##     bunk's tier); a home houses no more than its berths, and the rest live in the valley and come in by the Great
##     Gate each day (metrics housed_out).
##   - NEEDS: hunger, on the shared meal policy "fed_time" (krator/sim/town/ktown_needs.gd, MEAL_POL). A person eats at its
##     meal hours (EAT) or when it has gone the policy's hours without, at the refectory (the Order feeds its own), a
##     hall's vats or a tea house (the lay pay for it), drawing the meal from the serving store there.
##   - THE CHOICE: each minute a person's next goal is chosen on the shared chain (krator/sim/town/ktown_task.gd,
##     TASK_ORDER): a meal held, a load under way, the night, the meal, the porters' and carters' work, the kora, the
##     wheel, then the timetable. The kora round the rock, the prayer wheel, the halls' meals and the feast's timetable
##     (the role's week) are Longsong's own rules on the same data.
##   - WORK: the econ's works run on the crews at work there (staff_at); cooks in the kitchens, porters carrying food and
##     lamp oil up to the halls on the rock by the walk graph, a carter with each cart. The lay are paid for the hours
##     they work (krator/sim/town/ktown_money.gd), from the Order's treasury into their purses (kmoney); the tea houses'
##     takings go back to the treasury at the day's close.
##   - LOD embodiment: the 32 people nearest the eye (EMBODY_RADIUS, +/-EMBODY_DY) drawn by KratorSimCrowd.

const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const ValleyMonastery := preload("res://oidong/ov_monastery.gd")
const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
const Econ := preload("res://oidong/ov_monastery_econ.gd")
const KSeats := preload("res://krator/kseats.gd")
const KitPiece := preload("res://oidong/ov_kit_piece.gd")
const Ramps := preload("res://oidong/ov_monastery_ramps.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")
const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
const KTownTask := preload("res://krator/sim/town/ktown_task.gd")
## the acts sat for where a place's room has seats, and what each is sat for (krator/kseats.gd's purposes); sat for
## with no seat free, they are stood for (a diner waits for a place at the tables)
const SIT_FOR := {"EAT": "eat", "MEAL": "eat", "TEA": "drink", "PRAY": "sit", "STUDY_IN": "sit", "READ_IN": "sit", "STUDY": "sit"}
const FED_MIN := 120                # a diner fed this recently gives up its seat to the next
const SIM_JSON := "res://data/oidong-valley/longsong/monastery-sim.json"

const EMBODY_RADIUS := 115.0
const EMBODY_DY := 14.0
const EMBODY_EVERY := 0.5
const POOL_SIZE := 32

## metres a game minute at the drawn pace under the game's 1x clock (KGamePace.town_m_per_min: 1.43 m/s at a 72-minute day),
## so at 1x nobody zooms (the owner, 2026-12-12/13). It was 72 (1.2 m/s only when a game minute took a real minute: 29 m/s
## on the shared sky's 1x). Long walks are met by the plan, never by walking faster
static var WALK_M_MIN: float = KGamePace.town_m_per_min()
const MAX_CATCHUP_MIN := 240        # more than this behind: a skip
const PATHS_PER_TICK := 300         # walk-graph searches a minute (the rest set off a minute later)
const MEAL_WAIT_H := 3              # hunger waits for a timetabled meal this close (the policy's meal_soon hook)
const WARD_Y_MAX := 20.0            # below this the ward (the rock's top is y 40): the monastic there eat at the ward's mess
                                    # in the kitchens, not the refectory up the stairs (600-700 m by the drawn ways)
## the house's meals on the shared policy (krator/sim/town/ktown_needs.gd "fed_time"; RECONCILE.md step 7b): a monk is
## hungry 6.5 h after a meal, or 14 h when today's timetable feeds it (EAT, TEA: the house eats at dawn and noon and keeps
## the fast after noon, 40-ls-plan WEEK_SCHEDULES); a timetabled meal within MEAL_WAIT_H is waited for (`_meal_soon`); a
## try is not repeated within the hour. `hold_min`: one set off to a meal keeps to it until fed, this long at most (at
## the drawn pace the refectory is half an hour from a far cell: the hour's end turned diners back unfed, and hunger sent
## them again). A meal itself lasts KGamePace.act_min("EAT"), the one table's (decision 5)
static var MEAL_POL: Dictionary = KTownNeeds.meal_policy("fed_time", {"hungry_min": 390.0, "fed_day_min": 840.0,
	"retry_min": 60.0, "hold_min": 180.0})
const TEA_MEAL_AFTER_H := 3.0       # at a tea house the lay eat if this long since their last meal
const PORTER_KG := 30.0             # (a hand's load, as Erewhon's and Esper's)
const PORTER_MEAL_H := 5            # a porter eats at the kitchens when he loads there this long after his last meal
const WAGE_T := 0.35                # a day's wage, Talents (Skywatch's)
const WORK_DAY_H := 9.0
const TEA_MARKUP := 1.2
const KORA_C := Vector2(0.0, 10.0)
const KORA_R := Vector2(230.0, 235.0)
const KORA_Y := -7.5
const WHEEL_C := Vector3(0.0, -62.0, 160.0)
const WHEEL_R := 10.6

const SLEEP_ACTS := ["SLEEP", "REST", "REST_W", "REST_C", "LODGE"]
const WORK_ACTS := ["WORK", "FARM", "TRADE"]
## what the house's guests come with, Talents. The house pays them nothing, and they do not stay: when a purse is down to a
## day's meals its owner goes home and the next takes the berth with their own (2026-12-24: over six days the same
## pilgrims and scholars ate their purses up and went hungry)
const GUEST_PURSE := {"caravan": 4.0, "pilgrim": 1.5, "scholar": 1.0}
const GUEST_LEAVES_AT := 0.35
const MONASTIC := ["monk", "novice", "elder", "operative", "master", "keeper", "warden"]
const WAGED := ["servant", "artisan", "trader"]
## the people's jobs, dealt to the servants in order (the rest keep their schedules)
# (thirty cooks and twenty-eight porters, 2026-12-24: on the registry a cook roasts and grinds 6.7 kg of tsampa an hour or
# churns 20 of butter tea, and the house eats some 1100 and 1500 a day, most of it carried up to the halls; the twelve cooks
# made it at ten times that)
const JOBS := [["cook", 30], ["porter", 28], ["carter", 6]]
## what the porters keep stocked up on the rock: [the store in the ward, the hall's store, {good: the level kept, kg}]
const HAULS := [["refectory", "refectory_hall", {"tsampa": 600.0, "butter_tea": 800.0}],
	["assembly", "assembly_hall", {"lamp_oil": 30.0, "incense": 24.0}],
	["refectory", "assembly_hall", {"tsampa": 250.0, "butter_tea": 330.0}],
	["refectory", "debate_hall", {"tsampa": 90.0, "butter_tea": 120.0}],
	["refectory", "debate_west", {"tsampa": 90.0, "butter_tea": 120.0}],
	["refectory", "library_hall", {"tsampa": 60.0, "butter_tea": 80.0}],
	["refectory", "library_west", {"tsampa": 80.0, "butter_tea": 107.0}],
	["refectory", "library_front", {"tsampa": 30.0, "butter_tea": 40.0}],
	["refectory", "library_rock_e", {"tsampa": 110.0, "butter_tea": 146.0}],
	["refectory", "library_rock_n", {"tsampa": 80.0, "butter_tea": 107.0}],
	["refectory", "library_rock_w", {"tsampa": 80.0, "butter_tea": 107.0}],
	["refectory", "wheel_hall", {"tsampa": 20.0, "butter_tea": 28.0}],
	["refectory", "vault_hall", {"tsampa": 20.0, "butter_tea": 28.0}],
	["refectory", "drill_hall", {"tsampa": 70.0, "butter_tea": 98.0}],
	["refectory", "gardens_hall", {"tsampa": 90.0, "butter_tea": 126.0}],
	["refectory", "orchard_hall", {"tsampa": 90.0, "butter_tea": 126.0}],
	["refectory", "works_stall", {"tsampa": 90.0, "butter_tea": 126.0}],
	["refectory", "hostel_stall", {"tsampa": 60.0, "butter_tea": 84.0}]]
## the lay eat and pay at the tea houses, or at a stall near their work or lodging (the owner's go-ahead, 2026-12-13):
## [the place, its store]; the fields' arks sell to the lay working there too
const LAY_MESS := {"tea": "market", "works-stall": "works_stall", "hostel": "hostel_stall", "gardens": "gardens_hall",
	"orchard": "orchard_hall"}
## food in the halls (the owner's ruling, 2026-12-13): a monastic eats in the hall his day is kept in, from its serving
## vats, not across the rock in the refectory: [the day's act, its place, the hall's store]
const HALL_MESS := {"PRAY": ["assembly", "assembly_hall"], "DEBATE": ["debate", "debate_hall"], "STUDY_IN": ["library", "library_hall"],
	"TURN_WHEEL": ["wheel", "wheel_hall"], "KEEP": ["vault", "vault_hall"], "DRILL": ["drill", "drill_hall"]}
const HALL_STORE := {"refectory": "refectory_hall", "assembly": "assembly_hall", "debate": "debate_hall", "library": "library_hall",
	"wheel": "wheel_hall", "vault": "vault_hall", "drill": "drill_hall", "gardens": "gardens_hall", "orchard": "orchard_hall"}
## a hall whose desks (a court whose debaters) lie too far apart for one vat: a vat in each wing, a diner fed from the nearest (_hall_store)
const WING_VATS := {"debate": ["debate_hall", "debate_west"], "library": ["library_hall", "library_west", "library_front", "library_rock_e", "library_rock_n", "library_rock_w"]}
## the econ's works and who counts as at work there: [the sim's place, the activities, the people's jobs]
const STAFF := {"gardens": [["gardens"], ["FARM"]], "orchard": [["orchard"], ["FARM"]],
	"printing_house": [["printing-house"], ["WORK"]], "restoration_halls": [["restoration-halls"], ["WORK"]],
	"refectory": [["kitchens"], ["WORK", "FARM"]], "assembly": [["assembly"], ["PRAY"]]}

## the workshops' two crews, each at the benches of its own building: [the sim's place, its rooms (interiors.json ids begin so)].
## An artisan works in one of them, by turn (idx). The workshops' other benches (the paper mill's, the dye house's) make nothing
const WORKSHOPS := [["printing-house", ["ward.printing-house."]], ["restoration-halls", ["ward.smithy.", "ward.carpenters."]]]

var monastery: RefCounted = null
var econ: Node3D = null             # ov_monastery_econ.gd, driven on this clock (set by the host)
var crowd: Node3D = null
var data: Dictionary = {}
var roles_by_id := {}
var places_by_id := {}
var places_by_act := {}   # activity -> Array[Dictionary]
var people: Array = []    # Array[Dictionary]
var beds: Array = []
var festival := {"week": 7, "day": 6, "cycle": 1}

## the walk graph (krator/sim/town/ktown_walk.gd: AStar3D, its 8 m grid; a node disabled is an aisle node under a
## converted room's new piece, the exporter's blocked_nodes) and the places' spot shares, load and beds (ktown_places.gd)
var walk = KTownWalk.new(8.0, true)
var places_reg = KTownPlaces.new()
var astar: AStar3D:
	get: return walk.astar
var node_pos: PackedVector3Array:
	get: return walk.pos
var node_blocked: PackedByteArray:
	get: return walk.disabled
var ward_nodes := PackedInt32Array()    # the lower ward's open ground (nodes tagged 'ward'): where a cart may go
var cart_astar := AStar3D.new()         # the carts' graph: the ward's open ground and the steps between its terraces
var place_node := {}      # place id -> node index
var _spot_node := {}      # "place|i" -> node index
var _kora_nodes: Array = []   # [angle, node] round the ring
var _path_queue: Array = []
var _staff := {}
var now_min := -1
var _frac := 0.0
var _last_hour := -1
var _last_day := -1
var _slot_to_person := {} # slot idx -> person idx
var _slot_group := {}     # slot idx -> group ("monk", "elder", "warden", "town")
var _acc_embody := 0.0
var carters: Array = []   # cart idx -> person idx
var place_seats := {}     # place id -> KSeats: its room's seats and tables (the exporter's seats, the catalog's sizes)
var seat_free := {}       # place id -> seats nobody has
var place_load: Dictionary:     # place id -> people whose goal it is now (a place takes no more than its cap while another has room)
	get: return places_reg.place_load

var metrics := {
	"loaded": false,
	"population": 0,
	"places": 0,
	"roles": 0,
	"beds_total": 0,
	"beds_assigned": 0,
	"mat_sleepers": 0,
	"housed_out": 0,
	"embodied": 0,
	"box_npcs_vis": 0,
	"keepers_at_wheel": 0,
	"walking": 0,
	"paths": 0,
	"path_fail": 0,
	"skips": 0,
	"meals": 0,
	"meals_short": 0,
	"wages_paid_t": 0.0,
	"porter_trips": 0,
}


func setup(p_monastery: RefCounted, p_people_root: Node3D, day: int = 0, hour: float = 13.0) -> bool:
	monastery = p_monastery
	if monastery == null or not FileAccess.file_exists(SIM_JSON):
		return false
	var doc: Variant = KData.read_json(SIM_JSON)
	if not (doc is Dictionary):
		return false
	data = doc
	beds = data.get("beds", [])
	festival = data.get("festival", {"week": 7, "day": 6, "cycle": 1})
	_build_graph()
	_build_cart_graph()
	_draw_conversions()

	var world: Dictionary = data.get("world", {})
	for r_v: Variant in (world.get("roles", []) as Array):
		var r: Dictionary = r_v
		roles_by_id[str(r["id"])] = r
	for pl_v: Variant in (data.get("places", []) as Array):
		var pl: Dictionary = pl_v
		var pid := str(pl["id"])
		places_by_id[pid] = pl
		var dn: Variant = (pl.get("door", {}) as Dictionary).get("node", null)
		place_node[pid] = int(dn) if dn != null else nearest_node(Vector3(float(pl["x"]), float(pl["y"]), float(pl["z"])))
		for act_k: String in (pl.get("activities", {}) as Dictionary).keys():
			if not places_by_act.has(act_k):
				places_by_act[act_k] = []
			(places_by_act[act_k] as Array).append(pl)
	_build_seats()
	# the kitchens (the econ's refectory store in the ward): where the cooks work
	# (on the ward's second terrace: at -7.5 they stood 3 to 6 m inside it, some of them in its bank)
	places_by_id["kitchens"] = {"id": "kitchens", "x": 36.0, "y": -4.5, "z": -68.0, "spots": [[30, -66, -4.5], [33, -64, -4.5], [36, -64, -4.5], [39, -64, -4.5], [42, -66, -4.5], [33, -74, -4.5], [39, -74, -4.5], [36, -68, -4.5], [33, -68, -4.5], [39, -68, -4.5], [36, -72, -4.5], [33, -71, -4.5], [39, -71, -4.5]]}
	place_node["kitchens"] = nearest_node(Vector3(36.0, -4.5, -68.0))
	places_by_id["works-stall"] = {"id": "works-stall", "x": -136.0, "y": -7.5, "z": -126.0, "spots": [[-139, -123, -7.5], [-136, -122, -7.5], [-133, -123, -7.5], [-139, -129, -7.5], [-136, -130, -7.5], [-133, -129, -7.5], [-140, -126, -7.5], [-132, -126, -7.5]]}
	place_node["works-stall"] = nearest_node(Vector3(-136.0, -7.5, -126.0))
	_split_workshops()
	for k in range(72):
		var a := float(k) / 72.0 * TAU
		_kora_nodes.append([a, nearest_node(_kora_at(a))])

	# people, homes and berths: a home houses no more than its berths (the rest live in the valley)
	var bed_homes: Array = []
	for bi in range(beds.size()):
		bed_homes.append(str((beds[bi] as Array)[6]) if (beds[bi] as Array).size() > 6 else "cells")
	places_reg.beds_open(bed_homes)
	var raw_people: Array = data.get("people", [])
	var assigned := 0
	var housed_out := 0
	var job_left := {}
	for j: Array in JOBS:
		job_left[j[0]] = int(j[1])
	for i in range(raw_people.size()):
		var rp: Dictionary = raw_people[i]
		var base_role := str(rp.get("base_role", "monk"))
		var home_id := str(rp.get("home", "cells"))
		var bed_i := -1
		if home_id != "away":
			bed_i = places_reg.bed_take(home_id)
			if bed_i >= 0:
				assigned += 1
			else:
				home_id = "away"
				housed_out += 1
		var job := ""
		if base_role == "servant":
			for j2: Array in JOBS:
				if int(job_left[j2[0]]) > 0:
					job = str(j2[0])
					job_left[job] = int(job_left[job]) - 1
					break
		var bed_pos := Vector3.ZERO
		var bed_ry := 0.0
		if bed_i >= 0:
			var b: Array = beds[bed_i]
			bed_pos = Vector3(float(b[2]), float(b[3]), float(b[4]))
			bed_ry = float(b[5])
		people.append({
			"idx": i, "id": str(rp.get("id", "ls_%d" % i)), "role": str(rp.get("role", "monk.0")), "base_role": base_role,
			"home": home_id, "group": _group_for_role(base_role), "people": str(rp.get("people", "historians")),
			"tier": str(rp.get("tier", "monk")), "body": str(rp.get("body", "mpfb_male")),
			"seed": int(rp.get("seed", 1000 + i * 37)), "job": job,
			"bed": bed_i, "has_bed": bed_i >= 0, "bed_pos": bed_pos, "bed_ry": bed_ry,
			"bed_node": nearest_node(bed_pos) if bed_i >= 0 else -1,
			"activity": "", "doing": "", "place_id": home_id,
			"page_pos": Vector3.ZERO, "prev_pos": Vector3.ZERO, "target_pos": Vector3.ZERO, "yaw": bed_ry, "moving": false,
			"node": -1, "goal_node": -1, "goal_kind": "", "goal_key": "", "path": PackedVector3Array(), "pi": 0,
			"mode": "at", "need_path": false,
			"fed_min": -1, "meals": 0, "meal_until": -1, "meal_try": -1,
			"cargo": {}, "port": {}, "cart": -1, "worked_h": 0.0, "purse": "", "seat": "", "seat_pid": "",
		})
		if job == "carter":
			carters.append(i)
	metrics["loaded"] = true
	metrics["population"] = people.size()
	metrics["places"] = places_by_id.size()
	metrics["roles"] = roles_by_id.size()
	metrics["beds_total"] = beds.size()
	metrics["beds_assigned"] = assigned
	metrics["mat_sleepers"] = 0
	metrics["housed_out"] = housed_out

	setup_crowd(p_people_root)

	now_min = day * 1440 + int(floor(fposmod(hour, 24.0) * 60.0))
	for p_v: Variant in people:
		(p_v as Dictionary)["fed_min"] = now_min - 60 - int((p_v as Dictionary)["idx"]) % 120
	_snap_all()
	return true


## the drawn people, under `p_people_root` (none: a sim nobody sees). Apart from `setup`, which is plain data and may run on a
## worker (xanadu/xa_longsong_mount.gd): these are rigged figures, the main thread's
func setup_crowd(p_people_root: Node3D) -> void:
	if p_people_root == null:
		return
	crowd = KratorSimCrowdScript.new()
	crowd.name = "MonasteryCrowd"
	p_people_root.add_child(crowd)
	_configure_pool()


## a load in someone's arms when the clock skips: set down where it was going, what that has no room for where it came from
func _set_down(p: Dictionary) -> void:
	var cg: Dictionary = p["cargo"]
	var pt: Dictionary = p["port"]
	if econ != null and not pt.is_empty():
		for g: String in cg:
			var left := float(cg[g])
			for end: String in ["dst", "src"]:
				left -= float(econ.call("put", str(pt[end]), g, left))
			if left > 0.0:
				var stk: Dictionary = ((econ.get("depots") as Dictionary)[str(pt["src"])] as Dictionary)["stock"]
				stk[g] = float(stk.get(g, 0.0)) + left
	p["port"] = {}
	p["cargo"] = {}


## the econ this clock drives, and what it reads of the people
func bind_econ(p_econ: Node3D) -> void:
	econ = p_econ
	if econ == null:
		return
	econ.set("clock_min", float(now_min))
	econ.set("staff_fn", Callable(self, "staff_at"))
	econ.set("carter_fn", Callable(self, "carter_with"))
	econ.set("carried_fn", Callable(self, "carried"))
	econ.set("route_fn", Callable(self, "cart_route"))
	econ.set("open_fn", Callable(self, "open_ground"))
	# the bays the carts load at and the carts standing at them: on the open ground (the cart yard's line ran through the
	# caravanserai's stables, the printing house's bay was in its dispatch room)
	for dep_v: Variant in (econ.get("depots") as Dictionary).values():
		var dep: Dictionary = dep_v
		if str(dep.get("kind", "")) != "hall" and dep.get("bay") is Vector3:
			# (and one the open ground does not reach, as the caravanserai's court behind its gate room: at the cell nearest it
			# that the carts reach)
			var bay := open_ground(dep["bay"])
			var nb := _nearest_ward(bay, _main_comp)
			# (a bay's height is its terrace's: the econ's table gives every bay the lowest terrace's y -7.5)
			var ny := -1
			var bd2 := INF
			for ni3: int in ward_nodes:
				var dd := Vector2(node_pos[ni3].x - bay.x, node_pos[ni3].z - bay.z).length_squared()
				if dd < bd2:
					bd2 = dd
					ny = ni3
			if ny >= 0:
				bay.y = node_pos[ny].y
				nb = _nearest_ward(bay, _main_comp)
			if nb >= 0 and not _clear_leg(node_pos[nb], bay):
				bay = node_pos[nb]
			dep["bay"] = bay
	for ct_v: Variant in (econ.get("carts") as Array):
		var ct: Dictionary = ct_v
		ct["pos"] = open_ground(ct["pos"])
		if (ct.get("route", []) as Array).size() == 1:
			ct["route"] = [ct["pos"]]
	for ci in range(carters.size()):
		(people[carters[ci]] as Dictionary)["cart"] = ci
	# the stores held in the store furniture drawn in their rooms
	var room_pos := {}
	for n_v: Variant in (data.get("nodes", []) as Array):
		var n: Array = n_v
		if str(n[0]).begins_with("R:"):
			room_pos[str(n[0]).substr(2)] = Vector3(float(n[1]), float(n[2]), float(n[3]))
	econ.call("use_drawn_stores", data.get("containers", []), data.get("piece_sizes", {}), room_pos)
	var km: RefCounted = econ.get("kmoney")
	for p_v: Variant in people:
		var p: Dictionary = p_v
		if str(p["base_role"]) in MONASTIC:
			continue
		var acc := "purse:" + str(p["id"])
		km.call("account", {"id": acc, "owner": str(p["id"]), "kind": "household", "currency": "talent", "settlement": "longsong"})
		var savings := float(GUEST_PURSE.get(str(p["base_role"]), 3.0 if str(p["base_role"]) == "trader" else 0.6))
		km.call("mint", acc, int(round(savings * 100.0)), "opening")
		p["purse"] = acc


static func _group_for_role(base_role: String) -> String:
	if base_role in ["elder", "master", "keeper"]:
		return "elder"
	if base_role in ["warden", "operative"]:
		return "warden"
	if base_role in ["servant", "scholar", "artisan", "trader", "pilgrim", "festgoer", "caravan"]:
		return "town"
	return "monk"


# ---------------------------------------------------------------- the walk graph
func _build_graph() -> void:
	var nodes: Array = data.get("nodes", [])
	walk.astar.reserve_space(nodes.size())
	for i in range(nodes.size()):
		var n: Array = nodes[i]
		walk.add(Vector3(float(n[1]), float(n[2]), float(n[3])), str(n[4]) if n.size() > 4 else "")
	for e_v: Variant in (data.get("edges", []) as Array):
		var e: Array = e_v
		walk.link(int(e[0]), int(e[1]), str(e[2]) if e.size() > 2 else "walk")
	for bi_v: Variant in (data.get("blocked_nodes", []) as Array):
		walk.set_disabled(int(bi_v))
	_add_ramps()


## the ward's cart ramps (ov_monastery_ramps.gd): the ward cells under a ramp are shut, and each ramp's way is added to
## the graph, its foot joined to the lower terrace's cell nearest it and its top to the upper's (ids after the export's)
var ramp_nodes := PackedInt32Array()


func _add_ramps() -> void:
	var nodes: Array = data.get("nodes", [])
	for r: Array in Ramps.RAMPS:
		var f := Ramps.frame(r)
		var xa := float(f["x0"]) - 0.3
		var xb := float(f["x1"]) + 0.3
		for i in range(nodes.size()):
			var v := node_pos[i]
			if str((nodes[i] as Array)[4]) == "ward" and v.x > xa and v.x < xb and v.z > float(f["z0"]) - 0.3 and v.z < float(f["z2"]) and v.y < Ramps.deck_y(r, v.z) - 0.5:
				walk.set_disabled(i)
		var pts: Array = Ramps.points(r)
		var prev := -1
		for k in range(pts.size()):
			var id := -1
			var v2: Vector3 = pts[k]
			# (the foot and the cell above join the ward's cells; the rest are the ramp's own)
			if k == 0 or k == pts.size() - 1:
				id = _nearest_open_ward(v2)
			else:
				id = walk.add(v2, "ramp")
				ramp_nodes.append(id)
			if prev >= 0 and id >= 0 and prev != id:
				walk.link(prev, id)
			prev = id
	metrics["ramp_nodes"] = ramp_nodes.size()


func _nearest_open_ward(v: Vector3) -> int:
	var nodes: Array = data.get("nodes", [])
	var best := -1
	var bd := INF
	for i in range(nodes.size()):
		if str((nodes[i] as Array)[4]) != "ward" or node_blocked[i] == 1 or absf(node_pos[i].y - v.y) > 0.6:
			continue
		var d := Vector2(node_pos[i].x - v.x, node_pos[i].z - v.z).length_squared()
		if d < bd:
			bd = d
			best = i
	return best


## the carts' graph (2026-12-11; they drove a straight line through a midpoint, through the buildings): the ward's open
## ground only, its 4 m cells and the steps between the three terraces, none of it inside a room (the exporter's ward
## cells are the open ground's). A cart routes on it from the cell nearest where it is to the cell nearest its bay.
func _build_cart_graph() -> void:
	var nodes: Array = data.get("nodes", [])
	var is_ward := PackedByteArray()
	is_ward.resize(node_pos.size())
	for i in range(nodes.size()):
		if str((nodes[i] as Array)[4]) == "ward" and node_blocked[i] == 0:
			is_ward[i] = 1
			ward_nodes.append(i)
			cart_astar.add_point(i, node_pos[i])
	# (the steps between the terraces are the people's: a cart takes the ramps)
	for e_v: Variant in (data.get("edges", []) as Array):
		var e: Array = e_v
		var a := int(e[0])
		var b := int(e[1])
		if a != b and str(e[2]) != "stair" and is_ward[a] == 1 and is_ward[b] == 1 and not cart_astar.are_points_connected(a, b):
			cart_astar.connect_points(a, b, true)
	for rn: int in ramp_nodes:
		is_ward[rn] = 1
		ward_nodes.append(rn)
		cart_astar.add_point(rn, node_pos[rn])
	for rn2: int in ramp_nodes:
		for nb: int in astar.get_point_connections(rn2):
			if is_ward[nb] == 1 and not cart_astar.are_points_connected(rn2, nb):
				cart_astar.connect_points(rn2, nb, true)
	for s0: int in ward_nodes:
		if _ward_comp.has(s0):
			continue
		var st: Array = [s0]
		_ward_comp[s0] = s0
		while not st.is_empty():
			var u: int = st.pop_back()
			for nb2: int in cart_astar.get_point_connections(u):
				if not _ward_comp.has(nb2):
					_ward_comp[nb2] = s0
					st.append(nb2)
	var sizes := {}
	for k2: Variant in _ward_comp:
		sizes[_ward_comp[k2]] = int(sizes.get(_ward_comp[k2], 0)) + 1
	for c2: Variant in sizes:
		if _main_comp < 0 or int(sizes[c2]) > int(sizes[_main_comp]):
			_main_comp = int(c2)
	metrics["cart_graph"] = ward_nodes.size()


## `v` if it is out of doors, else the open ground (a ward cell) nearest it
func open_ground(v: Vector3) -> Vector3:
	if monastery == null or (monastery.call("room_at", monastery.call("to_world", v + Vector3(0.0, 0.6, 0.0)), 0.3) as Dictionary).is_empty():
		return v
	var best := v
	var bd := INF
	for ni: int in ward_nodes:
		var w := node_pos[ni]
		var d := Vector2(w.x - v.x, w.z - v.z).length_squared() + (w.y - v.y) * (w.y - v.y) * 4.0
		if d < bd and (monastery.call("room_at", monastery.call("to_world", w + Vector3(0.0, 0.6, 0.0)), 0.3) as Dictionary).is_empty():
			bd = d
			best = w
	return best


## a cart's way from `a` to `b` (page frame): from the open cell nearest `a` to the one nearest `b` that the same ground
## reaches (the caravanserai's court is behind its gate room: a cart for it unloads on the ground outside), [a, the cells
## between, b], the first and last legs kept only where they cross no room
func cart_route(a: Vector3, b: Vector3) -> Array:
	var na := _nearest_ward(a, -1)
	var nb := _nearest_ward(b, int(_ward_comp.get(na, -1)))
	var out: Array = []
	if na < 0 or nb < 0:
		return [a, b]
	if _clear_leg(a, node_pos[na]):
		out.append(a)
	var ids := cart_astar.get_id_path(na, nb)
	# (the straight runs kept to their ends: a point only where the way turns)
	for k in range(ids.size()):
		var v := node_pos[ids[k]]
		if k > 0 and k < ids.size() - 1:
			var d0 := (v - node_pos[ids[k - 1]]).normalized()
			var d1 := (node_pos[ids[k + 1]] - v).normalized()
			if d0.dot(d1) > 0.999:
				continue
		out.append(v)
	if _clear_leg(node_pos[nb], b):
		out.append(b)
	if out.size() == 1:
		out.append(out[0])
	return out


var _ward_comp := {}   # ward node -> its piece of the open ground (the carts' graph's connected parts)
var _main_comp := -1   # the largest piece: the lower ward's three terraces and their steps


func _nearest_ward(v: Vector3, comp: int) -> int:
	var best := -1
	var bd := INF
	for ni: int in ward_nodes:
		if comp >= 0 and int(_ward_comp.get(ni, -2)) != comp:
			continue
		var w := node_pos[ni]
		var d := Vector2(w.x - v.x, w.z - v.z).length_squared() + (w.y - v.y) * (w.y - v.y) * 4.0
		if d < bd:
			bd = d
			best = ni
	return best


## the straight way from p to q (page frame) crosses no room
func _clear_leg(p: Vector3, q: Vector3) -> bool:
	if monastery == null:
		return true
	var n := int(ceil(p.distance_to(q) / 1.0))
	for k in range(n + 1):
		var t := float(k) / float(maxi(1, n))
		if not (monastery.call("room_at", monastery.call("to_world", p.lerp(q, t) + Vector3(0.0, 0.6, 0.0)), 0.0) as Dictionary).is_empty():
			return false
	return true


## the converted rooms' new pieces (the exporter's `conversions`: bunks and cots where the homes lacked berths, bins and
## sacks where the stores lacked room) drawn in the case, on its floor, on the indoor layer
func _draw_conversions() -> void:
	var convs: Array = data.get("conversions", [])
	var mnode: Variant = monastery.get("node") if monastery != null else null
	if convs.is_empty() or not (mnode is Node3D):
		return
	var keys := {}
	for c_v: Variant in convs:
		for p_v: Variant in ((c_v as Dictionary)["pieces"] as Array):
			keys[str((p_v as Array)[0])] = true
	if not KitPiece.catalog_preload(keys.keys()):
		push_warning("ov_monastery_sim: the catalog props for the converted rooms did not load")
		return
	var holder := Node3D.new()
	holder.name = "ConvertedRooms"
	(mnode as Node3D).add_child(holder)
	var n := 0
	for c_v: Variant in convs:
		for p_v: Variant in ((c_v as Dictionary)["pieces"] as Array):
			var p: Array = p_v
			if KitPiece.place_catalog(holder, str(p[0]), Vector3(float(p[2]), float(p[3]), float(p[4])), float(p[5]), true) != null:
				n += 1
	metrics["converted_drawn"] = n


## the workshops' benches parted by the room they stand in (WORKSHOPS). Each was dealt the nearest free of all 600, so the
## printers stood in the carpenters' shop, 56 m from the presses' paper
func _split_workshops() -> void:
	var all: Array = (places_by_id["workshops"] as Dictionary)["spots"]
	for w: Array in WORKSHOPS:
		var spots := []
		var mid := Vector3.ZERO
		for r_v: Variant in ((monastery.get("imeta") as Dictionary).get("rooms", []) as Array):
			var r: Dictionary = r_v
			if not (r.get("box") is Array) or not (w[1] as Array).any(func(s: String) -> bool: return str(r["id"]).begins_with(s)):
				continue
			var b: Array = r["box"]
			for s: Array in all:
				if float(s[0]) > float(b[0]) and float(s[0]) < float(b[3]) and float(s[1]) > float(b[2]) and float(s[1]) < float(b[5]) \
						and float(s[2]) > float(b[1]) - 0.7 and float(s[2]) < float(b[4]):
					spots.append(s)
					mid += Vector3(float(s[0]), float(s[2]), float(s[1]))
		if spots.is_empty():
			push_warning("ov_monastery_sim: no bench in %s" % w[0])
			spots = all
			mid = Vector3(-147.7, -7.5, -138.0) * all.size()
		mid /= spots.size()
		places_by_id[w[0]] = {"id": w[0], "x": mid.x, "y": mid.y, "z": mid.z, "spots": spots}
		place_node[w[0]] = nearest_node(mid)
		metrics["benches_" + str(w[0])] = spots.size()


## the graph node nearest a point, a node on the same level (within 3 m) before any other
func nearest_node(v: Vector3) -> int:
	return walk.nearest_level(v, 3.0)


## the kora's way at an angle, on the ground it goes over (it was one height all round: under the rises, over the dips)
func _kora_at(a: float) -> Vector3:
	var v := Vector3(KORA_C.x + cos(a) * KORA_R.x, KORA_Y, KORA_C.y + sin(a) * KORA_R.y)
	var w: Vector3 = monastery.call("to_world", v)
	var h := float(monastery.call("terrain_h", w.x, w.z))
	if not is_nan(h):
		v.y = h - float(monastery.get("y"))
	return v


func _kora_entry(seed: int) -> Array:
	return _kora_nodes[posmod(seed, _kora_nodes.size())]


# ---------------------------------------------------------------- schedules and goals
func _schedule_key_for_day(role_rec: Dictionary, day: int) -> String:
	var week: Array = role_rec.get("week", [])
	if week.is_empty():
		return "day"
	return str(week[posmod(day, week.size())])


func _sched_act(p: Dictionary, day: int, hour_i: int) -> String:
	var rrec: Dictionary = roles_by_id.get(str(p["role"]), {})
	var scheds: Dictionary = rrec.get("scheds", {})
	var sched: Array = scheds.get(_schedule_key_for_day(rrec, day), scheds.get("day", []))
	var act := str(sched[hour_i]) if hour_i >= 0 and hour_i < sched.size() else "SLEEP"
	if act in SLEEP_ACTS and str(p["home"]) == "away":
		act = "AWAY"
	return act


func _spot(pid: String, idx: int) -> Array:
	var pl: Dictionary = places_by_id.get(pid, {})
	var spots: Array = pl.get("spots", [])
	var key := "%s|%d" % [pid, idx % maxi(1, spots.size())]
	var pos: Vector3
	if not spots.is_empty():
		var s: Array = spots[idx % spots.size()]
		pos = Vector3(float(s[0]), float(s[2]), float(s[1]))
		# (a spot dealt again, every spot already held: a step aside of it, within the metre the spots keep from walls)
		var share := idx / spots.size()
		if share > 0:
			var sa := float(share) * 2.39996
			pos += Vector3(cos(sa), 0.0, sin(sa)) * 0.65
	else:
		var ang := float(idx % 24) / 24.0 * TAU
		var r := 1.5 + float(idx % 5) * 0.9
		pos = Vector3(float(pl.get("x", 0.0)) + cos(ang) * r, float(pl.get("y", -7.5)), float(pl.get("z", -180.0)) + sin(ang) * r)
		key = "%s|r%d" % [pid, idx % 120]
	if not _spot_node.has(key):
		_spot_node[key] = nearest_node(pos)
	return [pos, int(_spot_node[key])]


## what a person is set on now: [kind, place id, position, node]
func _goal_for(p: Dictionary, act: String) -> Array:
	var idx := int(p["idx"])
	var job := str(p["job"])
	if act in SLEEP_ACTS:
		if bool(p["has_bed"]):
			return ["bed", str(p["home"]), p["bed_pos"], int(p["bed_node"])]
		act = "AWAY"
	if act == "AWAY":
		return ["away", "away", Vector3(float(idx % 9) - 4.0, -7.5, -190.0), int(place_node.get("away", 0))]
	if act == "KORA":
		var ke: Array = _kora_entry(int(p["seed"]))
		return ["kora", "kora", _kora_at(float(ke[0])), int(ke[1])]
	if act == "TURN_WHEEL":
		var wa := float(idx % 3) / 3.0 * TAU
		var wp := WHEEL_C + Vector3(cos(wa) * WHEEL_R, 0.0, sin(wa) * WHEEL_R)
		return ["wheel", "wheel", wp, nearest_node(wp)]
	if act == "STUDY_CELL" and bool(p["has_bed"]):
		return ["place", str(p["home"]), p["bed_pos"], int(p["bed_node"])]   # (his texts learnt in his cell, by his berth)
	var pid := ""
	if job == "cook" and act in WORK_ACTS:   # (the weeks his fellows farm too: the house eats every day)
		pid = "kitchens"
	elif act == "EAT":
		pid = _mess_for(p)
	elif act == "TEA" and not (str(p["base_role"]) in MONASTIC):
		pid = _lay_mess(p)
	else:
		pid = _place_for(p, act)
	if pid == "workshops":
		pid = str(WORKSHOPS[idx % WORKSHOPS.size()][0])
	return _place_goal(p, pid, act, "place")


## the timetable has a meal within the next MEAL_WAIT_H hours (the night's fast runs past MEAL_POL.hungry_min by the morning prayer:
## the monks keep the assembly and eat at the meal after it, not walk out of prayer to the refectory)
func _meal_soon(p: Dictionary) -> bool:
	var day := int(floor(now_min / 1440.0))
	var hi := int(floor(now_min / 60.0)) % 24
	for k in range(1, MEAL_WAIT_H + 1):
		var h := hi + k
		if _sched_act(p, day + h / 24, h % 24) == "EAT":
			return true
	return false


## today's timetable has a meal in it (EAT, or the lay's TEA)
func _fed_today(p: Dictionary) -> bool:
	var day := int(floor(now_min / 1440.0))
	for h in range(24):
		var a := _sched_act(p, day, h)
		if a == "EAT" or a == "TEA":
			return true
	return false


## where a monastic eats: the refectory on the rock, or the ward's mess in the kitchens for one down in the ward
## or, for one whose day is kept in a hall (prayer, debate, the archives), that hall's vats while they hold a meal
func _lay_mess(p: Dictionary) -> String:
	var here := str(p["place_id"])
	var at: Vector3 = p["page_pos"]
	if str(p["mode"]) == "at" and LAY_MESS.has(here) and _stall_has(here):
		return here
	var best := "tea"
	var bd := INF
	# the nearest by the walk, not the crow: from the workshops the orchard and the works stall were 0.6 m apart as the
	# crow flies, and the orchard is down the terraces (the artisans walked to it all evening and never ate)
	var from := nearest_node(at)
	for pl: String in LAY_MESS:
		if not places_by_id.has(pl) or not _stall_has(pl):
			continue
		var q: Dictionary = places_by_id[pl]
		var d: float = walk.walk_len(from, int(place_node.get(pl, -1)), at, Vector3(float(q["x"]), float(q["y"]), float(q["z"])))
		if d < bd:
			bd = d
			best = pl
	return best


func _stall_has(pl: String) -> bool:
	if econ == null:
		return pl == "tea"
	var stk: Dictionary = ((econ.get("depots") as Dictionary)[str(LAY_MESS[pl])] as Dictionary)["stock"]
	return float(stk.get("tsampa", 0.0)) >= float(Econ.MEAL["tsampa"])


## the store a diner in a hall is fed from: the hall's, or its nearest wing's (a floor counted three times its height)
func _hall_store(p: Dictionary, hall: String) -> String:
	var best := str(HALL_STORE[hall])
	if not WING_VATS.has(hall):
		return best
	var bd := INF
	for id: String in WING_VATS[hall]:
		var d: Vector3 = (((econ.get("depots") as Dictionary)[id] as Dictionary)["pos"] as Vector3) - (p["page_pos"] as Vector3)
		d.y *= 3.0
		if d.length_squared() < bd:
			bd = d.length_squared()
			best = id
	return best


func _mess_for(p: Dictionary) -> String:
	var hall := _day_hall(p)
	if hall != "" and econ != null:
		var stk: Dictionary = ((econ.get("depots") as Dictionary)[_hall_store(p, hall)] as Dictionary)["stock"]
		if float(stk.get("tsampa", 0.0)) >= float(Econ.MEAL["tsampa"]):
			return hall
	if (p["page_pos"] as Vector3).y < WARD_Y_MAX or _next_in_ward(p):
		return "kitchens"
	return "refectory"


## the next act today keeps him in the ward (the drill ground, the fields): he eats at its mess on the way down
func _next_in_ward(p: Dictionary) -> bool:
	var day := int(floor(now_min / 1440.0))
	for h in range(int(fposmod(now_min / 60.0, 24.0)), 24):
		var a := _sched_act(p, day, h)
		if a == "DRILL" or a == "FARM":
			return true
		if not (a in ["EAT", "MEAL", "TEA"]):
			return false
	return false


## the hall a monastic eats in now: the one he is at (the meal at the end of a watch or a morning), else the one his
## timetable next keeps him in today (the meal on the way there), else ""
func _day_hall(p: Dictionary) -> String:
	if not (str(p["base_role"]) in MONASTIC):
		return ""
	var here := str(p["place_id"])
	if str(p["mode"]) == "at" and HALL_STORE.has(here) and here != "refectory":
		return here
	var day := int(floor(now_min / 1440.0))
	for h in range(int(fposmod(now_min / 60.0, 24.0)), 24):
		var a := _sched_act(p, day, h)
		if HALL_MESS.has(a):
			return str(HALL_MESS[a][0])
		if a == "FARM":
			return _place_for(p, "FARM")   # (the field he is set to: the gardens' or the orchard's arks)
	return ""


## a goal at a place: a seat of its room when the act is sat for and one is free (or already its own), else a standing
## spot (a diner fed in the last FED_MIN minutes stands, leaving the seat to the next)
func _place_goal(p: Dictionary, pid: String, act: String, kind: String) -> Array:
	var S: RefCounted = place_seats.get(pid, null)
	var purpose := str(SIT_FOR.get(act, ""))
	if S != null and purpose != "":
		var eaten := purpose == "eat" and KTownNeeds.since_fed(MEAL_POL, p, now_min) < FED_MIN and int(p["meal_until"]) <= now_min
		if not eaten:
			var sid := str(p["seat"]) if str(p["seat_pid"]) == pid else ""
			if sid == "" and int(seat_free.get(pid, 0)) > 0:
				var near: Vector3 = _spot(pid, _my_spot(p, pid))[0]
				sid = str(S.call("find", purpose, near, "", 400.0))
				if sid != "":
					_take_seat(p, pid, sid)
			if sid != "":
				var at: Vector3 = S.call("stand_spot", sid)
				var key := "seat|%s|%s" % [pid, sid]
				if not _spot_node.has(key):
					_spot_node[key] = nearest_node(at)
				return [kind, pid, at, int(_spot_node[key]), sid]
	var sp: Array = _spot(pid, _my_spot(p, pid))
	return [kind, pid, sp[0], int(sp[1])]


## a person's standing spot at a place: dealt in turn as it comes there (a spot is shared only once every spot is held),
## kept while it stays
func _my_spot(p: Dictionary, pid: String) -> int:
	if str(p.get("spot_pid", "")) != pid:
		_leave_spot(p)
		p["spot_pid"] = pid
		var spots: Array = (places_by_id.get(pid, {}) as Dictionary).get("spots", [])
		# the nearest spot held least, from where she is (her own floor first): the place's spots spread over its
		# floors and wings, and at the drawn pace the far end of the library is half an hour on from the near one; the
		# first free share of that spot (a share past the first is stepped aside by _spot)
		var got: Array = places_reg.spot_claim(pid, spots, p.get("page_pos", Vector3.ZERO))
		p["spot_i"] = int(got[2])
		if int(got[0]) >= 0:
			p["spot_k"] = int(got[0])
			p["spot_sh"] = int(got[1])
	return int(p["spot_i"])


## gives up the spot held at its place (gone elsewhere)
func _leave_spot(p: Dictionary) -> void:
	places_reg.spot_leave(str(p.get("spot_pid", "")), int(p.get("spot_k", -1)), int(p.get("spot_sh", 0)))
	p["spot_k"] = -1
	p["spot_pid"] = ""


func _take_seat(p: Dictionary, pid: String, sid: String) -> void:
	_free_seat(p)
	if bool((place_seats[pid] as RefCounted).call("claim", sid, str(p["id"]))):
		p["seat"] = sid
		p["seat_pid"] = pid
		seat_free[pid] = int(seat_free[pid]) - 1


func _free_seat(p: Dictionary) -> void:
	if str(p["seat"]) == "":
		return
	var pid := str(p["seat_pid"])
	(place_seats[pid] as RefCounted).call("release", str(p["id"]))
	seat_free[pid] = int(seat_free[pid]) + 1
	p["seat"] = ""
	p["seat_pid"] = ""


## each place's room's seats and tables (the exporter's `seats`, sized from the catalog: `piece_sizes`), cut into
## sitters' places by krator/kseats.gd (a row of cushions is sat cross-legged, four to a row)
func _build_seats() -> void:
	var nodes: Array = data.get("nodes", [])
	var room_place := {}
	for pid: String in places_by_id:
		var dn: Variant = ((places_by_id[pid] as Dictionary).get("door", {}) as Dictionary).get("node", null)
		if dn == null or int(dn) < 0 or int(dn) >= nodes.size():
			continue
		var nid := str((nodes[int(dn)] as Array)[0])
		if nid.begins_with("R:"):
			room_place[nid.substr(2)] = pid
	var sizes: Dictionary = data.get("piece_sizes", {})
	for s_v: Variant in (data.get("seats", []) as Array):
		var s: Array = s_v
		var rid := str(s[0])
		if not room_place.has(rid):
			continue
		var key := str(s[1])
		var dl: Array = sizes.get(key, [])
		var dm: Variant = dl[clampi(int(s[2]), 0, dl.size() - 1)] if not dl.is_empty() else null
		if dm == null and not dl.is_empty():
			dm = dl[0]
		if dm == null:
			continue
		var pid: String = room_place[rid]
		if not place_seats.has(pid):
			place_seats[pid] = KSeats.new()
		var d3 := Vector3(float(dm[0]), float(dm[1]), float(dm[2]))
		# (a row of cushions is a seat by what it is, though its key names none of kseats' seat words; its top the cushions')
		var cushion := key.ends_with("cushion")
		(place_seats[pid] as RefCounted).call("add_piece", key + "_seat" if cushion else key, Vector3(float(s[3]), float(s[4]), float(s[5])),
			float(s[6]), d3, rid, d3.y if cushion else NAN)
	var total := 0
	for pid1: String in place_seats.keys():
		if ((place_seats[pid1] as RefCounted).get("seats") as Array).is_empty():
			place_seats.erase(pid1)      # (tables and nothing to sit on: stood at)
	for pid2: String in place_seats:
		var S: RefCounted = place_seats[pid2]
		S.call("link")
		seat_free[pid2] = (S.get("seats") as Array).size()
		total += int(seat_free[pid2])
	metrics["seats"] = total


## the place for an act: the person's own while it is there, else its turn of the places for it, the first with room under
## its cap (the least loaded when all are full)
func _place_for(p: Dictionary, act: String) -> String:
	var cands: Array = places_by_act.get(act, [])
	if cands.is_empty():
		return str(p["home"])
	var cur := str(p["place_id"])
	for c_v: Variant in cands:
		if str((c_v as Dictionary)["id"]) == cur:
			return cur
	# a works short of its crew first (Econ.CREW: the gardens and the orchard both farmed, not only the nearer), nearest
	var crew_best := ""
	var crew_d := INF
	var at0: Vector3 = p.get("page_pos", Vector3.ZERO)
	for c_v0: Variant in cands:
		var pl0: Dictionary = c_v0
		var id0 := str(pl0["id"])
		if float(place_load.get(id0, 0)) < float(Econ.CREW.get(id0, 0.0)):
			var d0: float = Vector3(float(pl0.get("x", 0.0)), float(pl0.get("y", 0.0)), float(pl0.get("z", 0.0))).distance_to(at0)
			if d0 < crew_d:
				crew_d = d0
				crew_best = id0
	if crew_best != "":
		return crew_best
	# the nearest place with room, from where she is (at the drawn pace a hall across the house is an hour's walk: it was
	# dealt in turn by her index, near or far); all full, the least full (ktown_places.gd)
	return places_reg.nearest_with_room(cands, p.get("page_pos", Vector3.ZERO))


func _set_goal(p: Dictionary, g: Array, doing: String) -> void:
	if doing in ["EAT", "MEAL", "TEA"] and not (str(p["doing"]) in ["EAT", "MEAL", "TEA"]):
		p["meal_set"] = now_min
	p["doing"] = doing
	if str(g[1]) != str(p.get("load_pid", "")):
		if str(p.get("load_pid", "")) != "":
			place_load[str(p["load_pid"])] = int(place_load.get(str(p["load_pid"]), 1)) - 1
		p["load_pid"] = str(g[1])
		place_load[str(g[1])] = int(place_load.get(str(g[1]), 0)) + 1
	var key := "%s|%s|%s" % [g[0], g[1], str(g[2])]
	if g.size() < 5:
		_free_seat(p)
	if str(g[1]) != str(p.get("spot_pid", "")):
		_leave_spot(p)      # (gone elsewhere: coming back, it is dealt a spot again)
	if key == str(p["goal_key"]):
		return
	p["goal_key"] = key
	p["goal_kind"] = str(g[0])
	p["place_id"] = str(g[1])
	p["target_pos"] = g[2]
	p["goal_node"] = int(g[3])
	if str(p["mode"]) == "ride":
		_release_cart(p)
	# off the kora by the kora: a pilgrim far round the rock walks the ring (the shorter way) to the way in nearest where
	# it goes, not over the rock (one ending the round on the far side climbed the rock for three hours to its supper)
	if str(p["mode"]) == "kora" and str(g[0]) != "kora":
		var tgt: Vector3 = g[2]
		var ea := 0.0
		var ed := INF
		for kn: Variant in _kora_nodes:
			var ka := float((kn as Array)[0])
			var kd := _kora_at(ka).distance_to(tgt)
			if kd < ed:
				ed = kd
				ea = ka
		p["kora_exit"] = ea
		p["need_path"] = false
		p["path"] = PackedVector3Array()
		p["pi"] = 0
		return
	p.erase("kora_exit")
	p["mode"] = "walk"
	p["need_path"] = true
	p["path"] = PackedVector3Array()
	p["pi"] = 0
	_path_queue.append(int(p["idx"]))


## the order Longsong's chain asks its steps in (KTownTask.ORDER with the house's own: a meal under way or on the way
## holds before all; a porter's load or a carter's run under way is finished before the night or a meal; the porters'
## and carters' work; the kora and the wheel; the rest of the timetable is the fallback)
const TASK_ORDER := ["hold", "load", "night", "eat", "porter", "carter", "kora", "wheel"]
var _task_chain: Dictionary = {}
var _meal_hooks: Dictionary = {}


## Longsong's chain of choice (KTownTask): each step a gate and the house's policy for it. Every policy sets its goal
## itself (`_set_goal`: a place, a seat or spot, a berth, the ring) and answers KTownTask.done()
func _build_task_chain() -> void:
	_meal_hooks = {"meal_soon": _meal_soon, "fed_today": _fed_today}
	_task_chain = KTownTask.chain({
		# a meal under way holds; so does the way to one, until fed (or the policy's hold_min on). The lay's tea is their
		# meal: a pilgrim far round the kora when it falls keeps on to the stall past the hour, not to bed unfed
		"hold": KTownTask.step(_meal_held, func(_c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.done()),
		# a porter or carter mid-load finishes it first
		"load": KTownTask.step(func(_c: Dictionary, t: Dictionary) -> bool: return bool(t["busy"]), _task_load),
		# asleep or away: the timetable's berth (no hunger wakes a sleeper)
		"night": KTownTask.step(func(_c: Dictionary, t: Dictionary) -> bool: return not bool(t["awake"]), _task_timetable),
		"eat": KTownTask.meal_step(MEAL_POL, _task_meal, _meal_hooks),
		"porter": KTownTask.step(func(c: Dictionary, t: Dictionary) -> bool:
				return str(c["job"]) == "porter" and str(t["act"]) in WORK_ACTS, _task_load),
		"carter": KTownTask.step(func(c: Dictionary, t: Dictionary) -> bool:
				return str(c["job"]) == "carter" and str(t["act"]) in WORK_ACTS, _task_load),
		"kora": KTownTask.step(func(_c: Dictionary, t: Dictionary) -> bool: return str(t["act"]) == "KORA", _task_timetable),
		"wheel": KTownTask.step(func(_c: Dictionary, t: Dictionary) -> bool: return str(t["act"]) == "TURN_WHEEL", _task_timetable),
	}, TASK_ORDER, _task_timetable)


## a person's goal from its schedule, its needs and its job, now (the chain: _build_task_chain)
func _decide(p: Dictionary) -> void:
	if _task_chain.is_empty():
		_build_task_chain()
	var act := str(p["activity"])
	var ctx := {"now": float(now_min), "act": act, "lay": not (str(p["base_role"]) in MONASTIC),
		"awake": not (act in SLEEP_ACTS) and act != "AWAY",
		"busy": not (p["port"] as Dictionary).is_empty() or str(p["mode"]) == "ride" and _cart_busy(int(p["cart"]))}
	KTownTask.choose(_task_chain, p, ctx)


## a meal under way, or the walk to one not yet fed and not past the policy's hold
func _meal_held(p: Dictionary, t: Dictionary) -> bool:
	if int(p["meal_until"]) > now_min:
		return true
	var meal_walk := str(p["doing"]) in ["EAT", "MEAL"] or bool(t["lay"]) and str(p["doing"]) == "TEA"
	var set_at := int(p.get("meal_set", now_min))
	return meal_walk and int(p["fed_min"]) < set_at and now_min - set_at < int(MEAL_POL["hold_min"])


## the eat step's policy: to the nearest mess with food (the lay's tea house or stall, a monastic's hall, the ward's
## mess or the refectory)
func _task_meal(p: Dictionary, t: Dictionary) -> Dictionary:
	var mp := _lay_mess(p) if bool(t["lay"]) else _mess_for(p)
	_set_goal(p, _place_goal(p, mp, "MEAL", "meal"), "MEAL")
	return KTownTask.done()


## a porter's or carter's work (a load under way, or the next)
func _task_load(p: Dictionary, _t: Dictionary) -> Dictionary:
	if str(p["job"]) == "porter":
		_porter_decide(p)
	else:
		_carter_decide(p)
	return KTownTask.done()


## the timetable's act now: its place, berth, ring or wheel (the fallback)
func _task_timetable(p: Dictionary, t: Dictionary) -> Dictionary:
	if str(p["goal_kind"]) == "meal" and str(p["mode"]) == "at" and int(p["meal_until"]) <= now_min:
		p["goal_key"] = ""
	_set_goal(p, _goal_for(p, str(t["act"])), str(t["act"]))
	return KTownTask.done()


# ---------------------------------------------------------------- the porters and carters
func _porter_decide(p: Dictionary) -> void:
	var pt: Dictionary = p["port"]
	if not pt.is_empty():
		return   # a load under way: its goal stands until it arrives (_arrive)
	if econ == null:
		_set_goal(p, _goal_for(p, "WORK"), "WORK")
		return
	# the haul most wanted: the hall store furthest under its level, less what porters already carry to it
	var deps: Dictionary = econ.get("depots")
	var best: Array = KTownCarry.neediest(HAULS, func(id: String) -> Dictionary: return (deps[id] as Dictionary)["stock"], _on_the_way)
	if best.is_empty():
		var sp: Array = _spot("kitchens", _my_spot(p, "kitchens"))
		_set_goal(p, ["place", "kitchens", sp[0], int(sp[1])], "WORK")
		return
	p["port"] = {"state": "to_src", "src": best[0], "dst": best[1], "good": best[2], "kg": minf(PORTER_KG, float(best[3]))}
	var bay: Vector3 = (deps[best[0]] as Dictionary)["bay"]
	_set_goal(p, ["port", best[0], bay, nearest_node(bay)], "PORT")


func _on_the_way(dst: String, g: String) -> float:
	return KTownCarry.coming_in(people, dst, g, func(p: Dictionary) -> String: return str((p["port"] as Dictionary).get("dst", "")),
		func(p: Dictionary) -> Dictionary:
			var pt: Dictionary = p["port"]
			return {} if pt.is_empty() else {str(pt["good"]): float(pt["kg"])})


func _hall_target(dst: String) -> Vector3:
	# (a hall held in its drawn store furniture: at that store's room)
	if econ != null and (econ.get("depots") as Dictionary).has(dst) and int(((econ.get("depots") as Dictionary)[dst] as Dictionary).get("drawn", 0)) > 0:
		return ((econ.get("depots") as Dictionary)[dst] as Dictionary)["pos"]
	for wing: Array in WING_VATS.values():
		if dst in wing:
			return ((econ.get("depots") as Dictionary)[dst] as Dictionary)["pos"]
	for pl: String in HALL_STORE:
		if str(HALL_STORE[pl]) == dst:
			return node_pos[int(place_node[pl])]
	for pl2: String in LAY_MESS:
		if str(LAY_MESS[pl2]) == dst:
			return node_pos[int(place_node[pl2])]
	return node_pos[int(place_node["assembly"])]


func _port_arrive(p: Dictionary) -> void:
	var pt: Dictionary = p["port"]
	var g := str(pt["good"])
	var cg: Dictionary = p["cargo"]
	match str(pt["state"]):
		"to_src":
			# (a porter loading at the kitchens takes his meal there, at the staff's mess: the hauls keep him from the tea
			# house at noon and evening)
			if str(pt["src"]) == "refectory" and KTownNeeds.since_fed(MEAL_POL, p, now_min) >= PORTER_MEAL_H * 60:
				_eat(p, "refectory", false)
				if int(p["meal_until"]) > now_min:
					return   # (he eats it there, and loads when it is eaten: _at)
			var got: float = float(econ.call("take", str(pt["src"]), g, float(pt["kg"])))
			if got <= 1e-6:
				p["port"] = {}
				p["goal_key"] = ""
				return
			cg[g] = float(cg.get(g, 0.0)) + got
			pt["kg"] = got
			pt["state"] = "to_dst"
			var hp := _hall_target(str(pt["dst"]))
			_set_goal(p, ["port", str(pt["dst"]), hp, nearest_node(hp)], "PORT")
		"to_dst":
			var fit: float = float(econ.call("put", str(pt["dst"]), g, float(cg.get(g, 0.0))))
			cg[g] = float(cg.get(g, 0.0)) - fit
			metrics["porter_trips"] = int(metrics["porter_trips"]) + 1
			if float(cg[g]) > 1e-6:
				pt["state"] = "back"
				var bay: Vector3 = ((econ.get("depots") as Dictionary)[str(pt["src"])] as Dictionary)["bay"]
				_set_goal(p, ["port", str(pt["src"]), bay, nearest_node(bay)], "PORT")
			else:
				cg.erase(g)
				p["port"] = {}
				p["goal_key"] = ""
		"back":
			var fit2: float = float(econ.call("put", str(pt["src"]), g, float(cg.get(g, 0.0))))
			cg[g] = float(cg.get(g, 0.0)) - fit2
			if float(cg[g]) <= 1e-6:
				cg.erase(g)
				p["port"] = {}
				p["goal_key"] = ""


## what the porters carry now (counted in the econ's holdings)
func carried() -> Dictionary:
	var out := {}
	for p_v: Variant in people:
		var cg: Dictionary = (p_v as Dictionary)["cargo"]
		for g: Variant in cg:
			out[g] = float(out.get(g, 0.0)) + float(cg[g])
	return out


func _cart_busy(ci: int) -> bool:
	if econ == null or ci < 0:
		return false
	var ct: Dictionary = (econ.get("carts") as Array)[ci]
	return not (str(ct["state"]) in ["idle_serai", "idle_home"])


func _carter_decide(p: Dictionary) -> void:
	if econ == null or int(p["cart"]) < 0:
		_set_goal(p, _goal_for(p, "WORK"), "WORK")
		return
	if str(p["mode"]) == "ride":
		p["doing"] = "CART"
		return
	var ct: Dictionary = (econ.get("carts") as Array)[int(p["cart"])]
	var cp: Vector3 = ct["pos"]
	if str(p["goal_kind"]) == "cart" and (p["target_pos"] as Vector3).distance_to(cp) < 1.0:
		return
	_set_goal(p, ["cart", "cart_%d" % int(p["cart"]), cp + Vector3(1.2, 0.0, 0.0), nearest_node(cp)], "CART")


func _release_cart(p: Dictionary) -> void:
	p["mode"] = "walk"


## the cart's carter is aboard (the econ dispatches a cart only then)
func carter_with(ci: int) -> bool:
	if ci < 0 or ci >= carters.size():
		return false
	return str((people[carters[ci]] as Dictionary)["mode"]) == "ride"


# ---------------------------------------------------------------- the clock
func step(dt: float, day: int, hour: float, viewer_world: Vector3) -> void:
	if not bool(metrics["loaded"]):
		return
	var target := float(day) * 1440.0 + fposmod(hour, 24.0) * 60.0
	if target - float(now_min) > float(MAX_CATCHUP_MIN) or target < float(now_min) - 1.0:
		var back := target < float(now_min)
		now_min = int(floor(target))
		if back and econ != null:
			# the clock set back (a test, a loaded save): the economy's clock goes with it, its stock as it stands
			econ.set("clock_min", float(now_min))
			econ.set("_next_hour_min", -1.0)
		metrics["skips"] = int(metrics["skips"]) + 1
		_snap_all()
		if econ != null:
			econ.call("advance_to", float(now_min))
		if crowd != null and crowd.has_method("flush_spawns"):
			crowd.call("flush_spawns")
	while float(now_min + 1) <= target:
		_tick()
	_frac = clampf(target - float(now_min), 0.0, 1.0)

	_acc_embody += dt
	if _acc_embody >= EMBODY_EVERY:
		_acc_embody = 0.0
		_reassign_embodied(viewer_world)
	_push_crowd_poses(dt, viewer_world)


## everyone where they would be now (the start, a skip): at their goal, nobody mid-walk
func _snap_all() -> void:
	var day := int(floor(now_min / 1440.0))
	var hi := int(floor(now_min / 60.0)) % 24
	_last_day = day
	_last_hour = hi
	_path_queue.clear()
	places_reg.spots_clear()
	for p_s: Variant in people:
		(p_s as Dictionary)["spot_pid"] = ""
		(p_s as Dictionary)["spot_k"] = -1
	place_load.clear()
	for p_v: Variant in people:
		var p: Dictionary = p_v
		_set_down(p)
		p["meal_until"] = -1
		_free_seat(p)
		p["load_pid"] = ""
		p["activity"] = _sched_act(p, day, hi)
		var job := str(p["job"])
		var act := str(p["activity"])
		var g: Array = _goal_for(p, "WORK" if job in ["porter", "carter"] and act in WORK_ACTS else act)
		p["goal_key"] = "%s|%s|%s" % [g[0], g[1], str(g[2])]
		p["load_pid"] = str(g[1])
		place_load[str(g[1])] = int(place_load.get(str(g[1]), 0)) + 1
		p["goal_kind"] = str(g[0])
		p["place_id"] = str(g[1])
		p["target_pos"] = g[2]
		p["goal_node"] = int(g[3])
		p["page_pos"] = g[2]
		p["prev_pos"] = g[2]
		p["node"] = int(g[3])
		p["path"] = PackedVector3Array()
		p["need_path"] = false
		p["doing"] = act
		_arrive(p)
	_count_wheel()


func _tick() -> void:
	now_min += 1
	var day := int(floor(now_min / 1440.0))
	var hi := int(floor(now_min / 60.0)) % 24
	if day != _last_day:
		_day_close()
	if hi != _last_hour or day != _last_day:
		_last_hour = hi
		_last_day = day
		for p_v: Variant in people:
			(p_v as Dictionary)["activity"] = _sched_act(p_v as Dictionary, day, hi)
	for p_v2: Variant in people:
		var p: Dictionary = p_v2
		p["prev_pos"] = p["page_pos"]
		_decide(p)
	_paths()
	var walking := 0
	var praying := 0
	_staff = {}
	for p_v3: Variant in people:
		var p3: Dictionary = p_v3
		var md := str(p3["mode"])
		if md == "walk":
			walking += 1
			_walk(p3)
		elif md == "kora":
			if p3.has("kora_exit"):
				walking += 1
			_kora_step(p3)
		elif md == "wheel":
			_wheel_step(p3)
		elif md == "ride":
			_ride_step(p3)
		elif md == "at":
			_at(p3)
			if str(p3["doing"]) == "PRAY" and str(p3["place_id"]) == "assembly":
				praying += 1
		_count_staff(p3)
		if str(p3["doing"]) in WORK_ACTS or str(p3["doing"]) in ["PORT", "CART"]:
			p3["worked_h"] = float(p3["worked_h"]) + 1.0 / 60.0
	metrics["walking"] = walking
	_count_wheel()
	if econ != null:
		if praying > 0:
			econ.call("burn_for_prayer", float(praying) / 60.0)
		econ.call("advance_to", float(now_min))


func _paths() -> void:
	var n := 0
	while not _path_queue.is_empty() and n < PATHS_PER_TICK:
		var p: Dictionary = people[int(_path_queue.pop_front())]
		if not bool(p["need_path"]):
			continue
		n += 1
		p["need_path"] = false
		var from := int(p["node"])
		if from < 0:
			from = nearest_node(p["page_pos"] as Vector3)
		var ids: PackedInt32Array = walk.route_ids(from, int(p["goal_node"]))
		metrics["paths"] = int(metrics["paths"]) + 1
		var pts := PackedVector3Array()
		if ids.is_empty() and from != int(p["goal_node"]):
			metrics["path_fail"] = int(metrics["path_fail"]) + 1
		for id: int in ids:
			pts.append(node_pos[id])
		pts.append(p["target_pos"] as Vector3)
		p["path"] = pts
		var ids64 := PackedInt64Array()
		for k: int in ids:
			ids64.append(k)
		p["ids"] = ids64
		p["pi"] = 0


func _walk(p: Dictionary) -> void:
	if bool(p["need_path"]):
		return
	var pts: PackedVector3Array = p["path"]
	var ids: PackedInt64Array = p.get("ids", PackedInt64Array())
	var pi := int(p["pi"])
	var pos: Vector3 = p["page_pos"]
	var budget := WALK_M_MIN
	while pi < pts.size() and budget > 0.0:
		var to := pts[pi]
		var d := pos.distance_to(to)
		if d <= budget:
			budget -= d
			if d > 1e-4:
				p["yaw"] = atan2(to.x - pos.x, to.z - pos.z)
			pos = to
			if pi < ids.size():
				p["node"] = int(ids[pi])
			pi += 1
		else:
			var dir := (to - pos) / d
			pos += dir * budget
			p["yaw"] = atan2(dir.x, dir.z)
			budget = 0.0
	p["page_pos"] = pos
	p["pi"] = pi
	p["moving"] = true
	if pi >= pts.size():
		p["node"] = int(p["goal_node"])
		_arrive(p)


func _arrive(p: Dictionary) -> void:
	p["moving"] = false
	match str(p["goal_kind"]):
		"kora":
			p["mode"] = "kora"
			p["kora_a"] = float(_kora_entry(int(p["seed"]))[0])
		"wheel":
			p["mode"] = "wheel"
		"away":
			p["mode"] = "away"
		"cart":
			p["mode"] = "ride"
		"port":
			p["mode"] = "at"
			if econ != null and not (p["port"] as Dictionary).is_empty():
				_port_arrive(p)
		_:
			p["mode"] = "at"
			if str(p["goal_kind"]) == "bed":
				p["yaw"] = float(p["bed_ry"])


func _kora_step(p: Dictionary) -> void:
	var da := WALK_M_MIN / ((KORA_R.x + KORA_R.y) * 0.5)
	var a := float(p.get("kora_a", 0.0)) + da
	if p.has("kora_exit"):
		# on the way off the ring (a walk like any other, counted so in step): the shorter way round to the way in, then in
		var off := wrapf(float(p["kora_exit"]) - float(p.get("kora_a", 0.0)), -PI, PI)
		if absf(off) <= da:
			a = float(p["kora_exit"])
		else:
			a = float(p.get("kora_a", 0.0)) + signf(off) * da
	p["kora_a"] = a
	var v := _kora_at(a)
	p["yaw"] = atan2(v.x - (p["page_pos"] as Vector3).x, v.z - (p["page_pos"] as Vector3).z)
	p["page_pos"] = v
	p["moving"] = true
	# leaving the ring: from the node nearest where it walks now
	var k := int(round(fposmod(a, TAU) / TAU * float(_kora_nodes.size()))) % _kora_nodes.size()
	p["node"] = int(_kora_nodes[k][1])
	if p.has("kora_exit") and is_equal_approx(a, float(p["kora_exit"])):
		p.erase("kora_exit")
		p["mode"] = "walk"
		p["need_path"] = true
		_path_queue.append(int(p["idx"]))


func _wheel_step(p: Dictionary) -> void:
	var a := float(int(p["idx"]) % 3) / 3.0 * TAU + float(now_min) * 2.1
	p["page_pos"] = WHEEL_C + Vector3(cos(a) * WHEEL_R, 0.0, sin(a) * WHEEL_R)
	p["yaw"] = -a
	p["moving"] = true


func _ride_step(p: Dictionary) -> void:
	if econ == null or int(p["cart"]) < 0:
		p["mode"] = "at"
		return
	var ct: Dictionary = (econ.get("carts") as Array)[int(p["cart"])]
	var cp: Vector3 = ct["pos"]
	var yaw := float(ct["yaw"])
	p["page_pos"] = cp + Vector3(cos(yaw), 0.0, -sin(yaw)) * 1.2
	p["yaw"] = yaw
	p["moving"] = _cart_busy(int(p["cart"]))
	p["node"] = nearest_node(cp)
	var act := str(p["activity"])
	if not (act in WORK_ACTS) and not _cart_busy(int(p["cart"])):
		p["mode"] = "at"
		p["goal_key"] = ""


## at its place: the meal, the tea house, the hours worked
func _at(p: Dictionary) -> void:
	# a porter's meal at the kitchens eaten: the load he came for
	if str(p["goal_kind"]) == "port":
		if econ != null and str((p["port"] as Dictionary).get("state", "")) == "to_src" and int(p["meal_until"]) <= now_min:
			_port_arrive(p)
		return
	var pid := str(p["place_id"])
	var doing := str(p["doing"])
	var since := KTownNeeds.since_fed(MEAL_POL, p, now_min)
	if now_min - int(p["meal_try"]) < 30:
		pass
	elif pid == "refectory" and (doing == "EAT" or doing == "MEAL") and since >= FED_MIN:
		# (at the tables: one waiting for a seat stands and waits)
		if not place_seats.has(pid) or str(p["seat"]) != "":
			_eat(p, "refectory_hall", false)
	elif LAY_MESS.has(pid) and not (str(p["base_role"]) in MONASTIC) and (doing == "MEAL" or doing == "TEA" and since >= TEA_MEAL_AFTER_H * 60.0):
		_eat(p, str(LAY_MESS[pid]), true)   # (bought at the tea house or a stall)
	elif HALL_STORE.has(pid) and pid != "refectory" and (doing == "EAT" or doing == "MEAL") and since >= FED_MIN:
		_eat(p, _hall_store(p, pid), false)   # (the hall's vats: eaten at his place in the hall)
	elif pid == "kitchens" and (doing == "EAT" or doing == "MEAL") and since >= FED_MIN:
		_eat(p, "refectory", false)   # (the ward's mess: the kitchens' own store)


## a meal not had, and why: the store it was wanted from run dry, or no money to pay for it
func _short_at(why: String) -> void:
	metrics["meals_short"] = int(metrics["meals_short"]) + 1
	var sa: Dictionary = metrics.get("short_at", {})
	sa[why] = int(sa.get(why, 0)) + 1
	metrics["short_at"] = sa
	var sd: Dictionary = metrics.get("short_day", {})
	var dk := "%d %s" % [int(now_min) / 1440, why]
	sd[dk] = int(sd.get(dk, 0)) + 1
	metrics["short_day"] = sd


func _eat(p: Dictionary, store: String, pays: bool) -> void:
	p[str(MEAL_POL["try_key"])] = now_min
	if econ == null:
		KTownNeeds.fed(MEAL_POL, p, now_min)
		return
	var km: RefCounted = econ.get("kmoney")
	var price := 0
	if pays:
		var pr: Dictionary = econ.get("prices")
		var t := 0.0
		for g: Variant in Econ.MEAL:
			t += float(Econ.MEAL[g]) * float(pr[g])
		price = maxi(1, int(round(t * TEA_MARKUP * 100.0)))
		if str(p["purse"]) == "" or int(km.call("balance", str(p["purse"]))) < price:
			_short_at("no money")
			return
	if not bool(econ.call("serve_meal", store)):
		_short_at(store)
		return
	if pays:
		km.call("pay", str(p["purse"]), "till:longsong_tea", price, "a meal")
	KTownNeeds.fed(MEAL_POL, p, now_min)
	p["meals"] = int(p["meals"]) + 1
	metrics["meals"] = int(metrics["meals"]) + 1
	p["meal_until"] = now_min + int(KGamePace.act_min("EAT"))   # (the one table's meal: RECONCILE.md decision 5)


func _count_staff(p: Dictionary) -> void:
	if str(p["mode"]) != "at":
		return
	var pid := str(p["place_id"])
	var doing := str(p["doing"])
	for dep: String in STAFF:
		var s: Array = STAFF[dep]
		if pid in (s[0] as Array) and doing in (s[1] as Array):
			_staff[dep] = int(_staff.get(dep, 0)) + 1


func _count_wheel() -> void:
	var k := 0
	for p_v: Variant in people:
		if str((p_v as Dictionary)["mode"]) == "wheel":
			k += 1
	metrics["keepers_at_wheel"] = k


## the people at work at an econ works now
func staff_at(dep: String) -> float:
	return float(_staff.get(dep, 0))


## the day's close: the lay paid for the hours they worked, the tea houses' takings to the treasury
func _day_close() -> void:
	if econ == null:
		return
	var km: RefCounted = econ.get("kmoney")
	var tre: String = Econ.TREASURY
	for p_v: Variant in people:
		var p: Dictionary = p_v
		if str(p["base_role"]) in WAGED and str(p["purse"]) != "" and float(p["worked_h"]) > 0.0:
			var w := int(round(KTownMoney.wage(minf(float(p["worked_h"]), 13.5), WAGE_T / WORK_DAY_H) * 100.0))
			var paid := int(km.call("pay", tre, str(p["purse"]), w, "wages"))
			metrics["wages_paid_t"] = float(metrics["wages_paid_t"]) + float(paid) / 100.0
		p["worked_h"] = 0.0
		var gp: float = float(GUEST_PURSE.get(str(p["base_role"]), 0.0))
		if gp > 0.0 and str(p["purse"]) != "":
			var bal := int(km.call("balance", str(p["purse"])))
			if bal < int(GUEST_LEAVES_AT * 100.0):
				km.call("mint", str(p["purse"]), int(round(gp * 100.0)) - bal, "a new guest's purse")
				metrics["guests_in"] = int(metrics.get("guests_in", 0)) + 1
	var till := int(km.call("balance", "till:longsong_tea"))
	if till > 0:
		km.call("pay", "till:longsong_tea", tre, till, "takings")
	(econ.get("money") as Dictionary)["treasury"] = float(km.call("balance", tre)) / 100.0


# ---------------------------------------------------------------- the 32 drawn
func _configure_pool() -> void:
	if crowd == null:
		return
	var specs: Array[Dictionary] = []
	# (the seeds are counted on the list: a lambda has its own copy of a local, and a count kept in one gave everybody one seed)
	var mk := func(id: String, ppl: String, tier: String, body: String, grp: String) -> Dictionary:
		return {
			"id": id, "people": ppl, "tier": tier, "body": body, "seed": 9100 + 41 * (specs.size() + 1), "group": grp,
			"schedules": {"day": [KratorSimCrowdScript._wp(Vector3(0.0, 2100.0, 0.0), 5.0)]}
		}
	# 16 monks/novices, 6 elders/keepers, 4 wardens, 6 townsfolk/pilgrims = 32 rigged characters (0 box NPCs)
	for i in range(16):
		var tier := "novice" if i % 4 == 0 else "monk"
		specs.append(mk.call("LsMonk_%02d" % i, "historians", tier, "mpfb_male" if i % 3 != 2 else "mpfb_female", "monk"))
	for i in range(6):
		var tier := "keeper" if i % 2 == 0 else "elder"
		specs.append(mk.call("LsElder_%02d" % i, "historians", tier, "mpfb_male" if i % 2 == 0 else "mpfb_female", "elder"))
	for i in range(4):
		specs.append(mk.call("LsWarden_%02d" % i, "historians", "warden", "mpfb_male" if i % 2 == 0 else "mpfb_female", "warden"))
	for i in range(6):
		specs.append(mk.call("LsTown_%02d" % i, "xanadu", "town", "mpfb_female" if i % 2 == 0 else "mpfb_male", "town"))
	crowd.set("spawn_specs", specs)
	crowd.set("external_sim_driven", true)
	crowd.set("spawn_batch_per_frame", 4)
	crowd.set("mid_mesh_dist", 20.0)
	crowd.set("far_mesh_dist", 42.0)
	for i in range(specs.size()):
		_slot_group[i] = str(specs[i]["group"])


## where a person is drawn now: between its last minute's place and this one's
func draw_pos(p: Dictionary) -> Vector3:
	return (p["prev_pos"] as Vector3).lerp(p["page_pos"] as Vector3, _frac)


## who somebody is (krator/sim/town/kperson.gd): one record for good; whichever figure he is given is dressed by it (KratorSimCrowd.stand_for).
## The figures used to go to the nearest in their order, each in its own clothes, and two monks who passed each other changed bodies
const KPerson := preload("res://krator/sim/town/kperson.gd")


func person(pi: int) -> Dictionary:
	var p: Dictionary = people[pi]
	return KPerson.of("longsong", {"id": str(p["id"]), "people": str(p["people"]), "tier": str(p["tier"]), "body": str(p["body"])})


func _look_of(who: String) -> Dictionary:
	return KPerson.look(person(int(who)))


func _reassign_embodied(viewer_world: Vector3) -> void:
	if crowd == null or monastery == null:
		return
	var vpage: Vector3 = monastery.call("to_page", viewer_world)
	var by_grp := {"monk": [], "elder": [], "warden": [], "town": []}
	var r2 := EMBODY_RADIUS * EMBODY_RADIUS
	for p_v: Variant in people:
		var p: Dictionary = p_v
		if str(p["mode"]) == "away":
			continue
		var pp: Vector3 = p["page_pos"]
		if absf(pp.y - vpage.y) > EMBODY_DY:
			continue
		var dx := pp.x - vpage.x
		var dz := pp.z - vpage.z
		var d2 := dx * dx + dz * dz
		# (one indoors beyond 15 m, at its place or abed, is out of sight from the street: ranked as if three times as far,
		# so the drawn bodies go to those walking out of doors first)
		if d2 > 225.0 and str(p["mode"]) == "at" and (str(p["goal_kind"]) == "bed" or bool((places_by_id.get(str(p["place_id"]), {}) as Dictionary).get("indoor", false))):
			d2 *= 9.0
		if d2 <= r2:
			(by_grp[str(p["group"])] as Array).append([sqrt(d2), str(p["idx"])])
	for g_k: String in by_grp.keys():
		(by_grp[g_k] as Array).sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var held := {}
	for slot_h: int in _slot_to_person:
		held[slot_h] = str(_slot_to_person[slot_h])
	var next_map := {}
	for g: String in by_grp:
		var slots: Array = range(POOL_SIZE).filter(func(i: int) -> bool: return str(_slot_group.get(i, "monk")) == g)
		var got: Dictionary = crowd.call("deal", held, by_grp[g], slots)
		for slot_i: int in got:
			next_map[slot_i] = int(got[slot_i])
	_slot_to_person = next_map
	metrics["embodied"] = _slot_to_person.size()


func _push_crowd_poses(dt: float, viewer_world: Vector3) -> void:
	if crowd == null or monastery == null:
		return
	var npcs_v: Variant = crowd.get("npcs")
	if not (npcs_v is Array):
		return
	var entries: Array = npcs_v
	var mry := float((monastery.get("M") as Dictionary).get("ry", 0.0))
	var bound := {}
	for i in range(entries.size()):
		if not _slot_to_person.has(i):
			continue
		var e: Dictionary = entries[i]
		var p: Dictionary = people[_slot_to_person[i]]
		e["exact_y"] = true
		e["world_pos"] = monastery.call("to_world", draw_pos(p))
		e["yaw"] = float(p["yaw"]) + mry
		e["moving"] = bool(p["moving"])
		e.erase("seat_h")
		e["goes_with"] = str(p["mode"]) == "ride"     # (a carter keeps at the side of his cart)
		var act := str(p["doing"])
		var sid := str(p["seat"])
		if sid != "" and str(p["mode"]) == "at" and str(p["place_id"]) == str(p["seat_pid"]) and not bool(p["moving"]):
			# sat: the figure's origin as the seat and its clip have it (krator/kseats.gd), cross-legged on the cushions
			var S: RefCounted = place_seats[str(p["seat_pid"])]
			var clip := str(S.call("clip_at", sid, str(SIT_FOR.get(act, "sit"))))
			e["world_pos"] = monastery.call("to_world", S.call("origin", sid, clip))
			e["yaw"] = float(S.call("facing", sid)) + mry
			e["seat_h"] = S.call("height", sid)
			e["moving"] = false
			e["idle_clip"] = clip
			bound[i] = str(p["idx"])
			continue
		if act == "DRILL" and _last_hour == 12:
			# Noon lightning-speed forms on the Drill Ground (LORE.md §6.15)
			e["idle_clip"] = "attack"
		else:
			# (sitting is on a seat: one with none stands where it waits, never sat on the bare floor)
			e["idle_clip"] = "sit" if act == "SLEEP" else "idle"
		bound[i] = str(p["idx"])
	crowd.call("step_external_pool", dt, viewer_world, crowd.call("stand_for", bound, _look_of))


func get_occupancy() -> Dictionary:
	var by_place := {}
	var by_act := {}
	for p_v: Variant in people:
		var p: Dictionary = p_v
		var pid := str(p["place_id"])
		var act := str(p["activity"])
		by_place[pid] = int(by_place.get(pid, 0)) + 1
		by_act[act] = int(by_act.get(act, 0)) + 1
	return {"by_place": by_place, "by_activity": by_act}


## a trader at work at the market now (the player can trade there only then)
func trader_at_market() -> bool:
	for p_v: Variant in people:
		var p: Dictionary = p_v
		if str(p["mode"]) == "at" and str(p["place_id"]) == "market" and str(p["doing"]) == "TRADE" and str(p["base_role"]) == "trader":
			return true
	return false

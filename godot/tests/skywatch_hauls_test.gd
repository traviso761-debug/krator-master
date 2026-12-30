extends SceneTree
## What the carts of Skywatch are sent for, a day and a night of it, headless: a cart stands on dry, level ground wherever it waits, loads or unloads,
## and in nobody else's place; it does not drive through the river, and nobody walks over the water to it; and it is sent only for goods that are
## there for it when it comes. (All of them were sent for the same almanacs at once, up to fifteen stood at the mesa's dock, the row of its bays ran
## on through the river, and the porters walked out over the water to unload them.) How they drive is skywatch_carts_test.gd's.
##   python tools/harness.py lock --lane auto --stall 60 --desc "Skywatch hauls" -- godot --headless --path godot --script res://tests/skywatch_hauls_test.gd

const Flora := preload("res://skywatch/sw_terrain_flora.gd")
const KCharLoadsTest := preload("res://tests/skywatch_loads_test.gd")
const DOCK := "sw_mesa_cliff_vault"
const YARD := "sw_serai_cart_yard"
const AT_ONCE := 4              # carts that come to one depot at the same time
const DAY := 44.0
const FROM := 6.0                # o'clock
const MINUTES := 1440
# metres:
const WHEELS := Vector2(0.8, 1.9)     # how far from a cart's middle its corners are, to the side and along,
const DRY := 0.3                 # how far over the water the ground under them is, at the least,
const LEVEL := 0.7               # and how much of it lies higher or lower than its middle, at the most
const APART := 3.0               # how near one another two carts stand, at the most
const BRIDGE := [5.6, 103.0, 167.0]   # the bridge: how far to either side of x 0, and from where to where along z
const ON_FOOT := 1.0             # how much of a way over the water nobody is asked about
# of the carts sent for goods, the share that finds none, at the most (somebody else may have taken them since)
const FOR_NOTHING := 0.15
const TO_AND_FRO := 3            # loads of one good that go from one depot to another and as many back again, at the most
const BROUGHT := 6               # loads brought to the dock in the day, at the least,
const CARRIED := 3               # and loads the porters carry in from the carts: they sleep through midday, and what comes then its drover unloads
const HANDS_FREE := 10           # minutes that a porter stands about at the dock while a load on a cart waits for hands, at the most

var fails := 0
var town: Node3D
var sim: Node3D
var land: Object
var wrong := {}                  # what is wrong -> [times, the first of them]


func ok(what: String, good: bool) -> void:
	if not good:
		fails += 1
	print(("PASS  " if good else "FAIL  ") + what)


func bad(what: String, how: String) -> void:
	if not wrong.has(what):
		wrong[what] = [0, how]
	wrong[what][0] += 1


func none(what: String) -> void:
	ok(what + ("" if not wrong.has(what) else " (%d times, the first: %s)" % wrong[what]), not wrong.has(what))


func _initialize() -> void:
	_run.call_deferred()


## how far the ground at a place lies over the river's water, if it is near the river at all; and the bridge carries whoever is on it
func _over_water(x: float, z: float) -> float:
	if absf(z - Flora.river_center_z(x)) > 30.0 or absf(x) < BRIDGE[0] and z > BRIDGE[1] and z < BRIDGE[2]:
		return INF
	return float(land.call("height_at", x, z)) - Flora.river_water_y(x)


## what is wrong with the ground a cart stands on, or ""
func _ground(at: Vector3, yaw: float) -> String:
	var along := Vector3(sin(yaw), 0.0, cos(yaw))
	var side := Vector3(cos(yaw), 0.0, -sin(yaw))
	for s: float in [0.0, -1.0, 1.0]:
		for l: float in [0.0, -1.0, 1.0]:
			var p := at + side * (s * WHEELS.x) + along * (l * WHEELS.y)
			if _over_water(p.x, p.z) < DRY:
				return "in the river"
			if absf(float(sim.call("_snap_vehicle_ground_y", Vector3(p.x, at.y, p.z))) - at.y) > LEVEL:
				return "on a slope"
	return ""


## metres of a way that lie over the river's water, away from the bridge
func _wet(pts: Array) -> float:
	var far := 0.0
	for k: int in range(pts.size() - 1):
		var a: Vector3 = pts[k]
		var b: Vector3 = pts[k + 1]
		var n := maxi(1, int(a.distance_to(b)))
		for i: int in n:
			var p := a.lerp(b, (i + 0.5) / n)
			if _over_water(p.x, p.z) < 0.0:
				far += a.distance_to(b) / n
	return far


static func _at(p: Vector3) -> String:
	return "%.0f, %.1f, %.0f" % [p.x, p.y, p.z]


func _run() -> void:
	if KratorSimCrowd.has_character_pieces():
		var other: Object = KCharLoadsTest.new()       # (a checkout may be without some of the clothes: who wants one goes without it)
		other.call("_go_without")
		other.free()
	town = (load("res://skywatch.tscn") as PackedScene).instantiate()
	root.add_child(town)
	town.set_process(false)
	town.set_physics_process(false)
	await process_frame
	sim = town.get("sim_layer")
	land = town.get("terrain_builder")
	sim.call("jump_to_clock", DAY, FROM)
	_bays()
	_through_a_day()
	print("skywatch_hauls_test: %s" % ("PASS" if fails == 0 else "FAIL %d" % fails))
	quit(1 if fails > 0 else 0)


## the bays that some carts are given that come to a depot at once, each depot that a cart drives to: where they would stand, and the way there from
## the road
func _bays() -> void:
	var carts: Array = sim.get("carts")
	var nav: Dictionary = sim.get("nav_nodes")
	var depots := 0
	var bays := 0
	for pid: String in (sim.get("places") as Dictionary).keys():
		# (nothing is brought to where a road leaves the valley, nor to a guard's post)
		if pid != YARD and not bool(sim.call("_cart_reaches", pid)) or str(sim.get("places")[pid]["kind"]) in ["port", "guardpost"]:
			continue
		depots += 1
		var had := carts.map(func(c: Dictionary) -> Dictionary: return c.duplicate())
		for c: Dictionary in carts:
			c.erase("bay_at")
			c.erase("bay_pid")
		var given := []
		for k: int in AT_ONCE:
			given.append(int(sim.call("_cart_bay", carts[k], pid)))
		for k: int in carts.size():
			(carts[k] as Dictionary).assign(had[k])
		for i: int in given:
			if given.count(i) > 1:
				bad("each cart has a bay to itself", "bay %d of %s" % [i, pid])
			bays += 1
			var at: Vector3 = (sim.call("_depot_dock_slot", pid, i) as Dictionary)["pos"]
			var way: Array = [(nav[str(sim.call("_bay_road_node", pid, i))] as Dictionary)["pos"]]
			way.append_array(sim.call("_bay_way", pid, i) as Array)
			way.append(at)
			var last: Vector3 = way[way.size() - 2]
			var how := _ground(at, atan2(at.x - last.x, at.z - last.z))
			if how != "":
				bad("every bay is on dry, level ground", "bay %d of %s, %s at %s" % [i, pid, how, _at(at)])
			if _wet(way) > 0.0:
				bad("and the way there from the road is dry", "bay %d of %s, over %.0f m of water" % [i, pid, _wet(way)])
	print("      %d depots that carts drive to, %d carts at once at each" % [depots, AT_ONCE])
	ok("there are depots to look at", depots > 10 and bays == depots * AT_ONCE)
	none("each cart has a bay to itself")
	none("every bay is on dry, level ground")
	none("and the way there from the road is dry")


func _through_a_day() -> void:
	var carts: Array = sim.get("carts")
	var cits: Array = sim.get("citizens")
	var was := {}                # cart -> [its state, where it was to go, and with what] a minute ago
	var set_off := {}            # citizen -> when he last set off
	var loads := {}              # "from > to: good" -> loads
	var stood := 0
	var walks := 0
	var fetched := 0
	var nothing := 0
	var most := 0
	var brought := 0
	var came := {}               # cart -> [minutes it stood at the dock with a porter free, loads carried in before it came]
	for minute: int in MINUTES:
		sim.call("step_minutes", 1.0)
		var standing: Array[Vector3] = []
		var at_dock := 0
		var carried := int((sim.get("metrics") as Dictionary).get("cart_loads_carried", 0))
		var hands := (sim.call("_porters") as Array).any(func(i: int) -> bool: return cits[i]["act"] == "WORK" and str(cits[i].get("porter_state", "")) == "rest" and not cits[i]["moving"])
		for k: int in carts.size():
			var ct: Dictionary = carts[k]
			var at: Vector3 = ct["pos"]
			var state := str(ct["state"])
			var before: Array = was.get(k, ["", "", ""])
			if str(before[0]) == "to_pickup" and state in ["idle", "to_dropoff"]:
				fetched += 1
				nothing += int(state == "idle")
			if state == "to_dropoff" and float(ct["qty"]) > 0.0 and (str(before[0]) != "to_dropoff" or str(before[1]) != str(ct["dst_id"])):
				var from_to := "%s > %s: %s" % [ct["src_id"], ct["dst_id"], ct["good"]]
				loads[from_to] = int(loads.get(from_to, 0)) + 1
			if state != "to_dropoff" and str(before[0]) == "to_dropoff" and str(before[1]) == DOCK:
				brought += 1
			if state == "unloading":
				if str(before[0]) != "unloading":
					came[k] = [0, carried]
				came[k][0] += int(hands)
			elif came.has(k):
				if carried == int(came[k][1]) and int(came[k][0]) > HANDS_FREE:
					bad("a load is carried in when there is a porter free for it", "%s stood %d minutes beside one" % [ct["id"], came[k][0]])
				came.erase(k)
			was[k] = [state, str(ct["dst_id"]), str(ct["good"])]
			var who := "%s at %02d:%02d, %s" % [ct["id"], int(fposmod(float(sim.get("sim_minute")) / 60.0, 24.0)), int(fposmod(float(sim.get("sim_minute")), 60.0)), _at(at)]
			if bool(ct["moving"]):
				if _over_water(at.x, at.z) < 0.0:
					bad("no cart drives through the river", who)
				continue
			stood += 1
			at_dock += int(ct.has("bay_at") and str(sim.call("_yard_of", str(ct.get("bay_pid", "")))) == DOCK and at.distance_to(ct["bay_at"]["pos"]) < 1.0)
			var how := _ground(at, float(ct["yaw"]))
			if how != "":
				bad("no cart stands in the river or on its bank", "%s %s" % [who, how])
			for other: Vector3 in standing:
				if other.distance_to(at) < APART:
					bad("nor in another's place", "%s, %.1f m from the next" % [who, other.distance_to(at)])
			standing.append(at)
		most = maxi(most, at_dock)
		for ci: int in cits.size():
			var c: Dictionary = cits[ci]
			var pts: Array = c.get("path_pts", [])
			if pts.size() < 2 or float(set_off.get(ci, -1.0)) == float(c["travel_start_min"]):
				continue
			set_off[ci] = float(c["travel_start_min"])
			walks += 1
			var wet := _wet(pts)
			if wet > ON_FOOT:
				bad("nobody walks over the river but by the bridge", "%s on the way to %s, %.0f m of it" % [c["role"], _at(pts[-1]), wet])
	print("      a day and a night: %d looks at a cart that stands, %d walks, at the most %d carts at the dock at once" % [stood, walks, most])
	# (at the one pace a cart is on the road nearly all day: they stand for one look in fifteen)
	ok("there was something to look at", stood > 1000 and walks > 5000)
	none("no cart stands in the river or on its bank")
	none("nor in another's place")
	ok("and no more at the mesa's dock than have a bay there", most <= int(sim.get_script().get_script_constant_map()["DOCK_BAYS"]))
	none("no cart drives through the river")
	none("nobody walks over the river but by the bridge")
	ok("a cart sent for goods finds them there (%d sent, %d for nothing)" % [fetched, nothing], fetched > 0 and nothing <= FOR_NOTHING * fetched)
	var fro := 0
	var said := ""
	for key: String in loads:
		var a := key.get_slice(" > ", 0)
		var b := key.get_slice(" > ", 1).get_slice(": ", 0)
		var back := mini(int(loads[key]), int(loads.get("%s > %s: %s" % [b, a, key.get_slice(": ", 1)], 0)))
		if back > fro:
			fro = back
			said = ": %d loads %s, and %d back" % [loads[key], key, loads["%s > %s: %s" % [b, a, key.get_slice(": ", 1)]]]
	ok("nothing is carted to and fro between two depots" + said, fro <= TO_AND_FRO)
	var in_hand := int((sim.get("metrics") as Dictionary).get("cart_loads_carried", 0))
	ok("and the dock gets what it wants: %d loads brought to it, and %d carried in from the carts by the porters" % [brought, in_hand], brought >= BROUGHT and in_hand >= CARRIED)
	none("a load is carried in when there is a porter free for it")

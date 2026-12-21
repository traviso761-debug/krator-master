extends Node
## M1 (HANDOFF-PACK-LESSONS-2026-12-16.md, the idea taken from the World Menagerie's props rows and rewritten here): the
## dressed street's groups shown or hidden by the hour, the weather and the season, a whole group at a time (each group's
## MultiMeshes are drawn once by XaFurnish.draw and never rebuilt), and the goods on its stalls drawn from the sim's stock.
##
## A group's id is its records' `when` (XaFurnish.STREET_ROWS, STALL): tokens joined by "|", every one must hold.
##   open:<lot id>  the sim's place for the lot is open (its `hours`; a lot the sim does not know: OPEN_DEFAULT)
##   night          NIGHT (a post's lantern hung at dusk and taken in at dawn; its lamp in the pool keeps the same hours)
##   dry, rain      the sim's weather (sim.climate.weather) is not, or is, one of RAIN_WEATHERS
##   hot, cold      the season's swing (KratorCatchBowlNetwork.season_c on the sky's day) over SEASON_C, or under -SEASON_C
##
## THE GOODS ARE THE SIM'S (godot/krator/CARGO.md): a stall's top shows one of its lot's shop goods (the place's `shop`
## list, from the record's seeded slot, the first with a cargo prop), as KratorItemCatalog.instantiate_cargo lays it:
## whole units of the stock the sim holds, as many as the top's bed takes (the rest stays in the shop: `packed`). It is
## redrawn every GOODS_EVERY seconds as the stock moves. A good with no cargo prop (pottery, mats) is left off and counted.

const RAIN_WEATHERS := ["rain", "storm", "drizzle", "monsoon", "thunder", "shower"]
const NIGHT := [18.0, 6.5]
const SEASON_C := 4.0
const OPEN_DEFAULT := [7.0, 21.0]
const INTERVAL := 1.0
const GOODS_EVERY := 10.0
const STALL_BED := Vector2(1.7, 0.85)

var groups := {}            # when -> [Node3D]
var goods: Array = []       # [{rec, node, good, of}]
var sky: Node = null        # the scene's sky (its hour and day)
var sim: Node = null        # the town's sim (its places' hours, shop goods and stock; its climate's weather)
var shown := {}             # when -> bool, at the last refresh
var stats := {"groups": 0, "goods": 0, "goods_drawn": 0, "goods_none": [], "goods_kg": 0.0}
var _t := 0.0
var _gt := 0.0


func add_group(when: String, n: Node3D) -> void:
	if not groups.has(when):
		groups[when] = []
	(groups[when] as Array).append(n)
	stats["groups"] = groups.size()


static func in_hours(h: float, a: float, b: float) -> bool:
	h = fposmod(h, 24.0)
	return (h >= a and h < b) if a <= b else (h >= a or h < b)


## true when every token of `when` holds in the state st ({hour, weather, season_c, hours: {lot id: [a, b]}})
static func holds(when: String, st: Dictionary) -> bool:
	if when == "":
		return true
	for tok: String in when.split("|", false):
		var ok := true
		if tok.begins_with("open:"):
			var hr: Array = (st.get("hours", {}) as Dictionary).get(tok.substr(5), OPEN_DEFAULT)
			ok = in_hours(float(st["hour"]), float(hr[0]), float(hr[1]))
		elif tok == "open":
			ok = in_hours(float(st["hour"]), OPEN_DEFAULT[0], OPEN_DEFAULT[1])
		elif tok == "night":
			ok = in_hours(float(st["hour"]), NIGHT[0], NIGHT[1])
		elif tok == "rain":
			ok = str(st.get("weather", "clear")) in RAIN_WEATHERS
		elif tok == "dry":
			ok = not (str(st.get("weather", "clear")) in RAIN_WEATHERS)
		elif tok == "hot":
			ok = float(st.get("season_c", 0.0)) > SEASON_C
		elif tok == "cold":
			ok = float(st.get("season_c", 0.0)) < -SEASON_C
		if not ok:
			return false
	return true


func state() -> Dictionary:
	var h := 12.0
	var day := 0.0
	if sky != null:
		h = float(sky.get("hour"))
		day = float(sky.get("day")) if sky.get("day") != null else 0.0
	var w := "clear"
	if sim != null and sim.get("climate") != null:
		w = str((sim.get("climate") as Object).get("weather"))
	var hours := {}
	if sim != null and sim.get("places") is Dictionary:
		var P: Dictionary = sim.get("places")
		for id: String in P.keys():
			hours[id] = (P[id] as Dictionary).get("hours", OPEN_DEFAULT)
	return {"hour": h, "weather": w, "season_c": KratorCatchBowlNetwork.season_c(day), "hours": hours}


func refresh() -> void:
	var st := state()
	for w: String in groups.keys():
		var vis := holds(w, st)
		shown[w] = vis
		for n_v: Variant in (groups[w] as Array):
			if is_instance_valid(n_v):
				(n_v as Node3D).visible = vis


## the stalls' goods (XaFurnish.plan_streets `goods`), each laid on its top under `parent` and joined to its group
func setup_goods(parent: Node3D, recs: Array) -> void:
	var cat := KratorItemCatalog.shared()
	for r_v: Variant in recs:
		var r: Dictionary = r_v
		stats["goods"] = int(stats["goods"]) + 1
		var of := str(r.get("goods_of", ""))
		var g := _good_for(of, int(r.get("slot", 0)))
		if g == "":
			(stats["goods_none"] as Array).append(of)
			continue
		var kg := _stock(of, g)
		var node := cat.instantiate_cargo(g, kg, "xanadu", {"bed": STALL_BED, "packed": true})
		node.position = Vector3(float(r["x"]), float(r["y"]), float(r["z"]))
		node.rotation.y = float(r["ry"])
		var w := str(r.get("when", ""))
		var holder := parent.get_node_or_null("XaStallGoods_" + w.validate_node_name()) as Node3D
		if holder == null:
			holder = Node3D.new()
			holder.name = "XaStallGoods_" + w.validate_node_name()
			parent.add_child(holder)
			add_group(w, holder)
		holder.add_child(node)
		goods.append({"rec": r, "node": node, "good": g, "of": of})
		stats["goods_drawn"] = int(stats["goods_drawn"]) + 1
		stats["goods_kg"] = float(stats["goods_kg"]) + minf(kg, float(node.get_meta("cargo_units", 0)) * float(node.get_meta("cargo_unit_kg", 0.0)))


## the slot's good among the place's shop goods: the first from the slot on that has a cargo prop
func _good_for(of: String, slot: int) -> String:
	if sim == null or not (sim.get("places") is Dictionary):
		return ""
	var p: Dictionary = (sim.get("places") as Dictionary).get(of, {})
	var shop: Array = p.get("shop", [])
	for i in range(shop.size()):
		var g := str(shop[(slot + i) % shop.size()])
		if KratorItemCatalog.good_prop_id(g) != "":
			return g
	return ""


func _stock(of: String, g: String) -> float:
	var p: Dictionary = (sim.get("places") as Dictionary).get(of, {})
	return float((p.get("stock", {}) as Dictionary).get(g, 0.0))


func _process(dt: float) -> void:
	_t -= dt
	if _t <= 0.0:
		_t = INTERVAL
		refresh()
	_gt -= dt
	if _gt <= 0.0:
		_gt = GOODS_EVERY
		var cat := KratorItemCatalog.shared()
		for e_v: Variant in goods:
			var e: Dictionary = e_v
			var n: Node3D = e["node"]
			if is_instance_valid(n) and n.is_visible_in_tree():
				cat.sync_cargo(n, _stock(str(e["of"]), str(e["good"])))

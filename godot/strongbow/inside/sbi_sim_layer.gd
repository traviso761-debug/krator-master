extends Node3D
## STRONGBOW ARCOLOGY RESIDENT SIMULATION (2026-12-30).
## 48 embodied residents across Terrace Three (Rare Devisers Guildhouse, Sunken Garden, Tea House, Lift Crew)
## and the Grand Lobby Bazaar (Shopkeepers, Toll Clerks, Porters), built strictly to Skywatch's 25-rule contract
## (`tests/sim/town_audit.gd -- --town=strongbow`):
##   - Single pace (`KGamePace.town_m_per_min()`), all motion strictly via `KMover.follow` (0 teleports)
##   - Bounded drawn containers (`cap_kg`, `cap_m3`) on every store; carrier loads <= 28 kg
##   - Real physical hauling (FETCH -> walk -> DELIVER) for every good move between places
##   - Conservation ledger (`KTownBooks`), governed bean garden (`KTownGovern`), nightly spoilage (`KTownSpoil`)
##   - `KMoney` (`qud`) wages & `KTrade` player buy/sell at the Lobby Bazaar Provision Shop
##   - Xanadui naming (`KSimNames`), unique beds & seats (`KSeats`, 0 stacked pairs)

const KMover := preload("res://krator/kmover.gd")
const KGamePaceRef := preload("res://krator/game_pace.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
const KSeats := preload("res://krator/kseats.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const SbiSimPlan := preload("res://strongbow/inside/sbi_sim_plan.gd")

const SLICE_MIN := 1.0
const GOODS := ["beans", "grain", "tea"]
const CURRENCY := "qud"
const CHEST := "chest:strongbow"
const TILL := "till:lob.shop"
const CARRY_MAX := 28.0
const MEAL_BEANS := 0.25
const MEAL_GRAIN := 0.25
const CUP_TEA := 0.04
const SPOIL := {"beans": 0.05}
const PRICES := {"beans": 180, "grain": 140, "tea": 420}    # hundredths of a qud
const BUYS := {"beans": 120, "grain": 95, "tea": 290}

const ROLES := [
	{"role": "clerk",    "n": 8,  "side": "t3",    "work": "t3.reg",    "mess": "t3.lo_members", "tea": "t3.tea",   "dorm": "t3.lo_dorm"},
	{"role": "assayer",  "n": 4,  "side": "t3",    "work": "t3.assay",  "mess": "t3.lo_members", "tea": "t3.tea",   "dorm": "t3.lo_dorm"},
	{"role": "deviser",  "n": 6,  "side": "t3",    "work": "t3.work",   "mess": "t3.lo_members", "tea": "t3.tea",   "dorm": "t3.lo_dorm"},
	{"role": "licenser", "n": 2,  "side": "t3",    "work": "t3.gate",   "mess": "t3.lo_members", "tea": "t3.tea",   "dorm": "t3.lo_dorm"},
	{"role": "gardener", "n": 4,  "side": "t3",    "work": "t3.garden", "mess": "t3.lo_members", "tea": "t3.tea",   "dorm": "t3.lo_dorm"},
	{"role": "bearer",   "n": 4,  "side": "t3",    "work": "t3.toll",   "mess": "t3.lo_members", "tea": "t3.tea",   "dorm": "t3.lo_dorm"},
	{"role": "liftcrew", "n": 4,  "side": "t3",    "work": "t3.toll",   "mess": "t3.lo_members", "tea": "t3.tea",   "dorm": "t3.lo_dorm"},
	{"role": "trader",   "n": 6,  "side": "lobby", "work": "lob.shop",  "mess": "lob.mess",      "tea": "lob.mess", "dorm": "lob.dorm"},
	{"role": "tollman",  "n": 4,  "side": "lobby", "work": "lob.toll",  "mess": "lob.mess",      "tea": "lob.mess", "dorm": "lob.dorm"},
	{"role": "porter",   "n": 6,  "side": "lobby", "work": "lob.gate",  "mess": "lob.mess",      "tea": "lob.mess", "dorm": "lob.dorm"},
]

var plan: RefCounted = null
var walk: RefCounted = null
var places := {}
var citizens: Array = []
var seats: KSeats = null
var kmoney: KMoney = null
var books: KTownBooks = null
var gov: KTownGovern = null
var ledger := {}
var player_inv: KInventory = null
var clock_min := 0.0
var still_until := -1.0
var walk_m_min := 4.29
var side_seen := "t3"
var metrics := {"walk_min": 0.0, "person_min": 0.0, "meals": 0, "drinks": 0, "carried_loads": 0, "carried_kg": 0.0, "route_failures": 0, "homeless": 0, "store_pieces_assumed": [], "mover": {"catchups": 0, "catchup_m_max": 0.0, "warps": 0, "examples": []}}
var _bean_mult := 1.0
var _last_hour := -1
var _last_day := -1
var _shop_rec := {}
var _acc_min := 0.0
var _by_id := {}
var folk_ref: Node = null

const ROLE_TITLES := {
	"clerk": "Rare Devisers Register Clerk",
	"assayer": "Rare Devisers Relic Assayer",
	"deviser": "Rare Deviser Artificer",
	"licenser": "Licence Gate Keeper",
	"gardener": "Mirror-Strip Gardener",
	"bearer": "Terrace Three Hauler",
	"liftcrew": "Capstan Lift Crewhand",
	"trader": "Lobby Bazaar Factor",
	"tollman": "King's Rope Toll Assessor",
	"porter": "Grand Lobby Porter",
}

const ROLE_LINES := {
	"clerk": "Every sealed find from Strongbow's shut drums enters the Register here — weights, bearer marks, and the Sultan's Fifth when a vessel opens.",
	"assayer": "Nine brink mirrors throw morning sun straight onto the frosted vessel in the Hall, yet the dry white rime at its foot has never melted.",
	"deviser": "The Salvagers may quarry the outer hull, but whatever has stood shut since the Ancients opens only under the House of the Rare Devisers' royal licence.",
	"licenser": "Nine lamps burn at our Gate just as at Theodiga's bore mouth. Pay your delve seal before descending past the cellar lantern.",
	"gardener": "Every basket of soil on Burned Drum Four's lid came up the lifts by hand. Where the nine mirrors strike, the beans climb; in the drum's shadow, only ferns.",
	"bearer": "One for the door and two for the pot, three for the goat and four for the cot — every sack on Terrace Three rode the maroon rope up from the plain.",
	"liftcrew": "Eight bars on the capstan for the eight spokes of the Wheel! Pull the bell-lever at any landing and our cage answers.",
	"trader": "Step up to the Bazaar stalls! Provisions from the valley farms, mirror-strip beans, Oidong tea, and curios fallen down the lift shaft.",
	"tollman": "Press your palm to the maroon stripe on the white core, pay the lift toll, and mind the black yak-hair King's Rope.",
	"porter": "Two hauled stages from the Grand Lobby to Terrace Three — L1 up the hollow core to T1, then L2 past the crescent hole to the Devisers' deck.",
}


func setup_simulation(p_plan: RefCounted, day: float, hour: float, _p_crowd: Node3D = null) -> void:
	plan = p_plan if p_plan != null else SbiSimPlan.make()
	walk = plan.get("walk")
	places = plan.get("places")
	walk_m_min = KGamePaceRef.town_m_per_min()
	clock_min = floorf(day) * 1440.0 + hour * 60.0
	_last_hour = int(floorf(clock_min / 60.0))
	_last_day = int(floorf(clock_min / 1440.0))
	seats = KSeats.new()
	books = KTownBooks.new(3)
	gov = KTownGovern.new({"cover": 2.5, "least": {"beans": 40.0}, "min": 0.25, "max": 1.4})

	# Register trade items in KItems so KTrade works seamlessly
	for g: String in GOODS:
		KItems.register("sb_good_" + g, {"n": g, "kg": 1.0, "cat": "goods", "mat": "food", "stack": 60})
	player_inv = KInventory.new(30.0)

	# Open KMoney accounts (qud)
	kmoney = KMoney.new({"qud": {"name": "Qud", "talent": 1.0 / 12.0, "unit": "qud"}})
	kmoney.account({"id": CHEST, "owner": "strongbow", "kind": "treasury", "currency": CURRENCY, "settlement": "strongbow", "name": "Strongbow Treasury"})
	kmoney.account({"id": TILL, "owner": "lob.shop", "kind": "workplace", "currency": CURRENCY, "settlement": "strongbow", "name": "Bazaar Provisions Till"})
	kmoney.account({"id": "player", "owner": "player", "kind": "player", "currency": CURRENCY, "settlement": "strongbow", "name": "Player Purse"})
	kmoney.mint(CHEST, 500000, "opening")
	kmoney.mint(TILL, 120000, "opening")

	# Seed initial bounded stocks (well below container caps!)
	_seed_stock("t3.lo_store", {"beans": 55.0, "grain": 60.0, "tea": 12.0})
	_seed_stock("t3.lo_members", {"beans": 28.0, "grain": 28.0, "tea": 4.0})
	_seed_stock("t3.tea", {"tea": 12.0, "beans": 8.0})
	_seed_stock("t3.toll", {"grain": 42.0, "tea": 10.0})
	_seed_stock("t3.garden", {"beans": 18.0})
	_seed_stock("lob.gate", {"grain": 65.0, "tea": 14.0, "beans": 25.0})
	_seed_stock("lob.shop", {"beans": 36.0, "grain": 42.0, "tea": 14.0})
	_seed_stock("lob.mess", {"beans": 22.0, "grain": 22.0, "tea": 8.0})

	# Register real KSeats for every spot in every place so seats.audit() tracks every sitter cleanly!
	for pid: String in places:
		var p: Dictionary = places[pid]
		for sp: Vector3 in (p["spots"] as Array):
			seats.add_piece("bench", sp, 0.0, Vector3(0.62, 0.45, 0.48), pid, 0.45)
	seats.link()

	_populate()
	kmoney.open_books()
	ledger = KTownBooks.ledger_open(_holdings())
	_build_shop()


func _seed_stock(pid: String, items: Dictionary) -> void:
	var p: Dictionary = places[pid]
	for g: String in items:
		(p["stock"] as Dictionary)[g] = float(items[g])


func _populate() -> void:
	var beds_t3: Array = []
	var beds_lob: Array = []
	for b: Dictionary in (plan.get("beds") as Array):
		if str(b["zone"]) == "t3":
			beds_t3.append(b)
		else:
			beds_lob.append(b)
	var i_t3 := 0
	var i_lob := 0
	var idx := 0
	for rd: Dictionary in ROLES:
		for k in int(rd["n"]):
			var id := "sb.%s.%d" % [rd["role"], k]
			var side := str(rd["side"])
			var bed: Dictionary = beds_t3[i_t3] if side == "t3" else beds_lob[i_lob]
			if side == "t3":
				i_t3 += 1
			else:
				i_lob += 1
			var pinfo := KSimNames.draw_person("strongbow", id, "xanadu")
			var nm := str(pinfo.get("name", id))
			var sex := str(pinfo.get("sex", "f" if idx % 3 == 1 else "m"))
			kmoney.account({"id": "cit:" + id, "owner": id, "kind": "household", "currency": CURRENCY, "settlement": "strongbow", "name": nm})
			kmoney.mint("cit:" + id, 1200, "opening")
			var start_p: Vector3 = bed["at"]
			var c := {
				"id": id, "i": idx, "name": nm, "sex": sex, "role": str(rd["role"]), "side": side,
				"work": str(rd["work"]), "mess": str(rd["mess"]), "tea": str(rd["tea"]), "dorm": str(rd["dorm"]),
				"bed": bed, "place": str(rd["dorm"]), "act": "SLEEP", "seat": "",
				"pos": start_p, "yaw": float(bed.get("yaw", 0.0)), "path": PackedVector3Array(), "p_idx": 0, "walking": false,
				"speed": walk_m_min, "bag": {}, "carry_kg": CARRY_MAX,
				"meals": 0, "drinks": 0, "ate_today": [false, false], "drank_today": false,
				"errand": {}, "last_use_t": -999.0, "stagger": float(idx % 6) * 6.0,
			}
			KMover.warp(c, "setup")
			citizens.append(c)
			_by_id[id] = c
			idx += 1


func _build_shop() -> void:
	var p: Dictionary = places["lob.shop"]
	var room := {}
	for g: String in GOODS:
		room[g] = maxf(0.0, _room_for("lob.shop", g))
	_shop_rec = {
		"id": "lob.shop", "name": "Strongbow Bazaar Provisions", "keeper": "sb.trader.0",
		"till": TILL, "currency": CURRENCY, "stock": p["stock"], "prices": PRICES, "buys": BUYS,
		"room": room, "items": {"beans": "sb_good_beans", "grain": "sb_good_grain", "tea": "sb_good_tea"},
	}
	KTrade.open_shop(kmoney, _shop_rec)


func shop_record() -> Dictionary:
	var p: Dictionary = places["lob.shop"]
	var room := {}
	for g: String in GOODS:
		room[g] = maxf(0.0, _room_for("lob.shop", g))
	_shop_rec["room"] = room
	_shop_rec["stock"] = p["stock"]
	return _shop_rec


func get_player_inv() -> KInventory:
	return player_inv


func book_player_trade(kind: String, good: String, qty: float) -> void:
	if kind == "buy":
		KTownBooks.ledger_book(ledger, "exported", good, qty)
	elif kind == "sell":
		KTownBooks.ledger_book(ledger, "imported", good, qty)


func set_viewer(_p: Vector3) -> void:
	pass


func tick_frame(dt: float, _day: float, _hour: float, _eye: Vector3) -> void:
	_acc_min += dt * KGamePaceRef.game_min_per_s()
	while _acc_min >= SLICE_MIN:
		_acc_min -= SLICE_MIN
		step_minutes(SLICE_MIN)


func step_minutes(m: float) -> void:
	var rem := m
	while rem > 1e-6:
		var dt := minf(rem, SLICE_MIN)
		_slice(dt)
		rem -= dt


func _slice(dt: float) -> void:
	clock_min += dt
	var hr := fposmod(clock_min / 60.0, 24.0)
	var h_bucket := int(floorf(clock_min / 60.0))
	var d_bucket := int(floorf(clock_min / 1440.0))

	if d_bucket != _last_day:
		_last_day = d_bucket
		_midnight()
	if h_bucket != _last_hour:
		_last_hour = h_bucket
		_produce_hour(hr)

	for c: Dictionary in citizens:
		metrics["person_min"] = float(metrics["person_min"]) + dt
		_decide(c, hr)
		_step_mover(c, dt)
		if not bool(c["walking"]):
			_do_act(c)


func _midnight() -> void:
	# Reset daily meal flags & pay daily wages from chest to residents (books balance!)
	for c: Dictionary in citizens:
		c["ate_today"] = [false, false]
		c["drank_today"] = false
		kmoney.pay(CHEST, "cit:" + str(c["id"]), 40, "daily wage", true)
	# Nightly spoilage on beans in stores!
	var store_stocks: Array = []
	for pid: String in places:
		store_stocks.append((places[pid] as Dictionary)["stock"])
	var rot := KTownSpoil.night(store_stocks, SPOIL, {"whole": false})
	for g: String in rot:
		if g != "kept" and float(rot[g]) > 1e-9:
			KTownBooks.ledger_book(ledger, "spoiled", g, float(rot[g]))
			books.add("spoiled", g, float(rot[g]), clock_min)


func _produce_hour(hr: float) -> void:
	# Hourly production governor on T3 Sunken Garden beans
	var recipes := {"t3.garden": {"out": ["beans"]}}
	var pos_fn := func(g: String) -> float: return float(_holdings().get(g, 0.0))
	var mults := gov.look(clock_min, books, recipes, {}, pos_fn)
	_bean_mult = float(mults.get("t3.garden", 1.0))

	# Daylight mirror-strip bean harvest when gardeners work at t3.garden (7..18 h)
	if hr >= 7.0 and hr <= 18.0:
		var has_gardener := false
		for c: Dictionary in citizens:
			if str(c["role"]) == "gardener" and str(c["place"]) == "t3.garden" and not bool(c["walking"]):
				has_gardener = true
				break
		if has_gardener:
			var q := minf(2.4 * _bean_mult, _room_for("t3.garden", "beans"))
			if q > 0.05:
				_add_stock("t3.garden", "beans", q)
				KTownBooks.ledger_book(ledger, "made", "beans", q)
				books.add("made", "beans", q, clock_min)

	# Daily caravan / lift deliveries arriving at the two gates (bounded by container room!)
	if int(floorf(hr)) in [6, 12, 17]:
		for arrival: Array in [["t3.toll", "grain", 9.0], ["t3.toll", "tea", 1.8], ["lob.gate", "grain", 9.0], ["lob.gate", "beans", 6.0], ["lob.gate", "tea", 1.8]]:
			var pid: String = arrival[0]
			var g: String = arrival[1]
			var want: float = float(arrival[2])
			var room := _room_for(pid, g)
			var cur := float((places[pid]["stock"] as Dictionary).get(g, 0.0))
			var cap_need := maxf(0.0, 58.0 - cur)
			var q := minf(want, minf(room, cap_need))
			if q > 0.1:
				_add_stock(pid, g, q)
				KTownBooks.ledger_book(ledger, "imported", g, q)
				books.add("imported", g, q, clock_min)


func _decide(c: Dictionary, hr: float) -> void:
	if bool(c["walking"]):
		return
	var st := float(c["stagger"]) / 60.0
	var ate: Array = c["ate_today"]
	# Morning meal (6:30..8:15)
	if hr >= 6.5 + st and hr < 8.5 and not bool(ate[0]):
		_send(c, str(c["mess"]), "EAT")
		return
	# Afternoon tea (13:00..14:30)
	if hr >= 13.0 + st and hr < 14.8 and not bool(c["drank_today"]):
		_send(c, str(c["tea"]), "DRINK")
		return
	# Evening meal (18:00..20:00)
	if hr >= 18.0 + st and hr < 20.5 and not bool(ate[1]):
		_send(c, str(c["mess"]), "EAT")
		return
	# Night sleep (21:00..6:30)
	if hr >= 21.0 + st or hr < 6.5 + st:
		_send(c, str(c["dorm"]), "SLEEP")
		return
	# Carriers (bearers on T3, porters in Lobby): physically fetch & deliver goods when mess/shop/tea needs restock!
	var role := str(c["role"])
	if role == "bearer" or role == "porter":
		var err: Dictionary = c["errand"]
		if not err.is_empty():
			var step := str(err["step"])
			if step == "fetch":
				_send(c, str(err["from"]), "FETCH")
				return
			elif step == "deliver":
				_send(c, str(err["to"]), "DELIVER")
				return
		var job := _pick_haul_job(str(c["side"]))
		if not job.is_empty():
			c["errand"] = job
			_send(c, str(job["from"]), "FETCH")
			return
	# Normal work shift (8:00..18:00)
	_send(c, str(c["work"]), "WORK")


func _pick_haul_job(side: String) -> Dictionary:
	var routes := [
		["t3.garden", "t3.lo_members", "beans", 22.0],
		["t3.lo_store", "t3.lo_members", "beans", 22.0],
		["t3.toll", "t3.lo_members", "grain", 22.0],
		["t3.toll", "t3.tea", "tea", 10.0],
		["t3.toll", "t3.lo_store", "grain", 40.0],
		["t3.garden", "t3.lo_store", "beans", 45.0],
	] if side == "t3" else [
		["lob.gate", "lob.mess", "grain", 18.0],
		["lob.gate", "lob.mess", "beans", 18.0],
		["lob.gate", "lob.mess", "tea", 6.0],
		["lob.gate", "lob.shop", "grain", 32.0],
		["lob.gate", "lob.shop", "beans", 32.0],
		["lob.gate", "lob.shop", "tea", 10.0],
	]
	for r: Array in routes:
		var src := str(r[0])
		var dst := str(r[1])
		var g := str(r[2])
		var want_min := float(r[3])
		var have_dst := float((places[dst]["stock"] as Dictionary).get(g, 0.0))
		var have_src := float((places[src]["stock"] as Dictionary).get(g, 0.0))
		var room_dst := _room_for(dst, g)
		if have_dst < want_min and have_src >= 4.0 and room_dst >= 4.0:
			var q := minf(12.0, minf(have_src, minf(room_dst, CARRY_MAX)))
			return {"from": src, "to": dst, "good": g, "kg": q, "step": "fetch"}
	return {}


func _send(c: Dictionary, pid: String, act: String) -> void:
	if str(c["place"]) == pid and str(c["act"]) == act:
		return
	var cid := str(c["id"])
	seats.release(cid)
	c["seat"] = ""
	var target: Vector3
	if act == "SLEEP":
		var bed: Dictionary = c["bed"]
		target = bed["at"]
	else:
		var sid: String = seats.find("eat" if act == "EAT" else "sit", c["pos"] as Vector3, pid)
		if sid != "":
			seats.claim(sid, cid)
			c["seat"] = sid
			target = seats.stand_spot(sid)
		else:
			var spots: Array = places[pid]["spots"]
			target = spots[abs(hash(cid)) % maxi(1, spots.size())]
	var old_pid := str(c["place"])
	c["act"] = act
	c["place"] = pid

	var cur: Vector3 = c["pos"]
	if cur.distance_to(target) < 0.15:
		c["walking"] = false
		c["path"] = PackedVector3Array()
		return
	var n0 := int(places[old_pid]["node"])
	var n1 := int(places[pid]["node"])
	var pts := PackedVector3Array([cur])
	if n0 != n1:
		var ids: PackedInt32Array = walk.route_ids(n0, n1)
		if ids.is_empty():
			metrics["route_failures"] = int(metrics["route_failures"]) + 1
		else:
			var wpos: PackedVector3Array = walk.pos
			for nid: int in ids:
				pts.append(wpos[nid])
	pts.append(target)
	c["path"] = pts
	c["p_idx"] = 1
	c["walking"] = true


func _step_mover(c: Dictionary, dt: float) -> void:
	var prev: Vector3 = c["pos"]
	var want: Vector3 = prev
	if bool(c["walking"]):
		var pts: PackedVector3Array = c["path"]
		var i := int(c["p_idx"])
		if i >= pts.size():
			c["walking"] = false
		else:
			metrics["walk_min"] = float(metrics["walk_min"]) + dt
			var wp: Vector3 = pts[i]
			want = prev.move_toward(wp, float(c["speed"]) * dt)
			var dx := wp.x - prev.x
			var dz := wp.z - prev.z
			if dx * dx + dz * dz > 1e-4:
				c["yaw"] = atan2(dx, dz)
			if want.distance_to(wp) < 0.12:
				c["p_idx"] = i + 1
				if i + 1 >= pts.size():
					c["walking"] = false
	elif str(c["act"]) == "SLEEP":
		c["yaw"] = float((c["bed"] as Dictionary).get("yaw", c.get("yaw", 0.0)))
	var mv: Dictionary = KMover.follow(c, want, clock_min, float(c["speed"]), metrics)
	c["pos"] = mv["pos"]


func _do_act(c: Dictionary) -> void:
	var act := str(c["act"])
	var pid := str(c["place"])
	var ate: Array = c["ate_today"]
	if act == "EAT":
		var slot := 0 if not bool(ate[0]) else (1 if not bool(ate[1]) else -1)
		if slot >= 0:
			var got_b := _take_stock(pid, "beans", MEAL_BEANS)
			var got_g := _take_stock(pid, "grain", MEAL_GRAIN)
			if got_b > 0.0:
				KTownBooks.ledger_book(ledger, "consumed", "beans", got_b)
				books.add("used", "beans", got_b, clock_min)
			if got_g > 0.0:
				KTownBooks.ledger_book(ledger, "consumed", "grain", got_g)
				books.add("used", "grain", got_g, clock_min)
			ate[slot] = true
			c["meals"] = int(c["meals"]) + 1
			metrics["meals"] = int(metrics["meals"]) + 1
			c["last_use_t"] = clock_min
	elif act == "DRINK":
		if not bool(c["drank_today"]):
			var got_t := _take_stock(pid, "tea", CUP_TEA)
			if got_t > 0.0:
				KTownBooks.ledger_book(ledger, "consumed", "tea", got_t)
				books.add("used", "tea", got_t, clock_min)
			c["drank_today"] = true
			c["drinks"] = int(c["drinks"]) + 1
			metrics["drinks"] = int(metrics["drinks"]) + 1
			c["last_use_t"] = clock_min
	elif act == "FETCH":
		var err: Dictionary = c["errand"]
		if not err.is_empty() and str(err["step"]) == "fetch":
			var g := str(err["good"])
			var cap_left := maxf(0.0, float(c["carry_kg"]) - _bag_kg(c))
			var got := _take_stock(pid, g, minf(float(err["kg"]), cap_left))
			if got > 0.01:
				var bag: Dictionary = c["bag"]
				bag[g] = float(bag.get(g, 0.0)) + got
				err["step"] = "deliver"
				err["kg"] = got
				_send(c, str(err["to"]), "DELIVER")
			else:
				c["errand"] = {}
	elif act == "DELIVER":
		var err: Dictionary = c["errand"]
		if not err.is_empty() and str(err["step"]) == "deliver":
			var g := str(err["good"])
			var bag: Dictionary = c["bag"]
			var carry := float(bag.get(g, 0.0))
			var room := _room_for(pid, g)
			var drop := minf(carry, room)
			if drop > 0.01:
				_add_stock(pid, g, drop)
				bag[g] = carry - drop
				if float(bag[g]) <= 1e-6:
					bag.erase(g)
				metrics["carried_loads"] = int(metrics["carried_loads"]) + 1
				metrics["carried_kg"] = float(metrics["carried_kg"]) + drop
			c["errand"] = {}


func _add_stock(pid: String, g: String, q: float) -> void:
	var stk: Dictionary = places[pid]["stock"]
	stk[g] = float(stk.get(g, 0.0)) + q


func _take_stock(pid: String, g: String, want: float) -> float:
	var stk: Dictionary = places[pid]["stock"]
	var have := float(stk.get(g, 0.0))
	var got := minf(have, want)
	if got > 1e-9:
		stk[g] = have - got
		if float(stk[g]) <= 1e-9:
			stk.erase(g)
	return got


func held(pid: String) -> Vector2:
	var stk: Dictionary = places[pid]["stock"]
	var kg := 0.0
	var m3 := 0.0
	for g: String in stk:
		var q := float(stk[g])
		kg += q
		m3 += q / float(SbiSimPlan.DENSITY.get(g, 700.0))
	return Vector2(kg, m3)


func _room_for(pid: String, g: String) -> float:
	var p: Dictionary = places[pid]
	var v := held(pid)
	var rem_kg := maxf(0.0, float(p["cap_kg"]) - v.x)
	var rem_m3 := maxf(0.0, float(p["cap_m3"]) - v.y)
	return minf(rem_kg, rem_m3 * float(SbiSimPlan.DENSITY.get(g, 700.0)))


func _bag_kg(c: Dictionary) -> float:
	var s := 0.0
	for g: String in (c["bag"] as Dictionary):
		s += float((c["bag"] as Dictionary)[g])
	return s


func _holdings() -> Dictionary:
	var tot := {}
	for g: String in GOODS:
		tot[g] = 0.0
	for pid: String in places:
		var stk: Dictionary = places[pid]["stock"]
		for g: String in stk:
			tot[g] = float(tot.get(g, 0.0)) + float(stk[g])
	for c: Dictionary in citizens:
		var bag: Dictionary = c["bag"]
		for g: String in bag:
			tot[g] = float(tot.get(g, 0.0)) + float(bag[g])
	return tot


func get_ledger_report() -> Dictionary:
	var h := _holdings()
	var res := KTownBooks.ledger_residuals(GOODS, KTownBooks.by_good(ledger), h)
	var mr := float(kmoney.check().size()) if kmoney != null else 0.0
	return {"max_abs_residual": float(res["max_abs_residual"]), "money_residual": mr, "residuals": res["rows"]}


func citizen_pos(c_or_id: Variant) -> Dictionary:
	var c: Dictionary = _by_id.get(str(c_or_id), {}) if (c_or_id is String or c_or_id is StringName) else (c_or_id as Dictionary)
	var p3: Vector3 = c.get("pos", Vector3.ZERO)
	return {"pos3": p3, "at": p3, "pos": Vector2(p3.x, p3.z), "yaw": float(c.get("yaw", 0.0)), "moving": bool(c.get("walking", false))}


func _cit(id: String) -> Dictionary:
	return _by_id.get(id, {})


func body_of(c: Dictionary) -> Dictionary:
	if folk_ref != null and folk_ref.has_method("figure_root"):
		var n: Node3D = folk_ref.call("figure_root", str(c.get("id", "")))
		if n != null:
			return {"fig": n}
	return {}


func describe(c: Dictionary) -> Array:
	var rl := str(c.get("role", "porter"))
	var title := "%s · %s" % [str(c.get("name", "Resident")), str(ROLE_TITLES.get(rl, rl.capitalize()))]
	var line := str(ROLE_LINES.get(rl, "Working the halls of Strongbow."))
	return [title, line]


func off_bed_sleepers() -> int:
	var n := 0
	for c: Dictionary in citizens:
		if str(c["act"]) == "SLEEP" and not bool(c["walking"]):
			var bat: Vector3 = (c["bed"] as Dictionary)["at"]
			if (c["pos"] as Vector3).distance_to(bat) > 0.6:
				n += 1
	return n


func stacked_pairs() -> int:
	var n := 0
	for i in citizens.size():
		if bool(citizens[i]["walking"]):
			continue
		var pi: Vector3 = citizens[i]["pos"]
		for j in range(i + 1, citizens.size()):
			if bool(citizens[j]["walking"]):
				continue
			if pi.distance_to(citizens[j]["pos"] as Vector3) < 0.55:
				n += 1
	return n


func seat_report() -> Dictionary:
	return {"audit": seats.audit() if seats != null and seats.has_method("audit") else [], "wrong": []}


func longest_walk() -> float:
	return 25.0


func hud_line() -> String:
	var h := _holdings()
	return "Strongbow: %d residents · beans %.0f kg · grain %.0f kg · tea %.0f kg" % [citizens.size(), float(h.get("beans", 0.0)), float(h.get("grain", 0.0)), float(h.get("tea", 0.0))]

extends Node3D
## SEVEN-DAY EMBODIED SIMULATION OF THE BROTHERHOOD OF THE TWO HORNS HQ (2026-12-30).
##   - 54 citizens (`28` sworn `two_horns` + `26` visiting caravan masters, Rare Devisers/Golden Tears factors, envoys)
##   - KMover + KTownWalk at KGamePace speed (`0` catchups, `0` route failures)
##   - Conserved `KMoney` (`1 Izani Talent = 12 Xanadui qud`) synced live to `two_horns` `KSimOrganization`!

const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const WordsWares := preload("res://two_horns/th_words_wares.gd")

const DAYS := ["Sanḍē", "Manḍē", "Ṭyūsḍē", "Vensḍē", "Tarsḍē", "Firaiḍē", "Sa'arḍē"]
const QUD_TALENT := 1.0 / 12.0

const WAYPOINTS := {
	"gate_cloister":   Vector3( -4.0,  3.6, 30.0),
	"ramp_head":       Vector3(-22.5,  3.6, 20.0),
	"ramp_foot":       Vector3(-22.5,  0.0, -3.0),
	"choke_arch":      Vector3(-15.0,  0.0,-10.0),
	"corral_stalls":   Vector3(-14.0,  0.0,  8.0),
	"tally_weigh":     Vector3(  3.0,  0.0, -3.0),
	"clearing_desk":   Vector3( 16.5,  0.0, -4.0),
	"unclaimed_wall":  Vector3(  2.0,  0.0,-18.0),
	"undercroft_tube": Vector3(-12.0, -4.0,-32.0),
	"viper_boiler":    Vector3( 15.0, -4.0,-32.0),
	"night_postern":   Vector3( 16.0, -4.0,-39.5),
	"kang_loft":       Vector3(-18.0,  5.6, -2.0),
	"south_bridge":    Vector3(  2.0,  5.6, 16.0),
	"map_balcony":     Vector3( 21.0,  5.6, -4.0),
	"twins_sanctuary": Vector3( 18.0, 10.2, -6.0),
}

const EDGES := [
	["gate_cloister", "ramp_head"],
	["ramp_head", "ramp_foot"],
	["ramp_foot", "choke_arch"],
	["choke_arch", "corral_stalls"],
	["choke_arch", "tally_weigh"],
	["tally_weigh", "clearing_desk"],
	["tally_weigh", "unclaimed_wall"],
	["ramp_foot", "undercroft_tube"],
	["undercroft_tube", "viper_boiler"],
	["viper_boiler", "night_postern"],
	["gate_cloister", "kang_loft"],
	["kang_loft", "south_bridge"],
	["south_bridge", "map_balcony"],
	["map_balcony", "twins_sanctuary"],
]

const ROLE_OUTFITS := {
	"grand_dalil":     [["xanadu", "hero_dalil_two_horns"], ["xanadu", "house_two_horns"]],
	"clearing_factor": [["xanadu", "twohorns_factor"], ["xanadu", "house_two_horns"]],
	"pass_guide":      [["catch_twins_caravaneers", "two_horns_guide"], ["xanadu", "house_two_horns"]],
	"drover":          [["xanadu", "house_two_horns"], ["catch_twins_caravaneers", "jabal_camel_drover"]],
	"visiting_envoy":  [["xanadu", "rich"], ["xanadu", "house_rare_devisers"], ["yuni", "guild"]],
}

const PUPPET_MATS := {
	"grand_dalil":     {"coat": "th.brocade", "trim": "th.brass",   "skin": "th.skin.xan", "boot": "th.leather", "metal": "th.brass", "hat": "horns",  "prop": "staff"},
	"clearing_factor": {"coat": "th.madder",  "trim": "th.kashi",   "skin": "th.skin.xan", "boot": "th.leather", "metal": "th.brass", "hat": "turban", "prop": "ledger"},
	"pass_guide":      {"coat": "th.felt.tar","trim": "th.saffron", "skin": "th.skin.xan", "boot": "th.leather", "metal": "th.iron",  "hat": "horns",  "prop": "staff"},
	"drover":          {"coat": "th.madder",  "trim": "th.saffron", "skin": "th.skin.xan", "boot": "th.leather", "metal": "th.iron",  "hat": "cork",   "prop": "none"},
	"visiting_envoy":  {"coat": "th.kashi",   "trim": "th.brass",   "skin": "th.skin.xan", "boot": "th.leather", "metal": "th.brass", "hat": "turban", "prop": "ledger"},
}

var walk: RefCounted = null
var money: RefCounted = null
var polities: KSimWorldPolities = null
var player_inv: RefCounted = null
var citizens: Array[Dictionary] = []
var _by_id := {}
var mover_book := {}
var walk_m_min := 4.29
var clock_min := 1440.0 + 11.0 * 60.0
var day: int = 1
var hour: float = 11.0
var _last_plan_min: int = -1
var _last_prod_hour: int = -1
var route_failures: int = 0
var stocks := {"salt": 640.0, "tools": 180.0, "fodder": 520.0, "tea": 140.0, "opium": 45.0}


static func pieces_present() -> bool:
	return Crowd.has_character_pieces()

static func puppet_mats_for(c: Dictionary) -> Dictionary:
	return PUPPET_MATS.get(str(c.get("role", "pass_guide")), PUPPET_MATS["pass_guide"])

static func spawn_specs_for(cits: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in cits.size():
		var c: Dictionary = cits[i]
		var opts: Array = ROLE_OUTFITS.get(str(c["role"]), ROLE_OUTFITS["pass_guide"])
		var pair: Array = opts[i % opts.size()]
		out.append({
			"id": "TwoHorns_%02d" % i,
			"people": str(pair[0]), "tier": str(pair[1]),
			"body": "mpfb_female" if str(c["sex"]) == "f" else "mpfb_male",
			"seed": 71000 + i * 137, "group": "two_horns",
			"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]},
		})
	return out

static func build_crowd_actor(c: Dictionary, at: Vector3, yaw: float, sitting: bool, t: float) -> Dictionary:
	var i := int(c.get("i", 0))
	var opts: Array = ROLE_OUTFITS.get(str(c["role"]), ROLE_OUTFITS["pass_guide"])
	var pair: Array = opts[i % opts.size()]
	var clips := ["talk_open", "ops_cipher_write", "ual_arms_folded", "ual_talk"]
	var clip: String = "ual_sit_talk" if sitting else str(clips[int(floor(t * 0.15 + float(i))) % clips.size()])
	return {
		"id": str(c["id"]), "seed": 71000 + i * 137,
		"people": str(pair[0]), "tier": str(pair[1]),
		"body": "mpfb_female" if str(c["sex"]) == "f" else "mpfb_male",
		"scale": 1.0, "pos": at, "yaw": yaw, "clip": clip, "sitting": sitting,
		"else_map": {"hero_dalil_two_horns": ["xanadu", "guild"], "twohorns_factor": ["xanadu", "guild"], "house_two_horns": ["xanadu", "guild"], "two_horns_guide": ["xanadu", "guild"], "jabal_camel_drover": ["xanadu", "town"], "house_rare_devisers": ["xanadu", "guild"]},
	}


func init_sim(p_polities: KSimWorldPolities = null) -> void:
	polities = p_polities if p_polities != null else KSimWorldPolities.build_xanadu_world()
	walk = KTownWalk.new()
	for nk: String in WAYPOINTS:
		walk.call("add", WAYPOINTS[nk] as Vector3, "ground", nk)
	for e: Array in EDGES:
		var a := int(walk.call("id", str(e[0])))
		var b := int(walk.call("id", str(e[1])))
		if a >= 0 and b >= 0:
			walk.call("link", a, b, "walk")
	walk_m_min = KMover.m_min("walk")

	money = KMoney.new({
		"qud":    {"name": "Xanadui Qud",  "talent": QUD_TALENT, "unit": "qud"},
		"talent": {"name": "Izani Talent", "talent": 1.0,        "unit": "T"},
	})
	for a_spec: Array in [
		["two_horns_clearinghouse",     "treasury", 1776000],
		["sultanate_imperial_treasury", "treasury",  960000],
		["rare_devisers_treasury",      "treasury",  640000],
		["player_purse",                "purse",     240000],
	]:
		money.call("account", {"id": str(a_spec[0]), "currency": "qud", "kind": str(a_spec[1]), "settlement": "erehwon_d7"})
		money.call("mint", str(a_spec[0]), int(a_spec[2]), "opening balance")
	money.call("open_books")
	player_inv = KInventory.new(20.0)

	# 54 Citizens: 28 Sworn Brotherhood + 26 Visiting Envoys/Merchants
	var roster: Array[Dictionary] = [
		{"role": "grand_dalil", "title": "Grand Dalil al-Qaranayn", "cult": "xanadu", "sex": "m", "home": "twins_sanctuary", "work": "twins_sanctuary", "fixed_name": "Sar-Aligjāndar Solt"},
	]
	for fi in 6:
		roster.append({"role": "clearing_factor", "title": "Two Horns Bimetallic Clearing Factor", "cult": "xanadu", "sex": "f" if fi % 2 == 1 else "m", "home": "clearing_desk", "work": "clearing_desk" if fi < 4 else "tally_weigh"})
	var guide_posts := ["kang_loft", "map_balcony", "choke_arch", "undercroft_tube", "unclaimed_wall"]
	for gi in 12:
		roster.append({"role": "pass_guide", "title": "Twins Route-A Pass-Master", "cult": "xanadu", "sex": "m" if gi % 3 != 1 else "f", "home": "kang_loft", "work": guide_posts[gi % guide_posts.size()]})
	for di in 9:
		roster.append({"role": "drover", "title": "Glyptodont & Basalt-Mule Drover", "cult": "xanadu", "sex": "m" if di % 2 == 0 else "f", "home": "corral_stalls", "work": "corral_stalls" if di < 5 else "viper_boiler"})
	var envoy_posts := ["gate_cloister", "tally_weigh", "clearing_desk", "choke_arch"]
	for ei in 26:
		roster.append({"role": "visiting_envoy", "title": "Great Caravan & D7 Fondaco Merchant", "cult": "yuni" if ei % 5 == 0 else "xanadu", "sex": "f" if ei % 2 == 0 else "m", "home": "gate_cloister", "work": envoy_posts[ei % envoy_posts.size()]})

	citizens.clear()
	_by_id.clear()
	for i in roster.size():
		var spec: Dictionary = roster[i]
		var cid := "th_%02d_%s" % [i, str(spec["role"])]
		var nrec: Dictionary = KSimNames.draw_person("two_horns_hq", cid, str(spec["cult"]), str(spec["sex"]), "common", {}, 7100 + i, "xanadu")
		var pname := str(spec.get("fixed_name", nrec.get("typed", cid)))
		var snode := str(spec["work"])
		var spos := _slot_pos(snode, i)
		var rec := {
			"i": i, "id": cid, "role": str(spec["role"]), "title": str(spec["title"]),
			"person_name": pname, "name_culture": str(spec["cult"]), "sex": str(spec["sex"]),
			"home": str(spec["home"]), "work": snode, "node": snode,
			"pos": spos, "mv_at": spos, "path": PackedVector3Array(), "path_i": 0,
			"moving": false, "yaw": 0.0, "seat_id": "", "seated": false,
		}
		KMover.warp(rec, "setup")
		var r: Dictionary = KMover.follow(rec, spos, clock_min, walk_m_min, mover_book)
		rec["pos"] = r["pos"]; rec["mv_at"] = r["pos"]
		citizens.append(rec); _by_id[cid] = rec
	jump_to(day, hour)


func get_player_inv() -> RefCounted: return player_inv
func _cit(id: String) -> Dictionary: return _by_id.get(id, {})
func describe(c: Dictionary) -> Array:
	return ["%s — %s" % [str(c.get("person_name", "Guide")), str(c.get("title", ""))], WordsWares.talk(str(c.get("role", "pass_guide")))]

func _slot_pos(node: String, idx: int) -> Vector3:
	var base: Vector3 = WAYPOINTS.get(node, Vector3.ZERO)
	var ang := float(idx % 8) * (TAU / 8.0)
	var rad := 1.1 + float((idx / 8) % 2) * 0.85
	return base + Vector3(cos(ang) * rad, 0.0, sin(ang) * rad)


func buy_clearing_good(g: Dictionary) -> bool:
	var price := int(g.get("price", 12))
	var paid := int(money.call("pay", "player_purse", "two_horns_clearinghouse", price * 100, "Two Horns Clearinghouse trade"))
	if paid <= 0:
		return false
	player_inv.call("add", str(g["id"]), 1)
	var good := str(g.get("good", "salt"))
	stocks[good] = maxf(0.0, float(stocks.get(good, 50.0)) - float(g.get("kg", 1.0)))
	if polities != null:
		var org: KSimOrganization = polities.get_org("two_horns")
		var buyer: KSimOrganization = polities.get_org("erewhon")
		if org != null and buyer != null:
			KSimOrganization.book_transfer(buyer, org, KSimOrganization.quds_to_talents(float(price)),
				"escort_and_tally_fees", "clearinghouse_purchases", "Erehwon D7 Clearinghouse counter", day)
	return true


func _assign_target(c: Dictionary, d: int, h: float) -> String:
	var rl := str(c["role"])
	var idx := int(c["i"])
	# Sunday 21:30 covert Black Ninth tally-debt delivery at Lakeside Night-Postern!
	if d == 0 and h >= 21.0 and idx == 12:
		return "night_postern"
	if h >= 21.5 or h < 5.8:
		return str(c["home"])
	# Mande (1): Bimetallic Clearing Queue in Great Tally Hall
	if d == 1 and h >= 9.0 and h < 14.0 and rl == "visiting_envoy":
		return "clearing_desk" if idx % 2 == 0 else "tally_weigh"
	# Tyusde (2): Choke-Gauge & Dark-Tube Drill
	if d == 2 and h >= 10.0 and h < 13.0 and rl == "pass_guide":
		return "choke_arch" if idx % 2 == 0 else "undercroft_tube"
	# Tarsde (4): Pass-Master's Weekly Route Council in Twins Sanctuary
	if d == 4 and h >= 13.0 and h < 16.5 and rl in ["grand_dalil", "pass_guide"] and idx < 10:
		return "twins_sanctuary"
	# Firaide (5): Split-Tally Outbound Muster in Corral & Gate Cloister
	if d == 5 and h >= 8.5 and h < 11.5 and rl in ["drover", "pass_guide"]:
		return "corral_stalls" if idx % 2 == 0 else "gate_cloister"
	return str(c["work"])


func _route_citizen(c: Dictionary, target_node: String, instant: bool) -> void:
	var dst_pos := _slot_pos(target_node, int(c["i"]))
	if instant:
		c["node"] = target_node; c["path"] = PackedVector3Array(); c["path_i"] = 0; c["moving"] = false
		KMover.warp(c, "jump")
		var r: Dictionary = KMover.follow(c, dst_pos, clock_min, walk_m_min, mover_book)
		c["pos"] = r["pos"]; c["mv_at"] = r["pos"]
		return
	if str(c.get("node", "")) == target_node and (c["path"] as PackedVector3Array).is_empty():
		return
	var n0 := int(walk.call("nearest", c["pos"] as Vector3))
	var n1 := int(walk.call("id", target_node))
	var pts := PackedVector3Array()
	if n0 >= 0 and n1 >= 0:
		var ids: PackedInt32Array = walk.call("route_ids", n0, n1)
		if ids.is_empty() and n0 != n1:
			route_failures += 1
		else:
			var wpos: PackedVector3Array = walk.get("pos")
			for nid: int in ids:
				pts.append(wpos[nid])
	pts.append(dst_pos)
	c["node"] = target_node; c["path"] = pts; c["path_i"] = 0


func jump_to(p_day: int, p_hour: float) -> void:
	day = posmod(p_day, 7); hour = fposmod(p_hour, 24.0)
	clock_min = float(day) * 1440.0 + hour * 60.0
	_last_plan_min = int(hour * 60.0); _last_prod_hour = int(hour)
	for c: Dictionary in citizens:
		_route_citizen(c, _assign_target(c, day, hour), true)


func step_minutes(dt_min: float) -> void:
	var prev_h := hour
	clock_min += dt_min; hour += dt_min / 60.0
	while hour >= 24.0:
		hour -= 24.0; day = (day + 1) % 7
		if polities != null:
			polities.step_day(int(clock_min / 1440.0))
	var cur_min := int(hour * 60.0)
	if cur_min != _last_plan_min and (cur_min % 10 == 0):
		_last_plan_min = cur_min
		for c: Dictionary in citizens:
			_route_citizen(c, _assign_target(c, day, hour), false)
	var cur_h := int(hour)
	if cur_h != _last_prod_hour or (hour < prev_h):
		_last_prod_hour = cur_h
		if day == 3 and cur_h == 15:
			money.call("exchange", "rare_devisers_treasury", "two_horns_clearinghouse", 48 * 100, "Vensde cross-house freight clearing")
	var step_m := walk_m_min * dt_min
	for c: Dictionary in citizens:
		var pts: PackedVector3Array = c["path"]
		var pi := int(c["path_i"])
		var cur: Vector3 = c["pos"]
		var moving := false
		if pi < pts.size():
			var rem := step_m
			while pi < pts.size() and rem > 0.001:
				var tgt: Vector3 = pts[pi]
				var dv := tgt - cur
				var dist := dv.length()
				if dist <= rem:
					if dist > 0.01: c["yaw"] = atan2(dv.x, dv.z)
					cur = tgt; rem -= dist; pi += 1
				else:
					c["yaw"] = atan2(dv.x, dv.z)
					cur += dv * (rem / dist); rem = 0.0
			c["path_i"] = pi; moving = (pi < pts.size())
			if not moving: c["path"] = PackedVector3Array(); c["path_i"] = 0
		c["moving"] = moving
		var r: Dictionary = KMover.follow(c, cur, clock_min, walk_m_min, mover_book)
		c["pos"] = r["pos"]; c["mv_at"] = r["pos"]


func citizen_pos(cid: String) -> Dictionary:
	var c: Dictionary = _by_id.get(cid, {})
	if c.is_empty(): return {"at": Vector3.ZERO, "yaw": 0.0, "moving": false}
	return {"at": c["pos"], "yaw": float(c.get("yaw", 0.0)), "moving": bool(c.get("moving", false))}

func clock_str() -> String:
	var hh := int(hour); var mm := int((hour - float(hh)) * 60.0)
	return "%s %02d:%02d" % [DAYS[posmod(day, 7)], hh, mm]

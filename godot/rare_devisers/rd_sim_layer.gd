extends Node3D
## SEVEN-DAY EMBODIED SIMULATION OF THE HOUSE OF THE RARE DEVISERS HQ (2026-12-30).
##   - 52 citizens (`rare_deviser_theodiga`, `house_rare_devisers`, `mint_assessor`, `historians:monk` HM-04,
##     hired Theodiga Salvager haulers stopping strictly west of the brass portal line, and Bore Askari)
##   - KMover + KTownWalk at KGamePace speed (`0` catchups, `0` route failures)
##   - Conserved `KMoney` (`1 Izani Talent = 12 Xanadui qud`) synced live to `rare_devisers` & `xanadu_sultanate`!

const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const WordsWares := preload("res://rare_devisers/rd_words_wares.gd")

const DAYS := ["Sanḍē", "Manḍē", "Ṭyūsḍē", "Vensḍē", "Tarsḍē", "Firaiḍē", "Sa'arḍē"]
const QUD_TALENT := 1.0 / 12.0

const WAYPOINTS := {
	"salvager_gantry":  Vector3(-21.0,  0.0,  8.0), # West of x=-13 brass line!
	"portal_threshold": Vector3( -9.5,  0.0, -4.2),
	"haulage_turntable":Vector3( 14.0,  0.0,  5.4),
	"licence_gate":     Vector3( 33.5,  0.0, -4.2),
	"nine_lamp_mid":    Vector3( 56.0,  0.0,  2.8),
	"fifth_scales":     Vector3(  6.0,  0.4, 24.0),
	"rotunda_stair":    Vector3( 26.0,  0.4, 18.0),
	"devising_lathes":  Vector3( 12.0,  0.4,-24.0),
	"outfitting_store": Vector3(-20.0,  0.4,-26.0),
	"hm04_gallery":     Vector3( 22.5,  5.6, 30.0),
	"vault_bridge":     Vector3( 28.0,  5.6,  0.0),
	"conclave_table":   Vector3( 14.0,  5.6,-28.0),
	"dam_loggia":       Vector3(  4.0, 10.0,-28.0),
}

const EDGES := [
	["salvager_gantry", "portal_threshold"],
	["portal_threshold", "haulage_turntable"],
	["haulage_turntable", "licence_gate"],
	["licence_gate", "nine_lamp_mid"],
	["haulage_turntable", "fifth_scales"],
	["fifth_scales", "rotunda_stair"],
	["rotunda_stair", "hm04_gallery"],
	["hm04_gallery", "vault_bridge"],
	["vault_bridge", "conclave_table"],
	["conclave_table", "dam_loggia"],
	["haulage_turntable", "devising_lathes"],
	["devising_lathes", "outfitting_store"],
	["portal_threshold", "outfitting_store"],
]

const ROLE_OUTFITS := {
	"arch_deviser":      [["xanadu", "rare_deviser_theodiga"], ["xanadu", "house_rare_devisers"]],
	"deviser_artificer": [["xanadu", "house_rare_devisers"], ["xanadu", "rare_deviser_theodiga"]],
	"mint_assessor":     [["xanadu", "mint_assessor"], ["xanadu", "rich"]],
	"hm04_monk":         [["historians", "monk"]],
	"salvager_hauler":   [["xanadu", "koldlod_miner"], ["xanadu", "town"]],
	"bore_askari":       [["xanadu", "askari"]],
}

const PUPPET_MATS := {
	"arch_deviser":      {"coat": "rd.teal.coat", "trim": "rd.brass",   "skin": "rd.skin.xan", "boot": "rd.leather", "metal": "rd.brass",  "hat": "goggles", "prop": "staff"},
	"deviser_artificer": {"coat": "rd.teal.coat", "trim": "rd.bronze",  "skin": "rd.skin.xan", "boot": "rd.leather", "metal": "rd.bronze", "hat": "goggles", "prop": "wrench"},
	"mint_assessor":     {"coat": "rd.lime",      "trim": "rd.gilt",    "skin": "rd.skin.xan", "boot": "rd.leather", "metal": "rd.gilt",   "hat": "turban",  "prop": "ledger"},
	"hm04_monk":         {"coat": "rd.saffron",   "trim": "rd.gilt",    "skin": "rd.skin.xan", "boot": "rd.leather", "metal": "rd.brass",  "hat": "turban",  "prop": "ledger"},
	"salvager_hauler":   {"coat": "rd.salvage",   "trim": "rd.iron.corr","skin":"rd.skin.xan", "boot": "rd.leather", "metal": "rd.iron.corr","hat":"cork",    "prop": "wrench"},
	"bore_askari":       {"coat": "rd.basalt",    "trim": "rd.brass",   "skin": "rd.skin.xan", "boot": "rd.leather", "metal": "rd.iron.corr","hat":"turban",  "prop": "spear"},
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
var royal_fifths_remitted: int = 0
var stocks := {"scrap": 780.0, "sulfur": 340.0, "wax": 210.0, "lenses": 64.0, "tools": 145.0, "rarities": 18.0}


static func pieces_present() -> bool: return Crowd.has_character_pieces()
static func puppet_mats_for(c: Dictionary) -> Dictionary: return PUPPET_MATS.get(str(c.get("role", "deviser_artificer")), PUPPET_MATS["deviser_artificer"])

static func spawn_specs_for(cits: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in cits.size():
		var c: Dictionary = cits[i]
		var opts: Array = ROLE_OUTFITS.get(str(c["role"]), ROLE_OUTFITS["deviser_artificer"])
		var pair: Array = opts[i % opts.size()]
		out.append({
			"id": "RareDevisers_%02d" % i, "people": str(pair[0]), "tier": str(pair[1]),
			"body": "mpfb_female" if str(c["sex"]) == "f" else "mpfb_male",
			"seed": 81000 + i * 139, "group": "rare_devisers",
			"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]},
		})
	return out

static func build_crowd_actor(c: Dictionary, at: Vector3, yaw: float, sitting: bool, t: float) -> Dictionary:
	var i := int(c.get("i", 0))
	var opts: Array = ROLE_OUTFITS.get(str(c["role"]), ROLE_OUTFITS["deviser_artificer"])
	var pair: Array = opts[i % opts.size()]
	var clips := ["craft_bench", "ops_cipher_write", "talk_open", "ual_talk"]
	var clip: String = "ual_sit_talk" if sitting else str(clips[int(floor(t * 0.14 + float(i))) % clips.size()])
	return {
		"id": str(c["id"]), "seed": 81000 + i * 139, "people": str(pair[0]), "tier": str(pair[1]),
		"body": "mpfb_female" if str(c["sex"]) == "f" else "mpfb_male",
		"scale": 1.0, "pos": at, "yaw": yaw, "clip": clip, "sitting": sitting,
		"else_map": {"rare_deviser_theodiga": ["xanadu", "guild"], "house_rare_devisers": ["xanadu", "guild"], "mint_assessor": ["xanadu", "guild"], "koldlod_miner": ["xanadu", "town"], "monk": ["xanadu", "guild"]},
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
		["rare_devisers_treasury",      "treasury", 1656000],
		["sultanate_imperial_treasury", "treasury", 1200000],
		["order_history_monks_treasury","treasury",  360000],
		["theodiga_salvagers_purse",    "purse",     280000],
		["player_purse",                "purse",     240000],
	]:
		money.call("account", {"id": str(a_spec[0]), "currency": "qud", "kind": str(a_spec[1]), "settlement": "theodiga"})
		money.call("mint", str(a_spec[0]), int(a_spec[2]), "opening balance")
	money.call("open_books")
	player_inv = KInventory.new(20.0)

	# 52 Citizens: 1 Arch-Deviser + 22 Artificers/Storekeepers + 4 Sultanate Mint Assessors + 5 HM-04 Monks + 14 Salvagers + 6 Bore Askari
	var roster: Array[Dictionary] = [
		{"role": "arch_deviser", "title": "Arch-Deviser of Theodiga", "cult": "xanadu", "sex": "f", "home": "conclave_table", "work": "conclave_table", "fixed_name": "Sar-Aliwiyā Dõ"},
	]
	var art_posts := ["devising_lathes", "haulage_turntable", "nine_lamp_mid", "outfitting_store", "fifth_scales"]
	for ai in 22:
		roster.append({"role": "deviser_artificer", "title": "Chartered Artificer of the Bore", "cult": "xanadu", "sex": "m" if ai % 2 == 0 else "f", "home": "devising_lathes", "work": art_posts[ai % art_posts.size()]})
	for mi in 4:
		roster.append({"role": "mint_assessor", "title": "Sultanate Royal Fifth Assessor", "cult": "xanadu", "sex": "m" if mi % 2 == 0 else "f", "home": "fifth_scales", "work": "fifth_scales"})
	for hi in 5:
		roster.append({"role": "hm04_monk", "title": "Saffron History Monk Co-Cataloguer (HM-04)", "cult": "historians", "sex": "m" if hi % 2 == 0 else "f", "home": "hm04_gallery", "work": "hm04_gallery" if hi < 3 else "fifth_scales"})
	# Salvagers NEVER cross east of `salvager_gantry` (`x = -21.0 < -13.0` brass boundary line!)
	for si in 14:
		roster.append({"role": "salvager_hauler", "title": "Theodiga Dam Salvager Hauler", "cult": "xanadu", "sex": "m" if si % 3 != 1 else "f", "home": "salvager_gantry", "work": "salvager_gantry"})
	for bi in 6:
		roster.append({"role": "bore_askari", "title": "Royal Bore-Licence Warden", "cult": "xanadu", "sex": "m" if bi % 2 == 0 else "f", "home": "licence_gate", "work": "licence_gate" if bi < 4 else "portal_threshold"})

	citizens.clear(); _by_id.clear()
	for i in roster.size():
		var spec: Dictionary = roster[i]
		var cid := "rd_%02d_%s" % [i, str(spec["role"])]
		var nrec: Dictionary = KSimNames.draw_person("rare_devisers_hq", cid, str(spec["cult"]), str(spec["sex"]), "common", {}, 8100 + i, "xanadu")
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
	return ["%s — %s" % [str(c.get("person_name", "Deviser")), str(c.get("title", ""))], WordsWares.talk(str(c.get("role", "deviser_artificer")))]

func _slot_pos(node: String, idx: int) -> Vector3:
	var base: Vector3 = WAYPOINTS.get(node, Vector3.ZERO)
	var ang := float(idx % 8) * (TAU / 8.0)
	var rad := 1.1 + float((idx / 8) % 2) * 0.85
	return base + Vector3(cos(ang) * rad, 0.0, sin(ang) * rad)


func remit_royal_fifth(gross_qud := 120) -> int:
	var fifth_qud := int(round(float(gross_qud) * 0.20))
	var paid := int(money.call("exchange", "rare_devisers_treasury", "sultanate_imperial_treasury", fifth_qud * 100, "20% Royal Fifth Bore Rarity Assay"))
	if paid > 0:
		royal_fifths_remitted += 1
		if polities != null:
			var rd_org: KSimOrganization = polities.get_org("rare_devisers")
			var xs_org: KSimOrganization = polities.get_org("xanadu_sultanate")
			if rd_org != null and xs_org != null:
				KSimOrganization.book_transfer(rd_org, xs_org, KSimOrganization.quds_to_talents(float(fifth_qud)),
					"royal_fifth", "royal_fifth_and_licences", "Theodiga Bore Royal Fifth", day)
	return fifth_qud


func buy_outfitting_good(g: Dictionary) -> bool:
	var price := int(g.get("price", 20))
	var paid := int(money.call("pay", "player_purse", "rare_devisers_treasury", price * 100, "Rare Devisers Outfitting Store"))
	if paid <= 0:
		return false
	player_inv.call("add", str(g["id"]), 1)
	var good := str(g.get("good", "lenses"))
	stocks[good] = maxf(0.0, float(stocks.get(good, 30.0)) - float(g.get("kg", 1.0)))
	if polities != null:
		var org: KSimOrganization = polities.get_org("rare_devisers")
		var buyer: KSimOrganization = polities.get_org("theodiga")
		if org != null and buyer != null:
			KSimOrganization.book_transfer(buyer, org, KSimOrganization.quds_to_talents(float(price)),
				"trade_sales", "expedition_outfitting", "Theodiga Outfitting counter", day)
	return true


func _assign_target(c: Dictionary, d: int, h: float) -> String:
	var rl := str(c["role"])
	var idx := int(c["i"])
	# Salvagers NEVER cross east of `salvager_gantry`!
	if rl == "salvager_hauler":
		return "salvager_gantry"
	if h >= 21.5 or h < 5.8:
		return str(c["home"])
	# Mande (1): Nine-Lamp Bore Haulage Shift
	if d == 1 and h >= 8.5 and h < 13.0 and rl == "deviser_artificer" and idx % 2 == 0:
		return "nine_lamp_mid"
	# Tarsde (4): Royal Fifth Assay & HM-04 Co-Cataloguing Session in Rotunda!
	if d == 4 and h >= 13.0 and h < 17.0 and rl in ["arch_deviser", "mint_assessor", "hm04_monk"]:
		return "fifth_scales"
	# Firaide (5): Artificer Licence Conclave upstairs
	if d == 5 and h >= 14.0 and h < 17.0 and rl in ["arch_deviser", "deviser_artificer"] and idx < 8:
		return "conclave_table"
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
		if day == 1 and cur_h == 11:
			money.call("exchange", "rare_devisers_treasury", "theodiga_salvagers_purse", 36 * 100, "Portal-yard Salvager scrap purchase")
		if day == 4 and cur_h == 15:
			remit_royal_fifth(120)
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

extends Node
## Embodied Qiblai Prismarchy Kora Pilgrimage, Avenues, Monasteries & Oilfield Sim (`godot/qiblai/qb_sim.gd`).
## Populates Qiblai's Sacred Precinct & Gate Markets with ~110 living monks, pilgrims, healers, guards & citizens!

const Kit := preload("res://sanctum/sn_kit.gd")
const QbMats := preload("res://qiblai/qb_mats.gd")
const Parts := preload("res://qiblai/qb_parts.gd")

var money := {"decree_treasury": 9500.0, "monasteries": 3200.0, "oil_guild": 2400.0, "pilgrim_waqf": 1800.0}
var initial_sum := 0.0
var kora_turns := 0
var oil_barrels := 0.0
var population := 480
var sim_time := 0.0
var crowd: KratorSimCrowd = null
var _acc := 0.0
var _kora_cits: Array = []
var _robed_walkers: Array = []
var _robed_root: Node3D = null
var _day_crowd_root: Node3D = null
var _night_crowd_root: Node3D = null
var _is_night_crowd := false

const VENUE_PLACES := {
	"transshipment_caravanserai": {"name": "Catch Tank-Wagon & Camel Transshipment Caravanserai", "kind": "transshipment_yard",
		"role": "warehouse", "store": "oil_barrels", "tiers": ["caravaneer", "town"]},
	"magistrate_court": {"name": "Prismatic Council Magistrate Tribunal", "kind": "magistrate_court", "role": "civic",
		"tiers": ["priest", "town"]},
	"order_chapterhouse": {"name": "Order of Historians HM-03 Saffron Spoke Monastery", "kind": "order_chapterhouse",
		"role": "religious", "tiers": ["monk_gold", "monk_gold"]},
	"mercenary_bourse": {"name": "Two Horns Muster Court (Mercenary Bourse #6-South)", "kind": "mercenary_bourse", "role": "hall",
		"tiers": ["hired_musketeer", "askari"]},
}
var places: Array = []


func setup(host: Node3D, base_y: float) -> void:
	initial_sum = 0.0
	for v: Variant in money.values():
		initial_sum += float(v)
	_kora_cits.clear()
	var y_pr := base_y - 2.20   # Y_PRECINCT = -1898.40
	var tiers := ["monk_red", "monk_gold", "monk_teal", "monk_violet", "priest", "town"]

	# 1. Kora Square Circumambulation Pilgrims & Monks (32 walkers along Kora ring & Temple approach!)
	for i in range(32):
		var a := float(i) * TAU / 32.0
		var r := 49.5 + float(i % 4) * 2.2
		var p0 := Vector3(sin(a) * r, base_y + 0.1, cos(a) * r)
		var a_next := a + 0.52
		var p1 := Vector3(sin(a_next) * r, base_y + 0.1, cos(a_next) * r)
		_kora_cits.append({"tier": tiers[i % tiers.size()], "home": p0, "work": p1})

	# 2. Hero Sightline Monks, Pilgrims & Healers (clearly visible walking the Temple approach, Kora Hero Wheels, South Avenue, Saffron Gate & White Lily Court!)
	var hero_walkers := [
		# Rainbow Temple South Approach & Kora Square (visible in shots 03, 04, 08, 09!)
		[Vector3(3.5, base_y + 0.1, 42.0),  Vector3(-3.5, base_y + 0.1, 36.5), "monk_red"],
		[Vector3(-4.2, base_y + 0.1, 45.5), Vector3(2.8, base_y + 0.1, 39.0),  "monk_gold"],
		[Vector3(9.5, base_y + 0.1, 46.0),  Vector3(16.0, base_y + 0.1, 49.0), "priest"],
		[Vector3(-9.5, base_y + 0.1, 59.5), Vector3(-2.0, base_y + 0.1, 61.5), "monk_teal"],
		[Vector3(-15.5, base_y + 0.1, 60.5),Vector3(-7.0, base_y + 0.1, 62.5), "monk_gold"],
		[Vector3(6.0, base_y + 0.1, 62.0),  Vector3(18.0, base_y + 0.1, 62.5), "monk_violet"],
		[Vector3(2.5, base_y + 0.1, 51.5),  Vector3(5.2, base_y + 0.1, 50.8),  "monk_blue"],
		[Vector3(-6.2, base_y + 0.1, 52.5), Vector3(-9.0, base_y + 0.1, 54.0), "town"],
		[Vector3(14.5, base_y + 0.1, 56.5), Vector3(11.8, base_y + 0.1, 57.5), "monk_green"],
		[Vector3(-18.5, base_y + 0.1, 57.0),Vector3(-15.0, base_y + 0.1, 58.2),"caravaneer"],
		# Extra Kora Hero Prayer-Wheel devotees & conversing pilgrim pairs (`03`, `08`, `09`)!
		[Vector3(-10.8, base_y + 0.1, 61.2),Vector3(-11.4, base_y + 0.1, 63.0),"monk_red"],
		[Vector3(-13.8, base_y + 0.1, 60.2),Vector3(-14.6, base_y + 0.1, 62.2),"priest"],
		[Vector3(10.8, base_y + 0.1, 60.4), Vector3(11.6, base_y + 0.1, 62.4), "monk_gold"],
		[Vector3(-4.0, base_y + 0.1, 57.2), Vector3(-1.2, base_y + 0.1, 58.8), "town"],
		[Vector3(4.5, base_y + 0.1, 56.0),  Vector3(7.2, base_y + 0.1, 57.6),  "monk_teal"],
		[Vector3(18.5, base_y + 0.1, 52.0), Vector3(16.0, base_y + 0.1, 54.0), "monk_violet"],
		# South Cardinal Avenue under Parabolic Arch (lively pilgrimage procession in `10`, `11`!)
		[Vector3(-2.2, y_pr + 0.1, 198.0),  Vector3(-2.2, y_pr + 0.1, 178.0),  "monk_teal"],
		[Vector3(2.4, y_pr + 0.1, 192.0),   Vector3(2.4, y_pr + 0.1, 170.0),   "monk_gold"],
		[Vector3(-3.8, y_pr + 0.1, 184.0),  Vector3(-1.2, y_pr + 0.1, 162.0),  "town"],
		[Vector3(1.6, y_pr + 0.1, 172.0),   Vector3(1.6, y_pr + 0.1, 152.0),   "priest"],
		[Vector3(-0.8, y_pr + 0.1, 204.0),  Vector3(-1.4, y_pr + 0.1, 190.0),  "monk_red"],
		[Vector3(3.4, y_pr + 0.1, 201.0),   Vector3(2.8, y_pr + 0.1, 186.0),   "caravaneer"],
		[Vector3(-4.2, y_pr + 0.1, 195.0),  Vector3(-3.5, y_pr + 0.1, 181.0),  "monk_violet"],
		# Saffron Parabolic Gate Approach (SPREAD WIDE ON OPPOSITE FLANKS — ZERO twin-monk stacking column in `18`/`19`!)
		[Vector3(84.5, y_pr + 0.1, -96.5),  Vector3(90.5, y_pr + 0.1, -102.5), "monk_gold"],
		[Vector3(99.5, y_pr + 0.1, -87.0),  Vector3(105.5, y_pr + 0.1, -93.0), "monk_red"],
		[Vector3(92.0, y_pr + 0.1, -86.0),  Vector3(95.0, y_pr + 0.1, -88.5),  "town"],
		# White Lily Hospital Physic Garden Courtyard (visible in shots 20, 30!)
		[Vector3(-114.0, y_pr + 1.0, -114.0), Vector3(-118.0, y_pr + 1.0, -121.0), "priest"],
		[Vector3(-119.0, y_pr + 1.0, -113.0), Vector3(-113.0, y_pr + 1.0, -119.0), "town"],
		[Vector3(-112.0, y_pr + 1.0, -121.0), Vector3(-121.0, y_pr + 1.0, -118.0), "priest"],
	]
	for hw: Array in hero_walkers:
		_kora_cits.append({"tier": str(hw[2]), "home": hw[0], "work": hw[1]})
	for wi in range(8):
		var side := float(wi % 4) * PI * 0.5
		var b := Basis(Vector3.UP, side)
		var sx := -1.0 if wi < 4 else 1.0
		var p0 := b * Vector3(sx * 16.5, base_y + 0.1, 61.5)
		var p1 := b * Vector3(sx * 32.0, base_y + 0.1, 63.5)
		_kora_cits.append({"tier": tiers[wi % 4], "home": p0, "work": p1})

	# 3. All 4 Cardinal Processional Avenues (24 monks, pilgrims & merchants walking toward the Rainbow Temple!)
	var ave_tiers := ["monk_teal", "monk_gold", "monk_red", "monk_violet"]
	for side_i in range(4):
		var b := Basis(Vector3.UP, float(side_i) * PI * 0.5)
		for k_i in range(6):
			var lane_x := (-3.6 + float(k_i % 3) * 3.6) + (0.6 if k_i >= 3 else -0.6)
			var z0 := 102.0 + float(k_i) * 18.0
			var z1 := z0 + (18.0 if k_i % 2 == 0 else -16.0)
			var p0 := b * Vector3(lane_x, y_pr + 0.1, z0)
			var p1 := b * Vector3(lane_x, y_pr + 0.1, z1)
			_kora_cits.append({"tier": ave_tiers[side_i] if k_i % 2 == 0 else "town", "home": p0, "work": p1})

	# 4. All 8 Monastery Courtyards & Thresholds (24 Order-matched monks, healers & scholars!)
	var mon_spots := [
		# Saffron History Monks Gate (+116, -116): well-spaced scholars inside courtyard & side cloister (ZERO axis stacking!)
		[Vector3(111.0, y_pr + 1.0, -118.0), Vector3(118.0, y_pr + 1.0, -124.0), "monk_gold"],
		[Vector3(120.5, y_pr + 1.0, -110.5), Vector3(125.0, y_pr + 1.0, -117.0), "monk_gold"],
		[Vector3(114.5, y_pr + 1.0, -121.0), Vector3(121.0, y_pr + 1.0, -125.0), "priest"],
		# White Lily Hospital (-116, -116): healers & patients walking the Physic Garden courtyard!
		[Vector3(-112.0, y_pr + 1.0, -112.0), Vector3(-120.0, y_pr + 1.0, -114.0), "priest"],
		[Vector3(-118.0, y_pr + 1.0, -120.0), Vector3(-112.0, y_pr + 1.0, -122.0), "priest"],
		[Vector3(-106.0, y_pr + 0.1, -106.0), Vector3(-96.0, y_pr + 0.1, -96.0), "town"],
		# Green Viridian Tea (+116, +116): active tea monks tending terraced rows & carrying harvests (`22`!)
		[Vector3(114.0, y_pr + 1.0, 114.0), Vector3(122.0, y_pr + 1.0, 122.0), "monk_green"],
		[Vector3(119.0, y_pr + 1.0, 112.0), Vector3(113.0, y_pr + 1.0, 118.0), "monk_green"],
		[Vector3(109.0, y_pr + 1.0, 121.0), Vector3(115.0, y_pr + 1.0, 126.0), "monk_green"],
		[Vector3(123.0, y_pr + 1.0, 108.0), Vector3(126.0, y_pr + 1.0, 115.0), "priest"],
		# Blue Azure Dream (-116, +116): lapis astronomers & scholars walking cloister walks cleanly OUTSIDE pool (`24`!)
		[Vector3(-124.0, y_pr + 1.0, 108.0), Vector3(-130.0, y_pr + 1.0, 114.0), "monk_blue"],
		[Vector3(-108.0, y_pr + 1.0, 124.0), Vector3(-114.0, y_pr + 1.0, 130.0), "monk_blue"],
		[Vector3(-118.0, y_pr + 1.0, 104.0), Vector3(-123.0, y_pr + 1.0, 109.0), "monk_blue"],
		# Turquoise South (0, +144): hydraulic scholars & artisans populating fountain court & avenue bridge (`23`!)
		[Vector3(-16.0, y_pr + 1.0, 134.0), Vector3(-22.0, y_pr + 1.0, 148.0), "monk_teal"],
		[Vector3(16.0, y_pr + 1.0, 134.0), Vector3(22.0, y_pr + 1.0, 148.0), "monk_teal"],
		[Vector3(11.0, y_pr + 1.0, 149.0), Vector3(18.0, y_pr + 1.0, 155.0), "monk_teal"],
		[Vector3(24.0, y_pr + 1.0, 139.0), Vector3(21.0, y_pr + 1.0, 147.0), "priest"],
		[Vector3(2.2, y_pr + 0.1, 136.0), Vector3(-2.0, y_pr + 0.1, 150.0), "town"],
		# Gold East (+144, 0): chanters turning the great golden prayer wheel & crossing courtyard (`27`!)
		[Vector3(134.0, y_pr + 1.0, 16.0), Vector3(148.0, y_pr + 1.0, 22.0), "monk_gold"],
		[Vector3(134.0, y_pr + 1.0, -16.0), Vector3(148.0, y_pr + 1.0, -22.0), "monk_gold"],
		[Vector3(154.0, y_pr + 1.0, 11.0), Vector3(160.0, y_pr + 1.0, 17.0), "monk_gold"],
		[Vector3(146.0, y_pr + 1.0, 8.5),  Vector3(152.0, y_pr + 1.0, 13.5), "monk_gold"],
		# Crimson North (0, -144): vigil keepers tending fire courts (`26`!)
		[Vector3(16.0, y_pr + 1.0, -134.0), Vector3(22.0, y_pr + 1.0, -148.0), "monk_red"],
		[Vector3(-16.0, y_pr + 1.0, -134.0), Vector3(-22.0, y_pr + 1.0, -148.0), "monk_red"],
		[Vector3(14.0, y_pr + 1.0, -152.0), Vector3(21.0, y_pr + 1.0, -158.0), "monk_red"],
		# Violet West (-144, 0): martial brothers actively drilling in the sand sparring pit & armory court (`25`!)
		[Vector3(-136.0, y_pr + 1.0, -18.0), Vector3(-148.0, y_pr + 1.0, -12.0), "monk_violet"],
		[Vector3(-136.0, y_pr + 1.0, 18.0), Vector3(-148.0, y_pr + 1.0, 12.0), "monk_violet"],
		[Vector3(-151.0, y_pr + 1.0, -19.0), Vector3(-158.0, y_pr + 1.0, -15.0), "monk_violet"],
		[Vector3(-156.0, y_pr + 1.0, -11.0), Vector3(-161.0, y_pr + 1.0, -18.0), "monk_violet"],
		[Vector3(-140.0, y_pr + 0.1, -2.5),  Vector3(-152.0, y_pr + 0.1, 2.5),  "monk_violet"],
	]
	for ms: Array in mon_spots:
		_kora_cits.append({"tier": str(ms[2]), "home": ms[0], "work": ms[1]})

	# 5. All 4 Corner Meditation Gardens (quiet contemplative walkers strictly on SOLID paved walkways — ZERO walking in water!)
	var garden_walkers := [
		# NE Stone Garden: strictly on the outer paved stone promenade (`z = -155.5`, clear of both raked sand `-159` AND bollards `-158` in `12`!)
		[Vector3(166.0, y_pr + 0.1, -155.5), Vector3(177.5, y_pr + 0.1, -155.5), "monk_red"],
		# SE Lotus Water Garden: strictly along the wide West & North paved stone lakeside promenades (`x = 156.0` & `z = 156.0`)!
		[Vector3(156.2, y_pr + 0.1, 162.0),  Vector3(156.2, y_pr + 0.1, 188.0),  "monk_gold"],
		[Vector3(162.0, y_pr + 0.1, 156.2),  Vector3(188.0, y_pr + 0.1, 156.2),  "monk_teal"],
		[Vector3(-176.0, y_pr + 0.1, 165.0), Vector3(-165.0, y_pr + 0.1, 176.0), "monk_violet"],
		[Vector3(-168.0, y_pr + 0.1, -168.0), Vector3(-176.0, y_pr + 0.1, -166.0), "monk_violet"],
		[Vector3(-172.0, y_pr + 0.1, 186.0), Vector3(-186.0, y_pr + 0.1, 176.0), "monk_teal"],
	]
	for gw: Array in garden_walkers:
		_kora_cits.append({"tier": str(gw[2]), "home": gw[0], "work": gw[1]})

	# 6. Populated Ceremonial Interiors: Quiet Attending Monks in the Grand Prismatic Council Chamber (`05`–`07`)
	#    & Tending White Lily Healers in the Luminous Patient Ward (`21`)! (Sultan's 9th Seat stays canonically EMPTY!)
	var y_cc := base_y + 3.62   # Council Chamber floor (-1892.58)
	var cc_monks := [
		# Attending Crimson, Gold, Turquoise, Blue, Violet & Green Order monks cleanly clear of camera `07` lens (ZERO clipped hat!)
		[Vector3(-7.4, y_cc, -6.2), Vector3(-6.2, y_cc, -5.0), "monk_red"],
		[Vector3(5.4, y_cc, -9.2),  Vector3(4.2, y_cc, -8.4),  "monk_gold"],
		[Vector3(-10.2, y_cc, 2.2), Vector3(-9.2, y_cc, 1.2),  "monk_violet"],
		[Vector3(10.2, y_cc, 2.4),  Vector3(9.0, y_cc, 1.4),   "monk_teal"],
		[Vector3(-5.8, y_cc, 8.8),  Vector3(-4.2, y_cc, 8.2),  "monk_blue"],
		[Vector3(5.8, y_cc, 8.6),   Vector3(4.4, y_cc, 8.0),   "monk_green"],
	]
	for cm: Array in cc_monks:
		_kora_cits.append({"tier": str(cm[2]), "home": cm[0], "work": cm[1], "interior_y": y_cc})

	# White Lily Hospital West Patient Ward (-116, -116 rotated +45°, local aisle x = -19.2, z = -10..+10 -> world coords!)
	var wh_basis := Basis(Vector3.UP, atan2(116.0, 116.0))
	var wh_orig := Vector3(-116.0, y_pr + 0.92, -116.0)
	for wi_h: Array in [[Vector3(-19.4, 0.0, -7.5), Vector3(-19.4, 0.0, -2.5), "priest"],
		[Vector3(-19.2, 0.0, 1.0), Vector3(-19.2, 0.0, 6.5), "priest"],
		[Vector3(-19.6, 0.0, 8.0), Vector3(-19.6, 0.0, 12.0), "town"]]:
		var wp0 := wh_orig + wh_basis * (wi_h[0] as Vector3)
		var wp1 := wh_orig + wh_basis * (wi_h[1] as Vector3)
		_kora_cits.append({"tier": str(wi_h[2]), "home": wp0, "work": wp1, "interior_y": y_pr + 0.92})

	# 7. Bustling Lay Quarter Ring Boulevards, Markets & Gardens (`32`, `01`, `02`: 32 merchants, shoppers & townsfolk!)
	for side_i in range(4):
		var b := Basis(Vector3.UP, float(side_i) * PI * 0.5)
		for mi in range(3):
			var p0 := b * Vector3(-4.0 + float(mi) * 4.0, -1899.9, 244.0 + float(mi) * 32.0)
			var p1 := b * Vector3(-4.0 + float(mi) * 4.0, -1899.9, 266.0 + float(mi) * 30.0)
			_kora_cits.append({"tier": "town" if mi != 1 else "caravaneer", "home": p0, "work": p1})
		# Bustling SE Lay Quarter Ring Streets (`z=230`, `z=282`, cross-lane `x=198`) & Bazaar crowds directly visible in `32_lay_quarters_gardens_day.png`!
		for bu: float in [-185.0, -145.0, -95.0, -45.0, 45.0, 95.0, 122.0, 138.0, 152.0, 166.0, 180.0, 194.0]:
			var p0 := b * Vector3(bu, -1899.9, 229.5)
			var p1 := b * Vector3(bu + 12.0, -1899.9, 231.5)
			_kora_cits.append({"tier": "monk_gold" if int(abs(bu)) % 3 == 0 else ("caravaneer" if int(abs(bu)) % 2 == 0 else "monk_teal"), "home": p0, "work": p1})
			var q0 := b * Vector3(bu - 6.0, -1899.9, 280.5)
			var q1 := b * Vector3(bu + 10.0, -1899.9, 283.5)
			_kora_cits.append({"tier": "monk_red" if int(abs(bu)) % 3 == 0 else ("caravaneer" if int(abs(bu)) % 2 == 1 else "town"), "home": q0, "work": q1})
	# Extra dense lively SE Bazaar & Courtyard Market crowd directly in shot `32` foreground (`x = 128..208, z = 232..306`)!
	var se_market_crowd := [
		[Vector3(142.0, -1899.9, 279.5), Vector3(154.0, -1899.9, 282.5), "monk_red"],
		[Vector3(158.0, -1899.9, 284.0), Vector3(146.0, -1899.9, 281.0), "monk_gold"],
		[Vector3(169.0, -1899.9, 279.2), Vector3(181.0, -1899.9, 282.8), "caravaneer"],
		[Vector3(176.0, -1899.9, 284.2), Vector3(165.0, -1899.9, 280.8), "monk_teal"],
		[Vector3(186.0, -1899.9, 280.0), Vector3(195.0, -1899.9, 283.0), "priest"],
		[Vector3(196.5, -1899.9, 290.0), Vector3(199.5, -1899.9, 274.0), "monk_red"],
		[Vector3(198.5, -1899.9, 260.0), Vector3(196.5, -1899.9, 245.0), "monk_gold"],
		[Vector3(146.0, -1899.9, 232.0), Vector3(162.0, -1899.9, 229.0), "monk_violet"],
		[Vector3(168.0, -1899.9, 228.8), Vector3(184.0, -1899.9, 232.2), "caravaneer"],
		[Vector3(150.0, -1899.9, 249.0), Vector3(156.0, -1899.9, 244.0), "monk_teal"],
		[Vector3(134.0, -1899.9, 283.0), Vector3(124.0, -1899.9, 279.5), "monk_gold"],
		[Vector3(128.0, -1899.9, 231.0), Vector3(140.0, -1899.9, 229.5), "priest"],
	]
	for smc: Array in se_market_crowd:
		_kora_cits.append({"tier": str(smc[2]), "home": smc[0], "work": smc[1]})

	var city: Variant = host.get("city")
	_register_places(city.get("placed_lots") as Array if city is RefCounted else [], base_y)
	crowd = host.call("spawn_xanadu_crowd", _kora_cits, "QB")
	if crowd == null and bool(host.get("enable_crowd")) and city is RefCounted:
		var pr: RefCounted = city.get("precinct")
		if pr != null and pr.get("mats") is QbMats:
			_spawn_robed_pilgrims(host, pr.get("mats") as QbMats)


## Graceful, 100% PBR-textured sculpted robed monks, pilgrims, healers & townsfolk when full character `pieces/` are absent.
## Gives authentic human scale, Order robes, peaked pandit hats, staffs, prayer wheels & warm handheld night lanterns across the city!
func _spawn_robed_pilgrims(host: Node3D, mats: QbMats) -> void:
	_robed_root = Node3D.new()
	_robed_root.name = "QiblaiRobedPilgrims"
	add_child(_robed_root)
	_day_crowd_root = Node3D.new()
	_day_crowd_root.name = "DayPilgrims"
	_robed_root.add_child(_day_crowd_root)
	_night_crowd_root = Node3D.new()
	_night_crowd_root.name = "NightVigils"
	_night_crowd_root.visible = false
	_robed_root.add_child(_night_crowd_root)
	_robed_walkers.clear()

	# Tier -> [robe_mat, shawl_mat, hat_mat, has_staff, has_lantern]
	var tier_style := {
		"monk_red":    ["w.cr", "qb.rug.go",    "b.cr",        true,  true],
		"monk_gold":   ["w.sf", "qb.order.blue","qb.gilt.m",   true,  true],
		"monk_green":  ["w.gr", "qb.rug.go",    "b.gr",        true,  false],
		"monk_teal":   ["w.tq", "qb.linen",     "b.tq",        false, true],
		"monk_blue":   ["w.bl", "qb.linen",     "b.bl",        false, true],
		"monk_violet": ["w.vi", "qb.rug.go",    "b.vi",        true,  false],
		"priest":      ["qb.linen", "qb.jade.cloth", "qb.wash",false, true],
		"town":        ["qb.timber", "qb.azure.cloth", "qb.plinth", false, false],
		"caravaneer":  ["qb.banco", "qb.rug.cr", "qb.timber",  true,  true],
	}
	# Pre-bake 1 mesh array per tier using `SnKit` + `QbMats` (100% PBR textured, ZERO untextured StandardMaterial3D!)
	var baked := {}
	for t_key: String in tier_style.keys():
		var st: Array = tier_style[t_key]
		var k := Kit.new()
		var robe_k := str(st[0])
		var shawl_k := str(st[1])
		var hat_k := str(st[2])
		# Sculpted slender natural human silhouette: twin stride boots + tailored pleated monastic robe + draped kasaya mantle + articulated arms & props + contoured head/cap (ZERO black tabletop pawn base disc!)
		k.bx("qb.lacq.k", -0.12, 0.005, -0.04, -0.02, 0.13, 0.15, 0.02)
		k.bx("qb.lacq.k", 0.02, 0.005, -0.14, 0.12, 0.13, 0.05, 0.02)
		var skirt_prof := PackedVector2Array([
			Vector2(0.215, 0.06), Vector2(0.202, 0.28), Vector2(0.178, 0.60), Vector2(0.152, 0.90),
		])
		k.lathe(robe_k, skirt_prof, 16)
		# Contrasting embroidered lower robe hem border + 10 subtle vertical flowing cloth pleats!
		k.prism(shawl_k, Parts.reg_poly(16, 0.222), 0.05, 0.12, {"smooth": true})
		for fi_r in range(10):
			var fa_r := float(fi_r) * TAU / 10.0 + 0.15
			var flare_r := 0.215 + (0.018 if fi_r % 2 == 0 else -0.010)
			k.tube(robe_k, PackedVector3Array([
				Vector3(cos(fa_r) * 0.145, 0.88, sin(fa_r) * 0.145),
				Vector3(cos(fa_r) * 0.185, 0.48, sin(fa_r) * 0.185),
				Vector3(cos(fa_r) * flare_r, 0.07, sin(fa_r) * flare_r),
			]), [0.022, 0.032, 0.040], 5, false)
		# Tailored layered upper tunic, sculpted collar & draped asymmetric monastic shoulder mantle
		var torso_prof := PackedVector2Array([
			Vector2(0.152, 0.90), Vector2(0.188, 1.12), Vector2(0.218, 1.32), Vector2(0.175, 1.41), Vector2(0.072, 1.45),
		])
		k.lathe(robe_k, torso_prof, 14)
		k.taper(shawl_k, Parts.reg_poly(14, 0.236), 1.20, Parts.reg_poly(14, 0.108), 1.43, {"top": true, "smooth": true})
		# Woven gilt cincture sash + diagonal draped kasaya stole with hanging front sash tail!
		k.prism("qb.gilt.m", Parts.reg_poly(14, 0.172), 0.88, 0.96)
		k.bx(shawl_k, -0.055, 0.34, 0.16, 0.055, 0.92, 0.21, 0.01)
		k.tube(shawl_k, PackedVector3Array([
			Vector3(-0.18, 1.39, 0.03), Vector3(-0.12, 1.24, 0.18), Vector3(0.04, 1.07, 0.21), Vector3(0.18, 0.95, 0.07),
		]), [0.084, 0.094, 0.088, 0.072], 8, true)
		k.tube(shawl_k, PackedVector3Array([
			Vector3(-0.18, 1.39, -0.03), Vector3(-0.10, 1.22, -0.17), Vector3(0.06, 1.05, -0.18), Vector3(0.18, 0.95, -0.07),
		]), [0.080, 0.088, 0.082, 0.070], 8, true)
		# Articulated natural asymmetric arms: right holds staff / scroll / bowl, left carries lantern or rests in anjali prayer!
		for sx: float in [-1.0, 1.0]:
			var holding_r := bool(st[3]) and sx > 0.0
			var holding_l := bool(st[4]) and sx < 0.0
			var elbow := Vector3(sx * 0.26, 1.13, 0.08 if holding_r else 0.05)
			var hand := Vector3(sx * (0.21 if (holding_r or holding_l) else 0.06), 1.09 if holding_r else 1.06, 0.24 if holding_r else 0.22)
			k.tube(robe_k, PackedVector3Array([Vector3(sx * 0.21, 1.34, 0.0), elbow, hand]), [0.074, 0.068, 0.048], 7, true)
			# Hanging wide cloth sleeve cuff draping below forearm
			k.taper(robe_k, Parts.reg_poly(7, 0.072, 0.0, Vector2(elbow.x, elbow.z)), elbow.y - 0.14, Parts.reg_poly(7, 0.048, 0.0, Vector2(elbow.x, elbow.z)), elbow.y + 0.02)
			k.ball("qb.skin", hand + Vector3(0.0, 0.0, 0.024), 0.038, 7)
		# Sculpted neck, jaw/chin contour, cranium, dark hair & authentic Order headdress (pandita cap / healer veil / wide merchant hat)!
		k.prism("qb.skin", Parts.reg_poly(8, 0.046), 1.42, 1.50, {"smooth": true})
		k.ball("qb.skin", Vector3(0.0, 1.57, 0.015), 0.092, 10, 1.16)
		k.ball("qb.skin", Vector3(0.0, 1.54, 0.055), 0.055, 8, 0.95)
		k.ball("qb.lacq.k", Vector3(0.0, 1.61, -0.022), 0.090, 8, 1.02)
		if t_key.begins_with("monk_"):
			var hood_prof := PackedVector2Array([
				Vector2(0.104, 1.61), Vector2(0.114, 1.68), Vector2(0.092, 1.75), Vector2(0.042, 1.79), Vector2(0.0, 1.80),
			])
			k.lathe(hat_k, hood_prof, 10)
		elif t_key == "priest":
			# White Lily Healer's white pleated head-veil & celadon medicine bowl held in front!
			k.taper("qb.linen", Parts.reg_poly(10, 0.135, 0.0, Vector2(0.0, -0.03)), 1.44, Parts.reg_poly(10, 0.105, 0.0, Vector2(0.0, -0.01)), 1.68, {"top": true})
			k.lathe_at("qb.ceramic.tq", Vector2(0.0, 0.24), PackedVector2Array([Vector2(0.04, 1.02), Vector2(0.09, 1.08), Vector2(0.08, 1.12)]), 10)
		elif t_key == "town" or t_key == "caravaneer":
			var hat_prof := PackedVector2Array([
				Vector2(0.22, 1.64), Vector2(0.11, 1.68), Vector2(0.085, 1.74), Vector2(0.0, 1.76),
			])
			k.lathe(hat_k, hat_prof, 10)
		# Ringed monk's khakkhara staff (right hand) or open gilded Xanadui scripture scroll + hanging brass lantern!
		if bool(st[3]):
			k.prism("qb.timber", Parts.reg_poly(6, 0.017, 0.0, Vector2(0.22, 0.24)), 0.0, 1.78)
			k.band("qb.gilt", Parts.reg_poly(12, 0.075, 0.0, Vector2(0.22, 0.24)), Parts.reg_poly(12, 0.045, 0.0, Vector2(0.22, 0.24)), 1.82, true)
		elif t_key.begins_with("monk_"):
			# Holding an open gilded Xanadui scripture scroll in both hands!
			k.bx("qb.linen", -0.14, 1.05, 0.24, 0.14, 1.14, 0.28, 0.01)
			k.prism("qb.gilt", Parts.reg_poly(6, 0.018, 0.0, Vector2(-0.15, 0.26)), 1.03, 1.16)
			k.prism("qb.gilt", Parts.reg_poly(6, 0.018, 0.0, Vector2(0.15, 0.26)), 1.03, 1.16)
		if bool(st[4]):
			k.prism("qb.iron", Parts.reg_poly(6, 0.008, 0.0, Vector2(-0.20, 0.26)), 0.90, 1.05)
			k.ball("qb.lamp", Vector3(-0.20, 0.85, 0.26), 0.056, 6)
			k.prism("qb.bronze", Parts.reg_poly(6, 0.042, 0.0, Vector2(-0.20, 0.26)), 0.90, 0.93)
		var tmp := Node3D.new()
		k.build(tmp, mats, null, 1)
		var parts_arr: Array = []
		for ch in tmp.get_children():
			if ch is MeshInstance3D:
				parts_arr.append({"mesh": (ch as MeshInstance3D).mesh, "mat": (ch as MeshInstance3D).material_override})
		tmp.free()
		baked[t_key] = parts_arr

	# Place ~90 living pilgrims, monks & healers across ALL key precinct vistas, avenues, gardens & monasteries!
	for i in range(_kora_cits.size()):
		var it: Dictionary = _kora_cits[i]
		var t_key := str(it.get("tier", "town"))
		if not baked.has(t_key):
			t_key = "town"
		var p0: Vector3 = it["home"]
		var p1: Vector3 = it["work"]
		var phase := fposmod(float(i) * 0.37, 1.0)
		var pos := p0.lerp(p1, phase)
		# Ground accurately on Interior floor (Council Chamber / Hospital Ward) OR Kora / Precinct / Monastery Plinth!
		if it.has("interior_y"):
			pos.y = float(it["interior_y"])
		else:
			var gy := float(host.call("surface_height_at", pos.x, pos.z))
			if absf(pos.y - gy) < 1.35:
				pos.y = maxf(pos.y - 0.10, gy)
			else:
				pos.y = gy
		var dir := (p1 - p0)
		dir.y = 0.0
		var ry := atan2(dir.x, dir.z) if dir.length() > 0.05 else 0.0
		var fig := Node3D.new()
		fig.name = "Pilgrim_%03d" % i
		var sc := 0.96 + 0.10 * sin(float(i) * 2.1)
		fig.transform = Transform3D(Basis(Vector3.UP, ry).scaled(Vector3(sc, sc, sc)), pos)
		for pd: Dictionary in (baked[t_key] as Array):
			var mi := MeshInstance3D.new()
			mi.mesh = pd["mesh"] as Mesh
			mi.material_override = pd["mat"] as Material
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			fig.add_child(mi)
		_day_crowd_root.add_child(fig)
		_robed_walkers.append({"node": fig, "p0": Vector3(p0.x, pos.y, p0.z), "p1": Vector3(p1.x, pos.y, p1.z), "t": phase, "dir": 1.0, "spd": 0.045 + 0.02 * float(i % 4), "sc": sc})

	# --- POSED SACRED LIFE: SEATED CROSS-LEGGED MEDITATORS & KORA PRAYER-WHEEL TURNERS (ZERO stiff mannequin clones!) ---
	var build_pose_mesh := func(robe_k: String, shawl_k: String, pose: String) -> Array:
		var kp := Kit.new()
		if pose == "seated":
			# Cross-legged meditative lotus posture seated solidly on cushion/floor!
			kp.lathe(robe_k, PackedVector2Array([Vector2(0.36, 0.02), Vector2(0.34, 0.20), Vector2(0.20, 0.34)]), 12)
			kp.lathe(robe_k, PackedVector2Array([Vector2(0.18, 0.34), Vector2(0.21, 0.62), Vector2(0.18, 0.80), Vector2(0.068, 0.84)]), 12)
			kp.tube(shawl_k, PackedVector3Array([Vector3(-0.16, 0.78, 0.02), Vector3(-0.08, 0.62, 0.16), Vector3(0.14, 0.42, 0.08)]), [0.08, 0.085, 0.07], 8, true)
			for sx_m: float in [-1.0, 1.0]:
				kp.tube(robe_k, PackedVector3Array([Vector3(sx_m * 0.18, 0.72, 0.0), Vector3(sx_m * 0.24, 0.48, 0.10), Vector3(sx_m * 0.07, 0.36, 0.22)]), [0.06, 0.052, 0.04], 6, true)
				kp.ball("qb.skin", Vector3(sx_m * 0.05, 0.36, 0.24), 0.036, 6)
			kp.prism("qb.skin", Parts.reg_poly(8, 0.046), 0.82, 0.89, {"smooth": true})
			kp.ball("qb.skin", Vector3(0.0, 0.96, 0.01), 0.095, 10, 1.12)
			kp.ball("qb.lacq.k", Vector3(0.0, 1.00, -0.02), 0.092, 8, 1.0)
		else:
			# Active Prayer-Wheel Turner / Tending Healer with forward reaching arm!
			kp.lathe(robe_k, PackedVector2Array([Vector2(0.30, 0.01), Vector2(0.25, 0.35), Vector2(0.17, 0.92)]), 12)
			kp.lathe(robe_k, PackedVector2Array([Vector2(0.17, 0.92), Vector2(0.22, 1.24), Vector2(0.18, 1.40), Vector2(0.068, 1.44)]), 12)
			kp.tube(shawl_k, PackedVector3Array([Vector3(-0.17, 1.38, 0.02), Vector3(0.0, 1.16, 0.18), Vector3(0.16, 0.96, 0.08)]), [0.082, 0.088, 0.072], 8, true)
			# Right arm reaching forward to turn prayer wheel or tend patient bed!
			kp.tube(robe_k, PackedVector3Array([Vector3(0.20, 1.33, 0.0), Vector3(0.22, 1.16, 0.22), Vector3(0.16, 1.12, 0.46)]), [0.062, 0.052, 0.042], 6, true)
			kp.ball("qb.skin", Vector3(0.16, 1.12, 0.49), 0.040, 6)
			kp.tube(robe_k, PackedVector3Array([Vector3(-0.20, 1.33, 0.0), Vector3(-0.22, 1.12, 0.08), Vector3(-0.10, 1.04, 0.22)]), [0.062, 0.052, 0.042], 6, true)
			kp.ball("qb.skin", Vector3(-0.10, 1.04, 0.25), 0.038, 6)
			kp.prism("qb.skin", Parts.reg_poly(8, 0.048), 1.42, 1.50, {"smooth": true})
			kp.ball("qb.skin", Vector3(0.0, 1.57, 0.02), 0.098, 10, 1.14)
			kp.ball("qb.lacq.k", Vector3(0.0, 1.61, -0.02), 0.094, 8, 1.02)
		var tmp2 := Node3D.new()
		kp.build(tmp2, mats, null, 1)
		var arr2: Array = []
		for ch2 in tmp2.get_children():
			if ch2 is MeshInstance3D:
				arr2.append({"mesh": (ch2 as MeshInstance3D).mesh, "mat": (ch2 as MeshInstance3D).material_override})
		tmp2.free()
		return arr2

	var add_posed := func(target_root: Node3D, parts_arr: Array, pos: Vector3, ry: float, nm: String) -> void:
		var fg := Node3D.new()
		fg.name = nm
		fg.transform = Transform3D(Basis(Vector3.UP, ry), pos)
		for pd: Dictionary in parts_arr:
			var mi := MeshInstance3D.new()
			mi.mesh = pd["mesh"] as Mesh
			mi.material_override = pd["mat"] as Material
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			fg.add_child(mi)
		target_root.add_child(fg)

	var p_seat_red: Array = build_pose_mesh.call("w.cr", "qb.rug.go", "seated")
	var p_seat_gold: Array = build_pose_mesh.call("w.sf", "qb.order.blue", "seated")
	var p_seat_vi: Array = build_pose_mesh.call("w.vi", "qb.rug.go", "seated")
	var p_turn_gold: Array = build_pose_mesh.call("w.sf", "qb.order.blue", "turn")
	var p_turn_red: Array = build_pose_mesh.call("w.cr", "qb.rug.go", "turn")
	var p_heal_tend: Array = build_pose_mesh.call("qb.linen", "qb.jade.cloth", "turn")

	var yk := -1896.20
	var yp := -1898.40
	# Daytime Active Ritualists: turning Kora Hero Wheels (`08`), meditating on SE Lotus Pavilion (`13`), NE Stone (`12`), SW Circle (`15`), NW Cells (`17`)!
	add_posed.call(_day_crowd_root, p_turn_gold, Vector3(-12.5, yk, 59.8), 0.0, "DayWheelTurner_SW")
	add_posed.call(_day_crowd_root, p_turn_red,  Vector3(12.5, yk, 59.8),  0.0, "DayWheelTurner_SE")
	add_posed.call(_day_crowd_root, p_seat_gold, Vector3(176.0 - 2.1, yp + 0.58, 176.0 + 2.1), -PI * 0.25, "DayLotusMeditator_1")
	add_posed.call(_day_crowd_root, p_seat_vi,   Vector3(176.0 + 2.1, yp + 0.58, 176.0 - 2.1),  PI * 0.75, "DayLotusMeditator_2")
	add_posed.call(_day_crowd_root, p_seat_red,  Vector3(176.0 + 16.0, yp + 0.96, -176.0 - 16.0), -PI * 0.25, "DayStoneMeditator")
	add_posed.call(_day_crowd_root, p_seat_gold, Vector3(176.0 + 6.0, yp + 0.54, -176.0 + 20.5), PI, "DayStoneBenchMeditator")
	add_posed.call(_day_crowd_root, p_seat_vi,   Vector3(-176.0 + 7.2, yp + 0.54, 176.0 - 7.2), -PI * 0.75, "DayCircleBenchMeditator")
	add_posed.call(_day_crowd_root, p_seat_vi,   Vector3(-176.0 + 11.4, yp + 0.68, -176.0 - 11.4), -PI * 0.75, "DayGroveHermit")
	# Daytime Pilgrims crossing the SE Lotus arched footbridges (`13`)!
	for br_p: Array in [[Vector3(176.0 - 11.5, yp + 1.48, 176.0), PI * 0.5, "monk_gold"], [Vector3(176.0, yp + 1.48, 176.0 - 11.5), 0.0, "monk_teal"]]:
		add_posed.call(_day_crowd_root, baked[str(br_p[2])] as Array, br_p[0] as Vector3, float(br_p[1]), "DayLotusBridgePilgrim")

	# --- DISTINCT NIGHT VIGIL CROWD (DIFFERENT POSITIONS & POSES FROM DAY — ZERO IDENTICAL DAY/NIGHT CLONES!) ---
	var night_specs := [
		# Quiet lantern watchmen & wheel-turners on Kora (`04`, `09`) in distinct night spots!
		[Vector3(-10.8, yk, 61.5), -PI * 0.5, p_turn_red],
		[Vector3(8.5, yk, 48.0), -0.45, baked["monk_gold"]],
		[Vector3(-18.5, yk, 63.2), 1.2, baked["monk_teal"]],
		[Vector3(2.2, yk, 41.5), 3.0, baked["monk_red"]],
		# Quiet avenue night lantern pilgrims (`11`)
		[Vector3(-2.6, yp, 189.0), PI, baked["monk_teal"]],
		[Vector3(2.8, yp, 174.0), 0.1, baked["monk_gold"]],
		# Quiet Saffron night historian welcoming at gate (`19`) — single unstacked scholar!
		[Vector3(94.0, yp, -96.5), -2.3, baked["monk_gold"]],
		[Vector3(114.0, yp + 0.90, -112.0), -0.8, baked["priest"]],
		# Quiet seated night meditators in Lotus Pavilion (`14`), NE Stone (`28`), SW Circle (`16`), NW Grove (`29`)
		[Vector3(176.0 - 2.1, yp + 0.58, 176.0 - 2.1), PI * 0.25, p_seat_gold],
		[Vector3(176.0 + 16.0, yp + 0.96, -176.0 - 16.0), -PI * 0.25, p_seat_red],
		[Vector3(-176.0 + 6.8, yp, 176.0 - 6.8), -2.4, baked["monk_violet"]],
		[Vector3(-176.0 - 5.2, yp, -176.0 + 5.2), 0.6, baked["monk_violet"]],
		# Crimson Rooftop & Courtyard Vigil Keepers tending fire courts & patrolling archway (`26`!)
		[Vector3(28.8, yp + 7.46, -135.0), PI, p_turn_red],
		[Vector3(-28.8, yp + 7.46, -135.0), 0.0, p_turn_red],
		[Vector3(15.5, yp + 0.92, -138.0), -0.6, baked["monk_red"]],
		[Vector3(11.8, yp + 0.92, -148.5), 0.9, baked["monk_red"]],
		[Vector3(2.4, yp + 0.10, -143.0), 0.1, baked["monk_red"]],
		# Council Chamber Quiet Midnight Contemplatives (shifted poses & positions from day `05`, Sultan's seat EMPTY!)
		[Vector3(-5.2, yk + 3.62, -7.8), 0.55, p_seat_red],
		[Vector3(5.2, yk + 3.62, -7.8), -0.55, p_seat_gold],
		[Vector3(-8.4, yk + 3.62, 5.4), 2.2, baked["monk_blue"]],
		[Vector3(8.4, yk + 3.62, 5.4), -2.2, baked["monk_violet"]],
	]
	for ni in range(night_specs.size()):
		var ns: Array = night_specs[ni]
		add_posed.call(_night_crowd_root, ns[2] as Array, ns[0] as Vector3, float(ns[1]), "NightVigil_%02d" % ni)
	# Night Bedside Tending Healers leaning beside White Lily Patient Ward beds (`21`)!
	var wh_basis_n := Basis(Vector3.UP, atan2(116.0, 116.0))
	var wh_orig_n := Vector3(-116.0, yp + 0.92, -116.0)
	add_posed.call(_night_crowd_root, p_heal_tend, wh_orig_n + wh_basis_n * Vector3(-20.2, 0.0, -1.8), -PI * 0.5 + atan2(116.0, 116.0), "NightWardHealer_1")
	add_posed.call(_night_crowd_root, baked["priest"] as Array, wh_orig_n + wh_basis_n * Vector3(-19.4, 0.0, 5.8), PI + atan2(116.0, 116.0), "NightWardHealer_2")
	# Blue Azure Dream Night Astronomers grounded via exact monastery transform on rooftop armillary terrace & cobalt courtyard walk (`24`)!
	var bl_yaw := atan2(116.0, -116.0)
	var bl_basis := Basis(Vector3.UP, bl_yaw)
	var bl_orig := Vector3(-116.0, yp, 116.0)
	add_posed.call(_night_crowd_root, baked["monk_blue"] as Array, bl_orig + bl_basis * Vector3(-22.25, 8.21, 4.6), PI + bl_yaw, "NightBlueAstronomer_Roof")
	add_posed.call(_night_crowd_root, baked["monk_blue"] as Array, bl_orig + bl_basis * Vector3(10.8, 0.92, 4.8), -PI * 0.5 + bl_yaw, "NightBlueAstronomer_Pool1")
	add_posed.call(_night_crowd_root, baked["priest"] as Array,    bl_orig + bl_basis * Vector3(10.4, 0.92, 10.2), -PI * 0.3 + bl_yaw, "NightBlueAstronomer_Pool2")
	add_posed.call(_night_crowd_root, baked["monk_blue"] as Array, bl_orig + bl_basis * Vector3(0.0, 0.92, -2.5), bl_yaw, "NightBlueAstronomer_Hall")


func set_night_mode(is_night: bool) -> void:
	if _is_night_crowd == is_night:
		return
	_is_night_crowd = is_night
	if _day_crowd_root != null:
		_day_crowd_root.visible = not is_night
	if _night_crowd_root != null:
		_night_crowd_root.visible = is_night


func _register_places(lots: Array, base_y: float) -> void:
	places.clear()
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var vid := str(L.get("venue", ""))
		if vid == "" or not VENUE_PLACES.has(vid):
			continue
		var spec: Dictionary = VENUE_PLACES[vid]
		var fwd := Vector3(sin(float(L["ry"])), 0.0, cos(float(L["ry"])))
		var pos := Vector3(float(L["x"]), float(L["y"]), float(L["z"]))
		var door := pos + fwd * (float(L["d"]) * 0.5 + 3.0)
		var P := {"id": vid, "name": spec["name"], "kind": spec["kind"], "role": spec["role"], "key": L["key"], "kit": L["kit"],
			"lot_id": L["id"], "pos": pos, "door": door}
		if spec.has("store"):
			P["store"] = {str(spec["store"]): 0.0}
		places.append(P)
		for t_v: Variant in (spec["tiers"] as Array):
			_kora_cits.append({"tier": str(t_v), "home": Vector3(door.x + fwd.x * 10.0, base_y + 1.5, door.z + fwd.z * 10.0),
				"work": Vector3(door.x, base_y + 1.5, door.z)})


func place(vid: String) -> Dictionary:
	for P_v: Variant in places:
		if str((P_v as Dictionary)["id"]) == vid:
			return P_v
	return {}


func place_for_lot(lot_id: String) -> Dictionary:
	for P_v: Variant in places:
		if str((P_v as Dictionary)["lot_id"]) == lot_id:
			return P_v
	return {}


func step_sim(dt: float) -> void:
	sim_time += dt
	# Gentle living motion for sculpted pilgrims & monks walking Kora, avenues, gardens & monastery courtyards!
	for w_v: Variant in _robed_walkers:
		var w: Dictionary = w_v
		var nd: Node3D = w["node"] as Node3D
		if nd == null:
			continue
		var nt := float(w["t"]) + float(w["dir"]) * float(w["spd"]) * dt
		if nt >= 1.0:
			nt = 1.0
			w["dir"] = -1.0
		elif nt <= 0.0:
			nt = 0.0
			w["dir"] = 1.0
		w["t"] = nt
		var p0: Vector3 = w["p0"]
		var p1: Vector3 = w["p1"]
		var pos := p0.lerp(p1, nt)
		var dv := (p1 - p0) * float(w["dir"])
		var ry := atan2(dv.x, dv.z) if dv.length() > 0.05 else 0.0
		var sc := float(w["sc"])
		nd.transform = Transform3D(Basis(Vector3.UP, ry).scaled(Vector3(sc, sc, sc)), pos)
	_acc += dt
	if _acc >= 4.0:
		_acc -= 4.0
		kora_turns += 12
		oil_barrels += 3.5
		var yard := place("transshipment_caravanserai")
		if yard.has("store"):
			(yard["store"] as Dictionary)["oil_barrels"] = oil_barrels
		var tithe := 22.0
		var alms := 14.0
		var lamp_oil := 8.0
		money["oil_guild"] = float(money["oil_guild"]) - tithe - lamp_oil
		money["decree_treasury"] = float(money["decree_treasury"]) + tithe - alms
		money["monasteries"] = float(money["monasteries"]) + alms + lamp_oil * 0.5
		money["pilgrim_waqf"] = float(money["pilgrim_waqf"]) + lamp_oil * 0.5


func get_ledger_report() -> Dictionary:
	var s := 0.0
	for v: Variant in money.values():
		s += float(v)
	var err := absf(s - initial_sum)
	return {"ok": err <= 0.05, "max_err": err, "sum": s, "initial": initial_sum}

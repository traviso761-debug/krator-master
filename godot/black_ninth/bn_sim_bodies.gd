extends RefCounted
## THE DRESSED BODIES (PLAN.md, section 6): the nearest of them are figures out of the shared pool (krator/sim_crowd.gd) in the house's own clothes, the others the robed ones
## of bn_folk.gd. Here is what hangs in the pool, and what somebody in it does with his hands: a clip, where his hips are in it, and what he holds. The sim's layer
## (bn_sim_layer.gd, _update_embodiment) says who wears what is there; where they are, and which way they look, is bn_folk.gd's, so that nobody jumps when he is changed.

const Crowd := preload("res://krator/sim_crowd.gd")
const DIR := "res://data/characters/pieces/"
const SLOTS := ["head", "torso", "gloves", "legs", "feet", "back"]
const HIP := 0.14                        # the hips over what one sits on

## a stranger whose own clothes are not in this checkout wears the nearest that are
const ELSE := {
	"cut_contraband_smuggler": ["xanadu", "salvager_xanadui"], "matok_salvage_drover": ["xanadu", "koldlod_miner"], "cempu_yak_teamster": ["xanadu", "warehouseman"], "silent_moot_broker": ["xanadu", "sultan_factor"],
	"jabal_camel_drover": ["xanadu", "serai_keeper"], "ih_broken_stair_footpad": ["bandits", "bf11_shadow_pilgrim"], "gills_salt_peddler": ["xanadu", "lake_boatman"], "xan_silk_karavan_bashi": ["xanadu", "magnate"],
	"pilgrim_festival_longsong": ["xanadu", "qib_kora_pilgrim"], "novice": ["historians", "oidong_courier"], "mint_assessor": ["xanadu", "money_changer"]}

## a seated clip: how high the hips are over the figure's own origin, and how far before it (measured)
const SEAT := {"ual_sit": Vector2(0.61, -0.27), "ual_sit_talk": Vector2(0.61, -0.27), "sit_drink": Vector2(0.565, 0.0), "read": Vector2(0.64, -0.32), "write": Vector2(0.64, -0.32), "clap_sit": Vector2(0.62, -0.05), "camel_ride": Vector2(0.64, -0.02),
	"camel_ride_walk": Vector2(0.64, -0.02), "sit_crosslegged": Vector2(0.0, -0.02), "monk_chant_seated": Vector2(0.0, -0.02), "monk_debate_listen_seated": Vector2(0.0, -0.02), "kneel_pray": Vector2(0.0, -0.02)}

## a standing clip whose hips are behind its origin: what the hands are on is there, and the feet are not
const BACK := {"lean_rail": 0.41, "ual_push": 0.26}

## what is done where one stands -> the clip; or a round of them, [clip, seconds] each, that everybody is at another place of
const DOES := {
	"sweep": "sweep", "stir": "cook_stir", "churn": "cook_stir", "dip": "cook_stir", "wash": "knead_tandoor_slap", "fold": "tent_cloth_fold", "mend": "craft_bench", "work": "craft_bench", "grind": "grind_lens_rotary", "carve": "craft_bench",
	"count": "craft_bench", "write": "ops_cipher_write", "shave": "craft_bench", "sand": "saw", "tend": "craft_bench", "hammer": "hammer_anvil", "drum": "hammer_anvil", "pump": "forge_pump_bellows", "haul": "crank_windlass", "pull": "m2m_rope_pull",
	"wheel": "ual_push", "pour": "pour_high_chai", "tea": "pour_high_chai", "feed": "feed", "shovel": "shovel_salt", "light": "ual_lantern", "brush": "plaster_paint_frieze", "climb": "ladder", "blow": "orate", "spar": "warden_spar_pair",
	"preside": "sig_shadow_abbot", "lift": [["camel_load_lift", 3.4], ["idle_4", 5.0]], "load": "camel_lash", "saddle": [["camel_lash", 8.4], ["idle_4", 9.0], ["camel_lash", 5.6], ["idle_6", 7.0]], "hang": [["take", 2.6], ["idle_4", 6.0]],
	"take": [["take", 2.6], ["idle_4", 7.0], ["take", 2.6], ["idle_6", 8.0]], "throw": [["kk_throw", 1.35], ["idle_4", 5.0], ["ual_arms_folded", 7.0]], "strike": [["unarmed_guard", 1.6], ["punch_combo_1", 2.2], ["unarmed_guard", 1.2], ["kick_front", 1.4]],
	"gong": [["idle_4", 20.0], ["hammer_anvil", 1.1]], "shoot": [["m2m_bow_pull", 2.5], ["m2m_bow_pull_hold", 2.4], ["m2m_bow_release", 1.0], ["idle_4", 4.0]], "weigh": [["idle_4", 8.0], ["ops_cipher_write", 5.2], ["ual_arms_folded", 7.0]],
	"guard": [["ual_arms_folded", 26.0], ["idle_4", 14.0], ["ual_arms_folded", 19.0], ["idle_6", 15.0]], "watch": [["ual_arms_folded", 17.0], ["idle", 12.0], ["idle_4", 14.0]], "look": [["idle_4", 8.0], ["ual_arms_folded", 6.0], ["idle_6", 7.0], ["nod", 2.5]],
	"show": [["give", 2.6], ["idle_4", 9.0]], "part": "ual_push", "queue": [["idle_4", 13.0], ["ual_arms_folded", 11.0], ["idle_6", 9.0]], "ration": [["ual_consume", 1.33], ["idle_4", 5.0]], "stand": [["idle_4", 15.0], ["idle", 12.0], ["ual_arms_folded", 14.0]],
	"lean": "lean_rail", "pray": "cham_vow_bow", "bow": "cham_vow_bow", "read": [["idle_4", 14.0], ["ual_arms_folded", 12.0]], "teach": [["ual_arms_folded", 9.0], ["talk_open", 7.9], ["ual_arms_folded", 7.0], ["orate", 10.2]],
	"talk": [["talk_open", 7.9], ["ual_talk", 5.8], ["idle_4", 8.0], ["ual_arms_folded", 7.0], ["ual_talk", 8.7], ["shrug", 2.0], ["idle", 6.0]], "sell": [["ual_arms_folded", 9.0], ["talk_open", 7.9], ["idle_4", 6.0], ["ual_talk", 5.8]],
	"dice": [["ual_talk", 5.8], ["idle_4", 7.0], ["shrug", 2.0]], "carry": "idle_4", "": [["idle_4", 14.0], ["idle", 9.0], ["ual_arms_folded", 13.0], ["idle_6", 11.0]]}
const FED := [["ual_consume", 1.33], ["idle_4", 6.0]]

## all of them at once: it is the same clock. (What goes forward a step comes back of itself)
const FORM := [["unarmed_guard", 2.0], ["jab_r", 2.0], ["parry", 1.8], ["unarmed_guard", 1.6], ["punch_combo_1", 2.2], ["elbow_strike", 2.4]]

## what is done where one sits
const SITS := {"talk": [["ual_sit_talk", 8.7], ["ual_sit", 7.0]], "write": "write", "count": "write", "file": "write", "model": "write", "think": "ual_sit", "table": "sit_drink", "dice": [["clap_sit", 3.3], ["ual_sit_talk", 5.8], ["ual_sit", 7.0]], "read": "read",
	"speak": "ual_sit_talk", "hum": [["ual_sit", 29.0], ["read", 11.0], ["ual_sit_talk", 8.7]], "": "ual_sit"}
## and where one kneels, or sits on the floor
const LOW := {"chant": "monk_chant_seated", "pray": "kneel_pray", "talk": [["monk_debate_listen_seated", 13.8], ["sit_crosslegged", 8.8]], "bow": "kneel_pray", "": "sit_crosslegged"}

static var _has := {}


## are all of its pieces here, and no paper in the place of any of them?
static func has(people: String, tier: String, body: String) -> bool:
	var key := "%s|%s|%s" % [people, tier, body]
	if _has.has(key):
		return _has[key]
	Crowd._ensure_peoples()
	var sexes: Variant = (Crowd._peoples_by_id.get(people, {}) as Dictionary).get("outfits")
	var o: Variant = ((sexes as Dictionary).get(body.trim_prefix("mpfb_"), {}) as Dictionary).get(tier) if sexes is Dictionary and (sexes as Dictionary).get(body.trim_prefix("mpfb_"), {}) is Dictionary else null
	var ok := o is Dictionary
	if ok:
		var n := 0
		for s: String in SLOTS:
			var id: Variant = (o as Dictionary).get(s)
			if id == null or str(id) == "":
				continue
			var f := FileAccess.open("%s%s/%s.glb" % [DIR, body, id], FileAccess.READ)
			if f == null or f.get_length() < 400:
				ok = false
				break
			n += 1
		ok = ok and n >= 3
	_has[key] = ok
	return ok


## "people|tier|body": what somebody wears just now, or "" if there is nothing here that would do
static func group(people: String, tier: String, body: String) -> String:
	if has(people, tier, body):
		return "%s|%s|%s" % [people, tier, body]
	var q: Array = ELSE.get(tier, [])
	if q.size() and has(q[0], q[1], body):
		return "%s|%s|%s" % [q[0], q[1], body]
	return ""


static func in_hand(tier: String) -> Dictionary:
	return {"R": "bdt_xb_violet_storm_sword", "L": "bdt_xb_caltrop_rosary"} if tier == "boss_shadow_abbot_bf11" else {}


static func spec(g: String, n: int, seed: int) -> Dictionary:
	var q := g.split("|")
	var hold := in_hand(q[1])
	return {"id": "BlackNinth_%02d" % n, "people": q[0], "tier": q[1], "body": q[2], "seed": seed, "group": g, "hold": hold, "schedules": {"day": [Crowd._wp(Vector3(0, -300.0, 0), 5.0)]}}


## where somebody is in a round, `sec` seconds into it
static func _turn(v: Variant, sec: float, i: int) -> String:
	if not v is Array:
		return str(v)
	var all := 0.0
	for q: Array in v:
		all += float(q[1])
	var u := fposmod(sec + 3.7 * i, all)
	for q: Array in v:
		u -= float(q[1])
		if u < 0.0:
			return q[0]
	return v[0][0]


## who moves with his arms full: how
static func walks(c: Dictionary) -> String:
	if not (c["tray"] as Dictionary).is_empty():
		return "ual_carry"
	var L: Dictionary = c["load"]
	var g := ""
	var kg := 0.0
	for q: String in L:
		kg += float(L[q])
		if g == "" or float(L[q]) > float(L[g]):
			g = q
	if kg > 1.5:
		return {"iron": "walk_sack", "ironwork": "walk_sack", "gold": "ual_carry", "water": "walk"}.get(g, "walk_tumpline")
	if not (c["lead"] as Array).is_empty():
		return "walk_lead"
	return "walk"


## [the clip, the clip in which he walks, where his own origin is, what is in his hand]. s is bn_folk.gd's record of him: at (the floor, and the seat's height in it), gy, yaw, pose, walk
static func pose(c: Dictionary, s: Dictionary, t: float, ride: int) -> Array:
	var act := str(c["act"])
	var w: Dictionary = c["what"]
	var does := str(w.get("do", "")) if act != "WAIT" else ""
	var there := not bool((c["cp"] as Dictionary)["moving"]) and t >= float(c["t1"])
	var i := int(c["i"])
	var sec := t * 3.0                       # (a minute of the house is three seconds of one's own)
	var at: Vector3 = s["at"]
	var gy := float(s["gy"])
	var p := float(s["pose"])
	var clip := "idle"
	var hand := ""
	if ride > 0 and p > 0.5:
		clip = "camel_ride_walk" if ride == 2 else "camel_ride"
	elif p > 0.5 and there:
		clip = _turn(SITS.get(does, SITS[""]), sec, i)
		if act in ["EAT", "DRINK", "RATION"]:
			clip = "sit_drink"
	elif p < -0.5 and there:
		clip = _turn(LOW.get(does, LOW[""]), sec, i)
		if act == "SING":
			clip = "monk_chant_seated"
	elif there or act == "WAIT":
		if act in ["EAT", "DRINK"] and does != "ration":
			clip = _turn(FED, sec, i)
		elif does == "form" or does == "drill":
			clip = _turn(FORM, sec, 0)
		else:
			clip = _turn(DOES.get({"u.rope": "pull", "q.gong": "gong"}.get(str(c["on"]), does), DOES[""]), sec, i)
	if clip == "sweep" or does == "sweep" and t >= float(c["t1"]) and act != "EAT" or str(c["look"]) == "bnsweeper" and bool((c["cp"] as Dictionary)["moving"]):      # (the old man goes nowhere without his)
		hand = "bdt_xb_twig_broom"
	elif does == "shoot" and there:
		hand = "bdt_xb_horse_bow"
	if c.has("greet") and t < float(c["greet"]) and absf(p) < 0.3 and there:
		clip = "nod" if str(c["role"]) in ["abbot", "hand", "captive", "ronin"] else "bow_court"
	var o := Vector3(at.x, gy, at.z)
	if SEAT.has(clip) and absf(p) > 0.5:
		var h: Vector2 = SEAT[clip]
		var f := Vector3(sin(float(s["yaw"])), 0.0, cos(float(s["yaw"])))
		if p > 0.0:
			o = at + f * -h.y
			o.y = at.y + 0.45 + HIP - h.x
		else:
			o = at + f * -h.y
	elif BACK.has(clip):
		o += Vector3(sin(float(s["yaw"])), 0.0, cos(float(s["yaw"]))) * float(BACK[clip])
	return [clip, walks(c), o, hand]

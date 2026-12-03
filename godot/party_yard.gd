extends Node3D
## The Party Yard: the test bed for several characters under the player's hand (krator/party) and for items, the
## inventory and equipment screens, strength, and hauling (krator/items). The twin Spear-Queen sisters Kira and Kiri in
## a walled yard with things to pick up, chests to open and loads to lift.
##   <godot> --path godot res://party_yard.tscn
##   ... -- --demo=<select|inventory|haul|heavy|first|body|fight|aim|guard|blast|hazards|storm|ruin|valley|cracks|artifacts|reach|abilities|uses|ko|wounds|stealth|wizard|morale> --shot=<png>     a staged view, pictured, then quit (GPU lane)
## Left click a sister to select her (shift adds; Tab the next; the portraits at the foot of the screen do the same).
## Right click the ground to send the selected there. Left click a thing to send them to it (the tooltip says what they
## will do); right click a crate, a barrel or a chest to haul it, and again to put it down. F: walk the selected by
## hand, from her own eyes (WASD, the mouse to look). I and E: her inventory and her equipment.
## H: three fell-gang raiders come in at the gate (krator/party/kparty_combat.gd). The sisters fight for themselves;
## right click a raider to send the selected at him, the ground to have them hold a place, Space to stop the clock,
## Z to tell the selected what part to go for. From her own eyes (F) the fight is by hand: look at a part of a raider
## and strike it, left a light blow, right a heavy one; Q parries and C dodges a blow as it comes.
## The ability bar (bottom right, krator/party/ability_bar.gd) is the selected one's guards, strikes, arms and uses as
## icons, shown before any fight too (pressing one joins her to it): hover for the name, click to do it, right click an
## arm for its next load; a higher skill, a new arm or a supply carried adds icons (bandages: Tend; a medkit: Splint; a
## repair kit: Repair; throwing knives, gene shots, a purgative; a cyber mod: Overclock, Targeting; anyone: a stone).
## The sisters carry bandages, Kiri a medkit. The Test Wizard (the third portrait) has every power: every style's
## strikes, every arm, which fire only from the bar, every supply and a cyber eye, and icons to bring raiders, a
## Stalker, and to make the party whole. Space stops the clock anywhere.

const KParty := preload("res://krator/party/kparty.gd")
const PartyHud := preload("res://krator/party/party_hud.gd")
const KPartyCombat := preload("res://krator/party/kparty_combat.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const TRADE := "res://data/props/trade/"
const BUS_WIZARD_COAT := "res://data/characters/pieces/mpfb_male/bwz_m_star_coat.glb"
const SISTERS := ["pc_kira", "pc_kiri"]
const YARD := 22.0                         # half the yard, metres

var party: Node3D
var combat: Node
var hud: CanvasLayer
var cam: Camera3D
var focus := Vector3.ZERO
var cam_yaw := 0.6
var cam_pitch := -0.62
var cam_dist := 11.0
var fp_yaw := 0.0
var fp_pitch := 0.0
var ids: Dictionary = {}                   # a name for each thing the demos and the test ask for
var _orbiting := false
var _cross: Control
var _aim_i := 0
const AIM_CYCLE := ["", "head", "chest", "stomach", "right_arm", "left_arm", "right_leg", "left_leg"]
var _demo := ""
var _shot := ""
var _t := 0.0
var _step := 0
var _shot_at := -1.0
var _blast_t := 0.28                        # --blast-t=<s>: how long after the blast its picture is taken
static var _trade_cache: Dictionary = {}


func _ready() -> void:
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a := raw.strip_edges()
		if a.begins_with("--demo="):
			_demo = a.trim_prefix("--demo=")
		elif a.begins_with("--blast-t="):
			_blast_t = float(a.trim_prefix("--blast-t="))
		elif a.begins_with("--shot="):
			_shot = a.trim_prefix("--shot=").trim_prefix("\"").trim_suffix("\"")
	_build_yard()
	party = KParty.new()
	party.name = "Party"
	party.set_meta("stepped_by_host", true)
	add_child(party)
	# the sisters as the roster defines them (a copy saved before their arms were made would hold nothing)
	var presets := {}
	for p_v: Variant in PlayerAvatar.get_presets():
		presets[str((p_v as Dictionary).get("id", ""))] = p_v
	for p_v2: Variant in PlayerAvatar.make_recruitable_pc_presets():
		presets[str((p_v2 as Dictionary).get("id", ""))] = p_v2
	var i := 0
	for sid: String in SISTERS:
		if presets.has(sid):
			party.call("add_member", presets[sid], Vector3(-1.2 + 2.4 * float(i), 0.0, 2.0), PI)
			i += 1
	# the test wizard: every power there is, by the ability bar's hand (its arms fire only when its icon is pressed).
	# He wears the Bus Wizard (pc_bus_wizard), or Ogadei in a checkout without the Bus Wizard's pieces (git-ignored)
	var wiz_base := "pc_bus_wizard" if presets.has("pc_bus_wizard") and FileAccess.file_exists(BUS_WIZARD_COAT) else "pc_ogadei"
	if presets.has(wiz_base):
		var wiz: Dictionary = (presets[wiz_base] as Dictionary).duplicate(true)
		wiz["id"] = "pc_test_wizard"
		wiz["name"] = "Test Wizard"
		wiz["subtitle"] = "Every power, for testing"
		wiz["portrait_of"] = wiz_base
		var wm: Node3D = party.call("add_member", wiz, Vector3(0.0, 0.0, 4.2), PI)
		if wm != null:
			make_test_wizard(wm)
	_stock()
	# the sisters' kit: bandages each, and Kiri a medkit (the bar's Tend and Splint)
	KCombatUses.ensure_items()
	for j: int in party.get("members").size():
		var pm: Node3D = party.get("members")[j]
		if pm.has_meta("all_moves") or pm.get("inv") == null:
			continue
		(pm.get("inv") as RefCounted).call("add", "bandage", 3)
		# and food and water for the road (the sim's needs: KCombatNeeds; the bar's Eat and Drink)
		(pm.get("inv") as RefCounted).call("add", "ration", 3)
		(pm.get("inv") as RefCounted).call("add", "waterskin", 1)
		if j == 1:
			(pm.get("inv") as RefCounted).call("add", "medkit", 1)
	hud = PartyHud.new()
	hud.set("party", party)
	add_child(hud)
	combat = KPartyCombat.new()
	combat.name = "Combat"
	add_child(combat)
	combat.call("setup", party, DisplayServer.get_name() != "headless")
	combat.connect("said", func(text: String): hud.call("say", text))
	hud.call("set_combat", combat)
	party.connect("selection_changed", _on_selection_tools)
	_on_selection_tools()
	# the crosshair of the one walked by hand: a small open cross, dark-edged so it reads on anything
	_cross = Control.new()
	_cross.name = "Crosshair"
	_cross.set_anchors_preset(Control.PRESET_CENTER)
	_cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for bar: Array in [[Vector2(-11, -1.5), Vector2(7, 3)], [Vector2(4, -1.5), Vector2(7, 3)], [Vector2(-1.5, -11), Vector2(3, 7)], [Vector2(-1.5, 4), Vector2(3, 7)]]:
		for layer: Array in [[Color(0, 0, 0, 0.75), 1.0], [Color(1, 1, 1, 0.95), 0.0]]:
			var cr := ColorRect.new()
			cr.color = layer[0]
			cr.position = (bar[0] as Vector2) - Vector2(float(layer[1]), float(layer[1]))
			cr.size = (bar[1] as Vector2) + Vector2(float(layer[1]), float(layer[1])) * 2.0
			cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_cross.add_child(cr)
	_cross.visible = false
	hud.add_child(_cross)
	cam = Camera3D.new()
	cam.fov = 55.0
	cam.near = 0.08
	add_child(cam)
	cam.make_current()
	_place_cam(1.0)


## a member made the test wizard: the top of every skill, every style's strikes, every arm (each load of each), its arms
## fired by hand only
static func make_test_wizard(m: Node3D) -> void:
	var top := {}
	for k: String in ["martial_arts", "melee_atk", "melee_def", "dodge", "toughness", "strength", "dexterity", "perception", "ranged", "medicine", "mechanics", "athletics", "stealth", "leadership"]:
		top[k] = 100.0
	m.set_meta("combat_stats", top)
	m.set("athletics", 100.0)
	m.set("stealth", 100.0)
	var winv: RefCounted = m.get("inv")
	if winv != null:
		winv.set("athletics", 100.0)
	var powers: Array = []
	for id: String in KCombatArms.ARMS.keys():
		powers.append([id, String((KCombatArms.ARMS[id] as Dictionary).get("default", ""))])
	m.set_meta("powers", powers)
	m.set_meta("manual_arms", true)
	m.set_meta("all_moves", true)
	# every use: the supplies in its pack, a cyber mod in its body (KCombatUses)
	m.set_meta("body_mods", ["cyber_eye"])
	KCombatUses.ensure_items()
	var inv: RefCounted = m.get("inv")
	if inv != null:
		for it: Array in [["bandage", 10], ["medkit", 3], ["repair_kit", 3], ["throwing_knife", 8], ["gene_regen", 5], ["gene_adrenal", 5], ["purgative", 5], ["ration", 6], ["waterskin", 1]]:
			inv.call("add", String(it[0]), int(it[1]))


## the test wizard's own icons on the bar: raiders to try things on, a Stalker, the party made whole
func _on_selection_tools() -> void:
	var bar: Node = hud.get("abilities")
	if bar == null:
		return
	var lead: Node3D = party.call("leader")
	if lead == null or not lead.has_meta("all_moves"):
		bar.set("host_abilities", [])
		return
	bar.set("host_abilities", [
		{"id": "host:raiders", "label": "Bring raiders", "glyph": "raiders", "tip": "Three raiders come through the gate (H)",
			"call": func() -> String: return "%d raiders at the gate" % raid(3).size()},
		{"id": "host:stalker", "label": "Bring a Stalker", "glyph": "stalker", "tip": "A plated Stalker walks in: swords barely mark it; try AP rounds, the arc caster, a blast",
			"call": _bring_stalker},
		{"id": "host:hours", "label": "Pass six hours", "glyph": "hourglass", "tip": "Six hours on the road go by for the party: hunger, thirst, weariness (and the cold, in cold air) rise; open wounds fester (fever, then the blood poisoned), dressed ones heal, the healed scar",
			"call": _pass_hours},
		{"id": "host:camp", "label": "Make camp", "glyph": "campfire", "tip": "Eight hours asleep by a fire and water: weariness and the cold gone, hunger and thirst risen a little, every waterskin filled; wounds go on festering or healing",
			"call": _make_camp},
		{"id": "host:heal", "label": "Make the party whole", "glyph": "heal", "tip": "Every limb, the blood and the poise back, every status gone",
			"call": _heal_party},
	])


func _bring_stalker() -> String:
	var lead: Node3D = party.call("leader")
	var stn := KCombatStalker.make("st_blade", combat.get("director"), combat.get("links"))
	var body := KMechBody.new().take(stn, "Stalker", party.get("ground_y"))
	party.add_child(body)
	body.position = (lead.call("feet") as Vector3) + Vector3(0.0, 0.0, 12.0)
	combat.call("enlist_mech", body, "foe")
	return "A Stalker comes on"


func _heal_party() -> String:
	for m_v: Variant in party.get("members"):
		var f: Dictionary = combat.call("fighter", m_v)
		if f.is_empty():
			continue
		var st := f["stats"] as KCombatStats
		for z: String in KCombatStats.LIMBS:
			st.limbs[z]["hp"] = st.limbs[z]["max_hp"]
			st.limbs[z]["bleed_rate"] = 0.0
			st.limbs[z]["crippled"] = false
		st.blood_pool = st.max_blood_pool
		st.poise = st.max_poise
		st.status.clear()
		st.needs = KCombatNeeds.INIT.duplicate()
		KCombatNeeds.sync(st)
		st.wounds.clear()
		st.scars.clear()
		st.pain = 0.0
	return "The party is whole"


func _make_camp() -> String:
	for m_v: Variant in party.get("members"):
		combat.call("ready_member", m_v)
	var r: Dictionary = combat.call("camp", 8.0)
	return "The party camps eight hours" + _hours_said(r)


func _hours_said(r: Dictionary) -> String:
	var bits := PackedStringArray()
	for m_v: Variant in r:
		var x: Dictionary = r[m_v]
		var who := String((m_v as Node3D).get("who"))
		if float(x["fever"]) > 0.0:
			bits.append("%s fevered%s" % [who, " (septic)" if bool(x["septic"]) else ""])
		if not (x["scarred"] as Array).is_empty():
			bits.append("%s scarred" % who)
		var nd: Dictionary = x.get("needs", {})
		if not (nd.get("crossed", []) as Array).is_empty():
			bits.append("%s %s" % [who, ", ".join(nd["crossed"])])
	return (": " + ", ".join(bits)) if not bits.is_empty() else ""


func _pass_hours() -> String:
	for m_v: Variant in party.get("members"):
		combat.call("ready_member", m_v)
	var r: Dictionary = combat.call("pass_hours", 6.0)
	return "Six hours on the road" + _hours_said(r)


static func ground(_x: float, _z: float) -> float:
	return 0.0


func _build_yard() -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.30, 0.46, 0.68)
	psm.sky_horizon_color = Color(0.78, 0.74, 0.66)
	psm.ground_horizon_color = Color(0.62, 0.56, 0.46)
	psm.ground_bottom_color = Color(0.36, 0.31, 0.25)
	sky.sky_material = psm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.9
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-46.0, 38.0, 0.0)
	sun.light_energy = 1.5
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 70.0
	add_child(sun)
	# the ground: packed earth, a little uneven in colour so a walking figure reads against it
	var gm := MeshInstance3D.new()
	gm.name = "Ground"
	var pm := PlaneMesh.new()
	pm.size = Vector2(YARD * 2.0 + 30.0, YARD * 2.0 + 30.0)
	gm.mesh = pm
	var sh := Shader.new()
	sh.code = "shader_type spatial;\nvarying vec3 wp;\nfloat h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }\nfloat n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }\nvoid vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }\nvoid fragment() {\n\tfloat a = n(wp.xz * 0.35) * 0.6 + n(wp.xz * 1.9) * 0.3 + n(wp.xz * 9.0) * 0.1;\n\tvec3 earth = mix(vec3(0.115, 0.078, 0.046), vec3(0.215, 0.158, 0.098), a);\n\tfloat flag = step(0.94, max(abs(fract(wp.x / 3.0) - 0.5), abs(fract(wp.z / 3.0) - 0.5)) * 2.0);\n\tALBEDO = mix(earth, earth * 0.72, flag * 0.5);\n\tROUGHNESS = 0.95;\n}\n"
	var smat := ShaderMaterial.new()
	smat.shader = sh
	gm.material_override = smat
	add_child(gm)
	# the yard's wall: rammed earth, a gate gap to the south
	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.30, 0.215, 0.135)
	wall_mat.roughness = 0.95
	for spec: Array in [[Vector3(0, 1.3, -YARD), Vector3(YARD * 2.0, 2.6, 0.7)], [Vector3(-YARD, 1.3, 0), Vector3(0.7, 2.6, YARD * 2.0)], [Vector3(YARD, 1.3, 0), Vector3(0.7, 2.6, YARD * 2.0)],
			[Vector3(-YARD * 0.55, 1.3, YARD), Vector3(YARD * 0.9, 2.6, 0.7)], [Vector3(YARD * 0.55, 1.3, YARD), Vector3(YARD * 0.9, 2.6, 0.7)]]:
		var w := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = spec[1]
		w.mesh = bm
		w.position = spec[0]
		w.material_override = wall_mat
		add_child(w)


## a trade prop's model (data/props/trade), a fresh copy
static func trade_model(key: String) -> Node3D:
	if not _trade_cache.has(key):
		var node: Node3D = null
		var path := TRADE + key + ".glb"
		if FileAccess.file_exists(path):
			var doc := GLTFDocument.new()
			var st := GLTFState.new()
			if doc.append_from_file(path, st) == OK:
				node = doc.generate_scene(st) as Node3D
		_trade_cache[key] = node
	var tpl: Node3D = _trade_cache[key]
	return (tpl.duplicate() as Node3D) if tpl != null else Node3D.new()


## a trade prop stood in the yard as a thing to haul: its weight is its box's volume, filled as it is (`solid`), in
## its material
func _load(key: String, label: String, mat: String, solid: float, at: Vector3, yaw: float = 0.0, store_places: int = 0, copies: int = 1) -> String:
	var holder := Node3D.new()
	holder.name = key
	var bb := AABB()
	for c in range(copies):
		var model := trade_model(key)
		bb = KItemThumbs.bounds(model)
		if bb.size.length() < 0.01:
			bb = AABB(Vector3(-0.4, 0.0, -0.3), Vector3(0.8, 0.6, 0.6))
		# several of a thing stand side by side as one load
		model.position = Vector3(-bb.get_center().x + (float(c) - float(copies - 1) * 0.5) * (bb.size.x + 0.04), -bb.position.y, -bb.get_center().z)
		holder.add_child(model)
	var half := Vector3(bb.size.x * float(copies), bb.size.y, bb.size.z) * 0.5
	var mass := bb.size.x * bb.size.y * bb.size.z * solid * KItems.density(mat) * float(copies)
	if store_places > 0:
		return party.call("add_store", holder, at, label, store_places, mass, half, yaw)
	return party.call("add_haulable", holder, at, label, mass, half, yaw)


func _first(key: String, value: String, also: String = "") -> String:
	for id_v: Variant in KItems.ids_where(key, value):
		if also == "" or str(id_v).contains(also):
			return str(id_v)
	return ""


func _stock() -> void:
	# loose things by the gate: arms, a shield, tools, food, arrows, something to wear, two packs
	var loose: Array = [["spear", 1], ["sword", 1], ["shield", 1], ["hammer", 1], ["pickaxe", 1], ["bread", 3], ["bucket", 1], ["lantern", 1]]
	var arrow := _first("kind", "arrow")
	if arrow != "":
		loose.append([arrow, 24])
	var x := -6.0
	for row: Array in loose:
		if KItems.has_item(str(row[0])):
			ids[str(row[0])] = party.call("add_item", str(row[0]), int(row[1]), Vector3(x, 0.0, 5.5), 0.5 + x)
			x += 1.4
	var packs: Array = KItems.ids_where("cat", "pack")
	var small := ""
	var large := ""
	for p_v: Variant in packs:
		var it := KItems.get_item(str(p_v))
		if not str(p_v).contains("_f_") or it.has("est"):
			continue                          # the sisters' body's cut, and a model that is here
		var n := int((it["pack"] as Dictionary).get("slots", 0))
		if n <= 12 and small == "":
			small = str(p_v)
		if n >= 32 and large == "":
			large = str(p_v)
	if small != "":
		ids["small_pack"] = party.call("add_item", small, 1, Vector3(-5.0, 0.0, 7.6), 0.3)
	if large != "":
		ids["large_pack"] = party.call("add_item", large, 1, Vector3(-3.0, 0.0, 7.6), -0.4)
	var plate := ""
	for a_v: Variant in KItems.ids_where("slot", "torso"):
		var it2 := KItems.get_item(str(a_v))
		if str(a_v).contains("_f_") and str(it2.get("mat", "")) == "steel" and not it2.has("est"):
			plate = str(a_v)
			break
	if plate != "":
		ids["plate"] = party.call("add_item", plate, 1, Vector3(-1.0, 0.0, 7.6), 0.0)
	# chests: opened like any inventory
	ids["larder"] = _load("container_larder_chest", "Larder chest", "hardwood", 0.22, Vector3(5.0, 0.0, 4.0), -0.5, 24)
	ids["tools"] = _load("guild_tool_chest", "Guild tool chest", "hardwood", 0.25, Vector3(7.2, 0.0, 2.6), 0.3, 16)
	var larder: RefCounted = (party.get("things") as Dictionary)[ids["larder"]]["inv"]
	for row2: Array in [["bread", 6], ["cup", 2], ["bowl", 2], ["ladle", 1]]:
		if KItems.has_item(str(row2[0])):
			larder.call("add", str(row2[0]), int(row2[1]))
	var tools: RefCounted = (party.get("things") as Dictionary)[ids["tools"]]["inv"]
	for tid: String in ["hammer", "saw", "smith_tongs", "sickle", "hoe"]:
		if KItems.has_item(tid):
			tools.call("add", tid, 1)
	# loads: what one can lift, what takes both, what the two of them cannot shift
	ids["crate"] = _load("container_slatted_crate", "Slatted crate", "wood", 0.35, Vector3(-7.0, 0.0, -2.0), 0.2)
	ids["barrel"] = _load("container_banded_barrel", "Full barrel", "water", 0.70, Vector3(-4.0, 0.0, -4.5))
	ids["bale"] = _load("cotton_bale", "Cotton bale", "cotton", 0.9, Vector3(-9.5, 0.0, -5.0), 0.7)
	ids["salt"] = _load("salt_block", "Salt block", "stone", 0.82, Vector3(0.5, 0.0, -6.0), 0.1)
	ids["coffer"] = _load("container_treasury_coffer", "Iron-bound coffer, full", "iron", 0.17, Vector3(4.5, 0.0, -5.0), -0.3)
	ids["ingots"] = _load("bronze_ingot_stack", "Pallet of bronze ingots", "bronze", 0.62, Vector3(8.5, 0.0, -7.5), 0.4, 0, 4)
	# a cart: its bed is a store, and it is pulled on its wheels by one strong enough for it and its load
	var sp := KratorCaravanSpawner.new()
	var tr: Dictionary = sp.spawn_trailer("fc_narrow_wynd_cask_dray")
	sp.free()
	if not tr.is_empty():
		var cart_root := tr["root"] as Node3D
		var cb := KItemThumbs.bounds(cart_root)
		var tare := cb.size.x * cb.size.y * cb.size.z * 0.07 * KItems.density("hardwood")
		ids["cart"] = party.call("add_cart", cart_root, Vector3(11.0, 0.0, 7.0), "Cask dray", 16, tare, float(tr["wheelbase_m"]), float(tr["wheel_radius"]), tr["wheel_rig"], -2.0, cb.size * 0.5)


## raiders at the gate: `n` of the fell gangs, each sent at one of the party, from `z` south
var _raids := 0
var _demo_band: Array = []


func raid(n: int = 3, z: float = YARD - 3.0, skill: float = 0.6) -> Array:
	var out: Array = []
	_raids += 1                                   # (each raid a band of its own: it breaks as one)
	var mine: Array = party.get("members")
	for i in range(n):
		var k := (combat.get("foes") as Array).size()
		var preset := PlayerAvatar.roll_random_preset(4100 + 37 * k, "fellgangs", "male", "raider_%d" % (k + 1))
		var foe: Node3D = combat.call("add_foe", preset, Vector3((float(i) - float(n - 1) * 0.5) * 1.8, 0.0, z), PI, skill, "raid%d" % _raids)
		if foe == null:
			continue
		out.append(foe)
		if not mine.is_empty():
			combat.call("order_attack", [foe], mine[i % mine.size()])
	if not out.is_empty():
		hud.call("say", "%d raiders at the gate" % out.size())
	return out


func _place_cam(k: float) -> void:
	var lead: Node3D = party.call("leader")
	# a ruin the leader stands in is cut away above its storey, so the camera sees the floor it is on
	if combat != null and lead != null:
		var lf: Vector3 = lead.call("feet")
		for r_v: Variant in combat.get("ruins"):
			var r := r_v as KRuin
			if r == null or not is_instance_valid(r):
				continue
			var inside := r.covers(lf.x, lf.z) and not r.down
			r.set_cutaway(lf.y + r.storey_h * 0.85 if inside else INF)
	if bool(party.get("first_person")) and lead != null:
		cam.global_position = party.call("eye")
		cam.rotation = Vector3(fp_pitch, fp_yaw + PI, 0.0)
		return
	if lead != null:
		focus = focus.lerp((lead.call("feet") as Vector3) + Vector3(0.0, 1.0, 0.0), k)
	var dir := Vector3(sin(cam_yaw) * cos(cam_pitch), -sin(cam_pitch), cos(cam_yaw) * cos(cam_pitch))
	cam.global_position = focus + dir * cam_dist
	cam.look_at(focus, Vector3.UP)


func _ray(at: Vector2) -> Array:
	return [cam.project_ray_origin(at), cam.project_ray_normal(at)]


## Space stops and starts the clock wherever the mouse or focus is: it is taken before any button could take it
func _input(ev: InputEvent) -> void:
	var k := ev as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_SPACE:
		toggle_clock()
		get_viewport().set_input_as_handled()


func toggle_clock() -> bool:
	var dir := combat.get("director") as KCombatDirector
	var p := dir.toggle_tactical_pause()
	hud.call("say", "The clock is stopped: orders wait (Space)" if p else "The clock runs")
	var bar: Node = hud.get("abilities")
	if bar != null:
		bar.set("paused", p)
	return p


func _unhandled_input(ev: InputEvent) -> void:
	var fp: bool = party.get("first_person")
	var mm := ev as InputEventMouseMotion
	if mm != null:
		if fp:
			fp_yaw -= mm.relative.x * 0.0032
			fp_pitch = clampf(fp_pitch - mm.relative.y * 0.0032, -1.3, 1.3)
		elif _orbiting:
			cam_yaw -= mm.relative.x * 0.006
			cam_pitch = clampf(cam_pitch - mm.relative.y * 0.005, -1.45, -0.12)
		else:
			var r := _ray(mm.position)
			var on_foe := str(combat.call("hover", r[0], r[1]))
			hud.call("set_hover", on_foe if on_foe != "" else str(party.call("hover", r[0], r[1])), mm.position)
		return
	var mb := ev as InputEventMouseButton
	if mb != null:
		if mb.button_index == MOUSE_BUTTON_MIDDLE:
			_orbiting = mb.pressed
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam_dist = maxf(3.0, cam_dist * 0.9)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam_dist = minf(40.0, cam_dist * 1.1)
		elif mb.pressed and (mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT):
			# from her own eyes the click is on what she looks at
			var at := get_viewport().get_visible_rect().size * 0.5 if fp else mb.position
			var r2 := _ray(at)
			var right := mb.button_index == MOUSE_BUTTON_RIGHT
			if fp and strike_at(r2[0], r2[1], right):
				pass                             # (a blow by hand at what she looks at)
			elif not bool(combat.call("click", r2[0], r2[1], right, mb.shift_pressed)):
				var on: Dictionary = party.call("click", r2[0], r2[1], right, mb.shift_pressed)
				if right and str(on.get("kind", "")) == "ground":
					combat.call("note_move", party.get("selected"))
		return
	var k := ev as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	match k.keycode:
		KEY_ESCAPE:
			if fp:
				_first_person(false)
			elif not bool(hud.call("close_all")):
				KratorGalleryNav.return_to_gallery(get_tree())
		KEY_F:
			_first_person(not fp)
		KEY_H:
			raid()
		KEY_Q:
			if fp:
				combat.call("defend", party.call("leader"), "parry")
		KEY_C:
			if fp:
				combat.call("defend", party.call("leader"), "dodge")
		KEY_Z:
			_aim_i = (_aim_i + 1) % AIM_CYCLE.size()
			combat.call("order_aim", party.get("selected"), AIM_CYCLE[_aim_i])
			hud.call("say", "Go for the %s" % str(AIM_CYCLE[_aim_i]).replace("_", " ") if AIM_CYCLE[_aim_i] != "" else "Strike where you can")
		KEY_I:
			hud.call("toggle_inventory")
		KEY_E:
			hud.call("toggle_equipment")
		KEY_TAB:
			var ms: Array = party.get("members")
			var at_i := ms.find(party.call("leader"))
			party.call("select_index", (at_i + 1) % maxi(1, ms.size()))
		KEY_G:
			for h_v: Variant in (party.get("hauls") as Array).duplicate():
				if ((h_v as Dictionary)["members"] as Array).has(party.call("leader")):
					party.call("put_down", str((h_v as Dictionary)["thing"]))
		_:
			if k.keycode >= KEY_1 and k.keycode <= KEY_9:
				party.call("select_index", int(k.keycode - KEY_1), k.shift_pressed)


## the one walked by hand strikes at what a look is on: true if it was on a foe (struck or not: the HUD says why not)
func strike_at(o: Vector3, d: Vector3, heavy: bool) -> bool:
	var on: Dictionary = combat.call("aim", o, d)
	if on.is_empty():
		return false
	var res: Dictionary = combat.call("strike", party.call("leader"), on["foe"], str(on["zone"]), heavy)
	if bool(res.get("ok", false)):
		hud.call("say", "%s  ·  %s" % [str(res["label"]), str(on["zone"]).replace("_", " ")])
	elif str(res.get("why", "")) != "":
		hud.call("say", str(res["why"]))
	return true


func _first_person(on: bool) -> void:
	party.call("set_first_person", on)
	var lead: Node3D = party.call("leader")
	if on and lead != null:
		fp_yaw = float(lead.get("yaw")) - PI
		fp_pitch = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if bool(party.get("first_person")) else Input.MOUSE_MODE_VISIBLE
	hud.call("set_hover", "", Vector2.ZERO)


func _process(dt: float) -> void:
	var vel := Vector3.ZERO
	if bool(party.get("first_person")):
		var f := Input.get_axis("ui_down", "ui_up") + (1.0 if Input.is_key_pressed(KEY_W) else 0.0) - (1.0 if Input.is_key_pressed(KEY_S) else 0.0)
		var s := (1.0 if Input.is_key_pressed(KEY_D) else 0.0) - (1.0 if Input.is_key_pressed(KEY_A) else 0.0)
		var fwd := Vector3(-sin(fp_yaw + PI), 0.0, -cos(fp_yaw + PI))
		var right := Vector3(fwd.z, 0.0, -fwd.x) * -1.0
		vel = (fwd * clampf(f, -1.0, 1.0) + right * s)
		if vel.length() > 1.0:
			vel = vel.normalized()
		vel *= 4.4 if Input.is_key_pressed(KEY_SHIFT) else 1.9
		var lead: Node3D = party.call("leader")
		# her body faces the way she looks, whichever way she steps (mid blow it stays as the blow has it)
		if lead != null:
			lead.set("look_yaw", fp_yaw if bool(combat.call("can_walk", lead)) else NAN)
		# what she looks at, and what a click would do with it
		var c := get_viewport().get_visible_rect().size * 0.5
		var rc := _ray(c)
		var on_foe := str(combat.call("aim_text", rc[0], rc[1], lead))
		hud.call("set_hover", on_foe if on_foe != "" else str(party.call("hover", rc[0], rc[1])), c + Vector2(8.0, 8.0))
		# mid strike or guard her feet stay where they are
		if lead != null and not bool(combat.call("can_walk", lead)):
			vel = Vector3.ZERO
	else:
		cam_yaw += ((1.0 if Input.is_key_pressed(KEY_Q) else 0.0) - (1.0 if Input.is_key_pressed(KEY_R) else 0.0)) * dt * 1.6
	# (the clock stopped, nobody moves; orders are still taken, and wait)
	if not (combat.get("director") as KCombatDirector).tactical_paused:
		party.call("step", dt, vel)
		combat.call("step", dt)
	_cross.visible = bool(party.get("first_person"))
	_place_cam(1.0 - exp(-dt * 6.0))
	if _demo != "" or _shot != "":
		_run_demo(dt)


## the staged views: each a few orders given as the player would give them, then the picture
func _run_demo(dt: float) -> void:
	_t += dt
	var ms: Array = party.get("members")
	if ms.size() < 2:
		if _t > 2.0:
			print("party_yard: the sisters are not here (no character pieces in this checkout)")
			get_tree().quit(1)
		return
	var kira: Node3D = ms[0]
	var kiri: Node3D = ms[1]
	match _demo:
		"inventory":
			if _step == 0 and _t > 0.5:
				_step = 1
				for key: String in ["spear", "bread", "shield", "hammer", "large_pack", "plate"]:
					if ids.has(key) and (party.get("things") as Dictionary).has(ids[key]):
						var t: Dictionary = (party.get("things") as Dictionary)[ids[key]]
						(kira.get("inv") as RefCounted).call("add", str(t["item_id"]), int(t["n"]))
						party.call("remove_thing", str(ids[key]))
				var inv: RefCounted = kira.get("inv")
				for i in range((inv.get("body") as Array).size()):
					var st: Variant = (inv.get("body") as Array)[i]
					if st != null and KItems.is_pack(str((st as Dictionary)["id"])):
						inv.call("equip_from", "body", i)
						break
				inv.call("add", "bread", 4, "pack")
				inv.call("add", "lantern", 1, "pack")
				hud.call("toggle_equipment", true)
				cam_dist = 6.5
				cam_yaw = 2.6
			if _step == 1 and _t > 0.9 and int(hud.get("thumbs").call("pending")) == 0:
				_shot_at = _t + 0.5
				_step = 2
		"haul":
			if _step == 0 and _t > 0.5:
				_step = 1
				party.call("select", kira)
				party.call("select", kiri, true)
				party.call("order_interact", str(ids["coffer"]), [], true)
			if _step == 1 and bool(((party.get("things") as Dictionary)[ids["coffer"]] as Dictionary).get("carried", false)):
				_step = 2
				party.call("order_move", Vector3(-2.0, 0.0, 1.5))
				_shot_at = _t + 2.6
				cam_dist = 8.0
				cam_yaw = 0.9
		"cart":
			if _step == 0 and _t > 0.5 and ids.has("cart"):
				_step = 1
				party.call("select", kiri)
				party.call("order_interact", str(ids["cart"]), [], true)
			if _step == 1 and bool(((party.get("things") as Dictionary)[ids["cart"]] as Dictionary).get("carried", false)):
				_step = 2
				party.call("order_move", Vector3(2.0, 0.0, 9.0))
				_t = 10.0
			if _step == 2 and _t > 13.0:
				_step = 3
				party.call("order_move", Vector3(-4.0, 0.0, 2.0))
				_shot_at = _t + 2.4
				cam_dist = 9.0
				cam_yaw = 2.4
		"heavy":
			if _step == 0 and _t > 0.5:
				_step = 1
				party.call("select", kira)
				var res: Dictionary = party.call("order_interact", str(ids["ingots"]), [], true)
				hud.call("say", str(res.get("why", "")))
				var r := _ray(cam.unproject_position(((party.get("things") as Dictionary)[ids["ingots"]] as Dictionary)["pos"] as Vector3))
				hud.call("set_hover", str(party.call("interaction_text", str(ids["ingots"]))), Vector2(900, 380))
				focus = ((party.get("things") as Dictionary)[ids["ingots"]] as Dictionary)["pos"] as Vector3
				_shot_at = _t + 0.8
		"fight":
			if _step == 0 and _t > 0.5:
				_step = 1
				raid(3, 9.5)
				cam_dist = 9.5
				cam_yaw = 1.15
				cam_pitch = -0.42
			if _step == 1 and int(combat.get("exchanges")) >= 3:
				_step = 2
				_shot_at = _t + 0.45
			if _step == 1 and _t > 40.0:
				print("party_yard: no exchange in 40 s")
				get_tree().quit(1)
		"blast":
			# an incendiary among the raiders as they come on: the fireball, the near thrown down, the rest burning
			if _step == 0 and _t > 0.5:
				_step = 1
				ids["blast_foes"] = raid(3, 8.0)
				cam_dist = 11.0
				cam_yaw = 1.0
				cam_pitch = -0.32
			if _step == 1 and _t > 1.3:
				_step = 2
				var foes: Array = ids["blast_foes"]
				var mid := Vector3.ZERO
				for r_v: Variant in foes:
					mid += (r_v as Node3D).call("feet") as Vector3
				mid /= maxf(1.0, float(foes.size()))
				combat.call("incendiary", mid + Vector3(0.4, 0.0, 0.3))
				_shot_at = _t + _blast_t
		"hazards":
			# the yard's own hazards as they look (KHazardLook; --overlay adds the debug shapes): a lava pool and a gas cloud off to the side, and a cryo and a frag
			# mine in the raiders' road (exposed, so the overlay shows them); the picture when the first goes off
			if _step == 0 and _t > 0.5:
				_step = 1
				var hz := combat.get("hazards") as KHazardSet
				hz.set_overlay(OS.get_cmdline_user_args().has("--overlay"))
				var k0: Vector3 = kira.call("feet")
				hz.add(KHazard.record("yard-lava", k0 + Vector3(-5.0, 0.0, 4.0), {"kind": "lava", "shape": {"type": "cyl", "r": 1.6, "h": 0.6}}))
				hz.add(KHazard.record("yard-gas", k0 + Vector3(5.0, 0.0, 5.0), {"kind": "gas", "shape": {"type": "sphere", "r": 2.2, "y0": 1.0}}))
				hz.lay_mine("cryo", k0 + Vector3(-0.8, 0.0, 4.2), {"exposed": true})
				hz.lay_mine("frag", k0 + Vector3(1.2, 0.0, 5.0), {"exposed": true})
				hz.detonated.connect(func(_r: Dictionary, _a: Vector3, _l: String, _left: Dictionary):
					if _shot_at < 0.0:
						_shot_at = _t + _blast_t)
				raid(3, 8.0)
				cam_dist = 11.0
				cam_yaw = 1.0
				cam_pitch = -0.36
			if _step == 1 and _t > 40.0:
				print("party_yard: no mine went off in 40 s")
				get_tree().quit(1)
		"storm":
			# a hot dust storm over the yard (core/hazard's ambient air): the fog by the sight it leaves, the dust blowing,
			# and the fighters short of breath and overheating as they close
			if _step == 0 and _t > 0.5:
				_step = 1
				var hz := combat.get("hazards") as KHazardSet
				hz.provide("dust", func(_p: Vector3, _tt: float) -> float: return 600.0)
				hz.provide("temperature", func(_p: Vector3, _tt: float) -> float: return 56.0)
				var air := KHazardAir.new()
				air.name = "Air"
				add_child(air)
				ids["air"] = air
				raid(3, 9.0)
				cam_dist = 9.5
				cam_yaw = 1.0
				cam_pitch = -0.3
				_shot_at = _t + 6.0
			if ids.has("air"):
				var we: WorldEnvironment = null
				for c_v: Variant in get_children():
					if c_v is WorldEnvironment:
						we = c_v
				if we != null:
					(ids["air"] as KHazardAir).step(combat.get("hazards") as KHazardSet, cam, we.environment)
		"ruin":
			# an Ancient ruin beside the yard: the sisters on its first floor (Kiri on a weak piece), raiders coming up the
			# ramp after them, and at 7 s two incendiaries inside bring it down. --blast-t: the picture's second
			if _step == 0 and _t > 0.5:
				_step = 1
				var k0: Vector3 = kira.call("feet")
				var r := KRuin.new()
				r.name = "Ruin"
				add_child(r)
				r.build({"id": "yard-ruin", "at": k0 + Vector3(0.0, 0.0, 9.0), "w": 12.0, "d": 9.0, "storeys": 2, "seed": 3, "weak": 0.3, "hp": 100.0},
					combat.get("hazards"))
				combat.call("add_ruin", r)
				ids["ruin"] = r
				var spots: Array = []
				for pc: Dictionary in r.pieces:
					if int(pc["storey"]) == 1:
						spots.append([bool(pc["weak"]), r.position + Vector3((float(pc["x0"]) + float(pc["x1"])) * 0.5, float(pc["y"]), (float(pc["z0"]) + float(pc["z1"])) * 0.5)])
				spots.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
				raid(3, 4.0)
				for pair: Array in [[kira, spots[0][1]], [kiri, spots[spots.size() - 1][1]]]:
					(pair[0] as Node3D).position = pair[1]
					var fd: Dictionary = combat.call("fighter", pair[0])
					if not fd.is_empty():
						fd["y"] = (pair[1] as Vector3).y
				cam_dist = 17.0
				cam_yaw = 0.7
				cam_pitch = -0.28
				_shot_at = _t + _blast_t
			if _step == 1 and _t > 7.0 and ids.has("ruin"):
				_step = 2
				combat.call("incendiary", (ids["ruin"] as Node3D).global_position + Vector3(2.0, 0.0, 0.0))
			if _step == 2 and _t > 7.4:
				_step = 3
				combat.call("incendiary", (ids["ruin"] as Node3D).global_position + Vector3(-2.0, 0.0, 0.0))
		"valley":
			# one of the Ancient's Valley's open towers as the page made it (godot/data/valley/climbs.json: the reed skeleton,
			# weak floors on its second and third storeys), set down south of the yard: the sisters on its second storey (Kiri
			# on a weak piece), raiders up the stair after them, and at 9 s two incendiaries in its lobby. --blast-t: the
			# picture's second
			if _step == 0 and _t > 0.5:
				_step = 1
				var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/valley/climbs.json"))
				var rec: Dictionary = (g["climbs"] as Array).filter(func(c): return String(c["family"]) == "reed" and int(c["climb"].get("weak", 0)) > 0)[0]
				var k0: Vector3 = kira.call("feet")
				var T: Dictionary = rec["tower"]
				var r := KRuin.new()
				r.name = "Tower"
				add_child(r)
				r.from_climb(rec, combat.get("hazards"), {"offset": Vector3(k0.x - float(T["x"]), 0.0, k0.z + 24.0 - float(T["z"])), "hp": 100.0})
				combat.call("add_ruin", r)
				ids["ruin"] = r
				var spots: Array = []
				for pc: Dictionary in r.pieces:
					if int(pc["storey"]) == 2 and not bool(pc.get("landing", false)):
						spots.append([bool(pc["weak"]), r.to_global(pc["c"] as Vector3)])
				spots.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
				raid(3, 4.0)
				for pair: Array in [[kira, spots[0][1]], [kiri, spots[spots.size() - 1][1]]]:
					(pair[0] as Node3D).position = pair[1]
					var fd: Dictionary = combat.call("fighter", pair[0])
					if not fd.is_empty():
						fd["y"] = (pair[1] as Vector3).y
				cam_dist = 46.0
				cam_yaw = 0.55
				cam_pitch = -0.22
				_shot_at = _t + _blast_t
			if _step == 1 and _t > 9.0 and ids.has("ruin"):
				_step = 2
				combat.call("incendiary", (ids["ruin"] as Node3D).global_position + Vector3(3.0, 0.0, 0.0))
			if _step == 2 and _t > 9.4:
				_step = 3
				combat.call("incendiary", (ids["ruin"] as Node3D).global_position + Vector3(-3.0, 0.0, 0.0))
		"cracks":
			# a one-storey ruin seen from above: its weak slabs sag, darker, cracked (one to six cracks each)
			if _step == 0 and _t > 0.5:
				_step = 1
				var k0: Vector3 = kira.call("feet")
				var r := KRuin.new()
				r.name = "Ruin"
				add_child(r)
				r.build({"id": "crack-ruin", "at": k0 + Vector3(0.0, 0.0, 0.0), "w": 14.0, "d": 10.0, "storeys": 1, "seed": 9, "weak": 0.55, "hp": 100.0, "nx": 4, "nz": 3},
					combat.get("hazards"))
				cam_dist = 13.0
				cam_yaw = 0.3
				cam_pitch = -1.05
				_shot_at = _t + 0.6
		"artifacts":
			# the Ancients' artifacts against a Stalker: Kira with a laser lance and a shield, Kiri a heat ray, a freeze ray and
			# gravity grenades; the Stalker comes on through it. --blast-t: the picture's second
			if _step == 0 and _t > 0.5:
				_step = 1
				var k0: Vector3 = kira.call("feet")
				var stn := KCombatStalker.make("st_blade", combat.get("director"), combat.get("links"))
				var body := KMechBody.new().take(stn, "Stalker", party.get("ground_y"))
				party.add_child(body)
				body.position = k0 + Vector3(2.0, 0.0, 10.0)
				combat.call("enlist_mech", body, "foe")
				for m: Node3D in [kira, kiri]:
					combat.call("enlist", m, "party")
				combat.call("arm", kira, "laser")
				combat.call("arm", kira, "shield")
				combat.call("arm", kiri, "heat_ray")
				combat.call("arm", kiri, "freeze_ray")
				combat.call("arm", kiri, "grenade", "gravity")
				cam_dist = 11.0
				cam_yaw = 0.9
				cam_pitch = -0.3
				_shot_at = _t + _blast_t
		"abilities":
			# the test wizard selected, raiders come, its bar's arc caster pressed: the bar, scrolled to its arms
			if _step == 0 and _t > 0.5 and ms.size() >= 3:
				_step = 1
				party.call("select_index", 2)
				raid(3, 11.0, 0.6)
				cam_dist = 12.0
				cam_yaw = 0.7
				cam_pitch = -0.36
			if _step == 1 and _t > 2.2:
				_step = 2
				var bar: Node = hud.get("abilities")
				for ab_v: Variant in KCombatAbilities.of(combat, party.call("leader")):
					if String((ab_v as Dictionary)["id"]) in ["arm:arc_caster", "guard:block"]:
						bar.call("use", ab_v, false)
				(bar.get("_scroll") as ScrollContainer).scroll_vertical = int(OS.get_environment("KRATOR_BAR_SCROLL")) if OS.get_environment("KRATOR_BAR_SCROLL") != "" else 700
				_shot_at = _t + _blast_t
		"wizard":
			# the Test Wizard selected, close: the Bus Wizard he is dressed as
			if _step == 0 and _t > 0.5 and ms.size() >= 3:
				_step = 1
				party.call("select_index", 2)
				cam_dist = 3.6
				cam_yaw = PI
				cam_pitch = -0.12
				_shot_at = _t + 1.5
		"ko":
			# a fight; Kira bleeding out on the ground, selected: the status window's Dying count, Stamina and Pain; the
			# bar's Revive (Kiri's) next to her
			if _step == 0 and _t > 0.5:
				_step = 1
				raid(2, 12.0, 0.6)
				cam_dist = 8.0
				cam_yaw = 0.6
				cam_pitch = -0.4
			if _step == 1 and _t > 2.5:
				_step = 2
				var kf: Dictionary = combat.call("ready_member", kira)
				var kst := kf["stats"] as KCombatStats
				kst.blood_pool = 0.22 * kst.max_blood_pool
				kst.pain = 70.0
				kst.limbs["chest"]["bleed_rate"] = 0.8
				var jf: Dictionary = combat.call("ready_member", kiri)
				(jf["stats"] as KCombatStats).stamina = 0.18 * (jf["stats"] as KCombatStats).max_stamina
				party.call("select", kira)
				_shot_at = _t + maxf(_blast_t, 1.5)
		"morale":
			# a raid of three; two struck down, the band breaks and runs; Kira, shaken, selected: the Morale bar and row,
			# the Shaken pill, the bar's Rally
			if _step == 0 and _t > 0.5:
				_step = 1
				_demo_band = raid(3, 9.0, 0.5)
				cam_dist = 9.0
				cam_yaw = 0.5
				cam_pitch = -0.42
			if _step == 1 and _t > 1.3:
				_step = 2
				var kf: Dictionary = combat.call("ready_member", kira)
				for i in 2:
					var bf: Dictionary = combat.call("fighter", _demo_band[i])
					if not bf.is_empty():
						combat.call("_down", bf, kf, "chest")
				var kst := kf["stats"] as KCombatStats
				kst.morale = 28.0                      # (after the falls she felt: shaken still)
				KCombatMorale.sync(kst)
				party.call("select", kira)
				_shot_at = _t + 1.2
		"needs":
			# eighteen hours on the road in cold air (2 °C): hungry, thirsty, weary and cold; Kira eats and drinks from
			# what she carries, then is selected: the status window's Needs row and pills, the bar's Eat and Drink
			if _step == 0 and _t > 0.5:
				_step = 1
				for m_v: Variant in ms:
					combat.call("ready_member", m_v)
				combat.set("ambient_c", 2.0)
				combat.call("pass_hours", 18.0)
				combat.call("use_tool", kira, "eat")
				party.call("select", kira)
				cam_dist = 7.0
				cam_yaw = 0.5
				cam_pitch = -0.3
				var bar3: Node = hud.get("abilities")
				(bar3.get("_scroll") as ScrollContainer).scroll_vertical = 100000
				_shot_at = _t + 1.2
		"stealth":
			# by dusk, Kira sneaking up behind a raider who stands with his back to her; selected: the status window's Sneaking
			# and Stealth row, athletics in Body; the bar scrolled to its uses (Sneak among them)
			if _step == 0 and _t > 0.5:
				_step = 1
				var rr: Array = raid(1, 9.0, 0.6)
				if not rr.is_empty():
					var rd: Node3D = rr[0]
					var rfd: Dictionary = combat.call("fighter", rd)
					(rfd["ai"] as KCombatAI).no_orders()
					(rfd["ai"] as KCombatAI).target = null
					rd.set("yaw", 0.0)
					rd.rotation = Vector3.ZERO
					combat.call("use_tool", kira, "sneak")
					kira.call("go_to", [(rd.call("feet") as Vector3) - Vector3(0.0, 0.0, 1.4)])
				cam_dist = 7.5
				cam_yaw = 2.4
				cam_pitch = -0.32
				party.call("select", kira)
			if _step == 1 and _t > 6.0:
				_step = 2
				var bar3: Node = hud.get("abilities")
				(bar3.get("_scroll") as ScrollContainer).scroll_vertical = 100000
				_shot_at = _t + 0.8
		"wounds":
			# Kira after a fight: a cut arm, a stab, a burn, a broken leg; a day untended (the fever, a wound infected), one
			# dressed; selected, so the status window lists her wounds, the fractured leg and a scar from an old one
			if _step == 0 and _t > 0.5:
				_step = 1
				cam_dist = 7.0
				cam_yaw = 0.6
				cam_pitch = -0.35
				var wf: Dictionary = combat.call("ready_member", kira)
				var wst := wf["stats"] as KCombatStats
				for z: String in KCombatStats.LIMBS:
					for key: String in ["armor_cut", "armor_blunt", "armor_pierce"]:
						wst.limbs[z][key] = 0.0
				wst.apply_limb_damage("left_arm", 16.0, "cut", true)
				wst.apply_limb_damage("chest", 14.0, "pierce", true)
				wst.apply_limb_damage("right_leg", 12.0, "fire", true)
				wst.limbs["left_leg"]["hp"] = 5.0
				wst.apply_limb_damage("left_leg", 30.0, "blunt", true)
				wst.scars.append({"limb": "head", "kind": "cut"})
				combat.call("pass_hours", 14.0)
				KCombatWounds.treat(wst, 1)
				wst.pain = minf(wst.pain, 50.0)
				party.call("select", kira)
				_shot_at = _t + 1.5
		"uses":
			# the test wizard before any fight: its bar shown all the same, scrolled to its uses (tend, splint, repair,
			# throws, gene shots, cyber mods), and the status window's Crafts and Can rows once a tend joins it to the yard
			if _step == 0 and _t > 0.5 and ms.size() >= 3:
				_step = 1
				party.call("select_index", 2)
				cam_dist = 7.0
				cam_yaw = 0.5
				cam_pitch = -0.3
			if _step == 1 and _t > 1.6:
				_step = 2
				var bar2: Node = hud.get("abilities")
				(bar2.get("_scroll") as ScrollContainer).scroll_vertical = 100000
				if OS.get_environment("KRATOR_USES_ENLIST") != "":
					combat.call("ready_member", party.call("leader"))
				_shot_at = _t + maxf(_blast_t, 0.8)
		"reach":
			# the arc caster, the grappling claw and the mine launcher on a raid: Kira's lightning jumps foe to foe, Kiri
			# reels one in and lobs mines where the rest are running. --blast-t: the picture's second
			if _step == 0 and _t > 0.5:
				_step = 1
				for m: Node3D in [kira, kiri]:
					combat.call("enlist", m, "party")
				raid(4, 13.0, 0.6)
				combat.call("arm", kira, "arc_caster")
				combat.call("arm", kiri, "grapple")
				combat.call("arm", kiri, "mine_launcher", "incendiary")
				cam_dist = 12.0
				cam_yaw = 0.7
				cam_pitch = -0.32
				# (the picture is taken as the first bolt after --blast-t crackles, a few frames in)
				var after := _t + _blast_t
				_shot_at = after + 6.0
				combat.connect("fired", func(_s: Node3D, _tg: Node3D, id: String, _h: bool, _d: float):
					if id == "arc_caster" and _t >= after and _shot_at > _t + 0.1:
						(combat.get("fx") as KCombatFx).hold_flashes = true
						_shot_at = _t + 0.15)
		"aim":
			# from her own eyes, a raider come up to her: the look on his head, then a blow at it
			if _step == 0 and _t > 0.5:
				_step = 1
				party.call("select", kira)
				var came: Array = raid(1, 5.2, 0.5)
				if came.is_empty():
					get_tree().quit(1)
					return
				ids["aim_foe"] = came[0]
				_first_person(true)
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			if _step >= 1 and ids.has("aim_foe"):
				var foe := ids["aim_foe"] as Node3D
				var eye: Vector3 = party.call("eye")
				var at: Vector3 = (foe.call("feet") as Vector3) + Vector3(0.0, 1.52, 0.0)
				fp_yaw = atan2(at.x - eye.x, at.z - eye.z)
				fp_pitch = atan2(at.y - eye.y, Vector2(at.x - eye.x, at.z - eye.z).length())
				var gap := ((foe.call("feet") as Vector3) - (kira.call("feet") as Vector3)).length()
				if _step == 1 and _t > 1.2 and gap < 1.75:
					var rc2 := _ray(get_viewport().get_visible_rect().size * 0.5)
					var hit: Dictionary = combat.call("aim", rc2[0], rc2[1])
					if not hit.is_empty() and bool((combat.call("strike", kira, hit["foe"], str(hit["zone"]), false) as Dictionary).get("ok", false)):
						hud.call("say", "A blow at his %s" % str(hit["zone"]).replace("_", " "))
						_step = 2
						_shot_at = _t + 0.34
				if _step == 1 and _t > 30.0:
					print("party_yard: the raider never came within reach")
					get_tree().quit(1)
		"first":
			if _step == 0 and _t > 0.5:
				_step = 1
				party.call("select", kira)
				_first_person(true)
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				fp_yaw = PI
				fp_pitch = -0.25
				_shot_at = _t + 0.8
		"body":
			# from her own eyes, looking down at herself: her arms, what she holds, her feet
			if _step == 0 and _t > 0.5:
				_step = 1
				party.call("select", kira)
				_first_person(true)
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				fp_yaw = PI
				fp_pitch = -0.85
				_shot_at = _t + 1.0
		"guard":
			# from her own eyes with a raider before her: her guard up, his head under the crosshair
			if _step == 0 and _t > 0.5:
				_step = 1
				party.call("select", kira)
				var came2: Array = raid(1, 5.2, 0.5)
				if came2.is_empty():
					get_tree().quit(1)
					return
				ids["aim_foe"] = came2[0]
				_first_person(true)
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			if _step >= 1 and ids.has("aim_foe"):
				var foe2 := ids["aim_foe"] as Node3D
				var eye2: Vector3 = party.call("eye")
				var at2: Vector3 = (foe2.call("feet") as Vector3) + Vector3(0.0, 1.25, 0.0)
				fp_yaw = atan2(at2.x - eye2.x, at2.z - eye2.z)
				fp_pitch = atan2(at2.y - eye2.y, Vector2(at2.x - eye2.x, at2.z - eye2.z).length())
				if _step == 1 and _t > 1.2 and Vector2(at2.x - eye2.x, at2.z - eye2.z).length() < 2.2:
					_step = 2
					_shot_at = _t + 0.5
				if _step == 1 and _t > 30.0:
					get_tree().quit(1)
		_:
			if _step == 0 and _t > 0.5:
				_step = 1
				party.call("select", kira)
				party.call("select", kiri, true)
				party.call("order_move", Vector3(-3.0, 0.0, 4.0))
				_shot_at = _t + 1.6
	if _shot_at > 0.0 and _t >= _shot_at:
		if _shot != "":
			get_viewport().get_texture().get_image().save_png(_shot)
		get_tree().quit(0)

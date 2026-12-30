extends CanvasLayer
## What a fall does to whoever is on foot. The body is the game's own (krator/combat: seven limbs, pain, wounds that heal over game hours); here is only how
## hard a landing is, what it breaks, the dark when one passes out or dies, and H, which splints a break with a medkit or else a length of scrap.
## A landing is the speed one meets the ground with, in m/s: SAFE is a drop of 4 m under Krator's pull, a leg breaks at about 10 m, 30 m kills.

const KItems := preload("res://krator/items/kitems.gd")
const KGamePace := preload("res://krator/game_pace.gd")
const SAFE := 7.7
const OUT := 5.0                            # seconds of dark for the hour one lies there

var foot: CharacterBody3D
var st := KCombatStats.new()
var dead := false
var out := 0.0                              # seconds before one comes to
var drop := 0.0                             # metres, of the last fall that hurt
var _due := 0.0                             # game hours not yet lived through
var _t := 0.0
var _dark := ColorRect.new()
var _say := Label.new()
var _line := Label.new()


func _ready() -> void:
	layer = 19
	KCombatUses.ensure_items()
	_dark.color = Color(0.02, 0.012, 0.01)
	_dark.visible = false
	for c: Control in [_dark, _say, _line]:
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
	_say.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_say.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_say.add_theme_font_size_override("font_size", 26)
	_say.add_theme_color_override("font_color", Color(0.93, 0.88, 0.78))
	_line.position = Vector2(24, 20)
	_line.add_theme_font_size_override("font_size", 15)
	_line.add_theme_color_override("font_color", Color(0.95, 0.72, 0.55))
	_line.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_line.add_theme_constant_override("outline_size", 4)
	_tell()


## the ground met at v m/s, after so many metres. Feet first: one leg takes the most of it, then the trunk, then the head
func land(v: float, metres: float) -> void:
	if v <= SAFE or dead:
		return
	drop = metres
	var legs := ["left_leg", "right_leg"]
	if int(absf(foot.position.x) * 10.0) % 2 == 1:
		legs.reverse()
	for q: Array in [[legs[0], 25.0 * (v - SAFE)], [legs[1], 15.0 * (v - SAFE)], ["chest", 11.5 * (v - 11.0)], ["head", 8.0 * (v - 14.0)]]:
		if q[1] > 0.0:
			st.apply_limb_damage(q[0], q[1], "blunt", false)
	if st.is_incapacitated():
		dead = true
	elif st.knocked_out():
		out = OUT
	_tell()


## up and about: neither dead nor out cold
func up() -> bool:
	return not dead and out <= 0.0


## how fast these legs go, of their best
func pace() -> float:
	var k := 1.0
	for l: String in ["left_leg", "right_leg"]:
		if st.is_limb_crippled(l):
			k *= 0.45
		elif st.wounds.any(func(w: Dictionary) -> bool: return w.limb == l and w.kind == "fracture"):
			k *= 0.75
	return k


func step(dt: float) -> void:
	if dead:
		return
	if out > 0.0:
		out -= dt
		if out <= 0.0:
			KCombatWounds.advance(st, 1.0)
			if foot.h._darling != null:
				foot.h._darling.people.hour = fposmod(foot.h._darling.people.hour + 1.0, 24.0)
			_tell()
		return
	if st.wounds.is_empty() and st.pain <= 0.0:
		return
	_due += dt * KGamePace.game_min_per_s() / 60.0
	_t -= dt
	if _t <= 0.0:
		_t = 1.0
		KCombatWounds.advance(st, _due)
		_due = 0.0
		_tell()


## the bone that wants setting, or ""
func broken() -> String:
	for w: Dictionary in st.wounds:
		if w.kind == "fracture" and not w.treated:
			return w.limb
	return ""


## what there is to splint with, a medkit first
static func splint(inv: RefCounted) -> String:
	for id: String in ["medkit", "scrapgoods"]:
		if inv.count(id) > 0:
			return id
	return ""


## set the bone: why not, or "" when it is done
func mend(inv: RefCounted) -> String:
	var l := broken()
	if l == "":
		return "Nothing is broken."
	var id := splint(inv)
	if id == "":
		return "It wants a splint: a medkit, or any piece of scrap metal."
	inv.remove(id, 1)
	KCombatWounds.set_fracture(st, l)
	st.limbs[l].crippled = false
	st.limbs[l].hp = maxf(st.limbs[l].hp, st.limbs[l].max_hp * (0.5 if id == "medkit" else 0.3))
	_tell()
	return ""


func _tell() -> void:
	_dark.visible = not up()
	_say.visible = not up()
	if dead:
		_say.text = "You fell %d m.\n\nE   go back to where you last saved" % roundi(drop)
	elif out > 0.0:
		_say.text = "You fell %d m, and lie there for an hour." % roundi(drop)
	var l := PackedStringArray()
	for w: Dictionary in st.wounds:
		l.append(KCombatWounds.describe(st, w).label)
	if broken() != "":
		l.append("H   splint the break")
	_line.text = "\n".join(l)
	_line.visible = up()


func to_dict() -> Dictionary:
	return {"limbs": st.limbs.duplicate(true), "wounds": st.wounds.duplicate(true), "scars": st.scars.duplicate(true), "pain": st.pain, "blood": st.blood_pool}


## {} is a whole body
func from_dict(d: Dictionary) -> void:
	st = KCombatStats.new()
	dead = false
	out = 0.0
	_due = 0.0
	if not d.is_empty():
		for l: String in d.limbs:
			st.limbs[l].merge(d.limbs[l], true)
		st.wounds = d.wounds.duplicate(true)
		st.scars = d.scars.duplicate(true)
		st.pain = d.pain
		st.blood_pool = d.blood
	_tell()

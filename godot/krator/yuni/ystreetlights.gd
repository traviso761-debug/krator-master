extends Node
## THE YUNI STREETLIGHTS (2026-12-23; openworld/PLAN-YUNI-CITY.md section 6): every OmniLight3D in the group
## `yuni_streetlamp` (krator/yuni/yuni_props.gd puts the street lamps of `st_streetlight__v*` there) is switched by the
## hour and by the Vault's load. The city's electric light comes from the Vault's turbines up the shaft: at dusk the
## lamps come on district by district, at dawn they go off, and when the Vault's load runs high the whole grid browns out
## (a dip shared by every lamp) and the oldest lamps flicker (each lamp's own phase from a hash of its position, so the
## same lamp flickers on every load).
##   var sl := preload("res://krator/yuni/ystreetlights.gd").new(); add_child(sl)
##   sl.set_hour(19.5); sl.set_vault_load(0.85)
## Plain rules in `level(hour, load, t, h)` so a test reads them without a scene.

const GROUP := "yuni_streetlamp"
const ON_AT := 18.6        # dusk
const OFF_AT := 6.2        # dawn
const RAMP := 0.4          # hours to come up / go down
const BROWNOUT := 0.75     # Vault load above which the grid dips

var hour := 12.0
var vault_load := 0.4
var t := 0.0
var base_energy := {}      # light instance id -> its manifest energy


func set_hour(h: float) -> void:
	hour = fposmod(h, 24.0)


func set_vault_load(l: float) -> void:
	vault_load = clampf(l, 0.0, 1.0)


## the lamp's level 0..1 at this hour and load; `seed_h` is the lamp's own hash (0..1) for its flicker
static func level(h: float, l: float, time_s: float, seed_h: float) -> float:
	var on := 0.0
	if h >= ON_AT or h < OFF_AT:
		on = 1.0
		if h >= ON_AT and h < ON_AT + RAMP:
			on = clampf((h - ON_AT) / RAMP + seed_h * 0.3, 0.0, 1.0)
		elif h < OFF_AT and h >= OFF_AT - RAMP:
			on = clampf((OFF_AT - h) / RAMP + seed_h * 0.3, 0.0, 1.0)
	if on <= 0.0:
		return 0.0
	var dip := 1.0
	if l > BROWNOUT:
		var k := (l - BROWNOUT) / (1.0 - BROWNOUT)
		dip = 1.0 - 0.45 * k + 0.08 * k * sin(time_s * 1.7)
		# the old lamps (a third of them) flicker under load
		if seed_h < 0.33:
			var f := sin(time_s * (13.0 + seed_h * 17.0)) * sin(time_s * (5.0 + seed_h * 3.0))
			if f > 0.6 - 0.5 * k:
				dip *= 0.15
	return on * clampf(dip, 0.0, 1.0)


static func lamp_hash(p: Vector3) -> float:
	var h := hash(Vector3i(roundi(p.x * 10.0), roundi(p.y * 10.0), roundi(p.z * 10.0)))
	return float(h & 0xffff) / 65535.0


func _process(dt: float) -> void:
	t += dt
	apply()


func apply() -> int:
	var n := 0
	for node in get_tree().get_nodes_in_group(GROUP):
		var o := node as OmniLight3D
		if o == null:
			continue
		var id := o.get_instance_id()
		if not base_energy.has(id):
			base_energy[id] = o.light_energy
		var lv := level(hour, vault_load, t, lamp_hash(o.global_position if o.is_inside_tree() else o.position))
		o.light_energy = float(base_energy[id]) * lv
		o.visible = lv > 0.01
		n += 1
	return n

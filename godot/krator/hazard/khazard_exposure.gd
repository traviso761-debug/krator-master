class_name KHazardExposure
extends RefCounted
## One walker among a place's hazards (core/hazard/GODOT.md, "Status: the walker's component"; KHAZ.exposure): each step
## it keeps the seconds inside each soaking record, sums every hazard's doses at the walker's breathing height, and feeds
## them to its KCombatStatus meters (KCombatStatus.dose: burn, freeze, poison, rad ...). Harm with no meter goes to the
## body: `damage` as hp, `bleed` as a bleed. Time fields set the status's field clock.
##
##   var ex := KHazardExposure.new()
##   ex.step(hazard_set, feet, dt, stats)        -> {effect: dose a second} it took this step

const BREATH := 1.6                    # where a walker breathes over its feet (a pooled gas's ramp)

var t_in: Dictionary = {}              # record id -> seconds inside (a soak's strength)
var last: Dictionary = {}              # the doses of the last step
var last_ids: Array = []              # the records that reached it last step (what it felt it has learned of)
var last_ambient: Array = []           # the ambient hits of the last step (KHazard.ambient)
var guard: Dictionary = {}             # {ambient kind: 0..1} what its gear keeps out (a mask: dust .7; furs: cold .6)

## the ambient rows' effects as the body feels them: the air's heat is heat exhaustion, not flames; its cold is a chill,
## not a frost that paralyses; its dust or thin air leaves one short of breath, not drowning in gas (KCombatStatus
## overheated, chilled, breathless: slower meters than a hazard's own)
const AMBIENT_AS := {"burn": "heatstroke", "freeze": "chill", "suffocate": "choke"}


func step(hz: KHazardSet, feet: Vector3, dt: float, st: KCombatStats) -> Dictionary:
	var out := {}
	if hz == null:
		return out
	var p := feet + Vector3(0.0, BREATH * 0.5, 0.0)
	var seen := {}
	last_ids = []
	var recs := hz.near(p)
	for rec_v: Variant in recs:
		var rec: Dictionary = rec_v
		var h := KHazard.of(rec)
		var id := String(rec["id"])
		if h.has("soak") and KHazard.inside(rec, p) >= 0.0:
			t_in[id] = float(t_in.get(id, 0.0)) + dt
			seen[id] = true
		var D := KHazard.doses(rec, p, hz.t, float(t_in.get(id, 0.0)))
		# (an inrush drowns by the water over the feet: the page's dose at the feet, scaled by how deep it stands)
		if String(KHazard._d(h.get("stateFn"), "")) == "KHAZ.inrush":
			var share := KHazardTunnels.flood_share(rec, hz.t, feet.y)
			for e: Variant in D:
				D[e] = float(D[e]) * share
		for e: Variant in D:
			out[e] = float(out.get(e, 0.0)) + float(D[e])
			if float(D[e]) > 0.0 and not last_ids.has(id):
				last_ids.append(id)
	# a soak is forgotten outside, over its `out` seconds
	for id: Variant in t_in.keys():
		if seen.has(id):
			continue
		var rec: Dictionary = hz.by_id.get(id, {})
		var s: Dictionary = KHazard.of(rec).get("soak", {}) if not rec.is_empty() else {}
		t_in[id] = maxf(0.0, float(t_in[id]) - dt * float(s["full"]) / float(s["out"])) if not s.is_empty() else 0.0
		if float(t_in[id]) <= 0.0:
			t_in.erase(id)
	last_ambient = hz.ambient(feet + Vector3(0.0, BREATH, 0.0), guard)
	for a_v: Variant in last_ambient:
		var a: Dictionary = a_v
		var e := String(AMBIENT_AS.get(a["effect"], a["effect"]))
		out[e] = float(out.get(e, 0.0)) + float(a["dose"])
	if st != null:
		st.status.sight_m = float(hz.sight(feet + Vector3(0.0, BREATH, 0.0))["range"]) if not hz.fields.is_empty() else INF
		st.status.field_time = hz.time_scale(p)
		for e: Variant in out:
			apply(st, String(e), float(out[e]), dt)
	last = out
	return out


## an effect at `units` a second for dt on a body (the meter's, or the body's own for damage and bleed)
static func apply(st: KCombatStats, effect: String, units: float, dt: float) -> void:
	if units <= 0.0:
		return
	match effect:
		"damage":
			st.apply_limb_damage("chest", units * dt, "blunt", false)
		"bleed":
			var limb := "left_leg" if int(Time.get_ticks_msec() / 500) % 2 == 0 else "right_leg"
			st.limbs[limb]["bleed_rate"] = float(st.limbs[limb].get("bleed_rate", 0.0)) + units * dt * 0.5
		_:
			st.status.dose(effect, units, dt)


## a blast's doses (KHazard.blast: one-off amounts, not rates) on a body: each as if a second of it
static func apply_blast(st: KCombatStats, doses: Dictionary) -> void:
	for e: Variant in doses:
		apply(st, String(e), float(doses[e]), 1.0)

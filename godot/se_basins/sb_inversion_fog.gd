extends RefCounted
## THE MAARS' RADIATION FOG THROUGH THE DAY (openworld/se-basins/PLAN.md issue 16; the owner, 2026-12-23: "make the cloud vary
## with time of day according to realistic physics"). The Siphon Pits builder's inversion deck (tb_terrain.gd
## SiphonInversionFogDeck) is a cold-air pool's fog. A bulk energy budget of the pool's air, per square metre of floor:
##   dD/dt = LW (1 - 0.75 cover) (1 - min(S'/LW_DAY, 1)) - SENS S',   S' = S (1 - FOG_ALB fog),   D clamped to [0, D_MAX]
## D is the pool's heat deficit (J/m2). LW is the net long-wave loss that goes into the air (the rest cools the ground), cut by
## cloud cover; S the sun on the floor from the sky model's own sun altitude (krator/sky_model.gd sky_state: Krator's sun, its
## season and the giant's eclipses), SENS the part of it that comes back as sensible heat, the fog's own albedo holding the
## sun off while it lasts. Fog forms once the pool has cooled to the dew point (D_DEW) and is whole by D_DEW + D_FULL; the
## pool deepens with D. So the fog forms some hours after sunset (drainage and long-wave cooling), fills the maar by midnight,
## is thickest at dawn, burns off from the morning sun (09-10 h on a clear day near the equinox), the afternoon is clear,
## and an overcast night makes little. With the numbers below: a 100 m pool 6 K colder is rho cp dT h / 2 ~ 0.36 MJ/m2.
## The state at an hour is integrated over the 48 hours before it from a clear pool (every clear afternoon empties it), so it
## depends on the hour alone: a shot or a jump of the clock reads the same fog as a clock that ran.

const LW := 22.0                 # W/m2 into the pool's air, clear sky
const LW_DAY := 150.0            # W/m2 of sun on the floor that pays the ground's long-wave loss itself: by day the ground,
                                 # warmed by the sun, radiates from that warmth and no longer draws the pool's air down (the
                                 # pool's long-wave cooling eased off as the floor's sun grows to this; 2026-12-24, issue 16:
                                 # without it the full night loss ran all day, and a 33-degree winter sun never cleared the fog)
const S0 := 1000.0               # W/m2: the sun at the zenith through a clear air (x 0.8 for the path, x sin(alt)^1.15)
const SENS := 0.30               # the part of the floor's sun that warms the pool's air
const FOG_ALB := 0.55            # the fog's albedo against the sun
const D_DEW := 0.16e6            # J/m2: cooling to the dew point (the Siphon Pits are moist: vents, springs)
const D_FULL := 0.30e6           # J/m2 more to a whole fog
const D_MAX := 0.62e6            # J/m2: the pool full to its brim (more drains over the rim)
const STEP_H := 0.25
const SPAN_H := 48.0

var _alt := {}                   # step index -> [sun's sin(alt), eclipse], cached (the sky model's state is not cheap)


## {fog 0..1, pool 0..1 (the pool's depth to its brim), D}: model and site are krator/sky.gd's model and model.site_at(...)
func state(model: Object, site: Dictionary, hour: float, day: float, cover: float) -> Dictionary:
	var t_end := day * 24.0 + hour
	var i_end := int(floor(t_end / STEP_H))
	var D := 0.0
	var fog := 0.0
	var lw := LW * (1.0 - 0.75 * clampf(cover, 0.0, 1.0))
	for i in range(i_end - int(SPAN_H / STEP_H), i_end + 1):
		var dt_h := STEP_H if i < i_end else t_end - float(i_end) * STEP_H
		if dt_h <= 0.0:
			break
		var se := _sun(model, site, i)
		var s := S0 * 0.8 * pow(maxf(se[0], 0.0), 1.15) * (1.0 - float(se[1]))
		var sg := s * (1.0 - FOG_ALB * fog)
		var h := SENS * sg
		D = clampf(D + (lw * (1.0 - minf(sg / LW_DAY, 1.0)) - h) * dt_h * 3600.0, 0.0, D_MAX)
		fog = clampf((D - D_DEW) / D_FULL, 0.0, 1.0)
		fog = fog * fog * (3.0 - 2.0 * fog)
	if _alt.size() > 4096:
		_alt.clear()
	return {"fog": fog, "pool": pow(D / D_MAX, 0.7), "D": D}


func _sun(model: Object, site: Dictionary, i: int) -> Array:
	if _alt.has(i):
		return _alt[i]
	var t := float(i) * STEP_H
	var st: Dictionary = model.call("sky_state", site, fposmod(t, 24.0), floor(t / 24.0))
	var v := [sin(deg_to_rad(float(st["sunAlt"]))), clampf(float(st.get("eclipse", 0.0)), 0.0, 1.0)]
	_alt[i] = v
	return v

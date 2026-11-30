extends RefCounted
## Esper's air and how hot a place feels (settlements/esper/PLAN.md section 6, "Heat"). Plain arithmetic, no nodes.
##
## THE AIR: the region's own temperature where the town stands, so the town and the region host agree:
##   base      res://data/catch-bowl/temp.png at Esper's px (catch_bowl_network.gd temp_at_px's base: r * 255 - 90 degC)
##   day       the region's swing, -cos((hour - 3) / 24 * TAU) * 6.5 (the same expression)
##   weather   the region's shifts (deadheat +14, dust +4, gale -14, whiteout -18)
##   season    ESPER'S OWN TERM, which the region host does not have yet: SEASON_AMP * cos(TAU * (yd - SEASON_PEAK) / 365),
##             yd the Bowl tune's year day ((clock day + yearDay0 259) mod 365, core/region/data/shumar-tune.js clockDay),
##             peaking at the middle of the tune's `deadheat` window (year days 20-70). Without it Esper's 20 degC mean and
##             the 6.5 degC swing never make anyone hot or cold.
## THE FELT TEMPERATURE at a spot, by its exposure:
##   sun       the air plus the sun's load (up to +9 degC at noon on a clear day)
##   shade     the air plus a little (+1.5 at noon): the loggias, the palms, a gate passage
##   water     the tanks, the well, the bath: 6 degC under the shade, and never over the ground's year-round warmth + 6
##   indoors   thick mudbrick, night-flushed: the day's mean less 3 degC plus a quarter of the swing
##   home      indoors, with the household's brazier lit when indoors would be under the comfort band (never under 21)
##   hearth    the tavern's and the serai's fires: indoors, never under 21 degC
## THE BODY: heat in -1 (cold) .. +1 (hot), moving toward where the felt temperature sits against the comfort band
## (COMFORT_LO..COMFORT_HI), at RATE an hour per 10 degC outside it; inside the band it relaxes to 0.

const SEASON_AMP := 9.0
const SEASON_PEAK := 45.0          # the tune's deadheat window [20, 70]: its middle
const YEAR_DAY0 := 259
const DIURNAL := 6.5
const COMFORT_LO := 14.0           # the Bowl's people: used to the heat, wrapped against the night
const COMFORT_HI := 31.0
const RATE := 0.9                  # heat units an hour per 10 degC outside the band
const RELAX := 0.8                 # back toward 0 an hour inside the band
const WEATHER_SHIFT := {"deadheat": 14.0, "dust": 4.0, "gale": -14.0, "whiteout": -18.0}

var base_c := 20.0
var weather := "clear"
var loaded := false


func load_region(px: float, py: float) -> bool:
	var meta_txt := FileAccess.get_file_as_string("res://data/catch-bowl/meta.json")
	var meta: Variant = JSON.parse_string(meta_txt) if meta_txt != "" else null
	var img := Image.new()
	if not (meta is Dictionary) or img.load("res://data/catch-bowl/temp.png") != OK:
		return false
	var bx: Array = (meta as Dictionary).get("box_px", [0, 0, 0, 0])
	var ix := clampi(int(round(px - float(bx[0]))), 0, img.get_width() - 1)
	var iz := clampi(int(round(py - float(bx[1]))), 0, img.get_height() - 1)
	base_c = img.get_pixel(ix, iz).r * 255.0 - 90.0
	loaded = true
	return true


func year_day(day: float) -> float:
	return fposmod(floor(day) + YEAR_DAY0, 365.0)


func day_mean_c(day: float) -> float:
	return base_c + SEASON_AMP * cos(TAU * (year_day(day) - SEASON_PEAK) / 365.0) + float(WEATHER_SHIFT.get(weather, 0.0))


func air_c(day: float, hour: float) -> float:
	return day_mean_c(day) - cos((hour - 3.0) / 24.0 * TAU) * DIURNAL


## the sun's weight at an hour (0 at night, 1 at noon): a plain day arc from 06 to 18
func sun_k(hour: float) -> float:
	return maxf(0.0, sin(PI * (hour - 6.0) / 12.0))


func felt_c(day: float, hour: float, exposure: String) -> float:
	var a := air_c(day, hour)
	var s := sun_k(hour) * (0.6 if weather == "dust" else 1.0)
	match exposure:
		"sun":
			return a + 9.0 * s
		"shade":
			return a + 1.5 * s
		"water":
			# the tanks, the well, the bath's cistern: water near the ground's own year-round warmth, the air over it cooled by it
			return minf(a + 1.5 * s - 6.0, base_c + 6.0)
		"home":
			# indoors, and the household lights its brazier when indoors would be under the band
			var ih := _indoors(day, a)
			return maxf(21.0, ih) if ih < COMFORT_LO else ih
		"indoors":
			return _indoors(day, a)
		"hearth":
			return maxf(21.0, _indoors(day, a))
	return a


## thick mudbrick, night-flushed and shaded: the day's mean less 3 degC with a quarter of the swing (the Bowl's houses are
## built for exactly this: at a dead-heat 15:00 a room is about 31 degC against 37 outside)
func _indoors(day: float, a: float) -> float:
	var m := day_mean_c(day)
	return m - 3.0 + 0.25 * (a - m)


## one body's heat after `minutes` at felt temperature `felt`
func step_heat(h: float, felt: float, minutes: float) -> float:
	var hrs := minutes / 60.0
	if felt > COMFORT_HI:
		return minf(1.0, h + RATE * (felt - COMFORT_HI) / 10.0 * hrs)
	if felt < COMFORT_LO:
		return maxf(-1.0, h - RATE * (COMFORT_LO - felt) / 10.0 * hrs)
	return move_toward(h, 0.0, RELAX * hrs)


static func label(h: float) -> String:
	if h >= 0.85:
		return "Heat-struck"
	if h >= 0.6:
		return "Too hot"
	if h >= 0.3:
		return "Warm"
	if h > -0.3:
		return "Comfortable"
	if h > -0.6:
		return "Cool"
	if h > -0.85:
		return "Too cold"
	return "Chilled through"

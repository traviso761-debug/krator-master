extends SceneTree
func _init() -> void:
	var M = load("res://krator/sky_model.gd").new()
	var st: Dictionary = M.site_at(1228.88, 1621.23)
	for d in [0, 6, 7, 14, 20, 21, 28, 32, 34, 35, 36, 37, 38, 39, 40, 41, 42, 49, 56, 63, 70, 77, 84, 90]:
		var best := -99.0
		var bh := 0.0
		var ecl0 := -1.0
		var ecl1 := -1.0
		var rise := -1.0
		var sett := -1.0
		var last := -99.0
		var deep := 0.0
		for i in 24 * 30 + 1:
			var h := i / 30.0
			var s: Dictionary = M.sky_state(st, h, float(d))
			var alt: float = s["sunAlt"] if s.has("sunAlt") else (s["sun"]["alt"] if s.has("sun") and s["sun"] is Dictionary else 0.0)
			if alt > best:
				best = alt; bh = h
			if last <= 0.0 and alt > 0.0 and last > -90.0:
				rise = h
			if last > 0.0 and alt <= 0.0:
				sett = h
			last = alt
			var e: float = M.sun_hidden(d + h / 24.0, st)
			if alt > 0.0:
				deep = maxf(deep, e)
			if e > 0.5 and alt > 0.0:
				if ecl0 < 0.0:
					ecl0 = h
				ecl1 = h
		print("ALM day %3d  %s  noon %.1f  rise %.2f set %.2f  dark %.2f..%.2f deepest %.2f" % [d, str(M.sky_date(float(d), 12.0)).left(160), best, rise, sett, ecl0, ecl1, deep])
	quit()

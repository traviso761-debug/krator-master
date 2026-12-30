extends SceneTree
## THE COUNTRY ROUND THE HOUSE, IN RINGS AND RAYS (2026-12-29): the heights that the walls of the Room of Maps are drawn from (tools/make_round.py). They are the drawn
## ground's own (cd_ground.gd: the town's cells, and beyond them the scale model's heights); only along the square where the two meet are they taken a little softer, since a
## contour line shows every crease.
##   godot --headless --path godot -s res://citadel/tools/dump_round.gd -- <out.raw>
const Ground := preload("res://citadel/cd_ground.gd")
const MID := Vector2(15.25, 177.75)      # the middle of the room, in the world
const RAYS := 4096

static func _h(x: float, z: float) -> float:
	return Ground.town(x, z) if maxf(absf(x), absf(z + 404.0)) < 1340.0 else Ground.far(x, z)      # (which goes over from the one to the other by itself)


func _init() -> void:
	var rings := PackedFloat32Array()
	var r := 110.0
	while r < 21000.0:
		rings.append(r)
		r += maxf(5.0, r * 0.0056)
	var out := PackedFloat32Array()
	out.resize(RAYS * rings.size())
	var t0 := Time.get_ticks_msec()
	var n := 0
	for a in RAYS:
		var w := TAU * a / RAYS      # (from the north to the east)
		for q in rings:
			var x := MID.x + sin(w) * q
			var z := MID.y - cos(w) * q
			var m := maxf(absf(x), absf(z + 404.0))
			var soft := smoothstep(1050.0, 1400.0, m) * (1.0 - smoothstep(1650.0, 2300.0, m))
			var h := _h(x, z)
			if soft > 0.02 and h > Ground.LAKE + 0.5:
				var s := h
				for i in 12:
					var t := TAU * i / 12.0 + 0.3
					var d := soft * (95.0 if i % 2 == 0 else 190.0)
					s += maxf(_h(x + cos(t) * d, z + sin(t) * d), Ground.LAKE)
				h = s / 13.0
			out[n] = h
			n += 1
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	f.store_32(RAYS)
	f.store_32(rings.size())
	f.store_buffer(rings.to_byte_array())
	f.store_buffer(out.to_byte_array())
	f.close()
	print("round: %d rays, %d rings, %d ms" % [RAYS, rings.size(), Time.get_ticks_msec() - t0])
	quit()

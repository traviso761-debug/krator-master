extends SceneTree
## The ground from above, as a map: res://longsong/ls_land.gd at four scales, lit from the north-west, the water and the house's outline on it.
##   python3 tools/harness.py lock --desc "longsong: map" --lane auto --stall 5 -- godot --headless --path godot --script res://longsong/tools/land_look.gd -- --out=<file.png>
const Land := preload("res://longsong/ls_land.gd")
const Plan := preload("res://longsong/ls_plan.gd")


func _init() -> void:
	var out := "user://land.png"
	var sizes := [280.0, 600.0, 1400.0, 5000.0]
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--half="):
			sizes = []
			for s: String in a.trim_prefix("--half=").split(","):
				sizes.append(float(s))
	if not Land.load_data():
		quit(1)
		return
	var n := 560
	var sheet := Image.create_empty(n * mini(2, sizes.size()), n * ceili(sizes.size() / 2.0), false, Image.FORMAT_RGB8)
	var t0 := Time.get_ticks_msec()
	for k in sizes.size():
		var half: float = sizes[k]
		var c := 2.0 * half / n
		var h := PackedFloat32Array()
		h.resize(n * n)
		var lo := 1e9
		var hi := -1e9
		for j in n:
			for i in n:
				var y: float = Land.ground(-half + c * (i + 0.5), -half + c * (j + 0.5))
				h[j * n + i] = y
				lo = minf(lo, y)
				hi = maxf(hi, y)
		var zf := 3.0 if half < 1000.0 else 4.0
		for j in n:
			for i in n:
				var q := j * n + i
				var gx := (h[q + (1 if i < n - 1 else 0)] - h[q - (1 if i > 0 else 0)]) * zf / (2.0 * c)
				var gz := (h[mini(j + 1, n - 1) * n + i] - h[maxi(j - 1, 0) * n + i]) * zf / (2.0 * c)
				var nn := Vector3(-gx, 1.0, -gz).normalized()
				var l := clampf(nn.dot(Vector3(-0.54, 0.64, -0.54)), 0.0, 1.0)
				var u := clampf((h[q] + 14.0) / 60.0, 0.0, 1.0)
				var col := Color(0.34, 0.46, 0.28).lerp(Color(0.74, 0.70, 0.66), u) * (0.35 + 0.95 * l)
				var x := -half + c * (i + 0.5)
				var z := -half + c * (j + 0.5)
				var m: Vector2 = Land.mere(x, z)
				if absf(m.x) < m.y and h[q] < Land.MERE:
					col = Color(0.22, 0.45, 0.72)
				sheet.set_pixel((k % 2) * n + i, (k / 2) * n + j, col)
		for r: Dictionary in Plan.rooms():      # the house's outline
			var o: Vector3 = Plan.ORIGINS[r["zone"]]
			var p: PackedVector2Array = r["poly"]
			for e in p.size():
				var a := p[e] + Vector2(o.x, o.z)
				var b := p[(e + 1) % p.size()] + Vector2(o.x, o.z)
				var m := ceili(a.distance_to(b) / c) + 1
				for g in m:
					var w := a.lerp(b, float(g) / m)
					var i := int((w.x + half) / c)
					var j := int((w.y + half) / c)
					if i >= 0 and j >= 0 and i < n and j < n:
						sheet.set_pixel((k % 2) * n + i, (k / 2) * n + j, Color(0.9, 0.25, 0.2))
		print("LAND half %.0f: %.1f to %.1f" % [half, lo, hi])
	sheet.save_png(out)
	print("LAND %d ms; %s" % [Time.get_ticks_msec() - t0, out])
	for z in [-260, -225, -205, -190, -120, -40, -10, 6, 20, 45, 80, 120, 160, 200, 260, 340, 420, 500, 580]:
		var s := "%5d " % z
		for x in [-420, -300, -220, -160, -130, -110, -97, 0, 97, 110, 130, 160, 220, 300, 420]:
			s += "%6.1f" % Land.ground(x, z)
		print(s)
	quit()

extends SceneTree
## The 2026-12-20 add-on ports, headless (ADDON-EVAL-SHADERS-2026-12-20.md):
##   <godot> --headless --path godot --script res://tests/water_fx_ports_test.gd
## KCombatFx.muzzle (Binbun's CC0 flashes, vendored): each family loads and points down the shot, the light cap holds, the
## switch turns it off, the flash frees itself. KSeaFFT and KFallDress (the licensed packs): never present headless (the
## trochoid sea keeps its twin's heights); KFallDress.fit on the core-pass golden fall; and, when the licensed submodule
## is here, the FFT's floating-origin patch: the readback sampler gives the same water at a world point whatever the
## origin. PASS, FAIL or SKIP per check; any FAIL exits 1.
var fails := 0
var passes := 0
var fx: KCombatFx


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func skip(name: String, why: String) -> void:
	print("SKIP  ", name, "  (", why, ")")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	# ---- muzzle flashes
	fx = KCombatFx.new()
	root.add_child(fx)
	for fam: String in KCombatFx.MUZZLE:
		var d := Vector3(1, 0.1, -0.5).normalized()
		var n := fx.muzzle(Vector3(1, 1.4, 2), d, fam)
		ok("muzzle %s: a flash is made" % fam, n != null)
		if n != null:
			var s := float(KCombatFx.MUZZLE[fam][1])
			ok("muzzle %s: its +X runs down the shot, at its scale" % fam, n.global_basis.x.normalized().dot(d) > 0.999 and absf(n.global_basis.x.length() - s) < 1e-3,
				"%s len %.3f" % [n.global_basis.x.normalized(), n.global_basis.x.length()])
			ok("muzzle %s: a right-handed frame" % fam, n.global_basis.determinant() > 0.0)
			ok("muzzle %s: one-shot (the pack's controller would loop it)" % fam, bool(n.get("one_shot")))
	ok("muzzle family: the pistol's", KCombatFx.muzzle_family("pistol") == "pistol")
	ok("muzzle family: an unknown weapon fires a rifle's", KCombatFx.muzzle_family("musket_x") == "rifle")
	ok("muzzle family: a swivel cannon's", KCombatFx.muzzle_family("swivel_cannon") == "cannon")
	# the cap: of the five above, only MUZZLE_LIGHTS are lit
	var lit := 0
	for f: Dictionary in fx._flashes:
		if String(f["kind"]) == "muzzle" and bool(f["lit"]):
			lit += 1
	ok("muzzle lights capped at %d" % KCombatFx.MUZZLE_LIGHTS, lit == KCombatFx.MUZZLE_LIGHTS, str(lit))
	ok("the heavy guns carry a flare", fx._flashes.any(func(f: Dictionary) -> bool: return f["kind"] == "muzzle" and f["flare"] != null))
	ok("muzzle: a zero direction makes nothing", fx.muzzle(Vector3.ZERO, Vector3.ZERO) == null)
	KFxSwitch.set_on("muzzle", false)
	ok("muzzle: the switch off makes nothing", fx.muzzle(Vector3.ZERO, Vector3.FORWARD) == null)
	KFxSwitch.set_on("muzzle", true)
	for i in 30:
		fx.step(0.02)
	ok("muzzle flashes free themselves (0.35 s)", not fx._flashes.any(func(f: Dictionary) -> bool: return f["kind"] == "muzzle"))
	await process_frame
	ok("no flash or flare node is left", fx.get_child_count() == 0, str(fx.get_child_count()))

	# ---- the licensed water add-ons: never present headless
	ok("KSeaFFT is not present headless", not KSeaFFT.present())
	ok("KFallDress is not present headless", not KFallDress.present())
	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/water/core_pass_golden.json"))
	var ids: Dictionary = g["ids"]
	var w := KratorWater.build(g["section"], null, null, 2.0, {"sea_fft": {}, "fall_dress": {"min_drop": 0.0}})
	var rep: Dictionary = w.get_meta("report")
	ok("build with sea_fft and fall_dress headless: nothing replaced", rep.get("sea_fft") == false and int(rep.get("fall_dress", -1)) == 0, str(rep.get("sea_fft")) + " " + str(rep.get("fall_dress")))
	_shore_checks()
	var k: KWater = (w.get_meta("surfaces") as Dictionary).get(str(ids["fall"]))
	if k == null:
		for id in w.get_meta("surfaces"):
			if (w.get_meta("surfaces")[id] as KWater).kind == "fall":
				k = w.get_meta("surfaces")[id]
	ok("the golden section has a fall", k != null)
	if k != null:
		var f := KFallDress.fit(k)
		var lip: Vector3 = f["lip"]
		var b: Basis = f["basis"]
		var a0 := k.curtain_at(0.5, 0.0)
		var a1 := k.curtain_at(0.5, 1.0)
		ok("fit: the lip is the curtain's top", lip.distance_to(Vector3(a0[0], a0[1], a0[2])) < 1e-4)
		ok("fit: height is lip over the plunge (> 0)", float(f["height"]) > 0.9 and absf(float(f["height"]) - maxf(1.0, lip.y - float(k.plunge()[1]))) < 1e-4, str(f["height"]))
		ok("fit: +z runs from the lip to the foot", b.z.dot(Vector3(a1[0] - a0[0], 0.0, a1[2] - a0[2]).normalized()) > 0.95, str(b.z))
		ok("fit: an orthonormal right-handed frame", absf(b.determinant() - 1.0) < 1e-4)
		ok("fit: the width is the lip's", absf(float(f["width"]) - maxf(0.6, k.lip_w)) < 1e-6)
	# a fall past the pack's limits (Theodiga's cascade, 271 m, landing 79 m out): dressed at its foot, not under its lip
	var dam: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/theodiga/dam/world.json"))
	ok("Theodiga's dam export is here", dam is Dictionary)
	if dam is Dictionary:
		var tw := KratorWater.build((dam as Dictionary)["water"], null, null, 2.0, {})
		var tk: KWater = null
		for id in tw.get_meta("surfaces"):
			if (tw.get_meta("surfaces")[id] as KWater).kind == "fall":
				tk = tw.get_meta("surfaces")[id]
		var tf := KFallDress.fit(tk)
		var tl: Vector3 = tf["lip"]
		var tb: Basis = tf["basis"]
		var fp := tk.curtain_at(0.5, 1.0)
		var foot2 := Vector2(fp[0], fp[2])
		var land := Vector2(tl.x, tl.z) + Vector2(tb.z.x, tb.z.z) * float(tf["reach"]) * float(tf["scale"])
		ok("tall fit: within the pack's height and reach", bool(tf["tall"]) and float(tf["height"]) <= KFallDress.MAX_HEIGHT + 0.01 and float(tf["height"]) > 20.0
			and float(tf["reach"]) <= KFallDress.MAX_REACH, "height %.1f, reach %.1f, scale %.2f" % [float(tf["height"]), float(tf["reach"]), float(tf["scale"])])
		ok("tall fit: scaled up to the fall, a low one left as it is", float(tf["scale"]) > 3.0 and float(tf["scale"]) <= KFallDress.MAX_SCALE and (k == null or float(KFallDress.fit(k)["scale"]) == 1.0))
		ok("tall fit: the dressing lands where the water does", land.distance_to(foot2) < 0.5, "%.2f m" % land.distance_to(foot2))
		var t0 := tk.curtain_at(0.5, 0.0)
		var old := Vector2(t0[0], t0[2]) + Vector2(tb.z.x, tb.z.z) * KFallDress.MAX_REACH
		ok("  negative: hung from the lip it lands far short", old.distance_to(foot2) > 40.0, "%.1f m" % old.distance_to(foot2))
		tw.free()
	w.free()

	# ---- the FFT's floating-origin patch (the licensed copy)
	var fft_path := KSeaFFT.SCRIPT
	if not ResourceLoader.exists(fft_path):
		skip("FFT origin patch", "the licensed submodule is not checked out")
	else:
		var sea = (load(fft_path) as GDScript).new()
		var n := 8
		var tiles := PackedFloat32Array([1031.0, 263.0, 67.0, 17.0])
		var rb: Array[PackedFloat32Array] = []
		for layer in 4:
			var data := PackedFloat32Array()
			data.resize(n * n * 4)
			for y in n:
				for x in n:
					var i := (y * n + x) * 4
					data[i] = sin(x * 0.9 + layer) * 0.3
					data[i + 1] = cos(y * 0.7 + x * 0.4 + layer * 2.0)
					data[i + 2] = sin(y * 1.3 - layer) * 0.2
			rb.append(data)
		sea.set("_readback", rb)
		sea.set("_readback_size", n)
		sea.set("_readback_tiles", tiles)
		# a rebase: the origin (whole metres, as world_stream rounds it) moves by a few hundred metres, far from 0; the same
		# world point has a small scene position before and after
		var s1 := Vector2(12.3, -7.9)
		var worst := 0.0
		var h0 := Vector3.ZERO
		for o1: Vector2 in [Vector2(4000.0, -2500.0), Vector2(-123456.0, 98765.0), Vector2(17.0, 1031.0)]:
			sea.set("world_origin", o1)
			h0 = sea.call("_displacement", s1)
			for step: Vector2 in [Vector2(600.0, -400.0), Vector2(-37.0, 1290.0)]:
				sea.set("world_origin", o1 + step)
				var h1: Vector3 = sea.call("_displacement", s1 - step)
				worst = maxf(worst, h0.distance_to(h1))
		ok("FFT readback: the same water at a world point across a rebase", worst < 2e-3, "worst %.6f m" % worst)
		sea.set("world_origin", Vector2(17.0, 1031.0))
		var hz: Vector3 = sea.call("_displacement", s1 + Vector2(3.0, 0.0))
		ok("NEG FFT readback: a point 3 m off is other water", hz.distance_to(h0) > 1e-3, "%.5f" % hz.distance_to(h0))
		sea.set("world_origin", Vector2(17.0 + 600.0, 1031.0))
		var hn: Vector3 = sea.call("_displacement", s1)
		ok("NEG FFT readback: the origin moved and the point not is other water", hn.distance_to(h0) > 1e-3, "%.5f" % hn.distance_to(h0))
		# the foam lace (fft_water_surface.gdshaderinc): each of its uvs, scene / scale + the origin's phase, the same
		# fraction for one world point about two origins (a rebase), the wind blowing at 30 degrees
		var fw := 0.0
		var size := 7.0
		var o1 := Vector2(-123456.0, 98765.0)
		var stp := Vector2(600.0, -400.0)
		sea.set("world_origin", o1)
		var fa: Array = sea.call("foam_phases")
		sea.set("world_origin", o1 + stp)
		var fb: Array = sea.call("foam_phases")
		var wd: Vector3 = sea.call("get_wind_direction")
		var wx := wd.x + 1e-4
		var wz := wd.z
		var wl := sqrt(wx * wx + wz * wz)
		wx /= wl
		wz /= wl
		# (the scene points in 64 bits: a float32 Vector2 600 m out is good to 6e-5 m, which is the test's error, not the patch's)
		var uvs := func(sx: float, sz: float, ph: Array) -> Array:
			var cu := (sx * wx + sz * wz) * 0.4 / (size * 3.2)
			var cv := (sz * wx - sx * wz) / (size * 3.2)
			var p0: Vector4 = ph[0]
			var p1: Vector4 = ph[1]
			return [sx / size + p0.x, sz / size + p0.y, sx / (size * 0.41) + p0.z, sz / (size * 0.41) + p0.w,
				cu + p1.x, cv + p1.y, cu * 0.21 + p1.z, cv * 0.21 + p1.w]
		var ua: Array = uvs.call(12.3, -7.9, fa)
		var ub: Array = uvs.call(12.3 - 600.0, -7.9 + 400.0, fb)
		for i in ua.size():
			var d := fposmod(float(ua[i]) - float(ub[i]) + 0.5, 1.0) - 0.5
			fw = maxf(fw, absf(d))
		ok("FFT foam lace: the same texel at a world point across a rebase (8 uvs; the phases are float32)", fw < 2e-7, "worst %.9f of a tile" % fw)
		var uc: Array = uvs.call(12.3, -7.9, fb)
		var fn := 0.0
		for i in ua.size():
			fn = maxf(fn, absf(fposmod(float(ua[i]) - float(uc[i]) + 0.5, 1.0) - 0.5))
		ok("NEG FFT foam lace: the scene point kept as the origin moves is other lace", fn > 1e-3, "%.4f" % fn)
		var sh := FileAccess.get_file_as_string(KSeaFFT.ROOT + "shaders/fft_water_waves.gdshaderinc")
		ok("FFT shader include: every cascade sample takes the origin's phase", sh.count("fft_origin_u") >= 11 and sh.count("xz / fft_tiles[i], float(i)") == 0 and sh.count("xz / tile, float(i)") == 0)
		sea.free()

	print("water_fx_ports: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


# the FFT sea's shore damping (KSeaFFT.bake_damp / damp_at): a texture of KWater.damp over the beds, read back on the CPU as
# the shader reads it; and, with no FFT sea in the tree, the boat and underwater hooks give back the flat level as before
func _shore_checks() -> void:
	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/water/golden.json"))
	var sec: Dictionary = g["section"]
	var sea_k: KWater = null
	for r in sec["surfaces"]:
		if r.get("kind") == "open" and r.get("bed") is Dictionary:
			sea_k = KWater.from_record(r, sec, null)
			break
	ok("the water golden has an open sea with a bed", sea_k != null)
	if sea_k == null:
		return
	var dm := KSeaFFT.bake_damp([sea_k])
	ok("bake_damp gives an image over the bed's rect", dm.get("image") is Image and (dm["rect"] as Array).size() == 4)
	if not (dm.get("image") is Image):
		return
	var img: Image = dm["image"]
	var r: Array = dm["rect"]
	var B: Dictionary = sea_k.bed
	ok("the rect is the bed's (x0, z0, x1, z1)", is_equal_approx(float(r[0]), B["x0"]) and is_equal_approx(float(r[3]), B["z0"] + B["cell"] * B["nz"]),
		str(r))
	ok("one texel per bed cell", img.get_width() == int(B["nx"]) and img.get_height() == int(B["nz"]), "%dx%d" % [img.get_width(), img.get_height()])
	var holder := Node3D.new()
	holder.set_meta("k_damp", dm)
	# texel centres: exactly KWater.damp; between them, bilinear (as filter_linear): close to it over the whole bed
	var worst_c := 0.0
	var sum_e := 0.0
	var n := 0
	var lo := 1.0
	var hi := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 200:
		var cx: float = B["x0"] + (rng.randi_range(0, int(B["nx"]) - 1) + 0.5) * B["cell"]
		var cz: float = B["z0"] + (rng.randi_range(0, int(B["nz"]) - 1) + 0.5) * B["cell"]
		worst_c = maxf(worst_c, absf(KSeaFFT.damp_at(holder, cx, cz) - sea_k.damp(cx, cz, 0.0)))
		var x: float = rng.randf_range(r[0], r[2])
		var z: float = rng.randf_range(r[1], r[3])
		var dd := sea_k.damp(x, z, 0.0)
		sum_e += absf(KSeaFFT.damp_at(holder, x, z) - dd)
		n += 1
		lo = minf(lo, dd)
		hi = maxf(hi, dd)
	ok("damp_at a texel centre is KWater.damp there", worst_c < 1e-5, "worst %.9f" % worst_c)
	# g: the water's depth (KWater.depth_at) for the shallow tint, at texel centres
	var worst_g := 0.0
	for i in 100:
		var ii := rng.randi_range(0, int(B["nx"]) - 1)
		var jj := rng.randi_range(0, int(B["nz"]) - 1)
		var gx: float = B["x0"] + (ii + 0.5) * B["cell"]
		var gz: float = B["z0"] + (jj + 0.5) * B["cell"]
		worst_g = maxf(worst_g, absf(img.get_pixel(ii, jj).g - maxf(0.0, sea_k.depth_at(gx, gz, 0.0))))
	ok("bake_damp's g is KWater.depth_at at the texel centres", worst_g < 1e-3, "worst %.6f m" % worst_g)
	ok("damp_at anywhere on the bed follows KWater.damp (mean error < 0.03)", sum_e / n < 0.03, "%.4f" % (sum_e / n))
	ok("the bed has both shallows and open sea (damp from < 0.5 to 1)", lo < 0.5 and hi > 0.99, "%.3f .. %.3f" % [lo, hi])
	ok("damp_at off the rect is 1 (open sea)", is_equal_approx(KSeaFFT.damp_at(holder, float(r[2]) + 50.0, 0.0), 1.0))
	ok("damp_at with no texture is 1", is_equal_approx(KSeaFFT.damp_at(Node3D.new(), 0.0, 0.0), 1.0))
	holder.free()
	ok("NEG bake_damp with no bed: nothing", KSeaFFT.bake_damp([null]).is_empty())
	# no FFT sea in the tree: the hooks are the flat level, unchanged
	ok("wave_y with no sea is the flat level", KSeaFFT.wave_y(self, 3.0, 4.0, -12.5) == -12.5)
	var xf := Transform3D(Basis(Vector3.UP, 0.4), Vector3(3.0, -12.5, 4.0))
	ok("float_pose with no sea is the pose given", KSeaFFT.float_pose(self, xf, -12.5).is_equal_approx(xf))
	ok("any() with no sea is false", not KSeaFFT.any(self))
	# a station's own sea state: its trochoids' significant height, as a Beaufort force (the pack's table inverted)
	if ResourceLoader.exists(KSeaFFT.SPECTRUM):
		ok("beaufort_for_hs: 1.0 m is force 4 (the pack's table)", is_equal_approx(KSeaFFT.beaufort_for_hs(1.0), 4.0), str(KSeaFFT.beaufort_for_hs(1.0)))
		var bf := KSeaFFT.beaufort_for_hs(0.33)
		ok("beaufort_for_hs: a sheltered cove's 0.33 m is between forces 2 and 3", bf > 2.0 and bf < 3.0, "%.3f" % bf)
		var rs := KSeaFFT.record_sea({"waves": [{"H": 0.30, "dir": [0.906, 0.423]}, {"H": 0.12, "dir": [0.866, -0.5]}]})
		ok("record_sea: hs is sqrt(sum H^2), the way the largest wave runs", absf(float(rs.get("hs", 0.0)) - 0.3231) < 1e-3 and absf(float(rs.get("wind_deg", 0.0)) - 65.0) < 0.5,
			str(rs))
		ok("NEG record_sea with no waves: nothing", KSeaFFT.record_sea({}).is_empty())
	else:
		skip("beaufort_for_hs / record_sea", "the licensed submodule is not here")

# The look's feature-gap round (docs/FEATURE-GAP-2026-12-21.md; krator/look.gd, krator/dyn_res.gd,
# krator/settings_menu.gd). Headless: the dynamic-resolution decision, the settings file's round trip, the new tier
# keys, the 3D LUT's fallback, and that a command-line switch wins over a setting. Nothing here is judged on screen.
#   godot --headless --path godot -s res://tests/look/look_gap_test.gd     exits 0 when every check passes
extends SceneTree

const DynRes := preload("res://krator/dyn_res.gd")
const SettingsMenu := preload("res://krator/settings_menu.gd")

const CFG := "user://look_gap_test_graphics.cfg"
const LUTS := "user://look_gap_test_luts"

var passes := 0
var fails := 0
var _frame := 0


func ok(c: bool, m: String) -> void:
	print(("ok   " if c else "FAIL ") + m)
	if c:
		passes += 1
	else:
		fails += 1


# a controller with a fault: it never clamps (what the invariant check below must catch)
static func faulty_decide(cur: float, avg_ms: float, budget_ms: float, _lo := 0.6, _hi := 1.0) -> float:
	if avg_ms > budget_ms:
		return cur - 0.05
	if avg_ms < budget_ms * 0.8:
		return cur + 0.05
	return cur


# The controller's contract, on a made-up GPU whose frame costs k * scale^2 ms: from any start the scale stays within
# [lo, hi], settles (no change over the last 20 windows), and settles where the frame is in budget or the scale is at
# the floor. Returns "" when it holds, else what broke
func contract(decide: Callable, lo: float, hi: float, budget: float) -> String:
	for k: float in [4.0, 12.0, 16.0, 20.0, 30.0, 45.0, 90.0]:
		for start: float in [lo, hi, 0.5 * (lo + hi)]:
			var s := start
			var moved_late := 0
			for i in 80:
				var nxt: float = decide.call(s, k * s * s, budget, lo, hi)
				if nxt < lo - 1e-6 or nxt > hi + 1e-6:
					return "scale %.2f left [%.2f, %.2f] at cost %.0f" % [nxt, lo, hi, k]
				if i >= 60 and not is_equal_approx(nxt, s):
					moved_late += 1
				s = nxt
			if moved_late > 0:
				return "still moving after 60 windows at cost %.0f (it oscillates)" % k
			if k * s * s > budget * 1.0001 and s > lo + 1e-6:
				return "settled over budget above the floor at cost %.0f (scale %.2f)" % [k, s]
	return ""


func _initialize() -> void:
	# 1. the tier tables carry the new keys, with each tier's value
	var want := {
		"cloud_shade": [false, true, true, false], "moss": [0.0, 0.7, 0.7, 0.0], "lichen": [0.0, 0.7, 0.7, 0.0],
		"sdfgi_discrete": [false, false, false, false], "auto_exposure": [false, true, true, false],
		"aa_mode": ["msaa", "msaa", "msaa", "msaa"], "dyn_res": [true, true, false, false],
		"shadow_angular": [0.0, 0.25, 0.5, 0.0], "ae_min_iso": [50.0, 50.0, 50.0, 50.0], "ae_max_iso": [200.0, 200.0, 200.0, 200.0],
		"dyn_res_min": [0.6, 0.6, 0.6, 0.6],
	}
	var wrong := []
	for k: String in want:
		for i in KratorLook.TIER_NAMES.size():
			var t: String = KratorLook.TIER_NAMES[i]
			if not (KratorLook.TIERS[t] as Dictionary).has(k) or KratorLook.TIERS[t][k] != want[k][i]:
				wrong.append("%s.%s" % [t, k])
	ok(wrong.is_empty(), "the four tiers carry the %d new keys with their values (%s)" % [want.size(), ", ".join(PackedStringArray(wrong))])
	var kept := true
	for t: String in KratorLook.TIER_NAMES:
		for k: String in ["voxel_gi", "interior_probes", "area_portals", "sdfgi", "aa", "msaa"]:
			kept = kept and (KratorLook.TIERS[t] as Dictionary).has(k)
	ok(kept and not bool(KratorLook.TIERS["high"]["sdfgi"]) and bool(KratorLook.TIERS["photo"]["sdfgi"]) and int(KratorLook.TIERS["high"]["sdfgi_cascades"]) == 4 and bool(KratorLook.TIERS["high"]["sdfgi_half"]),
		"no key was removed; the high tier's SDFGI is by adapter only, at 4 cascades and half resolution")

	# 2. the dynamic-resolution decision
	ok(is_equal_approx(DynRes.decide(0.8, 20.0, 16.7), 0.75) and is_equal_approx(DynRes.decide(0.8, 30.0, 16.7), 0.70), "over budget the scale falls a step, far over it two")
	ok(is_equal_approx(DynRes.decide(0.8, 10.0, 16.7), 0.85), "well under budget it rises a step")
	ok(is_equal_approx(DynRes.decide(0.8, 15.0, 16.7), 0.8) and is_equal_approx(DynRes.decide(0.8, 13.5, 16.7), 0.8), "hysteresis: between 80 % and 100 % of the budget it holds")
	ok(is_equal_approx(DynRes.decide(0.6, 99.0, 16.7), 0.6) and is_equal_approx(DynRes.decide(1.0, 1.0, 16.7), 1.0) and is_equal_approx(DynRes.decide(0.62, 99.0, 16.7), 0.6)
		and is_equal_approx(DynRes.decide(2.0, 15.0, 16.7), 1.0) and is_equal_approx(DynRes.decide(0.77, 5.0, 33.3, 0.6, 0.77), 0.77),
		"it clamps: never under the floor, never over the tier's scale (low: 0.77)")
	ok(is_equal_approx(DynRes.decide(0.8, 0.0, 16.7), 0.8) and is_equal_approx(DynRes.decide(0.8, 20.0, 0.0), 0.8) and is_equal_approx(DynRes.decide(0.8, NAN, 16.7), 0.8), "no measurement or no budget: the scale is left alone")
	ok(DynRes.full(0.5, 30) and DynRes.full(1.6, 10) and DynRes.full(1.6, 3), "a window is judged at sixty frames a second, at six and at two")
	ok(not DynRes.full(0.5, 3) and not DynRes.full(0.2, 30) and not DynRes.full(5.0, 0), "  negative: not on three frames of half a second, nor with nothing measured")
	var d: Node = DynRes.new()                 # Erehwon City, 2026-12-28: 147 ms at 0.77, the card full; 25 ms and less under it
	d.call("configure", 16.7, 0.6, 0.77)
	d.set("scale", 0.77)
	var climbs := 0
	var seen_s: Array = []
	for w in range(100):
		var was: float = d.get("scale")
		d.set("scale", d.call("judge", 147.0 if was > 0.74 else 12.0, 0.5))
		climbs += int(was <= 0.74 and float(d.get("scale")) > 0.74)
		seen_s.append(snappedf(float(d.get("scale")), 0.01))
	ok(climbs == 0 and float(d.get("scale")) > 0.68, "a scale that filled the card is not climbed back to within the minute (%s)" % str(seen_s.slice(0, 5)))
	for w in range(60):
		d.set("scale", d.call("judge", 12.0, 0.5))
	ok(is_equal_approx(float(d.get("scale")), 0.77), "  negative: after it, it is tried again (%.2f)" % float(d.get("scale")))
	d.free()
	var real := func(c: float, a: float, b: float, l: float, h: float) -> float: return DynRes.decide(c, a, b, l, h)
	var good := contract(real, 0.6, 1.0, 16.7)
	var good_low := contract(real, 0.6, 0.77, 33.3)
	ok(good == "" and good_low == "", "the contract holds on a made-up GPU: in range, settled, in budget or at the floor (%s%s)" % [good, good_low])
	var bad := contract(func(c: float, a: float, b: float, l: float, h: float) -> float: return faulty_decide(c, a, b, l, h), 0.6, 1.0, 16.7)
	ok(bad != "", "negative: a controller with no clamp is caught by the same contract (%s)" % bad)
	var node := DynRes.new()
	root.add_child(node)
	node.configure(16.7, 0.6, 1.0)
	root.scaling_3d_scale = 1.0
	for i in 40:
		node._process(0.1)
	ok(node.changes == 0 and root.scaling_3d_scale == 1.0, "headless (no GPU time measured) the node never moves the scale")
	node.free()

	# 3. the settings file: a round trip, and its defaults
	DirAccess.remove_absolute(ProjectSettings.globalize_path(CFG))
	var none := KratorLook.load_settings(CFG)
	ok(none == KratorLook.SETTINGS_DEFAULT, "a missing settings file is the defaults")
	var st := {"tier": "high", "aa_mode": "taa", "dyn_res": "off", "sdfgi": "on", "auto_exposure": "off", "scale": 0.85, "vsync": "off"}
	ok(KratorLook.save_settings(st, CFG) == OK and KratorLook.load_settings(CFG) == st, "settings saved to a ConfigFile come back the same")
	var from_file := KratorLook.from_args(PackedStringArray([]), "low", CFG)
	ok(str(from_file["tier"]) == "high" and str(from_file["aa_mode"]) == "taa" and not bool(from_file["dyn_res"]) and bool(from_file["sdfgi"])
		and not bool(from_file["auto_exposure"]) and is_equal_approx(float(from_file["scale"]), 0.85) and from_file["vsync"] == false,
		"from_args takes the file's tier and seven settings")

	# 4. a switch on the command line wins over the file
	var args := PackedStringArray(["--look=low", "--aa-mode=fsr2", "--dyn-res", "--no-gi", "--auto-exposure", "--scale=0.7", "--vsync=1"])
	var won := KratorLook.from_args(args, "auto", CFG)
	ok(str(won["tier"]) == "low" and str(won["aa_mode"]) == "fsr2" and bool(won["dyn_res"]) and not bool(won["sdfgi"]) and bool(won["auto_exposure"])
		and is_equal_approx(float(won["scale"]), 0.7) and won["vsync"] == true, "seven switches each win over the settings file")
	var part := KratorLook.from_args(PackedStringArray(["--look=low"]), "auto", CFG)
	ok(str(part["tier"]) == "low" and str(part["aa_mode"]) == "taa" and is_equal_approx(float(part["scale"]), 0.85), "negative: a setting no switch names still comes from the file")
	var fk := KratorLook.flag_keys(args)
	ok(fk.size() == 7 and fk.has("tier") and fk.has("sdfgi") and KratorLook.flag_keys(PackedStringArray(["--no-ssao"])).is_empty(), "flag_keys names the settings the command line set")
	var live := KratorLook.tier("high")
	KratorLook.apply_settings(live, st, ["aa_mode", "scale"])
	ok(str(live["aa_mode"]) == "msaa" and float(live["scale"]) == 1.0 and not bool(live["dyn_res"]) and bool(live["sdfgi"]), "apply_settings leaves a locked key alone and writes the rest")
	var plain := KratorLook.from_args(PackedStringArray(["--look=high"]))
	ok(bool(plain["dyn_res"]) and str(plain["aa_mode"]) == "msaa" and not plain.has("vsync") and not bool(plain["sdfgi"]),
		"headless, with no path handed in, the user's file is not read; the high tier's SDFGI follows the adapter (%s here)" % ("on" if bool(plain["sdfgi"]) else "off"))
	ok(not bool(KratorLook.from_args(PackedStringArray(["--look=high", "--no-gi"]))["sdfgi"]) and not bool(KratorLook.from_args(PackedStringArray(["--look=low"]))["sdfgi"]), "--no-gi forces it off; the low tier never has it")

	# 5. the menu: its controls round-trip the file
	var menu := SettingsMenu.new(CFG)
	root.add_child(menu)
	if menu.opt_tier == null:
		menu._ready()   # in _initialize the root is not in the tree yet, so the menu's own _ready has not run
	var shown: Dictionary = menu.read()
	var same := is_equal_approx(float(shown["scale"]), 0.85)
	for k: String in ["tier", "aa_mode", "dyn_res", "sdfgi", "auto_exposure", "vsync"]:
		same = same and shown[k] == st[k]
	ok(same, "the menu shows what the file holds (%s)" % str(shown))
	menu.opt_aa.select(SettingsMenu.AA_ITEMS.find("fsr2"))
	menu.opt_vsync.select(SettingsMenu.TRI_ITEMS.find("on"))
	var sp: Dictionary = menu.apply_now()
	var re := KratorLook.load_settings(CFG)
	ok(str(re["aa_mode"]) == "fsr2" and str(re["vsync"]) == "on" and sp["vsync"] == true and str(sp["aa_mode"]) == "fsr2" and root.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR2 and root.msaa_3d == Viewport.MSAA_DISABLED,
		"Apply saves the change and writes it to the viewport (FSR 2, MSAA off)")

	# 5b. a host with its own way of drawing (Xanadu's high tier: FSR 2 at 77 %, xanadu/xa_look.gd): what "auto" stands for there
	var XL: GDScript = load("res://xanadu/xa_look.gd")
	var xs: Dictionary = XL.for_region("")
	var no_args := PackedStringArray()
	var high := KratorLook.tier("high")
	ok(XL.use_fsr2(xs, high, no_args) and not XL.use_fsr2(xs, high, PackedStringArray(["--aa-mode=taa"])), "Xanadu's high tier is FSR 2's, not under --aa-mode=")
	for pick: Dictionary in [{"aa_mode": "taa"}, {"aa_mode": "msaa"}, {"scale": 0.9}]:
		ok(not XL.use_fsr2(xs, KratorLook.apply_settings(KratorLook.tier("high"), pick), no_args), "a saved choice keeps it off (%s)" % str(pick))
	ok(XL.use_fsr2(xs, KratorLook.apply_settings(KratorLook.tier("high"), {"dyn_res": "off", "vsync": "on"}), no_args), "negative: a setting that is neither edges nor scale does not")
	var hosted := KratorLook.tier("high")
	hosted["host_auto"] = {"aa_mode": "fsr2", "scale": 0.77}
	menu.bind(hosted)
	menu._show(KratorLook.SETTINGS_DEFAULT)
	menu.apply_now()
	ok(root.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR2 and is_equal_approx(root.scaling_3d_scale, 0.77), "the menu's auto is the host's own there (%.2f)" % root.scaling_3d_scale)
	menu.opt_aa.select(SettingsMenu.AA_ITEMS.find("msaa"))
	menu.apply_now()
	ok(root.scaling_3d_mode != Viewport.SCALING_3D_MODE_FSR2 and is_equal_approx(root.scaling_3d_scale, 1.0) and root.msaa_3d == Viewport.MSAA_4X, "msaa chosen there: MSAA, at the tier's scale")
	menu.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(CFG))

	# 6. the 3D LUT: neutral with no file, a strip when there is one
	var L := KratorLook.lut_for("no-such-region", 12.0, LUTS + "_none")
	var nt := L["tex"] as ImageTexture3D
	ok(bool(L["neutral"]) and str(L["path"]) == "" and nt != null and nt.get_width() == 16 and nt.get_height() == 16 and nt.get_depth() == 16, "no LUT file: the neutral 16^3 LUT")
	var env := Environment.new()
	var ramp := GradientTexture1D.new()
	env.adjustment_color_correction = ramp
	var took := KratorLook.apply_lut(env, "no-such-region", 12.0, LUTS + "_none")
	var env_bare := Environment.new()
	KratorLook.apply_lut(env_bare, "no-such-region", 12.0, LUTS + "_none")
	ok(not took and env.adjustment_color_correction == ramp and env_bare.adjustment_color_correction == nt, "with no file a ramp already there stays (atmos_fx's, xa_look's); an empty slot takes the neutral LUT")
	ok(KratorLook.hour_band(6.0) == "dawn" and KratorLook.hour_band(12.0) == "day" and KratorLook.hour_band(18.5) == "dusk" and KratorLook.hour_band(23.0) == "night" and KratorLook.hour_band(26.0) == "night", "four hour bands")
	var strip := Image.create(64, 8, false, Image.FORMAT_RGB8)
	for x in 64:
		for y in 8:
			strip.set_pixel(x, y, Color(float(x % 8) / 7.0, float(y) / 7.0, float(x / 8) / 7.0))
	var t3 := KratorLook.lut_from_strip(strip)
	ok(t3 != null and t3.get_depth() == 8 and t3.get_width() == 8 and KratorLook.lut_from_strip(Image.create(60, 8, false, Image.FORMAT_RGB8)) == null, "an N*N by N strip is an N^3 LUT; negative: another shape is refused")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(LUTS))
	strip.save_png(LUTS + "/testreg_day.png")
	var Lf := KratorLook.lut_for("testreg", 12.0, LUTS)
	var Ln := KratorLook.lut_for("testreg", 23.0, LUTS)
	var fx := KratorAtmosFx.new()
	ok(not bool(Lf["neutral"]) and (Lf["tex"] as ImageTexture3D).get_depth() == 8 and bool(Ln["neutral"]) and KratorLook.apply_lut(env, "testreg", 12.0, LUTS) and env.adjustment_color_correction == Lf["tex"]
		and fx.region_lut == null, "a region's file for the hour band goes in over the ramp; the night band, with no file, is neutral; atmos_fx starts with no region LUT")
	fx.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(LUTS + "/testreg_day.png"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(LUTS))

	# 7. apply: the new keys reach the sun, the viewport, the camera and the rig
	var sun := DirectionalLight3D.new()
	var env2 := Environment.new()
	var rep := KratorLook.apply(KratorLook.tier("high"), env2, sun, root)
	var S: Dictionary = rep["set"]
	ok(is_equal_approx(sun.light_angular_distance, 0.25) and S["k_cloud_shade_on"] == true and root.msaa_3d == Viewport.MSAA_4X and not root.use_taa and S["dyn_res"] == true and not env2.sdfgi_enabled,
		"high: the sun 0.25 degrees wide, cloud shade on, MSAA as before, the frame-time controller asked for; tier() alone has no SDFGI")
	var rep_lo := KratorLook.apply(KratorLook.tier("low"), env2, sun, root)
	ok(sun.light_angular_distance == 0.0 and rep_lo["set"]["k_cloud_shade_on"] == false and rep_lo["set"]["k_moss"] == Vector2.ZERO and root.msaa_3d == Viewport.MSAA_2X and is_equal_approx(root.scaling_3d_scale, 0.77),
		"negative: low keeps a hard sun, no cloud shade, no moss, 2x MSAA at 0.77")
	var rep_ph := KratorLook.apply(KratorLook.tier("photo"), env2, sun, root)
	ok(rep_ph["set"]["dyn_res"] == false, "photo never takes the frame-time controller")
	var taa := KratorLook.from_args(PackedStringArray(["--look=high", "--aa-mode=taa"]))
	KratorLook.apply(taa, env2, sun, root)
	var taa_ok := root.use_taa and root.msaa_3d == Viewport.MSAA_DISABLED and root.scaling_3d_mode == Viewport.SCALING_3D_MODE_BILINEAR
	KratorLook.apply(KratorLook.from_args(PackedStringArray(["--look=high", "--aa-mode=fsr2"])), env2, sun, root)
	var fsr_ok := not root.use_taa and root.msaa_3d == Viewport.MSAA_DISABLED and root.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR2
	KratorLook.apply(KratorLook.from_args(PackedStringArray(["--look=high", "--aa-mode=nonsense", "--aa=taa"])), env2, sun, root)
	ok(taa_ok and fsr_ok and root.use_taa and root.msaa_3d == Viewport.MSAA_4X, "aa_mode taa and fsr2 turn MSAA off; an unknown mode is msaa, where --aa=taa still works beside MSAA")
	var cam := Camera3D.new()
	KratorLook.apply_camera(KratorLook.tier("low"), cam)
	var low_none := cam.attributes == null
	KratorLook.apply_camera(KratorLook.tier("high"), cam)
	var ca := cam.attributes as CameraAttributesPractical
	var on_hi := ca != null and ca.auto_exposure_enabled and ca.auto_exposure_min_sensitivity == 50.0 and ca.auto_exposure_max_sensitivity == 200.0
	KratorLook.apply_camera(KratorLook.from_args(PackedStringArray(["--look=high", "--no-auto-exposure"])), cam)
	ok(low_none and on_hi and not ca.auto_exposure_enabled, "eye adaptation: none in low, on in high within one stop, off again by --no-auto-exposure")
	var dof_before := ca.dof_blur_far_enabled or ca.dof_blur_near_enabled
	KratorLook.photo_mode(cam, true, 4.0)
	var dof_on := ca.dof_blur_far_enabled and ca.dof_blur_near_enabled and is_equal_approx(ca.dof_blur_far_distance, 6.0) and is_equal_approx(ca.dof_blur_near_distance, 2.0)
	KratorLook.photo_mode(cam, false)
	var cam2 := Camera3D.new()
	KratorLook.photo_mode(cam2, false)
	ok(not dof_before and dof_on and not ca.dof_blur_far_enabled and not ca.dof_blur_near_enabled and cam2.attributes == null, "depth of field: off in play, on round the focus in photo mode, off again; a bare camera is left alone")
	cam.free()
	cam2.free()
	var rig := {"area_portals": true, "interior_probes": true}
	KratorLook.apply_rig(KratorLook.from_args(PackedStringArray(["--look=high", "--no-area-portals"])), rig)
	var portals_off := not bool(rig["area_portals"]) and bool(rig["interior_probes"])
	KratorLook.apply_rig(KratorLook.tier("low"), rig)
	var holder := Node3D.new()
	var no_vgi := KratorLook.apply_voxel_gi(KratorLook.tier("high"), holder, [-4.0, 0.0, -4.0, 4.0, 6.0, 4.0])
	var vgi := KratorLook.apply_voxel_gi(KratorLook.tier("photo"), holder, [-4.0, 0.0, -4.0, 4.0, 6.0, 4.0])
	ok(portals_off and bool(rig["area_portals"]) and not bool(rig["interior_probes"]) and no_vgi == null and vgi != null and holder.get_child_count() == 1,
		"the rig takes area_portals and interior_probes from the spec; voxel_gi makes the landmark volume in photo only")
	holder.free()
	sun.free()
	KratorLook.apply(KratorLook.tier("high"), env2, null, root)   # the controller for step 8


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame < 3:
		return false
	# 8. the controller went onto the viewport (deferred), once, and holds headless
	var n := 0
	var d: Node = null
	for c in root.get_children():
		if c.name == KratorLook.DYN_RES_NODE or str(c.name).begins_with("@" + KratorLook.DYN_RES_NODE):
			n += 1
			d = c
	ok(n == 1 and d != null and is_equal_approx(float(d.get("budget_ms")), 16.7) and is_equal_approx(float(d.get("hi")), 1.0) and is_equal_approx(root.scaling_3d_scale, 1.0),
		"one KratorDynRes on the viewport after the applies, on the high tier's 16.7 ms (found %d)" % n)
	print("RESULT pass=%d fail=%d" % [passes, fails])
	quit(1 if fails else 0)
	return true

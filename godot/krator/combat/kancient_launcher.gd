class_name KAncientLauncher
extends RefCounted
## The Ancients' crew-served rocket launcher and its rocket, built procedurally (no imported mesh), for the rocket demo
## (KDestructRockets on claude/building-destruction-b558c7: its make_launcher and _body draw these).
##
## The Ancients' house style, as their vehicles and machines have it (kits/motor-vehicles/krator-vehicles-ancient.js,
## kits/mechs/krator-mechs-ancient.js): a smooth white shell on superellipse sections over a dark frame, a bronze band
## wherever the structure transfers its load, blue glass for the sensors and a cyan strip, and no writing (the Ancients
## signed nothing). So the launcher is not a soldier's tube: a white tube swelling at its cradle and belled at the mouth,
## clamped by two bronze bands onto a bronze ball that sits in the cup of a white column; the column stands on three
## white legs that bow out and down to bronze feet, with a bronze collar and a cyan ring where they meet it. A glass-eyed
## sight pod on the left, a cyan strip down the right, a dorsal ridge, and two spade grips at the back for the crew.
## The rocket is white with a glass seeker in its nose, two bronze bands, a cyan ring, four small fins that fold inside the
## bore's radius, and a scorched nozzle.
##
##   var l := KAncientLauncher.launcher()   at rest on the ground: origin at its feet's middle, min y = 0.
##        l.get_node("Aim")                 the traverse and elevation pivot (AIM_Y up); the tube runs along its -Z.
##                                          Turn Aim.basis to aim: nothing outside Aim moves with it (the ball is round).
##        Aim/Muzzle, Aim/Breech            Marker3Ds at the tube's mouth and back (the backblast)
##   var r := KAncientLauncher.rocket()     ROCKET_LEN long, nose to -Z, origin at its middle; Exhaust at its tail.
##                                          No flame or light (the caller adds them).
##   KAncientLauncher.check_launcher(l), check_rocket(r) -> Array of problems (empty: it meets the contract)
##
## Surfaces: AgX linear colours over the material library's maps (core/materials/library, 1:1 world metres, triplanar
## in each mesh's own space, so the panels turn with the tube). Without the library images (a skip-smudge checkout)
## the same colours stand alone. Front faces wind clockwise (Godot 4, Vulkan), checked by check_winding.

const AIM_Y := 1.15        # the pivot's height
const MUZZLE_Z := -1.05    # the tube's mouth, on Aim's -Z
const BREECH_Z := 0.74     # its back
const BORE_R := 0.078      # the bore (the rocket and its fins fit inside it)
const ROCKET_LEN := 0.96
const ROCKET_R := 0.056
const SEG := 32

## sRGB authoring colours (the Ancient vehicles' palette); _mat converts to linear
const COL := {
	"white": "e6e4dc", "whiteDk": "cfcdc3", "bronze": "8a6a3c", "frame": "3c3e42", "glass": "2c4c70",
	"cyan": "5ee0f0", "scorch": "3a3632", "rubber": "2a2826",
}
## material key -> [library set, tile metres, metallic, roughness, colour key]
const MATS := {
	"white": ["metal.ancient.white", 1.6, 0.08, 1.0, "white"],
	"whiteDk": ["metal.ancient.white", 1.6, 0.08, 1.0, "whiteDk"],
	"bronze": ["metal.bronze", 0.3, 0.85, 1.0, "bronze"],
	"frame": ["metal.joint.greasy", 0.8, 0.6, 1.0, "frame"],
	"scorch": ["metal.scorched", 0.5, 0.4, 1.0, "scorch"],
	"rubber": ["cyber.joint.rubber", 0.4, 0.0, 1.0, "rubber"],
	"glass": ["", 1.0, 0.3, 0.08, "glass"],
	"cyan": ["", 1.0, 0.0, 0.35, "cyan"],
}

static var _mat_cache := {}


# ------------------------------------------------------------------ the launcher

static func launcher() -> Node3D:
	var root := Node3D.new()
	root.name = "AncientLauncher"
	var base := KProcMesh.new()
	# the column: a bulb at its foot, a waist, a collar where the legs meet it, and a cup that holds the ball
	base.lathe("white", [
		Vector2(0.0, 0.47), Vector2(0.018, 0.48), Vector2(0.045, 0.52), Vector2(0.07, 0.58), Vector2(0.074, 0.6), Vector2(0.074, 0.72), Vector2(0.058, 0.8), Vector2(0.054, 0.86), Vector2(0.066, 0.93),
		Vector2(0.084, 0.985), Vector2(0.084, 0.985), Vector2(0.074, 1.0), Vector2(0.074, 1.0), Vector2(0.0, 0.995),
	], SEG, _y_up(Vector3.ZERO), 1.0, 1.0, 2.0, true)
	base.ring("bronze", 0.073, 0.098, 0.6, 0.72, SEG, _y_up(Vector3.ZERO))
	base.ring("cyan", 0.07, 0.077, 0.735, 0.748, SEG, _y_up(Vector3.ZERO))
	base.ring("bronze", 0.08, 0.09, 0.955, 0.975, SEG, _y_up(Vector3.ZERO))
	# the ball the tube rides on (round: it may stay outside Aim)
	base.sphere("bronze", 0.072, Vector3(0.0, 1.0, 0.0), 24)
	# three legs, one back and two forward, bowing out from the collar to the feet
	for k in 3:
		var phi := TAU * float(k) / 3.0
		var d := Vector3(sin(phi), 0.0, cos(phi))
		var p0 := Vector3(0.0, 0.66, 0.0) + d * 0.06
		var p1 := Vector3(0.0, 0.7, 0.0) + d * 0.52
		var p2 := Vector3(0.0, 0.05, 0.0) + d * 0.8
		var pts: Array = []
		var rad: Array = []
		for i in 15:
			var t := float(i) / 14.0
			pts.append(p0.lerp(p1, t).lerp(p1.lerp(p2, t), t))
			rad.append(lerpf(0.05, 0.03, t) + 0.006 * sin(t * PI))
		base.sweep("white", pts, rad, 14)
		# a bronze knee band, and the foot: a bronze pad on the ground
		var knee := p0.lerp(p1, 0.62).lerp(p1.lerp(p2, 0.62), 0.62)
		var kt := ((p1 - p0) * (1.0 - 0.62) + (p2 - p1) * 0.62).normalized()
		base.ring("bronze", 0.0, 0.041, -0.018, 0.018, 18, Transform3D(_basis_z(kt), knee))
		base.lathe("bronze", [
			Vector2(0.0, 0.0), Vector2(0.088, 0.0), Vector2(0.088, 0.0), Vector2(0.094, 0.016), Vector2(0.07, 0.04),
			Vector2(0.04, 0.062), Vector2(0.0, 0.064),
		], 24, _y_up(p2 + Vector3(0.0, -0.05, 0.0) + d * 0.015), 1.0, 1.0, 2.0, true)
	root.add_child(base.finish("Base", _mat))

	var aim := Node3D.new()
	aim.name = "Aim"
	aim.position = Vector3(0.0, AIM_Y, 0.0)
	root.add_child(aim)
	var tb := KProcMesh.new()
	var ey := 0.92
	var sn := 2.6
	# the tube: belled at the mouth, slim, swelling at the cradle, tapering to the venturi; the bore lined dark
	var outer := [
		Vector2(0.101, MUZZLE_Z), Vector2(0.128, MUZZLE_Z + 0.014), Vector2(0.134, -0.99), Vector2(0.121, -0.93),
		Vector2(0.11, -0.8), Vector2(0.11, -0.45), Vector2(0.125, -0.3), Vector2(0.142, -0.15), Vector2(0.148, 0.05),
		Vector2(0.142, 0.25), Vector2(0.12, 0.42), Vector2(0.104, 0.55),
	]
	tb.lathe("white", outer + [
		Vector2(0.104, 0.55), Vector2(0.081, 0.55), Vector2(0.081, 0.55), Vector2(0.081, MUZZLE_Z), Vector2(0.081, MUZZLE_Z),
	], SEG, Transform3D.IDENTITY, 1.0, ey, sn, true)
	tb.lathe("frame", [Vector2(BORE_R, 0.6), Vector2(BORE_R, MUZZLE_Z + 0.004)], SEG, Transform3D.IDENTITY, 1.0, ey, sn, false)
	# the venturi at the back, scorched
	tb.lathe("scorch", [
		Vector2(0.098, 0.54), Vector2(0.1, 0.62), Vector2(0.112, BREECH_Z - 0.012), Vector2(0.112, BREECH_Z),
		Vector2(0.112, BREECH_Z), Vector2(0.104, BREECH_Z), Vector2(0.104, BREECH_Z), Vector2(0.083, 0.62),
		Vector2(0.076, 0.54),
	], SEG, Transform3D.IDENTITY, 1.0, ey, sn, true)
	tb.ring("bronze", 0.108, 0.118, BREECH_Z - 0.03, BREECH_Z - 0.006, SEG, Transform3D.IDENTITY, 1.0, ey, sn)
	# bronze: a band at the mouth, the two cradle bands that clamp the tube to the ball, a band before the venturi
	tb.ring("bronze", 0.12, 0.138, -0.985, -0.95, SEG, Transform3D.IDENTITY, 1.0, ey, sn)
	tb.ring("bronze", 0.13, 0.154, -0.13, -0.07, SEG, Transform3D.IDENTITY, 1.0, ey, sn)
	tb.ring("bronze", 0.13, 0.154, 0.17, 0.23, SEG, Transform3D.IDENTITY, 1.0, ey, sn)
	tb.ring("bronze", 0.1, 0.116, 0.5, 0.53, SEG, Transform3D.IDENTITY, 1.0, ey, sn)
	# the saddle under the cradle that sits on the ball, between the two bands
	tb.box("whiteDk", Vector3(0.12, 0.05, 0.22), Transform3D(Basis.IDENTITY, Vector3(0.0, -0.137, 0.05)))
	# the dorsal ridge: a rounded spine riding the shell's crown from the slim waist back over the cradle
	var spine: Array = []
	var srad: Array = []
	for i in 13:
		var z := lerpf(-0.72, 0.44, float(i) / 12.0)
		spine.append(Vector3(0.0, _prof_r(outer, z) * ey + 0.004, z))
		srad.append(0.013 * sin(PI * (0.08 + 0.84 * float(i) / 12.0)))
	tb.sweep("whiteDk", spine, srad, 10)
	# the cyan strip down the right flank
	tb.box("cyan", Vector3(0.006, 0.016, 0.46), Transform3D(Basis.IDENTITY, Vector3(0.113, 0.0, -0.6)))
	# the sight pod on the left: on a bronze bracket, a glass eye forward ringed in cyan, a rubber eyecup behind
	var sp := Vector3(-0.235, 0.075, 0.08)
	tb.box("bronze", Vector3(0.1, 0.03, 0.08), Transform3D(Basis.IDENTITY, Vector3(-0.17, 0.05, 0.08)))
	tb.lathe("white", [
		Vector2(0.0, -0.12), Vector2(0.03, -0.12), Vector2(0.042, -0.1), Vector2(0.046, -0.04), Vector2(0.044, 0.06),
		Vector2(0.034, 0.1), Vector2(0.0, 0.102),
	], 20, Transform3D(Basis.IDENTITY, sp), 1.0, 1.0, 2.0, true)
	tb.ring("cyan", 0.026, 0.034, -0.126, -0.12, 20, Transform3D(Basis.IDENTITY, sp))
	tb.sphere("glass", 0.026, sp + Vector3(0.0, 0.0, -0.118), 16, Vector3(1.0, 1.0, 0.55))
	tb.lathe("rubber", [
		Vector2(0.0, 0.1), Vector2(0.024, 0.1), Vector2(0.03, 0.13), Vector2(0.03, 0.13), Vector2(0.02, 0.13),
		Vector2(0.0, 0.125),
	], 16, Transform3D(Basis.IDENTITY, sp), 1.0, 1.0, 2.0, true)
	# the spade grips: a bronze bar under the back of the tube, two dark grips hanging from it
	tb.box("bronze", Vector3(0.05, 0.12, 0.05), Transform3D(Basis.IDENTITY, Vector3(0.0, -0.14, 0.4)))
	tb.sweep("bronze", [Vector3(-0.22, -0.19, 0.42), Vector3(0.0, -0.2, 0.4), Vector3(0.22, -0.19, 0.42)], [0.016, 0.016, 0.016], 10)
	for s: float in [-1.0, 1.0]:
		var top := Vector3(0.22 * s, -0.19, 0.42)
		tb.sweep("rubber", [top, top + Vector3(0.0, -0.08, 0.025), top + Vector3(0.0, -0.17, 0.06)], [0.021, 0.024, 0.02], 12)
		tb.sphere("bronze", 0.022, top + Vector3(0.0, -0.172, 0.061), 12)
		tb.sphere("bronze", 0.021, top + Vector3(0.012 * s, 0.0, 0.0), 12)
	tb.sphere("cyan", 0.009, Vector3(0.22, -0.2, 0.395), 10)
	aim.add_child(tb.finish("Tube", _mat))
	var mz := Marker3D.new()
	mz.name = "Muzzle"
	mz.position = Vector3(0.0, 0.0, MUZZLE_Z)
	aim.add_child(mz)
	var br := Marker3D.new()
	br.name = "Breech"
	br.position = Vector3(0.0, 0.0, BREECH_Z)
	aim.add_child(br)
	return root


# ------------------------------------------------------------------ the handheld launcher

## The shoulder-fired variant, one person's: the same tube, slimmer and shorter, over the shoulder. It is modelled in the
## character props' grip frame (core/charactermodels/data/props.json "about"; the relic ordnance tube's numbers): origin
## in the right hand's grip, +Y up the handle, the barrel along +Z (forward), +X out of the palm. HAND_PROP is its
## props.json row (trigger grip; the left hand on the forend `support`; the shoulder pad as the `stock`).
##   var h := KAncientLauncher.handheld()
##        Muzzle, Breech      Marker3Ds on the tube's axis: fire along (Muzzle - Breech), the backblast out of Breech
##        GripL, Shoulder     where the left hand holds the forend, and where the pad rests on the shoulder
const H_AXIS_Y := 0.13     # the tube's axis above the grip
const H_MUZZLE_Z := 0.78
const H_BREECH_Z := -0.565
const H_BORE_R := 0.066
const HAND_PROP := {
	"id": "ancient_launcher_hand", "label": "Ancient Shoulder Launcher", "hand": "R", "kind": "rifle", "grip": "trigger",
	"support": [0.0, 0.045, 0.22, 0.0, 0.045, 0.4], "stock": [0.0, 0.02, -0.08, 0.0, 0.02, -0.32, 0.045, 0.02, 0.06],
}


static func handheld() -> Node3D:
	var root := Node3D.new()
	root.name = "AncientLauncherHand"
	var m := KProcMesh.new()
	var ey := 0.92
	var sn := 2.6
	var ax := Transform3D(Basis.IDENTITY, Vector3(0.0, H_AXIS_Y, 0.0))
	# the tube: swelling where it rides the shoulder, slim forward, belled at the mouth; the bore lined dark
	var outer := [
		Vector2(0.082, -0.48), Vector2(0.09, -0.42), Vector2(0.1, -0.3), Vector2(0.104, -0.15), Vector2(0.1, 0.0),
		Vector2(0.088, 0.12), Vector2(0.082, 0.3), Vector2(0.082, 0.55), Vector2(0.088, 0.66), Vector2(0.1, 0.74),
		Vector2(0.104, H_MUZZLE_Z - 0.012), Vector2(0.092, H_MUZZLE_Z),
	]
	m.lathe("white", outer + [
		Vector2(0.092, H_MUZZLE_Z), Vector2(0.069, H_MUZZLE_Z), Vector2(0.069, H_MUZZLE_Z), Vector2(0.069, -0.48),
		Vector2(0.069, -0.48),
	], SEG, ax, 1.0, ey, sn, true)
	m.lathe("frame", [Vector2(H_BORE_R + 0.001, H_MUZZLE_Z - 0.004), Vector2(H_BORE_R + 0.001, -0.5)], SEG, ax, 1.0, ey, sn, false)
	# the venturi behind the shoulder, scorched, a bronze band before it
	m.lathe("scorch", [
		Vector2(0.084, H_BREECH_Z), Vector2(0.096, H_BREECH_Z), Vector2(0.096, H_BREECH_Z), Vector2(0.09, -0.53),
		Vector2(0.082, -0.47), Vector2(0.066, -0.47),
	], SEG, ax, 1.0, ey, sn, true)
	m.ring("bronze", 0.078, 0.091, -0.5, -0.478, SEG, ax, 1.0, ey, sn)
	m.ring("bronze", 0.094, 0.11, H_MUZZLE_Z - 0.06, H_MUZZLE_Z - 0.035, SEG, ax, 1.0, ey, sn)
	m.ring("bronze", 0.096, 0.112, -0.02, 0.02, SEG, ax, 1.0, ey, sn)
	m.ring("bronze", 0.096, 0.112, -0.3, -0.26, SEG, ax, 1.0, ey, sn)
	# the dorsal spine
	var spine: Array = []
	var srad: Array = []
	for i in 13:
		var z := lerpf(-0.42, 0.66, float(i) / 12.0)
		spine.append(Vector3(0.0, H_AXIS_Y + _prof_r(outer, z) * ey + 0.003, z))
		srad.append(0.01 * sin(PI * (0.08 + 0.84 * float(i) / 12.0)))
	m.sweep("whiteDk", spine, srad, 10)
	# the cyan strip down the right flank (in the grip frame, +Z forward and +Y up, her right is -X)
	m.box("cyan", Vector3(0.006, 0.014, 0.3), Transform3D(Basis.IDENTITY, Vector3(-0.085, H_AXIS_Y, 0.44)))
	# the sight pod on the left (+X), by her eye with the tube on her right shoulder
	var sp := Vector3(0.15, H_AXIS_Y + 0.05, 0.04)
	m.box("bronze", Vector3(0.07, 0.022, 0.06), Transform3D(Basis.IDENTITY, Vector3(0.105, H_AXIS_Y + 0.035, 0.04)))
	var ps := Transform3D(Basis.from_scale(Vector3(0.75, 0.75, 0.75)), sp)
	m.lathe("white", [
		Vector2(0.0, -0.12), Vector2(0.03, -0.12), Vector2(0.042, -0.1), Vector2(0.046, -0.04), Vector2(0.044, 0.06),
		Vector2(0.034, 0.1), Vector2(0.0, 0.102),
	], 20, ps.rotated_local(Vector3.UP, PI), 1.0, 1.0, 2.0, true)
	m.ring("cyan", 0.02, 0.026, 0.09, 0.095, 20, Transform3D(Basis.IDENTITY, sp))
	m.sphere("glass", 0.0195, sp + Vector3(0.0, 0.0, 0.089), 16, Vector3(1.0, 1.0, 0.55))
	m.lathe("rubber", [
		Vector2(0.0, -0.125), Vector2(0.02, -0.13), Vector2(0.03, -0.13), Vector2(0.03, -0.13), Vector2(0.024, -0.1),
		Vector2(0.0, -0.1),
	], 16, ps, 1.0, 1.0, 2.0, true)
	# the shoulder pad under the swell: rubber on a bronze shoe
	m.sweep("rubber", [Vector3(0.0, 0.04, -0.33), Vector3(0.0, 0.026, -0.27), Vector3(0.0, 0.02, -0.2), Vector3(0.0, 0.026, -0.13), Vector3(0.0, 0.04, -0.07)],
		[0.02, 0.032, 0.034, 0.032, 0.02], 14)
	m.box("bronze", Vector3(0.03, 0.03, 0.16), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.052, -0.2)))
	# the pistol grip (the right hand: the origin), its trigger guard and trigger
	m.box("bronze", Vector3(0.03, 0.03, 0.06), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.052, 0.01)))
	m.sweep("rubber", [Vector3(0.0, -0.075, -0.03), Vector3(0.0, -0.035, -0.014), Vector3(0.0, 0.005, 0.0), Vector3(0.0, 0.05, 0.012)],
		[0.017, 0.019, 0.019, 0.017], 12)
	m.sphere("bronze", 0.019, Vector3(0.0, -0.077, -0.031), 12)
	m.sweep("bronze", [Vector3(0.0, 0.045, 0.02), Vector3(0.0, 0.0, 0.035), Vector3(0.0, -0.016, 0.06), Vector3(0.0, 0.0, 0.085), Vector3(0.0, 0.045, 0.09)],
		[0.005, 0.005, 0.005, 0.005, 0.005], 8)
	m.box("cyan", Vector3(0.008, 0.026, 0.008), Transform3D(Basis(Vector3.RIGHT, -0.25), Vector3(0.0, 0.025, 0.045)))
	# the forend under the slim tube (the left hand: HAND_PROP's support)
	m.sweep("whiteDk", [Vector3(0.0, 0.05, 0.18), Vector3(0.0, 0.044, 0.25), Vector3(0.0, 0.043, 0.33), Vector3(0.0, 0.047, 0.42)],
		[0.018, 0.024, 0.024, 0.018], 12)
	m.ring("bronze", 0.0, 0.026, 0.215, 0.225, 14, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.046, 0.0)))
	m.ring("bronze", 0.0, 0.026, 0.385, 0.395, 14, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.045, 0.0)))
	root.add_child(m.finish("Body", _mat))
	for mk: Array in [["Muzzle", Vector3(0.0, H_AXIS_Y, H_MUZZLE_Z)], ["Breech", Vector3(0.0, H_AXIS_Y, H_BREECH_Z)],
			["GripL", Vector3(0.0, 0.045, 0.31)], ["Shoulder", Vector3(0.0, -0.014, -0.2)]]:
		var k := Marker3D.new()
		k.name = String(mk[0])
		k.position = mk[1]
		root.add_child(k)
	return root


## problems with a handheld launcher (empty: it meets the grip-frame contract)
static func check_handheld(h: Node3D) -> Array:
	var bad: Array = []
	if h == null:
		return ["no handheld launcher"]
	var mz := h.get_node_or_null("Muzzle") as Marker3D
	var br := h.get_node_or_null("Breech") as Marker3D
	for nm: String in ["Muzzle", "Breech", "GripL", "Shoulder"]:
		if h.get_node_or_null(nm) == null:
			bad.append("no " + nm)
	if mz != null and br != null:
		var d := mz.position - br.position
		if d.z < 0.8 or absf(d.x) > 0.001 or absf(d.y) > 0.001:
			bad.append("Muzzle not ahead of Breech along +Z: %s -> %s" % [br.position, mz.position])
		if mz.position.y < 0.08:
			bad.append("the tube's axis is not above the grip: y %.3f" % mz.position.y)
		if mz.position.z < 0.3 or br.position.z > -0.3:
			bad.append("the grip is not between the mouth and the back")
	var b := bounds(h)
	if b.size == Vector3.ZERO:
		bad.append("no geometry")
	elif not b.has_point(Vector3(0.0, 0.0, 0.0)):
		bad.append("the grip (origin) is outside the launcher: %s" % b)
	elif b.size.z < 1.0 or b.size.z > 1.6:
		bad.append("length %.3f, not 1.0-1.6" % b.size.z)
	return bad


# ------------------------------------------------------------------ the rocket

static func rocket() -> Node3D:
	var root := Node3D.new()
	root.name = "AncientRocket"
	var m := KProcMesh.new()
	var h := ROCKET_LEN * 0.5
	var r := ROCKET_R
	# the body: an ogive nose behind the seeker, a long body, a boat tail into the nozzle
	m.lathe("white", [
		Vector2(0.0, -h + 0.02), Vector2(0.021, -h + 0.022), Vector2(0.03, -h + 0.04), Vector2(0.04, -h + 0.08),
		Vector2(0.049, -h + 0.14), Vector2(0.054, -h + 0.21), Vector2(r, -h + 0.28), Vector2(r, h - 0.17),
		Vector2(0.052, h - 0.1), Vector2(0.045, h - 0.045), Vector2(0.045, h - 0.045), Vector2(0.0, h - 0.045),
	], SEG, Transform3D.IDENTITY, 1.0, 1.0, 2.0, true)
	m.sphere("glass", 0.022, Vector3(0.0, 0.0, -h + 0.022), 16)
	m.ring("bronze", 0.05, 0.0585, -h + 0.262, -h + 0.28, SEG, Transform3D.IDENTITY)
	m.ring("bronze", 0.05, 0.0585, h - 0.209, h - 0.191, SEG, Transform3D.IDENTITY)
	m.ring("cyan", 0.05, 0.0575, -h + 0.33, -h + 0.34, SEG, Transform3D.IDENTITY)
	# the nozzle, scorched
	m.lathe("scorch", [
		Vector2(0.0, h - 0.05), Vector2(0.03, h - 0.05), Vector2(0.03, h - 0.05), Vector2(0.034, h - 0.03),
		Vector2(0.041, h), Vector2(0.041, h), Vector2(0.035, h), Vector2(0.035, h), Vector2(0.016, h - 0.035),
		Vector2(0.0, h - 0.038),
	], 24, Transform3D.IDENTITY, 1.0, 1.0, 2.0, true)
	# four fins, swept back, folded inside the bore's radius
	for k in 4:
		var a := TAU * float(k) / 4.0 + PI * 0.25
		var b := Basis(Vector3(0.0, 0.0, 1.0), a)
		var lean := Basis(Vector3(1.0, 0.0, 0.0), -0.12)
		m.box("whiteDk", Vector3(0.022, 0.005, 0.17), Transform3D(b * lean, b * Vector3(r + 0.008, 0.0, 0.0) + Vector3(0.0, 0.0, h - 0.13)))
	root.add_child(m.finish("Body", _mat))
	var ex := Marker3D.new()
	ex.name = "Exhaust"
	ex.position = Vector3(0.0, 0.0, h)
	root.add_child(ex)
	return root


# ------------------------------------------------------------------ the contract, checked

## problems with a launcher (empty: it meets the contract)
static func check_launcher(l: Node3D) -> Array:
	var bad: Array = []
	if l == null:
		return ["no launcher"]
	var aim := l.get_node_or_null("Aim") as Node3D
	if aim == null:
		bad.append("no Aim")
	else:
		if absf(aim.position.y - AIM_Y) > 0.001 or aim.position.y < 1.0 or aim.position.y > 1.3:
			bad.append("Aim at y %.3f, not 1.0-1.3" % aim.position.y)
		var mz := aim.get_node_or_null("Muzzle") as Marker3D
		if mz == null:
			bad.append("no Aim/Muzzle")
		elif Vector2(mz.position.x, mz.position.y).length() > 0.001 or mz.position.z > -0.5:
			bad.append("Muzzle off Aim's -Z axis: %s" % mz.position)
		var br := aim.get_node_or_null("Breech") as Marker3D
		if br != null and (Vector2(br.position.x, br.position.y).length() > 0.001 or br.position.z <= 0.0):
			bad.append("Breech not behind the pivot on the axis: %s" % br.position)
	var b := bounds(l)
	if b.size == Vector3.ZERO:
		bad.append("no geometry")
	elif absf(b.position.y) > 0.001:
		bad.append("min y %.4f, not 0" % b.position.y)
	if absf(b.get_center().x) > 0.05 or absf(b.get_center().z) > 0.35:
		bad.append("the origin is not at the foot's middle: bounds %s" % b)
	return bad


## problems with a rocket
static func check_rocket(r: Node3D) -> Array:
	var bad: Array = []
	if r == null:
		return ["no rocket"]
	var ex := r.get_node_or_null("Exhaust") as Marker3D
	if ex == null:
		bad.append("no Exhaust")
	elif ex.position.z <= 0.3 or Vector2(ex.position.x, ex.position.y).length() > 0.001:
		bad.append("Exhaust not at the tail: %s" % ex.position)
	var b := bounds(r)
	if b.size.z < 0.8 or b.size.z > 1.1:
		bad.append("length %.3f, not 0.8-1.1" % b.size.z)
	if absf(b.get_center().z) > 0.03:
		bad.append("origin not at its middle: centre z %.3f" % b.get_center().z)
	# the nose: the foremost point is on the axis at -Z
	var tip := Vector3(0.0, 0.0, INF)
	for p: Vector3 in points(r):
		if p.z < tip.z:
			tip = p
	if tip.z > -0.4 or Vector2(tip.x, tip.y).length() > 0.03:
		bad.append("the nose is not along -Z: foremost point %s" % tip)
	for c: Node in r.find_children("*", "Light3D", true, false):
		bad.append("carries a light: %s" % c.name)
	return bad


## every mesh vertex of `n` in n's own space
static func points(n: Node3D) -> PackedVector3Array:
	var out := PackedVector3Array()
	for c: Node in n.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		var xf := _rel(n, mi)
		for s in mi.mesh.get_surface_count():
			for v: Vector3 in mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				out.append(xf * v)
	return out


static func bounds(n: Node3D) -> AABB:
	var pts := points(n)
	if pts.is_empty():
		return AABB()
	var b := AABB(pts[0], Vector3.ZERO)
	for p: Vector3 in pts:
		b = b.expand(p)
	return b


static func triangles(n: Node3D) -> int:
	var t := 0
	for c: Node in n.find_children("*", "MeshInstance3D", true, false):
		var m := (c as MeshInstance3D).mesh
		for s in m.get_surface_count():
			t += (m.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return t


## triangles whose winding disagrees with their normals (Godot 4: a front face winds clockwise, so
## ((b - a) x (c - a)) . n < 0). Should be 0
static func check_winding(n: Node3D) -> int:
	var wrong := 0
	for c: Node in n.find_children("*", "MeshInstance3D", true, false):
		var m := (c as MeshInstance3D).mesh
		for s in m.get_surface_count():
			var a := m.surface_get_arrays(s)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var nn: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			for i in range(0, v.size(), 3):
				var cr := (v[i + 1] - v[i]).cross(v[i + 2] - v[i])
				if cr.dot(nn[i] + nn[i + 1] + nn[i + 2]) > 0.0:
					wrong += 1
	return wrong


static func _rel(top: Node3D, n: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var p: Node = n
	while p != null and p != top:
		if p is Node3D:
			xf = (p as Node3D).transform * xf
		p = p.get_parent()
	return xf


# ------------------------------------------------------------------ materials

static func _mat(key: String) -> Material:
	if _mat_cache.has(key):
		return _mat_cache[key]
	var spec: Array = MATS[key]
	var sm := StandardMaterial3D.new()
	sm.resource_name = "ancient_" + key
	var col := Color.html(String(COL[String(spec[4])])).srgb_to_linear()
	sm.metallic = float(spec[2])
	sm.roughness = float(spec[3])
	var lib := String(spec[0])
	var alb := KProcMesh.tex(lib, "albedo") if lib != "" else null
	if alb != null:
		# the library's albedo carries the surface's own colour; the palette colour tints it a little
		sm.albedo_texture = alb
		var lum := maxf(0.05, (col.r + col.g + col.b) / 3.0)
		var white := Color.html(String(COL["white"])).srgb_to_linear()
		var lw := (white.r + white.g + white.b) / 3.0
		sm.albedo_color = Color(col.r / lum, col.g / lum, col.b / lum) * clampf(lum / lw, 0.0, 1.0) if key == "whiteDk" \
			else (col * (3.5 if key == "scorch" else 2.2) if key in ["frame", "scorch", "rubber"] else Color(1.0, 0.985, 0.96))
		sm.albedo_color.a = 1.0
		var nt := KProcMesh.tex(lib, "normal")
		if nt != null:
			sm.normal_enabled = true
			sm.normal_texture = nt
			# the white panel map's seams are a vehicle's: on a part this small, softer
			sm.normal_scale = 0.45 if key.begins_with("white") else 0.8
		var rt := KProcMesh.tex(lib, "roughness")
		if rt != null:
			sm.roughness_texture = rt
			sm.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		sm.uv1_triplanar = true
		sm.uv1_world_triplanar = false
		sm.uv1_scale = Vector3.ONE / float(spec[1])
		sm.uv1_triplanar_sharpness = 4.0
	else:
		sm.albedo_color = col
		if lib != "":
			sm.roughness = 0.55
	if key == "cyan":
		sm.albedo_color = Color(0.02, 0.05, 0.06)
		sm.emission_enabled = true
		sm.emission = col
		sm.emission_energy_multiplier = 1.6
	elif key == "glass":
		sm.clearcoat_enabled = true
		sm.clearcoat = 0.8
		sm.clearcoat_roughness = 0.05
	_mat_cache[key] = sm
	return sm


# ------------------------------------------------------------------ geometry

## a profile's radius at z (its points in increasing z)
static func _prof_r(prof: Array, z: float) -> float:
	for i in prof.size() - 1:
		var a: Vector2 = prof[i]
		var b: Vector2 = prof[i + 1]
		if z >= a.y and z <= b.y and b.y > a.y:
			return lerpf(a.x, b.x, (z - a.y) / (b.y - a.y))
	return (prof[0] as Vector2).x if z < (prof[0] as Vector2).y else (prof[prof.size() - 1] as Vector2).x


## Z made Y: a lathe about Z stood up, at `at`
static func _y_up(at: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3(1.0, 0.0, 0.0), -PI * 0.5), at)


## a basis whose Z is `z`
static func _basis_z(z: Vector3) -> Basis:
	var up := Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT
	var x := up.cross(z).normalized()
	return Basis(x, z.cross(x), z)

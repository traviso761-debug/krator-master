extends RefCounted
## WHAT ONE CAN DO in the two courts that is more than a look (zone court, bn_z_court.gd): be weighed, call out a raid that does not come, light the ninth lantern,
## owe and be owed, sleep on a shelf, go round the wheel in the ground. (The gate's wheel and the bolt of the ninth room are with their rooms.)

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const C := preload("res://black_ninth/bn_court_bits.gd")
const Low := preload("res://black_ninth/bn_court_low.gd")
const Up := preload("res://black_ninth/bn_court_up.gd")
const Rooms := preload("res://black_ninth/bn_court_rooms.gd")
const Wares := preload("res://black_ninth/bn_wares.gd")

const PIVOT := Vector3(25.0, Low.HANG, 8.4)
const ARM := 0.80                   # the short one, from which the pan hangs
const DOWN := 0.138                 # how far the beam leans while its pan stands on the stone (rad)
const IRON := 32.0                  # what the ring weighs, kg
const NOTHING := 0.42               # where on the long arm it has to hang for an empty pan
const BODY := 71.0
const FREE := Vector3(47.30, 4.42, 22.5)      # the place on the lowest shelf that has nobody's bundle on it


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func build(z: Node3D) -> void:
	_steelyard(z)
	_horn(z)
	_kilns(z)
	_ninth(z)
	_owed(z)
	_beasts(z)
	_shelf(z)
	_broom(z)
	_round(z)


static func word(n: int) -> String:
	var ones := ["", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"]
	var tens := ["", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety"]
	if n < 20:
		return ones[maxi(n, 0)]
	if n > 99:
		return "a hundred" + (" and " + word(n - 100) if n > 100 else "")
	return tens[n / 10] + ("-" + ones[n % 10] if n % 10 else "")


static func opening(n: int) -> String:      # (at the head of a sentence)
	var t := word(n)
	return t.left(1).to_upper() + t.substr(1)


static func when(host: Node) -> int:
	return posmod(int(floorf(float(host.get("sim_day")))), 7)


# ------------------------------------------------------------------ the steelyard
## the pan stands on its stone until somebody stands on it; then a ring of iron is pushed along the beam until both hang free
static func _steelyard(z: Node3D) -> void:
	var host: Node = z.get("host")
	var q := Kit.new()
	Low.beam(q)
	var beam: Node3D = z.call("mover", "ct_beam", q, Transform3D(Basis(Vector3.BACK, DOWN), PIVOT))
	q = Kit.new()
	Low.pan(q)
	q.sol_box(-0.76, -3.62, -0.76, 0.76, -3.55, 0.76)
	var pan: Node3D = z.call("mover", "ct_pan", q, Transform3D(Basis.IDENTITY, PIVOT), true)
	q = Kit.new()
	Low.weight(q)
	var ring: Node3D = z.call("mover", "ct_ring", q, Transform3D(Basis.IDENTITY, PIVOT))
	var st := {"ph": 0, "d": 0.32, "to": 0.32, "a": DOWN, "t": 0.0, "told": true, "said": ""}
	var hang := func() -> void:
		var b := Basis(Vector3.BACK, float(st["a"]))
		beam.transform = Transform3D(b, PIVOT)
		pan.position = PIVOT + b * W(-ARM, 0, 0)
		ring.position = PIVOT + b * W(st["d"], 0, 0)
	hang.call()
	z.call("tick", func(dt: float) -> void:
		if st["ph"] == 0:
			return
		var me: Vector3 = z.transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		var on := absf(me.x - PIVOT.x + ARM) < 0.95 and absf(me.z - PIVOT.z) < 0.95 and me.y < 1.5
		match int(st["ph"]):
			1:
				var was := int(float(st["d"]) / 0.15)
				st["d"] = move_toward(float(st["d"]), float(st["to"]), dt * 0.85)
				if int(float(st["d"]) / 0.15) != was:
					host.call("sound", "tick", z.transform * ring.position, 0.5)
				if not on:
					st["ph"] = 4
				elif st["d"] == st["to"]:
					st["ph"] = 2
					st["t"] = 0.0
					host.call("sound", "chain", z.transform * pan.position, 0.7)
			2:
				st["t"] = float(st["t"]) + dt
				var t: float = st["t"]
				st["a"] = DOWN * exp(-1.5 * t) * cos(3.0 * t)
				if t > 1.5 and not bool(st["told"]):
					st["told"] = true
					host.call("sound", "wood", z.transform * W(25.0, 1.2, 10.4), 0.6)
					host.call("toast", "The steelyard", st["said"], 8.0)
				if t > 4.0:
					st["a"] = 0.0
					st["ph"] = 3
			3:
				if not on:
					st["ph"] = 4
					host.call("sound", "chain", z.transform * pan.position, 0.6)
			4:
				st["a"] = move_toward(float(st["a"]), DOWN, dt * 0.5)
				st["d"] = move_toward(float(st["d"]), 0.32, dt * 1.2)
				if st["a"] == DOWN and st["d"] == 0.32:
					st["ph"] = 0
		hang.call())
	z.call("use", W(PIVOT.x - ARM, 1.0, PIVOT.z), "Step on the scale", func(_c: Dictionary) -> bool:
		if int(st["ph"]) in [1, 2]:
			return false
		var touch: Object = host.get("touch")
		var inv: RefCounted = touch.get("inv") if touch != null else null
		var kg: float = BODY + (float(inv.call("gross_kg")) if inv != null else 0.0)
		var ours: int = Wares.hot(inv) if inv != null else 0
		var before := int(host.call("flag", "weighed", 0))
		host.call("set_flag", "weighed", before + 1)
		st["to"] = clampf(NOTHING + ARM * kg / IRON, 0.32, 2.90)
		st["ph"] = 1
		st["told"] = false
		var n := opening(roundi(kg))
		if before > 0:
			st["said"] = "%s. It was %s a moment ago, and nobody has touched the ring.\n\n“It depends who is asking,” says the one with the pole." % [opening(maxi(roundi(kg) - 9 * mini(before, 3), 1)), word(roundi(kg))]
		elif ours > 0:
			st["said"] = "%s. It hangs quite still.\n\n“And %s of it is ours,” says the one with the pole to the one with the book, not unkindly. It is written down. One is asked whether one would like it wrapped." % [n, "a little" if ours < 4 else "a good deal"]
		else:
			st["said"] = "%s. It hangs quite still, and it is written down.\n\n“So that we know what is missing,” says the one with the pole, “when you leave.”" % n
		host.call("stand", "court", W(PIVOT.x - ARM, 0.24, PIVOT.z), -90.0)
		host.call("sound", "chain", z.transform * pan.position, 0.8)
		return true, {"kind": "use", "reach": 2.4, "name": "The steelyard", "sub": "It was a customs house's", "box": [23.45, 0.12, 7.62, 24.95, 0.34, 9.18], "shapes": [pan, beam, ring]})


# ------------------------------------------------------------------ the horn
static func _horn(z: Node3D) -> void:
	var host: Node = z.get("host")
	z.call("use", W(-9.6, 1.0, 31.35), "Blow the horn", func(_c: Dictionary) -> bool:
		host.call("sound", "horn", z.transform * W(-9.2, 0.6, 28.2), 1.0)
		host.call("set_flag", "horn.blown")
		var d := when(host)
		var h := float(host.get("sim_hour"))
		var said := "It goes up the stairs, through the temple and out at the top. In the stable eight heads come up. A shutter opens somewhere, and is closed again: it is only a guest."
		if d == 6 and h >= 20.0 and h < 22.0:
			said = "Twelve men put a foot in the stirrup. Then all of them look round to see who it was, and take it out again."
		elif d == 1 and h >= 4.5 and h < 12.0:
			said = "“We are back,” says somebody from under a blanket. “We are *back*.”"
		elif d == 4 and h >= 8.0 and h < 18.0:
			said = "For the length of a breath the whole market is under its tables. Then somebody laughs, and everything costs a little more."
		elif d == 0 and h >= 19.0:
			said = "Four mules and nine men stand still. The lamps on the ground go out, one after the other. It is some time before the first of them is lit again."
		elif d == 5:
			said = "It is the only sound there has been all day. It goes once round the hollow, and comes back to see who it was."
		host.call("toast", "The horn", said, 7.0)
		return true, {"kind": "use", "reach": 2.0, "name": "The horn", "sub": "It points at the house, and not at the road", "box": [-10.1, 0.3, 27.6, -9.0, 1.25, 31.6]})


# ------------------------------------------------------------------ juniper
static func _kilns(z: Node3D) -> void:
	var host: Node = z.get("host")
	var look := {"tint": W(0.36, 0.40, 0.50), "under": W(1.0, 0.46, 0.20), "energy": 0.06, "opacity": 0.20, "speed": 0.35, "curl": 0.30, "drift": V(0.10, -0.03)}
	var low: MeshInstance3D = P.steam(z, "KilnLow", W(Low.KILN.x, 2.60, Low.KILN.y), 1.15, 4.6, look)
	P.steam(z, "KilnUp", W(Up.KILN.x, Up.Y + 1.82, Up.KILN.y), 0.85, 3.4, look)
	var st := {"k": 0.0}
	z.call("tick", func(dt: float) -> void:
		if float(st["k"]) <= 0.0:
			return
		st["k"] = maxf(0.0, float(st["k"]) - dt / 26.0)
		(low.material_override as ShaderMaterial).set_shader_parameter("opacity", 0.20 + 0.42 * smoothstep(0.0, 0.5, float(st["k"])))
		(low.material_override as ShaderMaterial).set_shader_parameter("underglow_strength", 0.06 + 0.30 * smoothstep(0.6, 1.0, float(st["k"]))))
	z.call("use", W(Low.KILN.x + 0.42, 0.95, Low.KILN.y + 0.78), "Put juniper on", func(_c: Dictionary) -> bool:
		st["k"] = 1.0
		host.call("sound", "wood", z.transform * W(Low.KILN.x + 0.42, 0.6, Low.KILN.y + 0.78), 0.8)
		host.call("sound", "hiss", z.transform * W(Low.KILN.x, 2.6, Low.KILN.y), 0.5)
		host.call("set_flag", "juniper")
		host.call("toast", "Juniper", "It is burned to tell what lives on the mountain that one has arrived. In every other house they do it before they go in.", 6.0)
		return true, {"kind": "use", "reach": 2.2, "name": "A burner, for juniper", "sub": "There is a bundle beside it, cut to length", "box": [-12.5, 0.3, 12.7, -10.7, 2.3, 14.7]})


# ------------------------------------------------------------------ the ninth lantern
## there is oil in it, and a wick. It takes, and it burns for as long as one needs to count to nine
static func _ninth(z: Node3D) -> void:
	var host: Node = z.get("host")
	var at := W(Low.NINTH.x, 0.14, Low.NINTH.y)
	var q := Kit.new()
	q.put(O.stonelamp(q, "p.lant"), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.004), Vector3.ZERO))
	var lit: Node3D = z.call("mover", "ct_ninth_lit", q, Transform3D(Basis.IDENTITY, at))
	lit.visible = false
	var st := {"t": -1.0, "light": null}
	z.call("tick", func(dt: float) -> void:
		if float(st["t"]) < 0.0:
			return
		st["t"] = float(st["t"]) + dt
		var t: float = st["t"]
		var l: OmniLight3D = st["light"]
		var k := smoothstep(0.0, 0.5, t) * (1.0 - smoothstep(8.6, 9.0, t)) * (1.0 if t < 7.4 else 0.55 + 0.45 * sin(t * 31.0) * sin(t * 13.0))
		l.light_energy = 1.7 * k
		lit.visible = k > 0.35
		if t >= 9.0:
			st["t"] = -1.0
			lit.visible = false
			l.queue_free()
			host.call("sound", "cloth", z.transform * (at + W(0, 1.4, 0)), 0.5)
			host.call("toast", "The ninth lantern", "It has burned for as long as it takes to count to nine. There is no wind.\n\nThe wick is wet, and it has been wet for a long time.", 6.5))
	z.call("use", at + W(0, 1.25, 0.0), "Light the ninth", func(_c: Dictionary) -> bool:
		if float(st["t"]) >= 0.0:
			return false
		var l := OmniLight3D.new()
		l.light_color = Low.RED
		l.light_energy = 0.0
		l.omni_range = 6.5
		l.light_volumetric_fog_energy = 0.5
		l.position = at + W(0, 1.36, 0)
		l.light_cull_mask = z.call("layers")
		z.add_child(l)
		st["light"] = l
		st["t"] = 0.0
		host.call("sound", "take", z.transform * (at + W(0, 1.4, 0)), 0.5)
		host.call("set_flag", "ninth.lit")
		return true, {"kind": "use", "reach": 2.2, "name": "A lantern that is not lit", "sub": "There is oil in it. The next one has a flame to spare", "box": [-0.45, 0.14, 23.8, 0.45, 2.0, 24.7]})


# ------------------------------------------------------------------ what one is owed
static func _owed(z: Node3D) -> void:
	var host: Node = z.get("host")
	var y := 2.70 - 0.272 * 8.0
	# the strokes of the ninth line: made one by one
	var strokes: Array = []
	for j in 8:
		var q := Kit.new()
		q.quad("n.lime", W(-0.005, 0.0, 0.002), W(0.006, -0.003, 0.002), W(0.008, 0.205 + 0.012 * C.h1(j, 7), 0.002), W(-0.005, 0.212, 0.002), Vector3.BACK)
		var n: Node3D = z.call("mover", "ct_stroke%d" % j, q, Transform3D(Basis(Vector3.UP, PI * 0.5), W(-51.982, y, float(Rooms.WALL[1]) - 0.74 - 0.046 * j)))
		n.visible = false
		strokes.append(n)
	z.call("use", W(-51.9, y + 0.12, float(Rooms.WALL[1]) - 0.82), "Scratch a stroke", func(_c: Dictionary) -> bool:
		var n := int(host.call("flag", "owed.you", 0))
		var today := int(floorf(float(host.get("sim_day"))))
		if n > 0 and int(host.call("flag", "owed.day", -1)) == today:
			host.call("toast", "The ninth line", "One a month, says somebody behind one. They are strict about it. It is all they have.", 5.0)
			return true
		if n >= strokes.size():
			return false
		(strokes[n] as Node3D).visible = true
		host.call("set_flag", "owed.you", n + 1)
		host.call("set_flag", "owed.day", today)
		host.call("sound", "tick", z.transform * W(-51.9, y, 20.8), 0.8)
		host.call("toast", "The ninth line", "A stroke in lime, under eight others that go on for a good deal longer. So one is owed something here, from today.\n\nNobody says anything. Somebody moves up on the bench." if n == 0 else "Another. The bench has stopped looking up.", 7.0)
		return true, {"kind": "use", "reach": 2.3, "name": "The ninth line", "sub": "It has been ruled, and there is a nail on a string", "box": [-52.0, y - 0.05, 20.2, -51.9, y + 0.26, 21.0]})
	z.call("use", W(Rooms.TABLE.x, 0.95, Rooms.TABLE.y - 2.88), "Sit down at the head", func(_c: Dictionary) -> bool:
		if bool(host.call("lean", z.transform * W(Rooms.TABLE.x, 1.22, Rooms.TABLE.y - 2.80), z.transform * W(Rooms.TABLE.x, 0.95, Rooms.TABLE.y + 2.4))):
			host.call("set_flag", "sat.paymaster")
			host.call("sound", "wood", z.transform * W(Rooms.TABLE.x, 0.5, Rooms.TABLE.y - 2.8), 0.7)
			host.call("toast", "The chair with arms", "Eight bowls, and the ninth is upside down and gilt. One sees every face from here. That is what it is for: whoever pays should be able to see them.\n\nThe bill is at one's right hand.", 8.0)
		return true, {"kind": "use", "reach": 2.0, "name": "A chair with arms", "sub": "The only one in the house, and it is dusted", "box": [-50.05, 0.0, 13.75, -49.35, 1.35, 14.45]})


# ------------------------------------------------------------------ the mules, and where one washes what has come down on one
static func _beasts(z: Node3D) -> void:
	var host: Node = z.get("host")
	var fifth := {"n": null, "asked": 0}
	z.call("use", W(43.7, 1.15, 20.3), "Lean on the mule", func(_c: Dictionary) -> bool:
		host.call("sound", "cloth", z.transform * W(43.6, 1.2, 20.3), 0.6)
		host.call("toast", "The fifth", "It leans back. It does so slowly, with all of itself, until one is standing against the boards. Then it goes on eating.", 6.0)
		return true, {"kind": "use", "reach": 2.0, "name": "A black mule", "sub": "It has opinions", "round": [0.75, 0.55, 0.45], "until": func() -> bool:
			if fifth["n"] == null and int(fifth["asked"]) < 40:      # (the beasts are read from a file, and may not be there on a machine that has not fetched it)
				fifth["asked"] = int(fifth["asked"]) + 1
				fifth["n"] = z.find_child("Mule4", true, false)
			return fifth["n"] == null})
	z.call("use", W(46.6, 0.75, 2.85), "Wash your hands", func(_c: Dictionary) -> bool:
		host.call("set_flag", "hands.soot", false)
		host.call("sound", "splash", z.transform * W(46.6, 0.7, 2.8), 0.8)
		host.call("toast", "The trough", "The soot goes into the water and stays there. A mule looks at it, and at one, and drinks at the other end.", 5.5)
		return true, {"kind": "use", "reach": 2.2, "name": "The mules' trough", "sub": "One's hands are black", "box": [45.4, 0.3, 2.3, 47.8, 0.8, 3.2], "until": func() -> bool: return not bool(host.call("has", "hands.soot"))})


# ------------------------------------------------------------------ the shelves
static func _shelf(z: Node3D) -> void:
	var host: Node = z.get("host")
	z.call("use", FREE, "Lie down among them", func(_c: Dictionary) -> bool:
		host.call("sound", "cloth", z.transform * FREE, 0.7)
		host.call("pass_time", 5.0, "A place on the shelf", "Five hours. One wakes with the blanket up to one's chin. It has been pulled straight; it is eighteen metres long, so that somebody has been to a good deal of trouble.\n\nThe boy on the left is asleep with his hand on one's bag, so that nobody takes it.", func() -> void: host.call("set_flag", "shelf.slept"))
		return true, {"kind": "use", "reach": 2.1, "name": "A place on the shelf", "sub": "There is no bundle on it. It is still warm", "box": [45.7, 4.2, 22.15, 47.55, 4.5, 22.85]})


# ------------------------------------------------------------------ the broom that leans on the larch
static func _broom(z: Node3D) -> void:
	var host: Node = z.get("host")
	z.call("use", W(C.LARCH[0].x + 0.40, Up.Y + 0.95, C.LARCH[0].y + 0.52), "Sweep a little", func(_c: Dictionary) -> bool:
		host.call("sound", "cloth", z.transform * W(C.LARCH[0].x + 0.4, Up.Y, C.LARCH[0].y + 0.6), 0.8)
		var first := not bool(host.call("has", "swept"))
		host.call("set_flag", "swept")
		if bool(host.call("carries", "twigs")):
			host.call("hand_over", "twigs")
			host.call("set_flag", "broom.mended")
			host.call("toast", "The broom", "One ties the new bundle over the old one, wound to the left, as the old one is. It sweeps like a broom again.\n\nOne leans it back where it was. By and by one notices that one has taken some care over the angle.", 8.0)
		else:
			host.call("toast", "The broom", "Nine strokes, from the left to the right. It is pleasant. When one looks up the arc is a little longer, and one cannot find the place where one's own begins." if first else "Nine more. The twigs are worn down to the string. It could do with a new bundle.", 7.0)
		return true, {"kind": "use", "reach": 2.2, "name": "A broom", "sub": "It leans where he left it. The handle is warm", "round": [0.32, 0.9, 0.75]})


# ------------------------------------------------------------------ round the wheel in the ground
## with the left hand to its middle something in the temple is struck; with the sun, one's own steps have been swept away when one looks back
static func _round(z: Node3D) -> void:
	var host: Node = z.get("host")
	var st := {"a": 0.0, "on": false, "sum": 0.0, "spoke": 0}
	z.call("tick", func(_dt: float) -> void:
		var p: Vector3 = z.transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		var d := V(p.x - C.WHEEL.x, p.z - C.WHEEL.y)
		if absf(p.y - Up.Y) > 1.2 or d.length() > 9.0 or d.length() < 0.8:
			st["on"] = false
			return
		var a := d.angle()
		if not bool(st["on"]):
			st["on"] = true
			st["a"] = a
			st["sum"] = 0.0
			st["spoke"] = 0
			return
		var da := wrapf(a - float(st["a"]), -PI, PI)
		st["a"] = a
		if absf(da) > 0.6:      # (carried there, and not walked)
			st["sum"] = 0.0
			return
		st["sum"] = float(st["sum"]) + da
		var n := int(floorf(-float(st["sum"]) / (TAU / 8.0)))
		if n > int(st["spoke"]):
			st["spoke"] = n
			if n < 8:
				host.call("sound", "tick", z.transform * W(C.WHEEL.x, Up.Y, C.WHEEL.y), 0.25 + 0.05 * n)
		if float(st["sum"]) <= -TAU:
			st["sum"] = 0.0
			st["spoke"] = 0
			host.call("sound", "bell", z.transform * W(0, 14.0, -50.0), 0.8)
			if not bool(host.call("has", "wheel.round")):
				host.call("set_flag", "wheel.round")
				host.call("toast", "Once round, with the left hand to it", "In the temple somebody strikes a bowl, once. One would like to know how he saw it from there.", 6.0)
		elif float(st["sum"]) >= TAU:
			st["sum"] = 0.0
			st["spoke"] = 0
			if not bool(host.call("has", "wheel.sunwise")):
				host.call("set_flag", "wheel.sunwise")
				host.call("toast", "Once round, with the sun", "When one looks back, the way one has gone has been swept. There is nobody in the court.", 6.0))

extends RefCounted
## THE HOUSE'S GRADE (2026-12-23): the last thing done to a frame, as a table of colours (Environment.adjustment_color_correction).
## The Eternian law is no red anywhere, and a bronze under an amber lamp breaks it by itself: brass times lamp times wall is rust.
## So: a hue between red and amber is turned to gold; a dark that has lost all its blue gets some back (AgX leaves none); a shadow
## leans a hair to the cold. Whatever is already gold, green, white or blue is left alone. Off: --fx-off=sn_grade.
##
## Display-referred (after the tone curve, sRGB 0..1), so its effect on a picture already taken can be seen without a render: the same
## function stands in tools/grade_preview.py.

const N := 40
const T0 := 0.37          # where pure red goes on the way from red (0) to yellow (1)
const T1 := 0.56          # from here on a hue is gold enough
const DARK := 0.80        # the most colour a dark may have, and
const LIGHT := 0.97       # a light
const COOL := 0.006


static func turn(r: float, g: float, b: float) -> Vector3:
	var l0 := 0.2126 * r + 0.7152 * g + 0.0722 * b
	if r > g and r > b:
		var lo := minf(g, b)
		var d := r - lo
		if g >= b:
			var t := (g - b) / maxf(d, 1e-6)
			if t < T1:
				g = b + d * (T0 + (T1 - T0) * t / T1)
		else:                                  # (toward crimson: the less, the bluer it is already)
			var w := 1.0 - smoothstep(0.0, 0.6, (b - g) / maxf(d, 1e-6))
			b = lerpf(b, lo, w)
			g += d * T0 * w
		var k := pow(clampf(l0 / maxf(0.2126 * r + 0.7152 * g + 0.0722 * b, 1e-5), 0.0, 1.0), 0.6)
		r *= k
		g *= k
		b *= k
	var v := maxf(r, maxf(g, b))
	if v > 1e-5:
		var s := (v - minf(r, minf(g, b))) / v
		var cap := lerpf(DARK, LIGHT, smoothstep(0.10, 0.65, v))
		if s > cap * 0.8:
			var q := (cap * 0.8 + cap * 0.2 * (1.0 - exp(-(s - cap * 0.8) / (cap * 0.2)))) / s
			r = v - (v - r) * q
			g = v - (v - g) * q
			b = v - (v - b) * q
	var sh := pow(1.0 - v, 4.0) * COOL
	return Vector3(r, g + sh * 0.35, b + sh)


## the table: a texel stands for the colour at its own middle (the engine samples it without the half-texel step)
static func lut() -> ImageTexture3D:
	var im: Array[Image] = []
	for z in N:
		var px := PackedByteArray()
		px.resize(N * N * 3)
		var i := 0
		for y in N:
			for x in N:
				var c := turn((x + 0.5) / N, (y + 0.5) / N, (z + 0.5) / N)
				px[i] = clampi(roundi(c.x * 255.0), 0, 255)
				px[i + 1] = clampi(roundi(c.y * 255.0), 0, 255)
				px[i + 2] = clampi(roundi(c.z * 255.0), 0, 255)
				i += 3
		im.append(Image.create_from_data(N, N, false, Image.FORMAT_RGB8, px))
	var t := ImageTexture3D.new()
	t.create(Image.FORMAT_RGB8, N, N, N, false, im)
	return t

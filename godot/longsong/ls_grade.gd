extends RefCounted
## THIS HOUSE'S GRADE: the last thing done to a frame, as a table of colours (Environment.adjustment_color_correction), in place of the Sanctum's
## (sanctum/sn_grade.gd), whose law is that nothing is red. Here lacquer and limewash are, and saffron has to stay apart from both: so a hue near red is turned back to
## red (the tone curve pulls it to orange), what is amber is left, a dark amber gives up some of its colour (lamplight on lime is mud otherwise), white stays white,
## and a shadow leans a very little to the cold. Display-referred. Off: --fx-off=sn_grade. (After black_ninth/bn_grade.gd.)

const N := 40
const AMBER := 0.42       # from here on (0 red, 1 yellow) a hue is left alone: saffron is about 0.6, terracotta 0.45, lacquer 0.1
const COOL := 0.010


static func turn(r: float, g: float, b: float, amber := AMBER) -> Vector3:
	var v := maxf(r, maxf(g, b))
	if v < 1e-5:
		return Vector3(0.0, 0.0, COOL)
	var lo := minf(r, minf(g, b))
	if r > g and g >= b:
		var d := r - lo
		var t := (g - b) / maxf(d, 1e-6)
		if t < amber:
			var s := t / amber
			g = b + d * t * pow(s * s * (3.0 - 2.0 * s), 0.6)
		var sat := d / v
		var cap := lerpf(lerpf(0.94, 0.68, smoothstep(0.25, 0.6, t)), 0.97, smoothstep(0.10, 0.62, v))      # (the darker an amber, the less of it)
		if sat > cap:
			var q := cap / sat
			g = v - (v - g) * q
			b = v - (v - b) * q
		elif sat < 0.30 and v > 0.45:      # (lime by lamplight is a warm white, not butter)
			var q := lerpf(1.0, 0.72, smoothstep(0.45, 0.8, v) * smoothstep(0.30, 0.12, sat))
			g = v - (v - g) * q
			b = v - (v - b) * q
	var sh := pow(1.0 - v, 4.0) * COOL
	return Vector3(r, g + sh * 0.35, b + sh)


static func lut(amber := AMBER) -> ImageTexture3D:
	var im: Array[Image] = []
	for z in N:
		var px := PackedByteArray()
		px.resize(N * N * 3)
		var i := 0
		for y in N:
			for x in N:
				var c := turn((x + 0.5) / N, (y + 0.5) / N, (z + 0.5) / N, amber)
				px[i] = clampi(roundi(c.x * 255.0), 0, 255)
				px[i + 1] = clampi(roundi(c.y * 255.0), 0, 255)
				px[i + 2] = clampi(roundi(c.z * 255.0), 0, 255)
				i += 3
		im.append(Image.create_from_data(N, N, false, Image.FORMAT_RGB8, px))
	var t := ImageTexture3D.new()
	t.create(Image.FORMAT_RGB8, N, N, N, false, im)
	return t

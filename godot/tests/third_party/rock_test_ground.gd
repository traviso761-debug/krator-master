extends RefCounted
## A made ground for the rock scatter's test and shots, answering the region's queries (krator/xa_region_ground.gd's names):
##   x < 70        low rolling ground (temperate; wet north of z = 0, dry south); a lake bowl at x -300..-150, z -100..100
##                 (level -2); a wet river strip along z = 200 (|dz| < 15, x < 60); a trail along x = -50
##   x 70..90      a talus apron, grade 0.9 (up 0.74: between the face line and gentle ground on the drawn world's shift)
##   x 90..100     a face, grade 2.5 (up 0.37)
##   x > 100       a cold plateau at 43 m with gaussian knobs (crests) every 120 m
## Rock colour: grey granite low, dark basalt on the plateau, warm sandstone south of z = -200.
## Also the station sampler's calls (terrain_h, water_h, slope, ...) for the landform pass (phase A).

var biome_id := "nhighlands"
var station_id := "test"
var landform_kind := "crag"
var core_box := Vector4(-40.0, -40.0, 40.0, 40.0)


func height_at(x: float, z: float) -> float:
	var h := 2.0 * sin(x / 80.0) * cos(z / 70.0)
	if x >= 70.0:
		h += 18.0 * clampf((x - 70.0) / 20.0, 0.0, 1.0)
	if x >= 90.0:
		h += 25.0 * clampf((x - 90.0) / 10.0, 0.0, 1.0)
	if x > 130.0:
		var kx := fposmod(x - 130.0, 120.0) - 60.0
		var kz := fposmod(z, 120.0) - 60.0
		h += 6.0 * exp(-(kx * kx + kz * kz) / 450.0)
	if x > -300.0 and x < -150.0 and absf(z) < 100.0:
		var bx := (x + 225.0) / 75.0
		var bz := z / 100.0
		h -= 5.0 * maxf(0.0, 1.0 - bx * bx - bz * bz)
	return h


func wet_at(x: float, z: float, _lt: Variant = null, _s := true) -> float:
	return 1.0 if absf(z - 200.0) < 15.0 and x < 60.0 else 0.0


func lake_at(x: float, z: float) -> Dictionary:
	if x > -300.0 and x < -150.0 and absf(z) < 100.0 and height_at(x, z) < -2.0:
		return {"level": -2.0}
	return {}


func clim_at(x: float, z: float) -> Vector3:
	return Vector3(1100.0 if z > 0.0 else 450.0, 8.0 - height_at(x, z) * 0.2, 0.5)


func bed_at(_x: float, _z: float) -> Vector2:
	return Vector2(0.10, 0.05)


func rock_colour_at(x: float, z: float, _cl: Vector3) -> Color:
	if x > 95.0:
		return Color(0.24, 0.24, 0.26)
	if z < -200.0:
		return Color(0.66, 0.54, 0.42)
	return Color(0.50, 0.50, 0.49)


func trail_near(x: float, z: float) -> Vector2:
	# two trails: along x = -50 on the low ground, and along z = -40 across the talus apron (x 60..95), where rocks are sure to fall
	var d := absf(x + 50.0)
	if x >= 60.0 and x <= 95.0:
		d = minf(d, absf(z + 40.0))
	return Vector2(d, 0.0) if d < 30.0 else Vector2(INF, 0.0)


# ---- the station sampler's calls (krator/biome_testbed_landforms.gd)
func terrain_h(x: float, z: float) -> float:
	return height_at(x, z)


func water_h(x: float, z: float) -> float:
	var L := lake_at(x, z)
	return float(L["level"]) if not L.is_empty() else -1000.0


func terrain_normal(x: float, z: float, e: float) -> Vector3:
	return Vector3(height_at(x - e, z) - height_at(x + e, z), 2.0 * e, height_at(x, z - e) - height_at(x, z + e)).normalized()


func slope(x: float, z: float) -> float:
	return 1.0 - terrain_normal(x, z, 1.5).y


func shore_moisture(x: float, z: float) -> float:
	return wet_at(x, z) * 0.5


func ground_color_linear(_x: float, _z: float) -> Color:
	return Color(0.32, 0.30, 0.22).srgb_to_linear()

extends RefCounted
## Builds the Lush Mountain-Crown Cosmo-Canyon Landscape for Godot-Native Skywatch,
## anchored directly on Skywatch's Scale Model 5.1 Summit High Point (`px = 772.4, py = 468.0`, `+3,817.3 m` ASL):
## - Exact 29x29 (`56 x 56 km`) Scale Model 5.1 Catmull-Rom regional terrain falling away on all sides (100% negative horizon!)
## - Central stepped Crag-Spire ("The Celestial Spire", rising +90 m above summit crown) + 7 radial Minaret Pinnacles
## - Walk-under 3D Natural Stone Arch spanning the artesian spring-fed Emerald Stream
## - 5 Cascading Parabolic Waterfalls (`water_fall.gdshader` + `water_plunge.gdshader` + spray mist)
## - Lush summit-oasis cedar/blossoming cherry groves, terrace cypresses, hanging ferns & meadow grass.

const WATER_STILL_SHADER := preload("res://shaders/water_still.gdshader")
const WATER_FALL_SHADER := preload("res://shaders/water_fall.gdshader")
const WATER_PLUNGE_SHADER := preload("res://shaders/water_plunge.gdshader")
const FOLIAGE_SHADER := preload("res://shaders/foliage.gdshader")
const BARK_SHADER := preload("res://shaders/bark.gdshader")
const GRASS_SHADER := preload("res://shaders/grass_sward.gdshader")

# Exact Scale Model 5.1 29x29 regional elevation grid (`28-sw-model.js`, decimetres above 3,745.5 m datum;
# rx0=762, ry0=456, cell=2,000 m; peak = +718 dm = +3,817.3 m ASL at px=772, py=468!)
const REG_RX0 := 762.0
const REG_RY0 := 456.0
const REG_NX := 29
const REG_NY := 29
const REG_CELL := 2000.0
const SITE_PX_X := 772.4
const SITE_PX_Y := 468.0
const PEAK_DM := 718.0 # +71.8 m above 3,745.5 m = +3,817.3 m ASL!

const REG_DM := [
	-24079,-23559,-22313,-20249,-16513,-12895,-9395,-6662,-5434,-4381,-3772,-3225,-2814,-2471,-2254,-2110,-2101,-2232,-2629,-3153,-3903,-5362,-8175,-11929,-17516,-21789,-23473,-24788,-25366,
	-20574,-20361,-19557,-17823,-14156,-10768,-7891,-5633,-4643,-3790,-3239,-2742,-2353,-2042,-1870,-1775,-1825,-2006,-2439,-2977,-3718,-5023,-7430,-10895,-16436,-20849,-23035,-24688,-25285,
	-16983,-17037,-16554,-15059,-11685,-8699,-6536,-4806,-3961,-3221,-2706,-2245,-1888,-1613,-1486,-1446,-1572,-1811,-2281,-2832,-3550,-4675,-6586,-9698,-15167,-19734,-22520,-24585,-25194,
	-12037,-12376,-12376,-11504,-9178,-7046,-5393,-4052,-3325,-2679,-2195,-1771,-1455,-1229,-1175,-1211,-1428,-1739,-2232,-2787,-3465,-4463,-6071,-8998,-14499,-19183,-22249,-24503,-25127,
	-6848,-7313,-7742,-7584,-6536,-5425,-4269,-3302,-2697,-2141,-1690,-1301,-1030,-858,-877,-998,-1306,-1690,-2209,-2769,-3401,-4278,-5633,-8406,-13966,-18758,-22033,-24431,-25059,
	-4955,-5244,-5493,-5389,-4774,-4083,-3297,-2611,-2105,-1631,-1224,-886,-678,-574,-669,-854,-1202,-1617,-2150,-2715,-3338,-4183,-5447,-8171,-13745,-18559,-21861,-24286,-24950,
	-3632,-3718,-3704,-3550,-3198,-2810,-2363,-1929,-1518,-1125,-764,-479,-339,-312,-484,-727,-1102,-1536,-2082,-2652,-3279,-4106,-5325,-8017,-13595,-18410,-21694,-24124,-24837,
	-2837,-2837,-2751,-2593,-2322,-2024,-1685,-1346,-1012,-687,-393,-176,-104,-131,-348,-619,-994,-1423,-1951,-2521,-3162,-4002,-5235,-7895,-13356,-18117,-21482,-23979,-24747,
	-2105,-2078,-1988,-1839,-1608,-1355,-1066,-786,-520,-267,-45,104,108,27,-222,-515,-881,-1297,-1807,-2372,-3026,-3889,-5149,-7778,-13090,-17787,-21251,-23839,-24661,
	-1504,-1468,-1382,-1256,-1066,-858,-615,-371,-136,72,235,320,275,149,-122,-425,-782,-1184,-1685,-2236,-2891,-3736,-4955,-7417,-12317,-16875,-20741,-23636,-24576,
	-926,-890,-813,-709,-569,-407,-199,13,221,393,497,528,429,262,-27,-335,-682,-1075,-1563,-2110,-2755,-3573,-4729,-6992,-11427,-15827,-20158,-23410,-24494,
	-578,-547,-488,-411,-303,-167,9,194,388,542,623,632,515,334,40,-267,-610,-994,-1464,-1988,-2615,-3388,-4445,-6400,-10131,-14273,-19232,-22977,-24282,
	-289,-262,-222,-172,-86,18,167,325,510,650,718,713,582,393,104,-208,-542,-917,-1364,-1866,-2475,-3198,-4147,-5773,-8740,-12597,-18216,-22484,-24034,
	-280,-244,-213,-167,-104,-14,131,280,442,569,623,618,492,320,63,-217,-533,-881,-1288,-1753,-2335,-3017,-3898,-5298,-7710,-11184,-16753,-21183,-23315,
	-344,-298,-267,-226,-181,-100,45,189,329,438,488,478,366,217,0,-244,-542,-858,-1215,-1640,-2195,-2837,-3668,-4860,-6771,-9833,-15181,-19679,-22480,
	-687,-601,-533,-461,-398,-303,-172,-41,81,180,239,253,176,76,-82,-267,-502,-764,-1075,-1455,-1965,-2557,-3306,-4318,-5845,-8410,-13026,-17353,-21111,
	-1093,-967,-849,-741,-646,-542,-420,-303,-199,-109,-36,4,-23,-73,-163,-280,-452,-655,-917,-1251,-1717,-2250,-2914,-3749,-4923,-6960,-10723,-14824,-19612,
	-1667,-1464,-1297,-1143,-1026,-908,-800,-691,-587,-475,-357,-267,-226,-217,-249,-307,-411,-547,-759,-1048,-1482,-1983,-2615,-3365,-4345,-6111,-9427,-13415,-18754,
	-2277,-1997,-1771,-1577,-1432,-1306,-1211,-1107,-994,-863,-691,-542,-434,-357,-339,-339,-366,-443,-601,-845,-1251,-1726,-2340,-3026,-3862,-5416,-8392,-12299,-18058,
	-3758,-3085,-2701,-2367,-2132,-1924,-1766,-1622,-1495,-1337,-1125,-926,-750,-596,-506,-434,-402,-420,-538,-732,-1071,-1486,-2042,-2670,-3433,-4829,-7489,-11206,-17055,
	-5470,-4323,-3745,-3252,-2905,-2602,-2367,-2164,-2015,-1834,-1586,-1337,-1093,-867,-691,-547,-456,-425,-497,-637,-904,-1251,-1739,-2304,-3013,-4273,-6613,-10122,-15971,
	-9815,-8180,-7254,-6342,-5452,-4671,-4079,-3559,-3171,-2760,-2313,-1893,-1527,-1193,-931,-700,-542,-443,-466,-551,-773,-1066,-1500,-2006,-2652,-3713,-5601,-8817,-14698,
	-14869,-12737,-11414,-10014,-8469,-7110,-6084,-5181,-4494,-3803,-3108,-2480,-1983,-1536,-1179,-863,-633,-470,-434,-470,-646,-890,-1279,-1726,-2304,-3153,-4553,-7457,-13379,
	-18898,-17358,-16342,-15149,-13663,-12335,-11306,-10149,-8763,-7304,-5700,-4264,-3126,-2177,-1577,-1071,-741,-488,-371,-344,-475,-682,-1035,-1450,-1992,-2742,-3898,-6500,-11988,
	-22651,-22001,-21468,-20682,-19445,-18320,-17399,-16021,-13835,-11468,-8785,-6369,-4454,-2900,-2015,-1288,-854,-502,-298,-199,-289,-461,-786,-1179,-1694,-2367,-3352,-5651,-10578,
	-24070,-23735,-23428,-22940,-22132,-21391,-20759,-19752,-18062,-16030,-13361,-10502,-7277,-4607,-2954,-1671,-1089,-615,-344,-172,-190,-294,-565,-899,-1364,-1961,-2801,-4747,-8916,
	-24847,-24666,-24508,-24291,-23970,-23663,-23370,-22891,-22064,-20700,-18352,-15185,-10515,-6581,-4025,-2101,-1355,-759,-425,-181,-113,-140,-344,-619,-1035,-1545,-2245,-3830,-7182,
	-25334,-25221,-25131,-25014,-24847,-24670,-24472,-24146,-23604,-22633,-20894,-17977,-12900,-8442,-5122,-2629,-1680,-944,-601,-335,-213,-185,-325,-547,-922,-1387,-2010,-3447,-6513,
	-25741,-25669,-25623,-25560,-25452,-25321,-25149,-24883,-24454,-23803,-22746,-20235,-15050,-10267,-6229,-3189,-2024,-1138,-800,-524,-362,-285,-362,-529,-877,-1297,-1857,-3212,-6147
]

var spurs: Array = [] # [{xz: Vector2, top_y: float, radius: float}]
var _near_nx: int = 270
var _near_nz: int = 270
var _near_half: float = 540.0
var _near_step: float = 4.0
var _near_h: PackedFloat32Array = PackedFloat32Array()

var stats: Dictionary = {
	"terrain_chunks": 0,
	"water_bodies": 0,
	"waterfalls": 0,
	"tree_instances": 0,
	"shrub_instances": 0,
	"grass_clumps": 0,
}


func configure_spurs(minaret_specs: Array) -> void:
	spurs.clear()
	for ms_v: Variant in minaret_specs:
		var ms: Dictionary = ms_v as Dictionary
		spurs.append({
			"xz": ms["spur_xz"] as Vector2,
			"top_y": float(ms["base_y"]),
			"radius": 9.8,
		})


static func _crm(p0: float, p1: float, p2: float, p3: float, t: float) -> float:
	var t2: float = t * t
	var t3: float = t2 * t
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)


static func _reg_at(ix: int, iy: int) -> float:
	var cx: int = clampi(ix, 0, REG_NX - 1)
	var cy: int = clampi(iy, 0, REG_NY - 1)
	return (float(REG_DM[cy * REG_NX + cx]) - PEAK_DM) * 0.1


static func scale_model_rel_y(x: float, z: float) -> float:
	var fx: float = (SITE_PX_X - REG_RX0) + x / REG_CELL
	var fy: float = (SITE_PX_Y - REG_RY0) + z / REG_CELL
	var ix: int = int(floorf(fx))
	var iy: int = int(floorf(fy))
	var tx: float = fx - float(ix)
	var ty: float = fy - float(iy)
	var r0: float = _crm(_reg_at(ix - 1, iy - 1), _reg_at(ix, iy - 1), _reg_at(ix + 1, iy - 1), _reg_at(ix + 2, iy - 1), tx)
	var r1: float = _crm(_reg_at(ix - 1, iy),     _reg_at(ix, iy),     _reg_at(ix + 1, iy),     _reg_at(ix + 2, iy),     tx)
	var r2: float = _crm(_reg_at(ix - 1, iy + 1), _reg_at(ix, iy + 1), _reg_at(ix + 1, iy + 1), _reg_at(ix + 2, iy + 1), tx)
	var r3: float = _crm(_reg_at(ix - 1, iy + 2), _reg_at(ix, iy + 2), _reg_at(ix + 1, iy + 2), _reg_at(ix + 2, iy + 2), tx)
	return minf(0.0, _crm(r0, r1, r2, r3, ty))


static func _hash2(x: float, z: float) -> float:
	return fposmod(sin(x * 127.1 + z * 311.7) * 43758.5453123, 1.0)


static func _vnoise(x: float, z: float) -> float:
	var ix: float = floorf(x)
	var iz: float = floorf(z)
	var fx: float = x - ix
	var fz: float = z - iz
	var ux: float = fx * fx * (3.0 - 2.0 * fx)
	var uz: float = fz * fz * (3.0 - 2.0 * fz)
	var a: float = _hash2(ix, iz)
	var b: float = _hash2(ix + 1.0, iz)
	var c: float = _hash2(ix, iz + 1.0)
	var d: float = _hash2(ix + 1.0, iz + 1.0)
	return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uz)


static func _fbm(x: float, z: float) -> float:
	var v: float = 0.0
	var amp: float = 0.5
	var px: float = x
	var pz: float = z
	for _i: int in 4:
		v += amp * _vnoise(px, pz)
		px = px * 2.03 + 17.1
		pz = pz * 2.03 + 31.7
		amp *= 0.5
	return v


static func river_center_z(x: float) -> float:
	return 126.0 + sin(x * 0.015) * 16.0 + cos(x * 0.007) * 7.0


## the northern frontier trail as it goes from the north-west gate: over the stream by a bridge, and west of the outcrop at (-112, 50)
const N_TRAIL: Array[Vector2] = [Vector2(-72.0, 142.0), Vector2(-93.0, 141.5), Vector2(-93.0, 92.5), Vector2(-105.0, 83.5), Vector2(-132.0, 56.0), Vector2(-136.0, 44.0)]
const N_BRIDGE_X := -93.0
const N_BRIDGE_HALF_M := 4.2                # (half the deck, its parapets with it: two wagons pass, each with one who walks by it)
const N_BRIDGE_Y := 3.2                     # its deck's top, level from z 104 to 130, and a ramp at each end:
const N_BRIDGE_Z: Array[float] = [97.0, 104.0, 130.0, 137.0]


## how much of the ground at (x, z) is the trail's worn track (0..1)
static func trail_mask_at(x: float, z: float) -> float:
	if x < -146.0 or x > -64.0 or z < 34.0 or z > 152.0:
		return 0.0
	var p := Vector2(x, z)
	var d: float = 99.0
	for i: int in N_TRAIL.size() - 1:
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, N_TRAIL[i], N_TRAIL[i + 1])))
	return 1.0 - smoothstep(2.0, 8.4, d)            # (a soft edge: the ground is coloured every 4 m, and a hard one comes out as teeth)


## the top of the trail's bridge at (x, z); far below everything where it is not. `ends`: the ground at its two ends
static func trail_bridge_y(x: float, z: float, ends: Vector2) -> float:
	if absf(x - N_BRIDGE_X) > N_BRIDGE_HALF_M or z < N_BRIDGE_Z[0] or z > N_BRIDGE_Z[3]:
		return -1.0e6
	if z < N_BRIDGE_Z[1]:
		return remap(z, N_BRIDGE_Z[0], N_BRIDGE_Z[1], ends.x, N_BRIDGE_Y)
	return minf(N_BRIDGE_Y, remap(z, N_BRIDGE_Z[2], N_BRIDGE_Z[3], N_BRIDGE_Y, ends.y))


static func river_water_y(x: float) -> float:
	return 0.75 if x <= 174.0 else lerpf(0.75, -14.15, clampf((x - 174.0) / 14.0, 0.0, 1.0))


static func highway_center_x(z: float) -> float:
	if z <= 344.0:
		return 0.0
	var dz: float = z - 344.0
	return sin(dz * 0.017) * 24.0 + (1.0 - cos(dz * 0.0085)) * 10.0


static func highway_elevation(z: float) -> float:
	if z <= 346.0:
		return 2.8
	return lerpf(2.8, -8.6, smoothstep(346.0, 532.0, z))


const MESA_TOP_Y := 28.0
const TOWER_KNOLL_Y := 31.15


static func mesa_rim_radius_at_angle(ang: float) -> float:
	var south_tuck: float = pow(maxf(0.0, sin(ang)), 1.6) * 11.5
	var lobes: float = 2.8 * cos(ang * 4.0) + 1.4 * cos(ang * 2.0) + 1.1 * sin(ang * 5.0 - 0.4)
	return 64.5 - south_tuck + lobes


static func mesa_rim_radius_at_az_deg(az_deg: float) -> float:
	var ar: float = deg_to_rad(az_deg)
	return mesa_rim_radius_at_angle(atan2(-cos(ar), sin(ar)))


func raw_height_at(x: float, z: float) -> float:
	var r0: float = Vector2(x, z).length()
	# Exact Scale Model 5.1 summit dome: 0.0 m at (0,0) (+3,817.3 m ASL), sloping strictly DOWNWARD in all directions!
	var sm_y: float = scale_model_rel_y(x, z)
	if r0 > 2400.0:
		var att_far: float = 1.0 - clampf((r0 - 6000.0) / 14000.0, 0.0, 1.0)
		var nr_far: float = (_fbm(x * 0.0014, z * 0.0014) - 0.5) * 14.0 * att_far
		return sm_y + nr_far

	var n1: float = _fbm(x * 0.008, z * 0.008)
	var n2: float = _fbm(x * 0.032 + 9.4, z * 0.032 - 4.2)

	# Crown bench (r < 210 m holds lush artesian spring oasis bench ~ +2..+4 m, then falls away smoothly onto Scale Model 5.1 slopes!)
	var crown_w: float = 1.0 - smoothstep(155.0, 395.0, r0)
	var drop_skirt: float = -smoothstep(168.0, 540.0, r0) * 34.0
	var h: float = lerpf(sm_y + drop_skirt + (n1 - 0.5) * 6.5, 3.2 + (n1 - 0.5) * 2.4 + (n2 - 0.5) * 0.9, crown_w)

	# Flat arrival Pilgrim Forecourt & Sunken Hearth Plaza at the south foot of the Mesa (`z = +76..+108, |x| < 34`)
	var fc_dx: float = absf(x) / 34.0
	var fc_dz: float = absf(z - 92.0) / 17.0
	var fc_d: float = maxf(fc_dx, fc_dz)
	if fc_d < 1.32:
		var fc_w: float = 1.0 - smoothstep(0.82, 1.32, fc_d)
		h = lerpf(h, 4.5, fc_w)

	# Broad Natural Stepped Cosmo-Canyon Red-Rock Mesa (`~136 m x 120 m` plateau at `y = +28.0 m`)!
	# Accommodates ALL 4 Priory Outbuildings + gardens + telescopes on real natural mesa ground (ZERO cake-stand overhangs!),
	# with a gentle `+3.15 m` central rock crown (`R = 25 m`) supporting the Unified Observatory Tower!
	var ang_m: float = atan2(z, x)
	var r_rim: float = mesa_rim_radius_at_angle(ang_m)
	var r_foot: float = r_rim + 20.5 + 2.2 * sin(ang_m * 7.0 + 0.8)
	if r0 < r_foot:
		var t_cliff: float = 1.0 - smoothstep(r_rim - 1.4, r_foot, r0)
		var cliff_ledge: float = pow(t_cliff, 0.76) + 0.035 * sin(t_cliff * PI * 3.0) * (1.0 - t_cliff)
		var mesa_y: float = lerpf(h, MESA_TOP_Y, clampf(cliff_ledge, 0.0, 1.0))
		if r0 <= r_rim - 1.4:
			mesa_y = MESA_TOP_Y
		# Central natural rock crown (`R <= 26.5 m -> y = 31.15 m`) beneath the Grand Orrery Rotunda & Observatory Tower!
		if r0 < 27.2:
			var t_knoll: float = 1.0 - smoothstep(21.8, 26.8, r0)
			mesa_y = maxf(mesa_y, lerpf(MESA_TOP_Y, TOWER_KNOLL_Y, t_knoll))
		# Rock-Cut Southern Slot-Canyon Stair-Cleft (`|x| < 6.8, z = 50.0..85.5`) carved directly into the southern sandstone cliff!
		if z > 49.5 and z < 86.0 and absf(x) < 7.2:
			var cleft_w: float = 1.0 - smoothstep(4.1, 7.0, absf(x))
			var stair_bed_y: float = lerpf(MESA_TOP_Y, 4.5, clampf((z - 50.5) / 34.0, 0.0, 1.0)) - 0.35
			mesa_y = lerpf(mesa_y, stair_bed_y, cleft_w)
		# Rock-Cut Stepped Hillside Terrace Benches (`x = -33.2..-6.8` West & `x = +6.8..+33.2` East, `z = 50.2..83.5`)
		if z > 50.0 and z < 84.0 and x > -33.8 and x < -6.4:
			var tb_wx: float = 1.0 - smoothstep(12.2, 13.8, absf(x + 20.1))
			var tb_wz: float = smoothstep(50.0, 51.0, z) * (1.0 - smoothstep(82.5, 84.0, z))
			var bench_cap_y: float = 10.65 if z >= 62.4 else 18.35
			if x > -11.2 and z < 66.2:
				bench_cap_y = minf(bench_cap_y if z >= 65.4 else 28.0, lerpf(MESA_TOP_Y, 18.4, clampf((z - 50.2) / 15.4, 0.0, 1.0)) - 0.55)
			mesa_y = lerpf(mesa_y, minf(mesa_y, bench_cap_y), tb_wx * tb_wz)
		if z > 50.0 and z < 84.0 and x > 6.4 and x < 33.8:
			var tb_ex: float = 1.0 - smoothstep(12.2, 13.8, absf(x - 20.1))
			var tb_ez: float = smoothstep(50.0, 51.0, z) * (1.0 - smoothstep(82.5, 84.0, z))
			var e_cap_y: float = 10.65 if z >= 62.4 else 18.35
			if x < 11.2 and z < 66.2:
				e_cap_y = minf(e_cap_y if z >= 65.4 else 28.0, lerpf(MESA_TOP_Y, 18.4, clampf((z - 50.2) / 15.4, 0.0, 1.0)) - 0.55)
			mesa_y = lerpf(mesa_y, minf(mesa_y, e_cap_y), tb_ex * tb_ez)
		h = maxf(h, mesa_y)

	# Ground-Level East Forecourt Print Shop Apron (`x = +10.2..+32.2, z = +69.6..+85.5 -> y = 4.52 m`), keeping `z < 69.5` cliff rock behind intact!
	var ep_wx: float = smoothstep(9.8, 11.4, x) * (1.0 - smoothstep(31.0, 32.8, x))
	var ep_wz: float = smoothstep(69.2, 70.4, z) * (1.0 - smoothstep(82.8, 86.5, z))
	var ep_w: float = ep_wx * ep_wz
	if ep_w > 0.001:
		h = lerpf(h, 4.52, ep_w)

	# Expanded Fully-Walled Town Bench (`Karavan-Peṭ`, `x = -108..+108, z = +168..+336`, level at `y = +2.8 m`)
	var tw_dx: float = absf(x) / 120.0
	var tw_dz: float = absf(z - 252.0) / 94.0
	var tw_d: float = maxf(tw_dx, tw_dz)
	if tw_d < 1.18:
		var tw_w: float = 1.0 - smoothstep(0.95, 1.18, tw_d)
		h = lerpf(h, 2.8, tw_w)

	# Northern Mesa-Approach Curtain Wall Footings (`x = ±48.0, z = 54..168`), NW Cedar Camp & Silent Cairn Meadow (`x = -196..-66, z = 136..176`)
	var d_curtain_x: float = absf(absf(x) - 48.0)
	if d_curtain_x < 12.5 and z >= 52.0 and z <= 169.0:
		var cw_w: float = 1.0 - smoothstep(6.8, 12.5, d_curtain_x)
		var target_cy: float = 2.8
		if z < 158.0 and z >= 101.0:
			target_cy = lerpf(1.65, 2.8, smoothstep(152.0, 158.0, z))
		elif z < 101.0 and z >= 93.0:
			target_cy = lerpf(4.5, 1.65, smoothstep(93.0, 101.0, z))
		elif z < 93.0:
			target_cy = maxf(h, 4.5)
		h = lerpf(h, target_cy, cw_w)
	if absf(x + 78.0) < 18.0 and z >= 134.0 and z <= 170.0:
		var nwg_w: float = 1.0 - smoothstep(11.5, 18.0, absf(x + 78.0))
		var nwg_y: float = lerpf(2.55, 2.8, smoothstep(142.0, 165.0, z))
		h = lerpf(h, nwg_y, nwg_w)
	# NW *Silent Cairn Meadow* (`x = -194..-118, z = 138..176`, level at `y = +2.50 m` overlooking the Emerald Stream!)
	var sm_dx: float = absf(x + 156.0) / 40.0
	var sm_dz: float = absf(z - 157.0) / 21.0
	var sm_d: float = maxf(sm_dx, sm_dz)
	if sm_d < 1.22:
		h = lerpf(h, 2.50, 1.0 - smoothstep(0.90, 1.22, sm_d))
	# Connecting Truce Trail between NW Cedar Camp (`x = -86, z = 152`) & Silent Moot Witness Pavilion (`x = -124, z = 156`)
	if x >= -126.0 and x <= -84.0 and absf(z - 154.0) < 10.5:
		var tr_w: float = 1.0 - smoothstep(5.5, 10.5, absf(z - 154.0))
		h = lerpf(h, lerpf(2.50, 2.60, clampf((x + 124.0) / 38.0, 0.0, 1.0)), tr_w)

	# Outlying West Agricultural Terrace (`x = -248..-120, z = 184..338`, level at `y = +2.2 m` + Windmill Knoll at `(-166, 204)`)
	var wf_dx: float = absf(x + 184.0) / 64.0
	var wf_dz: float = absf(z - 261.0) / 77.0
	var wf_d: float = maxf(wf_dx, wf_dz)
	if wf_d < 1.18:
		var wf_w: float = 1.0 - smoothstep(0.92, 1.18, wf_d)
		h = lerpf(h, 2.2, wf_w)
	var d_wm_w: float = Vector2(x + 166.0, z - 204.0).length()
	if d_wm_w < 17.5:
		h = lerpf(h, 2.8, 1.0 - smoothstep(10.0, 17.5, d_wm_w))
	if x >= -128.0 and x <= -106.0 and absf(z - 276.0) < 14.0:
		var rw_t: float = clampf((-x - 110.0) / 16.0, 0.0, 1.0)
		var rw_w: float = 1.0 - smoothstep(7.5, 14.0, absf(z - 276.0))
		h = lerpf(h, lerpf(2.8, 2.2, rw_t), rw_w)

	# Outlying East Agricultural Terrace (`x = +120..+248, z = 180..338`, level at `y = +2.0 m`)
	var ef_dx: float = absf(x - 184.0) / 64.0
	var ef_dz: float = absf(z - 259.0) / 79.0
	var ef_d: float = maxf(ef_dx, ef_dz)
	if ef_d < 1.18:
		var ef_w: float = 1.0 - smoothstep(0.92, 1.18, ef_d)
		h = lerpf(h, 2.0, ef_w)
	if x >= 106.0 and x <= 128.0 and absf(z - 276.0) < 14.0:
		var re_t: float = clampf((x - 110.0) / 16.0, 0.0, 1.0)
		var re_w: float = 1.0 - smoothstep(7.5, 14.0, absf(z - 276.0))
		h = lerpf(h, lerpf(2.8, 2.0, re_t), re_w)

	# Southern Royal Jimjam Pass Highway (`z = 340..535`), South *Pēṭṭai* Caravan Kraal (`z = 346..372`) & Stepped Farm Benches
	if z >= 344.0 and z <= 536.0:
		var hx_s: float = highway_center_x(z)
		var hy_s: float = highway_elevation(z)
		# Upper South Farm Bench (`z = 350..412`, flanking both sides of the highway at `y = +1.2 m` with wide natural shoulder)
		var sf1_dx: float = absf(x - hx_s) / 142.0
		var sf1_dz: float = absf(z - 382.0) / 33.0
		var sf1_d: float = maxf(sf1_dx, sf1_dz)
		if sf1_d < 1.24:
			h = lerpf(h, 1.2, 1.0 - smoothstep(0.88, 1.24, sf1_d))
		# South Highway *Pēṭṭai* Caravan Kraal Bench (`z = 346..372, x = -48..+46`, level at `y = +2.20 m` right outside South Gate!)
		var kr_dx: float = absf(x - 0.0) / 48.0
		var kr_dz: float = absf(z - 359.0) / 13.5
		var kr_d: float = maxf(kr_dx, kr_dz)
		if kr_d < 1.22:
			h = lerpf(h, 2.20, 1.0 - smoothstep(0.88, 1.22, kr_d))
		# Lower South Farm Bench (`z = 404..458`, flanking both sides of the highway at `y = -1.2 m`)
		var sf2_dx: float = absf(x - hx_s) / 112.0
		var sf2_dz: float = absf(z - 431.0) / 28.0
		var sf2_d: float = maxf(sf2_dx, sf2_dz)
		if sf2_d < 1.24:
			h = lerpf(h, -1.2, 1.0 - smoothstep(0.88, 1.24, sf2_d))
		# Roadside Watchtower & Convoy Staging Apron at `z = 474`
		var d_wt_s: float = Vector2(x - (hx_s - 15.0), z - 474.0).length()
		if d_wt_s < 18.0:
			h = lerpf(h, highway_elevation(474.0), 1.0 - smoothstep(11.0, 18.0, d_wt_s))
		# Smoothly graded Royal Pass Highway causeway
		var d_hwy: float = absf(x - hx_s)
		if d_hwy < 16.5:
			var hw_w: float = 1.0 - smoothstep(8.2, 16.5, d_hwy)
			h = lerpf(h, hy_s, hw_w)

	# Smooth gentle approach ramp between Stream Bridge south end (z=142, y=4.2) and Natural Arch / North Town Gate (z=162, y=2.8)
	if absf(x) < 16.0 and z >= 140.0 and z <= 165.0:
		var rt_b: float = clampf((z - 142.0) / 20.0, 0.0, 1.0)
		var ramp_w: float = 1.0 - smoothstep(8.0, 16.0, absf(x))
		h = lerpf(h, lerpf(4.2, 2.8, rt_b), ramp_w)

	# 7 Outlying Rock Pinnacles (`spur_r = 114..118 m`) for the 7 Aligned Observation-Minarets!
	for sp_v: Variant in spurs:
		var sp: Dictionary = sp_v as Dictionary
		var sxz: Vector2 = sp["xz"] as Vector2
		var top_y: float = float(sp["top_y"])
		var rad: float = float(sp["radius"])
		var dv: Vector2 = Vector2(x - sxz.x, z - sxz.y)
		var d_sp: float = dv.length()
		var fang: float = atan2(dv.y, dv.x)
		var eff_r: float = rad * (1.0 + 0.08 * sin(fang * 6.0 + sxz.x * 0.1))
		if d_sp < eff_r * 2.35:
			var k_flat: float = 1.0 - smoothstep(eff_r * 0.78, eff_r * 1.95, d_sp)
			var pillar_y: float = lerpf(h, top_y, pow(k_flat, 0.72))
			if d_sp <= eff_r * 0.78:
				pillar_y = top_y
			h = maxf(h, pillar_y)

	# Gravity-Fed Hydrology:
	# 1. Mesa-Foot Contact-Spring Grotto & Stepwell Bench (`(38, 98)` at SE base of sandstone cliff, `y = +3.2 m`)
	var d_spring_kund: float = Vector2(x - 38.0, z - 98.5).length()
	if d_spring_kund < 10.5:
		h = lerpf(h, 3.2, 1.0 - smoothstep(6.8, 10.5, d_spring_kund))
	# Spring Pool & Connecting Brook (`x ~ 38, z = 107..134`) feeding downward into the Summit-Spring Stream!
	if absf(x - 38.0) < 9.5 and z > 105.5 and z < 136.0:
		var br_w: float = 1.0 - smoothstep(4.5, 9.5, absf(x - 38.0))
		h = lerpf(h, -1.15, br_w)

	# 2. Artesian Summit-Spring Stream across the southern valley bench (`z ~ 126 m, |x| < 182 m, y = +0.75 m`)
	var rz: float = river_center_z(x)
	var dr_river: float = absf(z - rz)
	if dr_river < 20.0 and x > -205.0 and x < 182.0 and r0 > 74.0:
		var rk: float = (1.0 - smoothstep(6.8, 18.5, dr_river)) * smoothstep(-205.0, -172.0, x)
		h = lerpf(h, -1.35, rk)

	# 3. Eastern Outer-Rim Gorge Drop (`x > 172 m` along `rz`): Stream spills naturally DOWNWARD off the mountain rim (`+0.7 m -> -15.5 m`)!
	if x > 170.0 and x < 235.0 and dr_river < 24.0:
		var gorge_t: float = smoothstep(173.0, 188.0, x)
		var gorge_w: float = 1.0 - smoothstep(8.0, 23.0, dr_river)
		h = lerpf(h, lerpf(-1.35, -16.2, gorge_t), gorge_w)

	return h


static func road_mask_at(x: float, z: float) -> float:
	var m: float = 0.0
	var r0: float = Vector2(x, z).length()
	# Mesa Crown (`y = +28 m`) Paved Cloister Ring, South Arrival Axis & Outbuilding Forecourts!
	if r0 < 58.0:
		# Central Cloister Ring Road encircling the Observatory Tower (`R = 23..33.5 m`)
		if r0 > 22.0 and r0 < 35.0:
			m = maxf(m, 1.0 - smoothstep(32.5, 35.0, r0))
		# South Arrival Avenue (`z = 22..54 m, |x| < 5.5 m`)
		if z > 22.0 and z < 55.0:
			m = maxf(m, 1.0 - smoothstep(4.6, 6.8, absf(x)))
		# East & West Residence Cloister Walks (`z ~ +8 m, |x| < 38 m`)
		if absf(x) < 38.5 and absf(z - 8.0) < 7.5:
			m = maxf(m, 1.0 - smoothstep(4.8, 7.2, absf(z - 8.0)))
		# NW Library & NE Sanctuary Diagonal Courts
		var d_lib_c: float = Vector2(x + 25.0, z + 23.0).length()
		m = maxf(m, 1.0 - smoothstep(9.0, 12.5, d_lib_c))
		var d_sanc_c: float = Vector2(x - 25.5, z + 22.5).length()
		m = maxf(m, 1.0 - smoothstep(9.0, 12.5, d_sanc_c))
		# North Chief Astronomer's Office Forecourt & Threshold (`z = -50.8..-30.5 m, |x| < 8.8 m`)
		if z > -51.4 and z < -30.0 and absf(x) < 10.0:
			var d_off: float = maxf(absf(x) - 8.5, maxf(-50.4 - z, z - -30.5))
			m = maxf(m, 1.0 - smoothstep(0.0, 1.8, maxf(0.0, d_off)))
	# Main North-South Processional, Bazaar & Royal Jimjam Pass Highway (`z = 52..536 m`!)
	if z > 52.0 and z < 536.0:
		var road_x: float = highway_center_x(z)
		var half_rw: float = 6.4 if (z > 164.0 and z < 338.0) else (5.4 if z >= 338.0 else 4.8)
		var dx: float = absf(x - road_x)
		m = maxf(m, 1.0 - smoothstep(half_rw, half_rw + 2.6, dx))
	# Gate-to-Gate East-West Farm & Caravan Avenue (`z = 276.0`, `x = -244..+244 m`)
	if absf(x) < 246.0 and absf(z - 276.0) < 7.2:
		var ew_hw: float = 4.8 if absf(x) < 110.0 else 4.0
		m = maxf(m, 1.0 - smoothstep(ew_hw, ew_hw + 2.2, absf(z - 276.0)))
	# Widened Walled Town Pomerium Ring Lanes (`x = ±96`, `z = 173` & `z = 329.5`) & Caravanserai Forecourt
	if z > 170.0 and z < 333.0 and absf(x) < 103.0:
		var d_pom_x: float = absf(absf(x) - 96.0)
		var d_pom_z: float = minf(absf(z - 173.0), absf(z - 329.5))
		var d_pom: float = minf(d_pom_x, d_pom_z)
		if absf(x) <= 99.5 and z >= 170.5 and z <= 332.0:
			m = maxf(m, (1.0 - smoothstep(2.8, 4.8, d_pom)) * 0.84)
	if x > 14.0 and x < 54.0 and z > 214.0 and z < 252.0:
		m = maxf(m, 0.85)
	# Outlying West & East Farmstead Spur Tracks (`x = ±164`, `z = 192..328`) + South Highway Kraal & Farm Tracks (`z = 346..438`)
	if z > 192.0 and z < 328.0:
		var d_fspur: float = minf(absf(x + 164.0), absf(x - 164.0))
		m = maxf(m, (1.0 - smoothstep(2.4, 4.2, d_fspur)) * 0.75)
	if z >= 346.0 and z <= 371.0 and absf(x) < 42.0:
		var d_kraal: float = maxf(absf(x) - 38.0, maxf(348.0 - z, z - 369.0))
		m = maxf(m, (1.0 - smoothstep(0.0, 3.2, maxf(0.0, d_kraal))) * 0.86)
	if z > 374.0 and z < 438.0:
		var hx_f: float = highway_center_x(z)
		if absf(x - hx_f) < 108.0:
			var d_sfspur: float = minf(absf(z - 384.0), absf(z - 430.0))
			m = maxf(m, (1.0 - smoothstep(2.4, 4.2, d_sfspur)) * 0.75)
	# Forecourt plaza stone paving (`z ~ 92 m`) + Vault Freight Forecourt + NW Priory Forest Gate & Silent Cairn Meadow Truce Apron!
	var d_fc: float = Vector2(x * 0.85, z - 91.5).length()
	m = maxf(m, 1.0 - smoothstep(20.0, 27.0, d_fc))
	if z > 76.0 and z < 101.5 and x > -33.0 and x < 2.0:
		var d_apron: float = maxf(maxf(-31.5 - x, x - 0.5), maxf(77.5 - z, z - 99.8))
		m = maxf(m, (1.0 - smoothstep(0.0, 2.4, maxf(0.0, d_apron))) * 0.95)
	if z > 76.0 and z < 101.5 and x > 4.0 and x < 32.8:
		var d_eapron: float = maxf(maxf(5.0 - x, x - 31.8), maxf(77.5 - z, z - 99.8))
		m = maxf(m, (1.0 - smoothstep(0.0, 2.4, maxf(0.0, d_eapron))) * 0.95)
	if z > 136.0 and z < 176.0 and absf(x + 72.0) < 6.4:
		m = maxf(m, (1.0 - smoothstep(3.8, 6.2, absf(x + 72.0))) * 0.88)
	if x > -146.0 and x < -70.0 and absf(z - 156.0) < 5.2:
		m = maxf(m, (1.0 - smoothstep(2.8, 5.0, absf(z - 156.0))) * 0.78)
	if x > -144.0 and x < -120.0 and z > 140.0 and z < 174.0:
		var d_moot: float = maxf(maxf(-142.0 - x, x - -122.0), maxf(142.0 - z, z - 172.0))
		m = maxf(m, (1.0 - smoothstep(0.0, 2.6, maxf(0.0, d_moot))) * 0.72)
	return clampf(m, 0.0, 1.0)


static func is_mesa_basement_portal_quad(cx_m: float, cz_m: float) -> bool:
	# 1. Ground-Level South Cliff-Foot Cart & Porter Freight Portal (`x = -24.5..-15.5 m, z = 68..84 m`, floor `y = +4.52 m`)
	if cx_m > -24.5 and cx_m < -15.5 and cz_m > 68.0 and cz_m < 84.0:
		return true
	# 2. Upper Mesa Cloister Basement Stairwell (`x = +24..+28 m, z = +20..+40 m`, descending from `y = +28.02 m` to `+16.52 m`)
	if cx_m > 24.0 and cx_m < 28.0 and cz_m > 20.0 and cz_m < 40.0:
		return true
	# 3. Ground-Level East Forecourt Print Shop Interior Cutout (`x = +11.6..+30.8 m, z = +70.2..+82.2 m`)
	if cx_m > 11.6 and cx_m < 30.8 and cz_m > 70.2 and cz_m < 82.2:
		return true
	return false


static func field_mask_at(x: float, z: float) -> float:
	if road_mask_at(x, z) > 0.16:
		return 0.0
	var f: float = 0.0
	# West & East Agricultural Terrace ploughed contour strips outside walled `jj_farm_field` plots
	if absf(x) > 124.0 and absf(x) < 246.0 and z > 186.0 and z < 332.0:
		var wx: float = 1.0 - smoothstep(54.0, 61.0, absf(absf(x) - 185.0))
		var wz: float = 1.0 - smoothstep(66.0, 73.0, absf(z - 259.0))
		f = maxf(f, wx * wz)
	# South-Highway Upper & Lower Farm Terrace ploughed strips (south of Kraal `z > 372`)
	if z > 372.0 and z < 450.0:
		var hx: float = highway_center_x(z)
		var dx_h: float = absf(x - hx)
		if dx_h > 15.0 and dx_h < 116.0:
			var wsx: float = (1.0 - smoothstep(104.0, 116.0, dx_h)) * smoothstep(14.0, 19.0, dx_h)
			var wsz: float = 1.0 - smoothstep(35.0, 41.0, absf(z - 411.0))
			f = maxf(f, wsx * wsz)
	return clampf(f, 0.0, 1.0)


func height_at(x: float, z: float) -> float:
	if _near_h.is_empty():
		return raw_height_at(x, z)
	var gx: float = (x + _near_half) / _near_step
	var gz: float = (z + _near_half) / _near_step
	if gx < 0.0 or gz < 0.0 or gx >= float(_near_nx) or gz >= float(_near_nz):
		return raw_height_at(x, z)
	var ix: int = clampi(int(floorf(gx)), 0, _near_nx - 1)
	var iz: int = clampi(int(floorf(gz)), 0, _near_nz - 1)
	var fx: float = gx - float(ix)
	var fz: float = gz - float(iz)
	var row: int = _near_nx + 1
	var h00: float = _near_h[iz * row + ix]
	var h10: float = _near_h[iz * row + ix + 1]
	var h01: float = _near_h[(iz + 1) * row + ix]
	var h11: float = _near_h[(iz + 1) * row + ix + 1]
	if fx <= fz:
		return h00 + fz * (h01 - h00) + fx * (h11 - h01)
	return h00 + fx * (h10 - h00) + fz * (h11 - h10)


func build_all(terrain_root: Node3D, water_root: Node3D, flora_root: Node3D, mat_lib: RefCounted, repo_root: String) -> void:
	_build_near_and_far_terrain(terrain_root, mat_lib)
	_build_natural_canyon_arch(terrain_root, mat_lib)
	_build_river_and_waterfalls(water_root, mat_lib)
	_build_lush_flora_and_grass(flora_root, repo_root)


func _build_near_and_far_terrain(terrain_root: Node3D, mat_lib: RefCounted) -> void:
	var row: int = _near_nx + 1
	var nv: int = row * (_near_nz + 1)
	_near_h.resize(nv)
	var pos := PackedVector3Array()
	pos.resize(nv)
	var col := PackedColorArray()
	col.resize(nv)

	for iz: int in range(_near_nz + 1):
		var z: float = -_near_half + float(iz) * _near_step
		for ix: int in range(_near_nx + 1):
			var x: float = -_near_half + float(ix) * _near_step
			var vi: int = iz * row + ix
			var y: float = raw_height_at(x, z)
			_near_h[vi] = y
			pos[vi] = Vector3(x, y, z)
			# (the trail is no road to road_mask_at: the scattered trees are drawn by lot, and all would move)
			var rmask: float = maxf(road_mask_at(x, z), trail_mask_at(x, z) * 0.8 if y > 1.6 else 0.0)
			var fmask: float = field_mask_at(x, z)
			var wet: float = clampf(1.0 - absf(y - 0.8) / 2.2, 0.0, 1.0) if Vector2(x, z).length() < 210.0 else 0.0
			col[vi] = Color(rmask, wet, fmask, 1.0)

	var nrm := PackedVector3Array()
	nrm.resize(nv)
	for iz2: int in range(_near_nz + 1):
		var iz_m: int = maxi(0, iz2 - 1)
		var iz_p: int = mini(_near_nz, iz2 + 1)
		for ix2: int in range(_near_nx + 1):
			var ix_m: int = maxi(0, ix2 - 1)
			var ix_p: int = mini(_near_nx, ix2 + 1)
			var dhx: float = _near_h[iz2 * row + ix_p] - _near_h[iz2 * row + ix_m]
			var dhz: float = _near_h[iz_p * row + ix2] - _near_h[iz_m * row + ix2]
			var sx: float = float(ix_p - ix_m) * _near_step
			var sz: float = float(iz_p - iz_m) * _near_step
			nrm[iz2 * row + ix2] = Vector3(-dhx / sx, 1.0, -dhz / sz).normalized()

	var tmat: Material = mat_lib.get_mat("canyon_terrain")
	var chunks: int = 6
	var step_c: int = int(_near_nx / chunks)
	for cz: int in range(chunks):
		var z0_i: int = cz * step_c
		var z1_i: int = _near_nz if cz == chunks - 1 else (cz + 1) * step_c
		for cx: int in range(chunks):
			var x0_i: int = cx * step_c
			var x1_i: int = _near_nx if cx == chunks - 1 else (cx + 1) * step_c
			var scols: int = x1_i - x0_i + 1
			var srows: int = z1_i - z0_i + 1
			var snv: int = scols * srows
			var c_pos := PackedVector3Array()
			var c_nrm := PackedVector3Array()
			var c_col := PackedColorArray()
			var c_uv := PackedVector2Array()
			c_pos.resize(snv)
			c_nrm.resize(snv)
			c_col.resize(snv)
			c_uv.resize(snv)

			for lj: int in range(srows):
				for li: int in range(scols):
					var svi: int = (z0_i + lj) * row + (x0_i + li)
					var dvi: int = lj * scols + li
					c_pos[dvi] = pos[svi]
					c_nrm[dvi] = nrm[svi]
					c_col[dvi] = col[svi]
					c_uv[dvi] = Vector2(pos[svi].x * 0.08, pos[svi].z * 0.08)

			var c_idx := PackedInt32Array()
			c_idx.resize((scols - 1) * (srows - 1) * 6)
			var k: int = 0
			for lj2: int in range(srows - 1):
				for li2: int in range(scols - 1):
					var a: int = lj2 * scols + li2
					var d: int = a + 1
					var b: int = a + scols
					var c: int = b + 1
					var qcx: float = 0.5 * (c_pos[a].x + c_pos[d].x)
					var qcz: float = 0.5 * (c_pos[a].z + c_pos[b].z)
					if is_mesa_basement_portal_quad(qcx, qcz):
						continue
					c_idx[k] = a; c_idx[k + 1] = d; c_idx[k + 2] = b
					c_idx[k + 3] = b; c_idx[k + 4] = d; c_idx[k + 5] = c
					k += 6
			c_idx.resize(k)

			var arr := []
			arr.resize(Mesh.ARRAY_MAX)
			arr[Mesh.ARRAY_VERTEX] = c_pos
			arr[Mesh.ARRAY_NORMAL] = c_nrm
			arr[Mesh.ARRAY_COLOR] = c_col
			arr[Mesh.ARRAY_TEX_UV] = c_uv
			arr[Mesh.ARRAY_INDEX] = c_idx
			var am := ArrayMesh.new()
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

			var mi := MeshInstance3D.new()
			mi.name = "CanyonTile_%d_%d" % [cx, cz]
			mi.mesh = am
			mi.material_override = tmat
			terrain_root.add_child(mi)

			var sb := StaticBody3D.new()
			sb.name = "GroundCol"
			sb.set_meta("krator_ground", true)
			var cs := CollisionShape3D.new()
			cs.shape = am.create_trimesh_shape()
			sb.add_child(cs)
			mi.add_child(sb)
			stats["terrain_chunks"] = int(stats["terrain_chunks"]) + 1

	# Exact 52 x 52 km Scale Model 5.1 Far Mountain Skirt (-26,000..+26,000 m) falling away on all sides!
	var fn: int = 104
	var fhalf: float = 26000.0
	var fstep: float = (fhalf * 2.0) / float(fn)
	var frow: int = fn + 1
	var fpos := PackedVector3Array()
	var fnrm := PackedVector3Array()
	var fcol := PackedColorArray()
	fpos.resize(frow * frow)
	fnrm.resize(frow * frow)
	fcol.resize(frow * frow)
	for fz_i: int in range(frow):
		var fz: float = -fhalf + float(fz_i) * fstep
		for fx_i: int in range(frow):
			var fx: float = -fhalf + float(fx_i) * fstep
			var fvi: int = fz_i * frow + fx_i
			var fy: float = raw_height_at(fx, fz)
			if absf(fx) < 530.0 and absf(fz) < 530.0:
				fy -= 26.0
			fpos[fvi] = Vector3(fx, fy, fz)
			var dhx_f: float = raw_height_at(fx + 250.0, fz) - raw_height_at(fx - 250.0, fz)
			var dhz_f: float = raw_height_at(fx, fz + 250.0) - raw_height_at(fx, fz - 250.0)
			fnrm[fvi] = Vector3(-dhx_f / 500.0, 1.0, -dhz_f / 500.0).normalized()
			fcol[fvi] = Color(0.0, 0.0, 0.0, 1.0)
	var fidx := PackedInt32Array()
	for fz2: int in range(fn):
		var cz_m: float = -fhalf + (float(fz2) + 0.5) * fstep
		for fx2: int in range(fn):
			var cx_m: float = -fhalf + (float(fx2) + 0.5) * fstep
			if absf(cx_m) < 480.0 and absf(cz_m) < 480.0:
				continue
			var fa: int = fz2 * frow + fx2
			var fd: int = fa + 1
			var fb: int = fa + frow
			var fc: int = fb + 1
			fidx.append_array([fa, fd, fb, fb, fd, fc])
	var far_arr := []
	far_arr.resize(Mesh.ARRAY_MAX)
	far_arr[Mesh.ARRAY_VERTEX] = fpos
	far_arr[Mesh.ARRAY_NORMAL] = fnrm
	far_arr[Mesh.ARRAY_COLOR] = fcol
	far_arr[Mesh.ARRAY_INDEX] = fidx
	var far_am := ArrayMesh.new()
	far_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, far_arr)
	var far_mi := MeshInstance3D.new()
	far_mi.name = "FarScaleModelSkirt"
	far_mi.mesh = far_am
	far_mi.material_override = tmat
	far_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	terrain_root.add_child(far_mi)


func _build_natural_canyon_arch(terrain_root: Node3D, mat_lib: RefCounted) -> void:
	# Iconic Cosmo-Canyon walk-under Natural Stone Threshold Arch spanning the southern arrival road at z = +154 m!
	var arch_grp := Node3D.new()
	arch_grp.name = "NaturalCanyonArch"
	terrain_root.add_child(arch_grp)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs: int = 32
	var ring_sides: int = 18
	var span_x: float = 26.5
	var clear_h: float = 18.2
	var center_z: float = 154.0

	var rings: Array = []
	for si: int in range(segs + 1):
		var u: float = float(si) / float(segs)
		var ang: float = PI * (1.0 - u)
		var cx: float = cos(ang) * span_x
		var cy: float = sin(ang) * clear_h - 1.5 + sin(u * PI * 3.0) * 0.9
		var cz: float = center_z + sin(u * PI) * 5.0
		var tang := Vector3(sin(ang) * span_x, cos(ang) * clear_h, 0.0).normalized()
		var n_up: Vector3 = tang.cross(Vector3.BACK).normalized()
		var n_z := Vector3(0.0, 0.0, 1.0)

		var thick_y: float = lerpf(5.2, 3.4, sin(u * PI))
		var thick_z: float = lerpf(7.6, 4.8, sin(u * PI))
		var ring_pts: Array = []
		for ri: int in range(ring_sides):
			var th: float = TAU * float(ri) / float(ring_sides)
			var jag: float = 1.0 + 0.14 * sin(th * 3.0 + float(si) * 0.65) + 0.08 * cos(th * 5.0)
			var pt: Vector3 = Vector3(cx, cy, cz) + (n_up * (cos(th) * thick_y) + n_z * (sin(th) * thick_z)) * jag
			var nm: Vector3 = (n_up * cos(th) + n_z * sin(th)).normalized()
			ring_pts.append([pt, nm, Color(0.0, 0.0, 0.0, 1.0)])
		rings.append(ring_pts)

	# Outward CW triangle winding in Godot Vulkan (`((v1 - v0).cross(v2 - v0)).dot(outward_N) < 0`)!
	for si2: int in range(segs):
		var r0: Array = rings[si2] as Array
		var r1: Array = rings[si2 + 1] as Array
		for ri2: int in range(ring_sides):
			var r_next: int = (ri2 + 1) % ring_sides
			var p00: Array = r0[ri2] as Array
			var p01: Array = r0[r_next] as Array
			var p10: Array = r1[ri2] as Array
			var p11: Array = r1[r_next] as Array
			for tri_p: Array in [[p00, p11, p10], [p00, p01, p11]]:
				for v_it: Variant in tri_p:
					var vd: Array = v_it as Array
					st.set_normal(vd[1] as Vector3)
					st.set_color(vd[2] as Color)
					st.add_vertex(vd[0] as Vector3)

	var arch_mesh: ArrayMesh = st.commit()
	var arch_mi := MeshInstance3D.new()
	arch_mi.name = "RockArchSpan"
	arch_mi.mesh = arch_mesh
	arch_mi.material_override = mat_lib.get_mat("canyon_terrain")
	arch_grp.add_child(arch_mi)

	var sb := StaticBody3D.new()
	sb.name = "ArchBody"
	sb.set_meta("krator_piece_record", {
		"id": "sw_natural_canyon_arch",
		"name": "Natural Summit Threshold Arch",
		"key": "sw_canyon_arch",
		"kit_id": "skywatch-geology",
		"family": "Summit Landform",
		"culture": "jimjam",
		"landmark": true,
		"w": 92.0, "d": 18.0, "h": 21.0,
	})
	var cs := CollisionShape3D.new()
	var tri_sh := arch_mesh.create_trimesh_shape()
	tri_sh.backface_collision = true
	cs.shape = tri_sh
	sb.add_child(cs)
	arch_mi.add_child(sb)


func _build_river_and_waterfalls(water_root: Node3D, mat_lib: RefCounted) -> void:
	# 1. Gravity-Fed Contact-Spring Stream winding across the lower valley bench at y = +0.75 m (`x = -188 .. +176 m`)
	var river_st := SurfaceTool.new()
	river_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r_steps: int = 56
	var x_min: float = -188.0
	var x_max: float = 176.5
	for i: int in range(r_steps):
		var u0: float = float(i) / float(r_steps)
		var u1: float = float(i + 1) / float(r_steps)
		var x0: float = lerpf(x_min, x_max, u0)
		var x1: float = lerpf(x_min, x_max, u1)
		var hw0: float = 13.5 * sin(clampf(u0, 0.04, 0.90) * PI * 0.65)
		var hw1: float = 13.5 * sin(clampf(u1, 0.04, 0.90) * PI * 0.65)
		var zc0: float = river_center_z(x0)
		var zc1: float = river_center_z(x1)
		var p00 := Vector3(x0, 0.75, zc0 - hw0)
		var p01 := Vector3(x0, 0.75, zc0 + hw0)
		var p10 := Vector3(x1, 0.75, zc1 - hw1)
		var p11 := Vector3(x1, 0.75, zc1 + hw1)
		for vp: Vector3 in [p00, p10, p11, p00, p11, p01]:
			river_st.set_normal(Vector3.UP)
			river_st.set_uv(Vector2(vp.x * 0.06, vp.z * 0.06))
			river_st.add_vertex(vp)
	# Connecting Contact-Spring Brook from the Mesa-Foot Spring Pool (`x = 38, z = 107`) into the main Stream (`z ~ 136`)!
	for bi_s: int in range(8):
		var bz0: float = lerpf(106.5, river_center_z(38.0), float(bi_s) / 8.0)
		var bz1: float = lerpf(106.5, river_center_z(38.0), float(bi_s + 1) / 8.0)
		var bw0 := Vector3(34.2, 0.76, bz0)
		var bw1 := Vector3(41.8, 0.76, bz0)
		var bw2 := Vector3(34.2, 0.76, bz1)
		var bw3 := Vector3(41.8, 0.76, bz1)
		for vp2: Vector3 in [bw0, bw2, bw3, bw0, bw3, bw1]:
			river_st.set_normal(Vector3.UP)
			river_st.set_uv(Vector2(vp2.x * 0.06, vp2.z * 0.06))
			river_st.add_vertex(vp2)
	var river_mesh: ArrayMesh = river_st.commit()

	var r_mat := ShaderMaterial.new()
	r_mat.shader = WATER_STILL_SHADER
	r_mat.set_shader_parameter("colour", Vector3(0.018, 0.095, 0.088))
	r_mat.set_shader_parameter("roughness", 0.042)
	r_mat.set_shader_parameter("metal", 0.14)
	# the stream lies in its bed on the ground: its banks take the shore (krator/water_bake.gd; --no-water-shore off)
	KWaterBake.shore_material(r_mat)
	r_mat.set_shader_parameter("wk_still_count", 3)
	r_mat.set_shader_parameter("wk_still", [
		Vector4(0.032, 0.65, 0.25, 0.55),
		Vector4(0.024, -0.45, 0.78, 0.72),
		Vector4(0.018, 0.22, -0.88, 0.90),
		Vector4.ZERO,
	])
	r_mat.set_shader_parameter("wk_still_d", [
		Vector4(0.94, 0.34, 0.0, 0.0),
		Vector4(-0.48, 0.87, 0.0, 0.0),
		Vector4(0.28, -0.96, 0.0, 0.0),
		Vector4.ZERO,
	])

	var river_mi := MeshInstance3D.new()
	river_mi.name = "SummitSpringStream"
	river_mi.mesh = river_mesh
	river_mi.material_override = r_mat
	river_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water_root.add_child(river_mi)
	stats["water_bodies"] = int(stats["water_bodies"]) + 1

	# 2. Natural Mesa-Foot Contact-Spring Kund (`y = +3.32 m`), Receiving Pool (`y = +0.78 m`), & Lower Gorge Pool (`y = -14.2 m`)!
	# ZERO water pumped up onto the 28 m Mesa or Observatory Tower!
	var rz_east: float = river_center_z(176.0)
	var pools: Array = [
		{"name": "MesaFootSpringKund", "pos": Vector3(38.0, 3.32, 98.5), "r": 4.2},
		{"name": "MesaFootSpringPool", "pos": Vector3(38.0, 0.78, 107.8), "r": 6.4},
		{"name": "EasternGorgePlungePool", "pos": Vector3(186.0, -14.15, rz_east), "r": 12.0},
	]
	for pl_v: Variant in pools:
		var pl: Dictionary = pl_v as Dictionary
		var disc_m := CylinderMesh.new()
		disc_m.top_radius = float(pl["r"])
		disc_m.bottom_radius = float(pl["r"])
		disc_m.height = 0.08
		disc_m.radial_segments = 24
		var pmi := MeshInstance3D.new()
		pmi.name = str(pl["name"])
		pmi.mesh = disc_m
		pmi.position = pl["pos"] as Vector3
		pmi.material_override = r_mat
		pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		water_root.add_child(pmi)
		stats["water_bodies"] = int(stats["water_bodies"]) + 1

	# 3. Gravity-Fed Cascades ONLY from the Mesa-Foot Contact Spring (`+3.28 m -> +0.8 m`) & Outer Rim Gorge (`+0.72 m -> -14.1 m`)!
	var falls: Array = [
		{"name": "Fall_MesaFoot_ContactSpring", "lip": Vector3(38.0, 3.28, 103.2), "dir": Vector3(0.0, 0.0, 1.0), "drop": 2.48, "out_d": 2.8, "w": 2.6},
		{"name": "Fall_OuterCanyon_Spill", "lip": Vector3(176.2, 0.72, rz_east), "dir": Vector3(1.0, 0.0, 0.0), "drop": 14.85, "out_d": 9.2, "w": 5.4},
	]
	for fd_v: Variant in falls:
		_spawn_waterfall(water_root, fd_v as Dictionary)
		stats["waterfalls"] = int(stats["waterfalls"]) + 1
	var _unused_mat := mat_lib


func _spawn_waterfall(water_root: Node3D, fd: Dictionary) -> void:
	var lip: Vector3 = fd["lip"] as Vector3
	var fdir: Vector3 = (fd["dir"] as Vector3).normalized()
	var side_v: Vector3 = Vector3.UP.cross(fdir).normalized()
	var drop_h: float = float(fd["drop"])
	var out_d: float = float(fd["out_d"])
	var w0: float = float(fd["w"])

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: int = 18
	var cols: int = 10
	for r_i: int in range(rows):
		var v0: float = float(r_i) / float(rows)
		var v1: float = float(r_i + 1) / float(rows)
		var w_a: float = w0 * lerpf(1.0, 1.38, v0)
		var w_b: float = w0 * lerpf(1.0, 1.38, v1)
		var c_a: Vector3 = lip + fdir * (out_d * pow(v0, 0.82)) - Vector3(0.0, drop_h * v0 * v0, 0.0)
		var c_b: Vector3 = lip + fdir * (out_d * pow(v1, 0.82)) - Vector3(0.0, drop_h * v1 * v1, 0.0)
		for c_i: int in range(cols):
			var u0: float = float(c_i) / float(cols)
			var u1: float = float(c_i + 1) / float(cols)
			var bow_a: float = sin(u0 * PI) * 0.45
			var bow_b: float = sin(u1 * PI) * 0.45
			var p00: Vector3 = c_a + side_v * ((u0 - 0.5) * w_a) + fdir * bow_a
			var p01: Vector3 = c_a + side_v * ((u1 - 0.5) * w_a) + fdir * bow_b
			var p10: Vector3 = c_b + side_v * ((u0 - 0.5) * w_b) + fdir * bow_a
			var p11: Vector3 = c_b + side_v * ((u1 - 0.5) * w_b) + fdir * bow_b
			var nm: Vector3 = (fdir + Vector3(0.0, 0.35, 0.0)).normalized()
			for item: Array in [[p00, Vector2(u0, v0)], [p10, Vector2(u0, v1)], [p11, Vector2(u1, v1)], [p00, Vector2(u0, v0)], [p11, Vector2(u1, v1)], [p01, Vector2(u1, v0)]]:
				st.set_normal(nm)
				st.set_uv(item[1] as Vector2)
				st.add_vertex(item[0] as Vector3)

	var fmesh: ArrayMesh = st.commit()
	var fmat := ShaderMaterial.new()
	fmat.shader = WATER_FALL_SHADER
	fmat.set_shader_parameter("colour", Vector3(0.52, 0.78, 0.80))
	fmat.set_shader_parameter("opacity", 0.94)
	fmat.set_shader_parameter("lip_k", 0.92)
	fmat.set_shader_parameter("foot_k", 0.88)

	var fmi := MeshInstance3D.new()
	fmi.name = str(fd["name"])
	fmi.mesh = fmesh
	fmi.material_override = fmat
	fmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water_root.add_child(fmi)

	var foot_pos: Vector3 = lip + fdir * out_d - Vector3(0.0, drop_h - 0.08, 0.0)
	var pl_r: float = w0 * 1.15
	var pl_disc := CylinderMesh.new()
	pl_disc.top_radius = pl_r
	pl_disc.bottom_radius = pl_r
	pl_disc.height = 0.04
	pl_disc.radial_segments = 20
	var pl_mat := ShaderMaterial.new()
	pl_mat.shader = WATER_PLUNGE_SHADER
	pl_mat.set_shader_parameter("plunge_local", true)
	pl_mat.set_shader_parameter("plunge_fade", Vector3(0.0, 0.0, pl_r))
	var pl_mi := MeshInstance3D.new()
	pl_mi.name = str(fd["name"]) + "_Plunge"
	pl_mi.mesh = pl_disc
	pl_mi.position = foot_pos
	pl_mi.material_override = pl_mat
	pl_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water_root.add_child(pl_mi)

	KratorKitFountains._ensure_particle_assets()
	var mist := GPUParticles3D.new()
	mist.name = str(fd["name"]) + "_Mist"
	mist.position = foot_pos + Vector3(0.0, 0.6, 0.0)
	mist.amount = 36
	mist.lifetime = 2.4
	mist.visibility_range_end = 260.0
	mist.visibility_range_end_margin = 30.0
	mist.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	var pmat := ParticleProcessMaterial.new()
	pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pmat.emission_sphere_radius = w0 * 0.55
	pmat.direction = Vector3(fdir.x * 0.35, 1.0, fdir.z * 0.35).normalized()
	pmat.spread = 42.0
	pmat.initial_velocity_min = 1.6
	pmat.initial_velocity_max = 3.8
	pmat.gravity = Vector3(0.0, -0.8, 0.0)
	pmat.scale_min = 8.0
	pmat.scale_max = 18.0
	pmat.color = Color(0.90, 0.96, 1.0, 0.32)
	mist.process_material = pmat
	mist.draw_pass_1 = KratorKitFountains._particle_quad
	water_root.add_child(mist)


func make_grass_sampler() -> RefCounted:
	var smp := SkywatchGrassSampler.new()
	smp.setup(spurs)
	return smp


class SkywatchGrassSampler extends RefCounted:
	## Thread-safe pure-math terrain & keep-out sampler driving `godot/krator/biome_testbed_grass.gd`
	## (`GrassNear`, `GrassMid`, `GrassFar`, `GrassPlume` + `Underfoot` wildflowers/stones/twigs) across Skywatch!
	const SelfTerrain := preload("res://skywatch/sw_terrain_flora.gd")

	const GX0: float = -360.0
	const GZ0: float = -240.0
	const GSTEP: float = 2.0
	const GW: int = 361
	const GH: int = 405

	var grass_density: float = 0.88
	var grass_tint: Vector3 = Vector3(0.16, 0.33, 0.09)
	var stand_mode: String = "open"
	var biome_id: String = "oidong"
	var station_id: String = "valley"
	var _spurs: Array = []
	var _h_grid: PackedFloat32Array = PackedFloat32Array()
	var _w_grid: PackedFloat32Array = PackedFloat32Array()

	func setup(p_spurs: Array) -> void:
		_spurs = p_spurs.duplicate(true)
		var total_c: int = GW * GH
		_h_grid.resize(total_c)
		_w_grid.resize(total_c)
		for j: int in range(GH):
			var wz: float = GZ0 + float(j) * GSTEP
			var row: int = j * GW
			for i: int in range(GW):
				var wx: float = GX0 + float(i) * GSTEP
				var gh: float = _h_no_spurs(wx, wz)
				_h_grid[row + i] = gh
				_w_grid[row + i] = _eval_water_h_raw(wx, wz, gh)

	func _h_no_spurs(x: float, z: float) -> float:
		var h: float = SelfTerrain.scale_model_rel_y(x, z)
		var r0: float = Vector2(x, z).length()
		var mesa_Blend: float = 1.0 - smoothstep(56.0, 96.0, r0)
		if mesa_Blend > 0.0:
			var ang: float = atan2(z, x)
			var lobe: float = 4.5 * sin(ang * 3.0 + 0.5) + 3.0 * cos(ang * 5.0 - 0.8) + 2.0 * sin(ang * 7.0)
			var r_eff: float = r0 - lobe
			var m_h: float = SelfTerrain.MESA_TOP_Y
			if r_eff > 52.0:
				var u_m: float = clampf((r_eff - 52.0) / 36.0, 0.0, 1.0)
				m_h = lerpf(SelfTerrain.MESA_TOP_Y, 4.5, smoothstep(0.0, 1.0, pow(u_m, 0.72)))
			elif r_eff < 26.0:
				m_h = SelfTerrain.MESA_TOP_Y + 3.2 * (1.0 - smoothstep(14.0, 26.0, r_eff))
			if z > 46.0 and absf(x) < 9.5:
				var cleft_w: float = 1.0 - smoothstep(3.4, 9.5, absf(x))
				var stair_u: float = clampf((z - 50.0) / 36.0, 0.0, 1.0)
				var stair_y: float = lerpf(SelfTerrain.MESA_TOP_Y, 4.5, stair_u)
				m_h = lerpf(m_h, stair_y - 0.25, cleft_w * smoothstep(46.0, 52.0, z))
			if z > 48.0 and x > -34.5 and x < -7.5:
				var bw_x: float = smoothstep(-34.5, -31.0, x) * (1.0 - smoothstep(-10.5, -7.5, x))
				var target_by: float = 4.50
				if z < 63.0:
					target_by = lerpf(19.0, 11.4, smoothstep(50.0, 62.5, z))
				elif z < 78.2:
					target_by = lerpf(11.4, 4.50, smoothstep(63.0, 77.6, z))
				m_h = lerpf(m_h, target_by, bw_x * smoothstep(48.0, 52.5, z))
			if z > 48.0 and x > 7.5 and x < 34.5:
				var be_x: float = smoothstep(7.5, 10.5, x) * (1.0 - smoothstep(31.0, 34.5, x))
				var target_ey: float = 4.50
				if z < 63.0:
					target_ey = lerpf(19.0, 11.4, smoothstep(50.0, 62.5, z))
				elif z < 78.2:
					target_ey = lerpf(11.4, 4.50, smoothstep(63.0, 77.6, z))
				m_h = lerpf(m_h, target_ey, be_x * smoothstep(48.0, 52.5, z))
			h = maxf(h, lerpf(h, m_h, mesa_Blend))
		for sp_v: Variant in _spurs:
			var sp: Dictionary = sp_v as Dictionary
			var sxz: Vector2 = sp["xz"] as Vector2
			var top_y: float = float(sp["top_y"])
			var rad: float = float(sp["radius"])
			var ds: float = Vector2(x - sxz.x, z - sxz.y).length()
			if ds < rad * 2.2:
				var us: float = clampf((ds - rad * 0.65) / (rad * 1.45), 0.0, 1.0)
				var sh: float = lerpf(top_y, h, smoothstep(0.0, 1.0, pow(us, 0.78)))
				h = maxf(h, sh)
		var fc_w: float = (1.0 - smoothstep(26.0, 48.0, absf(x))) * smoothstep(70.0, 82.0, z) * (1.0 - smoothstep(98.0, 112.0, z))
		h = lerpf(h, 4.5, fc_w)
		var town_x: float = 1.0 - smoothstep(108.0, 134.0, absf(x))
		var town_z: float = smoothstep(154.0, 174.0, z) * (1.0 - smoothstep(328.0, 352.0, z))
		var town_w: float = town_x * town_z
		if town_w > 0.0:
			var bench_y: float = lerpf(2.8, 2.2, clampf((z - 168.0) / 165.0, 0.0, 1.0))
			h = lerpf(h, bench_y, town_w * 0.94)
		var farm_x: float = smoothstep(116.0, 130.0, absf(x)) * (1.0 - smoothstep(234.0, 260.0, absf(x)))
		var farm_z: float = smoothstep(176.0, 194.0, z) * (1.0 - smoothstep(322.0, 344.0, z))
		var farm_w: float = farm_x * farm_z
		if farm_w > 0.0:
			var f_bench_y: float = lerpf(2.65, 2.05, clampf((z - 186.0) / 145.0, 0.0, 1.0))
			h = lerpf(h, f_bench_y, farm_w * 0.92)
		var camp_w: float = smoothstep(-116.0, -102.0, x) * (1.0 - smoothstep(-74.0, -60.0, x)) * smoothstep(134.0, 144.0, z) * (1.0 - smoothstep(162.0, 172.0, z))
		if camp_w > 0.0:
			h = lerpf(h, 2.95, camp_w * 0.92)
		var moot_w: float = smoothstep(-196.0, -184.0, x) * (1.0 - smoothstep(-122.0, -112.0, x)) * smoothstep(136.0, 144.0, z) * (1.0 - smoothstep(170.0, 180.0, z))
		if moot_w > 0.0:
			h = lerpf(h, 2.50, moot_w * 0.94)
		var kraal_x: float = 1.0 - smoothstep(38.0, 56.0, absf(x - SelfTerrain.highway_center_x(z)))
		var kraal_z: float = smoothstep(340.0, 348.0, z) * (1.0 - smoothstep(372.0, 384.0, z))
		var kraal_w: float = kraal_x * kraal_z
		if kraal_w > 0.0:
			h = lerpf(h, 2.20, kraal_w * 0.94)
		if z > 332.0:
			var hcx: float = SelfTerrain.highway_center_x(z)
			var hd: float = absf(x - hcx)
			var hw_berm: float = 1.0 - smoothstep(7.5, 22.0, hd)
			if hw_berm > 0.0:
				var smooth_grade: float = SelfTerrain.scale_model_rel_y(hcx, z) + 0.35
				var join_u: float = smoothstep(332.0, 368.0, z)
				var target_hy: float = lerpf(2.2, smooth_grade, join_u)
				h = lerpf(h, target_hy, hw_berm * 0.88)
		var rz: float = SelfTerrain.river_center_z(x)
		var rd: float = absf(z - rz)
		if rd < 26.0 and x > -460.0 and x < 460.0:
			var chan_w: float = 1.0 - smoothstep(4.2, 16.5, rd)
			var bed_y: float = SelfTerrain.river_water_y(x) - 1.35
			h = lerpf(h, minf(h, bed_y), chan_w)
		for pd: Array in [[-54.0, 128.0, 14.0, 1.35], [52.0, 134.0, 15.0, 0.85]]:
			var px: float = float(pd[0])
			var pz: float = float(pd[1])
			var pr: float = float(pd[2])
			var pw_y: float = float(pd[3])
			var dp: float = Vector2(x - px, z - pz).length()
			if dp < pr * 1.45:
				var pu: float = 1.0 - smoothstep(pr * 0.65, pr * 1.35, dp)
				h = lerpf(h, pw_y - 1.45, pu)
		return h

	func _sample_h_grid(wx: float, wz: float) -> float:
		var fx: float = (wx - GX0) * (1.0 / GSTEP)
		var fz: float = (wz - GZ0) * (1.0 / GSTEP)
		if fx < 0.0 or fx >= float(GW - 1) or fz < 0.0 or fz >= float(GH - 1):
			return _h_no_spurs(wx, wz)
		var ix: int = int(fx)
		var iz: int = int(fz)
		var tx: float = fx - float(ix)
		var tz: float = fz - float(iz)
		var r0: int = iz * GW + ix
		var r1: int = r0 + GW
		var h0: float = _h_grid[r0] + (_h_grid[r0 + 1] - _h_grid[r0]) * tx
		var h1: float = _h_grid[r1] + (_h_grid[r1 + 1] - _h_grid[r1]) * tx
		return h0 + (h1 - h0) * tz

	func terrain_h(wx: float, wz: float) -> float:
		return _sample_h_grid(wx, wz)

	func _is_excluded_zone(wx: float, wz: float, gh: float) -> bool:
		# Exclude roads, irrigated crop beds, walled town streets/courts, paved Forecourt/Terraces, South Kraal yard & indoor Mesa halls!
		if SelfTerrain.road_mask_at(wx, wz) > 0.14 or SelfTerrain.trail_mask_at(wx, wz) > 0.5 or SelfTerrain.field_mask_at(wx, wz) > 0.16:
			return true
		# Walled Karavan-Peṭ interior (`x = -110..+110, z = 166..336`)
		if absf(wx) < 110.5 and wz > 166.0 and wz < 336.5:
			return true
		# Paved Pilgrim Forecourt, Hearth Court, West/East Hillside Terraces & Stepwell Kund (`x = -44..+46, z = 48..112`)
		if wx > -44.0 and wx < 46.0 and wz > 48.5 and wz < 112.0 and gh < 25.0:
			return true
		# Mesa Curtain Walls (`x = ±48`)
		if absf(absf(wx) - 48.0) < 4.5 and wz > 44.0 and wz < 170.0:
			return true
		# NW Timber Camp packed yard (`x = -111..-77, z = 140..165`)
		if wx > -111.0 and wx < -77.0 and wz > 140.0 and wz < 165.0:
			return true
		# Moot Witness Pavilion & Barter Cairn line (`x = -141..-118, z = 140..173`) — keep natural meadow turf around the lodges lush!
		if wx > -141.0 and wx < -118.0 and wz > 140.0 and wz < 173.0:
			return true
		# South Highway Kraal yard (`z = 346..374` near highway)
		if wz > 346.0 and wz < 374.0 and absf(wx - SelfTerrain.highway_center_x(wz)) < 36.0:
			return true
		# Outlying Farmstead house yards
		for fx_s: float in [-1.0, 1.0]:
			for fp: Vector2 in [Vector2(142.0, 198.0), Vector2(180.0, 198.0), Vector2(142.0, 294.0), Vector2(180.0, 294.0), Vector2(214.0, 246.0)]:
				if absf(wx - fx_s * fp.x) < 12.0 and absf(wz - fp.y) < 12.0:
					return true
		# Mesa Crown (`y ~ 28.0 m`): exclude Central Orrery Plinth (`r < 25.0`), Residence Wings, Library, Sanctuary, Toranas & East Stairwell!
		if gh > 26.5:
			if Vector2(wx, wz).length() < 25.2:
				return true
			if absf(wx) < 6.0 and wz > 20.0 and wz < 52.5: # South Torana -> Orrery walk
				return true
			if absf(wx + 40.5) < 10.2 and absf(wz - 8.0) < 10.6: # Scholars' Residence
				return true
			if absf(wx - 40.5) < 10.2 and absf(wz - 8.0) < 10.6: # Visitor Residence
				return true
			if Vector2(wx + 29.5, wz + 27.5).length() < 12.2: # Grand Library
				return true
			if Vector2(wx - 30.5, wz + 26.5).length() < 11.8: # Ceremonial Sanctuary
				return true
			if absf(wx) < 9.4 and wz > -51.0 and wz < -31.0: # Chief Astronomer's Office & forecourt
				return true
			if wx > 22.5 and wx < 29.5 and wz > 18.5 and wz < 42.0: # East Mesa Stairwell
				return true
			if absf(wx + 8.9) < 3.2 and wz > 46.5 and wz < 52.0: # West Hillside Stairhead
				return true
			if absf(wx - 8.9) < 3.2 and wz > 46.5 and wz < 52.0: # East Hillside Stairhead
				return true
		# Minaret plinth tops (`r < 8.8 m` around each spur)
		for sp_v2: Variant in _spurs:
			var sp2: Dictionary = sp_v2 as Dictionary
			var sxz2: Vector2 = sp2["xz"] as Vector2
			if Vector2(wx - sxz2.x, wz - sxz2.y).length() < 9.0:
				return true
		return false

	func _eval_water_h_raw(wx: float, wz: float, gh: float) -> float:
		if _is_excluded_zone(wx, wz, gh):
			return gh + 2.0
		var rz: float = SelfTerrain.river_center_z(wx)
		if absf(wz - rz) < 13.5 and absf(wx) < 450.0:
			return maxf(SelfTerrain.river_water_y(wx) + 0.12, gh - 20.0)
		for pd: Array in [[-54.0, 128.0, 15.2, 1.35], [52.0, 134.0, 16.2, 0.85]]:
			if Vector2(wx - float(pd[0]), wz - float(pd[1])).length() < float(pd[2]):
				return float(pd[3]) + 0.15
		return -9999.0

	func water_h(wx: float, wz: float) -> float:
		var ix: int = int(roundf((wx - GX0) * (1.0 / GSTEP)))
		var iz: int = int(roundf((wz - GZ0) * (1.0 / GSTEP)))
		if ix >= 0 and ix < GW and iz >= 0 and iz < GH:
			return _w_grid[iz * GW + ix]
		return _eval_water_h_raw(wx, wz, _h_no_spurs(wx, wz))

	func slope(wx: float, wz: float) -> float:
		var ix: int = clampi(int((wx - GX0) * (1.0 / GSTEP)), 0, GW - 2)
		var iz: int = clampi(int((wz - GZ0) * (1.0 / GSTEP)), 0, GH - 2)
		var idx: int = iz * GW + ix
		var h0: float = _h_grid[idx]
		var dx: float = absf(_h_grid[idx + 1] - h0) * (1.0 / GSTEP)
		var dz: float = absf(_h_grid[idx + GW] - h0) * (1.0 / GSTEP)
		return sqrt(dx * dx + dz * dz) * 0.34

	func terrain_normal(wx: float, wz: float, _eps: float = 1.5) -> Vector3:
		var ix: int = clampi(int((wx - GX0) * (1.0 / GSTEP)), 1, GW - 2)
		var iz: int = clampi(int((wz - GZ0) * (1.0 / GSTEP)), 1, GH - 2)
		var idx: int = iz * GW + ix
		var hx: float = _h_grid[idx + 1] - _h_grid[idx - 1]
		var hz: float = _h_grid[idx + GW] - _h_grid[idx - GW]
		return Vector3(-hx, 2.0 * GSTEP, -hz).normalized()

	func shore_moisture(wx: float, wz: float) -> float:
		var d_riv: float = absf(wz - SelfTerrain.river_center_z(wx))
		var m_riv: float = 1.0 - smoothstep(8.0, 42.0, d_riv)
		var d_kund: float = Vector2(wx - 38.0, wz - 98.5).length()
		return clampf(maxf(m_riv, 1.0 - smoothstep(8.0, 28.0, d_kund)), 0.0, 1.0)

	func ground_color_linear(wx: float, wz: float) -> Color:
		var m: float = shore_moisture(wx, wz)
		var n: float = 0.5 + 0.5 * sin(wx * 0.037 + wz * 0.029) * cos(wx * 0.021 - wz * 0.043)
		var base := Vector3(0.055, 0.125, 0.036).lerp(Vector3(0.088, 0.165, 0.048), n)
		base = base.lerp(Vector3(0.042, 0.115, 0.038), m * 0.55)
		return Color(base.x, base.y, base.z, 1.0)

	func canopy_cover(_wx: float, _wz: float) -> float:
		return 0.0


func _build_lush_flora_and_grass(flora_root: Node3D, repo_root: String) -> void:
	# Oidong / Northern Highlands (`biomes/nhighlands`) Multi-Limb 3D Bark + Coupled Wind-Swaying Foliage!
	# Every tree species has a rooted, buttressed 3D `bark.gdshader` (`wind_uv2 = true`) trunk + branch whorls paired 1:1
	# with cupped `foliage.gdshader` (`coupled_tree = true`) sprays so zero trees ever lack trunks or float on slopes!
	var tex_cache: Dictionary = {}
	var oid_tex: String = repo_root + "/godot/data/biome-testbed/oidong/valley/tex"
	var nh_tex: String = repo_root + "/biomes/nhighlands/tex"

	var cedar_bark_mat := _make_coupled_bark_mat(nh_tex + "/nbark1.albedo.webp", Color(0.46, 0.36, 0.28), 0.022, tex_cache)
	var cedar_leaf_mat := _make_coupled_leaf_mat(nh_tex + "/spray.albedo.webp", Color(0.26, 0.46, 0.25), false, 0.022, Vector2.ZERO, tex_cache)

	var spruce_bark_mat := _make_coupled_bark_mat(nh_tex + "/nbark0.albedo.webp", Color(0.44, 0.35, 0.29), 0.022, tex_cache)
	var cypress_leaf_mat := _make_coupled_leaf_mat(nh_tex + "/needle.albedo.webp", Color(0.22, 0.44, 0.24), true, 0.022, Vector2.ZERO, tex_cache)

	var birch_bark_mat := _make_coupled_bark_mat(nh_tex + "/nbark3.albedo.webp", Color(0.84, 0.80, 0.74), 0.022, tex_cache)
	var birch_leaf_mat := _make_coupled_leaf_mat(nh_tex + "/birch.albedo.webp", Color(0.42, 0.60, 0.26), false, 0.022, Vector2.ZERO, tex_cache)

	var larch_bark_mat := _make_coupled_bark_mat(nh_tex + "/nbark2.albedo.webp", Color(0.50, 0.38, 0.29), 0.022, tex_cache)
	var larch_leaf_mat := _make_coupled_leaf_mat(nh_tex + "/larch.albedo.webp", Color(0.54, 0.58, 0.24), false, 0.022, Vector2.ZERO, tex_cache)

	var cherry_bark_mat := _make_coupled_bark_mat(oid_tex + "/bark.cherry.albedo.webp", Color(0.38, 0.27, 0.24), 0.022, tex_cache)
	var cherry_leaf_mat := _make_coupled_leaf_mat(oid_tex + "/cherrybloom.albedo.webp", Color(1.00, 0.82, 0.88), true, 0.022, Vector2.ZERO, tex_cache)

	var u_fade := Vector2(140.0, 320.0)
	var fern_mat := _make_coupled_leaf_mat(nh_tex + "/frond.albedo.webp", Color(0.36, 0.62, 0.26), true, 0.018, u_fade, tex_cache)
	var lady_mat := _make_coupled_leaf_mat(nh_tex + "/lady.albedo.webp", Color(0.42, 0.68, 0.28), true, 0.018, u_fade, tex_cache)
	var heath_bark_mat := _make_coupled_bark_mat(nh_tex + "/nbark4.albedo.webp", Color(0.42, 0.35, 0.28), 0.014, tex_cache, u_fade)
	var heath_leaf_mat := _make_coupled_leaf_mat(nh_tex + "/heath.albedo.webp", Color(0.32, 0.50, 0.26), true, 0.014, u_fade, tex_cache)
	var spike_mat := _make_coupled_leaf_mat(nh_tex + "/spike.albedo.webp", Color(0.76, 0.34, 0.64), true, 0.020, u_fade, tex_cache)
	var log_bark_mat := _make_coupled_bark_mat(nh_tex + "/nwood.albedo.webp", Color(0.42, 0.37, 0.30), 0.0, tex_cache, u_fade)

	var cedar_vet_pair: Array = _build_nh_tree_pair("conifer_vet", 101)
	var cedar_mat_pair: Array = _build_nh_tree_pair("conifer_mat", 103)
	var cedar_sap_pair: Array = _build_nh_tree_pair("sapling", 107)
	var cypress_pair: Array = _build_nh_tree_pair("cypress", 109)
	var birch_pair: Array = _build_nh_tree_pair("broadleaf", 113)
	var larch_pair: Array = _build_nh_tree_pair("larch", 127)
	var cherry_pair: Array = _build_nh_tree_pair("broadleaf", 131)

	var fern_mesh: ArrayMesh = _build_nh_understory_pair("fern")[1]
	var lady_mesh: ArrayMesh = _build_nh_understory_pair("lady")[1]
	var heath_pair: Array = _build_nh_understory_pair("shrub")
	var spike_mesh: ArrayMesh = _build_nh_understory_pair("spike")[1]
	var log_pair: Array = _build_nh_understory_pair("log")

	var cedar_vet_buf := PackedFloat32Array(); var cedar_vet_n: int = 0
	var cedar_mat_buf := PackedFloat32Array(); var cedar_mat_n: int = 0
	var cedar_sap_buf := PackedFloat32Array(); var cedar_sap_n: int = 0
	var cypress_buf := PackedFloat32Array(); var cypress_n: int = 0
	var birch_buf := PackedFloat32Array(); var birch_n: int = 0
	var larch_buf := PackedFloat32Array(); var larch_n: int = 0
	var cherry_buf := PackedFloat32Array(); var cherry_n: int = 0

	var fern_buf := PackedFloat32Array(); var fern_n: int = 0
	var lady_buf := PackedFloat32Array(); var lady_n: int = 0
	var heath_buf := PackedFloat32Array(); var heath_n: int = 0
	var spike_buf := PackedFloat32Array(); var spike_n: int = 0
	var log_buf := PackedFloat32Array(); var log_n: int = 0

	var rng := RandomNumberGenerator.new()
	rng.seed = 8921470

	# 1. Multi-Age Northern Highlands Valley & Slope Stands (`Cathedral Cedar`, `Spire Spruce`, `Silver Birch`, `Golden Larch`, `Mountain Cherry`)
	for _i: int in range(860):
		var ang: float = rng.randf() * TAU
		var rad: float = rng.randf_range(88.0, 385.0)
		var tx: float = cos(ang) * rad
		var tz: float = sin(ang) * rad
		if road_mask_at(tx, tz) > 0.10 or field_mask_at(tx, tz) > 0.08:
			continue
		if absf(tx) < 118.0 and tz > 158.0 and tz < 346.0:
			continue
		if tx > -196.0 and tx < -114.0 and tz > 135.0 and tz < 178.0:
			continue
		if tx > -120.0 and tx < -64.0 and tz > 132.0 and tz < 172.0:
			continue
		if absf(absf(tx) - 48.0) < 9.5 and tz > 44.0 and tz < 170.0:
			continue
		if absf(tx) >= 118.0 and absf(tx) < 252.0 and tz > 178.0 and tz < 340.0:
			continue
		if tz >= 344.0 and tz < 485.0 and absf(tx - highway_center_x(tz)) < 124.0:
			continue
		if Vector2(tx - 38.8, tz - 101.5).length() < 12.5:
			continue
		var rz: float = river_center_z(tx)
		var d_riv: float = absf(tz - rz)
		if d_riv < 19.5 and absf(tx) < 220.0:
			continue
		var ty: float = height_at(tx, tz)
		if ty < -32.0 or ty > 8.5:
			continue
		var slope_dy: float = absf(height_at(tx + 3.0, tz) - ty) + absf(height_at(tx, tz + 3.0) - ty)
		if slope_dy > 2.45:
			continue
		var nrm := Vector3(
			-(height_at(tx + 2.0, tz) - height_at(tx - 2.0, tz)) * 0.06,
			1.0,
			-(height_at(tx, tz + 2.0) - height_at(tx, tz - 2.0)) * 0.06
		).normalized()
		var yaw: float = rng.randf() * TAU
		var tint_v: float = rng.randf_range(0.86, 1.14)
		var col := Color(tint_v, tint_v * rng.randf_range(0.96, 1.04), tint_v, 1.0)
		var sp_roll: float = rng.randf()
		if d_riv < 34.0 and sp_roll < 0.44:
			var h_b: float = rng.randf_range(9.5, 16.2)
			var w_b: float = h_b * rng.randf_range(0.56, 0.72)
			_append_coupled_inst(birch_buf, nrm, yaw, w_b, h_b, Vector3(tx, ty - 0.16, tz), col)
			birch_n += 1
		elif sp_roll < 0.14:
			var h_ch: float = rng.randf_range(7.2, 11.8)
			var w_ch: float = h_ch * rng.randf_range(0.68, 0.84)
			_append_coupled_inst(cherry_buf, nrm, yaw, w_ch, h_ch, Vector3(tx, ty - 0.16, tz), col)
			cherry_n += 1
		elif sp_roll < 0.30:
			var h_l: float = rng.randf_range(11.5, 19.5)
			var w_l: float = h_l * rng.randf_range(0.42, 0.54)
			_append_coupled_inst(larch_buf, nrm, yaw, w_l, h_l, Vector3(tx, ty - 0.18, tz), col)
			larch_n += 1
		elif sp_roll < 0.50:
			var h_s: float = rng.randf_range(3.2, 6.8)
			var w_s: float = h_s * rng.randf_range(0.46, 0.58)
			_append_coupled_inst(cedar_sap_buf, nrm, yaw, w_s, h_s, Vector3(tx, ty - 0.12, tz), col)
			cedar_sap_n += 1
		elif sp_roll < 0.80:
			var h_m: float = rng.randf_range(11.5, 18.2)
			var w_m: float = h_m * rng.randf_range(0.44, 0.56)
			_append_coupled_inst(cedar_mat_buf, nrm, yaw, w_m, h_m, Vector3(tx, ty - 0.22, tz), col)
			cedar_mat_n += 1
		else:
			var h_v: float = rng.randf_range(18.0, 26.5)
			var w_v: float = h_v * rng.randf_range(0.42, 0.54)
			_append_coupled_inst(cedar_vet_buf, nrm, yaw, w_v, h_v, Vector3(tx, ty - 0.28, tz), col * Color(0.94, 0.96, 0.94, 1.0))
			cedar_vet_n += 1

	# 1b. Cultivated Blossoming Apricot/Cherry Orchards bordering the West & East Outlying Farm Terraces!
	for side_s: float in [-1.0, 1.0]:
		for ox_off: float in [218.0, 227.0, 236.0]:
			for oz_i: int in range(6):
				var ox: float = side_s * ox_off
				var oz: float = 192.0 + float(oz_i) * 8.6
				var oy: float = height_at(ox, oz)
				var h_oc: float = rng.randf_range(6.4, 8.6)
				var w_oc: float = h_oc * rng.randf_range(0.72, 0.86)
				_append_coupled_inst(cherry_buf, Vector3.UP, rng.randf() * TAU, w_oc, h_oc, Vector3(ox, oy - 0.14, oz), Color.WHITE)
				cherry_n += 1

	# 1c. Sentinel Cathedral Cedars & Silver Birches framing the Northern Fringe of the NW Silent Cairn Meadow (`z = 175..186`)!
	for mx_i: int in range(9):
		var mtx: float = -192.0 + float(mx_i) * 9.2 + rng.randf_range(-1.8, 1.8)
		var mtz: float = 176.5 + rng.randf_range(0.0, 6.5)
		var mty: float = height_at(mtx, mtz)
		var mh: float = rng.randf_range(14.5, 22.0)
		if mx_i % 3 == 1:
			_append_coupled_inst(larch_buf, Vector3.UP, rng.randf() * TAU, mh * 0.48, mh * 0.88, Vector3(mtx, mty - 0.20, mtz), Color.WHITE)
			larch_n += 1
		else:
			_append_coupled_inst(cedar_vet_buf, Vector3.UP, rng.randf() * TAU, mh * 0.48, mh, Vector3(mtx, mty - 0.22, mtz), Color.WHITE)
			cedar_vet_n += 1

	# 2. Formal Mesa-Crown Cloister Highland Cypresses & Accented Cloister Blossom Trees — ALL with solid 3D trunks!
	var terrace_spots: Array = [
		Vector3(-35.2, 4.5, 85.5), Vector3(35.0, 4.5, 85.5),
		Vector3(-34.0, 4.5, 102.0), Vector3(26.0, 4.5, 104.5),      # (clear of where the carts turn into the forecourt)
		Vector3(-20.0, MESA_TOP_Y, 42.0), Vector3(18.0, MESA_TOP_Y, 42.0),
		Vector3(-52.0, MESA_TOP_Y, 24.0), Vector3(52.0, MESA_TOP_Y, 24.0),
		Vector3(-53.0, MESA_TOP_Y, -10.0), Vector3(53.0, MESA_TOP_Y, -10.0),
		Vector3(-14.0, MESA_TOP_Y, -46.0), Vector3(14.0, MESA_TOP_Y, -46.0),
		Vector3(-46.0, MESA_TOP_Y, -38.0), Vector3(46.0, MESA_TOP_Y, -38.0),
	]
	for ti_s: int in terrace_spots.size():
		var tsp: Vector3 = terrace_spots[ti_s] as Vector3
		if tsp.y < 10.0:
			tsp.y = height_at(tsp.x, tsp.z)
		var h_cyp: float = rng.randf_range(9.2, 11.8)
		var w_cyp: float = h_cyp * rng.randf_range(0.26, 0.32)
		_append_coupled_inst(cypress_buf, Vector3.UP, rng.randf() * TAU, w_cyp, h_cyp, tsp - Vector3(0.0, 0.14, 0.0), Color(0.96, 1.02, 0.96, 1.0))
		cypress_n += 1
	for ch_mesa: Vector3 in [Vector3(-28.5, MESA_TOP_Y, 34.0), Vector3(28.5, MESA_TOP_Y, 34.0), Vector3(-24.0, MESA_TOP_Y, -8.5), Vector3(24.0, MESA_TOP_Y, -8.5)]:
		var h_mc: float = rng.randf_range(5.8, 7.2)
		_append_coupled_inst(cherry_buf, Vector3.UP, rng.randf() * TAU, h_mc * 0.78, h_mc, ch_mesa - Vector3(0.0, 0.12, 0.0), Color.WHITE)
		cherry_n += 1

	# 3. Wind-Swaying Northern Highlands Understory (`Sword Ferns`, `Lady Ferns`, `Alpine Heath/Bilberry`, `Purple Fireweed`, `Mossy Nurse Logs`)
	for _j: int in range(1850):
		var on_mesa_f: bool = rng.randf() < 0.18
		var r_f: float = rng.randf_range(30.0, 61.0) if on_mesa_f else rng.randf_range(82.0, 310.0)
		var a_f: float = rng.randf() * TAU
		var fx: float = cos(a_f) * r_f
		var fz: float = sin(a_f) * r_f
		if road_mask_at(fx, fz) > 0.14 or field_mask_at(fx, fz) > 0.12:
			continue
		if absf(fx) < 114.0 and fz > 162.0 and fz < 342.0:
			continue
		if fx > -142.0 and fx < -116.0 and fz > 138.0 and fz < 174.0:
			continue
		if fx > -114.0 and fx < -74.0 and fz > 138.0 and fz < 168.0:
			continue
		if absf(absf(fx) - 48.0) < 6.5 and fz > 44.0 and fz < 170.0:
			continue
		if absf(fx) >= 116.0 and absf(fx) < 248.0 and fz > 180.0 and fz < 338.0:
			continue
		if fz >= 344.0 and fz < 460.0 and absf(fx - highway_center_x(fz)) < 54.0:
			continue
		var fy: float = height_at(fx, fz)
		if on_mesa_f:
			if absf(fy - MESA_TOP_Y) > 0.25 or Vector2(fx, fz).length() < 26.5:
				continue
			if absf(fx) < 7.0 and fz > 18.0 and fz < 53.0:
				continue
			if absf(fx + 40.5) < 11.0 and absf(fz - 8.0) < 11.2:
				continue
			if absf(fx - 40.5) < 11.0 and absf(fz - 8.0) < 11.2:
				continue
			if Vector2(fx + 29.5, fz + 27.5).length() < 12.8 or Vector2(fx - 30.5, fz + 26.5).length() < 12.4:
				continue
			if fx > 22.0 and fx < 30.0 and fz > 18.0 and fz < 42.5:
				continue
			if absf(fx) < 9.6 and fz > -51.2 and fz < -31.0: # Chief Astronomer's Office & forecourt
				continue
		else:
			if fy < -28.0 or fy > 8.5:
				continue
			if fx > -42.0 and fx < 44.0 and fz > 48.0 and fz < 110.0:
				continue
			if absf(fz - river_center_z(fx)) < 11.5 and absf(fx) < 240.0:
				continue
		var f_slope: float = absf(height_at(fx + 2.5, fz) - fy) + absf(height_at(fx, fz + 2.5) - fy)
		if f_slope > 1.55:
			continue
		var fnrm := Vector3(
			-(height_at(fx + 1.5, fz) - height_at(fx - 1.5, fz)) * 0.12,
			1.0,
			-(height_at(fx, fz + 1.5) - height_at(fx, fz - 1.5)) * 0.12
		).normalized()
		var fyaw: float = rng.randf() * TAU
		var u_roll: float = rng.randf()
		var vt: float = rng.randf_range(0.88, 1.15)
		var ucol := Color(vt, vt, vt, 1.0)
		if u_roll < 0.34:
			var sc_f: float = rng.randf_range(1.05, 1.95)
			_append_coupled_inst(fern_buf, fnrm, fyaw, sc_f, sc_f * rng.randf_range(0.85, 1.15), Vector3(fx, fy - 0.05, fz), ucol)
			fern_n += 1
		elif u_roll < 0.56:
			var sc_l: float = rng.randf_range(0.95, 1.65)
			_append_coupled_inst(lady_buf, fnrm, fyaw, sc_l, sc_l * rng.randf_range(0.90, 1.20), Vector3(fx, fy - 0.05, fz), ucol)
			lady_n += 1
		elif u_roll < 0.78:
			var sc_h: float = rng.randf_range(1.10, 2.05)
			_append_coupled_inst(heath_buf, fnrm, fyaw, sc_h, sc_h * rng.randf_range(0.75, 1.10), Vector3(fx, fy - 0.04, fz), ucol)
			heath_n += 1
		elif u_roll < 0.94:
			var sc_sp: float = rng.randf_range(0.90, 1.55)
			_append_coupled_inst(spike_buf, fnrm, fyaw, sc_sp * 0.85, sc_sp * 1.25, Vector3(fx, fy - 0.04, fz), ucol)
			spike_n += 1
		elif not on_mesa_f and f_slope < 0.95:
			var sc_lg: float = rng.randf_range(2.6, 4.6)
			_append_coupled_inst(log_buf, fnrm, fyaw, sc_lg, rng.randf_range(0.75, 1.20), Vector3(fx, fy - 0.04, fz), ucol)
			log_n += 1

	_spawn_coupled_pair(flora_root, "NH_CathedralCedarVet", cedar_vet_pair, cedar_bark_mat, cedar_leaf_mat, cedar_vet_buf, cedar_vet_n, 1600.0, true)
	_spawn_coupled_pair(flora_root, "NH_CathedralCedarMat", cedar_mat_pair, cedar_bark_mat, cedar_leaf_mat, cedar_mat_buf, cedar_mat_n, 1400.0, true)
	_spawn_coupled_pair(flora_root, "NH_CedarSaplings", cedar_sap_pair, cedar_bark_mat, cedar_leaf_mat, cedar_sap_buf, cedar_sap_n, 480.0, false)
	_spawn_coupled_pair(flora_root, "TerraceCypresses", cypress_pair, spruce_bark_mat, cypress_leaf_mat, cypress_buf, cypress_n, 1200.0, true)
	_spawn_coupled_pair(flora_root, "NH_SilverBirch", birch_pair, birch_bark_mat, birch_leaf_mat, birch_buf, birch_n, 1200.0, true)
	_spawn_coupled_pair(flora_root, "NH_GoldenLarch", larch_pair, larch_bark_mat, larch_leaf_mat, larch_buf, larch_n, 1300.0, true)
	_spawn_coupled_pair(flora_root, "SummitOasisCherryBlossoms", cherry_pair, cherry_bark_mat, cherry_leaf_mat, cherry_buf, cherry_n, 1200.0, true)

	_spawn_coupled_single(flora_root, "NH_SwordFerns", fern_mesh, fern_mat, fern_buf, fern_n, 340.0)
	_spawn_coupled_single(flora_root, "NH_LadyFerns", lady_mesh, lady_mat, lady_buf, lady_n, 340.0)
	_spawn_coupled_pair(flora_root, "NH_AlpineHeath", heath_pair, heath_bark_mat, heath_leaf_mat, heath_buf, heath_n, 340.0, false)
	_spawn_coupled_single(flora_root, "NH_FireweedSpikes", spike_mesh, spike_mat, spike_buf, spike_n, 340.0)
	_spawn_coupled_pair(flora_root, "NH_NurseLogs", log_pair, log_bark_mat, fern_mat, log_buf, log_n, 380.0, false)

	stats["tree_instances"] = cedar_vet_n + cedar_mat_n + cedar_sap_n + cypress_n + birch_n + larch_n + cherry_n
	stats["shrub_instances"] = fern_n + lady_n + heath_n + spike_n + log_n
	stats["grass_clumps"] = 12000 # Live streamed `GrassNear`/`GrassMid`/`GrassFar`/`GrassPlume` via `biome_testbed_grass.gd`!
	var _keep_grass_sh := GRASS_SHADER


static func _srgb_to_lin_vec3(c: Color) -> Vector3:
	var lin := c.srgb_to_linear()
	return Vector3(lin.r, lin.g, lin.b)


static func _make_coupled_bark_mat(tex_path: String, tint_srgb: Color, wind_amp: float, tex_cache: Dictionary, fade_range: Vector2 = Vector2.ZERO) -> Material:
	var sm := ShaderMaterial.new()
	sm.shader = BARK_SHADER
	var has_t: bool = FileAccess.file_exists(tex_path)
	sm.set_shader_parameter("has_tex", has_t)
	if has_t:
		sm.set_shader_parameter("albedo_tex", KratorKmat._tex(tex_path, tex_cache))
	sm.set_shader_parameter("colour", _srgb_to_lin_vec3(tint_srgb) * 1.14)
	sm.set_shader_parameter("flip_v", true)
	sm.set_shader_parameter("srgb_vcol", true)
	sm.set_shader_parameter("wind_uv2", wind_amp > 0.001)
	sm.set_shader_parameter("wind_a", wind_amp)
	sm.set_shader_parameter("dist_fade", fade_range)
	return sm


static func _make_coupled_leaf_mat(tex_path: String, tint_srgb: Color, flip_v_flag: bool, sway_amp: float, fade_range: Vector2, tex_cache: Dictionary) -> Material:
	var sm := ShaderMaterial.new()
	sm.shader = FOLIAGE_SHADER
	var has_t: bool = FileAccess.file_exists(tex_path)
	sm.set_shader_parameter("has_tex", has_t)
	if has_t:
		sm.set_shader_parameter("albedo_tex", KratorKmat._tex(tex_path, tex_cache))
	sm.set_shader_parameter("colour", _srgb_to_lin_vec3(tint_srgb) * 1.26)
	sm.set_shader_parameter("flip_v", flip_v_flag)
	sm.set_shader_parameter("alpha_test", 0.36)
	sm.set_shader_parameter("srgb_vcol", true)
	sm.set_shader_parameter("coupled_tree", sway_amp > 0.001)
	sm.set_shader_parameter("sway_a", sway_amp)
	sm.set_shader_parameter("sway_c", 0.0)
	sm.set_shader_parameter("sway_w", Vector3(0.0, 1.0, 0.0))
	sm.set_shader_parameter("dist_fade", fade_range)
	sm.set_shader_parameter("back_light", 0.30)
	return sm


static func _append_coupled_inst(buf: PackedFloat32Array, up_n: Vector3, yaw: float, sxz: float, sy: float, pos: Vector3, col: Color) -> void:
	var up := up_n.normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := up.cross(fwd)
	if right.length_squared() < 1e-5:
		right = Vector3.RIGHT
	else:
		right = right.normalized()
	fwd = right.cross(up).normalized()
	var bx := right * sxz
	var by := up * sy
	var bz := fwd * sxz
	buf.append_array(PackedFloat32Array([
		bx.x, by.x, bz.x, pos.x,
		bx.y, by.y, bz.y, pos.y,
		bx.z, by.z, bz.z, pos.z,
		col.r, col.g, col.b, col.a,
	]))


## a scatter's instances without those on the northern trail, or so near that a wagon would brush them
static func _off_the_trail(all: PackedFloat32Array) -> PackedFloat32Array:
	var buf := PackedFloat32Array()
	for i: int in range(0, all.size(), 16):
		if trail_mask_at(all[i + 3], all[i + 11]) < 0.1:
			buf.append_array(all.slice(i, i + 16))
	return buf


static func _spawn_coupled_single(parent: Node3D, node_name: String, mesh: ArrayMesh, mat: Material, all: PackedFloat32Array, count: int, r_end: float, cast_sh: bool = false) -> void:
	var buf := _off_the_trail(all)
	count = buf.size() / 16
	if mesh == null or count <= 0:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = false
	mm.mesh = mesh
	mm.instance_count = count
	mm.buffer = buf
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.visibility_range_end = r_end
	mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.set_meta("krator", {"id": node_name, "kit": "skywatch-flora", "name": node_name, "label": node_name, "count": count})
	parent.add_child(mmi)


static func _spawn_coupled_pair(parent: Node3D, prefix: String, pair: Array, bark_mat: Material, leaf_mat: Material, buf: PackedFloat32Array, count: int, r_end: float, cast_sh: bool) -> void:
	if count <= 0:
		return
	if pair[0] != null:
		_spawn_coupled_single(parent, prefix + "_Bark", pair[0] as ArrayMesh, bark_mat, buf, count, r_end, false)
	if pair[1] != null:
		_spawn_coupled_single(parent, prefix + "_Leaf", pair[1] as ArrayMesh, leaf_mat, buf, count, r_end, cast_sh)


static func _build_nh_tree_pair(kind: String, seed_v: int) -> Array:
	# Unit space: ground at y = 0 (skirt extends to y = -0.05 so trunks NEVER float on slopes!), apex at y = 1.0, crown width = 1.0
	var sb := SurfaceTool.new()
	sb.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sl := SurfaceTool.new()
	sl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v

	if kind == "sapling":
		_nh_add_limb(sb, Vector3(0.0, -0.05, 0.0), Vector3(0.01, 0.88, -0.01), 0.036, 0.011, 6, 3, Vector3(0.015, 0.0, -0.01), 1.0, 0.35, 0.14)
		for b: int in range(6):
			var a: float = float(b) * 2.39996 + 0.3
			var y0: float = 0.26 + 0.105 * float(b)
			var p0 := Vector3(0.0, y0, 0.0)
			var r_out: float = 0.30 * (1.0 - 0.11 * float(b))
			var p1 := Vector3(cos(a) * r_out, y0 + 0.14, sin(a) * r_out)
			_nh_add_limb(sb, p0, p1, 0.016, 0.006, 4, 2, Vector3(0.0, 0.015, 0.0), 0.65, 0.18, 0.0)
			_nh_add_leaf_spray(sl, p0.lerp(p1, 0.55), (p1 - p0 + Vector3(0.0, 0.16, 0.0)).normalized(), 0.34, 0.34, 3, 0.48, 0.16, b * 7)
		_nh_add_leaf_spray(sl, Vector3(0.01, 0.87, -0.01), Vector3(0.08, 1.0, 0.08).normalized(), 0.30, 0.32, 3, 0.42, 0.08, 99)

	elif kind == "cypress":
		# Stately Columnar Highland Cypress / Juniper: prominent furrowed lower bole (`0..0.22`) + full central timber core + ascending foliage whorls!
		_nh_add_limb(sb, Vector3(0.0, -0.06, 0.0), Vector3(0.0, 0.92, 0.0), 0.095, 0.016, 8, 5, Vector3(0.008, 0.0, -0.006), 1.0, 0.55, 0.24)
		var whorls_c: int = 11
		for wc: int in range(whorls_c):
			var tw: float = float(wc) / float(whorls_c - 1)
			var yc: float = lerpf(0.16, 0.88, tw)
			var prof: float = sin(clampf(tw * 0.88 + 0.12, 0.0, 1.0) * PI) * 0.82 + 0.18 * (1.0 - tw)
			var span_c: float = 0.42 * prof
			var arms_c: int = 5 if wc < whorls_c - 2 else 4
			for mc: int in range(arms_c):
				var ac: float = float(wc) * 1.18 + TAU * float(mc) / float(arms_c)
				var p0c := Vector3(0.0, yc, 0.0)
				var p1c := Vector3(cos(ac) * span_c, yc + 0.09 * (1.0 - 0.35 * tw), sin(ac) * span_c)
				_nh_add_limb(sb, p0c, p1c, 0.032 * (1.0 - 0.55 * tw), 0.008, 4, 2, Vector3(0.0, 0.015, 0.0), 0.80, 0.30, 0.0)
				var bdir_c := (p1c - p0c + Vector3(0.0, 0.36, 0.0)).normalized()
				_nh_add_leaf_spray(sl, p0c.lerp(p1c, 0.48), bdir_c, 0.36 * (1.0 - 0.22 * tw), 0.34 * (1.0 - 0.20 * tw), 3, 0.44, 0.04, wc * 17 + mc)
		for ap_c: int in range(4):
			var aac: float = TAU * float(ap_c) / 4.0 + 0.4
			_nh_add_leaf_spray(sl, Vector3(0.0, 0.89, 0.0), Vector3(cos(aac) * 0.30, 0.95, sin(aac) * 0.30).normalized(), 0.22, 0.24, 2, 0.24, 0.02, 401 + ap_c)

	elif kind in ["conifer_vet", "conifer_mat", "larch"]:
		var is_vet: bool = (kind == "conifer_vet")
		var is_larch: bool = (kind == "larch")
		var r_base: float = 0.068 if is_vet else (0.046 if is_larch else 0.052)
		var butt: float = 0.28 if is_vet else 0.16
		var lean := Vector3(rng.randf_range(-0.03, 0.03), 0.0, rng.randf_range(-0.03, 0.03))
		_nh_add_limb(sb, Vector3(0.0, -0.05, 0.0), Vector3(lean.x, 0.95, lean.z), r_base, 0.010, 7, 5, lean * 0.5, 1.0, 0.48, butt)
		var whorls: int = 10 if is_vet else 8
		for w: int in range(whorls):
			var tw2: float = float(w) / float(whorls - 1)
			var y: float = lerpf(0.22 if is_vet else 0.18, 0.91, tw2)
			var span: float = lerpf(0.46, 0.11, pow(tw2, 0.84))
			var n_arm: int = 5 if w < whorls - 2 else 4
			for m: int in range(n_arm):
				var a2: float = float(w) * 1.07 + TAU * float(m) / float(n_arm)
				var p0_2 := Vector3(lean.x * y, y, lean.z * y)
				var droop_y: float = -0.045 + 0.07 * tw2 if not is_larch else -0.02 + 0.08 * tw2
				var p1_2 := p0_2 + Vector3(cos(a2) * span, droop_y, sin(a2) * span)
				var b_dir := (p1_2 - p0_2).normalized()
				_nh_add_limb(sb, p0_2, p1_2, r_base * 0.32 * (1.0 - 0.52 * tw2), 0.006, 4, 2, Vector3(0.0, -0.02, 0.0), 0.76, 0.22, 0.0)
				for sp_i: int in range(3):
					var ts: float = lerpf(0.22, 0.84, float(sp_i) / 2.0)
					var sp_pos := p0_2.lerp(p1_2, ts)
					var sp_w: float = lerpf(0.32, 0.20, tw2) * (1.0 - 0.12 * float(sp_i))
					var sp_h: float = lerpf(0.34, 0.19, tw2) * (0.96 - 0.10 * float(sp_i))
					var lat_yaw: float = (float(sp_i % 2) - 0.5) * 0.28
					var s_dir := (b_dir.rotated(Vector3.UP, lat_yaw) + Vector3(0.0, 0.06 + 0.12 * tw2, 0.0)).normalized()
					_nh_add_leaf_spray(sl, sp_pos, s_dir, sp_w, sp_h, 2, 0.28, 0.16 if not is_larch else 0.12, w * 19 + m * 3 + sp_i)
		for ap: int in range(4):
			var aa: float = TAU * float(ap) / 4.0 + 0.35
			_nh_add_leaf_spray(sl, Vector3(lean.x, 0.92, lean.z), Vector3(cos(aa) * 0.40, 0.92, sin(aa) * 0.40).normalized(), 0.19, 0.21, 2, 0.20, 0.05, 301 + ap)

	else:
		# Forked Broadleaf (`Silver Birch` & `Blossoming Mountain Cherry`): sculpted trunk + spreading boughs + full cupped sprays!
		var fork_y: float = 0.38
		var bow_t := Vector3(0.02, 0.0, -0.015)
		var p_fork := Vector3(bow_t.x, fork_y, bow_t.z)
		_nh_add_limb(sb, Vector3(0.0, -0.05, 0.0), p_fork, 0.056, 0.038, 7, 3, bow_t * 0.6, 1.0, 0.86, 0.22)
		var n_limbs: int = 7
		for b2: int in range(n_limbs):
			var ab: float = float(b2) * 2.39996 + 0.25
			var elev: float = rng.randf_range(0.60, 0.80)
			var span_b: float = rng.randf_range(0.22, 0.34)
			var p_end := Vector3(cos(ab) * span_b + bow_t.x, elev, sin(ab) * span_b + bow_t.z)
			_nh_add_limb(sb, p_fork, p_end, 0.025, 0.006, 5, 3, Vector3(cos(ab) * 0.03, 0.04, sin(ab) * 0.03), 0.86, 0.42, 0.0)
			for s: int in range(3):
				var t_s: float = 0.56 + 0.22 * float(s)
				var sp_p := p_fork.lerp(p_end, t_s) + Vector3(cos(ab + float(s) * 0.7) * 0.04, 0.03, sin(ab + float(s) * 0.7) * 0.04)
				var out_d := (sp_p - Vector3(bow_t.x, fork_y * 0.85, bow_t.z) + Vector3(0.0, 0.28, 0.0)).normalized()
				_nh_add_leaf_spray(sl, sp_p, out_d, 0.42, 0.38, 3, 0.56, 0.16, b2 * 29 + s)
		_nh_add_leaf_spray(sl, Vector3(bow_t.x, 0.83, bow_t.z), Vector3(0.0, 1.0, 0.0), 0.44, 0.38, 3, 0.52, 0.08, 503)

	sb.generate_normals()
	sl.generate_normals()
	return [sb.commit(), sl.commit()]


static func _build_nh_understory_pair(ut: String) -> Array:
	var sb := SurfaceTool.new()
	sb.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sl := SurfaceTool.new()
	sl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var has_b := false
	var has_l := false

	if ut in ["fern", "lady"]:
		has_l = true
		var n_fr: int = 9
		for f: int in range(n_fr):
			var a: float = TAU * float(f) / float(n_fr) + (0.18 if (f & 1) == 1 else 0.0)
			var pitch: float = (0.34 if ut == "fern" else 0.48) + 0.22 * float(f % 3)
			_nh_add_leaf_spray(sl, Vector3(0.0, 0.03, 0.0), Vector3(cos(a), pitch, sin(a)).normalized(), 0.30, 0.54, 2, 0.26, 0.32, f * 13)
	elif ut == "shrub":
		has_b = true; has_l = true
		for b: int in range(5):
			var a2: float = TAU * float(b) / 5.0 + 0.3
			var p1 := Vector3(cos(a2) * 0.34, 0.58 + 0.10 * float(b % 2), sin(a2) * 0.34)
			_nh_add_limb(sb, Vector3(0.0, -0.04, 0.0), p1, 0.028, 0.009, 4, 2, Vector3(cos(a2) * 0.04, 0.03, sin(a2) * 0.04), 0.90, 0.28, 0.0)
			_nh_add_leaf_spray(sl, p1 * 0.86, (p1 + Vector3(0.0, 0.32, 0.0)).normalized(), 0.38, 0.34, 3, 0.54, 0.14, b * 17)
	elif ut == "spike":
		has_l = true
		for s_i: int in range(6):
			var aspk: float = TAU * float(s_i) / 6.0 + 0.25
			var r_s: float = 0.08 + 0.10 * float(s_i % 3)
			_nh_add_leaf_spray(sl, Vector3(cos(aspk) * r_s, 0.02, sin(aspk) * r_s), Vector3(cos(aspk) * 0.20, 0.98, sin(aspk) * 0.20).normalized(), 0.26, 0.72, 2, 0.38, 0.04, s_i * 19)
	else: # log
		has_b = true; has_l = true
		_nh_add_limb(sb, Vector3(-0.48, 0.08, -0.04), Vector3(0.48, 0.06, 0.05), 0.11, 0.075, 7, 3, Vector3(0.0, 0.02, 0.02), 1.0, 1.0, 0.0)
		for fl: int in range(3):
			var xl: float = -0.22 + 0.22 * float(fl)
			_nh_add_leaf_spray(sl, Vector3(xl, 0.15, 0.0), Vector3(0.15 * float(fl - 1), 0.85, 0.35).normalized(), 0.22, 0.28, 2, 0.42, 0.22, fl * 11)

	var mb: ArrayMesh = null
	var ml: ArrayMesh = null
	if has_b:
		sb.generate_normals()
		mb = sb.commit()
	if has_l:
		sl.generate_normals()
		ml = sl.commit()
	return [mb, ml]


static func _nh_add_limb(
		st: SurfaceTool, p0: Vector3, p1: Vector3, r0: float, r1: float,
		sides: int, segs: int, bow: Vector3, stiff0: float, stiff1: float,
		buttress: float = 0.0, shade_base: float = 0.72) -> void:
	var dir_main: Vector3 = p1 - p0
	var len_m: float = maxf(dir_main.length(), 1e-4)
	var axis: Vector3 = dir_main / len_m
	var ref: Vector3 = Vector3.RIGHT if absf(axis.y) > 0.92 else Vector3.UP
	var u: Vector3 = axis.cross(ref).normalized()
	var v: Vector3 = axis.cross(u).normalized()
	var rings: Array = []
	var uvs_y: Array[float] = []
	var stiffs: Array[float] = []
	var shades: Array[float] = []
	for i: int in range(segs + 1):
		var t: float = float(i) / float(segs)
		var ctr: Vector3 = p0.lerp(p1, t) + bow * (4.0 * t * (1.0 - t))
		var rad: float = lerpf(r0, r1, pow(t, 0.82))
		var ring: Array[Vector3] = []
		for s: int in range(sides):
			var ang: float = TAU * float(s) / float(sides)
			var fl: float = 1.0
			if buttress > 0.01 and t < 0.38:
				var bt: float = 1.0 - t / 0.38
				fl += buttress * bt * bt * maxf(0.0, cos(ang * 5.0))
			ring.append(ctr + (u * cos(ang) + v * sin(ang)) * (rad * fl))
		rings.append(ring)
		uvs_y.append(t * len_m * 2.2)
		var coupled_give: float = smoothstep(0.18, 0.65, ctr.y) * clampf(ctr.y, 0.0, 0.95) * (1.0 - lerpf(stiff0, stiff1, t) * 0.55)
		stiffs.append(clampf(1.0 - coupled_give, 0.0, 1.0))
		shades.append(lerpf(shade_base, 1.0, smoothstep(0.0, 0.45, t)))
	var coupled_phase: float = -1.0

	for i: int in range(segs):
		var ra: Array = rings[i]
		var rb: Array = rings[i + 1]
		var c0 := Color(shades[i], shades[i], shades[i])
		var c1 := Color(shades[i + 1], shades[i + 1], shades[i + 1])
		for s: int in range(sides):
			var ns: int = (s + 1) % sides
			var u0: float = float(s) / float(sides) * 2.0
			var u1: float = float(s + 1) / float(sides) * 2.0
			var p00: Vector3 = ra[s]; var p10: Vector3 = ra[ns]
			var p01: Vector3 = rb[s]; var p11: Vector3 = rb[ns]
			var mid_ang: float = (float(s) + 0.5) / float(sides) * TAU
			var ctr_m: Vector3 = 0.25 * (p00 + p10 + p01 + p11) - ((u * cos(mid_ang) + v * sin(mid_ang)) * maxf(r0, r1))
			var fn: Vector3 = (p00 - p11).cross(p00 - p10)
			if fn.dot(0.333 * (p00 + p10 + p11) - ctr_m) < 0.0:
				st.set_color(c0); st.set_uv(Vector2(u0, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], coupled_phase)); st.add_vertex(p00)
				st.set_color(c1); st.set_uv(Vector2(u1, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], coupled_phase)); st.add_vertex(p11)
				st.set_color(c0); st.set_uv(Vector2(u1, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], coupled_phase)); st.add_vertex(p10)
				st.set_color(c0); st.set_uv(Vector2(u0, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], coupled_phase)); st.add_vertex(p00)
				st.set_color(c1); st.set_uv(Vector2(u0, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], coupled_phase)); st.add_vertex(p01)
				st.set_color(c1); st.set_uv(Vector2(u1, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], coupled_phase)); st.add_vertex(p11)
			else:
				st.set_color(c0); st.set_uv(Vector2(u0, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], coupled_phase)); st.add_vertex(p00)
				st.set_color(c0); st.set_uv(Vector2(u1, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], coupled_phase)); st.add_vertex(p10)
				st.set_color(c1); st.set_uv(Vector2(u1, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], coupled_phase)); st.add_vertex(p11)
				st.set_color(c0); st.set_uv(Vector2(u0, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], coupled_phase)); st.add_vertex(p00)
				st.set_color(c1); st.set_uv(Vector2(u1, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], coupled_phase)); st.add_vertex(p11)
				st.set_color(c1); st.set_uv(Vector2(u0, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], coupled_phase)); st.add_vertex(p01)


static func _nh_add_leaf_spray(
		st: SurfaceTool, pivot: Vector3, out_dir: Vector3, card_w: float, card_h: float,
		n_cards: int, spread_rad: float, droop: float, seed_i: int) -> void:
	var dir: Vector3 = (out_dir.normalized() + Vector3(0.0, -droop, 0.0)).normalized()
	var sky_bias := Vector3.UP
	var face_n: Vector3 = sky_bias - dir * sky_bias.dot(dir)
	if face_n.length_squared() < 1e-5:
		face_n = Vector3.RIGHT - dir * dir.x
	face_n = face_n.normalized()
	var side_x: Vector3 = dir.cross(face_n).normalized()
	var basis := Basis(side_x, dir, face_n)

	for k: int in range(n_cards):
		var f: float = 0.0 if n_cards == 1 else (float(k) / float(n_cards - 1) - 0.5) * 2.0
		var fan_a: float = -f * spread_rad
		var cup_a: float = 0.24 * (-1.0 if (k % 2 == 1) else 1.0) * (0.0 if n_cards == 1 else 1.0)
		var roll_a: float = (fmod(float(seed_i * 17 + k * 31) * 0.137, 1.0) - 0.5) * 0.34
		var c_bas: Basis = basis * Basis(Vector3.FORWARD, fan_a) * Basis(Vector3.RIGHT, cup_a) * Basis(Vector3.UP, roll_a)
		var hw: float = card_w * 0.5
		var bend: float = card_h * 0.20
		var p_b0: Vector3 = pivot + c_bas * Vector3(-hw, -0.02 * card_h, 0.0)
		var p_b1: Vector3 = pivot + c_bas * Vector3( hw, -0.02 * card_h, 0.0)
		var p_m0: Vector3 = pivot + c_bas * Vector3(-hw * 1.04, 0.52 * card_h, bend * 0.32)
		var p_m1: Vector3 = pivot + c_bas * Vector3( hw * 1.04, 0.52 * card_h, bend * 0.32)
		var p_t0: Vector3 = pivot + c_bas * Vector3(-hw * 0.82, card_h, bend)
		var p_t1: Vector3 = pivot + c_bas * Vector3( hw * 0.82, card_h, bend)
		var nrm: Vector3 = (c_bas.z + Vector3(0.0, 0.45, 0.0)).normalized()
		var c_root := Color(0.74, 0.76, 0.72)
		var c_mid := Color(0.94, 0.96, 0.92)
		var c_tip := Color(1.08, 1.08, 1.02)

		st.set_normal(nrm)
		st.set_color(c_root); st.set_uv(Vector2(0.0, 0.02)); st.add_vertex(p_b0)
		st.set_color(c_root); st.set_uv(Vector2(1.0, 0.02)); st.add_vertex(p_b1)
		st.set_color(c_mid);  st.set_uv(Vector2(1.0, 0.52)); st.add_vertex(p_m1)

		st.set_color(c_root); st.set_uv(Vector2(0.0, 0.02)); st.add_vertex(p_b0)
		st.set_color(c_mid);  st.set_uv(Vector2(1.0, 0.52)); st.add_vertex(p_m1)
		st.set_color(c_mid);  st.set_uv(Vector2(0.0, 0.52)); st.add_vertex(p_m0)

		st.set_color(c_mid);  st.set_uv(Vector2(0.0, 0.52)); st.add_vertex(p_m0)
		st.set_color(c_mid);  st.set_uv(Vector2(1.0, 0.52)); st.add_vertex(p_m1)
		st.set_color(c_tip);  st.set_uv(Vector2(0.92, 0.98)); st.add_vertex(p_t1)

		st.set_color(c_mid);  st.set_uv(Vector2(0.0, 0.52)); st.add_vertex(p_m0)
		st.set_color(c_tip);  st.set_uv(Vector2(0.92, 0.98)); st.add_vertex(p_t1)
		st.set_color(c_tip);  st.set_uv(Vector2(0.08, 0.98)); st.add_vertex(p_t0)


static func _spawn_mmi_colored(
		parent: Node3D, node_name: String, mesh: Mesh, mat: Material,
		xfs: Array[Transform3D], cols: PackedColorArray, cast_sh: bool = false, vis_end: float = 240.0) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	var count: int = mini(xfs.size(), cols.size())
	mm.instance_count = count
	for i: int in count:
		mm.set_instance_transform(i, xfs[i])
		mm.set_instance_color(i, cols[i])
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if vis_end > 0.0:
		mmi.visibility_range_end = vis_end
		mmi.visibility_range_end_margin = 20.0
	parent.add_child(mmi)
	return mmi

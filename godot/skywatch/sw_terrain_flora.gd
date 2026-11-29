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
		h = maxf(h, mesa_y)

	# Expanded Fully-Walled Town Bench (`Karavan-Peṭ`, x = -96..+96, z = +168..+336, level at y = +2.8 m)
	var tw_dx: float = absf(x) / 108.0
	var tw_dz: float = absf(z - 252.0) / 94.0
	var tw_d: float = maxf(tw_dx, tw_dz)
	if tw_d < 1.18:
		var tw_w: float = 1.0 - smoothstep(0.95, 1.18, tw_d)
		h = lerpf(h, 2.8, tw_w)

	# Northern Mesa-Approach Curtain Wall Footings (`x = ±48.0, z = 54..168`) & NW Gate Trail (`x = -72, z = 136..170`)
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
	if absf(x + 72.0) < 11.0 and z >= 134.0 and z <= 170.0:
		var nwg_w: float = 1.0 - smoothstep(5.5, 11.0, absf(x + 72.0))
		var nwg_y: float = lerpf(2.4, 2.8, smoothstep(136.0, 164.0, z))
		h = lerpf(h, nwg_y, nwg_w)

	# Outlying West Agricultural Terrace (`x = -236..-108, z = 180..338`, level at `y = +2.2 m` + Windmill Knoll at `(-154, 196)`)
	var wf_dx: float = absf(x + 172.0) / 64.0
	var wf_dz: float = absf(z - 259.0) / 79.0
	var wf_d: float = maxf(wf_dx, wf_dz)
	if wf_d < 1.18:
		var wf_w: float = 1.0 - smoothstep(0.92, 1.18, wf_d)
		h = lerpf(h, 2.2, wf_w)
	var d_wm_w: float = Vector2(x + 154.0, z - 196.0).length()
	if d_wm_w < 19.0:
		h = lerpf(h, 2.8, 1.0 - smoothstep(11.0, 19.0, d_wm_w))
	if x >= -116.0 and x <= -94.0 and absf(z - 276.0) < 14.0:
		var rw_t: float = clampf((-x - 98.0) / 16.0, 0.0, 1.0)
		var rw_w: float = 1.0 - smoothstep(7.5, 14.0, absf(z - 276.0))
		h = lerpf(h, lerpf(2.8, 2.2, rw_t), rw_w)

	# Outlying East Agricultural Terrace (`x = +108..+236, z = 180..338`, level at `y = +2.0 m`)
	var ef_dx: float = absf(x - 172.0) / 64.0
	var ef_dz: float = absf(z - 259.0) / 79.0
	var ef_d: float = maxf(ef_dx, ef_dz)
	if ef_d < 1.18:
		var ef_w: float = 1.0 - smoothstep(0.92, 1.18, ef_d)
		h = lerpf(h, 2.0, ef_w)
	if x >= 94.0 and x <= 116.0 and absf(z - 276.0) < 14.0:
		var re_t: float = clampf((x - 98.0) / 16.0, 0.0, 1.0)
		var re_w: float = 1.0 - smoothstep(7.5, 14.0, absf(z - 276.0))
		h = lerpf(h, lerpf(2.8, 2.0, re_t), re_w)

	# Southern Royal Jimjam Pass Highway (`z = 340..535`) & Stepped South-Highway Farm Benches
	if z >= 344.0 and z <= 536.0:
		var hx_s: float = highway_center_x(z)
		var hy_s: float = highway_elevation(z)
		# Upper South Farm Bench (`z = 350..408`, flanking both sides of the highway at `y = +1.2 m` with wide natural shoulder)
		var sf1_dx: float = absf(x - hx_s) / 138.0
		var sf1_dz: float = absf(z - 379.0) / 31.0
		var sf1_d: float = maxf(sf1_dx, sf1_dz)
		if sf1_d < 1.24:
			h = lerpf(h, 1.2, 1.0 - smoothstep(0.88, 1.24, sf1_d))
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


func road_mask_at(x: float, z: float) -> float:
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
	# Main North-South Processional, Bazaar & Royal Jimjam Pass Highway (`z = 52..536 m`!)
	if z > 52.0 and z < 536.0:
		var road_x: float = highway_center_x(z)
		var half_rw: float = 6.4 if (z > 164.0 and z < 338.0) else (5.4 if z >= 338.0 else 4.8)
		var dx: float = absf(x - road_x)
		m = maxf(m, 1.0 - smoothstep(half_rw, half_rw + 2.6, dx))
	# Gate-to-Gate East-West Farm & Caravan Avenue (`z = 276.0`, `x = -224..+224 m`)
	if absf(x) < 226.0 and absf(z - 276.0) < 7.2:
		var ew_hw: float = 4.8 if absf(x) < 98.0 else 4.0
		m = maxf(m, 1.0 - smoothstep(ew_hw, ew_hw + 2.2, absf(z - 276.0)))
	# Walled Town Internal Cross-Streets (`z = 204` & `z = 314`), Pomerium Ring Lane & Caravanserai Forecourt
	if z > 172.0 and z < 332.0 and absf(x) < 90.0:
		var d_cross: float = minf(absf(z - 204.0), absf(z - 314.0))
		m = maxf(m, (1.0 - smoothstep(3.2, 5.2, d_cross)) * 0.92)
		var d_pom_x: float = absf(absf(x) - 84.0)
		var d_pom_z: float = minf(absf(z - 175.5), absf(z - 328.5))
		var d_pom: float = minf(d_pom_x, d_pom_z)
		if absf(x) <= 86.5 and z >= 173.5 and z <= 330.5:
			m = maxf(m, (1.0 - smoothstep(2.4, 4.2, d_pom)) * 0.78)
	if x > 14.0 and x < 54.0 and z > 210.0 and z < 244.0:
		m = maxf(m, 0.85)
	# Outlying West & East Farmstead Spur Tracks (`x = ±152`, `z = 194..326`) + South Highway Farm Tracks (`z = 380, 430`)
	if z > 192.0 and z < 328.0:
		var d_fspur: float = minf(absf(x + 152.0), absf(x - 152.0))
		m = maxf(m, (1.0 - smoothstep(2.4, 4.2, d_fspur)) * 0.75)
	if z > 372.0 and z < 438.0:
		var hx_f: float = highway_center_x(z)
		if absf(x - hx_f) < 108.0:
			var d_sfspur: float = minf(absf(z - 380.0), absf(z - 430.0))
			m = maxf(m, (1.0 - smoothstep(2.4, 4.2, d_sfspur)) * 0.75)
	# Forecourt plaza stone paving (`z ~ 92 m`) + Ground-Level Mesa Basement Cart Spur (`x = -20, z = 76..99`) + NW Priory Forest Gate trail (`x = -72, z = 136..176`)
	var d_fc: float = Vector2(x * 0.85, z - 91.5).length()
	m = maxf(m, 1.0 - smoothstep(20.0, 27.0, d_fc))
	if z > 93.0 and z < 101.5 and x > -23.5 and x < 2.0:
		m = maxf(m, (1.0 - smoothstep(2.8, 4.4, absf(z - 97.2))) * 0.92)
	if z > 76.0 and z < 99.5 and absf(x + 20.0) < 5.8:
		m = maxf(m, (1.0 - smoothstep(3.4, 5.6, absf(x + 20.0))) * 0.94)
	if z > 136.0 and z < 176.0 and absf(x + 72.0) < 6.4:
		m = maxf(m, (1.0 - smoothstep(3.8, 6.2, absf(x + 72.0))) * 0.88)
	return clampf(m, 0.0, 1.0)


static func is_mesa_basement_portal_quad(cx_m: float, cz_m: float) -> bool:
	# 1. Ground-Level South Cliff-Foot Cart & Porter Freight Portal (`x = -24..-16 m, z = 68..84 m`, floor `y = +4.52 m`)
	if cx_m > -24.0 and cx_m < -16.0 and cz_m > 68.0 and cz_m < 84.0:
		return true
	# 2. Upper Mesa Cloister Basement Stairwell (`x = +24..+28 m, z = +20..+40 m`, descending from `y = +28.02 m` to `+16.52 m`)
	if cx_m > 24.0 and cx_m < 28.0 and cz_m > 20.0 and cz_m < 40.0:
		return true
	return false


func field_mask_at(x: float, z: float) -> float:
	if road_mask_at(x, z) > 0.16:
		return 0.0
	var f: float = 0.0
	# West & East Agricultural Terrace ploughed contour strips outside walled `jj_farm_field` plots
	if absf(x) > 112.0 and absf(x) < 228.0 and z > 186.0 and z < 332.0:
		var wx: float = 1.0 - smoothstep(52.0, 58.0, absf(absf(x) - 170.0))
		var wz: float = 1.0 - smoothstep(66.0, 73.0, absf(z - 259.0))
		f = maxf(f, wx * wz)
	# South-Highway Upper & Lower Farm Terrace ploughed strips
	if z > 356.0 and z < 450.0:
		var hx: float = highway_center_x(z)
		var dx_h: float = absf(x - hx)
		if dx_h > 15.0 and dx_h < 116.0:
			var wsx: float = (1.0 - smoothstep(104.0, 116.0, dx_h)) * smoothstep(14.0, 19.0, dx_h)
			var wsz: float = 1.0 - smoothstep(41.0, 47.0, absf(z - 403.0))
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
			var rmask: float = road_mask_at(x, z)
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


func _build_lush_flora_and_grass(flora_root: Node3D, repo_root: String) -> void:
	var tex_cache: Dictionary = {}
	var oid_tex: String = repo_root + "/godot/data/biome-testbed/oidong/valley/tex"
	var nh_tex: String = repo_root + "/biomes/nhighlands/tex"

	var trunk_mat := _make_bark_mat(oid_tex + "/bark.cedar.albedo.webp", tex_cache)
	var leaf_green_mat := _make_leaf_mat(oid_tex + "/leaf.small.albedo.webp", Color(0.68, 0.92, 0.58), tex_cache)
	var leaf_blossom_mat := _make_leaf_mat(oid_tex + "/cherrybloom.albedo.webp", Color(1.0, 0.86, 0.90), tex_cache)
	var cypress_mat := _make_leaf_mat(oid_tex + "/leaf.moss.albedo.webp", Color(0.32, 0.62, 0.34), tex_cache)
	var fern_mat := _make_leaf_mat(nh_tex + "/frond.albedo.webp", Color(0.55, 0.88, 0.46), tex_cache)

	var cedar_trunk_mesh: ArrayMesh = _build_tree_trunk_mesh(1.0)
	var cedar_crown_mesh: ArrayMesh = _build_tree_crown_mesh(3, 2.6, 5.2)
	var cherry_crown_mesh: ArrayMesh = _build_tree_crown_mesh(2, 3.1, 3.8)
	var cypress_crown_mesh: ArrayMesh = _build_cypress_mesh()
	var fern_clump_mesh: ArrayMesh = _build_fern_clump_mesh()

	var cedar_xfs: Array[Transform3D] = []
	var cherry_xfs: Array[Transform3D] = []
	var cypress_xfs: Array[Transform3D] = []
	var fern_xfs: Array[Transform3D] = []

	var rng := RandomNumberGenerator.new()
	rng.seed = 8921470

	# 1. Lush Valley Groves around the foot of the Mesa (`rad > 88 m`) + Open Mesa-Rim Cedar/Cherry Pocket Groves!
	for _i: int in range(680):
		var ang: float = rng.randf() * TAU
		var rad: float = rng.randf_range(88.0, 360.0)
		var tx: float = cos(ang) * rad
		var tz: float = sin(ang) * rad
		if road_mask_at(tx, tz) > 0.12 or field_mask_at(tx, tz) > 0.08:
			continue
		# Keep Expanded Walled Town (`[-105..+105, 160..345]`), Mesa-Entrance Curtain Walls (`x = ±48, z = 44..170`), Farm Terraces & Stepwell clear
		if absf(tx) < 105.0 and tz > 158.0 and tz < 346.0:
			continue
		if absf(absf(tx) - 48.0) < 9.5 and tz > 44.0 and tz < 170.0:
			continue
		if absf(tx + 72.0) < 9.0 and tz > 132.0 and tz < 170.0:
			continue
		if absf(tx) >= 105.0 and absf(tx) < 234.0 and tz > 178.0 and tz < 340.0:
			continue
		if tz >= 346.0 and tz < 485.0 and absf(tx - highway_center_x(tz)) < 124.0:
			continue
		if Vector2(tx - 38.8, tz - 101.5).length() < 12.5:
			continue
		var rz: float = river_center_z(tx)
		if absf(tz - rz) < 16.5 and absf(tx) < 190.0:
			continue
		var ty: float = height_at(tx, tz)
		if ty < -28.0 or ty > 8.5:
			continue
		var slope_dy: float = absf(height_at(tx + 3.0, tz) - ty) + absf(height_at(tx, tz + 3.0) - ty)
		if slope_dy > 2.8:
			continue
		var sc: float = rng.randf_range(0.85, 1.50)
		var xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc * rng.randf_range(0.92, 1.18), sc)), Vector3(tx, ty - 0.15, tz))
		if rng.randf() < 0.28:
			cherry_xfs.append(xf)
		else:
			cedar_xfs.append(xf)

	# 1b. Cultivated Blossoming Apricot/Cherry Orchards bordering the West & East Outlying Farm Terraces!
	for side_s: float in [-1.0, 1.0]:
		for ox_off: float in [206.0, 215.0, 224.0]:
			for oz_i: int in range(6):
				var ox: float = side_s * ox_off
				var oz: float = 192.0 + float(oz_i) * 8.6
				var oy: float = height_at(ox, oz)
				var osc: float = rng.randf_range(0.82, 1.04)
				cherry_xfs.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(osc, osc * 0.96, osc)), Vector3(ox, oy - 0.12, oz)))

	# 2. Formal Mesa-Crown Cloister Cypresses & Blossom Trees solidly grounded on the `y = +28.0 m` Mesa & Forecourt!
	var terrace_spots: Array = [
		Vector3(-28.0, 4.5, 84.0), Vector3(28.0, 4.5, 84.0),
		Vector3(-30.0, 4.5, 102.0), Vector3(26.0, 4.5, 99.0),
		Vector3(-18.0, MESA_TOP_Y, 42.0), Vector3(18.0, MESA_TOP_Y, 42.0),
		Vector3(-52.0, MESA_TOP_Y, 24.0), Vector3(52.0, MESA_TOP_Y, 24.0),
		Vector3(-53.0, MESA_TOP_Y, -10.0), Vector3(53.0, MESA_TOP_Y, -10.0),
		Vector3(-14.0, MESA_TOP_Y, -46.0), Vector3(14.0, MESA_TOP_Y, -46.0),
		Vector3(-46.0, MESA_TOP_Y, -38.0), Vector3(46.0, MESA_TOP_Y, -38.0),
	]
	for tsp_v: Variant in terrace_spots:
		var tsp: Vector3 = tsp_v as Vector3
		var csc: float = rng.randf_range(0.95, 1.25)
		cypress_xfs.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(csc, csc * 1.15, csc)), tsp))

	# Grounded ferns & lush shrubs on valley slopes AND on outer grassy lawns of the Mesa Crown (`y = 28.0 m`)!
	for _j: int in range(1350):
		var on_mesa_f: bool = rng.randf() < 0.16
		var r_f: float = rng.randf_range(49.0, 61.0) if on_mesa_f else rng.randf_range(84.0, 285.0)
		var a_f: float = rng.randf() * TAU
		var fx: float = cos(a_f) * r_f
		var fz: float = sin(a_f) * r_f
		if road_mask_at(fx, fz) > 0.18 or field_mask_at(fx, fz) > 0.12:
			continue
		if absf(fx) < 104.0 and fz > 160.0 and fz < 344.0:
			continue
		if absf(absf(fx) - 48.0) < 8.0 and fz > 44.0 and fz < 170.0:
			continue
		if absf(fx + 72.0) < 7.5 and fz > 134.0 and fz < 170.0:
			continue
		if absf(fx) >= 104.0 and absf(fx) < 230.0 and fz > 180.0 and fz < 338.0:
			continue
		if fz >= 348.0 and fz < 460.0 and absf(fx - highway_center_x(fz)) < 118.0:
			continue
		var fy: float = height_at(fx, fz)
		if on_mesa_f and absf(fy - MESA_TOP_Y) > 0.25:
			continue
		if not on_mesa_f and (fy < -26.0 or fy > 8.5):
			continue
		var f_slope: float = absf(height_at(fx + 2.5, fz) - fy) + absf(height_at(fx, fz + 2.5) - fy)
		if f_slope > 1.55:
			continue
		var fsc: float = rng.randf_range(0.85, 1.45)
		fern_xfs.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(fsc, fsc, fsc)), Vector3(fx, fy - 0.12, fz)))

	var all_trunks: Array[Transform3D] = []
	all_trunks.append_array(cedar_xfs)
	all_trunks.append_array(cherry_xfs)

	_spawn_mmi(flora_root, "SummitOasisTreeTrunks", cedar_trunk_mesh, trunk_mat, all_trunks, Color.WHITE)
	_spawn_mmi(flora_root, "SummitOasisCedarCrowns", cedar_crown_mesh, leaf_green_mat, cedar_xfs, Color(0.75, 0.95, 0.65))
	_spawn_mmi(flora_root, "SummitOasisCherryBlossoms", cherry_crown_mesh, leaf_blossom_mat, cherry_xfs, Color(1.0, 0.88, 0.92))
	_spawn_mmi(flora_root, "TerraceCypresses", cypress_crown_mesh, cypress_mat, cypress_xfs, Color(0.65, 0.88, 0.62))
	_spawn_mmi(flora_root, "CliffAndStreamFerns", fern_clump_mesh, fern_mat, fern_xfs, Color(0.72, 0.94, 0.62))

	stats["tree_instances"] = cedar_xfs.size() + cherry_xfs.size() + cypress_xfs.size()
	stats["shrub_instances"] = fern_xfs.size()

	# 3. Wind-Rippled Emerald Meadow Grass Clumps across the Mesa Crown lawns & descending valley slopes!
	var grass_xfs: Array[Transform3D] = []
	var grass_cols := PackedColorArray()
	for _g: int in range(3800):
		var on_mesa_g: bool = rng.randf() < 0.22
		var rg: float = rng.randf_range(34.0, 62.0) if on_mesa_g else rng.randf_range(82.0, 260.0)
		var ag: float = rng.randf() * TAU
		var gx: float = cos(ag) * rg
		var gz: float = sin(ag) * rg
		if road_mask_at(gx, gz) > 0.18:
			continue
		# Exclude Mesa outbuilding & basement stairwell footprints so grass never pokes inside indoor halls!
		if on_mesa_g:
			if absf(gx + 40.5) < 8.5 and absf(gz - 8.0) < 11.5:
				continue
			if absf(gx - 40.5) < 8.5 and absf(gz - 8.0) < 11.5:
				continue
			if Vector2(gx + 29.5, gz + 27.5).length() < 12.5:
				continue
			if Vector2(gx - 30.5, gz + 26.5).length() < 12.0:
				continue
			if gx > 22.5 and gx < 29.5 and gz > 18.0 and gz < 41.5:
				continue
		if gx > -27.5 and gx < -12.5 and gz > 66.0 and gz < 86.5:
			continue
		if absf(gx) < 104.0 and gz > 160.0 and gz < 344.0:
			continue
		if absf(absf(gx) - 48.0) < 7.5 and gz > 44.0 and gz < 170.0:
			continue
		if field_mask_at(gx, gz) > 0.20:
			continue
		if absf(gz - river_center_z(gx)) < 15.0 and absf(gx) < 190.0:
			continue
		var gy: float = height_at(gx, gz)
		if on_mesa_g and absf(gy - MESA_TOP_Y) > 0.22:
			continue
		if not on_mesa_g and (gy < -25.0 or gy > 8.5):
			continue
		var gslope: float = absf(height_at(gx + 2.0, gz) - gy) + absf(height_at(gx, gz + 2.0) - gy)
		if gslope > 1.9:
			continue
		var gsc: float = rng.randf_range(0.85, 1.55)
		grass_xfs.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(gsc, gsc, gsc)), Vector3(gx, gy - 0.04, gz)))
		var g_var: float = rng.randf()
		grass_cols.append(Color(lerpf(0.12, 0.24, g_var), lerpf(0.32, 0.48, g_var), lerpf(0.09, 0.16, g_var), 1.0))

	var gmesh: ArrayMesh = _build_grass_tuft_mesh()
	var gmat := StandardMaterial3D.new()
	gmat.vertex_color_use_as_albedo = true
	gmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	gmat.roughness = 0.72
	gmat.backlight_enabled = true
	gmat.backlight = Color(0.28, 0.45, 0.16)
	_spawn_mmi_colored(flora_root, "LushMeadowGrass", gmesh, gmat, grass_xfs, grass_cols)
	stats["grass_clumps"] = grass_xfs.size()
	var _unused_sh := GRASS_SHADER


static func _make_bark_mat(tex_path: String, tex_cache: Dictionary) -> Material:
	if FileAccess.file_exists(tex_path):
		var sm := ShaderMaterial.new()
		sm.shader = BARK_SHADER
		sm.set_shader_parameter("albedo_tex", KratorKmat._tex(tex_path, tex_cache))
		sm.set_shader_parameter("has_tex", true)
		sm.set_shader_parameter("flip_v", false)
		return sm
	var fb := StandardMaterial3D.new()
	fb.albedo_color = Color(0.30, 0.20, 0.13)
	fb.roughness = 0.88
	return fb


static func _make_leaf_mat(tex_path: String, fallback_col: Color, tex_cache: Dictionary) -> Material:
	if FileAccess.file_exists(tex_path):
		var sm := ShaderMaterial.new()
		sm.shader = FOLIAGE_SHADER
		sm.set_shader_parameter("albedo_tex", KratorKmat._tex(tex_path, tex_cache))
		sm.set_shader_parameter("has_tex", true)
		sm.set_shader_parameter("flip_v", false)
		sm.set_shader_parameter("alpha_test", 0.36)
		sm.set_shader_parameter("sway_a", 0.05)
		sm.set_shader_parameter("back_light", 0.34)
		return sm
	var fb := StandardMaterial3D.new()
	fb.albedo_color = fallback_col
	fb.cull_mode = BaseMaterial3D.CULL_DISABLED
	fb.roughness = 0.68
	return fb


static func _spawn_mmi(parent: Node3D, node_name: String, mesh: Mesh, mat: Material, xfs: Array[Transform3D], inst_col: Color) -> void:
	if xfs.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i: int in xfs.size():
		mm.set_instance_transform(i, xfs[i])
		mm.set_instance_color(i, inst_col)
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.set_meta("krator", {"id": node_name, "kit": "skywatch-flora", "name": node_name, "label": node_name, "count": xfs.size()})
	parent.add_child(mmi)


static func _spawn_mmi_colored(parent: Node3D, node_name: String, mesh: Mesh, mat: Material, xfs: Array[Transform3D], cols: PackedColorArray) -> void:
	if xfs.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i: int in xfs.size():
		mm.set_instance_transform(i, xfs[i])
		mm.set_instance_color(i, cols[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)


static func _build_tree_trunk_mesh(h_scale: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs: int = 7
	var h: float = 5.4 * h_scale
	var r0: float = 0.36
	var r1: float = 0.12
	for i: int in range(segs):
		var a0: float = TAU * float(i) / float(segs)
		var a1: float = TAU * float(i + 1) / float(segs)
		var p00 := Vector3(cos(a0) * r0, 0.0, sin(a0) * r0)
		var p01 := Vector3(cos(a1) * r0, 0.0, sin(a1) * r0)
		var p10 := Vector3(cos(a0) * r1, h, sin(a0) * r1)
		var p11 := Vector3(cos(a1) * r1, h, sin(a1) * r1)
		var nm := Vector3(cos((a0 + a1) * 0.5), 0.1, sin((a0 + a1) * 0.5)).normalized()
		for it: Array in [[p00, Vector2(0.0, 0.0)], [p10, Vector2(0.0, 2.0)], [p11, Vector2(1.0, 2.0)], [p00, Vector2(0.0, 0.0)], [p11, Vector2(1.0, 2.0)], [p01, Vector2(1.0, 0.0)]]:
			st.set_normal(nm)
			st.set_color(Color.WHITE)
			st.set_uv(it[1] as Vector2)
			st.add_vertex(it[0] as Vector3)
	return st.commit()


static func _build_tree_crown_mesh(tiers: int, base_r: float, crown_h: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for t: int in range(tiers):
		var tf: float = float(t) / float(maxi(1, tiers))
		var y_b: float = 2.6 + tf * (crown_h * 0.65)
		var rad: float = base_r * lerpf(1.0, 0.52, tf)
		var ch: float = crown_h * 0.52
		var planes: int = 5
		for pi: int in range(planes):
			var ang: float = PI * float(pi) / float(planes) + float(t) * 0.55
			var rx := Vector3(cos(ang) * rad, 0.0, sin(ang) * rad)
			var p00: Vector3 = Vector3(0.0, y_b, 0.0) - rx
			var p01: Vector3 = Vector3(0.0, y_b, 0.0) + rx
			var p10: Vector3 = Vector3(0.0, y_b + ch, 0.0) - rx * 0.35
			var p11: Vector3 = Vector3(0.0, y_b + ch, 0.0) + rx * 0.35
			var nm := Vector3(-sin(ang), 0.55, cos(ang)).normalized()
			for it: Array in [[p00, Vector2(0.0, 1.0)], [p10, Vector2(0.15, 0.0)], [p11, Vector2(0.85, 0.0)], [p00, Vector2(0.0, 1.0)], [p11, Vector2(0.85, 0.0)], [p01, Vector2(1.0, 1.0)]]:
				st.set_normal(nm)
				st.set_color(Color.WHITE)
				st.set_uv(it[1] as Vector2)
				st.add_vertex(it[0] as Vector3)
	return st.commit()


static func _build_cypress_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h: float = 9.2
	var planes: int = 6
	for pi: int in range(planes):
		var ang: float = PI * float(pi) / float(planes)
		var rx := Vector3(cos(ang) * 1.15, 0.0, sin(ang) * 1.15)
		var p00: Vector3 = Vector3(0.0, 0.4, 0.0) - rx
		var p01: Vector3 = Vector3(0.0, 0.4, 0.0) + rx
		var p_top := Vector3(0.0, h, 0.0)
		var nm := Vector3(-sin(ang), 0.35, cos(ang)).normalized()
		for it: Array in [[p00, Vector2(0.0, 1.0)], [p_top, Vector2(0.5, 0.0)], [p01, Vector2(1.0, 1.0)]]:
			st.set_normal(nm)
			st.set_color(Color.WHITE)
			st.set_uv(it[1] as Vector2)
			st.add_vertex(it[0] as Vector3)
	return st.commit()


static func _build_fern_clump_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fronds: int = 6
	for fi: int in range(fronds):
		var ang: float = TAU * float(fi) / float(fronds)
		var fwd := Vector3(cos(ang), 0.52, sin(ang)).normalized()
		var sde := Vector3(-sin(ang), 0.0, cos(ang)) * 0.55
		var p0: Vector3 = -sde * 0.4
		var p1: Vector3 = sde * 0.4
		var p2: Vector3 = fwd * 1.45 - sde
		var p3: Vector3 = fwd * 1.45 + sde
		for it: Array in [[p0, Vector2(0.2, 1.0)], [p2, Vector2(0.0, 0.0)], [p3, Vector2(1.0, 0.0)], [p0, Vector2(0.2, 1.0)], [p3, Vector2(1.0, 0.0)], [p1, Vector2(0.8, 1.0)]]:
			st.set_normal(Vector3.UP)
			st.set_color(Color.WHITE)
			st.set_uv(it[1] as Vector2)
			st.add_vertex(it[0] as Vector3)
	return st.commit()


static func _build_grass_tuft_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var blades: int = 5
	for bi: int in range(blades):
		var ang: float = TAU * float(bi) / float(blades) + 0.3
		var off := Vector3(cos(ang) * 0.22, 0.0, sin(ang) * 0.22)
		var lean := Vector3(cos(ang) * 0.28, 0.68, sin(ang) * 0.28)
		var tang := Vector3(-sin(ang) * 0.06, 0.0, cos(ang) * 0.06)
		var b0: Vector3 = off - tang
		var b1: Vector3 = off + tang
		var b_tip: Vector3 = off + lean
		st.set_normal(Vector3.UP)
		st.set_color(Color(0.75, 0.75, 0.75, 1.0))
		st.add_vertex(b0)
		st.set_normal(Vector3.UP)
		st.set_color(Color(1.15, 1.22, 1.0, 1.0))
		st.add_vertex(b_tip)
		st.set_normal(Vector3.UP)
		st.set_color(Color(0.75, 0.75, 0.75, 1.0))
		st.add_vertex(b1)
	return st.commit()

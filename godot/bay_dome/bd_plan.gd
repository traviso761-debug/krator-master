extends RefCounted
## THE PLEASURE DOME OF THE BAY — CANONICAL SPATIAL PLAN & DATA
## Frame: Origin (0, 0) = center of xa_pleasure_dome_bay (-20, -564 in Erehwon City).
## +X = East, +Z = South (toward Landing Ghat, Sultan's Barge & Erehwon City across Lake Erehwon), +Y = Up.
## Y = 0.0 m = Lake Erehwon water surface (-520.0 m in Erehwon / Xanadu Sphere).

const ORIGIN_EREHWON := Vector2(-20.0, -564.0)
const LAKE_LVL_EREHWON := -520.0
const SITE_PX := Vector2(841.0, 1507.9)
const PRESSURE := 1.70

# Canonical Elevations (metres above Lake Erehwon Y = 0.0)
const Y_LAKE := 0.0
const Y_GHAT := 0.55            # Royal Landing Ghat & Submerged Grotto boat-dock
const Y_UNDERCROFT := 1.05      # Banquet Grotto ledges, Oil-Dynamo Room, Feast Servery
const Y_MID_LANDING := 3.80     # Grand Water-Stair mid-belvedere landing
const Y_CANAL := 6.62           # Raised reflective lily canals on plaza terrace
const Y_PLAZA := 7.05           # Bay Islet main garden plaza & crazy-paving courts
const Y_PAVILION := 7.45        # West Tea Pavilion & East Baradari floor
const Y_PODIUM := 9.05          # Great Stepped Podium deck, Peristyle & Rotunda main floor
const Y_POOL_FLOOR := 8.55      # Rotunda lowest concentric ring around pool
const Y_POOL_WATER := 8.48      # Central turquoise mirror-pool surface
const Y_GALLERY := 17.05        # Upper Ring Gallery & Royal Feast/Musicians' Balcony (+8.0 m above rotunda)
const Y_PERISTYLE_TOP := 17.85  # Outer peristyle architrave & roof deck
const Y_SPRINGING := 24.85      # Base of 32-gore turquoise & glass skylight dome
const Y_OCULUS := 41.05         # Crown of glazed oculus
const Y_FINIAL_TOP := 48.60     # Tip of gilded lotus finial spire

# Radial Architecture of the Great Pavilion
const R_POOL := 4.65            # Central turquoise mirror-pool radius
const R_INNER_COLS := 11.15     # Structural ring of 8 veined black marble columns supporting the Upper Gallery
const R_GALLERY_IN := 11.05     # Inner balustrade edge of Upper Ring Gallery (seated directly on 8-column ring beam!)
const R_ROTUNDA_IN := 14.80     # Rotunda interior drum wall radius (D = 29.6 m)
const R_ROTUNDA_OUT := 16.05    # Rotunda exterior drum wall radius (1.25 m thick stone wall!)
const R_PERISTYLE := 22.80      # Ring of 24 fluted white-over-black outer peristyle columns
const R_PODIUM_TOP := 24.60     # Top podium deck outer edge
const R_PODIUM_BASE := 28.60    # Lowest stepped circular plinth edge on plaza

# Site Landmark Coordinates (aligned with Erehwon town-laid.json!)
const POS_GHAT := Vector2(0.0, 67.0)
const POS_BARGE := Vector2(0.0, 81.5)
const POS_TEAHOUSE := Vector2(-42.0, 12.0)
const POS_BARADARI := Vector2(44.0, 12.0)
const POS_BRIDGE_C := Vector2(31.5, 12.0)
const POS_SEAGATE := Vector2(0.0, -34.0)
const POS_DYNAMO := Vector2(-14.5, -2.0)
const POS_SERVERY := Vector2(14.5, -2.0)
const POS_SERVANT_STAIR := Vector2(13.6, -11.4)

# Portal & Window Parameters
const PORTAL_Z_IN := 15.20
const PORTAL_Z_OUT := 19.60
const PERISTYLE_N := 24
const DOME_GORES := 32


## Analytic heightfield for Bay Islet + Lake Erehwon basin + distant southern Erehwon amphitheatre backdrop.
## Carefully recessed under the Dome Undercroft, Sea-Gate boat channel, Ghat stair corridor, and lily coves
## so built masonry & water never Z-fight or clip with terrain!
static func islet_height(x: float, z: float) -> float:
	# 1. Organic island lobe combining central dome mound + West Tea headland + East Baradari spur
	var d_main := Vector2(x / 66.0, (z - 4.0) / 56.0).length()
	var d_west := Vector2((x + 42.0) / 24.0, (z - 12.0) / 22.0).length()
	var d_east := Vector2((x - 44.0) / 24.0, (z - 12.0) / 22.0).length()
	var d_south := Vector2(x / 24.0, (z - 48.0) / 22.0).length()

	# Subtle rocky shoreline undulation
	var ang := atan2(z, x)
	var wob := 0.055 * sin(ang * 5.0 + 0.6) + 0.035 * cos(ang * 9.0 - 0.8) + 0.02 * sin(x * 0.11 + z * 0.09)
	var d_eff := minf(minf(d_main + wob, d_west + wob * 0.5), minf(d_east + wob * 0.5, d_south + wob * 0.3))

	# Island rises steeply from lakebed (-5.2 m) to plaza terrace (+6.96 m, 9 cm below paved slabs)
	var island_w := 1.0 - smoothstep(0.76, 1.12, d_eff)
	var h := lerpf(-5.2, Y_PLAZA - 0.10, island_w)

	# Rocky coastal shelf terraces near waterline
	var shore_band := smoothstep(0.82, 0.96, d_eff) * (1.0 - smoothstep(0.96, 1.14, d_eff))
	h += shore_band * (1.2 + 0.8 * sin(x * 0.23) * cos(z * 0.19))

	# 2. Carve central Undercroft footprint (r < 27.2 m) down to -1.8 m so grotto water, dynamo & servery sit clean
	var r0 := Vector2(x, z).length()
	var core_cut := 1.0 - smoothstep(23.5, 29.0, r0)
	h = lerpf(h, -2.0, core_cut)

	# 3. Carve North Sea-Gate boat channel (z < -8 m, |x| < 11 m) & Twin Undercroft Descent Stair trenches!
	if z < -4.0:
		var ch_x := 1.0 - smoothstep(7.5, 13.5, absf(x))
		var ch_z := smoothstep(-5.0, -14.0, z)
		h = lerpf(h, -3.2, ch_x * ch_z)
		# Carve NW and NE descent stair trenches cleanly below stair ramp (x around +-13.5, z in -38..-20)
		var st_x := 1.0 - smoothstep(2.8, 5.2, absf(absf(x) - 13.5))
		var st_z := smoothstep(-40.0, -37.0, z) * (1.0 - smoothstep(-21.0, -16.0, z))
		var st_ramp := lerpf(Y_PLAZA - 0.5, Y_UNDERCROFT - 0.9, clampf((z + 38.0) / 14.0, 0.0, 1.0))
		h = lerpf(h, minf(h, st_ramp), st_x * st_z)

	# 4. Carve West Lily Cove right under the cantilevered West Tea Pavilion deck (x < -44, z > +15)
	var cove_w := (1.0 - smoothstep(0.0, 14.0, Vector2(x + 54.0, z - 24.0).length()))
	h = lerpf(h, -2.2, cove_w * 0.95)

	# 5. Carve East Lily Canal trench between Main Plaza and East Baradari (x in 27.5..35.5, z in -16..+32)
	var canal_x := 1.0 - smoothstep(3.2, 5.8, absf(x - 31.5))
	var canal_z := (1.0 - smoothstep(22.0, 29.0, absf(z - 10.0)))
	h = lerpf(h, 5.4, canal_x * canal_z * island_w)

	# 6. Carve South Ghat & Water-Stair corridor (|x| < 16, z > 36) smoothly with zero sharp flanking creases!
	if z > 32.0:
		var gx := 1.0 - smoothstep(10.8, 22.5, absf(x))
		var gz_top := smoothstep(35.0, 44.0, z)
		var ramp_y := lerpf(Y_PLAZA - 0.35, -2.6, clampf((z - 40.0) / 29.0, 0.0, 1.0))
		h = lerpf(h, minf(h, ramp_y), gx * gz_top)
		# Gently round the outer south-west & south-east shoulders flanking the stair so no triangular crease forms
		var shoulder_x := smoothstep(10.0, 18.0, absf(x)) * (1.0 - smoothstep(26.0, 40.0, absf(x)))
		var shoulder_z := smoothstep(38.0, 48.0, z) * (1.0 - smoothstep(64.0, 74.0, z))
		var terr_y := lerpf(Y_PLAZA - 1.2, -1.6, clampf((z - 42.0) / 26.0, 0.0, 1.0))
		h = lerpf(h, minf(h, terr_y + 0.45 * sin(x * 0.22)), shoulder_x * shoulder_z * 0.65)

	# 7. Distant Lake Erehwon craggy volcanic caldera rims & Southern Erehwon Amphitheatre / Citadel bluff (z > +320 m)
	var r_far := Vector2(x, z).length()
	if z > 300.0:
		var south_rise := smoothstep(325.0, 760.0, z)
		# Multi-octave ridged caldera silhouette (craggy, never smooth sine humps!)
		var crag1 := 1.0 - absf(sin(x * 0.0085 + z * 0.0032 + 0.5))
		var crag2 := 1.0 - absf(sin(x * 0.021 - z * 0.009 + 1.4))
		var crag3 := 1.0 - absf(cos(x * 0.047 + z * 0.023 - 0.7))
		var ridge := crag1 * 42.0 + crag2 * 22.0 + crag3 * 9.5 - 24.0
		# Steep terraced amphitheatre benches for Erehwon City across the southern bay
		var amph_bowl := exp(-pow(x / 310.0, 2.0)) * smoothstep(350.0, 580.0, z) * (1.0 - smoothstep(580.0, 740.0, z))
		# Monumental Citadel bluff prominence on south-west heights (-190, +565)
		var cit_bluff := 76.0 * exp(-pow((x + 190.0) / 185.0, 2.0)) * smoothstep(420.0, 640.0, z)
		var hills := -5.2 + south_rise * (148.0 + ridge) + cit_bluff - amph_bowl * 22.0
		h = maxf(h, hills)
	elif r_far > 490.0:
		# Craggy volcanic caldera peaks ringing the northern, eastern & western horizons of Lake Erehwon
		var rim := smoothstep(490.0, 940.0, r_far)
		var c1 := 1.0 - absf(sin(ang * 5.0 + 0.8 + r_far * 0.0018))
		var c2 := 1.0 - absf(sin(ang * 11.0 - 0.5 - r_far * 0.0031))
		var c3 := 1.0 - absf(cos(ang * 23.0 + 1.7 + r_far * 0.0055))
		var c4 := 1.0 - absf(sin(ang * 41.0 - 1.2))
		var peaks := c1 * 68.0 + c2 * 34.0 + c3 * 16.0 + c4 * 7.5 - 28.0
		# Subtle volcanic shoulder terraces near lake rim
		var h_cal := -5.2 + pow(rim, 1.15) * (132.0 + peaks)
		h = maxf(h, h_cal)

	return h


## Open-world Bay Islet local heightfield (`lx, lz` relative to `ORIGIN_EREHWON = (-20, -564)`, `0.0` = `LAKE_LVL = -520.0 m`).
## Identical to `islet_height` across the entire Bay Islet, Undercroft grotto (-2.0 m), North Sea-Gate boat channel (-3.2 m),
## West Lily Cove (-2.2 m), East Lily Canal (+5.4 m), and South Water-Stair, while omitting the standalone scene's distant
## caldera backdrop hills (`z > 300` / `r_far > 490`) so it blends smoothly into open-world Lake Erehwon.
static func open_world_islet_height(x: float, z: float) -> float:
	var r_far := Vector2(x, z).length()
	if r_far > 135.0:
		return -5.2
	return islet_height(x, z)


const TRIM_LOT_IDS := {
	"er:lm:1042": true, # xa_pleasure_dome_bay stand-in
	"er:lm:1043": true, # xa_ghat stand-in
	"er:lm:1044": true, # xa_teahouse stand-in on Bay Islet
	"er:lm:1045": true, # xa_baradari stand-in on Bay Islet
}
const ISLET_TRIM_BOX := Rect2(-98.0, -644.0, 160.0, 178.0)


## Removes the old single-lot kit stand-ins (`xa_pleasure_dome_bay`, islet `xa_ghat`, `xa_teahouse`, `xa_baradari`,
## islet garden tiles, and duplicate `er:boat:royal` barge) when mounting the full 5-zone Pleasure Dome of the Bay.
static func trim_erehwon_laid(laid: Dictionary) -> Dictionary:
	if OS.get_cmdline_user_args().has("--no-bay-dome"):
		return laid
	var out := laid.duplicate()
	out["lots"] = (laid.get("lots", []) as Array).filter(func(q: Dictionary) -> bool:
		if TRIM_LOT_IDS.has(str(q.get("id", ""))):
			return false
		return not ISLET_TRIM_BOX.has_point(Vector2(float(q.get("x", 0.0)), float(q.get("z", 0.0)))))
	out["boats"] = (laid.get("boats", []) as Array).filter(func(b: Dictionary) -> bool:
		if str(b.get("id", "")) == "er:boat:royal":
			return false
		return not ISLET_TRIM_BOX.has_point(Vector2(float(b.get("x", 0.0)), float(b.get("z", 0.0)))))
	return out


## Curated POIs for the standalone HUD & reference views
static func hud_pois() -> Array:
	return [
		{"label": "Bay Aerial (Day/Night)", "eye": [78.0, 48.0, 92.0], "target": [0.0, 18.0, 4.0]},
		{"label": "Lake Silhouette Vista", "eye": [42.0, 5.2, 178.0], "target": [0.0, 21.0, 0.0]},
		{"label": "Royal Landing Ghat", "walk": true, "walk_pos": Vector3(0.0, Y_GHAT + 0.1, 69.0), "yaw_deg": 0.0, "pitch_deg": 10.0},
		{"label": "Checkered Portal", "walk": true, "walk_pos": Vector3(0.0, Y_PODIUM + 0.1, 22.8), "yaw_deg": 0.0, "pitch_deg": 4.0},
		{"label": "Grand Rotunda", "walk": true, "walk_pos": Vector3(0.0, Y_PODIUM + 0.1, 12.6), "yaw_deg": 0.0, "pitch_deg": 8.0},
		{"label": "Upper Ring Gallery", "walk": true, "walk_pos": Vector3(2.2, Y_GALLERY + 0.1, 12.1), "yaw_deg": 0.0, "pitch_deg": -14.0},
		{"label": "West Tea Pavilion", "walk": true, "walk_pos": Vector3(-34.0, Y_PLAZA + 0.1, 18.0), "yaw_deg": 55.0, "pitch_deg": 2.0},
		{"label": "East Baradari & Bridge", "walk": true, "walk_pos": Vector3(24.0, Y_PLAZA + 0.1, 16.0), "yaw_deg": -72.0, "pitch_deg": 3.0},
		{"label": "Submerged Water-Grotto", "walk": true, "walk_pos": Vector3(-5.8, Y_UNDERCROFT + 0.1, -13.0), "yaw_deg": -160.0, "pitch_deg": -2.0},
		{"label": "Sultan's Oil-Dynamo Room", "walk": true, "walk_pos": Vector3(-11.5, Y_UNDERCROFT + 0.1, 3.0), "yaw_deg": 32.0, "pitch_deg": 0.0},
		{"label": "Royal Feast Servery", "walk": true, "walk_pos": Vector3(11.5, Y_UNDERCROFT + 0.1, 3.2), "yaw_deg": -32.0, "pitch_deg": 0.0},
	]

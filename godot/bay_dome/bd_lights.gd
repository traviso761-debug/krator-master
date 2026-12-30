extends RefCounted
## SKY-COUPLED ELECTRIFIED NIGHT LIGHTING RIG FOR THE PLEASURE DOME OF THE BAY
## Strict discipline:
##   - <= 8 shadow-casting lights across the entire island (keeps RTX 5060 fast & crisp!)
##   - Non-shadow bounce fills + ReflectionProbes for luminous warm marble & cool turquoise pools
##   - Zero volumetric_fog_emission_energy at all hours (zero night fog wash!)
##   - Smoothly driven by `night_w` (0.0 in bright day, 1.0 at night) so the Bay Islet blazes like
##     an electrified cut gemstone across dark Lake Erehwon (LORE.md:193)!

const Plan := preload("res://bay_dome/bd_plan.gd")

const COL_CHANDELIER := Color(1.0, 0.82, 0.50)   # warm 2900K Sultan's incandescent gold
const COL_COVE_GOLD := Color(1.0, 0.74, 0.34)    # dome & peristyle amber uplight
const COL_POOL_TURQ := Color(0.14, 0.86, 0.94)   # underwater turquoise mirror-pool & grotto caustics
const COL_DYNAMO_ARC := Color(0.32, 0.78, 1.0)   # electric dynamo blue-amber arc glow
const COL_WARM_HEARTH := Color(1.0, 0.68, 0.32)  # pavilion hearth & servery warmth

var _lights: Array = []   # [{node, day_e, night_e, above_ground}]
var _probes: Array = []   # [ReflectionProbe]
var _probe_rebake_frames := 0
var _shadow_count := 0


func build(parent: Node3D) -> Dictionary:
	var root := Node3D.new()
	root.name = "BayDomeLights"
	parent.add_child(root)

	var yd := Plan.Y_PODIUM
	var yu := Plan.Y_UNDERCROFT
	var y_gal := Plan.Y_GALLERY

	# ---- 1. GRAND ROTUNDA HERO ELECTRIFICATION (2 shadow casters + fills — STRICTLY 0.0 in bright daytime!) ----
	# Shadow #1: Monumental Chandelier Key — tuned for rich jewel-like chiaroscuro at night (zero floor washout!), OFF in daylight!
	_add_omni(root, "L_ChandelierMain", Vector3(0.0, 19.6, 0.0), COL_CHANDELIER, 0.0, 7.2, 42.0, true, 1.15, true)
	# Dome Sky-Glow Uplight (huge 42 m smooth range -> ZERO hard circular cutoff ring on the dome hemisphere!)
	_add_omni(root, "L_DomeUplight", Vector3(0.0, 29.8, 0.0), COL_COVE_GOLD, 0.0, 7.6, 42.0, false, 0.95, true)
	# Central Turquoise Mirror-Pool Underwater Caustic Uplight (cool cyan bounce on the 8 black columns at night!)
	_add_omni(root, "L_PoolCaustic", Vector3(0.0, yd + 1.15, 0.0), COL_POOL_TURQ, 0.0, 5.2, 18.0, false, 1.25, true)
	# Shadow #2: Checkered Portal & Greek-Key Runner Dramatic Entrance Accent (OFF by day!)
	_add_omni(root, "L_CheckeredPortal", Vector3(0.0, yd + 4.8, 17.6), COL_CHANDELIER, 0.0, 5.8, 19.0, true, 1.25, true)

	# 4 Peristyle Architectural Column-Grazing Uplights (cardinal/quadrant, non-shadow, warm amber gold at night only!)
	for a_deg: float in [45.0, 135.0, 225.0, 315.0]:
		var a := deg_to_rad(a_deg)
		_add_omni(root, "L_Peri_%d" % int(a_deg), Vector3(cos(a) * 19.8, yd + 3.2, sin(a) * 19.8), COL_COVE_GOLD, 0.0, 5.6, 22.0, false, 1.30, true)
	# Exterior Dome Flood Accent from North/South eaves so glazed turquoise gores & gold ribs gleam from 180 m out!
	_add_omni(root, "L_ExteriorDomeS", Vector3(0.0, 24.5, 22.0), COL_COVE_GOLD, 0.0, 8.2, 34.0, false, 1.15, true)
	_add_omni(root, "L_ExteriorDomeN", Vector3(0.0, 24.5, -22.0), COL_COVE_GOLD, 0.0, 6.8, 32.0, false, 1.15, true)

	# ---- 2. ROYAL LANDING GHAT, BARGE & GRAND WATER-STAIR (1 shadow caster + fills — ALL 0.0 in daylight!) ----
	# Shadow #3: Grand Water-Stair & Mid-Landing Illumination
	_add_omni(root, "L_WaterStairMid", Vector3(0.0, Plan.Y_MID_LANDING + 4.2, 53.5), COL_COVE_GOLD, 0.0, 7.6, 26.0, true, 1.25, true)
	# Ghat Beacons & Sultan's Royal Barge harbour glow
	_add_omni(root, "L_GhatBeaconW", Vector3(-13.8, Plan.Y_GHAT + 6.4, 87.5), COL_COVE_GOLD, 0.0, 7.0, 24.0, false, 1.25, true)
	_add_omni(root, "L_GhatBeaconE", Vector3(13.8, Plan.Y_GHAT + 6.4, 87.5), COL_COVE_GOLD, 0.0, 7.0, 24.0, false, 1.25, true)
	_add_omni(root, "L_RoyalBarge", Vector3(0.0, 3.6, Plan.POS_BARGE.y), COL_CHANDELIER, 0.0, 5.2, 18.0, false, 1.20, true)
	_add_omni(root, "L_Forecourt", Vector3(0.0, Plan.Y_PLAZA + 4.6, 34.0), COL_COVE_GOLD, 0.0, 5.6, 22.0, false, 1.25, true)

	# ---- 3. COMPANION PAVILIONS & WATER-BRIDGE (2 shadow casters + fills — ALL 0.0 in daylight!) ----
	# Shadow #4: West Tea & Perfume Pavilion warm hearth & cupola glow
	_add_omni(root, "L_TeaPavilion", Vector3(Plan.POS_TEAHOUSE.x, Plan.Y_PAVILION + 3.4, Plan.POS_TEAHOUSE.y), COL_WARM_HEARTH, 0.0, 6.8, 19.0, true, 1.25, true)
	# Shadow #5: East Musicians' & Stargazers' Baradari celestial core glow
	_add_omni(root, "L_EastBaradari", Vector3(Plan.POS_BARADARI.x, Plan.Y_PAVILION + 3.4, Plan.POS_BARADARI.y), COL_CHANDELIER, 0.0, 7.0, 19.0, true, 1.25, true)
	# East Lily Canal & Water-Bridge reflection glow
	_add_omni(root, "L_WaterBridge", Vector3(Plan.POS_BRIDGE_C.x, Plan.Y_PLAZA + 3.2, Plan.POS_BRIDGE_C.y), COL_COVE_GOLD, 0.0, 4.4, 16.0, false, 1.25, true)

	# ---- 4. SUBMERGED WATER-GROTTO, OIL-DYNAMO ROOM & FEAST SERVERY (3 shadow casters — enclosed undercroft!) ----
	# Shadow #6: Submerged Grotto underwater turquoise caustic bounce (deep cave under podium)
	_add_omni(root, "L_GrottoCaustic", Vector3(0.0, 2.35, -6.5), COL_POOL_TURQ, 2.4, 7.8, 22.0, true, 1.25, false)
	_add_omni(root, "L_GrottoSouth", Vector3(0.0, 3.65, 6.5), COL_WARM_HEARTH, 1.4, 4.6, 16.0, false, 1.30, false)
	_add_omni(root, "L_SeaGateGlow", Vector3(0.0, 2.2, -28.0), COL_POOL_TURQ, 0.6, 5.0, 18.0, false, 1.30, false)

	# Shadow #7: Sultan's Oil-Dynamo Electric Room (blazing electric cyan + warm copper glow!)
	_add_omni(root, "L_DynamoArc", Vector3(-15.8, yu + 3.4, 0.0), COL_DYNAMO_ARC, 2.6, 7.0, 19.0, true, 1.25, false)
	_add_omni(root, "L_DynamoWarm", Vector3(-12.2, yu + 3.6, -2.5), COL_WARM_HEARTH, 1.8, 5.0, 15.5, false, 1.30, false)

	# Shadow #8: Royal Feast Servery & Ice Vault (warm golden copper lamps)
	_add_omni(root, "L_ServeryMain", Vector3(15.2, yu + 3.6, 0.5), COL_WARM_HEARTH, 2.8, 6.2, 19.0, true, 1.25, false)
	_add_omni(root, "L_ServantStair", Vector3(Plan.POS_SERVANT_STAIR.x, yd + 2.5, Plan.POS_SERVANT_STAIR.y), COL_WARM_HEARTH, 0.0, 3.2, 11.0, false, 1.35, true)

	# ---- 5. STRATEGIC REFLECTION PROBES (sized cleanly INSIDE chambers & past dome oculus -> ZERO cutoff ring or exterior bleed!) ----
	# Probe_Rotunda: spans X/Z = 28.4 m (strictly inside R_ROTUNDA_IN = 14.8 m!), Y = 6.0..44.0 m (past Y_OCULUS = 41.05 m!),
	# interior = false so daytime reflections capture crisp cool blue sky through the 16 crystal skylight gores!
	_add_probe(root, "Probe_Rotunda", Vector3(0.0, 25.0, 0.0), Vector3(28.4, 38.0, 28.4), false, 0.42)
	_add_probe(root, "Probe_Grotto", Vector3(0.0, 3.2, -5.0), Vector3(18.0, 6.8, 36.0), true, 0.55)
	_add_probe(root, "Probe_Dynamo", Vector3(-15.7, 3.4, 0.0), Vector3(13.0, 6.4, 24.5), true, 0.58)
	_add_probe(root, "Probe_Servery", Vector3(15.7, 3.4, 0.0), Vector3(13.0, 6.4, 24.5), true, 0.58)
	if y_gal < 0.0:
		pass

	return {"total_lights": _lights.size(), "shadow_lights": _shadow_count}


func _add_omni(parent: Node3D, nm: String, pos: Vector3, col: Color, day_e: float, night_e: float, rng: float, shadow: bool, atten := 1.30, above_ground := true) -> void:
	var l := OmniLight3D.new()
	l.name = nm
	l.position = pos
	l.light_color = col
	l.light_energy = day_e
	l.visible = day_e > 0.01
	l.omni_range = rng
	l.omni_attenuation = atten
	l.shadow_enabled = shadow
	if shadow:
		l.shadow_bias = 0.08
		l.shadow_normal_bias = 1.2
		l.omni_shadow_mode = OmniLight3D.SHADOW_CUBE
		_shadow_count += 1
	parent.add_child(l)
	_lights.append({"node": l, "day_e": day_e, "night_e": night_e, "above_ground": above_ground})


func _add_probe(parent: Node3D, nm: String, pos: Vector3, sz: Vector3, interior: bool, intensity: float) -> void:
	var rp := ReflectionProbe.new()
	rp.name = nm
	rp.position = pos
	rp.size = sz
	rp.interior = interior
	rp.intensity = intensity
	rp.box_projection = true
	rp.update_mode = ReflectionProbe.UPDATE_ONCE
	parent.add_child(rp)
	_probes.append(rp)


## Trigger a brief 2-frame ReflectionProbe refresh whenever Day <-> Night flips so reflections match the live hour!
func rebake_probes() -> void:
	_probe_rebake_frames = 3
	for rp: ReflectionProbe in _probes:
		if is_instance_valid(rp):
			rp.update_mode = ReflectionProbe.UPDATE_ALWAYS


func tick_probes() -> void:
	if _probe_rebake_frames > 0:
		_probe_rebake_frames -= 1
		if _probe_rebake_frames == 0:
			for rp: ReflectionProbe in _probes:
				if is_instance_valid(rp):
					rp.update_mode = ReflectionProbe.UPDATE_ONCE


## Smoothly updates all island lighting according to sky-coupled night weight (0 = bright day, 1 = full night).
func update_night(night_w: float) -> void:
	var nw := clampf(night_w, 0.0, 1.0)
	for rec: Dictionary in _lights:
		var l: OmniLight3D = rec["node"]
		var e := lerpf(float(rec["day_e"]), float(rec["night_e"]), nw)
		if nw < 0.005 and bool(rec.get("above_ground", true)):
			e = 0.0
		l.light_energy = e
		l.visible = e > 0.01


func get_above_ground_lights() -> Array:
	var out: Array = []
	for rec: Dictionary in _lights:
		if bool(rec.get("above_ground", true)):
			out.append(rec["node"])
	return out

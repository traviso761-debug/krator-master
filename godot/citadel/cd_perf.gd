extends RefCounted
## CITADEL PERFORMANCE & RUNTIME ORGANIZATION HELPERS (2026-12-30).
## Centralizes rendering quality tiers, empirically calibrated AreaLight3D -> SpotLight3D fast path,
## positional light distance/fog discipline, indoor directional-shadow tightening,
## safe MultiMesh shadow-twin cloning, and an O(1)-cached room spatial index.
## Every lever is individually reversible via --fx-off:
##   cd_fast_area   use calibrated wide SpotLight3D for unshadowed AreaLight3D fills
##   cd_opt_lamps   distance-fade positional lamps/shadows & default unrequested fog to 0
##   cd_opt_gi      half-resolution VoxelGI cone tracing
##   cd_opt_shd     medium positional/directional soft-shadow filter (16-tap vs 32-tap)
##   cd_opt_fog     64x64 volumetric fog froxel grid + skip volumetric fog outdoors
##   cd_opt_ssr     half-res 48-step SSR + skip SSR outdoors (water uses planar/sky shaders)
##   cd_opt_sun     disable sky.sun in sealed core zones (no outdoor zone visible); 75 m indoors

const Plan := preload("res://citadel/cd_plan.gd")

## Fully enclosed interior zones that receive zero direct directional sunlight from sky.sun.
const ENCLOSED_NO_SUN := ["wheel", "kitchen", "under", "way", "ice", "sea", "mint", "seals"]
## Core enclosed zones that cannot see exterior palace shells or hillside town from inside.
const NO_SHELLS := ["wheel", "kitchen", "under", "way", "ice", "sea", "mint", "seals"]


## Viewport & RenderingServer quality profile for standalone Citadel (called by citadel.gd `_fine`).
## Preserves 32-bit positional shadow atlas (needed by 150 m glass_sun spots) and roughness limiter.
static func apply_render_quality(vp: Viewport, on: bool) -> void:
	if vp != null:
		vp.positional_shadow_atlas_16_bits = not on
	RenderingServer.screen_space_roughness_limiter_set_active(true, 1.0 if on else 0.25, 0.40 if on else 0.18)
	var shd_q := RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM if (on and KFxSwitch.on("cd_opt_shd")) else (
		RenderingServer.SHADOW_QUALITY_SOFT_HIGH if on else RenderingServer.SHADOW_QUALITY_SOFT_LOW)
	RenderingServer.positional_soft_shadow_filter_set_quality(shd_q)
	RenderingServer.directional_soft_shadow_filter_set_quality(shd_q)
	RenderingServer.environment_set_ssr_half_size(true if KFxSwitch.on("cd_opt_ssr") else not on)
	RenderingServer.gi_set_use_half_resolution(true if KFxSwitch.on("cd_opt_gi") else not on)
	if on:
		var fog_sz := 64 if KFxSwitch.on("cd_opt_fog") else 112
		RenderingServer.environment_set_volumetric_fog_volume_size(fog_sz, fog_sz)


## Environment-level SSR defaults in citadel.gd `_setup_environment`.
static func tune_environment(env: Environment) -> void:
	env.ssr_max_steps = 48 if KFxSwitch.on("cd_opt_ssr") else 96


## True when any currently visible zone is outdoors (so sky.sun must stay active with shadows).
static func any_outdoor_visible(zones: Dictionary) -> bool:
	for id: String in zones:
		var z: Node3D = zones[id]
		if not z.visible:
			continue
		var sp: Dictionary = z.get("spec") if z.get("spec") is Dictionary else {}
		var is_out: bool = sp.get("out", not Plan.ZONES.has(id))
		if is_out:
			return true
	return false


## Whether directional sunlight (sky.sun / sky.shine) should be active in the current zone.
## Never disables shadows while leaving sky.sun visible (that would leak sun through roofs);
## only hides sky.sun completely when inside a sealed core zone with zero outdoor zones visible.
static func sun_allowed(active: String, has_outdoor_vis: bool, in_cut: bool) -> bool:
	if in_cut or not KFxSwitch.on("cd_opt_sun"):
		return true
	if active in ENCLOSED_NO_SUN and not has_outdoor_vis:
		return false
	return true


## Dynamic per-zone environment & directional-sun tuning.
## Note: only mutates `env` (the Citadel's own Environment, lent via cd_lent.gd in open world).
static func tune_air_and_sun(active: String, sp: Dictionary, env: Environment, sky: Node, zones: Dictionary, in_cut: bool) -> void:
	if in_cut:
		return
	var out: bool = sp.get("out", false)
	if KFxSwitch.on("cd_opt_fog"):
		var fog_d := float(sp.get("fog", 0.4 if out else 3.0)) * 0.001
		env.volumetric_fog_enabled = KFxSwitch.on("fog") and (not out) and fog_d >= 0.0008
	if KFxSwitch.on("cd_opt_ssr"):
		env.ssr_enabled = KFxSwitch.on("ssr") and (not out)
	if sky == null or not KFxSwitch.on("cd_opt_sun"):
		return
	var sun: DirectionalLight3D = sky.sun
	if sun == null:
		return
	var shine: DirectionalLight3D = sky.shine
	var allow := sun_allowed(active, any_outdoor_visible(zones), in_cut)
	if not allow:
		sun.visible = false
		sun.shadow_enabled = false
		if shine != null:
			shine.visible = false
			shine.shadow_enabled = false
		return
	sun.visible = true
	if shine != null:
		shine.visible = true
	# Preserve xa_scene_base's 2-split directional shadow mode outdoors; tighten range indoors.
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 260.0 if out else 75.0
	sun.shadow_enabled = sun.light_energy > 0.004


## Unshadowed AreaLight3D LTC evaluation costs 17-18.5 ms/frame in Forward+ across decree, spine,
## and wheel. Empirically calibrated on Godot 4.7.2 Forward+ RTX 5060:
##   AreaLight3D(area_normalize_energy=false) / SpotLight3D(angle=88, edge=0.65) ~= 0.96 * (w * h)
##   (and ~0.42 * (w * h) for very elongated cornice strips where length > range * 0.5).
## Replacing unshadowed panels with wide cosine-falloff SpotLight3D(s) preserves direct & VoxelGI
## illumination within ~5% while saving ~15-18 ms GPU per interior frame.
## Shadowed or explicit `ltc: true` panels keep real AreaLight3D.
static func fast_area(z: Node3D, p: Vector3, d: Vector3, w: float, h: float, col: Color, e: float, r: float, o: Dictionary) -> Light3D:
	d = d.normalized()
	var basis := Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.99 else Vector3.FORWARD)
	var area_m2 := maxf(0.05, w * h)
	var long_ax := maxf(w, h)
	var short_ax := maxf(minf(w, h), 0.05)
	var split := long_ax > 5.0 and (long_ax / short_ax) > 4.0
	var count := 2 if split else 1
	# Empirically calibrated solid-angle damping for large panels close to their range limit
	var damp := 1.0 / (1.0 + 0.16 * area_m2 / maxf(r * r, 4.0))
	var e_each: float = e * area_m2 * (0.34 if split else 0.95 * damp)
	var att: float = float(o.get("att", 1.2))
	var sz := clampf(minf(w, h) * 0.20, 0.05, 0.65)
	var opt := o.duplicate()
	opt["att"] = att
	opt["edge"] = 0.65
	opt["size"] = sz
	# Scale volumetric fog energy down so boosted SpotLight3D energy does not over-brighten fog
	if not opt.has("fog"):
		opt["fog"] = 0.0
	else:
		opt["fog"] = float(opt["fog"]) / maxf(1.0, area_m2 * 0.75)
	var axis := basis.x if w >= h else basis.y
	var first: Light3D = null
	for i in count:
		var pos := p if not split else p + axis * ((float(i) - 0.5) * long_ax * 0.50)
		var l := SpotLight3D.new()
		l.spot_range = r
		l.spot_angle = 88.0
		l.spot_attenuation = att
		l.spot_angle_attenuation = 0.65
		l.transform = Transform3D(basis, pos)
		var io := opt
		if i > 0 and opt.has("name"):
			io = opt.duplicate()
			io["name"] = str(opt["name"]) + "_b"
		z.call("_lamp", l, col, e_each, io)
		if first == null:
			first = l
	return first


## Automatic positional-lamp fog & distance-fade discipline (called at the end of cd_zone._lamp).
static func tune_lamp(l: Light3D, o: Dictionary) -> void:
	if not KFxSwitch.on("cd_opt_lamps"):
		return
	# sn_zone defaults light_volumetric_fog_energy to 1.0 even when callers omit "fog";
	# only lights that explicitly request volumetric scatter should pay froxel evaluation cost.
	if not o.has("fog"):
		l.light_volumetric_fog_energy = 0.0
	if o.has("far"):
		return
	var r := 0.0
	var att := 1.0
	if l is OmniLight3D:
		r = (l as OmniLight3D).omni_range
		att = (l as OmniLight3D).omni_attenuation
	elif l is SpotLight3D:
		r = (l as SpotLight3D).spot_range
		att = (l as SpotLight3D).spot_attenuation
	elif l.is_class("AreaLight3D"):
		r = float(l.get("area_range"))
		att = float(l.get("area_attenuation"))
	else:
		return
	# Never fade infinite/sun spots (att == 0) or massive monument lights (r > 22 m)
	if att <= 0.0 or r <= 0.0 or r > 22.0:
		return
	l.distance_fade_enabled = true
	l.distance_fade_begin = maxf(r * 2.1, 22.0)
	l.distance_fade_length = maxf(r * 0.55, 6.0)
	if l.shadow_enabled:
		l.distance_fade_shadow = maxf(r * 1.25, 14.0)


## Safe MultiMesh clone with a swapped Mesh (avoids Godot 4.7.2 `mm.duplicate()` buffer-size error
## when replacing `.mesh` on MultiMeshes with custom_data or colors).
static func clone_multimesh(mm: MultiMesh, new_mesh: Mesh) -> MultiMesh:
	var q := MultiMesh.new()
	q.transform_format = mm.transform_format
	q.use_colors = mm.use_colors
	q.use_custom_data = mm.use_custom_data
	q.mesh = new_mesh
	q.instance_count = mm.instance_count
	q.visible_instance_count = mm.visible_instance_count
	if mm.instance_count > 0:
		var buf := mm.buffer
		if buf.size() > 0 and buf.size() == q.buffer.size():
			q.buffer = buf
		else:
			for i in mm.instance_count:
				q.set_instance_transform(i, mm.get_instance_transform(i))
				if mm.use_colors:
					q.set_instance_color(i, mm.get_instance_color(i))
				if mm.use_custom_data:
					q.set_instance_custom_data(i, mm.get_instance_custom_data(i))
	return q


## Precomputed AABB + volume room lookup with O(1) last-room fast path for citadel.gd `_zone_at`.
class RoomIndex extends RefCounted:
	var entries: Array = []      # [{r, zone, y0, y1, rect, vol}]
	var last_idx := -1

	func build(rooms: Array) -> void:
		entries.clear()
		last_idx = -1
		for r: Dictionary in rooms:
			var poly: PackedVector2Array = r["poly"]
			if poly.is_empty():
				continue
			var rect := Rect2(poly[0], Vector2.ZERO)
			for p: Vector2 in poly:
				rect = rect.expand(p)
			var y := float(r["y"])
			var h := float(r["h"])
			entries.append({
				"r": r,
				"zone": str(r["zone"]),
				"y0": y - float(r.get("deep", 0.0)) - 1.0,
				"y1": y + h + 0.6,
				"rect": rect,
				"vol": Plan.area(poly) * h,
			})
		# Sort smallest volume first so the first matching room is always the tightest containing room.
		entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["vol"]) < float(b["vol"]))

	func zone_at(p: Vector3, zones: Dictionary) -> String:
		var p2 := Vector2(p.x, p.z)
		if last_idx >= 0 and last_idx < entries.size():
			var e: Dictionary = entries[last_idx]
			if zones.has(e["zone"]) and p.y >= float(e["y0"]) and p.y <= float(e["y1"]) and (e["rect"] as Rect2).has_point(p2) and Plan.holds(e["r"], p2):
				# Still verify no smaller-volume room earlier in the list contains p
				var smaller := false
				for i in last_idx:
					var s: Dictionary = entries[i]
					if zones.has(s["zone"]) and p.y >= float(s["y0"]) and p.y <= float(s["y1"]) and (s["rect"] as Rect2).has_point(p2) and Plan.holds(s["r"], p2):
						last_idx = i
						return str(s["zone"])
				if not smaller:
					return str(e["zone"])
		for i in entries.size():
			var e: Dictionary = entries[i]
			if not zones.has(e["zone"]):
				continue
			if p.y < float(e["y0"]) or p.y > float(e["y1"]):
				continue
			if not (e["rect"] as Rect2).has_point(p2):
				continue
			if Plan.holds(e["r"], p2):
				last_idx = i
				return str(e["zone"])
		return ""

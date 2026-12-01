extends Control
## Custom Brass Astrolabe Optical Eyepiece Reticle & Live 6-Moon Sky Projection Overlay (`sw_eyepiece_canvas.gd`).
## Projects real-time sky directions of all visible Krator Moons & the Ringed Sovereign onto the telescope glass!

var cam: Camera3D = null
var visible_moons: Array = []
var visible_planets: Array = []
var giant_dir: Vector3 = Vector3.ZERO
var giant_lit_pct: int = 50
var giant_rad_deg: float = 8.0
var show_reticle: bool = true


func _draw() -> void:
	if not show_reticle or cam == null:
		return
	var vp: Vector2 = size
	if vp.x < 64.0 or vp.y < 64.0:
		return

	var center: Vector2 = vp * 0.5
	var r_opt: float = minf(vp.x, vp.y) * 0.455
	var brass_bright := Color(0.96, 0.80, 0.38, 0.88)
	var brass_dim := Color(0.76, 0.58, 0.24, 0.48)
	var vignette_col := Color(0.03, 0.03, 0.05, 0.46)

	# 1. Subtle outer brass tube vignette bands (thick arcs outside r_opt)
	for vi: int in range(5):
		var vr: float = r_opt + 26.0 + float(vi) * 52.0
		draw_arc(center, vr, 0.0, TAU, 96, Color(vignette_col.r, vignette_col.g, vignette_col.b, 0.34), 54.0, true)

	# 2. Double engraved brass graduated bezel & 36 astrolabe ticks
	draw_arc(center, r_opt, 0.0, TAU, 128, brass_bright, 2.6, true)
	draw_arc(center, r_opt + 9.0, 0.0, TAU, 128, brass_dim, 1.4, true)
	for ti: int in range(36):
		var ang: float = float(ti) * TAU / 36.0
		var dir2 := Vector2(cos(ang), sin(ang))
		var tick_in: float = 13.0 if (ti % 3 == 0) else 6.5
		var col_t: Color = brass_bright if (ti % 3 == 0) else brass_dim
		draw_line(center + dir2 * (r_opt - tick_in), center + dir2 * r_opt, col_t, 1.6 if (ti % 3 == 0) else 1.0, true)

	# 3. Fine central micrometer crosshairs (open 22 px center window so target moons remain crisp!)
	var ch_col := Color(0.98, 0.86, 0.48, 0.42)
	draw_line(center + Vector2(-r_opt * 0.72, 0.0), center + Vector2(-22.0, 0.0), ch_col, 1.0)
	draw_line(center + Vector2(22.0, 0.0), center + Vector2(r_opt * 0.72, 0.0), ch_col, 1.0)
	draw_line(center + Vector2(0.0, -r_opt * 0.72), center + Vector2(0.0, -22.0), ch_col, 1.0)
	draw_line(center + Vector2(0.0, 22.0), center + Vector2(0.0, r_opt * 0.72), ch_col, 1.0)
	draw_arc(center, 22.0, 0.0, TAU, 40, ch_col, 1.1, true)

	# 4. Project Ringed Sovereign & Every Visible Moon onto the Telescope Glass!
	var cam_fwd: Vector3 = -cam.global_transform.basis.z
	var half_fov_tan: float = maxf(0.01, tan(deg_to_rad(cam.fov * 0.5)))
	var fnt: Font = ThemeDB.fallback_font
	var placed_labels: Array[Vector2] = []

	if giant_dir.length_squared() > 0.5 and cam_fwd.dot(giant_dir) > 0.35:
		var g_sp: Vector2 = cam.unproject_position(cam.global_position + giant_dir * 600.0)
		if g_sp.distance_to(center) < r_opt - 14.0:
			var g_pr: float = clampf((tan(deg_to_rad(giant_rad_deg)) / half_fov_tan) * (vp.y * 0.5) + 6.0, 22.0, r_opt * 0.68)
			draw_arc(g_sp, g_pr, -0.42, 0.42, 20, Color(0.68, 0.88, 1.0, 0.55), 1.6, true)
			draw_arc(g_sp, g_pr, PI - 0.42, PI + 0.42, 20, Color(0.68, 0.88, 1.0, 0.55), 1.6, true)
			if fnt != null:
				var glbl: String = "Ringed Sovereign (%d%%)" % giant_lit_pct
				var gl_y: float = maxf(center.y - r_opt + 28.0, g_sp.y - g_pr - 10.0)
				var gl_pos := Vector2(g_sp.x - 58.0, gl_y)
				draw_string(fnt, gl_pos + Vector2(1.0, 1.0), glbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.0, 0.0, 0.0, 0.85))
				draw_string(fnt, gl_pos, glbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.76, 0.92, 1.0, 0.92))
				placed_labels.append(gl_pos)

	for mv: Variant in visible_moons:
		var md: Dictionary = mv as Dictionary
		var mdir: Vector3 = md["dir"] as Vector3
		if cam_fwd.dot(mdir) <= 0.12:
			continue
		var m_sp: Vector2 = cam.unproject_position(cam.global_position + mdir * 600.0)
		var off_vec: Vector2 = m_sp - center
		var dist_c: float = off_vec.length()
		if dist_c >= r_opt - 18.0:
			# Draw a brass rim-chevron pointer inside the bezel for wide-orbit moons (e.g. 60° Trojan `Kampaniyan`)!
			if dist_c > 1.0 and fnt != null:
				var rim_n: Vector2 = off_vec / dist_c
				var tip_p: Vector2 = center + rim_n * (r_opt - 16.0)
				var perp_n := Vector2(-rim_n.y, rim_n.x)
				draw_line(tip_p, tip_p - rim_n * 10.0 + perp_n * 5.5, brass_bright, 1.6, true)
				draw_line(tip_p, tip_p - rim_n * 10.0 - perp_n * 5.5, brass_bright, 1.6, true)
				var rim_txt: String = "▸ %s (%d%%)" % [str(md["jamtokku"]), int(md["lit_pct"])]
				var rt_pos: Vector2 = center + rim_n * (r_opt - 44.0) - Vector2(46.0, -4.0)
				for prev_rp: Vector2 in placed_labels:
					if absf(rt_pos.y - prev_rp.y) < 15.0 and absf(rt_pos.x - prev_rp.x) < 140.0:
						rt_pos.y += 16.0 if rim_n.y < 0.0 else -16.0
				placed_labels.append(rt_pos)
				draw_string(fnt, rt_pos + Vector2(1.0, 1.0), rim_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.0, 0.0, 0.0, 0.88))
				draw_string(fnt, rt_pos, rim_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, brass_bright)
			continue

		var rad_deg: float = float(md.get("radius_deg", 0.14))
		var m_pr: float = clampf((tan(deg_to_rad(rad_deg)) / half_fov_tan) * (vp.y * 0.5) + 9.0, 10.0, 68.0)
		var is_tr: bool = bool(md.get("in_transit", false))
		var m_col: Color = Color(1.0, 0.64, 0.24, 0.95) if is_tr else Color(1.0, 0.88, 0.46, 0.88)

		draw_arc(m_sp, m_pr, 0.0, TAU, 28, m_col, 1.7, true)
		draw_line(m_sp + Vector2(m_pr * 0.72, -m_pr * 0.72), m_sp + Vector2(m_pr + 12.0, -m_pr - 10.0), m_col, 1.2, true)

		if fnt != null:
			var tag_txt: String = "%s · %s (%d%% %s)" % [
				str(md["jamtokku"]),
				str(md["english"]),
				int(md["lit_pct"]),
				"TRANSIT!" if is_tr else str(md["phase_word"]),
			]
			var lbl_p := Vector2(m_sp.x + m_pr + 14.0, m_sp.y - m_pr - 6.0)
			for prev_p: Vector2 in placed_labels:
				if absf(lbl_p.y - prev_p.y) < 17.0 and absf(lbl_p.x - prev_p.x) < 160.0:
					lbl_p.y += 19.0
			placed_labels.append(lbl_p)
			draw_string(fnt, lbl_p + Vector2(1.0, 1.0), tag_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.0, 0.0, 0.0, 0.92))
			draw_string(fnt, lbl_p, tag_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, m_col)

	# 5. Project Krator's Sister Planets (`Ash`, `Rust & Cinder`, `Veil`, `Crown`, `Frost`, `Wanderer`) onto the Telescope Glass!
	for pv: Variant in visible_planets:
		var pd: Dictionary = pv as Dictionary
		if float(pd.get("alt_deg", -1.0)) <= 0.2:
			continue
		var pdir: Vector3 = pd["dir"] as Vector3
		if cam_fwd.dot(pdir) <= 0.15:
			continue
		var p_sp: Vector2 = cam.unproject_position(cam.global_position + pdir * 600.0)
		var p_off: Vector2 = p_sp - center
		var p_dc: float = p_off.length()
		if p_dc >= r_opt - 18.0:
			continue
		var tel_r_rad: float = float(pd.get("tel_rad", 0.004))
		var p_pr: float = clampf((tan(tel_r_rad) / half_fov_tan) * (vp.y * 0.5) + 10.0, 11.0, 92.0)
		var p_col := Color(0.58, 0.94, 1.0, 0.90)
		draw_arc(p_sp, p_pr, 0.0, TAU, 32, p_col, 1.5, true)
		var p_key: String = str(pd.get("key", ""))
		var side_sgn: float = -1.0 if p_key == "cinder" else 1.0
		var line_end := p_sp + Vector2(side_sgn * (p_pr + 14.0), -p_pr - 8.0)
		draw_line(p_sp + Vector2(side_sgn * p_pr * 0.72, -p_pr * 0.72), line_end, p_col, 1.2, true)
		if fnt != null:
			var p_txt: String = "%s · %s (%d%% · %.2f AU)" % [
				str(pd["jamtokku"]), str(pd["english"]), int(pd["lit_pct"]), float(pd["dist_au"])
			]
			var pl_pos := Vector2(line_end.x + (4.0 if side_sgn > 0.0 else -195.0), line_end.y - 4.0)
			for prev_pl: Vector2 in placed_labels:
				if absf(pl_pos.y - prev_pl.y) < 17.0 and absf(pl_pos.x - prev_pl.x) < 175.0:
					pl_pos.y += 19.0
			placed_labels.append(pl_pos)
			draw_string(fnt, pl_pos + Vector2(1.0, 1.0), p_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.0, 0.0, 0.0, 0.92))
			draw_string(fnt, pl_pos, p_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, p_col)

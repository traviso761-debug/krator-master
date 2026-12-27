extends RefCounted
## KLPLANT's species as rule tables (lplant.gd reads them; README.md beside this file says the notation).
## A preset's numbers are its look: lengths and radii in metres, angles in degrees. `leaf` names the card set in
## core/materials/library and its atlas (`leaf_cells`: a 3 x 3 sheet's nine sprigs); `bark` the wood's set.


## THE BUSH: a dense, fine-twigged shrub of 1.4 to 2 m. Five to seven stems from the root crown lean out; each axis
## forks and side-shoots in a 137.5 deg spiral while it is young (o < 3), then breaks into leafy twigs, every twig ending
## in a cluster of sprig cards. The interior is wood (its leaves are on the outer shell, as a real shrub's are).
static func bush() -> Dictionary:
	var stems := 6
	var ax := ""
	for i in range(stems):
		# each stem's own draws (k from 10 * i): its lean, its turn round the crown, its first internode
		ax += "[ /(%f + rr(-20,20,%d)) &(rr(10,34,%d)) A(rr(0.2,0.3,%d), 0) ] " % [360.0 * i / stems, 10 * i + 1, 10 * i + 2, 10 * i + 3]
	ax += "[ &(rr(0,8,90)) A(0.26, 0) ]"
	var lf := "rr(0.2,0.28,20)"
	return {
		"name": "bush",
		"axiom": ax,
		"angle": 30.0,
		"tropism": Vector3.UP,
		"tropism_e": 0.06,
		"r_tip": 0.0022,
		"pipe_e": 2.3,
		"r_max": 0.05,
		"max_gen": 7,
		"max_modules": 9000,
		"bark": "bark.smooth",
		"bark_tile": 0.8,
		"bark_tint": Color(0.58, 0.52, 0.46),
		"leaf": "card.sprig.boxleaf",
		"leaf_cells": 9,
		"leaf_aspect": 0.75,
		"leaf_lift": 0.45,
		"leaf_out": 0.45,
		"leaf_fold": 0.14,
		"leaf_sphere_n": 0.55,
		"tint": Color(0.84, 1.03, 0.62),   # the leaf green (0.24, 0.30, 0.11 linear) over the card's mean
		"scatter": Color(0.97, 0.94, 1.0),
		"rules": {
			"A(l,o)": [
				{"if": "o < 3", "p": 0.5, "then": "F(l) [ &(rr(32,58,1)) /(rr(-30,30,2)) A(l*0.8, o+1) ] /(rr(125,150,3)) F(l*0.85) [ &(rr(32,58,4)) A(l*0.76, o+1) ] /(rr(125,150,5)) A(l*0.9, o)"},
				{"if": "o < 3", "p": 0.25, "then": "F(l) [ +(rr(16,30,6)) &(rr(4,14,7)) A(l*0.86, o+1) ] [ -(rr(16,30,8)) ^(rr(0,8,9)) A(l*0.86, o+1) ]"},
				{"if": "o < 3", "p": 0.25, "then": "F(l) /(rr(90,150,10)) &(rr(-8,8,11)) A(l*0.93, o)"},
				{"if": "o >= 3 and o < 6", "p": 0.6, "then": "F(l) [ &(rr(35,60,12)) L(%s) ] /(137.5) F(l*0.8) [ &(rr(35,60,13)) L(%s) ] /(137.5) A(l*0.8, o+1)" % [lf, lf]},
				{"if": "o >= 3 and o < 6", "p": 0.4, "then": "F(l) [ +(rr(25,45,14)) A(l*0.75, o+1) ] [ -(rr(25,45,15)) L(%s) ] A(l*0.8, o+1)" % lf},
				{"if": "o >= 6", "then": "F(l) L(%s)" % lf},
			],
		},
		"end": {
			"A(l,o)": "F(l*0.7) [ &(rr(35,55,30)) L(%s) ] [ ^(rr(30,50,31)) /(180) L(%s) ] L(%s)" % [lf, lf, lf],
		},
	}


## THE TWIG SPRAY: what a host tree grows off its own wood (lplant_graft.gd): a 0.4 to 0.7 m leafy spray of fine twigs,
## the same notation and cards as the bush, so a host's boughs end in real twigs instead of bare rod ends
static func twigs() -> Dictionary:
	var lf := "rr(0.2,0.3,20)"
	return {
		"name": "twigs",
		"axiom": "A(rr(0.16,0.22,1), 3)",
		"angle": 30.0,
		"tropism": Vector3.UP,
		"tropism_e": 0.05,
		"r_tip": 0.0018,
		"pipe_e": 2.3,
		"r_max": 0.02,
		"max_gen": 5,
		"max_modules": 3000,
		"bark": "bark.smooth",
		"bark_tile": 0.8,
		"bark_tint": Color(0.58, 0.52, 0.46),
		"leaf": "card.sprig.boxleaf",
		"leaf_cells": 9,
		"leaf_aspect": 0.75,
		"leaf_lift": 0.3,
		"leaf_out": 0.2,
		"leaf_fold": 0.14,
		"leaf_sphere_n": 0.35,
		"tint": Color(0.84, 1.03, 0.62),   # the leaf green (0.24, 0.30, 0.11 linear) over the card's mean
		"scatter": Color(0.97, 0.94, 1.0),
		"rules": {
			"A(l,o)": [
				{"if": "o < 6", "p": 0.55, "then": "F(l) [ +(rr(25,45,12)) &(rr(10,30,13)) A(l*0.8, o+1) ] [ -(rr(20,40,14)) L(%s) ] /(137.5) A(l*0.85, o+1)" % lf},
				{"if": "o < 6", "p": 0.45, "then": "F(l) [ &(rr(35,60,15)) L(%s) ] /(137.5) F(l*0.8) [ -(rr(25,45,16)) A(l*0.75, o+1) ] A(l*0.85, o+1)" % lf},
				{"if": "o >= 6", "then": "F(l) L(%s)" % lf},
			],
		},
		"end": {
			"A(l,o)": "F(l*0.7) [ &(rr(35,55,30)) L(%s) ] [ ^(rr(30,50,31)) /(180) L(%s) ] L(%s)" % [lf, lf, lf],
		},
	}


## THE HAZE BLOSSOM (Xanadu, biomes/xanadu/src/50-biome-xanadu-species.js #18, habit 'umbrella'): an ornamental tree of
## 8 to 14 m whose crown spreads wider than it stands tall (crownR 6 to 9 m), five to eight boughs from a short trunk,
## plum-brown bark, pale blossom (white, green-white, violet-white). A short flared trunk forks at about 2.6 m into its
## boughs, each leaning 50 to 64 deg from upright; a bough forks two or three ways for three orders, then breaks into
## twigs whose ends carry the blossom sprigs (card.blossom's six spreading cells; its last row is racemes, not used).
static func hazeblossom() -> Dictionary:
	var boughs := 6
	var ax := "F(0.45) F(rr(0.9,1.1,1)) /(rr(0,360,2)) &(rr(2,6,3)) F(rr(1.0,1.2,4)) "
	for i in range(boughs):
		# each bough's own draws (k from 10 * i + 10): its turn round the trunk, its lean, its first length
		ax += "[ /(%f + rr(-18,18,%d)) &(rr(50,64,%d)) B(rr(1.6,1.95,%d), 0) ] " % [360.0 * i / boughs, 10 * i + 11, 10 * i + 12, 10 * i + 13]
	ax += "[ &(rr(14,26,90)) B(1.5, 1) ]"
	# the blossom sprigs, in clouds: big cards (a sprig is a fist of flowers, a card a whole spray) so the umbrella closes
	var lf := "rr(1.5,2.1,20)"
	return {
		"name": "hazeblossom",
		"axiom": ax,
		"angle": 30.0,
		"tropism": Vector3.UP,
		"tropism_e": 0.035,
		"r_tip": 0.006,
		"pipe_e": 2.0,
		"r_max": 0.48,
		"flare": 1.5,
		"max_gen": 9,
		"max_modules": 30000,
		"bark": "bark.cherry",
		"bark_tile": 1.2,
		"bark_tint": Color(0.86, 0.74, 0.76),
		"leaf": "card.blossom",
		"leaf_cells": 9,
		"leaf_cell_list": [0, 1, 2, 3, 4, 5],
		"leaf_aspect": 1.0,
		"leaf_lift": 0.3,
		"leaf_out": 0.55,
		"leaf_fold": 0.1,
		"leaf_sphere_n": 0.6,
		"tint": Color(0.98, 0.96, 1.0),
		"wind_power": 0.12,
		# the page's leaf light is tuned for a green leaf lit from behind, and card.blossom is beige (its shown pixels ~0.44/0.35/0.24 linear):
		# the tint lifts it to white (above 1 in sRGB on purpose), the exposure gives a front-lit blossom its light
		"shader": {"leaf_tint": Color(1.45, 1.5, 1.58), "scattering_exposure": 2.8, "edge_scattering_minimum_power": 0.4, "scatter_tint": Vector3(1.1, 1.08, 1.15), "leaf_roughness": 0.65},
		"rules": {
			"B(l,o)": [
				# three-way and two-way forks while the bough is young; the leader goes on a little shorter
				{"if": "o < 3", "p": 0.55, "then": "F(l) [ +(rr(24,40,1)) &(rr(6,20,2)) B(l*0.72, o+1) ] /(rr(110,150,3)) F(l*0.8) [ -(rr(24,40,4)) &(rr(6,20,5)) B(l*0.7, o+1) ] ^(rr(2,10,6)) B(l*0.82, o+1)"},
				{"if": "o < 3", "p": 0.45, "then": "F(l) /(rr(80,140,7)) [ +(rr(28,44,8)) B(l*0.76, o+1) ] [ -(rr(22,38,9)) ^(rr(0,8,10)) B(l*0.8, o+1) ]"},
				{"if": "o >= 3", "then": "C(l*0.8, o)"},
			],
			"C(l,o)": [
				{"if": "o < 6", "p": 0.6, "then": "F(l) [ &(rr(30,55,12)) L(%s) ] /(137.5) [ +(rr(25,45,13)) C(l*0.72, o+1) ] C(l*0.78, o+1)" % lf},
				{"if": "o < 6", "p": 0.4, "then": "F(l) [ -(rr(25,45,14)) C(l*0.7, o+1) ] /(137.5) [ ^(rr(20,40,15)) L(%s) ] C(l*0.8, o+1)" % lf},
				{"if": "o >= 6", "then": "F(l) L(%s)" % lf},
			],
		},
		"end": {
			"B(l,o)": "F(l*0.6) L(%s)" % lf,
			"C(l,o)": "F(l*0.6) [ &(rr(35,55,30)) L(%s) ] [ ^(rr(20,40,31)) L(%s) ] L(%s, 3)" % [lf, lf, lf],
		},
	}


const SURVEY_SCRIPTS := {
	"oi.": "res://krator/lplant/lplant_oidong.gd",
	"op.": "res://krator/lplant/lplant_opal.gd",
	"lb.": "res://krator/lplant/lplant_labyrinth.gd",
	"ctb.": "res://krator/lplant/lplant_ctb.gd",
	"ae.": "res://krator/lplant/lplant_arideast.gd",
	"rf.": "res://krator/lplant/lplant_rift.gd",
	"rr.": "res://krator/lplant/lplant_riftrim.gd",
	"tb.": "res://krator/lplant/lplant_tectonic.gd",
	"fb.": "res://krator/lplant/lplant_firebliss.gd",
	"rs.": "res://krator/lplant/lplant_ringsea.gd",
	"cd.": "res://krator/lplant/lplant_crater.gd",
	"eh.": "res://krator/lplant/lplant_ehighlands.gd",
	"gp.": "res://krator/lplant/lplant_godstep.gd",
	"sr.": "res://krator/lplant/lplant_savannah.gd",
	"nc.": "res://krator/lplant/lplant_necanyons.gd",
	"hl.": "res://krator/lplant/lplant_hl.gd",
	"wr.": "res://krator/lplant/lplant_wr.gd",
	"na.": "res://krator/lplant/lplant_na.gd",
	"sp.": "res://krator/lplant/lplant_sp.gd",
	"dd.": "res://krator/lplant/lplant_dd.gd",
	"bi.": "res://krator/lplant/lplant_bi.gd",
	"mc.": "res://krator/lplant/lplant_mc.gd",
	"sh.": "res://krator/lplant/lplant_sh.gd",
	"av.": "res://krator/lplant/lplant_av.gd",
	"tr.": "res://krator/lplant/lplant_tr.gd",
	"gs.": "res://krator/lplant/lplant_gs.gd",
	"ns.": "res://krator/lplant/lplant_ns.gd",
	"ar.": "res://krator/lplant/lplant_ar.gd",
	"ct.": "res://krator/lplant/lplant_ct.gd",
	"rp.": "res://krator/lplant/lplant_rp.gd",
	"nw.": "res://krator/lplant/lplant_nw.gd",
	"ph.": "res://krator/lplant/lplant_ph.gd",
	"db.": "res://krator/lplant/lplant_db.gd",
	"no.": "res://krator/lplant/lplant_no.gd",
	"sc.": "res://krator/lplant/lplant_sc.gd",
	"kr.": "res://krator/lplant/lplant_kr.gd",
	"ol.": "res://krator/lplant/lplant_ol.gd",
	"cb.": "res://krator/lplant/lplant_cb.gd",
	"lx.": "res://krator/lplant/lplant_lx.gd",
}


static func by_name(n: String) -> Dictionary:
	# a Xanadu species (lplant_xanadu.gd): "xa.<key>"
	if n.begins_with("xa."):
		return (load("res://krator/lplant/lplant_xanadu.gd") as Script).call("preset", n.substr(3))
	# Biome-namespaced 5-stage species: "<ns>.<key>[@<stage>]"
	for pfx: String in SURVEY_SCRIPTS.keys():
		if n.begins_with(pfx):
			var sub := n.substr(pfx.length())
			var sp := sub.get_slice("@", 0)
			var stg := sub.get_slice("@", 1) if sub.contains("@") else "mature"
			return (load(str(SURVEY_SCRIPTS[pfx])) as Script).call("preset", sp, stg)
	match n:
		"hazeblossom":
			return hazeblossom()
		"bush":
			return bush()
		"twigs":
			return twigs()
	return {}

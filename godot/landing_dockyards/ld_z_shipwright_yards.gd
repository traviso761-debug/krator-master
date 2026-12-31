extends RefCounted
## ZONE VII: shipwright_yards — Active Timber Launch Slipway & Framed Fishing Skiff,
## Boiling Pine-Pitch Caulking Kettle Furnace, Hardwood Plank Steam-Box with Toggleable Steam,
## Sawpit Trestles & Master Shipwright's Keel-Drafting Bench (+2.40 m, h = 4.30 m -> top +6.70 m,
## leaving exact 0.50 m heavy Timbar timber deck slab directly beneath the +7.20 m Upper Sail Loft!).
## Split cleanly at x = -29.0 for crisp N-S Orthographic Section Cut B!

const Parts := preload("res://landing_dockyards/ld_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var mats: RefCounted = z.get("mats")
	var lmask := int(z.call("layers"))

	# ---- 1. Continuous Walkable Floors (+2.40 m) & Solid Basalt Poché Base (split cleanly at x = -29.0!)
	k.call("bx", "ld.basalt",  Vector3(-33.5,  2.15, 28.0), Vector3(9.0, 0.50, 20.0), true)   # slipway west half
	k.call("bx", "ld.basalt",  Vector3(-24.5,  2.15, 28.0), Vector3(9.0, 0.50, 20.0), true)   # slipway east half
	k.call("bx", "ld.basalt.d",Vector3(-41.0,  2.15, 26.0), Vector3(6.0, 0.50, 24.0), true)   # caulking_steam_shed
	k.call("bx", "ld.basalt",  Vector3(-17.0,  2.15, 26.0), Vector3(6.0, 0.50, 24.0), true)   # shipwright_east_bay
	k.call("bx", "ld.poche",   Vector3(-36.5, -0.88, 28.08), Vector3(14.90, 5.44, 20.16), false)
	k.call("bx", "ld.poche",   Vector3(-21.5, -0.88, 28.08), Vector3(14.90, 5.44, 20.16), false)
	k.call("bx", "ld.poche",   Vector3(-41.0, -0.88, 16.0),  Vector3( 5.90, 5.44,  4.00), false)
	k.call("bx", "ld.poche",   Vector3(-17.0, -0.88, 16.0),  Vector3( 5.90, 5.44,  4.00), false)

	# ---- 2. Open-Sided Heavy Tarred-Timber Shipyard Sheds (h = 4.30 m -> top +6.70 m!)
	# West outer wall (x = -44.0, z[14..38]) with wide tropical lakeside breeze arches & brick furnace chimney!
	k.call("wall", "ld.lime.d", Vector3(-44.0, 2.4, 14.0), Vector3(-44.0, 2.4, 38.0), 4.3, 0.62, [
		{"u":  4.0, "w": 3.4, "y": 1.10, "h": 2.25, "orders": 1, "head": "point"},
		{"u": 12.0, "w": 3.8, "y": 1.05, "h": 2.45, "orders": 1, "head": "point"},
		{"u": 19.5, "w": 3.4, "y": 1.10, "h": 2.25, "orders": 1, "head": "point"},
	])
	# North wall of slipway hall (z = 18.0, x[-38..-20]) with grand 6.4 m triple portal opening onto Drydock Altar-Stairs!
	k.call("wall", "ld.lime.d", Vector3(-38.0, 2.4, 18.0), Vector3(-20.0, 2.4, 18.0), 4.3, 0.56, [
		{"u":  9.0, "w": 6.4, "y": -0.02, "h": 3.62, "orders": 1, "head": "point"},
		{"u":  2.8, "w": 2.4, "y":  1.10, "h": 2.00, "orders": 0, "head": "flat"},
		{"u": 15.2, "w": 2.4, "y":  1.10, "h": 2.00, "orders": 0, "head": "flat"},
	])
	k.call("bx", "ld.lime.d", Vector3(-38.0, 4.55, 18.0), Vector3(0.76, 4.32, 0.76), true)
	k.call("bx", "ld.lime.d", Vector3(-20.0, 4.55, 18.0), Vector3(0.76, 4.32, 0.76), true)
	# South wall of slipway hall (z = 38.0, x[-38..-20]) with slatted timber breeze windows
	k.call("wall", "ld.lime.d", Vector3(-38.0, 2.4, 38.0), Vector3(-20.0, 2.4, 38.0), 4.3, 0.60, [
		{"u":  4.8, "w": 3.2, "y": 1.10, "h": 2.10, "orders": 0, "head": "flat"},
		{"u": 13.2, "w": 3.2, "y": 1.10, "h": 2.10, "orders": 0, "head": "flat"},
	])
	for swx: float in [-33.2, -24.8]:
		for si in 4:
			k.call("bx", "ld.teak", Vector3(swx, 3.85 + float(si) * 0.44, 38.0), Vector3(3.10, 0.08, 0.34), false)
	# Heavy structural Timbar colonnade posts along x = -38.0 & x = -20.0 supporting the Upper Sail Loft floor!
	for sx: float in [-38.0, -20.0]:
		for sz: float in [14.3, 18.5, 24.5, 31.5, 37.5]:
			k.call("bx", "ld.lime.d", Vector3(sx, 2.84, sz), Vector3(0.68, 0.88, 0.68), true)
			k.call("bx", "ld.timbar", Vector3(sx, 4.92, sz), Vector3(0.46, 3.30, 0.46), true)
		k.call("bx", "ld.timbar", Vector3(sx, 6.46, 26.0), Vector3(0.48, 0.42, 23.6), false)
	# Heavy transverse Timbar deck joists spanning cleanly under the +7.20 m Sail Loft!
	for jz: float in [18.5, 23.5, 28.5, 33.5, 37.5]:
		k.call("bx", "ld.timbar", Vector3(-36.5, 6.46, jz), Vector3(14.8, 0.36, 0.34), false)
		k.call("bx", "ld.timbar", Vector3(-21.5, 6.46, jz), Vector3(14.8, 0.36, 0.34), false)
	# Protective timber roofs over front north extensions (z[14..18]) — east edge trimmed cleanly to x1 = -14.12 (ZERO stub in 11!)
	k.call("bx", "ld.timbar",    Vector3(-41.00, 6.84, 16.0), Vector3(6.40, 0.28, 4.4), true)
	k.call("bx", "ld.roof.tile", Vector3(-41.00, 7.10, 16.0), Vector3(6.00, 0.22, 4.0), false)
	k.call("bx", "ld.timbar",    Vector3(-17.16, 6.84, 16.0), Vector3(6.08, 0.28, 4.4), true)
	k.call("bx", "ld.roof.tile", Vector3(-17.18, 7.10, 16.0), Vector3(5.84, 0.22, 4.0), false)

	# ---- 3. HERO CENTERPIECE: Greased Timber Launch Slipway & Open-Ribbed 8 m Framed Fishing Skiff!
	var skiff_n := Parts.framed_fishing_skiff(z, mats, Vector3(-29.0, 2.40, 28.5), lmask, 0.0)
	# INVISIBLE physics hull collider inside skiff cradle -> reveals EVERY curved open rib, thwart & greased launch skid!
	k.call("sol_box", Vector3(-29.0, 2.95, 28.5), Vector3(1.85, 1.05, 7.20))
	# Shipwright's workshop craft: fresh wood-shaving piles, plank sawhorse, stacked oak ribs & coiled oakum!
	k.call("bx", "ld.pine",  Vector3(-34.8, 2.48, 28.6), Vector3(1.15, 0.14, 1.45), false)
	k.call("bx", "ld.oak",   Vector3(-34.6, 2.92, 26.8), Vector3(0.45, 0.86, 2.40), true)
	k.call("bx", "ld.pine",  Vector3(-34.6, 3.42, 26.8), Vector3(0.32, 0.10, 3.40), false)
	k.call("cyl","ld.rope",  Vector3(-36.4, 2.66, 22.8), 0.36, 0.52, 10, true)
	# Master Shipwright's Keel-Drafting Bench, Tools & Chest along south wall (z = 36.4, clear of slipway!)
	k.call("bx", "ld.teak",   Vector3(-29.0, 2.86, 36.4), Vector3(4.20, 0.92, 1.10), true)
	k.call("bx", "ld.parch",  Vector3(-29.0, 3.35, 36.4), Vector3(1.60, 0.03, 0.80), false)
	k.call("bx", "ld.timbar", Vector3(-33.5, 2.74, 36.4), Vector3(1.25, 0.68, 0.82), true)
	k.call("bx", "ld.brass",  Vector3(-33.5, 2.82, 35.98), Vector3(0.24, 0.14, 0.04), false)

	# ---- 4. HERO GADGET #15 & #16: Boiling Pine-Pitch Caulking Kettle & Hardwood Plank Steam-Box!
	Parts.pitch_kettle_furnace(k, Vector3(-41.8, 2.40, 20.5))
	# Brick chimney stack venting pitch smoke cleanly up the west wall past the Sail Loft!
	k.call("bx", "ld.brick.d", Vector3(-43.2, 8.80, 20.5), Vector3(1.10, 12.8, 1.15), true)
	var steam_rig := Parts.plank_steam_box(k, z, Vector3(-42.2, 2.40, 30.0), lmask)
	z.set_meta("steam_box_rig", steam_rig)

	# ---- 5. Sawpit Trestles & Stacked Timbar Keel-Timbers in shipwright_east_bay (x[-20..-14])!
	for st_z: float in [16.5, 27.8]:
		k.call("bx", "ld.timbar", Vector3(-16.2, 2.82, st_z), Vector3(1.40, 0.84, 0.24), true)
		k.call("bx", "ld.timbar", Vector3(-16.2, 2.82, st_z + 2.8), Vector3(1.40, 0.84, 0.24), true)
		k.call("bx", "ld.pine",   Vector3(-16.2, 3.38, st_z + 1.4), Vector3(0.46, 0.34, 3.80), true)
	k.call("cyl", "ld.drum", Vector3(-15.5, 2.88, 35.8), 0.32, 0.96, 12, true)   # Pine-tar barrel

	# ---- 6. Glowing Pitch-Furnace Firelight & Warm Shipyard Forge Cages (2 OmniLight3D within budget!)
	Parts.hanging_lamp(z, Vector3(-29.0, 5.75, 28.5), 6.66, "ld.glow.fire", "iron")
	Parts.hanging_lamp(z, Vector3(-17.0, 5.75, 24.5), 6.66, "ld.glow.fire", "iron")
	z.call("lamp", Vector3(-40.8, 4.10, 20.5), Color(1.00, 0.48, 0.14), 6.8, 22.0, true)   # Amber-red pitch cauldron firelight!
	z.call("lamp", Vector3(-29.0, 5.50, 28.5), Color(1.00, 0.78, 0.42), 5.8, 24.0, false)  # Slipway framing lamp!

	# ---- 7. Interactive Prompts ([E] & [Alt])
	z.call("u", "steam_box", Vector3(-41.2, 3.6, 28.6), "Open the Hardwood Plank Steam-Box Valve", func() -> void:
		host.call("action_open_steam_box")
	)
	z.call("u", "pitch_kettle", Vector3(-40.8, 3.6, 20.5), "Stir the Boiling Pine-Pitch Caulking Kettle", func() -> void:
		host.call("action_stir_pitch_kettle")
	)
	z.call("u", "launch_slipway", Vector3(-29.0, 3.5, 35.6), "Inspect the Launch Slipway & Keel-Framing Chest", func() -> void:
		host.call("action_inspect_slipway")
	, "use", {"shapes": [skiff_n]})

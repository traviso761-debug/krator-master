extends RefCounted
## ZONE 8: `iz_pouch_vault` — Subterranean Rare-Earth Assay & 0.5 t Customs-Immune Diplomatic Pouch Strongroom (-3.6 m).
##   - Wrought-Iron Strongroom Descent Stairwell (`0.0 -> -1.8 -> -3.6 m`, 24 risers @ 15.0 cm)
##   - Iron-Barred Vault Cell Grate & Watch Inspection Desk (role-gated via `iziz_embassy.strongbow_caravan_pouch`)
##   - Rare-Earth Ore Spectral Assay Bench (prismatic mineral lamp, glowing ore vials, bullion stacks)
##   - 0.5 t Customs-Immune Diplomatic Pouch Weigh-Cage reading 498 / 500 kg with legal rare-earth ore crates
##     AND Object Met Three Times #3: Tampered black-lacquer contraband crate w/ crescent-nick lead seal!
##   - Ribbed riveted-iron jack-arch vault ceiling (-0.50 m) & sharp overhead caged electric bulbs!

const IzParts := preload("res://erewhon_iziz/iz_parts.gd")


static func build(z: Node3D) -> void:
	var kit: RefCounted = z.get("kit")
	var h: Node = z.get("host")

	# 1. Subterranean Carved Slate Strongroom Floor (`y = -3.6 m`, split cleanly across CUT_Z = -10.0!)
	kit.call("slab_cut", "iz.slate", 10.002, 18.2, -4.05, -3.60, -28.2, -17.8, true, false, false)  # stairwell floor
	kit.call("slab_cut", "iz.slate", -14.2, 9.998, -4.05, -3.60, -24.2, -8.002, true, false, true, -0.04)  # guard + assay
	kit.call("slab_cut", "iz.slate", -14.2, 9.998, -4.05, -3.60, -7.998, 4.2, true, false, false)     # pouch weigh-cage

	# 2. Subterranean Vault Ceilings (`y = -0.50..0.0` under arcade/audience, split across CUT_Z = -10.0!)
	# Note: Zone 3's floor slab covers z[-18,+4] down to y=-0.46; we lay a clean -0.50 m vaulted iron ceiling
	# with exposed riveted iron jack-arch girders (NEVER a bare flat concrete lid!)
	kit.call("slab_cut", "iz.vault.stone", -14.2, 10.2, -0.54, -0.48, -24.2, 4.2, true, false, true, 0.03)
	# Riveted iron jack-arch ceiling girders every 3.5 m across the subterranean strongroom
	for gz: float in [-21.0, -17.5, -14.0, -10.5, -7.0, -3.5, 0.0, 3.0]:
		kit.call("bx", "iz.iron", Vector3(-2.0, -0.66, gz), Vector3(23.6, 0.24, 0.22), false)
		kit.call("bx", "iz.vault.stone", Vector3(-13.8, -2.05, gz), Vector3(0.45, 3.05, 0.48), true)
		# Keep x = 10.0, z = -21.0 doorway from strongroom_stairwell completely unobstructed!
		if absf(gz + 21.0) > 0.5:
			kit.call("bx", "iz.vault.stone", Vector3(9.8, -2.05, gz), Vector3(0.45, 3.05, 0.48), true)

	# 3. Wrought-Iron Strongroom Stairwell (`strongroom_stairwell`: X in [+10,+18], Z in [-28,-18], y = -3.6..+3.85)
	# Enclosure walls (`y = -3.6..+3.85`, note East wall X=+18 y=0..3.85 is owned by Zone 5!)
	kit.call("wall", "iz.vault.stone", Vector3(18.0, -3.6, -28.0), Vector3(18.0, -3.6, -18.0), 3.56, 0.46, [], false, "iz.iron")
	kit.call("wall", "iz.vault.stone", Vector3(10.0, -3.6, -28.0), Vector3(18.0, -3.6, -28.0), 7.45, 0.46, [], false, "iz.iron")
	kit.call("wall", "iz.vault.stone", Vector3(10.0, -3.6, -18.0), Vector3(18.0, -3.6, -18.0), 7.45, 0.46, [], false, "iz.iron")
	# West wall of stairwell separating from `vault_guard_grate` (`X = +10, Z in [-28, -18], y = -3.6..-0.04`)
	kit.call("wall", "iz.vault.stone", Vector3(10.0, -3.6, -28.0), Vector3(10.0, -3.6, -18.0), 3.56, 0.46, [
		{"u": 7.0, "y": 0.0, "w": 2.0, "h": 2.5, "head": "flat"},    # z = -21.0 -> vault_guard_grate!
	], false, "iz.iron")
	# Wrought-iron switchback stair (`0.0 -> -1.8 -> -3.6 m`, 24 risers @ 15.0 cm, 30 cm tread!)
	kit.call("bx", "iz.slate", Vector3(16.0, -0.18, -20.2), Vector3(3.8, 0.36, 4.0), true)     # Top landing y=0.0
	kit.call("stair_flight", "iz.iron", Vector3(16.0, 0.0, -22.2), Vector3(16.0, -1.8, -25.8), 3.0, 12, "iz.brass")
	kit.call("bx", "iz.slate", Vector3(14.0, -1.96, -26.8), Vector3(7.6, 0.32, 2.0), true)     # Mid landing y=-1.8
	kit.call("stair_flight", "iz.iron", Vector3(12.0, -1.8, -25.8), Vector3(12.0, -3.6, -22.2), 3.0, 12, "iz.brass")
	# Central wrought-iron dividing handrail & top-landing guard rail (prevents WalkAudit stepping off top edge!)
	kit.call("bx", "iz.iron", Vector3(14.0, -1.35, -24.0), Vector3(0.28, 4.5, 3.8), true)
	kit.call("bx", "iz.iron", Vector3(14.0, 0.52, -20.2), Vector3(0.18, 1.05, 4.0), true)

	# 4. Perimeter Masonry Walls of Subterranean Vault (`y = -3.6..-0.48 m`)
	kit.call("wall", "iz.vault.stone", Vector3(-14.0, -3.6, -24.0), Vector3(10.0, -3.6, -24.0), 3.12, 0.54, [], false, "iz.iron")
	kit.call("wall", "iz.vault.stone", Vector3(-14.0, -3.6, -24.0), Vector3(-14.0, -3.6, 4.0),  3.12, 0.54, [], false, "iz.iron")
	kit.call("wall", "iz.vault.stone", Vector3(-14.0, -3.6, 4.0),   Vector3(10.0, -3.6, 4.0),   3.12, 0.54, [], false, "iz.iron")
	kit.call("wall", "iz.vault.stone", Vector3(10.0, -3.6, -18.0),  Vector3(10.0, -3.6, 4.0),   3.12, 0.54, [], false, "iz.iron")

	# 5. Internal Vault Divisions: Iron-Barred Cell Grate (`X = +2`) & Pouch Strongroom Partition (`Z = -8`)!
	# Heavy wrought-iron barred partition along `X = +2, Z in [-24, -8]` with wide open 2.4 m cell gate at z = -16.0!
	kit.call("bx", "iz.vault.stone", Vector3(2.0, -2.05, -21.0), Vector3(0.46, 3.10, 6.2), true)
	kit.call("bx", "iz.vault.stone", Vector3(2.0, -2.05, -10.8), Vector3(0.46, 3.10, 5.6), true)
	# Iron cell bars recessed inside stone piers + heavy riveted lintel over z = -16.0 gate
	kit.call("bx", "iz.iron", Vector3(2.0, -0.82, -16.0), Vector3(0.50, 0.62, 4.4), false)
	for bz: float in [-17.8, -17.5, -17.2, -14.8, -14.5, -14.2]:
		kit.call("cyl", "iz.iron", Vector3(2.0, -2.05, bz), 0.045, 3.05, 8, false)
	# Watch Guard Inspection Desk inside `vault_guard_grate` (`x = 6.2, z = -12.5`)
	kit.call("bx", "iz.hardwood", Vector3(6.2, -3.14, -12.5), Vector3(2.20, 0.92, 0.92), true)
	kit.call("bx", "iz.parch", Vector3(6.2, -2.65, -12.5), Vector3(0.58, 0.05, 0.42), false)
	kit.call("cyl", "iz.brass", Vector3(5.5, -2.56, -12.6), 0.08, 0.20, 10, false)

	# Solid stone strongroom partition (`Z = -8, X in [-14, +10]`) with heavy iron-banded arch at x = -6.0!
	kit.call("wall", "iz.vault.stone", Vector3(-14.0, -3.6, -8.0), Vector3(10.0, -3.6, -8.0), 3.12, 0.48, [
		{"u": 8.0, "y": 0.0, "w": 2.8, "h": 2.5, "head": "flat"},    # x = -6.0 -> diplomatic_pouch_cage!
	], false, "iz.iron")

	# 6. HERO PROP #1: Rare-Earth Spectral Assay Bench (`rare_earth_assay_vault`: X in [-14, +2], Z in [-24, -8])
	kit.call("bx", "iz.slate", Vector3(-6.2, -3.14, -18.2), Vector3(4.20, 0.92, 1.24), true)
	kit.call("bx", "iz.marble.d", Vector3(-6.2, -2.66, -18.2), Vector3(4.30, 0.08, 1.32), false)
	# Glowing prismatic spectral assay lamp + rare-earth ore crystal specimens + brass ingot balance!
	kit.call("cyl", "iz.iron", Vector3(-7.4, -2.26, -18.2), 0.05, 0.72, 10, false)
	kit.call("bx", "iz.brass", Vector3(-7.4, -1.86, -18.2), Vector3(0.42, 0.22, 0.32), false)
	kit.call("cyl", "iz.glow.ore", Vector3(-7.4, -2.02, -18.2), 0.14, 0.12, 12, false)
	for oi in 5:
		var ox := -7.0 + float(oi) * 0.42
		kit.call("cyl", "iz.glow.ore" if oi % 2 == 0 else "iz.glow.amber", Vector3(ox, -2.50, -18.1), 0.07, 0.22, 10, false)
	# Brass ingot assay scale on east end of bench
	kit.call("cyl", "iz.brass", Vector3(-4.8, -2.30, -18.2), 0.035, 0.62, 10, false)
	kit.call("bx", "iz.gilt", Vector3(-4.8, -2.02, -18.2), Vector3(0.84, 0.04, 0.04), false)
	# Assayer stool aligned DEAD-ON `assay_1` (`x = -6.2, z = -16.90` -> ZERO floating!)
	kit.call("cyl", "iz.hardwood", Vector3(-6.2, -3.34, -16.90), 0.24, 0.52, 12, true)
	# Stacked rare-earth & goldwork bullion crates + Lootable Sample Box (`chest_vault_samples`)
	IzParts.add_crate_stack(kit, Vector3(-11.4, -3.6, -21.2), "ore", 0.15)
	IzParts.add_crate_stack(kit, Vector3(-11.4, -3.6, -11.4), "ore", -0.18)
	kit.call("bx", "iz.hardwood", Vector3(-1.2, -3.22, -21.5), Vector3(1.16, 0.76, 0.78), true)
	kit.call("bx", "iz.gilt", Vector3(-1.2, -2.82, -21.5), Vector3(1.20, 0.05, 0.82), false)

	# 7. HERO PROP #2: 0.5 t CUSTOMS-IMMUNE DIPLOMATIC POUCH WEIGH-CAGE (`498 / 500 kg` + Crescent-Nick Black Crate #3!)
	IzParts.add_pouch_weigh_cage(kit, Vector3(-1.6, -3.6, -1.8), -0.50)
	# Heavy iron-and-brass Lead-Seal Crimping Press & weighing ledger desk beside the Weigh-Cage (`x = 2.6, z = -4.6`)!
	kit.call("bx", "iz.hardwood", Vector3(2.6, -3.14, -4.6), Vector3(2.10, 0.92, 0.96), true)
	kit.call("bx", "iz.iron", Vector3(2.6, -2.66, -4.6), Vector3(2.14, 0.05, 1.00), false)
	kit.call("bx", "iz.iron", Vector3(2.0, -2.42, -4.6), Vector3(0.46, 0.44, 0.36), false)   # lead-seal press frame
	kit.call("cyl", "iz.brass", Vector3(2.0, -2.12, -4.6), 0.05, 0.34, 10, false)           # press screw spindle
	kit.call("bx", "iz.gilt", Vector3(2.0, -1.96, -4.6), Vector3(0.56, 0.06, 0.06), false)  # press cross-lever!
	kit.call("bx", "iz.parch", Vector3(3.1, -2.61, -4.6), Vector3(0.62, 0.05, 0.44), false) # Tarsde manifest ledger
	kit.call("cyl", "iz.crimson", Vector3(3.45, -2.59, -4.5), 0.08, 0.06, 10, false)        # wax pot
	# Stepped pyramid of stamped cast-iron 50 / 100 / 500 kg calibration counterweights on foreground floor (`x = -4.4, z = -4.2`)!
	kit.call("cyl", "iz.iron", Vector3(-4.4, -3.38, -4.2), 0.42, 0.44, 14, true)
	kit.call("cyl", "iz.brass", Vector3(-4.4, -3.14, -4.2), 0.43, 0.06, 14, false)
	kit.call("cyl", "iz.iron", Vector3(-4.4, -2.96, -4.2), 0.32, 0.30, 14, false)
	kit.call("cyl", "iz.iron", Vector3(-4.4, -2.72, -4.2), 0.22, 0.22, 12, false)
	kit.call("cyl", "iz.brass", Vector3(-4.4, -2.56, -4.2), 0.08, 0.14, 10, false)
	# Stacked iron-hooped diplomatic mail dispatch drums with leather tie-straps, brass plates & crimson wax seals!
	for pi in 3:
		var px_m := -5.4 + float(pi) * 0.82
		kit.call("cyl", "iz.hardwood.l", Vector3(px_m, -3.26, -0.4), 0.36, 0.68, 14, true)
		kit.call("cyl", "iz.iron",       Vector3(px_m, -3.48, -0.4), 0.375, 0.06, 14, false) # lower iron hoop
		kit.call("cyl", "iz.iron",       Vector3(px_m, -3.04, -0.4), 0.375, 0.06, 14, false) # upper iron hoop
		kit.call("cyl", "iz.awning.c",   Vector3(px_m, -2.93, -0.4), 0.33, 0.04, 12, false)  # tied canvas cap
		kit.call("cyl", "iz.crimson",    Vector3(px_m, -2.89, -0.4), 0.16, 0.05, 10, false)  # stamped crimson wax seal
		kit.call("bx",  "iz.brass",      Vector3(px_m, -3.26, -0.76), Vector3(0.22, 0.14, 0.03), false) # brass seal tag
	kit.call("bx", "iz.iron", Vector3(3.6, -3.26, 0.4), Vector3(1.18, 0.68, 0.78), true)    # chained iron diplomatic lockbox
	kit.call("bx", "iz.brass", Vector3(3.6, -2.90, 0.4), Vector3(1.22, 0.06, 0.82), false)
	kit.call("bx", "iz.iron", Vector3(-5.8, -3.28, 2.2), Vector3(1.12, 0.64, 0.74), true)
	kit.call("bx", "iz.brass", Vector3(-5.8, -2.94, 2.2), Vector3(1.16, 0.05, 0.78), false)
	# Flanking legal rare-earth bullion pallets & stamped sealed pouches waiting for Tarsde sealing!
	IzParts.add_crate_stack(kit, Vector3(-10.8, -3.6, -2.0), "ore", 0.08)
	IzParts.add_crate_stack(kit, Vector3(-10.8, -3.6, 1.8),  "ore", -0.10)
	IzParts.add_crate_stack(kit, Vector3(6.8, -3.6, -2.2),   "ore", -0.14)
	IzParts.add_crate_stack(kit, Vector3(6.8, -3.6, 1.8),    "iron", 0.22)
	# Mason's Kit subterranean plinth/iron rail + RUGGED IRON-CAGED VAULT PENDANTS cleanly offset from weigh-cage silhouette!
	IzParts.add_room_trim(kit, Vector3(-13.6, 0, 3.66), Vector3(9.6, 0, 3.66), -3.6, -0.54, "iz.ashlar.d", "iz.iron", -1.0)
	IzParts.add_room_trim(kit, Vector3(-13.6, 0, -7.65), Vector3(9.6, 0, -7.65), -3.6, -0.54, "iz.ashlar.d", "iz.iron", 1.0, [[-7.65, -4.35]])
	# Oiled-cedar & wrought-iron wall rack holding sealed brass diplomatic courier dispatch cylinders on left vault wall (`z = -7.45`)!
	kit.call("bx", "iz.hardwood.l", Vector3(-1.4, -2.05, -7.52), Vector3(3.40, 1.56, 0.30), true)
	kit.call("bx", "iz.brass",      Vector3(-1.4, -1.29, -7.48), Vector3(3.46, 0.08, 0.34), false)
	kit.call("bx", "iz.brass",      Vector3(-1.4, -2.81, -7.48), Vector3(3.46, 0.08, 0.34), false)
	for rsx: float in [-3.07, 0.27]:
		kit.call("bx", "iz.iron", Vector3(rsx, -2.05, -7.46), Vector3(0.12, 1.58, 0.36), false)
	for cyi in 5:
		kit.call("hcyl", "iz.brass", Vector3(-2.6 + float(cyi) * 0.60, -1.78, -7.36), 0.08, 0.42, "z", 10, false)
		kit.call("hcyl", "iz.crimson", Vector3(-2.6 + float(cyi) * 0.60, -2.32, -7.36), 0.08, 0.42, "z", 10, false)
	IzParts.add_ceiling_lantern(kit, -0.54, Vector2( 6.2, -16.0), "vault", 0.46)
	IzParts.add_ceiling_lantern(kit, -0.54, Vector2(-6.2, -16.0), "vault", 0.46)
	IzParts.add_ceiling_lantern(kit, -0.54, Vector2(-4.8,  -0.4), "vault", 0.42) # cleanly offset right-foreground of weigh-cage (ZERO apex clip in Shot 18!)
	IzParts.add_ceiling_lantern(kit, -0.54, Vector2( 4.2,  -1.8), "vault", 0.46)
	# Rugged riveted wrought-iron CAGED bulkhead vault sconces along stone walls (ZERO parlor sconces!)
	IzParts.add_caged_vault_sconce(kit, Vector3(-13.6, -1.6, -1.8), Vector3(1, 0, 0))
	IzParts.add_caged_vault_sconce(kit, Vector3( 9.55, -1.6, -1.8), Vector3(-1, 0, 0))
	IzParts.add_caged_vault_sconce(kit, Vector3(-1.6, -1.6, 3.62),  Vector3(0, 0, -1))
	IzParts.add_caged_vault_sconce(kit, Vector3( 4.2, -1.6, 3.62),  Vector3(0, 0, -1))
	IzParts.add_caged_vault_sconce(kit, Vector3(-3.6, -1.6, -7.56), Vector3(0, 0, 1))

	# 8. Interactive Prompts (2 hero gadgets + 1 lootable chest in Z8!)
	z.call("u", "spectral_assay_bench", Vector3(-6.2, -2.4, -17.4),
		"Run Rare-Earth Spectral Assay Lamp & Ingot Scale", func() -> void: h.call("action_spectral_assay"), "use")
	z.call("u", "pouch_weigh_cage", Vector3(-1.6, -2.4, -0.6),
		"Weigh 0.5 t Diplomatic Pouch & Inspect Black Crate", func() -> void: h.call("action_pouch_weigh_cage"), "use")
	z.call("u", "chest_vault_samples", Vector3(-1.2, -2.7, -21.5),
		"Open Subterranean Rare-Earth Assay Box", func() -> void: h.call("open_chest", "chest_vault_samples"), "loot")

	# 9. Bright Caged Electric Vault Lights (3 lights in Z8 — crisp dramatic contrast with physical caged fixtures!)
	var l1: OmniLight3D = z.call("lamp", Vector3(6.2, -1.3, -16.0),  Color(1.00, 0.80, 0.52), 8.2, 22.0, false)
	var l2: OmniLight3D = z.call("lamp", Vector3(-6.2, -1.3, -16.0), Color(0.84, 0.96, 0.90), 8.8, 22.0, false)
	var l3: OmniLight3D = z.call("lamp", Vector3(-4.4, -1.3, -0.8),  Color(1.00, 0.78, 0.48), 9.8, 24.0, false)
	z.set_meta("elec_lights", [l1, l2, l3])

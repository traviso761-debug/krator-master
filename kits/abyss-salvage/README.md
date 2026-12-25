# kits/abyss-salvage: Abyssal Salvage Kit (Kenshi-Swamp Influenced)

Compact salvage-architecture kit for East Abyss hamlets, small marsh villages, and outer suburbs of
Mungo and Locus. Read in place via `abysssalvage.py` on the Locus/Yuni `ASSET` frame (zero extra draw calls;
reuses existing `corrugate`, `rust`, `plank`, `timber`, `bark`, `rubble`, `canvas`, and `glowmat` material families).

## Two sets

The fourteen **swamp pieces** below (`src/65s-*.js`, `abysssalvage.FILES`) are read by Locus's and Mungo's pages. The seventeen **Yuni scrap
pieces** (`src/65y-yuni-scrap.js`, `named in tools/kit_pack.py`; keys `ysc_*`, culture `yuni`) are for Darling (`openworld/kyrene-fall/PLAN-DARLING.md`)
and load only in `tools/kit_pack.py`, so those pages do not change. They are Yuni's shapes (parabolas, battered walls, torons of cut pipe, the
hyperboloid) in the rusted plate of the wrecked habitat Kyrene, with that wreck's own colours. Godot's pack:
`python3 tools/kit_pack.py --export-glb abyss-salvage --variants 3`.

- Homes: `ysc_egg_hut` (8 x 8), `ysc_egg_cluster` (12 x 11), `ysc_plate_house` (11 x 10), `ysc_drum_house` (15 x 13, rich).
- Trade: `ysc_arcade_shop` (12 x 10), `ysc_vault_hall` (20.4 x 26.4), `ysc_breakers_shed` (18 x 14), `ysc_sorting_yard` (18 x 14).
- Town: `ysc_waypost` (20.4 x 20.4), `ysc_granary` (12 x 12), `ysc_cistern` (13 x 13, about 470 m3).
- Ranger post: `ysc_rangers_hall` (24 x 17), `ysc_barracks` (11 x 25), `ysc_watch_tower` (9 x 9, 25 m high), `ysc_wall` (12 x 3), `ysc_gate`
  (18.8 x 7), `ysc_bounty_board` (4 x 2).

Their footings go 0.4 to 0.6 m into the ground on purpose.

## Swamp pieces (14)

- `swamp_dome_hall` (`18 x 18`): large patchwork riveted-plate saucer dome on cross-braced stilts, collared gabled airlock, wrap-around catwalk, steep stair, braziers, guyed mast.
- `swamp_tavern_dome` (`16 x 16`): stilt salvage dome tavern with collared airlock, lit overhead signboard, and flanking fire-braziers.
- `swamp_pod_hut` (`10 x 10`): small circular patchwork stilt pod with true pitched gable entry hood and stovepipe.
- `swamp_shack_a` (`11 x 10`): elevated plank-deck lean-to salvage shack with flush trapezoidal shed walls and rafter tails.
- `swamp_shack_b` (`13 x 10`): double-bay elevated stilt dwelling with interlocking flush shed wings (zero roof-wall gaps).
- `swamp_workshop` (`14 x 11`): elevated iron workshop/smokehouse with conical flue hood, triple exhaust vents, and deck hoist beam.
- `swamp_storehouse` (`11 x 11`): tall windowless ribbed-iron stronghouse with exterior steel buttresses and pitched armored ridge roof.
- `swamp_gatehouse` (`12 x 10`): timber-and-corrugate marsh watch-gate with braced blast shields and tin-canopied crow's-nest; a road runs through it, 5.8 m wide and 2.6 m high, with the stair at one side.
- `swamp_paddy_ring` (`18 x 18`): bolted sheet-pile & plank sump-pit cofferdam with 4-face perimeter walkway, radial service bridge, 6-blade wind-rotor dredge derrick, and discharge pipework.
- `swamp_ribbed_rotunda` (`20 x 20`): Kenshi-style wide armored swamp dome on a sheet-piled mud caisson with 12 curved external arch-ribs, recessed slit-window collar, exhaust cupola, and boarding ramp.
- `swamp_canopy_platform` (`19 x 22`): elevated circular caisson platform with splayed-pole ochre tarp canopy, ring bar counter, sloped bridge gangway, and lower dockside stage.
- `swamp_vault_pod` (`10 x 14`): elongated boat-ribbed barrel-vault salvage hull pod on splayed spider-leg stilts with external iron hoop-ribs and gabled porch hood.
- `swamp_patchwork_outpost` (`14 x 13`): multi-level patchwork stilt outpost with covered front veranda deck, gabled main cabin, and offset upper lookout loft.
- `swamp_corduroy_dock` (`14 x 12`): bundled corduroy swamp-log boardwalk ramps meeting a stilted skiff-dock landing stage with open-front salvage cargo shelter and crooked lantern mast.

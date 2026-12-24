# kits/tin-skulls: known issues

- **Textures are library stand-ins in two places** (`materials.json`, 2026-12-14): Stalker plate draws as
  `metal.enamel.scoured` and the yardang rock as `rock.sandstone.varnish` (palette-tinted down). No set is a Stalker's
  own plate; `core/materials/PROMPTS-NEEDED.md` has the row.
- **The wreck's skin is faceted**: eight panels round the half and a band a storey, with tears by hash; no flutes or crush
  as `87-launch.js` draws the standing vehicle.
- **The hall above the bays is empty volume.** `tools/asbuilt` counts it as unclaimed (not gated): the bay rooms are 3.2 m
  boxes on the floor of an 80 m hall.
- **Dugout vaults** run under the record's room height near the walls (the curve; `tools/asbuilt` "height", not gated).
- **The Oil Chapel is open to the sky** (a bell stood on its throat): `tools/asbuilt` reads "nothing drawn over the room".
- **Godot**: not captured yet (T6); `tools/modhouse/kit_capture.js` lives on PR 34's branch.
- **The field is data, the page draws its pieces one each.** `TSCRASH.FIELD` places 53 shed panels, 21 overhangs and the
  ring sections; the sheet shows one overhang (`tsw-overhang`), not the field laid out. Laying it is for the region
  (`openworld/catch-bowl`) with the oasis.
- **The crash's numbers are assumed** (nose first from orbit, the owner's ruling; 280 m/s and 8 degrees at the ground; the bridge in the shroud's barrel): LORE says none
  of them. The field's length was tuned to keep the Declaration Post 5 km or more from the water.
- **The sub-camps** draw nothing on this page: `TSCAMP.subCamp` is data for the region (`openworld/catch-bowl`) to place.

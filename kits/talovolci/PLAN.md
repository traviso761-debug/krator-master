# Talovolci Kit (`kits/talovolci`)

## 1. Culture, Scale & Architectural Identity
- **Culture:** `talovolci` (two-armed Cloud Giants of the Southern Highlands, `2.3–2.6 m` tall, ~1.42x human scale; `LORE.md` §6.21, `lore/tongues-of-krator.html`, `core/simulation/PROPOSAL-GUARI-TALOVOLCI.md`).
- **Clearances:** Cloud Giant portals clear `>= 3.0 m` (`TV_GIANT_DOOR = 3.25 m`, monumental portals `3.6–4.2 m`); habitable vaults/eaves clear `>= 3.6 m` (`TV_GIANT_VAULT = 4.0 m`).
- **Stratified Gallo-Izani Synthesis:**
  - **Gaulish Vernacular Base (`gaulish`):** Battered drystone plinths, circular/polygonal wattle-and-daub and oak-stave roundhouses (`9–18 m` span), steep conical pandan/straw/moss thatch roofs with gabled porches, smoke-hoods, and cast-bronze *spirla* finials, plus Godstep vesicular-basalt steadings.
  - ***Murus Gallicus* Fortifications (`murus`):** Drystone highland granite/basalt ramparts interlaced with projecting oak tie-beam headers (`endgrain`) pinned by iron spikes, crowned with oak breastworks and Ogham-notched corner posts.
  - **Gallo-Roman / Izani Urban & Monumental (`izani`):** Coursed golden-buff sandstone ashlar, *opus vittatum* brick-banded walls, round-arched colonnades, terracotta pantile and highland slate roofs, mosaic courts, concentric *fanum* ambulatory temples, *thermae* bathhouses, forum basilicas, and Izani Legion-veteran villas.
  - **Spiral Rule & Ogham Script:** Every spiral motif (`TV_SPIRALS`) turns **clockwise outward (`+1`)** except the taboo omen shrine `tv_mirror_omen_shrine` (`-1`, *Levtonemetos*). Signage uses edge-cut Ogham stave notches bookended by clockwise spirals.
  - **Rounded-Spiral Village Vignette (`tv_spiral_village`):** Ascending clockwise spiral cobble lane retained by *murus gallicus* banks leading to a crowned chief's *nemeton* roundhouse.
  - **Default-ON Interiors:** `KIT.interiorsDefaultOn = true` furnishes every building on load via `kits/interiors/sets/talovolci.js` and bespoke `talovolci_hero_*` catalog stations.

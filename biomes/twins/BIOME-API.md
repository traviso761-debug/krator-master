# biomes/twins: BIOME-API

The kit's surface, engine-independent (everything through `BIO`, `core/biome`). A host binds it with `BIO.init({tags:'twins', ...,
fields})` and provides these fields (`BIO.host.fields`): `slope`, `hollow`, `face`, `talus`, `scree`, `obsidian`, `lichen`, `snow`, `rime`,
`warm` (0..1 in a warm breath: a tube's skylight or mouth, an oasis), `path` (the trodden route), `blocks` (optional: a boulder field's density),
`heat` (optional: °C from `KTHERM`), `cls` (optional: oasis ground classes), and the core's `wet`, `salt`, `upland`, `cold`, `rock`.

| Call | What |
|---|---|
| `TWINS.build({R, quality, box, route, warm, brows, decoy, oasis})` | the ground's loose stuff over `box`, the guides' cairns along `route`, the warm collars and H₂S decoy-tube indicators over `warm`/`brows`, and thermal zonation over `oasis`; returns counts + `bySpecies` |
| `TWINS.groundAt(x, z, o)` | the ground's class weights `{scree, obsidian, snow, rime, path, moss, lichen, sinter, mat, mud, turf, ice, sulph, crust, ash}` |
| `TWINS.GROUND` | the ground classes: `{col, name}` each (sRGB) |
| `TWINS.SPECIES` | 18 audited species with `id`, `key`, disjoint `items`, `KTAGS` tags and `harvest: HV(...)` (`0` flora on frozen `warm == 0` scree) |
| `TWINS.FLORA_ITEMS` | the 18 biological flora item keys gated strictly on `F.warm >= 0.08` |
| `TWINS.PAL` | the items' tints |
| `TWINS.tagsOf(label)` | the inspector's words and species tags for an item |
| `TWINS.TAGS` | `{climate:'cold..polar', aridity:'semiarid', abyssal:false, riparian:'no', koppen:['ET','EF']}` |

Items (`BIO.def`):
- Ground, cairn & wreck features: `boulder`, `block`, `stone`, `obsidian`, `cairnstone`, `cone`, `plank`, `wheel`, `strongbox`, `iceblock`.
- Mineral & flora (18 species): `fern` (`fumarole-fern`), `cushion` (`cinder-cushion`), `sedge` (`bobby-sock-sedge`), `kbole` + `kcrown` (`dwarf-agate-pine`), `needles` (`brimstone-needles`), `sulfidecrust` (`sulfide-lichen`), `iciclemoss` (`icicle-moss`), `brimcup` (`brimstone-cup`), `erebuslotus` (`erebus-lotus`), `stromatolite` (`sinter-stromatolite`), `liverwort` (`steam-liverwort`), `samphire` (`mudpot-samphire`), `obsbeard` (`obsidian-beard`), `wormwort` (`vent-tube-wormwort`), `pyrobladder` (`pyroduct-bladder`), `quillwort` (`tarn-quillwort`), `fumarolecrust` (`fumarole-crust`), `agateheath` (`agate-heath`).

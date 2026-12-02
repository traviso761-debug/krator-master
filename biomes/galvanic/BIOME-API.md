# biomes/galvanic: the API (the Rift battery)

The kit on the biome core's contract (`core/biome/README.md`), registered as `BIO.kit('galvanic')`, its object `GALV`. A host reads its fragments in
place (the pooled-folder rule: name them in its `build.py`): `src/40-galvanic-cell.js` (`[G data]`), `src/50-galvanic-species.js`,
`src/60-galvanic-place.js`, `src/70-galvanic.js`. Its own pages are station 1 (`dist/galvanic.html`), station 2, the Deep
(`dist/galvanic-deep.html`) and station 3, the Gossan Hills (`dist/galvanic-gossan.html`) (`PLAN.md` section 12).

## The physics (`GALV_PHYS`, also `GALV.PHYS`; `[G data]`, `tests/test-galvanic.js`)

| Call | Returns |
|---|---|
| `rest(mineral, pH, o2)` | a sulfide's rest potential, V (pyrite, chalcopyrite, galena, sphalerite; the table is at pH 2, 0.21 atm O2) |
| `cell({cathode, anode, pH, o2, T, wet, insul, pump})` | `{ocv, v, i, p, lost, alive}`: open circuit (V), the line (V, half the open circuit), current (mA/m2), power to the life (mW/m2), power lost to the rock's short circuit (the unsheathed share), alive when p is 2 mW/m2 or more |
| `yield(i, p, {eff, kJg, solid})` | a year of it: `{kJ, biomass (g/m2), eMol, feooh (g), crustMm, metreYears, zns (g), zinc (g), anodeMm}` |
| `acid({ore, flow, o2, T})` | pyrite's run-off: `{rate, H, pH, vsRioTinto}` (ore: m2 of exposed grain surface; flow: L/s) |
| `stream({pH0, Q0, q, s})`, `streamAtPH(stream, pH)` | down a stream at s m: `{pH, Q, terrace (0..1: the ochre's band, pH 2.8-4), colour (hex), acid}`; where it crosses a pH |
| `level(day, {amp, low})`, `season(day)` | the terminal sea against its mean (m): lowest day 70, highest ~252, a 1.2 m swing (default taken); `{level, wet, o2At(y)}` |
| `floodDays(y)`, `store(y, {cap, fill, day})` | the days a year a height lies under the sea; the store jar there: `{alive, charge, floodDays, min}` |
| `tide(t)`, `tidePhase(t)`, `pumpAt(u)`, `pumpHour(day)`, `TIDE` | the daily tidal pump (the owner, 2026-11-12), 0..1: t a clock in world days or `ATMOS.libration(t)`'s record (the same phase the Gills' breath reads); peak at the top of the giant's nod, mean 3/8; `cell({pump})` swells the current by 0.6 x it; `pumpHour(day)` the hour of the peak |
| `emf({pH, o2, ehDeep})`, `sp(d, {pH, o2, ehDeep, depth})` | the geobattery (station 3): an ore body across the water table, the gap (V) from its top's Eh (pyrite at the gossan's pH) to its reducing depth (default -0.1 V); the self-potential on the surface d m from its crest (V: -0.34 at the top by default, a pole at `depth` m carrying half the gap) |
| `GUILDS`, `niche(guild, {pH, hat, floodDays, brine, water, seep})` | `[G data]` geochemical suitability `0..1` for the five electro-trophic circuit guilds (`anode`, `ochre`, `flood`, `brine`, `tidal`); strictly `0` on leached dry gossan caps (`hat >= 0.2`) or neutral soil (`pH >= 4.8`) |

`GALV_SITES.strand`, `GALV_SITES.deep` and `GALV_SITES.gossan` are the stations' records (JSON: the survey's numbers and each page's shapes: the strand or
the hill, the Deep and its shelf, the chimneys, the mounds, the ore, the water table, the seeps, the streams).

## The 18 native species (`GALV.SPECIES`, `GALV.byKey`, `GALV.plantOfItem(item)`, `GALV.HARVEST`)

Strictly zero bioluminescence / zero emissive across all 18 native species (all sheen is thin-film oxide tarnish or metallic sulfosalt reflectance) and low/moderate stature (`0.05-3.2 m` millennial cathodic accretion; `GALV.canopyH(x, z, opt)`):

- **Core battery frame (5):** `crust` (`gvcrust`), `runner` (`gvrunner`), `mast` (`gvmast`, `gvfrill`), `reef` (`gvreef`), `jar` (`gvjar`).
- **Anode & sulfide-grain guild (3):** `vitriolmat` (`gvvitmat`, `gvvitcryst`), `sphaleriteweb` (`gvwebmat`, `gvwebhub`), `sulfurchimney` (`gvsulfcone`, `gvsulflip`).
- **Acid stream & pH 2.8-4 ochre-drop guild (4):** `ochreweir` (`gvweirshelf`, `gvweirlip`), `compassvane` (`gvvanecomb`, `gvvaneblade`), `copperplume` (`gvplumerod`, `gvplumefrond`), `vitriolhair` (`gvhairhold`, `gvhairstream`).
- **Submerged deep-cell & seasonal anoxic flood guild (4):** `cathodetower` (`gvtowerstack`, `gvtowercrown`), `ionbladder` (`gvionsac`, `gvionstem`), `greigitesponge` (`gvsponge`, `gvspongepore`), `brineshunt` (`gvshuntseg`, `gvshuntstilt`).
- **Tidal-libration crack & gossan-toe boundary guild (2):** `tidevalve` (`gvvalvebulb`, `gvvalvelip`), `gossanseep` (`gvseepskirt`, `gvseepthroat`).

Tags: the project's (`climate`, `aridity`, `abyssal`, `riparian`, `koppen`) plus `native`, `alien`, `energy: 'galvanic'`, `guild`, `partner`, `acid`
(the pH band), and `harvest` (`HV` metadata).

## Placing it

```
GALV.build({R, quality, ph(x,z), flood(x,z), store(x,z), hat(x,z), brine, streams, mounds, seeps, deep, spires, world, keep(x,z)})   // -> counts; GALV.PLACED: [kind, x, y, z, live, why, heightM]
```

- `ph` the pH of the ground's water (the life keeps under 4.9, where the minerals still carry current); `hat` the leached gossan cap mask (`0` where sulfides remain, `1` on dry oxidised iron hat: strictly zero battery placement above `0.12`); `brine` whether pooled marine/crater brine is present (`false` on upland station 3, excluding `cathodetower` and `brineshunt`); `flood` the days a year under the sea or water table; `store(x, z)` the jar/sac state on the page's day (`GALV_PHYS.store`).
- `streams` `[{F: {at(x,z) -> {d, s, a}, point(s), L, seg}, w, T: [{s0, s1, y, w}], tread(s), bed0(s), name}]`: masts, compass vanes, copper plumes and vitriol hair stand in acid runs, ochre weirs and reefs on the treads; `mounds` `[{x, z, r, h}]` and `seeps` `[{x, z, r}]`: anode cushions, sphalerite webs, sulfur chimneys, tide valves and gossan-seep collars ring their wet redox toes (never on dry leached mound caps); `deep` `{x, z, r}`: reefs, cathode towers, ion bladders, greigite sponges and brine shunts round its rim; `spires` `[{x, z, r, h}]` (the relict chimneys): reefs, cathode towers, runners and sulfide vents crowd their rubble; `world` the placement's KRAND key (default `'galvanic/strand'`: station 1's).
- `flood` is the host's: on the strand and at the Deep the sea's, on the hill the water table's (station 3, read on the slope without its channels).
- Every cell is `KRAND.cell(seed, ix, iz)` or `KRAND.hash(seed, i, k, salt)`, seated on `BIO.drawnH` (`KDRAWN`) with `BIO.range` chunk culling (`650 m` floor/stream guilds, `1600 m` reefs and cathode stacks); colonies keep clear through `KSPACE`.
- The host draws the ground, the water and the acid (`GALV.LOOKS.acid`, `GALV.LOOKS.ochre`: `core/water` looks as data, set by the page's
  `89w-host-water.js`).

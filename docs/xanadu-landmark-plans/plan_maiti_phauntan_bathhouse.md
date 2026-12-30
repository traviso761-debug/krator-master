# Māiti-Phāuntan Hero Bathhouse & Aristocratic Retreat — Architectural & Interactive Master Plan
**"The House of the Mighty Fountain" (*Dār al-Māiti-Phāuntan*, `godot/maiti_phauntan_baths.tscn`)**

> **Quality Bar:** Fulcrum Sanctum / Black Monastery AAA benchmark (`grand-interiors` Steps 1–12: plan-as-data `0` faults, `WalkAudit` 100% rooms & `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, `coplanar.py --min=0.50` = `0`, 3-tier lighting contrast, 19 interactive physical-verb gadgets + 3 cross-zone linkages, real MakeHuman MPFB2 `KratorSimCrowd` + `KMover` 7-day simulation, and Fresh Blind Critic PASS `>= 8.0` on all axes with `0` P0 blockers).

---

## 1. Canon Grounding, Open-World Anchor & Economic Context

- **Site & Canon Identity:** **Māiti-Phāuntan** ("Mighty Fountain", formerly `Hoṭ-Bāṭh` in `settlements/xanadu-lake/hot-bath/PLAN.md`; Coleridge: *"a mighty fountain momently was forced"*). Table ID `xl.hot-bath`, Sim ID `lk.hot-bath`, Tune ID `xan.lake.hot-bath`, Key `hot-bath`. Province `P1` (`Lēk-Shor`), `70 km` across Lake Erehwon from **Erehwon** (`s57bkv9741`), call 6 of 7 on the **`round.south-east`** launch circuit. Population **`1,800`** (`327` households; `45%` poor / `40%` mid / `15%` rich; `20%` Andean-terraced set).
- **Exact Open-World Coordinates:**
  - **Scale model `5.1` px:** `[876.0, 1507.98]` · **`1:1` sphere `(x, z)`:** `[-168000.0, -64040.0]`
  - **`1:20` drawn `origin_sphere` (`world_map.py`):** **`[-232304.8, -66013.5]`** · **`datum_m`:** **`-520.0 m`** (Lake Erehwon waterline)
  - **Lake-town mount (`godot/data/xanadu-lake/towns.json`):** `rot = 0.523599 rad` (`30°`), `centre = [0.0, -66.1]`, `bearing_deg = 150`, `mount_r = 3500 m`. Replaces & vastly expands the existing shorefront `xa_bath` lot (`hot-bath:19`, local `(25.85, 5.22, 55.69)`, `34×38 m`) plus its contiguous sinter-terrace hillside up into the `baths` quarter (`X in [-22, +68]`, `Z in [-12, +96]`, local origin `(24.0, 0.0, 42.0)` directly facing the lake quay and the first bridge over the sacred River Ālph `3.8 km` NE).
- **Climate, Pressure & Geothermal Geology:**
  - **Climate:** `Cfa` humid subtropical (`tm = 25.0 °C`, `tc = 18.0 °C`, `tw = 31.0 °C`, rain `1,396 mm/yr`, `erehwon_vale` golden alpenglow & lake mist).
  - **Air Pressure:** **`1.707 atm`** at `-520 m` Lake Erehwon datum (`1.681 atm` at town bench) — thick, warm, steam-holding valley air where geothermal plumes hang in sculpted golden shafts!
  - **Volcanic Springs:** Warm northern flank of Lake Erehwon's east caldera volcano (`volc_erewhon_east`, `28 km` south). Natural `68 °C` mineral-sulfur springs deposit cream-ivory **opaline sinter** (`ground.sinter.opaline`) and yellow sulfur crusts (`ground.sulfur.crust`) — producing **`40 t/yr` sulfur** (`lk.hot-bath.sulfur`, 85% shipped to Erehwon), alongside `281 t/yr` lake fish and `135 t/yr` terraced grain.
- **Canon Tensions Woven into Architecture & Simulation:**
  1. **Traveling Aristocracy & Court Faction Intrigue:** Wealthy Erehwon guildmasters (`magnate`, `guild_goldsmith`, `rich`), Grand Divan officers (`vizier`), Pleasure-Dome courtiers/musicians (`pleasure`), and quiet winter/spring emissaries from both the **Sultan's Court** and the **Heir's seat at Gihon/Phēr** arrive on scheduled launches (`round.south-east`) and stay for 2–3 days at the private upper **Terraced Aristocratic Retreat**, guarded behind carved *harem* latticework (`xanadu_court_harem_lattice`) and palanquin curtains!
  2. **The White Lily's Petition (`hot-bath/PLAN.md:117`):** The **Order of the White Lily (`monk_white_lily`)** sends chronic patients down from Qiblai and Erehwon to soak in the sulfurous mineral waters and petitions for an Order annex; the hereditary Bath-Keepers resist the monks' austere silence and pool rules inside the voluptuous Pleasure-Dome-style retreat.
  3. **Pilgrims' Lustral Bath (`flashing-eye/PLAN.md:243,254`):** Pilgrims bound for the Flashing Eye volcano sanctuary bathe first at Māiti-Phāuntan's public ghat pools before taking the shore road to `Sani-Grīnari`.
  4. **Sulfur Off the Books (`hot-bath/PLAN.md:119`):** Beneath the boiler hypocaust and sinter cisterns, an off-ledger side sluice bleeds pure sublimed sulfur blooms into waxed casks bound for shadowy night buyers making black powder!

---

## 2. Ten-Point `grand-interiors` Architectural Worksheet

1. **Tectonic Law:** Terraced **Xanadui *pishtaq* & Safavid-Ottoman hammam vaults** rising out of natural stepped **opaline sinter pools**! Lower levels are heavy battered dark basalt & wet-ghat masonry (`xa_basalt`, `stone.ghat.wet`) resisting corrosive sulfur steam; upper aristocratic pavilions lighten into turquoise glazed tilework (`xBTile`), rosewood *mashrabiya* screens, gilded copper domes pierced with star-shaped glass *oculi* (`xGlass`), and slender octagonal **sinter-stone & cedar wind-catchers**.
2. **Scale & Dual Hospitality Order:**
   - **Public Bathing Order (`y = 0.0..+6.8 m`):** Broad lakefront *ghat* steps, `3.2 m` wide twin-aisle steam cloister, democratic `12 m` Grand Public Hammam dome where fishers, sulfur-scrapers, White Lily patients, and pilgrims soak side by side.
   - **Aristocratic Retreat Order (`y = +4.2..+11.4 m`):** Elevated, breeze-cooled private *iwan* loggias, private marble-and-celadon plunging suites, music-and-sorbet pavilion, and *palanquin* landing ramp sealed by a brass-studded cedar screening gate where only bearers of the Bath-Master's jade tally or aristocratic launch parties ascend freely.
3. **Three-Tier Lighting & Steam Script:**
   - **Tier 1 (Lakefront & Sinter Terraces):** Brilliant golden-subtropical `Cfa` sunlight (`2.6×`), sparkling azure Lake Erehwon reflections, hanging sunlit steam mist over tiered travertine-sinter pools.
   - **Tier 2 (Grand Hammam & Private Suites):** Sculpted **star-oculus god-rays** piercing dim vaulted turquoise tile halls (`sky = 0.14`, warm rose-amber oil sconces + cool cyan-emerald mineral pool glow bouncing upward onto muqarnas vaults!).
   - **Tier 3 (Geothermal Hypocaust & Sub-Sinter Sluice Vault, `y = -3.6 m`):** Dark volcanic basalt chamber lit strictly by shimmering **volcanic-amber magma-flue vents**, bronze pressure-gauge lanterns, and greenish-yellow **sublimed sulfur blooms**!
4. **Acoustic Envelope:** Continuous low rush of the **Mighty Fountain geyser jet** erupting at the central court every 12 sim-minutes (Coleridge's *"momently was forced"*), lapping marble *salsabil* water chutes, resonant vaulted splashing inside the domes, soft **hammered dulcimer (`xanadu_court_dulcimer`)** melodies drifting from the Aristocratic Music Iwan, and muffled hissing copper manifolds in the hypocaust below.
5. **Material Palette:** Cream opaline sinter (`ground.sinter.opaline`), glazed turquoise & cobalt hexagonal hammam tiles (`xBTile`), dark wet basalt ashlar (`stone.ghat.wet`), verdigris & burnished copper pipes, carved cedar/rosewood *mashrabiya* latticework, gold-veined travertine hammam slabs (`xanadu_court_hammam_slab`), scarlet-and-saffron *suzani* silk hangings, and crystalline yellow sulfur encrustation (`ground.sulfur.crust`).
6. **Master Sightlines (4 Hero Vistas):**
   - *Sightline A (Arrival from Lake Launch):* From the private **Noble Launch Quay** straight up the cascading opaline sinter steps, through the twin-towered turquoise *pishtaq*, to the erupting **Mighty Fountain Geyser Basin** framed against the steaming volcano slopes.
   - *Sightline B (Hammam Vault Release):* Crossing the low dark-cedar **Steam Vestibule (`h = 2.6 m`)** into the soaring **`14.5 m` Grand Octagonal Hammam Dome** pierced by 24 turquoise star-*oculi* over the central heated marble *göbek taşı* navel-stone!
   - *Sightline C (Aristocratic Terrace Panorama):* From the **Elevated Sorbet & Dulcimer Loggia (`+7.4 m`)** looking out over the tiled bathhouse domes, Lake Erehwon's sparkling bay, and incoming merchant launches rounding the cape.
   - *Sightline D (Under-Pool Secret):* Peering through the bronze grate of the **Sulfur Settling Cistern (`-3.6 m`)** straight up through a turquoise glass floor-eye into the glowing Grand Hammam pool above!
7. **Compression & Release Rhythm:** Open sun-drenched Launch Quay & Public Ghat → narrow shadowed **Sandal & Jade-Tally Vestibule (`2.6 m` H)** → soaring **`14.5 m` Grand Octagonal Hammam Dome** → hushed warm **White Lily Healing Cloister** → stepped private **Aristocratic Plunge Suites & Dulcimer Pavilion (`+7.4 m`, panoramic lake release!)** → winding damp volcanic stair down into the **Geothermal Hypocaust & Contraband Sulfur Sluice (`-3.6 m`)**.
8. **Zero-Dead-End Circulation:** Three interconnected loops — (a) Public Ghat ↔ Vestibule ↔ Grand Hammam ↔ White Lily Cloister ↔ Public Tea Court; (b) Noble Quay ↔ Palanquin Ramp ↔ Aristocratic Retreat Suites ↔ Dulcimer Loggia ↔ Private Garden Stair; (c) Service Coal/Sulfur Yard ↔ Boiler Hypocaust ↔ Sub-Sinter Contraband Boat-Cave (exit ladder back to shore rocks!).
9. **Strict Zero-English-in-3D Compliance:** ZERO English text on any 3D sign, pool plaque, or ledger mesh. All bath temperature markers use canonical **Xanadu syllabary / numeric bronze medallions** (`38`, `46`, `62`) and Decree wheel-and-fountain iconography (`patterns/xanadu/`). English lore lives exclusively in `KInteract` UI prompts and inspectable books/scrolls.
10. **Signature Interactive / Mechanical Hooks:**
    - **Live Aristocratic Travel & Residency System:** Named high-status Erehwon & Court parties (e.g., Goldsmiths' Master + retinue, Divan Vizier + scribes, Pleasure-Dome Courtier + dulcimer player, or a veiled Heir's Envoy from Gihon/Phēr!) physically disembark at the **Noble Launch Quay** on scheduled days (`Ṭyūsḍē`, `Firaiḍē`, `Sa'arḍē`), ride/escort a curtained **`xanadu_court_palanquin`** up the stepped ramp, check in at the Jade-Tally Desk, bathe in private suites, hold private hushed parleys over sorbet and *nard* (`xanadu_court_nard_table`), and depart!
    - **Live Geothermal Pressure & Temperature Routing:** Turning the three heavy bronze **Spring-Head Diverter Wheels** in the Hypocaust physically shifts scalding mineral flow between the **Mighty Fountain Geyser** (changing eruption height & steam plume!), the **Public Hammam**, the **White Lily Sulfurous Cure Pool**, and the **Aristocratic Rosewater Plunge**!

---

## 3. Eight-Zone Spatial Sequence & Vertical Architecture (`32` Rooms, `36` Links, `5` Levels)

Local frame centered at `(24.0, 0.0, 42.0)` in Māiti-Phāuntan town coordinates (`X in [-44, +46]`, `Z in [-52, +52]`, `90 × 104 m` terraced waterfront footprint; levels `-3.6 m` / `0.0 m` / `+2.4 m` / `+4.2 m` / `+7.4 m`):

| Zone | ID | Elev (`y`) | Core Rooms (`32` total) | Light Tier & Mood |
|---|---|---|---|---|
| **I** | `ghat_launch_quay` | `0.0 m` | Lake Erehwon Noble Launch Pier, Public Pilgrims' Lustral Ghat, Palanquin Landing Ramp, Harbour Toll Booth | Tier 1: Warm sunlit lake water (`sky=0.96`), hanging mist |
| **II** | `fountain_forecourt` | `+1.2 m` | Mighty Fountain Geyser Court, Opaline Sinter Cascades, Public Samovar Tea Arbor, Sandal & Jade-Tally Vestibule (`h=2.6 m`) | Tier 1→2 compression: Sunlit erupting geyser → dark cedar entry |
| **III** | `grand_hammam` | `+2.4 m` | **`14.5 m` Octagonal Grand Public Hammam**, Hot Dry *Caldarium*, Tepid Marble *Tepidarium*, Cold Lake-Fed Plunge, Barber & Oil-Rub Alcove | Tier 2: Star-*oculi* god-rays (`sky=0.14`) + warm amber lamps + emerald pool uplight |
| **IV** | `white_lily_annex` | `+2.4 m` | White Lily Sulfurous Cure Pool, Apothecary Infusion Dispensary, Quiet Consultation Cloister, Petition Notice Court | Tier 2: Calm cool-white alabaster lamps & pale sage steam (`sky=0.22`) |
| **V** | `retreat_lobby` | `+4.2 m` | Screening Lattice Gatehouse, Jade-Tally Registry Desk, Noble Linen & Perfume Wardrobe, Eunuch/Guard Ante-Room | Tier 2: Rich gilded cedar, warm saffron lanterns, rosewater censers |
| **VI** | `aristocratic_suites` | `+4.2 m` / `+7.4 m` | **Sultan/Vizier Emerald Suite**, **Guildmaster Copper-Tub Suite**, **Veiled Envoy's Lattice Suite**, Private Salsabil Plunge Terraces (`+7.4 m`), Servants' Dumbwaiter Passage | Tier 2→1: Filtered *mashrabiya* sunbeams (`sky=0.35`), lush *suzani* silk, gleaming celadon basins |
| **VII** | `dulcimer_pavilion` | `+7.4 m` | **Panoramic Sorbet & Dulcimer Loggia**, *Nard* & Whispered-Parley Alcoves, Musicians' Dais, Stargazing Roof Gallery (`+10.8 m`) | Tier 1 (shaded): Open lakefront colonnade, glowing `xanadu_court_lamp_tree`s at dusk! |
| **VIII** | `sulfur_hypocaust` | `-3.6 m` | **Geothermal Spring-Head Valve Chamber**, Volcanic Flue & Copper Heat-Exchanger Vault, Sinter Settling Cistern (under-pool glass eye!), **Contraband Sulfur Sluice & Hidden Boat-Cave** | Tier 3: Dark wet basalt (`sky=0.0`), fiery orange flue vents + acidic yellow sulfur glow! |

---

## 4. Step 1 Arithmetic Gates (Verified Before Any Mesh Is Placed)

| Gate | Exact Dimension / Check | Threshold | Pass Guarantee |
|---|---|---|---|
| **Lot & Shoreline Fit** | `X in [-44, +46]`, `Z in [-52, +52]` anchored to `hot-bath:19` (`25.85, 55.69`) | Zero overlap with Ālph bridgehead or high sulfur works (`z>359`) | Clean `hot-bath.f32` bench seating |
| **Waterline & Sub-Grade Clearance** | Lake Erehwon `y = -0.35 m`; Hypocaust & Boat-Cave floor at `y = -3.60 m` carved inside solid basalt hillside (`z > +8 m`, inland of seawall) with dedicated seawall boat-arch at `y = -0.35 m` | Dry hypocaust, flooded boat-cave lip only | Zero phantom lake flooding into boiler |
| **Palanquin & Noble Ramp Width** | Noble Quay → Palanquin Ramp (`w = 3.20 m`, slope `1:10`) → Screening Gate (`w = 2.60 m, h = 3.40 m`) | Fits `xanadu_court_palanquin` + 4 bearers | Zero bearer/archway clipping |
| **Hammam & Suite Door Clearances** | Public arches `2.40 × 3.20 m`; private suite doors `1.50 × 2.50 m`; servant passage `1.40 × 2.35 m` | All `>= 1.40 m W`, `>= 2.35 m H` | `WalkAudit` 100% rooms flooded, `0` leaks |
| **Stair Ergonomics (7 stairs)** | Ghat (`1.2 m`, `8` risers), Hammam (`1.2 m`, `8`), Retreat (`1.8 m`, `12`), Suites→Loggia (`3.2 m`, `20`), Loggia→Roof (`3.4 m`, `22`), Service→Hypocaust (`6.0 m`, `38` w/ 2 landings) | All `<= 16.0 cm` riser, `28–30 cm` tread | Smooth `WalkAudit` & `KMover` traversal |
| **Active Lamp Budget** | `<= 25` active `OmniLight3D` / `SpotLight3D` across all visible zones; star-*oculi* rays driven by unshadowed emissive shafts + 4 key lights | `<= 32` Forward+ cluster cap | Zero Vulkan light culling flicker |
| **Zero Coplanar & Poché Discipline** | Every sinter terrace, vault drum, pool basin, and `-3.6 m` hypocaust backed by solid `td/mp.poche` basalt slabs with `>= 2 cm` trim offsets | `coplanar.py --min=0.50` = `0` | Clean N–S & E–W architectural section cuts |

---

## 5. Interactive Systems: 19 Physical-Verb Gadgets & 3 Cross-Zone Linkages

### Three Cross-Zone Physical Linkages (Player Actions Ripple Across Zones!)
1. **LINK #1 — Geothermal Spring-Head Diverter Manifold (`sulfur_hypocaust` → `fountain_forecourt` + `grand_hammam` + `aristocratic_suites`):** Turning the 3 bronze spring-head wheels (`[E]`) physically re-routes `68 °C` spring pressure: boosting the **Mighty Fountain Geyser** sends a `9 m` steam column erupting in Zone II (audible in all upper courts!), diverting extra mineral flow to the **White Lily Cure Pool** raises its therapeutic steam & delights the monks (angering the Bath-Master!), or routing hot pressure to the **Aristocratic Suites** fills the rosewater plunge tubs with shimmering steam for arriving nobles!
2. **LINK #2 — Noble Launch Arrival Bell & Palanquin Hoist (`ghat_launch_quay` → `retreat_lobby` → `dulcimer_pavilion`):** Ringing the pierhead bronze launch bell (`[E]`) signals the Retreat Steward and Dulcimer Musicians' Dais upstairs: lamps brighten along the Palanquin Ramp, attendants unfurl velvet runners in Zone V, and the musicians strike up a welcoming suite as the visiting aristocratic party ascends via `KMover`!
3. **LINK #3 — Contraband Sulfur Sluice Gate & Smuggler's Lantern (`sulfur_hypocaust` → `ghat_launch_quay`):** Opening the hidden brass sluice damper in the `-3.6 m` Settling Cistern flushes sublimed sulfur flakes down into the sea-cave cask rack AND lights a shuttered green-glass boat signal visible from the outer shore rocks, triggering the late-night contraband buyer's skiff cue!

### All 19 Interactive Gadgets (`[E]` / `[Alt]` / `[Ctrl]` / `[I]`)
1. **Noble Launch Mooring Bell (`ghat_launch_quay`)** — *Cross-Zone Link #2*; summons Retreat attendants & musicians.
2. **Ālph Bridgehead Toll & Corrosion Ledger (`ghat_launch_quay`)** — inspects sulfur-corroded iron bridge cramp samples & missing repair tolls (canon hook #2!).
3. **Pilgrims' Lustral Bathing Steps (`ghat_launch_quay`)** — dip hands/face in warm lake-edge spring water (`+15` heat/cleanliness buff & Flushing Eye pilgrim blessing).
4. **Mighty Fountain Sinter Basin & Pressure Gauge (`fountain_forecourt`)** — reads live geyser cycle timer & triggers a manual pressure-vent burst.
5. **Public Samovar & Spiced-Cider/Tea Tap (`fountain_forecourt`)** — pours hot lake-shore ginger-mint tea (`KInventory` item, `KMoney` `4 qud`).
6. **Bath-Master's Jade-Tally & Guest Register Desk (`retreat_lobby`)** — inspect who is currently staying in the Aristocratic Suites (named Erehwon magnates, Vizier deputies, or incognito Gihon/Phēr court emissaries!) & purchase a **Jade Retreat Pass** (`85 qud` via `KMoney`, granting legal access to Zones V–VII!).
7. **Grand Hammam Heated Marble *Göbek Taşı* (`grand_hammam`)** — sit/recline on the central steaming navel-stone (`+25` vigor/stamina restoration + vaulted steam-dome audio shift).
8. **Copper *Kurna* Mixing Taps (`grand_hammam`)** — mix hot spring & cold lake water into the carved marble basin (`xanadu_court_kurna`).
9. **Perfumed Oil & Pumice Rubbing Bench (`grand_hammam`)** — purchase aromatic cedar-saffron massage oil (`KInventory`, `18 qud`).
10. **White Lily Sulfurous Cure Pool & Petition Scroll (`white_lily_annex`)** — read the White Lily monks' formal petition for a dedicated hospital-temple wing & sample mineral cure salts (`hot-bath/PLAN.md:117`).
11. **White Lily Herbal Infusion Alembic (`white_lily_annex`)** — distills soothing sky-poppy/camomile bath-salts (`KInventory` craft!).
12. **Aristocratic Perfume & Silk Robe Wardrobe (`retreat_lobby`)** — borrow/equip a gold-trimmed silk hammam robe (`xanadu` court lounge layer) while inside the Retreat.
13. **Sultan/Vizier Emerald Plunge *Salsabil* Valve (`aristocratic_suites`)** — releases rosewater-scented hot spring cascade down the carved marble ripple-chute (`xanadu_court_salsabil`).
14. **Veiled Envoy's *Harem* Lattice Eavesdrop Screen (`aristocratic_suites`)** — listen through carved rosewood latticework to hushed court faction whispers between an Erehwon magnate and an emissary from the Sultan's Heir!
15. **Hammered Dulcimer & Musicians' Dais (`dulcimer_pavilion`)** — play or request one of three Xanadui modes (Lake Calm, Pleasure-Dome Reel, Pilgrim Kora Hymn), dynamically shifting the pavilion's live ambient loop!
16. **Inlaid *Nard* Backgammon & Sorbet Table (`dulcimer_pavilion`)** — wager `20 qud` (`KMoney`) on a quick *nard* dice round with a visiting Erehwon guildmaster & share chilled mountain-snow sorbet (`xanadu_court_sorbet_table`).
17. **Geothermal Spring-Head Diverter Manifold (`sulfur_hypocaust`)** — *Cross-Zone Link #1*; 3 physical pressure wheels routing steam across all 4 zones.
18. **Under-Pool Turquoise Glass Floor-Eye (`sulfur_hypocaust`)** — peer straight up from `-3.6 m` into the backlit swimmers of the Grand Hammam above and spot a dropped gold signet ring wedged in the drain grille!
19. **Contraband Sulfur Sluice & Waxed Powder Casks (`sulfur_hypocaust`)** — *Cross-Zone Link #3*; exposes off-the-books sublimed sulfur smuggling (`hot-bath/PLAN.md:119`) and lets the player take a stamped **Sulfur-Smuggler's Tally-Bit** as evidence!

---

## 6. Seven-Day `KMover` Simulation, Traveling Aristocrats & Bath Economy

- **Mandatory Real Character Models & Sim Stack Contract:** Every NPC — local bath-attendants, White Lily monks, fishermen, AND every traveling aristocratic party — MUST render as a full animated **MakeHuman MPFB2 skeletal figure** via `KratorSimCrowd` (`res://krator/sim_crowd.gd`, `KCharFigure`, `godot/data/characters/pieces/`, `KCharNativeKits`, `godot_native_peoples.json`, `external_sim_driven = true`, `carry_props = true` for linen/towel/sorbet/sulfur carriers) — **zero static or box mannequins** — driven strictly by **`KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups)**, `KSimNames`, `KMoney`, `KInventory`, and `[E]`/`[Alt]`/`[Ctrl]`/`[I]`.
- **Population (`68` citizens, 100% verified MPFB2 `KratorSimCrowd` tiers + `KSimNames`):**
  - `18` **Bathhouse & Retreat Staff:** `1` Hereditary Bath-Master (`rich`), `2` Jade-Tally Clerks (`sultan_factor`), `6` Hammam Attendants, Scrubbers & Towel-Bearers (`town`), `4` Private Suite Waiters & Sorbet-Servers (`pleasure` / `town`), `2` Dulcimer & Flute Musicians (`pleasure`), `3` Hypocaust Stokers & Sinter-Plumbers (`craft_smith` / `town`).
  - `10` **Order of the White Lily (`monk_white_lily`):** `1` Prior Petitioner, `4` Healer-Monks tending the Sulfurous Cure Pool, `5` Convalescent Patients (`town` / `peasant`) sent down from Erehwon & Qiblai.
  - `16` **Traveling Aristocratic Guests (Dynamic Multi-Day Visitors Arriving by Launch!):**
    - *Delegation A (Tue–Wed):* **Goldsmiths' Guild Syndic & Retinue** (`1` `guild_goldsmith`, `2` `rich` kin, `2` `askari` bodyguards).
    - *Delegation B (Fri–Sun):* **Pleasure-Dome Courtier Party & Divan Vizier's Deputy** (`1` `vizier`, `2` `pleasure` court ladies/poets, `1` `magnate`, `2` `sultan_court` chamberlains, `2` `askari` escorts).
    - *Delegation C (Thu Night–Sat Dawn, Incognito):* **Veiled Emissary from the Heir's Seat (Gihon/Phēr)** + `2` discreet aides (`magnate` / `rich`), taking the Lattice Suite for back-channel talks!
  - `24` **Local Bathers, Boatmen, Pilgrims & Night Smugglers:** `8` Māiti-Phāuntan townsfolk & fishers (`town`, `lake_boatman`), `6` Flashing Eye pilgrims (`priest`, `town`) bathing before the volcano climb, `6` sulfur-terrace scrapers (`peasant`), `2` Ālph Bridge tollmen (`sultan_factor`), `2` dark-cloaked night sulfur buyers (`merchant` / `peasant`) slipping into the Sea-Cave on `Sa'arḍē` night!
- **Economy (`KMoney` Conserved Accounts):** `maiti_bathhouse_treasury`, `maiti_retreat_till`, `white_lily_cure_fund`, `alph_bridge_toll_chest`, `sulfur_contraband_purse`, `player_purse`. Live flows: public bath tickets (`6 qud`), Jade Retreat suite tariffs (`85–240 qud`), sorbet/oil/tea sales, sulfur-cake production, and off-ledger night sulfur payouts.
- **7-Day Schedule (`Sanḍē`–`Sa'arḍē`):**
  - **Manḍē (1):** **Sulfur Pipe Descaling & Pilgrim Dawn Bath (`06:30–12:00`)** — plumbers clear opaline sinter crust in the Hypocaust while Flashing Eye pilgrims wash at the public ghat before marching east.
  - **Ṭyūsḍē (2):** **Arrival of the Goldsmiths' Guild Launch (`10:00`)** — `round.south-east` launch docks at Noble Quay; bell rings, palanquin ascends to the Copper-Tub Suite; afternoon *nard* matches on the Dulcimer Loggia!
  - **Vensḍē (3):** **The White Lily's Formal Petition (`13:00–16:00`)** — Prior Petitioner & 4 healers confront the Bath-Master in the Fountain Forecourt over extending the Cure Pool's silent hours.
  - **Tarsḍē (4):** **Heir's Incognito Night Launch (`20:30–23:00`)** — unflagged fast skiff lands silently at Noble Quay; Veiled Envoy escorted behind the *harem* latticework of the Lattice Suite!
  - **Firaiḍē (5):** **Pleasure-Dome & Vizier's Weekend Retreat Arrival (`11:00–19:00`)** — grandest aristocratic influx of the week! Silk banners hang on the loggia, musicians play through dusk, sorbet & lamp-trees glow over Lake Erehwon.
  - **Sa'arḍē (6):** **Grand Aristocratic Evening Salon (`18:00–22:00`) + Contraband Sulfur Boat (`22:45`)** — while gilded patrons play *nard* and listen to dulcimers at `+7.4 m`, two off-ledger buyers pole silently into the `-3.6 m` Sea-Cave to load waxed powder-sulfur casks!
  - **Sanḍē (0):** **Departure Launches (`09:30`) & Quiet Steam Afternoon** — noble retinues embark back to Erehwon; locals reclaim the quiet afternoon pools as the Mighty Fountain geyser steams gently in the golden mist.

---

## 7. Asset Reuse, Open-World Integration & Verification Gates

- **Reused Canon Assets:** `kits/xanadu/` (`xa_grand_bath`, `xa_bath`, `xa_ghat`, `xa_quay`, `xa_teahouse`), **100% canon Xanadu bath & court furniture** (`xanadu_court_bath_pool`, `xanadu_common_bath_basin`, `xanadu_court_hammam_slab`, `xanadu_court_kurna`, `xanadu_court_towel_rack`, `xanadu_court_salsabil`, `xanadu_court_fountain_basin`, `xanadu_court_wall_fountain`, `xanadu_bath_copper_tub`, `xanadu_bath_celadon_basin`, `xanadu_court_great_divan`, `xanadu_court_sorbet_table`, `xanadu_court_nard_table`, `xanadu_court_palanquin`, `xanadu_court_dulcimer`, `xanadu_court_harem_lattice`, `xanadu_court_lamp_tree`, `xanadu_court_suzani`), `hyk_ys_gill_mist_aerator_bath_rig` reference steam mechanics, `xanadu_launch` & `xanadu_dugout` hulls, and verified 1K PBR `xanadu` tiers (`sultan_court`, `vizier`, `magnate`, `rich`, `pleasure`, `guild_goldsmith`, `monk_white_lily`, `askari`, `town`, `lake_boatman`).
- **Companion Open-World Integration:** Replaces lot `hot-bath:19` (`xa_bath`) and adjacent `baths` quarter lots cleanly in `godot/data/xanadu-lake/towns.json` & `xs_lake_towns_mount.gd` (preserving `hot-bath.f32` terrain and adding a proposed geothermal vent entry to `vents.json` per `hot-bath/PLAN.md:99`).
- **Verification Gates (`grand-interiors` Steps 1–12):**
  - `audit_plan.py` (`0` faults; shoreline/bench seating, hypocaust dry-clearance, palanquin widths, stair ergonomics, `<= 25/32` lamp budget, zero English in 3D).
  - `maiti_phauntan_plan_test.gd` (`0` faults), `maiti_phauntan_sim_test.gd` (`68/68` real MPFB2 `KratorSimCrowd` outfits/clips verified, 7.5-day `KMover` 0 catchups, 0 `KMoney` residuals, `Ṭyūsḍē`/`Firaiḍē` noble launch arrivals & `Sa'arḍē` contraband boat verified), `maiti_phauntan_walk_test.gd` (`32/32` rooms flooded from `-3.6 m` Hypocaust to `+10.8 m` Roof Gallery, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, all 19 gadgets + 3 cross-zone links PASS), `coplanar.py --min=0.50` (`0` pairs), Forward+ 20-shot suite (including erupting Mighty Fountain geyser, star-*oculi* Grand Hammam god-rays, Friday Noble Salon at dusk, `-3.6 m` Hypocaust under-pool eye, and N–S / E–W section cuts!), and Fresh Blind Critic PASS (`>= 8.0`, `0 P0`).


---

## 8. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), the Māiti-Phāuntan Bathhouse & Aristocratic Retreat **defaults to generic stranger mode (`flags = {}`)**; any traveler may purchase a bath ticket to soak in the public lower sinter-pools and hear dulcimer music on the common terrace, whereas the upper Aristocratic Retreat, Noble Quay launch reception, and the Heir's incognito *Tarsḍē* Lattice Suite require registered flags in `core/quest/role_flags.json` & `core/quest/roles/maiti-phauntan-bathhouse.json`:

| Role / Event Gate (`core/quest/roles/maiti-phauntan-bathhouse.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `maiti.aristocratic_retreat_pass` | `origin.xanadu_noble` OR `quest.maiti_noble_invitation` OR `event.orchard_laureate` | Noble PC origin, bath retreat pass quest, or Orchard laureate fame | Bath-Steward escorts PC into upper Noble Terrace, private mineral suites & salon court gossip | Courteous bathhouse welcome directing guests to the public lower sinter-pools & tea terrace |
| `maiti.heir_incognito_parley` | `quest.gihon_heir_summons` | Gihon Heir's summons quest hook | Veiled Envoy grants private *Tarsḍē* night dialogue behind the *harem* latticework screen | Guarded polite refusal from quay retainers ("Suite reserved for a private household tonight") |

- **QA & Automated Test Gate:** `maiti_bathhouse_sim_test.gd` MUST assert both **negative** (`flags = {}` -> public lower bath dialogue & upper retreat politely gated) and **positive** (`--role-flag=origin.xanadu_noble` or `quest.maiti_noble_invitation` -> noble salon & private suites unlocked).

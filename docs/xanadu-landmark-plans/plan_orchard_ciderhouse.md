# Orchard / Sīdarn-Kabhar Hero Ciderhouse & Poets' Tavern — Architectural & Interactive Master Plan
**"The Cedarn Cover & House of the Two Evidentials" (*Sarāy-e Sīdarn-Kabhar*, `godot/orchard_ciderhouse.tscn`)**

> **Quality Bar:** Fulcrum Sanctum / Black Monastery AAA benchmark (`grand-interiors` Steps 1–12: plan-as-data `0` faults, `WalkAudit` 100% rooms & `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, `coplanar.py --min=0.50` = `0`, 3-tier lighting contrast, 19 interactive physical-verb gadgets + 3 cross-zone linkages, **live interactive Dueling Xanadui Poets** grounded in canonical `-sin`/`-se` evidential grammar, real MakeHuman MPFB2 `KratorSimCrowd` + `KMover` 7-day simulation, and Fresh Blind Critic PASS `>= 8.0` on all axes with `0` P0 blockers).

---

## 1. Canon Grounding, Open-World Anchor & Ciderhouse Economics

- **Site & Canon Identity:** **Sīdarn-Kabhar** (formerly **Ōrcharḍ** / Orchard in `settlements/xanadu-lake/orchard/PLAN.md`; Coleridge: *"cedarn cover"*). Table ID `xl.orchard`, Sim ID `lk.orchard`, Tune ID `xan.lake.orchard`, Site ID `sxanlkorchard01`, Key `orchard`. Province `P1` (`Lēk-Shor`), `29.2 km` west of **Erehwon** (`s57bkv9741`), call 3 of 6 on `round.west` (between `Dānsing-Rāk`/Qorī `10.9 km` and `Sinyuas-Rilz`/Lotus `10.8 km`). Population **`1,600`** (`291` households; `55%` poor / `35%` mid / `10%` rich) — *"Gārdans-Brāit's working cousin"*, **the largest fruit producer on Lake Erehwon (`420 t/yr` fruit!)**, yet currently possessing **ZERO** `xa_teahouse` or tavern lots in `towns.json` — making this Hero Ciderhouse & Poets' Tavern 100% additive!
- **Exact Open-World Coordinates:**
  - **Scale model `5.1` px:** `[827.0, 1503.79]` · **`1:1` sphere `(x, z)`:** `[-266000.0, -72420.0]`
  - **`1:20` drawn `origin_sphere` (`world_map.py`):** **`[-241972.80, -66077.65]`** · **`datum_m`:** **`-520.0 m`** (Lake Erehwon, `shore = "shingle"`, gentler `8.0%` bench slope!).
  - **Lake-town mount (`godot/data/xanadu-lake/towns.json`):** `rot = 1.954769 rad`, `centre = [0.0, -52.0]`, `bearing_deg = 68°` (ENE to open water). Anchors onto the sunlit orchard-and-fermentary waterfront (`orchard:4` at `(96, 5.54, 34.09)` + adjacent apiary & packing terrace, `88 × 92 m` compound shaded by towering aromatic **Xanadui cedars** and laden **pomegranate, Vale apricot & strawberry-tree (`arbutus`) groves**!).
- **Climate & Canon Orchard Cider Botany (`orchard/PLAN.md:110`, `kits/crops/`):**
  - **Climate:** Warm sheltered **`Cfa`** (`tm = +23 °C`, rain `831.4 mm/yr`, **`1.707 atm`**).
  - **Why Cider? (`Fruit That Will Not Keep`, `orchard/PLAN.md:110`):** When fruit barges get delayed at Mingal-Mējar, tons of ripe fruit rot on the quay! Turning surplus **strawberry-tree berries (`arbutus`, cousin of manzanita cider!)**, **Vale apricots (`apricot`)**, **crest pomegranates (`pomegranate`, `pomegranate-boughs` murals!)**, **pitaya**, and **local apiary honey (`4× xa_apiary`)** into crisp dry **Arbutus-Apricot Orchard Cider**, ruby **Pomegranate *Cyser***, and oak-aged **Cedarn Brandy** rescues the harvest and draws poets, boatmen, and Qorī sculptors from across Lake Erehwon!
  - **Canon Apiary Tension (`The Bees`, `orchard/PLAN.md:111`):** Hive colony collapse threatens the `420 t` pollination crop, sparking sharp accusations against **Hani-Dyū / Hāibh's** beekeepers across the lake!

---

## 2. Live Interactive Dueling Xanadui Poets (100% Canon Grammar & Music!)

Grounded strictly in `LORE.md:610-622,708` and `lore/tongues-of-krator.html`:
- **Canon Linguistic Foundation:** Every verb in Xanadui carries an **obligatory evidential suffix**:
  - **`-sin`** (*seen firsthand / witnessed* — bold, swaggering, eye-witness boasts of heralds, heroes & braggarts!)
  - **`-se`** (*reported / hearsay / rumoured* — sly, cutting, satirical jabs, legends & mock-modest put-downs!)
- **The *Charkh-e Gīt* ("Wheel of Verse") Tavern Duel:** Every evening (`19:00–23:00`, with a **Grand Championship Contest on `Firaiḍē` & `Sa'arḍē`!**), two rival poets mount the elevated **Twin Octagonal Debating Daises (`xanadu_common_debate_dais`)** inside the timber-galleried Ciderhouse Hall, backed by a **carved mulberry *rabab* lutenist (`xan_rabab_lute`)** and a **hammered *santur* dulcimer player (`xanadu_court_dulcimer`, `xan_santur_mallets`)** playing a pulsing 8-beat "Wheel" rhythm!
- **Three Interactive Modes for the Player:**
  1. **Spectate Live Autonomous Duels:** Real MPFB2 poets gesture dynamically (`talk_open`, `agree`, `ual_arms_folded`), trade rhymed Coleridgean-inflected 8-beat stanzas in timed UI subtitles + rhythmic dulcimer/rabab musical flourishes, while the crowded `KratorSimCrowd` audience cheers, bangs cider tankards, or groans!
  2. **Wager `qud` & Judge the Round (`KMoney`):** Place `10–50 qud` bets at the **Tavern Keeper's Chalk-Slate** OR cast the deciding rose-petal token into the **Gilded Bronze Applause Scales**!
  3. **Step Onto the Challengers' Dais & Duel Personally (`[E]`!):** Take the open challenger's dais against one of **4 named recurring rival poets** (the bragging *Qorī Stone-Tongue*, the sly *Pleasure-Dome Ex-Courtier*, the melancholy *Azure-Dream Drop-Out*, or the sharp-tongued *Orchard Apiary Daughter*)! In a 3-round interactive verse-duel, choose your stanza's **Evidential Stance (`-sin` Bold Witness vs `-se` Cutting Hearsay)** and **Imagery Counter** (Pleasure Dome, Caves of Ice, Sinuous Rills, Dancing Rocks, Broken Wheel) to match the crowd's mood, sway the weighted Applause Scales, and win the **Laurel & Pomegranate Silver Cup** (`+120 qud` + permanent free cider pours!)!

---

## 3. Ten-Point `grand-interiors` Architectural Worksheet

1. **Tectonic Law:** **Soaring Cedar-Timber Post-and-Beam Cider Barn × Galleried Persian-Xanadui *Chaykhana* Theatre!** Built beneath a giant protective canopy of living cedar trees ("*cedarn cover*") and painted with vibrant **`pomegranate-boughs` stucco murals**, the Hero Tavern wraps a **double-height octagonal timber theater-hall (`h = 10.6 m`)** with two tiers of overhanging carved-cedar spectators' galleries (`+4.0 m` mezzanine!) looking straight down onto the **Twin Poets' Daises**, flanked by an open-truss **Cider-Pressing Barn** on the east and a vaulted cool **Barrel-Aging Cellar (`y = -3.2 m`)** carved directly beneath the tavern hearth!
2. **Scale & Convivial Order:**
   - **Shaded Pomegranate & Cedar Beer-Garden (`y = 0.0 m`):** Sun-dappled shingle courtyard under spreading cedar boughs, stone lantern-lit tables, apiary skep garden (`xa_apiary`), and orchard fruit-receiving gate.
   - **Great Ciderhouse Theater-Hall (`y = +0.4 m`, `h = 10.6 m`):** Ringing oak-and-cedar tavern hall centered on the **Twin Octagonal Poets' Daises** + **Musicians' Alcove**, ringed by tiered *masnad* floor-cushions, heavy cider-trestle benches, a roaring pomegranate-wood hearth, and the **Seven-Tap Copper Cider Bar (`xanadu_serai_keeper_counter`)**!
   - **Mezzanine Gallery & Poets' Green-Room (`y = +4.0 m`):** Continuous wrap-around wooden balcony where loud boatmen, Qorī sculptors, and visiting Erehwon nobles lean over carved railings tossing silver *quds* and pomegranate blossoms onto the stage below!
3. **Three-Tier Lighting Script:**
   - **Tier 1 (Cedar-Shaded Orchard Garden & Press Yard):** Warm golden-green dappled sunlight (`2.4×`) filtering through cedar needles & ruby pomegranate blossoms onto rustic trestle benches and stacked fruit crates (`orchard_citrus_fruit_crate.glb`).
   - **Tier 2 (Great Ciderhouse Theater-Hall & Gallery):** Intoxicating **golden-honey hearth & brass-chandelier warmth** (`sky = 0.12`, `xanadu_court_great_chandelier` suspended right over the Twin Poets' Daises casting dramatic theatrical spotlight pools onto both dueling poets while the mezzanine gallery glows in amber lantern-light!).
   - **Tier 3 (Vaulted Cider-Aging Cellar & Copper Brandy Still, `y = -3.2 m`):** Cool, mossy dark-stone barrel vault (`sky = 0.0`) lit by low tallow sconces glinting off stacked oak-and-cedar cider puncheons, bubbling airlock crocks, and a gleaming copper **Apricot-Brandy Alembic Still**!
4. **Acoustic Envelope:** Vibrant layered tavern soundscape — low friendly murmur & clinking stoneware cider-mugs, crisp rhythmic **hammered *santur* dulcimer & *rabab* lute** riffs cueing each verse-duel round, cheering/laughter swells from the mezzanine crowd, heavy wet creak of the wooden **Fruit-Mash Screw Press** in the east barn, gentle bee-hum out by the apiary wall, and slow *bloop-bloop* of fermenting cider airlocks in the cellar below!
5. **Material Palette:** Warm aromatic red-brown **Xanadui cedar** posts & gallery balustrades, cream limewash painted with vivid **`pomegranate-boughs` murals**, dark iron-hooped coopered cider casks, burnished hammered copper cider taps & brandy alembic, ruby-and-saffron *masnad* carpets & floor cushions, glowing honey-wax lanterns, stacked terracotta apiary skeps, and cool mossy limestone flagstones in the aging cellar.
6. **Master Sightlines (4 Hero Vistas):**
   - *Sightline A (Cedar-Canopy Approach):* Walking up from the shingle quay beneath arching cedar limbs and painted pomegranate-bough walls toward the glowing lantern-hung **Double-Gabled Ciderhouse Porch**!
   - *Sightline B (The Dueling Poets' Theater-Hall Hero):* Stepping inside at dusk — dead center under the blazing **`xanadu_court_great_chandelier`**, two expressive MPFB2 poets stand face-to-face on the **Twin Octagonal Daises** backed by dulcimer & rabab players, surrounded by a two-story timber ring of seated & balcony-leaning spectators!
   - *Sightline C (Mezzanine Balcony Overlook, `+4.0 m`):* Leaning over the upper carved cedar balustrade looking diagonally down across both dueling poets, the weighted **Bronze Applause Scales**, the roaring hearth, and the gleaming 7-tap copper bar!
   - *Sightline D (Cider-Press Barn & Cellar Trapdoor):* Looking from the bustling wooden **Cider Screw-Press** (dripping amber apricot-arbutus must into oak tuns) straight down the cellar stair into endless lantern-lit rows of aging cider barrels!
7. **Compression & Release Rhythm:** Bright Shingle Quay & Cedar Orchard Garden → warm bustling **Cider-Tap Vestibule (`h = 2.8 m`)** → explosive **`10.6 m` Two-Story Galleried Poets' Theater-Hall** → rhythmic twin timber stairs up to the intimate **Mezzanine Gallery & Poets' Chalk-Verse Alcove (`+4.0 m`)** → aromatic open-truss **Cider-Press & Apiary Barn** → cool arched stair down into the hushed **Vaulted Aging Cellar (`-3.2 m`)**.
8. **Zero-Dead-End Circulation:** Unbroken `360°` upper Mezzanine Gallery with twin opposite staircases down to the Hall floor; open double doors linking Hall ↔ Cedar Garden ↔ Cider-Press Barn ↔ Apiary Court; dual-stair cellar loop (Bar tap-stair + Press-Barn barrel-chute stair!).
9. **Strict Zero-English-in-3D Compliance:** ZERO English prose in 3D; tavern sign hangs a carved **Wooden Pomegranate & Twin-Dulcimer Emblem**; vintage casks carry pure Xanadu numeric harvest-year brands (`798`, `801`, `804`); dueling scoreboards use weighted bronze balance pans (`-sin` vs `-se` carved symbols!).
10. **Signature Interactive / Mechanical Hooks:**
    - **Full Interactive 3-Round `-sin` / `-se` Xanadui Poetry Duel + Live Crowd Scoring (`theater_hall`)!**
    - **Live Orchard Cider & Cyser Tapping Economy (`KItems.register()`):** 5 bespoke tavern drinks & snacks (`Sip_ArbutusDryCider`, `Sip_ApricotHoneyCyser`, `Sip_RubyPomegranateDraft`, `Sip_CedarnAgedBrandy`, `Bite_SpicedOrchardMeatPie`) poured straight from physical copper taps (`4–22 qud`) or pressed fresh in the Cider Barn!

---

## 4. Eight-Zone Spatial Sequence (`28` Rooms, `34` Links, `4` Levels)

Mounted on Orchard's shaded waterfront bench (`X in [-44, +44]`, `Z in [-44, +48]`, `88 × 92 m`; levels `-3.2 m` / `0.0 m` / `+0.4 m` / `+4.0 m`):

| Zone | ID | Elev (`y`) | Core Rooms (`28` total) | Light Tier & Mood |
|---|---|---|---|---|
| **I** | `cedar_beer_garden` | `0.0 m` | Shingle-Bay Orchard Approach, Giant Cedar-Canopy Courtyard, Outdoor Lantern Trestle Tables, Pomegranate-Bough Entry Porch | Tier 1: Warm dappled green-gold orchard sunlight (`sky=0.96`), glowing lanterns at dusk! |
| **II** | `theater_hall_floor` | `+0.4 m` | **`10.6 m` Great Ciderhouse Theater-Hall**, **Twin Octagonal Poets' Daises (`2× xanadu_common_debate_dais`)**, **Bronze Applause Scales**, Musicians' Dais (*Santur* + *Rabab*), Pomegranate-Wood Hearth | Tier 2: Dramatic theatrical chandelier pools (`sky=0.12`), warm roaring firelight! |
| **III** | `copper_tap_bar` | `+0.4 m` | **Seven-Tap Copper Cider & Cyser Bar (`xanadu_serai_keeper_counter`)**, Tavern Keeper's Wager Slate, Hot Orchard-Pie Kitchen Alcove, Mug-Rinsing Scullery | Tier 2: Gleaming burnished copper & warm tallow lantern glow |
| **IV** | `mezzanine_gallery` | `+4.0 m` | **360° Carved-Cedar Upper Spectators' Balcony**, *Nard* & Cider-Stakes Corner (`xanadu_court_nard_table`), **Poets' Green-Room & Chalk-Verse Library**, Patron's Laurel-Cup Niche | Tier 2: Cozy warm timber rafters overlooking the entire glowing stage below! |
| **V** | `cider_press_barn` | `+0.4 m` | **Open-Truss Fruit-Crushing & Cider Screw-Press Hall** (inspired by `krg_melinbru_melon_mash_press_vat_rig`), Apricot & Arbutus Wash Troughs, Pomegranate Sorting Tables, Fermenting Open Vats | Tier 1→2: Breezy slatted timber shade (`sky=0.35`), sweet smell of crushed fruit |
| **VI** | `apiary_hive_court` | `+0.4 m` | **Orchard Apiary Terrace (`xanadu_common_hive_wall`, `qiblai_common_apiary_skep_bench`)**, Pollination Hive-Inspection Bench (`The Bees` quest!), Honey-Extraction Shed | Tier 1: Bright warm blossom sun, quiet hum of bees (half hives ominously silent!) |
| **VII** | `poets_lodging_wing` | `+0.4 m` / `+4.0 m` | Traveling Bards' Quiet Courtyard, Four Named Rival Poets' Guest Chambers (clues to each poet's stylistic weakness!), Visiting Qorī Sculptors' Sketching Table | Tier 2: Intimate warm cedar rooms with ink-stained poetry drafts |
| **VIII** | `cider_aging_cellar` | `-3.2 m` | **Vaulted Limestone Barrel-Aging Cellar**, Vintage `798`/`801`/`804` Cider Puncheons, **Copper Cedarn-Brandy Alembic Still**, Chilled Gravity Tap-Manifold Feeding the Bar Upstairs! | Tier 3: Cool dark stone arches (`sky=0.0`), flickering low sconces & copper still glow! |

---

## 5. Step 1 Arithmetic Gates

| Gate | Exact Dimension / Check | Threshold | Pass Guarantee |
|---|---|---|---|
| **Orchard Waterfront Fit** | `X in [-44, +44]`, `Z in [-44, +48]` anchored cleanly at `orchard:4` (`96, 5.54, 34.09`) on `8.0%` bench | Zero overlap with existing `xa_warehouse`, `xa_temple`, or orchard plots | 100% additive hero tavern! |
| **Theater Sightline Cone** | Twin Poets' Daises (`y = +0.95 m`) visible unobstructed from **100% of floor seats AND 100% of `+4.0 m` Mezzanine Gallery railing** | Zero structural column blocking center stage | Theatrical AAA framing from every camera! |
| **Cellar Dry Freeboard** | `-3.2 m` Aging Cellar sits under the `+4.2 m` inland half of the tavern (`+1.0 m` above `-520 m` lake) | `>= 1.0 m` dry freeboard | Crisp cool dry barrel vault |
| **Stair Ergonomics (5 stairs)** | Twin Hall→Mezzanine stairs (`3.6 m`, `23` risers @ `15.6 cm`), Bar→Cellar (`3.6 m`, `23` risers w/ landing), Press→Cellar (`3.6 m`, `23`) | All `<= 16.0 cm` riser | Smooth `WalkAudit` & `KMover` routing |
| **Active Lamp Budget** | `<= 26` active lights (`3` dramatic stage chandelier spots + `6` mezzanine lanterns + `5` bar/hearth glows + `6` cellar/still lights + `6` cedar garden lanterns) | `<= 32` Forward+ cluster cap | Warm golden theatrical dusk ambiance! |
| **Zero Coplanar & Poché** | Solid hillside earth poché under `-3.2 m` barrel vault; `>= 2 cm` timber gallery offsets | `coplanar.py --min=0.50` = `0` | Clean cross-section slicing Theater → Mezzanine → Cellar! |

---

## 6. Interactive Systems: 19 Physical-Verb Gadgets & 3 Cross-Zone Linkages

### Three Cross-Zone Physical Linkages
1. **LINK #1 — Cellar Vintage Gravity Tap-Manifold (`cider_aging_cellar` → `copper_tap_bar` → `theater_hall_floor`):** Opening the brass valve on the rare **Vintage `798` Honeyed Arbutus Cyser** cask down at `-3.2 m` feeds fresh foaming amber cider straight up the copper riser into Tap #7 at the Bar — pouring a round for the Theater Hall raises **Crowd Enthusiasm (`+25%`)**, makes the poets launch into bolder `-sin` stanzas, and shifts the mezzanine audience into lively cheering animations!
2. **LINK #2 — Fruit-Mash Screw Press & Apiary Honey Chute (`cider_press_barn` + `apiary_hive_court` → `cider_aging_cellar`):** Cranking the heavy wooden **Cider Screw Press** (`[E]`) with crushed apricots/arbutus & a comb of local honey pipes fresh sweet must straight down into the Cellar's **Fermenting Vat #1** (visually raising vat level, triggering airlock bubbling, and earning `30 qud` harvest wage!).
3. **LINK #3 — Great Chandelier Winch & Duel Challenge Gong (`mezzanine_gallery` → `theater_hall_floor`):** Lowering/brightening the **`xanadu_court_great_chandelier`** winch & striking the bronze **Wheel-of-Verse Gong** triggers an immediate **Live Poetry Duel Round** — pulling nearby MPFB2 poets and musicians via `KMover` straight onto the Twin Daises and flooding the Mezzanine Balcony with cheering spectators!

### All 19 Interactive Gadgets (`[E]` / `[Alt]` / `[Ctrl]` / `[I]`)
1. **Challenger's Octagonal Poetry Dais (`theater_hall_floor`, `xanadu_common_debate_dais`)** — step up and enter the **3-Round Interactive `-sin` / `-se` Xanadui Poetry Duel** against any of 4 named rival poets!
2. **Bronze Applause Balance Scales (`theater_hall_floor`)** — drop a pomegranate blossom or coin to cast your judge's vote in live autonomous NPC poetry duels!
3. **Wheel-of-Verse Challenge Gong & Chandelier Winch (`mezzanine_gallery`)** — *Cross-Zone Link #3*; spotlights the stage and summons poets & crowd!
4. **Seven-Tap Copper Cider & Cyser Bar (`copper_tap_bar`)** — *Cross-Zone Link #1*; order all **5 bespoke Orchard drinks & pies** (`KMoney` + `KInventory`) or buy a round for the house (`25 qud`)!
5. **Tavern Keeper's Duel Wager Slate (`copper_tap_bar`)** — bet `10–50 qud` on the defending champion vs challenger (`KMoney` payout on verdict!).
6. **Hammered *Santur* Dulcimer & *Rabab* Musicians' Dais (`theater_hall_floor`)** — request one of 3 accompaniment tempos (*Slow Lake Elegy*, *Brisk Eight-Wheel Reel*, *Satirical `-se` Jig*) — dynamically shifting live duel pacing & musical loop!
7. **Laurel & Pomegranate Silver Trophy Cup (`mezzanine_gallery`)** — displays the names of past Orchard verse-champions (adds the player's name upon winning the `Sa'arḍē` Grand Contest!).
8. **Poets' Green-Room Chalk-Verse & Evidential Primer (`mezzanine_gallery`)** — study the rules of `-sin` (witnessed boast) vs `-se` (reported gibe) and learn each rival poet's favorite Coleridgean trope!
9. **Rival Poets' Ink-Stained Notes (`poets_lodging_wing`)** — uncover subtle stylistic tells (e.g., *Qorī Stone-Tongue* overuses `-sin` boasts and crumbles under a sharp `-se` counter!).
10. **Inlaid *Nard* & Cider-Stakes Table (`mezzanine_gallery`)** — play a lively `15 qud` *nard* match with a visiting Qorī sculptor between poetry rounds!
11. **Heavy Wooden Cider Screw-Press (`cider_press_barn`)** — *Cross-Zone Link #2*; crushes apricots, arbutus berries & pomegranates into amber must!
12. **Pomegranate & Arbutus Wash Trough (`cider_press_barn`)** — pick fresh orchard fruit (`KInventory`: `arbutus`, `apricot`, `pomegranate`) and inspect delayed spoiled-barge crates (`Fruit That Will Not Keep`!).
13. **Failing Apiary Skep Wall & Inspection Frame (`apiary_hive_court`, `xanadu_common_hive_wall`)** — examine empty silent hives (`The Bees` quest hook!) and discover parasitic mite powder pointing toward a Hāibh bee-trader's sabotaged swarm-box!
14. **Honeycomb Press & Beeswax Skimmer (`apiary_hive_court`)** — harvest raw blossom honey for **Apricot-Honey Cyser**!
15. **Cellar Vintage `798` Gravity Tap-Manifold (`cider_aging_cellar`)** — *Cross-Zone Link #1*; switches Bar Tap #7 to rare reserve cyser!
16. **Copper Cedarn-Brandy Alembic Still (`cider_aging_cellar`)** — inspect the gleaming slow-drip still distilling smoky cedar-aged orchard brandy (`Sip_CedarnAgedBrandy`, `22 qud`).
17. **Fermenting Must Airlock Vat (`cider_aging_cellar`)** — check live sugar-to-cider fermentation progress fed by the Press Barn above!
18. **Pomegranate-Wood Roaring Hearth & Roasting Spits (`theater_hall_floor`)** — grab a hot spiced orchard-fruit hand-pie (`Bite_SpicedOrchardMeatPie`, `8 qud`).
19. **Cedar Garden Lantern & Barge-Delay Notice Board (`cedar_beer_garden`)** — read Mingal-Mējar harbour delay notices explaining why half of Sīdarn-Kabhar's `420 t` harvest now flows through the Ciderhouse press!

---

## 7. Seven-Day `KMover` Simulation, Dueling Poets Cast & Tavern Economy

- **Mandatory Real Character Models & Sim Stack Contract:** Every NPC — the 4 named dueling poets, musicians, cider-pressers, beekeepers, tavern staff, visiting Qorī sculptors, and cheering mezzanine patrons — MUST render as a full animated **MakeHuman MPFB2 skeletal figure** via `KratorSimCrowd` (`res://krator/sim_crowd.gd`, `KCharFigure`, `godot/data/characters/pieces/`, `KCharNativeKits`, `godot_native_peoples.json`, `external_sim_driven = true`, `carry_props = true` for fruit crates, cider mugs, dulcimers, rababs & honey jars!) — **zero static or box mannequins** — driven strictly by **`KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups)**, `KSimNames`, `KMoney`, `KInventory`, and `[E]`/`[Alt]`/`[Ctrl]`/`[I]`.
- **Population (`66` citizens, 100% verified MPFB2 `KratorSimCrowd` tiers + `KSimNames`):**
  - `6` **Dueling Xanadui Poets & Musicians:**
    1. ***Qorī Stone-Tongue*** (`craft_mason` / `town` — loud `-sin` braggart sculptor-poet visiting from Dānsing-Rāk!)
    2. ***Lady of the Broken Fan*** (`pleasure` — razor-sharp `-se` satirical ex-Pleasure-Dome courtier!)
    3. ***The Sleepless Dreamer*** (`monk_azure` lay-apostate — haunting lunar/lotus lyrical bard!)
    4. ***Sīdarn's Daughter*** (`town` — sharp-witted local orchardist & reigning Silver Cup champion!)
    5. `2` **House Musicians** (`pleasure` / `qib_damsel_cantor`: *Santur* Dulcimer Player & *Rabab* Lutenist!).
  - `16` **Ciderhouse, Press Barn & Apiary Crew:** `1` Boisterous Ciderhouse Keeper (`serai_keeper`), `4` Bar-Servers & Pie-Bakers (`town`), `6` Cider-Pressers & Cellar Coopers (`craft_cacao_tea_hand` / `peasant`), `5` Orchard Beekeepers (`peasant`, worried over silent hives!).
  - `44` **Orchardists, Boatmen & Nightly Tavern Crowd:** `16` Sīdarn-Kabhar fruit growers (`peasant`), `10` `round.west` fruit-barge & lake boatmen (`lake_boatman`), `8` visiting Qorī sculptors & Sinyuas-Rilz mat-weavers (`town`, `merchant`), `6` wealthy Gārdans-Brāit & Erehwon poetry aficionados (`rich`, `magnate`) occupying the Mezzanine Gallery, `2` Hāibh visiting beekeepers (`merchant`, under suspicion!), `2` curious Temple Grammarians (`priest`, quietly rating meter and evidential purity!).
- **Economy (`KMoney` Conserved Accounts):** `orchard_ciderhouse_till`, `orchard_press_coop`, `orchard_poets_prize_cup`, `orchard_wager_pot`, `player_purse`. Live flows: `surplus_fruit (apricot/arbutus/pomegranate) + apiary_honey → orchard_cider + cyser + brandy`, nightly tap sales, and poetry duel wagers!
- **7-Day Schedule (`Sanḍē`–`Sa'arḍē`):**
  - **Manḍē (1):** **Heavy Fruit Pressing & Must-Vat Filling (`07:30–15:00`)** — Press Barn runs full swing crushing bruised harvest fruit; quiet acoustic rehearsal duel at `20:00`.
  - **Ṭyūsḍē (2):** **Apiary Inspection & Hāibh Beekeeper Dispute (`09:30–13:30`)** — local beekeepers confront visiting Hāibh hive-traders in Zone VI; evening **Satirical `-se` Duel Night (`19:30–22:30`)**!
  - **Vensḍē (3):** **Mingal-Mējar Fruit-Barge Loading (`08:00–13:00`)** + **Qorī Sculptors' Boat-In Night (`19:00–23:00`)** — sculptors sail `10.9 km` west to cheer *Qorī Stone-Tongue* in a raucous `-sin` Boast Duel!
  - **Tarsḍē (4):** **Cellar Racking & Brandy Distilling Day (`09:00–16:00`)** — coopers tap fresh oak puncheons; evening **Open-Mic Challengers' Night (`19:30–22:30`)** welcoming the player onto the dais!
  - **Firaiḍē (5 — SEMI-FINALS NIGHT!):** **Erehwon & Gārdans-Brāit Patron Launch Arrival (`16:00`)** — wealthy poetry patrons pack the `+4.0 m` Mezzanine Gallery as all 4 poets clash in spirited semi-final rounds (`19:00–23:00`)!
  - **Sa'arḍē (6 — THE GRAND WHEEL-OF-VERSE CHAMPIONSHIP!):** **Peak Lantern-Lit Festival Night (`18:30–23:30`)** — Great Chandelier blazes over packed two-story galleries, Tap #7 pours Vintage `798` Cyser, dulcimer & rabab soar, and the champion claims the **Silver Laurel & Pomegranate Cup**!
  - **Sanḍē (0):** **Lazy Cedar-Garden Cider & Warm Pie Morning (`09:00–14:00`)** — victorious & vanquished poets share quiet spiced pies and tea together in dappled orchard sunlight!

---

## 8. Asset Reuse, Open-World Integration & Verification Gates

- **Reused Canon Assets:** Screw-press design echoing `krg_melinbru_melon_mash_press_vat_rig.glb`, canon poets'/tavern furniture (`xanadu_common_debate_dais`, `xanadu_court_musicians_dais`, `xanadu_court_dulcimer`, `xanadu_court_instrument_rack`, `xanadu_court_great_chandelier`, `xanadu_court_lamp_tree`, `xanadu_court_masnad`, `xanadu_court_floor_cushions`, `xanadu_court_nard_table`, `xanadu_serai_keeper_counter`, `xanadu_common_hive_wall`, `qiblai_common_apiary_skep_bench`), hand music props (`xan_rabab_lute`, `xan_santur_mallets`, `qiblai_damsel_hand_dulcimer`, `ord_song_fragment_scroll`), trade cargo (`orchard_citrus_fruit_crate.glb`, `honey_jar_crate.glb`, `spiced_arrack_keg.glb`, `xanadu_trade_barrel.glb`, `xanadu_trade_vat.glb`), **5 new `KItems.register()` Orchard ciders/brandy/pies**, `pomegranate-boughs` murals, cedar/apricot/arbutus/pomegranate flora (`biomes/xanadu`), and verified 1K PBR tiers (`pleasure`, `qib_damsel_cantor`, `serai_keeper`, `monk_azure`, `craft_mason`, `priest`, `rich`, `magnate`, `lake_boatman`, `town`, `peasant`).
- **Companion Open-World Integration:** Mounts additively at `orchard:4` (`(96, 5.54, 34.09)`) in `godot/data/xanadu-lake/towns.json` & `xs_lake_towns_mount.gd`, giving Sīdarn-Kabhar its first genuine hero tavern, cider-press, and nightly cultural gathering point!
- **Verification Gates (`grand-interiors` Steps 1–12):**
  - `audit_plan.py` (`0` faults; shore bench fit, `+1.0 m` dry cellar freeboard, 100% mezzanine-to-dais sightline check, stair ergonomics, `<= 26/32` lamp budget, zero English in 3D).
  - `orchard_ciderhouse_plan_test.gd` (`0` faults), `orchard_ciderhouse_sim_test.gd` (`66/66` real MPFB2 `KratorSimCrowd` outfits/clips verified, 7.5-day `KMover` 0 catchups, 0 `KMoney` residuals, live 3-round `-sin`/`-se` Poetry Duel state machine & wager payout verified!), `orchard_ciderhouse_walk_test.gd` (`28/28` rooms flooded from `-3.2 m` Cellar to `+4.0 m` Mezzanine Gallery, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, all 19 gadgets + 3 cross-zone links PASS), `coplanar.py --min=0.50` (`0` pairs), Forward+ 20-shot suite (including dappled Cedar Beer-Garden, `Sa'arḍē` Championship Poetry Duel under the Great Chandelier, Mezzanine Overlook, Press Barn, Aging Cellar & Still, and N–S / E–W section cuts!), and Fresh Blind Critic PASS (`>= 8.0`, `0 P0`).


---

## 9. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), the Orchard Ciderhouse & Hero Tavern **defaults to generic stranger mode (`flags = {}`)**; any traveler may buy cider, drop a blossom on the public applause scales, and watch or enter open tavern poetry rounds, whereas *The Bees* sabotage interrogation and the private Poets' Cellar laureate rites require registered flags in `core/quest/role_flags.json` & `core/quest/roles/orchard-ciderhouse.json`:

| Role / Event Gate (`core/quest/roles/orchard-ciderhouse.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `orchard.bees_sabotage_inquiry` | `quest.orchard_bees_investigator` | Accepting *The Bees* quest hook at Orchard / Apiary Terrace | Beekeeper & Hāibh trader unlock investigative confrontation dialogue over parasitic mite powder | Generic orchard gossip about a quiet blossom harvest & honey prices |
| `orchard.laureate_cellar_toast` | `event.orchard_laureate` OR `origin.xanadu_noble` | Winning a live 3-round `-sin`/`-se` poetry duel in-world or Noble origin | Rival poets address PC by laureate epithet, open the private vintage cyser cellar & challenge PC to master-tier verses | Standard jovial tavern banter welcoming a passing traveler to watch the dais |

- **QA & Automated Test Gate:** `orchard_ciderhouse_sim_test.gd` MUST assert both **negative** (`flags = {}` -> generic tavern guest dialogue) and **positive** (winning a duel grants `event.orchard_laureate` -> unlocks cellar toast & laureate recognition across Orchard & Māiti-Phāuntan).

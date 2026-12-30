# Qoqo / Milk-Pāradāis Grand Confectionery & Cacao Patisserie — Architectural & Interactive Master Plan
**"The House of Honeyed Milk & Dark Beans" (*Khāna-ye Milk-Pāradāis*, `godot/qoqo_confectionery.tscn`)**

> **Quality Bar:** Fulcrum Sanctum / Black Monastery AAA benchmark (`grand-interiors` Steps 1–12: plan-as-data `0` faults, `WalkAudit` 100% rooms & `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, `coplanar.py --min=0.50` = `0`, 3-tier lighting contrast, 19 interactive physical-verb gadgets + 3 cross-zone linkages, real MakeHuman MPFB2 `KratorSimCrowd` + `KMover` 7-day simulation, and Fresh Blind Critic PASS `>= 8.0` on all axes with `0` P0 blockers).

---

## 1. Canon Grounding, Open-World Anchor & Confectionery Economics

- **Site & Canon Identity:** **Milk-Pāradāis** (formerly **Qōqō** / Cocoa in `settlements/xanadu-lake/cocoa/PLAN.md`; Coleridge: *"milk of Paradise"*). Table ID `xl.cocoa`, Sim ID `lk.cocoa`, Tune ID `xan.lake.cocoa`, Site ID `sxanlkcocoa01`, Key `cocoa`. Province `P7` (`Nōrth-Shor`), hub **Phēr** (`spher0north1`, `26.2 km` east), call 1 of 4 on `round.north-west` (`Phēr → Milk-Pāradāis → Wēning-Mūn → Phlōting-Hēr → Hani-Dyū`) & twice-weekly `loop.pher.fair-west` (`fairDays: [3, 6]`). Population **`1,800`** (`327` households; `50%` poor / `38%` mid / `12%` rich; `25%` Andean `87b` houses).
- **Exact Open-World Coordinates:**
  - **Scale model `5.1` px:** `[829.9, 1488.26]` · **`1:1` sphere `(x, z)`:** `[-260200.0, -103480.0]`
  - **`1:20` drawn `origin_sphere` (`world_map.py`):** **`[-241190.86, -70427.23]`** · **`datum_m`:** **`-520.0 m`** (Lake Erehwon, `shore = "sand"`)
  - **Lake-town mount (`godot/data/xanadu-lake/towns.json`):** `rot = 0.628319 rad`, `centre = [0.0, -278.2]`, `bearing_deg = 144°` (SE to open water). Anchored directly onto the west-shore fermentary & market axis (`cocoa:5..8` at `x = -78..-154.5, z = 27.5..44.1`, expanding into an `88 × 94 m` waterfront confectionery guild-compound facing the sandy bay and linked uphill toward the **Saffron Order History Monks' Chapel** at `cocoa:18`!).
- **Climate, Pressure & Canon Confectionery Botany:**
  - **Climate:** `Cfa` humid subtropical (`tm = +23 °C`, rain `1,694.1 mm/yr`, **`1.707 atm`** thick warm air ideal for cacao fermentation and yeast-leavened dough!).
  - **Canon Crops & Sweeteners (ZERO Non-Canon Sugar Cane!):** Per `PROPOSAL-XANADU.md:112`, sugar-cane is native to the Ring Isles, NOT Xanadu! Therefore Milk-Pāradāis's renowned luxury confectionery canonically marries **`50 t/yr` fermented local `cacao`** (`lk.cocoa.cacao`) with **Hani-Dyū honey (`24 t/yr` + `12 t/yr` P7 extra, same `round.north-west` launch!)**, **buffalo milk & clotted cream**, **Vale saffron** (`Insens-Bēring`), **Vale apricots (`apricot`)**, **strawberry-tree berries (`arbutus`)**, **roast Xanadui wingnuts (`wingnut`)**, **emmer & vale-rice pastry flour**, **whorl-olive butter**, and **Caves-of-Ice mountain snow**!
- **Canon Tensions & Value-Add Story (`cocoa/PLAN.md:109-110`, `PLEASURE-DOME.md:54`):**
  1. **Defying Phēr's Price Cut (`cocoa/PLAN.md:109`):** Phēr's Heir-backed cacao house slashed its buying price for Qōqō's `50 t` raw beans (`T.chain.cacaoPress: 1.25 kg → 1 kg cacaocake`). In quiet defiance, Qōqō's master fermenters banded with visiting bakers and spicers to open this **Grand Confectionery & Patisserie** — roasting, conching, spicing, and baking high-margin luxury sweets (`12–65 qud` each vs `3 qud/kg` raw beans!) sold directly to the **Pleasure Dome's confectionery stores** (`PLEASURE-DOME.md:54`) and **Dalab's Great Caravan** (`gate.dalab`)!
  2. **The History Monks' Saffron Chapel (`cocoa:18`):** Down the terraced stair from the Saffron Order chapel, a visiting History Monk regularly trades rare written parchment spice-recipes and watches Phēr's tax-inspectors with quiet amusement.

---

## 2. Ten-Point `grand-interiors` Architectural Worksheet

1. **Tectonic Law:** **Warm Terracotta-Brick Patisserie Vaults × Xanadui Painted Timber *Chalet* Eaves × Cool Sub-Ground Ice-Cellar!** Sun-warmed cacao drying decks and open terracotta arches greet the sandy bay; inside, thick vaulted red-clay masonry holds two roaring **beehive brick patisserie ovens** and six burnished **copper conching & honey-glazing kettles**, topped by airy cedar louver chimneys venting toasted-cacao fragrance, while beneath the shop floor sits a triple-insulated **Caves-of-Ice Sorbet & Truffle Cold-Cellar (`y = -3.4 m`)** packed in mountain sawdust and straw!
2. **Scale & Commercial-Craft Order:**
   - **Waterfront Fermentary & Roasting Yard (`y = 0.0 m`):** Open cedar-slatted sun-drying decks (`cacao-drying` murals!), fermenting sweat-boxes, and the animated **`xg_cacao_press_rig.glb`** + **`xg_spice_quern_rig.glb`** press-and-grind pavilion!
   - **Grand Confectionery Salon & Tasting Arcade (`y = +0.6 m`, `h = 6.8 m`):** Jewel-box retail gallery lined with travertine pastry counters, gleaming glass bell-jars (`xanadu_expat_sample_vitrine_cabinet`), marble **Caves-of-Ice Sorbet Table (`xanadu_court_sorbet_table`)**, and gilded tin-packing shelves for Pleasure Dome luxury boxes!
   - **Copper Conching & Brick Bakery Nave (`y = +0.6 m`, `h = 7.6 m`):** Cathedral-scaled live workshop where players watch bakers peel saffron-apricot brioche from glowing brick domes and stir molten dark cacao nibs with warm Hani-Dyū honey!
3. **Three-Tier Lighting Script:**
   - **Tier 1 (Sandy Bay & Sun-Drying Decks):** Bright humid `Cfa` lake sun (`2.6×`), golden drying cacao beans raked across broad timber patios, colorful awning stripes fluttering over the quay.
   - **Tier 2 (Grand Confectionery Salon & Brick Bakery):** Mouth-watering **warm saffron-caramel & brick-oven ember glow** (`sky = 0.14`, glowing arched oven mouths casting flickering copper highlights onto hanging brass saucepans, glazed celadon pastry platters, and glass sweet-jars!).
   - **Tier 3 (Caves-of-Ice Sorbet Vault & Secret Tax-Free Smuggling Alcove, `y = -3.4 m`):** Crisp **frost-blue chilled lantern light** (`sky = 0.0`) gleaming off sawdust-packed glacier ice blocks, chilled pewter sorbet churns, and waxed luxury export tins hidden from Phēr's excise assessors!
4. **Acoustic Envelope:** Crackling brick pastry ovens, slow rhythmic wooden grind of **`xg_spice_quern_rig`** crushing roasted cacao nibs and saffron, deep wet creak of the **`xg_cacao_press_rig`** screw-platen pressing cocoa butter, gentle bubbling of copper honey-syrup kettles, porcelain clink of spiced-cacao tasting cups, and soft lake waves lapping the sandy quay outside.
5. **Material Palette:** Glazed cinnamon-and-cream terracotta tiles, soot-kissed refractory oven brick, hammered burnished copper kettles & molds, warm golden travertine marble pastry slabs (cool for tempering cocoa butter!), carved cedar louver beams, whitewashed lime plaster, frosted slate & crystal-ice blocks in the cellar, cobalt celadon dishware, and shimmering gold-leaf saffron garnishes!
6. **Master Sightlines (4 Hero Vistas):**
   - *Sightline A (Sandy Quay Arrival):* Looking from the water straight across raked beds of sun-drying crimson cacao pods and dark beans into the twin-arched **Copper-Hooded Confectionery Facade** crowned by painted `cacao-drying` stucco murals.
   - *Sightline B (Confectionery Tasting Salon Hero):* Stepping through the sweet-scented cedar doorway into the arched **Confectionery Salon** — marble pastry counter stacked with golden-glazed *apricot-wingnut baklava*, *spiced cacao truffles*, *honey-milk brioche crowns*, and the frost-misted **Caves-of-Ice Sorbet Table**!
   - *Sightline C (Bakery & Conching Gallery Overlook, `+4.2 m`):* Looking down from the **Master Confectioner's Recipe Loft (`+4.2 m`)** onto BOTH roaring brick ovens, 6 steaming copper tempering kettles, and the rotating stone cacao-mill below!
   - *Sightline D (Caves-of-Ice Cold-Cellar, `-3.4 m`):* Descending into cool frost-blue silence among towering sawdust-insulated glacier blocks, pewter sorbet churns, and a secret sliding ice-wall hiding Pleasure Dome direct-contract luxury crates!
7. **Compression & Release Rhythm:** Sunlit Cacao Drying Quay → aromatic shadowed **Roasting & Press Hall** → jewel-bright **Grand Confectionery Tasting Salon** → warm double-height **`7.6 m` Brick Bakery & Copper Conching Nave** → steep cedar stair up to the **Saffron & Recipe Balcony (`+4.2 m`)** → narrow insulated double-door cold-lock down into the hushed **Caves-of-Ice Sorbet Vault (`-3.4 m`)**.
8. **Zero-Dead-End Circulation:** Seamless figure-eight loop linking Quay ↔ Roasting/Press Hall ↔ Grand Tasting Salon ↔ Bakery Nave ↔ Hani-Dyū Honey Yard ↔ Garden Tea Terrace, plus upper Recipe Loft bridge overlooking both Salon & Bakery, and dual-access Cold-Cellar (bakery dumbwaiter stair + exterior ice-chute delivery hatch!).
9. **Strict Zero-English-in-3D Compliance:** ZERO English text in 3D; luxury gift tins carry stamped bronze Xanadu cacao-pod, honey-comb, and eight-spoked wheel crests, and price plaques use pure Xanadu numerals (`12`, `28`, `45`, `65`).
10. **Signature Interactive / Mechanical Hook — Live Higher-Value Confectionery Crafting & Edible Tasting Economy!**
    - Registers **8 brand-new high-value edible `Bite_` / `Sip_` / `Box_` items** via `KItems.register()` (usable in hand via `KInventory` with real satiety/stamina/focus buffs AND high resale value across Xanadu & Dalab caravan trade!):
      1. **`Bite_MilkParadaisTruffle`** (*Honeyed Cacao-Butter & Wingnut Truffle*, `18 qud`, `+12` vigor)
      2. **`Bite_SaffronApricotBrioche`** (*Gilded Vale-Apricot & Saffron Brioche Crown*, `24 qud`, `+18` warmth/stamina)
      3. **`Bite_ArbutusHoneyTart`** (*Strawberry-Tree Berry & Clotted-Milk Glaze Tart*, `20 qud`, `+15` calm)
      4. **`Bite_CacaoNibSpiceBaklava`** (*Forty-Layer Emmer, Roasted Cacao & Hani-Dyū Honey Pastry*, `32 qud`, `+22` energy)
      5. **`Sip_VelvetParadiseCacao`** (*Whipped Clotted-Milk, Cinnamon & Pressed-Cacao Velvet Cup*, `16 qud`, `+20` focus)
      6. **`Sip_CavesIcePomegranateSorbet`** (*Shaved Glacier-Ice, Pomegranate & Saffron Sorbet Goblet*, `38 qud`, `+25` cooling)
      7. **`Box_PleasureDomeConfectionTin`** (*Lacquered Gilt-Trimmed Assorted Confectionery Gift Box*, `65 qud` — sought by Erehwon nobles & Dalab Caravan factors!)
      8. **`Bite_SaffronMonkBiscuit`** (*Dry Spiced Journey-Biscuit baked from the History Monks' secret recipe*, `14 qud`, long shelf-life!)
    - Players can **buy ready-made confections** at the Tasting Salon counter (`KMoney`) OR **personally craft them step-by-step** across the roasting pan, **`xg_spice_quern_rig`**, **`xg_cacao_press_rig`**, copper honey-tempering kettle, and beehive brick oven!

---

## 3. Eight-Zone Spatial Sequence (`28` Rooms, `32` Links, `4` Levels)

Mounted along Qoqo's west sandy bay (`X in [-44, +44]`, `Z in [-46, +48]`, `88 × 94 m`; levels `-3.4 m` / `0.0 m` / `+0.6 m` / `+4.2 m`):

| Zone | ID | Elev (`y`) | Core Rooms (`28` total) | Light Tier & Mood |
|---|---|---|---|---|
| **I** | `cacao_drying_quay` | `0.0 m` | Sandy Bay Cacao Launch Pier, Sun-Raked Bean Drying Decks, Wooden Fermentation Sweat-Boxes, Hani-Dyū Honey-Jar Receiving Dock | Tier 1: Bright humid tropical-subtropical sun (`sky=0.96`), glossy crimson pods & brown beans |
| **II** | `roast_press_hall` | `+0.6 m` | Iron-Drum Bean Roaster Hearth, **Animated `xg_cacao_press_rig` Cocoa-Butter Press**, **Animated `xg_spice_quern_rig` Nib & Saffron Mill**, Husk-Winnowing Veranda | Tier 2: Warm dusty bronze sunbeams (`sky=0.28`), glowing roaster charcoal |
| **III** | `patisserie_bakery` | `+0.6 m` | **`7.6 m` Double-Height Brick Bakery & Copper Conching Nave**, Twin Beehive Brick Pastry Ovens, Marble Butter-Tempering Tables, Six Copper Honey-Glazing Kettles, Cooling Racks | Tier 2: Rich amber-terracotta oven glow (`sky=0.14`), warm steam & gleaming copper |
| **IV** | `confectionery_salon` | `+0.6 m` | **Grand Confectionery Retail Salon**, Glass Pastry Vitrine Counter (`xanadu_expat_sample_vitrine_cabinet`), **Caves-of-Ice Sorbet Table (`xanadu_court_sorbet_table`)**, Lacquered Tin Gift-Wrapping Alcove | Tier 2: Warm gilded luxury showcase, jewel-colored fruit glazes & velvet pillows |
| **V** | `tasting_veranda` | `+0.6 m` | Lakeside Shaded Confectionery & Velvet-Cacao Tea Terrace, Low *Masnad* Divan Seating, Sweet-Breeze Lattice Arcade | Tier 1 (shaded): Sparkling Lake Erehwon views, lively tasters & visiting factors |
| **VI** | `recipe_guild_loft` | `+4.2 m` | **Master Confectioner's Recipe & Saffron-Weighing Loft**, Spice-Drying Screens (`xanadu_guild_saffron_drying_screens`), Confectioners' Co-op Ledger Room, Catwalk Overlooking Bakery | Tier 2: Warm timber gallery (`sky=0.22`), glowing saffron-gold silk screens |
| **VII** | `saffron_chapel_court` | `+1.8 m` | Terraced Step-Court Linking Uphill to **Saffron History Monks' Chapel (`cocoa:18`)**, Herb & Apricot Espalier Wall, Monks' Tea Bench | Tier 1→2: Quiet scholar's courtyard overlooking bakery chimneys |
| **VIII** | `caves_ice_cellar` | `-3.4 m` | Double-Door Cold-Lock Vestibule, **Caves-of-Ice Sawdust Glacier Vault**, Pewter Sorbet-Churning Room, **Hidden Pleasure-Dome Direct-Export Tin Alcove** (bypassing Phēr's tax!) | Tier 3: Crisp frost-blue chilled glow (`sky=0.0`), white ice mist & dark slate! |

---

## 4. Step 1 Arithmetic Gates

| Gate | Exact Dimension / Check | Threshold | Pass Guarantee |
|---|---|---|---|
| **Bay & Fermentary Lot Fit** | `X in [-44, +44]`, `Z in [-46, +48]` replacing `cocoa:5..8` shore fermentaries cleanly on `cocoa.f32` sand shore | Zero overlap with `xa_ghat`, `xa_quay`, or uphill `xa_temple_chapel` (`cocoa:18`) | Drop-in mount in `xanadu-lake/towns.json` |
| **Cold-Cellar Dry Freeboard** | Cellar sits inland (`z > +12 m`, bench `+4.4 m` above `-520 m` lake) so `-3.4 m` floor sits `+1.0 m` above lake level! | `>= 1.0 m` dry freeboard | Zero lake seepage into glacier ice! |
| **Animated Hero Rig Clearances** | `xg_cacao_press_rig` (`3.8×3.4 m`) & `xg_spice_quern_rig` (`3.6×3.2 m`) centered in `10×12 m` bays with `>= 2.2 m` clear walkways | Zero crank/arm collision | Smooth operator & player loop |
| **Stair Ergonomics (5 stairs)** | Quay→Hall (`0.6 m`, `4` risers), Bakery→Recipe Loft (`3.6 m`, `23` risers w/ landing), Salon→Chapel Court (`1.2 m`, `8`), Bakery→Ice Cellar (`4.0 m`, `25` risers w/ cold-lock landing) | All `<= 16.0 cm` riser | Smooth `WalkAudit` & `KMover` traversal |
| **Active Lamp Budget** | `<= 26` active lights (`2` flickering brick-oven mouths + `6` copper kettle warm lights + `4` frost-blue ice-cellar lamps + `14` salon/loft lanterns) | `<= 32` Forward+ cluster cap | Lush warm-oven vs frost-cellar contrast! |
| **Zero Coplanar & Poché** | Solid hillside earth poché under `-3.4 m` Ice Cellar + vaulted oven masonry; `>= 2 cm` trim offsets | `coplanar.py --min=0.50` = `0` | Crisp N–S & E–W architectural section cuts |

---

## 5. Interactive Systems: 19 Physical-Verb Gadgets & 3 Cross-Zone Linkages

### Three Cross-Zone Physical Linkages
1. **LINK #1 — Animated Cacao Screw Press & Copper Tempering Kettle (`roast_press_hall` → `patisserie_bakery` → `confectionery_salon`):** Pulling the lever on **`xg_cacao_press_rig`** (`[E]`) presses golden cocoa butter straight through a heated overhead copper pipe into the Bakery's **Tempering Kettle #1**, enabling fresh **Milk-Pāradāis Truffles** to be tempered and placed onto the **Grand Salon Vitrine Counter** (raising stock & drawing nearby MPFB2 tasters!)!
2. **LINK #2 — Beehive Brick Oven Flue Damper & Roof Louvers (`patisserie_bakery` → `recipe_guild_loft` + `cacao_drying_quay`):** Opening the iron oven flue damper swells the oven embers to golden baking heat, lifts the cedar aroma-chimney louvers on the roof (releasing visible warm bakery steam plumes visible from the quay!), and warms the **Saffron Drying Screens** upstairs in the Recipe Loft!
3. **LINK #3 — Sawdust Ice-Block Dumbwaiter Hoist (`caves_ice_cellar` → `confectionery_salon`):** Cranking the cellar ice-hoist lifts a freshly chipped block of **Caves-of-Ice glacier snow** directly up to the Salon's **Marble Sorbet Table (`xanadu_court_sorbet_table`)**, chilling the pomegranate-saffron basin into shimmering frost so the player and guests can ladle **`Sip_CavesIcePomegranateSorbet`**!

### All 19 Interactive Gadgets (`[E]` / `[Alt]` / `[Ctrl]` / `[I]`)
1. **Grand Confectionery Vitrine Counter (`confectionery_salon`)** — opens live `KMoney` Patisserie Shop selling all **8 luxury edible items** (`14–65 qud`), plus wholesale gift-tins!
2. **Animated Cacao Screw Press (`roast_press_hall`, `xg_cacao_press_rig`)** — *Cross-Zone Link #1*; presses fermented cacao into cocoa-butter & cake (`1.25 kg → 1 kg`).
3. **Animated Rotary Spice & Nib Quern (`roast_press_hall`, `xg_spice_quern_rig`)** — grinds roasted nibs with Vale saffron & wingnuts into velvety chocolate paste (`KInventory` ingredient!).
4. **Iron-Drum Cacao Roaster (`roast_press_hall`)** — tumble-roast raw beans (`[E]` spin + rich roasting crackle audio).
5. **Beehive Brick Patisserie Oven #1 & Flue Damper (`patisserie_bakery`)** — *Cross-Zone Link #2*; bake fresh **`Bite_SaffronApricotBrioche`** & **`Bite_CacaoNibSpiceBaklava`** with wooden baker's peel!
6. **Copper Honey-Glazing & Tempering Kettle (`patisserie_bakery`)** — whisk warm Hani-Dyū honey, clotted milk, and pressed cocoa butter into **`Bite_MilkParadaisTruffle`**!
7. **Marble Butter-Tempering & Pastry Rolling Slab (`patisserie_bakery`)** — fold 40 thin emmer sheets brushed with whorl-olive oil and crushed wingnuts.
8. **Marble Caves-of-Ice Sorbet Table (`confectionery_salon`)** — *Cross-Zone Link #3*; scoop chilled **`Sip_CavesIcePomegranateSorbet`** (`+25` cooling buff!).
9. **Velvet-Cacao Copper Urn (`tasting_veranda`)** — pour steaming frothy **`Sip_VelvetParadiseCacao`** (`16 qud`).
10. **Lacquered Gift-Tin Stamping Press (`confectionery_salon`)** — pack 4 assorted sweets into a sealed **`Box_PleasureDomeConfectionTin`** (`65 qud` luxury trade good!).
11. **Sun-Raked Cacao Drying Rake (`cacao_drying_quay`)** — turn rows of drying cacao beans on the sunlit deck.
12. **Hani-Dyū Honey-Jar & Clotted-Milk Scales (`cacao_drying_quay`)** — weigh incoming honey jars from `round.north-west` launches & sample raw floral honey.
13. **Master Confectioner's Secret Recipe Folio (`recipe_guild_loft`)** — read illustrated confectionery proportions & discover a hand-written margin note in crisp Saffron-Order script!
14. **Saffron Thread-Drying Screens (`recipe_guild_loft`)** — pinch precious red Vale saffron stigmas from `Insens-Bēring` (`100 qud/kg` aroma!).
15. **Phēr Excise Price-Cut Notice & Co-op Petition (`recipe_guild_loft`)** — inspect the Heir's Phēr cacao-house tariff cut (`cocoa/PLAN.md:109`) that sparked Milk-Pāradāis's patisserie rebellion!
16. **Saffron History Monk's Tea Bench & Biscuit Recipe (`saffron_chapel_court`)** — trade a truffle for the Saffron Order's ancient travel-biscuit formula (`Bite_SaffronMonkBiscuit`) and hear a quiet hint about Coleridge's written *Gīt*!
17. **Glacier Ice-Block Saw & Dumbwaiter Hoist (`caves_ice_cellar`)** — *Cross-Zone Link #3*; saws and hoists fresh ice up to the Sorbet Table.
18. **Pewter Hand-Crank Sorbet Churn (`caves_ice_cellar`)** — churn chilled arbutus-berry & pomegranate syrup inside salted ice-water.
19. **Hidden Sliding Ice-Wall & Direct Pleasure-Dome Export Crate (`caves_ice_cellar`)** — reveals stamped royal-purple Erehwon confectionery crates shipped directly across the lake to bypass Phēr's lowballed cacao middlemen!

---

## 6. Seven-Day `KMover` Simulation, Character Tiers & Bakery Economy

- **Mandatory Real Character Models & Sim Stack Contract:** Every NPC — master patissiers, cacao pressers, honey boatmen, Phēr tax-assessors, Saffron History Monks, and Pleasure-Dome buyers — MUST render as a full animated **MakeHuman MPFB2 skeletal figure** via `KratorSimCrowd` (`res://krator/sim_crowd.gd`, `KCharFigure`, `godot/data/characters/pieces/`, `KCharNativeKits`, `godot_native_peoples.json`, `external_sim_driven = true`, `carry_props = true` for cacao fardels, honey crates, ice blocks & pastry trays!) — **zero static or box mannequins** — driven strictly by **`KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups)**, `KSimNames`, `KMoney`, `KInventory`, and `[E]`/`[Alt]`/`[Ctrl]`/`[I]`.
- **Population (`60` citizens, 100% verified MPFB2 `KratorSimCrowd` tiers + `KSimNames`):**
  - `20` **Confectionery & Fermentary Staff:** `1` Master Confectioner-Founder (`guild_spicer`), `6` Patisserie Bakers & Oven-Peelers (`craft_cacao_tea_hand`), `5` Cacao Roasters, Pressers & Quern-Grinders (`craft_cacao_tea_hand`), `4` Salon Pastry Servers & Gift-Tin Packers (`town`), `2` Ice-Cellar Sorbet Churners (`town`), `2` Co-op Clerks (`money_changer`).
  - `6` **Factions & Buyers:** `2` **Phēr Heir's Cacao-House Assessors** (`sultan_factor` / `askari`, glaring at the thriving independent bakery!), `2` **Pleasure-Dome Confectionery Stewards** (`sultan_court`, arriving discreetly by launch from Erehwon on `Tarsḍē` to buy luxury tins directly!), `2` **Saffron History Monks** (`xan_saffron_prismarch` walking down from Chapel `cocoa:18` for morning tea & biscuits!).
  - `34` **Growers, Honey Boatmen & Tasting Visitors:** `12` local cacao-bench orchardists (`peasant`), `6` `round.north-west` & Hani-Dyū honey boatmen (`lake_boatman`), `4` Two Horns caravan-crate factors (`twohorns_factor`, `3%` lake margin!), `12` Milk-Pāradāis townsfolk & Phēr fair-day sweet-shoppers (`town`, `rich`, `merchant`).
- **Economy (`KMoney` Conserved Accounts):** `qoqo_confectionery_till`, `qoqo_fermenters_coop`, `hani_dyu_honey_ledger`, `pleasure_dome_confections`, `pher_excise_chest`, `player_purse`. Live value-add chains: `raw_cacao (50 t/yr) + honey + milk + saffron + apricot + wingnut → 8 luxury sweets` (`6×` margin over raw bean sales!).
- **7-Day Schedule (`Sanḍē`–`Sa'arḍē`):**
  - **Manḍē (1):** **Cacao Fermentation & Heavy Press Day (`06:30–14:00`)** — `xg_cacao_press_rig` & `xg_spice_quern_rig` run full shift; bakers fire brick ovens before dawn.
  - **Ṭyūsḍē (2):** **Hani-Dyū Honey & Ice-Barge Delivery (`08:00–13:00`)** — fresh golden honey jars & sawdust-packed mountain ice unload down into the `-3.4 m` Ice Cellar!
  - **Vensḍē (3 — PHĒR FAIR DAY #1):** **Fair-West Launch Rush (`07:30–16:00`)** — `loop.pher.fair-west` fills the Tasting Veranda with rich fairgoers buying sorbet, baklava & gift tins!
  - **Tarsḍē (4):** **Pleasure-Dome Steward's Direct Contract (`11:00–15:00`)** — Erehwon court stewards inspect gilded confectionery crates in the Ice Cellar while Phēr's assessor fumes outside!
  - **Firaiḍē (5):** **Saffron Chapel Tasting & New-Recipe Trial (`10:00–14:00`)** — Saffron History Monks take morning velvet-cacao in Zone VII and debate sweetening ratios with the Master Confectioner.
  - **Sa'arḍē (6 — PHĒR FAIR DAY #2 & TWILIGHT SORBET SALON):** **Peak Retail & Evening Pastry Glow (`08:00–21:00`)** — lantern-lit Tasting Veranda hums with travelers, musicians & Two Horns factors packing export boxes for Dalab's Great Caravan!
  - **Sanḍē (0):** **Quiet Oven-Cleaning & Family Pastry Morning (`08:00–13:00`)** — locals gather on the shaded veranda for warm saffron-apricot brioche over calm Lake Erehwon.

---

## 7. Asset Reuse, Open-World Integration & Verification Gates

- **Reused Canon Assets:** Wired animated **`xg_cacao_press_rig.glb`** & **`xg_spice_quern_rig.glb`**, trade cargo (`throne_clove_cacao_fardel.glb`, `cacao_cake_stack.glb`, `honey_jar_crate.glb`, `saffron_thread_casket.glb`, `orchard_citrus_fruit_crate.glb`), canon confectionery/salon furniture (`xanadu_court_sorbet_table`, `xanadu_guild_saffron_drying_screens`, `xanadu_guild_spice_sorting_table`, `xanadu_expat_sample_vitrine_cabinet`, `qiblai_common_butter_milk_churn`, `xanadu_common_tea_copper`), existing edible hand props (`pher_cacao_cake_wedge`, `pher_spiced_cacao_cup`, `pleasure_sorbet_goblet`, `pleasure_banquet_tray`, `apricot_laddoo`) PLUS **8 new high-value `KItems.register()` Milk-Pāradāis sweets/pastries**, `cacao-drying` murals, and verified 1K PBR `xanadu` tiers (`guild_spicer`, `craft_cacao_tea_hand`, `sultan_court`, `sultan_factor`, `xan_saffron_prismarch`, `twohorns_factor`, `lake_boatman`, `rich`, `town`, `peasant`).
- **Companion Open-World Integration:** Replaces the solid unhollow `xa_fermentary` shore lots (`cocoa:5..8`) in `godot/data/xanadu-lake/towns.json` & `xs_lake_towns_mount.gd` with this walkable 8-zone Confectionery & Patisserie compound!
- **Verification Gates (`grand-interiors` Steps 1–12):**
  - `audit_plan.py` (`0` faults; shore fit, `+1.0 m` dry cellar freeboard, hero rig clearances, stair ergonomics, `<= 26/32` lamp budget, zero English in 3D).
  - `qoqo_confectionery_plan_test.gd` (`0` faults), `qoqo_confectionery_sim_test.gd` (`60/60` real MPFB2 `KratorSimCrowd` outfits/clips verified, 7.5-day `KMover` 0 catchups, 0 `KMoney` residuals, all 8 luxury edible items craftable/purchasable/consumable via `KItems`/`KInventory`), `qoqo_confectionery_walk_test.gd` (`28/28` rooms flooded from `-3.4 m` Ice Cellar to `+4.2 m` Recipe Loft, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, all 19 gadgets + 3 cross-zone links PASS), `coplanar.py --min=0.50` (`0` pairs), Forward+ 20-shot suite (including glowing beehive ovens, jewel-lit Confectionery Salon, frost-blue Caves-of-Ice Cellar, and N–S / E–W section cuts!), and Fresh Blind Critic PASS (`>= 8.0`, `0 P0`).


---

## 8. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), the Qoqo Confectionery **defaults to generic stranger mode (`flags = {}`)**; ordinary patrons browse the retail marble counter, taste public pastries, and trade normally, while court-taster commissions and secret sugar-sculpting workshops require registered flags in `core/quest/role_flags.json` & `core/quest/roles/qoqo-confectionery.json`:

| Role / Event Gate (`core/quest/roles/qoqo-confectionery.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `qoqo.royal_sugar_atelier` | `quest.qoqo_imperial_taster` OR `origin.xanadu_noble` | Sultan's court banquet quest or Noble PC origin | Private tasting of saffron-marzipan imperial centerpieces & custom royal-banquet order dialogue | Cheerful retail pastry-counter greeting; public sweetmeat & baked-goods menu |
| `qoqo.spice_vault_appraisal` | `quest.qoqo_saffron_audit` OR `event.qoqo_master_baker_favor` | Spice-caravan quest or completing bakery oven-favor event | Access to locked vanilla/cardamom/pistachio ice-cellar ledger & wholesale guild pricing | Polite baker chatter; locked spice-cellar door with generic "staff only" response |

- **QA & Automated Test Gate:** `qoqo_confectionery_sim_test.gd` MUST assert both **negative** (`flags = {}` -> generic retail customer dialogue) and **positive** (`--role-flag=quest.qoqo_imperial_taster` -> royal sugar-atelier tasting unlocked).

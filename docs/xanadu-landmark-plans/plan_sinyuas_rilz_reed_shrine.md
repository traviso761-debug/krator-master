# Sinyuas-Rilz Moving Reed Shrine — Architectural & Interactive Master Plan
**"The Drifting Wheel of the Rills" (*Charkh-e Sinyuas*, `godot/sinyuas_rilz_shrine.tscn`)**

> **Quality Bar:** Fulcrum Sanctum / Black Monastery AAA benchmark (`grand-interiors` Steps 1–12: plan-as-data `0` faults, `WalkAudit` 100% rooms & `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, `coplanar.py --min=0.50` = `0`, 3-tier lighting contrast, 18 interactive physical-verb gadgets + 3 cross-zone linkages, real MakeHuman MPFB2 `KratorSimCrowd` + `KMover` 7-day simulation, and Fresh Blind Critic PASS `>= 8.0` on all axes with `0` P0 blockers).

---

## 1. Canon Grounding, Open-World Anchor & Local Sect Lore

- **Site & Canon Identity:** **Sinyuas-Rilz** ("Sinuous Rills", formerly `Lōṭas` in `settlements/xanadu-lake/lotus/PLAN.md`; Coleridge: *"gardens bright with sinuous rills"*). Table ID `xl.lotus`, Sim ID `lk.lotus`, Tune ID `xan.lake.lotus`, Key `lotus`. Province `P1` (`Lēk-Shor`), `43 km` west of **Erehwon** (`s57bkv9741`), call 4 of 6 on **`round.west`**. Population **`1,500`** (`273` households; `60%` poor / `32%` mid / `8%` rich; `30%` Andean stilt/pile set).
- **Exact Open-World Coordinates:**
  - **Scale model `5.1` px:** `[822.46, 1500.90]` · **`1:1` sphere `(x, z)`:** `[-275080.0, -78200.0]`
  - **`1:20` drawn `origin_sphere` (`world_map.py`):** **`[-242612.5, -66985.7]`** · **`datum_m`:** **`-520.0 m`** (Lake Erehwon waterline)
  - **Lake-town frame (`godot/data/xanadu-lake/towns.json`):** `rot = -1.308997 rad` (`-75°`), `centre = [364.3, -172.8]`, `bearing_deg = 255`, `shore = "marsh"`, gentle `< 2 m` shallow bay (`prof.y` `-1.41 m` at `-20 m` offshore), threaded by reed channels and walled lotus ponds (`r_e51_qori`, `26.5 m³/s`, `2.1 km` away).
- **Climate, Pressure & Marsh Ecology:**
  - **Climate:** `Cfa` / `Csa` warm-sheltered west-shore microclimate (`tm = 23.0 °C`, `tc = 15.0 °C`, `tw = 30.0 °C`, rain `910 mm/yr`), **`1.707 atm`** dense lake air.
  - **Ecology & Economy:** Shallow reed labyrinth teeming with `lotus_koi_carp`, blue lotus (`biomes/xanadu` shore zone), **`60 t/yr` woven reed mats** (`lk.lotus.mats`), **`120 t/yr` lotus root & sacred blue lotus** (`lk.lotus.fruit`, 85% shipped), and `234 t/yr` fish (45 dugouts).
- **The Local Sect — *The Drift-Rill Keepers* (Heterodox Decree Offshoot):**
  - Grounded strictly in `LORE.md:661` and `lotus/PLAN.md:110-111`: whereas the **Order of the Azure Dream** on Grēṭ-Āil stops its prayer wheels at night to dream the Song, this peculiar, syncretic lakeside sect of mat-weavers and lotus-growers believes **a shrine rooted to dead rock stops the Song from flowing** — only a temple braided entirely of buoyant *totora*-style bundled reeds that **physically drifts and is poled/winched from channel to channel** along the winding bay stays in tune with the *"sinuous rills"*!
  - **Canon Tensions Woven In:**
    1. **The Blue Lotus Bidding War (`lotus/PLAN.md:110`):** Pleasure-Dome stewards offer `3×` silver/qud to buy up the entire sacred blue-lotus harvest, outraging visiting **Azure Dream** fishermonks who depend on it for the Hall of Dreaming on Grēṭ-Āil — and the Drift-Rill Keepers hide their choicest blue-lotus beds behind moving reed blinds!
    2. **The Channel Labyrinth (`lotus/PLAN.md:111`):** Only locals who read the woven-reed channel buoys know which mooring berth the Moving Shrine occupies each day of the week — AND at night, discreet dugouts meet the shrine when it moors at the outer **Deep-Reed Fog Berth**!

---

## 2. Ten-Point `grand-interiors` Architectural Worksheet

1. **Tectonic Law:** **Andean Uros-meets-Mesopotamian *Mudhif* Reed-Arch Architecture + Xanadui Wooden Joinery!** ZERO cut stone on the floating vessel itself: the moving shrine is a **`26 m × 15 m` multi-tiered buoyant reed-bundle island** built atop lashed cedar cross-pontoons and `1.4 m` thick bound reed mats (`reed.mat.woven`, `roof.thatch.reed`), arched overhead by **9 giant parabolic bent-reed *mudhif* ribs** tied with hemp-and-lacquer lashings, crowned by a delicate lacquered-teal & gilt **Wave-Wheel Lantern Lantern-Spire** (`+11.2 m` above water!) that sways gently (`±1.2°`) with Lake Erehwon's swell! Meanwhile, the surrounding **4 fixed Mooring Stations** across the `110 × 100 m` shallow bay combine timber stilt piers (`xa_andean_poor` piles), low wet-stone ghats, walled blue-lotus ponds, and woven mat-drying sheds.
2. **Scale & Moving-Platform Physics Architecture:**
   - The **Moving Reed Shrine (`Zone V–VII`, `3` contiguous rooms on ONE unified rigid `AnimatableBody3D` / kinematic vessel root!)** physically glides at `0.85 m/s` along spline-guided channel rails between **4 Dock Berths** (each aligned to `±1 cm` with hinged cedar gangplanks that lower mechanically upon docking!):
     - **Berth A — Town Ghat & Mat-Shed Pier (`Sanḍē`–`Manḍē`)**: public blessings, mat-weaving tithe, lotus blessing.
     - **Berth B — Blue-Lotus Walled Ponds (`Ṭyūsḍē`–`Vensḍē`)**: peak bloom harvest, Pleasure-Dome buyer vs Azure Dream fishermonk confrontation!
     - **Berth C — Rill-Mouth Current Race (`Tarsḍē`–`Firaiḍē`)**: fast stream mouth where the shrine's submerged **twin Wave-Wheels (`xanadu_common_wave_wheel`)** spin hardest, chanting the Song mechanically through reed wind-pipes!
     - **Berth D — Outer Mist-Reed Sanctuary (`Sa'arḍē` Dusk & Night)**: deepest lantern-lit reed maze where the sect holds its nocturnal **Floating Honey-Milk & Blue-Lotus Vigil** (reachable via docked `jj_kulam_lotus_punt` ferry or by riding the shrine itself!).
3. **Three-Tier Lighting Script:**
   - **Tier 1 (Sunlit Marsh & Lotus Ponds):** Warm shimmering golden-subtropical `Cfa` sunlight (`2.4×`), turquoise-emerald shallow water showing drifting `lotus_koi_carp`, glowing cobalt-indigo blue lotus blossoms on green pads, towering golden-ochre reed walls (`card.reed`) rustling in the breeze.
   - **Tier 2 (Interior of the Parabolic Reed *Mudhif* Sanctuary):** Warm honey-amber woven-reed shadows (`sky = 0.18`), shafts of golden light slicing through braided reed-lattice oculi, bouncing off a central sunken **Clear-Water Reflection Well** cut right through the floating raft's floor so water ripples shimmer across the vaulted reed ribs overhead!
   - **Tier 3 (Under-Deck Buoyancy Bilge & Night Fog Berth):** Cool teal-blue water-caustic glow beneath the lashed cedar ribs + hovering **hooded Azure Dream night-fishing lanterns (`azure_hooded_keeper_lamp`)** bobbing over dark misty reeds at dusk!
4. **Acoustic Envelope:** Gentle rhythmic creak of lashed reeds and cedar pontoons, lapping water inside the central floor-well, rhythmic clack-and-hum of the water-turned **Wave-Wheel prayer drums** (speed tied directly to whether the shrine is moving or moored in the Rill-Mouth current!), booming bullfrog/marsh-bird chorus, and soft dulcimer-and-reed-flute drones during the `Sa'arḍē` vigil.
5. **Material Palette:** Golden dried reed bundles (`roof.thatch.reed`), checkerboard dyed-ochre/indigo woven mats (`reed.mat.woven`), dark pitch-caulked cedar pontoons, weathered timber stilt-piles, dark wet lake stone (`stone.ghat.wet`), turquoise & indigo lacquered prayer drums, hammered copper braziers, glowing cobalt **blue-lotus petals**, and oiled amber paper lanterns.
6. **Master Sightlines (4 Hero Vistas):**
   - *Sightline A (Knoll Overlook):* Standing at the shorefront **Weavers' Knoll Ghat (`+4.2 m`)** looking out across the entire winding reed bay — watching the towering golden-arched **Moving Reed Shrine** glide slowly between emerald reed walls with fluttering indigo banners!
   - *Sightline B (Central *Mudhif* Nave):* Stepping across the hinged gangplank under the braided horseshoe reed porch (`h = 2.5 m`) into the soaring **`9.2 m` Parabolic Reed-Arch Nave**, centered on the glowing square **Lake-Water Reflection Well** surrounded by honey-and-milk altars (`xanadu_court_honey_altar`, `xanadu_court_milk_altar`) and the floating **Damsel of the Rills** statue!
   - *Sightline C (Current-Race Wave-Wheel Gallery):* Looking down from the shrine's stern **Rudder & Capstan Deck** at the twin submerged bronze-and-reed **Wave-Wheels** churning white water while the reed wind-organ pipes hum above!
   - *Sightline D (Night Fog Vigil):* At `Sa'arḍē` twilight, viewing the shrine moored at **Berth D** surrounded by a ring of bobbing blue-lotus candle rafts and hooded Azure Dream fishermonks poling silently out of the mist!
7. **Compression & Release Rhythm:** Solid timber Town Ghat → bobbing narrow **Hinged Cedar Gangplank (`1.8 m` W)** → low braided **Reed Compression Porch (`2.5 m` H)** → soaring vaulted **`9.2 m` Parabolic *Mudhif* Nave** with open lake-well at center → open sunlit **Stern Rudder & Wave-Wheel Terrace** (360° panoramic moving view as the temple glides through the bay!) → crouch-step down to the cramped **Cedar Pontoon & Reefing Hold (`-0.8 m`)** where reed bundles are constantly re-lashed!
8. **Zero-Dead-End Circulation:** Whether moored at Berth A, B, C, or D, the player can (a) board/disembark across the automatic hinged gangplank, (b) summon the **Poling Lotus-Punt Ferry (`jj_kulam_lotus_punt`)** at any berth bell to cross to the shrine mid-channel, or (c) ride the **Moving Reed Shrine itself** by engaging the **Towing Capstan / Poling Rudder**! Plus a raised stilt-boardwalk connects the Knoll Ghat, Mat-Weaving Sheds, and Blue-Lotus Walled Ponds on dry feet.
9. **Strict Zero-English-in-3D Compliance:** ZERO English text anywhere in 3D; channel buoys carry painted geometric Xanadu reed-knots (1, 2, 3, or 4 indigo rings marking Berths A–D), and woven tapestries use canonical `patterns/xanadu/hanging-sinuous-rills` & `tapestry-sinuous-rills`.
10. **Signature Interactive / Mechanical Hook — A Genuinely Moving Walkable Grand Interior!**
    - Built on a single unified `AnimatableBody3D` (`sync_to_physics = true`) whose local coordinate frame holds ALL 3 shrine zones (`mudhif_nave`, `rudder_wavewheel_deck`, `pontoon_hold`) AND dynamically updates its `KTownWalk` dock bridge edge whenever docked at Berth A, B, C, or D!
    - The player AND onboard MPFB2 `KratorSimCrowd` sectarians stand, walk, and animate cleanly ON the moving reed deck (carrying relative velocity via Godot `CharacterBody3D` moving-platform support!) as the entire cathedral of arched reeds sails smoothly across the marsh channels between the 4 berths — either automatically on the 7-day schedule OR on player command via the **Stern Steering Capstan & Channel Bell**!

---

## 3. Eight-Zone Spatial Sequence (`26` Rooms, `30` Links, Fixed Bay + Moving Vessel)

Bay footprint `X in [-58, +58]`, `Z in [-54, +54]` (`116 × 108 m` shallow marsh bay & stilt shoreline; `y = 0.0 m` Lake Erehwon water surface, `+0.6 m` boardwalks/piers, `+0.8 m` buoyant reed deck, `+4.2 m` knoll terrace):

| Zone | ID | Mobility | Core Rooms (`26` total) | Light Tier & Mood |
|---|---|---|---|---|
| **I** | `knoll_ghat` | Fixed Shore (`+0.6..+4.2 m`) | Weavers' Knoll Overlook, Berth A Town Ghat Pier, Channel-Signalling Bell Tower, Boatman's Punt Dock | Tier 1: Sunlit knoll & calm shore (`sky=0.96`) |
| **II** | `mat_weaving_sheds` | Fixed Stilts (`+0.8 m`) | Great Reed-Mat Loom Hall (`xa_mat_shed`), Bundle-Soaking & Dyeing Deck, Reed-Curing Loft, Weavers' Guild Scale | Tier 2: Warm sun-slatted thatched shade (`sky=0.30`), indigo dye glow |
| **III** | `blue_lotus_ponds` | Fixed Walkways (`+0.6 m`) | Berth B Lotus Pier, Four Walled Blue-Lotus Ponds, Pleasure-Dome Buyer's Scales Pavilion, Azure Dream Fishermonks' Tea Hut | Tier 1: Sparkling cobalt lotus reflections & dappled willow shade |
| **IV** | `rill_mouth_berths` | Fixed Pilings (`+0.6 m`) | Berth C Current-Race Piling Dock, Reed Sluice-Gate Weir, Berth D Outer Mist-Reed Lantern Ring, Secret Night-Landing Buoy | Tier 1→3: Bright rushing stream mouth (C) vs misty dusk lantern ring (D) |
| **V** | `shrine_mudhif_nave` | **MOVING VESSEL (`+0.8 m` rel)** | Hinged Bow Gangplank Porch, **`9.2 m` Parabolic Reed *Mudhif* Sanctuary**, Central Lake-Water Reflection Well, Honey & Milk Sacramental Altars, Floating Damsel Niche | Tier 2: Warm amber reed-ribs + shimmering turquoise water-well caustics up onto vault! |
| **VI** | `shrine_rudder_deck` | **MOVING VESSEL (`+0.8 / +3.6 m` rel)** | **Stern Steering Capstan & Sweep Rudder Deck**, Twin Submerged **Wave-Wheel Prayer Drums**, Reed Wind-Organ Choir Loft (`+3.6 m`), Lantern-Spire Signal Mast | Tier 1 (open stern): 360° moving vista across reeds, lake & hills! |
| **VII** | `shrine_pontoon_hold` | **MOVING VESSEL (`-0.5 m` rel)** | Lashed Cedar Buoyancy Bilge, Fresh Reed-Bundle Repair Store, Sect's Hidden Blue-Lotus Seed Ark, Underwater Viewing Port | Tier 3: Low timber shadows (`sky=0.05`) + undulating teal underwater light! |
| **VIII** | `azure_hermit_cove` | Fixed Reed Isle (`+0.6 m`) | Visiting Grēṭ-Āil Night-Fishermonks' Skiff Shed, Sleeping-Wheel Debate Bench, Lotus-Mortar Steeping Hearth (`ord_azure_lotus_mortar`) | Tier 2–3: Quiet indigo-lantern refuge hidden deep in the west reeds |

---

## 4. Step 1 Arithmetic Gates

| Gate | Exact Dimension / Check | Threshold | Pass Guarantee |
|---|---|---|---|
| **Channel Clearance & Draft** | Moving Shrine `26.0 × 15.0 m`, hull draft `0.65 m`; marsh channels `>= 22.0 m` wide & `>= 1.6 m` deep along the 4-berth loop | `>= 3.5 m` clearance each side of reed eaves | Zero snagging on stilt piers or reed islets |
| **Dock Alignment Tolerance** | Hinged bow gangplank (`3.2 × 1.8 m`) lands flush (`±1 cm`) on Berths A, B, C, D at exact spline station transforms | Zero step-gap `> 5 cm` | Seamless `WalkAudit` & `KMover` boarding at all 4 berths! |
| **Moving-Platform Stability** | Vessel speed `0.85 m/s`, gentle roll `<= ±1.0°` cosmetic visual sub-node (physics floor remains level `Y = +0.80 m`) | Zero player/NPC slide-off | Rock-solid `CharacterBody3D` + `KratorSimCrowd` footing while moving! |
| **Stair & Loft Clearances** | Bow porch (`2.50 m H`), Choir Loft stair (`2.8 m`, `18` risers @ `15.6 cm`), Pontoon Hold hatch-stair (`1.3 m`, `9` risers @ `14.5 cm`), Knoll stair (`3.6 m`, `23` risers) | All `<= 16.0 cm` riser | 100% flooded across shore + vessel + hold |
| **Active Lamp Budget** | `<= 24` active lights (`8` onboard lanterns + `16` shore/berth lamps; floating lotus candle rings use emissive shaders + 2 cluster lights) | `<= 32` Forward+ cluster cap | Crisp nocturnal mist-marsh reflections |
| **Zero Coplanar & Buoyant Hull** | Solid pitched cedar pontoon hull & watertight inner reflection-well curb (`+0.32 m` rim); `>= 2 cm` weave/trim offsets | `coplanar.py --min=0.50` = `0` | Clean cross-section cut straight through floating *mudhif* arch & hull! |

---

## 5. Interactive Systems: 18 Physical-Verb Gadgets & 3 Cross-Zone Linkages

### Three Cross-Zone Physical Linkages
1. **LINK #1 — Stern Steering Capstan & Berth Selector (`shrine_rudder_deck` → ALL 4 BERTHS):** Cranking the heavy bronze-and-cedar capstan (`[E]`) raises the hinged gangplank, rings the reed-spire chime, lowers the twin poling sweeps, and **physically sails the entire Moving Reed Shrine** to the next chosen berth (A, B, C, or D)! Docking automatically extends the gangplank, rewires the live `KTownWalk` shore-to-vessel edge, and updates onboard vs shore NPC congregation!
2. **LINK #2 — Rill-Mouth Weir Sluice Gate (`rill_mouth_berths` → `shrine_rudder_deck` + `shrine_mudhif_nave`):** Pulling the timber weir gate at Berth C releases a surge of Qorī's stream water into the channel, spinning the shrine's submerged **Wave-Wheels** at `3×` RPM and making the upper **Reed Wind-Organ Choir Pipes** swell into a resonant multi-harmonic chord heard across the entire marsh!
3. **LINK #3 — Blue-Lotus Channel Blind & Lantern Buoy (`blue_lotus_ponds` → `azure_hermit_cove` + `shrine_pontoon_hold`):** Sliding the woven-reed channel blind aside & lighting the indigo hooded buoy (`azure_hooded_keeper_lamp`) opens the hidden west shortcut for the Grēṭ-Āil Azure Dream skiff — letting the fishermonks harvest their reserved blue lotus before the Pleasure-Dome buyer's barge can claim the ponds!

### All 18 Interactive Gadgets (`[E]` / `[Alt]` / `[Ctrl]` / `[I]`)
1. **Berth A–D Reed-Ring Channel Summon Bells (`knoll_ghat` / all berths)** — calls the **Moving Reed Shrine** or summons the poled **`jj_kulam_lotus_punt`** ferry if the shrine is moored across the bay!
2. **Stern Steering Capstan & Berth Wheel (`shrine_rudder_deck`)** — *Cross-Zone Link #1*; pilot the living temple between Berths A, B, C, and D!
3. **Poling Lotus-Punt Ferry (`knoll_ghat`)** — board a graceful reed-canopied punt that glides smoothly between any fixed shore pier and the moving shrine.
4. **Central Lake-Water Reflection Well & Offering Ladle (`shrine_mudhif_nave`)** — pour a drop of honey-milk (`xanadu_court_honey_altar` / `milk_altar`) into the open water-well cutting through the raft floor, watching ripples & koi swirl beneath the shrine!
5. **Twin Submerged Wave-Wheel Clutch Lever (`shrine_rudder_deck`)** — engage/disengage the water-driven prayer drums (`xanadu_common_wave_wheel`), shifting between **Continuous Song** (orthodox) and **Silent Drift** (Azure Dream sympathy!).
6. **Reed Wind-Organ Choir Bellows (`shrine_rudder_deck` `+3.6 m`)** — play harmonic breath-chords tuned to the *Gīt* syllabary across the water.
7. **Rill-Mouth Timber Weir Gate (`rill_mouth_berths`)** — *Cross-Zone Link #2*; boosts current speed & wave-wheel rotation.
8. **Mat-Weaving Vertical Loom (`mat_weaving_sheds`)** — weave a patterned ochre-and-indigo **Sinuous-Rill Prayer Mat** (`KInventory`, tradable for `22 qud`).
9. **Indigo & Mud-Ochre Reed Dye Vat (`mat_weaving_sheds`)** — dip fresh reed stalks to match the shrine's four berth-ring colors.
10. **Fresh Buoyancy Reed-Bundle Lasher (`shrine_pontoon_hold`)** — lash a fresh dried reed truss under the sagging starboard pontoon (sect stewardship micro-task, raises buoyancy trim & earns the Keeper's Blessing!).
11. **Hidden Blue-Lotus Seed Ark (`shrine_pontoon_hold`)** — inspect the sect's sealed clay jars of heritage blue-lotus rhizomes hidden below decks from the Pleasure-Dome's monopoly agents.
12. **Walled Blue-Lotus Harvest Basket (`blue_lotus_ponds`)** — wade the shallow rim to pick fresh **Blue Lotus Blossoms** (`KInventory`) with the grower's permission.
13. **Pleasure-Dome Steward's Triple-Gold Scales (`blue_lotus_ponds`)** — examine the aggressive `3×`-price purchase contract (`lotus/PLAN.md:110`) and either tip off the Azure Dream monks or broker a split quota!
14. **Blue-Lotus Channel Blind & Indigo Buoy (`blue_lotus_ponds`)** — *Cross-Zone Link #3*; opens the hidden mist channel.
15. **Azure Dream Lotus-Mortar & Dream-Cup Hearth (`azure_hermit_cove`)** — steep honey, warm milk, and crushed blue lotus (`ord_azure_lotus_mortar`, `azure_lotus_dream_cup`) for a brief dreamy visual-tint vision of the Broken Wheel overhead!
16. **Sleeping-Wheel Doctrinal Debate Bench (`azure_hermit_cove`)** — listen to or mediate a spirited theological dispute between an orthodox Temple Grammarian (`priest`), an Azure Dream fishermonk (`monk_azure`), and the Drift-Rill Head-Keeper!
17. **Floating Night-Vigil Candle-Lotus Rafts (`rill_mouth_berths` Berth D)** — light and launch woven reed-cup candles that drift outward across the dark bay on `Sa'arḍē` night.
18. **Underwater Viewing Glass Port (`shrine_pontoon_hold`)** — look down through an oiled moonglass hull port at gliding `lotus_koi_carp` and sunken ancient stone pier footings hidden beneath the silt!

---

## 6. Seven-Day `KMover` Simulation, Character Tiers & Moving-Shrine Schedule

- **Mandatory Real Character Models & Sim Stack Contract:** Every NPC — Drift-Rill Keepers, mat-weavers, lotus growers, Azure Dream fishermonks, and Pleasure-Dome buyers — MUST render as a full animated **MakeHuman MPFB2 skeletal figure** via `KratorSimCrowd` (`res://krator/sim_crowd.gd`, `KCharFigure`, `godot/data/characters/pieces/`, `KCharNativeKits`, `godot_native_peoples.json`, `external_sim_driven = true`, `carry_props = true` for reed-bundle, lotus-basket & lantern carriers) — **zero static or box mannequins** — driven strictly by **`KMover` + `KTownWalk` at `KGamePace` speeds (`0` catchups, including dynamic gangplank graph re-linking at every berth!)**, `KSimNames`, `KMoney`, `KInventory`, and `[E]`/`[Alt]`/`[Ctrl]`/`[I]`.
- **Population (`58` citizens, 100% verified MPFB2 `KratorSimCrowd` tiers + `KSimNames`):**
  - `14` **Drift-Rill Sect Keepers:** `1` Head Keeper of the Drift (`priest` in ochre-indigo reed stole), `4` Rudder & Wave-Wheel Attendants (`lake_boatman`), `5` Reed-Rebuilders & Chanting Novices (`town` / `priest`), `4` Night-Lantern & Punt Boatmen (`lake_boatman`).
  - `8` **Visiting Azure Dream Fishermonks (`monk_azure`):** arrived from Grēṭ-Āil to trade fish & safeguard the blue-lotus supply; sleep by day, chant/steep tea and pole skiffs by dusk/night!
  - `4` **Pleasure-Dome Purchasing Party:** `1` Imperious Palace Steward (`sultan_court`), `1` Clerk (`money_changer`), `2` Escort Guards (`askari`) attempting to corner the blue-lotus harvest.
  - `32` **Sinyuas-Rilz Townsfolk, Mat-Weavers & Lotus Growers:** `12` Reed-Mat Weavers (`craft_weaver` / `town`), `10` Walled-Pond Lotus Growers (`peasant`), `6` Lake Fishers (`lake_boatman`), `4` Orthodox Temple Grammarian observers & visiting `round.west` traders (`priest`, `merchant`).
- **Economy (`KMoney` Conserved Accounts):** `sinyuas_sect_alms`, `sinyuas_mat_guild`, `sinyuas_lotus_coop`, `azure_dream_purchase_fund`, `pleasure_dome_buyer_chest`, `player_purse`. Live goods: `raw_reed → woven_reed_mats (60 t/yr)`, `pond_harvest → blue_lotus + lotus_root (120 t/yr)`, honey-milk sacramental donations.
- **7-Day Schedule (`Sanḍē`–`Sa'arḍē` — Shrine Physically Moves Across All 4 Berths!):**
  - **Manḍē (1 — BERTH A, Town Ghat):** **Mat-Tithe & Reed Re-Lashing Day (`08:00–16:00`)** — weavers bring fresh reed trusses across the bow gangplank to renew the shrine's buoyancy deck; townsfolk receive morning honey-milk blessings.
  - **Ṭyūsḍē (2 — SAIL A→B @ `08:30`, BERTH B, Blue-Lotus Ponds):** **Lotus Bloom Harvest & Price Dispute (`09:30–16:30`)** — Pleasure-Dome Steward sets up the Triple-Gold Scales on Berth B pier, bidding `3×` price while Azure Dream monks & Drift-Rill Keepers argue quietly on the reed porch!
  - **Vensḍē (3 — BERTH B, Blue-Lotus Ponds):** **Rhizome Blessing & Doctrinal Disputation (`10:00–17:00`)** — Orthodox Temple Grammarian debates the Head Keeper and Azure Dream monk over moving shrines vs stopping wheels at night.
  - **Tarsḍē (4 — SAIL B→C @ `09:00`, BERTH C, Rill-Mouth Current Race):** **High-Water Wave-Wheel Choir (`10:00–17:00`)** — weir opens; twin Wave-Wheels spin fast in Qorī's stream outflow while the upper reed wind-organ sings across the whole marsh!
  - **Firaiḍē (5 — BERTH C → Prep):** **Channel-Buoy Inspection & `round.west` Launch Market (`08:30–15:00`)** — bales of woven mats & lotus root load at the town quay; sectarians weave floating night-vigil candle cups.
  - **Sa'arḍē (6 — SAIL C→D @ `16:30`, BERTH D, Outer Mist-Reed Sanctuary!):** **Nocturnal Floating Vigil (`18:30–23:00`)** — the shrine glides into the misty outer reed ring at sunset; dozens of candle-lotus rafts illuminate the water, Azure Dream skiffs slip through the hidden reed blind, and the sect chants softly into the night mist!
  - **Sanḍē (0 — SAIL D→A @ `07:30`, BERTH A):** **Dawn Return & Quiet Koi Reflection** — the shrine drifts home in silver morning mist to Berth A for quiet Sunday offerings.

---

## 7. Asset Reuse, Open-World Integration & Verification Gates

- **Reused Canon Assets:** `jj_kulam_lotus_punt`, `xa_dugout`, `xa_launch`, `xa_mat_shed`, `xa_ghat`, `xa_andean_poor` stilt piles, `lotus_koi_carp` fauna (`xa_fauna_world.gd`), `patterns/xanadu/hanging-sinuous-rills` & `tapestry-sinuous-rills`, canon water/reed/Azure props (`xanadu_common_wave_wheel`, `xanadu_common_prayer_wheels`, `xanadu_court_damsel_image`, `xanadu_court_honey_altar`, `xanadu_court_milk_altar`, `azure_lotus_dream_cup`, `azure_hooded_keeper_lamp`, `ord_azure_lotus_mortar`, `ord_azure_night_fishing_lamp`), marsh textures (`ground.reedbed`, `card.reed`, `roof.thatch.reed`, `reed.mat.woven`, `stone.ghat.wet`), and verified 1K PBR `xanadu` tiers (`lake_boatman`, `monk_azure`, `priest`, `sultan_court`, `craft_weaver`, `askari`, `town`, `peasant`).
- **Companion Open-World Integration:** Mounts directly onto Sinyuas-Rilz's shallow bay (`ponds` & `landing` quarters in `godot/data/xanadu-lake/towns.json` / `xs_lake_towns_mount.gd`), upgrading the unbuilt walled lotus ponds (`lotus/PLAN.md:56,66`) and adding the live moving reed temple along the marsh bay spline!
- **Verification Gates (`grand-interiors` Steps 1–12):**
  - `audit_plan.py` (`0` faults; channel widths, 4-berth dock alignment tolerance `<= 1 cm`, hull draft, stair ergonomics, `<= 24/32` lamp budget, zero English in 3D).
  - `sinyuas_rilz_plan_test.gd` (`0` faults), `sinyuas_rilz_sim_test.gd` (`58/58` real MPFB2 `KratorSimCrowd` outfits/clips verified, 7.5-day `KMover` 0 catchups across all 4 dynamically re-linked berths, 0 `KMoney` residuals, scheduled A→B→C→D→A voyages verified), `sinyuas_rilz_walk_test.gd` (`26/26` rooms flooded at ALL 4 berths + mid-transit onboard platform stability test, `leaks=0`, `LookAudit: holes=0, backs=0, insides=0`, all 18 gadgets + 3 cross-zone links PASS), `coplanar.py --min=0.50` (`0` pairs), Forward+ 20-shot suite (including Knoll bay overview with shrine mid-transit, interior *Mudhif* reflection-well caustics, `Sa'arḍē` night mist candle-rafts at Berth D, and orthographic cross-section straight through the parabolic reed nave & cedar pontoon bilge!), and Fresh Blind Critic PASS (`>= 8.0`, `0 P0`).


---

## 8. Opt-In Role-Flag & Generic-Fallback Dialogue Contract (`core/quest/`)

Per [`spec_core_quest_role_flags.md`](spec_core_quest_role_flags.md), the Moving Reed Shrine at Sinyuas-Rilz **defaults to generic stranger mode (`flags = {}`)**; any passing traveler may board the open outer totora-reed deck during docking and ride between berths, while inner-sect doctrinal dialogue, mooring-bell stewardship, and helm-pole rituals require registered flags in `core/quest/role_flags.json` & `core/quest/roles/sinyuas-rilz-reed-shrine.json`:

| Role / Event Gate (`core/quest/roles/sinyuas-rilz-reed-shrine.json`) | Required Opt-In Flag(s) | Conferred By | Role-Gated Dialogue / Activity | Default Generic Fallback (`flags = {}`) |
|---|---|---|---|---|
| `sinyuas.sect_inner_liturgy` | `quest.sinyuas_reed_pilgrim` OR `event.sinyuas_berth_witness` | Local sect pilgrimage quest OR riding a full 4-berth lake circuit in-world | Reed-Keeper shares esoteric drift-sect cosmology & invites PC into the woven inner sanctum | Calm, hospitable lakeside greeting explaining basic safety on the floating reed deck |
| `sinyuas.shrine_helm_stewardship` | `event.sinyuas_berth_witness` AND `standing.sinyuas_sect_trusted` | Completing 4-berth circuit + sect standing | Unlocks ringing the departure bell / choosing the shrine's next lake berth on the helm-pin | Polite refusal ("Only sworn pole-wardens loose the mooring lines, traveler") |

- **QA & Automated Test Gate:** `sinyuas_shrine_sim_test.gd` MUST assert both **negative** (`flags = {}` -> generic traveler greeting & helm locked) and **positive** (completing the 4-berth ride grants `event.sinyuas_berth_witness` -> unlocks inner-sect dialogue).

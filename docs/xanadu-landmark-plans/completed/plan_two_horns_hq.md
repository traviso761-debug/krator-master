# Brotherhood of the Two Horns — Guild HQ Revamp Plan
### *The Grand Fondaco & Pass-Master's House of Ṭū Xorn-āl-ab* (`godot/two_horns_hq.tscn`)

A standalone, walkable Godot 4.7.2 grand interior & terraced merchant compound built on the Sanctum mason's kit (`godot/sanctum/sn_kit.gd` → migrated to `godot/krator/interior/` per `grand-interiors`), sized to replace the unguarded `er:lm:1088` lot in **Erewhon City's District D7** — directly across `Fondaco & Embassy South Avenue` from the **Rare Devisers' Quarter** (`X: -781..-692, Z: 64..164`) and directly across `Caravan Cross -735` from the **Great Caravan Halt**.

> **Canon Note on Operational vs. Capital HQs:** In canon (`core/region/data/xan-tune.js:345-350`, `biomes/twins/PLAN.md:205`), **Strongbow** (`horns.strongbow`, pop. `300`) and **Stair** (`horns.stair`, pop. `~60`) are the Brotherhood's twin pass-gate operational houses, while **Erewhon D7** (`horns.erehwon`) is the **Capital Chartered Fondaco & Grand Clearinghouse** where the Annual Great Caravan lands, where the Two Horns face Golden Tears, the Rare Devisers, and the Iziz–Dasri Embassy, and where the **Grand Pass-Master (*Grand Dalīl al-Qaranayn*)** holds seasonal court. Section 7 also specifies the paired open-world upgrades for Strongbow and Qiblai's **Two Horns Muster Courts** (`xa_hall_bourse` replacing the `hl_rus_mercenary_bourse` stand-ins).

---

## 1. Existing Open-World Fit, Terrain Profile & Defects Fixed

### 1.1 Exact Erewhon City District D7 Coordinates (`settlements/xanadu/world/lay_erehwon_city.js`, `godot/data/erehwon-city/town-laid.json`)
- **Open-World Mount Frame (`xa_erehwon_city_mount.gd`):** `origin_sphere = [-238000, -64200]`, `rot_rad = 0.0`, `datum_m = -520.0` (Lake Erehwon water surface).
- **Parcel Envelope:** **`X: -735.0 .. -667.0` (`68.0 m` E–W)**, **`Z: -48.0 .. +44.0` (`92.0 m` N–S)** — exact west half of the Chartered Houses' Fondacos block (`X: -735..-595, Z: -40..+35`).
- **Standalone Scene Anchor:** Local `(0, 0, 0)` = Erewhon world **`(-701.0, +10.5, -2.0)`** (`local x ∈ [-34, +34]`, `local z ∈ [-46, +46]`, `local y = 0.0` = `+10.5 m` above Lake Erehwon).
- **Bounding Streets & Immediate Neighbors:**
  - **South (`Z = +48`):** `Fondaco & Embassy South Avenue` (`w = 6.0 m`), directly facing the **Rare Devisers' Quarter** (`SCRAP_DISTRICT`, `Z: 52..176`) and Rare Devisers Fondaco (`-668, 96`).
  - **West (`X = -735`):** `Caravan Cross -735` (`w = 5.5 m`), directly facing the **Great Caravan Halt** (`xa_caravanserai` `-810, 84`, `xa_corral` `-852, 14`, `CaravanPackGlyptodontA/B`).
  - **East (`X = -667`):** Shared wall line with **Golden Tears Fondaco** (`er:lm:1089`, `-632, -4`) and the shared `CharteredFondacoStele` at `(-666, 40)`.
  - **North (`Z = -52`):** `Caravan & Embassy North Road` (`w = 7.5 m`), immediately above the **`51°` bluff plunging straight into Lake Erehwon** (`-5.0 m` at `Z = -70`).

### 1.2 Real Hillside Slope Turned Into Architecture (`town-ground.bin`, m above Lake Erehwon)
Terrain slopes **`14.7 m` diagonally down from SE (`+20.8 m`) to NW (`+6.1 m`)** across the parcel:
- South Gate (`-702, +36`): **`+13.6 m`** (`local y = +3.1 m`)
- Center (`-702, -4`): **`+10.5 m`** (`local y = 0.0 m`)
- North Road (`-702, -52`): **`+7.25 m`** (`local y = -3.25 m`, NW corner `+6.1 m` = `local y = -4.4 m`)

Instead of flattening this dramatic slope into a sterile box, **the building steps down the hillside in three interlocked ground levels**, letting visitors enter high from Fondaco Avenue, drop down a ribbed beast-ramp into the soaring Tally Hall, and descend straight out the north lake-bluff undercroft!

### 1.3 Existing Layout & Sim Defects Resolved by This Revamp
1. **Missing `addKeepRect` in `lay_erehwon_city.js:744-747`:** Add `addKeepRect(-736, -48, -666, 44)` to clear the 7 infill lots currently crowding `er:lm:1088` and clipping `TwoHornsCompoundGate` (`er:h:211` at `-712.3, 32.9` overlaps the gate directly, plus `er:h:212`, `213`, `245`, `677`, `678`, `679`).
2. **Sim Fallback (`xa_placed_erehwon_sim.gd:23-25, 226-235`):** Currently strips `xa_rich_a_badgir` to generic `GREAT_HOUSE` (`rich`/`magnate`), while `house_two_horns` NPCs live over in `xa_caravanserai`. This revamp registers `horns.erehwon` as a proper guild compound with `twohorns_factor`, `house_two_horns`, `two_horns_guide`, and `hero_dalil_two_horns` staff.

---

## 2. The Grand-Interiors Brief (10-Point Architectural Worksheet)

1. **One-Sentence Thesis (Who it is for & what it does to them):**
   > *The Grand Fondaco of the Two Horns turns a steep lakeside terrace of Erewhon into a mountain-pass stronghouse — making a rich merchant respect the guides' tally, a cheating factor remember the frozen box-vales, and a weary Twins caravaneer feel the warmth of a sinter-flue kang and juniper tea.*

2. **Idea of Movement (One Line a Child Could Draw):**
   > **Step down the mountain, then climb the Horns.** Enter high off Fondaco Avenue through the compressed basalt-and-celadon **Split-Horn Gate** (`+3.6 m`), walk past the **Muster Cloister**, descend the broad ribbed **Glyptodont Ramp** into the `14.8 m` sun-shafted **Great Split-Tally Hall** (`0.0 m`), duck beneath its floor into the cold **Basalt Lava-Tube Mockup & Lakeside Undercroft** (`-4.0 m`), then spiral all the way up past the **Guides' Sinter-Kang Lofts** (`+5.6 m`) and **Cartography Balcony** to the **Grand Pass-Master's Twins-Obsidian Sanctuary** (`+10.2 m`) and **Twin *Badgir* Horn-Signal Roof** (`+14.8 m`) commanding Lake Erehwon and the Rare Devisers' Spire.

3. **Served & Serving Networks:**
   - **Served (Public / Commercial):** South Gatehouse, Muster & Mercenary Notice Cloister, Grand Ramp, Great Split-Tally Hall & Weighbridge, Bimetallic Clearinghouse (`qud` ↔ `Talent`), and the public lower Glyptodont Corral apron.
   - **Serving (Brotherhood-Private):** East **Guides' Stair & Sinter-Flue Boiler Ducts**, **Mezzanine Sinter-Kang Dormitory & Tea Loft**, **Boot-Cobbler & Harness Repair Loft**, **Subterranean Lava-Tube Training Tunnel**, **Cinder-Viper Apothecary**, and the **Lakeside Night-Postern** descending to Lake Erehwon. They visibly cross at the iron **Choke-Gauge Arch** (`3.5 × 3.2 m`), the brass **Tally-Chute** dropping from the Mezzanine Cartography Gallery onto the Tally Hall desk, and the barred drainage grate in the Forecourt floor looking straight down into the dark Basalt Tunnel below.

4. **Three Layers of Time:**
   - **Old Caravan-House Core:** Heavy battered black-basalt retaining vaults anchored into the lake bluff, surviving from the early Twins-Pass guild charters.
   - **Prosperous Xanadu Charter Era:** Pomegranate-madder plaster, turquoise *kashi* friezes, saffron step-frets, carved juniper colonnades, and the paired monumental **Badgir Wind-Catcher Towers** echoing *Al-Qaranān* (Elder Ember Horn & Younger Rime Horn).
   - **Living Present (Hard-Used & Slightly Dangerous):** Scuffed glyptodont-scute rubbing plates along the beast ramp, hundreds of darkened juniper tallies hung on iron rods, sulfur-yellow tarred felt awnings (`twohorns_tarred_felt`), a **hidden Black Ninth silk knot** tied to one unclaimed winter tally (canon: `15%` of Black Ninth ronin are disowned Two Horns cadets who still honour a guide's tally!), and the kept-secret **False-Tally Counterweight Trapdoor** in the training tunnel.

5. **Visual & Cultural Laws:**
   - **Palette (directly from `xanadu/two-horns-brocade`):** Charcoal-basalt (`#282a30`), pomegranate-madder (`#7c2624`), frost-cream (`#ece8dc`), turquoise glaze (`#28a4a8`), sulfur-cairn saffron (`#e0a030`), tarred slate felt (`#30353b`), smoked juniper timber, and burnished bronze/brass.
   - **Emblems & Script:** Zero English signage! Swept annulated ibex horns flanking a V-notched split juniper tally stick (`twohorns` crest); canonical Xanadui script & Four-Tongue trade notice boards (`Xanadu_ExpatFactorCompoundGate` grammar).
   - **Lighting Law:** Crisp mountain-air daylight pouring vertically down the twin *badgir* shafts onto dark basalt floors; warm amber sulfur-cresset braziers (`twohorns_sulfur_cresset_stove`) in working halls; cool pale-turquoise reflected lake-glare in the north bluff rooms; near-total volcanic dark with faint golden sulfide-lichen bioluminescence (`Chrysothrix vulkanus`) in the subterranean Lava-Tube Mockup.

6. **One Object Met Three Times (plus Silent Storytelling Devices):**
   - **The Split Juniper Tally Stick (`car_two_horns_split_tally`):**
     1. Freshly notched and split with a brass mallet at the **South Gatehouse Weighbridge**.
     2. Hung by the hundreds on the Great Hall's **Wall of Unclaimed Counterfoils** — silent rows of half-sticks whose matching halves never came back over the Twins; **one out-of-order tally** (`#114`, mid-row, within reach) has a **black violet-edged silk knot** tied around its wax bulla (a Black Ninth cadet's mark!).
     3. A **counterfeit-notched tally** lying beside the basalt counterweight lever of the **False-Tally Blister-Crust Trap** inside the subterranean Dark-Tube Mockup — explaining what happens to caravan masters who try to stiff a guide!
   - **Additional Silent Devices (`stories.md`):**
     - **A Story by Measure:** Five iron-shod pass-staves racked by height in the Guides' Loft, each worn glossy at a different hand-height — the shortest has an iron *Guide's Needle* piton lashed to its butt.
     - **A Worn Way Beside an Unworn One:** Two parallel lanes down the Grand Ramp — the west side deeply grooved by `450 kg` glyptodont claws and wagon iron, the east side swept frost-cream travertine reserved for the Grand Pass-Master's procession.
     - **The Staff's Own Place:** The **Guides' Sinter-Tea Loft** behind a slatted juniper screen on the Mezzanine — warm flue-heated benches, hanging snow-goggles, half-mended Crag-Tur boots, and a whistling copper snow-kettle.

7. **Visitor Voice (Who Speaks the `[E]` Notes):**
   > **A Senior Clearing Clerk sent down from the Strongbow Gate House (`horns.strongbow`)** to reconcile why eleven winter Twins tallies were cashed in Erewhon without matching Strongbow counterfoils. Brings in `[I]` bag: a **Strongbow Half-Tally (`#114-A`)**, a **Qud-to-Talent Touchstone**, and a **Sulfur-Lichen Test Vial**. Dry, mountain-bred, intolerant of lowland softness, quietly proud of the Brotherhood's word, and deeply uneasy when recognizing a former Strongbow cadet's knotwork on a tally.

---

## 3. Eight-Zone Spatial Sequence, Section Stack & Light Script

| # | Zone | Local Y (m) / Ceiling | Light Idea | Soundscape | One Image & Primary Action |
|---|---|---|---|---|---|
| I | `gate_court` — **Split-Horn Gatehouse & Muster Cloister** | `+3.6 m` / `3.8 m` (compressed portal) & open court | Crisp Erewhon midday sun cut by striped sulfur-yellow & slate tarred awnings; warm amber brazier under arcade | Street bustle from Fondaco Ave, snapping felt banners, dry tally clicks | Battered basalt-and-celadon gate, Four-Tongue Mercenary Notice Board, sulfur-cresset tea brazier, `CharteredFondacoStele`. **Ring the Caravan Arrival Gong / Stamp a Waybill `[E]`.** |
| II | `corral` — **Glyptodont & Basalt-Mule Yard + Tack Armory** | `0.0 m` / open court & `4.8 m` timber shed | Dappled sun through high timber louver slats over wet-washed basalt stalls; warm forge-lamp in harness loft | Heavy glyptodont breathing, mule hooves, leather creak, iron buckets | Opens west onto `Caravan Cross -735`: 2 rigged pack-glyptodont stalls (`Slot_Tack_TwoHorns`), `3.5×3.2 m` iron **Choke-Gauge Arch**, alkali hoof-boot bench. **Run the Choke-Gauge Load Check `[E]`.** |
| III | `tally_hall` — **Great Split-Tally Hall & Clearinghouse** | `0.0 m` / **`14.8 m`** (`3.89×` release!) | Twin high shafts of cool daylight plunging from paired *badgir* towers onto dark basalt & crimson brocade; warm green-shaded desk lamps at clearing booths | Echoing coin scales, brass weighbridge clank, rustle of hanging tallies | Towering two-horns-brocade hall: central **Brass Weighbridge `[E]`**, dual **`qud` ↔ `Talent` Exchange Desk `[E]`**, **Wall of 1,200 Unclaimed Tallies `[E]`**, and **Split-Tally Cleaver Block `[E]`**. |
| IV | `undercroft` — **Basalt Dark-Tube Mockup & Choke Vault** | `-4.0 m` / `3.2 m` rough volcanic barrel | Near-darkness lit ONLY by faint golden `Chrysothrix` sulfide-lichen streaks on basalt ribs + one swinging miner's oil lantern | Muffled street silence, distant lake-wave thump against cliff, slow water drip | 1:1 subterranean replica of a Route A drained lava-tube (`3.5 × 3.2 m` gauge!) where novices learn to smell bad gas & spot counterfeit marks; **False-Tally Counterweight Trapdoor `[E]`**. |
| V | `apothecary` — **Cinder-Viper Apothecary, Sinter-Boiler & Night Postern** | `-4.0 m` / `3.4 m` vaulted stone | Deep amber coal-boiler firebox glow + cold blue-turquoise lake glare pouring through north cliff embrasure | Boiler hiss, glass phials clinking, wind off Lake Erehwon | Serves the heated *kang* flues above! Terrariums & milking jars of *Vipera fumarola* anti-coagulant, coal furnace **Flue Damper Lever `[E]`**, and locked **Lakeside Night-Postern `[E]`**. |
| VI | `guides_loft` — **Guides' Sinter-Kang Dormitory & Tea Loft** | `+5.6 m` / `3.8 m` smoked juniper | Warm low orange hearth-flue glow on raised travertine *sinter-kang* beds; narrow raking clerestory light on cobbler's bench | Crackling wood kettle, soft boots on felt rugs, murmured pass gossip | Staff's own world: 6 `twohorns_sinter_steam_kang` heated beds, hanging moonglass goggles, Crag-Tur boot bench, **Whistling Copper Snow-Kettle `[E]`**, and private **Tea Loft** behind juniper screen. |
| VII | `cartography` — **Shifting-Pass Cartography Balcony** | `+5.6 m` / `4.4 m` open onto Tally Hall | Raking high side-light from east lancets across hanging slate relief panels + brass pin-lamps | Chalk scratching on slate, brass message-chute clatter | Overlooks the Great Tally Hall! Weekly updated slate maps of Route A lava tubes & Route B's Five Steaming Stones; **Route-Status Pin Board `[E]`** & **Brass Tally-Chute `[E]`** (drops capsules straight to Hall desk!). |
| VIII | `sanctuary` — **Grand Pass-Master's Twins Chamber & *Badgir* Roof** | `+10.2 m` / `4.2 m` & `+14.8 m` open roof | Dramatic north panoramic window flooding obsidian Twins model with silver lake light; warm gilt brazier behind throne; 360° golden sky on roof | High highland wind humming through *badgir* louvers, distant city bells | Sovereign chamber of *Grand Dalīl al-Qaranayn*: **5 m Basalt & Quartz Model of *Al-Qaranān* `[E]`** (toggles Route A/B lantern markers), Great Caravan Charter Chest, and **Twin *Badgir* Signal Horns `[E]`** on roof! |

---

## 4. Step 1 Arithmetic Gates (`audit_plan.py`)

| Check | Target / Formula | Value | Status |
|---|---|---|---|
| Erewhon D7 Parcel Fit | `X ∈ [-735, -667]`, `Z ∈ [-48, +44]` | `68.0 m × 92.0 m` (`6,256 m²`) | Exact fit inside D7 (after `addKeepRect`) |
| Lowest Floor vs. Lake Erehwon | `y = -4.0 m` local = `+6.5 m` abs | `+6.5 m > 0.0 m` lake surface | Dry cliff-cut undercroft |
| Structural Slab Thicknesses | `-4.0→0.0`, `0.0→+5.6`, `+5.6→+10.2`, `+10.2→+14.8` | `0.60 m`, `0.45 m`, `0.45 m`, `0.40 m` | All `>= 0.40 m` |
| Stair Ergonomics (5 stairs) | Riser `15.3–16.4 cm`, tread `28 cm`, width `1.6–2.0 m` | `22 / 25 / 36 / 28 / 30` risers | All `<= 16.5 cm` riser |
| Beast Ramp Grade | `+3.6 m → 0.0 m` over `25.5 m` run, width `4.2 m` | `14.1%` ribbed stone ramp | Clear for `450 kg` pack-glyptodonts |
| Compress → Release Ratio | Gatehouse (`3.8 m`) → Great Tally Hall (`14.8 m`) | **`3.89×`** | Dramatic cathedral release |
| Route A Choke-Gauge Exactness | Iron gauge arch in Corral & Dark-Tube Mockup | `3.50 m W × 3.20 m H` | Matches `biomes/twins/PLAN.md` |
| GI Bounce Budget | Max active lamps per zone + visible neighbors | `<= 28 / 32` | Clean margin under 32-lamp cap |

---

## 5. Interactive Gadgets, Cross-Zone Linkages & `[E]/[Alt]/[Ctrl]/[I]` Contract

16 bespoke physical-verb gadgets (each with custom audio synthesis & moving geometry):
1. **South Gate Arrival Gong (`gate_court`)** — rings bronze chime; triggers idle porter to turn toward gate.
2. **Mercenary & Caravan Notice Board (`gate_court`)** — Four-Tongue dispatch board listing Strongbow/Qiblai `MC-02`/`MC-03` contracts & Great Caravan dates.
3. **Choke-Gauge Test Cart (`corral`)** — `[E]` rolls a loaded pack-frame under the `3.5×3.2 m` iron arch; scrapes a bell if top-crate exceeds Route A height!
4. **Glyptodont Carapace Brush & Hoof-Boot Bench (`corral`)** — inspects shell health (callback to Erewhon quest hook *The Shell-Backed Caravan*!).
5. **Great Brass Weighbridge (`tally_hall`)** — `[E]` balances `10 kg` *Ṣalṭ al-Bān* salt-bars against a cargo crate; shifts dial needle.
6. **Split-Tally Cleaver Block (`tally_hall`)** — `[E]` splits a juniper stick into stock & counterfoil and places a fresh **Erewhon Tally Counterfoil** into `[I]` bag!
7. **Bimetallic `qud` ↔ `Talent` Exchange Scales (`tally_hall`)** — live TradeWindow selling travel gear, snow-goggles, alkali boots, `date_dragonblood_fardel`, salt-bars, and buying/exchanging foreign coin (`1 Talent = 20 quds`, `3%` house margin!).
8. **Wall of 1,200 Unclaimed Tallies (`tally_hall`)** — inspecting `#114` matches the visitor's Strongbow half-tally (`#114-A`) AND reveals the **Black Ninth silk knot**, unlocking the lakeside postern clue!
9. **False-Tally Counterweight Lever (`undercroft`)** — `[E]` drops the hollow *pāhoehoe* blister-crust mockup floor `0.6 m` into a lit warning pit with a basalt clatter (demonstrating *Bi'r al-Naḥs*!).
10. **Sulfur-Lichen Gas Lamp Test (`undercroft`)** — holding visitor's lichen vial near the vent shifts its glow from sweet gold to warning blue-violet.
11. **Sinter-Boiler Flue Damper (`apothecary` → CROSS-ZONE LINK #1 to `guides_loft`)** — opening the boiler damper raises firebox glow in Zone V AND visibly turns on warm rising steam & ember glow beneath the `twohorns_sinter_steam_kang` beds on the Mezzanine two floors above!
12. **Cinder-Viper Anti-Coagulant Alembic (`apothecary`)** — brews a takeable **Cinder-Viper Balm** phial into `[I]`.
13. **Guides' Copper Snow-Kettle (`guides_loft`)** — pours steaming juniper-and-apricot pass tea (restorative toast & steam plume).
14. **Brass Tally-Chute (`cartography` → CROSS-ZONE LINK #2 to `tally_hall`)** — `[E]` drops an updated Route A/B clearance brass cylinder down a visible diagonal chute; it lands with a loud bell-clack in the **Great Tally Hall Catch-Basket** below!
15. **5 m Basalt & Quartz Twins Relief Model (`sanctuary`)** — `[E]` slides brass route-pins between **Route A (*Darb al-Anfāq* Dark Tubes)** and **Route B (*Darb al-Manāwir* Five Steaming Stones)**, illuminating the five geothermal oasis lamps or the Hall of the Tally-Marks!
16. **Twin *Badgir* Brass Signal Horns (`sanctuary` roof)** — `[E]` blows a deep resonant double-horn blast echoing across Lake Erehwon (audible down in the courtyard; recalls yard guides to look skyward!).

---

## 6. Seven-Day `KMover` Simulation & Subfaction Economy

- **Population (`54` citizens, `KSimNames` Xanadui + Catch caravaneers):**
  - **`28` Sworn Brotherhood (`two_horns` subfaction inside `xanadu`):** `1` Grand Pass-Master (`hero_dalil_two_horns`), `4` Senior Factors & Clearing Clerks (`twohorns_factor`), `10` Twins Pass-Masters (`two_horns_guide`), `8` Glyptodont & Mule Drovers (`house_two_horns`), `3` Cobblers/Apothecary/Stokers, `2` Gate Wardens.
  - **`26` Outsiders:** Visiting caravan masters (Iziz, Dasri, Yuni, Dalab envoys from adjacent D7 embassies), mercenary brokers, Rare Deviser & Golden Tears factors checking rates (standing visibly stiffly apart!), and Erewhon merchants clearing `qud`/`Talent` drafts.
- **Economy (`KMoney`):** `two_horns_treasury` collects **`3%` trunk-road & Great Caravan margin** + **`4%` Twins split-tally clearing** (`xan-tune.js:345-351`), paying guide wages (half upfront, half upon counterfoil match!), feed for glyptodonts/mules, and coal for the sinter-kangs.
- **7-Day Schedule (`Sanḍē`–`Sa'arḍē`):**
  - **Manḍē:** Great Caravan & Catch trunk ledgers reconciled; bimetallic `qud`/`Talent` clearing queues pack the Great Tally Hall (`09:00–14:00`).
  - **Ṭyūsḍē:** **Choke-Gauge & Dark-Tube Drill (`10:00–13:00`)** — junior guides practice packing mules through the `3.5×3.2 m` iron arch and inspecting the subterranean basalt mockup.
  - **Vensḍē:** **Cross-House Rate Parley (`14:00–16:00`)** — one Golden Tears factor and one Rare Devisers clerk walk in from Fondaco Ave to settle joint-expedition freight rates in the Muster Cloister.
  - **Tarsḍē:** **Pass-Master's Weekly Route Council (`13:00–16:30`)** — `hero_dalil_two_horns` & 6 senior Pass-Masters ascend to the Twins Relief Sanctuary to pin newly reported lava-tube collapses & boiling springs, then send updated clearances down the **Brass Tally-Chute**!
  - **Firaiḍē:** **Split-Tally Outbound Muster (`08:30–11:30`)** — outbound Strongbow/Great Caravan drovers split fresh juniper tallies at the Cleaver Block, hitch glyptodonts in the Corral, and file out west onto `Caravan Cross -735`.
  - **Sa'arḍē:** **Grand Bazaar Exchange & Tea-Court Evening** — peak outsider traffic + guides off-duty around the sizzling `twohorns_sulfur_cresset_stove` and Mezzanine Tea Loft.
  - **Sanḍē:** Quiet maintenance, **Unclaimed Tally Vigil** (senior factor checks the silent wall), and at **`21:30`** a hooded figure slips through the **Lakeside Night-Postern** to leave a Black Ninth tally-debt pouch!

---

## 7. Asset Reuse, Open-World Integration & Verification Gates

- **Reused Canon Assets:** `xanadu/two-horns-brocade` texture, `twohorns` crest, `twohorns_tarred_felt`, `twohorns_sinter_steam_kang`, `twohorns_split_tally_archive_rack`, `twohorns_sulfur_cresset_stove`, `Xanadu_ExpatFactorCompoundGate`, `Twins_ChokeGaugeAndValePortal`, `car_two_horns_split_tally`, `xg_twohorns_badge_tally`, `twins_glyptodont_goad`, `date_dragonblood_fardel`, rigged `pack-glyptodont` (`Slot_Tack_TwoHorns`), `strongbow_basalt_mule`, and all 4 1K PBR character tiers (`house_two_horns`, `twohorns_factor`, `two_horns_guide`, `hero_dalil_two_horns`).
- **Companion Open-World Fixes (Phase 2):**
  1. Add `addKeepRect(-736, -48, -666, 44)` in `settlements/xanadu/world/lay_erehwon_city.js` and mount the revamped HQ cleanly at `(-701, 10.5, -2)`.
  2. Replace the `hl_rus_mercenary_bourse` stand-in at **Strongbow** (`sb_arcology.gd:501`) and **Qiblai** (`qb_city.gd:122`, `lay_town.js`) with the already-built native **`xa_hall_bourse`** (`godot/data/buildings/civic-trade`) so all Two Horns Muster Courts look authentically Xanadui!
- **Verification Gates (`grand-interiors` Steps 1–12):**
  - `python3 godot/two_horns/tools/audit_plan.py` (`0` failures)
  - `two_horns_plan_test.gd` (`0` faults), `two_horns_sim_test.gd` (0 `KMover` catchups across 7.5 days, 0 `KMoney` errors, Tally-Chute & Sunday night postern events verified), `two_horns_walk_test.gd` (100% room flood across all 5 vertical levels, `leaks=0`, all `[E]` prompts reachable, `look_audit: holes=0, backs=0, insides=0`), `coplanar.py --min=0.50` (`0` visible Z-fighting pairs), `draw_plan.py` longitudinal hillside section cut, fresh-agent critique -> Second Draft -> final sign-check.

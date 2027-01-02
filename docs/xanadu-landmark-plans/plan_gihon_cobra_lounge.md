# The Cobra Lounge (*Kūbrā-Khāna*) — Citadel-Level Hero Plan
### *Gihon's Intimate Emerald-Lacquer & Bronze Cabaret Lounge, Miniature-Art & Fire-Opal Gallery, Late-Night Music Well & Whispering Mint-Town Salon* (`godot/gihon_cobra_lounge.tscn`)

A standalone, walkable Godot 4.7.2 jewel-box urban cabaret engineered to **Citadel (`godot/citadel.tscn`) & The Black Ninth (`godot/black_ninth.tscn`)** gold standard — a **smaller, sleeker, sultry mint-city sibling** of Erewhon's *Gallery Cabaret*, pinned to a verified central crossroads in **latest `main` (`e596a04e3`) Gihon (`godot/data/lower-lake-survey/gihon-laid.json`, `xa_gihon_mount.gd`)**. Built on the main avenue linking Gihon's Lower Lake Harbour to the walled **Forbidden City & Imperial Mint (`(401, 1146)`)**, *The Cobra Lounge* wraps **gold-and-opal miniature galleries**, a **sunken serpentine-bronze music & intimate `-se` wit-duel stage**, a **curved hammered-gold cordial & dining bar**, **velvet-curtained whisper booths**, and a **`-3.2 m` Assayers' Vault Cellar** into a dense, atmospheric **`36 × 42 m`** gem where **Mint Assessors**, **Golden Tears Factors**, **Garrison Officers**, **White/Violet Order couriers**, and **Lower Lake bullion merchants** trade music, satire, spiced cordials, and dangerous secrets after dusk.

> **CRITICAL CANON, ARCHITECTURAL & SIGNAGE LAWS (`settlements/gihon/PLAN.md`, `LORE.md:594-675`, `godot/gihon_mint/`):**
> - **Gihon Canon Palette:** *"Both gold and opals, along with the rich produce of the land, flow through it"* (`gihon/PLAN.md`) — deep **obsidian-and-emerald lacquer**, **verdigris cobra-scale bronze**, **burnished qud-gold brass**, **iridescent fire-opal & lapis inlay**, warm cream plaster, and deep ruby-velvet drapes (`0` `#ffffff`).
> - **Scale Discipline (Intimate Jewel-Box):** Intentionally more compact and intimate than Erewhon's `52 × 54 m` Gallery Cabaret — **`36.0 × 42.0 m` (`1,512 m²`)** with low-lit acoustic intimacy, tight dramatic sightlines (`<= 12 m` from every velvet booth to the stage!), and rich miniature-scale craftsmanship!
> - **Zero-English-in-3D Law:** Carved coiled-serpent bronze medallions, fire-opal inlay motifs, and **Xanadui syllabary brass plaques** only in 3D; zero English 3D text.

---

## 1. Verified Central Site in Latest `main` Gihon (`gihon-laid.json`)

- **Pinned Parcel:** Center **`(-10.0, 750.0)`**, footprint **`36.0 m E–W × 42.0 m N–S`** (`x ∈ [-28, +8], z ∈ [729, 771]`), displacing ONLY `gh.town.85` (`xa_rich_a`, `(-9.9, 765.1)`, `26 × 30 m`) and `gh.town.54` (`xa_house_turk_b`, `(-8.7, 736.4)`, `20 × 18 m`) in the beating heart of Gihon (`city centre (0, 700)`).
- **Urban Neighbors:** Directly across the square from Gihon's **Grand Bathhouse (`gh.town.13 xa_bath`, `(-63.7, 696.0)`)**, flanked by central bazaar shops (`gh.town.18`, `gh.town.22`) and `gh.town.56 xa_teahouse (46.3, 734.2)`, `~450 m` along the main arterial road from the **Forbidden City & Sultan's Mint (`(401, 1146)`)**!
- **Open-World Mount:** Trims `gh.town.85` + `gh.town.54` in `xa_gihon_mount.gd` with zero overlap on ways, harbour moats, or Forbidden City walls.

---

## 2. Ten-Point `grand-interiors` Architectural Summary & 6-Zone Spatial Plan

- **One-Sentence Thesis:** *An intimate two-storey emerald-lacquer, verdigris-bronze, and fire-opal cabaret-lounge in central Gihon where velvet shadow booths, goldsmith miniature galleries, sultry late-night kamancheh and santur trios, razor-edged `-se` satire bouts, and hammered-gold spiced cordials lure off-duty Mint Assayers, Garrison Captains, and Golden Tears factors out of the Forbidden City.*
- **Movement Spine:** Step off Gihon's lamp-lit central avenue beneath the **Coiled-Bronze Cobra Canopy (`Z1`)** -> pass through the **Jewel-Lit Miniature Painting & Fire-Opal Sculpture Gallery (`Z2`)** -> descend 3 broad marble steps into the **Sunken Serpentine Music Well & Intimate `-se` Verse Stage (`Z3`)** ringed by tiered velvet dining alcoves and the **Curved Hammered-Gold Cordial & Supper Bar (`Z4`)** -> climb the spiral brass-railed stair to the **Mezzanine Velvet Whisper Boxes & Patron's Salon (`Z5`, `+4.4 m`)** overlooking the stage -> slip behind the wine-rack pantry stair down into the **`-3.2 m` Mint-Assayer & Golden Tears Tasting Cellar (`Z6`)**!

| Zone # | Zone ID & Name | Local Footprint (`x, z` m) | Elev (`y` m) | Ceiling / Height | Key Rooms (24 total) | Lighting Law |
|---|---|---|---|---|---|---|
| **Z1** | `cl_cobra_vestibule` — Coiled-Bronze Canopy, Velvet Foyer & Coat-Room | `x ∈ [-18, +18], z ∈ [+13, +21]` | `0.0` | `4.8 m` | Lantern-lit Bronze Cobra Portal, Velvet Cloak & Token Desk, Guarded Street Alcove | Warm emerald-tinted glass street lamps + crimson foyer lantern |
| **Z2** | `cl_opal_gallery` — Miniature Painting & Fire-Opal Sculpture Gallery | `x ∈ [-18, -6], z ∈ [-15, +13]` | `0.0` | `4.6 m` coffered | **10 Illuminated Goldsmith Miniature Canvases**, **4 Pedestal Fire-Opal & Bronze Sculptures** (Meshy!), Curator's Appraisal Desk | Focused low-glare warm museum pin-spots against matte dark-emerald plaster |
| **Z3** | `cl_music_well` — Sunken Serpentine Music Well & `-se` Wit Stage | `x ∈ [-8, +10], z ∈ [-12, +11]` | `-0.6` / `+0.4` stage | `9.8 m` scalloped dome | **Coiled-Bronze Framed Thrust Stage (`+0.4 m`)**, **Single-Rival & Pair `-se` Satire Mic-Stand/Daises**, Trio Musicians' Alcove (*Kamancheh*, *Santur*, *Tombak*), 2-Tier Semicircular Velvet Supper Banquettes | Theatrical warm-amber stage pool + glowing fire-opal dome rim + tabletop brass candle domes |
| **Z4** | `cl_gold_bar_dining` — Hammered-Gold Cordial Bar & Supper Alcoves | `x ∈ [+8, +18], z ∈ [-15, +13]` | `0.0` | `4.4 m` | **Curved Hammered-Gold Spirits & Cordial Bar** (Gihon Mint Bitter, Spiced Cacao Liqueur, Pomegranate Wine, Viridian Tea), Open Ember Grill Pass, Chalk Wit-Wager Board | Backlit amber & emerald glass bottle tiers + glittering hammered-gold bar sheen |
| **Z5** | `cl_whisper_mezzanine` — Mezzanine Velvet Whisper Boxes & Patron Balcony | `U-ring x ∈ [-16, +16], z ∈ [-16, +16]` | `+4.4` | `4.2 m` timber | **4 Curtained Private Velvet Whisper Boxes** (each with acoustic lattice & table-bell!), **The Factor's Corner Salon** (overlooking stage & avenue), Upper Art Print Ring, Intimate Rear Terrace overlooking Gihon's rooftops | Moody crimson-emerald velvet shadow contrasting bright stage glow below |
| **Z6** | `cl_assayer_cellar` — `-3.2 m` Vintage Cordial Cellar, Kitchen & Smuggler Booth | `x ∈ [-14, +14], z ∈ [-14, +14]` | `-3.2` | `3.0 m` brick vaults | Aged Cordial & Cider Barrel Vault, Copper Tasting Alembic, Compact Show-Kitchen & Dumbwaiter, **Back-Room Velvet Assay Table** (hidden fire-opal loupe & blank qud-assay slip!) | Intimate amber vault sconces + emerald backlit bottle racks |

---

## 3. Meshy Art & Hero Props (Reused + 3 Compact New Sculptures = ~90 Credits)
- **Reused (`0` cr):** `meshy_xanadu_grand_dulcimer`, `meshy_xanadu_copper_samovar`, `meshy_xanadu_copper_alembic`, `meshy_xanadu_fifth_assay_scale` (hidden in cellar!), `meshy_xanadu_incense_brazier`, `meshy_xanadu_bullion_coffer`.
- **3 New Meshy Centerpieces (`90` cr):** (1) `meshy_cobra_bronze_sculpture` (`h=1.90 m`, art-nouveau coiled bronze & fire-opal cobra rearing over a gilded lotus pedestal in `Z2`/`Z3`), (2) `meshy_cobra_opal_bust` (`h=1.10 m`, carved dark-emerald & gold gilded vocalist bust), (3) `meshy_cobra_cordial_fountain` (`h=1.05 m`, serpentine hammered-brass backbar cordial dispenser). Plus 4 compact Meshy `gpt-image-2` jewel-toned miniature canvases (`36` cr)!

---

## 4. Gameplay, 48-NPC Sim (`KratorSimCrowd` + `KMover`) & Opt-In Role Flags
- **16 Physical-Verb Gadgets & 3 Cross-Zone Links:** Playable **Intimate `-se` Satire Poetry Duel (`Z3`)**, **Live Cordial Tasting & Fine Supper (`Z4`, `KMoney`/`KInventory`)**, **4-Mood Trio Music Selector (`Z3`)**, **Miniature Art & Fire-Opal Auction Bidding (`Z2`)**, **Velvet Box Acoustic Curtain & Service Bell (`Z5` -> `Z4` dumbwaiter)**, **Cellar Fire-Opal Loupe & Unstamped Assay Slip (`Z6` -> `Z5` Factor's Corner)**.
- **48 Embodied MPFB2 Citizens:** **Lounge Proprietress (*Nāgīn-Bānū*)** (`xanadu:hero_cobra_proprietress` — emerald-velvet & gold-scale salon gown + opal drop diadem!), **3 Trio Musicians**, **3 Resident `-se` Satirists**, **Sommelier, Chefs & Waitstaff (`10`)**, **Off-Duty Mint Assessors (`6`)**, **Golden Tears Clerks & Escorts (`6`, incl. occasional evening visit by `hero_golden_tears_chief_factor`!)**, **Violet/White Order Couriers (`4`)**, **Gihon Bullion Merchants & Garrison Officers (`15`)**.
- **Opt-In Role Flags (`core/quest/roles/gihon-cobra-lounge.json`):** Defaults strictly to generic stranger (`flags = {}` — full public music, dining, gallery & open poetry duels); private Whisper Box access (`cobra.whisper_box_parley` via `standing.golden_tears_trusted` OR `quest.gihon_mint_audit` OR `event.cobra_assay_slip_matched`) and Back-Cellar Opal Appraisal (`cobra.cellar_opal_broker` via `standing.gihon_merchants_ally` OR `origin.xanadu_goldsmith`) strictly gated with polite generic fallbacks.
- **Verification Bar:** All 5 gates (`audit_plan.py`, `plan_test`, `sim_test` 48/48 MPFB2 + `0` `KMover` catchups + `KQuestFlags` neg/pos, `walk_test` 100% flooded + `LookAudit 0/0/0`, `coplanar.py = 0`) + Fresh Blind Critic **`VERDICT: PASS`** (`>= 8.5` all 3, `0` P0s) against Citadel & Black Ninth.

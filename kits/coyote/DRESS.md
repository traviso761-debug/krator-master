# Coyote Men Dress & Wardrobe Specification (`kits/coyote/DRESS.md`)

Canonical dress, anatomical clearance, dye-chemistry, metalwork, and religious feather-sumptuary specification for **the Coyote Men** (`coyote_men` in `core/charactermodels/data/peoples.json`; building & settlement culture `coyote` in `kits/coyote/`). Authored per `kits/coyote/PLAN.md` (§1, §8, §11, §12), `core/simulation/PROPOSAL-COYOTE-OUTLANDS.md` (§2.1), and `core/charactermodels/tools/garments/cultures/coyote_men.py`.

---

## 1. Therian Morphology & Mandatory Rig / Clearance Laws (`2.0 m` Digitigrade Canids)

Coyote Men are upright, brush-furred, digitigrade canid-humanoid therians native to the Tiers, the Outland Gate, the North/South Outlands basins, and the Great Chasm bench (`CY.SCALE = 1.0`). Every garment, armor piece, and headgear asset MUST obey five anatomical contracts on `mpfb_male` and `mpfb_female`:

1. **`2.0 m` Erect-Pinnae Stature & Ear-Notched Headgear (`mod_head_coyote`)**:
   - Crown height stands at human baseline (`1.65–1.80 m`), while upright vascularized coyote pinnae reach **`2.00 m` clear** (matching `kits/coyote`'s `CY.DOOR_H = 2.0 m` twin-stepped architectural **ear doors**, `cyEarDoor`).
   - Every `slot: "head"` piece (`sunbrim`, `fillet`, `fog_hood`, `casquetel`, `singer_mitre`, `warleader_crown`) MUST set:
     - `fits_beast: true`
     - `covers_face: false` (open canid muzzle/snout and jaw clearance; never human face-plates or oral-cavity-intersecting visors)
     - `covers_hair: true`
   - All head shells, brims, hoods, and bronze casquetels MUST be raycast outside both `base.glb` and `mod_head_coyote.glb` with **deep bilateral ear notches / pinnae cutouts** so upright coyote ears pass cleanly without clipping in `Idle`, `Walk`, or `Turn`.

2. **Hock-Free Lower-Leg Wraps, Anklets & Canyon Greaves (`mod_legs_coyote`)**:
   - Coyote Men walk and trot on elastic-tendon digitigrade hindlegs (`CY.RUNG = 0.30 m` ladder spacing; `1.35×` overland courier trot).
   - **Hock-free law**: All lower-limb wraps, rawhide shin-guards, and bronze-shod greaves (`slot: "feet"` / shin bands) MUST terminate cleanly **above or clear of the elevated tarsal hock joint** and leave the digitigrade paws and claws open to the ground (`paw-open stirrups`, `hides <= 40`).
   - Full enclosed human boots, heel-cups, or rigid ankle-locking sabatons are strictly forbidden.

3. **Sacral Tail Port & Open-Seat Split Kilts (`mod_tail_coyote`)**:
   - Digitigrade rigs strip `legged: true` human trousers at runtime. All `slot: "legs"` garments use `legged: false` (`loose: true`, `fits_beast: true`) Diné/Mesoamerican wrap-kilts, split kilts (`arc = [0.26π, 1.74π]`), or buckskin breechclouts.
   - Belts and back-aprons arch upward over the sacrum to leave an unobstructed **`~95°` rear sacral port** so the brush tail (`mod_tail_coyote`) swings freely without cloth intersection.

4. **Pelage Preservation & `open_torso` Harnesses (`coat: "coyote"`)**:
   - Tawny-ochre, desert-buff, and steppe-grey brush pelage (`coat: "coyote"`) insulates down to `-15 °C` while shedding canyon heat via panting and pinnae vascularization.
   - Bare-chested runner harnesses, canyon serapes, and bone-plaque wraps (`tong_sunrise_antelope_runner`, `si_sunset_canyon_tracker`, `mesa_potter_mason`) MUST set `open_torso: true` and omit `"Human.nipple"` from `hide_parts` so chest pelage remains intact with zero skin/fur holes.
   - Closed tunics, quilted agave *ichcahuipilli*, and bronze scale cuirasses stay single-wall (`Rule A`) with `role: "band"` collars/gorgets.

5. **Two-Surface Dorsal Packs (`slot: "back"`)**:
   - Quivers, ostrich-plume bustles, loom-batten slings, and ore hods mount onto a contoured two-surface `_dorsal_pad` (`+12 mm` inner skin clearance, `+52–55 mm` outer mounting face, `no_conform: true`), clearing both scapular fur and the sacral tail root below.

---

## 2. Five-Nation Textile, Kilim & Dye System

Coyote textiles combine **goat and mountain-sheep wool** (`cy_fold`), **spun agave & desert cotton** (`#C8BE9E` / `#DDD6C6`), and **smoke-tanned pronghorn buckskin / brine-cured rawhide** (`cy_dyehouse`, `cy_loom_house`). Patterned flat-weave **kilims** (`patterns/coyote/kilim`) carry stepped canyon-bench frets and geometric **Hum** pitch-contour bands (`cyContour` — continuous rising/falling melody lines ending in a rising-falling howl sweep; zero alphabet letters).

| Nation (`tribe` tag) | Hum Name & Gloss | Ecological Home | Signature Dye & Kilim Palette | Primary Garment Silhouette |
|---|---|---|---|---|
| **Sunrise Herders** (`sunrise`) | ***Tōng-Hau*** (*East-Gate Hounds*) | N Outlands & NE Tiers (`BSk` / `Cfa` plains, `69` transhumant tipi bands) | **Saffron-lichen** (`circlelichen` / Outlands steppe saffron-yellow & warm weld-ochre) with cochineal-crimson & chalk-bone step-frets | Open-chest pronghorn runner harnesses, saffron-lichen sashes, goat-hair bedding cloaks, buckskin breechclouts, ostrich-plume rider bustles |
| **Sunset Herders** (`sunset`) | ***Sī-Hau*** (*West-Pass Hounds*) | S Outlands, Plume Pocket & SW Tiers | **Purple-murex / orchil** (`orchil` highland lichen violet-purple & imported Bay/alecap murex-purple) paired with canyon red-ochre (`#9E3324`) and deep canyon indigo | Diagonal canyon serapes & wool kilim wraps in purple-orchil and red-ochre, fringed split-kilts, gourd canteens, cartridge bandoliers on border scouts |
| **Valley Coyotes** (`valley`) | ***Hām-Hau*** (*River Hounds*) | Çatalhöyük-style mud-brick tells (`Gate Tarn Mires`, `Coyote Salt Works`, N Outlands tells) | Undyed cream/grey goat wool & bleached desert cotton bordered with **saffron-lichen** (commoners) or **purple-orchil/murex** (headmen & elders) | Diné-inspired woven kilim ponchos and short shoulder capes fastened with cast bronze pins, wrap-kilts, `cyContour` incised bone plaques |
| **Peak Coyotes** (`peak`) | ***Kām-Hau*** (*Copper-Gold Hounds*) | S Outlands Gem Hills, Mesa Verde cliff alcoves, `The Sill (Sam-Lok)` | Soot-darkened rawhide (`#14100D`), verdigris/malachite green, turquoise blue-green, undyed felt | Heavy leather/rawhide mining aprons & bronze-studded delver jerkins, ear-notched fog-wall hoods against acid mist, over-the-knee shin wraps leaving the hock bare |
| **Tierhounds** (`tier`) | ***Lōk-Hau*** (*Step-Bench Hounds*) | `Coyote Canyon` capital, `Coyote Lake`, `Howl`, `The Gate` | Full royal & civic kilim spectrum: saffron-lichen, purple-orchil/murex official mantles, cochineal crimson, turquoise mosaic | Dyed wool tunics, purple-bordered council mantles, brine-quilted agave *ichcahuipilli*, cast Outlands bronze scale cuirasses, ear-notched bronze casquetels |

---

## 3. Canyon Metalwork, Impactite Glass & Lapidary Rules

Coyote Men are a stone-and-bronze-age highland civilization (`LORE.md` §6.18) sitting astride the Outlands' polymetallic copper/tin placers, Gem Hills `emerald` and `turquoise` lodes, and `Vitreous Hollow`'s impactite glass:

- **Cast Outlands Bronze (`coy_bronze` `#7C3C18`, `metal.bronze` + `verdigris` patina)**:
  - Used for cloak pins, belt clasps, scale-armor lamellae (`lok_tierhound_gate_warden`), ear-notched casquetel helmets, delver shoulder-plates (`kam_peak_bronze_delver`), and socketed spear/axe heads. Always warm reddish tin-bronze (`Cu-Sn`), never polished yellow gold or imperial plate steel.
- **Turquoise, Emerald & Red Jasper Lapidary**:
  - **Outlands Turquoise (`#2E9E92`)** and **Gem-Hills Emerald (`#1E8A52`)** are inlaid as tesserae into royal collars (`five_fires_council_warleader`), factor gorgets (`turquoise_mosaic_trader`), anklets, and `cyContour` tally tablets, accented with cabochon **red jasper (`#9E3324`)** and cupelled silver (`#BDC1C7`).
- **Vitreous Crater-Impactite Glass (`#1C1E22`)**:
  - Flaked at `Vitreous Hollow` (`1258,326`) into razor-edged duelist macuahuitl/blades and brigandine studs (`impactite_glass_duelist`).
- **Strictly `0` Metallic Gold (`gold = 0`)**:
  - Despite placer gold occurring in Outlands streams (exported raw to foreign factors at `The Sill` and `The Gate`), Coyote Men **never** wear yellow gold bullion, gilt trim, or brass-gold substitutes on their bodies or armor, avoiding any visual echo of the taboo Golden Bird.
- **Border Trade Firearms (`outlands_rifle_scout` only)**:
  - Coyote smiths forge zero firearms; only a small `0.05` share of *Sī-Hau* border outriders carry salvaged/traded long rifles (`msh_coyoteman_trade_rifle`) with rawhide powder-horns across the Yuni / Shade frontier.

---

## 4. Feather Sumptuary & Sacred Taboo Invariants (`no-golden-feathers`)

Two avian gods govern Coyote religion (`kits/coyote/PLAN.md` §1, §11): the **Phoenix (Golden Bird)** of the high ash-altars (`cy_phoenix_altar`) and the **Trickster (Runner Bird / Roadrunner)** of the road-foot steles (`cy_runner_shrine`) and shunned *Trickster's House*. Every character outfit, prop, and camp/building asset MUST satisfy three non-negotiable feather laws:

| Plume Species | Allowed Wearers | Visual Colour & Form | Rule & Enforcement |
|---|---|---|---|
| **Golden Bird (`goldbird` / Phoenix)** | **NONE (`0` everywhere)** | Golden, yellow, amber-gilt, or saffron-dyed feathers | **ABSOLUTE TABOO (`0` instances).** Killing a golden bird or possessing/wearing its feathers is punishable by immediate death on sight. Verified by `no-golden-feathers`: zero golden/yellow feathers in any garment, crest, fan, quiver, or trade bundle. |
| **Runner Bird (`runnerbird` / Roadrunner)** | **Trickster Priests ONLY** (`hum_contour_singer_priest`) | Barred dark umber-brown and chalk-white tail/crest plumes (`coy_runner_umb`, `patterns/coyote/runner-feather-band`) | **SACRED PRIESTLY MONOPOLY.** Strictly reserved for consecrated Trickster / *Hum* Contour-Singer priests (`0.04` population share) and `cy_runner_shrine` feather-posts. Secular warriors, herders, traders, Gate-wardens, and even the Five-Fires Warleader / Coyote King are **forbidden** from wearing `runnerbird` plumes. |
| **Outland Ostrich (`ostrich`)** | Warriors, riders, runners, chiefs & Warleader (`cy_ostrich_pen`) | Glossy jet-black (`#050506`) and chalk-white (`#DAD1BC`) plumes | **SECULAR & MARTIAL STANDARD.** Bound into runner bustles (`tong_sunrise_antelope_runner`), twin lance standards (`prairie_lance_skirmisher`), tipi smoke-flap tassels, and the Five-Fires Warleader's great war-crest (`five_fires_council_warleader`). |

---

## 5. Canonical 12-Tier `peoples.json` Wardrobe Matrix (`1.000000` Crowd Sum)

Implemented in `core/charactermodels/tools/garments/cultures/coyote_men.py` (`72` male `coy_m_*` + `72` female `coy_f_*` = `144` pieces, 100% M+F parity):

| # | Tier ID (`peoples.json`) | Crowd Share | Nation / Role | Head (Ear-Notched `fits_beast`) | Torso (`Rule A` / `open_torso`) | Legs (Tail-Cleared) & Feet (Hock-Free) | Back / Plumes & Held Props |
|---:|---|---:|---|---|---|---|---|
| 1 | `ham_valley_kilim_weaver` | `0.13` | *Hām-Hau* Valley Weaver | Woven sun-brim with lateral ear cutouts | Undyed wool kilim poncho with saffron-lichen border | Diné split-kilt + turquoise above-hock anklets | Loom-batten sling; holds `coy_turquoise_contour_tablet` |
| 2 | `tong_sunrise_antelope_runner` | `0.12` | *Tōng-Hau* Sunrise Runner | Saffron-lichen brow fillet (ears bare) | `open_torso` buckskin & saffron kilim chest harness | Smoke-tanned breechclout + hock-free prairie shin-wraps | Black/white **ostrich** bustle quiver |
| 3 | `si_sunset_canyon_tracker` | `0.11` | *Sī-Hau* Sunset Tracker | Purple-orchil & red-ochre ear-notched band | `open_torso` diagonal purple-murex/orchil canyon serape | Sunset ochre/purple split-kilt + hock-free leather wraps | Netted clay water gourd |
| 4 | `kam_peak_bronze_delver` | `0.10` | *Kām-Hau* Peak Miner | Ear-notched soot-hide fog hood | Bronze-plate & rawhide delver jerkin | Heavy rawhide apron-kilt + over-knee shin guards (hock bare) | Timbered ore hod (`emerald` / `turquoise` spoil) |
| 5 | `turquoise_mosaic_trader` | `0.09` | Caravan Factor (`Howl` / `Sam-Lok`) | Ear-clear kilim merchant turban-ring | Kilim coat + proud turquoise-and-emerald mosaic gorget | Dyed wool wrap-kilt + bronze/turquoise shin-bands | Corded sample pack & bronze balance |
| 6 | `mesa_potter_mason` | `0.08` | *Hām-Hau* / *Lōk-Hau* Artisan | Clay-daubed ear-clear work headband | `open_torso` incised `cyContour` bone-plaque wrap | Ochre work kilt + hock-free cordage wraps | Netted painted olla |
| 7 | `prairie_lance_skirmisher` | `0.10` | *Tōng-Hau* / *Sī-Hau* Lancer | Ear-notched rawhide war-band with **ostrich** tip | Brine-quilted agave *ichcahuipilli* armor | Split war-kilt + bronze-studded hock-free shin-greaves | Twin black/white **ostrich** back-standards |
| 8 | `impactite_glass_duelist` | `0.07` | Vitreous Hollow Champion | Ear-notched black impactite & red-jasper helm | Studded black impactite-glass & jasper brigandine | Crimson/indigo split-kilt + hock-free rawhide greaves | Impactite-bladed dueling arms |
| 9 | `lok_tierhound_gate_warden` | `0.08` | *Lōk-Hau* Gate-Warden (`The Gate`) | Spherical ear-notched cast **bronze** casquetel | Cast Outlands **bronze** scale cuirass over purple-trimmed wool | Bronze-bordered kilt + hock-free bronze canyon greaves | Gate-warden shield & bronze spear |
| 10 | `outlands_rifle_scout` | `0.05` | *Sī-Hau* Frontier Outrider | Ear-slotted canyon slouch brim | Cartridge-bandolier Sunset purple/ochre serape | Fringed canyon split-kilt + hock-free tracker wraps | Rawhide powder-horn + `msh_coyoteman_trade_rifle` |
| 11 | `hum_contour_singer_priest` | `0.04` | **Trickster Priest & Hum Cantor** | Ear-notched sanctuary mitre with **barred `runnerbird` plumes** | Bleached cotton & turquoise-weave sanctuary vestment (`cyContour` stole) | Ceremonial kilim split-skirt + turquoise/bone anklets | **SOLE wearer of `runnerbird` feathers**; Trickster staff |
| 12 | `five_fires_council_warleader` | `0.03` | Coyote King / Council Warleader | Ear-notched cast **bronze, turquoise & emerald** crown + great **ostrich** crest | Royal purple-orchil & saffron kilim cuirass + turquoise/emerald collar | Royal mosaic-bordered split-kilt + forged bronze hock-free greaves | Great black-and-white **ostrich** war-mantle (`0` gold, `0` runnerbird) |
| — | **TOTAL** | **`1.000000`** | **All 5 Nations** | **`100%` `fits_beast` ear-notched** | **Single-wall / `open_torso` safe** | **`100%` sacral-tail & hock-free** | **`0` `goldbird`; `runnerbird` priest-only** |

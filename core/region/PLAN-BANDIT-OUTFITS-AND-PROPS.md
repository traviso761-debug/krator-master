# Bandit outfits, leader heroes and props: the scope (2026-12-14)

Travis asked (2026-12-14): "scope the bandits for 1. outfits, including a high quality hero model for the leaders, and
2. props, furniture and setpieces". This plan covers every bandit and pirate band the project has scoped or built:

| ID | Band | Leader | Camp kit | Kit status |
|---|---|---|---|---|
| `BF-01` | the Hull-Breakers of Boatmurder | Lord-Admiral Hesketh Tallow, "the Tallow Admiral" *(proposed)* | `kits/dilihan/PLAN-HULL-BREAKERS.md` (`hbk_`) | plan only, PR 45, questions open |
| `BF-02` | the Broken-Count (Eighty-One Fire-Brands) | Nōbaḍi, the Uncounted *(proposed)* | `settlements/jimjam/PLAN-BROKEN-COUNT.md` (`bkc_`) | plan only, PR 50, questions open |
| `BF-04` | the Red-Chalk Reivers | the captain, "Skein-Cutter" (the Turned-Disc) | `kits/highlands/PLAN-REIVERS.md` (`rv_`) | built R0-R5, PR 35 |
| `BF-05` | the Salt-Thirsters | Dry-Tongue | `kits/salt-thirsters/PLAN.md` (`sth_`) | built S0-S4, PR 36 |
| `BF-06` | the Glass-Eaters | Cracked Davo | `kits/yuni/PLAN-GLASS-EATERS.md` (`ge_`) | built G0-G5, PR 38 |
| `BF-07` | the Tin-Skulls | Unit Zero-Nine | `kits/tin-skulls/PLAN.md` (`ts_`) | built, PR 44 |
| `BF-08` | Wildcat's Pack (and the Hornbairns `08b`, the Crag Drove `08c`) | Black Annis Twa-Horn (Hwyl Bonesinger; Ninefingers Hob) | `kits/tungang/PLAN-FELLBANDS.md` (`fg-ff-`) | built FB0-FB5, PR 43 |
| `BF-11` | the Black Ninth | the Shadow Abbot | `kits/xanadu/PLAN-BANDITS.md` (`xb_`) | built XB0-XB4, the tower, the monastery, PR 37 |
| `BF-12` | the Dust-Devils | Old Woman Crow; war leader Laughs-at-Walls | `kits/dust-devils/PLAN.md` (`ddv_`) | built DD0-DD4, PR 40 |
| `BF-13` | the Goldclaws | the Recurrent Interdictor | `kits/lizardmen/PLAN-GOLDCLAWS.md` (`lf-`) | built F0-F4, PR 42 |
| `BF-14` | the Ifrilen (Red Frills) | the Ostler | `kits/eastern-abyssal/PLAN-IFRILEN.md` (`ifr_`) | built IF0-IF6, PR 46 |
| `BF-15` | the Left-Behind | Touchstone | `kits/xanadu/PLAN-LEFT-BEHIND.md` (`lbh_`) | plan only, PR 49 |
| `BF-16` | the Fourth Dynasty (Court of Torque) | Aurel Stele, "the Struck Heir" | `core/camp/outlaws/PLAN-DAM-BASIN-EXILES.md` (`fdy_`) | built X0-X4, PR 51 |
| `BF-17` | the Halved | Ashkara, the One-Queen | the same plan (`khv_`) | built X0-X4, PR 51 |
| `PF-02` | Tei Lete (the Red Tails) | Kapitan Manuʻa | `kits/islanders/PLAN-SEA-ROVERS.md` (`kr_`) | built K0-K4, PR 41 |
| `PF-07` | the Lake Reavers | Torva Lut-Hand, the Oar-King | `kits/highlands/PLAN-LAKE-REAVERS.md` (`lr_`) | built, PR 39 |
| `PF-08` | the Bargewreckers | Brann Twice-Turned, the Lake-Speaker | `kits/highlands/PLAN-BARGEWRECKERS.md` (`bw_`) | built, PR 39 |

"The Black Ninth" and `BF-11` are one band: the "Widdershins" was the working name before Travis renamed it. Every plan
above is merged on the integration branch `claude/project-thread-nxirtm`; this plan is a proposal and nothing in it is built.

## 1. What exists

**Outfits.**

- `core/charactermodels/data/peoples.json`, people `bandits`: 16 regional tiers in the HTML and Godot twin (four corridors
  of three tiers each, plus four signature tiers: `bf_nazar_chainbreaker` BF-03, `bf_retort_raider` BF-06,
  `bf_fume_gang` BF-09, `bf_unsacrificed` BF-10). None of the bands in this plan has its own rank set yet.
- `godot/tools/godot_native_garments/bandits_cluster2_native.py` (wave W8, isolated manifest
  `out/z_bandits_cluster2_manifest.json`, 108 M + 108 F garments): the 16 tiers ported to 1K PBR; four new tiers
  (`bf05_salt_thirster_raider`, `bf05_solta_pan_deserter`, `bf07_tin_skull_mimic`, `bf07_godsgate_scrap_sniper`); three
  bosses (`boss_dry_tongue_bf05`, `boss_cracked_retort_bf06`, `boss_unit_zero_nine_bf07`); the
  `bdt_dust_cloak_culvert_cleaver`. Two of the bosses predate this week's rulings: the Glass-Eaters' boss is now
  **Cracked Davo**, and Dry-Tongue's mark is **a cracked waterskin** (W8 gave him brass trophy cups).
- **The hero pattern** (`heroes_*_native.py`, for example `heroes_xanadu_sultan_samyu_native.py`): a named person is a
  `0.0`-share tier placed last in its people, with fixed `sliders` and `morph` (face and build), sculpted pieces from
  `sculpted_hero_kit.py` (open split coats, draped turbans, tassets, lamellar), a bespoke 1K PBR weapon, written through
  `tier_patches` to its own `out/z_*_manifest.json` (no edit to `core/charactermodels`).
- **Home peoples** the bands are drawn from all exist: `rustic_clansmen`, `iron_republic`, `jimjam`, `dasri`, `yuni`,
  `catch_twins_caravaneers`, `fellgangs`, `xanadu`, `lizardmen` (castes, reptile heads and tails), `tabisti`, `eternian`
  (True Heirs' metallic skin), `yonni` (no tiers in `peoples.json`; its heroes are native, `heroes_iziz_yonni_native.py`),
  `islanders`. Dalab giants come from `tools/giant.py`.

**Props.**

- `out/bandits_screamers_mercs_props_manifest.json` holds about 25 bandit hand props already, several for these bands:
  `bdt_naphtha_fire_pot` (BF-06), `bdt_tin_skull_wax_pot` (BF-07), `clan_turned_bronze_disc` and `bdt_skein_cutter_sickle`
  (BF-04), `qirba_waterskin` (BF-05), `bdt_dry_fleet_rusted_cutlass` and `bdt_brass_pass_token` (BF-01),
  `bdt_tally_firebrand_torch` (BF-02), `fg_wildcat_boast_aurochs_horn` and the Fellgang axe, targe, pick and crossbow (BF-08),
  `bdt_warrant_signet` (bounties), two loot snacks.
- **Furniture:** the catalog has `pirates`, `scrap`, `warcamp` and `post-apoc` cultures, and `kits/interiors` a `pirates`
  chain. There is no live outlaw culture yet: W5 staged it, with the Glass-Eaters' 15 pieces folded in as BF-06 rows, in
  `core/camp/outlaws/staged/` (2026-12-14) until the all-builds rebuild, because a new catalog culture reaches about 700 pages.
- **Setpieces:** every built camp kit already draws its HQ and its signature pieces (the arrears wall, the Burning Post, the
  Drowned Thing's ring, the sluice wheel court, the Tower of the Ninth Spoke, and so on). Godot has 44 animated hero stations
  (`godot/krator/hero_station_rig.gd`, audited clean 2026-12-01) and trailside kits
  (`godot/data/props/*_trailside_kit.glb`). Trade cargo carries socketed culture emblems (`godot/data/props/trade/`).

## 2. Part 1: outfits

### 2.1 Rules for every band

1. **Body from home, dress from the band.** A band's members are drawn from their home people's census (bodies, ancestry,
   skin, hair), as `MERCENARIES-SCOPE.md` does for companies; only the dress is the band's. Proposed: each band gets its
   tiers in `bandits`, grouped by faction (`bf04_*`), with a new key `body_from: <people>` (question 1).
2. **Three ranks a band, mapped to the camp census.** `KCAMP.outlawHQ` splits a census into boss, lieutenants, raiders,
   scouts, smiths, cooks, followers and captives. A band gets three dress tiers: **rank and file** (raiders, cooks,
   followers), **specialist** (the band's signature role: scout, smith, powder cook, breaker, steersman) and **lieutenant**.
   The camp draws each census role in its tier, so an HQ's crowd reads as a band.
3. **One silhouette, one colour and one mark,** each readable at 30 m: the mark is the band's token (the turned disc, the
   cracked waterskin, the red lacquered scale, the Feather, the snapped wheels). The mark goes on every tier, the boss
   included.
4. **Godot-native 1K PBR,** M and F for every rank (where the lore allows: the Halved are all women; the Goldclaws are
   lizardman castes), on `compiler.py`, each wave written to its own isolated manifest.
5. **Lore taboos hold:** the Goldclaws wear no iron and no woven plant cloth; the Black Ninth carry no Japanese blades or
   names; the Kimr rule does not apply here; no English on anything worn.
6. **Every tier passes the outfit audit** (`tools/outfit_audit.py`, the RGB layer audit, `garment_audit.py`) on the
   short, neutral and tall ends of both sexes, as `.claude/skills/character-modeling/references/garments-and-armor.md` says.

### 2.2 The hero bar (the leaders)

A leader's model is more than a tier with a name. Each one carries:

- **A face of their own:** fixed `morph` targets (face, age, build) sculpted and saved, so the boss is recognisable from a
  bounty poster, and fixed hair, beard, skin and scars.
- **A signature silhouette** from sculpted pieces (`sculpted_hero_kit.py` and new parts where it lacks them), never the rank
  kit with a trim.
- **Texture:** 1K PBR as the compiler gives, with **2K albedo and normal on the one signature piece** (the Tallow
  Admiral's coat, the Interdictor's gorget, the Abbot's mask) (question 3).
- **A signature weapon and a signature hand prop** (section 3.1), with their grips checked in both hands.
- **One signature idle or gesture clip,** built procedurally into `clips.json` (no paid motion; question 4).
- **LOD:** the far and mid figures (`kchar_far.gd`, `kchar_mid.gd`) keep the silhouette and the mark.
- **Checks:** a turntable at three heights and two lights, the layer audit, and a Godot test that loads the hero and steps
  the signature clip.
- **One sex,** the one the lore gives (the W8 bosses were built in both; question 6).

Named lieutenants are **hero-lite**: their rank tier, a fixed face and one signature piece (question 5).

### 2.3 The bands

*(guess)* marks my proposals; everything else is from the band's plan.

| Band | Body from | Rank and file / specialist / lieutenant | Mark | Leader's hero model | Named hero-lite |
|---|---|---|---|---|---|
| `BF-01` Hull-Breakers | `jimjam` and `rustic_clansmen` *(guess)* | hand in a lampblacked sailcloth copy of a naval coat, rivet buttons / Deck-Captain with a plank-duel sash / officer in a relic coat from the sub's sealed lockers | the brass pass-token | **the Tallow Admiral** (m): the one complete Ancient naval greatcoat, tallow-polished, a bicorne cut from hull plate *(guess)*, a hero cutlass from `bdt_dry_fleet_rusted_cutlass` | Admiral Nan Purslane (f), Purser "Old Ledgerneck" |
| `BF-02` Broken-Count | `jimjam` | debtor follower in ash-smeared muslin / Fire-Brand (one of 81, a burn brand, lamp at the belt) / lamp-keeper | Jimjam's three wheels snapped, a tilted fourth loop | **Nōbaḍi the Uncounted** (m *(guess)*): an expelled day-keeper's calendar regalia defaced, ledger-ash on the face, a firebrand staff from `bdt_tally_firebrand_torch` | Ember-Wife Kaḷḷi, Cinder-Eye |
| `BF-04` Red-Chalk Reivers | `rustic_clansmen` | reiver in smoked wool, the sett cut away, red raddle bands / toll-man with the steelyard / company sergeant | the turned disc (`clan_turned_bronze_disc`) | **Skein-Cutter** (sex open): a Free-Clan captain's harness with the pennant worn upside down, the disc face-down, chalk on the hands, `bdt_skein_cutter_sickle` as hero piece | none planned |
| `BF-05` Salt-Thirsters | `dasri` (Bowl) and `catch_twins_caravaneers` | W8's raider / W8's pan deserter / **new** lieutenant | a cracked waterskin | **Dry-Tongue** (m): W8's boss, raised to the hero bar, the brass cups swapped for the cracked waterskin | none planned |
| `BF-06` Glass-Eaters | `yuni` | `bf_retort_raider` / apprentice / lieutenant | the band's mark from `GEMOD` | **Cracked Davo** (m): W8's "Cracked Retort" renamed and reworked (question 7) | none planned |
| `BF-07` Tin-Skulls | `catch_twins_caravaneers` | W8's mimic / W8's scrap sniper / **new** lieutenant (dead cells as rank badges, per the kit plan) | Stalker plate on the helmet | **Unit Zero-Nine** (sex open): W8's boss raised to the hero bar | none planned |
| `BF-08` Fellgang bands | `fellgangs` (Hob on a Dalab giant) | hand / Deeds-holder / the bigun's lieutenant; one set for all three bands, told apart by the token | Wildcat's Feather; the Hornbairns' ivory ring; the Crag Drove's horn tip | **Black Annis Twa-Horn** (f), bigun t'Wildcat: the earned aurochs-horn helm, the Feather, `fg_wildcat_boast_aurochs_horn` | Hwyl Bonesinger, Ninefingers Hob (giant body), Old Jud Inkfinger (question 11) |
| `BF-11` Black Ninth (rank is counted in dyes: `godot/black_ninth/PLAN.md` section 6; built by `black_ninth_native.py`) | `xanadu` | undyed (raw yak wool, a shawl over one shoulder, a rope), novices after two, four and six dyes (a long robe, a scapular, a cloth over the mouth), the sworn (eight dyes and a thread of each in the hem, lacquer at the throat and the forearms, an iron half-mask) / Shadow (matt black, a scarf-cloak, a yak-hair veil; a wheel-turning pilgrim as its second outfit), ronin warden (an unpaid road warden's coat dipped once, the badge cut out) / the Purse, the Tongue and the Hand (black silk shot with violet, light lamellar, a tall veiled turban) | the eight-spoked wheel inverted and blacked | **the Shadow Abbot** (m), an expelled Violet Storm sword master and a monk first: two robes, the outer one off the sword shoulder over lacquered scales, a great black cloak, a black mask mended with gilt, a tall turban with the ninth spoke through it. His second outfit is the sweeper (`bf11_sweeper`): his own face in patched raw wool | the lieutenants who speak for him (names owed) |
| `BF-12` Dust-Devils | `dasri` (Free) | raider in buckskin and headcloth / scout / war-party leader | the painted hand rock's hand | **Old Woman Crow** (f), an elder in black-tent regalia, not a fighter; **Laughs-at-Walls** (m), her son, the war leader (question 10) | none planned |
| `BF-13` Goldclaws | `lizardmen` (castes) | Line warrior / Drover / Tender (and a Bulwark for Millstone); no iron, no woven cloth | the oracle bone left face down | **the Recurrent Interdictor**, an Interpreter: the bronze gorget whose leiwen band lacks one tooth; three seeded bodies, one gorget (question 8) | Millstone (Bulwark), the Tally-Bone (Tender) |
| `BF-14` Ifrilen | `tabisti` | rider in crimson abyss-lac frills / breaker / lieutenant | a red lacquered scale | **the Ostler** (m), two outfits on one face: Mungo's respected stablemaster, and the night rider unmasked (question 9) | Sixth (a Geomancer six's deserter), Lacquer-Nails (f) |
| `BF-15` Left-Behind | `xanadu` (hired men) | hired man in a worn Rare Devisers' expedition kit / crust-walker scout | the touchstone *(guess)* | **Touchstone** (m): the assayer, balance and debt-book at the belt, wax-stained felt | Soft-Step (f), Ox-Bell (m) |
| `BF-16` Fourth Dynasty | `eternian` | struck Preceptor / failed examination candidate / court officer | green-glazed verdigris *(guess)* | **Aurel Stele, Lord Verdigris** (sex open): a True Heir's metallic skin, struck regalia gone verdigris | none planned |
| `BF-17` Halved | `yonni` (women) | halved spear-woman / nitre and powder cook / chosen-sister Dyad (two matched outfits) | the halved finial | **Ashkara, the One-Queen** (f) | none planned |
| `PF-02` Tei Lete | `islanders` (Kautoa) | rover / pilot / lieutenant | the white moon and red tail | **Kapitan Manuʻa** (sex open), an ex royal drua pilot | none planned |
| `PF-07` Lake Reavers | `rustic_clansmen` | oarsman with lye-bleached hands / lye-boat steersman / Oar-Thane | the disc worn face-up; white fir over a bronze oar | **Torva Lut-Hand, the Oar-King** (sex open) | none planned |
| `PF-08` Bargewreckers | `iron_republic` and `rustic_clansmen` | fisher by day and wrecker by night (two outfits each rank: masked, unmasked) / net-and-hook man / the Thing's speaker | an oar across a hung net | **Brann Twice-Turned, the Lake-Speaker** (m), the disc turned down then up | Marta Ninefinger (f) |

**Counts:** 17 leaders at the hero bar (plus Laughs-at-Walls if question 10 holds), about 14 hero-lite lieutenants, and
about 48 rank tiers, of which 6 exist (BF-05 two, BF-06 one, BF-07 two, and the Fellgang reiver as a start), so about 42 new.

## 3. Part 2: props, furniture and setpieces

Reuse comes first: the camp kits already draw every HQ's buildings and signature pieces, so Part 2 fills what they lack:
what people hold, what rooms are furnished with, and the scenes a player walks into.

### 3.1 Hand props and weapons (Godot native, `bdt_` and the band's prefix)

Each band gets a **signature weapon**, a **token** (the mark as an object: bought, paid or left), and one **loot or ration**
prop in the `Bite_`/`Sip_` pattern. Existing ones are reused and raised to the hero bar where a leader holds them.

| Band | Signature weapon | Token | Loot or ration |
|---|---|---|---|
| `BF-01` | boarding cutlass (exists) and a rivet-gun *(guess)* | brass pass-token (exists) | ship's biscuit in a sub locker tin |
| `BF-02` | firebrand torch (exists) | a burnt ledger page | the Free Bowl's dole |
| `BF-04` | skein-cutter sickle (exists), a Free-Clan broadsword | turned disc (exists), a red-chalked skein | tolled bale |
| `BF-05` | culvert cleaver (exists) | cracked waterskin (from `qirba_waterskin`) | salt cone (exists) |
| `BF-06` | naphtha fire-pot (exists) | a cracked lens | fireclay cake |
| `BF-07` | salvaged hook blade (exists) | a dead cell badge | wax pot (exists) |
| `BF-08` | Fellgang axe, targe, crossbow (exist) | the Feather, the ivory ring, the horn tip | bannock (exists) |
| `BF-11` | a straight Violet Storm sword with shrine gilt, the Abbot's rosary of caltrops, the horse bow, caltrops, dung-smoke pot, a twig broom | the blacked inverted wheel, the tally of dyes, the cord of eight threads | tea brick |
| `BF-12` | lance and trade musket | painted hand | jerky |
| `BF-13` | bronze and bone weapons only; the gorget | the oracle bone | none (they eat on the move) |
| `BF-14` | lizard lance, riding goad | red lacquered scale | lizard egg |
| `BF-15` | crust-walker's pole | touchstone and balance | hearth-wax cake |
| `BF-16` | a struck Preceptor's seal-sword *(guess)* | a forged pass | porcelain cup of tea |
| `BF-17` | Yonni spear (from `msh_yonni_crescent_spear`) | the halved finial charm | nitre twist |
| `PF-02` | kris and boarding axe | white-moon shell | dried fish |
| `PF-07` | bronze oar, lye-hook | oar-badge | smoked lake fish |
| `PF-08` | barge-hook, weighted net | the turned disc | eel |

### 3.2 Furniture

- **One shared `outlaw` catalog culture** (`kits/catalog/krator-master-furniture-outlaw.js`) for what every HQ slot needs
  and no host culture has: the ransom cage (standing, hanging, stocks), loot chests and strongboxes sized by the CARGO rule
  (the `vault` slot), the fence's booth and counter, the toll steelyard and tribute table, the raid table with a map, a
  rack of looted arms of mixed cultures, bunk racks, the lookout's stool and brazier, the boss's seat in three grades.
- **Band pieces** where the host chain lacks them, as rows in the same file, tagged by band: Dry-Tongue's salt-block seat,
  the Reivers' pay chest and colours, the Broken-Count's lamp niches and ledger brazier, Touchstone's lectern and debt-book,
  the Tallow Admiral's chart table and periscope seat, the Goldclaws' gorget stand and shade screen, the Ostler's lacquer
  bench. The Glass-Eaters' 15 staged pieces fold in here.
- **Interiors:** a chain per band, `['outlaw', <host culture>, 'scrap', 'generic']`, and room kinds for the slots (vault,
  cages, boss, fence) in `kits/interiors`.
- **Reach:** a new catalog culture reaches about 700 pages, so it is **staged** and rides the next all-builds rebuild
  (`TODO.md`), as the Glass-Eaters' set does (question 13).

### 3.3 Setpieces

1. **A boss court station for each band** on `hero_station_rig.gd` (animated, multi-node, audited for self-clipping):
   Dry-Tongue's sluice wheel; the arrears wall being chalked; the Burning Post; the Tallow Admiral's periscope; Touchstone's
   balance weighing a theft against the debt-book; the Black Ninth's wheel turned backwards; the Tally-Bone scratching a
   train's weight; the Ifrilen's clutch hatchery; the Bargewreckers' Thing with its oar and net (question 14).
2. **Trailside setpieces for sub-camps and roads,** one kit a band in the `*_trailside_kit.glb` pattern: the toll or token
   post, an ambush laid (a felled tree, caltrops, a rope drop, a sunk skiff), a raided caravan's aftermath, the band's mark
   left behind (the face-down oracle bone, the chalk tally, the painted hand).
3. **The bounty side:** a wanted poster for each leader with the hero's portrait rendered from the model, in the polity's
   own script (no English), on the bounty boards of `SIM.bounty`; the cage cart for prisoners.
4. **Loot as cargo:** stolen goods drawn by `KratorItemCatalog.instantiate_cargo` and marked with the band's emblem in a
   trade cargo socket (the chalk stripe that means "paid", the red scale, the cracked waterskin).

## 4. Steps

| Step | What | Depends on |
|---|---|---|
| W0 | The data shape: `body_from`, faction groups in `bandits`, the token registry, the hero bar as a checklist script | answers to questions 1-6 |
| W1 | Reconcile W8: merge its manifest, rename Cracked Retort to Cracked Davo, give Dry-Tongue the cracked waterskin, add the BF-05 and BF-07 lieutenants | W0 |
| W2 | Rank tiers for the built bands, batched by home people (highlanders: BF-04, PF-07, PF-08; desert: BF-05, BF-07, BF-12; Xanadu: BF-11; then BF-06, BF-08, BF-13, BF-14, BF-16, BF-17, PF-02) | W0 |
| W3 | Leader heroes in batches of four or five, in the same order | W2 for the band |
| W4 | Hand props and tokens (section 3.1) | none |
| W5 | The `outlaw` furniture culture and interiors chains, staged | none |
| W6 | Boss court stations and trailside kits | W4 |
| W7 | Wiring: census role to tier in `KCAMP`, `bossTitle` in the sim templates, wanted posters, Godot tests | W3, W5, W6 |
| W8 | BF-01, BF-02, BF-15, whose camp plans are still awaiting answers | their plans agreed |

## 5. Open questions (each with my default)

1. **Where band dress lives.** Default: tiers in `bandits`, grouped by band, with `body_from` naming the home people.
   Alternative: tiers inside each home people.
2. **Pipeline.** Default: Godot-native only (Godot is canonical since 2026-12-07); the HTML labs keep the 16 regional tiers.
3. **Texture for heroes.** Default: 1K PBR, with 2K albedo and normal on the one signature piece.
4. **Meshy.** Default: no paid Meshy for hero masks or helms; everything procedural.
5. **How many heroes a band.** Default: the leader at the hero bar, named lieutenants as hero-lite.
6. **Sex of each leader.** Default: one, as the lore gives; I need answers for Skein-Cutter, Unit Zero-Nine, Aurel Stele,
   Kapitan Manuʻa and Torva Lut-Hand.
7. **Cracked Davo.** Default: keep W8's look under the new name, add the crack across his face and lens.
8. **The Interdictor's bodies.** Default: three seeded Interpreter bodies, one gorget, the missing tooth in the same place.
9. **The Ostler.** Default: one face, two outfits (stablemaster and rider).
10. **The Dust-Devils.** Default: Old Woman Crow and Laughs-at-Walls both at the hero bar.
11. **The other Fellgang biguns.** Default: Black Annis at the hero bar; Hwyl Bonesinger and Ninefingers Hob hero-lite, Hob on
    a Dalab giant's body.
12. **BF-01, BF-02, BF-15.** Default: scoped here on their proposed names, built last (W8), after their plans are agreed.
13. **Furniture.** Default: one shared `outlaw` catalog culture, staged until the all-builds rebuild.
14. **Boss court stations.** Default: one a band, 17.
15. **Wanted posters.** Default: yes, a portrait from the hero model, in the polity's script.
16. **The Black Ninth.** Default: the same band as `BF-11` (the coordinator listed both).

## 6. Built (Part 2)

Scope for W4-W6, set by the owner (2026-12-14): BF-02 (the Broken-Count) is left out entirely ("Ignore the Broken Count, i
think their concept is half baked"): no token, ration, lamp niches, ledger brazier or Burning Post court. BF-01 and BF-15
wait for W8. Questions 13-15 take their defaults (one shared `outlaw` culture, staged; one court station a band; posters
under W7).

- **W4, hand props** (2026-12-14): 49 Godot-native 1K PBR props for the 14 bands in scope,
  `godot/tools/godot_native_garments/outlaw_bands_props_native.py` (parts `_a`, `_b`; manifest
  `out/outlaw_bands_props_manifest.json`, registered in `godot/data/characters/godot_native_props.json`; test
  `godot/tests/outlaw_bands_props_test.gd`). Each band's weapon, token and loot or ration; the leaders' pieces carry
  `hero`, and five existing props got `_hero` variants (`bdt_rv_skein_cutter_sickle_hero`, `bdt_sth_culvert_cleaver_hero`,
  `bdt_ge_naphtha_fire_pot_hero`, `bdt_ts_stalker_hook_blade_hero`, `bdt_fg_lochaber_axe_hero`). The Goldclaws' builder
  asserts bronze-only metal and no plant cloth; only the Fourth Dynasty's forged pass carries script (State brush signs).
  Not yet bound in `activities.json`: the bands have no people or tiers of their own until W0-W2.
- **W5, the `outlaw` furniture culture** (2026-12-14), **staged** in `core/camp/outlaws/staged/` (not `kits/catalog/`:
  even a new folder there changes the listing 166 build runs record, and a live culture file reaches about 700 pages):
  39 pieces in `krator-master-furniture-outlaw.js` (18 shared HQ pieces `ol_*`: cages, vault chests with their inside
  measure, fence, toll steelyard and tribute table, raid table, arms rack, bunks, lookout, the boss seat in three grades;
  6 band rows for BF-04, BF-05, BF-13, BF-14; the Glass-Eaters' 15 `ge_*` folded in as BF-06 rows), the interiors chains
  `outlaw-<band>` = `['outlaw', host, 'scrap', 'generic']` with room kinds `ol_boss`, `ol_vault`, `ol_cages`, `ol_fence`
  in `outlaw-interiors.js`, and a checker (`node core/camp/outlaws/staged/test-outlaw-furniture.js`; the catalog's own
  tests run on it through `node -r ./core/camp/outlaws/staged/stage-preload.js`). `TODO.md` lists the 8 steps for the
  all-builds rebuild.
- **W6, boss court stations and trailside kits** (2026-12-14): 14 animated court stations, one a band
  (`godot/tools/build_outlaw_court_stations.py` -> `godot/data/stations/outlaw_courts/`, rows in `STATION_SPECS` of
  `godot/krator/hero_station_rig.gd`, each holding the band's W4 prop as `npc_prop`): the Arrears Wall (BF-04), Dry-Tongue's
  Sluice Wheel (BF-05), the Swearing-In Quern (BF-06), the Dead-Cell Carousel (BF-07), the Boast Bell (BF-08), the Wheel
  Turned Backwards (BF-11), the Council at the Painted Hand Rock (BF-12), the Tally-Bone's Weigh-Floor (BF-13), the Clutch
  Hatchery (BF-14), the Court of Torque (BF-16), Ashkara's Shade Drum (BF-17), Manuʻa's Chart House (PF-02), the Oar-Tenth
  Steelyard (PF-07) and the Thing on the Sandbar (PF-08). Every one passes the 16-phase connected audit (joint gap 1.0-3.4
  cm, sweep clearance 3.0-12.8 cm). And 14 trailside kits of four roots (toll or token post, ambush laid, raided caravan's
  aftermath, the band's mark): `godot/tools/build_outlaw_trailside_kits.py` -> `godot/data/props/outlaws/bdt_<prefix>_trailside_kit.glb`,
  56 roots in `godot/krator/trailside_setpieces.gd`. Tests: `godot/tests/outlaw_court_stations_test.gd`,
  `godot/tests/outlaw_trailside_kits_test.gd`. Not placed in the world yet: the camps have no Godot placement (W7).
- **Open after W4-W6** (sweep 2026-12-16, bandit-props):
  - W7 waits for the camps in Godot and the bands' own people (W0-W2, on `claude/merge-1205` as ec3ce2c38): the stations'
    and trailside kits' world placement, the per-band bindings of the new props in both `activities.json` twins,
    census-to-tier wiring, and wanted posters. One session should take W7 after the outfits session's W3 leaders are done.
  - Loot as cargo (3.3 item 4) is not built.
  - Guesses for the owner to check: the Glass-Eaters' cullet-quern court and the Tin-Skulls' dead-cell carousel court (no
    plan names a scene), and BF-17's interiors host culture (`iziz`).
  - The Goldclaws (BF-13) have no outlaw cage, boss seat or raid table (their bronze-and-bone rule); they take the
    lizardmen culture's for now. Bronze-and-bone variants when the culture moves into the catalog.

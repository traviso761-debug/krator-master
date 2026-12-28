# Dam-basin exile bands: BF-16 the Fourth Dynasty and BF-17 the Halved (plan)

A proposal (2026-12-14, Travis: "scope me two bandit factions for the dam basins of eternian and yonni exiles").
Nothing is built. Every name and every point marked *proposed* is a default for the owner to keep or rename. The
proposal doc, with the open questions: https://claude.ai/artifact/4EpPGJaXYVrNwpFNPiZMmQ

Both bands are records on the shared outlaw HQ base, `KCAMP.outlawHQ` (`core/camp/52-camp-outlaw-hq.js`, the contract
`core/camp/PLAN-OUTLAW-HQ.md`), shell form, with their own end states through `o.stages`. Neither needs an amendment.

## 1. Where (scale model 5.1)

- The west dam bed runs roughly px 590-790 by 390-460 (its residual lake round 718,416; `palaeolakes.json` seed
  718.6,416.1, level 900 m). The east bed (Lake Serai) is px 800-900 by 400-540.
- Both bands hold the bed's western arm, Torque's basin, about 80 km apart, with the White Pass caravan trade between
  them. They are enemies by default.
- Neighbours not to copy: BF-01 Hull-Breakers (Boatmurder 766,404), Jamrock (743,429, Jimjam's fort), the Lake Reavers
  (875,417), the Matok Khanates of Tilted Tower (614,490) and Veladiga (685,479; MC-09), BF-02 the Broken-Count
  (785,512, its own thread), the Dilihan frontier kit (DLFMOD) and the highlander frontier kit (HLFR_MOD).

| Place | px | 5.1 height | Note |
|---|---|---|---|
| Torque | 588,469 | -23 m | "the graveyard of dynasties" (pin, 5.1 edit 39); the citadel's knoll is still to find |
| Monomer | 548,460 | 1,260 m | arcology ruin, tunnel-linked to Dimer (424,410, where the Spear-Queens come from) and Leng |
| West arm strandlines | about 600-640, 420-440 | 263-905 m | nitre flats; a hulk lookout near 610,440 (296 m) |
| North rim tors (alternative for BF-17) | about 660,395 | 1,210 m | |

## 2. BF-16 the Fourth Dynasty (Eternian exiles), prefix `fdy_`

- **Lore** (*proposed*): a True Heir struck from the roll (`kits/forbidden-city/PLAN.md`, "the names struck from it")
  for marrying a human Preceptor and keeping their children (the caste may not intermarry, `LORE.md` 6.19). His household
  lost caste with him; the band is the people the register lost: struck Preceptors, failed examination candidates, Yeti
  wall deserters, corvee runaways. He sets up a court at Torque, where founding a dynasty is a local habit; everyone
  else calls it the Fourth Dynasty and expects it to fall like the other three.
- **Leaders** (*proposed*): Aurel Stele, the Struck Heir ("the Fourth Founder"; foes: "Lord Verdigris"); Lady Imre
  Sallow, his wife, Chancellor and keeper of the Register of the Robbed; Candidate Ruo Fen, the Toll-Master (failed
  nine times), cuts forged seals; Tallis and Wren, "the Gilt Bastards", half-Heir raid captains; Captain Oswy Brand,
  deserter, Master of Horse, pays the Yetis.
- **Signature**: paper banditry. The Tithe of Torque (a tenth, in coin, with a stamped receipt), Passes of the Court,
  a register so no caravan pays twice a season. The Call wakes one cyan window and the vault's sealed Ancient room,
  nothing more (the lore's rule: an answer is a door, not a gift). Winter gifts to the Khaayken keep a truce.
- **HQ**: shell form in the first dynasty's citadel (pale brick round an Ancient relic; three dynasties of wall in
  courses, each ruined at its top, all on `KRUINS.watch`). Bays: audience hall (boss), sealed Ancient room (vault),
  granary (store), guardroom cells (cages), gate tower (gate); the caravan stop below is the tribute slot
  (`fdy_tollhouse`), the fence outside it; beds in the ranges and a tent yard; a horse yard (mounts).
- **Pieces**: `fdy_tollhouse`, `fdy_chancery` (seal press, paper store), `fdy_lantern`, `fdy_courses`,
  `fdy_gift_cairn`, `fdy_banner_mast`; follower houses on ETMOD (`kits/eternian/extra/88p`-`88r`) in a poor dress.
- **Census** 90 at `established`. Stages `foothold`, `established`, `surge`, `shattered`, end state `enrolled` (the
  Heir restored, the band Torque's garrison).
- **Sim**: wants paper, ink, grain, tea, cloth, iron; fence sells forged passes, porcelain, salvage.
- **Sub-camps**: the White Pass road west of Torque (line from `ROADS`), the bed road toward Noviziz (703,435), a hulk
  lookout near 610,440.

## 3. BF-17 the Halved (Yonni exiles), prefix `khv_`

- **Lore** (*proposed*): Yonni twins fight and rule as sister-pairs (`kits/yonni/PLAN.md` 1). A twin whose sister died
  by her failure, or who broke the Dyad, is halved; she is refused the smudge-myrtle, so the Shroud-Ants
  (`biomes/FAUNA-CENSUS.md`) drive her from the hills. Exiles walk the tunnel from Dimer to Monomer, the mothers' road
  in reverse, with one spear. With them: men who took up the spear, seers whose prophecy failed, a few whole pairs.
- **Leaders** (*proposed*): Ashkara, the One-Queen (*Vōn-Kandē*), a Field-Queen whose Hearth-Queen twin was killed by
  Eternians on the Farport coast; Sīri the Lone (*Lōni-Bōrna*), the seer; Daska and Daskē, the Last Pair, her guard;
  Khōrn Shortspear, captain of the men's lance; Mādar Nītra (Mother Nitre), powder-mistress.
- **Signature**: chosen sisters (*Kōsn-Sisītæ*): two halved women swear themselves twins and fight as a Dyad again.
  Nitre scraped from the bed's strandlines, leached and boiled, made into black powder with bought sulfur and charcoal:
  the north basin's only powder works. They prey on salvage and salt trains, the Khanates' wreck-riders and anything
  Eternian; they spare Yonni traders and anyone carrying myrtle. On foot; pack stock only.
- **HQ**: shell form in Monomer's lowest gallery at the tunnel's mouth, an Ancient cistern for water; the overflow yard
  built Yonni-fashion with the rain-canopies turned into shade canopies and twin-spear finials with one spear broken
  off. Bays: the queen's drum (boss), the tunnel's sealed first chamber (vault), the cistern gallery (store), a pit cell
  (cages), the rim gate (gate), paired sleeping alcoves (beds), a pack-stock pen (mounts).
- **Pieces**: `khv_nitre_works` (hazard), `khv_magazine` (hazard), `khv_pairing_ring`, `khv_tunnel_mouth`,
  `khv_broken_finial`, `khv_shade_drum`; in a new `kits/yonni/extra` on the Yonni toolkit (`src/40-yn-kit.js`).
- **Census** 70 at `established` (35 pairs). Stages `foothold`, `established`, `surge`, `shattered`, end states
  `anointed` (the myrtle sent; forgiven) and `queened` (Ashkara crowned alone at Monomer, a new polity).
- **Sim**: wants grain, cloth, sulfur, charcoal, bronze, smudge-myrtle; fence sells saltpeter, black powder, salvage.
- **Sub-camps**: the nitre flats (about 600-640, 420-440), the Tilted Tower road (614,490), a tunnel watch.

## 4. Steps

| Step | What | Where |
|---|---|---|
| X0 | The two HQ records and node tests on `core/camp/52` | `core/camp/outlaws/59a-camp-fourth-dynasty.js`, `59b-camp-halved.js` |
| X1 | Kit pieces: `fdy_` on ETMOD; `khv_` on the Yonni toolkit | `kits/eternian/extra/88z*`; new `kits/yonni/extra` |
| X2 | The HQs drawn on their kit pages; `verify.py --assert` (every slot drawn, no void doors or windows, ruins watched) | `build.py --bandits` on each kit |
| X3 | Interiors, furnishing, as-built read-back | `kits/*/asbuilt/`, `ASBUILT_NIGHTLY` |
| X4 | Sub-camp rows, tent dresses, `SIM.OUTLAW_TEMPLATES` BF-16 and BF-17 | `core/camp/50`, `kits/tents`, `core/simulation/77-sim-6-outlaws.js` |
| X5 | Godot by the captured-pack route once PR 34 is on `main` | `tools/modhouse/kit_capture.js` |

Textures: none new expected (`efflor` for nitre; the Eternian set has pale brick, lime, bronze). Checked at X1.
Every opening gets a real door, shutter or pane (the owner's rule: no black void doors or windows).

## 5. As built (2026-12-14)

- **X0** `59a`, `59b` on `KCAMP.outlawHQ` (52, copied unchanged from PR 38's line), `test-camp-dam-exiles.js` (14). The shell's
  overflow is laid round a point outside the shell (BF-16 the road 36 m before the gate, wind to +x; BF-17 40 m before the rim
  gate), and the sweeps check nothing of it lands in the court or the gallery.
- **X1/X2 BF-16** `kits/eternian` `build.py --bandits` (`dist/eternian-bandits.html`): `extra/bandits/74-fdy-kit.js`, 15 `fdy_`
  pieces and `fdy_torque` drawn from `KCAMP.fourthDynasty.hq()`. Roofs are tile glazed in the Heir's green (`fdyGreen`), not
  copper: the library verdigris is a metal and mirrors the sky white on a slope. `verify.py --assert` bandits mode passes.
- **X1/X2 BF-17** `kits/yonni` `build.py --bandits` (`dist/yonni-bandits.html`): `extra/bandits/74-khv-kit.js`, 16 `khv_`
  pieces and `khv_monomer`. 0 z-fighting, every surface textured. The owner confirmed the Yonni Spear-Queen exiles (2026-12-14).
- **X4 tents**: `kits/tents` dresses `fourth_dynasty` and `halved`; 59a and 59b register their `KCAMP.TENTS` rows when the page has
  `50-camp-tents` (opt-in). Rebuilt and verified: tents, catch-oasis and both bandit pages.
- **X3 interiors**: every cut-away piece is furnished (4+ pieces, `buildings-furnished`). Neither kit's sheet has a planned-room
  builder or an as-built adapter (`tools/asbuilt/adapters`), so the bandit pages have none either; an adapter comes with the
  kit's own, if one is written.
- **X4, the sim row, held**: `core/simulation/77-sim-6-outlaws.js` reaches 28 builds, so the BF-16 row rides with the next
  all-builds rebuild (`TODO.md`). The row:
  `'BF-16': { id: 'BF-16', kind: 'bandit', name: 'The Fourth Dynasty', bossTitle: 'Lord Verdigris, the Struck Heir', zone: 'dam-basins', hqPx: [588, 469], wants: ['grain', 'paper', 'ink', 'tea', 'horses'], fenceSell: ['passes', 'cloth', 'tea'], tollGood: 'coin', tollShare: 0.10, passToken: 'a stamped receipt of the Court of Torque', ethos: '...' }`
  and `test-outlaws.js`'s template count goes up by one.
- **Owed**: the sim rows (ride-along); X5 Godot (captured packs, after PR 34 is on `main`); sub-camps drawn on a page.

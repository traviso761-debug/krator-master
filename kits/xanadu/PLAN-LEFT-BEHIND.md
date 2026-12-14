# BF-15 the Left-Behind: a small outlaw band hiding in Godshearth (proposal, 2026-12-14)

Travis, 2026-12-14: *"can we scope ... a small group of outlaws that hides out in godshearth"*. A proposal only: nothing is
built. Every name, number and piece of lore below is ***proposed*** unless it cites a plan or the map. Section 9 holds the
open questions, each with the default this plan takes. The proposal doc for review: section 10.

## 0. In one paragraph

Eleven years ago (guess) the Rare Devisers' expedition broke Kāmp early before an early winter storm, and its master left a
work party of fourteen at the lava tube's upper workings to dig through the storm. He marched out, wrote them dead at
Thalaba's count and took their shares. They lived: the tube breathes warm air, and its upper end, where the caldera's ring
fault sheared it, makes a dry, warm cave in the north wall. They are **the Left-Behind** (Xanadui *Lēphṭ-Bihāinḍ*, the hired
men's ghost word), about **two dozen** now, led by **Touchstone** (*Ṭacsṭōn*), the expedition's assayer, who was left with
them. They dig rarities from the tube's upper reach, the same pipe the Devisers mine at its lower mouth. They also gather
hearth wax in winter, when the Grove works hardest and Kāmp is down to its keepers, and carry the take down the gorge to a
fence in Thalaba. They hide rather than fight, and they rob only the house that left them.

## 1. What is settled (the plans and the map this stands on)

- **Godshearth** (`biomes/godshearth/PLAN.md`) is a caldera in the Godthrone's south flank. Its floor is at 3.6-4.1 km
  under 1.0 atm air, with walls of 3-4 km. The climate is the owner's ruling of 2026-11-09: mild days and frosty nights,
  +7 °C on the floor and +4 °C on the 4.1 km bench, the walls cooling at 6 °C a km. "Nobody lives in the caldera"
  (section 5).
- **Kāmp**, the Devisers' camp (`settlements/devisers-camp/PLAN.md`; owner's answers 2026-11-16): 150 people in the
  expedition window at the lake's outlet, px 839,1398. It has a stone core, a strongroom, sulfur sheds, a wax store and
  a watch tower, and 6-8 keepers through the winter. Its make is 90 t of sulfur, 40 t of hearth wax and 60 rarities.
  **The rarities come from the lava tube's mouth**, 8 km east.
- **Thalaba** (`settlements/thalaba/PLAN.md`; names agreed 2026-11-16): 2,400 people at the gorge's mouth. The Sultan
  takes a tenth of every Godshearth haul and a fifth of the rarities, counted at Thalaba. Its wards include Briḍj (the
  bridge ward, where the expedition musters) and Salphar (the diggers' hamlet). A Dalab mission of about 30 runs its own
  party to the Grove (`settlements/dalab-camp/PLAN.md`).
- **The lava tube** `tube_god_ssw_14` (`tools/scale-model/model/data/tubes.json`) is 50 m wide, 32 m high and 60 m deep,
  in tibasalt, state `geothermal`, uninhabited. Its path runs 840,1282 > 834,1312 > 830,1342 > 836,1372 > 843,1398, and
  its cavern `cav_god_brine_throat` lies under the lake.
- **The map along the tube** (read 2026-12-14 with `smodel.page.heights` at `fa9d348e5`; 5.1 px):

  | px | Ground | What |
  |---|---|---|
  | 834,1362 | 8,317 m | the flank above the wall (ice, 0.56 atm) |
  | 835,1367 | 6,510 m | the wall face |
  | **836,1368** | **~4,540 m** | **the slump bench under the wall: the proposed Cut End** |
  | 836,1372 | 4,190 m | the bench's foot |
  | 838,1380 | 3,969 m | the floor |
  | 843,1398 | 3,624 m | the tube's lower end and the Devisers' workings, 8 km east of Kāmp |

  The ground falls 3.8 km in about 12 km there. The tube's branch west (830,1342 > 778,1374) climbs back to 6-8.6 km: it
  is no way out.
- **The outlaw HQ base** `KCAMP.outlawHQ` (`core/camp/52-camp-outlaw-hq.js`, its contract `core/camp/PLAN-OUTLAW-HQ.md`;
  with PR 42's options and PR 46's herd as merged on `claude/project-thread-nxirtm`). It takes a faction's own stages
  (`o.stages`), a census by number, the shell form, `o.absent` for cages, fence, tribute and mounts, `o.vault`,
  `o.water`/`o.grain`, `o.areas` and `hazards.forge`. **A band of 16-32 needs no amendment** (section 5).
- **Ids:** BF-11 to BF-14 are taken on open PRs (37, 40, 42, 46). **BF-15** is free. The prefix **`lbh_`** is unused
  (`lb_` is taken in core/charactermodels).
- **Textures:** every family the band needs is already in the library: `rock.basalt.titanium`, `cloth.canvas.tent`,
  `cloth.felt`, `fibre.rope`, `wax.tallow`, `stone.flag.basalt`. The dry-stone (unmortared) walling gap is already owed by
  BF-04.
- A **touchstone balance** is already an Xanadu prospector's prop (`core/charactermodels/tools/garments/cultures/
  xanadu_society.py`), and there is an assay table in `godot/tools/build_xanadu_guild_stations.py`. The leader's tool exists.

## 2. Who they are (lore, *proposed*)

- **The stranding.** The story is about eleven years old (guess). That year's expedition master (the owner's to name;
  section 9 Q4) broke Kāmp a week early when the first storm came over the north wall. He ordered the upper-workings party
  to stay two more days, dig out a find, and follow. The gorge track iced shut behind the trains. At Thalaba's count he
  wrote the fourteen dead, and their shares went to the house.
  - The names of the fourteen are still painted on **Kāmp's shrine of the Decree**, where the expedition is blessed. The
    hired men leave wax there.
- **The winter.** The fourteen walked up the tube's upper reach to get out of the wind and found it warm. It is a
  geothermal pipe, and its sheared end in the north wall breathes warm, wet air on cold nights. They lived on the
  workings' stores, fin-mice and frost trunker. In spring they watched the next expedition come up the gorge, and chose
  not to go down to it.
- **Now** they number **24** (range 16-32): nine of the fourteen still living, wives and sons smuggled up from Salphar, and
  a few hired men who "died in the tube" on later expeditions. They take no captives and keep no toll. They kill only to
  stay hidden, which has happened twice. Thalaba's diggers tell of ghosts at the north wall. Salphar's widows know
  better.
- **Their grievance is with the house, not the Sultan.** They steal from the Rare Devisers and from no one else. They
  still pay a tenth to the shrine, in wax, because the hired men always have.
- **Touchstone** (*Ṭacsṭōn*), the boss. He was the expedition's assayer of rarities, left with the party because he was
  the one who could say whether the find was worth the storm. He kept the house's touchstone and balance, and every theft
  is weighed and written on it, so he can say the house is paid back to the grain. His debt-book is the band's law: what
  the house owes the fourteen, and what has been taken against it. **When the book balances, he says, they will go
  home.** It never balances. A quest can make it.
- **The lieutenants** (*proposed*; nicknames in the hired men's English-loan style):
  - **Soft-Step** (*Sāphṭ-Sṭep*), the crust-walker and head scout. She was one of the fourteen, and knows which sinter
    holds a man and which nights the gas lies in the hollows.
  - **Ox-Bell** (*Āks-Bēl*), the carrier and quartermaster. He runs the winter carry down the gorge and knows Kāmp's
    keepers by their debts.
  - **The fence, Widow Marrow** (*Wiḍō Mārō*), in Salphar. Two of the fourteen were her sons, and one still lives. She
    sells the wax as "old stock" and the rarities through the Dalab mission's back door. She never comes up.
- **What they take** is light and dear, what one man can carry down a gorge:
  - **rarities** from the tube's upper reach. The Devisers mine the lower mouth of the same pipe, so a good year for the
    Left-Behind is a thin one at Kāmp.
  - **winter hearth wax** from the Grove. The Hearths work hardest on clear winter nights (`HEARTH.work`; the Godshearth
    plan, section 3), so the best wax of the year falls when the Devisers have gone (*proposed*; the Hearths kit's to
    confirm).
  - **no sulfur**: it is heavy and cheap.
- **The year.**
  - **Summer** (the expedition window, southern 302-57): they lie in. They dig the tube by wax-lamp, keep to the Cut End,
    and let the steam plume over the mouth hide their warmth. Once in a few years one of them walks into the tent field as
    a hired man, for news.
  - **Winter**: they own the caldera. Wax in the Grove at dawn, the carry down the gorge past keepers who take a cake of
    wax to look away, and grain back up from Salphar.
- **Neighbours.**
  - **The Dalab genepriests** know them, and quietly buy winter cuttings and notes on the Grove. The mission's party
    never sees winter (*proposed*).
  - **The Black Ninth** (BF-11) are about 550 km south-east, past the Twins: no tie.
  - **The Sultan's assessors** care only that the rarities skip the Fifth.

## 3. The hideout: the Cut End (*Kaṭ-Ēnḍ*), px ~836,1368

- **What it is** (my lore; the map's tube is drawn whole): when the caldera fell 3 km, its ring fault sheared the tube. The
  upper reach stayed in the wall, and its cut end opens in the wall face. The talus of the slump bench lies at
  **~4,540 m** below it (0.91 atm). The mouth is the tube's own section, 50 by 32 m, about 40 m up the face from the
  talus (guess).
- **Its climate.** The bench is cold: Dwb to Dwc, about +2 °C mean at 4.5 km on the owner's lapse, with nights to -15 °C
  and snow lying half the year. **Inside, the tube's draught keeps 12-16 °C all year** (guess, from `geothermal`). On cold
  mornings a steam plume stands over the mouth. It is a natural tell, and it hides the band's own warmth.
- **Distances** (5.1 px x 2 km): Kāmp 60 km; the Grove 40 km; the hot lake's north shore about 48 km; Godshearth station 3,
  the North Wall (848,1375), about 28 km east along the bench.
  - **Station 3's page is the nearest drawn ground.** The Cut End could sit on a second page of the bench, or on that one.
- **The way in** is a rope-and-peg way from the talus to the mouth's lip, pulled up at night. There is no other way.
  Upstream the tube climbs under the flank into ice and thin air (8.3 km at 834,1362). It is choked a few kilometres in,
  which is where the diggings are.
- **Dangers it holds** (Godshearth section 6, `KHAZ`):
  - `gas` pooling in the tube's low bays on still nights. The band keeps caged fin-mice as their warning.
  - `heat` at the vent crack they forge on.
  - `fall` on the rope way.
  - `crush` in the propped diggings.
- **No black voids** (Travis, 2026-12-10). Every opening the band made has a door, curtain, shutter or screen:
  - the mouth's screen wall has a plank door under a felt curtain;
  - the bays have canvas hangings;
  - the lantern ports have shutters.

  The tube beyond the last bay is natural cave and is lit by the band's lamps where they work.

## 4. The pieces (the kit, prefix `lbh_`, *proposed*)

They build from what an expedition carries and what the wall gives: dry-stone tibasalt, expedition canvas, felt, rope,
pit-props of the introduced timber Kāmp hauls up, and hearth wax for light. The look is a Xanadu work camp gone feral:
the Decree's wheel scratched on the canvas, prayer flags of tent rag, no paint.

| Key | Slot | What |
|---|---|---|
| `lbh_screen` | gate | a dry-stone wall 4-5 m high across the mouth's floor, faced with ash-dark rubble to read as talus from below. It has a plank door under a felt curtain, and a canvas baffle on poles above to hold the warm air |
| `lbh_ropeway` | kit | the rope ladders and iron pegs up the 40 m face, a hand winch at the lip for loads, and a haul bag |
| `lbh_lip` | lookouts | at the lip: a shuttered wax lantern, a slit in the screen and a seat of felt |
| `lbh_cairn` | lookouts | on the bench 1-2 km east, over the floor: a man's hide of stacked slabs and a mirror |
| `lbh_lamphall` | beds | sleeping alcoves of tibasalt slabs and canvas along both walls of the second bay. Hearth-wax lamps in niches, rag rugs, the children's corner |
| `lbh_touchroom` | boss | Touchstone's alcove: a slab bed, the debt-book on a lectern, a felt hanging painted with the fourteen's names |
| `lbh_scale` | vault | the assay bench with the house's touchstone and balance, wax-sealed jars of rarities and a small silver chest, behind a plank door |
| `lbh_store` | store | wax cakes stacked like bricks, grain jars, dried trunker meat, a salt crock and lamp wicks |
| `lbh_ventforge` | forge | a vent crack in the tube floor walled into a hearth, with a bellows of hide and an anvil stone. It doubles as the steam bath. Hazard `heat` (and `gas`), not `fire`: no smoke leaves the tube |
| `lbh_cistern` | kit | a drip pool of meltwater from the roof, dammed in a tibasalt basin |
| `lbh_mice` | kit | wicker cages of fin-mice hung at the low bays: the gas warning |
| `lbh_namewall` | kit | the fourteen's names cut in the tube wall, the five dead marked with wax drips, and the later dead below |
| `lbh_diggings` | kit | the workings upstream: pit-props, a plank barrow way, rubble sorting screens and a wax-lamp line |
| `lbh_waxhide` | lie-up | at the Grove: a scrape under a fallen hearth stalk, roofed with canvas, for the dawn gatherers |
| `lbh_gorgecache` | lie-up | in the spillway gorge's wall above the road: a stash niche behind a slab door, where the carry waits for a clear night |

Absent (`o.absent`):
- **cages**: they take no captives.
- **tribute**: they keep no toll; they want nobody to know.
- **fence**: Widow Marrow sells in Salphar.
- **mounts**: they walk, and the rope way takes no beast. Section 9 Q11 offers three pack yaks instead.

## 5. On the outlaw HQ base (`KCAMP.outlawHQ`, no amendment)

```js
KCAMP.leftBehind.hq = function (o) { return KCAMP.outlawHQ({
  id: 'bf15-cut-end', world: o.world, faction: 'BF-15', prefix: 'lbh_',
  stages: {hiding: [16, 24], 'dug-in': [24, 32], kept: [16, 32]},   /* the band's own; shattered stays the base's */
  stage: o.stage == null ? 'hiding' : o.stage,
  census: {total: 24, roles: {boss: 1, lieutenants: 2, raiders: 12, scouts: 3, smiths: 1, cooks: 1, followers: 4, captives: 0}},
  captives: 0,
  absent: {cages: 'they take no captives', tribute: 'no toll: they hide', fence: 'Widow Marrow sells in Salphar',
           mounts: 'they walk: the rope way takes no beast'},
  site: {form: 'shell', x: 0, z: 0},
  shell: BAYS,                                  /* the tube's bays from the mouth up: below */
  fills: {gate: {fill: 'piece', key: 'lbh_screen'}, boss: {fill: 'piece', key: 'lbh_touchroom'},
          vault: {fill: 'piece', key: 'lbh_scale'}, forge: {fill: 'piece', key: 'lbh_ventforge'}, ...},
  kit: [{kind: 'lbh_ropeway'}, {kind: 'lbh_cistern'}, {kind: 'lbh_mice'}, {kind: 'lbh_namewall'},
        {kind: 'lbh_diggings', need: {area: 400}, hazard: {kind: 'crush', gap: 6}}],
  hazards: {forge: {kind: 'heat', gap: 8}},     /* a vent hearth: no fire, no smoke */
  water: 0,                                     /* the cistern */
  storeDays: 120,                               /* a winter's grain: the gorge may be shut (guess) */
  goods: {'hearth wax': 600},                   /* the winter's gathering before the carry (guess) */
  density: {'hearth wax': 900, rarities: 3000},
  vault: [['silver', 36], ['rarities', 40]],    /* 1.5 kg a head; ~10 pieces awaiting the carry (guess) */
  containers: CONTAINERS                        /* the jars, the crocks, the wax stacks as drawn */
}); };
```

- **The bays** (`o.shell`, the tube's floor of about 50 m by bay depth). These are guesses to measure on the drawn tube:
  1. the mouth: 1,500 m², with the screen, the lip and the rope way's head;
  2. the lamp hall: 1,600 m², with the beds and the boss;
  3. the scale bay: 600 m², with the vault behind its own canvas wall;
  4. the warm gallery: 1,000 m², with the store, the cistern and the vent forge where the crack is;
  5. the low bays: 1,000 m², with the mice;
  6. the diggings.

  The base's two-pass sizing (the Black Ninth's `88zi`) fits them.
- **The sizes** at 24 (the base's `TUNE`):
  - beds 24 x 3.5 = 84 m²;
  - grain 24 x 0.6 x 120 = 1,728 kg (2.3 m³);
  - wax 600 kg (0.7 m³);
  - the vault's silver 36 kg.

  Every one is small against the bays: the tube is far bigger than the band, which is the point. The rest of it is dark
  cave they never light.
- **Stages.**
  - `hiding` 16-24 is the default; `dug-in` 24-32 comes after a good decade.
  - `shattered` is the base's: the Devisers find the Cut End and burn the screen. The names stay on the wall.
  - **`kept`** is their own end state (section 6).
- **Lie-ups.** Kept small, on `KCAMP.outlawCamp`, one `KCAMP.CULTURES.left_behind` row:
  - band 3-8;
  - keys `lbh_waxhide` and `lbh_gorgecache`;
  - formation `line` (a scrape and a niche, not a ring);
  - `mountsPer` 0.
- **The rules hold as they are:**
  - `census` holds, with captives 0;
  - `absent` holds, with no captives and no mounts;
  - `shell` holds, every slot in a bay;
  - `hazard` holds: the vent forge's heat gap of 8 m clears the beds in another bay.

## 6. The sim (*proposed*)

- **`SIM.OUTLAW_TEMPLATES['BF-15']`** (`core/simulation/77-sim-6-outlaws.js`):

  ```js
  {id: 'BF-15', kind: 'bandit', name: 'The Left-Behind', bossTitle: 'Touchstone', zone: 'godshearth', hqPx: [836, 1368],
   wants: ['grain', 'salt', 'cloth', 'tools', 'lamp-wick'], fenceSell: ['hearth wax', 'rarities'],
   allyPolities: ['dalab'], rivalPolities: ['devisers'],
   ethos: 'an expedition work party written dead; they rob only the house that left them'}
  ```

  `test-outlaws.js` counts the templates (16 today) and moves to 17.
- **The coupling.** The band's take comes off Kāmp's make (`T.expedition.make.rarities` in `core/region/data/xan-tune.js`):
  - 6-10 rarities a season off the 60, drawn per season from `KRAND`, as an opt-in term.
  - Their winter wax is new make, sold in Salphar and counted in nobody's tenth: the Sultan's assessors' grievance.
- **Crimes, not raids.** They take nothing on a road (`KCAMP.raid` is not used). Their marks in `SIM.crime` are poaching
  the royal licence, smuggling past the count, and the winter keepers' bribes. The bounty is the Rare Devisers' own,
  quiet and private (Tier 2), "for the theft of the house's touchstone".
- **Their own end state, `kept`.** The player brings the debt-book to Thalaba's count, or the master's own ledger from
  Theodiga, and the house is shamed into it. The fourteen's shares are paid, and the band becomes **Kāmp's winter crew**,
  the keepers the camp needs. The Cut End stands as their winter house. The base's `bought-back` is close; `kept` is the
  band's own name for it.
- **Stance toward the player** (scope section 5):
  - `pass_holder` is meaningless (they keep no toll);
  - `associate` opens Widow Marrow, through a Salphar errand;
  - `sworn_ally` makes them guides in the caldera: crust-walking and the gas nights.

## 7. Steps (if built; none started)

| Step | What | Files (*proposed*) |
|---|---|---|
| **LB0** | the scope row and the lore: `LORE.md` beside Thalaba's entry, the BF-15 row in the bandits scope | `LORE.md`, `core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` |
| **LB1** | the camp side: the row, `KCAMP.leftBehind.hq` on the base (no amendment), the bays, the containers; a node test (census, absent, shell, hazards, the stores in the jars) | `core/camp/outlaws/59-camp-left-behind.js`, `test-camp-left-behind.js` (opt-in: no page changes bytes) |
| **LB2** | the pieces: the 15 keys on the Xanadu kit's helpers with the library's basalt, canvas, felt, rope and wax; the tube's section as a shell to stand them in | `kits/xanadu/extra/88zl-lbh-mat.js`, `88zm-lbh-pieces.js`, on the Xanadu bandits page (`build.py --bandits`, BF-11's) |
| **LB3** | the HQ laid: the Cut End def, the record's slots in the drawn tube, the rope way on the face; `verify.py --assert` (no voids, every slot in a bay, nothing floats) | `88zn-lbh-hq.js` |
| **LB4** | interiors: the alcoves furnished from the Xanadu set's poor chains; `tools/asbuilt` on the page | `kits/interiors/sets/xanadu.js` (rows only) |
| **LB5** | the sim: the template, the coupling to Kāmp's rarities, the bounty | `core/simulation/77-sim-6-outlaws.js`, `core/region/data/xan-tune.js` |
| **LB6** | Godot: the captured pack, once PR 34's tools are on the branch | `tools/modhouse/adapters/left-behind.js` |

## 8. Core adoption (the working rules)

| Need | Module |
|---|---|
| the HQ programme, stages, absent slots, shell bays | `core/camp` 52 (`KCAMP.outlawHQ`), the lie-ups 50 (`KCAMP.outlawCamp`) |
| every draw | `core/rand` (`KRAND`, seeded by world, id, index and salt) |
| placement registered before drawing | `core/tags` |
| hazards | `core/hazard` (`KHAZ`: gas, heat, fall, crush) |
| materials | `core/materials` library through `kits/xanadu/materials.json` |
| goods held | `KCAMP.outlawHQ.holds` with the drawn containers (`godot/krator/CARGO.md`) |
| interiors | `kits/interiors` with the Xanadu set |
| the tube's warm draught and the steam plume | `core/atmos` / `KTHERM` (the Godshearth kit's vent bake), not a new field |

No new PRNG, noise, camera or sky. Nothing ruined is drawn until `shattered`, and then `KRUINS.watch` holds the burnt screen.

## 9. Open questions for the owner (each with its default)

1. **Who are they?** Default: a work party stranded and written dead by an expedition master, about eleven years ago.
   *Alt:* deserters from the Devisers' guard; or Salphar diggers who went up on their own.
2. **The name.** Default: **the Left-Behind** (*Lēphṭ-Bihāinḍ*). *Alt:* the Written-Dead; the Wintering; the Banked
   Embers.
3. **The leader.** Default: **Touchstone** (*Ṭacsṭōn*), the stranded assayer and keeper of the debt-book. *Alt:* a digger
   foreman, *the Gāphar Who Stayed*.
4. **The master who left them.** Default: alive, and now the Rare Devisers' factor at Thalaba, which is the quest's
   villain. His name is the owner's.
5. **The hideout.** Default: **the Cut End** at ~836,1368, the tube's sheared upper end in the north wall. This needs the
   lore that the ring fault cut the tube (the map draws it whole). *Alt:* a hide in the Grove; a niche in the spillway
   gorge.
6. **The size.** Default: 24 (16-32).
7. **What they take.** Default: rarities from the tube's upper reach and winter hearth wax; no sulfur.
8. **The fence.** Default: Widow Marrow in Salphar, the mother of two of the fourteen.
9. **Kāmp's winter keepers.** Default: bribed in wax, they look away. *Alt:* they don't know.
10. **The Dalab mission.** Default: it knows, and buys winter cuttings and notes. *Alt:* it doesn't know.
11. **Mounts.** Default: none. *Alt:* three pack yaks wintered on the bench, which would need a beast path in place of the
    rope way.
12. **Arms.** Default: slings, two crossbows from Kāmp's guard store, and picks. No powder.
13. **The end state.** Default: their own `kept` (paid, made Kāmp's winter crew), beside `shattered`.
14. **Where the kit lives.** Default: `kits/xanadu/extra` 88zl-88zn on the Xanadu bandits page, beside the Black Ninth.
    *Alt:* a target on Kāmp's page once that is built.
15. **The sim coupling.** Default: 6-10 of Kāmp's 60 rarities a season go to the band.
16. **Is the winter wax real?** Default: yes. The Hearths work hardest on winter nights, so winter's wax is the year's best
    (the Hearths kit to confirm).

## 10. The proposal doc

https://claude.ai/artifact/KExnpYEjaJ62nWq57EwRtq

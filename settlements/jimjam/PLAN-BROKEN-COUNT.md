# The Broken-Count (BF-02): the bandit kit plan (BKCMOD)

Proposal, 2026-12-14 (the owner asked: "scope broken count"). Nothing is built. The proposal doc with the open questions
is https://claude.ai/artifact/FBrSnd19vYdq69zCWZQnD2 ; this file is its working copy for the build. Every name and
number marked *proposed* waits on the owner.

## 1. Who they are

`core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` row `BF-02`; the lore is `LORE.md` 6.14 (the Wanderer, the Eighty-One
heresy, the Day Outside, the counts, birth-readings "what you were fired from").

- The armed core of the **Eighty-One heresy** (the true great cycle is Frost and the Wanderer meeting every 81 years, so
  the New Fire has been lit wrong for centuries) joined by **runaway debtor families** fleeing Jimjam's tax-farmers. If
  the counts are broken, every debt dated by them is void.
- **The Eighty-One Fire-Brands** (*Ēṭṭi-Van Faiyar-Birānḍu*): the sworn fighters, capped at 81 (*proposed*). The rest are
  the debtors (*the Uncounted*), who farm and do not fight.
- Ethos (scope): rob nobles, tax carts, Roketstad and Skywatch instruments; burn ledgers, smash guild crates; feed
  starving travellers; shelter fugitives from the Eternian Censorate.
- People (*proposed*): boss **Nōbaḍi, the Uncounted** (*Ankaunṭaḍu*; born on the Day Outside, an expelled day-keeper who
  read the Wanderer through smuggled Republican glass); **Tally-Snap** (ledgers and the tally press), **Cinder-Eye** (the
  sighter, the Notch), **Ember-Wife Kaḷḷi** (the Second Hearth), **Free-Bowl Raghu** (debtors' elder, the dole); fence
  **Grandad Pālmu**, black-almanac seller in Serai.

## 2. What makes the kit distinctive

1. **Fired caves**: rooms dug into the cleft's marl and fired in place on brush and stolen ledgers until the walls turn
   ceramic (a real technique: fired-in-place earth houses). Jimjam's dense air burns hot on little fuel (LORE 6.14).
2. **Built from burnt debt**: ledger ash is the glaze; an initiate is "re-fired" in a room fired on their own ledgers.
3. **The 81 lamp niches**: one per sworn Brand; the lit count is the band's strength, readable from the mouth at night.
4. **The Burning Post and ledger pyre**: the toll is ledgers, burnt on the road (prop idea `bdt_ledger_bonfire_tally_press_rig`,
   `openworld/xanadu-sphere/handoffs/notes/bandits_screamers_mercs_audit.md`).
5. **The Second Hearth and the Notch**: a fire never relit from the temple, under a sighting notch with a lens stand.

## 3. Where

Scale Model 5.1 (2 km a px; heights from `smodel.page.heights`). The sim's `hqPx` [785, 512] is the divide between
Jimjam's lake and Lake Serai at +1,549 m; the polity highway Serai to Jimjam (`supp.seu6y74bg8`, 168 km) passes at 786,510
and a dirt road from the Ardent side (`supp.sn6y4sx8tr`) joins at 794,510. North of it the massif rises to +3,734 m
(782,482), with Skywatch (776,470, +3,745 m) on its far side. Proposed HQ: a cleft in the massif's south face, mouth
~783,508 (~+1,680 m), head ~782,505 (~+2,300 m), about 7 km north of the highway. The cleft is narrower than a map cell:
it is placed on the real scarp, not read off the map. Sub-camps: Watchers' Shelf on the Jimjam-Skywatch highway, Rim Cave
on the Dilihan-Jimjam highway (scope: "Cut rim & Skywatch pass").

## 4. The HQ on KCAMP.outlawHQ

`core/camp/52-camp-outlaw-hq.js` (on `claude/project-thread-nxirtm`), `canyon` form, no amendment. `o.census.roles` keeps
the fighters (lieutenants, raiders, scouts, smiths) at most 81, the rest `followers` (debtors). Fills: gate (fired-brick
screen wall), tribute (the Burning Post), fence (almanac stall at the saddle), lookouts (the Notch; a niche-gallery post),
beds (fired caves; JJMOD yard houses), store (fired-cave granaries, CARGO rule), forge (kiln row, fire hazard), mounts (a
beetle pen, 0.15 a rider, guess), cages (the Counting House: tax-farmers for ransom), vault (sealed cave), boss (Nōbaḍi's
cell). Kit slots: `bkc_niches`, `bkc_pyre` (fire hazard), `bkc_hearth`, `bkc_notch`, `bkc_dole`, `bkc_refuge`.

## 5. The kit

BKCMOD (prefix `bkc_`: `bc_` is Beacon's) wraps JJMOD (`settlements/jimjam/extra/88p`-`88r`, PR 30) as LRMOD wraps
HLFR_MOD. Files `settlements/jimjam/extra/88s` (record), `88t` (planner), `88u` (drawer), `88v` (BKCFIX pieces); page
`tools/build.py settlements/jimjam --broken-count` -> `dist/jimjam-broken-count.html` on JJMOD's page contract.

- Frames: `cave` (1-3 fired rooms behind a brick front, rock roof, vent cowl), `cavebank` (2-6 caves on a terrace),
  `dome` (rammed spoil fired in place). Debtors: JJMOD `yard`, `kiln`, `handu`, poor.
- Axes: `firing` (raw, skinned, glazed: inner material and soot flare), `wheel` (JJMOD's `fired` tint plus a `broken`
  wheel: three wheels with snapped spokes and a tilted fourth loop), `state` (+ `shattered`, `abandoned`).
- Parts: `frontSpoil`, `frontScreen`, `doorPlank` with the wheel, `winGut`, `winShutter`, `ventCowl`, `nicheRow`. No
  black voids (the owner, 2026-12-10): every opening has a door, shutter or gut pane.
- Pieces (`bkcf-<piece>`): gate wall, Burning Post, pyre and ash heap, 81-niche gallery, Second Hearth, Notch, Free Bowl,
  kiln row, beetle pen, almanac stall.
- Texture gaps for `core/materials/PROMPTS-NEEDED.md`: vitrified fired-earth wall; ledger ash.

## 6. Sub-camps, sim, end states

- `KCAMP.CULTURES.broken_count` (band 12-30, `bkc_camp_*`) on `KCAMP.outlawCamp`, each with a small Burning Post.
- `SIM.OUTLAW_TEMPLATES['BF-02']` additions (all-builds rebuild): `tollGood: 'ledgers'`, `dole: true`,
  `shelters: 'censorate-fugitives'`, `campRow: 'broken_count'`, `strength: 5`; fence goods black almanacs and lenses
  (densities owed).
- They raid on good days (caravans wait for them) and burn the year's ledgers on the Day Outside, every niche lit.
- Stages: base `foothold`/`established`/`surge`/`shattered`; own `jubilee` (debt jubilee or the Outside school wins: the
  Brands disband, the debtors stay) and `second-fire` (the Brands march to light a second New Fire).
- Quest hook: the Raja's Eye (LORE 6.14) names the Eighty-One heretics; the Notch waits for the lens.

## 7. Steps

- BK0 `88s` BKCMOD + node test (fighters at most 81).
- BK1 planner, drawer, page, `verify.py --assert` and `--interiors`, as-built adapter in `ASBUILT_NIGHTLY`.
- BK2 BKCFIX pieces.
- BK3 `core/camp/outlaws/<next free>-camp-broken-count.js`: `KCAMP.brokenCount.hq` (canyon), the sub-camp row, a test.
- BK4 the HQ composed on the page in a synthetic cleft, every stage (lit niches by census).
- BK5 sim row and texture prompts (all-builds rebuild).
- BK6 Godot pack (needs PR 34's draw-list tools).

## 8. Open questions (defaults in the doc)

Band make-up; names; the 81 cap; fired caves; date of the next Frost-Wanderer meeting; site; path to Skywatch; a stolen
lens now or not; the door sign; mounts; captives; end states; new fence goods; ties to the dam-basin exile bands; kit home.

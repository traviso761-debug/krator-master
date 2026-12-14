# The Hull-Breakers of Boatmurder (BF-01): the bandit kit plan (2026-12-14)

A proposal: nothing is built. The proposal doc with the lore and fifteen open questions, each with a default, is
https://claude.ai/artifact/T6zjrTYRUB6ZKzTgx1jV8n . Section 0 will record what was built once the build starts.

Travis (2026-12-14): "fully scope hull breakers". Fixed before this plan (Travis, 2026-12-09): Boatmurder (px 766,404 on the
5.1 map) is an anarchic free town of about 2,000 in a pile of grounded lake boats, ruled by an elected Admiral who takes the
title tongue in cheek, and increasingly taken over by the Hull-Breakers, to many settlers' consternation. The scope row is
`core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` `BF-01`; the sim template is `SIM.OUTLAW_TEMPLATES['BF-01']`
(`core/simulation/77-sim-6-outlaws.js`). Everything else here is proposed, at its default, until Travis answers.

## 1. The faction (proposed)

- **Origin**: the breakers' yard's cutting gangs, who cut Ancient alloy out of the hulks for Jimjam's scrap trade. The first
  naval coats came out of the grounded submarine's sealed slops lockers; the originals are relics worn by the captains, the
  rank and file wear lampblacked sailcloth copies with buttons cut from hull rivets.
- **Two admirals**: the town's elected Admiral (Nan Purslane, keeper of the water tanks) holds the assembly bell, the harbour
  toll and the tanks; the Breakers' Lord-Admiral of the Dry Fleet (Hesketh Tallow, the Tallow Admiral) means to win that
  election. The settlers who back the Admiral are the Bell Party.
- **Ranks**: Lord-Admiral; Commodore (Ishani Gant, the Cutter: the breaking yard, the forge, the alloy); Purser (Dov Ammar,
  Old Ledgerneck: the pass-office, the dues, the tribute); Master-at-Arms (Brannagh Coil: the Brig, the enforcers);
  Sailing-Master (Wend Ferro: the land-yachts); 5 to 9 Deck-Captains, one per held deck (the scope's duel targets); bosuns,
  mates, ratings, powder-boys; settlers in debt serve as pressed men.
- **Trade**: Dry-Dock Tonnage Dues, paid by the ton at the harbour or a sub-camp's toll house for a season's pass-token (a
  hull rivet in a brass collar: `core/charactermodels/data/props.json` already has the hull-rivet tally ring); alloy and
  spirits fenced; spirits run north to the Yeti country (guess: the High Chief's council bans lowland drink).

## 2. The HQ: the Bone Dry

The Ancient Port kit's submarine (`kits/port/src/87-sl-b-sub.js`, `slSub`, `SLS` L 150 m, R 6.5 m), read in place at decay 1
and grounded as `biomes/dambasins` grounds the port kit's vessels (heel and pitch from the slope, burial from the silt), in
`NBGRAVE`'s dredged channel about 300 m below the breakers' yard: silted to the casing on the port side, listing about 12
degrees. `KCAMP.outlawHQ({site: {form: 'shell'}, shell: [...]})` with the compartments as bays:

| Compartment | Slot |
|---|---|
| torpedo room | `vault` (the Strongroom; tubes plated shut) |
| forward berthing | `beds` (the captains) |
| control room and the sail | `boss` (the great cabin; the sail a lookout) |
| wardroom and mess | `hbk_wardroom` (kit slot) |
| central compartment | `store` (water, grain, spirits, cut alloy; CARGO-bounded containers) |
| reactor compartment | none: the Cold Heart, welded shut, taboo |
| machinery space | `cages` (the Brig) |
| engine room | `forge` (vented through a cut, 20 m or more aft of every bunk) |

Outside: `gate` a `rampCut` with a plate door through the buried side, `tribute` a post at its foot, `fence` a trading hulk
at the channel's mouth, `mounts` yacht slips and camel lines on the channel floor, `lookouts` the sail and two posts on
stranded hulks. **The Wardroom decks**: the pile's hulks nearest the channel held outright (breakerShare 1), joined to the hull
by one guarded gangway; the rank and file sleep there. No dark voids: every hatch, port and cut has a cover, door, shutter or
hide.

## 3. Sub-camps and the Dry Fleet

- Sub-camps are `DLFBM.wreckCamp` (12 to 30, hulk steads, claims, a toll house) pitched by `KCAMP.outlawCamp` from a
  `KCAMP.CULTURES.hull_breakers` row (keys `hbk_`). First two: **Breach Gate** on Boatmurder's 108 km dirt road
  (`openworld/roads-supplement-gemini.json` `supp.srg92iy8js`, to px 738,458) where it leaves the bed; **Serai Reach** on the
  east bed toward Serai (826,478). Later: **Palewharf Run** (toward 565,604) and **North Still** (the spirits run). Every place
  a guess until surveyed.
- **The Dry Fleet**: land-yachts on the playa and salt flats (scout, raider, freighter rigs; 4 to 6 raiders; a bed bounded
  by the CARGO rule), 6 to 12 at the HQ by stage; bactrian camels and horses off the bed.
- **The plank**: the honour duel with a Deck-Captain, on a gangway between two hulks over a 6 m drop; a win takes the deck back.

## 4. The sim

`SIM.OUTLAW_TEMPLATES['BF-01']` gains a host town (`boatmurder`) and two end states named in `o.stages`:

| Stage | HQ census | Town share | Notes |
|---|---|---|---|
| `foothold` | 60-80 | 0.2-0.4 | the hull and two Wardroom decks, one sub-camp |
| `established` | 80-120 | 0.4-0.6 | today (DLFBM's default share 0.55), two sub-camps |
| `surge` | 120-150 | 0.6-0.8 | up to four sub-camps, free settlers bar their doors |
| `admiralty` | 120-150 | 0.8-1 | the vote won: bell, harbour toll and tanks theirs |
| `commissioned` | 80-120 | holds | Jimjam's letters of marque (`SIM.issueMarque`), in place of `bought-back` |
| `shattered` | 0 | to 0.1 | the Lord-Admiral taken or killed |

The share drifts each season with the zone's orderliness and the stage; `DLFBM` deals it per deck by distance from the hull.
The election: once a year at the bell (midsummer, guess), won outright above 0.5, otherwise by a roll weighed by the vault's
silver. A won duel or a settler revolt takes decks back. Inert unless a world calls it; Voth's stocks proof unchanged.

## 5. Files and reuse

Prefix `hbk_` (`hb` is `kits/port`'s haven). The kit lives beside Boatmurder; never bundled into biome pages.

| File | What | Tag |
|---|---|---|
| `kits/dilihan/extra/88w-dil-hullbreakers-record.js` | `HBK`: ranks, census by rank, compartments as bays, the HQ call | `[G data]` |
| `kits/dilihan/extra/88x-dil-hullbreakers-hull.js` | the Bone Dry grounded, its cuts, its hollow compartments | builder |
| `kits/dilihan/extra/88y-dil-hullbreakers-pieces.js` | yard pieces, the land-yacht, the plank, the Cold Heart | builder |
| `kits/dilihan/extra/88z-dil-hullbreakers-defs.js` | defs `dil_hbk_*`, the `hull-breakers` row on `--frontier` | builder |
| `core/camp/outlaws/57-camp-hull-breakers.js` | `KCAMP.CULTURES.hull_breakers`, `KCAMP.hullBreakers.hq` | `[G data]` |
| `kits/dilihan/tests/test-hull-breakers.js` | record, HQ, rooms, decks | |

Reused unchanged: `DLFMOD` bandit parts (`rampCut`, `gunPort`, `platePalisade`, `tollHouse`, `still`, `cuttingShed`,
`boardingNet`, `ensign`, `rankLamps`), `NBHULK`, `NBGRAVE`, `slSub`, `DLFBM.wreckCamp`. Small opt-in changes: `DLFBM.town`
`o.hold` (decks held whole, nearest the HQ first); `core/camp/52` a slot filled by a list of rooms (agree with the PR 38 and
PR 42 threads; take the union of their options).

## 6. Rules

- every required slot filled; captains' beds in the hull, the rest in the Wardroom decks; cages hold the captives;
- the forge 20 m or more from every bunk; the Cold Heart never a room;
- the hull and every hulk watched by `KRUINS` (nothing floats); everything registered in `core/tags` before it is drawn;
- every planned door cut (`KDOORCUT`) and read back by `tools/asbuilt`; no black void openings;
- placement from `KRAND` by id; store and vault within their drawn containers (CARGO rule).

## 7. Steps

| Step | What | Done when |
|---|---|---|
| HB0 | `88w` record, the `52` amendment, `test-hull-breakers.js` | 10,000 seeds a stage pass; `T.neg` for a missing cage, beds short, a forge by the bunks |
| HB1 | the Bone Dry drawn: grounded, cut, hollow, furnished | nothing floats; doors cut; asbuilt counts in budgets |
| HB2 | yard pieces, `DLFBM` `o.hold`, the whole HQ beside Boatmurder on `--frontier` | `verify.py --assert` passes |
| HB3 | the land-yacht, three rigs, slips | bed within the CARGO rule |
| HB4 | `57` row; Breach Gate and Serai Reach surveyed and drawn | lookouts see their roads |
| HB5 | the sim: host town, end states, drift, election | `test-outlaws.js` extended; Voth's proof unchanged |
| HB6 | Godot captured pack (PR 34's tools); `LORE.md` entry | |

Depends on PR 38 (`core/camp/52`) and PR 42 (its options): the build stacks on PR 38's branch, as the Tin-Skulls kit did.

# The pirate cove: the outlaw HQ contract's `cove` form (2026-12-14)

`core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` section 3 gives every pirate captain (`PF-01` to `PF-08`) a hidden cove
of 25 to 60 crew, 3 to 6 shanties, a careening beach, a mast-lookout and 1 to 3 hulls, built by a `KCAMP.pirateCove` that
does not exist yet. This plan makes it a form of the shared bandit HQ contract (`core/camp/PLAN-OUTLAW-HQ.md`, agreed by
the five bandit kits of 2026-12-14, on branch `claude/project-thread-z373z2`) instead of a second programme, so a cove and
a bandit hold are audited the same way.

**One module (Travis, 2026-12-14).** The lake pirates' thread and PF-02 Tei Lete's (`kits/islanders/PLAN-SEA-ROVERS.md`) each
wrote a `core/camp/53-camp-pirate-cove.js` at once; the merge of every kit PR keeps one, with both kits' options: the berths
one a hull (`rec.berths`, a hull's length from `len`, `L` or its kind), `o.areas`, `o.cagesAshore` (default afloat),
`o.fenceAt: 'landing'` (the lake coves), masked faces kept out of the front row and `hidden` faces past `site.screen`, the
strand as `rec.strand` and `rec.spine`. The rows stay opt-in beside it: `pirates/54` (PF-07, PF-08), `pirates/55` (PF-02).
One test covers all three: `node core/camp/test-camp-pirate-cove.js`.

The first two kits on it are the lake pirates scoped on 2026-12-14:

| Faction | Kit plan | Prefix |
|---|---|---|
| `PF-07` Lake Reavers (Lake Serai) | `kits/highlands/PLAN-LAKE-REAVERS.md` (`LRMOD`) | `lr_` |
| `PF-08` The Bargewreckers (Jimjam's Lake) | `kits/highlands/PLAN-BARGEWRECKERS.md` (`BWMOD`) | `bw_` |

This is a plan: nothing is built. It waits on `core/camp/52-camp-outlaw-hq.js` (the BF-06 Glass-Eaters thread is writing
it, branch `claude/project-thread-mycddp`). Whichever lake kit builds first writes `53` and its test; a change to the
HQ contract itself is agreed with the kits that use it.

## 1. The call

```js
KCAMP.pirateCove({id, world, faction, stage, hulls, census, site, kit}) -> the outlawHQ record, with
  site.form = 'cove', hulls:[{id, kind, L, sunk}], slots[...] each optionally carrying face
```

It calls `KCAMP.outlawHQ` with `site.form: 'cove'` and these changes, and returns the same record shape:

- **Census.** The cove's own band: `foothold` 25 to 35, `established` 35 to 50, `surge` up to 60, drawn once from
  `KRAND.hash(world, id, salt)`. Roles as the contract's, with `raiders` read as oars and `smiths` as shipwrights.
- **Berths.** The required `mounts` slot is sized by `hulls`, not by riders: one berth (a naust, a slip, a mooring, a
  sink-pen) a hull. A land band's beasts and a cove's hulls are the same slot: what carries the band.
- **The cove form.** A strand between water and slope, laid along a `spine` from the waterline up: `gate` and the berths
  at the waterline, `tribute` on the water or at the jetty's end, `store` and `beds` up the strand, `boss` and `vault` at
  the back, `lookouts` on the headland, a `forge` with its `hazard` gap downwind.
- **The face (optional).** A slot may carry `face:{fill}` beside its `fill`: what a passer-by sees when the cove is
  disguised (PF-08's fishing hamlet). A rule function keeps every slot whose hidden use must not show out of sight of the
  shore; `KCAMP.unmask(rec)` swaps the faces off. Kits that hide nothing ignore it.

## 2. Rules (plain functions, added to the contract's)

- one berth a hull, and no berth without a hull (a sunk hull counts);
- on `cove`, the `boss` is not at the waterline and the berths are;
- a slot with a `face` whose hidden part is marked `hidden` is not seen from the shore or the street (a sight test on
  the plan, the same ray test `KCAMP.lookout` uses);
- the census sleeps in `beds` less the captives, as the contract says.

## 3. Skiff posts

The scope's 1 to 2 strait skiff-ambush posts a cove are sub-camps on `KCAMP.outlawCamp`, one `KCAMP.CULTURES` row a
faction (`lake_reavers`, `bargewreckers`), with a smaller band than a bandit sub-camp: `band: [8, 16]`, a boat's crew and
its relief, and a `tribute` piece on the water.

Drawn on the lake pirates page (2026-12-14): `LPCOVE.post` (`kits/highlands/extra/88u-hl-lp-cove.js`) runs `KCAMP.outlawCamp`
with the berth (`post_berth`) taken out of the ring and laid at the water before the camp, since a skiff is not a pen; the
page loads `core/space` and `30-camp-pitch.js` for it. The row's pending boxes are answered by the pieces' measured sizes.

## 4. The test

`core/camp/test-camp-pirate-cove.js` on `tools/ktest.js`: over 10,000 seeds every required slot filled, berths equal to
the hulls, beds and cages matching the census, the cove's order held, faces hidden; `T.neg` with a fault and a fix for a
boss at the waterline, a berth with no hull, a forge beside the beds, a hidden part in sight of the shore.

## 5. As built (2026-12-14)

`core/camp/53-camp-pirate-cove.js` (`KCAMP.pirateCove`, `.validate`, `.RULES` berths, strand, faces, `.unmask`, `.TUNE`)
and `core/camp/pirates/54-camp-lake-pirates.js` (the rows `lake_reavers` and `bargewreckers`, band 8-16, and
`KCAMP.lakePirates.LAKE_REAVERS`, `.BARGEWRECKERS`, `.cove(F, o)`: each faction's fills, kit slots, faces, goods and hulls
by stage). The cove calls `KCAMP.outlawHQ` for the census and slots with its own stage bands, then re-lays every slot on
the strand (s from the waterline, `lat` across) and runs the HQ's rules and its own. Test `node core/camp/test-camp-pirate-cove.js`
(10,000 seeds a faction over every stage, a negative a rule). The drawn coves are `kits/highlands/extra/88u-hl-lp-cove.js`.

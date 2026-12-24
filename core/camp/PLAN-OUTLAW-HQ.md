# The outlaw HQ programme: the shared contract (2026-12-14)

The one base every bandit-faction camp kit fills, so a faction's HQ is written once in `core/camp` and each kit only
says what its pieces are. Agreed between the five bandit kit plans scoped on 2026-12-14:

| Faction | Kit plan | Prefix |
|---|---|---|
| `BF-04` Red-Chalk Reivers | `kits/highlands/PLAN-REIVERS.md` | `rv_` |
| `BF-05` Salt-Thirsters | its own plan (`STHMOD`) | `sth_` |
| `BF-06` Glass-Eaters | its own plan | `ge_` |
| `BF-07` Tin-Skulls | its own plan | `ts_` |
| `BF-11` Xanadui highland band (new) | `kits/xanadu/extra` (`XBMOD`) | `xb_` |
| `BF-13` Goldclaws | its own plan (PR 42) | see its plan |

This is a plan: nothing is built. **Whichever bandit kit builds first writes `core/camp/52-camp-outlaw-hq.js` and its
test to this contract**; the others follow it, and a change to the contract is agreed among the kits that use it.

## 1. What exists

`core/camp/50-camp-outlaw.js`: `KCAMP.CULTURES.outlaw` (a generic sub-camp row, band 10 to 30, keys `ol_tent_chief`,
`ol_tent_family`, `ol_tent`, `ol_leanto`, `ol_cache`, `ol_forge`, `ol_pen`, `ol_mount_line`), `KCAMP.lookout` (ray-marched
sentry posts that see a road) and `KCAMP.outlawCamp` (a band pitched out of sight of its road). Nothing models the
fortified HQ of 60 to 150 that `core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` section 1 gives every faction.

## 2. The call

```js
KCAMP.outlawHQ({id, world, faction, stage, census, site, shell, kit}) ->
{id, faction, stage, census:{total, roles:{boss, lieutenants, raiders, scouts, smiths, cooks, followers, captives}},
 slots:[{id, kind, required, need:{beds, kg, m3, captives, mounts}, fill, at, hazard}], spine, lookouts, error?}
```

- `stage`: `foothold`, `established`, `surge`, `bought-back` (or a faction's own end state), `shattered`. The census band
  follows it (`foothold` 60 to 80, `established` 80 to 120, `surge` up to 150), drawn once from
  `KRAND.hash(world, id, salt)`, never from draw order.
- `census.roles`: the census split by role, so the vault, the cages, the beds and the mounts are sized off it.
- `site.form`: `open` (slots round a yard), `canyon` (a linear strip with walls both sides: slots laid along a `spine`
  from mouth to head), `shell` (slots assigned to the bays of `o.shell` first, the overflow laid in a yard round the
  shell's mouth).
- `o.shell`: `[{id, area, h, openings:[...]}]`, the bays of a found structure (a culvert, a fuselage, a ship-pile, a stone
  hold's rooms), as `core/hall` 20 fits a programme into an Ancient shell.
- `o.kit`: the kit's own optional slot kinds, prefixed by the kit (`rv_toll`, `ts_shrine`, `ge_retort`, ...).

## 3. Slots

**Required, the same list for every faction** (so every HQ audit reads the same): `boss`, `vault`, `store`, `cages`,
`fence`, `forge`, `beds`, `mounts`, `lookouts`, `gate`, `tribute`.

| Slot | Sized by | Notes |
|---|---|---|
| `boss` | the boss and a guard | the Named Boss's quarters |
| `vault` | silver and valuables | optional contents per faction; capacity from drawn containers |
| `store` | per good: `kg` and `m3` by good kind (water, grain, salt, silk, lodestone, ...) | each good in its own containers, bounded by the CARGO rule (`godot/krator/CARGO.md`: `min(cap_kg, cap_m3 x density)`) |
| `cages` | `roles.captives` | ransom prisoners; a lattice or bars needs a light behind it |
| `fence` | 1 | the black-market buyer at 75% |
| `forge` | `roles.smiths` | carries `hazard` |
| `beds` | `total - captives` | tents, rooms or bunks |
| `mounts` | riders x the faction's mounts per rider | pens, picket lines, a barmkin |
| `lookouts` | 2 or 3 | `KCAMP.lookout` posts |
| `gate` | 1 | the way in |
| `tribute` | 1 at the HQ, 1 per sub-camp | where paid or yielded goods are left; may double as a toll post |

**Optional**, kit-prefixed: anything a faction adds (shrine, toll, duel ring, retort works, plate shop).

**A fill** is either a camp piece or a room in a house:
`{fill:'piece', key}` or `{fill:'room', house, room}`, so a faction whose HQ is buildings (a stone hold, a shell) fills
`boss`, `vault` and `cages` with rooms of its `core/modhouse` houses.

**`hazard`** (optional on any slot): `{kind, gap}`; a plain rule function keeps a hazard slot downwind of and at least
`gap` metres from every `beds` slot. Kits with no hazard ignore it.

## 4. Rules (plain functions)

- every required slot is filled, or the record carries `error`;
- `beds` sleep the census less the captives; `cages` hold `roles.captives`;
- a `store` or `vault` holds no more than its containers allow (the CARGO rule);
- hazard gaps hold;
- on `canyon`, slots are ordered mouth to head: `gate` and `tribute` at the mouth, `boss` and `vault` toward the head;
- on `shell`, required slots go into bays before any is laid outside.

## 5. Sub-camps

Sub-camps (12 to 30) stay on `KCAMP.outlawCamp`, one `KCAMP.CULTURES` row a faction (keys kit-prefixed, kinds as the
generic `outlaw` row, `band: [12, 30]`), each with a `tribute` piece on its road leg.

## 6. The test

`core/camp/test-camp-outlaw-hq.js` on `tools/ktest.js`: over 10,000 seeds a form, every required slot filled, beds and
cages match the census, stores within their containers, hazard gaps held; `T.neg` with a fault and a fix for each (a
missing `cages`, a store over its containers, a forge beside the beds, a canyon with the boss at the mouth).

## 7. As built (R0, 2026-12-14, by the Glass-Eaters kit)

`core/camp/52-camp-outlaw-hq.js` (`KCAMP.outlawHQ`) and `core/camp/test-camp-outlaw-hq.js` (23 checks, 10,000 seeds a
form), branch `claude/project-thread-mycddp`, PR 38, commit `ce48dbb55`. The choices the contract left open, each in the
module's `TUNE` (a kit overrides them through its row or `o`):

- `bought-back` takes the `established` band; `shattered` is 0 people with every slot kept.
- Roles: boss 1, lieutenants total / 25, smiths / 40, cooks / 30, scouts 8 to 12%, followers 8 to 16%, captives 8%
  (at least 2), raiders the rest.
- `store`: water 10 kg and grain 0.6 kg a head a day for 14 days, plus `o.goods`; `vault`: 1.5 kg of silver a head.
- Mounts 0.5 a rider by default (the Reivers, a mounted company, ask 1.2: set in their row).
- The forge's hazard is `{kind: 'fire', gap: 20}` by default.
- Default fills `ol_cache` and `ol_cage`, otherwise the kit prefix and the kind.
- The `fence` stands outside the mouth; a shell bay may carry `at: {x, z}`.
- `kits/tents` reads all of `core/camp`, so any new `core/camp` fragment changes the tents page: rebuild it, verify it
  and update its baseline entry in the same change.

## 8. Amendment from the Goldclaws kit (BF-13, PR 42, 2026-12-14)

Opt-in, in `52`'s header; existing calls answer as before:

- `o.absent`: only `cages`, `fence`, `tribute` or `mounts` may be filled `'none'`, with a reason, and are then never laid.
- `o.castes`, `o.vault` goods, `o.water` and `o.grain` override the census split and the store and vault sizing.
- A `reforming` stage.
- `hazards.forge: false` for a cold forge.

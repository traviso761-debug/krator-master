# kits/dust-devils: the Dust-Devils' camp kit (BF-12)

The Free Dasri raiders between Verge and Eidolon (`PLAN.md`; the lore in `lore/PLAN-DASRI-SPLIT.md`): fourteen camp pieces on
`core/engine`, the band's HQ laid by `core/camp`'s outlaw HQ programme on its two seasonal canyons, and a sub-camp row.

```
python3 tools/build.py kits/dust-devils                       # dist/dust-devils.html (+ its texture pack beside it)
python3 kits/dust-devils/verify.py kits/dust-devils/dist/dust-devils.html --assert [--interiors]
node kits/dust-devils/tests/test-ddv.js                      # the record, 10,000 HQs, the sub-camps
python3 tools/textures/pack.py kits/dust-devils              # after a change to materials.json
```

| Fragment | Tag | What |
|---|---|---|
| `26k-kit.js`, `39j-ddv-ix.js` | data | the kit, its palette, the furniture chain `nomad, dasri, generic`, the tag culture `dustdevil` (in `core/tags/52-core-tags-vocab.js` since 2026-12-14) |
| `30-ddv-record.js` | G data | `DDVFIX`: the pieces, their rooms and openings, the rules, the two sites, `hq()` on core/camp 52, `plan()` |
| `40-ddv-kit.js` | draw | the toolkit: ring walls and shells with door gaps, slabs, leaves and covers, tors, the band's sign |
| `45-ddv-pieces.js` | draw | the pieces `ddv-<id>`, standing and shattered (seeds 9620-9633) |
| `88h-ddv-hq.js` | draw | the HQs `ddv-hq-summer` (the Crow's Table) and `ddv-hq-winter` (the Thorn) (seeds 9634, 9635) |
| `88t-ddv-camp.js` | G data | `KCAMP.CULTURES.dust_devils` and `DDVCAMP.subCamp` |
| `89-rows.js`, `91z-ddv-world.js` | data | the sheet's rows; core/ruins watches the shattered pieces |

Rules the kit keeps: every opening has a closer (a hide, a flap, a plank, a lattice, a mat; `DDVFIX.openings`, checked on the
page with its negative); every planned door is cut and counted (`KDOORCUT.dustdevil`); the HQ's tinajas hold the store's
water by their volume (`DDVFIX.tinajaHolds`, the CARGO rule); `tools/asbuilt` on the page (`asbuilt/REVIEW.md`).

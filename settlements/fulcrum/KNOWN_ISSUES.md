# `settlements/fulcrum`: known issues

The first ward (step F3 of `PLAN.md`) as built on 2026-12-08. Each item says what is missing and where it is owed.

1. **One ward of 127.** Only `fu:w.n1.3.b.s` is filled and drawn. Its neighbours are bare ground past the canals. The
   city is drawn in cells by distance (`PLAN.md` section 13) from step F4 on.
2. **Far forms are `core/lod`'s proxies only.** The page takes `core/lod` (2026-12-08): the overview draws 0.81 M of its
   1.67 M triangles (`README.md`, "Level of detail"), but a near view still draws about 1.5 M, and the furniture is one
   batch for the ward, built whole at load. The whole city cannot be drawn this way. `FC.LOD`'s cells (a storey's
   furniture batched by cells of the plan, built and hidden by distance) do not fit as they stand: they serve one cutaway
   storey of one court, and the engine batches a page's furniture at once (`core/engine/91f-furnish.js`). Lifting them
   into `core/lod` means the engine batching furniture by cell; that is owed before the second ward goes on.
3. **The ground is a plain vertex-coloured heightfield** on a 1.5 m grid: flagged pads, grey streets, green yards, a
   cut canal bed. No texture from the library, no kerbs, no drains. `core/terrain` and `WORLD.H` are not taken: the ward
   stands on a flat datum, not on the scale model's ground at Fulcrum's site.
4. **Streets are the gaps between combs**, and the avenues' frontage is not laid. The strips (the lots a corridor cut off
   a comb) have row records since 2026-12-08 (`KCITY.hex` `S.rows`, each turned to the water or the Way that cut it) and
   the ward fills four of its five with the `quay` grammar: 31 buildings along the First Water. The fifth has a lot past
   the landing's 300 m and stays open until a nearer landing is built. A row is one lot's piece: no terrace of joined
   fronts, no arcade, no quay furniture (bollards, cranes, steps down) yet.
5. **Two of the seven combs are dense.** A dense comb is three comb houses (`et_mod_comb`) round a court with single lots
   between: about 250 people, not the 320 `PLAN.md` first wrote for five comb houses a comb (five flowers do not fit in
   37 lots; three do). The other combs are single houses on single lots with yards between, which still reads as a
   garden suburb. The Petitions should be dense throughout: decide the share when the second ward is laid.
6. **The landing is `KCANAL`'s quay**, not the kit's `et_canal_landing`, and the basins are plain round sheets with a
   stone rim: the canal fork (`et_canal_fork`) is not built.
7. **No flora beyond the yards' cone trees**, which are placeholders: `KGCOVER.fromCity` and `CROPS.forBiome` are not
   taken yet.
8. **No people, no sim.** `core/simulation`, `core/region` and `core/charactermodels` are not on the page. The people
   and jobs of a piece are planning figures in `src/40-fu-plan.js`, not the kit's `needOf`.
9. **The store is a number, not a stock.** The comb granary by the landing holds 2,031 t by its record (`ETGRAN`,
   bins of real volume), but no heap is laid in its bins, nothing is in the market hall, and no barge unloads: the sim's
   stocks and `KratorItemCatalog.instantiate_cargo` are owed (`godot/krator/CARGO.md`). The granary's leg and the market
   hall's front face the landing (`KCITY.hex.infill`'s `faceOf`, 2026-12-08). The warehouse piece is declared and no grammar of this ward places it.
10. **The towers' height cap is a fork for the owner.** The Sanctum podium's parapet is read: its top is 31.3 m (`PLAN.md`
    section 8, "The parapet, read"), under the agreed 9 to 16 storeys (34 to 60 m). Until the owner rules, the default
    caps towers under the Sanctum solid's underside (75 m), which the page already keeps.
11. **No as-built run** (`tools/asbuilt`) has been made of the ward. It waits on room records: the Eternian kit's
    buildings furnish through `FURNISH` with no `ROOM` records, so a run now would call every room unclaimed. An adapter
    for the Eternian kit (its rooms as records, as `FC.asbuilt()` gives the Forbidden City's) comes first.
12. **No `BUDGETS.json`**: the page is under every default ceiling. Write one with the measured numbers when the second
    ward goes on.

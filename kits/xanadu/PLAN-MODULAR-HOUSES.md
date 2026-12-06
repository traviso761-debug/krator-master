# Xanadu modular houses: the plan (2026-12-05)

**The owner's decisions (2026-12-05, through the coordinator).** (a) **One engine:** the record engine is lifted out of `extra/88p` into `core/modhouse` (`KMODHOUSE.create(spec)`); `88p` is now Xanadu's spec on it (done 2026-12-05, source only: a digest over 30 000 records, their edits, rules and signatures is unchanged, and the page rebuild waits for the coordinator's go). Every other kit's modular houses are specs on the same engine. (b) **Mix:** modular houses fill ordinary streets; the fixed houses (`xa_poor_*` .. `xa_rich_*`) stay as landmarks and variety. (c) Kits that draw through `core/engine` take a record's own interior through one line in `core/engine/91i-interiors.js`, which rides with the next all-builds rebuild (`TODO.md`).

The owner asked (2026-12-05) for "a set of modular xanadu houses with interchangeable/socketed doors, windows (including
multiple bay window, normal window, and replacement door_ balcony options), rooflines, awnings, and ornaments to economically
introduce visual and architectural diversity - using a relatively small set of components to create an exponentially large
number of variants".

This plan says how: a house frame cut into **slots**, a small catalogue of **parts** that fit slots, and a **style sheet**
chosen per house so the combinations read as designed, not shuffled. Nothing is built yet; the steps are at the end (M0-M5).

## 1. What the kit already has

Most of the parts exist as helpers that the fixed house defs call by hand (`src/74-xa-dwell.js`, nine defs, five variants each;
the opt-in `extra/88m-xa-homes-shrines.js`). The work is to give them one contract, not to draw them again.

| Part kind | Helper today | Where |
|---|---|---|
| door, a shut leaf in core/door | `vnDoor`, `xnDoorway` (single or double, locked, registered in `KDOOR`) | `src/71c-xa-openings.js`, Vernacular `69e5` |
| window, real glass over the room card | `xnPane` (`glass`, `lit`, `stained`, `frosted`, `open`), `vnWin` | `src/71c-xa-openings.js` |
| Tibetan trapezoid window | `xnTibWin` (`shut`, `open`; valance) | `src/72-xa-helpers.js` |
| bay windows | `xnJharokha` (the carved oriel on brackets), `xnCumba` (the Turkish timber oriel) | `src/72-xa-helpers.js` |
| entrances | `xnPortico`, `xnIwan`, `xnIwanOpen`, `xnArch` | `src/72-xa-helpers.js` |
| roof edges | `xnParapet`, `xnEave`, `xnCorbels`, `xnBand`, `xnFlatRoof`, `xnStack` (stepped storeys), `xnDome` | `src/72-xa-helpers.js` |
| walls | `xnWall` (battered: wash, earth, stone), `xnBatterK` | `src/72-xa-helpers.js` |
| brackets | `xnBracket` | `src/72-xa-helpers.js` |
| shrines, flags | `xnShrine`; prayer flags on the existing houses | `src/74-xa-dwell.js` and others |
| the paint | the Palopó paint filter and motifs (`XPALOPO`) | `src/88-xa-dress.js` |
| slope | `XA.def`'s footing for `o.drop` | `src/72-xa-helpers.js` |

Not there yet: awnings (the kit has none of its own; `core/sockets` has an `awning` socket and a `xanadu` culture pack, but
Xanadu does not load `core/sockets`), a balcony that replaces an upper door, a roof-top pavilion as a standalone part, the
rabsel (the Tibetan timber gallery) as a slot part, and a shop front.

No shared facade grammar exists anywhere in `core/` or the kits (searched 2026-12-05), so this would be the first. Section 9
says when it should move to core.

## 2. The idea in one picture

```
 roofline slot   [ parapet | corbelled eave | rabsel gallery | chhatri corners | badgir ]       + roof-top slot
 storey 2        [ W ][ W ][ W ]   each W: window | Tibetan window | jali | jharokha | cumba | balcony door | blank
 string course   [ band | painted band | none ]
 storey 1        [ W ][ D ][ W ]   D: door | double door | iwan | portico | shop front;  W as above, no bays at ground
 plinth          [ rubble | dressed | battered ]                                               + awning slots over D / W
```

A house is **a list of choices**, one per slot, plus a style sheet. The drawer turns the list into geometry with the parts.

## 3. The record (`[G data]`: no three.js, no DOM)

```js
XMOD.house({id, world, wealth:'poor'|'middle'|'rich', frame:{...}, style:{...}, slots:{...}})
```

- **frame**: the massing. Kinds: `block` (1-3 storeys), `roofcourt` (the upper storey on the back half: `xa_mid_d`'s plan),
  `row` (party walls left and right, for terraces: only the front face has slots), `ell`, `court` (four ranges round a court:
  the haveli). Numbers: bays 2-5 per face, bay width 2.6-3.4 m, storey 2.7 m ground and 2.5 m upper (as `74-xa-dwell.js`),
  plinth 0.3-0.6 m, batter from `xnBatterK`. Real sizes: people 1.75 m, doors 2.0-2.2 m, window sills 0.9 m, parapets on
  an accessible roof 1.0 m.
- **slots**: keyed by a stable id `<face>.<storey>.<bay>` (`F.1.2`), `<face>.roof`, `<face>.band.<n>`, `roof.top.<n>`,
  `<face>.awn.<bay>`; each slot's frame is x along the face, y up, z out of the wall, as `core/sockets` frames are.
- **style**: the choices made first (section 5).
- **choices**: `slots[id] = {part, v}`. An edit is a delta by slot id (`{set:'F.2.1', part:'jharokha'}`), as `core/city` keeps
  its edits; a player's settlement builder can later write the same deltas.

Every draw is seeded by `KRAND.hash(world, houseId, slotId, salt)`, never by the order of draws, so changing one slot changes
nothing else (CLAUDE.md, "New placement draws from core/rand"). `KRAND.child` for derived seeds (nearby seeds correlate).

## 4. The part contract

```js
XMOD.part({id:'jharokha', slot:'window', storeys:'upper', w:[1.4,2.4], h:[1.6,2.2], proj:.9,
  needs:{bay:1.8, below:'wall'}, wealth:['middle','rich'], tris:900, tags:{part:'window', role:'bay'},
  draw(c){ xnJharokha(c.x, c.y, c.z, c.ry, c.w, c.h, c.col, {d:c.proj}); }})
```

- `slot` and `storeys` say where it may go; `w`/`h` the opening sizes it fits; `proj` how far it stands out (for the clearance
  rule); `needs` what it asks of its neighbours; `wealth` who can have it; `tris` its triangles for the budget.
- `draw(c)` receives the slot's frame in the def's local space and the house's colours. It calls the kit's existing helpers, so
  doors stay core/door leaves and windows stay KGLASS panes.
- Every placed part is registered in core/tags before it is drawn (door, window, balcony, awning, ornament) with its slot id.

**The first catalogue** (about 35 parts):

| Slot | Parts | New |
|---|---|---|
| ground door | door, double door, iwan door, portico, shop front | shop front |
| upper door | balcony door (the door with a cantilevered balcony and its rail on brackets) | yes |
| window | plain glazed, Tibetan (shut, open), jali screen, blind niche, slit (poor), lit | the blind niche |
| bay window | jharokha, cumba, rabsel bay, twin jharokha over two bays | rabsel bay, twin |
| roofline | parapet, stepped parapet, corbelled eave, rabsel gallery, earth parapet with fodder (poor) | rabsel gallery as a part |
| roof top | chhatri corners, gilt pavilion, badgir, prayer-flag poles, roof stair hut | chhatri and pavilion as parts |
| awning | cloth on poles, timber hood on brackets, reed mat (poor) | all three |
| ornament | plinth band, string course, painted lintels, gilt finials, mani stones, Palopó motif band | finials as a part |
| palette | wash, earth, stone; trims from `XPAL` | none |

## 5. The style sheet: why combinations read as designed

Shuffling every slot independently gives noise. A real street varies **between** houses and stays coherent **within** one. So
each house first draws its style, then fills its slots from it:

1. **wealth** sets the menu: poor houses get no bays, gilt or chhatris, and electric light goes to the rich only (the kit's
   rule); a rich house gets at least one bay or pavilion.
2. **one window family per storey** (all Tibetan, or all glazed with jali), with the bay windows as the exceptions.
3. **a rhythm** for each storey: symmetric about the door (`ABA`, `ABCBA`), paired (`AABB`), shop ground (`S W W`), or a single
   feature bay (`A A B A A`).
4. **a door type** and **a roofline** that agree (an iwan door goes with a parapet; a portico wants the corbelled eave over it).
5. **a palette**: the wall, the trim, the accent.

**Rules the chooser enforces** (plain functions on records, as `core/city`'s rules are):
- a bay window needs the bay width, an upper storey and a wall below it (no bay over a door unless it is the portico's roof);
- a balcony door is upper only, needs brackets or the storey below to carry it, and gets a rail 1.0 m high;
- neighbouring projections keep 0.4 m clear of each other, and nothing projects past the plot onto the street unless the plot
  allows an overhang (the cumba over a lane);
- awnings go over ground doors and windows only, at least 2.2 m clear underneath;
- doors are 2.0-2.2 m, and every door can be reached from the ground or a stair;
- the house stays under its wealth's triangle cap (section 7).

## 6. How many houses that makes

A modest frame: 3 bays, 2 storeys, so 6 window slots with 7 choices each; 4 ground-door choices, 5 rooflines, 4 awnings,
5 ornament sets, 6 palettes:

- unconstrained: 7^6 x 4 x 5 x 4 x 5 x 6, about 7 x 10^7;
- with the style sheet (one family per storey, a rhythm), the count falls to roughly 10^4-10^5 per frame, every one coherent;
- times about 5 frame kinds x 4 bay counts x 1-3 storeys, that is still millions of distinct houses.

The node test counts the distinct records over 10 000 seeds per wealth so the number is measured, not assumed.

## 7. Cost

The caps are set for the hollow build: hollow walls add 3-27% (the hollow-interiors session's measurements), so the record's
caps are poor 5k, middle 12k, rich 30k, and `verify.py --assert` measures the drawn house against them.


- Every part draws through the kit's existing `kput` and `vB` items, which the engine already merges by material: a part adds
  instances, not new materials. No new textures are needed for M0-M3; the awnings want a cloth set (the library's cloth sets
  first; any gap goes to `core/materials/PROMPTS-NEEDED.md`).

## 8. Where they appear

- **The kit**: three defs `xa_mod_poor`, `xa_mid_mod`, `xa_rich_mod` on `XA.def`, `o.seed` choosing the house (and `o.v` mapped to a
  seed so the sheet's variant rows still work); a "Modular houses" row of 24 seeds per wealth on the sheet.
- **Worlds**: `XAK` bundles them like any def. The bundle must then carry core/rand (today it does only with `scrap=True`).
- **core/city**: its infill already picks a def per lot; it passes the lot's id as the seed, so each lot's house stays the same
  build after build.
- **Existing houses**: the nine fixed defs stay as they are (they are hand-composed set pieces); the new pieces in `extra/88m`
  stay too.
- **Godot**: first a fixed menu of seeds exported as protos (`xa_mid_mod#0..23`, v mapped to a seed) with their rooms carried in the proto's meta (`userData.rooms`, `userData.walk`); later a Godot drawer (`KBuild`) reads the record itself (GODOT-PLAN.md). Windows from the slot records go to the furniture plan as keep-outs.

## 9. Core or kit?

Start in the kit (`src/90-xa-mod-*.js`: records, parts, drawer, rules), because the parts are Xanadu's. The record, the
rules and the style sheet are culture-neutral: once a second kit (the Iziz Vernacular, Highlands) wants facades, move the
record and rules to a core module (`core/facade`) and leave each kit its parts catalogue. That move is a decision for the
owner when it comes.

## 10. Verification

- `node kits/xanadu/tests/test-modular.js` (`tools/ktest.js`): over 10 000 seeds per wealth every rule holds, the records are
  plain data (no three.js), a one-slot edit changes only that slot, and the distinct-house count is reported. `T.neg` with a
  fault and a fix: a jharokha forced onto a ground slot must fail.
- `verify.py --assert`: the "Modular houses" row's houses pass the kit's checks (no overlaps between parts, every door registered
  in `KDOOR` and reachable, no NaN geometry, the triangle caps), on the GPU lane.
- One screenshot per step of a row of seeds, so the variety is judged by eye.

## 11. Steps

| Step | What | Done when |
|---|---|---|
| M0 | the record, the slot frames and the rules as data, with the node test | the test passes over 10 000 seeds |
| M1 | the parts catalogue wrapping the existing helpers (doors, windows, Tibetan windows, jharokha, cumba, parapet, eave) and the drawer; one frame (`block`) | a middle row of 24 seeds draws and verifies |
| M1b | the interiors (the hollow-interiors session's note, 2026-12-05, `claude/ancient-launcher-423e91` b3907f57c): `XMOD.house` also gives `house.interior`, a kits/interiors set item derived from the record (a body per frame block, the storeys from the frame, a door at every ground door slot `F.0.<bay>`, the program by wealth, seeded `KRAND.hash(world, houseId, 'ix')`); the frame drawn hollow by construction through `vnBody` when the interiors are on (no shell matching); the item key unique per house (`<def>@<seed>`, or `VHOLLOW.plans` hands every house the first one's plan); the node test instantiates the items and checks reach and `IX.sets.auditResidence` | every street door opens into a room, every room reachable, over 10 000 seeds |
| M2 | the new parts: balcony door, shop front, rabsel bay and gallery, awnings, chhatri and pavilion, finials | each part in at least one house of the row |
| M3 | the other frames (`roofcourt`, `row`, `ell`, `court`) and the three wealth defs | three rows verify; the owner looks at the shots |
| M4 | (with the interiors) a balcony door's door record is `to: 'balcony'` and its slab a walk floor; a shop front opens into a `shop` room; a roof stair hut has its stair in the item. Then the bundle (`XAK` with core/rand) and core/city's infill passing the lot id | a city lot draws a modular house |
| M5 | the Godot drawer | the same record draws the same house in Godot |

**Status (2026-12-05).** M0 done. M1, M2 and M3 drawn (`extra/88q`, `88r`; the `court` frame not yet: the four-range court is `xa_rich_d`) and passing headless (`tests/test-modular-draw.js`). **M1b done in the record and the drawer:** `XMOD.interior(H)` (`H.interior`, keyed `xa_mod_<wealth>@<seed>`) gives INSET bodies from the drawn stack (the roof court's upper storey flush with the ground storey's back wall, so its stair fits), the street door at its bay, a shop front into a `shop` with the home above it (a poor shop-house is two storeys), the program by wealth; with the interiors on, 88r draws every storey through `vnBody` and plans the record's rooms itself (no shell matching), and `settlements/xanadu/src/89y-xa-interiors.js` furnishes from `G.userData.xmod.interior`. `tests/test-modular-interiors.js` (2000 seeds a wealth): plans clean, doors on the outline into a ground room, every room reached, every house a residence by its rooms. Owed: the page rebuild (held by the coordinator while the all-builds rebuild runs), then `verify.py --assert` with `?interiors=1` (the furnished residence audit and the reach audit, `tools/ix_reach_audit.js`) and the owner's look. **M4 done in the record, the drawer and the page (2026-12-05), not yet rendered:** a roof stair hut is one more planned level, the hut's own
footprint (4.0 x 2.6 m, its walls on the storey's own) at the first of seven spots the planner fits (`XMOD.setFit`, which the page sets
to the interiors planner as the walls plan; 175 middle huts over 2000 seeds, none shut), reached by the planner's own ladder; the roof
slab is cut under it (`xnFlatRoof` `o.hole`, `72-xa-helpers.js` `xnSlab`) and its walls are hollow with a real door onto the deck. Each
balcony carries its deck (`interior.balconies[].deck`, run back through the doorway), and 89y writes the decks and the roof deck into
core/walk and opens the balcony and hut doorways (checked headless: 68 balconies and 6 roof decks reached from the street). Rich houses
have no stair hut in their roof menu; a roof court's court is not yet walked. 89y also plans the furniture on the walls' own plan
(`xafPlanSeed`: the planner seeds its stair from the body id). M5 next.

## 12. Questions for the owner

1. Do the modular houses **replace** the fixed houses in towns (core/city infill picks only modular), or **mix** with them?
2. Awnings: the kit's own (drawn in its parts) or through `core/sockets` (which would also bring its banners, flags and shop
   signs to Xanadu)?
3. How far should one street's variety go: should neighbours share a style (a quarter's look), or each house draw its own?

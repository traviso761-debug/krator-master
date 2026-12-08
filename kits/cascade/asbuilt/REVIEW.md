# Cascade (the hydropower arcology), as built: review (2026-12-07)

`tools/asbuilt` (adapter `cascade`) on `kits/cascade/dist/cascade.html` (origin/main 9280ab8dd): the three states the page
holds (intact, refurbished, ruined), each a unit; every deck's records (`AV.IX.recordsByState[state].byDeck`) drawn with
`AV.drawDeck` and read against the arcology's body. `FINDINGS.md` lists every finding; `<state>/NN-y<level>.png` are the sheets
(one, `refurbished/37-y172_8`, has no PNG: the screenshot failed; its SVG is there). Nothing in the build was changed.

The run: page ready in 23 s, no page errors; 3,407 rooms (intact 1,178 with 11,092 pieces; refurbished 1,174 with 11,261;
ruined 1,055 with 6,807); 655,000 triangles indexed (the body 322,000, the drawn decks 332,000); 13,133 findings. The same
faults repeat in each state, so the counts below are the refurbished state's (the other two match within a few).

## 1. The decks fit the body well where the body is rings; they do not in the apses and the bars: real

The ring decks (d6 to d8: inner, outer, spoke; 636 rooms a state) come out clean. The misfits are in four zones, each a
record's storey set against a drawn slab at another height:

| zone | rooms | drawn floor vs record | drawn ceiling vs record's top | other |
|---|---|---|---|---|
| the apses, decks 1 to 4 (`dN.apse.*`) | 217 | +0.9 to +1.2 m | -0.9 m (deck 1: -2.25 m, a turf roof) | 170 doorways not cut; the apse's terraces (turf, glass, timber) stand inside the rooms (`shell inside`, 217) |
| the crossbars, decks 9 and 10 (`d9.bar`, `d10.bar`, `.hall`) | 144 | deck 10: +1.4 m | deck 9: -1.8 m; deck 10: -3.4 m | deck 10's slab sits 1.4 m above its record, so deck 9's rooms lose 1.8 m of head height under it |
| the waist bar, deck 5 (`d5.waistbar`) | 52 | +1.4 m | | 44 of its baths hold no piece (refurbished only) |
| the top decks (11 to 13: assembly, sky pad, council, observatory) | 5 | | -1.4 to -3.4 m | |

In the apses a walker on the record's floor is a metre inside the terrace's slab, and every partition door of decks 2 to 4
(`>corr`) meets a solid terrace face 0.15 m off the record's door line (`refurbished/01-y6.png`, the apse rooms at x ±170).
Whichever is right, the records' deck heights in these zones or the body's slabs, the two need one table of levels. The rings
show it can be done: there they agree to the centimetre.

## 2. Most of the body is enclosed and unplanned (9,840 "unclaimed")

3.2 million m² of plan, summed over the planes, is enclosed by the body and claimed by no record; 2,458 of the findings are
over 200 m² each (the deck-2 sheet: the corner blocks, the drums, the long halls all pink, only the apses and four halls
recorded). Much of it will be the turbine and machine halls' solid volumes and plant floors, which may be meant to stay
unplanned; but on decks 0 to 4 the records hold only the apses and 3 to 39 halls a deck. If those floors should be walkable,
they need rooms; if they are solid, the body could say so (a probeSkip mass, or fill).

## 3. Minor and the tool's reading

- **39 overlaps**: a room and its corridor sharing under 1 m² at a corner (the planner's rounding).
- **60 ways out "onto unclaimed"**: halls on decks 5, 6, 7, 9, 11 and 13 opening under an upper deck or a glass roof 2 to 77 m
  up: covered outdoor space, not a fault.
- **54 "taller" and 63 "walls above"**: the apse rooms of deck 1 under a 2.4 m void to the terrace above (part of section 1).

# Ys

The half-drowned capital of the Hykkousoi, on the ruins of an Ancient city at the head of the
north-west bay of the Ring Sea. **Phases 0–3 are built: the harness, the mockup, the Hykkousoi kit (`dist/kit.html`, `--assert` green)
and the city (`dist/ys.html`): the layout, shore and nav in `targets/city`, the placement pass (`88-city-place.js` records,
`88b-city-draw.js` draws them), twenty Ancient host types with grown pods, the bridge graph, the harbours and moles, the
river, the north-west bay biome on the land and the karst, the building editor (the Edit button) and the foreign quarter
(the Iziz Vernacular, the Republican dwellings, the Voth embassy and townhouses, the Historians' chapterhouse). Phase 4
(the record and the gallery) and Travis's follow-ups (the central infill, every Trays a podded stump, the drowned grid's
ruins: Oct 12 2026) are in `NOTES.md`'s last rounds.**

The placement pass walks its frontages, ranks its block candidates and lays its central lattice with **core/city's
shared primitives** (`core/city/33-city-strategies.js`, `KCITY.prim`: `frontageRun` under `ysPlFront` and
`ysPlEdgeRun`, `gridCands` under `ysPlCands`, `packPolygon` and `faceNearestStreet` in the central infill; the city
target takes the one fragment, `build.py` `TARGET_CORE_FILES`). Its placement did not move (2026-10-14: every
record's hash and the refusals' the same before and after). Ys's method is core/city's `frontage-courts` strategy
for other cities; Ys keeps its own blocks, boxes, clash rule and kit audit.

**The Order's chapterhouse on core/hall** (2026-12-07; `core/hall/PLAN-CHAPTERHOUSES.md`, HM-17b, step C4): `ys_hall_chapter`
on the kit sheet (`targets/kit/87hr-ys-hall-record.js`, `YSHALL`, a `KHALL.spec`; `87hs-ys-halls.js`, the dress, a `VERN.def`;
`89zh-ys-chapter.js` places it) is the reef-scriptorium of sixty monks in the Order's common form, drawn by the Iziz Vernacular's
chapter drawer (`kits/iziz-vernacular/extra/87hc`, `vncDraw`, read in place with the hall drawer 87ha and the halls' furnishing pass
94h; core/hall and core/modhouse read in place: `build.py` `TARGET_EXTRA`) in Ys's dress: calcareous shell ranges on a barnacled
socle under shell barrel vaults set with glass lenses, a porous skin of lipped round windows in nacre rings, a nacre inlay band, the
drum hall a conch body (two helical ribs) grown on an Ancient host (board-formed concrete fins round its foot), nacre inlay on the
pylons, a scallop fan over the parabolic gate, the forecourt's pool a tide pool (barnacled boulders on a coping of the Order's blue
mosaic, anemones), and the tower an urchin spire (a violet nacre test bristling with bone spines under the bell and its aerial).
Whole, cut at the ground and cut at the upper storey, in a row of its own north of the furniture row (no site of the sheet moved).
The kit page bundles the catalog's `hykkousoi` and `oidong` pieces (the Order's benches and console in the cuts). It is not the
city's `port_order_chapterhouse` (the vendored port), which stays until C5. Views: `Order chapterhouse on core-hall — whole and
cuts`, `— gate`, `— three quarter`, `— tower`, `— ground cut above`, `— upper cut above`. Checks: `verify.py dist/kit.html --assert`
runs `hall-records`, `hall-layouts` and `chapterhouses` (`kits/iziz-vernacular/hall_verify.py`) on the kit page.

```
python3 build.py                                    # every target under targets/ -> dist/<name>.html (city -> dist/ys.html)
python3 build.py --vendor-check                     # what is read in place (every vendored fragment but the adapted), the adapted copies' drift
python3 verify.py dist/ys.html --assert --views "Opening — the bay from the head of the shore,Overview" --out /tmp/ys-shots
python3 verify.py dist/ys.html --hour 22 --cam=1000,60,500,200,8,-200 --out /tmp/ys-shots     # a night shot from anywhere
python3 verify.py dist/ys.html --marks /tmp/ys-marks.json --eval "()=>window._api.totals"
./run.sh log_city dist/ys.html --assert --all-views --out /tmp/ys-shots                        # background it; poll log_city.done
```

* `DESIGN.md` — what it is: the lore, the map, the datums, the Hykkousoi vocabulary, the building list,
  the drowned treatment, the interior rule, the biome, the marks, the dev tools.
* `PLAN.md` — how it gets built: engine, folder, fragments and seeds, phases and gates, invariants,
  budgets, risks, the reuse survey, assumptions to confirm.
* `NOTES.md` — round by round. `KNOWN_ISSUES.md` — what is open (printed by every build).
* `refs/` — the reference contact sheets (mood; never copy). `refs/index.txt` says what each holds.

In the page (core/host since 2026-10-15): I hovers the inspector (name · class · tags), a click inspects, P marks (in
place of the Polygon tool), M the minimap, X the cutaway (a building with rooms, storey by storey), Walk (F) at eye height;
the page's own Labels, the hour slider, `n` noon/night, Compass (a rose that turns with the camera and a ground gizmo at
the orbit target), Inside and Rooms. A preset is `[cx,cy,cz,tx,ty,tz, hour?, compass?, inside?]`.

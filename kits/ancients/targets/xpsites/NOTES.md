# targets/xpsites: two extraplanar sites of Greater Xanadu

The page `dist/xpsites.html`: the Tethered Storm and the Long Minute of `openworld/xanadu-sphere/PLAN-EXTRAPLANAR-SITES.md` (steps
X4, X5), each drawn from its `core/delve` record (`core/delve/sites/31-delve-xanadu-xp.js`), one row a site.

| File | Tag | What |
|---|---|---|
| `89z-rows.js` | `[data]` | the rows (one a site, 700 m apart) and the builders by row |
| `8gr1-xp-draw.js` | `[draw]` | the guarded ruins' builder (`targets/guarded/8gr0-guarded-draw.js`, read in place) draws each record; this adds the mast above its foot, the gallery and crown, the strike, the standing cloud and the fulgurites (the Tethered Storm), the drum, the Dawdler, the leat's wheel and the flag line (the Long Minute), and freezes the held hunters in their attack |
| `91z-views.js` | `[host]` | the presets |

## What the page simplifies (owed)

- What `targets/guarded/NOTES.md` lists for its builder holds here: rooms at grade on the kit's flat ground (the clock room is 6 m
  down in the record), no `tools/asbuilt` pass. The rooms are dressed (2026-12-15) by the guarded ruins' `8gr2-guarded-dress.js`, read
  in place: the rocket racks hold the 24 rockets, the capacitor banks the three cells, the clock racks the two caesium tubes; the
  burned party lies on the Tethered Storm's saddle; the Order's cots, desk and lectern furnish the Long Minute's lodge and hall.
- The standing storm is a 420 m cap of cloud over the mast. At its real size (kilometres, seen 200 km off) it belongs to the volumetric
  weather on `core/atmos` and in Godot.
- One strike is drawn as it lands; the page does not run the schedule (`KHAZ.strikeAt`).
- Both tears are drawn open (the builder draws every tear open); the Dawdler is still; the Long Minute's time field is registered (`KHAZ.heldTime`) but the
  page does not slow anything.
- The drum is a round wall round the square room the builder draws.
- The bench and the summit are the kit's flat plane: the 690 m drop and the 1 km of summit are not modelled.

## Checks

`node core/delve/test-delve-xp.js`, `node core/hazard/test-hazard-xp.js`; `python3 verify.py dist/xpsites.html --assert`.

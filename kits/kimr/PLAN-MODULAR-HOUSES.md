# Kimr modular pueblos (`KMMOD` — `kits/kimr/PLAN-MODULAR-HOUSES.md`)

**Owner's canon rulings (2026-12-06, locked):**
1. **Standing & scale axis:** Replace burgher coin-wealth with Kimr settlement standing & scale:
   - `lesser` — hamlet / seasonal hunting-knob house (`line` or `L`, 2–3 storeys).
   - `haws` — full matrilineal clan house (`U`, `rect` court, or `L`, 3–4 storeys).
   - `greidhaws` — Hawrog / great-house wing (`U`, `rect` court, or `D`, 4–5 storeys, kaolin-washed hero chambers).
2. **Plinth & mesa-bench mode:** Support both a raised battered chaos-rock plinth (`6–12.5 m`, with long horn-capped entry ladders, sunken glyptodont-shell `Rawnd`, stacked mammoth-bone `korl` pen with tusk gate, and dung-cake fuel walls) AND plinth-free mode (`plinth: false` / `rock.drawn: false`) for placing standalone clan blocks on mesa benches.
3. **Hollow `KPUEBLO` cells & furnishing:** Every `KPUEBLO` cell is drawn hollow (four walls `0.5 m` thick, T-door and window cutouts, back-wall plaster skin, ceiling slab with `0.84 m` hatch cutout on both faces, and horn-capped interior ladder `kmRails`), furnished from `krator-master-furniture-kimr.js` (`KM_FURN` — strict zero metal, zero glass, zero coal, zero script, zero spirals), with storey-by-storey section cutaway (`cutSet` / `K` key), including a hollow furnished glyptodont-shell `Rawnd`.
4. **Crests, deed-takings & specialized chambers:**
   - **Aurochs-horn skull crest (`aurochsCrest`) is strictly restricted to `greidhaws` (`hero`) tier** (`KIMR.md` §3).
   - `lesser` and `haws` houses roll deed-taking crowns (`tuskPair` *Dwsgr*, `sabreSkull` *Hemr*, `antlerCrown` *Helg*, `rhinoBrow` *Rainw*, `hornPoles`), larch vs mammoth-bone vigas, ochre birth hand-prints, stepped cloud-terrace vs mammoth-rib parapets, and optional specialized **Mask House** (`mask`, marked outside with the 7-ring square Hopi *tapu'at* labyrinth sign) and **pottery/mealing** (`pottery`) chambers.

## Architecture (`extra/`, `--modular` -> `dist/kimr-modular.html`)

| Fragment | Tag | Role |
|---|---|---|
| `extra/88p-km-mod-record.js` | `[G data]` | `KMMOD` on `KMODHOUSE.create` + `KPUEBLO.house` + `KPUEBLO.furnish` (`KM_FURN`, `kmModPlan`, `kmModSite`, `RULES`) |
| `extra/88q-km-mod-parts.js` | `[draw]` | `KMMOD_DRAW`: hollow `kmModRoom`/`kmModCell`, deed-taking crests, cloud-terrace & rib parapets, *tapu'at* labyrinth emblem, hollow furnished `Rawnd`, storey section cutaway |
| `extra/88r-km-mod-houses.js` | `[draw]` | `kmmodDraw`, defs `km-mod-lesser`, `km-mod-haws`, `km-mod-greidhaws`, `km-mod-bench` |
| `extra/89m-km-mod-rows.js` | `[G data]` | Showcase rows on `dist/kimr-modular.html` (`build.py --modular`) |
| `tests/test-modular*.js` | Node | Record rules (`30,000` houses + `T.neg`), `KPUEBLO` reach/furnishing audit (`1,500` houses, zero metal), and mock-draw audit (hollow cells, zero NaN, Aurochs rule) |

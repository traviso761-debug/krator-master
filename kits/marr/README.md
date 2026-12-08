# Marr Kit (`kits/marr`)

**Porta Marr** (`mar_*`, seeds `9801–10099`) — Iziz's foremost Ring Sea port and canal-quartered sister city (`sxmeztkqg7`, `px: 926, py: 1014`, planned population `~20,000` souls).

Built on the **Iziz Vernacular contract** ([`settlements/iziz/VASSAL-KITS.md`](../../settlements/iziz/VASSAL-KITS.md)), alongside [`kits/pylon`](../pylon/README.md) and [`kits/talia`](../talia/README.md), and paired with the 10-piece harbour & dock expansion in [`kits/iziz-vernacular/src/73d-vern-docks.js`](../iziz-vernacular/src/73d-vern-docks.js).

## Architectural Language

- **Unifying Thread — Spanish Colonial (Antigua, Old San Juan, Havana):** Warm lime-washed plaster in mustard-ochre (`MPAL.ochre`), terracotta-coral (`MPAL.coral`), saffron (`MPAL.saffron`), and cream-white (`MPAL.lime`), paired with Iziz's shared burnt-orange accent (`VPAL.orange`), carved grey-brown volcanic ashlar stone (`maCantera`) for corner quoins, ground arcades, and Baroque portals (*portadas*), and barrel clay roof tiles (`maTile`).
- **New Orleans & Barcelona Overlays:** Double-level wrought-iron lacework galleries (`maIronGallery`) in black and deep carriage-green (`MPAL.iron`), chamfered *xamfrà* street corners, and projecting timber-and-leaded-glass bay windows (`maMirador`).
- **Bruges Canal Gables:** Stepped masonry canal gables (`maBrugesGable`) with stone coping and projecting iron cargo-hoist beams along the canal basins.
- **Inhabited Courtyards:** Every courtyard — whether standalone (`70m-mar-patios.js`) or embedded inside a patio house, tenement, mansion, or palace — is richly inhabited via `maPatioPleasure` (*Korta de Plejar* with azulejo fountain pools and palm/citrus beds), `maPatioVegetable` (*Korta de Gardon* with raised vegetable beds, grape trellis pergolas, wellheads, and potting sheds), or `maPatioWorking` (*Yarda de Guorka* with lean-to summer kitchens, beehive bread ovens, laundry *pila* troughs, and overhead clotheslines).

## Building & Verifying

```bash
python3 kits/marr/build.py
python3 kits/marr/verify.py dist/marr-kit.html --assert --views "Overview,Mixed street — middle — eye level,Mixed street — docks — eye level"
python3 tools/build.py kits/marr --target=halls
python3 kits/marr/verify.py dist/marr-halls.html --assert --views "Opening,The court and the drum,The tower and the signal mast"
python3 tools/check_trades.py kits/marr --src kits/iziz-vernacular/src --src settlements/iziz/src
```

## The Order's Chapterhouse (`mar_hall_chapter`, HM-11b)

The Order of Historians' chapter at Porta Marr (`core/hall/PLAN-CHAPTERHOUSES.md`, HM-11b: 40 monks, rank chapter; its own room
the harbour log, the tide and ship registers) is `KHALL.chapter` set out in the Order's common form (`MRHALL`, a `KHALL.spec`:
`extra/87hr-marr-hall-record.js`) and drawn by the Vernacular's chapter drawer (`vncDraw`, `kits/iziz-vernacular/extra/87hc`) in
Marr's dress (`MRH_DRESS`, `extra/87hs-marr-halls.js`; seeds `38551-38599`): ochre lime wash on a cantera plinth, cantera quoins,
cornice and storey band over an orange fascia, hipped barrel-tile roofs, shuttered casements with rejas, round-headed cantera
doorways, cantera gate pylons, a New Orleans iron gallery along the street front, iron lacework on the court's upper gallery,
azulejo urns of citrus, the pool a Korta de Plejar basin with a tiered fountain (its azulejo wall the Order's blue), and the tower
a Cadiz-style torre-mirador: a rusticated socle over the sealed whisper cell, the harbour clock, an open arcaded belvedere with the
harbour watch's glass, and the port's signal mast and yard, whose halyards hide the aerial. The Order's parts (the parabolic gate,
the drum under its terracotta cone, the blue band, the bell) are the drawer's. Its page is the `halls` target
(`dist/marr-halls.html`: whole, ground cut, upper cut; the Oidong culture bundled for the Order's furniture); `verify.py` adds the
halls' checks (`hall-records`, `hall-layouts`, `chapterhouses`, chapters-only) on that page. Not placed in the city yet (C5).

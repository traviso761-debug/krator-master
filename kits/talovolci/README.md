# kits/talovolci

Standalone `core/engine` building kit for the **Talovolci** (`culture: 'talovolci'`) of the Southern Highlands: Gaulish roundhouse and *murus gallicus* architecture stratified with Gallo-Roman / Izani stone arcades, terracotta pantile roofs, concentric *fanum* temples, `TVMOD` modular houses (`core/modhouse`), Ogham stave signage, clockwise right-handed (`+1`) spirals, and a rounded-spiral village vignette (`tv_spiral_village`).

## Build & Verify

```bash
python tools/textures/pack.py kits/talovolci
python tools/build.py kits/talovolci
KRATOR_GL=gpu python kits/talovolci/verify.py --assert
```

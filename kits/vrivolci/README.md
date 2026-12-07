# kits/vrivolci

Standalone `core/engine` building kit for the **Free Giants / Vrivolci** (`culture: 'vrivolci'`, alias `'free-giants'`) of Tallwalls (*Talodunon* / *Da-Talwal*, Greenstep): Gaulish thatch, *murus gallicus* cribbing, checked *breacan* banners, and clockwise *spirla* emblems overlaid onto battered Dalab cyclopean/trilithon massing and Shumari *ishigaki* + horizontal *ablaq* basalt/travertine/ironstone substrates, with Giant (`4.45 m`) + human freedman (`2.20 m`) dual-scale portals and default-ON furnished interiors.

## Build & Verify

```bash
python tools/textures/pack.py kits/vrivolci
python tools/build.py kits/vrivolci
KRATOR_GL=gpu python kits/vrivolci/verify.py --assert
```

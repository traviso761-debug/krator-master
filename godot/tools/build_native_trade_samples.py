#!/usr/bin/env python3
"""
godot/tools/build_native_trade_samples.py -- the `trade-samples` native pack: proof pieces for the kernel's trade-template
layer (`_native_building_kit.trade_*`, `tent_trade`). The same template, two cultures:

  vern_bakery       trade_bakery, iziz-vernacular   (VERN_TRADES bakers -> vern_bakery)
  dalab_bakehouse   trade_bakery, dalab             (DALAB_TRADES bakers -> dalab_bakehouse: "twin beehive ovens")
  hl_rep_smithy     trade_smithy, highlands-republican
  sy_felt_dye_tent  tent_trade(weaver), scyvoi      (SY_TRADES weavers and dyers gap: "a felt-maker's and dyer's tent")

Builders for the ~160 trade buildings follow this shape: call the template, then customise the Piece.

Run:  python godot/tools/build_native_trade_samples.py
"""
from __future__ import annotations

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402


def build() -> list:
    vb = K.trade_bakery("vern_bakery", "iziz-vernacular", name="Iziz bakery")
    db = K.trade_bakery("dalab_bakehouse", "dalab", w=11.0, d=9.0, name="Dalab bakehouse")
    # Dalab customisation: the twin ovens of the trades note sit under a slatted sun-pergola on the street side
    for x in (-3.0, 3.0):
        db.post(x, 9.0 / 2 + 2.6, 3.4, 0.22, y0=0.0)
    for k in range(9):
        z = 9.0 / 2 + 0.2 + k * 0.3
        db.box("timber", (0.0, 3.5, z), (7.0, 0.08, 0.1), collide=False)
    db.box("timber", (0.0, 3.36, 9.0 / 2 + 2.6), (6.6, 0.2, 0.22))
    sm = K.trade_smithy("hl_rep_smithy", "highlands-republican", name="Republican smithy")
    tent = K.tent_trade("sy_felt_dye_tent", "scyvoi", "weaver", name="Felt-maker's and dyer's tent")
    tent.io = K.trade_io("scyvoi", "dye_yard")
    tent.vat(1.6, 0.8, 0.4, 0.6)
    return [vb, db, sm, tent]


if __name__ == "__main__":
    ps = build()
    if "--dry" in sys.argv:
        for p in ps:
            c = p.compile()
            m = c["meta"]
            print(f"  {p.key}: {m['w']}x{m['d']}x{m['h']} m, {sum(len(x['idx']) // 3 for x in c['prims'])} tris, "
                  f"io {p.io}")
        sys.exit(0)
    K.write_pack("trade-samples", ps, title="Trade template samples", culture="mixed")
    print("trade-samples OK")

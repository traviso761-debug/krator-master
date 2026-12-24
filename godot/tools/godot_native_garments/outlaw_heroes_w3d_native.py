#!/usr/bin/env python3
"""W3 of core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md, fourth batch: W8's three bosses raised to the hero bar (plan 2.2,
the 2.4 table: "W8's boss, raised to the hero bar"), on W3a's rules (outlaw_heroes_w3a_native.py).

  boss_dry_tongue_bf05      Dry-Tongue (m), BF-05 Salt-Thirsters    signature: the looted pelisse and the cracked waterskin
  boss_cracked_davo_bf06    Cracked Davo (m), BF-06 Glass-Eaters    signature: the gas hood, the crack across face and lens
  boss_unit_zero_nine_bf07  Unit Zero-Nine (m), BF-07 Tin-Skulls    signature: the Stalker optic trophy mask

W8's look stays (question 7's default for Davo; W1 already swapped Dry-Tongue's brass cups for the cracked waterskin
and added Davo's face crack): its boss builder (bandits_cluster2_native.build_3_bandit_bosses_for_sex) runs again on
the male body, each piece filed as `bdt_m_hero_*` and the signature piece baked at 2K albedo and normal (1K ORM). Raised
to the bar: one sex (the owner's answer to question 6 made all three male), the fixed face with the morph key the
figure reads (`proportions`; W8 wrote `proportion`), and the props session's hero props in the hands (the registry's
`hold`, `hold_fallback` if missing). W8's own `bdt_*_boss_*` pieces and outfits are left as they are. Writes only
`bdt_m_hero_*` pieces and `out/z_outlaw_w3d_heroes_manifest.json` (apply with patch_native_overlay.py).

  python godot/tools/godot_native_garments/outlaw_heroes_w3d_native.py
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")

import argparse
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Tuple

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import outlaw_heroes_w3a_native as w3a  # noqa: E402  (sets sys.path, HERO, holds, the audit)
import bandits_cluster2_native as b8  # noqa: E402
import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
from garments.core import set_body  # noqa: E402

# tier -> (band code, sex, label, the signature piece's W8 id stem)
HEROES: Dict[str, Tuple[str, str, str]] = {
    "boss_dry_tongue_bf05": ("BF-05", "m", "Dry-Tongue · Chieftain of the BF-05 Salt-Thirsters"),
    "boss_cracked_davo_bf06": ("BF-06", "m", "Cracked Davo · Boss of the BF-06 Glass-Eaters"),
    "boss_unit_zero_nine_bf07": ("BF-07", "m", "Unit Zero-Nine · High Mimic-Lord of the BF-07 Tin-Skulls"),
}
SIGNATURE = {"bdt_m_hero_drytongue_pelisse", "bdt_m_hero_davo_gashood", "bdt_m_hero_unit09_mask"}
OWNER = {"drytongue": "boss_dry_tongue_bf05", "davo": "boss_cracked_davo_bf06", "unit09": "boss_unit_zero_nine_bf07"}


def _owner(gid: str) -> str:
    for k, tid in OWNER.items():
        if gid.startswith(f"bdt_m_hero_{k}_"):
            return tid
    raise KeyError(gid)


def build_all() -> Tuple[Dict[str, List[Dict[str, Any]]], Dict[str, Dict[str, Any]]]:
    """W8's boss builder on the male body, its pieces renamed to the hero bar and the signatures baked at 2K."""
    orig = b8.compile_bdt_piece

    def hero_piece(gid: str, label: str, slot: str, parts: Any, **kw: Any) -> Dict[str, Any]:
        gid = gid.replace("bdt_m_boss_", "bdt_m_hero_")
        kw["role"] = "important_npc"
        if gid in SIGNATURE:
            with w3a.tex_2k():
                ent = orig(gid, label, slot, parts, **kw)
            ent["signature"] = True
            return ent
        return orig(gid, label, slot, parts, **kw)

    orig_tb = lib.tucked_trousers_and_boots

    def clear_boots(gid_legs: str, gid_feet: str, paint_legs: Any, paint_vamp: Any, paint_shaft: Any,
                    paint_cuff: Any = None, bag: float = 0.010, boot_top: float = 0.40) -> Tuple[List[Any], List[Any]]:
        """W8's matched pair (boots `ease_top` 9.5 mm) let Davo's and Dry-Tongue's trousers through their boot tops in
        the W3c-W3e layer audit (26.8k and 20.1k px; their shafts reach top 0.44-0.45, onto the calf). The pair as W2's
        legs_boots cuts it (trousers bag less) with Brann's 22 mm at the top."""
        tr = list(lib.trousers(gid_legs, paint_legs, ease=0.012, ease_end=0.0072, bag=min(bag, 0.006), cuff=lib.core.ANKLE + 0.024))
        bt = list(lib.boots(gid_feet, paint_vamp, paint_shaft, top=boot_top, cuff_paint=paint_cuff or paint_vamp, ease_top=0.022))
        return tr, bt

    b8.compile_bdt_piece = hero_piece
    lib.tucked_trousers_and_boots = clear_boots
    try:
        with b8._protect_core_writes(), lib.cultural_motif_scope(b8.BDT_HEX, b8.BDT_PATTERNS), b8.bdt_pbr_hook():
            set_body("mpfb_male")
            items, recs = b8.build_3_bandit_bosses_for_sex("m")
    finally:
        b8.compile_bdt_piece = orig
        lib.tucked_trousers_and_boots = orig_tb
    per: Dict[str, List[Dict[str, Any]]] = {t: [] for t in HEROES}
    for it in items:
        per[_owner(it["id"])].append(it)
    outs: Dict[str, Dict[str, Any]] = {}
    for tid, (code, _s, label) in HEROES.items():
        r = dict(recs[tid])
        r.pop("primary_sex", None)
        m = dict(r.get("morph") or {})
        if "proportion" in m:
            m["proportions"] = m.pop("proportion")
        slots = {sl: str(r[sl]).replace("bdt_m_boss_", "bdt_m_hero_") for sl in ("head", "torso", "gloves", "legs", "feet", "back")}
        face = {k: r[k] for k in ("ancestry", "skin", "hair_colors", "eye_colors") if k in r}
        face["beard"] = r.get("beard")
        face["morph"] = m
        outs[tid] = w3a.hero_outfit(code, label, slots, w3a.leader_hold(code), face)
    return per, outs


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.parse_args(argv)
    t0 = time.perf_counter()
    per, outs = build_all()
    w3a.HEROES.update(HEROES)
    w3a.audit({tid: (per[tid], {tid: outs[tid]}) for tid in HEROES})
    patches = []
    items: List[Dict[str, Any]] = []
    for tid, (_code, _s, label) in HEROES.items():
        o = outs[tid]
        assert all(k in o["morph"] for k in ("age", "muscle", "weight", "proportions")), f"{tid}: morph keys"
        items += per[tid]
        patches.append({"people_id": "bandits", "tier_id": tid, "share": 0.0, "label": label, "male": o})
    del_f = [{"people_id": "bandits", "sex": "female", "tier_id": tid} for tid in HEROES]
    gnat.write_culture_manifest(culture_id="bandits", people_entry=None, male_items=items, female_items=[],
                                props_list=[], elapsed_sec=time.perf_counter() - t0,
                                manifest_stem="z_outlaw_w3d_heroes", tier_patches=patches, delete_outfits=del_f)
    return 0


if __name__ == "__main__":
    sys.exit(main())

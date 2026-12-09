#!/usr/bin/env python3
"""Godot-native Xanadu guilds, crafts, offices and house seconds (`xanadu_guilds_native.py`, 2026-12-07).

The 21 character tiers of `settlements/xanadu/GUILDS-FITS-PROPS-SCOPE.md` section 2, each an M and an F fit (42 fits),
dressed on the Sultanate's base: Tibetan-layered chuba and robes, Persian and Turkish court detail, saffron and maroon,
the eight-spoked wheel. Every guild mark is a motif or a colour (a wheel boss, a plumb badge, a gold tear, a two-horn
clasp, the Prismarchy spoke colours), never lettering. Patterns come from `core/materials/patterns/xanadu/*`, fabrics
from the compiler's `FABRIC_PBR_SPEC` (1K albedo + normal, 512 ORM).

Tiers (people `xanadu`): guild_goldsmith, guild_spicer, guild_alchemist, guild_mason, craft_weaver_dyer,
craft_silk_grower, craft_wheelwright_qiblai, craft_lacquerer, craft_cacao_tea_hand, salvager_xanadui, merchant_guild,
money_changer, warehouseman, sultan_factor, toll_officer, assayer_strongwall, tears_clerk, tears_escort,
deviser_licence_keeper, twohorns_factor, serai_keeper. The shared `guild` tier keeps its garments; its hold becomes
`xg_factor_fifth_ledger` (scope section 3).

Two halves, so the data can land before the garments are compiled:

1. `--peoples` (no body pieces needed): upserts the 21 tiers into BOTH `peoples.json` twins
   (`core/charactermodels/data/peoples.json`, `godot/data/characters/peoples.json`), each outfit drawn from garments
   that already exist in both kits (the `xan_{m,f}_*` set), with the scope's `xg_*` hand props as holds. This is the
   fallback the HTML labs and Godot draw until the native garments are compiled. Rerunning it is idempotent.
2. The default run (needs the MakeHuman body pieces, which are built locally and gitignored): compiles the 42 native
   fits (`xgf_{m,f}_<tier>_<slot>`, 5 or 6 slots each) into `godot/data/characters/pieces/mpfb_{male,female}/` and
   writes `out/xanadu_guilds_manifest.json`, whose `tier_patches` swap each tier's outfit to its native garments
   (same share, same hold) when `merge_native_overlay.py` runs. The `guild` tier is patched too, for its new hold.

Run, on a machine that has the body pieces (the owner's), from the repo root:

    # 0. once per checkout: the body pieces (Blender + MPFB2, core/charactermodels/README.md) copied into godot/
    #    python3 core/charactermodels/tools/make_mpfb.py male <export dir> && ... female ...
    python3 godot/tools/sync_core.py
    # 1. the tiers in both peoples.json twins (already done in the commit that added this file; idempotent)
    python3 godot/tools/godot_native_garments/xanadu_guilds_native.py --peoples
    python3 godot/tools/sync_core.py --check
    # 2. compile the 42 fits and write the manifest
    python3 -u godot/tools/godot_native_garments/xanadu_guilds_native.py
    # 3. merge every manifest into kit_godot_native.json, godot_native_peoples.json, base_godot_native.gshapes.bin
    #    (it also rewrites godot_native_props.json from the manifests: check `git diff` on it afterwards)
    python3 godot/tools/godot_native_garments/merge_native_overlay.py
    # 4. register, then a turnaround of one M and one F of every tier
    godot --headless --path godot --import
    for t in guild_goldsmith guild_spicer guild_alchemist guild_mason craft_weaver_dyer craft_silk_grower \\
             craft_wheelwright_qiblai craft_lacquerer craft_cacao_tea_hand salvager_xanadui merchant_guild money_changer \\
             warehouseman sultan_factor toll_officer assayer_strongwall tears_clerk tears_escort deviser_licence_keeper \\
             twohorns_factor serai_keeper; do for b in mpfb_male mpfb_female; do
      HERO_PEOPLE=xanadu HERO_TIER=$t HERO_BODY=$b HERO_SHOT=/tmp/xgf/${t}_${b}.png \\
        python3 tools/harness.py lock -- godot --path godot --resolution 1776x888 --script res://tests/character/hero_turnaround.gd
    done; done
    # (in a container without Vulkan: xvfb-run -a godot --path godot --rendering-driver opengl3 ... instead of the lock)

Look at every sheet: front, both sides and back, for clipping through the body and for floating pieces.

Strict non-interference: writes only `godot/data/characters/pieces/*/xgf_*.{glb,gshapes.bin}`,
`out/xanadu_guilds_manifest.json` and (with `--peoples`) the xanadu entry of the two peoples.json twins.
"""
from __future__ import annotations

import copy
from decimal import Decimal
import json
import math
import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
CORE_PEOPLES = REPO_ROOT / "core" / "charactermodels" / "data" / "peoples.json"
GODOT_PEOPLES = GODOT_CHAR_DIR / "peoples.json"
PEOPLE_ID = "xanadu"
CULTURE = "xanadu_guilds"
MANIFEST_STEM = "xanadu_guilds"

if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))


# ===========================================================================================================
# 1. THE TIERS: label, share, fallback outfit (existing xan_* garments), hold (scope section 3 `xg_*` props)
# ===========================================================================================================
# Shares: the 21 new tiers take 0.1183 out of `town` (0.1365 -> 0.0765) and the shared `guild` (0.0777 -> 0.0194,
# the guildmaster alone now); the four guild_* tiers that every Xanadu town draws are a little commoner.
SHARE_TOWN = "0.0765"
SHARE_GUILD = "0.0194"
GUILD_HOLD = {"L": "xg_factor_fifth_ledger"}

# (tier id, label, share, fallback {slot: xan suffix}, hold)
TIERS: List[Tuple[str, str, str, Dict[str, str], Dict[str, Any]]] = [
    ("guild_goldsmith", "Goldsmiths' Guild Master & Journeyman (Erehwon, Qiblai, Gihon)", "0.0070",
     {"head": "guild_hat", "torso": "guild_coat", "legs": "guild_trousers", "feet": "guild_boots"},
     {"R": "xg_chasing_hammer"}),
    ("guild_spicer", "Spicers' Guild Merchant & Grinder (Xanadu, Qiblai)", "0.0070",
     {"head": "rich_turban", "torso": "town_tunic", "legs": "town_trousers", "feet": "town_boots"},
     {"R": "xg_spice_scoop", "L": "xg_saffron_casket"}),
    ("guild_alchemist", "Alchemists' Guild Adept", "0.0070",
     {"head": "guild_hat", "torso": "deviser_coat", "legs": "deviser_trousers", "feet": "deviser_boots"},
     {"R": "xg_crucible_tongs", "L": "xg_alembic_flask"}),
    ("guild_mason", "Masons' Guild Mason (Xanadu, Qiblai)", "0.0070",
     {"head": "town_cap", "torso": "miner_chuba", "legs": "icewarden_trousers", "feet": "town_boots"},
     {"R": "xg_mason_mallet", "L": "xg_bolster_chisel"}),
    ("craft_weaver_dyer", "Silk Weaver & Dyer (Erehwon, Daiyar, Wibhar)", "0.0053",
     {"head": "town_cap", "torso": "town_tunic", "legs": "town_trousers", "feet": "town_boots"},
     {"R": "xg_dye_stick", "L": "xg_silk_skein"}),
    ("craft_silk_grower", "Terrace Silk Grower (Malbari, Strongbow)", "0.0053",
     {"head": "boatman_hat", "torso": "boatman_vest", "legs": "boatman_breeches", "feet": "boatman_sandals"},
     {"L": "xg_silk_skein"}),
    ("craft_wheelwright_qiblai", "Qiblai Prayer-Wheel Maker", "0.0053",
     {"head": "beacon_cap", "torso": "glazier_jacket", "legs": "town_trousers", "feet": "town_boots"},
     {"R": "xg_chasing_hammer", "L": "xg_repousse_punch"}),
    ("craft_lacquerer", "Lacquerer", "0.0053",
     {"head": "town_cap", "torso": "town_tunic", "legs": "town_trousers", "feet": "town_boots"},
     {"R": "xg_lacquer_brush"}),
    ("craft_cacao_tea_hand", "Cacao Presser & Tea Hand (Pher, Kirstabal)", "0.0053",
     {"head": "viridian_hat", "torso": "boatman_vest", "legs": "town_trousers", "feet": "viridian_sandals",
      "back": "viridian_creel"},
     {"m": {"R": "xg_cacao_paddle"}, "f": {"L": "xg_tea_picking_basket"}}),
    ("salvager_xanadui", "Salvagers' Guild Hull Cutter & Glass Puller (Theodiga, Strongbow)", "0.0053",
     {"head": "deviser_hat", "torso": "deviser_coat", "legs": "deviser_trousers", "feet": "deviser_boots"},
     {"R": "xg_salvage_cutting_bar"}),
    ("merchant_guild", "Strongbow Merchants' Guild Merchant", "0.0055",
     {"head": "mint_kavuk", "torso": "magnate_pelisse", "legs": "rich_trousers", "feet": "magnate_boots"},
     {"L": "xg_qud_purse"}),
    ("money_changer", "Money Changer & Fair Broker (Strongbow, Pher)", "0.0053",
     {"head": "rich_turban", "torso": "rich_jama", "legs": "rich_trousers", "feet": "rich_slippers"},
     {"L": "xg_changers_tray"}),
    ("warehouseman", "Pher Warehouseman & Porter", "0.0053",
     {"head": "town_cap", "torso": "town_tunic", "legs": "town_trousers", "feet": "town_boots", "back": "guild_pack"},
     {"R": "strongbow_porter_yoke"}),
    ("sultan_factor", "The Sultan's Factor (Toll House & Landing)", "0.0053",
     {"head": "vizier_kavuk", "torso": "mint_robe", "legs": "rich_trousers", "feet": "vizier_slippers"},
     {"R": "xg_toll_seal", "L": "xg_factor_fifth_ledger"}),
    ("toll_officer", "Customs & Toll Officer (Opal Ford, Strongbow Lift)", "0.0053",
     {"head": "askari_helm", "torso": "askari_cuirass", "legs": "askari_trousers", "feet": "askari_greaves"},
     {"R": "xg_toll_seal"}),
    ("assayer_strongwall", "Strongwall Assayer & Smelter", "0.0053",
     {"head": "miner_hood", "torso": "miner_chuba", "legs": "icewarden_trousers", "feet": "icewarden_boots"},
     {"R": "xg_crucible_tongs"}),
    ("tears_clerk", "Golden Tears Counting-Room Clerk (Gihon)", "0.0053",
     {"head": "magnate_kufi", "torso": "mint_robe", "legs": "rich_trousers", "feet": "rich_slippers"},
     {"L": "xg_tears_counting_ledger"}),
    ("tears_escort", "Golden Tears Caravan Escort", "0.0053",
     {"head": "tears_helm", "torso": "tears_coat", "legs": "tears_trousers", "feet": "tears_boots"},
     {"R": "msh_xanadu_shamshir"}),
    ("deviser_licence_keeper", "Rare Devisers' Licence Keeper & Factor (Theodiga, Thalaba)", "0.0053",
     {"head": "deviser_hat", "torso": "mint_robe", "legs": "deviser_trousers", "feet": "deviser_boots"},
     {"L": "xg_deviser_licence_plaque"}),
    ("twohorns_factor", "Brotherhood of the Two Horns Factor", "0.0053",
     {"head": "twohorns_hat", "torso": "twohorns_coat", "legs": "guild_trousers", "feet": "twohorns_boots"},
     {"R": "xg_twohorns_badge_tally"}),
    ("serai_keeper", "Caravanserai Keeper & Groom", "0.0053",
     {"head": "rich_turban", "torso": "guild_coat", "legs": "town_trousers", "feet": "town_boots"},
     {"L": "xg_qud_purse"}),
]
TIER_IDS = [t[0] for t in TIERS]
SLOTS = ("head", "torso", "gloves", "legs", "feet", "back")


def _hold_for(hold: Dict[str, Any], sex: str) -> Dict[str, str]:
    """A tier's hold: one dict for both sexes, or {"m": {...}, "f": {...}}. Each prop sits in the hand its record names."""
    return dict(hold[sex]) if sex in hold else dict(hold)


def _fallback_outfit(sex: str, fb: Dict[str, str], hold: Dict[str, Any]) -> Dict[str, Any]:
    out: Dict[str, Any] = {sl: f"xan_{sex}_{fb[sl]}" for sl in SLOTS if sl in fb}
    out["hold"] = _hold_for(hold, sex)
    return out


def _dump_peoples(doc: Dict[str, Any]) -> str:
    return json.dumps(doc, indent=1, ensure_ascii=False) + "\n"


def upsert_peoples() -> None:
    """Upsert the 21 tiers (fallback garments) and the guild tier's new hold into BOTH peoples.json twins."""
    for path in (CORE_PEOPLES, GODOT_PEOPLES):
        doc = json.loads(path.read_text(encoding="utf-8"))
        ppl = next(p for p in doc["peoples"] if p.get("id") == PEOPLE_ID)
        tiers: List[List[Any]] = [t for t in ppl["tiers"] if t[0] not in TIER_IDS]
        for t in tiers:
            if t[0] == "town":
                t[1] = float(SHARE_TOWN)
            elif t[0] == "guild":
                t[1] = float(SHARE_GUILD)
        at = next(i for i, t in enumerate(tiers) if t[0] == "guild") + 1
        tiers[at:at] = [[tid, float(sh)] for tid, _lab, sh, _fb, _h in TIERS]
        # positive shares sum to exactly 1.000000 and every 0.0 tier stays last (core/charactermodels/CLAUDE.md)
        pos = [Decimal(str(t[1])) for t in tiers if float(t[1]) > 0.0]
        assert sum(pos) == Decimal("1"), f"{path}: positive shares sum to {sum(pos)}, not 1"
        seen_zero = False
        for t in tiers:
            if float(t[1]) <= 0.0:
                seen_zero = True
            else:
                assert not seen_zero, f"{path}: positive tier {t[0]} after a 0.0 tier"
        ppl["tiers"] = tiers
        labels = ppl.setdefault("tier_labels", {})
        for tid, lab, _sh, _fb, _h in TIERS:
            labels[tid] = lab
        for sex_key, s in (("male", "m"), ("female", "f")):
            outfits = ppl["outfits"][sex_key]
            outfits["guild"]["hold"] = dict(GUILD_HOLD)
            for tid, _lab, _sh, fb, hold in TIERS:
                outfits[tid] = _fallback_outfit(s, fb, hold)
        path.write_text(_dump_peoples(doc), encoding="utf-8", newline="\n")
        print(f"[peoples] {path.relative_to(REPO_ROOT).as_posix()}: {len(TIERS)} tiers upserted into '{PEOPLE_ID}'")


def check_fallback_garments() -> None:
    """Every fallback garment exists in both runtimes' kits with the right slot (no reference to a missing piece)."""
    for body, s in (("mpfb_male", "m"), ("mpfb_female", "f")):
        for kit_p in (REPO_ROOT / "core" / "charactermodels" / "data" / body / "kit.json", GODOT_CHAR_DIR / body / "kit.json"):
            slots = {it["id"]: it["slot"] for it in json.loads(kit_p.read_text(encoding="utf-8"))["items"]}
            for tid, _lab, _sh, fb, _h in TIERS:
                for sl, suf in fb.items():
                    gid = f"xan_{s}_{suf}"
                    assert slots.get(gid) == sl, f"{kit_p}: {tid}.{sl} -> {gid} missing or wrong slot ({slots.get(gid)})"
    print("[peoples] every fallback garment is in both kits, in its slot")


def check_holds(strict: bool = False) -> None:
    """Every hold prop is registered (props.json or godot_native_props.json) and sits in the hand its record names."""
    props: Dict[str, Dict[str, Any]] = {}
    for f in (GODOT_CHAR_DIR / "props.json", GODOT_CHAR_DIR / "godot_native_props.json"):
        for p in json.loads(f.read_text(encoding="utf-8")).get("props", []):
            props[p["id"]] = p
    problems = []
    holds = [("guild", GUILD_HOLD)] + [(t[0], t[4]) for t in TIERS]
    for tid, hold in holds:
        for sex in ("m", "f"):
            for hand, pid in _hold_for(hold, sex).items():
                if pid not in props:
                    problems.append(f"{tid}/{sex}: hold {hand} '{pid}' is not registered yet")
                elif props[pid].get("hand", "R") != hand:
                    problems.append(f"{tid}/{sex}: '{pid}' has hand {props[pid].get('hand')} but is held in {hand}")
    for pr in problems:
        print(f"[holds] {pr}")
    if strict and problems:
        raise SystemExit(f"[holds] {len(problems)} problems")
    if not problems:
        print("[holds] every hold prop is registered, each in its own hand")


# ===========================================================================================================
# 2. PALETTE & PATTERNS (saffron and maroon, gilt wheels; no lettering anywhere)
# ===========================================================================================================
XG_HEX: Dict[str, str] = {
    "xg_saffron":      "#d9902a",  # Sultanate saffron
    "xg_saffron_deep": "#b8661c",
    "xg_kesar":        "#e2a632",  # Saphran's saffron dye
    "xg_maroon":       "#6e1f2a",  # Sultanate maroon
    "xg_maroon_dark":  "#4a1420",
    "xg_gold":         "#d8ae4a",  # gilt thread and badges
    "xg_brass":        "#b8873a",
    "xg_copper":       "#b4643a",
    "xg_iron":         "#4c4e52",
    "xg_steel":        "#7a7e86",
    "xg_leather":      "#6b4426",
    "xg_leather_dark": "#3a2618",
    "xg_hide":         "#a07a52",
    "xg_felt_grey":    "#8a8478",
    "xg_felt_oat":     "#c8b89a",
    "xg_cotton":       "#e6dcc6",
    "xg_muslin":       "#efe6d2",
    "xg_indigo":       "#22305a",
    "xg_madder":       "#9c2e28",
    "xg_mulberry":     "#4f6b2e",
    "xg_straw":        "#cfae6a",
    "xg_palm":         "#a89458",
    "xg_lacquer_red":  "#8e1c16",
    "xg_lacquer_black": "#1c1614",
    "xg_teal":         "#236f72",
    "xg_violet":       "#4a2e66",
    "xg_soot":         "#2a2826",
    "xg_asbestos":     "#b9b4a6",
    "xg_ink":          "#1a1a22",
    "xg_fur":          "#6a5040",
    "xg_slate":        "#3a404c",
    "xg_ivory":        "#e2d5be",
    "xg_turq":         "#39c4bc",
    "xg_moonglass":    "#9ec8cc",
    "xg_cacao":        "#5a3420",
    "xg_tea_green":    "#5e7a3a",
    "xg_yak":          "#5a4232",
    "xg_pomegranate":  "#8a2232",
}

XG_PATTERNS: Dict[str, str] = {
    "xg_wheel":     "xanadu/khalat-wheel-brocade",     # eight-spoked wheels on brocade
    "xg_spoke":     "xanadu/prismarchy-eight-spoke",   # the Prismarchy's spoke colours (Qiblai)
    "xg_mosaic":    "xanadu/xanadu-mosaic-brocade",
    "xg_peacock":   "xanadu/peacock-band",
    "xg_horns":     "xanadu/two-horns-brocade",        # the Brotherhood of the Two Horns
    "xg_damascene": "xanadu/chahar-aina-damascened",   # wheels on damascened steel
    "xg_pangden":   "xanadu/cholet-pangden-stripe",
    "xg_haft":      "xanadu/haft-rangi",
    "xg_zellige":   "xanadu/zellige-star",
}


# ===========================================================================================================
# 3. THE GARMENT STACK (imported only for a compile: it needs the body pieces)
# ===========================================================================================================
G: Dict[str, Any] = {}


def _import_stack() -> None:
    import numpy as np
    import arms_wardrobe_lib as lib
    import compiler as gnat
    from garments import core
    from garments.core import Part, J, L, R, spine_at, head_frame, chest_front, set_body
    from garments.paint import P, B, PN
    from garments.types.torso import torso_tube, stand_collar, pauldron
    from garments.types.limbs import sleeve
    from garments.types.footwear import boots, sandal
    from garments.types.headgear import head_landmarks_exact, brim, hood
    from garments.types.accoutrements import blob, rosette
    from sculpted_hero_kit import draped_turban, open_split_coat
    from chichani_native import _spherical_skull_bowl, _extrude_nape_guard_from_bowl, _brow_band, _sealed_gloves
    from tabisti_native import _outside_in_litham_veil
    from _c2_caravaneers import sculpted_coffer_part, brow_goggles_on_head
    from _c2_props_pbr import strip_non_head_weights_and_slim_glb
    G.update(locals())


# ----- small geometry helpers ------------------------------------------------------------------------------

def _np():
    return G["np"]


def _cyl(name: str, p0: Sequence[float], p1: Sequence[float], r0: float, r1: float, paint: Any,
         n: int = 12, rigid_joint: Optional[str] = "Hips") -> Any:
    np = _np()
    p0a, p1a = np.asarray(p0, dtype=np.float64), np.asarray(p1, dtype=np.float64)
    pt = G["lib"].capped_tube(name, [p0a, 0.5 * (p0a + p1a), p1a], r0, r1, paint, n=n, rigid_joint=rigid_joint)
    pt.no_conform = True
    return pt


def _cord(name: str, pts: Sequence[Sequence[float]], r: float, paint: Any, rigid_joint: str = "Hips") -> Any:
    np = _np()
    pt = G["lib"].capped_tube(name, [np.asarray(p, dtype=np.float64) for p in pts], r, r, paint, n=8, rigid_joint=rigid_joint)
    pt.no_conform = True
    return pt


def _slab(name: str, center: Sequence[float], u: Sequence[float], v: Sequence[float], w: Sequence[float],
          hu: float, hv: float, hw: float, paint: Any, rigid_joint: str = "Hips") -> Any:
    """Rigid chamfered box (tally board, ledger case, licence plaque)."""
    np = _np()
    c = np.asarray(center, dtype=np.float64)
    ax = []
    for a_ in (u, v, w):
        a_ = np.asarray(a_, dtype=np.float64)
        ax.append(a_ / max(float(np.linalg.norm(a_)), 1e-8))
    U, V, W = ax
    Q = np.zeros((4, 8, 3), dtype=np.float64)
    ring = [(-1, -1), (0, -1), (1, -1), (1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0)]
    for ri, (zw, sc) in enumerate([(-hw, 0.08), (-hw, 1.0), (hw, 1.0), (hw, 0.08)]):
        for ci, (su, sv) in enumerate(ring):
            Q[ri, ci] = c + U * (su * hu * sc) + V * (sv * hv * sc) + W * zw
    pt = G["Part"](name, Q, True, ["body"] * 4, paint, rigid_joint=rigid_joint, role="band")
    pt.no_conform = True
    return pt


def _perp(out: Any) -> Any:
    np = _np()
    o = np.asarray(out, dtype=np.float64)
    o = o / max(float(np.linalg.norm(o)), 1e-8)
    up = np.array([0.0, 0.0, 1.0])
    side = np.cross(up, o)
    if float(np.linalg.norm(side)) < 1e-5:
        side = np.array([1.0, 0.0, 0.0])
    return o, side / float(np.linalg.norm(side))


def _wheel_badge(name: str, center: Any, out: Any, r: float, p_rim: Any, p_field: Any,
                 rigid_joint: str = "Spine2") -> List[Any]:
    """The Sultanate's eight-spoked wheel as a raised boss: rim disc, inset field, eight spokes, hub."""
    np = _np()
    rosette = G["rosette"]
    o, side = _perp(out)
    upv = np.cross(o, side)
    c = np.asarray(center, dtype=np.float64)
    parts = [
        rosette(f"{name}_rim", c, o, side, r, p_rim, n=16, thick=0.006, rigid_joint=rigid_joint),
        rosette(f"{name}_field", c + o * 0.0032, o, side, r * 0.80, p_field, n=16, thick=0.004, rigid_joint=rigid_joint),
        rosette(f"{name}_hub", c + o * 0.0058, o, side, r * 0.20, p_rim, n=10, thick=0.004, rigid_joint=rigid_joint),
    ]
    for k in range(8):
        an = k * math.pi / 4.0
        d = side * math.cos(an) + upv * math.sin(an)
        parts.append(_cyl(f"{name}_spoke{k}", c + o * 0.0060 + d * (r * 0.18), c + o * 0.0060 + d * (r * 0.78),
                          r * 0.075, r * 0.075, p_rim, n=6, rigid_joint=rigid_joint))
    for pt in parts:
        pt.no_conform = True
    return parts


def _chest_anchor(hosts: Any, z: float, x: float = 0.0, extra: float = 0.030) -> Tuple[Any, Any]:
    return G["lib"].anchor_on_part(hosts, G["chest_front"](z, extra, x=x), sink=-0.003)


def _surface_samples(hosts: Sequence[Any]) -> Any:
    """Host garment points plus the bare body (no arms): what a hanging panel must stay in front of / behind."""
    np = _np()
    core = G["core"]
    chunks = [core.CO[~core.ARM]]
    for h in hosts:
        if h is not None and getattr(h, "P", None) is not None:
            chunks.append(h.P.reshape(-1, 3))
    return np.vstack(chunks)


def _hang_panel(name: str, z_top: float, z_bot: float, half_w: float, paint: Any, hosts: Sequence[Any],
                back: bool = False, clearance: float = 0.012, leg_clear: float = 0.040, thick: float = 0.006,
                rows: int = 12, cols: int = 7, taper: float = 1.0, cloth_layer: int = 2) -> Any:
    """A proud front (or back) panel: apron, tabard, kneeling apron, cutting apron.

    Each column follows the most forward (backward) host point at that height plus clearance; below the waist it never
    retreats toward the body (it hangs from the belly or the seat like real cloth), and below the crotch it keeps
    `leg_clear` off the bare legs so the trousers' bag stays inside it. Two surfaces, closed, `no_conform`.
    """
    np = _np()
    core = G["core"]
    pts = _surface_samples(hosts)
    sgn = 1.0 if back else -1.0
    cx = float(G["spine_at"](core.WAIST)[0])
    xs = [cx + half_w * (-1.0 + 2.0 * k / (cols - 1)) for k in range(cols)]
    zs = [z_top + (z_bot - z_top) * i / (rows - 1) for i in range(rows)]
    Y = np.zeros((rows, cols))
    prev = [None] * cols
    for i, z in enumerate(zs):
        w_i = 1.0 - (1.0 - taper) * (i / (rows - 1))
        for k in range(cols):
            x = cx + (xs[k] - cx) * w_i
            m = (np.abs(pts[:, 0] - x) < max(0.022, half_w / (cols - 1))) & (np.abs(pts[:, 2] - z) < 0.028)
            sy = float(G["spine_at"](min(max(z, core.CROTCH), core.TOP))[1])
            m &= (pts[:, 1] < sy + 0.02) if not back else (pts[:, 1] > sy - 0.02)
            extra = clearance + (leg_clear if z < core.CROTCH + 0.02 else 0.0)
            if np.any(m):
                y = (float(pts[m, 1].min()) - extra) if not back else (float(pts[m, 1].max()) + extra)
            else:
                y = prev[k] if prev[k] is not None else float(G["spine_at"](max(z, core.CROTCH))[1]) + sgn * 0.16
            if prev[k] is not None and z < core.WAIST:
                y = min(y, prev[k]) if not back else max(y, prev[k])
            Y[i, k] = y
            prev[k] = y
    Q = np.zeros((rows, 2 * cols, 3), dtype=np.float64)
    for i, z in enumerate(zs):
        w_i = 1.0 - (1.0 - taper) * (i / (rows - 1))
        for k in range(cols):
            x = cx + (xs[k] - cx) * w_i
            y = Y[i, k]
            Q[i, k] = [x, y + sgn * 0.5 * thick, z]
            Q[i, 2 * cols - 1 - k] = [x, y - sgn * 0.5 * thick, z]
    pt = G["Part"](name, Q, True, ["body"] * rows, paint, role="band")
    pt.no_conform = True
    if float(z_bot) < core.CROTCH + 0.02:
        pt.cloth = {"start": 1, "stiff": 0.26, "layer": cloth_layer}
    return pt


def _hip_hang(name: str, side: str, z_w: float, length: float, paint_cord: Any, end_parts_fn: Any,
              dx: float = 0.172, dy: float = -0.040) -> List[Any]:
    """A short cord from the belt at one hip with something on its end (keys, seal, tally, licence tag)."""
    np = _np()
    sp = G["spine_at"](z_w)
    sx = 1.0 if side == "L" else -1.0
    top = np.array([float(sp[0]) + sx * dx, float(sp[1]) + dy, z_w - 0.030])
    bot = top + np.array([sx * 0.010, 0.0, -length])
    parts = [_cord(f"{name}_cord", [top, 0.5 * (top + bot) + np.array([sx * 0.004, -0.004, 0.0]), bot], 0.0035, paint_cord)]
    parts.extend(end_parts_fn(bot))
    return parts


# ----- garment assemblies ----------------------------------------------------------------------------------

def _piece(gid: str, label: str, slot: str, parts: Sequence[Any], covers_hair: bool = False,
           covers_face: bool = False, legged: bool = False) -> Dict[str, Any]:
    """`compile_c2_piece`'s rules (non-head pieces capped under the neck line, weights slimmed), no cache."""
    np = _np()
    core, gnat = G["core"], G["gnat"]
    flat = gnat._flatten_parts(parts)
    if slot not in ("head", "back"):
        z_cap = float(core.TOP) - 0.009
        for pt in flat:
            if getattr(pt, "P", None) is not None and pt.P.ndim == 3:
                rj = getattr(pt, "rigid_joint", None)
                lim_x = 0.102 if rj in ("LeftShoulder", "RightShoulder", "LeftArm", "RightArm") else 0.112
                med = np.abs(pt.P[..., 0]) <= lim_x
                pt.P[..., 2] = np.where(med & (pt.P[..., 2] > z_cap), z_cap, pt.P[..., 2])
    ent = gnat.compile_godot_garment(gid=gid, label=label, slot=slot, parts=flat, culture=CULTURE,
                                     covers_hair=covers_hair, covers_face=covers_face, legged=legged, open_torso=False)
    G["strip_non_head_weights_and_slim_glb"](GODOT_CHAR_DIR / ent["glb"], slot)
    return ent


class Torso:
    """A Layer-Audit-clean single-wall coat (pre-expanded armscyes) and the proud layers over it."""

    def __init__(self, gid: str, coat_p: Any, slv_p: Optional[Any], z_hem: float, flare: float = 0.09,
                 slv_end: str = "wrist", ease: float = 0.020) -> None:
        core, lib = G["core"], G["lib"]
        self.gid = gid
        self.trunk = G["torso_tube"](f"{gid}_coat", core.TOP - 0.008, z_hem, ease, coat_p, n=48, rows=20,
                                     hang_from=core.WAIST - 0.02, flare=flare, group_below=core.CROTCH + 0.02,
                                     hull_from=core.CHEST + 0.02)
        self.parts: List[Any] = [self.trunk]
        self.hosts: List[Any] = [self.trunk]
        if slv_p is not None:
            slvs = lib.tapered_sleeves(gid, slv_p, end=slv_end, ease=0.015, ease_end=0.0078)
            lib.pre_expand_trunk_for_sleeves(self.trunk, slvs)
            self.parts.append(slvs)
        self.belt = None

    def collar(self, p: Any, high: float = 0.024) -> "Torso":
        np = _np()
        col = G["stand_collar"](f"{self.gid}_col", p, high=high)
        col.P[..., 2] = np.minimum(col.P[..., 2], G["core"].TOP - 0.010)
        self.parts.append(col)
        return self

    def yoke(self, p: Any, width: float = 0.108, drop: float = 0.088, tag: str = "yoke") -> "Torso":
        y = G["lib"].proud_collar_shawl(f"{self.gid}_{tag}", width, p, list(self.hosts), drop=drop)
        self.parts.append(y)
        self.hosts.append(y)
        return self

    def sash(self, p: Any, width: float = 0.056, left_shoulder: bool = True, tag: str = "sash") -> Any:
        s = G["lib"].proud_sash_baldric(f"{self.gid}_{tag}", p, host_parts=list(self.hosts), width=width,
                                        high=(math.pi * 0.45) if left_shoulder else (-math.pi * 0.45))
        self.parts.append(s)
        self.hosts.append(s)
        return s

    def panel(self, tag: str, z_top: float, z_bot: float, half_w: float, p: Any, back: bool = False,
              clearance: float = 0.012, taper: float = 1.0) -> Any:
        pn = _hang_panel(f"{self.gid}_{tag}", z_top, z_bot, half_w, p, self.hosts, back=back, clearance=clearance,
                         taper=taper)
        self.parts.append(pn)
        self.hosts.append(pn)
        return pn

    def open_robe(self, p: Any, z_bot: float, gap: float = 0.50, flare: float = 0.10, ease: float = 0.044) -> Any:
        """A sleeveless open over-robe's skirts, over the coat (the yoke reads as its shoulders)."""
        core = G["core"]
        ro = G["open_split_coat"](f"{self.gid}_overrobe", core.WAIST + 0.01, z_bot, ease=ease, p_coat=p,
                                  front_gap_rad=gap, flare_bot=flare)
        self.parts.append(ro)
        self.hosts.append(ro)
        return ro

    def girdle(self, p: Any, z_bot: Optional[float] = None, z_top: Optional[float] = None) -> Any:
        core = G["core"]
        b = G["lib"].proud_waist_belt(f"{self.gid}_belt", core.WAIST - 0.032 if z_bot is None else z_bot,
                                      core.WAIST + 0.024 if z_top is None else z_top, p, host_parts=list(self.hosts))
        self.parts.append(b)
        self.hosts.append(b)
        self.belt = b
        return b

    def pauldrons(self, p: Any, reach: float = 0.30) -> "Torso":
        for s in (G["L"], G["R"]):
            self.parts.append(G["pauldron"](f"{self.gid}_pld_{s[0]}", s, p, reach=reach, ease=0.024, flare_end=0.96))
        return self

    def badge_wheel(self, p_rim: Any, p_field: Any, z: Optional[float] = None, x: float = 0.0, r: float = 0.028) -> "Torso":
        core = G["core"]
        anch, nrm = _chest_anchor(self.hosts, core.CHEST + 0.015 if z is None else z, x=x)
        self.parts.extend(_wheel_badge(f"{self.gid}_wheel", anch + nrm * 0.002, nrm, r, p_rim, p_field))
        return self

    def belt_items(self, items: Sequence[Tuple[str, float, Tuple[float, float, float], Any]]) -> "Torso":
        """Pouches and cases riding the belt: (tag, angle from front, size xyz, paint)."""
        np = _np()
        core = G["core"]
        assert self.belt is not None, "belt_items needs girdle() first"
        for tag, ang, size, p in items:
            tgt = np.array([math.sin(ang) * 0.17, -math.cos(ang) * 0.15, core.WAIST - 0.008])
            pa, pn = G["lib"].anchor_on_part(self.belt, tgt, sink=-0.006)
            bl = G["blob"](f"{self.gid}_{tag}", pa, size, p, n=12, rows=5, out=pn, role="accessory")
            bl.no_conform = True
            self.parts.append(bl)
        return self

    def add(self, *parts: Any) -> "Torso":
        for p in parts:
            self.parts.append(p)
        return self

    def compile(self, label: str) -> Dict[str, Any]:
        return _piece(self.gid, label, "torso", self.parts)


def _head_cap(gid: str, p_cap: Any, p_band: Optional[Any] = None, f_brow: float = 0.64,
              crown_lift: float = 0.0185) -> List[Any]:
    parts = [G["_spherical_skull_bowl"](f"{gid}_bowl", p_cap, f_brow=f_brow, ease=0.019, crown_lift=crown_lift)]
    if p_band is not None:
        parts.append(G["_brow_band"](f"{gid}_band", p_band, f0=0.62, f1=0.76, ease=0.026, flare=0.004))
    return parts


def _head_front(f: float = 0.78, out: float = 0.128) -> Tuple[Any, Any]:
    a, b, up, bk, left = G["head_frame"]()
    return a + (b - a) * f - bk * out, -bk


def _cap_wheel(gid: str, host: Any, p_rim: Any, p_field: Any, f: float = 0.80, r: float = 0.022) -> List[Any]:
    tgt, fwd = _head_front(f)
    anch, _ = G["lib"].anchor_on_part(host, tgt, sink=-0.004)
    return _wheel_badge(f"{gid}_capwheel", anch, fwd, r, p_rim, p_field, rigid_joint="Head")


def _kavuk(gid: str, p_body: Any, p_wrap: Any, height: float = 1.55, r_lat: float = 0.104, r_fb: float = 0.116) -> List[Any]:
    """A stiff tall kavuk: an oval felt column on the crown, a turban wrap round its foot."""
    np = _np()
    a, b, up, bk, left = G["head_frame"]()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])])
    h_sp = float(np.linalg.norm(b - a))
    rows, n = 10, 36
    Q = np.zeros((rows + 2, n, 3))
    z0, z1 = 0.80 * h_sp, height * h_sp
    for ri in range(rows):
        t = ri / (rows - 1)
        z = z0 + (z1 - z0) * t
        sc = 1.0 + 0.05 * math.sin(math.pi * t)
        for ci in range(n):
            ph = 2.0 * math.pi * ci / n
            Q[ri + 1, ci] = a_mid + up * z + left * (math.cos(ph) * r_lat * sc) + fwd * (math.sin(ph) * r_fb * sc - 0.006)
    Q[0] = a_mid + up * (z0 + 0.004) + (Q[1] - (a_mid + up * z0)) * 0.10
    Q[-1] = a_mid + up * (z1 + 0.012) + (Q[-2] - (a_mid + up * z1)) * 0.10
    col = G["Part"](f"{gid}_kavuk", Q, True, ["body"] * (rows + 2), p_body, rigid_joint="Head", role="band")
    col.no_conform = True
    wrap = G["_brow_band"](f"{gid}_wrap", p_wrap, f0=0.64, f1=0.86, ease=0.030, flare=0.010)
    return [G["_spherical_skull_bowl"](f"{gid}_bowl", p_body, f_brow=0.64, ease=0.019), col, wrap]


def _ear_pen(gid: str, p_pen: Any) -> Any:
    """A reed pen tucked behind the right ear."""
    np = _np()
    a, b, up, bk, left = G["head_frame"]()
    c = a + (b - a) * 0.48 - left * 0.096 + bk * 0.012
    return _cyl(f"{gid}_earpen", c - bk * 0.050 + up * 0.010, c + bk * 0.045 - up * 0.012, 0.0034, 0.0022, p_pen,
                n=6, rigid_joint="Head")


def _sleeve_guards(gid: str, p: Any, f0: float = 0.56, f1: float = 0.97, ease: float = 0.020) -> List[Any]:
    out = []
    for s in (G["L"], G["R"]):
        sg = G["sleeve"](f"{gid}_guard_{s[0]}", s, p, f0=f0, f1=f1, ease=ease, flare=0.006, rows=7, n=22)
        sg.role = "cuff"
        out.append(sg)
    return out


def _legs_feet(pref: str, p_legs: Any, p_vamp: Any, p_shaft: Any, p_cuff: Any = None, bag: float = 0.012,
               boot_top: float = 0.42) -> Tuple[List[Any], List[Any]]:
    return G["lib"].tucked_trousers_and_boots(f"{pref}_legs", f"{pref}_feet", p_legs, p_vamp, p_shaft,
                                              paint_cuff=p_cuff, bag=bag, boot_top=boot_top)


def _back_pack(pref: str, torso_ent: Dict[str, Any], p_pad: Any, build_fn: Any) -> List[Any]:
    pad, oc = G["lib"].dorsal_pack_pad(f"{pref}_back", torso_ent, p_pad)
    return [pad] + list(build_fn(oc))


# ===========================================================================================================
# 4. PAINTS
# ===========================================================================================================

def _paints() -> Dict[str, Any]:
    P, B, PN = G["P"], G["B"], G["PN"]
    gilt_hem = lambda bg: [B("bottom", 0.0, 0.10, "xg_wheel", "xg_gold", bg, 0.10)]
    return {
        # robes and coats
        "maroon_robe": P("xg_maroon", 0.05, gilt_hem("xg_maroon"), fabric="cloth.wool.fulled"),
        "maroon_official": P("xg_maroon_dark", 0.04, gilt_hem("xg_maroon_dark"),
                             panels=[PN(0.44, 0.56, "xg_damascene", "xg_gold", "xg_maroon_dark", 0.20)], fabric="cloth.silk"),
        "brocade_chuba": P("xg_maroon_dark", 0.04, [B("bottom", 0.0, 0.08, "solid", "xg_gold")],
                           panels=[PN(0.0, 1.0, "xg_wheel", "xg_gold", "xg_maroon_dark", 0.22)], fabric="cloth.brocade.damask"),
        "saffron_robe": P("xg_saffron", 0.05, [B("bottom", 0.0, 0.08, "xg_pangden", "xg_maroon", "xg_saffron", 0.10)],
                          fabric="cloth.silk.slub"),
        "saffron_tabard": P("xg_saffron", 0.04, [B("bottom", 0.0, 0.10, "xg_wheel", "xg_maroon", "xg_saffron", 0.12)],
                            panels=[PN(0.38, 0.62, "xg_wheel", "xg_maroon", "xg_saffron", 0.24)], fabric="cloth.weave.twill"),
        "saffron_sash": P("xg_kesar", 0.04, [B("bottom", 0.0, 0.22, "xg_pangden", "xg_maroon", "xg_kesar", 0.12)],
                          fabric="cloth.silk"),
        "spoke_sash": P("xg_maroon", 0.04, panels=[PN(0.0, 1.0, "xg_spoke", "xg_gold", "xg_maroon", 0.30)], fabric="cloth.silk"),
        "scholar_robe": P("xg_slate", 0.05, [B("bottom", 0.0, 0.08, "xg_haft", "xg_gold", "xg_slate", 0.10)], fabric="cloth.silk"),
        "dark_robe": P("xg_ink", 0.06, [B("bottom", 0.0, 0.05, "solid", "xg_gold")], fabric="cloth.wool"),
        "long_coat": P("xg_pomegranate", 0.05, [B("bottom", 0.0, 0.07, "solid", "xg_fur")],
                       panels=[PN(0.40, 0.60, "xg_mosaic", "xg_gold", "xg_pomegranate", 0.22)], fabric="cloth.wool.fulled"),
        "travel_felt": P("xg_yak", 0.06, [B("bottom", 0.0, 0.10, "xg_horns", "xg_saffron", "xg_yak", 0.12)], fabric="cloth.felt.boiled"),
        "host_vest": P("xg_teal", 0.04, [B("bottom", 0.0, 0.10, "xg_zellige", "xg_gold", "xg_teal", 0.12)],
                       panels=[PN(0.0, 1.0, "xg_peacock", "xg_gold", "xg_teal", 0.18)], fabric="cloth.velvet"),
        "plain_shirt": P("xg_cotton", 0.08, fabric="cloth.cotton.coarse"),
        "muslin": P("xg_muslin", 0.06, fabric="cloth.cotton.muslin"),
        "short_tunic": P("xg_cotton", 0.07, [B("bottom", 0.0, 0.08, "xg_pangden", "xg_saffron", "xg_cotton", 0.10)], fabric="cloth.cotton.coarse"),
        "quilt_coat": P("xg_felt_grey", 0.06, [B("bottom", 0.0, 0.06, "solid", "xg_maroon")], fabric="cloth.quilted.channel"),
        "smock": P("xg_ivory", 0.07, [B("bottom", 0.0, 0.05, "solid", "xg_lacquer_black")], fabric="cloth.cotton.coarse"),
        "wrap_coat": P("xg_mulberry", 0.06, [B("bottom", 0.0, 0.06, "xg_pangden", "xg_saffron", "xg_mulberry", 0.10)], fabric="cloth.ramie.stepped"),
        "heavy_leather_coat": P("xg_leather_dark", 0.05, fabric="leather.cuir_bouilli"),
        "mail": P("xg_steel", 0.03, fabric="armor.mail.hamata"),
        "lamellar": P("xg_iron", 0.03, [B("bottom", 0.0, 0.08, "solid", "xg_gold")], fabric="armor.lamellar.iron"),
        "padded_cape": P("xg_felt_oat", 0.06, [B("bottom", 0.0, 0.12, "solid", "xg_saffron_deep")], fabric="cloth.quilted.diamond"),
        # aprons
        "leather_apron": P("xg_leather", 0.06, [B("bottom", 0.0, 0.05, "solid", "xg_leather_dark")], fabric="leather.polished"),
        "hide_apron": P("xg_hide", 0.07, fabric="leather.buckskin"),
        "studded_apron": P("xg_leather_dark", 0.05, fabric="leather.pteruges.studded"),
        "indigo_apron": P("xg_indigo", 0.08, [B("bottom", 0.0, 0.20, "solid", "xg_violet")], fabric="cloth.canvas.oiled"),
        "madder_apron": P("xg_madder", 0.08, [B("bottom", 0.0, 0.20, "solid", "xg_maroon_dark")], fabric="cloth.canvas.oiled"),
        "asbestos_apron": P("xg_asbestos", 0.07, fabric="cloth.felt.boiled"),
        "feed_apron": P("xg_felt_oat", 0.07, fabric="cloth.weave.burlap"),
        "scorched_robe": P("xg_slate", 0.06, [B("bottom", 0.0, 0.10, "solid", "xg_soot")], fabric="cloth.canvas.oiled"),
        # head
        "felt_cap": P("xg_felt_grey", 0.06, fabric="cloth.felt"),
        "brocade_cap": P("xg_maroon", 0.04, panels=[PN(0.0, 1.0, "xg_wheel", "xg_gold", "xg_maroon", 0.30)], fabric="cloth.brocade.damask"),
        "kavuk_white": P("xg_ivory", 0.05, fabric="cloth.felt"),
        "turban_saffron": P("xg_kesar", 0.05, [B("bottom", 0.0, 0.25, "xg_pangden", "xg_maroon", "xg_kesar", 0.10)], fabric="cloth.silk.slub"),
        "turban_maroon": P("xg_maroon", 0.05, [B("bottom", 0.0, 0.25, "xg_wheel", "xg_gold", "xg_maroon", 0.12)], fabric="cloth.silk.shot"),
        "head_wrap_indigo": P("xg_indigo", 0.06, fabric="cloth.cotton.coarse"),
        "head_wrap_madder": P("xg_madder", 0.06, fabric="cloth.cotton.coarse"),
        "straw": P("xg_straw", 0.07, [B("bottom", 0.0, 0.12, "solid", "xg_maroon")], fabric="straw.plaited"),
        "palm": P("xg_palm", 0.07, fabric="straw.reed.plaited"),
        "soot_hood": P("xg_soot", 0.06, fabric="cloth.felt.boiled"),
        "fur": P("xg_fur", 0.06, fabric="fur.astrakhan"),
        "fleece": P("xg_felt_oat", 0.06, fabric="fur.yak"),
        # metals, leathers, small goods
        "gold": P("xg_gold", 0.03, fabric="metal.gold"),
        "brass": P("xg_brass", 0.03, fabric="metal.brass"),
        "copper": P("xg_copper", 0.03, fabric="metal.bronze"),
        "iron": P("xg_iron", 0.03, fabric="metal.iron"),
        "steel": P("xg_steel", 0.03, fabric="metal.steel.brushed"),
        "maroon_field": P("xg_maroon", 0.03, fabric="cloth.velvet"),
        "saffron_field": P("xg_saffron", 0.03, fabric="cloth.velvet"),
        "turq": P("xg_turq", 0.02, fabric="beads.glass"),
        "smoked_glass": P("xg_soot", 0.02, fabric="glass.moonglass.leaded"),
        "moonglass": P("xg_moonglass", 0.02, fabric="glass.moonglass.leaded"),
        "belt": P("xg_leather", 0.05, [B("bottom", 0.0, 0.30, "solid", "xg_gold")], fabric="leather.polished"),
        "belt_dark": P("xg_leather_dark", 0.05, fabric="leather.polished"),
        "rope": P("xg_palm", 0.07, fabric="cloth.weave.burlap"),
        "wood": P("xg_hide", 0.06, fabric="straw.reed.plaited"),
        "ink": P("xg_ink", 0.04, fabric="leather.polished"),
        "lacquer": P("xg_lacquer_red", 0.02, fabric="armor.lamellar.urushi"),
        "burlap": P("xg_cacao", 0.08, fabric="cloth.weave.burlap"),
        "basket": P("xg_straw", 0.08, fabric="straw.plaited"),
        "leaf": P("xg_tea_green", 0.06, fabric="cloth.silk.slub"),
        # legs and feet
        "trousers_maroon": P("xg_maroon_dark", 0.06, fabric="cloth.wool"),
        "trousers_indigo": P("xg_indigo", 0.06, fabric="cloth.cotton.coarse"),
        "trousers_oat": P("xg_felt_oat", 0.07, fabric="cloth.cotton.coarse"),
        "trousers_slate": P("xg_slate", 0.06, fabric="cloth.weave.twill"),
        "trousers_yak": P("xg_yak", 0.06, fabric="cloth.wool.fulled"),
        "boot": P("xg_leather_dark", 0.05, fabric="leather.polished"),
        "boot_red": P("xg_pomegranate", 0.05, [B("top", 0.0, 0.10, "solid", "xg_gold")], fabric="leather.polished"),
        "boot_saffron": P("xg_saffron_deep", 0.05, fabric="leather.polished"),
        "sandal_sole": P("xg_leather", 0.06, fabric="leather.buckskin"),
    }


# ===========================================================================================================
# 5. THE 21 FITS (one builder per tier; `s` is 'm' or 'f', the body already set)
# ===========================================================================================================
# Coordinates: -Y front, +Y back, +X the body's left, Z up. Each builder returns its garment entries.

def _gauntlets(pref: str, cuff: Any, hand: Any, f0: float = 0.60) -> List[Any]:
    return G["_sealed_gloves"](f"{pref}_gloves", cuff, hand, f0=f0)


def fit_guild_goldsmith(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Leather apron over a short brocade chuba, sleeve guards, a gold-thread wheel on the cap."""
    core = G["core"]
    pref, out = f"xgf_{s}_goldsmith", []
    hd = _head_cap(f"{pref}_head", pt["brocade_cap"], pt["gold"])
    hd += _cap_wheel(f"{pref}_head", hd[0], pt["gold"], pt["maroon_field"])
    out.append(_piece(f"{pref}_head", "Goldsmith's Brocade Cap & Gold Wheel", "head", hd, covers_hair=True))
    t = Torso(f"{pref}_torso", pt["brocade_chuba"], pt["brocade_chuba"], core.CROTCH - 0.06, flare=0.07)
    t.collar(pt["gold"]).girdle(pt["belt"])
    t.panel("apron", core.CHEST - 0.03, core.KNEE + 0.06, 0.15, pt["leather_apron"])
    t.belt_items([("pouch_L", 0.95, (0.050, 0.030, 0.060), pt["leather_apron"])])
    out.append(t.compile("Goldsmith's Brocade Chuba & Leather Apron"))
    out.append(_piece(f"{pref}_gloves", "Goldsmith's Leather Sleeve Guards", "gloves",
                      _sleeve_guards(f"{pref}_gloves", pt["leather_apron"])))
    lg, ft = _legs_feet(pref, pt["trousers_maroon"], pt["boot"], pt["boot"], pt["gold"])
    out.append(_piece(f"{pref}_legs", "Goldsmith's Wool Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Goldsmith's Ankle Boots", "feet", ft, legged=True))
    return out


def fit_guild_spicer(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Saffron-dyed sash, a sleeveless over-robe, a muslin face cloth for grinding; a pomander chain."""
    np = _np()
    core = G["core"]
    pref, out = f"xgf_{s}_spicer", []
    hd = G["draped_turban"](f"{pref}_turban", pt["turban_saffron"], pt["turban_maroon"], pt["gold"], None,
                            width_scale=1.02, height_scale=1.02)
    hd.append(G["_outside_in_litham_veil"](f"{pref}_veil", pt["muslin"]))
    out.append(_piece(f"{pref}_head", "Spicer's Saffron Turban & Muslin Grinding Cloth", "head", hd, covers_hair=True,
                      covers_face=True))
    t = Torso(f"{pref}_torso", pt["plain_shirt"], pt["plain_shirt"], core.CROTCH - 0.10, flare=0.06)
    t.collar(pt["saffron_sash"]).yoke(pt["maroon_robe"], width=0.112, drop=0.090)
    t.open_robe(pt["maroon_robe"], core.KNEE - 0.06, gap=0.52)
    t.girdle(pt["saffron_sash"])

    def pomander(bot: Any) -> List[Any]:
        return [_cyl(f"{pref}_pomander", bot + np.array([0, 0, 0.004]), bot - np.array([0, 0, 0.050]), 0.022, 0.020,
                     pt["brass"], n=12)]
    t.add(*_hip_hang(f"{pref}_pom", "L", core.WAIST, 0.10, pt["gold"], pomander, dx=0.20, dy=-0.07))
    out.append(t.compile("Spicer's Sleeveless Over-Robe, Saffron Sash & Pomander"))
    lg, ft = _legs_feet(pref, pt["trousers_indigo"], pt["boot_saffron"], pt["boot_saffron"], pt["maroon_field"], bag=0.020,
                        boot_top=0.30)
    out.append(_piece(f"{pref}_legs", "Spicer's Indigo Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Spicer's Saffron Leather Shoes", "feet", ft, legged=True))
    return out


def fit_guild_alchemist(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """A long scorched-hem robe, leather gauntlets, smoked-glass goggles on a band, a reagent bandolier."""
    np = _np()
    core = G["core"]
    pref, out = f"xgf_{s}_alchemist", []
    hd = _head_cap(f"{pref}_head", pt["felt_cap"], None)
    hd += G["brow_goggles_on_head"](f"{pref}_gog", pt["belt_dark"], pt["brass"], pt["smoked_glass"], f_h=0.80)
    out.append(_piece(f"{pref}_head", "Alchemist's Felt Cap & Smoked-Glass Goggles", "head", hd, covers_hair=True))
    t = Torso(f"{pref}_torso", pt["scorched_robe"], pt["scorched_robe"], core.ANKLE + 0.16, flare=0.11)
    t.collar(pt["maroon_field"])
    band = t.sash(pt["belt_dark"], width=0.050)
    t.girdle(pt["belt_dark"])
    for k, zf in enumerate((0.30, 0.45, 0.60, 0.75)):
        z = core.WAIST + (core.SHOULDER - core.WAIST) * zf
        x = 0.14 - 0.26 * zf
        anch, nrm = G["lib"].anchor_on_part(band, np.array([x, -0.20, z]), sink=-0.006)
        t.add(_cyl(f"{pref}_vial{k}", anch + nrm * 0.010 + np.array([0, 0, 0.030]), anch + nrm * 0.010 - np.array([0, 0, 0.030]),
                   0.010, 0.010, pt["moonglass"], n=10, rigid_joint="Spine2"),
              _cyl(f"{pref}_vcap{k}", anch + nrm * 0.010 + np.array([0, 0, 0.042]), anch + nrm * 0.010 + np.array([0, 0, 0.028]),
                   0.007, 0.011, pt["brass"], n=8, rigid_joint="Spine2"))
    out.append(t.compile("Alchemist's Scorched-Hem Robe & Reagent Bandolier"))
    out.append(_piece(f"{pref}_gloves", "Alchemist's Leather Gauntlets", "gloves",
                      _gauntlets(pref, pt["leather_apron"], pt["belt_dark"], f0=0.58)))
    lg, ft = _legs_feet(pref, pt["trousers_slate"], pt["boot"], pt["boot"])
    out.append(_piece(f"{pref}_legs", "Alchemist's Twill Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Alchemist's Boots", "feet", ft, legged=True))
    return out


def fit_guild_mason(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """A felted skull cap, a quilted short coat, a hide kneeling apron; a plumb-line badge."""
    np = _np()
    core = G["core"]
    pref, out = f"xgf_{s}_mason", []
    out.append(_piece(f"{pref}_head", "Mason's Felted Skull Cap", "head",
                      _head_cap(f"{pref}_head", pt["felt_cap"], None, crown_lift=0.012), covers_hair=True))
    t = Torso(f"{pref}_torso", pt["quilt_coat"], pt["quilt_coat"], core.CROTCH - 0.04, flare=0.05)
    t.collar(pt["maroon_field"]).girdle(pt["belt_dark"])
    t.panel("kneeler", core.WAIST - 0.02, core.KNEE - 0.10, 0.16, pt["hide_apron"], clearance=0.014)
    anch, nrm = _chest_anchor(t.hosts, core.CHEST + 0.02, x=0.07)
    t.add(G["rosette"](f"{pref}_plumb_disc", anch + nrm * 0.002, nrm, _perp(nrm)[1], 0.020, pt["brass"], n=12, thick=0.005,
                       rigid_joint="Spine2"),
          _cyl(f"{pref}_plumb_line", anch + nrm * 0.006, anch + nrm * 0.006 - np.array([0, 0, 0.034]), 0.0018, 0.0018,
               pt["gold"], n=6, rigid_joint="Spine2"),
          _cyl(f"{pref}_plumb_bob", anch + nrm * 0.006 - np.array([0, 0, 0.032]), anch + nrm * 0.006 - np.array([0, 0, 0.050]),
               0.006, 0.0012, pt["brass"], n=8, rigid_joint="Spine2"))
    out.append(t.compile("Mason's Quilted Short Coat, Kneeling Apron & Plumb Badge"))
    lg, ft = _legs_feet(pref, pt["trousers_oat"], pt["boot"], pt["boot"], bag=0.016)
    out.append(_piece(f"{pref}_legs", "Mason's Cotton Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Mason's Work Boots", "feet", ft, legged=True))
    return out


def fit_craft_weaver_dyer(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Rolled sleeves, an indigo (the man) or madder (the woman) stained apron, a head wrap."""
    core = G["core"]
    pref, out = f"xgf_{s}_weaver", []
    wrap = pt["head_wrap_indigo"] if s == "m" else pt["head_wrap_madder"]
    hd = _head_cap(f"{pref}_head", wrap, wrap, crown_lift=0.010)
    out.append(_piece(f"{pref}_head", "Weaver's Cotton Head Wrap", "head", hd, covers_hair=True))
    t = Torso(f"{pref}_torso", pt["short_tunic"], pt["short_tunic"], core.CROTCH - 0.08, flare=0.05, slv_end="elbow")
    for sd in (G["L"], G["R"]):
        roll = G["sleeve"](f"{pref}_torso_roll_{sd[0]}", sd, pt["short_tunic"], f0=0.36, f1=0.44, ease=0.020, flare=0.004,
                           rows=4, n=24)
        t.add(roll)
    t.girdle(pt["belt_dark"])
    t.panel("apron", core.CHEST - 0.05, core.KNEE - 0.02, 0.16, pt["indigo_apron"] if s == "m" else pt["madder_apron"])
    out.append(t.compile("Weaver & Dyer's Tunic, Rolled Sleeves & Stained Apron"))
    lg, ft = _legs_feet(pref, pt["trousers_indigo"], pt["boot"], pt["boot"], bag=0.018, boot_top=0.30)
    out.append(_piece(f"{pref}_legs", "Weaver's Cotton Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Weaver's Soft Boots", "feet", ft, legged=True))
    return out


def fit_craft_silk_grower(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """A wide-brimmed straw hat, a light wrap coat, a mulberry-leaf basket on a strap."""
    np = _np()
    core = G["core"]
    pref, out = f"xgf_{s}_silkgrower", []
    hd = _head_cap(f"{pref}_head", pt["straw"], None)
    br = G["brim"](f"{pref}_head_brim", 0.62, 0.150, pt["straw"], ease=0.022, rows=5, n=40, droop=0.022, lift=0.004)
    br.rigid_joint = "Head"
    out.append(_piece(f"{pref}_head", "Silk Grower's Wide Straw Hat", "head", hd + [br], covers_hair=True))
    t = Torso(f"{pref}_torso", pt["wrap_coat"], pt["wrap_coat"], core.CROTCH - 0.12, flare=0.07)
    t.collar(pt["saffron_sash"])
    t.sash(pt["rope"], width=0.034, left_shoulder=False, tag="strap")
    t.girdle(pt["saffron_sash"])
    torso_ent = t.compile("Silk Grower's Ramie Wrap Coat & Basket Strap")
    out.append(torso_ent)
    lg = list(G["lib"].tucked_trousers_and_boots(f"{pref}_legs", f"{pref}_unused", pt["trousers_oat"], pt["boot"], pt["boot"],
                                                  bag=0.020)[0])
    out.append(_piece(f"{pref}_legs", "Silk Grower's Cotton Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Silk Grower's Sandals", "feet", G["sandal"](f"{pref}_feet", pt["sandal_sole"], pt["sandal_sole"]),
                      legged=True))

    def basket(oc: Any) -> List[Any]:
        c = oc + np.array([0.0, 0.050, -0.06])
        return [G["sculpted_coffer_part"](f"{pref}_basket", c, 0.22, 0.24, 0.090, pt["basket"], arch_lid=0.0),
                G["blob"](f"{pref}_leaves", c + np.array([0.0, 0.0, 0.135]), (0.090, 0.040, 0.040), pt["leaf"], n=12, rows=5,
                          out=np.array([0.0, 1.0, 0.0]), rigid_joint="Spine2")]
    out.append(_piece(f"{pref}_back", "Silk Grower's Mulberry-Leaf Basket", "back", _back_pack(pref, torso_ent, pt["rope"], basket)))
    return out


def fit_craft_wheelwright_qiblai(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """A copper-smith's leather apron, gilt-dusted cuffs, the Prismarchy spoke colours on the sash."""
    core = G["core"]
    pref, out = f"xgf_{s}_wheelwright", []
    hd = _head_cap(f"{pref}_head", pt["turban_maroon"], pt["spoke_sash"], crown_lift=0.014)
    out.append(_piece(f"{pref}_head", "Wheel-Maker's Maroon Cap & Spoke Band", "head", hd, covers_hair=True))
    t = Torso(f"{pref}_torso", pt["maroon_robe"], pt["maroon_robe"], core.KNEE + 0.02, flare=0.08)
    t.collar(pt["gold"]).sash(pt["spoke_sash"], width=0.060)
    t.girdle(pt["spoke_sash"])
    t.panel("apron", core.CHEST - 0.02, core.KNEE - 0.04, 0.15, pt["leather_apron"])
    out.append(t.compile("Prayer-Wheel Maker's Robe, Spoke Sash & Copper-Smith's Apron"))
    out.append(_piece(f"{pref}_gloves", "Wheel-Maker's Gilt-Dusted Cuffs", "gloves",
                      _sleeve_guards(f"{pref}_gloves", pt["gold"], f0=0.80, f1=0.96)))
    lg, ft = _legs_feet(pref, pt["trousers_maroon"], pt["boot"], pt["boot"], pt["gold"])
    out.append(_piece(f"{pref}_legs", "Wheel-Maker's Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Wheel-Maker's Boots", "feet", ft, legged=True))
    return out


def fit_craft_lacquerer(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """A long cotton smock against lacquer burns, a cloth mask, sleeve covers."""
    core = G["core"]
    pref, out = f"xgf_{s}_lacquerer", []
    hd = _head_cap(f"{pref}_head", pt["muslin"], None, crown_lift=0.010)
    hd.append(G["_outside_in_litham_veil"](f"{pref}_mask", pt["muslin"]))
    out.append(_piece(f"{pref}_head", "Lacquerer's Cloth Cap & Mask", "head", hd, covers_hair=True, covers_face=True))
    t = Torso(f"{pref}_torso", pt["smock"], pt["smock"], core.KNEE - 0.06, flare=0.10)
    t.collar(pt["lacquer"]).girdle(pt["belt_dark"])
    out.append(t.compile("Lacquerer's Long Cotton Smock"))
    out.append(_piece(f"{pref}_gloves", "Lacquerer's Sleeve Covers", "gloves",
                      _sleeve_guards(f"{pref}_gloves", pt["muslin"], f0=0.40, f1=0.97)))
    lg, ft = _legs_feet(pref, pt["trousers_slate"], pt["boot"], pt["boot"], boot_top=0.30)
    out.append(_piece(f"{pref}_legs", "Lacquerer's Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Lacquerer's Soft Boots", "feet", ft, legged=True))
    return out


def fit_craft_cacao_tea_hand(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """A short cotton tunic, a palm-leaf hat; the man a cacao sack harness, the woman a tea-picking basket."""
    np = _np()
    core = G["core"]
    pref, out = f"xgf_{s}_cacaotea", []
    hd = _head_cap(f"{pref}_head", pt["palm"], None)
    br = G["brim"](f"{pref}_head_brim", 0.62, 0.120, pt["palm"], ease=0.022, rows=5, n=40, droop=0.030)
    br.rigid_joint = "Head"
    out.append(_piece(f"{pref}_head", "Palm-Leaf Hat", "head", hd + [br], covers_hair=True))
    t = Torso(f"{pref}_torso", pt["short_tunic"], pt["short_tunic"], core.CROTCH - 0.10, flare=0.05, slv_end="elbow")
    t.sash(pt["rope"], width=0.034, tag="strap_a")
    if s == "m":
        t.sash(pt["rope"], width=0.034, left_shoulder=False, tag="strap_b")
    t.girdle(pt["saffron_sash"])
    torso_ent = t.compile("Cacao & Tea Hand's Short Tunic & Harness")
    out.append(torso_ent)
    lg = list(G["lib"].tucked_trousers_and_boots(f"{pref}_legs", f"{pref}_unused", pt["trousers_oat"], pt["boot"], pt["boot"],
                                                  bag=0.018)[0])
    out.append(_piece(f"{pref}_legs", "Cacao & Tea Hand's Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Cacao & Tea Hand's Sandals", "feet",
                      G["sandal"](f"{pref}_feet", pt["sandal_sole"], pt["sandal_sole"]), legged=True))

    def load(oc: Any) -> List[Any]:
        if s == "m":
            return [G["sculpted_coffer_part"](f"{pref}_sack", oc + np.array([0.0, 0.055, -0.03]), 0.25, 0.30, 0.11,
                                              pt["burlap"], arch_lid=0.020)]
        return [G["sculpted_coffer_part"](f"{pref}_basket", oc + np.array([0.0, 0.050, -0.05]), 0.22, 0.26, 0.10,
                                          pt["basket"], arch_lid=0.0)]
    lab = "Cacao Presser's Sack Harness" if s == "m" else "Tea Picker's Back Basket"
    out.append(_piece(f"{pref}_back", lab, "back", _back_pack(pref, torso_ent, pt["rope"], load)))
    return out


def fit_salvager_xanadui(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """A heavy leather coat, an iron-studded cutting apron, goggles, a licence tag on a chain."""
    np = _np()
    core = G["core"]
    pref, out = f"xgf_{s}_salvager", []
    hd = _head_cap(f"{pref}_head", pt["belt_dark"], None)
    hd += G["brow_goggles_on_head"](f"{pref}_gog", pt["belt_dark"], pt["iron"], pt["smoked_glass"], f_h=0.78)
    out.append(_piece(f"{pref}_head", "Hull Cutter's Leather Cap & Goggles", "head", hd, covers_hair=True))
    t = Torso(f"{pref}_torso", pt["heavy_leather_coat"], pt["heavy_leather_coat"], core.KNEE + 0.04, flare=0.09, ease=0.024)
    t.collar(pt["belt_dark"]).girdle(pt["belt_dark"])
    t.panel("cutting_apron", core.CHEST - 0.02, core.KNEE - 0.06, 0.15, pt["studded_apron"], clearance=0.014)

    def tag(bot: Any) -> List[Any]:
        return [_slab(f"{pref}_licence_tag", bot - np.array([0, 0, 0.028]), [1, 0, 0], [0, 0, 1], [0, -1, 0], 0.020, 0.028,
                      0.003, pt["brass"])]
    t.add(*_hip_hang(f"{pref}_tag", "L", core.WAIST, 0.07, pt["iron"], tag, dx=0.19, dy=-0.06))
    out.append(t.compile("Salvager's Heavy Leather Coat & Studded Cutting Apron"))
    out.append(_piece(f"{pref}_gloves", "Salvager's Heavy Gauntlets", "gloves", _gauntlets(pref, pt["belt_dark"], pt["leather_apron"])))
    lg, ft = _legs_feet(pref, pt["trousers_slate"], pt["boot"], pt["boot"], pt["iron"], boot_top=0.48)
    out.append(_piece(f"{pref}_legs", "Salvager's Twill Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Salvager's Iron-Toed Boots", "feet", ft, legged=True))
    return out


def fit_merchant_guild(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """A fur-trimmed long coat, a stiff kavuk, a key and seal chain at the belt."""
    np = _np()
    core = G["core"]
    pref, out = f"xgf_{s}_merchant", []
    out.append(_piece(f"{pref}_head", "Merchant's Stiff Kavuk", "head",
                      _kavuk(f"{pref}_head", pt["kavuk_white"], pt["turban_maroon"], height=1.50), covers_hair=True))
    t = Torso(f"{pref}_torso", pt["long_coat"], pt["long_coat"], core.ANKLE + 0.14, flare=0.12)
    t.yoke(pt["fur"], width=0.118, drop=0.094, tag="fur_collar").girdle(pt["belt"])

    def keys(bot: Any) -> List[Any]:
        ring = [bot + np.array([0.016 * math.cos(a), 0.0, -0.016 + 0.016 * math.sin(a)]) for a in np.linspace(0, 2 * math.pi, 13)]
        return [_cord(f"{pref}_keyring", ring, 0.0022, pt["iron"]),
                _cyl(f"{pref}_key1", bot + np.array([0.006, -0.002, -0.030]), bot + np.array([0.010, -0.002, -0.080]), 0.0035, 0.0030, pt["iron"], n=6),
                _cyl(f"{pref}_key2", bot + np.array([-0.008, 0.002, -0.030]), bot + np.array([-0.014, 0.002, -0.072]), 0.0035, 0.0030, pt["iron"], n=6)]

    def seal(bot: Any) -> List[Any]:
        return [_cyl(f"{pref}_seal", bot, bot - np.array([0, 0, 0.040]), 0.012, 0.016, pt["gold"], n=10)]
    t.add(*_hip_hang(f"{pref}_keys", "L", core.WAIST, 0.08, pt["gold"], keys, dx=0.20, dy=-0.07))
    t.add(*_hip_hang(f"{pref}_seal", "R", core.WAIST, 0.06, pt["gold"], seal, dx=0.20, dy=-0.07))
    out.append(t.compile("Merchant's Fur-Trimmed Long Coat, Keys & Seal Chain"))
    lg, ft = _legs_feet(pref, pt["trousers_maroon"], pt["boot_red"], pt["boot_red"], pt["gold"], boot_top=0.44)
    out.append(_piece(f"{pref}_legs", "Merchant's Wool Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Merchant's Red Riding Boots", "feet", ft, legged=True))
    return out


def fit_money_changer(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """A sleeveless robe over a plain shirt, a coin pouch belt, an ear-pen and an ink case."""
    np = _np()
    core = G["core"]
    pref, out = f"xgf_{s}_changer", []
    hd = G["draped_turban"](f"{pref}_turban", pt["turban_maroon"], pt["turban_saffron"], pt["gold"], pt["turq"],
                            width_scale=1.00, height_scale=0.98)
    hd.append(_ear_pen(pref, pt["wood"]))
    out.append(_piece(f"{pref}_head", "Money Changer's Turban & Ear-Pen", "head", hd, covers_hair=True))
    t = Torso(f"{pref}_torso", pt["plain_shirt"], pt["plain_shirt"], core.CROTCH - 0.10, flare=0.05)
    t.collar(pt["plain_shirt"]).yoke(pt["saffron_robe"], width=0.112, drop=0.090)
    t.open_robe(pt["saffron_robe"], core.ANKLE + 0.20, gap=0.50, flare=0.11)
    t.girdle(pt["belt"])
    t.belt_items([("purse_L", 0.70, (0.052, 0.030, 0.058), pt["maroon_field"]),
                  ("purse_R", -0.70, (0.052, 0.030, 0.058), pt["maroon_field"]),
                  ("purse_C", 0.25, (0.042, 0.026, 0.046), pt["saffron_field"])])
    c = G["spine_at"](core.WAIST)
    t.add(_cyl(f"{pref}_inkcase", [float(c[0]) - 0.19, float(c[1]) - 0.04, core.WAIST - 0.01],
               [float(c[0]) - 0.20, float(c[1]) - 0.03, core.WAIST - 0.15], 0.012, 0.012, pt["brass"], n=10))
    out.append(t.compile("Money Changer's Sleeveless Robe & Coin-Pouch Belt"))
    lg, ft = _legs_feet(pref, pt["trousers_indigo"], pt["boot_red"], pt["boot_red"], boot_top=0.20, bag=0.020)
    out.append(_piece(f"{pref}_legs", "Money Changer's Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Money Changer's Red Slippers", "feet", ft, legged=True))
    return out


def fit_warehouseman(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """A padded shoulder cape, a rope sling and a tally board on a cord."""
    np = _np()
    core = G["core"]
    pref, out = f"xgf_{s}_warehouse", []
    hd = _head_cap(f"{pref}_head", pt["head_wrap_indigo"], pt["saffron_sash"], crown_lift=0.010)
    out.append(_piece(f"{pref}_head", "Warehouseman's Head Wrap", "head", hd, covers_hair=True))
    t = Torso(f"{pref}_torso", pt["short_tunic"], pt["short_tunic"], core.CROTCH - 0.08, flare=0.05)
    t.yoke(pt["padded_cape"], width=0.125, drop=0.102, tag="cape")
    t.sash(pt["rope"], width=0.040, tag="sling")
    t.girdle(pt["belt_dark"])

    def tally(bot: Any) -> List[Any]:
        return [_slab(f"{pref}_tally", bot - np.array([0, 0, 0.055]), [0, 0, 1], [1, 0, 0], [0, -1, 0], 0.060, 0.034, 0.006,
                      pt["wood"])]
    t.add(*_hip_hang(f"{pref}_tally", "R", core.WAIST, 0.05, pt["rope"], tally, dx=0.20, dy=-0.05))
    out.append(t.compile("Warehouseman's Padded Cape, Rope Sling & Tally Board"))
    lg, ft = _legs_feet(pref, pt["trousers_oat"], pt["boot"], pt["boot"], bag=0.018)
    out.append(_piece(f"{pref}_legs", "Warehouseman's Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Warehouseman's Boots", "feet", ft, legged=True))
    return out


def fit_sultan_factor(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """A maroon official robe, a brass badge of the Fifth (the wheel), a short sword."""
    np = _np()
    core = G["core"]
    pref, out = f"xgf_{s}_factor", []
    out.append(_piece(f"{pref}_head", "Factor's Maroon Kavuk", "head",
                      _kavuk(f"{pref}_head", pt["maroon_field"], pt["turban_saffron"], height=1.40), covers_hair=True))
    t = Torso(f"{pref}_torso", pt["maroon_official"], pt["maroon_official"], core.ANKLE + 0.12, flare=0.12)
    t.collar(pt["gold"]).girdle(pt["saffron_sash"]).badge_wheel(pt["brass"], pt["saffron_field"], r=0.032)
    c = G["spine_at"](core.WAIST)
    top = np.array([float(c[0]) + 0.20, float(c[1]) + 0.00, core.WAIST - 0.04])
    tip = top + np.array([0.025, 0.16, -0.30])
    t.add(_cyl(f"{pref}_scabbard", top, tip, 0.018, 0.012, pt["lacquer"], n=10),
          _cyl(f"{pref}_hilt", top + np.array([-0.004, -0.030, 0.055]), top, 0.010, 0.012, pt["brass"], n=8),
          _cyl(f"{pref}_chape", tip + np.array([-0.002, -0.010, 0.018]), tip, 0.013, 0.008, pt["brass"], n=8))
    out.append(t.compile("Factor's Maroon Official Robe, Badge of the Fifth & Short Sword"))
    lg, ft = _legs_feet(pref, pt["trousers_maroon"], pt["boot_saffron"], pt["boot_saffron"], boot_top=0.22)
    out.append(_piece(f"{pref}_legs", "Factor's Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Factor's Saffron Slippers", "feet", ft, legged=True))
    return out


def fit_toll_officer(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """A saffron tabard over a mail shirt (front and back panels), the wheel on the breast."""
    core = G["core"]
    pref, out = f"xgf_{s}_toll", []
    hd = _head_cap(f"{pref}_head", pt["steel"], pt["turban_maroon"], crown_lift=0.016)
    out.append(_piece(f"{pref}_head", "Toll Officer's Steel Cap & Maroon Band", "head", hd, covers_hair=True))
    t = Torso(f"{pref}_torso", pt["mail"], pt["plain_shirt"], core.CROTCH - 0.06, flare=0.06, ease=0.022)
    t.collar(pt["maroon_field"])
    t.panel("tabard_f", core.TOP - 0.04, core.KNEE + 0.02, 0.15, pt["saffron_tabard"], clearance=0.010)
    t.panel("tabard_b", core.TOP - 0.04, core.KNEE + 0.02, 0.15, pt["saffron_tabard"], back=True, clearance=0.010)
    t.girdle(pt["belt"]).badge_wheel(pt["gold"], pt["maroon_field"], r=0.030)
    out.append(t.compile("Toll Officer's Saffron Tabard over Mail"))
    lg, ft = _legs_feet(pref, pt["trousers_maroon"], pt["boot"], pt["boot"], pt["steel"], boot_top=0.48)
    out.append(_piece(f"{pref}_legs", "Toll Officer's Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Toll Officer's Riding Boots", "feet", ft, legged=True))
    return out


def fit_assayer_strongwall(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """An asbestos-felt apron, tongs on the belt, a soot-darkened hood."""
    np = _np()
    core = G["core"]
    pref, out = f"xgf_{s}_assayer", []
    out.append(_piece(f"{pref}_head", "Assayer's Soot-Darkened Hood", "head",
                      [G["hood"](f"{pref}_head_hood", pt["soot_hood"], ease=0.034, open_front=0.95)], covers_hair=True))
    t = Torso(f"{pref}_torso", pt["scorched_robe"], pt["scorched_robe"], core.KNEE + 0.06, flare=0.08)
    t.girdle(pt["belt_dark"])
    t.panel("apron", core.CHEST - 0.02, core.KNEE - 0.06, 0.16, pt["asbestos_apron"], clearance=0.014)
    c = G["spine_at"](core.WAIST)
    for k, dx in enumerate((-0.008, 0.008)):
        top = np.array([float(c[0]) - 0.205 + dx, float(c[1]) - 0.03, core.WAIST - 0.02])
        t.add(_cyl(f"{pref}_tong{k}", top, top + np.array([-0.012 + 2 * dx, 0.010, -0.26]), 0.0055, 0.0045, pt["iron"], n=8))
    out.append(t.compile("Assayer's Canvas Robe, Asbestos Apron & Belt Tongs"))
    out.append(_piece(f"{pref}_gloves", "Assayer's Felt Furnace Gauntlets", "gloves", _gauntlets(pref, pt["asbestos_apron"], pt["belt_dark"])))
    lg, ft = _legs_feet(pref, pt["trousers_slate"], pt["boot"], pt["boot"], boot_top=0.46)
    out.append(_piece(f"{pref}_legs", "Assayer's Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Assayer's Furnace Boots", "feet", ft, legged=True))
    return out


def _tear_badge(name: str, hosts: Any, z: float, x: float = 0.0) -> List[Any]:
    """The Golden Tears' badge: a gold drop on a maroon roundel (no lettering)."""
    np = _np()
    pt = G["_pt"]
    anch, nrm = _chest_anchor(hosts, z, x=x)
    o, side = _perp(nrm)
    parts = [G["rosette"](f"{name}_disc", anch + o * 0.002, o, side, 0.026, pt["maroon_field"], n=14, thick=0.005, rigid_joint="Spine2"),
             G["blob"](f"{name}_drop", anch + o * 0.008 - np.array([0, 0, 0.004]), (0.014, 0.008, 0.020), pt["gold"], n=10, rows=5,
                       out=o, rigid_joint="Spine2", role="trinket"),
             _cyl(f"{name}_tip", anch + o * 0.008 + np.array([0, 0, 0.006]), anch + o * 0.008 + np.array([0, 0, 0.020]),
                  0.008, 0.0015, pt["gold"], n=8, rigid_joint="Spine2")]
    for p in parts:
        p.no_conform = True
    return parts


def fit_tears_clerk(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """The counting-room clerk: a plain dark robe with the house's gold tear badge."""
    core = G["core"]
    pref, out = f"xgf_{s}_tearsclerk", []
    hd = _head_cap(f"{pref}_head", pt["dark_robe"], pt["gold"], crown_lift=0.012)
    hd.append(_ear_pen(pref, pt["wood"]))
    out.append(_piece(f"{pref}_head", "Tears Clerk's Dark Cap & Ear-Pen", "head", hd, covers_hair=True))
    t = Torso(f"{pref}_torso", pt["dark_robe"], pt["dark_robe"], core.ANKLE + 0.14, flare=0.10)
    t.collar(pt["gold"]).girdle(pt["belt_dark"])
    t.add(*_tear_badge(f"{pref}_torso_tear", t.hosts, core.CHEST + 0.015, x=0.07))
    out.append(t.compile("Tears Clerk's Plain Dark Robe & Gold Tear Badge"))
    out.append(_piece(f"{pref}_gloves", "Tears Clerk's Ink Sleeve Covers", "gloves",
                      _sleeve_guards(f"{pref}_gloves", pt["ink"], f0=0.62, f1=0.96)))
    lg, ft = _legs_feet(pref, pt["trousers_slate"], pt["boot"], pt["boot"], boot_top=0.20)
    out.append(_piece(f"{pref}_legs", "Tears Clerk's Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Tears Clerk's Slippers", "feet", ft, legged=True))
    return out


def fit_tears_escort(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """The caravan escort: a lamellar vest with the badge, over a maroon shirt."""
    core = G["core"]
    pref, out = f"xgf_{s}_tearsescort", []
    hd = G["draped_turban"](f"{pref}_turban", pt["turban_maroon"], pt["dark_robe"], pt["gold"], None, width_scale=1.00,
                            height_scale=0.96)
    out.append(_piece(f"{pref}_head", "Tears Escort's Riding Turban", "head", hd, covers_hair=True))
    t = Torso(f"{pref}_torso", pt["lamellar"], pt["maroon_robe"], core.CROTCH - 0.04, flare=0.06, ease=0.024)
    t.collar(pt["maroon_field"]).pauldrons(pt["lamellar"], reach=0.26).girdle(pt["belt"])
    t.add(*_tear_badge(f"{pref}_torso_tear", t.hosts, core.CHEST + 0.02, x=0.0))
    out.append(t.compile("Tears Escort's Lamellar Vest & Gold Tear Badge"))
    out.append(_piece(f"{pref}_gloves", "Tears Escort's Riding Gauntlets", "gloves", _gauntlets(pref, pt["belt_dark"], pt["belt_dark"])))
    lg, ft = _legs_feet(pref, pt["trousers_maroon"], pt["boot"], pt["boot"], pt["gold"], boot_top=0.50)
    out.append(_piece(f"{pref}_legs", "Tears Escort's Riding Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Tears Escort's Riding Boots", "feet", ft, legged=True))
    return out


def fit_deviser_licence_keeper(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """A scholar's robe with an artifact-tag sash; brass licence plaques at the belt."""
    np = _np()
    core = G["core"]
    pref, out = f"xgf_{s}_licence", []
    hd = _head_cap(f"{pref}_head", pt["scholar_robe"], pt["brass"], crown_lift=0.016)
    out.append(_piece(f"{pref}_head", "Licence Keeper's Scholar Cap", "head", hd, covers_hair=True))
    t = Torso(f"{pref}_torso", pt["scholar_robe"], pt["scholar_robe"], core.ANKLE + 0.14, flare=0.10)
    t.collar(pt["brass"])
    sash = t.sash(pt["maroon_robe"], width=0.062)
    for k, zf in enumerate((0.28, 0.50, 0.72)):
        z = core.WAIST + (core.SHOULDER - core.WAIST) * zf
        anch, nrm = G["lib"].anchor_on_part(sash, np.array([0.14 - 0.26 * zf, -0.20, z]), sink=-0.005)
        t.add(_slab(f"{pref}_tag{k}", anch + nrm * 0.004, [1, 0, 0.3], [0, 0, 1], nrm, 0.012, 0.016, 0.002,
                    pt["moonglass"] if k == 1 else pt["copper"], rigid_joint="Spine2"))
    t.girdle(pt["belt"])
    c = G["spine_at"](core.WAIST)
    for k, ang in enumerate((0.55, 0.85, -0.65)):
        base = np.array([float(c[0]) + math.sin(ang) * 0.19, float(c[1]) - math.cos(ang) * 0.16, core.WAIST - 0.06])
        o = np.array([math.sin(ang), -math.cos(ang), 0.0])
        t.add(_slab(f"{pref}_plaque{k}", base + o * 0.012, [math.cos(ang), math.sin(ang), 0], [0, 0, 1], o, 0.022, 0.030, 0.003,
                    pt["brass"]))
    out.append(t.compile("Licence Keeper's Scholar Robe, Artifact-Tag Sash & Brass Plaques"))
    lg, ft = _legs_feet(pref, pt["trousers_slate"], pt["boot"], pt["boot"], pt["brass"])
    out.append(_piece(f"{pref}_legs", "Licence Keeper's Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Licence Keeper's Boots", "feet", ft, legged=True))
    return out


def fit_twohorns_factor(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """A felted traveling coat, the two-horn clasp, a tally-stick case."""
    np = _np()
    core = G["core"]
    pref, out = f"xgf_{s}_twohorns", []
    hd = _head_cap(f"{pref}_head", pt["travel_felt"], pt["fleece"], crown_lift=0.018)
    out.append(_piece(f"{pref}_head", "Two Horns Factor's Fleece-Banded Felt Cap", "head", hd, covers_hair=True))
    t = Torso(f"{pref}_torso", pt["travel_felt"], pt["travel_felt"], core.KNEE - 0.02, flare=0.10, ease=0.022)
    t.yoke(pt["fleece"], width=0.104, drop=0.080, tag="fleece").girdle(pt["belt"])
    anch, nrm = _chest_anchor(t.hosts, core.CHEST + 0.03)
    o, side = _perp(nrm)
    upv = np.cross(o, side)
    clasp = [G["rosette"](f"{pref}_clasp", anch + o * 0.003, o, side, 0.020, pt["brass"], n=12, thick=0.006, rigid_joint="Spine2")]
    for sx in (-1.0, 1.0):
        b0 = anch + o * 0.008 + side * (sx * 0.008)
        clasp.append(G["lib"].capped_tube(f"{pref}_horn_{int(sx)}", [b0, b0 + side * (sx * 0.026) + upv * 0.012,
                                                                    b0 + side * (sx * 0.034) + upv * 0.034],
                                          0.006, 0.002, pt["wood"], n=8, rigid_joint="Spine2"))
    for p in clasp:
        p.no_conform = True
    t.add(*clasp)
    c = G["spine_at"](core.WAIST)
    t.add(_cyl(f"{pref}_tallycase", [float(c[0]) + 0.19, float(c[1]) - 0.05, core.WAIST - 0.01],
               [float(c[0]) + 0.21, float(c[1]) - 0.03, core.WAIST - 0.19], 0.016, 0.014, pt["leather_apron"], n=10),
          _cyl(f"{pref}_tallycap", [float(c[0]) + 0.19, float(c[1]) - 0.05, core.WAIST + 0.01],
               [float(c[0]) + 0.19, float(c[1]) - 0.05, core.WAIST - 0.012], 0.018, 0.018, pt["brass"], n=10))
    out.append(t.compile("Two Horns Factor's Felted Traveling Coat & Two-Horn Clasp"))
    lg, ft = _legs_feet(pref, pt["trousers_yak"], pt["boot"], pt["boot"], pt["fleece"], boot_top=0.48)
    out.append(_piece(f"{pref}_legs", "Two Horns Factor's Wool Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Two Horns Factor's Fleece-Cuffed Boots", "feet", ft, legged=True))
    return out


def fit_serai_keeper(s: str, pt: Dict[str, Any]) -> List[Dict[str, Any]]:
    """A host's long vest, a key ring; the groom's boots and feed apron."""
    np = _np()
    core = G["core"]
    pref, out = f"xgf_{s}_serai", []
    hd = G["draped_turban"](f"{pref}_turban", pt["turban_saffron"], pt["host_vest"], pt["gold"], pt["turq"],
                            width_scale=1.02, height_scale=1.00)
    out.append(_piece(f"{pref}_head", "Serai Keeper's Turban", "head", hd, covers_hair=True))
    t = Torso(f"{pref}_torso", pt["plain_shirt"], pt["plain_shirt"], core.CROTCH - 0.10, flare=0.05)
    t.collar(pt["host_vest"]).yoke(pt["host_vest"], width=0.106, drop=0.086)
    t.open_robe(pt["host_vest"], core.KNEE - 0.04, gap=0.46, flare=0.08)
    t.girdle(pt["belt"])
    t.panel("feed_apron", core.WAIST - 0.02, core.KNEE - 0.02, 0.13, pt["feed_apron"], clearance=0.050)

    def keys(bot: Any) -> List[Any]:
        ring = [bot + np.array([0.022 * math.cos(a), 0.0, -0.022 + 0.022 * math.sin(a)]) for a in np.linspace(0, 2 * math.pi, 15)]
        parts = [_cord(f"{pref}_keyring", ring, 0.0025, pt["iron"])]
        for k, dx in enumerate((-0.014, 0.0, 0.014)):
            parts.append(_cyl(f"{pref}_key{k}", bot + np.array([dx, -0.003, -0.040]), bot + np.array([dx * 1.4, -0.003, -0.092]),
                              0.0035, 0.0030, pt["iron"], n=6))
        return parts
    t.add(*_hip_hang(f"{pref}_keys", "L", core.WAIST, 0.06, pt["iron"], keys, dx=0.21, dy=-0.06))
    out.append(t.compile("Serai Keeper's Long Vest, Key Ring & Feed Apron"))
    lg, ft = _legs_feet(pref, pt["trousers_indigo"], pt["boot"], pt["boot"], pt["host_vest"], boot_top=0.50)
    out.append(_piece(f"{pref}_legs", "Serai Keeper's Trousers", "legs", lg, legged=True))
    out.append(_piece(f"{pref}_feet", "Serai Groom's Tall Boots", "feet", ft, legged=True))
    return out


FITS = {
    "guild_goldsmith": fit_guild_goldsmith,
    "guild_spicer": fit_guild_spicer,
    "guild_alchemist": fit_guild_alchemist,
    "guild_mason": fit_guild_mason,
    "craft_weaver_dyer": fit_craft_weaver_dyer,
    "craft_silk_grower": fit_craft_silk_grower,
    "craft_wheelwright_qiblai": fit_craft_wheelwright_qiblai,
    "craft_lacquerer": fit_craft_lacquerer,
    "craft_cacao_tea_hand": fit_craft_cacao_tea_hand,
    "salvager_xanadui": fit_salvager_xanadui,
    "merchant_guild": fit_merchant_guild,
    "money_changer": fit_money_changer,
    "warehouseman": fit_warehouseman,
    "sultan_factor": fit_sultan_factor,
    "toll_officer": fit_toll_officer,
    "assayer_strongwall": fit_assayer_strongwall,
    "tears_clerk": fit_tears_clerk,
    "tears_escort": fit_tears_escort,
    "deviser_licence_keeper": fit_deviser_licence_keeper,
    "twohorns_factor": fit_twohorns_factor,
    "serai_keeper": fit_serai_keeper,
}
assert list(FITS) == TIER_IDS


# ===========================================================================================================
# 6. MANIFEST
# ===========================================================================================================

def _native_outfit(items: Sequence[Dict[str, Any]], s: str, tier: str, hold: Dict[str, Any]) -> Dict[str, Any]:
    out: Dict[str, Any] = {}
    for it in items:
        if it["slot"] in out:
            raise ValueError(f"{tier}/{s}: two garments in slot {it['slot']}")
        out[it["slot"]] = it["id"]
    for sl in ("head", "torso", "legs", "feet"):
        assert sl in out, f"{tier}/{s}: no {sl} garment"
    out["hold"] = _hold_for(hold, s)
    return out


def _guild_patch() -> Dict[str, Any]:
    doc = json.loads(GODOT_PEOPLES.read_text(encoding="utf-8"))
    ppl = next(p for p in doc["peoples"] if p.get("id") == PEOPLE_ID)
    share = next(float(t[1]) for t in ppl["tiers"] if t[0] == "guild")
    m = copy.deepcopy(ppl["outfits"]["male"]["guild"])
    f = copy.deepcopy(ppl["outfits"]["female"]["guild"])
    m["hold"] = dict(GUILD_HOLD)
    f["hold"] = dict(GUILD_HOLD)
    return {"people_id": PEOPLE_ID, "tier_id": "guild", "share": share,
            "label": ppl["tier_labels"].get("guild", "guild"), "male": m, "female": f}


def build_all(only: Optional[Sequence[str]] = None) -> None:
    t0 = time.perf_counter()
    _import_stack()
    lib = G["lib"]
    tiers = [t for t in TIERS if not only or t[0] in only]
    by_sex: Dict[str, Dict[str, List[Dict[str, Any]]]] = {"m": {}, "f": {}}
    with lib.cultural_motif_scope(XG_HEX, XG_PATTERNS):
        pt = _paints()
        G["_pt"] = pt
        for s, body in (("m", "mpfb_male"), ("f", "mpfb_female")):
            G["set_body"](body)
            for tid, *_rest in tiers:
                t1 = time.perf_counter()
                by_sex[s][tid] = FITS[tid](s, pt)
                print(f"  [{body}] {tid}: {len(by_sex[s][tid])} garments ({time.perf_counter() - t1:.1f}s)", flush=True)
    male_items = [it for tid, *_r in tiers for it in by_sex["m"][tid]]
    female_items = [it for tid, *_r in tiers for it in by_sex["f"][tid]]
    patches = [_guild_patch()]
    for tid, lab, sh, _fb, hold in tiers:
        patches.append({"people_id": PEOPLE_ID, "tier_id": tid, "share": float(sh), "label": lab,
                        "male": _native_outfit(by_sex["m"][tid], "m", tid, hold),
                        "female": _native_outfit(by_sex["f"][tid], "f", tid, hold)})
    G["gnat"].write_culture_manifest(culture_id=CULTURE, people_entry=None, male_items=male_items,
                                     female_items=female_items, props_list=[], elapsed_sec=time.perf_counter() - t0,
                                     manifest_stem=MANIFEST_STEM, tier_patches=patches)
    print(f"[DONE] {len(male_items)} M + {len(female_items)} F garments for {len(tiers)} tiers in {time.perf_counter() - t0:.1f}s")


def main() -> None:
    if "--peoples" in sys.argv:
        check_fallback_garments()
        check_holds()
        upsert_peoples()
        return
    if "--check" in sys.argv:
        check_fallback_garments()
        check_holds(strict=True)
        return
    only = None
    if "--only" in sys.argv:
        only = sys.argv[sys.argv.index("--only") + 1].split(",")
        bad = [t for t in only if t not in TIER_IDS]
        if bad:
            raise SystemExit(f"unknown tiers: {bad}")
        print("[note] --only writes a manifest holding only these tiers: rerun without it before merging")
    build_all(only)


if __name__ == "__main__":
    main()

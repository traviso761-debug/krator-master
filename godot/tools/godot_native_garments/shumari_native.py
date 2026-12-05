"""Godot-Native 1K PBR Wardrobe & Arms Kit for the Kingdom of Shumar (`shumari`).

Cultural Synthesis (`LORE.md §6.23`, `PROPOSAL-SHUMAR.md`, `shumari_and_talovolci_garment_plan.md`):
  Bahri/Burji Mamluk Egypt & Syria + Kars/Ani Armenian Basalt *Ablaq* × Sengoku/Edo Japanese
  Castle-Town Martial Meritocracy (`+3,162 m` highland canyon bench) + `Gēdu-šu` Free-Giant Mamluks.
  STRICT CANON: Shumar != Sumer! Zero Mesopotamian ziggurats, winged bulls, lamassu, coal, or blown silica glass!

Strict Caste Sumptuary Law Across 22 Symmetric M+F Tiers (`100%` M+F Parity across all 6 slots):
  1. `-šu` Sword-Caste (Tiers 1–8 + Flagship Heroes 21–22):
     Sole bearers of solid crimson *urushi* lacquer (`#9E2A2B`, `lacquer: True`), *kozane* lames
     (`shumari/urushi-crimson-lamellar`), crimson `-šu` *Šumaru-kattu* *tiraz* bars
     (`shumari/sumaru-kattu-tiraz`), gold breath-thorn (`ḫa-ṭōnu`) clasps, *ablaq* silk *jinbaori*
     (`shumari/ablaq-mamluk-silk`), and watered nickel-crucible steel (`shumari/shamshir-watered-steel`).
     Tier 3 (`doriyan_mirror_guard`) wears soot-blackened impactite mourning lamellar with left-handed
     (`-1`) silver spirals & a narrow crimson `-šu` bar.
  2. `-ko` Ordeal-Cadets & Probationers (Tiers 9–12):
     STRICT ZERO CRIMSON! Raw sheep-wool ecru (`#E4DDD0`), basalt-charcoal (`#2A2D32`), indigo/slate
     (`#2B384B`), rawhide, iron-shod Ordeal staves & basalt pick-mattocks.
  3. `-ra` Hearth-Commons (Tiers 13–18):
     Warm apricot-ochre (`#C87D28`), madder-rust kilim (`#8A3B28`, distinct from solid `-šu` crimson!),
     indigo-slate, travertine-ecru, *ablaq* striped hems — zero watered-steel swords!
  4. `-no` Wikala Outlanders (Tiers 19–20):
     Mandatory diagonal saffron-travertine (`#DF9E26`) `-no` customs-tally sash & stamped lead *Bābu* seal!
  5. `Gēdu-šu` & `Gēdu-ko` Giant Mamluks (Tiers 7, 8, 12):
     Per-tier `scale: [1.88, 2.05]` (Tier 12: `[1.88, 2.00]`), photosynthetic olive-moss green skin
     override `["#8a9e66", "#7f9a5c", "#6a8a4c", "#55703f"]`, and `arms=4` + `mods: ["mod_arms_flesh"]`
     on Tier 8 (`gedu_shu_guard_4arm` -> automatic `.sleeves2.glb` + `.sleeves2.gshapes.bin`).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/shumari_native.py
"""
from __future__ import annotations

from contextlib import contextmanager
import math
import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

import numpy as np
from scipy.spatial import cKDTree

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import compiler as gnat
from garments import core
from garments import paint as paint_mod
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame
from garments.paint import P, B, PN, C, COTTON, WOOL
from garments.types.torso import torso_tube, stand_collar, collar_disc, band
from garments.types.armor import articulated_pauldron
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, hood, brim, crown_band, crest, horn
from garments.types.accoutrements import blob, tube, rosette
from garments.types import plate_forge


CULTURE_ID = "shumari"
BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# CANONICAL SHUMARI PALETTE (`shm_*`) — STRICT CASTE SUMPTUARY SEPARATION
# ===========================================================================================================
SHM_PALETTE_HEX: Dict[str, str] = {
    # `-šu` Sword-Caste & Crucible Metallurgy
    "shm_urushi_crimson":  "#9E2A2B",  # Solid `-šu` Sword-Caste urushi & cave-madder lacquer
    "shm_urushi_deep":     "#6E191B",  # Shadowed oxblood urushi
    "shm_kattu_gold":      "#B8861B",  # Burnished Mamluk brass / gold breath-thorn (`ḫa-ṭōnu`)
    "shm_kattu_bright":    "#D6A632",  # Highlight damascene gold
    "shm_watered_steel":   "#68707A",  # S5 nickel-iron crucible watered steel
    "shm_dark_steel":      "#3D434C",  # Tempered nasal/greave steel
    "shm_impactite_black": "#17181C",  # Tier 3 Dōriyan glassed-peak mourning impactite
    "shm_mourning_silver": "#C6CCD4",  # Tier 3 Dōriyan `-1` left-handed mourning spiral silver
    "shm_ablaq_basalt":    "#23262B",  # Dressed Kars/Ani dark canyon basalt
    "shm_ablaq_ivory":     "#EAE3D2",  # Dressed pale highland travertine / shrine silk
    # `-ko` Ordeal-Cadets & Probationers (STRICT ZERO CRIMSON!)
    "shm_ko_ecru":         "#E4DDD0",  # Raw undyed sheep-wool ecru (`Urudīru` winter climb)
    "shm_ko_oat":          "#C9C0B0",  # Weathered highland reed/felt
    "shm_ko_basalt":       "#2A2D32",  # Basalt-charcoal probationer felt
    "shm_ko_ash":          "#4A4E56",  # Quarry / nitre kiln ash-slate
    "shm_ko_indigo":       "#2B384B",  # Austere slate-indigo brow/jerkin dye
    "shm_pig_iron":        "#3B3E44",  # Unlacquered `-ko` ordeal iron-shod staff / tally tag
    # `-ra` Hearth-Commons (Warm highland guilds, strictly distinct from `-šu` `#9E2A2B` crimson!)
    "shm_ra_apricot":      "#C87D28",  # L0 `Ṣūnu` apricot-ochre wool
    "shm_ra_madder_rust":  "#8A3B28",  # Warm terracotta-rust Qirmiz-Wādī kilim (non-crimson!)
    "shm_ra_indigo":       "#283A52",  # Canyon-bench indigo wool
    "shm_ra_slate":        "#3B4959",  # Oiled `Šīru-Yāmu` lake-barge wool
    "shm_ra_sedge":        "#9C8858",  # Woven lake-sedge & highland straw
    "shm_ra_fleece":       "#DDD5C5",  # Shaggy `Yayla` sheep-fleece
    "shm_copper":          "#9E542E",  # Alembic / cellarman copper rivets
    "shm_stoneware_iron":  "#3A2820",  # High-fired iron-glazed stoneware (`Ṣūnu-šikaru`)
    # `-no` Wikala Outlanders
    "shm_no_saffron":      "#DF9E26",  # Mandatory `-no` Wikala customs-tally sash saffron-travertine
    "shm_no_olive":        "#535C3E",  # Greenstep foreign caravan wool
    "shm_babu_lead":       "#5D636C",  # Stamped lead `Bābu` transit bulla seal
    # Leathers & Woods
    "shm_oxhide_dark":     "#241B16",
    "shm_rawhide":         "#6B4F37",
    "shm_ashwood":         "#75593E",
}

SHM_TIERS: List[List[Any]] = [
    # `-šu` Sword-Caste (`0.150` total across 8 tiers)
    ["amir_diwan",           0.012],
    ["qubba_warden",         0.018],
    ["doriyan_mirror_guard", 0.016],
    ["blade_master_s1",      0.028],
    ["steppe_faris_s4",      0.028],
    ["siru_marine_s5",       0.020],
    ["gedu_shu_guard_2arm",  0.016],
    ["gedu_shu_guard_4arm",  0.012],
    # `-ko` Ordeal-Cadets & Probationers (`0.150` total across 4 tiers)
    ["urudiru_initiate",     0.048],
    ["nazaru_sapper",        0.044],
    ["nitre_miner_s6",       0.042],
    ["gedu_ko_probationer",  0.016],
    # `-ra` Hearth-Commons (`0.675` total across 6 tiers)
    ["amaro_burgher",        0.135],
    ["sunu_distiller",       0.105],
    ["ablaq_mason",          0.100],
    ["madder_weaver_s3",     0.105],
    ["siru_boatman_s5",      0.110],
    ["yayla_shepherd_s4",    0.120],
    # `-no` Wikala Outlanders (`0.025` total across 2 tiers)
    ["wikala_factor",        0.013],
    ["greenstep_drover",     0.012],
    # Procedural 1K-PBR Flagship Heroes (`0.000` stranger weight)
    ["hero_amir_al_shubaru", 0.000],
    ["hero_urudiru_master",  0.000],
]

SHM_TIER_LABELS: Dict[str, str] = {
    "amir_diwan":           "Amir of the Dīwān (-shu S1 Regimental Commander)",
    "qubba_warden":         "Qubba Hall-of-Blades Shrine Warden (-shu S1)",
    "doriyan_mirror_guard": "Dōriyan Mirror-Keeper (-shu S3 Sutōn Scarp Mourner)",
    "blade_master_s1":      "Amaro Crucible-Steel Blade-Master (-shu S1)",
    "steppe_faris_s4":      "Urundashi Steppe Mule-Archer Faris (-shu S4)",
    "siru_marine_s5":       "Shīru-Yāmu Nickel-Lake Boarding Guard (-shu S5)",
    "gedu_shu_guard_2arm":  "Gēdu-shu Naturalized Giant Mamluk Guard (2-Arm, S2)",
    "gedu_shu_guard_4arm":  "Gēdu-shu Heavy Four-Armed Giant Mamluk Guard (4-Arm, S1/S2)",
    "urudiru_initiate":     "Tirānu-ko Winter Ordeal Cadet (-ko S6 Urudīru Climb)",
    "nazaru_sapper":        "Nazāru-ko Escaped Vothic Scarp Probationer (-ko S3)",
    "nitre_miner_s6":       "Saltpeter & Pine-Charcoal Corvée Probationer (-ko S6/S2)",
    "gedu_ko_probationer":  "Gēdu-ko Giant Ordeal Probationer (-ko S2/S6)",
    "amaro_burgher":        "Amaro Canyon-Lip Guild Citizen (-ra S1)",
    "sunu_distiller":       "Sūnu-shikaru Apricot-Aloe Stoneware Distiller (-ra L0)",
    "ablaq_mason":          "Basalt Ablaq & Ishigaki Rampart Mason (-ra S1/S3)",
    "madder_weaver_s3":     "Qirmiz-Wādī Cave-Madder Kilim Weaver & Potter (-ra S3)",
    "siru_boatman_s5":      "Shīru-Yāmu Nickel-Ore Bargeman (-ra S5)",
    "yayla_shepherd_s4":    "Yayla Highland Flock-Drover & Salt-Boiler (-ra S4)",
    "wikala_factor":        "Wikala Caravanserai Outlander Factor (-no L3 Gate)",
    "greenstep_drover":     "Greenstep Foreign Mule-Train Drover (-no L3/S4)",
    "hero_amir_al_shubaru": "Supreme Marshal Amir al-Shubaru (Flagship -shu Hero)",
    "hero_urudiru_master":  "Master of the Urudīru Winter Ordeal (Flagship S6 Hero)",
}

GEDU_GREEN_SKIN = ["#8a9e66", "#7f9a5c", "#6a8a4c", "#55703f"]


# ===========================================================================================================
# PROCEDURAL SHUMARI EPIGRAPHIC & TEXTILE MOTIFS (`Šumaru-kattu`, `+1`/`-1` Spirals, Ablaq, Qirmiz Kilim)
# ===========================================================================================================
def _render_shm_motif(style: str, w: int, h: int, fg: np.ndarray, bg: np.ndarray, aspect: float = 1.0) -> Optional[np.ndarray]:
    H, W = max(int(h), 1), max(int(w), 1)
    v, u = np.meshgrid(
        (np.arange(H, dtype=np.float64) + 0.5) / H,
        (np.arange(W, dtype=np.float64) + 0.5) / W,
        indexing="ij",
    )
    img = np.empty((H, W, 3), dtype=np.float64)

    if style == "shm_kattu_frieze":
        # Alternating Kars/Ani basalt & travertine ablaq courses + Šumaru-kattu top spine-rail (`šiddu`) & blade-hooks
        course = (np.floor(v * 4.0).astype(int) % 2) == 0
        img[:] = np.where(course[..., None], bg[None, None, :], (0.35 * bg + 0.65 * fg)[None, None, :])
        rail = (np.abs(v - 0.22) < 0.055) | (np.abs(v - 0.72) < 0.045)
        n_gl = max(4.0, round(8.0 * max(aspect, 0.5)))
        gu = (u * n_gl) % 1.0
        wedge = (v >= 0.22) & (v <= 0.56) & (np.abs(gu - 0.34 - 0.22 * (v - 0.22)) < 0.085)
        hook = (v >= 0.44) & (v <= 0.64) & (np.hypot((gu - 0.52) * 1.4, (v - 0.54) * 2.2) < 0.16) & (
            np.hypot((gu - 0.52) * 1.4, (v - 0.54) * 2.2) > 0.07
        )
        thorn = (v >= 0.07) & (v <= 0.18) & (np.abs(gu - 0.68) < 0.06)
        img[rail | wedge | hook | thorn] = fg
        return img

    if style in ("shm_spiral_pos", "shm_spiral_neg"):
        # Ancestral Qubba `+1` right-handed spiral vs Dōriyan `-1` left-handed mourning spiral!
        chirality = 1.0 if style == "shm_spiral_pos" else -1.0
        img[:] = bg
        nx = max(2.0, round(3.0 * max(aspect, 0.5)))
        ny = max(1.0, round(2.0 / max(aspect, 0.4)))
        cx = ((u * nx) % 1.0 - 0.5) * 2.0
        cy = ((v * ny) % 1.0 - 0.5) * 2.0
        r = np.hypot(cx, cy)
        th = np.arctan2(cy, cx)
        phase = (th * chirality / (2.0 * math.pi) + r * 2.35) % 1.0
        spiral_arm = (r < 0.78) & (r > 0.10) & (phase < 0.34)
        outer_oct = (r >= 0.78) & (r <= 0.88)
        border = (v < 0.08) | (v > 0.92)
        img[spiral_arm | outer_oct | border] = fg
        return img

    if style == "shm_qirmiz_kilim":
        # Qirmiz-Wādī stepped geometric highland kilim lozenges (apricot, madder-rust, indigo, ecru — zero `-šu` bar!)
        img[:] = bg
        nx = max(3.0, round(4.5 * max(aspect, 0.5)))
        ny = max(2.0, round(3.0 / max(aspect, 0.4)))
        kx = np.abs(((u * nx) % 1.0) - 0.5) * 2.0
        ky = np.abs(((v * ny) % 1.0) - 0.5) * 2.0
        step_d = (np.floor(kx * 5.0) + np.floor(ky * 5.0)) / 5.0
        loz_outer = (step_d >= 0.75) & (step_d <= 1.05)
        loz_inner = step_d < 0.38
        comb_teeth = (np.abs(ky - 0.88) < 0.08) & (((u * nx * 6.0) % 1.0) < 0.5)
        ochre_c = np.asarray(C.get("shm_ra_apricot", fg))
        ecru_c = np.asarray(C.get("shm_ko_ecru", fg))
        img[loz_outer | comb_teeth] = fg
        img[loz_inner] = 0.65 * ochre_c + 0.35 * ecru_c
        return img

    if style == "shm_babu_tally":
        # `-no` Wikala outlander saffron customs-tally sash with diagonal Bābu gate-notches
        img[:] = bg
        diag = ((u * 10.0 + v * 3.0) % 1.0) < 0.28
        edge = (v < 0.12) | (v > 0.88)
        notch = (v > 0.30) & (v < 0.70) & (((u * 18.0) % 1.0) < 0.18)
        img[edge] = fg
        img[diag & (~edge)] = 0.55 * bg + 0.45 * fg
        img[notch] = fg
        return img

    return None


@contextmanager
def shumari_motif_scope():
    gnat.register_palette(SHM_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        if isinstance(style, str):
            custom = _render_shm_motif(style, w, h, np.asarray(fg), np.asarray(bg), aspect=aspect)
            if custom is not None:
                return custom
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


def _set_pbr(parts_or_part: Any, **pbr_kwargs: Any) -> Any:
    """Attach Godot-native 1K PBR synthesis metadata (`relief`, `lacquer`, `pattern`, `fur`, etc.) to `Part`(s)."""
    if isinstance(parts_or_part, (list, tuple)):
        for p in parts_or_part:
            _set_pbr(p, **pbr_kwargs)
        return parts_or_part
    if parts_or_part is not None:
        cur = dict(getattr(parts_or_part, "pbr", None) or {})
        cur.update(pbr_kwargs)
        parts_or_part.pbr = cur
    return parts_or_part


def _prepare_part_pbr(pt: Any) -> None:
    if pt is None:
        return
    pbr = dict(getattr(pt, "pbr", None) or {})
    pbr["disable_auto_band_metal"] = True
    p_spec = getattr(pt, "paint", None) or {}
    fab = str(p_spec.get("fabric") or "").lower()
    is_metal = fab.startswith(("metal.", "armor.")) and "urushi" not in fab
    if not is_metal and p_spec.get("bands") and "pbr_bands" not in pbr:
        try:
            _, len_m = pt.lengths()
        except Exception:
            len_m = 0.0
        if len_m > 0.02:
            mb_list = []
            for b_tup in p_spec.get("bands", []):
                if len(b_tup) >= 6 and isinstance(b_tup[0], str):
                    where, f0_b, f1_b, _, fg_c = b_tup[:5]
                    fg_arr = np.asarray(fg_c, dtype=np.float32)
                    is_gold = bool(fg_arr[0] > 0.32 and fg_arr[1] > 0.18 and fg_arr[0] > fg_arr[2] * 1.6)
                    is_silv = bool(fg_arr.min() > 0.42 and (fg_arr.max() - fg_arr.min()) < 0.12 and pbr.get("silver_trim", False))
                    if is_gold or is_silv:
                        hi = max(float(f0_b), float(f1_b))
                        lo = min(float(f0_b), float(f1_b))
                        if where == "bottom":
                            mb_list.append((max(0.0, len_m - hi), max(0.0, len_m - lo), 0.86, 0.28))
                        else:
                            mb_list.append((max(0.0, lo), min(len_m, hi), 0.86, 0.28))
            if mb_list:
                pbr["pbr_bands"] = mb_list
    pt.pbr = pbr


def _flatten_parts(seq: Any) -> List[Any]:
    out: List[Any] = []
    if isinstance(seq, (list, tuple)):
        for item in seq:
            out.extend(_flatten_parts(item))
    elif seq is not None:
        out.append(seq)
    return out


def _compile(
    gid: str,
    label: str,
    slot: str,
    parts: List[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
    arms: int = 2,
    lower_parts: Optional[List[Any]] = None,
) -> Dict[str, Any]:
    flat_parts = _flatten_parts(parts)
    for pt in flat_parts:
        _prepare_part_pbr(pt)
    flat_lower = _flatten_parts(lower_parts) if lower_parts is not None else None
    if flat_lower:
        for pt in flat_lower:
            _prepare_part_pbr(pt)
    return gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_parts,
        culture=CULTURE_ID,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
        arms=arms,
        auto_clone_lower_sleeves=(flat_lower is None),
        lower_parts=flat_lower,
    )


# ===========================================================================================================
# ZERO-FAULT GEOMETRY HELPERS (SPHERICAL KULA-KHUD/KABUTO, PLEATED HAKAMA, DORSAL PADS, ARMSCYE CONFORM)
# ===========================================================================================================
def _dense_surface_pts(host_parts: Any) -> Optional[np.ndarray]:
    chunks = []
    plist = host_parts if isinstance(host_parts, (list, tuple)) else [host_parts]
    for hp in plist:
        if isinstance(hp, (list, tuple)):
            sub = _dense_surface_pts(hp)
            if sub is not None:
                chunks.append(sub)
            continue
        if hp is None or getattr(hp, "P", None) is None or hp.P.ndim != 3:
            continue
        Pg = hp.P
        Pw = np.concatenate([Pg, Pg[:, :1]], axis=1) if getattr(hp, "closed", False) else Pg
        chunks.append(Pg.reshape(-1, 3))
        if Pw.shape[1] >= 2:
            for uc in (0.25, 0.50, 0.75):
                chunks.append(((1.0 - uc) * Pw[:, :-1] + uc * Pw[:, 1:]).reshape(-1, 3))
        if Pw.shape[0] >= 2:
            for ur in (0.25, 0.50, 0.75):
                Pr = (1.0 - ur) * Pw[:-1] + ur * Pw[1:]
                chunks.append(Pr[:, :-1].reshape(-1, 3) if getattr(hp, "closed", False) else Pr.reshape(-1, 3))
    return np.vstack(chunks) if chunks else None


def _nearest_pt(pts_flat: np.ndarray, target: Sequence[float]) -> np.ndarray:
    idx = int(np.argmin(np.linalg.norm(pts_flat - np.asarray(target, dtype=np.float64), axis=1)))
    return pts_flat[idx].copy()


def _pre_expand_trunk_for_sleeves(trunk_pt: Any, slv_parts: Sequence[Any]) -> None:
    if not slv_parts or trunk_pt is None:
        return
    SHOULDER, TOP = core.SHOULDER, core.TOP
    x_sh_piv = abs(float(J("LeftArm")[0]))

    n_ang = 72
    ang_grid = np.linspace(0.0, 2.0 * math.pi, n_ang, endpoint=False)
    R_t = trunk_pt.P.shape[0]
    zs_t = np.array([float(trunk_pt.P[r, :, 2].mean()) for r in range(R_t)])
    order_z = np.argsort(zs_t)
    zs_s = zs_t[order_z]
    r_prof = np.zeros((R_t, n_ang), dtype=np.float64)
    xmax_s = np.zeros(R_t, dtype=np.float64)
    for idx_r, r in enumerate(order_z):
        c2 = spine_at(zs_s[idx_r])[:2]
        dx = trunk_pt.P[r, :, 0] - c2[0]
        dy = trunk_pt.P[r, :, 1] - c2[1]
        rr = np.hypot(dx, dy)
        aa = np.mod(np.arctan2(dx, dy), 2.0 * math.pi)
        ord_a = np.argsort(aa)
        aa_ext = np.concatenate([aa[ord_a] - 2.0 * math.pi, aa[ord_a], aa[ord_a] + 2.0 * math.pi])
        rr_ext = np.tile(rr[ord_a], 3)
        r_prof[idx_r] = np.interp(ang_grid, aa_ext, rr_ext)
        xmax_s[idx_r] = float(np.abs(trunk_pt.P[r, :, 0]).max())

    def _eval_r(pz: float, ang: float) -> float:
        z_cl = float(np.clip(pz, zs_s[0], zs_s[-1]))
        i_hi = int(np.searchsorted(zs_s, z_cl, side="right"))
        i_lo = max(0, min(len(zs_s) - 1, i_hi - 1))
        i_hi = max(0, min(len(zs_s) - 1, i_hi))
        tz = 0.0 if i_lo == i_hi else (z_cl - zs_s[i_lo]) / max(zs_s[i_hi] - zs_s[i_lo], 1e-9)
        a_f = (float(ang) % (2.0 * math.pi)) / (2.0 * math.pi) * n_ang
        j0 = int(math.floor(a_f)) % n_ang
        j1 = (j0 + 1) % n_ang
        ta = a_f - math.floor(a_f)
        r0 = (1.0 - ta) * r_prof[i_lo, j0] + ta * r_prof[i_lo, j1]
        r1 = (1.0 - ta) * r_prof[i_hi, j0] + ta * r_prof[i_hi, j1]
        return (1.0 - tz) * r0 + tz * r1

    for sp in slv_parts:
        if sp.P.shape[0] < 1:
            continue
        for c_i in range(sp.P.shape[1]):
            px, py, pz = float(sp.P[0, c_i, 0]), float(sp.P[0, c_i, 1]), float(sp.P[0, c_i, 2])
            ax = abs(px)
            if ax < x_sh_piv + 0.008 and pz >= SHOULDER - 0.045:
                c2 = spine_at(min(pz, TOP))[:2]
                dx, dy = px - c2[0], py - c2[1]
                r_cur = math.hypot(dx, dy)
                ang = math.atan2(dx, dy) % (2.0 * math.pi)
                r_lim = _eval_r(min(pz, float(zs_s[-1])), ang) - 0.0058
                if r_cur > r_lim > 0.04 and r_cur > 1e-6:
                    sp.P[0, c_i, 1] = c2[1] + dy * (r_lim / r_cur)
                if abs(dy) < 0.064:
                    valid_zm = zs_s[xmax_s >= ax - 0.005]
                    if len(valid_zm):
                        z_roof_m = float(valid_zm.max()) - 0.0048
                        if pz > z_roof_m:
                            sp.P[0, c_i, 2] = z_roof_m

    chunks_s = []
    for sp in slv_parts:
        if sp.P.shape[0] < 2:
            continue
        P_top = sp.P[:min(5, sp.P.shape[0])]
        P_w = np.concatenate([P_top, P_top[:, :1]], axis=1)
        chunks_s.extend([P_top.reshape(-1, 3), (0.5 * (P_w[:, :-1] + P_w[:, 1:])).reshape(-1, 3)])
    if not chunks_s:
        return
    slv_root_pts = np.vstack(chunks_s)
    slv_med = slv_root_pts[(np.abs(slv_root_pts[:, 0]) <= 0.295) & (slv_root_pts[:, 2] >= SHOULDER - 0.095)]
    if len(slv_med):
        slv_tree = cKDTree(slv_med)
        for r_m_i in range(trunk_pt.P.shape[0]):
            for c_m_i in range(trunk_pt.P.shape[1]):
                mp_pt = trunk_pt.P[r_m_i, c_m_i]
                if abs(float(mp_pt[0])) >= 0.085 and float(mp_pt[2]) >= SHOULDER - 0.090:
                    d_s, idx_s = slv_tree.query(mp_pt)
                    if float(d_s) < 0.042:
                        sp_v = slv_med[int(idx_s)]
                        c2 = spine_at(min(float(mp_pt[2]), TOP))[:2]
                        dx_m, dy_m = float(mp_pt[0] - c2[0]), float(mp_pt[1] - c2[1])
                        r_m_cur = math.hypot(dx_m, dy_m)
                        r_s_cur = math.hypot(float(sp_v[0] - c2[0]), float(sp_v[1] - c2[1]))
                        if r_m_cur < r_s_cur + 0.0130 and r_m_cur > 1e-6:
                            scale_m = (r_s_cur + 0.0130) / r_m_cur
                            trunk_pt.P[r_m_i, c_m_i, 0] = c2[0] + dx_m * scale_m
                            trunk_pt.P[r_m_i, c_m_i, 1] = c2[1] + dy_m * scale_m
                        if abs(dy_m) < 0.078 and float(mp_pt[2]) < float(sp_v[2]) + 0.0090:
                            trunk_pt.P[r_m_i, c_m_i, 2] = float(sp_v[2]) + 0.0090


def _shm_sleeves(gid: str, paint: dict, ease: float = 0.016, ease_end: float = 0.0078, rows: int = 14, n: int = 28) -> List[Any]:
    out = []
    for s in (L, R):
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        path = [a, e, e + (h - e) * 0.84]
        pt = limb_tube(
            f"{gid}_sleeve_{s[0]}", None, None, ease, paint, n=n, rows=rows,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role="sleeve", side=s[0],
        )
        pt.is_arm = True
        out.append(pt)
    return out


def _proud_shawl(name: str, width: float, paint: dict, host_parts: Any, drop: float = 0.090, scallop: float = 0.0, clearance: float = 0.0098) -> Any:
    sh = collar_disc(name, min(float(width), 0.122), paint, drop=min(float(drop), 0.102), rows=9, n=52, scallop=scallop, ease=0.022)
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
    R_s, C_s = sh.P.shape[:2]
    x_acromion = abs(float(J("LeftArm")[0])) - 0.006
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.092 + (x_acromion - 0.092) * (u_r ** 0.75)
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            if abs(px) > x_cap:
                sh.P[r_i, c_i, 0] = math.copysign(x_cap, px)
                c2_cl = spine_at(min(pz, core.TOP))[:2]
                if abs(py - float(c2_cl[1])) <= 0.065 and pz >= core.SHOULDER - 0.035:
                    ro = np.array([sh.P[r_i, c_i, 0], py, core.TOP + 0.12])
                    hd = first_hit(ro, np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                    if hd is not None:
                        sh.P[r_i, c_i, 2] = (core.TOP + 0.12 - float(hd)) + 0.022

    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.040]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        for r_i in range(R_s):
            clr = clearance + 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            for c_i in range(C_s):
                px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.024)], dtype=np.float64)
                v_out = sh.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                req_L = L_out
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(sh.P[r_i, c_i], k=min(48, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.11]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                        if ok.any():
                            req_L = max(req_L, float((nb_v[ok] @ u_out).max()) + clr)
                if req_L > L_out and L_out > 1e-6:
                    sh.P[r_i, c_i] = c_ref + (v_out / L_out) * req_L
                px2, py2, pz2 = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
                if pz2 < core.TOP - 0.018:
                    dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = np.abs(surf[:, 2] - pz2) <= 0.022
                        if z_m.any():
                            tv = surf[z_m]
                            tv_d = tv[:, :2] - c2[None, :]
                            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.32)
                            if sec.any():
                                r_req = float(tv_r[sec].max()) + clr
                                if rc < r_req:
                                    sh.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                    sh.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
        sh.no_conform = True
    sh.role = "band"
    return sh


def _proud_crossed_sash(name: str, paint: dict, host_parts: Any, width: float = 0.058, clearance: float = 0.0098) -> Any:
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.015, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.040]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        for r_i in range(R_s):
            clr = clearance + 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            for c_i in range(C_s):
                px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
                x_lim = (1.0 - u_sh) * 0.144 + u_sh * 0.104
                if abs(px) > x_lim:
                    px = math.copysign(x_lim, px)
                    s.P[r_i, c_i, 0] = px
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.020)], dtype=np.float64)
                v_out = s.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(s.P[r_i, c_i], k=min(48, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.085]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.42)
                        if ok.any():
                            proj = float((nb_v[ok] @ u_out).max())
                            s.P[r_i, c_i] = c_ref + u_out * (proj + clr)
                px2, py2, pz2 = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                if pz2 < core.TOP - 0.025:
                    dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = np.abs(surf[:, 2] - pz2) <= 0.020
                        if z_m.any():
                            tv = surf[z_m]
                            tv_d = tv[:, :2] - c2[None, :]
                            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.30)
                            if sec.any():
                                r_req = float(tv_r[sec].max()) + clr
                                if rc < r_req:
                                    s.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                    s.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
        s.no_conform = True
    s.role = "band"
    return s


def _proud_belt(name: str, z_bot: float, z_top: float, paint: dict, host_parts: Any, clearance: float = 0.0094) -> Any:
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    b_pt = torso_tube(name, z0, z1, 0.035, paint, n=52, rows=7, hull_from=z0, role="band")
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 16:
        R_b, C_b = b_pt.P.shape[:2]
        for r_i in range(R_b):
            pz = float(np.median(b_pt.P[r_i, :, 2]))
            b_pt.P[r_i, :, 2] = pz
            bolster = 0.0022 * math.sin(math.pi * r_i / max(R_b - 1, 1))
            c2 = spine_at(min(pz, core.TOP))[:2]
            z_m = np.abs(surf[:, 2] - pz) <= 0.024
            tv = surf[z_m] if z_m.any() else surf
            tv_d = tv[:, :2] - c2[None, :]
            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
            for c_i in range(C_b):
                dx = float(b_pt.P[r_i, c_i, 0] - c2[0])
                dy = float(b_pt.P[r_i, c_i, 1] - c2[1])
                rc = math.hypot(dx, dy)
                if rc > 1e-6:
                    u_dir = np.array([dx / rc, dy / rc])
                    sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.32)
                    if sec.any():
                        r_req = float(tv_r[sec].max()) + clearance + bolster
                        b_pt.P[r_i, c_i, 0] = c2[0] + u_dir[0] * r_req
                        b_pt.P[r_i, c_i, 1] = c2[1] + u_dir[1] * r_req
        b_pt.no_conform = True
    b_pt.role = "band"
    return b_pt


def _centerline_boss(name: str, z_pos: float, radius: float, paint: dict, host_parts: Any, n_sides: int = 12) -> Any:
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    y_front = -0.140
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - float(c2[0])) <= 0.014) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.020) & (surf[:, 1] < -0.04)
        if not m.any():
            m = (np.abs(surf[:, 0] - float(c2[0])) <= 0.026) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.026) & (surf[:, 1] < -0.04)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 8))
    p_ctr = np.array([float(c2[0]), y_front - 0.0040, float(z_pos)], dtype=np.float64)
    pt = rosette(name, p_ctr, np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), float(radius), paint, n=n_sides, thick=0.011)
    pt.role = "band"
    pt.no_conform = True
    return pt


def _sode_shoulder_shields(gid: str, sode_paint: dict, trim_paint: dict, lames: int = 4) -> List[Any]:
    """Japanese/Mamluk laced *sode* shoulder shields clamped cleanly lateral to acromion (`|x| >= x_lim`, `is_arm=False`)."""
    out = []
    for s_side in (L, R):
        p_list = articulated_pauldron(gid, s_side, sode_paint, trim_paint=trim_paint, lames=lames, haute_piece=False, ease=0.025)
        a_p, e_p = J(s_side + "Arm"), J(s_side + "ForeArm")
        ax_u = (e_p - a_p) / max(float(np.linalg.norm(e_p - a_p)), 1e-6)
        x_lim = abs(float(a_p[0])) - 0.011
        for k_i, pt in enumerate(p_list):
            P_n = pt.P.copy()
            for r_i in range(P_n.shape[0]):
                for c_i in range(P_n.shape[1]):
                    v = P_n[r_i, c_i] - a_p
                    rad_v = v - ax_u * float(np.dot(v, ax_u))
                    rn = float(np.linalg.norm(rad_v))
                    if rn > 1e-6:
                        P_n[r_i, c_i] += (rad_v / rn) * 0.011
                    if abs(float(P_n[r_i, c_i, 0])) < x_lim:
                        P_n[r_i, c_i, 0] = math.copysign(x_lim, float(a_p[0]))
            pt.P = P_n
            pt.name = f"{gid}_sode_{s_side[0]}_{k_i}"
            pt.is_arm = False
            out.append(pt)
    return out


def _shm_cuff_bracers(gid: str, paint: dict, f0: float = 0.48, f1: float = 0.95, pbr: Optional[dict] = None) -> List[Any]:
    out = []
    for side in (L, R):
        c28 = sleeve(f"{gid}_cuff_{side[0]}", side, paint, f0=f0, f1=f1, ease=0.0086, flare=0.003, rows=9, n=28)
        c28.role = "cuff"
        c28.side = side[0]
        R_c = c28.P.shape[0]
        for r_i in range(R_c):
            ctr = c28.P[r_i].mean(axis=0)
            d = c28.P[r_i] - ctr
            nrm = np.linalg.norm(d, axis=1, keepdims=True)
            add_r = 0.0036 if r_i == R_c - 1 else (0.0082 if r_i == 0 else 0.0074)
            c28.P[r_i] = ctr + d * ((nrm + add_r) / np.maximum(nrm, 1e-6))
        if pbr:
            _set_pbr(c28, **pbr)
        out.append(c28)
    return out


def _shm_armored_gauntlets(gid: str, cuff_paint: dict, hand_paint: dict, knuckle_paint: Optional[dict] = None, pbr: Optional[dict] = None) -> List[Any]:
    raw = list(full_gloves(gid, cuff_paint, hand_paint, finger_paint=hand_paint, f0=0.46, ease=0.0152, knuckle_paint=knuckle_paint))
    pts = []
    for pt in raw:
        nm = getattr(pt, "name", "")
        if "_cuff_" in nm:
            side = L if nm.endswith("_L") else R
            c28 = sleeve(nm, side, cuff_paint, f0=0.46, f1=1.00, ease=0.0152, flare=0.004, rows=9, n=28)
            c28.role = "cuff"
            c28.side = side[0]
            R_c = c28.P.shape[0]
            for r_i in range(R_c):
                ctr = c28.P[r_i].mean(axis=0)
                d = c28.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                if r_i == R_c - 1:
                    c28.P[r_i] = ctr + d * 0.58
                elif r_i == R_c - 2:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0038) / np.maximum(nrm, 1e-6))
                elif r_i == 0:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0080) / np.maximum(nrm, 1e-6))
                else:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0073) / np.maximum(nrm, 1e-6))
            if pbr:
                _set_pbr(c28, **pbr)
            pts.append(c28)
        elif "_palm_" in nm:
            for r_i in (0, 1, 2):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + 0.0040) / np.maximum(nrm, 1e-6))
            if pbr:
                _set_pbr(pt, **pbr)
            pts.append(pt)
        else:
            if pbr:
                _set_pbr(pt, **pbr)
            pts.append(pt)
    return pts


def _shm_hakama_or_shalwar(gid: str, paint: dict, pleated: bool = True, bag: float = 0.018, pbr: Optional[dict] = None) -> List[Any]:
    """Architectural pleated *hakama*-*shalwar* (`bag=0.018`, `ease_end=0.0078` ankle tuck for clean boot/greave clearance)."""
    ease_top = 0.018 if pleated else 0.013
    pts = list(trousers(gid, paint, ease=ease_top, ease_end=0.0078, cuff=core.ANKLE + 0.026, bag=bag if pleated else 0.006))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.022)
    if pleated:
        _set_pbr(pts, relief="pleated_hakama", **(pbr or {}))
    elif pbr:
        _set_pbr(pts, **pbr)
    return pts


def _shm_boots(gid: str, sole_paint: dict, shaft_paint: dict, cuff_paint: Optional[dict] = None, top: float = 0.34, pbr: Optional[dict] = None) -> List[Any]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=0.0086, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0015)
        if pbr:
            _set_pbr(pt, **pbr)
    return bt


def _spherical_cloth_dome(name: str, paint: dict, f_brow: float = 0.65, f_low: float = -0.09, ease: float = 0.0185, crown_lift: float = 0.019, bulge: float = 0.0) -> Any:
    """Spherical center-fixed skull dome for turbans, *zamṭ*/*eboshi* caps, *papakha*, and kerchiefs (zero spire!)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.10, 0.645)
    ease_use = max(float(ease), 0.0165)
    z_skull_apex = float(core.CO[:, 2].max())
    z_cap_max = z_skull_apex + min(float(crown_lift), 0.022)

    c_sph = a + (b - a) * 0.54
    h_top = first_hit(c_sph, up)
    r_top = (float(h_top) if (h_top is not None and 0.05 < h_top < 0.18) else 0.112) + min(float(crown_lift), 0.0195)
    apex = c_sph + up * r_top
    if float(apex[2]) > z_cap_max:
        apex[2] = z_cap_max

    rows, n = 16, 40
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, float(f_low), dtype=np.float64)
    half_span = 0.54 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = float(f_low) + (f_brow_use - float(f_low)) * (w ** 0.78)

    rim_pts = np.zeros((n, 3), dtype=np.float64)
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        he = first_hit(c_sph, d)
        r_eq[j] = (float(he) if (he is not None and 0.045 < he < 0.155) else 0.096) + ease_use
        f0 = float(f_rim[j])
        c_ray0 = a + (b - a) * max(f0, 0.18)
        h0 = first_hit(c_ray0, d)
        r0 = (float(h0) if (h0 is not None and 0.040 < h0 < 0.155) else (r_eq[j] - ease_use)) + ease_use
        rim_pts[j] = (a + (b - a) * f0) + d * r0

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    Q[0] = rim_pts
    for j, d in enumerate(ds):
        v0 = rim_pts[j] - c_sph
        phi0 = math.atan2(float(np.dot(v0, up)), max(float(np.dot(v0, d)), 1e-4))
        phi_top = 0.5 * math.pi - 0.035
        for i in range(1, rows):
            u = i / float(rows - 1)
            phi = phi0 + (phi_top - phi0) * u
            lat_swell = float(bulge) * (math.sin(math.pi * min(1.0, max(0.0, (u - 0.12) / 0.76))) ** 0.90) * math.cos(max(0.0, phi))
            if phi < 0.04:
                z_cur = float(c_sph[2]) + math.tan(phi) * r_eq[j] if phi > -0.65 else (float(rim_pts[j, 2]) + (float(c_sph[2]) - float(rim_pts[j, 2])) * (u / 0.45))
                z_cur = max(float(rim_pts[j, 2]), min(float(c_sph[2]) + 0.008, z_cur))
                f_eqv = (z_cur - float(a[2])) / max(float(b[2] - a[2]), 0.16)
                hh = first_hit(a + (b - a) * max(f_eqv, 0.18), d)
                rr = (float(hh) if (hh is not None and 0.040 < hh < 0.155) else (r_eq[j] - ease_use)) + ease_use + lat_swell
                pt = np.array([float(c_sph[0]), float(c_sph[1]), z_cur]) + d * rr
            else:
                u_sph = d * math.cos(phi) + up * math.sin(phi)
                u_sph /= max(float(np.linalg.norm(u_sph)), 1e-9)
                hs = first_hit(c_sph, u_sph)
                rs_base = float(hs) if (hs is not None and 0.045 < hs < 0.165) else (r_eq[j] - ease_use)
                s_top = math.sin(phi) ** 2
                clr_s = (1.0 - s_top) * ease_use + s_top * min(float(crown_lift), 0.0195)
                pt = c_sph + u_sph * (rs_base + clr_s) + d * lat_swell
            if float(pt[2]) > z_cap_max:
                pt[2] = z_cap_max
            Q[i, j] = pt

    Q[-1] = apex + (Q[-1] - apex) * 0.05
    Q[-1, :, 2] = np.minimum(Q[-1, :, 2], z_cap_max)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _build_kula_kabuto_helm(
    gid: str,
    bowl_paint: dict,
    shikoro_paint: dict,
    trim_paint: dict,
    bowl_pbr: dict,
    shikoro_pbr: dict,
    has_nasal: bool = False,
    has_mempo: bool = False,
    mempo_paint: Optional[dict] = None,
    astrakhan_fur_paint: Optional[dict] = None,
    turban_wrap_paint: Optional[dict] = None,
    maedate_height: float = 0.046,
) -> List[Any]:
    """Spherical Mamluk-Japanese *kula-khud* / *kabuto* (`plate_forge.forged_skull_bowl`, ZERO conical spire!):
    - Fluted spherical watered-steel cranium bowl
    - Flared 3-lame *shikoro* neck-curtain (`solidify_plate_grid`)
    - Brass/gold breath-thorn (`ḫa-ṭōnu`) / notched-blade *maedate* fore-crest
    - Optional sliding Mamluk nasal bar, *astrakhan* fur crown-band, *ablaq* turban *takhfifa*, or iron *mempo* mask.
    """
    a, b, up, bk, left = head_frame()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    hc = a + up * (0.52 * h_span)

    bowl = plate_forge.forged_skull_bowl(
        f"{gid}_bowl", bowl_paint, f_brow=0.635, f_low=-0.09, high=1.15, ease=0.0180, rows=18, n=42, medial_comb=0.0032
    )
    _set_pbr(bowl, **bowl_pbr)
    brow_rib = crown_band(f"{gid}_brow_rib", trim_paint, 0.635, 0.705, ease=0.0215, flare=0.007, rows=4, n=42)
    _set_pbr(brow_rib, metallic=0.92, roughness=0.26)
    parts: List[Any] = [bowl, brow_rib]

    # Flared 3-lame Sengoku/Mamluk *shikoro* neck-curtain around posterior & lateral rim
    bowl_bot = bowl.P[0]
    C_n = bowl_bot.shape[0]
    angs = np.linspace(0.0, 2.0 * math.pi, C_n, endpoint=False)
    d_bk = ((angs - 1.5 * math.pi + math.pi) % (2.0 * math.pi)) - math.pi
    cols_bk = np.nonzero(np.abs(d_bk) <= 0.56 * math.pi)[0]
    if len(cols_bk) >= 7:
        cols_bk = cols_bk[np.argsort(d_bk[cols_bk])]
        base_bk = bowl_bot[cols_bk].copy()
        Q_sh = np.zeros((6, len(cols_bk), 3), dtype=np.float64)
        c_xy = np.array([hc[0], hc[1], 0.0])
        for ri, frac in enumerate(np.linspace(0.0, 1.0, 6)):
            drop_z = 0.056 * frac
            lame_step = 0.0038 * ((frac * 3.0) % 1.0)
            flare_out = 0.032 * (frac ** 1.25) + lame_step
            for j_i in range(len(cols_bk)):
                u_mid = math.sin((j_i / float(max(len(cols_bk) - 1, 1))) * math.pi)
                p0 = base_bk[j_i]
                rad_v = np.array([p0[0] - c_xy[0], p0[1] - c_xy[1], 0.0])
                rad_v /= max(float(np.linalg.norm(rad_v)), 1e-6)
                Q_sh[ri, j_i] = p0 - up * (drop_z * (0.70 + 0.30 * u_mid)) + rad_v * (flare_out * (0.60 + 0.40 * u_mid))
        shikoro = plate_forge.solidify_plate_grid(
            f"{gid}_shikoro", Q_sh, shikoro_paint, ref_origin=hc, thick=0.0040, rim_lip=0.0016, rigid_joint="Head"
        )
        _set_pbr(shikoro, **shikoro_pbr)
        parts.append(shikoro)

    # Brass breath-thorn (`ḫa-ṭōnu`) / notched-blade *maedate* fore-crest seated cleanly on front brow/bowl
    if maedate_height > 0.0:
        md = crest(
            f"{gid}_maedate", height=maedate_height, paint=trim_paint,
            rows=6, cols=14, sweep=0.016, a0=0.45, a1=0.96, base_ease=0.018, thick=0.009, host_part=bowl,
        )
        _set_pbr(md, metallic=0.92, roughness=0.25)
        parts.append(md)

    if astrakhan_fur_paint is not None:
        fb = crown_band(f"{gid}_astrakhan", astrakhan_fur_paint, 0.62, 0.78, ease=0.028, flare=0.009, rows=6, n=42)
        _set_pbr(fb, fur="astrakhan", roughness=0.88)
        parts.append(fb)

    if turban_wrap_paint is not None:
        tw = crown_band(f"{gid}_takhfifa", turban_wrap_paint, 0.60, 0.84, ease=0.033, flare=0.014, rows=7, n=42)
        _set_pbr(tw, pattern="shumari/ablaq-mamluk-silk", pat_albedo_mix=0.58, roughness=0.52)
        parts.append(tw)

    # Nose-safe outside-in raycast Mamluk sliding nasal bar (`has_nasal`) or Sengoku iron *mempo* half-mask (`has_mempo`)
    if has_mempo:
        mp_use = mempo_paint if mempo_paint is not None else bowl_paint
        R_v, C_v = 10, 21
        Q_mp = np.zeros((R_v, C_v, 3), dtype=np.float64)
        az_vals = np.linspace(-0.42 * math.pi, 0.42 * math.pi, C_v)
        for ri in range(R_v):
            v_f = ri / float(R_v - 1)
            f_cur = 0.355 * (1.0 - v_f) + (-0.06) * v_f
            c_ax = a + up * (f_cur * h_span)
            for cj, az in enumerate(az_vals):
                eye_dip = -0.026 * (1.0 - v_f) * (
                    math.exp(-(((az - 0.18 * math.pi) / 0.11) ** 2))
                    + math.exp(-(((az + 0.18 * math.pi) / 0.11) ** 2))
                )
                c_row = c_ax + up * (eye_dip * h_span)
                d_r = math.cos(az) * fwd + math.sin(az) * rgt
                t_in = first_hit(c_row + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
                h_hit = (0.30 - float(t_in)) if t_in is not None else None
                r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.195) else 0.112
                nose_ridge = 0.011 * math.exp(-(((v_f - 0.20) / 0.20) ** 2)) * (math.cos(az) ** 4.5)
                jaw_bevel = 0.005 * math.sin(v_f * math.pi)
                Q_mp[ri, cj] = c_row + d_r * (r_skin + 0.019 + nose_ridge + jaw_bevel)
        mempo_pt = plate_forge.solidify_plate_grid(
            f"{gid}_mempo", Q_mp, mp_use, ref_origin=hc, thick=0.0040, rim_lip=0.0016, rigid_joint="Head"
        )
        _set_pbr(mempo_pt, metallic=0.88, roughness=0.32, relief="watered_fluted")
        parts.append(mempo_pt)
    elif has_nasal:
        # Crisp Mamluk *kula-khud* sliding nasal bar clearing nose tip by +20mm
        nas_pts = []
        for f_n in (0.72, 0.56, 0.40, 0.26):
            c_ax = a + up * (f_n * h_span)
            t_in = first_hit(c_ax + fwd * 0.30, -fwd, maxd=0.30, bvh=core.BVH)
            r_skin = (0.30 - float(t_in)) if (t_in is not None and 0.035 < (0.30 - float(t_in)) < 0.195) else 0.115
            nas_pts.append(c_ax + fwd * (r_skin + 0.021))
        nas_pt = tube(f"{gid}_nasal", nas_pts, 0.0065, trim_paint, n=8, rigid_joint="Head")
        _set_pbr(nas_pt, metallic=0.92, roughness=0.26)
        parts.append(nas_pt)

    return parts


def _mouth_veil_overlay(gid: str, veil_paint: dict) -> Any:
    """Nose-safe outside-in cloth respirator/mouth-veil across lower face (`covers_face=True`)."""
    a, b, up, bk, left = head_frame()
    fwd, rgt = -bk, -left
    h_span = max(0.16, float(b[2] - a[2]))
    R_v, C_v = 9, 21
    Q_v = np.zeros((R_v, C_v, 3), dtype=np.float64)
    az_vals = np.linspace(-0.48 * math.pi, 0.48 * math.pi, C_v)
    for ri in range(R_v):
        v_f = ri / float(R_v - 1)
        f_cur = 0.47 * (1.0 - v_f) + (-0.10) * v_f
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            h_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.195) else 0.108
            Q_v[ri, cj] = c_ax + d_r * (r_skin + 0.017)
    pt = Part(f"{gid}_veil", Q_v, False, ["body"] * R_v, veil_paint, rigid_joint="Head")
    return pt


def _dorsal_pad(gid: str, pad_paint: dict, size: Tuple[float, float, float] = (0.19, 0.042, 0.23), host_torso: Any = None) -> Tuple[List[Any], np.ndarray]:
    """Two-surface dorsal mounting pad (`+12mm` inner face, `>= +54mm` outer mounting face) + `5x7` lashing mat on `Spine2`."""
    zc = core.CHEST - 0.012
    hw, hh = 0.5 * float(size[0]), 0.5 * float(size[2])
    sc_m = (
        (core.CO[:, 1] > 0.03)
        & (np.abs(core.CO[:, 0]) <= hw + 0.025)
        & (core.CO[:, 2] >= zc - hh - 0.045)
        & (core.CO[:, 2] <= zc + hh + 0.055)
    )
    y_bare_p95 = float(np.percentile(core.CO[sc_m, 1], 95)) if sc_m.any() else 0.115
    y_mount = y_bare_p95 + 0.056
    if host_torso is not None:
        ts = _dense_surface_pts(host_torso)
        if ts is not None and len(ts):
            tm = (
                (ts[:, 1] > 0.03)
                & (np.abs(ts[:, 0]) <= hw + 0.035)
                & (ts[:, 2] >= zc - hh - 0.045)
                & (ts[:, 2] <= zc + hh + 0.055)
            )
            if tm.any():
                y_mount = max(y_mount, float(np.percentile(ts[tm, 1], 98)) + 0.015)

    rows_p, n_half = 9, 8
    Q = np.zeros((rows_p, 2 * n_half, 3), dtype=np.float64)
    xs_f = np.linspace(-hw, hw, n_half)
    xs_b = xs_f[::-1]
    for r_i in range(rows_p):
        v = r_i / float(rows_p - 1)
        zz = (zc + hh) - 2.0 * hh * v
        taper = 0.90 + 0.10 * math.sin(math.pi * v)
        for j, x_raw in enumerate(xs_f):
            xx = x_raw * taper
            camber = -0.0020 * ((x_raw / max(hw, 1e-4)) ** 2)
            Q[r_i, j] = [xx, y_mount + camber, zz]
        for j, x_raw in enumerate(xs_b):
            xx = x_raw * taper * 0.92
            ro = np.array([xx, 0.36, zz], dtype=np.float64)
            hd = first_hit(ro, np.array([0.0, -1.0, 0.0]), maxd=0.34, bvh=core.BVH_T)
            y_skin = (0.36 - float(hd)) if hd is not None else (y_bare_p95 - 0.006)
            Q[r_i, n_half + j] = [xx, min(y_skin + 0.012, y_mount - 0.016), zz]

    pad = Part(f"{gid}_dorsal_pad", Q, True, ["body"] * rows_p, pad_paint, rigid_joint="Spine2", role="drape")
    pad.no_conform = True

    rows_m, cols_m = 5, 7
    Q_m = np.zeros((rows_m, cols_m, 3), dtype=np.float64)
    for rm in range(rows_m):
        uz = (rm / float(rows_m - 1) - 0.5) * 2.0
        for cm in range(cols_m):
            ux = (cm / float(cols_m - 1) - 0.5) * 2.0
            Q_m[rm, cm] = [ux * hw * 0.84, y_mount + 0.001 - 0.0022 * (ux * ux + uz * uz), zc - uz * hh * 0.84]
    lashmat = Part(f"{gid}_lashmat", Q_m, False, ["body"] * rows_m, pad_paint, rigid_joint="Spine2", role="drape")
    lashmat.no_conform = True
    return [pad, lashmat], np.array([0.0, y_mount, zc], dtype=np.float64)


def _dorsal_box(name: str, p_mount: np.ndarray, dz: float, dx: float, width: float, height: float, depth: float, paint: dict, sink: float = 0.0030) -> Tuple[Any, np.ndarray]:
    cy = float(p_mount[1]) + 0.5 * float(depth) - float(sink)
    c = np.array([float(p_mount[0]) + float(dx), cy, float(p_mount[2]) + float(dz)], dtype=np.float64)
    n = 16
    ring = []
    for ang in np.linspace(0.0, 2.0 * math.pi, n, endpoint=False):
        ca, sa = math.cos(ang), math.sin(ang)
        k = 0.82 * (1.0 / max(abs(ca), abs(sa))) + 0.18 * (1.0 / math.hypot(ca, sa))
        ring.append([-ca * k * width * 0.5, sa * k * depth * 0.5, 0.0])
    ring_arr = np.array(ring, dtype=np.float64)
    rows = [
        c + np.array([0.0, 0.0, z_off]) + ring_arr * sc
        for z_off, sc in (
            (height * 0.5, 0.04), (height * 0.5, 1.0), (height * 0.25, 1.0),
            (0.0, 1.0), (-height * 0.25, 1.0), (-height * 0.5, 1.0), (-height * 0.5, 0.04),
        )
    ]
    pt = Part(name, np.array(rows), True, ["body"] * len(rows), paint, rigid_joint="Spine2", role="drape")
    pt.no_conform = True
    return pt, c


def _mount_blob(name: str, p_mount: np.ndarray, dz: float, dx: float, size: Tuple[float, float, float], paint: dict, sink: float = 0.0030) -> Tuple[Any, np.ndarray]:
    c = np.array([float(p_mount[0]) + float(dx), float(p_mount[1]) + 0.125 * float(size[1]) - float(sink), float(p_mount[2]) + float(dz)], dtype=np.float64)
    pt = blob(name, c, size, paint, n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2", role="drape")
    pt.no_conform = True
    return pt, c


def _sashimono_banner_parts(gid: str, p_mount: np.ndarray, pole_paint: dict, flag_paint: dict, flag_pbr: dict, twin: bool = False) -> List[Any]:
    """Sengoku/Mamluk dorsal *sashimono* war-banner socket & cloth standard (`Spine2`, `no_conform=True`)."""
    out = []
    x_offsets = (-0.075, 0.075) if twin else (0.0,)
    for idx, x_off in enumerate(x_offsets):
        sfx = f"_{idx}" if twin else ""
        y_p = float(p_mount[1]) + 0.016
        z_lo = float(p_mount[2]) - 0.08
        z_hi = float(p_mount[2]) + 0.52
        mast = tube(f"{gid}_mast{sfx}", [np.array([x_off, y_p, z_lo]), np.array([x_off, y_p + 0.015, z_hi])], 0.0085, pole_paint, n=8, rigid_joint="Spine2")
        arm = tube(f"{gid}_crossarm{sfx}", [np.array([x_off, y_p + 0.015, z_hi]), np.array([x_off, y_p + 0.155, z_hi])], 0.0065, pole_paint, n=8, rigid_joint="Spine2")
        R_f, C_f = 9, 7
        Q_f = np.zeros((R_f, C_f, 3), dtype=np.float64)
        for ri in range(R_f):
            vf = ri / float(R_f - 1)
            zz = z_hi - 0.008 - 0.36 * vf
            for cj in range(C_f):
                uf = cj / float(C_f - 1)
                yy = (y_p + 0.018) + 0.132 * uf
                flutter = 0.006 * math.sin(vf * math.pi) * math.sin(uf * math.pi)
                Q_f[ri, cj] = [x_off + flutter, yy, zz]
        flag = Part(f"{gid}_flag{sfx}", Q_f, False, ["body"] * R_f, flag_paint, rigid_joint="Spine2", role="drape")
        _set_pbr(flag, **flag_pbr)
        for p_item in (mast, arm, flag):
            p_item.no_conform = True
            p_item.role = "drape"
            p_item.rigid_joint = "Spine2"
        out.extend([mast, arm, flag])
    return out


def _lock_dorsal(parts: Sequence[Any]) -> List[Any]:
    out = []
    for pt in parts:
        if pt is not None:
            pt.no_conform = True
            pt.role = "drape"
            pt.rigid_joint = "Spine2"
            out.append(pt)
    return out


# ===========================================================================================================
# PART 1: 10 HELD WEAPONS, FLASKS & SHIELDS (`msh_shumari_*` via `NativePropMesh`)
# ===========================================================================================================
def build_shumari_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    mat_watered_steel = {
        "color": "#737C88", "metallic": 0.94, "roughness": 0.24,
        "relief": "watered_fluted", "pattern": "shumari/shamshir-watered-steel", "pat_mix": 0.58,
    }
    mat_kattu_brass = {"color": "#C49222", "metallic": 0.92, "roughness": 0.26, "relief": ""}
    mat_urushi_crimson = {
        "color": "#9E2A2B", "metallic": 0.04, "roughness": 0.20,
        "relief": "kozane_lacquer", "pattern": "shumari/urushi-crimson-lamellar", "pat_mix": 0.55,
    }
    mat_ablaq_basalt = {
        "color": "#24272D", "metallic": 0.85, "roughness": 0.34,
        "relief": "", "pattern": "shumari/ablaq-mamluk-silk", "pat_mix": 0.62,
    }
    mat_ashwood = {"color": "#6E5238", "metallic": 0.0, "roughness": 0.72, "relief": ""}
    mat_pig_iron = {"color": "#3E424A", "metallic": 0.86, "roughness": 0.44, "relief": ""}
    mat_stoneware = {"color": "#422C22", "metallic": 0.06, "roughness": 0.32, "relief": ""}
    mat_hemp_cord = {"color": "#C9BFA8", "metallic": 0.0, "roughness": 0.84, "relief": ""}

    def _meta(label: str, hand: str, kind: str, subset: str, **extra: Any) -> Dict[str, Any]:
        d = {
            "label": label,
            "hand": hand,
            "people": CULTURE_ID,
            "culture_label": "Kingdom of Shumar (Mamluk-Sengoku)",
            "subset": subset,
            "kind": kind,
        }
        d.update(extra)
        return d

    # 1. `msh_shumari_shamshir_tachi`: Curved watered-steel Mamluk-Japanese shamshir-tachi
    m1 = gnat.NativePropMesh()
    m1.add_lathe([(-0.16, 0.019), (-0.13, 0.015), (0.0, 0.016), (0.07, 0.017)], n_seg=14, scale_xz=(0.82, 1.15), mat_slot=2)
    m1.add_lathe([(-0.175, 0.006), (-0.158, 0.024), (-0.142, 0.015)], n_seg=12, mat_slot=1)  # Pistol-pommel cap
    m1.add_box((0.0, 0.082, 0.0), (0.022, 0.010, 0.068), mat_slot=1)  # Mamluk-tsuba cross-guard
    m1.add_box((0.0, 0.098, 0.018), (0.009, 0.016, 0.014), mat_slot=1)  # Breath-thorn habaki collar
    shamshir_stations = []
    for k in range(14):
        t = k / 13.0
        yv = 0.092 + 0.78 * t
        zc = -0.068 * (t ** 2.15)  # Graceful Mamluk-tachi sori curve
        wz = 0.036 * (1.0 - 0.55 * (t ** 2.4))
        tx = 0.0052 * (1.0 - 0.60 * t)
        shamshir_stations.append((yv, zc, max(0.005, wz), max(0.0015, tx)))
    m1.add_blade(shamshir_stations, mat_slot=0)
    props.append(gnat.export_native_prop_glb(
        "msh_shumari_shamshir_tachi", m1,
        [mat_watered_steel, mat_kattu_brass, mat_urushi_crimson],
        _meta("Watered-Steel Shamshir-Tachi", "R", "sword", "-shu Crucible Arms",
              blade=[0.10, 0.87], support=[0, -0.10, 0, 0, -0.10, 0]),
    ))

    # 2. `msh_shumari_kattu_naginata`: Watered-steel naginata glaive w/ crimson urushi collar & brass kattu spine-rail
    m2 = gnat.NativePropMesh()
    m2.add_lathe([(-0.78, 0.015), (-0.74, 0.019), (-0.68, 0.015), (0.62, 0.016)], n_seg=14, mat_slot=3)  # Ash shaft + ishizuki butt
    m2.add_lathe([(0.52, 0.018), (0.76, 0.019)], n_seg=14, mat_slot=2)  # Crimson urushi shaft collar
    m2.add_box((0.0, 0.775, 0.0), (0.020, 0.010, 0.038), mat_slot=1)  # Brass tsuba-collar
    m2.add_box((0.0, 0.96, -0.018), (0.006, 0.16, 0.006), mat_slot=1)  # Brass kattu spine-rail (`šiddu`)
    nag_stations = [
        (0.78, 0.0, 0.036, 0.006),
        (0.92, 0.004, 0.044, 0.006),
        (1.08, -0.012, 0.050, 0.005),
        (1.22, -0.038, 0.044, 0.004),
        (1.34, -0.068, 0.012, 0.002),
    ]
    m2.add_blade(nag_stations, mat_slot=0)
    props.append(gnat.export_native_prop_glb(
        "msh_shumari_kattu_naginata", m2,
        [mat_watered_steel, mat_kattu_brass, mat_urushi_crimson, mat_ashwood],
        _meta("Shumaru-Kattu Watered-Steel Naginata", "R", "spear", "-shu Crucible Arms",
              blade=[0.78, 1.34], support=[0, -0.35, 0, 0, 0.55, 0]),
    ))

    # 3. `msh_shumari_composite_hankyu`: Asymmetrical lacquered composite mule-archer hankyu bow (`both: True`)
    m3 = gnat.NativePropMesh()
    # Asymmetrical recurve composite limbs (`y` from `-0.62` lower siyah to `+0.78` upper siyah, grip near `y=0`)
    bow_pts = []
    for k in range(21):
        u = k / 20.0
        yv = -0.62 + 1.40 * u
        yn = yv / 0.75
        # Mamluk-Japanese reflex-deflex siyah profile curving back toward `-Z` string tips (`z = -0.10`)
        zc = 0.045 * (1.0 - (yn ** 2)) - 0.145 * (abs(yn) ** 2.6)
        r_limb = 0.016 - 0.006 * abs(yn)
        bow_pts.append((yv, zc, r_limb * 1.6, r_limb))
    m3.add_blade(bow_pts, mat_slot=0)
    m3.add_lathe([(-0.09, 0.018), (0.0, 0.019), (0.09, 0.018)], n_seg=12, mat_slot=2)  # Leather archer grip
    m3.add_lathe([(0.09, 0.020), (0.14, 0.020)], n_seg=12, mat_slot=1)  # Brass breath-thorn arrow-pass collar
    props.append(gnat.export_native_prop_glb(
        "msh_shumari_composite_hankyu", m3,
        [mat_urushi_crimson, mat_kattu_brass, mat_hemp_cord],
        _meta("Urundashi Asymmetrical Composite Hankyu Bow", "L", "bow", "-shu Crucible Arms",
              both=True, arrow_arm=1.65, arrow="arrow", string=[0.0, 0.78, -0.10, 0.0, -0.62, -0.10]),
    ))

    # 4. `msh_shumari_boarding_hook_spear`: Šīru-Yāmu nickel-steel lake hook-spear
    m4 = gnat.NativePropMesh()
    m4.add_lathe([(-0.75, 0.016), (0.82, 0.016)], n_seg=14, mat_slot=2)
    m4.add_lathe([(0.72, 0.019), (0.85, 0.020)], n_seg=14, mat_slot=1)
    m4.add_blade([(0.85, 0.0, 0.034, 0.006), (1.02, 0.0, 0.040, 0.005), (1.22, 0.0, 0.008, 0.002)], mat_slot=0)
    # Lateral boarding bill-hook spur
    m4.add_blade([(0.90, 0.018, 0.022, 0.004), (0.95, 0.068, 0.020, 0.004), (0.87, 0.095, 0.008, 0.002)], mat_slot=0)
    props.append(gnat.export_native_prop_glb(
        "msh_shumari_boarding_hook_spear", m4,
        [mat_watered_steel, mat_pig_iron, mat_ashwood],
        _meta("Shīru-Yāmu Nickel-Steel Lake Hook-Spear", "R", "spear", "Shīru-Yāmu Lake Arms",
              blade=[0.85, 1.22], support=[0, -0.35, 0, 0, 0.60, 0]),
    ))

    # 5. `msh_shumari_gedu_nodachi`: Massive giant-gauge watered-steel nodachi greatsword for Gēdu-šu!
    m5 = gnat.NativePropMesh()
    m5.add_lathe([(-0.34, 0.022), (-0.30, 0.018), (0.0, 0.019), (0.14, 0.020)], n_seg=14, scale_xz=(0.82, 1.18), mat_slot=2)
    m5.add_lathe([(-0.365, 0.008), (-0.34, 0.028), (-0.315, 0.018)], n_seg=12, mat_slot=1)
    m5.add_box((0.0, 0.155, 0.0), (0.028, 0.012, 0.088), mat_slot=1)  # Giant brass kattu guard
    nodachi_stations = []
    for k in range(15):
        t = k / 14.0
        yv = 0.165 + 1.08 * t
        zc = -0.082 * (t ** 2.2)
        wz = 0.048 * (1.0 - 0.48 * (t ** 2.5))
        tx = 0.0068 * (1.0 - 0.55 * t)
        nodachi_stations.append((yv, zc, max(0.007, wz), max(0.002, tx)))
    m5.add_blade(nodachi_stations, mat_slot=0)
    props.append(gnat.export_native_prop_glb(
        "msh_shumari_gedu_nodachi", m5,
        [mat_watered_steel, mat_kattu_brass, mat_urushi_crimson],
        _meta("Gēdu-shu Giant Watered-Steel Nodachi", "R", "sword", "Gēdu-shu Giant Arms",
              blade=[0.16, 1.25], support=[0, -0.28, 0, 0, 0.08, 0]),
    ))

    # 6. `msh_shumari_ordeal_iron_staff`: Octagonal iron-shod ashwood Urudīru winter Ordeal staff (ZERO crimson!)
    m6 = gnat.NativePropMesh()
    m6.add_lathe([(-0.78, 0.017), (0.78, 0.018)], n_seg=8, mat_slot=1)  # Octagonal ashwood shaft (`n_seg=8`)
    m6.add_lathe([(-0.84, 0.005), (-0.78, 0.021), (-0.64, 0.019)], n_seg=8, mat_slot=0)  # Lower ice-spike ferrule
    m6.add_lathe([(0.66, 0.020), (0.84, 0.022), (0.88, 0.012)], n_seg=8, mat_slot=0)  # Upper iron ordeal cap & rings
    m6.add_lathe([(-0.08, 0.020), (0.12, 0.020)], n_seg=12, mat_slot=2)  # Raw hemp grip wrap
    props.append(gnat.export_native_prop_glb(
        "msh_shumari_ordeal_iron_staff", m6,
        [mat_pig_iron, mat_ashwood, mat_hemp_cord],
        _meta("Urudīru Octagonal Iron-Shod Ordeal Staff", "R", "spear", "-ko Ordeal Gear",
              blade=[0.66, 0.88], support=[0, -0.35, 0, 0, 0.48, 0]),
    ))

    # 7. `msh_shumari_basalt_pick_mattock`: Heavy quarry/nitre pick-mattock
    m7 = gnat.NativePropMesh()
    m7.add_lathe([(-0.24, 0.020), (0.52, 0.021), (0.58, 0.024)], n_seg=12, mat_slot=1)
    m7.add_box((0.0, 0.51, 0.0), (0.026, 0.034, 0.032), mat_slot=0)  # Heavy iron socket eye
    # Forward curved rock-pick point (+Z) & rear broad mattock adze blade (-Z)
    m7.add_blade([(0.51, 0.02, 0.036, 0.014), (0.50, 0.14, 0.024, 0.010), (0.47, 0.25, 0.008, 0.004)], mat_slot=0)
    m7.add_box((0.0, 0.50, -0.11), (0.032, 0.010, 0.095), mat_slot=0)
    props.append(gnat.export_native_prop_glb(
        "msh_shumari_basalt_pick_mattock", m7,
        [mat_pig_iron, mat_ashwood],
        _meta("Basalt Quarry & Nitre Pick-Mattock", "R", "tool", "Quarry & Corvée Tools",
              blade=[0.44, 0.58], support=[0, -0.16, 0, 0, 0.36, 0]),
    ))

    # 8. `msh_shumari_stoneware_spirit_flask`: High-fired iron-glazed Ṣūnu-šikaru stoneware flask (ZERO silica glass!)
    m8 = gnat.NativePropMesh()
    m8.add_lathe([
        (-0.105, 0.042), (-0.095, 0.056), (-0.045, 0.078), (0.015, 0.074),
        (0.065, 0.042), (0.095, 0.022), (0.130, 0.026), (0.142, 0.021),
    ], n_seg=20, scale_xz=(0.76, 1.0), mat_slot=0)  # Pilgrim-flask flattened stoneware body
    m8.add_lathe([(0.140, 0.019), (0.168, 0.016), (0.172, 0.004)], n_seg=12, mat_slot=1)  # Waxed wood/hemp stopper
    m8.add_lathe([(-0.025, 0.077), (0.005, 0.077)], n_seg=20, scale_xz=(0.77, 1.01), mat_slot=1)  # Braided hemp sling-cord
    props.append(gnat.export_native_prop_glb(
        "msh_shumari_stoneware_spirit_flask", m8,
        [mat_stoneware, mat_hemp_cord],
        _meta("Sūnu-shikaru Iron-Glazed Stoneware Spirit Flask", "L", "tool", "L0 Hearth-Commons Gear",
              grip="wide", upright=[0, 1, 0]),
    ))

    # 9. `msh_shumari_urushi_sipar`: Domed crimson urushi & brass star-boss Mamluk sipar round shield facing `+X`
    m9 = gnat.NativePropMesh()
    m9.add_shield_dish(radius_y=0.265, radius_z=0.265, dome_x=0.058, thick=0.012, n_rings=8, n_seg=32, center=(0.046, 0.0, 0.0), mat_front=0, mat_rim=1)
    # Central Mamluk umbo + 4 cardinal brass bosses facing `+X`
    m9.add_shield_dish(radius_y=0.068, radius_z=0.068, dome_x=0.026, thick=0.008, n_rings=4, n_seg=18, center=(0.104, 0.0, 0.0), mat_front=1, mat_rim=1)
    for ang_b in (0.0, 0.5 * math.pi, math.pi, 1.5 * math.pi):
        m9.add_shield_dish(
            radius_y=0.024, radius_z=0.024, dome_x=0.010, thick=0.006, n_rings=3, n_seg=12,
            center=(0.088, 0.145 * math.cos(ang_b), 0.145 * math.sin(ang_b)), mat_front=1, mat_rim=1,
        )
    props.append(gnat.export_native_prop_glb(
        "msh_shumari_urushi_sipar", m9,
        [mat_urushi_crimson, mat_kattu_brass],
        _meta("Crimson Urushi & Brass-Boss Mamluk Sipar Shield", "L", "shield", "-shu Crucible Arms",
              slot="shield", low_turn=90),
    ))

    # 10. `msh_shumari_ablaq_buckler`: Alternating dark-basalt & ivory-brass ablaq steel buckler facing `+X`
    m10 = gnat.NativePropMesh()
    m10.add_shield_dish(radius_y=0.195, radius_z=0.195, dome_x=0.044, thick=0.011, n_rings=7, n_seg=28, center=(0.044, 0.0, 0.0), mat_front=0, mat_rim=2)
    m10.add_shield_dish(radius_y=0.055, radius_z=0.055, dome_x=0.022, thick=0.008, n_rings=4, n_seg=16, center=(0.088, 0.0, 0.0), mat_front=1, mat_rim=1)
    props.append(gnat.export_native_prop_glb(
        "msh_shumari_ablaq_buckler", m10,
        [mat_ablaq_basalt, mat_kattu_brass, mat_watered_steel],
        _meta("Ablaq Basalt-and-Brass Steel Buckler", "L", "shield", "-shu Crucible Arms",
              slot="shield", low_turn=90),
    ))

    return props


# ===========================================================================================================
# PART 2: ALL 22 SYMMETRIC M+F TIERS (`shm_{m,f}_*` — 105 UNIQUE PIECES PER SEX = 210 M+F GARMENTS)
# ===========================================================================================================
def _build_shumari_for_sex(sex: str) -> List[Dict[str, Any]]:
    entries: List[Dict[str, Any]] = []

    # Shared material definitions respecting strict caste sumptuary rules
    p_steel = P("shm_watered_steel", 0.03, fabric="metal.steel.brushed")
    p_dark_steel = P("shm_dark_steel", 0.03, fabric="metal.iron")
    p_gold = P("shm_kattu_gold", 0.02, fabric="metal.gold")
    p_urushi = P("shm_urushi_crimson", 0.03, [
        B("bottom", 0.0, 0.08, "shm_kattu_frieze", "shm_kattu_gold", "shm_urushi_deep", 0.16),
    ], fabric="armor.lamellar.urushi")
    p_tiraz_crimson = P("shm_urushi_crimson", 0.04, [
        B("bottom", 0.0, 0.18, "shumari_sumaru_tiraz", "shm_kattu_gold", "shm_urushi_crimson", 0.22),
    ], fabric="cloth.silk")
    p_ablaq_silk = P("shm_ablaq_basalt", 0.04, [
        B("bottom", 0.0, 0.14, "shm_kattu_frieze", "shm_kattu_gold", "shm_ablaq_basalt", 0.20),
    ], [PN(0.0, 1.0, "shumari_ablaq_silk", "shm_ablaq_ivory", "shm_ablaq_basalt", 0.24)], fabric="cloth.brocade.damask")
    p_impactite = P("shm_impactite_black", 0.03, [
        B("bottom", 0.0, 0.11, "shm_spiral_neg", "shm_mourning_silver", "shm_impactite_black", 0.18),
    ], fabric="armor.lamellar.iron")
    p_mourning_silver = P("shm_mourning_silver", 0.02, fabric="metal.paktong.brushed")

    # `-ko` Probationer materials (STRICT ZERO CRIMSON! ZERO GOLD!)
    p_ko_ecru = P("shm_ko_ecru", 0.06, [
        B("bottom", 0.0, 0.09, "stripe", "shm_ko_basalt", "shm_ko_ecru", 0.14),
    ], fabric="cloth.felt.boiled")
    p_ko_oat = P("shm_ko_oat", 0.07, fabric="straw.reed.plaited")
    p_ko_basalt = P("shm_ko_basalt", 0.06, [
        B("bottom", 0.0, 0.08, "stripe", "shm_ko_ash", "shm_ko_basalt", 0.14),
    ], fabric=WOOL)
    p_ko_ash = P("shm_ko_ash", 0.06, fabric="cloth.cotton.coarse")
    p_ko_slate = P("shm_ko_indigo", 0.06, fabric="cloth.cotton.coarse")
    p_pig_iron = P("shm_pig_iron", 0.04, fabric="metal.iron")
    p_rawhide = P("shm_rawhide", 0.05, fabric="leather.cuir_bouilli")
    p_oxhide = P("shm_oxhide_dark", 0.04, fabric="leather.polished")

    # `-ra` Hearth-Commons materials (Warm apricot-ochre, madder-rust kilim `#8A3B28`, indigo, travertine — ZERO `-šu` crimson!)
    p_ra_apricot = P("shm_ra_apricot", 0.05, [
        B("bottom", 0.0, 0.12, "shm_kattu_frieze", "shm_ablaq_ivory", "shm_ablaq_basalt", 0.18),
    ], fabric=WOOL)
    p_ra_ablaq_haori = P("shm_ablaq_basalt", 0.05, [
        B("bottom", 0.0, 0.16, "shm_kattu_frieze", "shm_ablaq_ivory", "shm_ablaq_basalt", 0.18),
    ], [PN(0.0, 1.0, "stripe", "shm_ablaq_ivory", "shm_ablaq_basalt", 0.22)], fabric="cloth.wool.fulled")
    p_ra_indigo = P("shm_ra_indigo", 0.05, [
        B("bottom", 0.0, 0.10, "shm_kattu_frieze", "shm_ablaq_ivory", "shm_ra_indigo", 0.18),
    ], fabric=WOOL)
    p_ra_kilim = P("shm_ra_madder_rust", 0.05, [
        B("bottom", 0.0, 0.14, "shm_qirmiz_kilim", "shm_ra_apricot", "shm_ra_indigo", 0.20),
    ], [PN(0.0, 1.0, "shm_qirmiz_kilim", "shm_ablaq_ivory", "shm_ra_madder_rust", 0.26)], fabric=WOOL)
    p_ra_ecru_canvas = P("shm_ko_ecru", 0.06, [
        B("bottom", 0.0, 0.10, "shm_kattu_frieze", "shm_ablaq_basalt", "shm_ko_ecru", 0.18),
    ], fabric="cloth.canvas.duck.army")
    p_ra_oiled_slate = P("shm_ra_slate", 0.04, fabric="cloth.canvas.oiled")
    p_ra_sedge = P("shm_ra_sedge", 0.06, fabric="straw.reed.plaited")
    p_ra_fleece = P("shm_ra_fleece", 0.06, fabric="fur.yak")
    p_copper = P("shm_copper", 0.03, fabric="metal.bronze")
    p_stoneware_p = P("shm_stoneware_iron", 0.03, fabric="ceramic.mask.porcelain")

    # `-no` Wikala Outlander materials (Mandatory `#DF9E26` saffron-travertine tally sash & lead Bābu seal!)
    p_no_saffron_tally = P("shm_no_saffron", 0.04, [
        B("bottom", 0.0, 0.14, "shm_babu_tally", "shm_ablaq_basalt", "shm_no_saffron", 0.16),
    ], [PN(0.0, 1.0, "shm_babu_tally", "shm_ablaq_basalt", "shm_no_saffron", 0.20)], fabric=WOOL)
    p_no_kaftan = P("shm_no_olive", 0.05, [
        B("bottom", 0.0, 0.12, "stripe", "shm_no_saffron", "shm_ra_indigo", 0.18),
    ], [PN(0.0, 1.0, "stripe", "shm_ko_ecru", "shm_no_olive", 0.24)], fabric=WOOL)
    p_babu_lead = P("shm_babu_lead", 0.03, fabric="metal.paktong.brushed")

    pbr_watered = {"relief": "watered_fluted", "metallic": 0.92, "roughness": 0.26, "pattern": "shumari/shamshir-watered-steel", "pat_albedo_mix": 0.50}
    pbr_urushi = {"relief": "kozane_lacquer", "lacquer": True, "roughness": 0.21, "pattern": "shumari/urushi-crimson-lamellar", "pat_albedo_mix": 0.58}
    pbr_tiraz = {"pattern": "shumari/sumaru-kattu-tiraz", "pat_albedo_mix": 0.60, "roughness": 0.46}
    pbr_ablaq_silk = {"pattern": "shumari/ablaq-mamluk-silk", "pat_albedo_mix": 0.62, "roughness": 0.46}
    pbr_doriyan = {"relief": "kozane_lacquer", "lacquer": True, "roughness": 0.26, "silver_trim": True}

    def _torso_surcoat_kit(
        gid: str, trunk_paint: dict, collar_paint: dict, sleeve_paint: dict, belt_paint: dict,
        z_bot: float, flare: float = 0.055, shawl_paint: Optional[dict] = None, sash_paint: Optional[dict] = None,
        buckle_paint: Optional[dict] = None, sode_paint: Optional[dict] = None, chest_boss_paint: Optional[dict] = None,
        trunk_pbr: Optional[dict] = None, sleeve_pbr: Optional[dict] = None, shawl_pbr: Optional[dict] = None,
        sash_pbr: Optional[dict] = None, sode_pbr: Optional[dict] = None,
    ) -> Tuple[List[Any], List[Any]]:
        trunk = torso_tube(f"{gid}_trunk", core.TOP - 0.004, z_bot, ease=0.024, paint=trunk_paint, n=48, flare=flare, rows=20)
        if trunk_pbr:
            _set_pbr(trunk, **trunk_pbr)
        slvs = _shm_sleeves(gid, sleeve_paint)
        if sleeve_pbr:
            _set_pbr(slvs, **sleeve_pbr)
        _pre_expand_trunk_for_sleeves(trunk, slvs)
        hosts = [trunk]
        extras: List[Any] = []
        if shawl_paint is not None:
            sh = _proud_shawl(f"{gid}_yoke", 0.118, shawl_paint, hosts, drop=0.092, scallop=0.006)
            if shawl_pbr:
                _set_pbr(sh, **shawl_pbr)
            extras.append(sh)
            hosts.append(sh)
        if sash_paint is not None:
            cs = _proud_crossed_sash(f"{gid}_sash", sash_paint, hosts)
            if sash_pbr:
                _set_pbr(cs, **sash_pbr)
            extras.append(cs)
            hosts.append(cs)
        belt = _proud_belt(f"{gid}_belt", core.WAIST - 0.046, core.WAIST + 0.026, belt_paint, hosts)
        extras.append(belt)
        if buckle_paint is not None:
            bk = _centerline_boss(f"{gid}_buckle", float(belt.P[:, :, 2].mean()), 0.021, buckle_paint, [belt])
            extras.append(bk)
        if chest_boss_paint is not None:
            z_med = 0.58 * core.TOP + 0.42 * core.WAIST
            mb = _centerline_boss(f"{gid}_pectoral", z_med, 0.032, chest_boss_paint, hosts)
            extras.append(mb)
        if sode_paint is not None:
            sd = _sode_shoulder_shields(gid, sode_paint, buckle_paint or collar_paint, lames=4)
            if sode_pbr:
                _set_pbr(sd, **sode_pbr)
            extras.extend(sd)
        col = stand_collar(gid, collar_paint, high=0.028)
        return [trunk, col, *slvs, *extras], hosts

    def _kozane_cuirass_kit(
        gid: str, cuirass_paint: dict, under_sleeve_paint: dict, trim_paint: dict,
        cuirass_pbr: dict, sleeve_pbr: Optional[dict] = None, sode_paint: Optional[dict] = None,
        sash_paint: Optional[dict] = None, sash_pbr: Optional[dict] = None, chahar_aina: bool = True,
        arms: int = 2,
    ) -> Tuple[List[Any], List[Any]]:
        cuir, ov_fn = plate_forge.forged_cuirass(
            gid, cuirass_paint, trim_paint=trim_paint, style="lamellar",
            z_top=core.TOP - 0.004, z_bot=core.WAIST - 0.052, ease=0.024, keel=0.015, plackart=chahar_aina, rivets=True,
        )
        _set_pbr(cuir, **cuirass_pbr)
        slvs = _shm_sleeves(gid, under_sleeve_paint)
        if sleeve_pbr:
            _set_pbr(slvs, **sleeve_pbr)
        _pre_expand_trunk_for_sleeves(cuir, slvs)
        hosts = [cuir]
        ovs = ov_fn(cuir)
        _set_pbr(ovs, **pbr_watered)
        hosts.extend(ovs)
        extras: List[Any] = list(ovs)
        if sash_paint is not None:
            cs = _proud_crossed_sash(f"{gid}_tiraz_sash", sash_paint, hosts)
            if sash_pbr:
                _set_pbr(cs, **sash_pbr)
            extras.append(cs)
            hosts.append(cs)
        # Kusazuri armored skirt-tassets below waist
        kusazuri = torso_tube(f"{gid}_kusazuri", core.WAIST - 0.036, core.CROTCH - 0.075, ease=0.030, paint=cuirass_paint, n=48, flare=0.068, rows=10)
        _set_pbr(kusazuri, **cuirass_pbr)
        belt = _proud_belt(f"{gid}_obi_belt", core.WAIST - 0.048, core.WAIST + 0.022, trim_paint, [cuir, kusazuri])
        _set_pbr(belt, metallic=0.88, roughness=0.28)
        extras.extend([kusazuri, belt])
        if sode_paint is not None:
            sd = _sode_shoulder_shields(gid, sode_paint, trim_paint, lames=4)
            _set_pbr(sd, **cuirass_pbr)
            extras.extend(sd)
        # For 4-arm Gēdu-šu cuirass, add crimson `-šu` tiraz forearm vambraces (`is_arm=True`) so lower arms inherit them too!
        if arms == 4:
            vam = _shm_cuff_bracers(f"{gid}_vam", p_tiraz_crimson, f0=0.45, f1=0.90, pbr=pbr_tiraz)
            for vp in vam:
                vp.is_arm = True
            extras.extend(vam)
        gor = plate_forge.forged_gorget(f"{gid}_gorget", trim_paint, trim_paint, hosts, width=0.114, drop=0.078)
        _set_pbr(gor, metallic=0.90, roughness=0.26)
        return [cuir, gor, *slvs, *extras], hosts

    # -------------------------------------------------------------------------------------------------------
    # HEADGEAR (20 unique `shm_{s}_*` head pieces covering all 22 tiers)
    # -------------------------------------------------------------------------------------------------------
    entries.append(_compile(
        f"shm_{sex}_amir_kula_kabuto", "Fluted Watered-Steel Kula-Kabuto w/ Gold Breath-Thorn & Urushi Shikoro", "head",
        _build_kula_kabuto_helm(f"shm_{sex}_amir_kula_kabuto", p_steel, p_urushi, p_gold, pbr_watered, pbr_urushi, has_nasal=True, maedate_height=0.052),
        covers_hair=True,
    ))
    entries.append(_compile(
        f"shm_{sex}_qubba_turban_helm", "Ablaq Takhfifa Turban Wound Round Watered-Steel Skullcap", "head",
        _build_kula_kabuto_helm(f"shm_{sex}_qubba_turban_helm", p_steel, p_urushi, p_gold, pbr_watered, pbr_urushi, turban_wrap_paint=p_ablaq_silk, maedate_height=0.038),
        covers_hair=True,
    ))
    entries.append(_compile(
        f"shm_{sex}_doriyan_mempo_kabuto", "Blackened Impactite Kabuto w/ Iron Mempo & Left-Handed Mourning Spiral", "head",
        _build_kula_kabuto_helm(f"shm_{sex}_doriyan_mempo_kabuto", p_impactite, p_impactite, p_mourning_silver, pbr_doriyan, pbr_doriyan, has_mempo=True, mempo_paint=p_dark_steel, maedate_height=0.044),
        covers_hair=True, covers_face=True,
    ))
    entries.append(_compile(
        f"shm_{sex}_shumari_nasal_kabuto", "Ridged Watered-Steel Nasal Kabuto w/ 3-Lame Crimson Shikoro", "head",
        _build_kula_kabuto_helm(f"shm_{sex}_shumari_nasal_kabuto", p_steel, p_urushi, p_gold, pbr_watered, pbr_urushi, has_nasal=True, maedate_height=0.040),
        covers_hair=True,
    ))
    entries.append(_compile(
        f"shm_{sex}_faris_astrakhan_helm", "Fluted Steel Bayda Cap Trimmed in Black Astrakhan Fleece", "head",
        _build_kula_kabuto_helm(f"shm_{sex}_faris_astrakhan_helm", p_steel, p_urushi, p_gold, pbr_watered, pbr_urushi, astrakhan_fur_paint=P("shm_ablaq_basalt", 0.05, fabric="fur.astrakhan"), maedate_height=0.036),
        covers_hair=True,
    ))
    # Tier 6: Wide conical iron-and-crimson-urushi jingasa war-hat
    jg_dome = _spherical_cloth_dome(f"shm_{sex}_siru_jingasa_crown", p_urushi, f_brow=0.66, f_low=-0.06, ease=0.018, crown_lift=0.018)
    jg_brim = brim(f"shm_{sex}_siru_jingasa_brim", 0.66, 0.105, p_urushi, ease=0.020, rows=6, n=44, droop=0.028)
    _set_pbr([jg_dome, jg_brim], **pbr_urushi)
    entries.append(_compile(f"shm_{sex}_siru_lacquer_jingasa", "Crimson-Urushi & Iron Lake-Guard Jingasa War-Hat", "head", [jg_dome, jg_brim], covers_hair=True))

    # Tiers 7 & 8: Giant-gauge Gēdu-šu watered-steel kabuto
    entries.append(_compile(
        f"shm_{sex}_gedu_kabuto_kula", "Giant-Gauge Watered-Steel Gēdu-shu Kabuto w/ Notched-Blade Crest", "head",
        _build_kula_kabuto_helm(f"shm_{sex}_gedu_kabuto_kula", p_steel, p_urushi, p_gold, pbr_watered, pbr_urushi, has_nasal=True, maedate_height=0.058),
        covers_hair=True,
    ))

    # Tier 9 & 12: `-ko` Raw travertine-ecru wool hachimaki brow-band (`covers_hair=False`, ZERO crimson!)
    hb_9 = crown_band(f"shm_{sex}_ko_hachimaki_band", p_ko_ecru, 0.65, 0.78, ease=0.019, flare=0.003, rows=5, n=40)
    hb_ear = crown_band(f"shm_{sex}_ko_earband", p_ko_basalt, 0.56, 0.66, ease=0.017, flare=0.002, rows=4, n=40)
    entries.append(_compile(f"shm_{sex}_ko_hachimaki_hood", "Raw Ecru Wool Ordeal Hachimaki & Frost-Felt Brow-Band", "head", [hb_ear, hb_9], covers_hair=False))

    hb_12 = crown_band(f"shm_{sex}_gedu_ko_band", p_ko_ecru, 0.65, 0.79, ease=0.020, flare=0.004, rows=5, n=40)
    entries.append(_compile(f"shm_{sex}_gedu_ko_hachimaki", "Oversized Raw-Ecru Gēdu-ko Probationer Hachimaki", "head", [hb_12], covers_hair=False))

    # Tier 10: Nazāru-ko slate head-wrap w/ iron tally-tag (ZERO crimson!)
    nz_dome = _spherical_cloth_dome(f"shm_{sex}_nazaru_dome", p_ko_slate, bulge=0.008)
    nz_band = crown_band(f"shm_{sex}_nazaru_band", p_ko_basalt, 0.64, 0.76, ease=0.023, flare=0.005, rows=5, n=40)
    entries.append(_compile(f"shm_{sex}_nazaru_slate_wrap", "Charcoal-and-Indigo Nazāru Probationer Head-Cloth", "head", [nz_dome, nz_band], covers_hair=True))

    # Tier 11: Nitre mouth-cowl (`covers_hair=True`, `covers_face=True`, ZERO crimson!)
    nt_hood = hood(f"shm_{sex}_nitre_hood", p_ko_basalt, ease=0.028, ease_low=0.044, open_front=0.88, low=-0.28, high=0.98)
    nt_veil = _mouth_veil_overlay(f"shm_{sex}_nitre", p_ko_ecru)
    entries.append(_compile(f"shm_{sex}_nitre_mouth_cowl", "Ash-Grey Wool Hood & Dampened Linen Nitre-Dust Veil", "head", [nt_hood, nt_veil], covers_hair=True, covers_face=True))

    # Tiers 13–18: `-ra` Hearth-Commons headgear
    ra_cap = _spherical_cloth_dome(f"shm_{sex}_ra_zam_dome", p_ra_ablaq_haori, crown_lift=0.020, bulge=0.010)
    ra_br = crown_band(f"shm_{sex}_ra_zam_cuff", p_ra_apricot, 0.64, 0.77, ease=0.024, flare=0.006, rows=5, n=40)
    entries.append(_compile(f"shm_{sex}_ra_ablaq_cap", "Folded Basalt-and-Apricot Wool Amaro Townsman Cap", "head", [ra_cap, ra_br], covers_hair=True))

    rf_dome = _spherical_cloth_dome(f"shm_{sex}_ra_scarf_dome", p_ko_ecru, bulge=0.008)
    rf_twist = crown_band(f"shm_{sex}_ra_scarf_twist", P("shm_ra_madder_rust", 0.05, fabric=WOOL), 0.64, 0.78, ease=0.025, flare=0.007, rows=5, n=40)
    entries.append(_compile(f"shm_{sex}_ra_folded_headscarf", "Madder-Rust & Travertine Twisted Guild Kerchief", "head", [rf_dome, rf_twist], covers_hair=True))

    kw_hood = hood(f"shm_{sex}_kilim_wimple", p_ra_kilim, ease=0.028, ease_low=0.045, open_front=0.92, low=-0.26, high=0.98)
    entries.append(_compile(f"shm_{sex}_ra_kilim_wimple_cap", "Qirmiz-Wādī Geometric Kilim-Banded Wool Head-Shawl", "head", [kw_hood], covers_hair=True))

    sr_crown = _spherical_cloth_dome(f"shm_{sex}_sedge_crown", p_ra_sedge, f_brow=0.66, f_low=-0.05, ease=0.018, crown_lift=0.018)
    sr_brim = brim(f"shm_{sex}_sedge_brim", 0.66, 0.115, p_ra_sedge, ease=0.020, rows=6, n=44, droop=0.032)
    entries.append(_compile(f"shm_{sex}_siru_reed_rain_hat", "Woven Lake-Sedge & Pitch-Sealed Bargeman Kasa Hat", "head", [sr_crown, sr_brim], covers_hair=True))

    pp_dome = _spherical_cloth_dome(f"shm_{sex}_papakha_dome", p_ra_fleece, ease=0.024, crown_lift=0.021, bulge=0.018)
    pp_cuff = crown_band(f"shm_{sex}_papakha_cuff", p_ra_fleece, 0.63, 0.85, ease=0.029, flare=0.010, rows=6, n=42)
    _set_pbr([pp_dome, pp_cuff], fur="pelt", roughness=0.90)
    entries.append(_compile(f"shm_{sex}_yayla_fleece_papakha", "Shaggy Highland Sheep-Fleece Yayla Papakha Cap", "head", [pp_dome, pp_cuff], covers_hair=True))

    # Tiers 19–20: `-no` Wikala Outlanders
    no_tb = _spherical_cloth_dome(f"shm_{sex}_no_turban_dome", p_ra_indigo, bulge=0.012)
    no_wrap = crown_band(f"shm_{sex}_no_turban_wrap", p_no_saffron_tally, 0.63, 0.83, ease=0.030, flare=0.012, rows=6, n=42)
    a_h, b_h, up_h, bk_h, _, _, _, _, _, _ = head_landmarks_exact()
    p_front_tb = _nearest_pt(no_wrap.P.reshape(-1, 3), a_h + (b_h - a_h) * 0.72 - bk_h * 0.14)
    lead_pin = rosette(f"shm_{sex}_no_babu_pin", p_front_tb - bk_h * 0.004, -bk_h, up_h, 0.016, p_babu_lead, n=10, thick=0.008, rigid_joint="Head")
    _set_pbr(lead_pin, metallic=0.78, roughness=0.42)
    entries.append(_compile(f"shm_{sex}_no_merchant_turban", "Saffron-and-Indigo Outlander Turban w/ Lead Bābu Seal", "head", [no_tb, no_wrap, lead_pin], covers_hair=True))

    nd_crown = _spherical_cloth_dome(f"shm_{sex}_drover_crown", p_ko_basalt, f_brow=0.66, f_low=-0.06, crown_lift=0.019)
    nd_brim = brim(f"shm_{sex}_drover_brim", 0.66, 0.095, p_ko_basalt, ease=0.020, rows=5, n=42, droop=0.016)
    nd_rib = crown_band(f"shm_{sex}_drover_saffron_band", p_no_saffron_tally, 0.66, 0.75, ease=0.023, flare=0.004, rows=4, n=42)
    entries.append(_compile(f"shm_{sex}_no_drover_felt_hat", "Pack-Trail Felt Hat w/ Saffron -no Gate-Ribbon", "head", [nd_crown, nd_brim, nd_rib], covers_hair=True))

    # Heroes 21 & 22 Flagship 1K-PBR Helms
    entries.append(_compile(
        f"shm_{sex}_hero_amir_helm", "Supreme Marshal Watered-Steel & Gold-Kattu Kula-Kabuto", "head",
        _build_kula_kabuto_helm(f"shm_{sex}_hero_amir_helm", p_steel, p_urushi, p_gold, pbr_watered, pbr_urushi, turban_wrap_paint=p_ablaq_silk, has_nasal=True, maedate_height=0.060),
        covers_hair=True,
    ))
    entries.append(_compile(
        f"shm_{sex}_hero_ordeal_helm", "Frost-Patinated Steel Trial-Master Kabuto w/ Iron Mempo", "head",
        _build_kula_kabuto_helm(f"shm_{sex}_hero_ordeal_helm", p_steel, p_urushi, p_gold, pbr_watered, pbr_urushi, has_mempo=True, mempo_paint=p_dark_steel, maedate_height=0.054),
        covers_hair=True, covers_face=True,
    ))

    # -------------------------------------------------------------------------------------------------------
    # TORSO (22 bespoke `shm_{s}_*` torso pieces — 1 per tier, with `arms=4` on Tier 8!)
    # -------------------------------------------------------------------------------------------------------
    torso_hosts: Dict[str, Any] = {}

    # T1: `amir_jinbaori_khalat`
    t1_pts, torso_hosts["t1"] = _torso_surcoat_kit(
        f"shm_{sex}_amir_jinbaori_khalat", p_ablaq_silk, p_gold, p_tiraz_crimson, p_gold,
        z_bot=core.KNEE - 0.035, flare=0.066, shawl_paint=p_urushi, sash_paint=p_tiraz_crimson,
        buckle_paint=p_gold, sode_paint=p_urushi, chest_boss_paint=p_steel,
        trunk_pbr=pbr_ablaq_silk, sleeve_pbr=pbr_tiraz, shawl_pbr=pbr_urushi, sash_pbr=pbr_tiraz, sode_pbr=pbr_urushi,
    )
    entries.append(_compile(f"shm_{sex}_amir_jinbaori_khalat", "Ablaq Brocade Jinbaori over Crimson -shu Tiraz Khalat & Chahar-Aina", "torso", t1_pts))

    # T2: `qubba_kozane_coat`
    p_shrine_ivory = P("shm_ablaq_ivory", 0.04, [B("bottom", 0.0, 0.16, "shm_spiral_pos", "shm_kattu_gold", "shm_ablaq_ivory", 0.20)], fabric="cloth.silk")
    t2_pts, torso_hosts["t2"] = _kozane_cuirass_kit(
        f"shm_{sex}_qubba_kozane_coat", p_urushi, p_shrine_ivory, p_gold, pbr_urushi,
        sleeve_pbr=pbr_tiraz, sode_paint=p_urushi, sash_paint=p_tiraz_crimson, sash_pbr=pbr_tiraz,
    )
    entries.append(_compile(f"shm_{sex}_qubba_kozane_coat", "Crimson Urushi Kozane Cuirass over Shrine Khalat w/ +1 Spiral Pectoral", "torso", t2_pts))

    # T3: `doriyan_mourning_lamellar` (Soot-blackened impactite mourning lamellar + `-1` silver spirals + narrow crimson `-šu` bar!)
    t3_pts, torso_hosts["t3"] = _kozane_cuirass_kit(
        f"shm_{sex}_doriyan_mourning_lamellar", p_impactite, P("shm_ablaq_basalt", 0.05, [B("bottom", 0.0, 0.14, "shm_spiral_neg", "shm_mourning_silver", "shm_ablaq_basalt", 0.18)], fabric=WOOL),
        p_mourning_silver, pbr_doriyan, sode_paint=p_impactite, sash_paint=p_tiraz_crimson, sash_pbr=pbr_tiraz, chahar_aina=False,
    )
    entries.append(_compile(f"shm_{sex}_doriyan_mourning_lamellar", "Soot-Blackened Impactite Mourning Lamellar w/ -1 Silver Spirals & -shu Bar", "torso", t3_pts))

    # T4: `shumari_mail_kozane_vest`
    p_mail_steel = P("shm_watered_steel", 0.04, fabric="armor.mail.hamata")
    t4_pts, torso_hosts["t4"] = _kozane_cuirass_kit(
        f"shm_{sex}_shumari_mail_kozane_vest", p_mail_steel, p_tiraz_crimson, p_gold,
        {"metallic": 0.88, "roughness": 0.34, "pattern": "shumari/shamshir-watered-steel", "pat_albedo_mix": 0.42},
        sleeve_pbr=pbr_tiraz, sode_paint=p_urushi, sash_paint=p_tiraz_crimson, sash_pbr=pbr_tiraz,
    )
    entries.append(_compile(f"shm_{sex}_shumari_mail_kozane_vest", "Zirah-Baktar Crucible Mail-and-Plate Vest w/ Urushi Sode", "torso", t4_pts))

    # T5: `faris_kazaghand_surcoat`
    p_kazaghand = P("shm_urushi_crimson", 0.04, [
        B("bottom", 0.0, 0.14, "shumari_sumaru_tiraz", "shm_kattu_gold", "shm_urushi_deep", 0.20),
    ], fabric="cloth.quilted.diamond")
    t5_pts, torso_hosts["t5"] = _torso_surcoat_kit(
        f"shm_{sex}_faris_kazaghand_surcoat", p_kazaghand, p_gold, p_tiraz_crimson, p_rawhide,
        z_bot=core.CROTCH - 0.09, flare=0.056, shawl_paint=p_rawhide, sash_paint=p_rawhide, buckle_paint=p_gold,
        trunk_pbr={"relief": "quilted_kazaghand", "roughness": 0.56}, sleeve_pbr=pbr_tiraz,
    )
    entries.append(_compile(f"shm_{sex}_faris_kazaghand_surcoat", "Quilted Crimson-and-Ochre Faris Kazaghand Brigandine", "torso", t5_pts))

    # T6: `siru_scale_brigandine`
    p_siru_scale = P("shm_watered_steel", 0.04, fabric="armor.scale.squamata")
    t6_pts, torso_hosts["t6"] = _torso_surcoat_kit(
        f"shm_{sex}_siru_scale_brigandine", p_siru_scale, p_urushi, p_tiraz_crimson, p_oxhide,
        z_bot=core.WAIST - 0.052, flare=0.025, shawl_paint=p_urushi, sash_paint=p_tiraz_crimson, buckle_paint=p_gold,
        trunk_pbr={"metallic": 0.86, "roughness": 0.34, "pattern": "shumari/shamshir-watered-steel", "pat_albedo_mix": 0.45},
        sleeve_pbr=pbr_tiraz, shawl_pbr=pbr_urushi, sash_pbr=pbr_tiraz,
    )
    entries.append(_compile(f"shm_{sex}_siru_scale_brigandine", "Nickel-Steel & Oiled-Leather Shīru-Yāmu Scale Brigandine", "torso", t6_pts))

    # T7: `gedu_kozane_cuirass_2a` (`arms: 2`)
    t7_pts, torso_hosts["t7"] = _kozane_cuirass_kit(
        f"shm_{sex}_gedu_kozane_cuirass_2a", p_urushi, p_ablaq_silk, p_gold, pbr_urushi,
        sleeve_pbr=pbr_ablaq_silk, sode_paint=p_urushi, sash_paint=p_tiraz_crimson, sash_pbr=pbr_tiraz, arms=2,
    )
    entries.append(_compile(f"shm_{sex}_gedu_kozane_cuirass_2a", "Gēdu-shu Giant Crimson-Urushi & Basalt Kozane Cuirass (2-Arm)", "torso", t7_pts, arms=2))

    # T8: `gedu_kozane_cuirass_4a` (`arms: 4` -> emits `.sleeves2.glb` + `.sleeves2.gshapes.bin`!)
    t8_pts, torso_hosts["t8"] = _kozane_cuirass_kit(
        f"shm_{sex}_gedu_kozane_cuirass_4a", p_urushi, p_tiraz_crimson, p_gold, pbr_urushi,
        sleeve_pbr=pbr_tiraz, sode_paint=p_urushi, sash_paint=p_ablaq_silk, sash_pbr=pbr_ablaq_silk, arms=4,
    )
    entries.append(_compile(f"shm_{sex}_gedu_kozane_cuirass_4a", "Gēdu-shu Four-Armed Giant Urushi-and-Brass Mirror Cuirass (4-Arm)", "torso", t8_pts, arms=4))

    # T9: `ko_ordeal_mino_coat` (`-ko` STRICT ZERO CRIMSON!)
    t9_pts, torso_hosts["t9"] = _torso_surcoat_kit(
        f"shm_{sex}_ko_ordeal_mino_coat", p_ko_ecru, p_ko_basalt, p_ko_ecru, p_rawhide,
        z_bot=core.KNEE - 0.040, flare=0.060, shawl_paint=p_ko_oat, buckle_paint=p_pig_iron,
        shawl_pbr={"fur": "trim", "roughness": 0.90},
    )
    entries.append(_compile(f"shm_{sex}_ko_ordeal_mino_coat", "Undyed Sheep-Felt Ordeal Tunic & Highland Reed Mino Capelet", "torso", t9_pts))

    # T10: `nazaru_padded_jerkin` (`-ko` STRICT ZERO CRIMSON!)
    t10_pts, torso_hosts["t10"] = _torso_surcoat_kit(
        f"shm_{sex}_nazaru_padded_jerkin", P("shm_ko_basalt", 0.05, fabric="cloth.quilted.diamond"), p_ko_slate, p_ko_slate, p_rawhide,
        z_bot=core.WAIST - 0.054, flare=0.022, shawl_paint=p_rawhide, buckle_paint=p_pig_iron,
        trunk_pbr={"relief": "quilted_kazaghand", "disable_auto_band_metal": True, "metallic": 0.0, "roughness": 0.78},
    )
    entries.append(_compile(f"shm_{sex}_nazaru_padded_jerkin", "Re-Dyed Basalt-Grey Quilted Nazāru Sapper Jerkin", "torso", t10_pts))

    # T11: `nitre_leather_apron_tunic` (`-ko` STRICT ZERO CRIMSON!)
    t11_pts, torso_hosts["t11"] = _torso_surcoat_kit(
        f"shm_{sex}_nitre_leather_apron_tunic", p_rawhide, p_ko_basalt, p_ko_basalt, p_oxhide,
        z_bot=core.KNEE - 0.045, flare=0.052, shawl_paint=p_ko_ash, sash_paint=p_oxhide, buckle_paint=p_pig_iron,
    )
    entries.append(_compile(f"shm_{sex}_nitre_leather_apron_tunic", "Salt-Crusted Rawhide Chest-Apron over Soot-Wool Nitre Smock", "torso", t11_pts))

    # T12: `gedu_ko_felt_coat_2a` (`-ko` Giant Cadet, STRICT ZERO CRIMSON!)
    t12_pts, torso_hosts["t12"] = _torso_surcoat_kit(
        f"shm_{sex}_gedu_ko_felt_coat_2a", p_ko_ecru, p_ko_basalt, p_ko_basalt, p_rawhide,
        z_bot=core.KNEE - 0.038, flare=0.062, shawl_paint=p_ko_basalt, chest_boss_paint=p_pig_iron, buckle_paint=p_pig_iron,
    )
    entries.append(_compile(f"shm_{sex}_gedu_ko_felt_coat_2a", "Undyed Grey-Wool Gēdu-ko Giant Ordeal Coat w/ Iron Plaque", "torso", t12_pts))

    # T13: `ra_amaro_khalat_haori` (`-ra` Hearth-Commons)
    t13_pts, torso_hosts["t13"] = _torso_surcoat_kit(
        f"shm_{sex}_ra_amaro_khalat_haori", p_ra_apricot, p_ra_ablaq_haori, p_ra_indigo, p_oxhide,
        z_bot=core.KNEE - 0.038, flare=0.060, shawl_paint=p_ra_ablaq_haori, chest_boss_paint=p_copper, buckle_paint=p_copper,
    )
    entries.append(_compile(f"shm_{sex}_ra_amaro_khalat_haori", "Apricot-Ochre & Indigo Khalat under Ablaq-Striped Guild Haori", "torso", t13_pts))

    # T14: `ra_distiller_apron_tunic`
    t14_pts, torso_hosts["t14"] = _torso_surcoat_kit(
        f"shm_{sex}_ra_distiller_apron_tunic", p_rawhide, p_ra_indigo, p_ra_indigo, p_oxhide,
        z_bot=core.KNEE - 0.042, flare=0.052, shawl_paint=p_ra_apricot, sash_paint=p_oxhide, buckle_paint=p_copper,
    )
    entries.append(_compile(f"shm_{sex}_ra_distiller_apron_tunic", "Copper-Riveted Cellarman Apron over Indigo-Slate Distiller Tunic", "torso", t14_pts))

    # T15: `ra_mason_vest_smock`
    t15_pts, torso_hosts["t15"] = _torso_surcoat_kit(
        f"shm_{sex}_ra_mason_vest_smock", p_ra_ecru_canvas, p_ko_basalt, p_ra_ecru_canvas, p_rawhide,
        z_bot=core.WAIST - 0.052, flare=0.024, shawl_paint=p_rawhide, sash_paint=p_ko_basalt, buckle_paint=p_copper,
    )
    entries.append(_compile(f"shm_{sex}_ra_mason_vest_smock", "Travertine-Ecru Mason Smock & Padded Basalt Stone-Carrier Haramaki", "torso", t15_pts))

    # T16: `ra_kilim_wrap_coat`
    t16_pts, torso_hosts["t16"] = _torso_surcoat_kit(
        f"shm_{sex}_ra_kilim_wrap_coat", p_ra_kilim, p_ra_indigo, p_ra_apricot, p_ra_indigo,
        z_bot=core.KNEE - 0.036, flare=0.065, shawl_paint=p_ra_kilim, buckle_paint=p_copper,
    )
    entries.append(_compile(f"shm_{sex}_ra_kilim_wrap_coat", "Qirmiz-Wādī Rust-Madder, Ochre & Indigo Geometric Kilim Coat", "torso", t16_pts))

    # T17: `siru_oiled_smock`
    t17_pts, torso_hosts["t17"] = _torso_surcoat_kit(
        f"shm_{sex}_siru_oiled_smock", p_ra_oiled_slate, p_ra_sedge, p_ra_oiled_slate, p_rawhide,
        z_bot=core.CROTCH - 0.08, flare=0.048, shawl_paint=p_ra_sedge, buckle_paint=p_pig_iron,
    )
    entries.append(_compile(f"shm_{sex}_siru_oiled_smock", "Greased-Wool Slate-Blue Shīru-Yāmu Bargeman Smock", "torso", t17_pts))

    # T18: `yayla_kepenek_mantle`
    t18_pts, torso_hosts["t18"] = _torso_surcoat_kit(
        f"shm_{sex}_yayla_kepenek_mantle", p_ko_ecru, P("shm_ra_madder_rust", 0.05, fabric=WOOL), P("shm_ra_madder_rust", 0.05, fabric=WOOL), p_rawhide,
        z_bot=core.KNEE - 0.032, flare=0.072, shawl_paint=p_ra_fleece, buckle_paint=p_pig_iron,
        shawl_pbr={"fur": "pelt", "roughness": 0.90},
    )
    entries.append(_compile(f"shm_{sex}_yayla_kepenek_mantle", "Stiffened Felt Yayla Kepenek Shepherd Mantle over Madder-Rust Tunic", "torso", t18_pts))

    # T19: `no_wikala_kaftan` (Mandatory diagonal `#DF9E26` saffron-travertine `-no` customs-tally sash & lead Bābu seal!)
    t19_pts, torso_hosts["t19"] = _torso_surcoat_kit(
        f"shm_{sex}_no_wikala_kaftan", p_no_kaftan, p_ra_indigo, p_no_kaftan, p_oxhide,
        z_bot=core.KNEE - 0.036, flare=0.062, sash_paint=p_no_saffron_tally, chest_boss_paint=p_babu_lead, buckle_paint=p_babu_lead,
    )
    entries.append(_compile(f"shm_{sex}_no_wikala_kaftan", "Greenstep Trade Kaftan w/ Mandatory Saffron -no Customs-Tally Sash", "torso", t19_pts))

    # T20: `no_drover_quilted_vest` (Mandatory diagonal `#DF9E26` saffron-travertine `-no` customs-tally sash!)
    t20_pts, torso_hosts["t20"] = _torso_surcoat_kit(
        f"shm_{sex}_no_drover_quilted_vest", P("shm_no_olive", 0.05, fabric="cloth.quilted.diamond"), p_rawhide, p_ko_oat, p_rawhide,
        z_bot=core.WAIST - 0.052, flare=0.026, sash_paint=p_no_saffron_tally, chest_boss_paint=p_babu_lead, buckle_paint=p_babu_lead,
        trunk_pbr={"relief": "quilted_kazaghand", "roughness": 0.72},
    )
    entries.append(_compile(f"shm_{sex}_no_drover_quilted_vest", "Quilted Trail Coat Crossed by Saffron -no Customs-Tally Sash", "torso", t20_pts))

    # T21: `hero_amir_panoply` (Flagship Supreme Marshal)
    t21_pts, torso_hosts["t21"] = _kozane_cuirass_kit(
        f"shm_{sex}_hero_amir_panoply", p_urushi, p_ablaq_silk, p_gold, pbr_urushi,
        sleeve_pbr=pbr_ablaq_silk, sode_paint=p_urushi, sash_paint=p_tiraz_crimson, sash_pbr=pbr_tiraz, chahar_aina=True,
    )
    entries.append(_compile(f"shm_{sex}_hero_amir_panoply", "Supreme Marshal Urushi Kozane & Brass Chahar-Aina over Ablaq Jinbaori", "torso", t21_pts))

    # T22: `hero_ordeal_panoply` (Flagship S6 Trial-Master: white highland wolf/sheep pelt + ablaq lamellar + crimson `-šu` Trial-Master sash)
    t22_pts, torso_hosts["t22"] = _kozane_cuirass_kit(
        f"shm_{sex}_hero_ordeal_panoply", p_ablaq_silk, p_tiraz_crimson, p_gold,
        {"relief": "kozane_lacquer", "lacquer": True, "roughness": 0.24, "pattern": "shumari/ablaq-mamluk-silk", "pat_albedo_mix": 0.58},
        sleeve_pbr=pbr_tiraz, sode_paint=p_urushi, sash_paint=p_tiraz_crimson, sash_pbr=pbr_tiraz, chahar_aina=True,
    )
    pelt_yoke = _proud_shawl(f"shm_{sex}_hero_ordeal_pelt", 0.120, p_ra_fleece, torso_hosts["t22"], drop=0.100, clearance=0.0115)
    _set_pbr(pelt_yoke, fur="pelt", roughness=0.86)
    t22_pts.append(pelt_yoke)
    torso_hosts["t22"].append(pelt_yoke)
    entries.append(_compile(f"shm_{sex}_hero_ordeal_panoply", "White Highland Pelt & Ablaq Lamellar Coat w/ Crimson -shu Trial-Master Sash", "torso", t22_pts))

    # -------------------------------------------------------------------------------------------------------
    # GLOVES / BRACERS / CUFFS (17 unique `shm_{s}_*` gloves pieces across all 22 tiers)
    # -------------------------------------------------------------------------------------------------------
    entries.append(_compile(f"shm_{sex}_amir_kote_vambraces", "Fluted Watered-Steel & Gold-Damascene Kote Vambraces", "gloves",
                            _shm_armored_gauntlets(f"shm_{sex}_amir_kote_vambraces", p_steel, p_oxhide, knuckle_paint=p_gold, pbr=pbr_watered)))
    entries.append(_compile(f"shm_{sex}_qubba_urushi_bracers", "Crimson-Urushi Splint Shrine-Warden Bracers", "gloves",
                            _shm_cuff_bracers(f"shm_{sex}_qubba_urushi_bracers", p_urushi, pbr=pbr_urushi)))
    entries.append(_compile(f"shm_{sex}_doriyan_mourning_bracers", "Impactite-Black & Silver Mourning-Spiral Vambraces", "gloves",
                            _shm_armored_gauntlets(f"shm_{sex}_doriyan_mourning_bracers", p_impactite, p_oxhide, knuckle_paint=p_mourning_silver, pbr=pbr_doriyan)))
    entries.append(_compile(f"shm_{sex}_faris_yugake_gloves", "Suede-and-Urushi Mule-Archer Yugake Shooting Gloves", "gloves",
                            _shm_armored_gauntlets(f"shm_{sex}_faris_yugake_gloves", p_urushi, p_rawhide, knuckle_paint=p_gold, pbr=pbr_urushi)))
    entries.append(_compile(f"shm_{sex}_siru_oiled_bracers", "Oiled-Leather & Nickel-Stud Boarding Wrist-Guards", "gloves",
                            _shm_cuff_bracers(f"shm_{sex}_siru_oiled_bracers", p_oxhide, pbr={"roughness": 0.48})))
    entries.append(_compile(f"shm_{sex}_gedu_shu_vambraces", "Giant-Gauge Crimson Urushi & Brass -shu Vambraces", "gloves",
                            _shm_armored_gauntlets(f"shm_{sex}_gedu_shu_vambraces", p_urushi, p_oxhide, knuckle_paint=p_gold, pbr=pbr_urushi)))
    # `-ko` strict zero-crimson wraps/mitts
    entries.append(_compile(f"shm_{sex}_ko_hemp_wrist_wraps", "Raw Hemp & Sheep-Felt Ordeal Climb Wrist-Wraps", "gloves",
                            _shm_cuff_bracers(f"shm_{sex}_ko_hemp_wrist_wraps", p_ko_ecru)))
    entries.append(_compile(f"shm_{sex}_nazaru_quarry_mitts", "Heavy Rawhide Basalt-Quarry Sapper Work Mitts", "gloves",
                            _shm_armored_gauntlets(f"shm_{sex}_nazaru_quarry_mitts", p_rawhide, p_rawhide)))
    entries.append(_compile(f"shm_{sex}_nitre_ash_gloves", "Salt-Cured Leather Nitre-Kiln Handling Gauntlets", "gloves",
                            _shm_armored_gauntlets(f"shm_{sex}_nitre_ash_gloves", p_ko_ash, p_oxhide)))
    entries.append(_compile(f"shm_{sex}_gedu_ko_rawhide_cuffs", "Bound Rawhide Gēdu-ko Giant Probationer Cuffs", "gloves",
                            _shm_cuff_bracers(f"shm_{sex}_gedu_ko_rawhide_cuffs", p_rawhide)))
    # `-ra` Hearth-Commons cuffs
    entries.append(_compile(f"shm_{sex}_ra_ablaq_guild_cuffs", "Ablaq-Trimmed Wool Amaro Guild Wrist-Cuffs", "gloves",
                            _shm_cuff_bracers(f"shm_{sex}_ra_ablaq_guild_cuffs", p_ra_ablaq_haori)))
    entries.append(_compile(f"shm_{sex}_ra_distiller_cuffs", "Copper-Riveted Leather Alembic Cellarman Cuffs", "gloves",
                            _shm_cuff_bracers(f"shm_{sex}_ra_distiller_cuffs", p_rawhide)))
    entries.append(_compile(f"shm_{sex}_ra_mason_wrist_guards", "Stiffened Oxhide Stone-Dresser Wrist-Guards", "gloves",
                            _shm_cuff_bracers(f"shm_{sex}_ra_mason_wrist_guards", p_oxhide)))
    entries.append(_compile(f"shm_{sex}_ra_kilim_weaver_cuffs", "Woven Qirmiz-Wādī Geometric Kilim Wrist-Bands", "gloves",
                            _shm_cuff_bracers(f"shm_{sex}_ra_kilim_weaver_cuffs", p_ra_kilim)))
    # `-no` Wikala cuffs
    entries.append(_compile(f"shm_{sex}_no_saffron_tally_cuffs", "Saffron-Banded Wikala Outlander Customs Cuffs", "gloves",
                            _shm_cuff_bracers(f"shm_{sex}_no_saffron_tally_cuffs", p_no_saffron_tally)))
    # Heroes 21 & 22
    entries.append(_compile(f"shm_{sex}_hero_amir_gold_kote", "Gilded Breath-Thorn & Watered-Steel Marshal Kote", "gloves",
                            _shm_armored_gauntlets(f"shm_{sex}_hero_amir_gold_kote", p_urushi, p_steel, knuckle_paint=p_gold, pbr=pbr_watered)))
    entries.append(_compile(f"shm_{sex}_hero_ordeal_frost_gauntlets", "Frost-Steel & Highland-Fleece Trial-Master Gauntlets", "gloves",
                            _shm_armored_gauntlets(f"shm_{sex}_hero_ordeal_frost_gauntlets", p_steel, p_oxhide, knuckle_paint=p_gold, pbr=pbr_watered)))

    # -------------------------------------------------------------------------------------------------------
    # LEGS (14 unique `shm_{s}_*` legs pieces — pleated *hakama*-*shalwar* & highland trousers)
    # -------------------------------------------------------------------------------------------------------
    p_amir_hakama = P("shm_ablaq_basalt", 0.04, [B("bottom", 0.0, 0.14, "shm_kattu_frieze", "shm_kattu_gold", "shm_ablaq_basalt", 0.18)], fabric=WOOL)
    entries.append(_compile(f"shm_{sex}_amir_hakama_shalwar", "Pleated Basalt-Wool Hakama-Shalwar w/ Gold Kattu Hem-Rail", "legs",
                            _shm_hakama_or_shalwar(f"shm_{sex}_amir_hakama_shalwar", p_amir_hakama, pleated=True, bag=0.020), legged=True))

    entries.append(_compile(f"shm_{sex}_qubba_pleated_hakama", "Crisp Travertine-Ivory & Basalt Striped Shrine Hakama", "legs",
                            _shm_hakama_or_shalwar(f"shm_{sex}_qubba_pleated_hakama", p_ra_ablaq_haori, pleated=True, bag=0.022), legged=True))

    entries.append(_compile(f"shm_{sex}_doriyan_scarp_hakama", "Charcoal Wool Mourning Hakama w/ Silver Spiral Hem", "legs",
                            _shm_hakama_or_shalwar(f"shm_{sex}_doriyan_scarp_hakama", P("shm_impactite_black", 0.05, [B("bottom", 0.0, 0.12, "shm_spiral_neg", "shm_mourning_silver", "shm_impactite_black", 0.18)], fabric=WOOL), pleated=True, bag=0.018, pbr={"silver_trim": True}), legged=True))

    entries.append(_compile(f"shm_{sex}_faris_riding_shalwar", "Suede-Reinforced Crimson-Bordered Saddle Shalwar", "legs",
                            _shm_hakama_or_shalwar(f"shm_{sex}_faris_riding_shalwar", P("shm_rawhide", 0.05, [B("bottom", 0.0, 0.12, "shumari_sumaru_tiraz", "shm_kattu_gold", "shm_urushi_crimson", 0.18)], fabric="leather.buckskin"), pleated=False), legged=True))

    entries.append(_compile(f"shm_{sex}_siru_shu_deck_hakama", "Oiled-Wool Lake-Guard Cropped Hakama Breeches", "legs",
                            _shm_hakama_or_shalwar(f"shm_{sex}_siru_shu_deck_hakama", P("shm_ra_indigo", 0.04, [B("bottom", 0.0, 0.12, "shumari_sumaru_tiraz", "shm_kattu_gold", "shm_urushi_crimson", 0.18)], fabric="cloth.canvas.oiled"), pleated=True, bag=0.016), legged=True))

    entries.append(_compile(f"shm_{sex}_gedu_hakama_braccae", "Heavy Pleated Basalt-Wool Gēdu-shu Giant Hakama", "legs",
                            _shm_hakama_or_shalwar(f"shm_{sex}_gedu_hakama_braccae", p_amir_hakama, pleated=True, bag=0.022), legged=True))

    # `-ko` & work trousers (STRICT ZERO CRIMSON!)
    entries.append(_compile(f"shm_{sex}_ko_bound_snow_trousers", "Slate-Grey Wool Trousers Cross-Gartered in Raw Hemp Kyahan", "legs",
                            _shm_hakama_or_shalwar(f"shm_{sex}_ko_bound_snow_trousers", p_ko_basalt, pleated=False), legged=True))

    entries.append(_compile(f"shm_{sex}_gedu_ko_trousers", "Plain Charcoal-Wool Gēdu-ko Giant Probationer Trousers", "legs",
                            _shm_hakama_or_shalwar(f"shm_{sex}_gedu_ko_trousers", p_ko_basalt, pleated=True, bag=0.016), legged=True))

    # `-ra` & `-no` legs
    entries.append(_compile(f"shm_{sex}_ra_canyon_shalwar", "Full-Cut Dark Slate & Ablaq-Hemmed Canyon Shalwar", "legs",
                            _shm_hakama_or_shalwar(f"shm_{sex}_ra_canyon_shalwar", p_ra_indigo, pleated=True, bag=0.016), legged=True))

    entries.append(_compile(f"shm_{sex}_ra_kilim_shalwar", "Indigo Wool Shalwar w/ Qirmiz-Wādī Geometric Ankle-Cuffs", "legs",
                            _shm_hakama_or_shalwar(f"shm_{sex}_ra_kilim_shalwar", P("shm_ra_indigo", 0.05, [B("bottom", 0.0, 0.16, "shm_qirmiz_kilim", "shm_ra_apricot", "shm_ra_madder_rust", 0.18)], fabric=WOOL), pleated=True, bag=0.017), legged=True))

    entries.append(_compile(f"shm_{sex}_siru_deck_leggings", "Water-Repellent Oiled-Wool Bargeman Deck Breeches", "legs",
                            _shm_hakama_or_shalwar(f"shm_{sex}_siru_deck_leggings", p_ra_oiled_slate, pleated=False), legged=True))

    entries.append(_compile(f"shm_{sex}_no_caravan_shalwar", "Indigo Outlander Caravan Shalwar w/ Saffron Gate-Stripe", "legs",
                            _shm_hakama_or_shalwar(f"shm_{sex}_no_caravan_shalwar", P("shm_ra_indigo", 0.05, [B("bottom", 0.0, 0.12, "shm_babu_tally", "shm_no_saffron", "shm_ra_indigo", 0.18)], fabric=WOOL), pleated=False), legged=True))

    # Heroes 21 & 22
    entries.append(_compile(f"shm_{sex}_hero_amir_hakama", "Royal Ablaq Silk-and-Wool Pleated Marshal Hakama", "legs",
                            _shm_hakama_or_shalwar(f"shm_{sex}_hero_amir_hakama", p_ablaq_silk, pleated=True, bag=0.024, pbr=pbr_ablaq_silk), legged=True))

    entries.append(_compile(f"shm_{sex}_hero_ordeal_hakama", "Snow-Armored Travertine & Basalt Pleated Trial-Master Hakama", "legs",
                            _shm_hakama_or_shalwar(f"shm_{sex}_hero_ordeal_hakama", p_ra_ablaq_haori, pleated=True, bag=0.022), legged=True))

    # -------------------------------------------------------------------------------------------------------
    # FEET (10 unique `shm_{s}_*` footwear pieces across all 22 tiers)
    # -------------------------------------------------------------------------------------------------------
    entries.append(_compile(f"shm_{sex}_amir_urushi_riding_boots", "Mamluk-Steppe Black Leather Riding Boots w/ Crimson Urushi Cuff", "feet",
                            _shm_boots(f"shm_{sex}_amir_urushi_riding_boots", p_oxhide, p_oxhide, cuff_paint=p_urushi, top=0.40, pbr={"roughness": 0.36})))

    entries.append(_compile(f"shm_{sex}_shumari_brigandine_greaves", "Fluted Steel-Splint Suneate Greaves over Dark Khuff Boots", "feet",
                            _shm_boots(f"shm_{sex}_shumari_brigandine_greaves", p_oxhide, p_steel, cuff_paint=p_urushi, top=0.44, pbr=pbr_watered)))

    # Shared between Tier 3 (`-šu`) and Tier 9 (`-ko`) -> strictly zero crimson so `-ko` stays 100% crimson-free!
    entries.append(_compile(f"shm_{sex}_shumari_crampon_boots", "Iron-Cleated Rawhide Gorge & Urudīru Ice-Step Crampon Boots", "feet",
                            _shm_boots(f"shm_{sex}_shumari_crampon_boots", p_pig_iron, p_oxhide, cuff_paint=p_rawhide, top=0.36)))

    entries.append(_compile(f"shm_{sex}_siru_reed_deck_boots", "Pitch-Sealed Calf-High Shīru-Yāmu Lake Deck Boots", "feet",
                            _shm_boots(f"shm_{sex}_siru_reed_deck_boots", p_oxhide, p_ra_oiled_slate, cuff_paint=p_rawhide, top=0.38)))

    entries.append(_compile(f"shm_{sex}_gedu_iron_shod_boots", "Hobnailed Gēdu-shu Giant Mamluk March-Boots w/ Steel Shin-Splints", "feet",
                            _shm_boots(f"shm_{sex}_gedu_iron_shod_boots", p_pig_iron, p_steel, cuff_paint=p_urushi, top=0.44, pbr=pbr_watered)))

    entries.append(_compile(f"shm_{sex}_gedu_ko_climb_boots", "Heavy Rawhide-and-Iron Gēdu-ko Giant Climbing Boots", "feet",
                            _shm_boots(f"shm_{sex}_gedu_ko_climb_boots", p_pig_iron, p_rawhide, cuff_paint=p_ko_basalt, top=0.38)))

    entries.append(_compile(f"shm_{sex}_shumari_work_ankle_boots", "Thick-Soled Mountain Mule-Hide Quarry & Trail Work Boots", "feet",
                            _shm_boots(f"shm_{sex}_shumari_work_ankle_boots", p_oxhide, p_rawhide, cuff_paint=p_ko_basalt, top=0.30)))

    entries.append(_compile(f"shm_{sex}_ra_town_khuff_shoes", "Oiled Oxhide Canyon-Bench Town Khuff Boots", "feet",
                            _shm_boots(f"shm_{sex}_ra_town_khuff_shoes", p_oxhide, p_oxhide, cuff_paint=p_ra_apricot, top=0.28)))

    entries.append(_compile(f"shm_{sex}_hero_amir_war_boots", "Crimson-Urushi & Gilt-Steel Marshal Suneate War-Boots", "feet",
                            _shm_boots(f"shm_{sex}_hero_amir_war_boots", p_gold, p_urushi, cuff_paint=p_gold, top=0.45, pbr=pbr_urushi)))

    entries.append(_compile(f"shm_{sex}_hero_ordeal_crampon_boots", "Frost-Steel & Wolf-Pelt Trial-Master Crampon War-Boots", "feet",
                            _shm_boots(f"shm_{sex}_hero_ordeal_crampon_boots", p_steel, p_steel, cuff_paint=p_ra_fleece, top=0.44, pbr=pbr_watered)))

    # -------------------------------------------------------------------------------------------------------
    # BACK (22 bespoke `shm_{s}_*` dorsal packs, sashimono standards, quivers & guild rigs on `Spine2`!)
    # Every rigid dorsal pack / sashimono socket includes `_dorsal_pad` (`+12mm` inner, `>= +54mm` outer)!
    # -------------------------------------------------------------------------------------------------------
    def _compile_back_sashimono(gid: str, label: str, pad_p: dict, pole_p: dict, flag_p: dict, flag_pbr: dict, host_key: str, twin: bool = False, extra_quiver: bool = False) -> None:
        pads, mnt = _dorsal_pad(gid, pad_p, host_torso=torso_hosts[host_key])
        b_pts = _sashimono_banner_parts(gid, mnt, pole_p, flag_p, flag_pbr, twin=twin)
        if extra_quiver:
            qv, _ = _dorsal_box(f"{gid}_quiver", mnt, dz=-0.02, dx=0.075, width=0.085, height=0.32, depth=0.075, paint=p_urushi)
            _set_pbr(qv, **pbr_urushi)
            fletch = horn(f"{gid}_arrows", [mnt + np.array([0.075, 0.04, 0.14]), mnt + np.array([0.095, 0.05, 0.24])], 0.032, 0.038, p_gold, n=10, rows=4, rigid_joint="Spine2")
            b_pts.extend(_lock_dorsal([qv, fletch]))
        entries.append(_compile(gid, label, "back", [*pads, *b_pts]))

    def _compile_back_pack(gid: str, label: str, pad_p: dict, box_p: dict, roll_p: dict, host_key: str, box_sz: Tuple[float, float, float] = (0.21, 0.26, 0.11), fur_roll: bool = False, extra_seal_p: Optional[dict] = None) -> None:
        pads, mnt = _dorsal_pad(gid, pad_p, host_torso=torso_hosts[host_key])
        bx, c_bx = _dorsal_box(f"{gid}_pack", mnt, dz=-0.015, dx=0.0, width=box_sz[0], height=box_sz[1], depth=box_sz[2], paint=box_p)
        roll = horn(
            f"{gid}_toproll",
            [mnt + np.array([-0.105, 0.028, 0.125]), mnt + np.array([0.105, 0.028, 0.125])],
            0.036, 0.036, roll_p, n=12, rows=6, rigid_joint="Spine2",
        )
        if fur_roll:
            _set_pbr(roll, fur="pelt", roughness=0.88)
        sub_pts = [bx, roll]
        if extra_seal_p is not None:
            sl = rosette(f"{gid}_seal", c_bx + np.array([0.0, 0.5 * box_sz[2] + 0.004, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.032, extra_seal_p, n=10, thick=0.010, rigid_joint="Spine2")
            sub_pts.append(sl)
        entries.append(_compile(gid, label, "back", [*pads, *_lock_dorsal(sub_pts)]))

    # T1–T8 `-šu` Dorsal Standards, Shrine Reliquaries & Quivers
    _compile_back_sashimono(f"shm_{sex}_amir_diwan_sashimono", "Dīwān Crimson-and-Gold Shumaru-Kattu Sashimono Standard", p_urushi, p_gold, p_tiraz_crimson, pbr_tiraz, "t1")
    _compile_back_pack(f"shm_{sex}_qubba_blade_reliquary", "Lacquer Shrine Blade-Register Case & +1 Spiral Seal", p_urushi, p_ablaq_silk, p_tiraz_crimson, "t2", extra_seal_p=p_gold)
    _compile_back_sashimono(f"shm_{sex}_doriyan_mourning_banner", "Dōriyan Soot-Black & Silver -1 Mourning-Spiral Sashimono", p_impactite, p_mourning_silver, p_impactite, pbr_doriyan, "t3")
    _compile_back_pack(f"shm_{sex}_s1_whetstone_scabbard_rig", "Crucible Sword-Master Scabbard & Nickel-Oil Whetstone Case", p_oxhide, p_urushi, p_ablaq_silk, "t4", box_sz=(0.18, 0.28, 0.09), extra_seal_p=p_gold)
    _compile_back_sashimono(f"shm_{sex}_faris_sashimono_quiver", "Urundashi Lacquered Hankyu Quiver & Regimental Sashimono", p_rawhide, p_gold, p_tiraz_crimson, pbr_tiraz, "t5", extra_quiver=True)
    _compile_back_pack(f"shm_{sex}_siru_marine_grapnel_pack", "Oiled-Hide Lake Boarding Rope-Coil & Urushi Signal Tube", p_oxhide, p_ra_oiled_slate, p_urushi, "t6")
    _compile_back_sashimono(f"shm_{sex}_gedu_shu_sashimono_2a", "Gēdu-shu Giant Regimental Kattu Sashimono & Nodachi Case", p_urushi, p_gold, p_tiraz_crimson, pbr_tiraz, "t7")
    _compile_back_sashimono(f"shm_{sex}_gedu_shu_twin_sashimono_4a", "Gēdu-shu Four-Armed Heavy Twin-Mast Kattu Sashimono Standards", p_urushi, p_gold, p_ablaq_silk, pbr_ablaq_silk, "t8", twin=True)

    # T9–T12 `-ko` Probationer Packs (STRICT ZERO CRIMSON!)
    _compile_back_pack(f"shm_{sex}_ko_urudiru_snow_pack", "Undyed Reed-and-Felt Urudīru Winter Ordeal Climb Pack", p_ko_oat, p_ko_ecru, p_ko_basalt, "t9")
    _compile_back_pack(f"shm_{sex}_nazaru_basalt_hod", "Iron-Strapped Timber Basalt-Scarp Sapper Hod", p_rawhide, p_ko_basalt, p_ko_slate, "t10", extra_seal_p=p_pig_iron)
    _compile_back_pack(f"shm_{sex}_nitre_charcoal_pannier", "Woven Pine-Charcoal & Saltpeter Corvée Pannier", p_ko_ash, p_rawhide, p_ko_oat, "t11")
    _compile_back_pack(f"shm_{sex}_gedu_ko_timber_pack", "Gēdu-ko Giant Ordeal Timber-Balk & Rope Pack", p_rawhide, p_ko_basalt, p_ko_ecru, "t12", box_sz=(0.24, 0.30, 0.13), extra_seal_p=p_pig_iron)

    # T13–T18 `-ra` Hearth-Commons Dorsal Gear
    _compile_back_pack(f"shm_{sex}_ra_amaro_ledger_satchel", "Ablaq-Trimmed Leather Canyon-Guild Ledger Satchel", p_oxhide, p_ra_ablaq_haori, p_ra_apricot, "t13", box_sz=(0.19, 0.23, 0.09), extra_seal_p=p_copper)
    _compile_back_pack(f"shm_{sex}_ra_sunu_stoneware_rack", "Cushioned Stoneware Sūnu-shikaru Spirit-Jar Carrier", p_rawhide, p_stoneware_p, p_ra_apricot, "t14", extra_seal_p=p_copper)
    _compile_back_pack(f"shm_{sex}_ra_mason_ishigaki_hod", "Travertine & Basalt Mason Plumb-Square & Chisel Hod", p_rawhide, p_ra_ecru_canvas, p_ko_basalt, "t15")
    _compile_back_pack(f"shm_{sex}_ra_qirmiz_loom_skeins", "Qirmiz-Wādī Cave-Madder Wool Skein & Kilim Loom-Roll", p_ra_indigo, p_ra_kilim, p_ra_apricot, "t16")
    _compile_back_pack(f"shm_{sex}_siru_barge_net_creel", "Pitch-Sealed Lake-Sedge Ore-Sample & Net Creel", p_ra_sedge, p_ra_sedge, p_ra_oiled_slate, "t17")
    _compile_back_pack(f"shm_{sex}_yayla_fleece_salt_pack", "Shaggy Highland Sheep-Fleece Bedroll & Salt-Cake Pack", p_rawhide, p_ko_ecru, p_ra_fleece, "t18", fur_roll=True)

    # T19–T20 `-no` Wikala Outlander Packs (Saffron tally-wrapped + stamped lead Bābu seal!)
    _compile_back_pack(f"shm_{sex}_no_wikala_customs_bale", "Lead-Sealed Wikala Trade Bale Bound in Saffron -no Tally-Cloth", p_oxhide, p_no_kaftan, p_no_saffron_tally, "t19", extra_seal_p=p_babu_lead)
    _compile_back_pack(f"shm_{sex}_no_drover_pannier_rig", "Greenstep Mule-Train Pannier w/ Saffron Gate-Tally & Lead Bābu Tag", p_rawhide, p_ko_oat, p_no_saffron_tally, "t20", extra_seal_p=p_babu_lead)

    # T21–T22 Flagship Hero Dorsal Standards
    _compile_back_sashimono(f"shm_{sex}_hero_kattu_sashimono", "Grand Twin-Mast Supreme Marshal Shumaru-Kattu War-Standard", p_urushi, p_gold, p_tiraz_crimson, pbr_tiraz, "t21", twin=True)
    _compile_back_pack(f"shm_{sex}_hero_urudiru_wolf_mantle", "Highland White-Pelt Trial-Master Dorsal Mantle & Ordeal Standard", p_ra_fleece, p_ablaq_silk, p_ra_fleece, "t22", fur_roll=True, extra_seal_p=p_gold)

    return entries


def _shumari_outfits_for_sex(s: str) -> Dict[str, Dict[str, Any]]:
    return {
        # `-šu` Sword-Caste (Tiers 1–8)
        "amir_diwan": {
            "head": f"shm_{s}_amir_kula_kabuto",
            "torso": f"shm_{s}_amir_jinbaori_khalat",
            "gloves": f"shm_{s}_amir_kote_vambraces",
            "legs": f"shm_{s}_amir_hakama_shalwar",
            "feet": f"shm_{s}_amir_urushi_riding_boots",
            "back": f"shm_{s}_amir_diwan_sashimono",
            "region": "amaro_s1",
            "hold": {"R": "msh_shumari_shamshir_tachi", "L": "msh_shumari_urushi_sipar"},
        },
        "qubba_warden": {
            "head": f"shm_{s}_qubba_turban_helm",
            "torso": f"shm_{s}_qubba_kozane_coat",
            "gloves": f"shm_{s}_qubba_urushi_bracers",
            "legs": f"shm_{s}_qubba_pleated_hakama",
            "feet": f"shm_{s}_shumari_brigandine_greaves",
            "back": f"shm_{s}_qubba_blade_reliquary",
            "region": "amaro_s1",
            "hold": {"R": "msh_shumari_kattu_naginata"},
        },
        "doriyan_mirror_guard": {
            "head": f"shm_{s}_doriyan_mempo_kabuto",
            "torso": f"shm_{s}_doriyan_mourning_lamellar",
            "gloves": f"shm_{s}_doriyan_mourning_bracers",
            "legs": f"shm_{s}_doriyan_scarp_hakama",
            "feet": f"shm_{s}_shumari_crampon_boots",
            "back": f"shm_{s}_doriyan_mourning_banner",
            "region": "suton_s3",
            "hold": {"R": "msh_shumari_kattu_naginata", "L": "msh_shumari_urushi_sipar"},
        },
        "blade_master_s1": {
            "head": f"shm_{s}_shumari_nasal_kabuto",
            "torso": f"shm_{s}_shumari_mail_kozane_vest",
            "gloves": f"shm_{s}_amir_kote_vambraces",
            "legs": f"shm_{s}_amir_hakama_shalwar",
            "feet": f"shm_{s}_shumari_brigandine_greaves",
            "back": f"shm_{s}_s1_whetstone_scabbard_rig",
            "region": "amaro_s1",
            "hold": {"R": "msh_shumari_shamshir_tachi", "L": "msh_shumari_ablaq_buckler"},
        },
        "steppe_faris_s4": {
            "head": f"shm_{s}_faris_astrakhan_helm",
            "torso": f"shm_{s}_faris_kazaghand_surcoat",
            "gloves": f"shm_{s}_faris_yugake_gloves",
            "legs": f"shm_{s}_faris_riding_shalwar",
            "feet": f"shm_{s}_amir_urushi_riding_boots",
            "back": f"shm_{s}_faris_sashimono_quiver",
            "region": "urundashi_s4",
            "hold": {"L": "msh_shumari_composite_hankyu", "both": True},
        },
        "siru_marine_s5": {
            "head": f"shm_{s}_siru_lacquer_jingasa",
            "torso": f"shm_{s}_siru_scale_brigandine",
            "gloves": f"shm_{s}_siru_oiled_bracers",
            "legs": f"shm_{s}_siru_shu_deck_hakama",
            "feet": f"shm_{s}_siru_reed_deck_boots",
            "back": f"shm_{s}_siru_marine_grapnel_pack",
            "region": "siru_yamu_s5",
            "hold": {"R": "msh_shumari_boarding_hook_spear", "L": "msh_shumari_ablaq_buckler"},
        },
        "gedu_shu_guard_2arm": {
            "head": f"shm_{s}_gedu_kabuto_kula",
            "torso": f"shm_{s}_gedu_kozane_cuirass_2a",
            "gloves": f"shm_{s}_gedu_shu_vambraces",
            "legs": f"shm_{s}_gedu_hakama_braccae",
            "feet": f"shm_{s}_gedu_iron_shod_boots",
            "back": f"shm_{s}_gedu_shu_sashimono_2a",
            "region": "taru_betun_s2",
            "scale": [1.88, 2.05],
            "skin": list(GEDU_GREEN_SKIN),
            "hold": {"R": "msh_shumari_gedu_nodachi", "L": "msh_shumari_urushi_sipar"},
        },
        "gedu_shu_guard_4arm": {
            "head": f"shm_{s}_gedu_kabuto_kula",
            "torso": f"shm_{s}_gedu_kozane_cuirass_4a",
            "gloves": f"shm_{s}_gedu_shu_vambraces",
            "legs": f"shm_{s}_gedu_hakama_braccae",
            "feet": f"shm_{s}_gedu_iron_shod_boots",
            "back": f"shm_{s}_gedu_shu_twin_sashimono_4a",
            "region": "taru_betun_s2",
            "scale": [1.88, 2.05],
            "skin": list(GEDU_GREEN_SKIN),
            "mods": ["mod_arms_flesh"],
            "hold": {"R": "msh_shumari_gedu_nodachi", "L": "msh_shumari_urushi_sipar"},
        },
        # `-ko` Ordeal-Cadets & Probationers (Tiers 9–12, STRICT ZERO CRIMSON!)
        "urudiru_initiate": {
            "head": f"shm_{s}_ko_hachimaki_hood",
            "torso": f"shm_{s}_ko_ordeal_mino_coat",
            "gloves": f"shm_{s}_ko_hemp_wrist_wraps",
            "legs": f"shm_{s}_ko_bound_snow_trousers",
            "feet": f"shm_{s}_shumari_crampon_boots",
            "back": f"shm_{s}_ko_urudiru_snow_pack",
            "region": "urudiru_s6",
            "hold": {"R": "msh_shumari_ordeal_iron_staff"},
        },
        "nazaru_sapper": {
            "head": f"shm_{s}_nazaru_slate_wrap",
            "torso": f"shm_{s}_nazaru_padded_jerkin",
            "gloves": f"shm_{s}_nazaru_quarry_mitts",
            "legs": f"shm_{s}_ko_bound_snow_trousers",
            "feet": f"shm_{s}_shumari_work_ankle_boots",
            "back": f"shm_{s}_nazaru_basalt_hod",
            "region": "suton_s3",
            "hold": {"R": "msh_shumari_basalt_pick_mattock"},
        },
        "nitre_miner_s6": {
            "head": f"shm_{s}_nitre_mouth_cowl",
            "torso": f"shm_{s}_nitre_leather_apron_tunic",
            "gloves": f"shm_{s}_nitre_ash_gloves",
            "legs": f"shm_{s}_ko_bound_snow_trousers",
            "feet": f"shm_{s}_shumari_work_ankle_boots",
            "back": f"shm_{s}_nitre_charcoal_pannier",
            "region": "urudiru_s6",
            "hold": {"R": "msh_shumari_basalt_pick_mattock", "L": "msh_shumari_stoneware_spirit_flask"},
        },
        "gedu_ko_probationer": {
            "head": f"shm_{s}_gedu_ko_hachimaki",
            "torso": f"shm_{s}_gedu_ko_felt_coat_2a",
            "gloves": f"shm_{s}_gedu_ko_rawhide_cuffs",
            "legs": f"shm_{s}_gedu_ko_trousers",
            "feet": f"shm_{s}_gedu_ko_climb_boots",
            "back": f"shm_{s}_gedu_ko_timber_pack",
            "region": "taru_betun_s2",
            "scale": [1.88, 2.00],
            "skin": list(GEDU_GREEN_SKIN),
            "hold": {"R": "msh_shumari_ordeal_iron_staff"},
        },
        # `-ra` Hearth-Commons (Tiers 13–18)
        "amaro_burgher": {
            "head": f"shm_{s}_ra_ablaq_cap",
            "torso": f"shm_{s}_ra_amaro_khalat_haori",
            "gloves": f"shm_{s}_ra_ablaq_guild_cuffs",
            "legs": f"shm_{s}_ra_canyon_shalwar",
            "feet": f"shm_{s}_ra_town_khuff_shoes",
            "back": f"shm_{s}_ra_amaro_ledger_satchel",
            "region": "amaro_s1",
            "hold": {"L": "msh_shumari_stoneware_spirit_flask"},
        },
        "sunu_distiller": {
            "head": f"shm_{s}_ra_folded_headscarf",
            "torso": f"shm_{s}_ra_distiller_apron_tunic",
            "gloves": f"shm_{s}_ra_distiller_cuffs",
            "legs": f"shm_{s}_ra_canyon_shalwar",
            "feet": f"shm_{s}_ra_town_khuff_shoes",
            "back": f"shm_{s}_ra_sunu_stoneware_rack",
            "region": "amaro_s1",
            "hold": {"L": "msh_shumari_stoneware_spirit_flask"},
        },
        "ablaq_mason": {
            "head": f"shm_{s}_ra_folded_headscarf",
            "torso": f"shm_{s}_ra_mason_vest_smock",
            "gloves": f"shm_{s}_ra_mason_wrist_guards",
            "legs": f"shm_{s}_ko_bound_snow_trousers",
            "feet": f"shm_{s}_shumari_work_ankle_boots",
            "back": f"shm_{s}_ra_mason_ishigaki_hod",
            "region": "amaro_s1",
            "hold": {"R": "msh_shumari_basalt_pick_mattock"},
        },
        "madder_weaver_s3": {
            "head": f"shm_{s}_ra_kilim_wimple_cap",
            "torso": f"shm_{s}_ra_kilim_wrap_coat",
            "gloves": f"shm_{s}_ra_kilim_weaver_cuffs",
            "legs": f"shm_{s}_ra_kilim_shalwar",
            "feet": f"shm_{s}_ra_town_khuff_shoes",
            "back": f"shm_{s}_ra_qirmiz_loom_skeins",
            "region": "suton_s3",
        },
        "siru_boatman_s5": {
            "head": f"shm_{s}_siru_reed_rain_hat",
            "torso": f"shm_{s}_siru_oiled_smock",
            "gloves": f"shm_{s}_siru_oiled_bracers",
            "legs": f"shm_{s}_siru_deck_leggings",
            "feet": f"shm_{s}_siru_reed_deck_boots",
            "back": f"shm_{s}_siru_barge_net_creel",
            "region": "siru_yamu_s5",
            "hold": {"R": "msh_shumari_boarding_hook_spear"},
        },
        "yayla_shepherd_s4": {
            "head": f"shm_{s}_yayla_fleece_papakha",
            "torso": f"shm_{s}_yayla_kepenek_mantle",
            "gloves": f"shm_{s}_ko_hemp_wrist_wraps",
            "legs": f"shm_{s}_ko_bound_snow_trousers",
            "feet": f"shm_{s}_shumari_work_ankle_boots",
            "back": f"shm_{s}_yayla_fleece_salt_pack",
            "region": "urundashi_s4",
            "hold": {"R": "msh_shumari_ordeal_iron_staff"},
        },
        # `-no` Wikala Outlanders (Tiers 19–20)
        "wikala_factor": {
            "head": f"shm_{s}_no_merchant_turban",
            "torso": f"shm_{s}_no_wikala_kaftan",
            "gloves": f"shm_{s}_no_saffron_tally_cuffs",
            "legs": f"shm_{s}_no_caravan_shalwar",
            "feet": f"shm_{s}_ra_town_khuff_shoes",
            "back": f"shm_{s}_no_wikala_customs_bale",
            "region": "wikala_l3",
            "hold": {"L": "msh_shumari_stoneware_spirit_flask"},
        },
        "greenstep_drover": {
            "head": f"shm_{s}_no_drover_felt_hat",
            "torso": f"shm_{s}_no_drover_quilted_vest",
            "gloves": f"shm_{s}_no_saffron_tally_cuffs",
            "legs": f"shm_{s}_ko_bound_snow_trousers",
            "feet": f"shm_{s}_shumari_work_ankle_boots",
            "back": f"shm_{s}_no_drover_pannier_rig",
            "region": "wikala_l3",
            "hold": {"R": "msh_shumari_ordeal_iron_staff"},
        },
        # Flagship Procedural 1K-PBR Heroes (`0.000` stranger weight)
        "hero_amir_al_shubaru": {
            "head": f"shm_{s}_hero_amir_helm",
            "torso": f"shm_{s}_hero_amir_panoply",
            "gloves": f"shm_{s}_hero_amir_gold_kote",
            "legs": f"shm_{s}_hero_amir_hakama",
            "feet": f"shm_{s}_hero_amir_war_boots",
            "back": f"shm_{s}_hero_kattu_sashimono",
            "region": "amaro_s1",
            "type": "hero",
            "hold": {"R": "msh_shumari_shamshir_tachi", "L": "msh_shumari_urushi_sipar"},
        },
        "hero_urudiru_master": {
            "head": f"shm_{s}_hero_ordeal_helm",
            "torso": f"shm_{s}_hero_ordeal_panoply",
            "gloves": f"shm_{s}_hero_ordeal_frost_gauntlets",
            "legs": f"shm_{s}_hero_ordeal_hakama",
            "feet": f"shm_{s}_hero_ordeal_crampon_boots",
            "back": f"shm_{s}_hero_urudiru_wolf_mantle",
            "region": "urudiru_s6",
            "type": "hero",
            "hold": {"R": "msh_shumari_kattu_naginata"},
        },
    }


def build_shumari_peoples_entry() -> Dict[str, Any]:
    weight_sum = round(sum(float(w) for _, w in SHM_TIERS), 6)
    assert abs(weight_sum - 1.0) < 1e-6, f"Expected stranger tier weights to sum to 1.000, got {weight_sum}"
    return {
        "id": CULTURE_ID,
        "name": "Shumari · Kingdom of Shumar",
        "label": "Shumari",
        "godot_native": True,
        "scale": [0.97, 1.03],
        "note": (
            "Kingdom of Shumar (~109,630 pop; +3,162 m Dsb canyon-bench; LORE.md §6.23): Bahri/Burji Mamluk "
            "Egypt & Syria + Kars/Ani Armenian basalt-and-travertine ablaq × Sengoku/Edo Japanese castle-town "
            "martial meritocracy (zero coal, zero blown silica glass, zero Mesopotamian ziggurats). Strict four-suffix "
            "sumptuary dress across -shu Sword-Caste Mamluks, -ko Urudīru winter Ordeal cadets & Nazāru/nitre "
            "probationers, -ra Hearth-Commons guilds, -no saffron-sashed Wikala outlanders, and naturalized "
            "2-armed & 4-armed Gēdu-shu Giant Mamluks (22 symmetric M+F tiers; shumari_native.py)."
        ),
        "ancestry": {
            "african": [0.06, 0.22],
            "asian": [0.38, 0.65],
            "caucasian": [0.28, 0.56],
        },
        "skin": ["#d8b08e", "#c89a74", "#b5835c", "#9c6b46"],
        "hair": ["#141212", "#221c18", "#342a24", "#58565a"],
        "eyes": ["#2e2016", "#463222", "#54442c", "#3e484c"],
        "grey": 0.48,
        "beard": 0.42,
        "morph": {
            "muscle": [0.18, 0.68],
            "weight": [-0.12, 0.32],
            "height": [-0.08, 0.28],
        },
        "styles": {
            "male": ["short02", "ponytail01", "braid01", "long01", "fourstrandbraid", "Low_Fade"],
            "female": ["braid01", "elvs_braid_bun", "ponytail01", "fourstrandbraid", "long01", "rehmanpolanski_hair_bun_brown"],
        },
        "tiers": SHM_TIERS,
        "tier_shares": {tid: share for tid, share in SHM_TIERS},
        "tier_labels": SHM_TIER_LABELS,
        "outfits": {
            "male": _shumari_outfits_for_sex("m"),
            "female": _shumari_outfits_for_sex("f"),
        },
    }


def _validate_manifest_integrity(people_entry: Dict[str, Any], male_items: List[Dict[str, Any]], female_items: List[Dict[str, Any]], props: List[Dict[str, Any]]) -> None:
    prop_ids = {p["id"] for p in props} | {"arrow"}
    for sex_key, items in (("male", male_items), ("female", female_items)):
        by_id = {it["id"]: it for it in items}
        outfits = people_entry["outfits"][sex_key]
        assert len(outfits) == 22, f"{sex_key}: expected 22 tiers, got {len(outfits)}"
        for tid, _ in SHM_TIERS:
            assert tid in outfits, f"{sex_key}: missing outfit for {tid}"
            o = outfits[tid]
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = o.get(sl)
                assert gid and gid in by_id, f"{sex_key}.{tid}.{sl} -> '{gid}' missing from compiled items!"
                assert by_id[gid]["slot"] == sl, f"{gid} slot mismatch: {by_id[gid]['slot']} != {sl}"
            if tid == "gedu_shu_guard_4arm":
                assert "mod_arms_flesh" in o.get("mods", []), f"{sex_key}.{tid} missing mod_arms_flesh!"
                t_item = by_id[o["torso"]]
                assert t_item.get("arms") == 4 and t_item.get("sleeves2"), f"{t_item['id']} missing arms=4 or sleeves2!"
            for hand_k, pid in o.get("hold", {}).items():
                if hand_k in ("R", "L", "R2", "L2") and pid is not None:
                    assert pid in prop_ids, f"{sex_key}.{tid}.hold.{hand_k} references unknown prop '{pid}'"


def main() -> None:
    t0 = time.perf_counter()
    with shumari_motif_scope():
        p_t0 = time.perf_counter()
        props = build_shumari_props()
        print(f"[shumari] Compiled {len(props)} held weapons/shields/flasks in {time.perf_counter() - p_t0:.2f}s")

        male_t0 = time.perf_counter()
        set_body("mpfb_male")
        male_items = _build_shumari_for_sex("m")
        print(f"[shumari] Compiled {len(male_items)} mpfb_male pieces in {time.perf_counter() - male_t0:.2f}s")

        fem_t0 = time.perf_counter()
        set_body("mpfb_female")
        female_items = _build_shumari_for_sex("f")
        print(f"[shumari] Compiled {len(female_items)} mpfb_female pieces in {time.perf_counter() - fem_t0:.2f}s")

    people_entry = build_shumari_peoples_entry()
    _validate_manifest_integrity(people_entry, male_items, female_items, props)
    elapsed = time.perf_counter() - t0
    gnat.write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=props,
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Build all 38 Tier-1 Lizardmen, Dalab (& Temple Giants), Fellgangs, and Kimr
Procedural 1K glTF 2.0 PBR Civic, Ritual, Martial, Detachable Slot_* Carrier & Consumable Sip_*/Bite_* Hand Props.

Covers lizardmen_dalab_fellgangs_kimr_prop_scope.md (Tier 1A–1D, 38 net-new distinct prop IDs):
  - Group 1A ( 9 props): Lizardmen (Shang/Zhou cupro-tin verdigris bronze, leiwen w/ 1 fracture Lie, taotie,
                         oxblood/ebony lacquer, hexapod chitin, bone, marsh-reed; snout-safe Sip_*/Bite_* points;
                         ZERO iron/steel, ZERO woven cloth, ZERO Aztec feathered-serpent/jade!)
  - Group 1B ( 9 props): Dalab & Temple Giants (Tiwanaku Eye of Dalab shield w/ low_turn:90 for L2, Genepriest
                         3D gilt Sun-Halo + godteal Eye staff, Ancient white-ceramic lancet & cryo-caddy,
                         monospace steelyard tablet, drover hook, rammed-earth tamper, rattlepod coffee & flamecake;
                         ONLY sacred/biomedical props emit cold godteal light!)
  - Group 1C ( 9 props): Fellgangs (Chimes-Gorge stairman gin-hook + vote-rope, glacier ice-saw tongs + 12 kg ice,
                         ash-packed cliff egg creel, Slatebank maul-crook, malachite planish hammer, Traveller vardo
                         tinsmith yoke, Kradz cybercyan glow-fungus lamp + enamel map, NO SKABS horn & starberry bannock)
  - Group 1D (11 props): Kimr (STRICT ZERO-METAL megafauna bone/ivory/horn/obsidian/glyptodont/kaolin/ochre law:
                         canon bleid mammoth-ivory & obsidian greatsword w/ 0.00 metalness, crossbar spear,
                         Doedicurus tail-mace, sabre-tooth canine dagger, 7-ring tapu'at glyptodont shield,
                         First-Keeper Counter staff w/ Copper-Glacier turquoise & 1 white Hall-metal strip,
                         osteoderm rattle, dol Hirw ancestor doll, Mimbres kill-hole bowl, Melyn horn cup & melon wedge)

Outputs ONLY:
  1. pieces/props/<id>.glb (ONLY for the 38 new prop IDs, 1024x1024 glTF 2.0 PBR w/ Lengyel TANGENT & zero NaNs)
  2. tools/garments/cultures/rift_dalab_fell_kimr_props_manifest.json
     ({"props": [...38 dicts...], "peoples_hold_updates": {...}, "giants_hold_updates": {...}})
  3. Optional --contact-sheet <png_path> grouped high-res multi-angle + Slot_* detach + Sip_*/Bite_* verification sheet

Strictly non-destructive: does NOT modify data/props.json, data/peoples.json, data/*/kit.json, or run build.py.
"""
import argparse
import io
import json
import math
import os
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAT_ROOT = os.path.join(os.path.dirname(HERE), 'materials')
LIB_DIR = os.path.join(MAT_ROOT, 'library')
PAT_DIR = os.path.join(MAT_ROOT, 'patterns')
OUT_PROPS = os.path.join(HERE, 'pieces', 'props')
OUT_MANIFEST = os.path.join(HERE, 'tools', 'garments', 'cultures', 'rift_dalab_fell_kimr_props_manifest.json')
SRC_TAG = 'procedural_pbr_rift_dalab_fell_kimr'

sys.path.insert(0, os.path.join(HERE, 'tools'))
import glbio


# ==============================================================================
# Linear Algebra & Rotation Helpers
# ==============================================================================
def rot_x(deg):
    a = math.radians(deg)
    c, s = math.cos(a), math.sin(a)
    return np.array([[1.0, 0.0, 0.0], [0.0, c, -s], [0.0, s, c]], dtype=float)


def rot_y(deg):
    a = math.radians(deg)
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0.0, s], [0.0, 1.0, 0.0], [-s, 0.0, c]], dtype=float)


def rot_z(deg):
    a = math.radians(deg)
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]], dtype=float)


# ==============================================================================
# Real Material Library & Pattern Texture Loader + Git LFS Guard (> 2048 bytes)
# ==============================================================================
_TEX_CACHE = {}


def height_to_normal(height_field, strength=3.2):
    gy, gx = np.gradient(height_field.astype(np.float32))
    nx = -gx * strength
    ny = -gy * strength
    nz = np.ones_like(nx)
    ln = np.maximum(np.sqrt(nx * nx + ny * ny + nz * nz), 1e-6)
    out = np.stack([(nx / ln) * 0.5 + 0.5, (ny / ln) * 0.5 + 0.5, (nz / ln) * 0.5 + 0.5], axis=-1)
    return np.clip(out, 0.0, 1.0)


def blend_normal(nrm_base, nrm_detail, weight=0.75):
    b = nrm_base * 2.0 - 1.0
    d = nrm_detail * 2.0 - 1.0
    rx = b[..., 0] + d[..., 0] * weight
    ry = b[..., 1] + d[..., 1] * weight
    rz = b[..., 2]
    ln = np.maximum(np.sqrt(rx * rx + ry * ry + rz * rz), 1e-6)
    return np.stack([rx / ln * 0.5 + 0.5, ry / ln * 0.5 + 0.5, rz / ln * 0.5 + 0.5], axis=-1)


def _synth_fallback_pbr(folder, size=512):
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32) / float(size)
    grain = 0.5 + 0.24 * np.sin(2.0 * math.pi * (xx * 7.0 + 0.16 * np.sin(2.0 * math.pi * yy * 3.0)))
    grain += 0.15 * np.cos(2.0 * math.pi * (yy * 13.0 - xx * 5.0))
    grain = np.clip(grain, 0.05, 0.95)
    f_low = folder.lower()
    if 'obsidian' in f_low:
        flk = 0.5 + 0.35 * np.sin(2.0 * math.pi * (xx * 9.0 + yy * 5.0)) * np.cos(2.0 * math.pi * (yy * 11.0))
        base = np.array([0.07, 0.08, 0.10], dtype=np.float32)
        alb = np.clip(base.reshape(1, 1, 3) * (0.70 + 0.75 * flk[..., None]), 0.02, 0.22)
        rgh = np.clip(0.08 + 0.05 * flk, 0.05, 0.16)
        nrm = height_to_normal(flk, strength=3.2)
        return alb.astype(np.float32), rgh.astype(np.float32), nrm.astype(np.float32)
    elif 'ice' in f_low or 'glacier' in f_low:
        base = np.array([0.74, 0.90, 0.96], dtype=np.float32)
        rgh = np.clip(0.14 + 0.10 * grain, 0.06, 0.36)
    elif 'turquoise' in f_low or 'malachite' in f_low or 'verdigris' in f_low:
        base = np.array([0.22, 0.64, 0.58], dtype=np.float32)
        rgh = np.clip(0.32 + 0.12 * grain, 0.12, 0.62)
    elif 'ivory' in f_low or 'bone' in f_low or 'kaolin' in f_low or 'ancient.white' in f_low:
        base = np.array([0.90, 0.85, 0.72], dtype=np.float32)
        rgh = np.clip(0.38 + 0.12 * grain, 0.16, 0.68)
    elif 'glyptodont' in f_low or 'osteoderm' in f_low:
        rx_g = np.sin(2.0 * math.pi * xx * 6.0) * np.sin(2.0 * math.pi * yy * 6.0)
        grain = np.clip(0.55 + 0.35 * rx_g, 0.10, 0.95)
        base = np.array([0.66, 0.56, 0.42], dtype=np.float32)
        rgh = np.clip(0.52 + 0.12 * (1.0 - grain), 0.28, 0.82)
    elif 'lacquer' in f_low or 'crimson' in f_low or 'oxblood' in f_low:
        base = np.array([0.52, 0.11, 0.09], dtype=np.float32)
        rgh = np.clip(0.18 + 0.06 * grain, 0.08, 0.38)
    elif 'chitin' in f_low:
        base = np.array([0.24, 0.22, 0.18], dtype=np.float32)
        rgh = np.clip(0.28 + 0.10 * grain, 0.12, 0.52)
    elif 'copper' in f_low:
        base = np.array([0.82, 0.44, 0.28], dtype=np.float32)
        rgh = np.clip(0.30 + 0.10 * grain, 0.10, 0.62)
    elif 'bronze' in f_low or 'brass' in f_low or 'gold' in f_low:
        base = np.array([0.78, 0.62, 0.30], dtype=np.float32)
        rgh = np.clip(0.30 + 0.10 * grain, 0.10, 0.60)
    elif 'steel' in f_low or 'iron' in f_low or 'slate' in f_low:
        base = np.array([0.42, 0.44, 0.48], dtype=np.float32)
        rgh = np.clip(0.46 + 0.12 * grain, 0.16, 0.82)
    elif 'wood' in f_low or 'bark' in f_low or 'oak' in f_low or 'larch' in f_low or 'poplar' in f_low:
        base = np.array([0.52, 0.36, 0.22], dtype=np.float32)
        rgh = np.clip(0.64 - 0.10 * grain, 0.26, 0.88)
    elif 'leather' in f_low or 'buckskin' in f_low or 'hide' in f_low or 'horn' in f_low:
        base = np.array([0.46, 0.31, 0.20], dtype=np.float32)
        rgh = np.clip(0.56 + 0.10 * grain, 0.24, 0.86)
    elif 'reed' in f_low or 'wicker' in f_low or 'rope' in f_low:
        base = np.array([0.72, 0.58, 0.36], dtype=np.float32)
        rgh = np.clip(0.74 + 0.08 * grain, 0.40, 0.94)
    else:
        base = np.array([0.80, 0.74, 0.62], dtype=np.float32)
        rgh = np.clip(0.64 + 0.08 * grain, 0.25, 0.92)
    alb = np.clip(base.reshape(1, 1, 3) * (0.82 + 0.36 * grain[..., None]), 0.02, 0.98)
    nrm = height_to_normal(grain, strength=2.4)
    return alb.astype(np.float32), rgh.astype(np.float32), nrm.astype(np.float32)


def load_pbr_source(folder, size=512):
    """Load hydrated (albedo, roughness, normal) with strict os.path.getsize(fp) > 2048 Git LFS stub guard."""
    key = (folder, size)
    if key in _TEX_CACHE:
        return _TEX_CACHE[key]
    d = os.path.join(PAT_DIR, folder)
    if not os.path.isdir(d):
        d = os.path.join(LIB_DIR, folder)
    alb = None
    if os.path.isdir(d):
        for fn in ('albedo.jpg', 'albedo.png', 'color.jpg', 'color.png'):
            fp = os.path.join(d, fn)
            if os.path.isfile(fp) and os.path.getsize(fp) > 2048:
                try:
                    alb = Image.open(fp).convert('RGB').resize((size, size), Image.LANCZOS)
                    break
                except Exception:
                    alb = None
    if alb is None:
        res = _synth_fallback_pbr(folder, size=size)
        _TEX_CACHE[key] = res
        return res

    rgh = None
    for fn in ('roughness.png', 'roughness.jpg'):
        fp = os.path.join(d, fn)
        if os.path.isfile(fp) and os.path.getsize(fp) > 2048:
            try:
                rgh = Image.open(fp).convert('L').resize((size, size), Image.LANCZOS)
                break
            except Exception:
                rgh = None
    if rgh is None:
        rgh = Image.new('L', (size, size), 165)

    nrm = None
    for fn in ('normal.jpg', 'normal.png'):
        fp = os.path.join(d, fn)
        if os.path.isfile(fp) and os.path.getsize(fp) > 2048:
            try:
                nrm = Image.open(fp).convert('RGB').resize((size, size), Image.LANCZOS)
                break
            except Exception:
                nrm = None
    if nrm is None:
        nrm = Image.new('RGB', (size, size), (128, 128, 255))

    res = (
        np.asarray(alb, dtype=np.float32) / 255.0,
        np.asarray(rgh, dtype=np.float32) / 255.0,
        np.asarray(nrm, dtype=np.float32) / 255.0,
    )
    _TEX_CACHE[key] = res
    return res


def sample_tiled(src_tuple, h, w, repeat_y=1.0, repeat_x=1.0, tint=(1.0, 1.0, 1.0), contrast=1.0,
                 metallic=0.0, rough_bias=0.0, rough_scale=1.0):
    alb0, rgh0, nrm0 = src_tuple
    sh, sw = alb0.shape[:2]
    yy = (np.linspace(0.0, repeat_y, h, endpoint=False) % 1.0) * (sh - 1)
    xx = (np.linspace(0.0, repeat_x, w, endpoint=False) % 1.0) * (sw - 1)
    yi = np.clip(yy.astype(int), 0, sh - 1)
    xi = np.clip(xx.astype(int), 0, sw - 1)
    alb = alb0[np.ix_(yi, xi)].copy()
    mean_c = alb.mean(axis=(0, 1), keepdims=True)
    alb = np.clip((alb - mean_c) * contrast + mean_c, 0.02, 0.99)
    alb *= np.array(tint, dtype=np.float32).reshape(1, 1, 3)
    alb = np.clip(alb, 0.0, 1.0)
    rgh = np.clip(rgh0[np.ix_(yi, xi)] * rough_scale + rough_bias, 0.04, 0.98)
    met = np.full((h, w), metallic, dtype=np.float32)
    nrm = nrm0[np.ix_(yi, xi)].copy()
    return alb, rgh, met, nrm


class PbrAtlas1024:
    """True 1024x1024 1K glTF 2.0 PBR Atlas:
       - Left half (x = 0..512): 512x1024 Hero Canvas (or split top 512x512 + bottom 512x512)
       - Right half (x = 512..1024): 8 independent 256x256 material tiles with 16 px bleed-safe UV padding
    """
    SIZE = 1024
    HALF = 512
    UV_HERO = (0.015, 0.015, 0.485, 0.985)
    UV_HERO_TOP = (0.016, 0.016, 0.484, 0.484)
    UV_HERO_BOT = (0.016, 0.516, 0.484, 0.984)
    SLOTS = [
        (512,   0, 256, 256),
        (768,   0, 256, 256),
        (512, 256, 256, 256),
        (768, 256, 256, 256),
        (512, 512, 256, 256),
        (768, 512, 256, 256),
        (512, 768, 256, 256),
        (768, 768, 256, 256),
    ]

    def __init__(self):
        S = self.SIZE
        self.alb = np.full((S, S, 3), 0.35, dtype=np.float32)
        self.rgh = np.full((S, S), 0.68, dtype=np.float32)
        self.met = np.zeros((S, S), dtype=np.float32)
        self.ao = np.ones((S, S), dtype=np.float32)
        self.nrm = np.dstack([
            np.full((S, S), 0.5, dtype=np.float32),
            np.full((S, S), 0.5, dtype=np.float32),
            np.ones((S, S), dtype=np.float32),
        ])

    @classmethod
    def slot_uv(cls, idx, pad=16.0):
        x0, y0, w, h = cls.SLOTS[idx]
        S = float(cls.SIZE)
        return ((x0 + pad) / S, (y0 + pad) / S, (x0 + w - pad) / S, (y0 + h - pad) / S)

    def set_slot(self, idx, folder, tint=(1.0, 1.0, 1.0), contrast=1.0, metallic=0.0,
                 rough_bias=0.0, rough_scale=1.0, repeat=1.0):
        x0, y0, w, h = self.SLOTS[idx]
        src = load_pbr_source(folder, 512)
        a, r, m, n = sample_tiled(src, h, w, repeat, repeat, tint, contrast, metallic, rough_bias, rough_scale)
        self.alb[y0:y0 + h, x0:x0 + w] = a
        self.rgh[y0:y0 + h, x0:x0 + w] = r
        self.met[y0:y0 + h, x0:x0 + w] = m
        self.nrm[y0:y0 + h, x0:x0 + w] = n
        return self.slot_uv(idx)

    def set_hero_base(self, folder, tint=(1.0, 1.0, 1.0), contrast=1.0, metallic=0.0,
                      rough_bias=0.0, rough_scale=1.0, repeat_y=2.0, repeat_x=1.0, half=None):
        src = load_pbr_source(folder, 512)
        if half == 'top':
            y0, y1, h = 0, 512, 512
        elif half == 'bot':
            y0, y1, h = 512, 1024, 512
        else:
            y0, y1, h = 0, 1024, 1024
        a, r, m, n = sample_tiled(src, h, 512, repeat_y, repeat_x, tint, contrast, metallic, rough_bias, rough_scale)
        self.alb[y0:y1, :512] = a
        self.rgh[y0:y1, :512] = r
        self.met[y0:y1, :512] = m
        self.nrm[y0:y1, :512] = n

    def overlay_hero_art(self, rgba_pil, met_val=0.0, rough_val=0.52, bump_strength=3.5,
                         met_pil=None, rough_pil=None, half=None):
        if half == 'top':
            y0, y1, th = 0, 512, 512
        elif half == 'bot':
            y0, y1, th = 512, 1024, 512
        else:
            y0, y1, th = 0, 1024, 1024
        if rgba_pil.size != (512, th):
            rgba_pil = rgba_pil.resize((512, th), Image.LANCZOS)
        arr = np.asarray(rgba_pil.convert('RGBA'), dtype=np.float32) / 255.0
        alpha = arr[..., 3:4]
        a_2d = arr[..., 3]
        self.alb[y0:y1, :512] = self.alb[y0:y1, :512] * (1.0 - alpha) + arr[..., :3] * alpha
        if rough_pil is not None:
            if rough_pil.size != (512, th):
                rough_pil = rough_pil.resize((512, th), Image.LANCZOS)
            rv = np.asarray(rough_pil.convert('L'), dtype=np.float32) / 255.0
            self.rgh[y0:y1, :512] = self.rgh[y0:y1, :512] * (1.0 - a_2d) + rv * a_2d
        else:
            self.rgh[y0:y1, :512] = self.rgh[y0:y1, :512] * (1.0 - a_2d) + rough_val * a_2d
        if met_pil is not None:
            if met_pil.size != (512, th):
                met_pil = met_pil.resize((512, th), Image.LANCZOS)
            mv = np.asarray(met_pil.convert('L'), dtype=np.float32) / 255.0
            self.met[y0:y1, :512] = self.met[y0:y1, :512] * (1.0 - a_2d) + mv * a_2d
        else:
            self.met[y0:y1, :512] = self.met[y0:y1, :512] * (1.0 - a_2d) + met_val * a_2d
        lum = 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]
        h_map = a_2d * (0.45 + 0.55 * lum)
        n_det = height_to_normal(h_map, strength=bump_strength)
        self.nrm[y0:y1, :512] = blend_normal(self.nrm[y0:y1, :512], n_det, weight=0.78)
        edge_ao = np.clip(1.0 - 0.20 * np.abs(np.gradient(a_2d)[0] + np.gradient(a_2d)[1]), 0.72, 1.0)
        self.ao[y0:y1, :512] *= edge_ao

    def encode_blobs(self, emissive_arr=None, zero_metal=False):
        if zero_metal:
            self.met[:, :] = 0.0
        base_pil = Image.fromarray(np.clip(self.alb * 255.0, 0, 255).astype(np.uint8), 'RGB')
        mr_arr = np.dstack([
            np.clip(self.ao * 255.0, 0, 255).astype(np.uint8),
            np.clip(self.rgh * 255.0, 0, 255).astype(np.uint8),
            np.clip(self.met * 255.0, 0, 255).astype(np.uint8),
        ])
        mr_pil = Image.fromarray(mr_arr, 'RGB')
        nrm_pil = Image.fromarray(np.clip(self.nrm * 255.0, 0, 255).astype(np.uint8), 'RGB')

        def jpg_bytes(im, q=92):
            b = io.BytesIO()
            im.save(b, 'JPEG', quality=q, subsampling=0, optimize=True)
            return b.getvalue()

        out = {
            'base': jpg_bytes(base_pil, 92),
            'mr': jpg_bytes(mr_pil, 92),
            'nrm': jpg_bytes(nrm_pil, 92),
            'mime': 'image/jpeg',
            'metallicFactor': 0.0 if zero_metal else 1.0,
            'roughnessFactor': 1.0,
            'base_pil': base_pil,
            'mr_pil': mr_pil,
            'nrm_pil': nrm_pil,
        }
        if emissive_arr is not None:
            em_pil = Image.fromarray(np.clip(emissive_arr * 255.0, 0, 255).astype(np.uint8), 'RGB')
            out['emissive'] = jpg_bytes(em_pil, 90)
            out['emissive_pil'] = em_pil
        return out


# ==============================================================================
# Sculptural Mesh Primitives, Lengyel Tangents & Scene-Graph Helpers
# ==============================================================================
class SculptMesh:
    def __init__(self):
        self.P_list = []
        self.N_list = []
        self.UV_list = []
        self.T_list = []
        self.v_count = 0

    def add_raw(self, P, N, UV, T):
        P = np.asarray(P, dtype=float)
        N = np.asarray(N, dtype=float)
        UV = np.asarray(UV, dtype=np.float32)
        T = np.asarray(T, dtype=np.int64)
        if len(T) == 0:
            return
        e1 = P[T[:, 1]] - P[T[:, 0]]
        e2 = P[T[:, 2]] - P[T[:, 0]]
        area2 = np.linalg.norm(np.cross(e1, e2), axis=1)
        keep = area2 > 1e-11
        T = T[keep]
        if len(T) == 0:
            return
        n_len = np.linalg.norm(N, axis=1, keepdims=True)
        N = np.where(n_len > 1e-8, N / np.maximum(n_len, 1e-8), np.array([0.0, 1.0, 0.0]))
        self.P_list.append(P)
        self.N_list.append(N)
        self.UV_list.append(np.clip(UV, 0.001, 0.999))
        self.T_list.append(T + self.v_count)
        self.v_count += len(P)

    def transform(self, R, t=(0.0, 0.0, 0.0)):
        R = np.asarray(R, dtype=float)
        t = np.asarray(t, dtype=float)
        for i in range(len(self.P_list)):
            self.P_list[i] = self.P_list[i] @ R.T + t
            self.N_list[i] = self.N_list[i] @ R.T
            self.N_list[i] /= np.maximum(np.linalg.norm(self.N_list[i], axis=1, keepdims=True), 1e-8)

    def merge_mesh(self, other):
        if other.v_count == 0:
            return
        Po, No, UVo, To = other.finalize()
        self.add_raw(Po, No, UVo, To)

    def finalize(self):
        P = np.vstack(self.P_list)
        N = np.vstack(self.N_list)
        UV = np.vstack(self.UV_list).astype(np.float32)
        T = np.vstack(self.T_list).astype(np.int64)
        N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-8)
        return P, N, UV, T


def compute_smooth_normals(P, T, seam_pairs=None):
    N = np.zeros_like(P)
    v0, v1, v2 = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]
    fn = np.cross(v1 - v0, v2 - v0)
    np.add.at(N, T[:, 0], fn)
    np.add.at(N, T[:, 1], fn)
    np.add.at(N, T[:, 2], fn)
    if seam_pairs is not None and len(seam_pairs) > 0:
        sp = np.asarray(seam_pairs, dtype=np.int64)
        s = N[sp[:, 0]] + N[sp[:, 1]]
        N[sp[:, 0]] = s
        N[sp[:, 1]] = s
    ln = np.linalg.norm(N, axis=1, keepdims=True)
    N = np.where(ln > 1e-9, N / np.maximum(ln, 1e-9), np.array([0.0, 1.0, 0.0]))
    return N


def compute_lengyel_tangents(P, N, UV, T):
    """Eric Lengyel's tangent-space basis calculation -> VEC4 float32 [tx, ty, tz, w] with zero NaNs."""
    V = len(P)
    tan1 = np.zeros((V, 3), dtype=np.float64)
    tan2 = np.zeros((V, 3), dtype=np.float64)
    i0, i1, i2 = T[:, 0], T[:, 1], T[:, 2]
    dp1 = P[i1] - P[i0]
    dp2 = P[i2] - P[i0]
    duv1 = UV[i1].astype(np.float64) - UV[i0].astype(np.float64)
    duv2 = UV[i2].astype(np.float64) - UV[i0].astype(np.float64)
    det = duv1[:, 0] * duv2[:, 1] - duv2[:, 0] * duv1[:, 1]
    valid = np.abs(det) > 1e-10
    r = np.where(valid, 1.0 / np.where(valid, det, 1.0), 0.0)[:, None]
    sdir = (duv2[:, 1:2] * dp1 - duv1[:, 1:2] * dp2) * r
    tdir = (duv1[:, 0:1] * dp2 - duv2[:, 0:1] * dp1) * r
    for idx_arr in (i0, i1, i2):
        np.add.at(tan1, idx_arr, sdir)
        np.add.at(tan2, idx_arr, tdir)

    Nf = N.astype(np.float64)
    Nf /= np.maximum(np.linalg.norm(Nf, axis=1, keepdims=True), 1e-9)
    t_ortho = tan1 - Nf * np.sum(Nf * tan1, axis=1, keepdims=True)
    t_len = np.linalg.norm(t_ortho, axis=1, keepdims=True)

    # Fallback orthonormal tangent where UV mapping is degenerate (caps/poles)
    up_a = np.where(np.abs(Nf[:, 1:2]) < 0.9, np.array([[0.0, 1.0, 0.0]]), np.array([[1.0, 0.0, 0.0]]))
    fallback = np.cross(up_a, Nf)
    fallback /= np.maximum(np.linalg.norm(fallback, axis=1, keepdims=True), 1e-9)

    t_unit = np.where(t_len > 1e-7, t_ortho / np.maximum(t_len, 1e-7), fallback)
    handed = np.where(np.sum(np.cross(Nf, t_unit) * tan2, axis=1, keepdims=True) < 0.0, -1.0, 1.0)
    out = np.hstack([t_unit, handed]).astype(np.float32)
    return out


def add_loft(mesh, rings, uv_rect, cap0=True, cap1=True, flip=False):
    rings = np.asarray(rings, dtype=float)
    M, K, _ = rings.shape
    u0, v0, u1, v1 = uv_rect

    P_side = np.zeros((M, K + 1, 3), dtype=float)
    P_side[:, :K, :] = rings
    P_side[:, K, :] = rings[:, 0, :]

    mid = min(M - 2, max(0, M // 2 - 1))
    c0 = rings[mid].mean(axis=0)
    test_a = P_side[mid, 0]
    test_b = P_side[mid, 1]
    test_c = P_side[mid + 1, 1]
    fn_test = np.cross(test_b - test_a, test_c - test_a)
    rad_test = 0.5 * (test_a + test_b) - c0
    need_flip = (np.dot(fn_test, rad_test) < 0)
    if flip:
        need_flip = not need_flip

    UV_side = np.zeros((M, K + 1, 2), dtype=np.float32)
    us = np.linspace(u0, u1, K + 1)
    vs = np.linspace(v1, v0, M)
    for i in range(M):
        UV_side[i, :, 0] = us
        UV_side[i, :, 1] = vs[i]

    P_flat = P_side.reshape(-1, 3)
    UV_flat = UV_side.reshape(-1, 2)
    T_list = []
    stride = K + 1
    for i in range(M - 1):
        r0 = i * stride
        r1 = (i + 1) * stride
        for k in range(K):
            a, b, c, d = r0 + k, r0 + k + 1, r1 + k + 1, r1 + k
            if need_flip:
                T_list.append([a, c, b])
                T_list.append([a, d, c])
            else:
                T_list.append([a, b, c])
                T_list.append([a, c, d])
    T_side = np.array(T_list, dtype=np.int64)
    seam_pairs = [(i * stride, i * stride + K) for i in range(M)]
    N_side = compute_smooth_normals(P_flat, T_side, seam_pairs=seam_pairs)
    mesh.add_raw(P_flat, N_side, UV_flat, T_side)

    uc, vc = 0.5 * (u0 + u1), 0.5 * (v0 + v1)
    du, dv = 0.46 * (u1 - u0), 0.46 * (v1 - v0)
    for is_end, ring_pts in ((False, rings[0]), (True, rings[-1])):
        if (not is_end and not cap0) or (is_end and not cap1):
            continue
        ctr = ring_pts.mean(axis=0)
        if np.max(np.linalg.norm(ring_pts - ctr, axis=1)) < 1e-5:
            continue
        P_cap = np.vstack([ctr.reshape(1, 3), ring_pts])
        angles = np.linspace(0.0, 2.0 * math.pi, K, endpoint=False)
        UV_cap = np.zeros((K + 1, 2), dtype=np.float32)
        UV_cap[0] = [uc, vc]
        UV_cap[1:, 0] = uc + du * np.cos(angles)
        UV_cap[1:, 1] = vc + dv * np.sin(angles)
        T_cap = []
        for k in range(K):
            i1 = 1 + k
            i2 = 1 + ((k + 1) % K)
            if is_end ^ need_flip:
                T_cap.append([0, i1, i2])
            else:
                T_cap.append([0, i2, i1])
        T_cap = np.array(T_cap, dtype=np.int64)
        N_cap = compute_smooth_normals(P_cap, T_cap)
        mesh.add_raw(P_cap, N_cap, UV_cap, T_cap)


def sweep_curve(mesh, centerline, radii_z, radii_x, uv_rect, n_sides=14, twist_deg=None, cap0=True, cap1=True,
                flute_amp=0.0, flute_freq=6):
    pts = np.asarray(centerline, dtype=float)
    M = len(pts)
    rz = np.broadcast_to(np.asarray(radii_z, dtype=float), (M,))
    rx = np.broadcast_to(np.asarray(radii_x, dtype=float), (M,))
    tw = np.zeros(M) if twist_deg is None else np.radians(np.broadcast_to(np.asarray(twist_deg, dtype=float), (M,)))

    tangents = np.zeros_like(pts)
    for i in range(M):
        d = pts[min(i + 1, M - 1)] - pts[max(i - 1, 0)]
        ln = np.linalg.norm(d)
        tangents[i] = d / ln if ln > 1e-8 else np.array([0.0, 1.0, 0.0])

    t0 = tangents[0]
    ref = np.array([0.0, 0.0, 1.0])
    if abs(np.dot(t0, ref)) > 0.92:
        ref = np.array([0.0, 1.0, 0.0])
    u = ref - np.dot(ref, t0) * t0
    u /= np.linalg.norm(u)
    v = np.cross(t0, u)

    angles = np.linspace(0.0, 2.0 * math.pi, n_sides, endpoint=False)
    rings = np.zeros((M, n_sides, 3), dtype=float)
    for i in range(M):
        if i > 0:
            ti = tangents[i]
            u = u - np.dot(u, ti) * ti
            if np.linalg.norm(u) < 1e-6:
                u = np.cross(ti, v)
            u /= np.linalg.norm(u)
            v = np.cross(ti, u)
        ct, st = math.cos(tw[i]), math.sin(tw[i])
        ui = ct * u + st * v
        vi = -st * u + ct * v
        fl = 1.0 + flute_amp * np.cos(flute_freq * angles)
        for k, a in enumerate(angles):
            rings[i, k] = pts[i] + ui * (rz[i] * fl[k] * math.cos(a)) + vi * (rx[i] * fl[k] * math.sin(a))

    add_loft(mesh, rings, uv_rect, cap0=cap0, cap1=cap1)


def add_torus_ring(mesh, center_xyz, radius, tube_r_radial, tube_r_axial, uv_rect, axis='x',
                   n_seg=28, n_sides=8, tooth_amp=0.0, tooth_freq=12):
    cx, cy, cz = center_xyz
    angs = np.linspace(0.0, 2.0 * math.pi, n_seg + 1)
    side_angs = np.linspace(0.0, 2.0 * math.pi, n_sides, endpoint=False)
    rings = np.zeros((n_seg + 1, n_sides, 3), dtype=float)
    for i, th in enumerate(angs):
        ct, st = math.cos(th), math.sin(th)
        gear_mod = 1.0 + tooth_amp * max(-0.4, math.cos(tooth_freq * th))
        r_cur = radius * gear_mod
        if axis == 'x':
            rad_dir = np.array([0.0, ct, st])
            ax_dir = np.array([1.0, 0.0, 0.0])
        elif axis == 'y':
            rad_dir = np.array([ct, 0.0, st])
            ax_dir = np.array([0.0, 1.0, 0.0])
        else:
            rad_dir = np.array([ct, st, 0.0])
            ax_dir = np.array([0.0, 0.0, 1.0])
        c_pt = np.array([cx, cy, cz]) + rad_dir * r_cur
        for k, sa in enumerate(side_angs):
            rings[i, k] = c_pt + rad_dir * (tube_r_radial * math.cos(sa)) + ax_dir * (tube_r_axial * math.sin(sa))
    add_loft(mesh, rings, uv_rect, cap0=False, cap1=False)


def add_lathe(mesh, center_xyz, axis, hr_points, uv_rect, n_sides=24, cap0=False, cap1=False,
              flute_amp=0.0, flute_freq=12, flip=False, phase=0.0):
    ctr = np.asarray(center_xyz, dtype=float)
    basis = {
        'x': (np.array([1.0, 0.0, 0.0]), np.array([0.0, 1.0, 0.0]), np.array([0.0, 0.0, 1.0])),
        'y': (np.array([0.0, 1.0, 0.0]), np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0])),
        'z': (np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), np.array([0.0, 1.0, 0.0])),
    }[axis]
    ax_v, u_v, v_v = basis
    angles = np.linspace(0.0, 2.0 * math.pi, n_sides, endpoint=False) + phase
    rings = np.zeros((len(hr_points), n_sides, 3), dtype=float)
    for i, item in enumerate(hr_points):
        h, r = item[0], item[1]
        fl_w = item[2] if len(item) > 2 else 1.0
        c_i = ctr + ax_v * h
        for k, a in enumerate(angles):
            fl = 1.0 + (flute_amp * fl_w) * math.cos(flute_freq * (a - phase))
            rr = max(1e-4, r * fl)
            rings[i, k] = c_i + u_v * (rr * math.cos(a)) + v_v * (rr * math.sin(a))
    add_loft(mesh, rings, uv_rect, cap0=cap0, cap1=cap1, flip=flip)


def add_polar_disc(mesh, center_xyz, axis, r_outer, uv_rect, n_seg=26, n_rad=3, camber=0.0, flip_normal=False,
                   lobe_amp=0.0, lobe_freq=8):
    ctr = np.asarray(center_xyz, dtype=float)
    basis = {
        'x': (np.array([1.0, 0.0, 0.0]), np.array([0.0, 1.0, 0.0]), np.array([0.0, 0.0, 1.0])),
        'y': (np.array([0.0, 1.0, 0.0]), np.array([1.0, 0.0, 0.0]), np.array([0.0, 0.0, 1.0])),
        'z': (np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), np.array([0.0, 1.0, 0.0])),
    }[axis]
    n_dir, u_v, v_v = basis
    u0, v0, u1, v1 = uv_rect
    uc, vc = 0.5 * (u0 + u1), 0.5 * (v0 + v1)
    du, dv = 0.48 * (u1 - u0), 0.48 * (v1 - v0)

    angs = np.linspace(0.0, 2.0 * math.pi, n_seg, endpoint=False)
    r_fracs = np.linspace(1.0 / n_rad, 1.0, n_rad)

    P = [ctr + n_dir * camber]
    UV = [[uc, vc]]
    for rf in r_fracs:
        h_off = camber * (1.0 - rf * rf)
        for a in angs:
            ca, sa = math.cos(a), math.sin(a)
            lb = 1.0 + lobe_amp * (rf ** 1.5) * math.cos(lobe_freq * a)
            P.append(ctr + n_dir * h_off + u_v * (r_outer * rf * lb * ca) + v_v * (r_outer * rf * lb * sa))
            UV.append([uc + du * rf * ca, vc - dv * rf * sa])
    P = np.array(P, dtype=float)
    UV = np.array(UV, dtype=np.float32)

    T = []
    for k in range(n_seg):
        kn = (k + 1) % n_seg
        T.append([0, 1 + kn, 1 + k] if flip_normal else [0, 1 + k, 1 + kn])
    for ri in range(n_rad - 1):
        b0 = 1 + ri * n_seg
        b1 = 1 + (ri + 1) * n_seg
        for k in range(n_seg):
            kn = (k + 1) % n_seg
            if flip_normal:
                T.append([b0 + k, b1 + kn, b1 + k])
                T.append([b0 + k, b0 + kn, b1 + kn])
            else:
                T.append([b0 + k, b1 + k, b1 + kn])
                T.append([b0 + k, b1 + kn, b0 + kn])
    T = np.array(T, dtype=np.int64)
    fn0 = np.cross(P[T[0, 1]] - P[T[0, 0]], P[T[0, 2]] - P[T[0, 0]])
    want = -n_dir if flip_normal else n_dir
    if np.dot(fn0, want) < 0:
        T = T[:, [0, 2, 1]]
    N = compute_smooth_normals(P, T)
    mesh.add_raw(P, N, UV, T)


def add_sphere(mesh, center_xyz, r_xyz, uv_rect, n_lat=9, n_lon=14):
    ctr = np.asarray(center_xyz, dtype=float)
    rx, ry, rz = np.broadcast_to(np.asarray(r_xyz, dtype=float), (3,))
    lats = np.linspace(-0.485 * math.pi, 0.485 * math.pi, n_lat)
    angs = np.linspace(0.0, 2.0 * math.pi, n_lon, endpoint=False)
    rings = np.zeros((n_lat, n_lon, 3), dtype=float)
    for i, phi in enumerate(lats):
        cp, sp = math.cos(phi), math.sin(phi)
        for k, th in enumerate(angs):
            rings[i, k] = ctr + np.array([rx * cp * math.cos(th), ry * sp, rz * cp * math.sin(th)])
    add_loft(mesh, rings, uv_rect, cap0=True, cap1=True)


def add_oriented_box(mesh, center, size_xyz, uv_faces, R=None, subdiv=2):
    c = np.asarray(center, dtype=float)
    hx, hy, hz = 0.5 * np.asarray(size_xyz, dtype=float)
    R = np.eye(3) if R is None else np.asarray(R, dtype=float)

    def get_uv(key):
        return uv_faces.get(key, uv_faces['default']) if isinstance(uv_faces, dict) else uv_faces

    faces = [
        ('+x', [1, 0, 0], [hx, -hy, -hz], [0, 2 * hy, 0], [0, 0, 2 * hz]),
        ('-x', [-1, 0, 0], [-hx, hy, -hz], [0, -2 * hy, 0], [0, 0, 2 * hz]),
        ('+y', [0, 1, 0], [hx, hy, -hz], [-2 * hx, 0, 0], [0, 0, 2 * hz]),
        ('-y', [0, -1, 0], [-hx, -hy, -hz], [2 * hx, 0, 0], [0, 0, 2 * hz]),
        ('+z', [0, 0, 1], [-hx, -hy, hz], [2 * hx, 0, 0], [0, 2 * hy, 0]),
        ('-z', [0, 0, -1], [hx, -hy, -hz], [-2 * hx, 0, 0], [0, 2 * hy, 0]),
    ]
    P, N, UV, T = [], [], [], []
    S = max(1, int(subdiv))
    for key, nrm_loc, p0, du_v, dv_v in faces:
        u0, v0, u1, v1 = get_uv(key)
        base_i = len(P)
        nw = R @ np.asarray(nrm_loc, dtype=float)
        p0 = np.asarray(p0, dtype=float)
        du_v = np.asarray(du_v, dtype=float)
        dv_v = np.asarray(dv_v, dtype=float)
        for iv in range(S + 1):
            fv = iv / float(S)
            for iu in range(S + 1):
                fu = iu / float(S)
                P.append(c + R @ (p0 + fu * du_v + fv * dv_v))
                N.append(nw)
                UV.append([u0 + fu * (u1 - u0), v1 - fv * (v1 - v0)])
        stride = S + 1
        for iv in range(S):
            for iu in range(S):
                a = base_i + iv * stride + iu
                b = a + 1
                cc = a + stride + 1
                d = a + stride
                T.append([a, b, cc])
                T.append([a, cc, d])
    mesh.add_raw(P, N, UV, T)


def add_extruded_polygon_x(mesh, poly_yz, x_lo, x_hi, uv_front, uv_back, uv_side):
    """Extrude a closed 2D polygon [(y, z), ...] along X from x_lo (-X front) to x_hi (+X back)."""
    pts = np.asarray(poly_yz, dtype=float)
    K = len(pts)
    ymin, zmin = pts.min(0)
    ymax, zmax = pts.max(0)
    dy = max(1e-5, ymax - ymin)
    dz = max(1e-5, zmax - zmin)

    # Side wall via 2-ring loft
    rings = np.zeros((2, K, 3), dtype=float)
    rings[0, :, 0] = x_lo
    rings[0, :, 1:] = pts
    rings[1, :, 0] = x_hi
    rings[1, :, 1:] = pts
    add_loft(mesh, rings, uv_side, cap0=False, cap1=False)

    # Front (-X) and Back (+X) caps mapped cleanly onto uv_front / uv_back
    ctr = pts.mean(0)
    for is_back, xv, uvr in ((False, x_lo, uv_front), (True, x_hi, uv_back)):
        u0, v0, u1, v1 = uvr
        P = [[xv, ctr[0], ctr[1]]]
        # Map z -> u (left-to-right), -y -> v (top-to-bottom so -Y is image top!)
        UV = [[u0 + ((ctr[1] - zmin) / dz) * (u1 - u0), v0 + ((ctr[0] - ymin) / dy) * (v1 - v0)]]
        for yv, zv in pts:
            P.append([xv, yv, zv])
            uu = u0 + ((zv - zmin) / dz) * (u1 - u0)
            vv = v0 + ((yv - ymin) / dy) * (v1 - v0)
            UV.append([uu, vv])
        P = np.array(P, dtype=float)
        UV = np.array(UV, dtype=np.float32)
        T = [[0, 1 + k, 1 + ((k + 1) % K)] for k in range(K)]
        T = np.array(T, dtype=np.int64)
        fn = np.cross(P[T[0, 1]] - P[T[0, 0]], P[T[0, 2]] - P[T[0, 0]])
        want_x = 1.0 if is_back else -1.0
        if fn[0] * want_x < 0:
            T = T[:, [0, 2, 1]]
        N = np.tile(np.array([[want_x, 0.0, 0.0]]), (len(P), 1))
        mesh.add_raw(P, N, UV, T)


def add_blade_loft(mesh, spine_yz, edge_yz, thick_x, uv_rect, fuller=0.22, diamond_sharp=0.06):
    """Sculpt a beveled single- or double-edged blade in the Y-Z plane (spine_yz -> -Z, edge_yz -> +Z)."""
    sp = np.asarray(spine_yz, dtype=float)
    ed = np.asarray(edge_yz, dtype=float)
    M = len(sp)
    th = np.broadcast_to(np.asarray(thick_x, dtype=float), (M,))
    K = 10
    rings = np.zeros((M, K, 3), dtype=float)
    for i in range(M):
        zs, ys = sp[i]
        ze, ye = ed[i]
        dz, dy = ze - zs, ye - ys
        hx = 0.5 * th[i]
        prof = [
            (1.00, 0.00),
            (0.76, 0.72),
            (0.54, 1.00 - fuller),
            (0.32, 0.96),
            (0.08, 0.85 * (1.0 - diamond_sharp)),
            (0.00, 0.65 * (1.0 - 2.0 * diamond_sharp) if diamond_sharp < 0.3 else 0.0),
            (0.08, -0.85 * (1.0 - diamond_sharp)),
            (0.32, -0.96),
            (0.54, -(1.00 - fuller)),
            (0.76, -0.72),
        ]
        for k, (tf, xf) in enumerate(prof):
            rings[i, k] = [hx * xf, ys + tf * dy, zs + tf * dz]
    add_loft(mesh, rings, uv_rect, cap0=True, cap1=True)


def add_bite_stage_patch(mesh, eval_fn, s0_fn, s1_fn, uv_top, uv_bot, uv_crumb,
                         cap_s0_crumb=True, cap_s1_crumb=True, n_u=17, n_s=7, top_axis=1):
    """Sculpt one seamless progressive bite chunk over u in [-1..1] and s in [s0(u)..s1(u)]."""
    us = np.linspace(-1.0, 1.0, n_u)
    t_s = np.linspace(0.0, 1.0, n_s)
    tu0, tv0, tu1, tv1 = uv_top
    bu0, bv0, bu1, bv1 = uv_bot
    cu0, cv0, cu1, cv1 = uv_crumb

    for is_top, uv_r in ((True, (tu0, tv0, tu1, tv1)), (False, (bu0, bv0, bu1, bv1))):
        ru0, rv0, ru1, rv1 = uv_r
        P_grid = np.zeros((n_s, n_u, 3), dtype=float)
        UV_grid = np.zeros((n_s, n_u, 2), dtype=np.float32)
        for i, ts in enumerate(t_s):
            for j, u in enumerate(us):
                s = s0_fn(u) * (1.0 - ts) + s1_fn(u) * ts
                pt_t, pt_b, (un, vn) = eval_fn(u, s)
                P_grid[i, j] = pt_t if is_top else pt_b
                UV_grid[i, j] = [ru0 + un * (ru1 - ru0), rv1 - vn * (rv1 - rv0)]
        P_f = P_grid.reshape(-1, 3)
        UV_f = UV_grid.reshape(-1, 2)
        T_list = []
        for i in range(n_s - 1):
            for j in range(n_u - 1):
                a = i * n_u + j
                b = a + 1
                c = (i + 1) * n_u + j + 1
                d = (i + 1) * n_u + j
                if is_top:
                    T_list.append([a, b, c])
                    T_list.append([a, c, d])
                else:
                    T_list.append([a, c, b])
                    T_list.append([a, d, c])
        T_arr = np.array(T_list, dtype=np.int64)
        mid_t = T_arr[len(T_arr) // 2]
        fn_m = np.cross(P_f[mid_t[1]] - P_f[mid_t[0]], P_f[mid_t[2]] - P_f[mid_t[0]])
        want_sgn = 1.0 if is_top else -1.0
        if fn_m[top_axis] * want_sgn < 0:
            T_arr = T_arr[:, [0, 2, 1]]
        N_f = compute_smooth_normals(P_f, T_arr)
        mesh.add_raw(P_f, N_f, UV_f, T_arr)

    for is_front, do_cap, s_fn in ((False, cap_s0_crumb, s0_fn), (True, cap_s1_crumb, s1_fn)):
        if not do_cap:
            continue
        Pw, UVw = [], []
        for j, u in enumerate(us):
            s = s_fn(u)
            pt_t, pt_b, _ = eval_fn(u, s)
            uu = cu0 + 0.5 * (u + 1.0) * (cu1 - cu0)
            Pw.append(pt_b)
            UVw.append([uu, cv1])
            Pw.append(0.5 * (pt_b + pt_t) + np.array([0.0, 0.0, (0.0014 if is_front else -0.0014) * (1.0 - u * u)]))
            UVw.append([uu, 0.5 * (cv0 + cv1)])
            Pw.append(pt_t)
            UVw.append([uu, cv0])
        Pw = np.array(Pw, dtype=float)
        UVw = np.array(UVw, dtype=np.float32)
        Tw = []
        for j in range(n_u - 1):
            b0, m0, t0 = 3 * j, 3 * j + 1, 3 * j + 2
            b1, m1, t1 = 3 * (j + 1), 3 * (j + 1) + 1, 3 * (j + 1) + 2
            Tw.extend([[b0, b1, m1], [b0, m1, m0], [m0, m1, t1], [m0, t1, t0]])
        Tw = np.array(Tw, dtype=np.int64)
        mid_w = Tw[len(Tw) // 2]
        fn_w = np.cross(Pw[mid_w[1]] - Pw[mid_w[0]], Pw[mid_w[2]] - Pw[mid_w[0]])
        want_z = 1.0 if is_front else -1.0
        if fn_w[2] * want_z < 0:
            Tw = Tw[:, [0, 2, 1]]
        Nw = compute_smooth_normals(Pw, Tw)
        mesh.add_raw(Pw, Nw, UVw, Tw)


def single_node_scene(pid, mesh_obj):
    return {
        'root_name': pid,
        'root_mesh': mesh_obj.finalize(),
        'children': [],
    }


def make_tassel_subtree(attach_xyz, l1, l2, mesh_seg1, mesh_seg2):
    """Exact 3-node Verlet tassel child subtree matching 50-figure.js:2217:
       - Tassel_0: translation=attach_xyz, extras={'l1': l1, 'l2': l2}, mesh strictly along +Z [0 .. +l1]
       - Tassel_0_tip (child of Tassel_0): translation=[0, 0, l1], mesh strictly along +Z [0 .. +l2]
    """
    return {
        'name': 'Tassel_0',
        'mesh': mesh_seg1.finalize(),
        'translation': [round(float(x), 6) for x in attach_xyz],
        'extras': {'l1': round(float(l1), 4), 'l2': round(float(l2), 4)},
        'children': [
            {
                'name': 'Tassel_0_tip',
                'mesh': mesh_seg2.finalize(),
                'translation': [0.0, 0.0, round(float(l1), 6)],
                'extras': None,
                'children': [],
            }
        ],
    }


def flatten_scene_meshes(scene_spec, hidden_names=None, pose_tassels_down=False):
    hidden = set(hidden_names or ())
    Ps, Ns, UVs, Ts = [], [], [], []
    v_off = [0]

    def visit(name, mesh_tup, tr_parent, R_parent, children):
        if name in hidden:
            return
        R_cur = R_parent
        if pose_tassels_down and name == 'Tassel_0':
            R_cur = rot_x(82.0) @ rot_y(10.0)
        elif pose_tassels_down and name == 'Tassel_0_tip':
            R_cur = R_parent @ rot_x(6.0)
        if mesh_tup is not None:
            Pm, Nm, UVm, Tm = mesh_tup
            Pw = Pm @ R_cur.T + tr_parent
            Nw = Nm @ R_cur.T
            Nw /= np.maximum(np.linalg.norm(Nw, axis=1, keepdims=True), 1e-8)
            Ps.append(Pw)
            Ns.append(Nw)
            UVs.append(UVm)
            Ts.append(Tm + v_off[0])
            v_off[0] += len(Pm)
        for ch in (children or ()):
            c_tr = np.asarray(ch.get('translation', [0.0, 0.0, 0.0]), dtype=float)
            visit(ch['name'], ch.get('mesh'), tr_parent + (R_cur @ c_tr), R_cur, ch.get('children', []))

    visit(scene_spec['root_name'], scene_spec.get('root_mesh'),
          np.zeros(3, dtype=float), np.eye(3, dtype=float), scene_spec.get('children', []))
    if not Ps:
        return np.zeros((0, 3)), np.zeros((0, 3)), np.zeros((0, 2), dtype=np.float32), np.zeros((0, 3), dtype=np.int64)
    return np.vstack(Ps), np.vstack(Ns), np.zeros((0, 2), dtype=np.float32) if not UVs else np.vstack(UVs), np.vstack(Ts)


def write_bespoke_prop_glb(path, pid, scene_spec, tex_blobs):
    """Write single-node or recursive multi-node glTF 2.0 binary (.glb) with Lengyel TANGENT & zero NaNs."""
    g = glbio.GlbWriter()
    g.j['asset']['generator'] = 'core/charactermodels/tools/build_rift_dalab_fell_kimr_props.py'
    mime = tex_blobs.get('mime', 'image/jpeg')
    imgs, texs = [], []

    def add_tex(raw_bytes):
        imgs.append({'bufferView': g.view(raw_bytes), 'mimeType': mime})
        texs.append({'source': len(imgs) - 1, 'sampler': 0})
        return {'index': len(texs) - 1}

    mat = {
        'name': 'prop.' + pid,
        'doubleSided': True,
        'pbrMetallicRoughness': {
            'metallicFactor': tex_blobs['metallicFactor'],
            'roughnessFactor': tex_blobs['roughnessFactor'],
            'baseColorTexture': add_tex(tex_blobs['base']),
            'metallicRoughnessTexture': add_tex(tex_blobs['mr']),
        },
        'normalTexture': add_tex(tex_blobs['nrm']),
    }
    if 'emissive' in tex_blobs:
        mat['emissiveTexture'] = add_tex(tex_blobs['emissive'])
        mat['emissiveFactor'] = [1.0, 1.0, 1.0]

    g.j['images'] = imgs
    g.j['textures'] = texs
    g.j['samplers'] = [{'magFilter': 9729, 'minFilter': 9987, 'wrapS': 10497, 'wrapT': 10497}]
    g.j['materials'] = [mat]

    meshes = []
    nodes = []

    def append_mesh(mname, Pm, Nm, UVm, Tm):
        Tan = compute_lengyel_tangents(Pm, Nm, UVm, Tm)
        prim = {
            'attributes': {
                'POSITION': g.acc(Pm.astype(np.float32), 'VEC3', 34962, minmax=True),
                'NORMAL': g.acc(Nm.astype(np.float32), 'VEC3', 34962),
                'TEXCOORD_0': g.acc(UVm.astype(np.float32), 'VEC2', 34962),
                'TANGENT': g.acc(Tan.astype(np.float32), 'VEC4', 34962),
            },
            'indices': g.acc(Tm.reshape(-1).astype(np.uint32), 'SCALAR', 34963),
            'material': 0,
        }
        meshes.append({'name': mname, 'primitives': [prim]})
        return len(meshes) - 1

    def emit_node(name, mesh_tup, tr, extras, children):
        nd = {'name': name}
        if mesh_tup is not None:
            Pm, Nm, UVm, Tm = mesh_tup
            nd['mesh'] = append_mesh(name + '_mesh', Pm, Nm, UVm, Tm)
        if tr is not None and any(abs(float(x)) > 1e-7 for x in tr):
            nd['translation'] = [round(float(x), 6) for x in tr]
        if extras is not None:
            nd['extras'] = extras
        my_idx = len(nodes)
        nodes.append(nd)
        if children:
            nd['children'] = [
                emit_node(ch['name'], ch.get('mesh'), ch.get('translation'), ch.get('extras'), ch.get('children', []))
                for ch in children
            ]
        return my_idx

    emit_node(scene_spec['root_name'], scene_spec.get('root_mesh'), None, None, scene_spec.get('children', []))
    g.j['meshes'] = meshes
    g.j['nodes'] = nodes
    g.j['scenes'], g.j['scene'] = [{'nodes': [0]}], 0
    with open(path, 'wb') as f:
        f.write(g.bytes())


def prop_entry(pid, label, hand, grip, people, culture_label, subset, kind='tool', **kw):
    e = {
        'id': pid,
        'label': label,
        'hand': hand,
        'kind': kind,
        'glb': f'pieces/props/{pid}.glb',
        'grip': grip,
        'people': people,
        'culture_label': culture_label,
        'subset': subset,
        'src': SRC_TAG,
    }
    e.update(kw)
    return e


def build_sip_children(cx, cz, levels_yr, uv_liq, froth_ring=True, garnish_fn=None):
    children = []
    for s_name, y_lvl, r_lvl, stg in levels_yr:
        ms = SculptMesh()
        add_polar_disc(ms, [0.0, 0.0, 0.0], 'y', r_lvl, uv_liq, n_seg=24, n_rad=3, camber=0.0014)
        if froth_ring:
            add_torus_ring(ms, [0.0, 0.0007, 0.0], max(0.004, r_lvl - 0.0012), 0.0014, 0.0011, uv_liq,
                           axis='y', n_seg=24, n_sides=6)
        if garnish_fn is not None and stg == 0:
            garnish_fn(ms, r_lvl)
        children.append({
            'name': s_name,
            'mesh': ms.finalize(),
            'translation': [round(float(cx), 6), round(float(y_lvl), 6), round(float(cz), 6)],
            'extras': {'stage': stg, 'edible': 'drink'},
            'children': [],
        })
    return children


# ==============================================================================
# Cultural Graphic Motif Generators (Lizardmen, Dalab, Fellgangs, Kimr)
# ==============================================================================
def draw_squared_spiral_unit(d, cx, cy, half_s, col, width=4, chirality=1, fractured=False):
    """Draw one Shang/Ophidian squared leiwen spiral unit; if fractured=True, introduce 1 deliberate Lie break."""
    s = float(half_s)
    ch = 1.0 if chirality >= 0 else -1.0
    pts = [
        (cx - ch * s, cy - s),
        (cx + ch * s, cy - s),
        (cx + ch * s, cy + s),
        (cx - ch * 0.72 * s, cy + s),
        (cx - ch * 0.72 * s, cy - 0.56 * s),
        (cx + ch * 0.52 * s, cy - 0.56 * s),
        (cx + ch * 0.52 * s, cy + 0.44 * s),
        (cx - ch * 0.24 * s, cy + 0.44 * s),
        (cx - ch * 0.24 * s, cy - 0.10 * s),
        (cx + ch * 0.06 * s, cy - 0.10 * s),
    ]
    for i in range(len(pts) - 1):
        if fractured and i == 4:
            # The deliberate single fracture (The Lie, DESIGN.md §2.2): offset and slash-break!
            d.line([(pts[i][0] + 5, pts[i][1] - 7), (pts[i + 1][0] - 4, pts[i + 1][1] + 6)], fill=col, width=width)
            continue
        d.line([pts[i], pts[i + 1]], fill=col, width=width)


def draw_leiwen_band(d, x0, y0, x1, y1, col=(218, 178, 94, 240), bg_col=None, n_units=7, fracture_idx=3):
    """Draw a paired-chirality Shang leiwen thunder-spiral frieze with EXACTLY ONE deliberate fracture (The Lie)."""
    if bg_col is not None:
        d.rectangle([x0, y0, x1, y1], fill=bg_col)
    d.line([(x0, y0), (x1, y0)], fill=col, width=4)
    d.line([(x0, y1), (x1, y1)], fill=col, width=4)
    cell_w = (x1 - x0) / float(max(1, n_units))
    half_s = 0.38 * min(cell_w, (y1 - y0))
    ym = 0.5 * (y0 + y1)
    for k in range(n_units):
        xc = x0 + (k + 0.5) * cell_w
        chir = 1 if (k % 2 == 0) else -1
        draw_squared_spiral_unit(d, xc, ym, half_s, col, width=3, chirality=chir, fractured=(k == fracture_idx))


def draw_taotie_mask(d, cx, cy, half_w, half_h, bronze_hi=(232, 192, 104, 245),
                     verd=(54, 138, 116, 225), dark=(28, 22, 18, 240), spiral_eyes=True):
    """Draw a bilateral Shang/Zhou taotie mask that dissolves into angular leiwen flanges (never reptilian portraits)."""
    # Central flanged nose bridge
    d.rectangle([cx - 8, cy - int(half_h * 0.85), cx + 8, cy + int(half_h * 0.78)], fill=bronze_hi, outline=dark, width=2)
    for yn in np.linspace(cy - half_h * 0.72, cy + half_h * 0.65, 5):
        d.rectangle([cx - 14, int(yn) - 4, cx + 14, int(yn) + 4], fill=bronze_hi, outline=dark, width=1)
    # Bilateral C-horns, squared leiwen cheeks & spiral-eye oculi
    for sgn in (-1, 1):
        # Curving squared horn crest
        pts_h = [
            (cx + sgn * 16, cy - int(half_h * 0.55)),
            (cx + sgn * int(half_w * 0.88), cy - int(half_h * 0.82)),
            (cx + sgn * int(half_w * 0.92), cy - int(half_h * 0.28)),
            (cx + sgn * int(half_w * 0.52), cy - int(half_h * 0.32)),
        ]
        d.line(pts_h, fill=bronze_hi, width=7)
        # Cheek flange spiral
        draw_squared_spiral_unit(d, cx + sgn * int(half_w * 0.62), cy + int(half_h * 0.34),
                                 int(min(half_w, half_h) * 0.28), verd, width=4, chirality=sgn)
        # Eye oculus
        ex, ey = cx + sgn * int(half_w * 0.42), cy - int(half_h * 0.05)
        er = int(min(half_w, half_h) * 0.22)
        d.rectangle([ex - er - 4, ey - er, ex + er + 4, ey + er], fill=dark, outline=bronze_hi, width=4)
        if spiral_eyes:
            draw_squared_spiral_unit(d, ex, ey, int(er * 0.72), bronze_hi, width=3, chirality=sgn)
        else:
            d.ellipse([ex - 6, ey - 6, ex + 6, ey + 6], fill=bronze_hi)
        # Split fang jaw
        d.polygon([
            (cx + sgn * 14, cy + int(half_h * 0.55)),
            (cx + sgn * int(half_w * 0.46), cy + int(half_h * 0.55)),
            (cx + sgn * int(half_w * 0.32), cy + int(half_h * 0.86)),
        ], fill=bronze_hi, outline=dark)


def draw_tiwanaku_stepped_fret(d, x0, y0, x1, y1, cream=(244, 236, 214, 245),
                               turq=(48, 184, 174, 235), terra=(178, 62, 42, 235)):
    """Draw Dalab's canonical Tiwanaku stepped-fret meander band in cream, terracotta & turquoise."""
    d.rectangle([x0, y0, x1, y1], fill=terra)
    d.line([(x0, y0), (x1, y0)], fill=cream, width=4)
    d.line([(x0, y1), (x1, y1)], fill=cream, width=4)
    h = y1 - y0
    step_w = max(36, int(h * 1.35))
    for xc in range(x0 + step_w // 2, x1 - step_w // 3, step_w):
        s = int(h * 0.36)
        ym = (y0 + y1) // 2
        pts = [
            (xc - s, ym + s), (xc - s, ym), (xc - s // 2, ym), (xc - s // 2, ym - s),
            (xc + s, ym - s), (xc + s, ym + s // 2), (xc, ym + s // 2), (xc, ym),
        ]
        d.rectangle([xc - s + 4, ym - s + 4, xc + s - 4, ym + s - 4], fill=turq)
        d.line(pts, fill=cream, width=4)


def draw_kimr_tapuat_labyrinth(d, cx, cy, r_max, line_col=(34, 28, 24, 245), accent_col=(156, 59, 35, 235)):
    """Draw the classical 7-ring Hopi tapu'at labyrinth (KIMR.md §5 — NEVER Celtic knotwork/spirals!)."""
    # 7 concentric broken labyrinth circuits + central cross-seed
    for k in range(1, 8):
        rk = int(r_max * (k / 7.0))
        gap_deg = 16 if k % 2 == 1 else -16
        start_a = -78 + (k % 2) * 8
        end_a = 258 + (k % 2) * 8
        col = accent_col if k in (3, 6) else line_col
        d.arc([cx - rk, cy - rk, cx + rk, cy + rk], start_a + gap_deg, end_a + gap_deg, fill=col, width=5)
    # Cross-walls & entrance throat at bottom (+Y in image, so top -Y stays free for the Aurochs head!)
    d.line([(cx, cy - int(r_max * 0.28)), (cx, cy + r_max)], fill=line_col, width=6)
    d.line([(cx - int(r_max * 0.42), cy), (cx + int(r_max * 0.42), cy)], fill=line_col, width=5)
    for sx, sy in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        px, py = cx + sx * int(r_max * 0.16), cy + sy * int(r_max * 0.16)
        d.ellipse([px - 4, py - 4, px + 4, py + 4], fill=accent_col)


def draw_kimr_aurochs_head(d, cx, cy, scale, horn_col=(34, 28, 24, 248), skull_col=(236, 229, 211, 248),
                           ochre_col=(156, 59, 35, 240)):
    """Draw the frontal Kimr Awrog head emblem: horns raised into a high lyre, frontal skull, two eye dots (KIMR.md §5)."""
    s = float(scale)
    # Sweeping lyre horns rising toward -Y (top of canvas)
    for sgn in (-1, 1):
        pts = [
            (cx + sgn * int(0.24 * s), cy - int(0.18 * s)),
            (cx + sgn * int(0.88 * s), cy - int(0.42 * s)),
            (cx + sgn * int(1.06 * s), cy - int(0.95 * s)),
            (cx + sgn * int(0.68 * s), cy - int(1.32 * s)),
        ]
        d.line(pts, fill=horn_col, width=max(5, int(0.16 * s)))
    # Frontal bucranium wedge
    d.polygon([
        (cx - int(0.34 * s), cy - int(0.24 * s)),
        (cx + int(0.34 * s), cy - int(0.24 * s)),
        (cx + int(0.16 * s), cy + int(0.46 * s)),
        (cx - int(0.16 * s), cy + int(0.46 * s)),
    ], fill=skull_col, outline=horn_col, width=4)
    # Red-ochre brow bar & two eye dots
    d.line([(cx - int(0.26 * s), cy - int(0.10 * s)), (cx + int(0.26 * s), cy - int(0.10 * s))],
           fill=ochre_col, width=max(3, int(0.08 * s)))
    for sgn in (-1, 1):
        ex, ey = cx + sgn * int(0.16 * s), cy + int(0.05 * s)
        d.ellipse([ex - 4, ey - 4, ex + 4, ey + 4], fill=horn_col)


def draw_kimr_stepped_terrace_band(d, x0, y0, x1, y1, char_col=(34, 28, 24, 248),
                                   ochre_col=(156, 59, 35, 240), kaolin_col=(236, 229, 211, 245)):
    """Draw Mimbres / Pueblo stepped-cloud terrace border band (KIMR.md §5)."""
    d.rectangle([x0, y0, x1, y1], fill=kaolin_col)
    d.line([(x0, y0), (x1, y0)], fill=char_col, width=4)
    d.line([(x0, y1), (x1, y1)], fill=char_col, width=4)
    h = y1 - y0
    tw = max(40, int(h * 1.5))
    for k, xc in enumerate(range(x0 + tw // 2, x1 - tw // 4, tw)):
        col = char_col if k % 2 == 0 else ochre_col
        s1, s2, s3 = int(tw * 0.42), int(tw * 0.28), int(tw * 0.14)
        h1, h2 = y1 - int(h * 0.34), y1 - int(h * 0.66)
        poly = [
            (xc - s1, y1 - 3), (xc - s1, h1), (xc - s2, h1), (xc - s2, h2),
            (xc - s3, h2), (xc - s3, y0 + 5), (xc + s3, y0 + 5), (xc + s3, h2),
            (xc + s2, h2), (xc + s2, h1), (xc + s1, h1), (xc + s1, y1 - 3),
        ]
        d.polygon(poly, fill=col)


# ==============================================================================
# GROUP 1A — Lizardmen (`lizardmen` — 9 Props: Strictly Bronze, Chitin, Bone, Lacquer, Reed)
# ==============================================================================
def build_01_liz_oracle_bone_stylus_slab():
    """#01 liz_oracle_bone_stylus_slab (L, flat, upright:[1,0,0], Slot_Seal_0 -> liz_leiwen_stamp_seal):
       0.24x0.18x0.07 m oxblood-lacquered hexapod plastron with 5-glyph leiwen columns + cast-bronze stamp."""
    atlas = PbrAtlas1024()
    # Top Hero: Oxblood- & ebony-lacquered hexapod plastron incised with 5 columns of angular Shang/Ophidian Coil glyphs!
    atlas.set_hero_base('wood.lacquer.crimson', tint=(0.86, 0.24, 0.20), contrast=1.22,
                        rough_bias=-0.34, rough_scale=0.52, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    im_m = Image.new('L', (512, 512), 8)
    d = ImageDraw.Draw(im)
    dm = ImageDraw.Draw(im_m)
    bone_inc = (234, 224, 196, 240)
    ebony = (22, 18, 16, 235)
    verd = (68, 162, 134, 230)
    d.rectangle([16, 16, 496, 496], outline=ebony, width=14)
    draw_leiwen_band(d, 26, 26, 486, 78, col=verd, bg_col=ebony, n_units=7, fracture_idx=2)
    draw_leiwen_band(d, 26, 434, 486, 486, col=verd, bg_col=ebony, n_units=7, fracture_idx=4)
    dm.rectangle([26, 26, 486, 78], fill=190)
    dm.rectangle([26, 434, 486, 486], fill=190)
    # 5 vertical columns of the 5 Ophidian base glyphs (serpent, memory, node, Coil, fracture)
    col_xs = np.linspace(78, 434, 5)
    for ci, cx_g in enumerate(col_xs):
        cx_i = int(cx_g)
        if ci < 4:
            d.line([(cx_i + 44, 92), (cx_i + 44, 420)], fill=ebony, width=3)
        for ri, cy_g in enumerate(np.linspace(124, 388, 5)):
            cy_i = int(cy_g)
            kind = (ci * 3 + ri) % 5
            if kind == 0:  # Coil squared spiral
                draw_squared_spiral_unit(d, cx_i, cy_i, 19, bone_inc, width=3, chirality=(1 if ri % 2 == 0 else -1))
            elif kind == 1:  # Serpent angular zigzag
                d.line([(cx_i - 16, cy_i - 14), (cx_i + 14, cy_i - 4), (cx_i - 14, cy_i + 6), (cx_i + 16, cy_i + 16)],
                       fill=bone_inc, width=3)
            elif kind == 2:  # Temporal node (rhombus + cross)
                d.polygon([(cx_i, cy_i - 18), (cx_i + 18, cy_i), (cx_i, cy_i + 18), (cx_i - 18, cy_i)],
                          outline=bone_inc, width=3)
                d.ellipse([cx_i - 4, cy_i - 4, cx_i + 4, cy_i + 4], fill=verd)
            elif kind == 3:  # Memory paired brackets
                d.rectangle([cx_i - 16, cy_i - 15, cx_i + 16, cy_i + 15], outline=bone_inc, width=3)
                d.rectangle([cx_i - 8, cy_i - 7, cx_i + 8, cy_i + 7], outline=bone_inc, width=2)
            else:  # Fracture / The Lie
                draw_squared_spiral_unit(d, cx_i, cy_i, 18, verd, width=3, chirality=1, fractured=True)
    atlas.overlay_hero_art(im, bump_strength=3.6, met_pil=im_m, rough_val=0.26, half='top')

    # Bottom Hero: Square Mohenjo-daro / Shang bronze stamp-seal face with deeply cast Coil labyrinth!
    atlas.set_hero_base('metal.bronze.verdigris', tint=(1.05, 1.02, 0.88), contrast=1.22, metallic=0.88,
                        rough_bias=-0.20, repeat_y=1.0, repeat_x=1.0, half='bot')
    sm_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sm_im)
    sd.rectangle([32, 32, 480, 480], outline=(238, 198, 108, 248), width=18)
    draw_taotie_mask(sd, 256, 256, 175, 175, spiral_eyes=True)
    atlas.overlay_hero_art(sm_im, met_val=0.90, rough_val=0.28, bump_strength=4.0, half='bot')

    uv_bone = atlas.set_slot(0, 'bone.ossuary', tint=(0.98, 0.94, 0.84), contrast=1.16, rough_bias=-0.10)
    uv_chitin = atlas.set_slot(1, 'chitin.shroudant.bronze', tint=(0.56, 0.24, 0.18), metallic=0.08, rough_bias=-0.24)
    uv_bronze = atlas.set_slot(2, 'metal.bronze.cast', tint=(1.12, 0.94, 0.56), metallic=0.92, rough_bias=-0.28)
    uv_verd = atlas.set_slot(3, 'metal.bronze.verdigris', tint=(0.82, 1.08, 0.96), metallic=0.78, rough_bias=-0.12)
    uv_wax = atlas.set_slot(4, 'wood.lacquer.crimson', tint=(1.08, 0.20, 0.16), rough_bias=-0.25)

    # Rests on LeftHand open palm (+X up): 0.24 m along Y ([-0.12..+0.12]), 0.18 m along Z ([-0.09..+0.09]), x = +0.004..+0.072
    m = SculptMesh()
    # Curved hexapod plastron shell base (bone underside + oxblood lacquered glyph top)
    ys = np.linspace(-0.120, 0.120, 13)
    rings_pl = np.zeros((13, 16, 3), dtype=float)
    for i, yv in enumerate(ys):
        uy = yv / 0.120
        wz = 0.090 * (1.0 - 0.16 * (uy ** 4))
        for k, a in enumerate(np.linspace(0.0, 2.0 * math.pi, 16, endpoint=False)):
            ca, sa = math.cos(a), math.sin(a)
            arch = 0.005 * (1.0 - ca * ca)
            xv = 0.017 + 0.011 * sa + arch
            rings_pl[i, k] = [xv, yv, wz * ca]
    add_loft(m, rings_pl, uv_chitin, cap0=True, cap1=True)
    # Inset flat lacquered oracle-bone inscription tablet face on +X
    add_oriented_box(m, [0.026, 0.0, -0.006], [0.008, 0.214, 0.146],
                     {'default': uv_bone, '+x': PbrAtlas1024.UV_HERO_TOP}, subdiv=3)

    # 7 odd-count hexapod-rib edge clasps in patinated bronze along Z=-0.088 & +0.088
    for ky, y_cl in enumerate(np.linspace(-0.096, 0.096, 7)):
        z_side = -0.086 if ky % 2 == 0 else 0.086
        add_oriented_box(m, [0.022, y_cl, z_side], [0.020, 0.014, 0.016], uv_verd, subdiv=1)

    # Carved bone burin stylus cradled along the +Z rim (x = 0.035, z = +0.076, y = -0.105..+0.105)
    add_lathe(m, [0.036, 0.0, 0.076], 'y', [
        (-0.106, 0.0010), (-0.072, 0.0048), (0.045, 0.0058), (0.082, 0.0042), (0.104, 0.0072), (0.110, 0.0020),
    ], uv_bone, n_sides=12, cap0=True, cap1=True)
    for yr in (-0.068, 0.052):
        add_torus_ring(m, [0.036, yr, 0.076], 0.0062, 0.0015, 0.0020, uv_bronze, axis='y', n_seg=12, n_sides=6)
    # Recessed oxblood lacquer-clay seal bed at [+0.031, +0.068, -0.042]
    add_lathe(m, [0.029, 0.068, -0.042], 'x', [(0.0, 0.025), (0.005, 0.023)], uv_wax, n_sides=16, cap1=True)

    # Detachable Slot_Seal_0 -> liz_leiwen_stamp_seal: square cast-bronze Mohenjo-daro/Shang stamp seal w/ taotie loop knob!
    m_seal = SculptMesh()
    add_oriented_box(m_seal, [0.008, 0.0, 0.0], [0.016, 0.040, 0.040],
                     {'default': uv_bronze, '-x': PbrAtlas1024.UV_HERO_BOT, '+x': PbrAtlas1024.UV_HERO_BOT}, subdiv=2)
    add_oriented_box(m_seal, [0.020, 0.0, 0.0], [0.010, 0.026, 0.026], uv_verd, subdiv=1)
    add_torus_ring(m_seal, [0.030, 0.0, 0.0], 0.011, 0.0032, 0.0032, uv_bronze, axis='z', n_seg=16, n_sides=6)

    scene = {
        'root_name': 'OracleBoneSlab',
        'root_mesh': m.finalize(),
        'children': [{
            'name': 'Slot_Seal_0',
            'mesh': m_seal.finalize(),
            'translation': [0.033, 0.068, -0.042],
            'extras': {'slot': 'seal_0', 'prop_id': 'liz_leiwen_stamp_seal'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'liz_oracle_bone_stylus_slab',
        'Tender Caste Oxblood-Lacquered Hexapod Plastron Tablet, Bone Stylus & Leiwen Bronze Stamp',
        'L', 'flat', 'lizardmen', 'Lizardmen', 'Lizardmen Shang-Bronze & Chitin Props',
        upright=[1, 0, 0],
        slots={'Slot_Seal_0': 'liz_leiwen_stamp_seal'},
    )
    return scene, atlas.encode_blobs(), entry


def build_02_liz_bronze_salt_rake_adze():
    """#02 liz_bronze_salt_rake_adze (R, fist): 0.22x0.14x1.18 m bound-reed & bone haft
       with 7-tooth cast-bronze Skink halite pan rake + rear salt-crust adze blade."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('metal.bronze.verdigris', tint=(0.98, 1.04, 0.90), contrast=1.22, metallic=0.88,
                        rough_bias=-0.18, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    draw_leiwen_band(d, 16, 48, 496, 168, col=(234, 192, 98, 245), bg_col=(36, 58, 48, 220), n_units=7, fracture_idx=1)
    draw_taotie_mask(d, 256, 330, 180, 120, spiral_eyes=False)
    atlas.overlay_hero_art(im, met_val=0.88, rough_val=0.28, bump_strength=3.8, half='top')

    uv_reed = atlas.set_slot(0, 'reed.bundle', tint=(0.92, 0.78, 0.52), contrast=1.24, rough_bias=0.04, repeat=2.0)
    uv_bone = atlas.set_slot(1, 'bone.ossuary', tint=(0.96, 0.92, 0.82), contrast=1.15)
    uv_lacq = atlas.set_slot(2, 'wood.lacquer.crimson', tint=(0.82, 0.18, 0.14), rough_bias=-0.30)
    uv_bronze = atlas.set_slot(3, 'metal.bronze.cast', tint=(1.14, 0.92, 0.52), metallic=0.92, rough_bias=-0.30)
    uv_salt = atlas.set_slot(4, 'rock.halite.cut', tint=(1.04, 1.02, 0.98), rough_bias=-0.08)

    # Total H = 1.18 m: y = -0.440 .. +0.740 m
    m = SculptMesh()
    # Bundled 7-reed & bone-core shaft (flute_freq=7 odd count!)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.415, 0.015, 1.0), (-0.200, 0.017, 1.0), (0.000, 0.018, 0.7),
        (0.350, 0.017, 1.0), (0.640, 0.019, 1.0), (0.685, 0.021, 0.4),
    ], uv_reed, n_sides=21, cap0=True, cap1=True, flute_amp=0.09, flute_freq=7)
    # Carved hexapod-bone butt spike (-0.440..-0.405) + 7 odd-count oxblood-lacquered sinew bindings
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(-0.440, 0.003), (-0.422, 0.019), (-0.402, 0.017)], uv_bone, n_sides=14, cap0=True)
    for yb in np.linspace(-0.34, 0.56, 7):
        add_torus_ring(m, [0.0, yb, 0.0], 0.0185, 0.0028, 0.0055, uv_lacq, axis='y', n_seg=18, n_sides=6)

    # Heavy cast-bronze leiwen socket at y = +0.645..+0.735
    add_oriented_box(m, [0.0, 0.692, 0.0], [0.048, 0.088, 0.054],
                     {'default': PbrAtlas1024.UV_HERO_TOP}, subdiv=2)
    # Rear (-Z) bevelled halite-breaking adze blade (z = -0.024 .. -0.072) with salt-crust bevel
    adze_sp = [(-0.022, 0.716), (-0.048, 0.708), (-0.070, 0.692)]
    adze_ed = [(-0.022, 0.674), (-0.052, 0.664), (-0.072, 0.654)]
    add_blade_loft(m, adze_ed, adze_sp, [0.036, 0.044, 0.052], uv_bronze, fuller=0.10, diamond_sharp=0.25)

    # Front (+Z) cross-bar (0.22 m wide along X: [-0.11..+0.11]) at z = +0.052, y = +0.706 carrying 7 cast-bronze rake teeth!
    sweep_curve(m, [[0.0, 0.698, 0.022], [0.0, 0.708, 0.054]], [0.016, 0.014], [0.022, 0.020], uv_bronze, n_sides=10)
    add_oriented_box(m, [0.0, 0.708, 0.056], [0.220, 0.024, 0.022], PbrAtlas1024.UV_HERO_TOP, subdiv=2)
    for xt in np.linspace(-0.098, 0.098, 7):
        tine_pts = [
            [xt, 0.700, 0.058], [xt, 0.672, 0.068], [xt, 0.636, 0.064], [xt, 0.608, 0.050],
        ]
        sweep_curve(m, tine_pts, [0.0065, 0.0055, 0.0042, 0.0016], [0.0055, 0.0048, 0.0038, 0.0015], uv_bronze, n_sides=8)
    # Small crystallized halite crust on outer rake bar
    add_sphere(m, [0.048, 0.718, 0.062], [0.016, 0.007, 0.008], uv_salt, n_lat=6, n_lon=8)

    entry = prop_entry(
        'liz_bronze_salt_rake_adze',
        'Skink Tender 7-Tooth Patinated Bronze Halite-Pan Rake & Salt Adze',
        'R', 'fist', 'lizardmen', 'Lizardmen', 'Lizardmen Shang-Bronze & Chitin Props',
        support=[0.0, -0.22, 0.0, 0.0, 0.42, 0.0],
    )
    return single_node_scene('liz_bronze_salt_rake_adze', m), atlas.encode_blobs(), entry


def build_03_liz_barbed_bronze_harpoon():
    """#03 liz_barbed_bronze_harpoon (R, fist, kind:spear, blade:[0.85,1.82]):
       0.11x0.06x1.95 m lacquered cane shaft with 3-barbed Shang leiwen toggle harpoon."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('metal.bronze.verdigris', tint=(1.02, 1.04, 0.86), contrast=1.24, metallic=0.90,
                        rough_bias=-0.24, repeat_y=2.0, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    draw_leiwen_band(d, 36, 64, 476, 196, col=(242, 202, 108, 245), bg_col=(30, 52, 44, 225), n_units=7, fracture_idx=5)
    draw_leiwen_band(d, 36, 260, 476, 392, col=(242, 202, 108, 245), bg_col=(30, 52, 44, 225), n_units=7, fracture_idx=2)
    atlas.overlay_hero_art(im, met_val=0.90, rough_val=0.24, bump_strength=3.6, half='top')

    uv_cane = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.34, 0.18, 0.16), contrast=1.20, rough_bias=-0.28)
    uv_oxblood = atlas.set_slot(1, 'wood.lacquer.crimson', tint=(0.90, 0.18, 0.14), rough_bias=-0.32)
    uv_bone = atlas.set_slot(2, 'bone.ivory', tint=(0.96, 0.92, 0.82), contrast=1.14)
    uv_bronze = atlas.set_slot(3, 'metal.bronze.cast', tint=(1.18, 0.96, 0.54), metallic=0.94, rough_bias=-0.34)
    uv_rawhide = atlas.set_slot(4, 'armor.lamellar.rawhide', tint=(0.68, 0.48, 0.32), contrast=1.18)

    # Total H = 1.95 m: y = -0.130 .. +1.820 m (blade: [0.85, 1.82])
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.130, 0.005), (-0.112, 0.017), (-0.090, 0.0135), (0.000, 0.0150),
        (0.550, 0.0155), (0.860, 0.0170), (1.160, 0.0145),
    ], uv_cane, n_sides=16, cap0=True, cap1=True)
    # 11 odd-count bone & oxblood cane nodes along shaft
    for yn in np.linspace(-0.08, 1.08, 11):
        add_torus_ring(m, [0.0, yn, 0.0], 0.0162, 0.0024, 0.0042, uv_oxblood, axis='y', n_seg=16, n_sides=6)
    # Bronze butt-ferrule & coiled rawhide retrieval line at y = 0.86..0.96 (zero cloth!)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(-0.130, 0.004), (-0.114, 0.018), (-0.095, 0.0145)], uv_bronze, n_sides=14, cap0=True)
    for yc in np.linspace(0.865, 0.935, 6):
        add_torus_ring(m, [0.0, yc, 0.0], 0.0195, 0.0032, 0.0040, uv_rawhide, axis='y', n_seg=16, n_sides=6)

    # Hexapod-bone foreshaft (1.16..1.38) + socketed 3-barbed Shang leiwen bronze toggle harpoon head (1.36..1.82)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (1.155, 0.0165), (1.260, 0.0135), (1.375, 0.0120),
    ], uv_bone, n_sides=14)
    ys_h = np.linspace(1.360, 1.820, 22)
    sp_h, ed_h, th_h = [], [], []
    for yv in ys_h:
        u = (yv - 1.360) / 0.460
        w_base = 0.022 * (1.0 - 0.86 * (u ** 1.25)) + 0.0015
        sp_h.append((-w_base * 0.75, yv))
        ed_h.append((w_base, yv))
        th_h.append(0.013 * (1.0 - 0.72 * u) + 0.002)
    add_blade_loft(m, sp_h, ed_h, th_h, PbrAtlas1024.UV_HERO_TOP, fuller=0.26, diamond_sharp=0.45)

    # 3 asymmetric recurved bronze harpoon barbs (odd count 3!) + toggle line-eye lug
    for bi, (yb, sgn_z, reach) in enumerate(((1.46, -1.0, 0.052), (1.58, 1.0, 0.048), (1.69, -1.0, 0.040))):
        b_pts = [
            [0.0, yb + 0.042, sgn_z * 0.008],
            [0.0, yb + 0.005, sgn_z * (reach * 0.68)],
            [0.0, yb - 0.048, sgn_z * reach],
        ]
        sweep_curve(m, b_pts, [0.006, 0.0045, 0.0012], [0.009, 0.006, 0.0015], uv_bronze, n_sides=8)
    add_torus_ring(m, [0.0, 1.395, -0.022], 0.011, 0.0032, 0.0032, uv_bronze, axis='x', n_seg=14, n_sides=6)
    # Taut rawhide toggle leader from line coil up to harpoon lug
    sweep_curve(m, [[0.0, 0.935, -0.020], [0.0, 1.160, -0.026], [0.0, 1.390, -0.024]], 0.0026, 0.0026, uv_rawhide, n_sides=6)

    entry = prop_entry(
        'liz_barbed_bronze_harpoon',
        'Iguana & Basilisk Lacquered Cane 3-Barbed Shang Leiwen Toggle Harpoon',
        'R', 'fist', 'lizardmen', 'Lizardmen', 'Lizardmen Shang-Bronze & Chitin Props',
        kind='spear',
        support=[0.0, 0.25, 0.0, 0.0, 0.78, 0.0],
        blade=[0.85, 1.82],
    )
    return single_node_scene('liz_barbed_bronze_harpoon', m), atlas.encode_blobs(), entry


def build_04_liz_crucible_bronze_ingot_tongs():
    """#04 liz_crucible_bronze_ingot_tongs (L, fist, Slot_Ingot_0 -> liz_copper_tin_ingot):
       0.16x0.12x0.58 m cast-bronze Maker jaw tongs clamping a verdigris 9:1 cupro-tin oxhide ingot."""
    atlas = PbrAtlas1024()
    # Top Hero: Blistered 9:1 cupro-tin oxhide ingot surface with green verdigris patina & stamped Coil seal!
    atlas.set_hero_base('metal.bronze.verdigris', tint=(0.94, 1.08, 0.88), contrast=1.26, metallic=0.84,
                        rough_bias=-0.06, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cu_bright = (218, 138, 72, 235)
    verd_deep = (42, 112, 88, 225)
    d.rectangle([56, 56, 456, 456], outline=verd_deep, width=16)
    draw_squared_spiral_unit(d, 256, 256, 118, cu_bright, width=10, chirality=1, fractured=True)
    atlas.overlay_hero_art(im, met_val=0.86, rough_val=0.34, bump_strength=4.2, half='top')

    uv_bronze = atlas.set_slot(0, 'metal.bronze.cast', tint=(1.08, 0.88, 0.50), metallic=0.92, rough_bias=-0.22)
    uv_verd = atlas.set_slot(1, 'metal.bronze.verdigris', tint=(0.84, 1.04, 0.90), metallic=0.80, rough_bias=-0.10)
    uv_bone = atlas.set_slot(2, 'bone.ossuary', tint=(0.95, 0.90, 0.80), contrast=1.18)
    uv_lacq = atlas.set_slot(3, 'wood.lacquer.crimson', tint=(0.84, 0.18, 0.14), rough_bias=-0.28)

    # Total H = 0.58 m: y = -0.155 .. +0.425 m
    m_tongs = SculptMesh()
    # Scissor-hinged cast-bronze Maker tongs: gripped arm runs right through [0, 0, 0], companion arm offset in +Z, crossing at y = +0.165!
    arm_a = [
        [0.0, -0.150, -0.012], [0.0, -0.060, -0.004], [0.0, 0.000, 0.000],
        [0.0,  0.095,  0.008], [0.0,  0.165,  0.018], [0.0, 0.245, 0.056],
        [0.0,  0.318,  0.058], [0.0,  0.348,  0.032],
    ]
    arm_b = [
        [0.0, -0.145,  0.052], [0.0, -0.050,  0.046], [0.0, 0.045, 0.038],
        [0.0,  0.165,  0.018], [0.0,  0.245, -0.020], [0.0, 0.318, -0.022],
        [0.0,  0.348,  0.004],
    ]
    sweep_curve(m_tongs, arm_a, 0.0085, 0.0110, uv_bronze, n_sides=10)
    sweep_curve(m_tongs, arm_b, 0.0085, 0.0110, uv_verd, n_sides=10)
    # Heat-insulating oxblood-lacquered bone grip sleeves on both lower handles
    add_lathe(m_tongs, [0.0, 0.0, 0.0], 'y', [(-0.085, 0.0135), (0.065, 0.0135)], uv_bone, n_sides=12, cap0=True, cap1=True)
    for yr in (-0.075, 0.055):
        add_torus_ring(m_tongs, [0.0, yr, 0.0], 0.0145, 0.0022, 0.0035, uv_lacq, axis='y', n_seg=12, n_sides=6)
    # Heavy bronze box-joint pivot boss at [0, 0.165, 0.018]
    add_lathe(m_tongs, [0.0, 0.165, 0.018], 'x', [(-0.018, 0.016), (0.018, 0.016)], uv_bronze, n_sides=16, cap0=True, cap1=True)

    # Detachable Slot_Ingot_0 -> liz_copper_tin_ingot: 4-horned Shang/oxhide 9:1 cupro-tin ingot clamped at [0, 0.345, 0.018]!
    m_ing = SculptMesh()
    # Concave-sided four-eared oxhide ingot (0.14 m wide along X, 0.16 m tall along Y, 0.034 m thick along Z)
    ys_i = np.linspace(-0.075, 0.075, 11)
    rings_i = np.zeros((11, 12, 3), dtype=float)
    for idx_y, yv in enumerate(ys_i):
        uy = abs(yv) / 0.075
        wx = 0.052 + 0.022 * (uy ** 2.2)  # Flared oxhide ears at corners!
        tz = 0.017 * (1.0 - 0.15 * uy * uy)
        for k, a in enumerate(np.linspace(0.0, 2.0 * math.pi, 12, endpoint=False)):
            rings_i[idx_y, k] = [wx * math.cos(a), yv, tz * math.sin(a)]
    add_loft(m_ing, rings_i, PbrAtlas1024.UV_HERO_TOP, cap0=True, cap1=True)

    scene = {
        'root_name': 'CrucibleTongs',
        'root_mesh': m_tongs.finalize(),
        'children': [{
            'name': 'Slot_Ingot_0',
            'mesh': m_ing.finalize(),
            'translation': [0.0, 0.350, 0.018],
            'extras': {'slot': 'ingot_0', 'prop_id': 'liz_copper_tin_ingot'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'liz_crucible_bronze_ingot_tongs',
        'Maker Caste Cast-Bronze Crucible Jaw Tongs & Verdigris Cupro-Tin Oxhide Ingot',
        'L', 'fist', 'lizardmen', 'Lizardmen', 'Lizardmen Shang-Bronze & Chitin Props',
        slots={'Slot_Ingot_0': 'liz_copper_tin_ingot'},
    )
    return scene, atlas.encode_blobs(), entry


def build_05_liz_gila_sledge_venom_goad():
    """#05 liz_gila_sledge_venom_goad (R, fist, Slot_Pod_0 -> liz_caustic_spore_gourd):
       0.16x0.14x1.42 m aposematic amber/ebony Gila hexapod prod with bronze caustic-venom pod."""
    atlas = PbrAtlas1024()
    # Top Hero: Aposematic Gila-monster beaded amber-ochre & glossy ebony lacquer warning bands w/ angular leiwen!
    atlas.set_hero_base('wood.kundal.abysslac', tint=(0.24, 0.20, 0.18), contrast=1.25,
                        rough_bias=-0.34, rough_scale=0.50, repeat_y=2.0, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    amber = (238, 146, 36, 246)
    oxb = (168, 38, 26, 235)
    ebony = (20, 18, 18, 250)
    # 7 odd-count stepped aposematic Gila bands
    for bi, yb in enumerate(np.linspace(24, 456, 7)):
        yi = int(yb)
        d.rectangle([0, yi, 512, yi + 38], fill=amber)
        for xb in range(16, 512, 48):
            d.rectangle([xb, yi + 8, xb + 22, yi + 30], fill=ebony if bi % 2 == 0 else oxb)
    atlas.overlay_hero_art(im, met_val=0.04, rough_val=0.22, bump_strength=3.6, half='top')

    # Bottom Hero: Ribbed caustic yellow-green venom-spore gourd skin caged in bronze!
    atlas.set_hero_base('organic.fungus.cap', tint=(0.94, 1.16, 0.42), contrast=1.24,
                        rough_bias=-0.12, repeat_y=1.5, repeat_x=1.5, half='bot')
    gd_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    gdd = ImageDraw.Draw(gd_im)
    draw_leiwen_band(gdd, 0, 210, 512, 302, col=(218, 182, 88, 240), bg_col=(44, 96, 74, 225), n_units=7, fracture_idx=3)
    atlas.overlay_hero_art(gd_im, met_val=0.55, rough_val=0.30, bump_strength=3.4, half='bot')

    uv_chitin = atlas.set_slot(0, 'organic.chitin', tint=(0.42, 0.28, 0.18), contrast=1.20, rough_bias=-0.22)
    uv_bronze = atlas.set_slot(1, 'metal.bronze.verdigris', tint=(1.02, 1.04, 0.84), metallic=0.88, rough_bias=-0.20)
    uv_bone = atlas.set_slot(2, 'bone.ossuary', tint=(0.96, 0.92, 0.80))

    # Total H = 1.42 m: y = -0.420 .. +1.000 m
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.420, 0.005), (-0.398, 0.019), (-0.365, 0.015), (0.000, 0.017),
        (0.560, 0.018), (0.810, 0.022),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=18, cap0=True, cap1=True)
    # Bronze socket collar at y = +0.80..+0.87 + awkward 75°/105° hexapod chitin-and-bronze prod prongs up to +1.00 m!
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(0.795, 0.025), (0.835, 0.030), (0.870, 0.024)], uv_bronze, n_sides=16, cap1=True)
    # Main +Y/+Z chitin sting spike & 105°-angled side-hook goad
    sweep_curve(m, [
        [0.0, 0.862, 0.000], [0.0, 0.935, 0.016], [0.0, 1.000, 0.004],
    ], [0.016, 0.010, 0.002], [0.014, 0.009, 0.002], uv_chitin, n_sides=10)
    sweep_curve(m, [
        [0.0, 0.845, 0.012], [0.0, 0.872, 0.056], [0.0, 0.848, 0.082],
    ], [0.012, 0.008, 0.002], [0.010, 0.007, 0.002], uv_bronze, n_sides=10)
    # Rear suspension hook at [0, 0.825, -0.048] holding Slot_Pod_0
    sweep_curve(m, [[0.0, 0.835, -0.018], [0.0, 0.842, -0.052], [0.0, 0.815, -0.056]], 0.0055, 0.0055, uv_bronze, n_sides=8)

    # Detachable Slot_Pod_0 -> liz_caustic_spore_gourd hanging below [0, 0.810, -0.056]!
    m_pod = SculptMesh()
    add_lathe(m_pod, [0.0, 0.0, 0.0], 'y', [
        (-0.128, 0.006), (-0.112, 0.036, 1.0), (-0.072, 0.046, 1.0), (-0.042, 0.024, 0.5),
        (-0.020, 0.032, 1.0), (-0.004, 0.014, 0.0),
    ], PbrAtlas1024.UV_HERO_BOT, n_sides=18, cap0=True, cap1=True, flute_amp=0.07, flute_freq=7)
    # Bronze cage straps & bone stopper plug
    add_lathe(m_pod, [0.0, 0.0, 0.0], 'y', [(-0.005, 0.012), (0.012, 0.009)], uv_bone, n_sides=10, cap1=True)
    add_torus_ring(m_pod, [0.0, -0.072, 0.0], 0.047, 0.0028, 0.0035, uv_bronze, axis='y', n_seg=18, n_sides=6)
    add_torus_ring(m_pod, [0.0, 0.014, 0.0], 0.009, 0.0024, 0.0024, uv_bronze, axis='x', n_seg=12, n_sides=6)

    scene = {
        'root_name': 'GilaVenomGoad',
        'root_mesh': m.finalize(),
        'children': [{
            'name': 'Slot_Pod_0',
            'mesh': m_pod.finalize(),
            'translation': [0.0, 0.802, -0.056],
            'extras': {'slot': 'pod_0', 'prop_id': 'liz_caustic_spore_gourd'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'liz_gila_sledge_venom_goad',
        'Drover Caste Gila-Lacquered Hexapod Sledge Prod & Caustic Spore-Venom Gourd',
        'R', 'fist', 'lizardmen', 'Lizardmen', 'Lizardmen Shang-Bronze & Chitin Props',
        support=[0.0, -0.20, 0.0, 0.0, 0.48, 0.0],
        slots={'Slot_Pod_0': 'liz_caustic_spore_gourd'},
    )
    return scene, atlas.encode_blobs(), entry


def build_06_liz_tuatara_coil_bell_staff():
    """#06 liz_tuatara_coil_bell_staff (R, fist, kind:spear):
       0.26x0.10x1.78 m 7-turn squared-spiral taotie bronze Interpreter staff with silent clapperless bianzhong chime
       on a Verlet Tassel_0 -> Tassel_0_tip bronze chain along local +Z."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('lizardmen/leiwen', tint=(1.08, 1.02, 0.82), contrast=1.24, metallic=0.90,
                        rough_bias=-0.26, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    draw_taotie_mask(d, 256, 200, 210, 145, spiral_eyes=True)
    draw_leiwen_band(d, 16, 376, 496, 482, col=(244, 206, 112, 248), bg_col=(28, 52, 44, 230), n_units=7, fracture_idx=3)
    atlas.overlay_hero_art(im, met_val=0.92, rough_val=0.22, bump_strength=4.0, half='top')

    # Bottom Hero: Iridescent Rift-bark high-caste dark lacquer shaft (`DESIGN.md` §2.3)!
    atlas.set_hero_base('organic.chitin.iridescent', tint=(0.68, 0.92, 0.86), contrast=1.22, metallic=0.18,
                        rough_bias=-0.38, rough_scale=0.48, repeat_y=2.5, repeat_x=1.0, half='bot')

    uv_bronze = atlas.set_slot(0, 'metal.bronze.cast', tint=(1.18, 0.96, 0.54), metallic=0.94, rough_bias=-0.32)
    uv_verd = atlas.set_slot(1, 'metal.bronze.verdigris', tint=(0.82, 1.08, 0.94), metallic=0.82, rough_bias=-0.14)
    uv_bone = atlas.set_slot(2, 'bone.ivory', tint=(0.98, 0.94, 0.84))
    uv_oxblood = atlas.set_slot(3, 'wood.lacquer.crimson', tint=(0.88, 0.18, 0.14), rough_bias=-0.32)

    # Total H = 1.78 m: y = -0.360 .. +1.420 m
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.360, 0.005), (-0.335, 0.020), (-0.305, 0.015), (0.000, 0.0175),
        (0.620, 0.0185), (1.060, 0.0210),
    ], PbrAtlas1024.UV_HERO_BOT, n_sides=18, cap0=True, cap1=True)
    # 5 recursive 1.25x-spaced cast-bronze node collars along shaft
    y_cur_n, step_n = 0.24, 0.14
    for _ in range(5):
        add_lathe(m, [0.0, y_cur_n, 0.0], 'y', [(-0.014, 0.020), (0.0, 0.026), (0.014, 0.020)], uv_bronze, n_sides=14)
        y_cur_n += step_n
        step_n *= 1.18

    # Bilateral Shang taotie bronze plinth block (y = 1.06..1.15)
    add_oriented_box(m, [0.0, 1.105, 0.0], [0.048, 0.092, 0.074], PbrAtlas1024.UV_HERO_TOP, subdiv=2)

    # Iconic 7-Turn Squared-Spiral Leiwen Finial in Y-Z plane (z = -0.13..+0.13, y = 1.15..1.42, 0.26 m wide!)
    yc, zc = 1.285, 0.0
    coil_pts = [[0.0, 1.145, 0.0], [0.0, 1.155, -0.118], [0.0, 1.412, -0.118], [0.0, 1.412, 0.118],
                [0.0, 1.178, 0.118], [0.0, 1.178, -0.088], [0.0, 1.380, -0.088], [0.0, 1.380, 0.086],
                [0.0, 1.210, 0.086], [0.0, 1.210, -0.056], [0.0, 1.348, -0.056], [0.0, 1.348, 0.054],
                [0.0, 1.242, 0.054], [0.0, 1.242, -0.026], [0.0, 1.314, -0.026], [0.0, 1.314, 0.020],
                [0.0, 1.285, 0.000]]
    sweep_curve(m, coil_pts, 0.0115, 0.0145, PbrAtlas1024.UV_HERO_TOP, n_sides=8)
    # Central high-caste Spiral-Eye bone & oxblood oculus suspended inside the 7-turn Coil!
    add_lathe(m, [0.0, yc, zc], 'x', [(-0.016, 0.020), (0.0, 0.024), (0.016, 0.020)], uv_bone, n_sides=16, cap0=True, cap1=True)
    add_torus_ring(m, [0.0, yc, zc], 0.023, 0.003, 0.004, uv_oxblood, axis='x', n_seg=16, n_sides=6)

    # Suspension lug at [0.0, 1.172, 0.118] carrying a SILENT CLAPPERLESS Shang bianzhong bronze chime bell on Tassel_0 -> Tassel_0_tip (+Z)!
    add_torus_ring(m, [0.0, 1.168, 0.118], 0.010, 0.0028, 0.0028, uv_bronze, axis='x', n_seg=12, n_sides=6)
    l1, l2 = 0.055, 0.115
    m_t1 = SculptMesh()
    for z_lk in (0.012, 0.030, 0.046):
        add_torus_ring(m_t1, [0.0, 0.0, z_lk], 0.0075, 0.0022, 0.0022, uv_bronze, axis='y', n_seg=12, n_sides=6)
    m_t2 = SculptMesh()
    # Almond-section (hezhi) two-tone Shang bianzhong bell along +Z (z = 0.005..0.115), visibly hollow/clapperless at mouth!
    zs_b = np.linspace(0.008, 0.112, 10)
    rings_b = np.zeros((10, 16, 3), dtype=float)
    for i, zv in enumerate(zs_b):
        uz = (zv - 0.008) / 0.104
        rx_b = 0.020 + 0.018 * (uz ** 0.75)
        ry_b = 0.013 + 0.011 * (uz ** 0.75)
        crescent = -0.005 * np.cos(2.0 * np.linspace(0.0, 2.0 * math.pi, 16, endpoint=False)) * (uz ** 2)
        for k, a in enumerate(np.linspace(0.0, 2.0 * math.pi, 16, endpoint=False)):
            rings_b[i, k] = [rx_b * math.cos(a), ry_b * math.sin(a), zv + crescent[k]]
    add_loft(m_t2, rings_b, PbrAtlas1024.UV_HERO_TOP, cap0=True, cap1=False)
    # 36 mei tuning bosses (3x3 rows on each face) + dark hollow clapperless interior cap recessed at z = 0.088
    add_polar_disc(m_t2, [0.0, 0.0, 0.092], 'z', 0.022, uv_oxblood, n_seg=14, n_rad=2)
    for sgn_y in (-1.0, 1.0):
        for zb in (0.036, 0.056, 0.076):
            for xb in (-0.012, 0.0, 0.012):
                add_sphere(m_t2, [xb, sgn_y * 0.020, zb], 0.0032, uv_verd, n_lat=5, n_lon=6)

    scene = {
        'root_name': 'TuataraCoilStaff',
        'root_mesh': m.finalize(),
        'children': [make_tassel_subtree([0.0, 1.166, 0.118], l1, l2, m_t1, m_t2)],
    }
    entry = prop_entry(
        'liz_tuatara_coil_bell_staff',
        'Tuatara Interpreter 7-Turn Leiwen Bronze Coil Staff & Clapperless Bianzhong Chime',
        'R', 'fist', 'lizardmen', 'Lizardmen', 'Lizardmen Shang-Bronze & Chitin Props',
        kind='spear',
        support=[0.0, 0.24, 0.0, 0.0, 0.76, 0.0],
    )
    return scene, atlas.encode_blobs(), entry


def build_07_liz_lakecake_reed_platter():
    """#07 liz_lakecake_reed_platter (L, flat, upright:[1,0,0], Slot_Cake_0 & Slot_Vessel_0):
       0.34x0.26x0.14 m 105° rhombic oxblood-lacquered reed Allotment tray."""
    atlas = PbrAtlas1024()
    # Top Hero: Plaited marsh-reed mat brushed with oxblood & ebony squared-spiral border!
    atlas.set_hero_base('straw.reed.plaited', tint=(0.88, 0.56, 0.36), contrast=1.24,
                        rough_bias=-0.10, repeat_y=2.0, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    oxb = (158, 32, 24, 235)
    eb = (24, 18, 16, 235)
    d.rectangle([18, 18, 494, 494], outline=oxb, width=22)
    draw_leiwen_band(d, 38, 38, 474, 96, col=oxb, bg_col=eb, n_units=7, fracture_idx=2)
    draw_leiwen_band(d, 38, 416, 474, 474, col=oxb, bg_col=eb, n_units=7, fracture_idx=5)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.38, bump_strength=3.4, half='top')

    # Bottom Hero: Pressed dense algal lakecake rhomb textured with roasted Rift-seed & spore flecks!
    atlas.set_hero_base('organic.fungus.cap', tint=(0.52, 0.78, 0.44), contrast=1.22,
                        rough_bias=0.05, repeat_y=2.0, repeat_x=2.0, half='bot')

    uv_oxblood = atlas.set_slot(0, 'wood.lacquer.crimson', tint=(0.86, 0.18, 0.15), rough_bias=-0.30)
    uv_bone = atlas.set_slot(1, 'bone.ossuary', tint=(0.96, 0.92, 0.82))
    uv_bronze = atlas.set_slot(2, 'metal.bronze.verdigris', tint=(0.94, 1.06, 0.88), metallic=0.88, rough_bias=-0.20)
    uv_frill = atlas.set_slot(3, 'ceramic.glaze', tint=(1.18, 0.48, 0.62), rough_bias=-0.24)
    uv_broth = atlas.set_slot(4, 'organic.chalicecap', tint=(1.12, 0.78, 0.32), rough_bias=-0.42)

    # Rests on LeftHand open palm (+X up): 105°/75° non-orthogonal rhombic tray (DESIGN.md §2.1: nothing meets at 90°!)
    # Span: Y in [-0.17..+0.17] (0.34 m), Z in [-0.13..+0.13] (0.26 m), X in [+0.004..+0.138]
    m_tray = SculptMesh()
    skew = 0.036  # 105°/75° rhombic shear!
    rhomb_base = [(-0.145, -0.105), (0.115, -0.105), (0.145, 0.105), (-0.115, 0.105)]
    rhomb_rim = [(-0.170, -0.128), (0.132, -0.128), (0.170, 0.128), (-0.132, 0.128)]
    rings_tr = np.zeros((3, 4, 3), dtype=float)
    for k in range(4):
        rings_tr[0, k] = [0.005, rhomb_base[k][0] * 0.92, rhomb_base[k][1] * 0.92]
        rings_tr[1, k] = [0.016, rhomb_base[k][0], rhomb_base[k][1]]
        rings_tr[2, k] = [0.044, rhomb_rim[k][0], rhomb_rim[k][1]]
    add_loft(m_tray, rings_tr, PbrAtlas1024.UV_HERO_TOP, cap0=True, cap1=False)
    # Oxblood-lacquered reed rim bundle & 4 crossed bone corner tusks extending slightly past corners (DESIGN.md §2.3!)
    for k in range(4):
        p0 = [0.045, rhomb_rim[k][0], rhomb_rim[k][1]]
        p1 = [0.045, rhomb_rim[(k + 1) % 4][0], rhomb_rim[(k + 1) % 4][1]]
        sweep_curve(m_tray, [p0, p1], 0.0075, 0.0075, uv_oxblood, n_sides=8)
        add_sphere(m_tray, p0, [0.014, 0.011, 0.011], uv_bone, n_lat=6, n_lon=8)
    # Flat plaited interior floor at x = +0.018
    add_extruded_polygon_x(m_tray, rhomb_base, 0.012, 0.020, uv_oxblood, PbrAtlas1024.UV_HERO_TOP, uv_oxblood)

    # Detachable Slot_Cake_0 -> liz_pressed_lakecake_stack (3 stepped 1.25x rhombic algal lakecake slabs + pink frillpod slices)
    m_cake = SculptMesh()
    for ci, (xc, sc, rot_a) in enumerate(((0.012, 1.0, 0.0), (0.032, 0.80, 15.0), (0.050, 0.64, -12.0))):
        add_oriented_box(m_cake, [xc, 0.0, 0.0], [0.019, 0.095 * sc, 0.075 * sc],
                         PbrAtlas1024.UV_HERO_BOT, R=rot_x(rot_a + 15.0), subdiv=2)
    for fz in (-0.018, 0.018):
        add_lathe(m_cake, [0.062, 0.008 * fz, fz], 'x', [(0.0, 0.018), (0.006, 0.017)], uv_frill, n_sides=14, cap1=True)

    # Detachable Slot_Vessel_0 -> liz_spore_sauce_cup (miniature 2-handled Shang bronze gui dipping cup along +X up!)
    m_cup = SculptMesh()
    add_lathe(m_cup, [0.0, 0.0, 0.0], 'x', [
        (0.000, 0.024), (0.010, 0.020), (0.028, 0.034), (0.058, 0.038),
        (0.068, 0.041), (0.066, 0.035), (0.048, 0.032),
    ], uv_bronze, n_sides=20, cap0=True, cap1=True)
    add_polar_disc(m_cup, [0.056, 0.0, 0.0], 'x', 0.033, uv_broth, n_seg=18, n_rad=2, camber=0.002)
    for sz in (-0.038, 0.038):
        add_torus_ring(m_cup, [0.042, 0.0, sz], 0.014, 0.0032, 0.0035, uv_bronze, axis='y', n_seg=12, n_sides=6)

    scene = {
        'root_name': 'LakecakePlatter',
        'root_mesh': m_tray.finalize(),
        'children': [
            {
                'name': 'Slot_Cake_0',
                'mesh': m_cake.finalize(),
                'translation': [0.020, -0.042, -0.012],
                'extras': {'slot': 'cake_0', 'prop_id': 'liz_pressed_lakecake_stack'},
                'children': [],
            },
            {
                'name': 'Slot_Vessel_0',
                'mesh': m_cup.finalize(),
                'translation': [0.020, 0.062, 0.024],
                'extras': {'slot': 'vessel_0', 'prop_id': 'liz_spore_sauce_cup'},
                'children': [],
            },
        ],
    }
    entry = prop_entry(
        'liz_lakecake_reed_platter',
        'Allotment Rhombic Oxblood-Lacquered Reed Platter, Algal Lakecakes & Bronze Sauce Gui',
        'L', 'flat', 'lizardmen', 'Lizardmen', 'Lizardmen Shang-Bronze & Chitin Props',
        upright=[1, 0, 0],
        slots={
            'Slot_Cake_0': 'liz_pressed_lakecake_stack',
            'Slot_Vessel_0': 'liz_spore_sauce_cup',
        },
    )
    return scene, atlas.encode_blobs(), entry


def build_08_liz_shang_jue_spore_cup():
    """#08 liz_shang_jue_spore_cup (R, fist, upright:[0,1,0], Sip_0..2, point:[0.0, 0.085, 0.125]):
       0.13x0.24x0.21 m snout-safe 3-legged archaic Shang bronze jue tripod vessel whose long pouring spout
       extends +0.125 m forward (+Z) of palm origin so the +0.268 m Komodo snout never clips the hand!"""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('metal.bronze.verdigris', tint=(1.02, 1.04, 0.86), contrast=1.24, metallic=0.90,
                        rough_bias=-0.22, repeat_y=1.2, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    draw_leiwen_band(d, 0, 36, 512, 128, col=(242, 204, 110, 245), bg_col=(28, 52, 42, 225), n_units=9, fracture_idx=4)
    draw_taotie_mask(d, 256, 286, 210, 130, spiral_eyes=True)
    atlas.overlay_hero_art(im, met_val=0.90, rough_val=0.24, bump_strength=4.0, half='top')

    # Bottom Hero: Steaming golden-amber & violet-flecked Rift spore-yam broth!
    atlas.set_hero_base('organic.chalicecap', tint=(1.18, 0.82, 0.34), contrast=1.20,
                        rough_bias=-0.46, rough_scale=0.36, repeat_y=1.5, repeat_x=1.5, half='bot')
    br_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    brd = ImageDraw.Draw(br_im)
    for r_sw in (210, 150, 92, 42):
        brd.ellipse([256 - r_sw, 256 - r_sw, 256 + r_sw, 256 + r_sw], outline=(248, 224, 152, 185), width=6)
    atlas.overlay_hero_art(br_im, met_val=0.05, rough_val=0.14, bump_strength=1.4, half='bot')

    uv_bronze = atlas.set_slot(0, 'metal.bronze.cast', tint=(1.16, 0.94, 0.52), metallic=0.94, rough_bias=-0.30)
    uv_verd = atlas.set_slot(1, 'metal.bronze.verdigris', tint=(0.80, 1.06, 0.92), metallic=0.82, rough_bias=-0.12)
    uv_dark = atlas.set_slot(2, 'wood.kundal.abysslac', tint=(0.24, 0.18, 0.14), rough_bias=0.10)

    # Side loop handle (ban) centered at [0, 0, 0] for R fist; vessel body centered at cz = +0.036 m!
    # Total Z span: rear tail -0.098 m .. front pouring spout tip +0.138 m (0.236 m = 0.24 m D, spout lip at z=+0.125, y=+0.085!).
    # Total Y span: 3 splayed dagger legs down to -0.102 m .. twin zhu caps up to +0.108 m (0.21 m H!).
    cz = 0.036
    m = SculptMesh()
    # Cast-bronze side loop handle right through [0, 0, 0] (+X side / -Z offset so palm wraps cleanly)
    handle_pts = [
        [0.0,  0.044, cz - 0.034],
        [0.0,  0.038, -0.004],
        [0.0,  0.000, -0.008],
        [0.0, -0.036, -0.002],
        [0.0, -0.040, cz - 0.030],
    ]
    sweep_curve(m, handle_pts, [0.009, 0.011, 0.012, 0.011, 0.009], [0.012, 0.014, 0.015, 0.014, 0.012], uv_bronze, n_sides=10)
    # Bovine/taotie mask boss crowning handle root
    add_sphere(m, [0.0, 0.044, -0.002], [0.016, 0.014, 0.014], uv_verd, n_lat=6, n_lon=10)

    # Deep elliptic Shang jue cup body (y = -0.032 .. +0.070)
    ys_v = np.linspace(-0.032, 0.070, 12)
    rings_v = np.zeros((12, 24, 3), dtype=float)
    for i, yv in enumerate(ys_v):
        u = (yv - (-0.032)) / 0.102
        rx = 0.034 + 0.016 * math.sin(math.pi * min(1.0, u * 0.85)) + 0.012 * (u ** 2)
        rz_f = 0.038 + 0.064 * (u ** 1.8)   # Flares forward toward +Z spout!
        rz_b = 0.038 + 0.056 * (u ** 1.9)   # Flares backward toward -Z pointed tail!
        for k, a in enumerate(np.linspace(0.0, 2.0 * math.pi, 24, endpoint=False)):
            ca, sa = math.cos(a), math.sin(a)
            zz = cz + (rz_f * sa if sa >= 0 else rz_b * sa)
            yy = yv + (0.016 * (u ** 2) * abs(sa))
            rings_v[i, k] = [rx * ca, yy, zz]
    add_loft(m, rings_v, PbrAtlas1024.UV_HERO_TOP, cap0=True, cap1=False)
    # Interior dark bronze liner wall
    add_polar_disc(m, [0.0, -0.024, cz], 'y', 0.032, uv_dark, n_seg=20, n_rad=2)

    # Long U-channel pouring spout (liu) extending forward to [0.0, +0.085, +0.136] (snout-safe point [0, 0.085, 0.125]!)
    zs_sp = np.linspace(cz + 0.040, 0.136, 9)
    rings_sp = np.zeros((9, 12, 3), dtype=float)
    angs_u = np.linspace(-0.92 * math.pi, 0.08 * math.pi, 12)
    for i, zv in enumerate(zs_sp):
        us = (zv - (cz + 0.040)) / (0.136 - (cz + 0.040))
        w_sp = 0.030 * (1.0 - 0.48 * us)
        d_sp = 0.024 * (1.0 - 0.42 * us)
        y_top = 0.072 + 0.016 * us
        for k, a in enumerate(angs_u):
            # U-trough outer & inner lip loop
            rings_sp[i, k] = [w_sp * math.cos(k * 2.0 * math.pi / 12.0),
                              y_top - d_sp * (0.5 + 0.5 * math.sin(k * 2.0 * math.pi / 12.0)), zv]
    add_loft(m, rings_sp, uv_bronze, cap0=False, cap1=True)

    # Pointed rear Shang tail (wei) sweeping up-and-back to [0.0, +0.090, -0.098]
    sweep_curve(m, [
        [0.0, 0.068, cz - 0.048], [0.0, 0.080, -0.052], [0.0, 0.092, -0.098],
    ], [0.014, 0.009, 0.002], [0.026, 0.016, 0.003], uv_bronze, n_sides=8)

    # Twin iconic mushroom/whorl-capped zhu posts flanking spout bridge (+X/-X at z = cz + 0.038, top y = +0.108)
    for sx in (-0.036, 0.036):
        add_lathe(m, [sx, 0.0, cz + 0.038], 'y', [
            (0.066, 0.0055), (0.094, 0.0048), (0.098, 0.0145), (0.106, 0.0095), (0.109, 0.0025),
        ], uv_verd, n_sides=14, cap1=True)

    # 3 splayed blade-like triangular Shang tripod legs down to y = -0.102 m!
    for la_deg in (90.0, 212.0, 328.0):
        ar = math.radians(la_deg)
        dx, dz = math.cos(ar), math.sin(ar)
        leg_pts = [
            [0.026 * dx, -0.026, cz + 0.028 * dz],
            [0.042 * dx, -0.064, cz + 0.046 * dz],
            [0.056 * dx, -0.102, cz + 0.060 * dz],
        ]
        sweep_curve(m, leg_pts, [0.011, 0.0075, 0.0022], [0.007, 0.0050, 0.0018], uv_bronze, n_sides=6)

    # Progressive Sip_0..2 warm spore-yam broth menisci (Sip_0 includes broth tongue reaching into forward spout!)
    def spout_tongue(ms, _r):
        sweep_curve(ms, [[0.0, 0.001, 0.028], [0.0, 0.011, 0.082]], [0.003, 0.002], [0.018, 0.009],
                    PbrAtlas1024.UV_HERO_BOT, n_sides=8)

    children = build_sip_children(0.0, cz + 0.004, [
        ('Sip_0', 0.064, 0.042, 0),
        ('Sip_1', 0.036, 0.036, 1),
        ('Sip_2', 0.004, 0.031, 2),
    ], PbrAtlas1024.UV_HERO_BOT, garnish_fn=spout_tongue)

    scene = {'root_name': 'ShangJueCup', 'root_mesh': m.finalize(), 'children': children}
    entry = prop_entry(
        'liz_shang_jue_spore_cup',
        'Archaic Shang 3-Legged Bronze Jue Tripod Vessel of Warm Spore-Yam Broth',
        'R', 'fist', 'lizardmen', 'Lizardmen', 'Lizardmen Shang-Bronze & Chitin Props',
        upright=[0, 1, 0],
        point=[0.0, 0.085, 0.125],
        point_l=[0.0, -0.085, -0.125],
        edible={'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
    )
    return scene, atlas.encode_blobs(), entry


def build_09_liz_pressed_lakecake_skewer():
    """#09 liz_pressed_lakecake_skewer (L, fist, Bite_0..2, point:[0.033, 0.227, 0.0]):
       0.08x0.07x0.34 m snout-safe 34 cm carved bone spit of pressed algal lakecake & pink frillpod coins."""
    atlas = PbrAtlas1024()
    # Top Hero: Roasted olive-emerald pressed algal lakecake surface w/ toasted marsh-seed crust!
    atlas.set_hero_base('organic.fungus.cap', tint=(0.54, 0.82, 0.44), contrast=1.24,
                        rough_bias=0.02, repeat_y=2.0, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    rng = np.random.default_rng(109)
    for _ in range(85):
        sx, sy = int(rng.integers(24, 488)), int(rng.integers(24, 488))
        d.ellipse([sx - 6, sy - 3, sx + 6, sy + 3], fill=(214, 186, 112, 215))
    # Char-seared grill bars across lakecake slabs
    for yg in (110, 256, 402):
        d.rectangle([0, yg - 10, 512, yg + 10], fill=(42, 52, 26, 175))
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.58, bump_strength=3.4, half='top')

    # Bottom Hero: Translucent crimson-pink Rift frillpod cross-section w/ 7-chambered seed star!
    atlas.set_hero_base('ceramic.glaze', tint=(1.22, 0.46, 0.62), contrast=1.18,
                        rough_bias=-0.26, repeat_y=1.0, repeat_x=1.0, half='bot')
    fp_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    fpd = ImageDraw.Draw(fp_im)
    fpd.ellipse([36, 36, 476, 476], outline=(146, 26, 52, 240), width=18)
    for k in range(7):
        a = 2.0 * math.pi * k / 7.0
        px, py = int(256 + 125 * math.cos(a)), int(256 + 125 * math.sin(a))
        fpd.ellipse([px - 28, py - 18, px + 28, py + 18], fill=(252, 214, 224, 225), outline=(146, 26, 52, 230), width=4)
    atlas.overlay_hero_art(fp_im, met_val=0.0, rough_val=0.28, bump_strength=3.0, half='bot')

    uv_bone = atlas.set_slot(0, 'bone.ivory', tint=(0.98, 0.95, 0.86), contrast=1.14, rough_bias=-0.12)
    uv_oxblood = atlas.set_slot(1, 'wood.lacquer.crimson', tint=(0.88, 0.18, 0.14), rough_bias=-0.30)
    uv_bronze = atlas.set_slot(2, 'metal.bronze.verdigris', tint=(0.94, 1.06, 0.88), metallic=0.88, rough_bias=-0.20)

    # Total H = 0.34 m: y = -0.072 .. +0.268 m; snout-safe bite point at [0.0, 0.235, 0.0]!
    m_spit = SculptMesh()
    add_lathe(m_spit, [0.0, 0.0, 0.0], 'y', [
        (-0.072, 0.006), (-0.058, 0.016), (-0.044, 0.0115), (0.000, 0.0125),
        (0.062, 0.0115), (0.074, 0.0055), (0.252, 0.0042), (0.268, 0.0008),
    ], uv_bone, n_sides=14, cap0=True, cap1=True)
    # Oxblood-lacquered grip bands & verdigris bronze hand-guard rhomb at y = +0.068
    for yr in (-0.048, 0.048):
        add_torus_ring(m_spit, [0.0, yr, 0.0], 0.0132, 0.0022, 0.0040, uv_oxblood, axis='y', n_seg=14, n_sides=6)
    add_oriented_box(m_spit, [0.0, 0.068, 0.0], [0.044, 0.007, 0.038], uv_bronze, R=rot_y(18.0), subdiv=1)

    # 3 Progressive Bite Stages stacked from tip (Bite_0 around y=+0.235) down toward guard (Bite_2 around y=+0.112)!
    stage_specs = [
        ('Bite_0', 0.228, 0.0, 12.0),   # Top morsel, bitten at its outer side: point [0.033, 0.227, 0]
        ('Bite_1', 0.168, 1, -18.0),    # Middle morsel
        ('Bite_2', 0.108, 2, 16.0),     # Lower morsel
    ]
    children = []
    for b_name, yc_b, stg, ang_y in stage_specs:
        mb = SculptMesh()
        # Pressed 105° rhombic algal lakecake block + fluted pink frillpod coin above it
        add_oriented_box(mb, [0.0, -0.010, 0.0], [0.064, 0.030, 0.056],
                         PbrAtlas1024.UV_HERO_TOP, R=rot_y(ang_y), subdiv=2)
        add_lathe(mb, [0.0, 0.0, 0.0], 'y', [
            (0.006, 0.025, 1.0), (0.015, 0.028, 1.0), (0.023, 0.024, 1.0),
        ], PbrAtlas1024.UV_HERO_BOT, n_sides=21, cap0=True, cap1=True, flute_amp=0.10, flute_freq=7)
        children.append({
            'name': b_name,
            'mesh': mb.finalize(),
            'translation': [0.0, yc_b, 0.0],
            'extras': {'stage': stg, 'edible': 'food'},
            'children': [],
        })

    scene = {'root_name': 'LakecakeSkewer', 'root_mesh': m_spit.finalize(), 'children': children}
    entry = prop_entry(
        'liz_pressed_lakecake_skewer',
        'Snout-Safe Carved Hexapod-Bone Skewer of Pressed Algal Lakecake & Pink Frillpod Coins',
        'L', 'fist', 'lizardmen', 'Lizardmen', 'Lizardmen Shang-Bronze & Chitin Props',
        point=[0.033, 0.227, 0.0],
        edible={'kind': 'food', 'mode': 'eat', 'stages': ['Bite_0', 'Bite_1', 'Bite_2']},
    )
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# GROUP 1B — Dalab & Temple Giants (`dalabites`, `giants` — 9 Props)
# Canon Lighting Rule: ONLY #11, #12, #13 emit cold teal-white God's Light (`godteal`)!
# ==============================================================================
def build_10_dalab_tiwanaku_eye_shield():
    """#10 dalab_tiwanaku_eye_shield (L, fist, kind:shield, low_turn:90):
       0.58x0.11x0.88 m stepped Tiwanaku boiled-lizard-hide & bronze parma with turquoise Eye of Dalab.
       Front faces -X, world UP is -Y, low_turn:90 orients 4-armed giants.temple L2 upright outward!"""
    atlas = PbrAtlas1024()
    # Top Hero: Stepped Tiwanaku terracotta, cream & boiled Daranch-lizard-hide shield face w/ turquoise Eye of Dalab!
    # Note: v=0 (top of image) maps to y_min (-Y = world UP on shield!), v=1 maps to y_max (+Y = bottom of shield).
    atlas.set_hero_base('leather.reptile.scute', tint=(0.68, 0.34, 0.24), contrast=1.24,
                        rough_bias=-0.12, repeat_y=2.0, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    im_m = Image.new('L', (512, 512), 18)
    d = ImageDraw.Draw(im)
    dm = ImageDraw.Draw(im_m)
    cream = (244, 236, 214, 248)
    terra = (182, 58, 38, 240)
    turq = (46, 188, 178, 246)
    gold = (242, 198, 86, 248)
    dark = (26, 22, 20, 245)

    # Outer bronze & stepped-fret borders
    d.rectangle([12, 12, 500, 500], outline=gold, width=18)
    dm.rectangle([12, 12, 500, 500], fill=225)
    draw_tiwanaku_stepped_fret(d, 28, 28, 484, 88, cream=cream, turq=turq, terra=terra)
    draw_tiwanaku_stepped_fret(d, 28, 424, 484, 484, cream=cream, turq=turq, terra=terra)
    # Stepped Gate-of-the-Sun ziggurat arch in upper field (y_img = 98..210 -> -Y top!)
    d.polygon([(96, 210), (96, 168), (156, 168), (156, 128), (212, 128), (212, 98),
               (300, 98), (300, 128), (356, 128), (356, 168), (416, 168), (416, 210)],
              fill=turq, outline=gold, width=6)
    dm.polygon([(96, 210), (96, 168), (156, 168), (156, 128), (212, 128), (212, 98),
                (300, 98), (300, 128), (356, 128), (356, 168), (416, 168), (416, 210)], fill=85)
    # Rayed Sun-Avatar beams around central Eye of Dalab boss
    for k in range(12):
        a = 2.0 * math.pi * k / 12.0
        x0r, y0r = 256 + 78 * math.cos(a), 256 + 78 * math.sin(a)
        x1r, y1r = 256 + 158 * math.cos(a), 256 + 158 * math.sin(a)
        d.line([(x0r, y0r), (x1r, y1r)], fill=gold, width=10)
        dm.line([(x0r, y0r), (x1r, y1r)], fill=235, width=10)
        d.rectangle([int(x1r) - 9, int(y1r) - 9, int(x1r) + 9, int(y1r) + 9], fill=turq, outline=gold, width=2)
    d.ellipse([172, 192, 340, 320], fill=cream, outline=gold, width=8)
    d.ellipse([208, 208, 304, 304], fill=turq, outline=dark, width=6)
    d.ellipse([236, 236, 276, 276], fill=dark, outline=gold, width=3)
    atlas.overlay_hero_art(im, bump_strength=4.0, met_pil=im_m, rough_val=0.30, half='top')

    uv_bronze = atlas.set_slot(0, 'dalab/cahokia-copper-repousse', tint=(1.18, 0.94, 0.54), metallic=0.92, rough_bias=-0.28)
    uv_hide = atlas.set_slot(1, 'leather.reptile.scute', tint=(0.56, 0.42, 0.28), contrast=1.20)
    uv_turq = atlas.set_slot(2, 'dalab/relief-tile-teal', tint=(0.48, 1.16, 1.10), metallic=0.04, rough_bias=-0.28)
    uv_oak = atlas.set_slot(3, 'wood.beam', tint=(0.58, 0.38, 0.24), contrast=1.18)

    # Shield envelope: 0.58 m W (Z in [-0.29..+0.29]) x 0.11 m D (X in [-0.105..+0.006]) x 0.88 m H (Y in [-0.44..+0.44])
    # Stepped Tiwanaku silhouette polygon in (Y, Z) with stepped ziggurat shoulders at -Y (top) & notched base at +Y!
    poly_yz = [
        (-0.440, -0.105), (-0.440,  0.105),  # Stepped ziggurat crown at -Y (world UP)
        (-0.390,  0.105), (-0.390,  0.195),
        (-0.330,  0.195), (-0.330,  0.290),
        ( 0.310,  0.290), ( 0.375,  0.220),
        ( 0.440,  0.145), ( 0.440, -0.145),
        ( 0.375, -0.220), ( 0.310, -0.290),
        (-0.330, -0.290), (-0.330, -0.195),
        (-0.390, -0.195), (-0.390, -0.105),
    ]
    m = SculptMesh()
    add_extruded_polygon_x(m, poly_yz, -0.042, -0.020, PbrAtlas1024.UV_HERO_TOP, uv_oak, uv_bronze)
    # Bevelled repoussé bronze rim frame around perimeter
    K = len(poly_yz)
    for k in range(K):
        p0 = [-0.032, poly_yz[k][0], poly_yz[k][1]]
        p1 = [-0.032, poly_yz[(k + 1) % K][0], poly_yz[(k + 1) % K][1]]
        sweep_curve(m, [p0, p1], 0.014, 0.012, uv_bronze, n_sides=6)

    # Raised 3D Eye of Dalab bronze & cabochon turquoise boss facing -X (-0.104 .. -0.040) — unlit secular mineral!
    add_lathe(m, [0.0, 0.0, 0.0], 'x', [
        (-0.082, 0.056), (-0.062, 0.094), (-0.040, 0.112),
    ], uv_bronze, n_sides=24)
    add_lathe(m, [0.0, 0.0, 0.0], 'x', [
        (-0.104, 0.008), (-0.098, 0.036), (-0.080, 0.058),
    ], uv_turq, n_sides=22, cap0=True)
    # 8 3D stepped bronze sun-rays radiating from boss on -X face
    for kr in range(8):
        ar = kr * math.pi / 4.0
        R_ray = rot_x(math.degrees(ar))
        add_oriented_box(m, [-0.048, 0.145 * math.cos(ar), 0.145 * math.sin(ar)],
                         [0.014, 0.072, 0.020], uv_bronze, R=R_ray, subdiv=1)

    # Rear +X boiled-hide arm pad, forearm strap & fist grip bar through [0, 0, 0]
    add_oriented_box(m, [-0.015, 0.0, 0.0], [0.010, 0.280, 0.160], uv_hide, subdiv=2)
    sweep_curve(m, [
        [-0.018, -0.105, 0.0], [0.002, -0.062, 0.0], [0.004, 0.000, 0.0],
        [0.002,  0.062, 0.0], [-0.018,  0.105, 0.0],
    ], [0.013, 0.015, 0.016, 0.015, 0.013], 0.013, uv_hide, n_sides=12)
    for sy in (-0.098, 0.098):
        add_oriented_box(m, [-0.014, sy, 0.0], [0.014, 0.028, 0.048], uv_bronze, subdiv=1)

    entry = prop_entry(
        'dalab_tiwanaku_eye_shield',
        'Dalab & Temple-Giant Stepped Tiwanaku Boiled-Hide & Bronze Eye Shield',
        'L', 'fist', 'dalabites', 'Dalab', 'Dalab Sacred & Civic Props',
        kind='shield',
        low_turn=90,
    )
    return single_node_scene('dalab_tiwanaku_eye_shield', m), atlas.encode_blobs(), entry


def build_11_dalab_solar_eye_staff():
    """#11 dalab_solar_eye_staff (R, fist, kind:spear, lit:True):
       0.30x0.09x1.72 m gilt-bronze & ash Genepriest staff with rayed 3D Sun-Halo & emissive godteal Eye lens."""
    atlas = PbrAtlas1024()
    # Top Hero: Gilt Cahokia/Tiwanaku repoussé bronze & terracotta-turquoise stepped collar!
    atlas.set_hero_base('metal.gold', tint=(1.08, 0.96, 0.62), contrast=1.20, metallic=0.95,
                        rough_bias=-0.34, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    im_m = Image.new('L', (512, 512), 235)
    d = ImageDraw.Draw(im)
    dm = ImageDraw.Draw(im_m)
    draw_tiwanaku_stepped_fret(d, 0, 176, 512, 336)
    dm.rectangle([0, 176, 512, 336], fill=40)
    atlas.overlay_hero_art(im, bump_strength=3.6, met_pil=im_m, rough_val=0.24, half='top')

    # Bottom Hero: Cold teal-white God's Light (`DPAL.god` / `godteal`) concentric Ancient iris lens!
    atlas.set_hero_base('glass.moonglass', tint=(0.62, 1.28, 1.24), contrast=1.18, metallic=0.10,
                        rough_bias=-0.52, rough_scale=0.25, repeat_y=1.0, repeat_x=1.0, half='bot')
    ey_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    ed = ImageDraw.Draw(ey_im)
    for rc, col in ((232, (62, 224, 214, 245)), (168, (152, 252, 246, 250)), (96, (232, 255, 254, 255))):
        ed.ellipse([256 - rc, 256 - rc, 256 + rc, 256 + rc], fill=col)
    ed.rectangle([238, 136, 274, 376], fill=(18, 68, 72, 235))
    atlas.overlay_hero_art(ey_im, met_val=0.12, rough_val=0.06, bump_strength=1.4, half='bot')

    emissive = np.zeros((1024, 1024, 3), dtype=np.float32)
    emissive[512:1024, :512] = atlas.alb[512:1024, :512] * np.array([0.66, 1.08, 1.04], dtype=np.float32)

    uv_ash = atlas.set_slot(0, 'wood.carved', tint=(0.88, 0.78, 0.62), contrast=1.18, rough_bias=-0.12)
    uv_gilt = atlas.set_slot(1, 'metal.gold', tint=(1.12, 0.96, 0.56), metallic=0.96, rough_bias=-0.38)
    uv_anc = atlas.set_slot(2, 'metal.ancient.white', tint=(1.04, 1.04, 1.02), metallic=0.45, rough_bias=-0.28)
    uv_turq = atlas.set_slot(3, 'dalab/relief-tile-teal', tint=(0.45, 1.18, 1.12), metallic=0.04, rough_bias=-0.26)

    # Total H = 1.72 m: y = -0.360 .. +1.360 m, Sun-Halo width = 0.30 m (Z in [-0.15..+0.15])
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.360, 0.006), (-0.335, 0.020), (-0.305, 0.015), (0.000, 0.017),
        (0.650, 0.018), (0.980, 0.020),
    ], uv_ash, n_sides=18, cap0=True, cap1=True)
    # Gilt butt ferrule & stepped Tiwanaku ziggurat capital (y = 0.98..1.09)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(-0.360, 0.005), (-0.336, 0.021), (-0.310, 0.016)], uv_gilt, n_sides=16, cap0=True)
    for yi, (ya, wz, wx) in enumerate(((0.995, 0.056, 0.038), (1.028, 0.088, 0.046), (1.062, 0.124, 0.052))):
        add_oriented_box(m, [0.0, ya, 0.0], [wx, 0.032, wz], PbrAtlas1024.UV_HERO_TOP, subdiv=2)

    # 3D Gilt Sun-Halo Ring at [0, 1.205, 0] (radius 0.098 m) + 11 stepped 3D gold sun-rays out to r = 0.150 m!
    cy_h = 1.205
    add_torus_ring(m, [0.0, cy_h, 0.0], 0.096, 0.014, 0.018, uv_gilt, axis='x', n_seg=32, n_sides=8)
    add_torus_ring(m, [0.0, cy_h, 0.0], 0.066, 0.010, 0.022, uv_anc, axis='x', n_seg=28, n_sides=8)
    for k in range(11):
        # 11 sun-rays spanning upper & lateral arc (-145° .. +145° from top +Y)
        ang = math.radians(-140.0 + 280.0 * k / 10.0)
        dy, dz = math.cos(ang), math.sin(ang)
        r_mid = 0.124 if k % 2 == 0 else 0.114
        r_tip = 0.152 if k % 2 == 0 else 0.136
        sweep_curve(m, [
            [0.0, cy_h + 0.094 * dy, 0.094 * dz],
            [0.0, cy_h + r_mid * dy, r_mid * dz],
            [0.0, cy_h + r_tip * dy, r_tip * dz],
        ], [0.011, 0.008, 0.003], [0.009, 0.007, 0.003], uv_gilt, n_sides=6)
        if k % 2 == 0:
            add_sphere(m, [0.0, cy_h + r_tip * dy, r_tip * dz], [0.007, 0.009, 0.009], uv_turq, n_lat=6, n_lon=8)

    # Emissive Cold Teal-White `godteal` Eye of Dalab double-convex lens mounted in center of Sun-Halo!
    add_polar_disc(m, [-0.016, cy_h, 0.0], 'x', 0.062, PbrAtlas1024.UV_HERO_BOT, n_seg=26, n_rad=3, camber=0.014, flip_normal=True)
    add_polar_disc(m, [0.016, cy_h, 0.0], 'x', 0.062, PbrAtlas1024.UV_HERO_BOT, n_seg=26, n_rad=3, camber=0.014, flip_normal=False)

    entry = prop_entry(
        'dalab_solar_eye_staff',
        'Dalab Genepriest Gilt-Bronze Rayed Sun-Halo & Godteal Eye Staff',
        'R', 'fist', 'dalabites', 'Dalab', 'Dalab Sacred & Civic Props',
        kind='spear',
        support=[0.0, 0.24, 0.0, 0.0, 0.74, 0.0],
        lit=True,
    )
    return single_node_scene('dalab_solar_eye_staff', m), atlas.encode_blobs(emissive_arr=emissive), entry


def build_12_dalab_gene_splicer_lancet():
    """#12 dalab_gene_splicer_lancet (R, pinch, lit:True):
       0.05x0.05x0.28 m Ancient white-ceramic & gold biomedical micro-injector with godteal ampoule."""
    atlas = PbrAtlas1024()
    # Top Hero: Glossy Ancient white laboratory ceramic housing w/ gold calibration vernier & Tiwanaku medical sigil!
    atlas.set_hero_base('metal.ancient.white', tint=(1.05, 1.05, 1.03), contrast=1.10, metallic=0.18,
                        rough_bias=-0.38, rough_scale=0.45, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    im_m = Image.new('L', (512, 512), 45)
    d = ImageDraw.Draw(im)
    dm = ImageDraw.Draw(im_m)
    gold = (246, 206, 96, 248)
    teal = (48, 198, 188, 240)
    d.rectangle([0, 48, 512, 84], fill=gold)
    d.rectangle([0, 428, 512, 464], fill=gold)
    dm.rectangle([0, 48, 512, 84], fill=240)
    dm.rectangle([0, 428, 512, 464], fill=240)
    for yt in range(116, 404, 24):
        d.line([(216, yt), (296 if yt % 48 == 20 else 268, yt)], fill=gold, width=4)
        dm.line([(216, yt), (296, yt)], fill=235, width=4)
    d.ellipse([96, 216, 176, 296], outline=gold, fill=teal, width=5)
    atlas.overlay_hero_art(im, bump_strength=2.6, met_pil=im_m, rough_val=0.18, half='top')

    # Bottom Hero: Luminous cold teal-white `godteal` plasmid serum ampoule!
    atlas.set_hero_base('glass.moonglass', tint=(0.58, 1.30, 1.26), contrast=1.15,
                        rough_bias=-0.56, rough_scale=0.22, repeat_y=1.0, repeat_x=1.0, half='bot')
    emissive = np.zeros((1024, 1024, 3), dtype=np.float32)
    emissive[512:1024, :512] = atlas.alb[512:1024, :512] * np.array([0.64, 1.06, 1.02], dtype=np.float32)

    uv_gold = atlas.set_slot(0, 'metal.gold', tint=(1.12, 0.98, 0.58), metallic=0.96, rough_bias=-0.40)
    uv_white = atlas.set_slot(1, 'metal.ancient.white', tint=(1.04, 1.04, 1.02), metallic=0.22, rough_bias=-0.36)
    uv_needle = atlas.set_slot(2, 'metal.paktong.brushed', tint=(1.18, 1.20, 1.24), metallic=0.98, rough_bias=-0.50)

    # Total H = 0.28 m: y = -0.120 .. +0.160 m, envelope 0.05x0.05x0.28 m (pinch grip at [0,0,0])
    m = SculptMesh()
    # Ergonomic Ancient white-ceramic lower barrel (-0.055 .. +0.025) + upper collar (+0.075 .. +0.105)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.088, 0.011), (-0.068, 0.017, 1.0), (-0.010, 0.0155, 1.0), (0.022, 0.0185, 0.5),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=18, cap0=True, cap1=True, flute_amp=0.04, flute_freq=6)
    # Thumb plunger ring & gold micrometer vernier at -Y (-0.120 .. -0.086)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(-0.104, 0.0065), (-0.086, 0.0085)], uv_gold, n_sides=14)
    add_torus_ring(m, [0.0, -0.108, 0.0], 0.0125, 0.0028, 0.0030, uv_gold, axis='x', n_seg=18, n_sides=6)

    # Exposed glowing `godteal` serum glass ampoule chamber (+0.022 .. +0.080) caged by 3 gold ribs!
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.022, 0.0142), (0.051, 0.0150), (0.080, 0.0142),
    ], PbrAtlas1024.UV_HERO_BOT, n_sides=18, cap0=True, cap1=True)
    for k in range(3):
        a = 2.0 * math.pi * k / 3.0
        rx_c, rz_c = 0.0178 * math.cos(a), 0.0178 * math.sin(a)
        sweep_curve(m, [[rx_c, 0.020, rz_c], [rx_c, 0.082, rz_c]], 0.0024, 0.0024, uv_gold, n_sides=6)

    # Stepped gold nozzle chuck (+0.080 .. +0.112) & precision tri-bevel hollow grafting lancet needle (+0.112 .. +0.160)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.080, 0.0185), (0.094, 0.0140), (0.106, 0.0085), (0.114, 0.0045),
    ], uv_gold, n_sides=16, cap0=True, cap1=True)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (0.112, 0.0032), (0.146, 0.0022), (0.160, 0.0005),
    ], uv_needle, n_sides=10, cap1=True)
    # Twin finger-rest wings in white ceramic at y = -0.062 (within 0.048 m width)
    add_oriented_box(m, [0.0, -0.062, 0.0], [0.010, 0.008, 0.046], uv_white, subdiv=1)

    entry = prop_entry(
        'dalab_gene_splicer_lancet',
        'Hall of Reformation Ancient White-Ceramic & Gold Godteal Gene-Splicer Lancet',
        'R', 'pinch', 'dalabites', 'Dalab', 'Dalab Sacred & Civic Props',
        lit=True,
    )
    return single_node_scene('dalab_gene_splicer_lancet', m), atlas.encode_blobs(emissive_arr=emissive), entry


def build_13_dalab_specimen_cryo_caddy():
    """#13 dalab_specimen_cryo_caddy (L, fist, hang:[0,0,1], Slot_Vial_0 & Slot_Seed_0, lit:True):
       0.24x0.20x0.34 m Ancient white-alloy gene-sample & hearthseed field canister."""
    atlas = PbrAtlas1024()
    # Top Hero: Ancient white-alloy cryo-dewar paneling w/ Tiwanaku gold stepped-fret frieze & Eye of Dalab seal!
    atlas.set_hero_base('metal.ancient.white.macro', tint=(1.04, 1.04, 1.02), contrast=1.14, metallic=0.28,
                        rough_bias=-0.30, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    im_m = Image.new('L', (512, 512), 60)
    d = ImageDraw.Draw(im)
    dm = ImageDraw.Draw(im_m)
    gold = (244, 202, 92, 246)
    draw_tiwanaku_stepped_fret(d, 0, 36, 512, 108)
    draw_tiwanaku_stepped_fret(d, 0, 404, 512, 476)
    d.rectangle([156, 180, 356, 332], outline=gold, width=8)
    dm.rectangle([156, 180, 356, 332], fill=235)
    d.ellipse([206, 212, 306, 300], fill=(46, 196, 188, 240), outline=gold, width=5)
    atlas.overlay_hero_art(im, bump_strength=3.2, met_pil=im_m, rough_val=0.22, half='top')

    # Bottom Hero: Cold teal-white `godteal` cryo-cell & gene-vial luminescence!
    atlas.set_hero_base('glass.moonglass', tint=(0.60, 1.30, 1.26), contrast=1.16,
                        rough_bias=-0.54, rough_scale=0.24, repeat_y=1.0, repeat_x=1.0, half='bot')
    emissive = np.zeros((1024, 1024, 3), dtype=np.float32)
    emissive[512:1024, :512] = atlas.alb[512:1024, :512] * np.array([0.62, 1.05, 1.02], dtype=np.float32)

    uv_white = atlas.set_slot(0, 'metal.ancient.white', tint=(1.04, 1.04, 1.02), metallic=0.30, rough_bias=-0.30)
    uv_gold = atlas.set_slot(1, 'metal.gold', tint=(1.12, 0.96, 0.56), metallic=0.95, rough_bias=-0.38)
    uv_seed = atlas.set_slot(2, 'bark.amber', tint=(1.22, 0.84, 0.32), contrast=1.22, rough_bias=-0.28)
    uv_grip = atlas.set_slot(3, 'leather.cuir_bouilli', tint=(0.62, 0.28, 0.20), contrast=1.16)

    # hang:[0, 0, 1] -> Bail handle along Y at [0, 0, 0], cryo canister hangs down along +Z (z = +0.055 .. +0.340 m)!
    m_cad = SculptMesh()
    add_lathe(m_cad, [0.0, 0.0, 0.0], 'y', [
        (-0.048, 0.010), (-0.040, 0.0145), (0.040, 0.0145), (0.048, 0.010),
    ], uv_grip, n_sides=12, cap0=True, cap1=True)
    for sy in (-1.0, 1.0):
        sweep_curve(m_cad, [
            [0.0, sy * 0.046, 0.000], [0.0, sy * 0.088, 0.022],
            [0.0, sy * 0.096, 0.072], [0.0, sy * 0.086, 0.118],
        ], 0.0055, 0.0065, uv_gold, n_sides=8)

    # Hexagonal/fluted Ancient white cryo-canister body along +Z (z = 0.110 .. 0.338, radius ~0.105 m)
    add_lathe(m_cad, [0.0, 0.0, 0.0], 'z', [
        (0.338, 0.078), (0.326, 0.098, 1.0), (0.295, 0.104, 1.0),
        (0.165, 0.104, 1.0), (0.138, 0.094, 0.5), (0.132, 0.068, 0.0),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=18, cap0=True, cap1=True, flute_amp=0.04, flute_freq=6)
    for zr in (0.145, 0.318):
        add_torus_ring(m_cad, [0.0, 0.0, zr], 0.105, 0.0045, 0.0060, uv_gold, axis='z', n_seg=18, n_sides=6)
    # Recessed glowing `godteal` cryo-coolant core ring at top carousel deck (z = 0.130)
    add_polar_disc(m_cad, [0.0, 0.0, 0.130], 'z', 0.064, PbrAtlas1024.UV_HERO_BOT, n_seg=18, n_rad=2, flip_normal=True)
    add_torus_ring(m_cad, [0.0, 0.0, 0.128], 0.068, 0.006, 0.006, uv_white, axis='z', n_seg=18, n_sides=6)

    # Detachable Slot_Vial_0 -> dalab_godteal_gene_vial standing out of top rack (along -Z = upward when hanging!)
    m_vial = SculptMesh()
    add_lathe(m_vial, [0.0, 0.0, 0.0], 'z', [
        (-0.056, 0.006), (-0.048, 0.015), (-0.040, 0.013), (0.018, 0.013),
    ], PbrAtlas1024.UV_HERO_BOT, n_sides=14, cap0=True, cap1=True)
    add_lathe(m_vial, [0.0, 0.0, 0.0], 'z', [(-0.058, 0.008), (-0.046, 0.0165), (-0.038, 0.0145)], uv_gold, n_sides=14, cap0=True)

    # Detachable Slot_Seed_0 -> dalab_hearthseed_pod (golden-amber ribbed cultivar capsule in adjacent cryo well!)
    m_seed = SculptMesh()
    add_lathe(m_seed, [0.0, 0.0, 0.0], 'z', [
        (-0.054, 0.003), (-0.038, 0.018, 1.0), (-0.012, 0.022, 1.0), (0.016, 0.014, 0.5),
    ], uv_seed, n_sides=16, cap0=True, cap1=True, flute_amp=0.10, flute_freq=6)
    add_torus_ring(m_seed, [0.0, 0.0, -0.012], 0.0225, 0.0022, 0.0028, uv_gold, axis='z', n_seg=16, n_sides=6)

    scene = {
        'root_name': 'SpecimenCryoCaddy',
        'root_mesh': m_cad.finalize(),
        'children': [
            {
                'name': 'Slot_Vial_0',
                'mesh': m_vial.finalize(),
                'translation': [-0.026, -0.018, 0.128],
                'extras': {'slot': 'vial_0', 'prop_id': 'dalab_godteal_gene_vial'},
                'children': [],
            },
            {
                'name': 'Slot_Seed_0',
                'mesh': m_seed.finalize(),
                'translation': [0.028, 0.018, 0.128],
                'extras': {'slot': 'seed_0', 'prop_id': 'dalab_hearthseed_pod'},
                'children': [],
            },
        ],
    }
    entry = prop_entry(
        'dalab_specimen_cryo_caddy',
        'Arch-Biologist Ancient White-Alloy Godteal Gene-Vial & Hearthseed Cryo-Caddy',
        'L', 'fist', 'dalabites', 'Dalab', 'Dalab Sacred & Civic Props',
        hang=[0, 0, 1],
        hang_clear=[0.115, 0.08, 0.34],
        slots={
            'Slot_Vial_0': 'dalab_godteal_gene_vial',
            'Slot_Seed_0': 'dalab_hearthseed_pod',
        },
        lit=True,
    )
    return scene, atlas.encode_blobs(emissive_arr=emissive), entry


def build_14_dalab_trader_steelyard_tablet():
    """#14 dalab_trader_steelyard_tablet (L, flat, upright:[1,0,0], Slot_Pouch_0 -> dalab_turq_bead_pouch):
       0.26x0.19x0.08 m fret-carved oak holy fixed-width monospace tally board, brass steelyard & bead pouch.
       Secular trade caste -> ZERO emissive!"""
    atlas = PbrAtlas1024()
    # Top Hero: Cream gesso ledger surface ruled in Dalab's holy fixed-width monospace terminal columns!
    atlas.set_hero_base('stone.stucco.yeseria', tint=(1.02, 0.98, 0.88), contrast=0.85,
                        rough_bias=-0.10, repeat_y=1.0, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    char = (32, 36, 34, 240)
    terra = (176, 56, 36, 225)
    turq = (42, 168, 158, 225)
    draw_tiwanaku_stepped_fret(d, 14, 14, 498, 68)
    draw_tiwanaku_stepped_fret(d, 14, 444, 498, 498)
    # Fixed-width monospace character grid (4 columns x 10 rows imitating The God's terminal output!)
    for cx_r in (136, 256, 376):
        d.line([(cx_r, 82), (cx_r, 432)], fill=terra, width=3)
    rng = np.random.default_rng(1414)
    for ry in range(96, 424, 32):
        d.line([(28, ry + 24), (484, ry + 24)], fill=(196, 186, 164, 165), width=2)
        for col_i, x_start in enumerate((36, 148, 268, 388)):
            for ch_k in range(5):
                gx = x_start + ch_k * 16
                if rng.random() < 0.82:
                    # Crisp fixed-width boxy monospace terminal glyphs!
                    c_ink = terra if (col_i == 0 and ch_k < 2) else (turq if col_i == 3 and ch_k == 4 else char)
                    gtype = int(rng.integers(0, 4))
                    if gtype == 0:
                        d.rectangle([gx, ry + 4, gx + 10, ry + 18], outline=c_ink, width=2)
                    elif gtype == 1:
                        d.line([(gx, ry + 4), (gx + 10, ry + 4), (gx + 5, ry + 18)], fill=c_ink, width=2)
                    elif gtype == 2:
                        d.line([(gx, ry + 11), (gx + 10, ry + 11)], fill=c_ink, width=2)
                        d.line([(gx + 5, ry + 4), (gx + 5, ry + 18)], fill=c_ink, width=2)
                    else:
                        d.line([(gx, ry + 4), (gx, ry + 18), (gx + 10, ry + 18)], fill=c_ink, width=2)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.52, bump_strength=2.6, half='top')

    uv_oak = atlas.set_slot(0, 'wood.carved', tint=(0.64, 0.42, 0.24), contrast=1.22)
    uv_brass = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.24, 1.00, 0.50), metallic=0.94, rough_bias=-0.34)
    uv_pouch = atlas.set_slot(2, 'leather.buckskin', tint=(0.86, 0.52, 0.32), contrast=1.18)
    uv_turq = atlas.set_slot(3, 'dalab/relief-tile-teal', tint=(0.45, 1.15, 1.08), metallic=0.0, rough_bias=-0.26)

    # Rests on LeftHand open palm (+X up): 0.26 m along Y ([-0.13..+0.13]), 0.19 m along Z ([-0.095..+0.095]), x = +0.004..+0.080
    m = SculptMesh()
    add_oriented_box(m, [0.015, 0.0, 0.0], [0.022, 0.260, 0.190],
                     {'default': uv_oak, '+x': PbrAtlas1024.UV_HERO_TOP}, subdiv=3)
    # Raised Sprawl-oak stepped frame molding
    for sz in (-0.090, 0.090):
        add_oriented_box(m, [0.028, 0.0, sz], [0.008, 0.260, 0.012], uv_oak, subdiv=2)

    # Clipped graduated brass steelyard balance beam along +Z rim (y = -0.115..+0.115, z = +0.072, x = +0.036)
    add_lathe(m, [0.036, 0.0, 0.072], 'y', [(-0.112, 0.0038), (0.112, 0.0030)], uv_brass, n_sides=10, cap0=True, cap1=True)
    # Fulcrum shackle, weighing hook & octagonal sliding brass poise weight
    add_torus_ring(m, [0.044, -0.068, 0.072], 0.011, 0.0024, 0.0024, uv_brass, axis='z', n_seg=12, n_sides=6)
    add_lathe(m, [0.040, 0.032, 0.072], 'x', [(-0.014, 0.004), (0.0, 0.015), (0.018, 0.012), (0.024, 0.003)],
              uv_brass, n_sides=8, cap0=True, cap1=True)

    # Detachable Slot_Pouch_0 -> dalab_turq_bead_pouch perched at [+0.026, -0.058, -0.038]!
    m_pch = SculptMesh()
    add_lathe(m_pch, [0.0, 0.0, 0.0], 'x', [
        (0.000, 0.026), (0.014, 0.036, 1.0), (0.032, 0.028, 1.0),
        (0.042, 0.015, 0.6), (0.052, 0.021, 1.0),
    ], uv_pouch, n_sides=16, cap0=True, cap1=False, flute_amp=0.09, flute_freq=7)
    add_torus_ring(m_pch, [0.042, 0.0, 0.0], 0.016, 0.0028, 0.0032, uv_brass, axis='x', n_seg=14, n_sides=6)
    # Turquoise trade beads spilling across open pouch mouth!
    for bk, (by, bz) in enumerate(((0.0, 0.0), (0.009, 0.007), (-0.008, 0.008), (0.006, -0.009), (-0.007, -0.007))):
        add_sphere(m_pch, [0.049 + 0.002 * (bk % 2), by, bz], 0.0068, uv_turq, n_lat=6, n_lon=8)

    scene = {
        'root_name': 'SteelyardTablet',
        'root_mesh': m.finalize(),
        'children': [{
            'name': 'Slot_Pouch_0',
            'mesh': m_pch.finalize(),
            'translation': [0.026, -0.056, -0.036],
            'extras': {'slot': 'pouch_0', 'prop_id': 'dalab_turq_bead_pouch'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'dalab_trader_steelyard_tablet',
        'Dalab Trader Monospace Tally Tablet, Brass Steelyard & Turquoise Bead Pouch',
        'L', 'flat', 'dalabites', 'Dalab', 'Dalab Sacred & Civic Props',
        upright=[1, 0, 0],
        slots={'Slot_Pouch_0': 'dalab_turq_bead_pouch'},
    )
    return scene, atlas.encode_blobs(), entry


def build_15_dalab_lizard_drover_hook():
    """#15 dalab_lizard_drover_hook (R, fist):
       0.15x0.06x1.25 m Sprawl-oak Daranch lizard-herding crook with Cahokia copper collar & rattle-pods."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('dalab/cahokia-copper-repousse', tint=(1.16, 0.72, 0.46), contrast=1.22, metallic=0.92,
                        rough_bias=-0.26, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    draw_tiwanaku_stepped_fret(d, 0, 190, 512, 322)
    atlas.overlay_hero_art(im, met_val=0.65, rough_val=0.30, bump_strength=3.4, half='top')

    uv_oak = atlas.set_slot(0, 'wood.carved', tint=(0.66, 0.44, 0.26), contrast=1.22)
    uv_copper = atlas.set_slot(1, 'dalab/cahokia-copper-repousse', tint=(1.18, 0.68, 0.44), metallic=0.92, rough_bias=-0.28)
    uv_pod = atlas.set_slot(2, 'bark.amber', tint=(0.94, 0.64, 0.28), contrast=1.24, rough_bias=0.05)
    uv_hide = atlas.set_slot(3, 'leather.buckskin', tint=(0.68, 0.36, 0.22))

    # Total H = 1.25 m: y = -0.450 .. +0.800 m
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.450, 0.006), (-0.428, 0.018), (-0.395, 0.0145), (0.000, 0.0165),
        (0.420, 0.0175), (0.580, 0.0190),
    ], uv_oak, n_sides=16, cap0=True, cap1=True)
    # Buckskin grip wrap & Cahokia repoussé copper socket sleeve (+0.55..+0.65)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(-0.080, 0.018), (0.080, 0.018)], uv_hide, n_sides=14)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(0.545, 0.021), (0.600, 0.023), (0.650, 0.020)],
              PbrAtlas1024.UV_HERO_TOP, n_sides=18, cap0=True, cap1=True)

    # Curved blunt Daranch-lizard throat/frill shepherd's crook (+0.645 .. +0.800, z = -0.055 .. +0.088 -> 0.145 m span)
    crook_pts = [
        [0.0, 0.645,  0.000],
        [0.0, 0.715, -0.032],
        [0.0, 0.782,  0.006],
        [0.0, 0.794,  0.058],
        [0.0, 0.742,  0.086],
        [0.0, 0.695,  0.064],
    ]
    sweep_curve(m, crook_pts, [0.017, 0.015, 0.013, 0.011, 0.009, 0.012], 0.013, uv_copper, n_sides=12)
    # 3 acoustic dried rattlepod capsules lashed below collar to call Daranch herd-lizards!
    for kp, (ang_p, yp) in enumerate(((-32.0, 0.525), (0.0, 0.515), (32.0, 0.525))):
        ar = math.radians(ang_p)
        mpd = SculptMesh()
        add_lathe(mpd, [0.0, 0.0, 0.0], 'y', [
            (-0.048, 0.003), (-0.032, 0.016, 1.0), (-0.010, 0.018, 1.0), (0.008, 0.005, 0.0),
        ], uv_pod, n_sides=12, cap0=True, cap1=True, flute_amp=0.12, flute_freq=6)
        mpd.transform(rot_z(18.0 * (kp - 1)) @ rot_x(24.0), [0.022 * math.sin(ar), yp, 0.024 * math.cos(ar)])
        m.merge_mesh(mpd)

    entry = prop_entry(
        'dalab_lizard_drover_hook',
        'Daranch Sprawl-Oak Lizard-Herding Crook with Repousse Copper Collar & Rattlepods',
        'R', 'fist', 'dalabites', 'Dalab', 'Dalab Sacred & Civic Props',
        support=[0.0, -0.22, 0.0, 0.0, 0.44, 0.0],
    )
    return single_node_scene('dalab_lizard_drover_hook', m), atlas.encode_blobs(), entry


def build_16_dalab_rammed_earth_tamper():
    """#16 dalab_rammed_earth_tamper (R, fist):
       0.22x0.22x1.15 m andesite-shod Sprawl-oak Cahokian earth-wall rammer & mound-hoe."""
    atlas = PbrAtlas1024()
    # Top Hero: Dressed grey Tiwanaku andesite stepped block w/ carved stepped-fret relief & ochre earth dust!
    atlas.set_hero_base('stone.tuff.hewn', tint=(0.74, 0.76, 0.78), contrast=1.24,
                        rough_bias=0.06, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    ochre_dust = (176, 118, 62, 165)
    carve_dk = (48, 50, 54, 225)
    carve_hi = (212, 214, 218, 210)
    d.rectangle([0, 380, 512, 512], fill=ochre_dust)
    for xc in range(44, 480, 108):
        d.rectangle([xc - 32, 160, xc + 32, 288], outline=carve_dk, width=8)
        d.rectangle([xc - 18, 174, xc + 18, 274], outline=carve_hi, width=4)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.78, bump_strength=4.0, half='top')

    uv_oak = atlas.set_slot(0, 'wood.beam', tint=(0.64, 0.44, 0.26), contrast=1.20)
    uv_bronze = atlas.set_slot(1, 'armor.lamellar.bronze', tint=(1.12, 0.88, 0.48), metallic=0.90, rough_bias=-0.22)
    uv_hide = atlas.set_slot(2, 'leather.buckskin', tint=(0.58, 0.34, 0.22))

    # Total H = 1.15 m: y = -0.450 .. +0.700 m; stepped 0.22x0.22 m andesite rammer block at +Y (+0.54..+0.70), T-grip at -0.45!
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.435, 0.018), (0.000, 0.019), (0.480, 0.022), (0.550, 0.028),
    ], uv_oak, n_sides=16, cap0=True, cap1=True)
    # Two-hand Cahokian Sprawl-oak crossbar T-handle at y = -0.435
    add_lathe(m, [0.0, -0.435, 0.0], 'z', [(-0.088, 0.015), (0.088, 0.015)], uv_oak, n_sides=12, cap0=True, cap1=True)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(-0.085, 0.0205), (0.085, 0.0205)], uv_hide, n_sides=14)

    # Bronze socket collar & side mound-scraping hoe blade (+0.485..+0.535, extending to z = +0.108)
    add_oriented_box(m, [0.0, 0.515, 0.0], [0.064, 0.056, 0.064], uv_bronze, subdiv=1)
    add_oriented_box(m, [0.0, 0.508, 0.068], [0.112, 0.014, 0.082], uv_bronze, R=rot_x(18.0), subdiv=2)

    # Stepped Tiwanaku dressed-andesite earth-ramming block (0.215 x 0.215 m footprint at y = +0.700 m!)
    add_oriented_box(m, [0.0, 0.568, 0.0], [0.148, 0.048, 0.148], PbrAtlas1024.UV_HERO_TOP, subdiv=2)
    add_oriented_box(m, [0.0, 0.618, 0.0], [0.184, 0.052, 0.184], PbrAtlas1024.UV_HERO_TOP, subdiv=2)
    add_oriented_box(m, [0.0, 0.672, 0.0], [0.216, 0.056, 0.216], PbrAtlas1024.UV_HERO_TOP, subdiv=3)

    entry = prop_entry(
        'dalab_rammed_earth_tamper',
        'Cahokian Dressed-Andesite Stepped Rammed-Earth Wall Tamper & Bronze Mound-Hoe',
        'R', 'fist', 'dalabites', 'Dalab', 'Dalab Sacred & Civic Props',
        support=[0.0, -0.24, 0.0, 0.0, 0.46, 0.0],
    )
    return single_node_scene('dalab_rammed_earth_tamper', m), atlas.encode_blobs(), entry


def build_17_dalab_rattle_coffee_gourd():
    """#17 dalab_rattle_coffee_gourd (R, wide, upright:[0,1,0], Sip_0..2):
       0.11x0.11x0.15 m terracotta & cream stepped-fret mug of dark roasted rattlepod coffee."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('ceramic.terracotta', tint=(1.04, 0.52, 0.36), contrast=1.18,
                        rough_bias=-0.16, repeat_y=1.2, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    draw_tiwanaku_stepped_fret(d, 0, 96, 512, 236)
    draw_tiwanaku_stepped_fret(d, 0, 310, 512, 412)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.34, bump_strength=3.0, half='top')

    # Bottom Hero: Rich espresso-dark roasted rattlepod coffee w/ golden-hazelnut crema swirl!
    atlas.set_hero_base('wood.kundal.abysslac', tint=(0.34, 0.18, 0.10), contrast=1.15,
                        rough_bias=-0.50, rough_scale=0.25, repeat_y=1.0, repeat_x=1.0, half='bot')
    cf_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    cfd = ImageDraw.Draw(cf_im)
    cfd.ellipse([18, 18, 494, 494], outline=(198, 134, 72, 230), width=28)
    cfd.arc([108, 108, 404, 404], 25, 295, fill=(214, 152, 88, 195), width=16)
    atlas.overlay_hero_art(cf_im, met_val=0.0, rough_val=0.10, bump_strength=1.2, half='bot')

    uv_cream = atlas.set_slot(0, 'stone.stucco.yeseria', tint=(1.02, 0.96, 0.86), rough_bias=-0.20)
    uv_dark = atlas.set_slot(1, 'ceramic.terracotta.sooty', tint=(0.36, 0.24, 0.18))

    # Centered slightly out of R palm (+X = 0.038 m) for `wide` mug grip; H = 0.15 m (-0.068 .. +0.082 m)
    cx = 0.038
    m_mug = SculptMesh()
    # Waisted Tiwanaku kero-profiled terracotta & cured-gourd mug (outer + inner wall)
    add_lathe(m_mug, [cx, 0.0, 0.0], 'y', [
        (-0.068, 0.036), (-0.058, 0.044), (-0.012, 0.041), (0.046, 0.049),
        (0.080, 0.054), (0.082, 0.050), (0.076, 0.047), (-0.052, 0.036),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=26, cap0=True, cap1=True)
    add_polar_disc(m_mug, [cx, -0.051, 0.0], 'y', 0.036, uv_dark, n_seg=22, n_rad=2)
    add_torus_ring(m_mug, [cx, 0.080, 0.0], 0.052, 0.0032, 0.0032, uv_cream, axis='y', n_seg=26, n_sides=6)
    # Stepped terracotta ear-handle toward -X ([0, 0, 0] grip zone)
    sweep_curve(m_mug, [
        [cx - 0.044, 0.052, 0.0], [-0.008, 0.052, 0.0], [-0.010, -0.028, 0.0], [cx - 0.040, -0.034, 0.0],
    ], 0.0075, 0.0110, uv_cream, n_sides=8)

    children = build_sip_children(cx, 0.0, [
        ('Sip_0', 0.066, 0.0475, 0),
        ('Sip_1', 0.026, 0.0430, 1),
        ('Sip_2', -0.018, 0.0385, 2),
    ], PbrAtlas1024.UV_HERO_BOT)

    scene = {'root_name': 'RattleCoffeeGourd', 'root_mesh': m_mug.finalize(), 'children': children}
    entry = prop_entry(
        'dalab_rattle_coffee_gourd',
        'Dalab Stepped-Fret Terracotta Kero Mug of Dark Roasted Rattlepod Coffee',
        'R', 'wide', 'dalabites', 'Dalab', 'Dalab Sacred & Civic Props',
        upright=[0, 1, 0],
        point=[0.080, 0.083, -0.033],
        edible={'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
    )
    return scene, atlas.encode_blobs(), entry


def build_18_dalab_acorn_flamecake_wedge():
    """#18 dalab_acorn_flamecake_wedge (L, wide, Bite_0..2):
       0.14x0.12x0.05 m leached Sprawl-oak acorn & emmer solar flatbread glazed with crimson Flame parasol."""
    atlas = PbrAtlas1024()
    # Top Hero: Glossy crimson-scarlet Flame-parasol mushroom reduction glaze w/ radial solar scoring & toasted seeds!
    atlas.set_hero_base('food.crust', tint=(1.12, 0.76, 0.42), contrast=1.22,
                        rough_bias=-0.10, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse([36, 36, 476, 476], fill=(188, 36, 28, 232), outline=(228, 154, 68, 240), width=26)
    for k in range(10):
        a = 2.0 * math.pi * k / 10.0
        d.line([(256, 256), (256 + 195 * math.cos(a), 256 + 195 * math.sin(a))], fill=(244, 186, 92, 215), width=6)
    d.ellipse([208, 208, 304, 304], fill=(248, 204, 96, 235), outline=(136, 22, 18, 240), width=6)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.22, bump_strength=3.2, half='top')

    uv_crust = atlas.set_slot(0, 'food.crust', tint=(0.94, 0.68, 0.40), contrast=1.20)
    uv_crumb = atlas.set_slot(1, 'food.crust', tint=(1.08, 0.88, 0.60), contrast=1.12, rough_bias=0.12)

    # Held in LeftHand `wide` grip: 0.14 m along Z ([-0.02..+0.12]), 0.12 m along Y ([-0.06..+0.06]), 0.046 m thick along X (+X out of palm!)
    def eval_wedge(u, s):
        # s in [0..1] from gripped wide arc (z = -0.02) out to solar wedge tip (z = +0.120); u in [-1..1] across Y width
        zv = -0.020 + 0.140 * s
        half_y = (0.058 * (1.0 - 0.62 * s) + 0.008) * math.sqrt(max(0.08, 1.0 - 0.18 * u * u))
        yv = u * half_y
        dome = 0.012 * (1.0 - 0.55 * u * u) * math.sin(math.pi * min(1.0, 0.15 + 0.78 * s))
        pt_top = np.array([0.038 + dome, yv, zv], dtype=float)
        pt_bot = np.array([0.006, yv * 0.96, zv], dtype=float)
        return pt_top, pt_bot, (0.5 * (u + 1.0), s)

    s_b0 = lambda u: 0.66 - 0.05 * (1.0 - u * u)
    s_b1 = lambda u: 0.34 - 0.05 * (1.0 - u * u)
    s_0 = lambda _u: 0.0
    s_1 = lambda _u: 1.0

    m0, m1, m2 = SculptMesh(), SculptMesh(), SculptMesh()
    # Bite_0 = outer tip [s_b0..1.0], Bite_1 = middle [s_b1..s_b0], Bite_2 = gripped heel [0.0..s_b1]
    add_bite_stage_patch(m0, eval_wedge, s_b0, s_1, PbrAtlas1024.UV_HERO_TOP, uv_crust, uv_crumb,
                         cap_s0_crumb=True, cap_s1_crumb=True, top_axis=0)
    add_bite_stage_patch(m1, eval_wedge, s_b1, s_b0, PbrAtlas1024.UV_HERO_TOP, uv_crust, uv_crumb,
                         cap_s0_crumb=True, cap_s1_crumb=True, top_axis=0)
    add_bite_stage_patch(m2, eval_wedge, s_0, s_b1, PbrAtlas1024.UV_HERO_TOP, uv_crust, uv_crumb,
                         cap_s0_crumb=True, cap_s1_crumb=True, top_axis=0)

    # Empty root node so after 3rd bite the flatbread is completely eaten!
    scene = {
        'root_name': 'FlamecakeWedge',
        'root_mesh': None,
        'children': [
            {'name': 'Bite_0', 'mesh': m0.finalize(), 'translation': [0.0, 0.0, 0.0],
             'extras': {'stage': 0, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_1', 'mesh': m1.finalize(), 'translation': [0.0, 0.0, 0.0],
             'extras': {'stage': 1, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_2', 'mesh': m2.finalize(), 'translation': [0.0, 0.0, 0.0],
             'extras': {'stage': 2, 'edible': 'food'}, 'children': []},
        ],
    }
    entry = prop_entry(
        'dalab_acorn_flamecake_wedge',
        'Sprawl-Oak Leached Acorn Solar Flatbread Glazed with Crimson Flame-Parasol',
        'L', 'wide', 'dalabites', 'Dalab', 'Dalab Sacred & Civic Props',
        point=[0.034, 0.0, 0.115],
        point_l=[0.034, 0.0, 0.115],
        edible={'kind': 'food', 'mode': 'eat', 'stages': ['Bite_0', 'Bite_1', 'Bite_2']},
    )
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# GROUP 1C — Fellgangs (`fellgangs` — 9 Props: Salvage Rail/Roadsign, Glacier Ice, Slate, Copper, Kradz)
# ==============================================================================
def build_19_fg_stairman_rope_gin_hook():
    """#19 fg_stairman_rope_gin_hook (R, fist, Slot_Coil_0 -> fg_hemp_vote_coil):
       0.24x0.14x0.88 m Chimes-Gorge stairman brake-hook + tarred hemp family 'vote-rope' coil."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('fellgang/roadsign-plaid-salvage', tint=(1.04, 1.00, 0.92), contrast=1.22, metallic=0.55,
                        rough_bias=-0.10, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Yellow/black Chimes-Gorge hazard chevron salvage gusset plate
    d.rectangle([0, 120, 512, 392], fill=(236, 186, 32, 235))
    for xc in range(-256, 512, 96):
        d.polygon([(xc, 392), (xc + 48, 392), (xc + 188, 120), (xc + 140, 120)], fill=(28, 28, 30, 235))
    atlas.overlay_hero_art(im, met_val=0.65, rough_val=0.38, bump_strength=3.0, half='top')

    uv_ash = atlas.set_slot(0, 'wood.weathered_brown_planks', tint=(0.82, 0.64, 0.44), contrast=1.22)
    uv_iron = atlas.set_slot(1, 'metal.iron.pitted', tint=(0.68, 0.70, 0.74), metallic=0.88, rough_bias=-0.12)
    uv_tyre = atlas.set_slot(2, 'rubber.tyre', tint=(0.36, 0.36, 0.38), contrast=1.20, rough_bias=0.14)
    uv_rope = atlas.set_slot(3, 'fibre.rope.twist', tint=(0.74, 0.56, 0.36), contrast=1.26, repeat=3.0)
    uv_tally = atlas.set_slot(4, 'cloth.wool', tint=(1.15, 0.24, 0.18), contrast=1.18)

    # Total H = 0.88 m: y = -0.280 .. +0.600 m
    m_hk = SculptMesh()
    add_lathe(m_hk, [0.0, 0.0, 0.0], 'y', [
        (-0.280, 0.008), (-0.255, 0.021), (-0.220, 0.017), (0.000, 0.0185),
        (0.340, 0.020), (0.435, 0.023),
    ], uv_ash, n_sides=16, cap0=True, cap1=True)
    # Vulcanized salvaged tyre-tread cable-brake friction shoe bolted at y = +0.26..+0.39 (+Z side)
    add_oriented_box(m_hk, [0.0, 0.325, 0.030], [0.046, 0.130, 0.032], uv_tyre, subdiv=2)
    add_oriented_box(m_hk, [0.0, 0.415, 0.0], [0.044, 0.072, 0.056], PbrAtlas1024.UV_HERO_TOP, subdiv=2)

    # Forged bog-iron Chimes-Gorge gin-sheave brake hook (+0.43 .. +0.60 m) + rear belay horn at y = +0.22
    hook_pts = [
        [0.0, 0.430,  0.000], [0.0, 0.515, -0.038], [0.0, 0.588,  0.008],
        [0.0, 0.592,  0.068], [0.0, 0.535,  0.088], [0.0, 0.492,  0.062],
    ]
    sweep_curve(m_hk, hook_pts, [0.018, 0.016, 0.014, 0.011, 0.008, 0.004], 0.014, uv_iron, n_sides=10)
    sweep_curve(m_hk, [[0.0, 0.225, -0.016], [0.0, 0.248, -0.058], [0.0, 0.285, -0.064]],
                [0.011, 0.009, 0.006], 0.009, uv_iron, n_sides=8)

    # Detachable Slot_Coil_0 -> fg_hemp_vote_coil (tarred hemp Blakhed family "vote-rope" hank slung on belay horn!)
    m_coil = SculptMesh()
    for ci, x_off in enumerate((-0.018, -0.006, 0.006, 0.018)):
        # Oval hank loop along Y-Z
        angs = np.linspace(0.0, 2.0 * math.pi, 25)
        c_pts = [[x_off, -0.085 + 0.095 * math.sin(a), 0.062 * math.cos(a)] for a in angs]
        sweep_curve(m_coil, c_pts, 0.0085, 0.0085, uv_rope, n_sides=8, cap0=False, cap1=False)
    # Red woollen Blakhed family vote-knot whipping band at top of hank
    add_oriented_box(m_coil, [0.0, 0.008, 0.0], [0.052, 0.026, 0.030], uv_tally, subdiv=1)

    scene = {
        'root_name': 'StairmanGinHook',
        'root_mesh': m_hk.finalize(),
        'children': [{
            'name': 'Slot_Coil_0',
            'mesh': m_coil.finalize(),
            'translation': [0.0, 0.242, -0.058],
            'extras': {'slot': 'coil_0', 'prop_id': 'fg_hemp_vote_coil'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'fg_stairman_rope_gin_hook',
        'Blakhed Chimes-Gorge Stairman Tyre-Brake Gin Hook & Hemp Vote-Rope Coil',
        'R', 'fist', 'fellgangs', 'Fellgangs', 'Fellgang Mountain & Salvage Props',
        support=[0.0, -0.18, 0.0, 0.0, 0.36, 0.0],
        slots={'Slot_Coil_0': 'fg_hemp_vote_coil'},
    )
    return scene, atlas.encode_blobs(), entry


def build_20_fg_glacier_ice_saw_tongs():
    """#20 fg_glacier_ice_saw_tongs (L, fist, Slot_Ice_0 -> fg_glacier_ice_block):
       0.28x0.22x0.56 m scissor-hinged bog-iron ice tongs gripping a translucent 12 kg glacier ice block."""
    atlas = PbrAtlas1024()
    # Top Hero: Translucent cyan-blue saw-scored glacier ice block (`ice.glacier`) w/ internal frost planes & kerf lines!
    atlas.set_hero_base('ice.glacier', tint=(0.82, 1.08, 1.22), contrast=1.22,
                        rough_bias=-0.42, rough_scale=0.38, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    frost = (236, 250, 255, 195)
    deep_ice = (38, 118, 168, 165)
    d.rectangle([16, 16, 496, 496], outline=frost, width=16)
    for yk in range(52, 480, 44):
        d.line([(20, yk), (492, yk + 12)], fill=frost, width=2)
    d.line([(86, 60), (248, 280), (412, 430)], fill=deep_ice, width=8)
    d.line([(390, 90), (220, 260), (120, 440)], fill=frost, width=4)
    atlas.overlay_hero_art(im, met_val=0.04, rough_val=0.10, bump_strength=2.4, half='top')

    uv_iron = atlas.set_slot(0, 'metal.iron.pitted', tint=(0.64, 0.68, 0.74), metallic=0.88, rough_bias=-0.14)
    uv_rust = atlas.set_slot(1, 'metal.rust.fine', tint=(0.86, 0.58, 0.42), metallic=0.62, rough_bias=0.06)
    uv_wrap = atlas.set_slot(2, 'leather.buckskin', tint=(0.48, 0.30, 0.20))

    # Held at top leather-wrapped ring bail [0, 0, 0] in L fist; tongs & 12 kg glacier ice block extend along -Y (down) or +Z?
    # Note: no hang key in scope (`L (fist)`), envelope 0.28x0.22x0.56 m -> top chain-handle at [0,0,0], scissor jaws & ice block
    # spanning y = -0.46 .. +0.10 m!
    m_tongs = SculptMesh()
    # Top leather-sheathed iron lifting handle bar along Y at [0, -0.05..+0.05, 0] + swivel ring at y = -0.06
    add_lathe(m_tongs, [0.0, 0.0, 0.0], 'y', [(-0.052, 0.015), (0.052, 0.015)], uv_wrap, n_sides=12, cap0=True, cap1=True)
    for sy in (-0.050, 0.050):
        sweep_curve(m_tongs, [[0.0, sy, 0.0], [-0.042, sy * 0.6, 0.0], [-0.068, 0.0, 0.0]], 0.006, 0.006, uv_iron, n_sides=8)
    add_torus_ring(m_tongs, [-0.082, 0.0, 0.0], 0.020, 0.0055, 0.0055, uv_iron, axis='y', n_seg=16, n_sides=6)

    # Scissor-hinged bog-iron ice caliper arms opening in Z around x = -0.18..-0.09 (serrated ice-saw spine on outer edge!)
    for sgn_z in (-1.0, 1.0):
        # Link from ring (-0.095, 0, 0) through scissor pivot (-0.155, 0, 0) out to curved talon gripping ice sides at z = +-0.105!
        jaw_pts = [
            [-0.095, 0.0, sgn_z * 0.018],
            [-0.155, 0.0, 0.0],
            [-0.195, 0.0, -sgn_z * 0.118],
            [-0.285, 0.0, -sgn_z * 0.126],
            [-0.355, 0.0, -sgn_z * 0.092],
        ]
        sweep_curve(m_tongs, jaw_pts, 0.008, 0.013, uv_iron, n_sides=8)
        # 5 saw-teeth along outer spine of upper jaw
        for kt, xt in enumerate(np.linspace(-0.205, -0.295, 5)):
            add_oriented_box(m_tongs, [xt, 0.0, -sgn_z * 0.136], [0.014, 0.006, 0.016], uv_rust, R=rot_y(sgn_z * 28.0), subdiv=1)
    # Heavy iron scissor rivet at [-0.155, 0.0, 0.0]
    add_lathe(m_tongs, [-0.155, 0.0, 0.0], 'y', [(-0.018, 0.015), (0.018, 0.015)], uv_rust, n_sides=14, cap0=True, cap1=True)

    # Detachable Slot_Ice_0 -> fg_glacier_ice_block: saw-cut 12 kg glacier block (0.23 x 0.21 x 0.19 m) clamped in jaws!
    m_ice = SculptMesh()
    add_oriented_box(m_ice, [0.0, 0.0, 0.0], [0.220, 0.210, 0.188], PbrAtlas1024.UV_HERO_TOP, subdiv=3)
    # Chipped chamfered ice corners
    add_oriented_box(m_ice, [0.0, 0.0, 0.0], [0.204, 0.222, 0.174], PbrAtlas1024.UV_HERO_TOP, R=rot_x(4.0), subdiv=2)

    scene = {
        'root_name': 'GlacierIceTongs',
        'root_mesh': m_tongs.finalize(),
        'children': [{
            'name': 'Slot_Ice_0',
            'mesh': m_ice.finalize(),
            'translation': [-0.345, 0.0, 0.0],
            'extras': {'slot': 'ice_0', 'prop_id': 'fg_glacier_ice_block'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'fg_glacier_ice_saw_tongs',
        'Fowler-Icecutter Scissor Bog-Iron Ice-Saw Tongs & 12 kg Glacier Ice Block',
        'L', 'fist', 'fellgangs', 'Fellgangs', 'Fellgang Mountain & Salvage Props',
        slots={'Slot_Ice_0': 'fg_glacier_ice_block'},
    )
    return scene, atlas.encode_blobs(), entry


def build_21_fg_fowler_ash_egg_creel():
    """#21 fg_fowler_ash_egg_creel (L, fist, hang:[0,0,1], Slot_Egg_0 & Slot_Crock_0):
       0.28x0.24x0.34 m plaited willow cliff-basket with ash-packed cliff-flyer eggs & wall-honey crock."""
    atlas = PbrAtlas1024()
    # Top Hero: Speckled sea-green & slate-spotted Blakhed cliff-flyer eggshell!
    atlas.set_hero_base('stone.soapstone', tint=(0.76, 1.04, 0.94), contrast=1.12,
                        rough_bias=-0.18, repeat_y=1.0, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    rng = np.random.default_rng(2101)
    for _ in range(110):
        ex, ey = int(rng.integers(24, 488)), int(rng.integers(24, 488))
        er = int(rng.integers(4, 14))
        d.ellipse([ex - er, ey - er, ex + er, ey + int(er * 0.8)], fill=(58, 46, 38, 205))
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.36, bump_strength=1.8, half='top')

    uv_wicker = atlas.set_slot(0, 'fibre.wicker', tint=(0.86, 0.68, 0.44), contrast=1.26, repeat=2.5)
    uv_ashbed = atlas.set_slot(1, 'ash.hearth', tint=(0.88, 0.86, 0.84), contrast=1.18, rough_bias=0.18)
    uv_crock = atlas.set_slot(2, 'ceramic.glaze', tint=(0.86, 0.56, 0.26), contrast=1.20, rough_bias=-0.26)
    uv_wax = atlas.set_slot(3, 'wax.tallow', tint=(1.12, 0.88, 0.36), rough_bias=-0.10)
    uv_strap = atlas.set_slot(4, 'leather.cuir_bouilli', tint=(0.48, 0.28, 0.18))

    # hang:[0, 0, 1] -> Twisted willow bail along Y at [0, 0, 0], creel hangs down along +Z (z = +0.06 .. +0.34 m)!
    m_cr = SculptMesh()
    add_lathe(m_cr, [0.0, 0.0, 0.0], 'y', [(-0.052, 0.014), (0.052, 0.014)], uv_strap, n_sides=12, cap0=True, cap1=True)
    for sy in (-1.0, 1.0):
        sweep_curve(m_cr, [
            [0.0, sy * 0.048, 0.000], [0.0, sy * 0.102, 0.032],
            [0.0, sy * 0.118, 0.088], [0.0, sy * 0.112, 0.135],
        ], 0.0085, 0.0085, uv_wicker, n_sides=8, flute_amp=0.14, flute_freq=5)

    # D-shaped/oval cliff-fowler willow creel basket along +Z (z = 0.128 .. 0.336)
    zs_c = np.linspace(0.128, 0.336, 10)
    rings_c = np.zeros((10, 22, 3), dtype=float)
    for i, zv in enumerate(zs_c):
        uz = (zv - 0.128) / 0.208
        bulge = 1.0 + 0.14 * math.sin(math.pi * uz) - 0.12 * (uz ** 2)
        rx = 0.108 * bulge
        ry = 0.126 * bulge
        for k, a in enumerate(np.linspace(0.0, 2.0 * math.pi, 22, endpoint=False)):
            rings_c[i, k] = [rx * math.cos(a), ry * math.sin(a), zv]
    add_loft(m_cr, rings_c, uv_wicker, cap0=False, cap1=True)
    # Rolled braided willow rim torus & grey hearth-ash cushioning bed at z = 0.158
    add_torus_ring(m_cr, [0.0, 0.0, 0.130], 0.118, 0.011, 0.011, uv_wicker, axis='z', n_seg=24, n_sides=8)
    add_polar_disc(m_cr, [0.0, 0.0, 0.160], 'z', 0.110, uv_ashbed, n_seg=22, n_rad=3, camber=-0.010, flip_normal=True)

    # Detachable Slot_Egg_0 -> fg_cliff_flyer_eggs (3 large speckled cliff-flyer eggs nestled in hearth ash!)
    m_eggs = SculptMesh()
    for ox, oy, oz, tilt in ((-0.032, -0.028, -0.012, 18.0), (0.026, -0.044, -0.010, -22.0), (-0.004, 0.012, -0.014, 12.0)):
        me = SculptMesh()
        add_lathe(me, [0.0, 0.0, 0.0], 'z', [
            (-0.038, 0.004), (-0.024, 0.022), (0.004, 0.028), (0.026, 0.018), (0.032, 0.004),
        ], PbrAtlas1024.UV_HERO_TOP, n_sides=14, cap0=True, cap1=True)
        me.transform(rot_x(tilt) @ rot_y(-tilt * 0.6), [ox, oy, oz])
        m_eggs.merge_mesh(me)

    # Detachable Slot_Crock_0 -> fg_wall_honey_crock (amber salt-glazed stoneware honey pot w/ yellow beeswax cap!)
    m_crk = SculptMesh()
    add_lathe(m_crk, [0.0, 0.0, 0.0], 'z', [
        (-0.056, 0.026), (-0.044, 0.022), (-0.022, 0.038), (0.018, 0.036), (0.034, 0.028),
    ], uv_crock, n_sides=18, cap0=True, cap1=True)
    add_lathe(m_crk, [0.0, 0.0, 0.0], 'z', [(-0.062, 0.022), (-0.052, 0.029), (-0.044, 0.026)], uv_wax, n_sides=16, cap0=True)

    scene = {
        'root_name': 'FowlerEggCreel',
        'root_mesh': m_cr.finalize(),
        'children': [
            {
                'name': 'Slot_Egg_0',
                'mesh': m_eggs.finalize(),
                'translation': [-0.018, -0.024, 0.152],
                'extras': {'slot': 'egg_0', 'prop_id': 'fg_cliff_flyer_eggs'},
                'children': [],
            },
            {
                'name': 'Slot_Crock_0',
                'mesh': m_crk.finalize(),
                'translation': [0.028, 0.042, 0.154],
                'extras': {'slot': 'crock_0', 'prop_id': 'fg_wall_honey_crock'},
                'children': [],
            },
        ],
    }
    entry = prop_entry(
        'fg_fowler_ash_egg_creel',
        'Blakhed Cliff-Fowler Plaited Willow Ash-Bedded Egg Creel & Wall-Honey Crock',
        'L', 'fist', 'fellgangs', 'Fellgangs', 'Fellgang Mountain & Salvage Props',
        hang=[0, 0, 1],
        hang_clear=[0.135, 0.08, 0.34],
        slots={
            'Slot_Egg_0': 'fg_cliff_flyer_eggs',
            'Slot_Crock_0': 'fg_wall_honey_crock',
        },
    )
    return scene, atlas.encode_blobs(), entry


def build_22_fg_slate_splitting_maul_crook():
    """#22 fg_slate_splitting_maul_crook (R, fist):
       0.20x0.08x1.32 m dual Slatebank splitting hammer & copper-bound fell-drover crook."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('metal.iron.pitted', tint=(0.76, 0.80, 0.86), contrast=1.24, metallic=0.90,
                        rough_bias=-0.20, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Beaten native-copper inlay tally chevrons on Slatebank maul cheeks
    cu = (226, 126, 74, 240)
    d.rectangle([0, 48, 512, 86], fill=cu)
    d.rectangle([0, 426, 512, 464], fill=cu)
    for xc in range(48, 480, 96):
        d.line([(xc - 28, 220), (xc, 168), (xc + 28, 220)], fill=cu, width=8)
        d.line([(xc - 28, 292), (xc, 344), (xc + 28, 292)], fill=cu, width=8)
    atlas.overlay_hero_art(im, met_val=0.92, rough_val=0.26, bump_strength=3.4, half='top')

    uv_fir = atlas.set_slot(0, 'wood.beam', tint=(0.74, 0.54, 0.34), contrast=1.22)
    uv_copper = atlas.set_slot(1, 'metal.copper.mantra', tint=(1.18, 0.68, 0.44), metallic=0.92, rough_bias=-0.28)
    uv_slate = atlas.set_slot(2, 'roof.scale.slate', tint=(0.56, 0.62, 0.70), contrast=1.20)
    uv_leather = atlas.set_slot(3, 'leather.buckskin', tint=(0.46, 0.28, 0.18))

    # Total H = 1.32 m: y = -0.440 .. +0.880 m
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.440, 0.008), (-0.415, 0.019), (-0.380, 0.0155), (0.000, 0.0175),
        (0.560, 0.0185), (0.695, 0.0215),
    ], uv_fir, n_sides=16, cap0=True, cap1=True)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(-0.085, 0.019), (0.085, 0.019)], uv_leather, n_sides=14)
    for yc in (-0.39, 0.34, 0.64):
        add_torus_ring(m, [0.0, yc, 0.0], 0.0205, 0.0032, 0.0065, uv_copper, axis='y', n_seg=16, n_sides=6)

    # Transverse Slatebank splitting maul + broad riving chisel head at y = +0.695 (z = -0.100 .. +0.100 -> 0.20 m span!)
    add_oriented_box(m, [0.0, 0.695, -0.046], [0.048, 0.052, 0.098], PbrAtlas1024.UV_HERO_TOP, subdiv=2)
    # Sharp thin slate-riving chisel wedge extending toward +Z (+0.004 .. +0.102)
    ch_sp = [(0.004, 0.724), (0.068, 0.720), (0.102, 0.716)]
    ch_ed = [(0.004, 0.666), (0.068, 0.670), (0.102, 0.674)]
    add_blade_loft(m, ch_ed, ch_sp, [0.044, 0.022, 0.003], PbrAtlas1024.UV_HERO_TOP, fuller=0.10, diamond_sharp=0.45)

    # Recurved native-copper-sheathed mountain fell-drover crook rising above maul (+0.715 .. +0.880 m)
    crook_pts = [
        [0.0, 0.715,  0.000], [0.0, 0.795, -0.032], [0.0, 0.868,  0.008],
        [0.0, 0.872,  0.058], [0.0, 0.818,  0.072],
    ]
    sweep_curve(m, crook_pts, [0.016, 0.014, 0.012, 0.010, 0.006], 0.013, uv_copper, n_sides=12)

    entry = prop_entry(
        'fg_slate_splitting_maul_crook',
        'Slatebank Quarry Splitting Chisel-Maul & Copper-Bound Fell-Drover Crook',
        'R', 'fist', 'fellgangs', 'Fellgangs', 'Fellgang Mountain & Salvage Props',
        support=[0.0, -0.26, 0.0, 0.0, 0.54, 0.0],
    )
    return single_node_scene('fg_slate_splitting_maul_crook', m), atlas.encode_blobs(), entry


def build_23_fg_malachite_cold_planish_hammer():
    """#23 fg_malachite_cold_planish_hammer (R, fist, Slot_Plate_0 -> fg_hammered_copper_sheet):
       0.16x0.07x0.44 m Copper-Glacier cold-work raising hammer with hammered malachite-copper sheet."""
    atlas = PbrAtlas1024()
    # Top Hero: Planished West-Rift native copper repoussé dish w/ concentric hammer facets & banded green malachite rim!
    atlas.set_hero_base('metal.copper.mantra', tint=(1.22, 0.68, 0.44), contrast=1.24, metallic=0.94,
                        rough_bias=-0.30, repeat_y=1.0, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    im_m = Image.new('L', (512, 512), 235)
    d = ImageDraw.Draw(im)
    dm = ImageDraw.Draw(im_m)
    mal_g = (42, 168, 108, 230)
    cu_hi = (252, 178, 122, 235)
    d.ellipse([18, 18, 494, 494], outline=mal_g, width=38)
    dm.ellipse([18, 18, 494, 494], outline=45, width=38)
    rng = np.random.default_rng(2323)
    for r_ring in (64, 118, 172):
        n_f = max(8, r_ring // 9)
        for k in range(n_f):
            a = 2.0 * math.pi * k / float(n_f) + float(rng.uniform(-0.08, 0.08))
            fx, fy = int(256 + r_ring * math.cos(a)), int(256 + r_ring * math.sin(a))
            d.ellipse([fx - 18, fy - 14, fx + 18, fy + 14], outline=cu_hi, width=3)
    atlas.overlay_hero_art(im, bump_strength=3.6, met_pil=im_m, rough_val=0.22, half='top')

    uv_ash = atlas.set_slot(0, 'wood.carved', tint=(0.78, 0.58, 0.36), contrast=1.20)
    uv_iron = atlas.set_slot(1, 'metal.steel.hammered', tint=(0.82, 0.84, 0.90), metallic=0.94, rough_bias=-0.32)
    uv_copper = atlas.set_slot(2, 'metal.copper.mantra', tint=(1.20, 0.66, 0.42), metallic=0.94, rough_bias=-0.28)
    uv_mal = atlas.set_slot(3, 'rock.malachite', tint=(0.42, 1.18, 0.78), contrast=1.26, rough_bias=-0.20)

    # Total H = 0.44 m: y = -0.160 .. +0.280 m
    m_hm = SculptMesh()
    # Swelled ash planishing haft (-0.160 .. +0.280) w/ banded Copper-Glacier malachite pommel cabochon
    add_lathe(m_hm, [0.0, 0.0, 0.0], 'y', [
        (-0.156, 0.015), (-0.125, 0.019), (-0.045, 0.0155), (0.045, 0.0165),
        (0.185, 0.0140), (0.255, 0.0185), (0.280, 0.0160),
    ], uv_ash, n_sides=16, cap0=True, cap1=True)
    add_sphere(m_hm, [0.0, -0.156, 0.0], [0.015, 0.008, 0.015], uv_mal, n_lat=6, n_lon=12)
    for yr in (-0.132, 0.215):
        add_torus_ring(m_hm, [0.0, yr, 0.0], 0.0185, 0.0028, 0.0045, uv_copper, axis='y', n_seg=16, n_sides=6)

    # Classic double-ended silversmith/coppersmith raising & planishing hammer head at y = +0.246 (z = -0.080 .. +0.080 -> 0.16 m!)
    # Mirror-polished domed planishing face (+Z) & cross-peen raising stake face (-Z)
    add_lathe(m_hm, [0.0, 0.246, 0.0], 'z', [
        (-0.078, 0.008), (-0.068, 0.020), (-0.026, 0.022), (0.000, 0.025),
        (0.032, 0.022), (0.070, 0.026), (0.080, 0.012),
    ], uv_iron, n_sides=20, cap0=True, cap1=True)
    add_oriented_box(m_hm, [0.0, 0.246, 0.0], [0.036, 0.042, 0.044], uv_copper, subdiv=1)

    # Spring copper work-clip on side of haft at y = +0.105 holding detachable Slot_Plate_0 -> fg_hammered_copper_sheet!
    add_oriented_box(m_hm, [0.020, 0.105, 0.0], [0.016, 0.028, 0.024], uv_copper, subdiv=1)

    m_plt = SculptMesh()
    add_polar_disc(m_plt, [0.006, 0.0, 0.0], 'x', 0.068, PbrAtlas1024.UV_HERO_TOP, n_seg=26, n_rad=3, camber=0.016)
    add_polar_disc(m_plt, [0.003, 0.0, 0.0], 'x', 0.068, uv_copper, n_seg=26, n_rad=2, camber=0.014, flip_normal=True)
    add_torus_ring(m_plt, [0.005, 0.0, 0.0], 0.067, 0.0035, 0.0035, uv_mal, axis='x', n_seg=26, n_sides=6)

    scene = {
        'root_name': 'PlanishHammer',
        'root_mesh': m_hm.finalize(),
        'children': [{
            'name': 'Slot_Plate_0',
            'mesh': m_plt.finalize(),
            'translation': [0.024, 0.115, 0.012],
            'extras': {'slot': 'plate_0', 'prop_id': 'fg_hammered_copper_sheet'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'fg_malachite_cold_planish_hammer',
        'Copper-Glacier Cold-Work Planishing Hammer & Malachite-Rimmed Copper Dish',
        'R', 'fist', 'fellgangs', 'Fellgangs', 'Fellgang Mountain & Salvage Props',
        slots={'Slot_Plate_0': 'fg_hammered_copper_sheet'},
    )
    return scene, atlas.encode_blobs(), entry


def build_24_fg_traveller_tinsmith_wares():
    """#24 fg_traveller_tinsmith_wares (L, fist, hang:[0,0,1], Slot_Kettle_0 & Slot_Lamp_0):
       0.30x0.22x0.38 m harlequin vardo tinsmith yoke with mended copper kettle & blue lantern-lobelia lamp."""
    atlas = PbrAtlas1024()
    # Top Hero: Painted Winterings Traveller vardo harlequin diamond-check wood (crimson, marigold, cobalt, cream)!
    atlas.set_hero_base('dalab/checker-harlequin', tint=(1.08, 0.98, 0.90), contrast=1.24,
                        rough_bias=-0.22, repeat_y=1.5, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cols_hq = [(206, 44, 38, 240), (242, 192, 48, 240), (38, 92, 184, 240), (244, 236, 212, 240)]
    for ry in range(0, 512, 64):
        for rx in range(0, 512, 64):
            c_pick = cols_hq[((rx // 64) + (ry // 64)) % 4]
            d.polygon([(rx + 32, ry), (rx + 64, ry + 32), (rx + 32, ry + 64), (rx, ry + 32)],
                      fill=c_pick, outline=(28, 24, 20, 220), width=2)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.30, bump_strength=2.6, half='top')

    # Bottom Hero: Patchwork tin-soldered copper kettle wall w/ bright pewter solder seams & rivets!
    atlas.set_hero_base('metal.tin.patchwork', tint=(1.12, 0.74, 0.54), contrast=1.22, metallic=0.92,
                        rough_bias=-0.22, repeat_y=1.5, repeat_x=1.5, half='bot')
    kt_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    ktd = ImageDraw.Draw(kt_im)
    tin_s = (218, 224, 232, 240)
    ktd.rectangle([92, 132, 276, 312], fill=(196, 108, 62, 235), outline=tin_s, width=10)
    for rx_r in range(104, 272, 32):
        ktd.ellipse([rx_r - 5, 138, rx_r + 5, 148], fill=tin_s)
        ktd.ellipse([rx_r - 5, 296, rx_r + 5, 306], fill=tin_s)
    atlas.overlay_hero_art(kt_im, met_val=0.94, rough_val=0.26, bump_strength=3.4, half='bot')

    uv_tin = atlas.set_slot(0, 'metal.pewter', tint=(1.06, 1.08, 1.12), metallic=0.94, rough_bias=-0.30)
    uv_copper = atlas.set_slot(1, 'metal.copper.mantra', tint=(1.18, 0.66, 0.42), metallic=0.92, rough_bias=-0.26)
    uv_lobelia = atlas.set_slot(2, 'glass.moonglass', tint=(0.36, 0.68, 1.35), contrast=1.20, rough_bias=-0.42)
    uv_wood = atlas.set_slot(3, 'wood.painted', tint=(0.86, 0.24, 0.20), rough_bias=-0.18)

    # hang:[0, 0, 1] -> Turned vardo bail handle along Y at [0, 0, 0], harlequin spreader yoke & wares hang down along +Z!
    m_yk = SculptMesh()
    add_lathe(m_yk, [0.0, 0.0, 0.0], 'y', [
        (-0.052, 0.009), (-0.042, 0.0155), (0.0, 0.017), (0.042, 0.0155), (0.052, 0.009),
    ], uv_wood, n_sides=14, cap0=True, cap1=True)
    for sy in (-0.048, 0.048):
        sweep_curve(m_yk, [[0.0, sy, 0.0], [0.0, sy * 1.9, 0.055], [0.0, sy * 2.2, 0.115]], 0.0045, 0.0045, uv_tin, n_sides=8)
    # Harlequin-painted curved vardo tinsmith spreader bar at z = +0.120 (spanning Y in [-0.145..+0.145], 0.29 m!)
    sweep_curve(m_yk, [
        [0.0, -0.145, 0.132], [0.0, -0.075, 0.116], [0.0, 0.0, 0.112],
        [0.0,  0.075, 0.116], [0.0,  0.145, 0.132],
    ], 0.015, 0.018, PbrAtlas1024.UV_HERO_TOP, n_sides=10)
    # 3 small tin spoons/ladles jingling along center of yoke
    for ky, y_sp in enumerate((-0.026, 0.0, 0.026)):
        sweep_curve(m_yk, [[0.014, y_sp, 0.125], [0.018, y_sp, 0.205]], 0.0025, 0.004, uv_tin, n_sides=6)
        add_sphere(m_yk, [0.020, y_sp, 0.218], [0.006, 0.012, 0.016], uv_tin, n_lat=6, n_lon=8)

    # Detachable Slot_Kettle_0 -> fg_mended_copper_kettle hanging on -Y arm (z_rel = 0.0 .. +0.21)
    m_ktl = SculptMesh()
    sweep_curve(m_ktl, [[0.0, -0.036, 0.058], [0.0, 0.0, 0.005], [0.0, 0.036, 0.058]], 0.0038, 0.0038, uv_tin, n_sides=8)
    add_lathe(m_ktl, [0.0, 0.0, 0.0], 'z', [
        (0.195, 0.048), (0.175, 0.068), (0.125, 0.072), (0.078, 0.052), (0.064, 0.034), (0.056, 0.010),
    ], PbrAtlas1024.UV_HERO_BOT, n_sides=20, cap0=True, cap1=True)
    sweep_curve(m_ktl, [[0.0, -0.056, 0.148], [0.0, -0.092, 0.112], [0.0, -0.102, 0.082]],
                [0.016, 0.011, 0.008], [0.016, 0.011, 0.008], uv_copper, n_sides=10)

    # Detachable Slot_Lamp_0 -> fg_lobelia_tin_lamp (pierced-tin bell lantern w/ cobalt-blue lantern-lobelia glass dome!)
    m_lmp = SculptMesh()
    add_torus_ring(m_lmp, [0.0, 0.0, 0.012], 0.014, 0.0032, 0.0032, uv_tin, axis='x', n_seg=12, n_sides=6)
    add_lathe(m_lmp, [0.0, 0.0, 0.0], 'z', [
        (0.024, 0.010), (0.052, 0.046), (0.062, 0.038),
    ], uv_tin, n_sides=16, cap0=True)
    add_lathe(m_lmp, [0.0, 0.0, 0.0], 'z', [
        (0.062, 0.036, 1.0), (0.118, 0.042, 1.0), (0.162, 0.032, 1.0),
    ], uv_lobelia, n_sides=16, flute_amp=0.07, flute_freq=6)
    add_lathe(m_lmp, [0.0, 0.0, 0.0], 'z', [(0.160, 0.042), (0.184, 0.036)], uv_tin, n_sides=16, cap1=True)

    scene = {
        'root_name': 'TravellerTinsmithWares',
        'root_mesh': m_yk.finalize(),
        'children': [
            {
                'name': 'Slot_Kettle_0',
                'mesh': m_ktl.finalize(),
                'translation': [0.0, -0.092, 0.132],
                'extras': {'slot': 'kettle_0', 'prop_id': 'fg_mended_copper_kettle'},
                'children': [],
            },
            {
                'name': 'Slot_Lamp_0',
                'mesh': m_lmp.finalize(),
                'translation': [0.0, 0.096, 0.132],
                'extras': {'slot': 'lamp_0', 'prop_id': 'fg_lobelia_tin_lamp'},
                'children': [],
            },
        ],
    }
    entry = prop_entry(
        'fg_traveller_tinsmith_wares',
        'Winterings Traveller Harlequin Vardo Tinsmith Yoke, Mended Kettle & Lobelia Lamp',
        'L', 'fist', 'fellgangs', 'Fellgangs', 'Fellgang Mountain & Salvage Props',
        hang=[0, 0, 1],
        hang_clear=[0.14, 0.08, 0.38],
        slots={
            'Slot_Kettle_0': 'fg_mended_copper_kettle',
            'Slot_Lamp_0': 'fg_lobelia_tin_lamp',
        },
    )
    return scene, atlas.encode_blobs(), entry


def build_25_fg_kradz_fungus_lamp_and_map():
    """#25 fg_kradz_fungus_lamp_and_map (L, fist, hang:[0,0,1], Slot_Map_0 -> fg_scratched_enamel_waymap, lit:True):
       0.20x0.18x0.32 m bone & pierced-tin cybercyan glow-fungus cage-lantern + scratched enamel Kradz waymap."""
    atlas = PbrAtlas1024()
    # Top Hero: Scratched blue Ancient highway-enamel shard etched w/ white chalk/nail Kradz karst shaft depth map!
    atlas.set_hero_base('metal.enamel.scoured', tint=(0.34, 0.56, 0.94), contrast=1.22, metallic=0.25,
                        rough_bias=-0.20, repeat_y=1.0, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    chalk = (242, 246, 250, 242)
    rust_e = (118, 56, 34, 235)
    cyan_mk = (64, 244, 252, 240)
    d.rectangle([12, 12, 500, 500], outline=rust_e, width=20)
    # Scratched branching karst sinkhole & air-shaft network + 5-stroke turn tallies!
    d.line([(96, 56), (142, 178), (256, 242), (234, 386), (348, 452)], fill=chalk, width=7)
    d.line([(256, 242), (392, 188), (436, 98)], fill=chalk, width=6)
    d.line([(142, 178), (68, 296), (118, 424)], fill=chalk, width=5)
    for cx_m, cy_m in ((142, 178), (256, 242), (392, 188), (234, 386)):
        d.ellipse([cx_m - 16, cy_m - 16, cx_m + 16, cy_m + 16], fill=cyan_mk, outline=chalk, width=4)
    # Chalk 5-stroke turn tallies in upper corner
    for k in range(4):
        d.line([(280 + k * 14, 62), (280 + k * 14, 108)], fill=chalk, width=4)
    d.line([(272, 102), (332, 68)], fill=chalk, width=4)
    atlas.overlay_hero_art(im, met_val=0.15, rough_val=0.38, bump_strength=3.6, half='top')

    # Bottom Hero: Bioluminescent Kradz `cybercyan` glow-fungus gills & caps!
    atlas.set_hero_base('card.alienflora.glow', tint=(0.24, 1.32, 1.38), contrast=1.22,
                        rough_bias=-0.38, repeat_y=1.0, repeat_x=1.0, half='bot')
    fg_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    fgd = ImageDraw.Draw(fg_im)
    for rc, col in ((236, (18, 198, 224, 240)), (164, (78, 248, 255, 248)), (88, (206, 255, 255, 255))):
        fgd.ellipse([256 - rc, 256 - rc, 256 + rc, 256 + rc], fill=col)
    for k in range(16):
        a = 2.0 * math.pi * k / 16.0
        fgd.line([(256, 256), (256 + 228 * math.cos(a), 256 + 228 * math.sin(a))], fill=(14, 128, 156, 190), width=4)
    atlas.overlay_hero_art(fg_im, met_val=0.0, rough_val=0.22, bump_strength=2.4, half='bot')

    emissive = np.zeros((1024, 1024, 3), dtype=np.float32)
    emissive[512:1024, :512] = atlas.alb[512:1024, :512] * np.array([0.22, 1.06, 1.12], dtype=np.float32)

    uv_tin = atlas.set_slot(0, 'metal.rusty_metal_04', tint=(0.82, 0.78, 0.76), metallic=0.84, rough_bias=-0.08)
    uv_bone = atlas.set_slot(1, 'bone.ossuary', tint=(0.94, 0.90, 0.80), contrast=1.18)
    uv_mycel = atlas.set_slot(2, 'organic.fungus.stalk', tint=(0.72, 0.96, 0.98))

    # hang:[0, 0, 1] -> Bone & wire bail at [0, 0, 0], cage-lantern hangs along +Z (z = +0.05 .. +0.32 m)!
    m_lmp = SculptMesh()
    add_lathe(m_lmp, [0.0, 0.0, 0.0], 'y', [(-0.044, 0.012), (0.044, 0.012)], uv_bone, n_sides=12, cap0=True, cap1=True)
    for sy in (-0.042, 0.042):
        sweep_curve(m_lmp, [[0.0, sy, 0.0], [0.0, sy * 1.4, 0.045], [0.0, sy * 0.9, 0.088]], 0.004, 0.004, uv_tin, n_sides=6)

    # Pierced salvage-tin hood (z = 0.085..0.132) & bottom rot-log pan (z = 0.278..0.316) joined by 5 curved bone ribs!
    add_lathe(m_lmp, [0.0, 0.0, 0.0], 'z', [
        (0.082, 0.018), (0.104, 0.068), (0.132, 0.084), (0.136, 0.076),
    ], uv_tin, n_sides=18, cap0=True)
    add_lathe(m_lmp, [0.0, 0.0, 0.0], 'z', [
        (0.276, 0.074), (0.284, 0.082), (0.312, 0.066), (0.318, 0.048),
    ], uv_tin, n_sides=18, cap1=True)
    for k in range(5):
        a = 2.0 * math.pi * k / 5.0
        dx, dy = math.cos(a), math.sin(a)
        sweep_curve(m_lmp, [
            [0.076 * dx, 0.076 * dy, 0.130],
            [0.088 * dx, 0.088 * dy, 0.205],
            [0.076 * dx, 0.076 * dy, 0.282],
        ], 0.0065, 0.0055, uv_bone, n_sides=8)

    # Cluster of 3 glowing `cybercyan` Kradz cave-fungus caps sprouting inside the bone cage!
    for ox, oy, z_top, r_cap in ((0.0, 0.0, 0.168, 0.044), (-0.026, 0.022, 0.208, 0.030), (0.028, -0.018, 0.222, 0.026)):
        sweep_curve(m_lmp, [[ox * 0.5, oy * 0.5, 0.282], [ox, oy, z_top + 0.012]], 0.008, 0.008, uv_mycel, n_sides=8)
        add_lathe(m_lmp, [ox, oy, 0.0], 'z', [
            (z_top, 0.006), (z_top + 0.014, r_cap * 0.85), (z_top + 0.028, r_cap), (z_top + 0.032, r_cap * 0.35),
        ], PbrAtlas1024.UV_HERO_BOT, n_sides=16, cap0=True, cap1=True)

    # Detachable Slot_Map_0 -> fg_scratched_enamel_waymap clipped onto side of lantern (+Y side)!
    m_map = SculptMesh()
    add_oriented_box(m_map, [0.0, 0.0, 0.0], [0.108, 0.008, 0.136],
                     {'default': uv_tin, '+y': PbrAtlas1024.UV_HERO_TOP, '-y': PbrAtlas1024.UV_HERO_TOP},
                     R=rot_x(-8.0), subdiv=2)
    add_torus_ring(m_map, [0.0, 0.0, -0.068], 0.012, 0.0028, 0.0028, uv_tin, axis='x', n_seg=12, n_sides=6)

    scene = {
        'root_name': 'KradzFungusLamp',
        'root_mesh': m_lmp.finalize(),
        'children': [{
            'name': 'Slot_Map_0',
            'mesh': m_map.finalize(),
            'translation': [0.0, 0.088, 0.205],
            'extras': {'slot': 'map_0', 'prop_id': 'fg_scratched_enamel_waymap'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'fg_kradz_fungus_lamp_and_map',
        'Kradz Blind-Caver Bone & Cybercyan Glow-Fungus Cage-Lantern with Scratched Enamel Waymap',
        'L', 'fist', 'fellgangs', 'Fellgangs', 'Fellgang Mountain & Salvage Props',
        hang=[0, 0, 1],
        hang_clear=[0.10, 0.07, 0.32],
        slots={'Slot_Map_0': 'fg_scratched_enamel_waymap'},
        lit=True,
    )
    return scene, atlas.encode_blobs(emissive_arr=emissive), entry


def build_26_fg_wildcat_boast_aurochs_horn():
    """#26 fg_wildcat_boast_aurochs_horn (R, wide, upright:[0,1,0], Sip_0..2):
       0.14x0.28x0.24 m roadsign-banded Wildcat Aurochs horn (`NO SKABS`) of alecap boast-draught."""
    atlas = PbrAtlas1024()
    # Top Hero: Sheared yellow reflective Ancient highway hazard-sign rim collar stencilled `NO SKABS`!
    atlas.set_hero_base('fellgang/roadsign-plaid-salvage', tint=(1.18, 1.02, 0.34), contrast=1.24, metallic=0.45,
                        rough_bias=-0.18, repeat_y=1.0, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    im_m = Image.new('L', (512, 512), 95)
    d = ImageDraw.Draw(im)
    dm = ImageDraw.Draw(im_m)
    yel = (244, 194, 28, 248)
    blk = (24, 24, 26, 250)
    riv = (188, 194, 202, 245)
    d.rectangle([0, 36, 512, 476], fill=yel)
    d.rectangle([0, 52, 512, 76], fill=blk)
    d.rectangle([0, 436, 512, 460], fill=blk)
    try:
        f_hwy = ImageFont.truetype('arialbd.ttf', 84)
    except Exception:
        f_hwy = ImageFont.load_default()
    d.text((34, 205), "NO SKABS", fill=blk, font=f_hwy)
    for xr in range(28, 500, 64):
        d.ellipse([xr - 9, 98, xr + 9, 116], fill=riv, outline=blk, width=2)
        d.ellipse([xr - 9, 396, xr + 9, 414], fill=riv, outline=blk, width=2)
        dm.ellipse([xr - 9, 98, xr + 9, 116], fill=240)
        dm.ellipse([xr - 9, 396, xr + 9, 414], fill=240)
    atlas.overlay_hero_art(im, bump_strength=3.4, met_pil=im_m, rough_val=0.30, half='top')

    # Bottom Hero: Foaming amber-gold mushroom `alecap` boast-draught head!
    atlas.set_hero_base('wax.tallow', tint=(1.12, 0.92, 0.56), contrast=1.16,
                        rough_bias=-0.26, repeat_y=1.5, repeat_x=1.5, half='bot')
    fm_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    fmd = ImageDraw.Draw(fm_im)
    fmd.ellipse([54, 54, 458, 458], fill=(208, 126, 32, 225), outline=(252, 242, 208, 245), width=42)
    atlas.overlay_hero_art(fm_im, met_val=0.0, rough_val=0.18, bump_strength=1.8, half='bot')

    uv_horn = atlas.set_slot(0, 'bone.horn', tint=(0.68, 0.54, 0.38), contrast=1.28, rough_bias=-0.16)
    uv_tip = atlas.set_slot(1, 'wood.kundal.abysslac', tint=(0.26, 0.22, 0.20), rough_bias=-0.24)
    uv_copper = atlas.set_slot(2, 'metal.copper.mantra', tint=(1.18, 0.68, 0.44), metallic=0.92, rough_bias=-0.28)

    # Sweeping Wildcat Aurochs horn held around [0, 0, 0] (`R`, `wide`, `upright:[0,1,0]`); mouth at [0.028, +0.115, +0.036]
    # Envelope: 0.14 W x 0.28 D (z = -0.165 .. +0.110) x 0.24 H (y = -0.115 .. +0.125)
    m_hn = SculptMesh()
    horn_cl = [
        [0.020, -0.072, -0.165],
        [0.012, -0.112, -0.108],
        [0.004, -0.092, -0.036],
        [0.008, -0.032,  0.008],
        [0.018,  0.036,  0.028],
        [0.026,  0.088,  0.034],
    ]
    horn_r = [0.005, 0.016, 0.028, 0.038, 0.048, 0.054]
    sweep_curve(m_hn, horn_cl, horn_r, horn_r, uv_horn, n_sides=22, cap0=True, cap1=False)
    # Dark horn tip ferrule & copper sling-ring + sheared yellow `NO SKABS` roadsign rim band (+0.076 .. +0.122)!
    add_sphere(m_hn, [0.020, -0.072, -0.165], 0.009, uv_copper, n_lat=6, n_lon=10)
    add_torus_ring(m_hn, [0.006, -0.062, -0.014], 0.034, 0.0035, 0.0060, uv_copper, axis='y', n_seg=18, n_sides=6)
    add_lathe(m_hn, [0.026, 0.0, 0.034], 'y', [
        (0.074, 0.0545), (0.120, 0.0600), (0.122, 0.0565), (0.074, 0.0500),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=26, cap0=True, cap1=True)
    add_polar_disc(m_hn, [0.026, 0.032, 0.030], 'y', 0.044, uv_tip, n_seg=20, n_rad=2)

    children = build_sip_children(0.026, 0.034, [
        ('Sip_0', 0.110, 0.0555, 0),
        ('Sip_1', 0.082, 0.0510, 1),
        ('Sip_2', 0.052, 0.0455, 2),
    ], PbrAtlas1024.UV_HERO_BOT)

    scene = {'root_name': 'WildcatBoastHorn', 'root_mesh': m_hn.finalize(), 'children': children}
    entry = prop_entry(
        'fg_wildcat_boast_aurochs_horn',
        'Wildcat Roadsign-Banded (`NO SKABS`) Aurochs Horn of Alecap Boast-Draught',
        'R', 'wide', 'fellgangs', 'Fellgangs', 'Fellgang Mountain & Salvage Props',
        upright=[0, 1, 0],
        point=[0.073, 0.120, -0.003],
        point_l=[0.073, -0.120, -0.071],
        edible={'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
    )
    return scene, atlas.encode_blobs(), entry


def build_27_fg_bellseed_starberry_bannock():
    """#27 fg_bellseed_starberry_bannock (L, flat, Bite_0..2):
       0.15x0.13x0.06 m roasted bellfir seed & frostoat griddle-cake topped with violet-teal starberry compote."""
    atlas = PbrAtlas1024()
    # Top Hero: Griddle-blistered frostoat & bellfir-seed bannock crowned w/ glossy violet-teal starberry compote!
    atlas.set_hero_base('food.crust', tint=(1.04, 0.82, 0.54), contrast=1.24,
                        rough_bias=0.04, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Violet-indigo & teal iridescent Fellgang starberry compote pool + toasted piney bellfir seeds!
    d.ellipse([68, 68, 444, 444], fill=(82, 34, 128, 238), outline=(42, 162, 168, 225), width=18)
    rng = np.random.default_rng(2727)
    for _ in range(42):
        ang_s = float(rng.uniform(0.0, 2.0 * math.pi))
        rad_s = float(rng.uniform(20.0, 225.0))
        sx, sy = int(256 + rad_s * math.cos(ang_s)), int(256 + rad_s * math.sin(ang_s))
        col_s = (232, 198, 126, 235) if rad_s > 165 else (96, 218, 212, 225)
        d.ellipse([sx - 8, sy - 4, sx + 8, sy + 4], fill=col_s)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.26, bump_strength=3.2, half='top')

    uv_crust = atlas.set_slot(0, 'food.crust', tint=(0.88, 0.66, 0.42), contrast=1.22)
    uv_crumb = atlas.set_slot(1, 'food.crust', tint=(1.06, 0.92, 0.68), contrast=1.14, rough_bias=0.14)
    uv_berry = atlas.set_slot(2, 'ceramic.glaze', tint=(0.56, 0.28, 0.98), rough_bias=-0.34)

    # Rests on LeftHand `flat` open palm (+X up): 0.15 m along Z ([-0.065..+0.085]), 0.13 m along Y ([-0.065..+0.065]), 0.056 m thick (+X)
    def eval_bannock(u, s):
        zv = -0.065 + 0.150 * s
        zn = (zv - 0.010) / 0.075
        half_y = 0.065 * math.sqrt(max(0.06, 1.0 - 0.82 * zn * zn))
        yv = u * half_y
        r_norm = min(1.0, math.hypot(yv / 0.065, zn))
        dome = 0.018 * (1.0 - r_norm * r_norm)
        pt_top = np.array([0.036 + dome, yv, zv], dtype=float)
        pt_bot = np.array([0.005, yv * 0.95, zv], dtype=float)
        return pt_top, pt_bot, (0.5 * (u + 1.0), s)

    s_b0 = lambda u: 0.66 - 0.06 * (1.0 - u * u)
    s_b1 = lambda u: 0.34 - 0.06 * (1.0 - u * u)
    s_0 = lambda _u: 0.0
    s_1 = lambda _u: 1.0

    m0, m1, m2 = SculptMesh(), SculptMesh(), SculptMesh()
    add_bite_stage_patch(m0, eval_bannock, s_b0, s_1, PbrAtlas1024.UV_HERO_TOP, uv_crust, uv_crumb,
                         cap_s0_crumb=True, cap_s1_crumb=True, top_axis=0)
    add_bite_stage_patch(m1, eval_bannock, s_b1, s_b0, PbrAtlas1024.UV_HERO_TOP, uv_crust, uv_crumb,
                         cap_s0_crumb=True, cap_s1_crumb=True, top_axis=0)
    add_bite_stage_patch(m2, eval_bannock, s_0, s_b1, PbrAtlas1024.UV_HERO_TOP, uv_crust, uv_crumb,
                         cap_s0_crumb=True, cap_s1_crumb=True, top_axis=0)
    # Whole plump starberries atop Bite_0 & Bite_1!
    add_sphere(m0, [0.052, 0.008, 0.044], 0.0095, uv_berry, n_lat=6, n_lon=8)
    add_sphere(m1, [0.055, -0.012, 0.008], 0.0105, uv_berry, n_lat=6, n_lon=8)
    add_sphere(m1, [0.053, 0.016, -0.006], 0.0090, uv_berry, n_lat=6, n_lon=8)

    scene = {
        'root_name': 'StarberryBannock',
        'root_mesh': None,
        'children': [
            {'name': 'Bite_0', 'mesh': m0.finalize(), 'translation': [0.0, 0.0, 0.0],
             'extras': {'stage': 0, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_1', 'mesh': m1.finalize(), 'translation': [0.0, 0.0, 0.0],
             'extras': {'stage': 1, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_2', 'mesh': m2.finalize(), 'translation': [0.0, 0.0, 0.0],
             'extras': {'stage': 2, 'edible': 'food'}, 'children': []},
        ],
    }
    entry = prop_entry(
        'fg_bellseed_starberry_bannock',
        'Fellgang Griddle-Baked Bellfir-Seed & Frostoat Bannock with Violet-Teal Starberry Compote',
        'L', 'flat', 'fellgangs', 'Fellgangs', 'Fellgang Mountain & Salvage Props',
        point=[0.030, 0.0, 0.080],
        edible={'kind': 'food', 'mode': 'eat', 'stages': ['Bite_0', 'Bite_1', 'Bite_2']},
    )
    return scene, atlas.encode_blobs(), entry


# ==============================================================================
# GROUP 1D — Kimr (`kimr` — 11 Strict Zero-Metal Megafauna Bone/Ivory/Obsidian/Glyptodont Props)
# Canon Law (KIMR.md): ZERO metal (0.00 metalness!), ZERO coal, ZERO script, ZERO Celtic spirals!
# Sole exception: First-Keeper's 1 narrow white Ancient Hall-metal strip on #33 kimr_counter_turquoise_tally_staff.
# ==============================================================================
def build_28_kimr_mammoth_ivory_greatsword():
    """#28 kimr_mammoth_ivory_greatsword (R, fist, kind:sword, blade:[0.18, 1.38]):
       0.22x0.06x1.48 m canon `bleid`: split mammoth tusk edged with prismatic black obsidian shark-teeth
       & dire-wolf jaw pommel. STRICTLY 0.00 metalness on bone/ivory & glassy obsidian!"""
    atlas = PbrAtlas1024()
    # Top Hero: Split yellowed mammoth-tusk ivory core burnt w/ Awrog lyre-head sign & red-ochre blood grooves!
    atlas.set_hero_base('bone.ivory', tint=(0.98, 0.93, 0.78), contrast=1.18, metallic=0.0,
                        rough_bias=-0.12, repeat_y=2.5, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    char = (34, 28, 24, 245)
    ochre = (156, 59, 35, 235)
    # Twin red-ochre rubbed blood-grooves & pyro-burnt Awrog head + 5-stroke kill tallies near forte
    d.rectangle([196, 36, 214, 480], fill=ochre)
    d.rectangle([298, 36, 316, 480], fill=ochre)
    draw_kimr_aurochs_head(d, 256, 412, 56, horn_col=char, skull_col=(236, 226, 198, 245), ochre_col=ochre)
    for kt in range(4):
        d.line([(102 + kt * 14, 386), (102 + kt * 14, 434)], fill=char, width=5)
    d.line([(96, 428), (154, 392)], fill=char, width=5)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.34, bump_strength=3.2, half='top')

    # Bottom Hero: Glassy conchoidal-flaked black volcanic obsidian (`stone.obsidian`, 0.00 metalness, 0.07 roughness!)
    atlas.set_hero_base('stone.obsidian.pancake_flaked', tint=(0.42, 0.45, 0.52), contrast=1.35, metallic=0.0,
                        rough_bias=-0.58, rough_scale=0.22, repeat_y=2.0, repeat_x=2.0, half='bot')

    uv_horn = atlas.set_slot(0, 'bone.horn', tint=(0.56, 0.42, 0.28), contrast=1.24, metallic=0.0, rough_bias=-0.12)
    uv_hide = atlas.set_slot(1, 'leather.buckskin', tint=(0.68, 0.46, 0.30), contrast=1.20, metallic=0.0)
    uv_jaw = atlas.set_slot(2, 'bone.skull', tint=(0.94, 0.89, 0.78), contrast=1.20, metallic=0.0)
    uv_pitch = atlas.set_slot(3, 'wood.tarred', tint=(0.24, 0.20, 0.18), metallic=0.0, rough_bias=-0.10)

    # Total H = 1.48 m: y = -0.100 .. +1.380 m (blade: [0.18, 1.38], crossguard W = 0.22 m!)
    m = SculptMesh()
    # Two-handed rawhide-laced mammoth-bone grip (-0.065 .. +0.145)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.065, 0.017), (-0.015, 0.019), (0.065, 0.0195), (0.145, 0.022),
    ], uv_hide, n_sides=14, cap0=True, cap1=True)
    for yg in np.linspace(-0.050, 0.125, 7):
        add_torus_ring(m, [0.0, yg, 0.0], 0.0205, 0.0028, 0.0042, uv_pitch, axis='y', n_seg=14, n_sides=6)

    # Real Dire-Wolf (`Ddair`) Split Mandible Jawbone Pommel (-0.100 .. -0.055) bristling w/ canine fangs!
    for sgn_z in (-1.0, 1.0):
        jaw_cl = [[0.0, -0.055, sgn_z * 0.012], [0.0, -0.088, sgn_z * 0.042], [0.0, -0.098, sgn_z * 0.016]]
        sweep_curve(m, jaw_cl, [0.012, 0.014, 0.010], [0.010, 0.011, 0.008], uv_jaw, n_sides=8)
        # Dire-wolf carnassial & canine fang on pommel jaw
        sweep_curve(m, [[0.0, -0.086, sgn_z * 0.040], [0.0, -0.100, sgn_z * 0.052]], [0.005, 0.001], [0.005, 0.001], uv_jaw, n_sides=6)

    # Massive curved Aurochs-horn crossguard at y = +0.155 (spanning z = -0.110 .. +0.110 -> 0.22 m!) lashed w/ sinew
    guard_cl = [
        [0.0, 0.182, -0.110], [0.0, 0.158, -0.058], [0.0, 0.152, 0.000],
        [0.0, 0.158,  0.058], [0.0, 0.182,  0.110],
    ]
    sweep_curve(m, guard_cl, [0.007, 0.017, 0.023, 0.017, 0.007], [0.007, 0.016, 0.022, 0.016, 0.007], uv_horn, n_sides=12)
    add_oriented_box(m, [0.0, 0.158, 0.0], [0.046, 0.036, 0.056], uv_hide, subdiv=1)

    # Split Mammoth-Tusk Ivory Core Blade (+0.175 .. +1.380 m) w/ subtle natural tusk sweep!
    ys_b = np.linspace(0.175, 1.380, 26)
    sp_b, ed_b, th_b = [], [], []
    for yv in ys_b:
        u = (yv - 0.175) / 1.205
        curve_z = 0.014 * math.sin(math.pi * u)
        hw = 0.034 * (1.0 - 0.58 * (u ** 1.45)) + 0.002
        sp_b.append((curve_z - hw, yv))
        ed_b.append((curve_z + hw, yv))
        th_b.append(0.024 * (1.0 - 0.62 * u) + 0.004)
    add_blade_loft(m, sp_b, ed_b, th_b, PbrAtlas1024.UV_HERO_TOP, fuller=0.14, diamond_sharp=0.25)

    # 13 Prismatic Glassy Black Obsidian Shark-Teeth mortised in pine-pitch along BOTH edges (+0.23 .. +1.28 m)!
    for kt, yt in enumerate(np.linspace(0.245, 1.265, 13)):
        ut = (yt - 0.175) / 1.205
        cz_t = 0.014 * math.sin(math.pi * ut)
        hw_t = 0.034 * (1.0 - 0.58 * (ut ** 1.45))
        tooth_out = 0.022 * (1.0 - 0.32 * ut)
        for sgn_e in (-1.0, 1.0):
            # Pine-pitch mortise bead + triangular bevelled obsidian micro-blade shark tooth!
            zb = cz_t + sgn_e * (hw_t - 0.003)
            zt = cz_t + sgn_e * (hw_t + tooth_out)
            sp_t = [(zb, yt - 0.030), (zb, yt + 0.030)]
            ed_t = [(zt, yt - 0.012), (zt, yt + 0.008)]
            if sgn_e > 0:
                add_blade_loft(m, sp_t, ed_t, [0.009, 0.008], PbrAtlas1024.UV_HERO_BOT, fuller=0.05, diamond_sharp=0.45)
            else:
                add_blade_loft(m, ed_t, sp_t, [0.009, 0.008], PbrAtlas1024.UV_HERO_BOT, fuller=0.05, diamond_sharp=0.45)

    entry = prop_entry(
        'kimr_mammoth_ivory_greatsword',
        'Hawrog Canon Bleid Split Mammoth-Ivory & Obsidian-Toothed Greatsword',
        'R', 'fist', 'kimr', 'Kimr', 'Kimr Zero-Metal Megafauna Panoply',
        kind='sword',
        support=[0.0, -0.08, 0.0, 0.0, 0.12, 0.0],
        blade=[0.18, 1.38],
    )
    return single_node_scene('kimr_mammoth_ivory_greatsword', m), atlas.encode_blobs(zero_metal=True), entry


def build_29_kimr_ivory_crossbar_megafauna_spear():
    """#29 kimr_ivory_crossbar_megafauna_spear (R, fist, kind:spear, blade:[1.55, 2.35]):
       0.28x0.06x2.40 m peeled larch megafauna hunt spear with flaked obsidian/ivory head & Aurochs-horn crossbar."""
    atlas = PbrAtlas1024()
    # Top Hero: Pressure-flaked glassy black obsidian megafauna leaf-spearhead (0.00 metalness, ultra-sharp flake scars)!
    atlas.set_hero_base('stone.obsidian.pancake_flaked', tint=(0.44, 0.48, 0.54), contrast=1.35, metallic=0.0,
                        rough_bias=-0.56, rough_scale=0.24, repeat_y=2.0, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for yf in range(36, 480, 42):
        d.arc([80, yf - 18, 256, yf + 24], 20, 190, fill=(118, 126, 142, 165), width=4)
        d.arc([256, yf - 18, 432, yf + 24], -10, 160, fill=(118, 126, 142, 165), width=4)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.08, bump_strength=3.8, half='top')

    uv_larch = atlas.set_slot(0, 'bark.larch', tint=(0.94, 0.78, 0.56), contrast=1.20, metallic=0.0, repeat=2.0)
    uv_ivory = atlas.set_slot(1, 'bone.ivory', tint=(0.98, 0.93, 0.78), contrast=1.16, metallic=0.0)
    uv_horn = atlas.set_slot(2, 'bone.horn', tint=(0.54, 0.40, 0.26), contrast=1.24, metallic=0.0)
    uv_ochre = atlas.set_slot(3, 'leather.buckskin', tint=(0.88, 0.34, 0.22), contrast=1.20, metallic=0.0)

    # Total H = 2.40 m: y = -0.050 .. +2.350 m (blade: [1.55, 2.35], horn crossbar W = 0.28 m!)
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.050, 0.008), (-0.032, 0.019), (0.000, 0.0175), (0.850, 0.0185), (1.520, 0.0200),
    ], uv_larch, n_sides=16, cap0=True, cap1=True)
    # Mammoth-ivory socket foreshaft (1.52 .. 1.92) + red-ochre rawhide grip & crossbar lashings
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(1.515, 0.0215), (1.740, 0.0185), (1.930, 0.0160)], uv_ivory, n_sides=16)
    for yl in (0.0, 0.62, 1.52, 1.91):
        add_lathe(m, [0.0, yl, 0.0], 'y', [(-0.038, 0.0205), (0.038, 0.0205)], uv_ochre, n_sides=14)

    # Heavy curved Aurochs-horn megafauna boar-stopper crossbar at y = +1.535 (z = -0.140 .. +0.140 -> 0.28 m!)
    cbar_cl = [
        [0.0, 1.575, -0.140], [0.0, 1.540, -0.075], [0.0, 1.532, 0.000],
        [0.0, 1.540,  0.075], [0.0, 1.575,  0.140],
    ]
    sweep_curve(m, cbar_cl, [0.006, 0.016, 0.022, 0.016, 0.006], [0.006, 0.015, 0.020, 0.015, 0.006], uv_horn, n_sides=12)

    # 43 cm pressure-flaked obsidian leaf-blade (+1.915 .. +2.350 m) mortised into split ivory foreshaft!
    ys_sp = np.linspace(1.915, 2.350, 22)
    sp_s, ed_s, th_s = [], [], []
    for yv in ys_sp:
        u = (yv - 1.915) / 0.435
        hw = 0.042 * math.sin(math.pi * (u ** 0.72)) + 0.0015
        sp_s.append((-hw, yv))
        ed_s.append((hw, yv))
        th_s.append(0.018 * (1.0 - 0.72 * u) + 0.002)
    add_blade_loft(m, sp_s, ed_s, th_s, PbrAtlas1024.UV_HERO_TOP, fuller=0.08, diamond_sharp=0.48)

    entry = prop_entry(
        'kimr_ivory_crossbar_megafauna_spear',
        'Kimr Keeper Peeled-Larch, Aurochs-Horn Crossbar & Obsidian Megafauna Spear',
        'R', 'fist', 'kimr', 'Kimr', 'Kimr Zero-Metal Megafauna Panoply',
        kind='spear',
        support=[0.0, 0.28, 0.0, 0.0, 0.95, 0.0],
        blade=[1.55, 2.35],
    )
    return single_node_scene('kimr_ivory_crossbar_megafauna_spear', m), atlas.encode_blobs(zero_metal=True), entry


def build_30_kimr_doedicurus_tail_mace():
    """#30 kimr_doedicurus_tail_mace (R, fist, kind:mace, blade:[0.48, 0.92]):
       0.26x0.24x0.96 m spiked Doedicurus osteoderm tail-club hafted on buckskin-bound mammoth femur."""
    atlas = PbrAtlas1024()
    # Top Hero: Natural rosette-patterned Glib / Doedicurus osteoderm carapace club (`shell.glyptodont`) rubbed w/ red ochre!
    atlas.set_hero_base('shell.glyptodont', tint=(0.96, 0.86, 0.70), contrast=1.28, metallic=0.0,
                        rough_bias=-0.06, repeat_y=2.0, repeat_x=2.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    ochre = (156, 59, 35, 195)
    char = (34, 28, 24, 215)
    for ry in range(64, 480, 128):
        for rx in range(64, 480, 128):
            d.ellipse([rx - 44, ry - 44, rx + 44, ry + 44], outline=char, width=5)
            d.ellipse([rx - 20, ry - 20, rx + 20, ry + 20], outline=ochre, width=4)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.52, bump_strength=4.2, half='top')

    uv_femur = atlas.set_slot(0, 'bone.ossuary', tint=(0.98, 0.93, 0.80), contrast=1.20, metallic=0.0)
    uv_buck = atlas.set_slot(1, 'leather.buckskin', tint=(0.76, 0.48, 0.30), contrast=1.22, metallic=0.0)
    uv_horn = atlas.set_slot(2, 'bone.horn', tint=(0.82, 0.70, 0.50), contrast=1.24, metallic=0.0, rough_bias=-0.16)
    uv_ochre = atlas.set_slot(3, 'leather.buckskin', tint=(0.86, 0.30, 0.18), contrast=1.20, metallic=0.0)

    # Total H = 0.96 m: y = -0.040 .. +0.920 m (blade: [0.48, 0.92], spiked club envelope 0.26x0.24 m!)
    m = SculptMesh()
    # Heavy mammoth-femur bone shaft w/ natural condyle knuckle pommel at y = -0.040..0.0!
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.038, 0.028), (-0.015, 0.022), (0.050, 0.020), (0.280, 0.022), (0.500, 0.032),
    ], uv_femur, n_sides=16, cap0=True, cap1=True)
    for sc in (-0.024, 0.024):
        add_sphere(m, [0.0, -0.026, sc], [0.022, 0.018, 0.022], uv_femur, n_lat=6, n_lon=10)
    # Buckskin & red-ochre sinew criss-cross bindings
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(-0.005, 0.022), (0.165, 0.022)], uv_buck, n_sides=14)
    for yr in (0.175, 0.475, 0.515):
        add_torus_ring(m, [0.0, yr, 0.0], 0.033 if yr > 0.4 else 0.023, 0.0045, 0.0070, uv_ochre, axis='y', n_seg=16, n_sides=6)

    # Massive bulbous Doedicurus osteoderm tail-club head (+0.50 .. +0.91 m, flattened slightly in X: 0.24x0.26 m w/ spikes!)
    ys_c = np.linspace(0.500, 0.912, 13)
    rings_c = np.zeros((13, 20, 3), dtype=float)
    for i, yv in enumerate(ys_c):
        u = (yv - 0.500) / 0.412
        prof = math.sin(math.pi * (0.12 + 0.84 * u))
        rx = 0.032 + 0.054 * prof
        rz = 0.034 + 0.064 * prof
        for k, a in enumerate(np.linspace(0.0, 2.0 * math.pi, 20, endpoint=False)):
            bump = 1.0 + 0.04 * math.cos(6.0 * a + 3.0 * u)
            rings_c[i, k] = [rx * bump * math.cos(a), yv, rz * bump * math.sin(a)]
    add_loft(m, rings_c, PbrAtlas1024.UV_HERO_TOP, cap0=True, cap1=True)

    # 9 heavy conical keratin/bone Doedicurus tail-spikes projecting radially from club!
    spike_defs = [
        (0.63, 0.0, 0.062), (0.63, 180.0, 0.062),
        (0.73, 0.0, 0.072), (0.73, 90.0, 0.064), (0.73, 180.0, 0.072), (0.73, 270.0, 0.064),
        (0.83, 35.0, 0.058), (0.83, 145.0, 0.058), (0.905, 0.0, 0.022),
    ]
    for ys_p, ang_d, s_len in spike_defs:
        ar = math.radians(ang_d)
        dx, dz = math.sin(ar), math.cos(ar)
        dy = 0.25 if ys_p < 0.88 else 1.0
        base_pt = np.array([0.065 * dx, ys_p, 0.078 * dz]) if ys_p < 0.88 else np.array([0.0, 0.898, 0.0])
        dir_v = np.array([dx, dy, dz], dtype=float)
        dir_v /= np.linalg.norm(dir_v)
        sp_cl = [base_pt, base_pt + 0.55 * s_len * dir_v, base_pt + s_len * dir_v]
        sweep_curve(m, sp_cl, [0.022, 0.012, 0.002], [0.020, 0.011, 0.002], uv_horn, n_sides=10)

    entry = prop_entry(
        'kimr_doedicurus_tail_mace',
        'Bogi Mammoth-Femur & Spiked Doedicurus Osteoderm Tail-Club Mace',
        'R', 'fist', 'kimr', 'Kimr', 'Kimr Zero-Metal Megafauna Panoply',
        kind='mace',
        support=[0.0, -0.02, 0.0, 0.0, 0.34, 0.0],
        blade=[0.48, 0.92],
    )
    return single_node_scene('kimr_doedicurus_tail_mace', m), atlas.encode_blobs(zero_metal=True), entry


def build_31_kimr_sabretooth_canine_dagger():
    """#31 kimr_sabretooth_canine_dagger (R, fist, kind:dagger, blade:[0.07, 0.36]):
       0.09x0.05x0.40 m curved 28 cm Smilodon (`Semr`) canine berserk blade hilted in mammoth ivory."""
    atlas = PbrAtlas1024()
    # Top Hero: Ribbed cream-ivory Smilodon sabre-canine enamel w/ natural longitudinal dentine ridges & serrated back edge!
    atlas.set_hero_base('bone.ivory', tint=(1.02, 0.96, 0.82), contrast=1.18, metallic=0.0,
                        rough_bias=-0.22, repeat_y=2.0, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    ochre = (156, 59, 35, 225)
    # Fine natural enamel striae + red-ochre rubbed ritual root band
    d.rectangle([0, 412, 512, 512], fill=ochre)
    for xs in range(36, 480, 28):
        d.line([(xs, 12), (xs, 412)], fill=(214, 198, 162, 155), width=3)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.24, bump_strength=2.8, half='top')

    uv_ivory = atlas.set_slot(0, 'bone.ivory', tint=(0.95, 0.88, 0.72), contrast=1.18, metallic=0.0)
    uv_hide = atlas.set_slot(1, 'leather.buckskin', tint=(0.78, 0.36, 0.22), contrast=1.22, metallic=0.0)
    uv_horn = atlas.set_slot(2, 'bone.horn', tint=(0.48, 0.34, 0.22), contrast=1.24, metallic=0.0)

    # Total H = 0.40 m: y = -0.042 .. +0.358 m (blade: [0.07, 0.36])
    m = SculptMesh()
    # Mammoth-ivory hilt carved w/ red-ochre scar rings (-0.042 .. +0.068) + horn bolster guard (z = -0.044..+0.044)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.042, 0.008), (-0.032, 0.022), (-0.015, 0.015), (0.030, 0.016), (0.062, 0.021),
    ], uv_ivory, n_sides=16, cap0=True, cap1=True)
    for yr in (-0.012, 0.014, 0.040):
        add_torus_ring(m, [0.0, yr, 0.0], 0.0172, 0.0020, 0.0030, uv_hide, axis='y', n_seg=14, n_sides=6)
    sweep_curve(m, [[0.0, 0.068, -0.044], [0.0, 0.062, 0.0], [0.0, 0.068, 0.044]],
                [0.010, 0.018, 0.010], [0.009, 0.016, 0.009], uv_horn, n_sides=10)

    # Curved 29 cm Smilodon (`Semr`) upper sabre-canine fang (+0.066 .. +0.358 m) sweeping forward toward +Z!
    ys_f = np.linspace(0.066, 0.358, 24)
    sp_f, ed_f, th_f = [], [], []
    for yv in ys_f:
        u = (yv - 0.066) / 0.292
        bend_z = 0.028 * (u ** 1.85)
        chord = 0.038 * ((1.0 - u) ** 0.68) + 0.0012
        sp_f.append((bend_z - 0.42 * chord, yv))
        ed_f.append((bend_z + 0.58 * chord, yv))
        th_f.append(0.018 * ((1.0 - u) ** 0.72) + 0.0015)
    add_blade_loft(m, sp_f, ed_f, th_f, PbrAtlas1024.UV_HERO_TOP, fuller=0.06, diamond_sharp=0.32)

    entry = prop_entry(
        'kimr_sabretooth_canine_dagger',
        'Hemr Berserker Ivory-Hilted Smilodon (`Semr`) Sabre-Canine Dagger',
        'R', 'fist', 'kimr', 'Kimr', 'Kimr Zero-Metal Megafauna Panoply',
        kind='dagger',
        blade=[0.07, 0.36],
    )
    return single_node_scene('kimr_sabretooth_canine_dagger', m), atlas.encode_blobs(zero_metal=True), entry


def build_32_kimr_glyptodont_rosette_shield():
    """#32 kimr_glyptodont_rosette_shield (L, fist, kind:shield, low_turn:90):
       0.78x0.14x0.78 m curved Glib rosette-osteoderm dome shield painted with 7-ring tapu'at labyrinth
       & frontal lyre-horned Aurochs head emblem above it (world UP = -Y -> top of image!)."""
    atlas = PbrAtlas1024()
    # Top Hero: Glyptodont osteoderm shell ground washed in kaolin white w/ 7-ring tapu'at labyrinth & Awrog head!
    atlas.set_hero_base('shell.glyptodont', tint=(1.04, 0.98, 0.86), contrast=1.22, metallic=0.0,
                        rough_bias=0.02, repeat_y=2.5, repeat_x=2.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    kaolin = (236, 229, 211, 222)
    char = (34, 28, 24, 248)
    ochre_r = (156, 59, 35, 242)
    ochre_y = (208, 160, 60, 238)
    # Kaolin painted central field + stepped-terrace ochre rim ring!
    d.ellipse([20, 20, 492, 492], fill=kaolin, outline=ochre_r, width=24)
    d.ellipse([44, 44, 468, 468], outline=ochre_y, width=12)
    d.ellipse([58, 58, 454, 454], outline=char, width=6)
    # Note on add_polar_disc(axis='x', flip_normal=True): u_v=[0,1,0] (+Y), v_v=[0,0,1] (+Z),
    # UV = [uc + du*rf*cos(a), vc - dv*rf*sin(a)].
    # For -Y (world UP, ca=-1, sa=0), u = uc - du (LEFT of image x=0!).
    # Wait: let's build the shield dome with explicit UV mapping where z -> u (left-to-right) and y -> v (so -Y is TOP v=0!),
    # guaranteeing the Aurochs lyre head sits upright at -Y (world UP)!
    draw_kimr_aurochs_head(d, 256, 138, 52, horn_col=char, skull_col=kaolin, ochre_col=ochre_r)
    draw_kimr_tapuat_labyrinth(d, 256, 312, 126, line_col=char, accent_col=ochre_r)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.56, bump_strength=3.8, half='top')

    uv_rawhide = atlas.set_slot(0, 'hide.pachyderm', tint=(0.86, 0.68, 0.48), contrast=1.22, metallic=0.0)
    uv_bone = atlas.set_slot(1, 'bone.ossuary', tint=(0.96, 0.91, 0.78), contrast=1.18, metallic=0.0)
    uv_wool = atlas.set_slot(2, 'wool.fleece', tint=(0.56, 0.42, 0.30), contrast=1.20, metallic=0.0)
    uv_sinew = atlas.set_slot(3, 'leather.buckskin', tint=(0.82, 0.34, 0.22), metallic=0.0)

    # Shield envelope: Ø 0.78 m (r = 0.390 m in Y-Z), curved carapace camber = 0.11 m (-0.132 .. +0.008 in X)
    m = SculptMesh()
    r_out = 0.390
    n_seg, n_rad = 40, 5
    u0, v0, u1, v1 = PbrAtlas1024.UV_HERO_TOP
    uc, vc = 0.5 * (u0 + u1), 0.5 * (v0 + v1)
    du, dv = 0.47 * (u1 - u0), 0.47 * (v1 - v0)

    # Explicit front (-X) & back (+X) curved carapace dome with z -> u and y -> v (-Y at v0 top!)
    for is_back, x_base, uvr in ((False, -0.024, PbrAtlas1024.UV_HERO_TOP), (True, -0.014, uv_rawhide)):
        ru0, rv0, ru1, rv1 = uvr
        ruc, rvc = 0.5 * (ru0 + ru1), 0.5 * (rv0 + rv1)
        rdu, rdv = 0.47 * (ru1 - ru0), 0.47 * (rv1 - rv0)
        P_d = [[-0.132 if not is_back else -0.118, 0.0, 0.0]]
        UV_d = [[ruc, rvc]]
        angs = np.linspace(0.0, 2.0 * math.pi, n_seg, endpoint=False)
        for ri in range(1, n_rad + 1):
            rf = ri / float(n_rad)
            cam = (0.108 if not is_back else 0.104) * (1.0 - rf * rf)
            for a in angs:
                yv = r_out * rf * math.cos(a)
                zv = r_out * rf * math.sin(a)
                P_d.append([x_base - cam, yv, zv])
                UV_d.append([ruc + rdu * (zv / r_out), rvc + rdv * (yv / r_out)])
        P_d = np.array(P_d, dtype=float)
        UV_d = np.array(UV_d, dtype=np.float32)
        T_d = []
        for k in range(n_seg):
            kn = (k + 1) % n_seg
            T_d.append([0, 1 + k, 1 + kn])
        for ri in range(n_rad - 1):
            b0 = 1 + ri * n_seg
            b1 = 1 + (ri + 1) * n_seg
            for k in range(n_seg):
                kn = (k + 1) % n_seg
                T_d.append([b0 + k, b1 + k, b1 + kn])
                T_d.append([b0 + k, b1 + kn, b0 + kn])
        T_d = np.array(T_d, dtype=np.int64)
        fn0 = np.cross(P_d[T_d[0, 1]] - P_d[T_d[0, 0]], P_d[T_d[0, 2]] - P_d[T_d[0, 0]])
        want_x = 1.0 if is_back else -1.0
        if fn0[0] * want_x < 0:
            T_d = T_d[:, [0, 2, 1]]
        N_d = compute_smooth_normals(P_d, T_d)
        m.add_raw(P_d, N_d, UV_d, T_d)

    # Stitched rawhide & bent mammoth-rib hoop rim + 13 odd-count rawhide lacing thongs around edge
    add_torus_ring(m, [-0.020, 0.0, 0.0], 0.386, 0.012, 0.012, uv_bone, axis='x', n_seg=40, n_sides=8)
    for kl in range(13):
        al = 2.0 * math.pi * kl / 13.0
        add_sphere(m, [-0.020, 0.386 * math.cos(al), 0.386 * math.sin(al)], [0.015, 0.010, 0.010], uv_sinew, n_lat=5, n_lon=8)

    # Rear mammoth-wool arm cushion & carved bone fist-grip bar through [0, 0, 0]!
    add_polar_disc(m, [-0.088, 0.0, 0.0], 'x', 0.145, uv_wool, n_seg=20, n_rad=2, camber=0.016, flip_normal=False)
    sweep_curve(m, [
        [-0.068, -0.135, 0.0], [0.000, -0.072, 0.0], [0.004, 0.000, 0.0],
        [0.000,  0.072, 0.0], [-0.068,  0.135, 0.0],
    ], [0.015, 0.016, 0.017, 0.016, 0.015], 0.015, uv_bone, n_sides=12)

    entry = prop_entry(
        'kimr_glyptodont_rosette_shield',
        "Kimr Glib Glyptodont-Osteoderm Dome Shield with 7-Ring Tapu'at Labyrinth & Awrog Emblem",
        'L', 'fist', 'kimr', 'Kimr', 'Kimr Zero-Metal Megafauna Panoply',
        kind='shield',
        low_turn=90,
    )
    return single_node_scene('kimr_glyptodont_rosette_shield', m), atlas.encode_blobs(zero_metal=True), entry


def build_33_kimr_counter_turquoise_tally_staff():
    """#33 kimr_counter_turquoise_tally_staff (R, fist, kind:spear):
       0.14x0.08x1.68 m bleached poplar Counter's staff notched in strokes-of-five with Copper-Glacier turquoise
       & EXACTLY 1 sacred white Ancient Hall-metal strip (`first_keeper` `R` — KIMR.md §2 & §3!)."""
    atlas = PbrAtlas1024()
    # Top Hero: Kaolin-washed bleached gallery-poplar shaft incised w/ charcoal strokes-of-five (`||||/`) under beast signs!
    atlas.set_hero_base('bark.poplar.euphrates', tint=(1.08, 1.02, 0.90), contrast=1.16, metallic=0.0,
                        rough_bias=0.04, repeat_y=2.5, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    char = (34, 28, 24, 248)
    ochre = (156, 59, 35, 240)
    kaolin = (236, 229, 211, 225)
    d.rectangle([0, 24, 512, 488], fill=kaolin)
    draw_kimr_stepped_terrace_band(d, 0, 24, 512, 82)
    draw_kimr_stepped_terrace_band(d, 0, 430, 512, 488)
    # 5 registers of Kimr strokes-of-five (`||||` + diagonal 5th slash) herd counts!
    for ry in range(106, 412, 64):
        d.line([(0, ry - 8), (512, ry - 8)], fill=ochre, width=3)
        for x_grp in range(28, 484, 92):
            for k in range(4):
                d.line([(x_grp + k * 14, ry + 4), (x_grp + k * 14, ry + 42)], fill=char, width=5)
            d.line([(x_grp - 6, ry + 38), (x_grp + 48, ry + 8)], fill=ochre, width=5)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.62, bump_strength=3.6, half='top')

    # Slot 0..3: 0.00 metalness materials; Slot 4 ONLY: the 1 sacred white Ancient Hall-metal strip (`metal.ancient.white`)!
    uv_poplar = atlas.set_slot(0, 'wood.silver', tint=(1.04, 0.98, 0.88), contrast=1.18, metallic=0.0)
    uv_turq = atlas.set_slot(1, 'kimr/turquoise-spondylus-mosaic', tint=(0.52, 1.18, 1.12), contrast=1.20, metallic=0.0, rough_bias=-0.24)
    uv_horn = atlas.set_slot(2, 'bone.horn', tint=(0.52, 0.38, 0.26), contrast=1.22, metallic=0.0)
    uv_ivory = atlas.set_slot(3, 'bone.ivory', tint=(0.98, 0.93, 0.80), metallic=0.0)
    uv_hall_metal = atlas.set_slot(4, 'metal.ancient.white', tint=(1.08, 1.08, 1.10), metallic=0.88, rough_bias=-0.36)

    # Total H = 1.68 m: y = -0.360 .. +1.320 m
    m = SculptMesh()
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [
        (-0.360, 0.008), (-0.335, 0.019), (0.000, 0.0175), (0.450, 0.0185), (1.120, 0.0210),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=16, cap0=True, cap1=True)
    # Bone butt cap & mammoth-ivory First-Keeper finial block (1.12..1.23)
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(-0.360, 0.006), (-0.338, 0.020), (-0.315, 0.017)], uv_ivory, n_sides=14, cap0=True)
    add_oriented_box(m, [0.0, 1.175, 0.0], [0.044, 0.110, 0.056], uv_ivory, subdiv=2)

    # THE ONE SACRED WHITE ANCIENT HALL-METAL STRIP bound around the First-Keeper crown at y = +1.105!
    add_lathe(m, [0.0, 0.0, 0.0], 'y', [(1.092, 0.0235), (1.118, 0.0235)], uv_hall_metal, n_sides=18, cap0=True, cap1=True)

    # Copper-Glacier (`Komr Ais`) cabochon turquoise mosaic inlays on ±X and ±Z faces of finial (0.00 metalness!)
    for sx in (-0.023, 0.023):
        add_oriented_box(m, [sx, 1.175, 0.0], [0.006, 0.068, 0.034], uv_turq, subdiv=1)
    add_sphere(m, [0.0, 1.242, 0.0], [0.020, 0.022, 0.020], uv_turq, n_lat=7, n_lon=12)

    # Twin miniature lyre-curved Aurochs horn tips crowning the Counter's staff up to +1.320 m (z = -0.068..+0.068 -> 0.14 m!)
    for sgn_z in (-1.0, 1.0):
        horn_cl = [
            [0.0, 1.215, sgn_z * 0.020],
            [0.0, 1.255, sgn_z * 0.066],
            [0.0, 1.318, sgn_z * 0.046],
        ]
        sweep_curve(m, horn_cl, [0.014, 0.010, 0.002], [0.012, 0.009, 0.002], uv_horn, n_sides=10)

    entry = prop_entry(
        'kimr_counter_turquoise_tally_staff',
        'First-Keeper Kaolin Tally Staff with Copper-Glacier Turquoise & Sacred Hall-Metal Strip',
        'R', 'fist', 'kimr', 'Kimr', 'Kimr Zero-Metal Megafauna Panoply',
        kind='spear',
        support=[0.0, 0.24, 0.0, 0.0, 0.76, 0.0],
    )
    return single_node_scene('kimr_counter_turquoise_tally_staff', m), atlas.encode_blobs(zero_metal=False), entry


def build_34_kimr_teller_osteoderm_rattle_dol():
    """#34 kimr_teller_osteoderm_rattle_dol (R, fist, Slot_Charm_0 -> kimr_ivory_memory_sliver):
       0.16x0.12x0.36 m glyptodont-shell & elk-hoof dance rattle hung with dire-wolf teeth & memory-ivory sliver."""
    atlas = PbrAtlas1024()
    atlas.set_hero_base('shell.glyptodont', tint=(1.02, 0.92, 0.76), contrast=1.26, metallic=0.0,
                        rough_bias=-0.04, repeat_y=1.5, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    draw_kimr_stepped_terrace_band(d, 0, 186, 512, 326)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.48, bump_strength=3.8, half='top')

    # Bottom Hero: Yellowed mammoth-ivory genealogy memory-sliver notched w/ lineage strokes & red ochre!
    atlas.set_hero_base('bone.ivory', tint=(1.00, 0.94, 0.78), contrast=1.18, metallic=0.0,
                        rough_bias=-0.16, repeat_y=1.5, repeat_x=1.0, half='bot')
    iv_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    ivd = ImageDraw.Draw(iv_im)
    for yn in range(48, 464, 38):
        ivd.line([(64, yn), (230 if yn % 76 == 48 else 180, yn)], fill=(156, 59, 35, 235), width=7)
        ivd.line([(312, yn), (448, yn)], fill=(34, 28, 24, 235), width=6)
    atlas.overlay_hero_art(iv_im, met_val=0.0, rough_val=0.32, bump_strength=3.2, half='bot')

    uv_poplar = atlas.set_slot(0, 'wood.log.carved', tint=(0.82, 0.62, 0.42), contrast=1.20, metallic=0.0)
    uv_hoof = atlas.set_slot(1, 'bone.horn', tint=(0.46, 0.34, 0.24), contrast=1.24, metallic=0.0)
    uv_tooth = atlas.set_slot(2, 'bone.ivory', tint=(0.98, 0.94, 0.84), metallic=0.0)
    uv_wool = atlas.set_slot(3, 'wool.fleece', tint=(0.54, 0.38, 0.26), metallic=0.0)

    # Total H = 0.36 m: y = -0.110 .. +0.250 m
    m_rt = SculptMesh()
    add_lathe(m_rt, [0.0, 0.0, 0.0], 'y', [
        (-0.110, 0.008), (-0.092, 0.017), (0.000, 0.015), (0.072, 0.016), (0.248, 0.009),
    ], uv_poplar, n_sides=14, cap0=True, cap1=True)
    # Shaggy mammoth-wool collar at y = +0.075 & hollow Glib glyptodont-rosette rattle gourd (+0.085 .. +0.225, 0.14x0.11 m)
    add_sphere(m_rt, [0.0, 0.078, 0.0], [0.028, 0.016, 0.028], uv_wool, n_lat=6, n_lon=12)
    add_sphere(m_rt, [0.0, 0.155, 0.0], [0.052, 0.070, 0.064], PbrAtlas1024.UV_HERO_TOP, n_lat=11, n_lon=18)
    # Crown tuft of 2 short elk-antler / horn tines at +0.225..+0.250
    for sgn_z in (-1.0, 1.0):
        sweep_curve(m_rt, [[0.0, 0.220, sgn_z * 0.010], [0.0, 0.250, sgn_z * 0.028]], [0.008, 0.002], [0.008, 0.002], uv_hoof, n_sides=8)

    # Fringe of 7 clacking elk-hoof dewclaws & dire-wolf fangs strung around rattle equator!
    for kf in range(7):
        af = 2.0 * math.pi * kf / 7.0
        fx, fz = 0.052 * math.cos(af), 0.064 * math.sin(af)
        uv_f = uv_tooth if kf % 2 == 0 else uv_hoof
        sweep_curve(m_rt, [[fx, 0.132, fz], [fx * 1.22, 0.102, fz * 1.22]], [0.007, 0.002], [0.006, 0.002], uv_f, n_sides=6)

    # Detachable Slot_Charm_0 -> kimr_ivory_memory_sliver suspended on sinew from side of rattle!
    m_slv = SculptMesh()
    sweep_curve(m_slv, [[0.0, 0.0, 0.0], [0.0, -0.022, 0.008]], 0.0025, 0.0025, uv_hoof, n_sides=6)
    add_oriented_box(m_slv, [0.0, -0.068, 0.010], [0.008, 0.092, 0.024], PbrAtlas1024.UV_HERO_BOT, R=rot_z(8.0), subdiv=2)

    scene = {
        'root_name': 'TellerOsteodermRattle',
        'root_mesh': m_rt.finalize(),
        'children': [{
            'name': 'Slot_Charm_0',
            'mesh': m_slv.finalize(),
            'translation': [0.0, 0.082, 0.032],
            'extras': {'slot': 'charm_0', 'prop_id': 'kimr_ivory_memory_sliver'},
            'children': [],
        }],
    }
    entry = prop_entry(
        'kimr_teller_osteoderm_rattle_dol',
        'Telyn Bard Glyptodont-Osteoderm & Elk-Hoof Rattle with Mammoth-Ivory Memory Sliver',
        'R', 'fist', 'kimr', 'Kimr', 'Kimr Zero-Metal Megafauna Panoply',
        slots={'Slot_Charm_0': 'kimr_ivory_memory_sliver'},
    )
    return scene, atlas.encode_blobs(zero_metal=True), entry


def build_35_kimr_hirw_ancestor_doll():
    """#35 kimr_hirw_ancestor_doll (L, wide, upright:[0,1,0]):
       0.15x0.10x0.32 m carved poplar-root kaolin/ochre `dol Hirw` ancestor doll with miniature Aurochs horns (KIMR.md §3)."""
    atlas = PbrAtlas1024()
    # Top Hero: Cylindrical Hopi-style kaolin-white case-mask face w/ black rectangular eye-bars & red-ochre brow sign!
    atlas.set_hero_base('wood.log.carved', tint=(1.08, 1.04, 0.94), contrast=1.12, metallic=0.0,
                        rough_bias=0.05, repeat_y=1.0, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    kaolin = (236, 229, 211, 245)
    char = (34, 28, 24, 248)
    ochre_r = (156, 59, 35, 242)
    ochre_y = (208, 160, 60, 238)
    d.rectangle([0, 0, 512, 512], fill=kaolin)
    # Stepped red/yellow ochre brow sign + bold charcoal rectangular slot eye-bars!
    d.polygon([(206, 136), (256, 78), (306, 136)], fill=ochre_r, outline=char, width=4)
    d.rectangle([108, 186, 214, 234], fill=char)
    d.rectangle([298, 186, 404, 234], fill=char)
    d.line([(86, 366), (426, 366)], fill=ochre_y, width=16)
    d.line([(86, 396), (426, 396)], fill=ochre_r, width=12)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.58, bump_strength=3.0, half='top')

    # Bottom Hero: Carved torso & mammoth-wool kilt painted w/ red-ochre scar stripes & stepped-terrace border!
    atlas.set_hero_base('wood.log.carved', tint=(0.94, 0.72, 0.52), contrast=1.18, metallic=0.0,
                        rough_bias=0.06, repeat_y=1.5, repeat_x=1.5, half='bot')
    bd_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    bdd = ImageDraw.Draw(bd_im)
    for ys in (72, 132, 192):
        bdd.line([(64, ys), (448, ys)], fill=ochre_r, width=18)
    draw_kimr_stepped_terrace_band(bdd, 0, 268, 512, 488)
    atlas.overlay_hero_art(bd_im, met_val=0.0, rough_val=0.62, bump_strength=3.4, half='bot')

    uv_wool = atlas.set_slot(0, 'wool.fleece', tint=(0.52, 0.38, 0.26), contrast=1.22, metallic=0.0)
    uv_horn = atlas.set_slot(1, 'bone.horn', tint=(0.48, 0.35, 0.24), contrast=1.24, metallic=0.0)
    uv_root = atlas.set_slot(2, 'wood.log.carved', tint=(0.76, 0.58, 0.40), contrast=1.20, metallic=0.0)

    # Held upright in LeftHand `wide` grip (`cx = +0.036 m`, H = 0.32 m: y = -0.120 .. +0.200 m, horn spread = 0.15 m!)
    cx = 0.036
    m = SculptMesh()
    # Blocky carved poplar-root feet & legs (-0.120 .. -0.055)
    for sz in (-0.020, 0.020):
        add_oriented_box(m, [cx, -0.088, sz], [0.034, 0.064, 0.026], uv_root, subdiv=2)
    # Blocky frontal torso + stepped-terrace kilt (-0.058 .. +0.052) with arms carved flat against sides (KIMR.md §3!)
    add_oriented_box(m, [cx, -0.004, 0.0], [0.052, 0.110, 0.072], PbrAtlas1024.UV_HERO_BOT, subdiv=3)
    for sz in (-0.042, 0.042):
        add_oriented_box(m, [cx + 0.006, 0.008, sz], [0.026, 0.074, 0.016], uv_root, subdiv=2)

    # Shaggy brown mammoth-wool neck ruff (+0.048 .. +0.072)
    add_torus_ring(m, [cx, 0.058, 0.0], 0.038, 0.016, 0.014, uv_wool, axis='y', n_seg=18, n_sides=8, tooth_amp=0.08, tooth_freq=9)

    # Cylindrical Hopi-style kaolin case-mask head (+0.066 .. +0.154, facing +X/+Z outward) + tubular horn mouth!
    add_lathe(m, [cx, 0.0, 0.0], 'y', [
        (0.066, 0.036), (0.152, 0.037), (0.155, 0.034),
    ], PbrAtlas1024.UV_HERO_TOP, n_sides=22, cap0=True, cap1=True, phase=0.0)
    # Short tubular mouth of horn projecting on +X face at y = +0.090!
    add_lathe(m, [cx + 0.034, 0.090, 0.0], 'x', [(0.0, 0.010), (0.018, 0.009), (0.019, 0.006)], uv_horn, n_sides=12, cap1=True)

    # Miniature curved lyre Aurochs horns crowning the mask (+0.148 .. +0.200 m, Z in [-0.074..+0.074] -> 0.15 m W!)
    for sgn_z in (-1.0, 1.0):
        h_pts = [
            [cx, 0.148, sgn_z * 0.024],
            [cx + 0.008, 0.168, sgn_z * 0.072],
            [cx + 0.016, 0.198, sgn_z * 0.054],
        ]
        sweep_curve(m, h_pts, [0.011, 0.008, 0.002], [0.010, 0.007, 0.002], uv_horn, n_sides=10)

    entry = prop_entry(
        'kimr_hirw_ancestor_doll',
        'Carved Poplar-Root Kaolin & Ochre `Dol Hirw` Ancestor Doll with Miniature Aurochs Horns',
        'L', 'wide', 'kimr', 'Kimr', 'Kimr Zero-Metal Megafauna Panoply',
        upright=[0, 1, 0],
    )
    return single_node_scene('kimr_hirw_ancestor_doll', m), atlas.encode_blobs(zero_metal=True), entry


def build_36_kimr_mimbres_killhole_offering_bowl():
    """#36 kimr_mimbres_killhole_offering_bowl (L, flat, upright:[1,0,0], Slot_Cup_0 & Slot_Melon_0):
       0.32x0.32x0.13 m Mimbres black-on-kaolin stepped-terrace funeral bowl with true 3D centre ceremonial kill-hole."""
    atlas = PbrAtlas1024()
    # Top Hero: Mimbres kaolin-white slip interior painted in fine charcoal-black stepped-terrace bands & Awrog figure!
    atlas.set_hero_base('ceramic.terracotta', tint=(1.18, 1.14, 1.04), contrast=0.85, metallic=0.0,
                        rough_bias=-0.06, repeat_y=1.0, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    kaolin = (238, 232, 216, 245)
    char = (32, 26, 22, 248)
    ochre_r = (156, 59, 35, 240)
    d.ellipse([8, 8, 504, 504], fill=kaolin, outline=char, width=12)
    for r_b, w_b in ((232, 5), (218, 3), (178, 5), (166, 3)):
        d.ellipse([256 - r_b, 256 - r_b, 256 + r_b, 256 + r_b], outline=char, width=w_b)
    # 12 radial Mimbres stepped-terrace & zigzag rim triangles around bowl wall!
    for k in range(12):
        a0 = 2.0 * math.pi * k / 12.0
        a1 = 2.0 * math.pi * (k + 0.5) / 12.0
        a2 = 2.0 * math.pi * (k + 1.0) / 12.0
        pts_z = [
            (256 + 216 * math.cos(a0), 256 + 216 * math.sin(a0)),
            (256 + 178 * math.cos(a1), 256 + 178 * math.sin(a1)),
            (256 + 216 * math.cos(a2), 256 + 216 * math.sin(a2)),
        ]
        d.polygon(pts_z, fill=(char if k % 2 == 0 else ochre_r))
    # Central Mimbres stylized Aurochs figure + ragged chipped ceremonial kill-hole collar at center!
    draw_kimr_aurochs_head(d, 256, 236, 68, horn_col=char, skull_col=kaolin, ochre_col=ochre_r)
    d.polygon([(224, 248), (242, 224), (274, 228), (288, 256), (270, 286), (236, 282)],
              fill=(24, 18, 16, 255), outline=(182, 138, 98, 245), width=7)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.44, bump_strength=2.8, half='top')

    uv_terra = atlas.set_slot(0, 'ceramic.terracotta.sooty', tint=(1.08, 0.78, 0.58), contrast=1.18, metallic=0.0)
    uv_horn = atlas.set_slot(1, 'bone.horn', tint=(0.58, 0.44, 0.30), contrast=1.24, metallic=0.0)
    uv_rind = atlas.set_slot(2, 'surface.melon.rind', tint=(0.44, 0.78, 0.42), contrast=1.22, metallic=0.0)
    uv_melon = atlas.set_slot(3, 'card.crop.saffron', tint=(1.22, 0.72, 0.28), contrast=1.18, metallic=0.0, rough_bias=-0.18)

    # Rests on LeftHand `flat` open palm (+X up): Ø 0.32 m (r = 0.160 m in Y-Z), x = +0.004..+0.118 m,
    # sculpted as an annular lathe starting at r = 0.018 m so the centre has a TRUE 3D CEREMONIAL KILL-HOLE!
    m_bwl = SculptMesh()
    # Outer terracotta wall + rim + inner Mimbres kaolin wall down to ragged kill-hole throat (r = 0.018 m)!
    add_lathe(m_bwl, [0.0, 0.0, 0.0], 'x', [
        (0.005, 0.018), (0.005, 0.068), (0.022, 0.118), (0.056, 0.148),
        (0.094, 0.160), (0.096, 0.153),
    ], uv_terra, n_sides=32, cap0=False, cap1=False)
    # Inner painted Mimbres concave wall mapped cleanly from rim (r=0.153) down to kill-hole edge (r=0.018)!
    n_seg = 32
    angs = np.linspace(0.0, 2.0 * math.pi, n_seg, endpoint=False)
    r_stops = [(0.096, 0.153), (0.062, 0.136), (0.032, 0.098), (0.013, 0.054), (0.011, 0.018), (0.005, 0.018)]
    u0, v0, u1, v1 = PbrAtlas1024.UV_HERO_TOP
    uc, vc = 0.5 * (u0 + u1), 0.5 * (v0 + v1)
    du, dv = 0.48 * (u1 - u0), 0.48 * (v1 - v0)
    P_in, UV_in, T_in = [], [], []
    for xv, rr in r_stops:
        for k, a in enumerate(angs):
            # Slight ragged 7-point chip on the inner kill-hole aperture!
            chip = 1.0 + (0.16 * math.cos(7.0 * a) if rr < 0.025 else 0.0)
            yv, zv = rr * chip * math.cos(a), rr * chip * math.sin(a)
            P_in.append([xv, yv, zv])
            UV_in.append([uc + du * (zv / 0.155), vc + dv * (yv / 0.155)])
    P_in = np.array(P_in, dtype=float)
    UV_in = np.array(UV_in, dtype=np.float32)
    for i in range(len(r_stops) - 1):
        b0, b1 = i * n_seg, (i + 1) * n_seg
        for k in range(n_seg):
            kn = (k + 1) % n_seg
            T_in.append([b0 + k, b0 + kn, b1 + kn])
            T_in.append([b0 + k, b1 + kn, b1 + k])
    T_in = np.array(T_in, dtype=np.int64)
    fn_t = np.cross(P_in[T_in[0, 1]] - P_in[T_in[0, 0]], P_in[T_in[0, 2]] - P_in[T_in[0, 0]])
    if fn_t[0] < 0:
        T_in = T_in[:, [0, 2, 1]]
    m_bwl.add_raw(P_in, compute_smooth_normals(P_in, T_in), UV_in, T_in)

    # Detachable Slot_Cup_0 -> kimr_mini_horn_libation_cup resting inside bowl (-Y/+Z quadrant, off the centre kill-hole!)
    m_cup = SculptMesh()
    add_lathe(m_cup, [0.0, 0.0, 0.0], 'x', [
        (0.000, 0.018), (0.028, 0.025), (0.062, 0.032), (0.064, 0.028), (0.048, 0.026),
    ], uv_horn, n_sides=16, cap0=True, cap1=True)
    add_polar_disc(m_cup, [0.054, 0.0, 0.0], 'x', 0.027, uv_melon, n_seg=14, n_rad=2)

    # Detachable Slot_Melon_0 -> kimr_saffron_melyn_slice resting in +Y/-Z quadrant (leaving centre kill-hole clearly visible!)
    m_mel = SculptMesh()
    mel_cl = [[0.016, -0.048, -0.012], [0.004, 0.0, 0.0], [0.018, 0.048, 0.012]]
    sweep_curve(m_mel, mel_cl, [0.010, 0.024, 0.010], [0.008, 0.018, 0.008], uv_melon, n_sides=10)
    sweep_curve(m_mel, [[0.012, -0.050, -0.013], [0.000, 0.0, 0.0], [0.014, 0.050, 0.013]],
                [0.005, 0.008, 0.005], [0.009, 0.019, 0.009], uv_rind, n_sides=8)

    scene = {
        'root_name': 'MimbresKillholeBowl',
        'root_mesh': m_bwl.finalize(),
        'children': [
            {
                'name': 'Slot_Cup_0',
                'mesh': m_cup.finalize(),
                'translation': [0.028, -0.062, 0.036],
                'extras': {'slot': 'cup_0', 'prop_id': 'kimr_mini_horn_libation_cup'},
                'children': [],
            },
            {
                'name': 'Slot_Melon_0',
                'mesh': m_mel.finalize(),
                'translation': [0.030, 0.058, -0.038],
                'extras': {'slot': 'melon_0', 'prop_id': 'kimr_saffron_melyn_slice'},
                'children': [],
            },
        ],
    }
    entry = prop_entry(
        'kimr_mimbres_killhole_offering_bowl',
        'Kimr Mimbres Black-on-Kaolin Ceremonial Kill-Hole Bowl with Horn Cup & Saffron Melyn',
        'L', 'flat', 'kimr', 'Kimr', 'Kimr Zero-Metal Megafauna Panoply',
        upright=[1, 0, 0],
        slots={
            'Slot_Cup_0': 'kimr_mini_horn_libation_cup',
            'Slot_Melon_0': 'kimr_saffron_melyn_slice',
        },
    )
    return scene, atlas.encode_blobs(zero_metal=True), entry


def build_37_kimr_melyn_horn_cup():
    """#37 kimr_melyn_horn_cup (R, wide, upright:[0,1,0], Sip_0..2):
       0.11x0.15x0.19 m etched Aurochs horn cup foaming with saffron-amber fermented `Melyn brw` melon beer."""
    atlas = PbrAtlas1024()
    # Top Hero: Dark-root-to-pale-tip Aurochs horn incised w/ stepped-terrace & herd-row bands rubbed in red ochre!
    atlas.set_hero_base('bone.horn', tint=(0.76, 0.60, 0.42), contrast=1.26, metallic=0.0,
                        rough_bias=-0.16, repeat_y=1.2, repeat_x=1.5, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    draw_kimr_stepped_terrace_band(d, 0, 36, 512, 128)
    # Herd-row band of small walking Aurochs silhouettes in red ochre & charcoal (KIMR.md §5!)
    ochre_r = (156, 59, 35, 240)
    char = (34, 28, 24, 245)
    d.line([(0, 212), (512, 212)], fill=ochre_r, width=5)
    for xh in range(42, 480, 96):
        d.rectangle([xh - 22, 176, xh + 18, 198], fill=char)
        d.line([(xh - 18, 198), (xh - 20, 212)], fill=char, width=4)
        d.line([(xh + 14, 198), (xh + 16, 212)], fill=char, width=4)
        d.arc([xh + 10, 154, xh + 36, 182], 180, 360, fill=ochre_r, width=4)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.34, bump_strength=3.2, half='top')

    # Bottom Hero: Foaming saffron-amber fermented `Melyn brw` melon beer (`#e0893a`)!
    atlas.set_hero_base('card.crop.saffron', tint=(1.24, 0.78, 0.32), contrast=1.18, metallic=0.0,
                        rough_bias=-0.38, repeat_y=1.0, repeat_x=1.0, half='bot')
    br_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    brd = ImageDraw.Draw(br_im)
    brd.ellipse([36, 36, 476, 476], fill=(224, 137, 58, 235), outline=(252, 236, 192, 248), width=44)
    atlas.overlay_hero_art(br_im, met_val=0.0, rough_val=0.16, bump_strength=1.6, half='bot')

    uv_dark = atlas.set_slot(0, 'wood.kundal.abysslac', tint=(0.24, 0.18, 0.14), metallic=0.0)
    uv_sinew = atlas.set_slot(1, 'leather.buckskin', tint=(0.82, 0.34, 0.22), metallic=0.0)

    # Curved Aurochs horn beaker (0.11 W x 0.15 D x 0.19 H: y = -0.092 .. +0.098 m, rim centered at [0.026, +0.096, +0.018])
    m_hc = SculptMesh()
    hcl = [
        [0.020, -0.088, -0.068],
        [0.012, -0.062, -0.028],
        [0.014, -0.010,  0.002],
        [0.022,  0.048,  0.014],
        [0.026,  0.096,  0.018],
    ]
    hr = [0.008, 0.024, 0.036, 0.044, 0.050]
    sweep_curve(m_hc, hcl, hr, hr, PbrAtlas1024.UV_HERO_TOP, n_sides=22, cap0=True, cap1=False)
    add_torus_ring(m_hc, [0.015, -0.008, 0.002], 0.037, 0.0030, 0.0055, uv_sinew, axis='y', n_seg=18, n_sides=6)
    add_polar_disc(m_hc, [0.024, 0.024, 0.012], 'y', 0.038, uv_dark, n_seg=20, n_rad=2)

    children = build_sip_children(0.026, 0.018, [
        ('Sip_0', 0.088, 0.0475, 0),
        ('Sip_1', 0.060, 0.0435, 1),
        ('Sip_2', 0.034, 0.0390, 2),
    ], PbrAtlas1024.UV_HERO_BOT)

    scene = {'root_name': 'MelynHornCup', 'root_mesh': m_hc.finalize(), 'children': children}
    entry = prop_entry(
        'kimr_melyn_horn_cup',
        'Kimr Etched Aurochs Horn Cup Foaming with Saffron Fermented `Melyn Brw` Melon Beer',
        'R', 'wide', 'kimr', 'Kimr', 'Kimr Zero-Metal Megafauna Panoply',
        upright=[0, 1, 0],
        point=[0.065, 0.095, -0.013],
        point_l=[0.065, -0.090, -0.049],
        edible={'kind': 'drink', 'mode': 'drink', 'stages': ['Sip_0', 'Sip_1', 'Sip_2']},
    )
    return scene, atlas.encode_blobs(zero_metal=True), entry


def build_38_kimr_wild_melyn_wedge():
    """#38 kimr_wild_melyn_wedge (L, wide, Bite_0..2):
       0.22x0.10x0.12 m ribbed dark-green rind crescent of giant Labyrinth `Melyn` melon with saffron flesh."""
    atlas = PbrAtlas1024()
    # Top Hero: Juicy luminous saffron-orange `Melyn` melon flesh (`#e0893a`) studded w/ glossy charcoal-black seeds!
    atlas.set_hero_base('card.crop.saffron', tint=(1.22, 0.72, 0.28), contrast=1.18, metallic=0.0,
                        rough_bias=-0.28, repeat_y=1.0, repeat_x=1.0, half='top')
    im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Pale cream-green inner rind band at bottom (v=1 -> outer rind arc) + rows of dark teardrop melon seeds!
    d.rectangle([0, 444, 512, 512], fill=(186, 214, 132, 240))
    d.rectangle([0, 482, 512, 512], fill=(42, 86, 38, 248))
    for xs in range(56, 464, 52):
        for ys in (168, 248):
            d.ellipse([xs - 9, ys - 16, xs + 9, ys + 16], fill=(28, 22, 18, 245), outline=(248, 188, 96, 200), width=2)
    atlas.overlay_hero_art(im, met_val=0.0, rough_val=0.22, bump_strength=2.6, half='top')

    # Bottom Hero: Deeply ribbed dark-emerald & buff striped desert wild `Melyn` melon rind!
    atlas.set_hero_base('surface.melon.rind', tint=(0.48, 0.86, 0.44), contrast=1.28, metallic=0.0,
                        rough_bias=-0.08, repeat_y=2.0, repeat_x=2.0, half='bot')
    rn_im = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    rnd = ImageDraw.Draw(rn_im)
    for xr in range(24, 512, 64):
        rnd.line([(xr, 0), (xr, 512)], fill=(168, 194, 112, 185), width=14)
    atlas.overlay_hero_art(rn_im, met_val=0.0, rough_val=0.42, bump_strength=3.4, half='bot')

    uv_flesh = atlas.set_slot(0, 'card.crop.saffron', tint=(1.22, 0.72, 0.28), metallic=0.0, rough_bias=-0.24)

    # Crescent melon wedge in LeftHand `wide` grip:
    # Span: 0.22 m along Y ([-0.11..+0.11]), 0.12 m height along X/Z crescent (rind gripped at [0,0,0], juicy saffron apex toward +X/+Z!)
    def build_melon_chunk(ang0_deg, ang1_deg, cap_a0=True, cap_a1=True):
        mc = SculptMesh()
        angs = np.linspace(math.radians(ang0_deg), math.radians(ang1_deg), 9)
        R_rind = 0.115
        # Triangular wedge cross-section at each arc station: outer ribbed rind arc (2 pts) -> inner saffron ridge (1 rounded apex)
        rings = np.zeros((len(angs), 8, 3), dtype=float)
        for i, a in enumerate(angs):
            # Center of arc shifted so rind back sits near [0.008, 0, 0] and juicy flesh faces +X/+Z!
            cy = R_rind * math.sin(a)
            rad_d = np.array([math.cos(a), 0.0, 0.35 * math.cos(a)])
            # Normalize & scale: rind at r=R_rind, apex at r=0.025 (so wedge depth = 0.090 m, width X = 0.095 m)
            taper = math.cos(0.75 * a)
            w_z = 0.046 * taper
            x_rind = -0.078 + 0.088 * math.cos(a)
            x_apex = x_rind + 0.082 * taper
            sect = [
                [x_apex, cy, 0.0],
                [x_rind + 0.056 * taper, cy,  0.48 * w_z],
                [x_rind + 0.022 * taper, cy,  0.88 * w_z],
                [x_rind, cy,  w_z],
                [x_rind - 0.008, cy, 0.0],
                [x_rind, cy, -w_z],
                [x_rind + 0.022 * taper, cy, -0.88 * w_z],
                [x_rind + 0.056 * taper, cy, -0.48 * w_z],
            ]
            rings[i] = sect
        add_loft(mc, rings, PbrAtlas1024.UV_HERO_TOP, cap0=cap_a0, cap1=cap_a1)
        # Ribbed dark-green outer rind strip along the back of the crescent
        rind_cl = [[-0.082 + 0.088 * math.cos(a), R_rind * math.sin(a), 0.0] for a in angs]
        rind_rz = [0.048 * math.cos(0.75 * a) for a in angs]
        sweep_curve(mc, rind_cl, rind_rz, 0.012, PbrAtlas1024.UV_HERO_BOT, n_sides=10, cap0=cap_a0, cap1=cap_a1)
        return mc

    # Bite_0 (+Y upper horn +20°..+72°), Bite_1 (-Y lower horn -72°..-20°), Bite_2 (central gripped wedge -20°..+20°)!
    m_b0 = build_melon_chunk(20.0, 72.0)
    m_b1 = build_melon_chunk(-72.0, -20.0)
    m_b2 = build_melon_chunk(-20.0, 20.0)

    scene = {
        'root_name': 'WildMelynWedge',
        'root_mesh': None,
        'children': [
            {'name': 'Bite_0', 'mesh': m_b0.finalize(), 'translation': [0.0, 0.0, 0.0],
             'extras': {'stage': 0, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_1', 'mesh': m_b1.finalize(), 'translation': [0.0, 0.0, 0.0],
             'extras': {'stage': 1, 'edible': 'food'}, 'children': []},
            {'name': 'Bite_2', 'mesh': m_b2.finalize(), 'translation': [0.0, 0.0, 0.0],
             'extras': {'stage': 2, 'edible': 'food'}, 'children': []},
        ],
    }
    entry = prop_entry(
        'kimr_wild_melyn_wedge',
        'Labyrinth Ribbed Green-Rind Crescent Wedge of Giant Saffron `Melyn` Melon',
        'L', 'wide', 'kimr', 'Kimr', 'Kimr Zero-Metal Megafauna Panoply',
        point=[0.066, 0.068, 0.0],
        edible={'kind': 'food', 'mode': 'eat', 'stages': ['Bite_0', 'Bite_1', 'Bite_2']},
    )
    return scene, atlas.encode_blobs(zero_metal=True), entry


# ==============================================================================
# Manifest Hold Updates (`peoples_hold_updates` & `giants_hold_updates`)
# ==============================================================================
PEOPLES_HOLD_UPDATES = {
    'lizardmen': {
        'skink_forager': {'R': 'liz_bronze_salt_rake_adze', 'L': 'liz_oracle_bone_stylus_slab'},
        'iguana_fisher': {'R': 'liz_barbed_bronze_harpoon', 'L': 'liz_crucible_bronze_ingot_tongs'},
        'gila_venom_spitter': {'R': 'liz_gila_sledge_venom_goad', 'L': 'msh_lizardman_round_shield'},
        'basilisk_stalker': {'R': 'liz_barbed_bronze_harpoon', 'L': 'msh_lizardman_narrow_shield'},
        'komodo_juggernaut': {'R': 'msh_lizardman_fang_macuahuitl', 'L': 'msh_lizardman_tall_shield'},
        'tuatara_crest_priest': {'R': 'liz_tuatara_coil_bell_staff', 'L': 'liz_lakecake_reed_platter'},
    },
    'dalabites': {
        'trade': {'R': 'dalab_lizard_drover_hook', 'L': 'dalab_trader_steelyard_tablet'},
        'noble': {'R': 'dalab_solar_eye_staff'},
        'arch_biologist': {'R': 'dalab_gene_splicer_lancet', 'L': 'dalab_specimen_cryo_caddy'},
    },
    'fellgangs': {
        'blakhed_stairman': {'R': 'fg_stairman_rope_gin_hook', 'L': 'fg_fowler_ash_egg_creel'},
        'fowler_icecutter': {'R': 'msh_fell_blakhed_cliff_crossbow', 'L': 'fg_glacier_ice_saw_tongs'},
        'drover_slate': {'R': 'fg_slate_splitting_maul_crook', 'L': 'fg_bellseed_starberry_bannock'},
        'coppersmith': {'R': 'fg_malachite_cold_planish_hammer', 'L': 'fg_bellseed_starberry_bannock'},
        'traveller': {'R': 'fg_wildcat_boast_aurochs_horn', 'L': 'fg_traveller_tinsmith_wares'},
        'kradz_caver': {'L': 'fg_kradz_fungus_lamp_and_map'},
    },
    'kimr': {
        'keeper': {'R': 'kimr_ivory_crossbar_megafauna_spear', 'L': 'kimr_glyptodont_rosette_shield'},
        'first_keeper': {'R': 'kimr_counter_turquoise_tally_staff', 'L': 'kimr_mimbres_killhole_offering_bowl'},
        'teller': {'R': 'kimr_teller_osteoderm_rattle_dol', 'L': 'kimr_hirw_ancestor_doll'},
        'hero_dwsgr': {'R': 'kimr_teller_osteoderm_rattle_dol', 'L': 'kimr_glyptodont_rosette_shield'},
        'hero_hemr': {'R': 'kimr_sabretooth_canine_dagger', 'L': 'msh_kimr_labyrinth_shield'},
        'clown': {'R': 'kimr_melyn_horn_cup', 'L': 'kimr_mimbres_killhole_offering_bowl'},
        'bogi': {'R': 'kimr_doedicurus_tail_mace', 'L': 'msh_kimr_labyrinth_shield'},
        'hawrog': {'R': 'kimr_mammoth_ivory_greatsword', 'L': 'msh_kimr_labyrinth_shield'},
    },
}

GIANTS_HOLD_UPDATES = {
    'patrol': {'L': 'dalab_tiwanaku_eye_shield'},
    'temple': {'L': 'dalab_tiwanaku_eye_shield', 'L2': 'dalab_tiwanaku_eye_shield'},
}


# ==============================================================================
# Strict glTF 2.0 Verifier & High-Resolution Verification Contact Sheet
# ==============================================================================
DALAB_LIT_IDS = {'dalab_solar_eye_staff', 'dalab_gene_splicer_lancet', 'dalab_specimen_cryo_caddy'}


def verify_written_glb(glb_path, entry, blobs):
    assert os.path.isfile(glb_path), f"Missing GLB: {glb_path}"
    fsize = os.path.getsize(glb_path)
    assert fsize > 2048, f"{glb_path}: size {fsize} <= 2048 bytes!"
    j, b = glbio.read_glb(open(glb_path, 'rb').read())
    assert j['asset']['version'] == '2.0'
    node_by_name = {n['name']: n for n in j['nodes']}
    mat0 = j['materials'][0]

    tot_tris = 0
    for m in j['meshes']:
        for p in m['primitives']:
            for attr in ('POSITION', 'NORMAL', 'TEXCOORD_0', 'TANGENT'):
                assert attr in p['attributes'], f"{glb_path}: missing {attr}!"
                arr = glbio.accessor(j, b, p['attributes'][attr])
                assert np.isfinite(arr).all(), f"{glb_path}: NaN/Inf in {attr}!"
                if attr == 'TANGENT':
                    tlen = np.linalg.norm(arr[:, :3], axis=1)
                    assert np.all((tlen > 0.95) & (tlen < 1.05)), f"{glb_path}: non-unit Lengyel TANGENT!"
            idx = glbio.accessor(j, b, p['indices'])
            tot_tris += len(idx) // 3

    for slot_name, mapped_id in entry.get('slots', {}).items():
        assert slot_name in node_by_name, f"{glb_path}: missing Slot node {slot_name}!"
        assert node_by_name[slot_name].get('extras', {}).get('prop_id') == mapped_id

    for st_name in entry.get('edible', {}).get('stages', []):
        assert st_name in node_by_name, f"{glb_path}: missing edible stage node {st_name}!"

    if 'Tassel_0' in node_by_name:
        t0 = node_by_name['Tassel_0']
        assert 'Tassel_0_tip' in node_by_name, f"{glb_path}: Tassel_0 without Tassel_0_tip!"
        tip_idx = [i for i, n in enumerate(j['nodes']) if n['name'] == 'Tassel_0_tip'][0]
        assert tip_idx in t0.get('children', []), f"{glb_path}: Tassel_0_tip not child of Tassel_0!"
        l1 = t0.get('extras', {}).get('l1', 0)
        l2 = t0.get('extras', {}).get('l2', 0)
        tip_tr = node_by_name['Tassel_0_tip'].get('translation', [0, 0, 0])
        assert l1 > 0.01 and l2 > 0.01 and abs(tip_tr[0]) < 1e-5 and abs(tip_tr[1]) < 1e-5 and abs(tip_tr[2] - l1) < 1e-4, (
            f"{glb_path}: invalid tassel +Z axis / l1 / tip.z!"
        )

    # Enforce Dalab God's Light law
    pid = entry['id']
    if entry['people'] == 'dalabites':
        has_em = 'emissiveTexture' in mat0
        assert has_em == (pid in DALAB_LIT_IDS), f"{pid}: Dalab God's Light violation (emissive={has_em})!"
    if pid == 'dalab_tiwanaku_eye_shield':
        assert entry.get('low_turn') == 90, "dalab_tiwanaku_eye_shield must set low_turn: 90!"

    # Enforce Lizardmen snout-safe edible offsets
    if pid == 'liz_shang_jue_spore_cup':
        assert entry.get('point') == [0.0, 0.085, 0.125], f"{pid}: wrong snout-safe point!"
    if pid == 'liz_pressed_lakecake_skewer':
        assert entry.get('point') == [0.033, 0.227, 0.0], f"{pid}: wrong snout-safe point!"

    # Enforce Kimr strict Zero-Metal law (0.00 metalness on all 10 pure zero-metal Kimr props!)
    if entry['people'] == 'kimr' and pid != 'kimr_counter_turquoise_tally_staff':
        assert mat0['pbrMetallicRoughness']['metallicFactor'] == 0.0, f"{pid}: metallicFactor must be 0.0!"
        mr_b = np.asarray(blobs['mr_pil'], dtype=np.uint8)[:, :, 2]
        assert int(mr_b.max()) == 0, f"{pid}: non-zero metalness channel ({mr_b.max()})!"

    return fsize, tot_tris


def _view_matrix_for_prop(entry, secondary=False):
    pid = entry['id']
    if entry.get('kind') == 'shield':
        # Front artwork faces -X, world UP is -Y -> map -X to +Z (viewer) and -Y to +Y (up)!
        base = np.array([[0, 0, 1], [0, -1, 0], [-1, 0, 0]], dtype=float)
        return (rot_y(152) @ rot_x(18) @ base) if secondary else (rot_y(-20) @ rot_x(14) @ base)
    if entry.get('hang') == [0, 0, 1]:
        # Bail is along Y, hanging body hangs along +Z -> map +Z to -Y (down) so basket/caddy/lantern hangs upright!
        base = np.array([[0, 1, 0], [0, 0, -1], [-1, 0, 0]], dtype=float)
        return (rot_y(48) @ rot_x(18) @ base) if secondary else (rot_y(-28) @ rot_x(16) @ base)
    if pid in ('dalab_acorn_flamecake_wedge', 'fg_bellseed_starberry_bannock', 'kimr_wild_melyn_wedge'):
        base = np.array([[0, 1, 0], [0, 0, 1], [1, 0, 0]], dtype=float)
        return (rot_x(-48) @ rot_z(28) @ base) if secondary else (rot_x(-34) @ rot_z(-22) @ base)
    if entry.get('upright') == [1, 0, 0]:
        base = np.array([[0, 1, 0], [0, 0, 1], [1, 0, 0]], dtype=float)
        return (rot_x(-26) @ rot_y(34) @ base) if secondary else (rot_x(-36) @ rot_z(-18) @ base)
    if entry.get('upright') == [0, 1, 0]:
        return (rot_x(30) @ rot_y(46)) if secondary else (rot_x(22) @ rot_y(-34))
    return (rot_z(24) @ rot_x(22) @ rot_y(54)) if secondary else (rot_z(-34) @ rot_x(18) @ rot_y(-60))


def rasterize_pbr_rgba(scene_spec, tex_blobs, R_view, out_size=180, hidden_names=None, ref_bounds=None):
    P, N, UV, T = flatten_scene_meshes(scene_spec, hidden_names=hidden_names, pose_tassels_down=True)
    if len(T) == 0:
        return Image.new('RGBA', (out_size, out_size), (0, 0, 0, 0))
    SS = int(out_size * 1.55)
    P_v = P @ R_view.T
    N_v = N @ R_view.T

    lo, hi = ref_bounds if ref_bounds is not None else (P_v.min(0), P_v.max(0))
    P_v = P_v - 0.5 * (lo + hi)
    span = max(1e-4, max(hi[0] - lo[0], hi[1] - lo[1]))
    scale = (SS * 0.86) / span
    sx = P_v[:, 0] * scale + SS * 0.5
    sy = -P_v[:, 1] * scale + SS * 0.5
    sz = P_v[:, 2] * scale

    tex_arr = np.asarray(tex_blobs['base_pil'].convert('RGB'), dtype=np.float32)
    mr_arr = np.asarray(tex_blobs['mr_pil'].convert('RGB'), dtype=np.float32) / 255.0
    nrm_arr = np.asarray(tex_blobs['nrm_pil'].convert('RGB'), dtype=np.float32) / 255.0
    em_arr = np.asarray(tex_blobs['emissive_pil'].convert('RGB'), dtype=np.float32) if 'emissive_pil' in tex_blobs else None
    th, tw = tex_arr.shape[:2]
    met_factor = float(tex_blobs.get('metallicFactor', 1.0))

    l_key = np.array([0.38, 0.54, 0.75], dtype=np.float32)
    l_key /= np.linalg.norm(l_key)
    l_fill = np.array([-0.56, -0.18, 0.54], dtype=np.float32)
    l_fill /= np.linalg.norm(l_fill)
    l_rim = np.array([0.0, 0.78, -0.62], dtype=np.float32)
    h_vec = l_key + np.array([0.0, 0.0, 1.0], dtype=np.float32)
    h_vec /= np.linalg.norm(h_vec)

    t0, t1, t2 = T[:, 0], T[:, 1], T[:, 2]
    order = np.argsort((sz[t0] + sz[t1] + sz[t2]) / 3.0)

    img_buf = np.zeros((SS, SS, 4), dtype=np.uint8)
    z_buf = np.full((SS, SS), -1e9, dtype=np.float32)

    for idx in order:
        i0, i1, i2 = t0[idx], t1[idx], t2[idx]
        x0, y0, z0 = sx[i0], sy[i0], sz[i0]
        x1, y1, z1 = sx[i1], sy[i1], sz[i1]
        x2, y2, z2 = sx[i2], sy[i2], sz[i2]
        ix0 = max(0, int(min(x0, x1, x2)))
        ix1 = min(SS - 1, int(max(x0, x1, x2)) + 1)
        iy0 = max(0, int(min(y0, y1, y2)))
        iy1 = min(SS - 1, int(max(y0, y1, y2)) + 1)
        if ix0 > ix1 or iy0 > iy1:
            continue
        denom = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
        if abs(denom) < 1e-5:
            continue
        inv_d = 1.0 / denom
        py, px = np.mgrid[iy0:iy1 + 1, ix0:ix1 + 1]
        px = px + 0.5
        py = py + 0.5
        w0 = ((y1 - y2) * (px - x2) + (x2 - x1) * (py - y2)) * inv_d
        w1 = ((y2 - y0) * (px - x2) + (x0 - x2) * (py - y2)) * inv_d
        w2 = 1.0 - w0 - w1
        inside = (w0 >= -1e-4) & (w1 >= -1e-4) & (w2 >= -1e-4)
        if not inside.any():
            continue
        pz = w0 * z0 + w1 * z1 + w2 * z2
        z_slice = z_buf[iy0:iy1 + 1, ix0:ix1 + 1]
        hit = inside & (pz >= z_slice)
        if not hit.any():
            continue
        z_slice[hit] = pz[hit]

        wh0, wh1, wh2 = w0[hit], w1[hit], w2[hit]
        nx = wh0 * N_v[i0, 0] + wh1 * N_v[i1, 0] + wh2 * N_v[i2, 0]
        ny = wh0 * N_v[i0, 1] + wh1 * N_v[i1, 1] + wh2 * N_v[i2, 1]
        nz = wh0 * N_v[i0, 2] + wh1 * N_v[i1, 2] + wh2 * N_v[i2, 2]

        pu = np.clip(wh0 * UV[i0, 0] + wh1 * UV[i1, 0] + wh2 * UV[i2, 0], 0.0, 1.0)
        pv = np.clip(wh0 * UV[i0, 1] + wh1 * UV[i1, 1] + wh2 * UV[i2, 1], 0.0, 1.0)
        tx = np.clip((pu * (tw - 1)).astype(int), 0, tw - 1)
        ty = np.clip((pv * (th - 1)).astype(int), 0, th - 1)

        nm_s = nrm_arr[ty, tx] * 2.0 - 1.0
        nx = nx + 0.30 * nm_s[:, 0]
        ny = ny + 0.30 * nm_s[:, 1]
        nlen = np.maximum(np.sqrt(nx * nx + ny * ny + nz * nz), 1e-6)
        nx, ny, nz = nx / nlen, ny / nlen, nz / nlen
        flip_m = nz < 0
        nx, ny, nz = np.where(flip_m, -nx, nx), np.where(flip_m, -ny, ny), np.where(flip_m, -nz, nz)

        base_c = tex_arr[ty, tx]
        mr_c = mr_arr[ty, tx]
        ao, rgh, met = mr_c[:, 0:1], mr_c[:, 1:2], mr_c[:, 2:3] * met_factor

        ndotl1 = np.clip(nx * l_key[0] + ny * l_key[1] + nz * l_key[2], 0.0, 1.0)[:, None]
        ndotl2 = np.clip(nx * l_fill[0] + ny * l_fill[1] + nz * l_fill[2], 0.0, 1.0)[:, None]
        ndotrim = np.clip(nx * l_rim[0] + ny * l_rim[1] + nz * l_rim[2], 0.0, 1.0)[:, None]
        ndoth = np.clip(nx * h_vec[0] + ny * h_vec[1] + nz * h_vec[2], 0.0, 1.0)[:, None]

        diff = (0.34 + 0.62 * ndotl1 + 0.24 * ndotl2 + 0.14 * ndotrim) * ao
        shininess = np.clip(5.0 + 58.0 * ((1.0 - rgh) ** 2), 5.0, 68.0)
        spec_str = (0.16 + 0.72 * met) * (1.0 - 0.65 * rgh)
        spec = (ndoth ** shininess) * spec_str * 255.0
        spec_col = spec * (1.0 - 0.65 * met + 0.65 * met * (base_c / 255.0))

        lit = base_c * diff + spec_col
        if em_arr is not None:
            lit = lit + em_arr[ty, tx] * 0.85
        c_slice = img_buf[iy0:iy1 + 1, ix0:ix1 + 1]
        c_slice[hit, :3] = np.clip(lit, 0.0, 255.0).astype(np.uint8)
        c_slice[hit, 3] = 255

    return Image.fromarray(img_buf, 'RGBA').resize((out_size, out_size), Image.LANCZOS)


def render_verification_contact_sheet(out_png, built_records):
    """Render high-res grouped 38-prop sheet + all 11 Slot_* Detach previews + all 8 Sip_*/Bite_* 4-stage progressions."""
    COLS = 8
    CELL_W = 340
    CELL_H = 228
    PAD = 18
    W = PAD * 2 + COLS * CELL_W

    groups = [
        ("1A. Lizardmen — 9 Props (Shang/Zhou Verdigris Bronze, Leiwen w/ 1 Lie Fracture, Chitin, Bone, Reed & Snout-Safe IK)",
         built_records[0:9], (46, 98, 78)),
        ("1B. Dalab & Temple Giants — 9 Props (Tiwanaku Eye Shield low_turn:90, Godteal Sacred Bio-Tech & Monospace Steelyard)",
         built_records[9:18], (44, 96, 108)),
        ("1C. Fellgangs — 9 Props (Chimes-Gorge Gin-Hook, Glacier Ice-Saw Tongs, Vardo Tinsmith Yoke, Kradz Lamp & NO SKABS Horn)",
         built_records[18:27], (86, 74, 52)),
        ("1D. Kimr — 11 Strict Zero-Metal Props (0.00 Metalness Bleid Ivory/Obsidian Sword, Tapu'at Shield, Kill-Hole Bowl & Melyn)",
         built_records[27:38], (116, 62, 46)),
    ]
    carriers = [r for r in built_records if 'slots' in r['entry']]
    edibles = [r for r in built_records if 'edible' in r['entry']]

    grp_rows = sum(math.ceil(len(g[1]) / COLS) for g in groups)
    car_rows = math.ceil(len(carriers) / 6)
    ed_rows = math.ceil(len(edibles) / 4)
    H = 90 + len(groups) * 38 + grp_rows * CELL_H + 44 + car_rows * 246 + 44 + ed_rows * 366 + 24

    sheet = Image.new('RGB', (W, H), (18, 21, 28))
    dr = ImageDraw.Draw(sheet)
    try:
        f_title = ImageFont.truetype('arialbd.ttf', 24)
        f_grp = ImageFont.truetype('arialbd.ttf', 17)
        f_sub = ImageFont.truetype('arialbd.ttf', 14)
        f_sm = ImageFont.truetype('arial.ttf', 12)
    except Exception:
        f_title = f_grp = f_sub = f_sm = ImageFont.load_default()

    dr.text((PAD, 16),
            "Lizardmen, Dalab (& Temple Giants), Fellgangs & Kimr — All 38 Tier-1 Bespoke 1K glTF 2.0 PBR Hand Props",
            fill=(248, 228, 166), font=f_title)
    dr.text((PAD, 48),
            "1024x1024 glTF 2.0 PBR + Lengyel TANGENT  |  11 Slot_* Carriers  |  8 Sip_*/Bite_* Edibles (Snout-Safe Lizardmen IK)  |  Kimr 0.00 Metalness Law  |  Zero NaNs",
            fill=(168, 192, 216), font=f_sm)

    y_cur = 80
    base_idx = 0
    for g_title, recs, border_c in groups:
        dr.rounded_rectangle([PAD, y_cur, W - PAD, y_cur + 28], radius=5, fill=border_c)
        dr.text((PAD + 10, y_cur + 5), g_title, fill=(252, 246, 228), font=f_grp)
        y_cur += 32
        n_rows = math.ceil(len(recs) / COLS)
        for ri, rec in enumerate(recs):
            col = ri % COLS
            row = ri // COLS
            x0 = PAD + col * CELL_W
            y0 = y_cur + row * CELL_H
            dr.rounded_rectangle([x0 + 3, y0 + 3, x0 + CELL_W - 3, y0 + CELL_H - 3],
                                 radius=7, fill=(28, 33, 44), outline=border_c, width=2)
            entry = rec['entry']
            R1 = _view_matrix_for_prop(entry, secondary=False)
            R2 = _view_matrix_for_prop(entry, secondary=True)
            im_main = rasterize_pbr_rgba(rec['scene'], rec['blobs'], R1, out_size=172)
            im_alt = rasterize_pbr_rgba(rec['scene'], rec['blobs'], R2, out_size=118)
            sheet.paste(im_main, (x0 + 8, y0 + 28), im_main)
            sheet.paste(im_alt, (x0 + 210, y0 + 56), im_alt)

            dr.text((x0 + 10, y0 + 7), f"#{base_idx + ri + 1:02d} {entry['id']}", fill=(248, 232, 184), font=f_sub)
            badges = []
            if 'slots' in entry:
                badges.append(f"Slotx{len(entry['slots'])}")
            if 'edible' in entry:
                badges.append(entry['edible']['stages'][0].split('_')[0] + "x3")
            if entry.get('lit'):
                badges.append("LIT")
            if entry.get('low_turn') == 90 and entry['id'] == 'dalab_tiwanaku_eye_shield':
                badges.append("low_turn:90")
            if any(c['name'] == 'Tassel_0' for c in rec['scene']['children']):
                badges.append("Tassel_0")
            tag = f"{entry['hand']}·{entry['grip']} | {rec['tris']}t" + (f" | {'+'.join(badges)}" if badges else "")
            dr.text((x0 + 10, y0 + CELL_H - 20), tag, fill=(154, 208, 240), font=f_sm)
        base_idx += len(recs)
        y_cur += n_rows * CELL_H + 6

    # Section 2: All 11 Detachable Slot_* Carriers (Loaded vs Detached)
    dr.text((PAD, y_cur + 6),
            f"Detachable Slot_* Carrier Verification — All {len(carriers)} Multi-Node Carrier Props (Left: Loaded  ->  Right: Slot_* Detached)",
            fill=(248, 218, 132), font=f_grp)
    y_cur += 32
    cw_s = (W - PAD * 2) // 6
    for ci, rec in enumerate(carriers):
        x0 = PAD + (ci % 6) * cw_s
        y0 = y_cur + (ci // 6) * 246
        dr.rounded_rectangle([x0 + 4, y0, x0 + cw_s - 4, y0 + 238],
                             radius=7, fill=(26, 36, 42), outline=(74, 132, 118), width=2)
        entry = rec['entry']
        R_v = _view_matrix_for_prop(entry, secondary=False)
        Pf, _, _, _ = flatten_scene_meshes(rec['scene'], pose_tassels_down=True)
        Pv = Pf @ R_v.T
        ref_b = (Pv.min(0), Pv.max(0))
        s_keys = list(entry['slots'].keys())
        im_full = rasterize_pbr_rgba(rec['scene'], rec['blobs'], R_v, out_size=178, ref_bounds=ref_b)
        im_emp = rasterize_pbr_rgba(rec['scene'], rec['blobs'], R_v, out_size=178, hidden_names=s_keys, ref_bounds=ref_b)
        sheet.paste(im_full, (x0 + 14, y0 + 28), im_full)
        sheet.paste(im_emp, (x0 + cw_s // 2 + 6, y0 + 28), im_emp)
        dr.text((x0 + 10, y0 + 7), entry['id'], fill=(238, 246, 216), font=f_sub)
        dr.text((x0 + 10, y0 + 214), "Detaches: " + ", ".join(s_keys), fill=(154, 224, 194), font=f_sm)
    y_cur += car_rows * 246 + 12

    # Section 3: All 8 Progressive Sip_0..2 & Bite_0..2 Consumables (4 Stages: 100% -> 67% -> 33% -> Empty)
    dr.text((PAD, y_cur + 4),
            f"Progressive Sip_0..2 & Bite_0..2 Consumable Verification — All {len(edibles)} Edible/Drinkable Props (4 Stages: 100% -> 67% -> 33% -> Empty)",
            fill=(248, 218, 132), font=f_grp)
    y_cur += 30
    cw_e = (W - PAD * 2) // 4
    for ei, rec in enumerate(edibles):
        x0 = PAD + (ei % 4) * cw_e
        y0 = y_cur + (ei // 4) * 366
        dr.rounded_rectangle([x0 + 4, y0, x0 + cw_e - 4, y0 + 356],
                             radius=7, fill=(36, 28, 42), outline=(136, 94, 152), width=2)
        entry = rec['entry']
        ed = entry['edible']
        stages = ed['stages']
        is_drink = (ed['kind'] == 'drink')
        R_v = _view_matrix_for_prop(entry, secondary=False)
        hide0 = [s for k, s in enumerate(stages) if k != 0] if is_drink else []
        Ps0, _, _, _ = flatten_scene_meshes(rec['scene'], hidden_names=hide0, pose_tassels_down=True)
        Pv0 = Ps0 @ R_v.T
        ref_b = (Pv0.min(0), Pv0.max(0))
        pt_lbl = f"  point={entry['point']}" if 'point' in entry else ""
        dr.text((x0 + 10, y0 + 6), entry['id'] + pt_lbl, fill=(248, 224, 244), font=f_sub)
        for sk in range(4):
            hidden = ([s for idx_s, s in enumerate(stages) if idx_s != sk] if sk < len(stages) else list(stages)) if is_drink else stages[:sk]
            im_s = rasterize_pbr_rgba(rec['scene'], rec['blobs'], R_v, out_size=148, hidden_names=hidden, ref_bounds=ref_b)
            gx = x0 + 16 + sk * ((cw_e - 24) // 4)
            gy = y0 + 96
            sheet.paste(im_s, (gx, gy), im_s)
            lbl = stages[sk] if sk < len(stages) else "Empty (0%)"
            dr.text((gx + 14, gy + 166), f"Stage {sk}: {lbl}", fill=(216, 190, 238), font=f_sm)

    os.makedirs(os.path.dirname(out_png), exist_ok=True)
    sheet.save(out_png, 'PNG', optimize=True)


# ==============================================================================
# Ordered Registry of All 38 Builders (#01 .. #38)
# ==============================================================================
BUILDERS = [
    # 1A. Lizardmen (9)
    build_01_liz_oracle_bone_stylus_slab,
    build_02_liz_bronze_salt_rake_adze,
    build_03_liz_barbed_bronze_harpoon,
    build_04_liz_crucible_bronze_ingot_tongs,
    build_05_liz_gila_sledge_venom_goad,
    build_06_liz_tuatara_coil_bell_staff,
    build_07_liz_lakecake_reed_platter,
    build_08_liz_shang_jue_spore_cup,
    build_09_liz_pressed_lakecake_skewer,
    # 1B. Dalab & Temple Giants (9)
    build_10_dalab_tiwanaku_eye_shield,
    build_11_dalab_solar_eye_staff,
    build_12_dalab_gene_splicer_lancet,
    build_13_dalab_specimen_cryo_caddy,
    build_14_dalab_trader_steelyard_tablet,
    build_15_dalab_lizard_drover_hook,
    build_16_dalab_rammed_earth_tamper,
    build_17_dalab_rattle_coffee_gourd,
    build_18_dalab_acorn_flamecake_wedge,
    # 1C. Fellgangs (9)
    build_19_fg_stairman_rope_gin_hook,
    build_20_fg_glacier_ice_saw_tongs,
    build_21_fg_fowler_ash_egg_creel,
    build_22_fg_slate_splitting_maul_crook,
    build_23_fg_malachite_cold_planish_hammer,
    build_24_fg_traveller_tinsmith_wares,
    build_25_fg_kradz_fungus_lamp_and_map,
    build_26_fg_wildcat_boast_aurochs_horn,
    build_27_fg_bellseed_starberry_bannock,
    # 1D. Kimr (11 Strict Zero-Metal Props)
    build_28_kimr_mammoth_ivory_greatsword,
    build_29_kimr_ivory_crossbar_megafauna_spear,
    build_30_kimr_doedicurus_tail_mace,
    build_31_kimr_sabretooth_canine_dagger,
    build_32_kimr_glyptodont_rosette_shield,
    build_33_kimr_counter_turquoise_tally_staff,
    build_34_kimr_teller_osteoderm_rattle_dol,
    build_35_kimr_hirw_ancestor_doll,
    build_36_kimr_mimbres_killhole_offering_bowl,
    build_37_kimr_melyn_horn_cup,
    build_38_kimr_wild_melyn_wedge,
]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--contact-sheet', default=None, help='Optional path to write multi-angle verification PNG')
    args = ap.parse_args()

    os.makedirs(OUT_PROPS, exist_ok=True)
    os.makedirs(os.path.dirname(OUT_MANIFEST), exist_ok=True)

    known_prop_hand = {}
    known_prop_kind = {}
    props_json_path = os.path.join(HERE, 'data', 'props.json')
    if os.path.isfile(props_json_path):
        for p in json.load(open(props_json_path, encoding='utf-8')).get('props', []):
            known_prop_hand[p['id']] = p.get('hand')
            known_prop_kind[p['id']] = p.get('kind', 'tool')

    manifest_props = []
    built_records = []
    new_ids = set()
    total_tris = 0
    total_bytes = 0

    print(f"=== Building {len(BUILDERS)} Lizardmen, Dalab, Fellgangs & Kimr 1K PBR Hand Props ===")
    assert len(BUILDERS) == 38, f"Expected 38 builders, got {len(BUILDERS)}!"

    for idx, build_fn in enumerate(BUILDERS, 1):
        scene_spec, blobs, entry = build_fn()
        pid = entry['id']
        assert pid not in new_ids, f"Duplicate new prop ID: {pid}"
        assert pid not in known_prop_hand, f"COLLISION with existing prop ID: {pid}!"
        new_ids.add(pid)
        known_prop_hand[pid] = entry['hand']
        known_prop_kind[pid] = entry.get('kind', 'tool')

        P_all, _, _, T_all = flatten_scene_meshes(scene_spec)
        n_tris = len(T_all)
        assert 350 <= n_tris <= 5500, f"{pid}: triangle count {n_tris} outside [350, 5500]!"

        glb_path = os.path.join(OUT_PROPS, f"{pid}.glb")
        write_bespoke_prop_glb(glb_path, pid, scene_spec, blobs)
        fsize, v_tris = verify_written_glb(glb_path, entry, blobs)
        assert v_tris == n_tris
        total_tris += n_tris
        total_bytes += fsize

        manifest_props.append(entry)
        built_records.append({
            'entry': entry,
            'scene': scene_spec,
            'blobs': blobs,
            'tris': n_tris,
            'bytes': fsize,
        })

        lo = P_all.min(0).round(3).tolist()
        hi = P_all.max(0).round(3).tolist()
        c_names = [
            f"{c['name']}->{c['children'][0]['name']}" if c.get('children') else c['name']
            for c in scene_spec['children']
        ]
        nodes_s = scene_spec['root_name'] + (f" [{', '.join(c_names)}]" if c_names else "")
        print(f"  {idx:02d}. {pid:36s} | {entry['hand']} | {entry['grip']:5s} | {n_tris:4d} tris | {fsize // 1024:3d} KB | {nodes_s} | {lo}..{hi}")

    # Validate peoples_hold_updates & giants_hold_updates against peoples.json & hand sides!
    pp_path = os.path.join(HERE, 'data', 'peoples.json')
    pp_by_id = {x['id']: x for x in json.load(open(pp_path, encoding='utf-8'))['peoples']}
    n_tier_updates = 0
    for cult, tmap in PEOPLES_HOLD_UPDATES.items():
        assert cult in pp_by_id, f"Unknown people in peoples_hold_updates: {cult}"
        valid_tiers = {t[0] for t in pp_by_id[cult]['tiers']}
        for tier_id, hold_spec in tmap.items():
            assert tier_id in valid_tiers, f"Unknown tier {cult}:{tier_id}!"
            n_tier_updates += 1
            for h_side, ref_pid in hold_spec.items():
                assert ref_pid in known_prop_hand, f"{cult}:{tier_id} references unknown prop {ref_pid}!"
                assert known_prop_hand[ref_pid] == h_side, (
                    f"Hand mismatch on {cult}:{tier_id}: {ref_pid} has hand={known_prop_hand[ref_pid]} != {h_side}!"
                )
            if 'L' in hold_spec and known_prop_kind.get(hold_spec['L']) == 'bow':
                assert 'R' not in hold_spec, f"Bow + R conflict on {cult}:{tier_id}!"

    valid_giant_tiers = {t[0] for t in pp_by_id['giants']['tiers']}
    for g_tier, g_spec in GIANTS_HOLD_UPDATES.items():
        assert g_tier in valid_giant_tiers, f"Unknown giants tier: {g_tier}!"
        for h_side, ref_pid in g_spec.items():
            base_side = h_side[0]  # 'L2' -> 'L', 'R2' -> 'R'
            assert ref_pid in known_prop_hand, f"giants:{g_tier} references unknown prop {ref_pid}!"
            assert known_prop_hand[ref_pid] == base_side, (
                f"Hand mismatch on giants:{g_tier}: {ref_pid} has hand={known_prop_hand[ref_pid]} != {base_side}!"
            )

    manifest_data = {
        'props': manifest_props,
        'peoples_hold_updates': PEOPLES_HOLD_UPDATES,
        'giants_hold_updates': GIANTS_HOLD_UPDATES,
    }
    with open(OUT_MANIFEST, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(manifest_data, f, indent=2)

    print(f"=== Verified all {len(manifest_props)} GLBs ({total_tris} total tris, {total_bytes / (1024 * 1024):.2f} MB), "
          f"{n_tier_updates} peoples_hold_updates & {len(GIANTS_HOLD_UPDATES)} giants_hold_updates -> {OUT_MANIFEST} ===")

    if args.contact_sheet:
        print(f"=== Rendering high-res verification contact sheet -> {args.contact_sheet} ===")
        render_verification_contact_sheet(args.contact_sheet, built_records)
        print(f"=== Contact sheet complete ({os.path.getsize(args.contact_sheet) // 1024} KB) ===")


if __name__ == '__main__':
    main()

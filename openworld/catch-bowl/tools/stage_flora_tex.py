#!/usr/bin/env python3
"""Stage curated Catch & Bowl biome bark, leaf, frond, flower, and White Gills textures into
godot/data/catch-bowl/tex/ as clean 1x1 WebP maps (cropping 3x3 sprite sheets to their richest single motif,
orienting stems at bottom v=1.0, and bleeding edge RGB into transparent pixels so mipmaps never darken).
"""
import os
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
OUT = os.path.join(REPO, "godot", "data", "catch-bowl", "tex")


def bleed_alpha_rgb(arr: np.ndarray, iters: int = 8) -> np.ndarray:
    """Propagate opaque RGB into transparent texels so hardware mipmapping never produces dark halos."""
    out = arr.copy()
    rgb = out[..., :3].astype(np.float32)
    mask = out[..., 3] > 24
    for _ in range(iters):
        if mask.all():
            break
        acc = np.zeros_like(rgb)
        cnt = np.zeros(mask.shape, dtype=np.float32)
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (-1, 1), (1, -1), (1, 1)):
            s_rgb = np.roll(np.roll(rgb, dy, axis=0), dx, axis=1)
            s_msk = np.roll(np.roll(mask, dy, axis=0), dx, axis=1)
            w = s_msk.astype(np.float32)
            acc += s_rgb * w[..., None]
            cnt += w
        fill = (~mask) & (cnt > 0)
        if not fill.any():
            break
        rgb[fill] = acc[fill] / cnt[fill][..., None]
        mask = mask | fill
    out[..., :3] = np.clip(np.round(rgb), 0, 255).astype(np.uint8)
    return out


def crop_best_cell3x3(im: Image.Image) -> Image.Image:
    w, h = im.size
    arr = np.asarray(im)
    best_cov = -1.0
    best_box = (w // 3, h // 3, 2 * w // 3, 2 * h // 3)
    # Prefer center cell if well populated, else pick cell with cleanest coverage in [0.18..0.68]
    for ry in (1, 0, 2):
        for rx in (1, 0, 2):
            x0, y0 = (rx * w) // 3, (ry * h) // 3
            x1, y1 = ((rx + 1) * w) // 3, ((ry + 1) * h) // 3
            sub = arr[y0:y1, x0:x1, 3] > 80
            cov = float(sub.mean())
            if 0.12 <= cov <= 0.78 and cov > best_cov:
                best_cov = cov
                best_box = (x0, y0, x1, y1)
                if rx == 1 and ry == 1 and cov >= 0.22:
                    return im.crop(best_box)
    return im.crop(best_box)


# (dest_name, src_biome, src_file, mode, crop_spec)
# crop_spec: None = full image, "grid3" = best 1/3x1/3 cell, (u0, v0, u1, v1) = explicit top-down UV box
ASSETS = [
    # Bark & mineral surfaces (opaque RGB, seamless)
    ("bark_poplar.webp", "catch", "bark0.albedo.webp", "RGB", None),
    ("bark_desert.webp", "catch", "bark1.albedo.webp", "RGB", None),
    ("bark_monsoon.webp", "abyssal-savannah", "bark0.albedo.webp", "RGB", None),
    ("bark_acacia.webp", "abyssal-savannah", "bark1.albedo.webp", "RGB", None),
    ("bark_baobab.webp", "abyssal-savannah", "bark2.albedo.webp", "RGB", None),
    ("bark_incense.webp", "abyssal-savannah", "incensebark.albedo.webp", "RGB", None),
    ("bark_palm.webp", "abyssal-savannah", "palmbark.albedo.webp", "RGB", None),
    ("bark_cycad.webp", "abyssal-savannah", "cycadbark.albedo.webp", "RGB", None),
    ("bark_ribbed.webp", "sedesert", "bark3.albedo.webp", "RGB", None),
    ("gills_lamina.webp", "gills", "pipe.lamina.albedo.webp", "RGB", None),
    ("gills_collar.webp", "gills", "collar.albedo.webp", "RGB", None),

    # Foliage, fronds, desert shrubs, wildflowers, Twins & Gills cards (RGBA alpha-cutout, 1x1 motif)
    ("leaf_poplar.webp", "catch", "poplar.albedo.webp", "RGBA", "grid3"),
    ("leaf_tamarisk.webp", "catch", "tamarisk.albedo.webp", "RGBA", "grid3"),
    ("leaf_saltbush.webp", "catch", "saltbush.albedo.webp", "RGBA", "grid3"),
    ("leaf_brinelamp.webp", "catch", "brinelamp.albedo.webp", "RGBA", "grid3"),
    ("leaf_reed.webp", "sedesert", "reed.albedo.webp", "RGBA", (0.329, 0.329, 0.667, 0.671)),
    ("leaf_acacia.webp", "sedesert", "feather.albedo.webp", "RGBA", "grid3"),
    ("leaf_scrub.webp", "sedesert", "small.albedo.webp", "RGBA", "grid3"),
    ("leaf_needle.webp", "sedesert", "needle.albedo.webp", "RGBA", "grid3"),
    ("leaf_palm.webp", "sedesert", "palmfrond.albedo.webp", "RGBA", (0.34, 0.34, 0.66, 0.66)),
    ("leaf_aloe.webp", "sedesert", "aloe.albedo.webp", "RGBA", (0.34, 0.34, 0.66, 0.66)),
    ("leaf_strap.webp", "sedesert", "strap.albedo.webp", "RGBA", (0.34, 0.34, 0.66, 0.66)),
    ("leaf_fig.webp", "abyssal-savannah", "fig.albedo.webp", "RGBA", None),
    ("leaf_canopy.webp", "abyssal-savannah", "plate.albedo.webp", "RGBA", None),
    ("leaf_cycad.webp", "abyssal-savannah", "cycfrond.albedo.webp", "RGBA", (0.089, 0.046, 0.911, 0.995)),
    ("leaf_forb.webp", "abyssal-savannah", "forb0.albedo.webp", "RGBA", (0.68, 0.01, 0.99, 0.32)),
    ("leaf_fern.webp", "twins", "fern.albedo.webp", "RGBA", "grid3"),
    ("leaf_sedge.webp", "twins", "sedge.albedo.webp", "RGBA", "grid3"),
    ("leaf_puya.webp", "seouterwall", "puya.albedo.webp", "RGBA", (0.3333, 0.0, 0.6667, 0.3333)),
    ("leaf_puyaspike.webp", "seouterwall", "puyaspike.albedo.webp", "RGBA", (0.3333, 0.6667, 0.6667, 1.0)),
    ("leaf_goldpoppy.webp", "seouterwall", "goldpoppy.albedo.webp", "RGBA", (0.6667, 0.3333, 1.0, 0.6667)),
    ("leaf_skypoppy.webp", "seouterwall", "skypoppy.albedo.webp", "RGBA", (0.6667, 0.6667, 1.0, 1.0)),
    ("gills_fringe.webp", "gills", "fringe.albedo.webp", "RGBA", (0.02, 0.06, 0.45, 0.33)),
    ("gills_turf.webp", "gills", "turf.albedo.webp", "RGBA", (0.0, 0.18, 0.235, 0.44)),
]


def main():
    os.makedirs(OUT, exist_ok=True)
    for dst, biome, src_fn, mode, crop in ASSETS:
        src_p = os.path.join(REPO, "biomes", biome, "tex", src_fn)
        im = Image.open(src_p).convert(mode)
        if crop == "grid3":
            im = crop_best_cell3x3(im)
        elif isinstance(crop, tuple):
            w, h = im.size
            im = im.crop((int(round(crop[0] * w)), int(round(crop[1] * h)),
                          int(round(crop[2] * w)), int(round(crop[3] * h))))
        target_sz = 512 if mode == "RGB" else 384
        if im.size != (target_sz, target_sz):
            im = im.resize((target_sz, target_sz), Image.Resampling.LANCZOS)
        if mode == "RGBA":
            arr = bleed_alpha_rgb(np.asarray(im), iters=8)
            im = Image.fromarray(arr, mode="RGBA")
        out_p = os.path.join(OUT, dst)
        im.save(out_p, format="WEBP", quality=90, method=4)
    print(f"staged {len(ASSETS)} textures into {OUT}")


if __name__ == "__main__":
    main()

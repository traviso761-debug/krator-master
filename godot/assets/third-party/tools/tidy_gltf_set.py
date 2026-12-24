"""Tidy a set of glTF pieces that share one textures folder (as tools in Blender export them) into the library:
each material is OPAQUE or MASK by what its albedo's alpha really holds (BLEND is never kept: it sorts badly), its
emission is dropped (Krator lights its own windows and lamps), opaque albedo and metal-roughness maps become JPEG
(normals stay PNG, lossless), and only the maps the pieces use are copied.

    python -I tidy_gltf_set.py <src_dir with pieces/ and textures/> <dst_dir> [--mask-frac 0.002]

Run with python -I: the source is an export of untrusted data. Needs Pillow.
"""
import json
import os
import shutil
import sys

from PIL import Image


def main():
    src, dst = sys.argv[1], sys.argv[2]
    mask_frac = float(sys.argv[sys.argv.index("--mask-frac") + 1]) if "--mask-frac" in sys.argv else 0.002
    os.makedirs(os.path.join(dst, "pieces"), exist_ok=True)
    os.makedirs(os.path.join(dst, "textures"), exist_ok=True)
    tex_src = os.path.join(src, "textures")
    converted = {}
    mask_of = {}

    def has_cutout(path):
        if path not in mask_of:
            im = Image.open(path)
            if im.mode != "RGBA":
                mask_of[path] = False
            else:
                a = im.split()[3].resize((512, 512))
                h = a.histogram()
                mask_of[path] = sum(h[:128]) / (512 * 512) >= mask_frac
        return mask_of[path]

    def convert(name, role, keep_alpha):
        key = (name, role, keep_alpha)
        if key in converted:
            return converted[key]
        p = os.path.join(tex_src, name)
        base = os.path.splitext(name)[0].replace(".png", "").replace("-", "_")
        if role == "normal" or keep_alpha:
            out = base + ".png"
            im = Image.open(p)
            if not keep_alpha and im.mode == "RGBA":
                im = im.convert("RGB")
            im.save(os.path.join(dst, "textures", out), optimize=True)
        else:
            out = base + ".jpg"
            Image.open(p).convert("RGB").save(os.path.join(dst, "textures", out), quality=92, subsampling=0)
        converted[key] = out
        return out

    n = 0
    for g in sorted(os.listdir(os.path.join(src, "pieces"))):
        if g.endswith(".bin"):
            shutil.copyfile(os.path.join(src, "pieces", g), os.path.join(dst, "pieces", g))
            continue
        if not g.endswith(".gltf"):
            continue
        j = json.load(open(os.path.join(src, "pieces", g), encoding="utf-8"))
        imgs = j.get("images", [])
        texs = j.get("textures", [])
        uri_of_tex = lambda ti: imgs[texs[ti]["source"]]["uri"]
        roles = {}
        for m in j.get("materials", []):
            m.pop("emissiveTexture", None)
            m.pop("emissiveFactor", None)
            for ext in ("KHR_materials_emissive_strength",):
                m.get("extensions", {}).pop(ext, None)
            pbr = m.get("pbrMetallicRoughness", {})
            alb = pbr.get("baseColorTexture")
            cut = False
            if alb is not None:
                cut = has_cutout(os.path.normpath(os.path.join(src, "pieces", uri_of_tex(alb["index"]))))
                roles[texs[alb["index"]]["source"]] = ("albedo", cut)
            if cut:
                m["alphaMode"] = "MASK"
                m["alphaCutoff"] = 0.5
            else:
                m.pop("alphaMode", None)
                m.pop("alphaCutoff", None)
                m["doubleSided"] = False
            if "metallicRoughnessTexture" in pbr:
                roles[texs[pbr["metallicRoughnessTexture"]["index"]]["source"]] = ("mr", False)
            if "normalTexture" in m:
                roles[texs[m["normalTexture"]["index"]]["source"]] = ("normal", False)
            if "occlusionTexture" in m:
                roles[texs[m["occlusionTexture"]["index"]]["source"]] = ("mr", False)
        used = set()
        for ii, img in enumerate(imgs):
            if ii not in roles:
                continue
            role, cut = roles[ii]
            name = os.path.basename(img["uri"])
            img["uri"] = "../textures/" + convert(name, role, role == "albedo" and cut)
            img["mimeType"] = "image/png" if img["uri"].endswith(".png") else "image/jpeg"
            used.add(ii)
        # drop images and textures no material reads any more (the emission maps)
        keep_img = sorted(used)
        remap_img = {old: new for new, old in enumerate(keep_img)}
        j["images"] = [imgs[i] for i in keep_img]
        keep_tex = [ti for ti, t in enumerate(texs) if t["source"] in remap_img]
        remap_tex = {old: new for new, old in enumerate(keep_tex)}
        for t in texs:
            if t["source"] in remap_img:
                t["source"] = remap_img[t["source"]]
        j["textures"] = [texs[i] for i in keep_tex]

        def fix(o):
            if isinstance(o, dict):
                if "index" in o and set(o) <= {"index", "texCoord", "scale", "strength", "extensions"} and isinstance(o["index"], int):
                    o["index"] = remap_tex[o["index"]]
                for v in o.values():
                    fix(v)
            elif isinstance(o, list):
                for v in o:
                    fix(v)
        for m in j.get("materials", []):
            fix(m)
        if not j["images"]:
            j.pop("images")
            j.pop("textures")
            j.pop("samplers", None)
        json.dump(j, open(os.path.join(dst, "pieces", g), "w", encoding="utf-8", newline="\n"), indent=1)
        n += 1
    size = sum(os.path.getsize(os.path.join(dst, "textures", f)) for f in os.listdir(os.path.join(dst, "textures")))
    print(n, "pieces;", len(os.listdir(os.path.join(dst, "textures"))), "maps, %.0f MB" % (size / 1e6))
    print("cut-out materials:", sorted({os.path.basename(k) for k, v in mask_of.items() if v}))


if __name__ == "__main__":
    main()

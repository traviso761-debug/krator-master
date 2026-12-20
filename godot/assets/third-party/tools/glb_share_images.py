"""Move the images a set of GLBs embed out into one shared folder, each distinct image once, in place.

    python -I glb_share_images.py <pieces dir> <textures dir> [--quality 90]

A pack that bakes the same material maps into every GLB (Maya Sacred Metropolis, Aurelia Rome) carries each map many
times over. Here each embedded image is hashed; its first copy is written to <textures dir> (colour maps as JPEG at
--quality, normal maps and images with real transparency as PNG), and every GLB's image becomes a relative uri to it.
The bufferViews the images used are dropped and the rest renumbered (accessors, sparse accessors, images). Godot's
importer reads the uri relative to the GLB. Run with python -I: the GLBs are untrusted data. Needs Pillow.
"""
import hashlib
import io
import json
import os
import re
import struct
import sys

from PIL import Image


def read_glb(p):
    b = open(p, "rb").read()
    assert b[:4] == b"glTF"
    off, js, bin_ = 12, None, b""
    while off < len(b):
        n, t = struct.unpack("<II", b[off:off + 8])
        c = b[off + 8:off + 8 + n]
        if t == 0x4E4F534A:
            js = json.loads(c)
        elif t == 0x004E4942:
            bin_ = c
        off += 8 + n
    return js, bin_


def write_glb(p, js, bin_):
    j = json.dumps(js, separators=(",", ":")).encode()
    j += b" " * (-len(j) % 4)
    bin_ += b"\0" * (-len(bin_) % 4)
    with open(p, "wb") as f:
        f.write(b"glTF" + struct.pack("<II", 2, 12 + 8 + len(j) + 8 + len(bin_)))
        f.write(struct.pack("<II", len(j), 0x4E4F534A) + j)
        f.write(struct.pack("<II", len(bin_), 0x004E4942) + bin_)


def slug(s):
    return re.sub(r"[^A-Za-z0-9_.-]+", "_", s).strip("_.")[:60] or "img"


def main():
    pdir, tdir = sys.argv[1], sys.argv[2]
    q = int(sys.argv[sys.argv.index("--quality") + 1]) if "--quality" in sys.argv else 90
    os.makedirs(tdir, exist_ok=True)
    rel = os.path.relpath(tdir, pdir).replace(os.sep, "/")
    seen = {}          # content hash -> file name
    taken = set(os.listdir(tdir))
    before = after = 0
    for f in sorted(os.listdir(pdir)):
        if not f.lower().endswith(".glb"):
            continue
        p = os.path.join(pdir, f)
        before += os.path.getsize(p)
        js, bin_ = read_glb(p)
        normal_img = set()
        for m in js.get("materials", []):
            if "normalTexture" in m:
                normal_img.add(js["textures"][m["normalTexture"]["index"]]["source"])
        dropped = set()
        for i, im in enumerate(js.get("images", [])):
            if "bufferView" not in im:
                continue
            bv = js["bufferViews"][im["bufferView"]]
            s = bv.get("byteOffset", 0)
            raw = bin_[s:s + bv["byteLength"]]
            h = hashlib.sha1(raw).hexdigest()
            if h not in seen:
                pic = Image.open(io.BytesIO(raw))
                # a palette image keeps its transparency in info["transparency"], not in an alpha channel
                if pic.mode in ("P", "L", "RGB") and "transparency" in pic.info:
                    pic = pic.convert("RGBA")
                alpha = pic.mode in ("RGBA", "LA") and pic.getchannel("A").getextrema()[0] < 250
                png = i in normal_img or alpha
                base = slug(im.get("name") or os.path.splitext(f)[0] + "_%d" % i)
                name = base + (".png" if png else ".jpg")
                if name in taken:
                    name = "%s_%s%s" % (base, h[:8], ".png" if png else ".jpg")
                o = io.BytesIO()
                if png:
                    pic.save(o, "PNG", optimize=True)
                else:
                    pic.convert("RGB").save(o, "JPEG", quality=q)
                open(os.path.join(tdir, name), "wb").write(o.getvalue())
                taken.add(name)
                seen[h] = name
            dropped.add(im["bufferView"])
            del im["bufferView"]
            im.pop("mimeType", None)
            im["uri"] = rel + "/" + seen[h]
        remap, out, keep = {}, b"", []
        for i, bv in enumerate(js.get("bufferViews", [])):
            if i in dropped:
                continue
            s = bv.get("byteOffset", 0)
            data = bin_[s:s + bv["byteLength"]]
            out += b"\0" * (-len(out) % 4)
            bv["byteOffset"] = len(out)
            out += data
            remap[i] = len(keep)
            keep.append(bv)
        js["bufferViews"] = keep
        for a in js.get("accessors", []):
            if "bufferView" in a:
                a["bufferView"] = remap[a["bufferView"]]
            sp = a.get("sparse")
            if sp:
                sp["indices"]["bufferView"] = remap[sp["indices"]["bufferView"]]
                sp["values"]["bufferView"] = remap[sp["values"]["bufferView"]]
        if js.get("buffers"):
            js["buffers"][0]["byteLength"] = len(out) + (-len(out) % 4)
        write_glb(p, js, out)
        after += os.path.getsize(p)
    tex = sum(os.path.getsize(os.path.join(tdir, n)) for n in seen.values())
    print("GLBs %.1f MB -> %.1f MB, %d shared images %.1f MB" % (before / 1e6, after / 1e6, len(seen), tex / 1e6))


if __name__ == "__main__":
    main()

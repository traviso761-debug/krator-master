"""Copy GLBs, recompressing their embedded colour maps to JPEG (normal maps stay lossless PNG).

    python -I glb_jpeg.py <src dir> <dst dir> [--quality 90]

An image is a normal map when a material names it as one (normalTexture); every other image without real
transparency becomes JPEG. The binary chunk is rebuilt with each bufferView 4-byte aligned. One buffer per GLB.
Run with python -I: the GLBs are untrusted data. Needs Pillow.
"""
import io
import json
import os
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


def main():
    src, dst = sys.argv[1], sys.argv[2]
    q = int(sys.argv[sys.argv.index("--quality") + 1]) if "--quality" in sys.argv else 90
    os.makedirs(dst, exist_ok=True)
    before = after = 0
    for f in sorted(os.listdir(src)):
        if not f.lower().endswith(".glb"):
            continue
        js, bin_ = read_glb(os.path.join(src, f))
        normal_tex = {m["normalTexture"]["index"] for m in js.get("materials", []) if "normalTexture" in m}
        normal_img = {js["textures"][t]["source"] for t in normal_tex}
        repl = {}
        for i, im in enumerate(js.get("images", [])):
            if i in normal_img or "bufferView" not in im:
                continue
            bv = js["bufferViews"][im["bufferView"]]
            s = bv.get("byteOffset", 0)
            pic = Image.open(io.BytesIO(bin_[s:s + bv["byteLength"]]))
            if pic.mode in ("RGBA", "LA") and pic.getchannel("A").getextrema()[0] < 250:
                continue
            o = io.BytesIO()
            pic.convert("RGB").save(o, "JPEG", quality=q)
            repl[im["bufferView"]] = o.getvalue()
            im["mimeType"] = "image/jpeg"
        out = b""
        for i, bv in enumerate(js["bufferViews"]):
            data = repl.get(i)
            if data is None:
                s = bv.get("byteOffset", 0)
                data = bin_[s:s + bv["byteLength"]]
            out += b"\0" * (-len(out) % 4)
            bv["byteOffset"] = len(out)
            bv["byteLength"] = len(data)
            out += data
        js["buffers"][0]["byteLength"] = len(out) + (-len(out) % 4)
        write_glb(os.path.join(dst, f), js, out)
        before += os.path.getsize(os.path.join(src, f))
        after += os.path.getsize(os.path.join(dst, f))
    print("%.1f MB -> %.1f MB" % (before / 1e6, after / 1e6))


if __name__ == "__main__":
    main()

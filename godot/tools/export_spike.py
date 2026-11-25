#!/usr/bin/env python3
"""Export the Godot spike's test data from the built pages (GODOT-PLAN.md Phase 7, "The spike").

    python3 godot/tools/export_spike.py                 # every case
    python3 godot/tools/export_spike.py hyperjungle rift  # some
    python3 godot/tools/export_spike.py --list

Each case loads a built page headless (software GL, so a page takes one to five minutes), waits for
window._ready, calls the page's own exporter, and writes godot/data/<case>/. The cases are chosen to
cover the routes the plan names and to differ from each other:

  hyperjungle  krator-biome JSON (BIO.export), a 360 m tile round two hero hypertrees; DataTexture leaf atlases; LOD-chunked
               (one item per range; the importer splits each into cells: the export of 2026-10-16 had no LOD chunks)
  rift         krator-biome JSON, one tile; every mesh LOD-chunked; hooked materials (irid bark, far impostors)
  sedesert     krator-biome JSON, a 300 m tile round the pond, whose ground carries the page's core/terrain field (krator-field)
  girder       glTF (three's own GLTFExporter over a region) plus its material records (KMAT.table) and pack (tex/)
  iziz         krator-atmos JSON (ATMOS.export) for the whole city, plus a glTF region of the city round it
  yuni         KRATOR_EXPORT records (fixtures, core/tags records, one building's interior): ids, tags, nav, no meshes at all

The biome tiles carry their own ground (BIO.export's `ground`, since 2026-10-05). Girder and Iziz also write
terrain.json: the page's ground height sampled on a grid (krator-heightfield, a spike-only stand-in for the
core/terrain bake that Phase 2 plans), since their exports carry no ground of their own.

Needs: pip install playwright (the cloud containers ship Chromium in /opt/pw-browsers).
"""
import argparse, asyncio, base64, functools, glob, http.server, json, os, shutil, socketserver, struct, sys, threading, time

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(HERE)
REPO = os.path.dirname(GODOT)
DATA = os.path.join(GODOT, "data")
THREE = os.path.join(REPO, "kits", "ancients", "three.min.js")
INJECT = [os.path.join(HERE, "vendor", "GLTFExporter.r128.js"), os.path.join(HERE, "spike_export.js")]
STAGE = os.path.join(REPO, "core", "biome", "44-core-stage.js")   # KSTAGE, for pages that do not list it
HOOK = os.path.join(HERE, "stage_hook.js")                         # what the page renders, for the stage's sky
GL_ARGS = ["--use-gl=swiftshader", "--enable-webgl", "--ignore-gpu-blocklist"]

# the page's ground height, sampled on a grid: [x0, z0, x1, z1], step in metres, the JS expression for h(x, z)
HEIGHT_JS = """([box, step, fn]) => { const h = eval(fn); const nx = Math.floor((box[2]-box[0])/step)+1, nz = Math.floor((box[3]-box[1])/step)+1;
  const a = new Float32Array(nx*nz); for (let j=0;j<nz;j++) for (let i=0;i<nx;i++) a[j*nx+i] = h(box[0]+i*step, box[1]+j*step);
  const u = new Uint8Array(a.buffer); let s=''; for (let i=0;i<u.length;i+=0x8000) s += String.fromCharCode.apply(null, u.subarray(i,i+0x8000));
  return {format:'krator-heightfield', version:0, note:'spike only: sampled from the page, row-major, z rows of x; stands in for the core/terrain bake',
          x0:box[0], z0:box[1], step, nx, nz, heights:{type:'Float32Array', n:a.length, b64:btoa(s)}}; }"""

CASES = {
    "hyperjungle": dict(page="biomes/hyperjungle/dist/hyperjungle.html", kind="biome",
                        box=[-750, -450, -390, -90]),   # a ghostwood (-633, -178) and a gate baobab (-506, -355) hero, saplings of all six species (was [12, -897, 312, -597]: one prism gum)
    "rift": dict(page="biomes/rift/dist/rift.html", kind="biome",
                 box=[-450, 150, -150, 450]),
    # the first page on a core/terrain field (2026-10-08): its export's ground carries the baked heightmap (`field`)
    "sedesert": dict(page="biomes/sedesert/dist/sedesert.html", kind="biome",
                     box=[80, 490, 380, 790]),   # centred on the rain-shadow pond (230, 640): water, its hollow, the oasis
    "girder": dict(page="settlements/girder/girder.html", kind="gltf",
                   box=[-30, -30, 30, 30], height="(x,z)=>_api.terrainH(x,z)", step=1,
                   kmat="girder", tex="settlements/girder/tex",   # the material library pilot: records and its pack
                   lamps="b => _api.lamps(b)", lamp_margin=20),   # its flames and halos as data (lamps.json)
    "iziz": dict(page="settlements/iziz/dist/iziz.html", kind="atmos",
                 box=[-80, -80, 80, 80], height="(x,z)=>terrainH(x,z)", step=2,
                 hbox=[-440, -620, 620, 450], hstep=4),
    "yuni": dict(page="settlements/yuni/yuni.html", kind="records", building="bld_00005"),
    # Qiblai's electric light (2026-11-16): a 260 m reach of the south avenue inside the south gate, its poles, wires and
    # street lamps (krator-lamps from _api.lamps: the bulbs, warm, 24 m), for the lighting test (godot/tests/qiblai)
    "qiblai": dict(page="settlements/qiblai/dist/qiblai.html", kind="gltf",
                   box=[-40, 530, 40, 790], height="(x,z)=>terrainH(x,z)", step=2,
                   lamps="b => _api.lamps(b)", lamp_margin=10,
                   # the lit houses nearest the reach's middle (up to 14: the region stays near the others' size), their
                   # interiors placed, so their room bulbs join the lamps (kind "bulb"); the great rooms in the box too
                   prep="""b => { const S = QC_LIX, cx = (b[0] + b[2]) / 2, cz = (b[1] + b[3]) / 2;
                     const C = S.lots.filter(L => L.x > b[0] - 15 && L.x < b[2] + 15 && L.z > b[1] - 15 && L.z < b[3] + 15)
                       .sort((p, q) => Math.hypot(p.x - cx, p.z - cz) - Math.hypot(q.x - cx, q.z - cz));
                     let n = 0; for (const L of C) { if (n >= 14) break; const T = S.buildType(S.types[L.tk]);
                       if (T && T.bulbs && T.bulbs.length && !L.G) { S.place(L); n++; } }
                     for (const R of QC_IX.rooms) if (R.x > b[0] && R.x < b[2] && R.z > b[1] && R.z < b[3]) QC_IX.build(R);
                     return n + ' lit lots placed, ' + QC_BULBS.length + ' bulbs'; }"""),
}


def chromium():
    for k in ("KRATOR_CHROME", "PW_CHROME", "CHROMIUM"):
        if os.environ.get(k):
            return os.environ[k]
    c = sorted(glob.glob("/opt/pw-browsers/chromium-*/chrome-linux/chrome"))
    return c[-1] if c else None


def unpack(t):
    code = {"Float32Array": "f", "Uint16Array": "H", "Uint32Array": "I"}[t["type"]]
    raw = base64.b64decode(t["b64"])
    return list(struct.unpack("<%d%s" % (t["n"], code), raw)), code


def pack(vals, code, type_name):
    raw = struct.pack("<%d%s" % (len(vals), code), *vals)
    return {"type": type_name, "n": len(vals), "b64": base64.b64encode(raw).decode()}


def compact_buckets(exp):
    """A tile's bucket keeps the build's whole vertex list (biomes/GODOT.md). Drop the vertices its triangles
    do not use, so the file holds the tile and not the build. The importer copes either way."""
    for b in exp["buckets"]:
        g = b["geometry"]
        idx, _ = unpack(g["index"])
        used = sorted(set(idx))
        remap = {v: i for i, v in enumerate(used)}
        nv = unpack(g["position"])[0].__len__() // 3
        for k in ("position", "normal", "uv", "color"):
            if k not in g:
                continue
            vals, code = unpack(g[k])
            size = len(vals) // nv
            out = []
            for v in used:
                out.extend(vals[v * size:(v + 1) * size])
            g[k] = pack(out, code, g[k]["type"])
        new = [remap[v] for v in idx]
        big = len(used) > 65535
        g["index"] = pack(new, "I" if big else "H", "Uint32Array" if big else "Uint16Array")
    return exp


def write_json(path, obj):
    with open(path, "w") as f:
        json.dump(obj, f, separators=(",", ":"))
    return os.path.getsize(path)


async def run_case(browser, port, name, c, log):
    from playwright.async_api import TimeoutError as PWTimeout  # noqa
    out = os.path.join(DATA, name)
    os.makedirs(out, exist_ok=True)
    pg = await browser.new_page(viewport={"width": 960, "height": 600})
    errs = []
    pg.on("pageerror", lambda e: errs.append(str(e)))
    await pg.route("**/three.min.js", lambda r: asyncio.ensure_future(r.fulfill(path=THREE, content_type="application/javascript")))
    await pg.add_init_script(open(HOOK).read())
    t0 = time.time()
    await pg.goto(f"http://127.0.0.1:{port}/{c['page']}", timeout=900000)
    await pg.wait_for_function("window._ready===true", timeout=900000)
    log(f"{name}: built in {time.time() - t0:.0f} s ({len(errs)} page errors)")
    for f in INJECT:
        await pg.add_script_tag(path=f)
    if not await pg.evaluate("typeof KSTAGE !== 'undefined'"):
        await pg.add_script_tag(path=STAGE)
    await pg.wait_for_timeout(1500)   # a few frames, so the hook has seen what the page renders
    if c.get("prep"):   # what the page builds on demand, built now so the region holds it (Qiblai: the interiors in the box)
        log(f"{name}: prep {await pg.evaluate(c['prep'], c['box'])}")
    files = {}
    if c["kind"] == "biome":
        exp = await pg.evaluate("box => BIO.export({box})", c["box"])   # with the stage (43-core-export-host.js wraps it)
        exp = compact_buckets(exp)
        files["biome.json"] = write_json(os.path.join(out, "biome.json"), exp)
        log(f"{name}: {exp['stats']}")
    elif c["kind"] == "gltf" or c["kind"] == "atmos":
        if c["kind"] == "atmos":
            files["atmos.json"] = write_json(os.path.join(out, "atmos.json"), await pg.evaluate("ATMOS.export({stage: false})"))
        # the stage (KSTAGE): light, fog, tonemapping, the sky from above the region, and the ground's look on the same
        # grid as terrain.json, so the importer can texture the sampled ground. The panorama starts at the glTF region's
        # edge, not the terrain's (Iziz's terrain box is far wider than its region): what the region leaves out, the
        # city beyond it, is in the sky; nearer terrain the panorama repeats lies under Godot's own heightfield
        hb, hs = c.get("hbox", c["box"]), c.get("hstep", c["step"])
        st = await pg.evaluate("""([box, region, step, fn]) => { const h = eval(fn), cx = (region[0] + region[2]) / 2, cz = (region[1] + region[3]) / 2;
            const skyNear = Math.min(region[2] - region[0], region[3] - region[1]) / 2;
            return KSTAGE.capture({ at: [cx, h(cx, cz) + 40, cz], sky: 1024, skyNear, box, step, ground: h }); }""", [hb, c["box"], hs, c["height"]])
        files["stage.json"] = write_json(os.path.join(out, "stage.json"), st)
        g = await pg.evaluate("([box, name]) => KSPIKE.gltf(box, {name})", [c["box"], name])
        with open(os.path.join(out, "region.glb"), "wb") as f:
            f.write(base64.b64decode(g["b64"]))
        files["region.glb"] = g["bytes"]
        write_json(os.path.join(out, "region.dropped.json"), {"box": c["box"], "stats": g["stats"], "dropped": g["dropped"]})
        if c.get("lamps"):   # the page's lamps (halos and flames its own shaders light): krator-lamps, krator/lamps_import.gd
            m = c.get("lamp_margin", 0)
            lb = [c["box"][0] - m, c["box"][1] - m, c["box"][2] + m, c["box"][3] + m]
            files["lamps.json"] = write_json(os.path.join(out, "lamps.json"), await pg.evaluate(c["lamps"], lb))
        if c.get("kmat"):   # the material records (KMAT.table) and the pack the Godot side rebuilds library surfaces from
            files["materials.json"] = write_json(os.path.join(out, "materials.json"), await pg.evaluate("b => KMAT.table(b)", c["kmat"]))
        if c.get("tex"):
            dst = os.path.join(out, "tex")
            shutil.rmtree(dst, ignore_errors=True)
            shutil.copytree(os.path.join(REPO, c["tex"]), dst)
            files["tex/"] = sum(os.path.getsize(os.path.join(dst, f)) for f in os.listdir(dst))
        log(f"{name}: glb {g['stats']} dropped {g['dropped']}")
    elif c["kind"] == "records":
        files["fixtures.json"] = write_json(os.path.join(out, "fixtures.json"), await pg.evaluate("KRATOR_EXPORT.fixtures()"))
        # the core/tags registry (core/tags/README.md): the record every node carries as its "krator" metadata
        files["tags.json"] = write_json(os.path.join(out, "tags.json"), await pg.evaluate("KRATOR_EXPORT.tags()"))
        files["building.json"] = write_json(os.path.join(out, "building.json"),
                                            await pg.evaluate("id => KRATOR_EXPORT.building(id)", c["building"]))
    if c["kind"] != "records" and await pg.evaluate("typeof KTAGS !== 'undefined' && !!KTAGS.page"):
        # the page's core/tags registry (core/tags/README.md): every record the page placed, as data beside the region
        files["tags.json"] = write_json(os.path.join(out, "tags.json"), await pg.evaluate("KTAGS.page.export()"))
    if c.get("height"):
        hb = c.get("hbox", c.get("box"))
        hf = await pg.evaluate(HEIGHT_JS, [hb, c.get("hstep", c["step"]), c["height"]])
        files["terrain.json"] = write_json(os.path.join(out, "terrain.json"), hf)
    meta = {"case": name, "page": c["page"], "kind": c["kind"], "box": c.get("box"), "files": files,
            "page_errors": errs[:20], "exported": time.strftime("%Y-%m-%d")}
    write_json(os.path.join(out, "meta.json"), meta)
    await pg.close()
    log(f"{name}: " + ", ".join(f"{k} {v / 1e6:.1f} MB" for k, v in files.items()))


async def main(names):
    from playwright.async_api import async_playwright

    class Quiet(http.server.SimpleHTTPRequestHandler):
        def log_message(self, *a):
            pass
    srv = socketserver.ThreadingTCPServer(("127.0.0.1", 0), functools.partial(Quiet, directory=REPO))
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    port = srv.server_address[1]
    log = lambda s: print(s, flush=True)
    async with async_playwright() as p:
        exe = chromium()
        browser = await p.chromium.launch(executable_path=exe, args=GL_ARGS) if exe else await p.chromium.launch(args=GL_ARGS)
        # one page at a time: two software-GL builds at once starve each other
        for n in names:
            try:
                await run_case(browser, port, n, CASES[n], log)
            except Exception as e:
                log(f"{n}: FAILED {str(e).splitlines()[0]}")
        await browser.close()
    srv.shutdown()


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("cases", nargs="*")
    ap.add_argument("--list", action="store_true")
    a = ap.parse_args()
    if a.list:
        for k, v in CASES.items():
            print(f"{k:12} {v['kind']:8} {v['page']}")
        sys.exit(0)
    bad = [n for n in a.cases if n not in CASES]
    if bad:
        sys.exit(f"unknown case(s) {bad}; --list shows them")
    asyncio.run(main(a.cases or list(CASES)))

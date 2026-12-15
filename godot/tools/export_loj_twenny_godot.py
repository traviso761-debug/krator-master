#!/usr/bin/env python3
"""Export Loj Twenny's hold (settlements/loj-twenny/dist/loj-twenny.html) for the Godot-native scene (res://loj_twenny.tscn).

The page is the one source: its plan (LT.plan(): the sites, the ways, the nav graph of KCITY.cavern), the rock it carves
(LTC: one KCAVERN, baked in the format krator/kcavern.gd reads), the walk floors (KWALK), the lamps (the ways' records and
the defs' KCAVELIGHT records), the furniture TG.tg.draw lays (the catalog's Tungang pieces, by key and transform) and the
station drawn by the Line's own code (biomes/line/stations: lining, platforms, mezzanines, stairs, bridges, doors, the
shaft's cage) as a GLB through KSPIKE.gltf. The Tungang defs themselves are not exported: Godot draws them from the kit
pack (data/kits/tungang.glb).

  python godot/tools/export_loj_twenny_godot.py [--probe]
writes godot/data/loj_twenny/{hold.json, rock.json, rock.bin, station.glb}.
"""
import asyncio
import base64
import json
import os
import struct
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, os.path.join(REPO, "tools"))
OUT_DIR = os.path.join(REPO, "godot", "data", "loj_twenny")
PAGE = os.path.join(REPO, "settlements", "loj-twenny", "dist", "loj-twenny.html")
SPIKE_INJECT = [os.path.join(REPO, "godot", "tools", "vendor", "GLTFExporter.r128.js"),
                os.path.join(REPO, "godot", "tools", "spike_export.js")]

PROBE_JS = r"""async () => {
  const kids = scene.children.map(o => { let n = 0; o.traverse(m => { if (m.isMesh) n++; }); return [o.name || o.type, n, o.type]; });
  const d0 = LT_HOLD.draws[0];
  const out = { kids, drawKeys: Object.keys(d0), recs0: LT_HOLD.recs.slice(0, 3), lights0: LT_HOLD.lights.slice(0, 3), nrecs: LT_HOLD.recs.length,
    nlights: LT_HOLD.lights.length, furniture: LT_HOLD.furniture, lamps0: LT_LAMPS.slice(0, 2), nlamps: LT_LAMPS.length,
    walkKeys: Object.keys(KWALK), cavKeys: Object.keys(CAVE_C), kcl: Object.keys(KCAVELIGHT), lineKeys: Object.keys(LINE) };
  const tags = KTAGS.page.all ? KTAGS.page.all() : null;
  if (tags) { const by = {}; for (const t of tags) by[t['class']] = (by[t['class']] || 0) + 1; out.tagClasses = by; out.tag0 = tags.find(t => t['class'] === 'furniture'); }
  const g = d0.group; const names = {}; g.traverse(m => { if (m.isMesh || m.isInstancedMesh) { const k = (m.name || '?').slice(0, 40); names[k] = (names[k] || 0) + 1; } });
  out.d0names = Object.entries(names).slice(0, 60);
  return out;
}"""


async def evaluate_big_async(pg, js, arg=None, chunk=4 << 20):
    n = await pg.evaluate(
        "async ([js, arg]) => { const f = (0, eval)(js); const r = await f(arg); window.__kbig = JSON.stringify(r); return window.__kbig.length; }",
        [js, arg])
    parts = []
    for i in range(0, n, chunk):
        parts.append(await pg.evaluate("([i, k]) => window.__kbig.slice(i, i + k)", [i, chunk]))
    await pg.evaluate("() => { window.__kbig = null; }")
    return json.loads("".join(parts))


async def amain(probe):
    import harness as H
    from playwright.async_api import async_playwright
    t0 = time.time()
    gl_args = ["--use-gl=swiftshader", "--enable-webgl", "--ignore-gpu-blocklist"]
    async with async_playwright() as p:
        browser = await H.launch_chromium(p, args=gl_args)
        with H.serve(REPO) as port:
            pg, errs, ready = await H.open_page(browser, PAGE, port, size="960x600", root=REPO)
            if not ready:
                raise RuntimeError(f"page never ready: errs={errs[:3]}")
            await pg.evaluate("() => { window.requestAnimationFrame = () => 0; }")
            if probe:
                r = await evaluate_big_async(pg, PROBE_JS)
                print(json.dumps(r, indent=1))
                return
            for f in SPIKE_INJECT:
                await pg.add_script_tag(path=f)
            res = await evaluate_big_async(pg, EXPORT_JS)
            await pg.close()
        await browser.close()
    write(res, errs, t0)


EXPORT_JS = r"""async () => {
  const r2 = v => Math.round(v * 1000) / 1000;
  const H = LT.plan(), N = KCITY.cavern.nav(H);
  const out = { format: 'krator-loj-twenny-hold', version: 1, ST: LT.ST, DECKS: LT.DECKS, site: LT.site };
  /* the sites as the page drew them (TG.tg.draw's records: the def, the front's foot and turn, its doors, its furniture) */
  const recById = {}; for (const r of LT_HOLD.recs) recById[r.id] = r;
  out.sites = H.sites.filter(s => s.state !== 'removed').map(s => { const r = recById[s.id] || {};
    return { id: s.id, key: s.key, x: r2(s.x), y: r2(s.y), z: r2(s.z), ry: r2(s.ry || 0), w: s.w, d: s.d, h: s.h, state: s.state, deck: s.deck == null ? 0 : s.deck,
      district: s.district || null, num: s.num == null ? null : s.num, way: s.way || null, wealth: s.wealth == null ? null : r2(s.wealth),
      doors: (r.doors || []).map(d => ({ x: r2(d.wx), y: r2(d.wy), z: r2(d.wz), yaw: r2(d.yaw), w: d.w, h: d.h })),
      bbox: r.bbox || null, plan: (TG.tg.planOf ? TG.tg.planOf(s) : []),
      furniture: (r.furniture || []).map(f => ({ key: f.key, x: r2(f.x), y: r2(f.y), z: r2(f.z), ry: r2(f.ry || 0), s: f.s == null ? 1 : f.s })) }; });
  out.ways = H.ways.map(w => ({ id: w.id, kind: w.kind, pts: w.pts.map(p => p.map(r2)), w: w.w, h: w.h, deck: w.deck == null ? null : w.deck, band: w.band || null,
    district: w.district || null, prim: w.prim || null }));
  out.nav = { nodes: N.nodes.map(n => ({ id: n.id, x: r2(n.x), y: r2(n.y), z: r2(n.z), deck: n.deck == null ? null : n.deck })),
    edges: N.edges.map(e => ({ a: e.a, b: e.b, kind: e.kind || null, len: e.len == null ? null : r2(e.len), way: e.way || null })) };
  out.lamps = LT_LAMPS.map(l => ({ id: l.id, kind: l.kind, x: r2(l.x), y: r2(l.y), z: r2(l.z), deck: l.deck }));
  out.lights = KCAVELIGHT.all().map(l => ({ id: l.id, kind: l.kind, x: r2(l.x), y: r2(l.y), z: r2(l.z), colour: l.colour, range: l.range, intensity: l.intensity, owner: l.owner || null }));
  out.kinds = {}; for (const k in KCAVELIGHT.KINDS) out.kinds[k] = KCAVELIGHT.KINDS[k];
  out.walk = KWALK.export ? KWALK.export() : null;
  out.wall = LTS.WALL;
  /* the vehicles: each drawn vehicle group, its name and pose (the kept train, the train running through, the trolley, the shuttle) */
  out.vehicles = [];
  scene.children.forEach((o, i) => { if (!/^vehicle:|branch shuttle/.test(o.name || '')) return;
    const p = new THREE.Vector3(); o.getWorldPosition(p);
    out.vehicles.push({ i, name: o.name, x: r2(p.x), y: r2(p.y), z: r2(p.z), ry: r2(o.rotation.y) });
    o.traverse(m => { if (m.isMesh) m.name = 'veh' + i + '__' + (m.name || 'part'); }); });
  /* the rock: the chunks the page draws (LTC.chunksOut), baked as krator/kcavern.gd reads them */
  const keep = new Set(LTC.chunksOut(CAVE_C)), meshes = CAVE_C.meshAll().filter(m => keep.has(m.key));
  const b64 = a => { const u = new Uint8Array(a.buffer, a.byteOffset, a.byteLength); let s = ''; for (let i = 0; i < u.length; i += 0x8000) s += String.fromCharCode.apply(null, u.subarray(i, i + 0x8000)); return btoa(s); };
  out.rock = meshes.map(m => { const nv = m.pos.length / 3, col = new Float32Array(nv * 4);
    for (let i = 0; i < nv; i++) { col[i * 4] = m.occ[i]; col[i * 4 + 1] = m.ground[i] ? 1 : 0; col[i * 4 + 2] = m.hue[i]; col[i * 4 + 3] = (m.mat[i] || 0) / 8; }
    return { key: m.key, nv, ni: m.idx.length, pos: b64(new Float32Array(m.pos)), nrm: b64(new Float32Array(m.nrm)), col: b64(col), w: b64(new Float32Array(m.w)), idx: b64(new Int32Array(m.idx)) }; });
  out.rockExport = CAVE_C.export();
  out.rockChunks = { drawn: keep.size, all: LTC.chunksAll, cell: LTC.cell, chunk: LTC.chunk };
  /* the GLBs: the station (the Line's lining, way, works; the hold's ways' bands and lamp housings) and the vehicles */
  const vis = new Map(); scene.children.forEach(o => vis.set(o, o.visible));
  const only = re => scene.children.forEach(o => { o.visible = re.test(o.name || o.type); });
  const box = [-400, -400, 600, 1200];
  only(/^(the lining and the way|the way's details|the station's works|the hold's ways)/);
  out.stationGlb = await KSPIKE.gltf(box, { name: 'lt_station', maxTextureSize: 1024 });
  only(/^vehicle:|branch shuttle/);
  out.vehiclesGlb = await KSPIKE.gltf(box, { name: 'lt_vehicles', maxTextureSize: 1024, instancing: false });
  scene.children.forEach(o => { o.visible = vis.get(o); });
  return out;
}"""


def write(res, errs, t0):
    os.makedirs(OUT_DIR, exist_ok=True)
    for key, fn in (("stationGlb", "station.glb"), ("vehiclesGlb", "vehicles.glb")):
        g = res.pop(key)
        with open(os.path.join(OUT_DIR, fn), "wb") as f:
            f.write(base64.b64decode(g["b64"]))
        res[key.replace("Glb", "_glb")] = {"file": fn, "bytes": g["bytes"], "stats": g["stats"], "dropped": g["dropped"]}
    meta, bufs, off = [], [], 0
    for m in res.pop("rock"):
        parts = [base64.b64decode(m[k]) for k in ("pos", "nrm", "col", "w", "idx")]
        meta.append({"key": m["key"], "nv": m["nv"], "ni": m["ni"], "byte_offset": off})
        bufs.extend(parts)
        off += sum(len(b) for b in parts)
    with open(os.path.join(OUT_DIR, "rock.bin"), "wb") as f:
        f.write(b"".join(bufs))
    rock = {"format": "krator-cavern-baked", "version": 1, "bin_file": "rock.bin", "datum_shift_m": 0.0, "chunks": meta,
            "export": res.pop("rockExport"), "works": {"top_lamps": []}, "drawn": res.pop("rockChunks")}
    with open(os.path.join(OUT_DIR, "rock.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(rock, f, separators=(",", ":"))
        f.write("\n")
    res["page_errors"] = errs[:10]
    with open(os.path.join(OUT_DIR, "hold.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(res, f, indent=1)
        f.write("\n")
    print("exported: %d sites, %d ways, %d nav nodes, %d lamps, %d lights, %d furniture, %d rock chunks (%.1f MB), station %s, vehicles %s, %d page errors, %.0f s" % (
        len(res["sites"]), len(res["ways"]), len(res["nav"]["nodes"]), len(res["lamps"]), len(res["lights"]),
        sum(len(s["furniture"]) for s in res["sites"]), len(meta), off / 1e6, res["station_glb"]["stats"], res["vehicles_glb"]["stats"], len(errs), time.time() - t0))


if __name__ == "__main__":
    asyncio.run(amain("--probe" in sys.argv))

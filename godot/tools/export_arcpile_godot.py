#!/usr/bin/env python3
"""Export the ruined West Rift 'The Pile' arcology (`kits/ancients/targets/arcpile/`, decay=1, AP_SITE[1])
into `godot/data/west-rift-arcologies/{arcpile.glb, arcpile_site.json, tex/}` for `res://the_pile.tscn`.

Follows the exact `KSPIKE.gltf` + `kits/ancients/tex/pack.json` pipeline used by
`openworld/catch-bowl/tools/export_assets_godot.py`.
"""
import asyncio
import base64
import json
import os
import shutil
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, os.path.join(REPO, "tools"))

OUT_DIR = os.path.join(REPO, "godot", "data", "west-rift-arcologies")
SPIKE_INJECT = [
    os.path.join(REPO, "godot", "tools", "vendor", "GLTFExporter.r128.js"),
    os.path.join(REPO, "godot", "tools", "spike_export.js"),
]

NO_RENDER_INIT_JS = r"""
(() => {
  const wrapWR = (fn) => {
    if (typeof fn !== 'function' || fn._wrappedNoRender) return fn;
    const W = function(...args) {
      const inst = new fn(...args);
      inst.render = function() {};
      inst.compile = function() {};
      return inst;
    };
    W.prototype = fn.prototype;
    W._wrappedNoRender = true;
    return W;
  };
  let _T = undefined;
  Object.defineProperty(window, 'THREE', {
    configurable: true,
    get() { return _T; },
    set(v) {
      _T = v;
      if (v && typeof v === 'object') {
        let _WR = wrapWR(v.WebGLRenderer);
        Object.defineProperty(v, 'WebGLRenderer', {
          configurable: true,
          enumerable: true,
          get() { return _WR; },
          set(fn) { _WR = wrapWR(fn); }
        });
      }
    }
  });
})();
"""

PREP_ARCPILE_JS = r"""async ([sx, sz, half]) => {
  scene.updateMatrixWorld(true);
  scene.traverse(o => {
    if (!o || !o.isMesh) return;
    const nm = (o.name || '') + ' ' + ((o.parent && o.parent.name) || '');
    if (o.userData && o.userData.probeSkip) { o.visible = false; return; }
    if (/\b(sky|giant|groundM|ix_)\b/i.test(nm)) { o.visible = false; return; }
    const m = Array.isArray(o.material) ? o.material[0] : o.material;
    if (m && (m.isShaderMaterial || m.isRawShaderMaterial)) { o.visible = false; return; }
    if (!o.isInstancedMesh && o.geometry) {
      if (!o.geometry.boundingBox) o.geometry.computeBoundingBox();
      const bb = o.geometry.boundingBox.clone().applyMatrix4(o.matrixWorld);
      const wx = bb.max.x - bb.min.x, wz = bb.max.z - bb.min.z, wy = bb.max.y - bb.min.y;
      if ((wx > 2500 || wz > 2500) && wy < 5.0) { o.visible = false; return; }
    }
  });

  // Extract deterministic AP_SITE[1] + standing block boxes (local to ruined Pile center sx=1500, sz=0)
  const P = ARCPILE.plan({ seed: 9690 });
  const RU = ARCPILE.ruin(P);
  const gone = new Set(RU.gone);
  const crashed = new Set(RU.crashed.map(c => c.id));
  const S1 = AP_SITE[1];
  const blocks = P.blocks.filter(b => !gone.has(b.id) && !crashed.has(b.id)).map(b => {
    const r = ARCPILE.ruinRect(b, RU);
    return {
      id: b.id,
      k: b.k,
      crown: !!b.crown,
      gate: !!b.gate,
      rect: [+r[0].toFixed(2), +r[1].toFixed(2), +r[2].toFixed(2), +r[3].toFixed(2)],
      y0: +b.y0.toFixed(2),
      y1: +b.y1.toFixed(2),
    };
  });

  const siteMeta = {
    format: 'krator-arcpile-site',
    version: 1,
    seed: 9690,
    decay: 1,
    TS: +S1.TS.toFixed(3),
    NT: S1.NT,
    NECK: S1.NECK,
    YN: +S1.YN.toFixed(2),
    H: +S1.H.toFixed(2),
    half_base: +ARCPILE.half(0).toFixed(2),
    half_neck: +ARCPILE.half(S1.NECK).toFixed(2),
    corner: S1.corner,
    cap: S1.cap,
    gate: S1.gate,
    cores: S1.cores,
    stairs: S1.stairs,
    bridges: S1.bridges,
    fallen: RU.fallen.map(f => ({ x: +f.x.toFixed(2), z: +f.z.toFixed(2), w: +f.w.toFixed(2), len: +f.len.toFixed(2), t: +f.t.toFixed(2), yaw: +f.yaw.toFixed(4) })),
    roofs: S1.roofs,
    blocks,
  };

  scene.position.set(-sx, 0, -sz);
  scene.updateMatrix();
  scene.updateMatrixWorld(true);
  const box = [-half, -half, half, half];
  const gltf = await KSPIKE.gltf(box, { name: 'arcpile', maxTextureSize: 1024 });
  return { gltf, siteMeta };
}"""


async def evaluate_big_async(pg, js, arg, chunk=4 << 20):
    n = await pg.evaluate(
        "async ([js, arg]) => { const f = (0, eval)(js); const r = await f(arg); window.__kbig = JSON.stringify(r); return window.__kbig.length; }",
        [js, arg],
    )
    parts = []
    for i in range(0, n, chunk):
        parts.append(await pg.evaluate("([i, k]) => window.__kbig.slice(i, i + k)", [i, chunk]))
    await pg.evaluate("() => { window.__kbig = null; }")
    return json.loads("".join(parts))


async def amain():
    import harness as H
    from playwright.async_api import async_playwright

    t0 = time.time()
    page_rel = "kits/ancients/dist/arcpile.html"
    page_abs = os.path.join(REPO, page_rel)
    if not os.path.isfile(page_abs) or os.path.getsize(page_abs) < 1000:
        subprocess.run([sys.executable, os.path.join(REPO, "kits", "ancients", "build.py"), "--target", "arcpile"], check=True)

    shutil.rmtree(OUT_DIR, ignore_errors=True)
    os.makedirs(OUT_DIR, exist_ok=True)
    init_file = os.path.join(OUT_DIR, "_norender.js")
    with open(init_file, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(NO_RENDER_INIT_JS)

    gl_args = ["--use-gl=swiftshader", "--enable-webgl", "--ignore-gpu-blocklist"]
    async with async_playwright() as p:
        browser = await H.launch_chromium(p, args=gl_args)
        with H.serve(REPO) as port:
            pg, errs, ready = await H.open_page(browser, page_abs, port, size="960x600", root=REPO, init=[init_file])
            if not ready:
                raise RuntimeError(f"arcpile page never ready: errs={errs[:3]}")
            await pg.wait_for_function("!window._texPending", timeout=180000)
            await pg.evaluate("() => { window.requestAnimationFrame = () => 0; }")
            for f in SPIKE_INJECT:
                await pg.add_script_tag(path=f)
            res = await evaluate_big_async(pg, PREP_ARCPILE_JS, [1500.0, 0.0, 1180.0])
            await pg.close()
        await browser.close()

    if os.path.exists(init_file):
        os.remove(init_file)

    g = res["gltf"]
    site_meta = res["siteMeta"]
    raw = base64.b64decode(g["b64"])
    glb_path = os.path.join(OUT_DIR, "arcpile.glb")
    with open(glb_path, "wb") as f:
        f.write(raw)

    jl = int.from_bytes(raw[12:16], "little")
    gjson = json.loads(raw[20 : 20 + jl].decode("utf-8"))
    used_libs = set()
    for mat in gjson.get("materials", []):
        ex = mat.get("extras", {})
        if isinstance(ex, dict) and ex.get("lib"):
            used_libs.add(ex["lib"])

    sys.path.insert(0, os.path.join(REPO, "tools", "textures"))
    import pack as tpack

    src_cfg = json.load(open(os.path.join(REPO, "kits", "ancients", "materials.json"), encoding="utf-8"))
    size = int(src_cfg.get("size", 512))
    dst_tex = os.path.join(OUT_DIR, "tex")
    os.makedirs(dst_tex, exist_ok=True)
    kept_fams = {}
    for fam in sorted(src_cfg.get("families", {})):
        fc = src_cfg["families"][fam]
        if fc.get("lib") in used_libs:
            entry, files = tpack.process(fam, fc, size, pack_format=2, normal_enc="oct8")
            kept_fams[fam] = entry
            for fn, data in files.items():
                with open(os.path.join(dst_tex, fn), "wb") as wf:
                    wf.write(data)
    pj_out = {
        "what": "generated by tools/textures/pack.py (packFormat 2 oct8) for west-rift-arcologies; do not edit",
        "build": src_cfg["build"],
        "size": size,
        "packVersion": 2,
        "normalEncoding": "oct8",
        "families": kept_fams,
    }
    with open(os.path.join(dst_tex, "pack.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(pj_out, f, indent=1, sort_keys=True)
        f.write("\n")

    site_meta["glb"] = "arcpile.glb"
    site_meta["bytes"] = len(raw)
    site_meta["stats"] = g["stats"]
    site_meta["tex_families"] = len(kept_fams)
    with open(os.path.join(OUT_DIR, "arcpile_site.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(site_meta, f, indent=2)
        f.write("\n")

    print(
        f"Exported arcpile.glb ({len(raw) / 1e6:.2f} MB, stats={g['stats']}, "
        f"{len(site_meta['blocks'])} standing blocks, {len(site_meta['roofs'])} roofs, "
        f"{len(kept_fams)} tex families) in {time.time() - t0:.1f}s ({len(errs)} page errs)"
    )


if __name__ == "__main__":
    asyncio.run(amain())

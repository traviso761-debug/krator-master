#!/usr/bin/env python3
"""Headless verification for a painting-to-3d-world HTML file.

Usage:
  python3 verify.py world.html [--views "Painting view,Overview"] [--sweep] [--out ./shots]

What it does:
  1. Serves the file's folder over HTTP (crossorigin works; file:// would not).
  2. Loads it in headless Chromium with software WebGL.
  3. Prints the on-screen error panel (#errs), renderer stats and any window.* counters
     the page exposes (_overlaps, _life, _veg, _glow ...).
  4. Screenshots each named preset view (buttons matched by text).
  5. --sweep: samples every window._legs route against the bounding boxes of all meshes
     (instanced ones included, if taller than 8 units) and reports intersections.

Requires: pip install playwright && python3 -m playwright install chromium
The page must define: an element #errs, preset buttons inside #ui, and (for --sweep)
window._legs = [{curve: THREE.CatmullRomCurve3}, ...] plus global `scene`, `renderer`, `THREE`.
"""
import argparse, asyncio, http.server, os, socketserver, subprocess, sys, threading, time

SWEEP_JS = """()=>{const bb=new THREE.Box3();const p=new THREE.Vector3();const out=[];const boxes=[];const m=new THREE.Matrix4();
const pos=new THREE.Vector3(),q=new THREE.Quaternion(),sc=new THREE.Vector3();
scene.traverse(o=>{if(!o.isMesh||o.geometry.type==='PlaneGeometry'||(o.material&&o.material.transparent))return;
  if(o.isInstancedMesh){if(!o.geometry.boundingBox)o.geometry.computeBoundingBox();for(let i=0;i<o.count;i++){o.getMatrixAt(i,m);m.decompose(pos,q,sc);if(sc.y<8)continue;boxes.push(o.geometry.boundingBox.clone().applyMatrix4(m));}return;}
  if(o.parent&&o.parent.userData&&o.parent.userData.ph!==undefined)return;
  bb.setFromObject(o);if(isFinite(bb.min.x)&&bb.max.y-bb.min.y<400)boxes.push(bb.clone());});
if(!window._legs)return {note:'no window._legs defined'};
window._legs.forEach((l,li)=>{for(let i=3;i<397;i++){l.curve.getPointAt(i/400,p);for(const b of boxes){if(b.containsPoint(p)){out.push([li,+(i/400).toFixed(2),p.x|0,p.y|0,p.z|0,b.max.y|0]);break;}}}});
return {boxes:boxes.length,hits:out.length,first:out.slice(0,10)};}"""

STATS_JS = """()=>{const w={};for(const k of Object.keys(window)){if(!k.startsWith('_')||k==='__THREE__')continue;const v=window[k];const s=JSON.stringify(v);w[k]=(s&&s.length<400)?v:'(large)';}
return {errs:document.getElementById('errs')?document.getElementById('errs').textContent:'(no #errs)',
        calls:renderer.info.render.calls,tris:renderer.info.render.triangles,counters:w};}"""

async def run(path, views, sweep, out):
    from playwright.async_api import async_playwright
    folder, name = os.path.split(os.path.abspath(path))
    os.makedirs(out, exist_ok=True)
    handler = lambda *a, **k: http.server.SimpleHTTPRequestHandler(*a, directory=folder, **k)
    httpd = socketserver.TCPServer(("127.0.0.1", 0), handler); port = httpd.server_address[1]
    threading.Thread(target=httpd.serve_forever, daemon=True).start()
    try:
        async with async_playwright() as p:
            b = await p.chromium.launch(args=["--use-gl=swiftshader", "--enable-webgl", "--ignore-gpu-blocklist"])
            pg = await b.new_page(viewport={"width": 1000, "height": 640})
            errs = []
            pg.on("pageerror", lambda e: errs.append(str(e)))
            await pg.goto(f"http://127.0.0.1:{port}/{name}", timeout=180000); await pg.wait_for_timeout(5000)
            try:
                st = await pg.evaluate(STATS_JS)
            except Exception as e:
                print("PAGE DID NOT INITIALISE:", str(e).splitlines()[0]); print("error panel:", await pg.evaluate("document.getElementById('errs')?document.getElementById('errs').textContent:'(none)'")); await b.close(); return
            print("ERROR PANEL:", repr(st["errs"]) if st["errs"] else "clean")
            if errs: print("PAGE ERRORS:", errs[:5])
            print("draw calls:", st["calls"], "triangles:", st["tris"])
            print("counters:", st["counters"])
            await pg.screenshot(path=os.path.join(out, "initial.png"))
            for v in views:
                try:
                    ok = await pg.evaluate("(v)=>{const b=[...document.querySelectorAll('#ui button')].find(b=>b.textContent.trim()===v);if(!b)return false;b.click();return true;}", v)
                    if not ok: raise RuntimeError("no such preset button")
                    await pg.wait_for_timeout(900)
                    fn = os.path.join(out, "view_" + v.replace(" ", "_") + ".png"); await pg.screenshot(path=fn); print("shot:", fn)
                except Exception as e:
                    print("view failed:", v, e)
            if sweep:
                print("route sweep:", await pg.evaluate(SWEEP_JS))
            await b.close()
    finally:
        httpd.shutdown()

if __name__ == "__main__":
    ap = argparse.ArgumentParser(); ap.add_argument("html"); ap.add_argument("--views", default="")
    ap.add_argument("--sweep", action="store_true"); ap.add_argument("--out", default="./shots")
    a = ap.parse_args()
    asyncio.run(run(a.html, [v.strip() for v in a.views.split(",") if v.strip()], a.sweep, a.out))

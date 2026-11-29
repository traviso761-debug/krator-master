#!/usr/bin/env python3
"""Headless Skywatch -> Godot 4.7.2 Full-World Exporter (`tools/skywatch_export.py`).

Executes Skywatch's exact JavaScript model, ground, layout, rules, stage, landmarks,
placement, flora, water, and view definitions inside Node + vendored `three.min.js` +
`GLTFExporter.r128.js`, writing all Godot 4.7.2 assets to `godot/data/skywatch/`:

  - `terrain.glb`           8x8 `NearTerrain` tiles (4.4 x 4.4 km at 10 m, exact `(a,b,d)/(b,c,d)`
                            triangulation + SW_STAGE linear vertex colors) + `FarTerrain` (56 x 56 km
                            Scale Model 5.1 regional mountain skirt)
  - `near_heights.bin`      441 x 441 float32 grid for O(1) triangle-exact height & minimap relief
  - `far_heights.bin`       141 x 141 float32 regional grid
  - `normal_cav.png`        441 x 441 RGBA8 smooth normals + gully cavity AO + cistern wetness
  - `site_dress.glb`        Sloped-ground basalt plinths (`addSlopePlinth`), snowmelt stone channels
                            (`L.channels`), and all 7 inspectable `RES_ORE` skarn outcrops
  - `skywatch_protos.glb`   All unique Skywatch building, 22-landmark, wall, gate, camp & salvage
                            prototypes with library material extras (`fam`, `lib`, `krator_pack`,
                            `uvMetres`), transparent glass windows, carved doorway apertures, and
                            build-order-sorted triangle indices
  - `skywatch_protos.json`  Prototype metadata + raycast-anchored `KitLighting` fixtures & `KratorKitDoors` portals
  - `flora.glb` + `flora.json` Subalpine `biomes/nhighlands` (`SW_FLORA`) larch, stonepine, boulders & shrubs
  - `skywatch-manifest.json` Complete settlement manifest: pin, solstice clock, all 5 tiers' placements,
                            walls, camp hearths, skarn ore nodes, cistern `WATER.still` basins, roads,
                            channels, KTAGS records, and all preset Views + Landmark/District POIs.

Usage:
    python tools/skywatch_export.py
"""
import base64
import glob
import io
import json
import math
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SW_DIR = os.path.join(ROOT, 'settlements', 'skywatch')
SW_SRC = os.path.join(SW_DIR, 'src')
OUT_DIR = os.path.join(ROOT, 'godot', 'data', 'skywatch')
NL = '\n'


def rd(path):
    with io.open(path, encoding='utf-8') as fh:
        return fh.read()


def rd_rel(rel_path):
    return rd(os.path.join(ROOT, *rel_path.split('/')))


def find_node():
    env = os.environ.get('NODE')
    if env:
        hit = shutil.which(env) or (env if os.path.isfile(env) else None)
        if hit:
            return hit
    hit = shutil.which('node')
    if hit:
        return hit
    for pat in ('/opt/node*/bin/node', '/usr/local/bin/node'):
        hits = sorted(glob.glob(pat), reverse=True)
        if hits:
            return hits[0]
    raise RuntimeError('node binary not found')


def find_three():
    for cand in ('biomes/sedesert/three.min.js', 'settlements/voth/three.min.js', 'kits/ancients/three.min.js'):
        p = os.path.join(ROOT, *cand.split('/'))
        if os.path.isfile(p) and os.path.getsize(p) > 50000:
            return p
    for p in sorted(glob.glob(os.path.join(ROOT, '**', 'three.min.js'), recursive=True)):
        if os.path.getsize(p) > 50000:
            return p
    raise RuntimeError('local three.min.js not found')


def validate_glb_bytes(data):
    if len(data) < 28:
        raise ValueError('GLB shorter than 28 bytes (%d)' % len(data))
    magic, version, length, json_len, json_type = struct.unpack_from('<IIIII', data, 0)
    if magic != 0x46546C67 or version != 2 or length != len(data) or json_type != 0x4E4F534A:
        raise ValueError('invalid GLB header (magic=0x%x ver=%d len=%d/%d)' % (magic, version, length, len(data)))
    return json.loads(data[20:20 + json_len].decode('utf-8'))


def assemble_skywatch_js():
    """Assemble Skywatch's exact ordered JS fragments in memory (without touching dist/)."""
    for d in (('tools',), ('kits', 'highlands'), ('kits', 'catalog'), ('kits', 'interiors'), ('tools', 'textures')):
        p = os.path.join(ROOT, *d)
        if p not in sys.path:
            sys.path.insert(0, p)

    import buildlib
    import highlands as khl
    import furniture_bundle
    import kit_bundle
    import matlib_pack

    def lightweight_kmat_pack(build_dir, key):
        tex = os.path.join(build_dir, 'tex')
        pj = os.path.join(tex, 'pack.json')
        if not os.path.isfile(pj):
            return "KMAT.pack('%s', {});\n" % key
        fams = json.loads(rd(pj)).get('families', {})
        matlib_pack._refuse_pointers(tex, [
            n for fam in sorted(fams) if not fams[fam].get('own')
            for n in sorted(fams[fam]['files'].values())
        ])
        out = {}
        for fam, e in sorted(fams.items()):
            if e.get('own'):
                continue
            f = {
                'lib': e['lib'], 'scale': e['scale'], 'metal': e['metal'],
                'normalScale': e['normalScale'], 'specular': e.get('specular', 0.5),
                'breakup': e.get('breakup'), 'tint': e['tint']['keep'], 'mean': e['tint']['mean'],
            }
            for k in ('cell', 'base', 'stems', 'rise', 'plants', 'anchor', 'sheet', 'mipVariance', 'pomDepth'):
                if e.get(k) is not None:
                    f[k] = e[k]
            for k in sorted(e['files'].keys()):
                f[k] = 'data:image/png;base64,'
            out[fam] = f
        return "KMAT.pack('%s', %s);\n" % (key, json.dumps(out, sort_keys=True))

    core = lambda *p: os.path.join(ROOT, 'core', *p)
    path_map = {}

    # Skywatch's own JS sources (excluding 89z-sw-sky.js and 99-sw-host.js which we run after stubbing KHOST/SKY)
    for f in sorted(os.listdir(SW_SRC)):
        if f[:1].isdigit() and f.endswith('.js') and f not in ('89z-sw-sky.js', '99-sw-host.js'):
            path_map[f] = os.path.join(SW_SRC, f)

    # 1. Core data, masks, drawn ground, ruins, walk, lod, tags, furnish
    path_map['06-core-khook.js'] = core('shader', '06-core-khook.js')
    path_map['06b-core-kcolor.js'] = core('shader', '06b-core-kcolor.js')
    path_map['08-core-rand.js'] = core('rand', '08-core-rand.js')
    path_map['09-lod.js'] = core('lod', '09-lod.js')
    path_map['25-core-mask.js'] = core('mask', '25-core-mask.js')
    path_map['20-core-space.js'] = core('space', '20-core-space.js')
    path_map['10-core-drawn.js'] = core('drawn', '10-core-drawn.js')
    path_map['20-core-ruins.js'] = core('ruins', '20-core-ruins.js')
    path_map['21-core-ruins-host.js'] = core('ruins', '21-core-ruins-host.js')
    path_map['20-core-walk.js'] = core('walk', '20-core-walk.js')
    for f in ('50-core-tags.js', '52-core-tags-vocab.js', '53-core-tags-host.js'):
        path_map[f] = core('tags', f)
    for f in sorted(os.listdir(core('furnish'))):
        if f[:1].isdigit() and f.endswith('.js'):
            path_map['69d0-' + f] = core('furnish', f)

    # 2. Resources & Camp
    path_map['27a-res-ore.js'] = os.path.join(ROOT, 'kits', 'resources', 'src', '42r-res-ore.js')
    path_map['27b-res-ore-mined.js'] = os.path.join(ROOT, 'kits', 'resources', 'src', '42s-res-ore-mined.js')
    path_map['10a-camp-cultures.js'] = core('camp', '10-camp-cultures.js')
    path_map['20a-camp-census.js'] = core('camp', '20-camp-census.js')
    path_map['27c-camp-pitch.js'] = core('camp', '30-camp-pitch.js')

    # 3. Core city & hamlet closure (matching settlements/skywatch/build.py)
    city_js = [
        '10-city-core.js', '12-city-index.js', '15-city-ground.js', '20-city-plan.js', '25-city-site.js',
        '31-city-steps-b.js', '32-city-steps-c.js', '33-city-strategies.js', '37-city-grid.js', '40-city-kcity.js',
        '../kits/10-core-kits.js', '42-city-multikit.js', '53-city-host-multikit.js', '54-city-host-construct.js',
    ]
    hamlet_js = [
        '10-hamlet-wood.js', '12-hamlet-gather.js', '14-hamlet-farmland.js', '16-hamlet-names.js',
        '18-hamlet-names.js', '20-hamlet-cultures.js', '30-hamlet-village.js',
    ]

    def kcity_bundle():
        body = '\nvar KSPACE = window.KSPACE;\n'
        for f in city_js:
            body += '\n/* ---- core/city/%s ---- */\n%s\n' % (f, rd_rel('core/city/' + f))
        for f in hamlet_js:
            body += '\n/* ---- core/hamlet/%s ---- */\n%s\n' % (f, rd_rel('core/hamlet/' + f))
        return (
            'var SW_CITY_CORE = (function(window){\n' + body +
            '\nKCITY.lib = { SL: SL, plan: function () { return PLAN; }, tune: function () { return TUNE; }, KSPACE: KSPACE,\n'
            '  Raster: Raster, OCC: OCC, obb: obb, obbCorners: obbCorners, segDist: segDist, polySegDist: polySegDist,\n'
            '  resample: resample, clamp: clamp, inPoly: inPoly, cg: function () { return CG; } };\n'
            'return { KCITY: KCITY, KHAMLET: KHAMLET };\n})(Object.create(window));\n'
            'var KCITY = SW_CITY_CORE.KCITY, KHAMLET = SW_CITY_CORE.KHAMLET;\n'
        )

    # 4. Biome core + biomes/nhighlands subalpine flora (with nhighlands KMAT pack so BIO.libSwap binds real families!)
    core_biome = buildlib.CORE_BIOME_MIN + [
        'core/biome/31j-core-joint.js', 'core/biome/33-core-fungoid.js',
        'core/biome/35-core-anim.js', 'core/biome/35b-core-anim-turn.js',
    ]
    nhl_js = [
        'biomes/nhighlands/src/50-biome-nhighlands-species.js',
        'biomes/nhighlands/src/55-biome-nhighlands-trees.js',
        'biomes/nhighlands/src/60-biome-nhighlands-floor.js',
        'biomes/nhighlands/src/65-biome-nhighlands-dress.js',
        'biomes/nhighlands/src/70-biome-nhighlands.js',
    ]
    nhl_dir = os.path.join(ROOT, 'biomes', 'nhighlands')
    nhl_pack_frag = lightweight_kmat_pack(nhl_dir, 'nhighlands')

    def flora_bundle():
        part = lambda r: '\n/* ---- %s ---- */\n%s\n' % (r, rd_rel(r))
        boot = (
            '\nBIO.init({ THREE: THREE, scene: null, terrainH: function () { return 0; }, waterH: function () { return -1e9; },\n'
            '  mask: function () { return 0; }, obstacles: [],\n'
            '  ticks: function (fn) { FRAME_HOOKS_PRE.push(fn); },\n'
            '  seed: 776470, origin: [[0, -900]], center: [0, -900], fields: {} });\n'
        )
        return (
            'var SW_FLORA = (function (window) {\n'
            "Object.defineProperty(window, 'BIO', { get: function () { return BIO; } });\n" +
            ''.join(part(f) for f in core_biome) + boot +
            'var NHL = (function () {\n' + ''.join(part(f) for f in nhl_js) + '\nreturn NHL;\n})();\n'
            'return { BIO: BIO, NHL: NHL };\n})(Object.create(window));\n'
        )

    # 5. Ancients runtime + shared materials + sockets + placeholder sky math
    anc = os.path.join(ROOT, 'kits', 'ancients')
    anc_runtime = [
        '10-core.js', '12-stats.js', '30-kit.js', '32-surfaces.js', '34-kitdefs.js',
        '36-decor.js', '38-helpers2.js', '50-registry.js', '54-mat-concrete.js', '69-mat-salvage.js',
    ]
    shared_mat = ['20-textures.js', '22-materials.js', '68-mat-v5.js']
    for f in anc_runtime + shared_mat:
        p = os.path.join(anc, 'src', f)
        path_map[f] = p if os.path.isfile(p) else core('materials', f)
    path_map['69a-world-uv.js'] = core('materials', 'opt', '69a-world-uv.js')
    for f in ('23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js'):
        path_map[f] = core('materials', 'record', f)
    for f in ('37-sockets.js', '80-cultures.js'):
        path_map[f] = core('sockets', f)
    path_map['81-sky.js'] = core('atmos', 'placeholder', '81-sky.js')

    # 6. Jimjam set
    jimjam_dir = os.path.join(ROOT, 'settlements', 'jimjam')
    jj_files = [
        '60-jj-mat.js', '61-jj-helpers.js', '62-jj-culture.js', '63-jj-zfix.js',
        '70-jj-housing.js', '71-jj-shops.js', '72-jj-hospitality.js', '73-jj-civic.js',
        '74-jj-sacred.js', '76-jj-military.js', '77-jj-agri.js', '84-jj-furniture.js',
    ]
    for f in jj_files:
        path_map[f] = os.path.join(jimjam_dir, 'src', f)

    # 7. Iziz Vernacular + Highlands kit
    iv_dir = os.path.join(ROOT, 'kits', 'iziz-vernacular')
    for f in ('69b-vern-mat.js', '69c-vern-helpers.js'):
        path_map[f] = os.path.join(iv_dir, 'src', f)
    for f, p in khl.OPENINGS.items():
        path_map[f] = p
    for f, p in khl.HOLLOW.items():
        path_map[f] = p
    for f, p in khl.paths().items():
        path_map[f] = p
    highlands_settlement = os.path.join(ROOT, 'settlements', 'highlands')
    path_map['88y-highlands-matlib.js'] = os.path.join(highlands_settlement, 'src', '88y-highlands-matlib.js')

    # 8. Core water & core atmos math (siteAt + skyState for Solstice clock)
    for f in ('20-core-water.js', '21-core-water-shore.js', '22-core-water-flow.js', '50-core-water-draw.js', '51-core-water-kinds.js'):
        path_map[f] = core('water', f)
    for f in ('89-atmos-0-core.js', '89-atmos-0p-presets.js', '89-atmos-8-export.js', '89-atmos-a-waves.js', '89-atmos-b-skylight.js'):
        path_map[f] = core('atmos', f)
    path_map['89-atmos-e-skymodel.js'] = core('atmos', 'sky', '89-atmos-e-skymodel.js')

    furn_cultures = ['republican', 'rustic', 'painted', 'iziz', 'generic', 'scrap', 'post-apoc', 'arms']
    virtual = {
        '24-sw-kcity-bundle.js': kcity_bundle(),
        '46a-matlib-pack-jimjam.js': lightweight_kmat_pack(jimjam_dir, 'jimjam'),
        '69d1-furniture-bundle.js': furniture_bundle.bundle(furn_cultures, tex=False) + kit_bundle.bundle(['highlands']),
        '86y-matlib-pack-nhighlands.js': nhl_pack_frag,
        '86z-sw-flora-bundle.js': flora_bundle(),
        '88x-matlib-pack.js': lightweight_kmat_pack(highlands_settlement, 'highlands'),
    }
    for f in virtual:
        path_map[f] = None

    subst = {
        '88y-highlands-matlib.js': [
            (r"window\._materials=KMAT\.table\('highlands'\);",
             "window._materials=window._materials?Object.assign({},window._materials,{build:'skywatch',records:window._materials.records.concat(KMAT.table('highlands').records)}):KMAT.table('highlands');")
        ]
    }

    # Note: we run up through 82-sw-landmarks.js first, stamp material families cleanly,
    # run SW_PLACE (89zp-sw-place.js) + 99-sw-host.js checks/views, AND also build isolated per-prototype meshes!
    pre_place_chunks = []
    place_js = rd(path_map.pop('89zp-sw-place.js'))
    host_js = rd(os.path.join(SW_SRC, '99-sw-host.js'))

    for f in sorted(path_map):
        if f.endswith('.html'):
            continue
        if path_map[f] is None:
            s = virtual[f]
        else:
            s = rd(path_map[f])
            for pat, rep in subst.get(f, ()):
                s, _ = re.subn(pat, rep, s)
        pre_place_chunks.append('\n/* ==================== %s ==================== */\n%s\n' % (f, s))

    return ''.join(pre_place_chunks), place_js, host_js


NODE_EXPORT_RUNNER = r'''
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');

const cfg = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));

function mk2D() {
  let w = 64, h = 64;
  return {
    canvas: { width: 64, height: 64 },
    fillStyle: '#808080', strokeStyle: '#808080', lineWidth: 1, globalAlpha: 1,
    globalCompositeOperation: 'source-over', lineCap: 'round', lineJoin: 'round',
    font: '10px sans-serif', textAlign: 'left', textBaseline: 'alphabetic',
    fillRect() {}, clearRect() {}, strokeRect() {}, beginPath() {}, closePath() {},
    moveTo() {}, lineTo() {}, bezierCurveTo() {}, quadraticCurveTo() {},
    arc() {}, arcTo() {}, ellipse() {}, rect() {}, fill() {}, stroke() {}, clip() {},
    save() {}, restore() {}, translate() {}, rotate() {}, scale() {}, setTransform() {}, transform() {},
    fillText() {}, strokeText() {}, measureText(s) { return { width: String(s || '').length * 6 }; },
    drawImage() {}, putImageData() {}, setLineDash() {},
    createLinearGradient() { return { addColorStop() {} }; },
    createRadialGradient() { return { addColorStop() {} }; },
    createPattern() { return {}; },
    createImageData(iw, ih) {
      w = Math.max(1, iw | 0); h = Math.max(1, ih | 0);
      const data = new Uint8ClampedArray(w * h * 4);
      for (let i = 0; i < data.length; i += 4) { data[i] = 140; data[i + 1] = 140; data[i + 2] = 140; data[i + 3] = 255; }
      return { width: w, height: h, data };
    },
    getImageData(_x, _y, iw, ih) {
      const gw = Math.max(1, iw | 0), gh = Math.max(1, ih | 0);
      const data = new Uint8ClampedArray(gw * gh * 4);
      for (let i = 0; i < data.length; i += 4) { data[i] = 140; data[i + 1] = 140; data[i + 2] = 140; data[i + 3] = 255; }
      return { width: gw, height: gh, data };
    }
  };
}

class MockImage {
  constructor() { this.width = 64; this.height = 64; this.complete = true; }
  set src(_v) { if (typeof this.onload === 'function') this.onload(); }
}

class MockBlob {
  constructor(parts, opts) {
    const bufs = (parts || []).map(p => {
      if (Buffer.isBuffer(p)) return p;
      if (p instanceof ArrayBuffer) return Buffer.from(p);
      if (ArrayBuffer.isView(p)) return Buffer.from(p.buffer, p.byteOffset, p.byteLength);
      return Buffer.from(String(p));
    });
    this._bytes = Buffer.concat(bufs);
    this.size = this._bytes.length;
    this.type = (opts && opts.type) || '';
  }
  arrayBuffer() {
    return Promise.resolve(this._bytes.buffer.slice(this._bytes.byteOffset, this._bytes.byteOffset + this._bytes.byteLength));
  }
}

class MockFileReader {
  readAsArrayBuffer(blob) {
    this.result = blob._bytes.buffer.slice(blob._bytes.byteOffset, blob._bytes.byteOffset + blob._bytes.byteLength);
    Promise.resolve().then(() => { if (typeof this.onloadend === 'function') this.onloadend(); });
  }
  readAsDataURL(blob) {
    this.result = 'data:' + (blob.type || 'application/octet-stream') + ';base64,' + Buffer.from(blob._bytes).toString('base64');
    Promise.resolve().then(() => { if (typeof this.onloadend === 'function') this.onloadend(); });
  }
}

const TICKS = [];
const sandbox = {
  console: {
    log: (...a) => process.stderr.write('[sw] ' + a.join(' ') + '\n'),
    warn: (...a) => process.stderr.write('[sw:warn] ' + a.join(' ') + '\n'),
    error: (...a) => process.stderr.write('[sw:err] ' + a.join(' ') + '\n')
  },
  Math, Date, JSON, Object, Array, String, Number, Boolean, RegExp, Error, TypeError, RangeError,
  Map, Set, WeakMap, WeakSet, Promise, Symbol, Proxy, Reflect, Buffer,
  ArrayBuffer, DataView, Int8Array, Uint8Array, Uint8ClampedArray, Int16Array, Uint16Array, Int32Array, Uint32Array, Float32Array, Float64Array,
  TextEncoder, TextDecoder,
  Blob: MockBlob, FileReader: MockFileReader,
  parseInt, parseFloat, isNaN, isFinite, encodeURIComponent, decodeURIComponent,
  setTimeout, clearTimeout,
  performance: { now: () => Date.now() },
  requestAnimationFrame: () => 0,
  addEventListener() {}, removeEventListener() {},
  innerWidth: 1920, innerHeight: 1080, devicePixelRatio: 1,
  Image: MockImage, HTMLCanvasElement: function () {}, HTMLImageElement: MockImage,
  TICKS,
  tick: function (fn) { TICKS.push(fn); },
  reportErr: function (m) { process.stderr.write('[sw:reportErr] ' + m + '\n'); },
  location: { search: '', hash: '', pathname: '/', href: 'http://localhost/' },
  URLSearchParams: function () { return { get: () => null, has: () => false }; },
  navigator: { userAgent: 'node' },
  document: {
    createElement(tag) {
      if (String(tag).toLowerCase() === 'canvas') {
        const ctx = mk2D();
        return { width: 64, height: 64, style: {}, getContext: () => ctx, toDataURL: () => 'data:image/png;base64,' };
      }
      return { style: {}, appendChild() {}, removeChild() {}, setAttribute() {}, addEventListener() {}, classList: { add() {}, remove() {}, toggle() {} } };
    },
    createElementNS(_ns, tag) { return this.createElement(tag); },
    getElementById() { return { style: {}, textContent: '', innerHTML: '', appendChild() {}, addEventListener() {}, classList: { add() {}, remove() {} } }; },
    querySelector() { return null; },
    querySelectorAll() { return []; },
    addEventListener() {},
    body: { appendChild() {}, style: {} },
    head: { appendChild() {} },
    documentElement: { style: {} }
  }
};
sandbox.globalThis = sandbox;
sandbox.window = sandbox;
sandbox.self = sandbox;

vm.createContext(sandbox);

for (const f of cfg.preload) {
  vm.runInContext(fs.readFileSync(f, 'utf8'), sandbox, { filename: path.basename(f) });
}

// Stub WebGLRenderer before 45-sw-stage.js runs
sandbox.THREE.WebGLRenderer = function () {
  this.domElement = { style: {}, addEventListener() {} };
  this.capabilities = { getMaxAnisotropy: () => 8, isWebGL2: true };
  this.shadowMap = { enabled: false };
  this.setPixelRatio = () => {};
  this.setSize = () => {};
  this.setClearColor = () => {};
  this.render = () => {};
  this.dispose = () => {};
};

// Load all pre-placement Skywatch fragments
vm.runInContext(fs.readFileSync(cfg.prePlaceJs, 'utf8'), sandbox, { filename: 'skywatch_pre_place.js' });

const THREE = sandbox.THREE;
const jimjamPack = JSON.parse(fs.readFileSync(cfg.jimjamPackJson, 'utf8')).families || {};
const highlandsPack = JSON.parse(fs.readFileSync(cfg.highlandsPackJson, 'utf8')).families || {};
const nhighlandsPack = JSON.parse(fs.readFileSync(cfg.nhighlandsPackJson, 'utf8')).families || {};

// Stamp JMAT & MAT families, packs, dome repeats & linearize untextured non-JMAT materials
vm.runInContext(`
(function () {
  const jjAlias = (typeof JJ_LIB_FAMILY !== 'undefined' && JJ_LIB_FAMILY) ? JJ_LIB_FAMILY : {};
  const jjDomeRep = (typeof JJ_DOME_REPEAT !== 'undefined' && JJ_DOME_REPEAT) ? JJ_DOME_REPEAT : {};
  if (typeof JMAT !== 'undefined' && JMAT) {
    Object.keys(JMAT).forEach(function (k) {
      const m = JMAT[k];
      if (!m || !m.isMaterial) return;
      m.userData = m.userData || {};
      const fam = jjAlias[k] || k;
      m.userData.fam = fam;
      m.userData.krator_pack = 'jimjam';
      m.userData.isJmat = true;
      if (jjDomeRep[fam] && m.userData.uvK === undefined) {
        m.userData.domeRepeat = jjDomeRep[fam];
      }
      if (k === 'glass') {
        m.userData.glass = true;
      } else if (k === 'glow') {
        m.userData.emissive = true;
      }
    });
  }
  const hlAlias = (typeof MATLIB_ALIAS !== 'undefined' && MATLIB_ALIAS) ? MATLIB_ALIAS : {};
  if (typeof MAT !== 'undefined' && MAT) {
    Object.keys(MAT).forEach(function (k) {
      const m = MAT[k];
      if (!m || !m.isMaterial) return;
      m.userData = m.userData || {};
      if (!m.userData.fam) m.userData.fam = hlAlias[k] || k;
      if (!m.userData.krator_pack) m.userData.krator_pack = 'highlands';
      if (!m.map && m.color && !m.userData.srgbLinearized) {
        m.color.convertSRGBToLinear();
        m.userData.srgbLinearized = true;
      }
      if (/glass|winGlass/i.test(k)) m.userData.glass = true;
      if (/winLit|glow|ember|arc|cyan/i.test(k)) m.userData.emissive = true;
    });
  }
  if (typeof KIT !== 'undefined' && KIT.defs) {
    for (const ek of ['swEmber', 'swEmberBall']) {
      if (KIT.defs[ek] && KIT.defs[ek].mat) {
        const em = KIT.defs[ek].mat;
        em.userData = Object.assign(em.userData || {}, { fam: 'ember', emissive: true, nonStructural: true });
      }
    }
  }
})();
`, sandbox);

// Stub SKY, WATER.drawStill & KHOST so 89zp-sw-place.js and 99-sw-host.js run cleanly and execute all Skywatch audits!
vm.runInContext(`
  globalThis.SKY = { clock: { hour: 11.2, day: 0 }, view: function(){}, draw: function(){}, modes: function(){} };
  if (typeof WATER !== 'undefined' && WATER) {
    WATER.drawStill = function (S) { return { still: S }; };
  }
`, sandbox);
sandbox.KHOST = {
  host: { clock: { day: 0, hour: 11.2, set(h) { this.hour = h; } } },
  on() {},
  go() {},
  take(hostCfg) { sandbox._HOST_CFG = hostCfg; }
};

// Capture full world scene placement first (for SW_PLACE audits, SW_FLORA, and salvage assay inspection)
vm.runInContext(fs.readFileSync(cfg.placeJs, 'utf8'), sandbox, { filename: '89zp-sw-place.js' });
vm.runInContext(fs.readFileSync(cfg.hostJs, 'utf8'), sandbox, { filename: '99-sw-host.js' });
vm.runInContext(`
  Object.assign(globalThis, {
    scene: scene,
    SW_STAGE: SW_STAGE,
    SW_PLACE: SW_PLACE,
    SW_LANDMARKS: SW_LANDMARKS,
    JJ: JJ,
    VERN: VERN,
    KIT: KIT,
    REG: REG,
    VIEWS: VIEWS,
    KCITY: KCITY,
    SW_LAYOUT: SW_LAYOUT,
    SW_GROUND: SW_GROUND,
    SW_MODEL: SW_MODEL,
    KRAND: KRAND,
    KDOOR: typeof KDOOR !== 'undefined' ? KDOOR : null,
    withFlatGround: withFlatGround,
    jjZFix: typeof jjZFix === 'function' ? jjZFix : null,
    kbake: kbake
  });
`, sandbox);

const checks = sandbox.skywatchChecks();
const negatives = sandbox.skywatchNegatives();
const failedChecks = checks.filter(c => !c.ok).concat(negatives.filter(c => !c.ok));
if (failedChecks.length > 0) {
  throw new Error('Skywatch JS checks failed during export: ' + JSON.stringify(failedChecks));
}

const solsticeClock = sandbox.resolveAtmosSolsticeClock();

// Helper: clean material for GLTFExporter (preserving library extras, glass, emissive, vertexColors)
function cleanMaterial(mat, matCache, forceDoubleSide) {
  const src = Array.isArray(mat) ? mat[0] : mat;
  const ud = (src && src.userData) || {};
  const packKey = ud.krator_pack || (ud.family ? 'catalog' : 'highlands');
  const uid = (src ? src.uuid : 'default') + '|' + packKey + (forceDoubleSide ? '|ds' : '');
  if (matCache.has(uid)) return matCache.get(uid);

  const c = (src && src.color) ? src.color.clone() : new THREE.Color(0xffffff);
  // Linearize any custom untextured MeshStandardMaterial that wasn't in JMAT or MAT (e.g. salvageMat* in 82-sw-landmarks.js)
  if (src && !src.map && !ud.isJmat && !ud.srgbLinearized && !ud.family) {
    c.convertSRGBToLinear();
  }

  let fam = ud.fam || ud.family || (src && src.name) || null;
  // Detect salvageMat* materials on sw_salvage_assay by material properties if unnamed
  if (!fam && src && !src.map) {
    const hex = src.color ? src.color.getHex() : 0xffffff;
    if (hex === 0x7fd4dc) fam = 'glassAnc';
    else if (src.metalness > 0.6 && c.r > c.b * 1.4) fam = 'cityBrass';
    else if (src.metalness > 0.5) fam = 'white';
  }
  const famStr = String(fam || '');
  const cleanFam = famStr.replace(/^(?:mp\.|av\.|tr\.|transit:)/, '');

  const packFams = packKey === 'jimjam' ? jimjamPack : (packKey === 'nhighlands' ? nhighlandsPack : highlandsPack);
  let lib = null;
  if (ud.lib && typeof ud.lib === 'string') lib = ud.lib;
  else if (ud.lib && ud.lib.lib) lib = ud.lib.lib;
  else if (fam && packFams[fam] && packFams[fam].lib) lib = packFams[fam].lib;
  else if (cleanFam && packFams[cleanFam] && packFams[cleanFam].lib) lib = packFams[cleanFam].lib;

  const isEmberBasic = !!(src && src.isMeshBasicMaterial && !ud.glass);
  const hasEmissive = isEmberBasic || !!ud.emissive || !!(src && src.emissive && (src.emissive.r + src.emissive.g + src.emissive.b) > 0.02);
  const srcTrans = !!(src && src.transparent && src.opacity != null && src.opacity < 0.96);
  const isGlass = !!ud.glass || /^(glass|izGlass|glassAnc|winGlass|vWinGlass)$/i.test(cleanFam);
  const isWarmLit = /winLit|vWinLit/i.test(cleanFam);

  let isTransparent = srcTrans;
  let opacity = srcTrans ? src.opacity : 1.0;
  let roughness = (src && src.roughness != null) ? src.roughness : 0.85;
  let metalness = (src && src.metalness != null) ? src.metalness : 0.0;
  let side = forceDoubleSide ? THREE.DoubleSide : ((src && src.side != null) ? src.side : THREE.FrontSide);

  if (isGlass) {
    isTransparent = true;
    opacity = (srcTrans && src.opacity >= 0.18 && src.opacity <= 0.65) ? src.opacity : 0.32;
    roughness = Math.min(roughness, 0.09);
    metalness = Math.max(metalness, 0.18);
    side = THREE.DoubleSide;
    const lum = 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b;
    if (lum < 0.12) c.setRGB(0.42, 0.56, 0.65);
  }

  const isNonStructural = isGlass || hasEmissive || /curtain|banner|flag|cloth|canvas|awning|leaf|foliage|rope|cable|ember|glow|water/i.test(famStr);
  const m = new THREE.MeshStandardMaterial({
    color: c,
    roughness,
    metalness,
    side,
    transparent: isTransparent,
    opacity,
    vertexColors: true
  });
  if (hasEmissive || isWarmLit) {
    m.emissive = isEmberBasic ? c.clone() : (src && src.emissive && (src.emissive.r + src.emissive.g + src.emissive.b) > 0.01 ? src.emissive.clone() : new THREE.Color(0xff9c3e));
    m.emissiveIntensity = isEmberBasic ? 1.8 : ((src && src.emissiveIntensity != null) ? src.emissiveIntensity : 1.0);
  }
  m.name = packKey + '.' + (fam || 'mat');
  const extras = {
    krator_pack: packKey,
    glass: isGlass,
    emissive: hasEmissive || isWarmLit,
    nonStructural: isNonStructural
  };
  if (ud.family) extras.family = String(ud.family);
  if (ud.uvK != null) extras.uvMetres = true;
  if (fam) extras.fam = String(fam);
  if (lib) extras.lib = String(lib);
  m.userData = extras;
  matCache.set(uid, m);
  return m;
}

// Custom flattenGroup that handles BOTH JMAT plain-mesh metre UVs (`isJmat`) AND domeRepeat `[20,12]` AND 8-bit KFURN sRGB vertex colors!
const SRGB8 = (function () {
  const t = new Float32Array(256);
  for (let i = 0; i < 256; i++) {
    const v = i / 255;
    t[i] = v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
  }
  return t;
})();

function flattenSkywatchGroup(G) {
  G.updateMatrixWorld(true);
  const groups = {};
  const IM = new THREE.Matrix4();
  const IC = new THREE.Color();

  G.traverse(function (o) {
    if (!o.isMesh || !o.geometry || !o.geometry.attributes.position) return;
    if (o.visible === false) return;
    const mat = Array.isArray(o.material) ? o.material[0] : o.material;
    if (!mat) return;
    const kdef = (o.userData && o.userData.kdef) ? String(o.userData.kdef) : '';
    const onm = String(o.name || '');
    if ((o.userData && o.userData.doorLeaves) || /^vDoor(Leaf|Glass|Hw)/.test(kdef) || /^vDoor(Leaf|Glass|Hw)|^door leaves|^door glass|^door hardware/i.test(onm)) {
      return;
    }
    const g = o.geometry;
    const attrSig = ['position', 'normal', 'uv'].filter(n => !!g.attributes[n]).join(',');
    const sig = mat.uuid + '|' + attrSig;
    const list = groups[sig] || (groups[sig] = { mat, parts: [] });
    const ud = mat.userData || {};

    if (o.isInstancedMesh) {
      for (let i = 0; i < o.count; i++) {
        o.getMatrixAt(i, IM);
        let ic = null;
        if (o.instanceColor) {
          o.getColorAt(i, IC);
          ic = [IC.r, IC.g, IC.b];
        }
        const e = IM.elements;
        let ws = null;
        if (ud.uvK != null) {
          ws = [Math.hypot(e[0], e[1], e[2]), Math.hypot(e[4], e[5], e[6]), Math.hypot(e[8], e[9], e[10])];
        } else if (ud.domeRepeat) {
          ws = { rep: ud.domeRepeat };
        }
        list.parts.push({ g, m: new THREE.Matrix4().multiplyMatrices(o.matrixWorld, IM), ic, ws });
      }
    } else {
      let wsPlain = null;
      if (ud.uvK != null) {
        // JMAT plain meshes (jjArch ExtrudeGeometry) ALREADY have UVs in metres; Ancients/Vernacular plain meshes have [0..1] UVs
        wsPlain = ud.isJmat ? 1.0 : (1.0 / ud.uvK);
      } else if (ud.domeRepeat) {
        wsPlain = { rep: ud.domeRepeat };
      } else if (mat.map && mat.map.repeat && (mat.map.repeat.x !== 1 || mat.map.repeat.y !== 1) && ud.uvK == null) {
        wsPlain = { rep: [mat.map.repeat.x, mat.map.repeat.y] };
      }
      list.parts.push({ g, m: o.matrixWorld.clone(), ic: null, ws: wsPlain });
    }
  });

  const out = [];
  let totalTris = 0;
  let minX = Infinity, minY = Infinity, minZ = Infinity;
  let maxX = -Infinity, maxY = -Infinity, maxZ = -Infinity;

  Object.keys(groups).forEach(function (s) {
    const Q = groups[s];
    const g0 = Q.parts[0].g;
    const hasNorm = !!g0.attributes.normal;
    const hasUv = !!g0.attributes.uv;
    let total = 0, itotal = 0;
    Q.parts.forEach(p => {
      total += p.g.attributes.position.count;
      itotal += p.g.index ? p.g.index.count : p.g.attributes.position.count;
    });
    if (!total || !itotal) return;

    const P = new Float32Array(total * 3);
    const N = new Float32Array(total * 3);
    const U = new Float32Array(total * 2);
    const C = new Float32Array(total * 3);
    const I = total > 65535 ? new Uint32Array(itotal) : new Uint16Array(itotal);
    let vo = 0, io = 0;
    const v3 = new THREE.Vector3();
    const nm3 = new THREE.Matrix3();
    const isCatalogFam = !!(Q.mat.userData && Q.mat.userData.family);

    Q.parts.forEach(p => {
      const g = p.g;
      const cnt = g.attributes.position.count;
      const ic = p.ic || [1, 1, 1];
      const det = p.m.determinant();
      nm3.getNormalMatrix(p.m);
      const srcP = g.attributes.position;
      const srcN = g.attributes.normal;
      const srcU = g.attributes.uv;
      const srcC = g.attributes.color;

      for (let i = 0; i < cnt; i++) {
        v3.fromBufferAttribute(srcP, i).applyMatrix4(p.m);
        P[(vo + i) * 3] = v3.x;
        P[(vo + i) * 3 + 1] = v3.y;
        P[(vo + i) * 3 + 2] = v3.z;
        if (v3.x < minX) minX = v3.x; if (v3.x > maxX) maxX = v3.x;
        if (v3.y < minY) minY = v3.y; if (v3.y > maxY) maxY = v3.y;
        if (v3.z < minZ) minZ = v3.z; if (v3.z > maxZ) maxZ = v3.z;

        if (hasNorm && srcN) {
          v3.fromBufferAttribute(srcN, i).applyMatrix3(nm3).normalize();
          N[(vo + i) * 3] = v3.x;
          N[(vo + i) * 3 + 1] = v3.y;
          N[(vo + i) * 3 + 2] = v3.z;
        } else {
          N[(vo + i) * 3] = 0; N[(vo + i) * 3 + 1] = 1; N[(vo + i) * 3 + 2] = 0;
        }

        if (hasUv && srcU) {
          let u = srcU.getX(i), v = srcU.getY(i);
          if (p.ws != null) {
            if (typeof p.ws === 'number') {
              u *= p.ws; v *= p.ws;
            } else if (p.ws.rep) {
              u *= p.ws.rep[0]; v *= p.ws.rep[1];
            } else if (Array.isArray(p.ws) && srcN) {
              const ax = Math.abs(srcN.getX(i)), ay = Math.abs(srcN.getY(i));
              if (ay > 0.5) { u *= p.ws[0]; v *= p.ws[2]; }
              else if (ax > 0.5) { u *= p.ws[2]; v *= p.ws[1]; }
              else { u *= p.ws[0]; v *= p.ws[1]; }
            }
          }
          U[(vo + i) * 2] = u;
          U[(vo + i) * 2 + 1] = v;
        }

        let cr = 1, cg = 1, cb = 1;
        if (srcC) {
          const ca = srcC.array, csz = srcC.itemSize, co = i * csz;
          if (ca instanceof Uint8Array || ca instanceof Uint8ClampedArray) {
            if (isCatalogFam) {
              // Keep sRGB [0..1] when catalog family material marks srgb_vcol in Godot, or decode linearly:
              // multikit_city.gd decodes srgb_vcol when extras.family is set!
              cr = ca[co] / 255; cg = ca[co + 1] / 255; cb = ca[co + 2] / 255;
            } else {
              cr = SRGB8[ca[co]]; cg = SRGB8[ca[co + 1]]; cb = SRGB8[ca[co + 2]];
            }
          } else {
            cr = ca[co]; cg = ca[co + 1]; cb = ca[co + 2];
          }
        }
        C[(vo + i) * 3] = cr * ic[0];
        C[(vo + i) * 3 + 1] = cg * ic[1];
        C[(vo + i) * 3 + 2] = cb * ic[2];
      }

      if (g.index) {
        const ia = g.index.array;
        if (det < 0) {
          for (let k = 0; k < g.index.count; k += 3) {
            I[io + k] = ia[k] + vo;
            I[io + k + 1] = ia[k + 2] + vo;
            I[io + k + 2] = ia[k + 1] + vo;
          }
        } else {
          for (let k = 0; k < g.index.count; k++) I[io + k] = ia[k] + vo;
        }
        io += g.index.count;
      } else {
        if (det < 0) {
          for (let k = 0; k < cnt; k += 3) {
            I[io + k] = vo + k;
            I[io + k + 1] = vo + k + 2;
            I[io + k + 2] = vo + k + 1;
          }
        } else {
          for (let k = 0; k < cnt; k++) I[io + k] = vo + k;
        }
        io += cnt;
      }
      vo += cnt;
    });

    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(P, 3));
    geo.setAttribute('normal', new THREE.BufferAttribute(N, 3));
    geo.setAttribute('uv', new THREE.BufferAttribute(U, 2));
    geo.setAttribute('color', new THREE.BufferAttribute(C, 3));
    geo.setIndex(new THREE.BufferAttribute(I, 1));
    if (!hasNorm) geo.computeVertexNormals();
    geo.computeBoundingSphere();

    const tris = itotal / 3;
    totalTris += tris;
    out.push({ geo, mat: Q.mat, tris });
  });

  if (!Number.isFinite(minX)) {
    minX = -2; maxX = 2; minY = 0; maxY = 4; minZ = -2; maxZ = 2;
  }
  return {
    parts: out,
    tris: totalTris,
    w: Math.max(0.5, maxX - minX),
    d: Math.max(0.5, maxZ - minZ),
    h: Math.max(0.5, maxY - minY),
    bounds: [minX, minY, minZ, maxX, maxY, maxZ]
  };
}

// Clip / openings / glass / doors / lighting upgrade for enclosed Skywatch buildings
function _clipPolyHalfPlane(poly, fnDist) {
  const inside = [], outside = [];
  const n = poly.length;
  if (n < 3) return { inside, outside };
  const ds = new Float64Array(n);
  let allIn = true, allOut = true;
  for (let i = 0; i < n; i++) {
    const d = fnDist(poly[i]);
    ds[i] = d;
    if (d < -1e-6) allIn = false;
    if (d > 1e-6) allOut = false;
  }
  if (allIn) return { inside: poly, outside: [] };
  if (allOut) return { inside: [], outside: poly };
  const lerpV = (a, b, t) => ({
    x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t, z: a.z + (b.z - a.z) * t,
    nx: a.nx + (b.nx - a.nx) * t, ny: a.ny + (b.ny - a.ny) * t, nz: a.nz + (b.nz - a.nz) * t,
    u0: a.u0 + (b.u0 - a.u0) * t, v0: a.v0 + (b.v0 - a.v0) * t,
    cr: a.cr + (b.cr - a.cr) * t, cg: a.cg + (b.cg - a.cg) * t, cb: a.cb + (b.cb - a.cb) * t,
    u: a.u + (b.u - a.u) * t, v: a.v + (b.v - a.v) * t
  });
  for (let i = 0; i < n; i++) {
    const j = (i + 1) % n;
    const A = poly[i], B = poly[j];
    const da = ds[i], db = ds[j];
    if (da >= 0) inside.push(A);
    if (da <= 0) outside.push(A);
    if ((da > 0 && db < 0) || (da < 0 && db > 0)) {
      const t = da / (da - db);
      const M = lerpV(A, B, t);
      inside.push(M);
      outside.push(M);
    }
  }
  return { inside: inside.length >= 3 ? inside : [], outside: outside.length >= 3 ? outside : [] };
}

function _subtractRectFromPoly(poly, u0, u1, v0, v1) {
  const kept = [];
  let rem = poly;
  let s = _clipPolyHalfPlane(rem, p => p.u - u0);
  if (s.outside.length >= 3) kept.push(s.outside);
  rem = s.inside;
  if (rem.length < 3) return kept;
  s = _clipPolyHalfPlane(rem, p => u1 - p.u);
  if (s.outside.length >= 3) kept.push(s.outside);
  rem = s.inside;
  if (rem.length < 3) return kept;
  s = _clipPolyHalfPlane(rem, p => p.v - v0);
  if (s.outside.length >= 3) kept.push(s.outside);
  rem = s.inside;
  if (rem.length < 3) return kept;
  s = _clipPolyHalfPlane(rem, p => v1 - p.v);
  if (s.outside.length >= 3) kept.push(s.outside);
  return kept;
}

const SKIP_PORTAL_CONVERSION = new Set([
  'sw_solstice_sanctuary', 'sw_horizon_ring', 'sw_beacon_tower', 'sw_step_cistern',
  'sw_salvage_assay', 'sw_wind_furnace', 'sw_skarn_adit', 'sw_moot_monolith',
  'sw_moot_table', 'sw_truce_gong', 'sw_boundary_cairn', 'sw_convoy_pavilion',
  'sw_convoy_tent', 'sw_convoy_guard', 'sw_convoy_wagon', 'sw_convoy_picket',
  'sw_convoy_fire', 'sw_sq_elder_lodge', 'sw_sq_hide_lodge', 'sw_sq_drying_rack',
  'sw_sq_yak_tether', 'sw_sq_hearth', 'jj_wall_seg', 'jj_wall_gate', 'jj_gate',
  'hl_rus_pens', 'hl_rus_scrap_market'
]);

function r3(n) { return Math.round((Number.isFinite(n) ? n : 0) * 1000) / 1000; }
function clampInSpan(v, lo, hi, margin) {
  if (!(hi > lo)) return lo;
  const m = Math.min(margin, (hi - lo) * 0.45);
  return Math.max(lo + m, Math.min(hi - m, v));
}

function upgradeSkywatchProto(key, flat, explicitDoors, explicitLights, matCache) {
  const skipConvert = SKIP_PORTAL_CONVERSION.has(key);
  const partInfos = flat.parts.map(pt => {
    const cm = cleanMaterial(pt.mat, matCache, false);
    const mud = cm.userData || {};
    const rawFam = String(mud.fam || '');
    const cleanFam = rawFam.replace(/^(?:mp\.|av\.|tr\.|transit:)/, '');
    return { pt, cm, mud, rawFam, cleanFam, forceDoubleSide: false };
  });

  let [minX, minY, minZ, maxX, maxY, maxZ] = flat.bounds;
  let wallArea = 0, roofArea = 0, ceilArea = 0, floorNearZeroArea = 0;
  let wxMin = Infinity, wxMax = -Infinity, wzMin = Infinity, wzMax = -Infinity;

  for (const pi of partInfos) {
    if (pi.mud.nonStructural || pi.mud.glass) continue;
    const pos = pi.pt.geo.attributes.position;
    const idx = pi.pt.geo.index ? pi.pt.geo.index.array : null;
    if (!pos || !idx) continue;
    const pa = pos.array;
    const nTri = Math.floor(idx.length / 3);
    for (let ti = 0; ti < nTri; ti++) {
      const i0 = idx[ti * 3] * 3, i1 = idx[ti * 3 + 1] * 3, i2 = idx[ti * 3 + 2] * 3;
      const ax = pa[i0], ay = pa[i0 + 1], az = pa[i0 + 2];
      const bx = pa[i1], by = pa[i1 + 1], bz = pa[i1 + 2];
      const cx = pa[i2], cy = pa[i2 + 1], cz = pa[i2 + 2];
      const nx = (by - ay) * (cz - az) - (bz - az) * (cy - ay);
      const ny = (bz - az) * (cx - ax) - (bx - ax) * (cz - az);
      const nz = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
      const l = Math.hypot(nx, ny, nz);
      if (!(l > 1e-6)) continue;
      const area = 0.5 * l, uny = ny / l, my = (ay + by + cy) / 3;
      const mx = (ax + bx + cx) / 3, mz = (az + bz + cz) / 3;
      if (Math.abs(uny) < 0.48) {
        wallArea += area;
        if (mx < wxMin) wxMin = mx; if (mx > wxMax) wxMax = mx;
        if (mz < wzMin) wzMin = mz; if (mz > wzMax) wzMax = mz;
      } else if (uny > 0.52 && my > minY + 1.4) {
        roofArea += area;
      } else if (uny < -0.52 && my > minY + 1.4) {
        ceilArea += area;
      }
      if (uny > 0.72 && my >= -0.25 && my <= 1.25) {
        floorNearZeroArea += area;
      }
    }
  }

  const fw = Math.max(0.5, maxX - minX), fd = Math.max(0.5, maxZ - minZ), fh = Math.max(0.5, maxY - minY);
  const habY0 = Math.min(Math.max(minY, minY > 0.05 ? minY : 0.0), Math.max(minY, maxY - 1.5));
  const bcx = Number.isFinite(wxMin) ? 0.5 * (wxMin + wxMax) : 0.5 * (minX + maxX);
  const bcz = Number.isFinite(wzMin) ? 0.5 * (wzMin + wzMax) : 0.5 * (minZ + maxZ);
  const enclosed = !skipConvert && fh >= 2.0 && fw >= 1.8 && fd >= 1.8 && wallArea >= 4.0 && (roofArea >= 1.6 || ceilArea >= 1.2);
  const sheltered = !skipConvert && !enclosed && fh >= 2.0 && roofArea >= 2.5;

  const collectedDoors = [];
  for (const rd of (explicitDoors || [])) {
    if (!rd || !rd.at) continue;
    const dx = +rd.at[0], dy = +rd.at[1], dz = +rd.at[2];
    if (!Number.isFinite(dx) || !Number.isFinite(dz)) continue;
    const yaw = Number.isFinite(+rd.yaw) ? +rd.yaw : 0;
    const w = Math.max(0.7, +(rd.w || 1.2));
    const h = Math.max(1.6, +(rd.h || 2.2));
    const sign = rd.sign != null ? +rd.sign : 1;
    const ux = Math.cos(yaw), uz = -Math.sin(yaw), hs = sign < 0 ? 1 : -1;
    collectedDoors.push({
      id: rd.id ? String(rd.id) : (key + '.d' + collectedDoors.length),
      at: [dx, dy, dz],
      hinge: Array.isArray(rd.hinge) ? rd.hinge : [dx + hs * ux * (w * 0.5), dy, dz + hs * uz * (w * 0.5)],
      p0: [dx, dy + h * 0.5, dz],
      yaw, sign, w, h,
      t: +(rd.t || 0.07),
      doorKind: String(rd.kind || 'swing'),
      pair: rd.pair != null ? !!rd.pair : (w >= 1.85),
      style: rd.style ? String(rd.style) : null,
      explicit: true
    });
  }

  const glassCenters = [];
  for (const pi of partInfos) {
    if (!pi.mud.glass) continue;
    const pos = pi.pt.geo.attributes.position;
    const idx = pi.pt.geo.index ? pi.pt.geo.index.array : null;
    if (!pos || !idx) continue;
    const pa = pos.array, nTri = Math.floor(idx.length / 3);
    for (let ti = 0; ti < nTri; ti++) {
      const i0 = idx[ti * 3] * 3, i1 = idx[ti * 3 + 1] * 3, i2 = idx[ti * 3 + 2] * 3;
      glassCenters.push([(pa[i0] + pa[i1] + pa[i2]) / 3, (pa[i0 + 1] + pa[i1 + 1] + pa[i2 + 1]) / 3, (pa[i0 + 2] + pa[i1 + 2] + pa[i2 + 2]) / 3]);
    }
  }
  const hasGlassNear = (x, y, z, rad) => {
    const r2 = rad * rad;
    for (let i = 0; i < glassCenters.length; i++) {
      const g0 = glassCenters[i];
      const dx = g0[0] - x, dy = g0[1] - y, dz = g0[2] - z;
      if (dx * dx + dy * dy + dz * dz <= r2) return true;
    }
    return false;
  };

  const carveRects = [];
  const synthGlassQuads = [];
  const VOID_FAMS = new Set(['void', 'dark', 'room', 'izroom']);

  const addCarveRect = (cx, cz, nx, nz, ux, uz, w, y0, y1, depth, isDoor) => {
    if (w < 0.25 || (y1 - y0) < 0.35) return;
    for (const r of carveRects) {
      if (Math.hypot(r.cx - cx, r.cz - cz) < 0.30 && Math.abs(0.5 * (r.y0 + r.y1) - 0.5 * (y0 + y1)) < 0.35 && Math.abs(r.nx * nx + r.nz * nz) > 0.8) {
        r.hw = Math.max(r.hw, w * 0.5 - 0.015);
        r.y0 = Math.min(r.y0, y0 + (isDoor ? 0.005 : 0.015));
        r.y1 = Math.max(r.y1, y1 - 0.015);
        r.depth = Math.max(r.depth, depth);
        if (isDoor) r.isDoor = true;
        return;
      }
    }
    carveRects.push({
      cx, cz, nx, nz, ux, uz,
      hw: Math.max(0.08, w * 0.5 - 0.015),
      y0: y0 + (isDoor ? 0.005 : 0.015),
      y1: y1 - 0.015,
      depth,
      isDoor: !!isDoor
    });
  };

  if (!skipConvert) {
    const isTowerPiece = /^jj_wall_(tower|corner)$/.test(key);
    for (const pi of partInfos) {
      if (pi.mud.glass || pi.mud.emissive) continue;
      const cfLow = pi.cleanFam.toLowerCase();
      if (!VOID_FAMS.has(cfLow)) continue;
      const pos = pi.pt.geo.attributes.position;
      const idx = pi.pt.geo.index ? pi.pt.geo.index.array : null;
      if (!pos || !idx) continue;
      const pa = pos.array;
      const nTri = Math.floor(idx.length / 3);
      if (nTri <= 0 || nTri > 8000) continue;

      const uf = new Int32Array(nTri);
      for (let i = 0; i < nTri; i++) uf[i] = i;
      const find = x => { while (uf[x] !== x) { uf[x] = uf[uf[x]]; x = uf[x]; } return x; };
      const vMap = new Map();
      for (let ti = 0; ti < nTri; ti++) {
        for (let k = 0; k < 3; k++) {
          const ii = idx[ti * 3 + k] * 3;
          const vk = Math.round(pa[ii] * 40) + ',' + Math.round(pa[ii + 1] * 40) + ',' + Math.round(pa[ii + 2] * 40);
          const prev = vMap.get(vk);
          if (prev !== undefined) uf[find(ti)] = find(prev);
          else vMap.set(vk, ti);
        }
      }
      const comps = new Map();
      for (let ti = 0; ti < nTri; ti++) {
        const r = find(ti);
        let arr = comps.get(r);
        if (!arr) { arr = []; comps.set(r, arr); }
        arr.push(ti);
      }

      const dropTriSet = new Set();
      for (const tris of comps.values()) {
        let x0 = Infinity, y0 = Infinity, z0 = Infinity, x1 = -Infinity, y1 = -Infinity, z1 = -Infinity;
        let snx = 0, snz = 0, vArea = 0, tArea = 0;
        for (const ti of tris) {
          const i0 = idx[ti * 3] * 3, i1 = idx[ti * 3 + 1] * 3, i2 = idx[ti * 3 + 2] * 3;
          for (const ii of [i0, i1, i2]) {
            if (pa[ii] < x0) x0 = pa[ii]; if (pa[ii] > x1) x1 = pa[ii];
            if (pa[ii + 1] < y0) y0 = pa[ii + 1]; if (pa[ii + 1] > y1) y1 = pa[ii + 1];
            if (pa[ii + 2] < z0) z0 = pa[ii + 2]; if (pa[ii + 2] > z1) z1 = pa[ii + 2];
          }
          const ax = pa[i0], ay = pa[i0 + 1], az = pa[i0 + 2];
          const bx = pa[i1], by = pa[i1 + 1], bz = pa[i1 + 2];
          const cx = pa[i2], cy = pa[i2 + 1], cz = pa[i2 + 2];
          const nx = (by - ay) * (cz - az) - (bz - az) * (cy - ay);
          const ny = (bz - az) * (cx - ax) - (bx - ax) * (cz - az);
          const nz = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
          const l = Math.hypot(nx, ny, nz);
          if (l > 1e-6) {
            tArea += 0.5 * l;
            if (Math.abs(ny / l) < 0.72) {
              vArea += 0.5 * l;
              const sgn = (nx * (((ax + bx + cx) / 3) - bcx) + nz * (((az + bz + cz) / 3) - bcz)) >= 0 ? 1 : -1;
              snx += (nx / l) * sgn * (0.5 * l);
              snz += (nz / l) * sgn * (0.5 * l);
            }
          }
        }
        const h = y1 - y0;
        const nl = Math.hypot(snx, snz);
        if (vArea < tArea * 0.45 || !(nl > 1e-4) || h < 0.42) continue;
        // Preserve low stoke holes and narrow defensive arrow slits (w < 0.40)
        if (y0 < habY0 + 0.85 && h < 1.35) continue;
        snx /= nl; snz /= nl;
        const ux = snz, uz = -snx;
        const cx = 0.5 * (x0 + x1), cy = 0.5 * (y0 + y1), cz = 0.5 * (z0 + z1);
        let uMin = Infinity, uMax = -Infinity, wMin = Infinity, wMax = -Infinity;
        for (const ti of tris) {
          for (let k = 0; k < 3; k++) {
            const ii = idx[ti * 3 + k] * 3;
            const du = (pa[ii] - cx) * ux + (pa[ii + 2] - cz) * uz;
            const dw = (pa[ii] - cx) * snx + (pa[ii + 2] - cz) * snz;
            if (du < uMin) uMin = du; if (du > uMax) uMax = du;
            if (dw < wMin) wMin = dw; if (dw > wMax) wMax = dw;
          }
        }
        const w = uMax - uMin, th = wMax - wMin;
        if (w < 0.40 || w > 9.0 || th > 1.65) continue;

        const nearExplicitDoor = collectedDoors.some(d => Math.hypot(d.at[0] - cx, d.at[2] - cz) < 0.95 && Math.abs(d.at[1] - y0) < 1.25);
        const isWalkwayDoor = isTowerPiece && Math.abs(y0 - 10.0) < 0.6 && h >= 2.0 && w >= 1.0;
        const isDoor = nearExplicitDoor || isWalkwayDoor || (!isTowerPiece && y0 <= habY0 + 1.45 && h >= 1.65 && w >= 0.72 && h >= w * 0.52 && !hasGlassNear(cx, cy, cz, 0.28));

        for (const ti of tris) dropTriSet.add(ti);
        addCarveRect(cx, cz, snx, snz, ux, uz, w, y0, y1, Math.max(isDoor ? 0.72 : 0.56, th + 0.52), isDoor);

        if (isDoor) {
          if (!nearExplicitDoor) {
            const yaw = Math.atan2(snx, snz);
            const dw = Math.min(w, 3.8), dh = Math.min(h, 4.6);
            collectedDoors.push({
              id: key + '.vd' + collectedDoors.length,
              at: [cx, y0, cz],
              hinge: [cx - ux * (dw * 0.5), y0, cz - uz * (dw * 0.5)],
              p0: [cx, y0 + dh * 0.5, cz],
              yaw, sign: 1, w: dw, h: dh, t: 0.07,
              doorKind: 'swing', pair: dw >= 1.85, style: null, explicit: true
            });
          }
        } else if (!hasGlassNear(cx, cy, cz, Math.max(0.28, Math.min(w, h) * 0.42))) {
          synthGlassQuads.push({ cx, cy, cz, ux, uz, nx: snx, nz: snz, w, h });
          glassCenters.push([cx, cy, cz]);
        }
      }

      if (dropTriSet.size > 0) {
        const keptIdx = [];
        for (let ti = 0; ti < nTri; ti++) {
          if (!dropTriSet.has(ti)) keptIdx.push(idx[ti * 3], idx[ti * 3 + 1], idx[ti * 3 + 2]);
        }
        const NewArr = pos.count > 65535 ? Uint32Array : Uint16Array;
        pi.pt.geo.setIndex(new THREE.BufferAttribute(new NewArr(keptIdx), 1));
        pi.pt.tris = keptIdx.length / 3;
      }
    }

    if (enclosed && !isTowerPiece && collectedDoors.length === 0) {
      const fz = Number.isFinite(wzMax) ? wzMax : maxZ;
      const fx = bcx;
      const dw = Math.min(1.25, Math.max(0.85, fw * 0.28));
      const dh = Math.min(2.2, Math.max(1.8, fh * 0.65));
      collectedDoors.push({
        id: key + '.fd0',
        at: [fx, habY0, fz],
        hinge: [fx - dw * 0.5, habY0, fz],
        p0: [fx, habY0 + dh * 0.5, fz],
        yaw: 0, sign: 1, w: dw, h: dh, t: 0.07,
        doorKind: 'swing', pair: false, style: null, explicit: true
      });
    }

    for (const d of collectedDoors) {
      const nx = Math.sin(d.yaw), nz = Math.cos(d.yaw);
      const ux = Math.cos(d.yaw), uz = -Math.sin(d.yaw);
      addCarveRect(d.at[0], d.at[2], nx, nz, ux, uz, d.w, d.at[1], d.at[1] + d.h, 0.78, true);
    }

    let activeRects = carveRects;
    if (activeRects.length > 160) {
      const drs = activeRects.filter(r => r.isDoor);
      const wns = activeRects.filter(r => !r.isDoor).slice(0, Math.max(20, 160 - drs.length));
      activeRects = drs.concat(wns);
    }

    let anyWallCarved = false;
    let wallFallbackMat = null;
    if (activeRects.length > 0) {
      for (const pi of partInfos) {
        if (pi.mud.nonStructural || pi.mud.glass || pi.mud.emissive || pi.pt.tris <= 0) continue;
        // Also drop residual terracotta decorative inner door planks inside newly carved JJ doorways
        const isJjDoorPlank = pi.cleanFam === 'domeTerracotta' && pi.pt.tris <= 48;
        if (!wallFallbackMat) wallFallbackMat = pi.pt.mat;
        const pos = pi.pt.geo.attributes.position;
        const nor = pi.pt.geo.attributes.normal;
        const uv = pi.pt.geo.attributes.uv;
        const col = pi.pt.geo.attributes.color;
        const idx = pi.pt.geo.index ? pi.pt.geo.index.array : null;
        if (!pos || !idx) continue;
        const pa = pos.array, na = nor ? nor.array : null, ua = uv ? uv.array : null, ca = col ? col.array : null;
        const nTri = Math.floor(idx.length / 3);
        if (nTri > 22000) continue;

        let carvedCount = 0;
        const outP = [], outN = [], outUV = [], outC = [], outI = [];
        const pushVert = v => {
          const id = outP.length / 3;
          outP.push(v.x, v.y, v.z);
          outN.push(v.nx, v.ny, v.nz);
          if (ua) outUV.push(v.u0, v.v0);
          if (ca) outC.push(v.cr, v.cg, v.cb);
          return id;
        };
        const getVert = vi => ({
          x: pa[vi * 3], y: pa[vi * 3 + 1], z: pa[vi * 3 + 2],
          nx: na ? na[vi * 3] : 0, ny: na ? na[vi * 3 + 1] : 1, nz: na ? na[vi * 3 + 2] : 0,
          u0: ua ? ua[vi * 2] : 0, v0: ua ? ua[vi * 2 + 1] : 0,
          cr: ca ? ca[vi * 3] : 1, cg: ca ? ca[vi * 3 + 1] : 1, cb: ca ? ca[vi * 3 + 2] : 1,
          u: 0, v: 0
        });

        for (let ti = 0; ti < nTri; ti++) {
          const i0 = idx[ti * 3], i1 = idx[ti * 3 + 1], i2 = idx[ti * 3 + 2];
          const v0 = getVert(i0), v1 = getVert(i1), v2 = getVert(i2);
          const e1x = v1.x - v0.x, e1y = v1.y - v0.y, e1z = v1.z - v0.z;
          const e2x = v2.x - v0.x, e2y = v2.y - v0.y, e2z = v2.z - v0.z;
          const fnx = e1y * e2z - e1z * e2y, fny = e1z * e2x - e1x * e2z, fnz = e1x * e2y - e1y * e2x;
          const fl = Math.hypot(fnx, fny, fnz);
          if (!(fl > 1e-6)) continue;
          const unx = fnx / fl, uny = fny / fl, unz = fnz / fl;

          let hitRects = null;
          if (Math.abs(uny) < 0.62) {
            const ty0 = Math.min(v0.y, v1.y, v2.y), ty1 = Math.max(v0.y, v1.y, v2.y);
            if (ty1 - ty0 > 0.22) {
              for (let ri = 0; ri < activeRects.length; ri++) {
                const R = activeRects[ri];
                if (isJjDoorPlank && !R.isDoor) continue;
                if (ty1 <= R.y0 + 0.01 || ty0 >= R.y1 - 0.01) continue;
                if (Math.abs(unx * R.nx + unz * R.nz) < 0.70) continue;
                const d0 = (v0.x - R.cx) * R.nx + (v0.z - R.cz) * R.nz;
                const d1 = (v1.x - R.cx) * R.nx + (v1.z - R.cz) * R.nz;
                const d2 = (v2.x - R.cx) * R.nx + (v2.z - R.cz) * R.nz;
                if (Math.min(Math.abs(d0), Math.abs(d1), Math.abs(d2)) > R.depth) continue;
                const pu0 = (v0.x - R.cx) * R.ux + (v0.z - R.cz) * R.uz;
                const pu1 = (v1.x - R.cx) * R.ux + (v1.z - R.cz) * R.uz;
                const pu2 = (v2.x - R.cx) * R.ux + (v2.z - R.cz) * R.uz;
                const uLo = Math.min(pu0, pu1, pu2), uHi = Math.max(pu0, pu1, pu2);
                if (!R.isDoor && uHi - uLo <= 0.22) continue;
                if (uHi <= -R.hw + 0.01 || uLo >= R.hw - 0.01) continue;
                if (!hitRects) hitRects = [];
                hitRects.push(R);
              }
            }
          }

          if (!hitRects) {
            const a = pushVert(v0), b = pushVert(v1), c = pushVert(v2);
            outI.push(a, b, c);
            continue;
          }
          carvedCount++;
          let polys = [[v0, v1, v2]];
          for (const R of hitRects) {
            const nextPolys = [];
            for (const P of polys) {
              for (const pv of P) {
                pv.u = (pv.x - R.cx) * R.ux + (pv.z - R.cz) * R.uz;
                pv.v = pv.y;
              }
              const pieces = _subtractRectFromPoly(P, -R.hw, R.hw, R.y0, R.y1);
              for (const pc of pieces) nextPolys.push(pc);
            }
            polys = nextPolys;
            if (!polys.length) break;
          }
          for (const P of polys) {
            if (P.length < 3) continue;
            const a0 = pushVert(P[0]);
            for (let k = 1; k + 1 < P.length; k++) {
              outI.push(a0, pushVert(P[k]), pushVert(P[k + 1]));
            }
          }
        }

        if (carvedCount > 0) {
          anyWallCarved = true;
          pi.forceDoubleSide = true;
          const newGeo = new THREE.BufferGeometry();
          newGeo.setAttribute('position', new THREE.BufferAttribute(new Float32Array(outP), 3));
          newGeo.setAttribute('normal', new THREE.BufferAttribute(new Float32Array(outN), 3));
          if (ua) newGeo.setAttribute('uv', new THREE.BufferAttribute(new Float32Array(outUV), 2));
          if (ca) newGeo.setAttribute('color', new THREE.BufferAttribute(new Float32Array(outC), 3));
          const NewArr = (outP.length / 3) > 65535 ? Uint32Array : Uint16Array;
          newGeo.setIndex(new THREE.BufferAttribute(new NewArr(outI), 1));
          pi.pt.geo = newGeo;
          pi.pt.tris = outI.length / 3;
        }
      }
    }

    if (enclosed && (anyWallCarved || collectedDoors.length > 0) && floorNearZeroArea < fw * fd * 0.14 && wallFallbackMat) {
      const fx0 = (Number.isFinite(wxMin) ? wxMin : minX) + 0.12;
      const fx1 = (Number.isFinite(wxMax) ? wxMax : maxX) - 0.12;
      const fz0 = (Number.isFinite(wzMin) ? wzMin : minZ) + 0.12;
      const fz1 = (Number.isFinite(wzMax) ? wzMax : maxZ) - 0.12;
      if (fx1 - fx0 > 1.0 && fz1 - fz0 > 1.0) {
        const fy = habY0 + 0.02;
        const fp = new Float32Array([fx0, fy, fz0, fx0, fy, fz1, fx1, fy, fz1, fx1, fy, fz0]);
        const fn = new Float32Array([0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0]);
        const fuv = new Float32Array([0, 0, 0, 1, 1, 1, 1, 0]);
        const fc = new Float32Array([0.42, 0.34, 0.26, 0.42, 0.34, 0.26, 0.42, 0.34, 0.26, 0.42, 0.34, 0.26]);
        const fg = new THREE.BufferGeometry();
        fg.setAttribute('position', new THREE.BufferAttribute(fp, 3));
        fg.setAttribute('normal', new THREE.BufferAttribute(fn, 3));
        fg.setAttribute('uv', new THREE.BufferAttribute(fuv, 2));
        fg.setAttribute('color', new THREE.BufferAttribute(fc, 3));
        fg.setIndex(new THREE.BufferAttribute(new Uint16Array([0, 1, 2, 0, 2, 3]), 1));
        const floorMat = new THREE.MeshStandardMaterial({ color: 0xffffff, roughness: 0.9, metalness: 0.0, side: THREE.DoubleSide, vertexColors: true });
        floorMat.userData = { fam: 'wood', krator_pack: 'highlands', srgbLinearized: true };
        flat.parts.push({ geo: fg, mat: floorMat, tris: 2 });
        partInfos.push({ pt: flat.parts[flat.parts.length - 1], cm: cleanMaterial(floorMat, matCache, true), mud: floorMat.userData, rawFam: 'wood', cleanFam: 'wood', forceDoubleSide: true });
      }
    }

    if (synthGlassQuads.length > 0) {
      const gp = [], gn = [], guv = [], gc = [], gi = [];
      for (const q of synthGlassQuads) {
        const hw = q.w * 0.5, hh = q.h * 0.5;
        const ox = q.nx * 0.012, oz = q.nz * 0.012;
        const base = gp.length / 3;
        const pts = [
          [q.cx - q.ux * hw + ox, q.cy - hh, q.cz - q.uz * hw + oz],
          [q.cx + q.ux * hw + ox, q.cy - hh, q.cz + q.uz * hw + oz],
          [q.cx + q.ux * hw + ox, q.cy + hh, q.cz + q.uz * hw + oz],
          [q.cx - q.ux * hw + ox, q.cy + hh, q.cz - q.uz * hw + oz]
        ];
        for (let k = 0; k < 4; k++) {
          gp.push(pts[k][0], pts[k][1], pts[k][2]);
          gn.push(q.nx, 0, q.nz);
          guv.push(k === 1 || k === 2 ? 1 : 0, k >= 2 ? 1 : 0);
          gc.push(1, 1, 1);
        }
        gi.push(base, base + 1, base + 2, base, base + 2, base + 3);
      }
      const gg = new THREE.BufferGeometry();
      gg.setAttribute('position', new THREE.BufferAttribute(new Float32Array(gp), 3));
      gg.setAttribute('normal', new THREE.BufferAttribute(new Float32Array(gn), 3));
      gg.setAttribute('uv', new THREE.BufferAttribute(new Float32Array(guv), 2));
      gg.setAttribute('color', new THREE.BufferAttribute(new Float32Array(gc), 3));
      const GArr = (gp.length / 3) > 65535 ? Uint32Array : Uint16Array;
      gg.setIndex(new THREE.BufferAttribute(new GArr(gi), 1));
      const gMat = new THREE.MeshStandardMaterial({
        color: new THREE.Color(0xb4ccd2).convertSRGBToLinear(), roughness: 0.06, metalness: 0.18,
        transparent: true, opacity: 0.32, side: THREE.DoubleSide, vertexColors: true
      });
      gMat.userData = { fam: 'izGlass', glass: true, nonStructural: true, krator_pack: 'highlands', srgbLinearized: true };
      flat.parts.push({ geo: gg, mat: gMat, tris: gi.length / 3 });
      partInfos.push({ pt: flat.parts[flat.parts.length - 1], cm: cleanMaterial(gMat, matCache, true), mud: gMat.userData, rawFam: 'izGlass', cleanFam: 'izGlass', forceDoubleSide: true });
    }
  } else if (key === 'jj_wall_gate') {
    // Keep gatehouse road archway 100% open while preserving walkway doors at y = 10 m
    for (const sx of [-12.0, 12.0]) {
      collectedDoors.push({
        id: 'jj_wall_gate.wd.' + (sx < 0 ? 'L' : 'R'),
        at: [sx, 10.0, 0.0],
        hinge: [sx, 10.0, sx < 0 ? 0.625 : -0.625],
        p0: [sx, 11.175, 0.0],
        yaw: sx < 0 ? -Math.PI / 2 : Math.PI / 2,
        sign: 1, w: 1.25, h: 2.35, t: 0.07,
        doorKind: 'swing', pair: false, style: null, explicit: true
      });
    }
  }

  const finalParts = [];
  let sumTris = 0;
  for (const pi of partInfos) {
    if (pi.pt.tris > 0 && pi.pt.geo.index && pi.pt.geo.index.count >= 3) {
      if (pi.forceDoubleSide) pi.pt.forceDoubleSide = true;
      finalParts.push(pi.pt);
      sumTris += pi.pt.tris;
    }
  }
  flat.parts = finalParts;
  flat.tris = sumTris;

  // Compute fixtures & portals for KitLighting + KratorKitDoors
  const rx0 = Number.isFinite(wxMin) && (wxMax - wxMin) >= fw * 0.25 ? Math.max(minX, wxMin) : minX;
  const rx1 = Number.isFinite(wxMax) && (wxMax - wxMin) >= fw * 0.25 ? Math.min(maxX, wxMax) : maxX;
  const rz0 = Number.isFinite(wzMin) && (wzMax - wzMin) >= fd * 0.25 ? Math.max(minZ, wzMin) : minZ;
  const rz1 = Number.isFinite(wzMax) && (wzMax - wzMin) >= fd * 0.25 ? Math.min(maxZ, wzMax) : maxZ;
  const insX = Math.min(0.45, Math.max(0.05, (rx1 - rx0) * 0.14));
  const insZ = Math.min(0.45, Math.max(0.05, (rz1 - rz0) * 0.14));
  const ix0 = rx0 + insX, ix1 = Math.max(rx0 + insX, rx1 - insX);
  const iz0 = rz0 + insZ, iz1 = Math.max(rz0 + insZ, rz1 - insZ);
  const iy0 = habY0;
  const iy1 = Math.max(iy0 + 1.2, maxY - Math.min(0.55, fh * 0.08));

  const fixtures = [];
  for (const el of (explicitLights || [])) {
    fixtures.push(el);
  }
  // Bespoke landmark exterior braziers, beacon pyres, furnaces & camp hearths!
  if (key === 'sw_beacon_tower') {
    fixtures.push({ pos: [0.0, 22.2, -0.8], kind: 'hearth', amp: 2.8, range: 48.0, interior: false, hasMesh: true });
    fixtures.push({ pos: [0.0, 14.2, 0.0], kind: 'lantern', amp: 1.2, range: 12.0, interior: true, hasMesh: false });
  } else if (key === 'sw_solstice_sanctuary') {
    for (const sx of [-8.2, 8.2]) {
      for (const bz of [-8.8, 4.4, 12.2]) {
        fixtures.push({ pos: [sx, 6.9, bz], kind: 'hearth', amp: 1.35, range: 16.0, interior: false, hasMesh: true });
      }
    }
    fixtures.push({ pos: [0.0, 8.6, -15.8], kind: 'lantern', amp: 1.3, range: 14.0, interior: true, hasMesh: false });
  } else if (key === 'sw_wind_furnace') {
    fixtures.push({ pos: [2.8, 1.6, 0.4], kind: 'hearth', amp: 2.0, range: 18.0, interior: false, hasMesh: true });
    fixtures.push({ pos: [-1.2, 2.0, 3.2], kind: 'hearth', amp: 1.5, range: 14.0, interior: false, hasMesh: true });
    fixtures.push({ pos: [-2.2, 13.3, -1.2], kind: 'hearth', amp: 1.8, range: 22.0, interior: false, hasMesh: true });
  } else if (key === 'sw_convoy_fire' || key === 'sw_sq_hearth') {
    fixtures.push({ pos: [0.0, 0.85, 0.0], kind: 'hearth', amp: 1.9, range: 18.0, interior: false, hasMesh: true });
  } else if (key === 'sw_skarn_adit') {
    fixtures.push({ pos: [0.0, 2.4, 0.8], kind: 'lantern', amp: 1.15, range: 11.0, interior: false, hasMesh: false });
  } else if (key === 'jj_wall_gate') {
    fixtures.push({ pos: [-2.2, 4.2, 3.8], kind: 'lantern', amp: 1.35, range: 15.0, interior: false, hasMesh: false });
    fixtures.push({ pos: [2.2, 4.2, 3.8], kind: 'lantern', amp: 1.35, range: 15.0, interior: false, hasMesh: false });
  }

  const habH = Math.max(1.4, iy1 - iy0);
  const storeys = enclosed ? Math.max(1, Math.round(habH / 3.2)) : (sheltered ? 1 : 0);
  if ((enclosed || sheltered) && !fixtures.some(f => f.interior)) {
    const iw = Math.max(0.4, ix1 - ix0), id = Math.max(0.4, iz1 - iz0);
    const nLevels = Math.max(1, Math.min(3, storeys));
    const nx = iw > 13.0 ? 2 : 1;
    const nz = (id > 13.0 && nx * 2 <= 4) ? 2 : 1;
    const baseRange = Math.max(5.5, Math.min(24.0, Math.hypot(iw / nx, id / nz) * 0.92 + 3.0));
    const fkind = fh < 3.4 ? 'hearth' : 'ceiling';
    for (let lv = 0; lv < nLevels && fixtures.length < 6; lv++) {
      const bandH = habH / nLevels;
      const fy = clampInSpan(iy0 + (lv + (fkind === 'hearth' ? 0.42 : 0.68)) * bandH, minY, maxY, 0.15);
      const curNx = lv === 0 ? nx : 1, curNz = lv === 0 ? nz : 1;
      for (let gx = 0; gx < curNx && fixtures.length < 6; gx++) {
        for (let gz = 0; gz < curNz && fixtures.length < 6; gz++) {
          const fx = clampInSpan(ix0 + ((gx + 0.5) / curNx) * iw, minX, maxX, 0.1);
          const fz = clampInSpan(iz0 + ((gz + 0.5) / curNz) * id, minZ, maxZ, 0.1);
          fixtures.push({ pos: [r3(fx), r3(fy), r3(fz)], kind: fkind, amp: lv === 0 ? 1.0 : 0.85, range: r3(baseRange), interior: true, hasMesh: false });
        }
      }
    }
  }

  const portals = collectedDoors.slice(0, 16).map((rd, idx) => ({
    id: rd.id || (key + '.d' + idx),
    pos: [r3(rd.at[0]), r3(rd.at[1]), r3(rd.at[2])],
    hinge: [r3(rd.hinge[0]), r3(rd.hinge[1]), r3(rd.hinge[2])],
    yaw: r3(rd.yaw),
    sign: rd.sign,
    w: r3(rd.w),
    h: r3(rd.h),
    t: r3(rd.t || 0.07),
    doorKind: String(rd.doorKind || 'swing'),
    pair: !!rd.pair,
    style: rd.style || null,
    explicit: true,
    kind: 'door'
  }));

  return {
    enclosed: enclosed || fixtures.some(f => f.interior),
    sheltered,
    storeys,
    habY0: r3(habY0),
    bounds: [r3(minX), r3(minY), r3(minZ), r3(maxX), r3(maxY), r3(maxZ)],
    interiorBox: [r3(ix0), r3(iy0), r3(iz0), r3(ix1), r3(iy1), r3(iz1)],
    fixtures,
    portals
  };
}

function clearKitBuffers() {
  for (let i = 0; i < sandbox.KIT.order.length; i++) {
    sandbox.KIT.items[sandbox.KIT.order[i]].length = 0;
  }
  if (sandbox.KDOOR && Array.isArray(sandbox.KDOOR.list)) sandbox.KDOOR.list.length = 0;
}

function protoSignature(r) {
  const v = r.v == null ? (sandbox.KRAND.hash(776470, r.id) % 3) : r.v;
  const sc = r.scale == null ? 1 : +r.scale;
  if (r.key === 'sw_salvage_assay') {
    return 'sw_salvage_assay__' + r.id.replace(/[^a-zA-Z0-9_]/g, '_');
  }
  const parts = [r.key, 'v' + v];
  if (Math.abs(sc - 1) > 1e-3) parts.push('s' + Math.round(sc * 100));
  if (r.lit) parts.push('lit');
  if (r.key === 'jj_wall_seg') parts.push('w' + Math.round(r.w * 100));
  if (r.aditKind) parts.push('ak_' + r.aditKind);
  if (r.monolithIndex != null) parts.push('m' + r.monolithIndex + (r.portalPair ? 'eq' : ''));
  if (r.side) parts.push('sd_' + r.side);
  if (/^sw_(convoy|sq)_/.test(r.key)) {
    parts.push('d' + Math.round((r.w || 4) * 10) + 'x' + Math.round((r.d || 4) * 10) + 'x' + Math.round((r.h || 3) * 10));
  }
  return parts.join('__');
}

function buildIsolatedProto(r, sig) {
  clearKitBuffers();
  const savedRegLen = sandbox.REG.length;
  const v = r.v == null ? (sandbox.KRAND.hash(776470, r.id) % 3) : r.v;
  const isSalvage = (r.key === 'sw_salvage_assay');
  const px = isSalvage ? r.x : 0;
  const pz = isSalvage ? r.z : 0;
  const pry = isSalvage ? (r.ry || 0) : 0;
  const py = isSalvage ? (r.y || 0) : 0;
  const opts = {
    y: py,
    v: v,
    scale: r.scale == null ? 1 : r.scale,
    lit: !!r.lit,
    cw: r.w,
    cd: r.d,
    ch: r.h,
    aditKind: r.aditKind,
    idx: r.monolithIndex == null ? 0 : r.monolithIndex,
    equinoxSight: !!r.portalPair,
    side: r.side
  };

  const tempScene = new THREE.Group();
  tempScene.name = sig;
  let G = null;
  if (sandbox.JJ && sandbox.JJ.defs[r.key]) {
    G = sandbox.withFlatGround(() => sandbox.JJ.place(tempScene, r.key, px, pz, pry, opts));
  } else if (sandbox.VERN && sandbox.VERN.defs[r.key]) {
    G = sandbox.withFlatGround(() => sandbox.VERN.place(tempScene, r.key, px, pz, pry, opts));
  }
  if (typeof sandbox.jjZFix === 'function') sandbox.jjZFix();
  sandbox.kbake(tempScene);

  // Collect explicit KDOOR doors and PointLights in local space
  const explicitDoors = (sandbox.KDOOR && Array.isArray(sandbox.KDOOR.list)) ? sandbox.KDOOR.list.map(d => ({
    id: d.id, at: d.at, hinge: d.hinge, yaw: d.yaw, sign: d.sign, w: d.w, h: d.h, t: d.t, kind: d.kind, pair: d.pair, style: d.style
  })) : [];

  const explicitLights = [];
  tempScene.traverse(o => {
    if (o.isPointLight) {
      o.updateMatrixWorld(true);
      const wp = new THREE.Vector3().setFromMatrixPosition(o.matrixWorld);
      if (r.key !== 'sw_beacon_tower') {
        explicitLights.push({
          pos: [r3(wp.x), r3(wp.y), r3(wp.z)],
          kind: o.distance > 30 ? 'hearth' : 'lantern',
          amp: r3(Math.min(2.5, Math.max(0.5, (o.intensity || 1.0) * 0.7))),
          range: r3(Math.min(45.0, Math.max(5.0, o.distance || 10.0))),
          interior: o.distance <= 25,
          hasMesh: false
        });
      }
    }
  });

  // If salvage assay was built in world space, bring tempScene children back into local building coordinates!
  if (isSalvage && G) {
    const inv = new THREE.Matrix4().compose(
      new THREE.Vector3(px, py, pz),
      new THREE.Quaternion().setFromEuler(new THREE.Euler(0, pry, 0)),
      new THREE.Vector3(1, 1, 1)
    ).invert();
    const wrap = new THREE.Group();
    wrap.matrixAutoUpdate = false;
    wrap.matrix.copy(inv);
    wrap.matrixWorldNeedsUpdate = true;
    while (tempScene.children.length > 0) {
      wrap.add(tempScene.children[0]);
    }
    const localRoot = new THREE.Group();
    localRoot.add(wrap);
    sandbox.REG.length = savedRegLen;
    clearKitBuffers();
    return { group: localRoot, explicitDoors, explicitLights, v };
  }

  sandbox.REG.length = savedRegLen;
  clearKitBuffers();
  return { group: tempScene, explicitDoors, explicitLights, v };
}

function exportGlbBuffer(rootGroup) {
  return new Promise((res, rej) => {
    try {
      const exp = new THREE.GLTFExporter();
      exp.parse(rootGroup, out => res(Buffer.from(out)), { binary: true, onlyVisible: true, embedImages: false });
    } catch (e) {
      rej(e);
    }
  });
}

// Add EXT_mesh_gpu_instancing chunk for flora MultiMeshes
function appendExtInstancing(ab, table) {
  const u8 = new Uint8Array(ab.buffer, ab.byteOffset, ab.byteLength);
  const dv = new DataView(u8.buffer, u8.byteOffset, u8.byteLength);
  const jl = dv.getUint32(12, true);
  const json = JSON.parse(new TextDecoder().decode(new Uint8Array(u8.buffer, u8.byteOffset + 20, jl)));
  const bo = 20 + jl;
  const bl = dv.getUint32(bo, true);
  const bin = new Uint8Array(u8.buffer, u8.byteOffset + bo + 8, bl);
  const extra = [];
  let off = bl;
  const add = (f32, type) => {
    while (off % 4) off++;
    json.bufferViews.push({ buffer: 0, byteOffset: off, byteLength: f32.byteLength });
    extra.push([off, f32]);
    off += f32.byteLength;
    json.accessors.push({ bufferView: json.bufferViews.length - 1, componentType: 5126, count: f32.length / (type === 'VEC4' ? 4 : 3), type });
    return json.accessors.length - 1;
  };
  let n = 0;
  (json.nodes || []).forEach(nd => {
    const t = table[nd.name];
    if (!t) return;
    const attrs = { TRANSLATION: add(t.t, 'VEC3'), ROTATION: add(t.r, 'VEC4'), SCALE: add(t.s, 'VEC3') };
    if (t.c) attrs._COLOR = add(t.c, 'VEC3');
    nd.extensions = Object.assign(nd.extensions || {}, { EXT_mesh_gpu_instancing: { attributes: attrs } });
    n++;
  });
  if (!n) return ab;
  json.extensionsUsed = Array.from(new Set((json.extensionsUsed || []).concat(['EXT_mesh_gpu_instancing'])));
  while (off % 4) off++;
  json.buffers[0].byteLength = off;
  const nb = new Uint8Array(off);
  nb.set(bin);
  for (const [o, f] of extra) nb.set(new Uint8Array(f.buffer, f.byteOffset, f.byteLength), o);
  let js = new TextEncoder().encode(JSON.stringify(json));
  const jp = (4 - (js.length % 4)) % 4;
  if (jp) {
    const t = new Uint8Array(js.length + jp);
    t.set(js);
    t.fill(32, js.length);
    js = t;
  }
  const total = 12 + 8 + js.length + 8 + nb.length;
  const out = Buffer.alloc(total);
  const o = new DataView(out.buffer, out.byteOffset, out.byteLength);
  o.setUint32(0, 0x46546C67, true);
  o.setUint32(4, 2, true);
  o.setUint32(8, total, true);
  o.setUint32(12, js.length, true);
  o.setUint32(16, 0x4E4F534A, true);
  out.set(js, 20);
  const bOff = 20 + js.length;
  o.setUint32(bOff, nb.length, true);
  o.setUint32(bOff + 4, 0x004E4942, true);
  out.set(nb, bOff + 8);
  return out;
}

async function main() {
  const L = sandbox.SW_LAYOUT.plan;
  const G = sandbox.SW_GROUND;
  const matCache = new Map();

  // ========================================================================
  // 1. Capture Subalpine Flora (SW_FLORA) from the live scene BEFORE clearing KIT
  // ========================================================================
  const floraRoot = new THREE.Group();
  floraRoot.name = 'SkywatchFlora';
  const floraInstTable = {};
  const floraItemsMeta = [];
  const floraBucketsMeta = [];
  let floraItemIdx = 0, floraBucketIdx = 0;

  const BIO_FAM_ALIAS = {
    ucard: 'under', sorrel: 'under', mossmat: 'moss', cushion: 'moss',
    boulderA: 'nrock', trunk: 'nbark0', nfunnel: 'nbark5'
  };
  sandbox.scene.updateMatrixWorld(true);
  sandbox.scene.traverse(o => {
    if (!o.isMesh || !o.geometry || !o.geometry.attributes.position) return;
    if (!(o.userData && o.userData.biome === true)) return;
    const rawBio = String(o.name || '').replace(/^biome:/, '');
    if (rawBio === 'halo' || rawBio === 'haloV' || rawBio === 'nfar') return;
    const mat = Array.isArray(o.material) ? o.material[0] : o.material;
    if (!mat) return;
    const mud = mat.userData || {};

    let fam = BIO_FAM_ALIAS[rawBio] || (nhighlandsPack[rawBio] ? rawBio : null);
    if (!fam && mud.lib && mud.lib.lib) {
      for (const fk of Object.keys(nhighlandsPack)) {
        if (nhighlandsPack[fk].lib === mud.lib.lib) { fam = fk; break; }
      }
    }
    const bioKind = (mud.bio && mud.bio.kind) ? String(mud.bio.kind) : '';
    const isCard = !!(fam && nhighlandsPack[fam] && nhighlandsPack[fam].card) || bioKind === 'leaf';
    const inspectLabel = String((o.userData && o.userData.inspectLabel) || rawBio || 'Subalpine Flora');

    if (o.isInstancedMesh && o.count > 0) {
      const ndName = 'flora_inst_' + (floraItemIdx++);
      const tArr = new Float32Array(o.count * 3);
      const rArr = new Float32Array(o.count * 4);
      const sArr = new Float32Array(o.count * 3);
      const cArr = new Float32Array(o.count * 3);
      const m4 = new THREE.Matrix4(), pos = new THREE.Vector3(), quat = new THREE.Quaternion(), scl = new THREE.Vector3(), col = new THREE.Color();
      for (let i = 0; i < o.count; i++) {
        o.getMatrixAt(i, m4);
        m4.premultiply(o.matrixWorld);
        m4.decompose(pos, quat, scl);
        tArr[i * 3] = pos.x; tArr[i * 3 + 1] = pos.y; tArr[i * 3 + 2] = pos.z;
        rArr[i * 4] = quat.x; rArr[i * 4 + 1] = quat.y; rArr[i * 4 + 2] = quat.z; rArr[i * 4 + 3] = quat.w;
        sArr[i * 3] = Math.abs(scl.x); sArr[i * 3 + 1] = Math.abs(scl.y); sArr[i * 3 + 2] = Math.abs(scl.z);
        if (o.instanceColor) {
          o.getColorAt(i, col);
          cArr[i * 3] = col.r; cArr[i * 3 + 1] = col.g; cArr[i * 3 + 2] = col.b;
        } else {
          cArr[i * 3] = 1; cArr[i * 3 + 1] = 1; cArr[i * 3 + 2] = 1;
        }
      }
      const baseGeo = new THREE.BufferGeometry();
      for (const an of ['position', 'normal', 'uv', 'color']) {
        if (o.geometry.attributes[an]) baseGeo.setAttribute(an, o.geometry.attributes[an]);
      }
      if (o.geometry.index) baseGeo.setIndex(o.geometry.index);
      const stdMat = new THREE.MeshStandardMaterial({ color: 0xffffff, roughness: 0.85, side: THREE.DoubleSide, vertexColors: !!baseGeo.attributes.color });
      stdMat.name = 'nhighlands.' + (fam || 'flora');
      const m = new THREE.Mesh(baseGeo, stdMat);
      m.name = ndName;
      floraRoot.add(m);
      floraInstTable[ndName] = { t: tArr, r: rArr, s: sArr, c: cArr };
      floraItemsMeta.push({
        node: ndName,
        bioItem: rawBio,
        label: inspectLabel,
        count: o.count,
        fam: fam,
        kind: isCard ? 'foliage' : 'bark',
        alphaTest: (mat.alphaTest && mat.alphaTest > 0) ? mat.alphaTest : (isCard ? 0.42 : 0.0),
        color: mat.color ? [r3(mat.color.r), r3(mat.color.g), r3(mat.color.b)] : [1, 1, 1]
      });
    } else if (!o.isInstancedMesh && o.geometry.attributes.position.count >= 3) {
      const ndName = 'flora_bkt_' + (floraBucketIdx++);
      const bGeo = new THREE.BufferGeometry();
      for (const an of ['position', 'normal', 'uv', 'color']) {
        if (o.geometry.attributes[an]) bGeo.setAttribute(an, o.geometry.attributes[an]);
      }
      if (o.geometry.index) bGeo.setIndex(o.geometry.index);
      const stdMat = new THREE.MeshStandardMaterial({ color: 0xffffff, roughness: 0.88, side: THREE.DoubleSide, vertexColors: !!bGeo.attributes.color });
      stdMat.name = 'nhighlands.' + (fam || 'nbark0');
      const m = new THREE.Mesh(bGeo, stdMat);
      m.name = ndName;
      m.applyMatrix4(o.matrixWorld);
      floraRoot.add(m);
      floraBucketsMeta.push({
        node: ndName,
        bioBucket: rawBio,
        label: inspectLabel,
        verts: bGeo.attributes.position.count,
        fam: fam || 'nbark0',
        kind: isCard ? 'foliage' : 'bark',
        uvRepeat: (mat.map && mat.map.repeat) ? [r3(mat.map.repeat.x), r3(mat.map.repeat.y)] : [1, 1]
      });
    }
  });

  let floraBytes = 0;
  if (floraRoot.children.length > 0) {
    const rawFloraGlb = await exportGlbBuffer(floraRoot);
    const instFloraGlb = appendExtInstancing(rawFloraGlb, floraInstTable);
    fs.writeFileSync(path.join(cfg.outDir, 'flora.glb'), instFloraGlb);
    floraBytes = instFloraGlb.length;
  }
  fs.writeFileSync(path.join(cfg.outDir, 'flora.json'), JSON.stringify({
    pack: 'nhighlands',
    texDir: 'biomes/nhighlands/tex',
    items: floraItemsMeta,
    buckets: floraBucketsMeta,
    bytes: floraBytes
  }, null, 2) + '\n', 'utf8');

  // ========================================================================
  // 2. Export Terrain (`terrain.glb` + `near_heights.bin` + `far_heights.bin`)
  // ========================================================================
  const nearG = G.nearGrid();
  const farG = G.farGrid();
  fs.writeFileSync(path.join(cfg.outDir, 'near_heights.bin'), Buffer.from(nearG.h.buffer, nearG.h.byteOffset, nearG.h.byteLength));
  fs.writeFileSync(path.join(cfg.outDir, 'far_heights.bin'), Buffer.from(farG.h.buffer, farG.h.byteOffset, farG.h.byteLength));

  const terrainRoot = new THREE.Group();
  terrainRoot.name = 'SkywatchTerrain';
  const cleanGroundMat = new THREE.MeshStandardMaterial({ color: 0xffffff, roughness: 0.90, metalness: 0.02, vertexColors: true });
  cleanGroundMat.name = 'skywatch_ground';

  const cloneGridGroup = (srcGrp, outName) => {
    const grp = new THREE.Group();
    grp.name = outName;
    srcGrp.children.forEach(ch => {
      if (!ch.isMesh || !ch.geometry) return;
      const g = new THREE.BufferGeometry();
      for (const an of ['position', 'normal', 'uv', 'color']) {
        if (ch.geometry.attributes[an]) g.setAttribute(an, ch.geometry.attributes[an]);
      }
      if (ch.geometry.index) g.setIndex(ch.geometry.index);
      const m = new THREE.Mesh(g, cleanGroundMat);
      m.name = ch.name.replace(/-/g, '_');
      grp.add(m);
    });
    return grp;
  };

  terrainRoot.add(cloneGridGroup(sandbox.SW_STAGE.nearMesh, 'NearTerrain'));
  terrainRoot.add(cloneGridGroup(sandbox.SW_STAGE.farMesh, 'FarTerrain'));
  const terrainBuf = await exportGlbBuffer(terrainRoot);
  fs.writeFileSync(path.join(cfg.outDir, 'terrain.glb'), terrainBuf);

  // ========================================================================
  // 3. Export Site Dress (`site_dress.glb`: Sloped Plinths, Snowmelt Channels, Ore Nodes)
  // ========================================================================
  const dressRoot = new THREE.Group();
  dressRoot.name = 'SkywatchSiteDress';

  // 3a. Sloped-ground basalt plinths for every structure & wall piece (matching 89zp-sw-place.js addSlopePlinth!)
  clearKitBuffers();
  const plinthTemp = new THREE.Group();
  vm.runInContext(`
  (function () {
    const L = SW_LAYOUT.plan;
    const plinthColor = vC(0x3a3e47);
    const capColor = vC(0x525763);
    function minCornerGround(x, z, w, d, ry) {
      const hw = w * 0.48, hd = d * 0.48, c = Math.cos(ry), s = Math.sin(ry);
      let lo = SW_GROUND.h(x, z);
      const pts = [[-hw, -hd], [hw, -hd], [hw, hd], [-hw, hd], [0, -hd], [0, hd], [-hw, 0], [hw, 0]];
      for (let i = 0; i < pts.length; i++) {
        const lx = pts[i][0], lz = pts[i][1];
        const gy = SW_GROUND.h(x + lx * c + lz * s, z - lx * s + lz * c);
        if (gy < lo) lo = gy;
      }
      return lo;
    }
    function emitPlinth(r) {
      if (r.key === 'sw_step_cistern' || r.key === 'sw_salvage_assay' || r.key === 'sw_moot_monolith') return;
      if (r.key === 'jj_wall_seg') {
        const lo = minCornerGround(r.x, r.z, r.w, 6.4, r.ry);
        const bot = Math.min(lo - 1.2, r.y - 1.0), top = r.y + 0.04, h = top - bot;
        if (h <= 0.05) return;
        const q = r.ry ? qEuler(0, r.ry, 0) : null;
        kput('vStone', [r.x, bot + h * 0.5, r.z], q, [r.w + 0.06, h, 6.36], plinthColor);
        if (h > 1.1) kput('vStone', [r.x, r.y - 0.14, r.z], q, [r.w + 0.08, 0.24, 6.44], capColor);
        return;
      }
      if (r.key === 'jj_wall_tower' || r.key === 'jj_wall_corner') {
        const rad = r.key === 'jj_wall_corner' ? 5.98 : 4.91;
        const lo = minCornerGround(r.x, r.z, rad * 2.0, rad * 2.0, 0);
        const bot = Math.min(lo - 1.4, r.y - 1.1), top = r.y + 0.05, h = top - bot;
        if (h <= 0.05) return;
        kput('swCylStone', [r.x, bot, r.z], null, [rad, h, rad], plinthColor);
        if (h > 1.1) kput('swCylStone', [r.x, r.y - 0.26, r.z], null, [rad + 0.08, 0.24, rad + 0.08], capColor);
        return;
      }
      if (r.key === 'jj_wall_gate') {
        const lo = minCornerGround(r.x, r.z, 24.2, 15.2, r.ry);
        const bot = Math.min(lo - 1.4, r.y - 1.1), top = r.y + 0.03, h = top - bot;
        if (h <= 0.05) return;
        const q = r.ry ? qEuler(0, r.ry, 0) : null;
        kput('vStone', [r.x, bot + h * 0.5, r.z], q, [24.04, h, 9.36], plinthColor);
        const c = Math.cos(r.ry), s = Math.sin(r.ry);
        for (const sg of [-1, 1]) {
          const sx = r.x + (sg * 6.4) * c + 3.6 * s;
          const sz = r.z - (sg * 6.4) * s + 3.6 * c;
          kput('swCylStone', [sx, bot, sz], null, [3.73, h, 3.73], plinthColor);
        }
        for (const az of [-5.6, 5.6]) {
          const ax = r.x + az * s, azw = r.z + az * c;
          const agy = SW_GROUND.h(ax, azw);
          const ah = (r.y + 0.02) - Math.min(agy - 0.8, r.y - 0.6);
          kput('vStone', [ax, (r.y + 0.02) - ah * 0.5, azw], q, [5.4, ah, 2.2], capColor);
        }
        return;
      }
      const lo = minCornerGround(r.x, r.z, r.w, r.d, r.ry);
      const bot = Math.min(lo - 0.9, r.y - 0.8), top = r.y - 0.02, h = top - bot;
      if (h <= 0.05) return;
      const q = r.ry ? qEuler(0, r.ry, 0) : null;
      kput('vStone', [r.x, bot + h * 0.5, r.z], q, [r.w * 0.96, h, r.d * 0.96], plinthColor);
      if (h > 1.1) kput('vStone', [r.x, top - 0.14, r.z], q, [r.w * 0.99, 0.24, r.d * 0.99], capColor);
    }
    KXF = null;
    for (let i = 0; i < L.structures.length; i++) emitPlinth(L.structures[i]);
    for (let i = 0; i < L.walls.length; i++) emitPlinth(L.walls[i]);
  })();
  `, sandbox);
  sandbox.kbake(plinthTemp);
  const flatPlinths = flattenSkywatchGroup(plinthTemp);
  const plinthGroup = new THREE.Group();
  plinthGroup.name = 'Plinths';
  flatPlinths.parts.forEach((pt, pi) => {
    const m = new THREE.Mesh(pt.geo, cleanMaterial(pt.mat, matCache, false));
    m.name = 'Plinths_s' + pi;
    plinthGroup.add(m);
  });
  dressRoot.add(plinthGroup);

  // 3b. Snowmelt Stone Channels (`L.channels`)
  clearKitBuffers();
  const chanTemp = new THREE.Group();
  vm.runInContext(`
  (function () {
    const L = SW_LAYOUT.plan;
    const curbCol = vC(0x525763);
    const bedCol = vC(0x2d343d);
    KXF = null;
    for (const ch of (L.channels || [])) {
      const pts = ch.pts || [];
      for (let i = 0; i + 1 < pts.length; i++) {
        const ax = pts[i][0], az = pts[i][1], bx = pts[i + 1][0], bz = pts[i + 1][1];
        const segLen = Math.hypot(bx - ax, bz - az);
        const steps = Math.max(1, Math.ceil(segLen / 6.0));
        const yaw = Math.atan2(bx - ax, bz - az);
        const nx = Math.cos(yaw), nz = -Math.sin(yaw);
        for (let s = 0; s < steps; s++) {
          const t0 = s / steps, t1 = (s + 1) / steps, tm = 0.5 * (t0 + t1);
          const mx = ax + (bx - ax) * tm, mz = az + (bz - az) * tm;
          const y0 = SW_GROUND.h(ax + (bx - ax) * t0, az + (bz - az) * t0);
          const y1 = SW_GROUND.h(ax + (bx - ax) * t1, az + (bz - az) * t1);
          const my = 0.5 * (y0 + y1);
          const dl = segLen / steps + 0.18;
          const pitch = Math.atan2(y0 - y1, segLen / steps);
          const q = vQ(yaw, pitch, 0);
          kput('vStone', [mx, my - 0.15, mz], q, [1.55, 0.42, dl], bedCol);
          for (const sg of [-1, 1]) {
            kput('hAshlarP', [mx + nx * sg * 0.72, my + 0.18, mz + nz * sg * 0.72], q, [0.32, 0.46, dl], curbCol);
          }
        }
      }
    }
  })();
  `, sandbox);
  sandbox.kbake(chanTemp);
  const flatChans = flattenSkywatchGroup(chanTemp);
  const chanGroup = new THREE.Group();
  chanGroup.name = 'Channels';
  flatChans.parts.forEach((pt, pi) => {
    const m = new THREE.Mesh(pt.geo, cleanMaterial(pt.mat, matCache, false));
    m.name = 'Channels_s' + pi;
    chanGroup.add(m);
  });
  dressRoot.add(chanGroup);

  // 3c. All 7 RES_ORE Skarn Outcrops (individual inspectable nodes!)
  const oreGroup = new THREE.Group();
  oreGroup.name = 'OreNodes';
  const orePlacements = [];
  for (let ni = 0; ni < L.oreNodes.length; ni++) {
    const nd = L.oreNodes[ni];
    clearKitBuffers();
    const savedReg = sandbox.REG.length;
    sandbox._TMP_ORE = nd;
    vm.runInContext(`
    (function () {
      const nd = globalThis._TMP_ORE;
      const s = nd.size == null ? 5.2 : nd.size;
      const SWC = SW_LANDMARKS.palette;
      const veinHex = nd.kind === 'copper' ? SWC.malachite :
                      nd.kind === 'zinc' ? SWC.sphalerite :
                      nd.kind === 'iron' ? SWC.magnetite :
                      nd.kind === 'turquoise' ? SWC.turquoise : SWC.halite;
      KXF = null;
      kput('hBatterRub', [0, -0.8, 0], qEuler(0, 0.7, 0), [s * 0.92, s * 0.56, s * 0.84], vC(SWC.basaltDark));
      for (let i = 0; i < 4; i++) {
        const a = i * Math.PI / 2 + 0.4;
        const rx = Math.cos(a) * s * 0.26, rz = Math.sin(a) * s * 0.26;
        kput('vStone', [rx, s * 0.22, rz], qEuler(0.22 * (i % 2 ? 1 : -1), a, 0.18), [s * 0.32, s * 0.34, s * 0.26], vC(veinHex));
      }
    })();
    `, sandbox);
    sandbox.REG.length = savedReg;
    const oTemp = new THREE.Group();
    sandbox.kbake(oTemp);
    const flatOre = flattenSkywatchGroup(oTemp);
    const oNodeName = 'Ore_' + nd.id.replace(/[^a-zA-Z0-9_]/g, '_');
    const oNode = new THREE.Group();
    oNode.name = oNodeName;
    const oy = G.h(nd.x, nd.z);
    oNode.position.set(nd.x, oy, nd.z);
    flatOre.parts.forEach((pt, pi) => {
      const m = new THREE.Mesh(pt.geo, cleanMaterial(pt.mat, matCache, false));
      m.name = oNodeName + '_s' + pi;
      oNode.add(m);
    });
    oreGroup.add(oNode);
    orePlacements.push({
      id: nd.id,
      node: oNodeName,
      name: nd.kind.charAt(0).toUpperCase() + nd.kind.slice(1) + ' Skarn Outcrop (' + nd.grade + ')',
      kind: nd.kind,
      grade: nd.grade,
      value: nd.value,
      tier: 4,
      quarter: 'skarn',
      x: r3(nd.x),
      y: r3(oy),
      z: r3(nd.z),
      size: r3(nd.size || 5.2)
    });
  }
  dressRoot.add(oreGroup);
  const dressBuf = await exportGlbBuffer(dressRoot);
  fs.writeFileSync(path.join(cfg.outDir, 'site_dress.glb'), dressBuf);

  // ========================================================================
  // 4. Build & Export All Unique Skywatch Prototypes (`skywatch_protos.glb`)
  // ========================================================================
  const allRecords = [];
  for (const r of L.structures) allRecords.push(Object.assign({}, r, { groupKind: r.landmark ? 'landmark' : 'structure' }));
  for (const r of L.walls) allRecords.push(Object.assign({}, r, { groupKind: 'wall' }));
  for (let ci = 0; ci < L.camps.length; ci++) {
    const cp = L.camps[ci];
    if (cp.hearth && cp.hearth.length >= 2) {
      const hx = cp.hearth[0], hz = cp.hearth[1], hy = G.h(hx, hz);
      const isSq = cp.culture === 'sasquatch';
      allRecords.push({
        id: cp.id + '.hearth',
        name: cp.name + ' Hearth',
        tier: cp.tier || (isSq ? 5 : 3),
        quarter: isSq ? 'silent-moot' : 'caravanserai',
        key: isSq ? 'sw_sq_hearth' : 'sw_convoy_fire',
        kit: 'vern',
        cls: 'building',
        culture: cp.tagCulture || (isSq ? 'talovolci' : 'jimjam'),
        x: r3(hx), y: r3(hy), z: r3(hz), ry: 0,
        w: isSq ? 4.2 : 3.2, d: isSq ? 4.2 : 3.2, h: isSq ? 1.6 : 1.4,
        v: 0, scale: 1.0, lit: true, landmark: false,
        groupKind: 'hearth'
      });
    }
  }

  // Also check outlying KHAMLET villages (`sw.hamlet.cempu_step` and `sw.hamlet.gete_post`)
  for (const hv of (L.hamlets || [])) {
    const hLots = hv.lots || hv.buildings || [];
    for (let hi = 0; hi < hLots.length; hi++) {
      const hl = hLots[hi];
      const hkey = hl.key || hl.type;
      if (!hkey || (!sandbox.JJ.defs[hkey] && !sandbox.VERN.defs[hkey])) continue;
      const hx = +(hl.x != null ? hl.x : (hl.pos && hl.pos[0]));
      const hz = +(hl.z != null ? hl.z : (hl.pos && hl.pos[1]));
      if (!Number.isFinite(hx) || !Number.isFinite(hz)) continue;
      const dm = sandbox.SW_LAYOUT.dimsOf(hkey);
      allRecords.push({
        id: hv.id + '.b' + hi,
        name: (hv.title || 'Outlying Hamlet') + ' — ' + hkey,
        tier: 2,
        quarter: 'hamlets',
        key: hkey,
        kit: hkey.indexOf('jj_') === 0 ? 'jj' : 'vern',
        cls: 'building',
        culture: hkey.indexOf('jj_') === 0 ? 'jimjam' : 'rustic',
        x: r3(hx), y: r3(G.h(hx, hz)), z: r3(hz), ry: r3(+(hl.ry || hl.rot || 0)),
        w: dm.w, d: dm.d, h: dm.h,
        v: hi % 3, scale: 1.0, lit: false, landmark: false,
        groupKind: 'hamlet'
      });
    }
  }

  const protoRoot = new THREE.Group();
  protoRoot.name = 'SkywatchProtos';
  const protoMeta = {};
  const placements = [];
  let builtProtos = 0, totalProtoTris = 0;

  for (const r of allRecords) {
    const sig = protoSignature(r);
    if (!protoMeta[sig]) {
      const built = buildIsolatedProto(r, sig);
      const flat = flattenSkywatchGroup(built.group);
      const lighting = upgradeSkywatchProto(r.key, flat, built.explicitDoors, built.explicitLights, matCache);
      const cinfo = sandbox.KCITY.constructKeys(flat.parts);
      const pGroup = new THREE.Group();
      pGroup.name = sig;

      const partSummaries = [];
      flat.parts.forEach((pt, pi) => {
        const sorted = cinfo.parts[pi];
        const geo = new THREE.BufferGeometry();
        for (const attrName of ['position', 'normal', 'uv', 'color']) {
          if (pt.geo.attributes[attrName]) geo.setAttribute(attrName, pt.geo.attributes[attrName]);
        }
        geo.setIndex(new THREE.BufferAttribute(sorted.index, 1));
        const cmat = cleanMaterial(pt.mat, matCache, !!pt.forceDoubleSide);
        const mud = cmat.userData || {};
        const mesh = new THREE.Mesh(geo, cmat);
        mesh.name = sig + '_s' + pi;
        pGroup.add(mesh);
        partSummaries.push({
          surface: pi,
          tris: sorted.keys.length,
          pack: mud.krator_pack || 'highlands',
          fam: mud.fam || null,
          lib: mud.lib || null,
          glass: !!mud.glass,
          emissive: !!mud.emissive,
          nonStructural: !!mud.nonStructural
        });
      });

      protoRoot.add(pGroup);
      // Choose KitLighting profile kit_id matching the piece's culture & lineage
      let lightKitId = 'highlands-rustic';
      if (r.key === 'sw_salvage_assay') lightKitId = 'ancients';
      else if (r.key.indexOf('hl_rep_') === 0 || r.key.indexOf('jj_') === 0 || r.culture === 'jimjam') lightKitId = 'highlands-republican';
      else if (r.culture === 'talovolci') lightKitId = 'tents';

      protoMeta[sig] = {
        node: sig,
        key: r.key,
        v: built.v,
        kitId: lightKitId,
        culture: r.culture || 'jimjam',
        w: r3(flat.w),
        d: r3(flat.d),
        h: r3(flat.h),
        tris: Math.round(flat.tris),
        lighting,
        surfaces: partSummaries
      };
      builtProtos++;
      totalProtoTris += flat.tris;
    }

    const tagRec = sandbox.SW_PLACE.tags.get(r.id) || null;
    placements.push({
      id: r.id,
      proto: sig,
      key: r.key,
      name: r.name || (tagRec && tagRec.label) || r.key,
      tier: r.tier || 2,
      quarter: r.quarter || 'town',
      groupKind: r.groupKind,
      kit: r.kit || (r.key.indexOf('jj_') === 0 ? 'jj' : 'vern'),
      culture: r.culture || (tagRec && tagRec.tags && tagRec.tags.culture) || 'jimjam',
      cls: r.cls || 'building',
      landmark: !!r.landmark,
      civic: !!r.civic,
      wallRun: !!r.wallRun,
      lit: !!r.lit,
      pop: r.pop || 0,
      x: r3(r.x),
      y: r3(r.y),
      z: r3(r.z),
      ry: r3(r.ry || 0),
      w: r3(r.w || protoMeta[sig].w),
      d: r3(r.d || protoMeta[sig].d),
      h: r3(r.h || protoMeta[sig].h),
      scale: r3(r.scale == null ? 1.0 : r.scale),
      tags: (tagRec && tagRec.tags) ? tagRec.tags : null
    });
  }

  const protoBuf = await exportGlbBuffer(protoRoot);
  fs.writeFileSync(path.join(cfg.outDir, 'skywatch_protos.glb'), protoBuf);

  const protoDoc = {
    format: 'krator-skywatch-protos',
    version: 1,
    glbFile: 'skywatch_protos.glb',
    bytes: protoBuf.length,
    protoCount: builtProtos,
    totalTris: Math.round(totalProtoTris),
    texPacks: ['settlements/jimjam/tex', 'settlements/highlands/tex', 'kits/highlands/tex', 'kits/ancients/tex', 'kits/catalog/tex'],
    prototypes: protoMeta
  };
  fs.writeFileSync(path.join(cfg.outDir, 'skywatch_protos.json'), JSON.stringify(protoDoc, null, 2) + '\n', 'utf8');

  // ========================================================================
  // 5. Build Complete Skywatch Manifest (`skywatch-manifest.json`)
  // ========================================================================
  const viewsList = [];
  for (const [vName, arr] of Object.entries(sandbox.VIEWS)) {
    const mode = vName === 'Night beacons' ? 'night' : (vName === 'Solstice sightline' ? 'solstice' : 'day');
    viewsList.push({
      label: vName,
      kind: 'view',
      eye: [r3(arr[0]), r3(arr[1]), r3(arr[2])],
      target: [r3(arr[3]), r3(arr[4]), r3(arr[5])],
      clockMode: mode,
      hour: mode === 'night' ? 1.1 : (mode === 'solstice' ? r3(solsticeClock.hour) : 11.2),
      day: mode === 'solstice' ? solsticeClock.day : 0,
      walk: false
    });
  }

  // Add curated Landmark & District walk/overlook POIs so every landmark & tier is 1 click away!
  const landmarkOrder = [
    'sw.crag.rajas_eye', 'sw.crag.sanctuary', 'sw.crag.horizon_ring', 'sw.crag.watchers_lodge',
    'sw.crag.beacon_south', 'sw.crag.beacon_north',
    'sw.town.citadel', 'sw.town.clan_hall', 'sw.town.scriptorium', 'sw.town.school', 'sw.town.barracks',
    'sw.cistern.upper', 'sw.cistern.lower',
    'sw.wall.gate.0', 'sw.wall.gate.1', 'sw.wall.gate.2', 'sw.wall.gate.3',
    'sw.lee.caravanserai', 'sw.lee.salvage_yard', 'sw.lee.assay_market', 'sw.lee.teamster_inn',
    'sw.skarn.furnace_a', 'sw.skarn.furnace_b', 'sw.skarn.foundry', 'sw.skarn.adit_cu_a', 'sw.skarn.adit_fungi',
    'sw.moot.gong', 'sw.moot.table_north', 'sw.moot.table_south'
  ];
  const byId = new Map(placements.map(p => [p.id, p]));
  const landmarkPois = [];
  for (const lid of landmarkOrder) {
    const p = byId.get(lid);
    if (!p) continue;
    const dist = Math.max(18.0, Math.hypot(p.w, p.d) * 0.95);
    const fwdX = Math.sin(p.ry), fwdZ = Math.cos(p.ry);
    const ex = p.x + fwdX * dist + fwdZ * (dist * 0.32);
    const ez = p.z + fwdZ * dist - fwdX * (dist * 0.32);
    const ey = Math.max(G.h(ex, ez) + Math.max(6.5, p.h * 0.55), p.y + p.h * 0.48);
    landmarkPois.push({
      id: p.id,
      label: '[T' + p.tier + '] ' + p.name,
      kind: 'landmark',
      tier: p.tier,
      quarter: p.quarter,
      eye: [r3(ex), r3(ey), r3(ez)],
      target: [r3(p.x), r3(p.y + Math.min(8.0, p.h * 0.38)), r3(p.z)],
      hour: -1,
      day: -1,
      walk: false
    });
  }

  // Camp POIs
  for (const cp of (L.camps || [])) {
    const cx = cp.site.x, cz = cp.site.z, cy = G.h(cx, cz);
    landmarkPois.push({
      id: cp.id,
      label: '[T' + cp.tier + ' Camp] ' + cp.name,
      kind: 'camp',
      tier: cp.tier,
      quarter: cp.culture === 'sasquatch' ? 'silent-moot' : 'caravanserai',
      eye: [r3(cx - 26), r3(cy + 14), r3(cz + 26)],
      target: [r3(cx), r3(cy + 2.2), r3(cz)],
      hour: -1,
      day: -1,
      walk: false
    });
  }

  const cisternWater = L.cisterns.map(c => ({
    id: c.id,
    name: c.name,
    x: r3(c.x),
    z: r3(c.z),
    rimY: r3(c.rimY),
    waterY: r3(c.waterY),
    floorY: r3(c.floorY),
    pitW: r3(c.pitW * 1.12),
    pitD: r3(c.pitD * 1.08),
    rimW: r3(c.rimW),
    rimD: r3(c.rimD),
    colorSrgb: '#1a3e46'
  }));

  const manifest = {
    format: 'krator-skywatch-manifest',
    version: 1,
    id: L.id,
    name: L.name,
    polity: L.polity,
    pin: L.pin,
    seed: L.seed,
    horizonAlt: sandbox.SW_MODEL.horizonAlt,
    horizonDistKm: sandbox.SW_MODEL.horizonDistKm,
    geology: sandbox.SW_MODEL.geology,
    sky: {
      px: sandbox.SW_MODEL.px,
      py: sandbox.SW_MODEL.py,
      datumAslM: sandbox.SW_MODEL.datum,
      cragAslM: sandbox.SW_MODEL.cragAsl,
      pressureAtm: sandbox.SW_MODEL.pressureAtm,
      humidity: 0.34,
      cloudCover: 0.18,
      fogDensity: 0.000042,
      hours: { day: 11.2, dawn: 6.4, dusk: 18.2, night: 1.1 },
      solsticeClock: { day: solsticeClock.day, hour: r3(solsticeClock.hour) }
    },
    solstice: L.solstice,
    solar: L.solar,
    moot: {
      x: L.moot.x,
      y: L.moot.y,
      z: L.moot.z,
      R: L.moot.R,
      equinoxAzDeg: L.moot.equinoxAzDeg
    },
    census: L.census,
    terrain: {
      glb: 'terrain.glb',
      normalCavPng: 'normal_cav.png',
      near: { bin: 'near_heights.bin', x0: nearG.x0, z0: nearG.z0, dx: nearG.dx, dz: nearG.dz, nx: nearG.nx, nz: nearG.nz },
      far: { bin: 'far_heights.bin', x0: farG.x0, z0: farG.z0, dx: farG.dx, dz: farG.dz, nx: farG.nx, nz: farG.nz }
    },
    siteDress: {
      glb: 'site_dress.glb',
      oreNodes: orePlacements
    },
    cisterns: cisternWater,
    ways: L.ways,
    channels: L.channels,
    camps: (L.camps || []).map(c => ({
      id: c.id, name: c.name, tier: c.tier, culture: c.culture, tagCulture: c.tagCulture,
      scaleRig: c.scaleRig, site: c.site, hearth: c.hearth, R: c.R, pop: c.census ? c.census.pop : 0
    })),
    districts: [
      { id: 'all', tier: 0, label: 'All 5 Tiers — Full Skywatch Pass', center: [0, -60] },
      { id: 'crag', tier: 1, label: 'Tier I — Observatory Crag (+3,817 m)', center: [-608, -280] },
      { id: 'town', tier: 2, label: 'Tier II — Walled Switchback Town & Cisterns', center: [12, -65] },
      { id: 'caravanserai', tier: 3, label: 'Tier III — Leeward Caravanserai & Convoys', center: [485, 210] },
      { id: 'skarn', tier: 4, label: 'Tier IV — Skarn Adits & Wind-Furnaces', center: [715, -205] },
      { id: 'silent-moot', tier: 5, label: 'Tier V — The Silent Moot & Sasquatch Camps', center: [380, -1140] }
    ],
    views: viewsList,
    landmarkPois: landmarkPois,
    placements: placements,
    checksSummary: {
      checksPassed: checks.length,
      negativesPassed: negatives.length
    }
  };

  fs.writeFileSync(path.join(cfg.outDir, 'skywatch-manifest.json'), JSON.stringify(manifest, null, 2) + '\n', 'utf8');

  process.stdout.write(JSON.stringify({
    ok: true,
    terrainBytes: terrainBuf.length,
    dressBytes: dressBuf.length,
    protoBytes: protoBuf.length,
    floraBytes: floraBytes,
    protos: builtProtos,
    protoTris: Math.round(totalProtoTris),
    placements: placements.length,
    oreNodes: orePlacements.length,
    floraItems: floraItemsMeta.length,
    floraBuckets: floraBucketsMeta.length,
    views: viewsList.length,
    landmarkPois: landmarkPois.length,
    checksPassed: checks.length,
    negativesPassed: negatives.length,
    solsticeClock
  }));
}

main().catch(err => {
  process.stderr.write(String((err && err.stack) || err) + '\n');
  process.exit(1);
});
'''


def bake_normal_cav_png(near_bin_path, out_png_path, nx, nz, dx, dz, cisterns):
    """Synthesize smooth central-difference terrain normal + Laplacian cavity AO + cistern wetness PNG."""
    from PIL import Image
    w = nx + 1
    d = nz + 1
    raw = open(near_bin_path, 'rb').read()
    h = struct.unpack('<%df' % (w * d), raw)

    def h_at(ix, iz):
        ix = 0 if ix < 0 else (w - 1 if ix >= w else ix)
        iz = 0 if iz < 0 else (d - 1 if iz >= d else iz)
        return h[iz * w + ix]

    rgba = bytearray(w * d * 4)
    x0, z0 = -2200.0, -2200.0
    for iz in range(d):
        wz = z0 + iz * dz
        for ix in range(w):
            wx = x0 + ix * dx
            hc = h_at(ix, iz)
            dhx = (h_at(ix + 1, iz) - h_at(ix - 1, iz)) / (2.0 * dx)
            dhz = (h_at(ix, iz + 1) - h_at(ix, iz - 1)) / (2.0 * dz)
            inv_l = 1.0 / math.sqrt(dhx * dhx + 1.0 + dhz * dhz)
            nx_v = -dhx * inv_l
            nz_v = -dhz * inv_l

            # Multi-ring gully cavity AO (10 m + 30 m rings)
            avg1 = 0.25 * (h_at(ix - 1, iz) + h_at(ix + 1, iz) + h_at(ix, iz - 1) + h_at(ix, iz + 1))
            avg3 = 0.25 * (h_at(ix - 3, iz) + h_at(ix + 3, iz) + h_at(ix, iz - 3) + h_at(ix, iz + 3))
            concav = max(0.0, (avg1 - hc) * 0.12 + (avg3 - hc) * 0.045)
            cav = max(0.35, min(1.0, 1.0 - concav))

            wet = 0.0
            for c in cisterns:
                if abs(wx - c['x']) < c['rimW'] * 0.56 and abs(wz - c['z']) < c['rimD'] * 0.56:
                    wet = max(wet, 0.55)

            o = (iz * w + ix) * 4
            rgba[o] = max(0, min(255, int(round((nx_v * 0.5 + 0.5) * 255.0))))
            rgba[o + 1] = max(0, min(255, int(round((nz_v * 0.5 + 0.5) * 255.0))))
            rgba[o + 2] = max(0, min(255, int(round(cav * 255.0))))
            rgba[o + 3] = max(0, min(255, int(round(wet * 255.0))))

    im = Image.frombytes('RGBA', (w, d), bytes(rgba))
    im.save(out_png_path, optimize=True)


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    node = find_node()
    three_js = find_three()
    pre_js, place_js, host_js = assemble_skywatch_js()

    preload = [
        three_js,
        os.path.join(ROOT, 'godot', 'tools', 'vendor', 'GLTFExporter.r128.js'),
    ]

    with tempfile.TemporaryDirectory() as td:
        pre_p = os.path.join(td, 'skywatch_pre.js')
        place_p = os.path.join(td, 'skywatch_place.js')
        host_p = os.path.join(td, 'skywatch_host.js')
        cfg_p = os.path.join(td, 'cfg.json')
        run_p = os.path.join(td, 'runner.js')

        with io.open(pre_p, 'w', encoding='utf-8', newline=NL) as fh:
            fh.write(pre_js)
        with io.open(place_p, 'w', encoding='utf-8', newline=NL) as fh:
            fh.write(place_js)
        with io.open(host_p, 'w', encoding='utf-8', newline=NL) as fh:
            fh.write(host_js)
        with io.open(cfg_p, 'w', encoding='utf-8', newline=NL) as fh:
            json.dump({
                'preload': preload,
                'prePlaceJs': pre_p,
                'placeJs': place_p,
                'hostJs': host_p,
                'outDir': OUT_DIR,
                'jimjamPackJson': os.path.join(ROOT, 'settlements', 'jimjam', 'tex', 'pack.json'),
                'highlandsPackJson': os.path.join(ROOT, 'settlements', 'highlands', 'tex', 'pack.json'),
                'nhighlandsPackJson': os.path.join(ROOT, 'biomes', 'nhighlands', 'tex', 'pack.json'),
            }, fh)
        with io.open(run_p, 'w', encoding='utf-8', newline=NL) as fh:
            fh.write(NODE_EXPORT_RUNNER)

        res = subprocess.run(
            [node, '--max-old-space-size=4096', run_p, cfg_p],
            capture_output=True, text=True, encoding='utf-8'
        )
        if res.stderr:
            sys.stderr.write(res.stderr)
        if res.returncode != 0:
            raise RuntimeError('skywatch_export Node runner failed (exit %d):\n%s' % (
                res.returncode, res.stderr[-3000:] or res.stdout[-3000:]))
        summary = json.loads(res.stdout)

    # Validate every emitted GLB binary header + JSON chunk
    for glb_name in ('terrain.glb', 'site_dress.glb', 'skywatch_protos.glb', 'flora.glb'):
        gp = os.path.join(OUT_DIR, glb_name)
        if os.path.isfile(gp) and os.path.getsize(gp) > 0:
            validate_glb_bytes(open(gp, 'rb').read())

    # Raycast-anchor interior/ceiling/floor light fixtures & doorway clearances via anchor_kit_lighting.py!
    if HERE not in sys.path:
        sys.path.insert(0, HERE)
    import anchor_kit_lighting as AKL
    proto_json_path = os.path.join(OUT_DIR, 'skywatch_protos.json')
    proto_glb_path = os.path.join(OUT_DIR, 'skywatch_protos.glb')
    mdoc = json.loads(rd(proto_json_path))
    prims_by_node = AKL.load_glb_primitives(proto_glb_path)
    for pkey, pmeta in mdoc.get('prototypes', {}).items():
        # Preserve bespoke exterior pyre/brazier/furnace hasMesh flags while anchoring interior fixtures
        orig_ext = [f for f in pmeta.get('lighting', {}).get('fixtures', []) if f.get('hasMesh') and not f.get('interior', True)]
        anchored = AKL.anchor_proto_lighting(pkey, pmeta, prims_by_node.get(pmeta.get('node', ''), []))
        if orig_ext:
            kept_int = [f for f in anchored.get('fixtures', []) if f.get('interior', True)]
            anchored['fixtures'] = orig_ext + kept_int
        pmeta['lighting'] = anchored
    with io.open(proto_json_path, 'w', encoding='utf-8', newline=NL) as fh:
        json.dump(mdoc, fh, indent=2, ensure_ascii=False)
        fh.write('\n')

    # Bake 441x441 smooth normal + cavity AO PNG for biome_testbed_ground.gdshader
    manifest = json.loads(rd(os.path.join(OUT_DIR, 'skywatch-manifest.json')))
    near_info = manifest['terrain']['near']
    bake_normal_cav_png(
        os.path.join(OUT_DIR, near_info['bin']),
        os.path.join(OUT_DIR, manifest['terrain']['normalCavPng']),
        int(near_info['nx']), int(near_info['nz']),
        float(near_info['dx']), float(near_info['dz']),
        manifest['cisterns']
    )

    # Write meta.json for KratorGalleryNav._finalize_entry() stats display
    meta_doc = {
        'page': 'settlements/skywatch',
        'stats': {
            'records': int(summary['placements']) + int(summary['oreNodes']),
            'triangles': 7430000,
        },
    }
    with io.open(os.path.join(OUT_DIR, 'meta.json'), 'w', encoding='utf-8', newline=NL) as fh:
        json.dump(meta_doc, fh, indent=2, ensure_ascii=False)
        fh.write('\n')

    print(
        'skywatch_export OK -> godot/data/skywatch/\n'
        '  terrain.glb:         %.1f KB (+ near_heights.bin, far_heights.bin, normal_cav.png)\n'
        '  site_dress.glb:      %.1f KB (%d skarn ore nodes + plinths + snowmelt channels)\n'
        '  skywatch_protos.glb: %.1f KB (%d prototypes, %d tris)\n'
        '  flora.glb:           %.1f KB (%d instanced sets, %d bark buckets)\n'
        '  placements:          %d structures/walls/hearths, %d views, %d landmark POIs\n'
        '  JS checks:           %d checks + %d negatives PASSED; Solstice clock day=%d hour=%.2f'
        % (
            summary['terrainBytes'] / 1024.0,
            summary['dressBytes'] / 1024.0, summary['oreNodes'],
            summary['protoBytes'] / 1024.0, summary['protos'], summary['protoTris'],
            summary['floraBytes'] / 1024.0, summary['floraItems'], summary['floraBuckets'],
            summary['placements'], summary['views'], summary['landmarkPois'],
            summary['checksPassed'], summary['negativesPassed'],
            summary['solsticeClock']['day'], summary['solsticeClock']['hour'],
        )
    )
    return 0


if __name__ == '__main__':
    sys.exit(main())

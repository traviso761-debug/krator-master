#!/usr/bin/env python3
"""The Free Giants / Vrivolci building kit sealed in one closure (`VRK`) for another world's page
(`settlements/*`, `openworld/*`, `tools/kit_pack.py`), following `kits/shumari/kit_bundle.py` (`SMK`)."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
NL = '\n'

ENGINE_SKIP = (
    '00-head.html',
    '81-sky.js',
    '90-scene.js',
    '91-probe.js',
    '91f-furnish.js',
    '91i-interiors.js',
    '91n-night.js',
    '92-camera.js',
    '92-world.js',
    '93-anim.js',
    '99-host-take.js',
    '99-tail.html',
)


def rd(p):
    with open(p, encoding='utf-8') as fh:
        return fh.read()


def rel(p):
    return os.path.relpath(p, ROOT).replace(os.sep, '/')


def safe(js):
    return js.replace('</script', '<\\/script').replace('<script', '<\\x73cript')


def files(resources=False):
    sys.path.insert(0, HERE)
    import vrivolci as kvr
    sys.path.insert(0, os.path.join(ROOT, 'core', 'engine'))
    import engine as kengine

    fs = {
        '08-core-rand.js': os.path.join(ROOT, 'core', 'rand', '08-core-rand.js'),
        '10-core-modhouse.js': os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'),
        '38-symbols.js': os.path.join(ROOT, 'core', 'sockets', '38-symbols.js'),
    }
    fs.update({f: p for f, p in kengine.paths().items() if f.endswith('.js') and f not in ENGINE_SKIP})
    fs.update(kvr.paths())
    if resources:
        for f in ('42r-res-ore.js', '44r-res-nodes.js'):
            fs[f] = os.path.join(ROOT, 'kits', 'resources', 'src', f)
    return [fs[f] for f in sorted(fs)]


HEAD = r'''
var VRK_ERRS = [], VRK_WIN = {};
var window = new Proxy(globalThis.window || globalThis, {
  get: function (t, k) {
    if (Object.prototype.hasOwnProperty.call(VRK_WIN, k)) return VRK_WIN[k];
    var v = t[k];
    return typeof v === 'function' && !/^[A-Z]/.test(String(k)) ? v.bind(t) : v;
  },
  set: function (t, k, v) {
    VRK_WIN[k] = v;
    return true;
  }
});
var qs = new URLSearchParams((globalThis.location && globalThis.location.search) || '');
var buildWorld = function () { return null; }, WORLD = null;
var SVF = { WEALTH: {}, missing: {}, placed: [] };
function svfNewBatch() {}
function FURNISH() { return null; }
function FURNISH_HANG() { return null; }
function svfH(key, v, dflt) { return dflt; }
var KratorFurniture = {
  FURN_BY_KEY: {},
  has: function () { return false; },
  entryDims: function () { return { w: 1, d: 1, h: 1 }; },
  setDetail: function () {}
};
'''

TAIL = r'''
reportErr = function (m) {
  VRK_ERRS.push(String(m).slice(0, 600));
  if (typeof console !== 'undefined') console.error('VRK: ' + m);
};
(function () {
  if (typeof KMAT === 'undefined' || !KMAT || !KMAT.adapter) return;
  var recs = {};
  for (var k in MAT) {
    var fam = SV_LIB[k], L = fam && KMAT.mode === 'lib' && KMAT.packed ? KMAT.packed(KIT.pack, fam) : null;
    recs[k] = {
      id: KIT.pack + '.' + k,
      family: k,
      scale: [TILE[k] == null ? 1 : TILE[k], TILE[k] == null ? 1 : TILE[k]],
      tint: true,
      roughness: MAT[k].roughness === undefined ? 1 : MAT[k].roughness,
      metal: MAT[k].metalness == null ? 0 : MAT[k].metalness,
      specular: L ? L.specular : 0.5,
      breakup: L ? (L.breakup || null) : null,
      lib: L ? L.lib : null,
      doubleSided: MAT[k].side === THREE.DoubleSide,
      hook: [SV_CLOTH[k] ? 'cloth-flutter' : null, SV_CUT[k] ? 'cut-away' : null, k === 'glow' ? 'unlit flicker' : null].filter(Boolean).join('+') || null,
      note: L ? 'library set, tint keep ' + L.tint : 'vertex colour only'
    };
  }
  KMAT.adapter(KIT.pack, recs);
})();
function vrkFixtures(rec) {
  var f = { doors: [], windows: [], lamps: [], sockets: [] }, r3 = function (v) { return +v.toFixed(3); };
  (function walk(r) {
    if (!r) return;
    (r.doors || []).forEach(function (q) {
      f.doors.push({ x: r3(q.wx), y: r3(q.wy), z: r3(q.wz), yaw: +q.yaw.toFixed(4), w: q.w, h: q.h == null ? null : q.h, part: r.key });
    });
    (r.windows || []).forEach(function (q) {
      f.windows.push({ x: r3(q.wx), y: r3(q.wy), z: r3(q.wz), yaw: +q.yaw.toFixed(4), w: q.w, h: q.h, sill: q.sill, part: r.key });
    });
    (r.sockets || []).forEach(function (q) {
      f.sockets.push({ kind: q.kind, x: r3(q.x), y: r3(q.y), z: r3(q.z), ry: +q.ry.toFixed(4) });
    });
    (r.children || []).forEach(walk);
  })(rec);
  HALOS.forEach(function (H) {
    f.lamps.push({ x: r3(H.x), y: r3(H.y), z: r3(H.z), colour: [+H.r.toFixed(3), +H.g.toFixed(3), +H.b.toFixed(3)], big: !!H.big });
  });
  return f;
}
function vrkProto(key, v) {
  var d = DEFS[key];
  if (!d) return null;
  var G = new THREE.Group();
  G.name = key + '#' + (v | 0);
  GB = {}; GTARGET = GB; REG.length = 0; SV_LIFE.length = 0;
  halosReset(); SMOKES = []; GSTAT.tris = 0; SBS.length = 0; SB = null;
  resetCM();
  var rec = place(key, 0, 0, 0, { v: v | 0, dry: true });
  flushBuckets(GB, G, false);
  var fx = vrkFixtures(rec);
  G.userData = {
    key: key, v: v | 0, tris: Math.round(GSTAT.tris),
    w: d.w, d: d.d, h: d.h, giant: !!d.giant, dualScale: !!d.dualScale, vaultH: d.vaultH == null ? 0 : d.vaultH,
    doors: fx.doors, windows: fx.windows, sockets: fx.sockets, fixtures: fx
  };
  return G;
}
'''


def bundle(key='VRK', resources=False):
    ps = files(resources=resources)
    srcs = [rel(p) for p in ps]
    cat_js = ''.join('/* ---- %s ---- */%s%s%s;%s' % (rel(p), NL, rd(p), NL, NL) for p in ps)
    api = ('{ DEFS: DEFS, MAT: MAT, KIT: KIT, VR_TRADES: VR_TRADES, dims: vrDims, '
           'proto: vrkProto, errors: VRK_ERRS }')
    js = safe(
        '/* kits/vrivolci sealed kit bundle (kit_bundle.py): %d fragments */%s'
        'const %s = (function () {%s%s%s%sreturn %s;%s})();%s'
        'if (typeof globalThis !== "undefined") globalThis.%s = %s;%s'
        % (len(ps), NL, key, NL, HEAD, cat_js, TAIL, api, NL, NL, key, key, NL)
    )
    return js, srcs

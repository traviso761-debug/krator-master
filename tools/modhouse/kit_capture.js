/* tools/modhouse/kit_capture.js: any kit's modular houses on the draw list (core/modhouse/70-modhouse-drawlist.js; P7) through
   the kit's SEALED BUNDLE (tools/kit_pack.py: the kit read in place, one uniform proto(key, v, opt)), so a kit needs no
   recording frame of its own. The kit's real def draws the house in node on three.js, and what it drew is kept as data:

     core/engine kits (one bucket a material, merged in world space): every emit() is kept as it is made, before the merge:
       the base geometry (a unit box, a cylinder of n sides, a lathe...) and its matrix, colour and material key
     the Vernacular, Xanadu and catalog lineages (InstancedMesh an item): every instance, by its item's geometry and matrix
     any other mesh the def adds (doors, glass, KDOOR leaves): its geometry and its matrix; lights as lamps

   Each shape is a 'g' primitive: {k: 'g', g: geometry id, M: [12] (the 3x4 matrix, rows), c, m}, the geometry kept once a kit
   in the pack's library (positions, normals, indices; id = a hash of its content, so it is the same on every run). The material
   family m is read from the kit's material key (famOf below), so the bill and Godot's looks work as they do for Yuni.

   The house drawn is the record the def builds: the kit's engine E (its KMODHOUSE.create spec, found by name inside the bundle)
   has its house() wrapped, so the record is caught on the base draw and handed back for an edit (E.house returns the edited
   record while the def runs: the def's own options and seeding stay as they are).

     const C = require('./kit_capture.js');
     const K = C.load('kimr', 'KMMOD');              the bundle in a sandbox (built by kit_pack.py into .cache/modhouse-bundles)
     C.mods(K)                                       [{E: 'KMMOD', def: 'km-mod-lesser'}...]: the defs that draw one record
     C.adapter(K, {E, defs})                         an adapter for DL.pack (record(H) in place of a frame), the menu, the lib */
'use strict';
const path = require('path'), fs = require('fs'), vm = require('vm'), cp = require('child_process'), crypto = require('crypto');
const ROOT = path.join(__dirname, '..', '..');
const CACHE = path.join(ROOT, '.cache', 'modhouse-bundles');
const r4 = v => Math.round(v * 10000) / 10000, r3 = v => Math.round(v * 1000) / 1000;

/* ---------------------------------------------------------------- the sandbox (the mocks kit_pack.py's smoke runner uses) */
function mk2D() {
  const f = () => {};
  return { canvas: { width: 64, height: 64 }, fillStyle: '#000', strokeStyle: '#000', lineWidth: 1, globalAlpha: 1, font: '10px sans-serif',
    fillRect: f, clearRect: f, strokeRect: f, beginPath: f, closePath: f, moveTo: f, lineTo: f, bezierCurveTo: f, quadraticCurveTo: f, arc: f,
    arcTo: f, ellipse: f, rect: f, fill: f, stroke: f, clip: f, save: f, restore: f, translate: f, rotate: f, scale: f, setTransform: f,
    transform: f, fillText: f, strokeText: f, measureText: s => ({ width: String(s || '').length * 6 }), drawImage: f, putImageData: f,
    setLineDash: f, createLinearGradient: () => ({ addColorStop: f }), createRadialGradient: () => ({ addColorStop: f }), createPattern: () => ({}),
    createImageData: (w, h) => ({ width: w | 0, height: h | 0, data: new Uint8ClampedArray(Math.max(4, (w | 0) * (h | 0) * 4)) }),
    getImageData: (x, y, w, h) => ({ width: w | 0, height: h | 0, data: new Uint8ClampedArray(Math.max(4, (w | 0) * (h | 0) * 4)) }) };
}
class MockImage { constructor() { this.width = 16; this.height = 16; this.naturalWidth = 16; this.complete = true; this._src = ''; }
  set src(v) { this._src = v; if (typeof this.onload === 'function') this.onload(); } get src() { return this._src; }
  addEventListener() {} removeEventListener() {} }
function sandbox() {
  const el = () => ({ style: {}, appendChild() {}, setAttribute() {}, addEventListener() {}, classList: { add() {}, remove() {} }, textContent: '', innerHTML: '' });
  const S = { console: { log() {}, warn() {}, error() {}, info() {} },
    Math, Date, JSON, Object, Array, String, Number, Boolean, RegExp, Error, TypeError, RangeError, Map, Set, WeakMap, WeakSet, Promise, Symbol,
    Proxy, Reflect, ArrayBuffer, DataView, Int8Array, Uint8Array, Uint8ClampedArray, Int16Array, Uint16Array, Int32Array, Uint32Array,
    Float32Array, Float64Array, parseInt, parseFloat, isNaN, isFinite, encodeURIComponent, decodeURIComponent, setTimeout, clearTimeout,
    performance: { now: () => 0 }, addEventListener() {}, removeEventListener() {}, Image: MockImage, HTMLCanvasElement: function () {},
    HTMLImageElement: MockImage, location: { search: '', hash: '', pathname: '/', href: 'http://localhost/' }, navigator: { userAgent: 'node' },
    document: { createElement: t => String(t).toLowerCase() === 'canvas' ? { width: 64, height: 64, style: {}, getContext: mk2D, toDataURL: () => 'data:image/png;base64,' } : el(),
      createElementNS(_n, t) { return this.createElement(t); }, getElementById: el, querySelector: () => null, querySelectorAll: () => [],
      addEventListener() {}, body: { appendChild() {}, style: {} }, head: { appendChild() {} }, documentElement: { style: {} } } };
  S.globalThis = S; S.window = S; S.self = S;
  vm.createContext(S);
  vm.runInContext(fs.readFileSync(path.join(ROOT, 'kits', 'ancients', 'three.min.js'), 'utf8'), S, { filename: 'three.min.js' });
  vm.runInContext(fs.readFileSync(path.join(ROOT, 'core', 'kits', '10-core-kits.js'), 'utf8'), S, { filename: '10-core-kits.js' });
  return S;
}

/* ---------------------------------------------------------------- the bundle, built once by kit_pack.py, cached
   id: a kit_pack.py kit; spec: a kit_pack.py spec for a kit it does not list yet (sealed as listed ones are, under its id) */
function bundle(id, spec) {
  fs.mkdirSync(CACHE, { recursive: true });
  const f = path.join(CACHE, id + '.bundle.js');
  if (!fs.existsSync(f) || process.env.KCAP_REBUNDLE) {
    if (spec) {
      const py = 'import sys, json; sys.path.insert(0, sys.argv[1]); import kit_pack as k; s = json.loads(sys.argv[2]);\n' +
        'k.KITS.append(s); k.KIT_BY_ID[s["id"]] = s; js, _src = k.bundle(s["id"])\n' +
        'open(sys.argv[3], "w", encoding="utf-8", newline="\\n").write(js)';
      cp.execFileSync('python3', ['-c', py, path.join(ROOT, 'tools'), JSON.stringify(Object.assign({ id }, spec)), f], { stdio: ['ignore', 'ignore', 'inherit'] });
    } else cp.execFileSync('python3', [path.join(ROOT, 'tools', 'kit_pack.py'), '--bundle', id, '--out', CACHE], { stdio: ['ignore', 'ignore', 'inherit'] });
  }
  return fs.readFileSync(f, 'utf8');
}

/* the hooks, run inside the bundle's closure (so they see its lexical names): core/engine's emit and flushBuckets */
const HOOK = `
_HOST_ROOT.__KCAP = { ev: function (s) { return eval(s); } };
(function () { var C = _HOST_ROOT.__KCAP; C.rec = null;
 if (typeof emit === 'function' && typeof flushBuckets === 'function') {
  var _emit = emit, _flush = flushBuckets;
  emit = function (mk, geo, lm, col, uvm) {
   if (C.rec) { var m = CM.clone(); if (lm) m.multiply(lm);
    var k = mk; if (typeof GABLE_ALT !== 'undefined' && GABLE_ALT && GABLE_ALT_K[k]) k = GABLE_ALT_K[k];
    if (typeof MAT_ALT !== 'undefined' && MAT_ALT && MAT_VAR[k] && MAT[MAT_VAR[k][1]]) { var vv = MAT_VAR[k]; k = vv[MAT_ALT % vv.length]; }
    C.rec.push({ geo: geo, M: m, col: col, mk: k, tgt: GTARGET === GB }); }
   return _emit.apply(this, arguments); };
  flushBuckets = function () { var out = _flush.apply(this, arguments); if (out && out.forEach) out.forEach(function (o) { if (o && o.userData) o.userData.__kcapB = 1; }); return out; };
  C.engine = 'core'; } })();
`;
const CLOSE = '})(typeof globalThis !== "undefined" ? globalThis : window);';

/* load(id, E, o): the hooks go in the scope the engine E is declared in (a bundle may hold its kit in an inner closure), just
   after the fragment that declares it; failing that, before the closure's last return. o.after names an engine already in the
   bundle and o.inject lists repo files (a kit's tier the bundle leaves out: a frontier) read in at that same place, so they
   draw through the bundle's engine and materials; o.spec seals a kit kit_pack.py does not list (bundle above) */
function load(id, En, o) {
  o = o || {};
  let code = bundle(id, o.spec), cut = -1;
  const at0 = o.after || En;
  if (at0) { const m = new RegExp('(^|\\n)\\s*(const|var|let) ' + at0 + '\\s*=').exec(code);
    if (m) { const nx = code.indexOf('\n/* ---- ', m.index + 1), nx2 = code.indexOf('\n /* ---- ', m.index + 1);
      const ends = [nx, nx2].filter(x => x > 0); if (ends.length) cut = Math.min(...ends) + 1; } }
  if (cut < 0) { const at = code.lastIndexOf(CLOSE); if (at < 0) throw new Error(id + ': the bundle has no closing IIFE');
    const ret = code.lastIndexOf('\nreturn ', at); cut = ret > 0 && ret > at - 4000 ? ret + 1 : at; }
  /* o.patch: [file, find, replace] on an injected file's text, for a drawer that memoises its record past E.house */
  const txt = f => { let t = fs.readFileSync(path.join(ROOT, f), 'utf8');
    for (const [pf, a, b] of o.patch || []) if (pf === f) { if (t.indexOf(a) < 0) throw new Error(f + ': the patch text is gone: ' + a); t = t.split(a).join(b); }
    return t; };
  const inj = (o.inject || []).map(f => '/* ---- ' + f + ' (kit_capture) ---- */\n' + txt(f) + '\n').join('');
  code = code.slice(0, cut) + inj + HOOK + code.slice(cut);
  for (const [pf, a, b] of o.patch || []) if (pf === '*') { if (code.indexOf(a) < 0) throw new Error(id + ': the patch text is gone: ' + a); code = code.split(a).join(b); }
  const S = sandbox();
  vm.runInContext(code, S, { filename: id + '.bundle.js' });
  const api = S.KRATOR_KITS.getLoaded(id);
  if (!api) throw new Error(id + ': did not register on KRATOR_KITS');
  /* o.ev: statements run in the bundle's scope once it is built (a key filter lifted for a tier it leaves out) */
  for (const st of o.ev || []) S.__KCAP.ev(st);
  return { id, S, api, C: S.__KCAP, THREE: S.THREE, ev: s => S.__KCAP.ev(s) };
}

/* ---------------------------------------------------------------- the material family (the bill's goods, Godot's looks) */
const FAMS = [
  [/glass|win(clear|pane|dow)?$|^win|pane|glaze|lens|crystal/i, 'glass'], [/lamp|glow|flame|fire|ember|candle|lantern/i, 'lamp'],
  [/thatch|straw|reed|palm|frond|sod|turf|grass/i, 'thatch'], [/cloth|felt|rug|valance|awn|canvas|silk|hide|leather|tent|banner|flag|curtain|sail|mat$/i, 'cloth'],
  [/rope|cord|twine/i, 'rope'], [/iron|steel|metal|rust|tin|copper|bronze|brass|gold|silver|chain|nail|rivet|pipe/i, 'iron'],
  [/tile|mosaic|faience|glazed|ceram/i, 'tile'], [/basalt/i, 'basalt'], [/concrete|cement|ferro/i, 'concrete'],
  [/stone|rub|rock|marble|granite|slate|ashlar|cobble|flag|bone|shell|coral|laterite/i, 'stone'],
  [/plank|board|door|shutter|leaf/i, 'plank'], [/wood|timber|post|beam|viga|log|pole|stick|lath|bamboo|wicker|bark|rafter|frame/i, 'timber'],
  [/leaf|leafy|foliage|vine|moss|plant/i, 'leafy'], [/dark|void|shadow|soot|black/i, 'dark'],
  [/wash|plaster|render|stucco|lime|paint/i, 'plaster'], [/adobe|mud|earth|clay|loess|rammed|cob|brick|daub|dung/i, 'adobe']];
function famOf(key) { const k = String(key || ''); for (const [re, f] of FAMS) if (re.test(k)) return f; return 'plaster'; }

/* ---------------------------------------------------------------- the geometry library */
/* a geometry (or one group of it) as a library entry, NORMALISED: centred on its bounding box and scaled to a unit box on every
   axis it spans, so every box of the kit is one entry and the size goes in the matrix (fold = [cx, cy, cz, sx, sy, sz]).
   Normals are carried over (S n, renormalised); Godot draws them through the matrix's inverse transpose */
function geoEntry(THREE, geo, group) {
  const P = geo.attributes.position, N = geo.attributes.normal, I = geo.index;
  const s = group ? group.start : 0, n = group ? group.count : (I ? I.count : P.count), idx = [];
  for (let i = s; i < s + n; i++) idx.push(I ? I.getX(i) : i);
  const mn = [1e9, 1e9, 1e9], mx = [-1e9, -1e9, -1e9];
  for (const q of idx) { const p = [P.getX(q), P.getY(q), P.getZ(q)]; for (let k = 0; k < 3; k++) { if (p[k] < mn[k]) mn[k] = p[k]; if (p[k] > mx[k]) mx[k] = p[k]; } }
  const c = [0, 1, 2].map(k => (mn[k] + mx[k]) / 2), sc = [0, 1, 2].map(k => mx[k] - mn[k] > 1e-5 ? mx[k] - mn[k] : 1);
  const map = new Map(), v = [], nn = [], ii = [];
  for (const q of idx) { let j = map.get(q); if (j == null) { j = map.size; map.set(q, j);
    v.push(r4((P.getX(q) - c[0]) / sc[0]), r4((P.getY(q) - c[1]) / sc[1]), r4((P.getZ(q) - c[2]) / sc[2]));
    if (N) { const a = N.getX(q) * sc[0], b = N.getY(q) * sc[1], d = N.getZ(q) * sc[2], l = Math.hypot(a, b, d) || 1; nn.push(r3(a / l), r3(b / l), r3(d / l)); } else nn.push(0, 1, 0); }
    ii.push(j); }
  let vol = 0; for (let t = 0; t + 2 < ii.length; t += 3) { const a = ii[t] * 3, b = ii[t + 1] * 3, cc = ii[t + 2] * 3;
    vol += (v[a] * (v[b + 1] * v[cc + 2] - v[b + 2] * v[cc + 1]) - v[a + 1] * (v[b] * v[cc + 2] - v[b + 2] * v[cc]) + v[a + 2] * (v[b] * v[cc + 1] - v[b + 1] * v[cc])) / 6; }
  const body = { v, n: nn, i: ii };
  const id = 'g' + crypto.createHash('sha1').update(JSON.stringify(body)).digest('hex').slice(0, 10);
  return { id, fold: c.concat(sc), body: Object.assign(body, { vol: r4(Math.abs(vol)), tris: ii.length / 3 }) };
}

/* ---------------------------------------------------------------- one draw: the def, captured */
/* colours: three r128 shades in LINEAR light (core/shader/06b-core-kcolor.js): a material's or an instance's THREE.Color is linear,
   a number handed to core/engine's emit() is a display (sRGB) hex it converts (27-mat.js hc). The product is taken in linear
   and handed to Godot as a display hex, which is what an albedo colour is there */
const toLin = c => c < 0.04045 ? c * 0.0773993808 : Math.pow(c * 0.9478672986 + 0.0521327014, 2.4);
const toSRGB = c => c < 0.0031308 ? c * 12.92 : 1.055 * Math.pow(c, 0.41666) - 0.055;
function linOf(c) { if (c == null) return [1, 1, 1]; if (typeof c === 'number') return [(c >> 16) & 255, (c >> 8) & 255, c & 255].map(x => toLin(x / 255));
  if (c.isColor) return [c.r, c.g, c.b]; return [1, 1, 1]; }
function dispHex(...ls) { const o = [1, 1, 1]; for (const l of ls) for (let k = 0; k < 3; k++) o[k] *= l[k];
  const b = o.map(x => Math.max(0, Math.min(255, Math.round(toSRGB(Math.max(0, Math.min(1, x))) * 255)))); return (b[0] << 16) | (b[1] << 8) | b[2]; }
const M12 = m => { const e = m.elements; return [e[0], e[4], e[8], e[12], e[1], e[5], e[9], e[13], e[2], e[6], e[10], e[14]].map(r4); };
const det3 = M => M[0] * (M[5] * M[10] - M[6] * M[9]) - M[1] * (M[4] * M[10] - M[6] * M[8]) + M[2] * (M[4] * M[9] - M[5] * M[8]);

function makeDrawer(K, o) {
  const THREE = K.THREE, C = K.C, lib = o.lib, geoIds = new WeakMap();
  const libOf = (geo, group, gi) => { let per = geoIds.get(geo); if (!per) geoIds.set(geo, per = {});
    const k = gi == null ? '-' : gi; if (per[k]) return per[k];
    const e = geoEntry(THREE, geo, group); if (!lib[e.id]) lib[e.id] = e.body;
    const f = e.fold, T = new THREE.Matrix4().makeTranslation(f[0], f[1], f[2]).multiply(new THREE.Matrix4().makeScale(f[3], f[4], f[5]));
    per[k] = { id: e.id, T }; return per[k]; };
  let MATS = null; try { MATS = K.ev('typeof MAT!=="undefined"&&MAT'); } catch (e) { MATS = null; }
  const matLin = mk => { const m = MATS && MATS[mk]; return m && m.color ? [m.color.r, m.color.g, m.color.b] : [1, 1, 1]; };
  const fam = o.famOf || famOf;
  /* draw(def, v, H): {prims, record, calls}; H the record to draw (an edit), or null for the def's own */
  return function draw(def, v, H) {
    const E = o.E ? K.ev(o.E) : null, keep = E && E.house;
    let caught = null, calls = 0;
    if (E) E.house = function () { calls++; if (H) { caught = H; return JSON.parse(JSON.stringify(H)); } caught = keep.apply(E, arguments); return caught; };
    C.rec = []; K.S.__KCAP_DRAWING = true;
    let g;
    try { g = K.api.proto(def, v, o.opts ? JSON.parse(JSON.stringify(o.opts)) : undefined); }
    finally { if (E) E.house = keep; K.S.__KCAP_DRAWING = false; }
    const rec = C.rec; C.rec = null;
    if (E && !calls) throw new Error(K.id + ': ' + def + '#' + v + ' drew without asking ' + o.E + '.house (a memoised record? captured.json patch)');
    if (!g) throw new Error(K.id + ': ' + def + ' drew nothing');
    g.updateMatrixWorld(true);
    const inv = new THREE.Matrix4().copy(g.matrixWorld).invert(), prims = [];
    const put = (geo, M, c, mk, group, gi) => { const P = geo.attributes && geo.attributes.position; if (!P || !P.count) return;
      const L = libOf(geo, group, gi), m12 = M12(new THREE.Matrix4().multiplyMatrices(M, L.T)); if (Math.abs(det3(m12)) < 1e-12) return;
      prims.push({ k: 'g', g: L.id, M: m12, c: c >>> 0, m: fam(mk) }); };
    for (const r of rec) put(r.geo, r.M, dispHex(linOf(r.col), matLin(r.mk)), r.mk);
    const shown = obj => { for (let q = obj; q && q !== g; q = q.parent) if (q.visible === false) return false; return true; };
    const tmp = new THREE.Matrix4(), ic = new THREE.Color();
    g.traverse(obj => {
      if (obj.isLight && shown(obj)) { const p = new THREE.Vector3().setFromMatrixPosition(obj.matrixWorld).applyMatrix4(inv);
        prims.push({ k: 'light', p: [r3(p.x), r3(p.y), r3(p.z)], amp: r3(obj.intensity || 1), rad: r3(obj.distance || 8), c: obj.color ? dispHex([obj.color.r, obj.color.g, obj.color.b]) : 0xffd59a, m: 'lamp' }); return; }
      if (!obj.isMesh || (obj.userData && obj.userData.__kcapB) || !shown(obj)) return;
      const mats = Array.isArray(obj.material) ? obj.material : [obj.material];
      if (mats.every(m => !m || m.visible === false || m.colorWrite === false)) return;
      const geo = obj.geometry, groups = Array.isArray(obj.material) && geo.groups && geo.groups.length ? geo.groups : [null];
      const base = new THREE.Matrix4().multiplyMatrices(inv, obj.matrixWorld);
      groups.forEach((gr, gi) => {
        const mat = gr ? mats[gr.materialIndex] : mats[0]; if (!mat || mat.visible === false) return;
        /* the key: a catalog material's family (core/catalog mat(): userData.family; Voth's houses), else its name */
        const mk = (mat.userData && mat.userData.family) || mat.name || obj.name || '';
        let ml = mat.color ? [mat.color.r, mat.color.g, mat.color.b] : [1, 1, 1];
        /* vertex colours (a catalog bucket): their mean over the group, a shape has one colour in the pack */
        const VC = mat.vertexColors && geo.attributes.color;
        if (VC) { const I = geo.index, s0 = gr ? gr.start : 0, n = gr ? gr.count : (I ? I.count : VC.count), a = [0, 0, 0];
          for (let i = s0; i < s0 + n; i++) { const q = I ? I.getX(i) : i; a[0] += VC.getX(q); a[1] += VC.getY(q); a[2] += VC.getZ(q); }
          const sc = VC.normalized && VC.array instanceof Uint8Array ? 255 : VC.normalized && VC.array instanceof Uint16Array ? 65535 : 1;
          if (n) ml = ml.map((x, k) => x * a[k] / n / sc); }
        if (obj.isInstancedMesh) { for (let i = 0; i < obj.count; i++) { obj.getMatrixAt(i, tmp);
          let c; if (obj.instanceColor) { obj.getColorAt(i, ic); c = dispHex(ml, [ic.r, ic.g, ic.b]); } else c = dispHex(ml);
          put(geo, new THREE.Matrix4().multiplyMatrices(base, tmp), c, mk, gr, gr ? gi : null); } }
        else put(geo, base, dispHex(ml), mk, gr, gr ? gi : null);
      });
    });
    return { prims, record: caught, calls, doors: [] };
  };
}

/* ---------------------------------------------------------------- which defs are modular: those that draw one record of E */
function mods(K, o) {
  o = o || {};
  const keys = Object.keys(K.api.dims() || {}), out = [];
  const pick = o.defs ? o.defs.slice() : keys.filter(k => (o.match ? new RegExp(o.match, 'i') : /mod/i).test(k));
  const E = K.ev(o.E);
  if (!E || typeof E.house !== 'function') throw new Error(K.id + ': ' + o.E + ' is not a KMODHOUSE engine in the bundle');
  for (const def of pick) {
    const keep = E.house; let n = 0; E.house = function () { n++; return keep.apply(E, arguments); };
    K.S.__KCAP_DRAWING = true;
    try { K.api.proto(def, 0, o.opts ? JSON.parse(JSON.stringify(o.opts)) : undefined); } catch (e) { n = -1; } finally { E.house = keep; K.S.__KCAP_DRAWING = false; }
    if (n === 1 || (o.multi && n > 1)) out.push(def);
  }
  return out;
}

/* ---------------------------------------------------------------- the adapter DL.pack and the exporter take
   conf: {kit (the pack's name), bundle (kit_pack.py's id), E (the engine's name in the bundle), defs? | match?, opts?, famOf?} */
function adapter(conf) {
  const DL = require('./drawlist_env.js')(ROOT);
  const K = load(conf.bundle || conf.kit, conf.E, conf), lib = {}, E = K.ev(conf.E);
  const draw = makeDrawer(K, { E: conf.E, lib, opts: conf.opts, famOf: conf.famOf });
  const defs = mods(K, conf);
  if (!defs.length) throw new Error(conf.kit + ': no def of ' + conf.bundle + ' draws one ' + conf.E + ' record');
  const where = new Map(), drawn = new Map();   /* house id -> [def, v]; the base drawings, so the menu's draw is not repeated */
  DL.useLib(lib);
  return {
    kit: conf.kit, E, DL, lib, defs, captured: true,
    /* the menu: v 0..per-1 of every modular def (the def maps v to its seed, as the sheet does) */
    menu(per) { const out = []; for (const def of defs) for (let v = 0; v < per; v++) out.push({ def, v, id: def + '#' + v }); return out; },
    house(m) { const r = draw(m.def, m.v, null); if (!r.record) throw new Error(conf.kit + ': ' + m.id + ' drew no record');
      const H = JSON.parse(JSON.stringify(r.record));
      /* the record keeps its own id (a drawer may seed from it); a second house of the menu with the same id is an error */
      /* the menu's id rides on the record as _menu (an edit's copy keeps it); the record's own id, which a drawer may seed
         from, is left as it is: two defs may draw records of one id (a cordon row is middle houses) */
      if (H.id == null) H.id = m.id; H._menu = m.id; where.set(m.id, [m.def, m.v]); drawn.set(DL.key({ h: JSON.stringify(H) }), r); return H; },
    record(H) { const w = where.get(H._menu); if (!w) throw new Error(conf.kit + ': ' + H._menu + ' is not a house of the menu');
      const k = DL.key({ h: JSON.stringify(H) }); if (drawn.has(k)) { const r = drawn.get(k); drawn.delete(k); return { prims: r.prims, doors: [], unsupported: {} }; }
      const r = draw(w[0], w[1], H); return { prims: r.prims, doors: [], unsupported: {} }; },
    /* every style axis whose values the record's menus list ([[value, weight]...]) for the house's wealth */
    styleAxes(E, H) { const M = (E.WEALTH || {})[H.wealth] || {}, out = {};
      for (const k of Object.keys(H.style || {})) { const L = M[k]; if (typeof H.style[k] !== 'string') continue;   /* a list (a dress of several) is not one value to swap */
        if (Array.isArray(L) && L.length && Array.isArray(L[0])) out[k] = L.map(x => x[0]).filter(x => typeof x === 'string' || typeof x === 'number'); }
      return out; },
    wealths: null
  };
}

module.exports = { load, mods, makeDrawer, adapter, famOf, geoEntry, bundle, CACHE };

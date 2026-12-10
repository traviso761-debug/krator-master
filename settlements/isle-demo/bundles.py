"""The kits the isle demo's city page (dist/isle-city.html, P6) draws with, each READ IN PLACE and sealed in a closure of its
own so its globals (MAT, REG, TAU, clamp, terrainH, WORLD, KIT...) meet neither the page's nor another kit's:

    kcity_bundle()     KCITY: core/city's data fragments (as settlements/verge/build.py bundles them)
    isk_bundle()       ISK: the Islanders kit (kits/islanders/src), its engine (vendored there from kits/scyvoi), the
                       resource nodes (kits/resources) and the farm animals (kits/fauna); ISK.proto(key, v) builds one
                       def at the origin into a group, ISK.dims() is the kit's isDims()
    izv_bundle()       IZV: the Iziz Vernacular with the Ancients core it draws through (settlements/iziz/src,
                       core/materials), the same files settlements/verge/build.py's IZV takes plus Iziz's own
                       88y-iziz-matlib.js (its library bind and material records); IZV.proto(key, v, w)
    ringsea_fragment() RINGSEA: the Ring Sea watercraft (kits/ringsea) through settlements/voth/ringsea.py, read in
                       place, with the isle demo's own vessel list (PLAN.md section 8a)

isk_bundle(furniture=True) (the city page's, S2-C24) furnishes each ISK.proto piece as the kit's sheet does: the catalog's
pieces sealed in, the engine's dry queue (core/engine/91f-furnish.js svfDryBegin, svfDryFlush) flushed into the piece.
Without it (the default: Hook, the open world, the Construction kit) FURNISH places nothing, as before. The files are read
live at build time, never copied."""
import glob, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
NL = '\n'


def rd(p):
    with open(p, encoding='utf-8') as f:
        return f.read()


def rel(p):
    return os.path.relpath(p, ROOT).replace(os.sep, '/')


def safe(js):
    """inline text may hold no script tag, not even in a comment (kits/catalog/furniture_bundle.py)"""
    return js.replace('</script', '<\\/script').replace('<script', '<\\x73cript')


def body(files):
    return ''.join('/* ---- %s ---- */%s%s%s;%s' % (rel(f), NL, rd(f), NL, NL) for f in files)


# ---------------------------------------------------------------- core/city
CITY_JS = ['10-city-core.js', '12-city-index.js', '15-city-ground.js', '20-city-plan.js', '25-city-site.js', '31-city-steps-b.js',
           '32-city-steps-c.js', '33-city-strategies.js', '40-city-kcity.js',
           '../kits/10-core-kits.js', '42-city-multikit.js', '53-city-host-multikit.js']   # the multi-kit host (Stage 8 D8): inert until called


def city_files():
    return [os.path.join(ROOT, 'core', 'city', f) for f in CITY_JS]


def kcity_bundle():
    return ('/* KCITY: core/city in one closure (settlements/isle-demo/bundles.py). GENERATED: edit core/city. */' + NL +
            'var KCITY = (function(){' + NL + body(city_files()) +
            'KCITY.lib = { SL: SL, OCC: OCC, Raster: Raster, V: V, obb: obb, obbCorners: obbCorners, inPoly: inPoly, offsetConvex: offsetConvex,' + NL +
            '  resample: resample, plLen: plLen, segDist: segDist, ryFacing: ryFacing, polyArea: polyArea, polyCentroid: polyCentroid, plFrame: plFrame,' + NL +
            '  polySegDist: polySegDist, plan: function () { return PLAN; } };' + NL +
            'return KCITY;' + NL + '})();' + NL)


# ---------------------------------------------------------------- the Islanders kit
ISL = os.path.join(ROOT, 'kits', 'islanders', 'src')
# the engine and the kit, in the kit's own filename order (kits/islanders/build.py sorts them); left out: the page shell,
# the sky, the sheet's scene, the shore's drawing, the probe, the night pool, the camera, the clock and the furniture
# adapter (FURNISH is the stub below). 90h-is-shore.js's IS_SEA (the harbour defs' water and sea floor) is restated here.
# Since the engine moved onto core/host (2383c0ae) the sheet's world and its host hand-over are 92-world.js and
# 99-host-take.js (the old 91-probe.js and 92-camera.js are gone): both are the kit's own page, never the bundle's
ISK_SKIP = ('00-head.html', '81-sky.js', '90-scene.js', '90h-is-shore.js', '91-probe.js', '91f-furnish.js', '91n-night.js',
            '92-camera.js', '92-world.js', '93-anim.js', '99-host-take.js', '99-tail.html')


def isk_files(furniture=False):
    # the engine from core/engine (MODULARITY-PLAN.md step 2), the kit's own src/ winning, as kits/islanders/build.py takes them;
    # furniture=True takes the engine's furniture adapter too (91f-furnish.js: the dry queue, S2-C24)
    sys.path.insert(0, os.path.join(ROOT, 'core', 'engine'))
    import engine as kengine
    skip = tuple(f for f in ISK_SKIP if not (furniture and f == '91f-furnish.js'))
    fs = {f: p for f, p in kengine.paths().items() if f.endswith('.js') and f not in skip}
    fs.update({f: os.path.join(ISL, f) for f in os.listdir(ISL) if f[0].isdigit() and f.endswith('.js') and f not in skip})
    for f in ('42r-res-ore.js', '44r-res-nodes.js'):      # kits/resources, read in place (kits/islanders/build.py RESOURCES)
        fs[f] = os.path.join(ROOT, 'kits', 'resources', 'src', f)
    return [fs[f] for f in sorted(fs)]


ISK_HEAD = r'''
/* the page's shell, as the kit's fragments ask for it: its window (the kit's error hooks stay in here), the sheet's scene
   hooks. The kit's errors at load go to the page's panel (10-core.js reportErr); after it, to ISK.errors */
var ISK_ERRS = [];
var window = new Proxy(globalThis.window || globalThis, { get: function (t, k) { var v = t[k]; return typeof v === 'function' && !/^[A-Z]/.test(String(k)) ? v.bind(t) : v; },
  set: function (t, k, v) { if (k === 'onerror') return true; t[k] = v; return true; } });
var buildWorld = function () { return null; }, WORLD = null;
/* the harbour defs' water (kits/islanders/src/90h-is-shore.js, its sheet's shore): the waterline 0.9 m under the land */
var IS_SEA = { level: -0.9, floor: -3.8, shoreZ: null, beach: 5, slope: 9 };
'''
ISK_STUB_FURN = r'''/* no furniture on the city page (bundles.py): the builders' FURNISH calls place nothing */
var SVF = { WEALTH: {}, missing: {}, placed: [] };
function svfNewBatch() {}
function FURNISH() { return null; }
function FURNISH_HANG() { return null; }
function FURNISH_WALL() { return null; }
function svfH(key, v, dflt) { return dflt; }
/* ...and no catalog: the dresser (42-is-dress.js isDim) asks a piece's size only to place it */
var KratorFurniture = { FURN_BY_KEY: {}, has: function () { return false; }, entryDims: function () { return { w: 1, d: 1, h: 1 }; }, setDetail: function () {} };
'''

ISK_TAIL = r'''
/* logged with console.warn, never console.error: the engine's 10-core.js wraps console.error and hands a message that names a
   shader back to reportErr, which logged it again with console.error, round and round until the stack overflowed (T21) */
reportErr = function (m) { ISK_ERRS.push(String(m).slice(0, 600)); if (typeof console !== 'undefined') console.warn('ISK: ' + m); };
/* the material records for the export (core/materials/record), as the kit's own page registers them (93-anim.js, which the
   bundle skips): every MAT key as one record on the page's KMAT; core/export's materials section reads every adapter */
(function () { var recs = {}; for (var k in MAT) { var fam = SV_LIB[k], L = fam && KMAT.mode === 'lib' ? KMAT.packed(KIT.pack, fam) : null;
  recs[k] = { id: KIT.pack + '.' + k, family: k, scale: [TILE[k] || 1, TILE[k] || 1], tint: true, roughness: MAT[k].roughness === undefined ? 1 : MAT[k].roughness, metal: MAT[k].metalness || 0,
    specular: L ? L.specular : .5, breakup: L ? (L.breakup || null) : null, lib: L ? L.lib : null, doubleSided: MAT[k].side === THREE.DoubleSide,
    hook: [SV_CLOTH[k] ? 'cloth-flutter' : null, SV_CUT[k] ? 'cut-away' : null, k === 'glow' ? 'unlit flicker' : null].filter(Boolean).join('+') || null,
    note: L ? 'library set, tint keep ' + L.tint : 'vertex colour only' }; }
  KMAT.adapter(KIT.pack, recs); })();
/* ISK.proto(key, v): the def built once at the origin (y 0, front +z) into a new group, its buckets flushed, its sails and
   animals with it; nothing is registered (the city registered the lot in core/tags before drawing it) */
function iskProto(key, v) {
  var d = DEFS[key]; if (!d) return null;
  var G = new THREE.Group(); G.name = key + '#' + (v | 0);
  GB = {}; GTARGET = GB; REG.length = 0; SV_LIFE.length = 0; halosReset(); SMOKES = []; GSTAT.tris = 0; SBS.length = 0; SB = null; resetCM();
  if (typeof saReset === 'function') saReset(); IE_MILLS.length = 0;
  var dry = PLACE_DRY; PLACE_DRY = 1; var rec = null;
  try { rec = place(key, 0, 0, 0, { y: 0, v: v | 0 }); } finally { PLACE_DRY = dry; }
  flushBuckets(GB, G, false);
  if (IE_MILLS.length) ieMillFlush(G);
  if (typeof saFlush === 'function') saFlush(G);
  G.userData = { key: key, v: v | 0, tris: Math.round(GSTAT.tris), w: d.w, d: d.d, h: d.h, doors: rec ? rec.doorCount : 0, fixtures: iskFixtures(rec) };
  return G;
}
/* the building's openings and lights in its own frame (the proto stands at the origin, front +z): every door() and window
   isWall cut (kits/islanders 36-def.js, 40-is-kit.js), its sub-buildings' too, and every lit point it recorded (HALOS: the
   lamps, the hearths and the fires; big = a fire) */
function iskFixtures(rec) {
  var f = { doors: [], windows: [], lamps: [] }, r3 = function (v) { return +v.toFixed(3); };
  (function walk(r) { if (!r) return;
    (r.doors || []).forEach(function (q) { f.doors.push({ x: r3(q.wx), y: r3(q.wy), z: r3(q.wz), yaw: +q.yaw.toFixed(4), w: q.w, h: q.h || null, part: r.key }); });
    (r.windows || []).forEach(function (q) { f.windows.push({ x: r3(q.wx), y: r3(q.wy), z: r3(q.wz), yaw: +q.yaw.toFixed(4), w: q.w, h: q.h, sill: q.sill, part: r.key }); });
    (r.children || []).forEach(walk); })(rec);
  HALOS.forEach(function (H) { f.lamps.push({ x: r3(H.x), y: r3(H.y), z: r3(H.z), colour: [+H.r.toFixed(3), +H.g.toFixed(3), +H.b.toFixed(3)], big: !!H.big }); });
  return f;
}
return { proto: iskProto, dims: isDims, DEFS: DEFS, MAT: MAT, KIT: KIT, IS_TRADES: (typeof IS_TRADES !== 'undefined' ? IS_TRADES : null),
  RES: (typeof RES_NODES !== 'undefined' ? RES_NODES : null), errors: ISK_ERRS, ANIMU: ANIMU, FRAME_HOOKS: FRAME_HOOKS };
'''


# isk_bundle(furniture=True) (S2-C24): the catalog's pieces sealed in (the kit's own FURN_CULTURES, read from
# kits/islanders/build.py) with core/furnish and the engine's 91f-furnish.js, and ISK.proto opens the engine's dry queue
# round its draw and flushes it into the piece's group, so each piece is furnished as the kit's sheet furnishes it
# (G.userData.furniture: the pieces placed; their lamps and fires join its fixtures' lamps). Off: the stubs above, byte for byte.
ISK_DRY_BEGIN = ('  var dry = PLACE_DRY; PLACE_DRY = 1; var rec = null;',
                 '  svfDryBegin(); var dry = PLACE_DRY; PLACE_DRY = 1; var rec = null;')
ISK_DRY_FLUSH = ("  if (typeof saFlush === 'function') saFlush(G);" + NL,
                 "  if (typeof saFlush === 'function') saFlush(G);" + NL + '  var FUR = svfDryFlush(G);' + NL)
ISK_DRY_COUNT = ('fixtures: iskFixtures(rec) };', 'fixtures: iskFixtures(rec), furniture: FUR.placed };')


def isk_furn_cultures():
    import ast, re
    m = re.search(r'^FURN_CULTURES = (\[[^\]]*\])', rd(os.path.join(ROOT, 'kits', 'islanders', 'build.py')), re.M)
    if not m:
        raise SystemExit('bundles.py: kits/islanders/build.py has no FURN_CULTURES list')
    return ast.literal_eval(m.group(1))


def isk_bundle(furniture=False):
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'fauna'))
    import fauna_bundle
    fs = isk_files(furniture)
    tail, extra = ISK_TAIL, []
    if furniture:
        import engine as kengine   # core/engine (isk_files put it on the path)
        furn, extra = kengine.host_furniture(isk_furn_cultures())
        for a, b in (ISK_DRY_BEGIN, ISK_DRY_FLUSH, ISK_DRY_COUNT):
            if tail.count(a) != 1:
                raise SystemExit('bundles.py: ISK_TAIL no longer reads %r exactly once: fix isk_bundle(furniture=True)' % a)
            tail = tail.replace(a, b)
    else:
        furn = ISK_STUB_FURN
    return safe('/* ISK: the Islanders kit in one closure (settlements/isle-demo/bundles.py). GENERATED: edit kits/islanders/src, '
                'kits/resources/src or kits/fauna. */' + NL + 'var ISK = (function(){' + NL + ISK_HEAD + furn +
                '/* ---- kits/fauna (fauna_bundle.py: the farm animals) ---- */' + NL + fauna_bundle.bundle(['farm']) + NL +
                body(fs) + tail + '})();' + NL), [rel(f) for f in fs] + ['kits/fauna (farm)'] + extra


# ---------------------------------------------------------------- the Iziz Vernacular
IZIZ = os.path.join(ROOT, 'settlements', 'iziz', 'src')
sys.path.insert(0, os.path.join(ROOT, 'kits', 'iziz-vernacular'))
import vernacular as kvern   # the Iziz Vernacular kit, read in place (MODULARITY-PLAN.md step 4)
MATS = os.path.join(ROOT, 'core', 'materials')


def izv_files():
    """The Vernacular kit's one bundle list (kits/iziz-vernacular/vernacular.py bundle_files(): the Ancients core, the kit's
    foundation, every building fragment), and Iziz's own library bind and material records for the export
    (88y-iziz-matlib.js, KMAT.adapter('iziz'); it moves to core/materials with MODULARITY-PLAN.md step 4's matlib item)."""
    return kvern.bundle_files() + [os.path.join(IZIZ, '88y-iziz-matlib.js')]

IZV_HEAD = r'''
var IZV_ERRS = [];
var window = new Proxy(globalThis.window || globalThis, { get: function (t, k) { var v = t[k]; return typeof v === 'function' && !/^[A-Z]/.test(String(k)) ? v.bind(t) : v; },
  set: function (t, k, v) { if (k === 'onerror') return true; t[k] = v; return true; } });
var scene = new THREE.Group(), renderer = { capabilities: { getMaxAnisotropy: function () { return 4; } } };
'''

IZV_TAIL = r'''
/* console.warn, as ISK's: a console.error naming a shader would pass through ISK's wrapper (core/engine 10-core.js) into ISK.errors (T21) */
reportErr = function (m) { IZV_ERRS.push(String(m).slice(0, 600)); if (typeof console !== 'undefined') console.warn('IZV: ' + m); };
/* IZV.proto(key, v, w): the def built once at the origin on flat ground into a new group, its kit items baked. The kit's
   items are emptied before and after (30-kit.js kbake bakes every item put so far and keeps them: without this each piece
   carried every piece built before it, so a piece depended on the order the page built them in; fixed 2026-10-20) */
function izvKitClear() { KIT.order.forEach(function (n) { KIT.items[n].length = 0; }); }
/* o.doors (the city page, settlements/isle-demo/src/63-isle-doors.js): the piece's doors handed out, not baked. 69e5's
   IZDOOR.leaf registers each door it draws in the page's KDOOR at the origin, where it means nothing: those records are
   taken back out of KDOOR as plain templates in the piece's frame (G.userData.doors: at, hinge, p0, yaw, size, kind, style,
   locked, the leaf's colour), and the leaf items (vDoorLeaf*, vDoorGlass*, vDoorHw*) are emptied before the bake, so the
   page draws the leaves itself and core/door poses them as they open. Without o.doors (the open world's hamlets) the
   leaves bake shut into the piece as before; the origin records are still taken out of KDOOR (2026-11-09) */
function izvDoorsOut(n0, keep) {
  if (typeof KDOOR === 'undefined') return [];
  var L = KDOOR.list.slice(n0), out = L.map(function (D) {
    var c = D.parts && D.parts[0] && D.parts[0][0] && D.parts[0][0].ref ? D.parts[0][0].ref.c : null;
    return { at: D.at.slice(), hinge: D.hinge.slice(), p0: D.p0.slice(), yaw: D.yaw, sign: D.sign, w: D.w, h: D.h, t: D.t, locked: !!D.locked,
      kind: D.kind, pair: D.pair === true, both: D.both, spring: D.spring, swing: D.swing, roll: D.roll, walk: D.walk, style: D.style,
      drop: D.drop, rise: D.rise, rate: D.rate, col: c && c.getHex ? c.getHex() : null };
  });
  if (L.length) { var S = new Set(L); KDOOR.prune(function (D) { return !S.has(D); }); }
  if (keep) KIT.order.forEach(function (n) { if (/^vDoor(Leaf|Glass|Hw)/.test(n)) KIT.items[n].length = 0; });
  return out;
}
function izvProto(key, v, w, o) {
  var D = VERN.defs[key]; if (!D) return null;
  var G = new THREE.Group(); G.name = key + '#' + (v | 0); var r0 = REG.length, n0 = typeof KDOOR !== 'undefined' ? KDOOR.list.length : 0, doors = null;
  izvKitClear();
  try { withFlatGround(function () { VERN.place(G, key, 0, 0, 0, { y: 0, v: v | 0, w: w == null ? 1 : w }); }); }
  finally { doors = izvDoorsOut(n0, !!(o && o.doors)); }
  kbake(G); izvKitClear(); REG.length = r0;
  G.userData = { key: key, v: v | 0, w: D.w, d: D.d, h: D.h, doors: o && o.doors ? doors : null };
  return G;
}
function izvDims() { var out = {}; VERN.order.forEach(function (k) { var D = VERN.defs[k]; out[k] = { w: D.w, d: D.d, h: D.h || 8, name: D.name, family: D.family, types: [].concat(D.tags.type || []), wealth: D.tags.wealth, variants: D.variants || 2 }; }); return out; }
return { proto: izvProto, dims: izvDims, VERN: VERN, MAT: MAT, errors: IZV_ERRS };
'''


def izv_bundle():
    fs = izv_files()
    return safe('/* IZV: the Iziz Vernacular and its Ancients core in one closure (settlements/isle-demo/bundles.py). GENERATED: '
                'edit settlements/iziz/src or core/materials. */' + NL + 'var IZV = (function(){' + NL + IZV_HEAD + body(fs) + IZV_TAIL +
                '})();' + NL), [rel(f) for f in fs]


# ---------------------------------------------------------------- the Hykkousoi buildings (settlements/ys), for Nephtos
# The owner (2026-11-09): "can we get real hykkousoi buildings in there? we don't need all the barnacle skyscrapers Ys does".
# Ys's kit read in place, sealed like the Vernacular: the Ancients core, the Hykkousoi materials, shell kit, helpers and
# furniture, and the free-standing pieces (housing, shops, hospitality, sacred, the minor civic, harbour, industry,
# military, agriculture, markets, spans); NOT the Scallop Stack hosts (69h-*), the grown-on pods (each def's `grown`, left
# out of hykDims and refused by hykProto), the Ys landmarks (the Amphitriton, the citadel, the arena, the temples of the
# Tides and the Winds), the Ys port, its towers, ruins and offices. 64-hyk-accrete.js comes for its pure helpers (the
# pods under a house); the boat shed's moored skiffs are the Ys port's (74-port-dress.js), so a stub draws none.
YS = os.path.join(ROOT, 'settlements', 'ys')
HYK_NAMES = ['10-core.js', '12-stats.js', '20-textures.js', '22-materials.js', '30-kit.js', '32-surfaces.js', '34-kitdefs.js', '35-furn-frame.js',
             '36-decor.js', '38-helpers2.js', '50-registry.js', '54-mat-concrete.js', '68-mat-v5.js', '69-mat-salvage.js', '69a-world-uv.js',
             '69b-vern-mat.js', '69c-vern-helpers.js', '60-hyk-mat.js', '60-ys-registries.js', '61-hyk-shell.js', '62-hyk-helpers.js',
             '64-hyk-accrete.js', '66-hyk-furniture.js', '69w-worn.js',
             '65-hyk-spans.js', '70-hyk-housing.js', '71-hyk-shops.js', '72-hyk-hospitality.js', '73-hyk-sacred.js', '74f-hyk-civic-minor.js',
             '75-hyk-harbour.js', '76-hyk-industry.js', '76b-hyk-warehouse-round.js', '77-hyk-military.js', '78-hyk-agri.js', '79-hyk-markets.js',
             '79z-ys-matlib.js']
# the library families the pieces use (settlements/ys/tex: its pack beside the page, the rest left out)
HYK_PACK_SKIP = ('kelp', 'pk', 'rubble', 'concrete', 'corrugate', 'pipeRust', 'rust', 'trav', 'verdigris', 'tarp', 'scale', 'vp', 'sandR')


def hyk_files():
    def ys(f):   # Ys's own copy wins over core/materials (its build's srcpath rule); then the kits Ys reads in place
        # since 6c04e275 (settlements/ys/build.py VENDORED: kits/ancients/src first)
        for d in (os.path.join(YS, 'src'), MATS, os.path.join(MATS, 'opt'), os.path.join(ROOT, 'kits', 'ancients', 'src'),
                  os.path.join(ROOT, 'kits', 'port', 'src'), os.path.join(ROOT, 'settlements', 'iziz', 'src'),
                  os.path.join(ROOT, 'kits', 'iziz-vernacular', 'src')):
            p = os.path.join(d, f)
            if os.path.exists(p):
                return p
        raise SystemExit('bundles.py: no ' + f + ' in settlements/ys/src or core/materials')
    return [ys(f) for f in HYK_NAMES]


HYK_HEAD = IZV_HEAD.replace('IZV_ERRS', 'HYKB_ERRS')
HYK_SHIM = r'''
/* the Ys port's skiffs (74-port-dress.js, not taken): the boat shed draws none */
if (typeof portSkiff === 'undefined') var portSkiff = function () {};
'''
HYK_TAIL = r'''
reportErr = function (m) { HYKB_ERRS.push(String(m).slice(0, 600)); if (typeof console !== 'undefined') console.warn('HYKB: ' + m); };   /* as IZV's (T21) */
/* HYKB.proto(key, v): a free-standing def built once at the origin on flat ground into a new group, its kit items baked
   (as IZV's: the kit's items emptied before and after, so a piece never carries another's) */
function hykKitClear() {
  KIT.order.forEach(function (n) { KIT.items[n].length = 0; });
  if (typeof MARKS !== 'undefined') MARKS.length = 0;
  if (typeof ROOMS !== 'undefined') ROOMS.length = 0;
  if (typeof SPOTS !== 'undefined') SPOTS.length = 0;
  if (typeof HOSTS !== 'undefined') HOSTS.length = 0;
  if (typeof BERTHS !== 'undefined') BERTHS.length = 0;
  if (typeof FERRY_STOPS !== 'undefined') FERRY_STOPS.length = 0;
  if (typeof WET_DOORS !== 'undefined') WET_DOORS.length = 0;
  if (typeof NAV_EXTRA !== 'undefined') NAV_EXTRA.length = 0;
  if (typeof HYK_PLACED !== 'undefined') HYK_PLACED.length = 0;
}
function hykProto(key, v, opt) {
  var D = HYK.defs[key]; if (!D || D.grown) return null;
  var G = new THREE.Group(); G.name = key + '#' + (v | 0); var r0 = REG.length;
  hykKitClear();
  withFlatGround(function () { HYK.place(G, key, 0, 0, 0, { y: 0, v: v | 0 }); });
  var keepInt = !!(opt && opt.keepInterior);
  var doors = [], lamps = [];
  if (typeof MARKS !== 'undefined') {
    for (var mi = 0; mi < MARKS.length; mi++) {
      var M = MARKS[mi];
      if (!M) continue;
      if (M.kind === 'door' || M.kind === 'wetdoor') {
        doors.push({ x: M.x, y: M.y - (M.h || 2.2) * 0.5, z: M.z, yaw: Math.atan2(M.nx || 0, M.nz || 1), w: M.w || 1.6, h: M.h || 2.2, archway: true });
      } else if (M.kind === 'light') {
        lamps.push({ x: M.x, y: M.y, z: M.z, amp: M.warm ? 1.0 : 0.85, range: 8.5, kind: 'lantern' });
      }
    }
  }
  /* the shell's merged buckets (61-hyk-shell.js: Ys flushes them once a page) into this piece: its outer skins; the
     interiors (floors, inner skins: `in`) are dropped on city overview pages unless opt.keepInterior is requested */
  hykFlush(G);
  if (!keepInt) {
    for (var i = G.children.length - 1; i >= 0; i--) { var c = G.children[i]; if (c.userData && c.userData.interior) { G.remove(c); c.geometry.dispose(); } }
  }
  HYK_MESHES.length = 0;
  kbake(G); hykKitClear(); REG.length = r0;
  G.userData = { key: key, v: v | 0, w: D.w, d: D.d, h: D.h, doors: doors, lamps: lamps };
  return G;
}
function hykDims() { var out = {}; HYK.order.forEach(function (k) { var D = HYK.defs[k]; if (D.grown) return;
  out[k] = { w: D.w, d: D.d, h: D.h, name: D.name, row: D.row, family: D.family, types: [].concat(D.tags.type || []), wealth: D.tags.wealth }; }); return out; }
return { proto: hykProto, dims: hykDims, HYK: HYK, MAT: MAT, errors: HYKB_ERRS };
'''


def hyk_bundle():
    fs = hyk_files()
    return safe('/* HYKB: the Hykkousoi buildings of settlements/ys (free-standing only) and their Ancients core in one closure '
                '(settlements/isle-demo/bundles.py). GENERATED: edit settlements/ys/src or core/materials. */' + NL + 'var HYKB = (function(){' + NL +
                HYK_HEAD + body(fs[:-1]) + HYK_SHIM + body(fs[-1:]) + HYK_TAIL + '})();' + NL), [rel(f) for f in fs]


# ---------------------------------------------------------------- the Beast Riders' buildings
# Ridertown's: the Beast Riders kit's own (kits/beast-riders src/50-br-mounts.js: the stables, the byre, the rookery tower)
# and its ports of Girder's and Mav's Refuge's own buildings (br_port_*: the towns' engines sealed by
# kits/beast-riders/towns.py, registered by src/60-br-ports.js), on the catalog's core. The catalog's hand-made copies
# (krator-master-buildings-beast-rider.js) are no longer taken.
BR = os.path.join(ROOT, 'kits', 'beast-riders')
CAT_FILES = [os.path.join(ROOT, 'core', 'catalog', 'krator-furniture-core.js'), os.path.join(BR, 'src', '50-br-mounts.js')]
CAT_PORTS = os.path.join(BR, 'src', '60-br-ports.js')
# the kit's tent set (src/70-75: the bands' tents, pens and boundaries), for a page that pitches camps (core/camp): the
# open world takes it (cat_bundle(tents=True)); the city page does not, so its bundle is as it was
# the kit's trades and houses (51-54): the villages core/hamlet's `beast-rider` row lays (openworld/pinnacle's clearings,
# 2026-11-12), taken only by a page that asks (cat_bundle(trades=True)), so every other bundle is as it was
CAT_TRADES = [os.path.join(BR, 'src', f) for f in ('51-br-trades.js', '52-br-trades-b.js', '53-br-trades-c.js', '54-br-houses.js')]
CAT_TENTS = [os.path.join(BR, 'src', f) for f in ('70-br-tent-kit.js', '71-br-tents-dwell.js', '72-br-tents-trade.js',
                                                  '73-br-tents-pens.js', '74-br-tents-bands.js', '75-br-tents-bounds.js')]
# the kit's DETAIL MAPS (2026-10-20: its own buildings read flat and washed out here next to its page): the kit's page draws
# its buildings with the catalog's detail maps (krator-furniture-detail.js: each material's texture family, projected
# triplanar from the mesh's own position, its mean brightness divided out), over KF_TEX (kits/beast-riders/build.py
# kf_tex: the catalog's packed maps with the kit's own over them). CAT takes the same: KF_TEX (in side['kftex'] beside the
# page when side is given), the detail code with a stand-in for the furniture batch it extends (CAT draws no furniture),
# and catProto details every non-port building as the kit's sheet does; each detailed material is tagged
# userData.courtTri {tile, detail, gain}, the triplanar hook core/export already carries to Godot (Iziz's court finishes).
CAT_DETAIL = os.path.join(ROOT, 'core', 'catalog', 'krator-furniture-detail.js')
CAT_TAIL = r'''
function catDetail(g) {
  if (!KF_TEX) return g;
  g.traverse(function (m) { if (m.isMesh) m.userData.furniture = true; }); KF_API.detailize(g);
  g.traverse(function (m) {
    var mt = m.isMesh ? m.material : null; if (!mt || !mt.map || mt.userData.courtTri || mt.customProgramCacheKey() !== 'kf-detail') return;
    var u = mt.userData, L = KF_TEX[u.texFamily] || KF_TEX[u.family]; if (!L) return;   /* the detail code's own lookup and numbers */
    u.courtTri = { tile: 1 / (L.scale || 0.5), detail: true, gain: 1 / Math.max(0.05, Math.pow(L.mean == null ? 0.5 : L.mean, 2.2)), family: u.texFamily || u.family };
  });
  return g;
}
'''


def _kf_tex():
    """the Beast Riders kit's KF_TEX body (kits/beast-riders/build.py kf_tex), as JSON"""
    import importlib.util
    spec = importlib.util.spec_from_file_location('_br_build', os.path.join(BR, 'build.py'))
    m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
    js = m.kf_tex()
    return js[js.index('=') + 1:].strip().rstrip(';')


CAT_WINDOW = r'''
/* the page's window, with one write kept off it: each sealed town loads core/materials/record/23-mat-record.js, whose
   last line sets window.KMAT to the town's own KMAT, and the page's KMAT (the Islanders' and Iziz's packs registered on
   it) was replaced by the last town's, so ISK and IZV, sealed after CAT, bound no library maps (2026-10-19: the towns
   read pale; KNOWN_ISSUES.md). The towns' own KMAT stays their closures' lexical one */
var window = new Proxy(globalThis.window || globalThis, { get: function (t, k) { var v = t[k]; return typeof v === 'function' && !/^[A-Z]/.test(String(k)) ? v.bind(t) : v; },
  set: function (t, k, v) { if (k === 'KMAT') return true; t[k] = v; return true; } });
'''


def cat_bundle(side=None, tents=False, trades=False):
    """CAT: the catalog's geometry kit, the Beast Riders kit's own buildings and its ports (the two towns sealed, their
    maps BR_TOWN_IMG: in side['brtowns'] when side is given, a sidecar file), sealed; CAT.proto(key, v) builds one at the
    origin into a new group (no furniture: the catalog's pieces are not on this page; a port keeps the furniture its
    town drew into it), its userData.port set for a port (src/60-isle-draw.js draws its materials as the town does)"""
    if BR not in sys.path:
        sys.path.insert(0, BR)
    import towns
    tjs, tfiles = towns.bundle(side)
    kf = _kf_tex()
    files = CAT_FILES + (CAT_TRADES if trades else []) + (CAT_TENTS if tents else [])
    if side is None:
        kfjs = 'var KF_TEX = ' + kf + ';' + NL
    else:
        side['kftex'] = kf
        kfjs = ("var KF_TEX = (typeof KMAT_SIDE !== 'undefined' && KMAT_SIDE.kftex) || (console.warn('CAT: the detail maps are missing "
                "(the page\\'s .tex.kftex.js did not load)'), null);" + NL)
    return safe('/* CAT: the Beast Riders\' buildings in one closure (settlements/isle-demo/bundles.py). GENERATED: edit kits/catalog, '
                'kits/beast-riders and the towns (kits/beast-riders/towns.py). */' + NL +
                'var CAT = (function(){' + NL + 'var scene = new THREE.Group();' + NL + CAT_WINDOW + body(files) +
                '/* ---- the towns sealed (GENERATED: kits/beast-riders/towns.py) ---- */' + NL + tjs + NL + body([CAT_PORTS]) +
                '/* ---- the detail maps (KF_TEX: kits/beast-riders/build.py kf_tex) and the catalog\'s detail code over a stand-in batch ---- */' + NL +
                kfjs + 'var KF_API = { batch: function () { return { flush: function (p) { return p; } }; } };' + NL + body([CAT_DETAIL]) + CAT_TAIL +
                'function catProto(key, v) { if (!ASSET_BY_KEY[key]) return null; var g = buildAsset(key, 0, 0, 0, { variant: v | 0, seed: 1, y: 0 }); if (!g) return null;' + NL +
                '  scene.remove(g); INSTANCES.length = 0; var A = ASSET_BY_KEY[key]; g.userData = { key: key, v: v | 0, w: A.w, d: A.d, h: A.h, error: g.userData.error, port: A.port || null };' + NL +
                '  if (!A.port) catDetail(g);   /* the kit\'s own buildings take its detail maps, as its sheet draws them (a port keeps its town\'s maps) */' + NL +
                '  return g; }' + NL +
                'return { proto: catProto, ASSET_BY_KEY: ASSET_BY_KEY, PORTS: BR_PORTS, detail: catDetail };' + NL + '})();' + NL), [rel(f) for f in files] + tfiles + [rel(CAT_PORTS), rel(CAT_DETAIL)]


# ---------------------------------------------------------------- the Ring Sea vessels
# PLAN.md section 8a: the Islanders' warships (military harbour), the fishing craft and the six origins of the trading
# vessels (civilian harbour). "Islander extraction" is read as the lakatoi, the Islanders' own bulk carrier (owner to confirm)
VESSELS = ['88-rs-islander-drua.js', '89-rs-islander-korakora.js', '70-rs-islander-karakoa.js', '89b-rs-islander-lanong.js',
           '69-rs-islander-oruwa.js', '76-rs-islander-lakatoi.js',
           '87-rs-voth-dhow.js', '81-rs-voth-junk.js', '77-rs-voth-hulk.js', '85-rs-voth-barge.js',
           '78-rs-hyk-corbita.js', '65-rs-hyk-galley.js', '73-rs-hyk-pearl.js',
           '68-rs-iziz-dhoni.js', '80-rs-iziz-lighter.js', '61-rs-iziz-turtle.js',
           '64-rs-beast-waa.js', '75-rs-beast-rookery.js', '66-rs-salvage-tug.js']


def ringsea_fragment():
    sys.path.insert(0, os.path.join(ROOT, 'settlements', 'voth'))
    import ringsea
    ringsea.VESSELS = VESSELS
    return safe(ringsea.ringsea_fragment()), [rel(os.path.join(ringsea.RS_SRC, f)) for f in VESSELS] + ['settlements/voth/ringsea.py']


if __name__ == '__main__':
    for name, fn in (('KCITY', kcity_bundle), ('ISK', isk_bundle), ('IZV', izv_bundle), ('RINGSEA', ringsea_fragment)):
        r = fn()
        s = r[0] if isinstance(r, tuple) else r
        print('%-8s %6d KB' % (name, len(s) // 1024))

#!/usr/bin/env python3
"""Complete, zero-error sealer functions and KITS registry entries for ALL building kits in
`settlements/` and `kits/` that were skipped from `tools/kit_pack.py`'s initial 51 kits.

Drop-in integration with `tools/kit_pack.py` and `godot/krator/multikit_city.gd`:
  - `NEW_KITS`: 24 kit spec dicts matching `kit_pack.KITS` schema.
  - `NEW_KIT_TEX_FALLBACKS`: repo-relative texture pack search paths for `multikit_city.gd`'s `KIT_TEX_FALLBACKS`.
  - `NEW_KIT_TEX_RES_PATHS`: `res://../...` texture pack search paths for Godot resource inspection.
  - `bundle_skipped(kit_id)`: `(sealed_js, repo_relative_source_files)` dispatcher matching `kit_pack.bundle()`.
  - Individual sealers:
      `_seal_jimjam`, `_seal_dalab`, `_seal_reedlake`, `_seal_screamers`, `_seal_noahs_regret`,
      `_seal_shade`, `_seal_skywatch`, `_seal_iziz_capital`, `_seal_xanadu_settlement`,
      `_seal_gila`, `_seal_beast_town`, `_seal_longsong`, `_seal_dilihan_landmarks`,
      `_seal_ys_landmarks`, `_seal_tabisti_desert`, `_seal_pylon_ancients`.
"""
import hashlib
import json
import os
import re
import sys

REPO_ROOT = r'c:\Users\travi\Documents\krator-catch-bowl-gpu'
TOOLS_DIR = os.path.join(REPO_ROOT, 'tools')
if TOOLS_DIR not in sys.path:
    sys.path.insert(0, TOOLS_DIR)

import kit_pack as _kp  # noqa: E402

ROOT = _kp.ROOT
NL = _kp.NL
rd = _kp.rd
rel = _kp.rel
safe = _kp.safe
WINDOW_PROXY_HEAD = _kp.WINDOW_PROXY_HEAD
IIFE_OPEN = _kp.IIFE_OPEN
IIFE_CLOSE = _kp.IIFE_CLOSE
_load_mod = _kp._load_mod
_bind_core_vars = _kp._bind_core_vars
STAMP_MATS_JS = _kp.STAMP_MATS_JS


# Extra material-family stamping for settlement kits whose material registries live on JMAT, NOMAD.MAT, FAMMAT, etc.
STAMP_SKIPPED_MATS_JS = (
    STAMP_MATS_JS +
    '(function(){'
    ' try{ if(typeof JMAT!=="undefined" && JMAT){ var _jf=(typeof JJ_LIB_FAMILY!=="undefined"&&JJ_LIB_FAMILY)||{};'
    '   Object.keys(JMAT).forEach(function(fk){ var m=JMAT[fk]; if(m&&m.isMaterial&&m.userData&&!m.userData.fam) m.userData.fam=_jf[fk]||fk; }); } }catch(_e){}'
    ' try{ if(typeof NOMAD!=="undefined" && NOMAD && NOMAD.MAT){'
    '   Object.keys(NOMAD.MAT).forEach(function(fk){ var e=NOMAD.MAT[fk], m=e&&(e.m||e); if(m&&m.isMaterial&&m.userData&&!m.userData.fam) m.userData.fam=fk; }); } }catch(_e){}'
    ' try{ if(typeof FAMMAT!=="undefined" && FAMMAT){'
    '   Object.keys(FAMMAT).forEach(function(fk){ var m=FAMMAT[fk]; if(m&&m.isMaterial&&m.userData&&!m.userData.fam) m.userData.fam=fk; }); } }catch(_e){}'
    '})();' + NL
)


def _concat_ordered(files, subst=None):
    """Concatenate an explicit ordered file list (preserving exact load order rather than basename sorting)."""
    chunks = []
    subst = subst or {}
    for f in files:
        txt = rd(f)
        bn = os.path.basename(f)
        for pat, rep in subst.get(bn, ()):
            txt = re.sub(pat, rep, txt)
        if bn in ('61-jj-helpers.js', '62-jj-culture.js'):
            txt = re.sub(r'\bglobalThis\.(CM|CMS|TILE|TF|jc|pick|P|box|beam|quad|plane4|decal|poly|W)\b', r'\1', txt)
        chunks.append('/* ---- %s ---- */%s%s%s;%s' % (rel(f), NL, txt, NL, NL))
        b = _bind_core_vars(bn, txt)
        if b:
            chunks.append(b)
        if bn in ('82-sw-landmarks.js', '82-dl-landmarks.js'):
            chunks.append('if (_KP_WIN.beam) beam = _KP_WIN.beam; if (_KP_WIN.box) box = _KP_WIN.box; if (_KP_WIN.quad) quad = _KP_WIN.quad; if (_KP_WIN.plane4) plane4 = _KP_WIN.plane4; if (_KP_WIN.decal) decal = _KP_WIN.decal; if (_KP_WIN.poly) poly = _KP_WIN.poly;' + NL)
        if any(tok in bn.lower() for tok in ('mat', 'kit', 'surf', 'facade', 'texture', 'arch')):
            chunks.append(STAMP_SKIPPED_MATS_JS)
    return ''.join(chunks)


def _register_tail_ex(kit_id, api_expr):
    return (
        STAMP_SKIPPED_MATS_JS +
        'var _API = ' + api_expr + ';' + NL +
        'if (_HOST_ROOT && _HOST_ROOT.KRATOR_KITS && _HOST_ROOT.KRATOR_KITS.register) {' + NL +
        '  _HOST_ROOT.KRATOR_KITS.register(' + json.dumps(kit_id) + ', _API);' + NL +
        '}' + NL +
        'return _API;' + NL
    )


def load_skipped_trades_map(spec):
    """Load Voth-census *_TRADES map via kit_pack.load_trades_map, applying optional trades_key_map aliases."""
    raw = _kp.load_trades_map(spec)
    kmap = spec.get('trades_key_map')
    if not kmap or not raw:
        return raw
    out = {}
    for tr, ks in raw.items():
        mapped = []
        for k in ks:
            mk = kmap.get(k, k)
            if mk not in mapped:
                mapped.append(mk)
        if mapped:
            out[tr] = mapped
    return out


def _ancients_foundation_files(include_vern=True, include_hl=False):
    """Ordered foundation files shared by Ancients + Vernacular + Highlands-derived settlement kits."""
    core_dir = os.path.join(ROOT, 'core')
    anc_src = os.path.join(ROOT, 'kits', 'ancients', 'src')
    iv_src = os.path.join(ROOT, 'kits', 'iziz-vernacular', 'src')
    hl_src = os.path.join(ROOT, 'kits', 'highlands', 'src')

    files = [
        os.path.join(core_dir, 'shader', '06-core-khook.js'),
        os.path.join(core_dir, 'shader', '06b-core-kcolor.js'),
        os.path.join(core_dir, 'rand', '08-core-rand.js'),
        os.path.join(anc_src, '10-core.js'),
        os.path.join(anc_src, '12-stats.js'),
        os.path.join(core_dir, 'door', '10-core-door.js'),
        os.path.join(core_dir, 'door', '20-core-glass.js'),
        os.path.join(core_dir, 'door', '30-core-door-leaf.js'),
        os.path.join(core_dir, 'materials', 'record', '23-mat-record.js'),
        os.path.join(core_dir, 'materials', 'record', '25-matlib-host.js'),
        os.path.join(core_dir, 'materials', 'record', '26-matlib-bind.js'),
        os.path.join(core_dir, 'materials', '20-textures.js'),
        os.path.join(core_dir, 'materials', '22-materials.js'),
        os.path.join(anc_src, '30-kit.js'),
        os.path.join(anc_src, '32-surfaces.js'),
        os.path.join(anc_src, '34-kitdefs.js'),
        os.path.join(anc_src, '36-decor.js'),
        os.path.join(anc_src, '38-helpers2.js'),
        os.path.join(anc_src, '50-registry.js'),
        os.path.join(anc_src, '54-mat-concrete.js'),
        os.path.join(core_dir, 'materials', '68-mat-v5.js'),
        os.path.join(anc_src, '69-mat-salvage.js'),
        os.path.join(core_dir, 'materials', 'opt', '69a-world-uv.js'),
    ]
    if include_vern:
        for fn in ('69b-vern-mat.js', '69c-vern-helpers.js', '69e-vern-hollow.js', '69e5-iziz-openings.js', '69e6-vern-autobody.js', '69f-iziz-fixtures.js', '70-vern-dwellings.js'):
            p = os.path.join(iv_src, fn)
            if os.path.isfile(p):
                files.append(p)
    if include_hl:
        for fn in ('70-hl-tex.js', '71-hl-mat.js', '71b-hl-motif.js', '71c-hl-openings.js', '72-hl-helpers.js', '73-hl-carve.js'):
            p = os.path.join(hl_src, fn)
            if os.path.isfile(p):
                files.append(p)
    return files


def _vernacular_head_js(interiors_sets=None):
    ix_js = ''
    if interiors_sets:
        vern_ix_mod = _load_mod('_sk_vern_ix', os.path.join(ROOT, 'kits', 'interiors', 'kit_bundle.py'))
        ix_js = (
            vern_ix_mod.bundle(interiors_sets) + NL +
            'var KratorInteriors = _KP_WIN.KratorInteriors || (typeof KratorInteriors !== "undefined" ? KratorInteriors : null);' + NL
        )
    return (
        WINDOW_PROXY_HEAD +
        'var scene = new THREE.Group(), renderer = { capabilities: { getMaxAnisotropy: function () { return 4; } } };' + NL +
        'var CM = new THREE.Matrix4(), CMS = [CM], TILE = {}, TF, jc, pick, P, box, quad, plane4, decal, poly, W;' + NL +
        'var withFlatGround = function (fn) { return fn(); };' + NL +
        'var FURNISH = function () { return null; }, FURNISH_ADD = function () { return null; };' + NL +
        'var KratorFurniture = { FURN_BY_KEY: {}, has: function () { return false; }, entryDims: function () { return { w: 1, d: 1, h: 1 }; },'
        ' batch: function () { return { add: function () {}, place: function () {}, flush: function () { return new THREE.Group(); }, tris: 0 }; }, setDetail: function () {} };' + NL +
        ix_js
    )


# ==============================================================================
# 1. JIMJAM (settlements/jimjam/src — 40 JJ.def buildings + jj_furn_market_stall = 41 pieces)
# ==============================================================================
def _seal_jimjam(spec):
    kit_id = spec['id']
    jj_src = os.path.join(ROOT, 'settlements', 'jimjam', 'src')
    core_dir = os.path.join(ROOT, 'core')

    ordered = _ancients_foundation_files(include_vern=False, include_hl=False) + [
        os.path.join(core_dir, 'sockets', '37-sockets.js'),
        os.path.join(core_dir, 'sockets', '38-symbols.js'),
        os.path.join(core_dir, 'atmos', 'placeholder', '81-sky.js'),  # KratorSky used by 74-jj-sacred.js jjTempleSolve
        os.path.join(jj_src, '60-jj-mat.js'),
        os.path.join(jj_src, '61-jj-helpers.js'),
        os.path.join(core_dir, 'sockets', '80-cultures.js'),
        os.path.join(jj_src, '62-jj-culture.js'),
        os.path.join(jj_src, '63-jj-zfix.js'),
    ] + [
        os.path.join(jj_src, fn) for fn in (
            '70-jj-housing.js', '71-jj-shops.js', '72-jj-hospitality.js', '73-jj-civic.js',
            '74-jj-sacred.js', '75-jj-palace.js', '76-jj-military.js', '77-jj-agri.js',
            '78-jj-trades.js', '84-jj-furniture.js'
        )
    ]
    # (Godot's alone: doorways through the caravanserai's porch, whose cells behind the court stairs had no way in)
    ordered.insert(1 + next(i for i, p in enumerate(ordered) if p.endswith('72-jj-hospitality.js')),
                   os.path.join(ROOT, 'settlements', 'jimjam', 'godot', '72p-jj-serai-porch.js'))
    sources = [rel(p) for p in ordered]
    trades = load_skipped_trades_map(spec)

    head = _vernacular_head_js()
    tail = (
        'reportErr = function (m) { _KP_ERRS.push(String(m).slice(0, 500)); };' + NL +
        'var _JJ_SHARED = {};' + NL +
        'function _jjClear() {' + NL +
        '  if (typeof KIT !== "undefined" && KIT.order) KIT.order.forEach(function (n) { KIT.items[n].length = 0; KIT.meshes[n] = null; });' + NL +
        '  if (typeof SOCKETS !== "undefined" && Array.isArray(SOCKETS)) SOCKETS.length = 0;' + NL +
        '}' + NL +
        'function _jjDims() {' + NL +
        '  var out = {};' + NL +
        '  (JJ.order || []).forEach(function (k) {' + NL +
        '    if (k === "jj_helper_gallery") return;' + NL +
        '    var D = JJ.defs[k]; if (!D) return;' + NL +
        '    var t = D.tags || {};' + NL +
        '    out[k] = { w: +(D.w || 8), d: +(D.d || 8), h: +(D.h || 8), name: D.name || k,' + NL +
        '      family: D.family || (t.type && t.type[0]) || "jimjam",' + NL +
        '      types: [].concat(t.type || t.types || []), wealth: t.wealth || 0.5, variants: D.variants || 3 };' + NL +
        '  });' + NL +
        '  if (typeof JJFURN !== "undefined" && JJFURN.defs && JJFURN.defs.jj_furn_market_stall) {' + NL +
        '    var S = JJFURN.defs.jj_furn_market_stall;' + NL +
        '    out.jj_furn_market_stall = { w: +(S.w || 4.4), d: +(S.d || 3.2), h: +(S.h || 3.4), name: S.name || "Market stall",' + NL +
        '      family: "market", types: ["market"], wealth: 0.4, variants: 3 };' + NL +
        '  }' + NL +
        '  return out;' + NL +
        '}' + NL +
        'function _jjProto(key, v, o) {' + NL +
        '  if (key === "jj_helper_gallery") return null;' + NL +
        '  var isFurn = (typeof JJFURN !== "undefined" && JJFURN.defs && JJFURN.defs[key] && !JJ.defs[key]);' + NL +
        '  var D = isFurn ? JJFURN.defs[key] : JJ.defs[key]; if (!D) return null;' + NL +
        '  var G = new THREE.Group(); G.name = key + "#" + (v | 0); var r0 = REG.length;' + NL +
        '  _jjClear(); if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '  try {' + NL +
        '    withFlatGround(function () {' + NL +
        '      if (isFurn) JJFURN.place(G, key, 0, 0, 0, { y: 0, v: v | 0 });' + NL +
        '      else JJ.place(G, key, 0, 0, 0, { y: 0, v: v | 0, w: (o && o.w != null) ? o.w : undefined });' + NL +
        '    });' + NL +
        '    if (typeof jjZFix === "function") jjZFix();' + NL +
        '    kbake(G);' + NL +
        '    KIT.order.forEach(function (n) { var im = KIT.meshes[n]; if (!im) return; im.name = n; im.userData.kdef = n; im.material = _JJ_SHARED[n] || (_JJ_SHARED[n] = im.material); });' + NL +
        '  } catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); return null; }' + NL +
        '  finally { REG.length = r0; _jjClear(); }' + NL +
        '  var doors = (typeof KDOOR !== "undefined" && KDOOR && KDOOR.list) ? KDOOR.list.map(function (R) {' + NL +
        '    return { id: R.id, at: R.at, hinge: R.hinge, p0: R.p0, yaw: R.yaw, sign: R.sign, w: R.w, h: R.h, t: R.t, kind: R.kind || "swing", pair: !!R.pair, style: R.style || null, locked: false };' + NL +
        '  }) : [];' + NL +
        '  if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '  G.userData = { key: key, v: v | 0, w: +(D.w || 8), d: +(D.d || 8), h: +(D.h || 8), doors: doors, marks: D.marks };' + NL +
        '  return G;' + NL +
        '}' + NL +
        'function _jjBind(K) { return (typeof jjBindLibrary === "function") ? jjBindLibrary() : null; }' + NL +
        _register_tail_ex(kit_id, '{ id: %s, name: %s, culture: %s, lineage: "vernacular", pack: "jimjam", dims: _jjDims, proto: _jjProto, bind: _jjBind, trades: %s, errors: _KP_ERRS }' % (
            json.dumps(kit_id), json.dumps(spec['name']), json.dumps(spec['culture']), json.dumps(trades, sort_keys=True)))
    )
    js = safe('/* KRATOR_KITS bundle: %s (skipped_kits_sealers.py, read in place) */%s%s%s%s%s%s' % (
        kit_id, NL, IIFE_OPEN, head, _concat_ordered(ordered), tail, IIFE_CLOSE))
    return js, sources


# ==============================================================================
# 2. DALAB (kits/dalab + settlements/dalab/src — fixed landmarks + modular houses)
# ==============================================================================
def _seal_dalab(spec):
    kit_id = spec['id']
    dl_kit = os.path.join(ROOT, 'kits', 'dalab')
    dl_src = os.path.join(ROOT, 'settlements', 'dalab', 'src')

    ordered = _ancients_foundation_files(include_vern=True, include_hl=True) + [
        os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'),
    ] + [os.path.join(ROOT, 'core', 'modhouse', mf) for mf in _kp.MODHOUSE_HELPERS] + [
        os.path.join(dl_kit, 'src', fn) for fn in (
            '69d-dalab-mat.js', '69e-dalab-helpers.js',
            '70-dalab-dwellings.js', '71-dalab-trade.js', '71c-dalab-town.js',
            '72-dalab-civic.js', '72b-dalab-marks.js', '73-dalab-sacred.js',
            '74-dalab-ranch.js', '74b-dalab-grown.js', '74c-dalab-clinics.js',
            '74d-dalab-giants.js', '74e-dalab-logistics.js', '74f-dalab-census-trades.js',
        )
    ] + [
        os.path.join(dl_src, fn) for fn in (
            '74-rep-dwell.js', '75-port-embassy.js', '76-port-chapterhouse.js',
        )
    ] + [
        os.path.join(dl_kit, 'src', '77-dalab-trades.js'),
    ] + [
        os.path.join(dl_kit, 'extra', fn) for fn in (
            '88o-dalab-hollow-drum.js', '88p-dalab-mod-record.js',
            '88q-dalab-mod-parts.js', '88r-dalab-mod-houses.js',
        )
    ] + [
        os.path.join(dl_src, '88y-dalab-matlib.js'),
    ]
    sources = [rel(p) for p in ordered]
    trades = load_skipped_trades_map(spec)

    head = (
        _vernacular_head_js(['highlands']) +
        '/* Stand-in for 86-bio-45-init.js biome flora so dalab_orchard, dalab_palace_mound & dalab_ranch build standalone with 0 BIO errors */' + NL +
        'var dnTree = function () { return null; }, dnPlant = function () { return false; };' + NL +
        'var BIO = { treeAt: function () { return null; }, plantAt: function () { return false; }, scatter: function () {} };' + NL
    )
    tail = (
        'reportErr = function (m) { _KP_ERRS.push(String(m).slice(0, 500)); };' + NL +
        'var _DL_SHARED = {};' + NL +
        'function _dlClear() {' + NL +
        '  if (typeof KIT !== "undefined" && KIT.order) KIT.order.forEach(function (n) { KIT.items[n].length = 0; KIT.meshes[n] = null; });' + NL +
        '  if (typeof DMOUND_GEOS !== "undefined" && Array.isArray(DMOUND_GEOS)) DMOUND_GEOS.length = 0;' + NL +
        '  if (typeof DWIND !== "undefined" && Array.isArray(DWIND)) DWIND.length = 0;' + NL +
        '}' + NL +
        'function _dlDims() {' + NL +
        '  var out = {};' + NL +
        '  VERN.order.forEach(function (k) {' + NL +
        '    if (!/^dalab_/.test(k)) return;' + NL +
        '    var D = VERN.defs[k]; if (!D) return;' + NL +
        '    out[k] = { w: +(D.w || 8), d: +(D.d || 8), h: +(D.h || 8), fw: D.fw == null ? undefined : +D.fw, fd: D.fd == null ? undefined : +D.fd,' + NL +
        '      name: D.name || k, family: D.family || "dalab", types: [].concat((D.tags && D.tags.type) || []), wealth: (D.tags && D.tags.wealth) || 0.5,' + NL +
        '      variants: D.nv || D.variants || 2 };' + NL +
        '  });' + NL +
        '  return out;' + NL +
        '}' + NL +
        'function _dlProto(key, v, o) {' + NL +
        '  if (!/^dalab_/.test(key)) return null;' + NL +
        '  var D = VERN.defs[key]; if (!D) return null;' + NL +
        '  var G = new THREE.Group(); G.name = key + "#" + (v | 0); var r0 = REG.length;' + NL +
        '  _dlClear(); if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '  var prevIx = VERN.interiors; VERN.interiors = !!(o && o.carved && /^dalab_mod_/.test(key));' + NL +
        '  try {' + NL +
        '    withFlatGround(function () { VERN.place(G, key, 0, 0, 0, { y: 0, v: v | 0, w: (o && o.w != null) ? o.w : 1, seed: o && o.seed, id: o && o.id, region: o && o.region, quarter: o && o.quarter }); });' + NL +
        '    if (typeof DMOUND_GEOS !== "undefined" && DMOUND_GEOS.length) { meshMerged(DMOUND_GEOS, MAT.dTurfMesh, G, 0, 0, 0); DMOUND_GEOS.length = 0; }' + NL +
        '    kbake(G);' + NL +
        '    KIT.order.forEach(function (n) { var im = KIT.meshes[n]; if (!im) return; im.name = n; im.userData.kdef = n; if (/^vDoor(Leaf|Glass|Hw)/.test(n)) im.userData.doorLeaves = true; im.material = _DL_SHARED[n] || (_DL_SHARED[n] = im.material); });' + NL +
        '  } catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); return null; }' + NL +
        '  finally { VERN.interiors = prevIx; REG.length = r0; _dlClear(); }' + NL +
        '  var doors = (typeof KDOOR !== "undefined" && KDOOR && KDOOR.list) ? KDOOR.list.map(function (R) {' + NL +
        '    return { id: R.id, at: R.at, hinge: R.hinge, p0: R.p0, yaw: R.yaw, sign: R.sign, w: R.w, h: R.h, t: R.t, kind: R.kind || "swing", pair: !!R.pair, style: R.style || null, locked: !!R.locked };' + NL +
        '  }) : [];' + NL +
        '  if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '  G.userData = { key: key, v: v | 0, w: +(D.w || 8), d: +(D.d || 8), h: +(D.h || 8), doors: doors, xmod: G.userData && G.userData.xmod };' + NL +
        '  return G;' + NL +
        '}' + NL +
        'function _dlBind(K) { return (K && K.bindMat) ? K.bindMat("dalab", MAT, { tile: K.ANCIENT_TILES }) : null; }' + NL +
        _register_tail_ex(kit_id, '{ id: %s, name: %s, culture: %s, lineage: "vernacular", pack: "dalab", dims: _dlDims, proto: _dlProto, bind: _dlBind, trades: %s, errors: _KP_ERRS }' % (
            json.dumps(kit_id), json.dumps(spec['name']), json.dumps(spec['culture']), json.dumps(trades, sort_keys=True)))
    )
    js = safe('/* KRATOR_KITS bundle: %s (skipped_kits_sealers.py, read in place) */%s%s%s%s%s%s' % (
        kit_id, NL, IIFE_OPEN, head, _concat_ordered(ordered), tail, IIFE_CLOSE))
    return js, sources


# ==============================================================================
# 3. REEDLAKE (settlements/reedlake/src — 29 rl_* pile & floating-island pieces)
# ==============================================================================
def _seal_reedlake(spec):
    kit_id = spec['id']
    rl_src = os.path.join(ROOT, 'settlements', 'reedlake', 'src')

    ordered = _ancients_foundation_files(include_vern=True, include_hl=True) + [
        os.path.join(rl_src, fn) for fn in (
            '74-rl-mat.js', '75-rl-helpers.js', '76-rl-dwell.js', '77-rl-village.js',
            '78-rl-work.js', '79-rl-farm.js', '80-rl-islands.js', '81-rl-tavern.js',
            '82-rl-trades.js', '88y-reedlake-matlib.js'
        )
    ]
    sources = [rel(p) for p in ordered]
    trades = load_skipped_trades_map(spec)

    head = _vernacular_head_js(['highlands'])
    tail = (
        'reportErr = function (m) { _KP_ERRS.push(String(m).slice(0, 500)); };' + NL +
        'var _RL_SHARED = {};' + NL +
        'function _rlClear() {' + NL +
        '  if (typeof KIT !== "undefined" && KIT.order) KIT.order.forEach(function (n) { KIT.items[n].length = 0; KIT.meshes[n] = null; });' + NL +
        '  if (typeof RL_SMOKE !== "undefined" && Array.isArray(RL_SMOKE)) RL_SMOKE.length = 0;' + NL +
        '  if (typeof RL_BOATS !== "undefined" && Array.isArray(RL_BOATS)) RL_BOATS.length = 0;' + NL +
        '}' + NL +
        'function _rlDims() {' + NL +
        '  var out = {};' + NL +
        '  VERN.order.forEach(function (k) {' + NL +
        '    if (!/^rl_/.test(k)) return;' + NL +
        '    var D = VERN.defs[k]; if (!D) return;' + NL +
        '    out[k] = { w: +(D.w || 8), d: +(D.d || 8), h: +(D.h || 8), fw: D.fw == null ? undefined : +D.fw, fd: D.fd == null ? undefined : +D.fd,' + NL +
        '      name: D.name || k, family: D.family || "reedlake", types: [].concat((D.tags && D.tags.type) || []), wealth: (D.tags && D.tags.wealth) || 0.5,' + NL +
        '      variants: D.nv || D.variants || 2 };' + NL +
        '  });' + NL +
        '  return out;' + NL +
        '}' + NL +
        'function _rlProto(key, v, o) {' + NL +
        '  if (!/^rl_/.test(key)) return null;' + NL +
        '  var D = VERN.defs[key]; if (!D) return null;' + NL +
        '  var G = new THREE.Group(); G.name = key + "#" + (v | 0); var r0 = REG.length;' + NL +
        '  _rlClear(); if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '  try {' + NL +
        '    withFlatGround(function () { VERN.place(G, key, 0, 0, 0, { y: 0, v: v | 0, w: (o && o.w != null) ? o.w : 1 }); });' + NL +
        '    kbake(G);' + NL +
        '    KIT.order.forEach(function (n) { var im = KIT.meshes[n]; if (!im) return; im.name = n; im.userData.kdef = n; if (/^vDoor(Leaf|Glass|Hw)/.test(n)) im.userData.doorLeaves = true; im.material = _RL_SHARED[n] || (_RL_SHARED[n] = im.material); });' + NL +
        '  } catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); return null; }' + NL +
        '  finally { REG.length = r0; _rlClear(); }' + NL +
        '  var doors = (typeof KDOOR !== "undefined" && KDOOR && KDOOR.list) ? KDOOR.list.map(function (R) {' + NL +
        '    return { id: R.id, at: R.at, hinge: R.hinge, p0: R.p0, yaw: R.yaw, sign: R.sign, w: R.w, h: R.h, t: R.t, kind: R.kind || "swing", pair: !!R.pair, style: R.style || null, locked: false };' + NL +
        '  }) : [];' + NL +
        '  if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '  G.userData = { key: key, v: v | 0, w: +(D.w || 8), d: +(D.d || 8), h: +(D.h || 8), doors: doors };' + NL +
        '  return G;' + NL +
        '}' + NL +
        'function _rlBind(K) { return (K && K.bindMat) ? K.bindMat("reedlake", MAT, { tile: K.ANCIENT_TILES }) : null; }' + NL +
        _register_tail_ex(kit_id, '{ id: %s, name: %s, culture: %s, lineage: "vernacular", pack: "reedlake", dims: _rlDims, proto: _rlProto, bind: _rlBind, trades: %s, errors: _KP_ERRS }' % (
            json.dumps(kit_id), json.dumps(spec['name']), json.dumps(spec['culture']), json.dumps(trades, sort_keys=True)))
    )
    js = safe('/* KRATOR_KITS bundle: %s (skipped_kits_sealers.py, read in place) */%s%s%s%s%s%s' % (
        kit_id, NL, IIFE_OPEN, head, _concat_ordered(ordered), tail, IIFE_CLOSE))
    return js, sources


# ==============================================================================
# 4. SCREAMERS (settlements/screamers/src — 13 Tribal Village structures + 14 Unique Ancient Megastructures)
# ==============================================================================
def _seal_screamers(spec):
    kit_id = spec['id']
    sc_src = os.path.join(ROOT, 'settlements', 'screamers', 'src')
    core_dir = os.path.join(ROOT, 'core')

    pre_files = [
        os.path.join(core_dir, 'shader', '06-core-khook.js'),
        os.path.join(core_dir, 'shader', '06b-core-kcolor.js'),
        os.path.join(core_dir, 'rand', '08-core-rand.js'),
        os.path.join(sc_src, '10-core.js'),
        os.path.join(sc_src, '12-stats.js'),
        os.path.join(core_dir, 'materials', 'record', '23-mat-record.js'),
        os.path.join(core_dir, 'materials', 'record', '25-matlib-host.js'),
        os.path.join(core_dir, 'materials', 'record', '26-matlib-bind.js'),
        os.path.join(core_dir, 'materials', '20-textures.js'),
        os.path.join(core_dir, 'materials', '22-materials.js'),
        os.path.join(sc_src, '30-kit.js'),
        os.path.join(sc_src, '32-surfaces.js'),
        os.path.join(sc_src, '34-kitdefs.js'),
        os.path.join(sc_src, '36-decor.js'),
        os.path.join(sc_src, '38-helpers2.js'),
        os.path.join(sc_src, '40-factory-extras.js'),
        os.path.join(sc_src, '42-offices.js'),
        os.path.join(sc_src, '44-starport.js'),
        os.path.join(sc_src, '50-registry.js'),
        os.path.join(sc_src, '52-sky-abc.js'),
        os.path.join(sc_src, '54-mat-concrete.js'),
        os.path.join(sc_src, '56-sky-d.js'),
        os.path.join(sc_src, '57-sky-e.js'),
        os.path.join(sc_src, '58-sky-f.js'),
        os.path.join(sc_src, '60-gate.js'),
        os.path.join(sc_src, '61-spire.js'),
        os.path.join(sc_src, '63-canyon.js'),
        os.path.join(sc_src, '64-dalab.js'),
        os.path.join(sc_src, '65-veladiga.js'),
        os.path.join(core_dir, 'materials', '68-mat-v5.js'),
        os.path.join(sc_src, '68-hexahedron.js'),
        os.path.join(sc_src, '69-mat-salvage.js'),
        os.path.join(sc_src, '70-hypertree.js'),
        os.path.join(sc_src, '70-sky-g.js'),
        os.path.join(sc_src, '70c-furniture.js'),
        os.path.join(sc_src, '71-sky-h.js'),
        os.path.join(sc_src, '71-village.js'),
        os.path.join(sc_src, '71b-flora.js'),
        os.path.join(sc_src, '72a-wind.js'),
        os.path.join(sc_src, '72c-matlib.js'),
        os.path.join(sc_src, '74-hospital.js'),
        os.path.join(sc_src, '77-dam.js'),
        os.path.join(sc_src, '85-radar.js'),
        os.path.join(sc_src, '86-dish.js'),
        os.path.join(sc_src, '87-mega.js'),
        os.path.join(sc_src, '96s-screamers-trades.js'),
    ]

    # Inject a non-invasive single-piece hook into 71-village.js (in memory only!) right after `millipede` is defined
    # so every standalone Screamer Tribal Village builder can run on flat ground without building the 1.6 km village ring.
    vill_anchor = 'const OCC=[];'
    vill_hook = (
        'if (scene && scene._screamSingle) {' + NL +
        '  scene._screamSingle({ G: G, MER: MER, MTH: MTH, MSC: MSC, plateY: plateY });' + NL +
        '  if (MER.length) meshMerged(MER, MAT.concreteR, G);' + NL +
        '  if (MTH.length) meshMerged(MTH, MAT.thatch, G);' + NL +
        '  if (MSC.length) meshMerged(MSC, MAT.scrap, G);' + NL +
        '  return G;' + NL +
        '}' + NL +
        'const OCC=[];'
    )
    vill_txt_check = rd(os.path.join(sc_src, '71-village.js'))
    assert vill_anchor in vill_txt_check, '71-village.js missing expected anchor'

    # Actually place the hook AFTER `millipede` definition so `warehouse`, `captivePen`, `longhouse`, `smithy`, `scrapHeap`, `millipede`, `pitch` are all in scope!
    millipede_anchor = ' {let placed=false;\n  for(let t=0;t<600&&!placed;t++){'
    # Normalize CRLF before matching
    subst = {
        '10-core.js': [
            (r'\bERRS\b', '_SC_DOM_ERRS'),
            (r'\breportErr\b', '_scOrigReportErr'),
            (r'\bwindow\.onerror\b', 'window._scOnerror'),
        ],
        '69-mat-salvage.js': [
            (r'!!NIGHT\b', '!!window.NIGHT'),
        ],
    }

    chunks = []
    for f in pre_files:
        txt = rd(f).replace('\r\n', '\n')
        bn = os.path.basename(f)
        if bn == '71-village.js':
            # Zero-brace-change guards so scene._screamSingle skips the 1.6 km village loops and runs only the requested piece
            txt = txt.replace(
                'for(let e=0;e<6;e++){const A=corner(e)',
                'for(let e=0;e<(scene&&scene._screamSingle?0:6);e++){const A=corner(e)'
            ).replace(
                'for(let e=0;e<6;e++){const a0=e/6*TAU+.08',
                'for(let e=0;e<(scene&&scene._screamSingle?0:6);e++){const a0=e/6*TAU+.08'
            ).replace(
                'stripRing(cx,LH+6,cz,LR+2,0,26);',
                'if(!(scene&&scene._screamSingle))stripRing(cx,LH+6,cz,LR+2,0,26);'
            ).replace(
                'for(let t=0;t<900&&ns<3;t++){',
                'for(let t=0;t<900&&ns<(scene&&scene._screamSingle?0:3);t++){'
            )
            assert millipede_anchor in txt, '71-village.js millipede anchor moved'
            txt = txt.replace(
                millipede_anchor,
                ' if (scene && scene._screamSingle) {\n'
                '   scene._screamSingle({ G: G, MER: MER, MTH: MTH, MSC: MSC, pitch: pitch, warehouse: warehouse, captivePen: captivePen, longhouse: longhouse, smithy: smithy, scrapHeap: scrapHeap, millipede: millipede });\n'
                '   if (MER.length) meshMerged(MER, MAT.concreteR, G);\n'
                '   if (MTH.length) meshMerged(MTH, MAT.thatch, G);\n'
                '   if (MSC.length) meshMerged(MSC, MAT.scrap, G);\n'
                '   return G;\n'
                ' }\n' + millipede_anchor
            )
        for pat, rep in subst.get(bn, ()):
            txt = re.sub(pat, rep, txt)
        chunks.append('/* ---- %s ---- */%s%s%s;%s' % (rel(f), NL, txt, NL, NL))
        b = _bind_core_vars(bn, txt)
        if b:
            chunks.append(b)
        if any(tok in bn.lower() for tok in ('mat', 'kit', 'surf')):
            chunks.append(STAMP_SKIPPED_MATS_JS)

    sources = [rel(p) for p in pre_files]
    trades = load_skipped_trades_map(spec)

    head = (
        WINDOW_PROXY_HEAD +
        'var scene = new THREE.Group(), renderer = { capabilities: { getMaxAnisotropy: function () { return 4; } } }, SMLIB_FAMILIES = [], TILE = {};' + NL +
        'var reportErr = function (m) { _KP_ERRS.push(String(m).slice(0, 500)); };' + NL
    )

    tail = r'''
reportErr = function (m) { _KP_ERRS.push(String(m).slice(0, 500)); };
var _SC_SHARED = {};
function _scClear() {
  if (typeof KIT !== "undefined" && KIT.order) {
    KIT.order.forEach(function (n) { KIT.items[n].length = 0; if (KIT.meshes) KIT.meshes[n] = null; });
  }
  KOFF = [0, 0, 0];
  KXF = null;
}
function _scRunVill(seed, fn) {
  SCREAM = { clusters: [], com: [0, 0], hexr: 500, plate: function () { return 0; }, sheds: [], roads: [], rim: 620 };
  var host = {
    add: function () {},
    _screamSingle: function (ctx) {
      reseed(seed);
      fn(ctx);
    }
  };
  return buildVillage(host, 0, 0, 2);
}

var _SC_DEFS = {
  /* ---- Screamer Tribal Village Standalone Structures ---- */
  scream_warehouse: {
    name: "Screamer Hexagonal Salvage & Thatch Warehouse", w: 72, d: 72, h: 43, family: "tribal-trade",
    types: ["warehouse", "industry"], wealth: 0.35, variants: 3,
    build: function (G, v) {
      var vg = _scRunVill(9500 + v, function (c) { c.warehouse(0, 0, 0, 32); });
      while (vg.children.length) G.add(vg.children[0]);
    }
  },
  scream_captive_pen: {
    name: "Screamer Double-Stockade Captive Pen & Watch Platform", w: 86, d: 86, h: 28, family: "tribal-military",
    types: ["military", "civic"], wealth: 0.3, variants: 2,
    build: function (G, v) {
      var vg = _scRunVill(9510 + v, function (c) { c.captivePen(0, 0, 0, 30); });
      while (vg.children.length) G.add(vg.children[0]);
    }
  },
  scream_longhouse: {
    name: "Screamer Lashed-Post & Scrap-Sheet Longhouse", w: 50, d: 22, h: 17, family: "tribal-dwelling",
    types: ["multi-family dwelling"], wealth: 0.25, variants: 3,
    build: function (G, v) {
      var vg = _scRunVill(9520 + v, function (c) { c.longhouse(0, 0, 0, 44 - (v % 2) * 4, 17); });
      while (vg.children.length) G.add(vg.children[0]);
    }
  },
  scream_smithy: {
    name: "Screamer Open-Sided Forge Shed & Scrap Spoil Heap", w: 68, d: 56, h: 24, family: "tribal-industry",
    types: ["industry", "smithy"], wealth: 0.35, variants: 3,
    build: function (G, v) {
      var vg = _scRunVill(9530 + v, function (c) { c.smithy(-6, 0, 0, 20); c.scrapHeap(22, 0, 11); });
      while (vg.children.length) G.add(vg.children[0]);
    }
  },
  scream_millipede_ranch: {
    name: "Screamer Double-Stockade Giant Millipede Ranch", w: 152, d: 152, h: 18, family: "tribal-farm",
    types: ["farm", "livestock"], wealth: 0.3, variants: 2,
    build: function (G, v) {
      var vg = _scRunVill(9540 + v, function (c) {
        var R = 70, rot = 0;
        for (var ring = 0; ring < 2; ring++) {
          var rr2 = R - ring * 6, n = Math.round(rr2 * 0.62);
          for (var k = 0; k < n; k++) {
            var a2 = k / n * TAU;
            if (ring === 0 && Math.abs(wrapPiV(a2 - rot)) < 0.16) continue;
            kput("postW", [Math.cos(a2) * rr2, rr(3.6, 4.6), Math.sin(a2) * rr2], qEuler(rr(-0.04, 0.04), 0, rr(-0.04, 0.04)), [1.5, rr(7, 9.5), 1.5], null);
          }
        }
        for (var t = 0; t < 5; t++) {
          var a3 = (t / 5 - 0.5) * 1.7, m2 = R * 0.55;
          kput(BOXC(1), [Math.cos(a3) * m2, 1.2, Math.sin(a3) * m2], qEuler(0, -a3, 0), [R * 0.5, 2.4, 5], new THREE.Color(0x5a4630));
        }
        c.pitch(Math.cos(2.5) * R * 0.52, 9, Math.sin(2.5) * R * 0.52, 0, R * 0.62, R * 0.34, 7.5);
        for (var p = 0; p < 4; p++) {
          var ap = p / 4 * TAU;
          kput("postW", [Math.cos(2.5) * R * 0.52 + Math.cos(ap) * R * 0.24, 4.5, Math.sin(2.5) * R * 0.52 + Math.sin(ap) * R * 0.24], null, [2, 9, 2], null);
        }
        c.millipede(-14, 0, -10, 0.4, 24);
        c.millipede(16, 0, 12, -1.1, 20);
      });
      while (vg.children.length) G.add(vg.children[0]);
    }
  },
  scream_orchard_hall: {
    name: "Screamer Orchard Workers' Patched-Dome Residence", w: 158, d: 158, h: 74, family: "tribal-civic",
    types: ["multi-family dwelling", "farm"], wealth: 0.4, variants: 2,
    build: function (G, v) {
      reseed(9550 + v);
      var DR = 60, DH = 52, MER = [];
      kput(SLABC(1), [0, 0.5, 0], null, [152, 1, 152], new THREE.Color(0x6b5a42));
      var dome = function (y) { return DR * Math.pow(clamp(1 - Math.pow(y / DH, 2), 0, 1), 0.58); };
      MER.push(lathe({ rFn: dome, H: DH, flutes: 14, amp: 0.06, sharp: 2, nu: 56, nv: 22,
        hole: function (u, y) { return fbm(u * 6, y * 0.08, 9474 + v, 3) < 0.30 || (Math.cos(u * TAU * 14) < 0.2 && y > 7 && y < DH * 0.8); }
      }).translate(0, 1, 0));
      meshMerged(MER, MAT.concreteR, G);
      for (var q = 0; q < 28; q++) {
        var a2 = rng() * TAU, yy = rr(4, DH * 0.86), r2 = dome(yy);
        kput("thatchR", [Math.cos(a2) * r2 * 1.03, 1 + yy, Math.sin(a2) * r2 * 1.03], qFacing([Math.cos(a2), 0, Math.sin(a2)]), [rr(9, 17), rr(4, 7), rr(9, 17)], null);
      }
      for (var rb = 0; rb < 14; rb++) {
        var ar = rb / 14 * TAU;
        beam("postW", [Math.cos(ar) * DR * 1.05, 1, Math.sin(ar) * DR * 1.05], [Math.cos(ar) * 9, DH + 4, Math.sin(ar) * 9], 2.4, 2.4);
      }
      kput("thatchH", [0, DH + 1, 0], qEuler(0, 0.3, 0), [30, 18, 30], null);
      for (var pr = 0; pr < 20; pr++) {
        var ap = pr / 20 * TAU;
        kput("postW", [Math.cos(ap) * (DR + 16), 6, Math.sin(ap) * (DR + 16)], null, [2.8, 13, 2.8], null);
      }
      var R2 = DR * 0.66;
      for (var k = 0; k < 10; k++) {
        var ak = k / 10 * TAU + 0.2, px = Math.cos(ak) * R2, pz = Math.sin(ak) * R2;
        if (k % 3 === 0) FURN.hammock(px, 3.4, pz, ak + 1.5708, 1.5);
        else FURN.bunk(px, 1, pz, ak + 1.5708, 1.5);
      }
      FURN.hearth(0, 1, 0, 0, 2.4);
      FURN.loom(Math.cos(2.4) * (DR * 0.45), 1, Math.sin(2.4) * (DR * 0.45), 2.4, 1.7);
    }
  },
  scream_chiefs_palace: {
    name: "Screamer Chief's Palace (Reclaimed Flatiron Tower)", w: 150, d: 86, h: 244, family: "tribal-palace",
    types: ["civic", "palace"], wealth: 0.7, variants: 2,
    build: function (G, v) {
      reseed(9560 + v);
      flatiron(G, 0, 0, 0, 0, 144, 144 * 0.536, 212);
    }
  },
  scream_upper_gate: {
    name: "Screamer Upper City Lashed Gate & Stepped Approach", w: 34, d: 44, h: 36, family: "tribal-military",
    types: ["military", "infrastructure"], wealth: 0.4, variants: 1,
    build: function (G, v) {
      reseed(9570 + v);
      kput("archOpen", [0, 15, -14], qFacing([0, 0, 1]), [9, 9, 7], null);
      for (var q = -1; q <= 1; q += 2) kput("postW", [q * 13, 17, -14], null, [4, 24, 4], null);
      kput("postW", [0, 30, -14], qEuler(0, 0, 1.5708), [3, 28, 3], null);
      for (var j = 0; j < 7; j++) {
        var t = j / 6;
        kput(SLABC(1), [0, lerp(6, 0, t) + 0.7, -14 + t * 28], null, [27 - j * 1.3, 1.4, 7.5], null);
      }
    }
  },
  scream_helipad: {
    name: "Screamer Plaza Salvaged Helipad", w: 64, d: 64, h: 8, family: "tribal-infrastructure",
    types: ["infrastructure"], wealth: 0.4, variants: 1,
    build: function (G, v) {
      reseed(9575 + v);
      kput(SLABC(1), [0, 1.3, 0], null, [30, 2.6, 30], null);
      kput(SLABC(1), [0, 2.8, 0], null, [22, 0.8, 22], new THREE.Color(0x2a2a2a));
      for (var q = 0; q < 8; q++) {
        var a2 = q / 8 * TAU;
        kput("postW", [Math.cos(a2) * 31, 2.5, Math.sin(a2) * 31], null, [1.4, 5, 1.4], null);
      }
      stripRing(0, 3.4, 0, 32, 0, 14);
    }
  },
  scream_guard_tower: {
    name: "Screamer Ruin-Wall Cylindrical Concrete & Thatch Watchtower", w: 34, d: 34, h: 40, family: "tribal-military",
    types: ["military"], wealth: 0.35, variants: 2,
    build: function (G, v) {
      reseed(9580 + v);
      var TH2 = 23, MER = [];
      MER.push(lathe({ rFn: function (yy) { return 10.5 - 1.6 * clamp(yy / TH2, 0, 1) + 0.5 * Math.sin(yy * 0.5); }, H: TH2, nu: 26, nv: 12, hole: holeFn(0.55, 9472 + v, null, 1.6) }));
      meshMerged(MER, MAT.concreteR, G);
      kput(SLABC(1), [0, TH2 + 1.2, 0], null, [12.5, 2.4, 12.5], null);
      kput("thatchH", [0, TH2 + 9, 0], qEuler(0, 0.4, 0), [17, 15, 17], null);
      for (var q = 0; q < 5; q++) {
        var a2 = q / 5 * TAU;
        kput("postW", [Math.cos(a2) * 10.5, TH2 + 5, Math.sin(a2) * 10.5], null, [1.4, 7, 1.4], null);
      }
    }
  },
  scream_wall_gate: {
    name: "Screamer Quarried Concrete Curtain Wall & Lashed Gate", w: 68, d: 14, h: 26, family: "tribal-military",
    types: ["military", "infrastructure"], wealth: 0.35, variants: 2,
    build: function (G, v) {
      reseed(9585 + v);
      for (var s = -1; s <= 1; s += 2) {
        kput(BOXC(1), [s * 22, 5.2, 0], null, [18, 10.4, 6.2], null);
        kput("postW", [s * 12, 11, 0], null, [4.2, 22, 4.2], null);
      }
      kput("postW", [0, 22.5, 0], qEuler(0, 0, 1.5708), [3.0, 32, 3.0], null);
    }
  },
  scream_field_plot: {
    name: "Screamer Radial Furrowed Crop Plot", w: 38, d: 24, h: 5.5, family: "tribal-farm",
    types: ["farm"], wealth: 0.2, variants: 2,
    build: function (G, v) {
      reseed(9590 + v);
      var L = 36, Wd = 22, nf = 7;
      kput(BOXC(1), [0, 0.3, 0], null, [L, 0.6, Wd], new THREE.Color(0x4a3a24));
      for (var j = 0; j < nf; j++) {
        var u = (j + 0.5) / nf - 0.5;
        kput(BOXC(1), [0, 0.8, u * Wd], null, [L * 0.94, 0.6, Wd / nf * 0.55], new THREE.Color(j % 3 === 0 ? 0x55642c : 0x334f24));
      }
      kput("postW", [L * 0.46, 2.4, 0], null, [1.3, 4.8, 1.3], null);
    }
  },
  scream_livestock_pen: {
    name: "Screamer Stockade Livestock Pen", w: 36, d: 36, h: 9.5, family: "tribal-farm",
    types: ["farm", "livestock"], wealth: 0.25, variants: 2,
    build: function (G, v) {
      var vg = _scRunVill(9595 + v, function (c) {
        var R = 17, n = 12;
        for (var k = 0; k < n; k++) {
          var a2 = k / n * TAU;
          if (Math.abs(wrapPiV(a2)) < 0.28) continue;
          kput("postW", [Math.cos(a2) * R, 2.6, Math.sin(a2) * R], null, [1.4, 5.2, 1.4], null);
        }
        c.pitch(-6, 5, -5, 0, 12, 9, 4.5);
      });
      while (vg.children.length) G.add(vg.children[0]);
    }
  },

  /* ---- Screamers Unique Ancient Megastructures & Towers (not in kits/ancients MP.ANCIENTS) ---- */
  anc_starport: { name: "Ancient Starport — The Starfish", w: 720, d: 720, h: 120, family: "megastructure", types: ["infrastructure", "landmark"], wealth: 0.9, variants: 2, fn: buildStarport },
  anc_gate_arc: { name: "Ancient Megastructure — The Gate Arc", w: 800, d: 320, h: 420, family: "megastructure", types: ["civic", "landmark"], wealth: 0.95, variants: 2, fn: buildArc },
  anc_vashtir_spire: { name: "Ancient Megastructure — Vashtir Recursive Spire", w: 920, d: 920, h: 520, family: "megastructure", types: ["civic", "landmark"], wealth: 0.95, variants: 2, fn: buildSpire },
  anc_dalab_domes: { name: "Ancient Bio-Engineering Lab Domes", w: 600, d: 600, h: 150, family: "megastructure", types: ["science", "landmark"], wealth: 0.9, variants: 2, fn: buildDalab },
  anc_veladiga: { name: "Ancient Veladiga Dam Arcology", w: 1600, d: 900, h: 360, family: "arcology", types: ["civic", "industry", "landmark"], wealth: 0.95, variants: 2, fn: buildVeladiga, center: true },
  anc_hexahedron: { name: "Ancient Hexahedron Double-Pyramid Arcology", w: 1560, d: 1560, h: 1100, family: "arcology", types: ["civic", "residential", "landmark"], wealth: 0.98, variants: 2, fn: buildHexahedron },
  anc_sky_g: { name: "Ancient Skyscraper G — The Ward", w: 260, d: 260, h: 340, family: "skyscraper", types: ["civic", "commercial"], wealth: 0.85, variants: 2, fn: buildSkyG },
  anc_sky_h: { name: "Ancient Skyscraper H — The Warden", w: 220, d: 220, h: 320, family: "skyscraper", types: ["military", "civic"], wealth: 0.85, variants: 2, fn: buildSkyH },
  anc_hospital: { name: "Ancient Hospital — The Cloister", w: 240, d: 240, h: 95, family: "civic", types: ["civic", "medical"], wealth: 0.85, variants: 2, fn: buildHospital },
  anc_theodiga_dam: { name: "Ancient Theodiga Dam Arcology", w: 1040, d: 420, h: 280, family: "arcology", types: ["infrastructure", "civic", "landmark"], wealth: 0.95, variants: 2, fn: buildDam },
  anc_radar_tower: { name: "Ancient Radar Tower — The Listener", w: 80, d: 80, h: 105, family: "infrastructure", types: ["military", "science"], wealth: 0.8, variants: 2, fn: buildRadarTower },
  anc_satellite_dish: { name: "Ancient Satellite Dish — The Ear", w: 140, d: 140, h: 85, family: "infrastructure", types: ["science", "infrastructure"], wealth: 0.8, variants: 2, fn: buildDish },
  anc_unnamed_mega: { name: "Ancient Cyclopean Megastructure — The Unnamed", w: 640, d: 640, h: 300, family: "megastructure", types: ["landmark"], wealth: 0.9, variants: 2, fn: buildMega }
};

function _scDims() {
  var out = {};
  Object.keys(_SC_DEFS).forEach(function (k) {
    var d = _SC_DEFS[k];
    out[k] = { w: d.w, d: d.d, h: d.h, name: d.name, family: d.family, types: d.types.slice(), wealth: d.wealth, variants: d.variants };
  });
  return out;
}

function _scProto(key, v) {
  var d = _SC_DEFS[key]; if (!d) return null;
  var G = new THREE.Group(); G.name = key + "#" + (v | 0);
  var r0 = REG.length;
  _scClear();
  try {
    if (d.build) {
      d.build(G, v | 0);
    } else if (d.fn) {
      var decay = (v | 0) % 2;
      d.fn(G, 0, 0, decay);
    }
    kbake(G);
    if (KIT.meshes) {
      KIT.order.forEach(function (n) {
        var im = KIT.meshes[n]; if (!im) return;
        im.name = n; im.userData.kdef = n;
        im.material = _SC_SHARED[n] || (_SC_SHARED[n] = im.material);
      });
    }
    if (d.center) {
      G.updateMatrixWorld(true);
      var bx = new THREE.Box3().setFromObject(G);
      if (isFinite(bx.min.x) && isFinite(bx.max.x)) {
        var cx = (bx.min.x + bx.max.x) * 0.5, cz = (bx.min.z + bx.max.z) * 0.5;
        G.children.forEach(function (ch) { ch.position.x -= cx; ch.position.z -= cz; });
      }
    }
  } catch (e) {
    _KP_ERRS.push(key + ": " + String(e && e.message || e));
    return null;
  } finally {
    REG.length = r0;
    _scClear();
  }
  G.userData = { key: key, v: v | 0, w: d.w, d: d.d, h: d.h, doors: [] };
  return G;
}

function _scBind(K) { return (K && K.bindMat) ? K.bindMat("screamers", MAT, { tile: K.ANCIENT_TILES }) : null; }
''' + _register_tail_ex(kit_id, '{ id: %s, name: %s, culture: %s, lineage: "vernacular", pack: "screamers", dims: _scDims, proto: _scProto, bind: _scBind, trades: %s, errors: _KP_ERRS }' % (
        json.dumps(kit_id), json.dumps(spec['name']), json.dumps(spec['culture']), json.dumps(trades, sort_keys=True)))

    js = safe('/* KRATOR_KITS bundle: %s (skipped_kits_sealers.py, read in place) */%s%s%s%s%s%s' % (
        kit_id, NL, IIFE_OPEN, head, ''.join(chunks), tail, IIFE_CLOSE))
    return js, sources


# ==============================================================================
# 5. NOAH'S REGRET (settlements/noahs-regret/src — 9 arcology, deck-building & pirate structures)
# ==============================================================================
def _seal_noahs_regret(spec):
    kit_id = spec['id']
    nr_src = os.path.join(ROOT, 'settlements', 'noahs-regret', 'src')
    core_dir = os.path.join(ROOT, 'core')

    eng_dir = os.path.join(core_dir, 'engine')
    if eng_dir not in sys.path:
        sys.path.insert(0, eng_dir)
    import engine as kengine

    # Noah's Regret forks 10-core.js, 27-mat.js, 36-def.js; takes geometry (30-geo.js, 36o-open.js, etc.) from core/engine
    fmap = {}
    for folder in ('shader', 'rand', 'materials/record', 'door', 'tags', 'furnish'):
        cd = os.path.join(core_dir, *folder.split('/'))
        if os.path.isdir(cd):
            for fn in sorted(os.listdir(cd)):
                if fn[0].isdigit() and fn.endswith('.js') and not fn.startswith('9'):
                    fmap[fn] = os.path.join(cd, fn)
    fmap['81-sky.js'] = os.path.join(core_dir, 'atmos', 'placeholder', '81-sky.js')

    nr_skip = {
        '70-nr-interiors.js', '82-nr-water.js', '89-nr-views.js',
        '90-scene.js', '91-probe.js', '91f-furnish.js', '91n-night.js',
        '92-camera.js', '93-anim.js', '99-start.js'
    }
    for fn, p in kengine.paths().items():
        if fn.endswith('.js') and not fn.startswith('9') and fn not in ('10-core.js', '27-mat.js', '36-def.js', '81-sky.js'):
            fmap[fn] = p
    for fn in sorted(os.listdir(nr_src)):
        if fn[0].isdigit() and fn.endswith('.js') and fn not in nr_skip:
            fmap[fn] = os.path.join(nr_src, fn)

    ordered = [fmap[k] for k in sorted(fmap)]
    sources = [rel(p) for p in ordered]

    # Interior sets for deck buildings (56/58/60 read KratorInteriors.sets.find(item) and KratorAncientsInteriors)
    ix_mod = _load_mod('_nr_ix', os.path.join(ROOT, 'kits', 'interiors', 'kit_bundle.py'))
    ai_mod = _load_mod('_nr_ai', os.path.join(ROOT, 'kits', 'ancients-interiors', 'kit_bundle.py'))
    ix_js = (
        ix_mod.bundle(['noahs-regret']) + NL +
        'var KratorInteriors = _KP_WIN.KratorInteriors || (typeof KratorInteriors !== "undefined" ? KratorInteriors : null);' + NL +
        ai_mod.bundle() + NL +
        'var KratorAncientsInteriors = _KP_WIN.KratorAncientsInteriors || (typeof KratorAncientsInteriors !== "undefined" ? KratorAncientsInteriors : null);' + NL
    )
    sources += ['kits/interiors/kit_bundle.py', 'kits/ancients-interiors/kit_bundle.py']
    trades = load_skipped_trades_map(spec)

    head = (
        WINDOW_PROXY_HEAD +
        'var scene = new THREE.Group(), HULLG = new THREE.Group(), WORLD = new THREE.Group();' + NL +
        'var renderer = { capabilities: { getMaxAnisotropy: function () { return 4; } } };' + NL +
        'var SVF = { WEALTH: {}, missing: {}, placed: [] };' + NL +
        'function svfNewBatch() {} function FURNISH() { return null; } function FURNISH_H() { return null; } function FURNISH_HANG() { return null; } function nrHalo() {}' + NL +
        'function nrMod(a, n) { return ((a % n) + n) % n; }' + NL +
        'function nrCabinW(C) { return C.cls >= 0 ? NR.CABIN_CLASSES[C.cls] : Math.max(2.4, C.wMin - 0.1); }' + NL +
        'var KratorFurniture = { FURN_BY_KEY: {}, has: function () { return false; }, entryDims: function () { return { w: 1, d: 1, h: 1 }; }, batch: function () { return { place: function () {}, flush: function () { return new THREE.Group(); } }; }, setDetail: function () {} };' + NL +
        ix_js
    )

    tail = (
        'reportErr = function (m) { _KP_ERRS.push(String(m).slice(0, 500)); };' + NL +
        '/* Stamp Noahs Regret MAT entries with NR_LIB family names for PBR export */' + NL +
        'if (typeof MAT !== "undefined" && typeof NR_LIB !== "undefined") {' + NL +
        '  Object.keys(NR_LIB).forEach(function (k) { if (MAT[k] && MAT[k].userData) MAT[k].userData.fam = NR_LIB[k]; });' + NL +
        '}' + NL +
        'function _nrDims() {' + NL +
        '  var out = {};' + NL +
        '  Object.keys(DEFS).forEach(function (k) {' + NL +
        '    var d = DEFS[k]; if (!d || d.cls === "flora") return;' + NL +
        '    var t = d.tags || {};' + NL +
        '    out[k] = { w: +(d.w || 8), d: +(d.d || 8), h: +(d.h || 8), name: d.name || k,' + NL +
        '      family: d.kind || t.role || d.cls || "arcology",' + NL +
        '      types: [].concat(t.types || t.type || []), wealth: t.wealth != null ? t.wealth : 0.5,' + NL +
        '      variants: d.variants || 2 };' + NL +
        '  });' + NL +
        '  return out;' + NL +
        '}' + NL +
        'function _nrProto(key, v) {' + NL +
        '  var d = DEFS[key]; if (!d || d.cls === "flora") return null;' + NL +
        '  var G = new THREE.Group(); G.name = key + "#" + (v | 0);' + NL +
        '  GB = {}; GTARGET = GB; REG.length = 0; GSTAT.tris = 0; SBS.length = 0; SB = null; resetCM();' + NL +
        '  if (typeof NR_BUILT !== "undefined" && Array.isArray(NR_BUILT)) NR_BUILT.length = 0;' + NL +
        '  if (typeof halosReset === "function") halosReset();' + NL +
        '  if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '  var dry = PLACE_DRY; PLACE_DRY = 1;' + NL +
        '  var yOff = (key === "nr-pirate-steps") ? 4.25 : (key === "nr-pirate-float") ? 4.4 : 0;' + NL +
        '  var rec = null;' + NL +
        '  try { rec = place(key, 0, 0, 0, { y: yOff, v: v | 0 }); }' + NL +
        '  catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); return null; }' + NL +
        '  finally { PLACE_DRY = dry; }' + NL +
        '  flushBuckets(GB, G, false);' + NL +
        '  var kdoors = (typeof KDOOR !== "undefined" && KDOOR && Array.isArray(KDOOR.list)) ? KDOOR.list.map(function (R) {' + NL +
        '    return { id: R.id, at: R.at, hinge: R.hinge, p0: R.p0, yaw: R.yaw, sign: R.sign, w: R.w, h: R.h, t: R.t, kind: R.kind || "swing", pair: !!R.pair, style: R.style || null, locked: false };' + NL +
        '  }) : [];' + NL +
        '  if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '  G.userData = { key: key, v: v | 0, w: +(d.w || 8), d: +(d.d || 8), h: +(d.h || 8), doors: kdoors };' + NL +
        '  return G;' + NL +
        '}' + NL +
        _register_tail_ex(kit_id, '{ id: %s, name: %s, culture: %s, lineage: "core_engine", pack: "noahs-regret", dims: _nrDims, proto: _nrProto, bind: function () { return null; }, trades: %s, errors: _KP_ERRS }' % (
            json.dumps(kit_id), json.dumps(spec['name']), json.dumps(spec['culture']), json.dumps(trades, sort_keys=True)))
    )
    js = safe('/* KRATOR_KITS bundle: %s (skipped_kits_sealers.py, read in place) */%s%s%s%s%s%s' % (
        kit_id, NL, IIFE_OPEN, head, _concat_ordered(ordered), tail, IIFE_CLOSE))
    return js, sources


# ==============================================================================
# 6. SHADE (settlements/shade/src — 10 host-free NOMAD rock-cut, cliff-pueblo, khan & camp pieces)
# ==============================================================================
def _seal_shade(spec):
    kit_id = spec['id']
    sh_src = os.path.join(ROOT, 'settlements', 'shade', 'src')
    core_dir = os.path.join(ROOT, 'core')

    ordered = [
        os.path.join(core_dir, 'shader', '06-core-khook.js'),
        os.path.join(core_dir, 'shader', '06b-core-kcolor.js'),
        os.path.join(core_dir, 'rand', '08-core-rand.js'),
        os.path.join(core_dir, 'materials', 'record', '23-mat-record.js'),
        os.path.join(core_dir, 'materials', 'record', '25-matlib-host.js'),
        os.path.join(core_dir, 'materials', 'record', '26-matlib-bind.js'),
        os.path.join(sh_src, '77a-kit-nomad-core.js'),
        os.path.join(sh_src, '77b-kit-nomad-carved.js'),
        os.path.join(sh_src, '77c-kit-nomad-pueblo.js'),
        os.path.join(sh_src, '77d-kit-nomad-khan.js'),
        os.path.join(sh_src, '77e-kit-nomad-camp.js'),
        os.path.join(sh_src, '89s-shade-trades.js'),
    ]
    sources = [rel(p) for p in ordered]
    trades = load_skipped_trades_map(spec)

    head = (
        WINDOW_PROXY_HEAD +
        'var scene = new THREE.Group(), renderer = { capabilities: { getMaxAnisotropy: function () { return 4; } } };' + NL
    )
    tail = r'''
var _SH_DEFS = {
  buildTreasury: {
    name: "Rock-Cut Sandstone Treasury Temple Front", w: 30, d: 10, h: 39, family: "rock-cut",
    types: ["religious", "civic", "landmark"], wealth: 0.85, variants: 2, zShift: -4.1,
    run: function (v) { return _KP_WIN.buildTreasury({ width: 24, height: 36, niche: true, seed: 7701 + v }); }
  },
  buildCrowTomb: {
    name: "Nabataean Crow-Step Rock-Cut Facade", w: 14, d: 8, h: 20, family: "rock-cut",
    types: ["dwelling-single", "religious"], wealth: 0.55, variants: 3, zShift: -1.5, yShift: 0.6,
    run: function (v) { return _KP_WIN.buildCrowTomb({ width: 12.6, height: 18.2, ledge: v % 2 === 0, seed: 7711 + v }); }
  },
  buildRockStair: {
    name: "Cliff-Cut Sandstone Flight & Parapet", w: 16, d: 4, h: 12, family: "infrastructure",
    types: ["infrastructure"], wealth: 0.4, variants: 2, zShift: -1.3,
    run: function (v) { return _KP_WIN.buildRockStair({ run: 14, rise: 9.5, width: 2.6, dir: v % 2 === 0 ? 1 : -1, seed: 7721 + v }); }
  },
  buildLedge: {
    name: "Corbelled Sandstone Cliff Walk Ledge", w: 16, d: 5, h: 2.5, family: "infrastructure",
    types: ["infrastructure"], wealth: 0.4, variants: 2, zShift: -2.1, yShift: 0.6,
    run: function (v) { return _KP_WIN.buildLedge({ length: 15, depth: 4.2, seed: 7731 + v }); }
  },
  buildPuebloCompound: {
    name: "Stepped Adobe Pueblo Courtyard Compound", w: 22, d: 22, h: 10, family: "pueblo",
    types: ["multi-family dwelling"], wealth: 0.5, variants: 3,
    run: function (v) { return _KP_WIN.buildPuebloCompound({ cx: 5, cz: 5, cell: 4, storeys: 3, seed: 7741 + v }); }
  },
  buildCliffPueblo: {
    name: "Alcove Cliff-Dwelling Pueblo Terraces", w: 24, d: 14, h: 12, family: "pueblo",
    types: ["multi-family dwelling"], wealth: 0.45, variants: 3, zShift: -5.4,
    run: function (v) { return _KP_WIN.buildCliffPueblo({ length: 22, rows: 3, storeys: 3, cell: 3.6, seed: 7751 + v }); }
  },
  buildPuebloTower: {
    name: "Canyon Guard Watchtower (Round & Square)", w: 9, d: 9, h: 13, family: "military",
    types: ["military"], wealth: 0.55, variants: 2,
    run: function (v) { return _KP_WIN.buildPuebloTower({ storeys: 4, round: v % 2 === 0, radius: 3.2, seed: 7761 + v }); }
  },
  buildCaravanserai: {
    name: "The Khan — Arcaded Sandstone Caravanserai", w: 48, d: 44, h: 13, family: "hospitality",
    types: ["tavern/inn", "market/shop", "warehouse"], wealth: 0.7, variants: 2,
    run: function (v) { return _KP_WIN.buildCaravanserai({ w: 46, d: 42, seed: 7771 + v }); }
  },
  buildBlackTent: {
    name: "Eastern Nomad Goat-Hair Pavilion Tent", w: 13, d: 10, h: 3.5, family: "camp",
    types: ["dwelling-single"], wealth: 0.3, variants: 3,
    run: function (v) { return _KP_WIN.buildBlackTent({ w: 11, d: 6.5, poles: 3, seed: 7781 + v }); }
  },
  buildMarketStall: {
    name: "Shade Woven-Awning Caravan Market Stall", w: 5.5, d: 4.5, h: 3.0, family: "market",
    types: ["market"], wealth: 0.35, variants: 4,
    run: function (v) { return _KP_WIN.buildMarketStall({ w: 4.5, d: 3.4, seed: 7791 + v }); }
  }
};

function _shDims() {
  var out = {};
  Object.keys(_SH_DEFS).forEach(function (k) {
    var d = _SH_DEFS[k];
    out[k] = { w: d.w, d: d.d, h: d.h, name: d.name, family: d.family, types: d.types.slice(), wealth: d.wealth, variants: d.variants };
  });
  return out;
}

function _shProto(key, v) {
  var d = _SH_DEFS[key]; if (!d) return null;
  var G = new THREE.Group(); G.name = key + "#" + (v | 0);
  try {
    var res = d.run(v | 0);
    var built = (res && res.group) || res;
    if (!built) return null;
    if (d.zShift) built.position.z += d.zShift;
    if (d.yShift) built.position.y += d.yShift;
    G.add(built);
    var doors = (res && res.doors) ? res.doors.map(function (q) {
      return { x: q.x || 0, y: (q.y || 0) + (d.yShift || 0), z: (q.z || 0) + (d.zShift || 0), yaw: q.ry || 0, w: q.w || 1.4, h: q.h || 2.4 };
    }) : [];
    G.userData = { key: key, v: v | 0, w: d.w, d: d.d, h: d.h, doors: doors };
    return G;
  } catch (e) {
    _KP_ERRS.push(key + ": " + String(e && e.message || e));
    return null;
  }
}

function _shBind(K) {
  if (!K || !K.packed || !NOMAD || !NOMAD.MAT) return null;
  Object.keys(NOMAD.MAT).forEach(function (fk) {
    var L = K.packed("shade", fk);
    if (L && K.textures) {
      var T = K.textures(L, { aniso: 4 }), m = NOMAD.MAT[fk].m;
      m.map = T.map; m.normalMap = T.normalMap; m.roughnessMap = T.roughnessMap; m.needsUpdate = true;
    }
  });
  return NOMAD.MAT;
}
''' + _register_tail_ex(kit_id, '{ id: %s, name: %s, culture: %s, lineage: "vernacular", pack: "shade", dims: _shDims, proto: _shProto, bind: _shBind, trades: %s, errors: _KP_ERRS }' % (
        json.dumps(kit_id), json.dumps(spec['name']), json.dumps(spec['culture']), json.dumps(trades, sort_keys=True)))

    js = safe('/* KRATOR_KITS bundle: %s (skipped_kits_sealers.py, read in place) */%s%s%s%s%s%s' % (
        kit_id, NL, IIFE_OPEN, head, _concat_ordered(ordered), tail, IIFE_CLOSE))
    return js, sources


# ==============================================================================
# 7. SKYWATCH (settlements/skywatch/src/82-sw-landmarks.js — 22 sw_* bespoke landmarks & camps)
# ==============================================================================
def _seal_skywatch(spec):
    kit_id = spec['id']
    sw_file = os.path.join(ROOT, 'settlements', 'skywatch', 'src', '82-sw-landmarks.js')
    jj_src = os.path.join(ROOT, 'settlements', 'jimjam', 'src')
    core_dir = os.path.join(ROOT, 'core')

    fnd = _ancients_foundation_files(include_vern=True, include_hl=True)
    jj_fnd = [
        os.path.join(core_dir, 'sockets', '37-sockets.js'),
        os.path.join(core_dir, 'sockets', '38-symbols.js'),
        os.path.join(jj_src, '60-jj-mat.js'),
        os.path.join(jj_src, '61-jj-helpers.js'),
        os.path.join(core_dir, 'sockets', '80-cultures.js'),
        os.path.join(jj_src, '62-jj-culture.js'),
        os.path.join(jj_src, '63-jj-zfix.js'),
    ]
    sources = [rel(p) for p in fnd + jj_fnd + [sw_file]]

    head = (
        _vernacular_head_js(['highlands']) +
        'var SW_GROUND = { h: function () { return 0; } };' + NL
    )
    save_sock_js = (
        'var SW_ANC_SOCK = {'
        ' beam: typeof beam === "function" ? beam : null,'
        ' box: typeof box === "function" ? box : null,'
        ' quad: typeof quad === "function" ? quad : null,'
        ' plane4: typeof plane4 === "function" ? plane4 : null,'
        ' decal: typeof decal === "function" ? decal : null,'
        ' poly: typeof poly === "function" ? poly : null };' + NL
    )
    body = _concat_ordered(fnd) + save_sock_js + _concat_ordered(jj_fnd + [sw_file])

    tail = (
        'reportErr = function (m) { _KP_ERRS.push(String(m).slice(0, 500)); };' + NL +
        '/* Stamp sw_salvage_assay bespoke materials so GLB export assigns clean PBR families */' + NL +
        'var _SW_SHARED = {};' + NL +
        'function _swClear() {' + NL +
        '  if (typeof KIT !== "undefined" && KIT.order) KIT.order.forEach(function (n) { KIT.items[n].length = 0; KIT.meshes[n] = null; });' + NL +
        '  if (typeof SOCKETS !== "undefined" && Array.isArray(SOCKETS)) SOCKETS.length = 0;' + NL +
        '}' + NL +
        'function _swDims() {' + NL +
        '  var out = {};' + NL +
        '  VERN.order.forEach(function (k) {' + NL +
        '    if (!/^sw_/.test(k)) return;' + NL +
        '    var D = VERN.defs[k]; if (!D) return;' + NL +
        '    var t = D.tags || {};' + NL +
        '    out[k] = { w: +(D.w || 8), d: +(D.d || 8), h: +(D.h || 6), name: D.name || k,' + NL +
        '      family: D.cls || "landmark", types: [].concat(t.types || t.type || []), wealth: t.wealth || 0.6,' + NL +
        '      variants: D.variants || 2 };' + NL +
        '  });' + NL +
        '  return out;' + NL +
        '}' + NL +
        'function _swProto(key, v, o) {' + NL +
        '  if (!/^sw_/.test(key)) return null;' + NL +
        '  var D = VERN.defs[key]; if (!D) return null;' + NL +
        '  var G = new THREE.Group(); G.name = key + "#" + (v | 0); var r0 = REG.length;' + NL +
        '  _swClear(); if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '  try {' + NL +
        '    withFlatGround(function () { VERN.place(G, key, 0, 0, 0, { y: 0, v: v | 0, cw: D.w, cd: D.d, ch: D.h }); });' + NL +
        '    kbake(G);' + NL +
        '    KIT.order.forEach(function (n) { var im = KIT.meshes[n]; if (!im) return; im.name = n; im.userData.kdef = n; im.material = _SW_SHARED[n] || (_SW_SHARED[n] = im.material); });' + NL +
        '    G.traverse(function (m) { if (m.isMesh && m.material && m.material.userData && !m.material.userData.fam) {' + NL +
        '      m.material.userData.fam = /roof|gantry/.test(m.name || "") ? "wood" : /beam|heliostat/.test(m.name || "") ? "gold" : /lens/.test(m.name || "") ? "glass" : "stone";' + NL +
        '    }});' + NL +
        '  } catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); return null; }' + NL +
        '  finally { REG.length = r0; _swClear(); }' + NL +
        '  G.userData = { key: key, v: v | 0, w: +(D.w || 8), d: +(D.d || 8), h: +(D.h || 6), doors: [] };' + NL +
        '  return G;' + NL +
        '}' + NL +
        'function _swBind(K) { return (K && K.bindMat) ? K.bindMat("jimjam", MAT, { tile: K.ANCIENT_TILES }) : null; }' + NL +
        _register_tail_ex(kit_id, '{ id: %s, name: %s, culture: %s, lineage: "vernacular", pack: "jimjam", dims: _swDims, proto: _swProto, bind: _swBind, trades: {}, errors: _KP_ERRS }' % (
            json.dumps(kit_id), json.dumps(spec['name']), json.dumps(spec['culture'])))
    )
    js = safe('/* KRATOR_KITS bundle: %s (skipped_kits_sealers.py, read in place) */%s%s%s%s%s%s' % (
        kit_id, NL, IIFE_OPEN, head, body, tail, IIFE_CLOSE))
    return js, sources


# ==============================================================================
# 8. IZIZ CAPITAL (settlements/iziz/src — Embassies, Guilds, Transplant Orig/Anc, Original Monuments & Alt-Ancients)
# ==============================================================================
def _seal_iziz_capital(spec):
    kit_id = spec['id']
    iz_src = os.path.join(ROOT, 'settlements', 'iziz', 'src')
    anc_src = os.path.join(ROOT, 'kits', 'ancients', 'src')

    ordered = _ancients_foundation_files(include_vern=True, include_hl=True) + [
        os.path.join(ROOT, 'kits', 'iziz-vernacular', 'src', '71-vern-trade.js'),
        os.path.join(anc_src, '40-factory-extras.js'),
        os.path.join(iz_src, '42-offices.js'),
        os.path.join(anc_src, '62-robotics.js'),
        os.path.join(iz_src, '52-sky-abc.js'),
        os.path.join(anc_src, '89m-sky-k.js'),
        os.path.join(iz_src, '56-sky-d.js'),
        os.path.join(iz_src, '57-sky-e.js'),
        os.path.join(iz_src, '58-sky-f.js'),
        os.path.join(iz_src, '64-houses-def.js'),
        os.path.join(anc_src, '66-office-c.js'),
        os.path.join(iz_src, '67-cultural.js'),
        os.path.join(anc_src, '69w-worn.js'),
        os.path.join(iz_src, '73-police.js'),
        os.path.join(iz_src, '89-lab.js'),
        os.path.join(iz_src, '75-hotel.js'),
        os.path.join(iz_src, '75-port-embassy.js'),
        os.path.join(iz_src, '76-campus.js'),
        os.path.join(iz_src, '76-port-chapterhouse.js'),
        os.path.join(iz_src, '77-anc-guilds.js'),
        os.path.join(iz_src, '77z-iziz-style.js'),
        os.path.join(iz_src, '78-transplant.js'),
        os.path.join(iz_src, '78t-iziz-temple-ix.js'),
        os.path.join(iz_src, '78u-iziz-arena-ix.js'),
        os.path.join(iz_src, '78v-iziz-guilds-ix.js'),
        os.path.join(iz_src, '79-government.js'),
        os.path.join(iz_src, '79-iziz-original.js'),
        os.path.join(iz_src, '82-apartments.js'),
        os.path.join(iz_src, '83-amphitheater.js'),
        os.path.join(iz_src, '88y-iziz-matlib.js'),
        os.path.join(iz_src, '8aj-alt-a-bole.js'),
        os.path.join(iz_src, '8aj-alt-d-flat.js'),
        os.path.join(iz_src, '8ak-alt-a-houses.js'),
        os.path.join(iz_src, '8ak-alt-b-civic.js'),
        os.path.join(iz_src, '8ak-alt-c-works.js'),
    ]
    sources = [rel(p) for p in ordered]

    head = _vernacular_head_js(['iziz', 'iziz-ancient', 'highlands'])
    tail = r'''
reportErr = function (m) { _KP_ERRS.push(String(m).slice(0, 500)); };
if (typeof VERN !== "undefined" && VERN) VERN.interiors = true;
var _IZ_SHARED = {};
var IZS_HOLLOW;   /* undefined but while the arena is built (_izProto): the kit's families read it by name */
function _izClear() {
  if (typeof KIT !== "undefined" && KIT.order) KIT.order.forEach(function (n) { KIT.items[n].length = 0; KIT.meshes[n] = null; });
  KOFF = [0, 0, 0]; KXF = null;
}
function _izBake(G) {
  kbake(G);
  KIT.order.forEach(function (n) {
    var im = KIT.meshes[n]; if (!im) return;
    im.name = n; im.userData.kdef = n;
    if (/^vDoor(Leaf|Glass|Hw)/.test(n)) im.userData.doorLeaves = true;
    im.material = _IZ_SHARED[n] || (_IZ_SHARED[n] = im.material);
  });
}

var _IZ_VERN_KEYS = [
  "port_voth_embassy", "port_order_chapterhouse",
  "anc_salvagers_guild", "anc_mercenary_guild"
];

var _IZ_EXTRA = {
  /* 79-iziz-original.js capital monuments */
  iziz_gate: {
    name: "Iziz Outer Plateau Sloped Gatehouse & Moat Bridge", w: 72, d: 86, h: 58, family: "capital-fortress",
    types: ["military", "infrastructure"], wealth: 0.85, variants: 2,
    run: function (G, v) { reseed(7901 + v); izGate(G, 0, 0, 0, v | 0); G.children.forEach(function (c) { c.position.y += 3; }); }
  },
  iziz_barracks: {
    name: "Iziz Citadel Electrified Barracks Block", w: 36, d: 20, h: 18, family: "capital-military",
    types: ["military", "multi-family dwelling"], wealth: 0.75, variants: 2,
    run: function (G, v) { reseed(7911 + v); izBarracks(0, 0, Math.PI, v | 0); }
  },
  iziz_statue: {
    name: "Iziz Art-Deco Heroic Bronze Statue", w: 16, d: 16, h: 45, family: "capital-monument",
    types: ["civic", "landmark"], wealth: 0.8, variants: 3,
    run: function (G, v) { reseed(7921 + v); izStatue(0, 0, 20, (v | 0) % 3, 0, 0); }
  },
  iziz_needle: {
    name: "Iziz Ruined Observation Needle Tower", w: 40, d: 40, h: 112, family: "capital-landmark",
    types: ["civic", "landmark"], wealth: 0.8, variants: 1,
    run: function (G, _v) { reseed(7931); izNeedle(G, 0, 0, 86); }
  },
  iziz_spaceport: {
    name: "Iziz Ruined Spaceport Hub, Pads & Wrecked Freighter", w: 190, d: 190, h: 28, family: "capital-ruin",
    types: ["infrastructure", "landmark"], wealth: 0.85, variants: 1,
    run: function (G, _v) { izSpaceport(G, { x: 0, z: 0 }, 0, 0); }
  },
  iziz_wall_seg: {
    name: "Iziz Outer Rampart & Tetragonal Wedge Tower Segment", w: 46, d: 34, h: 48, family: "capital-fortress",
    types: ["military", "infrastructure"], wealth: 0.75, variants: 1,
    run: function (G, _v) {
      reseed(7941);
      var H = 22, wb = 14, wt = 9;
      kput("izBoxW", [0, H * 0.5, 0], null, [42, H, wb], null);
      kput("izBoxCap", [0, H + 0.7, 0], null, [42.6, 1.4, wt + 1.2], null);
      kput("izWedgeD", [0, 0, 0], null, [wt + 22, H + 22, wt + 10], null);
      kput("izBoxCap", [0, H + 22.45, 0], null, [(wt + 22) * 0.36 + 0.6, 0.9, (wt + 10) * 0.28 + 0.6], null);
    }
  },
  iziz_curtain_seg: {
    name: "Iziz Palace Ancient Curtain Gate & Fluted Sentry Tower", w: 44, d: 24, h: 36, family: "capital-fortress",
    types: ["military", "civic"], wealth: 0.85, variants: 1,
    run: function (G, _v) {
      reseed(7951);
      var H = 16, TH = 30;
      kput("boxC", [-11, H * 0.5, 0], null, [14, H, 7], IZ_CONC_TINT);
      kput("boxC", [11, H * 0.5, 0], null, [14, H, 7], IZ_CONC_TINT);
      kput("boxC", [0, H - 1.5, 0], null, [10, 4, 8.2], IZ_CONC_TINT);
      mesh(lathe({ rFn: function (yy) { return 4.2 * (1 - 0.05 * Math.pow(yy / TH, 4)); }, H: TH, flutes: 12, amp: 0.09, sharp: 2.5, nu: 36, nv: 8 }), MAT.izConcOrange, G, 16, 0, 0);
      kput("slab", [16, TH, 0], null, [5.2, 0.6, 5.2], vC(0xd8d4cc));
    }
  },

  /* Iziz unique Ancients & Alt-Ancients builders not in kits/ancients MP.ANCIENTS */
  iz_alt_bole: { name: "Alt Skyscraper — The Bole", w: 180, d: 180, h: 320, family: "alt-ancient", types: ["civic", "commercial"], wealth: 0.9, variants: 2, fn: buildAltBole },
  iz_alt_flat: { name: "Alt Flatiron — The Undulant", w: 200, d: 120, h: 280, family: "alt-ancient", types: ["civic", "commercial"], wealth: 0.9, variants: 2, fn: buildAltFlat },
  iz_alt_wave_house: { name: "Alt Wave House", w: 48, d: 48, h: 22, family: "alt-ancient", types: ["dwelling-single"], wealth: 0.8, variants: 2, fn: buildAltWaveHouse },
  iz_alt_bridge_house: { name: "Alt Bridge House", w: 56, d: 44, h: 24, family: "alt-ancient", types: ["dwelling-single"], wealth: 0.8, variants: 2, fn: buildAltBridgeHouse },
  iz_alt_fin_apts: { name: "Alt Fin Apartments", w: 84, d: 64, h: 68, family: "alt-ancient", types: ["multi-family dwelling"], wealth: 0.8, variants: 2, fn: buildAltFinApartments },
  iz_alt_amphitheater: { name: "Alt Amphitheater", w: 180, d: 180, h: 52, family: "alt-ancient", types: ["civic"], wealth: 0.85, variants: 2, fn: buildAltAmphitheater },
  iz_alt_radar: { name: "Alt Radar Array", w: 72, d: 72, h: 96, family: "alt-ancient", types: ["science", "military"], wealth: 0.85, variants: 2, fn: buildAltRadar },
  iz_alt_dish: { name: "Alt Deep-Sky Dish", w: 110, d: 110, h: 78, family: "alt-ancient", types: ["science"], wealth: 0.85, variants: 2, fn: buildAltDish },
  iz_alt_mega: { name: "Alt Megastructure", w: 420, d: 420, h: 260, family: "alt-ancient", types: ["landmark", "civic"], wealth: 0.95, variants: 2, fn: buildAltMega },
  iz_apts_c2: { name: "Ancient Stepped Apartments C2", w: 110, d: 90, h: 72, family: "ancient", types: ["multi-family dwelling"], wealth: 0.8, variants: 2, fn: buildAptsC2 },
  iz_alt_office_c: { name: "Ancient Office Block C — The Comb", w: 100, d: 44, h: 24, family: "ancient", types: ["commercial", "civic"], wealth: 0.85, variants: 2, center: true, run: function (G, v) { reseed(6601 + v); officeC(G, (v | 0) % 2); } },
  iz_houses_2: { name: "Ancient Courtyard Houses DEF", w: 120, d: 90, h: 24, family: "ancient", types: ["dwelling-single"], wealth: 0.75, variants: 2, fn: buildHouses2 },
  iz_cultural: { name: "Ancient Cultural Centre — The Wheel", w: 320, d: 320, h: 96, family: "ancient", types: ["civic", "landmark"], wealth: 0.9, variants: 2, fn: buildCultural },
  iz_hotel: { name: "Ancient Hotel — The Terraces", w: 220, d: 220, h: 80, family: "ancient", types: ["hospitality"], wealth: 0.85, variants: 2, fn: buildHotel },
  iz_campus: { name: "Ancient University — The Hill School", w: 520, d: 460, h: 90, family: "ancient", types: ["civic", "education"], wealth: 0.9, variants: 2, fn: buildCampus, center: true },
  iz_government: { name: "Ancient Government — The Assembly", w: 300, d: 300, h: 120, family: "ancient", types: ["civic", "landmark"], wealth: 0.92, variants: 2, fn: buildGovernment },
  iz_amphitheater: { name: "Ancient Amphitheater — The Bowl", w: 220, d: 220, h: 60, family: "ancient", types: ["civic"], wealth: 0.85, variants: 2, fn: buildAmphitheater },
  iz_sky_b: { name: "Ancient Skyscraper B — The Scallop Stack", w: 240, d: 240, h: 340, family: "skyscraper", types: ["commercial", "residential"], wealth: 0.9, variants: 2, fn: buildSkyB },
  iz_sky_c: { name: "Ancient Skyscraper C — The Tripod", w: 260, d: 260, h: 330, family: "skyscraper", types: ["commercial", "civic"], wealth: 0.9, variants: 2, fn: buildSkyC },
  iz_tripod_market: {
    name: "Iziz Reclaimed Tripod Skyscraper & Covered Market", w: 260, d: 260, h: 330, family: "capital-landmark",
    types: ["market", "commercial", "landmark"], wealth: 0.9, variants: 1,
    run: function (G, _v) {
      var skyG = buildSkyC(G, 0, 0, 3);
      var T = {
        awnings: [], post: "tpole", ball: "tbulb", rope: "tpole", col: izsC, culture: "ancients-reclaimed", maxCanopies: 45,
        stall: function (c) {
          kput("tplank", [0, 0.6, 0], null, [3.2, 1.2, 1.8], null);
          kput("shantyRoof", [0, 2.7, 0.2], qEuler(0.18, 0, 0), [3.8, 1, 2.8], c || new THREE.Color(0xc06a3a));
          [-1.7, 1.7].forEach(function (sx) { [-1, 1.3].forEach(function (sz) { kput("tpole", [sx, 1.3, sz], null, [1, 2.6, 1], null); }); });
        }
      };
      tripodMarket(skyG || G, { x: 0, z: 0, hx: 120, hz: 120, ry: 0 }, 3.75, 1, 0, 0, 0, 0, T);
      T.awnings.forEach(function (a) {
        var am = (MAT.tarp || MAT.vAwning || MAT.white).clone();
        am.color = izsC(a.c); am.side = THREE.DoubleSide;
        am.userData = Object.assign({}, am.userData, { fam: (am.userData && am.userData.fam) || "tarp" });
        G.add(new THREE.Mesh(a.g, am));
      });
      while (scene.children.length) G.add(scene.children[0]);
    }
  },
  iz_sky_d: { name: "Ancient Skyscraper D — The Monolith", w: 240, d: 240, h: 320, family: "skyscraper", types: ["commercial", "civic"], wealth: 0.9, variants: 2, fn: buildSkyD },
  iz_sky_e: { name: "Ancient Skyscraper E — The Sail", w: 240, d: 240, h: 340, family: "skyscraper", types: ["commercial"], wealth: 0.9, variants: 2, fn: buildSkyE },
  iz_sky_f: { name: "Ancient Skyscraper F — The Trays", w: 240, d: 240, h: 320, family: "skyscraper", types: ["commercial"], wealth: 0.9, variants: 2, fn: buildSkyF }
};

/* Register all 16 distinct Iziz Original (iz_orig_*) and 20 Ancient Iziz Style (iz_anc_*) TRANS designs */
Object.keys(IZ_ORIG || {}).forEach(function (tk) {
  if (TRANS_EXCLUDE[tk] || tk === "pent" || tk === "hept") return;
  var O = IZ_ORIG[tk], rh = TREFHALF[tk] || [O.size * 0.35, O.size * 0.35];
  var hEst = tk === "palace" ? 108 : (O.tall ? 48 : 16);
  _IZ_EXTRA["iz_orig_" + tk] = {
    name: "Iziz Original — " + O.name, w: +(rh[0] * 2).toFixed(1), d: +(rh[1] * 2).toFixed(1), h: hEst,
    family: tk === "palace" ? "capital-palace" : "iziz-original",
    types: tk === "palace" ? ["civic", "palace", "landmark"] : tk === "stall" ? ["market"] : tk === "fountain" ? ["plaza"] : ["dwelling-single"],
    wealth: tk === "palace" ? 0.98 : 0.65, variants: tk === "palace" ? 1 : 3,
    trans: { kind: tk, modes: tk === "palace" ? ["orig"] : ["orig", "rehab", "ruin"] }
  };
});
Object.keys(IZS_BY || {}).forEach(function (tk) {
  if (TRANS_EXCLUDE[tk]) return;
  var A = IZS_BY[tk], rh = TREFHALF[tk] || [A.size * 0.35, A.size * 0.35];
  var hEst = tk === "temple" ? 68 : tk === "arena" ? 42 : (A.tall ? 44 : 18);
  _IZ_EXTRA["iz_anc_" + tk] = {
    name: "Iziz Ancient Style — " + A.name, w: +(rh[0] * 2).toFixed(1), d: +(rh[1] * 2).toFixed(1), h: hEst,
    family: (tk === "temple" || tk === "arena") ? "capital-landmark" : "iziz-ancient",
    types: tk === "temple" ? ["religious", "landmark"] : tk === "arena" ? ["civic", "landmark"] : ["dwelling-single"],
    wealth: (tk === "temple" || tk === "arena") ? 0.95 : 0.7, variants: (tk === "temple" || tk === "arena") ? 1 : 3,
    trans: { kind: tk, modes: (tk === "temple" || tk === "arena") ? ["anc"] : ["anc", "ancrehab", "ancruin"] }
  };
});

function _izDims() {
  var out = {};
  _IZ_VERN_KEYS.forEach(function (k) {
    var D = VERN.defs[k]; if (!D) return;
    out[k] = { w: +(D.w || 12), d: +(D.d || 12), h: +(D.h || 12), fw: D.fw == null ? undefined : +D.fw, fd: D.fd == null ? undefined : +D.fd,
      name: D.name || k, family: D.family || "capital-civic", types: [].concat((D.tags && D.tags.type) || []), wealth: (D.tags && D.tags.wealth) || 0.75,
      variants: D.nv || D.variants || 2 };
  });
  Object.keys(_IZ_EXTRA).forEach(function (k) {
    var d = _IZ_EXTRA[k];
    out[k] = { w: d.w, d: d.d, h: d.h, name: d.name, family: d.family, types: d.types.slice(), wealth: d.wealth, variants: d.variants };
  });
  return out;
}

function _izProto(key, v, o) {
  if (_IZ_VERN_KEYS.indexOf(key) >= 0 && VERN.defs[key]) {
    var D = VERN.defs[key], Gv = new THREE.Group(); Gv.name = key + "#" + (v | 0); var r0 = REG.length;
    _izClear(); if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();
    try {
      withFlatGround(function () {
        VERN.place(Gv, key, 0, 0, 0, { y: 0, v: v | 0, w: (o && o.w != null) ? o.w : 1 });
        if (key === "anc_salvagers_guild" && VERN.defs.anc_salvagers_ix) VERN.place(Gv, "anc_salvagers_ix", 0, 0, 0, { y: 0, v: v | 0 });
        if (key === "anc_mercenary_guild" && VERN.defs.anc_mercenary_ix) VERN.place(Gv, "anc_mercenary_ix", 0, 0, 0, { y: 0, v: v | 0 });
      });
      _izBake(Gv);
    } catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); return null; }
    finally { REG.length = r0; _izClear(); }
    var doors = (typeof KDOOR !== "undefined" && KDOOR && KDOOR.list) ? KDOOR.list.map(function (R) {
      return { id: R.id, at: R.at, hinge: R.hinge, p0: R.p0, yaw: R.yaw, sign: R.sign, w: R.w, h: R.h, t: R.t, kind: R.kind || "swing", pair: !!R.pair, style: R.style || null, locked: false };
    }) : [];
    if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();
    Gv.userData = { key: key, v: v | 0, w: +(D.w || 12), d: +(D.d || 12), h: +(D.h || 12), doors: doors };
    return Gv;
  }

  var d = _IZ_EXTRA[key]; if (!d) return null;
  var G = new THREE.Group(); G.name = key + "#" + (v | 0); var r1 = REG.length;
  _izClear(); if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();
  try {
    withFlatGround(function () {
      if (d.trans) {
        TRANS.root = null; TRANS.groups.length = 0;
        var mode = d.trans.modes[(v | 0) % d.trans.modes.length];
        /* the arena as the city builds it (settlements/iziz targets/city 90a): at 0.82, the scale its ring of bays and aisles
           (78u, the interiors item's 48 x 0.82) are drawn at, and hollow (IZS_HOLLOW.arena: the four portals cut through
           the shell and the passages under the stands opened), so the gates lead to the floor and the aisles to the seats */
        var _isArena = d.trans.kind === "arena";
        if (_isArena) IZS_HOLLOW = { arena: true };   /* the closure's own (declared at the tail's head): the bundle's globalThis is a proxy the kit's bare name never reads */
        try { TRANS.place(G, d.trans.kind, mode, 0, 0, 0, _isArena ? 0.82 : 1, 8800 + (v | 0), null, 0); }
        finally { IZS_HOLLOW = undefined; }
        if (d.trans.kind === "temple" && VERN.defs.iziz_temple_ix) VERN.place(G, "iziz_temple_ix", 0, 0, 0, { y: 0, v: 0 });
        if (d.trans.kind === "arena" && VERN.defs.iziz_arena_ix) VERN.place(G, "iziz_arena_ix", 0, 0, 0, { y: 0, v: 0 });
        TRANS.root = null; TRANS.groups.length = 0;
      } else if (d.run) {
        d.run(G, v | 0);
      } else if (d.fn) {
        d.fn(G, 0, 0, (v | 0) % 2);
      }
    });
    _izBake(G);
    if (d.center) {
      G.updateMatrixWorld(true);
      var bx = new THREE.Box3().setFromObject(G);
      if (isFinite(bx.min.x) && isFinite(bx.max.x)) {
        var cx = (bx.min.x + bx.max.x) * 0.5, cz = (bx.min.z + bx.max.z) * 0.5;
        G.children.forEach(function (ch) { ch.position.x -= cx; ch.position.z -= cz; });
      }
    }
  } catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); return null; }
  finally { REG.length = r1; _izClear(); }
  if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();
  G.userData = { key: key, v: v | 0, w: d.w, d: d.d, h: d.h, doors: [] };
  return G;
}

function _izBind(K) { return (K && K.bindMat) ? K.bindMat("iziz", MAT, { tile: K.ANCIENT_TILES }) : null; }
''' + _register_tail_ex(kit_id, '{ id: %s, name: %s, culture: %s, lineage: "vernacular", pack: "iziz", dims: _izDims, proto: _izProto, bind: _izBind, trades: {}, errors: _KP_ERRS }' % (
        json.dumps(kit_id), json.dumps(spec['name']), json.dumps(spec['culture'])))

    js = safe('/* KRATOR_KITS bundle: %s (skipped_kits_sealers.py, read in place) */%s%s%s%s%s%s' % (
        kit_id, NL, IIFE_OPEN, head, _concat_ordered(ordered), tail, IIFE_CLOSE))
    return js, sources


# ==============================================================================
# 9. XANADU & QIBLAI SETTLEMENT SUB-KITS + XANADU CITADEL/FORTS/EXTRAS
#    (flashing-eye, azure-dream, viridian, opal-ford, thalaba, marches, tempest, xanadu-citadel)
# ==============================================================================
def _seal_xanadu_settlement(spec):
    kit_id = spec['id']
    xdir = os.path.join(ROOT, 'kits', 'xanadu')
    if xdir not in sys.path:
        sys.path.insert(0, xdir)
    import xanadu as kxa
    xbundle = _load_mod('_sk_xa_kb', os.path.join(xdir, 'kit_bundle.py'))

    fmap = {}
    for p in xbundle.files(scrap=False, qiblai=bool(spec.get('needs_qiblai'))):
        fmap[os.path.basename(p)] = p

    # Core rand / rubble / ruins / interiors when needed by forts or hollow citadel buildings
    if spec.get('needs_rand'):
        fmap['08-core-rand.js'] = os.path.join(ROOT, 'core', 'rand', '08-core-rand.js')
    if spec.get('needs_forts'):
        fmap['08-core-rand.js'] = os.path.join(ROOT, 'core', 'rand', '08-core-rand.js')
        fmap['37c-core-rubble.js'] = os.path.join(ROOT, 'core', 'terrain', '37c-core-rubble.js')
        fmap['20-core-ruins.js'] = os.path.join(ROOT, 'core', 'ruins', '20-core-ruins.js')
        fmap['80f-xa-fort-data.js'] = kxa.path('80f-xa-fort-data.js')
        fmap['80g-xa-fort.js'] = kxa.path('80g-xa-fort.js')
    if spec.get('needs_hollow_citadel') or spec.get('needs_hollow_xak'):
        for fn in kxa.HOLLOW_VERN:
            fmap[fn] = os.path.join(ROOT, 'kits', 'iziz-vernacular', 'src', fn)
    if spec.get('needs_hollow_xak'):
        fmap['89zz-xak-hollow.js'] = os.path.join(xdir, 'extra', '89yh-xak-hollow.js')

    for rel_f in spec.get('extra_files', ()):
        full_p = os.path.join(ROOT, *rel_f.split('/'))
        # Prefix with '89zz-' if needed to ensure settlement builders run after Qiblai/Xanadu helpers
        sort_key = spec.get('sort_overrides', {}).get(rel_f, os.path.basename(full_p))
        fmap[sort_key] = full_p

    ordered = [fmap[k] for k in sorted(fmap)]
    sources = [rel(p) for p in ordered]

    extra_pre = ''
    if spec.get('interior_sets'):
        ix_mod = _load_mod('_sk_xa_ix', os.path.join(ROOT, 'kits', 'interiors', 'kit_bundle.py'))
        extra_pre += ix_mod.bundle(spec['interior_sets']) + NL + 'var KratorInteriors = (typeof KratorInteriors !== "undefined" && KratorInteriors) || XAK_WIN.KratorInteriors || _KP_WIN.KratorInteriors;' + NL
        sources.append('kits/interiors/kit_bundle.py')

    body_chunks = []
    for f in ordered:
        bn = os.path.basename(f)
        body_chunks.append('/* ---- %s ---- */%s%s%s;%s' % (rel(f), NL, rd(f), NL, NL))
        if bn == '20-core-glass.js':
            body_chunks.append('KDOOR = XAK_WIN.KDOOR; KGLASS = XAK_WIN.KGLASS;' + NL)
        elif bn == '08-core-rand.js':
            body_chunks.append('KRAND = XAK_WIN.KRAND;' + NL)
        elif bn == '37c-core-rubble.js':
            body_chunks.append('var KRUBBLE = XAK_WIN.KRUBBLE;' + NL)
        elif bn == '20-core-ruins.js':
            body_chunks.append('var KRUINS = XAK_WIN.KRUINS;' + NL)
        elif bn == '80g-xa-fort.js' and spec.get('needs_hollow_xak'):
            body_chunks.append(
                'if (typeof xfIxHost === "function" && typeof XF_PLANS !== "undefined" && XF_PLANS.watch) {'
                ' xfIxHost("xa_fort_beacon", Object.assign({}, XF_PLANS.watch, { buildings: XF_PLANS.watch.buildings.filter(function (b) { return b.kind !== "keep"; }) }), "Beacon fort");'
                '}' + NL
            )

    kfilter = spec['key_filter']
    pack_key = spec.get('pack', 'xanadu')
    trades = load_skipped_trades_map(spec)

    xak_closure = (
        'var _XAK = (function(){' + NL +
        xbundle.HEAD +
        'var KRAND; var KMAT = _KP_WIN.KMAT || _HOST_ROOT.KMAT;' + NL +
        extra_pre +
        ''.join(body_chunks) +
        xbundle.TAIL
            .replace("if (!/^xa_/.test(k)) return;", "if (!(new RegExp(%s)).test(k)) return;" % json.dumps(kfilter))
            .replace(
                "function xakBind(K) { if (!K || !K.bindMat || !K.packed || !K.packed('xanadu', 'xWash')) return null; return K.bindMat('xanadu', MAT, { tile: K.ANCIENT_TILES }); }",
                "function xakBind(K) { if (!K || !K.bindMat) return null; var b = K.bindMat('xanadu', MAT, { tile: K.ANCIENT_TILES });"
                " if (K.packed && K.packed('qiblai', 'qAshlar')) K.bindMat('qiblai', MAT, { tile: K.ANCIENT_TILES });"
                " if (%s !== 'xanadu' && %s !== 'qiblai' && K.packed && K.packed(%s, 'feRoof')) K.bindMat(%s, MAT, { tile: K.ANCIENT_TILES });"
                " return b; }" % (json.dumps(pack_key), json.dumps(pack_key), json.dumps(pack_key), json.dumps(pack_key))
            ) +
        '})();' + NL
    )

    kmat_pre = _concat_ordered([
        os.path.join(ROOT, 'core', 'materials', 'record', '23-mat-record.js'),
        os.path.join(ROOT, 'core', 'materials', 'record', '24-tex-def.js'),
        os.path.join(ROOT, 'core', 'materials', 'record', '25-matlib-host.js'),
        os.path.join(ROOT, 'core', 'materials', 'record', '26-matlib-bind.js'),
    ])

    wrap = (
        '/* KRATOR_KITS bundle: %s (skipped_kits_sealers.py) */%s' % (kit_id, NL) +
        IIFE_OPEN + WINDOW_PROXY_HEAD + kmat_pre + xak_closure +
        'var _KF = new RegExp(%s);' % json.dumps(kfilter) + NL +
        'function _xsDims() { var raw = _XAK.dims(), out = {}; Object.keys(raw).forEach(function (k) { if (_KF.test(k)) out[k] = raw[k]; }); return out; }' + NL +
        'function _xsProto(k, v, o) { if (!_KF.test(k)) return null; return _XAK.proto(k, v | 0, Object.assign({ carved: true }, o || {})); }' + NL +
        _register_tail_ex(kit_id, '{ id: %s, name: %s, culture: %s, lineage: "xanadu", pack: %s, dims: _xsDims, proto: _xsProto, bind: _XAK.bind, trades: %s, errors: _XAK.errors || [] }' % (
            json.dumps(kit_id), json.dumps(spec['name']), json.dumps(spec['culture']), json.dumps(pack_key), json.dumps(trades, sort_keys=True))) +
        IIFE_CLOSE
    )
    return safe(wrap), sources


# ==============================================================================
# 10. GILA (settlements/gila/src/66-gl-works.js — 4 bespoke Lizardmen salt-village buildings)
# ==============================================================================
def _seal_gila(spec):
    kit_id = spec['id']
    # Build via _seal_core_engine on kits/lizardmen + settlements/gila/src/66-gl-works.js, filtering ^gl-
    lz_spec = {
        'id': kit_id,
        'name': spec['name'],
        'culture': 'lizardmen',
        'lineage': 'core_engine',
        'dir': 'kits/lizardmen',
        'pack': 'lizardmen',
    }
    raw_js, sources = _kp._seal_core_engine(lz_spec)
    gl_file = os.path.join(ROOT, 'settlements', 'gila', 'src', '66-gl-works.js')
    gl_code = '/* ---- %s ---- */%s%s%s;' % (rel(gl_file), NL, rd(gl_file), NL)
    # Inject 66-gl-works.js right before reportErr in tail, and filter DEFS to ^gl-
    anchor = 'reportErr = function (m)'
    assert anchor in raw_js
    patched = raw_js.replace(
        anchor,
        gl_code + NL + anchor,
        1
    ).replace(
        'var d = DEFS[k]; if (!d) return;',
        'if (!/^gl-/.test(k)) return; var d = DEFS[k]; if (!d) return;'
    ).replace(
        'if (typeof DEFS === "undefined" || !DEFS[key] || typeof place !== "function") return null;',
        'if (!/^gl-/.test(key) || typeof DEFS === "undefined" || !DEFS[key] || typeof place !== "function") return null;'
    )
    return safe(patched), sources + [rel(gl_file)]


# ==============================================================================
# 11. GIRDER & MAV'S REFUGE (kits/beast-riders/towns.py — sealed town architecture ports without base64 bloat)
# ==============================================================================
def _seal_beast_town(spec):
    kit_id = spec['id']
    br_dir = os.path.join(ROOT, 'kits', 'beast-riders')
    if br_dir not in sys.path:
        sys.path.insert(0, br_dir)
    import towns as br_towns

    T_orig = br_towns.GIRDER if kit_id == 'girder' else br_towns.MAVS
    # Build metadata-only KMAT.pack (zero base64 image bloat in .bundle.js; Godot & sidecars read settlements/<town>/tex!)
    tex_dir = os.path.join(ROOT, 'settlements', T_orig['town'], 'tex')
    fams = json.load(open(os.path.join(tex_dir, 'pack.json'), encoding='utf-8'))['families']
    want = lambda f: f in T_orig['families'] or ('f_*' in T_orig['families'] and f.startswith('f_'))
    meta_entries = []
    for fam in sorted(fams):
        if not want(fam):
            continue
        e = fams[fam]
        fe = {
            'lib': e['lib'], 'scale': e['scale'], 'metal': e['metal'], 'normalScale': e['normalScale'],
            'specular': e.get('specular', 0.5), 'breakup': e.get('breakup'),
            'tint': e['tint']['keep'], 'mean': e['tint']['mean']
        }
        if e.get('cell'):
            fe['cell'] = e['cell']
        meta_entries.append('  %s: %s' % (json.dumps(fam), json.dumps(fe, sort_keys=True)))
    light_pack_js = "KMAT.pack(%s, {\n%s\n});\n" % (json.dumps(T_orig['pack']), ',\n'.join(meta_entries))

    parts, sources = [], []
    for f in T_orig['files']:
        if f == 'DOOR':
            name = 'core/door (sealed)'
            body = 'var BRT_DOOR_ROOT = { THREE: THREE };\n'
            for df in br_towns.DOOR_FILES:
                src = rd(os.path.join(ROOT, *df.split('/')))
                body += '/* -- %s -- */\n%s\n' % (df, src.replace(br_towns.DOOR_ROOT, '})(BRT_DOOR_ROOT);'))
                sources.append(df)
            body += 'var KDOOR = BRT_DOOR_ROOT.KDOOR, KGLASS = BRT_DOOR_ROOT.KGLASS;\n'
        elif f == 'HOOK':
            p = os.path.join(br_dir, 'towns', 'hook.js')
            name, body = rel(p), rd(p)
            sources.append(name)
        elif f == 'PORTS':
            p = os.path.join(br_dir, 'towns', br_towns.PORT_FILE[T_orig['town']])
            name, body = rel(p), rd(p)
            sources.append(name)
        elif f == 'PACK':
            name, body = 'pack-metadata', light_pack_js
        elif f == 'BUNDLE':
            name, body = 'furniture+interiors', br_towns._furniture(T_orig)
        else:
            p = os.path.join(ROOT, *f.split('/'))
            name, body = f, rd(p)
            if f.endswith('25-matlib-host.js'):
                body = body.replace(
                    "if(typeof window !== 'undefined') window._texPending = 0;",
                    "if(typeof window !== 'undefined' && window._texPending == null) window._texPending = 0;"
                )
            for mod, var in (('23-mat-record.js', 'KMAT'), ('24-tex-def.js', 'TEX')):
                if f.endswith(mod):
                    body = body.replace("if(typeof window !== 'undefined') window.%s = %s;" % (var, var), '')
            sources.append(name)
        parts.append('/* ---- %s ---- */\n%s\n;\n' % (name, body))
        bn_f = os.path.basename(f)
        cb = _bind_core_vars(bn_f, body)
        if cb:
            parts.append(cb)
        if f == 'BUNDLE':
            parts.append('var KratorFurniture = (typeof KratorFurniture !== "undefined" && KratorFurniture) ? KratorFurniture : _KP_WIN.KratorFurniture;\n')
            parts.append('var KratorInteriors = (typeof KratorInteriors !== "undefined" && KratorInteriors) ? KratorInteriors : _KP_WIN.KratorInteriors;\n')
        elif bn_f == '44-core-ports.js':
            parts.append('var KPORT = (typeof KPORT !== "undefined" && KPORT) ? KPORT : _KP_WIN.KPORT;\n')
        elif bn_f == '20-core-roomlight-host.js':
            parts.append('var KNLV = (typeof KNLV !== "undefined" && KNLV) ? KNLV : _KP_WIN.KNLV;\n')
        elif bn_f == '50-core-furnish.js':
            parts.append('var KFURN = (typeof KFURN !== "undefined" && KFURN) ? KFURN : _KP_WIN.KFURN;\n')
        if f.endswith(('45-kit.js', '47-texture.js')):
            parts.append(STAMP_SKIPPED_MATS_JS)

    # Read declared DIMS from 60-br-ports.js so footprints match verify.py's audited boxes
    ports_js = rd(os.path.join(br_dir, 'src', '60-br-ports.js'))
    m_dims = re.search(r'var DIMS = (\{[\s\S]*?\n  \});', ports_js)
    dims_table_js = m_dims.group(1) if m_dims else '{}'
    trades = load_skipped_trades_map(spec)

    town_closure = (
        'var _TOWN = (function(){\n'
        '  var scene = new THREE.Group(), renderer = { toneMapping: 0, toneMappingExposure: 1, capabilities: { getMaxAnisotropy: function () { return 4; } } }, camera = null, FAST = false;\n'
        '  function ERR(m) { _KP_ERRS.push(String(m).slice(0, 500)); }\n'
        '  var BRT_TOWN = { name: %s, tracker: null, port: function (T) { %s = T; BRT_TOWN.tracker = T; },'
        '    furn: function () { return typeof %s !== "undefined" ? %s : null; } };\n' % (
            json.dumps(T_orig['town']), T_orig['port'], T_orig['furn'], T_orig['furn']) +
        ''.join(parts) +
        '  return BRT_API();\n'
        '})();\n'
    )

    tail = (
        'var _BRT_DIMS = ' + dims_table_js + ';' + NL +
        'var _BRT_BUILT = null;' + NL +
        'function _brtEnsure() {' + NL +
        '  if (!_BRT_BUILT) {' + NL +
        '    try { _BRT_BUILT = _TOWN.build(); } catch (e) { _KP_ERRS.push("town.build: " + String(e && e.message || e)); _BRT_BUILT = {}; }' + NL +
        '  }' + NL +
        '  return _BRT_BUILT;' + NL +
        '}' + NL +
        'function _brtDims() {' + NL +
        '  var out = {}, B = _brtEnsure();' + NL +
        '  (_TOWN.defs || []).forEach(function (D) {' + NL +
        '    var vs = B[D.key] || [], dm = _BRT_DIMS[D.key] || [];' + NL +
        '    if (!vs.length) return;' + NL +
        '    var ws = vs.map(function (_, i) { return (dm[i] && dm[i][0]) || 12; });' + NL +
        '    var ds = vs.map(function (_, i) { return (dm[i] && dm[i][1]) || 12; });' + NL +
        '    var hs = vs.map(function (_, i) { return (dm[i] && dm[i][2]) || 8; });' + NL +
        '    out[D.key] = {' + NL +
        '      w: Math.max.apply(null, ws), d: Math.max.apply(null, ds), h: Math.max.apply(null, hs),' + NL +
        '      name: D.name || D.key, family: D.family || "beast-rider", types: (D.types || []).slice(),' + NL +
        '      wealth: 0.5, variants: vs.length, aerial: !!(D.aerial || D.key === "br_port_mavs_rain_canopy")' + NL +
        '    };' + NL +
        '  });' + NL +
        '  return out;' + NL +
        '}' + NL +
        'function _brtProto(key, v) {' + NL +
        '  var B = _brtEnsure(), vs = B[key];' + NL +
        '  if (!vs || !vs.length) return null;' + NL +
        '  var idx = ((v | 0) % vs.length + vs.length) % vs.length;' + NL +
        '  var V = vs[idx], dmList = _BRT_DIMS[key] || [], dm = dmList[idx] || dmList[0] || [12, 12, 8];' + NL +
        '  var g = V.group.clone(true);' + NL +
        '  g.traverse(function (m) {' + NL +
        '    if (m.isMesh && m.material && m.material.userData && !m.material.userData.fam) {' + NL +
        '      m.material.userData.fam = (m.userData && m.userData.fam) || m.material.userData.texFamily || m.material.userData.family || "timber";' + NL +
        '    }' + NL +
        '  });' + NL +
        '  g.userData = { key: key, v: idx, w: dm[0], d: dm[1], h: dm[2], doors: V.doors || [] };' + NL +
        '  return g;' + NL +
        '}' + NL +
        _register_tail_ex(kit_id, '{ id: %s, name: %s, culture: "beast-rider", lineage: "catalog", pack: %s, dims: _brtDims, proto: _brtProto, bind: function () { return null; }, trades: %s, errors: _KP_ERRS }' % (
            json.dumps(kit_id), json.dumps(spec['name']), json.dumps(spec.get('pack')), json.dumps(trades, sort_keys=True)))
    )

    js = safe(
        '/* KRATOR_KITS bundle: %s (skipped_kits_sealers.py, via kits/beast-riders/towns.py) */%s' % (kit_id, NL) +
        IIFE_OPEN + WINDOW_PROXY_HEAD + town_closure + tail + IIFE_CLOSE
    )
    return js, sources


# ==============================================================================
# 12. LONGSONG (settlements/longsong/src — History Monks Monastery Sections & Forbidden Vault)
# ==============================================================================
def _seal_longsong(spec):
    kit_id = spec['id']
    ls_src = os.path.join(ROOT, 'settlements', 'longsong', 'src')
    core_dir = os.path.join(ROOT, 'core')

    pre_files = [
        os.path.join(core_dir, 'shader', '06-core-khook.js'),
        os.path.join(core_dir, 'shader', '06b-core-kcolor.js'),
        os.path.join(core_dir, 'rand', '08-core-rand.js'),
        os.path.join(core_dir, 'materials', 'record', '23-mat-record.js'),
        os.path.join(core_dir, 'materials', 'record', '24-tex-def.js'),
        os.path.join(core_dir, 'materials', 'record', '25-matlib-host.js'),
        os.path.join(core_dir, 'tags', '50-core-tags.js'),
        os.path.join(core_dir, 'tags', '52-core-tags-vocab.js'),
        os.path.join(ls_src, '15-ls-tune.js'),
        os.path.join(ls_src, '40-ls-plan.js'),
        os.path.join(ls_src, '40c-ls-rooms.js'),
        os.path.join(ls_src, '62-ls-arch.js'),
        os.path.join(ls_src, '63-ls-signs.js'),
    ]
    mon_file = os.path.join(ls_src, '64-ls-monastery.js')
    vault_file = os.path.join(ls_src, '66-ls-vault.js')
    sources = [rel(p) for p in pre_files + [mon_file, vault_file]]

    # Partition 64-ls-monastery.js at its section markers so individual buildings AND the full monastery complex can be built!
    mon_txt = rd(mon_file).replace('\r\n', '\n')
    mon_lines = mon_txt.splitlines(True)

    # Section start lines (0-indexed) identified from 64-ls-monastery.js
    sec_markers = [
        ('ls_outer_wall', 'Outer Wall & Six Wardens\' Towers', ['military', 'infrastructure'], '// ---------------------------------------------------------------- the outer wall, its towers and gates'),
        ('ls_great_gate', 'The Great Parabolic Gate & Twin Pylons', ['civic', 'military'], '// ---------------------------------------------------------------- the Great Gate: the parabolic arch between two pylons'),
        ('ls_ward_rows', 'Shol Ward Terraces, Avenue & Rows', ['multi-family dwelling', 'civic'], "// ---------------------------------------------------------------- the ward: the terraces' retaining walls, the avenue, the rows"),
        ('ls_great_stair', 'The Potala Great Stair & White Palace Base', ['infrastructure', 'civic'], "// ---------------------------------------------------------------- the Great Stair and the White Palace's base (L1)"),
        ('ls_white_palace', 'The White Palace & Debate Court', ['civic', 'religious'], '// ---------------------------------------------------------------- the White Palace round the Debate Court (L2-L4)'),
        ('ls_drum_halls', 'Assembly Drum, Hall of Hours & Observatory', ['religious', 'science'], '// ---------------------------------------------------------------- the drum halls: the Assembly, the Hall of Hours, the Observatory'),
        ('ls_red_palace', 'The Red Palace & Gilded Hip Roofs', ['religious', 'palace', 'landmark'], '// ---------------------------------------------------------------- the Red Palace (R1-R3) and its wings; the gilded roofs over it'),
        ('ls_louvre_tower', 'Eastern Watch & Archive Louvre Tower', ['civic', 'education'], "// ---------------------------------------------------------------- the Eastern Watch: the Archive's louvre tower"),
        ('ls_lower_gate', 'The Lower Gate', ['civic', 'military'], '// ---------------------------------------------------------------- the Lower Gate (L1)'),
        ('ls_closed_ward', 'Closed Ward, Specimen Hall & Meditation Cells', ['religious', 'dwelling-single'], "// ---------------------------------------------------------------- the rock top's other houses: the Closed Ward, the specimen hall, the meditation cells, the rear shrine"),
        ('ls_printing_house', 'Order Printing House & Conoid Hall of Forms', ['industry', 'education'], "// ---------------------------------------------------------------- the Order's own in the ward: the Printing House (a small Archive), the Hall of Forms"),
        ('ls_chapter_court', 'Circular Chapterhouse Forecourt & Tea Rotunda', ['plaza', 'religious'], "// ---------------------------------------------------------------- the Chapterhouse Court (the pilgrims' square inside the gate)"),
    ]
    end_marker = '// ---------------------------------------------------------------- outside the wall: the mani wall, the chorten garden'
    checks_marker = "// ---------------------------------------------------------------- the monastery's own checks"

    idx_first = mon_txt.index(sec_markers[0][3])
    mon_preamble = mon_txt[:idx_first]
    idx_checks = mon_txt.index(checks_marker)

    instrumented_mon = [mon_preamble, 'var _LS_SECS = {};\nfunction _lsFlushSec(id) {\n  var g = new THREE.Group(); g.name = id;\n'
                        '  for (var k in ARCH.A) {\n    var S = ARCH.A[k]; if (!S || !S.p || !S.p.length) continue;\n'
                        '    var bg = new THREE.BufferGeometry();\n'
                        '    bg.setAttribute("position", new THREE.Float32BufferAttribute(S.p, 3));\n'
                        '    bg.setAttribute("normal", new THREE.Float32BufferAttribute(S.n, 3));\n'
                        '    bg.setAttribute("uv", new THREE.Float32BufferAttribute(S.u, 2));\n'
                        '    bg.setAttribute("color", new THREE.Float32BufferAttribute(S.c, 3));\n'
                        '    var mt = (ARCH.MATS[k] || ARCH.MATS.wall)();\n'
                        '    mt.userData = mt.userData || {}; mt.userData.fam = k.replace(/^v-/, "");\n'
                        '    var m = new THREE.Mesh(bg, mt); m.name = "longsong:" + k;\n'
                        '    g.add(m); S.p = []; S.n = []; S.u = []; S.c = [];\n  }\n'
                        '  _LS_SECS[id] = g;\n}\n']

    for i, (sid, sname, stypes, marker) in enumerate(sec_markers):
        start_i = mon_txt.index(marker)
        next_marker = sec_markers[i + 1][3] if i + 1 < len(sec_markers) else end_marker
        end_i = mon_txt.index(next_marker)
        instrumented_mon.append(mon_txt[start_i:end_i])
        instrumented_mon.append('\n_lsFlushSec(%s);\n' % json.dumps(sid))

    # Remaining monastery grounds (mani wall, held water garden, chortens, prayer wheels, flags) up to checks_marker
    start_rest = mon_txt.index(end_marker)
    instrumented_mon.append(mon_txt[start_rest:idx_checks])
    instrumented_mon.append('\n_lsFlushSec("ls_grounds_shrines");\n')

    # Vault
    vault_txt = rd(vault_file).replace('\r\n', '\n')

    head = (
        WINDOW_PROXY_HEAD +
        'var scene = new THREE.Group(), renderer = { capabilities: { getMaxAnisotropy: function () { return 4; } } };' + NL +
        'var reportErr = function (m) { _KP_ERRS.push(String(m).slice(0, 500)); };' + NL +
        'var REG = [], REGISTER = function (r) { REG.push(r); return r; }, TICKS = [];' + NL +
        'var KWALK = { block: function () {}, floor: function () {}, strip: function () {}, door: function () {} };' + NL +
        'var BIO = { record: function () {}, tagReg: function () { return null; } };' + NL +
        'var KSCHED = { timeline: function () { return { at: function () { return { value: 0.8 }; } }; } };' + NL +
        'var _mark = function () {};' + NL +
        '/* Deterministic rock + ward terrace terrain height from LS plan data */' + NL +
        'function terrainH(x, z) {' + NL +
        '  if (typeof LS === "undefined") return 0;' + NL +
        '  var ry = LS.rockY(x, z);' + NL +
        '  if (ry > 0.05) return ry;' + NL +
        '  if (LS.inWard(x, z)) return LS.wardY(z);' + NL +
        '  return z < -196 ? -8.5 : 0;' + NL +
        '}' + NL +
        'var _LS_PRNG = 3301; function reseed(s) { _LS_PRNG = (s >>> 0) || 1; }' + NL +
        'function rng() { _LS_PRNG = (_LS_PRNG + 0x6D2B79F5) | 0; var t = Math.imul(_LS_PRNG ^ (_LS_PRNG >>> 15), 1 | _LS_PRNG); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }' + NL +
        'var clamp = function (v, a, b) { return v < a ? a : v > b ? b : v; }, lerp = function (a, b, t) { return a + (b - a) * t; };' + NL
    )

    sec_meta_js = json.dumps([
        {'key': sid, 'name': 'Longsong — ' + sname, 'types': stypes}
        for (sid, sname, stypes, _) in sec_markers
    ])

    tail = (
        '_lsFlushSec("longsong_vault");' + NL +
        '/* Move any direct scene meshes (instanced prayer wheels / flags) into ls_grounds_shrines */' + NL +
        'scene.children.slice().forEach(function (ch) {' + NL +
        '  if (ch.isMesh || ch.isInstancedMesh || ch.isGroup) {' + NL +
        '    scene.remove(ch);' + NL +
        '    if (_LS_SECS.ls_grounds_shrines) _LS_SECS.ls_grounds_shrines.add(ch);' + NL +
        '  }' + NL +
        '});' + NL +
        'var _LS_META = ' + sec_meta_js + ';' + NL +
        'var _LS_BUILT = {};' + NL +
        'function _lsFinalizeGroup(srcG, centerXZ, liftBase) {' + NL +
        '  var g = srcG.clone(true); g.updateMatrixWorld(true);' + NL +
        '  var bx = new THREE.Box3().setFromObject(g);' + NL +
        '  var cx = centerXZ ? (bx.min.x + bx.max.x) * 0.5 : 0;' + NL +
        '  var cz = centerXZ ? (bx.min.z + bx.max.z) * 0.5 : 0;' + NL +
        '  var cy = liftBase ? bx.min.y : 0;' + NL +
        '  g.children.forEach(function (ch) { ch.position.x -= cx; ch.position.y -= cy; ch.position.z -= cz; });' + NL +
        '  var w = Math.max(4, +(bx.max.x - bx.min.x).toFixed(1));' + NL +
        '  var d = Math.max(4, +(bx.max.z - bx.min.z).toFixed(1));' + NL +
        '  var h = Math.max(2, +(bx.max.y - bx.min.y).toFixed(1));' + NL +
        '  return { group: g, w: w, d: d, h: h };' + NL +
        '}' + NL +
        '_LS_META.forEach(function (M) {' + NL +
        '  if (_LS_SECS[M.key] && _LS_SECS[M.key].children.length) {' + NL +
        '    var info = _lsFinalizeGroup(_LS_SECS[M.key], true, true);' + NL +
        '    _LS_BUILT[M.key] = { name: M.name, types: M.types, family: "monastery", wealth: 0.8, group: info.group, w: info.w, d: info.d, h: info.h };' + NL +
        '  }' + NL +
        '});' + NL +
        '/* Full Longsong Monastery Complex (all surface sections combined) */' + NL +
        '(function () {' + NL +
        '  var all = new THREE.Group();' + NL +
        '  Object.keys(_LS_SECS).forEach(function (k) { if (k !== "longsong_vault") all.add(_LS_SECS[k].clone(true)); });' + NL +
        '  var info = _lsFinalizeGroup(all, true, true);' + NL +
        '  _LS_BUILT.longsong_monastery = { name: "Longsong Complete History-Monks Monastery Complex", types: ["religious", "civic", "landmark"], family: "complex", wealth: 0.95, group: info.group, w: info.w, d: info.d, h: info.h };' + NL +
        '})();' + NL +
        'if (_LS_SECS.longsong_vault && _LS_SECS.longsong_vault.children.length) {' + NL +
        '  var vInfo = _lsFinalizeGroup(_LS_SECS.longsong_vault, true, true);' + NL +
        '  _LS_BUILT.longsong_vault = { name: "Longsong Forbidden Vault & Procrastinator Chamber", types: ["religious", "landmark"], family: "vault", wealth: 0.95, group: vInfo.group, w: vInfo.w, d: vInfo.d, h: vInfo.h };' + NL +
        '}' + NL +
        'function _lsDims() {' + NL +
        '  var out = {};' + NL +
        '  Object.keys(_LS_BUILT).forEach(function (k) {' + NL +
        '    var b = _LS_BUILT[k];' + NL +
        '    out[k] = { w: b.w, d: b.d, h: b.h, name: b.name, family: b.family, types: b.types.slice(), wealth: b.wealth, variants: 1 };' + NL +
        '  });' + NL +
        '  return out;' + NL +
        '}' + NL +
        'function _lsProto(key, _v) {' + NL +
        '  var b = _LS_BUILT[key]; if (!b) return null;' + NL +
        '  var g = b.group.clone(true);' + NL +
        '  g.userData = { key: key, v: 0, w: b.w, d: b.d, h: b.h, doors: [] };' + NL +
        '  return g;' + NL +
        '}' + NL +
        _register_tail_ex(kit_id, '{ id: %s, name: %s, culture: "historians", lineage: "vernacular", pack: "longsong", dims: _lsDims, proto: _lsProto, bind: function () { return null; }, trades: {}, errors: _KP_ERRS }' % (
            json.dumps(kit_id), json.dumps(spec['name'])))
    )

    body = (
        _concat_ordered(pre_files) +
        'var BRIDGE = (function () { var z = (LS && LS.BRIDGE && LS.BRIDGE.z) || -260, w = 30; var n = terrainH(0, z - w / 2 - 14), s = terrainH(0, z + w / 2 + 14); return { x: 0, z: z, water: -12, width: w, deck: Math.max(n, s, -9) + 0.6, L: w + 30 }; })();\n'
        'var waterH = function () { return -1e9; }, OBSTACLES = [];\n' +
        '/* ---- settlements/longsong/src/64-ls-monastery.js ---- */\n' + ''.join(instrumented_mon) + '\n;\n' +
        '/* ---- settlements/longsong/src/66-ls-vault.js ---- */\n' + vault_txt + '\n;\n'
    )
    js = safe('/* KRATOR_KITS bundle: %s (skipped_kits_sealers.py, read in place) */%s%s%s%s%s%s' % (
        kit_id, NL, IIFE_OPEN, head, body, tail, IIFE_CLOSE))
    return js, sources


# ==============================================================================
# 13. DILIHAN LANDMARKS (settlements/dilihan/src/82-dl-landmarks.js — 13 bespoke dl_* landmarks)
# ==============================================================================
def _seal_dilihan_landmarks(spec):
    kit_id = spec['id']
    dl_file = os.path.join(ROOT, 'settlements', 'dilihan', 'src', '82-dl-landmarks.js')
    jj_src = os.path.join(ROOT, 'settlements', 'jimjam', 'src')
    core_dir = os.path.join(ROOT, 'core')

    fnd = _ancients_foundation_files(include_vern=True, include_hl=False)
    jj_fnd = [
        os.path.join(core_dir, 'sockets', '37-sockets.js'),
        os.path.join(core_dir, 'sockets', '38-symbols.js'),
        os.path.join(jj_src, '60-jj-mat.js'),
        os.path.join(jj_src, '61-jj-helpers.js'),
        os.path.join(core_dir, 'sockets', '80-cultures.js'),
        os.path.join(jj_src, '62-jj-culture.js'),
        os.path.join(jj_src, '63-jj-zfix.js'),
    ]
    sources = [rel(p) for p in fnd + jj_fnd + [dl_file]]

    head = (
        _vernacular_head_js(['iziz']) +
        'var DL_GROUND = { h: function () { return 0; } };' + NL
    )
    save_sock_js = (
        'var DL_ANC_SOCK = {'
        ' beam: typeof beam === "function" ? beam : null,'
        ' box: typeof box === "function" ? box : null,'
        ' quad: typeof quad === "function" ? quad : null,'
        ' plane4: typeof plane4 === "function" ? plane4 : null,'
        ' decal: typeof decal === "function" ? decal : null,'
        ' poly: typeof poly === "function" ? poly : null };' + NL
    )
    body = _concat_ordered(fnd) + save_sock_js + _concat_ordered(jj_fnd + [dl_file])

    tail = (
        'reportErr = function (m) { _KP_ERRS.push(String(m).slice(0, 500)); };' + NL +
        'var _DLL_SHARED = {};' + NL +
        'function _dllClear() {' + NL +
        '  if (typeof KIT !== "undefined" && KIT.order) KIT.order.forEach(function (n) { KIT.items[n].length = 0; KIT.meshes[n] = null; });' + NL +
        '  if (typeof SOCKETS !== "undefined" && Array.isArray(SOCKETS)) SOCKETS.length = 0;' + NL +
        '}' + NL +
        'function _dllDims() {' + NL +
        '  var out = {};' + NL +
        '  (JJ.order || []).forEach(function (k) {' + NL +
        '    if (!/^dl_/.test(k)) return;' + NL +
        '    var D = JJ.defs[k]; if (!D) return;' + NL +
        '    var t = D.tags || {};' + NL +
        '    out[k] = { w: +(D.w || 16), d: +(D.d || 16), h: +(D.h || 10), name: D.name || k,' + NL +
        '      family: D.cls || "landmark", types: [].concat(t.type || t.types || []), wealth: t.wealth || 0.7, variants: 2 };' + NL +
        '  });' + NL +
        '  (VERN.order || []).forEach(function (k) {' + NL +
        '    if (!/^dl_/.test(k)) return;' + NL +
        '    var D = VERN.defs[k]; if (!D) return;' + NL +
        '    var t = D.tags || {};' + NL +
        '    out[k] = { w: +(D.w || 16), d: +(D.d || 16), h: +(D.h || 10), name: D.name || k,' + NL +
        '      family: D.cls || "landmark", types: [].concat(t.type || t.types || []), wealth: t.wealth || 0.7, variants: 2 };' + NL +
        '  });' + NL +
        '  return out;' + NL +
        '}' + NL +
        'function _dllProto(key, v, o) {' + NL +
        '  if (!/^dl_/.test(key)) return null;' + NL +
        '  var isJJ = !!(JJ.defs && JJ.defs[key]);' + NL +
        '  var D = isJJ ? JJ.defs[key] : VERN.defs[key]; if (!D) return null;' + NL +
        '  var G = new THREE.Group(); G.name = key + "#" + (v | 0); var r0 = REG.length;' + NL +
        '  _dllClear(); if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '  try {' + NL +
        '    withFlatGround(function () {' + NL +
        '      if (isJJ) JJ.place(G, key, 0, 0, 0, { y: 0, v: v | 0 });' + NL +
        '      else VERN.place(G, key, 0, 0, 0, { y: 0, v: v | 0, w: (o && o.w != null) ? o.w : 1 });' + NL +
        '    });' + NL +
        '    if (isJJ && typeof jjZFix === "function") jjZFix();' + NL +
        '    kbake(G);' + NL +
        '    KIT.order.forEach(function (n) { var im = KIT.meshes[n]; if (!im) return; im.name = n; im.userData.kdef = n; im.material = _DLL_SHARED[n] || (_DLL_SHARED[n] = im.material); });' + NL +
        '  } catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); return null; }' + NL +
        '  finally { REG.length = r0; _dllClear(); }' + NL +
        '  G.userData = { key: key, v: v | 0, w: +(D.w || 16), d: +(D.d || 16), h: +(D.h || 10), doors: [] };' + NL +
        '  return G;' + NL +
        '}' + NL +
        'function _dllBind(K) { return (typeof jjBindLibrary === "function") ? jjBindLibrary() : null; }' + NL +
        _register_tail_ex(kit_id, '{ id: %s, name: %s, culture: "dilihan", lineage: "vernacular", pack: "jimjam", dims: _dllDims, proto: _dllProto, bind: _dllBind, trades: {}, errors: _KP_ERRS }' % (
            json.dumps(kit_id), json.dumps(spec['name'])))
    )
    js = safe('/* KRATOR_KITS bundle: %s (skipped_kits_sealers.py, read in place) */%s%s%s%s%s%s' % (
        kit_id, NL, IIFE_OPEN, head, body, tail, IIFE_CLOSE))
    return js, sources


# ==============================================================================
# 14. YS LANDMARKS (settlements/ys/src/74a..74d — 5 monumental Hykkousoi landmarks skipped by hyk_bundle)
# ==============================================================================
def _seal_ys_landmarks(spec):
    kit_id = spec['id']
    idir = os.path.join(ROOT, 'settlements', 'isle-demo')
    if idir not in sys.path:
        sys.path.insert(0, idir)
    import bundles as ibundles

    ys_src = os.path.join(ROOT, 'settlements', 'ys', 'src')
    base_fs = ibundles.hyk_files()
    lm_files = [
        os.path.join(ys_src, fn) for fn in (
            '74a-hyk-amphitriton.js', '74b-hyk-citadel.js', '74b2-hyk-arena.js',
            '74c-hyk-tides.js', '74d-hyk-winds.js'
        )
    ]
    all_fs = base_fs[:-1] + lm_files + base_fs[-1:]
    kmat_files = [
        os.path.join(ROOT, 'core', 'rand', '08-core-rand.js'),
    ] + [os.path.join(ROOT, 'core', 'materials', 'record', f) for f in ('23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js')]
    sources = [rel(p) for p in kmat_files + all_fs]

    hyk_closure = (
        'var HYKB = (function(){' + NL +
        ibundles.HYK_HEAD +
        'var KRAND = _KP_WIN.KRAND || window.KRAND;' + NL +
        ibundles.body(base_fs[:-1] + lm_files) +
        ibundles.HYK_SHIM +
        ibundles.body(base_fs[-1:]) +
        ibundles.HYK_TAIL +
        '})();' + NL
    )
    lm_keys = ['hyk_amphitriton', 'hyk_citadel', 'hyk_arena', 'hyk_temple_tides', 'hyk_temple_winds']
    wrap = (
        '/* KRATOR_KITS bundle: %s (skipped_kits_sealers.py) */%s' % (kit_id, NL) +
        IIFE_OPEN + WINDOW_PROXY_HEAD + _concat_ordered(kmat_files) + hyk_closure +
        'var _YSL_KEYS = ' + json.dumps(lm_keys) + ';' + NL +
        'function _yslDims() { var raw = HYKB.dims(), out = {}; _YSL_KEYS.forEach(function (k) { if (raw[k]) out[k] = raw[k]; }); return out; }' + NL +
        'function _yslProto(k, v) { if (_YSL_KEYS.indexOf(k) < 0) return null; var g = HYKB.proto(k, v | 0); if (g && g.userData && !Array.isArray(g.userData.doors)) g.userData.doors = []; return g; }' + NL +
        _register_tail_ex(kit_id, '{ id: %s, name: %s, culture: "hykkousoi", lineage: "vernacular", pack: "ys", dims: _yslDims, proto: _yslProto, bind: HYKB.bind || function () { return null; }, trades: {}, errors: HYKB.errors || [] }' % (
            json.dumps(kit_id), json.dumps(spec['name']))) +
        IIFE_CLOSE
    )
    return safe(wrap), sources


# ==============================================================================
# 15. TABISTI DESERT (kits/tabisti/src/43-tb-round.js, 66d-tb-desert-khans.js, 67d-tb-desert-forts.js — 12 pieces)
# ==============================================================================
def _seal_tabisti_desert(spec):
    kit_id = spec['id']
    tdir = os.path.join(ROOT, 'kits', 'tabisti')
    tb_mod = _load_mod('_sk_tb_kb', os.path.join(tdir, 'kit_bundle.py'))

    pre_files = [
        os.path.join(ROOT, 'core', 'shader', '06-core-khook.js'),
        os.path.join(ROOT, 'core', 'shader', '06b-core-kcolor.js'),
        os.path.join(ROOT, 'core', 'rand', '08-core-rand.js'),
        os.path.join(ROOT, 'core', 'space', '20-core-space.js'),
        os.path.join(ROOT, 'core', 'door', '10-core-door.js'),
        os.path.join(ROOT, 'core', 'door', '20-core-glass.js'),
        os.path.join(ROOT, 'core', 'door', '30-core-door-leaf.js'),
        os.path.join(ROOT, 'core', 'materials', 'record', '23-mat-record.js'),
        os.path.join(ROOT, 'core', 'materials', 'record', '24-tex-def.js'),
        os.path.join(ROOT, 'core', 'materials', 'record', '25-matlib-host.js'),
        os.path.join(ROOT, 'core', 'tags', '50-core-tags.js'),
        os.path.join(ROOT, 'core', 'tags', '52-core-tags-vocab.js'),
    ]
    fs_map = {os.path.basename(p): p for p in tb_mod.files()}
    for fn in ('43-tb-round.js', '66d-tb-desert-khans.js', '67d-tb-desert-forts.js'):
        fs_map[fn] = os.path.join(tdir, 'src', fn)
    ordered_tb = [fs_map[k] for k in sorted(fs_map)]
    sources = [rel(p) for p in pre_files + ordered_tb]

    tb_body = ''.join('/* ---- %s ---- */%s%s%s;%s' % (rel(f), NL, rd(f), NL, NL) for f in ordered_tb)
    tb_closure = 'var _TBK = (function(){' + NL + tb_mod.HEAD + tb_body + tb_mod.TAIL + '})();' + NL

    wrap = (
        '/* KRATOR_KITS bundle: %s (skipped_kits_sealers.py) */%s' % (kit_id, NL) +
        IIFE_OPEN + WINDOW_PROXY_HEAD + _concat_ordered(pre_files) + tb_closure +
        # the kit's MAT lives in the closure, out of STAMP_MATS_JS's reach: stamp each material's family here, so the pack's
        # surfaces carry it (Godot hydrates them from the tabisti texture pack by family)
        '(function () { var M = (_TBK && _TBK.MAT) || {}; Object.keys(M).forEach(function (fk) { var m = M[fk];' +
        ' if (m && m.isMaterial && m.userData && !m.userData.fam) m.userData.fam = fk; }); })();' + NL +
        'function _tbdDims() {' + NL +
        '  var raw = _TBK.dims() || {}, out = {};' + NL +
        '  Object.keys(raw).forEach(function (k) {' + NL +
        '    if (!/^tb_dz_/.test(k)) return;' + NL +
        '    var d = raw[k];' + NL +
        '    out[k] = { w: +(d.w || 10), d: +(d.d || 10), h: +(d.h || 8), name: d.name || k,' + NL +
        '      family: d.style || d.role || "desert-tabisti", types: [].concat(d.types || []), wealth: d.wealth == null ? 0.5 : d.wealth, variants: d.variants || 2 };' + NL +
        '  });' + NL +
        '  return out;' + NL +
        '}' + NL +
        'function _tbdProto(k, v, o) {' + NL +
        '  if (!/^tb_dz_/.test(k)) return null;' + NL +
        '  var g = _TBK.proto(k, v | 0, o);' + NL +
        '  if (g && g.userData && !Array.isArray(g.userData.doors)) {' + NL +
        '    g.userData.doors = (g.userData.fixtures && Array.isArray(g.userData.fixtures.doors)) ? g.userData.fixtures.doors : [];' + NL +
        '  }' + NL +
        '  return g;' + NL +
        '}' + NL +
        _register_tail_ex(kit_id, '{ id: %s, name: %s, culture: "eastabyss", lineage: "core_engine", pack: "tabisti", dims: _tbdDims, proto: _tbdProto, bind: function () { return null; }, trades: {}, errors: _TBK.errors || [] }' % (
            json.dumps(kit_id), json.dumps(spec['name']))) +
        IIFE_CLOSE
    )
    return safe(wrap), sources


# ==============================================================================
# 16. PYLON ANCIENTS (kits/pylon/src/77zp-pyl-ancients.js — 8 Pylon Ancient ruins, temple & Monolith)
# ==============================================================================
def _seal_pylon_ancients(spec):
    kit_id = spec['id']
    pyl_src = os.path.join(ROOT, 'kits', 'pylon', 'src')
    anc_src = os.path.join(ROOT, 'kits', 'ancients', 'src')

    arcube_parts = [os.path.join(anc_src, fn) for fn in ('89d-arcube.js', '89d1-arcube-faces.js', '89d2-arcube-elevation.js', '89d3-arcube-ruin.js')]
    pre_ordered = _ancients_foundation_files(include_vern=True, include_hl=False) + [
        os.path.join(ROOT, 'kits', 'iziz-vernacular', 'src', '71-vern-trade.js'),
        os.path.join(anc_src, '77z-iziz-style.js'),
        os.path.join(anc_src, '88-plymouth.js'),
    ]
    post_ordered = [
        os.path.join(anc_src, '89g-monolith.js'),
    ] + [
        os.path.join(pyl_src, fn) for fn in sorted(os.listdir(pyl_src))
        if fn[0].isdigit() and fn.endswith('.js') and not fn.startswith('88y')
    ]
    sources = [rel(p) for p in pre_ordered + arcube_parts + post_ordered]
    head = _vernacular_head_js(['pylon', 'iziz-ancient'])
    keep_keys = ['anc_pyl_fort', 'anc_pyl_slab', 'anc_pyl_pods', 'anc_pyl_vaults', 'anc_pyl_gems', 'anc_pyl_hoop', 'pyl_temple', 'anc_monolith']

    arcube_js = '/* ---- kits/ancients/src/89d..89d3-arcube*.js ---- */' + NL + NL.join(rd(p) for p in arcube_parts) + NL + ';' + NL
    body_pya = _concat_ordered(pre_ordered) + arcube_js + _concat_ordered(post_ordered)

    tail = (
        'reportErr = function (m) { _KP_ERRS.push(String(m).slice(0, 500)); };' + NL +
        'var _PA_KEYS = ' + json.dumps(keep_keys) + ', _PA_SHARED = {};' + NL +
        'function _pyaClear() { if (typeof KIT !== "undefined" && KIT.order) KIT.order.forEach(function (n) { KIT.items[n].length = 0; KIT.meshes[n] = null; }); }' + NL +
        'function _pyaDims() {' + NL +
        '  var out = {};' + NL +
        '  _PA_KEYS.forEach(function (k) {' + NL +
        '    var D = VERN.defs[k]; if (!D) return;' + NL +
        '    out[k] = { w: +(D.w || 20), d: +(D.d || 20), h: +(D.h || 20), name: D.name || k, family: D.family || "pylon-ancient",' + NL +
        '      types: [].concat((D.tags && D.tags.type) || []), wealth: (D.tags && D.tags.wealth) || 0.85, variants: D.variants || 3 };' + NL +
        '  });' + NL +
        '  return out;' + NL +
        '}' + NL +
        'function _pyaProto(key, v, o) {' + NL +
        '  if (_PA_KEYS.indexOf(key) < 0 || !VERN.defs[key]) return null;' + NL +
        '  var D = VERN.defs[key], G = new THREE.Group(); G.name = key + "#" + (v | 0); var r0 = REG.length;' + NL +
        '  _pyaClear(); if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '  try {' + NL +
        '    withFlatGround(function () { VERN.place(G, key, 0, 0, 0, { y: 0, v: v | 0, w: (o && o.w != null) ? o.w : 1 }); });' + NL +
        '    kbake(G);' + NL +
        '    KIT.order.forEach(function (n) { var im = KIT.meshes[n]; if (!im) return; im.name = n; im.userData.kdef = n; im.material = _PA_SHARED[n] || (_PA_SHARED[n] = im.material); });' + NL +
        '  } catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); return null; }' + NL +
        '  finally { REG.length = r0; _pyaClear(); }' + NL +
        '  G.userData = { key: key, v: v | 0, w: +(D.w || 20), d: +(D.d || 20), h: +(D.h || 20), doors: [] };' + NL +
        '  return G;' + NL +
        '}' + NL +
        'function _pyaBind(K) { return (K && K.bindMat) ? K.bindMat("iziz", MAT, { tile: K.ANCIENT_TILES }) : null; }' + NL +
        _register_tail_ex(kit_id, '{ id: %s, name: %s, culture: "pylon", lineage: "vernacular", pack: "iziz", dims: _pyaDims, proto: _pyaProto, bind: _pyaBind, trades: {}, errors: _KP_ERRS }' % (
            json.dumps(kit_id), json.dumps(spec['name'])))
    )
    js = safe('/* KRATOR_KITS bundle: %s (skipped_kits_sealers.py, read in place) */%s%s%s%s%s%s' % (
        kit_id, NL, IIFE_OPEN, head, body_pya, tail, IIFE_CLOSE))
    return js, sources


# ==============================================================================
# ENGINE BAND KITS (kits/salt-thirsters, tin-skulls, dust-devils, archmen, hullfall: core/engine + core/modhouse records)
# ==============================================================================
def _seal_engine_band(spec):
    """A standalone kit on core/engine whose houses are core/modhouse records (88p/88q) drawn by its own 88r/88s, with the
    band's camp rows from core/camp (its build.py CORE_DIRS and CAMP_OPTIN). kit_pack's core-engine sealer reads its src/ in
    place; this adds what that sealer does not load by default: core/modhouse and its helpers, core/space, core/tags, core/ruins,
    core/camp and the band's opt-in camp file (spec['camp_optin'])."""
    mh = ['core/modhouse/10-core-modhouse.js', 'core/modhouse/20-modhouse-donors.js'] + \
        ['core/modhouse/' + m for m in _kp.MODHOUSE_HELPERS]
    extra = mh + ['core/space/20-core-space.js'] + list(spec.get('camp_optin', ())) + list(spec.get('extra_src', ()))
    s = dict(spec, extra_src=extra, needs_door_tags=True, needs_ruins=True, needs_camp=spec.get('camp', True))
    return _kp._seal_core_engine(s)


def _seal_vern_extra(spec):
    """A vernacular kit's own seal (spec['base_mode']: kit_pack's _seal_vernacular branch) with the extra files a band's page
    adds (spec['extra_files']: {page fragment name: repo path}), concatenated in the page's filename order. For the highland
    bands drawn on the highlands sheet (kits/highlands/build.py --reivers, --lake-pirates): their records, planners, drawers and
    the shared outlaw HQ and pirate cove rows from core/camp; spec['key_filter'] keeps the band's own defs."""
    extra = {k: os.path.join(ROOT, *v.split('/')) for k, v in spec['extra_files'].items()}
    orig = _kp._concat_bound

    def _with_extra(files):
        m = {os.path.basename(p): p for p in files}
        m.update(extra)
        # core/camp and core/ruins write their namespace through globalThis (the window proxy): declare them in the closure first,
        # as kit_pack's core-engine head does, so the files' bare KCAMP / KRUINS reads find them
        shim = 'var KCAMP = _KP_WIN.KCAMP || {}; _KP_WIN.KCAMP = KCAMP; var KRUINS = _KP_WIN.KRUINS || {}; _KP_WIN.KRUINS = KRUINS;' + NL
        return shim + orig([m[k] for k in sorted(m)])

    _kp._concat_bound = _with_extra
    try:
        js, sources = _kp._seal_vernacular(dict(spec, vern_mode=spec['base_mode']))
    finally:
        _kp._concat_bound = orig
    return js, list(sources) + [rel(p) for p in extra.values()]


def _seal_yuni_frontier(spec):
    """The Yuni SE-basin frontier sheet (kits/yuni build.py --frontier: the engine plus yunikit.FRONTIER, never FILES):
    the 'yuni' lineage reads the four house files 56-59 for its pieces, so this reads the frontier files in their
    place (the frontier material families basalt/rammed/turf/felt live in 05-palette.js); FRONTIER rides as 56-mid.js,
    57-59 read empty."""
    kdir = os.path.join(ROOT, 'kits', 'yuni')
    if kdir not in sys.path:
        sys.path.insert(0, kdir)
    import yunikit
    # the frontier record (59f) builds on KMODHOUSE: core/modhouse goes first, as on the sheet (CORE_MODULES)
    mh = [os.path.join(ROOT, 'core', 'rand', '08-core-rand.js')] + [os.path.join(ROOT, 'core', 'modhouse', f) for f in ('10-core-modhouse.js', '20-modhouse-donors.js') + tuple(_kp.MODHOUSE_HELPERS)]
    body = mh + [yunikit.path(f) for f in yunikit.FRONTIER if f not in spec.get('skip_files', ())]
    swap = {os.path.normcase(yunikit.path('56-mid.js')): body,
            os.path.normcase(yunikit.path('57-poor.js')): [], os.path.normcase(yunikit.path('58-rich.js')): [],
            os.path.normcase(yunikit.path('59-civic.js')): []}
    for part in _kp.LOCUS_PARTS.get('59-civic.js', []):   # the civic file's split parts, appended after it
        swap[os.path.normcase(yunikit.path(part))] = []
    orig = _kp.rd

    def _rd(p, *a, **k):
        n = os.path.normcase(os.path.abspath(p))
        if n in swap:
            out = []
            for f in swap[n]:
                out.append('/* ---- %s ---- */%s%s%s;' % (rel(f), NL, orig(f), NL))
                if f.endswith('08-core-rand.js'):   # it writes window.KRAND; KMODHOUSE reads the name
                    out.append('var KRAND = (typeof window !== "undefined" ? window : globalThis).KRAND;')
                if f.endswith('59h-yu-frontier-houses.js'):   # it exports through globalThis (the bundle's proxy); 59k reads the name
                    out.append('var yfmodDraw = (typeof yfmodDraw === "function") ? yfmodDraw : globalThis.yfmodDraw;')
            return NL.join(out)
        return orig(p, *a, **k)
    _kp.rd = _rd
    try:
        js, sources = _kp._seal_yuni_family(dict(spec, yuni_mode='yuni'))
    finally:
        _kp.rd = orig
    if spec.get('key_filter'):   # the yuni lineage keeps every ASSET with no `kit`; narrow it to the spec's keys
        m0 = 'function _ykMatch(A) { return !A.kit; }'
        if js.count(m0) != 1:
            raise RuntimeError('yuni_frontier: the yuni match function moved; update the key filter')
        js = js.replace(m0, 'function _ykMatch(A) { return !A.kit && %s.test(A.key); }' % json.dumps(spec['key_filter']).join(['new RegExp(', ')']))
    keep = [s for s in sources if not re.search(r'kits/yuni/src/5[6-9]-', s)]
    return js, keep + [rel(f) for f in body]


def _seal_xanadu_bandits(spec):
    """The Black Ninth's camp kit (kits/xanadu build.py --bandits, PLAN-BANDITS.md): the xanadu bundle with the temples' files
    (temples=True: the tower stands on the temple plan) plus the bandits' own (XB), core/camp's outlaw HQ contract, the
    Vernacular's hollow bodies and the sheet's tags, as the bandits page lists them; its fixed pieces (xb_*) pass the dims filter."""
    xdir = os.path.join(ROOT, 'kits', 'xanadu')
    add = {f: os.path.join(xdir, 'extra', f) for f in spec['xb_files']}
    add.update({k: os.path.join(ROOT, *v.split('/')) for k, v in spec['extra_files'].items()})
    orig = _kp._load_mod

    def _load(name, path):
        m = orig(name, path)
        if name == '_xa_kit_bundle':
            f0 = m.files

            def _files(*a, **k):
                fs = f0(*a, **k)
                have = {os.path.basename(p): p for p in fs}
                have.update(add)
                return [have[f] for f in sorted(have)]
            m.files = _files
            d0 = "if (!/^xa_/.test(k)) return;"
            if m.TAIL.count(d0) != 1:
                raise RuntimeError('xanadu_bandits: xakDims moved; update the dims filter')
            m.TAIL = m.TAIL.replace(d0, "if (!/^(xa|xb)_/.test(k)) return;")
            # core/camp writes KCAMP as a bare name: give the closure one, shared with the kit's shadow window
            m.HEAD = m.HEAD + NL + ('var KCAMP = (typeof XAK_WIN !== "undefined" && XAK_WIN.KCAMP) || {}; '
                                    'if (typeof XAK_WIN !== "undefined") XAK_WIN.KCAMP = KCAMP;') + NL
        return m
    _kp._load_mod = _load
    try:
        js, sources = _kp._seal_xanadu(dict(spec, temples=True, hollow=True))
    finally:
        _kp._load_mod = orig
    return js, list(sources) + [rel(p) for p in add.values()]


def _seal_fellbands(spec):
    """The Fellgang raider bands' fell-fire pieces (kits/tungang PLAN-FELLBANDS.md FB2: opt/51r, fg-ff-*), on the tungang bundle
    (tungang_bundle.files leaves opt/ out but the modular houses): the pieces' file rides in, the dims keep only the spec's keys."""
    tdir = os.path.join(ROOT, 'kits', 'tungang')
    if tdir not in sys.path:
        sys.path.insert(0, tdir)
    import tungang_bundle
    add = {os.path.basename(p): os.path.join(ROOT, *p.split('/')) for p in spec['extra_src']}
    f0 = tungang_bundle.files

    def _files(*a, **k):
        fs = f0(*a, **k)
        fs.update(add)
        return fs
    tungang_bundle.files = _files
    try:
        js, sources = _kp._seal_tungang(spec)
    finally:
        tungang_bundle.files = f0
    d0 = 'var d = D[k]; if (!d) return;'
    if js.count(d0) != 1:
        raise RuntimeError('fellbands: _tgDims moved; update the key filter')
    js = js.replace(d0, 'var d = D[k]; if (!d || !new RegExp(%s).test(k)) return;' % json.dumps(spec['key_filter']))
    # _seal_tungang registers as 'tungang': this pack registers under its own id
    for r0, r1 in (('{ id: "tungang", name:', '{ id: %s, name:' % json.dumps(spec['id'])),
                   ('KRATOR_KITS.register("tungang", _API)', 'KRATOR_KITS.register(%s, _API)' % json.dumps(spec['id']))):
        if js.count(r0) != 1:
            raise RuntimeError('fellbands: the tungang registration moved; update the rename')
        js = js.replace(r0, r1)
    f1 = 'var fd = TG.fg.dims() || {}; Object.keys(fd).forEach(function (k) { if (!out[k]) out[k] = fd[k]; });'
    if js.count(f1) == 1:
        js = js.replace(f1, 'var fd = TG.fg.dims() || {}; Object.keys(fd).forEach(function (k) { if (!out[k] && new RegExp(%s).test(k)) out[k] = fd[k]; });' % json.dumps(spec['key_filter']))
    return js, list(sources) + [rel(p) for p in add.values()]


def _seal_ifrilen(spec):
    """The Ifrilen's camp (BF-14, kits/eastern-abyssal PLAN-IFRILEN.md IF3): extra/65t's ASSETs (kit 'abyss', keys ifr_*) on the
    Eastern Abyssal bundle (yuni lineage, abyss mode); 65t sits outside abysskit.FILES, so it is added for this seal only."""
    adir = os.path.join(ROOT, 'kits', 'eastern-abyssal')
    if adir not in sys.path:
        sys.path.insert(0, adir)
    import abysskit
    extra = {os.path.basename(p): os.path.join(ROOT, *p.split('/')) for p in spec['extra_src']}
    f0, p0 = abysskit.FILES, abysskit.path
    abysskit.FILES = sorted(list(f0) + list(extra))
    abysskit.path = lambda f: extra[f] if f in extra else p0(f)
    try:
        js, sources = _kp._seal_yuni_family(dict(spec, yuni_mode='abyss'))
    finally:
        abysskit.FILES, abysskit.path = f0, p0
    m0 = 'function _ykMatch(A) { return Array.isArray(A.kit) ? A.kit.indexOf("abyss") >= 0 : A.kit === "abyss"; }'
    if js.count(m0) != 1:
        raise RuntimeError('ifrilen: the abyss match function moved; update the key filter')
    js = js.replace(m0, 'function _ykMatch(A) { return (Array.isArray(A.kit) ? A.kit.indexOf("abyss") >= 0 : A.kit === "abyss") && new RegExp(%s).test(A.key); }'
                    % json.dumps(spec['key_filter']))
    return js, list(sources) + [rel(p) for p in extra.values() if rel(p) not in sources]


_HL_BAND_BASE = {
    '10-core-modhouse.js': 'core/modhouse/10-core-modhouse.js',
    '88o9-nb-hulk-record.js': 'kits/north-basin/src/40-nb-hulk-record.js',
    '88o7-core-ruins.js': 'core/ruins/20-core-ruins.js',
    '88o8-core-ruins-host.js': 'core/ruins/21-core-ruins-host.js',
}


# ==============================================================================
# MASTER REGISTRY OF NEW KITS (MATCHING tools/kit_pack.py KITS SCHEMA)
# ==============================================================================
NEW_KITS = [
    # 1. Jimjam
    {
        'id': 'jimjam',
        'name': 'Jimjam Monsoon Sun-Wheels & Banded Brick',
        'culture': 'jimjam',
        'lineage': 'vernacular',
        'sealer': 'jimjam',
        'pack': 'jimjam',
        'trades_file': 'settlements/jimjam/src/78-jj-trades.js',
        'defaultDoorH': 2.5,
        'access': 'ground',
    },
    # 2. Dalab
    {
        'id': 'dalab',
        'name': 'Dalab Rammed-Earth Mounds & Painted Reliefs',
        'culture': 'dalab',
        'lineage': 'vernacular',
        'sealer': 'dalab',
        'pack': 'dalab',
        'trades_file': 'kits/dalab/src/77-dalab-trades.js',
        # the modular houses' seed menu (core/modhouse/PROPOSALS.md P3; kits/dalab/mod-record.json, kits/dalab/mod-p.js)
        'mod_record': 'kits/dalab/mod-record.json',
        'mod_variants': 24,
        'defaultDoorH': 2.4,
        'access': 'ground',
    },
    # 3. Reedlake
    {
        'id': 'reedlake',
        'name': 'Reedlake Pile-Dwellings & Floating Reed Islands',
        'culture': 'reedlake',
        'lineage': 'vernacular',
        'sealer': 'reedlake',
        'pack': 'reedlake',
        'trades_file': 'settlements/reedlake/src/82-rl-trades.js',
        'defaultDoorH': 2.2,
        'access': 'pile',
    },
    # 4. Screamers
    {
        'id': 'screamers',
        'name': 'Screamers Tribal Hyperjungle & Hexahedron Megastructures',
        'culture': 'screamers',
        'lineage': 'vernacular',
        'sealer': 'screamers',
        'pack': 'screamers',
        'trades_file': 'settlements/screamers/src/96s-screamers-trades.js',
        'trades_key_map': {
            'warehouse': 'scream_warehouse',
            'Screamer village — a smithy': 'scream_smithy',
            "Screamer village — the chief's palace (the flatiron)": 'scream_chiefs_palace',
            "Screamer village — the orchard workers' residence": 'scream_orchard_hall',
            'Screamer village — the millipede ranch': 'scream_millipede_ranch',
            'Screamer village — the upper city gate': 'scream_upper_gate',
            'Screamer village — the wall': 'scream_wall_gate',
            'Screamer village — the fields': 'scream_field_plot',
            'Screamer village — the orchard': 'scream_orchard_hall',
        },
        'defaultDoorH': 2.6,
        'access': 'ground',
    },
    # 5. Noah's Regret
    {
        'id': 'noahs-regret',
        'name': "Noah's Regret Grounded Arcology & Pirate Haven",
        'culture': 'post-apoc',
        'lineage': 'core_engine',
        'sealer': 'noahs_regret',
        'pack': 'noahs-regret',
        'trades_file': 'settlements/noahs-regret/src/63-nr-trades.js',
        'trades_key_map': {
            'pier-mole': 'nr-pirate-float',
        },
        'defaultDoorH': 2.4,
        'access': 'ground',
    },
    # 6. Shade
    {
        'id': 'shade',
        'name': 'Shade Rock-Cut Gorge, Cliff-Pueblo & Nomad Khan',
        'culture': 'desert-nomad',
        'lineage': 'vernacular',
        'sealer': 'shade',
        'pack': 'shade',
        'trades_file': 'settlements/shade/src/89s-shade-trades.js',
        'defaultDoorH': 2.3,
        'access': 'ground',
    },
    # 7. Skywatch
    {
        'id': 'skywatch',
        'name': 'Skywatch Solstice Sanctuary, Skarn Works & Silent Moot',
        'culture': 'jimjam',
        'lineage': 'vernacular',
        'sealer': 'skywatch',
        'pack': 'jimjam',
        'defaultDoorH': 2.5,
        'access': 'ground',
    },
    # 8. Iziz Capital
    {
        'id': 'iziz-capital',
        'name': 'Iziz Capital Landmarks, Transplant & Alt-Ancients',
        'culture': 'iziz',
        'lineage': 'vernacular',
        'sealer': 'iziz_capital',
        'pack': 'iziz',
        'defaultDoorH': 2.6,
        'access': 'ground',
    },
    # 9a. Qiblai Sub-Kit: Flashing Eye
    {
        'id': 'flashing-eye',
        'name': 'Order of the Flashing Eye Volcano Monastery',
        'culture': 'qiblai',
        'lineage': 'xanadu',
        'sealer': 'xanadu_settlement',
        'pack': 'flashing-eye',
        'needs_qiblai': True,
        'needs_hollow_xak': True,
        'interior_sets': ['qiblai', 'xanadu-orders'],
        'extra_files': (
            'settlements/flashing-eye/src/89q0w-fe-mats.js',
            'settlements/flashing-eye/src/89qe-fe-roofs.js',
            'settlements/flashing-eye/src/89qf-fe-buildings.js',
        ),
        'key_filter': r'^qb_fe_',
        'defaultDoorH': 2.5,
        'access': 'ground',
    },
    # 9b. Qiblai Sub-Kit: Azure Dream
    {
        'id': 'azure-dream',
        'name': 'Order of the Azure Dream Cove Monastery & Wharf',
        'culture': 'qiblai',
        'lineage': 'xanadu',
        'sealer': 'xanadu_settlement',
        'pack': 'qiblai',
        'needs_qiblai': True,
        'needs_hollow_xak': True,
        'interior_sets': ['qiblai', 'xanadu-orders'],
        'extra_files': (
            'settlements/azure-dream/src/89qa-ad-hall.js',
            'settlements/azure-dream/src/89qb-ad-wharf.js',
            'settlements/azure-dream/src/89qc-ad-summit.js',
        ),
        'key_filter': r'^qb_ad_',
        'defaultDoorH': 2.5,
        'access': 'ground',
    },
    # 9c. Qiblai Sub-Kit: Viridian Thought
    {
        'id': 'viridian',
        'name': 'Order of Viridian Thought Tea & Herb Estate',
        'culture': 'qiblai',
        'lineage': 'xanadu',
        'sealer': 'xanadu_settlement',
        'pack': 'qiblai',
        'needs_qiblai': True,
        'needs_hollow_xak': True,
        'interior_sets': ['qiblai', 'viridian'],
        'extra_files': (
            'settlements/viridian/src/89qv-vt-works.js',
            'settlements/viridian/src/89qw-vt-estate.js',
        ),
        'key_filter': r'^qb_vt_',
        'defaultDoorH': 2.5,
        'access': 'ground',
    },
    # 9d. Qiblai Sub-Kit: Opal Ford (Iridescent Order)
    {
        'id': 'opal-ford',
        'name': 'Iridescent Order Cell & College Ranges (Opal Ford)',
        'culture': 'qiblai',
        'lineage': 'xanadu',
        'sealer': 'xanadu_settlement',
        'pack': 'qiblai',
        'needs_qiblai': True,
        'extra_files': (
            'settlements/opal-ford/src/89q8-of-order-pieces.js',
        ),
        'key_filter': r'^of_',
        'defaultDoorH': 2.5,
        'access': 'ground',
    },
    # 9e. Xanadu Sub-Kit: Thalaba
    {
        'id': 'thalaba',
        'name': 'Thalaba Rare Devisers, Sulfur Calcarone & Watchhouse',
        'culture': 'xanadu',
        'lineage': 'xanadu',
        'sealer': 'xanadu_settlement',
        'pack': 'xanadu',
        'needs_hollow_xak': True,
        'interior_sets': ['xanadu'],
        'extra_files': (
            'settlements/thalaba/src/89t0-tb-matlib.js',
            'settlements/thalaba/src/89t1-tb-pieces.js',
            'settlements/thalaba/src/89t2-tb-interiors.js',
        ),
        'key_filter': r'^tb_',
        'defaultDoorH': 2.5,
        'access': 'ground',
    },
    # 9f. Xanadu Sub-Kit: Marches
    {
        'id': 'marches',
        'name': 'The Marches Watch-Fort Wayside Shrine & Cistern Works',
        'culture': 'xanadu',
        'lineage': 'xanadu',
        'sealer': 'xanadu_settlement',
        'pack': 'xanadu',
        'extra_files': (
            'settlements/marches/src/80m-mr-works.js',
        ),
        'key_filter': r'^mr_',
        'defaultDoorH': 2.4,
        'access': 'ground',
    },
    # 9g. Xanadu Sub-Kit: House of the Tempest
    {
        'id': 'tempest',
        'name': 'House of the Tempest Fortified Monastery Wards',
        'culture': 'qiblai',
        'lineage': 'xanadu',
        'sealer': 'xanadu_settlement',
        'pack': 'qiblai',
        'needs_qiblai': True,
        'needs_forts': True,
        'extra_files': (
            'settlements/tempest/src/80t-tp-plan-data.js',
            'settlements/tempest/src/80u-tp-house.js',
        ),
        'sort_overrides': {
            'settlements/tempest/src/80t-tp-plan-data.js': '89zt0-tp-plan-data.js',
            'settlements/tempest/src/80u-tp-house.js': '89zt1-tp-house.js',
        },
        'key_filter': r'^xa_tempest_',
        'defaultDoorH': 2.8,
        'access': 'ground',
    },
    # 9h. Gila
    {
        'id': 'gila',
        'name': 'Gila Lizardmen Mohenjo-Daro Well, Great Tank & Salt Pans',
        'culture': 'lizardmen',
        'lineage': 'core_engine',
        'sealer': 'gila',
        'pack': 'lizardmen',
        'defaultDoorH': 2.4,
        'access': 'ground',
    },
    # 9i. Girder
    {
        'id': 'girder',
        'name': 'Girder Crater-Tower Beast-Rider Village',
        'culture': 'beast-rider',
        'lineage': 'catalog',
        'sealer': 'beast_town',
        'pack': 'girder',
        'trades_file': 'settlements/girder/src/65-gi-trades.js',
        'trades_key_map': {
            'br_bldg_girder_assembly_hall': 'br_port_girder_hall',
            'br_bldg_girder_dwelling': 'br_port_girder_dwelling',
            'br_bldg_girder_house': 'br_port_girder_house',
            'br_bldg_girder_roost_deck': 'br_port_girder_roost_deck',
            'palisade': 'br_port_girder_palisade',
            'watch': 'br_port_girder_palisade',
            'gate': 'br_port_girder_palisade',
            'stall': 'br_port_girder_stall',
            'roost': 'br_port_girder_roost_deck',
        },
        'defaultDoorH': 2.5,
        'access': 'mount',
    },
    # 9j. Mav's Refuge
    {
        'id': 'mavs-refuge',
        'name': "Mav's Refuge Hypertree-Bough Beast-Rider Sanctuary",
        'culture': 'beast-rider',
        'lineage': 'catalog',
        'sealer': 'beast_town',
        'pack': 'mavs-refuge',
        'trades_file': 'settlements/mavs-refuge/src/65-mr-trades.js',
        'trades_key_map': {
            'home': 'br_port_mavs_lot',
            'fancy': 'br_port_mavs_lot',
            'shop': 'br_port_mavs_lot',
            'tavern': 'br_port_mavs_lot',
            'inn': 'br_port_mavs_lot',
            'barracks': 'br_port_mavs_lot',
            'armoury': 'br_port_mavs_lot',
            'mess': 'br_port_mavs_lot',
            'store': 'br_port_mavs_lot',
            'silkhouse': 'br_port_mavs_lot',
            'shrine': 'br_port_mavs_shrine',
            'council': 'br_port_mavs_council',
            'market': 'br_port_mavs_rain_canopy',
            'roost': 'br_port_mavs_roost',
            'workshop': 'br_port_mavs_room_front',
            'storehouse': 'br_port_mavs_room_front',
            'gatehouse': 'br_port_mavs_gate_facade',
        },
        'defaultDoorH': 2.5,
        'access': 'mount',
    },
    # 9k. Longsong
    {
        'id': 'longsong',
        'name': 'Longsong History-Monks Monastery & Forbidden Vault',
        'culture': 'historians',
        'lineage': 'vernacular',
        'sealer': 'longsong',
        'pack': 'longsong',
        'defaultDoorH': 2.6,
        'access': 'ground',
    },
    # 10a. Dilihan Landmarks
    {
        'id': 'dilihan-landmarks',
        'name': 'Dilihan Governor Palace, Colonia Forum & Cut Landmarks',
        'culture': 'dilihan',
        'lineage': 'vernacular',
        'sealer': 'dilihan_landmarks',
        'pack': 'jimjam',
        'defaultDoorH': 2.6,
        'access': 'ground',
    },
    # 10b. Ys Landmarks
    {
        'id': 'ys-landmarks',
        'name': 'Ys Hykkousoi Monumental Landmarks (Amphitriton, Citadel, Arena & Temples)',
        'culture': 'hykkousoi',
        'lineage': 'vernacular',
        'sealer': 'ys_landmarks',
        'pack': 'ys',
        'defaultDoorH': 2.8,
        'access': 'ground',
    },
    # 10c. Xanadu Citadel, Forts & Extra Works (skipped opt-in pieces in kits/xanadu)
    {
        'id': 'xanadu-citadel',
        'name': 'Xanadu Royal Citadel, Frontier Forts, Slate Walls & Crossings',
        'culture': 'xanadu',
        'lineage': 'xanadu',
        'sealer': 'xanadu_settlement',
        'pack': 'xanadu',
        'needs_forts': True,
        'needs_hollow_citadel': True,
        'needs_hollow_xak': True,
        'interior_sets': ['xanadu', 'xanadu-citadel'],
        'extra_files': (
            'kits/xanadu/src/78l-xa-moorish-data.js',
            'kits/xanadu/src/78m-xa-moorish.js',
            'kits/xanadu/src/78n-xa-citadel.js',
            'kits/xanadu/src/78o-xa-golden-way.js',
            'kits/xanadu/src/87k2-xa-slate-wall.js',
            'kits/xanadu/extra/88i-xa-timber-yard.js',
            'kits/xanadu/extra/88j-xa-crossing.js',
        ),
        'key_filter': r'^(xa_cit_|xa_fort_|xa_slate_|xa_timber_yard$|xa_weir$|xa_fish_weir$|xa_ford$|xa_ferry_raft$)',
        'defaultDoorH': 2.8,
        'access': 'ground',
    },
    # 10d. Tabisti Desert Khans & Forts (skipped opt-in pieces in kits/tabisti)
    {
        'id': 'tabisti-desert',
        'name': 'Desert Tabisti Caravanserais, Waystations & Scallop Forts',
        'culture': 'eastabyss',
        'lineage': 'core_engine',
        'sealer': 'tabisti_desert',
        'pack': 'tabisti',
        'defaultDoorH': 2.5,
        'access': 'ground',
    },
    # 10e. Pylon Ancients (skipped 77zp-pyl-ancients.js in kits/pylon)
    {
        'id': 'pylon-ancients',
        'name': 'Pylon Ancient Slab-Fortress, Oculi, Pods & Monolith',
        'culture': 'pylon',
        'lineage': 'vernacular',
        'sealer': 'pylon_ancients',
        'pack': 'iziz',
        'defaultDoorH': 2.8,
        'access': 'ground',
    },
    # Outlaw bands on core/engine (core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md): the band's shacks and its HQ's fixed pieces
    {
        'id': 'salt-thirsters',
        'name': 'Salt-Thirsters (BF-05) Culvert HQ & Sub-Camp Shacks',
        'culture': 'saltthirster',
        'lineage': 'core_engine',
        'sealer': 'engine_band',
        'dir': 'kits/salt-thirsters',
        'pack': 'salt-thirsters',
        'camp_optin': ['core/camp/outlaws/54-camp-salt-thirsters.js'],
        'defaultDoorH': 2.2,
        'access': 'ground',
    },
    {
        'id': 'tin-skulls',
        'name': 'Tin-Skulls (BF-07) Crashed Launch Segment HQ & Wreck Shacks',
        'culture': 'tinskull',
        'lineage': 'core_engine',
        'sealer': 'engine_band',
        'dir': 'kits/tin-skulls',
        'pack': 'tin-skulls',
        'defaultDoorH': 2.2,
        'access': 'ground',
    },
    {
        'id': 'dust-devils',
        'name': 'Dust-Devils (BF-12) Free Dasri Raider Camp',
        'culture': 'dustdevil',
        'lineage': 'core_engine',
        'sealer': 'engine_band',
        'dir': 'kits/dust-devils',
        'pack': 'dust-devils',
        'defaultDoorH': 2.2,
        'access': 'ground',
    },
    # Highland bands on the highlands sheet (kits/highlands/build.py --reivers, --lake-pirates)
    {
        'id': 'highland-reivers',
        'name': 'Red-Chalk Reivers (BF-04) Bastles, Peels, Code Pieces & Hold',
        'culture': 'rustic',
        'lineage': 'vernacular',
        'sealer': 'vern_extra',
        'base_mode': 'highlands-rustic',
        'pack': 'highlands',
        'key_filter': r'^rv_(house_|code$|lieup$|hold$)',
        'extra_files': dict(_HL_BAND_BASE, **{
            '88o1-camp-camp-cultures.js': 'core/camp/10-camp-cultures.js',
            '88o2-camp-camp-census.js': 'core/camp/20-camp-census.js',
            '88o3-camp-camp-pitch.js': 'core/camp/30-camp-pitch.js',
            '88o4-camp-camp-outlaw.js': 'core/camp/50-camp-outlaw.js',
            '88o5-camp-camp-outlaw-hq.js': 'core/camp/52-camp-outlaw-hq.js',
            '88o6-camp-reivers.js': 'core/camp/outlaws/54-camp-reivers.js',
            '88p-hl-rv-mod-record.js': 'kits/highlands/extra/88p-hl-rv-mod-record.js',
            '88q-hl-rv-mod-plan.js': 'kits/highlands/extra/88q-hl-rv-mod-plan.js',
            '88r-hl-rv-draw.js': 'kits/highlands/extra/88r-hl-rv-draw.js',
            '88s-hl-rv-code.js': 'kits/highlands/extra/88s-hl-rv-code.js',
            '88u-hl-rv-hold.js': 'kits/highlands/extra/88u-hl-rv-hold.js',
        }),
        'defaultDoorH': 2.2,
        'access': 'ground',
    },
    {
        'id': 'lake-pirates',
        'name': 'Lake Reavers (PF-07) & Bargewreckers (PF-08) Houses, Pieces & Coves',
        'culture': 'rustic',
        'lineage': 'vernacular',
        'sealer': 'vern_extra',
        'base_mode': 'highlands-rustic',
        'pack': 'highlands',
        'key_filter': r'^(lr|bw)_',
        'extra_files': dict(_HL_BAND_BASE, **{
            '12b9-core-space.js': 'core/space/20-core-space.js',
            '12c0-camp-cultures.js': 'core/camp/10-camp-cultures.js',
            '12c1-camp-census.js': 'core/camp/20-camp-census.js',
            '12c1p-camp-pitch.js': 'core/camp/30-camp-pitch.js',
            '12c2-camp-outlaw.js': 'core/camp/50-camp-outlaw.js',
            '12c3-camp-outlaw-hq.js': 'core/camp/52-camp-outlaw-hq.js',
            '12c4-camp-pirate-cove.js': 'core/camp/53-camp-pirate-cove.js',
            '12c5-camp-lake-pirates.js': 'core/camp/pirates/54-camp-lake-pirates.js',
            '88p-hl-fr-mod-record.js': 'kits/highlands/extra/88p-hl-fr-mod-record.js',
            '88p5-hl-lr-mod-record.js': 'kits/highlands/extra/88p-hl-lr-mod-record.js',
            '88p6-hl-bw-mod-record.js': 'kits/highlands/extra/88p-hl-bw-mod-record.js',
            '88q-hl-fr-mod-plan.js': 'kits/highlands/extra/88q-hl-fr-mod-plan.js',
            '88q-hl-lp-plan.js': 'kits/highlands/extra/88q-hl-lp-plan.js',
            '88r-hl-fr-mod-houses.js': 'kits/highlands/extra/88r-hl-fr-mod-houses.js',
            '88r-hl-lp-draw.js': 'kits/highlands/extra/88r-hl-lp-draw.js',
            '88s-hl-lp-pieces.js': 'kits/highlands/extra/88s-hl-lp-pieces.js',
            '88u-hl-lp-cove.js': 'kits/highlands/extra/88u-hl-lp-cove.js',
        }),
        'defaultDoorH': 2.2,
        'access': 'ground',
    },
    # Web-only culture kits on the same engine template
    {
        'id': 'archmen',
        'name': 'Archmen (Ba-Aatzi) Rainforest, River & Lake Houses',
        'culture': 'archmen',
        'lineage': 'core_engine',
        'sealer': 'engine_band',
        'dir': 'kits/archmen',
        'pack': 'archmen',
        'camp': False,
        'defaultDoorH': 2.3,
        'access': 'ground',
    },
    {
        'id': 'hullfall',
        'name': 'Hullfall Station-Crater Scrap Village (Dasri)',
        'culture': 'hullfall',
        'lineage': 'core_engine',
        'sealer': 'engine_band',
        'dir': 'kits/hullfall',
        'pack': 'hullfall',
        'extra_src': ['kits/tin-skulls/src/40-ts-kit.js'],   # the Tin-Skulls toolkit, read in place (its build.py TS_IN_PLACE)
        'defaultDoorH': 2.3,
        'access': 'ground',
    },
    # The Glass-Eaters (BF-06, kits/yuni PLAN-GLASS-EATERS.md): GEMOD houses and the HQ's fixed pieces on the frontier sheet
    {
        'id': 'glass-eaters',
        'name': 'Glass-Eaters (BF-06) Frontier Outlaw Houses & HQ',
        'culture': 'yuni',
        'lineage': 'yuni',
        'sealer': 'yuni_frontier',
        'pack': 'yuni',
        'key_filter': r'^yu_ge_',
        'defaultDoorH': 2.2,
        'access': 'ground',
    },
    # The Black Ninth (BF-11, kits/xanadu PLAN-BANDITS.md): the camp houses, the Tower of the Ninth Spoke and the fixed pieces
    {
        'id': 'xanadu-bandits',
        'name': 'Black Ninth Bandit Camp (Xanadu, BF-11)',
        'culture': 'xanadu',
        'lineage': 'xanadu',
        'sealer': 'xanadu_bandits',
        'dir': 'kits/xanadu',
        'pack': 'xanadu',
        'key_filter': r'^(xa_xb_|xb_)',
        'xb_files': ['88xe-xb-mat.js', '88ze-xb-mod-record.js', '88zf-xb-mod-parts.js', '88zg-xb-mod-houses.js', '88zgt-xb-tower.js',
                     '88zh-xb-fixed.js', '88zi-xb-camp.js', '88zj-xb-hq.js', '88zk-xb-monastery.js'],
        'extra_files': {'20-modhouse-donors.js': 'core/modhouse/20-modhouse-donors.js',
                        '62a-camp-cultures.js': 'core/camp/10-camp-cultures.js', '62b-camp-census.js': 'core/camp/20-camp-census.js',
                        '62c-camp-outlaw.js': 'core/camp/50-camp-outlaw.js', '62d-camp-outlaw-hq.js': 'core/camp/52-camp-outlaw-hq.js',
                        '69e-vern-hollow.js': 'kits/iziz-vernacular/src/69e-vern-hollow.js'},
        'defaultDoorH': 2.4,
        'access': 'ground',
    },
    # The Fellgang raider bands' fell-fires (kits/tungang PLAN-FELLBANDS.md FB0-FB5): the fastness's pieces (opt/51r)
    {
        'id': 'fellbands',
        'name': 'Fellgang Raider Bands: the Fell-Fire',
        'culture': 'tungang',
        'lineage': 'core_engine',
        'sealer': 'fellbands',
        'dir': 'kits/tungang',
        'pack': 'tungang',
        'key_filter': r'^fg-ff-',
        'extra_src': ['kits/tungang/opt/51r-fg-ff-pieces.js'],
        'defaultDoorH': 2.2,
        'access': 'ground',
    },
    # The Ifrilen, the Red Frills (BF-14, kits/eastern-abyssal PLAN-IFRILEN.md): the camp and lie-up pieces (extra/65t)
    {
        'id': 'ifrilen',
        'name': 'Ifrilen Camp (the Red Frills, BF-14)',
        'culture': 'eastabyss',
        'lineage': 'yuni',
        'sealer': 'ifrilen',
        'dir': 'kits/eastern-abyssal',
        'pack': 'locus',
        'trades_dir': 'settlements/locus',
        'key_filter': r'^ifr_',
        'extra_src': ['kits/eastern-abyssal/extra/65t-ifr-camp.js'],   # the abyss mode reads kits/locus 64 (the LOCUS.* helpers) itself
        'defaultDoorH': 2.3,
        'access': 'ground',
    },
    # North-Basin & SE-Basin frontier homestead kits (kits/yuni, kits/highlands, kits/dilihan --frontier)
    {
        'id': 'yuni-frontier',
        'name': 'Yuni SE-Basin Frontier Homesteads & Civic',
        'culture': 'yuni',
        'lineage': 'yuni',
        'sealer': 'yuni_frontier',
        'pack': 'yuni',
        'key_filter': r'^yu_fr_',
        'skip_files': ('59i-yu-glasseater-record.js', '59j-yu-glasseater-parts.js', '59k-yu-glasseater-houses.js'),
        'defaultDoorH': 2.2,
        'access': 'ground',
    },
    {
        'id': 'highlands-frontier',
        'name': 'Highland Cantons North-Basin Frontier Homesteads & Civic',
        'culture': 'rustic',
        'lineage': 'vernacular',
        'sealer': 'vern_extra',
        'base_mode': 'highlands-rustic',
        'pack': 'highlands',
        'key_filter': r'^hl_fr_',
        'extra_files': dict(_HL_BAND_BASE, **{
            '88p-hl-fr-mod-record.js': 'kits/highlands/extra/88p-hl-fr-mod-record.js',
            '88q-hl-fr-mod-plan.js': 'kits/highlands/extra/88q-hl-fr-mod-plan.js',
            '88r-hl-fr-mod-houses.js': 'kits/highlands/extra/88r-hl-fr-mod-houses.js',
            '88s-hl-fr-civic.js': 'kits/highlands/extra/88s-hl-fr-civic.js',
        }),
        'defaultDoorH': 2.2,
        'access': 'ground',
    },
    {
        'id': 'dilihan-frontier',
        'name': 'Dilihan North-Basin Frontier Homesteads, Boatmurder & Wreck Camps',
        'culture': 'dilihan',
        'lineage': 'vernacular',
        'sealer': 'vern_extra',
        'base_mode': 'dilihan',
        'pack': 'jimjam',
        'key_filter': r'^dil_fr_',
        'extra_files': {
            '10-core-modhouse.js': 'core/modhouse/10-core-modhouse.js',
            '20-modhouse-donors.js': 'core/modhouse/20-modhouse-donors.js',
            '50-db-wrecks.js': 'biomes/dambasins/src/50-db-wrecks.js',
            '88s0-nb-hulk-record.js': 'kits/north-basin/src/40-nb-hulk-record.js',
            '88s1-nb-graveyard.js': 'kits/north-basin/src/42-nb-graveyard.js',
            '88s-dil-frontier-record.js': 'kits/dilihan/extra/88s-dil-frontier-record.js',
            '88t-dil-frontier-plan.js': 'kits/dilihan/extra/88t-dil-frontier-plan.js',
            '88u-dil-frontier-houses.js': 'kits/dilihan/extra/88u-dil-frontier-houses.js',
            '88v-dil-boatmurder.js': 'kits/dilihan/extra/88v-dil-boatmurder.js',
        },
        'defaultDoorH': 2.3,
        'access': 'ground',
    },
]

NEW_KIT_BY_ID = {k['id']: k for k in NEW_KITS}


# ==============================================================================
# GODOT TEXTURE PACK FALLBACK MAPS FOR godot/krator/multikit_city.gd
# ==============================================================================
# Matches exact repo-relative format of `KIT_TEX_FALLBACKS` in `godot/krator/multikit_city.gd` lines 122-141:
NEW_KIT_TEX_FALLBACKS = {
    'jimjam': ['settlements/jimjam/tex', 'settlements/iziz/tex', 'kits/ancients/tex'],
    'dalab': ['settlements/dalab/tex', 'settlements/highlands/tex', 'settlements/iziz/tex'],
    'reedlake': ['settlements/reedlake/tex', 'settlements/highlands/tex', 'settlements/iziz/tex'],
    'screamers': ['settlements/screamers/tex', 'kits/ancients/tex', 'kits/post-apoc/tex'],
    'noahs-regret': ['settlements/noahs-regret/tex', 'kits/ancients/tex', 'kits/post-apoc/tex'],
    'shade': ['settlements/shade/tex', 'kits/desert-nomads/tex', 'kits/dasri/tex'],
    'skywatch': ['settlements/jimjam/tex', 'settlements/highlands/tex', 'settlements/iziz/tex', 'kits/ancients/tex'],
    'iziz-capital': ['settlements/iziz/tex', 'kits/iziz-vernacular/tex', 'kits/ancients/tex', 'settlements/highlands/tex'],
    'flashing-eye': ['settlements/flashing-eye/tex', 'kits/qiblai/tex', 'settlements/xanadu/tex'],
    'azure-dream': ['kits/qiblai/tex', 'settlements/xanadu/tex', 'settlements/iziz/tex'],
    'viridian': ['kits/qiblai/tex', 'settlements/xanadu/tex', 'settlements/iziz/tex'],
    'opal-ford': ['kits/qiblai/tex', 'settlements/xanadu/tex', 'settlements/iziz/tex'],
    'thalaba': ['settlements/thalaba/tex', 'settlements/xanadu/tex', 'settlements/dalab/tex', 'settlements/iziz/tex'],
    'marches': ['settlements/xanadu/tex', 'settlements/iziz/tex'],
    'tempest': ['kits/qiblai/tex', 'settlements/xanadu/tex', 'settlements/iziz/tex'],
    'gila': ['settlements/gila/tex', 'kits/lizardmen/tex'],
    'girder': ['settlements/girder/tex', 'kits/beast-riders/tex', 'kits/catalog/tex'],
    'mavs-refuge': ['settlements/mavs-refuge/tex', 'settlements/girder/tex', 'kits/beast-riders/tex', 'kits/catalog/tex'],
    'longsong': ['settlements/longsong/tex', 'settlements/xanadu/tex', 'settlements/iziz/tex'],
    'dilihan-landmarks': ['settlements/jimjam/tex', 'settlements/iziz/tex', 'kits/iziz-vernacular/tex', 'settlements/ys/tex'],
    'ys-landmarks': ['settlements/ys/tex', 'settlements/iziz/tex', 'kits/ancients/tex'],
    'xanadu-citadel': ['settlements/xanadu/tex', 'kits/qiblai/tex', 'settlements/iziz/tex'],
    'tabisti-desert': ['kits/tabisti/tex', 'kits/desert-nomads/tex'],
    'pylon-ancients': ['settlements/iziz/tex', 'kits/iziz-vernacular/tex', 'kits/ancients/tex'],
    'yuni-frontier': ['settlements/yuni/tex', 'kits/north-basin/tex'],
    'highlands-frontier': ['kits/north-basin/tex', 'kits/highlands/tex'],
    'dilihan-frontier': ['settlements/jimjam/tex', 'kits/north-basin/tex'],
}

# Equivalent Godot `res://../...` paths (since Godot project root is `godot/`):
NEW_KIT_TEX_RES_PATHS = {
    kid: ['res://../' + p for p in paths]
    for kid, paths in NEW_KIT_TEX_FALLBACKS.items()
}


_SEALERS = {
    'jimjam': _seal_jimjam,
    'dalab': _seal_dalab,
    'reedlake': _seal_reedlake,
    'screamers': _seal_screamers,
    'noahs_regret': _seal_noahs_regret,
    'shade': _seal_shade,
    'skywatch': _seal_skywatch,
    'iziz_capital': _seal_iziz_capital,
    'xanadu_settlement': _seal_xanadu_settlement,
    'gila': _seal_gila,
    'beast_town': _seal_beast_town,
    'longsong': _seal_longsong,
    'dilihan_landmarks': _seal_dilihan_landmarks,
    'ys_landmarks': _seal_ys_landmarks,
    'tabisti_desert': _seal_tabisti_desert,
    'pylon_ancients': _seal_pylon_ancients,
    'engine_band': _seal_engine_band,
    'vern_extra': _seal_vern_extra,
    'yuni_frontier': _seal_yuni_frontier,
    'xanadu_bandits': _seal_xanadu_bandits,
    'fellbands': _seal_fellbands,
    'ifrilen': _seal_ifrilen,
}


def bundle_skipped(kit_id):
    """Return (sealed_js, repo_relative_source_files) for any kit_id in NEW_KITS."""
    if kit_id not in NEW_KIT_BY_ID:
        raise KeyError('unknown skipped kit_id %r (known: %s)' % (kit_id, ', '.join(sorted(NEW_KIT_BY_ID))))
    spec = NEW_KIT_BY_ID[kit_id]
    sealer_fn = _SEALERS[spec['sealer']]
    return sealer_fn(spec)

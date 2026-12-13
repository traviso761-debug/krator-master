#!/usr/bin/env python3
"""Export authentic `d = 1` (`YS_CUT` storey-cut, hole-eaten, barnacle-tideline & pod-encrusted) Ys Ancient skyscraper
ruins, The Pharos (`skyH` ruined Warden keep + `hyk_pharos_crown`), landward reclaimed ruins, and half-sunk un-podded
Ancient civic ruins to `godot/data/kits/ys-ruins.glb` + `ys-ruins.glb.json`.

Uses `tools/kit_pack.py`'s glTF 2.0 + `KCITY.flattenProto` + `anchor_kit_lighting.py` pipeline directly, reading all
fragments from `settlements/ys/src`, `kits/ancients/src`, `kits/iziz-vernacular/src`, and `core/` in place without
touching any Three.js HTML build outputs.
"""
import argparse
import json
import os
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
TOOLS_DIR = os.path.join(ROOT, 'tools')
ISLE_DIR = os.path.join(ROOT, 'settlements', 'isle-demo')
for p in (TOOLS_DIR, ISLE_DIR):
    if p not in sys.path:
        sys.path.insert(0, p)

import kit_pack as kp  # noqa: E402
import bundles as ibundles  # noqa: E402

NL = '\n'
YS_SRC = os.path.join(ROOT, 'settlements', 'ys', 'src')
ANC_SRC = os.path.join(ROOT, 'kits', 'ancients', 'src')
IV_SRC = os.path.join(ROOT, 'kits', 'iziz-vernacular', 'src')
MATS_DIR = os.path.join(ROOT, 'core', 'materials')

VENDOR_RENAME = {
    '69h-host-%s.js' % p: '8ap-host-%s.js' % p
    for p in ['0-lib', 'a-facet', 'b-bastion', 'c-arcades', 'd-stalks', 'e-bellhall']
}

RUIN_PROTO_KEYS = [
    # 1. Drowned ruined & storey-cut Ancient skyscrapers (`y = 0.0 m` = sea level, `d = 1`, `hykTideline`, `HYK.placeOn` pods)
    'skyA_cut_low',
    'skyA_cut_mid',
    'skyA_ruin_full',
    'skyB_cut_low',
    'skyB_cut_mid',
    'skyD_cut_low',
    'skyD_cut_mid',
    'skyD_ruin_full',
    'skyE_cut_low',
    'skyE_cut_mid',
    'skyF_cut_low',
    'skyF_cut_mid',
    'skyH_cut_low',
    'skyH_cut_mid',
    'skyH_pharos',
    'skyK_cut_mid',
    'skyL_cut_low',
    'skyL_cut_mid',
    'skyL_ruin_full',
    'skyM_cut_low',
    'skyM_cut_mid',
    'altStack_cut_mid',
    'altAttraction_cut_low',
    'altBole_cut_mid',
    'midArcades_drowned',
    'midStalks_drowned',
    'midBell_drowned',
    # 2. Landward reclaimed ruined Ancient hosts (`y = 0.0 m` = dry ground level, `d = 1`, dry calcareous pods)
    'skyD_land_stump',
    'skyH_land_stump',
    'midArcades_land',
    'midBell_land',
    'altOffice1_land',
    # 3. Half-sunk un-podded Ancient civic & industrial ruins (`y = 0.0 m` = seabed base, `d = 1, HOLES = 1.25`)
    'ruinPolice',
    'ruinLibrary',
    'ruinLab',
    'ruinBunker',
    'ruinHospital',
    'ruinHotel',
    'ruinGovernment',
    'ruinDrum',
    'ruinCup',
    'ruinLinked',
]


def _resolve_ys_frag(fn: str) -> str:
    """Resolve fragment `fn` with `settlements/ys/src` winning first (adapted `YS_CUT` builders), then core/upstreams."""
    up_fn = VENDOR_RENAME.get(fn, fn)
    candidates = [
        os.path.join(YS_SRC, fn),
        os.path.join(MATS_DIR, fn),
        os.path.join(MATS_DIR, 'opt', fn),
        os.path.join(ANC_SRC, up_fn),
        os.path.join(IV_SRC, fn),
        os.path.join(ROOT, 'core', 'door', fn),
        os.path.join(ROOT, 'kits', 'port', 'src', fn),
        os.path.join(ROOT, 'settlements', 'iziz', 'src', fn),
    ]
    for p in candidates:
        if os.path.isfile(p):
            return p
    raise FileNotFoundError(f'export_ys_ruins_glb: cannot find fragment {fn} (upstream {up_fn})')


def _seal_ys_ruins(spec):
    kit_id = spec['id']
    pre_core = [
        os.path.join(ROOT, 'core', 'shader', '06-core-khook.js'),
        os.path.join(ROOT, 'core', 'shader', '06b-core-kcolor.js'),
        os.path.join(ROOT, 'core', 'rand', '08-core-rand.js'),
        os.path.join(ROOT, 'core', 'door', '10-core-door.js'),
        os.path.join(ROOT, 'core', 'door', '20-core-glass.js'),
        os.path.join(ROOT, 'core', 'door', '30-core-door-leaf.js'),
        os.path.join(ROOT, 'core', 'materials', 'record', '23-mat-record.js'),
        os.path.join(ROOT, 'core', 'materials', 'record', '25-matlib-host.js'),
        os.path.join(ROOT, 'core', 'materials', 'record', '26-matlib-bind.js'),
    ]

    # All fragments needed for Ys adapted skyscraper hosts (`YS_CUT`), `hykTideline`, `HYK.placeOn` pods,
    # `hyk_pharos_crown`, and `ysPlaceRuin` (`YS_RUIN_TYPES`), sorted in exact `settlements/ys/build.py` filename order!
    frag_names = sorted({
        # Core Ancients + Vernacular openings
        '10-core.js', '12-stats.js', '20-textures.js', '22-materials.js',
        '30-kit.js', '32-surfaces.js', '34-kitdefs.js', '35-furn-frame.js',
        '36-decor.js', '38-helpers2.js', '50-registry.js', '54-mat-concrete.js', '68-mat-v5.js',
        '69-mat-salvage.js', '69a-world-uv.js', '69b-vern-mat.js', '69c-vern-helpers.js', '69e-vern-hollow.js',
        '69e5-iziz-openings.js', '69w-worn.js',
        # Hykkousoi shell, accretion, pods, Tides helpers (used by Pharos crown), Pharos crown & matlib
        '60-hyk-mat.js', '60-ys-registries.js', '61-hyk-shell.js', '62-hyk-helpers.js', '64-hyk-accrete.js',
        '64b-ys-ruins.js', '65-hyk-spans.js', '66-hyk-furniture.js',
        '70-hyk-housing.js', '71-hyk-shops.js', '72-hyk-hospitality.js', '73-hyk-sacred.js',
        '74c-hyk-tides.js', '74e-hyk-pharos.js', '74f-hyk-civic-minor.js', '79-hyk-markets.js', '79z-ys-matlib.js',
        # Adapted Skyscraper & Built-to-be-Host Builders + Host Specs
        '42-offices.js', '52-sky-abc.js', '56-sky-d.js', '57-sky-e.js', '58-sky-f.js', '66-office-c.js',
        '69h-host-0-lib.js', '69h-host-a-facet.js', '69h-host-b-bastion.js', '69h-host-c-arcades.js',
        '69h-host-d-stalks.js', '69h-host-e-bellhall.js', '69i-host-ancients.js', '69j-host-offices.js',
        '71-sky-h.js', '82-apartments.js', '89m-sky-k.js',
        '8aj-alt-a-bole.js', '8aj-alt-b-stack.js', '8aj-alt-c-hotel.js', '8ak-alt-a-houses.js',
        '8al-alt-00-lib.js', '8al-alt-01-office-terrace.js', '8al-alt-06-library.js',
        # Half-Sunk Un-Podded Civic & Industrial Ruin Builders
        '46-bunker.js', '48-library.js', '62-robotics.js', '64-houses-def.js',
        '73-police.js', '74-hospital.js', '75-hotel.js', '79-government.js', '80-aa-battery.js', '89-lab.js',
        '8al-alt-05-bunker.js', '8al-alt-10-police.js', '8al-alt-11-hospital.js',
    })
    ys_files = [_resolve_ys_frag(fn) for fn in frag_names]
    matlib_idx = next(i for i, p in enumerate(ys_files) if os.path.basename(p) == '79z-ys-matlib.js')
    before_matlib = ys_files[:matlib_idx]
    at_matlib = ys_files[matlib_idx:]

    ruins_logic_js = r'''
reportErr = function (m) { HYKB_ERRS.push(String(m).slice(0, 600)); if (typeof console !== 'undefined') console.warn('YSRUINS: ' + m); };

(function _stampAllYsMats() {
  if (typeof MAT !== 'undefined' && MAT) {
    Object.keys(MAT).forEach(function (fk) {
      var m = MAT[fk];
      if (!m || !m.isMaterial) return;
      m.userData = m.userData || {};
      var baseFam = fk.replace(/I$/, '');
      // Force ruined Ancient white/clean concrete onto weathered whiteWorn / concreteR!
      if (baseFam === 'white') baseFam = 'whiteWorn';
      if (baseFam === 'concrete') baseFam = 'concreteR';
      if (!m.userData.fam) m.userData.fam = baseFam;
    });
  }
  [
    [typeof HAC_MAT !== 'undefined' ? HAC_MAT : null, { sand: 'sandR', sandR: 'sandR', dark: 'dark', rust: 'rust' }],
    [typeof HBH_MAT !== 'undefined' ? HBH_MAT : null, { trav: 'trav', travR: 'trav', bronze: 'verdigris', dark: 'dark' }],
    [typeof HFT_MAT !== 'undefined' ? HFT_MAT : null, { body: 'concreteR', rib: 'whiteWorn', dark: 'dark' }],
    [typeof HBS_MAT !== 'undefined' ? HBS_MAT : null, { body: 'concreteR', dark: 'dark', rust: 'rust' }],
    [typeof HST_MAT !== 'undefined' ? HST_MAT : null, { core: 'concreteR', tube: 'whiteWorn', dark: 'dark', rust: 'pipeRust' }]
  ].forEach(function (pair) {
    var tbl = pair[0], fmap = pair[1];
    if (!tbl) return;
    Object.keys(tbl).forEach(function (k) {
      var m = tbl[k];
      if (m && m.isMaterial) {
        m.userData = m.userData || {};
        if (!m.userData.fam) m.userData.fam = fmap[k] || 'concreteR';
      }
    });
  });
})();

var _YSR_BUILDERS = {
  buildSkyA: typeof buildSkyA === 'function' ? buildSkyA : null,
  buildSkyB: typeof buildSkyB === 'function' ? buildSkyB : null,
  buildSkyC: typeof buildSkyC === 'function' ? buildSkyC : null,
  buildSkyD: typeof buildSkyD === 'function' ? buildSkyD : null,
  buildSkyE: typeof buildSkyE === 'function' ? buildSkyE : null,
  buildSkyF: typeof buildSkyF === 'function' ? buildSkyF : null,
  buildSkyH: typeof buildSkyH === 'function' ? buildSkyH : null,
  buildSkyK: typeof buildSkyK === 'function' ? buildSkyK : null,
  buildHostFacet: typeof buildHostFacet === 'function' ? buildHostFacet : null,
  buildHostBastion: typeof buildHostBastion === 'function' ? buildHostBastion : null,
  buildHostArcades: typeof buildHostArcades === 'function' ? buildHostArcades : null,
  buildHostStalks: typeof buildHostStalks === 'function' ? buildHostStalks : null,
  buildHostBellHall: typeof buildHostBellHall === 'function' ? buildHostBellHall : null,
  buildAltBole: typeof buildAltBole === 'function' ? buildAltBole : null,
  buildAltStack: typeof buildAltStack === 'function' ? buildAltStack : null,
  buildAltHotel: typeof buildAltHotel === 'function' ? buildAltHotel : null,
  buildAltOfficeTerrace: typeof buildAltOfficeTerrace === 'function' ? buildAltOfficeTerrace : null,
  buildPolice: typeof buildPolice === 'function' ? buildPolice : null,
  buildLibrary: typeof buildLibrary === 'function' ? buildLibrary : null,
  buildLab: typeof buildLab === 'function' ? buildLab : null,
  buildBunker: typeof buildBunker === 'function' ? buildBunker : null,
  buildHospital: typeof buildHospital === 'function' ? buildHospital : null,
  buildHotel: typeof buildHotel === 'function' ? buildHotel : null,
  buildGovernment: typeof buildGovernment === 'function' ? buildGovernment : null,
  buildAltBunker: typeof buildAltBunker === 'function' ? buildAltBunker : null,
  buildAltPolice: typeof buildAltPolice === 'function' ? buildAltPolice : null,
  buildAltHospital: typeof buildAltHospital === 'function' ? buildAltHospital : null
};

function _ysPlFaces(F, st, n) {
  var f = F.slice();
  for (var i = f.length - 1; i > 0; i--) { var j = st.int(0, i); var tmp = f[i]; f[i] = f[j]; f[j] = tmp; }
  var out = [];
  for (var i2 = 0; i2 < n; i2++) {
    var k = i2 % f.length, lap = Math.floor(i2 / f.length);
    out.push(f[k] + (lap ? (lap % 2 ? 0.32 : -0.32) : 0) + st.range(-0.04, 0.04));
  }
  return out;
}

var _YSR_HOST_TYPES = {
  skyA: {
    name: 'the Conocylinder', builder: 'buildSkyA', key: 'skyA', H: 420, Y0: 64, podium: 64, cap: 66,
    floors: { y0: 64, pitch: 8, top: 0.35, first: 2.5 }, k0: 2,
    plate: function (k) { return 64 + (k ? k * 8 + 0.35 : 2.5); },
    rAt: function (yl) {
      if (yl < 5) return 64;
      if (yl < 64) return 22 - 4 * (yl - 5) / 64;
      var t = clamp((yl - 64) / 356, 0, 1);
      return 40 + 26 * Math.pow(Math.abs(t - 0.42) / 0.58, 1.7) * (t < 0.42 ? 1 : 1.15);
    },
    crownY: 408, minY: 8,
    bearings: function (st, n) { var a0 = st.range(0, TAU), o = []; for (var i = 0; i < n; i++) o.push(a0 + i * TAU / n + st.range(-0.12, 0.12)); return o; }
  },
  skyD: {
    name: 'the Monolith', builder: 'buildSkyD', key: 'skyD', H: 340, Y0: 14, podium: 44, cap: 46, shaped: true, square: true,
    floors: { y0: 20, pitch: 6, top: 0.3, first: 0.3 }, k0: 0,
    plate: function (k) { return 20 + 6 * k + 0.3; },
    rAt: function (yl, th) {
      if (yl < 14) return 44;
      var t = clamp(yl / 340, 0, 1);
      var r = 30 * (1 - 0.12 * t) + (t > 0.84 ? 9 * Math.pow((t - 0.84) / 0.16, 0.7) : 0);
      return r * (th == null ? 1.08 : se(th, 3.2));
    },
    crownY: 262, minY: 8,
    bearings: function (st, n) { return _ysPlFaces([Math.PI / 2, Math.PI, 3 * Math.PI / 2], st, n); }
  },
  skyH: {
    name: 'the Warden', builder: 'buildSkyH', key: 'skyH', H: 330, Y0: 8, podium: 52, cap: 50, shaped: true, square: true,
    floors: { y0: 14, pitch: 6, top: 0.3, first: 0.3 }, k0: 0,
    plate: function (k) { return 14 + 6 * k + 0.3; },
    rAt: function (yl, th) {
      if (yl < 8) return 52;
      var t = clamp(yl / 330, 0, 1), step = Math.floor(t * 5) / 5;
      var h = 34 * (1 - 0.45 * step) - 2 * (t * 5 - step * 5) * 0.3;
      var g = th != null && Math.abs(Math.sin(2 * th)) > 0.995 ? 0.9 : 1;
      return h * (th == null ? 1.1 : se(th, 7)) * g;
    },
    crownY: 318, spire: 371, minY: 8,
    avoid: function (yl, h) { return [66, 132, 198, 264].some(function (ys) { return yl - 1.5 < ys + 9 && yl + h + 1.5 > ys - 1; }); },
    bearings: function (st, n) { return _ysPlFaces([0, Math.PI / 2, Math.PI, 3 * Math.PI / 2], st, n); }
  }
};
[HOSTSPEC_FACET, HOSTSPEC_BASTION, HOSTSPEC_ARCADES, HOSTSPEC_STALKS, HOSTSPEC_BELLHALL].forEach(function (S) { if (S) _YSR_HOST_TYPES[S.key] = S; });
(typeof YS_HOST_ANCIENTS !== 'undefined' ? YS_HOST_ANCIENTS : []).forEach(function (S) { if (S) _YSR_HOST_TYPES[S.key] = S; });
(typeof YS_HOST_OFFICES !== 'undefined' ? YS_HOST_OFFICES : []).forEach(function (S) { if (S) _YSR_HOST_TYPES[S.key] = S; });

var _YSR_SPECS = {
  skyA_cut_low:          { kind: 'host', type: 'skyA', sink: -56, cutY: 112, holes: 0.52, drowned: true, wealth: 'middle', pods: 4, seed: 4101 },
  skyA_cut_mid:          { kind: 'host', type: 'skyA', sink: -52, cutY: 160, holes: 0.55, drowned: true, wealth: 'rich',   pods: 6, seed: 4102 },
  skyA_ruin_full:        { kind: 'host', type: 'skyA', sink: -48, cutY: 328, holes: 0.58, drowned: true, wealth: 'rich',   pods: 7, seed: 4103 },
  skyB_cut_low:          { kind: 'host', type: 'skyB', sink: -18, cutY: 87,  holes: 0.50, drowned: true, wealth: 'middle', pods: 4, seed: 4104 },
  skyB_cut_mid:          { kind: 'host', type: 'skyB', sink: -18, cutY: 142, holes: 0.52, drowned: true, wealth: 'rich',   pods: 6, seed: 4105 },
  skyD_cut_low:          { kind: 'host', type: 'skyD', sink: -18, cutY: 80,  holes: 0.55, drowned: true, wealth: 'poor',   pods: 4, seed: 4106 },
  skyD_cut_mid:          { kind: 'host', type: 'skyD', sink: -18, cutY: 140, holes: 0.58, drowned: true, wealth: 'middle', pods: 6, seed: 4107 },
  skyD_ruin_full:        { kind: 'host', type: 'skyD', sink: -18, cutY: 236, holes: 0.62, drowned: true, wealth: 'middle', pods: 7, seed: 4108 },
  skyE_cut_low:          { kind: 'host', type: 'skyE', sink: -18, cutY: 86,  holes: 0.52, drowned: true, wealth: 'middle', pods: 4, seed: 4109 },
  skyE_cut_mid:          { kind: 'host', type: 'skyE', sink: -18, cutY: 138, holes: 0.55, drowned: true, wealth: 'rich',   pods: 5, seed: 4110 },
  skyF_cut_low:          { kind: 'host', type: 'skyF', sink: -18, cutY: 82,  holes: 0.50, drowned: true, wealth: 'middle', pods: 6, seed: 4111 },
  skyF_cut_mid:          { kind: 'host', type: 'skyF', sink: -18, cutY: 130, holes: 0.52, drowned: true, wealth: 'rich',   pods: 8, seed: 4112 },
  skyH_cut_low:          { kind: 'host', type: 'skyH', sink: -18, cutY: 86,  holes: 0.55, drowned: true, wealth: 'poor',   pods: 4, seed: 4113 },
  skyH_cut_mid:          { kind: 'host', type: 'skyH', sink: -18, cutY: 152, holes: 0.56, drowned: true, wealth: 'middle', pods: 6, seed: 4114 },
  skyH_pharos:           { kind: 'host', type: 'skyH', sink: -18, cutY: 228, full: true, holes: 0.52, drowned: true, wealth: 'rich', pods: 5, crown: 'hyk_pharos_crown', seed: 4115 },
  skyK_cut_mid:          { kind: 'host', type: 'skyK', sink: -18, cutY: 128.5, holes: 0.54, drowned: true, wealth: 'middle', pods: 5, seed: 4116 },
  skyL_cut_low:          { kind: 'host', type: 'skyL', sink: -18, cutY: 86,  holes: 0.55, drowned: true, wealth: 'poor',   pods: 4, seed: 4117 },
  skyL_cut_mid:          { kind: 'host', type: 'skyL', sink: -18, cutY: 140, holes: 0.56, drowned: true, wealth: 'middle', pods: 6, seed: 4118 },
  skyL_ruin_full:        { kind: 'host', type: 'skyL', sink: -18, cutY: 230, holes: 0.60, drowned: true, wealth: 'rich',   pods: 7, seed: 4119 },
  skyM_cut_low:          { kind: 'host', type: 'skyM', sink: -18, cutY: 84,  holes: 0.55, drowned: true, wealth: 'poor',   pods: 4, seed: 4120 },
  skyM_cut_mid:          { kind: 'host', type: 'skyM', sink: -18, cutY: 138, holes: 0.56, drowned: true, wealth: 'middle', pods: 6, seed: 4121 },
  altStack_cut_mid:      { kind: 'host', type: 'altStack', sink: -18, cutY: 133.85, holes: 0.55, drowned: true, wealth: 'middle', pods: 5, seed: 4122 },
  altAttraction_cut_low: { kind: 'host', type: 'altAttraction', sink: -18, cutY: 99.65, holes: 0.55, drowned: true, wealth: 'rich', pods: 5, seed: 4123 },
  altBole_cut_mid:       { kind: 'host', type: 'altBole', sink: -18, cutY: 156, holes: 0.52, drowned: true, wealth: 'middle', pods: 6, seed: 4124 },
  midArcades_drowned:    { kind: 'host', type: 'midArcades', sink: -12, cutY: null, full: true, holes: 0.55, drowned: true, wealth: 'middle', pods: 4, seed: 4125 },
  midStalks_drowned:     { kind: 'host', type: 'midStalks', sink: -12, cutY: null, full: true, holes: 0.55, drowned: true, wealth: 'poor',   pods: 2, seed: 4126 },
  midBell_drowned:       { kind: 'host', type: 'midBell',   sink: -12, cutY: null, full: true, holes: 0.55, drowned: true, wealth: 'rich',   pods: 3, seed: 4127 },
  skyD_land_stump:       { kind: 'host', type: 'skyD', sink: -0.5, cutY: 62, holes: 0.62, drowned: false, wealth: 'middle', pods: 3, seed: 4128 },
  skyH_land_stump:       { kind: 'host', type: 'skyH', sink: -0.5, cutY: 68, holes: 0.62, drowned: false, wealth: 'middle', pods: 3, seed: 4129 },
  midArcades_land:       { kind: 'host', type: 'midArcades', sink: -0.5, cutY: null, full: true, holes: 0.55, drowned: false, wealth: 'middle', pods: 3, seed: 4130 },
  midBell_land:          { kind: 'host', type: 'midBell',   sink: -0.5, cutY: null, full: true, holes: 0.55, drowned: false, wealth: 'rich',   pods: 2, seed: 4131 },
  altOffice1_land:       { kind: 'host', type: 'altOffice1', sink: -0.5, cutY: null, full: true, holes: 0.58, drowned: false, wealth: 'middle', pods: 3, seed: 4132 },
  ruinPolice:            { kind: 'ruin', type: 'ruinPolice',     seed: 4201 },
  ruinLibrary:           { kind: 'ruin', type: 'ruinLibrary',    seed: 4202 },
  ruinLab:               { kind: 'ruin', type: 'ruinLab',        seed: 4203 },
  ruinBunker:            { kind: 'ruin', type: 'ruinBunker',     seed: 4204 },
  ruinHospital:          { kind: 'ruin', type: 'ruinHospital',   seed: 4205 },
  ruinHotel:             { kind: 'ruin', type: 'ruinHotel',      seed: 4206 },
  ruinGovernment:        { kind: 'ruin', type: 'ruinGovernment', seed: 4207 },
  ruinDrum:              { kind: 'ruin', type: 'ruinDrum',       seed: 4208 },
  ruinCup:               { kind: 'ruin', type: 'ruinCup',        seed: 4209 },
  ruinLinked:            { kind: 'ruin', type: 'ruinLinked',     seed: 4210 }
};

var _YSR_POD_POOLS = {
  poor:   ['hyk_pod_poor_2', 'hyk_pod_poor_1', 'hyk_pod_shop_food', 'hyk_pod_shop_salt', 'hyk_pod_shrine_tides'],
  middle: ['hyk_pod_mid_2', 'hyk_pod_mid_1', 'hyk_pod_shop_chandler', 'hyk_pod_shop_potter', 'hyk_pod_tavern_2', 'hyk_pod_shrine_seagods'],
  rich:   ['hyk_pod_rich_2', 'hyk_pod_rich_1', 'hyk_pod_shop_pearl', 'hyk_pod_shrine_seagods', 'hyk_pod_shop_alchemy']
};
var _YSR_WAY_POOLS = {
  poor: 'hyk_pod_poor_1',
  middle: 'hyk_pod_mid_1',
  rich: 'hyk_pod_rich_1'
};

function _ysrClear() {
  KIT.order.forEach(function (n) { KIT.items[n].length = 0; KIT.meshes[n] = null; });
  if (typeof MARKS !== 'undefined') MARKS.length = 0;
  if (typeof ROOMS !== 'undefined') ROOMS.length = 0;
  if (typeof SPOTS !== 'undefined') SPOTS.length = 0;
  if (typeof HOSTS !== 'undefined') HOSTS.length = 0;
  if (typeof YS_RUINS !== 'undefined') YS_RUINS.length = 0;
  if (typeof HYK_PLACED !== 'undefined') HYK_PLACED.length = 0;
  if (typeof HYK_FOAM !== 'undefined') { HYK_FOAM.geos.length = 0; HYK_FOAM.mesh = null; }
  if (typeof HYK_MESHES !== 'undefined') HYK_MESHES.length = 0;
}

function _ysrDims() {
  var out = {};
  Object.keys(_YSR_SPECS).forEach(function (k) {
    var S = _YSR_SPECS[k];
    if (S.kind === 'host') {
      var T = _YSR_HOST_TYPES[S.type];
      var w = (T ? T.cap * 2 : 96);
      var h = (S.cutY != null ? S.cutY : (T ? T.crownY : 160)) + S.sink;
      out[k] = { w: w, d: w, h: Math.max(24, Math.round(h)), name: k, family: 'ruined-skyscraper', types: ['civic', 'ruin'], wealth: 0.65, variants: 1 };
    } else {
      var RT = (typeof YS_RUIN_TYPES !== 'undefined') ? YS_RUIN_TYPES.find(function (x) { return x.key === S.type; }) : null;
      out[k] = { w: RT ? RT.w : 140, d: RT ? RT.d : 140, h: RT ? RT.h : 65, name: RT ? RT.name : k, family: 'sunk-ruin', types: ['ruin'], wealth: 0.5, variants: 1 };
    }
  });
  return out;
}

function _ysrProto(key, v) {
  var S = _YSR_SPECS[key];
  if (!S) return null;
  var G = new THREE.Group();
  G.name = key + '#' + (v | 0);
  var r0 = REG.length;
  _ysrClear();

  if (S.kind === 'ruin') {
    var RT = YS_RUIN_TYPES.find(function (x) { return x.key === S.type; });
    var bfn = RT && _YSR_BUILDERS[RT.builder];
    if (!RT || !bfn) return null;
    reseed(S.seed);
    ysPlaceRuin(G, { key: RT.key, builder: bfn, x: 0, z: 0, ry: 0, d: 4, sink: 0, holes: 1.25, name: RT.name });
    hykFlush(G);
    kbake(G);
    _ysrClear();
    REG.length = r0;
    G.userData = { key: key, v: 0, w: RT.w, d: RT.d, h: RT.h, doors: [], noAutoDoor: true };
    return G;
  }

  var T = _YSR_HOST_TYPES[S.type];
  var builder = T && _YSR_BUILDERS[T.builder];
  if (!T || !builder) return null;
  var st = KRAND.stream(S.seed);
  var sink = S.sink;
  var top = (S.cutY != null ? S.cutY : T.crownY) + sink;
  var plates = [];
  for (var pk = T.k0 || 0; pk < 400; pk++) {
    var py = T.plate(pk) + sink;
    if (py > top - 4) break;
    var lo = S.drowned ? (T.minY || 7.5) : (sink + (T.lo != null ? T.lo : (/^mid/.test(T.key) ? 4 : 14)));
    if (py < lo) continue;
    plates.push(+py.toFixed(2));
  }

  var podSpecs = [], waySpecs = [];
  var wayKey = _YSR_WAY_POOLS[S.wealth] || 'hyk_pod_mid_1';
  var pool = _YSR_POD_POOLS[S.wealth] || _YSR_POD_POOLS.middle;
  var wantKeys = [wayKey];
  if (S.crown) wantKeys.push(S.crown);
  while (wantKeys.length < (S.pods || 4) + (S.crown ? 1 : 0)) {
    wantKeys.push(pool[st.int(0, pool.length - 1)]);
  }
  var bearings = T.bearings(st, wantKeys.length);
  var baseIdx = S.drowned ? Math.min(plates.length - 1, Math.max(0, Math.round(plates.length * (S.full ? 0.22 : 0.35)))) : 0;
  var stepOff = [0, 2, -1, 3, 1, -2, 4, -3];

  wantKeys.forEach(function (pkey, idx) {
    var D = HYK.defs[pkey];
    if (!D || !plates.length) return;
    var isCrown = (S.crown && pkey === S.crown);
    var qi = Math.max(0, Math.min(plates.length - 1, baseIdx + stepOff[idx % stepOff.length] * (S.full ? 2 : 1)));
    if (isCrown) {
      qi = plates.length - 1;
      while (qi > 0 && T.avoid && T.avoid(plates[qi] - sink, D.h)) qi--;
    } else {
      for (var dd = 0; dd < plates.length; dd++) {
        var found = -1;
        [qi - dd, qi + dd].forEach(function (cand) {
          if (found < 0 && cand >= 0 && cand < plates.length) {
            if (plates[cand] + D.h + 1.5 <= top && !(T.avoid && T.avoid(plates[cand] - sink, D.h))) found = cand;
          }
        });
        if (found >= 0) { qi = found; break; }
      }
    }
    var wy = plates[qi];
    var ang = bearings[idx];
    if (T.crest && !isCrown) {
      var crests = T.crest(wy - sink);
      var free = crests.find(function (c) {
        return !podSpecs.some(function (ep) { return Math.abs(ep.y - wy) < 1.0 && Math.abs(Math.atan2(Math.sin(ep.a - c), Math.cos(ep.a - c))) < 0.5; });
      });
      if (free != null) ang = free;
    }
    var into = !!D.into && (idx === 0 || isCrown);
    podSpecs.push({ key: pkey, a: +ang.toFixed(4), y: wy, level: wy >= 20 ? 'L2' : 'L1', into: into });
    if (into) waySpecs.push({ a: +ang.toFixed(4), y: wy, R: D.w / 2 });
  });

  reseed(S.seed);
  var rAtWorld = function (yw, aw) { return T.rAt(yw - sink, aw); };
  var host = ysPlaceHost(G, {
    key: T.key, builder: builder, x: 0, z: 0, y: sink, ry: 0,
    d: 1, holes: S.holes || 0.55,
    cutY: S.cutY, podium: T.podium, cap: { hw: T.cap },
    rAt: rAtWorld, name: key, floors: T.floors,
    ways: waySpecs, pods: podSpecs, noPlinth: true, ring: 1
  });

  if (host) {
    host.shaped = !!T.shaped;
    host.shelf = !!T.crest;
    host.rec = { top: top, spireY: null };
    if (S.drowned) {
      reseed(S.seed + 500);
      hykTideline(host, { specks: 0, weed: 24 });
      if (HYK_FOAM.mesh && HYK_FOAM.mesh.parent) HYK_FOAM.mesh.parent.remove(HYK_FOAM.mesh);
    }
    // Bake authentic `hyk_pharos_crown` on `skyH_pharos` (plus 1 native crown/plaza feature where named);
    // multi-plate dwelling pods & 857 climbing 3D barnacle colonies are instanced in Godot via shared KHykSdf MultiMeshes!
    podSpecs.forEach(function (ps, pi) {
      if (S.crown && ps.key === S.crown) {
        HYK.placeOn(G, ps.key, host, { y: ps.y, a: ps.a, level: ps.level, into: ps.into, v: pi % 3 });
      }
    });
    // Strip 8-cm `hkBarnB` speck spam from any sub-builder so GLB stays crisp & compact (< 45 MB)
    if (KIT.items.hkBarnB) KIT.items.hkBarnB.length = 0;
  }

  hykFlush(G);
  for (var ci = G.children.length - 1; ci >= 0; ci--) {
    var ch = G.children[ci];
    if (ch.userData && (ch.userData.interior || ch.userData.probeSkip)) {
      G.remove(ch);
    }
  }
  G.traverse(function (o) {
    if (o.userData && o.userData.probeSkip) o.visible = false;
  });
  HYK_MESHES.length = 0;
  kbake(G);
  _ysrClear();
  REG.length = r0;
  var dm = _ysrDims()[key];
  G.userData = { key: key, v: 0, w: dm.w, d: dm.d, h: dm.h, doors: [], noAutoDoor: true };
  return G;
}

return { proto: _ysrProto, dims: _ysrDims, HYK: HYK, MAT: MAT, errors: HYKB_ERRS };
'''

    closure_js = (
        'var YSRB = (function(){' + NL +
        ibundles.HYK_HEAD +
        'var KRAND = _KP_WIN.KRAND || window.KRAND;' + NL +
        'var KHOOK = _KP_WIN.KHOOK || window.KHOOK, KCOLOR = _KP_WIN.KCOLOR || window.KCOLOR;' + NL +
        'var KDOOR = _KP_WIN.KDOOR || window.KDOOR, KGLASS = _KP_WIN.KGLASS || window.KGLASS, KDOOR_LEAF = _KP_WIN.KDOOR_LEAF || window.KDOOR_LEAF;' + NL +
        'var KMAT = _KP_WIN.KMAT || window.KMAT;' + NL +
        'var scene = new THREE.Group();' + NL +
        ibundles.body(before_matlib) +
        ibundles.HYK_SHIM +
        ibundles.body(at_matlib) +
        ruins_logic_js +
        '})();' + NL
    )

    sources = [kp.rel(p) for p in pre_core + ys_files]
    wrap = (
        '/* KRATOR_KITS bundle: %s (export_ys_ruins_glb.py) */%s' % (kit_id, NL) +
        kp.IIFE_OPEN + kp.WINDOW_PROXY_HEAD +
        kp._concat_bound(pre_core) +
        closure_js +
        kp.STAMP_MATS_JS +
        'var _API = { id: %s, name: %s, culture: "ancient", lineage: "vernacular", pack: "ys", dims: YSRB.dims, proto: YSRB.proto, bind: function () { return null; }, trades: {}, errors: YSRB.errors || [] };' % (
            json.dumps(kit_id), json.dumps(spec['name'])
        ) + NL +
        'if (_HOST_ROOT && _HOST_ROOT.KRATOR_KITS && _HOST_ROOT.KRATOR_KITS.register) _HOST_ROOT.KRATOR_KITS.register(%s, _API);' % json.dumps(kit_id) + NL +
        'return _API;' + NL +
        kp.IIFE_CLOSE
    )
    return kp.safe(wrap), sources


HYK_EXTRA_KEYS = [
    'hyk_pearlmongers_guild',
    'hyk_house_rich_1',
    'hyk_house_rich_2',
    'hyk_house_rich_3',
    'hyk_shop_pearl',
    'hyk_shrine_tides',
    'hyk_shrine_seagods',
]


def _seal_ys_hyk_extra(spec):
    kit_id = spec['id']
    base_fs = ibundles.hyk_files()
    kmat_files = [
        os.path.join(ROOT, 'core', 'rand', '08-core-rand.js'),
    ] + [os.path.join(ROOT, 'core', 'materials', 'record', f) for f in ('23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js')]
    sources = [kp.rel(p) for p in kmat_files + base_fs]
    hyk_closure = (
        'var HYKB = (function(){' + NL +
        ibundles.HYK_HEAD +
        'var KRAND = _KP_WIN.KRAND || window.KRAND;' + NL +
        ibundles.body(base_fs[:-1]) +
        ibundles.HYK_SHIM +
        ibundles.body(base_fs[-1:]) +
        ibundles.HYK_TAIL +
        '})();' + NL
    )
    wrap = (
        '/* KRATOR_KITS bundle: %s (export_ys_ruins_glb.py) */%s' % (kit_id, NL) +
        kp.IIFE_OPEN + kp.WINDOW_PROXY_HEAD + kp._concat_bound(kmat_files) + hyk_closure +
        kp.STAMP_MATS_JS +
        'var _YX_KEYS = ' + json.dumps(HYK_EXTRA_KEYS) + ';' + NL +
        'function _yxDims() { var raw = HYKB.dims(), out = {}; _YX_KEYS.forEach(function (k) { if (raw[k]) out[k] = raw[k]; }); return out; }' + NL +
        'function _yxProto(k, v) { if (_YX_KEYS.indexOf(k) < 0) return null; var g = HYKB.proto(k, v | 0, { keepInterior: true }); if (g && g.userData && !Array.isArray(g.userData.doors)) g.userData.doors = []; return g; }' + NL +
        'var _API = { id: %s, name: %s, culture: "hykkousoi", lineage: "vernacular", pack: "ys", dims: _yxDims, proto: _yxProto, bind: function () { return null; }, trades: {}, errors: HYKB.errors || [] };' % (
            json.dumps(kit_id), json.dumps(spec['name'])
        ) + NL +
        'if (_HOST_ROOT && _HOST_ROOT.KRATOR_KITS && _HOST_ROOT.KRATOR_KITS.register) _HOST_ROOT.KRATOR_KITS.register(%s, _API);' % json.dumps(kit_id) + NL +
        'return _API;' + NL +
        kp.IIFE_CLOSE
    )
    return kp.safe(wrap), sources


def main():
    ap = argparse.ArgumentParser(description='Export Ys ruined/cut Ancient skyscrapers & sunk civic ruins GLB pack')
    ap.add_argument('--out', default=os.path.join(ROOT, 'godot', 'data', 'kits'), help='Output kits directory')
    ap.add_argument('--only', default='', help='Optional comma list of prototype keys')
    ap.add_argument('--extra-hyk', action='store_true', help='Export ys-hyk-extra.glb (KRAND Hykkousoi pieces)')
    args = ap.parse_args()

    target_id = 'ys-hyk-extra' if args.extra_hyk else 'ys-ruins'
    target_keys = HYK_EXTRA_KEYS if args.extra_hyk else RUIN_PROTO_KEYS
    spec = {
        'id': target_id,
        'name': 'Ys Hykkousoi KRAND Rich & Guild Pieces' if args.extra_hyk else 'Ys Ruined & Barnacle-Encrusted Ancient Skyscrapers & Sunk Ruins',
        'culture': 'hykkousoi' if args.extra_hyk else 'ancient',
        'lineage': 'vernacular',
        'pack': 'ys',
        'no_void_synth': True,
        'archway_only_doors': True,
        'defaultDoorH': 2.5,
        'access': 'ground',
    }
    kp.KIT_BY_ID[target_id] = spec
    orig_bundle = kp.bundle

    def _patched_bundle(kid):
        if kid == 'ys-ruins':
            return _seal_ys_ruins(spec)
        if kid == 'ys-hyk-extra':
            return _seal_ys_hyk_extra(spec)
        return orig_bundle(kid)

    kp.bundle = _patched_bundle

    base_manifest = json.load(open(kp.MANIFEST_OUT, encoding='utf-8'))
    pieces_dict = {
        k: {'w': 32, 'd': 32, 'h': 24, 'name': k, 'family': 'hykkousoi', 'types': ['civic'], 'wealth': 0.8, 'variants': 1}
        for k in target_keys
    }
    base_manifest['kits'][target_id] = {
        'id': target_id,
        'name': spec['name'],
        'culture': spec['culture'],
        'lineage': 'vernacular',
        'pack': 'ys',
        'pieceCount': len(target_keys),
        'order': target_keys,
        'pieces': pieces_dict,
    }

    with tempfile.NamedTemporaryFile('w', suffix='.json', encoding='utf-8', delete=False) as tf:
        json.dump(base_manifest, tf)
        tmp_manifest = tf.name

    orig_manifest_out = kp.MANIFEST_OUT
    kp.MANIFEST_OUT = tmp_manifest
    try:
        only = [k.strip() for k in args.only.split(',') if k.strip()]
        summary = kp.export_kit_glbs(args.out, [target_id], variants=1, only_keys=only)
        s = summary[target_id]
        print('wrote %s/%s.glb: %d protos, %d tris, %d glTF meshes (%.1f KB)' % (
            args.out, target_id, s['protos'], s['tris'], s['gltfMeshes'], s['bytes'] / 1024.0))
        if s['protos'] < (len(only) if only else len(target_keys)):
            sys.exit('ERROR: expected %d protos, built %d' % (len(only) if only else len(target_keys), s['protos']))
    finally:
        kp.MANIFEST_OUT = orig_manifest_out
        if os.path.exists(tmp_manifest):
            os.remove(tmp_manifest)


if __name__ == '__main__':
    main()

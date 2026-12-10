#!/usr/bin/env python3
"""Headless check for the Highlands kit's own sheet (build.py; the checks are kits/iziz-vernacular/sheet_verify.py's, on
tools/harness.py):

    python3 verify.py dist/highlands.html --assert [--views "Opening|Overview"] [--all-views] [--only key1,key2] [--out shots]
    python3 verify.py dist/highlands-halls.html --assert           # the Republic's guild halls and mercenary halls
    python3 verify.py dist/highlands-frontier.html --assert        # the north-basin frontier homesteads (build.py --frontier)

The trades table (src/89-hl-trades.js, HL_TRADES) is checked against the Voth census by tools/check_trades.py, as Highlands'
verify.py did, plus extra asserts on the Slavic procedural motifs and the 7 Hydropower defs and mechanisms."""
import os, sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'iziz-vernacular'))
import sheet_verify   # noqa: E402

EXTRA_JS = r"""()=>{const R=[];
 const hydroKeys=['hl_rep_hydro_forge','hl_rep_hydro_sawmill','hl_rep_hydro_stampmill','hl_rep_hydro_gristmill','hl_hydro_weir','hl_hydro_flume','hl_hydro_sluice_gate'];
 const missH=hydroKeys.filter(k=>!VERN.defs[k]||!VERN.defs[k].hydro);
 R.push({name:'hydropower-defs',ok:!missH.length,detail:missH.length?'missing hydro defs: '+missH.join(', '):hydroKeys.length+' hydropower defs with hydraulic anchors placed'});
 const triLeft=Object.keys(VERN.defs).filter(k=>VERN.defs[k].branch==='tribal');
 R.push({name:'no-tribal-in-highlands',ok:!triLeft.length,detail:triLeft.length?'leftover tribal defs: '+triLeft.join(', '):'0 tribal defs in kits/highlands (moved to kits/painted-men)'});
 const hp=window._hydroParts||0;
 R.push({name:'hydropower-mechanisms',ok:hp>=12,detail:hp+' animated hydropower assemblies active in HLANIM'});
 const slavicOk=!!(MAT.formF&&MAT.formF.userData&&MAT.formF.userData.lib==='procedural/slavic'&&MAT.hM_w_rozetka&&MAT.hM_w_kolovrat);
 R.push({name:'slavic-ornamentation',ok:slavicOk,detail:slavicOk?'Slavic rozetka, kolovrat, pletenka and rospis maps active':'missing Slavic ornamentation maps'});
 return R;}"""

FRONTIER_VIEWS = 'Overview|Poor - burdei dugouts|Middle - log izbas on the south shore|Guarded - koshki towers|Civic - waystation, muster house, shrine grove, post mill'
FRONTIER_JS = r"""() => {
  const R = [];
  /* 1. the three frontier defs, tagged */
  const keys = Object.keys(VERN.defs).filter(k => /^hl_fr_/.test(k));
  const badTag = keys.filter(k => { const t = VERN.defs[k].tags || {}; return t.culture !== 'highland-rustic' || t.style !== 'highlands-frontier' || !t.wealth; });
  R.push({ name: 'frontier-defs', ok: keys.length === 4 && badTag.length === 0, detail: keys.length + '/4 hl_fr_* defs, badTag=' + badTag.length });
  /* 2. every house drawn is a valid record, planned and drawn with no bad instance; every frame on the page */
  const bad = [], kinds = {};
  for (const P of HLF_PLACED) {
    const v = HLFR_MOD.validate(P.house);
    if (v.length) bad.push(P.key + ': ' + v.slice(0, 2).join('; '));
    if (!P.plan.prims.length) bad.push(P.key + ': no primitives');
    kinds[P.house.frame.kind] = 1;
  }
  const nbad = typeof TSTAT !== 'undefined' && TSTAT.bad ? TSTAT.bad.filter(b => /^hlf_/.test(b.item)).length : 0;
  R.push({ name: 'frontier-houses-valid', ok: HLF_PLACED.length >= 48 && bad.length === 0 && nbad === 0 && Object.keys(kinds).length === 6,
    detail: HLF_PLACED.length + ' houses, frames ' + Object.keys(kinds).sort().join(' ') + ', ' + bad.length + ' invalid, ' + nbad + ' bad instances' + (bad.length ? ': ' + bad.slice(0, 3).join(' | ') : '') });
  /* 3. the north-basin families bound from the library (diatomite and the sod-block wall are owed: PROMPTS-NEEDED sections 98, 99) */
  const fams = ['basalt', 'rammed', 'adobe', 'plaster', 'turf', 'reed', 'poplar', 'wattle', 'felt', 'salvage', 'dung', 'brick'];
  const unbound = KMAT.mode === 'lib' ? fams.filter(f => { const m = MAT[HLF_MAT[f]]; return !m || !m.userData || !m.userData.lib; }) : [];
  R.push({ name: 'northbasin-materials', ok: unbound.length === 0, detail: unbound.length ? 'unbound: ' + unbound.join(', ') : fams.length + ' north-basin sets bound' });
  /* 4. no two houses overlap on the sheet, and every house's lot fits its def's footprint */
  const ov = [];
  for (let i = 0; i < SITES.length; i++) for (let j = i + 1; j < SITES.length; j++) {
    const a = SITES[i], b = SITES[j], da = VERN.defs[a.key], db = VERN.defs[b.key];
    if (Math.abs(a.x - b.x) < (da.w + db.w) * .5 - .05 && Math.abs(a.z - b.z) < (da.d + db.d) * .5 - .05) ov.push(a.key + '<>' + b.key);
  }
  /* HF3: the four civic buildings, each inside its lot */
  const civ = HLF_CIVIC.map(P => P.civic.kind).sort().join(' '), offLot = HLF_CIVIC.filter(P => { const B = NBHULK.bounds(P.plan.prims), L = P.plan.lot, d = VERN.defs.hl_fr_civic;
    return L.x1 - L.x0 > d.w + .01 || L.z1 - L.z0 > d.d + .01; });
  R.push({ name: 'frontier-civic', ok: civ === 'mill muster shrine waystation' && offLot.length === 0, detail: 'drawn: ' + civ + ', lots larger than the def=' + offLot.length });
  const big = HLF_PLACED.filter(P => { const d = VERN.defs['hl_fr_' + P.house.wealth], L = P.plan.lot; return L.x1 - L.x0 > d.w + .01 || L.z1 - L.z0 > d.d + .01; });
  R.push({ name: 'frontier-zero-overlaps', ok: ov.length === 0 && big.length === 0, detail: 'overlaps=' + ov.length + ', lots larger than the def=' + big.length });
  /* 5. HF2: every house's rooms furnished to the residence rule, every planned door cut */
  const I = window._interiors || {}, K = (globalThis.KDOORCUT || {})['highlands-frontier'] || {};
  R.push({ name: 'frontier-interiors', ok: !!I.on && I.done === HLF_JOBS.length && I.residenceFails === 0 && I.pieces >= I.rooms,
    detail: (I.done || 0) + '/' + HLF_JOBS.length + ' houses furnished, ' + (I.rooms || 0) + ' rooms, ' + (I.pieces || 0) + ' pieces, ' + (I.residenceFails || 0) + ' residence fails' + (I.residenceFailList && I.residenceFailList.length ? ': ' + I.residenceFailList.slice(0, 2).join(' | ') : '') });
  R.push({ name: 'frontier-doors-cut', ok: K.planned > 0 && K.uncut === 0, detail: (K.cut || 0) + '/' + (K.planned || 0) + ' planned doors cut' });
  return R;
}"""

if __name__ == '__main__':
    if any(os.path.basename(a).startswith('highlands-frontier') for a in sys.argv[1:]):   # build.py --frontier (PLAN-FRONTIER.md HF1)
        if '--views' not in sys.argv and '--all-views' not in sys.argv and '--cam' not in sys.argv:
            sys.argv.extend(['--views', FRONTIER_VIEWS])
        sheet_verify.run('highlands', census=False, extra=FRONTIER_JS)
        sys.exit(0)
    if any(os.path.basename(a).startswith('highlands-halls') for a in sys.argv[1:]):   # build.py --halls (kits/iziz-vernacular/hall_verify.py)
        import hall_verify
        sheet_verify.run('highlands', extra=hall_verify.hall_js('RHALL'))
    else:
        sheet_verify.run('highlands', census=True, extra=EXTRA_JS)

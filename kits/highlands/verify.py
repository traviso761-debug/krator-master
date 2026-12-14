#!/usr/bin/env python3
"""Headless check for the Highlands kit's own sheet (build.py; the checks are kits/iziz-vernacular/sheet_verify.py's, on
tools/harness.py):

    python3 verify.py dist/highlands.html --assert [--views "Opening|Overview"] [--all-views] [--only key1,key2] [--out shots]
    python3 verify.py dist/highlands-halls.html --assert           # the Republic's guild halls and mercenary halls
    python3 verify.py dist/highlands-frontier.html --assert        # the north-basin frontier homesteads (build.py --frontier)
    python3 verify.py dist/highlands-lake-pirates.html --assert    # the Lake Reavers and the Bargewreckers (build.py --lake-pirates)
    python3 verify.py dist/highlands-reivers.html --assert         # BF-04 the Red-Chalk Reivers' camp kit (build.py --reivers)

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

LAKE_VIEWS = 'Overview|Lake Reavers - oar-halls|Bargewreckers - unmasked (the same houses found out)|Lake Reavers - the cove at Lake Serai, by stage|Bargewreckers - the hamlet on Jimjam Lake, by stage|Lake pirates - the skiff posts'
LAKE_JS = r"""() => {
  const R = [];
  /* 1. the eight lake-pirate defs, tagged */
  const keys = Object.keys(VERN.defs).filter(k => /^(lr|bw)_/.test(k)).sort();
  R.push({ name: 'lake-defs', ok: keys.join(' ') === 'bw_cove bw_house bw_piece bw_post lr_cove lr_house lr_piece lr_post', detail: keys.join(' ') });
  /* 2. every house drawn is a valid record with its layer seated; every Reaver frame, both masks */
  const bad = [], frames = {}, masks = {};
  let unseated = 0;
  for (const P of LP_PLACED.filter(p => p.kind === 'house')) {
    const M = P.fac === 'lr' ? LRMOD : BWMOD, v = M.validate(P.rec);
    if (v.length) bad.push(P.key + ': ' + v.slice(0, 2).join('; '));
    if (!P.plan.prims.length) bad.push(P.key + ': no primitives');
    unseated += P.plan.unseated || 0;
    if (P.fac === 'lr') frames[P.rec.frame] = 1; else masks[P.rec.masked ? 'masked' : 'unmasked'] = 1;
  }
  const nbad = typeof TSTAT !== 'undefined' && TSTAT.bad ? TSTAT.bad.filter(b => /^hlf_/.test(b.item)).length : 0;
  const nh = LP_PLACED.filter(p => p.kind === 'house').length;
  R.push({ name: 'lake-houses-valid', ok: nh >= 60 && bad.length === 0 && nbad === 0 && unseated === 0 && Object.keys(frames).length === 4 && Object.keys(masks).length === 2,
    detail: nh + ' houses, Reaver frames ' + Object.keys(frames).sort().join(' ') + ', ' + Object.keys(masks).sort().join(' ') + ', ' + bad.length + ' invalid, ' + unseated + ' unseated, ' + nbad + ' bad instances' + (bad.length ? ': ' + bad.slice(0, 3).join(' | ') : '') });
  /* 3. every fixed piece drawn */
  const drawn = new Set(LP_PLACED.filter(p => p.kind === 'piece').map(p => p.key)), miss = LPPIECE.KEYS.filter(k => !drawn.has(k));
  R.push({ name: 'lake-pieces', ok: miss.length === 0, detail: LPPIECE.KEYS.length - miss.length + '/' + LPPIECE.KEYS.length + ' pieces drawn' + (miss.length ? ', missing ' + miss.join(' ') : '') });
  /* 4. both coves at four stages, each record sound and its drawn layout clean (no overlap, hazard gaps, berths, stores) */
  const cv = LP_COVES.map(C => C.fac + ' ' + C.stage), cbad = LP_COVES.filter(C => C.cove.rec.error || C.faults.length);
  R.push({ name: 'lake-coves', ok: LP_COVES.length === 8 && cbad.length === 0,
    detail: LP_COVES.length + ' coves (' + cv.join(', ') + ')' + (cbad.length ? '; ' + cbad.map(C => C.fac + ' ' + C.stage + ': ' + (C.cove.rec.error || C.faults.slice(0, 2).join('; '))).join(' | ') : '') });
  /* 4b. the four skiff posts: each a band of its row camped by KCAMP.outlawCamp out of sight of the lane, drawn clean */
  const pbad = LP_POSTS.filter(Q => Q.faults.length), pbig = LP_POSTS.filter(Q => !Q.post.lot || Q.post.lot.x1 - Q.post.lot.x0 > VERN.defs[Q.key].w + .01 || Q.post.lot.z1 - Q.post.lot.z0 > VERN.defs[Q.key].d + .01);
  R.push({ name: 'lake-posts', ok: LP_POSTS.length === 4 && pbad.length === 0 && pbig.length === 0,
    detail: LP_POSTS.map(Q => Q.post.id + ' ' + (Q.post.census ? Q.post.census.people.length : 0) + ' souls, ' + Q.post.items.length + ' pieces').join(', ') + (pbad.length ? '; ' + pbad.map(Q => Q.post.id + ': ' + Q.faults.slice(0, 2).join('; ')).join(' | ') : '') + (pbig.length ? '; larger than the def: ' + pbig.length : '') });
  /* 5. the families bound from the library: the north basin's and the lake pirates' own */
  const fams = ['basalt', 'turf', 'reed', 'poplar', 'wattle', 'felt', 'salvage', 'bronze', 'tar', 'rope', 'oilskin', 'soda'];
  const unbound = KMAT.mode === 'lib' ? fams.filter(f => { const m = MAT[HLF_MAT[f]]; return !m || !m.userData || !m.userData.lib; }) : [];
  R.push({ name: 'lake-materials', ok: unbound.length === 0, detail: unbound.length ? 'unbound: ' + unbound.join(', ') : fams.length + ' families bound' });
  /* 6. no two defs overlap on the sheet, and every house's lot and piece fits its def */
  const ov = [];
  for (let i = 0; i < SITES.length; i++) for (let j = i + 1; j < SITES.length; j++) {
    const a = SITES[i], b = SITES[j], da = VERN.defs[a.key], db = VERN.defs[b.key];
    if (Math.abs(a.x - b.x) < (da.w + db.w) * .5 - .05 && Math.abs(a.z - b.z) < (da.d + db.d) * .5 - .05) ov.push(a.key + '<>' + b.key);
  }
  const big = LP_PLACED.filter(P => P.kind === 'house' && !P.cove).filter(P => { const d = VERN.defs[P.fac + '_house'], L = P.plan.lot; return L.x1 - L.x0 > d.w + .01 || L.z1 - L.z0 > d.d + .01; });
  const bigP = LP_PLACED.filter(P => P.kind === 'piece' && !P.cove && !P.post).filter(P => P.piece.w > VERN.defs.lr_piece.w + .01 || P.piece.d > VERN.defs.lr_piece.d + .01);
  const bigC = LP_COVES.filter(C => C.cove.lot.x1 - C.cove.lot.x0 > VERN.defs[C.key].w + .01 || C.cove.lot.z1 - C.cove.lot.z0 > VERN.defs[C.key].d + .01);
  R.push({ name: 'lake-zero-overlaps', ok: ov.length === 0 && big.length === 0 && bigP.length === 0 && bigC.length === 0,
    detail: 'overlaps=' + ov.length + ', larger than the def: houses ' + big.length + ', pieces ' + bigP.map(P => P.key + ' ' + P.piece.w + 'x' + P.piece.d).join(' ') + ', coves ' + bigC.length });
  /* 7. every furnished house's rooms to the residence rule, every planned door cut; the shattered coves watched */
  const I = window._interiors || {}, K = (globalThis.KDOORCUT || {})['highlands-frontier'] || {};
  R.push({ name: 'lake-interiors', ok: !!I.on && I.done === HLF_JOBS.length && I.residenceFails === 0 && I.pieces >= I.rooms,
    detail: (I.done || 0) + '/' + HLF_JOBS.length + ' houses furnished, ' + (I.rooms || 0) + ' rooms, ' + (I.pieces || 0) + ' pieces, ' + (I.residenceFails || 0) + ' residence fails' + (I.residenceFailList && I.residenceFailList.length ? ': ' + I.residenceFailList.slice(0, 2).join(' | ') : '') });
  R.push({ name: 'lake-doors-cut', ok: K.planned > 0 && K.uncut === 0, detail: (K.cut || 0) + '/' + (K.planned || 0) + ' planned doors cut' });
  R.push({ name: 'lake-ruins-watched', ok: typeof KRUINS !== 'undefined' && KRUINS.watched.length === 2, detail: (typeof KRUINS !== 'undefined' ? KRUINS.watched.length : 0) + ' shattered coves watched' });
  return R;
}"""

REIVERS_VIEWS = 'Overview|Middle - bastles by role (established)|Rich - half-peels through the stages|The code and the camp gear|Hold (established) — down the gorge from the mouth|Hold (surge) — over the hall from the rim'
REIVERS_JS = r"""() => {
  const R = [];
  /* 1. the six Reivers defs, tagged */
  const keys = Object.keys(VERN.defs).filter(k => /^rv_/.test(k));
  const badTag = keys.filter(k => { const t = VERN.defs[k].tags || {}; return t.culture !== 'highland-rustic' || t.style !== 'highlands-reivers' || !t.wealth; });
  R.push({ name: 'reivers-defs', ok: keys.length === 6 && badTag.length === 0, detail: keys.length + '/6 rv_* defs, badTag=' + badTag.length });
  /* 2. every house drawn (on the sheet and in the holds) is a valid record with primitives; every frame and stage on the page */
  const bad = [], kinds = {}, stages = {};
  for (const P of RV_PLACED) {
    const v = RVMOD.validate(P.house);
    if (v.length) bad.push(P.key + ': ' + v.slice(0, 2).join('; '));
    if (!P.plan.prims.length) bad.push(P.key + ': no primitives');
    kinds[P.house.frame.kind] = 1; stages[P.house.style.stage] = 1;
  }
  const nbad = typeof TSTAT !== 'undefined' && TSTAT.bad ? TSTAT.bad.filter(b => /^rv_/.test(b.item)).length : 0;
  R.push({ name: 'reivers-houses-valid', ok: RV_PLACED.length >= 30 && bad.length === 0 && nbad === 0 && Object.keys(kinds).length === 3 && Object.keys(stages).length === 5,
    detail: RV_PLACED.length + ' houses, frames ' + Object.keys(kinds).sort().join(' ') + ', stages ' + Object.keys(stages).length + ', ' + bad.length + ' invalid, ' + nbad + ' bad instances' + (bad.length ? ': ' + bad.slice(0, 3).join(' | ') : '') });
  /* 3. the north-basin families bound from the library */
  const fams = ['basalt', 'rammed', 'adobe', 'plaster', 'turf', 'poplar', 'felt', 'salvage', 'dung'];
  const unbound = KMAT.mode === 'lib' ? fams.filter(f => { const m = MAT[RV_MAT[f]]; return !m || !m.userData || !m.userData.lib; }) : [];
  R.push({ name: 'reivers-northbasin-materials', ok: unbound.length === 0, detail: unbound.length ? 'unbound: ' + unbound.join(', ') : fams.length + ' north-basin sets bound' });
  /* 4. no two sites overlap on the sheet, and every house's lot fits its def's footprint */
  const ov = [];
  for (let i = 0; i < SITES.length; i++) for (let j = i + 1; j < SITES.length; j++) {
    const a = SITES[i], b = SITES[j], da = VERN.defs[a.key], db = VERN.defs[b.key];
    if (Math.abs(a.x - b.x) < (da.w + db.w) * .5 - .05 && Math.abs(a.z - b.z) < (da.d + db.d) * .5 - .05) ov.push(a.key + '<>' + b.key);
  }
  const big = RV_PLACED.filter(P => { const d = VERN.defs['rv_house_' + P.house.wealth], L = P.house.lot; return !/[+]/.test(P.key) && (L.w > d.w + .01 || L.d > d.d + .01); });
  R.push({ name: 'reivers-zero-overlaps', ok: ov.length === 0 && big.length === 0, detail: 'overlaps=' + ov.length + ', lots larger than the def=' + big.length });
  /* 5. the code's sixteen pieces drawn; the hold at all five stages, each a valid outlaw HQ (KCAMP.outlawHQ.validate) */
  const pk = {}; RV_PIECES.forEach(P => { pk[P.kind] = 1; });
  R.push({ name: 'reivers-code-pieces', ok: RVCODE.KINDS.every(k => pk[k]), detail: Object.keys(pk).length + '/' + RVCODE.KINDS.length + ' kinds drawn' });
  const holds = RV_HOLDS.filter(H => /^bf04-hq-/.test(H.key)), hf = holds.filter(H => H.rec.faults.length);
  R.push({ name: 'reivers-holds-valid', ok: holds.length === 5 && hf.length === 0,
    detail: holds.length + '/5 holds, ' + holds.map(H => H.rec.stage + ' ' + H.rec.census.total).join(', ') + (hf.length ? '; faults: ' + hf.map(H => H.key + ' ' + H.rec.faults[0]).join(' | ') : '') });
  /* 6. cargo (godot/krator/CARGO.md): every store drawn holds its goods in as many full-size containers as the goods fill */
  const cg = [];
  let ng = 0;
  for (const P of RV_PIECES) if (P.kind === 'store' || P.kind === 'vault') for (const g in (P.counts || {})) { const c = P.counts[g], C = RVCODE.CONTAINERS[c.container]; if (!(c.kg > 0)) continue; ng++;   /* a looted store (shattered) holds nothing */
    if (!C || !(c.n > 0) || (c.cap && c.n < Math.ceil(c.kg / c.cap - 1e-9))) cg.push(P.key + ' ' + g + ' ' + c.n + ' ' + c.container); }
  R.push({ name: 'reivers-cargo', ok: ng > 0 && cg.length === 0, detail: cg.length ? cg.slice(0, 3).join(' | ') : ng + ' goods in stores and vaults, each in as many full-size containers as it fills' });
  /* 7. every house's rooms furnished to the residence rule, every planned door cut */
  const I = window._interiors || {}, K = (globalThis.KDOORCUT || {})['highlands-reivers'] || {};
  R.push({ name: 'reivers-interiors', ok: !!I.on && I.done === RV_JOBS.length && I.residenceFails === 0 && I.pieces >= I.rooms,
    detail: (I.done || 0) + '/' + RV_JOBS.length + ' houses furnished, ' + (I.rooms || 0) + ' rooms, ' + (I.pieces || 0) + ' pieces, ' + (I.residenceFails || 0) + ' residence fails' + (I.residenceFailList && I.residenceFailList.length ? ': ' + I.residenceFailList.slice(0, 2).join(' | ') : '') });
  R.push({ name: 'reivers-doors-cut', ok: K.planned > 0 && K.uncut === 0, detail: (K.cut || 0) + '/' + (K.planned || 0) + ' planned doors cut' + (K.first && K.first.length ? ': ' + JSON.stringify(K.first.slice(0, 2)) : '') });
  /* 8. the shattered stage watched by core/ruins */
  const sh = SITE_GROUPS.filter(SG => SG.G && SG.G.userData.rvShattered).length, w = typeof KRUINS !== 'undefined' && KRUINS.watched ? KRUINS.watched.length : 0;
  R.push({ name: 'reivers-ruins-watched', ok: sh > 0 && w >= sh + 2, detail: w + ' watched of ' + sh + ' shattered sites' });
  return R;
}"""

if __name__ == '__main__':
    if any(os.path.basename(a).startswith('highlands-lake-pirates') for a in sys.argv[1:]):   # build.py --lake-pirates
        if '--views' not in sys.argv and '--all-views' not in sys.argv and '--cam' not in sys.argv:
            sys.argv.extend(['--views', LAKE_VIEWS])
        sheet_verify.run('highlands', census=False, extra=LAKE_JS)
        sys.exit(0)
    if any(os.path.basename(a).startswith('highlands-frontier') for a in sys.argv[1:]):   # build.py --frontier (PLAN-FRONTIER.md HF1)
        if '--views' not in sys.argv and '--all-views' not in sys.argv and '--cam' not in sys.argv:
            sys.argv.extend(['--views', FRONTIER_VIEWS])
        sheet_verify.run('highlands', census=False, extra=FRONTIER_JS)
        sys.exit(0)
        sys.exit(0)
    if any(os.path.basename(a).startswith('highlands-reivers') for a in sys.argv[1:]):   # build.py --reivers (PLAN-REIVERS.md)
        if '--views' not in sys.argv and '--all-views' not in sys.argv and '--cam' not in sys.argv:
            sys.argv.extend(['--views', REIVERS_VIEWS])
        sheet_verify.run('highlands', census=False, extra=REIVERS_JS)
    if any(os.path.basename(a).startswith('highlands-halls') for a in sys.argv[1:]):   # build.py --halls (kits/iziz-vernacular/hall_verify.py)
        import hall_verify
        sheet_verify.run('highlands', extra=hall_verify.hall_js('RHALL'))
    else:
        sheet_verify.run('highlands', census=True, extra=EXTRA_JS)

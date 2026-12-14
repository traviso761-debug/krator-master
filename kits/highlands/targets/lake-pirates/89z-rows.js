// TARGET: lake-pirates — PF-07 the Lake Reavers of Lake Serai and PF-08 the Bargewreckers of Jimjam's Lake (kits/highlands/
// build.py --lake-pirates; PLAN-LAKE-REAVERS.md, PLAN-BARGEWRECKERS.md). [G data]. LRMOD and BWMOD houses (frontier houses
// re-dressed for the lake, 88p-hl-lr / 88p-hl-bw) drawn by LPPLAN; the fixed pieces (LPPIECE); and each faction's cove at
// four stages (LPCOVE on core/camp's KCAMP.pirateCove).

const SHEET = {
  title: 'Lake Pirates: the Lake Reavers and the Bargewreckers',
  build: 'highlands-lake-pirates',
  ground: 'meadow',
  groundRepeat: 400,
  haze: 0.0004,
  gap: 6,
  owns: function (k) { return /^(lr|bw)_/.test(k); },
  panes: [],
  budget: { showcase: { tris: 2500000, calls: 500 } },
  rows: []
};
(function () {
  const four = [0, 1, 2, 3];
  const LRF = { bothy: 'Bothy', sodahouse: 'Soda house', stubtower: 'Stub tower', oarhall: 'Oar-hall' };
  for (const f in LRF) SHEET.rows.push({ family: 'Lake Reavers - ' + LRF[f].toLowerCase() + 's',
    keys: (f === 'oarhall' ? [0, 1, 2] : four).map(function (v) { return { key: 'lr_house', o: { frame: f, v: v }, label: LRF[f] + ' #' + v }; }) });
  const LRP = ['lr_naust', 'lr_tenthshed', 'lr_hostagehulk', 'lr_wardbooth', 'lr_discfoundry', 'lr_mastlook', 'lr_landing'];
  const LRP2 = ['lr_wardpost', 'lr_seasonstone', 'lr_steelyard', 'lr_drowningstone', 'lr_sodapans', 'lr_mooring'];
  SHEET.rows.push({ family: 'Lake Reavers - the cove pieces', keys: LRP.map(function (k) { return { key: 'lr_piece', o: { key: k }, label: k }; }) });
  SHEET.rows.push({ family: 'Lake Reavers - the cove pieces, the shore and the skerry', keys: LRP2.map(function (k) { return { key: 'lr_piece', o: { key: k }, label: k }; }) });
  for (const m of [true, false]) SHEET.rows.push({ family: 'Bargewreckers - ' + (m ? 'masked (what the shore sees)' : 'unmasked (the same houses found out)'),
    keys: ['poor', 'poor', 'middle', 'middle', 'rich'].map(function (w, i) { return { key: 'bw_house', o: { wealth: w, v: i % 2, masked: m, stage: m ? 'established' : 'unmasked' }, label: w + (m ? ' masked' : ' unmasked') }; }) });
  const BWP = ['bw_jetty', 'bw_reedberth', 'bw_sinkpen', 'bw_fishpen', 'bw_breakyard', 'bw_saltshed', 'bw_tells', 'bw_thingring'];
  const BWP2 = ['bw_smokehouse', 'bw_smokeforge', 'bw_cellar_face', 'bw_cellarvault', 'bw_chapelbell', 'bw_belfry', 'bw_netloft', 'bw_armsloft'];
  SHEET.rows.push({ family: 'Bargewreckers - the hamlet pieces', keys: BWP.map(function (k) { return { key: 'bw_piece', o: { key: k }, label: k }; }) });
  SHEET.rows.push({ family: 'Bargewreckers - faces and what they hide', keys: BWP2.map(function (k) { return { key: 'bw_piece', o: { key: k }, label: k }; }) });
  SHEET.rows.push({ family: 'Lake Reavers - the cove at Lake Serai, by stage',
    keys: ['established', 'foothold', 'surge', 'shattered'].map(function (s, v) { return { key: 'lr_cove', o: { stage: s, v: v }, label: s }; }) });
  SHEET.rows.push({ family: 'Bargewreckers - the hamlet on Jimjam Lake, by stage',
    keys: ['established', 'unmasked', 'surge', 'shattered'].map(function (s, v) { return { key: 'bw_cove', o: { stage: s, v: v }, label: s === 'established' ? 'established (masked)' : s }; }) });
  SHEET.rows.push({ family: 'Lake pirates - the skiff posts',
    keys: [{ key: 'lr_post', o: { v: 0 }, label: 'Reavers, the Lifeline narrows' }, { key: 'lr_post', o: { v: 1 }, label: 'Reavers, off the delta' },
           { key: 'bw_post', o: { v: 0 }, label: 'Bargewreckers, below Broadknuckle' }, { key: 'bw_post', o: { v: 1 }, label: 'Bargewreckers, the west reeds' }] });
})();

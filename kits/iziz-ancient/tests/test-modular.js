#!/usr/bin/env node
/* kits/iziz-ancient/tests/test-modular.js: IZANC_MOD procedural Ancient Iziz modular test (30,000 seeds).
   Checks:
     - 10,000 seeds x 3 scale tiers ('low', 'midrise', 'sky_sm') = 30,000 buildings keep every IZANC_MOD & KMODHOUSE rule;
     - exact storey/height/lot bands:
         low     (2-3 st,  8-14 m, 14-24 m lot),
         midrise (4-8 st, 16-32 m, 18-28 m lot),
         sky_sm  (9-18 st, 34-68 m, 22-36 m lot; 10-16 st on undulant_flatiron);
     - all 14 procedural Ancient Iziz massing kinds are rolled;
     - wealth aliases ('low'=='poor', 'midrise'=='middle', 'sky_sm'=='rich');
     - all 4 lifecycle modes ('rehab' default, 'reclaimed', 'intact', 'ruined') + mini_tripod_tower market rule;
     - determinism, JSON purity, order-free PRESET_POLICIES.iziz_ancient_ward detailMix grafts, and T.neg negatives. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const KMH = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.KMODHOUSE = KMH;
require(path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js'));
const ANC = require(path.join(__dirname, '..', 'src', '88p-anc-mod-record.js'));

const N = +process.argv[2] || 10000;
const sound = H => ANC.validate(H).length === 0;

const BANDS = {
  low:     { st: [2, 3],  h: [8, 14],  lot: [14, 24], kinds: ANC.LOW_KINDS },
  midrise: { st: [4, 8],  h: [16, 32], lot: [18, 28], kinds: ANC.MID_KINDS },
  sky_sm:  { st: [9, 18], h: [34, 68], lot: [22, 36], kinds: ANC.SKY_KINDS }
};

for (const tier of ['low', 'midrise', 'sky_sm']) {
  const B = BANDS[tier];
  const bad = [], bandBad = [], sigs = new Set(), kinds = {};
  let first = 0;
  for (let i = 0; i < N; i++) {
    const H = ANC.house({ wealth: tier, seed: (1000037 * i + 73) >>> 0, id: tier + '-' + i });
    const v = ANC.validate(H);
    if (v.length && bad.length < 5) bad.push(i + ': ' + v.slice(0, 3).join('; '));
    else if (v.length) bad.push(null);
    const F = H.frame, L = H.lot;
    if (F.storeys < B.st[0] || F.storeys > B.st[1] || F.height < B.h[0] || F.height > B.h[1] ||
        L.w < B.lot[0] || L.w > B.lot[1] || L.d < B.lot[0] || L.d > B.lot[1]) {
      if (bandBad.length < 5) bandBad.push(`${i}(${F.kind}): st=${F.storeys} h=${F.height} lot=${L.w}x${L.d}`);
    }
    sigs.add(ANC.signature(H));
    if (i === Math.min(N, 1000) - 1) first = sigs.size;
    kinds[F.kind] = (kinds[F.kind] || 0) + 1;
  }
  T.ok(`${tier}: all ${N} buildings keep every rule`, bad.length === 0, bad.filter(Boolean).join(' | '));
  T.ok(`${tier}: 100% obey storey (${B.st[0]}-${B.st[1]}), height (${B.h[0]}-${B.h[1]} m) & lot (${B.lot[0]}-${B.lot[1]} m) bands`,
    bandBad.length === 0, bandBad.join(' | '));
  const missing = B.kinds.filter(k => !kinds[k]);
  T.ok(`${tier}: rolls all ${B.kinds.length} Ancient massing kinds`, missing.length === 0, JSON.stringify(kinds));
  const N1 = Math.min(N, 1000);
  T.ok(`${tier}: variety (${first}/${N1} distinct)`, first > N1 * 0.08, `${first}/${N1}`);
}

/* Default mode ('rehab'), wealth aliases, determinism & JSON round-trip */
const HDef = ANC.house({ wealth: 'midrise', seed: 10277, id: 'anc-10277' });
T.ok("default o.mode is 'rehab'", HDef.style.mode === 'rehab', HDef.style.mode);
T.ok('wealth aliases (low/poor, midrise/middle, sky_sm/rich) match identically',
  JSON.stringify(ANC.house({ wealth: 'low', seed: 91, id: 'a' })) === JSON.stringify(ANC.house({ wealth: 'poor', seed: 91, id: 'a' })) &&
  JSON.stringify(ANC.house({ wealth: 'midrise', seed: 91, id: 'b' })) === JSON.stringify(ANC.house({ wealth: 'middle', seed: 91, id: 'b' })) &&
  JSON.stringify(ANC.house({ wealth: 'sky_sm', seed: 91, id: 'c' })) === JSON.stringify(ANC.house({ wealth: 'rich', seed: 91, id: 'c' })));
T.ok('deterministic & plain JSON round-trip',
  JSON.stringify(HDef) === JSON.stringify(ANC.house({ wealth: 'midrise', seed: 10277, id: 'anc-10277' })) &&
  JSON.stringify(JSON.parse(JSON.stringify(HDef))) === JSON.stringify(HDef));

/* All 4 lifecycle modes ('rehab', 'reclaimed', 'intact', 'ruined') + mini_tripod_tower market check */
let modeOk = 0, modeTot = 0, tripodMkt = 0, tripodHit = 0;
for (const mode of ['rehab', 'reclaimed', 'intact', 'ruined']) {
  for (let i = 0; i < 300; i++) {
    const tier = ['low', 'midrise', 'sky_sm'][i % 3];
    const H = ANC.house({ wealth: tier, seed: 5000 + i, mode });
    modeTot++;
    const ixOk = mode === 'ruined' ? H.interior === null : H.interior !== null;
    if (ANC.validate(H).length === 0 && H.style.mode === mode && ixOk) modeOk++;
    if (H.frame.kind === 'mini_tripod_tower' && (mode === 'rehab' || mode === 'reclaimed')) {
      tripodHit++;
      if (H.slots['dress.0'] === 'dress_tripod_market') tripodMkt++;
    }
  }
}
T.ok('all 4 lifecycle modes (rehab, reclaimed, intact, ruined) validate across 1200 draws',
  modeOk === modeTot, `${modeOk}/${modeTot}`);
T.ok('mini_tripod_tower in rehab/reclaimed always hangs dress_tripod_market',
  tripodHit > 10 && tripodMkt === tripodHit, `${tripodMkt}/${tripodHit}`);

/* Order-free cross-kit grafts on rehab/reclaimed, and zero settler grafts on intact/ruined */
const dm = KMH.PRESET_POLICIES.iziz_ancient_ward.detailMix;
let orderFree = 0, graftHits = 0, graftValid = 0, cleanIntactRuin = 0;
for (let i = 0; i < 450; i++) {
  const tier = ['low', 'midrise', 'sky_sm'][i % 3];
  const mode = i % 2 === 0 ? 'rehab' : 'reclaimed';
  const hp = ANC.house({ wealth: tier, seed: 8000 + i, mode });
  const hg = ANC.house({ wealth: tier, seed: 8000 + i, mode, detailMix: dm });
  if (JSON.stringify(hp.frame) === JSON.stringify(hg.frame) && JSON.stringify(hp.slots) === JSON.stringify(hg.slots)) orderFree++;
  graftHits += Object.keys(hg.grafts).length;
  if (ANC.validate(hg).length === 0) graftValid++;
  const hi = ANC.house({ wealth: tier, seed: 8000 + i, mode: 'intact', detailMix: dm });
  const hr = ANC.house({ wealth: tier, seed: 8000 + i, mode: 'ruined', detailMix: dm });
  if (Object.keys(hi.grafts).length === 0 && Object.keys(hr.grafts).length === 0 && sound(hi) && sound(hr)) cleanIntactRuin++;
}
T.ok('PRESET_POLICIES.iziz_ancient_ward detailMix grafts are order-free and valid on rehab/reclaimed',
  orderFree === 450 && graftValid === 450 && graftHits > 40,
  `orderFree=${orderFree}, valid=${graftValid}, grafts=${graftHits}`);
T.ok('intact & ruined modes suppress settler grafts even under detailMix',
  cleanIntactRuin === 450, `${cleanIntactRuin}/450`);

/* Negatives: storey/height bands, lifecycle modes, tripod market, grafts & locked slots */
const HL = ANC.house({ wealth: 'low', seed: 19 });
const HM = ANC.house({ wealth: 'midrise', seed: 29 });
const HS = ANC.house({ wealth: 'sky_sm', seed: 37 });
const HIntact = ANC.house({ wealth: 'midrise', seed: 29, mode: 'intact' });
let HTripod = null;
for (let s = 1; s < 500 && !HTripod; s++) {
  const c = ANC.house({ wealth: 'sky_sm', seed: s, mode: 'rehab' });
  if (c.frame.kind === 'mini_tripod_tower') HTripod = c;
}

const badLowSt = JSON.parse(JSON.stringify(HL)); badLowSt.frame.storeys = 5;
T.neg('low-rise with 5 storeys is refused', sound, badLowSt, HL);

const badMidH = JSON.parse(JSON.stringify(HM)); badMidH.frame.height = 35.2;
T.neg('midrise exceeding 32 m height is refused', sound, badMidH, HM);

const badSkySt = JSON.parse(JSON.stringify(HS)); badSkySt.frame.storeys = 7;
T.neg('sky_sm with 7 storeys (< 9) is refused', sound, badSkySt, HS);

T.neg('unknown lifecycle mode is refused', sound,
  ANC.edit(HM, { style: 'mode', value: 'vaporized' }), HM);

T.neg('ruin talus/vines dressing on intact Ancient shell is refused', sound,
  ANC.edit(HIntact, { slot: 'dress.0', part: 'dress_ruin_talus_vines' }), HIntact);

T.neg('mini_tripod_tower in rehab without dress_tripod_market is refused', sound,
  ANC.edit(HTripod, { slot: 'dress.0', part: 'dress_rehab_tarps' }), HTripod);

T.neg('settler graft forced onto intact Ancient shell is refused', sound,
  ANC.edit(HIntact, { graft: 'G.awning', part: 'iziz-vernacular:orange_awning' }),
  ANC.edit(HM, { graft: 'G.awning', part: 'iziz-vernacular:orange_awning' }));

T.neg('grafting locked slot F.crown is refused', sound,
  ANC.edit(HS, { graft: 'F.crown', part: 'iziz-vernacular:orange_awning' }), HS);

T.neg('grafting colonial Marr reja onto Ancient Iziz shell is refused', sound,
  ANC.edit(HM, { graft: 'G.window_grill', part: 'marr:reja_belly' }),
  ANC.edit(HM, { graft: 'G.window_grill', part: 'pylon:hex_bezel' }));

T.done();

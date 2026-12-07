/* ================================================================= BLAKHED CAMERA VIEWS
   [G data] Curated inspection and acceptance views across Blakhed's 4-ring Fellgang market town, Market Truce Sanctuary,
   revamped Dalab Mission + DMOD & Healers' Clinic, Golden Tears + XMOD compound, Icegarth, Ropewalk, Fairfell, 9-circle
   Winterings campground, Folds, Stairhead gin-wheels, Dalab Toll Post, and Blak Riba gorge falls.
   Strictly alphanumeric, spaces, and hyphens in view keys (tools/check_views.py). */

(function () {
  for (const k in VIEWS) delete VIEWS[k];
  const T = BK_TOWN, Wm = T.frame.W;
  const bkEye = (x, z, tx, tz, dy, ty) => [x, terrainH(x, z) + 1.7 + bkD(dy, 0), z, tx, terrainH(tx, tz) + bkD(ty, 3), tz];
  const V = {};

  V['Overview'] = (() => {
    const e = Wm(-140, 1120), t = Wm(40, 15);
    return [e[0], terrainH(e[0], e[1]) + 370, e[1], t[0], terrainH(t[0], t[1]) + 8, t[1]];
  })();
  { const e = Wm(-49, 14), t = Wm(10, -2); V['The Market'] = bkEye(e[0], e[1], t[0], t[1], 1.1, 2.2); }
  { const e = Wm(96, 62), t = T.DALAB.c; V['The Dalab mission'] = bkEye(e[0], e[1], t[0], t[1], 22, 4); }
  {
    const dg = BK_PLAN && BK_PLAN.records.find(r => r.key === 'fg-dugout-icehouse' && r.quarter === 'market');
    if (dg) {
      const c = Math.cos(dg.ry), s = Math.sin(dg.ry), ex = dg.x + 3.5 * c + 14.5 * s, ez = dg.z - 3.5 * s + 14.5 * c;
      V['The dugout ice-house'] = bkEye(ex, ez, dg.x, dg.z, 1.5, 1.6);
    }
  }
  {
    const a = BK_GROUND.river.along(BK_GROUND.river.sPin + 510, 355), b = BK_GROUND.river.along(BK_GROUND.river.sPin + 890, 175);
    V['The Icegarth'] = bkEye(a.x, a.z, b.x, b.z, 15, 0);
  }
  {
    const r = T.ropewalk, a = BK_GROUND.river.along(r[0] - 32, 142), b = BK_GROUND.river.along(r[0] + 155, 82);
    V['The Ropewalk'] = bkEye(a.x, a.z, b.x, b.z, 4.5, 0);
  }
  { const F = T.FAIR; V['The Fairfell'] = bkEye(F.c[0] - 55, F.c[1] - 175, F.c[0], F.c[1], 10, 0); }
  {
    const cp = BK_PLAN && BK_PLAN.camps && BK_PLAN.camps[0];
    if (cp) {
      const ex = cp.x + cp.way[0] * (cp.R + 9.5), ez = cp.z + cp.way[1] * (cp.R + 9.5);
      V['The Winterings'] = bkEye(ex, ez, cp.x, cp.z, 2.4, 1.2);
    } else {
      const W0 = T.WINTER;
      V['The Winterings'] = bkEye(W0.c[0] + 95, W0.c[1] - 150, W0.c[0], W0.c[1], 8, 0);
    }
  }
  { const e = Wm(-415, 12), t = Wm(-295, 10); V['The Folds'] = bkEye(e[0], e[1], t[0], t[1], 7, 0); }
  { const C = T.TEARS.c, e = Wm(468, 175); V['The Golden Tears'] = bkEye(e[0], e[1], C[0], C[1], 16, 4); }

  if (BK_PLAN) {
    const dh = BK_PLAN.records.find(r => r.key === 'fg-doublehall');
    const rec = dh && typeof BK_TOWN_RECS !== 'undefined' && BK_TOWN_RECS[dh.id];
    if (dh) {
      const c = Math.cos(dh.ry), s = Math.sin(dh.ry), y = rec ? rec.y : terrainH(dh.x, dh.z);
      V['Inside the double hall'] = [dh.x + 8 * c - 1.4 * s, y + 1.75, dh.z - 8 * s - 1.4 * c, dh.x - 7 * c - 0.8 * s, y + 1.6, dh.z + 7 * s - 0.8 * c];
    }
    const sr = BK_PLAN.records.find(r => r.key === 'xa_serai');
    if (sr) {
      const c = Math.cos(sr.ry), s = Math.sin(sr.ry), y = bkD(sr.floorY, terrainH(sr.x, sr.z)) + 0.35;
      V['Inside the caravanserai court'] = [sr.x + 6 * c + 8 * s, y + 1.8, sr.z - 6 * s + 8 * c, sr.x - 4 * c - 12 * s, y + 2.6, sr.z + 4 * s - 12 * c];
    }
    const hl = BK_PLAN.records.find(r => r.key === 'dalab_healers');
    if (hl) {
      const c = Math.cos(hl.ry), s = Math.sin(hl.ry);
      V['Dalab healers and biogel court'] = bkEye(hl.x + 2 * c + 24 * s, hl.z - 2 * s + 24 * c, hl.x, hl.z, 2.8, 3.0);
    }
  }
  { const C = T.CAIRN; V['The cairn hall'] = bkEye(C[0] - 16, C[1] + 22, C[0], C[1], 2.2, 1.8); }
  if (BK_RINGS) {
    const H = BK_RINGS.hoists[0], R = BK_GROUND.river, a = R.along(R.sLip - 900, 420);
    V['The Stairhead'] = bkEye(a.x, a.z, H.x, H.z, 30, 0);
    const t = BK_TOLL[1] || BK_TOLL[0];
    if (t) V['The toll post'] = bkEye(t.x - 68, t.z + 62, t.x + 15, t.z - 25, 14, 2);
    const b = R.along(R.sLip + 2600, 500);
    V['The falls from below'] = [b.x, terrainH(b.x, b.z) + 120, b.z, H.x, H.y, H.z];
  }
  {
    const a = BK_GROUND.river.along(BK_GROUND.river.sPin - 950, -220), b = BK_GROUND.river.along(BK_GROUND.river.sPin, 120);
    V['Over the ford'] = bkEye(a.x, a.z, b.x, b.z, 18, 0);
  }
  V['Down the river to the rim'] = (() => {
    const e = Wm(340, -240);
    return [e[0], terrainH(e[0], e[1]) + 175, e[1], 17000, 1500, -17000];
  })();

  Object.assign(VIEWS, V);
})();

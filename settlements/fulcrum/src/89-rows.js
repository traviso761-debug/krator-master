// prefix: fu
// ================================================================= FULCRUM - the ground hook and the views ([G data])
// View names hold no apostrophe and no colon (tools/check_views.py, VIEW-NAME).
const TITLE = KIT.title;
const FAMILIES = [];

terrainH = function (x, z) { return FU.h(x, z); };

/* [eye x, y, z, target x, y, z], in the city's coordinates */
const FU_VIEWS = (function () {
  var c = FU.ward.c, L = FU.landings[0], T = null, M = null, i;
  for (i = 0; i < FU.F.sites.length; i++) { if (FU.F.sites[i].key === 'et_tower_suite') T = FU.F.sites[i]; if (FU.F.sites[i].key === 'et_market_hall') M = FU.F.sites[i]; }
  var br = FU.bridges.filter(function (b) { return b.kind === 'ward'; })[1] || FU.bridges[0];
  /* a street: the point of the ward farthest from every lot's centre (the gap between combs), clear of the quays */
  var st = [c[0], c[1]], best = -1, x, z, d, m;
  for (z = FU.box[1]; z <= FU.box[3]; z += 3) for (x = FU.box[0]; x <= FU.box[2]; x += 3) {
    if (!FU.inWard(x, z) || FU.edge(x, z) < 14) continue;
    m = 1e9;
    for (i = 0; i < FU.S.lots.length; i++) { var L0 = FU.S.lots[i]; if (L0.ward !== FU.WARD) continue; d = Math.hypot(L0.x - x, L0.z - z); if (d < m) m = d; }
    if (m > best) { best = m; st = [x, z]; }
  }
  var look = T || M || { x: c[0], z: c[1] }, ld = Math.hypot(look.x - st[0], look.z - st[1]) || 1;
  var V = {
    'Overview': [c[0] + 60, 250, c[1] + 470, c[0], 0, c[1] + 95],
    'From the First Water': [c[0] - 40, 70, c[1] - 150, c[0], 6, c[1] + 110],
    'The landing and the market': [L.x + 40, 16, L.z - 34, (M || L).x, 8, (M || L).z],
    'A comb street': [st[0], 1.7, st[1], st[0] + (look.x - st[0]) / ld * 30, 6, st[1] + (look.z - st[1]) / ld * 30],
    'Ward canal and bridge': [br.x + 34, 9, br.z - 26, br.x, 1.5, br.z]
  };
  var D = null; for (i = 0; i < FU.F.sites.length; i++) if (FU.F.sites[i].kind === 'block') { if (!D || FU.F.sites[i].z < D.z) D = FU.F.sites[i]; }
  if (D) V['A dense comb'] = [D.x + 30, 30, D.z - 62, D.x - 6, 4, D.z + 12];
  var Gr = null; for (i = 0; i < FU.F.sites.length; i++) if (FU.F.sites[i].key === 'et_mod_granary') Gr = FU.F.sites[i];
  if (Gr) { var gd = Math.hypot(L.x - Gr.x, L.z - Gr.z) || 1, gx = (L.x - Gr.x) / gd, gz = (L.z - Gr.z) / gd;
    V['The granary from the landing'] = [Gr.x + gx * 46 + gz * 14, 15, Gr.z + gz * 46 - gx * 14, Gr.x, 7, Gr.z]; }
  if (T) V['The suite tower'] = [T.x + 58, 26, T.z + 64, T.x, 22, T.z];
  return V;
})();

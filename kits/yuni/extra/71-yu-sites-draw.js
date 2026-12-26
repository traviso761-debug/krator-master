/* ==================== kits/yuni extra 71: the sites drawn from their records (build.py --sites only) ====================
   YSITES (59s, [G data]) decides where everything stands; this draws it and decides nothing. Each site is laid south of the
   pieces' rows at its own origin (site x east, z south: the sheet's north is -z), every piece built by the engine
   (53-assets.js buildAsset) so it registers itself in core/tags with its doors as KDOOR records; each site a row of the
   sheet's select (items marked `site`), and its ground painted on a plane of its own over the sheet's (packed yards, the
   parade, the road, trampled ground at the well), from the records only. */
var YS_SITES = { list: [], origin: {}, problems: {} };
(function(){
  var z = (SHEET_ROWS.length ? SHEET_ROWS[SHEET_ROWS.length-1].z1 : 0) + 90;
  var plan = [{ S: YSITES.rangerHQ(), ox: 30 }, { S: YSITES.lasso(), ox: 0 }, { S: YSITES.upsprings(), ox: 0 }, { S: YSITES.downback(), ox: 0 },
    { S: YSITES.spindleFan(), ox: 0 },   /* S2 and S3, 2026-12-21 */
    { S: YSITES.darling(), ox: 0 }, { S: YSITES.ostrukh(), ox: 0 }, { S: YSITES.sistaRiba(), ox: 0 }, { S: YSITES.bissa(), ox: 0 },
    { S: YSITES.pitHead(), ox: 0 }];   /* S4 to S6, 2026-12-21 */
  plan.forEach(function(P){
    var S = P.S, b = { x0: 1e9, x1: -1e9, z0: 1e9, z1: -1e9 };
    S.pieces.forEach(function(p){ YSITES.corners(p).forEach(function(q){ b.x0 = Math.min(b.x0, q[0]); b.x1 = Math.max(b.x1, q[0]); b.z0 = Math.min(b.z0, q[1]); b.z1 = Math.max(b.z1, q[1]); }); });
    var oz = z - b.z0 + 20, R = { fam: 'site-' + S.id, name: S.name + ' (site plan)', z0: z, items: [] }, ox = P.ox;
    YS_SITES.origin[S.id] = [ox, oz]; YS_SITES.problems[S.id] = YSITES.check(S); YS_SITES.list.push(S);
    S.pieces.forEach(function(p){
      var A = ASSET_BY_KEY[p.key]; if(!A){ ERR('site ' + S.id + ': no such asset ' + p.key); return; }
      var x = ox + p.x, zz = oz + p.z;
      var rec = buildAsset(p.key, x, zz, p.ry, { variant: p.v % A.variants, seed: p.seed % 100000 + 1, y: p.y,
        wealth: mix(A.wealth ? A.wealth[0] : 0.3, A.wealth ? A.wealth[1] : 0.7, 0.5) });
      var it = { key: p.key, name: (rec ? rec.name : A.name) + ' [' + p.role + ']', x: x, z: zz, w: A.w, d: A.d, h: A.h == null ? 8 : A.h,
        fam: R.fam, variant: p.v % A.variants, bid: rec && rec.bid, site: S.id, piece: p.id, ry: p.ry };
      SHEET_ITEMS.push(it); R.items.push(it);
    });
    R.bounds = { x0: ox + b.x0, x1: ox + b.x1, z0: oz + b.z0, z1: oz + b.z1 };
    z = oz + b.z1 + 160; R.z1 = z; SHEET_ROWS.push(R);
    ysSiteGround(S, ox, oz, b);
  });
  YS_EXT = { x0: Math.min(YS_EXT.x0, -300), x1: Math.max(YS_EXT.x1, 300), z0: YS_EXT.z0, z1: z + 30 };
  YS_SITES.dims = {}; Object.keys(YSITES.DIMS).forEach(function(k){ var A = ASSET_BY_KEY[k]; if(A) YS_SITES.dims[k] = [A.w, A.d, A.h]; });
  window.YS_SITES = YS_SITES;   /* the verify's site checks read the records and the ASSETs' footprints here */
  window._sites = YS_SITES.list.map(function(S){ return { id: S.id, pieces: S.pieces.length, problems: YS_SITES.problems[S.id] }; });
})();

/* the site's ground: a plane over the sheet's, painted from the records (the yards, the parade, the road, the well's wet
   ring); scrub dots seeded from core/rand by the site and the cell, so the painting never depends on draw order */
function ysSiteGround(S, ox, oz, b){
  var pad = 70, x0 = b.x0 - pad, x1 = b.x1 + pad, z0 = b.z0 - pad, z1 = b.z1 + pad, W = x1 - x0, D = z1 - z0, PX = 3;
  var c = document.createElement('canvas'); c.width = Math.ceil(W * PX); c.height = Math.ceil(D * PX);
  var g = c.getContext('2d'); g.scale(PX, PX); g.translate(-x0, -z0);
  g.fillStyle = { lasso: '#b49d76', spindle_fan: '#b9a27a', upsprings: '#a8946c', downback: '#9c8a6a', darling: '#6e6a5c', ostrukh: '#a89872',
    sista_riba: '#8f8a5a', bissa: '#7a705a', pit_head: '#5e5850' }[S.id] || '#a48f6a'; g.fillRect(x0, z0, W, D);
  var seed = KRAND.child(0x5953, S.id);
  for(var i = Math.floor(x0 / 3); i < x1 / 3; i++) for(var j = Math.floor(z0 / 3); j < z1 / 3; j++){
    var h = KRAND.cell(seed, i, j) >>> 0, u = (h & 1023) / 1024; if(u > 0.16) continue;
    var px = i * 3 + ((h >>> 10) & 255) / 85, pz = j * 3 + ((h >>> 18) & 255) / 85;
    g.fillStyle = u < 0.05 ? 'rgba(92,98,60,0.55)' : u < 0.1 ? 'rgba(120,104,74,0.45)' : 'rgba(190,176,140,0.5)';
    g.beginPath(); g.arc(px, pz, 0.35 + u * 4, 0, Math.PI * 2); g.fill(); }
  S.yards.forEach(function(Y){
    g.fillStyle = Y.kind === 'inside' ? 'rgba(196,176,138,0.95)' : Y.kind === 'open' ? 'rgba(212,194,156,0.95)' : 'rgba(150,128,94,0.7)';
    g.fillRect(Y.x0, Y.z0, Y.x1 - Y.x0, Y.z1 - Y.z0);
    if(Y.kind === 'open'){ g.strokeStyle = 'rgba(150,136,104,0.9)'; g.lineWidth = 0.8; g.strokeRect(Y.x0 + 1, Y.z0 + 1, Y.x1 - Y.x0 - 2, Y.z1 - Y.z0 - 2); } });
  function track(pts, w, col){ g.strokeStyle = col; g.lineWidth = w; g.lineCap = 'round'; g.lineJoin = 'round'; g.beginPath();
    pts.forEach(function(p, k){ if(k) g.lineTo(p[0], p[1]); else g.moveTo(p[0], p[1]); }); g.stroke(); }
  /* the ways (S2 and S3 sites): a stretch on the base painted here; a level stretch up on a bench a strip at its height (a
     ramp's own surface carries the rest) */
  (S.ways || []).forEach(function(Wy){ var col = Wy.kind === 'road' ? 'rgba(164,140,104,0.92)' : Wy.kind === 'lane' ? 'rgba(176,152,114,0.85)' : 'rgba(150,132,100,0.7)';
    for(var i = 1; i < Wy.pts.length; i++){ var a = Wy.pts[i-1], b = Wy.pts[i];
      if(a[2] === 0 && b[2] === 0) track([[a[0], a[1]], [b[0], b[1]]], Wy.w, col);
      else if(a[2] === b[2]){ var L = Math.hypot(b[0]-a[0], b[1]-a[1]) + Wy.w, st = new THREE.PlaneGeometry(Wy.w, L).rotateX(-Math.PI/2).rotateY(Math.atan2(b[0]-a[0], b[1]-a[1]))
          .translate(ox + (a[0]+b[0])/2, a[2] + 0.03, oz + (a[1]+b[1])/2);
        var sm = new THREE.Mesh(st, nlMaterial(new THREE.MeshLambertMaterial({ color: 0xa48c68 }), 'ys-site-way')); sm.name = 'site-way-' + Wy.id + '-' + i; sm.userData.inspectLabel = S.name + ': ' + Wy.id.split('.').pop(); sm.receiveShadow = !FAST; scene.add(sm); } } });
  if(S.leat) track(S.leat.pts, 4, 'rgba(120,110,80,0.55)');
  S.pieces.filter(function(p){ return p.role === 'gate' && !(S.ways && S.ways.length); }).forEach(function(gt){   /* each gate's street in, and its road out */
    var f = [Math.sin(gt.ry), Math.cos(gt.ry)], open = S.yards.filter(function(Y){ return Y.kind === 'open'; })[0];
    var into = open ? [open.x0, Math.max(open.z0, Math.min(open.z1, gt.z))] : [0, 0];   /* to the parade's edge, or to the well */
    track([[gt.x - f[0] * 8, gt.z - f[1] * 8], [gt.x + f[0] * 12, gt.z + f[1] * 12], into], 6, 'rgba(176,150,112,0.85)');
    if(S.id === 'ranger_hq') track([[gt.x, gt.z], [x0, gt.z + 6]], 7, 'rgba(160,136,100,0.9)'); });
  S.pieces.filter(function(p){ return p.kind === 'spring'; }).forEach(function(w){   /* the wet ground below the spring head */
    var gr = g.createRadialGradient(w.x, w.z + 4, 3, w.x, w.z + 4, 20); gr.addColorStop(0, 'rgba(84,92,58,0.9)'); gr.addColorStop(1, 'rgba(84,92,58,0)');
    g.fillStyle = gr; g.beginPath(); g.arc(w.x, w.z + 4, 20, 0, Math.PI * 2); g.fill(); });
  S.pieces.filter(function(p){ return p.kind === 'well'; }).forEach(function(w){
    var gr = g.createRadialGradient(w.x, w.z, 4, w.x, w.z, 22); gr.addColorStop(0, 'rgba(96,84,62,0.9)'); gr.addColorStop(1, 'rgba(96,84,62,0)');
    g.fillStyle = gr; g.beginPath(); g.arc(w.x, w.z, 22, 0, Math.PI * 2); g.fill();
    track([[w.x, w.z], [w.x, z1]], 5, 'rgba(160,138,104,0.8)'); });
  S.pieces.forEach(function(p){ if(p.kind === 'wall' || p.kind === 'ground' || p.kind === 'field' || p.y > 0) return; var q = YSITES.corners(p, 1.2);   /* a packed apron round each building */
    g.fillStyle = 'rgba(188,168,130,0.55)'; g.beginPath(); q.forEach(function(v, k){ if(k) g.lineTo(v[0], v[1]); else g.moveTo(v[0], v[1]); }); g.closePath(); g.fill(); });
  var t = new THREE.CanvasTexture(c); t.encoding = THREE.sRGBEncoding; t.anisotropy = FAST ? 2 : 8;
  var mat = nlMaterial(new THREE.MeshLambertMaterial({ map: t }), 'ys-site-ground');
  var geo = new THREE.PlaneGeometry(W, D).rotateX(-Math.PI / 2).translate(ox + (x0 + x1) / 2, 0.03, oz + (z0 + z1) / 2);
  var m = new THREE.Mesh(geo, mat); m.receiveShadow = !FAST; m.name = 'site-ground-' + S.id; m.userData.inspectLabel = S.name + ': site ground'; m.userData.isGround = true;
  scene.add(m);
}

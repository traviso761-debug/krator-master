/* ======================================================================
   colony-interiors.js: the Throne colonies' houses drawn hollow, with their planned interiors (PLAN-COLONY.md, "Interiors on
   a page"). For every variant of every colony row:
     - the drawer draws the house with VC_HOLLOW set: roofs, posts, verandas, annexes, dress, the bands round the walls, the
       door frames, the window screens; never a solid wall block;
     - VCMOD.interior(H) is the house's kits/interiors set item; KratorInteriors.sets.furnish plans it at the house's place,
       furnishes every room from the master catalog (voth, its family iziz, generic) and builds the pieces;
     - IX.view.building draws each planned body's floors, walls (cut at every planned door, the plan's leaf swung into the
       room), partitions and stairs; its own roof is dropped (the drawer's horned saddle is the roof).
   The plan's windows are off: the drawer's screens and shutters are the windows, standing on the planned wall's face.
   Every planned door is counted in globalThis.KDOORCUT['voth-colony'] (kits/interiors/API.md section 7), the residence rule
   per house in window._interiors (rooms, pieces, residence fails). ?key=<row>&v=<n> draws one house; ?cut=<m> clips
   everything above m (a section through a storey). tools/asbuilt/adapters/voth-colony.js reads the page.
   ====================================================================== */
(function () {
  'use strict';
  const IX = KratorInteriors, q = new URLSearchParams(location.search);
  globalThis.VC_HOLLOW = true;
  if (typeof KratorLOD !== 'undefined') KratorLOD.enabled = false;
  ground.userData.isGround = true;
  const ROWS = ['voth_colony_clearing', 'voth_colony_bahay', 'voth_colony_rich', 'voth_colony_lines', 'voth_colony_blockhouse', 'voth_colony_civic'];
  const onlyKey = q.get('key'), onlyV = q.get('v') == null ? null : +q.get('v');
  /* houses 56 m apart; the as-built pass spreads them (?sp=170) so a veranda's open side never reads as closed by the next
     house within the probe's 80 m */
  const SP = q.get('sp') == null ? 56 : +q.get('sp');
  /* the fit hook, as the interiors test sets it: a storey's programme steps down until the item plans clean */
  VCMOD.setFit(function (it) {
    return IX.sets.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' }).buildings.every(function (B) {
      const r = B.report || {};
      return !(r.warnings || []).length && !(r.unreached || []).length && !(r.dropped || []).length;
    });
  });
  const cat = IX.catalogAdapter();
  const STAIRS = window._colonyStairs = [], OUT = window._colonyOutdoor = { rooms: [], pieces: {} };
  const S = { houses: 0, rooms: 0, pieces: 0, residenceFails: 0, residenceFailList: [], errors: [] };
  const CUT = (globalThis.KDOORCUT = globalThis.KDOORCUT || {})['voth-colony'] = { planned: 0, cut: 0, uncut: 0, first: [] };
  const STONE = { basalt: 0x4a4640, tuff: 0xc6b48c, laterite: 0x93492c, coral: 0xd6cfbc, render: 0xe2dbc9 };
  const TIMBER = 0x553c29, FLOOR = 0x6a5238, TRIM = 0x43301f;
  const stoneMat = {}, timberMat = V_lambert(TIMBER), ceilMat = new THREE.MeshLambertMaterial({ color: 0x8a7550, side: THREE.DoubleSide });
  function V_lambert(c) { return new THREE.MeshLambertMaterial({ color: c }); }

  function drawHouse(key, v, x, z) {
    const A = ASSET_BY_KEY[key];
    globalThis.VC_DECKS = [];
    const g = buildAsset(key, x, z, 0, { variant: v });
    const decks = globalThis.VC_DECKS; globalThis.VC_DECKS = null;
    if (!g) return;
    if (g.userData.error) S.errors.push(key + ' v' + v + ': ' + g.userData.error);
    /* the engine's list of the pieces an asset places is empty here, and an empty array still reads as "furniture" to the
       as-built probe's flags (tools/asbuilt: every mesh under it would be skipped, the walls and roofs with it) */
    if (Array.isArray(g.userData.furniture) && !g.userData.furniture.length) delete g.userData.furniture;
    if (typeof KF_TEX !== 'undefined' && typeof KF_API !== 'undefined' && KF_API.detailize) {
      /* the library's grain (detailize takes furniture-flagged meshes); the flag is taken off again, as these are walls */
      g.traverse(function (m) { if (m.isMesh) m.userData.furniture = true; });
      KF_API.detailize(g);
      g.traverse(function (m) { if (m.isMesh) delete m.userData.furniture; });
    }
    const H = A.houseOf(v), item = JSON.parse(JSON.stringify(VCMOD.interior(H)));
    item.bodies.forEach(function (b) { b.windows = false; });
    const r = IX.sets.furnish(item, x, z, 0, cat, { baseY: 0, seed: 0, prefix: key + '.' + v + '.' });
    S.houses++; S.rooms += r.inst.rooms.length;
    Object.keys(r.plans).forEach(function (id) { S.pieces += r.plans[id].placements.length; });
    if (r.residence && r.residence.fails.length) { S.residenceFails += r.residence.fails.length; S.residenceFailList.push(key + ' v' + v + ': ' + r.residence.fails.join('; ')); }
    const stoneC = STONE[H.style.ground] || STONE.basalt, sm = stoneMat[stoneC] || (stoneMat[stoneC] = V_lambert(stoneC));
    /* the outdoor spaces as records (tools/asbuilt reads them: window._colonyOutdoor): every veranda deck and gallery, and the
       loft over each body's ceiling under the roof (the plan leaves roof spaces unplanned: storage, not rooms) */
    const unit = item.key, out = function (id, name, use, y, h, poly) {
      let a = 0; for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) a += (poly[j][0] + poly[i][0]) * (poly[j][1] - poly[i][1]);
      OUT.rooms.push({ id: unit + ':' + id, name: name, use: use, building: key, unit: unit, drawn: true, y: y, h: h, poly: poly, circle: null, box: null,
        doors: [], area: Math.abs(a) / 2, furnish: false, outdoor: true, roof: use === 'roof loft', stair: false, entry: true, noCeil: true, storey: 0 });
    };
    /* one record per piece of deck: where two decks of one storey lie on one another (a corner run on round two cells),
       the later one is trimmed back at the end it shares, or dropped when the earlier one covers it */
    const kept = [];
    /* rect less rects: the pieces of R outside every hole */
    const minus = function (R, holes) {
      let parts = [R];
      holes.forEach(function (Hh) {
        const next = [];
        parts.forEach(function (A) {
          if (Hh.x1 <= A.x0 || Hh.x0 >= A.x1 || Hh.z1 <= A.z0 || Hh.z0 >= A.z1) { next.push(A); return; }
          if (Hh.z0 > A.z0) next.push({ x0: A.x0, x1: A.x1, z0: A.z0, z1: Hh.z0 });
          if (Hh.z1 < A.z1) next.push({ x0: A.x0, x1: A.x1, z0: Hh.z1, z1: A.z1 });
          const z0 = Math.max(A.z0, Hh.z0), z1 = Math.min(A.z1, Hh.z1);
          if (Hh.x0 > A.x0) next.push({ x0: A.x0, x1: Hh.x0, z0: z0, z1: z1 });
          if (Hh.x1 < A.x1) next.push({ x0: Hh.x1, x1: A.x1, z0: z0, z1: z1 });
        });
        parts = next;
      });
      return parts.filter(function (A) { return A.x1 - A.x0 >= 0.6 && A.z1 - A.z0 >= 0.6; });
    };
    decks.filter(function (D) { return !D.yard; }).forEach(function (D0) {
      const D = { x0: D0.x0, x1: D0.x1, z0: D0.z0, z1: D0.z1, y: D0.y, ed: D0.ed, cell: D0.cell };
      const alongX = D.x1 - D.x0 >= D.z1 - D.z0;
      for (const K of kept) {
        if (Math.abs(K.y - D.y) > 0.5 || K.x1 <= D.x0 + 1e-6 || K.x0 >= D.x1 - 1e-6 || K.z1 <= D.z0 + 1e-6 || K.z0 >= D.z1 - 1e-6) continue;
        if (alongX) { if (K.x0 <= D.x0 + 1e-6) D.x0 = K.x1; else if (K.x1 >= D.x1 - 1e-6) D.x1 = K.x0; else D.x1 = D.x0; }
        else { if (K.z0 <= D.z0 + 1e-6) D.z0 = K.z1; else if (K.z1 >= D.z1 - 1e-6) D.z1 = K.z0; else D.z1 = D.z0; }
        if (D.x1 - D.x0 < 0.3 || D.z1 - D.z0 < 0.3) return;
      }
      kept.push(D);
    });
    const decksKept = kept.map(function (D) { return D; });
    decks.filter(function (D) { return D.yard; }).forEach(function (D) {
      /* the plan's house box keeps a margin before the front; the bodies as drawn are the holes, with the annexes' boxes */
      const bodies = r.inst.buildings.map(function (B) {
        const o = B.levels[0].outer, xs = o.map(function (p) { return p[0]; }), zs = o.map(function (p) { return p[1]; });
        return { x0: Math.min.apply(null, xs), x1: Math.max.apply(null, xs), z0: Math.min.apply(null, zs), z1: Math.max.apply(null, zs) };
      });
      minus(D, D.holes.slice(1).concat(bodies, decksKept)).forEach(function (A, i) {
        out('yard.' + i, 'yard', 'yard', 0, 3.0, [[A.x0, A.z0], [A.x1, A.z0], [A.x1, A.z1], [A.x0, A.z1]]);
      });
    });
    kept.forEach(function (D, i) { if (D.y > 0.6) out('underdeck.' + i, 'under the veranda', 'yard', 0, D.y - 0.2, [[D.x0, D.z0], [D.x1, D.z0], [D.x1, D.z1], [D.x0, D.z1]]); });
    kept.forEach(function (D, i) { out('veranda.' + i, 'veranda (' + D.cell + ' ' + D.ed + ')', 'terrace', D.y, 2.2, [[D.x0, D.z0], [D.x1, D.z0], [D.x1, D.z1], [D.x0, D.z1]]); });
    r.inst.buildings.forEach(function (B) {   /* the open space under a body on posts */
      const L0 = B.levels[0];
      if (L0.y > 0.6) out('under.' + B.id.split('.').pop(), 'under the floor of ' + B.id.split('.').pop(), 'yard', 0, L0.y - 0.2, L0.outer.map(function (p) { return [p[0], p[1]]; }));
    });
    r.inst.buildings.forEach(function (B) {
      const top = B.levels[B.levels.length - 1];
      out('loft.' + B.id.split('.').pop(), 'roof loft over ' + B.id.split('.').pop(), 'roof loft', top.y + top.h + 0.12, 3.0, top.outer.map(function (p) { return [p[0], p[1]]; }));
    });
    r.inst.buildings.forEach(function (B) {
      const bg = IX.view.building(B, { palette: { wall: stoneC, floor: FLOOR, roof: TIMBER, trim: TRIM } });
      const sh = bg.userData.shell;
      if (sh.roof) bg.remove(sh.roof);
      /* a ceiling over the top storey (a loft floor of split bamboo under the thatch): the plan's roof space is not a room */
      const top = B.levels[B.levels.length - 1], cy = top.y + top.h;
      const shp = new THREE.Shape(top.outer.map(function (p) { return new THREE.Vector2(p[0], -p[1]); }));
      const ceil = new THREE.Mesh(new THREE.ExtrudeGeometry(shp, { depth: 0.12, bevelEnabled: false }), ceilMat);
      ceil.rotation.x = -Math.PI / 2; ceil.position.y = cy; ceil.userData.part = 'ceiling'; ceil.userData.level = top.k;
      sh.levels[top.k].group.add(ceil);
      /* the exterior walls in the house's own two skins: the stone storey in its stone, the living storey in timber */
      const stone = B.levels.length > 1 || (B.levels[0] && B.levels[0].y < 0.5 && B.levels[0].h > 2.6);
      sh.walls.forEach(function (w) {
        if (w.partition) return;
        const m = w.level === 0 && stone && B.levels[0].y < 0.5 ? sm : timberMat;
        [w.full, w.stub].forEach(function (grp) { grp.traverse(function (o) { if (o.isMesh && o.material !== sh.mats.glass) o.material = m; }); });
      });
      /* the plan's leaves are doors, never walls (tools/asbuilt: a mesh named "door leaves ...") */
      bg.traverse(function (o) { if (o.isMesh && o.userData.part === 'door') { o.name = 'door leaves colony'; o.userData.doorLeaves = true; } });
      /* every planned door cut: the walls' openings name the door they are for */
      const opened = new Set();
      B.walls.forEach(function (Wl) { Wl.openings.forEach(function (o) { if (o.door) opened.add(o.door); }); });
      B.doors.forEach(function (d) {
        CUT.planned++;
        if (opened.has(d.id)) CUT.cut++;
        else { CUT.uncut++; if (CUT.first.length < 12) CUT.first.push({ key: key + ' v' + v, room: (d.rooms || [])[0], door: d.id, at: d.at, why: 'no opening in any wall' }); }
      });
      /* the planned stairs' footprints (tools/asbuilt: a room's own way up is not outer architecture inside it) */
      B.stairs.forEach(function (st) {
        if (!st.centre) return;
        const d = st.dir || [1, 0], l = Math.hypot(d[0], d[1]) || 1, u = [d[0] / l, d[1] / l], vv = [-u[1], u[0]], hr = (st.run || 0) / 2 + 0.3, hw = (st.w || 1) / 2 + 0.1;
        STAIRS.push({ poly: [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(function (ab) { return [st.centre[0] + u[0] * hr * ab[0] + vv[0] * hw * ab[1], st.centre[1] + u[1] * hr * ab[0] + vv[1] * hw * ab[1]]; }),
          y0: Math.min(st.y0, st.y1), y1: Math.max(st.y0, st.y1) });
      });
      bg.name = 'interior:' + key + '.' + v + '.' + B.id;
      scene.add(bg);
    });
    groundLabel(A.name.replace(/^Throne Colony: /, '') + ' v' + v, x, z + 16, false);
  }

  let row = 0;
  for (const key of ROWS) {
    if (onlyKey && key !== onlyKey) continue;
    const A = ASSET_BY_KEY[key];
    if (!A) { S.errors.push('no row ' + key); continue; }
    for (let v = 0; v < A.variants; v++) {
      if (onlyV != null && v !== onlyV) continue;
      try { drawHouse(key, v, (onlyV != null ? 0 : v) * SP, row * SP); } catch (e) { S.errors.push(key + ' v' + v + ': ' + (e && e.message || e)); console.error(e); }
    }
    row++;
  }
  window._interiors = S;
  document.getElementById('count').textContent = S.houses + ' houses, ' + S.rooms + ' rooms, ' + S.pieces + ' pieces; doors cut ' + CUT.cut + ' of ' + CUT.planned;

  /* sections: clip everything above a height */
  renderer.localClippingEnabled = false;
  function setCut(y) {
    renderer.clippingPlanes = y == null ? [] : [new THREE.Plane(new THREE.Vector3(0, -1, 0), y)];
    ['cut0', 'cut1', 'cutOff'].forEach(function (id) { document.getElementById(id).classList.toggle('on', (id === 'cutOff') === (y == null) && (y == null || (id === 'cut0') === (y < 3))); });
  }
  document.getElementById('cut0').onclick = function () { setCut(1.9); };
  document.getElementById('cut1').onclick = function () { setCut(4.9); };
  document.getElementById('cutOff').onclick = function () { setCut(null); };
  if (q.get('cut') != null) setCut(+q.get('cut'));
  window._colonyCut = setCut;
  window._ready = true;   /* the harness's ready signal (tools/harness.py READY_JS) */
  ctl.target.set(onlyV != null ? 0 : SP * 2.5, 4, onlyKey ? 0 : SP * 2.5); ctl.dist = onlyKey ? 30 : 260; updateCamera();
})();

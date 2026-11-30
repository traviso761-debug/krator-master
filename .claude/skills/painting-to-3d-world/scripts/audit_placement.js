/* Placement audit, ready to hand to page.evaluate() in a headless run (or paste into a console).
   Two questions that no screenshot answers and that both went wrong silently in Yuni:
     1. is every asset in the kit actually built somewhere?
     2. does any building's real oriented footprint lie in a street or swallow a tree?
   Adapt the four globals at the top to whatever your world publishes on window._api. */
(() => {
  const A = window._api;
  const PLACED = A.PLACED.filter(b => b.w != null);   /* needs x,z,ry,w,d,key per record */
  const ASSETS = A.ASSETS;                            /* the catalogue: key,family,w,d    */
  const EDGES  = A.ST.edges, NODES = A.ST.nodes;      /* street graph: a,b,w (full width) */
  const TREES  = A.TREE_SITES || [];                  /* [x, z, radius]                   */

  const segD = (px,pz,ax,az,bx,bz) => {
    const vx=bx-ax, vz=bz-az, wx=px-ax, wz=pz-az, L=vx*vx+vz*vz;
    const t = L>0 ? Math.max(0, Math.min(1,(wx*vx+wz*vz)/L)) : 0;
    return Math.hypot(px-(ax+vx*t), pz-(az+vz*t));
  };
  /* corners AND edge midpoints: a street narrower than the building slips between the corners */
  const samples = b => {
    const c=Math.cos(b.ry), s=Math.sin(b.ry), hw=b.w/2, hd=b.d/2, o=[];
    [[-1,-1],[1,-1],[1,1],[-1,1],[0,-1],[1,0],[0,1],[-1,0]]
      .forEach(q => o.push([ b.x + q[0]*hw*c + q[1]*hd*s, b.z - q[0]*hw*s + q[1]*hd*c ]));
    return o;
  };

  /* 1. KIT COVERAGE — the assets that exist and are never built */
  const built = {};
  PLACED.forEach(b => built[b.key] = (built[b.key]||0) + 1);
  const zero = ASSETS.filter(a => !built[a.key])
                     .map(a => ({ key:a.key, family:a.family, w:a.w, d:a.d }));

  /* 2. FOOTPRINT vs STREET — penetration past the carriageway edge, in metres */
  const road = [];
  PLACED.forEach(b => {
    let worst = 0, cls = '';
    for (const e of EDGES) {
      const P = NODES[e.a], Q = NODES[e.b], pad = e.w/2;
      if (Math.min(P.x,Q.x)-pad-40 > b.x || Math.max(P.x,Q.x)+pad+40 < b.x ||
          Math.min(P.z,Q.z)-pad-40 > b.z || Math.max(P.z,Q.z)+pad+40 < b.z) continue;
      for (const v of samples(b)) {
        const pen = pad - segD(v[0],v[1], P.x,P.z, Q.x,Q.z);
        if (pen > worst) { worst = pen; cls = e.cls; }
      }
    }
    if (worst > 1.0) road.push([b.key, +worst.toFixed(2), cls, Math.round(b.x), Math.round(b.z)]);
  });

  /* 3. TREES INSIDE BUILDINGS — the trunk pulled into the building's own frame, then clamped */
  const trees = [];
  TREES.forEach(t => {
    for (const b of PLACED) {
      if (Math.hypot(b.x-t[0], b.z-t[1]) > Math.hypot(b.w,b.d)/2 + 4) continue;
      const c=Math.cos(b.ry), s=Math.sin(b.ry), dx=t[0]-b.x, dz=t[1]-b.z;
      const lx = dx*c - dz*s, lz = dx*s + dz*c;
      const qx = Math.abs(lx) - b.w/2, qz = Math.abs(lz) - b.d/2;
      const dd = Math.hypot(Math.max(qx,0), Math.max(qz,0)) + Math.min(Math.max(qx,qz), 0);
      if (dd < (t[2]||2) - 0.5) { trees.push([b.key, Math.round(t[0]), Math.round(t[1])]); break; }
    }
  });

  return {
    buildings: PLACED.length,
    neverBuilt: zero,                                   /* assert this is empty           */
    inRoad: road.sort((a,b) => b[1]-a[1]).slice(0, 20), /* worst first, with the class    */
    inRoadTotal: road.length,
    treesInside: trees.length, treeExamples: trees.slice(0, 10)
  };
})()

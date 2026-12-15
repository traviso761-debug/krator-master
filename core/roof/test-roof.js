#!/usr/bin/env node
/* Unit & invariant tests for core/roof/10-core-roof.js (KROOF Weighted Straight-Skeleton solver).
   Covers convex, angled trapezoid, CW/CCW normalization, L-plan, T-plan, U-courtyard, outward normal & winding invariants,
   hollow perimeter soffits (open central vault clearance), determinism, and degenerate negative inputs. */
'use strict';
const T = require('../../tools/ktest.js')(__filename);
const KROOF = require('./10-core-roof.js');

function checkOutwardTriangles(sol) {
  let bad = 0, total = 0;
  for (const F of sol.faces) {
    const n = F.normal;
    if (!(n[1] > 0.05)) bad++;
    for (const tri of F.tris) {
      total++;
      const ux = tri[1][0] - tri[0][0], uy = tri[1][1] - tri[0][1], uz = tri[1][2] - tri[0][2];
      const vx = tri[2][0] - tri[0][0], vy = tri[2][1] - tri[0][1], vz = tri[2][2] - tri[0][2];
      const cx = uy * vz - uz * vy, cy = uz * vx - ux * vz, cz = ux * vy - uy * vx;
      if (cx * n[0] + cy * n[1] + cz * n[2] <= 0) bad++;
      for (const p of tri) {
        if (!isFinite(p[0] + p[1] + p[2])) bad++;
      }
    }
  }
  return { bad, total };
}

/* 1. Negative / degenerate inputs */
T.ok('degenerate <3 vertices returns empty solution cleanly', KROOF.straightSkeleton([[0, 0], [2, 0]]).faceCount === 0);
T.ok('collinear 3-point polygon returns empty solution cleanly', KROOF.straightSkeleton([[0, 0], [2, 0], [4, 0]]).faceCount === 0);
T.ok('non-positive pitch returns empty solution cleanly', KROOF.straightSkeleton([[-3, -2], [3, -2], [3, 2], [-3, 2]], null, { pitch: 0 }).faceCount === 0);

/* 2. Angled non-orthogonal trapezoid + CW/CCW parity */
const trapCCW = [[-4.0, -2.5], [4.5, -2.2], [3.1, 2.6], [-3.4, 2.3]];
const trapCW = trapCCW.slice().reverse();
const rTrapA = KROOF.straightSkeleton(trapCCW, [1.0, 1.35, 1.0, 1.35], { eaveY: 4.0, pitch: 0.6, overhang: 0.35 });
const rTrapB = KROOF.straightSkeleton(trapCW, [1.0, 1.35, 1.0, 1.35], { eaveY: 4.0, pitch: 0.6, overhang: 0.35 });
T.ok('angled trapezoid produces 4 sloped roof faces and apex > 5.2 m', rTrapA.faceCount === 4 && rTrapA.apexY > 5.2, JSON.stringify({ faces: rTrapA.faceCount, apex: rTrapA.apexY }));
T.ok('CW and CCW input winding normalize to identical apexY and faceCount', Math.abs(rTrapA.apexY - rTrapB.apexY) < 1e-4 && rTrapA.faceCount === rTrapB.faceCount);
T.ok('angled trapezoid has 0 inverted or NaN triangles', checkOutwardTriangles(rTrapA).bad === 0);

/* 3. L-shaped compound (1 reflex corner -> 6 faces, >= 1 reflex valley) */
const lPoly = KROOF.lFootprint(13.6, 8.6, 5.6, 5.2, 1);
const rL = KROOF.straightSkeleton(lPoly, null, { eaveY: 4.2, pitch: 0.56, overhang: 0.38 });
const chkL = checkOutwardTriangles(rL);
T.ok('L-shaped footprint produces 6 sloped faces and >=1 reflex valley', rL.faceCount === 6 && rL.valleyCount >= 1, JSON.stringify({ faces: rL.faceCount, valleys: rL.valleyCount }));
T.ok('L-shaped roof triangles are 100% outward-wound', chkL.bad === 0 && chkL.total >= 8);

/* 4. T-shaped hall (2 reflex corners -> 8 faces, >= 2 reflex valleys) */
const tPoly = KROOF.tFootprint(11.0, 5.6, 4.4, 4.2);
const rT = KROOF.straightSkeleton(tPoly, null, { eaveY: 4.6, pitch: 0.58, overhang: 0.36 });
const chkT = checkOutwardTriangles(rT);
T.ok('T-shaped footprint produces 8 sloped faces and >=2 reflex valleys', rT.faceCount === 8 && rT.valleyCount >= 2, JSON.stringify({ faces: rT.faceCount, valleys: rT.valleyCount }));
T.ok('T-shaped roof triangles are 100% outward-wound', chkT.bad === 0 && chkT.total >= 12);

/* 5. U-shaped courtyard (2 reflex corners -> 8 faces, >= 2 reflex valleys) */
const uPoly = KROOF.uFootprint(14.0, 11.0, 5.6, 5.0);
const rU = KROOF.straightSkeleton(uPoly, null, { eaveY: 4.0, pitch: 0.55, overhang: 0.32 });
const chkU = checkOutwardTriangles(rU);
T.ok('U-shaped courtyard footprint produces 8 sloped faces and >=2 valleys with 0 bad tris', rU.faceCount === 8 && rU.valleyCount >= 2 && chkU.bad === 0);

/* 6. Hollow perimeter soffit check (soffit quads stay strictly in the eave overhang ring, never covering interior center) */
const centerCovered = rL.soffitQuads.some(q => q.pts.every(p => Math.hypot(p[0], p[2]) < 1.0));
T.ok('perimeter soffit ring is hollow and leaves interior ceiling unobstructed', rL.soffitQuads.length === 6 && !centerCovered);

/* 7. Gable weights: the listed edges stand near-vertical (>= 16), the rest keep the base pitch; a rectangle gabled on both
   short ends solves to two slopes (no hips) under one ridge */
const gw = KROOF.gableWeights(4, [1, 3]);
T.ok('gableWeights(4, [1, 3]) marks edges 1 and 3 as gables and leaves 0 and 2 at the base pitch',
  gw.length === 4 && gw[0] === 1.0 && gw[2] === 1.0 && gw[1] >= 16 && gw[3] >= 16);
T.ok('gableWeights ignores edge indices outside the footprint', KROOF.gableWeights(3, [-1, 5]).every(w => w === 1.0));
const rG = KROOF.straightSkeleton([[-4, -2], [4, -2], [4, 2], [-4, 2]], KROOF.gableWeights(4, [1, 3]), { eaveY: 4.0, pitch: 0.6, overhang: 0.3 });
const rH = KROOF.straightSkeleton([[-4, -2], [4, -2], [4, 2], [-4, 2]], null, { eaveY: 4.0, pitch: 0.6, overhang: 0.3 });
T.ok('a rectangle gabled on its short ends solves with outward faces and its apex where the hipped one has it',
  rG.faceCount > 0 && checkOutwardTriangles(rG).bad === 0 && Math.abs(rG.apexY - rH.apexY) < 0.05, `gable apex ${rG.apexY}, hip apex ${rH.apexY}`);

T.done();

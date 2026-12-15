/* ================================================================= CORE ROOF: Weighted Straight-Skeleton Solver (10-core-roof.js)
   [G data]: engine-neutral 2D LAV Weighted Straight-Skeleton roof solver; no three.js, no DOM, no || numeric defaults.
   Given any simple 2D polygon `poly` ([[x, z], ...] in XZ plane; auto-normalized to 2D CCW so +Y is up), optional per-edge
   pitch weights `weights` (1.0 = base pitch; >1.0 = shallower; <1.0 = steeper; >=16 = near-vertical gable face), and options
   `{ eaveY, pitch, overhang, fasciaH }`, computes:
     - `faces`: triangulated planar roof slopes with strictly outward normals (ny > 0) and world-metre slope-aligned UVs;
     - `soffitQuads` & `fasciaQuads`: hollow perimeter eave-overhang soffit ring and vertical fascia band (never blocking open vaults);
     - `arcs`: 3D skeleton ridges, hips, and reflex valleys (`kind: 'ridge' | 'hip' | 'valley'`);
     - `faceCount`, `ridgeCount`, `valleyCount`, `apexY`, `eavePoly`, `wallPoly`. */
const KROOF = (function () {
  'use strict';

  function cross2(ax, ay, bx, by) {
    return ax * by - ay * bx;
  }

  function dot2(ax, ay, bx, by) {
    return ax * bx + ay * by;
  }

  function dist2(a, b) {
    return Math.hypot(b[0] - a[0], b[1] - a[1]);
  }

  function signedArea2(pts) {
    let s = 0;
    const n = pts.length;
    for (let i = 0; i < n; i++) {
      const a = pts[i], b = pts[(i + 1) % n];
      s += a[0] * b[1] - b[0] * a[1];
    }
    return s * 0.5;
  }

  function intersectOffsetLines(e1, e2, t, fb) {
    const n1 = e1.nIn, n2 = e2.nIn;
    const c1 = e1.c0 + e1.spd * t;
    const c2 = e2.c0 + e2.spd * t;
    const det = n1[0] * n2[1] - n1[1] * n2[0];
    if (Math.abs(det) < 1e-6) {
      return [fb[0] + n1[0] * (e1.spd * t), fb[1] + n1[1] * (e1.spd * t)];
    }
    return [(c1 * n2[1] - n1[1] * c2) / det, (n1[0] * c2 - c1 * n2[0]) / det];
  }

  function bisectorVelocity(eLeft, eRight) {
    const n1 = eLeft.nIn, n2 = eRight.nIn;
    const s1 = eLeft.spd, s2 = eRight.spd;
    const det = n1[0] * n2[1] - n1[1] * n2[0];
    if (Math.abs(det) < 1e-5) {
      const mx = (n1[0] + n2[0]) * 0.5, my = (n1[1] + n2[1]) * 0.5;
      const ml = Math.hypot(mx, my);
      const ux = ml > 1e-6 ? mx / ml : n1[0], uy = ml > 1e-6 ? my / ml : n1[1];
      const sm = (s1 + s2) * 0.5;
      return [ux * sm, uy * sm];
    }
    return [(s1 * n2[1] - n1[1] * s2) / det, (n1[0] * s2 - s1 * n2[0]) / det];
  }

  function posAtTime(u, t) {
    const dt = t - u.t;
    return [u.pos[0] + u.vel[0] * dt, u.pos[1] + u.vel[1] * dt];
  }

  function edgesNearlyOpposite(e1, e2) {
    return dot2(e1.nIn[0], e1.nIn[1], e2.nIn[0], e2.nIn[1]) < -0.85;
  }

  function solve3x3(A, rhs) {
    const a00 = A[0][0], a01 = A[0][1], a02 = A[0][2];
    const a10 = A[1][0], a11 = A[1][1], a12 = A[1][2];
    const a20 = A[2][0], a21 = A[2][1], a22 = A[2][2];
    const det = a00 * (a11 * a22 - a12 * a21) - a01 * (a10 * a22 - a12 * a20) + a02 * (a10 * a21 - a11 * a20);
    if (Math.abs(det) < 1e-7) return null;
    const inv = 1 / det;
    const b0 = rhs[0], b1 = rhs[1], b2 = rhs[2];
    const x = (b0 * (a11 * a22 - a12 * a21) - a01 * (b1 * a22 - a12 * b2) + a02 * (b1 * a21 - a11 * b2)) * inv;
    const y = (a00 * (b1 * a22 - a12 * b2) - b0 * (a10 * a22 - a12 * a20) + a02 * (a10 * b2 - b1 * a20)) * inv;
    const z = (a00 * (a11 * b2 - b1 * a21) - a01 * (a10 * b2 - b1 * a20) + b0 * (a10 * a21 - a11 * a20)) * inv;
    return [x, y, z];
  }

  function triangleCollapsePoint(loop, edges) {
    const e0 = edges[loop[0].eRight], e1 = edges[loop[1].eRight], e2 = edges[loop[2].eRight];
    const sol = solve3x3(
      [
        [e0.nIn[0], e0.nIn[1], -e0.spd],
        [e1.nIn[0], e1.nIn[1], -e1.spd],
        [e2.nIn[0], e2.nIn[1], -e2.spd]
      ],
      [e0.c0, e1.c0, e2.c0]
    );
    const minT = Math.max(loop[0].t, loop[1].t, loop[2].t);
    if (sol && isFinite(sol[0] + sol[1] + sol[2]) && sol[2] >= minT - 1e-4) {
      return [sol[0], sol[1], Math.max(sol[2], minT)];
    }
    return [
      (loop[0].pos[0] + loop[1].pos[0] + loop[2].pos[0]) / 3,
      (loop[0].pos[1] + loop[1].pos[1] + loop[2].pos[1]) / 3,
      minT + 0.2
    ];
  }

  function findEarliestEvent(loop, edges) {
    const m = loop.length;
    let bestT = Infinity;
    let best = null;

    /* 1. Edge-collapse events between adjacent LAV vertices */
    for (let i = 0; i < m; i++) {
      const ua = loop[i], ub = loop[(i + 1) % m];
      const ed = edges[ua.eRight];
      const tBase = Math.max(ua.t, ub.t);
      const pa = posAtTime(ua, tBase), pb = posAtTime(ub, tBase);
      const distAlong = dot2(pb[0] - pa[0], pb[1] - pa[1], ed.dir[0], ed.dir[1]);
      const rateAlong = dot2(ua.vel[0] - ub.vel[0], ua.vel[1] - ub.vel[1], ed.dir[0], ed.dir[1]);
      if (distAlong <= 1e-4) {
        if (tBase < bestT) {
          bestT = tBase;
          best = { kind: 'edge', t: tBase, pos: [(pa[0] + pb[0]) * 0.5, (pa[1] + pb[1]) * 0.5], idx: i };
        }
      } else if (rateAlong > 1e-5) {
        const tHit = tBase + distAlong / rateAlong;
        if (tHit < bestT) {
          bestT = tHit;
          best = { kind: 'edge', t: tHit, pos: posAtTime(ua, tHit), idx: i };
        }
      }
    }

    /* 2. Reflex-split events where a reflex vertex meets an opposite active segment */
    for (let i = 0; i < m; i++) {
      const ur = loop[i];
      if (!ur.reflex) continue;
      for (let j = 0; j < m; j++) {
        const jNext = (j + 1) % m;
        if (j === i || jNext === i || ((i - 1 + m) % m) === j) continue;
        const uj = loop[j], uk = loop[jNext];
        const oppEid = uj.eRight;
        if (oppEid === ur.eLeft || oppEid === ur.eRight) continue;
        const eo = edges[oppEid];
        const denom = dot2(eo.nIn[0], eo.nIn[1], ur.vel[0], ur.vel[1]) - eo.spd;
        if (Math.abs(denom) < 1e-5) continue;
        const numer = eo.c0 + eo.spd * ur.t - dot2(eo.nIn[0], eo.nIn[1], ur.pos[0], ur.pos[1]);
        let tSp = ur.t + numer / denom;
        const tMinValid = Math.max(ur.t, uj.t, uk.t);
        if (tSp < tMinValid - 1e-4 || tSp >= bestT) continue;
        tSp = Math.max(tSp, tMinValid);
        const pSp = posAtTime(ur, tSp);
        const pj = posAtTime(uj, tSp), pk = posAtTime(uk, tSp);
        const sj = dot2(pj[0], pj[1], eo.dir[0], eo.dir[1]);
        const sk = dot2(pk[0], pk[1], eo.dir[0], eo.dir[1]);
        const sp = dot2(pSp[0], pSp[1], eo.dir[0], eo.dir[1]);
        const sLo = Math.min(sj, sk), sHi = Math.max(sj, sk);
        if (sHi - sLo > 1e-4 && sp >= sLo - 1e-3 && sp <= sHi + 1e-3) {
          bestT = tSp;
          best = { kind: 'split', t: tSp, pos: pSp, idx: i, oppIdx: j };
        }
      }
    }
    return best;
  }

  function chainFaceSegments(segs) {
    const clean = [];
    for (let i = 0; i < segs.length; i++) {
      const a = segs[i][0], b = segs[i][2];
      if (dist2(a, b) > 1e-4) clean.push([a, b]);
    }
    const used = new Uint8Array(clean.length);
    const loops = [];
    for (let startI = 0; startI < clean.length; startI++) {
      if (used[startI]) continue;
      used[startI] = 1;
      const pts = [clean[startI][0]];
      let curEnd = clean[startI][1];
      let safety = 0;
      while (safety < clean.length + 2) {
        safety++;
        if (dist2(curEnd, pts[0]) <= 2e-3) break;
        let bestJ = -1, bestD = 0.045, flip = false;
        for (let j = 0; j < clean.length; j++) {
          if (used[j]) continue;
          const dFwd = dist2(curEnd, clean[j][0]);
          if (dFwd < bestD) { bestD = dFwd; bestJ = j; flip = false; }
        }
        if (bestJ < 0) {
          bestD = 0.045;
          for (let j = 0; j < clean.length; j++) {
            if (used[j]) continue;
            const dRev = dist2(curEnd, clean[j][1]);
            if (dRev < bestD) { bestD = dRev; bestJ = j; flip = true; }
          }
        }
        if (bestJ < 0) {
          pts.push(curEnd);
          break;
        }
        used[bestJ] = 1;
        pts.push(curEnd);
        curEnd = flip ? clean[bestJ][0] : clean[bestJ][1];
      }
      if (pts.length >= 3) loops.push(pts);
    }
    return loops;
  }

  function pointInTri2(px, py, ax, ay, bx, by, cx, cy) {
    const c0 = cross2(bx - ax, by - ay, px - ax, py - ay);
    const c1 = cross2(cx - bx, cy - by, px - bx, py - by);
    const c2 = cross2(ax - cx, ay - cy, px - cx, py - cy);
    return c0 >= -1e-7 && c1 >= -1e-7 && c2 >= -1e-7;
  }

  /* Ear-clipping 2D polygon triangulator for CCW 2D polygon `pts` (supports reflex valley notches on L/T/U roof faces) */
  function triangulate2d(pts) {
    const n = pts.length;
    if (n < 3) return [];
    if (n === 3) return [0, 1, 2];
    const V = [];
    for (let i = 0; i < n; i++) {
      const prev = pts[(i - 1 + n) % n], cur = pts[i];
      if (dist2(prev, cur) > 1e-5) V.push(i);
    }
    const out = [];
    let guard = V.length * V.length + 16;
    while (V.length > 3 && guard-- > 0) {
      let clipped = false;
      const m = V.length;
      for (let i = 0; i < m; i++) {
        const iPrev = V[(i - 1 + m) % m], iCur = V[i], iNext = V[(i + 1) % m];
        const a = pts[iPrev], b = pts[iCur], c = pts[iNext];
        if (cross2(b[0] - a[0], b[1] - a[1], c[0] - b[0], c[1] - b[1]) <= 1e-7) continue;
        let blocked = false;
        for (let j = 0; j < m; j++) {
          const vj = V[j];
          if (vj === iPrev || vj === iCur || vj === iNext) continue;
          const p = pts[vj];
          if (pointInTri2(p[0], p[1], a[0], a[1], b[0], b[1], c[0], c[1])) {
            blocked = true;
            break;
          }
        }
        if (!blocked) {
          out.push(iPrev, iCur, iNext);
          V.splice(i, 1);
          clipped = true;
          break;
        }
      }
      if (!clipped) {
        out.push(V[0], V[1], V[2]);
        V.splice(1, 1);
      }
    }
    if (V.length === 3) out.push(V[0], V[1], V[2]);
    return out;
  }

  // per-edge weights for an n-edge footprint whose `gableEdges` (edge indices, edge i runs from vertex i to i + 1) stand as
  // near-vertical gable faces (weight GABLE_W, past the solver's >= 16 gable threshold) and every other edge slopes at the
  // base pitch (1.0); the kits' mod houses call it (kits/iziz-vernacular, kits/marr 88r-*-mod-houses.js)
  const GABLE_W = 24.0;
  function gableWeights(n, gableEdges) {
    const out = [];
    for (let i = 0; i < n; i++) out.push(1.0);
    for (const e of (Array.isArray(gableEdges) ? gableEdges : [])) {
      const k = Math.trunc(+e);
      if (k >= 0 && k < n) out[k] = GABLE_W;
    }
    return out;
  }

  function straightSkeleton(rawPoly, rawWeights, o) {
    const opt = o == null ? {} : o;
    const eaveY = opt.eaveY == null ? 0 : +opt.eaveY;
    const pitch = opt.pitch == null ? 0.58 : +opt.pitch;
    const overhang = opt.overhang == null ? 0.36 : Math.max(0, +opt.overhang);
    const fasciaH = opt.fasciaH == null ? 0.08 : Math.max(0.02, +opt.fasciaH);

    if (!Array.isArray(rawPoly) || rawPoly.length < 3 || !(pitch > 1e-4) || !isFinite(eaveY + pitch + overhang)) {
      return {
        faces: [], soffitQuads: [], fasciaQuads: [], arcs: [],
        eavePoly: [], wallPoly: [], faceCount: 0, ridgeCount: 0, valleyCount: 0, apexY: eaveY
      };
    }

    const cleanRaw = [];
    for (let i = 0; i < rawPoly.length; i++) {
      const p = rawPoly[i];
      if (!Array.isArray(p) || p.length < 2 || !isFinite(p[0] + p[1])) continue;
      if (!cleanRaw.length || dist2(cleanRaw[cleanRaw.length - 1], p) > 1e-4) {
        cleanRaw.push([+p[0], +p[1]]);
      }
    }
    if (cleanRaw.length > 2 && dist2(cleanRaw[0], cleanRaw[cleanRaw.length - 1]) <= 1e-4) {
      cleanRaw.pop();
    }
    const nOrig = cleanRaw.length;
    const area = signedArea2(cleanRaw);
    if (nOrig < 3 || Math.abs(area) < 1e-4) {
      return {
        faces: [], soffitQuads: [], fasciaQuads: [], arcs: [],
        eavePoly: [], wallPoly: [], faceCount: 0, ridgeCount: 0, valleyCount: 0, apexY: eaveY
      };
    }

    const poly = [];
    const weights = [];
    const hasW = Array.isArray(rawWeights);
    if (area > 0) {
      for (let i = 0; i < nOrig; i++) {
        poly.push(cleanRaw[i]);
        const w = (hasW && rawWeights[i] != null && isFinite(+rawWeights[i])) ? +rawWeights[i] : 1.0;
        weights.push(Math.max(0.15, w));
      }
    } else {
      for (let i = 0; i < nOrig; i++) {
        const revI = nOrig - 1 - i;
        poly.push(cleanRaw[revI]);
        const origEdge = (revI - 1 + nOrig) % nOrig;
        const w = (hasW && rawWeights[origEdge] != null && isFinite(+rawWeights[origEdge])) ? +rawWeights[origEdge] : 1.0;
        weights.push(Math.max(0.15, w));
      }
    }

    const edges = [];
    for (let i = 0; i < nOrig; i++) {
      const a = poly[i], b = poly[(i + 1) % nOrig];
      const dx = b[0] - a[0], dy = b[1] - a[1];
      const len = Math.hypot(dx, dy);
      const dir = len > 1e-6 ? [dx / len, dy / len] : [1, 0];
      const nIn = [-dir[1], dir[0]];
      const spd = 1.0 / weights[i];
      edges.push({
        id: i,
        dir,
        nIn,
        spd,
        c0: dot2(nIn[0], nIn[1], a[0], a[1]) - overhang * spd,
        wallC: dot2(nIn[0], nIn[1], a[0], a[1]),
        origin: [a[0] - nIn[0] * (overhang * spd), a[1] - nIn[1] * (overhang * spd)]
      });
    }

    const eavePts = [];
    const wallOffsetPts = [];
    const lav = [];
    for (let i = 0; i < nOrig; i++) {
      const ePrev = edges[(i - 1 + nOrig) % nOrig];
      const eCurr = edges[i];
      const p0 = intersectOffsetLines(ePrev, eCurr, 0.0, poly[i]);
      eavePts.push(p0);
      wallOffsetPts.push(poly[i]);
      lav.push({
        pos: p0,
        t: 0.0,
        eLeft: ePrev.id,
        eRight: eCurr.id,
        vel: bisectorVelocity(ePrev, eCurr),
        reflex: cross2(ePrev.dir[0], ePrev.dir[1], eCurr.dir[0], eCurr.dir[1]) < -1e-5
      });
    }

    const faceSegs = [];
    for (let i = 0; i < nOrig; i++) faceSegs.push([]);
    for (let i = 0; i < nOrig; i++) {
      faceSegs[i].push([eavePts[i], 0.0, eavePts[(i + 1) % nOrig], 0.0, 'eave']);
    }

    const activeLoops = [lav];
    const arcs = [];
    let maxT = 0.0;
    let valleyCount = 0;
    let ridgeCount = 0;
    let guard = 0;

    while (activeLoops.length > 0 && guard < 256) {
      guard++;
      const loop = activeLoops.pop();
      const m = loop.length;
      if (m < 2) continue;
      if (m === 2) {
        const u0 = loop[0], u1 = loop[1];
        if (dist2(u0.pos, u1.pos) > 1e-4) {
          arcs.push({
            a: [u0.pos[0], eaveY + u0.t * pitch, u0.pos[1]],
            b: [u1.pos[0], eaveY + u1.t * pitch, u1.pos[1]],
            kind: 'ridge'
          });
          ridgeCount++;
          faceSegs[u0.eRight].push([u1.pos, u1.t, u0.pos, u0.t, 'ridge']);
          faceSegs[u1.eRight].push([u0.pos, u0.t, u1.pos, u1.t, 'ridge']);
        }
        maxT = Math.max(maxT, u0.t, u1.t);
        continue;
      }
      if (m === 3) {
        const bestEv = findEarliestEvent(loop, edges);
        if (!bestEv) {
          const ap = triangleCollapsePoint(loop, edges);
          const xzApex = [ap[0], ap[1]], tApex = ap[2];
          maxT = Math.max(maxT, tApex);
          for (let k = 0; k < 3; k++) {
            const uk = loop[k], un = loop[(k + 1) % 3];
            if (dist2(uk.pos, xzApex) > 1e-4) {
              const kind = uk.reflex ? 'valley' : 'hip';
              if (kind === 'valley') valleyCount++;
              arcs.push({
                a: [uk.pos[0], eaveY + uk.t * pitch, uk.pos[1]],
                b: [xzApex[0], eaveY + tApex * pitch, xzApex[1]],
                kind
              });
            }
            const eid = uk.eRight;
            faceSegs[eid].push([un.pos, un.t, xzApex, tApex, 'skeleton']);
            faceSegs[eid].push([xzApex, tApex, uk.pos, uk.t, 'skeleton']);
          }
          continue;
        }
      }

      const ev = findEarliestEvent(loop, edges);
      if (!ev) {
        let cx = 0, cz = 0, tMaxL = 0;
        for (let k = 0; k < m; k++) {
          cx += loop[k].pos[0];
          cz += loop[k].pos[1];
          if (loop[k].t > tMaxL) tMaxL = loop[k].t;
        }
        const cPt = [cx / m, cz / m], tEnd = tMaxL + 0.35;
        maxT = Math.max(maxT, tEnd);
        for (let k = 0; k < m; k++) {
          const uk = loop[k], un = loop[(k + 1) % m];
          faceSegs[uk.eRight].push([un.pos, un.t, cPt, tEnd, 'skeleton']);
          faceSegs[uk.eRight].push([cPt, tEnd, uk.pos, uk.t, 'skeleton']);
        }
        continue;
      }

      const tEv = ev.t, pEv = ev.pos;
      if (tEv > maxT) maxT = tEv;

      if (ev.kind === 'edge') {
        const idxA = ev.idx, idxB = (idxA + 1) % m;
        const ua = loop[idxA], ub = loop[idxB];
        const collapsedEid = ua.eRight;

        for (const uSrc of [ua, ub]) {
          if (dist2(uSrc.pos, pEv) > 1e-4) {
            const kindS = uSrc.reflex
              ? 'valley'
              : (edgesNearlyOpposite(edges[uSrc.eLeft], edges[uSrc.eRight]) ? 'ridge' : 'hip');
            if (kindS === 'valley') valleyCount++;
            if (kindS === 'ridge') ridgeCount++;
            arcs.push({
              a: [uSrc.pos[0], eaveY + uSrc.t * pitch, uSrc.pos[1]],
              b: [pEv[0], eaveY + tEv * pitch, pEv[1]],
              kind: kindS
            });
          }
        }

        faceSegs[collapsedEid].push([ub.pos, ub.t, pEv, tEv, 'skeleton']);
        faceSegs[collapsedEid].push([pEv, tEv, ua.pos, ua.t, 'skeleton']);

        const eNewLeft = ua.eLeft, eNewRight = ub.eRight;
        faceSegs[eNewLeft].push([ua.pos, ua.t, pEv, tEv, 'skeleton']);
        faceSegs[eNewRight].push([pEv, tEv, ub.pos, ub.t, 'skeleton']);

        const enL = edges[eNewLeft], enR = edges[eNewRight];
        const newNode = {
          pos: pEv,
          t: tEv,
          eLeft: eNewLeft,
          eRight: eNewRight,
          vel: bisectorVelocity(enL, enR),
          reflex: cross2(enL.dir[0], enL.dir[1], enR.dir[0], enR.dir[1]) < -1e-5
        };
        const nextLoop = [];
        for (let k = 0; k < m; k++) {
          if (k === idxA) nextLoop.push(newNode);
          else if (k !== idxB) nextLoop.push(loop[k]);
        }
        activeLoops.push(nextLoop);
      } else if (ev.kind === 'split') {
        const idxR = ev.idx, idxE = ev.oppIdx;
        const ur = loop[idxR];
        const oppEid = loop[idxE].eRight;

        if (dist2(ur.pos, pEv) > 1e-4) {
          valleyCount++;
          arcs.push({
            a: [ur.pos[0], eaveY + ur.t * pitch, ur.pos[1]],
            b: [pEv[0], eaveY + tEv * pitch, pEv[1]],
            kind: 'valley'
          });
        }

        const eRl = ur.eLeft, eRr = ur.eRight;
        faceSegs[eRl].push([ur.pos, ur.t, pEv, tEv, 'valley']);
        faceSegs[eRr].push([pEv, tEv, ur.pos, ur.t, 'valley']);

        const nB1 = {
          pos: pEv, t: tEv, eLeft: eRl, eRight: oppEid,
          vel: bisectorVelocity(edges[eRl], edges[oppEid]),
          reflex: cross2(edges[eRl].dir[0], edges[eRl].dir[1], edges[oppEid].dir[0], edges[oppEid].dir[1]) < -1e-5
        };
        const nB2 = {
          pos: pEv, t: tEv, eLeft: oppEid, eRight: eRr,
          vel: bisectorVelocity(edges[oppEid], edges[eRr]),
          reflex: cross2(edges[oppEid].dir[0], edges[oppEid].dir[1], edges[eRr].dir[0], edges[eRr].dir[1]) < -1e-5
        };

        const loop1 = [nB1];
        let cur = (idxE + 1) % m;
        while (cur !== idxR) { loop1.push(loop[cur]); cur = (cur + 1) % m; }

        const loop2 = [nB2];
        cur = (idxR + 1) % m;
        const stop2 = (idxE + 1) % m;
        while (cur !== stop2) { loop2.push(loop[cur]); cur = (cur + 1) % m; }

        if (loop1.length >= 2) activeLoops.push(loop1);
        if (loop2.length >= 2) activeLoops.push(loop2);
      }
    }

    const apexY = eaveY + maxT * pitch;
    const faces = [];

    for (let i = 0; i < nOrig; i++) {
      const segs = faceSegs[i];
      if (!segs.length) continue;
      const ed = edges[i];
      const loops2d = chainFaceSegments(segs);
      const risePerM = pitch / Math.max(ed.spd, 1e-4);
      const nl = Math.hypot(ed.nIn[0] * risePerM, 1.0, ed.nIn[1] * risePerM);
      const normal = [-ed.nIn[0] * risePerM / nl, 1.0 / nl, -ed.nIn[1] * risePerM / nl];
      const slopeHyp = Math.sqrt(1.0 + risePerM * risePerM);

      for (let li = 0; li < loops2d.length; li++) {
        let polyF = loops2d[li];
        if (polyF.length < 3) continue;
        let localUv = polyF.map(p2 => {
          const rx = p2[0] - ed.origin[0], ry = p2[1] - ed.origin[1];
          return [dot2(rx, ry, ed.dir[0], ed.dir[1]), dot2(rx, ry, ed.nIn[0], ed.nIn[1])];
        });
        if (signedArea2(localUv) < 0) {
          localUv = localUv.slice().reverse();
          polyF = polyF.slice().reverse();
        }
        const triIdx = triangulate2d(localUv);
        if (triIdx.length < 3) continue;

        const tris = [];
        const uvs = [];
        for (let ti = 0; ti < triIdx.length; ti += 3) {
          const idx3 = [triIdx[ti], triIdx[ti + 1], triIdx[ti + 2]];
          const pts3 = [], uv3 = [];
          for (let k = 0; k < 3; k++) {
            const vi = idx3[k], luv = localUv[vi], xz = polyF[vi];
            const yv = eaveY + Math.max(0, luv[1]) * risePerM;
            pts3.push([xz[0], yv, xz[1]]);
            uv3.push([luv[0], luv[1] * slopeHyp]);
          }
          /* Ensure Three.js / right-handed CCW outward winding: ((v1 - v0) x (v2 - v0)) . normal > 0 */
          const ux = pts3[1][0] - pts3[0][0], uy = pts3[1][1] - pts3[0][1], uz = pts3[1][2] - pts3[0][2];
          const vx = pts3[2][0] - pts3[0][0], vy = pts3[2][1] - pts3[0][1], vz = pts3[2][2] - pts3[0][2];
          const cx = uy * vz - uz * vy, cy = uz * vx - ux * vz, cz = ux * vy - uy * vx;
          if (cx * normal[0] + cy * normal[1] + cz * normal[2] < 0) {
            const tp = pts3[1]; pts3[1] = pts3[2]; pts3[2] = tp;
            const tu = uv3[1]; uv3[1] = uv3[2]; uv3[2] = tu;
          }
          tris.push(pts3);
          uvs.push(uv3);
        }
        faces.push({ edgeIndex: i, normal, tris, uvs });
      }
    }

    /* Hollow perimeter soffit ring & vertical eave fascia quads (never blocks central open rooms/vaults!) */
    const soffitQuads = [];
    const fasciaQuads = [];
    for (let i = 0; i < nOrig; i++) {
      const iNext = (i + 1) % nOrig;
      const ea = eavePts[i], eb = eavePts[iNext];
      const wa = wallOffsetPts[i], wb = wallOffsetPts[iNext];
      const ed = edges[i];
      /* Outward normal of edge i in 3D XZ (where 2D CCW inward is [-dir.y, dir.x]): outward is [dir.y, 0, -dir.x] = [-nIn.x, 0, -nIn.y] */
      const nOut = [-ed.nIn[0], 0, -ed.nIn[1]];
      const yTop = eaveY, yBot = eaveY - fasciaH;
      fasciaQuads.push({
        normal: nOut,
        pts: [
          [ea[0], yBot, ea[1]],
          [eb[0], yBot, eb[1]],
          [eb[0], yTop, eb[1]],
          [ea[0], yTop, ea[1]]
        ]
      });
      if (overhang > 0.02) {
        soffitQuads.push({
          normal: [0, -1, 0],
          pts: [
            [wa[0], yBot, wa[1]],
            [wb[0], yBot, wb[1]],
            [eb[0], yBot, eb[1]],
            [ea[0], yBot, ea[1]]
          ]
        });
      }
    }

    return {
      faces,
      soffitQuads,
      fasciaQuads,
      arcs,
      eavePoly: eavePts,
      wallPoly: poly,
      faceCount: faces.length,
      ridgeCount,
      valleyCount,
      apexY
    };
  }

  /* Convenience L-shaped footprint polygon in 2D XZ: main hall [cxM, czM, wM, dM] + projecting front/side wing */
  function lFootprint(mainW, mainD, wingW, wingD, side) {
    const s = (side == null || side >= 0) ? 1 : -1;
    const hw = mainW * 0.5, hd = mainD * 0.5;
    if (s > 0) {
      /* Wing projects +Z from right side [hw - wingW .. hw] */
      return [
        [-hw, -hd],
        [hw, -hd],
        [hw, hd + wingD],
        [hw - wingW, hd + wingD],
        [hw - wingW, hd],
        [-hw, hd]
      ];
    }
    /* Wing projects +Z from left side [-hw .. -hw + wingW] */
    return [
      [-hw, -hd],
      [hw, -hd],
      [hw, hd],
      [-hw + wingW, hd],
      [-hw + wingW, hd + wingD],
      [-hw, hd + wingD]
    ];
  }

  /* Convenience T-shaped footprint polygon in 2D XZ: main bar mainW x mainD + centered +Z stem stemW x stemD */
  function tFootprint(mainW, mainD, stemW, stemD) {
    const hw = mainW * 0.5, hd = mainD * 0.5, sw = stemW * 0.5;
    return [
      [-hw, -hd],
      [hw, -hd],
      [hw, hd],
      [sw, hd],
      [sw, hd + stemD],
      [-sw, hd + stemD],
      [-sw, hd],
      [-hw, hd]
    ];
  }

  /* Convenience U-shaped courtyard footprint polygon in 2D XZ: outer w x d with open +Z court courtW x courtD */
  function uFootprint(w, d, courtW, courtD) {
    const hw = w * 0.5, hd = d * 0.5, cw = courtW * 0.5;
    return [
      [-hw, -hd],
      [hw, -hd],
      [hw, hd],
      [cw, hd],
      [cw, hd - courtD],
      [-cw, hd - courtD],
      [-cw, hd],
      [-hw, hd]
    ];
  }

  return {
    straightSkeleton,
    gableWeights,
    triangulate2d,
    signedArea2,
    lFootprint,
    tFootprint,
    uFootprint
  };
})();
if (typeof module !== 'undefined') module.exports = KROOF;

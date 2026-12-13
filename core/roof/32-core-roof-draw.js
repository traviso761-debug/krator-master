/* ================================================================= CORE ROOF: Three.js & core/engine Draw Adapters (32-core-roof-draw.js)
   [draw]: renders a KROOF.straightSkeleton() record either into core/engine's merged material buckets (drawEngine)
   or as standalone THREE.BufferGeometry / THREE.Group meshes for VERN / F kits (drawThree).
   Needs: core/roof/10-core-roof.js. */
const KROOF_DRAW = (function () {
  'use strict';

  function pushQuadCCW(pos, nor, uv, idx, q, n, tl) {
    const p = q.pts;
    const ux = p[1][0] - p[0][0], uy = p[1][1] - p[0][1], uz = p[1][2] - p[0][2];
    const vx = p[3][0] - p[0][0], vy = p[3][1] - p[0][1], vz = p[3][2] - p[0][2];
    const cx = uy * vz - uz * vy, cy = uz * vx - ux * vz, cz = ux * vy - uy * vx;
    const base = pos.length / 3;
    const wLen = Math.hypot(ux, uy, uz) / tl;
    const hLen = Math.hypot(vx, vy, vz) / tl;
    const uvs = [[0, 0], [wLen, 0], [wLen, hLen], [0, hLen]];
    for (let k = 0; k < 4; k++) {
      pos.push(p[k][0], p[k][1], p[k][2]);
      nor.push(n[0], n[1], n[2]);
      uv.push(uvs[k][0], uvs[k][1]);
    }
    if (cx * n[0] + cy * n[1] + cz * n[2] >= 0) {
      idx.push(base, base + 1, base + 2, base, base + 2, base + 3);
    } else {
      idx.push(base, base + 2, base + 1, base, base + 3, base + 2);
    }
  }

  /* Emits a KROOF solution into core/engine (`emit`, `mkGeo`, `fixWind`, `beam`) with underside soffit lining + 3D ridge caps */
  function drawEngine(sol, o) {
    if (!sol || !sol.faces || !sol.faces.length) return;
    const opt = o == null ? {} : o;
    const roofMk = opt.roofMk || 'tile';
    const soffitMk = opt.soffitMk || 'wood';
    const ridgeMk = opt.ridgeMk || roofMk;
    const valleyMk = opt.valleyMk || soffitMk;
    const roofCol = opt.roofCol;
    const soffitCol = opt.soffitCol;
    const ridgeCol = opt.ridgeCol == null ? roofCol : opt.ridgeCol;
    const valleyCol = opt.valleyCol == null ? soffitCol : opt.valleyCol;
    const ridgeR = opt.ridgeR == null ? 0.085 : +opt.ridgeR;
    const tlRoof = (typeof TILE !== 'undefined' && TILE[roofMk]) ? TILE[roofMk] : 1;
    const tlSof = (typeof TILE !== 'undefined' && TILE[soffitMk]) ? TILE[soffitMk] : 1;

    const rPos = [], rNor = [], rUv = [], rIdx = [];
    const sPos = [], sNor = [], sUv = [], sIdx = [];

    for (let fi = 0; fi < sol.faces.length; fi++) {
      const F = sol.faces[fi], n = F.normal;
      for (let ti = 0; ti < F.tris.length; ti++) {
        const tri = F.tris[ti], tuv = F.uvs[ti];
        const bTop = rPos.length / 3;
        for (let k = 0; k < 3; k++) {
          rPos.push(tri[k][0], tri[k][1], tri[k][2]);
          rNor.push(n[0], n[1], n[2]);
          rUv.push(tuv[k][0] / tlRoof, tuv[k][1] / tlRoof);
        }
        rIdx.push(bTop, bTop + 1, bTop + 2);

        /* Inset -0.045 m underside soffit lining so street-level upward views and X-cutaway never backface-cull */
        const bBot = sPos.length / 3;
        const order = [0, 2, 1];
        for (let k = 0; k < 3; k++) {
          const ok = order[k];
          sPos.push(tri[ok][0] - n[0] * 0.045, tri[ok][1] - n[1] * 0.045, tri[ok][2] - n[2] * 0.045);
          sNor.push(-n[0], -n[1], -n[2]);
          sUv.push(tuv[ok][0] / tlSof, tuv[ok][1] / tlSof);
        }
        sIdx.push(bBot, bBot + 1, bBot + 2);
      }
    }

    for (let qi = 0; qi < sol.fasciaQuads.length; qi++) {
      pushQuadCCW(sPos, sNor, sUv, sIdx, sol.fasciaQuads[qi], sol.fasciaQuads[qi].normal, tlSof);
    }
    for (let qi = 0; qi < sol.soffitQuads.length; qi++) {
      pushQuadCCW(sPos, sNor, sUv, sIdx, sol.soffitQuads[qi], sol.soffitQuads[qi].normal, tlSof);
    }

    if (rIdx.length) {
      emit(roofMk, fixWind(mkGeo(rPos, rNor, rUv, rIdx)), null, roofCol, { su: 1, sv: 1 });
    }
    if (sIdx.length) {
      emit(soffitMk, fixWind(mkGeo(sPos, sNor, sUv, sIdx)), null, soffitCol, { su: 1, sv: 1 });
    }

    if (ridgeR > 0.005 && typeof beam === 'function') {
      for (let ai = 0; ai < sol.arcs.length; ai++) {
        const arc = sol.arcs[ai];
        if (arc.kind === 'valley') {
          beam(valleyMk, [arc.a[0], arc.a[1] - 0.01, arc.a[2]], [arc.b[0], arc.b[1] - 0.01, arc.b[2]], ridgeR * 0.72, valleyCol, false);
        } else {
          const rCap = arc.kind === 'ridge' ? ridgeR * 1.12 : ridgeR;
          beam(ridgeMk, [arc.a[0], arc.a[1] + 0.02, arc.a[2]], [arc.b[0], arc.b[1] + 0.02, arc.b[2]], rCap, ridgeCol, true, 6);
        }
      }
    }
  }

  /* Builds standalone THREE.Group of roof + soffit + ridge cap meshes for VERN / F / Three.js kits */
  function drawThree(T3, sol, mats, o) {
    if (!T3 || !sol || !sol.faces || !sol.faces.length) return null;
    const opt = o == null ? {} : o;
    const tileM = opt.tileM == null ? 1.6 : +opt.tileM;
    const ridgeR = opt.ridgeR == null ? 0.085 : +opt.ridgeR;
    const grp = new T3.Group();

    const rPos = [], rNor = [], rUv = [], rIdx = [];
    const sPos = [], sNor = [], sUv = [], sIdx = [];

    for (let fi = 0; fi < sol.faces.length; fi++) {
      const F = sol.faces[fi], n = F.normal;
      for (let ti = 0; ti < F.tris.length; ti++) {
        const tri = F.tris[ti], tuv = F.uvs[ti];
        const bTop = rPos.length / 3;
        for (let k = 0; k < 3; k++) {
          rPos.push(tri[k][0], tri[k][1], tri[k][2]);
          rNor.push(n[0], n[1], n[2]);
          rUv.push(tuv[k][0] / tileM, tuv[k][1] / tileM);
        }
        rIdx.push(bTop, bTop + 1, bTop + 2);

        const bBot = sPos.length / 3;
        const order = [0, 2, 1];
        for (let k = 0; k < 3; k++) {
          const ok = order[k];
          sPos.push(tri[ok][0] - n[0] * 0.045, tri[ok][1] - n[1] * 0.045, tri[ok][2] - n[2] * 0.045);
          sNor.push(-n[0], -n[1], -n[2]);
          sUv.push(tuv[ok][0] / tileM, tuv[ok][1] / tileM);
        }
        sIdx.push(bBot, bBot + 1, bBot + 2);
      }
    }

    for (let qi = 0; qi < sol.fasciaQuads.length; qi++) {
      pushQuadCCW(sPos, sNor, sUv, sIdx, sol.fasciaQuads[qi], sol.fasciaQuads[qi].normal, tileM);
    }
    for (let qi = 0; qi < sol.soffitQuads.length; qi++) {
      pushQuadCCW(sPos, sNor, sUv, sIdx, sol.soffitQuads[qi], sol.soffitQuads[qi].normal, tileM);
    }

    function makeMesh(pos, nor, uv, idx, mat) {
      const g = new T3.BufferGeometry();
      g.setAttribute('position', new T3.Float32BufferAttribute(pos, 3));
      g.setAttribute('normal', new T3.Float32BufferAttribute(nor, 3));
      g.setAttribute('uv', new T3.Float32BufferAttribute(uv, 2));
      g.setIndex(idx);
      const m = new T3.Mesh(g, mat);
      m.castShadow = true;
      m.receiveShadow = true;
      return m;
    }

    if (rIdx.length && mats && mats.roof) grp.add(makeMesh(rPos, rNor, rUv, rIdx, mats.roof));
    if (sIdx.length && mats && (mats.soffit || mats.roof)) grp.add(makeMesh(sPos, sNor, sUv, sIdx, mats.soffit || mats.roof));

    if (ridgeR > 0.005 && mats && (mats.ridge || mats.roof)) {
      const up = new T3.Vector3(0, 1, 0);
      for (let ai = 0; ai < sol.arcs.length; ai++) {
        const arc = sol.arcs[ai];
        if (arc.kind === 'valley') continue;
        const va = new T3.Vector3(arc.a[0], arc.a[1] + 0.02, arc.a[2]);
        const vb = new T3.Vector3(arc.b[0], arc.b[1] + 0.02, arc.b[2]);
        const dir = new T3.Vector3().subVectors(vb, va);
        const len = dir.length();
        if (len < 0.04) continue;
        const cg = new T3.CylinderGeometry(ridgeR, ridgeR, len, 6, 1);
        const cm = new T3.Mesh(cg, mats.ridge || mats.roof);
        cm.position.copy(va).addScaledVector(dir, 0.5);
        cm.quaternion.setFromUnitVectors(up, dir.normalize());
        cm.castShadow = true;
        grp.add(cm);
      }
    }
    return grp;
  }

  function pushPrism(pos, nor, uv, idx, a, b, rad, segs, tileM) {
    const dx = b[0] - a[0], dy = b[1] - a[1], dz = b[2] - a[2];
    const len = Math.hypot(dx, dy, dz);
    if (len < 0.04) return;
    const tx = dx / len, ty = dy / len, tz = dz / len;
    let ux = -tz, uy = 0, uz = tx;
    let ul = Math.hypot(ux, uy, uz);
    if (ul < 1e-4) { ux = 1; uy = 0; uz = 0; ul = 1; }
    ux /= ul; uz /= ul;
    const vx = ty * uz - tz * uy, vy = tz * ux - tx * uz, vz = tx * uy - ty * ux;
    const nS = segs || 6;
    for (let s = 0; s < nS; s++) {
      const a0 = (s / nS) * Math.PI * 2, a1 = ((s + 1) / nS) * Math.PI * 2;
      const c0 = Math.cos(a0), s0 = Math.sin(a0), c1 = Math.cos(a1), s1 = Math.sin(a1);
      const nx = (ux * (c0 + c1) + vx * (s0 + s1)) * 0.5;
      const ny = (uy * (c0 + c1) + vy * (s0 + s1)) * 0.5;
      const nz = (uz * (c0 + c1) + vz * (s0 + s1)) * 0.5;
      const nl = Math.hypot(nx, ny, nz) || 1;
      const p0 = [a[0] + (ux * c0 + vx * s0) * rad, a[1] + (uy * c0 + vy * s0) * rad, a[2] + (uz * c0 + vz * s0) * rad];
      const p1 = [b[0] + (ux * c0 + vx * s0) * rad, b[1] + (uy * c0 + vy * s0) * rad, b[2] + (uz * c0 + vz * s0) * rad];
      const p2 = [b[0] + (ux * c1 + vx * s1) * rad, b[1] + (uy * c1 + vy * s1) * rad, b[2] + (uz * c1 + vz * s1) * rad];
      const p3 = [a[0] + (ux * c1 + vx * s1) * rad, a[1] + (uy * c1 + vy * s1) * rad, a[2] + (uz * c1 + vz * s1) * rad];
      pushQuadCCW(pos, nor, uv, idx, { pts: [p0, p1, p2, p3] }, [nx / nl, ny / nl, nz / nl], tileM);
    }
  }

  let _kitSeq = 0;
  /* Emits a KROOF solution into VERN / HL / HYK instanced KIT.defs + KIT.items via kdef & kput */
  function drawKit(T3, sol, mats, o) {
    if (!T3 || !sol || !sol.faces || !sol.faces.length) return null;
    const opt = o == null ? {} : o;
    const kitObj = opt.KIT || (typeof KIT !== 'undefined' ? KIT : null);
    const kdefFn = opt.kdef || (typeof kdef === 'function' ? kdef : null);
    const kputFn = opt.kput || (typeof kput === 'function' ? kput : null);
    if (!kitObj || !kdefFn || !kputFn || !mats || !mats.roof) return null;

    const tileM = opt.tileM == null ? 1.6 : +opt.tileM;
    const ridgeR = opt.ridgeR == null ? 0.085 : +opt.ridgeR;
    const ox = opt.x == null ? 0 : +opt.x;
    const oy = opt.y == null ? 0 : +opt.y;
    const oz = opt.z == null ? 0 : +opt.z;
    const ry = opt.ry == null ? 0 : +opt.ry;
    const qRot = ry ? new T3.Quaternion().setFromAxisAngle(new T3.Vector3(0, 1, 0), ry) : null;

    const rPos = [], rNor = [], rUv = [], rIdx = [];
    const sPos = [], sNor = [], sUv = [], sIdx = [];
    const cPos = [], cNor = [], cUv = [], cIdx = [];

    for (let fi = 0; fi < sol.faces.length; fi++) {
      const F = sol.faces[fi], n = F.normal;
      for (let ti = 0; ti < F.tris.length; ti++) {
        const tri = F.tris[ti], tuv = F.uvs[ti];
        const bTop = rPos.length / 3;
        for (let k = 0; k < 3; k++) {
          rPos.push(tri[k][0], tri[k][1], tri[k][2]);
          rNor.push(n[0], n[1], n[2]);
          rUv.push(tuv[k][0] / tileM, tuv[k][1] / tileM);
        }
        rIdx.push(bTop, bTop + 1, bTop + 2);

        const bBot = sPos.length / 3;
        const order = [0, 2, 1];
        for (let k = 0; k < 3; k++) {
          const ok = order[k];
          sPos.push(tri[ok][0] - n[0] * 0.045, tri[ok][1] - n[1] * 0.045, tri[ok][2] - n[2] * 0.045);
          sNor.push(-n[0], -n[1], -n[2]);
          sUv.push(tuv[ok][0] / tileM, tuv[ok][1] / tileM);
        }
        sIdx.push(bBot, bBot + 1, bBot + 2);
      }
    }

    for (let qi = 0; qi < sol.fasciaQuads.length; qi++) {
      pushQuadCCW(sPos, sNor, sUv, sIdx, sol.fasciaQuads[qi], sol.fasciaQuads[qi].normal, tileM);
    }
    for (let qi = 0; qi < sol.soffitQuads.length; qi++) {
      pushQuadCCW(sPos, sNor, sUv, sIdx, sol.soffitQuads[qi], sol.soffitQuads[qi].normal, tileM);
    }

    if (ridgeR > 0.005) {
      for (let ai = 0; ai < sol.arcs.length; ai++) {
        const arc = sol.arcs[ai];
        if (arc.kind === 'valley') {
          pushPrism(sPos, sNor, sUv, sIdx, [arc.a[0], arc.a[1] - 0.01, arc.a[2]], [arc.b[0], arc.b[1] - 0.01, arc.b[2]], ridgeR * 0.72, 6, tileM);
        } else {
          const rc = arc.kind === 'ridge' ? ridgeR * 1.15 : ridgeR;
          pushPrism(cPos, cNor, cUv, cIdx, [arc.a[0], arc.a[1] + 0.02, arc.a[2]], [arc.b[0], arc.b[1] + 0.02, arc.b[2]], rc, 6, tileM);
        }
      }
    }

    function defAndPut(tag, pos, nor, uv, idx, mat, col) {
      if (!idx.length || !mat) return;
      const g = new T3.BufferGeometry();
      g.setAttribute('position', new T3.Float32BufferAttribute(pos, 3));
      g.setAttribute('normal', new T3.Float32BufferAttribute(nor, 3));
      g.setAttribute('uv', new T3.Float32BufferAttribute(uv, 2));
      g.setIndex(idx);
      _kitSeq = (_kitSeq + 1) | 0;
      let nm = 'kroof_' + tag + '_' + _kitSeq;
      while (kitObj.defs && kitObj.defs[nm]) { _kitSeq++; nm = 'kroof_' + tag + '_' + _kitSeq; }
      kdefFn(nm, g, mat);
      kputFn(nm, [ox, oy, oz], qRot, [1, 1, 1], col || null);
    }

    defAndPut('top', rPos, rNor, rUv, rIdx, mats.roof, opt.roofCol);
    defAndPut('sof', sPos, sNor, sUv, sIdx, mats.soffit || mats.roof, opt.soffitCol);
    defAndPut('cap', cPos, cNor, cUv, cIdx, mats.ridge || mats.roof, opt.ridgeCol == null ? opt.roofCol : opt.ridgeCol);
    return true;
  }

  return { drawEngine, drawThree, drawKit };
})();
if (typeof module !== 'undefined') module.exports = KROOF_DRAW;

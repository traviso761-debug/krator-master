/* ======================================================================
   Voth: procedural modular Scrap Voth housing (voth-scrap-modular)
   culture: 'voth'   |   source: 'voth-scrap-modular'
   Draws pure [G data] records from VSMOD (mod/voth-scrap-mod-record.js).
   Obeys PLAN-SCRAP.md: the Dunmer/Vothic body stays in charge while Ancient
   salvage occupies homologous Vothic forms (ribbed tank-head domes, overlapping
   olive-verdigris hull-plate carapaces, lapped verdigris hip roofs, upper-storey
   ash-white panel courses over stone/basalt base, blackened girder buttresses,
   bronze-framed slit glass, and cable balustrades under bronze top-rails).
   ====================================================================== */
(function () {
  'use strict';

  /* ---- Scrap Voth ashen + weathered salvage palette (PLAN-SCRAP.md) ---- */
  const STONE_POOR = [0x8b8069, 0x7e7460, 0x968b73, 0x726851, 0x877d66];
  const STONE = [0x8c8579, 0x958e80, 0x87816f, 0x97907f, 0x9a9384, 0x8f8873];
  const BASALT = [0x2b2a28, 0x322f2b, 0x242220];
  const MUD = [0x6b5c46, 0x76664d, 0x6f6149];
  const PANEL = [0xc9c6bb, 0xbfbcb1, 0xd2cfc4, 0xb8b5aa];
  const VERD = [0x5f8a74, 0x557d69, 0x6a957f];
  const CONT = [0x585d56, 0x66584d, 0x4e585a, 0x615d52];
  const PORPH = [0x5e1e2d, 0x6a2434, 0x521826];
  const SAIL = [0xcfc2a3, 0xc0b190, 0xb8a880, 0xa89878];
  const BANNER = [0x7a2028, 0x8a2f2a, 0x5c4028, 0xcbb08e, 0x8d7a5e];
  const TIMBERS = [0x4a3a28, 0x5a4a34, 0x5d5140];
  const IZIZ_ORANGE = 0xc96428;
  const STEEL = 0x34322e, BRONZE = 0xa8823e, GOLD = 0xd0a53c, GLASSC = 0x7fb2cc, CABLE = 0x2c2e32;
  const DOOR = 0x1c1a16, GLOW = 0xffcf87, LEAF = 0x4e5a34;

  /* ---- library PBR detail-map surface families (materials.json) ---- */
  const FS = 'vsStone/stone', FB = 'vsBasalt/stone', FM = 'vsMud/stone';
  const FP = 'vsPanel/plastic', FV = 'vsVerd/plastic', FT = 'vsSteel/metal';
  const FZ = 'vsBronze/bronze', FG = 'vsBronze/gold', FW = 'vsWood/wood';
  const FC = 'vsCloth/cloth', FK = 'vsCont/metal';

  function walkRec(F, kind, ax, ay, az, bx, by, bz, w) {
    if (F.walk) { F.walk(kind, ax, ay, az, bx, by, bz, w); return; }
    const R = typeof window !== 'undefined' ? window.KWALK_REC : null;
    if (!R) return;
    const c = Math.cos(F.ry || 0), s = Math.sin(F.ry || 0), y = F.y || 0;
    R.push({
      kind: kind,
      a: [F.x + ax * c + az * s, F.z - ax * s + az * c, y + ay],
      b: [F.x + bx * c + bz * s, F.z - bx * s + bz * c, y + by],
      w: w
    });
  }

  function pickIdx(arr, seed, tag) {
    return arr[KMODHOUSE.irng(seed, tag, 0, arr.length - 1)];
  }

  function roofPrim(F, x, y, z, w, h, d, col, fam) {
    if (Math.abs(w - d) > 0.05) F.hipRoof(x, y, z, w, h, d, 0, col, fam);
    else F.pyrRoof(x, y, z, w, h, d, 0, col, fam);
  }

  function resolvePalette(H) {
    const sd = H.seed, st = H.style.stoneTone;
    const base = pickIdx(BASALT, sd, 'bas');
    let wall, wallFam = FS;
    if (st === 'stone_poor') { wall = pickIdx(STONE_POOR, sd, 'wl'); wallFam = FS; }
    else if (st === 'mud_ash') { wall = pickIdx(MUD, sd, 'wl'); wallFam = FM; }
    else if (st === 'basalt_ash') { wall = shade(pickIdx(STONE, sd, 'wl'), -0.15); wallFam = FS; }
    else { wall = pickIdx(STONE, sd, 'wl'); wallFam = FS; }

    return {
      wall: wall,
      wallFam: wallFam,
      trim: shade(wall, -0.16),
      base: base,
      mud: pickIdx(MUD, sd, 'md'),
      panel: pickIdx(PANEL, sd, 'pn'),
      verd: pickIdx(VERD, sd, 'vd'),
      cont: pickIdx(CONT, sd, 'ct'),
      timber: pickIdx(TIMBERS, sd, 'tm'),
      cloth: SAIL[H.style.clothIdx % SAIL.length],
      banner: BANNER[H.style.bannerIdx % BANNER.length],
      porph: H.style.porphyry ? pickIdx(PORPH, sd, 'pp') : null,
      gold: H.style.goldTrim ? GOLD : BRONZE,
      goldFam: H.style.goldTrim ? FG : FZ,
      lit: !!H.style.lit
    };
  }

  /* ---- Scrap Voth face-normal & homologous salvage kit ---- */
  function makeKit(F, P, H) {
    const K = {}, N = [[0, 1], [0, -1], [1, 0], [-1, 0]];
    K.at = function (B, s, u, off) {
      const n = N[s];
      return s < 2 ? [B.x + u, B.z + n[1] * (B.d / 2 + off)] : [B.x + n[0] * (B.w / 2 + off), B.z + u];
    };
    K.fb = function (B, s, u, y, along, h, dep, off, col, fam) {
      const p = K.at(B, s, u, off);
      F.box(p[0], y, p[1], s < 2 ? along : dep, h, s < 2 ? dep : along, 0, col, fam || FS);
    };
    K.dia = function (B, s, u, y, k, off, col, fam, th) {
      const p = K.at(B, s, u, off), L = k * Math.SQRT2, t = th || 0.07;
      if (s < 2) F.beam(p[0] - k / 2, y - k / 2, p[1], p[0] + k / 2, y + k / 2, p[1], L, t, col, fam || FZ);
      else F.beam(p[0], y - k / 2, p[1] - k / 2, p[0], y + k / 2, p[1] + k / 2, t, L, col, fam || FZ);
    };

    /* weathered ash-white Ancient panels in courses (UPPER storeys ONLY!) */
    K.plates = function (B, s, y0, h, o) {
      o = o || {};
      const along = s < 2 ? B.w : B.d;
      const n = Math.max(2, Math.round(along / (o.pw || 1.35)));
      const m = Math.max(1, Math.round(h / (o.ph || 0.88)));
      const pw = along / n, ph = h / m, g = 0.05;
      for (let i = 0; i < n; i++) {
        for (let j = 0; j < m; j++) {
          const u = -along / 2 + pw * (i + 0.5), yy = y0 + j * ph;
          if (o.skip && o.skip(u, yy + ph / 2)) continue;
          const isBand = o.porphBand && j === m - 1 && P.porph;
          const col = isBand ? P.porph : PANEL[(i * 5 + j * 3) % PANEL.length];
          K.fb(B, s, u, yy + g / 2, pw - g, ph - g, 0.07, 0.035, col, FP);
        }
      }
    };

    /* Dunmer-tall bronze-framed Ancient slit window */
    K.slit = function (B, s, u, y, w, h, kind, o) {
      o = o || {};
      const off = o.off || 0;
      const lit = o.lit != null ? o.lit : (kind === 'lit_amber_slit' || (P.lit && s === 0));
      K.fb(B, s, u, y, w, h, 0.24, off - 0.06, lit ? GLOW : DOOR, lit ? 'glow' : FW);
      if (!lit) K.fb(B, s, u, y + 0.03, w - 0.06, h - 0.06, 0.03, off + 0.05, GLASSC, 'glass');
      [-1, 1].forEach(function (k) {
        K.fb(B, s, u + k * (w / 2 + 0.045), y - 0.04, 0.09, h + 0.08, 0.12, off + 0.03, BRONZE, FZ);
      });
      if (y > 0.2) K.fb(B, s, u, y - 0.12, w + 0.28, 0.12, 0.22, off + 0.05, P.trim, FS);
      if (kind === 'shuttered_panel_win') {
        [-1, 1].forEach(function (k) {
          K.fb(B, s, u + k * (w / 2 + 0.3), y + 0.04, 0.34, h - 0.08, 0.05, off + 0.08, P.panel, FP);
        });
      }
      if (o.dia) K.dia(B, s, u, y + h + 0.28, 0.28, off + 0.05, BRONZE, FZ, 0.05);
    };

    /* stone-jamb door under blackened girder lintel + bronze/gold panel diamond */
    K.door = function (B, s, u, y, dw, dh, o) {
      o = o || {};
      const off = o.off || 0, ground = o.ground != null ? o.ground : 0;
      const leafCol = o.main && P.porph ? P.porph : (o.panel ? P.panel : P.timber);
      K.fb(B, s, u, y, dw, dh, 0.22, off - 0.04, DOOR, FW);
      K.fb(B, s, u, y, dw - 0.1, dh - 0.04, 0.1, off + 0.04, leafCol, o.panel ? FP : FW);
      [-1, 1].forEach(function (k) {
        K.fb(B, s, u + k * (dw / 2 + 0.15), y, 0.3, dh + 0.08, 0.36, off + 0.08, P.trim, FS);
      });
      /* blackened steel I-girder lintel */
      K.fb(B, s, u, y + dh + 0.04, dw + 0.75, 0.26, 0.32, off + 0.1, STEEL, FT);

      /* masonry step down to ground */
      const rise = y - ground;
      if (rise > 0.08) {
        const n = Math.max(1, Math.min(4, Math.round(rise / 0.22)));
        for (let i = 0; i < n; i++) {
          const dep = 0.26 * (i + 1);
          K.fb(B, s, u, ground, dw + 0.55 + 0.08 * i, rise * (n - i) / n, dep, off + dep / 2, P.base, FB);
        }
      } else {
        K.fb(B, s, u, ground, dw + 0.55, 0.12, 0.52, off + 0.24, P.base, FB);
      }

      /* bronze/gold panel diamond or Hook Sun Canton door_trim graft */
      const gAwn = o.main && H.grafts ? H.grafts['G.awning'] : null;
      const hoodId = gAwn || o.hood;
      const hasHood = !!(hoodId && hoodId !== 'awn_none');
      if (o.crest) {
        const gTrim = o.main && H.grafts ? H.grafts['G.door_trim'] : null;
        const cy = y + dh + (hasHood ? 0.88 : 0.76);
        if (gTrim === 'iziz-vernacular:sun_medallion') {
          K.fb(B, s, u, cy - 0.22, 0.48, 0.44, 0.08, off + 0.08, BRONZE, FZ);
          K.dia(B, s, u, cy, 0.34, off + 0.11, GOLD, FG, 0.06);
          const mp = K.at(B, s, u, off + 0.15);
          F.ball(mp[0], cy, mp[1], 0.14, GOLD, FG);
        } else if (gTrim === 'voth:ash_diamond_crest') {
          K.dia(B, s, u, cy, 0.44, off + 0.12, 0xe4ddd0, FS, 0.08);
          K.dia(B, s, u, cy, 0.24, off + 0.15, PORPH[0], FS, 0.06);
        } else {
          K.dia(B, s, u, cy, o.main && P.porph ? 0.5 : 0.38, off + 0.12, P.gold, P.goldFam, 0.08);
          K.dia(B, s, u, cy, o.main && P.porph ? 0.3 : 0.22, off + 0.15, P.panel, FP, 0.06);
        }
      }

      /* fixture_light graft or Ancient glass bracket lantern */
      const gLight = o.main && H.grafts ? H.grafts['G.fixture_light'] : null;
      if (gLight === 'iziz-vernacular:harbour_lantern' || (o.main && P.lit)) {
        const lu = u + (dw / 2 + 0.46), lp = K.at(B, s, lu, off + 0.24);
        F.rod(lp[0], y + dh - 0.05, lp[1] - (s < 2 ? 0.2 : 0), lp[0], y + dh - 0.05, lp[1], 0.03, STEEL, FT);
        F.cyl(lp[0], y + dh - 0.38, lp[1], 0.11, 0.3, 0, GLOW, 'glow');
        F.cone(lp[0], y + dh - 0.08, lp[1], 0.15, 0.12, 0, gLight ? STEEL : BRONZE, gLight ? FT : FZ);
      }

      /* door hood / Hook Sun Canton awning graft (bracketed, zero doorway obstruction!) */
      if (hasHood) {
        const hw = dw + 1.0, proj = 1.08, hy = y + dh + 0.34;
        if (hoodId === 'iziz-vernacular:orange_awning') {
          K.fb(B, s, u, hy, hw, 0.08, proj, off + proj / 2, IZIZ_ORANGE, FC);
          K.fb(B, s, u, hy - 0.22, hw, 0.22, 0.04, off + proj, shade(IZIZ_ORANGE, -0.15), FC);
        } else if (hoodId === 'iziz-vernacular:eave_gourds') {
          K.fb(B, s, u, hy, hw, 0.14, 0.45, off + 0.22, P.timber, FW);
          [-0.45, 0, 0.45].forEach(function (du) {
            const gp = K.at(B, s, u + du, off + 0.38);
            F.blob(gp[0], hy - 0.16, gp[1], 0.1, 0.22, 0, 0xc48a3a, FW);
          });
        } else if (hoodId === 'voth:canton_frame_canopy') {
          K.fb(B, s, u, hy, hw, 0.07, proj, off + proj / 2, P.cloth, FC);
          K.fb(B, s, u, hy - 0.1, hw, 0.1, 0.1, off + proj - 0.05, P.timber, FW);
        } else if (hoodId === 'verd_plate_visor') {
          K.fb(B, s, u, hy, hw, 0.08, proj, off + proj / 2, P.verd, FV);
        } else {
          K.fb(B, s, u, hy, hw, 0.08, proj, off + proj / 2, P.panel, FP);
        }
        if (hoodId !== 'iziz-vernacular:eave_gourds') {
          [-1, 1].forEach(function (k) {
            const a = K.at(B, s, u + k * (hw / 2 - 0.12), off + 0.04);
            const b = K.at(B, s, u + k * (hw / 2 - 0.12), off + proj - 0.08);
            F.beam(a[0], hy - 0.55, a[1], b[0], hy - 0.04, b[1], 0.09, 0.09, STEEL, FT);
          });
        }
      }
    };

    /* stood-up cylindrical fuel tank + blackened steel hoop bands */
    K.tank = function (x, z, y, r, h, col) {
      F.cyl(x, y, z, r, h, 0, col || P.panel, FP);
      for (let yy = 1.35; yy < h - 0.25; yy += 1.45) {
        F.cyl(x, y + yy - 0.05, z, r + 0.04, 0.1, 0, STEEL, FT);
      }
      return y + h;
    };

    /* girder-ribbed Ancient tank-head dome + bronze/gilt finial */
    K.tankDome = function (x, z, y, r, h, ribs, finH, isGold) {
      F.dome(x, y, z, r, h, 0, shade(P.panel, -0.04), FP);
      const nr = ribs || 8;
      for (let i = 0; i < nr; i++) {
        const a = i / nr * TAU;
        let px = r * 1.01, py = 0;
        for (let k = 1; k <= 3; k++) {
          const t = k / 3 * Math.PI / 2, qx = r * 1.01 * Math.cos(t), qy = h * 1.01 * Math.sin(t);
          F.beam(x + Math.sin(a) * px, y + py, z + Math.cos(a) * px,
            x + Math.sin(a) * qx, y + qy, z + Math.cos(a) * qx, 0.08, 0.08, STEEL, FT);
          px = qx; py = qy;
        }
      }
      const fCol = isGold ? GOLD : BRONZE, fFam = isGold ? FG : FZ, fh = finH || 0.65;
      F.cyl(x, y + h - 0.05, z, 0.16, 0.18, 0, BRONZE, FZ);
      F.cyl(x, y + h + 0.12, z, 0.05, fh - 0.22, 0, fCol, fFam);
      F.ball(x, y + h + fh - 0.08, z, 0.14, fCol, fFam);
    };

    /* overlapping olive-verdigris hull-plate Redoran carapace with blackened girder ribs */
    K.carapace = function (x, z, y, w, d, h, nSeg) {
      const n = nSeg || 3, seg = d / n;
      for (let i = 0; i < n; i++) {
        const zc = z - d / 2 + seg * (i + 0.5);
        const hh = h * (1 - 0.07 * Math.abs(i - (n - 1) / 2));
        F.ell(x, y, zc, w / 2, hh, seg * 0.62, 0, shade(P.verd, i % 2 ? -0.05 : 0.03), FV);
        let px = -w / 2 - 0.02, py = 0;
        for (let k = 1; k <= 6; k++) {
          const t = k / 6 * Math.PI, qx = -Math.cos(t) * (w / 2 + 0.02), qy = Math.sin(t) * (hh + 0.02);
          F.beam(x + px, y + py, zc, x + qx, y + qy, zc, 0.11, 0.11, STEEL, FT);
          px = qx; py = qy;
        }
        F.cyl(x, y + hh - 0.04, zc, 0.2, 0.18, 0, BRONZE, FZ);
      }
    };

    /* bronze-cone-capped Velothi pylon */
    K.pylon = function (x, z, y, r, h) {
      F.frustum(x, y, z, r, r * 0.72, h, 0, shade(P.wall, -0.05), FS, 4);
      F.box(x, y + h, z, r * 1.65, 0.11, r * 1.65, 0, STEEL, FT);
      F.cone(x, y + h + 0.11, z, r * 0.82, r * 1.45, 0, BRONZE, FZ);
    };

    /* blackened I-girder flying buttress */
    K.buttress = function (px, pz, wx, wz, y0, hp, hw) {
      F.frustum(px, y0, pz, 0.42, 0.3, hp, 0, shade(P.wall, -0.06), FS, 4);
      F.cone(px, y0 + hp, pz, 0.34, 0.52, 0, BRONZE, FZ);
      F.beam(px, y0 + hp - 0.26, pz, wx, hw, wz, 0.24, 0.24, STEEL, FT);
    };

    /* cable balustrade under bronze top-rail */
    K.cableRail = function (x0, z0, x1, z1, y) {
      const L = Math.hypot(x1 - x0, z1 - z0), n = Math.max(1, Math.round(L / 1.45));
      for (let i = 0; i <= n; i++) {
        const t = i / n;
        F.box(x0 + (x1 - x0) * t, y, z0 + (z1 - z0) * t, 0.08, 0.96, 0.08, 0, STEEL, FT);
      }
      [0.36, 0.68].forEach(function (hh) { F.rod(x0, y + hh, z0, x1, y + hh, z1, 0.012, CABLE, FT); });
      F.rod(x0, y + 0.98, z0, x1, y + 0.98, z1, 0.032, BRONZE, FZ);
    };

    K.parapet = function (B, y, h, t, gaps) {
      for (let s = 0; s < 4; s++) {
        const L = s < 2 ? B.w : B.d;
        let segs = [[-L / 2, L / 2]];
        (gaps || []).forEach(function (g) {
          if (g.s !== s) return;
          const nx = [], a = g.u - g.len / 2, b = g.u + g.len / 2;
          segs.forEach(function (sg) {
            if (b <= sg[0] || a >= sg[1]) { nx.push(sg); return; }
            if (a > sg[0]) nx.push([sg[0], a]);
            if (b < sg[1]) nx.push([b, sg[1]]);
          });
          segs = nx;
        });
        segs.forEach(function (sg) {
          const len = sg[1] - sg[0], mid = (sg[0] + sg[1]) / 2;
          if (len < 0.08) return;
          K.fb(B, s, mid, y, len, h, t, -t / 2, P.wall, FS);
          K.fb(B, s, mid, y + h, len + 0.04, 0.1, t + 0.08, -t / 2, P.trim, FS);
        });
      }
      if (H.grafts && H.grafts['G.parapet_accent'] === 'voth:capped_pylon_finial') {
        [[-1, 1], [1, 1]].forEach(function (c) {
          K.pylon(B.x + c[0] * (B.w / 2 - 0.2), B.z + c[1] * (B.d / 2 - 0.2), y + h, 0.24, 0.68);
        });
      }
    };

    K.stair = function (x0, z0, x1, z1, y0, y1, wd) {
      const ax = Math.abs(x1 - x0) > Math.abs(z1 - z0);
      const L = ax ? (x1 - x0) : (z1 - z0);
      const n = Math.max(3, Math.round((y1 - y0) / 0.25));
      const run = L / n, rise = (y1 - y0) / n;
      walkRec(F, 'stair', x0, y0, z0, x1, y1, z1, wd);
      for (let i = 0; i < n; i++) {
        const c = run * (i + 0.5), top = y0 + rise * (i + 1);
        const cx = ax ? x0 + c : x0, cz = ax ? z0 : z0 + c;
        F.box(cx, y0, cz, ax ? Math.abs(run) + 0.02 : wd, top - y0, ax ? wd : Math.abs(run) + 0.02, 0,
          i % 2 ? shade(P.wall, -0.06) : shade(P.wall, -0.12), FS);
      }
      const rx = ax ? 0 : (x0 >= 0 ? wd / 2 - 0.06 : -wd / 2 + 0.06);
      const rz = ax ? (z0 >= 0 ? wd / 2 - 0.06 : -wd / 2 + 0.06) : 0;
      F.rod(x0 + rx, y0 + 0.85, z0 + rz, x1 + rx, y1 + 0.85, z1 + rz, 0.03, BRONZE, FZ);
      [0, 0.5, 1].forEach(function (t) {
        const px = x0 + (x1 - x0) * t + rx, pz = z0 + (z1 - z0) * t + rz, py = y0 + (y1 - y0) * t;
        F.box(px, py, pz, 0.07, 0.85, 0.07, 0, STEEL, FT);
      });
    };

    K.ladder = function (x, z, y0, y1, alongZ) {
      walkRec(F, 'ladder', x, y0, z, x, y1, z, 0.52);
      const sx = alongZ ? 0 : 0.23, sz = alongZ ? 0.23 : 0, top = y1 + 0.52;
      [-1, 1].forEach(function (k) {
        F.rod(x + k * sx, y0, z + k * sz, x + k * sx, top, z + k * sz, 0.038, STEEL, FT);
      });
      const n = Math.max(3, Math.floor((y1 - 0.08 - y0) / 0.30));
      for (let i = 1; i <= n; i++) {
        const yy = y0 + i * ((y1 - 0.08 - y0) / n);
        F.box(x, yy - 0.02, z, alongZ ? 0.06 : 0.46, 0.04, alongZ ? 0.46 : 0.06, 0, BRONZE, FZ);
      }
    };

    K.canopy = function (x, z, y, w, d, h) {
      const top = y + h;
      [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (c) {
        F.rod(x + c[0] * (w / 2 - 0.08), y, z + c[1] * (d / 2 - 0.08),
          x + c[0] * (w / 2 - 0.08), top - 0.04, z + c[1] * (d / 2 - 0.08), 0.05, P.timber, FW);
      });
      F.box(x, top - 0.04, z, w + 0.14, 0.06, d + 0.14, 0, P.cloth, FC);
    };

    K.jar = function (x, z, y, s) {
      F.ell(x, y + 0.34 * s, z, 0.24 * s, 0.34 * s, 0.24 * s, 0, 0x8a5a3a, FM);
      F.cyl(x, y + 0.64 * s, z, 0.13 * s, 0.12 * s, 0, 0x6b4a32, FM);
    };
    K.crate = function (x, z, y, s) {
      F.box(x, y, z, 0.7 * s, 0.56 * s, 0.7 * s, 0.15, shade(P.timber, 0.14), FW);
    };

    /* yard dress & Hook Sun Canton grafts */
    K.yardDress = function (x, z, y) {
      const yd = H.grafts && H.grafts['G.yard_dress'] ? H.grafts['G.yard_dress'] : H.slots['Y.dress'];
      if (yd === 'iziz-vernacular:rain_butt_planter') {
        F.cyl(x, y, z, 0.42, 0.92, 0, P.timber, FW);
        [0.2, 0.72].forEach(function (hh) { F.cyl(x, y + hh, z, 0.44, 0.06, 0, STEEL, FT); });
        F.blob(x, y + 1.12, z, 0.38, 0.44, 0, LEAF, FW);
      } else if (yd === 'iziz-vernacular:cargo_crates') {
        F.box(x, y, z, 0.82, 0.68, 0.82, 0.1, shade(P.timber, 0.18), FW);
        F.box(x, y + 0.68, z - 0.06, 0.58, 0.5, 0.58, -0.2, IZIZ_ORANGE, FW);
      } else if (yd === 'voth:velothi_yard_shrine') {
        F.frustum(x, y, z, 0.44, 0.34, 1.4, 0, P.trim, FS, 4);
        F.ball(x, y + 0.75, z + 0.32, 0.09, GLOW, 'glow');
        F.cone(x, y + 1.4, z, 0.36, 0.48, 0, BRONZE, FZ);
      } else if (yd === 'capsule_cistern_jars') {
        F.cyl(x, y, z, 0.52, 0.24, 0, P.base, FB);
        F.cyl(x, y + 0.24, z, 0.44, 0.92, 0, P.panel, FP);
        F.cyl(x, y + 0.7, z, 0.46, 0.07, 0, STEEL, FT);
      } else {
        K.jar(x, z, y, 0.95);
        K.crate(x + (x > 0 ? -0.62 : 0.62), z, y, 0.85);
      }
    };

    return K;
  }

  /* ================================================================ 8 SCRAP VOTH BUILDERS */
  function drawScrapHouse(F, H) {
    F.shift(-H.need.cx, -H.need.cz);
    const P = resolvePalette(H);
    const K = makeKit(F, P, H);
    const M = H.frame, sgn = M.stairSide;
    const w0 = H.slots['F.win.0'], w1 = H.slots['F.win.1'] || w0, ws = H.slots['S.win'];
    const hood = H.slots['F.awn'];

    if (M.kind === 'tank_hovel_cluster') {
      /* primary stood-up fuel tank on basalt foundation ring */
      F.cyl(0, 0, 0, M.r0 + 0.25, M.plinth, 0, P.base, FB);
      const top0 = K.tank(0, 0, M.plinth, M.r0, M.th0, P.panel);
      K.tankDome(0, 0, top0, M.r0 * 1.02, M.domeH0, 6, 0.55, false);
      const TB = { x: 0, z: 0, w: M.r0 * 2, d: M.r0 * 2 };
      K.door(TB, 0, 0, M.plinth, 1.0, 2.05, { ground: 0, crest: true, main: true, hood: hood, off: -0.06 });
      [1, sgn > 0 ? 2 : 3].forEach(function (s) { K.slit(TB, s, 0, M.plinth + 1.15, 0.36, 1.05, w0, { off: -0.08 }); });
      F.rod(M.r0 * 0.45, top0 + 0.4, -M.r0 * 0.45, M.r0 * 0.45, top0 + 1.35, -M.r0 * 0.45, 0.09, STEEL, FT);

      /* optional secondary stood-up fuel tank */
      if (M.twoTanks) {
        const tx1 = sgn * (M.r0 + M.r1 - 0.1), tz1 = -0.35;
        F.cyl(tx1, 0, tz1, M.r1 + 0.2, M.plinth, 0, P.base, FB);
        const top1 = K.tank(tx1, tz1, M.plinth, M.r1, M.th1, shade(P.panel, -0.05));
        K.tankDome(tx1, tz1, top1, M.r1 * 1.02, M.r1 * 0.45, 6, 0.42, false);
        K.slit({ x: tx1, z: tz1, w: M.r1 * 2, d: M.r1 * 2 }, 0, 0, M.plinth + 0.95, 0.32, 0.95, ws, { off: -0.06 });
      }

      /* battered mudbrick lean-to with inhabited roof terrace & walkRec ladder */
      const lx = -sgn * (M.r0 + M.leanW / 2 - 0.15), lz = 0.2;
      const LB = { x: lx, z: lz, w: M.leanW, d: M.leanD };
      F.box(lx, 0, lz, M.leanW + 0.24, 0.28, M.leanD + 0.24, 0, P.base, FB);
      F.frustum(lx, 0.28, lz, M.leanW / 2, M.leanW / 2 - 0.18, M.leanH - 0.28, 0, P.mud, FM, 4);
      F.box(lx, M.leanH, lz, M.leanW + 0.12, 0.16, M.leanD + 0.12, 0, shade(P.mud, -0.15), FM);
      K.door({ x: lx, z: lz, w: M.leanW - 0.2, d: M.leanD - 0.2 }, 0, 0, 0.28, 0.88, 1.85, { ground: 0 });
      K.canopy(lx, lz, M.leanH + 0.16, M.leanW - 0.55, M.leanD - 0.75, 2.0);
      K.jar(lx - 0.65, lz - 0.65, M.leanH + 0.16, 0.85);
      K.crate(lx + 0.55, lz + 0.55, M.leanH + 0.16, 0.78);
      K.ladder(lx - sgn * (M.leanW / 2 + 0.24), lz + 0.45, 0, M.leanH + 0.16, true);
      K.yardDress(sgn * (M.r0 * 0.7), M.r0 + 0.42, 0);
      return;
    }

    if (M.kind === 'carapace_shack') {
      /* low olive-verdigris hull-plate Redoran carapace over basalt & mudbrick dwarf walls */
      const B = { x: 0, z: 0, w: M.W, d: M.D };
      F.box(0, 0, 0, M.W + 0.5, M.plinth, M.D + 0.5, 0, P.base, FB);
      F.frustum(0, M.plinth, 0, M.W / 2, M.W / 2 - 0.22, M.H - M.plinth, 0, P.mud, FM, 4);
      K.carapace(0, 0, M.H, M.W - 0.35, M.D - 0.2, M.shellH, M.nShells);
      K.door(B, 0, -0.85, M.plinth, 0.96, 1.9, { ground: 0, crest: true, main: true, hood: hood, off: -0.14 });
      K.slit(B, 0, 1.25, M.plinth + 0.72, 0.36, 0.95, w0, { off: -0.14, dia: true });
      K.slit(B, 1, 0, M.plinth + 0.72, 0.36, 0.95, ws, { off: -0.14 });
      K.slit(B, sgn > 0 ? 2 : 3, 0, M.plinth + 0.72, 0.36, 0.95, ws, { off: -0.14 });

      /* girder-propped Ancient panel lean-to over outdoor hearth */
      const px = -sgn * (M.W / 2 + M.propW - 0.22);
      [-1.2, 1.2].forEach(function (pz) { F.box(px, 0, pz, 0.18, 2.05, 0.18, 0, STEEL, FT); });
      F.beam(px - sgn * 0.12, 2.05, 0, -sgn * (M.W / 2 - 0.15), 2.38, 0, 0.08, 2.9, P.panel, FP);
      F.box(px + sgn * 0.55, 0, 0, 0.82, 0.45, 0.82, 0, P.base, FB);
      F.cyl(px + sgn * 0.55, 0.45, 0, 0.26, 0.1, 0, GLOW, 'glow');
      K.yardDress(1.5, M.D / 2 + 0.46, 0);
      return;
    }

    if (M.kind === 'container_cell_row') {
      /* reclaimed corrugated container cells (vsCont/metal) faced in ashlar jambs + basalt piers */
      F.box(0, 0, 0, M.W + 0.44, M.plinth, M.D + 0.44, 0, P.base, FB);
      for (let i = 0; i < M.cells; i++) {
        const cx = -M.W / 2 + M.cellW / 2 + i * (M.cellW + M.gap);
        const CB = { x: cx, z: 0, w: M.cellW, d: M.D };
        F.box(cx, M.plinth, 0, M.cellW, M.H - M.plinth, M.D, 0, shade(P.cont, (i % 2) * 0.06), FK);
        /* dressed ashlar corner jambs & lintel framing the container face */
        [-1, 1].forEach(function (k) {
          F.box(cx + k * (M.cellW / 2 - 0.14), M.plinth, M.D / 2 + 0.02, 0.28, M.H - M.plinth, 0.18, 0, P.wall, FS);
        });
        K.door(CB, 0, -0.45, M.plinth, 0.92, 1.95, { ground: 0, crest: i === 0, main: i === 0, hood: i === 0 ? hood : null });
        K.slit(CB, 0, 0.82, M.plinth + 0.85, 0.34, 0.95, w0);
        K.slit(CB, 1, 0, M.plinth + 0.85, 0.34, 0.95, ws);
        if (i < M.cells - 1) {
          F.frustum(cx + M.cellW / 2 + M.gap / 2, 0, 0, 0.22, 0.17, M.H + 0.2, 0, P.base, FB, 4);
        }
      }
      const B = { x: 0, z: 0, w: M.W, d: M.D };
      F.box(0, M.H, 0, M.W + 0.28, 0.16, M.D + 0.28, 0, P.trim, FS);
      K.parapet(B, M.H + 0.16, M.parapetH, 0.22, [{ s: sgn > 0 ? 2 : 3, u: 0, len: 0.95 }]);
      K.ladder(sgn * (M.W / 2 + 0.28), 0, 0, M.H + 0.16, true);
      K.canopy(-sgn * 0.8, 0, M.H + 0.16, Math.min(3.2, M.W - 1.4), M.D - 1.1, 2.05);
      K.yardDress(sgn * (M.W / 2 - 0.95), 0.75, M.H + 0.16);
      K.crate(-sgn * (M.W / 2 - 0.85), -0.95, M.H + 0.16, 0.85);
      K.yardDress(M.W / 2 - 0.9, M.D / 2 + 0.48, 0);
      return;
    }

    if (M.kind === 'tank_dome_velothi') {
      /* 2-3 st battered stone tower + UPPER Ancient panel courses + ribbed tankDome + capped pylons */
      const tf = function (y) { return M.r0 - (M.r0 - M.r1) * (y / M.TH); };
      const TB = function (y) { const r = tf(y); return { x: 0, z: 0, w: r * 2, d: r * 2 }; };
      F.frustum(0, 0, 0, M.r0 + 0.28, M.r0 + 0.18, M.plinth, 0, P.base, FB, 4);
      F.frustum(0, M.plinth, 0, M.r0, M.r1, M.TH - M.plinth, 0, P.wall, FS, 4);

      /* bronze belt + weathered ash-white Ancient panel courses on UPPER third ONLY */
      const yPan = M.TH * 0.62, hPan = M.TH - yPan - 0.2;
      F.frustum(0, yPan - 0.14, 0, tf(yPan) + 0.12, tf(yPan) + 0.12, 0.14, 0, BRONZE, FZ, 4);
      [0, 1, 2, 3].forEach(function (s) {
        K.plates(TB(yPan + hPan * 0.55), s, yPan, hPan, {
          pw: 1.1, ph: 0.82,
          skip: function (u, yy) { return Math.abs(u) < 0.45 && yy > yPan + 0.4 && yy < yPan + hPan - 0.3; }
        });
      });
      F.frustum(0, M.TH, 0, M.r1 + 0.22, M.r1 + 0.22, 0.35, 0, P.trim, FS, 4);
      const yTop = M.TH + 0.35, TT = { x: 0, z: 0, w: M.r1 * 2 + 0.4, d: M.r1 * 2 + 0.4 };
      K.parapet(TT, yTop, 0.62, 0.26, []);
      [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (c) {
        K.pylon(c[0] * (M.r1 - 0.04), c[1] * (M.r1 - 0.04), yTop, 0.4, 1.38);
      });
      F.cyl(0, yTop, 0, M.domeR * 0.98, M.drumH, 0, shade(P.wall, 0.04), FS);
      for (let i = 0; i < 8; i++) {
        const a = i / 8 * TAU;
        F.box(Math.sin(a) * (M.domeR * 0.97), yTop + 0.2, Math.cos(a) * (M.domeR * 0.97), 0.32, 0.46, 0.1, a, GLOW, 'glow');
      }
      K.tankDome(0, 0, yTop + M.drumH, M.domeR, M.domeH, 8, M.finH, false);

      K.door(TB(1.4), 0, -0.55, M.plinth, 1.2, 2.38, { ground: 0, crest: true, main: true, hood: hood });
      [0, 1, 2, 3].forEach(function (s) {
        if (s !== (sgn > 0 ? 2 : 3)) K.slit(TB(4.1), s, 0, 3.6, 0.45, 1.45, w0);
        K.slit(TB(yPan + hPan * 0.5), s, 0, yPan + 0.55, 0.48, 1.55, w1, { off: 0.06, dia: true });
      });

      /* side stone wing with inhabited flat terrace + walkRec stone stair */
      const wx = sgn * (M.r0 + M.wingW / 2 - 0.35), wz = 0.2;
      F.box(wx, 0, wz, M.wingW + 0.26, 0.38, M.wingD + 0.26, 0, P.base, FB);
      F.frustum(wx, 0.38, wz, M.wingW / 2, M.wingW / 2 - 0.2, M.wingH - 0.38, 0, shade(P.wall, 0.02), FS, 4);
      const WT = { x: wx, z: wz, w: M.wingW - 0.3, d: M.wingD - 0.3 };
      K.parapet(WT, M.wingH, 0.62, 0.24, [{ s: sgn > 0 ? 2 : 3, u: -M.wingD / 2 + 0.65, len: 1.1 }]);
      K.canopy(wx, wz + 0.15, M.wingH, Math.min(2.8, M.wingW - 0.8), Math.min(2.8, M.wingD - 1.1), 2.1);
      K.jar(wx - sgn * 0.95, wz + 1.0, M.wingH, 0.85);
      K.crate(wx + sgn * 0.85, wz - 0.95, M.wingH, 0.82);
      K.door(TB(M.wingH + 1.0), sgn > 0 ? 2 : 3, 0.2, M.wingH, 0.92, 2.0, { ground: M.wingH });
      const stX = wx + sgn * (M.wingW / 2 + M.stairW / 2 + 0.04);
      K.stair(stX, wz + M.wingD / 2 - 0.1, stX, wz - M.wingD / 2 + 0.55, 0, M.wingH, M.stairW);

      /* rear blackened I-girder flying buttresses */
      [-1.4, 1.4].forEach(function (bx) {
        K.buttress(bx, -M.r0 - M.buttOut, bx, -tf(5.8) - 0.04, 0, 4.2, 5.8);
      });
      K.yardDress(-sgn * (M.r0 - 0.4), M.r0 + 0.48, 0);
      return;
    }

    if (M.kind === 'hull_roof_hlaalu') {
      /* stepped Hlaalu stone ground + upper Ancient panel courses + verdigris hull hip roof + propped panel shop awning */
      const B1 = { x: 0, z: 0, w: M.W, d: M.D };
      F.box(0, 0, 0, M.W + 0.44, M.plinth, M.D + 0.44, 0, P.base, FB);
      F.box(0, M.plinth, 0, M.W, M.h1, M.D, 0, P.wall, FS);
      F.box(0, M.plinth + M.h1 - 0.1, 0, M.W + 0.36, 0.22, M.D + 0.36, 0, BRONZE, FZ);

      const y2 = M.plinth + M.h1 + 0.12, B2 = { x: 0, z: 0, w: M.W + 0.2, d: M.D + 0.2 };
      F.box(0, y2, 0, M.W + 0.2, M.h2, M.D + 0.2, 0, shade(P.wall, 0.03), FS);
      [0, 1, 2, 3].forEach(function (s) {
        K.plates(B2, s, y2 + 0.1, M.h2 - 0.25, {
          pw: 1.25, ph: 0.88,
          skip: function (u, yy) {
            if (s === 0 && Math.abs(u) < 0.7) return true;
            return Math.abs(Math.abs(u) - 2.3) < 0.5 && yy > y2 + 0.45 && yy < y2 + 2.15;
          }
        });
      });

      /* lapped olive-verdigris hull-plate hip roof + bronze seam strips */
      const yR = M.H;
      F.box(0, yR, 0, M.eaveW - 0.15, 0.18, M.eaveD - 0.15, 0, P.trim, FS);
      roofPrim(F, 0, yR + 0.18, 0, M.eaveW, M.roofH, M.eaveD, P.verd, FV);
      const ridgeHalf = (M.eaveW - M.eaveD) / 2;
      for (let i = 0; i < 6; i++) {
        const sx = -M.eaveW / 2 + 0.85 + i * ((M.eaveW - 1.7) / 5);
        const rx = Math.max(-ridgeHalf, Math.min(ridgeHalf, sx));
        [-1, 1].forEach(function (kz) {
          F.beam(sx, yR + 0.22, kz * (M.eaveD / 2 - 0.06), rx, yR + 0.18 + M.roofH, 0, 0.06, 0.06, BRONZE, FZ);
        });
      }

      /* ground propped Ancient panel shop/work awning + door + slits */
      K.door(B1, 0, -2.15, M.plinth, 1.22, 2.35, { ground: 0, crest: true, main: true });
      /* shop bay with propped panel awning on right side */
      K.fb(B1, 0, 1.55, M.plinth, 2.8, 2.1, 0.24, -0.06, DOOR, FW);
      F.box(1.55, M.plinth, M.D / 2 + 0.28, 2.8, 0.92, 0.52, 0, P.timber, FW);
      F.beam(1.55, M.plinth + 2.22, M.D / 2 + 0.08, 1.55, M.plinth + 2.82, M.D / 2 + M.shopProj, 2.95, 0.08, P.panel, FP);
      [0.2, 2.9].forEach(function (ax) {
        F.beam(ax, M.plinth + 1.55, M.D / 2 + 0.06, ax, M.plinth + 2.78, M.D / 2 + M.shopProj - 0.1, 0.08, 0.08, STEEL, FT);
      });
      K.jar(0.95, M.D / 2 + 0.28, M.plinth + 0.92, 0.55);
      K.jar(1.95, M.D / 2 + 0.28, M.plinth + 0.92, 0.62);

      /* upper girder-bracketed balcony with cable & bronze rail */
      F.box(-1.5, y2, M.D / 2 + M.balProj / 2, 3.2, 0.16, M.balProj, 0, STEEL, FT);
      [-2.9, -0.1].forEach(function (bx) {
        F.beam(bx, y2 - 0.85, M.D / 2 + 0.08, bx, y2, M.D / 2 + M.balProj - 0.1, 0.16, 0.16, STEEL, FT);
      });
      K.cableRail(-3.05, M.D / 2 + M.balProj - 0.06, 0.05, M.D / 2 + M.balProj - 0.06, y2 + 0.16);
      K.door(B2, 0, -1.5, y2, 1.0, 2.15, { ground: y2 });
      K.slit(B2, 0, 2.3, y2 + 0.55, 0.48, 1.45, w1, { off: 0.06 });
      [2, 3].forEach(function (s) {
        [-1.6, 1.6].forEach(function (uz) {
          K.slit(B1, s, uz, M.plinth + 0.95, 0.45, 1.35, ws);
          K.slit(B2, s, uz, y2 + 0.55, 0.45, 1.35, w1, { off: 0.06 });
        });
      });

      /* rear stepped terrace block with roof_life canopy & walkRec ladder */
      const rz = -M.D / 2 - M.rearD / 2;
      const BR = { x: 0, z: rz, w: M.W, d: M.rearD };
      F.box(0, 0, rz, M.W + 0.24, M.plinth, M.rearD + 0.24, 0, P.base, FB);
      F.box(0, M.plinth, rz, M.W, M.rearH - M.plinth, M.rearD, 0, shade(P.wall, -0.04), FS);
      K.parapet(BR, M.rearH, 0.58, 0.22, [{ s: sgn > 0 ? 2 : 3, u: 0, len: 0.95 }]);
      K.canopy(-1.1, rz, M.rearH, 2.9, M.rearD - 0.65, 2.05);
      K.jar(1.6, rz + 0.4, M.rearH, 0.88);
      K.crate(2.4, rz - 0.3, M.rearH, 0.82);
      K.stair(sgn * (M.W / 2 + 0.58), M.D / 2 - 0.35, sgn * (M.W / 2 + 0.58), rz + 0.35, 0, M.rearH, 1.05);
      K.yardDress(-3.3, M.D / 2 + 0.58, 0);
      return;
    }

    if (M.kind === 'girder_pile_canal') {
      /* canal house on blackened steel H-piles + panel deck + cable rails + girder hoist beam */
      const dW = M.W + M.deckSide * 2, dZ0 = -M.D / 2 - 0.5, dZ1 = M.D / 2 + M.deckFront, dD = dZ1 - dZ0, dCz = (dZ0 + dZ1) / 2;
      for (let ix = -1; ix <= 1; ix++) {
        for (let iz = -1; iz <= 1; iz++) {
          const px = ix * (dW / 2 - 0.35), pz = dCz + iz * (dD / 2 - 0.35);
          F.box(px, 0, pz, 0.28, M.pileH, 0.28, 0, STEEL, FT);
        }
      }
      F.box(0, M.pileH, dCz, dW, 0.25, dD, 0, shade(P.panel, -0.1), FP);
      const y0 = M.pileH + 0.25;
      K.cableRail(-dW / 2 + 0.08, dZ0 + 0.1, -dW / 2 + 0.08, dZ1 - 0.1, y0);
      K.cableRail(dW / 2 - 0.08, dZ0 + 0.1, dW / 2 - 0.08, dZ1 - 0.1, y0);
      /* stone quay steps up onto front deck */
      const qx = -sgn * (M.W * 0.26);
      K.stair(qx, dZ1 + 0.95, qx, dZ1 - 0.05, 0, y0, 1.05);

      /* stone lower storey + UPPER Ancient panel courses */
      const B = { x: 0, z: 0, w: M.W, d: M.D };
      F.box(0, y0, 0, M.W, M.bodyH, M.D, 0, P.wall, FS);
      const yUp = y0 + M.h1;
      F.box(0, yUp - 0.08, 0, M.W + 0.18, 0.12, M.D + 0.18, 0, BRONZE, FZ);
      [0, 1, 2, 3].forEach(function (s) {
        K.plates(B, s, yUp + 0.06, M.h2 - 0.18, {
          pw: 1.2, ph: 0.88,
          skip: function (u, yy) { return Math.abs(u) < 0.5 && yy > yUp + 0.35 && yy < yUp + 1.95; }
        });
      });

      /* blackened steel I-girder hoist beam & hook over canal */
      const hx = sgn * (M.W * 0.26);
      F.beam(hx, M.H - 0.35, M.D / 2 - 0.2, hx, M.H - 0.35, M.D / 2 + M.hoistProj, 0.22, 0.22, STEEL, FT);
      F.rod(hx, M.H - 0.35, M.D / 2 + M.hoistProj - 0.15, hx, y0 + 1.45, M.D / 2 + M.hoistProj - 0.15, 0.02, CABLE, FT);
      F.cyl(hx, y0 + 1.35, M.D / 2 + M.hoistProj - 0.15, 0.1, 0.14, 0, BRONZE, FZ);

      K.door(B, 0, qx, y0, 1.15, 2.3, { ground: y0, crest: true, main: true, hood: hood });
      K.slit(B, 0, hx, y0 + 0.72, 0.48, 1.45, w0);
      [0, 1, 2, 3].forEach(function (s) { K.slit(B, s, 0, yUp + 0.5, 0.46, 1.4, w1, { off: 0.06 }); });
      [1, 2, 3].forEach(function (s) {
        const wu = s === (sgn > 0 ? 2 : 3) ? 1.25 : -1.2;
        K.slit(B, s, wu, y0 + 0.72, 0.45, 1.35, ws);
      });

      /* roof terrace with bronze-capped pylons, canopy, storage & walkRec ladder */
      F.box(0, M.H, 0, M.W + 0.28, 0.16, M.D + 0.28, 0, P.trim, FS);
      const yR = M.H + 0.16;
      K.parapet(B, yR, M.parapetH, 0.24, [{ s: sgn > 0 ? 2 : 3, u: -1.1, len: 0.95 }]);
      [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (c) {
        K.pylon(c[0] * (M.W / 2 - 0.05), c[1] * (M.D / 2 - 0.05), yR, 0.28, M.pylonH);
      });
      K.canopy(-sgn * 0.6, 0.2, yR, 3.2, 2.8, 2.15);
      K.jar(sgn * 1.9, 1.4, yR, 0.9);
      K.crate(sgn * 1.8, -1.5, yR, 0.85);
      K.stair(sgn * (M.W / 2 + 0.58), M.D / 2 - 0.3, sgn * (M.W / 2 + 0.58), -M.D / 2 + 0.4, y0, yR, 0.95);
      K.yardDress(sgn * (dW / 2 - 0.48), dZ1 - 0.48, y0);
      return;
    }

    if (M.kind === 'redoran_carapace_manor') {
      /* great overlapping copper/verdigris hull-plate shell hall + stood-up tank tower + cable-railed terrace + forecourt */
      const B = { x: 0, z: 0, w: M.W, d: M.D };
      F.box(0, 0, 0, M.W + 0.7, M.plinth, M.D + 0.7, 0, P.base, FB);
      F.frustum(0, M.plinth, 0, M.W / 2, M.W / 2 - 0.28, M.H - M.plinth, 0, P.wall, FS, 4);
      F.box(0, M.plinth, 0, M.W - 0.25, M.H - M.plinth, M.D, 0, P.wall, FS);
      /* upper Ancient panel frieze band */
      [0, 1].forEach(function (s) {
        K.plates({ x: 0, z: 0, w: M.W - 0.25, d: M.D }, s, M.H - 1.05, 0.95, { pw: 1.3, ph: 0.95, porphBand: true });
      });
      F.box(0, M.H, 0, M.W + 0.35, 0.28, M.D + 0.35, 0, P.trim, FS);
      K.carapace(0, 0, M.H + 0.28, M.W - 0.25, M.D, M.shellH, 4);

      K.door(B, 0, 0, M.plinth, 1.75, 2.95, { ground: 0, crest: true, main: true });
      [-3.3, 3.3].forEach(function (ux) { K.slit(B, 0, ux, M.plinth + 0.95, 0.52, 1.85, 'lit_amber_slit', { dia: true }); });
      [-2.8, 0, 2.8].forEach(function (ux) { K.slit(B, 1, ux, M.plinth + 0.95, 0.5, 1.75, w0); });

      /* girder porch with porphyry hangings */
      [-1.75, 1.75].forEach(function (px) {
        F.box(px, M.plinth, M.D / 2 + 1.45, 0.36, 3.55, 0.36, 0, STEEL, FT);
        F.cone(px, M.plinth + 3.55, M.D / 2 + 1.45, 0.3, 0.62, 0, BRONZE, FZ);
        F.box(px, M.plinth + 1.35, M.D / 2 + 1.66, 0.65, 2.05, 0.05, 0, P.porph || P.banner, FC);
      });
      F.beam(-2.1, M.plinth + 3.35, M.D / 2 + 1.45, 2.1, M.plinth + 3.35, M.D / 2 + 1.45, 0.34, 0.28, STEEL, FT);
      F.box(0, M.plinth + 3.52, M.D / 2 + 0.75, 4.2, 0.18, 1.7, 0, shade(P.panel, -0.08), FP);

      /* flanking stood-up cylindrical fuel-tank tower with gilt tank-head dome */
      const tx = sgn * (M.W / 2 + 0.85), tz = -M.D / 2 + 0.85;
      F.cyl(tx, 0, tz, M.tankR + 0.28, 0.8, 0, P.base, FB);
      const tTop = K.tank(tx, tz, 0.8, M.tankR, M.tankH, P.panel);
      F.cyl(tx, tTop, tz, M.tankR + 0.12, 0.28, 0, P.trim, FS);
      K.tankDome(tx, tz, tTop + 0.28, M.tankR * 1.02, M.tankDomeH, 10, M.finH, true);
      [-0.55, 0.55].forEach(function (a) {
        const rr = M.tankR + 0.02;
        F.box(tx + Math.sin(a) * rr, 5.1, tz + Math.cos(a) * rr, 0.4, 1.55, 0.12, a, GLOW, 'glow');
      });

      /* opposite flank: inhabited stone terrace with cable-and-bronze balustrade & walkRec stair */
      const rx = -sgn * (M.W / 2 + M.terrW / 2 - 0.05), rz = 0.2, td = M.D * 0.68;
      F.box(rx, 0, rz, M.terrW + 0.24, M.plinth, td + 0.24, 0, P.base, FB);
      F.box(rx, M.plinth, rz, M.terrW, M.terrH - M.plinth, td, 0, shade(P.wall, -0.03), FS);
      K.cableRail(rx - sgn * (M.terrW / 2 - 0.1), rz - td / 2 + 0.1, rx - sgn * (M.terrW / 2 - 0.1), rz + td / 2 - 0.1, M.terrH);
      K.canopy(rx, rz + 0.2, M.terrH, M.terrW - 0.55, td - 1.2, 2.1);
      K.jar(rx, rz - td / 2 + 0.65, M.terrH, 0.9);
      const stX = rx - sgn * (M.terrW / 2 + M.stairW / 2 + 0.04);
      K.stair(stX, rz + td / 2 - 0.1, stX, rz - td / 2 + 0.45, 0, M.terrH, M.stairW);

      /* gated basalt forecourt with gold panel diamond */
      const fz = M.D / 2 + M.yardD;
      [-1, 1].forEach(function (k) {
        F.box(k * 3.6, 0, fz, 4.2, 1.35, 0.46, 0, P.base, FB);
        F.box(k * 5.5, 0, (M.D / 2 + fz) / 2, 0.46, 1.35, M.yardD, 0, P.base, FB);
        K.pylon(k * 1.45, fz, 0, 0.4, 2.45);
        F.cyl(k * 1.45, 2.95, fz, 0.18, 0.36, 0, GLOW, 'glow');
      });
      F.beam(-1.45, 2.35, fz, 1.45, 2.35, fz, 0.2, 0.2, STEEL, FT);
      K.dia({ x: 0, z: fz, w: 2.8, d: 0.46 }, 0, 0, 2.45, 0.46, 0.08, GOLD, FG, 0.08);
      return;
    }

    /* girder_buttress_palazzo: tiered basalt-and-panel Velothi manor + girder flying buttresses + porphyry band + gold tank dome */
    const B0 = { x: 0, z: 0, w: M.W, d: M.D };
    F.box(0, 0, 0, M.W + 0.6, M.plinth, M.D + 0.6, 0, P.base, FB);
    F.box(0, M.plinth, 0, M.W, M.H0 - M.plinth, M.D, 0, P.wall, FS);
    F.box(0, M.H0, 0, M.W + 0.4, 0.3, M.D + 0.4, 0, P.trim, FS);
    const y1 = M.H0 + 0.3;
    K.parapet({ x: 0, z: 0, w: M.W + 0.3, d: M.D + 0.3 }, y1, M.parapetH, 0.28, [{ s: sgn > 0 ? 2 : 3, u: -M.D / 2 + 0.85, len: 1.35 }]);

    /* upper tier faced in weathered Ancient panel courses + porphyry band */
    const B1 = { x: 0, z: 0, w: M.W1, d: M.D1 };
    F.box(0, y1, 0, M.W1, M.H1, M.D1, 0, shade(P.wall, 0.04), FS);
    [0, 1, 2, 3].forEach(function (s) {
      K.plates(B1, s, y1 + 0.08, M.H1 - 0.18, {
        pw: 1.22, ph: 0.9, porphBand: true,
        skip: function (u, yy) { return Math.abs(Math.abs(u) - 2.1) < 0.5 && yy > y1 + 0.85 && yy < y1 + 2.85; }
      });
      [-2.1, 2.1].forEach(function (uu) {
        if (Math.abs(uu) < (s < 2 ? M.W1 : M.D1) * 0.38) K.slit(B1, s, uu, y1 + 1.05, 0.48, 1.65, 'lit_amber_slit', { off: 0.07 });
      });
    });
    F.box(0, y1 + M.H1, 0, M.W1 + 0.4, 0.3, M.D1 + 0.4, 0, P.trim, FS);

    /* blackened I-girder flying buttresses linking lower roof piers to upper walls */
    [-1, 1].forEach(function (kx) {
      [-2.1, 2.1].forEach(function (bz) {
        K.buttress(kx * (M.W / 2 - 0.62), bz, kx * (M.W1 / 2 + 0.02), bz, y1, 2.45, y1 + 3.45);
      });
    });

    /* drum + great girder-ribbed tank-head dome with gold finial + 4 corner mini tank domes */
    const yD = y1 + M.H1 + 0.3;
    F.cyl(0, yD, 0, M.drumR, M.drumH, 0, shade(P.wall, 0.05), FS);
    for (let i = 0; i < 12; i++) {
      const a = i / 12 * TAU;
      F.box(Math.sin(a) * (M.drumR - 0.02), yD + 0.28, Math.cos(a) * (M.drumR - 0.02), 0.34, 0.68, 0.12, a, GLOW, 'glow');
    }
    K.tankDome(0, 0, yD + M.drumH, M.domeR, M.domeH, 12, M.finH, true);
    [[-1, -1], [1, -1], [-1, 1], [1, 1]].forEach(function (c) {
      const cx = c[0] * (M.W1 / 2 - 0.32), cz = c[1] * (M.D1 / 2 - 0.32);
      F.frustum(cx, yD - 0.3, cz, 0.65, 0.55, 1.3, 0, shade(P.wall, -0.04), FS, 4);
      K.tankDome(cx, cz, yD + 1.0, 0.68, 0.68, 6, 0.42, false);
    });

    /* lower portal, porphyry banners, slits, terrace props & walkRec stair */
    K.door(B0, 0, 0, M.plinth, 1.9, 2.95, { ground: 0, crest: true, main: true, hood: hood });
    [-4.2, -2.3, 2.3, 4.2].forEach(function (ux) { K.slit(B0, 0, ux, M.plinth + 0.85, 0.52, 1.75, 'lit_amber_slit'); });
    [-3.2, 3.2].forEach(function (ux) {
      F.box(ux, M.H0 - 2.25, M.D / 2 + 0.16, 0.78, 2.05, 0.05, 0, P.porph || P.banner, FC);
    });
    [-3.6, 0, 3.6].forEach(function (ux) { K.slit(B0, 1, ux, M.plinth + 0.85, 0.5, 1.65, w0); });
    [-2.4, 2.4].forEach(function (uz) { K.slit(B0, sgn > 0 ? 3 : 2, uz, M.plinth + 0.85, 0.5, 1.65, ws); });

    const stX = sgn * (M.W / 2 + M.stairW / 2 + 0.06);
    K.stair(stX, M.D / 2 - 0.4, stX, -M.D / 2 + 0.85, 0, y1, M.stairW);
    /* terrace canopy & jars on front lower deck */
    K.canopy(-sgn * (M.W / 2 - 1.25), M.D / 2 - 1.15, y1, 1.75, 1.65, 2.05);
    K.jar(sgn * (M.W / 2 - 0.9), M.D / 2 - 0.85, y1, 0.9);
    K.yardDress(2.6, M.D / 2 + 0.58, 0);
    K.yardDress(-2.6, M.D / 2 + 0.58, 0);
  }

  /* ================================================================ ASSET REGISTRATION */
  function registerScrapEntry(spec) {
    const key = spec.key, base = spec.base, wealths = spec.wealths, dm = spec.detailMix || null;
    function houseAt(v, extraSeed) {
      const seed = KMODHOUSE.seedFor(base, v | 0, extraSeed | 0);
      return VSMOD.house({ id: key + '#' + (v | 0), wealth: wealths[v | 0], seed: seed, detailMix: dm });
    }
    const vDims = wealths.map(function (_, v) {
      return {
        get w() { return houseAt(v, 0).need.w; },
        get d() { return houseAt(v, 0).need.d; },
        get h() { return houseAt(v, 0).need.h; }
      };
    });
    function maxDim(axis) {
      let m = 0;
      for (let i = 0; i < vDims.length; i++) if (vDims[i][axis] > m) m = vDims[i][axis];
      return m;
    }
    ASSET({
      key: key,
      name: spec.name,
      culture: 'voth',
      family: 'housing',
      source: 'voth-scrap-modular',
      districts: spec.districts,
      wealth: spec.wealthBand,
      blurb: spec.blurb,
      w: maxDim('w'),
      d: maxDim('d'),
      h: maxDim('h'),
      variants: wealths.length,
      variantDims: vDims,
      build: function (F) {
        const v = (F.variant | 0) % wealths.length;
        const defA = 7, defB = 7 + v * 13;
        const extra = (F.seed != null && F.seed !== defA && F.seed !== defB && F.seed !== 1) ? (F.seed | 0) : 0;
        drawScrapHouse(F, houseAt(v, extra));
      }
    });
  }

  registerScrapEntry({
    key: 'voth_scrap_mod_poor',
    name: 'Modular Scrap Voth Poor House',
    base: 1502,
    wealths: ['poor', 'poor', 'poor', 'poor', 'poor', 'poor'],
    districts: ['poor', 'warren', 'shore', 'vassal'],
    wealthBand: [0, 0.32],
    blurb: 'Procedural poor Scrap Voth dwellings on VSMOD: stood-up fuel-tank clusters with mudbrick roof-terrace lean-tos, olive-verdigris carapace shacks over basalt dwarf walls, and ashlar-framed corrugated container cell rows.'
  });

  registerScrapEntry({
    key: 'voth_scrap_mod_middle',
    name: 'Modular Scrap Voth Middle House',
    base: 1502,
    wealths: ['middle', 'middle', 'middle', 'middle', 'middle', 'middle'],
    districts: ['common', 'canton', 'harbour', 'vassal'],
    wealthBand: [0.3, 0.68],
    blurb: 'Procedural middle Scrap Voth houses on VSMOD: battered Velothi tower-houses under girder-ribbed tank-head domes, Hlaalu blocks under verdigris hull hip roofs with propped panel shop awnings, and canal houses on steel H-piles.'
  });

  registerScrapEntry({
    key: 'voth_scrap_mod_rich',
    name: 'Modular Scrap Voth Rich Manor',
    base: 1522,
    wealths: ['rich', 'rich', 'rich', 'rich', 'rich', 'rich'],
    districts: ['wealthy', 'manor', 'canton'],
    wealthBand: [0.66, 1.0],
    blurb: 'Procedural rich Scrap Voth manors on VSMOD: great Redoran carapace halls flanked by gilt tank-dome towers, and tiered Velothi palazzos linked by blackened I-girder flying buttresses in porphyry and gold.'
  });

  registerScrapEntry({
    key: 'voth_scrap_mod_hook_mix',
    name: 'Modular Scrap Voth — Hook Sun Canton Mix',
    base: 3000,
    wealths: ['poor', 'middle', 'middle', 'rich'],
    detailMix: { rate: 0.85, donors: { voth: 0.55, 'iziz-vernacular': 0.45 } },
    districts: ['harbour', 'canton', 'common', 'vassal'],
    wealthBand: [0.2, 0.9],
    blurb: 'Opt-in Hook Sun Canton detailMix on VSMOD: Scrap Voth\'s Dunmer body and homologous Ancient salvage stay locked while grafting Imperial Voth diamonds/pylons/shrines and Iziz-orange awnings, Sun medallions, harbour lanterns, and coopered rain-butts.'
  });
})();

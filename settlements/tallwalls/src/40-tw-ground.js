/* ================================================================= TALLWALLS CLOSED-FORM GREENSTEP TERRAIN
   [G data] Pure closed-form heightfield `tallwallsH(x, z)`, slope `tallwallsSlope(x, z, eps)`, and water lookup
   `tallwallsWater(x, z)` (no THREE, no DOM, zero numeric || defaults).
   Models:
     - Terrace II Veil Basin plunge pool (y = -8..0 m) & stepped wet-rice paddies (y = +6..+26 m) in the north (z < -455)
     - The Great Veil columnar-basalt cliff riser (~494 m sheer drop at z ~ -428, notched for twin waterfalls)
     - Eastern Cataract Switchback Road bench (<= 7.4% engineered ramp on x = 235..772, z = -725..-112)
     - Terrace III flood-basalt bench (+498..+512 m) incised by Clodosriba (+X) & Da-Holwey (-X) slot rilles
     - Tallwalls Kipuka Promontory (cx = 0, cz = 45, R = 292 m) rising in 3 spiral-stepped terraces to +525.0 m Vrinemeton */

function tallwallsH(x, z) {
  var sm = TW.smooth;

  /* 1. Base Greenstep Terrace II -> Great Veil Riser -> Terrace III step profile */
  /* Along the eastern switchback flank (x > 240), widen the scarp ramp slightly to carry the 11-hairpin bench naturally */
  var eastFlank = sm(220.0, 340.0, x) * (1.0 - sm(820.0, 980.0, x));
  var cliffZ = -428.0 + Math.sin(x * 0.011) * 8.5 + Math.cos(x * 0.027) * 3.5;
  var scarpHalfW = 28.0 + eastFlank * 275.0;
  var cliffT = sm(cliffZ - scarpHalfW, cliffZ + 26.0 + eastFlank * 265.0, z);

  /* Terrace II floor (north of cliff): gentle paddy benches stepping down toward the plunge pool */
  var t2Base = 14.5 + sm(-660.0, -980.0, z) * 11.0 - sm(-1020.0, -1420.0, z) * 18.0;
  /* Subtle agricultural paddy steps on Terrace II (z = -960..-665, |x| < 300) */
  var paddyMask = sm(-1010.0, -940.0, z) * (1.0 - sm(-685.0, -645.0, z)) * (1.0 - sm(240.0, 320.0, Math.abs(x)));
  if (paddyMask > 0.001) {
    var pStep = Math.floor((z + 980.0) / 52.0);
    var pFrac = ((z + 980.0) / 52.0) - pStep;
    var pFlat = (pStep * 2.4 + sm(0.86, 1.0, pFrac) * 2.4) * 0.65;
    t2Base = t2Base * (1.0 - paddyMask * 0.72) + (8.5 + (14.0 - pFlat)) * (paddyMask * 0.72);
  }

  /* Veil Basin plunge-pool bowl at the foot of the twin 488 m waterfalls (x = -245..+245, z = -648..-446, water at +6.0 m) */
  var poolEll = Math.hypot(x / 242.0, (z + 544.0) / 96.0);
  var poolCut = (1.0 - sm(0.72, 1.02, poolEll)) * (1.0 - cliffT);
  t2Base -= poolCut * 21.5;

  /* Terrace III flood-basalt plateau (south of cliff): rises gently southward toward Greenstep Riser 3 */
  var nBroad = KRAND.fbm(x * 0.0016 + 1.7, z * 0.0016 - 2.9, 0, 2, 9601);
  var nDetail = KRAND.fbm(x * 0.0065 - 3.4, z * 0.0065 + 1.2, 0, 2, 9602);
  var t3Base = 500.5 + sm(-360.0, 620.0, z) * 13.5 + (nBroad - 0.5) * 4.6 + (nDetail - 0.5) * 1.4;

  var h = t2Base + (t3Base - t2Base) * cliffT;

  /* 2. Tallwalls' Kipuka Promontory (older columnar-basalt island rising above Terrace III in 3 concentric tiers) */
  var dxK = x - TW.KIPUKA_CX, dzK = z - TW.KIPUKA_CZ;
  var rK = Math.hypot(dxK, dzK);
  if (rK < 340.0 && z > -425.0) {
    var angK = Math.atan2(dxK, dzK);
    /* Subtle clockwise (+1) spiral terrace ramp modulation along the kipuka wards */
    var spMod = ((angK / (Math.PI * 2) + 1.0) % 1.0) * 1.35;
    var outerLift = (1.0 - sm(264.0, 294.0, rK)) * 6.5;
    var midLift = (1.0 - sm(168.0, 192.0, rK)) * 6.8;
    var innerLift = (1.0 - sm(86.0, 108.0, rK)) * 7.2;
    var crownDome = (1.0 - sm(0.0, 88.0, rK)) * 2.8;
    var southGuard = sm(-422.0, -372.0, z);
    h += (outerLift + midLift + innerLift + crownDome + spMod * (1.0 - sm(250.0, 290.0, rK)) * (sm(85.0, 115.0, rK))) * southGuard;
  }

  /* 3. Slot-canyon incisions for Upper Clodosriba (+X), Da-Holwey (-X), Mill-Leat & Lower Clodosriba outflow */
  for (var ri = 0; ri < TW.RIVERS.length; ri++) {
    var rv = TW.RIVERS[ri];
    var zMin = rv.id === 'clodosriba-lower' ? -1450.0 : -434.0;
    var zMax = rv.id === 'clodosriba-lower' ? -620.0 : 560.0;
    if (z < zMin || z > zMax) continue;
    var q = TW.polyNear(x, z, rv.pts);
    var bankW = rv.leat ? 5.5 : (rv.id === 'clodosriba-lower' ? 18.0 : 14.5);
    if (q.d < q.hw + bankW) {
      var cutW = 1.0 - sm(q.hw * 0.68, q.hw + bankW, q.d);
      var bedTarget = q.y - (rv.leat ? 1.3 : 2.6);
      if (bedTarget < h) {
        h = h + (bedTarget - h) * cutW;
      }
    }
  }

  /* 4. Carve clean rock-cut bench along the <= 7.4% Cataract Switchback Road so road never buries or floats */
  if (x > 115.0 && x < 810.0 && z > -755.0 && z < -90.0) {
    var sw = TW.SWITCHBACK;
    var bestSwD = 1e9, bestSwY = h;
    for (var si = 1; si < sw.length; si++) {
      var a = sw[si - 1], b = sw[si];
      var sd = TW.segDist(x, z, a[0], a[1], b[0], b[1]);
      if (sd[0] < bestSwD) {
        bestSwD = sd[0];
        bestSwY = a[2] + (b[2] - a[2]) * sd[1];
      }
    }
    if (bestSwD < 16.5) {
      var benchW = 1.0 - sm(4.6, 16.5, bestSwD);
      h = h + (bestSwY - h) * benchW;
    }
  }

  /* 4b. Carve rock-cut chute along the central Great Veil Compound Stair so flights hug the cliff cleanly */
  if (x > -24.0 && x < 98.0 && z > -676.0 && z < -328.0) {
    var cs = TW.COMPOUND_STAIR;
    var bestCsD = 1e9, bestCsY = h;
    for (var ci = 1; ci < cs.length; ci++) {
      var ca = cs[ci - 1], cb = cs[ci];
      var csd = TW.segDist(x, z, ca[0], ca[1], cb[0], cb[1]);
      if (csd[0] < bestCsD) {
        bestCsD = csd[0];
        bestCsY = ca[2] + (cb[2] - ca[2]) * csd[1];
      }
    }
    if (bestCsD < 11.5) {
      var csW = 1.0 - sm(3.8, 11.5, bestCsD);
      h = h + ((bestCsY - 0.8) - h) * csW;
    }
  }

  /* 5. Depress skylight rim lip slightly toward the 42 m Undergate collar so rock walls meet cleanly */
  var dSky = Math.hypot(x - TW.SKYLIGHT.x, z - TW.SKYLIGHT.z);
  if (dSky < TW.SKYLIGHT.rimR + 8.0) {
    var rimBlend = 1.0 - sm(TW.SKYLIGHT.r - 1.5, TW.SKYLIGHT.rimR + 6.0, dSky);
    h = h + (TW.SKYLIGHT.topY - h) * rimBlend * 0.85;
  }

  return h;
}

function tallwallsSlope(x, z, eps) {
  var e = eps == null ? 3.0 : eps;
  var gx = (tallwallsH(x + e, z) - tallwallsH(x - e, z)) / (2.0 * e);
  var gz = (tallwallsH(x, z + e) - tallwallsH(x, z - e)) / (2.0 * e);
  return Math.hypot(gx, gz);
}

function tallwallsWater(x, z) {
  /* Veil Basin plunge pool (level +6.0 m) */
  var poolEll = Math.hypot(x / 238.0, (z + 544.0) / 94.0);
  if (poolEll < 1.0 && z < -438.0) {
    var gh = tallwallsH(x, z);
    if (gh < 6.25) return { wet: true, wy: 6.0, kind: 'pool' };
  }
  /* River & leat channels */
  for (var i = 0; i < TW.RIVERS.length; i++) {
    var rv = TW.RIVERS[i];
    var q = TW.polyNear(x, z, rv.pts);
    if (q.d <= q.hw + 0.8) {
      return { wet: true, wy: q.y + 0.35, kind: rv.leat ? 'leat' : 'river' };
    }
  }
  return { wet: false, wy: -1e9, kind: null };
}

/* Override core/engine sheet ground function so place() and walk queries automatically use Tallwalls' relief */
if (typeof terrainH === 'function') {
  terrainH = tallwallsH;
}
if (typeof globalThis !== 'undefined') {
  globalThis.tallwallsH = tallwallsH;
  globalThis.tallwallsSlope = tallwallsSlope;
  globalThis.tallwallsWater = tallwallsWater;
}

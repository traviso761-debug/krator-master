/* ================================================================= TALLWALLS CANONICAL MODEL & CONSTANTS
   [G data] Pure data & geometry helpers (no THREE, no DOM, zero numeric || defaults).
   Canonical settlement: `stallwalls01` ("Tallwalls" / Talodunon / Da-Talwal), Scale Model 5.1 px (650, 1268),
   Greenstep Terrace III lip (+1,980..2,005 m ASL) above Terrace II Veil Basin (+1,480 m ASL = DATUM 0 m).
   Greater Tallwalls population: 3,000 across 4 precincts (Middle & Brink 1,720, Vrinemeton 420, Undergate 360, Veil Basin 500). */

var TW = (function () {
  'use strict';

  var DATUM = 1480.0; /* m ASL at Veil Basin plunge-pool surface (y = 0) */
  var KIPUKA_CX = 0.0;
  var KIPUKA_CZ = 45.0;
  var KIPUKA_R = 292.0;

  /* Central Undergate Skylight Well on Vrinemeton plateau (42 m diameter opening down to y = +446 m) */
  var SKYLIGHT = {
    x: 0.0,
    z: -28.0,
    r: 21.0,
    rimR: 25.5,
    floorY: 446.0,
    topY: 521.5
  };

  /* Twin 494 m Great Veil waterfalls plunging from Terrace III lip (z ~ -430) into Veil Basin (z ~ -468, y = 0) */
  var FALLS = [
    {
      id: 'clodosriba-fall',
      name: 'Great Veil East Cataract (Clodosriba)',
      lipX: 192.0,
      lipZ: -428.0,
      lipY: 493.5,
      lipW: 22.0,
      dir: [-0.08, -0.9968],
      speed: 5.4,
      drop: 487.5
    },
    {
      id: 'holwey-fall',
      name: 'Great Veil West Cataract (Da-Holwey)',
      lipX: -188.0,
      lipZ: -428.0,
      lipY: 493.5,
      lipW: 20.0,
      dir: [0.08, -0.9968],
      speed: 5.2,
      drop: 487.5
    }
  ];

  /* Converging slot rilles on Terrace III & Lower Clodosriba outflow across Terrace II: [x, z, bedY, width] */
  var RIVERS = [
    {
      id: 'clodosriba-upper',
      name: 'Upper Clodosriba Iron-Rille',
      leat: false,
      pts: [
        [248, 520, 514.0, 13.0],
        [232, 260, 509.0, 13.5],
        [218, 40, 504.5, 14.0],
        [208, -165, 500.2, 15.0],
        [198, -310, 496.8, 17.0],
        [192, -426, 493.5, 22.0]
      ]
    },
    {
      id: 'holwey-upper',
      name: 'Da-Holwey Western Rille',
      leat: false,
      pts: [
        [-244, 520, 514.0, 12.0],
        [-228, 250, 508.8, 12.5],
        [-214, 35, 504.2, 13.5],
        [-204, -170, 500.0, 14.5],
        [-194, -312, 496.6, 16.5],
        [-188, -426, 493.5, 20.0]
      ]
    },
    {
      id: 'undergate-leat',
      name: 'Undergate Wheel-Forge Mill-Leat',
      leat: true,
      pts: [
        [-204, -170, 500.0, 5.2],
        [-152, -238, 498.2, 4.8],
        [-118, -318, 496.0, 4.6]
      ]
    },
    {
      id: 'clodosriba-lower',
      name: 'Lower Clodosriba Veil Outflow',
      leat: false,
      pts: [
        [0, -634, 5.6, 34.0],
        [18, -820, 2.2, 30.0],
        [42, -1040, -1.8, 28.0],
        [68, -1340, -6.0, 28.0]
      ]
    }
  ];

  /* Engineered <= 7.4% Cataract Switchback Road climbing the eastern Great Veil scarp (y = +14 m -> +501 m over ~6,850 m run) */
  var SWITCHBACK = [
    [135, -725, 14.0],
    [615, -715, 49.0],
    [645, -672, 52.8],
    [255, -662, 81.2],
    [235, -622, 84.4],
    [665, -612, 115.6],
    [685, -572, 118.8],
    [265, -562, 149.2],
    [245, -522, 152.4],
    [695, -512, 185.0],
    [715, -472, 188.2],
    [275, -462, 220.0],
    [255, -422, 223.2],
    [725, -412, 257.2],
    [742, -372, 260.4],
    [285, -362, 293.4],
    [268, -322, 296.6],
    [748, -312, 331.2],
    [762, -272, 334.4],
    [298, -262, 368.0],
    [282, -222, 371.2],
    [762, -212, 405.8],
    [772, -172, 409.0],
    [312, -162, 442.2],
    [298, -122, 445.4],
    [690, -112, 473.6],
    [690, -252, 483.8],
    [315, -285, 500.5],
    [192, -285, 501.5]
  ];

  /* Direct rock-cut Giant/human dual-tread stair-chute ascending the central Great Veil prow (Veil Basin -> Brink Gate) */
  var COMPOUND_STAIR = [
    [48, -658, 6.5],
    [68, -618, 62.0],
    [36, -582, 118.0],
    [74, -546, 176.0],
    [34, -510, 236.0],
    [72, -474, 298.0],
    [32, -440, 362.0],
    [66, -408, 428.0],
    [24, -378, 496.0],
    [0, -342, 501.2]
  ];

  /* Concentric hexagonal-basalt murus gallicus & trilithon defence rings around Kipuka center (0, 45) */
  var RINGS = [
    { id: 'ring-outer', name: 'Outer Murus Gallicus Basalt Ring', r: 274.0, h: 8.6, gates: [0, Math.PI * 0.52, -Math.PI * 0.52, Math.PI] },
    { id: 'ring-mid', name: 'Middle Craft & Sanctuary Murus Ring', r: 178.0, h: 7.8, gates: [0, Math.PI * 0.62, -Math.PI * 0.62] },
    { id: 'ring-inner', name: 'Vrinemeton Megalithic Trilithon Ring', r: 96.0, h: 7.2, gates: [0, Math.PI] }
  ];

  /* Census targets matching core/region/data/vrivolci-tune.js (3,000 Greater Tallwalls; 7,750 polity total) */
  var CENSUS_TARGET = {
    'stallwalls01': 1720,
    'tallwalls.vrinemeton': 420,
    'tallwalls.undergate': 360,
    'tallwalls.veilbasin': 500,
    total: 3000,
    giantShare: 0.42,
    freedmanShare: 0.58
  };

  function clamp01(v) { return v < 0 ? 0 : (v > 1 ? 1 : v); }
  function smooth(a, b, x) {
    var t = clamp01((x - a) / (b - a));
    return t * t * (3 - 2 * t);
  }

  function segDist(px, pz, ax, az, bx, bz) {
    var dx = bx - ax, dz = bz - az;
    var l2 = dx * dx + dz * dz;
    var t = l2 > 1e-8 ? clamp01(((px - ax) * dx + (pz - az) * dz) / l2) : 0;
    var qx = ax + dx * t, qz = az + dz * t;
    return [Math.hypot(px - qx, pz - qz), t, qx, qz];
  }

  function polyNear(px, pz, pts) {
    var bestD = 1e9, bestY = 0, bestHW = 6;
    for (var i = 1; i < pts.length; i++) {
      var a = pts[i - 1], b = pts[i];
      var sd = segDist(px, pz, a[0], a[1], b[0], b[1]);
      if (sd[0] < bestD) {
        bestD = sd[0];
        bestY = a[2] + (b[2] - a[2]) * sd[1];
        var wA = a[3] == null ? 12 : a[3];
        var wB = b[3] == null ? 12 : b[3];
        bestHW = (wA + (wB - wA) * sd[1]) * 0.5;
      }
    }
    return { d: bestD, y: bestY, hw: bestHW };
  }

  function tierAt(x, z) {
    if (z < -455 && x < 245) return 'veilbasin';
    if (z < -385 && x < 255) return 'greatveil';
    if (x >= 225 && z < -95 && z > -755) return 'switchback';
    var rk = Math.hypot(x - KIPUKA_CX, z - KIPUKA_CZ);
    if (rk <= 96) return 'vrinemeton';
    if (rk <= 282) return 'kipuka';
    if (z >= -385 && z < -215 && Math.abs(x) < 285) return 'brink';
    return 'terrace3';
  }

  return {
    ID: 'stallwalls01',
    NAME: 'Tallwalls',
    NATIVE_GAUL: 'Talodunon',
    NATIVE_FOLK: 'Da-Talwal',
    PX: [650, 1268],
    DATUM: DATUM,
    KIPUKA_CX: KIPUKA_CX,
    KIPUKA_CZ: KIPUKA_CZ,
    KIPUKA_R: KIPUKA_R,
    SKYLIGHT: SKYLIGHT,
    FALLS: FALLS,
    RIVERS: RIVERS,
    SWITCHBACK: SWITCHBACK,
    COMPOUND_STAIR: COMPOUND_STAIR,
    RINGS: RINGS,
    CENSUS_TARGET: CENSUS_TARGET,
    clamp01: clamp01,
    smooth: smooth,
    segDist: segDist,
    polyNear: polyNear,
    tierAt: tierAt
  };
})();

function tallwallsWorldFrame() {
  return {
    settlement: TW.ID,
    px: TW.PX.slice(),
    datumM: TW.DATUM,
    crestM: TW.DATUM + 525.0,
    axes: 'x east, z south, y up (metres above 1480 m Veil Basin datum)'
  };
}

if (typeof globalThis !== 'undefined') {
  globalThis.TW = TW;
  globalThis.tallwallsWorldFrame = tallwallsWorldFrame;
}

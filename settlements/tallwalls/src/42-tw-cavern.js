/* ================================================================= TALLWALLS UNDERGATE LAVA TUBE (TU)
   [G data] Pure subterranean layout & KCITY.cavern + KCAVERN + KCAVELIGHT records for `tallwalls.undergate` (360 people):
     - Natural flood-basalt lava tube (floor y = +446.0 m, 55-79 m beneath Tallwalls' kipuka)
     - Central Sunlit Vault directly under the 42 m Vrinemeton Skylight Well `(0, -28)`
     - Clockwise spiral-bent access ramp from T2 Middle Ward `(64, 507, 136) -> (38, 446, 56)`
     - Great Veil Mist Mouth `(-148, 446, -420)` venting forge smoke behind the 494 m Western Waterfall (`Da-Holwey`)
     - Reserve Captured Biogel Hormone Sanctuary, 4 x 12.4 m Waterfall Wheel Smithies, 3 x Veil-Swift Guano Saltpeter
       Works (189.8 t/yr #1 global export), Lava-Tube Mushroom Vault, Skarn Adit, and 10 x Rock-Cut Wall Cells.
   Zero THREE, zero DOM, zero numeric || defaults. */

var TW_CAVERN = (function () {
  'use strict';

  var cached = null;
  var FLOOR_Y = 446.0;

  function build() {
    if (cached) return cached;
    if (typeof KCITY === 'undefined' || !KCITY.cavern) {
      throw new Error('42-tw-cavern: KCITY.cavern must be loaded first');
    }

    var CV = KCITY.cavern;
    var H = CV.create({
      id: 'tallwalls.undergate',
      world: 6501268,
      seed: 9681,
      districts: ['vault', 'forges', 'nitre', 'ramp'],
      tune: {
        rock: 0.8,
        headroom: 4.8,
        wayHead: 6.2,
        grade: 0.08,
        ramp: 0.42,
        deckTol: 0.25,
        doorTol: 1.5,
        daylight: 260
      }
    });

    CV.addDeck(H, { id: 'deck.undergate', i: 0, y: FLOOR_Y, h: 24.0, clear: 18.0, name: 'Da-Holwey Undergate Lava Tube', light: 'well' });

    /* Nodes along the lava tube, ramp, and guano siding */
    CV.addNode(H, { id: 'n.surface', kind: 'mouth', x: 92.0, y: 506.0, z: 194.0 });
    CV.addNode(H, { id: 'n.rampMid', kind: 'junction', x: 96.0, y: 476.0, z: 108.0 });
    CV.addNode(H, { id: 'n.south', kind: 'junction', x: 24.0, y: FLOOR_Y, z: 54.0 });
    CV.addNode(H, { id: 'n.vault', kind: 'junction', x: 0.0, y: FLOOR_Y, z: -28.0, space: 'sp.skylight' });
    CV.addNode(H, { id: 'n.forgeHub', kind: 'junction', x: -58.0, y: FLOOR_Y, z: -158.0 });
    CV.addNode(H, { id: 'n.veilMouth', kind: 'mouth', x: -148.0, y: FLOOR_Y, z: -420.0 });
    CV.addNode(H, { id: 'n.nitreEnd', kind: 'end', x: 112.0, y: FLOOR_Y, z: -188.0 });

    /* Central Sunlit Lava-Tube Vault beneath the 42 m Vrinemeton Skylight */
    CV.addSpace(H, {
      id: 'sp.skylight',
      kind: 'well',
      x: 0.0,
      y: FLOOR_Y,
      z: -28.0,
      w: 58.0,
      d: 58.0,
      h: 28.0,
      ry: 0,
      deck: 0,
      prim: 'none',
      joins: ['w.south-vault', 'w.vault-forge', 'w.nitre-siding']
    });

    /* Ways */
    CV.addWay(H, {
      id: 'w.entry-rampUpper',
      kind: 'ramp',
      a: 'n.surface',
      b: 'n.rampMid',
      w: 11.0,
      h: 8.5,
      prim: 'tube',
      district: 'ramp',
      joins: ['w.entry-rampLower']
    });
    CV.addWay(H, {
      id: 'w.entry-rampLower',
      kind: 'ramp',
      a: 'n.rampMid',
      b: 'n.south',
      w: 12.0,
      h: 9.5,
      prim: 'tube',
      district: 'ramp',
      joins: ['w.entry-rampUpper', 'w.south-vault']
    });
    CV.addWay(H, {
      id: 'w.south-vault',
      kind: 'tube',
      a: 'n.south',
      b: 'n.vault',
      w: 28.0,
      h: 20.0,
      prim: 'tube',
      deck: 0,
      district: 'vault',
      joins: ['w.entry-rampLower', 'sp.skylight']
    });
    CV.addWay(H, {
      id: 'w.vault-forge',
      kind: 'tube',
      a: 'n.vault',
      b: 'n.forgeHub',
      w: 32.0,
      h: 22.0,
      prim: 'tube',
      deck: 0,
      district: 'forges',
      joins: ['sp.skylight', 'w.forge-mouth']
    });
    CV.addWay(H, {
      id: 'w.forge-mouth',
      kind: 'tube',
      a: 'n.forgeHub',
      b: 'n.veilMouth',
      w: 30.0,
      h: 21.0,
      prim: 'tube',
      deck: 0,
      district: 'forges',
      joins: ['w.vault-forge']
    });
    CV.addWay(H, {
      id: 'w.nitre-siding',
      kind: 'tube',
      a: 'n.vault',
      b: 'n.nitreEnd',
      w: 26.0,
      h: 18.5,
      prim: 'tube',
      deck: 0,
      district: 'nitre',
      joins: ['sp.skylight']
    });

    var allTubeJoins = ['sp.skylight', 'w.south-vault', 'w.vault-forge', 'w.forge-mouth', 'w.nitre-siding', 'w.entry-rampLower'];

    /* Helper: compute exact side-of-way coordinates & inward yaw facing the way's centerline */
    function alongWay(wayId, sDist, sideSign, off) {
      var wy = CV.get(H, wayId);
      var p = CV.wayAt(wy, sDist);
      var nx = -p.tz * sideSign, nz = p.tx * sideSign;
      return {
        x: +(p.x + nx * off).toFixed(2),
        z: +(p.z + nz * off).toFixed(2),
        ry: +Math.atan2(-nx, -nz).toFixed(4)
      };
    }

    var pBio   = alongWay('w.south-vault', 66.0, 1, 14.0);
    var pMush  = alongWay('w.vault-forge', 18.0, 1, 13.5);
    var pF1    = alongWay('w.vault-forge', 72.0, 1, 13.0);
    var pMine  = alongWay('w.vault-forge', 112.0, -1, 12.5);
    var pF2    = alongWay('w.forge-mouth', 48.0, 1, 13.0);
    var pF3    = alongWay('w.forge-mouth', 132.0, 1, 13.0);
    var pF4    = alongWay('w.forge-mouth', 214.0, 1, 13.0);
    var pN1    = alongWay('w.nitre-siding', 58.0, -1, 12.5);
    var pN2    = alongWay('w.nitre-siding', 118.0, -1, 12.5);
    var pN3    = alongWay('w.nitre-siding', 172.0, -1, 12.5);
    var pC1    = alongWay('w.south-vault', 26.0, 1, 11.0);
    var pC2    = alongWay('w.south-vault', 28.0, -1, 11.0);
    var pC3    = alongWay('w.vault-forge', 56.0, -1, 11.5);
    var pC4    = alongWay('w.forge-mouth', 36.0, -1, 11.0);
    var pC5    = alongWay('w.forge-mouth', 96.0, -1, 11.0);
    var pC6    = alongWay('w.forge-mouth', 168.0, -1, 11.0);
    var pC7    = alongWay('w.nitre-siding', 76.0, 1, 11.0);
    var pC8    = alongWay('w.nitre-siding', 142.0, 1, 11.0);

    /* Subterranean building lots (total = 360 people in tallwalls.undergate) */
    var rawSites = [
      { id: 'ug.biogel', way: 'w.south-vault', key: 'vr_captured_biogel_sanctuary', v: 0, x: pBio.x, z: pBio.z, ry: pBio.ry, w: 22.8, d: 19.8, h: 15.2, hero: true, people: 24, district: 'vault', why: 'Undergate Reserve Biogel Hormone Vault & Genepriest Emergency Cell' },
      { id: 'ug.mushroom', way: 'w.vault-forge', key: 'vr_lava_mushroom_vault', v: 0, x: pMush.x, z: pMush.z, ry: pMush.ry, w: 16.8, d: 15.4, h: 10.6, hero: true, people: 18, district: 'vault', why: 'Skylight Mist Cave-Mushroom & Pale-Root Vault' },

      { id: 'ug.forge1', way: 'w.vault-forge', key: 'vr_cavern_wheel_forge', v: 0, x: pF1.x, z: pF1.z, ry: pF1.ry, w: 24.6, d: 17.4, h: 14.8, hero: true, people: 28, district: 'forges', why: 'First Waterfall Wheel Four-Arm Trip-Hammer Forge' },
      { id: 'ug.forge2', way: 'w.forge-mouth', key: 'vr_cavern_wheel_forge', v: 0, x: pF2.x, z: pF2.z, ry: pF2.ry, w: 24.6, d: 17.4, h: 14.8, hero: true, people: 28, district: 'forges', why: 'Second Waterfall Wheel Greatsword & Laminar Smithy' },
      { id: 'ug.forge3', way: 'w.forge-mouth', key: 'vr_cavern_wheel_forge', v: 0, x: pF3.x, z: pF3.z, ry: pF3.ry, w: 24.6, d: 17.4, h: 14.8, hero: false, people: 26, district: 'forges', why: 'Third Waterfall Wheel Bloomery & Axle Forge' },
      { id: 'ug.forge4', way: 'w.forge-mouth', key: 'vr_cavern_wheel_forge', v: 0, x: pF4.x, z: pF4.z, ry: pF4.ry, w: 24.6, d: 17.4, h: 14.8, hero: true, people: 26, district: 'forges', why: 'Mist-Mouth Waterfall Wheel Foundry (Vents into Great Veil Spray)' },
      { id: 'ug.mine', way: 'w.vault-forge', key: 'vr_lava_tube_mine', v: 0, x: pMine.x, z: pMine.z, ry: pMine.ry, w: 17.6, d: 15.6, h: 11.6, hero: true, people: 22, district: 'forges', why: 'Contact-Skarn Magnetite, Tin & Native Silver Adit' },

      { id: 'ug.nitre1', way: 'w.nitre-siding', key: 'vr_guano_saltpeter_works', v: 0, x: pN1.x, z: pN1.z, ry: pN1.ry, w: 21.6, d: 16.4, h: 11.4, hero: true, people: 24, district: 'nitre', why: 'Da-Holwey Veil-Swift Guano Percolator & Nitre Boiling Hall I' },
      { id: 'ug.nitre2', way: 'w.nitre-siding', key: 'vr_guano_saltpeter_works', v: 0, x: pN2.x, z: pN2.z, ry: pN2.ry, w: 21.6, d: 16.4, h: 11.4, hero: false, people: 24, district: 'nitre', why: 'Da-Holwey Saltpeter Crystallizing Works II' },
      { id: 'ug.nitre3', way: 'w.nitre-siding', key: 'vr_guano_saltpeter_works', v: 0, x: pN3.x, z: pN3.z, ry: pN3.ry, w: 21.6, d: 16.4, h: 11.4, hero: false, people: 22, district: 'nitre', why: 'Da-Holwey Saltpeter Crystallizing Works III' },

      { id: 'ug.cell1', way: 'w.south-vault', key: 'vr_tube_wall_cell', v: 0, x: pC1.x, z: pC1.z, ry: pC1.ry, w: 15.4, d: 11.8, h: 9.8, hero: true, people: 16, district: 'vault', why: 'Undergate Smiths & Tungang Masons Rock-Cut Gallery Cell' },
      { id: 'ug.cell2', way: 'w.south-vault', key: 'vr_tube_wall_cell', v: 1, x: pC2.x, z: pC2.z, ry: pC2.ry, w: 15.4, d: 11.8, h: 9.8, hero: false, people: 15, district: 'vault' },
      { id: 'ug.cell3', way: 'w.vault-forge', key: 'vr_tube_wall_cell', v: 0, x: pC3.x, z: pC3.z, ry: pC3.ry, w: 15.4, d: 11.8, h: 9.8, hero: false, people: 15, district: 'forges' },
      { id: 'ug.cell4', way: 'w.forge-mouth', key: 'vr_tube_wall_cell', v: 1, x: pC4.x, z: pC4.z, ry: pC4.ry, w: 15.4, d: 11.8, h: 9.8, hero: false, people: 15, district: 'forges' },
      { id: 'ug.cell5', way: 'w.forge-mouth', key: 'vr_tube_wall_cell', v: 0, x: pC5.x, z: pC5.z, ry: pC5.ry, w: 15.4, d: 11.8, h: 9.8, hero: false, people: 15, district: 'forges' },
      { id: 'ug.cell6', way: 'w.forge-mouth', key: 'vr_tube_wall_cell', v: 1, x: pC6.x, z: pC6.z, ry: pC6.ry, w: 15.4, d: 11.8, h: 9.8, hero: false, people: 14, district: 'forges' },
      { id: 'ug.cell7', way: 'w.nitre-siding', key: 'vr_tube_wall_cell', v: 0, x: pC7.x, z: pC7.z, ry: pC7.ry, w: 15.4, d: 11.8, h: 9.8, hero: false, people: 14, district: 'nitre' },
      { id: 'ug.cell8', way: 'w.nitre-siding', key: 'vr_tube_wall_cell', v: 1, x: pC8.x, z: pC8.z, ry: pC8.ry, w: 15.4, d: 11.8, h: 9.8, hero: false, people: 14, district: 'nitre' }
    ];

    var lots = [];
    for (var i = 0; i < rawSites.length; i++) {
      var s = rawSites[i];
      CV.addSite(H, {
        id: s.id,
        at: 'in-void',
        way: s.way,
        key: s.key,
        x: s.x,
        y: FLOOR_Y,
        z: s.z,
        ry: s.ry,
        w: s.w,
        d: s.d,
        h: s.h,
        deck: 0,
        district: s.district,
        joins: allTubeJoins
      });
      lots.push({
        id: s.id,
        key: s.key,
        v: s.v,
        district: 'undergate',
        simId: 'tallwalls.undergate',
        scaleClass: 'dual',
        minDoorH: 4.45,
        x: s.x,
        y: FLOOR_Y,
        z: s.z,
        ry: s.ry,
        w: s.w,
        d: s.d,
        h: s.h,
        drop: 0,
        hero: !!s.hero,
        vacant: false,
        underground: true,
        people: s.people,
        why: s.why || null
      });
    }

    var audit = CV.audit(H);

    /* Carve real 3D signed-distance lava-tube cavern on KCAVERN (`39-core-cavern.js`) if loaded.
       Pre-sample ground on a fast O(1) 4 m 2D grid over the Undergate footprint so 3D Surface-Nets meshing runs in < 250 ms. */
    var sdc = null;
    if (typeof KCAVERN !== 'undefined' && KCAVERN.create) {
      var gx0 = -210, gz0 = -470, gStep = 4.0, gNx = 90, gNz = 180;
      var gGrid = new Float32Array((gNx + 1) * (gNz + 1));
      for (var gj = 0; gj <= gNz; gj++) {
        for (var gi = 0; gi <= gNx; gi++) {
          gGrid[gj * (gNx + 1) + gi] = tallwallsH(gx0 + gi * gStep, gz0 + gj * gStep);
        }
      }
      var fastGround = function (x, z) {
        var u = (x - gx0) / gStep, v = (z - gz0) / gStep;
        if (u < 0 || v < 0 || u >= gNx || v >= gNz) return tallwallsH(x, z);
        var i = u | 0, j = v | 0, fx = u - i, fz = v - j, st = gNx + 1;
        var h00 = gGrid[j * st + i], h10 = gGrid[j * st + i + 1];
        var h01 = gGrid[(j + 1) * st + i], h11 = gGrid[(j + 1) * st + i + 1];
        return (h00 * (1 - fx) + h10 * fx) * (1 - fz) + (h01 * (1 - fx) + h11 * fx) * fz;
      };
      sdc = KCAVERN.create({
        ground: fastGround,
        cell: 3.0,
        chunk: 24,
        seed: 9681,
        walk: null,
        minRock: 0.8
      });
      sdc.hall({
        id: 'ug.hall',
        owner: 'undergate',
        c: [TW.SKYLIGHT.x, FLOOR_Y, TW.SKYLIGHT.z],
        rx: 38.0,
        rz: 38.0,
        h: 28.0,
        belly: 0.32,
        throat: { r0: TW.SKYLIGHT.r - 1.5, r1: TW.SKYLIGHT.r, top: TW.SKYLIGHT.topY + 4.0 },
        blend: 5.0
      });
      sdc.opening({ id: 'ug.skylight', c: [TW.SKYLIGHT.x, TW.SKYLIGHT.z], r: TW.SKYLIGHT.r, rim: 2.5, kind: 'well' });
      sdc.tube({
        id: 'ug.spine',
        owner: 'undergate',
        pts: [
          [24.0, FLOOR_Y, 58.0],
          [0.0, FLOOR_Y, -28.0],
          [-58.0, FLOOR_Y, -158.0],
          [-148.0, FLOOR_Y, -424.0]
        ],
        w: 44.0,
        h: 24.0,
        blend: 4.0,
        rock: 'basalt',
        finish: 'raw'
      });
      sdc.tube({
        id: 'ug.nitre',
        owner: 'undergate',
        pts: [
          [0.0, FLOOR_Y, -28.0],
          [62.0, FLOOR_Y, -116.0],
          [116.0, FLOOR_Y, -192.0]
        ],
        w: 40.0,
        h: 20.0,
        blend: 4.0,
        rock: 'basalt',
        finish: 'raw'
      });
      sdc.tube({
        id: 'ug.ramp',
        owner: 'undergate',
        pts: [
          [92.0, 506.0, 194.0],
          [96.0, 476.0, 108.0],
          [24.0, FLOOR_Y, 54.0]
        ],
        w: 14.0,
        h: 11.0,
        blend: 3.0,
        rock: 'basalt',
        finish: 'hewn'
      });
      sdc.opening({ id: 'ug.rampMouth', c: [92.0, 194.0], r: 8.5, rim: 2.0, kind: 'well' });
      sdc.opening({ id: 'ug.veilMouth', c: [-148.0, -424.0], y: FLOOR_Y, r: 16.0, h: 20.0, kind: 'door' });
      sdc.build();
    }

    /* Register subterranean daylight well + warm hearth/forge lamps in KCAVELIGHT (`10-core-cavelight.js`) */
    if (typeof KCAVELIGHT !== 'undefined' && KCAVELIGHT.clear) {
      KCAVELIGHT.clear();
      KCAVELIGHT.opening({
        id: 'ug.skylight',
        kind: 'well',
        c: [TW.SKYLIGHT.x, TW.SKYLIGHT.z],
        r: TW.SKYLIGHT.r,
        top: TW.SKYLIGHT.topY,
        floor: FLOOR_Y
      });
      KCAVELIGHT.opening({
        id: 'ug.veilMouth',
        kind: 'portal',
        c: [-148.0, -420.0],
        r: 14.0,
        top: FLOOR_Y + 18.0,
        floor: FLOOR_Y,
        dir: [0, -1]
      });
      for (var li = 0; li < lots.length; li++) {
        var b = lots[li];
        var isForge = b.key === 'vr_cavern_wheel_forge';
        KCAVELIGHT.add({
          id: 'lamp.' + b.id,
          kind: isForge ? 'lantern' : 'lamp-amber',
          x: b.x,
          y: FLOOR_Y + (isForge ? 5.2 : 3.6),
          z: b.z,
          colour: isForge ? '#ff9630' : '#ffb858',
          intensity: isForge ? 2.4 : 1.5,
          range: isForge ? 34.0 : 22.0
        });
      }
    }

    cached = {
      plan: H,
      audit: audit,
      sdc: sdc,
      floorY: FLOOR_Y,
      lots: lots
    };
    return cached;
  }

  return { get: build, FLOOR_Y: FLOOR_Y };
})();

if (typeof globalThis !== 'undefined') {
  globalThis.TW_CAVERN = TW_CAVERN;
}

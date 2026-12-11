/* ======================== Interior set: Xanadu Orders (Flashing Eye & Azure Dream) ========================
   Order-specific monastery and sanctuary defs built on the Qiblai qnStack / qnCube contract:
     - Order of the Flashing Eye (settlements/flashing-eye/src/89qf-fe-buildings.js, 32-fe-rooms.js)
     - Order of the Azure Dream (settlements/azure-dream/src/89qa-ad-hall.js, 89qb-ad-wharf.js, 89qc-ad-summit.js)
   Note: qb_ad_dream_hall (the 54 x 30 m Hall of Dreaming with 256 dream cots) is already built hollow by
   buildAdDreamHall and is registered directly in tools/kit_rooms.py so VAUTO does not re-wrap its custom walls.
   ======================================================================================================== */
(function (IX) {
  'use strict';
  if (!IX || !IX.sets || IX.sets.byName['xanadu-orders']) return;
  const rect = IX.sets.shape.rect;
  const r3 = function (v) { return Math.round(v * 1000) / 1000; };
  const STEEP = { w: 0.88, riser: 0.22, tread: 0.22 };
  const TOWER_STAIR = { w: 0.86, riser: 0.26, tread: 0.20 };

  /* kits/qiblai/src/89q0-qb-helpers.js qnBatK: each storey shrinks by 0.98 (or 0.96 when tall for its width) */
  function qBatK(w, h, d) {
    return (1 - 2 * h * 0.025 / Math.min(w, d)) > 0.97 ? 0.98 : 0.96;
  }

  /* A qnStack body with exact per-storey battered outer polygons so VAUTO matches every storey (even 70-120 m ranges)
     and vaPlanDoors cuts & unlocks courtyard doorways on the ground-storey outer face. */
  function qBody(id, cx, cz, w, d, hs, o) {
    o = o || {};
    let ww = w, dd = d;
    const levels = hs.map(function (h, i) {
      const lv = i ? { h: h, poly: rect(r3(ww), r3(dd), cx, cz) } : { h: h };
      const k = qBatK(ww, h, dd);
      ww *= k;
      dd *= k;
      return lv;
    });
    const b = {
      id: id,
      poly: rect(w, d, cx, cz),
      y: o.y == null ? 0 : o.y,
      levels: levels,
      wall: o.wall == null ? 0.38 : o.wall,
      roof: 'flat',
      doors: o.doors || [],
      program: o.program,
      stair: o.stair || STEEP
    };
    if (o.fixtures) b.fixtures = o.fixtures;
    if (o.windows === false) b.windows = false;
    return b;
  }

  IX.sets.add({
    set: 'xanadu-orders',
    title: 'Xanadu Orders: the Flashing Eye and the Azure Dream',
    culture: 'qiblai',
    items: [
      /* ==================== ORDER OF THE FLASHING EYE (89qf-fe-buildings.js) ==================== */
      {
        key: 'qb_fe_temple',
        name: 'The Red Monastery (Order of the Flashing Eye)',
        wealth: 0.82,
        types: ['religious', 'civic', 'multi-family dwelling'],
        lot: [56, 56],
        bodies: [
          qBody('assembly-hall', 0, -8.5, 24, 17, [5.0, 4.2], {
            y: 0.8, wall: 0.45,
            doors: [{ at: [0, 0], w: 2.6 }],
            program: [['qb_dukhang', 'shrine'], ['library', 'study']]
          }),
          qBody('gate-tower', 0, 22.5, 10, 9, [3.8, 3.4, 3.2], {
            y: 0.8, wall: 0.42,
            doors: [{ at: [0, 27.0], w: 2.4 }, { at: [0, 18.0], w: 2.0 }],
            program: [['antechamber', 'guard'], ['hall'], ['study']]
          }),
          qBody('front-w', -15.5, 22.5, 21, 7, [3.6, 3.4], {
            y: 0.8,
            doors: [{ at: [-15.5, 19.0], w: 1.2 }],
            program: [['shrine', 'store'], ['dormitory', 'dormitory']]
          }),
          qBody('front-e', 15.5, 22.5, 21, 7, [3.6, 3.4], {
            y: 0.8,
            doors: [{ at: [15.5, 19.0], w: 1.2 }],
            program: [['store', 'study'], ['dormitory', 'dormitory']]
          }),
          qBody('west-range', -22.5, 0, 7, 38, [3.6, 3.4], {
            y: 0.8,
            doors: [{ at: [-19.0, -9.5], w: 1.2 }, { at: [-19.0, 9.5], w: 1.2 }],
            program: [['library', 'study', 'dormitory'], ['dormitory', 'dormitory']]
          }),
          qBody('east-range', 22.5, 0, 7, 38, [3.6, 3.4], {
            y: 0.8,
            doors: [{ at: [19.0, -9.5], w: 1.2 }, { at: [19.0, 9.5], w: 1.2 }],
            program: [['committee', 'store', 'dormitory'], ['dormitory', 'dormitory']]
          }),
          qBody('back-range', 0, -22.5, 52, 7, [3.6, 3.4], {
            y: 0.8,
            doors: [{ at: [-14.0, -19.0], w: 1.2 }, { at: [14.0, -19.0], w: 1.2 }],
            program: [['dormitory', 'dormitory', 'store'], ['bedroom', 'study', 'dormitory']]
          })
        ]
      },
      {
        key: 'qb_fe_ember',
        name: 'The Ember Tower and Hall of the Ember',
        wealth: 0.8,
        types: ['religious'],
        lot: [20, 22],
        bodies: [
          qBody('hall', 0, 2.5, 16, 15, [5.2], {
            y: 0.9, wall: 0.42,
            doors: [{ at: [0, 10.0], w: 2.2 }],
            fixtures: [{ id: 'sanctum-foot', kind: 'pillar', x: 0, z: -1.75, w: 11.4, d: 6.9, h: 5.2 }],
            program: ['hall']
          }),
          qBody('sanctum-shaft', 0, -4.0, 11, 11, [6.0, 6.0, 6.0, 6.0, 5.0], {
            y: 0.9, wall: 0.42, stair: TOWER_STAIR,
            doors: [{ at: [5.5, -7.25], w: 1.3 }],
            fixtures: [{ id: 'hall-overlap', kind: 'pillar', x: 0, z: -1.75, w: 10.8, d: 6.5, h: 5.2 }],
            program: [['shrine'], ['bedroom'], ['library'], ['hall'], ['study']]
          })
        ]
      },
      {
        key: 'qb_fe_range',
        name: 'A range of the Flashing Eye',
        wealth: 0.5,
        types: ['religious', 'civic'],
        lot: [20, 12],
        bodies: [
          qBody('range', 0, 0, 20, 12, [3.6], {
            y: 0.5,
            doors: [{ at: [0, 6.0], w: 1.6 }],
            program: [['hall', 'kitchen', 'store']]
          })
        ]
      },
      {
        key: 'qb_fe_court',
        name: 'A court of the Flashing Eye (Novices\' Court)',
        wealth: 0.5,
        types: ['religious', 'civic', 'multi-family dwelling'],
        lot: [30, 40],
        bodies: [
          qBody('front-range', 0, 16.5, 30, 7, [3.6, 3.6], {
            y: 0.5,
            doors: [{ at: [0, 20.0], w: 2.2 }, { at: [0, 13.0], w: 2.2 }],
            program: [['antechamber', 'school'], ['school', 'study']]
          }),
          qBody('back-range', 0, -16.5, 30, 7, [3.6, 3.6], {
            y: 0.5,
            doors: [{ at: [0, -13.0], w: 1.2 }],
            program: [['shrine', 'school'], ['dormitory', 'dormitory']]
          }),
          qBody('west-range', -11.5, 0, 7, 26, [3.6, 3.6], {
            y: 0.5,
            doors: [{ at: [-8.0, 0], w: 1.2 }],
            program: [['hall', 'kitchen'], ['dormitory', 'dormitory']]
          }),
          qBody('east-range', 11.5, 0, 7, 26, [3.6, 3.6], {
            y: 0.5,
            doors: [{ at: [8.0, 0], w: 1.2 }],
            program: [['dormitory', 'store'], ['dormitory', 'dormitory']]
          })
        ]
      },
      {
        key: 'qb_fe_lip_range',
        name: 'The Lip Range (Mirror Hall, Book House, Guest House, Prismarch\'s Hall)',
        wealth: 0.78,
        types: ['religious', 'civic', 'multi-family dwelling'],
        lot: [124, 20],
        bodies: [
          qBody('lip-range', 0, 0, 120, 14, [4.2, 4.2], {
            y: 0, wall: 0.42,
            doors: [
              { at: [-45, 7.0], w: 1.6 }, { at: [-45, -7.0], w: 1.6 },
              { at: [-15, 7.0], w: 1.6 }, { at: [-15, -7.0], w: 1.6 },
              { at: [15, 7.0], w: 1.6 }, { at: [15, -7.0], w: 1.6 },
              { at: [45, 7.0], w: 1.6 }, { at: [45, -7.0], w: 1.6 }
            ],
            program: [
              ['study', 'library', 'hall', 'audience'],
              ['school', 'library', 'bedroom', 'shrine']
            ]
          })
        ]
      },
      {
        key: 'qb_fe_rest',
        name: 'The Rest House on the Stair of the Eye',
        wealth: 0.4,
        types: ['religious', 'tavern/inn'],
        lot: [22, 20],
        bodies: [
          qBody('rest-house', 0, -5.4, 14, 8, [3.6, 3.6], {
            y: 0.5,
            doors: [{ at: [0, -1.4], w: 1.6 }],
            program: [['hall', 'kitchen'], ['dormitory', 'bedroom']]
          })
        ]
      },
      {
        key: 'qb_fe_hut',
        name: 'The Watch\'s Hut',
        wealth: 0.3,
        types: ['religious'],
        lot: [9, 9],
        bodies: [
          qBody('hut', 0, 0, 8, 8, [3.2], {
            y: 0.4,
            doors: [{ at: [0, 4.0], w: 1.1 }],
            program: [['dormitory', 'kitchen']]
          })
        ]
      },
      {
        key: 'qb_fe_shrine',
        name: 'A shrine of the Way of Shrines',
        wealth: 0.65,
        types: ['religious'],
        lot: [7, 7],
        bodies: [
          qBody('shrine', 0, 0, 5, 5, [3.2], {
            y: 0.4, wall: 0.32,
            doors: [{ at: [0, 2.5], w: 1.3 }],
            program: ['shrine']
          })
        ]
      },
      {
        key: 'qb_fe_gate',
        name: 'A gate of the Flashing Eye',
        types: ['religious', 'civic'],
        skip: 'precinct gatehouse passage (walked through)'
      },

      /* ==================== ORDER OF THE AZURE DREAM (89qa / 89qb / 89qc) ==================== */
      {
        key: 'qb_ad_waking',
        name: 'The Waking Gallery and the Register',
        wealth: 0.78,
        types: ['religious', 'civic'],
        lot: [30, 60],
        bodies: [
          qBody('waking-range', 0, 0, 30, 58, [3.6, 3.2], {
            y: 0.8, wall: 0.42,
            doors: [{ at: [0, 29.0], w: 1.8 }],
            program: [
              ['xa_waking', 'xa_waking', 'study', 'library'],
              ['dormitory', 'dormitory', 'library', 'study']
            ]
          })
        ]
      },
      {
        key: 'qb_ad_cup_house',
        name: 'The Cup House',
        wealth: 0.65,
        types: ['religious'],
        lot: [18, 14],
        bodies: [
          qBody('cup-house', 0, 0, 14, 12, [3.4, 3.0], {
            y: 0.6,
            doors: [{ at: [0, 6.0], w: 1.6 }],
            program: [['xa_apothecary', 'kitchen'], ['study', 'store']]
          })
        ]
      },
      {
        key: 'qb_ad_fishermonks',
        name: 'The fishermonks\' house',
        wealth: 0.55,
        types: ['religious', 'multi-family dwelling'],
        lot: [72, 46],
        bodies: [
          qBody('back-range', 0, -18.0, 70, 8, [3.4, 3.0], {
            y: 0.8,
            doors: [
              { at: [-23.333, -14.0], w: 1.2 },
              { at: [0, -14.0], w: 1.2 },
              { at: [23.333, -14.0], w: 1.2 }
            ],
            program: [
              ['hall', 'shrine', 'kitchen', 'store'],
              ['dormitory', 'shrine', 'dormitory', 'study']
            ]
          }),
          qBody('west-range', -31.0, 3.0, 8, 34, [3.4, 3.0], {
            y: 0.8,
            doors: [
              { at: [-27.0, -9.75], w: 1.2 },
              { at: [-27.0, -1.25], w: 1.2 },
              { at: [-27.0, 7.25], w: 1.2 },
              { at: [-27.0, 15.75], w: 1.2 }
            ],
            program: [
              ['dormitory', 'dormitory', 'workshop'],
              ['dormitory', 'dormitory', 'store']
            ]
          }),
          qBody('east-range', 31.0, 3.0, 8, 34, [3.4, 3.0], {
            y: 0.8,
            doors: [
              { at: [27.0, -9.75], w: 1.2 },
              { at: [27.0, -1.25], w: 1.2 },
              { at: [27.0, 7.25], w: 1.2 },
              { at: [27.0, 15.75], w: 1.2 }
            ],
            program: [
              ['dormitory', 'dormitory', 'store'],
              ['dormitory', 'dormitory', 'study']
            ]
          })
        ]
      },
      {
        key: 'qb_ad_station_watch',
        name: 'The Station Watch',
        wealth: 0.6,
        types: ['religious', 'civic'],
        lot: [26, 26],
        bodies: [
          qBody('back-range', 0, -7.8, 22, 6.4, [3.2, 3.0], {
            y: 0.7,
            doors: [{ at: [-5.5, -4.6], w: 1.1 }, { at: [5.5, -4.6], w: 1.1 }],
            program: [['guard', 'study'], ['dormitory', 'dormitory']]
          }),
          qBody('west-range', -7.8, 3.2, 6.4, 15.6, [3.2, 3.0], {
            y: 0.7,
            doors: [{ at: [-4.6, -0.7], w: 1.1 }, { at: [-4.6, 7.1], w: 1.1 }],
            program: [['kitchen', 'store'], ['dormitory']]
          }),
          qBody('east-range', 7.8, 3.2, 6.4, 15.6, [3.2, 3.0], {
            y: 0.7,
            doors: [{ at: [4.6, -0.7], w: 1.1 }, { at: [4.6, 7.1], w: 1.1 }],
            program: [['store', 'study'], ['dormitory']]
          })
        ]
      },
      {
        key: 'qb_ad_relay_lamp',
        name: 'The relay lamp keeper\'s hut',
        wealth: 0.4,
        types: ['religious'],
        lot: [12, 14],
        bodies: [
          qBody('keeper-hut', 0, 4.6, 7, 4, [2.8], {
            y: 0.6, wall: 0.32,
            doors: [{ at: [0, 6.6], w: 1.1 }],
            program: ['guard']
          })
        ]
      }
    ]
  });
})(typeof KratorInteriors !== 'undefined' ? KratorInteriors : null);

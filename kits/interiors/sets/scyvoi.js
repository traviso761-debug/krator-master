/* ======================== Interior set: Scyvoi / Borunsa (kits/scyvoi) ========================
   All building, tent, wagon, craft, tethering and Baelu fire-redoubt definitions in kits/scyvoi
   (89-rows.js):
     - Small household tents (5): tent-hunter-ger, tent-bell, tent-black-small, tent-tibet-small, tent-gur
     - Large multi-family tents (5): tent-great-ger, tent-black-great, tent-tibet-hall, tent-applique, tent-tibet-great
     - Chief, shaman & trades (7): tent-chief, wagon-chief, ger-shaman, tent-smithy, tent-hidemaker, tent-supply, tent-cartwright
     - Polygonal-granophyre fire redoubt (1): baelu
     - Open folds & tethering fixtures (5, skip): goat-fold, bison-pen, tether-post, tether-boulder, tether-line
   Furnished from kits/catalog/krator-master-furniture-scyvoi.js (appliqué shyrdak & Boruntun tamga
   felts, cold-flame kilims, toshak cushions, bolsters, red-painted horn-scroll chests, pierced
   brass lanterns, Fort Ebon lamellar armour stands, and steppe craft stations).
   ============================================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect, circle = SH.circle;
  const R3 = function (v) { return Math.round(v * 1000) / 1000; };
  if (!IX.CULTURE_FAMILY.scyvoi) {
    IX.CULTURE_FAMILY.scyvoi = ['ashnomad', 'nomad', 'beast-rider', 'generic', 'scrap'];
  }

  IX.sets.add({
    set: 'scyvoi',
    title: 'Scyvoi (Borunsa): Felt Gers, Black Pavilions & Polygonal-Granophyre Baelu Holds',
    culture: 'scyvoi',
    items: [
      /* ==================== SMALL SINGLE-HOUSEHOLD TENTS ==================== */
      {
        key: 'tent-hunter-ger', name: 'Hunter ger', culture: 'scyvoi', wealth: 0.46,
        types: ['dwelling-single'], lot: [8.0, 8.0],
        rooms: [{
          id: 'ger', kind: 'an_tent_cottage', poly: circle(3.3, 12), y: 0.06, h: 3.1,
          doors: [{ at: [0, R3(3.3 * Math.cos(Math.PI / 12))], w: 1.15, swing: 'none' }]
        }],
        note: 'lattice-walled felt hunter ger dressed with shyrdak horn-scroll rugs, red-lacquered chest and iron stove'
      },
      {
        key: 'tent-bell', name: 'Scalloped bell tent', culture: 'scyvoi', wealth: 0.50,
        types: ['dwelling-single'], lot: [8.4, 8.4],
        rooms: [{
          id: 'bell', kind: 'an_tent_cottage', poly: circle(3.45, 12), y: 0.06, h: 3.25,
          doors: [{ at: [0, R3(3.45 * Math.cos(Math.PI / 12))], w: 1.2, swing: 'none' }]
        }],
        note: 'valanced madder-and-cream felt bell tent of a Borunsa salamander outrider household'
      },
      {
        key: 'tent-black-small', name: 'Small black goat-hair tent', culture: 'scyvoi', wealth: 0.42,
        types: ['dwelling-single'], lot: [8.6, 7.6],
        bodies: [{
          id: 'black_small', poly: rect(6.8, 5.8), y: 0.05, levels: [{ h: 2.95 }],
          wall: 0.16, roof: 'gable', pitch: 0.36, windows: false,
          doors: [{ at: [0, 2.9], w: 1.2, swing: 'none' }], program: ['an_tent_cottage']
        }],
        note: 'guyed black goat-hair herder awning pitched over knotted felt carpets, saddle-bag stores and brass fire-bowl'
      },
      {
        key: 'tent-tibet-small', name: 'Horn-guyed ridge tent', culture: 'scyvoi', wealth: 0.48,
        types: ['dwelling-single'], lot: [8.4, 8.0],
        bodies: [{
          id: 'tibet_small', poly: rect(6.6, 6.2), y: 0.05, levels: [{ h: 3.05 }],
          wall: 0.16, roof: 'gable', pitch: 0.42, windows: false,
          doors: [{ at: [0, 3.1], w: 1.2, swing: 'none' }], program: ['an_tent_cottage']
        }],
        note: 'high-guyed black-felt steppe tent trimmed with Boruntun tamga felt bands and toshak floor seats'
      },
      {
        key: 'tent-gur', name: 'Bent-rib felt gur', culture: 'scyvoi', wealth: 0.45,
        types: ['dwelling-single'], lot: [7.8, 7.8],
        rooms: [{
          id: 'gur', kind: 'an_tent_cottage', poly: circle(3.25, 12), y: 0.06, h: 3.05,
          doors: [{ at: [0, R3(3.25 * Math.cos(Math.PI / 12))], w: 1.15, swing: 'none' }]
        }],
        note: 'domed willow-and-poplar rib felt gur sheltering a single fire-pastoralist family'
      },

      /* ==================== LARGE MULTI-FAMILY CLAN TENTS ==================== */
      {
        key: 'tent-great-ger', name: 'Great clan ger', culture: 'scyvoi', wealth: 0.64,
        types: ['dwelling-multi'], units: 2, lot: [13.8, 13.2],
        bodies: [{
          id: 'great_ger', poly: rect(11.6, 10.8), y: 0.08, levels: [{ h: 3.6 }],
          wall: 0.20, roof: 'hip', pitch: 0.48, windows: false,
          doors: [{ at: [-2.6, 5.4], w: 1.35, swing: 'none' }, { at: [2.6, 5.4], w: 1.35, swing: 'none' }],
          program: ['an_tent_cottage', 'an_tent_cottage']
        }],
        note: 'broad felt clan pavilion divided by carved lattice screens between two extended-family hearths (units = 2)'
      },
      {
        key: 'tent-black-great', name: 'Great black goat-hair pavilion', culture: 'scyvoi', wealth: 0.56,
        types: ['dwelling-multi'], units: 2, lot: [16.4, 12.6],
        bodies: [{
          id: 'black_great', poly: rect(14.2, 10.4), y: 0.06, levels: [{ h: 3.35 }],
          wall: 0.18, roof: 'gable', pitch: 0.34, windows: false,
          doors: [{ at: [-3.3, 5.2], w: 1.4, swing: 'none' }, { at: [3.3, 5.2], w: 1.4, swing: 'none' }],
          program: ['an_tent_cottage', 'an_tent_cottage']
        }],
        note: 'multi-pole black goat-hair canopy shading two sept households during dryland heat (units = 2)'
      },
      {
        key: 'tent-tibet-hall', name: 'Guyed steppe hall pavilion', culture: 'scyvoi', wealth: 0.64,
        types: ['dwelling-multi'], units: 2, lot: [15.8, 12.4],
        bodies: [{
          id: 'tibet_hall', poly: rect(13.6, 10.2), y: 0.06, levels: [{ h: 3.45 }],
          wall: 0.18, roof: 'gable', pitch: 0.42, windows: false,
          doors: [{ at: [-3.1, 5.1], w: 1.35, swing: 'none' }, { at: [3.1, 5.1], w: 1.35, swing: 'none' }],
          program: ['an_tent_cottage', 'an_tent_cottage']
        }],
        note: 'ridge-pole Borunsa hall tent hung with pierced brass lanterns and cold-flame kilims (units = 2)'
      },
      {
        key: 'tent-applique', name: 'Applique tamga-felt clan marquee', culture: 'scyvoi', wealth: 0.70,
        types: ['dwelling-multi'], units: 2, lot: [15.0, 12.8],
        bodies: [{
          id: 'applique_marquee', poly: rect(12.8, 10.6), y: 0.08, levels: [{ h: 3.55 }],
          wall: 0.20, roof: 'hip', pitch: 0.46, windows: false,
          doors: [{ at: [-2.9, 5.3], w: 1.4, swing: 'none' }, { at: [2.9, 5.3], w: 1.4, swing: 'none' }],
          program: ['an_tent_cottage', 'an_tent_cottage']
        }],
        note: 'richly stitched madder, saffron and indigo tamga-applique marquee of a senior sept (units = 2)'
      },
      {
        key: 'tent-tibet-great', name: 'Great twin-ridge steppe pavilion', culture: 'scyvoi', wealth: 0.66,
        types: ['dwelling-multi'], units: 2, lot: [17.0, 13.4],
        bodies: [{
          id: 'tibet_great', poly: rect(14.8, 11.2), y: 0.08, levels: [{ h: 3.6 }],
          wall: 0.20, roof: 'gable', pitch: 0.44, windows: false,
          doors: [{ at: [-3.4, 5.6], w: 1.4, swing: 'none' }, { at: [3.4, 5.6], w: 1.4, swing: 'none' }],
          program: ['an_tent_cottage', 'an_tent_cottage']
        }],
        note: 'expansive guyed ridge pavilion housing two rider lineages and their tack chests (units = 2)'
      },

      /* ==================== KHAN, WAGON, SHAMAN, TRADES & THE BAELU ==================== */
      {
        key: 'tent-chief', name: 'Khan crimson and tamga court pavilion', culture: 'scyvoi', wealth: 0.88,
        types: ['civic', 'dwelling-single'], lot: [22.0, 19.0],
        bodies: [{
          id: 'chief_pavilion', poly: rect(18.4, 15.6), y: 0.12, levels: [{ h: 4.1 }],
          wall: 0.24, roof: 'hip', pitch: 0.50, windows: false,
          doors: [{ at: [0, 7.8], w: 2.0, swing: 'none' }],
          program: ['audience', 'an_tent_cottage', 'bedroom']
        }],
        note: 'court-tier Khan pavilion with gilt seat of state, knotted medallion carpets, mosaic-glass lanterns and canopy bed'
      },
      {
        key: 'wagon-chief', name: 'Khan great ger-wagon', culture: 'scyvoi', wealth: 0.84,
        types: ['dwelling-single'], lot: [10.4, 12.6],
        rooms: [{
          id: 'wagon_ger', kind: 'an_tent_cottage', poly: circle(3.45, 12), y: 1.35, h: 3.25,
          doors: [{ at: [0, R3(3.45 * Math.cos(Math.PI / 12))], w: 1.15, swing: 'none' }]
        }],
        note: 'great draught-salamander court ger mounted high on an iron-tyred walnut axle frame'
      },
      {
        key: 'ger-shaman', name: 'Fire-seer shaman divination ger', culture: 'scyvoi', wealth: 0.76,
        types: ['religious'], residence: false, lot: [9.6, 9.6],
        rooms: [{
          id: 'shaman_ger', kind: 'shrine', poly: circle(3.6, 12), y: 0.08, h: 3.45,
          doors: [{ at: [0, R3(3.6 * Math.cos(Math.PI / 12))], w: 1.25, swing: 'none' }]
        }],
        note: 'myrrh-scented spirit ger hung with painted shaman drums, gilt horns, ribbon pennants and ancestor totems'
      },
      {
        key: 'tent-smithy', name: 'Fort Ebon scrap-steel and bronze smithy tent', culture: 'scyvoi', wealth: 0.54,
        types: ['industry', 'shop'], residence: false, lot: [11.6, 10.2],
        bodies: [{
          id: 'smithy_tent', poly: rect(9.4, 8.2), y: 0.05, levels: [{ h: 3.3 }],
          wall: 0.18, roof: 'gable', pitch: 0.40, windows: false,
          doors: [{ at: [0, 4.1], w: 1.75, swing: 'none' }], program: ['smithy']
        }],
        note: 'open-skirted kopje smithy forging salvaged Fort Ebon lamellar steel, tamga branding irons and chariot tyres'
      },
      {
        key: 'tent-hidemaker', name: 'Salamander-hide tanner and felt-fuller tent', culture: 'scyvoi', wealth: 0.56,
        types: ['industry', 'shop'], residence: false, lot: [13.0, 10.8],
        bodies: [{
          id: 'hidemaker_tent', poly: rect(10.8, 8.8), y: 0.05, levels: [{ h: 3.25 }],
          wall: 0.18, roof: 'gable', pitch: 0.40, windows: false,
          doors: [{ at: [0, 4.4], w: 1.75, swing: 'none' }], program: ['workshop', 'shop']
        }],
        note: 'hide-curing, felt-pressing and saddle-stitching awning producing Boruntun tamga-felt tack and lamellar barding'
      },
      {
        key: 'tent-supply', name: 'Sept myrrh, ashmillet and carob supply tent', culture: 'scyvoi', wealth: 0.56,
        types: ['market', 'shop'], residence: false, lot: [13.8, 10.8],
        bodies: [{
          id: 'supply_tent', poly: rect(11.6, 8.8), y: 0.05, levels: [{ h: 3.3 }],
          wall: 0.18, roof: 'gable', pitch: 0.42, windows: false,
          doors: [{ at: [0, 4.4], w: 1.8, swing: 'none' }], program: ['shop', 'store']
        }],
        note: 'barter and quartermaster tent stacked with tamga-stamped felt bales, myrrh resin chests, kumis stills and grain bins'
      },
      {
        key: 'tent-cartwright', name: 'Chariot wheelwright and steam-bending tent', culture: 'scyvoi', wealth: 0.56,
        types: ['industry'], residence: false, lot: [13.4, 10.6],
        bodies: [{
          id: 'cartwright_tent', poly: rect(11.2, 8.6), y: 0.05, levels: [{ h: 3.35 }],
          wall: 0.18, roof: 'gable', pitch: 0.40, windows: false,
          doors: [{ at: [0, 4.3], w: 1.8, swing: 'none' }], program: ['workshop', 'store']
        }],
        note: 'poplar-and-walnut chariot workshop equipped with bow lathes, workbenches and draught-yoke timber racks'
      },
      {
        key: 'baelu', name: 'The Baelu polygonal-granophyre grass-fire redoubt', culture: 'scyvoi', wealth: 0.66,
        types: ['civic', 'dwelling-multi'], units: 2, lot: [64.0, 64.0],
        bodies: [
          {
            id: 'baelu_north_moot', poly: rect(15.6, 6.2, 0, -25.8), y: 4.5,
            levels: [{ h: 3.9 }, { h: 3.9 }], wall: 0.48, roof: 'flat',
            doors: [{ at: [0, -22.7], w: 1.6 }],
            program: [['hall', 'armoury'], ['audience', 'store']]
          },
          {
            id: 'baelu_west_cells', poly: rect(6.2, 15.2, -25.8, 0), y: 4.5,
            levels: [{ h: 3.9 }], wall: 0.48, roof: 'flat',
            doors: [{ at: [-22.7, 0], w: 1.45 }],
            program: ['an_tent_cottage']
          },
          {
            id: 'baelu_east_cells', poly: rect(6.2, 15.2, 25.8, 0), y: 4.5,
            levels: [{ h: 3.9 }], wall: 0.48, roof: 'flat',
            doors: [{ at: [22.7, 0], w: 1.45 }],
            program: ['an_tent_cottage']
          }
        ],
        note: 'fitted polygonal red-granophyre ring fortress (54-bl-baelu.js, court at y = 4.5 m) where Borunsa bands shelter from kiln-country grass fires'
      },

      /* ==================== OPEN FOLDS & TETHERING FIXTURES ==================== */
      {
        key: 'goat-fold', name: 'Dry-stone goat fold', culture: 'scyvoi', types: ['farm'], lot: [16.0, 14.0],
        skip: 'unroofed dry-stone kopje livestock enclosure with no enclosed room'
      },
      {
        key: 'bison-pen', name: 'Steppe bison and cattle kraal', culture: 'scyvoi', types: ['farm'], lot: [20.0, 18.0],
        skip: 'open-air timber-and-boulder livestock kraal: nothing roofed'
      },
      {
        key: 'tether-post', name: 'Carved salamander tether post', culture: 'scyvoi', types: ['infrastructure'], lot: [2.0, 2.0],
        skip: 'outdoor iron-ringed mount tethering post'
      },
      {
        key: 'tether-boulder', name: 'Tamga-branded tether boulder', culture: 'scyvoi', types: ['infrastructure'], lot: [3.4, 3.0],
        skip: 'outdoor kopje granophyre tethering boulder and salt lick'
      },
      {
        key: 'tether-line', name: 'Salamander picket line', culture: 'scyvoi', types: ['farm', 'infrastructure'], lot: [16.0, 8.0],
        skip: 'open-air salamander picket rope and watering troughs'
      }
    ]
  });
})(KratorInteriors);

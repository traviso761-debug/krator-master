/* ======================== Interior set: Ash Nomads & Andaru (kits/ash-nomads) ========================
   All 18 tent and camp definitions of the Ash Nomads / Andaru beetle-riders of the Throne ash plains:
     - Single-household tents (5): tent-spire-small, tent-dome, tent-ridge, tent-bell-spire, tent-lean-to
     - Extended-clan tents (5): tent-spire-great, tent-star, tent-twin-peak, tent-long-black, tent-great-dome
     - Camp halls, shrine & trades (6): tent-chieftain, tent-assembly, hut-shaman, tent-smithy,
       tent-chitinworker, tent-supply
     - Open picket & tethering gear (2, skip): tether-post, beetle-line
   ====================================================================== */
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect;
  const R3 = function (v) { return Math.round(v * 1000) / 1000; };

  IX.sets.add({ set: 'ashnomad', title: 'Ash Nomads: Chitin-and-Felt Tents of the Volcanic Ash Plains', culture: 'ashnomad', items: [
    /* ==================== SINGLE-HOUSEHOLD TENTS ==================== */
    { key: 'tent-spire-small', name: 'Spire tent', culture: 'ashnomad', wealth: 0.45, types: ['dwelling-single'], lot: [7.4, 7.4],
      rooms: [{ id: 'tent', kind: 'an_tent_cottage', poly: SH.circle(3.1, 12), y: 0.05, h: 3.2,
        doors: [{ at: [0, R3(3.1 * Math.cos(Math.PI / 12))], w: 1.1, swing: 'none' }] }],
      note: 'conical ash-felt family tent dressed with Nazca-Dunmer step-fret bands and chitin chests' },
    { key: 'tent-dome', name: 'Hide dome', culture: 'ashnomad', wealth: 0.42, types: ['dwelling-single'], lot: [6.8, 6.8],
      rooms: [{ id: 'dome', kind: 'an_tent_cottage', poly: SH.circle(2.95, 12), y: 0.05, h: 3.0,
        doors: [{ at: [0, R3(2.95 * Math.cos(Math.PI / 12))], w: 1.05, swing: 'none' }] }],
      note: 'bent-rib hide and chitin-plate dome tent over a woven ash-plain rug' },
    { key: 'tent-ridge', name: 'Ridge tent', culture: 'ashnomad', wealth: 0.44, types: ['dwelling-single'], lot: [6.6, 7.6],
      bodies: [{ id: 'ridge', poly: rect(5.8, 6.6), y: 0.05, levels: [{ h: 3.0 }], wall: 0.16, roof: 'gable', pitch: 0.45, windows: false,
        doors: [{ at: [0, 3.3], w: 1.15, swing: 'none' }], program: ['an_tent_cottage'] }],
      note: 'guyed black-felt ridge tent with iron fire-box, hide pallet and saddle-bag larder' },
    { key: 'tent-bell-spire', name: 'Petal bell tent', culture: 'ashnomad', wealth: 0.52, types: ['dwelling-single'], lot: [8.2, 8.2],
      rooms: [{ id: 'bell', kind: 'an_tent_cottage', poly: SH.circle(3.4, 12), y: 0.05, h: 3.3,
        doors: [{ at: [0, R3(3.4 * Math.cos(Math.PI / 12))], w: 1.2, swing: 'none' }] }],
      note: 'scalloped red-and-ochre valance bell tent of a senior beetle-rider household' },
    { key: 'tent-lean-to', name: 'Ash-screen lean-to', culture: 'ashnomad', types: ['dwelling-single'], lot: [6.4, 5.6],
      skip: 'open three-sided windward ash-and-cinder shelter screen with no enclosed room' },

    /* ==================== EXTENDED-CLAN MULTI-FAMILY TENTS ==================== */
    { key: 'tent-spire-great', name: 'Great spire tent', culture: 'ashnomad', wealth: 0.58, types: ['dwelling-multi'], units: 2, lot: [13.4, 13.4],
      bodies: [{ id: 'great-spire', poly: rect(11.4, 10.6), y: 0.05, levels: [{ h: 3.6 }], wall: 0.2, roof: 'hip', pitch: 0.55, windows: false,
        doors: [{ at: [-2.6, 5.3], w: 1.3, swing: 'none' }, { at: [2.6, 5.3], w: 1.3, swing: 'none' }],
        program: ['an_tent_cottage', 'an_tent_cottage'] }],
      note: 'tall twin-hearth clan spire pavilion partitioned by painted ash screens (units = 2)' },
    { key: 'tent-star', name: 'Star tent', culture: 'ashnomad', wealth: 0.62, types: ['dwelling-multi'], units: 2, lot: [15.0, 15.0],
      bodies: [{ id: 'star-tent', poly: rect(12.2, 11.2), y: 0.05, levels: [{ h: 3.6 }], wall: 0.2, roof: 'hip', pitch: 0.5, windows: false,
        doors: [{ at: [-2.8, 5.6], w: 1.3, swing: 'none' }, { at: [2.8, 5.6], w: 1.3, swing: 'none' }],
        program: ['an_tent_cottage', 'an_tent_cottage'] }],
      note: 'multi-guyed radial star canopy housing two extended rider kin-groups (units = 2)' },
    { key: 'tent-twin-peak', name: 'Twin-peaked tent', culture: 'ashnomad', wealth: 0.56, types: ['dwelling-multi'], units: 2, lot: [16.0, 11.5],
      bodies: [{ id: 'twin-peak', poly: rect(14.0, 9.6), y: 0.05, levels: [{ h: 3.4 }], wall: 0.18, roof: 'gable', pitch: 0.48, windows: false,
        doors: [{ at: [-3.2, 4.8], w: 1.3, swing: 'none' }, { at: [3.2, 4.8], w: 1.3, swing: 'none' }],
        program: ['an_tent_cottage', 'an_tent_cottage'] }],
      note: 'two-pole ridge marquee divided between twin hearths (units = 2)' },
    { key: 'tent-long-black', name: 'Long black tent', culture: 'ashnomad', wealth: 0.54, types: ['dwelling-multi'], units: 2, lot: [16.4, 14.0],
      bodies: [{ id: 'long-black', poly: rect(14.4, 11.4), y: 0.05, levels: [{ h: 3.3 }], wall: 0.18, roof: 'gable', pitch: 0.35, windows: false,
        doors: [{ at: [-3.4, 5.7], w: 1.4, swing: 'none' }, { at: [3.4, 5.7], w: 1.4, swing: 'none' }],
        program: ['an_tent_cottage', 'an_tent_cottage'] }],
      note: 'wide goat-and-runner-hair black pavilion of herder families (units = 2)' },
    { key: 'tent-great-dome', name: 'Great hide dome', culture: 'ashnomad', wealth: 0.58, types: ['dwelling-multi'], units: 2, lot: [12.0, 12.0],
      bodies: [{ id: 'great-dome', poly: rect(10.4, 10.0), y: 0.05, levels: [{ h: 3.4 }], wall: 0.2, roof: 'hip', pitch: 0.42, windows: false,
        doors: [{ at: [-2.4, 5.0], w: 1.25, swing: 'none' }, { at: [2.4, 5.0], w: 1.25, swing: 'none' }],
        program: ['an_tent_cottage', 'an_tent_cottage'] }],
      note: 'heavy chitin-ribbed winter dome sheltering two family hearths against ashfall (units = 2)' },

    /* ==================== CHIEFTAIN, ASSEMBLY, SHRINE & CRAFTS ==================== */
    { key: 'tent-chieftain', name: 'Chieftain\'s pavilion', culture: 'ashnomad', wealth: 0.86, types: ['civic', 'dwelling-single'], lot: [27.0, 27.0],
      bodies: [{ id: 'chieftain', poly: rect(20.0, 18.0), y: 0.1, levels: [{ h: 4.2 }], wall: 0.24, roof: 'hip', pitch: 0.52, windows: false,
        doors: [{ at: [0, 9.0], w: 2.0, swing: 'none' }], program: ['audience', 'an_tent_cottage', 'bedroom'] }],
      note: 'grand lacquered-chitin and crimson-silk chieftain canopy with carapace seat of state and household' },
    { key: 'tent-assembly', name: 'Assembly and mess hall', culture: 'ashnomad', wealth: 0.72, types: ['civic', 'tavern'], residence: false, lot: [30.0, 32.0],
      bodies: [{ id: 'assembly', poly: rect(22.0, 20.0), y: 0.1, levels: [{ h: 4.0 }], wall: 0.22, roof: 'gable', pitch: 0.45, windows: false,
        doors: [{ at: [-4.0, 10.0], w: 2.0, swing: 'none' }, { at: [4.0, 10.0], w: 2.0, swing: 'none' }],
        program: ['tavern', 'hall', 'kitchen'] }],
      note: 'clan moot and grub-wine feast marquee lit by hanging paper-and-chitin lanterns' },
    { key: 'hut-shaman', name: 'Shaman\'s ash-seer sanctuary', culture: 'ashnomad', wealth: 0.76, types: ['religious'], residence: false, lot: [9.0, 10.0],
      rooms: [{ id: 'shrine', kind: 'shrine', poly: SH.circle(3.6, 12), y: 0.05, h: 3.5,
        doors: [{ at: [0, R3(3.6 * Math.cos(Math.PI / 12))], w: 1.3, swing: 'none' }] }],
      note: 'incense-filled divination dome hung with gilt mandibles, ancestor poles and triskele banners' },
    { key: 'tent-smithy', name: 'Ash-plain black-iron smithy tent', culture: 'ashnomad', wealth: 0.5, types: ['industry', 'shop'], residence: false, lot: [11.0, 10.0],
      bodies: [{ id: 'smithy', poly: rect(9.2, 8.2), y: 0.05, levels: [{ h: 3.3 }], wall: 0.2, roof: 'gable', pitch: 0.4, windows: false,
        doors: [{ at: [0, 4.1], w: 1.8, swing: 'none' }], program: ['smithy'] }],
      note: 'rolled-skirt smithy awning with charcoal forge, basalt-set anvil and chitin-hafted spear racks' },
    { key: 'tent-chitinworker', name: 'Chitin and hide worker\'s tent', culture: 'ashnomad', wealth: 0.52, types: ['industry', 'shop'], residence: false, lot: [13.0, 11.0],
      bodies: [{ id: 'chitin-shop', poly: rect(11.0, 9.0), y: 0.05, levels: [{ h: 3.2 }], wall: 0.18, roof: 'gable', pitch: 0.4, windows: false,
        doors: [{ at: [0, 4.5], w: 1.8, swing: 'none' }], program: ['workshop', 'shop'] }],
      note: 'carapace-shaping, bow-lathe and hide-tanning workshop producing beetle saddles and lamellar scutes' },
    { key: 'tent-supply', name: 'Clan supply and grub-wine store tent', culture: 'ashnomad', wealth: 0.5, types: ['market', 'shop'], residence: false, lot: [14.0, 10.5],
      bodies: [{ id: 'supply', poly: rect(12.0, 8.8), y: 0.05, levels: [{ h: 3.3 }], wall: 0.18, roof: 'gable', pitch: 0.42, windows: false,
        doors: [{ at: [0, 4.4], w: 1.8, swing: 'none' }], program: ['shop', 'store'] }],
      note: 'quartermaster and barter tent stacked with chitin chests, grub-wine jars and smoked runner meat' },

    /* ==================== PICKET & TETHER GEAR ==================== */
    { key: 'tether-post', name: 'Beetle tying post', culture: 'ashnomad', types: ['infrastructure'], lot: [1.0, 1.0],
      skip: 'carved chitin-and-timber mount tethering post: outdoor camp fixture' },
    { key: 'beetle-line', name: 'Staghorn-beetle picket line', culture: 'ashnomad', types: ['farm', 'infrastructure'], lot: [14.0, 8.0],
      skip: 'open-air staghorn-beetle and millipede picket line with fodder troughs: unroofed yard' }
  ] });
})(KratorInteriors);

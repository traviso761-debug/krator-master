// ================================================================= EASTERN HIGHLANDS — world config
// [G data] Settings read by core/world (87-world-places.js, 90-world-camera.js, 98-world-start.js) for openworld/ehighlands.
var WORLD_CONFIG = (function(){
const M = WORLD_DATA.meta, SITES = M.sites || [];
const byName = n => SITES.find(s => s.name === n) || {x: 0, z: 0, name: n};
const guari = byName('Guari'), viejo = byName('Tiguantin Viejo'), qoripata = byName('Qoripata'),
  umapampa = byName('Umapampa'), kallpa = byName('Kallpamarca'), chaki = byName('Chakipunku'),
  airuna = byName('Airuna'), samar = byName('Samarfera'), nurz = byName('Nurzkeita'),
  uintar = byName('Uintarfera'), furtxa = byName('Furtxa');
const views = [
  {label: 'Overview: Eastern Highlands plateau (140 km)', pos: [20000, 140000, 120000], look: [20000, 0, 80000]},
  {label: 'Guari plateau bench & silver-assay citadel', view: [guari.x - 1400, guari.z + 1200, 420, .62, -.24]},
  {label: 'Qoripata Toll Bridge & silver gorge', view: [qoripata.x - 1200, qoripata.z + 1100, 380, .58, -.22]},
  {label: 'Tiguantin Viejo cloud-forest saddle', view: [viejo.x - 1300, viejo.z + 1200, 360, .60, -.24]},
  {label: 'Umapampa seven-monolith lunar circle', view: [umapampa.x - 1500, umapampa.z + 1300, 400, .55, -.22]},
  {label: 'Kallpamarca quarry terrace', view: [kallpa.x - 1200, kallpa.z + 1100, 340, .55, -.22]},
  {label: 'Chakipunku eastern rim pass gate', view: [chaki.x - 1400, chaki.z + 1200, 400, .60, -.24]},
  {label: 'Airuna Hill Talei forge terrace', view: [airuna.x - 1400, airuna.z + 1200, 400, .58, -.24]},
  {label: 'Furtxa bloomery & Tumak plateau', view: [furtxa.x - 1300, furtxa.z + 1100, 360, .55, -.24]},
  {label: 'Samarfera alpine pasture & LEY-1 drove gate', view: [samar.x - 1200, samar.z + 1100, 340, .55, -.22]},
  {label: 'Nurzkeita high-pass checkpoint', view: [nurz.x - 1200, nurz.z + 1100, 340, .55, -.22]},
  {label: 'Uintarfera windward salt-pan lee', view: [uintar.x - 1200, uintar.z + 1100, 340, .55, -.22]}
];
return {
  built: {
    'Guari': 'settlements/guari (Guari Confederation capital)',
    'Tiguantin Viejo': 'settlements/tiguantin-viejo (Archive Monastery & cloud saddle)',
    'Qoripata': 'settlements/qoripata (Toll Bridge & smelter terrace)',
    'Umapampa': 'settlements/umapampa (7-monolith lunar circle & dye-works)',
    'Kallpamarca': 'settlements/kallpamarca (quarry & wool depot)',
    'Chakipunku': 'settlements/chakipunku (eastern rim checkpoint)',
    'Airuna': 'settlements/airuna (Hill Talei forge capital)',
    'Furtxa': 'settlements/furtxa (peat & iron bloomery village)',
    'Samarfera': 'settlements/samarfera (llareta/pasture village)',
    'Nurzkeita': 'settlements/nurzkeita (mid-plateau pass outpost)',
    'Uintarfera': 'settlements/uintarfera (southern salt-flat village)'
  },
  goOrder: ['Guari', 'Qoripata', 'Tiguantin Viejo', 'Umapampa', 'Kallpamarca', 'Chakipunku', 'Airuna', 'Nurzkeita', 'Samarfera', 'Furtxa', 'Uintarfera'],
  goViews: views,
  start: {view: [guari.x - 1400, guari.z + 1200, 420, .62, -.24], look: [guari.x, guari.z, 30]}
};
})();

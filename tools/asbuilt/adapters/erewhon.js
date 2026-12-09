// asbuilt-query: ?interiors=1
// asbuilt-init: xanadu
// asbuilt-keep: ^xa_cit_|^xa_pleasure_dome
// asbuilt-base: xanadu
// tools/asbuilt/adapters/erewhon.js: Erewhon's citadel (settlements/xanadu, dist/erewhon.html): the citadel's own hollow buildings
// (xa_cit_*: kits/xanadu 78n, planned by kits/interiors/sets/xanadu-citadel.js) and the Pleasure Dome of the Bay
// (xa_pleasure_dome: 78c/78d). The interiors are on only with ?interiors=1 (89y-xa-interiors.js); the rest of the city's
// 1,700 furnished buildings are not kept (asbuilt-keep). The citadel's walls are in 'chunk:landmark'.
window.ASBUILT_XA={name:'Erewhon: the citadel and the Pleasure Dome of the Bay',
 unitName:u=>({pleasure_dome:'The Pleasure Dome of the Bay',palace:'The Sultan\'s Palace',vizier:'The Grand Vizier\'s house',temple:'The Court Temple',
  barracks:'The guard\'s barracks',mines:'The Master of Mines\' house',treasurer:'The Treasurer\'s house',chancellor:'The Chancellor\'s house',
  envoys:'The envoys\' house',kitchens:'The palace kitchens'})[u]||u};

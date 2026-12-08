// asbuilt-query: ?interiors=1
// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/highlands.js: the Highlands kit (kits/highlands, dist/highlands.html): its fortress, hall and the other
// buildings with interiors, planned and furnished at their placements by core/furnish (src/89y-hl-furnish.js: HLF.interior,
// which calls KratorInteriors.sets.furnish with the prefix 'hl.<n>.': kept by xanadu.init.js in world metres). Interiors are
// off by default (89y: as the roofs), so the page opens with ?interiors=1; the first run without it found no rooms. The walls
// are every mesh but furniture, door leaves, glow cards and the ground (the base's generic classify).
window.ASBUILT_XA={name:'The Highlands kit',classify:'generic'};

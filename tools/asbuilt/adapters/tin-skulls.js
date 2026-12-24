// asbuilt-query: ?interiors=1&t=4
// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/tin-skulls.js: the Tin-Skulls kit's sheet (kits/tin-skulls/dist/tin-skulls.html; PLAN.md step T4). Every
// shanty's rooms are TSMOD.interior's item (a rectangular room a cell, its door to the street); the HQ segment's twenty bay rooms,
// the Oil Chapel's round room, the cage cells and the Declaration Post's room are TSFIX.item's (88q). Planned and furnished by
// core/engine's 91i-interiors.js through core/furnish (xanadu.init.js keeps each set in world metres). The walls are the drawer's
// merged meshes (classify generic). The shattered shanties and the wreck's other pieces have no item (skip), so no rooms.
window.ASBUILT_XA={name:'Tin-Skulls',classify:'generic'};

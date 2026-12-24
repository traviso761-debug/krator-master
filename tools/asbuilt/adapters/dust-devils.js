// asbuilt-query: ?interiors=1&t=4
// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/dust-devils.js: the Dust-Devils kit's sheet (kits/dust-devils/dist/dust-devils.html; PLAN.md step DD4). The
// pieces with rooms (the wickiup, the black tent, the shelter, the captives lodge's cells, the trade jacal) give DDVFIX.item's rooms,
// planned and furnished by core/engine's 91i-interiors.js through core/furnish's interior(), which goes through
// KratorInteriors.sets.furnish, so xanadu.init.js keeps each set in world metres. The walls are the drawer's merged meshes (classify
// generic). The open pieces, the shattered ones and the two HQ camps have no item (skip), so no rooms. Taken from archmen.js.
window.ASBUILT_XA={name:'Dust-Devils',classify:'generic'};

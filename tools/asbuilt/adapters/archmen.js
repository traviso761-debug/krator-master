// asbuilt-query: ?interiors=1&t=4
// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/archmen.js: the Archmen kit's sheet (kits/archmen/dist/archmen.html; PLAN.md step A2). Every house's
// rooms are AMMOD.interior's item (a round room a hut, an oval na on its platform), planned and furnished by core/engine's
// 91i-interiors.js through core/furnish's interior(), which goes through KratorInteriors.sets.furnish, so xanadu.init.js keeps
// each set in world metres. The walls are the drawer's merged meshes (classify generic: every mesh but furniture, door leaves
// and the ground). The abandoned houses have no item (skip), so no rooms.
window.ASBUILT_XA={name:'Archmen',classify:'generic'};

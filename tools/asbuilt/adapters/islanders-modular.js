// asbuilt-query: ?interiors=1&t=4
// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/islanders-modular.js: the Islanders' modular houses (kits/islanders/dist/islanders-modular.html; ISMOD,
// kits/islanders/PLAN-MODULAR-HOUSES.md step I2). Every house's rooms are ISMOD.interior's item (one room a hut, a row of family
// rooms a longhut or a rumah's bays, a front room and back room an uma), planned and furnished by core/engine's 91i-interiors.js
// through core/furnish, so xanadu.init.js keeps each set in world metres. The walls are the drawer's merged meshes (classify
// generic). The abandoned houses have no item (skip), so no rooms.
window.ASBUILT_XA={name:'Islanders modular',classify:'generic'};

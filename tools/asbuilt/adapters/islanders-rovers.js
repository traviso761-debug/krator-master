// asbuilt-query: ?interiors=1&t=4
// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/islanders-rovers.js: Tei Lete's rover houses (kits/islanders/dist/islanders-rovers.html; KRMOD over ISMOD,
// kits/islanders/PLAN-SEA-ROVERS.md step K3), read as the modular page's are. Every house's rooms are ISMOD.interior's item (one room a hut, a row of family
// rooms a longhut or a rumah's bays, a front room and back room an uma), planned and furnished by core/engine's 91i-interiors.js
// through core/furnish, so xanadu.init.js keeps each set in world metres. The walls are the drawer's merged meshes (classify
// generic). The abandoned houses have no item (skip), so no rooms.
window.ASBUILT_XA={name:'Islanders rovers (PF-02)',classify:'generic'};

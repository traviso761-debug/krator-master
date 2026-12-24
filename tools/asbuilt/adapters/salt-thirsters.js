// asbuilt-query: ?interiors=1&t=4
// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/salt-thirsters.js: the Salt-Thirsters kit's sheet (kits/salt-thirsters/dist/salt-thirsters.html;
// PLAN.md steps S2-S3). Every shack's rooms are STHMOD.interior's item (one rect room a cell), the court's is STHFIX.item's
// (one hall across the barrel between its two partitions), planned and furnished by core/engine's 91i-interiors.js through
// core/furnish's interior(), which goes through KratorInteriors.sets.furnish, so xanadu.init.js keeps each set in world
// metres. The walls are the drawer's merged meshes (classify generic). The failing shacks have no item (skip), so no rooms.
window.ASBUILT_XA={name:'Salt-Thirsters',classify:'generic'};

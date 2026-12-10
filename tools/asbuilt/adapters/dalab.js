// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/dalab.js: the Dalab set (settlements/dalab, dist/dalab-set.html). Its hollow buildings are planned and
// furnished at their placements by core/furnish (targets/set/89y-dalab-interiors.js: DAF.interior, which calls
// KratorInteriors.sets.furnish: kept by xanadu.init.js in world metres, one set per placed building). Interiors are on by
// default (?interiors=0 turns them off). The walls are every mesh but furniture, door leaves, glow cards and the ground (the
// base's generic classify).
window.ASBUILT_XA={name:'The Dalab set',classify:'generic'};
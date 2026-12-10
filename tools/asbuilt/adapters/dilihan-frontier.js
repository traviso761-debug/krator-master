// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/dilihan-frontier.js: the Dilihan frontier homesteads of the north basin (kits/dilihan build.py
// --frontier, dist/dilihan-frontier.html; kits/dilihan/PLAN-FRONTIER.md). Every house is hollow (DLFPLAN's hollow walls, 88t),
// its storeys planned by 69e vnIxStructure and furnished room by room by 95i-iziz-interiors.js through KratorInteriors, which
// xanadu.init.js keeps. The page is a kit sheet, not Xanadu's chunk groups: the walls are every mesh but the furniture, the
// door leaves, the glow cards and the ground (the base's generic classify). Boatmurder's and the wreck camps' houses are
// solid (their rooms are records), so they make no unit.
window.ASBUILT_XA={name:'Dilihan frontier',classify:'generic',unitName:u=>u.replace(/^iziz\./,'').replace(/^dil_fr_/,'')};

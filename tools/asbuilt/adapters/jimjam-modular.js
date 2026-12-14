// asbuilt-init: xanadu
// asbuilt-base: xanadu
// tools/asbuilt/adapters/jimjam-modular.js: Jimjam's modular houses (settlements/jimjam `tools/build.py settlements/jimjam
// --modular`, dist/jimjam-modular.html; PLAN-MODULAR-HOUSES.md J2). Every house is hollow (88r: the Vernacular's vnBody walls cut
// by its vnDoor and vnWin), its storeys planned by 69e vnIxStructure from JJMOD's interior item and furnished room by room by
// 95i-iziz-interiors.js through KratorInteriors, which xanadu.init.js keeps. The page is a kit sheet, not Xanadu's chunk groups:
// the walls are every mesh but the furniture, the door leaves, the glow cards and the ground (the base's generic classify).
window.ASBUILT_XA={name:'Jimjam modular',classify:'generic',unitName:u=>u.replace(/^jimjam-mod\./,'').replace(/^jj_mod_/,'')};

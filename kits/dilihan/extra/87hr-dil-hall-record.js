/* ================================================================= DILIHAN: the Order's chapterhouse, the record (DLHALL)
   [G data]: plain records; no three.js, no DOM. Step C2 of core/hall/PLAN-CHAPTERHOUSES.md (HM-13b; the owner, 2026-12-07:
   "work on other chapters"). Dilihan's SPEC on core/hall (KHALL.spec), as the Iziz Vernacular's is (kits/iziz-vernacular/
   extra/87hr): core/hall says what the chapter holds and sets it out in the Order's common form; this says whose it is here,
   the Order's colour, and which of the catalog's Iziz pieces stand in its rooms (Dilihan's furniture is Iziz's; the rest are
   the drawer's stand-ins). Dilihan has no guild halls or mercenary halls of its own on record: only the chapter.
     DLHALL.hall({node, monks, lay, rank, seed, id})
     DLHALL.validate(H), .edit(H, delta), .signature(H), .text(H), .layout(H), .layoutFaults(H, L), .lights(H, L), .lightFaults(H, Li, L) */
const DLHALL=(typeof KHALL!=='undefined'?KHALL:require('../../../core/hall/index.js')).spec({name:'DLHALL',kitId:'dilihan-hall',idPrefix:'dlhall-',idHead:'dil.',culture:'dilihan',reuse:false,
 parts:{'gate.arch':{name:'parabolic arch in oxblood brick'},'crown.roof':{name:'terracotta hood over the gate'},'band.rich':{name:'cream lime stringcourse with an orange fascia'},'band.paint':{name:'limewashed band'},'win.wide':{name:'jalousie-shuttered window under a sun hood'}},
 emblem:{order:0x2a56a8},
 /* the catalog's Iziz pieces a room holds (kits/catalog/krator-master-furniture-iziz.js: their own footprints) */
 pieces:{strongbox:{key:'iziz_vassal_strongbox',w:1.12,d:.62},desk:{key:'iziz_common_console',w:1.4,d:.7}}});
if(typeof module!=='undefined')module.exports=DLHALL;

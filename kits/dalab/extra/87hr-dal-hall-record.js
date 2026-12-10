/* ================================================================= DALAB: the Order's chapterhouse, the record (DAHALL)
   [G data]: plain records; no three.js, no DOM. Step C2 of core/hall/PLAN-CHAPTERHOUSES.md (HM-17, the regional chapter; the
   owner, 2026-12-07: "work on other chapters"). Dalab's SPEC on core/hall (KHALL.spec): core/hall says what the chapter holds
   and sets it out in the Order's common form; this says whose it is here, the Order's colour, and which catalog pieces stand
   in its rooms: Dalab's oak trestle table for a desk (not its chest: the red band marks what is holy, and the Order is a
   guest), the Iziz strongbox the Order carries. The rest are the drawer's stand-ins.
   The kit's old chapterhouse (dalab_chapterhouse, the port of Iziz's drifted copy) stays until C5 replaces it in the town.
     DAHALL.hall({node, monks, lay, rank, seed, id})
     DAHALL.validate(H), .edit(H, delta), .signature(H), .text(H), .layout(H), .layoutFaults(H, L), .lights(H, L), .lightFaults(H, Li, L) */
const DAHALL=(typeof KHALL!=='undefined'?KHALL:require('../../../core/hall/index.js')).spec({name:'DAHALL',kitId:'dalab-hall',idPrefix:'dahall-',idHead:'dal.',culture:'dalab',reuse:false,
 parts:{'gate.arch':{name:'parabolic arch between andesite pylons'},'crown.roof':{name:'shingle hood over the gate'},'band.rich':{name:'andesite cornice with a relief course'},'band.paint':{name:'cream render band'},'win.wide':{name:'glazed window in an andesite surround'}},
 emblem:{order:0x2a56a8},
 pieces:{strongbox:{key:'iziz_vassal_strongbox',w:1.12,d:.62},desk:{key:'dalab_common_table',w:1.8,d:.8}}});
if(typeof module!=='undefined')module.exports=DAHALL;

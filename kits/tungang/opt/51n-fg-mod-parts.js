// prefix: fg
/* ================================================================= FELLGANGS: modular houses, the parts (PLAN-MODULAR-HOUSES.md)
   [draw]. FGMOD_DRAW[part](c) wraps kits/tungang's existing helpers (fgDoor, fgPatch, fgSpike, fgHood, fgOutshot, fgBeehive,
   fgLean, fgContainer, fgCab, fgPorch, fgSign, fgMark) plus the new parts (hideCurtain, parchment, fanBlade, peat, hideAwn,
   plateHood, lobeliaCan, copper roof). Never draws dark panels (SV_OPEN.cards stays 0). */
const FGMOD_DRAW={};
(function(){
 'use strict';
 /* doors: real KDOOR leaves (hideCurtain as cloth leaf, never a dark panel) */
 FGMOD_DRAW.hideCurtain=c=>fgDoor(c.x,c.z,c.ry,c.w||.95,c.h||1.8,c.C,{mat:'hide'});
 FGMOD_DRAW.rustPlate=c=>fgDoor(c.x,c.z,c.ry,c.w||1.0,c.h||1.85,c.C,{mat:'rust'});
 FGMOD_DRAW.whitePlate=c=>fgDoor(c.x,c.z,c.ry,c.w||1.0,c.h||1.9,c.C,{mat:'plate'});
 FGMOD_DRAW.plankDoor=c=>fgDoor(c.x,c.z,c.ry,c.w||1.0,c.h||1.9,c.C,{mat:'wood'});
 FGMOD_DRAW.doublePlate=c=>fgDoor(c.x,c.z,c.ry,c.w||1.45,c.h||1.9,c.C,{mat:'plate',dbl:true});

 /* windows: parchment pane, visor slit, plate shutter, salvage glass */
 FGMOD_DRAW.winNone=()=>{};
 FGMOD_DRAW.parchment=c=>{if(typeof svPane==='function')svPane(c.x,c.y,c.z,c.ry,.55,.65,'frosted',0xdccca4);};
 FGMOD_DRAW.visorSlit=c=>{if(typeof svPane==='function')svPane(c.x,c.y,c.z,c.ry,.45,.32,'glass',0x8ab8c8);};
 FGMOD_DRAW.plateShutter=c=>{box('plate',c.x,c.y,c.z,.62,.68,.08,fgCol('plate',c.C));};
 FGMOD_DRAW.salvageGlass=c=>{if(typeof svPane==='function')svPane(c.x,c.y,c.z,c.ry,.85,.8,'glass',0xaad4e6);};

 /* ridge tops */
 FGMOD_DRAW.hood=c=>{if(typeof fgHood==='function')fgHood(c.x,c.y-.2,c.y+.45,c.C);};
 FGMOD_DRAW.louvre=c=>{box('wood',c.x,c.y,c.z,1.1,.35,.55,fgCol('wood',c.C));};
 FGMOD_DRAW.stack=c=>{box('stone',c.x,c.y-.4,c.z,.65,1.2,.65,fgCol('stone',c.C));};
 FGMOD_DRAW.spiked=c=>{if(typeof fgSpike==='function')fgSpike([c.x,c.y,c.z],[0,1,0],.85);};
 FGMOD_DRAW.fanBlade=c=>{box('plate',c.x,c.y,c.z,1.8,.08,.45,fgCol('plate',c.C));};
 FGMOD_DRAW.skull=c=>{box('skull',c.x,c.y,c.z,.55,.45,.45,fgCol('skull',c.C));};

 /* end additions */
 FGMOD_DRAW.addNone=()=>{};
 FGMOD_DRAW.outshot=c=>{if(typeof fgOutshot==='function')fgOutshot(c.S,c.C,c.end);};
 FGMOD_DRAW.beehive=c=>{if(typeof fgBeehive==='function')fgBeehive(c.S,c.C,c.end);};
 FGMOD_DRAW.lean=c=>{if(typeof fgLean==='function')fgLean(c.S,c.C,c.end);};
 FGMOD_DRAW.container=c=>{if(typeof fgContainer==='function')fgContainer(c.S,c.C,c.end);};
 FGMOD_DRAW.peat=c=>{box('stoneD',c.x,0,c.z,1.2,.85,.7,fgCol('stone',c.C));};

 /* fronts */
 FGMOD_DRAW.frontNone=()=>{};
 FGMOD_DRAW.cab=c=>{if(typeof fgCab==='function')fgCab(0,c.S.hd,c.C);};
 FGMOD_DRAW.porch=c=>{if(typeof fgPorch==='function')fgPorch(Math.min(3.2,c.S.hw*.9),1.4,c.S.wh,c.S.hd,c.C,'green');};
 FGMOD_DRAW.hideAwn=c=>{box('hide',c.x,c.y,c.z,1.8,.06,1.0,fgCol('hide',c.C));};
 FGMOD_DRAW.plateHood=c=>{box('plate',c.x,c.y,c.z,1.5,.06,.75,fgCol('plate',c.C));};

 /* dress (non-literate: painted clan marks & tally boards via fgMark, never English text) */
 FGMOD_DRAW.slogan=c=>{if(typeof fgMark==='function'){
   box('plate',c.x,c.y,c.z,.95,.46,.04,fgCol('plate',c.C));
   fgMark((c.H.seed|0)%18,c.x-.22,c.y,c.z+.03,0,.32);
   fgMark(((c.H.seed|0)+7)%18,c.x+.22,c.y,c.z+.03,0,.32);}};
 FGMOD_DRAW.mark=c=>{if(typeof fgMark==='function')fgMark((c.H.seed|0)%18,c.x,c.y,c.z,0,.55);};
 FGMOD_DRAW.ropeCoil=c=>{box('rope',c.x,c.y,c.z,.35,.35,.15,fgCol('rope',c.C));};
 FGMOD_DRAW.lobeliaCan=c=>{box('tin',c.x,0,c.z,.28,.38,.28,fgCol('tin',c.C));};
 FGMOD_DRAW.rustPatch=c=>{if(typeof fgPatch==='function')fgPatch(c.x,c.y,c.z,.9,.7,0,c.C,'rust');};
 FGMOD_DRAW.copperPatch=c=>{if(typeof fgPatch==='function')fgPatch(c.x,c.y,c.z,.9,.7,0,c.C,'rust');};
 FGMOD_DRAW.trophy=c=>{box('skull',c.x,c.y,c.z,.4,.4,.35,fgCol('skull',c.C));};
})();

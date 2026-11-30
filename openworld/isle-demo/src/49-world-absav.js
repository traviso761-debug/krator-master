// ================================================================= ISLE DEMO — the abyssal savannah on the NE rim
// [G data] The 5.1 model's overlays (taken 2026-11-29, the owner: "Take the new overlays") put the NE rim (kit
// abyssal-savannah) on the mainland east of the north-east isles. core/world's flora (85-world-flora.js) reads a kit as
// {SPECIES, PASSES: [{sp, cell, accept(Z, x, z), opt}], zones, make, grow}, one entry per registry, as openworld/
// pinnacle/src/49-world-absav.js presents the savannah kit (biomes/abyssal-savannah/src/55: ABSAV.PASSES, `k` a species of
// its own, `ea` one of the eastern abyss's it borrows, `scale(Z)` the borrow's size). Here the Ring Sea isles kit already
// borrows from the eastern abyss (RINGISLES.world().eastabyss), and a kit name is one registry (core/world 84 keys the
// nursery by it), so the two borrowers share one entry:
//   ISLE_ABSAV.absav       the savannah's own trees, the passes that name them, its zones, ABSAV.make / grow
//   ISLE_ABSAV.eastabyss   the isles kit's eastabyss entry as it was (its species and passes first, so their indices and
//                          seeds are unchanged), then the savannah's borrowed species and passes; the zones are the isles
//                          kit's, with the savannah's as Z._s (read only by its passes)
// The weights (WORLD.kitW): the savannah takes the NE rim's overlay weight s (core/world 41, kept as WORLD.kitWOverlay by
// 43-world-isles.js); the isles kit and its other lenders take 1 - s; the shared eastabyss entry takes 1, each of its passes
// multiplied by its own kit's share. The savannah lays no floor of its own here (floor null, as on pinnacle).
var ISLE_ABSAV=(function(){'use strict';
const RE=RINGISLES.world().eastabyss,EA=EASTABYSS,NR=RE.SPECIES.length;
const SAV=WORLD_KITS.findIndex(k=>k.name==='abyssal-savannah'),EAX=WORLD_KITS.findIndex(k=>k.name==='eastabyss');
const sw=(x,z)=>WORLD.kitWOverlay(SAV,x,z);
const own=[],borrowed=[],EASP=[],EAI=[];
ABSAV.PASSES.forEach(P=>{const opt={pad:P.pad==null?3:P.pad,patch:P.patch,patchScale:P.patchScale};
 if(P.ea!=null){let i=EAI.indexOf(P.ea);if(i<0){i=EAI.length;EAI.push(P.ea);EASP.push(EA.SPECIES[P.ea]);}
  borrowed.push({sp:NR+i,cell:P.cell,accept:(Z,x,z)=>P.accept(Z._s,x,z)*sw(x,z),opt:Object.assign(opt,{size:(T,Z)=>{T.H*=P.scale(Z._s);}})});}
 else own.push({sp:P.k,cell:P.cell,accept:(Z,x,z)=>P.accept(Z,x,z),opt});});
const absav={name:'abyssal-savannah',SPECIES:ABSAV.SPECIES,PASSES:own,zones:ABSAV.zones,make:ABSAV.make,grow:ABSAV.grow};
const isleP=RE.PASSES.map(P=>Object.assign({},P,{accept:(Z,x,z)=>P.accept(Z,x,z)*(1-sw(x,z))}));
const zones=(x,z)=>{const Z=Object.assign({},RE.zones(x,z));let S=null;
 Object.defineProperty(Z,'_s',{get:()=>S||(S=Object.assign({},ABSAV.zones(x,z)))});return Z;};
const eastabyss={name:'eastabyss',SPECIES:RE.SPECIES.concat(EASP),PASSES:isleP.concat(borrowed),zones,
 make:(sp,x,y,z,sap)=>{if(sp<NR)return RE.make(sp,x,y,z,sap);const T=EA.make(EAI[sp-NR],x,y,z);T._ea=EAI[sp-NR];return T;},
 grow:(T,lv)=>{if(T._ea==null)return RE.grow(T,lv);const sp=T.sp;T.sp=T._ea;try{return EA.grow(T,lv);}finally{T.sp=sp;}}};
WORLD.kitW=(k,x,z)=>{if(k===EAX)return 1;const s=sw(x,z);return k===SAV?s:1-s;};
return{absav,eastabyss,EAI,SAV};})();

// TARGET: modular — the three modular-house defs at all their variants, a row a wealth (laid out by xaLayout in 90-scene.js)
const TITLE='Xanadu Modular Houses';
const XA_VARIANTS=true;
const XA_SKIP=/^(?!xa_mod_)/;   // every def but the modular houses
/* the town's options (PLAN-MODULAR-CITIES.md MC1-MC2), a row each after the menus: the context frames and a trade's yard, as a
   town hands them to the def (VERN.place's o: frame, trade, small); v from 100 so their views and stats keep their own names */
const XA_EXTRA=[['xa_mod_poor','Modular context - hut',{frame:'hut'}],['xa_mod_poor','Modular context - fisher on the ghat',{frame:'ghat',trade:'fisher'}],
 ['xa_mod_poor','Modular context - small lot, farmer',{small:true,trade:'farmer'}],['xa_mod_middle','Modular context - terrace',{frame:'terrace'}],
 ['xa_mod_middle','Modular context - arcade',{frame:'arcade'}],['xa_mod_middle','Modular context - row end, dyer',{frame:'rowend',trade:'dyer'}],
 ['xa_mod_rich','Modular context - terrace, potter',{frame:'terrace',trade:'potter'}]]
 .map((e,i)=>({key:e[0],x:0,ry:0,depth:{xa_mod_poor:12,xa_mod_middle:16,xa_mod_rich:22}[e[0]],family:e[1],o:Object.assign({v:100+i},e[2])}));
const SITES=[];

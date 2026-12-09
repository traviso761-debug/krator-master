/* ================================================================= YUNI FRONTIER: the four new material families (kits/yuni/PLAN-FRONTIER.md section 4)
   [draw]. basalt (rubble walls, slabs), rammed (rammed loess), turf (sod roofs), felt (felt and hide), added to the
   Yuni engine's FAMMAT and PAL before 47-texture.js fills the maps. Until the families move into both forks'
   05-palette.js and materials.json (the next all-builds rebuild, TODO.md), each draws on the procedural map of the family
   it is nearest (`proc`: rock, adobe, thatch, cloth), so the page needs no new texture pack. Only the frontier sheet
   (build.py --frontier) loads this file. */
(function(){
 'use strict';
 if(typeof FAMMAT==='undefined'||typeof PAL==='undefined')return;
 const fam=(k,o)=>{if(!FAMMAT[k])FAMMAT[k]=o;};
 fam('basalt',{tex:null,scale:[3.0,3.0],proc:'rock'});      /* rock.basalt.vesicular */
 fam('rammed',{tex:null,scale:[3.0,3.0],proc:'adobe'});     /* earth.rammed */
 fam('turf',  {tex:null,scale:[2.5,2.5],proc:'thatch'});    /* roof.turf */
 fam('felt',  {tex:null,scale:[2.0,2.0],proc:'cloth'});     /* cloth.felt.boiled */
 const pal=(k,v)=>{if(!PAL[k])PAL[k]=v;};
 pal('basalt',[0x45423e,0x3b3936,0x504c47,0x34322f]);       /* dark vesicular basalt */
 pal('basaltRust',[0x6a4a38,0x5e4232]);                     /* oxidised basalt */
 pal('rammed',[0xb59a72,0xa88c66,0xc0a67e,0x9c8260]);       /* buff loess, coursed */
 pal('turf',[0x5e6a3a,0x6a7442,0x525e34,0x77784a]);         /* steppe sod */
 pal('turfDry',[0x8a8250,0x7c7448]);
 pal('felt',[0x8a7a62,0x9a8a70,0x7a6a56,0xa8987c]);         /* undyed felt */
 pal('hide',[0x9a7650,0x8a6644,0xa8845c]);
 pal('gut',[0xd8c8a0,0xe0d2ae]);                            /* gut membrane panes */
 pal('dung',[0x5a4632,0x4e3c2a,0x66503a]);
 pal('tuffStone',[0xb8a07e,0xc4ad8a,0xa89272]);             /* Caelum tuff */
})();

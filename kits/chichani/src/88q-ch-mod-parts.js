/* ================================================================= CHICHANI: socketed modular part drawers & cross-kit grafts (88q)
   [draw]. Built on src/40-ch-kit.js:
     - CHICMOD_DRAW[partId](c): callable 3D drawer for every entry in CHICMOD.PARTS;
     - chModPortalDraw, chModWindowSpec, chModFriezeDraw, chModCrestDraw, chModYardDraw;
     - chDrawGrafts(H, ctx): 3D cross-kit accent drawer for PRESET_POLICIES.shim_old_capital ('voth' donor parts:
       voth:canton_frame_canopy, voth:ash_diamond_crest, voth:capped_pylon_finial, voth:velothi_yard_shrine, plus fallbacks). */

const CHICMOD_DRAW={};
(function(){
 'use strict';

 /* Masonry dressers */
 CHICMOD_DRAW.battered_tuff=c=>{
  svNoWalk(()=>box('tuff',c.x||0,(c.y||0)+.08,c.z||0,(c.w||6)+.04,.18,(c.d||6)+.04,P('tuff')));
 };
 CHICMOD_DRAW.moss_basalt=c=>{
  svNoWalk(()=>box('basalt',c.x||0,(c.y||0)+.08,c.z||0,(c.w||6)+.04,.20,(c.d||6)+.04,P('basaltWet')));
 };
 CHICMOD_DRAW.ashlar_travertine=c=>{
  svNoWalk(()=>{
   const y=c.y||0,w=c.w||6,d=c.d||6,h=c.h||3.2;
   box('travertine',c.x||0,y+h*.48,c.z||0,w+.06,.14,d+.06,P('travertine'));
  });
 };
 CHICMOD_DRAW.sandstone_carved=c=>{
  svNoWalk(()=>{
   const y=c.y||0,w=c.w||8,d=c.d||8,h=c.h||4.2;
   box('jade',c.x||0,y+.42,c.z||0,w+.07,.16,d+.07,0xffffff);
   box('sandstone',c.x||0,y+h*.54,c.z||0,w+.06,.16,d+.06,P('sandstone'));
  });
 };

 /* Primary roof drawers (also callable standalone for part unit tests) */
 CHICMOD_DRAW.horned_reed_roof=c=>{
  chHornedRoof(c.w||7.6,c.d||7.6,c.y||3.2,c.rise||2.2,{mk:'thatch',hornLift:c.hornLift||.95});
 };
 CHICMOD_DRAW.corbel_tuff_parapet=c=>{
  const w=c.w||8.2,d=c.d||8.0,y=c.y||4.0,topH=c.topH||2.4;
  svNoWalk(()=>{
   W(c.x||0,0,c.z||0,0,()=>{
    box('tuff',0,y-.18,0,w-.2,.20,d-.2,P('tuff'));
    box('tuff',0,y,0,w+.10,.34,d+.10,P('tuffWarm'));
    /* Archaic stepped stone smoke-lantern & reed-sun standard */
    box('basalt',0,y+.34,0,2.2,.56,2.2,P('basalt'));
    box('tuff',0,y+.90,0,1.45,.58,1.45,P('tuff'));
    const rem=Math.max(.45,topH-1.48);
    cyl('bronze',0,y+1.48,0,.09,rem*.72,P('brassWorn'),8);
    ring('bronze',0,y+1.48+rem*.78,0,.28,.04,P('brassWorn'),0,PI*.5,0,14);
   });
  });
 };
 CHICMOD_DRAW.stepped_basalt_slab=c=>{
  const w=c.w||8.0,d=c.d||7.8,y=c.y||3.5,rise=c.rise||2.95;
  const steps=5,sh=(rise-.68)/steps;
  svNoWalk(()=>{
   W(c.x||0,0,c.z||0,0,()=>{
    for(let i=0;i<steps;i++){
     const f=1-i*.14;
     box('basalt',0,y+i*sh,0,w*f,sh+.03,d*f,i%2===0?P('basalt'):P('basaltWet'));
    }
    const topY=y+steps*sh;
    /* Carved horned basalt ridge shrinelet */
    box('basaltPol',0,topY,0,1.25,.38,1.25,P('basaltDark'));
    for(const sx of[-1,1]){
     beam('bronze',[sx*.24,topY+.34,0],[sx*.48,topY+.68,0],.06,P('brassWorn'),true,6,.025);
    }
   });
  });
 };

 CHICMOD_DRAW.chevron_drum_cone=c=>{
  const r=c.r||3.2,y=c.y||6.2,capH=c.capH||3.2;
  svNoWalk(()=>{
   W(c.x||0,y,c.z||0,0,()=>{
    cyl('basalt',0,-.12,0,r+.20,.14,P('basalt'),12);
    lathe('basalt',0,0,[[r+.18,0],[r*.76,capH*.42],[r*.34,capH*.78],[.12,capH*.92],[0,capH]],12,P('slate'),{});
   });
  });
 };
 CHICMOD_DRAW.stepped_kund_eave=c=>{
  const w=c.w||8,d=c.d||5.6,y=c.y||4.2;
  svNoWalk(()=>{
   W(c.x||0,0,c.z||0,0,()=>{
    for(let i=0;i<3;i++){
     box('basalt',0,y+i*.32,0,w*(1-i*.08),.34,d*(1-i*.10),P('basaltWet'));
    }
   });
  });
 };
 CHICMOD_DRAW.buttress_stone_vault=c=>{
  const w=c.w||9.8,d=c.d||11.4,y=c.y||4.4,rise=c.rise||4.2,ribs=c.ribs||5;
  const hw=w*.5,hd=d*.5;
  const archY=v=>y+rise*Math.pow(Math.max(0,Math.min(1,v)),.76);
  svNoWalk(()=>{
   W(c.x||0,0,c.z||0,0,()=>{
    /* Pointed stone barrel-vault + inner vault soffit (watertight overhangs & ceiling) */
    for(const s of[-1,1]){
     psurf('ashlar',(u,v)=>[s*hw*(1-v),archY(v),lerp(-hd-.24,hd+.24,u)],10,8,P('ashlar'),{flip:s>0});
     psurf('tuff',(u,v)=>[s*Math.max(.08,(hw-.08)*(1-v)),archY(v)-.07,lerp(-hd-.22,hd+.22,u)],10,8,P('tuff'),{flip:s<0});
     box('basalt',s*(hw-.12),y-.08,0,.28,.16,d+.12,P('basalt'));
    }
    beam('basalt',[0,y+rise+.04,-hd-.26],[0,y+rise+.04,hd+.26],.20,P('basaltDark'),false,0,.22);
    /* Exact-curve double-sided front & back pointed gable walls (0.000 m gap against v^0.76 vault!) */
    const gwHalf=Math.max(.4,hw-.10);
    for(const sz of[-1,1]){
     const gz=sz*(hd-.12);
     const gSurf=(u,t)=>{
      const xx=(u*2-1)*gwHalf;
      const vMatch=Math.max(0,Math.min(1,1-Math.abs(xx)/hw));
      const topY=archY(vMatch)-.03;
      return[xx,lerp(y-.06,topY,t),gz];
     };
     psurf('tuff',gSurf,14,4,P('tuff'),{flip:false});
     psurf('tuff',gSurf,14,4,P('tuff'),{flip:true});
     /* Curved gable-end stone bargeboard molding sealing outer eave overhang */
     for(const sx of[-1,1]){
      for(let s=0;s<6;s++){
       const v0=s/6,v1=(s+1)/6;
       beam('basalt',[sx*hw*(1-v0),archY(v0)-.02,sz*(hd+.16)],
        [sx*hw*(1-v1),archY(v1)-.02,sz*(hd+.16)],.18,P('basalt'),false,0,.24);
      }
     }
    }
    /* External stepped stone buttress-ribs curving cleanly ABOVE v^0.76 vault + jagged horn-fins along ridge */
    const nSeg=6;
    for(let i=0;i<ribs;i++){
     const zz=ribs<2?0:lerp(-hd+.65,hd-.65,i/(ribs-1));
     for(const sx of[-1,1]){
      box('basalt',sx*(hw+.32),0,zz,.44,y*.62,.58,P('basalt'));
      box('basalt',sx*(hw+.18),y*.62,zz,.38,y*.42,.50,P('basaltDark'));
      for(let s=0;s<nSeg;s++){
       const v0=s/nSeg,v1=(s+1)/nSeg;
       const p0=[sx*(hw*(1-v0)+.14*(1-v0*.65)),archY(v0)+.10,zz];
       const p1=[sx*(hw*(1-v1)+.14*(1-v1*.65)),archY(v1)+.10,zz];
       beam('basalt',p0,p1,.28,P('basalt'),false,0,.42);
      }
      /* Horned stone crest prongs at ridge */
      beam('ashlar',[sx*.16,y+rise-.04,zz],[sx*.68,y+rise+1.18,zz],.11,P('travertine'),false,0,.18);
     }
    }
   });
  });
 };
 CHICMOD_DRAW.shaded_terrace_deck=c=>{
  const w=c.w||4.8,d=c.d||4.6,y=c.y||4.2,h=c.pergH||2.45;
  svNoWalk(()=>{
   W(c.x||0,y,c.z||0,0,()=>{
    for(const sx of[-w*.42,w*.42])for(const sz of[-d*.40,d*.40]){
     cyl('beam',sx,0,sz,.085,h,P('woodDark'),8);
    }
    box('beam',0,h-.08,-d*.40,w,.10,.12,P('wood'));
    box('beam',0,h-.08,d*.40,w,.10,.12,P('wood'));
    withCloth(clothHang(.14,.05),()=>{
     psurf('kilim',(u,v)=>[lerp(-w*.46,w*.46,u),h+.02-.10*Math.sin(u*PI)*Math.sin(v*PI),lerp(-d*.44,d*.44,v)],6,6,0xffffff,{flip:true});
    });
   });
  });
 };

 CHICMOD_DRAW.scallop_verdigris_vault=c=>{
  chScallopVault(c.w||13.8,c.d||13.0,c.y||6.6,c.rise||5.8,{oculusR:c.oculusR||0});
 };
 CHICMOD_DRAW.mandapa_oculus_roof=c=>{
  const w=c.w||10.8,d=c.d||10.8,y=c.y||5.5,ocR=c.oculusR||2.15;
  const hole={x0:-ocR,x1:ocR,z0:-ocR,z1:ocR};
  W(c.x||0,0,c.z||0,0,()=>{
   svWell('basalt',0,y,0,w+.6,.34,d+.6,P('basalt'),hole,{walk:false});
   svWell('ashlar',0,y+.34,0,w+.15,.26,d+.15,P('ashlar'),hole,{walk:false});
   svNoWalk(()=>{
    ring('carved',0,y+.62,0,ocR+.18,.18,P('tuffWarm'),0,0,0,20);
   });
  });
 };
 CHICMOD_DRAW.rekha_amalaka_spire=c=>{
  chRekhaSpire(c.x||0,c.y||5.4,c.z||0,c.w||6.8,c.spireH||8.4,{});
 };
 CHICMOD_DRAW.lotus_belvedere_dome=c=>{
  const r=c.r||2.4,y=c.y||8.4,h=c.domeH||3.8;
  svNoWalk(()=>{
   W(c.x||0,y,c.z||0,0,()=>{
    cyl('sandstone',0,0,0,r,.95,P('sandstone'),14,r*.94);
    cyl('verdigris',0,.86,0,r+.14,.08,P('verdigris'),14);
    lathe('verdigris',0,0,[[r+.12,.92],[r*.88,.92+h*.34],[r*.46,.92+h*.68],[.12,.92+h*.86],[0,.92+h*.90]],14,P('verdigris'),{});
    cone('gilt',0,.92+h*.88,0,.14,h*.32,P('gilt'),10);
   });
  });
 };

 /* Entrance portal drawers */
 CHICMOD_DRAW.keyhole_basalt_collar=c=>{
  chKeyholePortal(c.x||0,c.y||0,c.z||0,c.ry||0,{
   doorW:c.dw||1.42,doorH:c.dh||2.35,collarMk:'basalt',lit:false,
   banner:c.H?c.H.slots.banner!=='banner_none':true,
   openOnly:!!c.openOnly,registerDoor:c.registerDoor!==false,name:c.name
  });
 };
 CHICMOD_DRAW.keyhole_bronze_collar=c=>{
  chKeyholePortal(c.x||0,c.y||0,c.z||0,c.ry||0,{
   doorW:c.dw||1.82,doorH:c.dh||2.88,collarMk:'bronze',lit:c.H?!!c.H.style.lit:true,
   banner:true,openOnly:!!c.openOnly,registerDoor:c.registerDoor!==false,name:c.name
  });
 };
 CHICMOD_DRAW.chaitya_timber_arch=c=>{
  chChaityaArch(c.x||0,c.y||0,c.z||0,c.ry||0,c.dw||1.35,c.dh||2.28,{
   mk:'tuff',leaf:!c.openOnly,registerDoor:c.registerDoor!==false,name:c.name
  });
 };
 CHICMOD_DRAW.cusped_deccan_arch=c=>{
  chCuspedArch(c.x||0,c.y||0,c.z||0,c.ry||0,c.dw||1.48,c.dh||2.45,{
   mk:'basalt',leaf:!c.openOnly,registerDoor:c.registerDoor!==false,name:c.name
  });
 };
 CHICMOD_DRAW.kala_makara_gate=c=>{
  chCuspedArch(c.x||0,c.y||0,c.z||0,c.ry||0,c.dw||1.85,c.dh||2.90,{
   mk:'sandstone',col:P('sandstone'),leaf:!c.openOnly,registerDoor:c.registerDoor!==false,name:c.name
  });
  svNoWalk(()=>{
   W(c.x||0,(c.y||0)+(c.dh||2.90)+.52,c.z||0,c.ry||0,()=>{
    box('carved',0,0,.10,1.45,.52,.28,P('sandstoneRed'));
    WX(0,.26,.25,0,PI*.5,0,()=>medallion('sun_medallion',0,0,0,.48,{round:true,seg:18}));
   });
  });
 };

 /* Frieze drawers */
 CHICMOD_DRAW.frieze_none=()=>{};
 CHICMOD_DRAW.blitrit_key_fret=c=>{
  chKeyFretWrap(c.w||8,c.d||8,c.y||2.6,c.fh||.62,{frontGapW:c.gapW||0,frontGapX:c.gapX||0});
 };
 CHICMOD_DRAW.chevron_brass_slate=c=>{
  const w=c.w||8,d=c.d||8,y=c.y||2.6,fh=c.fh||.44;
  svNoWalk(()=>{
   W(c.x||0,0,c.z||0,0,()=>{
    box('basalt',0,y,0,w+.08,fh,d+.08,P('slate'));
    box('bronze',0,y+fh-.06,0,w+.12,.06,d+.12,P('brassWorn'));
    box('bronze',0,y,0,w+.12,.06,d+.12,P('brassWorn'));
   });
  });
 };
 CHICMOD_DRAW.zigzag_sun_relief=c=>{
  const w=c.w||8,d=c.d||8,y=c.y||2.6,fh=c.fh||.46;
  svNoWalk(()=>{
   W(c.x||0,0,c.z||0,0,()=>{
    box('relief',0,y,0,w+.07,fh,d+.07,P('ochre'));
    box('crimson',0,y+fh*.35,0,w+.09,fh*.30,d+.09,P('crimson'));
   });
  });
 };

 /* Window drawers (for turret/gable accents & standalone slot tests) */
 CHICMOD_DRAW.slit_stone_vent=c=>{
  svNoWalk(()=>W(c.x||0,c.y||1.4,c.z||0,c.ry||0,()=>box('basalt',0,0,0,.38,.95,.12,P('basaltDark'))));
 };
 CHICMOD_DRAW.hoysala_jali_win=c=>{
  svNoWalk(()=>W(c.x||0,c.y||1.2,c.z||0,c.ry||0,()=>box('jali',0,0,0,.95,1.25,.08,P('travertine'))));
 };
 CHICMOD_DRAW.cusped_arch_win=c=>{
  chCuspedArch(c.x||0,c.y||1.2,c.z||0,c.ry||0,.92,1.32,{mk:'basalt',depth:.18});
 };
 CHICMOD_DRAW.radial_stained_oculus=c=>{
  chRadialOculus(c.x||0,c.y||4.5,c.z||0,c.ry||0,c.r||2.4,{semicircle:!!c.semicircle});
 };
 CHICMOD_DRAW.triple_belvedere_win=c=>{
  W(c.x||0,c.y||1.2,c.z||0,c.ry||0,()=>{
   for(const sx of[-.72,0,.72]){
    const h=sx===0?1.68:1.38;
    svPane(sx,0,0,0,.46,h,{kind:'stained',color:sx===0?0xd89e3a:0x3c8c96,solid:false});
    svNoWalk(()=>box('sandstone',sx,h,.02,.54,.14,.14,P('sandstone')));
   }
  });
 };

 /* Pillar drawers */
 CHICMOD_DRAW.pillar_none=()=>{};
 CHICMOD_DRAW.basalt_pier=c=>{
  svNoWalk(()=>W(c.x||0,c.y||0,c.z||0,0,()=>boxBevel('basalt',0,0,0,.42,c.h||2.8,.42,.04,P('basalt'))));
 };
 CHICMOD_DRAW.hoysala_turned_basalt=c=>{
  chHoysalaPillar(c.x||0,c.y||0,c.z||0,c.h||3.0,{mk:'basaltPol',r:c.r||.24});
 };
 CHICMOD_DRAW.hoysala_sandstone_ring=c=>{
  chHoysalaPillar(c.x||0,c.y||0,c.z||0,c.h||3.2,{mk:'sandstone',r:c.r||.25});
 };

 /* Banner drawers */
 CHICMOD_DRAW.banner_none=()=>{};
 CHICMOD_DRAW.clan_tristrip_banner=c=>{
  chClanTriBanner(c.x||0,c.y||2.4,c.z||0,c.ry||0,c.spanW||1.15,c.dropH||.88);
 };
 CHICMOD_DRAW.blitrit_sun_pennant=c=>{
  svNoWalk(()=>{
   W(c.x||0,c.y||0,c.z||0,c.ry||0,()=>{
    cyl('bronze',0,0,0,.04,2.2,P('brassWorn'),8);
    ring('gilt',0,2.28,0,.18,.025,P('gilt'),0,PI*.5,0,12);
    withCloth(clothHang(1.15,.08),()=>{
     box('blitrit',0,2.05-1.15,0,.46,1.15,.02,P('blitrit'));
    });
   });
  });
 };

 /* Crest & shoulder acroteria drawers */
 CHICMOD_DRAW.crest_none=()=>{};
 CHICMOD_DRAW.horned_stone_finial=c=>{
  svNoWalk(()=>{
   W(c.x||0,c.y||0,c.z||0,c.ry||0,()=>{
    for(const sx of[-1,1]){
     beam('carved',[sx*.18,0,0],[sx*.56,.82,0],.085,P('ochre'),true,6,.03);
    }
   });
  });
 };
 CHICMOD_DRAW.sun_oculus_ring=c=>{
  svNoWalk(()=>{
   W(c.x||0,c.y||0,c.z||0,c.ry||0,()=>{
    ring('bronze',0,.34,0,.32,.055,P('brassWorn'),0,PI*.5,0,14);
   });
  });
 };
 CHICMOD_DRAW.winged_bull_acroteria=c=>{
  for(const sx of[-1,1]){
   chAcroterion((c.x||0)+sx*(c.spanX||2.6),c.y||0,c.z||0,(c.ry||0)+sx*.18,{scale:c.scale||1});
  }
 };
 CHICMOD_DRAW.amalaka_sun_trident=c=>{
  svNoWalk(()=>{
   W(c.x||0,c.y||0,c.z||0,0,()=>{
    cyl('sandstone',0,0,0,.62,.28,P('sandstone'),16);
    cyl('gilt',0,.28,0,.035,.85,P('gilt'),8);
    ring('gilt',0,.62,0,.18,.025,P('gilt'),0,PI*.5,0,12);
   });
  });
 };

 /* Yard dressing drawers */
 CHICMOD_DRAW.pithoi_urn_pair=c=>{
  const sp=c.spanX||1.65;
  chPithosUrn((c.x||0)-sp,c.y||0,c.z||0,1.02,{bloodReed:false});
  chPithosUrn((c.x||0)+sp,c.y||0,c.z||0,.96,{bloodReed:true});
 };
 CHICMOD_DRAW.bloodreed_drying_rack=c=>{
  chBloodReedRack(c.x||0,c.y||0,c.z||0,c.ry||0,{L:2.2,h:1.75});
 };
 CHICMOD_DRAW.chronicle_stela=c=>{
  svNoWalk(()=>{
   W(c.x||0,c.y||0,c.z||0,c.ry||0,()=>{
    box('basalt',0,0,0,.78,.28,.64,P('basaltDark'));
    boxBevel('basaltPol',0,.28,0,.56,1.92,.28,.04,P('basalt'));
    WX(0,1.62,.15,0,PI*.5,0,()=>medallion('sun_medallion',0,0,0,.36,{round:true,seg:14}));
    chMossDress(0,.28,0,.78,.64,.65,911);
   });
  });
 };
 CHICMOD_DRAW.sun_pedestal_urns=c=>{
  const sp=c.spanX||2.15;
  chSunUrn((c.x||0)-sp,c.y||0,c.z||0,1.18);
  chSunUrn((c.x||0)+sp,c.y||0,c.z||0,1.18);
 };
})();

function chModWindowSpec(x,y,H,o){
 const opt=o||{};
 const wk=H.slots.window;
 if(wk==='slit_stone_vent'){
  return{x,y,w:opt.w==null?.46:opt.w,h:opt.h==null?1.05:opt.h,kind:'window',glassKind:'smoked',bars:true,jali:false};
 }
 return{
  x,y,
  w:opt.w==null?1.02:opt.w,
  h:opt.h==null?1.32:opt.h,
  kind:'window',
  glassKind:H.style.lit?'lit':'smoked',
  bars:false,
  jali:true
 };
}

/* 3D Cross-Kit Donor Accent Drawer (Axis 2: detailMix — PRESET_POLICIES.shim_old_capital -> 'voth' donor parts) */
function chDrawGrafts(H,ctx){
 const G=H&&H.grafts;
 if(!G)return 0;
 const C=ctx||{};
 let drawn=0;
 svNoWalk(()=>{
  /* 1. G.awning (e.g. voth:canton_frame_canopy) */
  if(G['G.awning']&&C.door){
   const D=C.door,id=G['G.awning'];
   W(D.x,D.y+(D.h||2.4)+.18,D.z+.24,D.ry||0,()=>{
    const aw=Math.max(2.1,(D.w||1.4)+.85),ad=1.05;
    if(id==='voth:canton_frame_canopy'){
     for(const sx of[-aw*.46,aw*.46]){
      beam('beam',[sx,-.52,-.12],[sx,0,ad],.06,P('woodDark'),false);
      beam('beam',[sx,0,-.12],[sx,.04,ad],.065,P('wood'),false);
     }
     beam('beam',[-aw*.48,.04,ad],[aw*.48,.04,ad],.065,P('wood'),false);
     withCloth(clothHang(.12,.04),()=>{
      psurf('kilim',(u,v)=>[lerp(-aw*.46,aw*.46,u),.05-.06*Math.sin(u*PI),.02+ad*v],5,3,0xffffff,{flip:true});
     });
    }else{
     box('verdigris',0,0,ad*.45,aw,.08,ad,P('verdigris'));
    }
   });
   drawn++;
  }
  /* 2. G.door_trim (e.g. voth:ash_diamond_crest) */
  if(G['G.door_trim']&&C.door){
   const D=C.door;
   W(D.x,D.y+(D.h||2.4)+.48,D.z+.18,D.ry||0,()=>{
    /* Ash-white & Blitrit porphyry Vothic diamond lintel crest */
    WX(0,0,0,0,0,PI*.25,()=>{
     box('travertine',0,0,0,.56,.56,.08,P('stucco'));
     box('blitrit',0,0,.04,.34,.34,.06,P('blitrit'));
     box('gilt',0,0,.08,.14,.14,.04,P('gilt'));
    });
   });
   drawn++;
  }
  /* 3. G.parapet (e.g. voth:capped_pylon_finial) */
  if(G['G.parapet']&&C.parapet){
   const P0=C.parapet,hw=(P0.w||8)*.5-.26,hd=(P0.d||8)*.5-.26;
   W(P0.x||0,P0.y||4.0,P0.z||0,0,()=>{
    for(const sx of[-1,1])for(const sz of[-1,1]){
     box('basalt',sx*hw,0,sz*hd,.48,.82,.48,P('basalt'));
     cone('bronze',sx*hw,.82,sz*hd,.34,.34,P('brassWorn'),4);
    }
   });
   drawn++;
  }
  /* 4. G.yard (e.g. voth:velothi_yard_shrine) */
  if(G['G.yard']&&C.yard){
   const Y=C.yard;
   W(Y.x,Y.y||0,Y.z,Y.ry||0,()=>{
    box('basalt',0,0,0,.92,.28,.82,P('basaltDark'));
    box('ashlar',0,.28,-.10,.68,1.38,.42,P('ashlar'));
    cone('verdigris',0,1.66,-.10,.48,.42,P('verdigris'),4);
    WX(0,1.02,.13,0,PI*.5,0,()=>medallion('sun_medallion',0,0,0,.38,{round:true,seg:14}));
    cyl('bronze',0,.28,.24,.18,.34,P('brassWorn'),10,.12);
    if(H.style.lit)box('glow',0,.62,.24,.14,.08,.14,P('ember'));
   });
   drawn++;
  }
 });
 return drawn;
}

if(typeof module!=='undefined'){
 module.exports={CHICMOD_DRAW,chDrawGrafts,chModWindowSpec};
}

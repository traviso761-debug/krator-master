/* prefix: ysu */
/* ================================================================= CYBERPUNK YUSAR: socketed part drawers & cross-kit grafts (88q)
   [draw]. Provides YSUMOD_DRAW[partKey](ctx) for all 43 parts in YSUMOD.PARTS and ysuDrawGrafts(H, spec) for two-axis
   cross-kit accent grafts ('eternian', 'pylon', 'iziz-ancient', 'shell') across Stil-Wok, Carcosa & Henge. */

const YSUMOD_DRAW=(function(){
 'use strict';
 const D={};

 /* 0. Plan-geometry metadata parts (zero-triangle declarative markers, callable for drawer completeness) */
 D.cantilever_stack=function(){};
 D.rect_rib=function(){};
 D.narrow_slot=function(){};
 D.l_airlock=function(){};
 D.u_skybridge=function(){};
 D.walled_compound=function(){};

 /* 1. Faraday & grounding systems (locked slot faraday) */
 D.grounding_braid=ctx=>{
  const w=(ctx.w == null ? 7 : ctx.w),d=(ctx.d == null ? 7 : ctx.d),y=(ctx.y == null ? .5 : ctx.y),h=(ctx.h == null ? 3.2 : ctx.h);
  svNoWalk(()=>{
   W(ctx.x||0,0,ctx.z||0,0,()=>{
    for(const sx of[-1,1]){
     box('copper',sx*(w*.5+.03),0,-d*.35,.045,y+h+.12,.055,P('faradayCopper'));
     ysuSteatiteInsulator(sx*(w*.42),y+h+.06,-d*.35,.48,{r:.09});
    }
   });
  });
 };
 D.partial_faraday_hood=ctx=>{
  const w=(ctx.w == null ? 7 : ctx.w),d=(ctx.d == null ? 7 : ctx.d),y=(ctx.y == null ? 3.2 : ctx.y),h=(ctx.h == null ? 2.4 : ctx.h);
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   ysuFaradayExocage(w,d,y,h,{pad:.20,doorGapW:ctx.doorGapW==null?1.8:ctx.doorGapW,doorGapH:2.25,doorX:ctx.doorX||0});
  });
 };
 D.decon_scrubber_seal=ctx=>{
  const w=(ctx.w == null ? 8 : ctx.w),d=(ctx.d == null ? 7 : ctx.d),y=(ctx.y == null ? .5 : ctx.y),h=(ctx.h == null ? 3.5 : ctx.h);
  svNoWalk(()=>{
   W(ctx.x||0,0,ctx.z||0,0,()=>{
    box('lead',0,y+.04,0,w+.12,.22,d+.12,P('leadApron'));
    ysuScrubberCage(w*.5+.02,y+h*.48,0,PI*.5,.88);
   });
  });
 };
 D.full_faraday_exocage=ctx=>{
  const w=(ctx.w == null ? 11 : ctx.w),d=(ctx.d == null ? 10 : ctx.d),y=(ctx.y == null ? .6 : ctx.y),h=(ctx.h == null ? 9.5 : ctx.h);
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   ysuFaradayExocage(w,d,y,h,{pad:.24,doorGapW:(ctx.doorGapW == null ? 2.3 : ctx.doorGapW),doorGapH:2.85,doorX:ctx.doorX||0,roofGrid:true});
  });
 };

 /* 2. Wall cladding modes */
 function makeWallDrawer(mk,opts){
  return ctx=>{
   const w=(ctx.w == null ? 6 : ctx.w),d=(ctx.d == null ? 6 : ctx.d),h=(ctx.h == null ? 3.2 : ctx.h),y=ctx.y||0;
   const enclave=ctx.H?ctx.H.style.enclave:'carcosa';
   W(ctx.x||0,0,ctx.z||0,0,()=>{
    ysuHollowBlock(w,d,y,h,{
     t:.32,mk,enclave,
     gothicPiers:!!opts.gothicPiers,
     metroRibs:!!opts.metroRibs,
     containerCorners:!!opts.containerCorners,
     soffit:!!ctx.soffit,
     ceiling:!!ctx.ceiling,
     front:ctx.front||[],back:ctx.back||[],left:ctx.left||[],right:ctx.right||[]
    });
    if(opts.leadBands){
     svNoWalk(()=>{
      box('lead',0,y+.06,0,w+.09,.28,d+.09,P('leadApron'));
     });
    }
    if(opts.circuitFrieze){
     svNoWalk(()=>{
      box('maze',0,y+h-.36,0,w+.08,.22,d+.08,P('sootRelief'));
     });
    }
   });
  };
 }
 D.corrugated_pod=makeWallDrawer('cont',{containerCorners:true});
 D.metro_concrete_rib=makeWallDrawer('concrete',{metroRibs:true});
 D.dark_alloy_plate=makeWallDrawer('alloy',{circuitFrieze:true});
 D.soot_gothic_brick=makeWallDrawer('sootBrick',{gothicPiers:true,circuitFrieze:true});
 D.bunker_lead_clad=makeWallDrawer('bunker',{leadBands:true});

 /* 3. Primary roofs & crowns (locked slot F.roof — 100% solid soffits & closed gables) */
 D.stacked_container_deck=ctx=>{
  const w=(ctx.w == null ? 5.2 : ctx.w),d=(ctx.d == null ? 5.4 : ctx.d),y=(ctx.y == null ? 5.8 : ctx.y);
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   ysuFlatTechRoof(w,d,y,{mk:'cont',parapetH:.32});
   ysuScrubberCage(-w*.24,y+.12,0,-PI*.5,.78);
  });
 };
 D.corrugated_hydro_shed=ctx=>{
  const w=(ctx.w == null ? 6.8 : ctx.w),d=(ctx.d == null ? 6.4 : ctx.d),y=(ctx.y == null ? 3.8 : ctx.y),h=(ctx.h == null ? 1.25 : ctx.h);
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   ysuMonoPitchRoof(w,d,y,h,{mk:'corr',highFront:true,clerestory:true,lumenHex:0x58e88c});
  });
 };
 D.kiosk_insulator_deck=ctx=>{
  const w=(ctx.w == null ? 5.8 : ctx.w),d=(ctx.d == null ? 8.2 : ctx.d),y=(ctx.y == null ? 3.9 : ctx.y);
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   ysuFlatTechRoof(w,d,y,{mk:'vulcan',parapetH:.40});
   ysuSteatiteHVRack(0,y+.12,d*.28,0,3,{span:1.4,h:.86,corona:'amber'});
   ysuScrubberStack(-w*.22,y+.10,-d*.22,1.65,{lumen:'teal'});
  });
 };
 D.shibuya_scrubber_crown=ctx=>{
  const w=(ctx.w == null ? 9.8 : ctx.w),d=(ctx.d == null ? 8.8 : ctx.d),y=(ctx.y == null ? 6.8 : ctx.y);
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   ysuFlatTechRoof(w,d,y,{mk:'alloy',parapetH:.44});
   /* Stepped rooftop condenser monitor box (3rd-tier Dark-Shibuya silhouette!) */
   svNoWalk(()=>{
    box('alloy',-w*.18,y+.10,-d*.12,w*.44,1.35,d*.46,P('vulcanBlack'));
    ysuFlatTechRoof(w*.44,d*.46,y+1.45,{mk:'gunmetal',parapetH:.24});
   });
   ysuScrubberCage(w*.26,y+.12,d*.14,0,1.0);
   ysuSteatiteHVRack(w*.24,y+.12,-d*.24,0,3,{span:1.3,h:.85,corona:'teal'});
  });
 };
 D.arcology_pod_splice=ctx=>{
  const w=(ctx.w == null ? 7.2 : ctx.w),d=(ctx.d == null ? 7.0 : ctx.d),y=(ctx.y == null ? 6.8 : ctx.y);
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   ysuMonoPitchRoof(w,d,y,1.15,{mk:'titanium',highFront:false,clerestory:true,lumenHex:0x1ad4c6});
   ysuSteatiteHVRack(-w*.26,y+.45,d*.22,0,2,{span:.85,h:.78,corona:'amber'});
  });
 };
 D.airlock_scrubber_stack=ctx=>{
  const w=(ctx.w == null ? 9.8 : ctx.w),d=(ctx.d == null ? 7.0 : ctx.d),y=(ctx.y == null ? 4.3 : ctx.y);
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   ysuMonoPitchRoof(w,d,y,1.28,{mk:'titanium',highFront:true,clerestory:true,lumenHex:0x58e88c});
   ysuScrubberStack(w*.24,y+.55,-d*.18,2.65,{lumen:'alkali'});
   ysuSteatiteHVRack(-w*.28,y+.55,-d*.18,0,3,{span:1.4,h:.92,corona:'teal'});
  });
 };
 D.faraday_corona_crown=ctx=>{
  const w=(ctx.w == null ? 7.8 : ctx.w),d=(ctx.d == null ? 7.2 : ctx.d),y=(ctx.y == null ? 10.2 : ctx.y);
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   ysuFlatTechRoof(w,d,y,{mk:'alloy',parapetH:.48});
   ysuSteatiteHVRack(-w*.26,y+.12,0,PI*.5,3,{span:1.5,h:.95,corona:'violet'});
   ysuSteatiteHVRack(w*.26,y+.12,0,PI*.5,3,{span:1.5,h:.95,corona:'teal'});
  });
 };
 D.skybridge_celadon_crown=ctx=>{
  const w=(ctx.w == null ? 5.0 : ctx.w),d=(ctx.d == null ? 11.4 : ctx.d),y=(ctx.y == null ? 4.2 : ctx.y);
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   ysuFlatTechRoof(w,d,y,{mk:'concrete',parapetH:.46});
   ysuScrubberStack(0,y+.10,-d*.24,2.05,{lumen:'teal'});
  });
 };
 D.hv_substation_crown=ctx=>{
  const w=(ctx.w == null ? 8.4 : ctx.w),d=(ctx.d == null ? 8.2 : ctx.d),y=(ctx.y == null ? 7.2 : ctx.y);
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   ysuFlatTechRoof(w,d,y,{mk:'sootBrick',parapetH:.52});
   /* Twin 44kV steatite substation bus-racks linked by heavy copper overhead busbars */
   ysuSteatiteHVRack(0,y+.12,d*.22,0,4,{span:2.4,h:1.08,corona:'amber'});
   ysuSteatiteHVRack(0,y+.12,-d*.22,0,4,{span:2.4,h:1.08,corona:'violet'});
   svNoWalk(()=>{
    for(const sx of[-1.2,0,1.2]){
     beam('copper',[sx,y+1.25,-d*.22],[sx,y+1.25,d*.22],.032,P('copperBusbar'));
    }
   });
  });
 };

 /* 4. Entrance portals */
 D.arcology_collar=ctx=>ysuDoorPortal(ctx.x||0,ctx.y||0,ctx.z||0,ctx.ry||0,(ctx.w == null ? 1.4 : ctx.w),(ctx.h == null ? 2.2 : ctx.h),'arcology_collar',ctx);
 D.shutter_counter=ctx=>ysuDoorPortal(ctx.x||0,ctx.y||0,ctx.z||0,ctx.ry||0,(ctx.w == null ? 1.4 : ctx.w),(ctx.h == null ? 2.2 : ctx.h),'shutter_counter',ctx);
 D.salvaged_lancet_portal=ctx=>ysuDoorPortal(ctx.x||0,ctx.y||0,ctx.z||0,ctx.ry||0,(ctx.w == null ? 1.4 : ctx.w),(ctx.h == null ? 2.2 : ctx.h),'salvaged_lancet_portal',ctx);
 D.decon_bulkhead=ctx=>ysuDoorPortal(ctx.x||0,ctx.y||0,ctx.z||0,ctx.ry||0,(ctx.w == null ? 1.4 : ctx.w),(ctx.h == null ? 2.2 : ctx.h),'decon_bulkhead',ctx);
 D.blast_gate=ctx=>ysuDoorPortal(ctx.x||0,ctx.y||0,ctx.z||0,ctx.ry||0,(ctx.w == null ? 1.6 : ctx.w),(ctx.h == null ? 2.4 : ctx.h),'blast_gate',ctx);

 /* 5. Standalone window dressings */
 D.wired_bulkhead_slit=ctx=>{
  svNoWalk(()=>{
   W(ctx.x||0,(ctx.y == null ? 1.2 : ctx.y),ctx.z||0,ctx.ry||0,()=>{
    const w=(ctx.w == null ? .90 : ctx.w),h=(ctx.h == null ? .92 : ctx.h);
    box('gunmetal',0,-.05,.03,w+.16,.06,.09,P('anodizedGunmetal'));
    box('gunmetal',0,h,.03,w+.16,.07,.09,P('anodizedGunmetal'));
   });
  });
 };
 D.alkali_hydro_window=ctx=>ysuHydroVatUnit(ctx.x||0,(ctx.y == null ? 1.0 : ctx.y),ctx.z||0,ctx.ry||0,(ctx.w == null ? 1.4 : ctx.w),(ctx.h == null ? 1.2 : ctx.h),{d:.42,lit:true});
 D.soot_lancet_arch=ctx=>ysuLancetSurround(ctx.x||0,(ctx.y == null ? 1.0 : ctx.y),ctx.z||0,ctx.ry||0,(ctx.w == null ? .95 : ctx.w),(ctx.h == null ? 1.25 : ctx.h),ctx.H?ctx.H.style.lumen:'alkali');
 D.faraday_mesh_bay=ctx=>{
  svNoWalk(()=>{
   W(ctx.x||0,(ctx.y == null ? 1.0 : ctx.y),ctx.z||0,ctx.ry||0,()=>{
    const w=(ctx.w == null ? .95 : ctx.w),h=(ctx.h == null ? 1.10 : ctx.h);
    for(let k=0;k<=4;k++)box('copper',lerp(-w*.5,w*.5,k/4),0,.07,.022,h,.022,P('faradayCopper'));
    box('copper',0,0,.07,w+.08,.04,.08,P('faradayCopper'));
    box('copper',0,h-.03,.07,w+.08,.04,.08,P('faradayCopper'));
   });
  });
 };

 /* 6. Doorway hoods & acid-rain canopies */
 D.chopped_celadon_slice=ctx=>{
  const chir=ctx.H?ctx.H.frame.chir:1;
  ysuChoppedCeladonHood(ctx.x||0,(ctx.y == null ? 2.8 : ctx.y),ctx.z||0,ctx.ry||0,(ctx.w == null ? 3.0 : ctx.w),(ctx.d == null ? 1.25 : ctx.d),{chir});
 };
 D.acid_rubber_apron=ctx=>ysuAcidRainApron(ctx.x||0,(ctx.y == null ? 2.7 : ctx.y),ctx.z||0,ctx.ry||0,(ctx.w == null ? 2.8 : ctx.w),(ctx.d == null ? 1.15 : ctx.d));
 D.steel_i_beam_hood=ctx=>{
  const w=(ctx.w == null ? 3.0 : ctx.w),d=(ctx.d == null ? 1.15 : ctx.d);
  svNoWalk(()=>{
   W(ctx.x||0,(ctx.y == null ? 2.8 : ctx.y),ctx.z||0,ctx.ry||0,()=>{
    box('alloy',0,-.06,d*.5,w,.10,d,P('vulcanBlack'));
    box('copper',0,-.05,d+.02,w+.06,.08,.06,P('faradayCopper'));
    for(const sx of[-w*.40,w*.40]){
     box('steel',sx,-.18,d*.5,.12,.12,d,P('anodizedGunmetal'));
     beam('copper',[sx,.42,.04],[sx,-.04,d*.92],.022,P('faradayCopper'));
    }
   });
  });
 };

 /* 7. Forbidden Latin stencils & vertical Shibuya light-box totems */
 D.latin_spek_fascia=ctx=>ysuLatinFascia(ctx.x||0,(ctx.y == null ? 2.6 : ctx.y),ctx.z||0,ctx.ry||0,(ctx.w == null ? 2.6 : ctx.w),.38,'SPEK STAK',ctx.H?ctx.H.style.lumen:'amber');
 D.latin_hv_fascia=ctx=>ysuLatinFascia(ctx.x||0,(ctx.y == null ? 2.6 : ctx.y),ctx.z||0,ctx.ry||0,(ctx.w == null ? 2.8 : ctx.w),.38,'HV-BUS 44KV','amber');
 D.latin_stilsta_fascia=ctx=>ysuLatinFascia(ctx.x||0,(ctx.y == null ? 2.6 : ctx.y),ctx.z||0,ctx.ry||0,(ctx.w == null ? 2.8 : ctx.w),.38,'ISNESLAY','teal');
 D.shibuya_amber_totem=ctx=>ysuShibuyaTotem(ctx.x||0,(ctx.y == null ? 1.4 : ctx.y),ctx.z||0,ctx.ry||0,(ctx.h == null ? 2.45 : ctx.h),'amber');
 D.shibuya_violet_totem=ctx=>ysuShibuyaTotem(ctx.x||0,(ctx.y == null ? 1.4 : ctx.y),ctx.z||0,ctx.ry||0,(ctx.h == null ? 2.55 : ctx.h),'violet');

 /* 8. Street/yard cyber-salvage & decon gear */
 D.alkali_sump_vat=ctx=>ysuHydroVatUnit(ctx.x||0,(ctx.y == null ? .04 : ctx.y),ctx.z||0,ctx.ry||0,1.55,1.35,{d:.62,lit:true});
 D.steatite_transformer=ctx=>{
  svNoWalk(()=>{
   W(ctx.x||0,(ctx.y == null ? .04 : ctx.y),ctx.z||0,ctx.ry||0,()=>{
    box('bunker',0,0,0,1.35,.22,.92,P('bunkerConcrete'));
    box('alloy',-.24,.22,0,.72,.86,.68,P('petrolSlate'));
    ysuSteatiteInsulator(-.42,1.08,0,.58,{r:.10});
    ysuSteatiteInsulator(-.06,1.08,0,.58,{r:.10,corona:'amber'});
    /* Coiled HV trunk-cable reel */
    cyl('cable',.42,.02,.06,.26,.48,P('cableBlack'),12);
    cyl('timber',.42,0,.06,.30,.06,P('catwalkPlank'),12);
    cyl('timber',.42,.48,.06,.30,.06,P('catwalkPlank'),12);
   });
  });
 };
 D.optic_mask_shrine=ctx=>{
  svNoWalk(()=>{
   W(ctx.x||0,(ctx.y == null ? .04 : ctx.y),ctx.z||0,ctx.ry||0,()=>{
    box('cutStone',0,0,0,.92,1.48,.48,P('sootStone'));
    box('copper',0,1.48,0,.98,.08,.54,P('faradayCopper'));
    ysuSensorMask(0,1.02,.24,0,.46,ctx.H?ctx.H.style.maskMode:'faraday');
   });
  });
 };
 D.decon_lime_sluice=ctx=>{
  svNoWalk(()=>{
   W(ctx.x||0,(ctx.y == null ? .04 : ctx.y),ctx.z||0,ctx.ry||0,()=>{
    box('bunker',-.22,0,0,1.08,.34,.78,P('bunkerConcrete'));
    box('glow',-.22,.30,0,.88,.05,.58,P('alkaliGreen'));
    cyl('lead',.52,0,0,.24,.88,P('leadApron'),12);
    ring('glow',.52,.52,0,.25,.028,P('veilViolet'),0,0,0,12);
   });
  });
 };

 return D;
})();

/* 3D Cross-Kit Accent Graft Drawer for G.awning, G.door_trim, G.window, G.light, G.yard
   Renders Eternian / Pylon / Shell donor accents mutated/weathered into the Yusar streetscape! */
function ysuDrawGrafts(H,spec){
 const grafts=H&&H.grafts?H.grafts:null;
 if(!grafts)return;
 const keys=Object.keys(grafts);
 if(!keys.length)return;
 const s=spec||{};
 const zF=s.zFront==null?3.2:s.zFront;
 const yBase=s.yBase==null?.5:s.yBase;
 const yEave=s.yEave==null?3.6:s.yEave;
 const doorX=s.doorX==null?0:s.doorX;
 const hw=Math.max(1.3,(s.wMain==null?8:s.wMain)*.34);

 svNoWalk(()=>{
  /* G.awning (eternian:celadon_flare_hood / pylon:cantilever_hood / shell:blast_visor) */
  if(grafts['G.awning']){
   const g=grafts['G.awning'];
   if(g.indexOf('celadon_flare_hood')>=0){
    ysuChoppedCeladonHood(doorX,yEave-.42,zF+.04,0,2.75,1.05,{chir:-H.frame.chir});
   }else if(g.indexOf('cantilever_hood')>=0){
    YSUMOD_DRAW.steel_i_beam_hood({x:doorX,y:yEave-.38,z:zF+.04,w:2.65,d:1.00});
   }else{
    ysuAcidRainApron(doorX,yEave-.40,zF+.04,0,2.55,.98);
   }
  }
  /* G.door_trim (eternian:closed_eye_mask_lintel — salvaged/sensor-veiled in Yusar!) */
  if(grafts['G.door_trim']){
   ysuSensorMask(doorX,Math.min(yEave-.28,yBase+2.68),zF+.08,0,.44,H.style.maskMode);
  }
  /* G.window (eternian:wright_pierced_screen / bronze_alabaster_tracery / pylon:hex_bezel) */
  if(grafts['G.window']){
   const g=grafts['G.window'];
   const wx=doorX+(H.frame.chir>0?hw:-hw)*.82;
   if(g.indexOf('wright_pierced_screen')>=0){
    box('blockB',wx,yBase+.96,zF+.06,.86,.96,.06,P('sootRelief'));
   }else if(g.indexOf('bronze_alabaster_tracery')>=0){
    ysuLancetSurround(wx,yBase+.92,zF+.04,0,.84,1.05,'amber');
   }else{
    YSUMOD_DRAW.faraday_mesh_bay({x:wx,y:yBase+.94,z:zF+.04,w:.84,h:.96});
   }
  }
  /* G.light (eternian:alabaster_hex_lantern / pylon:cage_bulkhead) */
  if(grafts['G.light']){
   const lx=doorX+(H.frame.chir>0?-1.15:1.15);
   beam('copper',[lx,yBase+2.05,zF+.02],[lx,yBase+2.05,zF+.34],.03,P('faradayCopper'));
   box('alabaster',lx,yBase+1.78,zF+.34,.22,.30,.22,P('hvAmber'));
   haloAt(lx,yBase+1.92,zF+.36,0xf59e24,false);
  }
  /* G.yard (eternian:pneumatic_dispatch_drop / pylon:capsule_manifold) */
  if(grafts['G.yard']){
   const yx=H.frame.chir*(hw*.92),yz=zF+.82;
   cyl('copper',yx,.04,yz,.09,1.62,P('faradayCopper'),10);
   cyl('steatite',yx,1.66,yz,.14,.32,P('pallidPorcelain'),10);
  }
 });
}

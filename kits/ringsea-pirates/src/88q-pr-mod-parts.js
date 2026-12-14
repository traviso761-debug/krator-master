/* ================================================================= RING SEA PIRATES: socketed part drawers & cross-kit grafts (88q)
   [draw]. Provides PIRMOD_DRAW[partKey](ctx) for all 42 parts in PIRMOD.PARTS and prDrawGrafts(H, spec) for two-axis
   cross-kit accent grafts ('marr', 'hykkousoi', 'islanders', 'ringsea-pirates', 'iziz-vernacular', 'shell'). */

const PIRMOD_DRAW=(function(){
 'use strict';
 const D={};

 function wallDress(mk,o){
  return(ctx)=>{
   const w=(ctx.w == null ? 6 : ctx.w),d=(ctx.d == null ? 6 : ctx.d),h=(ctx.h == null ? 3 : ctx.h),y=ctx.y||0;
   W(ctx.x||0,0,ctx.z||0,0,()=>{
    prHollowBlock(w,d,y,h,{
     t:.34,mk,motif:o.motif,
     front:ctx.front||[],back:ctx.back||[],left:ctx.left||[],right:ctx.right||[],
     ceiling:!!ctx.ceiling
    });
    if(o.ironPlates){
     svNoWalk(()=>{
      for(const sx of[-1,1]){
       box('rust',sx*(w*.30),y+h*.52,d*.5+.03,1.05,.62,.05,P('rust'));
       box('rust',sx*(w*.5+.03),y+h*.46,0,.05,.58,1.15,P('rust'));
      }
     });
    }
    if(o.barnacles){
     svNoWalk(()=>{
      for(let i=0;i<6;i++){
       const a=(i+.2)*(TAU/6);
       cone('hkBarn',Math.cos(a)*(w*.48),y+.02,Math.sin(a)*(d*.48),.24,.26,P('hykBarnacle'),7);
      }
     });
    }
   });
  };
 }

 /* 1. Wall & hull cladding modes */
 D.coral_rag=wallDress('coral',{motif:'balanced'});
 D.salvage_hull_planks=wallDress('hull',{motif:'balanced'});
 D.bamboo_pandanus=wallDress('patMat',{motif:'islander'});
 D.plaster_marr=wallDress('plaster',{motif:'marr'});
 D.shell_barnacle=wallDress('hkShell',{motif:'hykkousoi',barnacles:true});
 D.basalt_iron_clad=wallDress('stone',{motif:'balanced',ironPlates:true});

 /* 2. Primary roofs & crowns */
 D.hull_clinker_skiff=ctx=>{
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   prInvertedHullRoof((ctx.w == null ? 6 : ctx.w),(ctx.d == null ? 6 : ctx.d),(ctx.y == null ? 3 : ctx.y),(ctx.h == null ? 2.05 : ctx.h),{
    alongX:!!ctx.alongX,
    antifoul:ctx.H?ctx.H.style.antifoul:true,
    motif:ctx.H?ctx.H.style.motif:'balanced'
   });
  });
 };
 D.gonjong_tin_thatch=ctx=>{
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   prIslanderGonjongRoof((ctx.w == null ? 6 : ctx.w),(ctx.d == null ? 6 : ctx.d),(ctx.y == null ? 3 : ctx.y),(ctx.h == null ? 2.10 : ctx.h),{alongX:true,tinPatch:true});
  });
 };
 D.chalk_shell_dome=ctx=>{
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   prHykShellVault((ctx.w == null ? 6 : ctx.w),(ctx.d == null ? 6 : ctx.d),(ctx.y == null ? 3 : ctx.y),(ctx.h == null ? 1.95 : ctx.h),{lit:false});
  });
 };
 D.patched_tanja_roof=ctx=>{
  const w=(ctx.w == null ? 6 : ctx.w),d=(ctx.d == null ? 6 : ctx.d),y=(ctx.y == null ? 3 : ctx.y),h=(ctx.h == null ? 1.75 : ctx.h);
  svNoWalk(()=>{
   W(ctx.x||0,y,ctx.z||0,0,()=>{
    const eaveW=w+.48,eaveD=d+.48,ryPeak=h*.88;
    const hollowP=.28;
    box('tarred',0,-.05,(d*.5),eaveW-.16,.10,hollowP,P('tarTimber'));
    box('tarred',0,-.05,-(d*.5),eaveW-.16,.10,hollowP,P('tarTimber'));
    box('tarred',-(w*.5),-.05,0,hollowP,.10,d,P('tarTimber'));
    box('tarred',(w*.5),-.05,0,hollowP,.10,d,P('tarTimber'));
    const sailPt=(u,v,sz,dy)=>{
     const sag=.12*Math.sin(PI*v);
     return[(u-.5)*eaveW,lerp(-.06,ryPeak,v)-sag+(dy||0),sz*lerp(eaveD*.5,0,v)];
    };
    /* Solid double-sided plank gable triangles + curved 4-segment bargeboards tracking catenary sag */
    for(const sx of[-1,1]){
     const xG=sx*(w*.5-.04);
     psurf('planks',(u,v)=>{
      const wZ=(d*.5)*(1-v),gy=lerp(-.06,ryPeak,v)-.12*Math.sin(PI*v);
      return[xG,gy,(u*2-1)*wZ];
     },4,5,P('driftPlank'),sx>0?{flip:true}:undefined);
     psurf('planks',(u,v)=>{
      const wZ=Math.max(.04,(d*.5-.06)*(1-v)),gy=lerp(-.06,ryPeak-.04,v)-.12*Math.sin(PI*v);
      return[xG-sx*.05,gy,(u*2-1)*wZ];
     },4,5,P('driftPlank'),sx<0?{flip:true}:undefined);
     const xB=sx*(eaveW*.5-.03);
     for(const sz of[-1,1]){
      const segN=4;
      for(let s=0;s<segN;s++){
       const v0=s/segN,v1=(s+1)/segN;
       const p0=[xB,lerp(-.06,ryPeak,v0)-.12*Math.sin(PI*v0),sz*lerp(eaveD*.5-.02,0,v0)];
       const p1=[xB,lerp(-.06,ryPeak,v1)-.12*Math.sin(PI*v1),sz*lerp(eaveD*.5-.02,0,v1)];
       beam('tarred',p0,p1,.085,P('tarTimber'));
      }
     }
    }
    /* Broken mast ridge-spar + double-sided catenary patched tanja sail ridge roof */
    beam('tarred',[-eaveW*.52,ryPeak+.02,0],[eaveW*.52,ryPeak+.02,0],.11,P('tarTimber'));
    for(const sz of[-1,1]){
     /* du=(+X,0,0), dv=(0,+Y,-sz*Z) -> du x dv has +Y when sz>0, -Y when sz<0 */
     psurf('sail',(u,v)=>sailPt(u,v,sz,0),8,6,P('sailCanvas'),sz<0?{flip:true}:undefined);
     psurf('sail',(u,v)=>sailPt(u,v,sz,-.035),8,6,P('sailCanvas'),sz>0?{flip:true}:undefined);
     for(let r=1;r<=3;r++){
      const xr=lerp(-w*.36,w*.36,(r-1)/2);
      beam('bamboo',[xr,-.08,sz*(eaveD*.5-.04)],[xr,ryPeak-.06,0],.045,P('bamboo'));
     }
     psurf('tarp',(u,v)=>{
      const uu=.20+u*.34,vv=.25+v*.42;
      return sailPt(uu,vv,sz,.022);
     },3,3,P(sz>0?'hullPatchPurp':'tarpBlue'),sz<0?{flip:true}:undefined);
    }
   });
  });
 };

 D.sawn_galleon_poop=ctx=>{
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   const w=(ctx.w == null ? 6.5 : ctx.w),d=(ctx.d == null ? 6.2 : ctx.d),y=(ctx.y == null ? 3.8 : ctx.y),h=(ctx.h == null ? 2.55 : ctx.h);
   prSawnSternCastle(w,d,y,h,{motif:ctx.H?ctx.H.style.motif:'balanced',lit:ctx.H?ctx.H.style.lit:true,hullCapped:true});
   prInvertedHullRoof(w,d,y+h,1.48,{alongX:true,antifoul:true,motif:ctx.H?ctx.H.style.motif:'balanced'});
  });
 };
 D.inverted_longboat_tile=ctx=>{
  const w=(ctx.w == null ? 8 : ctx.w),d=(ctx.d == null ? 7 : ctx.d),y=(ctx.y == null ? 4 : ctx.y),h=(ctx.h == null ? 1.85 : ctx.h);
  svNoWalk(()=>{
   W(ctx.x||0,0,ctx.z||0,0,()=>{
    /* Complete 4-sided Marr barrel-clay tile hip skirt + inverted ship longboat seated flush in the ridge saddle */
    prHipSkirt('marrTile',w+.48,d+.48,y-.04,w*.72,d*.56,y+h*.46,P('marrTile'));
    prInvertedHullRoof(w*.70,d*.54,y+h*.45,h*.64,{alongX:true,noBaseDeck:true,noSkirt:true,antifoul:false,motif:'marr'});
   });
  });
 };
 D.grown_conch_vault=ctx=>{
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   prHykShellVault((ctx.w == null ? 8.5 : ctx.w),(ctx.d == null ? 7.8 : ctx.d),(ctx.y == null ? 3.8 : ctx.y),(ctx.h == null ? 2.65 : ctx.h),{lit:ctx.H?ctx.H.style.lit:false});
  });
 };
 D.gonjong_saddle_prow=ctx=>{
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   prIslanderGonjongRoof((ctx.w == null ? 8.5 : ctx.w),(ctx.d == null ? 7.8 : ctx.d),(ctx.y == null ? 3.8 : ctx.y),(ctx.h == null ? 2.85 : ctx.h),{alongX:true,tinPatch:false});
  });
 };

 D.catamaran_twin_hull_roof=ctx=>{
  const w=(ctx.w == null ? 12 : ctx.w),d=(ctx.d == null ? 10 : ctx.d),y=(ctx.y == null ? 6.8 : ctx.y),h=(ctx.h == null ? 3.10 : ctx.h);
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   prInvertedHullRoof(w,d,y,h,{alongX:false,antifoul:true,motif:ctx.H?ctx.H.style.motif:'balanced'});
  });
 };
 D.hyk_galleon_aftcastle=ctx=>{
  const w=(ctx.w == null ? 8.8 : ctx.w),d=(ctx.d == null ? 7.6 : ctx.d),y=(ctx.y == null ? 4.4 : ctx.y),h=(ctx.h == null ? 2.85 : ctx.h);
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   prSawnSternCastle(w,d,y,h,{motif:'hykkousoi',lit:true});
   /* Stepped upper poop tier in Hykkousoi cobalt & gold */
   svNoWalk(()=>prSawnSternCastle(w*.62,d*.64,y+h+.06,1.85,{motif:'hykkousoi',lit:true}));
  });
 };
 D.tri_fleet_compound_crown=ctx=>{
  const w=(ctx.w == null ? 12 : ctx.w),d=(ctx.d == null ? 10 : ctx.d),y=(ctx.y == null ? 4.2 : ctx.y),h=(ctx.h == null ? 3.20 : ctx.h);
  const motif=ctx.H?ctx.H.style.motif:'balanced';
  W(ctx.x||0,0,ctx.z||0,0,()=>{
   const lPoly=(typeof KROOF!=='undefined'&&KROOF)?KROOF.lFootprint(w*.94,d*.62,w*.42,d*.34,1)
    :[[-w*.47,-d*.47],[w*.47,-d*.47],[w*.47,d*.47],[w*.05,d*.47],[w*.05,d*.15],[-w*.47,d*.15]];
   const rMk=motif==='islander'?'palm':(motif==='hykkousoi'?'hkShell':'marrTile');
   const rCol=motif==='islander'?P('thatchGold'):(motif==='hykkousoi'?P('hykShell'):(motif==='hookfleet'?P('catechuRed'):P('marrTile')));
   prStraightSkeletonRoof(lPoly,null,y,0.52,0.26,{
    roofMk:rMk,roofCol:rCol,
    soffitMk:motif==='islander'?'bamboo':'tarred',
    soffitCol:P(motif==='islander'?'bamboo':'tarTimber'),
    ridgeMk:rMk,ridgeCol:rCol
   });
   /* Optional upturned longboat hull on main ridge (`roofstyle + hull`), never mixing thatch/shell/tile */
   if(motif!=='islander'&&motif!=='hykkousoi'){
    W(0,0,-d*.16,0,()=>prInvertedHullRoof(w*.56,d*.34,y+d*.15,h*.42,{alongX:true,noBaseDeck:true,noSkirt:true,antifoul:true,motif}));
   }
  });
 };
 D.sulfur_beacon_crown=ctx=>{
  const w=(ctx.w == null ? 8.6 : ctx.w),d=(ctx.d == null ? 7.6 : ctx.d),y=(ctx.y == null ? 4.4 : ctx.y),h=(ctx.h == null ? 2.85 : ctx.h);
  svNoWalk(()=>{
   W(ctx.x||0,0,ctx.z||0,0,()=>{
    /* Pitched basalt-and-iron Straight-Skeleton hipped casemate roof covering the full upper casemate */
    const casematePoly=[[-w*.5,-d*.5],[w*.5,-d*.5],[w*.5,d*.5],[-w*.5,d*.5]];
    const casemateRise=Math.min(1.05,Math.min(w,d)*.16);
    prStraightSkeletonRoof(casematePoly,null,y-.04,casemateRise/(Math.min(w,d)*.5),0.26,{
     roofMk:'stone',roofCol:P('basalt'),
     soffitMk:'tarred',soffitCol:P('tarTimber'),
     fasciaMk:'iron',fasciaCol:P('iron'),
     ridgeMk:'iron',ridgeCol:P('iron')
    });
    /* Hooded Boiling Bay yellow-sulfur watch-cresset turret rising solidly through the hipped crown */
    const tw=Math.max(2.6,w*.44),td=Math.max(2.6,d*.44),ty=y+.42,th=Math.max(1.65,h-.32);
    prHollowBlock(tw,td,ty,th,{
     t:.28,mk:'stone',ceiling:true,
     front:[{kind:'window',x:0,y:ty+th*.36,w:.82,h:.86,glassKind:'amber'}],
     back:[{kind:'window',x:0,y:ty+th*.36,w:.78,h:.80,glassKind:'amber'}],
     left:[{kind:'window',x:0,y:ty+th*.36,w:.78,h:.80,glassKind:'amber'}],
     right:[{kind:'window',x:0,y:ty+th*.36,w:.78,h:.80,glassKind:'amber'}]
    });
    const yl=ty+th+.08,px=tw*.40,pz=td*.40;
    for(const sx of[-px,px])for(const sz of[-pz,pz]){
     box('iron',sx,yl-.12,sz,.22,1.52,.22,P('iron'));
    }
    for(const sz of[-pz,pz])box('iron',0,yl+1.34,sz,px*2+.24,.14,.16,P('iron'));
    for(const sx of[-px,px])box('iron',sx,yl+1.34,0,.16,.14,pz*2+.24,P('iron'));
    cyl('iron',0,yl,0,.52,.36,P('iron'),10);
    box('rust',0,yl+.38,-.34,1.15,.98,.12,P('rust'));
    sph('glow',0,yl+.78,.06,.36,P('sulfurGlow'),1,9);
    haloAt(0,yl+.82,.10,0xf4df42,true);
    prHipSkirt('iron',tw+.44,td+.44,yl+1.32,.36,.36,yl+2.18,P('iron'));
    cone('iron',0,yl+2.14,0,.32,.34,P('iron'),8);
   });
  });
 };

 /* 3. Entrance portals */
 D.ship_bulkhead=ctx=>prDoorPortal(ctx.x||0,ctx.y||0,ctx.z||0,ctx.ry||0,(ctx.w == null ? 1.4 : ctx.w),(ctx.h == null ? 2.2 : ctx.h),'ship_bulkhead',ctx);
 D.islander_ancestor_posts=ctx=>prDoorPortal(ctx.x||0,ctx.y||0,ctx.z||0,ctx.ry||0,(ctx.w == null ? 1.4 : ctx.w),(ctx.h == null ? 2.2 : ctx.h),'islander_ancestor_posts',ctx);
 D.marr_cantera_azulejo=ctx=>prDoorPortal(ctx.x||0,ctx.y||0,ctx.z||0,ctx.ry||0,(ctx.w == null ? 1.4 : ctx.w),(ctx.h == null ? 2.2 : ctx.h),'marr_cantera_azulejo',ctx);
 D.hyk_nacre_lip=ctx=>prDoorPortal(ctx.x||0,ctx.y||0,ctx.z||0,ctx.ry||0,(ctx.w == null ? 1.4 : ctx.w),(ctx.h == null ? 2.2 : ctx.h),'hyk_nacre_lip',ctx);
 D.iron_vault_hatch=ctx=>prDoorPortal(ctx.x||0,ctx.y||0,ctx.z||0,ctx.ry||0,(ctx.w == null ? 1.4 : ctx.w),(ctx.h == null ? 2.2 : ctx.h),'iron_vault_hatch',ctx);

 /* 4. Window dressings (standalone or facade overlays) */
 D.gunport_shutter=ctx=>prGunportShutter(ctx.x||0,(ctx.y == null ? 1.2 : ctx.y),ctx.z||0,ctx.ry||0,(ctx.w == null ? .92 : ctx.w),(ctx.h == null ? .92 : ctx.h),{swivel:false});
 D.bamboo_louvre_win=ctx=>{
  svNoWalk(()=>{
   W(ctx.x||0,(ctx.y == null ? 1.2 : ctx.y),ctx.z||0,ctx.ry||0,()=>{
    const w=(ctx.w == null ? .90 : ctx.w),h=(ctx.h == null ? .95 : ctx.h);
    box('bamboo',0,-.04,.03,w+.16,.06,.08,P('bamboo'));
    box('bamboo',0,h,.03,w+.18,.07,.08,P('bamboo'));
    psurf('patMat',(u,v)=>[(u-.5)*w,h*(1-v*.35),v*.52],3,2,P('thatchGold'));
    psurf('patMat',(u,v)=>[(u-.5)*w,h*(1-v*.35)-.025,v*.52],3,2,P('bamboo'),{flip:true});
   });
  });
 };
 D.hyk_shell_porthole=ctx=>{
  svNoWalk(()=>{
   W(ctx.x||0,(ctx.y == null ? 1.2 : ctx.y),ctx.z||0,ctx.ry||0,()=>{
    const r=Math.max((ctx.w == null ? .85 : ctx.w),(ctx.h == null ? .85 : ctx.h))*.52;
    ring('hkShell',0,r,.03,r,.075,P('hykShell'),0,PI*.5,0,14);
    ring('hkAbalone',0,r,.055,r*.84,.032,P('hykNacre'),0,PI*.5,0,14);
   });
  });
 };
 D.marr_reja_window=ctx=>{
  svNoWalk(()=>{
   W(ctx.x||0,(ctx.y == null ? 1.2 : ctx.y),ctx.z||0,ctx.ry||0,()=>{
    const w=(ctx.w == null ? .95 : ctx.w),h=(ctx.h == null ? 1.15 : ctx.h);
    for(let k=0;k<=4;k++)cyl('iron',lerp(-w*.5,w*.5,k/4),0,.08,.015,h,P('marrIron'),6);
    box('iron',0,0,.08,w+.06,.035,.10,P('marrIron'));
    box('iron',0,h-.03,.08,w+.06,.035,.10,P('marrIron'));
   });
  });
 };
 D.ships_wheel_rose=ctx=>prShipsWheelOculus(ctx.x||0,((ctx.y == null ? 1.2 : ctx.y))+.62,ctx.z||0,ctx.ry||0,.62,{lit:ctx.H?ctx.H.style.lit:true});

 /* 5. Porches, galleries & bowsprit rigs */
 D.rig_bowsprit_boom=ctx=>{
  const H=ctx.H;
  prBowspritBoom(ctx.x||0,(ctx.y == null ? 3.0 : ctx.y),ctx.z||0,ctx.ry||0,(ctx.d == null ? 1.85 : ctx.d),{
   lit:H?H.style.lit:false,
   sulfur:H?H.style.sulfur:false
  });
 };
 D.rig_patched_tanja=ctx=>{
  const H=ctx.H;
  prPatchedSailAwning(ctx.x||0,(ctx.y == null ? 2.9 : ctx.y),ctx.z||0,ctx.ry||0,(ctx.w == null ? 4.6 : ctx.w),(ctx.d == null ? 1.65 : ctx.d),{
   motif:H?H.style.motif:'balanced',
   seed:H?H.seed:1
  });
 };
 D.marr_iron_gallery=ctx=>prMarrIronGallery(ctx.x||0,(ctx.y == null ? 3.6 : ctx.y),ctx.z||0,ctx.ry||0,(ctx.w == null ? 5.4 : ctx.w),Math.min(1.45,(ctx.d == null ? 1.35 : ctx.d)));
 D.hyk_bone_rib_porch=ctx=>prHykBoneRibPorch(ctx.x||0,ctx.y||0,ctx.z||0,(ctx.w == null ? 3.4 : ctx.w),Math.min(1.55,(ctx.d == null ? 1.40 : ctx.d)),(ctx.h == null ? 2.65 : ctx.h));
 D.outrigger_veranda=ctx=>{
  svNoWalk(()=>{
   W(ctx.x||0,ctx.y||0,ctx.z||0,ctx.ry||0,()=>{
    const w=(ctx.w == null ? 4.8 : ctx.w),d=Math.min(1.35,(ctx.d == null ? 1.20 : ctx.d));
    for(const sx of[-1,1]){
     cyl('bamboo',sx*(w*.5-.1),0,d,.055,2.25,P('bamboo'),7);
     beam('wood',[sx*(w*.5-.1),2.15,0],[sx*(w*.5-.1),1.95,d+.12],.065,P('shipTeak'));
    }
    beam('bamboo',[-w*.5,.86,d],[w*.5,.86,d],.048,P('bamboo'),true,7);
    psurf('palm',(u,v)=>[(u-.5)*(w+.24),lerp(2.22,1.92,v),v*(d+.16)],5,2,P('thatchGold'));
    psurf('bamboo',(u,v)=>[(u-.5)*(w+.22),lerp(2.19,1.89,v),v*(d+.15)],5,2,P('bamboo'),{flip:true});
   });
  });
 };

 /* 6. Emblems, flags & roof crests */
 D.hooked_sun_jack=ctx=>prHookedSunJack(ctx.x||0,(ctx.y == null ? 3.2 : ctx.y),ctx.z||0,ctx.ry||0,(ctx.sz == null ? .82 : ctx.sz));
 D.white_moon_shield=ctx=>prWhiteMoonDisc(ctx.x||0,(ctx.y == null ? 3.0 : ctx.y),ctx.z||0,ctx.ry||0,(ctx.r == null ? .40 : ctx.r));
 D.azulejo_parapet_urns=ctx=>{
  svNoWalk(()=>{
   W(ctx.x||0,(ctx.y == null ? 3.2 : ctx.y),ctx.z||0,ctx.ry||0,()=>{
    for(const sx of[-1.2,1.2]){
     box('cantera',sx,0,0,.32,.14,.32,P('marrCantera'));
     lathe('azulejo',sx,0,[[.12,.14],[.19,.30],[.14,.46],[.17,.54]],10,P('marrLime'));
    }
   });
  });
 };
 D.hyk_conch_nacre_spire=ctx=>{
  svNoWalk(()=>{
   W(ctx.x||0,(ctx.y == null ? 3.2 : ctx.y),ctx.z||0,ctx.ry||0,()=>{
    cone('hkShell',0,0,0,.28,.92,P('hykShell'),10);
    ring('hkNacre',0,.44,0,.22,.045,P('hykNacre'),0,0,0,12);
    sph('hkAbalone',0,.94,0,.11,P('hykNacre'),1,8);
   });
  });
 };
 D.lantaka_swivel_battery=ctx=>{
  W(ctx.x||0,(ctx.y == null ? 3.2 : ctx.y),ctx.z||0,ctx.ry||0,()=>{
   for(const sx of[-1.35,1.35])prLantakaSwivel(sx,0,0,sx*.16);
  });
 };

 /* 7. Beach & wharfside yard salvage */
 D.grog_casks_and_rope=ctx=>{
  svNoWalk(()=>{
   W(ctx.x||0,(ctx.y == null ? .04 : ctx.y),ctx.z||0,ctx.ry||0,()=>{
    for(const [bx,bz] of[[-.34,0],[.32,.12]]){
     lathe('wood',bx,bz,[[.20,0],[.25,.28],[.20,.58]],12,P('shipTeak'));
     ring('iron',bx,.16,bz,.23,.022,P('iron'),0,0,0,12);
     ring('iron',bx,.42,bz,.23,.022,P('iron'),0,0,0,12);
    }
    cyl('rope',0,0,-.42,.22,.32,P('ropeTar'),12);
   });
  });
 };
 D.outrigger_canoe_rack=ctx=>{
  svNoWalk(()=>{
   W(ctx.x||0,(ctx.y == null ? .04 : ctx.y),ctx.z||0,ctx.ry||0,()=>{
    for(const sx of[-.72,.72]){
     beam('bamboo',[sx,0,-.32],[sx,.72,0],.05,P('bamboo'));
     beam('bamboo',[sx,0,.32],[sx,.72,0],.05,P('bamboo'));
    }
    /* Inverted narrow outrigger float resting on racks */
    beam('hull',[-1.05,.72,0],[1.05,.74,0],.16,P('mahogany'),true,8,.08);
   });
  });
 };
 D.amphora_and_barnacles=ctx=>{
  svNoWalk(()=>{
   W(ctx.x||0,(ctx.y == null ? .04 : ctx.y),ctx.z||0,ctx.ry||0,()=>{
    for(const [ax,az] of[[-.28,0],[.24,.14],[0,-.24]]){
     lathe('marrTile',ax,az,[[.06,0],[.17,.26],[.13,.48],[.07,.62],[.09,.68]],10,P('marrCoral'));
    }
    cone('hkBarn',.38,0,-.18,.20,.22,P('hykBarnacle'),7);
   });
  });
 };
 D.capstan_and_anchor=ctx=>{
  W(ctx.x||0,(ctx.y == null ? .04 : ctx.y),ctx.z||0,ctx.ry||0,()=>{
   prCapstanRig(-.45,0,0);
   prKedgeAnchor(.58,0,.08,.4,.85);
  });
 };

 return D;
})();

/* 3D Cross-Kit Accent Graft Drawer for G.awning, G.window, G.parapet, G.yard */
function prDrawGrafts(H,spec){
 const grafts=H&&H.grafts?H.grafts:null;
 if(!grafts)return;
 const keys=Object.keys(grafts);
 if(!keys.length)return;
 const s=spec||{};
 const zF=s.zFront==null?3.0:s.zFront;
 const yBase=s.yBase==null?.5:s.yBase;
 const yEave=s.yEave==null?3.6:s.yEave;
 const hw=Math.max(1.4,(s.wMain==null?8:s.wMain)*.36);

 svNoWalk(()=>{
  /* G.awning */
  if(grafts['G.awning']){
   const g=grafts['G.awning'];
   if(g.indexOf('hyk_ring_sail_canopy')>=0){
    prPatchedSailAwning(0,yEave-.35,zF+.04,0,3.4,1.35,{motif:'hykkousoi',patches:1,seed:H.seed});
   }else if(g.indexOf('pandanus_outrigger_hood')>=0){
    PIRMOD_DRAW.outrigger_veranda({x:0,y:yBase,z:zF+.04,w:3.4,d:1.15});
   }else if(g.indexOf('bowsprit_lantern_boom')>=0){
    prBowspritBoom(0,yEave-.20,zF+.04,0,1.65,{lit:H.style.lit,sulfur:H.style.sulfur});
   }else if(g.indexOf('blast_visor')>=0){
    psurf('iron',(u,v)=>[(u-.5)*3.0,lerp(yEave-.28,yEave-.52,v),zF+v*1.05],3,2,P('iron'),{up:true});
   }else{
    /* orange_awning / patched_tanja_sail */
    prPatchedSailAwning(0,yEave-.35,zF+.04,0,3.2,1.30,{motif:'marr',patches:2,seed:H.seed});
   }
  }
  /* G.window */
  if(grafts['G.window']){
   const g=grafts['G.window'];
   for(const sx of[-1,1]){
    if(g.indexOf('reja_belly')>=0){
     PIRMOD_DRAW.marr_reja_window({x:sx*hw,y:yBase+.92,z:zF+.04,w:.88,h:1.05});
    }else if(g.indexOf('barnacle_sponge_oculus')>=0){
     PIRMOD_DRAW.hyk_shell_porthole({x:sx*hw,y:yBase+.92,z:zF+.04,w:.85,h:.85});
    }else if(g.indexOf('ships_wheel_oculus')>=0){
     prShipsWheelOculus(sx*hw,yBase+1.38,zF+.05,0,.44,{lit:H.style.lit});
    }else{
     prGunportShutter(sx*hw,yBase+.95,zF+.04,0,.85,.85,{swivel:false});
    }
   }
  }
  /* G.parapet */
  if(grafts['G.parapet']){
   const g=grafts['G.parapet'];
   if(g.indexOf('ceramic_urn')>=0){
    PIRMOD_DRAW.azulejo_parapet_urns({x:0,y:yEave+.06,z:zF-.22});
   }else if(g.indexOf('bone_rib_finial')>=0){
    PIRMOD_DRAW.hyk_conch_nacre_spire({x:0,y:yEave+.06,z:zF-.22});
   }else if(g.indexOf('gonjong_moon_horn')>=0){
    prWhiteMoonDisc(0,yEave+.42,zF+.06,0,.38);
   }else if(g.indexOf('lantaka_swivel_rail')>=0){
    prLantakaSwivel(hw*.8,yEave+.04,zF-.18,.15);
   }else{
    cone('hull',0,yEave+.06,zF-.20,.55,.68,P('mahogany'),6);
   }
  }
  /* G.yard */
  if(grafts['G.yard']){
   const g=grafts['G.yard'];
   const yx=-hw*1.02,yz=zF+1.05;
   if(g.indexOf('pearl_sconce_amphorae')>=0){
    PIRMOD_DRAW.amphora_and_barnacles({x:yx,y:.04,z:yz});
   }else if(g.indexOf('outrigger_float_rack')>=0){
    PIRMOD_DRAW.outrigger_canoe_rack({x:yx,y:.04,z:yz});
   }else{
    PIRMOD_DRAW.grog_casks_and_rope({x:yx,y:.04,z:yz});
   }
  }
 });
}

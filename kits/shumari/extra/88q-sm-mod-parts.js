/* prefix: sm */
/* ================================================================= SHUMARI: modular parts, regional Doriyan details & Dalab grafts (88q)
   [draw]. Built directly on src/40-sm-kit.js & src/41-sm-dome.js (smPlinth, smHollowAblaq, smPishtaq, smDrum, smDome,
   smLacquerBay, smParapet, smSocket, smCompoundStair, smSabilGrille, smQamariyya, smChimney, smHumanDoor, smGiantPortal).
   Provides:
     - SMMOD_DRAW[partId](c): socketed drawers for every part in SMMOD.PARTS;
     - smModDressMasonry, smModRoof, smModDomeUnit, smModPortal, smModWindowOpen, smModGallery, smModChimneys,
       smModFountain, smModSockets, smModTowerTurrets;
     - smDrawGrafts(H, ctx): 3D cross-kit accent drawer for South-Dalab border grafts
       ('dalab:biolum_coldlamp' and 'dalab:hedgerow_planter'). */

if(typeof smDomeValid==='function'){
 const _smPrevDomeValid=smDomeValid;
 smDomeValid=function(rec){
  if(rec&&rec.doriyan&&rec.style==='spiral'){
   return _smPrevDomeValid(Object.assign({},rec,{key:'sm_doriyan_stele'}));
  }
  return _smPrevDomeValid(rec);
 };
}

function smModWallMode(masonry){
 return(masonry==='ablaq_two'||masonry==='ablaq_crimson')?'ablaq':'basalt';
}

/* Dress the four masonry modes (basalt_rubble, kars_quoins, ablaq_two, ablaq_crimson + Sumaru-kattu frieze) */
function smModDressMasonry(w,d,y0,h,H){
 const mas=H.slots.masonry,hw=w*.5,hd=d*.5;
 /* under a house dress (40-sm-kit.js smDressPick, owner 2026-12-22) the quoins are the trim stone and the ablaq belts
    are left off: a poor or middle house is one body colour with a little trim */
 const D=smDress();
 svNoWalk(()=>{
  if(mas==='basalt_rubble'){
   const S=smStone('body','rubble','rubble');
   box(S.mk,0,y0+.06,0,w+.05,.24,d+.05,S.col);
  }else if(mas==='kars_quoins'){
   const nq=Math.max(4,Math.round(h/.52)),qh=h/nq;
   for(let i=0;i<nq;i++){
    if(i%2!==0)continue;
    const yy=y0+i*qh+.02;
    const qw=.44,qd=.30;
    for(const sx of[-1,1])for(const sz of[-1,1]){
     const a=smStone('trim','travertine','travertine');
     box(a.mk,sx*(hw-.14),yy,sz*(hd-.06),qw,qh*.86,qd,a.col);
     const b=smStone('trim','travertine','travShade');
     box(b.mk,sx*(hw-.06),yy,sz*(hd-.14),qd,qh*.86,qw,b.col);
    }
   }
  }else if(D){
   /* no belts on a dressed house */
  }else if(mas==='ablaq_two'){
   box('travertine',0,y0+h*.52,0,w+.06,.16,d+.06,P('travertine'));
  }else if(mas==='ablaq_crimson'){
   box('ironstone',0,y0+Math.min(1.65,h*.32),0,w+.07,.18,d+.07,P('ironstone'));
   box('ironstone',0,y0+h-.62,0,w+.07,.16,d+.07,P('ironstone'));
   if(H.style.kattuFrieze){
    box('frieze_kattu',0,y0+h-.44,0,w+.08,.30,d+.08,0xffffff);
   }
  }
 });
}

/* Build window opening descriptors for smHollowAblaq according to H.slots.window */
function smModWindowOpen(x,y,H,o){
 const opt=o||{};
 const wk=H.slots.window;
 if(wk==='slit_lancet'){
  return{x,y,w:opt.w==null?.54:opt.w,h:opt.h==null?1.18:opt.h,kind:'window',glassKind:opt.glassKind||'smoked',bars:true,jali:false};
 }
 if(wk==='doriyan_wide_arch'){
  return{x,y,w:opt.w==null?1.36:opt.w,h:opt.h==null?1.68:opt.h,kind:'window',glassKind:'lit',bars:false,jali:false};
 }
 if(wk==='qamariyya_triplet'){
  return{x,y,w:opt.w==null?1.24:opt.w,h:opt.h==null?1.62:opt.h,kind:'window',glassKind:'lit',bars:false,jali:true};
 }
 return{x,y,w:opt.w==null?1.08:opt.w,h:opt.h==null?1.48:opt.h,kind:'window',glassKind:'lit',bars:!!opt.bars,jali:true};
}

/* Accent overlay on facade windows (1-over-2 qamariyya bullseye triplets or Doriyan cedar shutters + travertine arch) */
function smModWindowTrim(x,y,z,ry,H,o){
 const opt=o||{};
 const wk=H.slots.window;
 if(wk==='qamariyya_triplet'){
  const h=opt.h==null?1.62:opt.h;
  W(x,y+h+.20,z,ry==null?0:ry,()=>{
   smQamariyya(-.22,0,.02,.15,0,false);
   smQamariyya(.22,0,.02,.15,0,false);
   smQamariyya(0,.26,.02,.14,0,false);
  });
 }else if(wk==='doriyan_wide_arch'){
  const w=opt.w==null?1.36:opt.w,h=opt.h==null?1.68:opt.h;
  W(x,y,z,ry==null?0:ry,()=>{
   svNoWalk(()=>{
    W(0,h-.04,.04,0,()=>smAblaqArch(w+.36,.54,.24,{openW:w-.06,springY:.04,voussoirs:9}));
    for(const sx of[-1,1]){
     box('cedar',sx*(w*.5+.14),.08,.06,.24,h-.16,.04,P('cedar'));
    }
   });
  });
 }
}

/* Roof & eave drawer for locked slot F.roof ('lime_parapet' | 'blade_shurafat' | 'doriyan_tile_eave') */
function smModRoof(w,d,y,H,o){
 const opt=o||{};
 const rf=H.slots['F.roof'];
 const hole=opt.hole||null;
 const skipFrontW=opt.skipFrontW==null?0:opt.skipFrontW;
 if(rf==='lime_parapet'){
  svWell('paving',0,y-.24,0,w+.08,.24,d+.08,P('paving'),hole,{walk:false});
  svNoWalk(()=>{
   box('basalt',0,y,0,w+.16,.28,d+.16,P('basaltDark'));
   box('tuff',0,y+.04,0,w-.24,.26,d-.24,P('tuff'));
  });
  return;
 }
 if(rf==='doriyan_tile_eave'){
  /* Assimilated lowland Doriyan / South-Dalab overhanging timber-corbelled pitched slate/tile eaves */
  svWell('paving',0,y-.24,0,w,.24,d,P('paving'),hole,{walk:false});
  svWell('travertine',0,y-.29,0,w-.5,.05,d-.5,P('ashlar'),hole,{walk:false});
  const ov=.52,hw=w*.5,hd=d*.5,rise=.64;
  svNoWalk(()=>{
   box('travertine',0,y-.04,0,w+.18,.18,d+.18,P('travertine'));
   /* Projecting cedar eave rafter tails around perimeter */
   const nx=Math.max(4,Math.round(w/.95));
   for(let i=0;i<=nx;i++){
    const px=-hw+i*(w/nx);
    if(!(skipFrontW>0&&Math.abs(px)<skipFrontW*.5+.1)){
     beam('cedar',[px,y-.06,hd-.05],[px,y-.14,hd+ov],.055,P('cedar'),false,0,.07);
    }
    beam('cedar',[px,y-.06,-hd+.05],[px,y-.14,-hd-ov],.055,P('cedar'),false,0,.07);
   }
   const nz=Math.max(4,Math.round(d/.95));
   for(let j=1;j<nz;j++){
    const pz=-hd+j*(d/nz);
    beam('cedar',[hw-.05,y-.06,pz],[hw+ov,y-.14,pz],.055,P('cedar'),false,0,.07);
    beam('cedar',[-hw+.05,y-.06,pz],[-hw-ov,y-.14,pz],.055,P('cedar'),false,0,.07);
   }
   /* Four-sided hipped overhanging tile eave skirt framing flat central terrace/dome platform */
   const inX=Math.max(.8,hw-.95),inZ=Math.max(.8,hd-.95);
   const eY=y-.10,tY=y+rise;
   psurf('slate',(u,v)=>[lerp(-(hw+ov),hw+ov,u)*lerp(1,inX/(hw+ov),v),lerp(eY,tY,v),lerp(hd+ov,inZ,v)],4,2,P('slate'));
   psurf('slate',(u,v)=>[lerp(hw+ov,-(hw+ov),u)*lerp(1,inX/(hw+ov),v),lerp(eY,tY,v),lerp(-(hd+ov),-inZ,v)],4,2,P('slate'));
   psurf('slate',(u,v)=>[lerp(hw+ov,inX,v),lerp(eY,tY,v),lerp(hd+ov,-(hd+ov),u)*lerp(1,inZ/(hd+ov),v)],4,2,P('slate'));
   psurf('slate',(u,v)=>[lerp(-(hw+ov),-inX,v),lerp(eY,tY,v),lerp(-(hd+ov),hd+ov,u)*lerp(1,inZ/(hd+ov),v)],4,2,P('slate'));
   svWell('travertine',0,tY-.08,0,inX*2+.16,.12,inZ*2+.16,P('travShade'),hole,{walk:false});
  });
  return;
 }
 smParapet(w,d,y,{hole,skipFrontW});
}

/* Pointed Mamluk qubba dome + Turkish-triangle vs stalactite muqarnas transition shoulder + 1-over-2 qamariyya drum */
function smModDomeUnit(dSpec,roofY,H){
 const span=rModSpan(dSpec.span);
 const transH=Math.max(1.45,dSpec.span*.28);
 const clerH=Math.max(1.10,dSpec.span*.20);
 const nWin=dSpec.span>=5.2?12:8;
 const drum=smDrum(dSpec.cx,roofY,dSpec.cz,span,{
  domeD:dSpec.span,
  transH,
  clerH,
  hollow:true,
  windows:nWin
 });
 if(H.slots.shoulder==='muqarnas_tier'){
  /* Additional projecting stalactite muqarnas corbel courses over the transition shoulder */
  W(dSpec.cx,roofY+transH-.34,dSpec.cz,0,()=>{
   const octR=dSpec.span*.5+.28;
   const faceW=2*octR*Math.tan(PI/8);
   for(let k=0;k<8;k++){
    W(0,0,0,k*PI*.25,()=>smMuqarnasRow(0,0,octR-.08,faceW,.30,.20,0,2));
   }
  });
 }
 const rec=smDome(dSpec.cx,drum.topY,dSpec.cz,drum.domeD,{
  style:dSpec.style,
  hand:dSpec.hand,
  h:dSpec.h,
  ribs:dSpec.span>=5.2?20:18,
  turns:.44,
  hollow:true,
  friezeMk:H.style.kattuFrieze?'frieze_kattu':'frieze'
 });
 if(H.style.lowland&&rec)rec.doriyan=true;
 return rec;
}
function rModSpan(domeD){return+(domeD*1.20).toFixed(2);}

/* Entrance portal drawer for locked slot portal */
function smModPortal(x,y0,z,ry,H,o){
 const opt=o||{};
 const pk=H.slots.portal,F=H.frame;
 const front=opt.front!==false;
 if(pk==='giant_pishtaq'||pk==='kattu_pishtaq'){
  const P0=F.pishtaq||{w:5.6,h:8.4,d:1.25};
  W(x,y0,z,ry==null?0:ry,()=>{
   smPishtaq(0,0,0,{
    w:P0.w,
    h:P0.h,
    d:P0.d,
    doorW:F.doorW,
    doorH:F.doorH,
    giant:true,
    hollow:true,
    sockets:false,
    doorName:opt.name||'mod-sword-pishtaq'
   });
   if(pk==='kattu_pishtaq'){
    svNoWalk(()=>box('frieze_kattu',0,F.doorH+.42,.20,F.doorW+1.02,.36,.34,0xffffff));
   }
  });
  return;
 }
 if(pk==='gedu_basalt_portal'){
  smGiantPortal(x,y0,z,ry,F.doorW,F.doorH,{
   mk:'timber',
   col:0x4a3323,
   style:'banded',
   kattu:false,
   front,
   name:opt.name||'mod-gedu-portal'
  });
  return;
 }
 if(pk==='doriyan_arcade_door'){
  smHumanDoor(x,y0,z,ry,F.doorW,F.doorH,{
   mk:'cedar',
   col:0x6e472b,
   style:'banded',
   arch:true,
   front,
   name:opt.name||'mod-doriyan-door'
  });
  W(x,y0,z,ry==null?0:ry,()=>{
   svNoWalk(()=>{
    const hw=F.doorW*.5+.34;
    for(const sx of[-1,1]){
     cyl('travertine',sx*hw,0,.18,.11,F.doorH+.18,P('travertine'),10,null,false);
     box('bronzeCast',sx*hw,F.doorH+.18,.18,.26,.10,.26,P('bronze'));
     beam('cedar',[sx*hw,F.doorH-.12,.16],[sx*hw,F.doorH+.24,.78],.065,P('cedar'));
    }
    psurf('slate',(u,v)=>[lerp(-(hw+.24),hw+.24,u),lerp(F.doorH+.56,F.doorH+.24,v),lerp(.06,.86,v)],3,2,P('slate'));
   });
  });
  return;
 }
 if(pk==='basalt_lintel_door'){
  smHumanDoor(x,y0,z,ry,F.doorW,F.doorH,{
   mk:'timber',
   col:0x4a3323,
   style:'plank',
   arch:false,
   front,
   name:opt.name||'mod-basalt-door'
  });
  return;
 }
 smHumanDoor(x,y0,z,ry,F.doorW,F.doorH,{
  mk:'lacquer',
  col:0xa83031,
  style:'banded',
  arch:true,
  front,
  name:opt.name||'mod-ablaq-door'
 });
}

/* Upper winter gallery / kuttab / Doriyan travertine arcaded loggia */
function smModGallery(x,y0,z,w,h,d,ry,H){
 const gk=H.slots.gallery;
 if(gk==='gallery_none')return;
 if(gk==='crimson_mashrabiya'){
  smLacquerBay(x,y0,z,w,h,d,{ry:ry==null?0:ry,glassKind:'lit',solid:false});
  return;
 }
 if(gk==='crimson_kuttab'){
  W(x,y0,z,ry==null?0:ry,()=>{
   svNoWalk(()=>{
    const nb=Math.max(3,Math.round(w/.9)+1);
    for(let i=0;i<nb;i++){
     const bx=-w*.5+.16+i*((w-.32)/(nb-1));
     beam('lacquer',[bx,-.46,.04],[bx,0,d-.06],.10,P('lacquer'),false,0,.12);
    }
    box('lacquer',0,-.05,d*.5,w+.12,.10,d+.08,P('lacquer'));
    box('jali',0,.05,d-.04,w-.12,.86,.03,P('travertine'));
    box('lacquer',0,.91,d-.04,w+.06,.08,.10,P('lacquer'));
    const np=Math.max(3,Math.round(w/1.15)+1);
    for(let i=0;i<np;i++){
     const px=-w*.5+.10+i*((w-.20)/(np-1));
     cyl('lacquer',px,.05,d-.06,.065,h-.32,P('lacquer'),8,null,false);
     box('bronzeCast',px,h-.32,d-.06,.18,.10,.18,P('bronze'));
    }
    box('lacquer',0,h-.22,d*.5,w+.18,.16,d+.14,P('lacquer'));
    psurf('slate',(u,v)=>[lerp(-(w*.5+.22),w*.5+.22,u),lerp(h-.04,h+.38,1-v),lerp(d+.24,0,1-v)],4,2,P('slate'));
   });
   windowAt(0,.2,d,0,w,h-.3,y0+.2);
  });
  return;
 }
 if(gk==='doriyan_travertine_loggia'){
  /* Wider travertine/plaster arcaded lowland loggia with overhanging timber-and-tile hood */
  W(x,y0,z,ry==null?0:ry,()=>{
   svNoWalk(()=>{
    const nb=Math.max(3,Math.round(w/.95)+1);
    for(let i=0;i<nb;i++){
     const bx=-w*.5+.18+i*((w-.36)/(nb-1));
     beam('cedar',[bx,-.44,.04],[bx,0,d-.04],.10,P('cedar'),false,0,.12);
    }
    box('travertine',0,-.06,d*.5,w+.14,.12,d+.10,P('travertine'));
    box('jali',0,.06,d-.05,w-.16,.84,.03,P('travertine'));
    box('travertine',0,.90,d-.05,w+.08,.08,.14,P('travShade'));
    const nArch=Math.max(2,Math.round(w/1.35));
    const aw=w/nArch;
    for(let i=0;i<=nArch;i++){
     const px=-w*.5+i*aw;
     cyl('ashlar',px,.06,d-.06,.075,h-.68,P('ashlar'),10,null,false);
     box('bronzeCast',px,h-.62,d-.06,.20,.09,.20,P('bronze'));
    }
    for(let i=0;i<nArch;i++){
     W(-w*.5+(i+.5)*aw,h-.54,d-.06,0,()=>smAblaqArch(aw,.42,.18,{openW:aw-.20,springY:.04,voussoirs:7}));
    }
    psurf('slate',(u,v)=>[lerp(-(w*.5+.28),w*.5+.28,u),lerp(h+.34,h-.08,v),lerp(0,d+.34,v)],4,2,P('slate'));
   });
   windowAt(0,.2,d,0,w,h-.3,y0+.2);
  });
 }
}

/* Octagonal basalt thermal-mass stove stacks */
function smModChimneys(M,roofY,H){
 const ck=H.slots.chimney;
 const r=H.frame.giant?.38:.33;
 const h=H.frame.giant?2.20:1.95;
 const zBack=M.cz-M.d*.5+.95;
 if(ck==='twin_basalt_stack'){
  smChimney(M.cx-(M.w*.5-1.15),roofY,zBack,h,{r});
  smChimney(M.cx+(M.w*.5-1.15),roofY,zBack,h-.15,{r:r*.92});
 }else{
  smChimney(M.cx+H.frame.chir*(M.w*.5-1.15),roofY,zBack,h,{r});
 }
}

/* Corner bronze sabil fountain niche or courtyard snowmelt cistern */
function smModFountain(ctx,H){
 const fk=H.slots.fountain;
 if(fk==='corner_bronze_sabil'&&ctx){
  smSabilGrille(ctx.x,ctx.y,ctx.z,ctx.ry==null?0:ctx.ry,ctx.w==null?2.05:ctx.w,ctx.h==null?2.38:ctx.h);
 }else if(fk==='court_snowmelt_basin'&&ctx){
  W(ctx.x,ctx.y,ctx.z,0,()=>{
   svNoWalk(()=>{
    cyl('basalt',0,.02,0,.96,.48,P('basaltDark'),8,.92,false);
    cyl('travertine',0,.50,0,1.02,.10,P('travertine'),8,.98,false);
    cyl('paving',0,.42,0,.80,.06,P('glass'),8,null,false);
    cyl('bronzeCast',0,.44,0,.11,.42,P('bronze'),10,.07,false);
   });
  });
 }
}

/* Culture-neutral exterior bronze sockets */
function smModSockets(x,y,z,spanW,H){
 const sk=H.slots.socket;
 if(sk==='socket_none')return;
 const kind=sk==='regiment_banner_pair'?'banner':'shield';
 const sc=H.frame.giant?1.08:.80;
 for(const sx of[-1,1]){
  smSocket(kind,x+sx*spanW*.5,y,z,0,{scale:sc});
 }
}

/* Corbelled corner turrets for kars_tower_house */
function smModTowerTurrets(M,roofY,H){
 const hw=M.w*.5,hd=M.d*.5,tr=.78,th=2.15;
 svNoWalk(()=>{
  for(const sx of[-1,1])for(const sz of[-1,1]){
   const tx=M.cx+sx*(hw-.12),tz=M.cz+sz*(hd-.12);
   W(tx,roofY-1.05,tz,Math.atan2(sx,sz),()=>{
    smMuqarnasRow(0,0,.18,1.15,.52,.32,0,3);
    cyl('basalt',0,.52,0,tr,th,P('basaltDark'),8,tr*.96,false);
    cyl('travertine',0,.52+th*.55,0,tr*1.04,.12,P('travertine'),8,tr*1.04,false);
    box('iron',0,.52+th*.32,tr-.04,.14,.48,.10,P('iron'));
    if(H.style.lowland){
     cone('slate',0,.52+th,0,tr*1.18,1.25,P('slate'),8);
    }else{
     cone('basalt',0,.52+th,0,tr*1.06,1.35,P('basalt'),8);
    }
    sph('bronzeCast',0,.52+th+1.38,0,.10,P('bronze'),1.1,8);
   });
  }
 });
}

/* 3D graft drawer for South-Dalab border accents (dalab:biolum_coldlamp, dalab:hedgerow_planter) */
function smDrawGrafts(H,ctx){
 if(!H||!H.grafts||!ctx)return 0;
 const G=H.grafts,ks=Object.keys(G).sort();
 if(!ks.length)return 0;
 let drawn=0;
 for(let i=0;i<ks.length;i++){
  const sl=ks[i],id=G[sl];
  if(id==='dalab:biolum_coldlamp'&&ctx.door){
   const d=ctx.door,ry=d.ry==null?0:d.ry;
   const side=H.frame.chir;
   const offX=side*((d.w==null?1.4:d.w)*.5+.52);
   const ly=(d.y==null?0:d.y)+Math.min(2.65,(d.h==null?2.25:d.h)*.78);
   W(d.x,ly,d.z,ry,()=>{
    svNoWalk(()=>{
     box('bronzeCast',offX,0,.04,.14,.20,.10,P('bronzeDark'));
     beam('iron',[offX,.06,.06],[offX,.14,.36],.024,P('iron'),true,6);
     cyl('bronzeCast',offX,-.22,.36,.13,.05,P('bronze'),8,.10,false);
     const gk=svGlass('stained',{color:0x4ad8b4});
     cyl(gk,offX,-.17,.36,.105,.24,0xffffff,10,.095,false);
     sph('glow',offX,-.06,.36,.065,0x6cf2cf,1.15,8);
     for(let k=0;k<4;k++){
      const a=k*PI*.5+PI*.25;
      pole('iron',[offX+Math.cos(a)*.115,-.18,.36+Math.sin(a)*.115],[offX+Math.cos(a)*.105,.08,.36+Math.sin(a)*.105],.010,P('iron'),5);
     }
     cone('bronzeCast',offX,.07,.36,.15,.11,P('bronzeDark'),8);
    });
    haloAt(offX,-.05,.36,0x5ce6c0,false);
   });
   drawn++;
  }else if(id==='dalab:hedgerow_planter'&&ctx.yard){
   const yd=ctx.yard,ry=yd.ry==null?0:yd.ry;
   W(yd.x,yd.y==null?0:yd.y,yd.z,ry,()=>{
    svNoWalk(()=>{
     /* Woven living-hedgerow wattle & basalt kerb trough with luminescent Dalab herbs */
     box('rubble',0,0,0,1.72,.14,.68,P('rubble'));
     box('timber',0,.14,0,1.64,.30,.60,P('timber'));
     for(const sz of[-1,1]){
      for(let r=0;r<3;r++){
       beam('cedar',[-.78,.18+r*.09,sz*.31],[.78,.18+r*.09,sz*.31],.020,P('cedar'),false,5);
      }
     }
     box('earth',0,.40,0,1.52,.06,.48,P('earth'));
     for(let k=-2;k<=2;k++){
      const hx=k*.31;
      sph('thatch',hx,.58,(k%2)*.04,.24,k%2===0?0x3d6d38:0x4c7e42,1.15,8);
      sph('glow',hx+.05,.74,(k%2)*-.04,.042,0x72f5c8,1.0,6);
     }
    });
   });
   drawn++;
  }
 }
 return drawn;
}

const SMMOD_DRAW={
 basalt_rubble:c=>smModDressMasonry(c.w||6,c.d||6,c.y||0,c.h||3,c.H),
 kars_quoins:c=>smModDressMasonry(c.w||6,c.d||6,c.y||0,c.h||3,c.H),
 ablaq_two:c=>smModDressMasonry(c.w||6,c.d||6,c.y||0,c.h||3,c.H),
 ablaq_crimson:c=>smModDressMasonry(c.w||6,c.d||6,c.y||0,c.h||3,c.H),
 lime_parapet:c=>smModRoof(c.w||6,c.d||6,c.y||3,c.H,c),
 blade_shurafat:c=>smModRoof(c.w||6,c.d||6,c.y||3,c.H,c),
 doriyan_tile_eave:c=>smModRoof(c.w||6,c.d||6,c.y||3,c.H,c),
 dome_none:()=>{},
 qubba_spiral_pos:c=>smModDomeUnit(c.dSpec||{cx:0,cz:0,span:4.4,h:3.6,style:'spiral',hand:1},c.y||4,c.H),
 qubba_spiral_neg:c=>smModDomeUnit(c.dSpec||{cx:0,cz:0,span:4.4,h:3.6,style:'spiral',hand:-1},c.y||4,c.H),
 qubba_carved:c=>smModDomeUnit(c.dSpec||{cx:0,cz:0,span:4.4,h:3.6,style:'carved',hand:0},c.y||4,c.H),
 twin_qubba_spiral_pos:c=>{
  smModDomeUnit({cx:-2.6,cz:0,span:4.2,h:3.45,style:'spiral',hand:1},c.y||5,c.H);
  smModDomeUnit({cx:2.6,cz:0,span:4.2,h:3.45,style:'spiral',hand:1},c.y||5,c.H);
 },
 twin_qubba_spiral_neg:c=>{
  smModDomeUnit({cx:-2.6,cz:0,span:4.2,h:3.45,style:'spiral',hand:-1},c.y||5,c.H);
  smModDomeUnit({cx:2.6,cz:0,span:4.2,h:3.45,style:'spiral',hand:-1},c.y||5,c.H);
 },
 twin_qubba_carved:c=>{
  smModDomeUnit({cx:-2.6,cz:0,span:4.2,h:3.45,style:'carved',hand:0},c.y||5,c.H);
  smModDomeUnit({cx:2.6,cz:0,span:4.2,h:3.45,style:'carved',hand:0},c.y||5,c.H);
 },
 shoulder_none:()=>{},
 turkish_tri:c=>smMuqarnasRow(c.x||0,c.y||3,c.z||0,c.w||2.4,.36,.22,c.ry||0,3),
 muqarnas_tier:c=>smMuqarnasRow(c.x||0,c.y||3,c.z||0,c.w||2.4,.44,.26,c.ry||0,4),
 drum_none:()=>{},
 qamariyya_1over2:c=>{
  smQamariyya((c.x||0)-.24,c.y||2,c.z||0,.16,c.ry||0,false);
  smQamariyya((c.x||0)+.24,c.y||2,c.z||0,.16,c.ry||0,false);
  smQamariyya(c.x||0,(c.y||2)+.28,c.z||0,.15,c.ry||0,false);
 },
 basalt_lintel_door:c=>smModPortal(c.x||0,c.y||0,c.z||0,c.ry||0,c.H,c),
 ablaq_arch_door:c=>smModPortal(c.x||0,c.y||0,c.z||0,c.ry||0,c.H,c),
 doriyan_arcade_door:c=>smModPortal(c.x||0,c.y||0,c.z||0,c.ry||0,c.H,c),
 gedu_basalt_portal:c=>smModPortal(c.x||0,c.y||0,c.z||0,c.ry||0,c.H,c),
 giant_pishtaq:c=>smModPortal(c.x||0,c.y||0,c.z||0,c.ry||0,c.H,c),
 kattu_pishtaq:c=>smModPortal(c.x||0,c.y||0,c.z||0,c.ry||0,c.H,c),
 slit_lancet:c=>smModWindowTrim(c.x||0,c.y||1.2,c.z||0,c.ry||0,c.H,c),
 jali_arch_win:c=>smModWindowTrim(c.x||0,c.y||1.2,c.z||0,c.ry||0,c.H,c),
 qamariyya_triplet:c=>smModWindowTrim(c.x||0,c.y||1.2,c.z||0,c.ry||0,c.H,c),
 doriyan_wide_arch:c=>smModWindowTrim(c.x||0,c.y||1.2,c.z||0,c.ry||0,c.H,c),
 gallery_none:()=>{},
 crimson_mashrabiya:c=>smModGallery(c.x||0,c.y||3.6,c.z||0,c.w||3.2,c.h||2.4,c.d||.9,c.ry||0,c.H),
 crimson_kuttab:c=>smModGallery(c.x||0,c.y||3.6,c.z||0,c.w||3.2,c.h||2.4,c.d||.9,c.ry||0,c.H),
 doriyan_travertine_loggia:c=>smModGallery(c.x||0,c.y||3.6,c.z||0,c.w||3.4,c.h||2.5,c.d||.95,c.ry||0,c.H),
 oct_basalt_stack:c=>smModChimneys(c.M||{cx:0,cz:0,w:6,d:6},c.y||4,c.H),
 twin_basalt_stack:c=>smModChimneys(c.M||{cx:0,cz:0,w:8,d:8},c.y||4,c.H),
 fountain_none:()=>{},
 corner_bronze_sabil:c=>smModFountain({x:c.x||0,y:c.y||0,z:c.z||0,ry:c.ry||0,w:2.05,h:2.38},c.H),
 court_snowmelt_basin:c=>smModFountain({x:c.x||0,y:c.y||0,z:c.z||0},c.H),
 socket_none:()=>{},
 bronze_shield_pair:c=>smModSockets(c.x||0,c.y||2.5,c.z||0,c.spanW||3.2,c.H),
 regiment_banner_pair:c=>smModSockets(c.x||0,c.y||3.5,c.z||0,c.spanW||4.4,c.H)
};

if(typeof module!=='undefined'){
 module.exports={
  SMMOD_DRAW,
  smDrawGrafts,
  smModWallMode,
  smModDressMasonry,
  smModWindowOpen,
  smModWindowTrim,
  smModRoof,
  smModDomeUnit,
  smModPortal,
  smModGallery,
  smModChimneys,
  smModFountain,
  smModSockets,
  smModTowerTurrets
 };
}

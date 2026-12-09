/* prefix: vr */
// ================================================================= VRIVOLCI HYBRID EMBLEMS, DEFACED-EYE LINTELS & GAULISH OVERLAY
// Chiselled-out Dalab Eye & Voth Sun-Diamond bosses recarved with clockwise (+1) spirals & snapped iron shackles,
// Freedman's Torc crests, dual-script Ogham + folk-letter steles, and oversized Gaulish tartan banners.

/* Clockwise (+1) bronze/gold spirla relief boss, recorded in VR_SPIRALS */
function vrSpiralBoss(x,y,z,ry,R,o){
 const opt=o||{};
 const hand=opt.hand==null?1:opt.hand;
 const turns=opt.turns==null?2.2:opt.turns;
 const steps=opt.steps==null?22:opt.steps;
 const mk=opt.mk||'bronze';
 const col=opt.col==null?P(mk==='gold'?'gold':(mk==='travertine'?'travertine':'bronze')):opt.col;
 const tubeR=opt.tubeR==null?Math.max(.018,R*.070):opt.tubeR;
 const pts=vrSpiralPoints(R,turns,steps,hand);
 W(x,y,z,ry==null?0:ry,()=>{
  svNoWalk(()=>{
   if(opt.backing!==false){
    WX(0,0,-.020,0,PI*.5,0,()=>cyl(opt.backMk||'triskele',0,0,0,R*1.12,.04,P('basaltDark'),16,null,false));
    ring(mk,0,0,.010,R*1.08,tubeR*.85,col,0,PI*.5,0,16);
   }
   for(let i=0;i<pts.length-1;i++){
    const a=pts[i],b=pts[i+1];
    pole(mk,[a.x,a.y,.024],[b.x,b.y,.024],tubeR*(1-.18*(1-a.u)),col,6);
   }
   sph(mk,pts[0].x,pts[0].y,.028,tubeR*1.35,col,1,8);
  });
 });
 if(!PLACE_DRY&&typeof CURKEY!=='undefined'&&CURKEY){
  VR_SPIRALS.push({key:CURKEY,hand,r:R,turns});
 }
}

/* Open-ended Freedman's Torc mounted over portals, gables, and council thrones */
function vrTorcBoss(x,y,z,ry,R,o){
 const opt=o||{};
 const mk=opt.mk||'gold';
 const col=opt.col==null?P(mk==='gold'?'gold':'bronze'):opt.col;
 const rTube=Math.max(.020,R*.095);
 W(x,y,z,ry==null?0:ry,()=>{
  svNoWalk(()=>{
   const n=16;
   for(let i=0;i<n;i++){
    const a0=PI*.68+(i/n)*(TAU-PI*.36);
    const a1=PI*.68+((i+1)/n)*(TAU-PI*.36);
    pole(mk,[Math.cos(a0)*R,Math.sin(a0)*R,.02],[Math.cos(a1)*R,Math.sin(a1)*R,.02],rTube,col,6);
   }
   for(const a of [PI*.68,PI*.68+TAU-PI*.36]){
    sph(mk,Math.cos(a)*R,Math.sin(a)*R,.025,rTube*1.65,col,1,8);
   }
  });
 });
}

/* Signature Vrivolci emblem: salvaged Dalab Eye or Voth Sun-Diamond stone plaque with chisel-gouge scars & recarved clockwise spirla + broken shackles */
function vrDefacedEyeBoss(x,y,z,ry,w,h,o){
 const opt=o||{};
 const bw=w==null?1.45:w,bh=h==null?.68:h;
 W(x,y,z,ry==null?0:ry,()=>{
  svNoWalk(()=>{
   /* Recycled Tiwanaku/Dalab stepped lintel tablet */
   box('tuff',0,0,0,bw,bh,.12,P('tuff'));
   box('dalabFret',0,0,.04,bw*.88,bh*.78,.06,P('dalabFret'));
   /* Chisel-gouged scar X struck across the old Dalab Eye oval */
   WX(0,0,.075,0,PI*.5,0,()=>cyl('travertine',0,0,0,bh*.34,.025,P('travShade'),12,null,false));
   WX(0,0,.085,0,0,.32,()=>box('ironstone',0,0,0,bw*.56,.055,.025,P('ironstone')));
   WX(0,0,.085,0,0,-.32,()=>box('ironstone',0,0,0,bw*.56,.055,.025,P('ironstone')));
   /* Gleaming bronze/gold clockwise spirla & open torc nailed directly over the defaced Eye */
   vrSpiralBoss(0,0,.095,0,bh*.32,{mk:'gold',backing:false});
   /* Snapped iron shackle halves flanking the spiral */
   for(const sx of [-1,1]){
    pole('iron',[sx*bw*.36,-.12,.09],[sx*bw*.22,-.04,.09],.024,P('iron'),6);
    ring('iron',sx*bw*.38,-.12,.09,.065,.018,P('iron'),0,0,0,8);
   }
  });
 });
}

/* Dual-script Giant Ogham edge-notched + Dalab painted folk-letter stele (lore/tongues-of-krator.html) */
function vrOghamFolkStele(x,y,z,ry,h,o){
 const opt=o||{};
 const w=opt.w==null?.48:opt.w;
 const seed=(opt.seed==null?81:opt.seed)|0;
 W(x,y,z,ry==null?0:ry,()=>{
  box('basalt',0,0,0,w*1.32,.26,w*1.32,P('basaltDark'));
  /* Battered Dalab-proportioned flood-basalt & salvaged Dalab-fret shaft */
  const shH=Math.max(1.0,h-.48);
  box('basalt',0,.26,0,w,shH,w,P('basalt'));
  svNoWalk(()=>{
   box('dalabFret',0,.26+shH*.42,0,w*1.03,shH*.18,w*1.03,P('dalabFret'));
   W(0,.26+shH,0,PI*.25,()=>cone('chiselled',0,0,0,w*Math.SQRT1_2,.22,P('tuff'),4));
   const zF=w*.51+.01;
   /* Clockwise start & end spirals + enthusiastic Giant-cut Ogham notches along arris */
   vrSpiralBoss(0,.52,zF,0,Math.min(.14,w*.30),{mk:'bronze',backing:false});
   vrSpiralBoss(0,.26+shH-.22,zF,0,Math.min(.14,w*.30),{mk:'gold',backing:false});
   const nG=5;
   for(let g=0;g<nG;g++){
    const gy=.82+g*((shH-.82)/Math.max(1,nG));
    const nS=1+((seed+g*13)%4);
    for(let s=0;s<nS;s++){
     box('bronze',(g%2?1:-1)*w*.16,gy+s*.035,zF,w*.32,.016,.018,P('bronze'));
    }
   }
  });
 });
}

/* Oversized Gaulish checked breacan banner hung from a torc-tipped cedar bar */
function vrBreacanBanner(x,y,z,ry,w,h,o){
 const opt=o||{};
 const bw=w==null?.98:w,bh=h==null?2.25:h;
 W(x,y,z,ry==null?0:ry,()=>{
  svNoWalk(()=>{
   beam('cedar',[-bw*.58,0,.07],[bw*.58,0,.07],.034,P('cedarDark'),true,6);
   for(const sx of [-1,1]){
    sph('bronze',sx*bw*.60,0,.07,.052,P('bronze'),1,8);
   }
   withCloth(clothHang(bh,.07),()=>{
    box('tartan',0,-bh,.07,bw,bh,.020,opt.col==null?P('tartan'):opt.col);
    box('ogham',0,-bh,.075,bw,.18,.022,P('weld'));
   });
  });
 });
}

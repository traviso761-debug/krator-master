/* prefix: tv */
// ================================================================= TALOVOLCI SPIRAL, TRISKELE & OGHAM STAVE TOOLKIT
// Canonical Southern Highlands clockwise (+1) spirla reliefs, La Tene three-spiral triskele medallions, Ogham edge-notched
// stave pillars bookended by start/end clockwise spirals (lore/tongues-of-krator.html), and checked tartan banners.

/* 3D sculpted spiral boss on local XY plane (+Z front), recorded in TV_SPIRALS for verify.py handedness audit */
function tvSpiralBoss(x,y,z,ry,R,o){
 const opt=o||{};
 const hand=opt.hand==null?1:opt.hand;
 const turns=opt.turns==null?2.2:opt.turns;
 const steps=opt.steps==null?22:opt.steps;
 const mk=opt.mk||'bronze';
 const col=opt.col==null?P(mk==='chiselled'?'ashlar':(mk==='gold'?'gold':'bronze')):opt.col;
 const tubeR=opt.tubeR==null?Math.max(.016,R*.068):opt.tubeR;
 const pts=tvSpiralPoints(R,turns,steps,hand);
 W(x,y,z,ry==null?0:ry,()=>{
  svNoWalk(()=>{
   if(opt.backing!==false){
    WX(0,0,-.018,0,PI*.5,0,()=>cyl(opt.backMk||'chiselled',0,0,0,R*1.12,.036,opt.backCol==null?P('ashlarShade'):opt.backCol,16,null,false));
    ring(mk,0,0,.008,R*1.08,tubeR*.85,col,0,PI*.5,0,16);
   }
   for(let i=0;i<pts.length-1;i++){
    const a=pts[i],b=pts[i+1];
    pole(mk,[a.x,a.y,.022],[b.x,b.y,.022],tubeR*(1-.18*(1-a.u)),col,6);
   }
   sph(mk,pts[0].x,pts[0].y,.026,tubeR*1.35,col,1,8);
  });
 });
 if(!PLACE_DRY&&typeof CURKEY!=='undefined'&&CURKEY){
  TV_SPIRALS.push({key:CURKEY,hand,r:R,turns});
 }
}

/* Horizontal floor/mosaic spiral laid flat on local XZ plane (+Y up) */
function tvFloorSpiral(x,y,z,R,o){
 const opt=o||{};
 const hand=opt.hand==null?1:opt.hand;
 const turns=opt.turns==null?2.4:opt.turns;
 const steps=opt.steps==null?28:opt.steps;
 const mk=opt.mk||'bronze';
 const col=opt.col==null?P('bronze'):opt.col;
 const tubeR=opt.tubeR==null?Math.max(.022,R*.035):opt.tubeR;
 const pts=tvSpiralPoints(R,turns,steps,hand);
 W(x,y,z,0,()=>{
  svNoWalk(()=>{
   for(let i=0;i<pts.length-1;i++){
    const a=pts[i],b=pts[i+1];
    /* Viewed from above (+Y): x -> +X, -y -> +Z preserves clockwise outward turn */
    pole(mk,[a.x,.012,-a.y],[b.x,.012,-b.y],tubeR,col,6);
   }
  });
 });
 if(!PLACE_DRY&&typeof CURKEY!=='undefined'&&CURKEY){
  TV_SPIRALS.push({key:CURKEY,hand,r:R,turns});
 }
}

/* La Tene three-spiral triskele medallion (all three arms turning clockwise +1) */
function tvTriskeleBoss(x,y,z,ry,R,o){
 const opt=o||{};
 const hand=opt.hand==null?1:opt.hand;
 const mk=opt.mk||'bronze';
 const col=opt.col==null?P(mk==='gold'?'gold':'bronze'):opt.col;
 W(x,y,z,ry==null?0:ry,()=>{
  svNoWalk(()=>{
   WX(0,0,-.02,0,PI*.5,0,()=>cyl('triskele',0,0,0,R*1.08,.04,P('ashlarShade'),16,null,false));
   ring(mk,0,0,.01,R*1.04,Math.max(.016,R*.055),col,0,PI*.5,0,16);
   sph('gold',0,0,.03,Math.max(.028,R*.11),P('gold'),1,8);
  });
  for(let k=0;k<3;k++){
   const ang=k*(TAU/3)+PI*.5;
   tvSpiralBoss(Math.cos(ang)*R*.46,Math.sin(ang)*R*.46,.012,0,R*.44,{
    hand,turns:1.5,steps:14,mk,col,backing:false,tubeR:Math.max(.013,R*.048)
   });
  }
 });
}

/* Ogham-style edge-cut stave pillar (lore/tongues-of-krator.html: strokes notched across vertical arris, bookended by clockwise spirals) */
function tvOghamPillar(x,y,z,ry,h,o){
 const opt=o||{};
 const w=opt.w==null?.42:opt.w;
 const mk=opt.mk||'granite';
 const col=opt.col==null?P(mk==='oak'?'oakDark':mk):opt.col;
 const hand=opt.hand==null?1:opt.hand;
 const seed=(opt.seed==null?71:opt.seed)|0;
 W(x,y,z,ry==null?0:ry,()=>{
  if(!opt.engaged)box(mk,0,0,0,w*1.28,.22,w*1.28,P('rubble'));
  const y0=opt.engaged?0:.22;
  const shH=Math.max(.8,h-y0-.18);
  if(opt.engaged)svNoWalk(()=>box(mk,0,y0,0,w,shH,w*.8,col));
  else box(mk,0,y0,0,w,shH,w,col);
  svNoWalk(()=>{
   W(0,y0+shH,0,PI*.25,()=>cone(mk,0,0,0,w*Math.SQRT1_2,.18,col,4));
   const zFace=(opt.engaged?w*.40:w*.50)+.008;
   /* Bookend start (bottom) and end (top) spirals per canonical Talovolci orthography */
   tvSpiralBoss(0,y0+.20,zFace,0,Math.min(.13,w*.30),{hand,turns:1.8,steps:14,mk:'bronze',backing:false});
   tvSpiralBoss(0,y0+shH-.20,zFace,0,Math.min(.13,w*.30),{hand,turns:1.8,steps:14,mk:'gold',backing:false});
   /* Central stemline arris + 1..5 grouped Ogham stave notches (left, right, slant, through) */
   const yA=y0+.38,yB=y0+shH-.38;
   if(yB>yA+.25){
    box('bronze',0,yA,zFace,.018,yB-yA,.014,P('bronzeDark'));
    const nGroups=Math.max(3,Math.min(8,Math.floor((yB-yA)/.22)));
    for(let g=0;g<nGroups;g++){
     const gy=yA+.08+g*((yB-yA-.16)/Math.max(1,nGroups-1));
     const hsh=((seed*31+g*17)>>>0);
     const nStrokes=1+(hsh%4);
     const dir=(hsh>>3)%4;
     for(let s=0;s<nStrokes;s++){
      const sy=gy+(s-(nStrokes-1)*.5)*.032;
      const nw=dir===3?w*.56:w*.30;
      const nx=dir===0?-nw*.52:(dir===1?nw*.52:0);
      const tilt=dir===2?.32:0;
      WX(nx,sy,zFace+.004,0,0,tilt,()=>box('bronze',0,0,0,nw,.014,.016,P('bronze')));
     }
    }
   }
  });
 });
}

/* Checked Gaulish tartan banner hung from a bronze-spiral crossbar */
function tvTartanBanner(x,y,z,ry,w,h,o){
 const opt=o||{};
 const bw=w==null?.86:w,bh=h==null?1.85:h;
 W(x,y,z,ry==null?0:ry,()=>{
  svNoWalk(()=>{
   beam('oak',[-bw*.58,0,.06],[bw*.58,0,.06],.028,P('oakDark'),true,6);
   for(const sx of [-1,1]){
    sph('bronze',sx*bw*.60,0,.06,.042,P('bronze'),1,8);
   }
   withCloth(clothHang(bh,.06),()=>{
    box('tartan',0,-bh,0.06,bw,bh,.018,opt.col==null?P('tartan'):opt.col);
    box('ogham',0,-bh,.064,bw,.16,.020,P('weld'));
   });
  });
 });
}

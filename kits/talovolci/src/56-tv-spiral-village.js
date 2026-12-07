/* prefix: tv */
// ================================================================= SPIRLADUNON: ROUNDED-SPIRAL VILLAGE VIGNETTE
// Showcases the signature Talovolci village layout ("Spirals are a key motif and villages may be laid in a rounded spiral"):
// a clockwise ascending cobble-and-flagstone spiral ramp (`r(u)` coiling inward from outer murus-gallicus gate at +Z up to a
// central raised nemeton / chief's round-hall), flanked along the curve by small radial clan roundhouse cots, Ogham stave
// markers, and tartan banners.

defBuilding({
 key:'tv_spiral_village',
 name:'Spirladunon rounded-spiral hamlet vignette',
 seed:9339,
 cls:'building',
 cut:true,
 giant:true,
 vaultH:4.25,
 w:34.0,
 d:34.0,
 h:14.2,
 budget:140000,
 tags:{types:['dwelling-multi','civic'],wealth:'middle',style:TV_STYLES.murus,role:'village',landmark:true,lit:true},
 build(){
  tvBindRec(DEFS.tv_spiral_village);
  /* Base circular earth & cobble terrace disc */
  svNoWalk(()=>{
   cyl('rubble',0,0,0,16.4,.28,P('rubble'),24,16.1,false);
   cyl('cobble',0,.28,0,16.0,.06,P('cobble'),24,15.9,false);
  });

  /* Clockwise inward spiral lane (1.35 turns from outer R=14.0 m at +Z up to central hub R=5.6 m, rising to y=1.35 m) */
  const nSeg=28;
  svNoWalk(()=>{
   for(let i=0;i<nSeg;i++){
    const u0=i/nSeg,u1=(i+1)/nSeg,um=(u0+u1)*.5;
    /* Clockwise inward from +Z: angle increases +u*TAU*1.35 so sin(a)>0 (+X/west-to-east clockwise from above!) */
    const a0=u0*TAU*1.32,a1=u1*TAU*1.32,am=(a0+a1)*.5;
    const r0=13.8-7.4*u0,r1=13.8-7.4*u1,rm=(r0+r1)*.5;
    const x0=Math.sin(a0)*r0,z0=Math.cos(a0)*r0;
    const x1=Math.sin(a1)*r1,z1=Math.cos(a1)*r1;
    const dx=x1-x0,dz=z1-z0,segL=Math.hypot(dx,dz)+.28;
    const yaw=Math.atan2(dx,dz);
    const yTop=.34+um*1.02;
    /* Paved spiral roadway step + outer murus gallicus retaining kerb with oak tie-beam headers */
    box('paving',(x0+x1)*.5,0,(z0+z1)*.5,2.55,yTop,segL,P('paving'),yaw);
    const rx=Math.sin(am)*(rm+1.42),rz=Math.cos(am)*(rm+1.42);
    box('granite',rx,0,rz,.52,yTop+.58,segL*.96,P('granite'),yaw);
    if(i%2===0){
     box('endgrain',rx,yTop+.22,rz,.68,.18,.18,P('oakDark'),yaw);
    }
   }
  });
  /* Record the village layout itself in TV_SPIRALS (hand: +1 clockwise) */
  if(!PLACE_DRY)TV_SPIRALS.push({key:'tv_spiral_village',hand:1,r:13.8,turns:1.32});

  /* Outer spiral-mouth twin Ogham gateposts at (0, 0, 14.8) */
  for(const sx of [-1.85,1.85]){
   tvOghamPillar(sx,.28,14.8,0,3.65,{w:.38,mk:'granite',seed:9339+(sx>0?8:3)});
  }

  /* Three radial satellite roundhouses arrayed along the outer spiral terrace */
  const sats=[
   {ang:1.15,dist:11.0,R:3.05,y0:.42,col:'thatchMoss'},
   {ang:2.55,dist:10.6,R:3.15,y0:.52,col:'thatch'},
   {ang:4.15,dist:10.2,R:3.05,y0:.62,col:'turf'}
  ];
  svNoWalk(()=>{
   for(let k=0;k<sats.length;k++){
    const st=sats[k];
    const sx=Math.sin(st.ang)*st.dist,sz=Math.cos(st.ang)*st.dist;
    W(sx,st.y0,sz,st.ang+PI,()=>{
     cyl('granite',0,0,0,st.R+.22,.34,P('granite'),16,st.R+.08,false);
     cyl('rubble',0,.34,0,st.R+.04,.62,P('rubble'),16,st.R+.02,false);
     cyl('daub',0,.96,0,st.R,2.15,P('daub'),16,st.R-.03,false);
     cyl('oak',0,2.92,0,st.R+.08,.20,P('oakDark'),16,st.R+.08,false);
     for(let p=0;p<8;p++){
      const pa=p*(TAU/8);
      if(p===0)continue;
      box('oak',Math.sin(pa)*(st.R+.02),.96,Math.cos(pa)*(st.R+.02),.10,2.10,.08,P('oakDark'),pa);
     }
     for(const jx of [-.72,.72])box('carvedWood',jx,.34,st.R+.02,.18,2.35,.26,P('oakDark'));
     box('carvedWood',0,2.62,st.R+.04,1.68,.20,.30,P('oakDark'));
     box('oak',0,.34,st.R-.04,1.26,2.28,.16,P('oak'));
     tvSpiralBoss(0,2.72,st.R+.20,0,.14,{mk:'bronze',backing:false});
     const thMk=st.col==='turf'?'turf':'thatch';
     cyl(thMk,0,3.04,0,st.R+.56,.22,P(st.col),16,st.R+.42,false);
     cyl(thMk,0,3.24,0,st.R+.44,1.35,P(st.col),16,st.R*.52,false);
     cone(thMk,0,4.55,0,st.R*.54,1.55,P(st.col),16);
     cyl('oak',0,5.88,0,.38,.26,P('oakDark'),10,.30,false);
     pole('bronze',[0,6.12,0],[0,6.52,0],.03,P('bronze'),6);
     tvSpiralBoss(0,6.62,0,0,.16,{mk:'bronze',backing:false});
    });
   }
  });

  /* Central crowned Chief / Nemeton Round-Hall at the heart of the spiral (hollow, walkable & furnished!) */
  const hubY=1.36,wh=4.25,hubR=5.25;
  W(0,0,0,0,()=>{
   tvRoundPlinth(hubR,hubY,{});
   tvHollowRound(hubR,hubY,wh,{mode:'murus',t:.52,doorW:1.95,doorH:3.30,winFacets:[3,6,10,13],doorName:'spirladunon-hub-door'});
   tvConicalRoof(hubR,hubY+wh,4.85,{mk:'thatch',col:P('thatch'),plinthY:hubY,finialMk:'gold'});
   for(const a of [-.55,.55]){
    tvTartanBanner(Math.sin(a)*(hubR+.14),hubY+wh-.25,Math.cos(a)*(hubR+.14),a,.84,1.85,{});
   }
   FURNISH('talovolci_common_cauldron',0,hubY+.02,0,0);
   FURNISH('talovolci_court_rix_seat',0,hubY+.02,-3.2,0);
   FURNISH('talovolci_court_feasting_board',0,hubY+.02,1.5,0);
   FURNISH('talovolci_court_calendar',3.1,hubY+.02,-1.2,-PI*.5);
   tvLamp(0,hubY+2.0,0,true);
  });

  /* Direct walkable approach ramp from +Z gate up to central hub doorway so walk-reach traverses smoothly */
  tvStair(0,hubR+3.85,0,hubY,PI,{w:2.8,run:3.6,mk:'granite'});
  tvWalkTarget('approach',0,.28,15.6,{outside:true});
  tvWalkTarget('spiral-hub',0,hubY,0,{});
 }
});

// prefix: ch
// ================================================================= SHIM PLANTATIONS & BLITRIT DYE-WORKS COMPANIONS
// [draw]. Three countryside & SW Lake Shim shore landmarks from settlements/shim/PLAN.md in the Archaic Chichani grammar:
//   1. chic-planter-manor (seed 8811, 18.0 x 18.8 x 11.6) — fortified planter-lord manor, keyhole gate, Blitrit key-fret frieze & Hoysala watch-loggia
//   2. chic-slave-lines   (seed 8812, 19.6 x 14.8 x 6.2)  — low mossed basalt & iron-barred slave barracks + guard post inside a stone-and-stake stockade
//   3. chic-overseer-post (seed 8813, 14.8 x 15.6 x 12.8) — tapered battered basalt watch & bell tower + purple Blitrit blood-reed dye-vats & drying racks
// Every landmark carries hollow KratorInteriors (CURREC.ix, set: 'voth') rooms + fallback catalog furnishing for cutaway X.

/* Cast-bronze plantation bell with crown loop and iron clapper */
function chBronzeBell(x,topY,z,r,h){
 svNoWalk(()=>{
  W(x,topY,z,0,()=>{
   cyl('iron',0,-.18,0,.035,.18,P('iron'),8);
   ring('bronze',0,-.20,0,.09,.028,P('bronzeDark'),0,PI*.5,0,10);
   const prof=[
    [r*.24,-.24-h*.04],
    [r*.52,-.24-h*.18],
    [r*.64,-.24-h*.52],
    [r*.78,-.24-h*.78],
    [r*1.00,-.24-h*.96],
    [r*.92,-.24-h]
   ];
   lathe('bronze',0,0,prof,14,P('bronze'),{uv:'arc'});
   ring('gilt',0,-.24-h*.72,0,r*.74,.025,P('brassWorn'),0,0,0,14);
   sph('iron',0,-.24-h*1.04,0,r*.18,P('iron'),1,8);
  });
 });
}

/* Lit bronze/iron watchtower cresset basket with glowing embers & night halo */
function chWatchCresset(x,y0,z,h,lit){
 svNoWalk(()=>{
  W(x,y0,z,0,()=>{
   cyl('iron',0,0,0,.18,.12,P('iron'),8,.12);
   cyl('iron',0,.12,0,.055,h-.48,P('iron'),8);
   const by=h-.38;
   cyl('iron',0,by,0,.14,.08,P('iron'),8);
   for(let i=0;i<8;i++){
    const a=(i/8)*TAU;
    beam('iron',[Math.sin(a)*.13,by+.04,Math.cos(a)*.13],[Math.sin(a)*.28,by+.36,Math.cos(a)*.28],.022,P('iron'),true,5);
   }
   ring('iron',0,by+.34,0,.28,.024,P('iron'),0,0,0,10);
   sph('basalt',0,by+.18,0,.18,P('basaltDark'),.7,8);
   if(lit){
    sph('glow',0,by+.26,0,.15,P('ember'),.85,8);
    cone('glow',0,by+.30,0,.11,.28,P('flame'),7);
    haloAt(0,by+.42,0,0xff9e38,true);
   }
  });
 });
}

/* Drying line of purple Blitrit-dyed linen bolts between two bronze-capped posts */
function chDyedClothLine(x,y0,z,ry,L){
 svNoWalk(()=>{
  W(x,y0,z,ry||0,()=>{
   const h=2.15;
   for(const sx of[-L*.48,L*.48]){
    cyl('beam',sx,0,0,.075,h,P('woodDark'),8);
    sph('bronze',sx,h+.04,0,.09,P('brassWorn'),1,8);
   }
   beam('bronze',[-L*.48,h-.08,0],[L*.48,h-.08,0],.024,P('brassWorn'),true,7);
   withCloth(clothHang(1.25,.08),()=>{
    const cw=(L-.75)/3;
    for(let i=0;i<3;i++){
     const cx=-L*.32+i*(L*.32);
     const col=i===1?P('crimson'):P('blitrit');
     box(i===1?'crimson':'blitrit',cx,h-1.35,0,cw*.82,1.26,.018,col);
     box('cloth',cx,h-.24,.012,cw*.82,.10,.008,P('ochre'));
    }
   });
  });
 });
}

function chRectPoly(cx,cz,w,d){
 const hw=w*.5,hd=d*.5;
 return[[cx-hw,cz-hd],[cx+hw,cz-hd],[cx+hw,cz+hd],[cx-hw,cz+hd]];
}

/* ================================================================= 1. CHIC-PLANTER-MANOR */
function chPlanterManorIx(id){
 const gw=12.64,gd=9.44,gcz=-1.55;
 const hwL=6.18,cxL=-3.23,cxR=3.23;
 const uw=11.52,ud=6.12,ucz=-2.65;
 const uHalf=5.62,ucxL=-2.95,ucxR=2.95;
 return{
  key:'chic-planter-manor:'+id,
  name:'Shim Archaic Chichani Planter Manor',
  set:'voth',
  culture:'voth',
  wealth:.86,
  types:['dwelling-single','farm'],
  residence:true,
  lot:[18.0,18.8],
  bodies:[],
  rooms:[
   {
    id:'manor_hall',
    kind:'voth_throne_hall',
    poly:chRectPoly(cxL,gcz,hwL,gd),
    y:.80,
    h:3.95,
    level:0,
    doors:[
     {at:[cxL,+(gcz+gd*.5).toFixed(3)],w:1.65,to:'street'},
     {at:[+(cxL+hwL*.5).toFixed(3),gcz],w:1.35,to:'manor_kitchen'}
    ]
   },
   {
    id:'manor_kitchen',
    kind:'voth_kitchen',
    poly:chRectPoly(cxR,gcz,hwL,gd),
    y:.80,
    h:3.95,
    level:0,
    doors:[{at:[+(cxR-hwL*.5).toFixed(3),gcz],w:1.35,to:'manor_hall'}]
   },
   {
    id:'lord_bedroom',
    kind:'bedroom',
    poly:chRectPoly(ucxL,ucz,uHalf,ud),
    y:5.00,
    h:3.35,
    level:1,
    doors:[
     {at:[ucxL,+(ucz+ud*.5).toFixed(3)],w:1.35,to:'street'},
     {at:[+(ucxL+uHalf*.5).toFixed(3),ucz],w:1.20,to:'lord_shrine'}
    ]
   },
   {
    id:'lord_shrine',
    kind:'shrine',
    poly:chRectPoly(ucxR,ucz,uHalf,ud),
    y:5.00,
    h:3.35,
    level:1,
    doors:[{at:[+(ucxR-uHalf*.5).toFixed(3),ucz],w:1.20,to:'lord_bedroom'}]
   }
  ]
 };
}

function chPlanterManorBuild(o){
 const opt=o||{};
 const v=opt.v|0;
 const seed=(8811+v*137)>>>0;
 const moss=opt.moss==null?.55:chClampMoss(opt.moss);
 const w=18.0,d=18.8,h=11.6;
 const y0=.80,y2=5.00,topY=8.55;
 const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;

 if(typeof CURREC!=='undefined'&&CURREC){
  CURREC.ix=chPlanterManorIx('v'+v);
 }

 chLotCurb(w,d,y0,moss,seed,{frontGap:4.4});

 /* Raised battered dark-basalt fortified terrace + front stepped cascade approach */
 W(0,0,-.65,0,()=>chPlinth(16.2,15.2,y0,{mk:'basalt',topMk:'paving'}));
 const stRun=1.45,stFootZ=-.65+7.6+stRun;
 svStair(0,stFootZ,0,y0,PI,{w:2.6,run:stRun,style:'solid',mk:'basalt',col:P('basalt')});
 svNoWalk(()=>{
  for(const sx of[-1.65,1.65]){
   box('basalt',sx,0,stFootZ-.65,.46,y0+.44,1.65,P('basaltDark'));
   chPithosUrn(sx,y0+.44,stFootZ-.95,.95,{bloodReed:true});
  }
 });

 /* Ground-storey fortified battered tuff & basalt manor block */
 const mw=13.6,md=10.4,mcz=-1.55,mh=4.20;
 W(0,0,mcz,0,()=>{
  chBatteredBlock(mw,md,y0,mh,{
   t:.44,mk:v%2===0?'tuff':'ashlar',
   front:[
    {x:0,y:y0,w:1.95,h:2.80,kind:'door'},
    {x:-4.2,y:y0+1.25,w:1.05,h:1.45,kind:'window',jali:true,glassKind:'lit'},
    {x:4.2,y:y0+1.25,w:1.05,h:1.45,kind:'window',jali:true,glassKind:'lit'}
   ],
   back:[
    {x:-3.6,y:y0+1.25,w:1.05,h:1.45,kind:'window',jali:true,glassKind:'lit'},
    {x:0,y:y0+1.25,w:1.15,h:1.45,kind:'window',jali:true,glassKind:'lit'},
    {x:3.6,y:y0+1.25,w:1.05,h:1.45,kind:'window',jali:true,glassKind:'lit'}
   ],
   left:[
    {x:-2.2,y:y0+1.25,w:1.0,h:1.4,kind:'window',jali:true,glassKind:'lit'},
    {x:2.2,y:y0+1.25,w:1.0,h:1.4,kind:'window',jali:true,glassKind:'lit'}
   ],
   right:[
    {x:-2.2,y:y0+1.25,w:1.0,h:1.4,kind:'window',jali:true,glassKind:'lit'},
    {x:2.2,y:y0+1.25,w:1.0,h:1.4,kind:'window',jali:true,glassKind:'lit'}
   ]
  });
  /* Signature recessed Blitrit blood-crimson geometric key-fret frieze */
  chKeyFretWrap(mw,md,y0+mh-.98,.72,{frontGapW:3.1,frontGapX:0});
  /* Walkable upper terrace deck spanning the whole ground block */
  box('paving',0,y2-.14,0,mw-.2,.14,md-.2,P('paving'));
  chMossDress(0,y2,0,mw+.2,md+.2,moss,seed^0x221);
 });

 /* Monumental bronze-and-basalt keyhole gate on front wall */
 chKeyholePortal(0,y0,mcz+md*.5,0,{
  doorW:1.72,doorH:2.62,collarMk:'basalt',lit:true,name:'planter-manor-gate'
 });

 /* Exterior stone flight climbing right flank from podium (0.80) to upper watch-loggia (5.00) */
 const extX=mw*.5+.74;
 svStair(extX,mcz+3.8,y0,y2,PI,{w:1.26,run:4.5,style:'solid',mk:'basalt',col:P('basalt')});
 svLanding(extX,mcz-1.4,y2,1.50,1.28,{mk:'basalt',col:P('basalt'),t:.24});
 /* Walkable side gallery linking stair landing cleanly to front Hoysala loggia */
 box('paving',mw*.5-.55,y2-.12,mcz+1.8,1.3,.12,6.4,P('paving'));

 /* Upper-storey enclosed lord suite + front Hoysala-pillared plantation watch-loggia */
 const uw=12.4,ud=7.0,ucz=-2.65,uh=topY-y2;
 W(0,0,ucz,0,()=>{
  chBatteredBlock(uw,ud,y2,uh,{
   t:.40,mk:'tuff',arrisR:.28,batter:.10,
   front:[
    {x:0,y:y2,w:1.50,h:2.38,kind:'door'},
    {x:-3.6,y:y2+1.05,w:1.05,h:1.35,kind:'window',jali:true,glassKind:'lit'},
    {x:3.6,y:y2+1.05,w:1.05,h:1.35,kind:'window',jali:true,glassKind:'lit'}
   ],
   back:[
    {x:-3.2,y:y2+1.05,w:1.05,h:1.35,kind:'window',jali:true,glassKind:'lit'},
    {x:3.2,y:y2+1.05,w:1.05,h:1.35,kind:'window',jali:true,glassKind:'lit'}
   ],
   left:[{x:0,y:y2+1.05,w:1.0,h:1.35,kind:'window',jali:true,glassKind:'lit'}],
   right:[{x:0,y:y2+1.05,w:1.0,h:1.35,kind:'window',jali:true,glassKind:'lit'}]
  });
  chKeyFretWrap(uw,ud,y2+uh-.78,.56,{frontGapW:2.4,frontGapX:0});
 });
 chCuspedArch(0,y2,ucz+ud*.5,0,1.42,2.32,{mk:'basalt',leaf:true,name:'planter-upper-door'});

 /* Front Hoysala watch-loggia overlooking the Lake Shim fields (z = 0.85 .. 3.45) */
 const logZ0=ucz+ud*.5,logZ1=mcz+md*.5-.18,logMidZ=(logZ0+logZ1)*.5,logD=logZ1-logZ0;
 svNoWalk(()=>{
  /* Five lathe-turned Hoysala basalt columns + cusped stone architrave + verdigris loggia eave */
  const xs=[-5.4,-2.7,0,2.7,5.4];
  for(let i=0;i<xs.length;i++){
   chHoysalaPillar(xs[i],y2,logZ1-.22,uh-.28,{mk:'basaltPol',r:.22});
   if(i<xs.length-1){
    chCuspedArch((xs[i]+xs[i+1])*.5,y2,logZ1-.22,0,(xs[i+1]-xs[i])-.46,uh-.46,{mk:'basalt',pierW:.12,depth:.32});
   }
  }
  /* Pierced stone loggia parapet between columns */
  for(const sx of[-4.05,-1.35,1.35,4.05]){
   box('carved',sx,y2,logZ1-.22,2.15,.88,.20,P('ashlar'));
   box('basalt',sx,y2+.88,logZ1-.22,2.25,.09,.28,P('basalt'));
  }
  /* Sloped verdigris-copper loggia roof + timber underside soffit + mossed upper pavilion cap & watch cressets */
  psurf('verdigris',(u,v)=>[lerp(-6.4,6.4,u),lerp(topY-.08,topY-.68,v),lerp(logZ0-.1,logZ1+.38,v)],8,3,P('verdigris'),{flip:true});
  psurf('wood',(u,v)=>[lerp(-6.36,6.36,u),lerp(topY-.13,topY-.73,v),lerp(logZ0-.08,logZ1+.36,v)],8,3,P('woodDark'),{flip:false});
  box('beam',0,topY-.78,logZ1+.34,12.8,.10,.12,P('woodDark'));
  box('basalt',0,topY,ucz,uw+.36,.28,ud+.36,P('basalt'));
  /* Central stepped Deccan basalt & verdigris watch-pavilion roof rising to 11.46 m */
  W(0,topY+.28,ucz,0,()=>{
   box('tuff',0,0,0,5.6,.60,4.6,P('tuff'));
   chHornedRoof(5.4,4.4,.60,1.16,{mk:'basalt',gableMk:'tuff',overX:.42,overZ:.45,hornLift:.30});
  });
  chPeakStandard(0,topY+2.28,ucz,h-.14,{ringMk:'gilt'});
  for(const sx of[-5.8,5.8]){
   chAcroterion(sx,topY+.28,ucz+ud*.5-.2,0,{scale:.95});
  }
  chWatchCresset(-5.8,y0,mcz+md*.5+.85,2.05,true);
  chWatchCresset(5.8,y0,mcz+md*.5+.85,2.05,true);
  chMossDress(0,topY+.24,ucz,uw+.3,ud+.3,moss,seed^0x88b);
  chMossDress(0,topY-.55,logMidZ,12.6,logD,moss*.9,seed^0x44f);
 });

 if(!svixOn){
  FURNISH('voth_court_sun_throne',0,y0+.02,mcz-3.4,0);
  FURNISH('voth_court_map_table',-3.4,y0+.02,mcz-.8,0);
  FURNISH('voth_court_strongbox',4.4,y0+.02,mcz-3.2,PI);
  FURNISH('voth_tavern_table',3.6,y0+.02,mcz+.9,0);
  FURNISH('voth_court_baldachin_bed',-3.2,y2+.02,ucz-.8,PI*.5);
  FURNISH('voth_court_sun_altar',3.4,y2+.02,ucz-1.6,0);
 }

 chWalkTarget('approach',0,0,stFootZ+.35,{outside:true});
 chWalkTarget('manor_hall',0,y0,mcz+.4,{});
 chWalkTarget('watch_loggia',0,y2,logMidZ,{});
 chWalkTarget('upper_suite',0,y2,ucz,{});
}

/* ================================================================= 2. CHIC-SLAVE-LINES */
function chSlaveLinesIx(id){
 const bw=10.92,bd=5.32,bcx=-2.55,bcz=-3.10;
 const gw=3.72,gd=5.32,gcx=5.85,gcz=-3.10;
 return{
  key:'chic-slave-lines:'+id,
  name:'Shim Mossed Basalt Slave Lines and Stockade',
  set:'voth',
  culture:'voth',
  wealth:.18,
  types:['dwelling-multi','farm'],
  residence:true,
  lot:[19.6,14.8],
  bodies:[],
  rooms:[
   {
    id:'barracks_hall',
    kind:'dormitory',
    poly:chRectPoly(bcx,bcz,bw,bd),
    y:.36,
    h:3.05,
    level:0,
    doors:[{at:[bcx,+(bcz+bd*.5).toFixed(3)],w:1.30,to:'street'}]
   },
   {
    id:'overseer_guard',
    kind:'guard',
    poly:chRectPoly(gcx,gcz,gw,gd),
    y:.36,
    h:3.65,
    level:0,
    doors:[{at:[gcx,+(gcz+gd*.5).toFixed(3)],w:1.18,to:'street'}]
   }
  ]
 };
}

function chSlaveLinesBuild(o){
 const opt=o||{};
 const v=opt.v|0;
 const seed=(8812+v*151)>>>0;
 const moss=opt.moss==null?.62:chClampMoss(opt.moss);
 const w=19.6,d=14.8,h=6.2;
 const y0=.36;
 const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;

 if(typeof CURREC!=='undefined'&&CURREC){
  CURREC.ix=chSlaveLinesIx('v'+v);
 }

 chLotCurb(w,d,.28,moss,seed,{frontGap:3.8});

 /* Perimeter stone-and-timber-stake plantation stockade (18.6 x 13.6) with open front basalt gate */
 const sw=18.6,sd=13.6,shw=sw*.5,shd=sd*.5;
 svNoWalk(()=>{
  const baseH=1.28;
  /* Rear and side battered wet-basalt stockade base walls */
  box('basalt',0,.04,-shd,sw,baseH,.42,P('basaltWet'));
  box('basalt',-shw,.04,0,.42,baseH,sd-.42,P('basaltWet'));
  box('basalt',shw,.04,0,.42,baseH,sd-.42,P('basaltWet'));
  /* Front stockade walls split around 3.4 m gate at x = -1.2 */
  const gx=-1.2,gw=3.4;
  const lw=(gx-gw*.5)-(-shw),rw=shw-(gx+gw*.5);
  box('basalt',(-shw+(gx-gw*.5))*.5,.04,shd,lw,baseH,.42,P('basaltWet'));
  box('basalt',((gx+gw*.5)+shw)*.5,.04,shd,rw,baseH,.42,P('basaltWet'));
  /* Sharpened timber stakes & iron binding rails atop the basalt stockade wall */
  const stakeRing=(x0,z0,x1,z1)=>{
   const L=Math.hypot(x1-x0,z1-z0);
   const n=Math.max(2,Math.floor(L/.34));
   beam('iron',[x0,baseH+.72,z0],[x1,baseH+.72,z1],.035,P('iron'),false);
   for(let i=0;i<=n;i++){
    const u=i/n,px=lerp(x0,x1,u),pz=lerp(z0,z1,u);
    const sh=1.22+((i*7+v)%3)*.12;
    cyl('beam',px,baseH-.04,pz,.075,sh,P('woodDark'),6,.055);
    cone('beam',px,baseH-.04+sh,pz,.06,.24,P('wood'),6);
   }
  };
  stakeRing(-shw+.2,-shd,shw-.2,-shd);
  stakeRing(-shw,-shd+.2,-shw,shd-.2);
  stakeRing(shw,-shd+.2,shw,shd-.2);
  stakeRing(-shw+.2,shd,gx-gw*.5-.25,shd);
  stakeRing(gx+gw*.5+.25,shd,shw-.2,shd);
  /* Battered basalt gate pylons + timber cross-lintel + hanging iron chains */
  for(const s of[-1,1]){
   box('basalt',gx+s*(gw*.5+.28),.04,shd,.68,3.15,.68,P('basaltDark'));
  }
  box('beam',gx,2.95,shd,gw+1.45,.26,.48,P('woodDark'));
  chMossDress(0,baseH,0,sw,sd,moss,seed^0x309);
 });

 /* Shared damp-proof basalt plinth under barracks + guard cell */
 W(.15,0,-3.10,0,()=>chPlinth(17.2,6.8,y0,{mk:'basalt'}));
 svStair(-2.55,.85,0,y0,PI,{w:1.65,run:.85,style:'solid',mk:'basalt',col:P('basalt')});
 svStair(5.85,.85,0,y0,PI,{w:1.35,run:.85,style:'solid',mk:'basalt',col:P('basalt')});

 /* 1. Long low mossed Deccan basalt & iron-barred slave barracks (-2.55, -3.10) */
 const bw=11.8,bd=6.2,bh1=3.25;
 W(-2.55,0,-3.10,0,()=>{
  chHollowBlock(bw,bd,y0,bh1,{
   t:.42,mk:'oldwall',
   front:[
    {x:0,y:y0,w:1.45,h:2.22,kind:'door'},
    {x:-3.8,y:y0+1.35,w:1.10,h:.82,kind:'window',bars:true},
    {x:-1.9,y:y0+1.35,w:.95,h:.82,kind:'window',bars:true},
    {x:2.1,y:y0+1.35,w:.95,h:.82,kind:'window',bars:true},
    {x:4.0,y:y0+1.35,w:1.10,h:.82,kind:'window',bars:true}
   ],
   back:[
    {x:-3.6,y:y0+1.45,w:1.05,h:.74,kind:'window',bars:true},
    {x:0,y:y0+1.45,w:1.05,h:.74,kind:'window',bars:true},
    {x:3.6,y:y0+1.45,w:1.05,h:.74,kind:'window',bars:true}
   ],
   left:[{x:0,y:y0+1.40,w:1.0,h:.78,kind:'window',bars:true}],
   right:[]
  });
  /* Heavy stepped mossy basalt slab roof + timber tie-beams protruding along front */
  const ry=y0+bh1;
  CHICMOD_DRAW.stepped_basalt_slab({x:0,z:0,w:bw+.24,d:bd+.24,y:ry,rise:1.18});
  svNoWalk(()=>{
   for(let k=-5;k<=5;k++){
    box('beam',k*1.02,ry-.22,bd*.5+.08,.14,.14,.32,P('woodDark'));
   }
  });
  chMossDress(0,ry+.20,0,bw+.2,bd+.2,Math.min(1,moss+.18),seed^0x71c);
 });
 chKeyholePortal(-2.55,y0,-3.10+bd*.5,0,{
  doorW:1.32,doorH:2.14,collarMk:'basalt',lit:false,banner:false,seal:false,name:'slave-barracks-door'
 });

 /* 2. Attached taller basalt guard-post at east end (5.85, -3.10) rising to 6.08 m */
 const gw=4.6,gd=6.2,gh1=4.05;
 W(5.85,0,-3.10,0,()=>{
  chBatteredBlock(gw,gd,y0,gh1,{
   t:.42,mk:'basalt',arrisR:.28,batter:.14,
   front:[{x:0,y:y0,w:1.28,h:2.20,kind:'door'}],
   back:[{x:0,y:y0+1.45,w:.85,h:.95,kind:'window',bars:true}],
   left:[],
   right:[{x:0,y:y0+1.45,w:.95,h:.95,kind:'window',bars:true}]
  });
  chKeyFretBand(0,y0+gh1-.72,gd*.5+.03,gw-.6,.48,0,{barMk:'ashlar'});
  const gy=y0+gh1;
  CHICMOD_DRAW.stepped_basalt_slab({x:0,z:0,w:gw+.20,d:gd+.20,y:gy,rise:1.12});
  chPeakStandard(0,gy+1.10,0,h-.12,{mk:'iron',ringMk:'bronze'});
  chMossDress(0,gy+.18,0,gw+.2,gd+.2,moss,seed^0x912);
 });
 chKeyholePortal(5.85,y0,-3.10+gd*.5,0,{
  doorW:1.18,doorH:2.12,collarMk:'basalt',lit:false,seal:true,name:'slave-guard-door'
 });

 /* Yard fixtures (pa_* & voth) inside the stockade forecourt + fallback interior bunks */
 FURNISH('pa_water_trough',-6.4,.04,3.1,0);
 FURNISH('pa_camp_fire',1.8,.04,3.2,0);
 FURNISH('voth_common_cauldron',2.8,.04,3.0,-.4);
 FURNISH('voth_common_manacles',3.6,.04,.45,0);
 chBloodReedRack(6.2,.04,3.4,-.25,{L:2.4,h:1.8});

 if(!svixOn){
  FURNISH('pa_bunk_stall',-6.6,y0+.02,-4.4,0);
  FURNISH('pa_bunk_stall',-3.8,y0+.02,-4.4,0);
  FURNISH('generic_poor_straw_bed',.6,y0+.02,-4.3,PI);
  FURNISH('voth_common_weapon_rack',5.85,y0+.02,-5.2,0);
 }

 chWalkTarget('gate_approach',-1.2,0,shd+.45,{outside:true});
 chWalkTarget('stockade_yard',-1.2,0,3.2,{});
 chWalkTarget('barracks_floor',-2.55,y0,-3.10,{});
 chWalkTarget('guard_floor',5.85,y0,-3.10,{});
}

/* ================================================================= 3. CHIC-OVERSEER-POST */
function chOverseerPostIx(id){
 const tw=6.44,td=6.44,tx=-2.55,tz=-2.55;
 return{
  key:'chic-overseer-post:'+id,
  name:'Shim Basalt Overseer Bell Post and Blitrit Dye-Works',
  set:'voth',
  culture:'voth',
  wealth:.52,
  types:['industry','farm','infrastructure'],
  residence:false,
  lot:[14.8,15.6],
  bodies:[],
  rooms:[
   {
    id:'tower_dyeworks',
    kind:'voth_blitrit_dyeworks',
    poly:chRectPoly(tx,tz,tw,td),
    y:.56,
    h:3.65,
    level:0,
    doors:[{at:[tx,+(tz+td*.5).toFixed(3)],w:1.35,to:'street'}]
   }
  ]
 };
}

function chOverseerPostBuild(o){
 const opt=o||{};
 const v=opt.v|0;
 const seed=(8813+v*163)>>>0;
 const moss=opt.moss==null?.58:chClampMoss(opt.moss);
 const w=14.8,d=15.6,h=12.8;
 const y0=.56,yMid=4.45,yBelfry=8.25,yCap=10.35;
 const svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;

 if(typeof CURREC!=='undefined'&&CURREC){
  CURREC.ix=chOverseerPostIx('v'+v);
 }

 chLotCurb(w,d,y0,moss,seed,{frontGap:4.2});

 /* 1. Tapered battered rounded-arris basalt watch & bell tower at (-2.55, -2.55) */
 const tx=-2.55,tz=-2.55,tw=7.4,td=7.4;
 W(tx,0,tz,0,()=>chPlinth(tw+1.0,td+1.0,y0,{mk:'basalt'}));
 const stRun=1.10,stFootZ=tz+(td+1.0)*.5+stRun;
 svStair(tx,stFootZ,0,y0,PI,{w:1.65,run:stRun,style:'solid',mk:'basalt',col:P('basalt')});

 /* Ground-storey hollow basalt guard & dye-tallies chamber */
 W(tx,0,tz,0,()=>{
  chBatteredBlock(tw,td,y0,yMid-y0,{
   t:.46,mk:'basalt',arrisR:.38,batter:.22,
   front:[{x:0,y:y0,w:1.52,h:2.38,kind:'door'}],
   back:[{x:0,y:y0+1.45,w:.95,h:1.25,kind:'window',bars:true,glassKind:'lit'}],
   left:[{x:0,y:y0+1.45,w:.95,h:1.25,kind:'window',bars:true,glassKind:'lit'}],
   right:[{x:0,y:y0+1.45,w:.95,h:1.25,kind:'window',bars:true,glassKind:'lit'}]
  });
  chKeyFretWrap(tw,td,yMid-.86,.60,{frontGapW:2.4,frontGapX:0,barMk:'tuff'});
  chMossDress(0,yMid,0,tw+.2,td+.2,moss,seed^0x401);
 });
 chKeyholePortal(tx,y0,tz+td*.5,0,{
  doorW:1.38,doorH:2.28,collarMk:'bronze',lit:true,name:'overseer-tower-door'
 });

 /* Tapered upper watch shaft + open four-pillar belfry + bronze bell + lit cresset + horned spire cap */
 svNoWalk(()=>{
  W(tx,0,tz,0,()=>{
   const uw=5.8,ud=5.8,shH=yBelfry-yMid;
   /* Tapered basalt corner piers + recessed shaft walls + vertical amber watch-slits */
   box('basalt',0,yMid,0,uw,shH,ud,P('basalt'));
   for(const sx of[-1,1])for(const sz of[-1,1]){
    cyl('basalt',sx*(uw*.5-.22),yMid,sz*(ud*.5-.22),.42,shH,.34?P('basaltDark'):P('basalt'),12,.30);
   }
   for(const [wx,wz,ry] of[[0,ud*.5+.02,0],[0,-ud*.5-.02,PI],[-uw*.5-.02,0,-PI*.5],[uw*.5+.02,0,PI*.5]]){
    W(wx,yMid+1.05,wz,ry,()=>{
     box('basaltDark' in MAT?'basalt':'basalt',0,0,0,.52,1.65,.12,P('basaltDark'));
     box('glow',0,.14,.04,.16,1.35,.04,P('flame'));
    });
   }
   chKeyFretWrap(uw,ud,yBelfry-.68,.50,{barMk:'ashlar'});
   /* Projecting stepped corbelled belfry gallery deck */
   box('basalt',0,yBelfry-.18,0,uw+.65,.22,ud+.65,P('basaltDark'));
   box('carved',0,yBelfry+.04,0,uw+.95,.22,ud+.95,P('ashlar'));
   chMossDress(0,yBelfry+.24,0,uw+.8,ud+.8,moss,seed^0x518);

   /* Open belfry stage: 4 lathe-turned Hoysala basalt columns + cusped arches + low parapet */
   const bw2=5.2,bd2=5.2,belH=yCap-yBelfry-.26;
   for(const sx of[-1,1])for(const sz of[-1,1]){
    chHoysalaPillar(sx*(bw2*.5-.32),yBelfry+.26,sz*(bd2*.5-.32),belH,{mk:'basaltPol',r:.22});
   }
   for(const [ax,az,ry] of[[0,bd2*.5-.32,0],[0,-bd2*.5+.32,PI],[-bw2*.5+.32,0,-PI*.5],[bw2*.5-.32,0,PI*.5]]){
    chCuspedArch(ax,yBelfry+.26,az,ry,bw2-1.45,belH-.16,{mk:'basalt',pierW:.14,depth:.30});
    box('basalt',ax,yBelfry+.26,az,ry===0||ry===PI?bw2-1.1:.22,.72,ry===0||ry===PI?.22:bd2-1.1,P('basalt'));
   }

   /* Single heavy cast-bronze plantation bell suspended at belfry center + corner lit watch cresset */
   beam('beam',[-bw2*.45,yCap-.16,0],[bw2*.45,yCap-.16,0],.14,P('woodDark'),true,8);
   chBronzeBell(0,yCap-.16,0,.58,.96);
   chWatchCresset(bw2*.5-.18,yBelfry+.98,bd2*.5-.18,1.15,true);

   /* Swooping horned basalt-and-verdigris belfry roof rising cleanly to h - 0.14 (12.66 m) */
   box('basalt',0,yCap,0,bw2+.55,.20,bd2+.55,P('basaltDark'));
   chHornedRoof(bw2,bd2,yCap+.20,1.32,{mk:'verdigris',col:P('verdigris'),gableMk:'basalt',overX:.48,overZ:.50,hornLift:.34});
   chPeakStandard(0,yCap+1.86,0,h-.14,{ringMk:'gilt'});
  });
 });

 /* 2. Purple Blitrit blood-reed steeping dye-vats, reed press & drying racks around tower base */
 svNoWalk(()=>{
  /* Stone-flagged dye-works apron on east & south yard */
  box('paving',3.6,.02,-.4,5.8,.08,12.8,P('paving'));
  /* Low timber-and-thatch shade lean-to over the steeping vats + plank underside soffit & rafters */
  for(const zz of[-4.6,-.8,3.0]){
   cyl('beam',6.1,.06,zz,.09,2.85,P('woodDark'),8);
   beam('beam',[1.2,3.30,zz],[6.35,2.74,zz],.08,P('woodDark'),false);
  }
  beam('beam',[6.1,2.85,-4.8],[6.1,2.85,3.2],.10,P('woodDark'),true,8);
  psurf('thatch',(u,v)=>[lerp(1.2,6.4,u),lerp(3.35,2.78,u),lerp(-5.0,3.4,v)],5,6,P('reed'),{flip:true});
  psurf('wood',(u,v)=>[lerp(1.22,6.38,u),lerp(3.30,2.73,u),lerp(-4.98,3.38,v)],5,6,P('woodDark'),{flip:false});
 });

 /* Three basalt steeping vats brimming with deep purple Blitrit dye + catalog Blitrit vat & reed press */
 chDyeVat(3.5,.08,-3.6,{r:.92,h:.78});
 chDyeVat(3.5,.08,-1.1,{r:.98,h:.82});
 chDyeVat(3.5,.08,1.5,{r:.90,h:.76});
 FURNISH('voth_trade_blitrit_vat',1.6,.08,4.2,0);
 FURNISH('voth_trade_reed_press',4.6,.08,4.4,-.35);
 FURNISH('voth_common_drying_rack',-4.6,.05,5.0,.25);

 /* Crimson-purple Blitrit blood-reed sheaf racks & dyed linen drying line */
 chBloodReedRack(-1.2,.05,5.3,0,{L:2.6,h:1.9});
 chDyedClothLine(3.6,.08,6.1,0,4.6);

 if(!svixOn){
  FURNISH('voth_common_desk',tx-1.5,y0+.02,tz-1.6,0);
  FURNISH('voth_common_weapon_rack',tx+1.8,y0+.02,tz-2.1,0);
  FURNISH('voth_common_chest',tx+1.7,y0+.02,tz+.8,-PI*.5);
  FURNISH('generic_storage_jar',tx-1.9,y0+.02,tz+1.2,0);
 }

 chWalkTarget('approach',tx,0,stFootZ+.40,{outside:true});
 chWalkTarget('dye_yard',1.2,0,3.0,{});
 chWalkTarget('tower_ground',tx,y0,tz,{});
}

if(typeof defBuilding==='function'){
 defBuilding({
  key:'chic-planter-manor',
  name:'Shim Archaic Chichani Planter Manor',
  seed:8811,
  variants:3,
  cls:'building',
  cut:true,
  w:18.0,
  d:18.8,
  h:11.6,
  budget:150000,
  tags:{
   types:['dwelling-single','farm'],
   wealth:'rich',
   style:'chichani',
   role:'manor',
   job:'farming',
   lit:true
  },
  note:'Fortified archaic Chichani planter-lord manor on a battered basalt terrace with keyhole bronze/basalt gate, recessed Blitrit crimson key-fret frieze, Hoysala upper watch-loggia, and hollow KratorInteriors rooms.',
  build:chPlanterManorBuild
 });

 defBuilding({
  key:'chic-slave-lines',
  name:'Shim Mossed Basalt Slave Lines and Stockade',
  seed:8812,
  variants:3,
  cls:'building',
  cut:true,
  w:19.6,
  d:14.8,
  h:6.2,
  budget:125000,
  tags:{
   types:['dwelling-multi','farm'],
   wealth:'poor',
   style:'chichani',
   role:'barracks',
   job:'farming',
   lit:false
  },
  note:'Long low mossed Deccan basalt and iron-barred slave barracks with attached guard post inside a stone-and-stake stockade with pa_* and voth yard fixtures and hollow KratorInteriors rooms.',
  build:chSlaveLinesBuild
 });

 defBuilding({
  key:'chic-overseer-post',
  name:'Shim Basalt Overseer Bell Post and Blitrit Dye-Works',
  seed:8813,
  variants:3,
  cls:'building',
  cut:true,
  w:14.8,
  d:15.6,
  h:12.8,
  budget:135000,
  tags:{
   types:['industry','farm','infrastructure'],
   wealth:'middle',
   style:'chichani',
   role:'watchtower',
   job:'dyeing',
   lit:true
  },
  note:'Tapered battered rounded-arris basalt watch and bell tower with single cast-bronze bell, lit cresset beacon, hollow dyeworks/guard chamber, and purple Blitrit blood-reed dye-vats and drying racks at its base.',
  build:chOverseerPostBuild
 });
}

// prefix: et
/* ================================================================= ETERNIAN: modular parts, roofs, orthodoxy lintels & donor grafts (88q)
   [draw]. Built on src/40..72 (etWall, etHex, etHexFaces, etHexHip, etHip, etParapet, etBlockScreen, etLancets, etTracery,
   etOculus, etStepHead, etFlutes, etBasin, etMazeBand, etWoodCrib, etWoodHexCrib, etWoodCrown, etWoodMonitor, etMask, etHead).
   Enforces:
     - Double-sided roof soffits (-ET_SOFFIT) on all flared hex, chongyan double-eave, lozenge-hex, and ogee roofs (Pitfall §31);
     - 100% timber/plank/shutter/metal construction on farport_low (zero stone/brick/lime/block/celadon buckets);
     - 100% Heir-face-free & State-ideology-free construction on exiles (zero masks, zero closed-eye heads, zero gold/gilt,
       zero cyan 0x39d6e8, zero talking-head CRT faces; chiselled-blank, driftwood, or open-eyed figurehead lintels);
     - 3D cross-kit donor grafts (etDrawGrafts) for yusar frontier HV/Faraday rigs and maritime Farport/Exile accents. */

const ETMOD_COL={
 scoria:0x2e2c30,
 basalt:0x42444a,
 chiselScar:0x94969a,
 chiselGouge:0x25262b,
 stormSlate:0x42484e,
 oliveCeladon:0x687c70,
 driftOak:0x725a44,
 tarTimber:0x342820,
 faradayCopper:0xbd6029,
 steatite:0xadb4b0,
 vulcanDark:0x22262c,
 hvAmber:0xf59e24,
 leyTeal:0x1ad4c6,
 alkaliGreen:0x58e88c,
 cyanBus:0x39d6e8
};

if(typeof SVPAL!=='undefined'&&SVPAL){
 if(!SVPAL.gilt)SVPAL.gilt=[0xd8b24a];
 if(!SVPAL.faces)SVPAL.faces=[0x8fc4c8];
 if(!SVPAL.scale)SVPAL.scale=[0x5c646c];
 if(!SVPAL.white)SVPAL.white=[0xf2ede2];
 if(!SVPAL.onyx)SVPAL.onyx=[0xd8bc86];
 if(!SVPAL.glaze)SVPAL.glaze=[0x92b49e];
}

function etModWallMk(H,upper){
 const wk=H.slots.wall;
 if(wk==='pegged_oak_planks')return'planks';
 if(wk==='silt_battered')return'silt';
 if(wk==='wright_pattern_block')return upper&&H.wealth!=='poor'?'lime':'block';
 if(wk==='white_lime_canal')return upper?'lime':'block';
 if(wk==='pale_buff_brick')return'brick';
 if(wk==='alabaster_onyx_court')return upper?'alabaster':'stone';
 if(wk==='basalt_storm_ashlar')return upper?(H.wealth==='rich'?'brick':'lime'):'stone';
 if(wk==='scoria_palagonite')return upper&&H.wealth!=='poor'?'block':'stone';
 return'lime';
}

function etModWallCol(mk,H,upper){
 if(H&&H.region==='exiles'){
  if(mk==='stone')return new THREE.Color(upper?ETMOD_COL.basalt:ETMOD_COL.scoria);
  if(mk==='block')return new THREE.Color(0xbab4a6);
  if(mk==='lime')return new THREE.Color(0xd8d2c4);
 }
 if(H&&H.region==='farport_upper'&&mk==='stone'){
  return new THREE.Color(ETMOD_COL.basalt);
 }
 if(mk==='planks')return P('timberL');
 if(mk==='silt')return P('silt');
 if(mk==='block')return P('block');
 if(mk==='brick')return P('brick');
 if(mk==='stone')return P('stoneD');
 if(mk==='alabaster')return etKeyCol('alabaster');
 return P('lime');
}

function etModRoofSpec(H){
 const rf=H.slots['F.roof'];
 if(rf==='knockdown_plank_hip'){
  return{mk:'planks',col:P('timberL'),cap:P('timber'),under:P('timber'),finialMk:'verdigris',doubleEave:false};
 }
 if(rf==='reed_hex_hip'){
  return{mk:'reed',col:P('reed'),cap:P('timber'),under:P('timber'),finialMk:'timber',doubleEave:false};
 }
 if(rf==='grey_tile_hex_hip'||rf==='canal_deco_parapet'){
  return{mk:'tile',col:P('tile'),cap:new THREE.Color(P('tile')).multiplyScalar(.78),under:P('timber'),finialMk:'verdigris',doubleEave:false};
 }
 if(rf==='storm_slate_hex'){
  return{mk:'tile',col:new THREE.Color(ETMOD_COL.stormSlate),cap:P('verdigris'),under:P('timber'),finialMk:'verdigris',doubleEave:H.frame.doubleEave};
 }
 if(rf==='olive_celadon_hex'){
  return{mk:'tile',col:new THREE.Color(ETMOD_COL.oliveCeladon),cap:P('bronze'),under:P('timber'),finialMk:'bronze',doubleEave:H.frame.doubleEave};
 }
 if(rf==='exile_observatory_ogee'){
  return{mk:'scale',col:P('gunmetal'),cap:P('verdigris'),under:P('timber'),finialMk:'bronze',ogee:true};
 }
 if(rf==='gilt_bronze_ogee'){
  return{mk:'gilt',col:etKeyCol('gilt'),cap:P('bronze'),under:P('timber'),finialMk:'gold',ogee:true};
 }
 if(rf==='chongyan_double_celadon'){
  return{mk:'celadon',col:etKeyCol('celadon'),cap:P('celadon'),under:P('timber'),finialMk:H.region==='exiles'?'bronze':'gold',doubleEave:true};
 }
 /* celadon_flare_hex / canal_flared_hip */
 if(H.region==='exiles'||H.region==='farport_upper'){
  return{mk:'tile',col:new THREE.Color(ETMOD_COL.oliveCeladon),cap:P('bronze'),under:P('timber'),finialMk:'bronze',doubleEave:H.frame.doubleEave};
 }
 const useCel=H.wealth==='rich'||rf==='celadon_flare_hex';
 return{
  mk:useCel?'celadon':'tile',
  col:useCel?etKeyCol('celadon'):P('tile'),
  cap:useCel?P('celadon'):new THREE.Color(P('tile')).multiplyScalar(.8),
  under:P('timber'),
  finialMk:H.wealth==='rich'?'gold':'verdigris',
  doubleEave:H.frame.doubleEave
 };
}

/* 100% masonry-free pegged timber wall for farport_low (<+50 m tsunami knockdown zone: zero 'lime' jambs/sills!) */
function etModTimberWall(L,y0,h,opens,o){
 const opt=o||{};
 const t=ET_T,fz=t*.5,bd=opt.col||P('timberL'),tm=P('timber'),sc=P('shutterC');
 const ops=(opens||[]).slice().sort((a,b)=>a.x-b.x);
 let x=-L*.5;
 const seg=(a,b,ya,yb)=>{if(b-a>.01&&yb-ya>.01)box('planks',(a+b)*.5,y0+ya,0,b-a,yb-ya,t,bd);};
 const SY=q=>q.door||(q.gap&&q.y==null)?0:(q.y==null?.92:q.y);
 const TOP=q=>Math.min(h,SY(q)+q.h);
 const cols=[];
 for(let i=0;i<ops.length;i++){
  const q=ops[i],a=q.x-q.w*.5,b=q.x+q.w*.5,c=cols[cols.length-1];
  if(c&&a<c.b-.01){c.b=Math.max(c.b,b);c.q.push(q);}else cols.push({a,b,q:[q]});
 }
 for(let i=0;i<cols.length;i++){
  const c=cols[i];
  seg(x,c.a,0,h);
  const st=c.q.slice().sort((p,r)=>SY(p)-SY(r));
  let yy=0;
  for(let j=0;j<st.length;j++){
   const q=st[j],a=q.x-q.w*.5,b=q.x+q.w*.5;
   seg(c.a,c.b,yy,SY(q));
   if(a>c.a)seg(c.a,a,SY(q),TOP(q));
   if(b<c.b)seg(b,c.b,SY(q),TOP(q));
   yy=TOP(q);
  }
  seg(c.a,c.b,yy,h);
  x=Math.max(x,c.b);
 }
 seg(x,L*.5,0,h);

 for(let i=0;i<ops.length;i++){
  const q=ops[i],a=q.x-q.w*.5,b=q.x+q.w*.5,sy=SY(q),top=TOP(q);
  if(q.gap)continue;
  svNoWalk(()=>{
   for(const s of[a-.08,b+.08])box('timber',s,y0+sy,fz+.03,.16,top-sy,.08,tm);
   if(!q.door)box('timber',q.x,y0+sy-.09,fz+.05,q.w+.34,.10,.16,tm);
   etWoodCrown(q.x,y0+top,fz+.04,q.w+.36,2,tm);
  });
  if(q.door){
   svDoorway(q.x,y0,-.02,0,q.w-.06,top-.04,{hollow:true,mk:'timber',col:tm,t:.08,style:'plank'});
   door(q.x,y0,fz,0,q.w,top);
  }else{
   windowAt(q.x,y0+sy,fz,0,q.w,top-sy,sy);
   svNoWalk(()=>{
    box('timber',q.x,y0+sy,-.02,.05,top-sy,.06,tm);
    for(const s of[-1,1]){
     const sx=q.x+s*(q.w*.72+.06);
     box('shutter',sx,y0+sy,fz+.08,q.w*.48,top-sy,.04,sc);
     const nl=Math.max(2,Math.floor((top-sy)/.22));
     for(let k=1;k<nl;k++){
      box('shutter',sx,y0+sy+k*.21,fz+.11,q.w*.42,.025,.02,tm);
     }
    }
   });
  }
 }
 /* Vertical board battens */
 svNoWalk(()=>{
  const nb=Math.max(2,Math.round(L/1.45));
  for(let i=1;i<nb;i++){
   const bx=-L*.5+i*(L/nb);
   const hit=ops.some(q=>Math.abs(bx-q.x)<q.w*.5+.22);
   if(!hit)box('timber',bx,y0,fz+.02,.09,h,.06,tm);
  }
  box('timber',0,y0+h-.14,fz+.03,L+.08,.14,.09,tm);
 });
}

/* Flared 6-sided Imperial-Chinese hexagonal hip roof with -ET_SOFFIT underside and upturned corner eave horns */
function etModFlaredHexHip(R,y,h,o){
 const opt=o||{};
 const mk=opt.mk||'tile',col=opt.col||etKeyCol(mk),ov=opt.ov==null?.55:opt.ov,flare=opt.flare==null?.30:opt.flare;
 const cap=opt.cap||new THREE.Color(col).multiplyScalar(.8),un=opt.under||P('timber');
 etHexHip(R,y,h,{mk,col,ov,under:un,cap});
 if(flare>.02){
  const yLift=y+etRoofLift(h/(R*ET_HEX_AP));
  const ap=R*ET_HEX_AP,k=h/ap,ye=yLift-ov*k,Re=(ap+ov)/ET_HEX_AP;
  svNoWalk(()=>{
   for(let i=0;i<6;i++){
    const a=i*PI/3,ux=Math.cos(a),uz=Math.sin(a);
    const c0=[Re*ux,ye,Re*uz];
    const c1=[(Re+flare*.62)*ux,ye+flare,(Re+flare*.62)*uz];
    beam(mk,c0,c1,.13,cap);
    /* Solid masonry/timber eave corbel bracket under each hex angle */
    const bMk=mk==='planks'?'timber':'bronze';
    const bCol=mk==='planks'?P('timber'):P('bronze');
    beam(bMk,[(R-.05)*ux,y-.32,(R-.05)*uz],[(Re-.15)*ux,ye-.06,(Re-.15)*uz],.11,bCol);
   }
  });
 }
}

/* Forbidden-City chongyan double-eave flared hexagonal roof (lower flared eave skirt + clerestory drum + upper flared hip) */
function etModDoubleHexHip(R,y,h,o){
 const opt=o||{};
 const mk=opt.mk||'celadon',col=opt.col||etKeyCol(mk),ov=opt.ov==null?.62:opt.ov,flare=opt.flare==null?.38:opt.flare;
 const cap=opt.cap||new THREE.Color(col).multiplyScalar(.82),un=opt.under||P('timber');
 const skirtH=h*.28,drumH=h*.20,upR=R*.78,upY=y+skirtH+drumH*.72,upH=h-skirtH-drumH*.55;

 /* Lower flared 6-sided eave skirt with explicit -ET_SOFFIT underside */
 const ap0=R*ET_HEX_AP,Re0=(ap0+ov)/ET_HEX_AP,ap1=(upR+.08)*ET_HEX_AP,Re1=ap1/ET_HEX_AP;
 const ye0=y-.12,ye1=y+skirtH;
 svNoWalk(()=>{
  for(let i=0;i<6;i++){
   const a0=i*PI/3,a1=(i+1)*PI/3;
   const pA=[Re0*Math.cos(a1),ye0,Re0*Math.sin(a1)];
   const pB=[Re0*Math.cos(a0),ye0,Re0*Math.sin(a0)];
   const pC=[Re1*Math.cos(a0),ye1,Re1*Math.sin(a0)];
   const pD=[Re1*Math.cos(a1),ye1,Re1*Math.sin(a1)];
   const uv=[[-Re0*.5,0],[Re0*.5,0],[Re1*.5,skirtH*1.35],[-Re1*.5,skirtH*1.35]];
   etPolyUV(mk,[pA,pB,pC,pD],uv,col);
   etPoly(mk,[pA,pB,pC,pD].map(p=>[p[0],p[1]-ET_SOFFIT,p[2]]).reverse(),un);
   beam(mk,pB,pC,.13,cap);
   beam(mk,[pA[0],pA[1]-.06,pA[2]],[pB[0],pB[1]-.06,pB[2]],.15,cap);
   if(flare>.02){
    beam(mk,pB,[(Re0+flare*.55)*Math.cos(a0),ye0+flare*.85,(Re0+flare*.55)*Math.sin(a0)],.12,cap);
   }
  }
  /* Setback hexagonal clerestory frieze drum */
  const dMk=opt.drumMk||'stone',dCol=opt.drumCol||P('stoneD');
  prism(dMk,etHex(upR+.06),ye1-.08,upY+.06,dCol);
  const fCol=opt.forbidGold?P('bronze'):P('gold');
  W(0,ye1+.04,0,0,()=>{
   etHexFaces((upR+.09)*ET_HEX_AP,()=>{
    etMazeBand(0,0,0,upR*.88,Math.max(.28,drumH*.62),fCol);
   });
  });
 });
 etModFlaredHexHip(upR,upY,upH,{mk,col,ov:ov*.82,flare:flare*.92,cap,under:un});
}

/* Stretched 6-sided lozenge-hex hip roof with double-sided soffits */
function etModLozengeHip(hw,fw,hd,y,h,o){
 const opt=o||{};
 const y0=y+etRoofLift(h/hd);
 const mk=opt.mk||'tile',col=opt.col||etKeyCol(mk),ov=opt.ov==null?.46:opt.ov,flare=opt.flare==null?.24:opt.flare;
 const cap=opt.cap||new THREE.Color(col).multiplyScalar(.8),un=opt.under||P('timber');
 const k=h/hd,ye=y0-ov*k,yr=y0+h;
 const sc=(hd+ov)/hd;
 const P6=ETMOD.lozengeHexPoly(hw*sc,fw*sc,hd+ov,0,0);
 const rx=Math.max(.45,(hw-hd*.55));
 const R0=[rx,yr,0],R1=[-rx,yr,0];
 /* P6 indices: 0:[+hw,0], 1:[+hfw,+hd], 2:[-hfw,+hd], 3:[-hw,0], 4:[-hfw,-hd], 5:[+hfw,-hd] */
 const E=i=>[P6[i][0],ye,P6[i][1]];
 const faces=[
  {pts:[E(2),E(1),R0,R1],uv:[[-fw*.5,0],[fw*.5,0],[rx,h*1.3],[-rx,h*1.3]]},
  {pts:[E(5),E(4),R1,R0],uv:[[fw*.5,0],[-fw*.5,0],[-rx,h*1.3],[rx,h*1.3]]},
  {pts:[E(1),E(0),R0],uv:[[-hd*.6,0],[hd*.6,0],[0,h*1.25]]},
  {pts:[E(0),E(5),R0],uv:[[-hd*.6,0],[hd*.6,0],[0,h*1.25]]},
  {pts:[E(3),E(2),R1],uv:[[-hd*.6,0],[hd*.6,0],[0,h*1.25]]},
  {pts:[E(4),E(3),R1],uv:[[-hd*.6,0],[hd*.6,0],[0,h*1.25]]}
 ];
 svNoWalk(()=>{
  for(let i=0;i<faces.length;i++){
   const f=faces[i];
   etPolyUV(mk,f.pts,f.uv,col);
   etPoly(mk,f.pts.map(p=>[p[0],p[1]-ET_SOFFIT,p[2]]).reverse(),un);
  }
  beam(mk,R1,R0,.16,cap);
  for(let i=0;i<6;i++){
   const a=E(i),b=E((i+1)%6);
   beam(mk,[a[0],a[1]-.07,a[2]],[b[0],b[1]-.07,b[2]],.15,cap);
   const rg=(i===0||i===1||i===5)?R0:R1;
   beam(mk,a,rg,.13,cap);
   if(flare>.02){
    const len=Math.hypot(a[0],a[2])||1;
    beam(mk,a,[a[0]+a[0]/len*flare*.55,a[1]+flare,a[2]+a[2]/len*flare*.55],.11,cap);
   }
  }
 });
}

/* Bruce Goff fish-scale ogee dome with configurable finial material (gold in core court, bronze/verdigris in exiles!) */
function etModOgee(R,y,h,o){
 const opt=o||{};
 const mk=opt.mk||'scale',col=opt.col||(mk==='gilt'?etKeyCol('gilt'):P('bronze'));
 const seg=opt.seg||6,A0=opt.a0==null?0:opt.a0,un=opt.under||P('timber');
 const prof=[[R,y],[R*.96,y+h*.08],[R*.86,y+h*.20],[R*.70,y+h*.36],[R*.50,y+h*.52],[R*.30,y+h*.68],[R*.16,y+h*.82],[R*.08,y+h*.94],[.06,y+h]];
 const ca=Math.cos(PI/seg),sl=[0];
 for(let j=1;j<prof.length;j++){
  sl.push(sl[j-1]+Math.hypot((prof[j][0]-prof[j-1][0])*ca,prof[j][1]-prof[j-1][1]));
 }
 const L=sl[sl.length-1];
 svNoWalk(()=>{
  for(let i=0;i<seg;i++){
   const a=A0+i*TAU/seg,b=A0+(i+1)*TAU/seg,T=[Math.cos(b)-Math.cos(a),Math.sin(b)-Math.sin(a)],tl=Math.hypot(T[0],T[1])||1,tx=T[0]/tl,tz=T[1]/tl;
   const Pt=(j,an,sc,dy)=>[prof[j][0]*sc*Math.cos(an),prof[j][1]+dy,prof[j][0]*sc*Math.sin(an)];
   for(let j=0;j<prof.length-1;j++){
    const pts=[Pt(j,b,1,0),Pt(j,a,1,0),Pt(j+1,a,1,0),Pt(j+1,b,1,0)],sv=[sl[j],sl[j],sl[j+1],sl[j+1]];
    etPolyUV(mk,pts,pts.map((p,k)=>[p[0]*tx+p[2]*tz,L-sv[k]]),col);
    etPoly(mk,[Pt(j,b,.97,-ET_SOFFIT),Pt(j,a,.97,-ET_SOFFIT),Pt(j+1,a,.97,-ET_SOFFIT),Pt(j+1,b,.97,-ET_SOFFIT)].reverse(),un);
   }
   beam('bronze',[R*Math.cos(a),y-.09,R*Math.sin(a)],[R*Math.cos(b),y-.09,R*Math.sin(b)],.18,P('bronze'));
  }
  const fMk=opt.finialMk||'bronze';
  const fCol=fMk==='gold'?etKeyCol('gold'):(fMk==='verdigris'?P('verdigris'):P('bronze'));
  const f=opt.finial==null?1.35:opt.finial;
  box(fMk,0,y+h-.05,0,f*.24,f*.14,f*.24,fCol);
  box(fMk,0,y+h+f*.09,0,f*.16,f*.11,f*.16,fCol);
  sph(fMk,0,y+h+f*.29,0,f*.10,fCol);
  cone(fMk,0,y+h+f*.37,0,f*.05,f*.63,fCol,6);
  if(fMk!=='gold'){
   /* Observatory wind/astrolabe ring on non-imperial Exile/Farport domes */
   ring('bronze',0,y+h+f*.52,0,f*.20,.02,P('bronze'),0,PI*.5);
  }
 });
 return y+h+(opt.finial==null?1.35:opt.finial);
}

/* Roofline crest & raised hexagonal alabaster lantern drawer */
function etModCrest(cx,topY,cz,spanR,H){
 const cr=H.slots.crest;
 if(cr==='crest_plain')return;
 W(cx,0,cz,0,()=>{
  svNoWalk(()=>{
   if(cr==='wood_ridge_monitor'){
    etWoodMonitor(Math.min(3.8,spanR*1.1),1.55,topY-.55,.78,true);
   }else if(cr==='alabaster_hex_lantern'){
    const lr=Math.min(1.55,spanR*.34),ly=topY-.55,lh=1.35;
    prism('bronze',etHex(lr+.08),ly-.08,ly+.06,P('bronze'));
    W(0,ly,0,0,()=>{
     etHexFaces(lr*ET_HEX_AP,()=>{
      box('alabaster',0,.06,0,lr-.18,lh-.12,.06,etKeyCol('alabaster'));
      etTracery(0,.06,.04,lr-.20,lh-.14,{head:'flat',mw:.36,th:.45});
     });
    });
    for(const q of etHex(lr))box('bronze',q[0],ly,q[1],.14,lh,.14,P('bronze'));
    const rs=etModRoofSpec(H);
    etModFlaredHexHip(lr+.12,ly+lh,.95,{mk:rs.mk,col:rs.col,ov:.28,flare:.18,cap:rs.cap});
    cone('verdigris',0,ly+lh+.92,0,.14,.52,P('verdigris'),6);
    haloAt(0,ly+lh*.5,0,0xffe4b0,false);
   }else if(cr==='celadon_owl_horns'){
    const rs=etModRoofSpec(H);
    const hMk=rs.mk==='planks'?'timber':(H.region==='exiles'?'verdigris':rs.mk);
    const hCol=H.region==='exiles'?P('verdigris'):rs.cap;
    cone('bronze',0,topY-.06,0,.22,.72,P('bronze'),6);
    for(const sx of[-1,1]){
     beam(hMk,[sx*.16,topY-.18,0],[sx*.58,topY+.36,0],.12,hCol);
     box('bronze',sx*.58,topY+.34,0,.16,.18,.14,P('bronze'));
    }
   }else if(cr==='gold_court_spire'&&!H.style.forbidGold){
    const g=etKeyCol('gold');
    box('gold',0,topY-.06,0,.44,.18,.44,g);
    sph('gold',0,topY+.26,0,.16,g);
    cone('gold',0,topY+.38,0,.09,.95,g,6);
   }else{
    /* bronze_lotus_finial (safe everywhere) */
    box('bronze',0,topY-.06,0,.42,.16,.42,P('bronze'));
    cyl('verdigris',0,topY+.10,0,.18,.22,P('verdigris'),8);
    cone('verdigris',0,topY+.32,0,.11,.82,P('verdigris'),6);
   }
  });
 });
}

/* Vertex buttresses & Grundtvig Gothic organ-pipe corner piers around a hexagon */
function etModHexButtresses(cx,cz,R,y0,h,H){
 const bt=H.slots.buttress;
 if(bt==='buttress_none')return;
 const pts=etHex(R);
 W(cx,0,cz,0,()=>{
  svNoWalk(()=>{
   for(let i=0;i<6;i++){
    const q=pts[i],a=i*PI/3;
    W(q[0],y0,q[1],PI*.5-a,()=>{
     if(bt==='pegged_timber_braces'){
      box('timber',0,0,0,.32,h,.32,P('timber'));
      if(h>2.2){
       beam('timber',[0,h-.68,0],[.46,h-.08,0],.09,P('timber'));
       beam('timber',[0,h-.68,0],[-.46,h-.08,0],.09,P('timber'));
      }
     }else if(bt==='lime_stepped_quoins'){
      const mk=H.region==='exiles'?'stone':'lime';
      const col=H.region==='exiles'?new THREE.Color(ETMOD_COL.basalt):P('limeShade');
      box(mk,0,0,0,.44,h*.65,.44,col);
      box(mk,0,h*.65,0,.34,h*.35,.34,col);
     }else if(bt==='grundtvig_organ_piers'){
      /* 3-rank stepped Grundtvig organ-pipe pier bundle at each hex vertex */
      const mk=H.region==='exiles'?'stone':(H.wealth==='rich'?'brick':'lime');
      const col=H.region==='exiles'?new THREE.Color(ETMOD_COL.basalt):(mk==='brick'?new THREE.Color(P('brick')).multiplyScalar(.88):P('limeShade'));
      box(mk,0,0,.06,.38,h-.12,.48,col);
      box(mk,0,h-.12,.04,.28,.22,.36,col);
      for(const sx of[-.26,.26]){
       box(mk,sx,0,-.02,.24,h*.76,.34,col);
       box(mk,sx,h*.76,-.02,.18,.18,.26,col);
      }
     }else if(bt==='gunmetal_deco_fins'){
      box('gunmetal',0,0,.06,.30,h,.38,P('gunmetal'));
      for(const sx of[-.14,.14])cyl('bronze',sx,0,.18,.045,h-.08,P('bronze'),8);
      box('bronze',0,h-.16,.08,.38,.14,.42,P('bronze'));
     }else if(bt==='battered_bastion_quoins'){
      const sc=new THREE.Color(ETMOD_COL.basalt);
      box('stone',0,0,.08,.56,h*.48,.58,sc);
      box('stone',0,h*.48,.04,.44,h*.34,.46,sc);
      box('stone',0,h*.82,0,.34,h*.18,.36,sc);
     }
    });
   }
  });
 });
}

/* The clear height over a door's head for its ornament under a one-storey eave: the wall above the door less the roof's
   drop .42 m out from the face, where the mask's front stands (drop: the caller's, from its roof's pitch). null on an upper
   storey's wall, where the windows above leave room enough */
function etModTrimRoom(wallTopY,doorTopY,storeys,drop){
 return storeys>1?null:wallTopY-doorTopY-drop;
}
function etModEaveDrop(rise,run){return Math.max(.18,.42*rise/Math.max(run,.5));}
/* scale what fn draws by f about the door's head (the trim's origin) */
function etModTrimFit(f,fn){
 if(f>=1){fn();return;}
 pushM(new THREE.Matrix4().makeScale(f,f,f));try{fn();}finally{popM();}
}

/* Doorway lintel ornament: strict separation between Eternal State closed-eye masks/heads vs Unpainted Exile lintels.
   room (etModTrimRoom): the clear height over the door's head; the mask, head or figurehead shrinks into it rather than
   standing into the eave (a one-storey hex house leaves about .45 m) */
function etModPortalTrim(x,doorTopY,z,doorW,H,room){
 const anc=H.slots.ancestor;
 const fit=need=>room==null?1:Math.max(.5,Math.min(1,(room-.04)/need));
 W(x,doorTopY,z,0,()=>{
  svNoWalk(()=>{
   /* ---- EXILES: 0% masks, 0% closed eyes, 0% gold ---- */
   if(H.region==='exiles'||anc==='exile_chiselled_blank'||anc==='exile_driftwood_board'||anc==='exile_open_figurehead'){
    if(anc==='exile_driftwood_board'){
     const dw=new THREE.Color(ETMOD_COL.driftOak),ir=P('iron');
     box('timber',0,.04,.06,doorW+.56,.28,.22,dw);
     box('timber',0,.32,.04,doorW+.32,.14,.16,P('timber'));
     for(const sx of[-1,1]){
      beam('timber',[sx*(doorW*.42),-.22,.02],[sx*(doorW*.48),.06,.16],.10,P('timber'));
      for(const bx of[.18,.42])cyl('iron',sx*bx,.18,.18,.032,.04,ir,8);
     }
     return;
    }
    if(anc==='exile_open_figurehead'){
     /* Defiant carved sea-prow figurehead bust with WIDE-OPEN inlaid white shell & obsidian/amber eyes! */
     const ok=new THREE.Color(0x8e5c34),br=P('bronze'),wh=new THREE.Color(0xf4f2ec),dk=new THREE.Color(0x18181c);
     box('stone',0,.02,.06,doorW+.54,.20,.24,new THREE.Color(ETMOD_COL.basalt));
     etModTrimFit(fit(1.13),()=>{
      beam('timber',[0,.18,.04],[0,.78,.28],.26,P('timber'));
      box('bronze',0,.24,.14,.32,.10,.26,br);
      box('timber',0,.44,.22,.34,.34,.28,ok);
      box('timber',0,.76,.26,.28,.30,.26,ok);
      box('timber',0,.86,.40,.06,.11,.06,ok);
      /* Explicitly wide-open staring eyes */
      for(const ex of[-.075,.075]){
       ellip('alabaster',ex,.93,.39,.042,.030,.020,wh,0,10);
       sph('bronze',ex,.93,.406,.018,br,1,8);
       sph('stone',ex,.93,.414,.010,dk,1,6);
      }
      box('bronze',0,1.06,.25,.32,.07,.28,br);
     });
     if(typeof CURREC!=='undefined'&&CURREC&&!PLACE_DRY){
      (CURREC.heads=CURREC.heads||[]).push({kind:'head',metal:'bronze',eyes:'open',veiled:false,figurehead:true});
     }
     return;
    }
    /* Default Exile (~75%): chiselled_blank — stepped basalt lintel with gouged-blank rectangular scar & diagonal chisel marks */
    const ba=new THREE.Color(ETMOD_COL.basalt),sc=new THREE.Color(ETMOD_COL.chiselScar),gg=new THREE.Color(ETMOD_COL.chiselGouge);
    box('stone',0,.02,.06,doorW+.58,.30,.24,ba);
    box('stone',0,.32,.04,doorW+.30,.14,.18,ba);
    /* Pale chiselled scar recess + angled iron-chisel gouge strokes where the Heir mask was hacked off */
    box('stone',0,.08,.185,.48,.22,.025,sc);
    for(let g=-2;g<=2;g++){
     box('stone',g*.08,.10,.202,.024,.16,.014,gg,0,0,.32);
    }
    return;
   }

   /* ---- ETERNAL STATE / FARPORT / FRONTIER: canonical closed-eye masks & ancestor heads ---- */
   if(anc==='painted_chalk_face'){
    box('lime',0,.14,.03,.58,.62,.03,P('lime'));
    box('lime',0,.19,.048,.44,.50,.02,new THREE.Color(0xc8945a));
    for(const ex of[-.09,.09])box('lime',ex,.46,.062,.13,.025,.012,new THREE.Color(0x3a2a20));
    box('lime',0,.28,.062,.12,.020,.012,new THREE.Color(0x5a3824));
    if(typeof CURREC!=='undefined'&&CURREC&&!PLACE_DRY){
     (CURREC.heads=CURREC.heads||[]).push({kind:'mask',metal:'terracotta',eyes:'closed',veiled:false});
    }
   }else if(anc==='gilt_corbel_head'){
    const mKey=H.style.forbidGold?'bronze':'gold';
    etModTrimFit(fit(1.15),()=>{
     box('stone',0,.14,.14,.68,.14,.38,P('stoneD'));
     etHead(0,.28,.16,.72,{metal:mKey,eyes:'closed'});
    });
   }else{
    /* .46 tall centred .52 over the door's head; under a low eave smaller and lower, its foot kept clear of the door's head */
    const mKey=anc==='lead_door_mask'?'lead':'terracotta';
    const s=room==null?.46:Math.max(.24,Math.min(.46,room-.14)),yc=room==null?.52:Math.min(.52,room-.04-s/2);
    etMask(0,yc,.10,s,mKey);
   }
  });
 });
}

/* Municipal cybernetic / Farport davit / Frontier decon / Exile smuggler rig drawer */
function etModCyberDress(ctx,H){
 const cy=H.slots.cyber_state;
 if(cy==='cyber_none'||!ctx)return;
 svNoWalk(()=>{
  if(cy==='pneumatic_standpipe'&&H.region!=='exiles'&&H.region!=='farport_low'){
   /* Brass pneumatic dispatch standpipe & capsule hatch (no cyan strip unless host_cyan_bus) */
   W(ctx.sideX,ctx.y0,ctx.frontZ+.06,0,()=>{
    const br=P('bronze'),h=Math.min(4.8,ctx.wallH+.6);
    cyl('bronze',0,0,.14,.15,h,br,10);
    for(const yy of[.85,1.55,h-.35])cyl('bronze',0,yy,.14,.21,.09,br,10);
    box('bronze',0,1.02,.30,.28,.38,.06,new THREE.Color(br).multiplyScalar(.82));
    ring('bronze',0,1.20,.34,.065,.015,br,0,PI*.5);
    cone('verdigris',0,h,.14,.26,.34,P('verdigris'),8);
   });
  }else if(cy==='talking_head_console'&&H.region==='core'){
   W(ctx.sideX,ctx.y0+.85,ctx.frontZ+.04,0,()=>{
    box('stone',0,0,0,1.08,1.26,.18,P('stoneD'));
    box('bronze',0,.08,.08,.92,1.10,.08,P('bronze'));
    const cell=ET_FACE_CALM[H.seed%ET_FACE_CALM.length];
    etFaceScreen(0,.63,.13,.74,.86,cell);
   });
  }else if(cy==='host_cyan_bus'&&H.region==='core'&&!H.style.forbidCyan){
   W(0,ctx.y0,ctx.frontZ+.05,0,()=>{
    box('white',0,ctx.wallH-.42,0,ctx.spanW*.72,.16,.08,etKeyCol('white'));
    box('glow',0,ctx.wallH-.36,.045,ctx.spanW*.68,.05,.03,new THREE.Color(ETMOD_COL.cyanBus));
   });
  }else if(cy==='farport_cargo_davit'){
   W(ctx.sideX,ctx.y0+ctx.wallH-.65,ctx.frontZ,0,()=>{
    box('gunmetal',0,-.35,.06,.24,1.05,.24,P('gunmetal'));
    beam('bronze',[0,.55,.08],[0,.72,1.28],.11,P('bronze'));
    beam('gunmetal',[0,.05,.08],[0,.62,.86],.07,P('gunmetal'));
    cyl('bronze',0,.50,1.22,.14,.08,P('bronze'),10);
    pole('iron',[0,-.75,1.22],[0,.50,1.22],.022,P('iron'),6);
    box('timber',0,-1.18,1.22,.56,.44,.52,P('timberL'));
   });
  }else if(cy==='knockdown_tally_hoist'){
   W(ctx.sideX,ctx.y0+ctx.wallH-.36,ctx.frontZ,0,()=>{
    box('timber',0,0,.48,.22,.24,1.32,P('timber'));
    cyl('bronze',0,-.18,.98,.14,.08,P('bronze'),10);
    pole('iron',[0,-1.15,.98],[0,-.18,.98],.02,P('iron'),6);
    box('planks',0,-1.58,.98,.58,.44,.54,P('timberL'));
   });
  }else if(cy==='frontier_decon_trough'){
   /* Cut-stone alkali decontamination trough + porcelain insulator riser */
   W(ctx.yardX,0,ctx.yardZ,0,()=>{
    etBasin(0,0,0,1.55,.92,.48,new THREE.Color(ETMOD_COL.basalt),0x366858,.16);
    cyl('bronze',-.52,.48,-.32,.05,.46,P('bronze'),8);
    box('bronze',-.52,.88,-.18,.08,.06,.28,P('bronze'));
   });
   W(ctx.sideX,ctx.y0,ctx.frontZ+.06,0,()=>{
    pole('iron',[0,0,.08],[0,ctx.wallH+.55,.08],.035,P('iron'),6);
    for(let k=0;k<3;k++){
     cyl('alabaster',0,ctx.wallH-.15+k*.22,.08,.11,.08,etKeyCol('alabaster'),10);
    }
   });
  }else if(cy==='exile_smuggler_rig'){
   /* Forged iron & driftwood smuggler cliff-hoist davit + tarred coir bollard + optional driftwood sea-gallery */
   W(ctx.sideX,ctx.y0+ctx.wallH-.75,ctx.frontZ,0,()=>{
    box('iron',0,-.30,.05,.20,.98,.20,P('iron'));
    beam('timber',[0,.48,.06],[0,.74,1.24],.13,new THREE.Color(ETMOD_COL.driftOak));
    beam('iron',[0,.06,.06],[0,.60,.82],.055,P('iron'));
    cyl('iron',0,.52,1.18,.13,.07,P('iron'),8);
    pole('iron',[0,-.72,1.18],[0,.52,1.18],.022,P('iron'),6);
    box('planks',0,-1.16,1.18,.58,.44,.54,new THREE.Color(ETMOD_COL.driftOak));
   });
   W(ctx.yardX,0,ctx.yardZ,0,()=>{
    cyl('stone',0,0,0,.38,.22,new THREE.Color(ETMOD_COL.scoria),8);
    cyl('iron',0,.22,0,.16,.52,P('iron'),8);
    ring('timber',0,.42,0,.22,.045,new THREE.Color(0x9e8658),0,0);
   });
   if(H.style.seaGallery&&ctx.wallH>=4.8){
    W(0,ctx.y0+ctx.sh-.12,ctx.frontZ,0,()=>{
     const gw=Math.min(3.4,ctx.spanW*.68),gd=.82,dw=new THREE.Color(ETMOD_COL.driftOak);
     box('planks',0,0,gd*.5,gw,.12,gd,dw);
     for(const sx of[-1,0,1]){
      beam('timber',[sx*(gw*.42),-.48,.04],[sx*(gw*.42),0,gd-.06],.10,P('timber'));
      box('timber',sx*(gw*.45),.12,gd-.06,.09,.88,.09,P('timber'));
     }
     box('timber',0,.96,gd-.06,gw+.10,.08,.10,dw);
     sagRope('timber',[-gw*.45,.56,gd-.06],[0,.56,gd-.06],.06,.024,new THREE.Color(0x9e8658),5);
     sagRope('timber',[0,.56,gd-.06],[gw*.45,.56,gd-.06],.06,.024,new THREE.Color(0x9e8658),5);
    });
   }
  }
 });
}

/* Street & facade signage drawer (0% State/Censorate edicts on Exiles!) */
function etModSignage(ctx,H){
 const sg=H.slots.signage;
 if(sg==='sign_none'||!ctx)return;
 svNoWalk(()=>{
  if(sg==='exile_tarred_numeral'||H.region==='exiles'){
   if(sg==='sign_none')return;
   /* Unpainted basalt & driftwood hull-tally plaque with cupronickel tally bars (zero State vermilion seals!) */
   W(ctx.doorX-(ctx.doorW*.5+.48),ctx.y0+1.25,ctx.frontZ+.04,0,()=>{
    box('stone',0,0,0,.44,.62,.07,new THREE.Color(ETMOD_COL.scoria));
    box('timber',0,.05,.04,.34,.52,.03,new THREE.Color(ETMOD_COL.driftOak));
    for(let i=0;i<3;i++)box('silver',0,.15+i*.13,.062,.22,.032,.015,P('silver'));
   });
   return;
  }
  if(sg==='cobalt_shop_banner'){
   /* a blade sign: an iron plate on the wall (frontZ stands .16 proud of the face), an arm out .84 with its brace, the
      cloth hung edge-on under the arm, read both ways along the street. Its foot on the flat front face (a hex's
      sideX runs past the face's corner, where the wall turns back), clear of the door, and low enough that the arm's
      end clears the eave (eaveK: the eave's drop per metre out; never under the door's head) */
   const cx=ctx.cx||0,half=(ctx.spanW||4)*.5-.30,sgn=Math.sign(ctx.sideX-cx)||1;
   let x=cx+sgn*Math.min(Math.abs(ctx.sideX-cx),half);
   if(ctx.doorX!=null&&Math.abs(x-ctx.doorX)<(ctx.doorW||1.2)*.5+.30)x=ctx.doorX+sgn*((ctx.doorW||1.2)*.5+.30);
   const reach=1.0,yTop=Math.max(ctx.y0+(ctx.doorH||2.3)+.05,Math.min(ctx.y0+2.65,(ctx.roofY||99)-.14-(ctx.eaveK||0)*reach));
   W(x,yTop,ctx.frontZ-.16,0,()=>{
    const ir=P('iron');
    box('iron',0,-.42,.03,.16,.52,.06,ir);                                        /* the wall plate */
    box('iron',0,.02,.48,.06,.06,.84,ir);                                         /* the arm */
    beam('iron',[0,-.38,.06],[0,.03,.20],.04,ir);                                 /* its brace, inside the cloth's edge */
    for(const z of[.30,.74])box('iron',0,-.03,z,.025,.06,.025,ir);              /* the hangers, arm to the cloth's bar */
    W(0,-.10,.52,Math.PI/2,()=>etBanner(0,0,0,.46,.92,{look:'shop',items:['house:boat','~mèse']}));   /* bar -.10..-.02 */
   });
  }else if(sg==='state_porcelain_plaque'){
   if(!etPlaque(ctx.doorX-(ctx.doorW*.5+.48),ctx.y0+1.18,ctx.frontZ+.03,.46,.46,{look:'state',items:['office:paper']})){
    W(ctx.doorX-(ctx.doorW*.5+.48),ctx.y0+1.18,ctx.frontZ+.03,0,()=>{
     box('bronze',0,0,0,.50,.50,.05,P('bronze'));
     box('white',0,.04,.03,.42,.42,.03,etKeyCol('white'));
    });
   }
  }else if(sg==='censorate_warn_stele'){
   W(ctx.yardX+.95,0,ctx.yardZ,0,()=>{
    box('stone',0,0,0,.58,1.18,.28,new THREE.Color(ETMOD_COL.basalt));
    box('stone',0,1.18,0,.46,.12,.22,new THREE.Color(ETMOD_COL.basalt));
    etPlaque(0,.34,.15,.40,.52,{look:'stone',dir:'v',items:['no:in']},{bare:true});
   });
  }
 });
}

/* 3D Cross-Kit Donor Grafts (Yusar HV/Faraday frontier grafts + Farport/Exile maritime accents; zero red colors) */
function etDrawGrafts(H,ctx){
 if(!H||!H.grafts||!ctx||H.region==='farport_low')return 0;
 const G=H.grafts,ks=Object.keys(G).sort();
 if(!ks.length)return 0;
 let drawn=0;
 svNoWalk(()=>{
  for(let i=0;i<ks.length;i++){
   const sl=ks[i],id=G[sl];
   /* ---- 1. YUSAR FRONTIER GRAFTS ---- */
   if(id==='yusar:steatite_hv_rack'){
    W(-(ctx.sideX||1.4),(ctx.roofY||6)+.16,(ctx.frontZ||3)-.22,0,()=>{
     const st=new THREE.Color(ETMOD_COL.steatite),cu=new THREE.Color(ETMOD_COL.faradayCopper),dk=new THREE.Color(ETMOD_COL.vulcanDark);
     for(const sx of[-.56,.56])beam('gunmetal',[sx,-.42,-.18],[sx,0,0],.07,dk);
     box('gunmetal',0,0,0,1.56,.12,.52,dk);
     for(const sx of[-.56,0,.56]){
      for(let r=0;r<4;r++)cyl('alabaster',sx,.12+r*.14,0,r%2===0?.14:.09,.13,st,10);
      pole('bronze',[sx,.68,0],[sx,1.18,0],.022,cu,6);
      sph('glow',sx,1.21,0,.045,ETMOD_COL.leyTeal,1,8);
     }
     beam('bronze',[-.62,.74,0],[.62,.74,0],.035,cu);
    });
    drawn++;
   }else if(id==='yusar:faraday_copper_cage'){
    const cageX=(H.frame&&H.frame.blindGround)?(ctx.cx||0):(ctx.winX||0);
    const cageY=(ctx.y0||.5)+((H.frame&&H.frame.blindGround&&ctx.sh)?ctx.sh+.95:1.05);
    W(cageX,cageY,(ctx.frontZ||3)+.04,0,()=>{
     const cu=new THREE.Color(ETMOD_COL.faradayCopper);
     const cw=1.36,ch=1.56,cd=.22;
     for(let x=-2;x<=2;x++)pole('bronze',[x*(cw*.24),0,cd],[x*(cw*.24),ch,cd],.016,cu,6);
     for(let y=0;y<=3;y++)beam('bronze',[-cw*.5,y*(ch/3),cd],[cw*.5,y*(ch/3),cd],.022,cu);
     for(const sx of[-1,1]){
      beam('bronze',[sx*cw*.5,0,-.12],[sx*cw*.5,0,cd],.025,cu);
      beam('bronze',[sx*cw*.5,ch,-.12],[sx*cw*.5,ch,cd],.025,cu);
     }
     /* Copper earthing strap down facade to plinth */
     pole('bronze',[cw*.52,-(cageY-.25),-.06],[cw*.52,.25,.02],.02,cu,6);
    });
    drawn++;
   }else if(id==='yusar:chopped_celadon_hood'){
    W(ctx.doorX||0,(ctx.y0||.5)+(ctx.doorH||2.4)+.28,(ctx.frontZ||3)+.04,0,()=>{
     const dk=new THREE.Color(ETMOD_COL.vulcanDark),cel=new THREE.Color(ETMOD_COL.oliveCeladon);
     for(const sx of[-.72,.62])beam('gunmetal',[sx,-.32,0],[sx,.08,.76],.06,dk);
     /* Sawed-off asymmetrical celadon roof slice bolted at an industrial angle */
     psurf('tile',(u,v)=>[lerp(-.92,.78,u),lerp(.24,-.06,v)+u*.09,lerp(0,.84,v)],3,2,cel);
     psurf('tile',(u,v)=>[lerp(-.92,.78,u),lerp(.20,-.10,v)+u*.09,lerp(0,.84,v)],3,2,dk,{flip:true});
    });
    drawn++;
   }else if(id==='yusar:shibuya_lumen_totem'){
    W(ctx.sideX||2.2,(ctx.y0||.5)+.65,(ctx.frontZ||3)+.10,0,()=>{
     const dk=new THREE.Color(ETMOD_COL.vulcanDark);
     box('gunmetal',0,0,.14,.34,2.15,.18,dk);
     box('glow',-.06,.18,.24,.07,1.78,.03,new THREE.Color(ETMOD_COL.hvAmber));
     box('glow',.08,.38,.24,.05,1.38,.03,new THREE.Color(ETMOD_COL.leyTeal));
     sagRope('iron',[0,1.95,.14],[-1.15,1.45,.04],.24,.025,dk,6);
     haloAt(0,1.1,.28,ETMOD_COL.hvAmber,false);
    });
    drawn++;
   }else if(id==='yusar:alkali_hydro_vat'){
    W(ctx.yardX||-2.6,0,ctx.yardZ||3.6,0,()=>{
     const dk=new THREE.Color(ETMOD_COL.vulcanDark);
     box('gunmetal',0,0,0,1.24,.22,.78,dk);
     cyl('glow',-.26,.22,0,.28,.86,new THREE.Color(ETMOD_COL.alkaliGreen),12);
     cyl('glass',-.26,.20,0,.31,.90,P('glass'),12);
     cyl('gunmetal',-.26,1.10,0,.33,.10,dk,12);
     cyl('gunmetal',.34,.22,0,.18,.68,dk,10);
     beam('bronze',[-.26,1.02,0],[.34,.86,0],.035,new THREE.Color(ETMOD_COL.faradayCopper),true,6);
     haloAt(-.26,.65,0,ETMOD_COL.alkaliGreen,false);
    });
    drawn++;
   }
   /* ---- 2. FARPORT / EXILE MARITIME DONOR GRAFTS (zero red!) ---- */
   else if(sl==='G.awning'){
    W(ctx.doorX||0,(ctx.y0||.5)+(ctx.doorH||2.4)+.26,(ctx.frontZ||3)+.04,0,()=>{
     const dw=new THREE.Color(ETMOD_COL.driftOak),slCol=new THREE.Color(ETMOD_COL.stormSlate);
     for(const sx of[-.72,.72])beam('timber',[sx,-.30,0],[sx,.04,.78],.07,dw);
     psurf('planks',(u,v)=>[lerp(-.88,.88,u),lerp(.24,-.04,v),lerp(0,.82,v)],3,2,id.indexOf('exiles')>=0?slCol:new THREE.Color(0xc89648));
     psurf('planks',(u,v)=>[lerp(-.88,.88,u),lerp(.20,-.08,v),lerp(0,.82,v)],3,2,dw,{flip:true});
    });
    drawn++;
   }else if(sl==='G.grill'){
    W(ctx.winX||0,(ctx.y0||.5)+1.05,(ctx.frontZ||3)+.08,0,()=>{
     const ir=P('iron');
     for(let k=-2;k<=2;k++)pole('iron',[k*.22,0,.14],[k*.22,1.35,.14],.018,ir,6);
     ring('bronze',0,.68,.15,.36,.024,P('bronze'),0,PI*.5);
    });
    drawn++;
   }else if(sl==='G.parapet'){
    W(ctx.sideX||1.8,ctx.roofY||6,ctx.frontZ||2.5,0,()=>{
     beam('iron',[0,0,0],[0,.85,.65],.06,P('iron'));
     cyl('bronze',0,.72,.62,.11,.06,P('bronze'),8);
    });
    drawn++;
   }else if(sl==='G.light'&&H.region!=='exiles'){
    W((ctx.doorX||0)+.95,(ctx.y0||.5)+2.05,(ctx.frontZ||3)+.04,0,()=>{
     beam('iron',[0,0,0],[0,.14,.38],.03,P('iron'));
     box('bronze',0,-.24,.38,.22,.28,.22,P('bronze'));
     box('alabaster',0,-.20,.38,.16,.20,.16,etKeyCol('alabaster'));
     haloAt(0,-.10,.38,0xffcf88,false);
    });
    drawn++;
   }else if(sl==='G.yard'){
    W(ctx.yardX||-2.5,0,ctx.yardZ||3.5,0,()=>{
     cyl('stone',0,0,0,.52,.62,new THREE.Color(ETMOD_COL.scoria),10);
     cyl('timber',.82,0,0,.22,.68,new THREE.Color(ETMOD_COL.driftOak),10);
     box('timber',.82,.58,0,1.05,.06,.06,P('timber'));
    });
    drawn++;
   }
  }
 });
 return drawn;
}

const ETMOD_DRAW={
 plan_hex:()=>{},
 plan_multi_hex:()=>{},
 plan_canal_infill:()=>{},
 style_poor:()=>{},
 style_common:()=>{},
 style_ministry:()=>{},
 style_court:()=>{},
 reg_core:()=>{},
 reg_farport_upper:()=>{},
 reg_farport_low:()=>{},
 reg_yusar_border:()=>{},
 reg_exiles:()=>{},

 reed_hex_hip:c=>etModFlaredHexHip(c.R||3.5,c.y||3,c.h||2.5,{mk:'reed',col:P('reed'),flare:.24}),
 grey_tile_hex_hip:c=>etModFlaredHexHip(c.R||4.2,c.y||3,c.h||2.8,{mk:'tile',col:P('tile'),flare:.28}),
 celadon_flare_hex:c=>etModFlaredHexHip(c.R||4.6,c.y||4,c.h||3.2,{mk:'celadon',col:etKeyCol('celadon'),flare:.36}),
 chongyan_double_celadon:c=>etModDoubleHexHip(c.R||5.4,c.y||5,c.h||4.2,{mk:'celadon',col:etKeyCol('celadon'),flare:.42,forbidGold:!!(c.H&&c.H.style.forbidGold)}),
 gilt_bronze_ogee:c=>etModOgee(c.R||4.8,c.y||5,c.h||4.8,{mk:'gilt',finialMk:c.H&&c.H.style.forbidGold?'bronze':'gold'}),
 canal_deco_parapet:c=>etParapet(c.w||5.6,c.d||8.4,c.y||5,.75,{crown:true,crownW:2.2,steps:3}),
 canal_flared_hip:c=>etHip(c.w||6.6,c.d||9.6,c.y||6,2.8,{mk:'tile',col:P('tile'),flare:.32}),
 storm_slate_hex:c=>etModFlaredHexHip(c.R||4.5,c.y||4,c.h||3.0,{mk:'tile',col:new THREE.Color(ETMOD_COL.stormSlate),cap:P('verdigris'),flare:.28}),
 olive_celadon_hex:c=>etModFlaredHexHip(c.R||4.8,c.y||4,c.h||3.2,{mk:'tile',col:new THREE.Color(ETMOD_COL.oliveCeladon),cap:P('bronze'),flare:.34}),
 exile_observatory_ogee:c=>etModOgee(c.R||4.8,c.y||5,c.h||4.8,{mk:'scale',col:P('gunmetal'),finialMk:'bronze'}),
 knockdown_plank_hip:c=>etModFlaredHexHip(c.R||4.0,c.y||3.5,c.h||2.5,{mk:'planks',col:P('timberL'),cap:P('timber'),flare:.20}),

 silt_battered:c=>box('silt',c.x||0,c.y||0,c.z||0,c.w||4,c.h||2.8,.3,P('silt')),
 wright_pattern_block:c=>etBlockScreen(c.w||4,c.h||2.4,c.y||0,c.z||0,{s:.4}),
 white_lime_canal:c=>box('lime',c.x||0,c.y||0,c.z||0,c.w||4,c.h||3,.3,P('lime')),
 pale_buff_brick:c=>box('brick',c.x||0,c.y||0,c.z||0,c.w||4,c.h||3.2,.3,P('brick')),
 alabaster_onyx_court:c=>box('alabaster',c.x||0,c.y||0,c.z||0,c.w||3.6,c.h||3.2,.12,etKeyCol('alabaster')),
 basalt_storm_ashlar:c=>box('stone',c.x||0,c.y||0,c.z||0,c.w||4,c.h||3,.34,new THREE.Color(ETMOD_COL.basalt)),
 scoria_palagonite:c=>box('stone',c.x||0,c.y||0,c.z||0,c.w||4,c.h||3,.34,new THREE.Color(ETMOD_COL.scoria)),
 pegged_oak_planks:c=>etModTimberWall(c.w||4,c.y||0,c.h||2.8,[]),

 buttress_none:()=>{},
 lime_stepped_quoins:c=>etModHexButtresses(0,0,c.R||4,c.y||0,c.h||3,c.H||{slots:{buttress:'lime_stepped_quoins'},region:'core'}),
 grundtvig_organ_piers:c=>etModHexButtresses(0,0,c.R||4.5,c.y||0,c.h||4,c.H||{slots:{buttress:'grundtvig_organ_piers'},wealth:'rich',region:'core'}),
 gunmetal_deco_fins:c=>etModHexButtresses(0,0,c.R||4.5,c.y||0,c.h||4,c.H||{slots:{buttress:'gunmetal_deco_fins'},region:'core'}),
 battered_bastion_quoins:c=>etModHexButtresses(0,0,c.R||4.5,c.y||0,c.h||4,c.H||{slots:{buttress:'battered_bastion_quoins'},region:'yusar_border'}),
 pegged_timber_braces:c=>etModHexButtresses(0,0,c.R||4,c.y||0,c.h||3,c.H||{slots:{buttress:'pegged_timber_braces'},region:'farport_low'}),

 plank_dark_shutters:c=>box('shutter',c.x||0,c.y||1,c.z||0,.45,1.1,.05,P('timberL')),
 deco_stepped_shutters:c=>etStepHead(c.x||0,c.y||2.4,c.z||0,1.1,{}),
 gothic_lancet_triplets:c=>etLancets(c.x||0,c.y||1,c.z||0,{n:3,w:.55,gap:.18,h:2.1,step:.25,light:'onyx'}),
 alabaster_tracery_wheel:c=>etOculus(c.x||0,c.y||2.2,c.z||0,.55,{mk:'bronze',col:P('bronze'),lit:true}),
 farport_storm_shutters:c=>box('gunmetal',c.x||0,c.y||1,c.z||0,.52,1.25,.06,P('gunmetal')),
 frontier_barred_lancets:c=>etLancet(c.x||0,c.y||1.2,c.z||0,.62,1.65,{light:'onyx',barCol:P('bronze')}),
 knockdown_louvre_band:c=>box('shutter',c.x||0,c.y||1,c.z||0,.55,1.15,.05,P('shutterC')),

 painted_chalk_face:c=>etModPortalTrim(c.x||0,c.y||2.2,c.z||0,1.1,{region:'core',slots:{ancestor:'painted_chalk_face'},style:{}}),
 terracotta_door_mask:c=>etModPortalTrim(c.x||0,c.y||2.3,c.z||0,1.2,{region:'core',slots:{ancestor:'terracotta_door_mask'},style:{}}),
 lead_door_mask:c=>etModPortalTrim(c.x||0,c.y||2.3,c.z||0,1.2,{region:'core',slots:{ancestor:'lead_door_mask'},style:{}}),
 gilt_corbel_head:c=>etModPortalTrim(c.x||0,c.y||2.6,c.z||0,1.4,{region:'core',slots:{ancestor:'gilt_corbel_head'},style:{forbidGold:!!(c.H&&c.H.style.forbidGold)}}),
 exile_chiselled_blank:c=>etModPortalTrim(c.x||0,c.y||2.3,c.z||0,1.2,{region:'exiles',slots:{ancestor:'exile_chiselled_blank'},style:{forbidGold:true}}),
 exile_driftwood_board:c=>etModPortalTrim(c.x||0,c.y||2.3,c.z||0,1.2,{region:'exiles',slots:{ancestor:'exile_driftwood_board'},style:{forbidGold:true}}),
 exile_open_figurehead:c=>etModPortalTrim(c.x||0,c.y||2.4,c.z||0,1.3,{region:'exiles',slots:{ancestor:'exile_open_figurehead'},style:{forbidGold:true}}),

 lintel_state_mask:()=>{},
 chiselled_blank:()=>{},
 driftwood_board:()=>{},
 open_eyed_figurehead:()=>{},

 cyber_none:()=>{},
 pneumatic_standpipe:c=>etModCyberDress({sideX:1.6,y0:.4,frontZ:2,wallH:4.8,spanW:5},c.H||{region:'core',slots:{cyber_state:'pneumatic_standpipe'},style:{}}),
 talking_head_console:c=>etModCyberDress({sideX:1.6,y0:.4,frontZ:2,wallH:4.8,spanW:5},c.H||{region:'core',seed:7,slots:{cyber_state:'talking_head_console'},style:{}}),
 host_cyan_bus:c=>etModCyberDress({sideX:1.6,y0:.4,frontZ:2,wallH:4.8,spanW:5},c.H||{region:'core',slots:{cyber_state:'host_cyan_bus'},style:{forbidCyan:false}}),
 farport_cargo_davit:c=>etModCyberDress({sideX:1.8,y0:.5,frontZ:2.4,wallH:5.2,spanW:6},c.H||{region:'farport_upper',slots:{cyber_state:'farport_cargo_davit'},style:{}}),
 knockdown_tally_hoist:c=>etModCyberDress({sideX:0,y0:.6,frontZ:2.4,wallH:4.6,spanW:5},c.H||{region:'farport_low',slots:{cyber_state:'knockdown_tally_hoist'},style:{}}),
 frontier_decon_trough:c=>etModCyberDress({sideX:1.8,y0:.5,frontZ:2.4,wallH:5.2,yardX:-2,yardZ:3.4,spanW:6},c.H||{region:'yusar_border',slots:{cyber_state:'frontier_decon_trough'},style:{}}),
 exile_smuggler_rig:c=>etModCyberDress({sideX:1.8,y0:.5,frontZ:2.4,wallH:5.6,sh:3.0,yardX:-2.2,yardZ:3.4,spanW:6},c.H||{region:'exiles',slots:{cyber_state:'exile_smuggler_rig'},style:{seaGallery:true}}),

 crest_plain:()=>{},
 celadon_owl_horns:c=>etModCrest(0,c.y||6,0,3.8,c.H||{region:'core',slots:{crest:'celadon_owl_horns','F.roof':'celadon_flare_hex'},frame:{},style:{}}),
 alabaster_hex_lantern:c=>etModCrest(0,c.y||6,0,4.2,c.H||{region:'core',slots:{crest:'alabaster_hex_lantern','F.roof':'celadon_flare_hex'},frame:{},style:{}}),
 bronze_lotus_finial:c=>etModCrest(0,c.y||6,0,3.8,c.H||{region:'exiles',slots:{crest:'bronze_lotus_finial','F.roof':'storm_slate_hex'},frame:{},style:{forbidGold:true}}),
 gold_court_spire:c=>etModCrest(0,c.y||6,0,4.2,c.H||{region:'core',slots:{crest:'gold_court_spire','F.roof':'celadon_flare_hex'},frame:{},style:{forbidGold:!!(c.H&&c.H.style.forbidGold)}}),
 wood_ridge_monitor:c=>etModCrest(0,c.y||6,0,3.8,c.H||{region:'farport_low',slots:{crest:'wood_ridge_monitor','F.roof':'knockdown_plank_hip'},frame:{},style:{}}),

 sign_none:()=>{},
 cobalt_shop_banner:c=>etModSignage({sideX:1.8,doorX:0,doorW:1.2,y0:.4,frontZ:2.4,yardX:-2,yardZ:3.2},c.H||{region:'core',slots:{signage:'cobalt_shop_banner'},style:{}}),
 state_porcelain_plaque:c=>etModSignage({sideX:1.8,doorX:0,doorW:1.2,y0:.4,frontZ:2.4,yardX:-2,yardZ:3.2},c.H||{region:'core',slots:{signage:'state_porcelain_plaque'},style:{}}),
 censorate_warn_stele:c=>etModSignage({sideX:1.8,doorX:0,doorW:1.2,y0:.4,frontZ:2.4,yardX:-2,yardZ:3.2},c.H||{region:'yusar_border',slots:{signage:'censorate_warn_stele'},style:{}}),
 exile_tarred_numeral:c=>etModSignage({sideX:1.8,doorX:0,doorW:1.2,y0:.4,frontZ:2.4,yardX:-2,yardZ:3.2},c.H||{region:'exiles',slots:{signage:'exile_tarred_numeral'},style:{}})
};

if(typeof module!=='undefined'){
 module.exports={
  ETMOD_COL,
  ETMOD_DRAW,
  etDrawGrafts,
  etModWallMk,
  etModWallCol,
  etModRoofSpec,
  etModTimberWall,
  etModFlaredHexHip,
  etModDoubleHexHip,
  etModLozengeHip,
  etModOgee,
  etModCrest,
  etModHexButtresses,
  etModPortalTrim,
  etModCyberDress,
  etModSignage
 };
}

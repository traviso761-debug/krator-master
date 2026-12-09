// prefix: et
/* ================================================================= ETERNIAN: the towers, drawn (etTowerDraw) and their defs
   The drawer of extra/88t-et-tower-record.js (ETTOWER): it draws a record and decides nothing. One hexagonal shaft:
     the plinth and the door's steps; a podium of two storeys; the shaft in its bands, each a storey's six walls with steel
     windows (a suite's two a face, an office's two, a stack's none and an alabaster seam), corner piers or reeds carried past
     the band's top; at each setback a paved ledge behind a parapet, planted or lamped, a door onto it; the crown.
   Every storey is hollow: a floor (a hexagon less the flights' well, registered with svFloor), a straight flight a storey along
   the back face (face 4), each over the last, set at the top band's radius so the well runs straight through the setbacks; the
   furniture a floor's use asks for (the record's floorsOf), placed with FURNISH as etTrade places a house's.
   A bureau is two shafts back to back, their stairs against a solid record bar of block between them, a door on each street.
   Owed (KNOWN_ISSUES.md): rooms inside a floor (a suite's floor is one room), a way out onto a garden crown. */
function etTowerCol(k){return k==='brick'?P('brick'):k==='block'?P('block'):k==='silt'?P('silt'):P('lime');}
/* a hexagonal floor of circumradius R, its top at y, t thick, less the well {x0, x1, zo, zi}: up to four convex pieces, drawn and walked */
function etTowerFloor(mk,R,y,t,col,well){
 const hex=etHex(R);
 if(!well){prism(mk,hex,y-t,y,col);svFloor(hex,y);return;}
 const mid=svClip(svClip(hex,[0,well.zo],[0,1]),[0,well.zi],[0,-1]);
 const parts=[svClip(hex,[0,well.zi],[0,1]),svClip(mid,[well.x0,0],[-1,0]),svClip(mid,[well.x1,0],[1,0])];
 if(R*ET_HEX_AP+well.zo>.5)parts.push(svClip(hex,[0,well.zo],[0,-1]));   /* behind the flights, where a lower band is wider */
 for(const p of parts)if(p.length>=3){prism(mk,p,y-t,y,col);svFloor(p,y);}}
/* a band's windows on a face fw wide: their middles, width, height and sill (null: a stack's blank face) */
function etTowerWin(part,fw){
 const xs=n=>n===3?[-fw*.3,0,fw*.3]:[-fw/4,fw/4];
 if(part==='band_suite_one')return fw>=9.5?{xs:xs(3),w:1.6,h:2.2,y:.7}:{xs:xs(2),w:1.8,h:2.2,y:.7};
 if(part==='band_suite_three')return {xs:xs(fw>=8?3:2),w:1.2,h:1.6,y:.95};
 if(part==='band_office')return {xs:xs(fw>=8?3:2),w:1.4,h:1.6,y:.95};
 return null;}
/* a storey's openings on face k (1 the front, 4 the back, where the flights run) */
function etTowerOpens(H,lv,k,fw,blindBack){
 const F=H.frame,S=H.slots,op=[];
 if(k===4&&blindBack)return op;
 const win=(x,w,h,y,head)=>op.push({x,w,h,y,steel:true,shut:false,head});
 if(lv.pod){const pd=S.podium;
  if(lv.s===0){
   if(k===1){op.push({x:0,w:F.door.w,h:F.door.h,door:true,mask:true,maskMetal:F.programme==='suite'?'terracotta':'lead',leaf:S.door==='door_gold'?P('gold'):P('bronze')});
    if(pd!=='podium_blind')for(const sx of [-1,1])win(sx*(fw/2-1.7),1.2,2.5,.5);}
   else if(pd==='podium_arcade')for(const x of [-fw*.3,0,fw*.3])win(x,1.4,2.7,.45);
   else if(pd==='podium_hall')win(0,Math.max(2,fw-4.4),2.6,.6);}
  else if(pd==='podium_arcade')for(const x of [-fw*.3,0,fw*.3])win(x,1.2,1.9,.9,'flat');
  else if(pd==='podium_hall')for(const sx of [-1,1])win(sx*fw/4,1.6,2.0,.85,'flat');
  return op;}
 const head=lv.first?undefined:'flat',wn=etTowerWin(lv.part,fw),ledgeDoor=lv.first&&k===1&&!!wn;
 if(wn)for(const x of wn.xs)if(!(ledgeDoor&&Math.abs(x)<.01))win(x,wn.w,wn.h,wn.y,head);
 if(ledgeDoor)op.push({x:0,w:1.1,h:2.3,door:true,mask:false,leaf:P('bronze')});   /* out onto the ledge */
 return op;}
/* what a floor's use asks for: [key, face (or -1 the middle), inset from the face (or z from the middle), turn] */
function etTowerFurn(use,suites,storey){
 if(use==='hall')return [['eternian_common_register_desk',-1,-.6],['eternian_court_gallery_bench',0,.5],['eternian_court_gallery_bench',2,.5],['eternian_court_alabaster_lamp',3,.6],['eternian_common_mask_shelf',5,.4]];
 if(use==='office')return [['eternian_common_register_desk',0,1.3],['eternian_common_register_desk',2,1.3],['eternian_common_archive_shelf',3,.45],['eternian_common_archive_shelf',5,.45]];
 if(use==='reading')return [['eternian_common_exam_desk',0,1.3],['eternian_common_exam_desk',2,1.3],['eternian_common_tube_rack',3,.5],['eternian_common_archive_shelf',5,.45]];
 if(use==='stack')return [['eternian_common_archive_shelf',0,.45],['eternian_common_archive_shelf',2,.45],['eternian_common_archive_shelf',3,.45],['eternian_common_archive_shelf',5,.45]];
 if(suites===1)return [['eternian_court_canopy_bed',3,1.5],['eternian_court_ancestor_niche',0,.45],['eternian_court_alabaster_lamp',2,.6],['eternian_court_gallery_bench',5,.5],['eternian_common_table',-1,.9]].concat(storey%2?[['eternian_court_visor_case',1,.5]]:[]);
 return [['eternian_common_bed',0,1.3],['eternian_common_bed',2,1.3],['eternian_common_bed',5,1.3],['eternian_common_chest',3,.5],['eternian_common_table',-1,.9]];}

/* one shaft in the current frame, its front on +z. o.blindTo: face 4 is blank below this storey (a twin's, against the bar) */
function etTowerShaft(H,o){o=o||{};
 const F=H.frame,S=H.slots,St=H.style,G=F.plinth,AP=ET_HEX_AP;
 const col=etTowerCol,fr=k=>new THREE.Color(col(k)).multiplyScalar(.9),ls=P('limeShade'),sd=P('stoneD');
 const reeds=S.flutes==='flutes_reeds',FL=ETTOWER.floorsOf(H);
 /* the storeys, from the ground: the podium's two, then the shaft's by band */
 const L=[],y2=G+2*F.podSh;
 for(let s=0;s<2;s++)L.push({s,y:G+s*F.podSh,h:F.podSh,R:F.podR,m:St.mk,pod:true});
 F.bands.forEach((b,i)=>{for(let k=b.from;k<b.to;k++)L.push({s:2+k,y:y2+k*F.sh,h:F.sh,R:b.R,m:St.upMk,band:i,first:k===b.from,part:S['band.'+i]});});
 const Rt=F.bands[F.bands.length-1].R,apT=Rt*AP;
 /* the flights' well, at the top band's back wall on every storey */
 const sw=1.0,run=Math.min(Rt-1.4,6.2),zo=-(apT-.3),zi=zo+sw+.12,zc=zo+sw/2+.06,well={x0:-run/2,x1:run/2,zo,zi};

 /* the plinth, the ground floor */
 prism('stone',etHex(F.podR+.4),0,G,sd);prism('paving',etHex(F.podR-.1),G-.02,G+.03,P('paving'));svFloor(etHex(F.podR-.1),G+.03);

 /* the walls, storey by storey */
 for(const lv of L){const ap=lv.R*AP,fw=lv.R;
  etHexFaces(ap,(k)=>{etWall(fw,lv.y,lv.h,lv.m,col(lv.m),etTowerOpens(H,lv,k,fw,o.blindTo!=null&&lv.s<o.blindTo),{frame:fr(lv.m)});});}

 /* the floors over the ground and the flights between them: a floor reaches the walls of the storey under it, so at a setback
    it is the ledge too, and is paved */
 for(let j=1;j<L.length;j++){const lo=L[j-1],lv=L[j],ledge=lo.R>lv.R+.01;
  etTowerFloor(ledge?'paving':'timber',lo.R-.2,lv.y,.2,ledge?P('paving'):P('timber'),well);
  svStair(-run/2,zc,lo.y,lv.y,PI/2,{w:sw,run,col:P('timberL'),scol:P('timber'),rail:'left'});}

 /* the corners and the cornices, band by band (the podium is a band of its own): piers, or reeds on the faces' ends; carried
    past the band's top where a ledge follows */
 const spans=[{y0:G,y1:y2,R:F.podR,m:St.mk,pod:true}].concat(F.bands.map((b,i)=>({y0:y2+b.from*F.sh,y1:y2+b.to*F.sh,R:b.R,m:St.upMk,i,last:i===F.bands.length-1})));
 for(const sp of spans){const ap=sp.R*AP,fw=sp.R,up=sp.last?0:1.3,h=sp.y1-sp.y0;
  for(let c=0;c<6;c++){const a=c*PI/3,x=sp.R*Math.cos(a),z=sp.R*Math.sin(a),pw=sp.pod?.85:(reeds?.5:.7);
   box(sp.m,x,sp.y0,z,pw,h+up,pw,fr(sp.m),PI/2-a);
   if(up)box('lime',x,sp.y1+up,z,pw+.2,.16,pw+.2,ls,PI/2-a);}
  etHexFaces(ap,(k)=>{
   if(k===4&&o.blindTo!=null&&sp.pod)return;
   box('lime',0,sp.y1-.3,.22,fw+.3,.3,.3,ls);   /* the cornice, a celadon frieze under it */
   box('celadon',0,sp.y1-.62,.17,fw-(sp.pod?1.2:2.8),.3,.05,etKeyCol('celadon'));
   /* the portal: a reeded pier the podium's height either side of the door, a bronze bar between them at the first floor */
   if(sp.pod&&k===1){for(const sx of [-1,1]){const x=sx*(F.door.w/2+.75);box('lime',x,sp.y0,.3,.6,h-.62,.3,ls);etFlutes(x-.27,x+.27,sp.y0+.3,sp.y1-.9,.47,2,col('lime'));}
    box('bronze',0,sp.y0+F.podSh-.12,.2,F.door.w+.9,.14,.1,P('bronze'));}
   /* a band's window strips: a verdigris spandrel under each sill, lime pilasters between the strips carried up as fins */
   const wn=sp.pod?null:etTowerWin(S['band.'+sp.i],fw),blind=k===4&&o.blindTo!=null;
   if(wn){const n0=blind?Math.max(0,o.blindTo-2-F.bands[sp.i].from):0,ya=sp.y0+n0*F.sh;
    if(ya<sp.y1-.01){
     for(let j=n0;j<F.bands[sp.i].to-F.bands[sp.i].from;j++){const y=sp.y0+j*F.sh;
      for(const x of wn.xs)if(!(j===0&&k===1&&Math.abs(x)<.01))box('verdigris',x,y+.1,.17,wn.w+.1,wn.y-.26,.04,P('verdigris'));}
     const pit=wn.xs.length===3?fw*.3:fw/2,ps=wn.xs.length===3?[-pit/2,pit/2]:[0];
     for(const x of ps){const y0=ya+(k===1&&Math.abs(x)<.01?F.sh:0);box('lime',x,y0,.22,.34,sp.y1-y0+up*.55,.14,ls);}}}
   /* a stack's string courses, a storey apart: the only scale a blank face has */
   if(H.wealth==='stack'&&!sp.pod)for(let y=sp.y0+F.sh;y<sp.y1-.5;y+=F.sh)box('lime',0,y-.08,.19,fw+.1,.16,.1,ls);
   if(reeds&&!sp.pod)for(const sx of [-1,1]){const xa=sx*(fw/2-.35),xb=sx*(fw/2-1.25);etFlutes(Math.min(xa,xb),Math.max(xa,xb),sp.y0,sp.y1+up*.7,.2,3,ls);}
   /* a stack's seam: one strip of alabaster up each face, lit from the stacks behind */
   if(H.wealth==='stack'&&!(k===1&&sp.pod))box('alabaster',0,sp.y0+(sp.pod?3.2:.5),.17,.42,h-(sp.pod?3.8:1.0),.05,P('alabaster'));});}

 /* the ledges: a parapet on the wall under each setback (the podium's too), planted or lamped */
 const stubAt=S.bridge==='bridge_stub'&&F.bands.length>1?1:-1;
 for(let i=0;i<spans.length-1;i++){const sp=spans[i],ap=sp.R*AP,fw=sp.R,y=sp.y1,ter=i===0?S['terrace.0']||'terrace_paved':S['terrace.'+(i-1)];
  etHexFaces(ap,(k)=>{
   if(i===stubAt&&k===2){for(const sx of [-1,1]){const L2=(fw-1.6)/2;box('lime',sx*(.8+L2/2),y,0,L2,.9,.24,col('lime'));box('lime',sx*(.8+L2/2),y+.9,0,L2+.06,.08,.34,ls);}
    /* the stub: a deck on two brackets, railed, shut by a bronze gate until its tower is built */
    box('lime',0,y-.3,2.2,1.9,.3,4.0,ls);for(const sx of [-1,1]){box('lime',sx*.85,y,2.2,.2,.9,4.0,col('lime'));beam(sp.m,[sx*.6,y-2.4,.16],[sx*.6,y-.3,3.4],.3,fr(sp.m));}
    box('bronze',0,y,4.12,1.5,1.0,.08,P('bronze'));return;}
   box('lime',0,y,0,fw+.1,.9,.24,col('lime'));box('lime',0,y+.9,0,fw+.16,.08,.34,ls);});
  const rIn=sp.R-.95;
  for(let c=0;c<6;c++){const a=c*PI/3,x=rIn*Math.cos(a),z=rIn*Math.sin(a);
   if(ter==='terrace_planted'){cyl('glaze',x,y,z,.3,.5,etKeyCol('glaze'),10);cone('plain',x,y+.5,z,.42,1.5,new THREE.Color(0x3e5e3a),8);}
   else{box('bronze',x,y,z,.12,1.1,.12,P('bronze'));box('alabaster',x,y+1.1,z,.3,.34,.3,P('alabaster'));}}}

 /* the crown, on the roof's slab */
 {const y0=F.top,h=F.crownH-.25,y=y0+.25,rm=St.roofMk,uc=col(St.upMk);
  prism('lime',etHex(Rt+.2),y0,y,ls);
  if(S.crown==='crown_lantern'){
   prism('lime',etHex(Rt*.62),y,y+.5,ls);prism('alabaster',etHex(Rt*.5),y+.5,y+h*.58,P('alabaster'));
   for(const q of etHex(Rt*.5))box('bronze',q[0],y+.5,q[1],.24,h*.58-.5,.24,P('bronze'));
   etHexHip(Rt*.56,y+h*.58,h*.42-.5,{mk:rm,ov:.45});cone('verdigris',0,y+h-.55,0,.22,.9,P('verdigris'),6);}
  else if(S.crown==='crown_garden'){
   etHexFaces(apT,()=>{box('lime',0,y,0,Rt+.1,1.0,.24,col('lime'));box('lime',0,y+1.0,0,Rt+.16,.08,.34,ls);});
   for(let c=0;c<6;c++){const a=c*PI/3,x=(Rt-1.3)*Math.cos(a),z=(Rt-1.3)*Math.sin(a);cyl('glaze',x,y,z,.4,.6,etKeyCol('glaze'),10);cone('plain',x,y+.6,z,.6,1.9,new THREE.Color(0x3e5e3a),8);}
   for(const q of etHex(2.0))box('bronze',q[0],y,q[1],.18,2.3,.18,P('bronze'));
   etHexHip(2.3,y+2.3,Math.max(.6,h-2.9),{mk:rm,ov:.4});}
  else if(S.crown==='crown_ogee'){
   prism('lime',etHex(Rt*.92),y,y+.45,ls);etOgee(Rt*.92+.3,y+.45,(h-.45)/1.3,{mk:rm,seg:6,a0:0,col:etKeyCol(rm)});}
  else{/* stepped: three drums, the middle one alabaster between piers, a verdigris needle */
   const a=h*.26,b=h*.3,c=h*.22,R1=Rt*.8,R2=Rt*.56,R3=Rt*.32;
   prism(St.upMk,etHex(R1),y,y+a,uc);etHexFaces(R1*AP,()=>box('lime',0,y+a-.2,.04,R1+.2,.2,.2,ls));
   prism('alabaster',etHex(R2),y+a,y+a+b,P('alabaster'));for(const q of etHex(R2))box('lime',q[0],y+a,q[1],.4,b,.4,ls);
   prism('lime',etHex(R2+.25),y+a+b,y+a+b+.16,ls);prism(St.upMk,etHex(R3),y+a+b+.16,y+a+b+c,uc);
   cone('verdigris',0,y+a+b+c,0,R3*.7,h-(a+b+c),P('verdigris'),6);}}

 /* the furniture, a floor's use at a time (the record's floors: the same list the census reads) */
 for(const f of FL){const lv=L[f.storey],ap=lv.R*AP;
  for(const q of etTowerFurn(f.use,f.suites,f.storey)){
   if(q[1]<0){FURNISH(q[0],0,lv.y,q[2],0);continue;}
   if(q[1]===1&&(lv.first||lv.s===0))continue;   /* a door on the front face */
   const ph=PI/6+q[1]*PI/3,r=ap-q[2];FURNISH(q[0],r*Math.cos(ph),lv.y,r*Math.sin(ph),Math.atan2(-Math.cos(ph),-Math.sin(ph)));}}
}

function etTowerDraw(H){const F=H.frame;
 if(!F.twin){etTowerShaft(H);return;}
 /* a bureau: two shafts back to back, the record bar between them (solid block, an alabaster seam down each side) */
 const T=F.twin,blindTo=2+T.barTo,yPod=F.plinth+2*F.podSh,yTop=yPod+T.barTo*F.sh,bl=P('block'),ls=P('limeShade');
 W(0,0,T.dz,0,()=>etTowerShaft(H,{blindTo}));W(0,0,-T.dz,PI,()=>etTowerShaft(H,{blindTo}));
 const dLow=2*(T.dz-F.podR*ET_HEX_AP)-.2,dUp=T.gap-.2;
 if(dLow>.4)box('block',0,0,0,T.barW,yPod,dLow,bl);
 box('block',0,yPod,0,T.barW,yTop-yPod,dUp,bl);box('lime',0,yTop,0,T.barW+.3,.25,dUp,ls);
 for(const sx of [-1,1])box('alabaster',sx*(T.barW/2+.02),yPod+.6,0,.05,yTop-yPod-1.2,1.2,P('alabaster'));}

/* the defs: one a programme; a variant is a height (the record's storeys) */
function etTowerMakeDef(key,name,seedNum,programme,storeys,w,d,h,budget,wealthTag,note){
 defBuilding({key,name,seed:seedNum,variants:storeys.length,cls:'building',cut:true,w,d,h,budget,
  tags:{types:[programme==='suite'?'dwelling-multi':'civic'],wealth:wealthTag,style:'ministry'},note,
  build(o){const opt=o||{},v=opt.v|0;
   const seed=opt.seed!=null?opt.seed:KMODHOUSE.seedFor(seedNum,0,v);
   const H=opt.house||ETTOWER.house({wealth:programme,storeys:opt.storeys!=null?opt.storeys:storeys[v%storeys.length],seed,id:opt.id!=null?opt.id:(key+'#'+v),world:opt.world,capH:opt.capH});
   if(typeof CURREC!=='undefined'&&CURREC)CURREC.ettower=H;
   etTowerDraw(H);}});}
if(typeof defBuilding==='function'){
 etTowerMakeDef('et_tower_suite','Suite tower',7301,'suite',[9,12,16],29,29,64,130000,'rich',
  'a hexagonal tower of suites for the favoured caste (Fulcrum): a podium hall, the shaft stepping back twice behind planted ledges, a suite or three a floor, the grade rising with the floor, a crown of alabaster, celadon or a roof garden; 9, 12 and 16 storeys (ETTOWER on core/modhouse)');
 etTowerMakeDef('et_tower_bureau','Bureau tower',7302,'bureau',[8,12],23,43,48,150000,'rich',
  'accessory government (Fulcrum): two hexagonal shafts of offices back to back on a solid record bar, a door on each street; 8 and 12 storeys (ETTOWER on core/modhouse)');
 etTowerMakeDef('et_tower_stack','Stack tower',7303,'stack',[8,10],20,20,40,40000,'middle',
  'the Registry\'s stack tower (Fulcrum): a windowless hexagonal shaft of paper, an alabaster seam up each face, a reading room over the hall; 8 and 10 storeys (ETTOWER on core/modhouse)');
}

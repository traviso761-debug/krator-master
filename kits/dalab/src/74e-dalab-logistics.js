// ================================================================= DALAB — Realm logistics (PLAN-REVAMP.md D-R9) [G data]
// "Orderly, repeated, numbered: a realm that counts":
//   - dalab_caravan_yard: Great Caravan staging compound with slatted pack-lizard lines, numbered bale stacks, troughs & counting shed.
//   - dalab_road_station: Imperial circuit relay post with changing stable, sunken granary pit, heliograph mirror mast & God's post.
//   - dalab_tithe_barn: promoted & upgraded 42 m aisled tithe barn with Giant haulage doors + two-storey Counting House.
//   - dalab_causeway: raised battered earth way with stone culverts, living hedgerow shoulders, boundary steles & dual mound-stairs.

// Simplified painted folk letters / tally plaque for commoner & trader logistics buildings (ruling #9)
function dnFolkSign(x,y,z,ry,w,h,seed){
 const dk=dCol(DPAL.earthDark),crm=dCol(DPAL.cream),tq=dCol(DPAL.turq),f=loc(x,z,0,.04,ry);
 vB('dEarth',f[0],y,f[1],w,h,.06,ry,dk);
 const n=Math.max(3,Math.min(7,Math.floor(w/.48))),sp=(w-.2)/n,gw=h*.58;
 for(let i=0;i<n;i++){
  const u=-(n-1)*sp/2+i*sp,g=(((seed==null?17:seed)>>>0)+i*7)%5,p=loc(x,z,u,.08,ry),ink=i%3===0?tq:crm;
  const L=loc(p[0],p[1],-gw*.36,0,ry),R0=loc(p[0],p[1],gw*.36,0,ry);
  vB('dEarth',L[0],y+h*.18,L[1],.06,h*.64,.04,ry,ink);
  if(g===0||g===1||g===3)vB('dEarth',R0[0],y+h*.18,R0[1],.06,h*.64,.04,ry,ink);
  if(g===0||g===1||g===3)vB('dEarth',p[0],y+h*.74,p[1],gw*.78,.06,.04,ry,ink);
  if(g===0||g===2||g===3)vB('dEarth',p[0],y+h*.18,p[1],gw*.78,.06,.04,ry,ink);
  if(g===1||g===4)vB('dEarth',p[0],y+h*.46,p[1],gw*.72,.06,.04,ry,ink);
 }
}

// 1. GREAT CARAVAN STAGING YARD
function buildDalabCaravanYard(G,o){reseed(46501+((o&&o.v)|0));const CW=38,CD=32;
 const earth=dCol(DPAL.earth),st=dCol(DPAL.stone),cyc=dCol(DPAL.cyclopean),wood=dCol(DPAL.wood),grey=dCol(DPAL.woodGrey),sh=dCol(DPAL.shingle);
 vnReg('Great Caravan staging yard',0,0,23,11,{type:['market/shop','infrastructure']});
 vnReg('Caravan yard wall',0,0,23.5,3.2,{part:'wall'});
 dnEarthWall(0,0,0,CW,CD,0,2.8,5.8,{c:earth,stoneGate:true,relief:true,t:1.0});
 vnPaving(0,.02,0,CW-4,CD-4,0,st.clone().multiplyScalar(.9),80);
 /* two-storey Counting & Weigh-House (-z west): tally plaque, Eye seal, balcony */
 {const hx=-9.5,hz=-CD/2+5.8,hw=13,hd=8.2,h1=3.2,h2=2.8;
  vB('vStone',hx,0,hz,hw+.8,.37,hd+.8,0,cyc);
  kput('dEarthBat',[hx,.4,hz],null,[hw,h1,hd],earth);
  vB('vWood',hx,.4+h1,hz,hw-.2,h2,hd-.2,0,wood);
  vnHipRoof('vHipS',hx,.4+h1+h2,hz,hw-.2,hd-.2,2.2,0,sh,.9);
  dnEyeStandard(hx,.4+h1+h2+2.0,hz,0,.56,.9);
  vnDoor(hx,.4,hz+hd/2,0,1.6,2.3,'vWood',wood,vC(0x463424),false);
  dnFolkSign(hx,.4+2.5,hz+hd/2+.02,0,3.6,.44,46501);
  for(const dx of[-4.2,4.2]){vnWin(hx+dx,.4+1.3,hz+hd/2,0,.95,.95,'open','vWood',wood,true);vnWin(hx+dx,.4+h1+1.0,hz+hd/2-.1,0,.9,.95,'glass','vWood',wood,true);}}
 /* slatted sun-roof pack-lizard picket lines (+x range, 5 stalls with pack lizards & stone water trough) */
 {const sx=CW/2-4.2;
  for(let k=0;k<6;k++){const z=-10+k*4.0;vPst('vPostB',sx-2.6,0,z,.12,2.6,wood);vPst('vPostB',sx+2.2,0,z,.12,2.8,wood);
   if(k<5){vB('vWood',sx-.2,0,z+2.0,4.6,1.1,.12,0,grey);
    if(k%2===0)dnAnimal('lizard',sx-.2,0,z,rr(-.25,.25)-Math.PI/2,1.25,{});}}
  for(let i=-12;i<=12;i++)vB('vWood',sx-.2,2.75,i*.92,5.4,.06,.14,0,wood);
  vB('vStone',sx-3.2,0,8.2,1.4,.58,4.6,0,st);vB('vPanelB',sx-3.2,.48,8.2,1.05,.08,4.2,0,vC(0x2f7d74));}
 /* numbered cargo bale stacks on stone skids in the staging court */
 for(let b=0;b<3;b++){
  const bx=-9.5+b*6.2,bz=3.5;
  vB('vStone',bx,0,bz,3.8,.28,2.8,0,st);
  vnSacks(bx-.8,.28,bz,5);vnCrate(bx+1.0,.28,bz-.4,1.0,.15,wood);vnBarrel(bx+1.1,.28,bz+.7,.42,.95,wood);
  vPst('vPost',bx-1.6,.28,bz+1.2,.05,1.4,wood);dnFolkSign(bx-1.6,1.45,bz+1.2,0,.95,.32,46501+b*19);
 }
 for(const s of[-1,1])dnBannerPole(s*4.2,0,CD/2+1.4,0,5.8,dCol(s<0?DPAL.turq:DPAL.gold));
 dnFolk(-2,7,5,3.5);}

// 2. IMPERIAL CIRCUIT ROAD STATION & HELIOGRAPH RELAY
function buildDalabRoadStation(G,o){reseed(46511+((o&&o.v)|0));const W=26,D=22;
 const earth=dCol(DPAL.earth),st=dCol(DPAL.stone),cyc=dCol(DPAL.cyclopean),wood=dCol(DPAL.wood),sh=dCol(DPAL.shingle);
 vnReg('Road relay station',0,0,16,15,{type:['civic','infrastructure']});
 dnEarthWall(0,0,0,W,D,0,2.5,4.4,{c:earth,stoneGate:true,t:.9});
 for(const sx of[-3.0,3.0])dnPeltaShield(sx,2.15,D/2+.55,0,.56,sx<0);
 vnPaving(0,.02,2,18,14,0,st,28);
 /* courier lodge & lizard changing stable (-z) */
 {const lz=-D/2+4.6;
  kput('dEarthBat',[-4.8,0,lz],null,[11,3.2,6.8],earth);
  vnHipRoof('vHipS',-4.8,3.2,lz,11,6.8,2.1,0,sh,.9);
  vnDoor(-4.8,0,lz+3.4,0,1.25,2.1,'vWood',wood,vC(0x4a3828),false);
  dnFolkSign(-4.8,2.3,lz+3.42,0,2.6,.36,46511);
  for(const dx of[-3.4,3.4])vnWin(-4.8+dx,1.25,lz+3.4,0,.85,.85,'open','vWood',wood,true);
  /* 2 relay lizard stalls on +x of lodge */
  for(const sx of[2.6,6.8])for(const sz of[lz-2.6,lz+2.6])vPst('vPostB',sx,0,sz,.12,2.6,wood);
  vnShedRoof(4.7,2.55,lz,5.2,6.2,.5,0,'vThatchB',dCol(DPAL.thatch),.35,.2);
  dnAnimal('lizard',4.7,0,lz,-.2,1.2,{frill:true});}
 /* sunken stone-rimmed emergency granary pit (-x front) */
 dnDrum('dStoneDrum',-7.2,0,4.6,2.4,.65,cyc);kput('dConeTile',[-7.2,.55,4.6],null,[2.75,1.6,2.75],null);
 /* towering 13.5 m timber-and-stone Heliograph Signal-Mirror Mast (+x front) + God's post */
 {const mx=6.8,mz=4.4;
  vB('vStone',mx,0,mz,3.4,1.2,3.4,0,cyc);
  for(const sx of[-1,1])for(const sz of[-1,1])vBeam([mx+sx*1.2,1.1,mz+sz*1.2],[mx+sx*.35,12.2,mz+sz*.35],.14,wood,'vPost');
  for(let y=3.5;y<12;y+=2.8){const sp=1.2-.8*(y/12);vB('vWood',mx,y,mz,sp*2+.2,.1,.1,0,wood);vB('vWood',mx,y,mz,.1,.1,sp*2+.2,0,wood);}
  vB('vWood',mx,12.2,mz,2.2,.18,2.2,0,wood);
  /* gimballed polished gilt heliograph mirror disc */
  kput('dGiltDisc',[mx,13.3,mz],vQ(.35,-.18,0),[1.05,1.05,.12],null);
  kput('dRing',[mx,13.3,mz],vQ(.35,-.18,0),[1.18,1.18,.8],null);}
 dnGodPost(-2.8,0,D/2+1.2,3.8);dnFolk(-1,5.5,2,1.8);}

// 3. PROMOTED REALM TITHE BARN & COUNTING HOUSE (from nl_tithebarn, upgraded with cyclopean base, Giant haul bays & Eye standard)
function buildDalabTitheBarn(G,o){reseed(46521+((o&&o.v)|0));const W=42,D=22;
 const earth=dCol(DPAL.earth),cyc=dCol(DPAL.cyclopean),st=dCol(DPAL.stone),tr=dCol(DPAL.trim),wood=dCol(DPAL.wood),grey=dCol(DPAL.woodGrey),sh=dCol(DPAL.shingle);
 vnReg('Realm tithe barn and counting house',0,0,23,12.5,{landmark:true,type:['civic','industry']});
 vB('dBlockB',0,0,0,W+1.2,.57,D+1.2,0,cyc);
 /* 1. 30 m aisled tithe barn (-x..+6): battered earth walls, cyclopean buttresses, Giant-height 4.2 m haul doors */
 {const bx=-5.2,BW=29.5,BD=14.6,BH=6.0;
  kput('dEarthBat',[bx,.6,-1.0],null,[BW,BH,BD],earth);
  for(let k=-3;k<=3;k++){vB('vStone',bx+k*4.4,.6,-1.0-BD/2*.95,.95,BH+.4,1.1,0,cyc);
   if(Math.abs(k)%2===1)vB('vStone',bx+k*4.4,.6,-1.0+BD/2*.95,.95,BH+.2,.9,0,cyc);}
  vnGableRoof(bx,.6+BH,-1.0,BW*.96,BD*.96,4.2,0,'vGableS',sh,1.3,'vGableW',wood,.45);
  dnMuralBand(bx,.6+BH-.95,-1.0+BD/2*.96,0,BW-5,.8,3);
  const qz=-1.0+BD/2+2.1;vB('vStone',bx,0,qz,BW-1,.62,3.8,0,cyc);
  dnFlight(bx-BW/2+2.4,0,qz+3.2,bx-BW/2+2.4,.62,qz+1.8,2.6,cyc,0);
  for(const dx of[-8.8,0,8.8]){const x=bx+dx,dz=-1.0+BD/2*.94;
   vnDoor(x,.62,dz,0,2.2,4.2,'vStone',cyc,wood,false);
   dnFolkSign(x,.62+4.35,dz+.1,0,2.4,.36,46521+dx);
   vB('vWood',x,.6+BH+1.4,dz+1.1,.18,.18,2.6,0,wood);}
  vnSacks(bx-5.2,.65,qz+.4,8);vnSacks(bx+4.4,.65,qz+.3,7);vnBarrel(bx-11.2,.65,qz+.2,.46,1.05,wood);vnCrate(bx+11.0,.65,qz+.4,1.0,.2,grey);}
 /* 2. Two-storey grey-stone Counting House (+x end): Relic letter frieze, God windows, sculpted Eye standard */
 {const cx=14.2,CW2=11.4,CD2=15.6,H1=4.2,H2=3.4;
  vB('vStone',cx,.6,-.5,CW2,H1,CD2,0,st);dnReliefBand(cx,.85,-.5+CD2/2+.05,0,CW2-1.4,.75,st);
  dnRelicLetters(cx,.6+H1-.65,-.5+CD2/2+.06,0,CW2-2.2,.46,46521);
  vB('vStone',cx,.6+H1,-.5,CW2+.5,.36,CD2+.5,0,tr);
  vB('vStone',cx,.6+H1+.36,-.5,CW2-.8,H2,CD2-.8,0,st);dnMuralBand(cx,.6+H1+H2-1.2,-.5+CD2/2-.38,0,CW2-2.4,1.05,0);
  const top=dnCornice(cx,.6+H1+.36+H2,-.5,CW2-.8,CD2-.8,0,st,2,tr);
  vnHipRoof('vHipS',cx,top,-.5,CW2-1.0,CD2-1.0,2.2,0,sh,1.0);
  dnEyeStandard(cx,top+2.05,-.5,0,.64,1.0);
  dnThracianPediment(cx,.6+2.95,-.5+CD2/2+.42,4.0,.72,.65,0,st,tr,{device:'eye'});
  vnDoor(cx,.6,-.5+CD2/2,0,1.8,2.9,'vStone',tr,vC(0x2a2a30),false);
  vnStairs(cx,0,-.5+CD2/2+1.6,0,3.8,.62,3,'vStone',st);
  for(const dx of[-3.4,3.4]){dnGodWin(cx+dx,.6+1.4,-.5+CD2/2,0,.95,1.3,'vStone',tr);dnGodWin(cx+dx,.6+H1+1.1,-.5+(CD2-.8)/2,0,.9,1.2,'vStone',tr);}
  for(const s of[-1,1])dnGodLamp(cx+s*2.4,.6+3.3,-.5+CD2/2,0);
  dnGiant(cx-3.2,.02,CD2/2+2.0,.2,2,{shield:true});dnPriest(cx,.62,CD2/2-.8,0);}
 for(const s of[-1,1])dnBannerPole(s*18.5,.02,D/2-.4,0,7.0,dCol(s<0?DPAL.turq:DPAL.gold));
 dnFolk(-4,D/2+.8,5,5.0,.02);}

// 4. RAISED CEREMONIAL & CARAVAN CAUSEWAY
function buildDalabCauseway(G,o){reseed(46531+((o&&o.v)|0));const W=13,D=34,H=2.4;
 const earth=dCol(DPAL.earth),cyc=dCol(DPAL.cyclopean),st=dCol(DPAL.stone),tr=dCol(DPAL.trim),tf=dCol(DPAL.turf),lw=dCol(DPAL.livingWood);
 vnReg('Raised earth causeway',0,0,19,H+4,{type:['infrastructure','religious']});
 /* battered rammed-earth embankment + stone-paved crown + living hedgerow shoulders (#1) */
 kput('dEarthBat',[0,0,0],null,[W,H,D-6],earth);
 vnPaving(0,H+.02,0,W-3.2,D-6.4,0,st,44);
 dnChecker(0,H+.03,0,2.8,D-7,0);
 for(const sx of[-1,1]){
  dnLivingHedge(sx*(W/2-.95),H,0,Math.PI/2,D-7.2,.95);
  for(let z=-11;z<=11;z+=4.4)vPst('vPost',sx*(W/2-.95),H,z,.055,.9,lw);
 }
 /* twin stone box-culverts piercing the embankment so lowland floodwaters pass beneath */
 for(const cz of[-6.5,6.5]){
  for(const sx of[-1,1]){
   vB('vStone',sx*(W/2-.2),0,cz,.8,1.75,2.8,0,cyc);
   vB('vDarkB',sx*(W/2-.15),.05,cz,.55,1.25,1.6,0);
   vB('vStone',sx*(W/2-.1),1.3,cz,.9,.42,2.4,0,tr);
  }
 }
 /* stepped approach ramps at both +z and -z ends + boundary steles & God-posts */
 dnFlight(0,0,D/2,0,H,D/2-3.2,5.6,cyc,0);
 dnFlight(0,0,-D/2,0,H,-D/2+3.2,5.6,cyc,0);
 for(const sz of[-1,1])for(const sx of[-1,1]){
  dnStele(sx*4.2,0,sz*(D/2-.8),sz>0?0:Math.PI,2.8,cyc,true);
 }
 dnGodPost(-3.6,H,0,3.6);dnGodPost(3.6,H,0,3.6);
 dnFolk(0,2,3,4,H);}

dDef({key:'dalab_caravan_yard',name:'Great Caravan staging yard',family:'logistics',tags:{type:['market/shop','infrastructure'],wealth:'middle',lit:false},w:42,d:36,h:11,build:buildDalabCaravanYard});
dDef({key:'dalab_road_station',name:'Road relay station',family:'logistics',tags:{type:['civic','infrastructure'],wealth:'civic',lit:true},w:30,d:26,h:15,build:buildDalabRoadStation});
dDef({key:'dalab_tithe_barn',name:'Realm tithe barn',family:'logistics',tags:{type:['civic','industry'],wealth:'civic',lit:true,landmark:true},w:44,d:24,h:13,build:buildDalabTitheBarn});
dDef({key:'dalab_causeway',name:'Raised earth causeway',family:'logistics',tags:{type:['infrastructure','religious'],wealth:'civic',lit:true},w:16,d:36,h:6,build:buildDalabCauseway});

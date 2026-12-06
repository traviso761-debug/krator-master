// ================================================================= DALAB — the grown works & experimental holding (PLAN-REVAMP.md D-R5) [G data]
// "What is grown is refined, what is built is crude, and what is copied is huge":
//   - dalab_biogel_vat: rammed-earth crop-vat hall housing 8 ribbed teal-glazed stoneware tuns with beaten copper hoods,
//     timber catwalk, spent-mash troughs, and cold amber-green biogel working light (rulings #2, #10).
//   - dalab_cryo_sanctum: polygonal cyclopean andesite rotunda round salvaged Ancient cryo-vats, two-order portal,
//     turquoise Relic monospace letter frieze, and four-armed Giant guards.
//   - dalab_gene_garden: walled experimental breeding beds under stretched cultured hide, tightly latticed living-tree
//     canopy, living root-arch footbridge over the irrigation channel, and bioluminescent flora (rulings #1, #2).
//   - dalab_seed_bank: thick sealed rammed-earth thermal drum with glazed stoneware cold store and sculpted Eye seal.
//   - dalab_specimen_house: high-walled experimental detention & Vat-Brute/Graft-Servitor shock-troop compound (rulings #7, #8, #13).

// 1. CROP-VAT BIOGEL HALL
function buildDalabBiogelVat(G,o){reseed(46301+((o&&o.v)|0));const W=26,D=18,H=5.2;
 const earth=dCol(DPAL.earth),earthD=dCol(DPAL.earthDark),st=dCol(DPAL.stone),wood=dCol(DPAL.wood),sh=dCol(DPAL.shingle);
 vnReg('Crop-vat biogel hall',0,0,15.5,H+5.2,{type:['industry','civic']});
 vB('vStone',0,0,0,W+1.2,.37,D+1.2,0,st);
 /* battered rammed-earth shell with open-slatted upper ventilation monitor so vat vapours escape */
 kput('dEarthBat',[0,.4,0],null,[W,H,D],earth);
 for(let k=-3;k<=3;k++)dnDrum('dEarthDrumB',k*(W/7),.4,-D/2*.94,.72,H+.25,earthD);
 vB('dGlazeBox',0,.55,D/2*.95,W-2,.36,.12,0,dCol(DPAL.glazeTeal));
 vnGableRoof(0,.4+H,0,W*.96,D*.94,2.8,0,'vGableS',sh,1.15,'vGableW',wood,.35);
 /* raised ridge monitor with 8 copper vapour stacks rising from the 8 glazed tuns inside */
 vB('vWood',0,.4+H+2.3,0,W*.72,1.05,3.2,0,wood);
 vnGableRoof(0,.4+H+3.3,0,W*.76,3.6,1.1,0,'vGableS',sh,.4,'vGableW',wood,.2);
 /* wide front vat-loading archway (+z) & open front colonnade showing the glowing glazed tuns */
 for(const dx of[-6.5,0,6.5]){
  vnDoor(dx,.4,D/2*.94,0,dx===0?2.2:1.4,dx===0?3.4:2.4,'vWood',wood,vC(0x4a3828),true);
 }
 /* forecourt open-sided fermentation gallery with 4 outer & 4 inner glazed stoneware tuns + timber catwalk */
 const gz=D/2+3.2;
 vB('vStone',0,0,gz,W-2,.38,5.6,0,st);
 for(let i=-3;i<=3;i++)vPst('vPostB',i*3.6,.38,gz+2.5,.14,3.6,wood);
 for(let s=-4;s<=4;s++)vB('vWood',0,3.95,gz+.3+s*.52,W-1.6,.07,.12,0,wood); /* slatted sun/vapour roof */
 vB('vWood',0,2.45,gz-.2,W-4,.14,1.3,0,wood); /* inspection catwalk */
 vnStairs(-W/2+2.4,.38,gz-.2,-Math.PI/2,1.1,2.07,7,'vWood',wood);
 for(let k=0;k<4;k++){
  const tx=-8.4+k*5.6;
  dnBiogelTun(tx,.38,gz+1.2,1.18,2.25,{flueH:1.6});
  vPst('vPipeC',tx,.4+H+3.4,0,.22,1.3,null);
 }
 /* spent-mash stone troughs & glazed reagent jars on +x */
 for(let t=0;t<2;t++){
  const tz=-2+t*4.5;
  vB('vStone',W/2+2.2,0,tz,2.2,.58,3.4,0,st);
  vB('dTurf',W/2+2.2,.48,tz,1.8,.14,3.0,0,vC(0x5c7a3e));
 }
 dnEyeStandard(0,.38,gz+3.2,0,.52,1.4);
 dnFolk(-3,gz+4.2,3,2.2);}

// 2. CYCLOPEAN CRYO-SANCTUM
function buildDalabCryoSanctum(G,o){reseed(46311+((o&&o.v)|0));const R=11.5,H=6.6,Y0=1.1;
 const cyc=dCol(DPAL.cyclopean),cycD=cyc.clone().multiplyScalar(.86),tr=dCol(DPAL.trim),iron=vC(0x2e2a26);
 vnReg('Cryo-sanctum',0,0,R+4,Y0+H+7,{landmark:true,type:['religious','civic']});
 /* two-course polygonal cyclopean podium + paired Giant & human stairs */
 dnDrum('dStoneDrum',0,0,0,R+2.8,.55,cycD);dnDrum('dStoneDrum',0,.55,0,R+1.4,.55,cyc);
 dnFlight(-1.6,0,R+4.2,-1.6,Y0,R+1.2,2.4,cyc,0);
 vnStairs(2.0,0,R+3.4,0,1.6,Y0,5,'vStone',tr);
 /* battered cyclopean rotunda drum + turquoise Relic monospace letter band + mis-mounted panel collar */
 dnDrum('dStoneDrumB',0,Y0,0,R,H,cyc);
 dnDrum('dGlazeDrum',0,Y0+.45,0,R+.05,.82,dCol(DPAL.glazeTeal));
 for(let k=0;k<10;k++){
  const a=k/10*TAU;
  if(Math.abs(Math.atan2(Math.sin(a),Math.cos(a)))<.48)continue;
  const p=dnOnRing(0,0,R+.04,a);
  dnRelicLetters(p[0],Y0+H-1.35,p[1],a,3.8,.55,46311+k*11);
  if(k%2===0)dnGodWin(p[0],Y0+2.3,p[1],a,.95,1.6,'vStone',tr);
 }
 /* Ancient white cryo-dome over iron ribs + cold frost halo + sculpted Eye apex */
 vB('vStone',0,Y0+H,0,R*2+.8,.55,R*2+.8,0,cycD);
 kput('dPanelDome',[0,Y0+H+.5,0],null,[R-1.4,R*.58,R-1.4],null);
 for(let k=0;k<12;k++){const a=k/12*TAU,p=dnOnRing(0,0,R-2.2,a);kput('vIron',[p[0],Y0+H+2.1,p[1]],vQ(a,-.48,0),[.24,R*.54,.24],iron);}
 dnEyeStandard(0,Y0+H+R*.58+.2,0,0,.72,1.2);
 /* two-order Giant (4.5 m) + priest (2.1 m) portal, Sveshtari Giant Telamon piers & flanking salvaged cryo-dewars */
 dnTwoOrderPortal(0,Y0,R,0,cyc,tr);
 for(const s of[-1,1]){
  dnTelamonPier(s*4.15,Y0,R-.15,0,H-.35,cyc,tr);
  dnPeltaShield(s*6.2,Y0+4.6,R*.84,s*.54,.62,s<0);
  vPst('vTankW',s*6.4,Y0,R-.6,.92,3.0,null);
  dnDrum('dGlazeDrum',s*6.4,Y0+.25,R-.6,.96,.48,dCol(DPAL.glazeTeal));
  kput('dConeCu',[s*6.4,Y0+2.95,R-.6],null,[1.08,.65,1.08],null);
  vBall('dGodBall',s*6.4,Y0+3.65,R-.6,.20);vBall('dGlassBall',s*6.4,Y0+3.65,R-.6,.20);
  dnGiant(s*4.2,0,R+4.0,s*.2,4,{spear:true});
  dnGodPost(s*5.8,0,R+4.8,4.0);
 }
 dnPriest(0,Y0,R+1.6,0);}

// 3. WALLED GENE GARDEN & LIVING ROOT BRIDGE
function buildDalabGeneGarden(G,o){reseed(46321+((o&&o.v)|0));const W=30,D=24;
 const st=dCol(DPAL.stone),wood=dCol(DPAL.wood),hideC=dCol(DPAL.hide),teal=dCol(DPAL.glazeTeal),soil=vC(0x4c3c2c);
 vnReg('Gene garden',0,0,17,7.5,{type:['farm','civic']});
 dnEarthWall(0,0,0,W,D,0,2.1,4.6,{item:'vStone',capItem:'vStone',c:st,capC:st.clone().multiplyScalar(.9),stoneGate:true,relief:true,t:.85});
 /* central irrigation channel along X spanned by a woven living root-arch bridge (ruling #1) */
 vB('vStone',0,0,1.2,W-3.2,.36,2.8,0,st);
 vB('vPanelB',0,.26,1.2,W-3.8,.1,2.2,0,vC(0x2f7d74));
 dnRootBridge(0,.36,-1.2,0,.36,3.6,2.2);
 /* 4 experimental cultivar beds in front & back quadrants: cultured-hide shades + bioluminescent flora (#1, #2) */
 for(const sx of[-1,1]){
  const bx=sx*8.2,bz=6.6,bw=8.2,bd=5.2;
  vB('vStone',bx,0,bz,bw,.42,bd,0,st);vB('dEarth',bx,.1,bz,bw-.45,.36,bd-.45,0,soil);
  for(let r=0;r<3;r++){
   const rz=bz-1.5+r*1.5;
   vB('dEarth',bx,.44,rz,bw-.9,.16,.64,0,dCol(DPAL.humus));
   for(let j=-2;j<=2;j++){dnBioPlant(bx+j*1.42,.58,rz,.88);}
  }
  for(const px of[-1,1])for(const pz of[-1,1])vPst('vPost',bx+px*(bw/2-.2),.4,bz+pz*(bd/2-.2),.075,2.2,dCol(DPAL.livingWood));
  kput('dHideBox',[bx,2.62,bz],vQ(0,.05,0),[bw+.3,.06,bd+.3],hideC);
 }
 /* tightly latticed living-tree canopy over the NW trial plot (#1) & glazed stoneware specimen drum on NE */
 vB('vStone',-8.2,0,-5.8,5.6,.36,4.8,0,st);vB('dEarth',-8.2,.30,-5.8,5.0,.14,4.2,0,dCol(DPAL.humus));
 dnLatticeCanopy(-8.2,.42,-5.8,0,6.2,3.15);
 for(const [dx,dz] of[[-1.6,-1.1],[1.6,-1.1],[-1.5,1.1],[1.5,1.1],[0,0]])dnBioPlant(-8.2+dx,.44,-5.8+dz,.92);
 {const sx=8.0,sz=-6.0,sr=3.8;
  dnDrum('dStoneDrumB',sx,0,sz,sr,3.4,st);dnDrum('dGlazeDrum',sx,.35,sz,sr+.05,.72,teal);
  kput('dConeTile',[sx,3.2,sz],null,[sr*1.18,2.8,sr*1.18],null);
  const dp=dnOnRing(sx,sz,sr,-.6);vnDoor(dp[0],0,dp[1],-.6,1.1,2.1,'vStone',st,vC(0x3a2a1c),false);
  for(const a of[.6,2.1,-2.2]){const wp=dnOnRing(sx,sz,sr,a);vnWin(wp[0],1.3,wp[1],a,.85,.95,'glass','vStone',st,false);}
  dnEyeMedallion(sx,6.4,sz,0,.48);}
 for(const s of[-1,1])dnGodPost(s*3.2,0,D/2+1.2,3.6);
 dnPriest(-1.8,0,4.8,.3);dnFolk(4.2,5.5,3,2.4);}

// 4. SEED & SPECIMEN COLD-VAULT
function buildDalabSeedBank(G,o){reseed(46331+((o&&o.v)|0));const R=5.6,H=4.8,Y0=.65;
 const earth=dCol(DPAL.earth),earthD=dCol(DPAL.earthDark),st=dCol(DPAL.stone),teal=dCol(DPAL.glazeTeal),crm=dCol(DPAL.glazeCream);
 vnReg('Seed and specimen bank',0,0,R+3.5,Y0+H+5,{type:['civic','farm','infrastructure']});
 dnDrum('dStoneDrum',0,0,0,R+1.8,Y0,st);
 vnStairs(0,0,R+2.2,0,3.0,Y0,3,'vStone',st);
 /* massive battered earth thermal shell with 8 buttress ribs + inner glazed stoneware cold-vault collar */
 dnDrum('dEarthDrumB',0,Y0,0,R,H,earth);
 dnDrum('dGlazeDrum',0,Y0+.3,0,R+.06,.75,teal);
 dnDrum('dGlazeDrum',0,Y0+H-1.05,0,R-.12,.68,crm);
 for(let k=0;k<8;k++){
  const a=(k+.5)/8*TAU,p=dnOnRing(0,0,R-.1,a);
  kput('dEarthBat',[p[0],Y0,p[1]],qEuler(0,-a,0),[.95,H+.3,1.3],earthD);
 }
 /* Thracian crepis-ringed turfed insulating tumulus dome + copper cold-vent lantern + sculpted Eye standard */
 dnTumulusCrepis(0,Y0+H-.55,0,R+.28,.75,0,3.4,st,crm);
 kput('dTurfDome',[0,Y0+H-.15,0],null,[R*1.06,R*.62,R*1.06],dCol(DPAL.turf));
 dnDrum('dGlazeDrum',0,Y0+H+R*.56,0,1.15,.95,teal);
 kput('dConeCu',[0,Y0+H+R*.56+.9,0],null,[1.45,1.1,1.45],null);
 dnEyeStandard(0,Y0+H+R*.56+1.95,0,0,.54,.8);
 /* recessed Thracian dromos airlock vestibule at +z with Doric pediment, Relic letter lintel & sealed bronze door */
 if(typeof VERN!=='undefined'&&VERN.cur&&VERN.cur.hollow){
  for(const sx of[-1,1])vB('vStone',sx*1.1625,Y0,R+.55,1.075,3.05,1.8,0,st);
  vB('vStone',0,Y0+2.2,R+.55,1.25,.85,1.8,0,st);
 }else{
  vB('vStone',0,Y0,R+.55,3.4,3.05,1.8,0,st);
 }
 dnThracianPediment(0,Y0+3.02,R+1.15,3.5,.82,.65,0,st,crm,{device:'eye',copper:true});
 dnRelicLetters(0,Y0+2.42,R+1.46,0,2.7,.42,46331);
 vnDoor(0,Y0,R+1.42,0,1.25,2.2,'vStone',st,vC(0x283230),false);
 for(const s of[-1,1]){
  dnBiogelTun(s*(R+1.5),0,1.8,.78,1.55,{hood:false,glaze:crm});
  dnGodLamp(s*1.9,Y0+2.6,R+1.2,0);
 }
 dnPriest(1.6,0,R+3.4,Math.PI);}

// 5. EXPERIMENTAL DETENTION & SHOCK-TROOP COMPOUND (rulings #7, #8, #13)
function buildDalabSpecimenHouse(G,o){reseed(46341+((o&&o.v)|0));const CW=34,CD=28;
 const cyc=dCol(DPAL.cyclopean),earthD=dCol(DPAL.earthDark),st=dCol(DPAL.stone),iron=vC(0x2a2826),wood=dCol(DPAL.wood);
 vnReg('Specimen and conditioning compound',0,0,21,11,{type:['military','civic']});
 vnReg('Specimen compound wall',0,0,21.5,4.6,{part:'wall',type:['military']});
 /* high windowless battered wall (h=4.4 m) hiding unsavoury human/shock-troop experiments (#7, #8) */
 dnEarthWall(0,0,0,CW,CD,0,4.4,4.2,{item:'vStone',capItem:'vStone',c:cyc,capC:cyc.clone().multiplyScalar(.85),stoneGate:true,t:1.25});
 vnPaving(0,.02,0,CW-3,CD-3,0,st.clone().multiplyScalar(.88),72);
 /* converted Ancient-panel ward at -z: crooked salvaged Lab panels, cryo-pipes, barred cells */
 {const W=22,D=9.5,H=4.8,wz=-CD/2+D/2+1.8;
  vB('vStone',0,0,wz,W+.8,.47,D+.8,0,cyc);
  vB('vStone',0,.5,wz,W,H,D,0,st);
  for(let k=-2;k<=2;k++)dnMisMountedPanel(k*4.0,1.4,wz+D/2+.02,0,3.2,2.4,46341+k*9);
  vnShedRoof(0,.5+H,wz,W+.6,D+.6,.9,0,'vPanelB',null,.45,.18);
  dnTwoOrderPortal(0,.5,wz+D/2,0,cyc,st);
  for(const s of[-1,1]){
   vBeam([s*(W/2-.8),.5+H-.6,wz+D/2],[s*9.5,3.2,2.5],.24,iron,'vPipeR');
   dnBiogelTun(s*9.5,0,2.5,1.25,2.5,{flueH:1.2});
  }}
 /* sunken iron-barred conditioning pit in centre court for Vat-Brutes & Graft-Servitors (#8) */
 vB('vStone',0,0,3.2,11,.65,7.4,0,cyc);vB('vDarkB',0,.56,3.2,9.8,.1,6.2,0,vC(0x1c201e));
 for(let i=-4;i<=4;i++)vPst('vPipe',i*1.15,.65,3.2-3.1,.05,1.6,iron);
 for(let i=-4;i<=4;i++)vPst('vPipe',i*1.15,.65,3.2+3.1,.05,1.6,iron);
 vBeam([-4.8,2.2,3.2-3.1],[4.8,2.2,3.2-3.1],.09,iron,'vIron');
 vBeam([-4.8,2.2,3.2+3.1],[4.8,2.2,3.2+3.1],.09,iron,'vIron');
 /* discreet side postern door in -x wall where skinchangers acquire fresh skins (#13) */
 vnDoor(-CW/2-.6,0,-2.5,-Math.PI/2,.95,2.0,'vStone',cyc,wood,false);
 for(const s of[-1,1]){dnGiant(s*3.4,0,CD/2+1.8,s*.18,4,{spear:true,shield:true});dnGodPost(s*4.8,0,CD/2+1.4,4.2);}
 dnPriest(0,.55,-2.2,0);}

dDef({key:'dalab_biogel_vat',name:'Crop-vat biogel hall',family:'grown',tags:{type:['industry','civic'],wealth:'middle',lit:false,role:'biogel'},w:30,d:28,h:10,build:buildDalabBiogelVat});
dDef({key:'dalab_cryo_sanctum',name:'Cryo-sanctum',family:'grown',tags:{type:['religious','civic'],wealth:'priest',lit:true,landmark:true,role:'cryo'},w:30,d:32,h:15,build:buildDalabCryoSanctum});
dDef({key:'dalab_gene_garden',name:'Gene garden',family:'grown',tags:{type:['farm','civic'],wealth:'priest',lit:true,role:'gene-garden'},w:34,d:28,h:8,build:buildDalabGeneGarden});
dDef({key:'dalab_seed_bank',name:'Seed and specimen bank',family:'grown',tags:{type:['civic','farm','infrastructure'],wealth:'priest',lit:true,role:'seed-bank'},w:18,d:20,h:11,build:buildDalabSeedBank});
dDef({key:'dalab_specimen_house',name:'Specimen and conditioning compound',family:'grown',tags:{type:['military','civic'],wealth:'priest',lit:true,role:'experimental'},w:38,d:34,h:10,build:buildDalabSpecimenHouse});

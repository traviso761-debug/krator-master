// ================================================================= DALAB — the Giant order (PLAN-REVAMP.md D-R7) [G data]
// Ruling #6 & Section 3 ("a people who made other people"):
//   - Loyal Giants live apart in batch/clan longhouses (dalab_giant_hall) and four-armed lineage compounds
//     (dalab_giant_household), kept in line by an exogenous muscle-maintenance hormone rationed out by the priests.
//   - Clear Giant doors: 2.2 x 4.45 m alongside 1.05 x 2.1 m human steward doors; separate Giant stairs (0.32 / 0.62 m treads).
//   - dalab_capstan_yard: four-armed Giants turning great capstans and hauling 20-ton cyclopean blocks on greased sledges.

// Helper: separate paired Giant flight (0.32 m risers, 0.62 m treads, 2.0 m wide) beside a human flight
function dnGiantDualStair(x,y0,zFront,yTop,cycC,trimC){
 const rise=yTop-y0,nG=Math.max(2,Math.round(rise/.32)),runG=nG*.62;
 dnFlight(x-1.35,y0,zFront+runG,x-1.35,yTop,zFront,2.1,cycC,y0-.2);
 vnStairs(x+2.15,y0,zFront+Math.max(1.2,rise*1.55),0,1.35,rise,Math.max(3,Math.round(rise/.18)),'vStone',trimC);
}

// 1. GIANT BATCH / CLAN LONGHOUSE (with Priests' Hormone-Ration Dispensary, ruling #6)
function buildDalabGiantHall(G,o){reseed(46401+((o&&o.v)|0));const W=30,D=13.5,H=6.0,Y0=.96;
 const cyc=dCol(DPAL.cyclopean),earth=dCol(DPAL.earth),tr=dCol(DPAL.trim),wood=dCol(DPAL.wood),sh=dCol(DPAL.shingle),teal=dCol(DPAL.glazeTeal);
 vnReg('Giant clan longhouse',0,0,20,Y0+H+6,{type:['multi-family dwelling','military']});
 /* cyclopean megalithic podium + paired Giant & human flights */
 vB('vStone',0,0,-1.2,W+2.4,Y0-.03,D+2.4,0,cyc);
 dnGiantDualStair(-1.5,0,-1.2+D/2+1.2,Y0,cyc,tr);
 /* cyclopean lower wall course (2.4 m) + battered rammed-earth upper course to 6.0 m ceiling + lofty shingle gable */
 kput('dEarthBat',[0,Y0,-1.2],null,[W,H,D],earth);
 dnDado('vStone',0,Y0,-1.2,W+.18,2.35,D+.18,0,cyc,.48);
 for(let k=-3;k<=3;k++)vB('vStone',k*(W/7),Y0,-1.2-D/2-.15,1.1,H+.2,.65,0,cyc);
 dnMuralBand(0,Y0+H-1.35,-1.2+D/2-.04,0,W-6,1.15,1);
 vnGableRoof(0,Y0+H,-1.2,W*.98,D*.98,4.2,0,'vGableS',sh,1.3,'vGableW',wood,.42);
 for(const sx of[-1,1])kput('dAkroterion',[sx*(W*.49+1.05),Y0+H+4.3,-1.2],vQ(sx*Math.PI/2,0,0),[.54,.92,.54],null);
 /* two-order portal flanked by Sveshtari four-armed Giant Telamon relief piers + embossed Thracian pelta shields */
 dnTwoOrderPortal(-1.5,Y0,-1.2+D/2,0,cyc,tr);
 for(const px of[-4.55,2.45])dnTelamonPier(px,Y0,-1.2+D/2+.22,0,H-.4,cyc,tr);
 for(const [sx,cu] of[[-12.4,true],[-8.6,false],[7.4,false],[12.0,true]])dnPeltaShield(sx,Y0+4.65,-1.2+D/2+.02,0,.74,cu);
 for(const dx of[-10.5,-6.8,5.2,9.8])vnWin(dx,Y0+2.6,-1.2+D/2,0,1.25,1.55,'open','vStone',tr,true);
 /* Giant-scale 4.2 m x 0.9 m timber benches & spear rack on the forecourt apron */
 for(const sx of[-1,1]){
  vB('vWood',sx*8.8,.82,7.6,4.2,.16,.95,0,wood);
  for(const lx of[-1.8,1.8])vB('vStone',sx*8.8+lx,0,7.6,.42,.82,.85,0,cyc);
 }
 dnFirePit(-1.5,0,8.2,1.15);
 /* Priests' Exogenous Hormone-Ration Dispensary Drum (+x front corner, human 2.1 m door, Eye seal & glazed ration vat, #6) */
 {const rx=12.2,rz=5.2,rr0=3.1,rh=3.4;
  dnDrum('dStoneDrumB',rx,0,rz,rr0,rh,cyc);
  dnDrum('dGlazeDrum',rx,.35,rz,rr0+.05,.72,teal);
  kput('dConeTile',[rx,rh-.2,rz],null,[rr0*1.16,2.3,rr0*1.16],null);
  dnEyeStandard(rx,rh+2.0,rz,0,.52,.85);
  const dp=dnOnRing(rx,rz,rr0,-Math.PI*.45);vnDoor(dp[0],0,dp[1],-Math.PI*.45,1.0,2.1,'vStone',tr,wood,false);
  dnBiogelTun(rx-3.6,0,rz+1.2,.82,1.65,{flueH:.9});
  dnPriest(rx-3.2,0,rz+2.9,-.4);}
 dnGiant(-5.4,0,9.0,.25,2,{shield:true});dnGiant(2.8,0,9.2,-.3,4,{spear:true});}

// 2. FOUR-ARMED GIANT LINEAGE COMPOUND (ruling #6)
function buildDalabGiantHousehold(G,o){reseed(46411+((o&&o.v)|0));const CW=34,CD=30;
 const cyc=dCol(DPAL.cyclopean),tr=dCol(DPAL.trim),earth=dCol(DPAL.earth),wood=dCol(DPAL.wood),sh=dCol(DPAL.shingle),teal=dCol(DPAL.glazeTeal);
 vnReg('Giant lineage compound',0,0,21,12,{type:['multi-family dwelling','military']});
 vnReg('Giant compound wall',0,0,21.5,4.2,{part:'wall'});
 /* polygonal cyclopean compound wall with 4.6 m Giant trilithon gate */
 dnEarthWall(0,0,0,CW,CD,0,3.8,4.6,{item:'vStone',capItem:'vStone',c:cyc,capC:cyc.clone().multiplyScalar(.88),stoneGate:true,relief:true,t:1.1});
 dnGate(0,0,CD/2+.35,0,3.2,4.8,cyc,tr);
 for(const sx of[-2.8,2.8])dnPeltaShield(sx,3.2,CD/2+.65,0,.68,sx<0);
 vnPaving(0,.02,2,18,16,0,cyc.clone().multiplyScalar(.92),36);
 /* two towering Giant round drums (-z west & east: r=5.6, h=5.6, clear 2.1 x 4.4 m Giant doors) */
 for(const sx of[-1,1]){
  const dx=sx*8.2,dz=-5.6,dr=5.6,dh=5.6,ang=-sx*.38;
  dnDrum('dStoneDrum',dx,0,dz,dr+.35,.45,cyc);
  dnDrum('dEarthDrumB',dx,.4,dz,dr,dh,earth);
  dnDrum('dStoneDrum',dx,.4,dz,dr+.06,1.6,cyc);
  dnMuralRing(dx,.4+dh-1.6,dz,dr,1.2,null,1);
  kput('dConeSh',[dx,.4+dh-.3,dz],null,[dr*1.2,4.8,dr*1.2],sh);
  vBall('dGiltBall',dx,.4+dh+4.6,dz,.28);
  const dp=dnOnRing(dx,dz,dr+.08,ang);
  dnGate(dp[0],.4,dp[1],ang,2.2,4.5,cyc,tr);
  vnDoor(dp[0],.4,dp[1],ang,2.1,4.4,'vStone',cyc,wood,false);
 }
 /* human-scale steward & hormone-ration house (+x front corner, 1.0 x 2.1 m human door) */
 {const hx=10.2,hz=6.8,hr=3.0,hh=2.9;
  dnDrum('dStoneDrumB',hx,0,hz,hr,hh,cyc);dnDrum('dGlazeDrum',hx,.3,hz,hr+.05,.62,teal);
  kput('dConeTile',[hx,hh-.2,hz],null,[hr*1.18,2.2,hr*1.18],null);
  const dp=dnOnRing(hx,hz,hr,-Math.PI*.6);vnDoor(dp[0],0,dp[1],-Math.PI*.6,1.0,2.1,'vStone',tr,wood,false);
  dnBiogelTun(hx-3.4,0,hz+.8,.75,1.5,{hood:false});}
 /* Giant spear/arm rack, lifting stones & hearth in the clan yard */
 dnFirePit(-2.2,0,3.8,1.1);
 vB('vWood',-10.5,0,5.5,4.2,2.2,.38,Math.PI/2,wood);
 for(let k=0;k<6;k++)vPst('vPost',-10.5,.2,3.8+k*.68,.055,4.8,vC(0x463626));
 dnGiant(-3.8,0,6.8,.3,4,{spear:true});dnGiant(3.2,0,5.4,-.5,4,{spear:true,shield:true});
 dnPriest(6.8,0,7.2,-.8);}

// 3. GIANT CAPSTAN & MEGALITH HAULAGE YARD
function buildDalabCapstanYard(G,o){reseed(46421+((o&&o.v)|0));const W=30,D=26;
 const cyc=dCol(DPAL.cyclopean),st=dCol(DPAL.stone),wood=dCol(DPAL.wood),grey=dCol(DPAL.woodGrey),rope=vC(0xb8a684);
 vnReg('Giant capstan and megalith yard',0,0,17,10,{type:['industry','civic']});
 vB('dEarth',0,-.05,0,W,0.2,D,0,dCol(DPAL.earthDark));
 vnPaving(-5,.02,-2,16,18,0,st,28);
 /* 1. The Giant Capstan (-x centre): stone socket, iron-bound drum, 4 massive 9 m sweep bars at Giant chest height (y=2.0 m) */
 {const cx=-5.5,cz=1.5;
  dnDrum('dStoneDrum',cx,0,cz,2.8,.55,cyc);
  dnDrum('dWoodDrum',cx,.55,cz,1.15,2.6,wood);
  for(const yy of[.9,1.8,2.8])kput('dRing',[cx,yy,cz],qEuler(Math.PI/2,0,0),[1.2,1.2,1.1],vC(0x2e2a26));
  for(let k=0;k<2;k++){
   const a=k*Math.PI/2+.32;
   vB('vWood',cx,1.95,cz,9.2,.28,.28,a,wood);
  }
  /* Giants leaning into the capstan bars */
  dnGiant(cx+3.4,0,cz+1.1,Math.PI-.32,4,{spear:false});
  dnGiant(cx-3.4,0,cz-1.1,-.32,2,{spear:false});
  /* taut haulage cable running from capstan drum to the sledge block (+x) */
  dnCable([cx+1.1,1.3,cz],[6.8,1.1,1.5],.08,.09,rope);}
 /* 2. Greased timber sledge-way (+x) carrying a 20-ton polygonal cyclopean monolith under a Giant shear-legs hoist */
 {const sx=7.2;
  for(const dx of[-1.6,1.6])vB('vWood',sx+dx,0,0,.36,.28,21,0,grey);
  for(let r=0;r<11;r++)kput('vPost',[sx,.26,-9+r*1.85],qEuler(0,0,Math.PI/2),[.14,4.0,.14],wood);
  /* timber sledge & massive cyclopean block */
  vB('vWood',sx,.38,1.5,3.4,.32,5.2,0,wood);
  vB('vStone',sx,.70,1.5,2.9,2.3,4.4,0,cyc);
  dnReliefBand(sx,1.1,3.72,0,2.3,1.2,cyc);
  /* towering 9.5 m timber shear-legs A-frame over the sledge */
  vBeam([sx-3.2,0,-2.8],[sx,9.2,-1.2],.22,wood,'vPost');
  vBeam([sx+3.2,0,-2.8],[sx,9.2,-1.2],.22,wood,'vPost');
  vBeam([sx,0,-5.8],[sx,9.2,-1.2],.20,grey,'vPost');
  dnCable([sx,9.1,-1.2],[sx,2.95,1.5],.02,.08,rope);}
 /* 3. Stonecutters' & riggers' slatted shade shed (-x back) + stacked rough blocks */
 {const bx=-6.8,bz=-8.6;
  for(const dx of[-3.2,3.2])for(const dz of[-1.8,1.8])vPst('vPostB',bx+dx,0,bz+dz,.13,2.9,wood);
  vnShedRoof(bx,2.85,bz,7.2,4.2,.55,0,'vThatchB',dCol(DPAL.thatch),.35,.22);
  vB('vStone',bx+8.2,0,-8.8,2.4,1.5,3.0,.12,cyc);
  vB('vStone',bx+11.2,0,-8.2,2.1,1.3,2.6,-.08,st);}
 dnFolk(-6.5,-7.5,3,1.8);}

dDef({key:'dalab_giant_hall',name:'Giant clan longhouse',family:'giants',tags:{type:['multi-family dwelling','military'],wealth:'civic',lit:true,caste:'giant'},w:36,d:24,h:12,build:buildDalabGiantHall});
dDef({key:'dalab_giant_household',name:'Giant lineage compound',family:'giants',tags:{type:['multi-family dwelling','military'],wealth:'civic',lit:true,caste:'giant'},w:38,d:34,h:12,build:buildDalabGiantHousehold});
dDef({key:'dalab_capstan_yard',name:'Giant capstan yard',family:'giants',tags:{type:['industry','civic'],wealth:'middle',lit:false,caste:'giant'},w:32,d:28,h:10,build:buildDalabCapstanYard});

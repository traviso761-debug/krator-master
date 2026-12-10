// ================================================================= DALAB — clinics & flesh-shapers (PLAN-REVAMP.md D-R6) [G data]
// Ruling #11 & KMods (godot/krator/kmods.gd):
//   - dalab_reformation_clinic: the town-scale flesh-shaper's clinic (medicine 40, fitter 'flesh_shaper') where Dagod's
//     Tokens and large sums buy biomods. Features a sunlit waiting court with slatted sun-benches, a cream-and-teal
//     glazed-tile grafting theatre crowned by a sculpted radiating All-Seeing Eye sun-standard, a glazed-window recovery
//     ward, and a copper-hooded biogel reagent drum. Variant v=1 adapts stone warmth for Thalaba's foreign mission.

function buildDalabReformationClinic(G,o){reseed(46361+((o&&o.v)|0));const V=(o&&o.v)|0;
 const W=32,D=24,Y0=.65;
 const st=dCol(V===1?DPAL.shumarStone:DPAL.cyclopean),tr=dCol(DPAL.trim);
 const crm=dCol(DPAL.glazeCream),teal=dCol(DPAL.glazeTeal),wood=dCol(DPAL.wood),sh=dCol(DPAL.shingle);
 vnReg("Flesh-shaper's Reformation clinic",0,0,19,14,{type:['civic','religious'],role:'flesh_shaper'});
 /* raised stone platform + low walled sunlit waiting forecourt (+z) */
 vB('vStone',0,0,0,W+1.6,Y0-.03,D+1.6,0,st.clone().multiplyScalar(.88));
 vnStairs(0,0,D/2+1.4,0,4.2,Y0,3,'vStone',st);
 dnChecker(0,Y0+.02,5.6,12,7.6,0);
 for(const sx of[-1,1]){
  vB('vStone',sx*(W/2-.3),Y0,4.8,.55,1.75,11.6,0,st);
  vB('vStone',sx*(W/4+2.2),Y0,D/2-.3,W/2-5.2,1.75,.55,0,st);
  /* slatted sun-basking benches for waiting patients & convalescents (#12) */
  const bx=sx*9.2,bz=5.8;
  vB('dGlazeBox',bx,Y0,bz,3.4,.46,.85,0,crm);
  for(const px of[-1,1])for(const pz of[-1,1])vPst('vPost',bx+px*1.6,Y0,bz+pz*.7,.065,2.25,wood);
  for(const px of[-1,1])vB('vWood',bx+px*1.6,Y0+2.13,bz,.1,.12,1.6,0,wood);   /* plates on the post heads carry the slats */
  for(let i=-3;i<=3;i++)vB('vWood',bx,Y0+2.25,bz+i*.22,3.6,.05,.08,0,wood);
 }
 /* 1. Central Grafting & Surgical Rotunda (-z centre): cream & teal glazed stoneware, glass clerestory, radiating Eye */
 {const gx=0,gz=-3.2,gr=5.8,gh=5.2;
  dnDrum('dGlazeDrum',gx,Y0,gz,gr,gh,crm);
  dnDrum('dGlazeDrum',gx,Y0+.25,gz,gr+.06,.85,teal);
  dnDrum('dGlazeDrum',gx,Y0+gh-1.15,gz,gr+.05,.72,teal);
  for(let k=0;k<8;k++){
   const a=k/8*TAU;
   if(Math.abs(Math.atan2(Math.sin(a),Math.cos(a)))<.45||Math.abs(Math.abs(a)-Math.PI/2)<.4)continue;
   const p=dnOnRing(gx,gz,gr,a);
   dnGodWin(p[0],Y0+1.9,p[1],a,.95,1.45,'vStone',tr);
  }
  kput('dConeTile',[gx,Y0+gh-.2,gz],null,[gr*1.16,3.4,gr*1.16],null);
  /* grand radiating All-Seeing Eye sun-standard over the clinic dome — Dagod's Token device (#11) */
  dnEyeStandard(gx,Y0+gh+3.0,gz,0,.86,1.1);
  /* Thracian Doric prostas portico with Solar-Eye tympanum, Relic letter lintel & flanking Eye token plaques */
  dnThracianPortico(gx,Y0,gz+gr+1.15,5.6,2.1,3.15,0,st,tr,{cols:4,colR:.21,doorW:1.85,rise:.98,device:'eye'});
  vnDoor(gx,Y0,gz+gr,0,1.75,2.9,'vStone',tr,vC(0x243230),false);
  dnRelicLetters(gx,Y0+3.05,gz+gr+.14,0,3.4,.42,46361+V*7);
  for(const s of[-1,1]){
   dnEyeMedallion(s*3.25,Y0+2.35,gz+gr-.25,s*.38,.42,crm);
   dnGodLamp(s*2.9,Y0+3.5,gz+gr+.45,0);
  }}
 /* 2. Recovery Ward Wing (-x): glazed windows (ruling #10), clean tiled hip roof with Thracian eaves antefixes */
 {const wx=-9.8,wz=-3.4,ww=7.6,wd=9.2,wh=3.9;
  vB('dGlazeBox',wx,Y0,wz,ww,wh,wd,0,crm);
  vB('dGlazeBox',wx,Y0+.2,wz,ww+.12,.55,wd+.12,0,teal);
  const cy=dnCornice(wx,Y0+wh,wz,ww,wd,0,st,2);
  vnHipRoof('dHipTile',wx,cy,wz,ww-.4,wd-.4,1.9,0,null,.9);
  dnAntefixRow(wx,cy+.05,wz+wd/2+.42,0,ww,.1+1.3,true);
  vnDoor(wx,Y0,wz+wd/2,0,1.2,2.2,'vStone',tr,wood,false);
  for(const dx of[-2.2,2.2])vnWin(wx+dx,Y0+1.35,wz+wd/2,0,.95,1.15,'glass','vStone',tr,true);
  for(const dz of[-2.2,2.2])vnWin(wx-ww/2,Y0+1.35,wz+dz,-Math.PI/2,.95,1.15,'glass','vStone',tr,true);}
 /* 3. Biogel & Reagent Dispensary Wing (+x): copper-hooded cold-light biogel tuns (#2, #10) */
 {const rx=9.8,rz=-3.4,rr0=3.6,rh=3.8;
  dnDrum('dStoneDrumB',rx,Y0,rz,rr0,rh,st);
  dnDrum('dGlazeDrum',rx,Y0+.3,rz,rr0+.05,.72,teal);
  kput('dConeCu',[rx,Y0+rh-.15,rz],null,[rr0*1.16,2.6,rr0*1.16],null);
  vPst('vPipeC',rx,Y0+rh+2.3,rz,.24,1.2,null);
  const dp=dnOnRing(rx,rz,rr0,-.55);vnDoor(dp[0],Y0,dp[1],-.55,1.1,2.1,'vStone',tr,wood,false);
  dnBiogelTun(rx+1.2,Y0,2.1,.92,1.85,{flueH:1.0});}
 for(const s of[-1,1])dnGodPost(s*4.2,0,D/2+2.0,3.8);}

dDef({key:'dalab_reformation_clinic',name:"Flesh-shaper's clinic",family:'civic',
 tags:{type:['civic','religious'],wealth:'civic',lit:true,role:'flesh_shaper',fitter:'flesh_shaper'},
 w:36,d:28,h:14,nv:2,build:buildDalabReformationClinic});

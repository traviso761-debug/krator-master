// ================================================================= IZIZ VERNACULAR — civic
// School, hospital, barracks + drill yard, the alchemist's compound. Civic
// buildings are built in stone with copper roofs where the Empire still can,
// and they are the buildings (with the rich) that carry electric light.
const VTAG_CIV={type:['civic'],wealth:'civic',lit:true};

// stone civic block helper: stone box, stepped cornice, deco strips between lit windows on the front face
function vnCivicBlock(x,y,z,w,h,d,ry,st,stD,winY,winH,nWin,strips){vnBody('vStone',x,y,z,w,h,d,ry,st,{t:.45});const top=vnCornice('vStone',x,y+h,z,w,d,ry,st,2);
 for(let i=0;i<nWin;i++){const lx=-w/2+w*(i+.5)/nWin;const p=loc(x,z,lx,d/2,ry);vnWin(p[0],y+winY,p[1],ry,1.2,winH,'lit','vStone',st);
  if(strips&&i<nWin-1){const q=loc(x,z,lx+w/(2*nWin),d/2+.02,ry);vnStrip(q[0],y+winY-.5,q[1],ry,.55,winH+1.1,'vStone',stD);}}
 return top;}

// ---------------------------------------------------------------- school: hall with a bell tower, two classroom wings round a shaded yard
function buildVernSchool(G,o){reseed(7501+(o.v|0));const st=vC(vPick(VPAL.stone)),stD=vC(vPick(VPAL.stoneDark)),wood=vC(vPick(VPAL.woodRich)),th=vC(vPick(VPAL.thatch)),cu=vC(0xffffff);
 vnReg('School',0,0,17,15);
 const HW=16,HD=8,HZ=-7,Y0=.5;vB('vStone',0,0,0,30,Y0,26,0,stD);
 // main hall: two storeys of stone
 vnBody('vStone',0,Y0,HZ,HW,4.0,HD,0,st,{t:.45});const c1=vnCorniceBand('vStone',0,Y0+4.0,HZ,HW,HD,0,st,1,false,.45);
 const top=vnCivicBlock(0,c1,HZ,HW-.4,3.6,HD-.4,0,st.clone().multiplyScalar(1.03),stD,1.0,1.6,5,true);
 for(const x of[-5,-2.5,2.5,5])vnWin(x,Y0+1.3,HZ+HD/2,0,1.2,1.8,'lit','vStone',st);vnDoor(0,Y0,HZ+HD/2,0,1.7,2.9,'vStone',st,vC(0x4a2e1c));
 for(const s of[-1,1])for(const z of[-2,2]){vnWin(s*HW/2,Y0+1.3,HZ+z,s*Math.PI/2,1.1,1.7,'lit','vStone',st);vnWin(s*(HW/2-.2),c1+1.0,HZ+z,s*Math.PI/2,1.1,1.5,'lit','vStone',st);}
 for(const x of[-5,-2.5,0,2.5,5])vnWin(x,c1+1.0,HZ-HD/2+.2,Math.PI,1.1,1.5,'glass','vStone',st);
 vnHipRoof('vHipCu',0,top,HZ,HW-.4,HD-.4,2.6,0,cu,1.2);
 // bell tower at the hall's corner: stone shaft, open timber belfry, copper pyramid, bell
 {const tx=HW/2-1.2,tz=HZ-HD/2+1.2,TH=top+3.2;vB('vStone',tx,Y0,tz,3.2,TH-Y0,3.2,0,st);vnCornice('vStone',tx,TH,tz,3.2,3.2,0,st,1);
  for(const sx of[-1,1])for(const sz of[-1,1])vPst('vPost',tx+sx*1.3,TH+.6,tz+sz*1.3,.14,2.6,wood);vB('vWood',tx,TH+3.2,tz,3.2,.25,3.2,0,wood);
  kput('vPyrCu',[tx,TH+3.45,tz],null,[3.8,2.2,3.8],cu);vBall('vFinial',tx,TH+5.9,tz,.22);
  vB('vWood',tx,TH+2.9,tz,.1,.4,.1,0,wood);kput('vBall',[tx,TH+2.0,tz],null,[.5,.6,.5],vC(0x7a6a2a));}
 // classroom wings: single storey stone with timber verandas facing the yard, copper shed roofs
 for(const s of[-1,1]){const wx=s*10.5,WW=7,WD=13,wz=1.5;vnBody('vStone',wx,Y0,wz,WW,3.6,WD,0,st,{t:.4});const t=vnCornice('vStone',wx,Y0+3.6,wz,WW,WD,0,st,1);
  const sa=Math.atan2(1.4,WW),ca=Math.cos(sa),sn=Math.sin(sa),sl=7.0/ca,sq=qEuler(0,0,s*sa);
  vB('vStone',wx+s*3.3,t-.06,wz,.4,1.38,WD,0,st);vB('vWood',wx+s*3.44,t+1.28,wz,.12,.14,WD+1.8,0,wood);
  for(const ez of[-1,1]){const zg=wz+ez*(WD/2-.2);vBq('vStone',wx-s*.16+s*.39*sn,t+.668-.39*ca,zg,sl,.78,.384,sq,st);vB('vStone',wx+s*1.9,t-.08,zg,3.18,.84,.374,0,st);}
  vnShedRoof(wx,t,wz,WD,WW,1.4,-s*Math.PI/2,'vCopperB',cu,.9,.16);   // high on the outer wall: the roof drains toward the yard, onto the veranda roof below it
  const fx=wx-s*WW/2;for(const z of[-4.2,-1.4,1.4,4.2])vnWin(fx,Y0+1.2,wz+z,-s*Math.PI/2,1.3,1.7,'lit','vStone',st);vnDoor(fx,Y0,wz,-s*Math.PI/2,1.2,2.4,'vStone',st,vC(0x4a2e1c),false);   /* between the middle windows: at wz-5.6 it stood where the wing overlaps the hall, the hall's wall a metre behind it */
  vnVeranda(fx-s*1.3,Y0,wz,WD,2.6,-s*Math.PI/2,.04,3.0,wood);vnShedRoof(fx-s*1.3,Y0+3.0,wz,WD,2.6,.6,-s*Math.PI/2,'vCopperB',cu,.4,.12);
  for(const z of[-3,0,3])vnWin(wx+s*WW/2,Y0+1.4,wz+z,s*Math.PI/2,1.1,1.3,'glass','vStone',st);}
 // the yard: paving, a thatch shade on posts with benches under it, planters, lamps, a low wall with a gate to the front
 vnPaving(0,Y0+.02,2,12,12,0,st,26);
 {for(const sx of[-1,1])for(const sz of[-1,1])vPst('vPostB',sx*2.6,Y0,3+sz*2.2,.16,3.2,wood);vnHipRoof('vHipT',0,Y0+3.2,3,5.2,4.4,1.6,0,th,1.0);
  for(const x of[-1.4,1.4])vB('vWood',x,Y0,3,.5,.45,3.6,0,wood);}
 for(const s of[-1,1]){vnPlanter(s*5.5,Y0,-2,3.0,.9,0,wood);vnLampPost(s*4.6,Y0,9.4,3.4);}
 {const CW=30,h=1.4;for(const s of[-1,1]){const L=CW/2-2.2;vB('vStone',s*(2.2+L/2),Y0,11.5,L,h,.5,0,stD);vB('vStone',s*(2.2+L/2),Y0+h,11.5,L+.2,.22,.7,0,st);vB('vStone',s*2.4,Y0,11.5,.8,h+.7,.8,0,st);}
  for(const s of[-1,1])vB('vStone',s*CW/2,Y0,-.5,.5,h,24,0,stD);}
 vnLamp(-1.3,Y0+3.4,HZ+HD/2,0);vnLamp(1.3,Y0+3.4,HZ+HD/2,0);vnBannerPole(0,Y0,9,0,7,vC(0xe07a2a));
 }

// ---------------------------------------------------------------- hospital: a long ward block with deep verandas both sides, a domed entrance pavilion, herb court
function buildVernHospital(G,o){reseed(7511+(o.v|0));const st=vC(vPick(VPAL.stone)),stD=vC(vPick(VPAL.stoneDark)),wood=vC(vPick(VPAL.woodRich)),cu=vC(0xffffff);
 vnReg('Hospital',0,0,20,18);
 const W=26,D=9,H=4.8,Y0=.7;vB('vStone',0,0,0,34,Y0,24,0,stD);
 vnBody('vStone',0,Y0,-2,W,H,D,0,st,{t:.45});const top=vnCornice('vStone',0,Y0+H,-2,W,D,0,st,2);
 vnGableRoof(0,top,-2,W,D,2.6,0,'vGableCu',cu,1.2,'vGableSt',st,.16);
 // ward verandas both long sides: timber posts, copper shed roofs, rails; tall lit windows and doors between them
 for(const s of[-1,1]){const fz=-2+s*D/2;vnVeranda(0,Y0,fz+s*1.5,W-2,3.0,s>0?0:Math.PI,.04,3.4,wood);vnShedRoof(0,Y0+3.4,fz+s*1.5,W-2,3.0,.7,s>0?0:Math.PI,'vCopperB',cu,.5,.12);
  for(let i=0;i<7;i++){const x=s>0&&i===4?2.8:-W/2+W*(i+.5)/7;if(i%3===1)vnDoor(x,Y0,fz,s>0?0:Math.PI,1.3,2.6,'vStone',st,vC(0x4a2e1c),false);   /* the front's second door 0.9 m in from the pavilion's corner (into the pavilion, not its wall) */else vnWin(x,Y0+1.1,fz,s>0?0:Math.PI,1.4,2.4,'lit','vStone',st);}}
 for(const s of[-1,1])for(const z of[-4.5,-2,.5])vnWin(s*W/2,Y0+1.3,z,s*Math.PI/2,1.2,2.0,'lit','vStone',st);
 // entrance pavilion on the front: two storeys, cornices, a drum and copper dome, the door between stone piers
 {const PW=8,PD=6,PZ=-2+D/2+PD/2-.3;vnBody('vStone',0,Y0,PZ,PW,H,PD,0,st,{t:.45});const c1=vnCorniceBand('vStone',0,Y0+H,PZ,PW,PD,0,st,1,false,.45);
  vnBody('vStone',0,c1,PZ,PW-.4,3.0,PD-.4,0,st.clone().multiplyScalar(1.03),{t:.45});const c2=vnCornice('vStone',0,c1+3.0,PZ,PW-.4,PD-.4,0,st,3);
  vPst('vPostS',0,c2,PZ,2.6,1.2,st);vB('vStone',0,c2+1.2,PZ,5.6,.25,5.6,0,stD);kput('vDomeC',[0,c2+1.45,PZ],null,[2.8,2.4,2.8],cu);vBall('vFinial',0,c2+3.95,PZ,.25);
  for(let k=0;k<8;k++){const a=k/8*TAU;vnPlate(Math.cos(a)*2.6,c2+.3,PZ+Math.sin(a)*2.6,.5,.7,.2,-a+Math.PI/2);}
  vnStairs(0,0,PZ+PD/2+1.2,0,4.4,Y0,3,'vStone',st);vnDoor(0,Y0,PZ+PD/2,0,1.9,3.0,'vStone',st,vC(0x4a2e1c),false);
  for(const s of[-1,1]){vB('vStone',s*1.7,Y0,PZ+PD/2+.3,.6,H-.3,.6,0,stD);vnStrip(s*3.2,Y0+.8,PZ+PD/2,0,.6,3.2,'vStone',stD);vnWin(s*2.4,c1+.9,PZ+PD/2-.2,0,1.2,1.6,'lit','vStone',st);}
  for(const s of[-1,1]){vnWin(s*PW/2,Y0+1.3,PZ,s*Math.PI/2,1.2,2.0,'lit','vStone',st);vnWin(s*(PW/2-.2),c1+.9,PZ,s*Math.PI/2,1.1,1.6,'lit','vStone',st);}
  vnLamp(-1.9,Y0+3.6,PZ+PD/2,0);vnLamp(1.9,Y0+3.6,PZ+PD/2,0);}
 // herb court to the front: raised beds, a cistern with a spout, benches, lamps; store room at one end
 vnPaving(0,Y0+.02,7.5,20,6,0,st,30);
 for(const x of[-8,-4,4,8])vnPlanter(x,Y0,7.5,2.6,1.1,0,wood);for(const s of[-1,1])vnLampPost(s*11,Y0,7.5,3.4);
 {const cx=-W/2-2.4;vB('vStone',cx,Y0,-2,3,1.2,3,0,stD);vPst('vTankW',cx,Y0+1.2,-2,1.3,2.4,null);vBq('vHoop',cx,Y0+2.0,-2,1.34,1.34,1,qEuler(Math.PI/2,0,0),vC(0x2e2a26));vBq('vHoop',cx,Y0+3.2,-2,1.34,1.34,1,qEuler(Math.PI/2,0,0),vC(0x2e2a26));
  vB('vIron',cx,Y0+3.6,-2,2.8,.12,2.8,0,vC(0x2e2a26));vPst('vPipe',cx+1.3,Y0+.5,0,.06,.9,vC(0x2e2a26));kput('vPipe',[cx+1.3,Y0+1.4,-.9],qEuler(Math.PI/2,0,0),[.06,1.9,.06],vC(0x2e2a26));vB('vStone',cx+1.3,Y0,.9,1.2,.6,.9,0,stD);}
 {const sx=W/2+2.6;vnBody('vStone',sx,Y0,-2,3.2,3.2,5,0,st,{t:.4});vnCornice('vStone',sx,Y0+3.2,-2,3.2,5,0,st,1);vnHipRoof('vHipCu',sx,Y0+3.2+.58,-2,3.2,5,1.2,0,cu,.6);vnDoor(sx,Y0,.5,0,1.0,2.1,'vStone',st,vC(0x4a2e1c),false);}
 }

// ---------------------------------------------------------------- barracks and drill yard: palisade, two barrack blocks, armoury, watch tower, pells, standard
function buildVernBarracks(G,o){reseed(7521+(o.v|0));const wood=vC(vPick(VPAL.woodMid)),pl=vC(vPick(VPAL.sand)),st=vC(vPick(VPAL.stone)),stD=vC(vPick(VPAL.stoneDark));
 const CW=42,CD=32;vnReg('Barracks and drill yard',0,0,26,14,{type:['civic','military']});
 vB('vStone',0,-.12,0,CW+4,.14,CD+4,0,vC(0x8a7a66));vnPalisade(0,0,0,CW,CD,0,4.2,5);
 // gate towers either side of the gate, a bridge between them, a standard and lamps
 for(const s of[-1,1]){const gx=s*3.6;for(const sx of[-1,1])for(const sz of[-1,1])vPst('vPostB',gx+sx*1.0,0,CD/2+sz*1.0,.16,7,wood);
  vB('vWood',gx,4.6,CD/2,2.6,.2,2.6,0,wood);for(let k=0;k<8;k++){const a=k/8*TAU;vPst('vPost',gx+Math.cos(a)*1.25,4.8,CD/2+Math.sin(a)*1.25,.06,1.0,wood);}
  vnHipRoof('vHipC',gx,7,CD/2,2.6,2.6,1.3,0,null,.6);vnLampPost(s*2.0,0,CD/2+1.4,3.6);}
 vB('vWood',0,4.6,CD/2,5.0,.2,1.4,0,wood);vB('vWood',0,4.8,CD/2+.6,5.0,.9,.08,0,wood);
 for(const s of[-1,1])kput('vWood',[s*1.35,2.2,CD/2+.1],vQ(0,0,0).multiply(qEuler(0,s*.5,0)),[2.4,4.2,.1],wood.clone().multiplyScalar(.85));   // gate leaves, half open
 // two barrack blocks along the sides: timber frame + plaster, verandas to the yard, corrugate gable roofs
 for(const s of[-1,1]){const bx=s*13.5,BW=8,BD=20,Y0=.4;vB('vStone',bx,-.1,-2,BW+.5,.5,BD+.5,0,stD);vnFrame(bx,Y0,-2,BW,3.6,BD,0,wood,.16);vnBody('vPlaster',bx,Y0,-2,BW-.14,3.6,BD-.14,0,pl,{t:.3});
  const t=vnCornice('vWood',bx,Y0+3.6,-2,BW,BD,0,wood,1);vnGableRoof(bx,t,-2,BD,BW,2.4,Math.PI/2,'vGableC',null,1.0,'vGablePl',pl,.12);
  const fx=bx-s*BW/2;vnVeranda(fx-s*1.2,Y0,-2,BD-1,2.4,-s*Math.PI/2,.04,2.9,wood);vnShedRoof(fx-s*1.2,Y0+2.9,-2,BD-1,2.4,.6,-s*Math.PI/2,'vCorr',null,.4,.12);
  for(let i=0;i<6;i++){const z=-2-BD/2+BD*(i+.5)/6;if(i%3===1)vnDoor(fx,Y0,z,-s*Math.PI/2,1.2,2.3,'vWood',wood,vC(0x5a3a24),false);else vnWin(fx,Y0+1.3,z,-s*Math.PI/2,1.2,1.2,'open','vWood',wood,true);}
  for(let i=0;i<5;i++)vnWin(bx+s*BW/2,Y0+1.4,-2-BD/2+BD*(i+.5)/5,s*Math.PI/2,1.0,1.0,'shut','vWood',wood);
  vnChimney(bx,t+2.6,-2-BD/2+3,1.8,.16,true);vnDryingRack(bx,0,-2+BD/2+2.2,0,4);}
 // armoury at the back: squat stone, iron door, lamp
 {const AW=9,AD=6,az=-CD/2+AD/2+1.5;vnBody('vStone',0,0,az,AW,3.4,AD,0,st,{t:.5});vnCornice('vStone',0,3.4,az,AW,AD,0,st,2);vnHipRoof('vHipC',0,3.4+.84,az,AW,AD,1.4,0,null,.7);
  vnOpening(0,0,az+AD/2,0,1.6,2.4,'door',vC(0x3a3632));for(const s of[-1,1])vB('vStone',s*1.05,0,az+AD/2+.1,.3,2.6,.3,0,stD);vB('vStone',0,2.6,az+AD/2+.1,2.6,.3,.4,0,stD);
  for(const x of[-3,3])vnWin(x,1.6,az+AD/2,0,.7,.6,'open','vStone',st);vnLamp(0,3.0,az+AD/2,0);
  for(let k=0;k<6;k++)kput('vWood',[-3.4+k*.5,1.6,az+AD/2+.9],vQ(0,.15,0),[.06,3.2,.06],vC(0x5a4632));vB('vWood',-2.2,1.05,az+AD/2+.6,3.0,.12,.4,0,wood);}   // spear rack
 // watch tower on the back corner
 {const tx=-CW/2+3,tz=-CD/2+3;for(const sx of[-1,1])for(const sz of[-1,1])vPst('vPostB',tx+sx*1.6,-.2,tz+sz*1.6,.18,10.5,wood,qEuler(sz*.05,0,-sx*.05));
  for(const y of[3,6])for(const s of[-1,1]){vB('vWood',tx,y,tz+s*1.5,3.2,.14,.14,0,wood);vB('vWood',tx+s*1.5,y,tz,.14,.14,3.2,0,wood);}
  vB('vWood',tx,8.8,tz,3.8,.22,3.8,0,wood);for(let k=0;k<12;k++){const a=k/12*TAU;vPst('vPost',tx+Math.cos(a)*1.85,9,tz+Math.sin(a)*1.85,.06,1.0,wood);}
  vnHipRoof('vHipC',tx,11.4,tz,3.4,3.4,1.5,0,null,.7);for(const sx of[-1,1])for(const sz of[-1,1])vPst('vPost',tx+sx*1.5,9,tz+sz*1.5,.1,2.4,wood);
  vnLadder(tx+1.2,0,tz+2.2,0,8.8,wood);}
 // the drill yard: paving, pells, a straw archery butt, weapon racks, the standard, benches, water
 vnPaving(0,.02,2,18,20,0,vC(0x8a7a66),40);
 for(let k=0;k<5;k++){vPst('vPostB',-6+k*3,0,7,.16,2.0,vC(0x6a5a48));vB('vWood',-6+k*3,1.5,7,.9,.12,.12,0,vC(0x6a5a48));}
 for(let k=0;k<3;k++){vPst('vStave',-3+k*3,0,-9,.7,1.4,vC(0xc8a870));vBq('vHoop',-3+k*3,.9,-9+.72,.4,.4,1,qEuler(0,0,0),vC(0xc9442a));}
 vnBannerPole(0,0,1,0,9,vC(0xe07a2a));vB('vStone',0,0,1,1.4,.6,1.4,0,stD);
 for(const x of[-5,5]){vB('vWood',x,0,-4,.5,.45,3.0,0,wood);}vnWaterButt(8,0,-6,.5,1.1);vnWaterButt(-8,0,-6,.5,1.1);vnCrate(8.5,0,8,.9,.2,wood);
 vnLampPost(-7,0,1,3.6);vnLampPost(7,0,1,3.6);
 }

// ---------------------------------------------------------------- the alchemist's compound: walled; house with a dome-topped lab tower, still-house of copper, furnace, herb beds
function buildVernAlchemist(G,o){reseed(7531+(o.v|0));const st=vC(vPick(VPAL.stone)),stD=vC(vPick(VPAL.stoneDark)),wood=vC(vPick(VPAL.woodRich)),cu=vC(0xffffff),pl=vC(vPick(VPAL.sand));
 vnReg('Alchemist\'s compound',0,0,17,19,{type:['civic','industry']});
 const CW=28,CD=24,h=2.6;vB('vStone',0,0,0,CW+2,.4,CD+2,0,stD);
 for(const s of[-1,1]){vB('vStone',s*CW/2,0,0,.6,h,CD,0,stD);vB('vStone',s*CW/2,h,0,.9,.3,CD+.3,0,st);}vB('vStone',0,0,-CD/2,CW,h,.6,0,stD);vB('vStone',0,h,-CD/2,CW+.3,.3,.9,0,st);
 for(const s of[-1,1]){const L=CW/2-1.7;vB('vStone',s*(1.7+L/2),0,CD/2,L,h,.6,0,stD);vB('vStone',s*(1.7+L/2),h,CD/2,L+.3,.3,.9,0,st);vB('vStone',s*1.95,0,CD/2,1.0,h+1.0,1.0,0,st);kput('vPyrCu',[s*1.95,h+1.0,CD/2],null,[1.2,.8,1.2],cu);}
 for(let k=-2;k<=2;k++)vB('vIron',k*.6,0,CD/2,.06,h-.2,.06,0,vC(0x2e2a26));for(const y of[.5,h-.5])vB('vIron',0,y,CD/2,3.0,.08,.08,0,vC(0x2e2a26));vnLampPost(-3.4,0,CD/2+1.2,3.2);vnLampPost(3.4,0,CD/2+1.2,3.2);
 // the house: two storeys of stone with a round lab tower carrying a copper dome and a glass lantern
 {const HW=11,HD=8,hx=-5,hz=-5,Y0=.4;vnBody('vStone',hx,Y0,hz,HW,3.8,HD,0,st,{t:.4});const c1=vnCorniceBand('vStone',hx,Y0+3.8,hz,HW,HD,0,st,1,false,.4);
  vnBody('vWood',hx,c1,hz,HW-.3,3.2,HD-.3,0,wood,{t:.4});const c2=vnCornice('vWood',hx,c1+3.2,hz,HW-.3,HD-.3,0,wood,2);vnHipRoof('vHipCu',hx,c2,hz,HW-.3,HD-.3,2.4,0,cu,1.2);
  vnDoor(hx+1.5,Y0,hz+HD/2,0,1.4,2.6,'vStone',st,vC(0x4a2e1c));for(const x of[-3.5,-1.2])vnWin(hx+x,Y0+1.2,hz+HD/2,0,1.2,1.7,'lit','vStone',st);vnStrip(hx+3.9,Y0+.7,hz+HD/2+.02,0,.6,2.8,'vStone',stD);
  for(const x of[-3.6,-1.2,1.2,3.6])vnWin(hx+x,c1+.9,hz+HD/2-.15,0,1.1,1.5,'lit','vWood',wood);
  for(const s of[-1,1])for(const z of[-2,2]){vnWin(hx+s*HW/2,Y0+1.2,hz+z,s*Math.PI/2,1.1,1.7,'lit','vStone',st);vnWin(hx+s*(HW/2-.15),c1+.9,hz+z,s*Math.PI/2,1.0,1.5,'lit','vWood',wood);}
  const tx=hx+HW/2+1.2,tz=hz-HD/2+1.6,TH=c2+3.2;vPst('vPostS',tx,Y0,tz,2.6,TH-Y0,st);vB('vStone',tx,TH,tz,6.0,.35,6.0,0,stD);
  for(let k=0;k<3;k++){const y=Y0+2.2+k*3.0;for(let j=0;j<6;j++){const a=j/6*TAU+k*.3;vnWin(tx+Math.cos(a)*2.6,y,tz+Math.sin(a)*2.6,Math.PI/2-a,.8,1.4,'lit','vStone',st);}}
  for(let k=0;k<10;k++){const a=k/10*TAU;vPst('vPipeC',tx+Math.cos(a)*2.4,TH+.35,tz+Math.sin(a)*2.4,.08,1.6,cu);}
  mesh(lathe({rFn:()=>2.45,H:1.6,nu:24,nv:2}),MAT.glass,G,tx,TH+.35,tz);kput('vDomeC',[tx,TH+1.95,tz],null,[2.7,2.2,2.7],cu);vBall('vFinial',tx,TH+4.3,tz,.28);
  vBall('vBulb',tx,TH+1.1,tz,.22);}
 // still-house: open timber shed with copper stills, coils and glass retorts on a bench; furnace with a chimney behind
 {const sx=7.5,sz=-4,SW=9,SD=8;vB('vStone',sx,0,sz,SW+.4,.4,SD+.4,0,stD);vnFrame(sx,.4,sz,SW,3.6,SD,0,wood,.16);vB('vPlaster',sx,.4,sz-SD/4-.1,SW-.2,3.6,SD/2-.2,0,pl);
  const t=vnCornice('vWood',sx,4.0,sz,SW,SD,0,wood,1,false);vnGableRoof(sx,t,sz,SW,SD,2.3,0,'vGableCu',cu,1.0,'vGablePl',pl,.14);
  for(let k=0;k<3;k++){const px=sx-3+k*3,pz=sz+1.4;vB('vStone',px,.4,pz,1.8,.7,1.8,0,stD);vPst('vPipeC',px,1.1,pz,.75,1.6,cu);kput('vDomeC',[px,2.7,pz],null,[.78,.7,.78],cu);
   vPst('vPipeC',px,3.35,pz,.14,.7,cu);kput('vPipeC',[px+.8,3.9,pz],qEuler(0,0,Math.PI/2*.9),[.1,1.6,.1],cu);for(let j=0;j<4;j++)vBq('vHoop',px+1.6,3.3-j*.35,pz,.32,.32,1,qEuler(0,Math.PI/2,0),cu.clone().multiplyScalar(.8));
   vPst('vBarrel',px+1.6,.4,pz,.4,1.6,wood);vBall('vEmber',px,.75,pz+.85,.16);}
  vB('vWood',sx,.4,sz+3.4,SW-1.4,.9,.8,0,wood);for(let k=0;k<6;k++){const x=sx-3.2+k*1.28;mesh(lathe({rFn:y=>.28*Math.sqrt(clamp(1-Math.pow(y/.5-1,2),0,1))+.04,H:1.0,nu:12,nv:8}),MAT.glass,G,x,1.3,sz+3.4);vPst('vClayPot',x+.5,1.3,sz+3.4,.1,.3,vC(vPick([0x9a5a38,0x5a7a8a])));}
  vB('vStone',sx-3.2,.4,sz-3.2,2.2,1.6,1.6,0,stD);vB('vRustB',sx-3.2,.9,sz-2.4,.9,.6,.2,0);vBall('vEmber',sx-3.2,1.1,sz-2.35,.14);vnChimney(sx-3.2,2.0,sz-3.2,5.4,.3,true);}
 // herb beds, a well, drying racks with bundles, jars along the wall
 for(let k=0;k<4;k++)vnPlanter(-9+k*3.4,0,6.5,2.8,1.2,0,wood);for(let k=0;k<3;k++)vnPlanter(-9+k*3.4,0,9.2,2.8,1.2,0,wood);
 {const wx=7,wz=6;vPst('vPostS',wx,0,wz,1.3,1.1,stD);vB('vClayB',wx,1.1,wz,1.6,.1,1.6,0,vC(0x2f5a5a));for(const s of[-1,1])vPst('vPost',wx+s*1.2,0,wz,.09,2.6,wood);vB('vWood',wx,2.5,wz,2.8,.14,.14,0,wood);vnHipRoof('vHipCu',wx,2.8,wz,2.0,2.0,.9,0,cu,.5);vPst('vRope',wx,1.2,wz,.02,1.3,vC(0xa89878));vnBarrel(wx+.4,1.1,wz+.3,.22,.35,wood);}
 vnDryingRack(-5,0,-CD/2+1.6,0,5);for(let k=0;k<7;k++)vPst('vClayPot',-CW/2+1.2,0,-8+k*1.3,rr(.22,.32),rr(.5,.8),vC(vPick([0x9a5a38,0xb87a4a,0x7a4a30,0x5a7a8a])));
 vnPaving(0,.02,(CD/2-3)/2+2,2.6,CD/2-3,0,st,6);vnLamp(-3.5,3.4,-1,0);
 }

// iron window security grille: nV vertical bars + 2 cross bars seated proud of a recessed window face
function vnIronBars(x,y,z,ry,w,h,nV,iron){nV=nV||3;const f=loc(x,z,0,.11,ry);
 for(let i=0;i<nV;i++){const lx=-w*.36+w*.72*i/Math.max(1,nV-1),p=loc(x,z,lx,.11,ry);vB('vIron',p[0],y+.04,p[1],.045,h-.08,.045,ry,iron);}
 for(const fy of[.28,.72])vB('vIron',f[0],y+h*fy,f[1],w+.08,.045,.055,ry,iron);}

// ---------------------------------------------------------------- Izani merchant wind-catcher tower (#38): orange ashlar counting base, timber-laced plaster shaft, 4-sided badgir head
function buildVernMerchantTower(G,o){reseed(7541+(o.v|0));
 const st=vC(vPick(VPAL.stone)),stD=vC(vPick(VPAL.stoneDark)),or=vC(vPick(VPAL.orange)),orSt=vC(0xd68438),orQuoin=vC(0xb66022),
  pl=vC(vPick(VPAL.sand)),wood=vC(vPick(VPAL.woodRich)),trim=vC(vPick(VPAL.trim)),cu=vC(0xffffff),iron=vC(0x2a2622),gold=vC(0xc9a24a);
 vnReg('Merchant wind-catcher tower',0,0,7.2,26.8,{type:['civic','single-family dwelling'],wealth:'rich',role:'merchant-tower',job:'trading'});
 const Y0=.55,W1=10.0,D1=10.0,H1=4.5;
 // stepped dark stone plinth & front stairs
 vB('vStone',0,-.1,0,W1+1.4,Y0+.1,D1+1.4,0,stD);vnPaving(0,.02,0,W1+1.8,D1+1.8,0,stD,18);
 vnStairs(0,0,D1/2+1.05,0,3.2,Y0,3,'vStone',st);
 // ground storey: dressed warm Iziz-orange ashlar counting room with rusticated corner quoins & iron-barred windows
 vnBody('vStone',0,Y0,0,W1,H1,D1,0,orSt,{t:.48});
 for(const sx of[-1,1])for(const sz of[-1,1])for(let k=0;k<5;k++){
  const qy=Y0+k*.88,qw=k%2?.86:.68;vB('vStone',sx*(W1/2-.28),qy,sz*(D1/2-.28),qw,.82,qw,0,orQuoin);}
 // arched/stepped lintelled counting-room portal on +z
 vnDoor(0,Y0,D1/2,0,1.6,2.8,'vStone',or,wood,false);
 vB('vStone',0,Y0+3.02,D1/2+.16,2.55,.26,.34,0,orQuoin);vB('vStone',0,Y0+3.28,D1/2+.12,1.95,.22,.28,0,st);
 vnLamp(-1.45,Y0+3.05,D1/2,0);vnLamp(1.45,Y0+3.05,D1/2,0);
 for(const x of[-3.15,3.15]){vnWin(x,Y0+1.35,D1/2,0,1.1,1.55,'lit','vStone',st);vnIronBars(x,Y0+1.35,D1/2,0,1.1,1.55,3,iron);}
 for(const s of[-1,1])for(const z of[-2.5,2.5]){vnWin(s*W1/2,Y0+1.35,z,s*Math.PI/2,1.05,1.5,'lit','vStone',st);vnIronBars(s*W1/2,Y0+1.35,z,s*Math.PI/2,1.05,1.5,3,iron);}
 for(const x of[-2.6,2.6]){vnWin(x,Y0+1.4,-D1/2,Math.PI,1.0,1.4,'glass','vStone',st);vnIronBars(x,Y0+1.4,-D1/2,Math.PI,1.0,1.4,3,iron);}
 const c1=vnCorniceBand('vStone',0,Y0+H1,0,W1,D1,0,or,2,true,.48);
 // tier 2: timber-laced lime-plaster clerk & archive floor
 // the storeys above step in at the front and the east side only: their backs and west sides stand on the counting room's
 // back and west walls, so the stairs (ladders) can run up along those two walls (the interiors planner's rule;
 // kits/interiors/sets/iziz-desert.js plans every floor). Each tier's centre is (ox, oz) from the counting room's.
 const W2=8.8,D2=8.8,H2=4.3,ox2=-(W1-W2)/2,oz2=-(D1-D2)/2;
 vnBody('vPlaster',ox2,c1,oz2,W2,H2,D2,0,pl,{t:.38});
 for(const sx of[-1,1])for(const sz of[-1,1])vPst('vPost',ox2+sx*(W2/2-.04),c1,oz2+sz*(D2/2-.04),.18,H2,wood);
 for(const ly of[1.35,2.95])vnBand('vWood',ox2,c1+ly,oz2,W2+.24,.2,D2+.24,0,wood,.26);
 for(const x of[-2.45,2.45])vnWin(ox2+x,c1+1.45,oz2+D2/2,0,1.15,1.5,'lit','vWood',wood,true);
 vnStrip(ox2,c1+.95,oz2+D2/2+.02,0,.68,2.5,'vWood',or);
 for(const s of[-1,1])for(const z of[-2.3,2.3])vnWin(ox2+s*W2/2,c1+1.45,oz2+z,s*Math.PI/2,1.1,1.45,'lit','vWood',wood,true);
 for(const x of[-2.2,2.2])vnWin(ox2+x,c1+1.5,oz2-D2/2,Math.PI,1.05,1.4,'glass','vWood',wood);
 const c2=c1+H2+.32;vnBand('vWood',ox2,c1+H2,oz2,W2+.38,.32,D2+.38,0,wood,.42);
 // tier 3: merchant family reception storey with cantilevered carved mashrabiya oriel on +z
 const W3=8.2,D3=8.2,H3=4.1,ox3=-(W1-W3)/2,oz3=-(D1-D3)/2;
 vnBody('vPlaster',ox3,c2,oz3,W3,H3,D3,0,pl.clone().multiplyScalar(1.03),{t:.34});
 for(const sx of[-1,1])for(const sz of[-1,1])vPst('vPost',ox3+sx*(W3/2-.04),c2,oz3+sz*(D3/2-.04),.17,H3,wood);
 vnBand('vWood',ox3,c2+1.95,oz3,W3+.22,.18,D3+.22,0,wood,.24);
 {const oz=oz3+D3/2+.56,ow=2.9,oh=2.45,oy=c2+.85;
  for(const x of[-1.1,0,1.1])vBeam([ox3+x,oy-.65,oz3+D3/2-.05],[ox3+x,oy+.05,oz+.36],.14,wood);
  vB('vWood',ox3,oy-.12,oz,ow+.16,.16,1.15,0,wood);vB('vWood',ox3,oy+.04,oz+.04,ow,oh,1.05,0,wood);
  for(let k=-3;k<=3;k++)vB('vWood',ox3+k*.36,oy+.22,oz+.59,.06,oh-.38,.06,0,trim);
  vB('vWinLit',ox3,oy+.32,oz+.53,ow-.42,oh-.62,.06,0);
  vnHipRoof('vHipCu',ox3,oy+oh+.04,oz,ow+.18,1.15,.68,0,cu,.24);}
 for(const x of[-2.55,2.55])vnStrip(ox3+x,c2+.85,oz3+D3/2+.02,0,.58,2.45,'vWood',wood);
 for(const s of[-1,1]){vnWin(ox3+s*W3/2,c2+1.35,oz3-2.1,s*Math.PI/2,1.05,1.45,'lit','vWood',wood,true);vnWin(ox3+s*W3/2,c2+1.35,oz3+2.1,s*Math.PI/2,1.05,1.45,'lit','vWood',wood,true);}
 for(const x of[-2.1,0,2.1])vnWin(ox3+x,c2+1.4,oz3-D3/2,Math.PI,1.0,1.35,'lit','vWood',wood);
 const c3=c2+H3+.30;vnBand('vWood',ox3,c2+H3,oz3,W3+.36,.30,D3+.36,0,or,.40);
 // tier 4: upper belvedere & deep corbelled cornice
 const W4=7.6,D4=7.6,H4=3.5,ox4=-(W1-W4)/2,oz4=-(D1-D4)/2;
 vnBody('vPlaster',ox4,c3,oz4,W4,H4,D4,0,pl,{t:.32});
 for(const sx of[-1,1])for(const sz of[-1,1])vPst('vPost',ox4+sx*(W4/2-.04),c3,oz4+sz*(D4/2-.04),.16,H4,wood);
 vnBand('vPlaster',ox4,c3+H4-.55,oz4,W4+.18,.32,D4+.18,0,or,.22);
 for(let f=0;f<4;f++){const a=f*Math.PI/2;for(const u of[-1.85,1.85]){const p=loc(ox4,oz4,u,W4/2,a);vnWin(p[0],c3+1.05,p[1],a,1.0,1.45,'lit','vWood',or);}}
 const cTop=vnCornice('vStone',ox4,c3+H4,oz4,W4,D4,0,or,3,true);
 // corner roof parapet & 4 copper-capped corner pinnacles
 for(const sx of[-1,1])for(const sz of[-1,1]){const px=ox4+sx*(W4/2-.55),pz=oz4+sz*(D4/2-.55);
  vB('vStone',px,cTop,pz,.95,.95,.95,0,st);kput('vPyrCu',[px,cTop+.95,pz],null,[1.15,.85,1.15],cu);vBall('vFinial',px,cTop+1.9,pz,.14,gold);}
 // 4-SIDED OPEN-LOUVRED BADGIR WIND-CATCHER HEAD (y = cTop .. ~26.6 m), over tier 4's centre
 const BW=5.2,BH=4.0,by=cTop+.28,bx=ox4,bz=oz4;
 vB('vStone',bx,cTop,bz,BW+.55,.28,BW+.55,0,stD);
 // 4 corner masonry piers + 4 mid-face mullions + the shaft's plank floor
 vB('vWood',bx,by,bz,BW-1.1,.18,BW-1.1,0,wood);   /* the shaft's plank floor (a dark plate read as a void: Travis, 2026-12-10) */
 for(const sx of[-1,1])for(const sz of[-1,1])vB('vStone',bx+sx*(BW/2-.34),by,bz+sz*(BW/2-.34),.68,BH,.68,0,orSt);
 for(let f=0;f<4;f++){const a=f*Math.PI/2,m=loc(bx,bz,0,BW/2-.24,a);vB('vStone',m[0],by,m[1],.42,BH,.48,a,st);
  // twin open-louvred wind-intake bays per face: 6 angled hardwood louvre slats + projecting tie-poles
  for(const bu of[-1.12,1.12]){
   for(let l=0;l<6;l++){const ly=by+.52+l*.54,lp=loc(bx,bz,bu,BW/2-.22,a);
    vBq('vWood',lp[0],ly,lp[1],1.48,.07,.32,vQ(a,.46,0),wood);}
   for(const py of[by+1.35,by+2.95]){const a0=loc(bx,bz,bu,BW/2-.45,a),a1=loc(bx,bz,bu,BW/2+.42,a);vBeam([a0[0],py,a0[1]],[a1[0],py,a1[1]],.08,wood);}}}
 // internal X-diagonal masonry wind-baffle vanes dividing the shaft into 4 quadrants
 vB('vPlaster',bx,by+.1,bz,BW*1.12,BH-.15,.22,Math.PI/4,pl);
 vB('vPlaster',bx,by+.1,bz,BW*1.12,BH-.15,.22,-Math.PI/4,pl);
 // badgir crown cornice, ribbed copper pyramidal cap & tall copper finial
 const bTop=vnCornice('vStone',bx,by+BH,bz,BW,BW,0,or,2,true);
 vnPyrRoof('vPyrCu',bx,bTop,bz,BW+.2,BW+.2,1.55,0,cu,.48);
 vPst('vPipeC',bx,bTop+1.45,bz,.11,1.35,cu);vBall('vFinial',bx,bTop+2.2,bz,.28,gold);vBall('vFinial',bx,bTop+2.9,bz,.16,gold);
 vnBannerPole(W1/2-.4,Y0,D1/2+.55,0,6.2,or);}

// ---------------------------------------------------------------- village domed shrine (#39 small, 9 x 12 m): core/hamlet Iziz religious slot
function buildVernShrineSmall(G,o){reseed(7551+(o.v|0));
 const st=vC(vPick(VPAL.stone)),stD=vC(vPick(VPAL.stoneDark)),or=vC(vPick(VPAL.orange)),pl=vC(0xf2ede0),
  wood=vC(vPick(VPAL.woodRich)),trim=vC(vPick(VPAL.trim)),cu=vC(0xffffff),iron=vC(0x2a2622),gold=vC(0xc9a24a);
 vnReg('Village domed shrine',0,0,5.6,9.8,{type:['religious','civic'],wealth:'civic',role:'shrine',job:'worship'});
 const W=6.2,D=6.2,CZ=-1.5,P0=.32,P1=.32,PY=P0+P1,H=3.2,FZ=CZ+D/2;
 // stepped stone podium & incense forecourt apron on +z (fits cleanly inside 9 x 12 m)
 vB('vStone',0,-.08,0,8.2,P0+.08,10.8,0,stD);vB('vStone',0,P0,-.3,7.2,P1,8.8,0,st);
 vnStairs(0,0,5.15,0,2.6,PY,3,'vStone',st);
 // cella: whitewashed walls, orange ashlar corner piers, stepped orange cornice
 vnBody('vPlaster',0,PY,CZ,W,H,D,0,pl,{t:.34});
 for(const sx of[-1,1])for(const sz of[-1,1])vB('vStone',sx*(W/2-.18),PY,CZ+sz*(D/2-.18),.48,H,.48,0,or);
 const top=vnCornice('vStone',0,PY+H,CZ,W,D,0,or,2,true);
 // columned incense porch on +z (z = FZ .. FZ+2.1)
 {const PD=2.1,pz=FZ+PD/2;
  for(const x of[-2.5,-.85,.85,2.5]){vPst('vPostS',x,PY,FZ+PD-.2,.18,2.75,st);vB('vStone',x,PY+2.75,FZ+PD-.2,.46,.2,.46,0,or);}
  vB('vStone',0,PY+2.95,pz,W-.4,.22,PD+.2,0,st);
  vnShedRoof(0,PY+3.17,pz,W-.2,PD,.52,0,'vCopperB',cu,.32,.12);}
 vnDoor(0,PY,FZ,0,1.35,2.4,'vStone',or,trim,false);
 for(const s of[-1,1]){vnWin(s*2.05,PY+1.15,FZ,0,.78,1.15,'lit','vStone',st);
  vnWin(s*W/2,PY+1.2,CZ,s*Math.PI/2,.85,1.25,'lit','vStone',st);vnStrip(s*W/2,PY+.8,CZ-1.8,s*Math.PI/2,.48,2.0,'vStone',or);}
 vnWin(0,PY+1.25,CZ-D/2,Math.PI,.9,1.2,'lit','vStone',st);
 // elevated octagonal tambour drum (2.15 m tall) + ribbed copper dome + gilt finial
 const DR=2.25,DH=2.15;
 vPst('vPostS',0,top,CZ,DR+.18,.26,stD);vPst('vPostS',0,top+.26,CZ,DR,DH,pl);
 vPst('vPostS',0,top+.26+DH,CZ,DR+.2,.26,or);
 for(let k=0;k<8;k++){const a=k/8*TAU;
  if(k%2===0){const wx=Math.sin(a)*DR,wz=CZ+Math.cos(a)*DR;vnWin(wx,top+.72,wz,a,.62,1.05,'lit','vStone',or);}
  const pa=a+Math.PI/8;vPst('vPostS',Math.sin(pa)*(DR+.04),top+.26,CZ+Math.cos(pa)*(DR+.04),.11,DH,st);}
 const dy=top+.52+DH,dR=2.38,dH=1.85;
 kput('vDomeC',[0,dy,CZ],null,[dR,dH,dR],cu);
 for(let r=0;r<8;r++){const a=r/8*TAU;
  for(let s=0;s<3;s++){const t0=s/3*Math.PI/2,t1=(s+1)/3*Math.PI/2;
   vBeam([Math.sin(a)*dR*Math.cos(t0),dy+dH*Math.sin(t0),CZ+Math.cos(a)*dR*Math.cos(t0)],
         [Math.sin(a)*dR*Math.cos(t1),dy+dH*Math.sin(t1),CZ+Math.cos(a)*dR*Math.cos(t1)],.07,cu,'vPipeC');}}
 vPst('vPipeC',0,dy+dH-.05,CZ,.12,.95,cu);vBall('vFinial',0,dy+dH+.95,CZ,.24,gold);
 // forecourt incense brazier + votive lamps & bell frame
 {const bz=FZ+2.95;vPst('vPostS',0,PY,bz,.46,.42,stD);vPst('vPipeC',0,PY+.42,bz,.52,.24,cu);
  vB('vStone',0,PY+.64,bz,.62,.05,.62,0,vC(0x8a8078));   /* the brazier's ash bed */vBall('vEmber',0,PY+.72,bz,.16);vBall('vEmber',.14,PY+.7,bz-.08,.11);}
 for(const s of[-1,1])vnLampPost(s*2.85,PY,FZ+3.1,2.7);
 {const bx=-3.25,bz=FZ+1.5;for(const s of[-1,1])vPst('vPost',bx+s*.55,PY,bz,.07,2.35,wood);
  vB('vWood',bx,PY+2.35,bz,1.35,.14,.18,0,wood);vBall('vFinial',bx,PY+1.95,bz,.26,gold,1.25);}}

// ---------------------------------------------------------------- town domed shrine (#39, 16 x 20 m): 4.8 m tambour drum for upward sightline + incense court
function buildVernTownShrine(G,o){reseed(7561+(o.v|0));
 if((o.v|0)===1){buildVernShrineSmall(G,o);return;}
 const st=vC(vPick(VPAL.stone)),stD=vC(vPick(VPAL.stoneDark)),or=vC(vPick(VPAL.orange)),orSt=vC(0xd68438),
  pl=vC(0xf4efe2),wood=vC(vPick(VPAL.woodRich)),trim=vC(vPick(VPAL.trim)),cu=vC(0xffffff),iron=vC(0x2a2622),gold=vC(0xd2a84a);
 vnReg('Domed shrine',0,0,10.5,17.8,{type:['religious','civic'],wealth:'civic',role:'shrine',job:'worship'});
 const Y0=.65,W=11.6,D=10.6,CZ=-3.1,H1=4.8,FZ=CZ+D/2;
 // stepped stone podium across plot (15.0 x 18.8 m) + ceremonial front stair
 vB('vStone',0,-.1,-.2,15.0,.42,18.8,0,stD);vB('vStone',0,.32,-.2,14.0,.33,17.8,0,st);
 vnStairs(0,0,8.95,0,4.6,Y0,4,'vStone',st);
 // enclosed incense forecourt on +z (z = FZ .. +8.4) with low stone balustrade walls, gate piers, brazier & portico
 {const CF=8.4,CW=13.6,wh=1.25;
  for(const s of[-1,1]){vB('vStone',s*CW/2,Y0,(FZ+CF)/2,.48,wh,CF-FZ,0,stD);vB('vStone',s*CW/2,Y0+wh,(FZ+CF)/2,.68,.2,CF-FZ+.2,0,or);
   const L=(CW-4.6)/2;vB('vStone',s*(2.3+L/2),Y0,CF,L,wh,.48,0,stD);vB('vStone',s*(2.3+L/2),Y0+wh,CF,L+.2,.2,.68,0,or);
   vB('vStone',s*2.35,Y0,CF,.95,wh+1.05,.95,0,orSt);kput('vPyrCu',[s*2.35,Y0+wh+1.05,CF],null,[1.18,.82,1.18],cu);
   vnLampPost(s*3.6,Y0,CF-.8,3.3);vnPlanter(s*4.6,Y0,FZ+3.8,2.2,.85,0,wood);}
  vnPaving(0,Y0+.02,(FZ+CF)/2,CW-1.2,CF-FZ-.8,0,st,24);
  // grand bronze-and-ashlar incense altar brazier in the centre of the forecourt
  const bz=FZ+3.85;vPst('vPostS',0,Y0,bz,1.15,.36,stD);vPst('vPostS',0,Y0+.36,bz,.82,.55,orSt);
  vPst('vPipeC',0,Y0+.91,bz,.95,.36,cu);vBq('vHoop',0,Y0+1.1,bz,.98,.98,1,qEuler(Math.PI/2,0,0),gold);
  vB('vStone',0,Y0+1.24,bz,1.15,.06,1.15,0,vC(0x8a8078));   /* the altar brazier's ash bed */
  for(let e=0;e<6;e++){const a=e/6*TAU;vBall('vEmber',Math.cos(a)*.32,Y0+1.34,bz+Math.sin(a)*.32,.15);}
  vBall('vEmber',0,Y0+1.42,bz,.22);
  // flanking copper incense censers on tripods & Izani banners
  for(const s of[-1,1]){vPst('vPipeC',s*2.4,Y0,bz,.18,1.35,cu);kput('vDomeC',[s*2.4,Y0+1.35,bz],null,[.34,.28,.34],cu);
   vBall('vEmber',s*2.4,Y0+1.4,bz,.09);vnBannerPole(s*5.6,Y0,CF+.45,0,6.4,or);}}
 // 3-bay columned incense portico along cella front (z = FZ .. FZ+2.5)
 {const PD=2.5,pz=FZ+PD/2;
  for(let i=0;i<4;i++){const x=-4.5+i*3.0;vB('vStone',x,Y0,FZ+PD-.28,.62,.45,.62,0,stD);
   vPst('vPostS',x,Y0+.45,FZ+PD-.28,.24,3.15,st);vB('vStone',x,Y0+3.6,FZ+PD-.28,.68,.26,.68,0,or);}
  vB('vStone',0,Y0+3.86,pz,W-.8,.3,PD+.25,0,orSt);
  vnShedRoof(0,Y0+4.16,pz,W-.6,PD,.68,0,'vCopperB',cu,.42,.14);}
 // sanctuary cella: dressed orange ashlar dado + whitewashed upper walls + corner pilasters + stepped cornice
 vnBody('vStone',0,Y0,CZ,W,1.55,D,0,orSt,{t:.46});
 vnBody('vPlaster',0,Y0+1.55,CZ,W-.08,H1-1.55,D-.08,0,pl,{t:.44});
 vnBand('vStone',0,Y0+1.5,CZ,W+.22,.22,D+.22,0,or,.26);
 for(const sx of[-1,1])for(const sz of[-1,1])vB('vStone',sx*(W/2-.24),Y0,CZ+sz*(D/2-.24),.68,H1,.68,0,orSt);
 vnDoor(0,Y0,FZ,0,1.85,3.1,'vStone',or,wood,false);
 vB('vStone',0,Y0+3.32,FZ+.14,2.8,.28,.32,0,or);vnLamp(-1.6,Y0+3.2,FZ,0);vnLamp(1.6,Y0+3.2,FZ,0);
 for(const s of[-1,1]){vnWin(s*3.3,Y0+1.65,FZ,0,1.15,1.8,'lit','vStone',or);vnStrip(s*4.85,Y0+1.1,FZ+.02,0,.55,2.9,'vStone',orSt);
  for(const z of[-3.0,0,3.0])vnWin(s*W/2,Y0+1.65,CZ+z,s*Math.PI/2,1.1,1.75,'lit','vStone',or);
  for(const z of[-1.5,1.5])vnStrip(s*W/2,Y0+1.1,CZ+z,s*Math.PI/2,.52,2.8,'vStone',orSt);}
 for(const x of[-3.2,0,3.2])vnWin(x,Y0+1.7,CZ-D/2,Math.PI,1.1,1.7,'lit','vStone',or);
 const c1=vnCornice('vStone',0,Y0+H1,CZ,W,D,0,or,2,true);
 // 4 corner domed roof tourelles framing the central tambour
 for(const sx of[-1,1])for(const sz of[-1,1]){const tx=sx*(W/2-1.15),tz=CZ+sz*(D/2-1.15);
  vPst('vPostS',tx,c1,tz,.95,1.55,st);vPst('vPostS',tx,c1+1.55,tz,1.08,.2,or);
  kput('vDomeC',[tx,c1+1.75,tz],null,[1.02,.85,1.02],cu);vBall('vFinial',tx,c1+2.68,tz,.15,gold);}
 // TALL TAMBOUR DRUM (4.75 m drum height — clears parapet for steep upward street sightlines!)
 const DR=4.15,DH=4.75;
 vPst('vPostS',0,c1,CZ,DR+.32,.38,stD);vPst('vPostS',0,c1+.38,CZ,DR,DH-0.38,pl);
 vPst('vPostS',0,c1+2.15,CZ,DR+.16,.24,or);
 vPst('vPostS',0,c1+DH,CZ,DR+.28,.34,orSt);vPst('vPostS',0,c1+DH+.34,CZ,DR+.42,.24,or);
 for(let k=0;k<8;k++){const a=k/8*TAU,wx=Math.sin(a)*DR,wz=CZ+Math.cos(a)*DR;
  vnWin(wx,c1+2.55,wz,a,.95,1.75,'lit','vStone',or);
  vB('vStone',Math.sin(a)*(DR+.06),c1+.75,CZ+Math.cos(a)*(DR+.06),1.1,.95,.14,a,orSt);
  const pa=a+Math.PI/8;vPst('vPostS',Math.sin(pa)*(DR+.08),c1+.38,CZ+Math.cos(pa)*(DR+.08),.18,DH-.38,orSt);}
 // RIBBED COPPER DOME + OPEN LANTERN CUPOLA + GILT SUN FINIAL
 const dy=c1+DH+.58,dR=4.35,dH=3.55;
 kput('vDomeC',[0,dy,CZ],null,[dR,dH,dR],cu);
 for(let r=0;r<12;r++){const a=r/12*TAU;
  for(let s=0;s<4;s++){const t0=s/4*Math.PI/2*.92,t1=(s+1)/4*Math.PI/2*.92;
   vBeam([Math.sin(a)*dR*Math.cos(t0),dy+dH*Math.sin(t0),CZ+Math.cos(a)*dR*Math.cos(t0)],
         [Math.sin(a)*dR*Math.cos(t1),dy+dH*Math.sin(t1),CZ+Math.cos(a)*dR*Math.cos(t1)],.095,cu,'vPipeC');}}
 const ly=dy+dH-.12;vPst('vPostS',0,ly,CZ,1.15,.26,or);
 for(let k=0;k<8;k++){const a=k/8*TAU;vPst('vPipeC',Math.sin(a)*.92,ly+.26,CZ+Math.cos(a)*.92,.075,1.35,cu);}
 vBall('vBulb',0,ly+.9,CZ,.24);vPst('vPostS',0,ly+1.61,CZ,1.12,.18,or);
 kput('vDomeC',[0,ly+1.79,CZ],null,[1.08,.78,1.08],cu);
 vPst('vPipeC',0,ly+2.52,CZ,.09,1.1,cu);vBall('vFinial',0,ly+3.65,CZ,.3,gold);}

// ---------------------------------------------------------------- Izani factor's house (#47, 20 x 16 m): orange ashlar counting & strong-room, upper dwelling, outside stair, yard weighing porch
function buildVernFactorHouse(G,o){reseed(7571+(o.v|0));
 const st=vC(vPick(VPAL.stone)),stD=vC(vPick(VPAL.stoneDark)),or=vC(vPick(VPAL.orange)),orSt=vC(0xd68438),orQuoin=vC(0xb66022),
  pl=vC(vPick(VPAL.sand)),wood=vC(vPick(VPAL.woodRich)),wdMid=vC(vPick(VPAL.woodMid)),trim=vC(vPick(VPAL.trim)),
  cu=vC(0xffffff),iron=vC(0x2a2622),tileC=vC(0xb85838);
 vnReg("Factor's house and weigh porch",0,0,12.2,12.5,{type:['civic','single-family dwelling','market/shop'],wealth:'rich',role:'factor',job:'trading'});
 const Y0=.55,BX=.55,BZ=.25,W=15.4,D=9.0,H1=4.1,H2=3.5,FZ=BZ+D/2,RZ=BZ-D/2;
 // full-plot stone base apron (19.0 x 15.2 m inside 20 x 16 m)
 vB('vStone',0,-.1,0,19.0,Y0+.1,15.2,0,stD);vnPaving(0,Y0+.02,0,18.2,14.4,0,st,28);
 vnStairs(-2.2,0,7.25,0,3.6,Y0,3,'vStone',st);vnStairs(0,0,-7.25,Math.PI,4.2,Y0,3,'vStone',st);
 // GROUND STOREY: dressed warm Iziz-orange ashlar (west = counting room; east = vaulted iron-barred resin strong-room)
 vnBody('vStone',BX,Y0,BZ,W,H1,D,0,orSt,{t:.46});
 for(const sx of[-1,1])for(const sz of[-1,1])for(let k=0;k<5;k++){
  vB('vStone',BX+sx*(W/2-.28),Y0+k*.8,BZ+sz*(D/2-.28),k%2?.82:.64,.76,k%2?.82:.64,0,orQuoin);}
 // strong-room heavy pilaster buttresses & iron tie-plates on +x half (x > BX+.8)
 for(const x of[BX+1.2,BX+4.4,BX+W/2-.32])for(const sz of[-1,1])vB('vStone',x,Y0,BZ+sz*(D/2+.06),.56,H1,.22,0,orQuoin);
 // ground front (+z): counting-room door & lit windows on west, iron-barred strong-room embrasures on east
 vnDoor(BX-3.2,Y0,FZ,0,1.55,2.75,'vStone',or,wood,false);
 for(const x of[BX-5.8,BX-.55])vnWin(x,Y0+1.2,FZ,0,1.25,1.6,'lit','vStone',st);
 for(const x of[BX+2.8,BX+5.95]){vnWin(x,Y0+1.45,FZ,0,.95,1.25,'shut','vStone',stD);vnIronBars(x,Y0+1.45,FZ,0,.95,1.25,4,iron);}
 // ground sides: strong-room iron-barred slits on +x, counting window on -x
 for(const z of[BZ-2.2,BZ+2.2]){vnWin(BX+W/2,Y0+1.5,z,Math.PI/2,.9,1.2,'shut','vStone',stD);vnIronBars(BX+W/2,Y0+1.5,z,Math.PI/2,.9,1.2,4,iron);}
 vnWin(BX-W/2,Y0+1.25,BZ+2.0,-Math.PI/2,1.15,1.5,'lit','vStone',st);
 // ground rear (-z, opening directly onto the covered yard weighing porch!): wide counting/strong-room doors + barred strong-room window
 vnDoor(BX-1.8,Y0,RZ,Math.PI,1.75,2.8,'vStone',or,wood,false);
 vnDoor(BX+3.0,Y0,RZ,Math.PI,1.45,2.55,'vStone',stD,iron,false);
 vnWin(BX-5.2,Y0+1.2,RZ,Math.PI,1.25,1.55,'lit','vStone',st);
 vnWin(BX+5.85,Y0+1.45,RZ,Math.PI,.95,1.25,'shut','vStone',stD);vnIronBars(BX+5.85,Y0+1.45,RZ,Math.PI,.95,1.25,4,iron);
 // jettied string course & timber-frame + lime-plaster upper factor's dwelling
 const Y1=Y0+H1+.34;vnBand('vWood',BX,Y0+H1,BZ,W+.46,.34,D+.46,0,wood,.50);
 vnFrame(BX,Y1,BZ,W+.16,H2,D+.16,0,wood,.17);
 vnBody('vPlaster',BX,Y1,BZ,W,H2,D,0,pl,{t:.32});
 for(const sz of[-1,1])for(const dx of[-5.8,-1.8,2.2,6.0]){
  vBeam([BX+dx-.7,Y1+.2,BZ+sz*(D/2+.06)],[BX+dx+.7,Y1+H2-.2,BZ+sz*(D/2+.06)],.12,wood);}
 for(const x of[-5.4,-2.4,.8,3.8,6.4]){
  vnWin(BX+x,Y1+.95,FZ,0,1.2,1.55,'lit','vWood',or,true);
  vnWin(BX+x,Y1+.95,RZ,Math.PI,1.2,1.55,'lit','vWood',or,true);}
 for(const x of[-3.9,-.8,2.3,5.1])vnStrip(BX+x,Y1+.55,FZ+.03,0,.54,2.1,'vWood',wood);
 for(const z of[BZ-2.4,BZ+2.4])vnWin(BX+W/2,Y1+.95,z,Math.PI/2,1.15,1.5,'lit','vWood',or,true);
 vnWin(BX-W/2,Y1+.95,BZ+2.2,-Math.PI/2,1.15,1.5,'lit','vWood',or,true);
 const top=vnCornice('vWood',BX,Y1+H2,BZ,W+.2,D+.2,0,or,2,true);
 vnHipRoof('vHipC',BX,top,BZ,W+.2,D+.2,2.65,0,tileC,.88);
 // stone chimney + rooftop copper Resinmongers wind-vane finial
 vB('vStone',BX+5.2,top+.4,BZ-2.1,1.15,2.55,1.15,0,orSt);vB('vStone',BX+5.2,top+2.95,BZ-2.1,1.4,.24,1.4,0,or);
 vPst('vPipeC',BX,top+2.5,BZ,.09,1.05,cu);vBall('vFinial',BX,top+3.6,BZ,.24,or);
 // OUTSIDE STONE-AND-TIMBER STAIR on -x flank (x = -8.25) climbing from yard/front up to upper dwelling landing
 {const sx=BX-W/2-1.1,lz=BZ-1.85,sRise=Y1-Y0,nSt=12,run=nSt*.33;
  // upper covered timber landing at z = lz, door into 2nd-floor dwelling
  vB('vStone',sx,Y0,lz,1.95,1.4,2.5,0,stD);
  for(const dz of[-1.05,1.05])for(const dx of[-.78,.78])vPst('vPost',sx+dx,Y0+1.4,lz+dz,.12,sRise-1.4+2.65,wood);
  vB('vWood',sx,Y1-.2,lz,2.05,.22,2.6,0,wood);
  vnShedRoof(sx,Y1+2.65,lz,2.6,2.05,.55,-Math.PI/2,'vCopperB',cu,.32,.12);
  vnDoor(BX-W/2,Y1,lz,-Math.PI/2,1.1,2.2,'vWood',or,trim,false);
  // straight stair rising toward -z (into the landing) from z = lz+1.3+run to z = lz+1.3
  const zFoot=lz+1.3+run;
  for(let k=0;k<nSt;k++){const f=(k+.5)/nSt,zk=zFoot-run*f,yk=Y0+sRise*k/nSt;
   if(k<5)vB('vStone',sx,Y0,zk,1.55,yk-Y0+.14,.35,0,k%2?st:orSt);
   else vB('vWood',sx,yk,zk,1.5,.09,.35,0,wood);}
  for(const dx of[-.72,.72]){vBeam([sx+dx,Y0+.1,zFoot],[sx+dx,Y1-.08,lz+1.3],.12,wood);
   vBeam([sx+dx,Y0+.95,zFoot],[sx+dx,Y1+.92,lz+1.3],.08,wood);
   for(let p=0;p<=4;p++){const t=p/4;vPst('vPost',sx+dx,Y0+sRise*t,zFoot-run*t,.055,.92,wood);}}
  vB('vWood',sx-.75,Y1+.92,lz,.09,.09,2.5,0,wood);vB('vWood',sx,Y1+.92,lz-1.22,1.55,.09,.09,0,wood);}
 // BROAD COVERED COLUMNED WEIGHING PORCH on the yard side (-z: z = RZ .. RZ-2.95)
 {const PD=2.95,pz=RZ-PD/2,PW=15.0;
  for(let i=0;i<6;i++){const x=BX-PW/2+i*PW/5;
   vB('vStone',x,Y0,RZ-PD+.28,.62,.52,.62,0,orQuoin);
   vPst('vPost',x,Y0+.52,RZ-PD+.28,.17,3.05,wood);
   vB('vWood',x,Y0+3.52,RZ-PD+.28,.54,.22,.54,0,or);
   for(const s of[-1,1])if((i>0||s>0)&&(i<5||s<0))vBeam([x,Y0+2.85,RZ-PD+.28],[x+s*.55,Y0+3.52,RZ-PD+.28],.1,wood);}
  vB('vWood',BX,Y0+3.55,RZ-PD+.28,PW+.5,.24,.28,0,wood);
  // ry = Math.PI -> HIGH at +z (against house wall RZ, y = Y0+3.55+.75 = Y0+4.30), LOW at -z (yard eave RZ-PD)
  vnShedRoof(BX,Y0+3.55,pz,PW+.4,PD,.75,Math.PI,'vCopperB',cu,.45,.14);
  // hanging steelyard check-beam, tally table, strongbox & camel resin sacks under the weighing porch
  const sx=BX-3.0,sz=RZ-1.45;
  vBeam([sx,Y0+3.55,sz],[sx,Y0+2.35,sz],.035,iron,'vIron');
  vB('vIron',sx,Y0+2.3,sz,1.85,.07,.07,0,iron);
  for(const s of[-1,1]){vPst('vRope',sx+s*.82,Y0+1.25,sz,.02,1.05,vC(0xb8a480));vPst('vPost',sx+s*.82,Y0+1.2,sz,.34,.05,wdMid);}
  kput('vSack',[sx-.82,Y0+1.42,sz],null,[.34,.26,.30],vC(0xc8b48c));
  vB('vIron',sx+.82,Y0+1.26,sz,.18,.22,.18,0,iron);
  vB('vWood',BX+.5,Y0,RZ-1.35,2.1,.85,.85,0,wood);
  vB('vIron',BX+4.6,Y0,RZ-1.2,1.25,.75,.8,0,iron);
  vnSacks(BX+6.2,Y0,RZ-1.55,6);vnCrate(BX-6.1,Y0,RZ-1.45,.88,.15,wdMid);
  vnLamp(BX-3.2,Y0+3.1,RZ,Math.PI);vnLamp(BX+3.0,Y0+3.1,RZ,Math.PI);}
 // FRONT COUNTING LOGGIA on +z (z = FZ .. FZ+2.25) so street/green frontage is equally articulated
 {const PD2=2.25,pz2=FZ+PD2/2,PW2=9.6,px2=BX-2.4;
  for(let i=0;i<4;i++){const x=px2-PW2/2+i*PW2/3;
   vB('vStone',x,Y0,FZ+PD2-.24,.56,.48,.56,0,orQuoin);
   vPst('vPost',x,Y0+.48,FZ+PD2-.24,.16,2.95,wood);vB('vWood',x,Y0+3.4,FZ+PD2-.24,.48,.2,.48,0,or);}
  vB('vWood',px2,Y0+3.42,FZ+PD2-.24,PW2+.4,.22,.24,0,wood);
  vnShedRoof(px2,Y0+3.42,pz2,PW2+.3,PD2,.62,0,'vCopperB',cu,.4,.13);
  vB('vWood',px2+2.6,Y0,FZ+1.1,1.7,.82,.75,0,wood);vnSacks(BX+4.4,Y0,FZ+1.15,4);
  vnLamp(px2-1.6,Y0+3.05,FZ,0);vnLamp(px2+1.6,Y0+3.05,FZ,0);
  vnBannerPole(BX+W/2-.3,Y0,FZ+1.4,0,6.2,or);}}

// ---------------------------------------------------------------- hamlet village shrine (folded from extra/75-vern-hamlet-extra.js)
function buildVernHamletShrine(G,o){reseed(8211+(o.v|0));const st=vC(vPick(VPAL.stone)),stD=vC(vPick(VPAL.stoneDark)),wood=vC(vPick(VPAL.woodMid)),trim=vC(vPick(VPAL.trim)),
  pl=vC(0xf1ece0),cu=vC(0xffffff),or=vC(vPick(VPAL.orange)),iron=vC(0x2e2a26),gold=vC(0xc9a24a);
 const W=5.4,D=6.6,P0=.35,P1=.35,PY=P0+P1,H=3.1,FZ=D/2;
 vnReg('Village shrine',0,0,5.2,8,{type:['religious','civic']});
 vB('vStone',0,0,0,W+2.2,P0,D+2.4,0,stD);vB('vStone',0,P0,0,W+1.1,P1,D+1.2,0,st);
 vnStairs(0,0,FZ+1.25,0,2.2,PY,3,'vStone',stD);
 vB('vPlaster',0,PY,0,W,H,D,0,pl);const top=vnCornice('vStone',0,PY+H,0,W,D,0,or,2);
 vnPyrRoof('vPyrCu',0,top,0,W,D,2.4,0,cu,.35);vPst('vFinial',0,top+2.3,0,.12,1.3,gold);vBall('vFinial',0,top+3.7,0,.26,gold);
 for(const s of[-1,1])vB('vStone',s*(W/2+.08),PY,0,.32,H,D+.1,0,st);
 vnDoor(-.9,PY,FZ,0,1.2,2.3,'vWood',wood,trim,false);
 vB('vStone',1.35,PY+.9,FZ+.12,1.1,1.3,.3,0,stD);vB('vPlaster',1.35,PY+1.0,FZ+.2,.8,.95,.12,0,IZ_ROOMC);vBall('vFinial',1.35,PY+1.12,FZ+.24,.12,gold);
 vnLamp(1.35,PY+2.35,FZ+.14,0);vB('vStone',-.2,PY+2.6,FZ+.06,3.2,.28,.12,0,or);
 for(const s of[-1,1])vnWin(s*(W/2),PY+1.6,-.4,s*Math.PI/2,.7,1.0,'lit','vStone',st,false);
 for(const s of[-1,1])vnLampPost(s*2.1,0,FZ+2.4,2.6);
 {const bx=-W/2-1.7,bz=1.2;for(const s of[-1,1])vPst('vPost',bx+s*.7,0,bz,.08,2.6,wood);vB('vWood',bx,2.6,bz,1.7,.16,.22,0,wood);
  vBall('vFinial',bx,2.15,bz,.32,vC(0x8a6a2a),1.3);vB('vIron',bx,2.4,bz,.05,.25,.05,0,iron);}
 vB('vStone',W/2+1.4,0,1.2,.45,.42,1.8,0,stD);vB('vWood',W/2+1.4,.42,1.2,.55,.07,1.9,0,wood);
 vnPlanter(-1.9,PY,-FZ-.7,1.2,.6,0,stD);vnPlanter(1.9,PY,-FZ-.7,1.2,.6,0,stD);}

VERN.def({key:'vern_school',name:'School',family:'civic',tags:VTAG_CIV,w:34,d:30,h:15,build:buildVernSchool});
VERN.def({key:'vern_hospital',name:'Hospital',family:'civic',tags:VTAG_CIV,w:38,d:28,h:16,build:buildVernHospital});
VERN.def({key:'vern_barracks',name:'Barracks and drill yard',family:'civic',tags:{type:['civic','military'],wealth:'civic',lit:true},w:48,d:38,h:14,build:buildVernBarracks});
VERN.def({key:'vern_alchemist',name:'Alchemist\'s compound',family:'civic',tags:{type:['civic','industry'],wealth:'civic',lit:true},w:32,d:28,h:19,build:buildVernAlchemist});
VERN.def({key:'vern_merchant_tower',name:'Merchant wind-catcher tower',family:'civic',tags:{type:['civic','single-family dwelling'],wealth:'rich',lit:true,role:'merchant-tower',job:'trading'},w:12,d:12,h:27,build:buildVernMerchantTower});
VERN.def({key:'vern_shrine',name:'Domed shrine',family:'civic',tags:{type:['religious','civic'],wealth:'civic',lit:true,role:'shrine',job:'worship'},w:16,d:20,h:18,build:buildVernTownShrine});
VERN.def({key:'vern_shrine_small',name:'Village domed shrine',family:'civic',tags:{type:['religious','civic'],wealth:'civic',lit:true,role:'shrine',job:'worship'},w:9,d:12,h:10,build:buildVernShrineSmall});
if(!VERN.defs.vern_shrine)VERN.def({key:'vern_shrine',name:'Village shrine',family:'civic',tags:{type:['religious','civic'],wealth:'civic',lit:true},w:9,d:12,h:8,build:buildVernHamletShrine});
VERN.def({key:'vern_factor_house',name:'Factor\'s house and weigh porch',family:'civic',tags:{type:['civic','single-family dwelling','market/shop'],wealth:'rich',lit:true,role:'factor',job:'trading'},w:20,d:16,h:13,build:buildVernFactorHouse});

// ================================================================= DALAB — the 12 Voth census trades & Court of Return (PLAN-REVAMP.md D-R9) [G data]
// Closes every remaining gap in DALAB_TRADES (77-dalab-trades.js) in the revamp's three-register language:
//   dalab_bakehouse, dalab_butcher, dalab_brewhouse, dalab_tannery, dalab_boatyard, dalab_guildhall,
//   dalab_funerary_court (the Court of Return), dalab_fishdock, dalab_minehead, dalab_quarry, dalab_dairy, dalab_fowl_yard.

// 1. BAKE HOUSE (bakers): round earth knead-house + twin beehive clay bread-ovens under slatted sun-pergola
function buildDalabBakehouse(G,o){reseed(46601+((o&&o.v)|0));const W=18,D=15;
 const earth=dCol(DPAL.earth),earthD=dCol(DPAL.earthDark),st=dCol(DPAL.stone),wood=dCol(DPAL.wood),crm=dCol(DPAL.glazeCream);
 vnReg('Bake house',0,0,11,7,{type:['market/shop','industry']});
 vnPaving(0,.02,1.5,15,11,0,st,22);
 /* round rammed-earth kneading & shop drum (-x) with simplified folk shop sign */
 dnRoundHouse(-4.4,0,-2.0,3.8,2.9,{roof:'thatch',rise:3.6,door:.35,doorW:1.1,doorH:2.05,win:[-1.2,2.2],hearth:true,band:'paint',wood});
 dnFolkSign(-2.4,2.2,1.5,.35,2.1,.36,46601);
 /* twin beehive clay ovens (+x) on stone hearth plinth with glowing fire mouths & chimneys */
 vB('vStone',4.6,0,-1.8,6.6,.55,5.2,0,st);
 for(const dz of[-1.3,1.3]){
  kput('dEarthDome',[4.6,.52,-1.8+dz],null,[1.95,1.9,1.95],earthD);
  dnHearth(3.0,.68,-1.8+dz,-Math.PI/2,.68,.58);
  vnChimney(4.8,2.2,-1.8+dz,1.2,.14,true);}
 /* slatted sun-pergola over the front bread-cooling tables & glazed flour ollas (#12) */
 for(const sx of[-1.2,5.6])for(const sz of[2.2,5.4])vPst('vPost',sx,0,sz,.075,2.4,wood);
 for(const sx of[-1.2,5.6])vB('vWood',sx,2.28,3.8,.14,.12,3.5,0,wood);   /* plates on the post heads carry the slats */
 for(let i=-3;i<=3;i++)vB('vWood',2.2,2.4,3.8+i*.26,7.4,.05,.09,0,wood);
 for(const lx of[-2.1,2.1])for(const lz of[-.42,.42])vPst('vPost',2.2+lx,0,3.8+lz,.05,.82,wood);   /* cooling-table legs */
 vB('vWood',2.2,.82,3.8,4.6,.1,1.1,0,wood);
 for(const lx of[-1.6,-.8,0,.8,1.6])vBall('dEarth',2.2+lx,.98,3.8,.18,vC(0xc8964c),.12);
 for(let j=0;j<3;j++)dnDrum('dGlazeDrum',-7.8,0,2.2+j*1.1,.32,.68,crm);
 dnWoodpile(7.2,0,3.4,Math.PI/2,1.8);}

// 2. LIZARD-BUTCHER'S SHOP & SLAUGHTER YARD (butchers)
function buildDalabButcher(G,o){reseed(46611+((o&&o.v)|0));const W=18,D=16;
 const earth=dCol(DPAL.earth),st=dCol(DPAL.stone),wood=dCol(DPAL.wood),hideC=dCol(DPAL.hide),crm=dCol(DPAL.glazeCream),teal=dCol(DPAL.glazeTeal);
 vnReg("Butcher's shop and yard",0,0,11,6.5,{type:['market/shop','industry']});
 dnEarthWall(0,0,0,W,D,0,2.1,3.8,{c:earth,t:.75});
 vnPaving(0,.02,0,W-2.4,D-2.4,0,st,24);
 /* front shop hall (-x, +z) with glazed stoneware counter & folk sign */
 vB('dEarth',-4.2,0,2.6,7.2,3.0,5.2,0,earth);
 vnHipRoof('vHipS',-4.2,3.0,2.6,7.2,5.2,1.9,0,dCol(DPAL.shingle),.8);
 vnDoor(-4.2,0,5.2,0,1.15,2.05,'vWood',wood,vC(0x4a3828),true);
 vB('dGlazeBox',-2.2,0,5.5,2.2,.92,.62,0,crm);
 dnFolkSign(-4.2,2.35,5.24,0,2.4,.36,46611);
 /* rear dressing canopy (+x, -z): washable glazed cream cutting block under stretched cultured-hide shade + hanging smoked cuts */
 vB('dGlazeBox',3.8,0,-2.6,4.2,.88,1.8,0,crm);vB('dGlazeBox',3.8,0,-2.6,4.3,.22,1.9,0,teal);
 for(const dx of[-2.6,2.6])for(const dz of[-1.8,1.8])vPst('vPostB',3.8+dx,0,-2.6+dz,.09,2.65,wood);
 kput('dHideBox',[3.8,2.7,-2.6],vQ(0,.06,0),[5.6,.06,4.0],hideC);
 vBeam([1.6,2.3,-2.6],[6.0,2.3,-2.6],.07,wood,'vWood');for(const hx of[1.8,5.8])vPst('vRope',hx,2.3,-2.6,.015,.34,vC(0xa89878));   /* the smoking rail lashed up to the hide shade */
 for(let k=0;k<4;k++)vBall('dHideBall',2.3+k*1.0,1.75,-2.6,.22,vC(0x8e4230),.48);
 /* holding pen with one fat lizard (-x, -z) */
 vnFence(-4.4,0,-4.2,6.2,4.6,0,wood,2.2,1.0);}

// 3. BREWHOUSE (brewers): earth mash hall, 4 glazed fermentation tuns & copper mash kettle
function buildDalabBrewhouse(G,o){reseed(46621+((o&&o.v)|0));const W=22,D=16,H=4.0;
 const earth=dCol(DPAL.earth),st=dCol(DPAL.stone),wood=dCol(DPAL.wood),sh=dCol(DPAL.shingle),teal=dCol(DPAL.glazeTeal);
 vnReg('Brewhouse',0,0,13,H+4,{type:['industry','market/shop']});
 vB('vStone',0,0,0,W+.8,.35,D+.8,0,st);
 /* malting & mash hall (-z half) with copper kettle chimney */
 kput('dEarthBat',[0,.38,-2.8],null,[W-1.6,H,8.8],earth);
 vnGableRoof(0,.38+H,-2.8,W-1.4,9.0,2.5,0,'vGableS',sh,1.1,'vGableW',wood,.32);
 vnDoor(-2.5,.38,1.6,0,1.5,2.2,'vWood',wood,vC(0x4a3828),true);
 dnFolkSign(-2.5,2.85,1.64,0,3.0,.38,46621);
 dnHearth(5.2,.55,1.62,0,.9,.75);
 kput('dConeCu',[5.2,.38+H+1.8,-2.8],null,[1.5,1.3,1.5],null);vPst('vPipeC',5.2,.38+H+2.9,-2.8,.22,1.3,null);
 /* open-slatted fermentation porch (+z half): 4 ribbed glazed stoneware beer tuns & coopered casks */
 for(let i=-2;i<=2;i++)vPst('vPostB',i*4.6,.38,6.6,.12,3.1,wood);
 for(let s=-3;s<=3;s++)vB('vWood',0,3.45,4.2+s*.42,W-2,.06,.1,0,wood);
 for(let k=0;k<4;k++)dnBiogelTun(-6.6+k*4.4,.38,4.4,.92,1.75,{glaze:teal,glow:false,flueH:.8});
 for(let b=0;b<4;b++)vnBarrel(-8.2+b*1.1,.38,6.8,.42,.95,wood);
 vnSacks(7.5,.38,6.4,5);}

// 4. TANNERY PIT SHED (tanners): 6 sunken stone lime/bark pits, stretched lizard/cultured hides & scraping shed
function buildDalabTannery(G,o){reseed(46631+((o&&o.v)|0));const W=22,D=18;
 const earth=dCol(DPAL.earth),st=dCol(DPAL.stone),wood=dCol(DPAL.wood),grey=dCol(DPAL.woodGrey),hideC=dCol(DPAL.hide);
 vnReg('Tannery pit shed',0,0,13,6,{type:['industry']});
 dnEarthWall(0,0,0,W,D,0,2.0,4.0,{c:earth,t:.8});
 vnPaving(0,.02,0,W-2.4,D-2.4,0,st,32);
 /* 6 sunken stone-kerbed tanning & mordant pits in two rows */
 const liq=[0x4e3622,0x64482a,0x3a4c42,0x583e26,0x725838,0x3e3226];
 for(let r=0;r<2;r++)for(let c=0;c<3;c++){
  const px=-5.6+c*5.6,pz=1.2+r*3.8;
  vB('vStone',px,0,pz,3.8,.44,2.6,0,st);
  vB('vPanelB',px,.34,pz,3.2,.08,2.0,0,vC(liq[r*3+c]));}
 /* open-sided fleshing & bark-mill shed (-z) */
 for(let i=-2;i<=2;i++)for(const sz of[-7.2,-3.2])vPst('vPostB',i*4.2,0,sz,.12,3.0,wood);
 vnGableRoof(0,3.0,-5.2,18,4.8,1.9,0,'vGableT',dCol(DPAL.thatch),1.0,'vGableW',grey,.28);
 /* stretched lizard & cultured hide drying frames (+x & -x) */
 for(let f=0;f<3;f++){
  const fx=-6.2+f*6.2,fz=-5.2;
  for(const sx of[-1.1,1.1])vPst('vPost',fx+sx,0,fz,.06,2.2,grey);
  vB('vWood',fx,2.1,fz,2.3,.07,.07,0,grey);
  kput('dHideBox',[fx,1.15,fz],null,[1.95,1.65,.04],f===1?vC(0x6e8844):hideC);}}

// 5. RIVER BOATYARD (shipwrights and boatbuilders)
function buildDalabBoatyard(G,o){reseed(46641+((o&&o.v)|0));const W=18,D=24,H=4.4;
 const earth=dCol(DPAL.earth),st=dCol(DPAL.stone),wood=dCol(DPAL.wood),grey=dCol(DPAL.woodGrey),th=dCol(DPAL.thatch);
 vnReg('River boatyard',0,0,14,H+3.2,{type:['industry']});
 vB('vStone',0,0,-3,W,0.3,16,0,st);
 /* open-fronted timber-and-earth boat shed (-z) */
 for(const s of[-1,1])vB('dEarthE',s*(W/2-.5),.28,-4,.9,H,14,0,earth);
 vB('dEarthE',0,.28,-10.6,W-1,.9*H,.9,0,earth);
 for(let i=-2;i<=2;i++)vPst('vPostB',i*3.8,.28,3.0,.16,H+.1,wood);
 vnGableRoof(0,.28+H,-4,W+.6,15,2.5,0,'vGableT',th,1.1,'vGableW',wood,.34);
 /* greased launch skids sloping out +z + flat-bottomed river barge hull in curved oak ribs */
 for(const bx of[-2.4,2.4])vB('vWood',bx,.08,5.2,.24,.22,13.5,0,grey);
 for(let r=0;r<8;r++)kput('vPost',[2.8,.26,-1+r*1.8],qEuler(0,0,Math.PI/2),[.09,5.6,.09],grey);   /* vPost is base-anchored: x=2.8 centres the roller across both skids */
 for(const kz of[-8.2,-5.2,-2.2])vB('vWood',0,.3,kz,.5,.38,.42,0,grey);   /* keel blocks under the hull */
 vB('vWood',0,.68,-3.5,.28,.32,12.2,0,wood);
 for(let k=0;k<9;k++){
  const u=k/8,z=-8.8+u*10.6,bm=1.9*Math.sin(Math.PI*(.14+.72*u));
  vB('vWood',0,.86,z,bm*2,.14,.14,0,wood);
  for(const s of[-1,1])kput('vWood',[s*bm,.86+.55,z],qEuler(0,0,-s*.34),[.12,1.25,.14],wood);}
 /* steam-bending box, hearth & pitch cauldron */
 vB('dEarth',-6.2,.28,5.6,1.6,.85,1.4,0,earth);dnHearth(-6.2,.38,6.32,0,.58,.48);
 vB('vWood',-6.2,1.18,7.4,.5,.42,4.2,0,wood);
 vPst('vClayPot',6.2,0,5.8,.34,.68,vC(0x24201c));}

// 6. TRADERS' & CARAVANEERS' GUILD HALL (guild officers and clerks)
function buildDalabGuildhall(G,o){reseed(46651+((o&&o.v)|0));const W=22,D=14,H1=4.0,H2=3.2,Y0=.85;
 const cyc=dCol(DPAL.cyclopean),st=dCol(DPAL.stone),tr=dCol(DPAL.trim),wood=dCol(DPAL.wood),sh=dCol(DPAL.shingle);
 vnReg("Traders' guild hall",0,0,14,Y0+H1+H2+5,{type:['civic','market/shop']});
 vB('vStone',0,0,0,W+2.4,Y0-.03,D+2.4,0,cyc);
 vnStairs(0,0,D/2+1.8,0,4.2,Y0,4,'vStone',st);
 vB('vStone',0,Y0,0,W,H1,D,0,st);
 dnReliefBand(0,Y0+.3,D/2,0,W-2,.75,st);
 vB('vStone',0,Y0+H1,0,W+.4,.32,D+.4,0,tr);
 vB('vWood',0,Y0+H1+.32,0,W-1.2,H2,D-1.2,0,wood);
 dnMuralBand(0,Y0+H1+H2-1.15,(D-1.2)/2+.02,0,W-3.6,.95,1);
 const cy=dnCornice(0,Y0+H1+.32+H2,0,W-1.2,D-1.2,0,st,2);
 vnHipRoof('dHipTile',0,cy,0,W-1.4,D-1.4,2.4,0,null,1.0);
 dnAntefixRow(0,cy+.06,(D-1.4)/2+.95,0,W-.6,1.5,false);
 dnEyeStandard(0,cy+2.2,0,0,.64,1.0);
 /* Seuthopolis-style 6-column Thracian Doric prostas colonnade & pedimented central bay along +z */
 for(let i=-3;i<=3;i++)dnThracianCol(i*2.9,Y0,D/2+2.1,.22,3.1,tr,false);
 vB('vStone',0,Y0+3.1,D/2+1.1,W-1,.32,2.4,0,tr);
 dnThracianPediment(0,Y0+3.42,D/2+1.95,5.8,1.05,.72,0,st,tr,{device:'pelta'});
 for(const sx of[-6.2,6.2])dnPeltaShield(sx,Y0+3.26,D/2+2.32,0,.52,sx<0);
 vnDoor(0,Y0,D/2,0,1.75,2.75,'vStone',tr,wood,false);
 dnFolkSign(0,Y0+2.85,D/2+.08,0,3.6,.38,46651);
 for(const dx of[-7.2,-4.2,4.2,7.2]){
  vnWin(dx,Y0+1.35,D/2,0,1.0,1.25,'glass','vStone',tr,true);
  vnWin(dx*.92,Y0+H1+1.0,(D-1.2)/2,0,.95,1.15,'glass','vWood',wood,true);}
 for(const s of[-1,1])dnBannerPole(s*(W/2+.6),0,D/2+2.6,0,6.2,dCol(s<0?DPAL.turq:DPAL.gold));}

// 7. COURT OF RETURN (priests and undertakers — PLAN-REVAMP.md line 191: funerary biocompost grove court)
function buildDalabFuneraryCourt(G,o){reseed(46661+((o&&o.v)|0));const CW=30,CD=28;
 const sc=dCol(DPAL.sacred),cyc=dCol(DPAL.cyclopean),tr=dCol(DPAL.trim),teal=dCol(DPAL.glazeTeal),tf=dCol(DPAL.turf);
 vnReg('Court of Return (funerary grove)',0,0,18,11,{type:['religious','civic']});
 vnReg('Court of Return wall',0,0,18.5,3.6,{part:'wall',type:['religious']});
 /* sacred terracotta & cyclopean enclosure with Gate of Return + red priest fret band */
 dnEarthWall(0,0,0,CW,CD,0,3.2,4.2,{item:'vStone',capItem:'vStone',c:sc,capC:tr,stoneGate:true,t:.95});
 dnGate(0,0,CD/2+.3,0,2.8,3.8,sc,tr);
 dnRelicLetters(0,3.95,CD/2+.42,0,4.2,.46,46661);
 vnPaving(0,.02,0,CW-3.2,CD-3.2,0,cyc.clone().multiplyScalar(.92),60);
 dnChecker(0,.03,2.5,4.4,16,0);
 /* central Kazanlak / Starosel / Sveshtari Thracian Tumulus Tholos of Return (-z):
    crepis-ringed green turf tumulus over a stone tholos chamber, approached via a stone dromos corridor
    flanked by Sveshtari four-armed Giant Telamon piers under a polychrome Doric pediment & bronze akroteria */
 {const cz=-CD/2+6.2,cr=5.4,ch=3.2,dromosZ=cz+cr+1.35;
  dnDrum('dStoneDrumB',0,0,cz,cr,ch,sc);
  dnDrum('dGlazeDrum',0,.45,cz,cr+.05,.62,teal);
  dnTumulusCrepis(0,0,cz,cr+.38,1.35,0,4.4,cyc,tr);
  kput('dTurfDome',[0,ch-.45,cz],null,[cr*1.04,cr*.72,cr*1.04],tf);
  dnDrum('dStoneDrum',0,ch+cr*.66,cz,.95,.55,tr);
  dnEyeStandard(0,ch+cr*.66+.52,cz,0,.62,.9);
  /* stone-walled dromos approach corridor + Sveshtari Telamon portal + Thracian Doric pediment */
  for(const sx of[-1,1])vB('vStone',sx*1.85,0,cz+cr+.55,.68,3.25,2.35,0,cyc);
  vB('vStone',0,3.05,cz+cr+.55,4.35,.32,2.35,0,tr);
  for(const sx of[-1,1])dnTelamonPier(sx*1.95,0,dromosZ+.22,0,3.25,cyc,tr);
  dnThracianPediment(0,3.25,dromosZ+.18,4.8,1.08,.75,0,sc,tr,{device:'eye',tympC:sc});
  dnRelicLetters(0,2.72,dromosZ+.12,0,2.9,.38,46661+3);
  vnDoor(0,0,cz+cr,0,1.9,2.65,'vStone',cyc,dCol(DPAL.wood),false);
  dnAltar(0,0,dromosZ+3.1,0,sc);}
 /* 4 terraced biocompost grove basins (+x & -x) returning bodies to pleached pillar-fig trees & bioluminescent flora (#1, #2) */
 for(const sx of[-1,1])for(const bz of[-2.2,5.8]){
  const bx=sx*8.6,hm=dCol(DPAL.humus);
  vB('vStone',bx,0,bz,6.8,.58,5.4,0,cyc);
  vB('dGlazeBox',bx,.52,bz,6.9,.14,5.5,0,teal);
  vB('dEarth',bx,.54,bz,6.0,.18,4.6,0,hm);
  dnLatticeCanopy(bx,.68,bz,0,4.8,2.95);
  for(const [dx,dz] of[[-1.8,-1.2],[1.8,-1.2],[-1.6,1.2],[1.6,1.2],[0,0]]){
   dnBioPlant(bx+dx,.72,bz+dz,.95);}
 }
 for(const s of[-1,1])dnGodPost(s*3.6,0,CD/2+1.5,3.8);}

// 8. RIVER FISHING DOCK & DRYING RACKS (fishers)
function buildDalabFishdock(G,o){reseed(46671+((o&&o.v)|0));const W=16,D=22;
 const earth=dCol(DPAL.earth),earthD=dCol(DPAL.earthDark),st=dCol(DPAL.stone),wood=dCol(DPAL.wood),grey=dCol(DPAL.woodGrey);
 vnReg('River fishing dock',0,0,13,5,{type:['industry','farm']});
 vB('vStone',0,0,-4.5,W,.32,11,0,st);
 /* timber pile-jetty projecting +z over river bank + reed fish-creels & mooring rings */
 for(let k=0;k<5;k++){
  const z=1.5+k*2.3;
  for(const sx of[-2.6,2.6])vPst('vPostB',sx,-1.6,z,.16,2.05,grey);
  vB('vWood',0,.24,z,5.8,.18,.24,0,grey);}
 vB('vWood',0,.42,6.1,5.4,.14,10.2,0,wood);
 for(const s of[-1,1])vPst('vPostB',s*2.4,.56,10.4,.18,.75,wood);
 /* two A-frame split-fish drying racks (-x) + beehive clay smoker & slatted gutting shade (+x) */
 for(let r=0;r<2;r++){
  const rz=-6.8+r*3.4,rx=-3.6;
  for(let k=0;k<3;k++){const x=rx-3.0+k*3.0;vBeam([x,.32,rz-.75],[x,2.45,rz],.06,grey,'vWood');vBeam([x,.32,rz+.75],[x,2.45,rz],.06,grey,'vWood');}   /* vWood: beam() centres its item, a base-anchored vPost rode 1 m high */
  vBeam([rx-3.2,2.45,rz],[rx+3.2,2.45,rz],.055,wood,'vWood');
  for(let c=0;c<9;c++){vB('vWood',rx-2.8+c*.7,1.35,rz,.16,.52,.04,0,vC(c%2?0xb8aea0:0x927454));vPst('vRope',rx-2.8+c*.7,1.85,rz,.012,.6,vC(0xa89878));}}   /* split fish tied to the ridge pole */
 kput('dEarthDome',[5.0,.32,-6.6],null,[1.9,2.1,1.9],earthD);dnHearth(5.0,.48,-4.75,0,.68,.58);vnChimney(5.0,2.2,-6.6,1.0,.14,true);
 for(const dx of[-1.6,1.6])for(const dz of[-1.0,1.0])vPst('vPost',4.8+dx,.32,-1.6+dz,.065,2.2,wood);
 for(const dx of[-1.6,1.6])vB('vWood',4.8+dx,2.4,-1.6,.12,.12,2.2,0,wood);   /* plates on the post heads carry the slats */
 for(let i=-2;i<=2;i++)vB('vWood',4.8,2.52,-1.6+i*.34,3.6,.05,.08,0,wood);
 for(const lx of[-1.15,1.15])for(const lz of[-.36,.36])vPst('vPost',4.8+lx,.32,-1.6+lz,.05,.78,wood);   /* gutting-table legs */
 vB('vWood',4.8,1.1,-1.6,2.6,.1,.95,0,wood);}

// 9. MINE HEAD & ORE WINDLASS (miners)
function buildDalabMinehead(G,o){reseed(46681+((o&&o.v)|0));const W=22,D=20;
 const earth=dCol(DPAL.earth),cyc=dCol(DPAL.cyclopean),st=dCol(DPAL.stone),wood=dCol(DPAL.wood),grey=dCol(DPAL.woodGrey),oreG=vC(0x367a64);
 vnReg('Mine head and ore yard',0,0,13,8,{type:['industry']});
 vB('dEarth',0,-.05,0,W,.22,D,0,dCol(DPAL.earthDark));
 vnPaving(0,.02,2,18,12,0,st,24);
 /* battered earth-and-rock hillside bank (-z) pierced by a heavy cyclopean timbered adit portal */
 kput('dEarthBat',[0,0,-5.8],null,[18,4.6,7.2],earth);
 vB('dTurf',0,4.5,-5.8,16,.45,6.2,0,dCol(DPAL.turf));
 vB('vStone',-3.6,0,-2.1,4.6,3.8,1.6,0,cyc);
 vnDoor(-3.6,.05,-1.28,0,2.2,2.75,'vWood',wood,grey,false);
 for(const sx of[-1.3,1.3])vPst('vPostB',-3.6+sx,0,-1.2,.18,3.1,wood);
 vB('vWood',-3.6,3.0,-1.2,3.2,.32,.42,0,wood);
 /* timber shaft collar & Giant-turned windlass headframe (+x, -z) */
 vB('vStone',4.6,0,-1.8,4.2,.68,4.2,0,cyc);vB('vDarkB',4.6,.62,-1.8,2.8,.1,2.8,0);
 for(const sx of[-1.6,1.6])for(const sz of[-1.6,1.6])dnBeamB([4.6+sx,.65,-1.8+sz],[4.6+sx*.35,5.8,-1.8+sz*.35],.16,wood,'vPost');
 dnDrum('dWoodDrum',4.6,2.1,-1.8,.42,2.8,wood); /* horizontal windlass barrel via vertical capstan beside shaft */
 /* 3 stone-walled malachite/copper & iron ore sorting bins (+z) + timber ore sledge */
 for(let b=0;b<3;b++){
  const bx=-6.0+b*6.0,bz=5.6;
  vB('vStone',bx,0,bz,4.4,1.05,3.2,0,st);
  for(let r=0;r<5;r++)kput('vRock',[bx+rr(-1.4,1.4),.65+rr(0,.45),bz+rr(-.9,.9)],qEuler(rng(),rng(),0),[.52,.38,.48],b===1?vC(0x6e4a32):oreG);}}

// 10. CYCLOPAEAN STONE QUARRY & MASONS' SHED (quarrymen and masons)
function buildDalabQuarry(G,o){reseed(46691+((o&&o.v)|0));const W=26,D=22;
 const cyc=dCol(DPAL.cyclopean),st=dCol(DPAL.stone),wood=dCol(DPAL.wood),grey=dCol(DPAL.woodGrey);
 vnReg('Stone quarry and masons\' shed',0,0,15,7.5,{type:['industry']});
 vnPaving(0,.02,3,20,12,0,st.clone().multiplyScalar(.9),28);
 /* 3 stepped polygonal andesite quarry benches (-z) with wood-wedged split slots */
 for(let step=0;step<3;step++){
  const bw=22-step*3.2,bh=1.75,bz=-6.8+step*2.2,by=step*1.65;
  vB('vStone',0,by,bz,bw,bh,3.2,0,step%2?cyc:st);
  for(let w=0;w<4;w++)vB('vWood',-6+w*4,by+bh-.12,bz+1.45,.18,.26,.22,0,wood);}
 /* greased roller ramp down to dressing yard + half-carved stepped-fret monoliths */
 for(const dx of[-1.4,1.4])kput('vWood',[dx,.95,-.4],vQ(0,.28,0),[.28,.24,6.8],grey);
 vB('vStone',0,1.35,.2,2.4,1.6,3.2,0,cyc);
 /* open masons' carving shed (+x, +z) with half-finished steles & relief blocks */
 {const mx=6.8,mz=5.2;
  for(const sx of[-3.4,3.4])for(const sz of[-2.2,2.2])vPst('vPostB',mx+sx,0,mz+sz,.12,2.8,wood);
  vnShedRoof(mx,2.75,mz,7.4,5.0,.5,0,'vThatchB',dCol(DPAL.thatch),.35,.2);
  vB('vStone',mx-1.4,0,mz,1.1,.85,2.4,0,cyc);dnReliefBand(mx-1.4,.9,mz,Math.PI/2,2.0,.2,cyc);
  dnStele(mx+1.8,0,mz,.2,2.2,cyc,false);}}

// 11. EARTH SPRING-HOUSE DAIRY (dairymen)
function buildDalabDairy(G,o){reseed(46701+((o&&o.v)|0));const W=18,D=16;
 const earth=dCol(DPAL.earth),st=dCol(DPAL.stone),wood=dCol(DPAL.wood),crm=dCol(DPAL.glazeCream),teal=dCol(DPAL.glazeTeal);
 vnReg('Spring-house dairy',0,0,11,6.5,{type:['farm','industry']});
 /* thick-walled cool turfed earth spring-drum (-x) over stone cold-water trough */
 vB('vStone',-3.6,0,-1.6,8.4,.48,8.4,0,st);
 dnDrum('dEarthDrumB',-3.6,.44,-1.6,3.8,2.9,earth);
 dnDrum('dGlazeDrum',-3.6,.68,-1.6,3.85,.58,crm);
 kput('dTurfDome',[-3.6,3.2,-1.6],null,[4.1,2.2,4.1],dCol(DPAL.turf));
 vnDoor(-3.6,.44,2.2,0,1.1,2.05,'vStone',st,wood,false);
 dnFolkSign(-3.6,2.65,2.25,0,2.0,.34,46701);
 /* slatted cheese-ripening & butter-churn porch (+x) with glazed cream churns & screw press */
 for(const sx of[1.8,6.8])for(const sz of[-4.2,2.4])vPst('vPostB',sx,0,sz,.1,2.55,wood);
 for(const sx of[1.8,6.8])vB('vWood',sx,2.43,-.9,.14,.12,6.9,0,wood);   /* plates on the post heads carry the slats */
 for(let i=-4;i<=4;i++)vB('vWood',4.3,2.55,-.9+i*.78,5.6,.06,.12,0,wood);
 for(const lx of[-1.6,1.6])for(const lz of[-.48,.48])vPst('vPost',4.3+lx,0,-1.8+lz,.05,.82,wood);   /* ripening-table legs */
 vB('vWood',4.3,.82,-1.8,3.6,.12,1.2,0,wood);
 for(let c=0;c<4;c++)vBall('dEarth',3.0+c*.85,1.08,-1.8,.22,vC(0xe6d496),.45); /* aging cheese wheels */
 for(let j=0;j<3;j++)dnDrum('dGlazeDrum',2.6+j*1.2,0,1.6,.36,.82,j===1?teal:crm);
 /* fenced milking & fodder paddock (+z) */
 vnFence(0,0,5.2,15,4.2,0,wood,2.5,.95);}

// 12. SWINE STY & POND-DUCK COOP YARD (swineherds and duck keepers)
function buildDalabFowlYard(G,o){reseed(46711+((o&&o.v)|0));const W=20,D=18;
 const earth=dCol(DPAL.earth),earthD=dCol(DPAL.earthDark),st=dCol(DPAL.stone),wood=dCol(DPAL.wood),th=dCol(DPAL.thatch);
 vnReg('Swine sty and duck pond yard',0,0,12,6,{type:['farm']});
 dnEarthWall(0,0,0,W,D,0,1.45,3.6,{c:earth,t:.65});
 /* keeper's round earth hut (-x, -z) */
 dnRoundHouse(-5.4,0,-4.4,2.8,2.4,{roof:'thatch',rise:2.6,door:.5,doorW:.95,doorH:1.95,win:[-1.4],band:'paint',wood});
 /* stone-rimmed lowland duck pond (+x, -z) + two raised woven-reed duck coops on stilts with plank ramps */
 vB('vStone',4.4,0,-3.2,7.6,.38,6.2,0,st);
 vB('vPanelB',4.4,.28,-3.2,6.8,.08,5.4,0,vC(0x32786e));
 for(const dx of[-2.2,2.2]){
  const cx=4.4+dx,cz=-6.6;
  for(const px of[-.6,.6])for(const pz of[-.6,.6])vPst('vPost',cx+px,0,cz+pz,.06,1.1,wood);
  dnDrum('dStaveDrum',cx,1.05,cz,.82,.95,th);kput('dConeT',[cx,1.95,cz],null,[1.05,.75,1.05],th);
  kput('vWood',[cx,.68,cz+1.1],vQ(0,.48,0),[.38,.06,1.6],wood);}
 /* shaded mud-wallow swine sty (-x, +z) with gourd mash troughs */
 vB('dEarth',-4.6,.02,3.8,6.4,.14,4.6,0,earthD);
 for(const sx of[-7.6,-1.6])for(const sz of[1.6,6.0])vPst('vPostB',sx,0,sz,.09,2.1,wood);
 vnShedRoof(-4.6,2.05,3.8,6.6,4.8,.4,0,'vThatchB',th,.3,.18);
 vB('vStone',-4.6,0,5.6,3.2,.36,.65,0,st);
 for(let g=0;g<4;g++)vBall('vGourd',1.8+g*.6,.2,4.8,.18,vC(0xc09248),.2);}

dDef({key:'dalab_bakehouse',name:'Bake house',family:'trade',tags:{type:['market/shop','industry'],wealth:'peasant',lit:false},w:20,d:18,h:7,build:buildDalabBakehouse});
dDef({key:'dalab_butcher',name:"Butcher's shop and yard",family:'trade',tags:{type:['market/shop','industry'],wealth:'peasant',lit:false},w:20,d:18,h:6.5,build:buildDalabButcher});
dDef({key:'dalab_brewhouse',name:'Brewhouse',family:'trade',tags:{type:['industry','market/shop'],wealth:'middle',lit:false},w:24,d:18,h:8,build:buildDalabBrewhouse});
dDef({key:'dalab_tannery',name:'Tannery pit shed',family:'industry',tags:{type:['industry'],wealth:'peasant',lit:false},w:24,d:20,h:6,build:buildDalabTannery});
dDef({key:'dalab_boatyard',name:'River boatyard',family:'industry',tags:{type:['industry'],wealth:'middle',lit:false},w:20,d:26,h:7.5,build:buildDalabBoatyard});
dDef({key:'dalab_guildhall',name:"Traders' guild hall",family:'civic',tags:{type:['civic','market/shop'],wealth:'civic',lit:true},w:26,d:20,h:13,build:buildDalabGuildhall});
dDef({key:'dalab_funerary_court',name:'Court of Return',family:'sacred',tags:{type:['religious','civic'],wealth:'priest',lit:true},w:34,d:32,h:11,build:buildDalabFuneraryCourt});
dDef({key:'dalab_fishdock',name:'River fishing dock',family:'industry',tags:{type:['industry','farm'],wealth:'peasant',lit:false},w:18,d:24,h:5,build:buildDalabFishdock});
dDef({key:'dalab_minehead',name:'Mine head',family:'industry',tags:{type:['industry'],wealth:'peasant',lit:false},w:24,d:22,h:8,build:buildDalabMinehead});
dDef({key:'dalab_quarry',name:'Stone quarry',family:'industry',tags:{type:['industry'],wealth:'peasant',lit:false},w:28,d:24,h:7.5,build:buildDalabQuarry});
dDef({key:'dalab_dairy',name:'Spring-house dairy',family:'farm',tags:{type:['farm','industry'],wealth:'peasant',lit:false},w:20,d:18,h:6.5,build:buildDalabDairy});
dDef({key:'dalab_fowl_yard',name:'Swine sty and duck yard',family:'farm',tags:{type:['farm'],wealth:'peasant',lit:false},w:22,d:20,h:6,build:buildDalabFowlYard});

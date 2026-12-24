/* ================================================================= THE BLACK NINTH: the fixed pieces (PLAN-BANDITS.md XB2)
   [draw]. The camp's pieces that are not houses, each an XA.def keyed xb_<piece> (the HQ contract's fills and the kit's own slots,
   core/camp/PLAN-OUTLAW-HQ.md): the gate (gate, and its tally post: tribute), the wheel house (xb_wheels), the cages (overflow for
   the caves' grated cells), the forge (a hazard: dung-fired in a pit, so no fire shows on the skyline), the corral (mounts), the
   lhato (a cairn shrine: the lookout's post), the bazaar (the fence), the cistern (xb_water), the tally post (the Black Tally,
   the toll of the Sixth), and the ronin and ninja turn: the practice court (xb_training), the rope frame (the cave cliff's
   grapnel posts and galleries), the hidden door (a shut leaf set flush in a rock face, dressed as stone, a mani wall before it)
   and the smoke-pot store (a hazard). Every opening is closed (Travis, 2026-12-10): a leaf, a hanging or a grating.
   Each takes o.v (a seed) and o.stage ('shattered' soots it). Origin: the piece's centre on the ground, front +z. Seeds 36461-36499. */
const XB_FIX={};
function xbFixDef(key,name,type,w,d,h,draw){XB_FIX[key]={name,w,d,h};
 XA.def({key,name,family:'Black Ninth - the camp pieces',tags:{type:[type],wealth:'poor',lit:false},w,d,h,fw:w-1,fd:d-1,nv:2,
  build:(G,o)=>{reseed(36461+Object.keys(XB_FIX).indexOf(key)*3+(o.v|0));const sh=o.stage==='shattered',c=sh?XB_COL.stone.clone().multiplyScalar(.5):XB_COL.stone;
   G.userData.xbfix={key,stage:o.stage||'established'};vnReg(name,0,0,Math.max(w,d)/2-.5,h);draw(o,c,sh);}});}

/* the gate: two battered basalt towers, a double door of studded juniper between them, the lintel beam and the black flag */
xbFixDef('xb_gate','the Black Ninth gate','military',12,6,8,(o,c)=>{
 for(const s of[-1,1]){const k=xbWall(s*3.2,0,0,3.2,5.2,3.6,0,c,'basalt');xnFlatRoof(s*3.2,5.2,0,3.2*k,3.6*k,0,c,{parapet:.6});}
 vB('xbBasB',0,0,0,3.4,.2,3.4,0,c);vB('xbJunB',0,3.5,0,3.6,.35,3.0,0,XB_COL.jun);vB('xbBasB',0,3.85,0,3.4,1.0,2.6,0,c);
 xnDoorway(0,.2,1.32,0,3.0,3.3,{c:xC(0x4a3628),double:true});xnDoorway(0,.2,-1.32,Math.PI,3.0,3.3,{c:xC(0x4a3628),double:true});
 xnFlagpole(3.2,6.0,0,3.2,XB_COL.black);xnFlagpole(-3.2,6.0,0,3.2,XB_COL.black);});

/* the wheel house: an open pavilion on four juniper posts over one great black prayer wheel, turned widdershins */
xbFixDef('xb_wheelhouse','the wheel house (the wheel turned widdershins)','religious',6,6,5,(o,c)=>{
 vB('xbFlagB',0,0,0,4.6,.3,4.6,0,XB_COL.white);for(const sx of[-1,1])for(const sz of[-1,1])vPst('xbPole',sx*1.9,.3,sz*1.9,.12,2.8,XB_COL.jun);
 vB('xbJunB',0,3.1,0,4.4,.18,4.4,0,XB_COL.jun);vB('xbTurfB',0,3.28,0,4.8,.22,4.8,0,XB_COL.white);
 vPst('xbWheel',0,.6,0,.95,2.0,XB_COL.black);vPst('xbPole',0,.3,0,.08,2.8,XB_COL.jun);
 for(let i=0;i<9;i++){const a=i*Math.PI*2/9;vB('xPaint',Math.sin(a)*.96,1.5,Math.cos(a)*.96,.08,1.2,.08,a,XB_COL.violet);}});

/* the cages: three pole cages on a basalt floor, each shut by a locked grating */
xbFixDef('xb_cages','the cages (the ransomed wait here)','military',9,4,3,(o,c)=>{
 vB('xbFlagB',0,0,0,8,.2,2.6,0,XB_COL.white);
 for(let i=0;i<3;i++){const x=-2.6+i*2.6;
  for(const sx of[-1,1])for(const sz of[-1,1])vPst('xbPole',x+sx*1.1,.2,sz*1.1,.08,2.1,XB_COL.jun);
  for(let b=-4;b<=4;b++){if(Math.abs(b)<=1)continue;vB('xbJunB',x+b*.24,.2,1.12,.05,2.0,.05,0,XB_COL.jun);vB('xbJunB',x+b*.24,.2,-1.12,.05,2.0,.05,0,XB_COL.jun);}
  for(let b=-4;b<=4;b++)for(const sx of[-1,1])vB('xbJunB',x+sx*1.12,.2,b*.24,.05,2.0,.05,0,XB_COL.jun);
  vB('xbJunB',x,2.3,0,2.4,.1,2.4,0,XB_COL.jun);
  IZDOOR.leaf(x-.4,.2,1.16,0,.8,1.8,.05,xC(0x8a7052),{locked:true});
  for(let b=0;b<4;b++)vB('xbJunB',x-.7+b*.2,.25,1.2,.05,1.7,.04,0,XB_COL.jun);}});

/* the forge: a dry-stone pit-shed, its hearth fed with dung cakes, the anvil, the bellows; a felt roof keeps the glow off the sky */
xbFixDef('xb_forge','the forge (dung-fired, in its pit)','industry',7,6,3,(o,c,sh)=>{
 vB('xbBasB',0,0,-2.2,6,1.4,.5,0,c);for(const s of[-1,1])vB('xbBasB',s*2.75,0,-.2,.5,1.4,4.4,0,c);
 for(const s of[-1,1])vPst('xbPole',s*2.6,1.4,1.9,.08,1.0,XB_COL.jun);vB('xbFeltB',0,2.4,-.1,6.2,.06,4.6,0,XB_COL.feltDk);
 vB('xbBasB',-1.4,0,-1.4,1.4,.8,1.2,0,c);if(!sh)vB('vEmber',-1.4,.8,-1.4,.7,.06,.6,0);
 vB('vIron',.6,0,-.6,.3,.55,.3,0,XB_COL.iron);vB('vIron',.6,.55,-.6,.7,.18,.26,0,XB_COL.iron);vB('xbYakB',-.2,0,-1.6,.8,.5,.5,0,XB_COL.white);
 for(let r=0;r<4;r++)vB('xbDungB',2.0,r*.2,-1.4,.9-r*.1,.2,.8,0,XB_COL.white);});

/* the corral: a dry-stone ring for the yaks and the horses, its gap shut by a pole hurdle, a lean-to along the back */
xbFixDef('xb_corral','the corral','farm',14,10,3,(o,c)=>{
 vB('xbBasB',0,0,-4.5,13,1.3,.5,0,c);for(const s of[-1,1])vB('xbBasB',s*6.5,0,0,.5,1.3,9,0,c);
 for(const s of[-1,1])vB('xbBasB',s*3.85,0,4.5,5.3,1.3,.5,0,c);
 for(let i=0;i<4;i++)vB('xbJunB',0,.25+i*.32,4.5,2.4,.08,.08,0,XB_COL.jun);for(const s of[-1,1])vPst('xbPole',s*1.15,0,4.5,.06,1.5,XB_COL.jun);
 for(let i=0;i<4;i++)vPst('xbPole',-4.5+i*3,0,-2.8,.07,2.0,XB_COL.jun);kput('xbJunB',[0,2.15,-3.6],qEuler(.28,0,0),[12.4,.06,2.0],XB_COL.jun);});

/* the lhato: the lookout's cairn shrine, stacked stone, juniper boughs and black flags; the watch sits on its plinth */
xbFixDef('xb_lhato','the lhato (the lookout post)','religious',4,4,5,(o,c)=>{
 vB('xbBasB',0,0,0,2.6,.5,2.6,0,c);xbWall(0,.5,0,1.6,1.6,1.6,0,c,'basalt');vB('xPaint',0,2.1,0,1.0,.1,1.0,0,XB_COL.wash);
 vPst('xbPole',0,2.2,0,.06,2.4,XB_COL.jun);for(let i=0;i<5;i++){const a=i*1.26;kput('xbJunB',[Math.sin(a)*.25,2.5,Math.cos(a)*.25],qEuler(.5*Math.cos(a),a,.5*Math.sin(a)),[.06,.9,.06],XB_COL.jun);}
 xnPennants([0,4.6,0],[1.8,.5,1.6],6,[XPAL.black,0x3a2a4a]);xnPennants([0,4.6,0],[-1.8,.5,-1.6],6,[XPAL.black,0x3a2a4a]);});

/* the bazaar (the fence): three stalls under felt awnings, loot on rugs: tea bricks, salt, bolts of silk, a rack of gunlocks */
xbFixDef('xb_bazaar','the fence\'s bazaar','civic',12,6,3,(o,c)=>{
 for(let i=0;i<3;i++){const x=-3.8+i*3.8;
  for(const sx of[-1,1])for(const sz of[-1,1])vPst('xbPole',x+sx*1.6,0,sz*1.4,.06,sz>0?2.3:2.0,XB_COL.jun);
  kput(i===1?'xbYakB':'xbFeltB',[x,2.18,0],qEuler(-.1,0,0),[3.5,.05,3.2],i===1?XB_COL.white:XB_COL.felt);
  vB('xbRugB',x,0,0,2.6,.03,2.2,0,XB_COL.white);
  if(i===0)for(let k=0;k<6;k++)vB('xPaint',x-.8+(k%3)*.55,.03+Math.floor(k/3)*.18,-.3,.4,.17,.5,0,XB_COL.tea);
  if(i===1)for(let k=0;k<4;k++)vB('xPaint',x-.9+k*.6,.03,.2,.5,.22,.8,0,xC([XPAL.red,XPAL.saffron,XPAL.blue,XPAL.turquoise][k]));
  if(i===2){vB('xbJunB',x,.03,-.6,2.0,.9,.1,0,XB_COL.jun);for(let k=0;k<5;k++)vB('vIron',x-.8+k*.4,.6,-.52,.08,.08,.3,0,XB_COL.iron);
   for(let k=0;k<3;k++)vB('xPaint',x-.6+k*.6,.03,.4,.45,.3,.45,0,XB_COL.white);}}});

/* the cistern: a basalt-walled tank, its plank lid shut, a leather bucket on its post */
xbFixDef('xb_cistern','the cistern','infrastructure',6,6,2,(o,c)=>{
 vB('xbBasB',0,0,0,4.4,1.1,4.4,0,c);vB('xWaterB',0,1.0,0,3.6,.04,3.6,0,xC(XPAL.water));
 vB('xbJunB',.9,1.1,0,2.2,.08,4.0,0,XB_COL.jun);vPst('xbPole',-2.6,0,1.6,.06,1.8,XB_COL.jun);vB('xbYakB',-2.6,1.2,1.75,.3,.35,.3,0,XB_COL.white);});

/* the tally post: the Black Tally, a post of notched sticks and the iron plate a merchant's sixth is weighed against */
xbFixDef('xb_tally','the tally post (the toll of the Sixth)','civic',3,3,3.5,(o,c)=>{
 vB('xbBasB',0,0,0,1.2,.5,1.2,0,c);vPst('xbPole',0,.5,0,.14,2.6,XB_COL.black);
 for(let i=0;i<9;i++)vB('xbJunB',.16,.9+i*.17,0,.05,.12,.3,0,XB_COL.jun);vB('vIron',0,2.3,.15,.5,.5,.04,0,XB_COL.iron);
 vB('xbJunB',0,3.1,0,1.4,.08,.08,0,XB_COL.jun);vB('vIron',.6,2.5,0,.03,.6,.03,0,XB_COL.iron);vB('vIron',.6,2.4,0,.4,.04,.4,0,XB_COL.iron);});

/* the practice court: the sand pit for the night drill, cutting posts bound in straw, the horse-archery butts down one side */
xbFixDef('xb_court','the practice court','military',16,10,2.5,(o,c)=>{
 vB('xEarthB',0,0,0,8,.06,6,0,xC(0xd8c8a0));for(const s of[-1,1])vB('xbBasB',0,0,s*3.1,8.2,.3,.2,0,c);
 for(let i=0;i<4;i++){const x=-2.4+i*1.6;vPst('xbPole',x,0,-1.0,.08,1.8,XB_COL.jun);vPst('xbPole',x,.6,-1.0,.13,.9,xC(0xd8c070));}
 for(let i=0;i<3;i++){const z=-3.5+i*3.5;vB('xbJunB',6.5,0,z,.1,1.3,1.2,0,XB_COL.jun);kput('xDisc',[6.45,1.2,z],qEuler(0,0,Math.PI/2),[.55,.3,.55],xC(0xd8c070));
  kput('xDisc',[6.29,1.2,z],qEuler(0,0,Math.PI/2),[.2,.02,.2],XB_COL.black);}});

/* the rope frame: the grapnel posts and rope galleries the Ninth train on before the cliff, ladders drawn up at night (a vRope is a
   post: it stands on its first point, so a rail starts at its +x end, turned down onto -x) */
xbFixDef('xb_ropes','the rope frame','military',8,5,7,(o,c)=>{
 for(const s of[-1,1]){vB('xbBasB',s*3,0,0,1.0,.6,1.0,0,c);vPst('xbPole',s*3,.6,0,.16,6.0,XB_COL.jun);}
 vB('xbJunB',0,6.4,0,6.6,.2,.2,0,XB_COL.jun);
 for(const y of[2.4,4.4]){vB('xbJunB',0,y,0,5.6,.1,.8,0,XB_COL.jun);kput('vRope',[2.8,y+.9,.38],qEuler(0,0,Math.PI/2),[.03,5.6,.03],xC(0x6a5a48));
  for(const x of[-2.6,0,2.6])vB('xbJunB',x,y+.1,.38,.06,.83,.06,0,XB_COL.jun);}   /* the rail's stanchions, plank to rope */
 for(let i=0;i<3;i++){const x=-1.8+i*1.8;kput('vRope',[x,.12,.6],null,[.03,6.28,.03],xC(0x6a5a48));vB('vIron',x,0,.6,.24,.12,.24,0,XB_COL.iron);}});

/* the hidden door: an outcrop of the Hollow's rock with a door set flush in its face, dressed as stone (a real leaf, locked),
   and a mani wall of carved stones before it, as if the wall were the only thing there */
xbFixDef('xb_hidden','the hidden door','military',8,6,4,(o,c)=>{
 vB('xRockB',0,0,-1.2,6,3.6,3.2,0,XB_COL.rock);vnDoor(-.6,0,.4,0,.9,1.7,'xRockB',XB_COL.rock,xC(0x8a857c),false);
 vB('xbBasB',.6,0,2.0,5.0,1.0,.8,0,c);for(let i=0;i<8;i++)vB('xbFlagB',-1.5+i*.6,1.0,2.0,.5,.12+.04*(i%3),.7,0,XB_COL.white);});

/* the smoke-pot store: a half-sunk dry-stone hut under turf, a plank door, the pots in a stone ring kept apart (a hazard) */
xbFixDef('xb_smoke','the smoke-pot store','military',6,6,2.5,(o,c)=>{
 const k=xbWall(0,0,-.4,3.2,1.8,3.2,0,c,'basalt');vB('xbTurfB',0,1.8,-.4,3.2*k+.4,.25,3.2*k+.4,0,XB_COL.white);
 vnDoor(0,0,1.2-.05,0,.8,1.5,'xbJunB',XB_COL.jun,xC(0x7a5a3a),false);
 vB('xbBasB',-1.9,0,2.2,1.4,.3,1.4,0,c);for(let i=0;i<4;i++)vPst('vClayPot'in KIT.items?'vClayPot':'xbPole',-2.2+(i%2)*.55,.3,1.95+Math.floor(i/2)*.55,.22,.4,xC(0x5a4a3a));});

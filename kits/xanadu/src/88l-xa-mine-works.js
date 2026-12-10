/* ================================================================= XANADU — the mines' works: the stamp mill, the sorting shed and the bunkhouse
   In src/ and FILES since Stage 8 B9 (2026-11-24); before that OPT-IN in extra/ (kits/xanadu/README.md, "Opt-in pieces"; settlements/xanadu/WORKS-PLAN.md step
   W1, 2026-11-23): the two pieces the plan named missing for Kōld-Lōd's mill camp and Opal Valley Mines' diggings. A page takes
   it through its kit.json "external" (settlements/xanadu-works), so no other page changes; it joins src/ with the ride-along
   rebuild. core/hamlet's Xanadu row names these keys (core/hamlet/xanadu/23-hamlet-xanadu-row.js: the `mill` and `diggings`
   foci, their pending boxes the same as the defs' here): keep them. Drawn as 88g's are: its own frame, front +z, its ground at
   local y 0, opening with its own reseed, on the kit's vocabulary and 88g's shared helpers (xwHeap, xwLine, xwTable, xwFlags:
   a page that takes this file takes 88g too). Seeds 34851-34872. The bunkhouse and the rooms (below) added 2026-12-08.
     xa_stamp_mill     Kōld-Lōd's mill camp: the ore bins on the bank behind (the ore tipped from the carts on its top), the
                       batteries of stamps in their timber frame (v 0 two batteries of five, v 1 one, the mill house's rubble
                       walls round it), the cam shaft to the overshot wheel on the east side and its flume on trestles from the
                       head race, the tail race; below, the blanket strakes (sloped tables covered with coarse blanket and
                       hide, battened down, where the gold settles: no mercury, the owner's answer 2 of 2026-12-07,
                       GOLD-PROPS-SCOPE.md), the wash-water launder along their heads from the flume, the tub the blankets
                       are washed out in, the launder to the tailings heap; a gable roof of boards over the batteries; the
                       clean-up house by the tables (rubble, iron door, no windows: the blankets' wash settled and the
                       sealed concentrate sacks kept under lock; its stove's plain smoke vent)
     xa_sorting_shed   Opal Valley Mines' diggings: a long open-sided shed on posts, a roof of boards, the sorting benches
                       down both sides with the potch broken on them for colour (the opal's flashes), baskets and sieves; the
                       searching house in the shed's east bay (rubble, iron door, no windows), where the sorters are searched
                       as they go off shift and the day's colour is locked, its scales at the door; the potch heap behind
                       (v 1 an earth back wall along it). Kōld-Lōd's adit camp stands it as its ore shed
     xa_mine_bunkhouse Kōld-Lōd's bunkhouse: a long low rubble house above the tree line, a flat roof of sod on poles, two rooms
                       of bunks (a door each), the stove pipes, the dung-cake stack against its west end, the water butt,
                       prayer flags; v 1 a lean-to of rubble on the east end for the boots and the felt coats
   The rooms (the set 'xanadu-mine-works', added at the end of this file on a page with the interiors core, as 80g adds
   'xanadu-fort'): the stamp mill's clean-up house a mill_floor, the sorting shed's searching house a mine_searching_house,
   the bunkhouse two mine_bunkhouse rooms (kits/interiors/src/30-programs.js, GOLD-PROPS-SCOPE.md) */

/* the stamp mill's clean-up house and the sorting shed's searching house: shared by their builders and their interior items (XMW_IX) */
const XMW_CLEANUP={x:3.0,z:8.0,w:7.2,d:4.8,h:2.8},XMW_SEARCH={x:12.6,z:0,w:4.0,d:6.4,h:2.7};

/* ---------------------------------------------------------------- the stamp mill: 24 x 22, the bank at -z, the tables at +z */
function buildXaStampMill(G,o){reseed(34851+(o.v|0));const V=xV(o),earth=xC(xPick(XPAL.earth)),rub=xC(xPick(XPAL.rubble)),stone=xC(xPick(XPAL.stone)),
 tim=xC(xPick(XPAL.aged)),timD=xC(0x4a3a28),iron=xC(0x2a2826),water=xC(XPAL.water),ore=xC(0x9a8a6a),tail=xC(xPick([0xa89c84,0x9a907c,0xb0a48e])),
 board=xC(0x7a6a52);
 vnReg('Stamp mill',-1,-2,10,9);
 /* the bank the ore comes down to: a rubble-faced earth bank, its top at 4 m, the rails on it and a cart tipping into the bins */
 const BY=4;vB('xEarthB',-2.2,0,-8.2,17.6,BY,5.6,0,earth);vB('xRubB',-2.2,0,-5.6,17.6,BY,.6,0,rub);
 for(const s of[-1,1])vB('vIron',-2.2,BY,-9.6+s*.35,16,.07,.06,0,iron);
 for(let k=0;k<14;k++)vB('vWood',-9.4+k*1.2,BY,-9.6,.18,.05,1.1,0,timD);
 vB('vWood',3.2,BY+.3,-9.6,1.2,.6,.9,0,timD);for(const s of[-1,1])for(const t of[-1,1])kput('vHoop',[3.2+s*.4,BY+.17,-9.6+t*.47],null,[.15,.15,1],iron);
 /* the ore bins on the bank's lip: a timber bin with a sloped front over the batteries, the ore heaped in it */
 const NB=V===1?1:2,BX=V===1?[-1.5]:[-4.2,1.2];
 for(const bx of BX){vB('vWood',bx,BY,-6.2,4.6,2.2,1.8,0,tim);for(const s of[-1,1])vB('vWood',bx+s*2.3,BY,-6.2,.2,2.4,1.9,0,timD);
  kput('vWood',[bx,BY+1.0,-5.0],qEuler(-.7,0,0),[4.4,.1,1.9],tim);
  xwHeap(bx,-6.4,1.9,.7,.9,ore,6);for(let k=0;k<6;k++)kput('xBoulder',[bx+rr(-1.6,1.6),BY+2.2,-6.4+rr(-.5,.5)],qEuler(rng()*3,rng()*3,0),[.25,.2,.25],ore);}
 /* the batteries: each a mortar box on its block, five stamps (stem, tappet, head) in the guides, the feed chute from its bin */
 for(const bx of BX){vB('vStone',bx,0,-3.2,3.2,.7,1.6,0,stone);vB('vIron',bx,.7,-3.2,2.8,.9,1.1,0,iron);
  vB('vIron',bx,1.25,-2.62,2.4,.25,.04,0,xC(0x3a3632));   /* the screen at the mortar's front */
  for(let k=0;k<5;k++){const x=bx-1.0+k*.5,lift=(k%2)*.25;vPst('vIron',x,1.4+lift,-3.2,.07,4.4,iron);vB('vIron',x,1.4+lift-.05,-3.2,.22,.5,.22,0,iron);
   vB('vIron',x,4.4+lift,-3.2,.2,.18,.24,0,iron);}
  for(const y of[2.6,4.9])vB('vWood',bx,y,-3.2,3.3,.3,.4,0,timD);   /* the guides */
  kput('vWood',[bx,2.9,-4.4],qEuler(.85,0,0),[1.2,.08,1.9],tim);}
 /* the frame: posts to the roof, the cam shaft across at 5.7 m out to the wheel, its cams under every stem */
 const x0=BX[0]-2.4,x1=BX[BX.length-1]+2.4,shaftY=5.7;
 for(const x of[x0,x1].concat(NB>1?[(BX[0]+BX[1])/2]:[]))for(const z of[-4.4,-1.8])vB('vWood',x,0,z,.4,7.4,.4,0,timD);
 xwLine([x0-.2,shaftY,-3.55],[8.5,shaftY,-3.55],.2,iron,'vPost');
 for(const bx of BX)for(let k=0;k<5;k++)vB('vIron',bx-1.0+k*.5,shaftY-.25,-3.42,.14,.5,.28,0,iron);
 /* the overshot wheel on the east side: two rims, spokes, the paddles round it; its flume from the head race on trestles */
 const wx=8.5,wy=4.1,wz=-3.55,R=3.5;
 for(const s of[-1,1])kput('vHoop',[wx+s*.6,wy,wz],qEuler(0,Math.PI/2,0),[R,R,1],timD);
 for(let k=0;k<4;k++)for(const s of[-1,1])kput('vWood',[wx+s*.6,wy,wz],qEuler(k*Math.PI/4,0,0),[.14,R*2,.16],tim);
 for(let k=0;k<16;k++){const a=k/16*TAU;kput('vWood',[wx,wy+Math.cos(a)*(R-.15),wz+Math.sin(a)*(R-.15)],qEuler(a,0,0),[1.3,.32,.06],board);}
 vB('vStone',wx,0,wz,2.4,.5,2.0,0,stone);for(const s of[-1,1])vB('vStone',wx+s*1.1,0,wz,.4,wy,.9,0,stone);
 const fy=wy+R+.35;vB('vWood',wx,fy,-7.65,.9,.12,6.7,0,tim);for(const s of[-1,1])vB('vWood',wx+s*.45,fy,-7.65,.08,.4,6.7,0,tim);
 vB('xWaterB',wx,fy+.12,-7.7,.74,.12,6.5,0,water);for(let z=-10.8;z<-4.6;z+=2.6)for(const s of[-1,1])vB('vWood',wx+s*.4,0,z,.16,fy,.16,0,timD);
 /* the tail race from the wheel's foot to the front edge */
 vB('xWaterB',wx,0,2.2,1.2,.08,11,0,water);for(const s of[-1,1])vB('vStone',wx+s*.75,0,2.2,.3,.35,11,0,stone);
 /* the roof of boards over the batteries (a gable, the ridge along x) */
 vnGableRoof((x0+x1)/2,7.4,-2.9,x1-x0+1.2,6.4,1.8,0,'vWood',board,.5);
 /* v 1 the mill house: its rubble walls on the west and the back of the battery (the front stays open to the tables) */
 if(V===1){vB('xRubB',x0-.4,0,-3.0,.6,7.2,4.0,0,rub);}
 /* the blanket strakes below the batteries: sloped tables under coarse blanket and hide, battens across them, the pulp running
    down them (the gold settles in the nap); the wash-water launder along their heads, fed from the flume by a spur and a drop
    chute; the launder along their foot */
 const blanket=[xC(0x8a7c66),xC(0x7a5e42)],SL=.12;
 for(const bx of BX)for(const s of[-1,1]){const tx=bx+s*.8,bl=blanket[(s+1)/2];
  kput('vWood',[tx,.9,0.6],qEuler(SL,0,0),[1.3,.1,4.0],timD);kput('vClothB',[tx,.97,0.6],qEuler(SL,0,0),[1.15,.03,3.6],bl);
  kput('xWaterB',[tx,.995,0.6],qEuler(SL,0,0),[.4,.02,3.6],water);   /* the pulp's thin sheet down the middle of the nap */
  for(const u of[-1.5,-.5,.5,1.5])kput('vWood',[tx,1.01-u*Math.sin(SL),0.6+u*Math.cos(SL)],qEuler(SL,0,0),[1.2,.04,.06],timD);
  for(const t of[-1,1])vB('vWood',tx,0,0.6+t*1.6,1.2,.9-t*.22,.12,0,timD);}
 const lz=-1.3,ly=1.22,lx0=x0+.1,lx1=7.0;
 vB('vWood',(lx0+lx1)/2,ly,lz,lx1-lx0,.08,.36,0,tim);for(const s of[-1,1])vB('vWood',(lx0+lx1)/2,ly,lz+s*.17,lx1-lx0,.26,.04,0,tim);
 vB('xWaterB',(lx0+lx1)/2,ly+.08,lz,lx1-lx0-.1,.1,.28,0,water);
 for(const x of[x0+.3,x1+.6,5.2,lx1].concat(NB>1?[(BX[0]+BX[1])/2]:[]))vB('vWood',x,0,lz,.12,ly,.12,0,timD);
 vB('vWood',lx1,ly,(lz-4.6)/2,.36,.08,lz+4.6,0,tim);vB('xWaterB',lx1,ly+.08,(lz-4.6)/2,.28,.1,lz+4.4,0,water);
 vB('vWood',lx1,ly,-4.6,.3,fy-ly,.3,0,tim);vB('vWood',(lx1+wx-.45)/2,fy,-4.6,wx-.45-lx1,.12,.4,0,tim);
 vB('xWaterB',(lx1+wx-.45)/2,fy+.12,-4.6,wx-.45-lx1,.08,.3,0,water);
 vB('vWood',-1.5,0,3.3,x1-x0+1,.35,.6,0,tim);vB('xWaterB',-1.5,.3,3.3,x1-x0+.8,.05,.45,0,water);
 /* the blanket tub: a wide coopered tub by the tables where the blankets are washed out at the clean-up, one over its rim */
 vnBarrel(5.4,0,1.0,.65,.62,tim);kput('xDiscWater',[5.4,.58,1.0],null,[.58,.04,.58],water);
 kput('vClothB',[5.4,.5,.42],qEuler(-1.1,0,0),[.9,.03,.6],blanket[0]);
 /* the tailings: the launder runs west to the heap at the front corner; the settling vats beside it */
 vB('vWood',-8.6,0,4.6,.6,.3,3.2,0,tim);xwHeap(-8.4,8.2,3.0,2.4,1.3,tail,10);xwHeap(-4.2,9.0,2.2,1.6,.8,tail.clone().multiplyScalar(.94),8);
 for(let k=0;k<3;k++)vnBarrel(4.0+k*1.3,0,4.8,.5,.9,timD);
 /* the clean-up house: a rubble room behind the tables, no windows, its iron-banded door toward them; the blankets' wash is
    settled and dried here and the concentrate sealed in its sacks under lock; the drying stove's plain smoke vent (the
    interiors' mill_floor room: XMW_IX below) */
 const CU=XMW_CLEANUP,hk=xnWall(CU.x,0,CU.z,CU.w,CU.h,CU.d,0,rub,'stone');xnFlatRoof(CU.x,CU.h,CU.z,CU.w*hk,CU.d*hk,0,rub,{parapet:.3});
 vnDoor(CU.x,0,CU.z-CU.d/2*.99,Math.PI,.9,1.9,'vIron',iron,timD,false);
 vPst('vPipe',CU.x+2.2,CU.h,CU.z+.6,.12,.8,iron);vB('vIron',CU.x+2.2,CU.h+.8,CU.z+.6,.34,.04,.34,0,iron);
 xnSkipRng((4)*4);}
XA.def({key:'xa_stamp_mill',name:'Stamp mill',family:'Works',tags:{type:['industry'],wealth:'poor',lit:false},w:24,d:22,h:13,fw:22,fd:20,nv:2,build:buildXaStampMill});

/* ---------------------------------------------------------------- the sorting shed: 30 x 11, long along x, open on every side */
function buildXaSortingShed(G,o){reseed(34861+(o.v|0));const V=xV(o),earth=xC(xPick(XPAL.earth)),rub=xC(xPick(XPAL.rubble)),tim=xC(xPick(XPAL.aged)),
 timD=xC(0x4a3a28),board=xC(0x7a6a52),potch=xC(xPick([0xd8d0c0,0xcfc6b2,0xe0d8c8])),basket=xC(0xa88a58),iron=xC(0x2a2826);
 vnReg('Sorting shed',0,0,13,4.5);
 const L=24,D=7,H=3.4;
 /* the posts every 3.25 m down both sides, the plates on them, the roof of boards (a gable, the ridge along x) */
 for(let k=0;k<=8;k++){const x=-L/2+k*L/8;for(const s of[-1,1])vB('vWood',x,0,s*D/2,.24,H,.24,0,timD);}
 for(const s of[-1,1])vB('vWood',0,H,s*D/2,L+.4,.24,.28,0,timD);
 vnGableRoof(0,H+.24,0,L+.6,D+.4,1.4,0,'vWood',board,.6);
 /* v 1 the earth back wall along the -z side, the potch heap behind it */
 if(V===1)vB('xEarthB',-2,0,-D/2-.3,L-4,2.2,.5,0,earth);
 /* the benches down both sides, the potch on them broken for colour (a flash in a share of the pieces), sieves and baskets */
 const flash=[0x7ab8c8,0x9ad0a0,0xd0a0c8,0xe8e0d0,0xf0b860];
 for(const s of[-1,1])for(let k=0;k<4;k++){const x=-L/2+3.6+k*5.2,z=s*(D/2-1.3);xwTable(x,z,4.2,.9,.85,0,tim);
  for(let j=0;j<8;j++)kput('xBoulder',[x+rr(-1.9,1.9),.92,z+rr(-.3,.3)],qEuler(rng()*3,rng()*3,0),[.12,.09,.12],potch);
  for(let j=0;j<4;j++)kput('xPaintBall',[x+rr(-1.8,1.8),.9,z+rr(-.3,.3)],null,[.045,.035,.045],xC(xPick(flash)));
  vPst('vBarrel',x-1.6,0,z+s*-.9,.32,.5,basket);vPst('xDisc',x+1.4,0,z+s*-.95,.36,.05,iron);
  vB('vWood',x,0,z+s*-1.2,3.0,.42,.32,0,timD);}   /* the sorters' bench seat */
 /* the searching house in the east bay: rubble, a flat roof under the shed's, no windows, its iron-banded door onto the shed;
    the scales on a table at its door (the interiors' mine_searching_house room: XMW_IX below) */
 const SR=XMW_SEARCH,hk=xnWall(SR.x,0,SR.z,SR.w,SR.h,SR.d,0,rub,'stone');xnFlatRoof(SR.x,SR.h,SR.z,SR.w*hk,SR.d*hk,0,rub,{parapet:.3});
 vnDoor(SR.x-SR.w/2*.99,0,SR.z,-Math.PI/2,.9,1.9,'vIron',iron,timD,false);xwTable(9.75,1.1,1.4,.7,.85,0,timD);
 vB('vIron',9.75,.85,1.1,.03,.4,.03,0,iron);vB('vIron',9.75,1.24,1.1,.5,.03,.03,0,iron);
 /* the potch heap behind (the broken stone with no colour), the barrow at the west end, a line of prayer flags along the ridge */
 xwHeap(-3,-D/2-1.1,6.0,.8,.8,potch.clone().multiplyScalar(.94),12);xwHeap(7,-D/2-1.1,3.2,.8,.6,potch,8);
 vB('vWood',-L/2-.8,.3,2.0,.7,.35,1.4,0,timD);kput('vHoop',[-L/2-.8,.25,2.9],qEuler(0,Math.PI/2,0),[.25,.25,1],iron);
 xwFlags([-L/2,H+1.7,0],[L/2,H+1.7,0],14);
 xnSkipRng((6)*4);}
XA.def({key:'xa_sorting_shed',name:'Sorting shed',family:'Works',tags:{type:['industry'],wealth:'poor',lit:false},w:30,d:11,h:5.5,fw:28,fd:9,nv:2,build:buildXaSortingShed});

/* ---------------------------------------------------------------- the bunkhouse: 18 x 8, long along x, its doors at +z */
const XMW_BUNK={w:16,d:6.6,h:2.9,doors:[-4,4]};
function buildXaMineBunkhouse(G,o){reseed(34871+(o.v|0));const V=xV(o),rub=xC(xPick(XPAL.rubble)),tim=xC(xPick(XPAL.aged)),timD=xC(0x4a3a28),
 iron=xC(0x2a2826),dung=xC(xPick([0x5a4a36,0x64523c,0x4e4030])),hide=xC(0x6a4e34);
 const B=XMW_BUNK;vnReg('Bunkhouse',0,0,9,B.h+1.2);
 /* the house: one rubble block, a flat roof of sod on poles; a door to each room, two small shuttered windows (the cold) */
 const hk=xnWall(0,0,0,B.w,B.h,B.d,0,rub,'stone');xnFlatRoof(0,B.h,0,B.w*hk,B.d*hk,0,rub,{parapet:.35});
 for(const x of B.doors){vnDoor(x,0,B.d/2*.99,0,.9,1.9,'vWood',tim,timD,false);vnWin(x+2.2,1.3,B.d/2*.99,0,.5,.5,'shut','vWood',timD);}
 /* the stove pipes, one a room, through the roof */
 for(const x of B.doors){vPst('vPipe',x-1.6,B.h,-1.4,.11,.9,iron);vB('vIron',x-1.6,B.h+.9,-1.4,.32,.04,.32,0,iron);}
 /* the dung-cake stack against the west end, under a hide over two poles; the water butt by the east door */
 for(let j=0;j<7;j++)for(let i=0;i<5;i++)kput('xDisc',[-B.w/2-.45,.06+j*.12,-1.4+i*.62+(j%2)*.12],null,[.24,.1,.24],dung);
 for(const z of[-2,1.4])vPst('vPost',-B.w/2-.95,0,z,.05,1.3,timD);kput('vClothB',[-B.w/2-.55,1.25,-.3],qEuler(0,0,-.35),[1.0,.03,3.6],hide);
 vnBarrel(B.doors[1]+1.3,0,B.d/2+.7,.36,.85,tim);
 /* v 1 the lean-to on the east end for the boots and the felt coats */
 if(V===1){const lk=xnWall(B.w/2+1.1,0,0,2.2,2.0,4.0,0,rub,'stone');xnFlatRoof(B.w/2+1.1,2.0,0,2.2*lk,4.0*lk,0,rub,{parapet:.2});
  vnDoor(B.w/2+1.1,0,2.0*.99,0,.8,1.7,'vWood',tim,timD,false);}
 xwFlags([-B.w/2,B.h+1.4,B.d/2-.4],[B.w/2,B.h+1.4,B.d/2-.4],12);
 xnSkipRng((3)*4);}
XA.def({key:'xa_mine_bunkhouse',name:'Mine bunkhouse',family:'Works',tags:{type:['industry'],wealth:'poor',lit:false},w:22,d:9,h:5,fw:20,fd:8,nv:2,build:buildXaMineBunkhouse});

/* ---------------------------------------------------------------- the rooms: the set 'xanadu-mine-works'
   One item per def that has a room, written from the blocks the builders draw (XMW_CLEANUP, XMW_SEARCH, XMW_BUNK above), as
   80g writes the forts' and kits/interiors/sets/xanadu.js the kit's other buildings: each a battered xnWall block planned
   INSET (the storey on the top of the block's batter, xnBatterK; the doors drawn on its outer faces moved in onto it), so the
   Vernacular's auto bodies (kits/iziz-vernacular 69e6) draw it hollow round the room on a page with the interiors on (Xanadu's
   ?interiors=1, the hollow Godot kit packs). The stamp mill's batteries and tables and the sorting shed's benches are open:
   only their closed rooms are planned. Room kinds from kits/interiors/src/30-programs.js (GOLD-PROPS-SCOPE.md, 2026-12-07). */
function xmwInset(c,id,doors,program,o){const R3=v=>Math.round(v*1000)/1000,k=xnBatterK(c.w,c.h,c.d),w=c.w*k,d=c.d*k,cx=c.x==null?0:c.x,cz=c.z==null?0:c.z;
 const P=[cx-w/2,cx+w/2,cz-d/2,cz+d/2];
 const D=doors.map(at=>{const x=at[0],z=at[1],onX=Math.abs(Math.abs(x-cx)-c.w/2)<Math.abs(Math.abs(z-cz)-c.d/2);
  return{at:onX?[R3(x<cx?P[0]:P[1]),R3(Math.max(P[2]+.6,Math.min(P[3]-.6,z)))]:[R3(Math.max(P[0]+.6,Math.min(P[1]-.6,x))),R3(z<cz?P[2]:P[3])],w:at[2]==null?.9:at[2]};});
 return Object.assign({id,poly:[[P[0],P[2]],[P[1],P[2]],[P[1],P[3]],[P[0],P[3]]].map(p=>[R3(p[0]),R3(p[1])]),y:0,levels:[{h:c.h}],wall:.45,roof:'flat',
  doors:D,program,inset:true},o||{});}
const XMW_IX=[
 {key:'xa_stamp_mill',name:'Stamp mill',culture:'xanadu',wealth:.2,types:['industry'],lot:[24,22],
  bodies:[xmwInset(XMW_CLEANUP,'cleanup',[[XMW_CLEANUP.x,XMW_CLEANUP.z-XMW_CLEANUP.d/2]],['mill_floor'],{windows:false})],
  note:'the clean-up house by the strakes: the blankets\' wash settled and the concentrate sealed under lock; the batteries and the tables are open'},
 {key:'xa_sorting_shed',name:'Sorting shed',culture:'xanadu',wealth:.2,types:['industry'],lot:[30,11],
  bodies:[xmwInset(XMW_SEARCH,'search',[[XMW_SEARCH.x-XMW_SEARCH.w/2,XMW_SEARCH.z]],['mine_searching_house'],{windows:false})],
  note:'the searching house in the east bay; the shed and its benches are open'},
 {key:'xa_mine_bunkhouse',name:'Mine bunkhouse',culture:'xanadu',wealth:.2,types:['industry'],lot:[22,9],
  bodies:[xmwInset(XMW_BUNK,'bunks',XMW_BUNK.doors.map(x=>[x,XMW_BUNK.d/2]),['mine_bunkhouse','mine_bunkhouse'],{windows:false})],
  note:'two rooms of bunks, a door each; no planned windows (the builder\'s two shuttered ones are on the front, and the planner\'s four a room left no 2.6 m of wall for the bunk tier); the v 1 lean-to (boots and coats) is not planned'}];
if(typeof KratorInteriors!=='undefined'&&KratorInteriors.sets&&!KratorInteriors.sets.byName['xanadu-mine-works'])
 KratorInteriors.sets.add({set:'xanadu-mine-works',title:'Xanadu: the mines\' works (88l)',culture:'xanadu',items:XMW_IX});

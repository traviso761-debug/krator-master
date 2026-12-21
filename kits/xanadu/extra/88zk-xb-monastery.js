/* ================================================================= THE BLACK NINTH: the monastery of the Ninth Spoke (PLAN-BANDITS.md XB3)
   [draw]. Travis, 2026-12-14: "we can widen the base too. let's give them a proper ninja stronghold/monastery/dojo". The Tower of
   the Ninth Spoke (88zgt) stands at the back of a walled compound: a battered curtain of dry-laid basalt, crenellated, black-banded,
   square bastions at its corners, the gatehouse (xb_mgate) in its front; inside, round a court of beaten earth, the dojo (the Hall of the
   Withheld Storm, the practice hall the Violet Storm's Orders keep, here long and two-storeyed with a gallery over its floor), the
   ronin's range (a two-storey row of cells, a rope gallery along its upper storey, drawn up at night), the practice court
   (xb_court), the wheel house (xb_wheelhouse, its wheel turned widdershins), the cistern and the rope frame; the hidden door
   (xb_hidden) in the back corner is the way out the Abbot keeps. Every door is a shut leaf, every window shuttered (Travis,
   2026-12-10: no black voids).
     xa_xb_monastery   o.v (the tower's seed), o.stage ('shattered' soots the walls). MONASTERY {W, D, wallH, tower {x, z}}: the
                       compound's size, about its centre on the ground, front +z.
   Seeds 36481-36489. */
const XB_MONASTERY={W:104,D:140,wallH:7.2,wallT:2.2,bast:9,bastH:11};
function xbCrenel(x0,x1,z0,z1,y,c){/* merlons along a wall top from (x0, z0) to (x1, z1) */
 const L=Math.hypot(x1-x0,z1-z0),n=Math.max(2,Math.floor(L/1.7)),ry=Math.atan2(x1-x0,z1-z0)+Math.PI/2;
 for(let i=0;i<n;i++){const t=(i+.5)/n;vB('xbBasB',x0+(x1-x0)*t,y,z0+(z1-z0)*t,.9,.9,.7,ry,c);}}
function xbCurtain(x,z,len,along,c,M){/* a curtain wall: along 'x' (a front or back run) or 'z' (a side run), centred at (x, z) */
 /* battered across its thickness only (xbWallZ), its ends plumb: a run butts into the bastion or gate tower it meets with no gap at the top */
 const h=M.wallH,t=M.wallT,k=.8;kput('xbWallZ',[x,0,z],along==='x'?null:qEuler(0,Math.PI/2,0),[len,h,t],c||null);
 const tw=along==='x'?len:t*k,td=along==='x'?t*k:len;vB('xbFlagB',x,h,z,tw,.2,td,0,c);
 vB('xPaint',x,h-.9,z,tw+.04,.6,td+.04,0,XB_COL.black);vB('xPaint',x,h-.98,z,tw+.08,.08,td+.08,0,XB_COL.violet);
 if(along==='x')for(const s of[-1,1])xbCrenel(x-len/2,x+len/2,z+s*(t*k/2-.35),z+s*(t*k/2-.35),h+.2,c);
 else for(const s of[-1,1])xbCrenel(x+s*(t*k/2-.35),x+s*(t*k/2-.35),z-len/2,z+len/2,h+.2,c);}
function xbBastion(x,z,c,M){const b=M.bast,k=xbWall(x,0,z,b,M.bastH,b,0,c,'basalt'),tb=b*k;
 vB('xPaint',x,M.bastH-1.0,z,tb+.04,.7,tb+.04,0,XB_COL.black);vB('xbFlagB',x,M.bastH,z,tb,.25,tb,0,c);
 for(const s of[-1,1]){xbCrenel(x-tb/2,x+tb/2,z+s*(tb/2-.35),z+s*(tb/2-.35),M.bastH+.25,c);xbCrenel(x+s*(tb/2-.35),x+s*(tb/2-.35),z-tb/2+.7,z+tb/2-.7,M.bastH+.25,c);}
 /* the arrow slits, shuttered, on the two outer faces */
 for(let y=2.4;y<M.bastH-2;y+=3.2){vnWin(x,y,z+(z>0?1:-1)*(b/2*(1-(1-k)*y/M.bastH))+(z>0?.02:-.02),z>0?0:Math.PI,.3,1.0,'shut','xbJunB',XB_COL.jun,false);}
 xnFlagpole(x,M.bastH+.25,z,4.2,XB_COL.black);}

/* the dojo: the Hall of the Withheld Storm. A long two-storey hall, its ground storey basalt with three leaf doors onto the court,
   its upper storey limewashed with Tibetan windows (crimson lacquer shutters) over the practice floor's gallery, the black band,
   a flat roof with a parapet; (x, z) its centre, ry the way its doors face */
/* the hollow context (the interiors on, 69e: targets/bandits/89z-rows.js) for a standing piece: a shattered monastery's stay solid */
function xbPieceHollow(burnt){const C=VERN.cur;return !burnt&&C&&C.hollow&&typeof vnBody==='function'&&typeof KratorInteriors!=='undefined'?C:null;}
/* a door or window of the parts table at a point on a face (88zf's closers): the surround one plate behind it on a solid wall, its
   jambs, head and sill on a hollow one (the opening clear through) */
function xbOpeningAt(x,y,z,ry,part){const P=XBMOD.PARTS[part],w=P.w,h=P.h;
 if(typeof vnFaceOf==='function'&&vnFaceOf(x,y,z,ry)){for(const[du,dy,bw,bh]of[[-(w/2+.105),-.17,.21,h+.34],[w/2+.105,-.17,.21,h+.34],[0,h,w,.17],[0,-.17,w,.17]]){
   const s=loc(x,z,du,-.04,ry);vB('xPaint',s[0],y+dy,s[1],bw,bh,.16,ry,XB_COL.black);}}
 else{const s=loc(x,z,0,-.04,ry);vB('xPaint',s[0],y-.17,s[1],w+.42,h+.34,.16,ry,XB_COL.black);}
 xbPart(part,x,y,z,ry);}

/* the dojo, the Hall of the Withheld Storm (a def of its own, xa_xb_dojo, front +z): a basalt ground storey, its floor the training
   floor, three plank doors; a washed upper storey with lacquered Tibetan windows; a flat roof with a parapet, the black band under it.
   Hollow (XB4): the two storeys as 69e bodies round the item's planned rooms (three training halls and their store below; three
   dormitories, the master's study and a store above, an inside stair), drawn and counted as the houses are (88zg xbHollowEnd). */
const XB_DOJO={W:34,D:14,hs:[4.2,3.6]};
function xbDojoItem(stage){const M=XB_DOJO,ST=XBMOD.storeysOf({W:M.W,D:M.D,hs:M.hs,plinth:0}),t=XBMOD.WALL_T,S=XBMOD.SLAB,R=v=>Math.round(v*1000)/1000,rect=(w,d)=>[[-w/2,-d/2],[w/2,-d/2],[w/2,d/2],[-w/2,d/2]].map(p=>p.map(R));
 return{key:'xb_dojo_'+stage,name:'the dojo, the Hall of the Withheld Storm ('+stage+')',set:'xbandit',culture:'xanadu',wealth:.55,types:['military'],residence:false,lot:[M.W+2,M.D+2],rooms:[],
  bodies:[{id:'dojo',poly:XBMOD.levelPoly(ST,0),y:0,levels:ST.map((q,i)=>({h:R(i===ST.length-1?q.h-.05:q.h-S),poly:XBMOD.levelPoly(ST,i)})),wall:t,slab:S,roof:'flat',
   doors:[-10,0,10].map(u=>({at:[u,R(ST[0].dt/2)],w:XBMOD.PARTS.plank_door.w,to:'street'})),program:[['hall','store','hall','hall'],['dormitory','dormitory','study','dormitory','store']]}]};}
function buildXbDojo(G,o){reseed(36491+(o.v|0));const M=XB_DOJO,W=M.W,D=M.D,h0=M.hs[0],h1=M.hs[1],stage=o.stage||'established',burnt=stage==='shattered';
 const c=xbSoot(XB_COL.stone,{style:{burnt}}),cw=xbSoot(XB_COL.wash,{style:{burnt}}),HC=xbPieceHollow(burnt),BODS=[],item=HC?xbDojoItem(stage):null;
 G.userData.xbdojo={stage};let k0,k1;
 if(HC){HC.hollow.length=0;const ST=XBMOD.storeysOf({W,D,hs:M.hs,plinth:0}),t=XBMOD.WALL_T;k0=ST[0].k;k1=ST[1].k;
  BODS.push(vnBody('xbBasB',0,0,0,W,h0,D,0,c,{t,k:1-k0,floor:'xbFlagB',floorC:XB_COL.white}),vnBody('xWashB',0,h0,0,ST[1].w,h1,ST[1].d,0,cw,{t,k:1-k1,floor:false}));
  xbFloorRing(h0-XBMOD.SLAB,XBMOD.SLAB,ST[1].w-2*t+.06,ST[1].d-2*t+.06,XBMOD.levelPoly(ST,1),t,XB_COL.jun);}
 else{k0=xbWall(0,0,0,D,h0,W,Math.PI/2,c,'basalt');k1=xbWall(0,h0,0,D*k0,h1,W*k0,Math.PI/2,cw,'wash');}   /* drawn turned: the wedge's long side along x */
 const w1=W*k0,d1=D*k0,top=h0+h1,tw=w1*k1,td=d1*k1;
 if(HC)xbRing('xPaint',top-.85,.7,tw+.05,td+.05,tw-.6,td-.6,XB_COL.black);else vB('xPaint',0,top-.85,0,tw+.05,.7,td+.05,0,XB_COL.black);
 xnFlatRoof(0,top,0,tw,td,0,c,{parapet:.7});
 /* the doors (three, onto the court) and the windows over them */
 for(const u of[-10,0,10])xbOpeningAt(u,0,HC?D/2+.06:D/2*(1-(1-k0)*.25)+.06,0,'plank_door');
 for(const u of[-13,-8,-3,3,8,13])xnTibWin(u,h0+1.1,d1/2*(1-(1-k1)*.5)+.06,0,1.0,1.2,'shut',xC(0xa8302a),{valC:XB_COL.violet});
 /* the name board over the middle door: the Withheld Storm, the sword point down */
 const bz=D/2*(1-(1-k0)*.85)+.12;vB('xPaint',0,h0-1.0,bz,3.2,.7,.06,0,XB_COL.black);vB('xPaint',0,h0-.92,bz,.08,.55,.08,0,XB_COL.violet);
 vnReg('the dojo, the Hall of the Withheld Storm',0,0,W/2,top+1);
 if(HC)xbHollowEnd(HC,{interior:item},BODS);}
XA.def({key:'xa_xb_dojo',name:'the dojo, the Hall of the Withheld Storm',family:'Black Ninth - the monastery',tags:{type:['military'],wealth:'civic',lit:false},
 w:XB_DOJO.W+2,d:XB_DOJO.D+4,h:9,fw:XB_DOJO.W+1,fd:XB_DOJO.D+1,nv:1,build:buildXbDojo});

/* the ronin's range (a def of its own, xa_xb_range, o.n cells, front +z): a two-storey row of cells, a door and a slit to each cell
   below, a door and a shuttered window above onto the rope gallery along the upper storey's foot (its ladders hang from it, drawn
   up at night). Hollow (XB4): the two storeys as 69e bodies, the cells as explicit rooms (each cell's own door, a cottage below
   and a dormitory above: one ronin's household a cell), split by plumb partitions, the floor between the storeys a slab. */
const XB_RANGE={cw:4.4,D:7,h0:3.0,h1:2.8,part:.3};
function xbRangeCells(n,wHead,t){const P=XB_RANGE.part,x0=-(wHead/2-t),cw=(wHead-2*t)/n,R=v=>Math.round(v*1000)/1000;const out=[];
 for(let i=0;i<n;i++){const a=x0+cw*i+(i?P/2:0),b=x0+cw*(i+1)-(i<n-1?P/2:0);out.push({a:R(a),b:R(b),u:R((a+b)/2)});}return out;}
function xbRangeItem(n,stage){const X=XB_RANGE,W=n*X.cw,ST=XBMOD.storeysOf({W,D:X.D,hs:[X.h0,X.h1],plinth:0}),t=XBMOD.WALL_T,R=v=>Math.round(v*1000)/1000,rooms=[];
 ST.forEach((q,s)=>{const dz=R(q.dt/2-t);for(const[i,c]of xbRangeCells(n,q.wt,t).entries())
  rooms.push({id:'cell_'+s+'_'+i,kind:s?'dormitory':'cottage',level:s,poly:[[c.a,-dz],[c.b,-dz],[c.b,dz],[c.a,dz]],y:s?R(q.y):.02,h:R(s?q.h-.05:q.h-XBMOD.SLAB-.02),
   doors:[{at:[R(c.u-.6),dz],w:XBMOD.PARTS.plank_door.w,to:'street'}]});});
 return{key:'xb_range_'+n+'_'+stage,name:'the ronin\'s range ('+n+' cells, '+stage+')',set:'xbandit',culture:'xanadu',wealth:.35,types:['multi-family dwelling'],residence:true,units:n,lot:[W+2,X.D+3],bodies:[],rooms};}
function buildXbRange(G,o){reseed(36495+(o.v|0));const X=XB_RANGE,n=o.n||8,cw=X.cw,W=n*cw,D=X.D,h0=X.h0,h1=X.h1,stage=o.stage||'established',burnt=stage==='shattered';
 const c=xbSoot(XB_COL.stone,{style:{burnt}}),HC=xbPieceHollow(burnt),BODS=[],t=XBMOD.WALL_T;G.userData.xbrange={stage,n};
 const ST=XBMOD.storeysOf({W,D,hs:[h0,h1],plinth:0}),k0=ST[0].k,k1=ST[1].k;
 if(HC){HC.hollow.length=0;BODS.push(vnBody('xbBasB',0,0,0,W,h0,D,0,c,{t,k:1-k0,floor:'xbFlagB',floorC:XB_COL.white}),vnBody('xbBasB',0,h0,0,ST[1].w,h1,ST[1].d,0,c,{t,k:1-k1,floor:false}));
  /* the floor between the storeys, and each storey's partitions between its cells (plumb, inside the head's outline) */
  vB('xbJunB',0,h0-XBMOD.SLAB,0,ST[1].w-2*t+.06,XBMOD.SLAB,ST[1].d-2*t+.06,0,XB_COL.jun);
  ST.forEach((q,s)=>{const cs=xbRangeCells(n,q.wt,t),hh=s?q.h:q.h-XBMOD.SLAB;for(let i=0;i+1<cs.length;i++)vB('xbBasB',(cs[i].b+cs[i+1].a)/2,q.y,0,X.part,hh,q.dt-2*t+.04,0,c);});}
 else{xbWall(0,0,0,D,h0,W,Math.PI/2,c,'basalt');xbWall(0,h0,0,D*k0,h1,W*k0,Math.PI/2,c,'basalt');}
 const top=h0+h1,tw=W*k0*k1,td=D*k0*k1;vB('xbJunB',0,top,0,tw+.1,.12,td+.1,0,XB_COL.jun);vB('xbTurfB',0,top+.12,0,tw+.2,.2,td+.2,0,XB_COL.white);
 /* the openings, a cell's on each storey: below its door and slit, above its door onto the gallery and its window */
 const g0=XBMOD.storeysOf({W,D,hs:[h0,h1],plinth:0});
 for(const[s,q]of g0.entries()){const cs=xbRangeCells(n,q.wt,t),fz=(dy,f)=>(HC?q.d/2*(1-(1-q.k)*dy/q.h):q.d/2*(1-(1-q.k)*f))+.06;
  cs.forEach((c0,i)=>{const y=q.y+(s?.02:0);   /* an upper sill 2 cm over the storey's foot: on its own body's face, not the head of the one below */
   xbOpeningAt(c0.u-.6,y,fz(0,s?.05:.3),0,!s&&i%3===2?'felt_hanging':'plank_door');
   if(!s)xbOpeningAt(c0.u+1.0,y+1.0,fz(1.0,.4),0,'slit_shutter');else xnTibWin(c0.u+1.05,y+.9,fz(.9,.5),0,.8,1.0,'shut',xC(0x4a3a2a),{valC:XB_COL.black});});}
 /* the gallery: planks on beams from the ground storey's head out past its foot, a rope rail, two ladders hanging */
 const gz0=D*k0/2,gz1=D/2+1.0;vB('xbJunB',0,h0-.12,(gz0+gz1)/2,W*k0,.12,gz1-gz0,0,XB_COL.jun);
 for(let i=0;i<=8;i++)vB('xbJunB',-W*k0/2+.2+i*(W*k0-.4)/8,h0-.32,(gz0+gz1)/2,.14,.2,gz1-gz0,0,XB_COL.jun);
 kput('vRope',[W*k0/2-.1,h0+.95,gz1-.05],qEuler(0,0,Math.PI/2),[.03,W*k0-.2,.03],xC(0x6a5a48));
 for(const u of[-W*k0/2+.6,W*k0/2-.6])kput('vRope',[u,.15,gz1],null,[.03,h0-.3,.03],xC(0x6a5a48));
 vnReg('the ronin\'s range ('+n+' cells)',0,0,W/2,top+.5);
 if(HC){vnHollowFlush(HC);const item=xbRangeItem(n,stage);vnIxStructure(HC,item);const K=xbDoorCut();
  /* each cell's door against the openings on its storey's front */
  for(const r of item.rooms){const b=BODS[r.level],d=r.doors[0];K.planned++;
   if(b.ops.some(o=>o.door&&o.face===0&&Math.abs(o.u-d.at[0])<=.3))K.cut++;else{K.uncut++;if(K.first.length<12)K.first.push({key:item.key,door:r.id,at:d.at,why:'no door drawn in the range front'});}}
  HC.hollow.length=0;}}
XA.def({key:'xa_xb_range',name:'the ronin\'s range',family:'Black Ninth - the monastery',tags:{type:['military'],wealth:'poor',lit:false},
 w:8*XB_RANGE.cw+2,d:XB_RANGE.D+4,h:7,fw:8*XB_RANGE.cw+1,fd:XB_RANGE.D+2,nv:1,build:buildXbRange});

/* the monastery's gatehouse: two battered towers taller than the curtain (wallH + 2.8) and deeper than it (they stand proud of both
   faces), the front runs buried to the towers' centres; between them the passage under a juniper lintel and a basalt walk at the
   curtain's height, double leaf doors on both faces, merlons, slits and the black band. xb_gate (the camps' gate) is unchanged */
const XB_MGATE={x:5,tw:5,td:5,pass:5,doorW:3.6,doorH:3.8};
xbFixDef('xb_mgate','the Black Ninth monastery gatehouse','military',16,6,10,(o,c)=>{
 const M=XB_MONASTERY,G=XB_MGATE,H=M.wallH+2.8;
 for(const s of[-1,1]){const x=s*G.x,k=xbWall(x,0,0,G.tw,H,G.td,0,c,'basalt'),tw=G.tw*k,td=G.td*k;
  vB('xPaint',x,H-1.0,0,tw+.04,.7,td+.04,0,XB_COL.black);vB('xPaint',x,H-1.08,0,tw+.08,.08,td+.08,0,XB_COL.violet);
  vB('xbFlagB',x,H,0,tw,.25,td,0,c);
  for(const f of[-1,1]){xbCrenel(x-tw/2,x+tw/2,f*(td/2-.35),f*(td/2-.35),H+.25,c);xbCrenel(x+f*(tw/2-.35),x+f*(tw/2-.35),-td/2+.7,td/2-.7,H+.25,c);}
  /* the slits on the outer face, shuttered (the face leans in with the batter) */
  for(const y of[2.6,5.8])vnWin(x,y,G.td/2*(1-(1-k)*y/H)+.02,0,.3,1.0,'shut','xbJunB',XB_COL.jun,false);
  xnFlagpole(x,H+.25,0,3.6,XB_COL.black);}
 /* the passage: paving, the lintel, the walk over it at the curtain's height with its merlons both sides */
 const pw=2*G.x-G.tw*.8,pd=M.wallT+.6;vB('xbFlagB',0,0,0,pw+.4,.2,G.td,0,c);
 vB('xbJunB',0,G.doorH+.2,0,pw+.4,.35,pd,0,XB_COL.jun);vB('xbBasB',0,G.doorH+.55,0,pw+.4,M.wallH-G.doorH-.55,pd,0,c);
 vB('xPaint',0,M.wallH-.9,0,pw+.44,.6,pd+.04,0,XB_COL.black);vB('xbFlagB',0,M.wallH,0,pw+.4,.2,pd,0,c);
 for(const f of[-1,1])xbCrenel(-pw/2,pw/2,f*(pd/2-.35),f*(pd/2-.35),M.wallH+.2,c);
 xnDoorway(0,.2,pd/2,0,G.doorW,G.doorH,{c:xC(0x4a3628),double:true});xnDoorway(0,.2,-pd/2,Math.PI,G.doorW,G.doorH,{c:xC(0x4a3628),double:true});});

function xbMonasteryDraw(o){const M=XB_MONASTERY,v=o.v|0,stage=o.stage||'established',c=xbSoot(XB_COL.stone,{style:{burnt:stage==='shattered'}});
 const W=M.W,D=M.D,G=XB_MGATE,gin=G.x;   /* the front runs end at the gate towers' centres, buried in them */
 /* the curtain: the back and the sides whole, the front in two runs either side of the gate. Every run reaches a quarter of a
    bastion into it, past the bastion's battered top face, so no gap opens where they meet */
 const ov=M.bast/4;xbCurtain(0,-D/2,W-M.bast+2*ov,'x',c,M);for(const s of[-1,1])xbCurtain(s*W/2,0,D-M.bast+2*ov,'z',c,M);
 const out=W/2-M.bast/2+ov,run=out-gin;for(const s of[-1,1])xbCurtain(s*(gin+run/2),D/2,run,'x',c,M);
 for(const sx of[-1,1])for(const sz of[-1,1])xbBastion(sx*W/2,sz*D/2,c,M);
 xnSub('xb_mgate',0,0,D/2,0,{stage});
 /* the tower at the back, its stair onto the court */
 const TD=VERN.defs.xa_xb_tower,tz=-D/2+M.wallT+TD.d/2+1;xnSub('xa_xb_tower',0,0,tz,0,{v,stage});
 const court0=tz+TD.d/2;   /* the court: from the tower's front to the gate */
 /* the dojo along the east wall, the ronin's range along the west, both facing the court */
 xnSub('xa_xb_dojo',W/2-M.wallT-9,0,court0+(D/2-court0)*.48,-Math.PI/2,{stage});
 xnSub('xa_xb_range',-W/2+M.wallT+5,0,court0+(D/2-court0)*.48,Math.PI/2,{stage,n:8});
 /* the works in the back court either side of the tower (88zl; Travis, 2026-12-14: "we can add storerooms and logistics /
    maintenance buildings ... too"): the kitchen and mess hall and the stables against the west wall, the storehouses and the forge
    against the east, each facing the tower */
 {const xw=-W/2+M.wallT+1,xe=W/2-M.wallT-1,B=XB_WORKS;
  xnSub('xa_xb_kitchen',xw+B.kitchen.D/2,0,-34,Math.PI/2,{stage});xnSub('xa_xb_stables',xw+B.stables.D/2,0,-1,Math.PI/2,{stage});
  xnSub('xa_xb_stores',xe-B.stores.D/2,0,-30,-Math.PI/2,{stage});xnSub('xa_xb_forge',xe-B.forge.D/2,0,-2,-Math.PI/2,{stage});}
 /* the yard's pieces */
 xnSub('xb_court',0,0,court0+(D/2-court0)*.45,0,{stage});
 xnSub('xb_wheelhouse',-16,0,court0+5,0,{stage});xnSub('xb_cistern',16,0,court0+5,0,{stage});
 xnSub('xb_ropes',-W/2+M.wallT+6,0,-D/2+M.wallT+10,Math.PI/2,{stage});
 xnSub('xb_hidden',W/2-M.wallT-6,0,-D/2+M.wallT+6,-Math.PI/2,{stage});
 vnReg('the monastery of the Ninth Spoke',0,0,Math.max(W,D)/2,M.bastH);}
function buildXbMonastery(G,o){reseed(36481+(o.v|0));G.userData.xbmonastery={stage:o.stage||'established',v:o.v|0};xbMonasteryDraw(o);}
XA.def({key:'xa_xb_monastery',name:'the monastery of the Ninth Spoke',family:'Black Ninth - the monastery',tags:{type:['religious','military'],wealth:'civic',lit:false},
 w:XB_MONASTERY.W+XB_MONASTERY.bast+2,d:XB_MONASTERY.D+XB_MONASTERY.bast+8,h:58,fw:XB_MONASTERY.W+XB_MONASTERY.bast,fd:XB_MONASTERY.D+XB_MONASTERY.bast+6,nv:2,build:buildXbMonastery});

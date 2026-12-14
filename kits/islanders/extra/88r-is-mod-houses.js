/* ================================================================= ISLANDERS: modular houses, the drawer and the defs (88r)
   [draw]. ismDraw(H) draws an ISMOD record (88p) through the kit's own builders: iwHouse (the West's long houses, 50-iw-west.js)
   and ieHouse (Kautoa's towers, 60-ie-east.js) take the record's body, floor, roof and parts as their parameters; the toolkit
   (40-42) draws the rest (piles, decks, stairs, posts, horns, tombs, scrap). The record's room plan is the one truth: the
   drawer cuts each partition and its door where the plan puts them, and CURREC.ix = H.interior, so core/engine's
   91i-interiors.js plans, furnishes, lights and cuts away the same rooms (?interiors=1). Every planned door is a cut gap with a
   leaf in it (counted in KDOORCUT.islanders for the harness's doors-cut assert); every window is covered: a woven blind, a
   closed shutter, or on a rich house one or two panes (core/door glass). An abandoned house is a ruin watched by core/ruins
   (91z-is-mod-world.js). */
const ISM_RUINS=[];
const ISMK={drawn:[]};
function ismCut(n){const K=(globalThis.KDOORCUT=globalThis.KDOORCUT||{}),T=K.islanders||(K.islanders={planned:0,cut:0,uncut:0,first:[]});T.planned+=n;T.cut+=n;}
function ismCountDoors(H){if(H.state==='abandoned'||!H.interior)return;let n=0;for(const r of H.interior.rooms)n+=r.doors.length;ismCut(n);}
const ISM_GABLE_W={gablePlain:['planks',null],gableBand:['patGableW','patBand'],gableFull:['patGableW2','patGableW'],gableHorns:['patStory','patGableW']};
const ISM_FACADE_E={gablePlain:null,gableBand:'patWeave',gableFull:'patGableE',gableHorns:'patGableE2'};
const ISM_FIN_W={finNone:'none',finCarved:'figure',finSpike:'spike',finFigure:'figure',finHorns:'horns',finMoon:'moon'};
const ISM_FIN_E={finNone:'none',finCarved:'figure',finSpike:'figure',finFigure:'figure',finHorns:'horns',finMoon:'moon'};
function ismPatch(H){const lv=(ISMOD.PARTS[H.slots.scrap]||{}).level||0;let p=lv===2?1:lv===1?.35:0;if(H.state==='patched')p=Math.max(p,H.wealth==='rich'?0:.3);return p;}
function ismThatchCol(H){const S=H.style;const c=P(S.thatch);if(H.state==='worn'||H.state==='patched')return P('thatchP');return c;}
function ismWallMk(H){const p=ISMOD.PARTS[H.slots.walls];return p?p.mk:'bamboo';}
function ismWallCol(H){const mk=ismWallMk(H);if(mk==='carvedR')return P('woodD');if(mk==='planks')return P(H.style.wallCol==='woodL'?'woodL':'planks');
 if(mk==='mat'||mk==='bamboo')return P('bamboo');return P('planks');}
/* salvage per side, for a wall of scrap */
const ISM_SCRAP_MK={front:'reclaimed',back:'corrW',left:'tin',right:'tarp'};
function ismScrapCol(side){return side==='front'?P('planks'):side==='left'?P('tin'):side==='right'?P('tarpG'):P('rust');}
function ismPileOpts(H){const id=H.slots.piles;if(id==='pilesRough')return{pileMk:'wood',pileR:.11};if(id==='pilesCarved')return{pileMk:'carvedR',pileR:.2};
 if(id==='pilesDrums')return{pileMk:'wood',pileR:.1};return{pileMk:'tarred',pileR:.16};}
function ismStair(H){const s=H.slots.stair;return s==='logLadder'?'log':s==='ladder'?'ladder':'stair';}
/* the windows of one wall, as the builders' openings ({x, w, y, h}) in that wall's own coordinate */
function ismWin(x){return{x:ismR3(x),w:.7,y:.85,h:.8};}
function ismR3(v){return Math.round(v*1000)/1000;}
/* a window's cover in a wall drawn by isWalls(w, d, ...) in the current frame: side, the opening (wall coordinate), the part */
function ismCover(w,d,y0,side,q,part,H){const t=IS_T;const S={front:[0,d/2-t/2,0],back:[0,-d/2+t/2,PI],right:[w/2-t/2,0,PI/2],left:[-w/2+t/2,0,-PI/2]}[side];
 W(S[0],0,S[1],S[2],()=>{const sy=q.y||.85;
  if(part==='winPane'){if(typeof svPane==='function')svPane(q.x,y0+sy,0,0,q.w,q.h,{kind:'clear'});return;}
  if(part==='winShutter'){for(const s of [-1,1])box('planks',q.x+s*q.w/4,y0+sy,.005,q.w/2-.01,q.h,.04,P('planks'));box('wood',q.x,y0+sy+q.h*.5-.03,.03,q.w,.06,.03,P('woodD'));return;}
  box('mat',q.x,y0+sy,.01,q.w,q.h,.025,P('bamboo'));cyl('bamboo',q.x-q.w/2,y0+sy+q.h-.02,.04,.035,q.w,P('bamboo'),6);});}
/* the covers of a wall's windows; ids map to slots */
function ismCovers(w,d,y0,walls,H){for(const side in walls)for(const q of walls[side])if(q.win)ismCover(w,d,y0,side,q,H.slots['win.'+q.win]||'winBlind',H);}
/* the partitions of the plan in the house frame: walls with their doors (a leaf each, shared doors drawn once) */
function ismPartitions(H){const F=H.frame,plan=H.plan,mk=ismWallMk(H)==='carvedR'?'planks':ismWallMk(H),col=ismWallCol(H),T=IS_T,hx=F.bx/2-T,hz=F.bz/2-T;
 const dh=Math.min(F.doorH,F.wallH-.12),dw=.85,leafMk=H.wealth==='poor'?'mat':'planks',leafCol=H.wealth==='poor'?P('bamboo'):P('planks');
 for(const p of plan.parts){
  if(p.x!=null){const len=p.z1-p.z0,cz=(p.z0+p.z1)/2;   /* a wall across x (along z): its coordinate runs to -z (ry = PI/2) */
   const op=p.door!=null?[{x:ismR3(-(p.door-cz)),w:dw,h:dh,door:true}]:[];
   W(p.x,0,cz,PI/2,()=>isWall(len,F.fy,F.wallH,mk,col,op,{leafMk,leafCol,frame:P('woodD'),shut:false}));}
  else{const op=(p.doors||[]).map(x=>({x:ismR3(x),w:dw,h:dh,door:true}));
   W(0,0,p.z,0,()=>isWall(2*hx,F.fy,F.wallH,mk,col,op,{leafMk,leafCol,frame:P('woodD'),shut:false}));}}}

/* ---------------------------------------------------------------- what stands under and beside the house */
function ismUnder(H,x,z){const id=H.slots.under,F=H.frame,y=F.setting==='water'?F.water:0;
 svNoWalk(()=>{
  if(id==='pigPen'&&F.fy>1.2&&F.setting!=='water')svFaunaSocket('pig',x,0,z,PI*.7,{mode:'idle',sub:F.style});
  else if(id==='firewood')for(let i=0;i<3;i++)box('wood',x-.5+i*.5,0,z,.4,.5,1.2,P('woodD'));
  else if(id==='loomUnder')FURNISH('islander_common_loom',x,0,z,0,{setting:'outdoor'});
  else if(id==='netRack'){for(const s of [-1,1])pole('wood',[x+s*.9,y,z],[x+s*.9,y+1.6,z],.04,P('wood'),6);pole('wood',[x-.95,y+1.55,z],[x+.95,y+1.55,z],.03,P('wood'),5);
   box('rope',x,y+.5,z,1.7,1.0,.02,P('rope'));}
  else if(id==='canoeRack'){for(const s of [-1,1])box('wood',x+s*1.6,0,z,.3,.5,.9,P('woodD'));W(x,.5,z,PI/2,()=>ieHull(4.2,.32,.4,{stage:'done'}));}
  else if(id==='hullOnSlip'){for(const s of [-1,0,1])box('wood',x+s*1.6,0,z,.4,.45,1.2,P('woodD'));W(x,.45,z,PI/2,()=>ieHull(5.4,.5,.6,{stage:'ribs'}));}
  else if(id==='potShelf'){box('wood',x,.6,z,1.6,.06,.5,P('wood'));for(let i=0;i<4;i++)cyl('clay',x-.6+i*.4,.66,z,.14,.3,P('clay'),9,.1);cyl('earth',x+1.6,0,z,.6,.25,P('earth'),10);}
  else if(id==='carverBench'){box('wood',x,0,z,1.6,.5,.5,P('woodD'));isPou(x+1.2,0,z,1.6,.13,{mk:'carved',n:1});}
  else if(id==='farmTools'){FURNISH('job_winnowing_mat',x,0,z,.3,{setting:'outdoor'});}
  else if(id==='tradeGoods'){for(let i=0;i<3;i++)box('tarp',x-.6+i*.6,0,z,.55,.5,.55,P('tarpB'));cyl('clay',x+1.3,0,z,.22,.6,P('clay'),9,.12);}
  else if(id==='riceBarn')ismGranary(x,z,1.4,P('woodD'),'thatchW',H);});}
function ismGranary(x,z,s,col,th,H){W(x,0,z,0,()=>{isPiles(isSpan(-s*.75,s*.75,2),isSpan(-s*.75,s*.75,2),1.6,{r:.11,beams:false});
 for(const a of [-1,1])for(const b of [-1,1])cyl('wood',a*s*.75,1.3,b*s*.75,.28,.05,P('woodD'),10);
 isDeck(s*2,s*2,1.75,{col:P('planks'),beam:false});box('bamboo',0,1.75,0,s*1.7,1.1,s*1.7,P('bamboo'));
 isHip({hw:s*1.35,hd:s*1.35,eaveY:2.85,topY:2.85+s*1.9,topS:.2,topS2:.06,mk:'thatchR',col:P(th==='thatchW'?'thatchW':'thatchE'),th:.18});});}
function ismYard(H){const F=H.frame,L=H.lot,c=H.style.chirality,id=H.slots.yard,xo=c*(L.w/2-2.0),zb=-L.d/2+1.8;
 svNoWalk(()=>{
  if(id==='yardHearth'){for(let i=0;i<3;i++){const a=i/3*TAU;sph('stone',xo+Math.cos(a)*.25,.06,zb+Math.sin(a)*.25,.11,P('stone'),.7,6);}
   for(const s of [-1,1])pole('wood',[xo+1+s*.7,0,zb],[xo+1+s*.7,1.4,zb],.035,P('wood'),5);pole('wood',[xo+.25,1.38,zb],[xo+1.75,1.38,zb],.03,P('wood'),5);}
  else if(id==='yardGarden'){for(let i=0;i<3;i++)box('earth',xo,0,zb+i*.9-.9,1.8,.18,.6,P('earth'));for(let i=0;i<6;i++)sph('flag',xo-.6+(i%3)*.6,.3,zb-.9+Math.floor(i/3)*.9,.22,P('leaf'),.8,6);}
  else if(id==='yardGranary')ismGranary(xo,zb+.6,1.0,P('woodD'),F.style==='west'?'thatchW':'thatchE',H);
  else if(id==='yardBarns'){for(let k=0;k<3;k++)ismGranary(-L.w/2+3+k*3.2,zb+.4,1.0,P('woodD'),'thatchW',H);}
  else if(id==='yardTomb'||id==='yardTombs'){const z=H.layoutAt.tombZ,n=id==='yardTombs'?(F.rank>=3?3:2):1;
   for(let k=0;k<n;k++)isTomb((k-(n-1)/2)*3.2+(n===1?c*2.2:0),z,0,{s:id==='yardTombs'?1.1:.85,figures:id==='yardTombs'||F.rank>=2});}
  else if(id==='yardWater'){/* a walkway on posts from the stair out to the lot's front, a canoe tied at its end */
   const z0=F.bz/2+(F.style==='east'?(F.verFront||1):0)+1.6,z1=L.d/2-.4;if(z1>z0){const wz=(z0+z1)/2;
    for(const z of isSpan(z0,z1,Math.max(2,Math.ceil((z1-z0)/2)+1)))for(const s of [-1,1])pole('wood',[s*.55,0,z],[s*.55,F.fy-.06,z],.06,P('tarred'),6);}
   W(1.6,F.water,L.d/2-1.0,PI/2,()=>ieHull(3.8,.3,.36,{stage:'done'}));}});
 if(id==='yardWater'){const z0=F.bz/2+(F.style==='east'?(F.verFront||1):0)+1.6,z1=L.d/2-.4;if(z1>z0)isDeck(1.3,z1-z0,F.fy,{z:(z0+z1)/2,col:P('planks'),beam:false});}}
/* the water under a house in the shallows: a flat sheet at the water's height (not a floor) */
function ismWater(H){const F=H.frame,L=H.lot;if(F.setting!=='water')return;svNoWalk(()=>{box('plain',0,F.water-.02,0,L.w-.4,.02,L.d-.4,P('water'));
 box('sand',0,0,0,L.w-.2,.04,L.d-.2,P('sand'));});}
/* the scrap: tyres on the roof, drums beside, a tarp lean-to on the heaviest */
function ismScrap(H,roofY){const lv=(ISMOD.PARTS[H.slots.scrap]||{}).level||0,F=H.frame,c=H.style.chirality;if(!lv)return;
 svNoWalk(()=>{isDrum(c*(F.bx/2+1.2),0,F.bz/2-.4,{col:'drumB'});if(lv>=2){isDrum(-c*(F.bx/2+1.0),0,-F.bz/2+.6,{col:'drumR'});isScrapHeap(-c*(F.bx/2+1.6),F.bz/2+.8,PI/2);
  for(const k of [0,1])isTyre(c*(F.bx/2+1.9)+k*.2,k*.22,-F.bz/2+.2);}});}

/* ---------------------------------------------------------------- the West: iwHouse from the record */
function ismWest(H){const F=H.frame,S=H.style,plan=H.plan,gf=F.gableFront,L=gf?F.bz:F.bx,D=gf?F.bx:F.bz,po=ismPileOpts(H);
 const wallMk=ismWallMk(H),wallCol=ismWallCol(H),[gMk,band]=ISM_GABLE_W[H.slots.gable]||['planks',null];
 /* the openings in iwHouse's own frame. Not turned: front = world front. Turned (gable front): the right gable end is the
    world front (its coordinate = world x), the left end the world back (coordinate = -world x) */
 const walls={front:[],back:[],left:[],right:[]},frontSide=gf?'right':'front',backSide=gf?'left':'back';
 const toF=x=>gf?x:x,toB=x=>gf?-x:-x;
 for(const d of plan.doors)if(!d.inner)walls[frontSide].push({x:ismR3(toF(d.at[0])),w:F.doorW,h:F.doorH,door:true});
 for(const w of plan.windows){const q=ismWin(w.side==='front'?toF(w.x):toB(w.x));q.win=w.id;walls[w.side==='front'?frontSide:backSide].push(q);}
 /* keep a window off a doorway */
 for(const side in walls){const ds=walls[side].filter(q=>q.door);walls[side]=walls[side].filter(q=>q.door||!ds.some(d=>Math.abs(d.x-q.x)<(d.w+q.w)/2+.15));}
 const patch=ismPatch(H),col=ismThatchCol(H),R0=F.roof,wsx=s=>wallMk==='reclaimed'?ISM_SCRAP_MK[s]:wallMk;
 const fin=ISM_FIN_W[H.slots.finial]||'none';
 let roofTop=F.fy+F.wallH+(R0.ridgeH||2)+(R0.hornRise||0);
 iwHouse({L,D,floorY:F.fy,wallH:F.wallH,pileMk:po.pileMk,pileR:po.pileR,gableFront:gf,lean:F.lean,
  roof:Object.assign({},R0,{patch,col,mk:H.wealth==='poor'&&S.style==='west'&&!patch?'palm':undefined}),thatchKey:S.thatch,
  wallMk:wallMk==='reclaimed'?undefined:wallMk,wallCol,wallMkf:wallMk==='reclaimed'?wsx:undefined,wallColf:wallMk==='reclaimed'?ismScrapCol:undefined,
  band:band||undefined,bandH:band?.4:undefined,gableMk:gMk,gableCol:gMk==='planks'?P('planks'):undefined,
  front:walls.front,back:walls.back,left:walls.left,right:walls.right,doorX:walls[frontSide].length?walls[frontSide][0].x:0,
  stair:gf?'none':ismStair(H),stairW:H.slots.stair==='grandStair'?1.5:1.0,finial:fin,
  wings:F.wingL?{L:F.wingL}:undefined,porch:F.porch||undefined,pou:H.wealth==='rich'?'figure':undefined,
  extra:(rf,top)=>{
   if(gf){isNoCut(()=>{if(H.slots.stair==='ladder'||H.slots.stair==='logLadder')isLadder(L/2+.05,0,PI/2,F.fy,{});else isStair(L/2+.05,0,PI/2,0,F.fy,H.slots.stair==='grandStair'?1.4:1.0);});
    if(F.kind==='tongkonan'){const t=rf.R(1);isNoCut(()=>{isPou(t[0]-.6,0,0,t[1]-.5,.22,{mk:'carvedR',n:H.wealth==='rich'?5:4});for(let k=0;k<S.horns;k++)isHorns(t[0]-.6,2.6+k*.5,.24,0,1.35-k*.09);});}}
   if(H.slots.gable==='gableHorns')isNoCut(()=>{for(const s of [-1,1]){const t=rf.R(s);isHorns(t[0]*.92,top+.6,D/2+.15,0,1.0);}});
   ismCovers(L,D,F.fy,walls,H);}});
 return{roofTop};}

/* ---------------------------------------------------------------- Kautoa: ieHouse from the record */
function ismEast(H){const F=H.frame,S=H.style,plan=H.plan,po=ismPileOpts(H),wallMk=ismWallMk(H),wallCol=ismWallCol(H);
 const walls={front:[],back:[],left:[],right:[]};
 for(const d of plan.doors)if(!d.inner)walls.front.push({x:ismR3(d.at[0]),w:F.doorW,h:F.doorH,door:true});
 for(const w of plan.windows){const q=ismWin(w.side==='front'?w.x:-w.x);q.win=w.id;walls[w.side].push(q);}
 for(const side in walls){const ds=walls[side].filter(q=>q.door);walls[side]=walls[side].filter(q=>q.door||!ds.some(d=>Math.abs(d.x-q.x)<(d.w+q.w)/2+.15));}
 const deck=H.slots.deck,ver0=deck==='landing'?.3:deck==='verandaWrap'?Math.max(F.ver,1.3):F.ver,verFront=deck==='landing'?.9:F.verFront;
 const ver=ismClearVer(F.bx,ver0,walls.front.filter(q=>q.door).map(q=>q.x));
 const facade=walls.front.some(q=>q.door&&Math.abs(q.x)>.3)?null:ISM_FACADE_E[H.slots.gable],   /* ieHouse's facade panels flank a middle door only */
 patch=ismPatch(H),col=ismThatchCol(H);
 const r=ieHouse({w:F.bx,d:F.bz,floorY:F.fy,wallH:F.wallH,ver,verFront,pileR:po.pileR,
  roof:Object.assign({},F.roof,{patch,col,mk:'thatchR'}),towers:F.towers.length?F.towers:undefined,
  wallMk:wallMk==='reclaimed'?undefined:(wallMk==='planks'&&ISMOD.PARTS[H.slots.walls].woven?'planks':wallMk),wallCol,
  wallMkf:wallMk==='reclaimed'?(s=>ISM_SCRAP_MK[s]):undefined,wallColf:wallMk==='reclaimed'?ismScrapCol:undefined,
  front:walls.front,back:walls.back,left:walls.left,right:walls.right,
  facade:facade||undefined,towerFacade:H.wealth==='rich'&&F.rank>=2,posts:H.wealth==='poor'?'plain':'carved',hornPosts:H.slots.gable==='gableHorns'||H.slots.finial==='finHorns',
  finial:ISM_FIN_E[H.slots.finial]||'none',stair:ismStair(H),stairX:walls.front.length?walls.front[0].x:0,stairW:H.slots.stair==='grandStair'?1.8:1.2,
  extra:()=>{ismCovers(F.bx,F.bz,F.fy,walls,H);}});
 return{roofTop:r.towerTop};}

/* ieHouse spaces the front veranda's posts evenly across the deck (isSpan(-W2+.15, W2-.15, n), W2 = w/2 + ver): the side
   veranda's depth moves in 5 cm steps (wider first, then narrower; at most 50 cm either way, never under 25 cm) until no post
   stands within 0.75 m of a doorway's middle (tools/asbuilt found a post in front of doors) */
function ismClearVer(w,ver,doors){if(!doors.length)return ver;
 const clear=v=>{const W2=w/2+v,n=Math.max(2,Math.round(W2*2/2.6)+1);return !isSpan(-W2+.15,W2-.15,n).some(x=>doors.some(c=>Math.abs(x-c)<.75));};
 for(let k=0;k<=10;k++)for(const s of [1,-1]){const v=ver+s*k*.05;if(v>=.25&&clear(v))return ismR3(v);}
 return ver;}

/* ---------------------------------------------------------------- Hook: the hull house */
function ismHull(H){const F=H.frame,S=H.style,plan=H.plan,po=ismPileOpts(H),fy=F.fy,w=F.bx,d=F.bz,wh=F.wallH;
 isCutFloor(fy);
 isPiles(isSpan(-w/2+.25,w/2-.25,Math.max(2,Math.round(w/2.2)+1)),isSpan(-d/2+.25,d/2-.25,2),fy-IS_T,{r:po.pileR,mk:po.pileMk,col:P('tarred'),beamY:fy*.5});
 isDeck(w+.3,d+1.0,fy,{z:.35,col:P('planks')});
 const walls={front:[],back:[],left:[],right:[]};
 for(const dd of plan.doors)walls.front.push({x:ismR3(dd.at[0]),w:F.doorW,h:Math.min(F.doorH,wh-.08),door:true});
 for(const wi of plan.windows){const q=ismWin(wi.side==='front'?wi.x:-wi.x);q.win=wi.id;q.h=.6;walls[wi.side].push(q);}
 for(const side in walls){const ds=walls[side].filter(q=>q.door);walls[side]=walls[side].filter(q=>q.door||!ds.some(dd=>Math.abs(dd.x-q.x)<(dd.w+q.w)/2+.15));}
 const mk=ismWallMk(H);
 isWalls(w,d,fy,wh,mk==='reclaimed'?'reclaimed':mk,ismWallCol(H),{front:walls.front,back:walls.back,left:walls.left,right:walls.right,
  mkf:mk==='reclaimed'?(s=>ISM_SCRAP_MK[s]):undefined,colf:mk==='reclaimed'?ismScrapCol:undefined,frame:P('woodD'),shutMk:'planks',shutCol:P('planks')});
 ismCovers(w,d,fy,walls,H);
 /* the hull: an old boat turned keel up over the walls, its gunwales on the wall plates */
 const top=fy+wh,B=d/2+.35,dp=F.roof.hullH,L=w+1.6;
 WX(0,top+dp*.92,0,PI/2,PI,0,()=>ieHull(L,B,dp,{stage:'done'}));
 isNoCut(()=>{if(fy>.35){if(H.slots.stair==='logLadder')isLogLadder(walls.front[0].x,d/2+.9,0,fy);else isLadder(walls.front[0].x,d/2+.9,0,fy,{});}});
 return{roofTop:top+dp};}

/* ---------------------------------------------------------------- the compound (rich Kautoa): the house, its wall, granaries */
function ismCompoundExtras(H){const F=H.frame,Wl=F.wall,hw=Wl.hw,hd=Wl.hd,g=Wl.gate/2;
 isNoCut(()=>{for(const [x0,z0,x1,z1] of [[-hw,-hd,hw,-hd],[-hw,-hd,-hw,hd],[hw,-hd,hw,hd],[-hw,hd,-g,hd],[g,hd,hw,hd]]){const Lw=Math.hypot(x1-x0,z1-z0);
   W((x0+x1)/2,0,(z0+z1)/2,Math.atan2(x1-x0,z1-z0)-PI/2,()=>{box('coral',0,0,0,Lw+.6,Wl.h,.6,P('coral'));box('stone',0,Wl.h,0,Lw+.7,.14,.7,P('stone'));});}
  for(const s of [-1,1])isPou(s*(g+.4),0,hd+.3,3.0,.2,{mk:'carved',top:'figure'});
  for(const s of [-1,1])ismGranary(s*(hw-2.4),-hd+2.4,1.0,P('woodD'),'thatchE',H);});}

/* ---------------------------------------------------------------- the abandoned: piles, a deck, two walls, the roof fallen */
function ismRuin(H){const F=H.frame,w=F.bx,d=F.bz,fy=F.fy,po=ismPileOpts(H);
 isCutFloor(fy);
 if(fy>.35)isPiles(isSpan(-w/2+.25,w/2-.25,Math.max(2,Math.round(w/2.3)+1)),isSpan(-d/2+.25,d/2-.25,Math.max(2,Math.round(d/2.3)+1)),fy-IS_T,{r:po.pileR,mk:po.pileMk,col:P('tarred'),beamY:fy*.5});
 isDeck(w,d,fy,{col:P('planks'),beam:fy>.35});
 W(0,0,-d/2+IS_T/2,PI,()=>isWall(w,fy,F.wallH*.8,ismWallMk(H)==='reclaimed'?'reclaimed':ismWallMk(H),ismWallCol(H),[],{shut:false}));
 W(-w/2+IS_T/2,0,0,-PI/2,()=>isWall(d-2*IS_T,fy,F.wallH*.55,ismWallMk(H)==='reclaimed'?'tin':ismWallMk(H),ismWallCol(H),[],{shut:false}));
 /* the roof's thatch fallen in two sheets beside the house, each seated on its lowest edge */
 const c=H.style.chirality;
 for(const k of [0,1]){const a=.32+k*.12,sw=w*.7,sd=2.6,th=.22,yc=sd/2*Math.sin(a)+th/2*Math.cos(a)+.02;
  WX(c*(k?-1:1)*(w/2+1.6),yc,k?-d*.2:d*.25,k?.6:-.4,a,0,()=>box('thatch',0,-th/2,0,sw,th,sd,P('thatchP')));}
 return{roofTop:fy+F.wallH};}

function ismDraw(H){const F=H.frame,svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on,ab=H.state==='abandoned';
 ismWater(H);
 let out;
 if(ab)out=ismRuin(H);
 else if(F.kind==='hull')out=ismHull(H);
 else if(F.style==='west')out=ismWest(H);
 else{out=ismEast(H);if(F.kind==='compound')ismCompoundExtras(H);}
 if(!ab){ismPartitions(H);
  const barn=H.slots.under==='riceBarn',ux=H.style.chirality*(barn?F.bx/2+2.4:F.bx*.22),uz=-F.bz*(barn?.2:.1);   /* the rice barn stands beside the house: its roof would pierce the floor */if(F.fy>1.0&&F.setting!=='water')ismUnder(H,ux,uz);else if(F.setting==='water'&&H.slots.under!=='underNone')ismUnder(H,ux,uz);
  ismYard(H);ismScrap(H,(out&&out.roofTop)||F.fy+F.wallH+2);
  ismCountDoors(H);
  if(!svixOn&&H.interior)for(const r of H.interior.rooms){const x0=Math.min(...r.poly.map(p=>p[0])),x1=Math.max(...r.poly.map(p=>p[0])),z0=Math.min(...r.poly.map(p=>p[1])),z1=Math.max(...r.poly.map(p=>p[1]));
   if(r.kind==='living'||r.kind==='cottage')W((x0+x1)/2,0,(z0+z1)/2,0,()=>isFurnRoom(Math.max(1.6,x1-x0-.3),Math.max(1.6,z1-z0-.3),r.y,H.wealth,{beds:r.kind==='cottage'?1:0}));}}
 if(ab&&typeof CURREC!=='undefined'&&CURREC)ISM_RUINS.push({name:CURREC.name+' (abandoned)',x:CURREC.x,z:CURREC.z,ry:CURREC.ry,y:CURREC.y,w:H.lot.w,d:H.lot.d});
 ISMK.drawn.push({id:H.id,kind:F.kind,style:F.style,setting:F.setting,wealth:H.wealth,state:H.state,rooms:H.interior&&!H.interior.skip?H.interior.rooms.length:0});
 return out;}

/* the defs: one a style and wealth, and the shallows (lot sizes over 600 seeds of each, every state) */
const ISM_DEFS=[];
function ismMakeDef(style,wealth,seed,w,d,h,o0){o0=o0||{};const key='is-mod-'+style+'-'+wealth+(o0.suffix||'');ISM_DEFS.push(key);
 defBuilding({key,name:'Modular '+(style==='east'?'Kautoan':'West Islander')+' house ('+wealth+(o0.suffix?', '+o0.suffix.slice(1):'')+')',
  seed,cut:true,w,d,h,budget:ISMOD.CAP[wealth]+60000,front:{x:0,z:d/2,yaw:0},
  tags:{types:[wealth==='poor'?'dwelling-multi':'dwelling-single'],wealth,style,role:'dwelling'},
  note:'Modular Islander house on ISMOD (kits/islanders/PLAN-MODULAR-HOUSES.md): '+style+', '+wealth+'; frame, style and parts from the record; every door a leaf, every window covered; hollow rooms for kits/interiors',
  build(o){o=o||{};const v=o.v|0;
   const hs=o.seed!=null?o.seed:(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor?KMODHOUSE.seedFor(seed,v,0):KRAND.hash(seed,v,0));
   const Hh=o.house||ISMOD.house({wealth,style,seed:hs,id:key+'#'+v,state:o.state,frame:o.frame,setting:o.setting||o0.setting,scrap:o.scrap,hook:o.hook||o0.hook,trade:o.trade,rank:o.rank,bays:o.bays});
   if(typeof CURREC!=='undefined'&&CURREC){CURREC.ix=Hh.state==='abandoned'?{skip:'abandoned'}:Hh.interior;CURREC.ism=Hh;}
   ismDraw(Hh);}});}
if(typeof defBuilding==='function'&&typeof ISMOD!=='undefined'){
 ismMakeDef('west','poor',9601,22,20,9.5);
 ismMakeDef('west','middle',9602,24,24,13.5);
 ismMakeDef('west','rich',9603,36,30,17.5);
 ismMakeDef('east','poor',9604,17,17.5,9.5);   /* the lots hold every default house in every setting (over the water a walkway in front) */
 ismMakeDef('east','middle',9605,24,23.5,17);
 ismMakeDef('east','rich',9606,34,32,24);
 ismMakeDef('west','poor',9607,18,24,9.5,{suffix:'-water',setting:'water',hook:true});
}

/* ================================================================= PF-02 TEI LETE (THE RED TAILS): the cove's pieces and houses (88t)
   [draw]. kits/islanders/PLAN-SEA-ROVERS.md (K2). The ten kr_ pieces of the cove, the rover houses (an ISMOD record from KRMOD
   drawn by ismDraw, 88r, with the rovers' additions: the root skirt, the jack, the grafts in the Islanders' hand), the stick
   chart (KRMOD.chart's record drawn), and the whole cove laid from one KRMOD.cove record. Built on the kit's toolkit (40-43)
   and Kautoa's harbour (64: ieHull, iePile). No black voids: every door a plank leaf (isWall), every opening the chart house
   leaves on its sea side hung with a pandanus mat rolled half down, the cage a cane lattice with a lamp behind it.
   Water: the pieces stand on the sheet's flat ground; a piece that floats draws its own patch of creek (krWater). */
const KR_SEA=.8;                        /* the creek's surface on the sheet: above the flat ground, as ISMOD's houses over the water (ismWater) */
const KRK={drawn:[]};
function krWater(w,d,x,z){svNoWalk(()=>{box('plain',x||0,KR_SEA-.02,z||0,w,.02,d,P('water'));box('sand',x||0,0,z||0,w+.4,.04,d+.4,P('sand'));});}
/* a pandanus mat rolled half down over an opening w wide, from y0 up h (in the current frame, facing +z) */
function krMat(x,y0,h,w,z){box('patMat',x,y0+h*.5,z||0,w,h*.5,.03,P('bamboo'));cyl('mat',x-w/2,y0+h*.5-.05,(z||0)+.02,.07,w,P('bamboo'),8);
 beam('mat',[x-w/2,y0+h*.5,(z||0)+.03],[x+w/2,y0+h*.5,(z||0)+.03],.07,P('bamboo'),true,8);
 for(const s of [-1,1])beam('rope',[x+s*w*.35,y0+h,(z||0)+.04],[x+s*w*.35,y0+h*.5,(z||0)+.1],.012,P('rope'),true,4);}
/* the White Moon and Red Tail: a bamboo staff, a teal field, the white moon, a red tail streaming from under it */
function krJack(x,y,z,h){pole('bamboo',[x,y,z],[x,y+h,z],.045,P('bamboo'),6);
 W(x,y+h-.75,z,0,()=>{box('flag',.6,0,0,1.2,.7,.02,P('teal'));cyl('plain',.55,.35,.02,.2,.02,P('white'),16);beam('flag',[.55,.18,.03],[1.35,-.25,.03],.09,P('red'),false,4,.02);});}
/* prop roots round a footprint bx by bz: arched roots from the piles' height down into the mud beyond it */
function krRoots(bx,bz,n,reach,seed){const c=P('bark');for(let i=0;i<n;i++){const a=(i+.37*h3(i,seed,3))/n*TAU,ex=Math.cos(a),ez=Math.sin(a);
 const x0=ex*(bx/2+.2),z0=ez*(bz/2+.2),x1=ex*(bx/2+.2+reach),z1=ez*(bz/2+.2+reach),y0=1.1+.5*h3(i,seed,5);
 tube('logbark',t=>[lerp(x0,x1,t),y0*(1-t*t)+Math.sin(PI*t)*.35,lerp(z0,z1,t)],t=>{const r=.08*(1-.4*t);return [r,r];},8,5,c);}}
/* a stick chart in the frame's xz (laid flat) or hung (o.hang: in xy, facing +z) from a KRMOD.chart record */
function krStickChart(ch,x,y,z,ry,o){o=o||{};const hang=!!o.hang,s=o.s==null?1:o.s;
 const at=(px,pz)=>hang?[px*s,-pz*s,0]:[px*s,0,pz*s];
 W(x,y,z,ry,()=>{for(const L of ch.lattice)beam('bamboo',at(L[0][0],L[0][1]),at(L[1][0],L[1][1]),.008,P('bamboo'),true,4);
  for(const sw of ch.swells)for(let i=0;i<sw.length-1;i++)beam('bamboo',at(sw[i][0],sw[i][1]),at(sw[i+1][0],sw[i+1][1]),.007,P('woodL'),true,4);
  for(const p of ch.isles){const q=at(p.x,p.z);sph('plain',q[0],q[1],q[2]+(hang?.01:0),.018*s,P('shell'),.6,6);}
  for(const p of ch.wrecks){const q=at(p.x,p.z);sph('plain',q[0],q[1],q[2]+(hang?.01:0),.022*s,P('black'),.6,6);}
  for(const p of ch.shoals){const q=at(p.x,p.z);sph('plain',q[0],q[1],q[2]+(hang?.01:0),.012*s,P('coral'),.6,5);}});}
/* piles to a deck at y over a w x d platform (o.guard: rat-guard collars) */
function krPlatform(w,d,y,o){o=o||{};const xs=isSpan(-w/2+.2,w/2-.2,Math.max(2,Math.round(w/2.2)+1)),zs=isSpan(-d/2+.2,d/2-.2,Math.max(2,Math.round(d/2.2)+1));
 isNoCut(()=>{for(const x of xs)for(const z of zs){cyl('tarred',x,-.3,z,.13,y+.3-IS_T,P('tarred'),8);if(o.guard)cyl('wood',x,y-.75,z,.36,.05,P('woodD'),14);}});
 isCutFloor(y);isDeck(w+.3,d+.3,y,{col:P('planks'),beam:false});}

/* ---------------------------------------------------------------- the pieces */
/* the tag vocabulary has no outlaw type (core/tags/52): each piece takes the type of the work it does; the band is in the note */
const KR_TYPES={fence:['military'],store:['industry'],cages:['military'],forge:['industry'],berth:['infrastructure'],lookout:['military'],
 gate:['military','infrastructure'],tribute:['religious'],careen:['industry'],shrine:['religious']};
const KR_DEF=(key,seed,name,P0,tags,note,build)=>defBuilding({key,name,seed,cut:true,w:P0.w,d:P0.d,h:P0.h,budget:160000,
 front:tags.role==='fence'||tags.role==='store'?undefined:{x:0,z:P0.d/2,yaw:0},
 tags:Object.assign({types:KR_TYPES[tags.role]||['military'],wealth:'middle',style:'east',culture:'islander'},tags),note:'Tei Lete (PF-02): '+note,build});
if(typeof defBuilding==='function'&&typeof KRMOD!=='undefined'){
const KP=KRMOD.PIECES;
KR_DEF('kr-chart-house',9701,'Chart house (Tei Lete)',KP.kr_chart_house,{role:'fence'},
 'the Red Tails\' chart house and fence: stick charts of the outer reefs on the walls (a black shell for each drowned Tier 2 wreck), a chart laid on the table, the fence\'s chests; three walls and a plank door, the sea side hung with pandanus mats rolled half down',
 o=>{const y=1.5,w=7.4,d=5.4,h=2.6;krPlatform(w,d,y);
  isWalls(w,d,y,h,'bamboo',P('bamboo'),{front:[{x:-1.8,w:.9,h:1.9,door:true}],back:[],left:[],right:[],skip:['right']});
  for(const z of isSpan(-d/2+.2,d/2-.2,3))cyl('wood',w/2-.1,y,z,.1,h,P('woodD'),8);
  W(w/2-.05,0,0,PI/2,()=>{for(const zz of [-1.3,1.3])krMat(zz,y,h,2.4);});
  ieRoofE({hw:w/2+.8,hd:d/2+.8,eY:y+h,skirtH:1.1,skirtS:.55,towerH:2.2,towerS:.5,topSx:.24,topSz:.06,sq:6,th:.24,finial:'moon'});
  const ch=KRMOD.chart(9701+((o&&o.v)|0));
  for(const [k,xx] of [[0,-2.2],[1,0],[2,2.2]])krStickChart(KRMOD.chart(9711+k),xx,y+1.85,-d/2+.12,0,{hang:true});
  box('wood',.6,y,.2,1.8,.78,1.1,P('wood'));krStickChart(ch,.6,y+.8,.2,0,{s:.9});
  ieFurn([['generic_trade_bin',-2.6,y,-1.6,PI/2],['generic_storage_jar',-2.6,y,-.6,0],['generic_basket',2.4,y,1.6,0]]);
  krJack(-w/2-.3,y,d/2+.3,4.2);
  isLadder(-1.8,d/2+.35,0,y,{});});
KR_DEF('kr-store',9702,'Pile store (Tei Lete)',KP.kr_store,{role:'store'},
 'the take: a store on tarred piles with a rat-guard collar on each, spice in sacks, cloth in bolts, iron tools in chests; a plank door, no window',
 o=>{const y=1.9,w=5.6,d=3.8,h=2.2;krPlatform(w,d,y,{guard:true});
  isWalls(w,d,y,h,'planks',P('planks'),{front:[{x:0,w:.9,h:1.85,door:true}],back:[],left:[],right:[]});
  ieRoofE({hw:w/2+.7,hd:d/2+.7,eY:y+h,skirtH:.9,skirtS:.56,towerH:1.6,towerS:.5,topSx:.22,topSz:.06,sq:6,th:.22,finial:'none'});
  for(const [x,z] of [[-2.1,-1.2],[-1.6,-1.25],[-1.1,-1.2],[-2.1,-.6]])FURNISH('generic_sack',x,y,z,rr(-.4,.4));
  for(let i=0;i<5;i++)W(.6+(i%3)*.45,y+.16+Math.floor(i/3)*.3,-1.3,0,()=>cyl('tapa',0,0,0,.15,1.0,P(['red','teal','ochre','white','black'][i]),10));
  ieFurn([['generic_trade_bin',2.0,y,-1.1,-PI/2],['generic_trade_bin',2.0,y,.2,-PI/2],['generic_storage_jar',-2.0,y,.9,0]]);
  isLogLadder(0,d/2+.2,0,y);});
KR_DEF('kr-cage',9703,'Ransom cage (Tei Lete)',KP.kr_cage,{role:'cages'},
 'where ransomed ships\' officers wait: a cane cage on piles over the mud, its gate lashed shut; a lamp on a post behind it so the lattice reads against light',
 o=>{const y=.9,w=3.2,d=2.4,h=2.0;krPlatform(w,d,y);
  const bars=(L,n)=>isSpan(-L/2,L/2,n);
  for(const x of bars(w,15))for(const z of [-d/2,d/2])if(!(z>0&&Math.abs(x)<.45))pole('bamboo',[x,y,z],[x,y+h,z],.025,P('bamboo'),5);
  for(const z of bars(d,11))for(const x of [-w/2,w/2])pole('bamboo',[x,y,z],[x,y+h,z],.025,P('bamboo'),5);
  for(const yy of [y+.05,y+h*.5,y+h])for(const z of [-d/2,d/2])beam('bamboo',[-w/2,yy,z],[w/2,yy,z],.03,P('bamboo'),true,5);
  for(const x of bars(.8,5))pole('bamboo',[x,y,d/2+.06],[x,y+1.8,d/2+.06],.025,P('bamboo'),5);   /* the gate, lashed */
  beam('rope',[-.45,y+1.0,d/2+.08],[.45,y+1.0,d/2+.08],.02,P('rope'),true,4);
  box('lattice',0,y+h,0,w+.1,.04,d+.1,P('bamboo'));box('thatchR',0,y+h+.05,0,w+.8,.25,d+.8,P('thatchE'));
  isLamp(0,2.6,-d/2-.9,{post:true});isLadder(1.2,d/2+.3,0,y,{});});
KR_DEF('kr-tar-works',9704,'Tar works (Tei Lete)',KP.kr_tar_works,{role:'forge'},
 'the shipwrights\' fire: pitch pots on a stone hearth, a nail forge and anvil, tar casks; an open shed of golden thatch on posts, downwind of the houses',
 o=>{const w=6.4,d=4.4,ph=2.4;svNoWalk(()=>box('sand',0,0,0,w+1.2,.04,d+1.2,P('sand')));
  for(const x of [-w/2,w/2])for(const z of [-d/2,d/2])cyl('wood',x,0,z,.11,ph,P('woodD'),8);
  isGabled({L:w+.8,W:d+.8,eaveY:ph,ridgeY:ph+1.3,mk:'thatchR',col:P('thatchE'),th:.18});
  W(-1.4,0,0,0,()=>{for(let i=0;i<9;i++){const a=i/9*TAU;sph('stone',Math.cos(a)*.75,.12,Math.sin(a)*.75,.2,P('stone'),.7,7);}
   sph('glow',0,.1,0,.3,0xff6a1a,.4,8);cyl('iron',0,.25,0,.42,.5,P('iron'),12);cyl('plain',0,.74,0,.38,.02,P('charcoal'),12);});
  cyl('iron',.6,.3,-.9,.3,.42,P('iron'),12);box('stone',1.8,0,.6,.6,.55,.5,P('stone'));box('iron',1.8,.55,.6,.55,.14,.22,P('iron'));
  for(const [x,z] of [[2.4,-1.4],[2.9,-1.4]])isDrum(x,0,z,{col:'drumB'});
  ieFurn([['generic_basket',-2.6,0,1.6,0]]);});
KR_DEF('kr-root-berth',9705,'Root berth (Tei Lete)',KP.kr_root_berth,{role:'berth'},
 'a lanong\'s berth in the mangrove: mooring posts in the roots, a plank catwalk on piles, the boat in the creek with its mast unstepped and laid along the thwarts so nothing stands above the canopy',
 o=>{const L=o&&o.L?o.L:22;krWater(6,28);
  for(const z of isSpan(-12,12,5))for(const x of [-2.6,2.6])cyl('tarred',x,-1.6,z,.12,3.2,P('tarred'),8);
  ieWalk([-2.5,-12.5],[-2.5,12.5],1.0,.5,{step:2.6});
  W(.4,KR_SEA-.35,0,0,()=>{ieHull(L,.9,1.1,{stage:'done',band:true});
   beam('wood',[0,1.25,-L*.32],[0,1.25,L*.32],.09,P('woodD'),true,6);
   tube('mat',t=>[.25,1.32,lerp(-L*.28,L*.28,t)],t=>{const r=.07+.12*Math.sin(PI*t);return [r,r];},10,6,P('bamboo'),{caps:true});
   for(const z of [-L*.2,0,L*.2]){beam('wood',[0,1.1,z],[2.6,.85,z],.06,P('wood'),true,5);}
   tube('wood',t=>[2.6,.3,(t-.5)*L*.7],t=>{const r=.16*Math.pow(Math.sin(PI*clamp(t,.03,.97)),.4);return [r,r];},8,6,P('wood'),{caps:true});});
  for(const z of [-11,11])sagRope('rope',[-2.6,1.4,z],[.4,KR_SEA+.9,z*.85],.25,.02,P('rope'),6);
  krRoots(5,26,12,1.6,9705);});
KR_DEF('kr-mast-tree',9706,'Mast tree lookout (Tei Lete)',KP.kr_mast_tree,{role:'lookout'},
 'the mast-lookout: a platform in the tallest mangrove of the headland, a ladder of lashed rungs up the trunk, a moon disc to signal with',
 o=>{const top=11;cyl('logbark',0,0,0,.42,top+3,P('bark'),10,.26);krRoots(.8,.8,9,2.2,9706);
  for(let i=0;i<7;i++){const a=i/7*TAU,r=1.6+h3(i,3,9)*.8;sph('plain',Math.cos(a)*r,top+2.2+h3(i,5,7)*1.4,Math.sin(a)*r,1.6,P('leaf'),.55,8);}
  sph('plain',0,top+3.6,0,2.1,P('leaf'),.6,9);
  isDeck(2.6,2.6,top,{col:P('planks'),beam:false});for(const [a,b] of [[[-1.3,-1.3],[1.3,-1.3]],[[1.3,-1.3],[1.3,1.3]],[[1.3,1.3],[-1.3,1.3]]])isRail(a,b,top,{h:.9});
  isLadder(0,1.35,0,top,{lean:.2});isMoonDisc(1.25,top+.6,1.3,PI/4,.22);});
KR_DEF('kr-pass-boom',9707,'Pass boom (Tei Lete)',KP.kr_pass_boom,{role:'gate'},
 'the creek\'s gate: a boom of chained logs floating across the creek, anchored to posts in the roots at either bank, one log swung on its chain to leave the hidden gap a canoe knows',
 o=>{krWater(24,3);const y=KR_SEA-.08;
  for(const x of [-10.8,-7.8,-4.8,4.2,7.2,10.2])W(x,y,0,PI/2,()=>cyl('logbark',0,0,0,.26,2.8,P('bark'),10));
  W(-1.0,y,1.0,PI/2+.6,()=>cyl('logbark',0,0,0,.26,2.8,P('bark'),10));
  for(const x of [-11.8,11.8])cyl('tarred',x,-1.4,0,.18,3.0,P('tarred'),8);
  for(let i=0;i<5;i++){const x=-12+i*3;beam('iron',[x,y+.26,0],[x+3,y+.26,0],.03,P('iron'),true,4);}
  krRoots(.6,.6,6,1.4,9707);});
KR_DEF('kr-offering-raft',9708,'Offering raft (Tei Lete)',KP.kr_offering_raft,{role:'tribute'},
 'where a struck coaster leaves its share: a bamboo raft moored outside the boom, a moon post on it, a basket and a jar waiting',
 o=>{krWater(4,3);const y=KR_SEA+.05;
  for(const z of isSpan(-1.2,1.2,9))W(0,y,z,PI/2,()=>cyl('bamboo',0,0,0,.12,3.4,P('bamboo'),8));
  beam('rope',[-1.5,y+.12,-1.3],[-1.5,y+.12,1.3],.03,P('rope'),true,4);beam('rope',[1.5,y+.12,-1.3],[1.5,y+.12,1.3],.03,P('rope'),true,4);
  isPou(0,y+.12,-.6,1.6,.12,{mk:'carved',n:2});isMoonDisc(0,y+1.9,-.48,0,.22);
  ieFurn([['generic_basket',.8,y+.12,.5,0],['generic_storage_jar',-.8,y+.12,.5,0]]);
  sagRope('rope',[1.7,y+.1,0],[2.0,-1.2,0],.1,.02,P('rope'),4);});
KR_DEF('kr-careen',9709,'Careening spit (Tei Lete)',KP.kr_careen,{role:'careen'},
 'a shell-sand spit where a lanong is hove down on its side to scrape and pay its bottom: props, tackles to stakes, pitch pots by the hull',
 o=>{svNoWalk(()=>ellip('sand',0,-.6,0,7.5,.75,13.5,P('sandG'),0,18));
  WX(1.2,.3,0,0,0,1.15,()=>ieHull(20,.9,1.1,{stage:'done',band:true}));
  for(const z of [-6,-2,2,6])beam('wood',[-1.8,0,z],[.2,1.2,z],.08,P('wood'),true,6);
  for(const z of [-5,5]){cyl('wood',-5.5,0,z,.12,1.1,P('woodD'),8);sagRope('rope',[-5.5,1.0,z],[.6,1.9,z*.8],.2,.02,P('rope'),6);}
  for(const [x,z] of [[3.2,-3],[3.4,1.5]]){cyl('iron',x,0,z,.28,.4,P('iron'),12);sph('glow',x,.05,z,.18,0xff6a1a,.5,6);}});
KR_DEF('kr-ancestor',9710,'Ancestor shrine (Tei Lete)',KP.kr_ancestor,{role:'shrine'},
 'the band\'s Kautoan ancestor shrine: a stone table on four stones before carved posts, a moon disc on the tallest; where the kapitan swears the crews',
 o=>{isTomb(0,0,0,{s:.9});for(const x of [-1.6,-.55,.55,1.6])isPou(x,0,-1.4,x===-.55||x===.55?3.4:2.6,.14,{mk:'carvedR'});
  isMoonDisc(0,3.7,-1.3,0,.3);isMenhir(-2.1,1.4,1.2,.25,{});isMenhir(2.1,1.4,1.1,.22,{});});

/* ---------------------------------------------------------------- the houses */
function krHouseExtras(H){const F=H.frame,K=H.kr,c=H.style.chirality||1,fy=F.fy,zf=F.bz/2+(F.verFront||0);
 krRoots(F.bx,F.bz,K.skirt.roots,K.skirt.reach,KRAND.hash(7,H.id.length,K.skirt.roots));
 if(H.state==='abandoned')return;
 if(K.jack)krJack(c*(F.bx/2+.4),fy,zf,3.4);
 const G=K.grafts;
 if(G.rack)svNoWalk(()=>W(-c*(F.bx/2+1.6),0,F.bz*.2,PI/2,()=>{for(const x of [-1,1])cyl('wood',x,0,0,.07,.5,P('woodD'),6);
  beam('wood',[-1.2,.5,0],[1.2,.5,0],.07,P('wood'),true,5);for(let i=0;i<4;i++)sph('plain',-.8+i*.55,.62,.05,.1,P('rope'),.8,6);}));
 if(G.awning)isTarp([-F.bx/2,fy+2.1,F.bz/2],[F.bx/2,fy+2.1,F.bz/2],[F.bx/2,fy+1.8,zf+.6],[-F.bx/2,fy+1.8,zf+.6],.15,P('tarpO'));
 if(G.jambs)for(const s of [-1,1])isPou(s*.75,fy,F.bz/2+.12,2.0,.11,{mk:'carvedR'});
 if(G.swivel)W(c*(F.bx/2-.4),fy+.9,zf-.15,0,()=>{cyl('wood',0,-.9,0,.08,.9,P('woodD'),6);beam('iron',[0,0,-.1],[0,.12,.1],.04,P('iron'),true,4);
  beam('brass',[0,.14,-.55],[0,.14,.6],.07,P('brass'),true,10,.05);sph('brass',0,.14,-.58,.08,P('brass'),1,8);});
 if(G.prize)svNoWalk(()=>W(c*(F.bx/2+1.4),0,zf+1.2,0,()=>{cyl('wood',0,0,0,.35,.9,P('wood'),12);for(let k=0;k<4;k++){const a=k/4*TAU;beam('wood',[0,.75,0],[Math.cos(a)*1.0,.75,Math.sin(a)*1.0],.04,P('woodD'),true,4);}
  for(const x of [1.0,1.6])cyl('wood',x,0,-.6,.28,.75,P('woodL'),10);}));}
function krHouseDef(st,seed,w,d,h){const key='kr-mod-'+st;
 defBuilding({key,name:'Rover house ('+st+', Tei Lete)',seed,cut:true,w,d,h,budget:ISMOD.CAP[KRMOD.STANDING[st]]+80000,front:{x:0,z:d/2,yaw:0},
  tags:{types:[st==='oar'?'dwelling-multi':'dwelling-single'],wealth:KRMOD.STANDING[st],style:'east',role:'dwelling'},
  note:'a Red Tail\'s house on KRMOD (kits/islanders/PLAN-SEA-ROVERS.md): an ISMOD Kautoan house over the water with a prop-root skirt, the White Moon and Red Tail jack, and the '+st+'\'s grafts',
  build(o){o=o||{};const v=o.v|0,hs=o.seed!=null?o.seed:KRAND.hash(seed,v,0);
   const H=o.house||KRMOD.house({standing:st,stage:o.stage,seed:hs,id:key+'#'+v,frame:o.frame,state:o.state});
   if(typeof CURREC!=='undefined'&&CURREC){CURREC.ix=H.state==='abandoned'?{skip:'abandoned'}:H.interior;CURREC.ism=H;}
   ismDraw(H);krHouseExtras(H);KRK.drawn.push({id:H.id,standing:st,kind:H.frame.kind,state:H.state,grafts:Object.keys(H.kr.grafts)});}});}
krHouseDef('oar',9711,20,22,11);krHouseDef('hand',9712,26,28,18);krHouseDef('kapitan',9713,34,34,24);

/* ---------------------------------------------------------------- the whole cove, from one KRMOD.cove record */
const KR_PIECE_DEF={kr_chart_house:'kr-chart-house',kr_store:'kr-store',kr_cage:'kr-cage',kr_tar_works:'kr-tar-works',kr_pass_boom:'kr-pass-boom',
 kr_offering_raft:'kr-offering-raft',kr_careen:'kr-careen',kr_ancestor:'kr-ancestor'};
function krCoveDraw(C){const R=C.cove,ax=R.spine.axis,side=[-ax[1],ax[0]],wid=R.spine.width;
 const along=(s,l)=>[R.spine.from[0]+ax[0]*s+side[0]*l,R.spine.from[1]+ax[1]*s+side[1]*l];
 const yaw=Math.atan2(ax[0],ax[1]);
 /* the creek: water from the sea end up past the berths, the strand beside it */
 const m=R.slots.find(s=>s.kind==='mounts').at,mid=along((-20+m.s1)/2,-wid/2-3);
 W(mid[0],0,mid[1],yaw,()=>krWater(14,m.s1+20));
 /* the strand: shell sand up the spine from the berths to the back of the clearing (on the map the ground's own; on the sheet drawn) */
 const sm=along(R.spine.length/2,0);W(sm[0],0,sm[1],yaw,()=>svNoWalk(()=>box('sand',0,.01,0,wid+16,.03,R.spine.length+8,P('sand'))));
 const drawDef=(key,x,z,ry,o)=>{const D=DEFS[key];if(D)W(x,0,z,ry,()=>D.build(Object.assign({},o||{})));};
 /* a piece on the strand stands beside the walkway, facing it, the sides taken in turn; the careening spit on the creek's side;
    the boom and the raft across the creek's mouth, on the line */
 let turn=1;
 for(const sl of R.slots){if(!sl.at||sl.at.side===2)continue;const f=sl.fill;
  if(f.fill==='piece'&&KR_PIECE_DEF[f.key]){const P0=KRMOD.PIECES[f.key],sm=(sl.at.s0+sl.at.s1)/2;
   if(sl.kind==='gate'||sl.kind==='tribute'){const p=along(sm,-wid/2-3);drawDef(KR_PIECE_DEF[f.key],p[0],p[1],yaw+PI/2,{v:0});continue;}
   const sg=f.key==='kr_careen'?-1:(turn=-turn),p=along(sm,sg*(P0.w/2+1.5));drawDef(KR_PIECE_DEF[f.key],p[0],p[1],yaw+(sg>0?-PI/2:PI/2),{v:0});}
  else if(sl.kind==='mounts')R.berths.forEach((b,i)=>W(b.x,0,b.z,yaw,()=>DEFS['kr-root-berth'].build({L:C.hulls[i]&&C.hulls[i].kind==='karakoa'?20:22})));}
 const boss=R.slots.find(s=>s.kind==='boss').at;W(boss.x,0,boss.z,yaw+PI,()=>{ismDraw(C.houses[0]);krHouseExtras(C.houses[0]);});
 const beds=R.slots.find(s=>s.kind==='beds').at,rest=C.houses.slice(1);let s0=beds.s0;
 rest.forEach((H,i)=>{const l=(i%2?1:-1)*(H.lot.w/2+3),p=along(s0+H.lot.d/2,l);W(p[0],0,p[1],yaw+(i%2?-PI/2:PI/2),()=>{ismDraw(H);krHouseExtras(H);});if(i%2)s0+=Math.max(H.lot.d,rest[i-1].lot.d);});
 /* the walkway up the strand between the rows, and the lookouts on the headlands */
 const w0=along(0,0),w1=along(R.slots.find(s=>s.kind==='boss').at.s0,0);ieWalk([w0[0],w0[1]],[w1[0],w1[1]],1.2,.6,{step:3});
 for(const k of [-1,1]){const p=along(-6,k*(wid/2+14));W(p[0],0,p[1],0,()=>DEFS['kr-mast-tree'].build({}));}
 KRK.cove={stage:R.stage,census:R.census.total,houses:C.houses.length,berths:R.berths.length,error:C.error||null};}
const KR_COVE0=KRMOD.cove({id:'kr-cove-sheet',world:4242,stage:'established'});KRK.rec=KR_COVE0;   /* for verify.py's rovers-cove */
defBuilding({key:'kr-cove',name:'The Red Tails\' cove (established)',seed:9714,cut:false,w:110,d:Math.ceil(KR_COVE0.cove.spine.length+40),h:24,budget:2600000,
 tags:{types:['military','dwelling-multi'],wealth:'middle',style:'east',culture:'islander',role:'pirate cove'},
 note:'Tei Lete\'s cove laid from one KRMOD.cove record (KCAMP.pirateCove): the offering raft outside the boom, the berths in the creek, the tar works by the mouth, the store, cage and chart house, the houses in two rows along the walkway, the kapitan\'s clan house and the ancestor shrine at the back, the mast trees on the headlands',
 build(o){o=o||{};const C=o.stage&&o.stage!=='established'?KRMOD.cove({id:'kr-cove-sheet',world:4242,stage:o.stage}):KR_COVE0;
  W(0,0,0,PI,()=>W(0,0,-(C.cove.spine.length+40)/2+20,0,()=>krCoveDraw(C)));}});   /* turned so the sea end (raft, boom, berths) faces the sheet's camera */
}

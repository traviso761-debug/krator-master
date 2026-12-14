// prefix: ts
/* ================================================================= TIN-SKULLS: the shanties' drawer and the defs (88r)
   [draw]. tsDraw(H) draws a TSMOD record (88p): the lean-to against a wreck plate, a yardang face or a silt bank; the panel
   shack; the dugout under a vault of curved hull skin or mud; the rib tent of hide over bent ribs; the wing-shade under a slab
   of the wreck on posts. One cell or more in a row along x, front +z. Every planned door is a gap cut in its wall with a leaf
   standing in it (counted in KDOORCUT.tinskull); every vent is covered. CURREC.ix = H.interior, so ?interiors=1 plans,
   furnishes and cuts away the rooms. A shattered shanty (one the band cleared) is drawn as a ruin and watched by core/ruins. */
const TS_RUINS=[];
function tsWallStuff(H){const st=TSMOD.PARTS[H.slots.wall].stuff;
 return st==='hull'?['hull',P('hull')]:st==='hide'?['hide',P('hide')]:H.site==='basin'?['loess',P('loess')]:['silt',P('silt')];}
function tsLeafOf(H,id){const p=TSMOD.PARTS[H.slots['door.'+id]];return p&&p.leaf?p.leaf:'hide';}
function tsCoverOf(H,id){const p=TSMOD.PARTS[H.slots['vent.'+id]];return p&&p.cover?p.cover:'hide';}

/* the walls of a boxy frame: front with a door gap a cell, back, the ends and the partitions; h(z) is the height at the face */
function tsBoxWalls(H,mk,col,hf,hb,sh){const F=H.frame,T=TSMOD.WALL_T,x0=F.cells[0].x0,x1=F.cells[F.cells.length-1].x1,zf=F.D/2-T/2,zb=-F.D/2+T/2;
 const k=sh?.5:1,gaps=F.cells.map(c=>({x:c.cx,w:F.doorW,h:F.doorH}));
 if(sh)gaps.push({x:x1-.9,w:1.2,h:hf+1});
 tsWallX(mk,col,x0,x1,zf,0,hf*k,T,gaps);
 tsWallX(mk,col,x0,x1,zb,0,hb*k,T,sh?[{x:x0+1,w:1.4,h:hb+1}]:[]);
 const side=(x,s)=>{const h0=Math.min(hf,hb)*k,h1=Math.max(hf,hb)*k;
  if(Math.abs(hf-hb)<.02||sh)tsWallZ(mk,col,x,zb,zf,0,h0,T);
  else tsSlabZY(mk,col,x-T/2,x+T/2,[[zf+T/2,0],[zb-T/2,0],[zb-T/2,hb],[zf+T/2,hf]]);};
 side(x0+T/2);side(x1-T/2);
 for(let i=1;i<F.cells.length;i++)side(F.cells[i].x0);}

/* the vaulted frames: dugout (low wall, berm, a vault of hull skin or mud) and the rib tent (hide over bent ribs to the ground) */
function tsVaulted(H,sh){const F=H.frame,T=TSMOD.WALL_T,zf=F.D/2,zb=-F.D/2,rib=F.kind==='ribtent';
 const roof=H.slots.roof,[mk,col]=roof==='vaultSkin'?['hull',P('hull')]:roof==='vaultMud'?['silt',P(H.site==='basin'?'loess':'silt')]:['hide',P('hide')];
 const [wmk,wcol]=tsWallStuff(H);
 for(const c of F.cells){const a=c.w/2,hs=F.wallH,b=sh?F.vaultB*.4:F.vaultB;
  if(hs>.05){tsWallZ(wmk,wcol,c.x0+T/2,zb,zf,0,hs,T);tsWallZ(wmk,wcol,c.x1-T/2,zb,zf,0,hs,T);}
  if(!sh){tsVault(mk,col,c.cx,zb,zf,a,hs,b,.08,rib?8:10);
   /* the ribs: bent poles every 0.9 m (the tent) or the skin's seams (the hull) */
   const n=Math.max(2,Math.round(F.D/.9));for(let i=0;i<=n;i++){const z=zb+.06+(F.D-.12)*i/n,P2=tsArc(a+.03,hs,b+.03,8);
    for(let j=0;j<P2.length-1;j++)beam(rib?'pole':'alloy',[c.cx+P2[j][0],P2[j][1],z],[c.cx+P2[j+1][0],P2[j+1][1],z],rib?.05:.04,P(rib?'pole':'alloy'),true,5);}
   tsGable(rib?'hide':wmk,rib?P('felt'):wcol,c.cx,zf-T/2,a,hs,b,T,{w:F.doorW,h:F.doorH});
   tsGable(rib?'hide':wmk,rib?P('felt'):wcol,c.cx,zb+T/2,a,hs,b,T,null);}
  else{/* the vault fell in: its skin across the floor, one gable standing */
   tsGable(rib?'hide':wmk,rib?P('felt'):wcol,c.cx,zb+T/2,a,hs,F.vaultB*.55,T,null);
   WX(c.cx,.02,0,.3,.05,0,()=>box(mk,0,0,0,c.w*.8,.06,F.D*.7,col));}}
 if(F.kind==='dugout')tsNoCut(()=>{const x0=F.cells[0].x0,x1=F.cells[F.cells.length-1].x1,bh=F.berm;
  tsSlabXY('sand',P('sand'),zb-.2,zf+.2,[[x0,0],[x0-1.2,0],[x0,bh]]);
  tsSlabXY('sand',P('sand'),zb-.2,zf+.2,[[x1,0],[x1+1.2,0],[x1,bh]]);
  tsSlabZY('sand',P('sand'),x0-.4,x1+.4,[[zb,0],[zb-1.3,0],[zb,bh+.3]]);});}

/* the boxy frames: lean, panel, wing-shade */
function tsBoxy(H,sh){const F=H.frame,T=TSMOD.WALL_T,x0=F.cells[0].x0,x1=F.cells[F.cells.length-1].x1,zf=F.D/2,zb=-F.D/2,L=x1-x0;
 const [wmk,wcol]=tsWallStuff(H),roof=H.slots.roof;
 if(F.kind==='lean'){tsBoxWalls(H,wmk,wcol,F.frontH,F.backH,sh);
  if(!sh){const [rk,rc]=roof==='monoHull'?['hull',P('hull')]:['hide',P('hide')];
   plane4(rk,[x0-.25,F.frontH+.04,zf+.35],[x1+.25,F.frontH+.04,zf+.35],[x0-.25,F.backH+.04,zb-.05],.07,rc);
   for(const c of F.cells)beam('pole',[c.cx,F.frontH,zf+.3],[c.cx,F.backH,zb],.07,P('pole'),true,6);
   if(roof==='monoHull')for(let i=0;i<3;i++)sph('rock',x0+L*(.2+i*.3),(F.frontH+F.backH)/2+.12,(zf+zb)/2+(i-1)*.4,.14,P('rock'),.7,6);}
  /* what it leans on */
  const bk=H.slots.backing,yb=F.backH+.5;
  if(bk==='backPlate')WX(0,0,zb-.35,0,-.08,0,()=>{box('hull',0,0,0,L+1.4,yb,.16,P('hullEtched'));box('plain',0,yb*.6,.09,L*.6,.1,.01,P('strip'));});
  else if(bk==='backRock')tsNoCut(()=>W(0,0,zb-1.0,0,()=>{box('rock',0,0,0,L+2.4,yb+1.2,1.6,P('rock'));box('rock',.3,yb+1.2,.1,L+1.2,.8,1.2,P('rock'));}));
  else if(bk==='backBank')tsNoCut(()=>W(0,0,zb-.15,0,()=>tsSlabZY('silt',P('silt'),-L/2-1,L/2+1,[[0,0],[0,yb],[-.6,yb],[-2.4,0]])));}
 else if(F.kind==='panel'){tsBoxWalls(H,wmk,wcol,F.wallH,F.wallH,sh);
  if(!sh){const [rk,rc]=roof==='flatHull'?['hull',P('hull')]:['matS',P('reed')];
   box(rk,(x0+x1)/2,F.wallH,0,L+.3,.08,F.D+.4,rc);
   for(const c of F.cells)box('pole',c.cx,F.wallH-.12,0,.1,.12,F.D+.3,P('pole'));
   if(roof==='flatHull')for(let i=0;i<F.cells.length*2;i++)sph('rock',x0+L*(i+.5)/(F.cells.length*2),F.wallH+.12,(i%2?.6:-.6),.15,P('rock'),.7,6);
   else box('silt',(x0+x1)/2,F.wallH+.08,0,L+.1,.06,F.D+.2,P('silt'));}}
 else{/* the wing-shade: hide walls under a slab of the wreck on four or six posts */
  tsBoxWalls(H,'hide',P('hide'),F.wallH,F.wallH,sh);
  if(!sh){for(const c of F.cells)box('pole',c.cx,F.wallH-.1,0,.08,.1,F.D,P('pole'));box('hide',(x0+x1)/2,F.wallH,0,L,.05,F.D,P('felt'));}
  const px=[x0-.4,x1+.4],pz=[zb-.5,zf+.7];for(const x of px)for(const z of pz)cyl('alloy',x,0,z,.1,sh?F.slabY*.6:F.slabY,P('alloy'),7);
  if(!sh){box('hull',(x0+x1)/2,F.slabY,(zb+zf)/2+.1,L+1.6,.22,F.D+1.8,P('hullEtched'));
   box('plain',(x0+x1)/2,F.slabY+.22,(zb+zf)/2+.1,L+1.2,.02,.12,P('strip'));}
  else WX((x0+x1)/2,.1,0,.2,0,.25,()=>box('hull',0,0,0,L+1.6,.22,F.D+1.8,P('hullEtched')));}}

/* the front: leaves in the door gaps, covered vents, the serial by the first door, the plates */
function tsFront(H,sh){const F=H.frame,T=TSMOD.WALL_T,zf=F.D/2,S=H.style;
 const vault=F.kind==='dugout'||F.kind==='ribtent',vy=vault?Math.max(.6,F.wallH*.5):Math.min(1.5,(F.kind==='lean'?F.frontH:F.wallH)-.75);
 for(const c of F.cells){if(!sh)tsLeaf(tsLeafOf(H,c.id),c.cx,0,zf,0,F.doorW,F.doorH,{ajar:.25});
  door(c.cx,0,zf,0,F.doorW,F.doorH);
  /* the vent: on the back wall of a box, on the back gable of a vault, always covered */
  if(!sh){const vw=Math.min(.6,c.w*.25),vh=.4,yv=vault?Math.max(.5,F.wallH+.15):vy;
   tsVent(tsCoverOf(H,c.id),c.cx,yv,-zf-.02,PI,vw,vh);}}
 if(H.slots.serial==='serialStencil'){const c=F.cells[0];tsStencil(c.cx+F.doorW/2+.45,Math.min(1.55,F.doorH-.25),zf+.02,0,S.serial,H.rank!=='unit');}
 if(sh)return;
 const pl=H.slots.plating,c0=F.cells[F.cells.length-1];
 if(pl==='plateHelms')tsHelmRow(c0.cx-F.doorW/2-.9,0,zf+.35,0,H.rank==='prime'?4:2);
 else if(pl==='plateTotem')tsTotem(c0.x1+.5,0,zf+.8,2.4);
 else if(pl==='plateFront'){const top=vault?F.wallH:F.kind==='lean'?F.frontH:F.wallH;
  for(const c of F.cells){for(const s of[-1,1]){const w=(c.w-F.doorW)/2-.1;if(w<.3||vault)continue;
   tsPlates(c.cx+s*(F.doorW/2+.05+w/2),0,zf+.03,0,w,top-.1,S.waxed);}}
  tsTotem(c0.x1+.5,0,zf+.8,2.6);}}

/* the floor: sand, a mat, deck plate (inside the walls) */
function tsFloor(H){const F=H.frame,T=TSMOD.WALL_T,f=H.slots.floor;if(f==='floorSand')return;
 for(const c of F.cells){const w=c.w-2*T,d=F.D-2*T;if(f==='floorMat')box('matS',c.cx,0,0,w*.85,.02,d*.8,P('reed'));else box('hull',c.cx,0,0,w,.05,d,P('hullEtched'));}}

/* the yard: wax pot, water skins, a beast hitch, a plate rack */
function tsYard(H){const L=H.lot,F=H.frame,c=H.style.chirality,y=H.slots.yard,x=c*(L.w/2-1.2),z=F.D/2+1.5;
 if(y==='waxPot')tsWaxPot(x,0,z);else if(y==='waterSkins')tsSkins(x,0,z);else if(y==='beastHitch')tsHitch(x,0,z,1.6);else if(y==='plateRack')tsPlateRack(x,0,z-.3);}

function tsDraw(H){const F=H.frame,sh=H.state==='shattered',svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on;
 /* no lot pad: the trodden sand is the ground's own (a pad read as a darker square on the textured ground) */
 if(F.kind==='dugout'||F.kind==='ribtent')tsVaulted(H,sh);else tsBoxy(H,sh);
 tsFront(H,sh);
 if(!sh)tsFloor(H);
 svNoWalk(()=>{if(!sh)tsYard(H);});
 /* every planned door is a gap with its leaf: counted cut */
 if(!sh&&H.interior)for(const r of H.interior.rooms)for(const d of r.doors)tsCut(1,1);
 if(!svixOn&&!sh&&H.interior)for(const r of H.interior.rooms)if(r.kind==='cottage'){const c=F.cells.find(q=>q.id===r.id)||F.cells[0];
  W(c.cx,0,-F.D/2+.9,0,()=>{box('felt',0,.02,0,Math.min(1.8,c.w-.7),.06,.8,P('felt'));cyl('iron',Math.min(.8,c.w/2-.5),0,.6,.18,.3,P('iron'),8,.14);});}
 if(sh&&typeof CURREC!=='undefined'&&CURREC)TS_RUINS.push({name:CURREC.name+' (shattered)',x:CURREC.x,z:CURREC.z,ry:CURREC.ry,y:CURREC.y,w:H.lot.w,d:H.lot.d});
 TSK.drawn.push({id:H.id,kind:F.kind,rank:H.rank,site:H.site,state:H.state,cells:F.cells.length,rooms:H.interior&&!sh?H.interior.rooms.length:0});
 return{rooms:F.cells.length};}

/* the defs: one a site and rank (the frame and state are build options, so the sheet can show each) */
const TS_DEFS=[];
function tsMakeDef(site,rank,seed,w,d,h){const key='ts-'+site+'-'+rank;TS_DEFS.push(key);
 defBuilding({key,name:'Tin-Skull shanty ('+rank+', '+(site==='wreck'?'at the wreck':site==='rim'?'Catch rim sub-camp':'SE basin sub-camp')+')',
  seed,cut:true,w,d,h,budget:TSMOD.CAP[rank]+16000,
  tags:{types:['dwelling-single'],wealth:TSMOD.TO_WEALTH[rank],style:site,role:'dwelling'},
  note:'Modular Tin-Skull shanty on TSMOD (kits/tin-skulls/PLAN.md): '+site+', '+rank+'; frame, style and parts from the record; every doorway a leaf, every vent covered; hollow rooms for kits/interiors',
  build(o){o=o||{};const v=o.v|0;
   const hs=o.seed!=null?o.seed:(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor?KMODHOUSE.seedFor(seed,v,0):KRAND.hash(seed,v,0));
   const Hh=o.house||TSMOD.house({rank,site,seed:hs,id:key+'#'+v,state:o.state,frame:o.frame});
   if(typeof CURREC!=='undefined'&&CURREC){CURREC.ix=Hh.state==='shattered'?{skip:'shattered'}:Hh.interior;CURREC.ts=Hh;}
   tsDraw(Hh);}});}
if(typeof defBuilding==='function'){
 tsMakeDef('wreck','unit',9571,9,10,6);
 tsMakeDef('wreck','senior',9572,12.5,10,6);
 tsMakeDef('wreck','prime',9573,16,10,6.5);
 tsMakeDef('rim','unit',9574,9,10,6);
 tsMakeDef('rim','senior',9575,12.5,10,6);
 tsMakeDef('rim','prime',9576,16,10,6.5);
 tsMakeDef('basin','unit',9577,9,10,6);
 tsMakeDef('basin','senior',9578,12.5,10,6);
 tsMakeDef('basin','prime',9579,16,10,6.5);
}

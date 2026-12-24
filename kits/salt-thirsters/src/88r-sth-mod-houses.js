/* ================================================================= SALT-THIRSTERS: the band's shacks, the drawer and the defs (88r)
   [draw]. sthDraw(H) draws an STHMOD record (88p) on its ground: a bay partitioned in a culvert barrel (the sheet shows the
   barrel's floor, back wall and the back of its vault as a section), a lean-to, a cart shack, a tent shack, a salt-mud hut.
   Every room's planned door is a gap cut in its wall with a leaf standing in it (counted in KDOORCUT for the harness's doors-cut
   assert); every vent is covered. CURREC.ix = H.interior, so core/engine/91i-interiors.js plans, furnishes, lights and cuts away
   the rooms with ?interiors=1 (U). A failing shack is drawn as a ruin and watched by core/ruins (91z). */
const STH_RUINS=[];
function sthPart(H,slot){return STHMOD.PARTS[H.slots[slot]];}
/* the doorway of a cell: centred on its front wall, as the record's interior plans it */
function sthDoorOf(H,c){const F=H.frame,t=STHMOD.WALL_T,x0=c.x0+t,x1=c.x1-t;return{x:(c.x0+c.x1)/2,w:Math.min(F.doorW,(x1-x0)*.6),h:F.doorH};}
/* the doors of the planned rooms: each one counted as cut where its wall gap and leaf are drawn */
function sthCountDoors(H){if(H.state==='abandoned'||!H.interior)return;for(const r of H.interior.rooms)for(const d of r.doors)sthCut(1,1);}
/* a hearth and a bedroll: the room's fallback dress when ?interiors=1 is off (the planner furnishes otherwise) */
function sthDressRoom(x,z,w,d){W(x,0,z,0,()=>{for(let i=0;i<3;i++){const a=i/3*TAU;sph('rubble',Math.cos(a)*.2,.06,Math.sin(a)*.2,.09,P('rubble'),.7,6);}
 box('goathair',0,.01,-Math.min(.6,d*.25),Math.min(1.8,w*.6),.05,.8,P('goathair'));cyl('clay',Math.min(.9,w*.35),0,Math.min(.5,d*.25),.18,.5,P('clay'),9,.12);});}

/* ---------------------------------------------------------------- the barrel section a bay stands in (the sheet's context) */
function sthBarrelSection(L){sthSection(L,{bank:false});}   /* 88s draws the section (its breaks and its breaches) */

/* ---------------------------------------------------------------- the cells: walls with door gaps, then each frame's roof */
function sthCells(H,ab){const F=H.frame,S=H.style,t=STHMOD.WALL_T,wp=sthPart(H,'wall'),[mk,col]=sthWallOf(wp,S),n=F.cells.length;
 const tent=F.kind==='tentshack',bay=F.kind==='bay',lean=F.kind==='leanto';
 F.cells.forEach((c,i)=>{const d=sthDoorOf(H,c),wh=ab?c.h*.55:c.h,dp=sthPart(H,'door.'+c.id),vp=sthPart(H,'win.'+c.id);
  /* the front wall, the door cut in it (a tent's front is its gable: the low wall is cut, the canvas gable drawn by the roof) */
  const fz=c.z1-t/2,gap={at:d.x-c.x0,w:d.w,h:tent?wh+1:d.h};
  sthWall(mk,col,c.x0,fz,c.x1,fz,t,0,wh,ab&&i===0?[gap,{at:(c.x1-c.x0)*.82,w:.9,h:wh+1}]:[gap]);
  sthWallFace(wp&&wp.mk,c.x0,fz,c.x1,fz,t,0,wh,1,[gap]);
  /* the back wall (a bay's back is the barrel's; a lean-to's back stands high) */
  if(!bay)sthWall(mk,col,c.x0,c.z0+t/2,c.x1,c.z0+t/2,t,0,lean&&!ab?wh+.6:wh,[]);
  /* the side walls: the first cell's left, every cell's right (a shared partition between two cells has its own door: a hide) */
  const sd=c.z1-c.z0;
  if(i===0)sthWall(mk,col,c.x0+t/2,c.z0,c.x0+t/2,c.z1,t,0,wh,[]);
  sthWall(mk,col,c.x1-t/2,c.z0,c.x1-t/2,c.z1,t,0,wh,i<n-1?[{at:sd/2,w:.8,h:Math.min(1.85,wh)}]:[]);
  if(i<n-1&&!ab)sthLeaf('hide',c.x1-t/2,0,c.z0+sd/2,PI/2,.8,1.84,{name:'partition hide'});
  if(ab)return;
  /* the doorway's frame and its leaf; a vent beside it where the wall has room */
  const lk=dp&&dp.leaf||'hide';
  sthJambs(lk,d.x,0,c.z1-t/2,0,d.w,d.h,t);
  sthLeaf(lk,d.x,0,c.z1-t/2,0,d.w,d.h);
  door(d.x,0,c.z1,0,d.w,d.h);
  if(!tent&&c.x1-c.x0>=d.w+1.5&&vp&&vp.cover!=='none'){const vx=d.x+S.flip*(d.w/2+.55);sthVent(vp.cover,vx,1.15,c.z1,0,.46,.38);}
  /* the bay's own ceiling: a canvas stretched on poles under the barrel's vault, its height the room's */
  if(bay){box('canvas',(c.x0+c.x1)/2,c.h,(c.z0+c.z1)/2,c.x1-c.x0,.03,c.z1-c.z0,P(S.cloth==='goathair'?'goathair':'canvas'));
   for(const s of[-1,1])beam('post',[(c.x0+c.x1)/2+s*(c.x1-c.x0)/2*.9,c.h-.04,c.z0],[(c.x0+c.x1)/2+s*(c.x1-c.x0)/2*.9,c.h-.04,c.z1],.04,P('post'),true,5);}});
 if(ab){/* the fallen roof on the floor and a scatter of the wall */
  const x0=F.cells[0].x0,x1=F.cells[n-1].x1,z0=F.cells[0].z0,z1=F.cells[0].z1;
  sthDebris((x0+x1)/2,(z0+z1)/2,(x1-x0)*.8,(z1-z0)*.7,tent?'canvas':bay?'canvas':'frond',P(tent||bay?'canvas':'frond'));return;}
 /* the roofs */
 const x0=F.cells[0].x0,x1=F.cells[n-1].x1,z0=F.cells[0].z0,z1=F.cells[0].z1,rid=H.slots.roof;
 if(lean||F.kind==='sackhut'){const yB=lean?F.cells[0].h+.6:F.cells[0].h+.25,yF=F.cells[0].h,ov=.35,rk=rid==='sheetRoof'?'sheet':rid==='canvasRoof'?'canvas':'frond';
  const rc=rid==='sheetRoof'?P('sheet'):rid==='canvasRoof'?P(S.cloth==='stripe'?'stripe':'canvas'):P('frond');
  plane4(rk,[x0-ov,yB+.02,z0-ov*.4],[x1+ov,yB+.02,z0-ov*.4],[x0-ov,yF+.02,z1+.15],.08,rc);
  /* the poles at the corners that carry the front of the roof (no porch: the door opens to the open air), the stones on a scrap sheet */
  for(const x of[x0+.08,x1-.08])cyl('post',x,0,z1+.06,.05,yF+.05,P('post'),6);
  if(rid==='sheetRoof'){for(let x=x0+.3;x<x1;x+=.24)box('sheet',x,yF+.1+(yB-yF)*.5,(z0+z1)/2,.04,.04,(z1-z0)+.6,P('sheet'),0,Math.atan2(yB-yF,z1-z0));
   for(let i=0;i<3;i++)sph('rubble',x0+(i+.5)*(x1-x0)/3,(yB+yF)/2+.15,(z0+z1)/2,.14,P('rubble'),.7,6);}}
 else if(F.kind==='cartshack'){F.cells.forEach((c,i)=>{const yT=c.h,w=c.x1-c.x0+.3,d=c.z1-c.z0+.4,cx=(c.x0+c.x1)/2,cz=(c.z0+c.z1)/2;
   if(rid==='sheetRoof'){box('sheet',cx,yT,cz,w,.04,d,P('sheet'));for(let x=c.x0;x<c.x1;x+=.24)box('sheet',x,yT+.04,cz,.04,.03,d,P('sheet'));
    for(let k=0;k<3;k++)sph('rubble',c.x0+(k+.5)*(c.x1-c.x0)/3,yT+.12,cz,.13,P('rubble'),.7,6);return;}
   /* the cart bed upturned: its deck, its side boards hanging, a wheel leaning on the end wall */
   box('wood',cx,yT,cz,w,.08,d,P('plank'));for(const s of[-1,1])box('wood',cx,yT-.32,cz+s*d/2,w,.34,.05,P('plank'));
   for(let x=-w/2+.4;x<w/2;x+=.8)box('post',cx+x,yT+.08,cz,.08,.06,d,P('post'));
   if(i===n-1)W(c.x1+.12,0,cz-.3,PI/2,()=>{ring('wood',0,.62,0,.58,.05,P('plank'),0,0,0);cyl('wood',0,.62,0,.1,.1,P('post'),8);for(let k=0;k<6;k++)box('wood',0,.62,0,.04,1.1,.04,P('plank'),0,0,k*PI/6);});});}
 else if(tent){/* the patched caravan tent as a wall tent over the low sack course: canvas walls up to the eave, the door cut in the
  front one, the ridge along the row, the gables at the ends, the guys pegged out */
  const c=F.cells[0],cx=(c.x0+c.x1)/2,d=sthDoorOf(H,c),yW=c.h,yR=F.ridge,yE=Math.min(yR-.15,Math.max(d.h+.1,yR-.5));
  const ck=S.cloth==='stripe'?'stripe':S.cloth==='goathair'?'goathair':'canvas',cc=P(ck),t=.04;
  sthWall(ck,cc,c.x0,c.z1-.15,c.x1,c.z1-.15,t,yW,yE-yW,[{at:d.x-c.x0,w:d.w,h:d.h-yW}]);
  sthWall(ck,cc,c.x0,c.z0+.15,c.x1,c.z0+.15,t,yW,yE-yW,[]);
  for(const xx of[c.x0+.15,c.x1-.15])sthWall(ck,cc,xx,c.z0+.15,xx,c.z1-.15,t,yW,yE-yW,[]);
  for(const s of[-1,1])plane4(ck,[c.x0-.2,yE,(z0+z1)/2+s*((z1-z0)/2+.05)],[c.x1+.2,yE,(z0+z1)/2+s*((z1-z0)/2+.05)],[c.x0-.2,yR,(z0+z1)/2],.04,cc);
  for(const xx of[c.x0+.15,c.x1-.15])sthTri(ck,xx,yE,(z0+z1)/2,PI/2,(z1-z0)-.2,yR-yE,.04,cc);
  for(const xx of[c.x0+.1,c.x1-.1])cyl('post',xx,0,(z0+z1)/2,.06,yR,P('post'),6);
  beam('post',[c.x0,yR,(z0+z1)/2],[c.x1,yR,(z0+z1)/2],.05,P('post'),true,6);
  for(const px of[c.x0+.5,c.x1-.6])if(Math.abs(px-d.x)>d.w/2+.3)box('canvas',px,yW+(yE-yW)*.25,c.z1-.15+.03,.5,(yE-yW)*.5,.01,P(ck==='canvas'?'sack':'canvas'));   /* the patches: never dark enough to read as a hole */
  for(const s of[-1,1])for(const xx of[c.x0+.4,c.x1-.4])beam('rope',[xx,yE,(z0+z1)/2+s*(z1-z0)/2],[xx,0,(z0+z1)/2+s*((z1-z0)/2+1.1)],.01,P('rope'),true,4);}
}

/* ---------------------------------------------------------------- the yard: the annex and the dress */
function sthYard(H){const F=H.frame,S=H.style,n=F.cells.length,a=H.slots.annex,N=S.annexN,f=S.flip;
 const x1=F.cells[n-1].x1,x0=F.cells[0].x0,z1=F.cells[0].z1,bay=F.kind==='bay';
 const ax=f>0?x1+(bay?-.6:.8):x0-(bay?-.6:.8),az=bay?z1+.75:z1+.9;
 if(a==='waterJars')sthJars('water',N,ax,az,bay?0:f*PI/2);
 else if(a==='grainJar')sthJars('grain',N,ax,az,bay?0:f*PI/2);
 else if(a==='saltSacks')sthSalt(N,ax,az,bay?0:f*PI/2);
 else if(a==='oven')sthOven(ax,az+.3);
 else if(a==='saddleRack')sthSaddleRack(ax,az,bay?0:f*PI/2);
 else if(a==='dryingRack')sthDryingRack(ax,az+.4,bay?0:f*PI/2);
 const dc=F.cells[0],d=sthDoorOf(H,dc),dk=H.slots.dress;
 if(dk==='sealBoard'||dk==='skull')sthDress(dk,d.x,d.h+.16,dc.z1+.02,0);
 else sthDress(dk,d.x-f*(d.w/2+.55),0,z1+.45,0);}

function sthDraw(H){const F=H.frame,svixOn=typeof SVIX!=='undefined'&&SVIX&&SVIX.on,ab=H.state==='abandoned';
 if(F.kind==='bay')sthBarrelSection(H.lot.w);
 else sthNoCut(()=>box('earth',0,-.06,0,H.lot.w,.06,H.lot.d,P('earth')));
 sthCells(H,ab);
 if(!ab)svNoWalk(()=>sthYard(H));   /* the jars, racks and poles are not floors to stand on */
 sthCountDoors(H);
 if(!svixOn&&!ab&&H.interior)for(const r of H.interior.rooms){const xs=r.poly.map(p=>p[0]),zs=r.poly.map(p=>p[1]);
  const x0=Math.min(...xs),x1=Math.max(...xs),z0=Math.min(...zs),z1=Math.max(...zs);if(r.kind==='cottage'||r.kind==='bedroom')sthDressRoom((x0+x1)/2,(z0+z1)/2,x1-x0,z1-z0);}
 if(ab&&typeof CURREC!=='undefined'&&CURREC)STH_RUINS.push({name:CURREC.name+' (failing)',x:CURREC.x,z:CURREC.z,ry:CURREC.ry,y:CURREC.y,w:H.lot.w,d:H.lot.d});
 STHK.drawn.push({id:H.id,kind:F.kind,site:H.site,standing:H.standing,wear:H.wear,state:H.state,rooms:F.cells.length,annex:H.slots.annex,dress:H.slots.dress});
 return{rooms:F.cells.length};}

/* the defs: one a site and standing (lot sizes cover every frame the site builds at that standing) */
const STH_DEFS=[];
function sthMakeDef(site,standing,seed,w,d,h){const key='sth-'+site+'-'+standing;STH_DEFS.push(key);
 defBuilding({key,name:'Salt-Thirster shack ('+standing+', '+site+')',
  seed,cut:true,w,d,h,front:{},budget:STHMOD.CAP[standing]+20000,
  tags:{types:['dwelling-single'],wealth:STHMOD.TO_WEALTH[standing],style:site,role:'dwelling'},
  note:'Modular Salt-Thirster shack on STHMOD (kits/salt-thirsters/PLAN.md): '+site+', '+standing+'; frame, style and parts from the record; every doorway a leaf, every vent covered; hollow rooms for kits/interiors',
  build(o){o=o||{};const v=o.v|0;
   const hs=o.seed!=null?o.seed:(typeof KMODHOUSE!=='undefined'&&KMODHOUSE.seedFor?KMODHOUSE.seedFor(seed,v,0):KRAND.hash(seed,v,0));
   const Hh=o.house||STHMOD.house({standing,site,seed:hs,id:key+'#'+v,frame:o.frame,wear:o.wear});
   if(typeof CURREC!=='undefined'&&CURREC){CURREC.ix=Hh.state==='abandoned'?{skip:'failing'}:Hh.interior;CURREC.sth=Hh;}
   sthDraw(Hh);}});}
if(typeof defBuilding==='function'){
 sthMakeDef('culvert','raider',9501,12.0,9.0,5.5);
 sthMakeDef('culvert','sworn',9502,12.0,9.0,5.5);
 sthMakeDef('culvert','court',9503,12.0,9.0,5.5);
 sthMakeDef('highway','raider',9504,9.0,9.0,4.0);
 sthMakeDef('highway','sworn',9505,12.0,9.5,4.0);
 sthMakeDef('solta','raider',9506,9.0,9.0,4.0);
 sthMakeDef('solta','sworn',9507,12.0,9.0,4.0);
}

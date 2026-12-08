/* ================================================================= XANADU: modular temples, the hall drawn (PLAN-MODULAR-TEMPLES.md section 5)
   [draw]. xtHall(T, o) draws a temple record's nave and sanctum from the inside, as XTEMPLE.hall(T) (88wb) lays them out: the
   floor, plumb walls with the street door and the portal between the rooms, the columns in the record's wrap, the dais, the wall
   behind it and the Wheel over it, the carpets, exactly the seats the record counts, the hangings and mural bands, the lamp
   wheels and rings, the ceilings. The catalog's pieces (altars, images, banners, lamps, prayer wheels) are not drawn here: each
   is handed to XT_FURN with its place in the world, and the page's furnishing pass (targets/temples/94t) builds them with
   KratorFurniture. What an Order venerates and the catalog does not have yet is drawn here as a plain stand-in (xtVenerate),
   so the throne is not empty: seven pieces are owed (PLAN-MODULAR-TEMPLES.md section 6).
   The def xa_temple_hall takes what the temple defs take (o.v or o.seed, o.order, o.site, o.plan) and o.tier ('temple' |
   'chapel'), so the hall of a temple on the page is that temple's; o.open leaves off the ceilings and the front wall (a view
   from above). This is the hall on its own: the temples' own walls are still solid (step T3 marries the two).
   XT_HALLS lists each hall drawn with its place in the world, for the page's views. Seeds 36201-36299. */
const XT_FURN=[],XT_HALLS=[];
/* the glazed tiles a hall's walls take (the record's style.tile), as panels: the kit's mosaics, and the citadel's zellige, haft-rangi,
   pietra dura and gilt where the page has them (78m); a tile the page lacks falls back to the kit's mosaic */
if(typeof MAT!=='undefined')for(const e of[['xtZel','xZel'],['xtHaft','xHaft'],['xtPietra','xPietra'],['xtGilt','xGiltC'],['xtBTile','xBTile'],['xtLeafT','xLeafTile']])if(MAT[e[1]]&&!KIT.items[e[0]])kdef(e[0],VPLANE,MAT[e[1]]);
const XT_TILE={mosA:'xMosA',mosB:'xMosB',mosC:'xMosC',mosD:'xMosD',zel:'xtZel',haft:'xtHaft',pietra:'xtPietra',gilt:'xtGilt',btile:'xtBTile',leaf:'xtLeafT'};
const xtTile=id=>{const it=XT_TILE[id];return it&&KIT.items[it]?it:'xMosC';};
const XT_FLOOR={tibetan:['vWood',0x7a5636],persian:['xTilesB',0x9fd6d0],turkish:['xTilesB',0xc8d8e8],indian:['vStone',0xe8e2d6]};
/* a wall along x (ax 'x': from u0 to u1 at z = c) or along z (at x = c), t thick, from y to y + h, with an opening [a, b, top] */
function xtWallRun(ax,c,u0,u1,y,h,t,item,col,op){const seg=(a,b,yy,hh)=>{if(b-a<.02||hh<.02)return;
  if(ax==='x')vB(item,(a+b)/2,yy,c,b-a,hh,t,0,col);else vB(item,c,yy,(a+b)/2,t,hh,b-a,0,col);};
 if(!op){seg(u0,u1,y,h);return;}seg(u0,op[0],y,h);seg(op[1],u1,y,h);seg(op[0],op[1],y+op[2],h-op[2]);}
/* a column in the record's wrap: red lacquer with gilt bands, a diaper of mosaic, banded stone, or tile */
function xtColumn(x,y,z,h,r,wrap,col){vB('vStone',x,y,z,r*2.8,.22,r*2.8,0,col.stone);
 if(wrap==='lacquer'){vPst(XT_SHAFT,x,y+.22,z,r,h-.6,col.hall);for(const f of[.12,.5,.86])vPst('xColG',x,y+.22+(h-.6)*f,z,r+.02,.1,col.gold);}
 else if(wrap==='diaper')kput('xDrumM',[x,y+.22,z],null,[r,h-.6,r],null);
 else if(wrap==='tile')kput('xDrumT',[x,y+.22,z],null,[r,h-.6,r],col.dome);
 else{vPst('xColS',x,y+.22,z,r,h-.6,col.stone);for(let k=1;k<6;k++)vPst('xColS',x,y+.22+(h-.6)*k/6,z,r+.03,.07,col.gold);}
 vB(XT_MATTE,x,y+h-.38,z,r*3.2,.2,r*3.2,0,col.gold);vB(XT_MATTE,x,y+h-.18,z,r*4.2,.18,r*4.2,0,col.trim);}
/* a ring of lamps hung from the ceiling: its rim, eight spokes (the faith's wheel), a lamp at each, three chains */
function xtLampRing(x,y,z,r,top,col,spokes){const n=16;
 for(let k=0;k<n;k++){const a=k/n*TAU,b=(k+1)/n*TAU;vBeam([x+Math.sin(a)*r,y,z+Math.cos(a)*r],[x+Math.sin(b)*r,y,z+Math.cos(b)*r],.07,col.gold,'xGoldB');}
 for(let k=0;k<8;k++){const a=k/8*TAU,px=x+Math.sin(a)*r,pz=z+Math.cos(a)*r;if(spokes)vBeam([x,y,z],[px,y,pz],.05,col.gold,'xGoldB');
  vPst('xColG',px,y+.03,pz,.05,.1,col.gold);vBall('vBulb',px,y+.2,pz,.08);}
 for(let k=0;k<3;k++){const a=k/3*TAU+.3;vBeam([x+Math.sin(a)*r,y,z+Math.cos(a)*r],[x,top,z],.025,col.dark);}}
/* a mesh of several materials as one mesh a material, the geometry's attributes shared, the index cut by its groups: a pack's
   flattening (KCITY.flattenProto) keeps a mesh's first material only, and the Order's image is painted stone with gilt */
const XT_SPLIT={};
function xtSplitGroups(m){if(!m||!Array.isArray(m.material)||!m.geometry.groups.length)return;const G=m.geometry,P=m.parent;
 const parts=XT_SPLIT[G.uuid]||(XT_SPLIT[G.uuid]=G.groups.map(g=>{const q=new THREE.BufferGeometry();for(const a in G.attributes)q.setAttribute(a,G.attributes[a]);
  q.setIndex(new THREE.BufferAttribute(G.index.array.subarray(g.start,g.start+g.count),1));q.computeBoundingSphere();return[q,g.materialIndex];}));
 for(const e of parts){const n=new THREE.Mesh(e[0],m.material[e[1]]);n.position.copy(m.position);n.rotation.copy(m.rotation);n.scale.copy(m.scale);n.userData=Object.assign({},m.userData);P.add(n);}
 P.remove(m);}
/* what an Order venerates, where the catalog has no piece for it yet: a plain stand-in on the throne (i: the hall's item) */
function xtVenerate(i,y,col){const x=i.x,z=i.z,w=i.w,h=i.h,g=col.gold;xtReg(i.name+' (stand-in: the piece is owed)',x,z,w/2,y+h);
 if(i.id==='eye'){vPst('xColG',x,y,z,.09,h*.4,g);const cy=y+h*.62,r=Math.min(w*.42,h*.34);
  /* an almond of gilt, the white, the iris in the Order's colour, the pupil: discs turned to face the nave */
  for(const e of[[r,r*.62,'xDiscG',g,0],[r*.84,r*.48,'xDisc',col.white,.03],[r*.36,r*.36,'xDisc',col.hall,.06],[r*.15,r*.15,'xDisc',xC(XPAL.black),.09]])
   kput(e[2],[x,cy,z+e[4]],qEuler(Math.PI/2,0,0),[e[0],.05,e[1]],e[3]);}
 if(i.id==='openrecord'){   /* the Open Record: a great book lying open on a lectern, its two leaves, the Order's device over it */
  vB(XT_MATTE,x,y,z,.7,h*.34,.6,0,col.dark);kput(XT_MATTE,[x,y+h*.34+.16,z+.05],qEuler(-.5,0,0),[w*.9,.08,.9],col.dark);
  for(const s of[-1,1])kput(XT_MATTE,[x+s*w*.21,y+h*.34+.23,z+.09],qEuler(-.5,0,s*.06),[w*.4,.06,.74],col.white);kput('xGoldB',[x,y+h*.34+.25,z+.1],qEuler(-.5,0,0),[.04,.07,.76],g);
  if(h>=2){for(const u of[-1,1])vPst('xColG',x+u*w*.5,y,z-.1,.04,h*.9,g);kput('xDisc',[x,y+h*.86,z-.1],qEuler(Math.PI/2,0,0),[.4,.05,.4],col.trim);vB('xGoldB',x,y+h*.9,z-.1,w+.1,.05,.06,0,g);}}   /* low (an image behind): no frame over the book */
 else if(i.id==='record'){vB(XT_MATTE,x,y,z,w*.8,.5,.7,0,col.dark);vB(XT_MATTE,x,y+.5,z,w*.62,.5,.5,0,col.hall);
  for(const u of[-.22,.22])vB('xGoldB',x+u*w,y+.48,z,.07,.56,.54,0,g);vB('xGoldB',x,y+1.0,z,w*.66,.06,.54,0,g);if(h>=2)kput('xDisc',[x,y+1.7,z],qEuler(Math.PI/2,0,0),[.42,.05,.42],col.trim);else kput('xDisc',[x,y+1.07,z+.28],null,[.3,.03,.3],col.trim);}   /* low (an image behind): the device on the lid */
 else if(i.id==='bush'){const k=Math.min(1,h/2.2);kput('xDrumW',[x,y,z],null,[.55*k,.6*k,.55*k],g);for(const e of[[0,.95,0,.6],[-.3,.85,.1,.42],[.32,.8,-.08,.42],[.05,1.25,.05,.4],[-.1,.78,-.28,.36]])
   kput('xLeaf',[x+e[0]*k,y+e[1]*k,z+e[2]*k],null,[e[3]*k,e[3]*.85*k,e[3]*k],xC(0x2f6a34));}   /* k: smaller under an image */
 else if(i.id==='prism'){vB(XT_MATTE,x,y,z,.9,.7,.9,0,col.hall);for(const sx of[-1,1])for(const sz of[-1,1])vPst('xColG',x+sx*.36,y+.7,z+sz*.36,.03,1.1,g);
  vB('xGoldB',x,y+1.8,z,.82,.06,.82,0,g);kput('xOpalB',[x,y+1.25,z],qEuler(.6,.7,.3),[.42,.42,.42],null);}
 else if(i.id==='sleeper'){vB(XT_MATTE,x,y,z,w,.5,.9,0,col.hall);vB('xGoldB',x,y+.5,z,w+.06,.06,.96,0,g);
  kput('xPaintBall',[x-.1,y+.74,z],null,[w*.36,.2,.26],g);vBall('xPaintBall',x+w*.36,y+.8,z,.19,g);kput('xPaintBall',[x+w*.36,y+.62,z],null,[.26,.1,.3],col.white);}
 else if(i.id==='bow'){const cy=y+h*.62,r=Math.min(w*.5,h*.4);vPst('xColG',x-w*.4,y,z,.05,h*.9,g);vPst('xColG',x+w*.4,y,z,.05,h*.9,g);
  for(let k=0;k<8;k++){const a=-.9+k*.225,b=a+.225;vBeam([x+Math.sin(a)*r*1.2,cy+Math.cos(a)*r*.5,z],[x+Math.sin(b)*r*1.2,cy+Math.cos(b)*r*.5,z],.07,col.dark);}
  vB(XT_MATTE,x,y+h*.3,z,w*.86,.1,.07,0,col.hall);vB('xGoldB',x-w*.36,y+h*.3-.03,z,.2,.16,.1,0,g);vB('xGoldB',x+w*.4,y+h*.3-.01,z,.05,.12,.09,0,g);}
 else if(i.id==='lily'){kput('xDrumS',[x,y,z],null,[.7,.5,.7],col.stone);kput('xDiscWater',[x,y+.48,z],null,[.62,.04,.62],xC(XPAL.water));
  const sh=Math.min(1.5,Math.max(.7,h-1.0));vPst(XT_SHAFT,x,y+.5,z,.035,sh,xC(0x3f7a34));for(const u of[-1,1])kput('xLeaf',[x+u*.22,y+.5+sh*.45,z],null,[.2,.05,.1],xC(0x3f7a34));
  for(let k=0;k<6;k++){const a=k/6*TAU;kput('xConeW',[x+Math.sin(a)*.16,y+.5+sh,z+Math.cos(a)*.16],qEuler(Math.cos(a)*.75,0,-Math.sin(a)*.75),[.13,.55,.13],col.white);}
  vBall('xGold',x,y+.58+sh,z,.09,g);kput('xDiscG',[x,y+.06,z+.95],null,[.2,.1,.2],g);}
 else vB('xGoldB',x,y,z,w*.5,h*.6,.5,0,g);}

function xtHall(T,o){reseed(36201+(T.seed%97));const H=XTEMPLE.hall(T),col=xtCols(T),O=XORDER.get(T.style.order),N=H.nave,A=H.sanctum,t=N.t,y0=XTEMPLE.HALL_FLOOR,open=!!o.open;
 const fl=XT_FLOOR[T.style.family]||XT_FLOOR.tibetan,flC=xC(fl[1]),plaster=xC(XPAL.wash[2]),C=VERN.cur,oy=C.o.y==null?0:C.o.y,roomH=r=>r==='nave'?N.h:A.h;
 xtReg('Temple hall'+(O?', '+O.order:''),0,(A.z0+N.z1)/2,Math.max(N.x1,(N.z1-A.z0)/2),y0+A.h);
 /* the floor under both rooms and their walls */
 vB('vStone',0,0,(N.z0+N.z1)/2,N.x1-N.x0+2*t+.4,y0-.02,N.z1-N.z0+2*t+.4,0,col.stone);vB('vStone',0,0,(A.z0+A.z1)/2,A.x1-A.x0+2*t+.4,y0-.02,A.z1-A.z0+2*t+.4,0,col.stone);
 vB(fl[0],0,y0-.02,(N.z0+N.z1)/2,N.x1-N.x0,.02,N.z1-N.z0+t,0,flC);vB(fl[0],0,y0-.02,(A.z0+A.z1)/2,A.x1-A.x0,.02,A.z1-A.z0+t,0,flC);
 /* the walls: the nave's in plaster with a dado, the sanctum's in the Order's colour */
 const zp=H.portal.z,pw=H.portal.w/2;
 for(const s of[-1,1]){xtWallRun('z',s*(N.x1+t/2),N.z0-t,N.z1+t,y0,N.h,t,'xWashB',plaster);xtWallRun('z',s*(A.x1+t/2),A.z0-t,A.z1,y0,A.h,t,'xWashB',col.hall);
  vB(XT_MATTE,s*(N.x1-.02),y0,(N.z0+N.z1)/2,.03,1.0,N.z1-N.z0,0,col.band);}
 xtWallRun('x',A.z0-t/2,A.x0-t,A.x1+t,y0,A.h,t,'xWashB',col.hall);
 /* the wall between the rooms, the portal through it: the nave's side to the nave's height, the sanctum's above */
 xtWallRun('x',zp,-(N.x1+t),N.x1+t,y0,N.h,2*t-.02,'xWashB',plaster,[-pw,pw,H.portal.h]);
 if(A.h>N.h+.05)xtWallRun('x',zp-t/2,A.x0-t,A.x1+t,y0+N.h,A.h-N.h,t,'xWashB',col.hall);
 for(const s of[-1,1])vB(XT_MATTE,s*(pw+.14),y0,zp,.28,H.portal.h+.3,2*t+.06,0,col.band);vB(XT_MATTE,0,y0+H.portal.h,zp,H.portal.w+.9,.3,2*t+.08,0,col.gold);
 if(!open){xtWallRun('x',N.z1+t/2,-(N.x1+t),N.x1+t,y0,N.h,t,'xWashB',plaster,[-H.door.w/2,H.door.w/2,H.door.h]);}
 /* the windows the record gives the nave's side walls, lit from outside */
 for(const k of Object.keys(T.slots)){const m=/^nave\.([EW])\.0\.(\d+)$/.exec(k);if(!m)continue;const nm=XTEMPLE.massOf(T.frame,'nave'),nb=Math.max(1,Math.floor(nm.d/3.2)),bw=nm.d/nb;
  const s=m[1]==='E'?1:-1,z=nm.cz-nm.d/2+bw*(+m[2]+.5),hi=N.h>4.2,sill=hi?N.h*.42:.95,wh=hi?1.8:1.3;if(z<N.z0+.6||z>N.z1-.6)continue;
  vB(T.slots[k]==='glass'?'xStainedB':'vWinLit',s*(N.x1-.03),y0+sill,z,.04,wh,1.0,0);vB(XT_MATTE,s*(N.x1-.05),y0+sill-.1,z,.06,.1,1.3,0,col.trim);vB(XT_MATTE,s*(N.x1-.05),y0+sill+wh,z,.06,.1,1.3,0,col.trim);}
 /* the columns */
 for(const c of H.cols){xtReg('column',c.x,c.z,c.r+.2,y0+c.h);xtColumn(c.x,y0,c.z,c.h,c.r,T.style.wrap,col);}
 let seats=0,sx0=Infinity,sx1=-Infinity,sz0=Infinity,sz1=-Infinity;
 for(const i of H.items){const y=y0+(i.y==null?0:i.y),h=roomH(i.room);
  if(i.kind==='piece'){if(i.seat){seats++;sx0=Math.min(sx0,i.x);sx1=Math.max(sx1,i.x);sz0=Math.min(sz0,i.z);sz1=Math.max(sz1,i.z);}const p=loc(C.x,C.z,i.x,i.z,C.ry);XT_FURN.push({key:i.key,layer:i.layer,x:p[0],z:p[1],ry:i.ry+C.ry,floorY:oy+y,ceilingY:oy+y0+h,spoke:i.spoke,hall:H.id});}
  else if(i.kind==='dais'){if(i.step===0)xtReg('the throne\'s dais',i.x,i.z,i.w/2,y0+1.6);vB(XT_MATTE,i.x,y,i.z,i.w,i.h,i.d,0,i.step%2?col.band:col.hall);vB('xGoldB',i.x,y+i.h-.07,i.z+i.d/2+.01,i.w+.02,.07,.03,0,col.gold);
   for(const s of[-1,1])vB('xGoldB',i.x+s*(i.w/2+.01),y+i.h-.07,i.z,.03,.07,i.d,0,col.gold);}
  else if(i.kind==='venerate')xtVenerate(i,y,col);
  else if(i.kind==='image'){   /* the Order's cult image: the statue (77a, drawn by 77b's xnStatue) where the page carries them, else its block */
   const k=typeof XA_STATUES!=='undefined'?XA_STATUES.findIndex(q=>q.id===i.id):-1;xtReg(i.name+(k<0?' (the statue is not on this page)':''),i.x,i.z,Math.max(i.w,i.d)/2,y+(i.plinth==null?0:i.plinth)+i.h);
   const p=i.plinth==null?0:i.plinth;if(p){vB(XT_MATTE,i.x,y,i.z,i.w*.92,p,i.d*.92,0,col.band);vB('xGoldB',i.x,y+p-.07,i.z,i.w*.92+.04,.07,i.d*.92+.04,0,col.gold);}
   if(k>=0&&typeof xnStatue==='function')xtSplitGroups(xnStatue(C.G,k,i.x,y+p,i.z,0,i.s));else vB(XT_MATTE,i.x,y+p,i.z,i.w,i.h,i.d,0,col.stone);}
  else if(i.kind==='back'){xtReg(XTEMPLE.PARTS[i.part].name+' (behind the throne)',i.x,i.z,i.w/2,y+i.h);
   if(i.part==='mural'){kput(xtTile(i.tile),[i.x,y+i.h/2,i.z],null,[i.w,i.h,1],null);for(const s of[-1,1])vB('xGoldB',i.x+s*(i.w/2+.04),y,i.z+.02,.09,i.h,.05,0,col.gold);vB('xGoldB',i.x,y+i.h,i.z+.02,i.w+.18,.1,.06,0,col.gold);}
   else if(i.part==='hanging'){vB('vClothB',i.x,y+.4,i.z+.02,i.w*.8,i.h-.5,.04,0,col.band);for(const s of[-1,1])vB('xGoldB',i.x+s*i.w*.4,y+.4,i.z+.03,.08,i.h-.5,.05,0,col.gold);vB('xGoldB',i.x,y+i.h-.15,i.z+.03,i.w*.86,.1,.07,0,col.gold);}
   else if(i.part==='aedicule'){vB(XT_MATTE,i.x,y,i.z+.02,i.w*.72,i.h-.6,.05,0,col.band);for(const s of[-1,1])vPst('xColG',i.x+s*i.w*.4,y,i.z+.25,.13,i.h-.7,col.gold);
    vB('xGoldB',i.x,y+i.h-.7,i.z+.25,i.w*.92,.25,.5,0,col.gold);kput('xPyrG',[i.x,y+i.h-.45,i.z+.25],null,[i.w*.92,.55,.5],col.gold);}
   else if(i.part==='jaliscreen'){vB(XT_MATTE,i.x,y,i.z+.01,i.w*.9,i.h-.3,.03,0,col.band);kput('xJali',[i.x,y+(i.h-.3)/2,i.z+.06],null,[i.w*.9,i.h-.3,1],col.white);}
   else{kput(xtTile(i.tile),[i.x,y+i.h*.45,i.z+.01],null,[i.w*.7,i.h*.9,1],null);xnArch(i.part==='muqarnas'?'xArchM':'xArchP',i.x,y,i.z,0,i.w*.86,i.h,.34,i.part==='muqarnas'?null:col.band,{open:true});
    if(i.part==='muqarnas')for(let k=0;k<5;k++)vB('xGoldB',i.x,y+i.h*.62+k*.16,i.z+.3-k*.05,i.w*(.5-k*.08),.14,.1,0,col.gold);}}
  else if(i.kind==='wheel'){kput('xDiscG',[i.x,y,i.z],qEuler(Math.PI/2,0,0),[i.r,.05,i.r],col.gold);for(let k=0;k<4;k++)kput(XT_MATTE,[i.x,y,i.z+.04],qEuler(0,0,k*Math.PI/4),[i.r*1.86,.06,.03],col.hall);
   kput('xDiscG',[i.x,y,i.z+.05],qEuler(Math.PI/2,0,0),[i.r*.2,.05,i.r*.2],col.gold);}
  else if(i.kind==='carpet'){xtReg('carpet',i.x,i.z,i.w/2,y+.1);vB('vClothB',i.x,y,i.z,i.w,.025,i.d,0,col.band);vB('vClothB',i.x,y+.005,i.z,i.w-.5,.03,i.d-.5,0,col.hall.clone().lerp(col.band,.35));}
  else if(i.kind==='runner'){vB('vClothB',i.x,y+.012,i.z,i.w,.04,i.d,0,xC(O&&O.key!=='white'&&O.key!=='crimson'?O.wall:XPAL.red));for(const s of[-1,1])vB('vClothB',i.x+s*(i.w/2-.08),y+.016,i.z,.09,.04,i.d,0,col.gold);}
  else if(i.kind==='seat'){seats++;sx0=Math.min(sx0,i.x);sx1=Math.max(sx1,i.x);sz0=Math.min(sz0,i.z);sz1=Math.max(sz1,i.z);
   if(i.part==='mats')vB('vThatchB',i.x,y,i.z,.66,.03,.85,0,xC(0xc8b078));
   else if(i.part==='desks'){   /* a reading place: a low desk with a book open on it, a cushion before it; the reader faces the throne */
    vB('vWood',i.x,y,i.z-.3,.9,.34,.42,0,col.dark);vB(XT_MATTE,i.x,y+.34,i.z-.3,.5,.035,.3,0,col.white);vB(XT_MATTE,i.x,y+.345,i.z-.3,.02,.04,.3,0,col.trim);vB('vClothB',i.x,y,i.z+.32,.5,.1,.5,0,col.hall);}
   else if(i.part==='saf'){vB('vClothB',i.x,y,i.z,.6,.02,.98,0,col.band);vB('vClothB',i.x,y+.004,i.z-.06,.42,.022,.7,0,col.hall.clone().lerp(col.white,.25));}
   else{vB('vClothB',i.x,y,i.z,.52,.1,.52,0,col.hall);vB('vClothB',i.x,y+.1,i.z,.42,.05,.42,0,col.band);}}
  else if(i.kind==='hanging'){const x=i.face*(N.x1-.04);vB('vClothB',x,y,i.z,.04,i.h,i.w,0,col.hall);vB('xGoldB',x-i.face*.01,y+i.h-.1,i.z,.05,.1,i.w+.1,0,col.gold);vB('xGoldB',x-i.face*.01,y,i.z,.05,.08,i.w,0,col.gold);}
  else if(i.kind==='muralband')kput(xtTile(i.tile),[i.face*(N.x1-.04),y+i.h/2,i.z],qEuler(0,-i.face*Math.PI/2,0),[i.w,i.h,1],null);
  else if(i.kind==='gallery'){xtReg('the gallery',0,i.z,i.w/2,y+1);vB('vWood',0,y-.26,i.z,i.w,.26,i.d,0,col.dark);const ze=i.z-i.d/2;
   vB(XT_MATTE,0,y+.9,ze,i.w,.08,.1,0,col.gold);for(let k=0;k<=Math.round(i.w/1.2);k++)vB(XT_MATTE,-i.w/2+i.w*k/Math.round(i.w/1.2),y,ze,.07,.9,.07,0,col.band);
   for(const s of[-1,1])xtColumn(s*i.w*.28,y0,ze+.2,i.y-.26,.22,T.style.wrap,col);}
  else if(i.kind==='lightshaft'){xtReg('the shaft of daylight',i.x,i.z,i.r,y0+h);vB('vWinLit',i.x,y0+h-.06,i.z,i.r*2.2,.05,i.r*2.2,0);if(!o.lit)vB('vWinLit',i.x,y0+2.4,i.z+.4,.16,h-2.5,.16,0);}   /* o.lit: the host lights the hall from XTEMPLE.lights, and the beam's stand-in is left out */
  else if(i.kind==='boxwall'){const R=i.room==='nave'?N:A,x=i.face*(R.x1-.2),dz=(i.z1-i.z0)/i.cols;xtReg(i.title?'Shelf: '+i.title+' ('+i.count+' boxes)':'scripture boxes ('+i.count+')',x,(i.z0+i.z1)/2,(i.z1-i.z0)/2,y0+h);
   if(i.title)vB('xGoldB',x-i.face*.24,y0+1.5,(i.z0+i.z1)/2,.02,.16,.7,0,col.gold);   /* the shelf's plate, where its book is named */
   for(let r=0;r<i.rows;r++)for(let q=0;q<i.cols;q++){vB('vWood',x,y+.5+r*.42,i.z0+dz*(q+.5),.36,.34,dz-.08,0,(r+q)%3===0?col.band:(r+q)%3===1?col.hall:col.dark);vB('xGoldB',x-i.face*.185,y+.6+r*.42,i.z0+dz*(q+.5),.012,.1,.16,0,col.gold);}
   vB('vWood',x,y,(i.z0+i.z1)/2,.44,.5,i.z1-i.z0,0,col.dark);}
  /* a library's gallery: the walk on its brackets, a rail at its edge; the flight up to it, solid under its treads */
  else if(i.kind==='stackwalk'){const xw=i.face*(N.x1-i.w/2),xe=i.face*(N.x1-i.w),zc=(i.z0+i.z1)/2,len=i.z1-i.z0,nb=Math.max(2,Math.round(len/2.4));xtReg('the library\'s gallery',xw,zc,len/2,y+1);
   vB('vWood',xw,y-.2,zc,i.w,.2,len,0,col.dark);vB('xGoldB',xe,y+.95,zc,.06,.07,len,0,col.gold);
   for(let k=0;k<=Math.round(len/.9);k++)vB(XT_MATTE,xe,y,i.z0+len*k/Math.round(len/.9),.05,.95,.05,0,col.band);
   for(let k=0;k<=nb;k++){const z=i.z0+len*k/nb;vBeam([i.face*(N.x1-.05),y-1.25,z],[xe+i.face*.12,y-.2,z],.07,col.dark);vB('vWood',xw,y-.34,z,i.w,.14,.16,0,col.dark);}}
  else if(i.kind==='stackstair'){const xw=i.face*(N.x1-i.w/2),xe=i.face*(N.x1-i.w),run=i.z1-i.z0,n=Math.max(4,Math.round(i.y1/.19)),rise=i.y1/n,tr=run/n;xtReg('the flight to the gallery',xw,(i.z0+i.z1)/2,run/2,y0+i.y1);
   for(let k=0;k<n;k++)vB('vWood',xw,y0,i.z0+tr*(k+.5),i.w,rise*(k+1),tr+.01,0,col.dark);
   vBeam([xe,y0+.95,i.z0],[xe,y0+i.y1+.95,i.z1],.035,col.gold,'xGoldB');for(let k=0;k<=4;k++)vB(XT_MATTE,xe,y0+i.y1*k/4,i.z0+run*k/4,.05,.95,.05,0,col.band);}
  /* a listening horn through the wall: a bronze trumpet on a trestle, its mouth to the room, its throat into the wall toward its fissure */
  else if(i.kind==='horn'){const x1=i.face*(N.x1+.1),R0=[.05,.09,.16,.27,.4];xtReg('listening horn '+(i.n+1),i.x,i.z,.6,y+.6);
   for(let k=0;k<4;k++){const xa=x1-i.face*(k*.42),xb=x1-i.face*((k+1)*.42);vBeam([xa,y+k*.02,i.z],[xb,y+(k+1)*.02,i.z],(R0[k]+R0[k+1])/2,col.gold,'xGoldB');}
   for(const s of[-1,1])vBeam([x1-i.face*1.2,y0,i.z+s*.3],[x1-i.face*1.05,y-.2,i.z],.035,col.dark);}
  else if(i.kind==='readstand'){   /* the stand before a shelf, its book open on it: where the shelf's book of lore is read */
   const q=qEuler(0,i.ry,0);vPst(XT_SHAFT,i.x,y,i.z,.05,1.0,col.dark);vB('vStone',i.x,y,i.z,.34,.06,.34,0,col.stone);
   kput('vWood',[i.x,y+1.05,i.z],q.clone().multiply(qEuler(-.45,0,0)),[.62,.04,.46],col.dark);kput(XT_MATTE,[i.x,y+1.085,i.z],q.clone().multiply(qEuler(-.45,0,0)),[.5,.03,.36],col.white);}
  else if(i.kind==='lamptier'){const x0=i.face*(N.x1-.2);xtReg('wall of lamps ('+i.count+')',x0,(i.z0+i.z1)/2,(i.z1-i.z0)/2,y0+2.6);
   for(let t=0;t<i.tiers;t++)vB('vWood',x0-i.face*(i.tiers-1-t)*.3,y0,(i.z0+i.z1)/2,.3,.5+t*.42,i.z1-i.z0,0,col.dark);
   for(let k=0;k<i.count;k++){const t=k%i.tiers,q=Math.floor(k/i.tiers),lx=x0-i.face*(i.tiers-1-t)*.3,lz=i.z0+(i.z1-i.z0)*(q+.5)/i.per,ly=y0+.5+t*.42;vPst('xColG',lx,ly,lz,.055,.09,col.gold);vBall('vBulb',lx,ly+.13,lz,.035);}}
  else if(i.kind==='bowrack'){const x0=i.face*(N.x1-.08),th=Math.min(1.7,(h-1.2)/i.tiers);xtReg('wall of bows ('+i.count+')',x0,(i.z0+i.z1)/2,(i.z1-i.z0)/2,y0+h);
   for(let t=0;t<i.tiers;t++)vB('vWood',x0-i.face*.06,y0+.9+t*th+th*.78,(i.z0+i.z1)/2,.1,.08,i.z1-i.z0,0,col.dark);
   for(let k=0;k<i.count;k++){const t=k%i.tiers,q=Math.floor(k/i.tiers),z=i.z0+(i.z1-i.z0)*(q+.5)/i.per,yb=y0+.9+t*th,xb=x0-i.face*.1;
    vBeam([xb,yb,z],[xb-i.face*.14,yb+th*.4,z],.028,col.dark);vBeam([xb-i.face*.14,yb+th*.4,z],[xb,yb+th*.8,z],.028,col.dark);}}
  else if(i.kind==='lightwall'){const x=i.face*(N.x1-.03),dz=(i.z1-i.z0)/i.cols,dy=(i.y1-i.y0)/i.rows,OC=XORDER.list;xtReg('the Light Wall ('+i.count+' lights)',x,(i.z0+i.z1)/2,(i.z1-i.z0)/2,y0+i.y1);
   for(let r=0;r<i.rows;r++)for(let q=0;q<i.cols;q++)vB('xStainedB',x,y0+i.y0+r*dy+.08,i.z0+dz*(q+.5),.04,dy-.16,dz-.16,0,xC(OC[(r*3+q)%8].wall).lerp(col.white,.25));
   for(let q=0;q<=i.cols;q++)vB(XT_MATTE,x-i.face*.03,y0+i.y0,i.z0+dz*q,.08,i.y1-i.y0,.1,0,col.dark);for(let r=0;r<=i.rows;r++)vB(XT_MATTE,x-i.face*.03,y0+i.y0+r*dy-.05,(i.z0+i.z1)/2,.08,.1,i.z1-i.z0,0,col.dark);}
  else if(i.kind==='lightbands'&&!o.lit){const OC=XORDER.list,dz=(i.z1-i.z0)/i.n;for(let k=0;k<i.n;k++)vB(XT_MATTE,i.x1-2.6-k*.25,y0+.006+k*.001,i.z0+dz*(k+.5),5.2,.012,dz*.72,0,xC(OC[k].wall).lerp(col.white,.3));}
  else if(i.kind==='rill'){vB('xWaterB',i.x,y-.01,i.z,i.w,.03,i.d,0,xC(XPAL.water));for(const s of[-1,1])vB('vStone',i.x+s*(i.w/2+.05),y-.01,i.z,.1,.035,i.d,0,col.stone);}
  else if(i.kind==='hearth'){xtReg('tea hearth',i.x,i.z,.8,y+1);vB('vStone',i.x,y,i.z,i.w,.35,i.d,0,col.stone);vB('vDarkB',i.x,y+.35,i.z,i.w-.4,.03,i.d-.4,0);for(const e of[[-.3,-.2],[.3,.15],[0,.35]]){vBall('xGold',i.x+e[0],y+.56,i.z+e[1],.17,col.gold);vPst('xColG',i.x+e[0],y+.36,i.z+e[1],.13,.08,col.gold);}}
  else if(i.kind==='basin'){xtReg('lily basin',i.x,i.z,i.r+.1,y+.7);kput('xDrumS',[i.x,y,i.z],null,[i.r,.45,i.r],col.stone);kput('xDiscWater',[i.x,y+.44,i.z],null,[i.r*.86,.03,i.r*.86],xC(XPAL.water));kput('xConeW',[i.x,y+.46,i.z],null,[.07,.14,.07],col.white);}
  else if(i.kind==='wheelcover')vB('vClothB',i.face*(N.x1-.46),y+.02,i.z,.1,i.h,i.w,0,col.hall);
  else if(i.kind==='altarlamp'){vPst('xColG',i.x,y,i.z,.09,.22,col.gold);vPst('xColG',i.x,y+.22,i.z,.13,.05,col.gold);vBall('vBulb',i.x,y+.33,i.z,.055);}
  else if(i.kind==='hanglamp'){vBeam([i.x,y+.25,i.z],[i.x,y0+h,i.z],.015,col.dark);vPst('xColG',i.x,y,i.z,.11,.2,col.gold);vBall('vBulb',i.x,y+.1,i.z,.07);}
  else if(i.kind==='collamp'){vB('xGoldB',i.x,y-.1,i.z,.2,.05,.2,0,col.gold);vPst('xColG',i.x,y-.05,i.z,.05,.1,col.gold);vBall('vBulb',i.x,y+.1,i.z,.06);}
  else if(i.kind==='lampwheel'){xtReg('wheel of butter lamps',i.x,i.z,i.r,y0+h);xtLampRing(i.x,y,i.z,i.r,y0+h,col,true);}
  else if(i.kind==='rings'){xtReg('rings of lamps',i.x,i.z,i.r,y0+h);xtLampRing(i.x,y,i.z,i.r,y0+h,col,false);xtLampRing(i.x,y+.7,i.z,i.r*.66,y0+h,col,false);xtLampRing(i.x,y+1.3,i.z,i.r*.36,y0+h,col,true);}
  else if(i.kind==='ceil'&&!open){const R=i.room==='nave'?N:A,cx=0,cz=(R.z0+R.z1)/2,w=R.x1-R.x0+2*t,d=R.z1-R.z0+2*t,yc=y0+R.h,p=i.part;
   if(p==='domeceil'){const r=Math.min(R.x1-R.x0,R.z1-R.z0)*.4,dh=.3+7*r*.16;xnSlab('xWashB',cx,yc,cz,w,.3,d,0,plaster,[-r,r,-r,r]);
    /* the square the dome stands on, closed above it */
    for(const s of[-1,1]){vB(XT_MATTE,cx,yc,cz+s*(r+.06),2*r+.24,dh,.12,0,col.dome);vB(XT_MATTE,cx+s*(r+.06),yc,cz,.12,dh,2*r,0,col.dome);}vB(XT_MATTE,cx,yc+dh,cz,2*r+.24,.1,2*r+.24,0,col.dome);
    /* the dome from below: rings stepping in and up, a ring of lit windows at its foot, the Order's colour and gold */
    /* each ring's disc reaches out to the ring below it (k-1's radius): the step's ledge, so the rings stand on each other */
    for(let k=0;k<7;k++){const rr=r*(1.04-k*.14),rd=k?rr+r*.14:rr,yy=yc+.3+k*r*.16;kput(k%2?'xDiscG':'xDisc',[cx,yy,cz],null,[rd,.08,rd],k%2?col.gold:col.dome);
     if(k<6)for(let q=0;q<12;q++){const a=q/12*TAU,r2=rr-.02;vB(k===0?'vWinLit':XT_MATTE,cx+Math.sin(a)*r2,yy,cz+Math.cos(a)*r2,k===0?.5:.4,r*.16,.05,a,k===0?null:(q%2?col.dome:col.white));}}}
   else if(p==='lanternwell'){const r=Math.min(R.x1-R.x0,R.z1-R.z0)*.24;xnSlab('xWashB',cx,yc,cz,w,.3,d,0,plaster,[-r,r,-r,r]);
    for(const s of[-1,1]){vB('vWinLit',cx,yc+.3,cz+s*r,2*r,2.2,.05,0);vB('vWinLit',cx+s*r,yc+.3,cz,.05,2.2,2*r,0);}vB(XT_MATTE,cx,yc+2.5,cz,2*r+.2,.1,2*r+.2,0,col.hall);}
   else{vB('xWashB',cx,yc,cz,w,.3,d,0,plaster);const nb=Math.max(2,Math.round((R.z1-R.z0)/1.3));
    for(let k=0;k<nb;k++)vB('vWood',cx,yc-.22,R.z0+(R.z1-R.z0)*(k+.5)/nb,R.x1-R.x0,.22,.18,0,col.dark);
    if(p==='coffers'||p==='muqvault'){const nx=Math.max(2,Math.round((R.x1-R.x0)/1.3));for(let k=1;k<nx;k++)vB('vWood',R.x0+(R.x1-R.x0)*k/nx,yc-.2,cz,.18,.2,R.z1-R.z0,0,col.dark);
     for(let a=0;a<nx;a++)for(let b=0;b<nb-1;b++)vB(p==='muqvault'?'xGoldB':XT_MATTE,R.x0+(R.x1-R.x0)*(a+.5)/nx,yc-.05,R.z0+(R.z1-R.z0)*(b+1)/nb,(R.x1-R.x0)/nx-.3,.04,(R.z1-R.z0)/nb-.3,0,p==='muqvault'?col.gold:((a+b)%2?col.hall:col.trim));}
    if(p==='roundels'){const nx=Math.max(2,Math.round((R.x1-R.x0)/1.6));for(let a=0;a<nx;a++)for(let b=0;b<nb-1;b++)kput('xDiscG',[R.x0+(R.x1-R.x0)*(a+.5)/nx,yc-.03,R.z0+(R.z1-R.z0)*(b+1)/nb],null,[.32,.04,.32],(a+b)%2?col.gold:col.hall);}}}}
 if(seats)xtReg('the nave\'s seats ('+seats+')',(sx0+sx1)/2,(sz0+sz1)/2,Math.max(sx1-sx0,sz1-sz0)/2+.4,y0+.2);
 const wp=loc(C.x,C.z,0,0,C.ry);XT_HALLS.push({id:H.id,order:H.order,x:wp[0],z:wp[1],ry:C.ry,y:oy+y0,hall:H,seats,open});}

function xtHallBuild(G,o){const tier=o.tier==='chapel'?'chapel':'temple',ti=tier==='temple'?1:0,v=o.v|0;
 /* o.grand: a grand chapel of Qiblai's hall (88wc), o.order its Order */
 if(o.grand&&!o.order)o=Object.assign({},o,{order:XORDER.keys[((v%8)+8)%8]});
 const T=o.temple||(o.grand?XTEMPLE.grand(o.order,{world:o.world,id:'qb_grand_'+o.order+'.hall'+(o.open?'.open':'')}):null)||XTEMPLE.temple({tier,order:o.order,site:o.site,plan:o.plan,seed:o.seed!=null?o.seed:KMODHOUSE.seedFor(36101,ti,v),
  id:o.id!=null?o.id:'xa_temple_hall.'+tier+(o.order?'.'+o.order:'')+'#'+v+(o.open?'.open':''),world:o.world});
 G.userData.xtemple=T;G.userData.xthall=true;xtHall(T,o);}
function buildXaTempleHall(G,o){reseed(36211+(o.v|0));xtHallBuild(G,o);}
/* a grand chapel's hall, a variant a spoke (the Godot pack takes it by o.v: tools/kit_pack.py 'xanadu-temples') */
function buildXaTempleGrandHall(G,o){reseed(36251+(o.v|0));xtHallBuild(G,Object.assign({},o,{grand:true}));}
XA.def({key:'xa_temple_grand_hall',name:'Grand chapel hall',family:'Modular temples — halls',tags:{type:['religious'],wealth:'civic',lit:false},w:24,d:70,h:16,fw:23,fd:69,nv:8,build:buildXaTempleGrandHall});
/* a house of the Order's hall (88we), a variant a house */
function buildXaOrderHouseHall(G,o){reseed(36261+(o.v|0));const ks=Object.keys(XHOUSE),key=o.house||ks[((o.v|0)%ks.length+ks.length)%ks.length];
 xtHallBuild(G,Object.assign({},o,{temple:XTEMPLE.orderHouse(key,{world:o.world,id:XHOUSE[key].id+'.hall'+(o.open?'.open':'')})}));}
XA.def({key:'xa_order_house_hall',name:'House of the Order, its hall',family:'Houses of the Order of Historians',tags:{type:['religious','civic'],wealth:'civic',lit:false},w:24,d:70,h:16,fw:23,fd:69,nv:2,build:buildXaOrderHouseHall});
XA.def({key:'xa_temple_hall',name:'Temple hall',family:'Modular temples — halls',tags:{type:['religious'],wealth:'civic',lit:false},w:22,d:44,h:10,fw:21,fd:43,nv:3,build:buildXaTempleHall});

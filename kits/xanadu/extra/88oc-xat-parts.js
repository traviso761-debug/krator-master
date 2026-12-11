/* ================================================================= XANADU ATITLAN: the stone houses' parts (kits/xanadu/ATITLAN.md)
   [draw]. XATMOD_DRAW[part](c) draws one part into one slot of a record (88ob, XATMOD.house). The part's metadata (slot, sizes,
   wealth, projection) is the record's; this file only draws, on the kit's helpers: a door is vnDoor (a core/door leaf through
   71c), a window vnWin's glass, a Tibetan window xnTibWin. The slot context c, in the def's local frame:
     x, z, ry   the slot's point ON the wall's painted face (the bay's centre) and the face's outward yaw
     y          the storey's floor;  h its height;  bw the bay's width;  s the storey (0 the ground);  sill the window's sill
     col        the house's colours (88od xatCols);  H, slot the record and the slot id;  g the house's ground (the street's)
   Every part is registered (vnReg, its name carrying its slot id) before it draws. Real sizes: doors 2.1-2.4 m, rails 1.0 m.
   The mural sets' materials are made here from the record's table (XATMOD.MURALS): MAT.xatM_<id>, item xatM_<id>B, each bound to
   the materials.json family of the same name (a library set full colour, drawn white). A wall or frieze set repeats in world
   metres (vWorldUV K 1, the family's scale the tile); a panel is one picture on its box's own face. */
const XATMOD_DRAW={};
const xatMurKey=id=>'xatM_'+id.replace(/-/g,'_');
for(const id in XATMOD.MURAL){const m=XATMOD.MURAL[id],k=xatMurKey(id);if(MAT[k])continue;
 MAT[k]=xStd({map:TEX.xWash,roughness:.85});if(m.kind!=='panel')vWorldUV(MAT[k],1);kdef(k+'B',VBOX,MAT[k]);}

/* the house's named colours (the record's names: 88ob WALLS, TRIMS), on the Xanadu kit's palette so the lake towns' two sets agree
   (the owner, 2026-12-09): the walls XPAL's washes and the Palopo dress's blues (88-xa-dress XPALOPO, its hex copied: the dress is not on every page), the trims XPAL's and the Palopo orange and yellow */
const XAT_COL={wash:XPAL.wash[0],ochre:XPAL.ochre[0],saffron:0xd9a040,earth:XPAL.earth[0],redearth:XPAL.redwall[0],turquoise:0x1fb5c8,cobalt:0x2a5fd0,pink:0xeab0b8,coral:0xe8907a,
 grey:0x9a9890,white:XPAL.white,blue:XPAL.blue,red:XPAL.red,green:XPAL.green,orange:0xe8632a,yellow:0xf2c12e};
const XAT_SHEET={red:0xb03a2a,blue:0x2a5aa0};
function xatReg(c,r,h){const p=XATMOD.PARTS[c.H.slots[c.slot]];vnReg((p?p.name:'part')+' ('+c.slot+')',c.x,c.z,r,h);};
const xatAt=(c,u,o)=>loc(c.x,c.z,u,o,c.ry);
/* a grille's bars over an opening (w x h from y), on the face, the house's iron colour */
function xatGrille(c,w,h,y){const n=Math.max(3,Math.round(w/.13)),col=c.col.iron;
 for(let i=0;i<=n;i++){const p=xatAt(c,-w/2+w*i/n,.2);vB('xatIronB',p[0],y-.04,p[1],.025,h+.08,.025,c.ry,col);}
 for(const f of[.02,.5,.98]){const p=xatAt(c,0,.2);vB('xatIronB',p[0],y+h*f-.02,p[1],w+.08,.04,.03,c.ry,col);}}
/* the flight from the street up the plinth in front of a ground door (0.17 m risers), or a side-turned stone stoop + iron rail
   up the 1.2 m cellar base on a +cellar slope house's front door (F.cellar, storey 1) */
function xatFlight(c,w){const it=c.H.style.base==='stone'?'vStone':'xatSlabB',F=c.H.frame;
 if(c.s===0&&c.P>=.12){const n=F.steps;
  for(let k=0;k<n;k++){const p=xatAt(c,0,(k+.5)*.3);vB(it,p[0],c.g,p[1],w,c.P*(n-k)/(n+1),.31,c.ry,c.col.base);}return;}
 if(F.cellar&&c.s===1&&c.y-c.g>.2){
  const rise=c.y-c.g,ld=.84,lw=Math.min(w+.1,c.bw-.1),lp=xatAt(c,0,ld/2);
  vB(it,lp[0],c.g,lp[1],lw,rise,ld,c.ry,c.col.base);
  const cx=c.cx!=null?c.cx:F.cx,dir=c.x>cx?-1:1,maxRun=Math.max(1.1,(cx+dir*F.W/2-(c.x+dir*lw/2))*dir-.06);
  const ns=Math.max(5,Math.ceil(rise/.185)),tr=Math.min(.25,maxRun/ns);
  for(let k=0;k<ns;k++){const u=dir*(lw/2+(k+.5)*tr),p=xatAt(c,u,ld/2),sh=rise*(ns-k)/(ns+1);
   vB(it,p[0],c.g,p[1],tr+.01,sh,ld,c.ry,c.col.base);}
  const iron=c.col.iron,r0=xatAt(c,-dir*lw/2,.04),r1=xatAt(c,-dir*lw/2,ld-.04),r2=xatAt(c,dir*lw/2,ld-.04),r3=xatAt(c,dir*(lw/2+ns*tr),ld-.04);
  for(const q of[[r0,c.y],[r1,c.y],[r2,c.y],[r3,c.g]])vB('xatIronB',q[0][0],q[1],q[0][1],.035,.96,.035,c.ry,iron);
  for(const hy of[.48,.94]){const th=hy>.8?.04:.03;
   vBeam([r0[0],c.y+hy,r0[1]],[r1[0],c.y+hy,r1[1]],th,iron,'xatIronB');
   vBeam([r1[0],c.y+hy,r1[1]],[r2[0],c.y+hy,r2[1]],th,iron,'xatIronB');
   vBeam([r2[0],c.y+hy,r2[1]],[r3[0],c.g+hy,r3[1]],th,iron,'xatIronB');}}}

/* ---------------------------------------------------------------- windows */
function xatWin(c,kind,shut){const w=Math.min(1.2,c.bw-.9),h=c.s?1.25:1.3,y=c.y+c.sill;xatReg(c,w/2+.2,y+h);
 vnWin(c.x,y,c.z,c.ry,w,h,kind,'xatIronB',c.col.frame,shut);return{w,h,y};};
XATMOD_DRAW.glass=c=>{xatWin(c,'glass',false);};
XATMOD_DRAW.grille=c=>{const o=xatWin(c,'glass',false);xatGrille(c,o.w,o.h,o.y);};
XATMOD_DRAW.shutter=c=>{xatWin(c,'shut',false);};
/* the pierced stone vent: a dark opening behind a lattice of dressed stone */
XATMOD_DRAW.vent=c=>{const w=Math.min(1.0,c.bw-1.0),h=.6,y=c.y+c.h-h-.45;xatReg(c,w/2,y+h);const f=xatAt(c,0,.02);
 vB('vDarkB',f[0],y,f[1],w,h,.06,c.ry);const nx=Math.max(2,Math.round(w/.2)),ny=3;
 for(let i=0;i<=nx;i++){const p=xatAt(c,-w/2+w*i/nx,.05);vB('xatSlabB',p[0],y,p[1],.05,h,.08,c.ry,c.col.slab);}
 for(let j=0;j<=ny;j++){const p=xatAt(c,0,.05);vB('xatSlabB',p[0],y+h*j/ny-.025,p[1],w,.05,.08,c.ry,c.col.slab);}};
XATMOD_DRAW.tib=c=>{const w=Math.min(.95,c.bw-1.1),h=1.05,p=xatAt(c,0,-.04);xatReg(c,w/2+.4,c.y+c.sill+h+.6);
 xnTibWin(p[0],c.y+c.sill,p[1],c.ry,w,h,'glass',c.col.frame,{shutters:c.H.wealth==='middle',valC:c.col.cloth});};
XATMOD_DRAW.bdoor=c=>{xatReg(c,.6,c.y+2.3);vnDoor(c.x,c.y,c.z,c.ry,.9,2.15,'xatIronB',c.col.frame,c.col.door,false);};
XATMOD_DRAW.blank=()=>{};

/* ---------------------------------------------------------------- doors (the ground storey's front) */
function xatDoor(c,w,h){xatReg(c,w/2+.3,c.y+h+.3);vnDoor(c.x,c.y,c.z,c.ry,w,h,'xatIronB',c.col.frame,c.col.door,false);xatFlight(c,w+.4);};
/* the cellar grille: a slope house's low undercroft, lit through the vent's lattice */
XATMOD_DRAW.cellar=c=>XATMOD_DRAW.vent(c);
XATMOD_DRAW.door=c=>xatDoor(c,1.0,2.15);
XATMOD_DRAW.door2=c=>xatDoor(c,1.6,2.3);
XATMOD_DRAW.store=c=>{xatDoor(c,1.9,2.35);const p=xatAt(c,0,.1);vB('xatIronB',p[0],c.y+2.5,p[1],2.1,.32,.12,c.ry,c.col.frame);};
/* the tienda: a wide opening with its counter across, the rolled steel shutter over it, the painted sign band, a step */
/* on a hollow storey (88od, the interiors on) the opening is cut in the wall (an op on its face, as vnDoor makes one: 69e) and opens
   into the shop; the counter then runs across all but a 0.9 m way in at its east end */
XATMOD_DRAW.tienda=c=>{const w=Math.min(2.6,c.bw-.45),h=2.4,y=c.y;xatReg(c,w/2+.2,y+h+.6);
 const FC=typeof vnFaceOf==='function'?vnFaceOf(c.x,y,c.z,c.ry):null,gap=FC?.9:0;
 if(FC)FC.B.ops.push({face:FC.face,u:FC.u,w,y0:y-FC.B.y,y1:y-FC.B.y+h,door:true});
 else{const f=xatAt(c,0,.02);vB('vDarkB',f[0],y,f[1],w,h,.06,c.ry);}
 for(const s of[-1,1]){const q=xatAt(c,s*(w/2+.08),.08);vB('xatSlabB',q[0],y,q[1],.16,h+.1,.16,c.ry,c.col.slab);}
 const k=xatAt(c,-gap/2,.1);vB('xatBlockB',k[0],y,k[1],w-.3-gap,.95,.3,c.ry,c.col.trim);vB('xatSlabB',k[0],y+.95,k[1],w-.2-gap,.05,.42,c.ry,c.col.slab);
 const r=xatAt(c,0,.12);vB(c.col.sheetItem,r[0],y+h-.05,r[1],w+.1,.38,.24,c.ry,c.col.sheet);
 const sg=xatAt(c,0,.06);vB('xatRenderB',sg[0],y+h+.38,sg[1],w+.2,.42,.05,c.ry,c.col.trim);
 xatFlight(c,w);};

/* ---------------------------------------------------------------- the balconies and the stepped terrace's rail
   c.w the run along the face, c.d the slab's depth out of it; the rail stands round the slab's three open edges */
function xatRail(c,kind,x,y,z,w,d){const ry=c.ry,ends=[];
 const run=(u0,v0,u1,v1)=>{const a=loc(x,z,u0,v0,ry),b=loc(x,z,u1,v1,ry);ends.push([a,b]);};
 run(-w/2,d,w/2,d);if(c.sides!==false){run(-w/2,0,-w/2,d);run(w/2,0,w/2,d);}
 for(const e of ends){const a=e[0],b=e[1],L=Math.hypot(b[0]-a[0],b[1]-a[1]),yaw=Math.atan2(b[0]-a[0],b[1]-a[1])-Math.PI/2,mx=(a[0]+b[0])/2,mz=(a[1]+b[1])/2;
  if(L<.1)continue;
  if(kind==='cast'){const n=Math.max(2,Math.round(L/.3));vB('xatSlabB',mx,y,mz,L+.12,.12,.16,yaw,c.col.slab);
   for(let i=0;i<n;i++){const t=(i+.5)/n;kput('xatBalus',[lerp(a[0],b[0],t),y+.12,lerp(a[1],b[1],t)],null,[.13,.76,.13],c.col.wall);}
   vB('xatSlabB',mx,y+.88,mz,L+.12,.1,.2,yaw,c.col.slab);}
  else{const n=Math.max(2,Math.round(L/.12));
   for(let i=0;i<=n;i++){const t=i/n;vB('xatIronB',lerp(a[0],b[0],t),y,lerp(a[1],b[1],t),.025,.98,.025,0,c.col.iron);}
   for(const hy of[.06,.96])vB('xatIronB',mx,y+hy,mz,L,.045,.05,yaw,c.col.iron);}}}
/* a plant is a biome plant's socket, never a drawn stand-in (owner, 2026-12-09): the kit draws the pot or the bed and its earth, and
   kFloraSocket (69c) records where the plant stands (its soil, through the group transform), what holds it and how big it may grow
   (h its height, r its crown's radius); the world's biome kit fills it (the pack carries them as each house's floraSockets) */
function xatPlant(kind,x,y,z,h,r,holder){return kFloraSocket(kind,x,y,z,0,{h:+h.toFixed(2),r:+r.toFixed(2),holder,culture:'xanadu'});}
function xatPots(c,x,y,z,w,d,n){for(let i=0;i<n;i++){const p=loc(x,z,-w/2+w*(i+.5)/n,d-.2,c.ry);
 vPst('vClayPot',p[0],y,p[1],.14,.32,xC(0x9a5a38));xatPlant('potted',p[0],y+.3,p[1],.5,.22,'pot');}}
function xatBalcony(c,kind){const d=XATMOD.PARTS[c.H.slots[c.slot]].over,y=c.y;xatReg(c,c.w/2,y+1.1);
 const p=loc(c.x,c.z,0,d/2,c.ry);vB('xatSlabB',p[0],y-.18,p[1],c.w,.18,d,c.ry,c.col.slab);
 xatRail(c,kind,c.x,y,c.z,c.w,d);if(c.H.style.plants==='pots')xatPots(c,c.x,y,c.z,c.w,d,3);};
XATMOD_DRAW.balcony=c=>xatBalcony(c,'cast');
XATMOD_DRAW.ironbal=c=>xatBalcony(c,'iron');
XATMOD_DRAW.balus=c=>{const td=c.d||0;xatReg(c,c.w/2,c.y+1.1);xatRail(c,'cast',c.x,c.y,c.z-td,c.w,td);if(c.H.style.plants==='pots')xatPots(c,c.x,c.y,c.z-1.0,c.w,.6,4);};
XATMOD_DRAW.ironrail=c=>{const td=c.d||0;xatReg(c,c.w/2,c.y+1.1);xatRail(c,'iron',c.x,c.y,c.z-td,c.w,td);};

/* ---------------------------------------------------------------- awnings over a ground opening, pitched out from the wall */
function xatAwn(c,item,colr,over){const w=c.bw-.2,y=c.y+2.65,p=xatAt(c,0,over/2),tilt=.28;xatReg(c,w/2,y+.4);
 kput(item,[p[0],y,p[1]],qEuler(0,c.ry,0).multiply(qEuler(tilt,0,0)),[w,.04,over/Math.cos(tilt)],colr);
 for(const s of[-1,1]){const a=xatAt(c,s*(w/2-.05),.02),b=xatAt(c,s*(w/2-.05),over-.05);vBeam([a[0],y+.55,a[1]],[b[0],y-.1,b[1]],.025,c.col.iron,'xatIronB');}};
XATMOD_DRAW.sheetawn=c=>xatAwn(c,c.col.sheetItem,c.col.sheet,1.0);
XATMOD_DRAW.cloth=c=>xatAwn(c,'xatPangB',xC(0xffffff),1.2);

/* ---------------------------------------------------------------- the roofs over the top storey: R {cx, cz, w, d, y} is the
   storey's top; each returns the deck the tops stand on and the spots it leaves them */
function xatParapet(c,R,h){const t=.15,P=c.H.frame.party,col=c.col,renB=c.H.style.finish!=='bare';
 const wall=(x,z,w,d,face)=>vB(face==='party'?'xatBlockB':'xatRenderB',x,R.y,z,w,h,d,0,face==='party'?col.block:col.wall);
 /* the back wall: a gap at its west end where the roof stair lands (R.gap) */
 wall(R.cx,R.cz+R.d/2-t/2,R.w,t,'front');const g=R.gap||0;wall(R.cx+g/2,R.cz-R.d/2+t/2,R.w-g,t,renB?'front':'party');
 wall(R.cx-R.w/2+t/2,R.cz,t,R.d-2*t,(P==='none'||P==='E')?'front':'party');wall(R.cx+R.w/2-t/2,R.cz,t,R.d-2*t,(P==='none'||P==='W')?'front':'party');
 vB('xatSlabB',R.cx,R.y+h,R.cz+R.d/2-t/2,R.w,.06,t+.04,0,col.slab);}
function xatSheetRoof(c,R,w,d,cz,y0){const rise=.45,pitch=Math.atan2(rise,d),col=c.col,np=Math.max(2,Math.round(w/3)+1);
 for(let i=0;i<np;i++){const x=R.cx-w/2+.15+(w-.3)*i/(np-1);for(const s of[1,-1]){const z=cz+s*(d/2-.15),h=2.2+(s>0?rise:0);
  if(R.gap&&s<0&&i===0)continue;   /* the roof stair lands at the back's west end: no pier there */
  vB('xatBlockB',x,y0,z,.22,h,.22,0,col.block);}}
 kput(col.sheetItem,[R.cx,y0+2.2+rise/2+.03,cz],qEuler(-pitch,0,0),[w+.3,.04,Math.hypot(d,rise)+.3],col.sheet);}
const xatRoofs={
 /* the plain flat roof: the deck flagged over its slab, a low coping of dressed stone round its open edges (nothing left standing) */
 flat(c,R){vB('xatSlabB',R.cx,R.y,R.cz,R.w,.2,R.d,0,c.col.slab);const y=R.y+.2,P=c.H.frame.party,t=.3,h=.3;
  const g=R.gap||0;vB('xatSlabB',R.cx,y,R.cz+R.d/2-t/2,R.w,h,t,0,c.col.slab);vB('xatSlabB',R.cx+g/2,y,R.cz-R.d/2+t/2,R.w-g,h,t,0,c.col.slab);
  if(P==='none'||P==='E')vB('xatSlabB',R.cx-R.w/2+t/2,y,R.cz,t,h,R.d-2*t,0,c.col.slab);if(P==='none'||P==='W')vB('xatSlabB',R.cx+R.w/2-t/2,y,R.cz,t,h,R.d-2*t,0,c.col.slab);
  return{y,walk:true};},
 terrace(c,R){vB('xatSlabB',R.cx,R.y,R.cz,R.w,.2,R.d,0,c.col.slab);vB('xTilesB',R.cx,R.y+.2,R.cz,R.w-.3,.03,R.d-.3,0,xC(0xb8694a));
  xatParapet(c,{cx:R.cx,cz:R.cz,w:R.w,d:R.d,y:R.y+.2,gap:R.gap},.95);return{y:R.y+.23,walk:true};},
 sheet(c,R){vB('xatSlabB',R.cx,R.y,R.cz,R.w,.2,R.d,0,c.col.slab);xatSheetRoof(c,R,R.w,R.d,R.cz,R.y+.2);return{y:R.y+.2,walk:false};},
 half(c,R){const y=xatRoofs.terrace(c,R).y,hd=R.d*.5;xatSheetRoof(c,R,R.w-.3,hd-.2,R.cz-R.d/2+hd/2+.1,y);return{y,walk:true,back:hd};}
};

/* ---------------------------------------------------------------- the tops on the deck, each on its spot */
/* what a walker must reach on the deck, per walked top (the roof stair's walk audit, verify.py atitlan-stair-walk): {k, at, r} */
let XAT_TOPS=null,XAT_DECK=null;
function xatTops(c,R,D){const spots={FL:[-1,1],FR:[1,1],BL:[-1,-1],BR:[1,-1],C:[0,0],BC:[0,-1]},used={},col=c.col,y=D.y;XAT_TOPS=[];XAT_DECK={cx:R.cx,cz:R.cz,w:R.w,d:R.d};
 const reach=(k,x,z,r)=>{if(D.walk)XAT_TOPS.push({k,at:[x,y,z],r});};
 if(D.back){used.BL=used.BR=used.BC=true;}
 if(c.H.frame.stair)used.BL=true;   /* the roof stair's landing */
 const at=(k,inset)=>{const s=spots[k];return[R.cx+s[0]*(R.w/2-inset),R.cz+s[1]*(R.d/2-inset)];};
 const take=ks=>{for(const k of ks)if(!used[k]){used[k]=true;return k;}return null;};
 const order=['stairbox','pavilion','pergola','garden','tinaco','laundry','pots','flags'];
 const tops=Object.keys(c.H.slots).filter(k=>k.startsWith('top.')).sort((a,b)=>order.indexOf(c.H.slots[a])-order.indexOf(c.H.slots[b]));
 for(const slot of tops){const id=c.H.slots[slot],nm=XATMOD.PARTS[id].name+' ('+slot+')';
  if(id==='stairbox'){const k=take(['BR','BL']);if(!k)continue;const p=at(k,1.0);vnReg(nm,p[0],p[1],1.2,y+2.5);
   vB('xatBlockB',p[0],y,p[1],1.6,2.3,2.0,0,col.block);vB('xatSlabB',p[0],y+2.3,p[1],1.8,.15,2.2,0,col.slab);
   vnDoor(p[0],y,p[1]+1.0,0,.85,2.0,'xatIronB',col.frame,col.door,false);reach('stairbox door',p[0],p[1]+1.4,.45);if(k==='BR')used.C=used.C||false;}
  else if(id==='tinaco'){const k=take(['BL','BR','FL']);if(!k)continue;const p=at(k,.7);vnReg(nm,p[0],p[1],.6,y+1.6);
   vB('xatSlabB',p[0],y,p[1],1.0,.4,1.0,0,col.slab);vPst('xatTank',p[0],y+.4,p[1],.5,1.05,col.tank);vPst('xatTank',p[0],y+1.45,p[1],.22,.12,col.tank);}
  else if(id==='pavilion'){/* the Xanadu roof pavilion: a chhatri, its gilt dome on eight posts, at the roof's middle */
   const k=take(['C']);if(!k)continue;const p=at(k,0),r=Math.max(.7,Math.min(1.1,(Math.min(R.w,R.d)-2.2)/2.4));vnReg(nm,p[0],p[1],r*1.3,y+3.9);
   xnChhatri(p[0],y,p[1],r,2.4,col.stone,col.gold,8);reach('pavilion',p[0],p[1],r+.6);}
  else if(id==='pergola'){const k=take(['C']);if(!k)continue;const p=at(k,0),w=Math.min(3.4,R.w-1.4),d=Math.min(2.8,R.d*.4);vnReg(nm,p[0],p[1],w/2,y+2.6);
   for(const sx of[-1,1])for(const sz of[-1,1])vB('vWood',p[0]+sx*w/2,y,p[1]+sz*d/2,.12,2.4,.12,0,col.tim);
   for(const sz of[-1,1])vB('vWood',p[0],y+2.4,p[1]+sz*d/2,w+.3,.14,.1,0,col.tim);
   const n=Math.round(w/.4);for(let i=0;i<=n;i++)vB('vWood',p[0]-w/2+w*i/n,y+2.54,p[1],.06,.06,d+.3,0,col.tim);reach('pergola',p[0],p[1],.5);}
  else if(id==='laundry'){const k=take(['FL','FR','C']);if(!k)continue;const a=at(k,.5),b=[a[0]+(a[0]<R.cx?2.4:-2.4),a[1]];vnReg(nm,(a[0]+b[0])/2,a[1],1.3,y+1.9);
   for(const p of[a,b])vB('xatIronB',p[0],y,p[1],.04,1.8,.04,0,col.iron);vBeam([a[0],y+1.75,a[1]],[b[0],y+1.75,b[1]],.012,col.iron,'xatIronB');
   reach('laundry line',(a[0]+b[0])/2,a[1],1.1);for(let i=0;i<4;i++){const t=(i+.5)/4,x=lerp(a[0],b[0],t);kput('xPaintPl',[x,y+1.45,a[1]],null,[.45,.6,1],xC(XPAL.cloth[(i*3+c.H.seed)%XPAL.cloth.length]));}}
  else if(id==='pots'){const k=take(['FR','FL']);if(!k)continue;const p=at(k,.55);vnReg(nm,p[0],p[1],.8,y+1.0);
   for(let i=0;i<4;i++){const px=p[0]+(i%2?-.4:.4)*(p[0]<R.cx?-1:1)*(i>1?2:1),pz=p[1]-(i>1?.5:0);vPst('vClayPot',px,y,pz,.16,.34,xC(0x9a5a38));xatPlant('potted',px,y+.32,pz,.7,.26,'pot');}}
  else if(id==='garden'){/* the roof garden (a rich house's): raised stone beds along the front parapet and up both sides to mid-roof,
     earth; their plants are sockets: shrubs along the beds, flowers between them, two small trees at the front corners */
   if(used.FL||used.FR)continue;used.FL=used.FR=true;const bh=.5,bd=.8,zf=R.cz+R.d/2-.15-bd/2,w=R.w-.4,sl=Math.min(R.d*.42,3.4);vnReg(nm,R.cx,zf,R.w/2,y+2.6);
   const bed=(x,z,bw,bdd)=>{vB('xatSlabB',x,y,z,bw,bh,bdd,0,col.slab);vB('xEarthB',x,y+bh,z,bw-.12,.03,bdd-.12,0,xC(0x4a3a28));};
   bed(R.cx,zf,w,bd);for(const sd of[-1,1])bed(R.cx+sd*(w/2-bd/2),zf-bd/2-sl/2,bd,sl);reach('garden beds',R.cx,zf-bd/2-.35,.45);for(const sd of[-1,1])reach('garden beds',R.cx+sd*(w/2-bd-.35),zf-bd/2-sl/2,.45);
   const K=KRAND.child(c.H.seed,'xat-garden');
   const ys=y+bh+.03;
   for(let i=0;i*.55<w-1.6;i++){const x=R.cx-w/2+.8+i*.55;xatPlant('shrub',x,ys,zf,.55,.26,'bed');
    if(KRAND.unit(KRAND.hash(K,i))<.5)xatPlant('flower',x+.2,ys,zf+.22,.3,.1,'bed');}
   for(const sd of[-1,1]){for(let j=1;j*.6<sl;j++)xatPlant('shrub',R.cx+sd*(w/2-bd/2),ys,zf-bd/2-j*.6+.3,.5,.24,'bed');
    xatPlant('tree',R.cx+sd*(w/2-bd/2),ys,zf,2.3,.65,'bed');}}
  else if(id==='flags'){const k=take(['FR','FL','C','BC']);if(!k)continue;const p=at(k,.4);vnReg(nm,p[0],p[1],.5,y+3.1);
   xnFlagpole(p[0],y,p[1],2.8,col.cloth);const q=at(k==='FR'?'FL':'FR',.3);xnPennants([p[0],y+2.7,p[1]],[q[0],y+.9,q[1]],8);}}}

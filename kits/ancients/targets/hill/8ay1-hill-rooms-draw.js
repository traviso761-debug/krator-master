// ================================================================= THE HILL: ITS ROOMS, DRAWN  [web]
// HILLROOMS (8ay0) lays the rooms out as records; this draws them into the slot behind each dwelling front: the partition
// walls (each from the deck to the soffit over it, as drawn), the inner street's walls with a door to every room, the rooms'
// fronts onto the gallery, and what is in each room by its kind and its fate:
//   intact (the working city) and unlooted: the fittings whole, and an unlooted room's cache (one container a unit);
//   looted: fittings missing and overturned, the floor littered, a heap of scrap where one was left;
//   reclaimed: Stair's people in it, their hangings, bedding and hearth among what the Ancients left;
//   destroyed: fallen in (a ceiling slab down and rubble), its walls broken; nothing at all where the kit's ruin took the floor.
// The ways in are drawn as the plan has them: a sealed Ancient door is a slab across the doorway, a jammed one half open, a
// collapse fills the street, a drifted gallery is a bank of sand; the hazards too (water, spore growth, a dormant guardian).
// No rng(): every choice is KRAND.hash of the room's level, bay and a salt, so the drawing moves nobody else's rubble.
/* the rooms' own banks, apart from the Hill's: a host page's core/ruins watch leaves the rooms' contents out by these names (each is
   laid on its floor), and the probe reads the rooms by the points the drawing hands it (PTS below), not by a stride through 60 000 */
kdef('hrBox',new THREE.BoxGeometry(1,1,1),MAT.hillKit);
kdef('hrEye',new THREE.BoxGeometry(1,1,1),new THREE.MeshStandardMaterial({color:0x2a6f7c,emissive:0x3fd6e8,emissiveIntensity:.9,roughness:.5}));
const HILL_ROOM_DEFS=['hrBox','hrEye','hrWater','hrGlow','hrEmber'];
kdef('hrWater',new THREE.BoxGeometry(1,1,1),new THREE.MeshStandardMaterial({color:0x31453c,roughness:.06,metalness:.1,transparent:true,opacity:.85}));
kdef('hrGlow',new THREE.BoxGeometry(1,1,1),new THREE.MeshStandardMaterial({color:0xb9d067,emissive:0x5f8a18,emissiveIntensity:.8,roughness:.8}));
kdef('hrEmber',new THREE.BoxGeometry(1,1,1),new THREE.MeshStandardMaterial({color:0x6a2a10,emissive:0xff7a2a,emissiveIntensity:1.1,roughness:.9}));
const HILL_ROOMS=[];                                   /* the plan drawn at each decay, for the views, the probe and a host page */
function drawHillRooms(scene,gx,gz,d,G){
 const site=HILL_SITE[d];if(!site||!G)return null;
 let P;try{P=HILLROOMS.plan(site,d);}catch(e){reportErr('hill rooms (plan): '+(e&&e.stack||e));return null;}
 HILL_ROOMS[d]=P;
 const tc=TSTAT.cur,koff=KOFF.slice();TSTAT.cur='hillrooms/'+d;KOFF=[gx,0,gz];
 const dd=d>0,WL=[],PTS=[],F=HILLROOMS.floorY,thOf=HILLROOMS.thOf;
 const H=(...a)=>KRAND.unit(KRAND.hash(0x5a1a18,...a));
 const ceil=(l,s,r)=>{const c=HILLROOMS.ceilY(l,s,r);return c==null?F(l,s,r)+3:c;};
 const pol=(r,th,y)=>[r*Math.cos(th),y,r*Math.sin(th)];
 const TAN=th=>qEuler(0,-th-Math.PI/2,0);
 const wallM=dd?MAT.hillWallR:MAT.hillWall;
 // ---- walls: a run split round its gaps, each piece from the deck to the soffit --------------------------------------------
 const runs=(a,b,gaps)=>{const out=[];let x=a;gaps.slice().sort((p,q)=>p[0]-q[0]).forEach(g=>{if(g[0]>x+.3)out.push([x,Math.min(g[0],b)]);x=Math.max(x,g[1]);});
  if(b>x+.3)out.push([x,b]);return out;};
 const radWall=(l,s,ra,rb,gaps)=>{const th=thOf(l,s);for(const [a,b] of runs(ra,rb,gaps||[])){const n=Math.max(1,Math.ceil((b-a)/3));
  WL.push(gridSurface((u,v)=>{const r=a+(b-a)*u,f=F(l,s,r);return pol(r,th,f-.08+v*(ceil(l,s,r)-f+.12));},n,1,{uS:(b-a)/6,vS:.6}));}};
 const conWall=(l,r,sa,sb,gaps)=>{for(const [a,b] of runs(sa,sb,gaps||[])){const n=Math.max(1,Math.ceil((b-a)/3));
  WL.push(gridSurface((u,v)=>{const s=a+(b-a)*u,f=F(l,s,r);return pol(r,thOf(l,s),f-.08+v*(ceil(l,s,r)-f+.12));},n,1,{uS:(b-a)/6,vS:.6}));}};
 // a band of wall along the contour at radius r, from y0 to y1 above the deck (y1 null: up to the soffit)
 const band=(l,r,sa,sb,y0,y1)=>{if(sb-sa<.2)return;const n=Math.max(1,Math.ceil((sb-sa)/3));
  WL.push(gridSurface((u,v)=>{const s=sa+(sb-sa)*u,f=F(l,s,r),c=ceil(l,s,r),b=y0<=0?f-.08:f+Math.min(y0,c-f),
   t=y1==null?c+.04:f+Math.min(y1,c-f);return pol(r,thOf(l,s),b+v*(t-b));},n,1,{uS:(sb-sa)/6,vS:.6}));};
 // ---- the facade: each front room's face onto the gallery, a regular row of openings in a sill, piers and a lintel --------
 // Homes and works have windows over a sill and a door to the gallery in the middle; trade has a shopfront open to the deck.
 // What fills an opening says the room's fate from outside: glass (intact, reclaimed), a cloth hung across it (reclaimed),
 // a shutter down (unlooted: sealed), nothing but a shard or two (looted), a breach with stubs of pier (destroyed).
 function facade(R,bay,r){const l=R.l,sa=bay.s0,sb=bay.s1,W=sb-sa,shop=R.use==='comm',fate=R.fate,k=q=>H(l,bay.b,900+q);
  const head=Math.max(1.9,Math.min(2.7,R.h-.4)),sill=shop?0:.95;
  if(fate==='destroyed'){band(l,r,sa,sa+.6+1.6*k(1),0,head*(.4+.6*k(2)));band(l,r,sb-.6-1.6*k(3),sb,0,head*(.4+.6*k(4)));
   if(k(5)<.5)band(l,r,sa+W*.2*k(6),sb-W*.3*k(7),head,null);return;}
  const pitch=shop?4.4:3.3,n=Math.max(1,Math.round((W-.8)/pitch)),step=(W-.8)/n,ow=step-(shop?.6:1),dI=shop?-1:Math.floor(n/2);
  const ops=[];for(let i=0;i<n;i++){const c=sa+.4+(i+.5)*step;ops.push([c-ow/2,c+ow/2,i===dI]);}
  band(l,r,sa,sb,head,null);
  for(const [a,b] of runs(sa,sb,ops.map(o=>[o[0],o[1]])))band(l,r,a,b,0,head);
  ops.forEach(([a,b,door],i)=>{const c=(a+b)/2,w=b-a,f=F(l,c,r),y0=door?0:sill,hh=head-y0;
   if(!door&&sill>0)band(l,r,a,b,0,sill);
   if(fate==='unlooted'&&(shop||k(10+i)<.85)){box(l,c,r,w+.1,hh,.14,0x4a4d50,{y:f+y0+hh/2});return;}
   let glass=fate==='intact'||fate==='reclaimed'?k(20+i)<.85:fate==='looted'&&k(20+i)<.2;
   if(fate==='reclaimed'&&k(30+i)<.35){box(l,c,r-.15,w*.9,hh*.8,.05,DYE[Math.floor(k(40+i)*DYE.length)%DYE.length],{y:f+y0+hh*.55});glass=false;}
   if(glass)box(l,c,r,fate==='looted'?w*.4:w,fate==='looted'?hh*.5:hh,.05,door?0x2a3036:0x1f2a32,{y:f+y0+(fate==='looted'?hh*.25:hh/2)});
   if(shop&&fate!=='looted')box(l,c,r-.7,w*.8,.95,.6,0x6b5640);});
  if(shop&&(fate==='reclaimed'||fate==='intact'))box(l,(sa+sb)/2,r+.9,W-1,.06,1.8,DYE[Math.floor(k(50)*DYE.length)%DYE.length],
   {y:F(l,(sa+sb)/2,r)+head+.15,tip:.18});}
 // ---- a piece in a room: a lateral offset s, a radius r, a box [along the contour, height, radial] -----------------------
 const put=(def,l,s,r,w,h,dp,col,o)=>{o=o||{};const th=thOf(l,s);let q=TAN(th);
  if(o.yaw||o.tip)q=q.clone().multiply(qEuler(o.tip||0,o.yaw||0,0));
  const y=o.y!=null?o.y:F(l,s,r)+(o.tip?dp/2:h/2)+(o.lift==null?0:o.lift),p=pol(r,th,y);
  kput(def,p,q,[w,h,dp],col==null?null:new THREE.Color(col));PTS.push(p[0],p[1],p[2]);};
 const box=(l,s,r,w,h,dp,col,o)=>put('hrBox',l,s,r,w,h,dp,col,o);
 const DYE=[0x8c2f24,0xb06a2a,0x2f4f6a,0x6b3a5c,0xa48a3c,0x3d5c3a];
 // ---- what a kind holds: a list of pieces in the room's own frame (a: lateral from the room's middle, c: radius) --------
 function fittings(R){const W=R.s1-R.s0-1,D=R.r1-R.r0-.8,sm=(R.s0+R.s1)/2,r0=R.r0+.4,r1=R.r1-.4,out=[];
  const add=(a,c,w,h,dp,col,o)=>out.push([a,c,w,h,dp,col,o||{}]);
  const along=(step,fn)=>{const n=Math.max(1,Math.floor(W/step));for(let i=0;i<n;i++)fn(-W/2+(i+.5)*W/n,i);};
  const deep=(step,fn)=>{const n=Math.max(1,Math.floor(D/step));for(let j=0;j<n;j++)fn(r0+(j+.5)*D/n,j);};
  switch(R.kind){
   case 'apartment':case 'family':along(R.kind==='family'?9:7,(a,i)=>{add(a-1.6,r0+1.2,2,.5,1,0x8a7e6e);add(a+.6,(r0+r1)/2,1.4,.75,.9,0x6b5a46);
     add(a+.6,(r0+r1)/2+1,.4,.45,.4,0x5a4a3a);add(a+.6,(r0+r1)/2-1,.4,.45,.4,0x5a4a3a);add(a+1.8,r0+.3,1.6,1.9,.4,0x7b6b58);
     if(R.kind==='family')add(a,r1-2.2,3,.6,3,0x4d6b34);add(a+3.2,(r0+r1)/2,.12,2.2,Math.min(D-2,6),0xb7ad9a);});break;
   case 'cells':{   /* cubicles in rows facing an aisle: a bunk and a partition to each, a row on each long wall and a double row down the middle of a deep hall */
     const rows=[r0+1.2];if(D>6)rows.push(r1-1.2);if(D>13){rows.push((r0+r1)/2-1.2,(r0+r1)/2+1.2);}
     for(const c of rows)along(2.6,a=>{add(a,c,.9,.55,2,0x857868);add(a+1.3,c,.08,2.1,2.4,0xb7ad9a);});break;}
   case 'glasshouse':along(1.9,a=>{add(a,(r0+r1)/2,.9,.55,D-1.6,0x4a3a2a);add(a,(r0+r1)/2,.8,.45,D-2,0x5f8a3a,{lift:.4});});break;
   case 'hydro':along(2.3,a=>{add(a,(r0+r1)/2,1,2.2,D-2.4,0xbab4a6);for(let k=0;k<3;k++)add(a,(r0+r1)/2,.9,.12,D-2.6,0x6f9a44,{lift:.3+k*.65});});break;
   case 'darkcrop':along(2.1,a=>{add(a,(r0+r1)/2,1.4,.35,D-1.6,0x3a2e22);});break;
   case 'shop':add(0,r1-1.4,W-1.5,1,.7,0x6b5640);add(0,r0+.3,W-.8,2,.45,0x7d6a52);along(1.2,a=>add(a,r0+.35,.8,.35,.35,0xa08a6a,{lift:1.25}));
    deep(3.4,c=>{if(c>r0+2.4&&c<r1-3.2)along(4.2,a=>add(a,c,2.6,1.5,.8,0x75624a));});break;   /* aisles of racks */
   case 'market':along(3.4,a=>deep(3.4,c=>{add(a,c,2.2,.95,1,0x6b5640);add(a,c,2.6,.06,1.8,0x9a6b3a,{lift:2.2});}));break;
   case 'eatery':add(0,r0+.6,W-2,1.05,.8,0x5c4a38);add(W/2-1.4,r0+.6,1.2,1.4,1,0x4a4442);along(2.6,a=>deep(2.6,(c,j)=>{if(c<r0+2.4)return;add(a,c,1.2,.75,1.2,0x6b5a46);add(a,c+1,1.2,.45,.35,0x5a4a3a);}));break;
   case 'works':along(6,a=>deep(6.5,c=>{add(a,c,3.5,2.3,4.4,0x55585a);add(a+2.4,c,.8,.9,2,0x6a6c6a);}));add(0,(r0+r1)/2,W-1,.4,.4,0x4d5052,{y:R.y+R.h-.7});break;
   case 'lab':along(4,a=>deep(3,c=>add(a,c,3,.9,.8,0xc8c4bc)));along(1.4,a=>add(a,r0+.3,1,2,.6,0x9aa0a2));break;
   case 'vault':deep(1.8,c=>add(0,c,W-2,2.2,.5,0x6b6e70));break;
   case 'plant':along(4.5,a=>deep(4.5,c=>add(a,c,2.4,2.6,2.4,0x6e6a5e)));add(0,(r0+r1)/2,W-1,.35,.35,0x7d5a3a,{lift:2.5});break;
   case 'store':along(1.6,(a,i)=>deep(1.6,(c,j)=>{const n=1+Math.floor(3*H(R.l,R.b,i,j));for(let k=0;k<n;k++)add(a,c,1.1,1.1,1.1,0x7a5f40,{lift:k*1.1});}));break;
   case 'cistern':add(0,r0+.2,W-.4,.9,.3,0x6f685c);add(0,r1-.2,W-.4,.9,.3,0x6f685c);break;}
  return out.map(p=>Object.assign(p,{s:sm+p[0]}));}
 const CONT={strongbox:[.7,.45,.5,0x464a4e],'cell case':[.6,.42,.46,0x2d5a60],crate:[.8,.6,.6,0x7a5a3a],bale:[1,.6,.7,0x9a8461],jar:[.36,.5,.36,0x9a6a48],case:[.55,.35,.4,0x50473e]};
 // ---- each bay -------------------------------------------------------------------------------------------------------------
 let nRooms=0,nWalls=0;
 const B=P.bays,byLB=new Map(B.map(b=>[b.l+':'+b.b,b]));
 for(const bay of B){if(!bay.ok||bay.coreBay||!bay.rooms.length)continue;
  const l=bay.l,sm=(bay.s0+bay.s1)/2,st=bay.street;if(!st)continue;
  const floorGone=dd&&site.lost&&site.lost(l,sm,(st.r0+st.r1)/2,st.y+1);if(floorGone)continue;
  const R=bay.rooms,front=R.find(r=>r.zone==='front'),deepR=R.find(r=>r.zone==='deep');
  const wreck=R.some(r=>r.fate==='destroyed'),u=k=>H(l,bay.b,k);
  const drop=k=>dd&&wreck&&u(k)<.45;           /* a wall a fallen room broke */
  const nb=byLB.get(l+':'+(bay.b+1));
  // the cross walls (the street runs through them), the back wall, the street's walls with a door to each room
  if(!drop(1))radWall(l,bay.s0+.05,bay.r0,bay.rz,[[st.r0,st.r1]]);
  if(!(nb&&nb.ok&&!nb.coreBay&&nb.rooms.length)&&!drop(2))radWall(l,bay.s1-.05,bay.r0,bay.rz,[[st.r0,st.r1]]);
  if(!drop(3))conWall(l,bay.r0,bay.s0,bay.s1,[]);
  const door=r=>{const a=sm+(r.zone==='front'||r.band%2?-1:1)*Math.min(3,(bay.s1-bay.s0)*.25);return[a-.75,a+.75];};
  if(deepR&&st.r0>bay.r0+.5)conWall(l,st.r0,bay.s0,bay.s1,[door(deepR)]);
  for(const r of R)if(r.band>0)conWall(l,r.r1,bay.s0,bay.s1,[door(r)]);   /* between the deep bands, a door through each */
  if(front)conWall(l,st.r1,bay.s0,bay.s1,[door(front)]);
  // the front room's face onto the gallery: the Hill's facade (the kit's own dwelling front is no longer drawn)
  if(front){const lostF=dd&&front.fate==='destroyed'&&site.lost&&site.lost(l,sm,(front.r0+front.r1)/2,front.y+1);
   if(!lostF)facade(front,bay,front.r1+.4);
   if(dd&&P.byId.get(front.id)&&u(5)<.3&&front.fate!=='reclaimed')box(l,sm,front.r1+1.6,4,.7,2.4,0xb8a27c,{tip:.12});}   /* sand drifted into the gallery */
  // the doors as the plan has them
  for(const r of R){if(r.fate==='destroyed'||!r.door)continue;const g=door(r),a=(g[0]+g[1])/2,rr=r.zone==='front'?st.r1:r.band>0?r.r1:st.r0,f=F(l,a,rr),hh=ceil(l,a,rr)-f;
   if(r.door==='sealed')box(l,a,rr,1.6,hh-.05,.25,0x3b3f42);
   else if(r.door==='jammed')box(l,a+.35,rr+(r.zone==='front'?.35:-.35),1.5,hh-.3,.12,0x4a4d50,{yaw:.7});}
  // a collapse across the street, toward the next bay
  if(dd&&nb&&nb.ok&&(wreck||nb.rooms.some(r=>r.fate==='destroyed'))&&u(6)<.7){
   for(let k=0;k<7;k++){const a=bay.s1-1.2+2.4*u(10+k),c=st.r0+.3+(st.r1-st.r0-.6)*u(20+k),z=.6+1.2*u(30+k);
    box(l,a,c,z,z*.7,z*.9,0x7d7466,{yaw:u(40+k)*3,tip:(u(50+k)-.5)*.6});}}
  // ---- the rooms ----
  for(const r of R){nRooms++;const W=r.s1-r.s0,D=r.r1-r.r0,rs=(r.s0+r.s1)/2,rc=(r.r0+r.r1)/2;
   const label=r.name+(r.fate==='intact'?'':' ('+r.fate+(r.grade?', grade '+r.grade:'')+')');
   const k=q=>H(r.l,r.hk,r.zone==='front'?100+q:300+q);
   if(r.fate==='destroyed'&&site.lost&&site.lost(r.l,rs,rc,r.y+1))continue;     /* the kit took its floor: nothing to draw or register */
   REGISTER({name:'Stair '+r.id.slice(6)+': '+label,x:rc*Math.cos(r.th),z:rc*Math.sin(r.th),y:r.y,r:Math.min(30,Math.max(W,D)/2),h:r.h});
   if(r.fate==='destroyed'){
    box(r.l,rs,rc,Math.min(W*.7,14),.35,Math.min(D*.55,12),0x8a8172,{yaw:(k(1)-.5)*.5,tip:.22});
    const n=8+Math.floor(10*k(2));for(let i=0;i<n;i++){const z=.4+1.3*k(3+i);
     box(r.l,r.s0+.8+(W-1.6)*k(30+i),r.r0+.8+(D-1.6)*k(60+i),z,z*.8,z,0x857c6c,{yaw:k(90+i)*3,tip:(k(120+i)-.5)*.7});}continue;}
   const fit=fittings(r);
   fit.forEach((p,i)=>{const o=Object.assign({},p[6]);
    if(r.fate==='looted'){if(k(200+i)<.4)return;if(k(260+i)<.25&&p[3]<2.4&&p[4]<p[3]){   /* only a piece taller than it is deep falls over: tipped, its depth stands up */
o.tip=Math.PI/2;o.yaw=(k(320+i)-.5)*1.2;}}
    if(r.fate==='reclaimed'&&k(200+i)<.3)return;
    let h=p[3];const top=o.y!=null?o.y-r.y+h/2:(o.lift||0)+(o.tip?p[4]:h);   /* nothing through the soffit: a stack stops, a tall piece is cut down */
    if(top>r.h-.4){if(o.lift>0||o.tip||o.y!=null)return;h=Math.max(.3,r.h-.45);}   /* under the flat ceiling, which sits at the soffit's lowest point */
    put('hrBox',r.l,p.s,p[1],p[2],h,p[4],p[5],o);});
   // the ceiling's ribs, across the room every 3 m under the soffit: without them the plain soffit reads as sky
   // A flat ceiling at the soffit's lowest point over the room, so the drooping shell is hidden above it, and the ribs under it
   {let cy=1e9;for(const a of [r.s0+.2,rs,r.s1-.2])for(const c of [r.r0+.2,rc,r.r1-.2])cy=Math.min(cy,ceil(r.l,a,c));
    box(r.l,rs,rc,W-.1,.08,D-.1,0x77705f,{y:cy-.05});
    const n=Math.max(1,Math.round(W/3));for(let i=1;i<n;i++)box(r.l,r.s0+i*W/n,rc,.28,.3,D-.3,0x5e584c,{y:cy-.24});}
   // the cache an unlooted room still holds, along its back wall (its deep end for a front room)
   if(r.fate==='unlooted'||r.fate==='intact'){let a=r.s0+1;
    for(const g of r.loot){const cd=CONT[g.container]||CONT.crate;for(let n=0;n<g.n;n++){if(a>r.s1-1)break;
     box(r.l,a+cd[0]/2,r.r0+.4+cd[2]/2+(n%2)*cd[2]*1.1,cd[0],cd[1],cd[2],cd[3]);a+=cd[0]+.25;}}}
   if(r.fate==='looted'){const n=4+Math.floor(5*k(400));for(let i=0;i<n;i++)box(r.l,r.s0+1+(W-2)*k(410+i),r.r0+1+(D-2)*k(430+i),.3+.4*k(450+i),.08,.3+.5*k(470+i),0x7d7466,{yaw:k(490+i)*3});
    if(r.loot.length)box(r.l,rs,r.r0+1.4,1.8,.8,1.6,0x6a5a48,{yaw:k(499)});}
   if(r.fate==='reclaimed'){    /* its folk are records (r.folk): the kit has no figures since its stand-ins went; core/charactermodels draws people */
    box(r.l,rs,rc,1.1,.25,1.1,0x5a5048);put('hrEmber',r.l,rs,rc,.6,.12,.6,null,{lift:.25});                 /* the hearth */
    for(let i=0;i<3;i++){const a=r.s0+1+(W-2)*k(520+i);box(r.l,a,r.r0+.15,1.6,2.2,.06,DYE[Math.floor(k(530+i)*DYE.length)%DYE.length],{lift:.2});}
    for(let i=0;i<Math.min(4,(r.folk&&r.folk.n)||1);i++)box(r.l,r.s0+1+(W-2)*k(540+i),r.r1-1.2,1.9,.18,.8,DYE[Math.floor(k(550+i)*DYE.length)%DYE.length]);}
   // the hazards
   const hz=(r.survive&&r.survive.hazards)||[];
   if(hz.includes('flooded'))put('hrWater',r.l,rs,rc,W-.3,.6,D-.3,null,{lift:-.05});
   if(hz.includes('spores')||hz.includes('mould')){const n=hz.includes('spores')?14:6;for(let i=0;i<n;i++){const z=.3+.5*k(600+i);
    put(hz.includes('spores')?'hrGlow':'hrBox',r.l,r.s0+.6+(W-1.2)*k(620+i),r.r0+.6+(D-1.2)*k(640+i),z,z*.6,z,hz.includes('spores')?null:0x23281e);}}
   if(hz.includes('machines')){const n=1+Math.floor(2*k(700));for(let i=0;i<n;i++){const a=r.s0+1.5+(W-3)*k(710+i),c=r.r0+1.5+(D-3)*k(720+i);
    box(r.l,a,c,1.5,2.3,1.1,0x2e3134);put('hrEye',r.l,a,c,1,.12,1.16,null,{lift:1.84});}}
   if(hz.includes('unstable'))box(r.l,r.s0+W*.3,rc,Math.min(4,W*.4),.2,Math.min(4,D*.4),0x7a7264,{tip:.14,lift:-.1});}}
 const WM=meshMerged(WL,wallM,G);nWalls=WL.length;
 if(WM){WM.name='Stair rooms (walls)';WM.userData.probePoints=PTS;WM.userData.hillRooms=true;}
 KOFF=koff;TSTAT.cur=tc;
 P.drawn={rooms:nRooms,walls:nWalls};return P;}
// The Hill with its rooms: the target's builder (89z-rows.js EXTRA_BUILDERS, and kit_bundle.py's BUILDER for a host page)
function hillAndRooms(scene,gx,gz,d){const G=buildHill(scene,gx,gz,d);
 try{drawHillRooms(scene,gx,gz,d,G);}catch(e){reportErr('hill rooms: '+(e&&e.stack||e));}
 return G;}

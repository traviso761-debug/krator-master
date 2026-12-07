// ================================================================= QIBLAI — every building's interior: shells, types (the owner, 2026-11-15)
// "work on wiring in kit interiors to all buildings". A building's interior is planned on its shell, the main block it is drawn
// with: while a world draws a building with QB_SHELLREC.cur set to a list, every storey stack the builder raises from the ground
// (qnStack here, xnStack of the Xanadu kit: the same arguments, in the builder's own frame) is listed; qnShellOf picks the
// biggest one that stands on the ground and holds a room, and that is the shell (a rectangle in the building's frame, its base,
// its storeys' heights, the street door in the middle of its front). qnIxType(shell, key) plans its storeys with
// kits/interiors' planBuilding (the programme from the building's tags: a dwelling, a shop, a workshop, a tavern, a temple, a
// civic hall), draws its floor, ceiling, wall lining and partitions with the kit's textured items (the floorboards, the
// lacquer, the wash), and furnishes its rooms with the catalog's pieces (qnFurnishRooms, 89q5f), all in the building's own frame
// and once per type: a world clones the type onto every lot that shares it (settlements/qiblai targets/city/90u-qc-lot-interiors.js).
// Every storey (the owner, 2026-11-16: "Yes, upper storeys"): planBuilding plans them with a stair (or a ladder) between each
// pair; qnIxType draws each storey's slab with its stair's well, the stairs, the walls of every level, and furnishes every room.
const QB_SHELLREC={cur:null};
(function(){const wrap=f=>function(x,y,z,w,d,ry,hs){const r=f.apply(this,arguments);
  if(QB_SHELLREC.cur&&Array.isArray(hs)&&hs.length)QB_SHELLREC.cur.push({x,y,z,w,d,ry:ry||0,hs:hs.slice()});return r;};   /* every stack: the ground ones are shells, a higher one may be a shell's upper storeys */
 qnStack=wrap(qnStack);if(typeof xnStack==='function')xnStack=wrap(xnStack);
 /* a ground block drawn whole (the Xanadu kit's xnWall: a battered block; vnFrame: a timber frame round a box): (x,y,z,w,h,d,ry) */
 const wrapB=f=>function(x,y,z,w,h,d,ry){const r=f.apply(this,arguments);if(QB_SHELLREC.cur)QB_SHELLREC.cur.push({x,y,z,w,d,ry:ry||0,hs:[h]});return r;};
 if(typeof xnWall==='function')xnWall=wrapB(xnWall);if(typeof vnFrame==='function')vnFrame=wrapB(vnFrame);})();
// the kit's pieces that hold no room (an open shrine, a wheel house): never an interior
const QB_IX_OPEN={qb_shrine:1,qb_wheel_house:1,qb_chorten:1,qb_kora_arcade:1,qb_kora_corner:1};
// the monks' quarters in a great monastery's cell range (settlements/qiblai 90u; prog for qnIxType): the chapel by the court door,
// the kitchen, dormitories and a store on the ground storey; dormitories and a reading room above
// the shops of a gate market's range (shops and their stores below, the shopkeepers' rooms above) and the caravanserai's
// (a common room, its kitchen, a store and a stable below; the merchants' rooms above)
const QB_IX_MARKET={name:'market',wealth:.5,program:(l,a)=>l?(a>=120?['bedroom','store','bedroom']:['bedroom','store']):(a>=120?['shop','store','shop','store']:['shop','store'])};
const QB_IX_INN={name:'inn',wealth:.45,program:(l,a)=>l?(a>=120?['bedroom','bedroom','bedroom','store']:['bedroom','bedroom']):(a>=120?['tavern','kitchen','store','stable']:['tavern','store'])};
// the Order of the White Lily's ranges, its hospital (the owner, 2026-11-16): the porters' hall by the court door, the wards
// (dormitories of beds), a bath, the kitchen, the apothecary's store; above, more wards and the physicians' study
const QB_IX_HOSPITAL={name:'hospital',wealth:.55,program:(l,a)=>l?(a>=150?['dormitory','dormitory','study','store']:['dormitory','study']):(a>=150?['hall','dormitory','bath','kitchen','store']:['hall','dormitory'])};
const QB_IX_MONKS={name:'monks',wealth:.4,program:(l,a)=>l?(a>=150?['dormitory','study','dormitory','store']:['dormitory','study']):(a>=150?['shrine','kitchen','dormitory','store']:['shrine','dormitory'])};
// the shell from a building's listed stacks: the biggest footprint standing on the ground (base within 2.6 m), at least 4 x 4 m
// and a 2.4 m storey; then its upper storeys: a stack raised on its top (within 0.4 m), centred on it (within 1 m), at least
// 0.8 of its plan, adds its storeys (a Xanadu tenement's three storeys over its ground block), again while one does. hs: every
// storey's height, the ground first (at most 4); null when none (a shrine, a wall, an open market)
function qnShellOf(list){let best=null;for(const s of list||[]){if(s.y>2.6||Math.min(s.w,s.d)<4||s.hs[0]<2.4)continue;if(!best||s.w*s.d>best.w*best.d)best=s;}
 if(!best)return null;const hs=best.hs.slice();let top=best.y+hs.reduce((a,b)=>a+b,0),more=true;
 while(more&&hs.length<4){more=false;for(const s of list){if(s===best||Math.abs(s.y-top)>.4||Math.hypot(s.x-best.x,s.z-best.z)>1||s.w*s.d<.8*best.w*best.d)continue;
  for(const h of s.hs)if(hs.length<4&&h>=2.2)hs.push(h);top=s.y+s.hs.reduce((a,b)=>a+b,0);more=true;break;}}
 const r=v=>Math.round(v*100)/100,H=hs.slice(0,4).map(r);
 return{x:r(best.x),y:r(best.y),z:r(best.z),w:r(best.w),d:r(best.d),ry:r(best.ry),hs:H,h:H[0],n:H.length,
  sig:[best.x,best.y,best.z,best.w,best.d,best.ry].map(v=>r(v)).concat(H).join(',')};}
// the programme a building's tags ask for (kits/interiors IX.BUILDING_PROGRAMS), its wealth; null: no interior
const QB_IX_WEALTH={poor:.25,middle:.5,rich:.8,civic:.7};
function qnIxProgram(key){const D=VERN.defs[key];if(!D)return null;const T=D.tags||{},ty=T.type||[],has=t=>ty.indexOf(t)>=0,w=QB_IX_WEALTH[T.wealth];
 const p=has('tavern/inn')?'tavern':has('religious')?'temple':has('industry')?'workshop':has('market/shop')?(has('single-family dwelling')||has('multi-family dwelling')?'shop':'shop'):
  has('single-family dwelling')||has('multi-family dwelling')?'dwelling':has('civic')?'civic':has('infrastructure')?'farm':null;   /* 'farm': store rooms (a granary) */
 return p?{program:p,wealth:w==null?.5:w}:null;}
// a wall along a -> b (the building's frame), y0..y1, its centre line moved off along n by off, thick; the openings
// [{u (centre along a -> b), w, y0, y1}] cut out (a door's full height; a window's sill and head kept)
function qnIxWall(a,b,n,off,thick,y0,y1,ops,item,c){const dx=b[0]-a[0],dz=b[1]-a[1],L=Math.hypot(dx,dz);if(L<.05)return;const t=[dx/L,dz/L],ry=Math.atan2(-t[1],t[0]);
 const at=(u,y,h,len)=>{if(len<.04||h<.04)return;const p=[a[0]+t[0]*u+n[0]*off,a[1]+t[1]*u+n[1]*off];vB(item,p[0],y,p[1],len,h,thick,ry,c);};
 const os=(ops||[]).map(o=>({u0:Math.max(0,o.u-o.w/2),u1:Math.min(L,o.u+o.w/2),y0:o.y0==null?0:o.y0,y1:o.y1==null?y1-y0:o.y1})).sort((p,q)=>p.u0-q.u0);
 let u=0;for(const o of os){at((u+o.u0)/2,y0,y1-y0,o.u0-u);if(o.y0>.05)at((o.u0+o.u1)/2,y0,o.y0,o.u1-o.u0);if(o.y1<y1-y0-.05)at((o.u0+o.u1)/2,y0+o.y1,y1-y0-o.y1,o.u1-o.u0);u=Math.max(u,o.u1);}
 at((u+L)/2,y0,y1-y0,L-u);}
// a slab with holes (a stair's well), y0..y1, in a material (the building's frame): kits/interiors' floors are polygons
function qnIxSlab(poly,holes,y0,y1,mat){const sh=new THREE.Shape(poly.map(p=>new THREE.Vector2(p[0],-p[1])));
 (holes||[]).forEach(h=>sh.holes.push(new THREE.Path(h.map(p=>new THREE.Vector2(p[0],-p[1])))));
 const m=new THREE.Mesh(new THREE.ExtrudeGeometry(sh,{depth:y1-y0,bevelEnabled:false}),mat);m.rotation.x=-Math.PI/2;m.position.y=y0;m.receiveShadow=true;return m;}
// the ceilings' lacquer, one material a colour for every type (a clone a type compiled a shader program each, and a clone
// loses the world-UV hook, Material.copy not carrying onBeforeCompile: 2026-11-16, the verify's GPU ran out of programs)
const QB_IX_CEIL={};
function qnIxCeilMat(hex){if(QB_IX_CEIL[hex])return QB_IX_CEIL[hex];const m=MAT.qLacq.clone();m.onBeforeCompile=MAT.qLacq.onBeforeCompile;
 if(MAT.qLacq.customProgramCacheKey)m.customProgramCacheKey=MAT.qLacq.customProgramCacheKey;m.color.setHex(hex);return QB_IX_CEIL[hex]=m;}
// a stair (solid steps, one a riser, each down to its storey's floor) or a ladder (rungs on two rails), as kits/interiors
// planned it: centre, dir (up), run, w, rise, risers, y0
function qnIxStair(S,c){const n=Math.max(1,S.risers),rh=S.rise/n,d=S.dir,ry=Math.atan2(-d[1],d[0])+Math.PI/2;
 if(S.kind==='ladder'){for(const e of[-1,1]){const q=[S.centre[0]-d[1]*e*S.w/2,S.centre[1]+d[0]*e*S.w/2];vB('vWood',q[0],S.y0,q[1],.08,S.rise,S.run,ry,c);}
  for(let i=1;i<n;i++){const u=-S.run/2+S.run*i/n;vB('vWood',S.centre[0]+d[0]*u,S.y0+i*rh-.03,S.centre[1]+d[1]*u,S.w,.05,.08,ry,c);}return;}
 for(let i=0;i<n;i++){const u=-S.run/2+S.run*(i+.5)/n;vB('vWood',S.centre[0]+d[0]*u,S.y0,S.centre[1]+d[1]*u,S.w,(i+1)*rh,S.run/n+.02,ry,c);}}
// one building type: plan its storeys, draw them and furnish them into a group in the building's frame (y 0 at the plot's
// ground). shell: qnShellOf's; key: the kit key (its tags pick the programme); seed; door: the street door the builder drew,
// in the shell's frame (qnIxDoorOf: {n [nu, nv] its face's outward normal, t along the face, w, h}; default the front's
// middle). Returns {G, plan, F (qnFurnishRooms' result: F.placed the pieces), door, ms} or null (no programme, no shell,
// no kits/interiors on the page). With a drawn door, the street doorway is drawn through: jambs and a threshold over the wall's depth, and a
// depth-only pane (QB_IX_PORTAL) on the face, so an open door shows the room, not the body's solid face behind it
function qnIxType(shell,key,seed,door,prog){const P=prog||qnIxProgram(key),IX=typeof KratorInteriors!=='undefined'?KratorInteriors:null;if(!P||!shell||!IX||!IX.planBuilding)return null;
 const t0=performance.now(),inset=.3,hw=shell.w/2-inset,hd=shell.d/2-inset,c=Math.cos(shell.ry),s=Math.sin(shell.ry);
 const W=(u,v)=>[shell.x+u*c+v*s,shell.z-u*s+v*c];   /* the stack's frame (+v its front) to the building's */
 /* the storeys: each planner level's clear height is its drawn storey less the slab, so level k's floor lies on storey k's base */
 const Dr=door||{n:[0,1],t:0,w:1.2,h:2.2},side=Dr.n[0]!==0,ext=side?hd:hw,dw=Math.max(.95,Math.min(Dr.w+.1,2*ext-1)),tt=Math.max(-ext+dw/2+.35,Math.min(ext-dw/2-.35,Dr.t));
 const fp=(off,t)=>side?W(Dr.n[0]*off,t):W(t,Dr.n[1]*off);   /* a point off the shell's centre along the door's normal, t along its face */
 const poly=[W(-hw,-hd),W(hw,-hd),W(hw,hd),W(-hw,hd)],y=shell.y+.06,SL=.2,hs=shell.hs||[shell.h];
 /* the batter: the kit's storeys lean in (qnStack: each storey's block its base's qnBatK at its top), so a storey above the ground
    is planned on its block's top where the lean is more than the walls' inset can take (the as-built review, 2026-12-07: the
    Azure Dream's 52 m ranges' top rooms ran 0.8 m past their block's ends over no floor); an axis that leans less keeps the base's
    line, so a stair along it still fits both storeys. The ground storey keeps the base's outline, whose edge the street door is
    on. A plan that finds no stair that way is planned again on the base (as before). prog.batter false: a shell drawn upright */
 let KB=[];{let bw=shell.w,bd=shell.d;for(const h of hs){const k=P.batter===false||typeof qnBatK!=='function'?1:qnBatK(bw,h,bd);bw*=k;bd*=k;
   KB.push([(shell.w-bw)/2>.25?bw:shell.w,(shell.d-bd)/2>.25?bd:shell.d]);}}
 const lpoly=i=>{const a=KB[i][0]/2-inset,b=KB[i][1]/2-inset;return[W(-a,-b),W(a,-b),W(a,b),W(-a,b)];};
 /* a ground-storey door of prog.doors goes to the planner as a street door too (FE's gates, entered on both faces): it keeps its
    stairs and landings off it, as off the street door (the as-built rerun, 2026-12-07: the Mule Gate's stair ran along its back
    door's wall and stood in the doorway). Its id is the plan's '<id>.street.<i>', i its place in this list (the door's is 0) */
 const g0=[];(P.doors||[]).forEach((E,k)=>{if(E.level|0)return;const sd=E.n[0]!==0,ex=sd?hd:hw,fo=sd?hw:hd,ew=Math.max(.95,Math.min(E.w+.1,2*ex-1)),et=Math.max(-ex+ew/2+.35,Math.min(ex-ew/2-.35,E.t));
  g0.push({k,i:g0.length+1,at:sd?W(E.n[0]*fo,et):W(et,E.n[1]*fo),w:ew});});
 const plan=lean=>IX.planBuilding({id:'qiblai.type.'+key+'.'+IX.hash(shell.sig),poly,y,levels:hs.map((v,i)=>i&&lean?{h:Math.max(2.2,v-SL),poly:lpoly(i)}:{h:Math.max(2.2,v-SL)}),
  doors:[{at:fp(side?hw:hd,tt),w:dw}].concat(g0.map(q=>({at:q.at,w:q.w}))),culture:'xanadu',wealth:P.wealth,wall:.2,partition:.12,slab:.2,roof:'flat',windows:false},P.program,P.stair?{seed:seed|0,stair:P.stair}:{seed:seed|0});   /* prog.stair: the planner's stair (a tower's steep one) */
 let B=null;try{const lean=KB.some(q=>q[0]!==shell.w||q[1]!==shell.d);B=plan(lean);
  if(lean&&(B.stairs||[]).length<hs.length-1){B=plan(false);KB=hs.map(()=>[shell.w,shell.d]);}}catch(e){return{error:'plan: '+(e&&e.message||e)};}
 /* prog.doors: more ways in, each {level, n, t, w, h} in the shell's frame as `door` is (a storey above the ground's: the Flashing
    Eye's Lip Range, entered at the bench two storeys over its rock-cut floors). Each is an opening in that storey's outer wall
    (core/walk gaps it), a fixture in its room that keeps the floor before it clear, and a doorway drawn as the street door's,
    with its portal pane on the face; returned in T.more. prog.bulbs false: no electric light (a house with none). prog.stair
    {w, riser, tread}: kits/interiors' stair for every flight (a tower's steep stair, whose run fits a narrow storey) */
 const more=[],inP=(Q,x,z)=>{let c=false;for(let i=0,j=Q.length-1;i<Q.length;j=i++){const a=Q[i],b=Q[j];if((a[1]>z)!==(b[1]>z)&&x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0])c=!c;}return c;};
 (P.doors||[]).forEach((E,kE)=>{const lv=B.levels[E.level|0],sd=E.n[0]!==0,lk=E.level|0,lw=lk&&KB[lk]?KB[lk][0]/2-inset:hw,ld=lk&&KB[lk]?KB[lk][1]/2-inset:hd,ex=sd?ld:lw,fo=sd?lw:ld;if(!lv)return;   /* the storey's own outline (the batter) */
  const ew=Math.max(.95,Math.min(E.w+.1,2*ex-1)),et=Math.max(-ex+ew/2+.35,Math.min(ex-ew/2-.35,E.t)),eh=Math.max(2,Math.min(E.h==null?2.2:E.h,lv.h-.1));
  const f2=(off,t)=>sd?W(E.n[0]*off,t):W(t,E.n[1]*off),at=f2(fo,et),ins=f2(fo-.55,et);let hit=null;
  /* a ground-storey one the planner took: its opening and its room's door are the plan's; drawn here (jambs, portal) as the others */
  const q0=g0.find(q=>q.k===kE);if(q0){const sid=B.id+'.street.'+q0.i,R=B.rooms.find(r=>(r.doors||[]).some(d=>d.id===sid)),D=R&&R.doors.find(d=>d.id===sid);
   if(D){if(B.walls.some(Wl=>(Wl.openings||[]).some(o=>o.door===sid))){more.push({level:lv.k,y:lv.y,at,w:ew,h:eh,n:E.n.slice(),t:et,room:R.id});return;}}}
  for(const Wl of B.walls){if(Wl.kind!=='exterior'||Wl.level!==lv.k)continue;const dx=Wl.b[0]-Wl.a[0],dz=Wl.b[1]-Wl.a[1],L=Math.hypot(dx,dz);if(L<ew)continue;
   const u=((at[0]-Wl.a[0])*dx+(at[1]-Wl.a[1])*dz)/L,off=Math.abs((at[0]-Wl.a[0])*dz-(at[1]-Wl.a[1])*dx)/L;if(off<.3&&u>ew/2&&u<L-ew/2){hit={Wl,u};break;}}
  if(!hit)return;const k=more.length;hit.Wl.openings.push({u:hit.u,w:ew,y0:0,y1:eh,door:'more.'+k});
  const R=B.rooms.find(r=>r.level===lv.k&&inP(r.poly,ins[0],ins[1]));
  /* a door of the room's record (the as-built review, 2026-12-07): a way out the record holds is one an audit checks and a walker
     starts from, and the placer keeps the floor before it clear (its door zones). Only a door no room wall takes stays a doorway
     fixture as before: a fixture standing on a recorded door's cells sealed it off from the room's other doors */
  let rec=false;if(R&&R.doors&&R.walls){let bw=null,bd=1e9,bu=0;for(const Wr of R.walls){const u=(at[0]-Wr.a[0])*Wr.t[0]+(at[1]-Wr.a[1])*Wr.t[1],uc=Math.max(0,Math.min(Wr.len,u)),dd=Math.hypot(Wr.a[0]+Wr.t[0]*uc-at[0],Wr.a[1]+Wr.t[1]*uc-at[1]);if(dd<bd){bd=dd;bw=Wr;bu=uc;}}
   if(bw&&bd<.8){rec=true;R.doors.push({i:R.doors.length,id:B.id+'.more.'+k,at:[IX.round(bw.a[0]+bw.t[0]*bu),IX.round(bw.a[1]+bw.t[1]*bu)],w:ew,to:'street',swing:'in',hinge:'left',h:eh,leaf:true,wall:bw.i,u:bu,n:bw.n,ry:bw.ry,more:true});}}
  if(R&&!rec)R.fixtures.push({i:R.fixtures.length,id:R.id+'.door.more.'+k,kind:'doorway',x:ins[0],z:ins[1],ry:Math.atan2(ins[0]-at[0],ins[1]-at[1]),w:ew,d:.5,h:eh,clearance:{front:1.2},reach:true,stair:null,end:null,bed:0});
  more.push({level:lv.k,y:lv.y,at,w:ew,h:eh,n:E.n.slice(),t:et,room:R?R.id:null});});
 /* door.shut: the plan's street door is no way out (the Flashing Eye's Lip Range: the planner wants a door on the lowest storey,
    which is cut into the rock; its houses are entered by prog.doors on a storey above). Its opening, its room's door record and
    the plan's door are taken out, so the wall is drawn whole and no record or audit counts a way out into the rock */
 if(door&&door.shut){const sid=d=>/\.street\.0$/.test(String(d&&(d.id||d)));
  for(const Wl of B.walls)if(Wl.kind==='exterior'&&Wl.openings)Wl.openings=Wl.openings.filter(o=>!(o.door&&sid(o.door)));
  for(const R of B.rooms)if(R.doors)R.doors=R.doors.filter(d=>!(d.to==='street'&&!d.more&&sid(d)));
  if(B.doors)B.doors=B.doors.filter(d=>d.kind!=='street');}
 const G=new THREE.Group();G.name='interior-type:'+key;
 // the shell drawn with the kit's items into G (kput's frame is the world's: none is set here, so G's frame is the building's)
 const saveK=KXF;KXF=null;const w0=xC(0xece4d6);   /* fixed colours: this runs on demand, after the page's draws */
 const ceilC=xC(P.program==='temple'?0x2a4a7a:P.name==='monks'?0x6a2a24:0x7a4a32),Lv=B.levels,top=Lv[Lv.length-1];
 vB('qPlankB',shell.x,shell.y,shell.z,shell.w-2*inset,.06,shell.d-2*inset,shell.ry,xC(0xf0e8dc));   /* the ground floor */
 vB('qLacqB',shell.x,top.y+top.h-.12,shell.z,(Lv.length>1?KB[Lv.length-1][0]:shell.w)-2*inset,.1,(Lv.length>1?KB[Lv.length-1][1]:shell.d)-2*inset,shell.ry,ceilC);   /* the top storey's ceiling, inside its block's top */
 for(const Wl of B.walls){const n=Wl.kind==='exterior'?[-Wl.out[0],-Wl.out[1]]:[0,0],y1=Wl.y+Wl.h-(Wl.level===Lv.length-1?.12:0);
  qnIxWall(Wl.a,Wl.b,n,Wl.kind==='exterior'?Wl.thick/2:0,Wl.thick,Wl.y,y1,Wl.openings,'xWashB',Wl.kind==='exterior'?w0:w0.clone().multiplyScalar(.94));}
 for(const S of B.stairs||[])if(S.centre)qnIxStair(S,xC(0x7a5a3c));
 /* the street doorway through the wall's depth (the face to the lining): two jambs, a lintel, a threshold */
 const fw=side?shell.w/2:shell.d/2,dep=fw-(side?hw:hd)+.02,mid=(fw+(side?hw:hd))/2,bry=shell.ry+(side?Math.PI/2:0),dh=Math.max(2,Math.min(Dr.h,hs[0]-.3));
 if(door&&!door.noPortal)for(const e of[-1,1]){const q=fp(mid,tt+e*(dw/2+.06));vB('xWashB',q[0],shell.y,q[1],.12,dh+.05,dep,bry,w0);}
 if(door&&!door.noPortal){const q=fp(mid,tt);vB('xWashB',q[0],shell.y+dh,q[1],dw+.24,.25,dep,bry,w0);vB('qPlankB',q[0],shell.y,q[1],dw,.06,dep,bry,xC(0xf0e8dc));}
 for(const M of more){const sd=M.n[0]!==0,lk=M.level|0,fw2=lk&&KB[lk-1]?(sd?KB[lk-1][0]:KB[lk-1][1])/2:(sd?shell.w/2:shell.d/2),fi=lk&&KB[lk]?(sd?KB[lk][0]:KB[lk][1])/2-inset:(sd?hw:hd),dp=fw2-fi+.02,md=(fw2+fi)/2,yb=M.y-.06,by=shell.ry+(sd?Math.PI/2:0);
  const f3=(off,t)=>sd?W(M.n[0]*off,t):W(t,M.n[1]*off);for(const e of[-1,1]){const q=f3(md,M.t+e*(M.w/2+.06));vB('xWashB',q[0],yb,q[1],.12,M.h+.05,dp,by,w0);}
  const q=f3(md,M.t);vB('xWashB',q[0],yb+M.h,q[1],M.w+.24,.25,dp,by,w0);vB('qPlankB',q[0],yb,q[1],M.w,.06,dp,by,xC(0xf0e8dc));}
 const bulbs=[];QB_BULB_SINK=bulbs;if(P.wealth>=.5&&P.bulbs!==false)for(const R of B.rooms){const lv=Lv[R.level]||Lv[0];qnIxBulbs(R.poly,lv.y,lv.h);}QB_BULB_SINK=null;   /* electric light, but not in the poor's houses */
 KXF=saveK;kbake(G);for(const k in KIT.items)KIT.items[k].length=0;
 /* the upper floors: a plank slab over a lacquered ceiling, each with its stair's well cut out */
 if(Lv.length>1){const mC=qnIxCeilMat(ceilC.getHex());for(const F of B.floors||[]){if(!F.level)continue;
  G.add(qnIxSlab(F.poly,F.holes,F.y-SL+.04,F.y,MAT.qPlank));G.add(qnIxSlab(F.poly,F.holes,F.y-SL,F.y-SL+.04,mC));}}
 const rooms=B.rooms;
 const F=qnFurnishRooms(rooms,G,{seed:33871+(seed|0),noTags:true,perType:3,passes:2,backtrack:4,name:'furniture:'+key});
 /* drawn before the page (renderOrder -2), then the portal (-1) on the face, then the body, whose face the portal hides */
 G.traverse(o=>{if(o.isMesh)o.renderOrder=-2;});
 if(door&&!door.noPortal){const q=fp(fw+.012,tt),m=new THREE.Mesh(new THREE.PlaneGeometry(dw,dh),QB_IX_PORTAL);m.position.set(q[0],shell.y+dh/2,q[1]);
  m.rotation.y=shell.ry+Math.atan2(Dr.n[0],Dr.n[1]);m.renderOrder=-1;m.castShadow=m.receiveShadow=false;m.raycast=()=>{};m.userData.probeSkip=true;m.name='portal';G.add(m);}
 for(const M of more){const sd=M.n[0]!==0,lk=M.level|0,off=(lk&&KB[lk-1]?(sd?KB[lk-1][0]:KB[lk-1][1])/2:(sd?shell.w/2:shell.d/2))+.012,q=sd?W(M.n[0]*off,M.t):W(M.t,M.n[1]*off),m=new THREE.Mesh(new THREE.PlaneGeometry(M.w,M.h),QB_IX_PORTAL);
  m.position.set(q[0],M.y-.06+M.h/2,q[1]);m.rotation.y=shell.ry+Math.atan2(M.n[0],M.n[1]);m.renderOrder=-1;m.castShadow=m.receiveShadow=false;m.raycast=()=>{};m.userData.probeSkip=true;m.name='portal.more';G.add(m);}
 return{G,plan:B,F,bulbs,more,shell:{x:shell.x,y:shell.y,z:shell.z,w:shell.w,d:shell.d,ry:shell.ry},program:P.name||P.program,door:{at:fp(side?hw:hd,tt),w:dw,h:dh},ms:Math.round(performance.now()-t0)};}
// the Xanadu kit's houses whose way in is no door record (core/door) but an archway: the merchant's konak's arch with its two
// timber leaves ajar (u 3.2 on its front). door.noPortal: a doorway walked through with no pane drawn in it
const QB_IX_ARCH={xa_rich_c:{n:[0,1],t:3.2,w:2.4,h:3.2}};
// electric light in a room (the owner, relayed 2026-11-16: "Qiblai will be electrified ... in buildings except in poor
// areas"): a bulb on a short cord under the ceiling for every 5 m of the room's plan each way, inside its outline. poly in
// the frame the caller draws in, y the floor, h the clear height; the caller bakes. Returns how many
let QB_BULB_SINK=null;   /* a list the caller sets: each bulb's [x, y, z] in its frame, for the light pool (settlements/qiblai 90v) */
function qnIxBulbs(poly,y,h){const xs=poly.map(p=>p[0]),zs=poly.map(p=>p[1]),x0=Math.min(...xs),x1=Math.max(...xs),z0=Math.min(...zs),z1=Math.max(...zs);
 const inP=(x,z)=>{let c=false;for(let i=0,j=poly.length-1;i<poly.length;j=i++){const a=poly[i],b=poly[j];if((a[1]>z)!==(b[1]>z)&&x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0])c=!c;}return c;};
 const nx=Math.max(1,Math.round((x1-x0)/5)),nz=Math.max(1,Math.round((z1-z0)/5)),yc=y+h-.42,iron=xC(0x2e2a26);let n=0;
 for(let i=0;i<nx;i++)for(let j=0;j<nz;j++){const x=x0+(i+.5)*(x1-x0)/nx,z=z0+(j+.5)*(z1-z0)/nz;if(!inP(x,z))continue;
  kput('vBulb',[x,yc,z],null,[.1,.13,.1],null);vB('vIron',x,yc+.1,z,.015,.3,.015,0,iron);if(QB_BULB_SINK)QB_BULB_SINK.push([x,yc-.1,z]);n++;}
 return n;}
// the depth-only pane in a street doorway: it writes depth and no colour, so the body's solid face behind it (drawn later)
// fails the depth test there and the room drawn before it shows (the kit's bodies are solid: the Vernacular's locked doors)
const QB_IX_PORTAL=new THREE.MeshBasicMaterial({colorWrite:false});
// the street door a builder drew on a shell: the KDOOR record (core/door) on one of its faces with its sill on the shell's
// base, the front's first (then the nearest the face's middle). pose {x, z, y, ry}: the building's place. Returns
// {D, n, t, w, h} in the shell's frame, or null
function qnIxDoorOf(shell,pose,doors){let best=null,bs=1e9;const c=Math.cos(pose.ry),s=Math.sin(pose.ry),c2=Math.cos(shell.ry),s2=Math.sin(shell.ry);
 for(const D of doors||[]){const dx=D.at[0]-pose.x,dz=D.at[2]-pose.z,u=dx*c-dz*s-shell.x,v=dx*s+dz*c-shell.z,su=u*c2-v*s2,sv=u*s2+v*c2;
  if(Math.abs(D.at[1]-pose.y-shell.y)>.35)continue;
  /* on a face: within 0.6 m inside it, or up to 1.3 m out in front of it (a door at the front of a porch or an iwan: the manor's) */
  const on=e=>e>-.6&&e<1.3;let n=null,t=0;if(on(Math.abs(sv)-shell.d/2)&&Math.abs(su)<shell.w/2){n=[0,sv>0?1:-1];t=su;}
  else if(on(Math.abs(su)-shell.w/2)&&Math.abs(sv)<shell.d/2){n=[su>0?1:-1,0];t=sv;}
  if(!n)continue;const sc=(n[1]===1?0:100)+Math.abs(t);if(sc<bs){bs=sc;best={D,n,t:Math.round(t*10)/10,w:Math.round(D.w*10)/10,h:Math.round(D.h*10)/10};}}
 return best;}
// a type's plan into a core/walk registry at a building's place (pose {x, z, y, ry}): kits/interiors' IX.walk.register on a
// view of W that turns the building's frame into the world's (each wall block a square about its centre, as the planner's
// are). ground: the ground's height outside the street door (world); the entry flight rises from it. Returns its report
function qnIxWalk(T,pose,W,ground,tag){const IX=KratorInteriors;if(!T||!T.plan||!W||!IX.walk)return null;
 const c=Math.cos(pose.ry),s=Math.sin(pose.ry),f=(x,z)=>[pose.x+x*c+z*s,pose.z-x*s+z*c],Y=pose.y;
 const V={floor:o=>{const r=o.rect;return W.poly({pts:[[r[0],r[2]],[r[1],r[2]],[r[1],r[3]],[r[0],r[3]]].map(q=>f(q[0],q[1]).concat(o.y+Y)),name:o.name,tag:o.tag});},
  strip:o=>{const a=f(o.a[0],o.a[1]),b=f(o.b[0],o.b[1]);return W.strip({a:[a[0],a[1],o.a[2]+Y],b:[b[0],b[1],o.b[2]+Y],w:o.w,name:o.name,tag:o.tag});},
  poly:o=>W.poly({pts:o.pts.map(q=>f(q[0],q[1]).concat(q[2]+Y)),name:o.name,tag:o.tag}),
  block:(b,tg)=>{const m=f((b[0]+b[1])/2,(b[2]+b[3])/2),h=Math.max(b[1]-b[0],b[3]-b[2])/2;return W.block([m[0]-h,m[0]+h,m[1]-h,m[1]+h,b[4]+Y,b[5]+Y],tg);},
  blocked:(x,y,z,r,h)=>{const m=f(x,z);return W.blocked(m[0],y+Y,m[1],r,h);},
  floorBelow:(x,z,y,st)=>{const m=f(x,z);return W.floorBelow(m[0],m[1],y+Y,st);}};
 const res=IX.walk.register({id:tag,rooms:[],buildings:[T.plan],baseY:ground-Y},V,{tag,blockStep:.15});   /* 0.15 m blocks: a 0.9 m door clears ~0.95 (0.3's left 0.8, tight for a 0.35 m walker) */
 /* modular house roof terrace deck (Q-M4): register walkable roof deck polygon [x, z, y] and open step doorway */
 if(T.roofDeck&&T.roofDeck.rect){const r=T.roofDeck.rect,ry=T.roofDeck.y+Y;
  W.poly({pts:[[r[0],r[2]],[r[1],r[2]],[r[1],r[3]],[r[0],r[3]]].map(q=>f(q[0],q[1]).concat(ry)),name:'roof deck',tag});
  for(const st of T.steps||[]){if(st.closed||!st.door)continue;const n=[Math.sin(st.ry||0),Math.cos(st.ry||0)],t=[n[1],-n[0]];
   for(const k of[-.8,-.4,0,.4])for(const l of[-.35,0,.35]){const q=f(st.door[0]+n[0]*k+t[0]*l,st.door[1]+n[1]*k+t[1]*l);
    for(let g=0;g<6;g++){const b=W.blocked(q[0],Y+st.y+.05,q[1],.2,1.7);if(!b||b.tag!==tag)break;W.setBlock(b,false);}}}}
 return res;}
/* a modular house's own interior type (Q-M1b / Q-M4): planned directly from H.interior (keyed <def>@<seed>, never qnShellOf) */
function qnIxModType(it,key,seed){const IX=typeof KratorInteriors!=='undefined'?KratorInteriors:null;if(!it||!IX||!IX.sets)return null;
 const t0=performance.now();
 let inst;try{inst=IX.sets.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'local.'});}catch(e){return{error:'mod plan: '+(e&&e.message||e)};}
 const B=inst&&inst.buildings&&inst.buildings[0];if(!B)return{error:'mod plan: no building'};
 const G=new THREE.Group();G.name='interior-mod:'+it.key;
 const saveK=KXF;KXF=null;const w0=xC(0xece4d6),ceilC=xC(0x7a4a32),Lv=B.levels,SL=.25,b0=it.bodies[0];
 const xs=b0.poly.map(p=>p[0]),zs=b0.poly.map(p=>p[1]),cx=(Math.min(...xs)+Math.max(...xs))/2,cz=(Math.min(...zs)+Math.max(...zs))/2;
 const gw=Math.max(...xs)-Math.min(...xs),gd=Math.max(...zs)-Math.min(...zs);
 vB('qPlankB',cx,b0.y,cz,gw,.06,gd,0,xC(0xf0e8dc));
 for(const Wl of B.walls){const n=Wl.kind==='exterior'?[-Wl.out[0],-Wl.out[1]]:[0,0];
  qnIxWall(Wl.a,Wl.b,n,Wl.kind==='exterior'?Wl.thick/2:0,Wl.thick,Wl.y,Wl.y+Wl.h,Wl.openings,'xWashB',Wl.kind==='exterior'?w0:w0.clone().multiplyScalar(.94));}
 for(const S of B.stairs||[])if(S.centre)qnIxStair(S,xC(0x7a5a3c));
 const bulbs=[];QB_BULB_SINK=bulbs;if(it.wealth>=.5)for(const R of B.rooms){const lv=Lv[R.level]||Lv[0];qnIxBulbs(R.poly,lv.y,lv.h);}QB_BULB_SINK=null;
 KXF=saveK;kbake(G);for(const k in KIT.items)KIT.items[k].length=0;
 if(Lv.length>1){const mC=qnIxCeilMat(ceilC.getHex());for(const F of B.floors||[]){if(!F.level)continue;
  G.add(qnIxSlab(F.poly,F.holes,F.y-SL+.04,F.y,MAT.qPlank));G.add(qnIxSlab(F.poly,F.holes,F.y-SL,F.y-SL+.04,mC));}}
 const F=qnFurnishRooms(B.rooms,G,{seed:33871+(seed|0),noTags:true,perType:3,passes:2,backtrack:4,name:'furniture:'+it.key});
 G.traverse(o=>{if(o.isMesh)o.renderOrder=-2;});
 const d0=(b0.doors||[])[0];
 return{G,plan:B,F,bulbs,more:[],program:'modhouse',door:d0?{at:d0.at,w:d0.w,h:2.1}:null,roofDeck:it.roofDeck||null,steps:it.steps||[],ms:Math.round(performance.now()-t0)};}
// the kit's mass cut at every door a type plans (the as-built reviews, 2026-12-07: tools/asbuilt/FIX-PLANS.md plan 1, M1). A
// building's mass is the kit's solid block (qnCube: one instance of an InstancedMesh, kbake) and its interior is planned inside
// it; where a planned way out met a face the builder had cut no opening in, a walker stepped through the interior's wall into
// the block's face 0.4-0.5 m beyond it, behind the kit's door plate (the Red Monastery's shrines, towers and ranges, every
// building of the Azure Dream). qnIxCut(T, g) takes every door of T's plan on an exterior wall (the planner's street doors and
// prog.doors' more: both are openings of its walls), posed by the placed group g, and in the scene's instanced meshes outside
// the interiors: an instance lying wholly in a doorway (the kit's door plate, its painted leaf) is hidden; one whose faces cross
// a doorway (the block, a plinth, a lining) is hidden and redrawn as a mesh of its own beside it, each face parallel to the door
// within 1.3 m beyond the wall line with the doorway's rectangle cut out (the jambs and threshold qnIxType draws line the cut).
// core/door's leaves ('door leaves ...') are real doors and stay. o.skip(opening, wall): a door to leave. T.cutDoors: the doors in
// the world instead of a plan's ({c [x, y, z] the sill's middle on the wall line, n [x, 0, z] out, w, h, id}: a kit interior piece's).
// Deterministic; a door is cut once whatever calls it again. Returns {doors, hidden, cut}. [web]: three.js.
const QB_CUT={mats:new Map(),done:new Set(),boxes:new Map(),stats:{doors:0,hidden:0,cut:0}};
/* K1 (tools/asbuilt/FIX-PLANS.md plan 3; kits/interiors/API.md section 7): every door the cutter handles is counted in
   globalThis.KDOORCUT.qiblai for the verify harness's `doors-cut` assert. A door is uncut when a face of a kit block still
   crosses its doorway after the pass (a face not parallel to the door, which the cutter leaves: a block turned across it) */
QB_CUT.doors={planned:0,cut:0,uncut:0,first:[]};
if(typeof globalThis!=='undefined')(globalThis.KDOORCUT=globalThis.KDOORCUT||{}).qiblai=QB_CUT.doors;
function qnIxCutDoors(T,g,o){if(T&&T.cutDoors)return T.cutDoors.map(d=>{const n=new THREE.Vector3(d.n[0],0,d.n[2]).normalize();   /* doors given in the world: {c [x, y, z] the sill's middle on the wall line, n, w, h, id} */
  return{c:new THREE.Vector3(d.c[0],d.c[1],d.c[2]),n,t:new THREE.Vector3(-n.z,0,n.x),w:d.w,h:d.h,id:String(d.id)};});
 const P=T&&T.plan,D=[];if(!P||!g)return D;g.updateMatrixWorld(true);const M=g.matrixWorld,skip=o&&o.skip;
 for(const Wl of P.walls||[]){if(Wl.kind!=='exterior'||!Wl.out)continue;const dx=Wl.b[0]-Wl.a[0],dz=Wl.b[1]-Wl.a[1],L=Math.hypot(dx,dz);if(L<.05)continue;
  for(const op of Wl.openings||[]){if(!op.door||(skip&&skip(op,Wl)))continue;const x=Wl.a[0]+dx/L*op.u,z=Wl.a[1]+dz/L*op.u,y0=Wl.y+(op.y0||0);
   const c=new THREE.Vector3(x,y0,z).applyMatrix4(M),n=new THREE.Vector3(Wl.out[0],0,Wl.out[1]).transformDirection(M);n.y=0;n.normalize();
   D.push({c,n,t:new THREE.Vector3(-n.z,0,n.x),w:op.w,h:(op.y1==null?2.2:op.y1)-(op.y0||0),id:String(op.door)});}}
 return D;}
function qnIxCut(T,g,o){const D=qnIxCutDoors(T,g,o).filter(d=>{const k=[d.c.x,d.c.y,d.c.z].map(v=>Math.round(v*100)).join(',');if(QB_CUT.done.has(k))return false;QB_CUT.done.add(k);return true;});
 const res={doors:D.length,hidden:0,cut:0};if(!D.length)return res;
 const NEAR=-.02,FAR=1.3,PAR=.8,PAD=.3;
 /* the doors' world box, for the first rejection */
 let bx0=1e9,bx1=-1e9,by0=1e9,by1=-1e9,bz0=1e9,bz1=-1e9;for(const d of D){const r=Math.max(d.w/2,FAR)+PAD+.5;bx0=Math.min(bx0,d.c.x-r);bx1=Math.max(bx1,d.c.x+r);bz0=Math.min(bz0,d.c.z-r);bz1=Math.max(bz1,d.c.z+r);by0=Math.min(by0,d.c.y-PAD);by1=Math.max(by1,d.c.y+d.h+PAD);}
 const skipObj=m=>{for(let a=m;a;a=a.parent){const u=a.userData||{};if(u.furniture||u.biome||u.lodCopy||u.people||u.isGround||u.probeSkip)return true;
   if(/^(interior|furniture|qiblai-interiors|door leaves|doorway|portal)/.test(a.name||''))return true;}return false;};
 const IMs=[];scene.traverse(m=>{if((m.isInstancedMesh||(m.isMesh&&m.userData.qbCut))&&m.visible!==false&&m.geometry&&m.geometry.attributes.position&&!skipObj(m))IMs.push(m);});
 const IM=new THREE.Matrix4(),W=new THREE.Matrix4(),Z=new THREE.Matrix4().makeScale(0,0,0),p=new THREE.Vector3(),q=new THREE.Vector3();
 /* each instanced mesh's instance boxes in the world, once (the kit's meshes do not move) */
 /* a mesh an earlier call cut (a block spanning several buildings: the Lip Range's houses stand on one) is one piece, cut again */
 const cntOf=m=>m.isInstancedMesh?m.count:1,matAt=(m,i,M)=>m.isInstancedMesh?m.getMatrixAt(i,M):M.identity();
 const boxesOf=m=>{let B=QB_CUT.boxes.get(m.uuid);if(B&&B.n===cntOf(m))return B.a;const g0=m.geometry;if(!g0.boundingBox)g0.computeBoundingBox();const bb=g0.boundingBox,a=new Float32Array(cntOf(m)*6);
  m.updateMatrixWorld(true);for(let i=0;i<cntOf(m);i++){matAt(m,i,IM);W.multiplyMatrices(m.matrixWorld,IM);let x0=1e9,x1=-1e9,y0=1e9,y1=-1e9,z0=1e9,z1=-1e9;
   for(let k=0;k<8;k++){p.set(k&1?bb.max.x:bb.min.x,k&2?bb.max.y:bb.min.y,k&4?bb.max.z:bb.min.z).applyMatrix4(W);x0=Math.min(x0,p.x);x1=Math.max(x1,p.x);y0=Math.min(y0,p.y);y1=Math.max(y1,p.y);z0=Math.min(z0,p.z);z1=Math.max(z1,p.z);}
   a.set([x0,x1,y0,y1,z0,z1],i*6);}const all=[1e9,-1e9,1e9,-1e9,1e9,-1e9];for(let i=0;i<cntOf(m);i++)for(let k=0;k<6;k+=2){all[k]=Math.min(all[k],a[i*6+k]);all[k+1]=Math.max(all[k+1],a[i*6+k+1]);}
  a.all=all;QB_CUT.boxes.set(m.uuid,{n:cntOf(m),a});return a;};
 /* a door's frame: s along the wall, v up from the sill, e out from the wall line */
 const fr=(d,x,y,z)=>{const rx=x-d.c.x,rz=z-d.c.z;return[rx*d.t.x+rz*d.t.z,y-d.c.y,rx*d.n.x+rz*d.n.z];};
 /* a convex polygon of barycentric vertices {s, v, b} clipped to f(s, v) >= 0 */
 const clip=(Pg,f)=>{const out=[];for(let i=0;i<Pg.length;i++){const A=Pg[i],B=Pg[(i+1)%Pg.length],fa=f(A),fb=f(B);if(fa>=0)out.push(A);
   if((fa>=0)!==(fb>=0)){const k=fa/(fa-fb);out.push({s:A.s+(B.s-A.s)*k,v:A.v+(B.v-A.v)*k,b:[0,1,2].map(j=>A.b[j]+(B.b[j]-A.b[j])*k)});}}return out;};
 for(const m of IMs){const box=boxesOf(m),A=box.all;let hit=null;if(!A||A[1]<bx0||A[0]>bx1||A[3]<by0||A[2]>by1||A[5]<bz0||A[4]>bz1)continue;
  for(let i=0;i<cntOf(m);i++){const b=i*6;if(box[b+1]<bx0||box[b]>bx1||box[b+3]<by0||box[b+2]>by1||box[b+5]<bz0||box[b+4]>bz1)continue;
   /* the doors this instance's box comes near */
   const near=D.filter(d=>{let s0=1e9,s1=-1e9,v0=1e9,v1=-1e9,e0=1e9,e1=-1e9;for(let k=0;k<8;k++){const f=fr(d,box[b+(k&1)],box[b+2+(k>>1&1)],box[b+4+(k>>2&1)]);
     s0=Math.min(s0,f[0]);s1=Math.max(s1,f[0]);v0=Math.min(v0,f[1]);v1=Math.max(v1,f[1]);e0=Math.min(e0,f[2]);e1=Math.max(e1,f[2]);}
    if(s1<-d.w/2||s0>d.w/2||v1<0||v0>d.h||e1<NEAR||e0>FAR)return false;d._in=s0>-d.w/2-PAD&&s1<d.w/2+PAD&&v0>-PAD&&v1<d.h+PAD&&e0>NEAR-PAD&&e1<FAR;return true;});
   if(!near.length)continue;(hit=hit||[]).push([i,near.map(d=>({d,inside:d._in}))]);}
  if(!hit)continue;const g0=m.geometry,Pa=g0.attributes.position,Na=g0.attributes.normal,Ua=g0.attributes.uv,Ix=g0.index,cnt=Ix?Ix.count:Pa.count;
  const NM=new THREE.Matrix3();let changed=false;
  for(const [i,near] of hit){matAt(m,i,IM);W.multiplyMatrices(m.matrixWorld,IM);NM.getNormalMatrix(W);
   const tris=[],blk=new Set();for(let k=0;k+2<cnt;k+=3){const ids=[0,1,2].map(j=>Ix?Ix.getX(k+j):k+j),P3=ids.map(a=>new THREE.Vector3(Pa.getX(a),Pa.getY(a),Pa.getZ(a)).applyMatrix4(W));
    const nn=new THREE.Vector3().subVectors(P3[1],P3[0]).cross(q.subVectors(P3[2],P3[0]));const ar=nn.length();if(ar<1e-9){tris.push({ids,P3,cuts:[]});continue;}nn.divideScalar(ar);
    const cuts=near.filter(({d})=>{const F=P3.map(v=>fr(d,v.x,v.y,v.z));
     if(Math.abs(nn.x*d.n.x+nn.z*d.n.z)<PAR){   /* left whole: blocking when it crosses the doorway's middle (10 cm in from its edges) */
      if(Math.max(...F.map(f=>f[2]))>.05&&Math.min(...F.map(f=>f[2]))<FAR&&Math.max(...F.map(f=>f[0]))>-d.w/2+.1&&Math.min(...F.map(f=>f[0]))<d.w/2-.1
       &&Math.max(...F.map(f=>f[1]))>.1&&Math.min(...F.map(f=>f[1]))<d.h-.1)blk.add(d);
      return false;}
     if(Math.max(...F.map(f=>f[2]))<NEAR||Math.min(...F.map(f=>f[2]))>FAR)return false;
     return !(Math.max(...F.map(f=>f[0]))<=-d.w/2||Math.min(...F.map(f=>f[0]))>=d.w/2||Math.max(...F.map(f=>f[1]))<=0||Math.min(...F.map(f=>f[1]))>=d.h);}).map(x=>x.d);
    tris.push({ids,P3,cuts});}
   const block=()=>{for(const d of blk)d._blocked=d._blocked||((m.name||'kit')+' #'+i);};
   if(!tris.some(t=>t.cuts.length)){block();continue;}changed=true;if(m.isInstancedMesh)m.setMatrixAt(i,Z);else m.visible=false;
   /* a piece wholly in a doorway (the door plate, the painted leaf): hidden and not redrawn */
   if(near.every(x=>x.inside)){res.hidden++;continue;}block();
   const pos=[],nor=[],uv=[];
   for(const t of tris){let polys=[[0,1,2].map(j=>({s:0,v:0,b:[j===0?1:0,j===1?1:0,j===2?1:0]}))];
    for(const d of t.cuts){const F=t.P3.map(v=>fr(d,v.x,v.y,v.z)),s0=-d.w/2,s1=d.w/2,v0=0,v1=d.h,next=[];
     for(const Pg of polys){const Q=Pg.map(V=>{let s=0,v=0;for(let j=0;j<3;j++){s+=V.b[j]*F[j][0];v+=V.b[j]*F[j][1];}return{s,v,b:V.b};});
      const L=clip(Q,V=>s0-V.s),R=clip(Q,V=>V.s-s1),mid=clip(clip(Q,V=>V.s-s0),V=>s1-V.s),Bo=clip(mid,V=>v0-V.v),To=clip(mid,V=>V.v-v1);
      for(const r of[L,R,Bo,To])if(r.length>=3)next.push(r);}polys=next;}
    for(const Pg of polys)for(let k=1;k+1<Pg.length;k++)for(const V of[Pg[0],Pg[k],Pg[k+1]]){
     const at=(A,get)=>{let s=[0,0,0];for(let j=0;j<3;j++){const g1=get(t.ids[j]);for(let c=0;c<g1.length;c++)s[c]+=V.b[j]*g1[c];}return s;};
     const w3=at(null,a=>{const v=new THREE.Vector3(Pa.getX(a),Pa.getY(a),Pa.getZ(a)).applyMatrix4(W);return[v.x,v.y,v.z];});pos.push(w3[0],w3[1],w3[2]);
     if(Na){const n3=at(null,a=>[Na.getX(a),Na.getY(a),Na.getZ(a)]);const nv=new THREE.Vector3(n3[0],n3[1],n3[2]).applyMatrix3(NM).normalize();nor.push(nv.x,nv.y,nv.z);}
     if(Ua){const u2=at(null,a=>[Ua.getX(a),Ua.getY(a)]);uv.push(u2[0],u2[1]);}}}
   if(pos.length){const G2=new THREE.BufferGeometry();G2.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));if(Na)G2.setAttribute('normal',new THREE.Float32BufferAttribute(nor,3));else G2.computeVertexNormals();
    if(Ua)G2.setAttribute('uv',new THREE.Float32BufferAttribute(uv,2));
    let col=null;if(m.instanceColor){const a=m.instanceColor.array;col=new THREE.Color(a[i*3],a[i*3+1],a[i*3+2]);}
    const m0=Array.isArray(m.material)?m.material[0]:m.material,mk=m0.uuid+'|'+(col?col.getHexString():'');let mat=QB_CUT.mats.get(mk);
    if(!mat){mat=m0.clone();if(m0.onBeforeCompile)mat.onBeforeCompile=m0.onBeforeCompile;if(m0.customProgramCacheKey)mat.customProgramCacheKey=m0.customProgramCacheKey;if(col&&mat.color)mat.color.multiply(col);QB_CUT.mats.set(mk,mat);}
    const me=new THREE.Mesh(G2,mat);me.name=(m.name||'kit')+' cut';me.castShadow=m.castShadow;me.receiveShadow=m.receiveShadow;me.renderOrder=m.renderOrder;me.userData.qbCut=true;
    /* drawn in the world's frame, under the instanced mesh's parent (its matrix undone) */
    (m.parent||scene).add(me);(m.parent||scene).updateMatrixWorld(true);const Pi=new THREE.Matrix4().copy((m.parent||scene).matrixWorld).invert();me.applyMatrix4(Pi);res.cut++;}}
  if(changed){QB_CUT.boxes.delete(m.uuid);if(m.isInstancedMesh)m.instanceMatrix.needsUpdate=true;else{(m.parent||scene).remove(m);m.geometry.dispose();}}}
 const K=QB_CUT.doors;for(const d of D){K.planned++;if(!d._blocked){K.cut++;continue;}K.uncut++;res.uncut=(res.uncut|0)+1;
  if(K.first.length<12)K.first.push({key:(o&&o.name)||(T&&T.key)||null,room:null,door:d.id,at:[d.c.x,d.c.z].map(v=>Math.round(v*100)/100),why:'a face of '+d._blocked+' crosses the doorway, not parallel to it'});}
 QB_CUT.stats.doors+=res.doors;QB_CUT.stats.hidden+=res.hidden;QB_CUT.stats.cut+=res.cut;window._qbCut=QB_CUT.stats;return res;}
// the ground dug out of a planned interior (the as-built reviews, 2026-12-07: plan 1, M3). A building on a slope, or one whose
// lower storeys are cut into the rock (the Flashing Eye's Lip Range), stands on a heightfield that runs on through its block:
// inside, the ground came up through the lowest rooms' floors (0.5-1.1 m at the Lip Range, 0.6 m in one of the Azure Dream's
// cells). qnIxExcavate(T, g) cuts, out of every ground mesh (userData.isGround), the part over the type's shell (its block's
// outer face, 5 cm in) that stands above the shell's floor: each such triangle is dropped from its mesh and what is left of it
// (outside the shell, or under the floor) is redrawn in a mesh of its own beside it (the same material, userData and frame,
// every attribute carried). The block's walls hide the cut's edge and the floor covers what is left under it; terrainH, the
// walk and the flora are not touched. Deterministic; a triangle is cut once. Returns {tris, meshes}. [web]: three.js.
/* an attribute's component c of item i, read and written (r128 has no getComponent) */
const qbGet=(A,i,c)=>c===0?A.getX(i):c===1?A.getY(i):c===2?A.getZ(i):A.getW(i),qbSet=(A,i,c,x)=>c===0?A.setX(i,x):c===1?A.setY(i,x):c===2?A.setZ(i,x):A.setW(i,x);
function qbClip(Pg,f){const out=[];for(let i=0;i<Pg.length;i++){const A=Pg[i],B=Pg[(i+1)%Pg.length],fa=f(A),fb=f(B);if(fa>=0)out.push(A);
  if((fa>=0)!==(fb>=0)){const k=fa/(fa-fb);out.push({b:[0,1,2].map(j=>A.b[j]+(B.b[j]-A.b[j])*k)});}}return out;}
function qnIxExcavate(T,g,o){const S=T&&T.shell,res={tris:0,meshes:0};if(!S||!g)return res;g.updateMatrixWorld(true);const M=g.matrixWorld,e=(o&&o.inset)==null?.05:o.inset;
 const c=Math.cos(S.ry),s=Math.sin(S.ry),Wf=(u,v)=>[S.x+u*c+v*s,S.z-u*s+v*c];
 const O=new THREE.Vector3(Wf(0,0)[0],S.y+.02,Wf(0,0)[1]).applyMatrix4(M),U=new THREE.Vector3(Wf(1,0)[0],S.y,Wf(1,0)[1]).applyMatrix4(M),V=new THREE.Vector3(Wf(0,1)[0],S.y,Wf(0,1)[1]).applyMatrix4(M),B0=new THREE.Vector3(Wf(0,0)[0],S.y,Wf(0,0)[1]).applyMatrix4(M);
 const eu=U.sub(B0).setY(0).normalize(),ev=V.sub(B0).setY(0).normalize(),hw=S.w/2-e,hd=S.d/2-e,cutY=O.y;
 const R=Math.hypot(hw,hd),bx0=O.x-R,bx1=O.x+R,bz0=O.z-R,bz1=O.z+R;
 const grounds=[];scene.traverse(m=>{if(m.isMesh&&!m.isInstancedMesh&&m.userData&&m.userData.isGround&&m.visible!==false&&m.geometry&&m.geometry.attributes.position)grounds.push(m);});
 const CS=8;QB_CUT.tgrid=QB_CUT.tgrid||new Map();
 for(const m of grounds){m.updateMatrixWorld(true);const G0=m.geometry,P=G0.attributes.position,I=G0.index,n=(I?I.count:P.count)/3|0,Mw=m.matrixWorld,v=new THREE.Vector3();
  if(!G0.boundingBox)G0.computeBoundingBox();const bb=G0.boundingBox.clone().applyMatrix4(Mw);if(bb.max.x<bx0||bb.min.x>bx1||bb.max.z<bz0||bb.min.z>bz1||bb.max.y<cutY)continue;
  const vi=(t,j)=>I?I.getX(t*3+j):t*3+j,wp=a=>{v.fromBufferAttribute(P,a).applyMatrix4(Mw);return[v.x,v.y,v.z];};
  /* the mesh's triangles on an 8 m grid of the world, once */
  let TG=QB_CUT.tgrid.get(m.uuid);if(!TG){TG=new Map();for(let t=0;t<n;t++){const q=[0,1,2].map(j=>wp(vi(t,j)));
    const i0=Math.floor(Math.min(q[0][0],q[1][0],q[2][0])/CS),i1=Math.floor(Math.max(q[0][0],q[1][0],q[2][0])/CS),j0=Math.floor(Math.min(q[0][2],q[1][2],q[2][2])/CS),j1=Math.floor(Math.max(q[0][2],q[1][2],q[2][2])/CS);
    for(let a=i0;a<=i1;a++)for(let b=j0;b<=j1;b++){const k=a*131072+b;let L=TG.get(k);if(!L)TG.set(k,L=[]);L.push(t);}}QB_CUT.tgrid.set(m.uuid,TG);}
  const seen=new Set(),hit=[];
  for(let a=Math.floor(bx0/CS);a<=Math.floor(bx1/CS);a++)for(let b=Math.floor(bz0/CS);b<=Math.floor(bz1/CS);b++)for(const t of TG.get(a*131072+b)||[]){if(seen.has(t))continue;seen.add(t);
   const ids=[0,1,2].map(j=>vi(t,j));if(ids[0]===ids[1]&&ids[1]===ids[2])continue;const q=ids.map(wp);
   const F=q.map(w=>{const dx=w[0]-O.x,dz=w[2]-O.z;return[dx*eu.x+dz*eu.z,dx*ev.x+dz*ev.z,w[1]-cutY];});
   if(Math.max(F[0][2],F[1][2],F[2][2])<=0)continue;if(F.every(f=>f[0]<-hw)||F.every(f=>f[0]>hw)||F.every(f=>f[1]<-hd)||F.every(f=>f[1]>hd))continue;
   const lin=k=>V=>V.b[0]*F[0][k]+V.b[1]*F[1][k]+V.b[2]*F[2][k],su=lin(0),sv=lin(1),sy=lin(2),T0=[{b:[1,0,0]},{b:[0,1,0]},{b:[0,0,1]}];
   const cutP=qbClip(qbClip(qbClip(qbClip(qbClip(T0,V=>su(V)+hw),V=>hw-su(V)),V=>sv(V)+hd),V=>hd-sv(V)),sy);
   if(cutP.length<3)continue;let ar=0;for(let k=1;k+1<cutP.length;k++){const A=cutP[0],B1=cutP[k],C=cutP[k+1];ar+=Math.abs((su(B1)-su(A))*(sv(C)-sv(A))-(sv(B1)-sv(A))*(su(C)-su(A)))/2;}if(ar<1e-5)continue;
   const mid=qbClip(qbClip(T0,V=>su(V)+hw),V=>hw-su(V)),keep=[qbClip(T0,V=>-hw-su(V)),qbClip(T0,V=>su(V)-hw),qbClip(mid,V=>-hd-sv(V)),qbClip(mid,V=>sv(V)-hd),
    qbClip(qbClip(qbClip(mid,V=>sv(V)+hd),V=>hd-sv(V)),V=>-sy(V))].filter(r=>r.length>=3);
   hit.push({t,ids,keep});}
  if(!hit.length)continue;
  /* the triangles dropped from the mesh (collapsed onto their first corner), what is left of them in a mesh beside it */
  const names=Object.keys(G0.attributes),out={};names.forEach(k=>out[k]=[]);
  for(const H of hit){if(I){I.setX(H.t*3+1,H.ids[0]);I.setX(H.t*3+2,H.ids[0]);}else for(const k of names){const A=G0.attributes[k];for(const j of[1,2])for(let c2=0;c2<A.itemSize;c2++)qbSet(A,H.t*3+j,c2,qbGet(A,H.t*3,c2));}
   for(const Pg of H.keep)for(let k=1;k+1<Pg.length;k++)for(const Vx of[Pg[0],Pg[k],Pg[k+1]])for(const nm of names){const A=G0.attributes[nm];
    for(let c2=0;c2<A.itemSize;c2++){let x=0;for(let j=0;j<3;j++)x+=Vx.b[j]*qbGet(A,H.ids[j],c2);out[nm].push(x);}}}
  if(I)I.needsUpdate=true;else names.forEach(k=>G0.attributes[k].needsUpdate=true);res.tris+=hit.length;
  if(out.position.length){const G2=new THREE.BufferGeometry();for(const nm of names){const A=G0.attributes[nm];G2.setAttribute(nm,new THREE.Float32BufferAttribute(out[nm],A.itemSize,A.normalized));}
   const me=new THREE.Mesh(G2,m.material);me.name=m.name+' (dug round '+((o&&o.name)||'an interior')+')';me.userData=Object.assign({},m.userData);me.receiveShadow=m.receiveShadow;me.castShadow=m.castShadow;me.renderOrder=m.renderOrder;
   me.position.copy(m.position);me.quaternion.copy(m.quaternion);me.scale.copy(m.scale);(m.parent||scene).add(me);res.meshes++;}}
 QB_CUT.stats.dug=(QB_CUT.stats.dug|0)+res.tris;window._qbCut=QB_CUT.stats;return res;}

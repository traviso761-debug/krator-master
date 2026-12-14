/* ================================================================= JIMJAM: Modular Houses — The Drawer (88r)
   [draw]: a JJMOD record (88p) laid out by JJPLAN (88q), drawn on the Iziz Vernacular's helpers (the sheet contract
   kits/iziz-vernacular/sheet.py, as Dilihan's modular and frontier pages are): each body a hollow vnBody whose walls are cut
   by its vnDoor and vnWin calls, the record's interior item planned inside it (vnIxStructure) and furnished by the
   Vernacular's pass (95i); everything else from JJPLAN's primitives, through the kit's instancing (kdef/kput), one kit item
   per (shape, material). The brick, plaster, marble and terracotta are Jimjam's own packed sets (settlements/jimjam/tex,
   bound by the modular page's 88y). No black voids: every door is a core/door leaf (IZDOOR), every window boards,
   a gut pane, glass or an alabaster jali.
   VERN.def jj_mod_poor / jj_mod_middle / jj_mod_rich: o.v the variant, o.frame a frame to look for, o.ward, o.trade,
   o.storeys, o.state, o.fired, o.walls passed to the record; o.grow n storeys grown by edit (JJMOD.grow).
   Every planned door is counted in KDOORCUT['jimjam-modular'] (kits/interiors API.md section 7). */
const JJM_FAM={brick:0xa4503a,brickYellow:0xc8a468,bandBrick:0xa85a40,brickDark:0x4a3832,ochre:0xd8b888,brickDeep:0x7a3428,marble:0xeae6de,domeTerracotta:0xc06a44};
const JJM_MATK={brick:'jjmBrick',brickYellow:'jjmBrickYellow',bandBrick:'jjmBand',brickDark:'jjmClinker',ochre:'jjmPlaster',brickDeep:'jjmDeep',marble:'jjmMarble',domeTerracotta:'jjmTerra'};
const JJM_PLACED=[];   /* every house drawn on the page: {key, house, plan} (verify.py reads it) */
(function jjmMats(){
 for(const f in JJM_FAM)MAT[JJM_MATK[f]]=vWorldUV(new THREE.MeshStandardMaterial({color:vC(JJM_FAM[f]),roughness:f==='marble'?.45:.9,metalness:0}),.5);
 const M=(k,c,r,m,o)=>{MAT[k]=new THREE.MeshStandardMaterial(Object.assign({color:vC(c),roughness:r,metalness:m||0},o||{}));};
 M('jjmLime',0xeee6d4,.9);M('jjmTimber',0x6a4a30,.85);M('jjmDark',0x241c18,1);M('jjmBrass',0xb08a3c,.35,.85);
 M('jjmCloth',0xe8dcc0,.95,0,{side:THREE.DoubleSide});M('jjmAlab',0xf2ece0,.5,0,{transparent:true,opacity:.92});M('jjmMud',0x9a7a58,.95);
 M('jjmReed',0xb8a070,.95);M('jjmLeaf',0x4a6a2c,.9,0,{side:THREE.DoubleSide});M('jjmStone',0x9a8e80,.85);
 M('jjmWater',0x3a5a5e,.08,.2,{transparent:true,opacity:.85});
})();
/* the wall family of each JJMOD style, and every planner material key's MAT key */
const JJM_WALL={red:'jjmBrick',yellow:'jjmBrickYellow',banded:'jjmBand',clinker:'jjmClinker',plaster:'jjmPlaster'};
function jjmMatKey(m,H){
 if(m==='wall')return JJM_WALL[H.style.walls]||'jjmBrick';
 if(m==='trim')return H.style.trim==='marble'?'jjmMarble':H.style.trim==='brick'?'jjmDeep':'jjmLime';
 return{plinth:'jjmStone',marble:'jjmMarble',clinker:'jjmClinker',plaster:'jjmLime',terracotta:'jjmTerra',timber:'jjmTimber',dark:'jjmDark',
  water:'jjmWater',reed:'jjmReed',brass:'jjmBrass',cloth:'jjmCloth',alabaster:'jjmAlab',mud:'jjmMud',leaf:'jjmLeaf'}[m]||'jjmBrick';}
const JJM_GEO=(function(){
 const vault=new THREE.CylinderGeometry(1,1,1,16,1,false,0,Math.PI).rotateZ(Math.PI/2);   /* axis x, rise y 0..1, span z -1..1 */
 const hip=new THREE.ConeGeometry(Math.SQRT1_2,1,4,1).rotateY(Math.PI/4).translate(0,.5,0);
 return{box:VBOX,cyl:VPOST,dome:VDOME,vault,hip};
})();
/* a vault is seen from below too (the room under it): its item takes a two-sided copy of the material, made once the page's 88y
   has bound the sets (the builders run after it) */
function jjmItem(geo,mk){const name='jjm_'+geo+'_'+mk;
 if(!KIT.defs[name]){let m=MAT[mk];if(geo==='vault'){m=m.clone();m.side=THREE.DoubleSide;}kdef(name,JJM_GEO[geo],m);}return name;}
function jjmCol(p,H){if(p.c)return vC(p.c);if(H.style.state==='worn'&&(p.m==='wall'||p.m==='trim'))return vC(0xd6ccc0);return null;}
/* one primitive of JJPLAN */
function jjmPut(p,H){const mk=jjmMatKey(p.m,H),c=jjmCol(p,H);
 if(p.k==='box')vB(jjmItem('box',mk),p.x,p.y,p.z,p.w,p.h,p.d,p.ry,c);
 else if(p.k==='band')vnBand(jjmItem('box',mk),p.x,p.y,p.z,p.w,p.h,p.d,p.ry,c,.12);
 else if(p.k==='cyl'){if(p.ry)kput(jjmItem('cyl',mk),[p.x,p.y,p.z],vQ(p.ry,Math.PI/2,0),[p.w/2,p.h,p.d/2],c);else vPst(jjmItem('cyl',mk),p.x,p.y,p.z,p.w/2,p.h,c);}
 else if(p.k==='dome')kput(jjmItem('dome',mk),[p.x,p.y,p.z],null,[p.w/2,p.h,p.d/2],c);
 else if(p.k==='vault')kput(jjmItem('vault',mk),[p.x,p.y,p.z],p.ry?vQ(p.ry,0,0):null,[p.w,p.h,p.d/2],c);
 else if(p.k==='hip')kput(jjmItem('hip',mk),[p.x,p.y,p.z],p.ry?vQ(p.ry,0,0):null,[p.w,p.h,p.d],c);}
/* an alabaster jali in a window's gap: a lattice of bars in the wall's middle */
function jjmJali(w,t){const it=jjmItem('box','jjmAlab'),m=loc(w.x,w.z,0,-t/2,w.ry);
 for(let i=0;i<=4;i++){const q=loc(m[0],m[1],-w.w/2+i*w.w/4,0,w.ry);vB(it,q[0],w.y,q[1],.05,w.h,.05,w.ry);}
 for(let j=0;j<=5;j++)vB(it,m[0],w.y+j*(w.h-.05)/5,m[1],w.w,.05,.05,w.ry);
 /* the diagonals that make it a jali, not a grille */
 for(let i=0;i<4;i++){const q=loc(m[0],m[1],-w.w/2+(i+.5)*w.w/4,0,w.ry);kput(it,[q[0],w.y+w.h/2,q[1]],vQ(w.ry,0,(i%2?1:-1)*.5),[.035,w.h*.98,.035],null);}}
const JJM_LEAF={doorPlank:0x6a4a30,doorStudded:0x4a3424,doorCarved:0x6a4428};
const JJM_WINKIND={shutter:'shut',gut:'lit',glass:'glass',jali:'open'};
/* the v-th house of a frame (or any) in the seed order, the options passed to the record */
function jjmHouse(wealth,o){
 const wi=['poor','middle','rich'].indexOf(wealth),v=(o.v==null?0:o.v|0);
 const opt={ward:o.ward,trade:o.trade,storeys:o.storeys,state:o.state,fired:o.fired,walls:o.walls};
 for(const k in opt)if(opt[k]==null)delete opt[k];
 let H=null;
 if(o.seed!=null)H=JJMOD.house(Object.assign({wealth,seed:o.seed>>>0,frame:o.frame},opt));
 else{let n=0;
  for(let i=0;i<4000&&!H;i++){const h=JJMOD.house(Object.assign({wealth,seed:KMODHOUSE.seedFor(40101,wi,i),frame:o.frame},opt));
   if(o.frame&&h.frame.kind!==o.frame)continue;if(n++===v)H=h;}
  if(!H)throw new Error('jjmHouse: no '+wealth+' '+(o.frame||'house')+' #'+v);}
 for(let g=0;g<(o.grow|0);g++)H=JJMOD.grow(H);
 return H;}
function jjmHollow(H){const C=VERN.cur;return !!(VERN.interiors&&C&&Array.isArray(C.hollow)&&typeof KratorInteriors!=='undefined'&&H.interior&&H.interior.bodies.length);}
/* a door's u on its face as vnFaceOf measures it (left to right seen from outside) */
function jjmFaceU(B,face,x,z){return face==='F'?x-B.x:face==='B'?B.x-x:face==='E'?B.z-z:z-B.z;}
const JJM_FACEI={F:0,B:1,E:2,W:3};
function jjmBuild(wealth,G,o){
 o=o||{};
 const H=o.house||jjmHouse(wealth,o),hollow=jjmHollow(H),R=JJPLAN.plan(H);
 G.userData.xmod=H;
 const L=R.lot,key=JJMOD.keyOf(H);
 vnReg('Jimjam '+H.frame.kind+' ('+H.wealth+', '+H.frame.ward+(H.frame.trade?', '+H.frame.trade:'')+')',0,0,Math.max(L.x1-L.x0,L.z1-L.z0)*.48,R.bodies.reduce((a,b)=>Math.max(a,b.y+b.h),0)+1,
  {culture:'jimjam',style:'jimjam-modular',wealth:H.wealth,type:[H.frame.households>1?'dwelling-multi':'dwelling-single'],note:key+' '+H.frame.kind+' '+H.style.walls+' '+H.style.fired+' '+H.style.state});
 /* the bodies: hollow walls (a solid box when the page draws no interiors) over a board floor */
 const BY={};
 for(const b of R.bodies)BY[b.id]=vnBody(jjmItem('box',jjmMatKey('wall',H)),b.x,b.y,b.z,b.w,b.h,b.d,0,H.style.state==='worn'?vC(0xd6ccc0):null,{t:b.t,floor:'vWood'});
 const trimIt=jjmItem('box',jjmMatKey('trim',H));
 for(const d of R.doors){
  const leafC=vC(d.part==='doorStudded'?JJPLAN.FIRED_C[H.style.fired]:JJM_LEAF[d.part]||JJM_LEAF.doorPlank,d.part==='doorStudded'?.7:1);
  vnDoor(d.x,d.y,d.z,d.ry,d.w,d.h,trimIt,null,leafC);
  if(d.part==='doorStudded'||d.part==='doorCarved'){/* the painted birth-wheel over the door */
   const q=loc(d.x,d.z,0,.22,d.ry);kput(jjmItem('cyl','jjmBrass'),[q[0],d.y+d.h+.55,q[1]],vQ(d.ry,Math.PI/2,0),[.22,.04,.22],vC(JJPLAN.FIRED_C[H.style.fired]));}}
 for(const w of R.wins){vnWin(w.x,w.y,w.z,w.ry,w.w,w.h,JJM_WINKIND[w.cover]||'shut',trimIt,null,false);if(w.cover==='jali')jjmJali(w,R.bodies.find(b=>b.id===w.body).t);}
 for(const p of R.prims)jjmPut(p,H);
 if(hollow){/* the planner draws from a stream seeded by the plan's id (kits/interiors 46-planner: hash(prefix + key)), and 69e plans
   under 'local.' while 95i furnishes the plan it makes under 'iziz.<def>.<job>.': two different plans of one item, the furniture
   standing in the drawn stairwell. The drawn plan is made here under 95i's own prefix (its job is the next one pushed) */
  VHOLLOW.plans[H.interior.key]=KratorInteriors.sets.instantiate(H.interior,0,0,0,{baseY:0,register:false,seed:0,prefix:'iziz.'+VERN.cur.D.key+'.'+VHOLLOW.jobs.length+'.'});
  vnIxStructure(VERN.cur,H.interior);
  /* every planned door cut (kits/interiors API.md section 7: the harness's doors-cut) */
  const K=(globalThis.KDOORCUT=globalThis.KDOORCUT||{}),T=K['jimjam-modular']||(K['jimjam-modular']={planned:0,cut:0,uncut:0,first:[]});
  const faceOf=(b,x,z)=>Math.abs(z-(b.z+b.d/2))<.01?'F':Math.abs(z-(b.z-b.d/2))<.01?'B':Math.abs(x-(b.x+b.w/2))<.01?'E':'W';
  for(const ib of H.interior.bodies){const b=R.bodies.find(q=>q.id===ib.id),B=BY[ib.id];
   for(const d of ib.doors){T.planned++;const f=faceOf(b,d.at[0],d.at[1]),u=jjmFaceU(B,f,d.at[0],d.at[1]);
    if(B&&B.ops.some(op=>op.door&&op.face===JJM_FACEI[f]&&Math.abs(op.u-u)<.5&&op.y0<.3))T.cut++;
    else{T.uncut++;if(T.first.length<12)T.first.push({key:H.interior.key,room:ib.id,door:d.at.join(','),at:d.at,why:'no gap within 0.5 m'});}}}}
 JJM_PLACED.push({key,house:H,plan:R,hollow});
}
VERN.def({key:'jj_mod_poor',name:'Jimjam Modular House (Poor)',family:'dwellings-jimjam',w:23,d:21,h:16,nv:8,
 tags:{culture:'jimjam',style:'jimjam-modular',wealth:'poor',type:['dwelling-multi']},build:(G,o)=>jjmBuild('poor',G,o)});
VERN.def({key:'jj_mod_middle',name:'Jimjam Modular House (Middle)',family:'dwellings-jimjam',w:22,d:21,h:19,nv:8,
 tags:{culture:'jimjam',style:'jimjam-modular',wealth:'middle',type:['dwelling-single']},build:(G,o)=>jjmBuild('middle',G,o)});
VERN.def({key:'jj_mod_rich',name:'Jimjam Modular House (Rich)',family:'dwellings-jimjam',w:24,d:30,h:18,nv:8,
 tags:{culture:'jimjam',style:'jimjam-modular',wealth:'rich',type:['dwelling-single'],lit:true},build:(G,o)=>jjmBuild('rich',G,o)});

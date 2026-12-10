/* ================================================================= NORTH BASIN: the shared hulk parts and primitives (NBHULK)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), order-free.
   kits/dilihan/PLAN-FRONTIER.md section 5: one set of hulk parts for every north-basin frontier kit (the Dilihan/Jimjam
   frontier in kits/dilihan, the highlander frontier in kits/highlands), read in place. Every hull is steel (the owner,
   2026-12-09): the stranded lake boats of biomes/dambasins (trawler, tug, barge), cut up by boat-breakers.

   PRIMITIVES. A part is drawn as a list of plain primitives, which each kit's host turns into meshes (the Dilihan frontier:
   kits/dilihan/extra/88u; a Godot importer the same way):
     {k:'box'|'cyl'|'vault'|'dome'|'jali'|'hip'|'windCatcher', m:family, x, y, z, w, h, d, ry, rx, c}
       x, y, z   the base centre (y the bottom), metres, in the house's frame
       w, h, d   extents before rotation: box as given; cyl w = d the diameter; vault w the length along its axis (local x),
                 d the span, h the rise; dome w = d the diameter, h the rise
       ry, rx    turn about y, then tilt about the local x axis (radians); c an optional tint '#rrggbb'; leaf 1 on a door's
                 leaf (a host with real doors, core/door, draws it as one)
       m         a north-basin family (kits/north-basin/materials.json: adobe brick clinker plaster reed poplar salvage tarp
                 dung basalt rammed turf wattle felt salt) or a host colour key: dark (a shadowed opening), glass, brass,
                 orange, terracotta, ochre (yellow brick), timber, vine
   NBHULK.P.box(...) etc. build them; NBHULK.bounds(prims) and NBHULK.tris(prims) measure them.

   PARTS. NBHULK.PARTS[key] = {slot, wealthAny, tris, name}; NBHULK.part(key, {seed, at:{x,y,z,ry}, w, h, wear}) -> prims.
   hullSection is a record here (its size, cut and keel); its shape comes from the wrecks' hull (DBW.hullOf), as hullCut and hullCap. */
const NBHULK=(function(){
 'use strict';
 const R=()=>{if(typeof KRAND==='undefined')throw new Error('NBHULK: core/rand (KRAND) is not loaded');return KRAND;};
 const u=(seed,name,salt)=>{const K=R();return K.unit(K.hash(K.child(seed>>>0,name),salt==null?0:salt));};
 const r3=x=>Math.round(x*1000)/1000;
 const KINDS=['box','cyl','vault','dome','jali','hip','windCatcher','hullCut','hullCap'];
 function prim(k,m,x,y,z,w,h,d,ry,o){const p={k,m,x:r3(x),y:r3(y),z:r3(z),w:r3(w),h:r3(h),d:r3(d),ry:r3(ry==null?0:ry)};
  if(o&&o.rx)p.rx=r3(o.rx);if(o&&o.c)p.c=o.c;if(o&&o.leaf)p.leaf=1;if(o&&o.hull)p.hull=o.hull;return p;}
 const P={
  box:(m,x,y,z,w,h,d,ry,o)=>prim('box',m,x,y,z,w,h,d,ry,o),
  cyl:(m,x,y,z,dia,h,ry,o)=>prim('cyl',m,x,y,z,dia,h,dia,ry,o),
  vault:(m,x,y,z,len,rise,span,ry,o)=>prim('vault',m,x,y,z,len,rise,span,ry,o),
  dome:(m,x,y,z,dia,rise,o)=>prim('dome',m,x,y,z,dia,rise,dia,0,o),
  jali:(m,x,y,z,w,h,ry,o)=>prim('jali',m,x,y,z,w,h,.12,ry,o),
  hip:(m,x,y,z,w,rise,d,ry,o)=>prim('hip',m,x,y,z,w,rise,d,ry,o),
  windCatcher:(m,x,y,z,w,h,d,ry,o)=>prim('windCatcher',m,x,y,z,w,h,d,ry,o),
  /* a cut of a wreck's hull, its length along local x (w), from the keel (y) up; hull {kind, srcL, beam, depth, cut:[t0, t1]}:
     the host takes the shape from DBW.hullOf (biomes/dambasins/src/50-db-wrecks.js), stations t0..t1 stretched to w */
  hullCut:(m,x,y,z,len,hull,ry)=>prim('hullCut',m,x,y,z,len,hull.depth,hull.beam,ry,{hull}),
  /* the wall closing a cut's end: the section at station t (hull.t), a flat face; x the end's place */
  hullCap:(m,x,y,z,hull,ry)=>prim('hullCap',m,x,y,z,.05,hull.depth,hull.beam,ry,{hull}),
  /* a point in a frame turned by ry: local (lx, lz) about (x, z) */
  at:(x,z,lx,lz,ry)=>[x+lx*Math.cos(ry)+lz*Math.sin(ry),z-lx*Math.sin(ry)+lz*Math.cos(ry)]
 };
 /* triangles a primitive costs (the host's geometry: a box 12, a 16-sided drum 64, a vault 64, a 20 x 10 dome 400) */
 const TRIS={box:12,cyl:64,vault:64,dome:400,jali:120,hip:40,windCatcher:300,hullCut:420,hullCap:32};
 const tris=ps=>ps.reduce((t,p)=>t+(TRIS[p.k]||0),0);
 function bounds(ps){let x0=1e9,x1=-1e9,y0=1e9,y1=-1e9,z0=1e9,z1=-1e9;
  for(const p of ps){const rr=Math.hypot(p.w,p.d)/2+(p.rx?p.h:0);
   x0=Math.min(x0,p.x-rr);x1=Math.max(x1,p.x+rr);z0=Math.min(z0,p.z-rr);z1=Math.max(z1,p.z+rr);
   y0=Math.min(y0,p.y);y1=Math.max(y1,p.y+p.h+(p.rx?Math.max(p.w,p.d):0));}
  return{x0,x1,y0,y1,z0,z1};}
 function valid(p){if(KINDS.indexOf(p.k)<0)return'kind '+p.k;
  for(const f of['x','y','z','w','h','d','ry'])if(!isFinite(p[f]))return f+' not finite';
  if(!(p.w>0&&p.h>0&&p.d>0))return'size '+p.w+' x '+p.h+' x '+p.d;if(!p.m)return'no material';return null;}

 /* ---- the shared hulk parts: their records and primitives. A door or window part is drawn on a wall face: at.{x,y,z} the
    face's foot at the opening's centre, at.ry the face's outward turn (local +z points out of the wall). */
 const PARTS={
  hullSection:  {slot:'hull',tris:500,name:'a cut hull section stood on its keel'},
  wheelhouse:   {slot:'annex',tris:380,name:'a wheelhouse set down on a plinth as a room'},
  plateLean:    {slot:'roof',tris:70,name:'one pitch of hull plate on poplar; a plate byre or shed'},
  plateLeaf:    {slot:'door',tris:60,name:'a hull plate on strap hinges'},
  plateShutter: {slot:'window',tris:40,name:'a plate shutter on strap hinges'},
  plateFence:   {slot:'yard',tris:70,name:'hull plate on posts'},
  platePalisade:{slot:'yard',tris:120,name:'tall plate on posts, a fighting palisade'},
  porthole:     {slot:'window',tris:60,name:"a ship's scuttle, brass ring"},
  hatch:        {slot:'door',tris:90,name:"a ship's watertight door"},
  funnelChimney:{slot:'top',tris:110,name:"a hulk's funnel as a chimney"},
  boilerStove:  {slot:'annex',tris:120,name:"a ship's boiler as a stove"},
  gangway:      {slot:'access',tris:80,name:'plank or ladder between decks'},
  crowsNest:    {slot:'top',tris:140,name:'a lookout on a mast stump'}
 };
 const DRAW={
  plateLeaf(o){const a=o.at,ry=a.ry,[x,z]=P.at(a.x,a.z,0,.04,ry);
   return[P.box('dark',a.x,a.y,a.z,.96,2.0,.06,ry),P.box('salvage',x,a.y,z,.9,1.92,.03,ry,{leaf:1}),
    P.box('salvage',P.at(a.x,a.z,0,.07,ry)[0],a.y+.4,P.at(a.x,a.z,0,.07,ry)[1],.95,.06,.02,ry),
    P.box('salvage',P.at(a.x,a.z,0,.07,ry)[0],a.y+1.5,P.at(a.x,a.z,0,.07,ry)[1],.95,.06,.02,ry)];},
  hatch(o){const a=o.at,ry=a.ry,[x,z]=P.at(a.x,a.z,0,.05,ry);
   return[P.box('dark',a.x,a.y,a.z,.92,1.9,.06,ry),P.box('salvage',x,a.y+.05,z,.86,1.8,.06,ry,{c:'#6f7a74',leaf:1}),
    P.cyl('brass',P.at(a.x,a.z,.3,.1,ry)[0],a.y+1.0,P.at(a.x,a.z,.3,.1,ry)[1],.08,.08,ry)];},
  plateShutter(o){const a=o.at,ry=a.ry,w=(o.w==null?.6:o.w),h=(o.h==null?.7:o.h),[x,z]=P.at(a.x,a.z,0,.04,ry);
   return[P.box('dark',a.x,a.y,a.z,w,h,.06,ry),P.box('salvage',P.at(a.x,a.z,-w*.6,.06,ry)[0],a.y,P.at(a.x,a.z,-w*.6,.06,ry)[1],w*.55,h,.02,ry),
    P.box('salvage',x,a.y+h,z,w+.1,.05,.08,ry)];},
  porthole(o){const a=o.at,ry=a.ry,[x,z]=P.at(a.x,a.z,0,.04,ry);
   return[P.cyl('brass',x,a.y,z,.46,.06,ry,{rx:Math.PI/2}),P.cyl('glass',P.at(a.x,a.z,0,.07,ry)[0],a.y+.03,P.at(a.x,a.z,0,.07,ry)[1],.36,.02,ry,{rx:Math.PI/2})];},
  plateLean(o){/* a one-pitch plate roof over w x d, rising to the back: at the eaves' centre */
   const a=o.at,w=(o.w==null?3:o.w),d=(o.d==null?3:o.d),rise=(o.h==null?.6:o.h),ang=Math.atan2(rise,d),[x,z]=P.at(a.x,a.z,0,-d/2,a.ry);
   return[P.box('salvage',x,a.y+rise/2,z,w+.3,.04,Math.hypot(d,rise)+.3,a.ry,{rx:ang})];},
  plateFence(o){const a=o.at,L=(o.w==null?4:o.w),n=Math.max(2,Math.round(L/1.2)),out=[];
   for(let i=0;i<=n;i++){const [x,z]=P.at(a.x,a.z,-L/2+i*L/n,0,a.ry);out.push(P.box('poplar',x,a.y,z,.1,1.6,.1,a.ry));}
   for(let i=0;i<n;i++){const [x,z]=P.at(a.x,a.z,-L/2+(i+.5)*L/n,.06,a.ry);out.push(P.box('salvage',x,a.y+.15,z,L/n+.05,1.35,.02,a.ry));}
   return out;},
  platePalisade(o){const a=o.at,L=(o.w==null?4:o.w),n=Math.max(2,Math.round(L/1.0)),out=[];
   for(let i=0;i<=n;i++){const [x,z]=P.at(a.x,a.z,-L/2+i*L/n,0,a.ry);out.push(P.box('poplar',x,a.y,z,.14,2.6,.14,a.ry));}
   for(let i=0;i<n;i++){const [x,z]=P.at(a.x,a.z,-L/2+(i+.5)*L/n,.08,a.ry);out.push(P.box('salvage',x,a.y+.1,z,L/n+.05,2.3,.03,a.ry));}
   return out;},
  funnelChimney(o){const a=o.at,h=(o.h==null?2.2:o.h);
   return[P.cyl('salvage',a.x,a.y,a.z,.62,h,0),P.cyl('dark',a.x,a.y+h*.72,a.z,.66,.18,0,{c:'#2a2422'}),P.cyl('dark',a.x,a.y+h,a.z,.5,.05,0)];},
  boilerStove(o){const a=o.at;return[P.cyl('salvage',a.x,a.y,a.z,1.0,1.2,a.ry,{c:'#5a4a42'}),P.cyl('salvage',a.x,a.y+1.2,a.z,.22,1.4,0)];},
  wheelhouse(o){const a=o.at,w=(o.w==null?3.6:o.w),d=(o.d==null?2.6:o.d),h=2.4,out=[P.box('clinker',a.x,a.y,a.z,w+.3,.4,d+.3,a.ry),P.box('salvage',a.x,a.y+.4,a.z,w,h,d,a.ry,{c:'#d8d2c8'}),
    P.box('salvage',a.x,a.y+.4+h,a.z,w+.24,.08,d+.24,a.ry)];
   const n=Math.max(2,Math.floor(w/.8));for(let i=0;i<n;i++){const [x,z]=P.at(a.x,a.z,-w/2+(i+.5)*w/n,d/2+.01,a.ry);
    out.push(P.box('dark',x,a.y+1.6,z,w/n-.14,.7,.03,a.ry));}
   return out;},
  gangway(o){const a=o.at,L=(o.w==null?4:o.w),rise=(o.h==null?0:o.h),ang=Math.atan2(rise,L);
   return[P.box('timber',a.x,a.y+rise/2,a.z,.9,.06,Math.hypot(L,rise),a.ry,{rx:-ang})];},
  crowsNest(o){const a=o.at,h=(o.h==null?5:o.h);
   return[P.cyl('salvage',a.x,a.y,a.z,.3,h,0),P.cyl('salvage',a.x,a.y+h,a.z,1.4,.9,0),P.cyl('dark',a.x,a.y+h+.85,a.z,1.3,.05,0)];},
  hullSection(o){/* the cut stood on its keel (on chocks when the keel stands clear), both ends walled (o.endWall, mud brick) */
   const a=o.at,h=o.hull,g=h.keelGap==null?0:h.keelGap,out=[],H={kind:h.kind,srcL:h.srcL,beam:h.beam,depth:h.depth,cut:h.cut};   /* h.holes: doors cut in the plating (the cut only) */
   if(g>.02)for(const f of[-.35,0,.35])out.push(P.box('basalt',a.x+f*h.len,a.y,a.z,.6,g,.9,0));
   out.push(P.hullCut('salvage',a.x,a.y+g,a.z,h.len,h.holes&&h.holes.length?Object.assign({holes:h.holes},H):H,0));
   out.push(P.hullCap(o.endWall||'adobe',a.x-h.len/2,a.y+g,a.z,Object.assign({t:h.cut[0]},H),0),
    P.hullCap(o.endWall||'adobe',a.x+h.len/2,a.y+g,a.z,Object.assign({t:h.cut[1]},H),0));
   return out;}
 };
 function part(key,o){const f=DRAW[key];if(!f)throw new Error('NBHULK.part: no part '+key);return f(o||{at:{x:0,y:0,z:0,ry:0}});}
 /* a hull section's record: kind, length and beam from the kind's ranges, a cut from the midbody, the keel's gap */
 const HULLS={trawler:{L:[24,42],B:[6.5,9]},tug:{L:[18,28],B:[6,8]},barge:{L:[30,60],B:[8,12]}};
 return{P,TRIS,KINDS,PARTS,DRAW,HULLS,part,tris,bounds,valid,u};
})();
if(typeof module!=='undefined')module.exports=NBHULK;

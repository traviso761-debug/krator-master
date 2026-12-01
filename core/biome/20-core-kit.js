// ================================================================= BIOME CORE — kit
// Two ways to put geometry in the world, both cheap:
//   INSTANCED ITEMS   BIO.def(name,geo,mat) once, BIO.put(name,...) thousands of
//                     times, one InstancedMesh per item at bake. Per-instance
//                     colour, and optional per-instance extras (aN normal, aC2
//                     second colour) for the foliage shaders, or any other
//                     named vec4 (aP0, aP1...) for the animation shaders.
//   MERGED BUCKET     BIO.tri/quad/tube/lathe/surf write vertex-coloured
//                     triangles into a bucket per material family; one Mesh per
//                     family at bake. Boles, limbs, logs, boulders go here.
// Both are charged to BIO.cur by the accounting in 10-core-head.js.
(function(){const {TAU,clamp,lerp,mix,smooth,reseed,rng,rr,ri,pick,h3,vnoise,fbm}=BIO.fn;
// ---------------------------------------------------------------- kits (namespaces)
// Several kits can share one page (biomes/WORLD.md), and two kits may both call an item
// 'trunk' or a bucket 'bark0'. Each kit has its own REGISTRY of item definitions, their
// instances and its buckets: BIO.kit(name) makes `name` current, so BIO.defs, BIO.items,
// BIO.order and BIO.buckets point at its registry and BIO.kitName names it (material
// cache keys carry it). It returns the kit that was current. A kit calls it at the top of
// its first fragment and BIO.kitEnd(api) at the end of its last (after 75, if it has fauna): that wraps every function on its
// export object (build, dress...) to run in its registry, and restores the default kit.
// A page that never calls it works in the default kit '' exactly as before.
BIO.kits={};BIO.kitName=null;
BIO.kit=function(name){name=name||'';const prev=BIO.kitName;if(name===prev)return prev;let R=BIO.kits[name];
 if(!R)R=BIO.kits[name]={defs:{},items:{},order:[],buckets:{}};
 BIO.defs=R.defs;BIO.items=R.items;BIO.order=R.order;BIO.buckets=R.buckets;BIO.kitName=name;return prev;};
BIO.kitWrap=function(name,api){for(const k of Object.keys(api)){const f=api[k];if(typeof f!=='function'||f._kit!=null)continue;
  const w=function(){const prev=BIO.kit(name);try{return f.apply(this,arguments);}finally{BIO.kit(prev);}};w._kit=name;api[k]=w;}
 return api;};
BIO.kitEnd=function(api){const name=BIO.kitName;if(api){BIO.kitWrap(name,api);BIO.kits[name].api=api;}BIO.kit('');return api;};   // api: what core/tags reads the kit's TAGS, species and plants from
// ONE SPECIES' BUILDER BY KEY (PLAN-LANDS.md H2, a lookup only): a loaded kit's species record and its builder, without
// building the kit. The kits already export make(sp, x, y, z) (the pass's own tree record) and grow(T, lv) (that one tree
// into the kit's buckets) beside SPECIES; a kit may instead name its own per key as api.builders[key] = {make, grow}.
// Both run in the source kit's registry (kitWrap). null when the kit is not on the page or has no such species or builder.
BIO.kitBuilder=function(kit,key){const R=BIO.kits[kit],api=R&&R.api;if(!api)return null;
 const own=api.builders&&api.builders[key],SP=api.SPECIES,sp=SP&&SP.findIndex?SP.findIndex(S=>S&&S.key===key):-1;
 if(own&&typeof own.make==='function'&&typeof own.grow==='function')return{kit,key,api,sp,species:sp>=0?SP[sp]:own.species||null,make:own.make,grow:own.grow,own:true};
 if(sp<0||typeof api.make!=='function'||typeof api.grow!=='function')return null;
 return{kit,key,api,sp,species:SP[sp],make:function(){return api.make.apply(api,[sp].concat([].slice.call(arguments)));},grow:function(T,lv){return api.grow(T,lv);},own:false};};
// a material cache key in the current kit's name ('' adds nothing)
BIO.kitKey=function(k){return BIO.kitName?BIO.kitName+'|'+k:k;};
BIO.kit('');
// GROWABLE FLOAT32 STORES (nhighlands-1, internal): the items' matrices and colours and the buckets' vertices
// were plain arrays of doubles, eight bytes a float and a page crash at ~16M triangles on a 43 km^2 map. These
// keep four bytes a float and the same push() the builders already call; bake reads .a.
function F32(){this.a=new Float32Array(4096);this.length=0;}
F32.prototype.push=function(){const n=arguments.length;let a=this.a;if(this.length+n>a.length){const b=new Float32Array(Math.max(a.length*2,this.length+n));b.set(a);this.a=a=b;}
 for(let i=0;i<n;i++)a[this.length++]=arguments[i];return this.length;};
// sedesert's Store, merged (sedesert-1): the same store under its name, with its n and data()
Object.defineProperty(F32.prototype,'n',{get:function(){return this.length;}});
F32.prototype.data=function(){return this.a.slice(0,this.length);};   // a copy: the store can be dropped after bake
BIO.F32=F32;BIO.Store=F32;
// x: the extra named vec4 attributes an item asked for (hyperjungle-1: aP0, aP1 for 35-core-anim)
const newItem=attrs=>{const it={m:new F32(),c:new F32(),n:new F32(),c2:new F32(),x:{},k:[],o:[],count:0};   /* o: the owning tree's id (BIO.owner; 0: none) */
 if(attrs)attrs.forEach(a=>{if(a!=='aN'&&a!=='aC2')it.x[a]=new F32();});return it;};
/* one id a BIO.owner (a tree's foot, a new [x, z] each tree): the crown's instances found again at bake (B2). From 2: 1 stays the
   plain "owned" a page may write itself (ancientsvalley's feral copies), which names no one tree */
let _oidN=1;const _oid=own=>own&&typeof own==='object'?own._oid||(own._oid=++_oidN):1;
BIO._newItem=newItem;   /* an empty store (34-core-impostor's capture empties a kit's stores after its scratch tree) */
// opt.cls, opt.kind, opt.tags (optional): the item's core/tags class, kind and extra tags, where the core's rule
// (BIO.tagItem, below) would guess wrong
// opt.indexed (default BIO.INDEX_ITEMS, true): weld the item's geometry (vertices whose every attribute is equal become one)
// and draw it by index. The same triangles in the same order, so the same pixels; a 6-triangle card runs its vertex shader for
// 12 vertices, not 18 (nhighlands' leaf and floor cards were vertex-bound on an integrated GPU: 2026-10-26). On by default since
// B4 (GRAPHICS-TERRAIN-PROPOSAL 12d, 2026-11-23: forty biome hosts already turned it on, ?index=0 off); false, or opt.indexed false, keeps the soup.
BIO.INDEX_ITEMS=true;
function weldGeo(g){const T=BIO.host.THREE,names=Object.keys(g.attributes),n=g.attributes.position.count,A=names.map(k=>g.attributes[k]),seen=new Map(),idx=new Uint32Array(n),keep=[];
 for(let i=0;i<n;i++){let key='';for(const a of A){const s=a.itemSize,o=i*s;for(let c=0;c<s;c++)key+=a.array[o+c]+',';}
  let j=seen.get(key);if(j==null){j=keep.length;seen.set(key,j);keep.push(i);}idx[i]=j;}
 if(keep.length===n)return g;
 const out=new T.BufferGeometry();A.forEach((a,q)=>{const s=a.itemSize,arr=new a.array.constructor(keep.length*s);keep.forEach((i,j)=>{for(let c=0;c<s;c++)arr[j*s+c]=a.array[i*s+c];});
  out.setAttribute(names[q],new T.BufferAttribute(arr,s,a.normalized));});
 out.setIndex(new T.BufferAttribute(keep.length>65535?idx:new Uint16Array(idx),1));return out;}
BIO.weldGeo=weldGeo;
// A LIBRARY CARD ON ITS GEOMETRY'S AXES (2026-10-27; the owner: "these imposters improperly split the cutout textures. this
// seems to keep happening": a frond strip draws its texture once a segment, so the Rift's library fern, a whole frond standing
// in its image, was drawn three or four times end to end down each frond and upside down, small ferns floating loose of any
// stem). A card geometry that holds its plant by one end says which edge of its uv that is (unflipped: v down the image),
// geo.userData.card = {base, once}: base 'top' (v 0: BIO.geo.frond, ribbon, hang, and the clump's tripod, whose quads show the
// image upside down), 'left', 'right', 'bottom'; once (frond, ribbon) the uv that spans the image once down the whole length
// instead of a copy a segment. A library slot that
// names the edge its plant attaches at in its image (materials.json "base", with "cell" the plant's tight box; both proposed by
// tools/textures/check_cells.py) gets the geometry's uv turned so the two edges meet, and spans once. No "base", or a geometry
// that declares nothing: the geometry is drawn as given, as before.
const CARD_EDGES=['left','top','right','bottom'];
BIO.cardTurn=function(geoBase,imgBase){const a=CARD_EDGES.indexOf(geoBase),b=CARD_EDGES.indexOf(imgBase);return a<0||b<0?0:(b-a+4)%4;};
// A CROWN'S SPRIGS HELD BY THEIR STEMS (2026-10-27, the owner: "the stem on the leaf card does not orient properly to the 3d
// stem model. Fix the axis and attachment point of each stem, attach it to the 3d stem, and orient leaves away by long axis").
// A slot's "stems" ([{cell, stem, tip, w}], up to three: the sprig's box in the sheet, its stem point and tip in the image, its
// half-widths either side of the stem-tip line, back how far the card reaches behind a stem set inside the sprig (a rosette's
// centre), all image fractions with v down; tools/textures/check_cells.py measures them)
// turns BIO.geo.clump's tripod of centred quads into three cards that each start at the clump's origin (the twig the kit
// puts it on) with their sprig's stem, run out and up (o.rise, .65 rad above level, round the clump at the tripod's three
// azimuths) along the sprig's own long axis, and are cut to the sprig's box (its oriented box clipped to its cell, so no
// neighbour of the sheet shows): 2 to 6 triangles a card. The texture is the whole sheet (no texture cell). The geometry is
// BIO.geo.stemClump (30-core-foliage.js).
function cardFit(raw,mat,indexed){const cb=raw.userData&&raw.userData.card,lc=mat&&mat.userData&&mat.userData.libCard;
 if(cb&&cb.kind==='clump'&&lc&&lc.stems&&lc.stems.length){const g=BIO.geo.stemClump(lc.stems,{rise:lc.rise});return {geo:indexed?weldGeo(g):g,fit:true};}
 let g=raw;if(cb&&lc&&lc.base){g=raw.clone();const U=g.attributes.uv,A=U.array,k=BIO.cardTurn(cb.base,lc.base);
  if(cb.once&&cb.once.length===A.length)A.set(cb.once);
  for(let i=0;i<A.length;i+=2){let u=A[i],v=A[i+1];for(let r=0;r<k;r++){const t=u;u=1-v;v=t;}A[i]=u;A[i+1]=v;}   /* a quarter turn: left -> top -> right -> bottom */
  U.needsUpdate=true;}
 return {geo:indexed?weldGeo(g):g,fit:g!==raw};}
// THE INSTANCE CAP (CORE-IMPROVEMENTS 3c, 2026-10-27): an item put more than BIO.CAP times (250k, counted across bakes) is a
// pass planned by density and never counted (Korona's 918,541 cobra lilies from an undefined bias). The first put over it
// says so once, naming the item, the pass (BIO.cur) and the way out, and the item still draws, so a page's look never
// changes: a console warning by default (nhighlands' needles, 632k, and fronds, 595k, are over it, and a page waits for its
// own turn), BIO.err with BIO.CAP_ERR (verify's console check then fails), a throw with BIO.CAP_THROW (or BIO.init({capThrow:
// true}); a session writing a new pass sets it). An item
// that means to be that many says so: BIO.def(name, geo, mat, {cap: N or Infinity, capWhy: 'why'}); a cap with no capWhy is
// reported too. BIO.capReport() -> [{kit, item, count, cap, pass, why}], every item over its cap (verify reads it).
BIO.CAP=250000;BIO.CAP_THROW=false;BIO.CAP_ERR=false;BIO._capOver=[];
BIO.capReport=function(){return BIO._capOver.map(e=>Object.assign({},e,{count:e.def.nPut,def:undefined}));};
function capHit(name,def){const cap=def.cap!=null?def.cap:BIO.CAP;def.capHit=true;
 const e={kit:BIO.kitName||'',item:name,count:def.nPut,cap,pass:BIO.cur||null,why:def.capWhy||null,def};BIO._capOver.push(e);
 const msg='BIO.put: '+name+(e.kit?' (kit '+e.kit+')':'')+' passed its instance cap of '+cap+' in pass '+(e.pass||'?')+
  ': count the pass, coarsen its cell, or BIO.def(..., {cap, capWhy}) if it is meant';
 if(BIO.CAP_THROW)throw new Error(msg);if(BIO.CAP_ERR)BIO.err(msg);else console.warn(msg);}
// THE CARD GUARD (2026-10-27, the owner: "this seems to keep happening"): BIO.def refuses, through BIO.err (the error panel,
// so every verify fails), a library card drawn in a way that cannot be right: a sheet of plants with no cell, no stems and no
// cut by BIO.geo.cells or "sheet": "geometry" (every card shows the whole grid); a library plant on a frond, ribbon or hang
// with no "base" (drawn once a segment, or sideways: the floating fronds); a crown of sprigs (a sheet, or a plant standing on
// its base) on the clump with neither "stems" nor "base" (centred on the twig, the image upside down). It reads what the pack
// says of the image (plants, anchor: tools/textures/pack.py from check_cells.py); a pack written before that says nothing and
// is never refused. Each slot is reported once. BIO.cardFaults lists them.
BIO.cardFaults=[];BIO.cardMute=[];const _cardSeen=new Set();
// a geometry whose uv spans less than nine tenths of the image either way is cut by the kit's own code (a cellUV, a bamboo spray)
function uvCut(raw){const ud=raw.userData||(raw.userData={});if(ud._uvCut!=null)return ud._uvCut;const U=raw.attributes&&raw.attributes.uv;let r=false;
 if(U){let u0=1e9,u1=-1e9,v0=1e9,v1=-1e9;for(let i=0;i<U.count;i++){const u=U.getX(i),v=U.getY(i);if(u<u0)u0=u;if(u>u1)u1=u;if(v<v0)v0=v;if(v>v1)v1=v;}r=u1-u0<.9||v1-v0<.9;}
 return ud._uvCut=r;}
// ONE PLANT CUT AS A SHEET (2026-11-15, the owner: ehighlands' beech "badly cut out"): the reverse of the whole sheet, a one-plant card
// (plants 1) cut into a sheet's cells by BIO.geo.cells or "sheet": "geometry", so every card shows a ninth of the plant with straight edges.
function cardWhy(raw,lc){if(!lc||!lc.lib||lc.plants==null)return null;
 const cells=!!(raw.userData&&raw.userData.cells)||lc.sheet==='geometry';
 const cb=raw.userData&&raw.userData.card,cut=cells||uvCut(raw),many=lc.plants>1;
 if(lc.plants===1&&cells&&!lc.cell&&!lc.stems)return 'is ONE plant (plants 1) cut into a sheet\'s cells (BIO.geo.cells or "sheet": "geometry"): every card shows a fragment of it with straight edges; draw it whole';
 if(many&&!lc.cell&&!lc.stems&&!cut)return 'draws its whole sheet of '+lc.plants+' plants on every card: give it a "cell" (or "stems" on a crown)';
 if(cb&&cb.kind!=='clump'&&cb.base&&!lc.base)return 'is a library plant on a '+(cb.once?'frond or ribbon (the texture once a segment)':'hanging card')+' with no "base": it floats or lies sideways';
 if(cb&&cb.kind==='clump'&&!cut&&!lc.stems&&!lc.base&&(many||lc.anchor==='bottom'))return 'is a crown on the clump with no "stems": its sprigs sit centred on the twig, the image upside down';
 return null;}
BIO._cardWhy=cardWhy;
function cardCheck(name,raw,mat){const lc=mat&&mat.userData&&mat.userData.libCard,why=cardWhy(raw,lc);if(!why)return;
 const k=(lc.slot||'')+'|'+name;if(_cardSeen.has(k))return;_cardSeen.add(k);
 BIO.cardFaults.push({slot:lc.slot,lib:lc.lib,item:name,why});
 BIO.err('card '+lc.slot+' ('+lc.lib+') on item '+name+' '+why+' (python3 tools/textures/check_cells.py <build>)');}
BIO.def=function(name,geo,mat,opt){opt=opt||{};
 if(BIO.defs[name])BIO.err('BIO.def: '+name+' defined twice');
 if(opt.cap!=null&&!opt.capWhy)BIO.err('BIO.def: '+name+' sets cap '+opt.cap+' with no capWhy');
 const cb=geo.userData&&geo.userData.card,g0=geo.index?geo.toNonIndexed():geo,tris=g0.attributes.position.count/3,ix=opt.indexed==null?BIO.INDEX_ITEMS:opt.indexed;
 if(cb)g0.userData.card=cb;if(geo.userData&&geo.userData.cells)g0.userData.cells=true;const F=cardFit(g0,mat,ix);cardCheck(name,g0,mat);
 BIO.defs[name]={geo:F.geo,raw:g0,fit:F.fit,indexed:ix,free:!!opt.free,onLeaf:!!opt.onLeaf,mat,tris,attrs:opt.attrs||null,label:opt.label||name,cls:opt.cls||null,kind:opt.kind||null,tags:opt.tags||null,
  cap:opt.cap==null?null:opt.cap,capWhy:opt.capWhy||null,cliff:!!opt.cliff,dark:opt.dark||null,nPut:0};   /* cliff: the item grows on faces (BIO.cliffCheck, 40-core-place.js); dark: BIO.sootItems */
 BIO.items[name]=newItem(opt.attrs);BIO.order.push(name);};
const _bm=new (function(){return {}})();   // scratch holder, filled after THREE binds
BIO._scratch=function(){const T=BIO.host.THREE;if(!_bm.m){_bm.m=new T.Matrix4();_bm.q=new T.Quaternion();_bm.e=new T.Euler();_bm.p=new T.Vector3();_bm.s=new T.Vector3();_bm.c=new T.Color();_bm.up=new T.Vector3(0,1,0);_bm.v=new T.Vector3();}return _bm;};
// rotation helpers: qEuler(rx,ry,rz) or qFacing([nx,ny,nz]) (local +z toward n)
function qEuler(rx,ry,rz){const S=BIO._scratch();S.e.set(rx||0,ry||0,rz||0,'YXZ');return new BIO.host.THREE.Quaternion().setFromEuler(S.e);}
function qFacing(n){const T=BIO.host.THREE,v=new T.Vector3(n[0],n[1],n[2]).normalize();return new T.Quaternion().setFromUnitVectors(new T.Vector3(0,0,1),v);}
function qUp(n){const T=BIO.host.THREE,v=new T.Vector3(n[0],n[1],n[2]).normalize();return new T.Quaternion().setFromUnitVectors(new T.Vector3(0,1,0),v);}
// put(name, [x,y,z], quat|null, [sx,sy,sz]|s, colour(hex|Color|null), extra{n:[..], c2:hex, label})
// extra.label (2026-10-26, B5): this instance's own inspector label, where it differs from the item's (two plants that share
// a geometry and a material are one item, one draw call a chunk, and still named apart). Baked as userData.instLabels
// {names, idx: a label index per row}; BIO.instLabel(mesh, instanceId) reads it (core/host's inspector does).
BIO.put=function(name,pos,q,sc,col,extra){
 const it=BIO.items[name];if(!it){BIO.err('BIO.put: no item '+name);return;}
 if(!(isFinite(pos[0])&&isFinite(pos[1])&&isFinite(pos[2]))){BIO.err('BIO.put: NaN position for '+name);return;}
 const S=BIO._scratch();
 S.p.set(pos[0],pos[1],pos[2]);
 if(typeof sc==='number')S.s.set(sc,sc,sc);else S.s.set(sc[0],sc[1],sc[2]);
 S.m.compose(S.p,q||S.q.set(0,0,0,1),S.s);
 const e=S.m.elements;for(let i=0;i<16;i++)it.m.push(e[i]);
 if(col==null)it.c.push(1,1,1);
 else{if(col.isColor)S.c.copy(col);else S.c.set(col);S.c.convertSRGBToLinear();it.c.push(S.c.r,S.c.g,S.c.b);}
 const def=BIO.defs[name];
 if(def.attrs){
  if(def.attrs.indexOf('aN')>=0){const n=(extra&&extra.n)||[0,1,0];it.n.push(n[0],n[1],n[2]);}
  if(def.attrs.indexOf('aC2')>=0){const c2=extra&&extra.c2;if(c2==null)it.c2.push(S.c.r,S.c.g,S.c.b);else{if(c2.isColor)S.c.copy(c2);else S.c.set(c2);S.c.convertSRGBToLinear();it.c2.push(S.c.r,S.c.g,S.c.b);}}
  for(const a in it.x){const v=(extra&&extra[a])||[0,0,0,0];it.x[a].push(v[0]||0,v[1]||0,v[2]||0,v[3]||0);}}
 const lb=extra&&extra.label;if(lb!=null&&lb!==def.label||it.l){let li=0;   /* a per-instance label: the first one starts the table */
  if(lb!=null&&lb!==def.label){if(!def.labs)def.labs=[def.label];li=def.labs.indexOf(lb);if(li<0){li=def.labs.length;def.labs.push(lb);}}
  if(!it.l)it.l=new Array(it.count).fill(0);it.l.push(li);}
 it.k.push(BIO._lodKey(pos[0],pos[2]));it.o.push(BIO.owner?_oid(BIO.owner):0);it.count++;BIO.tally(def.tris,1,0);
 if(++def.nPut>(def.cap!=null?def.cap:BIO.CAP)&&!def.capHit)capHit(name,def);
 if(BIO.host.tags&&def.set==null)BIO._tagItem(name,def,BIO.kitName||'');};   /* core/tags: the item's set, at its first put (below) */
// a beam of instanced item `name` (a unit cylinder along y, centred) from a to b; extra as BIO.put's (a per-instance label)
BIO.beam=function(name,a,b,r0,r1,col,extra){const T=BIO.host.THREE,S=BIO._scratch();
 const dx=b[0]-a[0],dy=b[1]-a[1],dz=b[2]-a[2],L=Math.hypot(dx,dy,dz);if(L<1e-4)return;
 S.v.set(dx/L,dy/L,dz/L);const q=new T.Quaternion().setFromUnitVectors(S.up,S.v);
 BIO.put(name,[(a[0]+b[0])/2,(a[1]+b[1])/2,(a[2]+b[2])/2],q,[r0*2,L,(r1==null?r0:r1)*2],col,extra);
 if(BIO.segs)BIO.segs.push({a:[a[0],a[1],a[2]],b:[b[0],b[1],b[2]],r0,r1:r1==null?r0:r1,end:true});};
// A TREE'S STRUCTURE, AND A CROWN HELD BY IT (2026-11-01; CORE-IMPROVEMENTS item 1, the attachment audit's floating cards: a
// crown drawn at points in its volume starts in the air, whatever its stems say). All of it is opt-in: with no BIO.tree scope
// nothing is recorded and BIO.beam and BIO.tube draw as they did.
//   BIO.tree(x, z, fn, o) -> segs   one tree's scope. Sets BIO.owner to its foot (one LOD key for all its parts: BIO.guardChecks)
//         and, for what fn draws, records in segs every BIO.beam and every span of a BIO.tube as {a, b, r0, r1, end} ([x,y,z]
//         points; end: the last span of its tube, or a beam). Puts back owner, the log, and o's range, minRange and chunk (set
//         for the scope when given), also on a throw. fn(segs) gets the log as it grows.
//   BIO.twigEnds(segs, o) -> segs   the spans that end in the air: end set, and nothing else starting where they stop. o.rMax:
//         only those at most that thick at the tip.
//   BIO.snapSeg(segs, p, o) -> {p, t, seg, d}   the nearest point of any span to p ([x,y,z]; o.t0, 0: not nearer the span's root
//         than that). A pass that keeps its own loop, colours and sizes moves each card onto its twig with this. null if no spans.
//   BIO.holdTo(c, p, reach) -> [x,y,z]   p brought toward c until at most reach from it, on its own line (in reach: p as it is). A card
//         whose boughs a far tier drops is held to what is drawn: no new triangles, and a pass's own draws stay as they are.
//   BIO.clumpOn(item, segs, o) -> count   a crown on twig ends: o.n cards (or o.per a span), going round the twigEnds (o.all: every
//         span) so every twig has its share, each with its origin on the span at t in o.t0 (.6) to o.t1 (1). Draws from KRAND (o.seed,
//         default from BIO.owner, and o.salt) and never from the page's stream. o: size (a number or [min, max]), flat (y scale,
//         1), rMax, tilt (.3 rad, the upright card's jitter), leaf (BIO.leafOn's options: the card held by its stem along the
//         twig, with 31b-core-leafset.js on the page), col (hex, or (r, i) -> hex), extra ((r, i) -> BIO.put's extra), accept ((p, r)
//         -> false to skip). r: {p, seg, t, size}.
BIO.segs=null;
BIO.tree=function(x,z,fn,o){o=o||{};const S={owner:BIO.owner,segs:BIO.segs,range:BIO.range,minRange:BIO.minRange,chunk:BIO.chunk},L=[];
 BIO.owner=[x,z];BIO.segs=L;if(o.range!==undefined)BIO.range=o.range;if(o.minRange!==undefined)BIO.minRange=o.minRange;if(o.chunk!==undefined)BIO.chunk=o.chunk;
 try{fn(L);}finally{BIO.owner=S.owner;BIO.segs=S.segs;BIO.range=S.range;BIO.minRange=S.minRange;BIO.chunk=S.chunk;}
 return L;};
BIO.twigEnds=function(segs,o){o=o||{};const key=p=>Math.round(p[0]*100)+','+Math.round(p[1]*100)+','+Math.round(p[2]*100),st=new Set();
 for(const s of segs)st.add(key(s.a));
 return segs.filter(s=>s.end&&!st.has(key(s.b))&&(o.rMax==null||s.r1<=o.rMax));};
BIO.snapSeg=function(segs,p,o){o=o||{};const t0=o.t0==null?0:+o.t0;let best=null,bd=1e18;
 for(const s of segs){const a=s.a,b=s.b,dx=b[0]-a[0],dy=b[1]-a[1],dz=b[2]-a[2],L2=dx*dx+dy*dy+dz*dz;
  let t=L2>0?((p[0]-a[0])*dx+(p[1]-a[1])*dy+(p[2]-a[2])*dz)/L2:0;t=t<t0?t0:t>1?1:t;
  const x=a[0]+dx*t,y=a[1]+dy*t,z=a[2]+dz*t,d=(x-p[0])*(x-p[0])+(y-p[1])*(y-p[1])+(z-p[2])*(z-p[2]);
  if(d<bd){bd=d;best={p:[x,y,z],t,seg:s,d:0};}}
 if(best)best.d=Math.sqrt(bd);return best;};
BIO.holdTo=function(c,p,reach){const dx=p[0]-c[0],dy=p[1]-c[1],dz=p[2]-c[2],L=Math.hypot(dx,dy,dz),k=L>reach?reach/L:1;return[c[0]+dx*k,c[1]+dy*k,c[2]+dz*k];};
BIO.clumpOn=function(item,segs,o){o=o||{};const L=o.all?(o.rMax==null?segs:segs.filter(s=>s.r1<=o.rMax)):BIO.twigEnds(segs,o);if(!L.length)return 0;
 const own=BIO.owner,seed=o.seed!=null?o.seed:own?KRAND.hash(Math.round(own[0]*10),Math.round(own[1]*10)):1,salt=o.salt|0,H=(i,k)=>KRAND.unit(KRAND.hash(seed>>>0,i,salt+k));
 const n=o.n!=null?o.n|0:(o.per==null?1:o.per)*L.length,t0=o.t0==null?.6:+o.t0,t1=o.t1==null?1:+o.t1,sz=o.size==null?1:o.size,fl=o.flat==null?1:+o.flat,tilt=o.tilt==null?.3:+o.tilt;
 let c=0;for(let i=0;i<n;i++){const seg=L[i%L.length],t=t0+(t1-t0)*H(i,1),a=seg.a,b=seg.b,p=[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t];
  const size=Array.isArray(sz)?sz[0]+(sz[1]-sz[0])*H(i,2):sz,r={p,seg,t,size};if(o.accept&&o.accept(p,r)===false)continue;
  const q=o.leaf?BIO.leafQ(BIO.leafOn(seg,t,Object.assign({seed,salt,i},o.leaf))):qEuler((H(i,3)*2-1)*tilt,H(i,4)*TAU,(H(i,5)*2-1)*tilt);
  BIO.put(item,p,q,[size,size*fl,size],typeof o.col==='function'?o.col(r,i):o.col,o.extra?o.extra(r,i):undefined);c++;}
 return c;};

// ---------------------------------------------------------------- merged buckets
BIO.C2_BUCKETS=true;   /* B3: a bucket made with opt.c2 stores BIO.c2 (a builder's current second colour; none: 0,0,0) per vertex, baked as aC2 */
BIO.c2=null;function _c2now(){if(BIO.c2==null)return[0,0,0];const S=BIO._scratch();if(BIO.c2.isColor)S.c.copy(BIO.c2);else S.c.set(BIO.c2);S.c.convertSRGBToLinear();return[S.c.r,S.c.g,S.c.b];}
/* THE EXPORT FORM's wind fields (GODOT-LOOK-PLAN.md section 13, P4). Off unless a host calls BIO.setForm({wind:true})
   before the kits make their buckets: then every bucket stores three numbers a vertex, baked as aWind:
     x  stiffness 0..1: a tube's vertex by its ring's radius (WIND_STIFF_R metres and over is rigid: a trunk leans, a twig
        whips); a leaf, a card or any other surface 0, unless its builder set BIO.wind
     y  phase 0..1: one a branch (a hash of where the tube starts, core/rand), so a branch swings as one; a leaf's by the
        half-metre cell it sits in, so a spray flutters together
     z  spare
   BIO.wind = [stiffness, phase] overrides both for what a builder draws while it is set. */
BIO.FORM={wind:false};BIO.setForm=function(o){o=o||{};BIO.FORM.wind=!!o.wind;return BIO.FORM;};
/* a page opened with ?form=1 (or ?form=wind) builds in the form: for an export a game engine reads (as core/engine's does) */
if(typeof location!=='undefined'&&location&&/[?&]form=(1|[a-z,]*wind)/.test(location.search||''))BIO.setForm({wind:true});
BIO.wind=null;const WIND_STIFF_R=.22;
function _wdPhase(x,y,z){return KRAND.unit(KRAND.hash(0x77d1,Math.floor(x*2),Math.floor(y*2),Math.floor(z*2)));}
function _wd(K,p,stiff,phase){if(BIO.wind)K.wd.push(BIO.wind[0],BIO.wind[1],0);else K.wd.push(stiff,phase==null?_wdPhase(p[0],p[1],p[2]):phase,0);}
BIO.bucket=function(fam,mat,opt){opt=opt||{};
 if(!BIO.buckets[fam])BIO.buckets[fam]={mat,pos:new F32(),nor:new F32(),uv:new F32(),col:new F32(),c2:opt.c2?new F32():null,wd:BIO.FORM.wind?new F32():null,k:[],tris:0,label:opt.label||fam,dark:opt.dark||null,
  uvScale:(mat&&mat.userData&&mat.userData.libScale)||opt.uvScale||[3,3]};   /* a library map (BIO.libSwap) tiles at its own size */
 return BIO.buckets[fam];};
// THE MATERIAL LIBRARY (core/materials/PLAN.md). BIO.libSwap(kit, MAT) gives every material of a kit's table whose slot has a
// family in the page's pack (KMAT.pack(kit), from the kit's materials.json) the library map in place of its procedural one:
// a card with `cell` (materials.json) shows that cell of its sheet only. A slot is the table's key (MAT.rock -> 'rock'), an array entry its key and index (MAT.bark[2] -> 'bark2'), a nested
// table's entry its key and name (MAT.bk.smooth -> 'bk.smooth'). A card (the
// slot's old map a DataTexture, BIO.alphaTex) loads unflipped and mipmapped and keeps an alpha test; a tiled map records
// its tile size (userData.libScale) for BIO.bucket. The sets are grey detail maps normalised to the old map's measured
// brightness, so the species tints keep their tone. No pack (the open world): nothing changes. Returns {slot: lib}.
// THE CARD FRINGE (B4 = TODO T19, GRAPHICS-TERRAIN-PROPOSAL 12d, 2026-11-23). A library card's cut-out texels keep whatever
// colour the image had under them (black, mostly), and the mipmaps average it into the leaf's edge: far cards drew a dark rim.
// Every texel under alpha BIO.FRINGE_CUT (48) takes the sheet's mean opaque colour (the plain mean of the texels at or over it),
// its alpha kept, so a mip of an edge blends leaf with leaf. Once per sheet (KMAT caches one texture a sheet; the cells' clones
// share its image), when the image lands. The image becomes the filled ImageData (a canvas premultiplies, so it would lose the
// colour at alpha 0), keeping the image's src (BIO.export names a library map by it). BIO.FRINGE_CUT 0: off.
// BIO.fringeFill(rgba, cut) -> {filled, mean}: the fill itself, on a flat RGBA array (in place); plain data, node-testable.
BIO.FRINGE_CUT=48;
BIO.fringeFill=function(d,cut){cut=cut==null?BIO.FRINGE_CUT:cut;let r=0,g=0,b=0,n=0,f=0;
 for(let i=0;i<d.length;i+=4)if(d[i+3]>=cut){r+=d[i];g+=d[i+1];b+=d[i+2];n++;}
 if(!n||!cut)return{filled:0,mean:null};const R=Math.round(r/n),G=Math.round(g/n),B=Math.round(b/n);
 for(let i=0;i<d.length;i+=4)if(d[i+3]<cut){d[i]=R;d[i+1]=G;d[i+2]=B;f++;}
 return{filled:f,mean:[R,G,B]};};
const _fringeOf=typeof WeakMap!=='undefined'?new WeakMap():null;
BIO._fringeImage=function(img){if(!img||img.data||!BIO.FRINGE_CUT)return img;   /* ImageData or a DataTexture's: already data */
 if(_fringeOf&&_fringeOf.has(img))return _fringeOf.get(img);let out=img;
 try{const w=img.naturalWidth||img.width,h=img.naturalHeight||img.height;
  if(w>0&&h>0&&typeof document!=='undefined'){const cv=document.createElement('canvas');cv.width=w;cv.height=h;
   const cx=cv.getContext('2d',{willReadFrequently:true});cx.drawImage(img,0,0);const id=cx.getImageData(0,0,w,h);
   if(BIO.fringeFill(id.data).filled){if(img.src)id.src=img.src;out=id;}}}
 catch(e){out=img;}   /* a canvas the image taints: the card as it was */
 if(_fringeOf)_fringeOf.set(img,out);return out;};
BIO._fringe=function(t){if(!t||t._fringe)return;t._fringe=true;
 const fill=()=>{const im=BIO._fringeImage(t.image);if(im!==t.image){t.image=im;t.needsUpdate=true;}};
 if(t.image)fill();else (t._onImage=t._onImage||[]).unshift(fill);};   /* first, so a cell's clone takes the filled image */
BIO.libSwap=function(kit,MAT){const out={};
 if(typeof KMAT==='undefined'||KMAT.mode!=='lib'||!KMAT.packed||!MAT)return out;const T=BIO.host.THREE;
 const one=(m,slot)=>{if(!m||!m.isMaterial)return;const L=KMAT.packed(kit,slot);if(!L)return;
  const card=!!(m.map&&m.map.isDataTexture);let t=KMAT.textures(L,{aniso:card?4:8,flipY:card?false:undefined}).map;
  /* KMAT caches one texture per sheet: a slot cut to a cell takes its own clone, or every slot of the sheet would draw the last
     one's cell (found by biomes/nwouterwall, 2026-10-26); the clone shares the image, given to it when the sheet decodes */
  if(card)BIO._fringe(t);   /* B4: the sheet's see-through texels take its mean opaque colour, before any clone takes the image */
  if(card&&L.cell){const src=t;t=src.clone();if(!src.image)(src._onImage=src._onImage||[]).push(()=>{t.image=src.image;t.needsUpdate=true;});}
  if(card){t.generateMipmaps=true;t.minFilter=T.LinearMipmapLinearFilter;t.magFilter=T.LinearFilter;if(!m.alphaTest)m.alphaTest=.4;
   if(L.cell){const c=L.cell;t.offset.set(c[0],c[1]);t.repeat.set(c[2]-c[0],c[3]-c[1]);}   /* one plant of a nine-plant sheet (unflipped: v runs down the sheet) */
   m.userData.libCard={slot,lib:L.lib,plants:L.plants==null?null:L.plants,anchor:L.anchor||null,cell:!!L.cell,sheet:L.sheet||null,
    base:L.base||null,stems:L.stems||null,rise:L.rise==null?null:L.rise};
   /* a pack that says nothing of the image (no "plants"): the card guard cannot judge the slot. tools/textures/pack.py has written plants
      since 2026-10-27, so it is a build's own pack writer dropping the fields (ehighlands' did, 2026-11-15: its cells, bases and stems never
      reached a page) or a pack.json from before. BIO.guardChecks reports these */
   if(L.plants==null&&BIO.cardMute.indexOf(slot)<0)BIO.cardMute.push(slot);}   /* what the image is and how the slot cuts it: the fit and the card guard read it */   /* the edge its plant attaches at: BIO.def turns a geometry that holds the plant by one end */
  else m.userData.libScale=L.scale;
  m.map=t;m.needsUpdate=true;out[slot]=L.lib;};
 for(const k in MAT){const v=MAT[k];if(Array.isArray(v))v.forEach((m,i)=>one(m,k+i));
  else if(v&&!v.isMaterial&&typeof v==='object')for(const kk in v)one(v[kk],k+'.'+kk);   /* MAT.bk.smooth -> 'bk.smooth' */
  else one(v,k);}
 /* an item defined before the swap takes its card's base now */
 for(const n in BIO.defs){const d=BIO.defs[n];if(d.raw&&!d.fit){const F=cardFit(d.raw,d.mat,d.indexed);if(F.fit){d.geo=F.geo;d.fit=true;}}
  if(d.raw)cardCheck(n,d.raw,d.mat);}
 return out;};
const _lc={r:1,g:1,b:1};
// COLOURS ARE sRGB IN, LINEAR OUT. r128 sends instance and vertex colours to
// the shader untouched, and the renderer encodes its output to sRGB, so a raw
// hex would render a stop too bright. Everything passed here is a designer's
// sRGB colour (hex, Color, or [r,g,b] already linear) and is converted once.
function _col3(c){const S=BIO._scratch();if(c==null)return[1,1,1];if(Array.isArray(c))return c;
 if(c.isColor)S.c.copy(c);else S.c.set(c);S.c.convertSRGBToLinear();return[S.c.r,S.c.g,S.c.b];}
// one triangle, flat normal unless `n` is given; a,b,c CCW from outside
BIO.tri=function(fam,a,b,c,col,n){const K=BIO.buckets[fam];if(!K){BIO.err('BIO.tri: no bucket '+fam);return;}
 let nx,ny,nz;if(n){nx=n[0];ny=n[1];nz=n[2];}else{const ux=b[0]-a[0],uy=b[1]-a[1],uz=b[2]-a[2],vx=c[0]-a[0],vy=c[1]-a[1],vz=c[2]-a[2];
  nx=uy*vz-uz*vy;ny=uz*vx-ux*vz;nz=ux*vy-uy*vx;const l=Math.hypot(nx,ny,nz)||1;nx/=l;ny/=l;nz/=l;}
 const cc=_col3(col),z2=K.c2?_c2now():null;
 const wph=K.wd?_wdPhase(a[0],a[1],a[2]):0;
 [a,b,c].forEach(p=>{K.pos.push(p[0],p[1],p[2]);K.nor.push(nx,ny,nz);K.uv.push(p[3]||0,p[4]||0);K.col.push(cc[0],cc[1],cc[2]);if(z2)K.c2.push(z2[0],z2[1],z2[2]);if(K.wd)_wd(K,p,0,wph);});
 K.k.push(BIO._lodKey(a[0],a[2]));K.tris++;BIO.tally(1,0,0);};
BIO.quad=function(fam,a,b,c,d,col){BIO.tri(fam,a,b,c,col);BIO.tri(fam,a,c,d,col);};
// TUBE along pts [{x,y,z,r,col?}], parallel-transport frames, constant texture
// repeat along the length (so a bole shows no shear bands where the radius
// changes). opt: seg, cap, rfn(i,ang,pt)->radius multiplier, vscale
BIO.tube=function(fam,pts,col,opt){opt=opt||{};const T=BIO.host.THREE,K=BIO.buckets[fam];if(!K){BIO.err('BIO.tube: no bucket '+fam);return 0;}
 const seg=opt.seg||8,sc=K.uvScale,n=pts.length;if(n<2)return 0;
 if(BIO.segs)for(let i=0;i<n-1;i++){const p=pts[i],q=pts[i+1];BIO.segs.push({a:[p.x,p.y,p.z],b:[q.x,q.y,q.z],r0:p.r,r1:q.r,end:i===n-2});}
 const Tn=[],N=[],Bn=[];
 for(let i=0;i<n;i++){const a=pts[Math.max(0,i-1)],b=pts[Math.min(n-1,i+1)];Tn.push(new T.Vector3(b.x-a.x,b.y-a.y,b.z-a.z).normalize());}
 const ref=Math.abs(Tn[0].y)>.9?new T.Vector3(1,0,0):new T.Vector3(0,1,0);
 N[0]=new T.Vector3().crossVectors(Tn[0],ref).normalize();Bn[0]=new T.Vector3().crossVectors(Tn[0],N[0]).normalize();
 for(let j=1;j<n;j++){const nn=N[j-1].clone().sub(Tn[j].clone().multiplyScalar(N[j-1].dot(Tn[j]))).normalize();N[j]=nn;Bn[j]=new T.Vector3().crossVectors(Tn[j],nn).normalize();}
 const rt=pts[Math.min(n-1,Math.floor(n*.3))].r||1;   // one u-repeat count for the whole tube
 const rings=[];let vAcc=0;
 for(let q=0;q<n;q++){if(q>0)vAcc+=Math.hypot(pts[q].x-pts[q-1].x,pts[q].y-pts[q-1].y,pts[q].z-pts[q-1].z);
  const ring=[];const urep=Math.max(1,Math.round(TAU*rt/sc[0]));
  for(let s=0;s<=seg;s++){const ang=s/seg*TAU,rad=pts[q].r*(opt.rfn?opt.rfn(q,ang,pts[q]):1);
   const cx=Math.cos(ang),sx=Math.sin(ang);const nx=N[q].x*cx+Bn[q].x*sx,ny=N[q].y*cx+Bn[q].y*sx,nz=N[q].z*cx+Bn[q].z*sx;
   ring.push({p:[pts[q].x+nx*rad,pts[q].y+ny*rad,pts[q].z+nz*rad],n:[nx,ny,nz],uv:[s/seg*urep,vAcc/(opt.vscale||sc[1])],st:Math.min(1,pts[q].r/WIND_STIFF_R)});}
  rings.push(ring);}
 const wph=K.wd?_wdPhase(pts[0].x,pts[0].y,pts[0].z):0;
 const z2=K.c2?_c2now():null,pv=(v,c)=>{K.pos.push(v.p[0],v.p[1],v.p[2]);K.nor.push(v.n[0],v.n[1],v.n[2]);K.uv.push(v.uv[0],v.uv[1]);K.col.push(c[0],c[1],c[2]);if(z2)K.c2.push(z2[0],z2[1],z2[2]);if(K.wd)_wd(K,v.p,v.st,wph);};
 const cc=_col3(col);let tris=0;
 for(let r2=0;r2<n-1;r2++){const c0=pts[r2].col!=null?_col3(pts[r2].col):cc,c1=pts[r2+1].col!=null?_col3(pts[r2+1].col):cc;
  for(let s2=0;s2<seg;s2++){const a0=rings[r2][s2],a1=rings[r2][s2+1],b0=rings[r2+1][s2],b1=rings[r2+1][s2+1];
   pv(a0,c0);pv(b1,c1);pv(b0,c1);pv(a0,c0);pv(a1,c0);pv(b1,c1);tris+=2;}}
 if(opt.cap){[[0,-1],[n-1,1]].forEach(e=>{const ri2=rings[e[0]],ctr=[pts[e[0]].x,pts[e[0]].y,pts[e[0]].z];
  for(let s3=0;s3<seg;s3++){if(e[1]>0)BIO.tri(fam,ctr,ri2[s3].p,ri2[s3+1].p,opt.capCol!=null?opt.capCol:col);else BIO.tri(fam,ctr,ri2[s3+1].p,ri2[s3].p,opt.capCol!=null?opt.capCol:col);}});}
 {const kk=BIO._lodKey(pts[0].x,pts[0].z);for(let i=0;i<tris;i++)K.k.push(kk);} K.tris+=tris;BIO.tally(tris,0,0);return tris;};
// LATHE from rings [{x,y,z,yy,col}], radius rad(ring,ang), ambient-occlusion aof(ring,ang);
// true surface normals so fluting and buttress fins shade.
// rep: the texture's repeats round the bole, a number, or a function of the ring (rep(ring) -> repeats, 2026-10-26: a bole
// whose sections change girth keeps its texel size), rounded to a whole number (at least 1) so the wrap stays seamless
BIO.lathe=function(fam,rings,seg,rep,vs,rad,aof){const K=BIO.buckets[fam];if(!K){BIO.err('BIO.lathe: no bucket '+fam);return 0;}
 const n=rings.length,P=[],repOf=typeof rep==='function'?(r=>Math.max(1,Math.round(rep(r)))):null;
 for(let i=0;i<n;i++){const row=[];for(let s=0;s<seg;s++){const a=s/seg*TAU,r=rad(rings[i],a);row.push([rings[i].x+Math.cos(a)*r,rings[i].y,rings[i].z+Math.sin(a)*r]);}P.push(row);}
 const V=[];
 for(let i=0;i<n;i++){const vr=[],lc=_col3(rings[i].col),rp=repOf?repOf(rings[i]):rep;
  for(let s=0;s<=seg;s++){const s0=s%seg,pa=P[i][(s0+1)%seg],pb=P[i][(s0+seg-1)%seg],pu=P[Math.min(n-1,i+1)][s0],pd=P[Math.max(0,i-1)][s0];
   const ax=pa[0]-pb[0],ay=pa[1]-pb[1],az=pa[2]-pb[2],ux=pu[0]-pd[0],uy=pu[1]-pd[1],uz=pu[2]-pd[2];
   let nx=uy*az-uz*ay,ny=uz*ax-ux*az,nz=ux*ay-uy*ax;const nl=Math.hypot(nx,ny,nz)||1;const ao=aof?aof(rings[i],s0/seg*TAU):1;
   vr.push({p:P[i][s0],n:[nx/nl,ny/nl,nz/nl],u:s/seg*rp,v:rings[i].yy/vs,c:[lc[0]*ao,lc[1]*ao,lc[2]*ao]});}
  V.push(vr);}
 const z2=K.c2?_c2now():null,pv=q=>{K.pos.push(q.p[0],q.p[1],q.p[2]);K.nor.push(q.n[0],q.n[1],q.n[2]);K.uv.push(q.u,q.v);K.col.push(q.c[0],q.c[1],q.c[2]);if(z2)K.c2.push(z2[0],z2[1],z2[2]);if(K.wd)_wd(K,q.p,1,0);};   /* a lathe is a bole: rigid */
 let tris=0;
 for(let i=0;i<n-1;i++)for(let s=0;s<seg;s++){const a0=V[i][s],a1=V[i][s+1],b0=V[i+1][s],b1=V[i+1][s+1];pv(a0);pv(b1);pv(a1);pv(a0);pv(b0);pv(b1);tris+=2;}
 {const kk=BIO._lodKey(rings[0].x,rings[0].z);for(let i=0;i<tris;i++)K.k.push(kk);} K.tris+=tris;BIO.tally(tris,0,0);return tris;};
// a parametric SURFACE fn(u,v)->[x,y,z] over nu x nv cells, smooth normals, uv scaled
BIO.surf=function(fam,fn,nu,nv,col,opt){opt=opt||{};const K=BIO.buckets[fam];if(!K){BIO.err('BIO.surf: no bucket '+fam);return 0;}
 const P=[];for(let i=0;i<=nu;i++){const row=[];for(let j=0;j<=nv;j++)row.push(fn(i/nu,j/nv));P.push(row);}
 const nrm=(i,j)=>{const a=P[Math.min(nu,i+1)][j],b=P[Math.max(0,i-1)][j],c=P[i][Math.min(nv,j+1)],d=P[i][Math.max(0,j-1)];
  const ux=a[0]-b[0],uy=a[1]-b[1],uz=a[2]-b[2],vx=c[0]-d[0],vy=c[1]-d[1],vz=c[2]-d[2];
  let nx=uy*vz-uz*vy,ny=uz*vx-ux*vz,nz=ux*vy-uy*vx;const l=Math.hypot(nx,ny,nz)||1;return[nx/l,ny/l,nz/l];};
 const cc=_col3(col),uS=opt.uS||1,vS=opt.vS||1,z2=K.c2?_c2now():null;let tris=0;
 const pv=(i,j)=>{const p=P[i][j],n=nrm(i,j);const c=opt.colFn?_col3(opt.colFn(i/nu,j/nv,p)):cc;
  K.pos.push(p[0],p[1],p[2]);K.nor.push(n[0],n[1],n[2]);K.uv.push(i/nu*uS,j/nv*vS);K.col.push(c[0],c[1],c[2]);if(z2)K.c2.push(z2[0],z2[1],z2[2]);if(K.wd)_wd(K,p,0,null);};
 for(let i=0;i<nu;i++)for(let j=0;j<nv;j++){if(opt.hole&&opt.hole((i+.5)/nu,(j+.5)/nv))continue;
  pv(i,j);pv(i+1,j+1);pv(i+1,j);pv(i,j);pv(i,j+1);pv(i+1,j+1);tris+=2;}
 {const kk=BIO._lodKey(P[0][0][0],P[0][0][2]);for(let i=0;i<tris;i++)K.k.push(kk);} K.tris+=tris;BIO.tally(tris,0,0);return tris;};

// ---------------------------------------------------------------- runtime LOD (xanadu-1, additive)
// A pass may set BIO.range (metres) while it builds: everything it puts is then
// keyed by the CHUNK of its owner (BIO.owner=[x,z], a tree's foot, or the
// instance's own position) and by that range, and bake() splits the item or the
// bucket into one mesh per key. BIO.lodTick(camera), called every frame by the
// host, shows a chunk's mesh only while the camera is within its range of the
// chunk (and past BIO.minRange, for the impostors that stand in beyond it) and
// the chunk is in the view. With BIO.range left null nothing changes: one mesh
// per item or bucket, always drawn, as before.
// BIO.LOD holds the runtime LOD's settings (chunk, scale) and, CALLED, returns the detail radii
// (sedesert-1's BIO.LOD(), the same as BIO.radii()): its fragments, and the worlds that vendored
// them (Shade), run unchanged.
// THE DRAW-CALL OPTIONS (2026-10-26, core changes B1/B2; each off by default, so a page that sets none bakes the same meshes):
//   BIO.LOD.merge   true: one mesh per chunk (and minRange) whatever the number of ranges in it. The instances (a bucket's
//                   triangles) are sorted by range, longest first, and lodTick draws the prefix whose range reaches the
//                   camera (im.count while it renders, a bucket's draw range): the same instances shown as with one mesh
//                   per range, in fewer calls. Each mesh's userData.lod gains `ranges` [[range, count]...].
//   BIO.LOD.minTris with merge: an item (or bucket) whose chunk meshes would average fewer triangles is keyed on a coarser
//                   grid (2, 4 or 8 chunks a side) so its few triangles take fewer calls; its box grows with it, so it is
//                   drawn a little further out. Stand-ins (minRange) keep their chunk: meant for small floor items, which
//                   have none (a coarsened hero overlaps its stand-in near the switch; it never leaves a hole).
//   BIO.chunk       a pass's own chunk size (metres; null: BIO.LOD.chunk), set like BIO.range: hero sub-chunks near
//                   the camera, or big chunks for a sparse layer. Its keys carry the size.
//   BIO.LOD.fade    a fraction (say .15): every chunk mesh dithers out over the last `fade` of its range, and a stand-in
//                   (minRange) dithers in over the same band, so a chunk cross-fades instead of popping. Applied at bake to
//                   the chunk meshes' materials (BIO.lodFade below) and to every baked mesh sharing them.
//   BIO.LOD.reach   (H6, 2026-10-26; unset: as before) metres an instanced item's drawing reaches above its instances'
//                   origins (a 480 m crown keyed at its foot): it raises the top of the chunk's box, so the LOD distance
//                   and the cull sphere see the crown. An item's own BIO.defs[name].reach (BIO.impostorItem's opt.reach) wins.
BIO.LOD=Object.assign(function(){return BIO.radii();},{chunk:1200,scale:1,merge:false,minTris:0,fade:0,cull:false});BIO.range=null;BIO.minRange=0;BIO.owner=null;BIO.chunk=null;BIO.lodMeshes=[];
BIO._lodKey=function(x,z){if(BIO.range==null)return null;const o=BIO.owner||[x,z],C=BIO.chunk==null?BIO.LOD.chunk:BIO.chunk;
 return Math.floor(o[0]/C)+','+Math.floor(o[1]/C)+'|'+BIO.range+'|'+(BIO.minRange||0)+(BIO.chunk==null?'':'|'+C);};
// a key's parts, {cx, cz, range, minRange, C} (C null: the page's BIO.LOD.chunk at bake); cached, a page has few keys
const _lodParsed=new Map();
function _lodParse(key){let p=_lodParsed.get(key);if(p)return p;const a=key.split('|'),c=a[0].split(',');
 p={cx:+c[0],cz:+c[1],range:+a[1],minRange:+a[2],C:a[3]==null?null:+a[3]};_lodParsed.set(key,p);return p;}
BIO._lodParse=_lodParse;
// the mesh group a key bakes into: the key itself (merge off), or its chunk and minRange (merge on), coarsened by f (a
// stand-in's key, minRange > 0, never is: it must switch on where its hero's chunk switches off)
function _lodGroup(key,f){if(!key||!BIO.LOD.merge)return key||'';const p=_lodParse(key),C=p.C==null?BIO.LOD.chunk:p.C;if(p.minRange>0)f=1;
 return Math.floor(p.cx/f)+','+Math.floor(p.cz/f)+'|'+p.minRange+'|'+C*f;}
// the coarsening factor for one item or bucket: its keys `ks` (one per instance or triangle), `w` triangles each. The first
// of 2, 4, 8 whose meshes average minTris; failing that the one with the fewest meshes, if it has fewer than 1
function _lodFactor(ks,w){const M=BIO.LOD.minTris;if(!BIO.LOD.merge||!(M>0))return 1;
 const count=f=>{const S=new Set();let n=0;for(const k of ks)if(k&&_lodParse(k).minRange===0){S.add(_lodGroup(k,f));n++;}return {g:S.size,n};};
 const c1=count(1);if(!c1.g||c1.n*w/c1.g>=M)return 1;let best=1,bg=c1.g;
 for(let f=2;f<=8;f*=2){const c=count(f);if(c.n*w/c.g>=M)return f;if(c.g<bg){bg=c.g;best=f;}}
 return best;}
// rows (instance or triangle indices) of one mesh group, sorted by range longest first (stable), with the bounds:
// {rows, ranges, ends (row counts), chunk, x0..z1, minRange}
function _lodSort(gkey,rows,keys){if(!BIO.LOD.merge||!gkey)return null;
 const R=new Map();for(const i of rows){const r=_lodParse(keys[i]).range;let L=R.get(r);if(!L){L=[];R.set(r,L);}L.push(i);}
 const ranges=[...R.keys()].sort((a,b)=>b-a),out=[],ends=[];for(const r of ranges){for(const i of R.get(r))out.push(i);ends.push(out.length);}
 const a=gkey.split('|'),c=a[0].split(','),C=+a[2],cx=+c[0],cz=+c[1];
 return {rows:out,ranges,ends,chunk:a[0],x0:cx*C,z0:cz*C,x1:(cx+1)*C,z1:(cz+1)*C,minRange:+a[1]};}
// e: the mesh's box and its ranges, longest first, with the instance (instanced) or index (bucket) count each ends at
function _lodEntry(mesh,key,y0,y1,g){const T=BIO.host.THREE;let e;
 if(g)e={mesh,x0:g.x0,z0:g.z0,x1:g.x1,z1:g.z1,y0,y1,range:g.ranges[0],minRange:g.minRange,ranges:g.ranges,ends:g.ends,tris:g.tris,vEnds:g.vEnds||null,chunk:g.chunk};
 else{const p=key.split('|'),c=p[0].split(','),C=p[3]==null?BIO.LOD.chunk:+p[3],cx=+c[0],cz=+c[1];
  e={mesh,x0:cx*C,z0:cz*C,x1:(cx+1)*C,z1:(cz+1)*C,y0,y1,range:+p[1],minRange:+p[2],ranges:null,chunk:p[0]};}
 const C=e.x1-e.x0;
 e.sphere=new T.Sphere(new T.Vector3((e.x0+e.x1)/2,(y0+y1)/2,(e.z0+e.z1)/2),Math.hypot(C*.5+60,C*.5+60,(y1-y0)/2+60));
 BIO.lodMeshes.push(e);mesh.userData.lodChunk=e.chunk;
 mesh.userData.lod={chunk:e.chunk,range:e.range,minRange:e.minRange};
 if(e.ranges){mesh.userData.lod.ranges=e.ranges.map((r,i)=>[r,e.ends[i]-(i?e.ends[i-1]:0)]);if(C!==BIO.LOD.chunk)mesh.userData.lod.size=C;
  if(e.ranges.length>1)_lodPrefix(mesh);}
 return e;}
// an instanced item's reach above its origins (BIO.LOD.reach; the item's own wins; unset: 0, the box as before)
function _lodReach(def){const r=def.reach!=null?def.reach:BIO.LOD.reach;return r==null?0:+r||0;}
// a mesh holding several ranges draws a prefix: an InstancedMesh its first _lodN instances while it renders (its count stays
// whole for everything that reads it: the export, core/tags, the probe), a bucket its draw range
function _lodPrefix(mesh){mesh.userData._lodN=null;if(!mesh.isInstancedMesh)return;
 const b0=mesh.onBeforeRender,a0=mesh.onAfterRender,rc=mesh.raycast;let full=0;
 mesh.onBeforeRender=function(){full=this.count;if(this.userData._lodN!=null)this.count=this.userData._lodN;return b0.apply(this,arguments);};
 mesh.onAfterRender=function(){this.count=full||this.count;return a0.apply(this,arguments);};
 mesh.raycast=function(){const n=this.count;if(this.userData._lodN!=null)this.count=this.userData._lodN;try{return rc.apply(this,arguments);}finally{this.count=n;}};}
let _frus=null,_pm=null;
BIO.lodTick=function(camera){const T=BIO.host.THREE;if(!_frus){_frus=new T.Frustum();_pm=new T.Matrix4();}
 _pm.multiplyMatrices(camera.projectionMatrix,camera.matrixWorldInverse);_frus.setFromProjectionMatrix(_pm);
 const P=camera.position,s=BIO.LOD.scale,F=_lodU.f.value=BIO.LOD.fade>0?Math.min(.9,BIO.LOD.fade):0;_lodU.s.value=s;let shown=0,tris=0;
 for(const e of BIO.lodMeshes){const dx=Math.max(e.x0-P.x,0,P.x-e.x1),dz=Math.max(e.z0-P.z,0,P.z-e.z1),dy=Math.max(e.y0-P.y,0,P.y-e.y1),d=Math.hypot(dx,dy,dz);
  const m0=e.minRange*s*(F&&e.fade?1-F:1);   /* a cross-faded stand-in shows from the start of the band */
  const v=d<e.range*s&&d>=m0&&_frus.intersectsSphere(e.sphere);
  if(v&&e.ranges&&e.ranges.length>1){let k=0;while(k<e.ranges.length&&d<e.ranges[k]*s)k++;   /* longest first: the first k reach */
   const m=e.mesh;if(m.isInstancedMesh)m.userData._lodN=e.ends[k-1];else m.geometry.setDrawRange(0,e.ends[k-1]);
   tris+=e.tris[k-1];}
  else if(v)tris+=e.mesh.userData.tris||0;
  e.mesh.visible=v;if(v)shown++;}
 BIO.lodShown={meshes:shown,of:BIO.lodMeshes.length,tris};return BIO.lodShown;};

// ---------------------------------------------------------------- the LOD cross-fade (B2, BIO.LOD.fade)
// BIO.lodFade(material) wraps a material's onBeforeCompile (after the page's own hook, as WATER.wetGround and ATMOS.snowOn
// do) with the dither below: the vertex shader measures the camera to the mesh's chunk box (the distance lodTick uses),
// finds the instance's range from its row (gl_InstanceID; a bucket's gl_VertexID) and passes how far it has faded; the
// fragment discards by an interleaved-gradient dither of the pixel. A hero discards where the dither is under its fade-out,
// a stand-in where it is over its fade-in: across the band the two fill complementary pixels. The mesh carries its box and
// ranges as three per-mesh vec4s (one instanced interleaved buffer: the export skips it). A mesh without them (aLodB.w >= 0,
// which a missing attribute reads) is drawn as before. BIO.LODFADE_GLSL holds the chunks for a material that wants them in
// its own shader instead. Returns whether the material takes the fade.
const _lodU={s:{value:1},f:{value:0}};BIO._lodU=_lodU;
BIO.LODFADE_GLSL={
 vertexDecl:['attribute vec4 aLodA;','attribute vec4 aLodB;','attribute vec4 aLodC;','uniform float uLodS;','uniform float uLodF;','varying vec2 vLodK;'].join('\n'),
 vertexMain:['vLodK = vec2(0.0, 1.0);','float _lcull = 0.0;',
  'if (uLodF > 0.0 && aLodB.w < 0.0) {',
  ' vec3 _lc = -vec3(dot(viewMatrix[0].xyz, viewMatrix[3].xyz), dot(viewMatrix[1].xyz, viewMatrix[3].xyz), dot(viewMatrix[2].xyz, viewMatrix[3].xyz));',   /* the eye from the view matrix: r128 uploads cameraPosition only to Phong, Toon, Standard, shader and env-mapped materials, so a Lambert leaf read (0,0,0) and every chunk 1.3 km from the origin faded out (nhighlands, 2026-10-26) */
  ' float _ldx = max(max(aLodA.x - _lc.x, 0.0), _lc.x - aLodA.z), _ldz = max(max(aLodA.y - _lc.z, 0.0), _lc.z - aLodA.w);',
  ' float _ldy = max(max(aLodB.x - _lc.y, 0.0), _lc.y - aLodB.y), _ld = length(vec3(_ldx, _ldy, _ldz));',
  '#if __VERSION__ >= 300',
  '#ifdef USE_INSTANCING',
  ' float _lid = float(gl_InstanceID);',
  '#else',
  ' float _lid = float(gl_VertexID);',
  '#endif',
  '#else',
  ' float _lid = 0.0;',
  '#endif',
  ' float _lr = (_lid < aLodC.x ? -aLodB.w : (_lid < aLodC.z ? aLodC.y : aLodC.w)) * uLodS, _lm = aLodB.z * uLodS;',
  /* a loose mesh (aLodB.z -1: BIO.LOD.cull) fades each instance by its own distance and drops it past its range */
  '#ifdef USE_INSTANCING',
  ' if (aLodB.z < -0.5) { _ld = length((modelMatrix * instanceMatrix * vec4(0.0, 0.0, 0.0, 1.0)).xyz - _lc); if (_ld > _lr) _lcull = 1.0; }',
  '#endif',
  ' vLodK.x = smoothstep(_lr * (1.0 - uLodF), _lr, _ld);',
  ' if (_lm > 0.0) vLodK.y = smoothstep(_lm * (1.0 - uLodF), _lm, _ld);',
  '}'].join('\n'),
 fragmentDecl:'varying vec2 vLodK;',
 fragmentMain:'{ float _lh = fract(52.9829189 * fract(dot(gl_FragCoord.xy, vec2(0.06711056, 0.00583715)))); if (_lh < vLodK.x || _lh >= vLodK.y) discard; }'};
const _MAIN=/void\s+main\s*\(\s*(void)?\s*\)\s*\{/;
function _lodInject(src,decl,body){const m=src.match(_MAIN);if(!m)return null;const i=m.index,j=i+m[0].length;return src.slice(0,i)+decl+'\n'+src.slice(i,j)+'\n'+body+'\n'+src.slice(j);}
BIO._lodInject=_lodInject;
BIO.lodFade=function(m){if(!m||!m.isMaterial)return false;if(m.userData._lodFade)return true;
 if(m.isRawShaderMaterial||(m.isShaderMaterial&&m.glslVersion)||m.isPointsMaterial||m.isLineBasicMaterial||m.isSpriteMaterial)return false;
 const G=BIO.LODFADE_GLSL;if(typeof KHOOK==='undefined')throw new Error('core/biome: core/shader is not on this page (KHOOK): list core/shader/06-core-khook.js (khost.resolve adds it)');
 KHOOK.add(m,'lodfade',function(sh){
  const v=_lodInject(sh.vertexShader,G.vertexDecl,G.vertexMain),f=_lodInject(sh.fragmentShader,G.fragmentDecl,G.fragmentMain);
  if(v&&f){sh.vertexShader=KHOOK.rep(v,'#include <fog_vertex>','#include <fog_vertex>\nif (_lcull > 0.5) gl_Position = vec4(0.0, 0.0, 2.0, 1.0);','lodfade','vertex');sh.fragmentShader=f;sh.uniforms.uLodS=_lodU.s;sh.uniforms.uLodF=_lodU.f;}});   /* the culled instance's vertices meet off the clip volume: never rasterized */
 m.userData._lodFade=true;return true;};
// the per-mesh vec4s: aLodA box x0 z0 x1 z1; aLodB y0 y1 minRange -range0; aLodC end0 range1 end1 range2 (ends in rows:
// instances, or a bucket's vertices). e null: a mesh sharing a faded material that is not chunked (aLodB.w 1: drawn as before)
function _lodAttrs(mesh,e,vEnds){const T=BIO.host.THREE,a=new Float32Array(12),big=1e9;
 if(e){const R=e.ranges||[e.range],E=vEnds||e.ends||[big],r=i=>Math.min(R[Math.min(i,R.length-1)],big);
  a.set([e.x0,e.z0,e.x1,e.z1, e.y0,e.y1,e.loose&&!(e.minRange>0)?-1:e.minRange,-r(0), R.length>1?E[0]:big,r(1),R.length>2?E[1]:big,r(2)]);}
 else a.set([0,0,0,0, 0,0,0,1, 0,0,0,0]);
 const buf=new T.InstancedInterleavedBuffer(a,12,Math.max(1,mesh.isInstancedMesh?mesh.count:1)),g=mesh.geometry;
 g.setAttribute('aLodA',new T.InterleavedBufferAttribute(buf,4,0));g.setAttribute('aLodB',new T.InterleavedBufferAttribute(buf,4,4));g.setAttribute('aLodC',new T.InterleavedBufferAttribute(buf,4,8));}
// at bake, with BIO.LOD.fade: every new chunk mesh's material is wrapped (a mesh with over three ranges, or too many attribute
// slots for three more, keeps its hard switch), and every baked mesh sharing a wrapped material gets the attributes
function _lodFadeBake(){if(!(BIO.LOD.fade>0))return;
 for(const e of BIO.lodMeshes){if(e.fade!=null)continue;const m=e.mesh,M=m.material;
  const slots=Object.values(m.geometry.attributes).reduce((s,a)=>s+Math.ceil(a.itemSize/4),0)+(m.isInstancedMesh?5:0);
  e.fade=!Array.isArray(M)&&slots+3<=16&&(!e.ranges||e.ranges.length<=3)&&BIO.lodFade(M);if(e.fade)_lodAttrs(m,e,e.vEnds);}
 for(const m of BIO.baked)if(m.material&&m.material.userData&&m.material.userData._lodFade&&m.geometry&&!m.geometry.attributes.aLodA)_lodAttrs(m,null);}
BIO._lodFadeBake=_lodFadeBake;

// ---------------------------------------------------------------- indexed buckets
// The builders write every triangle's three vertices out in full, so a tube or a surface stores each of its
// grid points up to six times: bark alone was 550 of SW Lowlands' 685 MB of geometry. Bake keeps one copy of each
// distinct vertex (all eleven floats equal after the float32 rounding the GPU applies anyway) and draws by index:
// the same triangles in the same order, so the same pixels, in about a third of the memory.
function indexedGeo(T,P,N,U,C,C2,WD){const n=P.length/3,W0=C2?14:11,W=W0+(WD?3:0),f=new Float32Array(n*W),w=new Uint32Array(f.buffer);
 for(let i=0;i<n;i++){const o=i*W;f[o]=P[i*3];f[o+1]=P[i*3+1];f[o+2]=P[i*3+2];f[o+3]=N[i*3];f[o+4]=N[i*3+1];f[o+5]=N[i*3+2];
  f[o+6]=U[i*2];f[o+7]=U[i*2+1];f[o+8]=C[i*3];f[o+9]=C[i*3+1];f[o+10]=C[i*3+2];if(C2){f[o+11]=C2[i*3];f[o+12]=C2[i*3+1];f[o+13]=C2[i*3+2];}
  if(WD){f[o+W0]=WD[i*3];f[o+W0+1]=WD[i*3+1];f[o+W0+2]=WD[i*3+2];}}
 let cap=1024;while(cap<n*2)cap*=2;const tab=new Int32Array(cap).fill(-1),idx=new Uint32Array(n);let m=0;
 for(let i=0;i<n;i++){const o=i*W;let h=0x811C9DC5;for(let k=0;k<6;k++)h=Math.imul(h^w[o+k],0x01000193);   // position and normal: enough to spread them; a match still compares all 11
  h^=h>>>16;h=Math.imul(h,0x85EBCA6B);h^=h>>>13;let s=h&(cap-1),j;
  while((j=tab[s])>=0){const q=j*W;let k=0;while(k<W&&w[q+k]===w[o+k])k++;if(k===W)break;s=(s+1)&(cap-1);}
  if(j<0){j=m++;if(j!==i)f.copyWithin(j*W,o,o+W);tab[s]=j;}
  idx[i]=j;}
 const pos=new Float32Array(m*3),nor=new Float32Array(m*3),uv=new Float32Array(m*2),col=new Float32Array(m*3),c2=C2?new Float32Array(m*3):null,wd=WD?new Float32Array(m*3):null;
 for(let j=0;j<m;j++){const o=j*W;pos[j*3]=f[o];pos[j*3+1]=f[o+1];pos[j*3+2]=f[o+2];nor[j*3]=f[o+3];nor[j*3+1]=f[o+4];nor[j*3+2]=f[o+5];
  uv[j*2]=f[o+6];uv[j*2+1]=f[o+7];col[j*3]=f[o+8];col[j*3+1]=f[o+9];col[j*3+2]=f[o+10];if(c2){c2[j*3]=f[o+11];c2[j*3+1]=f[o+12];c2[j*3+2]=f[o+13];}
  if(wd){wd[j*3]=f[o+W0];wd[j*3+1]=f[o+W0+1];wd[j*3+2]=f[o+W0+2];}}
 const g=new T.BufferGeometry();
 g.setAttribute('position',new T.BufferAttribute(pos,3));g.setAttribute('normal',new T.BufferAttribute(nor,3));
 g.setAttribute('uv',new T.BufferAttribute(uv,2));g.setAttribute('color',new T.BufferAttribute(col,3));if(c2)g.setAttribute('aC2',new T.BufferAttribute(c2,3));if(wd)g.setAttribute('aWind',new T.BufferAttribute(wd,3));
 g.setIndex(new T.BufferAttribute(m>65535?idx:Uint16Array.from(idx),1));return g;}
BIO.indexedGeo=indexedGeo;
// indexed geometries (indexedGeo's) one after another in one: vertices appended, indices offset
function concatGeo(T,gs){let nv=0,ni=0;for(const g of gs){nv+=g.attributes.position.count;ni+=g.index.count;}
 const A={position:new Float32Array(nv*3),normal:new Float32Array(nv*3),uv:new Float32Array(nv*2),color:new Float32Array(nv*3)};if(gs.length&&gs[0].attributes.aC2)A.aC2=new Float32Array(nv*3);if(gs.length&&gs[0].attributes.aWind)A.aWind=new Float32Array(nv*3);const I=nv>65535?new Uint32Array(ni):new Uint16Array(ni);
 let v=0,i=0;for(const g of gs){for(const k in A)A[k].set(g.attributes[k].array,v*g.attributes[k].itemSize);const X=g.index.array;for(let q=0;q<X.length;q++)I[i+q]=X[q]+v;v+=g.attributes.position.count;i+=X.length;}
 const g=new T.BufferGeometry();for(const k in A)g.setAttribute(k,new T.BufferAttribute(A[k],k==='uv'?2:3));g.setIndex(new T.BufferAttribute(I,1));return g;}

// ---------------------------------------------------------------- bake
// PROBE POINTS (CORE-IMPROVEMENTS item 6, 2026-10-27): the probe samples a merged mesh at its box centre, so a tree, a log or a
// boulder registered as a volume and drawn into a bucket read empty, and kits added invisible discs and hand-made points.
// Every baked bucket mesh now carries userData.probePoints, a flat Float32Array [x, y, z ...] (world space: the mesh is
// unmoved), one point for each BIO.PROBE_CELL-metre cell its triangles' centroids fall in, and userData.probeDrawer
// ('BIO.bucket:kit|family') for the failure message; core/host's probe adds them (95-host-probe.js). Instanced items need
// none: the probe reads every instance. BIO.PROBE_CELL 0 turns it off. Nothing drawn changes.
BIO.PROBE_CELL=2;
function _probePts(P,n,c){const S=new Set(),out=[],O=65536;let last=-1;
 for(let t=0;t<n;t++){const o=t*9,x=(P[o]+P[o+3]+P[o+6])/3,y=(P[o+1]+P[o+4]+P[o+7])/3,z=(P[o+2]+P[o+5]+P[o+8])/3;
  const ix=Math.floor(x/c)+O,iy=Math.floor(y/c)+O,iz=Math.floor(z/c)+O;
  if(ix<0||iy<0||iz<0||ix>=2*O||iy>=2*O||iz>=2*O){out.push(x,y,z);continue;}   /* off the key's range (over 130 km out at 2 m): kept */
  const k=(ix*131072+iy)*131072+iz;if(k===last||S.has(k))continue;last=k;S.add(k);out.push(x,y,z);}
 return new Float32Array(out);}
BIO._probePts=_probePts;
// THE GROUND AS DRAWN (B5 = TODO T22, GRAPHICS-TERRAIN-PROPOSAL 12d, 2026-11-23; core/drawn, CORE-IMPROVEMENTS item 28). The
// in-page audits read the ground as defined (terrainH, the host's ground function) while the eye sees the triangles drawn between
// its vertices: a card 2 m over terrainH can float 3 m over a coarse cell. With core/drawn on the page and a ground registered
// (KDRAWN.add), they read KDRAWN.h, the drawn height, and the defined ground only off every source. No source: as before.
//   BIO.drawnOn() -> bool; BIO.drawnH(x, z, fb) -> y (fb: the fallback, default BIO.terrainH); BIO.drawnGround(g) -> g, or the
//   drawn ground over g (marked .drawn) when it is on. Read only by audits and the bake's base ramp (below), never by placement.
BIO.drawnOn=function(){return typeof KDRAWN!=='undefined'&&!!KDRAWN&&!!KDRAWN.sources&&KDRAWN.sources.length>0&&typeof KDRAWN.h==='function';};
BIO.drawnH=function(x,z,fb){if(BIO.drawnOn()){const y=KDRAWN.h(x,z);if(y!=null&&isFinite(y))return y;}return (fb||BIO.terrainH)(x,z);};
BIO.drawnGround=function(g){if(!BIO.drawnOn())return g;const f=g||BIO.terrainH,w=function(x,z){const y=KDRAWN.h(x,z);return y!=null&&isFinite(y)?y:f(x,z);};w.drawn=true;return w;};
// CROWN SELF-OCCLUSION AND BASE GROUNDING (B2: M4 + M5, GRAPHICS-TERRAIN-PROPOSAL 12d, 2026-11-23), baked into the colours, so
// Web and Godot (the glTF's instance and vertex colours) draw them with no shader tap.
//   THE CROWN: the leaf cards ('leaf' kind) a tree owns (BIO.owner, a BIO.tree scope or a host's own) are one crown. Each card's
//   instance colour is multiplied by lo .. 1 (BIO.CROWN_AO {lo .62, minN 4, minH 1 m}): 1 on the crown's outer shell or at its
//   top, lo low and inside. h its height in the crown's span (lowest card 0, highest 1), r its distance from the crown's axis
//   (the cards' mean) over the crown's widest: exposure 1 - (1 - h)(1 - r). A crown of under minN cards, or under minH tall, or
//   cards owned by no one tree (BIO.owner unset, or a page's own 1): untouched. BIO.CROWN_AO null: off.
//   THE BASE: a merged bucket of bark or rock (the 'bark', 'gloss', 'irid' and 'solid' kinds) darkens over its lowest metres
//   above the ground: each vertex's colour x lo .. 1 (BIO.BASE_AO {lo .72, h .35 m}), smoothly, by its height over the ground
//   (BIO.drawnH: the drawn ground when registered, else terrainH). A coarse grid (8 m cells, nine ground samples each, a
//   margin of their spread) skips the triangles well above it, so the ground is read only near it. BIO.BASE_AO null: off.
BIO.CROWN_AO={lo:.62,minN:4,minH:1};
BIO.BASE_AO={lo:.72,h:.35};
BIO.BASE_KINDS=['bark','gloss','irid','solid'];
function _crownAO(R){const C=BIO.CROWN_AO;if(!C)return 0;const G=new Map();
 for(const name of R.order){const it=R.items[name],def=R.defs[name];if(!it.count)continue;
  const u=def.mat&&def.mat.userData;if(!(u&&u.bio&&u.bio.kind==='leaf'))continue;const IM=it.m.a;
  for(let i=0;i<it.count;i++){const o=it.o[i];if(!(o>1))continue;let g=G.get(o);if(!g){g={n:0,sx:0,sz:0,y0:1e9,y1:-1e9,L:[]};G.set(o,g);}
   const y=IM[i*16+13];g.n++;g.sx+=IM[i*16+12];g.sz+=IM[i*16+14];if(y<g.y0)g.y0=y;if(y>g.y1)g.y1=y;g.L.push(it,i);}}
 let n=0;const lo=C.lo==null?.62:+C.lo,minN=C.minN==null?4:C.minN,minH=C.minH==null?1:+C.minH;
 for(const g of G.values()){if(g.n<minN||g.y1-g.y0<minH)continue;const cx=g.sx/g.n,cz=g.sz/g.n;let rm=0;
  for(let k=0;k<g.L.length;k+=2){const IM=g.L[k].m.a,i=g.L[k+1];rm=Math.max(rm,Math.hypot(IM[i*16+12]-cx,IM[i*16+14]-cz));}
  for(let k=0;k<g.L.length;k+=2){const it=g.L[k],i=g.L[k+1],IM=it.m.a,IC=it.c.a;
   const h=(IM[i*16+13]-g.y0)/(g.y1-g.y0),r=rm>1e-3?Math.hypot(IM[i*16+12]-cx,IM[i*16+14]-cz)/rm:0,e=1-(1-h)*(1-r),a=lo+(1-lo)*e;
   IC[i*3]*=a;IC[i*3+1]*=a;IC[i*3+2]*=a;n++;}}
 return n;}
BIO._crownAO=_crownAO;
function _baseGround(K){const C=BIO.BASE_AO,u=K.mat&&K.mat.userData,kind=u&&u.bio&&u.bio.kind||(u&&u.bioSolid?'solid':null);   /* a solidMat has no export kind: its flag */
 if(!C||BIO.BASE_KINDS.indexOf(kind)<0)return 0;const H=C.h==null?.35:+C.h,lo=C.lo==null?.72:+C.lo;if(!(H>0))return 0;
 const P=K.pos.a,Cc=K.col.a,nt=K.pos.length/9,CELL=8,cache=new Map();
 const top=(x,z)=>{const cx=Math.floor(x/CELL),cz=Math.floor(z/CELL),k=cx*2097152+cz;let v=cache.get(k);
  if(v===undefined){let mx=-1e9,mn=1e9;for(let a=0;a<=2;a++)for(let b=0;b<=2;b++){const y=BIO.drawnH((cx+a/2)*CELL,(cz+b/2)*CELL);if(y>mx)mx=y;if(y<mn)mn=y;}
   v=mx+Math.max(1.5,mx-mn);cache.set(k,v);}return v;};
 let n=0;for(let t=0;t<nt;t++){const o=t*9;let j=0;if(P[o+4]<P[o+1+j*3])j=1;if(P[o+7]<P[o+1+j*3])j=2;
  if(P[o+1+j*3]>top(P[o+j*3],P[o+2+j*3])+H)continue;   /* the triangle's lowest vertex well above its cell's ground */
  for(let v=0;v<3;v++){const q=o+v*3,up=P[q+1]-BIO.drawnH(P[q],P[q+2]);if(up>=H)continue;const s=up<=0?0:up/H,k=lo+(1-lo)*s*s*(3-2*s);
   Cc[q]*=k;Cc[q+1]*=k;Cc[q+2]*=k;n++;}}
 return n;}
BIO._baseGround=_baseGround;
// M4's grounding on instances (30-core-foliage.js BIO._groundHook): the instanced items of rock, rod or bark (a solid or bark
// material) rooted on the ground: of 32 sampled instances, half or more have their lowest point (the origin's height plus the
// geometry's lowest y along the instance's up axis) within .6 m of the drawn ground. Their materials take the hook; their
// instances get aGrY at bake (below). An item hung in a tree or set on a rock face is not rooted and stays as it was.
function _groundItems(){if(!BIO.GROUND_ITEMS||!BIO._groundHook)return 0;let n=0;
 for(const kn in BIO.kits){const R=BIO.kits[kn];for(const name of R.order){const it=R.items[name],def=R.defs[name];if(!it.count||!def.mat||def.grounded!=null)continue;
  const u=def.mat.userData||{},k=u.bio&&u.bio.kind;if(!(u.bioSolid||k==='bark')){def.grounded=false;continue;}
  const g=def.geo;if(!g.boundingBox)g.computeBoundingBox();const minY=g.boundingBox.min.y,IM=it.m.a,st=Math.max(1,Math.floor(it.count/32));let hit=0,tot=0;
  for(let i=0;i<it.count&&tot<32;i+=st){const o=i*16,bot=IM[o+13]+minY*IM[o+5];tot++;if(Math.abs(bot-BIO.drawnH(IM[o+12],IM[o+14]))<.6)hit++;}
  def.grounded=tot>0&&hit/tot>=.5;if(def.grounded){BIO._groundHook(def.mat);n++;}}}
 return n;}
BIO._groundItems=_groundItems;
// A CROWN SEATED ON ITS TWIG (2026-11-30, Stage 8's GPU verify: 71 biome pages failed "crowns held by their stems sit on their twigs").
// The audit's stem rule (2026-11-15: a clump drawn by BIO.geo.stemClump starts its sprigs' stems at its origin, so the origin must be
// within .15 m of a structure) met most kits at their first rebuild since: they put a crown's clumps in its volume, a share of the
// clump's size off the bole, or toward a bough's point by BIO.holdTo (size*.2+.3), the reach the audit allowed a stem card before
// (.25 x size + .5). Their stems hung in the air beside the wood (the geyser lodgepole's needles a metre off the bole). At bake, before
// the instances are copied out, every stem-held clump the audit judges (BIO.SEAT.minUp, 2 m, above the drawn ground, and not reaching
// it) whose origin is further than BIO.SEAT.tol (.15 m) from every structure in the stores (an instanced non-card item's long axis less
// its radius, as the audit reads it; a bucket's triangles; never the far blobs, impostors or other cards) but within BIO.SEAT.k (.25)
// x its size + BIO.SEAT.pad (.5) of one is moved onto that structure's nearest surface point, so its stems start on the wood. A tier is
// seated on its own tier's structure (the LOD key's minRange) when that is in reach, else on the nearest. Its rotation, size, colour and key are kept; no random numbers. A clump
// further than that from any wood stays where it is and the audit still fails it: the kit puts it wrong. BIO.SEAT = null: off.
// BIO.lastBake.seated counts the clumps moved. node core/biome/test-stem-seat.js
// An instance wider than BIO.SEAT.triR (2 m: a tree's whole bark grown once and instanced, nwbay's variants) is measured by its own
// triangles too, and outside its radius by those only (2026-12-01): its axis and radius cover the circle inscribed in its box, so a crown
// on a bough's tip past that circle was read as off its wood (and would have been pulled in onto that circle).
BIO.SEAT={tol:.15,k:.25,pad:.5,minUp:2,cell:8,triR:2};
const _triQ={x:0,y:0,z:0};
// the nearest point of the triangle a, b, c ({x,y,z}) to (x,y,z), into out (a scratch object by default; BIO.triDist's own walk)
BIO.triNearest=function(x,y,z,a,b,c,out){out=out||_triQ;const set=(qx,qy,qz)=>{out.x=qx;out.y=qy;out.z=qz;return out;};
 const abx=b.x-a.x,aby=b.y-a.y,abz=b.z-a.z,acx=c.x-a.x,acy=c.y-a.y,acz=c.z-a.z,apx=x-a.x,apy=y-a.y,apz=z-a.z;
 const d1=abx*apx+aby*apy+abz*apz,d2=acx*apx+acy*apy+acz*apz;if(d1<=0&&d2<=0)return set(a.x,a.y,a.z);
 const bpx=x-b.x,bpy=y-b.y,bpz=z-b.z,d3=abx*bpx+aby*bpy+abz*bpz,d4=acx*bpx+acy*bpy+acz*bpz;if(d3>=0&&d4<=d3)return set(b.x,b.y,b.z);
 const vc=d1*d4-d3*d2;if(vc<=0&&d1>=0&&d3<=0){const v=d1/((d1-d3)||1e-12);return set(a.x+abx*v,a.y+aby*v,a.z+abz*v);}
 const cpx=x-c.x,cpy=y-c.y,cpz=z-c.z,d5=abx*cpx+aby*cpy+abz*cpz,d6=acx*cpx+acy*cpy+acz*cpz;if(d6>=0&&d5<=d6)return set(c.x,c.y,c.z);
 const vb=d5*d2-d1*d6;if(vb<=0&&d2>=0&&d6<=0){const w=d2/((d2-d6)||1e-12);return set(a.x+acx*w,a.y+acy*w,a.z+acz*w);}
 const va=d3*d6-d5*d4;if(va<=0&&d4-d3>=0&&d5-d6>=0){const w=(d4-d3)/(((d4-d3)+(d5-d6))||1e-12);return set(b.x+(c.x-b.x)*w,b.y+(c.y-b.y)*w,b.z+(c.z-b.z)*w);}
 const dn=1/((va+vb+vc)||1e-12),v=vb*dn,w=vc*dn;return set(a.x+abx*v+acx*w,a.y+aby*v+acy*w,a.z+abz*v+acz*w);};
// every triangle of geometry g through the instance matrix E[o..o+15] (column-major, as Matrix4.elements and a store's m): fn(a, b, c)
// with world {x,y,z} scratch points (overwritten for the next triangle). The audit and the seat measure a wide instance (a tree's whole
// bark grown once and instanced: nwbay's variants) by these, past its axis and radius
const _iA={x:0,y:0,z:0},_iB={x:0,y:0,z:0},_iC={x:0,y:0,z:0};
BIO._instTris=function(g,E,o,fn){const pa=g&&g.attributes&&g.attributes.position;if(!pa)return;const ix=g.index,nt=Math.floor((ix?ix.count:pa.count)/3),V=[_iA,_iB,_iC];
 for(let t=0;t<nt;t++){for(let k=0;k<3;k++){const v=ix?ix.getX(t*3+k):t*3+k,x=pa.getX(v),y=pa.getY(v),z=pa.getZ(v),q=V[k];
   q.x=E[o]*x+E[o+4]*y+E[o+8]*z+E[o+12];q.y=E[o+1]*x+E[o+5]*y+E[o+9]*z+E[o+13];q.z=E[o+2]*x+E[o+6]*y+E[o+10]*z+E[o+14];}
  fn(_iA,_iB,_iC);}};
// is item def a crown held by its stems (the audit's "twig": BIO.geo.stemClump drawn for a library clump with stems)
BIO._stemHeld=function(df){const lc=df&&df.mat&&df.mat.userData&&df.mat.userData.libCard,cb=df&&df.raw&&df.raw.userData&&df.raw.userData.card;
 return !!(df&&df.fit&&!df.free&&lc&&lc.stems&&lc.stems.length&&cb&&cb.kind==='clump');};
function _seatStems(){const O=BIO.SEAT;if(!O||typeof KSPACE==='undefined')return 0;
 const TOL=O.tol==null?.15:+O.tol,KK=O.k==null?.25:+O.k,PAD=O.pad==null?.5:+O.pad,UP=O.minUp==null?2:+O.minUp,CELL=O.cell==null?8:+O.cell,TRR=O.triR==null?2:+O.triR;
 const mrOf=k=>k?_lodParse(k).minRange||0:0,kindOf=mat=>{const u=mat&&mat.userData;return u&&u.bio&&u.bio.kind;};
 const card=k=>k==='leaf'||k==='hang'||k==='far'||k==='impostor',smp=[];
 for(const kn in BIO.kits){const R=BIO.kits[kn];for(const name of R.order){const it=R.items[name],df=R.defs[name];if(!it.count||!BIO._stemHeld(df))continue;const IM=it.m.a;
  for(let i=0;i<it.count;i++){const o=i*16,x=IM[o+12],y=IM[o+13],z=IM[o+14],
   s=Math.max(Math.hypot(IM[o],IM[o+1],IM[o+2]),Math.hypot(IM[o+4],IM[o+5],IM[o+6]),Math.hypot(IM[o+8],IM[o+9],IM[o+10])),up=y-BIO.drawnH(x,z);
   if(!(up>=UP)||up<=.75*s+PAD)continue;   /* low, or reaching the ground: the audit lets it stand there */
   smp.push({x,y,z,reach:KK*s+PAD,mr:mrOf(it.k[i]),IM,o,best:1/0,q:[0,0,0],own:1/0,qo:[0,0,0]});}}}
 if(!smp.length)return 0;
 const cf=v=>Math.floor(v/CELL),key=(a,b)=>a*1048576+b,want=new Set(),SP=KSPACE.create({cell:CELL}),near=[],near2=[];
 for(const p of smp){SP.insert(p,p.x,p.z,p.reach);const r=Math.ceil(p.reach/CELL),cx=cf(p.x),cz=cf(p.z);for(let a=-r;a<=r;a++)for(let b=-r;b<=r;b++)want.add(key(cx+a,cz+b));}
 const wantIn=(x0,x1,z0,z1)=>{const a0=cf(x0),a1=cf(x1),b0=cf(z0),b1=cf(z1);if((a1-a0+1)*(b1-b0+1)>64)return true;
  for(let a=a0;a<=a1;a++)for(let b=b0;b<=b1;b++)if(want.has(key(a,b)))return true;return false;};
 const meet=(p,d,mr,qx,qy,qz)=>{if(d<p.best){p.best=d;p.q[0]=qx;p.q[1]=qy;p.q[2]=qz;}if(mr===p.mr&&d<p.own){p.own=d;p.qo[0]=qx;p.qo[1]=qy;p.qo[2]=qz;}};
 for(const kn in BIO.kits){const R=BIO.kits[kn];
  /* the instanced structure: each instance's long axis (its geometry's box centre, bottom to top), less its radius */
  for(const name of R.order){const it=R.items[name],df=R.defs[name];if(!it.count||!df||card(kindOf(df.mat)))continue;
   const g=df.geo;if(!g.boundingBox)g.computeBoundingBox();const bb=g.boundingBox,cx=(bb.min.x+bb.max.x)/2,cz=(bb.min.z+bb.max.z)/2,r0=Math.max(bb.max.x-bb.min.x,bb.max.z-bb.min.z)/2,
    rc0=Math.hypot(bb.max.x-bb.min.x,bb.max.z-bb.min.z)/2,IM=it.m.a;
   for(let i=0;i<it.count;i++){const o=i*16,tx=IM[o+12]+cx*IM[o]+cz*IM[o+8],ty=IM[o+13]+cx*IM[o+1]+cz*IM[o+9],tz=IM[o+14]+cx*IM[o+2]+cz*IM[o+10],
    ax=tx+bb.min.y*IM[o+4],ay=ty+bb.min.y*IM[o+5],az=tz+bb.min.y*IM[o+6],bx=tx+bb.max.y*IM[o+4],by=ty+bb.max.y*IM[o+5],bz=tz+bb.max.y*IM[o+6],
    r=r0*Math.max(Math.hypot(IM[o],IM[o+1],IM[o+2]),Math.hypot(IM[o+8],IM[o+9],IM[o+10])),rw=r>TRR&&r0>0?rc0*r/r0:r;   /* rw: a wide one's box corners */
    if(!wantIn(Math.min(ax,bx)-rw,Math.max(ax,bx)+rw,Math.min(az,bz)-rw,Math.max(az,bz)+rw))continue;
    const hx=(bx-ax)/2,hz=(bz-az)/2;SP.query(ax+hx,az+hz,Math.hypot(hx,hz)+rw,near);if(!near.length)continue;const mr=mrOf(it.k[i]);
    const dx=bx-ax,dy=by-ay,dz=bz-az,L2=dx*dx+dy*dy+dz*dz;
    for(const p of near){let t=L2>0?((p.x-ax)*dx+(p.y-ay)*dy+(p.z-az)*dz)/L2:0;t=t<0?0:t>1?1:t;
     const sx=ax+dx*t,sy=ay+dy*t,sz=az+dz*t,ex=p.x-sx,ey=p.y-sy,ez=p.z-sz,e=Math.hypot(ex,ey,ez),k=e>1e-9?Math.min(r,e)/e:0;
     if(rw>r&&e>r)continue;   /* a wide one: outside its radius only its triangles (below) say where the wood is */
     meet(p,e-r,mr,sx+ex*k,sy+ey*k,sz+ez*k);}   /* onto the rod's surface, on the side the clump was */
    /* a whole tree's bark as one instance (wider than O.triR, 2 m): its triangles too, as the audit reads it, so a crown on a bough's tip
       past the inscribed circle is found on its bough and left there, not pulled in to the axis's radius (2026-12-01) */
    if(r>TRR){let open=false;for(const p of near)if(p.best>TOL){open=true;break;}
     if(open)BIO._instTris(g,IM,o,(a,b,c)=>{const x0=Math.min(a.x,b.x,c.x),x1=Math.max(a.x,b.x,c.x),z0=Math.min(a.z,b.z,c.z),z1=Math.max(a.z,b.z,c.z);if(!wantIn(x0,x1,z0,z1))return;
      SP.query((x0+x1)/2,(z0+z1)/2,Math.max(x1-x0,z1-z0)/2,near2);for(const p of near2){const q=BIO.triNearest(p.x,p.y,p.z,a,b,c);meet(p,Math.hypot(p.x-q.x,p.y-q.y,p.z-q.z),mr,q.x,q.y,q.z);}});}}}
  /* the buckets: every triangle whose box touches a wanted cell */
  for(const fam in R.buckets){const K=R.buckets[fam];if(!K.pos.length||card(kindOf(K.mat)))continue;const P=K.pos.a,nt=K.pos.length/9,A={x:0,y:0,z:0},B={x:0,y:0,z:0},C={x:0,y:0,z:0};
   for(let t=0;t<nt;t++){const o=t*9;A.x=P[o];A.y=P[o+1];A.z=P[o+2];B.x=P[o+3];B.y=P[o+4];B.z=P[o+5];C.x=P[o+6];C.y=P[o+7];C.z=P[o+8];
    const x0=Math.min(A.x,B.x,C.x),x1=Math.max(A.x,B.x,C.x),z0=Math.min(A.z,B.z,C.z),z1=Math.max(A.z,B.z,C.z);if(!wantIn(x0,x1,z0,z1))continue;
    SP.query((x0+x1)/2,(z0+z1)/2,Math.max(x1-x0,z1-z0)/2,near);if(!near.length)continue;const mr=mrOf(K.k[t]);
    for(const p of near){const q=BIO.triNearest(p.x,p.y,p.z,A,B,C);meet(p,Math.hypot(p.x-q.x,p.y-q.y,p.z-q.z),mr,q.x,q.y,q.z);}}}}
 let n=0;for(const p of smp){if(p.best<=TOL||p.best>p.reach)continue;const q=p.own<=p.reach?p.qo:p.q;p.IM[p.o+12]=q[0];p.IM[p.o+13]=q[1];p.IM[p.o+14]=q[2];n++;}
 return n;}
BIO._seatStems=_seatStems;
// Turns the stores into meshes. Call once per host after every biome has
// built; a second call only emits what arrived since the first.
BIO.baked=[];
BIO.bake=function(){const T=BIO.host.THREE,scene=BIO.host.scene;if(!scene)throw new Error('BIO.bake: no scene (BIO.init({scene}) or BIO.setScene first)');let calls=0,inst=0;
 BIO._tagCheck();
 if(BIO.host.tags)for(const kn in BIO.kits){const R=BIO.kits[kn];for(const name of R.order)if(R.defs[name].set==null&&R.items[name].count)BIO._tagItem(name,R.defs[name],kn);}   // put before core/tags loaded
 const seated=_seatStems();   /* the stem-held crowns onto their wood: before anything reads the instances */
 let crownAO=0,baseAO=0;const grounded=_groundItems();   /* M4: before the instances are copied out */
 for(const kn in BIO.kits){const R=BIO.kits[kn];   // every kit's registry; mesh names stay 'biome:'+name, userData.kit says whose
 crownAO+=_crownAO(R);   /* B2: before the colours are copied out */
 if(BIO._swardBake)BIO._swardBake(R);   /* B6: the grass the sward grows on, counted before the stores empty */
 for(const name of R.order){const it=R.items[name];if(!it.count)continue;const def=R.defs[name];
  // group the instances by lod key (null: the always-drawn mesh; BIO.LOD.merge: by chunk, each group's rows sorted by range)
  const f=_lodFactor(it.k,def.tris),G=new Map();for(let i=0;i<it.count;i++){const k=_lodGroup(it.k[i],f);let g=G.get(k);if(!g){g=[];G.set(k,g);}g.push(i);}
  const base=def.n0||0;   // core/tags: the item set's index of this store's first instance (a second bake continues it)
  for(const [key,idx0] of G){const S=_lodSort(key,idx0,it.k),idx=S?S.rows:idx0,n=idx.length,geo=def.geo.clone();
   const mA=new Float32Array(n*16),cA=new Float32Array(n*3),nA=it.n.length?new Float32Array(n*3):null,c2A=it.c2.length?new Float32Array(n*3):null;let y0=1e9,y1=-1e9;
   const IM=it.m.a,IC=it.c.a,INN=it.n.a,IC2=it.c2.a;idx.forEach((i,j)=>{for(let q=0;q<16;q++)mA[j*16+q]=IM[i*16+q];for(let q=0;q<3;q++){cA[j*3+q]=IC[i*3+q];if(nA)nA[j*3+q]=INN[i*3+q];if(c2A)c2A[j*3+q]=IC2[i*3+q];}const y=IM[i*16+13];if(y<y0)y0=y;if(y>y1)y1=y;});
   if(def.attrs&&nA)geo.setAttribute('aN',new T.InstancedBufferAttribute(nA,3));
   if(def.attrs&&c2A)geo.setAttribute('aC2',new T.InstancedBufferAttribute(c2A,3));
   if(def.grounded){const gA=new Float32Array(n);idx.forEach((i,j)=>{gA[j]=10000+BIO.drawnH(IM[i*16+12],IM[i*16+14]);});geo.setAttribute('aGrY',new T.InstancedBufferAttribute(gA,1));}   /* M4: the ground under each */
   for(const a in it.x){const X=it.x[a].a,xA=new Float32Array(n*4);idx.forEach((i,j)=>{for(let q=0;q<4;q++)xA[j*4+q]=X[i*4+q];});geo.setAttribute(a,new T.InstancedBufferAttribute(xA,4));}
   const im=new T.InstancedMesh(geo,def.mat,n);
   im.instanceMatrix.array.set(mA);im.instanceMatrix.needsUpdate=true;
   im.instanceColor=new T.InstancedBufferAttribute(cA,3);
   im.frustumCulled=false;im.userData.biome=true;im.userData.inspectLabel=def.label;im.userData.tris=n*def.tris;im.name='biome:'+name;im.userData.kit=kn;if(def.dark)im.userData.dark=def.dark;
   if(it.l){const L=new Uint16Array(n),IL=it.l;idx.forEach((i,j)=>{L[j]=IL[i]||0;});im.userData.instLabels={names:def.labs,idx:L};}   /* BIO.put's extra.label, by row */
   if(def.set){   // core/tags: the mesh names its item set, and which of the set's instances it draws (idx null: in order from base)
    const ident=G.size===1&&idx.every((v,j)=>v===j);let sx=null;if(!ident){sx=new Uint32Array(n);for(let j=0;j<n;j++)sx[j]=base+idx[j];}
    im.userData.krator=def.set.id;im.krator={set:def.set.id,idx:sx,base};def.parts.push({im,idx:sx,base,n});}
   if(key){const e=_lodEntry(im,key,y0,y1+_lodReach(def),S&&Object.assign(S,{tris:S.ends.map(c=>c*def.tris)}));if(e&&BIO.LOD.cull)e.loose=idx.every(i=>!it.o[i]);}   /* loose: no tree owns any of its instances (BIO.LOD.cull) */
   scene.add(im);BIO.baked.push(im);calls++;inst+=n;}
  def.n0=base+it.count;R.items[name]=newItem(def.attrs);}
 for(const fam in R.buckets){const K=R.buckets[fam];if(!K.pos.length)continue;
  baseAO+=_baseGround(K);   /* B2 */
  const f=_lodFactor(K.k,1),G=new Map(),nt=K.pos.length/9;for(let t=0;t<nt;t++){const k=_lodGroup(K.k[t],f);let g=G.get(k);if(!g){g=[];G.set(k,g);}g.push(t);}
  for(const [key,tl0] of G){const S=_lodSort(key,tl0,K.k),tl=S?S.rows:tl0,n=tl.length,P=new Float32Array(n*9),N=new Float32Array(n*9),U=new Float32Array(n*6),Cc=new Float32Array(n*9),C2=K.c2?new Float32Array(n*9):null,WD=K.wd&&K.wd.length===K.pos.length?new Float32Array(n*9):null;let y0=1e9,y1=-1e9;
   const KP=K.pos.a,KN=K.nor.a,KC=K.col.a,KU=K.uv.a,K2=K.c2?K.c2.a:null,KW=WD?K.wd.a:null;tl.forEach((t,j)=>{for(let q=0;q<9;q++){P[j*9+q]=KP[t*9+q];N[j*9+q]=KN[t*9+q];Cc[j*9+q]=KC[t*9+q];if(C2)C2[j*9+q]=K2[t*9+q];if(WD)WD[j*9+q]=KW[t*9+q];}for(let q=0;q<6;q++)U[j*6+q]=KU[t*6+q];const y=KP[t*9+1];if(y<y0)y0=y;if(y>y1)y1=y;});
   let g;
   if(S&&S.ranges.length>1){   /* one vertex list per range, in order, so a draw range (and gl_VertexID, for the fade) splits them */
    const parts=[];let t0=0;S.vEnds=[];S.tris=S.ends.slice();
    for(const t1 of S.ends){parts.push(indexedGeo(T,P.subarray(t0*9,t1*9),N.subarray(t0*9,t1*9),U.subarray(t0*6,t1*6),Cc.subarray(t0*9,t1*9),C2?C2.subarray(t0*9,t1*9):null,WD?WD.subarray(t0*9,t1*9):null));t0=t1;}
    g=concatGeo(T,parts);let v=0;parts.forEach(q=>{v+=q.attributes.position.count;S.vEnds.push(v);});S.ends=S.tris.map(c=>c*3);}
   else{g=indexedGeo(T,P,N,U,Cc,C2,WD);if(S){S.tris=[n];S.ends=[n*3];S.vEnds=[g.attributes.position.count];}}
   g.computeBoundingSphere();
   const m=new T.Mesh(g,K.mat);m.frustumCulled=!key;m.userData.biome=true;m.userData.inspectLabel=K.label;m.userData.tris=n;m.name='biome:'+fam;m.userData.kit=kn;if(K.dark)m.userData.dark=K.dark;
   if(BIO.PROBE_CELL>0){m.userData.probePoints=_probePts(P,n,BIO.PROBE_CELL);m.userData.probeDrawer='BIO.bucket:'+(kn?kn+'|':'')+fam;}
   if(key)_lodEntry(m,key,y0,y1,S);
   scene.add(m);BIO.baked.push(m);calls++;}
  K.pos=new F32();K.nor=new F32();K.uv=new F32();K.col=new F32();if(K.c2)K.c2=new F32();if(K.wd)K.wd=new F32();K.k=[];}}
 _lodShareBox();_lodFadeBake();
 const a2c=BIO._a2cAuto?BIO._a2cAuto():false;   /* B4: alpha-to-coverage by default, on a page that never asked */
 const sward=BIO._swardAuto?BIO._swardAuto():false;   /* B6: the grass sward, on a page that grows grass and never asked */
 BIO.lastBake={calls,inst,lodMeshes:BIO.lodMeshes.length,crownAO,baseAO,grounded,seated,a2cAuto:a2c,sward};return BIO.lastBake;};
// ONE BOX A CHUNK (2026-10-27, the owner: branches not drawn, foliage floating). A tree keyed by its owner puts its bark (a
// bucket, boxed by its triangles), its rods and its leaf cards (instanced, boxed by their origins) into the same chunk, but
// each mesh kept its own height range, so the camera stood at different distances from them and the leaves could switch on
// or off before their boughs. Every chunk mesh now takes the height range (and so the distance and the cull sphere) of all
// the meshes whose square it shares with the same minRange: a chunk's parts switch at one distance, each at its own range.
// BIO.LOD.ownBox = true keeps each mesh's own box, as before.
function _lodShareBox(){if(BIO.LOD.ownBox)return;const T=BIO.host.THREE,G=new Map();
 for(const e of BIO.lodMeshes){if(e.oy0==null){e.oy0=e.y0;e.oy1=e.y1;}const k=e.x0+','+e.z0+','+e.x1+','+e.z1+'|'+(e.minRange||0);let g=G.get(k);if(!g){g={y0:1e9,y1:-1e9,L:[]};G.set(k,g);}
  g.y0=Math.min(g.y0,e.oy0);g.y1=Math.max(g.y1,e.oy1);g.L.push(e);}
 for(const g of G.values())for(const e of g.L){const moved=e.y0!==g.y0||e.y1!==g.y1;e.y0=g.y0;e.y1=g.y1;const C=e.x1-e.x0;
  if(moved&&e.fade)_lodAttrs(e.mesh,e,e.vEnds);   /* a second bake: the cross-fade's box (written once) follows */
  e.sphere=new T.Sphere(new T.Vector3((e.x0+e.x1)/2,(g.y0+g.y1)/2,(e.z0+e.z1)/2),Math.hypot(C*.5+60,C*.5+60,(g.y1-g.y0)/2+60));}}
BIO._lodShareBox=_lodShareBox;
// THE ATTACHMENT AUDIT (2026-10-27, the owner: floating foliage, branches not drawn), read from the baked scene, as drawn.
// BIO.attachAudit({ground}) samples the leaf and hanging cards (materials of the 'leaf' and 'hang' kinds; an item defined
// with {free:true} is skipped: rafts on water, seed fluff; one with {onLeaf:true} may also sit in a leaf card's body) that stand at least o.minUp (2 m) above o.ground(x, z), and finds
// each one's nearest structure: the instanced non-card items (each instance's long axis, as points o.cell/4 apart, with its
// radius) and the buckets' and host meshes' triangles, near the samples only, on KSPACE. A card whose origin (its stem, its
// hung end: o.kStem (.25) of its size; a centred tripod's centre, whose leaves reach out half its size: o.k (.6)) plus o.pad
// (.5 m) from any structure FLOATS. A card
// that holds is then checked against what holds it, as the runtime LOD draws them: in one chunk (one box containing the
// other: one key per tree) and never reaching further than it (its range at most the structure's; a card always drawn on a
// structure that switches off outlives it). Returns {samples, audited, floating, share, split, outrange, lodShare, worst,
// byItem, paired (held cards whose card or structure the runtime LOD switches), note}. o.max (20000) caps the samples (evenly strided); o.offset [dx,dy,dz] and o.rangeK (1) are the negative
// controls' levers. An instance wider than o.triR (2 m) is also measured by its triangles (BIO._instTris, 2026-12-01: a variant's bark). Needs KSPACE (core/space) and a ground function; without them it says so and audits nothing.
// the distance from (x,y,z) to a triangle's nearest point (a, b, c: {x,y,z})
BIO.triDist=function(x,y,z,a,b,c){const abx=b.x-a.x,aby=b.y-a.y,abz=b.z-a.z,acx=c.x-a.x,acy=c.y-a.y,acz=c.z-a.z,apx=x-a.x,apy=y-a.y,apz=z-a.z;
 const to=(qx,qy,qz)=>Math.hypot(x-qx,y-qy,z-qz);
 const d1=abx*apx+aby*apy+abz*apz,d2=acx*apx+acy*apy+acz*apz;if(d1<=0&&d2<=0)return to(a.x,a.y,a.z);
 const bpx=x-b.x,bpy=y-b.y,bpz=z-b.z,d3=abx*bpx+aby*bpy+abz*bpz,d4=acx*bpx+acy*bpy+acz*bpz;if(d3>=0&&d4<=d3)return to(b.x,b.y,b.z);
 const vc=d1*d4-d3*d2;if(vc<=0&&d1>=0&&d3<=0){const v=d1/((d1-d3)||1e-12);return to(a.x+abx*v,a.y+aby*v,a.z+abz*v);}
 const cpx=x-c.x,cpy=y-c.y,cpz=z-c.z,d5=abx*cpx+aby*cpy+abz*cpz,d6=acx*cpx+acy*cpy+acz*cpz;if(d6>=0&&d5<=d6)return to(c.x,c.y,c.z);
 const vb=d5*d2-d1*d6;if(vb<=0&&d2>=0&&d6<=0){const w=d2/((d2-d6)||1e-12);return to(a.x+acx*w,a.y+acy*w,a.z+acz*w);}
 const va=d3*d6-d5*d4;if(va<=0&&d4-d3>=0&&d5-d6>=0){const w=(d4-d3)/(((d4-d3)+(d5-d6))||1e-12);return to(b.x+(c.x-b.x)*w,b.y+(c.y-b.y)*w,b.z+(c.z-b.z)*w);}
 const dn=1/((va+vb+vc)||1e-12),v=vb*dn,w=vc*dn;return to(a.x+abx*v+acx*w,a.y+aby*v+acy*w,a.z+abz*v+acz*w);};
// the distance from (x,y,z) to the segment a-b ({x,y,z})
BIO.segDist=function(x,y,z,a,b){const dx=b.x-a.x,dy=b.y-a.y,dz=b.z-a.z,L=dx*dx+dy*dy+dz*dz;let t=L>0?((x-a.x)*dx+(y-a.y)*dy+(z-a.z)*dz)/L:0;t=t<0?0:t>1?1:t;
 return Math.hypot(x-a.x-dx*t,y-a.y-dy*t,z-a.z-dz*t);};
BIO.attachAudit=function(o){o=o||{};const T=BIO.host.THREE,scene=BIO.host.scene,KS=typeof KSPACE!=='undefined'?KSPACE:null;
 const out={samples:0,audited:0,floating:0,share:0,split:0,outrange:0,paired:0,lodShare:0,worst:[],byItem:{},note:null};
 if(!scene||!KS||!o.ground){out.note=!scene?'no scene':!KS?'no KSPACE (core/space) in the page':'no ground function';return out;}
 const ground=BIO.drawnGround(o.ground);out.drawn=!!ground.drawn;   /* B5: the ground as drawn, when the page registers it */
 const minUp=o.minUp==null?2:+o.minUp,K=o.k==null?.6:+o.k,KS0=o.kStem==null?.25:+o.kStem,PAD=o.pad==null?.5:+o.pad,MAX=o.max==null?20000:o.max|0,
  CELL=o.cell==null?8:+o.cell,off=o.offset||[0,0,0],RK=o.rangeK==null?1:+o.rangeK,TRR=o.triR==null?2:+o.triR;
 const LE=new Map();for(const e of BIO.lodMeshes)LE.set(e.mesh,e);
 const lodOf=(m,i,vert)=>{const e=LE.get(m);if(!e)return null;let r=e.range;const E=vert?(e.vEnds||e.ends):e.ends;
  if(e.ranges&&E){let k=0;while(k<E.length-1&&i>=E[k])k++;r=e.ranges[k];}return {x0:e.x0,z0:e.z0,x1:e.x1,z1:e.z1,mr:e.minRange||0,range:r};};
 const holds=(a,b)=>a.x0<=b.x0&&a.z0<=b.z0&&a.x1>=b.x1&&a.z1>=b.z1;
 const kindOf=m=>{const u=m.material&&m.material.userData;return u&&u.bio&&u.bio.kind;};
 const defOf=m=>{const R=BIO.kits[m.userData.kit||''];return R&&R.defs[(m.name||'').replace(/^biome:/,'')];};
 const fol=[],str=[];
 /* the cards: the biome's leaf and hang items; the structure: every other mesh drawn (bark, rods, the rock stacks and walls a
    plant stands on, the ground, water, buildings), not the far blobs and impostors */
 scene.traverse(m=>{if(!m.isMesh)return;const u=m.userData||{};if(u.probeSkip)return;const k=kindOf(m);
  if(u.biome&&m.isInstancedMesh&&(k==='leaf'||k==='hang')){const d=defOf(m);if(!(d&&d.free))fol.push(m);}else if(k!=='far'&&k!=='impostor')str.push(m);});
 const M4=new T.Matrix4(),P=new T.Vector3(),Q=new T.Quaternion(),S3=new T.Vector3(),V=new T.Vector3(),A=new T.Vector3(),B=new T.Vector3(),smp=[];
 let N=0;for(const m of fol)N+=m.count;const st=Math.max(1,Math.ceil(N/Math.max(1,MAX)));let g=0;
 /* A CROWN HELD BY ITS STEMS (2026-11-15, the owner: ehighlands' fir needles "not attached to their branches"): a clump whose slot gives
    "stems" (BIO.geo.stemClump) has its sprigs' stem ends at its origin, so the origin must be on the twig: within o.stemTol (.15 m) of a
    structure's surface, not a share of the card's size (.25 x size + .5 passed a 1 m sprig whose stem missed its twig by 60 cm). out.stemmed
    counts them, out.stemFloat those that miss */
 const STOL=o.stemTol==null?.15:+o.stemTol;out.stemmed=0;out.stemFloat=0;
 for(const m of fol){m.updateMatrixWorld();const df=defOf(m),stem=!!(df&&df.fit||df&&df.raw&&df.raw.userData.card&&df.raw.userData.card.kind!=='clump');
  const lcS=df&&df.mat&&df.mat.userData&&df.mat.userData.libCard,twig=!!(df&&df.fit&&lcS&&lcS.stems&&df.raw&&df.raw.userData.card&&df.raw.userData.card.kind==='clump');
  for(let i=0;i<m.count;i++,g++){if(g%st)continue;m.getMatrixAt(i,M4);M4.premultiply(m.matrixWorld);M4.decompose(P,Q,S3);
  const x=P.x+off[0],y=P.y+off[1],z=P.z+off[2],s=Math.max(Math.abs(S3.x),Math.abs(S3.y),Math.abs(S3.z)),up=y-ground(x,z);out.samples++;
  if(!(up>=minUp)||up<=.75*s+PAD)continue;   /* low, or a card that reaches the ground: it stands on the ground */
  smp.push({x,y,z,tol:twig?STOL:(stem?KS0:K)*s+PAD,twig,m,i,onLeaf:!!(df&&df.onLeaf)});}}
 /* nothing to audit (no card stands off the ground, or the page draws none: the open world's flora): the structure is not walked.
    2026-11-24, Stage 8: pinnacle's far terrain (triangles 22 km across) made the walk below 1.6e11 cell lookups for no card at all */
 if(!smp.length)return out;
 const cf=v=>Math.floor(v/CELL),key=(a,b)=>a*1048576+b,want=new Set(),wl=[];let wa0=1/0,wa1=-1/0,wb0=1/0,wb1=-1/0;
 const wantAdd=(a,b)=>{const k=key(a,b);if(want.has(k))return;want.add(k);wl.push(a,b);if(a<wa0)wa0=a;if(a>wa1)wa1=a;if(b<wb0)wb0=b;if(b>wb1)wb1=b;};
 for(const p of smp){const r=Math.ceil(p.tol/CELL),cx=cf(p.x),cz=cf(p.z);for(let a=-r;a<=r;a++)for(let b=-r;b<=r;b++)wantAdd(cx+a,cz+b);}
 /* does any wanted cell lie in cells a0..a1 x b0..b1: the box is first cut to the wanted cells' own box, then whichever is smaller is
    walked, its cells or the wanted cells (the same answer: a huge triangle no longer walks its every empty cell) */
 const wantIn=(a0,a1,b0,b1)=>{if(a1<wa0||a0>wa1||b1<wb0||b0>wb1)return false;if(a0<wa0)a0=wa0;if(a1>wa1)a1=wa1;if(b0<wb0)b0=wb0;if(b1>wb1)b1=wb1;
  if((a1-a0+1)*(b1-b0+1)>wl.length/2){for(let i=0;i<wl.length;i+=2){const a=wl[i],b=wl[i+1];if(a>=a0&&a<=a1&&b>=b0&&b<=b1)return true;}return false;}
  for(let a=a0;a<=a1;a++)for(let b=b0;b<=b1;b++)if(want.has(key(a,b)))return true;return false;};
 /* the samples are the index and each piece of structure updates the samples near it as it is met: a list of the points was 3.5 GB
    live on swlowlands, and an audit past V8's 4 GB limit killed the renderer at random (HANDOFF-REBUILD.md, core-crashes). The distance
    is to the surface as drawn (2026-11-02): each triangle's nearest point, and an instanced item's axis less its radius, which also
    reaches a sample outside the point's own square. Points along the edges missed a card lying on a 3 by 9 m bark quad */
 /* a tree drawn twice at one spot, near and far (minRange): a card is judged by the structure of its own tier when that holds it, not by
    whichever tier's bark happens to lie closer */
 const meet=(p,d,lod)=>{if(d<p.best){p.best=d;p.bl=lod;}if(lod&&lod.mr===p.mr&&d<p.own){p.own=d;p.ol=lod;}};
 const SP=KS.create({cell:CELL}),near=[],near2=[],add=(x,y,z,r,lod)=>{if(!r&&!want.has(key(cf(x),cf(z))))return;SP.query(x,z,r,near);
  for(const p of near)meet(p,Math.hypot(x-p.x,y-p.y,z-p.z)-r,lod);};
 for(const p of smp){p.best=p.own=1e9;p.bl=p.ol=null;const f=lodOf(p.m,p.i,false);p.mr=f?f.mr:0;SP.insert(p,p.x,p.z,p.tol);}
 for(const m of str){const geo=m.geometry,pa=geo&&geo.attributes&&geo.attributes.position;if(!pa)continue;m.updateMatrixWorld();
  if(m.isInstancedMesh){if(!geo.boundingBox)geo.computeBoundingBox();const bb=geo.boundingBox,cx=(bb.min.x+bb.max.x)/2,cz=(bb.min.z+bb.max.z)/2,r0=Math.max(bb.max.x-bb.min.x,bb.max.z-bb.min.z)/2,
    rc0=Math.hypot(bb.max.x-bb.min.x,bb.max.z-bb.min.z)/2;
   /* each instance its long axis, a segment with its radius, measured point to segment (2026-11-15: it was points CELL/4 = 2 m apart, so a
      card between two missed the rod by up to a metre and a card past a rod's end could be held by the next point: three sessions'
      reports, the Labyrinth's grass-tree blooms) */
   for(let i=0;i<m.count;i++){m.getMatrixAt(i,M4);M4.premultiply(m.matrixWorld);A.set(cx,bb.min.y,cz).applyMatrix4(M4);B.set(cx,bb.max.y,cz).applyMatrix4(M4);
    M4.decompose(P,Q,S3);const r=r0*Math.max(Math.abs(S3.x),Math.abs(S3.z));
    if(r<CELL/4&&!want.has(key(cf(A.x),cf(A.z)))&&!want.has(key(cf(B.x),cf(B.z)))&&A.distanceTo(B)<CELL)continue;
    const lod=lodOf(m,i,false),hx=(B.x-A.x)/2,hz=(B.z-A.z)/2;SP.query(A.x+hx,A.z+hz,Math.hypot(hx,hz)+r,near);
    for(const p of near)meet(p,BIO.segDist(p.x,p.y,p.z,A,B)-r,lod);
    /* A WHOLE TREE'S BARK AS ONE INSTANCE (2026-12-01, Stage 8's verify: k-guilin's borrowed prism gums, nwbay's variants): an instance
       wider than TRR is also measured by its own triangles, for the samples within its box's corners that nothing holds yet. Its axis and
       radius cover only the circle inscribed in its box, so a crown at a bough's tip past that circle read 5 to 14 m off any wood */
    if(r>TRR){SP.query(A.x+hx,A.z+hz,Math.hypot(hx,hz)+rc0*Math.max(Math.abs(S3.x),Math.abs(S3.z)),near);let open=false;for(const p of near)if(p.best>p.tol){open=true;break;}
     if(open)BIO._instTris(geo,M4.elements,0,(a,b,c)=>{const x0=Math.min(a.x,b.x,c.x),x1=Math.max(a.x,b.x,c.x),z0=Math.min(a.z,b.z,c.z),z1=Math.max(a.z,b.z,c.z);
      if(!wantIn(cf(x0),cf(x1),cf(z0),cf(z1)))return;SP.query((x0+x1)/2,(z0+z1)/2,Math.max(x1-x0,z1-z0)/2,near2);for(const p of near2)meet(p,BIO.triDist(p.x,p.y,p.z,a,b,c),lod);});}}}
  else{   /* a bucket or a host mesh: every triangle whose box touches a wanted cell */
   const W=m.matrixWorld,id=W.equals(new T.Matrix4()),ix=geo.index,nt=Math.floor((ix?ix.count:pa.count)/3),Vt=[A,B,new T.Vector3()],vi=[0,0,0];
   for(let t=0;t<nt;t++){for(let k=0;k<3;k++){vi[k]=ix?ix.getX(t*3+k):t*3+k;Vt[k].fromBufferAttribute(pa,vi[k]);if(!id)Vt[k].applyMatrix4(W);}
    const x0=Math.min(A.x,B.x,Vt[2].x),x1=Math.max(A.x,B.x,Vt[2].x),z0=Math.min(A.z,B.z,Vt[2].z),z1=Math.max(A.z,B.z,Vt[2].z);
    const hit=wantIn(cf(x0),cf(x1),cf(z0),cf(z1));
    if(!hit)continue;SP.query((x0+x1)/2,(z0+z1)/2,Math.max(x1-x0,z1-z0)/2,near);if(!near.length)continue;const lod=lodOf(m,vi[0],true);
    for(const p of near)meet(p,BIO.triDist(p.x,p.y,p.z,A,B,Vt[2]),lod);}}}
 /* an item defined {onLeaf:true} (a flower in a bush) is also held inside the body of a leaf card that is not onLeaf itself; that card
    answers for its own hold. Only the card's body: half its width round it, and a stem card's height up from its stem */
 if(smp.some(p=>p.onLeaf&&p.best>p.tol))for(const m of fol){const df=defOf(m);if(df&&df.onLeaf)continue;const yLo=df&&df.fit?-.1:-.5,yHi=df&&df.fit?1:.5;
  for(let i=0;i<m.count;i++){m.getMatrixAt(i,M4);M4.premultiply(m.matrixWorld);M4.decompose(P,Q,S3);const h=.5*Math.max(Math.abs(S3.x),Math.abs(S3.z)),sy=Math.abs(S3.y);SP.query(P.x,P.z,h,near);
   for(const p of near)if(p.onLeaf&&p.best>p.tol&&Math.hypot(p.x-P.x,p.z-P.z)<=h&&p.y-P.y>=yLo*sy&&p.y-P.y<=yHi*sy){p.best=p.tol;p.bl=lodOf(m,i,false);p.own=1e9;}}}
 const worst=[];
 for(const p of smp){const best=p.best,bl=p.own<=p.tol?p.ol:p.bl;
  out.audited++;const nm=p.m.name||'?',bi=out.byItem[nm]||(out.byItem[nm]={n:0,floating:0,split:0,outrange:0});bi.n++;if(p.twig)out.stemmed++;
  if(best>p.tol){out.floating++;bi.floating++;if(p.twig)out.stemFloat++;worst.push({item:nm,at:[+p.x.toFixed(1),+p.y.toFixed(1),+p.z.toFixed(1)],d:best>1e8?null:+best.toFixed(2),tol:+p.tol.toFixed(2)});continue;}
  const fl=lodOf(p.m,p.i,false);
  if(fl||bl)out.paired++;
  if(fl&&bl){if(fl.mr!==bl.mr||!(holds(fl,bl)||holds(bl,fl))){out.split++;bi.split++;}else if(fl.range*RK>bl.range+1e-6){out.outrange++;bi.outrange++;}}
  else if(!fl&&bl){out.outrange++;bi.outrange++;}}   /* a card always drawn on a structure that switches off */
 worst.sort((a,b)=>(b.d==null?1e9:b.d/b.tol)-(a.d==null?1e9:a.d/a.tol));out.worst=worst.slice(0,8);
 out.share=out.audited?out.floating/out.audited:0;const held=out.audited-out.floating;out.lodShare=held?(out.split+out.outrange)/held:0;
 return out;};
// INSIDE OUT (2026-11-15, the owner: "a transparency problem" at ehighlands' fumarole, station 3): a lathe written lip to foot wound
// every face of the vent cones toward the ground, so from above the near flank was culled (seen through) and the far flank's unlit
// underside drew as a flat black crescent. BIO.insideOut({ground}) reads every opaque, front-sided, non-instanced mesh drawn (o.meshes
// instead: the negative control) and returns those whose area is mostly (o.share, .5) faces turned down (normal y < -.3) that stand above
// the ground (a cave's roof or a carved overhang lies under the heightfield and is not counted): [{name, share, area}]. A mesh of more
// than o.maxTris (200k) triangles is strided.
BIO.insideOut=function(o){o=o||{};const T=BIO.host.THREE,scene=BIO.host.scene,ground=o.ground&&BIO.drawnGround(o.ground),   /* B5: the ground as drawn */
SH=o.share==null?.5:+o.share,MT=o.maxTris==null?200000:o.maxTris,out=[];
 if(!ground||!T)return out;const list=o.meshes||[];if(!o.meshes&&scene)scene.traverse(m=>{if(m.isMesh&&!m.isInstancedMesh&&m.visible)list.push(m);});
 const A=new T.Vector3(),B=new T.Vector3(),C=new T.Vector3(),E=new T.Vector3(),F=new T.Vector3();
 for(const m of list){const mt=m.material,u=m.userData||{},k=mt&&mt.userData&&mt.userData.bio&&mt.userData.bio.kind;
  if(!mt||Array.isArray(mt)||mt.side!==T.FrontSide||mt.transparent||u.probeSkip||u.ceiling||(mt.userData&&mt.userData.ceiling)||k==='leaf'||k==='hang'||k==='far'||k==='impostor')continue;   /* ceiling: an interior face turned down by design (a dome's inner shell, a vault), marked by its kit */
  const g=m.geometry,pa=g&&g.attributes&&g.attributes.position;if(!pa)continue;m.updateMatrixWorld();const W=m.matrixWorld,ix=g.index,nt=Math.floor((ix?ix.count:pa.count)/3),st=Math.max(1,Math.ceil(nt/MT));
  let tot=0,down=0,up=0,dY=0,uY=0;for(let t=0;t<nt;t+=st){const v=k=>ix?ix.getX(t*3+k):t*3+k;A.fromBufferAttribute(pa,v(0)).applyMatrix4(W);B.fromBufferAttribute(pa,v(1)).applyMatrix4(W);C.fromBufferAttribute(pa,v(2)).applyMatrix4(W);
   E.subVectors(B,A);F.subVectors(C,A);E.cross(F);const a=E.length();if(!(a>0))continue;tot+=a;const y=(A.y+B.y+C.y)/3;
   if(E.y/a<-.3){const x=(A.x+B.x+C.x)/3,z=(A.z+B.z+C.z)/3;if(y>ground(x,z)+.05){down+=a;dY+=a*y;}}
   else if(E.y/a>.3){up+=a;uY+=a*y;}}
  /* DOWN AGAINST UP (2026-11-30, Stage 8's re-verify): a thin solid raised off the ground (a ruin's slab on its rubble, a bowl on its
     stand, a plank floor) has its underside down and its top up, near half of each, and read as inside out at 50 %. Reversed, a sheet
     has (almost) no face up, and a closed solid's down faces lie ABOVE its up ones (its top wound down, its bottom up); wound right,
     the down faces are the lower. So a mesh is inside out when most of it faces down AND either little faces up (under a quarter of
     the down area) or its down faces stand higher on average than its up faces */
  const area=tot*st/2,rev=up<down*.25||(down>0&&up>0&&dY/down>uY/up);
  if(area>2&&down/tot>SH&&rev)out.push({name:m.name||u.inspectLabel||m.type,share:+(down/tot).toFixed(2),area:+area.toFixed(1)});}
 return out;};
// T29d (D10), the two guards the geyser/Godthrone looks session proposed (2026-11-15, TODO.md). BIO.sootItems(o): every lit baked item drawn
// with no map and no emissive whose colour (the material's x its brightest instance's x its mean vertex colour) is under o.lum (.02)
// linear luminance: a tint that draws as a black cut-out (the geyser Stills' sails, put with 0x161618). [{name, lum}]; o.meshes in place
// of the scene: the negative's. The stored values are read as the shader takes them, LINEAR: r128 multiplies the material's colour, the
// instance colour and the vertex colour untouched, and BIO.put and the buckets store them converted already ("COLOURS ARE sRGB IN, LINEAR
// OUT", above). Until 2026-11-30 the guard linearised them a second time, which put the bar at about sRGB 0x6b: 81 pages of Stage 8's GPU
// verify failed on far impostors and mid-dark leaves that draw at 5 to 20% albedo (core/biome/test-soot.js).
// DECLARED DARK (the owner, 2026-11-30: "Declare them dark"): an item or bucket meant to draw near-black says why,
// BIO.def(name, geo, mat, {dark: 'charred'}) or BIO.bucket(fam, mat, {dark: 'charred'}); the bake writes it on the mesh
// (userData.dark). Under the bar it is not a failure: it is listed in the returned array's .dark ([{name, lum, dark}]), which the
// check reports as a note. Only that item's own meshes: every other item under the bar still fails.
BIO.sootItems=function(o){o=o||{};const T=BIO.host.THREE,scene=BIO.host.scene,LIM=o.lum==null?.02:+o.lum,out=[];out.dark=[];if(!T)return out;
 const lum=(r,g,b)=>.2126*r+.7152*g+.0722*b;
 const list=o.meshes||[];if(!o.meshes&&scene)scene.traverse(m=>{if(m.isMesh&&m.visible)list.push(m);});
 for(const m of list){const mt=m.material;if(!mt||Array.isArray(mt)||!(mt.userData&&mt.userData.bio))continue;
  if(!(mt.isMeshLambertMaterial||mt.isMeshPhongMaterial||mt.isMeshStandardMaterial||mt.isMeshToonMaterial)||mt.map||mt.emissiveMap)continue;
  if(mt.emissive&&mt.emissive.r+mt.emissive.g+mt.emissive.b>0)continue;
  const c=mt.color||{r:1,g:1,b:1};let kr=1,kg=1,kb=1;
  if(m.isInstancedMesh&&m.instanceColor){const a=m.instanceColor.array,n=Math.min(m.count,a.length/3),st=Math.max(1,Math.ceil(n/2000));let best=-1;
   for(let i=0;i<n;i+=st){const l=lum(c.r*a[i*3],c.g*a[i*3+1],c.b*a[i*3+2]);if(l>best){best=l;kr=a[i*3];kg=a[i*3+1];kb=a[i*3+2];}}}
  const ca=mt.vertexColors&&m.geometry&&m.geometry.attributes&&m.geometry.attributes.color;
  if(ca){let sr=0,sg=0,sb=0,k=0;const st=Math.max(1,Math.ceil(ca.count/4000));for(let i=0;i<ca.count;i+=st){sr+=ca.getX(i);sg+=ca.getY(i);sb+=ca.getZ(i);k++;}if(k){kr*=sr/k;kg*=sg/k;kb*=sb/k;}}
  const l=lum(c.r*kr,c.g*kg,c.b*kb);if(l>=LIM)continue;const e={name:m.name||(m.userData&&m.userData.inspectLabel)||mt.userData.bio.key||m.type,lum:+l.toFixed(4)},dk=m.userData&&m.userData.dark;
  if(dk){e.dark=String(dk);out.dark.push(e);}else out.push(e);}
 return out;};
// BIO.packUnsampled(o): every family the page's library pack adds (KMAT.packs) none of whose maps a live material samples, by a map
// property or a shader uniform (or that KMAT.image handed to a build composing an atlas): a texture packed for nothing (Godthrone
// station 9's rockColumns, packed while its lamp ShaderMaterial took a flat uniform). [{build, fam}]; o.packs and o.meshes: the negative's.
// A map handed to the shader in onBeforeCompile (sh.uniforms: a ground's uDetail, KGROUND's uKG0..) is on no material property: the
// renderer keeps the compiled uniforms (o.renderer, else BIO.host.renderer: renderer.properties.get(mat).uniforms), and a map that only
// reaches the shader through a texture array (KGROUND's o.array) is listed by its hook in mat.userData.sampled. A texture on a canvas
// composed from the pack's images (a card cut from a sheet's cell, an atlas, a bled fringe) counts its sources when the canvas says
// them (image.__ksrc: the verify harness's CANVAS_SRC_HOOK_JS keeps them from before the page loads). Stage 8, 2026-11-30: 214 pages
// failed on the grounds' layers and details and on cut cards for these.
BIO.packUnsampled=function(o){o=o||{};const P=o.packs||(typeof KMAT!=='undefined'&&KMAT.packs)||null,scene=BIO.host.scene,out=[];if(!P)return out;
 const used=new Set(o.packs?[]:(typeof KMAT!=='undefined'&&KMAT.imaged)||[]),add=t=>{const im=t&&t.isTexture&&t.image;if(!im)return;
  const s=im.currentSrc||im.src;if(s)used.add(s);if(Array.isArray(im.__ksrc))im.__ksrc.forEach(x=>{if(typeof x==='string')used.add(x);});};
 const RP=(o.renderer||BIO.host.renderer||{}).properties||null,uni=U=>{if(U)for(const k in U){const v=U[k]&&U[k].value;if(v&&v.isTexture)add(v);else if(Array.isArray(v))v.forEach(add);}};
 const list=o.meshes||[];if(!o.meshes&&scene)scene.traverse(m=>{if(m.material)list.push(m);});
 for(const m of list)for(const mt of(Array.isArray(m.material)?m.material:[m.material])){if(!mt)continue;
  for(const k in mt){const v=mt[k];if(v&&v.isTexture)add(v);}
  uni(mt.uniforms);if(RP&&RP.get)uni(RP.get(mt).uniforms);
  const sd=mt.userData&&mt.userData.sampled;if(Array.isArray(sd))sd.forEach(add);}
 const isSrc=s=>typeof s==='string'&&(s.indexOf('data:')===0||/\.(webp|jpe?g|png|ktx2?)$/i.test(s)),
 hit=s=>{if(used.has(s))return true;if(s.indexOf('data:')===0)return false;for(const u of used)if(u.endsWith('/'+s)||u.endsWith(s))return true;return false;};
 for(const b in P){const F=P[b]||{};for(const f in F){const L=F[f]||{},srcs=Object.keys(L).map(k=>L[k]).filter(isSrc);if(srcs.length&&!srcs.some(hit))out.push({build:b,fam:f});}}
 return out;};
// The guards as the host's checks (core/host/95-host-probe.js appends them to every build's hostChecks and hostNegatives):
// the card guard, the attachment audit and the tree's one LOD key, each with a negative control that must fail.
// o.maxShare (.01): the share of audited cards that may float, or switch apart from their structure.
BIO.guardChecks=function(o){o=o||{};const mx=o.maxShare==null?.01:+o.maxShare,R=[];
 R.push({name:'library cards cut and held right (core card guard)',ok:!BIO.cardFaults.length,
  detail:BIO.cardFaults.length?BIO.cardFaults.slice(0,6).map(f=>f.slot+' ('+f.lib+') on '+f.item+': '+f.why).join('; '):'no card the guard refuses'});
 R.push({name:'library cards described by the page\'s pack (the card guard can judge them)',ok:!BIO.cardMute.length,
  detail:BIO.cardMute.length?BIO.cardMute.length+' slot(s) whose pack says nothing of the image (no "plants"): '+BIO.cardMute.slice(0,8).join(', ')+
   ': the build\'s pack writer drops the fields (use tools/textures/matlib_pack.py) or tex/pack.json predates them (rerun tools/textures/pack.py)':'every library card says what it is'});
 if(o.ground){const io=BIO.insideOut(o);R.push({name:'no mesh drawn inside out (faces wound toward the ground)',ok:!io.length,
  detail:io.length?io.slice(0,6).map(e=>e.name+' ('+Math.round(100*e.share)+'% of '+e.area+' m2 faces down above the ground)').join('; ')+': its profile or winding is reversed; from above it shows its unlit underside through a culled near side':'none'});}
 {const so=BIO.sootItems(o),dn=[...new Set((so.dark||[]).map(e=>e.name+' ('+e.dark+')'))],note=dn.length?'; declared dark: '+dn.slice(0,6).join(', '):'';
  R.push({name:'no lit item drawn under soot (an unmapped tint under 2% linear albedo)',ok:!so.length,
  detail:(so.length?so.slice(0,6).map(e=>e.name+' ('+(100*e.lum).toFixed(2)+'%)').join('; ')+': it draws as a black cut-out; lift its tint or give it a map, or declare it dark ({dark: why})':'none')+note});}
 /* under the verify harness (window.__kpackLater) the pack guard runs last of its universal asserts, after every preset view: here, as
    the page loads, a station has not yet grown what its views reach (tools/harness.py PACKED_JS) */
 if(!(typeof window!=='undefined'&&window.__kpackLater&&!o.packNow)){const pu=BIO.packUnsampled(o);R.push({name:'every packed texture family is sampled (no texture packed for nothing)',ok:!pu.length,
  detail:pu.length?pu.slice(0,8).map(e=>e.build+'/'+e.fam).join(', ')+': the pack adds it but no live material\'s map or uniform takes it':'none'});}
 const a=BIO.attachAudit(o),fmt=x=>(100*x).toFixed(2)+'%',top=k=>Object.entries(a.byItem).filter(e=>e[1][k]).sort((x,y)=>y[1][k]-x[1][k]).slice(0,4).map(e=>e[0]+' '+e[1][k]+'/'+e[1].n).join(', ');
 if(a.note)R.push({name:'foliage held by its structure (core attach audit)',ok:true,detail:'not audited: '+a.note});
 else{R.push({name:'foliage held by its structure (core attach audit)',ok:a.share<=mx,
   detail:a.floating+' of '+a.audited+' cards above '+(a.drawn?'the drawn ':'')+'ground float ('+fmt(a.share)+', limit '+fmt(mx)+')'+(a.floating?': '+top('floating')+'; worst '+JSON.stringify(a.worst.slice(0,3)):'')});
  if(a.stemmed)R.push({name:'crowns held by their stems sit on their twigs (core attach audit, stem within '+(o.stemTol==null?.15:o.stemTol)+' m)',ok:a.stemFloat/a.stemmed<=mx,
   detail:a.stemFloat+' of '+a.stemmed+' stem-held clumps above ground miss every structure ('+fmt(a.stemFloat/a.stemmed)+', limit '+fmt(mx)+')'});
  R.push({name:'a tree\'s cards switch with their structure (one LOD key per tree)',ok:a.lodShare<=mx,
   detail:(a.paired?'':'no runtime LOD on these cards; ')+a.split+' in another chunk, '+a.outrange+' reaching past their structure, of '+(a.audited-a.floating)+' held ('+fmt(a.lodShare)+')'+(a.split+a.outrange?': '+top('split')+' '+top('outrange'):'')});}
 return R;};
BIO.guardNegatives=function(o){o=o||{};const mx=o.maxShare==null?.01:+o.maxShare,R=[];
 const fake={userData:{card:{base:'top',once:true}}};
 R.push({name:'a library fern on a frond with no base',failed:!!cardWhy(fake,{lib:'card.fern',plants:1,anchor:'bottom'}),detail:'the card guard on a made-up slot'});
 R.push({name:'a one-plant card cut into a sheet\'s cells',failed:!!cardWhy({userData:{card:{kind:'clump'},cells:true}},{lib:'card.broadleaf',plants:1,anchor:'center'}),detail:'the card guard on a made-up slot'});
 /* the disc stands 2 m over the highest ground AS DRAWN under it (a metre grid), the height BIO.insideOut measures against
    (2026-12-01: placed 2 m over the defined ground at the origin, batteredisle's plug, drawn rock, stood higher than the disc, and on
    shighlands' Shumar the ground climbs more than 2 m across it, so the probe never counted it and the negative passed) */
 {const T=BIO.host.THREE;if(T&&o.ground){const g=new T.PlaneGeometry(4,4);g.rotateX(Math.PI/2);const fk=new T.Mesh(g,new T.MeshLambertMaterial()),gd=BIO.drawnGround(o.ground);
  let gy=-Infinity;for(let x=-2;x<=2;x++)for(let z=-2;z<=2;z++){const y=gd(x,z);if(isFinite(y))gy=Math.max(gy,y);}fk.position.set(0,(isFinite(gy)?gy:0)+2,0);
  R.push({name:'a made-up disc 2 m up, wound toward the ground',failed:BIO.insideOut({ground:o.ground,meshes:[fk]}).length===1,detail:'the inside-out probe'});}}
 {const T=BIO.host.THREE;if(T){const sm=new T.InstancedMesh(new T.PlaneGeometry(1,1),new T.MeshLambertMaterial(),1),c=new T.Color(0x161618).convertSRGBToLinear();   /* as BIO.put stores it */
  sm.instanceColor=new T.InstancedBufferAttribute(new Float32Array([c.r,c.g,c.b]),3);sm.material.userData.bio={kind:'item',key:'sail'};
  R.push({name:'a made-up sail tinted 0x161618, unmapped',failed:BIO.sootItems({meshes:[sm]}).length===1,detail:'the soot guard'});}}
 R.push({name:'a made-up packed family nothing samples',failed:BIO.packUnsampled({packs:{neg:{rockColumns:{lib:'rock.x',map:'tex/neg.albedo.webp'}}},meshes:[]}).length===1,detail:'the unsampled-pack guard'});
 const a=BIO.attachAudit(Object.assign({},o,{offset:[0,6,0]}));
 if(!a.note)R.push({name:'every card lifted 6 m off its branch',failed:a.share>mx,detail:a.floating+' of '+a.audited+' float'});
 /* the stem negative needs stem-held clumps the audit judges at 0.4 m: lifted 6 m, every low shrub on the ground counts, so a.stemmed
    alone let pages whose stem-held clumps all stand under 2 m (highrift, siphon-pits, slabfields: 14 pages of Stage 8's verify) push a
    negative over none, which "failed" nothing (0 of 0). Nothing to lift: no negative, as the stem check itself is then not listed */
 /* ALONG A STEM (2026-12-01, Stage 8's verify: seouterwall's Mirror Scarp): a clump on an upright rod (the thorn's canes) lifted along
    the rod stays on it, so "0 of 16 miss". The clumps are also pushed 0.4 m sideways; the negative fails as it must when either move
    loses them (a twig lies along at most one of the two) */
 if(!a.note&&a.stemmed){const s=BIO.attachAudit(Object.assign({},o,{offset:[0,.4,0]}));
  if(s.stemmed){const miss=x=>x.stemmed&&x.stemFloat/x.stemmed>mx;let f=miss(s),d=s.stemFloat+' of '+s.stemmed+' miss';
   if(!f){const w=BIO.attachAudit(Object.assign({},o,{offset:[.4,0,0]}));f=miss(w);d+='; pushed 0.4 m sideways '+w.stemFloat+' of '+w.stemmed;}
   R.push({name:'every stem-held clump lifted 0.4 m off its twig',failed:f,detail:d});}}
 const b=BIO.attachAudit(Object.assign({},o,{rangeK:4}));
 if(!b.note&&b.paired>0)R.push({name:'every card reaching four times its range',failed:b.lodShare>mx,detail:(b.split+b.outrange)+' of '+(b.audited-b.floating)+' switch apart'});
 return R;};
// a baked mesh's label for one instance (its row: a raycast's instanceId): its own (BIO.put's extra.label) or the item's
BIO.instLabel=function(m,i){const L=m&&m.userData&&m.userData.instLabels;
 if(L&&i!=null&&i>=0&&i<L.idx.length)return L.names[L.idx[i]];return m&&m.userData?m.userData.inspectLabel||null:null;};

// ---------------------------------------------------------------- dynamic instances (sedesert-1)
// A biome's moving things (fauna) are InstancedMeshes it updates itself every
// frame through BIO.tick; the core makes the mesh, charges it, and adds it to
// the scene at once (it is not a store, so it needs no bake). The mesh names the kit current when it is made
// (userData.kit, which BIO.export({kit}) filters by; B7, 2026-10-26: a kit need not set it itself).
BIO.dynamic=function(name,geo,mat,count,opt){opt=opt||{};const T=BIO.host.THREE,scene=BIO.host.scene;if(!scene)throw new Error('BIO.dynamic: no scene');
 const g=geo.index?geo.toNonIndexed():geo,im=new T.InstancedMesh(g,mat,count);
 im.frustumCulled=false;im.userData.biome=true;im.userData.inspectLabel=opt.label||name;im.name='biome:'+name;im.instanceMatrix.setUsage(T.DynamicDrawUsage);im.userData.kit=BIO.kitName||'';
 scene.add(im);BIO.baked.push(im);BIO.tally(g.attributes.position.count/3*count,count,1);
 if(BIO.host.tags)BIO._tagDynamic(name,im,opt);
 if(opt.motion)im.userData.motion=opt.motion;
 return im;};
// opt.motion (2026-10-16, biomes/GODOT.md "Motion"): how the export bakes this mesh's motion, {hz, loop, fade, period}:
// period(i) -> seconds, instance i's exact period when its pose repeats (a walker's loop), else 0 for a loop of `loop`
// seconds. The kit's tick must pose it as a pure function of the clock (BIO.WIND.t, or the t its tick is given).
// BIO.motion(im, opt) sets it on a mesh made otherwise (or later, when the periods are known after the mesh)
BIO.motion=function(im,opt){im.userData.motion=Object.assign(im.userData.motion||{},opt||{});return im;};
BIO.tick=function(fn){BIO.host.ticks(fn);};

// ---------------------------------------------------------------- core/tags: what a kit places, as records
// With BIO.init({tags}) (a KTAGS registry, or a build name: the core makes KTAGS.create({build}) at first use and
// makes it KTAGS.page), every item a kit puts is ONE record of core/tags, an item set (core/tags/README.md, "Item
// sets"; PROPOSAL.md, Decisions 5): class flora, life or feature, key the item's name, tags the kit's (biome, its
// TAGS, the species' or plant's harvest...). Its instances are not copied: the set's table reads the item's own
// instance matrices (the store until bake, the baked meshes after), so instance i of 'flora_00012' is
// 'flora_00012#i', at its matrix's position, with the uid KTAGS.uid(class, key, that position). A volume a kit
// registers (BIO.register, or the host's REGISTER calling BIO.record: a tree, a log, a herd) is a plain record.
// Without tags none of this runs and nothing is stored.
// The registry is made at first use, so core/tags may load after the host's BIO.init (a kit's build.py lists it among the
// 50s): a volume registered before it loads waits in _pending (with the kit current then), an item's set is made at
// its next put (its table reads the item's whole store, so it misses nothing). Bake says so if it never loaded.
let _pending=[];
BIO.tagReg=function(){const h=BIO.host;if(!h||!h.tags)return null;if(typeof h.tags==='object')return h.tags;
 const K=typeof KTAGS!=='undefined'?KTAGS:null;
 if(!K||!K.VOCAB)return null;
 const T=K.create({build:typeof h.tags==='string'?h.tags:'biome'});if(!K.page)K.page=T;h.tags=T;
 const P=_pending;_pending=[];P.forEach(q=>q.dyn?BIO._tagDynamic.apply(null,q.dyn):_record(T,q.o,q.kit));return T;};
BIO._tagCheck=function(){if(BIO.host&&BIO.host.tags&&!BIO.tagReg())BIO.err('BIO.init({tags}): core/tags is not loaded (list 08-core-rand.js and core/tags in build.py)');};
// the core's rule for an item's class: an animal (an anim material, a path in aP0, or put by a fauna pass) is life;
// a stone (BIO.MINERAL) a feature; everything else flora. BIO.def's opt.cls overrides it
BIO.MINERAL=/^(boulder[A-Z]?|stone|hoodoo|bead|mound|chimney)$/;
const _isAnim=(def)=>{const b=def.mat&&def.mat.userData&&def.mat.userData.bio;return !!(b&&b.kind==='anim')||!!(def.attrs&&def.attrs.indexOf('aP0')>=0);};
// what the kit says about an item or a key: its species (speciesOfItem, byKey, SPECIES), plant (plantOfItem, PLANTS) or
// animal (FAUNA, by key: the item's name or the volume's key)
function _kitInfo(kit,item,key){const R=BIO.kits[kit],api=R&&R.api;if(!api)return {api:null,S:null,P:null,pk:null,animal:false};let S=null,P=null,pk=null,animal=false;
 const fauna=k=>{const f=Array.isArray(api.FAUNA)?api.FAUNA.find(f=>f&&f.key===k)||null:null;if(f)animal=true;return f;};
 try{if(item!=null){if(api.speciesOfItem)S=api.speciesOfItem(item)||null;if(!S&&api.plantOfItem)P=api.plantOfItem(item)||null;if(!S&&!P)S=fauna(item);}
  if(key!=null&&!S){S=(api.byKey&&api.byKey[key])||(Array.isArray(api.SPECIES)?api.SPECIES.find(s=>s&&s.key===key):null)||fauna(key)||null;}}catch(e){}
 if(P&&api.PLANTS)for(const k in api.PLANTS)if(api.PLANTS[k]===P){pk=k;break;}
 return {api,S,P,pk,animal};}
// the tags: biome (the kit), the kit's TAGS, the species' or plant's own (harvest, Köppen...), then the given ones
function _tagsOf(kit,T,info,extra){const t={biome:kit||T.build};const add=o=>{if(o&&typeof o==='object')for(const k in o)if(o[k]!==undefined&&typeof o[k]!=='function')t[k]=o[k];};
 add(info.api&&info.api.TAGS);const F=info.S||info.P;if(F)add(F.tags);add(extra);return t;}
// a set's table over the item's instance matrices: before bake the item's store, after it the baked meshes (an inverse
// map from set index to mesh and row, made on first use after each bake)
function _itemTable(R,name,def){
 const where=i=>{const n0=def.n0||0;if(i>=n0){const it=R.items[name];return {a:it.m.a,o:(i-n0)*16};}
  if(!def.inv||def.inv.n!==n0){const part=new Uint16Array(n0),row=new Uint32Array(n0);
   def.parts.forEach((p,k)=>{for(let j=0;j<p.n;j++){const s=p.idx?p.idx[j]:p.base+j;part[s]=k;row[s]=j;}});def.inv={n:n0,part,row};}
  return {a:def.parts[def.inv.part[i]].im.instanceMatrix.array,o:def.inv.row[i]*16};};
 return _matTable(()=>(def.n0||0)+(R.items[name]?R.items[name].count:0),where,def);}
// the table every set shares: position, ry (three's YXZ yaw of the matrix) and the unit geometry's box scaled
function _matTable(count,where,def){
 const ext=()=>{if(!def.ext){const g=def.geo;if(!g.boundingBox)g.computeBoundingBox();const b=g.boundingBox;def.ext=[b.max.x-b.min.x,b.max.y-b.min.y,b.max.z-b.min.z];}return def.ext;};
 return {get n(){return count();},
  pos(i,out){const w=where(i),a=w.a,o=w.o;out=out||[];out[0]=a[o+12];out[1]=a[o+13];out[2]=a[o+14];return out;},
  ry(i){const w=where(i);return Math.atan2(w.a[w.o+8],w.a[w.o+10]);},
  size(i,out){const w=where(i),a=w.a,o=w.o,e=ext();out=out||[];
   out[0]=Math.hypot(a[o],a[o+1],a[o+2])*e[0];out[1]=Math.hypot(a[o+8],a[o+9],a[o+10])*e[2];out[2]=Math.hypot(a[o+4],a[o+5],a[o+6])*e[1];return out;}};}
function _setRecord(T,name,def,kit,dyn){const info=_kitInfo(kit,name,null),F=info.S||info.P;
 const cls=def.cls||(dyn||info.animal||_isAnim(def)||/\/fauna$/.test(BIO.cur||'')?'life':BIO.MINERAL.test(name)?'feature':'flora');
 const kind=def.kind||(cls==='feature'?'rock':info.S&&info.S.key?info.S.key:info.pk||name);
 return {'class':cls,kind,key:name,name:F&&F.name?F.name:def.label,at:[0,0,0],tags:_tagsOf(kit,T,info,def.tags),frag:'core/biome'};}
BIO._tagItem=function(name,def,kit){const T=BIO.tagReg();if(!T)return;const R=BIO.kits[kit];
 def.parts=def.parts||[];
 try{def.set=T.addSet(_setRecord(T,name,def,kit,false),_itemTable(R,name,def));}catch(e){def.set=false;BIO.err('core/tags: item '+name+': '+e.message);}};
BIO._tagDynamic=function(name,im,opt,kit){const T=BIO.tagReg();if(kit==null)kit=BIO.kitName||'';if(!T){_pending.push({dyn:[name,im,opt,kit]});return;}
 const def={geo:im.geometry,mat:im.material,label:opt.label||name,cls:opt.cls||null,kind:opt.kind||null,tags:opt.tags||null,attrs:null};
 const A=im.instanceMatrix.array;
 try{const set=T.addSet(_setRecord(T,name,def,kit,true),_matTable(()=>im.count,i=>({a:A,o:i*16}),def));
  im.userData.krator=set.id;im.krator={set:set.id,idx:null,base:0};}catch(e){BIO.err('core/tags: dynamic '+name+': '+e.message);}};
// a registered volume (BIO.register, or a host's REGISTER: {name, key, kind, x, y, z, r, h, tags}) as a record:
// a tree, a stand or a log is flora, a herd or flock (kind 'fauna') life, a species key the kit knows flora, the
// rest (springs, thermals, the map) a feature. Once per object: BIO.register and the REGISTER it calls may both send it
const _recorded=typeof WeakSet!=='undefined'?new WeakSet():null;
BIO.record=function(o){if(!BIO.host||!BIO.host.tags||!o||typeof o!=='object')return null;if(_recorded){if(_recorded.has(o))return null;_recorded.add(o);}
 const T=BIO.tagReg(),kit=BIO.kitName||'';if(!T){_pending.push({o,kit});return null;}return _record(T,o,kit);};
// A host's own cls that is not a core/tags class (sedesert's carve patches: cls 'carve') becomes the kind of a feature.
function _record(T,o,kit){const info=_kitInfo(kit,null,o.key),given=o.cls||o['class'],known=given&&KTAGS.VOCAB.classes.indexOf(given)>=0,k=o.kind||(given&&!known?given:null);
 const cls=known?given:(k==='fauna'||info.animal?'life':(k==='tree'||k==='stand'||k==='log'||k==='flora'||info.S)?'flora':'feature');
 const rec={'class':cls,kind:cls==='life'?(o.key||o.name||null):(info.S&&info.S.key)||k||null,key:o.key!=null?o.key:(o.name||null),name:o.name||null,
  at:[o.x||0,o.y||0,o.z||0],tags:_tagsOf(kit,T,info,o.tags),frag:'core/biome'};
 if(o.r!=null){rec.r=o.r;if(o.h!=null)rec.h=o.h;}
 try{return T.add(rec);}catch(e){BIO.err('core/tags: register '+(o.name||o.key)+': '+e.message);return null;}}
// for an exporter: the records a baked mesh draws, by its row: {set, n, uid32(j), index(j)} or null
BIO.recordsOf=function(m){const T=BIO.tagReg(),k=m&&m.krator;if(!T||!k)return null;const set=T.get(k.set);if(!set)return null;
 const h=[KTAGS.str32(set['class']),KTAGS.str32(set.key)],A=m.instanceMatrix.array;
 return {set:set.id,record:set,n:m.count,index:j=>k.idx?k.idx[j]:k.base+j,uid32:j=>KTAGS.uid32(h[0],h[1],A[j*16+12],A[j*16+13],A[j*16+14])};};

Object.assign(BIO.fn,{qEuler,qFacing,qUp});
})();

// ================================================================= GEOMETRY ENGINE (forked from kits/post-apoc/src/30-geo.js)
// Every primitive is merged into a bucket per material key, in WORLD space, with vertex colours and UVs in world metres
// over TILE[key]. Local frame of a building: origin at the plot centre on the ground, +z the front, x right, y up.
// CM is the running matrix (site placement x sub-frames); W(x,y,z,ry,fn) enters a sub-frame.
// Additions for the tents and the salamanders: psurf() (a parametric sheet: sagging cloth, pyramid faces, twin peaks),
// lathe() (a surface of revolution: yurts, bell tents, domes), tube() (a skin along a curve with an elliptical section),
// per-vertex colour (a geometry's own `color` attribute multiplies the tint) and the cut-away and flutter attributes.
let GB={};                       // material key -> bucket {p,n,u,c,i, f?(flutter), k?(cut), w?(flicker)}
let GTARGET=GB;
const CMS=[new THREE.Matrix4()];let CM=CMS[0];
function pushM(m){CMS.push(CM.clone().multiply(m));CM=CMS[CMS.length-1];}
function popM(){CMS.pop();CM=CMS[CMS.length-1];}
const _e=new THREE.Euler();
function TF(x,y,z,ry,rx,rz){const m=new THREE.Matrix4();const q=new THREE.Quaternion().setFromEuler(_e.set(rx||0,ry||0,rz||0,'YXZ'));m.compose(new THREE.Vector3(x||0,y||0,z||0),q,new THREE.Vector3(1,1,1));return m;}
function W(x,y,z,ry,fn){pushM(TF(x,y,z,ry));try{fn();}finally{popM();}}
function WX(x,y,z,ry,rx,rz,fn){pushM(TF(x,y,z,ry,rx,rz));try{fn();}finally{popM();}}
function resetCM(m){CMS.length=0;CMS.push(m||new THREE.Matrix4());CM=CMS[0];}
// bounding boxes per placed site (world space)
const SBS=[];let SB=null;
function sbBegin(){const b={mn:[1e9,1e9,1e9],mx:[-1e9,-1e9,-1e9]};SBS.push(b);SB=b;return b;}
function sbEnd(){const b=SBS.pop();SB=SBS.length?SBS[SBS.length-1]:null;if(SB){for(let k=0;k<3;k++){SB.mn[k]=Math.min(SB.mn[k],b.mn[k]);SB.mx[k]=Math.max(SB.mx[k],b.mx[k]);}}return b;}
const _v=new THREE.Vector3(),_n=new THREE.Vector3(),_nm=new THREE.Matrix3(),_mm=new THREE.Matrix4(),_WC=new THREE.Color(1,1,1),_vc=new THREE.Color();
/* CLOTH FLUTTER: whoever draws a loose cloth (a flag, a valance, a ribbon) sets CLOTHW, a rule (p, out): p the vertex in CM's
   frame, out the flutter vector in that frame (0 where pinned). Unset = taut (the covers themselves). */
const _lp=new THREE.Vector3(),_fl=new THREE.Vector3(),_cm3=new THREE.Matrix3();
let CLOTHW=null;
function withCloth(rule,fn){const keep=CLOTHW;CLOTHW=rule;try{fn();}finally{CLOTHW=keep;}}
function clothFlag(len,amp){amp=amp||.18;return (p,out)=>{const t=Math.pow(clamp(Math.abs(p.x)/Math.max(.2,len),0,1.3),1.2)*amp;out.set(0,t*.15,t);};}   // pinned at x = 0 (the pole)
function clothHang(drop,amp){amp=amp||.08;return (p,out)=>{const t=Math.pow(clamp(-p.y/Math.max(.1,drop),0,1.2),1.3)*amp;out.set(t*.3,0,t);};}   // pinned at y = 0 (the top edge)
/* CUT-AWAY: the tent the current geometry belongs to (place() sets it for a def with cut:true): [cx, cz, baseY, on] */
let CUTC=[0,0,0,0];
/* SMOKES and HALOS: smoke sources and lit points (fires, lamps), recorded while building, for 93-anim.js and 91n-night.js */
let SMOKES=[],HALOS=[],HALOKEY=new Set();
function smokeAt(x,y,z,o){if(GTARGET!==GB)return;o=o||{};const p=new THREE.Vector3(x,y,z).applyMatrix4(CM);SMOKES.push({x:p.x,y:p.y,z:p.z,r:o.r||.25,kind:o.kind||'fire'});}
function haloAt(x,y,z,hex,big){if(GTARGET!==GB)return;const p=new THREE.Vector3(x,y,z).applyMatrix4(CM);const k=Math.round(p.x/.6)+','+Math.round(p.y/.6)+','+Math.round(p.z/.6);if(HALOKEY.has(k))return;HALOKEY.add(k);
 const c=hc(hex||0xffb060);HALOS.push({x:p.x,y:p.y,z:p.z,r:c.r,g:c.g,b:c.b,big:!!big});}
function halosReset(){HALOS=[];HALOKEY=new Set();}
let GSTAT={tris:0};
/* THE SEATING RULE (ASSET-PACK-QUALITY-PLAN.md idea 4; tools/check_coplanar.py audits every exported kit for it): no two faces
   of a building share a plane, and none lies on its ground. A wall goes PART_SEAT into its floor and its ceiling (partSpan),
   a layer laid on a face (a frieze, a band, a tile panel, a sign) stands PART_SEAT off it (partLift), and a floor stands
   PART_SEAT above its ground (y = 0) or goes into it. New code draws by it; old code moves to it piece by piece as the audit's
   baseline names them, each move a geometry change to rebuild and check (core/engine/fingerprint.py reads "moved"). */
const PART_SEAT=0.012;
function partSpan(y0,y1){return[y0-PART_SEAT,y1+PART_SEAT];}   // a wall's run, from into its floor to into its ceiling
function partLift(d){return d+PART_SEAT;}                       // a layer's offset off the face it is laid on
/* THE EXPORT FORM (GODOT-LOOK-PLAN.md section 13; README.md, "The export form"). Geometry a game engine wants and a page
   does not: off unless a host calls setForm() before the world is built, so no page's geometry moves and the fingerprint
   stays as it was. With it on:
     chamfer  box() draws the chamfered box: its own 24 vertices, each moved a bevel's width in along its face, with twelve
              edge strips and eight corner triangles stitched between them: 44 triangles and no new vertex. The strips keep
              the faces' normals, so they shade as a rounded edge. chamfer(mk) -> the bevel in metres for a material key
              (0: a plain box); a box thinner than four bevels on any side stays plain
     jitter   0..1: a building out of true. Its walls lean in (a batter of half a degree to a degree and a half) and the
              whole stands a little off plumb, by a hash of where it stands (core/rand). Applied to the vertices as they
              are emitted, after the record and its box are taken, so no record, walk box or door moves
     fields   every bucket carries aForm, three numbers a vertex: its height above the building's base (metres; -1 outside
              any building), 1 (a place for baked occlusion, which nothing here bakes yet), and 1 on a chamfered box's
              vertices, 0 elsewhere (they sit on an arris) */
const FORM={chamfer:null,jitter:0,fields:false};let FORM_ROOT=null;
function setForm(o){o=o||{};FORM.chamfer=typeof o.chamfer==='number'?(()=>o.chamfer):typeof o.chamfer==='function'?o.chamfer:null;FORM.jitter=o.jitter==null?0:+o.jitter;FORM.fields=!!o.fields;return FORM;}
/* place() calls these round a building it draws at the top level: the frame the height and the lean are measured in */
function formRoot(){if(!(FORM.jitter||FORM.fields))return null;const keep=FORM_ROOT;const e=CM.elements;
 const h=KRAND.hash(0x0f0a,Math.round(e[12]*4),Math.round(e[13]*4),Math.round(e[14]*4));
 const u=k=>KRAND.unit(KRAND.hash(0x0f0b,h,k));
 FORM_ROOT={inv:new THREE.Matrix4().copy(CM).invert(),m:new THREE.Matrix4().copy(CM),
  batter:Math.tan((.5+u(1))*PI/180)*FORM.jitter,leanX:(u(2)-.5)*.012*FORM.jitter,leanZ:(u(3)-.5)*.012*FORM.jitter};return keep;}
function formRootEnd(keep){FORM_ROOT=keep;}
/* where smoke rises and where a wall stains, as plain records for an exporter (section 13): the smoke sources smokeAt()
   noted and the sill of every window a placement record holds (36-def.js windowAt). reg: REG; smokes: SMOKES.
   -> [{kind:'smoke', at:[x,y,z], r, source} | {kind:'sill', at:[x,y,z], yaw, w, key}] */
function formMarks(reg,smokes){const out=[];
 for(const s of smokes||[])out.push({kind:'smoke',at:[s.x,s.y,s.z],r:s.r,source:s.kind});
 for(const r of reg||[])for(const w of r.windows||[])out.push({kind:'sill',at:[w.wx,w.wy+(w.sill||0),w.wz],yaw:w.yaw,w:w.w,key:r.key});
 return out;}
const _fv=new THREE.Vector3();
/* the chamfered box, w by h by d metres, bevel bv, as a UNIT box to be drawn through the plain box's own scaled matrix:
   BoxGeometry's 24 vertices in its order, each moved in along its face by the bevel's share of that side; 12 face
   triangles, 24 of edge strips, 8 corners. On its face's own axis a vertex keeps the plain box's coordinate (half a unit)
   and goes through the same matrix, so a face lands where the plain box's does, to the bit: a slab that lay in the
   ground's plane still does (a chamfered box built in metres took another path through the arithmetic and flickered
   against the terrain: seen in Godot, 2026-11-24). Cached by the three shares */
const _GCH={};
function gboxCh(w,h,d,bv){const fr=[bv/w,bv/h,bv/d],key=fr.map(v=>Math.round(v*1e5)).join('_');if(_GCH[key])return _GCH[key];
 const src=new THREE.BoxGeometry(1,1,1),P=src.attributes.position.array.slice(),N=src.attributes.normal.array,n=24;
 const corner=new Int8Array(n*3);   /* which corner a vertex is (the signs of its place), before it moves */
 for(let i=0;i<n;i++)for(let k=0;k<3;k++){const sg=P[i*3+k]>0?1:-1;corner[i*3+k]=sg;if(Math.abs(N[i*3+k])<.5)P[i*3+k]-=sg*fr[k];}
 const idx=Array.from(src.index.array);
 const at=(sx,sy,sz,axis)=>{for(let i=0;i<n;i++)if(corner[i*3]===sx&&corner[i*3+1]===sy&&corner[i*3+2]===sz&&Math.abs(N[i*3+axis])>.5)return i;return -1;};
 const tri=(a,b,c,ox,oy,oz)=>{   /* wound so that it faces away from the centre, toward (ox, oy, oz) */
  const ux=P[b*3]-P[a*3],uy=P[b*3+1]-P[a*3+1],uz=P[b*3+2]-P[a*3+2],vx=P[c*3]-P[a*3],vy=P[c*3+1]-P[a*3+1],vz=P[c*3+2]-P[a*3+2];
  const nx=uy*vz-uz*vy,ny=uz*vx-ux*vz,nz=ux*vy-uy*vx;if(nx*ox+ny*oy+nz*oz>=0)idx.push(a,b,c);else idx.push(a,c,b);};
 const S=[-1,1];
 /* an edge runs along one axis, where two faces meet: a strip between the two faces' vertices at its two ends */
 for(let ax=0;ax<3;ax++){const b1=(ax+1)%3,b2=(ax+2)%3;for(const s1 of S)for(const s2 of S){
  const sg=t=>{const q=[0,0,0];q[ax]=t;q[b1]=s1;q[b2]=s2;return q;};
  const a0=at(...sg(-1),b1),a1=at(...sg(1),b1),c0=at(...sg(-1),b2),c1=at(...sg(1),b2);const o=[0,0,0];o[b1]=s1;o[b2]=s2;
  tri(a0,a1,c1,o[0],o[1],o[2]);tri(a0,c1,c0,o[0],o[1],o[2]);}}
 for(const sx of S)for(const sy of S)for(const sz of S)tri(at(sx,sy,sz,0),at(sx,sy,sz,1),at(sx,sy,sz,2),sx,sy,sz);
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));g.setAttribute('normal',new THREE.Float32BufferAttribute(N.slice(),3));
 g.setAttribute('uv',new THREE.Float32BufferAttribute(src.attributes.uv.array.slice(),2));g.setIndex(idx);g.userData.arris=1;
 return _GCH[key]=g;}
/* emit a base geometry through matrix lm (local to CM). uvm: undefined = world box projection; {su,sv} = the geometry's own UVs
   scaled. A geometry with its own `color` attribute multiplies the tint per vertex (the salamanders' markings). */
/* a building's alternative takes, set per building by place() (36-def.js) from a hash of its seed, variant and place, so
   they draw nothing from the stream. A kit fills the tables in a fragment of its own (31-alt-takes.js; core/engine/README.md):
     GABLE_ALT_K  key -> its other take, drawn when the building's GABLE_ALT is set (the Islanders' gable sheets)
     MAT_VAR      key -> its list of materials (materials.json families), indexed by the building's MAT_ALT, the first
                  entry the usual material (repeats weight it); the library mode only, and only when the second is a MAT */
let GABLE_ALT=0;const GABLE_ALT_K={};
let MAT_ALT=0;const MAT_VAR={};
/* PLOT-BASE GROUNDING (K2/M4, GRAPHICS-TERRAIN-PROPOSAL.md 12d): a wall, post or plinth standing on its plot darkens toward
   its foot, BASE_AO.lo at the ground to 1 at BASE_AO.band metres up, baked into the vertex colour (no shader, so Godot's
   import takes it as it is). box(), cyl() and a vertical beam() whose foot is on the plot (PLOT_Y, the plot's ground,
   set by place(); within 6 cm, the frame upright) are drawn in two: the band, ramped, and the rest above it, untouched, so
   the ramp ends at the band and does not stretch up a 3 m wall. Flat pieces (a slab, a floor: lower than 0.6 of their
   narrowest side), glass, glow, water, unlit (basic) materials and the cut-away's cloth keys are left as they were.
   A kit turns it off with BASE_AO=null before it builds. */
let BASE_AO={lo:.72,band:.30};let PLOT_Y=null,AO_ON=0;
const AO_SKIP={glass:1,glow:1,water:1};
function aoKey(mk){if(!BASE_AO||PLOT_Y===null||AO_SKIP[mk]||SV_CUT[mk])return false;const m=MAT[mk];return !(m&&m.isMeshBasicMaterial);}
/* JOINTS (M4 "corner and joint darkening is baked per vertex by the builders"): the ramp's base is whatever the piece stands on,
   its plot or a slab the same building drew before it (a floor, a deck, a platform: a flat box, SLABS), so a wall on an upper
   floor or a post on a deck darkens at its joint as one on the ground does. aoGrounded sets AO_BASE to that surface. */
let AO_BASE=0,SLABS=[];
function aoGrounded(x,y,z){const e=CM.elements,sy=Math.hypot(e[4],e[5],e[6]);if(!(sy>0)||e[5]/sy<.999)return false;
 const wx=e[0]*x+e[4]*y+e[8]*z+e[12],wy=e[1]*x+e[5]*y+e[9]*z+e[13],wz=e[2]*x+e[6]*y+e[10]*z+e[14];
 if(Math.abs(wy-PLOT_Y)<.06){AO_BASE=PLOT_Y;return true;}
 for(let i=SLABS.length-1;i>=0;i--){const s=SLABS[i];if(Math.abs(wy-s[4])<.06&&wx>=s[0]&&wx<=s[1]&&wz>=s[2]&&wz<=s[3]){AO_BASE=s[4];return true;}}
 return false;}
/* a flat box drawn inside a plot is a slab others may stand on: its world box (the turned corners' bounds) and top */
function aoSlab(x,y,z,w,h,d,ry){if(PLOT_Y===null||!BASE_AO)return;const m=TF(x,y,z,ry),v=new THREE.Vector3();let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9,top=-1e9;
 for(const[a,b]of[[-w/2,-d/2],[w/2,-d/2],[w/2,d/2],[-w/2,d/2]]){v.set(a,h,b).applyMatrix4(m).applyMatrix4(CM);x0=Math.min(x0,v.x);x1=Math.max(x1,v.x);z0=Math.min(z0,v.z);z1=Math.max(z1,v.z);top=Math.max(top,v.y);}
 SLABS.push([x0,x1,z0,z1,top]);}
function aoRun(fn){AO_ON=1;try{fn();}finally{AO_ON=0;}}
function aoF(wy){const t=(wy-AO_BASE)/BASE_AO.band;return t>=1?1:BASE_AO.lo+(1-BASE_AO.lo)*(t>0?t:0);}
function emit(mk,geo,lm,col,uvm){if(GABLE_ALT&&GABLE_ALT_K[mk])mk=GABLE_ALT_K[mk];if(MAT_ALT&&MAT_VAR[mk]&&MAT[MAT_VAR[mk][1]]){const v=MAT_VAR[mk];mk=v[MAT_ALT%v.length];}_mm.copy(CM);if(lm)_mm.multiply(lm);
 let a1=0;if(mk==='glow')a1=geo.type==='ConeGeometry'?1:geo.type==='SphereGeometry'?.45:.25;
 const b=GTARGET[mk]||(GTARGET[mk]={p:[],n:[],u:[],c:[],i:[]});
 if(!b.f&&SV_CLOTH[mk])b.f=[];if(!b.k&&SV_CUT[mk])b.k=[];if(!b.w&&mk==='glow')b.w=[];if(!b.x&&FORM.fields){b.x=[];for(let q=b.p.length/3;q>0;q--)b.x.push(-1,1,0);}if(b.f&&CLOTHW)_cm3.setFromMatrix4(CM);
 const Pa=geo.attributes.position,Na=geo.attributes.normal,Ua=geo.attributes.uv,Ca=geo.attributes.color,I=geo.index;const base=b.p.length/3;_nm.getNormalMatrix(_mm);
 const c=col===undefined||col===null?_WC:(typeof col==='number'?hc(col):col);const ts=1/(TILE[mk]||1);
 for(let i=0;i<Pa.count;i++){_v.fromBufferAttribute(Pa,i).applyMatrix4(_mm);_n.fromBufferAttribute(Na,i).applyMatrix3(_nm).normalize();
  b.p.push(_v.x,_v.y,_v.z);b.n.push(_n.x,_n.y,_n.z);
  if(AO_ON){const f=aoF(_v.y);if(Ca)b.c.push(c.r*Ca.getX(i)*f,c.g*Ca.getY(i)*f,c.b*Ca.getZ(i)*f);else b.c.push(c.r*f,c.g*f,c.b*f);}
  else if(Ca)b.c.push(c.r*Ca.getX(i),c.g*Ca.getY(i),c.b*Ca.getZ(i));else b.c.push(c.r,c.g,c.b);
  if(b.f){if(CLOTHW){_lp.fromBufferAttribute(Pa,i);if(lm)_lp.applyMatrix4(lm);CLOTHW(_lp,_fl);_fl.applyMatrix3(_cm3);b.f.push(_fl.x,_fl.y,_fl.z);}else b.f.push(0,0,0);}
  if(b.k)b.k.push(CUTC[0],CUTC[1],CUTC[2],CUTC[3]);
  if(b.w)b.w.push(a1);
  if(uvm&&Ua){if(uvm.cylCap&&Math.abs(Na.getY(i))>.5)b.u.push(_v.x*ts,_v.z*ts);else b.u.push(Ua.getX(i)*uvm.su,Ua.getY(i)*uvm.sv);}
  else{const ax=Math.abs(_n.x),ay=Math.abs(_n.y),az=Math.abs(_n.z);if(ay>=ax&&ay>=az)b.u.push(_v.x*ts,_v.z*ts);else if(ax>az)b.u.push(_v.z*ts,_v.y*ts);else b.u.push(_v.x*ts,_v.y*ts);}
  if(FORM_ROOT){_fv.copy(_v).applyMatrix4(FORM_ROOT.inv);if(b.x)b.x.push(_fv.y,1,geo.userData&&geo.userData.arris?1:0);
   if(FORM.jitter){const hy=Math.max(0,_fv.y);
    const jx=-_fv.x*Math.min(.2,FORM_ROOT.batter*hy/Math.max(1,Math.abs(_fv.x)))+FORM_ROOT.leanX*hy,jz=-_fv.z*Math.min(.2,FORM_ROOT.batter*hy/Math.max(1,Math.abs(_fv.z)))+FORM_ROOT.leanZ*hy;
    /* under a tenth of a millimetre a vertex is left as it was, to the bit: what lies on the ground keeps its place against the ground */
    if(Math.abs(jx)+Math.abs(jz)>1e-4){_fv.x+=jx;_fv.z+=jz;_fv.applyMatrix4(FORM_ROOT.m);const q=b.p.length-3;b.p[q]=_fv.x;b.p[q+1]=_fv.y;b.p[q+2]=_fv.z;}}}
  else if(b.x)b.x.push(-1,1,geo.userData&&geo.userData.arris?1:0);
  if(SB){if(_v.x<SB.mn[0])SB.mn[0]=_v.x;if(_v.y<SB.mn[1])SB.mn[1]=_v.y;if(_v.z<SB.mn[2])SB.mn[2]=_v.z;if(_v.x>SB.mx[0])SB.mx[0]=_v.x;if(_v.y>SB.mx[1])SB.mx[1]=_v.y;if(_v.z>SB.mx[2])SB.mx[2]=_v.z;}}
 if(I){for(let i=0;i<I.count;i++)b.i.push(base+I.getX(i));GSTAT.tris+=I.count/3;}else{for(let i=0;i<Pa.count;i++)b.i.push(base+i);GSTAT.tris+=Pa.count/3;}
 if(!isFinite(_v.x+_v.y+_v.z))reportErr('NaN vertex in bucket '+mk);}
// ---- base geometries (unit sized, cached)
const _G={};
function gbox(){return _G.box||(_G.box=new THREE.BoxGeometry(1,1,1));}
function gcyl(seg,open){const k='cyl'+seg+(open?'o':'');if(!_G[k]){const g=new THREE.CylinderGeometry(1,1,1,seg,1,!!open);g.translate(0,.5,0);_G[k]=g;}return _G[k];}
function gcone(seg){const k='cone'+seg;return _G[k]||(_G[k]=(()=>{const g=new THREE.ConeGeometry(1,1,seg,1);g.translate(0,.5,0);return g;})());}
function gfrus(seg,rt){const k='fr'+seg+'_'+rt.toFixed(3);return _G[k]||(_G[k]=(()=>{const g=new THREE.CylinderGeometry(rt,1,1,seg,1);g.translate(0,.5,0);return g;})());}
function gsph(seg){const k='sph'+(seg||12);return _G[k]||(_G[k]=new THREE.SphereGeometry(1,seg||12,Math.max(6,((seg||12)*2/3)|0)));}
function gtor(R,t,rs,ts){const k='tor'+R.toFixed(3)+'_'+t.toFixed(3)+'_'+(rs||6)+'_'+(ts||14);return _G[k]||(_G[k]=(()=>{const g=new THREE.TorusGeometry(R,t,rs||6,ts||14);g.rotateX(PI/2);return g;})());}
function gplane(){return _G.pl||(_G.pl=new THREE.PlaneGeometry(1,1));}
// ---- primitives. Boxes and cylinders are BASE-anchored: (x,y,z) is the middle of the underside.
/* HERO BEVELS (M4 "bevels are geometry", 2026-11-23): a kit names its masonry keys and their chamfer in BEVEL_KEYS (its
   31-alt-takes.js: BEVEL_KEYS.stoneP=.05) and box() draws those boxes with boxBevel(), axis-aligned ones at least 2.5
   chamfers thick on every side, until the page has spent BEVEL_BUDGET extra triangles (32 a box, more where the grounding
   band cuts it). BEVEL_STAT counts what was spent; the kit's sheet reports it. A grounded bevelled box keeps its base ramp:
   its triangles are cut at the band (clipY) so the darkening ends there, as a split box's does. */
const BEVEL_KEYS={};let BEVEL_BUDGET=60000;const BEVEL_STAT={boxes:0,extra:0,skipped:0};
function clipY(g,c){const P=g.attributes.position,N=g.attributes.normal,I=g.index?g.index.array:null,n=I?I.length:P.count,pos=[],nor=[],uv=[],idx=[];
 const V=k=>({x:P.getX(k),y:P.getY(k),z:P.getZ(k),nx:N.getX(k),ny:N.getY(k),nz:N.getZ(k)});
 const cut=(a,b)=>{const t=(c-a.y)/(b.y-a.y);return {x:a.x+(b.x-a.x)*t,y:c,z:a.z+(b.z-a.z)*t,nx:a.nx,ny:a.ny,nz:a.nz};};
 for(let t=0;t<n;t+=3){const T=[V(I?I[t]:t),V(I?I[t+1]:t+1),V(I?I[t+2]:t+2)];
  for(const below of[true,false]){const poly=[];for(let i=0;i<3;i++){const a=T[i],b=T[(i+1)%3],ia=below?a.y<=c:a.y>=c,ib=below?b.y<=c:b.y>=c;
    if(ia)poly.push(a);if(ia!==ib)poly.push(cut(a,b));}
   for(let i=1;i+1<poly.length;i++)for(const q of[poly[0],poly[i],poly[i+1]]){idx.push(pos.length/3);pos.push(q.x,q.y,q.z);nor.push(q.nx,q.ny,q.nz);uv.push(0,0);}}}
 return mkGeo(pos,nor,uv,idx);}
function bevelBox(mk,x,y,z,w,h,d,col,ry){const e=Math.min(BEVEL_KEYS[mk],.45*Math.min(w,h,d));
 const grounded=h>=.12&&h>=.6*Math.min(w,d)&&aoKey(mk)&&aoGrounded(x,y,z),B=BASE_AO?BASE_AO.band:0;
 const k='bevc'+[w,h,d,e,grounded&&h>B*1.5?B:0].map(v=>v.toFixed(3)).join('_');
 const g=_G[k]||(_G[k]=grounded&&h>B*1.5?clipY(gbevel(w,h,d,e),-h/2+B):gbevel(w,h,d,e));
 const extra=(g.index?g.index.count:g.attributes.position.count)/3-12;
 BEVEL_STAT.boxes++;BEVEL_STAT.extra+=extra;
 const run=()=>emit(mk,g,TF(x,y+h/2,z,ry),col);if(grounded)aoRun(run);else run();}
function box(mk,x,y,z,w,h,d,col,ry,rx,rz){
 if(!rx&&!rz&&h<.6*Math.min(w,d)&&h>=.02&&aoKey(mk))aoSlab(x,y,z,w,h,d,ry);
 if(BEVEL_KEYS[mk]&&!rx&&!rz){if(Math.min(w,h,d)>=2.5*BEVEL_KEYS[mk]&&BEVEL_STAT.extra+40<=BEVEL_BUDGET)return bevelBox(mk,x,y,z,w,h,d,col,ry);BEVEL_STAT.skipped++;}
 if(!rx&&!rz&&h>=.12&&h>=.6*Math.min(w,d)&&aoKey(mk)&&aoGrounded(x,y,z)){const B=BASE_AO.band;   /* grounded: the band ramped, the rest above */
  if(h>B*1.5){aoRun(()=>boxRaw(mk,x,y,z,w,B,d,col,ry));boxRaw(mk,x,y+B,z,w,h-B,d,col,ry);}else aoRun(()=>boxRaw(mk,x,y,z,w,h,d,col,ry));return;}
 boxRaw(mk,x,y,z,w,h,d,col,ry,rx,rz);}
function boxRaw(mk,x,y,z,w,h,d,col,ry,rx,rz){const m=TF(x,y+h/2,z,ry,rx,rz);
 const bv=FORM.chamfer?+FORM.chamfer(mk):0;m.scale(new THREE.Vector3(w,h,d));
 emit(mk,bv>0&&Math.min(w,h,d)>=bv*4?gboxCh(w,h,d,bv):gbox(),m,col);}   /* the export form's chamfered box (GODOT-LOOK-PLAN 13) goes through the plain box's matrix; hero bevels (BEVEL_KEYS) are drawn by bevelBox above */
/* boxBevel(mat, x,y,z, w,h,d, bev, col, ry): box()'s base-anchored box with every edge chamfered by bev metres (44 triangles
   to box()'s 12: six inset faces, twelve chamfer strips, eight corner triangles; flat normals, so the chamfers catch the
   light). For near-tier plinths, piers and lintels where the budget allows (K2, GRAPHICS-TERRAIN-PROPOSAL.md 12d); the
   chamfer is clamped to 0.45 of the smallest side. Its foot grounds like a box's (no split: the ramp runs to its top
   when it is under the band, else it is left as it is). */
function gbevel(w,h,d,e){const k='bev'+[w,h,d,e].map(v=>v.toFixed(3)).join('_');if(_G[k])return _G[k];
 const H=[w/2,h/2,d/2],pos=[],nor=[],uv=[],idx=[];
 const put=(pts,n)=>{const b=pos.length/3,l=Math.hypot(n[0],n[1],n[2]);for(const p of pts){pos.push(p[0],p[1],p[2]);nor.push(n[0]/l,n[1]/l,n[2]/l);uv.push(0,0);}
  if(pts.length===4)idx.push(b,b+1,b+2,b,b+2,b+3);else idx.push(b,b+1,b+2);};
 const P=(i,vi,j,vj,k,vk)=>{const p=[0,0,0];p[i]=vi;p[j]=vj;p[k]=vk;return p;};
 for(let i=0;i<3;i++){const j=(i+1)%3,k=(i+2)%3,J=H[j]-e,K=H[k]-e;
  for(const s of[-1,1]){const n=[0,0,0];n[i]=s;put([P(i,s*H[i],j,-J,k,-K),P(i,s*H[i],j,J,k,-K),P(i,s*H[i],j,J,k,K),P(i,s*H[i],j,-J,k,K)],n);   /* face */
   for(const t of[-1,1]){const m=[0,0,0];m[i]=s;m[j]=t;   /* the chamfer between face i and face j, along k */
    put([P(i,s*H[i],j,t*J,k,-K),P(i,s*H[i],j,t*J,k,K),P(i,s*(H[i]-e),j,t*H[j],k,K),P(i,s*(H[i]-e),j,t*H[j],k,-K)],m);}}}
 for(const sx of[-1,1])for(const sy of[-1,1])for(const sz of[-1,1])   /* the corner triangles */
  put([[sx*H[0],sy*(H[1]-e),sz*(H[2]-e)],[sx*(H[0]-e),sy*H[1],sz*(H[2]-e)],[sx*(H[0]-e),sy*(H[1]-e),sz*H[2]]],[sx,sy,sz]);
 return (_G[k]=fixWind(mkGeo(pos,nor,uv,idx)));}
function boxBevel(mk,x,y,z,w,h,d,bev,col,ry){const e=Math.max(0,Math.min(bev==null?.04:bev,.45*Math.min(w,h,d)));
 if(!(e>1e-4))return box(mk,x,y,z,w,h,d,col,ry);
 const run=()=>emit(mk,gbevel(w,h,d,e),TF(x,y+h/2,z,ry),col);
 if(aoKey(mk)&&h<=BASE_AO.band*1.5&&aoGrounded(x,y,z))aoRun(run);else run();}
// cyl(mat, x,y,z, r,h, colour, seg, rTop, wrap): vertical, base at y. wrap: own UVs (u round, v up) so a pattern follows the surface
function cyl(mk,x,y,z,r,h,col,seg,rt,wrap){
 if(!wrap&&(rt==null||rt===r)&&h>=.12&&h>=1.2*r&&aoKey(mk)&&aoGrounded(x,y,z)){const B=BASE_AO.band;   /* a grounded post: see box() */
  if(h>B*1.5){aoRun(()=>cylRaw(mk,x,y,z,r,B,col,seg));cylRaw(mk,x,y+B,z,r,h-B,col,seg);}else aoRun(()=>cylRaw(mk,x,y,z,r,h,col,seg));return;}
 cylRaw(mk,x,y,z,r,h,col,seg,rt,wrap);}
function cylRaw(mk,x,y,z,r,h,col,seg,rt,wrap){seg=seg||14;const m=new THREE.Matrix4().compose(new THREE.Vector3(x,y,z),new THREE.Quaternion(),new THREE.Vector3(r,h,r));const tl=TILE[mk]||1;const rm=(rt!==undefined&&rt!==null)?(r+rt)*.5:r;const uv=wrap?{su:TAU*r/tl,sv:h/tl}:{su:Math.max(.02,TAU*rm/tl),sv:Math.max(.02,h/tl),cylCap:true};
 if(rt!==undefined&&rt!==null&&rt!==r)emit(mk,gfrus(seg,rt/r),m,col,uv);else emit(mk,gcyl(seg),m,col,uv);}
function cone(mk,x,y,z,r,h,col,seg){const tl=TILE[mk]||1;const m=new THREE.Matrix4().compose(new THREE.Vector3(x,y,z),new THREE.Quaternion(),new THREE.Vector3(r,h,r));emit(mk,gcone(seg||14),m,col,{su:Math.max(.02,TAU*r*.5/tl),sv:Math.max(.02,h/tl),cylCap:true});}
function sph(mk,x,y,z,r,col,sy,seg){const m=new THREE.Matrix4().compose(new THREE.Vector3(x,y,z),new THREE.Quaternion(),new THREE.Vector3(r,r*(sy||1),r));emit(mk,gsph(seg),m,col);}
function ellip(mk,x,y,z,rx,ry_,rz,col,yaw,seg){const m=TF(x,y,z,yaw||0);m.scale(new THREE.Vector3(rx,ry_,rz));emit(mk,gsph(seg),m,col);}
function ring(mk,x,y,z,R,t,col,ry,rx,rz,ts){emit(mk,gtor(R,t,6,ts||Math.max(10,Math.round(R*28))),TF(x,y,z,ry,rx,rz),col);}
// a beam/pole/pipe from point a to point b. round: cylinder of radius w, else square section w x w
const _up=new THREE.Vector3(0,1,0);
function beamQ(dir){const q=new THREE.Quaternion();
 // no-roll basis: X = up x dir, Z = X x dir (setFromUnitVectors leaves an arbitrary roll that turns walls into diamonds)
 if(Math.abs(dir.y)>.999){if(dir.y>0)q.identity();else q.setFromAxisAngle(new THREE.Vector3(1,0,0),PI);}
 else{const X=new THREE.Vector3().crossVectors(_up,dir).normalize();const Z=new THREE.Vector3().crossVectors(X,dir).normalize();q.setFromRotationMatrix(new THREE.Matrix4().makeBasis(X,dir,Z));}return q;}
function beam(mk,a,b,w,col,round,seg,w2){const dx=b[0]-a[0],dy=b[1]-a[1],dz=b[2]-a[2];const L=Math.hypot(dx,dy,dz);if(L<1e-6)return;
 if(dy/L>.9999&&(w2===undefined||w2===w)&&L>=.12&&L>=(round?1.2:.6)*w&&aoKey(mk)&&aoGrounded(a[0],a[1],a[2])){const B=BASE_AO.band;   /* a grounded post: see box() */
  if(L>B*1.5){const m=[a[0]+dx*B/L,a[1]+B,a[2]+dz*B/L];aoRun(()=>beamRaw(mk,a,m,w,col,round,seg,w2));beamRaw(mk,m,b,w,col,round,seg,w2);}
  else aoRun(()=>beamRaw(mk,a,b,w,col,round,seg,w2));return;}
 beamRaw(mk,a,b,w,col,round,seg,w2);}
function beamRaw(mk,a,b,w,col,round,seg,w2){const dx=b[0]-a[0],dy=b[1]-a[1],dz=b[2]-a[2];const L=Math.hypot(dx,dy,dz);if(L<1e-6)return;
 const dir=new THREE.Vector3(dx/L,dy/L,dz/L);const q=beamQ(dir);const m=new THREE.Matrix4();
 if(round){m.compose(new THREE.Vector3(a[0],a[1],a[2]),q,new THREE.Vector3(w,L,w));emit(mk,w2!==undefined&&w2!==w?gfrus(seg||8,w2/w):gcyl(seg||8),m,col);}
 else{m.compose(new THREE.Vector3((a[0]+b[0])/2,(a[1]+b[1])/2,(a[2]+b[2])/2),q,new THREE.Vector3(w,L,w2===undefined?w:w2));
  const d2=w2===undefined?w:w2,bv=FORM.chamfer?+FORM.chamfer(mk):0;   /* a square beam takes the export form's chamfer as a box does */
  emit(mk,bv>0&&Math.min(w,L,d2)>=bv*4?gboxCh(w,L,d2,bv):gbox(),m,col);}}
function pole(mk,a,b,r,col,seg){beam(mk,a,b,r,col,true,seg||8);}
// a sheet spanning two edges: p0->p1 one edge, p0->p2 the other; thickness th along the normal
function plane4(mk,p0,p1,p2,th,col){
 const e1=new THREE.Vector3(p1[0]-p0[0],p1[1]-p0[1],p1[2]-p0[2]),e2=new THREE.Vector3(p2[0]-p0[0],p2[1]-p0[1],p2[2]-p0[2]);
 const L1=e1.length(),L2=e2.length();if(L1<1e-6||L2<1e-6)return;const X=e1.clone().normalize();const Nn=new THREE.Vector3().crossVectors(X,e2).normalize();const Zc=new THREE.Vector3().crossVectors(X,Nn).normalize();
 const q=new THREE.Quaternion().setFromRotationMatrix(new THREE.Matrix4().makeBasis(X,Nn,Zc));
 const mid=new THREE.Vector3(p0[0],p0[1],p0[2]).addScaledVector(e1,.5).addScaledVector(e2,.5);
 const m=new THREE.Matrix4().compose(mid,q,new THREE.Vector3(L1,th,e2.dot(Zc)));emit(mk,gbox(),m,col);}
// flat single quad: centre, size, rotations (two-sided if the material is)
function quad(mk,x,y,z,w,h,col,ry,rx,rz){const m=TF(x,y,z,ry,rx,rz);m.scale(new THREE.Vector3(w,h,1));emit(mk,gplane(),m,col,{su:w/(TILE[mk]||1),sv:h/(TILE[mk]||1)});}
// custom geometry: make every triangle's winding agree with its stated normal
function fixWind(g){const P=g.attributes.position,N=g.attributes.normal,I=g.index.array;const a=new THREE.Vector3(),b=new THREE.Vector3(),c=new THREE.Vector3(),n=new THREE.Vector3();
 for(let t=0;t<I.length;t+=3){a.fromBufferAttribute(P,I[t]);b.fromBufferAttribute(P,I[t+1]);c.fromBufferAttribute(P,I[t+2]);n.crossVectors(b.sub(a),c.sub(a));
  const nx=N.getX(I[t])+N.getX(I[t+1])+N.getX(I[t+2]),ny=N.getY(I[t])+N.getY(I[t+1])+N.getY(I[t+2]),nz=N.getZ(I[t])+N.getZ(I[t+1])+N.getZ(I[t+2]);if(n.x*nx+n.y*ny+n.z*nz<0){const k=I[t+1];I[t+1]=I[t+2];I[t+2]=k;}}return g;}
function mkGeo(pos,nor,uv,idx,colr){const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setAttribute('normal',new THREE.Float32BufferAttribute(nor,3));
 if(uv)g.setAttribute('uv',new THREE.Float32BufferAttribute(uv,2));if(colr)g.setAttribute('color',new THREE.Float32BufferAttribute(colr,3));g.setIndex(idx);return g;}
// convex polygon (local points [x,y,z], counter-clockwise seen from the front)
function poly(mk,pts,col,dbl){const a=pts[0],b=pts[1],c=pts[2];const n=new THREE.Vector3().crossVectors(new THREE.Vector3(b[0]-a[0],b[1]-a[1],b[2]-a[2]),new THREE.Vector3(c[0]-a[0],c[1]-a[1],c[2]-a[2])).normalize();
 const pos=[],nor=[],idx=[];for(const p of pts){pos.push(p[0],p[1],p[2]);nor.push(n.x,n.y,n.z);}for(let i=1;i<pts.length-1;i++)idx.push(0,i,i+1);
 emit(mk,fixWind(mkGeo(pos,nor,null,idx)),null,col);if(dbl)poly(mk,pts.slice().reverse(),col,false);}
// prism from a convex outline (x,z points, ccw seen from above) extruded from y0 to y1
function prism(mk,pts,y0,y1,col){const n=pts.length,tl=TILE[mk]||1;const pos=[],nor=[],uv=[],idx=[];let arc=0;
 for(let i=0;i<n;i++){const a=pts[i],b=pts[(i+1)%n];const dx=b[0]-a[0],dz=b[1]-a[1];const L=Math.hypot(dx,dz)||1;const nx=dz/L,nz=-dx/L;const s=pos.length/3;
  pos.push(a[0],y0,a[1],b[0],y0,b[1],b[0],y1,b[1],a[0],y1,a[1]);for(let k=0;k<4;k++)nor.push(nx,0,nz);
  const u0=arc/tl,u1=(arc+L)/tl,v0=y0/tl,v1=y1/tl;uv.push(u0,v0,u1,v0,u1,v1,u0,v1);arc+=L;idx.push(s,s+2,s+1,s,s+3,s+2);}
 for(const [y,ny] of [[y1,1],[y0,-1]]){const s=pos.length/3;for(const p of pts){pos.push(p[0],y,p[1]);nor.push(0,ny,0);uv.push(p[0]/tl,p[1]/tl);}for(let i=1;i<n-1;i++){if(ny>0)idx.push(s,s+i+1,s+i);else idx.push(s,s+i,s+i+1);}}
 emit(mk,fixWind(mkGeo(pos,nor,uv,idx)),null,col,{su:1,sv:1});}
// curved wall: a sector of a ring about (cx,cz), radii r0<r1, angles a0..a1 (x=cos a, z=sin a), y0..y1. Own UVs: u = arc length, v = height.
function sector(mk,cx,cz,r0,r1,a0,a1,y0,y1,col,seg){seg=seg||Math.max(2,Math.ceil(Math.abs(a1-a0)/(PI/18)));const tl=TILE[mk]||1;
 const pos=[],nor=[],uv=[],idx=[];const pt=(r,a,y)=>[cx+Math.cos(a)*r,y,cz+Math.sin(a)*r];
 function strip(r,face){const s0=pos.length/3;for(let i=0;i<=seg;i++){const a=a0+(a1-a0)*i/seg;const nx=Math.cos(a)*face,nz=Math.sin(a)*face;const u=Math.abs(a-a0)*r/tl;
  pos.push(...pt(r,a,y0),...pt(r,a,y1));nor.push(nx,0,nz,nx,0,nz);uv.push(u,y0/tl,u,y1/tl);}
  for(let i=0;i<seg;i++){const s=s0+i*2;idx.push(s,s+1,s+2,s+1,s+3,s+2);}}
 strip(r1,1);strip(r0,-1);
 for(const [y,ny] of [[y1,1],[y0,-1]]){const s0=pos.length/3;for(let i=0;i<=seg;i++){const a=a0+(a1-a0)*i/seg;const p0=pt(r0,a,y),p1=pt(r1,a,y);pos.push(...p0,...p1);nor.push(0,ny,0,0,ny,0);uv.push(p0[0]/tl,p0[2]/tl,p1[0]/tl,p1[2]/tl);}
  for(let i=0;i<seg;i++){const s=s0+i*2;idx.push(s,s+1,s+2,s+1,s+3,s+2);}}
 for(const [a,f] of [[a0,-1],[a1,1]]){const s=pos.length/3;const sg=(a1>a0)?1:-1;const nx=-Math.sin(a)*f*sg,nz=Math.cos(a)*f*sg;pos.push(...pt(r0,a,y0),...pt(r1,a,y0),...pt(r1,a,y1),...pt(r0,a,y1));for(let k=0;k<4;k++)nor.push(nx,0,nz);uv.push(0,y0/tl,(r1-r0)/tl,y0/tl,(r1-r0)/tl,y1/tl,0,y1/tl);
  idx.push(s,s+1,s+2,s,s+2,s+3);}
 emit(mk,fixWind(mkGeo(pos,nor,uv,idx)),null,col,{su:1,sv:1});}
/* ---------------------------------------------------------------- PSURF: a parametric sheet
   psurf(mk, f(u,v) -> [x,y,z], nu, nv, col, o): a grid of (nu+1) x (nv+1) points over u,v in 0..1 in the local frame.
   Normals by central differences; UVs are ARC LENGTHS (metres along u at that v, along v at that u) over TILE, so a
   weave or a pattern keeps its size across a sagging, converging cloth. o.colf(u,v) -> THREE.Color multiplies the
   tint per vertex; o.uvf(u,v) -> [s,t] in metres replaces the arc-length UVs; o.flip reverses the facing (for a single-sided material); o.up makes every normal point up (a ramp, a floor). */
function psurf(mk,f,nu,nv,col,o){o=o||{};const P=[];for(let j=0;j<=nv;j++)for(let i=0;i<=nu;i++)P.push(f(i/nu,j/nv));
 const id=(i,j)=>j*(nu+1)+i,tl=TILE[mk]||1,pos=[],nor=[],uv=[],idx=[],cl=o.colf?[]:null;
 const sub=(a,b)=>[a[0]-b[0],a[1]-b[1],a[2]-b[2]],len=a=>Math.hypot(a[0],a[1],a[2]);
 const U=new Float64Array((nu+1)*(nv+1)),V=new Float64Array((nu+1)*(nv+1));
 for(let j=0;j<=nv;j++)for(let i=1;i<=nu;i++)U[id(i,j)]=U[id(i-1,j)]+len(sub(P[id(i,j)],P[id(i-1,j)]));
 for(let i=0;i<=nu;i++)for(let j=1;j<=nv;j++)V[id(i,j)]=V[id(i,j-1)]+len(sub(P[id(i,j)],P[id(i,j-1)]));
 for(let j=0;j<=nv;j++)for(let i=0;i<=nu;i++){const p=P[id(i,j)];pos.push(p[0],p[1],p[2]);
  const du=sub(P[id(Math.min(nu,i+1),j)],P[id(Math.max(0,i-1),j)]),dv=sub(P[id(i,Math.min(nv,j+1))],P[id(i,Math.max(0,j-1))]);
  let n=[du[1]*dv[2]-du[2]*dv[1],du[2]*dv[0]-du[0]*dv[2],du[0]*dv[1]-du[1]*dv[0]];let L=len(n);
  if(L<1e-9){const dv2=sub(P[id(i,Math.min(nv,j+2))],P[id(i,Math.max(0,j-2))]),du2=sub(P[id(Math.min(nu,i+2),j)],P[id(Math.max(0,i-2),j)]);n=[du2[1]*dv2[2]-du2[2]*dv2[1],du2[2]*dv2[0]-du2[0]*dv2[2],du2[0]*dv2[1]-du2[1]*dv2[0]];L=len(n);
   /* a row that has shrunk to one point (a lathe's pole: S3-84a) has no normal of its own, and a zero one shaded the cap black:
      take o.pole, the axis, turned to the side the next row's grid normal faces */
   if(L<1e-9&&o.pole){const jn=j===0?Math.min(nv,1):j-1,a=sub(P[id(Math.min(nu,i+1),jn)],P[id(Math.max(0,i-1),jn)]),c=sub(P[id(i,Math.min(nv,jn+1))],P[id(i,Math.max(0,jn-1))]);
    const s=o.pole[0]*(a[1]*c[2]-a[2]*c[1])+o.pole[1]*(a[2]*c[0]-a[0]*c[2])+o.pole[2]*(a[0]*c[1]-a[1]*c[0]);if(s!==0){n=s>0?o.pole.slice():o.pole.map(x=>-x);L=len(n);}}
   L=L||1;}
  if(o.flip)L=-L;if(o.up&&n[1]/L<0)L=-L;nor.push(n[0]/L,n[1]/L,n[2]/L);
  if(o.uvf){const q=o.uvf(i/nu,j/nv);uv.push(q[0]/tl,q[1]/tl);}else uv.push(U[id(i,j)]/tl,V[id(i,j)]/tl);
  if(cl){const c=o.colf(i/nu,j/nv);cl.push(c.r,c.g,c.b);}}
 for(let j=0;j<nv;j++)for(let i=0;i<nu;i++){const a=id(i,j),b=id(i+1,j),c=id(i+1,j+1),d=id(i,j+1);idx.push(a,b,c,a,c,d);}
 emit(mk,fixWind(mkGeo(pos,nor,uv,idx,cl)),null,col,{su:1,sv:1});}
/* LATHE: a surface of revolution about the local y axis at (cx,cz). prof: [[r,y],...] from the bottom up; a0..a1 the sweep
   (default the whole turn; a part sweep makes a door gap). u is arc length at the profile's widest radius (a pattern band
   keeps its size round the wall), v the length along the profile. */
function lathe(mk,cx,cz,prof,seg,col,o){o=o||{};const a0=o.a0||0,a1=o.a1===undefined?TAU:o.a1;const n=prof.length;let rmax=0;for(const q of prof)rmax=Math.max(rmax,q[0]);
 const sv=[0];for(let j=1;j<n;j++)sv.push(sv[j-1]+Math.hypot(prof[j][0]-prof[j-1][0],prof[j][1]-prof[j-1][1]));
 /* facing: away from the axis (and up) by default; o.inward faces the axis (a lining, a court facade). The raw grid faces
    (-dy, dr) in (radial, up) for a sweep of increasing angle: flip it when that points the wrong way. */
 const dr=prof[n-1][0]-prof[0][0],dy=prof[n-1][1]-prof[0][1];
 const flip=((a1>a0)?1:-1)*(-dy*(o.inward?-1:1)+.5*dr)<0;
 /* UVs. A wall (radius nearly constant) keeps arc length round the ring. A ROOF (the profile closes in toward the axis)
    is unrolled like a cut cone: a point at slant distance s from the apex and angle a lands at s*(cos ka, sin ka) with
    k = r/s at the eave, so the pattern keeps its size and does not shear. Arc length per ring sheared it into a spiral
    (the chief's celestial lining, 2026-10-05); the price is one radial seam at a = a0. */
 const r0=prof[0][0],rn=prof[n-1][0],isRoof=o.uv!=='arc'&&(o.uv==='cone'||(Math.abs(rn-r0)>.35*Math.max(r0,rn)));
 let uvf=null;if(isRoof){const top=r0>rn,Lt=sv[n-1],sAt=v=>{const t=v*(n-1),j=Math.min(n-2,Math.floor(t)),f=t-j,a=sv[j]+(sv[j+1]-sv[j])*f;return top?Lt-a:a;};
  const rBase=top?r0:rn,sBase=Lt+(top?rn:r0)*Lt/Math.max(.01,Math.abs(r0-rn)),k=Math.min(1,rBase/Math.max(.01,sBase)),off=(top?rn:r0)*Lt/Math.max(.01,Math.abs(r0-rn));
  uvf=(u,v)=>{const s0=sAt(v)+off,a=(a1-a0)*u;return [s0*Math.cos(k*a),s0*Math.sin(k*a)];};}
 psurf(mk,(u,v)=>{const a=a0+(a1-a0)*u;const t=v*(n-1),j=Math.min(n-2,Math.floor(t)),f=t-j;const r=prof[j][0]+(prof[j+1][0]-prof[j][0])*f,y=prof[j][1]+(prof[j+1][1]-prof[j][1])*f;
  return [cx+Math.cos(a)*r,y,cz+Math.sin(a)*r];},seg,(n-1)*(o.sub||1),col,{colf:o.colf,flip:o.flip?!flip:flip,uvf,pole:[0,1,0]});
 return {rmax,len:sv[n-1]};}
/* TUBE: a skin along a centre curve. c(t) -> [x,y,z], t in 0..1; rad(t) -> [half-width, half-height]; the section is an
   ellipse in the plane across the curve, with the curve's up as close to +y as the curve allows. Caps close the ends
   (o.caps). o.colf(t, a) colours each vertex (a: the angle round the section, 0 at the top). */
function tube(mk,c,rad,nt,ns,col,o){o=o||{};const pts=[],T=[],Nn=[],B=[];for(let i=0;i<=nt;i++)pts.push(c(i/nt));
 for(let i=0;i<=nt;i++){const a=pts[Math.max(0,i-1)],b=pts[Math.min(nt,i+1)];const t=new THREE.Vector3(b[0]-a[0],b[1]-a[1],b[2]-a[2]).normalize();T.push(t);
  let side=new THREE.Vector3().crossVectors(_up,t);if(side.lengthSq()<1e-6)side.set(1,0,0);side.normalize();const up=new THREE.Vector3().crossVectors(t,side).normalize();B.push(side);Nn.push(up);}
 psurf(mk,(u,v)=>{const i=Math.round(v*nt),p=pts[i],r=rad(v),ang=u*TAU;const s=Math.sin(ang)*r[0],h=Math.cos(ang)*r[1];
  return [p[0]+B[i].x*s+Nn[i].x*h,p[1]+B[i].y*s+Nn[i].y*h,p[2]+B[i].z*s+Nn[i].z*h];},ns,nt,col,{colf:o.colf?(u,v)=>o.colf(v,u*TAU):null,flip:!o.flip});   // the raw grid faces in: flip it out
 if(o.caps){for(const [i,sg] of [[0,-1],[nt,1]]){const r=rad(i/nt);if(r[0]<.004)continue;const p=pts[i];const ring=[];for(let k=0;k<ns;k++){const ang=k/ns*TAU;const s=Math.sin(ang)*r[0],h=Math.cos(ang)*r[1];ring.push([p[0]+B[i].x*s+Nn[i].x*h,p[1]+B[i].y*s+Nn[i].y*h,p[2]+B[i].z*s+Nn[i].z*h]);}
  const pos=[p[0],p[1],p[2]],nor=[T[i].x*sg,T[i].y*sg,T[i].z*sg],idx=[];for(const q of ring){pos.push(q[0],q[1],q[2]);nor.push(T[i].x*sg,T[i].y*sg,T[i].z*sg);}
  for(let k=0;k<ns;k++)idx.push(0,1+k,1+(k+1)%ns);const cc=o.colf?o.colf(i/nt,PI*.5).clone():null;if(cc&&col&&col.isColor)cc.multiply(col);emit(mk,fixWind(mkGeo(pos,nor,null,idx)),null,cc||col);}}}
/* MEDALLION: a single-panel sheet (a med* key) mapped ONCE over a flat disc (o.round) or square of side `size`, lying at height y
   and turned o.ry; the image's top edge faces -z (the back of the frame). Lifted 1 cm against the floor it lies on. */
function medallion(mk,x,y,z,size,o){o=o||{};const h=size/2,pos=[],nor=[],uv=[],idx=[];
 if(o.round){const n=o.seg||48;pos.push(0,0,0);nor.push(0,1,0);uv.push(.5,.5);for(let i=0;i<=n;i++){const a=i/n*TAU,cx=Math.cos(a)*h,cz=Math.sin(a)*h;pos.push(cx,0,cz);nor.push(0,1,0);uv.push(.5+cx/size,.5-cz/size);}for(let i=1;i<=n;i++)idx.push(0,i+1,i);}
 else{for(const [cx,cz] of [[-h,-h],[h,-h],[h,h],[-h,h]]){pos.push(cx,0,cz);nor.push(0,1,0);uv.push(.5+cx/size,.5-cz/size);}idx.push(0,2,1,0,3,2);}
 emit(mk,fixWind(mkGeo(pos,nor,uv,idx)),TF(x,y+.01,z,o.ry||0),null,{su:1,sv:1});}
// a rope or cord along a polyline (thin round beams with a ball at each bend)
function cord(mk,pts,r,col){for(let i=0;i<pts.length-1;i++)beam(mk,pts[i],pts[i+1],r,col,true,5);}
// a sagging rope between two points (catenary-ish parabola), n segments
function sagRope(mk,a,b,sag,r,col,n){n=n||8;const P=[];for(let i=0;i<=n;i++){const t=i/n;P.push([lerp(a[0],b[0],t),lerp(a[1],b[1],t)-sag*4*t*(1-t),lerp(a[2],b[2],t)]);}cord(mk,P,r,col);return P;}
// ---- flush: turn buckets into meshes
function flushBuckets(buckets,parent,shadow){const out=[];for(const mk in buckets){const b=buckets[mk];if(!b.i.length)continue;const m=MAT[mk];if(!m){reportErr('no material for bucket '+mk);continue;}
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(b.p,3));g.setAttribute('normal',new THREE.Float32BufferAttribute(b.n,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(b.u,2));g.setAttribute('color',new THREE.Float32BufferAttribute(b.c,3));
 if(b.x)g.setAttribute('aForm',new THREE.Float32BufferAttribute(b.x,3));
 if(b.f)g.setAttribute('aFlut',new THREE.Float32BufferAttribute(b.f,3));if(b.k)g.setAttribute('aCut',new THREE.Float32BufferAttribute(b.k,4));if(b.w)g.setAttribute('aFlk',new THREE.Float32BufferAttribute(b.w,1));
 g.setIndex(b.p.length/3>65535?new THREE.Uint32BufferAttribute(b.i,1):new THREE.Uint16BufferAttribute(b.i,1));g.computeBoundingSphere();
 const mesh=new THREE.Mesh(g,m);mesh.userData.mk=mk;const pane=!!(m.userData.kglass&&m.transparent);if(mk==='glass'||mk==='water'||pane)mesh.renderOrder=2;   /* pane: core/door's glass (36o-open.js) */
 if(shadow&&mk!=='glass'&&mk!=='glow'&&mk!=='water'&&!pane){mesh.castShadow=true;mesh.receiveShadow=true;}
 parent.add(mesh);out.push(mesh);}return out;}

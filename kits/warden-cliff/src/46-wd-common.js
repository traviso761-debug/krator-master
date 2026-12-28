// prefix: wd
// ================================================================= THE WARDEN PIECES: what every drawing shares
// Drawing only: each piece's record (44-wd-plan.js) says where and how big. Everything here draws at the current origin.
//   wdPal(k)                 the palette (P) under a name a record's parameter does not shadow
//   wdSet(k, v)              a counter on the placed record (CURREC.wd), read by verify.py
//   wdRegister(parts, ox, oz) the record's parts into core/tags as children of the def's record, before the draw (not when dry)
//   wdBeds(C, x0, x1, z0, zf, ylo, yhi)  the cliff's beds (C, a wdCliffRec) inside a box: each bed set back from the face zf
//   wdRail(a, b, y, o)       a rail from a to b ([x, z]) on a floor at y: posts, top and mid rails, balusters (o.h, o.step, o.key,
//                            o.col, o.ends)
//   wdGav(x, y, z, s)        a blind gavaksa: a small horseshoe arch of half-width s, its dark recess, its finial
//   wdCCW(pts)               points counter-clockwise as prism() takes them
function wdPal(k){return P(k);}
function wdSet(k,v){if(!CURREC)return;(CURREC.wd||(CURREC.wd={}))[k]=v;}
function wdAdd(k,n){if(!CURREC)return;const o=CURREC.wd||(CURREC.wd={});o[k]=(o[k]||0)+(n==null?1:n);}
function wdRegister(parts,ox,oz){if(PLACE_DRY||!CURREC||!CURREC.tid||!SVTAGS)return 0;const M=CM.clone(),T=SVTAGS;let n=0;
 const at=(x,y,z)=>{const v=new THREE.Vector3(x+ox,y,z+oz).applyMatrix4(M);return [+v.x.toFixed(4),+v.y.toFixed(4),+v.z.toFixed(4)];};
 for(const p of parts){T.child(CURREC.tid,{'class':p.cls||'part',kind:p.kind,key:'wd-'+p.kind,name:CURREC.name+': '+p.name,at:at(p.at[0],p.at[1],p.at[2]),ry:CURREC.ry,size:p.size,
  tags:{culture:'warden',style:'warden',part:p.kind,role:p.role},frag:KIT.frag});n++;}
 wdSet('registered',n);return n;}
function wdCCW(pts){let a=0;for(let i=0;i<pts.length;i++){const p=pts[i],q=pts[(i+1)%pts.length];a+=p[0]*q[1]-q[0]*p[1];}return a>0?pts:pts.slice().reverse();}
function wdBeds(C,x0,x1,z0,zf,ylo,yhi){let n=0;for(const b of C.beds){const y0=Math.max(b.y0,ylo),y1=Math.min(b.y1,yhi);if(y1-y0<.02)continue;
 const zb=zf-b.set;if(zb-z0<.05)continue;box('cliff',(x0+x1)/2,y0,(z0+zb)/2,x1-x0,y1-y0,zb-z0,wdPal(b.dark?'cliffD':'cliff'));n++;}return n;}
function wdRail(a,b,y,o){o=o||{};const h=o.h==null?1.05:o.h,step=o.step==null?.3:o.step,k=o.key||'pole',col=()=>wdPal(o.col||k);
 const L=Math.hypot(b[0]-a[0],b[1]-a[1]);if(L<.05)return;const ux=(b[0]-a[0])/L,uz=(b[1]-a[1])/L;
 beam(k,[a[0],y+h,a[1]],[b[0],y+h,b[1]],(o.top == null ? .09 : o.top),col(),false);beam(k,[a[0],y+.12,a[1]],[b[0],y+.12,b[1]],.08,col(),false);
 if(o.mid)beam(k,[a[0],y+h*.55,a[1]],[b[0],y+h*.55,b[1]],.05,col(),false);
 const n=Math.max(1,Math.round(L/step));for(let i=o.ends?0:1;i<=(o.ends?n:n-1);i++){const t=i/n,x=a[0]+ux*L*t,z=a[1]+uz*L*t;
  if(o.post&&i%o.post===0)box(k,x,y,z,.12,h+.06,.12,col());else cyl(k,x,y+.12,z,(o.r == null ? .04 : o.r),h-.12,col(),6);}}
/* the horseshoe's points: half-width s about (cx, cy) in the x-y plane at z, from gap below the horizontal round over the top */
function wdShoePts(cx,cy,z,s,gap,n){const out=[];for(let i=0;i<=n;i++){const a=-gap+(Math.PI+2*gap)*i/n;out.push([cx+Math.cos(a)*s,cy+Math.sin(a)*s,z]);}return out;}
function wdGav(x,y,z,s){const cy=y+s*1.25,dk=wdPal('cave');
 box('plain',x,y,z-.06,s*1.7,s*2.2,.12,dk);
 const pts=wdShoePts(x,cy,z+.06,s,.45,9);for(let i=0;i<pts.length-1;i++)beam('sand',pts[i],pts[i+1],.12,wdPal('sand'),false);
 for(const sd of [-1,1]){const px=x+sd*Math.cos(.45)*s;box('sand',px,y,z+.02,.12,cy-Math.sin(.45)*s-y,.1,wdPal('sand'));}
 /* the kudu's tip over the crown */
 beam('sand',[x,cy+s,z+.06],[x,cy+s+s*.55,z+.03],.1,wdPal('sand'),true,5,.01);}

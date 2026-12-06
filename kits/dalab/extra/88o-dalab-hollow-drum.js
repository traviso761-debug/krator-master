/* ================================================================= DALAB: hollow N-gon drum body (PLAN-REVAMP.md D-R3)
   [draw]. dnDrumBody(item, x, y, z, r, h, c, o) draws a circular/polygonal Dalab drum wall:
   - With interiors off (!(VERN.cur && VERN.cur.hollow)): delegates to dnDrum(o.drumItem || 'dEarthDrumB', x, y, z, r, h, c)
     (one instanced cylinder, zero extra cost).
   - With interiors on: builds an N-facet ring (16 poor, 20 middle, 24 rich) of wall thickness t, tilted inward by batter k,
     splitting any facet intersected by o.cuts ([{ry, w, y0, y1}]) into side, sill, and lintel segments so every door and
     window opens cleanly into the drum room with zero dark backing voids, over an inner floor disc. */
function dnDrumSegments(r,h,o){o=o||{};
 const N=o.n||16,t=o.t==null?.3:o.t,k=o.k||0,cuts=o.cuts||[];
 const TAU0=Math.PI*2,halfA=Math.PI/N,rMid=(r-t/2)*Math.cos(halfA),cw=2*(r-t/2)*Math.sin(halfA)+.04;
 const segs=[];
 for(let f=0;f<N;f++){
  const af=f/N*TAU0,nx=Math.sin(af),nz=Math.cos(af),tx=Math.cos(af),tz=-Math.sin(af);
  const ops=[];
  for(const c of cuts){
   let da=((c.ry-af)%TAU0+TAU0)%TAU0;if(da>Math.PI)da-=TAU0;
   const uMid=da*r,hw=c.w/2+.03;
   const a=Math.max(-cw/2,uMid-hw),b=Math.min(cw/2,uMid+hw);
   if(b-a>.04)ops.push({a,b,y0:Math.max(0,c.y0||0),y1:Math.min(h,c.y1==null?h:c.y1)});
  }
  ops.sort((p,q)=>p.a-q.a);
  const emit=(u0,u1,ya,yb)=>{
   const len=u1-u0,hh=yb-ya;if(len<.03||hh<.03)return;
   const um=(u0+u1)/2,fMid=k?Math.max(0,Math.min(1,(ya+hh/2)/h)):0,rad=rMid-k*r*fMid;
   segs.push({x:nx*rad+tx*um,y:ya,z:nz*rad+tz*um,w:len,h:hh,d:t,ry:af,tilt:k?Math.atan(k*r/h):0});
  };
  let u=-cw/2;
  for(const op of ops){
   if(op.a>u)emit(u,op.a,0,h);
   const a=Math.max(u,op.a);
   if(op.b>a){if(op.y0>.02)emit(a,op.b,0,op.y0);if(op.y1<h-.02)emit(a,op.b,op.y1,h);}
   u=Math.max(u,op.b);
  }
  if(u<cw/2)emit(u,cw/2,0,h);
 }
 return segs;
}

function dnDrumBody(item,x,y,z,r,h,c,o){o=o||{};
 const C=typeof VERN!=='undefined'&&VERN.cur;
 if(!(C&&C.hollow)){
  dnDrum(o.drumItem||'dEarthDrumB',x,y,z,r,h,c);
  return null;
 }
 const t=o.t==null?.3:o.t,segs=dnDrumSegments(r,h,o);
 if(typeof VHOLLOW!=='undefined')VHOLLOW.bodies++;
 for(const s of segs){
  if(s.tilt){
   kput(item,[x+s.x,y+s.y+s.h/2,z+s.z],vQ(s.ry,-s.tilt,0),[s.w,s.h/Math.cos(s.tilt),s.d],c||null);
  }else{
   vB(item,x+s.x,y+s.y,z+s.z,s.w,s.h,s.d,s.ry,c||null);
  }
  if(typeof VHOLLOW!=='undefined')VHOLLOW.walls++;
 }
 if(o.floor!==false){
  dnDrum(o.floor||'dWoodDrum',x,y-.04,z,Math.max(.5,r-t+.03),.05,o.floorC||(typeof VPAL!=='undefined'?vC(VPAL.woodMid[0]).multiplyScalar(.82):null));
 }
 return segs;
}
if(typeof module!=='undefined')module.exports={dnDrumSegments,dnDrumBody};

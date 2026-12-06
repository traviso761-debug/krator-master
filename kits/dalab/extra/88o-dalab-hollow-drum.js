/* ================================================================= DALAB: hollow N-gon drum body & auto-drum matcher (PLAN-REVAMP.md D-R3)
   [draw]. dnDrumBody(item, x, y, z, r, h, c, o) draws a circular/polygonal Dalab drum wall:
   - With interiors off (!(VERN.cur && VERN.cur.hollow)): delegates to dnDrum(o.drumItem || 'dEarthDrumB', x, y, z, r, h, c)
     (one instanced cylinder, zero extra cost).
   - With interiors on: builds an N-facet ring (16 poor, 20 middle, 24 rich) of wall thickness t, tilted inward by batter k,
     splitting any facet intersected by o.cuts ([{ry, w, y0, y1}]) into side, sill, and lintel segments so every door and
     window opens cleanly into the drum room with zero dark backing voids, over an inner floor disc.
   - When 69e / 69e5 / 69e6 are present on the page, also matches fixed builders' dnDrum(...) / vpDrumB calls against
     C.ixItem.rooms circular rooms so every Dalab round house, rotunda, clinic, cryo-sanctum, and tholos hollows automatically. */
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

/* Auto-hollow matcher for fixed Dalab circular drum rooms when 69e + 69e5 + 69e6 are loaded */
if(typeof VERN!=='undefined'&&typeof vnHollowFlush==='function'&&typeof dnDrum==='function'){
 (function(){
  const DRUM_FLAT={
   dEarthDrum:'dEarth',dEarthDrumB:'dEarth',
   dStoneDrum:'vStone',dStoneDrumB:'vStone',
   dGlazeDrum:'dGlazeBox',dReliefDrum:'dRelief',
   dStaveDrum:'vWood',dWoodDrum:'vWood',
   dRenderDrum:'dRenderB',dRenderRDrum:'dRenderRB',
   dRustDrum:'vRustB',dPanelDrum:'vPanelB',
   vpDrumB:'vpBancoB',vpDrumS:'vStone'
  };
  function drumSpecs(item){
   if(!item)return[];
   if(item._dDrums)return item._dDrums;
   const out=[];
   for(const rm of(item.rooms||[])){
    const P=rm.poly;if(!P||P.length<8)continue;
    let cx=0,cz=0;for(const p of P){cx+=p[0];cz+=p[1];}cx/=P.length;cz/=P.length;
    const ri=Math.hypot(P[0][0]-cx,P[0][1]-cz);
    out.push({cx,cz,r:ri+.32,y:rm.y||0,h:rm.h||3.0});
   }
   return item._dDrums=out;
  }
  function tryCaptureDrum(drumItem,x,y,z,r,h,c){
   const C=VERN.cur;
   if(!C||!C.hollow||!C.ixItem||C._drumBusy)return false;
   const flat=DRUM_FLAT[drumItem];if(!flat)return false;
   if(h>=1.8&&r>=1.8){
    for(const S of drumSpecs(C.ixItem)){
     const ov=Math.min(y+h,S.y+S.h)-Math.max(y,S.y-.6);
     if(ov>=1.4&&Math.hypot(x-S.cx,z-S.cz)<.95&&Math.abs(r-S.r)<1.0){
      const list=C.drums||(C.drums=[]);
      if(!list.some(D=>Math.hypot(D.x-x,D.z-z)<.8&&Math.abs(D.y-y)<1.0)){
       list.push({
        item:flat,drumItem,x,y,z,r,h,c:c||null,
        t:Math.min(.42,Math.max(.28,r*.04)),
        k:/DrumB$/.test(drumItem)?.07:0,
        n:r>=8?24:r>=4.5?20:16,
        cuts:[],collars:[]
       });
       return true;
      }
     }
    }
   }
   if(h<1.65&&C.drums&&C.drums.length){
    for(const D of C.drums){
     if(Math.hypot(x-D.x,z-D.z)<.45&&Math.abs(r-D.r)<.28&&y>=D.y-.2&&y<D.y+D.h-.2){
      D.collars.push({item:flat,y:y-D.y,h,r,c:c||null});
      return true;
     }
    }
   }
   return false;
  }
  function hitDrum(x,y,z,maxOut){
   const C=VERN.cur;if(!C||!C.drums)return null;
   const hi=maxOut==null?.75:maxOut;
   for(const D of C.drums){
    const dr=Math.hypot(x-D.x,z-D.z)-D.r;
    if(y>=D.y-.38&&y<D.y+D.h&&dr>=-.75&&dr<hi)return D;
   }
   return null;
  }
  const _drum0=dnDrum;
  dnDrum=function(item,x,y,z,r,h,c){
   if(tryCaptureDrum(item,x,y,z,r,h,c))return;
   return _drum0.apply(this,arguments);
  };
  if(typeof vPst==='function'){
   const _pst0=vPst;
   vPst=function(item,x,y,z,r,h,c){
    if((item==='vpDrumB'||item==='vpDrumS')&&tryCaptureDrum(item,x,y,z,r,h,c))return;
    return _pst0.apply(this,arguments);
   };
  }
  const _door0=vnDoor,_win0=vnWin,_godWin0=typeof dnGodWin==='function'?dnGodWin:null;
  vnDoor=function(x,y,z,ry,w,h,frameItem,c,leafC,step){
   const D=hitDrum(x,y,z,1.65);if(!D)return _door0.apply(this,arguments);
   const a=Math.atan2(x-D.x,z-D.z);
   D.cuts.push({ry:a,w,y0:y-D.y,y1:y-D.y+h,door:true});
   frameItem=frameItem||'vWood';
   if(typeof IZDOOR!=='undefined'){
    const m=loc(x,z,0,-D.t/2,ry);
    IZDOOR.leaf(m[0],y,m[1],ry,w*.96,h-.04,.07,leafC||c);
   }
   const outD=Math.max(0,Math.hypot(x-D.x,z-D.z)-D.r);
   if(typeof vaThreshold==='function')vaThreshold(x,y,z,ry,w,outD+D.t+.25);
   for(const s of[-1,1]){const q=loc(x,z,s*(w/2+.09),.12,ry);vB(frameItem,q[0],y,q[1],.18,h+.18,.2,ry,c);}
   const p=loc(x,z,0,.12,ry);vB(frameItem,p[0],y+h+.06,p[1],w+.5,.2,.26,ry,c);
   if(typeof vnStoopLater==='function')vnStoopLater(x,y,z,ry,w,frameItem==='vStone'?'vStone':'vWood',c);
   if(typeof vLit==='function'&&vLit()&&typeof vnLamp==='function')vnLamp(x,y+h+.5,z,ry);
  };
  vnWin=function(x,y,z,ry,w,h,kind,frameItem,c,shutters){
   const D=hitDrum(x,y,z);if(!D)return _win0.apply(this,arguments);
   const a=Math.atan2(x-D.x,z-D.z);
   D.cuts.push({ry:a,w,y0:y-D.y,y1:y-D.y+h,door:false});
   const g=loc(x,z,0,.04-D.t/2,ry);
   if(kind==='lit')vB('vWinLit',g[0],y,g[1],w,h,.024,ry);
   else if(kind==='glass')vB(typeof KIT!=='undefined'&&KIT.defs&&KIT.defs.vWinClear?'vWinClear':'vWinGlass',g[0],y,g[1],w,h,.024,ry);
   if(kind==='shut'){const p=loc(x,z,0,.12,ry);for(let k=0;k<Math.round(h/.3);k++)vB('vWood',p[0],y+k*.3,p[1],w+.1,.26,.08,ry,c);}
   frameItem=frameItem||'vWood';
   const ph=loc(x,z,0,.156,ry),ps=loc(x,z,0,.164,ry);
   for(const s of[-1,1]){const q=loc(x,z,s*(w/2+.07),.148,ry);vB(frameItem,q[0],y-.08,q[1],.14,h+.16,.145,ry,c);}
   vB(frameItem,ph[0],y+h,ph[1],w+.3,.14,.165,ry,c);vB(frameItem,ps[0],y-.12,ps[1],w+.34,.12,.25,ry,c);
   if(kind==='glass'||kind==='lit'){
    const mv=loc(x,z,0,.04-D.t/2,ry);
    vB(frameItem,mv[0],y,mv[1],.06,h,.046,ry,c);vB(frameItem,mv[0],y+h*.5,mv[1],w,.06,.038,ry,c);
   }
   if(shutters){for(const s of[-1,1]){const q=loc(x,z,s*(w/2+.15+w*.22),.21,ry);kput('vWood',[q[0],y+h/2,q[1]],vQ(ry,0,0).multiply(qEuler(0,-s*.55,0)),[w*.48,h,.05],c||null);}}
  };
  if(_godWin0){
   dnGodWin=function(x,y,z,ry,w,h,frameItem,c){
    const D=hitDrum(x,y,z);
    if(!D)return _godWin0.apply(this,arguments);
    vnWin(x,y,z,ry,w,h,'glass',frameItem,c);
    const f=loc(x,z,0,.045-D.t/2,ry);
    vB('dGlow',f[0],y,f[1],w,h,.026,ry);vB('dGlowDay',f[0],y,f[1],w,h,.026,ry);
    const g=loc(x,z,0,.5,ry);kput('dGodHalo',[g[0],y+h/2,g[1]],vQ(ry,0,0),[w*2.4,h*2.2,1],null);
   };
  }
  if(typeof vpRoundWin==='function'){
   const _rw0=vpRoundWin;
   vpRoundWin=function(x,y,z,ry,r,c,lit){
    const D=hitDrum(x,y,z);
    if(!D)return _rw0.apply(this,arguments);
    D.cuts.push({ry:Math.atan2(x-D.x,z-D.z),w:r*2,y0:y-r-D.y,y1:y+r-D.y,door:false});
    const q=vQ(ry,0,0),a=loc(x,z,0,.14,ry),d=loc(x,z,0,-D.t/2,ry);
    kput('vpRingB',[a[0],y,a[1]],q,[r*1.25,r*1.25,r*1.25],c);
    kput(lit?'vpDiscLit':'vpDiscDark',[d[0],y,d[1]],q,[r*1.04,r*1.04,.08],null);
   };
  }
  function flushDrums(C){
   if(!C||!C.drums||!C.drums.length)return;
   const drums=C.drums;C.drums=null;C._drumBusy=true;
   try{
    for(const D of drums){
     dnDrumBody(D.item,D.x,D.y,D.z,D.r,D.h,D.c,{n:D.n,t:D.t,k:D.k,cuts:D.cuts,drumItem:D.drumItem});
     for(const col of D.collars){
      const segs=dnDrumSegments(col.r,D.h,{n:D.n,t:.06,k:D.k,cuts:D.cuts});
      for(const s of segs){
       const ya=Math.max(s.y,col.y),yb=Math.min(s.y+s.h,col.y+col.h);
       if(yb-ya<.03)continue;
       vB(col.item,D.x+s.x,D.y+ya,D.z+s.z,s.w,yb-ya,.06,s.ry,col.c);
      }
     }
    }
   }finally{C._drumBusy=false;}
  }
  const _fl0=vnHollowFlush;
  vnHollowFlush=function(C){_fl0.apply(this,arguments);flushDrums(C);};
  if(typeof vnIxStructure==='function'){
   const _ix0=vnIxStructure;
   vnIxStructure=function(C,item){flushDrums(C);return _ix0.apply(this,arguments);};
  }
 })();
}

if(typeof module!=='undefined')module.exports={dnDrumSegments,dnDrumBody};

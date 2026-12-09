/* ================================================================= LIZARDMEN: modular parts & open tusk vault (88q)
   [draw]. LMOD_DRAW[part](c) + lmodOpenTuskVault:
   - Open unvalved triangular doorways (ruling #8) sized for maxCaste (ruling #3: one entrance sized for all, no nestedPortal).
   - Unglazed high vents with cane triangular lattice or baked-brick claustra rain screens (ruling #7).
   - Sun-facing basking slabs, plinth terraces & rooftop decks (ruling #6).
   - Green/polygonal basalt ('basalt', 'cyclo', 'stoneP') strictly restricted to H.style.greenStone sites (Caiman, The Tubes,
     Basilisk; ruling #5): elsewhere thresholds, plinths, stelae, and basking slabs draw in baked brick, earth, bone & lacquer. */
function lmodSillStep(x,y,z,ry,w,greenStone){
 const mk=greenStone?'stoneP':'brick',col=P(greenStone?'basaltD':'brick');
 W(x,y,z,ry,()=>box(mk,0,-.12,.14,w+.44,.18,.48,col));
}

function lmodPortalFrame(x,y,z,ry,dh,H){
 const gs=H.style.greenStone;
 const mk=gs?'bronzeC':(H.standing==='outer'?'cane':H.style.lacquer==='oxblood'?'lacqR':'lacq');
 const col=P(mk==='bronzeC'?'bronze':mk==='cane'?'cane':mk==='lacqR'?'oxblood':'lacq');
 const w0=dh*LZ_DW,nF=H.standing==='outer'?2:3;
 lzNoCut(()=>{
  W(x,y,z,ry,()=>{
   for(let k=0;k<nF;k++){
    const u=nF-1-k,hk=dh+.1+.13*u,wk=w0+.12+.18*u,zz=.015+k*.045,t=.075+.015*u;
    for(const s of[-1,1])beam(mk,[s*wk/2,0,zz],[0,hk,zz],t,col,false,undefined,.06);
   }
   if(H.standing!=='outer'&&H.style.eyes>0)lzEye(0,dh+.22+.12*(nF-1),.05+.04*nF,0,.26,{mk:'bronze',glow:H.caste===5&&H.standing==='inner'});
  });
  lmodSillStep(x,y,z,ry,w0,gs);
 });
}

/* open-triangle tusk vault (ruling #8: cuts real triangular entrance through both gable sheets with door() walk record, zero lzLeaf) */
function lmodOpenTuskVault(L,Wd,h,n,o){
 o=o||{};const hz=Wd/2,xs=lzSpan(-L/2,L/2,n),r=o.r||.32,y0=o.y0||0;
 const gs=!!o.greenStone;
 const tuskMk=gs?'stoneP':(o.standing==='outer'?'bones':'ivory');
 const tuskCol=P(gs?'basaltD':(tuskMk==='bones'?'boneO':'tusk'));
 for(const x of xs)for(const s of[-1,1]){
  lzHorn(x,y0,s*hz,s>0?PI:0,h*1.12,r,{curl:.76,lean:.12,mk:tuskMk,col:tuskCol,nt:12,ns:8});
 }
 const eY=o.eaveY||1.4,rY=h*.86,mk=lzSolid(o.skinMk||'hideW'),col=o.skinCol||P('hide'),hz2=hz*.98;
 const sag=v=>.32*Math.sin(PI*v)*(1-v)*.6,topY=v=>eY+(rY-eY)*v-sag(v);
 const wMk=gs?'cyclo':(o.wallMk||'brick'),wCol=P(gs?'basalt':(wMk==='earth'?'earth':wMk==='reed'?'reed':'brick'));
 for(const s of[-1,1]){
  const f=(u,v)=>[-L/2+L*u,topY(v),s*hz2*(1-v)];
  const inner=(u,v)=>{
   const p=f(u,v),a=f(u,Math.min(1,v+.02)),b=f(u,Math.max(0,v-.02));
   let ny=a[2]-b[2],nz=-(a[1]-b[1]);const m=Math.hypot(ny,nz)||1;ny/=m;nz/=m;if(ny+s*nz<0){ny=-ny;nz=-nz;}
   return[p[0],p[1]-ny*.07,p[2]-nz*.07];
  };
  const uvf=(u,v)=>[L*u,v*Math.hypot(hz2,rY-eY)];
  psurf(mk,f,10,6,col,{flip:s<0,uvf});psurf(mk,inner,10,6,col,{flip:s>0,uvf});
  lzWall(s>0?[-L/2,hz2]:[L/2,-hz2],s>0?[L/2,hz2]:[-L/2,-hz2],s>0?[-L/2,hz2-.1]:[L/2,-hz2+.1],s>0?[L/2,hz2-.1]:[-L/2,-hz2+.1],y0,eY+.08-y0,wMk,wCol,[],{});
 }
 beam('bones',[-L/2-.3,rY,0],[L/2+.3,rY,0],.12,P('boneO'),true,7);
 const dh=o.doorH||2.8,dw=dh*LZ_DW;
 for(const s of[-1,1]){
  const gx=s*(L/2+.12),hasDoor=s>0;
  const yb=u=>{if(!hasDoor)return y0;const z=hz2-2*hz2*u,t=1-Math.abs(z)/(dw/2);return t>0?Math.max(y0,y0+dh*t):y0;};
  const yt=u=>Math.max(yb(u)+.28,topY(1-Math.abs(1-2*u)));
  const g=off=>(u,v)=>{const z=hz2-2*hz2*u,b=yb(u),t=yt(u);return[gx+off,lerp(b,t,v),z];};
  psurf(wMk,g(0),48,4,wCol,{flip:s<0});psurf(wMk,g(-s*.26),48,4,wCol,{flip:s>0});
  if(hasDoor){
   for(const k of[-1,1]){const p0=[gx,y0,k*dw/2],p1=[gx,y0+dh,0],p2=[gx-s*.26,y0,k*dw/2];plane4(wMk,p0,p1,p2,.02,wCol);}
   door(gx-s*.12,y0,0,PI/2,dw);
   lmodPortalFrame(gx+.02,y0,0,PI/2,dh,o.H);
  }
 }
}

const LMOD_DRAW={};
(function(){
 'use strict';

 /* ---------------------------------------------------------------- doors (open triangles, #3 & #8) */
 LMOD_DRAW.openTriDoor=c=>{
  door(c.x,c.y,c.z-.06,c.ry,c.dw);
  lmodPortalFrame(c.x,c.y,c.z+.03,c.ry,c.dh,c.H);
 };
 LMOD_DRAW.hoodedTriDoor=c=>{
  door(c.x,c.y,c.z-.06,c.ry,c.dw);
  lmodPortalFrame(c.x,c.y,c.z+.04,c.ry,c.dh,c.H);
  /* projecting crossed-bone hood ridge over portal */
  lzNoCut(()=>{
   W(c.x,c.y,c.z,c.ry,()=>{
    const hw=c.dw*.62+.2,hh=c.dh+.26;
    for(const s of[-1,1])beam('bones',[s*hw,.1,.32],[0,hh+.22,.42],.065,P('boneO'),true,6);
   });
  });
 };

 /* ---------------------------------------------------------------- unglazed & screened high vents (#7) */
 LMOD_DRAW.slitVent=c=>{
  const vh=Math.min(.75,c.dh*.32),vw=vh*.52;
  W(c.x,c.y,c.z,c.ry,()=>{
   svPanePoly([[-vw/2,0,.02],[vw/2,0,.02],[0,vh,.02]],{glass:false,depth:0});
   for(const s of[-1,1])beam('cane',[s*(vw/2+.04),0,.04],[0,vh+.06,.04],.035,P('cane'),false,5);
  });
 };
 LMOD_DRAW.rhombVent=c=>{
  const vh=Math.min(.78,c.dh*.34),vw=vh*.62;
  W(c.x,c.y,c.z,c.ry,()=>{
   svPanePoly([[0,0,.02],[vw/2,vh/2,.02],[0,vh,.02],[-vw/2,vh/2,.02]],{glass:false,depth:0});
   for(const [a,b] of[[[0,0],[vw/2,vh/2]],[[vw/2,vh/2],[0,vh]],[[0,vh],[-vw/2,vh/2]],[[-vw/2,vh/2],[0,0]]])
    beam('bones',[a[0],a[1],.04],[b[0],b[1],.04],.032,P('boneO'),false,5);
  });
 };
 LMOD_DRAW.caneScreen=c=>{
  /* triangular cane lattice rain screen (triangles, never 90-degree squares) */
  const vh=Math.min(.88,c.dh*.38),vw=vh*.72;
  W(c.x,c.y,c.z,c.ry,()=>{
   svPanePoly([[-vw/2,0,.02],[vw/2,0,.02],[0,vh,.02]],{glass:false,depth:0});
   for(const s of[-1,1])beam('cane',[s*vw/2,0,.045],[0,vh,.045],.038,P('cane'),false,5);
   for(const f of[.28,.56]){
    const hw=vw/2*(1-f),yy=vh*f;
    beam('cane',[-hw,yy,.04],[hw,yy,.04],.024,P('reedL'),false,5);
    beam('cane',[-hw,yy,.042],[0,Math.min(vh,yy+vh*.34),.042],.022,P('cane'),false,5);
    beam('cane',[hw,yy,.042],[0,Math.min(vh,yy+vh*.34),.042],.022,P('cane'),false,5);
   }
  });
 };
 LMOD_DRAW.claustraVent=c=>{
  const vh=Math.min(.92,c.dh*.4),vw=vh*.76,mk=c.H.style.greenStone?'stoneP':'brick',col=P(c.H.style.greenStone?'basaltC':'brick');
  W(c.x,c.y,c.z,c.ry,()=>{
   svPanePoly([[-vw/2,0,.02],[vw/2,0,.02],[0,vh,.02]],{glass:false,depth:0});
   for(const s of[-1,1])beam(mk,[s*(vw/2+.04),0,.05],[0,vh+.06,.05],.05,col,false);
   for(const [dx,dy] of[[0,.24],[-vw*.18,.24],[vw*.18,.24],[0,.54]])
    beam(mk,[dx-.09,dy,.045],[dx,dy+.16,.045],.035,col,false);
  });
 };
 LMOD_DRAW.eyeOculus=c=>{
  lzNoCut(()=>lzEye(c.x,c.y+.28,c.z+.03,c.ry,.26,{mk:'bronze',glow:c.H.caste===5&&c.H.standing==='inner'}));
 };
 LMOD_DRAW.leiwenPanel=c=>{
  const mk=c.H.standing==='outer'?'cane':(c.H.style.lacquer==='oxblood'?'lacqR':'bronze');
  W(c.x,c.y-.15,c.z+.03,c.ry,()=>lzLeiwen(Math.min(1.6,c.spanW||1.35),.72,{cell:.28,mk,back:'lacq',chir:c.H.frame.chir}));
 };
 LMOD_DRAW.glyphBand=c=>{
  W(c.x,c.y-.12,c.z+.03,c.ry,()=>lzGlyphSpiral(Math.min(1.5,c.spanW||1.3),.74,{mk:'bronze',mirror:c.H.frame.chir<0,turns:2}));
 };

 /* ---------------------------------------------------------------- roof tops */
 LMOD_DRAW.topNone=()=>{};
 LMOD_DRAW.crossedTusks=c=>{
  const mk=c.H.standing==='outer'?'bones':'ivory',col=P(mk==='bones'?'boneO':'tusk');
  lzNoCut(()=>{
   for(const s of[-1,1])for(const k of[-1,1]){
    lzHorn(c.x+s*(c.L/2+.35),c.y-.25,c.z+k*.22,k>0?0:PI,1.9,.12,{curl:.66,lean:.28,mk,col});
   }
  });
 };
 LMOD_DRAW.hornCrown5=c=>drawHornCrown(c,5);
 LMOD_DRAW.hornCrown7=c=>drawHornCrown(c,7);
 function drawHornCrown(c,n){
  const mk=c.H.style.greenStone?'stoneP':(c.H.standing==='inner'?'ivory':'horn');
  const col=P(mk==='stoneP'?'basaltD':mk==='ivory'?'tusk':'horn');
  lzNoCut(()=>{
   for(const x of lzSpan(c.x-c.L*.38,c.x+c.L*.38,n)){
    lzHorn(x,c.y,c.z,0,1.45,.1,{curl:.52,lean:.24,mk,col,nt:7,ns:6});
   }
  });
 }
 LMOD_DRAW.baskPergola=c=>{
  lzNoCut(()=>{
   W(c.x,c.y,c.z,0,()=>{
    for(const sx of[-2.1,0,2.1])for(const sz of[-1.7,1.7])beam('bones',[sx,0,sz],[sx,1.95,sz*.92],.065,P('boneO'),true,6);
    lzRibRoof(4.4,3.5,1.92,2.95,5,{mk:'matW',col:P('reedL'),over:.32,ribMk:'bones',ribCol:P('bone'),ribR:.08,past:.22,ext:.25,ends:false,drop:.12});
   });
  });
 };

 /* ---------------------------------------------------------------- sun-basking (#6) */
 LMOD_DRAW.baskSlab=c=>{
  const gs=c.H.style.greenStone,mk=gs?'stoneP':(c.H.standing==='outer'?'earthR':'brick');
  const col=P(gs?'basaltD':(mk==='earthR'?'earthP':'brick'));
  lzNoCut(()=>W(c.x,c.y,c.z,.12*c.H.frame.chir,()=>{
   box(mk,0,0,0,2.35,.34,1.35,col);
   box('matW',0,.34,0,1.95,.04,1.05,P('reedL'));
  }));
 };
 LMOD_DRAW.baskTerrace=c=>{
  const gs=c.H.style.greenStone,mk=gs?'stoneP':'brick',col=P(gs?'basaltC':'brick');
  lzNoCut(()=>W(c.x,c.y,c.z,.1*c.H.frame.chir,()=>{
   box(mk,0,0,0,2.85,.24,1.75,col);
   box(mk,0,.24,-.15,2.25,.22,1.25,col);
   for(const s of[-1,1])lzHorn(s*1.28,.24,.68,0,.95,.075,{curl:.45,lean:.2,mk:'horn',nt:6,ns:5});
  }));
 };
 LMOD_DRAW.baskBalcony=c=>{
  const gs=c.H.style.greenStone,mk=gs?'stoneP':'brick',col=P(gs?'basaltD':'brick');
  lzNoCut(()=>W(c.x,c.y,c.z,0,()=>{
   box(mk,0,0,0,2.6,.18,1.45,col);
   for(const x of[-1.05,0,1.05])lzHorn(x,.18,.62,0,.92,.075,{curl:.48,lean:.22,mk:'bones',col:P('boneO'),nt:6,ns:5});
  }));
 };

 /* ---------------------------------------------------------------- rain & sun shades (>= 0.5 m overhang) */
 LMOD_DRAW.ribPorch=c=>{
  const pd=1.05,pw=Math.max(1.9,c.dw+.75),topY=c.y+c.dh+.38;
  lzNoCut(()=>W(c.x,c.y,c.z+pd/2+.12,c.ry,()=>{
   for(const sx of[-pw/2,pw/2])beam('bones',[sx,-c.y,pd*.42],[sx*.9,c.dh+.18,pd*.36],.065,P('boneO'),true,6);
   lzRibRoof(pw,pd,c.dh+.15,c.dh+.85,3,{mk:'hideW',col:P('hide'),over:.22,ribMk:'bones',ribCol:P('bone'),ribR:.075,past:.2,ext:.18,ends:false,drop:.1});
  }));
 };
 LMOD_DRAW.hideSail=c=>{
  const pd=1.25,pw=Math.max(2.1,c.dw+.9);
  lzNoCut(()=>W(c.x,c.y,c.z,c.ry,()=>{
   for(const s of[-1,1])beam('bones',[s*pw*.52,-c.y,pd],[s*pw*.46,c.dh+.28,pd*.92],.06,P('boneO'),true,6);
   psurf('hideW',(u,v)=>[-pw/2+pw*u,c.dh+.42-.24*v-.08*Math.sin(PI*u),.06+pd*v],6,4,P('hideP'),{});
  }));
 };
 LMOD_DRAW.matScreen=c=>{
  const pd=.85,pw=Math.max(1.8,c.dw+.65);
  lzNoCut(()=>W(c.x,c.y,c.z,c.ry,()=>{
   for(const s of[-1,1])beam('cane',[s*pw*.48,c.dh*.65,.05],[s*pw*.48,c.dh+.15,pd],.045,P('cane'),true,5);
   psurf('matW',(u,v)=>[-pw/2+pw*u,c.dh+.38-.22*v,.04+pd*v],5,3,P('reedL'),{});
  }));
 };

 /* ---------------------------------------------------------------- ornament & yard */
 LMOD_DRAW.ornNone=()=>{};
 LMOD_DRAW.hornButtress=c=>{
  const mk=c.H.standing==='inner'?'ivory':'horn',col=P(mk==='ivory'?'tusk':'horn');
  lzNoCut(()=>{
   for(const s of[-1,1]){
    lzHorn(c.x+s*(c.L*.42),c.y,c.z+.12,0,Math.min(2.8,c.wallH*1.15),.14,{curl:.45,lean:-.22,mk,col,nt:7,ns:6});
   }
  });
 };
 LMOD_DRAW.stelaPair=c=>{
  const gs=c.H.style.greenStone,mk=gs?'basalt':'brick',col=P(gs?'basalt':'brick');
  lzNoCut(()=>{
   for(const s of[-1,1]){
    lzStela(c.x+s*(c.dw*.85+.75),c.z+.55,.12*s,Math.min(2.6,c.dh*.95),.58,{mk,col,glyphMk:'bronze'});
   }
  });
 };
 LMOD_DRAW.leiwenFrieze=c=>{
  const mk=c.H.style.lacquer==='oxblood'?'lacqR':'bronze';
  lzNoCut(()=>W(c.x,c.y+c.wallH-.58,c.z+.04,0,()=>lzLeiwen(Math.min(3.8,c.L*.46),.46,{cell:.26,mk,back:'lacq',chir:c.H.frame.chir})));
 };

 LMOD_DRAW.yardNone=()=>{};
 LMOD_DRAW.goadRack=c=>{
  lzNoCut(()=>W(c.x,0,c.z,.18,()=>{
   for(const x of[-.5,.5])cyl('wood',x,0,0,.055,1.8,P('reedD'),6);
   beam('bones',[-.6,1.72,0],[.6,1.72,0],.05,P('boneO'),true,6);
   for(let i=0;i<5;i++)beam('cane',[-.44+i*.22,1.68,0],[-.44+i*.22,.08,.28],.028,P('cane'),true,5);
  }));
 };
 LMOD_DRAW.dryingRack=c=>{
  lzNoCut(()=>W(c.x,0,c.z,-.16,()=>{
   for(const x of[-.7,.7])beam('bones',[x,0,-.3],[x,1.75,.1],.055,P('boneO'),true,6);
   beam('cane',[-.8,1.68,.08],[.8,1.68,.08],.04,P('cane'),true,5);
   psurf('hideW',(u,v)=>[-.55+1.1*u,1.65-1.15*v,.08+.06*Math.sin(PI*v)],4,4,P('hide'),{});
  }));
 };
 LMOD_DRAW.glazeVat=c=>{
  const gs=c.H.style.greenStone,mk=gs?'stoneP':'brick',col=P(gs?'basaltD':'brick');
  lzNoCut(()=>W(c.x,0,c.z,.14,()=>{
   box(mk,0,0,0,1.75,.58,1.45,col);
   box('jade',0,.48,0,1.38,.08,1.08,P('turq'));
  }));
 };
})();
if(typeof module!=='undefined')module.exports={LMOD_DRAW,lmodOpenTuskVault,lmodPortalFrame,lmodSillStep};

/* ================================================================= QIBLAI: modular houses, the parts (kits/qiblai/PLAN-MODULAR-HOUSES.md)
   [draw]. QMOD_DRAW[part](c) draws one part into one slot on the kit's own helpers (qnDoor, qnShopFront, xnTibWin, xnJharokha,
   xnPortico, xnFlight, vnDoor, vB, vPst, kput). Flush Tibetan facade: only the rich house's jharokha projects. With the house
   drawn hollow (89q6c, VERN.interiors on), no opening draws a dark plate: shop and jharokha cut the hollow wall via qmodCut. */
const QMOD_DRAW={};
function qmodWoodV(){if(typeof KIT!=='undefined'&&KIT.items&&!KIT.items.vWoodV&&typeof VBOX!=='undefined'&&typeof MAT!=='undefined'&&MAT.woodV&&typeof kdef==='function')kdef('vWoodV',VBOX,MAT.woodV);
 return(typeof KIT!=='undefined'&&KIT.items&&KIT.items.vWoodV)?'vWoodV':'vWood';}
function qmodReg(c,r,h){const p=QMOD.PARTS[c.H.slots[c.slot]];vnReg((p?p.name:'part')+' ('+c.slot+')',c.x,c.z,r,h);}
const qmodHollow=c=>{const C=VERN.cur;return !!(C&&C.hollow&&c.H.interior);};
const qmodAt=(c,u,o,z0)=>loc(c.x,z0==null?c.z:z0,u,o,c.ry);
/* clamp local horizontal offset u so a window/door frame of half-width halfFrameW stays strictly inside the battered wall at its elevation */
function qmodClampU(c,u,halfFrameW,margin){
 if(c.wallW==null||c.wallU==null)return u;
 const lim=Math.max(0,c.wallW*0.5-halfFrameW-(margin==null?0.16:margin));
 const total=c.wallU+u;
 return Math.max(-lim,Math.min(lim,total))-c.wallU;
}
function qmodCut(c,x,z,w,y0,y1){const F=vnFaceOf(x,c.y+.5,z,c.ry);if(!F)return false;
 F.B.ops.push({face:F.face,u:F.u,w,y0:y0-F.B.y,y1:y1-F.B.y,door:true});return true;}
function qmodValOpt(c,forceVal){const v=c.H.style.valance;const on=forceVal!=null?forceVal:(v==='all'||(v==='ground'&&c.s===0));
 return{noVal:!on,valC:c.col.valC};}

/* ---------------------------------------------------------------- windows (strict plumb columns, crisp Tibetan trapezoids, clamped inside battered wall) */
QMOD_DRAW.tib=c=>{const w=Math.min(c.H.wealth==='poor'?.65:c.H.wealth==='rich'?.95:.82,c.bw-.75);
 const h=Math.min(c.H.wealth==='poor'?.85:c.H.wealth==='rich'?1.25:1.1,c.h-c.sill-.7);
 const du=qmodClampU(c,0,w*.5+.57,.18);
 qmodReg(c,w/2+.3,c.y+c.sill+h+.4);const p=qmodAt(c,du,-.04);
 xnTibWin(p[0],c.y+c.sill,p[1],c.ry,w,h,c.H.style.lit&&xLit()?'lit':'glass',c.col.trim,qmodValOpt(c));};

QMOD_DRAW.tibVal=c=>{const w=Math.min(c.H.wealth==='rich'?.95:.85,c.bw-.75);
 const h=Math.min(c.H.wealth==='rich'?1.25:1.12,c.h-c.sill-.7);
 const du=qmodClampU(c,0,w*.5+.57,.18);
 qmodReg(c,w/2+.3,c.y+c.sill+h+.4);const p=qmodAt(c,du,-.04);
 xnTibWin(p[0],c.y+c.sill,p[1],c.ry,w,h,c.H.style.lit&&xLit()?'lit':'glass',c.col.trim,{noVal:false,valC:c.col.valC});};

QMOD_DRAW.tibShut=c=>{const w=Math.min(c.H.wealth==='poor'?.62:.78,c.bw-.75);
 const h=Math.min(c.H.wealth==='poor'?.82:1.05,c.h-c.sill-.7);
 const du=qmodClampU(c,0,w*.5+.57,.18);
 qmodReg(c,w/2+.3,c.y+c.sill+h+.4);const p=qmodAt(c,du,-.04);
 xnTibWin(p[0],c.y+c.sill,p[1],c.ry,w,h,'shut',c.col.trim,{noVal:true});};

QMOD_DRAW.slit=c=>{const du=qmodClampU(c,0,.14+.57,.14);qmodReg(c,.25,c.y+c.sill+.8);const p=qmodAt(c,du,-.03);
 xnTibWin(p[0],c.y+c.sill+.2,p[1],c.ry,.28,.58,'open',c.col.trim,{noVal:true});};

QMOD_DRAW.blank=()=>{};

/* rich-only projecting oriel bay on piano nobile; hollow cuts the wall and suppresses xnRoom */
QMOD_DRAW.jharokha=c=>{const w=Math.min(2.4,c.bw-.45),h=Math.min(2.3,c.h-.75);
 qmodReg(c,w/2+.4,c.y+c.h+.3);
 const o={d:.95,dome:false};
 if(!(qmodHollow(c)&&qmodCut(c,c.x,c.zb,w-.3,c.y+.45,c.y+.45+h))){xnJharokha(c.x,c.y+.45,c.zb,c.ry,w,h,c.col.stone,o);return;}
 const r0=xnRoom;xnRoom=()=>{};try{xnJharokha(c.x,c.y+.45,c.zb,c.ry,w,h,c.col.stone,o);}finally{xnRoom=r0;}};

/* ---------------------------------------------------------------- ground doors & shop fronts (clamped inside battered wall) */
QMOD_DRAW.door=c=>{const du=qmodClampU(c,0,1.05*.5+.60,.16),p=qmodAt(c,du,0,c.zb);qmodReg(c,.8,c.y+2.5);
 qnDoor(p[0],c.y,p[1],c.ry,1.05,2.05,{c:c.col.trim,leaf:c.col.leaf,val:true,valC:c.col.valC,step:false});};

QMOD_DRAW.doorPlain=c=>{const du=qmodClampU(c,0,1.0*.5+.60,.16),p=qmodAt(c,du,0,c.zb);qmodReg(c,.75,c.y+2.3);
 qnDoor(p[0],c.y,p[1],c.ry,1.0,1.95,{c:c.col.trim,leaf:c.col.leaf,val:false,step:false});};

QMOD_DRAW.double=c=>{const du=qmodClampU(c,0,1.5*.5+.60,.16),p=qmodAt(c,du,0,c.zb);qmodReg(c,1.1,c.y+2.8);
 qnDoor(p[0],c.y,p[1],c.ry,1.5,2.35,{c:xC(XPAL.red),leaf:c.col.dark,val:true,valC:c.col.valC,step:false});
 if(c.P>=.4){const n=Math.max(2,Math.round(c.P/.17)),fp=qmodAt(c,du,n*.34+.12,c.zb);xnFlight(fp[0],0,fp[1],c.ry,2.2,c.P,'vStone',c.col.stone);}};

QMOD_DRAW.portico=c=>{const w=Math.min(c.bw+.8,4.2),d=1.6,h=Math.min(c.h-.2,3.0);
 qmodReg(c,w/2+.3,c.y+h+.4);
 if(c.P>.05){const b=qmodAt(c,0,d/2,c.zb);vB('qAshB',b[0],0,b[1],w+.3,c.P,d,c.ry,c.col.stone);}
 xnPortico(c.x,c.y,c.zb,c.ry,w,d,h,c.col.wall,{valC:c.col.valC});
 qnDoor(c.x,c.y,c.zb,c.ry,1.5,2.35,{c:xC(XPAL.red),leaf:c.col.dark,val:false,step:false});
 const n=Math.max(2,Math.round(c.P/.17)),fp=qmodAt(c,0,d+n*.34,c.zb);
 xnFlight(fp[0],0,fp[1],c.ry,2.8,c.P,'vStone',c.col.stone);};

/* Tibetan shop window with timber counter and door side by side, strictly clamped inside wall width */
QMOD_DRAW.shopWin=c=>{const bw=c.bw,dw=.92,ww=Math.max(.65,Math.min(1.1,bw-dw-.45));
 qmodReg(c,bw/2,c.y+2.4);
 const du=qmodClampU(c,bw/2-dw/2-.06,dw*.5+.58,.14);
 const wu=qmodClampU(c,-bw/2+ww/2+.06,ww*.5+.57,.16);
 const dp=qmodAt(c,du,0,c.zb);qnDoor(dp[0],c.y,dp[1],c.ry,dw,2.0,{c:c.col.trim,leaf:c.col.leaf,val:false,step:false});
 if(Math.abs(du-wu)>(dw+ww)*.5+.28){
  const wp=qmodAt(c,wu,-.03,c.zb);xnTibWin(wp[0],c.y+.75,wp[1],c.ry,ww,1.25,'glass',c.col.trim,{noVal:false,valC:c.col.valC});
  const cp=qmodAt(c,wu,.25,c.zb);vB('vWood',cp[0],c.y+.05,cp[1],ww+.22,.7,.42,c.ry,c.col.tim);}};

/* open shop front: vertical timber mullion between door & glazed shop counter window, zero corner overhang or void gap */
QMOD_DRAW.shop=c=>{const w=Math.min(c.bw-.38,2.45),h=2.05,wv=qmodWoodV();
 const cu0=qmodClampU(c,0,w*.5+.18,.16);
 qmodReg(c,w/2+.2,c.y+h+.4);
 const hollow=qmodHollow(c),sc=qmodAt(c,cu0,0,c.zb);
 if(hollow){qmodCut(c,sc[0],sc[1],w,c.y,c.y+h);}
 for(const s of[-1,1]){const q=qmodAt(c,cu0+s*(w/2+.08),.1,c.zb);vB('qLacqB',q[0],c.y,q[1],.16,h+.05,.2,c.ry,c.col.trim);}
 const l=qmodAt(c,cu0,.14,c.zb);vB('vWood',l[0],c.y+h,l[1],w+.3,.18,.26,c.ry,c.col.tim);
 const dw=.90,du=cu0+w/2-dw/2-.04,dp=qmodAt(c,du,0,c.zb);
 vnDoor(dp[0],c.y,dp[1],c.ry,dw,2.0,'qLacqB',c.col.trim,c.col.leaf,false);
 const mulU=du-dw/2-.06,mp=qmodAt(c,mulU,.08,c.zb);vB(wv,mp[0],c.y,mp[1],.12,h+.04,.18,c.ry,c.col.tim);
 const cw=Math.max(.65,w-dw-.18),cu=cu0-w/2+cw/2+.02,cp=qmodAt(c,cu,.30,c.zb);
 vB('vWood',cp[0],c.y,cp[1],cw,.85,.46,c.ry,c.col.tim);
 const wp=qmodAt(c,cu,.02,c.zb);vnWin(wp[0],c.y+.88,wp[1],c.ry,Math.max(.55,cw-.12),1.08,'glass','qLacqB',c.col.trim,false);
 const sh=qmodAt(c,cu0,.46,c.zb);kput('vWood',[sh[0],c.y+h+.18,sh[1]],vQ(c.ry,-.55,0),[w+.1,.05,.88],c.col.tim);
 const g=[XPAL.saffron,XPAL.red,XPAL.green,XPAL.white];
 for(let i=0;i<Math.max(2,Math.round(cw/.55));i++){const u=cu-cw/2+.24+i*.48;if(u>cu+cw/2-.15)break;
  const gp=qmodAt(c,u,.30,c.zb);vB('vClothB',gp[0],c.y+.85,gp[1],.32,.2,.28,c.ry,xC(xPick(g)));}};

/* ---------------------------------------------------------------- awnings (over ground openings, strictly inside bay width) */
function qmodAwnPoles(c,w,d,y){for(const s of[-1,1]){const q=qmodAt(c,s*(w/2-.08),d-.06,c.zb);vPst('vPost',q[0],0,q[1],.045,y,c.col.tim);}}
QMOD_DRAW.cloth=c=>{const w=Math.min(c.bw-.35,2.45),d=1.0,y=c.y+Math.min(2.55,c.h-.25);qmodReg(c,w/2,y+.25);
 const m=qmodAt(c,0,d/2,c.zb);kput('vClothB',[m[0],y-.12,m[1]],vQ(c.ry,.22,0),[w,.05,d+.04],c.col.cloth);qmodAwnPoles(c,w,d,y-.26);};
QMOD_DRAW.mat=c=>{const w=Math.min(c.bw-.35,2.35),d=.95,y=c.y+Math.min(2.4,c.h-.25);qmodReg(c,w/2,y+.25);
 const m=qmodAt(c,0,d/2,c.zb);kput('vThatchB',[m[0],y-.11,m[1]],vQ(c.ry,.22,0),[w,.07,d+.04],xC(xPick(VPAL.thatch)));qmodAwnPoles(c,w,d,y-.25);};

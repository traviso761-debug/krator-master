/* ================================================================= XANADU: modular houses, the parts (PLAN-MODULAR-HOUSES.md section 4)
   [draw]. XMOD_DRAW[part](c) draws one part into one slot. The part's metadata (slot, sizes, wealth, projection) is the record's
   (88p, XMOD.PARTS); this file only draws, on the kit's own helpers, so a door stays a core/door leaf (vnDoor, wrapped by 71c) and a
   window real glass (vnWin, xnTibWin). The slot context c, in the def's local frame:
     x, z, ry     the slot's point ON the wall face (the bay's centre) and the face's outward yaw
     y            the storey's base;  h the storey's height;  bw the bay's width on the face;  s the storey (0 ground)
     zb           the face at the storey's base (a bay's brackets and floor stand there; the batter leans the face in above)
     sill         the window sill (0.9 m over a ground floor, 0.8 m over an upper one)
     spanW, spanX a span part's run and centre (a cumba's storey, a rabsel's two bays)
     top          true on the house's top storey (a jharokha there may carry its dome)
     col          {wall, trim, trim2, tim, stone, dark, cloth, jali, gold, tile}
     H, slot, P   the record, the slot id, the plinth height
   Every part is registered (vnReg, its name carrying its slot id) before it draws. Real sizes: doors 2.0-2.3 m, balcony rails 1.0 m. Uses
   xyRabsel from extra/88m (opt-in beside this file). Seeds: the house's reseed (88r) for the helpers' own picks. */
const XMOD_DRAW={};
/* vertical-grain timber box item (MAT.woodV) so vertical doorframe jambs & porch/shop posts show vertical grain, never horizontal */
function xmodWoodV(){if(typeof KIT!=='undefined'&&KIT.items&&!KIT.items.vWoodV&&typeof VBOX!=='undefined'&&typeof MAT!=='undefined'&&MAT.woodV&&typeof kdef==='function')kdef('vWoodV',VBOX,MAT.woodV);
 return(typeof KIT!=='undefined'&&KIT.items&&KIT.items.vWoodV)?'vWoodV':'vWood';}
function xmodReg(c,r,h){const p=XMOD.PARTS[c.H.slots[c.slot]];vnReg((p?p.name:'part')+' ('+c.slot+')',c.x,c.z,r,h);}
/* HOLLOW (M1b, the owner 2026-12-05: "eliminate all dark void doorways and windows and give them real interiors"): with the house
   drawn hollow (88r, the interiors on) no opening is a dark plate. vnDoor and vnWin on a hollow face already cut it (69e); what
   drew a dark room behind an opening (xnRoom: the jali's, the shop front's, the jharokha's) cuts the house's wall instead, and
   the projecting bays (cumba, rabsel) are hollow bodies of their own, open to the room behind, floored, their windows glazed
   through. A door's leaf is timber (painted on the middle and rich), never the dark of a void. */
const xmodHollow=c=>{const C=VERN.cur;return !!(C&&C.hollow&&c.H.interior);};
const xmodLeaf=c=>c.H.wealth==='poor'?c.col.tim:c.col.trim2;
/* cut the house's wall where a bay or a screen opens into it: w wide about the face point x, from y0 to y1 */
function xmodCut(c,x,w,y0,y1){const F=vnFaceOf(x,c.y+.5,c.zb,c.ry);if(!F)return false;
 F.B.ops.push({face:F.face,u:F.u,w,y0:y0-F.B.y,y1:y1-F.B.y,door:true});return true;}
/* a point out from the face (o metres), u along it */
const xmodAt=(c,u,o,z0)=>loc(c.x,z0==null?c.z:z0,u,o,c.ry);
/* a flight of steps up the plinth in front of a ground door, from the plinth's edge (0.2 m proud of the wall) */
function xmodFlight(c,w,out){if(c.s!==0||c.P<.12)return;const n=Math.max(1,Math.round(c.P/.17));const p=xmodAt(c,0,.2+(out||0)+n*.34,c.zb);
 xnFlight(p[0],c.y-c.P,p[1],c.ry,w,c.P,'vStone',c.col.stone);}

/* ---------------------------------------------------------------- windows (a bay of a storey) */
XMOD_DRAW.win=c=>{const w=Math.min(1.15,c.bw-1.0),h=c.s?1.25:1.35;xmodReg(c,w/2,c.y+c.sill+h);
 vnWin(c.x,c.y+c.sill,c.z,c.ry,w,h,c.H.style.lit?'lit':'glass','xPaint',c.col.trim,c.H.wealth!=='rich');
 if(c.H.style.course==='twig')xnCorbels(c.x,c.y+c.sill+h+.36,c.z,c.ry,w+.4,3,c.col.tim,.45);};
XMOD_DRAW.tib=c=>{const w=Math.min(.9,c.bw-1.1),h=1.0;xmodReg(c,w/2+.4,c.y+c.sill+h+.6);const p=xmodAt(c,0,-.05);
 xnTibWin(p[0],c.y+c.sill,p[1],c.ry,w,h,c.H.style.lit?'lit':'glass',c.col.trim,{shutters:c.H.wealth==='middle',valC:c.col.cloth});};
XMOD_DRAW.tibShut=c=>{const w=Math.min(.75,c.bw-1.1),h=.85;xmodReg(c,w/2+.4,c.y+c.sill+h+.6);const p=xmodAt(c,0,-.05);
 xnTibWin(p[0],c.y+c.sill+.1,p[1],c.ry,w,h,'shut',c.col.trim,{noVal:true});};
XMOD_DRAW.slit=c=>{xmodReg(c,.3,c.y+c.sill+1);vnWin(c.x,c.y+c.sill+.3,c.z,c.ry,.4,.55,'open','xPaint',c.col.trim);};
XMOD_DRAW.jali=c=>{const w=Math.min(1.2,c.bw-1.0),h=1.5,y=c.y+c.sill-.1;xmodReg(c,w/2+.2,y+h+.3);
 const f=xmodAt(c,0,.02);if(!(xmodHollow(c)&&xmodCut(c,c.x,w,y,y+h)))xnRoom(f[0],y,f[1],w,h,.06,c.ry);
 const j=xmodAt(c,0,.12);kput('xJali',[j[0],y+h/2,j[1]],qEuler(0,c.ry,0),[w,h,1],c.col.jali);
 for(const s of[-1,1]){const q=xmodAt(c,s*(w/2+.09),.1);vB('vStone',q[0],y-.1,q[1],.18,h+.2,.2,c.ry,c.col.stone);}
 const t=xmodAt(c,0,.12);vB('vStone',t[0],y+h,t[1],w+.5,.18,.26,c.ry,c.col.stone);vB('vStone',t[0],y-.2,t[1],w+.5,.12,.3,c.ry,c.col.stone);};
XMOD_DRAW.niche=c=>{const w=.9,h=1.6,y=c.y+c.sill-.2;xmodReg(c,w/2,y+h);const p=xmodAt(c,0,0);
 xnArch('xArchW',p[0],y,p[1],c.ry,w+.3,h,.16,c.col.stone,{open:true});const q=xmodAt(c,0,.03);vB('xPaint',q[0],y,q[1],w-.2,h-.45,.04,c.ry,c.col.trim2);};
XMOD_DRAW.blank=()=>{};
XMOD_DRAW.covered=()=>{};
XMOD_DRAW.cellar=c=>{const w=Math.min(.95,c.bw-1.0),h=.46,y=c.y+Math.max(.38,c.h-.68);xmodReg(c,w/2+.15,y+h+.2);
 const d=xmodAt(c,0,.01);vB('vDarkB',d[0],y,d[1],w,h,.06,c.ry,c.col.dark);
 for(const s of[-1,1]){const q=xmodAt(c,s*(w/2+.07),.07);vB('vStone',q[0],y-.06,q[1],.14,h+.12,.14,c.ry,c.col.stone);}
 const t=xmodAt(c,0,.08);vB('vStone',t[0],y+h,t[1],w+.32,.12,.18,c.ry,c.col.stone);vB('vStone',t[0],y-.1,t[1],w+.32,.1,.18,c.ry,c.col.stone);
 const nb=Math.max(3,Math.round(w/.18));for(let i=1;i<nb;i++){const b=xmodAt(c,-w/2+w*i/nb,.05);vPst('vIron',b[0],y,b[1],.016,h,c.col.dark);}};

/* ---------------------------------------------------------------- bays: the jharokha, the cumba, the rabsel, the balcony door */
XMOD_DRAW.jharokha=c=>{const w=Math.min(2.4,c.bw-.6),h=Math.min(2.0,c.h-.75);xmodReg(c,w/2+.5,c.y+c.h+.5);
 /* the dome only on the top storey: under another storey it would rise into the window above */
 const o={dome:c.top?(c.H.wealth==='rich'?'G':'W'):false,jaliC:c.col.jali};
 if(!(xmodHollow(c)&&xmodCut(c,c.x,w-.3,c.y+.6,c.y+.6+h))){xnJharokha(c.x,c.y+.6,c.zb,c.ry,w,h,c.col.stone,o);return;}
 /* hollow: the oriel's inside is the room's (a window seat 0.6 m up), its three jali faces the light: no dark room drawn */
 const r0=xnRoom;xnRoom=()=>{};try{xnJharokha(c.x,c.y+.6,c.zb,c.ry,w,h,c.col.stone,o);}finally{xnRoom=r0;}};
XMOD_DRAW.cumba=c=>{const w=c.spanW;vnReg('cumba ('+c.slot+')',c.spanX,c.zb+.5,w/2,c.y+c.h);
 if(xmodHollow(c)&&xmodCut(c,c.spanX,w-.4,c.y+.05,c.y+c.h-.45)){xmodCumbaHollow(c,c.spanX,c.y,c.zb,c.ry,w,c.h,1.0);return;}
 xnCumba(c.spanX,c.y,c.zb,c.ry,w,c.h,1.0,{c:c.col.wall,beamC:c.col.tim,winC:c.col.trim,kind:c.H.style.lit?'lit':'glass'});};
XMOD_DRAW.rabsel=c=>{const w=c.spanW;vnReg('rabsel bay ('+c.slot+')',c.spanX,c.zb+.3,w/2,c.y+c.h);
 if(xmodHollow(c)&&xmodCut(c,c.spanX,w-.3,c.y+.55,c.y+Math.min(2.5,c.h-.3))){xmodRabselHollow(c,c.spanX,c.y+.25,c.zb,c.ry,w,Math.min(2.5,c.h-.3),.55);return;}
 xyRabsel(c.spanX,c.y+.25,c.zb,c.ry,w,Math.min(2.5,c.h-.3),.55,c.col.tim,c.col.trim);};
/* the hollow cumba (xnCumba's members): its box a hollow body open at the back onto the room, floored at the storey's floor */
function xmodCumbaHollow(c,x,y,z,ry,w,h,d){const wallC=c.col.wall,beamC=c.col.tim,winC=c.col.trim,T=xRot(ry,[1,0,0]),C=VERN.cur,prev=C.inBay;C.inBay=true;
 try{const bc=loc(x,z,0,d/2-.04,ry);vB('vWood',bc[0],y-.24,bc[1],w+.3,.24,d+.1,ry,beamC);
  vB('vWood',bc[0],y-.02,bc[1],w-.16,.04,d-.12,ry,xC(xPick(VPAL.woodMid)));
  const B=vnBody('vPlaster',bc[0],y,bc[1],w,h-.1,d,ry,wallC,{t:.1,floor:false});if(B)B.ops.push({face:1,u:0,w:w-.4,y0:.05,y1:h-.45,door:true});
  const n=Math.max(2,Math.round(w/1.5));for(let i=0;i<=n;i++){const u=-w/2+w*i/n;xnMember('vWood',xnOn(x,y-1.5,z,ry,u,.02),xnOn(x,y-.3,z,ry,u,d-.2),.16,.14,T,beamC);}
  vB('vWood',bc[0],y+h-.28,bc[1],w+.3,.18,d+.2,ry,beamC);
  const wn=Math.max(2,Math.round(w/1.25)),ww=Math.min(1.0,w/wn-.36),wy=y+h*.32,wh=h*.46,k=c.H.style.lit?'lit':'glass';
  for(let i=0;i<wn;i++){const f=loc(x,z,-w/2+w*(i+.5)/wn,d-.04,ry);vnWin(f[0],wy,f[1],ry,ww,wh,k,'xPaint',winC,false);}
  for(const s of[-1,1]){const f=loc(x,z,s*w/2,d/2-.04,ry);vnWin(f[0],wy,f[1],ry+s*Math.PI/2,Math.min(.9,d*.55),wh,k,'xPaint',winC,false);}
  const v=loc(x,z,0,d+.06,ry);kput('xValance',[v[0],y+h-.42,v[1]],qEuler(0,ry,0),[w-.2,.4,1],c.col.cloth);}
 finally{C.inBay=prev;}}
/* the hollow rabsel (xyRabsel's members): a timber box open at the back, its floor the base beam's top */
function xmodRabselHollow(c,x,y,z,ry,w,h,d){const tim=c.col.tim,P=(u,v)=>loc(x,z,u,v,ry),cc=P(0,d/2-.02);
 vB('vWood',cc[0],y,cc[1],w+.2,.3,d+.06,ry,tim);
 const B=vnBody('vWood',cc[0],y+.3,cc[1],w,h-.5,d,ry,tim.clone().multiplyScalar(.85),{t:.08,floor:false});if(B)B.ops.push({face:1,u:0,w:w-.3,y0:0,y1:h-.7,door:true});
 vB('vWood',cc[0],y+h-.2,cc[1],w+.3,.2,d+.16,ry,tim);
 const n=Math.max(2,Math.round(w/1.1)),ww=w/n-.3;for(let i=0;i<n;i++){const f=P(-w/2+w*(i+.5)/n,d-.02);vnWin(f[0],y+.75,f[1],ry,ww,1.2,'glass','xPaint',c.col.trim,false);}
 for(const s of[-1,1]){const f=P(s*w/2,d/2-.02);vnWin(f[0],y+.75,f[1],ry+s*Math.PI/2,Math.min(.4,d*.6),1.2,'glass','xPaint',c.col.trim,false);}
 const v=P(0,d+.1);kput('xValance',[v[0],y+h-.45,v[1]],qEuler(0,ry,0),[w-.1,.4,1],c.col.cloth);}
/* the balcony door: the storey's door out onto a timber balcony on two brackets, its rail 1.0 m (jali panels on the middle and
   rich, two plain rails on the poor), a valance over the door */
XMOD_DRAW.balcony=c=>{const W=Math.min(2.0,c.bw-.5),D=1.0,y=c.y;xmodReg(c,W/2,y+2.4);
 const z0=c.zb;vnDoor(c.x,y,z0,c.ry,.95,2.05,xmodWoodV(),c.col.tim,xmodLeaf(c),false);
 const s=xmodAt(c,0,D/2,z0);vB('vWood',s[0],y-.14,s[1],W,.14,D,c.ry,c.col.tim);
 for(const u of[-W/2+.2,W/2-.2]){const b=xmodAt(c,u,0,z0);xnBracket(b[0],y-.14,b[1],c.ry,D-.05,.6,.14,c.col.tim,'xArm');}
 const fr=xmodAt(c,0,D-.04,z0),rh=1.0,posts=[[-W/2+.04,D-.04],[W/2-.04,D-.04],[-W/2+.04,.08],[W/2-.04,.08]];
 for(const pp of posts){const q=xmodAt(c,pp[0],pp[1],z0);vPst('vPost',q[0],y,q[1],.045,rh,c.col.tim);}
 vB('vWood',fr[0],y+rh-.06,fr[1],W,.07,.08,c.ry,c.col.tim);
 for(const sd of[-1,1]){const q=xmodAt(c,sd*(W/2-.04),D/2,z0);vB('vWood',q[0],y+rh-.06,q[1],.08,.07,D,c.ry,c.col.tim);}
 if(c.H.wealth==='poor'){vB('vWood',fr[0],y+.45,fr[1],W,.06,.06,c.ry,c.col.tim);}
 else{kput('xJali',[fr[0],y+.47,fr[1]],qEuler(0,c.ry,0),[W-.1,.8,1],c.col.jali);
  for(const sd of[-1,1]){const q=xmodAt(c,sd*(W/2-.04),D/2,z0);kput('xJali',[q[0],y+.47,q[1]],qEuler(0,c.ry+sd*Math.PI/2,0),[D-.1,.8,1],c.col.jali);}}
 const v=xmodAt(c,0,.28,z0);kput('xValance',[v[0],y+2.1,v[1]],qEuler(0,c.ry,0),[1.5,.4,1],c.col.cloth);};

/* ---------------------------------------------------------------- doors (the ground bay of a front) */
XMOD_DRAW.door=c=>{const wv=xmodWoodV();xmodReg(c,.8,c.y+2.6);vnDoor(c.x,c.y,c.zb,c.ry,1.1,2.15,wv,c.col.tim,xmodLeaf(c),false);
 const v=xmodAt(c,0,.28,c.zb);kput('xValance',[v[0],c.y+2.22,v[1]],qEuler(0,c.ry,0),[1.8,.42,1],c.col.cloth);xmodFlight(c,1.6);};
XMOD_DRAW.double=c=>{const wv=xmodWoodV();xmodReg(c,1.2,c.y+2.9);vnDoor(c.x,c.y,c.zb,c.ry,1.7,2.3,wv,c.col.tim,xmodLeaf(c),false);
 const l=xmodAt(c,0,.05,c.zb);xnCorbels(l[0],c.y+2.72,l[1],c.ry,2.3,5,c.col.tim,.6);
 for(const s of[-1,1]){const q=xmodAt(c,s*1.1,.1,c.zb);vB('xPaint',q[0],c.y,q[1],.26,2.5,.2,c.ry,c.col.trim2);}xmodFlight(c,2.2);};
XMOD_DRAW.iwan=c=>{const w=Math.min(c.bw-.2,3.4);xmodReg(c,w/2,c.y+4.5);
 xnIwan(c.x,c.y,c.zb,c.ry,w,4.3,.5,c.col.wall,{mosaic:true,guldasta:false});xmodFlight(c,w-.4,.5);};
/* the portico stands on its own platform out to its columns, the plinth's height, the flight in front of it */
XMOD_DRAW.portico=c=>{const w=Math.min(c.bw+.6,4.4),d=1.9,h=Math.min(c.h-.1,3.2),wv=xmodWoodV();xmodReg(c,w/2+.4,c.y+h+.5);
 if(c.P>.05){const b=xmodAt(c,0,(d+.2)/2,c.zb);vB('vStone',b[0],c.y-c.P,b[1],w+.6,c.P,d+.2,c.ry,c.col.stone);}
 xnPortico(c.x,c.y,c.zb,c.ry,w,d,h,c.col.wall,{band:c.H.style.band!=='none'});
 vnDoor(c.x,c.y,c.zb,c.ry,1.2,2.2,wv,c.col.tim,xmodLeaf(c),false);xmodFlight(c,2.0,d);};
/* the shop front: flush timber-framed door with vertical-grain posts & mullion, glazed shop counter window (no dark gap), and aligned entry steps */
XMOD_DRAW.shop=c=>{const w=Math.min(c.bw-.45,2.65),h=2.35,wv=xmodWoodV();xmodReg(c,w/2+.3,c.y+h+.6);const z0=c.zb;
 for(const s of[-1,1]){const q=xmodAt(c,s*(w/2+.08),.12,z0);vB(wv,q[0],c.y,q[1],.16,h+.1,.2,c.ry,c.col.tim);}
 const t=xmodAt(c,0,.12,z0);vB('vWood',t[0],c.y+h,t[1],w+.5,.2,.26,c.ry,c.col.tim);
 const dw=.95,dh=2.10,du=w/2-dw/2-.04;
 const dp=xmodAt(c,du,0,z0);vnDoor(dp[0],c.y,dp[1],c.ry,dw,dh,wv,c.col.tim,xmodLeaf(c),false);
 /* transom timber filling cleanly above door up to shop lintel */
 const tp=xmodAt(c,du,.06,z0);vB('vWood',tp[0],c.y+dh,tp[1],dw+.12,h-dh+.02,.18,c.ry,c.col.tim);
 /* vertical timber mullion separating door from shop counter window */
 const mulU=du-dw/2-.07,mp=xmodAt(c,mulU,.10,z0);vB(wv,mp[0],c.y,mp[1],.14,h+.04,.20,c.ry,c.col.tim);
 const cw=Math.max(.70,w-dw-.20),cu=-w/2+cw/2+.02,k=xmodAt(c,cu,.32,z0);vB('vWood',k[0],c.y,k[1],cw,.9,.48,c.ry,c.col.tim);
 /* glazed shop window above counter (zero empty/dark void next to door) */
 const wp=xmodAt(c,cu,.02,z0);vnWin(wp[0],c.y+.92,wp[1],c.ry,Math.max(.55,cw-.14),h-.98,'glass',wv,c.col.tim,false);
 const sh=xmodAt(c,0,.5,z0);kput('vWood',[sh[0],c.y+h+.2,sh[1]],vQ(c.ry,-1.05,0),[w,.05,1.0],c.col.trim2);
 if(c.s===0&&c.P>=.12){const n=Math.max(1,Math.round(c.P/.17)),fp=xmodAt(c,du,.2+n*.34,z0);xnFlight(fp[0],c.y-c.P,fp[1],c.ry,dw+.45,c.P,'vStone',c.col.stone);}};

/* ---------------------------------------------------------------- awnings (over a ground bay's opening) */
function xmodAwnPoles(c,w,d,y){const g=c.y-c.P;for(const s of[-1,1]){const q=xmodAt(c,s*(w/2-.08),d-.06,c.zb);vPst('vPost',q[0],g,q[1],.045,y-g,c.col.tim);}}
XMOD_DRAW.cloth=c=>{const w=Math.min(c.bw-.3,3.0),d=1.3,y=c.y+2.62;xmodReg(c,w/2,y+.3);const m=xmodAt(c,0,d/2,c.zb);
 kput('vClothB',[m[0],y-.14,m[1]],vQ(c.ry,.22,0),[w,.05,d+.05],c.col.cloth);xmodAwnPoles(c,w,d,y-.3);};
XMOD_DRAW.mat=c=>{const w=Math.min(c.bw-.3,2.8),d=1.2,y=c.y+2.45;xmodReg(c,w/2,y+.3);const m=xmodAt(c,0,d/2,c.zb);
 kput('vThatchB',[m[0],y-.13,m[1]],vQ(c.ry,.22,0),[w,.08,d+.05],xC(xPick(VPAL.thatch)));xmodAwnPoles(c,w,d,y-.3);};
XMOD_DRAW.hood=c=>{const w=Math.min(c.bw-.4,2.6),d=.85,y=c.y+2.7;xmodReg(c,w/2,y+.3);const m=xmodAt(c,0,d/2,c.zb);
 kput('vWood',[m[0],y,m[1]],vQ(c.ry,.32,0),[w,.06,d+.1],c.col.tim);
 for(const s of[-1,1]){const b=xmodAt(c,s*(w/2-.15),0,c.zb);xnBracket(b[0],y-.05,b[1],c.ry,d-.1,.45,.12,c.col.tim,'xArm');}};

/* ---------------------------------------------------------------- the context frames' doors and the arcade (MC2) */
/* a ghat house's boat store: a wide plank door under a beam, a mooring post before it */
XMOD_DRAW.boat=c=>{const wv=xmodWoodV();xmodReg(c,1.2,c.y+2.7);vnDoor(c.x,c.y,c.zb,c.ry,2.0,2.25,wv,c.col.tim,c.col.tim,false);
 const l=xmodAt(c,0,.12,c.zb);vB('vWood',l[0],c.y+2.3,l[1],2.6,.22,.26,c.ry,c.col.tim);
 const m=xmodAt(c,.9,.9,c.zb);vPst('vPost',m[0],c.y-c.P,m[1],.12,1.0,c.col.tim);};
/* a byre's door: a low wide plank door, a manger trough beside it */
XMOD_DRAW.byre=c=>{const wv=xmodWoodV();xmodReg(c,1.0,c.y+2.5);vnDoor(c.x,c.y,c.zb,c.ry,1.5,2.0,wv,c.col.tim,c.col.tim,false);
 const l=xmodAt(c,0,.12,c.zb);vB('vWood',l[0],c.y+2.05,l[1],2.0,.2,.24,c.ry,c.col.tim);
 const t=xmodAt(c,-1.15,.35,c.zb);vB('vWood',t[0],c.y,t[1],.7,.45,.4,c.ry,c.col.tim);xmodFlight(c,1.6);};
/* the arcade: pointed arches c.d out from the shop fronts, their slab roofing the walk, the walk paved at the plinth's height */
XMOD_DRAW.arcade=c=>{const d=c.d||2.2,h=Math.min(c.h-.15,2.95),dep=.45;vnReg('pointed arcade ('+c.slot+')',c.x,c.zb+d/2,c.wt/2,c.y+h+.4);
 xnArcade(c.x,c.y,c.zb+d-dep,0,c.wt,h,c.n,'xArchW',c.col.wall,dep,{open:true});
 vB('xWashB',c.x,c.y+h,c.zb+(d-dep)/2,c.wt,.3,d-dep,0,c.col.wall);
 if(c.P>.05)vB('vStone',c.x,c.y-c.P,c.zb+d/2,c.wt,c.P,d,0,c.col.stone);};

/* ---------------------------------------------------------------- a trade's yard (yard.<n>: c.x, c.z the patch's centre, c.w x c.d) */
const xmodYardPosts=(c,x0,x1,z,h)=>{for(const x of[x0,x1])vPst('vPost',x,0,z,.09,h,c.col.tim);vBeam([x0,h-.05,z],[x1,h-.05,z],.06,c.col.tim,'vWood');};
XMOD_DRAW.netrack=c=>{const w=Math.min(c.w,3.2);xmodReg(c,w/2,2);xmodYardPosts(c,c.x-w/2+.2,c.x+w/2-.2,c.z,1.9);
 vB('vClothB',c.x,.5,c.z,w-.6,1.3,.04,0,xC(0x8a7a5a));};
XMOD_DRAW.vats=c=>{const n=Math.max(2,Math.min(3,Math.floor(c.w/1.1))),dy=[0x2a3a8a,0xa8302a,0xc89a28];xmodReg(c,c.w/2,1);
 for(let i=0;i<n;i++){const x=c.x-(n-1)*.55+i*1.1;vPst('vClayPot',x,0,c.z,.42,.75,xC(0x9a5a38));vB('vClothB',x,.74,c.z,.6,.03,.6,0,xC(dy[i%3]));}};
XMOD_DRAW.frames=c=>{const w=Math.min(c.w,3.0);xmodReg(c,w/2,2);xmodYardPosts(c,c.x-w/2+.15,c.x+w/2-.15,c.z,1.8);
 vBeam([c.x-w/2+.15,.35,c.z],[c.x+w/2-.15,.35,c.z],.05,c.col.tim,'vWood');vB('vClothB',c.x,.45,c.z,w-.5,1.25,.03,0,c.col.cloth);};
XMOD_DRAW.kiln=c=>{const s=Math.min(1.5,c.d,c.w-.3);xmodReg(c,s/2+.2,2.2);vB('xWashB',c.x,0,c.z,s,1.1,s,0,xC(0x9a6a48));
 vPst('vClayPot',c.x,1.1,c.z,s*.32,.9,xC(0x7a4a30));for(let i=0;i<3;i++)vPst('vClayPot',c.x+s/2+.25,0,c.z-.4+i*.4,.14,.35,xC(0xa86a40));};
XMOD_DRAW.hives=c=>{const n=Math.max(2,Math.min(4,Math.floor(c.w/.8)));xmodReg(c,c.w/2,1);vB('vWood',c.x,0,c.z,n*.75,.4,.55,0,c.col.tim);
 for(let i=0;i<n;i++)vB('vWood',c.x-(n-1)*.375+i*.75,.4,c.z,.5,.5,.45,0,xC(0xb08a50));};
XMOD_DRAW.threshing=c=>{const s=Math.min(c.w-.2,c.d+.2,2.6);xmodReg(c,s/2,1);vB('vStone',c.x,0,c.z,s,.08,Math.min(s,c.d),0,c.col.stone);
 kput('vThatchB',[c.x+s*.2,.3,c.z],null,[.9,.5,.8],xC(0xc8a858));};
XMOD_DRAW.stall=c=>{const w=Math.min(c.w,2.8),d=Math.min(c.d,1.8);xmodReg(c,w/2,2);
 for(const s of[-1,1])vPst('vPost',c.x+s*(w/2-.15),0,c.z-d/2+.2,.08,1.7,c.col.tim);
 kput('vThatchB',[c.x,1.85,c.z],qEuler(-.25,0,0),[w,.1,d],xC(0xb09a58));vB('vWood',c.x,0,c.z+.1,w*.6,.45,.35,0,c.col.tim);};
XMOD_DRAW.mani=c=>{xmodReg(c,.6,3.2);vB('vStone',c.x,0,c.z,.9,.3,.9,0,c.col.stone);vPst('vPost',c.x,.3,c.z,.32,.85,c.col.gold||xC(0xc8a040));
 xnFlagpole(c.x+.6,0,c.z,3.0,c.col.cloth);};
XMOD_DRAW.rill=c=>{const w=c.w-.2;xmodReg(c,w/2,.5);vB('vStone',c.x,0,c.z,w,.12,.3,0,c.col.stone);
 for(const s of[-1,1])vB('vWood',c.x,0,c.z+s*(c.d/4+.15),w,.22,Math.max(.4,c.d/2-.4),0,xC(0x5a4a30));};

// prefix: cl
// ================================================================= CAMP LOADS & STRUCK-TENT PIECES: bayt rolls, poles, ruag, khurj, hearth, thorn
// Standalone prototypes for Catch-Bowl nomad bands striking/pitching camp, halting on the march, or loading caravans.
// Every piece rests cleanly on y = 0 (min_y = 0), is centered in XZ, and binds 100% PBR library materials (SV_LIB: goat,
// hair, patSadu, patSadu2, patKilim, wood, carved, rope, hide, rug, felt, stone, rock, earth, iron — zero untextured keys).

const CL_SADU_COLS=[0x8e3a24,0x1c1a18,0xe8dcc4,0xb08a3a,0x2c3448];

/* Oval cross-section point of a settled cloth roll at angle `a` (0 = top, PI = bottom), flattened slightly against y >= yFloor */
function clRollPt(yc,rz,ry,a,yFloor){
 const z=Math.sin(a)*rz;
 let y=yc+Math.cos(a)*ry;
 if(Math.cos(a)<-.45)y+=((-Math.cos(a)-.45)/.55)*ry*.16;
 return [Math.max(yFloor===undefined?.004:yFloor,y),z];
}

/* Striped black-and-dark-brown woven goat-hair saha roll along X (-len/2..+len/2), with spiral end-pleats, sadu selvedge, and rope lashings */
function clSahaRoll(len,rz,ry,nRopes,saduKey,o){
 o=o||{};const y0=o.y0||0,yc=y0+ry*.84+(nRopes>0?.013:.002),L2=len/2,sc=new THREE.Color(),sadu=saduKey||'patSadu';
 // Outer rolled saha cloth: lengthwise charcoal-black & dark-brown goat-hair strips with narrow cream/ecru warp selvedge bands
 const colf=(u,v)=>{
  const band=(u*8.0)%1,idx=Math.floor(u*8.0);
  if(band>.84&&band<.95)return sc.setRGB(2.95,2.65,2.18);   // natural cream/ecru warp selvedge stripe
  if(band<.045)return sc.setRGB(.55,.50,.46);               // whip-stitched seam
  const brown=(idx%2===1);
  const wv=.94+.1*Math.sin(v*len*18+idx*1.7);
  return brown?sc.setRGB(2.45*wv,1.52*wv,1.02*wv):sc.setRGB(.88*wv,.86*wv,.84*wv);
 };
 psurf('goat',(u,v)=>{const a=u*TAU,yz=clRollPt(yc,rz,ry,a,y0+.008);
  const cinch=clCinchFactor(v*len-L2,len,nRopes);
  return [(v-.5)*len,y0+(yz[0]-y0)*cinch,yz[1]*cinch];},24,Math.max(12,Math.round(len*7)),P('goat'),{colf,flip:true});
 // Longitudinal outer sadu selvedge flap tucked along the front-upper flank
 psurf(sadu,(u,v)=>{const a=1.02+u*.62,yz=clRollPt(yc,rz+.008,ry+.006,a,y0+.01);
  const cinch=clCinchFactor(v*len-L2,len,nRopes);
  return [(v-.5)*len*.97,y0+(yz[0]-y0)*cinch,yz[1]*cinch];},4,Math.max(8,Math.round(len*5)),null,{flip:true});
 // Visible multi-layer folded pleats & spiral cloth turns at both ends (x = -L2, +L2)
 for(const sx of [-1,1]){
  const ex=sx*L2;
  // Base end-cap of goat hair + 3 concentric spiral fold collars (hair, sadu, goat)
  const layers=[
   {mk:'goat',f:.94,dx:0,oz:0,oy:0,col:P('goat')},
   {mk:'hair',f:.74,dx:sx*.014,oz:.015*sx,oy:-.008,col:P('hair')},
   {mk:sadu,f:.52,dx:sx*.026,oz:-.012*sx,oy:.006,col:null},
   {mk:'goat',f:.30,dx:sx*.035,oz:.008*sx,oy:-.004,col:P('goat')}
  ];
  for(const L of layers){
   // Short protruding collar lip for each folded layer
   psurf(L.mk,(u,v)=>{const a=u*TAU,yz=clRollPt(yc+L.oy,rz*L.f,ry*L.f,a,y0+.012);
    return [ex+L.dx*v,yz[0],yz[1]+L.oz];},18,1,L.col,{flip:sx<0});
   // Flat pleated end-disc closing the layer
   psurf(L.mk,(u,v)=>{const a=u*TAU,rr_=v,yz=clRollPt(yc+L.oy,rz*L.f*rr_,ry*L.f*rr_,a,y0+.012);
    return [ex+L.dx,L.oy+yc+(yz[0]-(yc+L.oy)),(yz[1]-(L.oz))*1+L.oz];},16,2,L.col,{flip:sx>0,pole:[sx,0,0]});
  }
 }
 // Braided rope cinch bindings + carved wooden tension toggles
 if(nRopes>0){
  for(let k=0;k<nRopes;k++){
   const rx=nRopes===1?0:-len*.34+len*.68*k/(nRopes-1);
   clRopeWrap(rx,yc,rz*.97,ry*.97,y0,2,.013);
   // Carved wooden toggle (ukfa) at the top-front knot
   const ty=yc+ry*.76,tz=rz*.68;
   beam('carved',[rx-.075,ty+.018,tz+.018],[rx+.075,ty+.008,tz+.014],.016,P('woodD'),true,6);
   sph('rope',rx,ty+.014,tz+.006,.022,P('rope'),1,6);
  }
 }
}

function clCinchFactor(x,len,nRopes){
 if(!nRopes)return 1;
 let f=1;
 for(let k=0;k<nRopes;k++){
  const rx=nRopes===1?0:-len*.34+len*.68*k/(nRopes-1);
  const d=Math.abs(x-rx);
  if(d<.14)f-=Math.cos(d/.14*PI*.5)*.055;
 }
 return f;
}

/* Multi-turn braided rope binding hugging an oval (rz, ry) at x, clamped so underside touches y0 exactly (min_y = y0) */
function clRopeWrap(x,yc,rz,ry,y0,turns,rRope){
 rRope=rRope||.013;
 for(let t=0;t<turns;t++){
  const dx=(t-(turns-1)/2)*rRope*1.85,pts=[];
  for(let i=0;i<=24;i++){
   const a=i/24*TAU,yz=clRollPt(yc,rz+rRope*.55,ry+rRope*.55,a,y0+rRope);
   pts.push([x+dx,Math.max(y0+rRope,yz[0]),yz[1]]);
  }
  cord('rope',pts,rRope,P('rope'));
 }
}

/* #2: Tapered wooden tent-pole bundle (10 staggered poles, 2 multi-turn lashings, drawstring sadu/hide pegs bag with pegs) */
function clPoleBundle(scaleLen,y0){
 scaleLen=scaleLen||1;y0=y0||0;
 // 10 staggered poles in 3 tight nestled rows; bottom row rests on the two rope lashings so min_y == y0
 const specs=[
  // bottom row (4 poles)
  {dz:-.105,dy:.046,L:3.18,r0:.040,r1:.028,dk:1,fork:1},
  {dz:-.035,dy:.042,L:3.28,r0:.043,r1:.030,dk:0,fork:1},
  {dz: .035,dy:.042,L:3.06,r0:.041,r1:.029,dk:1,fork:0},
  {dz: .105,dy:.046,L:2.84,r0:.038,r1:.026,dk:0,fork:0},
  // middle row (4 poles)
  {dz:-.095,dy:.116,L:2.96,r0:.039,r1:.027,dk:0,fork:0},
  {dz:-.028,dy:.114,L:3.22,r0:.042,r1:.030,dk:1,fork:1},
  {dz: .038,dy:.114,L:2.72,r0:.038,r1:.026,dk:0,fork:0},
  {dz: .100,dy:.118,L:2.54,r0:.036,r1:.025,dk:1,fork:0},
  // top row (2 poles)
  {dz:-.036,dy:.182,L:2.42,r0:.036,r1:.025,dk:1,fork:0},
  {dz: .034,dy:.180,L:2.26,r0:.035,r1:.024,dk:0,fork:0}
 ];
 for(let i=0;i<specs.length;i++){
  const s=specs[i],L=s.L*scaleLen,xOff=((i%3)-1)*.06*scaleLen;
  const x0=-L/2+xOff,x1=L/2+xOff,py=y0+s.dy,pz=s.dz;
  const col=s.dk?P('woodD'):P('wood');
  beam('wood',[x0,py,pz],[x1,py+.006*(i%2?1:-1),pz+((i%2)-.5)*.012],s.r0,col,true,8,s.r1);
  // Iron ferrule shoe on heavy ridge-pole butts; carved V-cradle fork at the top end of main poles
  if(s.fork){
   beam('iron',[x0-.02,py,pz],[x0+.05,py,pz],s.r0*1.04,P('iron'),true,8);
   for(const fv of [-1,1])beam('carved',[x1-.04,py,pz],[x1+.08,py+fv*.032,pz+fv*.018],s.r1*.78,P('woodD'),true,6,s.r1*.48);
  }
 }
 // Two heavy multi-turn rope lashings with cross-frapping turns (underside touches y0 exactly)
 for(const lx of [-.76*scaleLen,.68*scaleLen]){
  clRopeWrap(lx,y0+.112,.155,.098,y0,4,.014);
  // Frapping cross-cord + wooden cinch toggle
  beam('rope',[lx-.055,y0+.215,-.06],[lx+.055,y0+.215,.06],.013,P('rope'),true,6);
  beam('carved',[lx-.06,y0+.232,.02],[lx+.06,y0+.228,-.02],.015,P('woodD'),true,6);
 }
 // Plump drawstring leather & sadu pegs bag tied onto the bundle, with notched wooden peg heads peeking out
 W(.06*scaleLen,y0+.215,.05,.18,()=>{
  // Bag body along local X (-0.22..+0.18), cinched neck at +0.14
  tube('hide',t=>[-.22+t*.38,.055+.015*Math.sin(t*PI),0],t=>{
   const b=t<.72?Math.sin(Math.pow(t/.72,.65)*PI*.88):(.36+(t-.72)/.28*.26);
   return [.115*b+.022,.092*b+.02];
  },12,12,P('hide'),{caps:true});
  // Woven sadu decorative band around the middle of the pegs bag
  tube('patSadu',t=>[-.12+t*.16,.066,0],()=>[.122,.098],4,12,null,{});
  // Cinched drawstring rope collar + tying cord down to the pole bundle
  ring('rope',.08,.062,0,.058,.012,P('rope'),0,0,PI/2,12);
  cord('rope',[[.08,.062,.06],[.04,-.06,.11],[-.02,-.12,.04]],.011,P('rope'));
  // 5 carved wooden tent-peg heads (awtad) peeking out of the bag mouth
  const pegs=[[.0,.08,.0,.14],[.02,.095,.032,.22],[-.01,.092,-.034,-.16],[.015,.062,.026,.08],[-.015,.058,-.024,-.08]];
  for(const pg of pegs){
   const px=.09+pg[0],py=pg[1],pz=pg[2];
   beam('carved',[px,py,pz],[px+.14,py+.035,pz+pg[3]*.16],.019,P('wood'),true,6,.024);
   // Notched rope-hook groove & domed mallet-struck peg crown
   beam('wood',[px+.13,py+.033,pz+pg[3]*.15],[px+.165,py+.042,pz+pg[3]*.19],.026,P('woodD'),true,6,.018);
  }
 });
}

/* #3: Accordion-folded woven tent wind-wall (ruag) ~1.15 x 0.65 x 0.28 m + two coiled guy-ropes with wooden tensioners (ukfa) */
function clRuagFolded(y0){
 y0=y0||0;
 const W0=1.14,D0=.64,nLayers=5,lh=.054;
 // 5 accordion-folded layers with rounded U-bends on alternating X ends
 for(let i=0;i<nLayers;i++){
  const ly=y0+i*lh,mk=(i===1||i===3)?'patSadu':(i===2?'hair':'goat');
  const col=mk==='goat'?P('goat'):(mk==='hair'?P('hair'):null);
  const wL=W0-.02*(i%2),dL=D0-.015*(i%3);
  boxBevel(mk,0,ly,0,wL,lh+.003,dL,0.014,col,((i%2)-.5)*.018);
  // Sadu geometric border strip along the front & back edges of the goat-hair layers
  if(mk==='goat'){
   for(const sz of [-1,1])box('patSadu',0,ly+.006,sz*(dL/2-.018),wL*.96,lh-.012,.042,null,0);
  }
  // Curved 180-degree accordion U-fold loop connecting layer i to layer i+1 on alternating ends
  if(i<nLayers-1){
   const side=(i%2===0)?1:-1,ux=side*(wL/2-.01),ym=ly+lh,rU=lh*.55;
   psurf(i%2?'patSadu':'goat',(u,v)=>{
    const a=(u-.5)*PI;
    return [ux+side*Math.cos(a)*(rU+.018),ym+Math.sin(a)*rU,(v-.5)*(dL*.96)];
   },6,6,i%2?null:P('goat'),{flip:side<0});
  }
 }
 const topY=y0+nLayers*lh;
 // Two dark leather packing straps buckled around the folded ruag stack (clamped to y0)
 for(const sx of [-.34,.34]){
  const pts=[
   [sx,y0+.008,-D0/2-.008],[sx,topY+.008,-D0/2-.008],
   [sx,topY+.008, D0/2+.008],[sx,y0+.008, D0/2+.008],[sx,y0+.008,-D0/2-.008]
  ];
  cord('hide',pts,.008,P('hideD'));
  box('iron',sx,topY+.004,.18,.042,.016,.048,0xb8924a);
 }
 // Two neat figure-eight / circular coils of hemp/goat-hair guy-ropes on top, each with a carved wooden tensioner (ukfa)
 for(const side of [-1,1]){
  const cx=side*.28,cz=(side<0?-.02:.03);
  W(cx,topY,cz,side*.24,()=>{
   // 3 concentric + stacked figure-eight / oval rope coils
   for(let c=0;c<3;c++){
    const rx=.165-c*.024,rz=.125-c*.018,ryC=.015+c*.014;
    const pts=[];
    for(let k=0;k<=24;k++){
     const a=k/24*TAU;
     // Slight figure-eight pinch in the middle + natural coil wave
     const pinch=1-.14*Math.pow(Math.cos(a),2);
     pts.push([Math.sin(a)*rx,ryC+.004*Math.sin(a*3+c),Math.cos(a)*rz*pinch]);
    }
    cord('rope',pts,.013,c===1?0xa48656:P('rope'));
   }
   // Cross-whipping tie holding the coil neat
   cord('rope',[[-.03,.008,-.11],[0,.058,0],[.03,.008,.11]],.010,P('rope'));
   // Carved wooden guy-rope tensioner (ukfa: curved hardwood toggle with V-notches & eye)
   W(.04,.052,.02,.45,()=>{
    beam('carved',[-.105,0,-.01],[.105,.012,.01],.020,P('woodD'),true,7,.016);
    ring('rope',-.07,.004,-.006,.024,.007,P('rope'),0,PI/2,0,8);
    beam('carved',[.085,.01,.008],[.125,.038,.015],.014,P('wood'),true,6,.009);
   });
  });
 }
}

/* Single plump khurj pannier pouch centered at origin (base at y = 0, outer face along +x or -x via `outSign`) */
function clKhurjBag(outSign,y0,saduKey){
 y0=y0||0;const sadu=saduKey||'patSadu',s=outSign||1;
 // Plump stuffed woven bag body (w = 0.34 along X, h = 0.46, d = 0.66 along Z), base cleanly at y0
 psurf(sadu,(u,v)=>{
  // u around bag perimeter, v from bottom (0) to mouth (1)
  const a=u*TAU;
  const bulge=Math.sin(Math.pow(v,.68)*PI*.92);
  const hw=.155+.038*bulge*(Math.sin(a)*s>0?1.22:.72);
  const hd=.30+.042*bulge;
  const x=Math.sin(a)*hw+s*.015*bulge;
  const z=Math.cos(a)*hd;
  const y=y0+.012+v*.435;
  return [x,y,z];
 },20,8,null,{flip:true});
 // Reinforced dark-leather bottom boot / base gusset sitting flat on y0 (min_y == y0)
 boxBevel('hide',0,y0,0,.31,.075,.60,.02,P('hideD'),0);
 // Decorative crimson/indigo wool kilim bottom band
 boxBevel('rug',0,y0+.068,0,.325,.085,.625,.018,s>0?P('rust'):P('indigo'),0);
 // Overlapping woven sadu top closure flap draping down the outer face (`s * x`)
 psurf(sadu,(u,v)=>{
  const z=(u-.5)*.64;
  // v=0 at inner bridge edge, arches over top at v=0.45, drapes down outer face to v=1
  let x,y;
  if(v<.46){const t=v/.46;x=lerp(-s*.14,s*.175,t);y=y0+.445+Math.sin(t*PI)*.045;}
  else{const t=(v-.46)/.54;x=s*(.188+.015*Math.sin(t*PI));y=lerp(y0+.445,y0+.21,t);}
  return [x,y,z];
 },8,8,null,{flip:s<0});
 // Two dark leather buckle straps & brass-toned iron buckles on the outer face
 for(const dz of [-.17,.17]){
  cord('hide',[[s*.13,y0+.46,dz],[s*.198,y0+.41,dz],[s*.202,y0+.24,dz],[s*.185,y0+.13,dz]],.011,P('hideD'));
  box('iron',s*.202,y0+.215,dz,.018,.042,.042,0xb8924a);
 }
 // Hanging wool tassels along outer flap hem & lower corners (tips strictly >= y0 + 0.025 m!)
 for(let i=0;i<5;i++){
  const tz=-.24+i*.12,tx=s*.202,ty=y0+.21,c=CL_SADU_COLS[(i+(s>0?0:2))%CL_SADU_COLS.length];
  beam('rug',[tx,ty,tz],[tx+s*.008,ty-.085,tz],.009,c,true,5);
  cone('rug',tx+s*.008,ty-.145,tz,.024,.065,c,6);
 }
 for(const sz of [-1,1]){
  const tx=s*.16,tz=sz*.31,ty=y0+.26,c=CL_SADU_COLS[sz>0?0:3];
  beam('rug',[tx,ty,tz],[tx,ty-.12,tz+sz*.01],.010,c,true,5);
  cone('rug',tx,ty-.19,tz+sz*.01,.028,.075,c,6);
 }
}

/* #4: Twin sadu-woven khurj saddlebags joined by a central slit bridge over a low rolled felt/leather pack pad */
function clKhurjPair(){
 // Low dark-brown camel-felt bolster tucked neatly beneath the central slit-bridge while both bags rest squarely on y = 0
 W(0,0,0,PI/2,()=>{
  psurf('felt',(u,v)=>{const a=(u-.5)*PI;return [(v-.5)*.54,Math.max(.004,.01+Math.cos(a)*.27),Math.sin(a)*.14];},10,4,P('feltB'),{flip:true});
 });
 // Left and right stuffed pannier bags resting at y = 0
 W(-.33,0,0,0,()=>clKhurjBag(-1,0,'patSadu'));
 W( .33,0,0,0,()=>clKhurjBag( 1,0,'patSadu'));
 // Woven sadu slit-bridge (two broad woven bands fore and aft of the central pommel/hump slit!)
 for(const sz of [-1,1]){
  const zc=sz*.185;
  psurf('patSadu',(u,v)=>{
   const x=lerp(-.28,.28,u),arch=Math.cos((u-.5)*PI)*.085;
   return [x,.425+arch,zc+(v-.5)*.21];
  },10,3,null,{flip:true});
  // Reinforced leather binding along the central slit rim
  cord('hide',[[-.24,.445,zc-sz*.10],[0,.515,zc-sz*.10],[.24,.445,zc-sz*.10]],.011,P('hideD'));
 }
}

/* #7: Struck-camp hearth stones ring (~1.3 m across) with grey-white cold ash mound & charred dead sticks */
function clStruckHearth(){
 const sc=new THREE.Color();
 // Cold wood & camel-dung ash mound: outer rim strictly at y = 0.000, rising to 0.095 m in the centre
 const rAsh=.56;
 psurf('earth',(u,v)=>{
  const a=u*TAU,r=v*rAsh;
  const lump=Math.sin(a*3+.7)*.008*v+Math.cos(a*5-.4)*.005*v;
  const h=(1-v*v)*.092+lump*(1-v);
  return [Math.cos(a)*r,v>.96?0:Math.max(0,h),Math.sin(a)*r];
 },24,8,0xffffff,{
  pole:[0,1,0],
  colf:(u,v)=>{
   // Pale grey-white cold ash at centre, mottled warm grey mid-ring, dark charcoal soot ring inside the stones
   const n=.92+.16*Math.sin(u*TAU*4+v*5);
   if(v<.48){const k=lerp(.78,.60,v/.48)*n;return sc.setRGB(k,k*.98,k*.94);}
   const t=(v-.48)/.52,k=lerp(.60,.20,t)*n;
   return sc.setRGB(k,k*.96,k*.92);
  }
 });
 // 6 cold charred firewood / acacia ember sticks & burnt dung-cake clods (no flame, no smoke — camp has struck)
 const sticks=[
  [[-.22,.035,-.08],[.16,.088,.06],.024],
  [[.18,.032,-.16],[-.12,.096,.12],.021],
  [[-.06,.042,.22],[.14,.072,-.18],.019],
  [[-.28,.025,.12],[-.04,.078,.04],.020],
  [[.06,.028,.26],[.26,.045,.05],.018],
  [[-.14,.028,-.26],[.08,.058,-.14],.017]
 ];
 for(const st of sticks)beam('wood',st[0],st[1],st[2],0x24201e,true,6,st[2]*.72);
 for(let i=0;i<5;i++){
  const a=i*1.25+.4,r=.12+(i%3)*.09;
  ellip('earth',Math.cos(a)*r,.055,Math.sin(a)*r,.055,.028,.045,0x2e2a27,a,7);
 }
 // Irregular ring of 13 fire-blackened desert cobbles (~1.30 m outer diameter, min_y == 0.000)
 const nStones=13;
 for(let i=0;i<nStones;i++){
  const a=i/nStones*TAU+rr(-.055,.055);
  const rad=.535+rr(-.04,.045);
  const cx=Math.cos(a)*rad,cz=Math.sin(a)*rad;
  const rx=rr(.13,.18),ry=rr(.072,.108),rz=rr(.115,.165);
  const yaw=a+rr(-.28,.28);
  const mk=(i%3===0)?'rock':'stone';
  const outerC=hc(pick(SVPAL.stone));
  // Custom cobble dome-boulder flattened at y = 0 so min_y == 0.000, soot-blackened on the inner hearth-facing side!
  W(cx,0,cz,yaw,()=>{
   const cCol=(u,v)=>{
    const ang=u*TAU;
    // In local frame rotated by `a`, -x/-z faces inward toward (0,0): dot with (-cos(yaw-a), -sin(yaw-a))
    const lx=Math.cos(ang),lz=Math.sin(ang);
    const inDot=-(lx*Math.cos(a-yaw)+lz*Math.sin(a-yaw)); // +1 facing fire, -1 facing outward desert
    const soot=clamp((inDot+.25)/.85,0,1)*(1-v*.35);
    return sc.setRGB(lerp(outerC.r,.045,soot*.88),lerp(outerC.g,.040,soot*.90),lerp(outerC.b,.038,soot*.90));
   };
   psurf(mk,(u,v)=>{
    const ang=u*TAU;
    // v=0 at flat ground contact ring, v=1 at crown
    const cr=Math.cos(v*PI*.5);
    const fac=1+.08*Math.sin(ang*3+i)-.06*Math.cos(ang*2-i);
    const px=Math.cos(ang)*rx*cr*fac*(v===0?.92:1);
    const pz=Math.sin(ang)*rz*cr*fac*(v===0?.92:1);
    const py=v===0?0:Math.sin(v*PI*.5)*ry*2*(.86+.08*Math.cos(ang*2+i));
    return [px,Math.max(0,py),pz];
   },12,5,0xffffff,{pole:[0,1,0],colf:cCol,flip:true});
  });
 }
}

/* #8: Cut desert acacia / ziziphus thorn brushwood bundle (~1.5 m long, rope-cinched waist, sharp spines, min_y = 0) */
function clThornBundle(len,rad,y0){
 len=len||1.52;rad=rad||.23;y0=y0||0;
 const L2=len/2,yc=y0+rad+.012;
 // 15 gnarled, crooked thorny stems cinched at the waist and splaying into forked thorny crowns at both ends
 const nStems=15;
 for(let i=0;i<nStems;i++){
  const a=i/nStems*TAU+(i%2)*.18;
  const rMid=rad*(.25+.62*((i*7)%11)/10);
  const rEnd=rad*(.55+.75*((i*5+3)%11)/10);
  const mz=Math.sin(a)*rMid,my=Math.max(y0+.024,yc+Math.cos(a)*rMid*.82);
  const ez=Math.sin(a+.22)*rEnd,ey=Math.max(y0+.022,yc+Math.cos(a+.22)*rEnd*.88);
  const bz=Math.sin(a-.18)*rEnd*.78,by=Math.max(y0+.020,yc+Math.cos(a-.18)*rEnd*.72);
  const xButt=-L2+((i*3)%5)*.045,xTip=L2-((i*4)%5)*.055;
  const col=P('thorn');
  const r0=.018+(i%3)*.004;
  // Crooked 4-segment main branch
  const p0=[xButt,by,bz],p1=[-len*.18,my+((i%3)-1)*.018,mz*.92],p2=[len*.16,my-((i%2)-.5)*.02,mz*.95],p3=[xTip,ey,ez];
  beam('wood',p0,p1,r0,col,true,5,r0*.88);
  beam('wood',p1,p2,r0*.88,col,true,5,r0*.76);
  beam('wood',p2,p3,r0*.76,col,true,5,r0*.52);
  // Forked lateral thorny twigs & pale-buff acacia spines
  for(const t of [.28,.58,.82]){
   const bx=lerp(p1[0],p3[0],t),by2=lerp(p1[1],p3[1],t),bz2=lerp(p1[2],p3[2],t);
   const sa=a+(t>.5?1:-1)*(.65+(i%3)*.22);
   const twLen=.18+(i%4)*.045;
   const ty=Math.max(y0+.018,by2+Math.cos(sa)*twLen*.72+.04);
   const tz=bz2+Math.sin(sa)*twLen;
   const tx=bx+.14;
   beam('wood',[bx,by2,bz2],[tx,ty,tz],.011,col,true,4,.005);
   // Sharp paired white/buff acacia thorns
   const spY=Math.max(y0+.012,ty+.028);
   beam('carved',[(bx+tx)/2,(by2+ty)/2,(bz2+tz)/2],[(bx+tx)/2+.035,spY,(bz2+tz)/2+(sa>PI?-.045:.045)],.005,P('wood'),true,4,.0015);
  }
 }
 // Two tight multi-turn rope bindings cinching the waist (underside touches y0) + drag loop at the butt end
 clRopeWrap(-.24*len/1.52,yc,rad*.76,rad*.72,y0,3,.013);
 clRopeWrap( .18*len/1.52,yc,rad*.78,rad*.74,y0,3,.013);
 // Braided rope drag-loop on the butt binding for dragging across the zariba gap
 const lx=-.24*len/1.52,pts=[];
 for(let k=0;k<=12;k++){
  const a=k/12*TAU;
  pts.push([lx-.12-Math.sin(a)*.14,Math.max(y0+.014,yc-.04+Math.cos(a)*.045),Math.cos(a)*.09]);
 }
 cord('rope',pts,.011,P('rope'));
}

/* #36: Dry-stone desert camp well head with forked acacia posts, cross-pole, leather delu bucket, removable cover & stone trough */
function clWellHead(){
 const sc=new THREE.Color();
 const wx=-.42,wz=-.06,rIn=.50,rOut=.82,curbH=.68;
 // Trampled damp earth & gravel apron around well & trough (outer edge strictly at y = 0.000)
 psurf('earth',(u,v)=>{
  const a=u*TAU,rx=1.42*v,rz=1.14*v;
  const h=(1-v*v)*.026*(.88+.12*Math.sin(a*5+.6));
  return [Math.cos(a)*rx+.08,v>.96?0:Math.max(0,h),Math.sin(a)*rz+.04];
 },24,5,0xffffff,{
  pole:[0,1,0],
  colf:(u,v)=>{
   const damp=clamp(1-v*1.15,0,1);
   return sc.setRGB(lerp(.58,.30,damp),lerp(.46,.24,damp),lerp(.34,.18,damp));
  }
 });
 // Dark stone well-shaft inner liner & deep shadowed water disc inside curb
 psurf('stone',(u,v)=>{
  const a=u*TAU;
  return [wx+Math.cos(a)*(rIn+.02),.02+v*(curbH-.05),wz+Math.sin(a)*(rIn+.02)];
 },20,4,0x28231e);
 psurf('lacq',(u,v)=>{
  const a=u*TAU,r=v*(rIn+.01);
  return [wx+Math.cos(a)*r,.05,wz+Math.sin(a)*r];
 },18,2,0x16282e,{pole:[0,1,0]});
 // Three staggered courses of dry-stone desert blocks + rope-worn coping slabs (min_y == 0.000)
 for(let c=0;c<3;c++){
  const nB=14,yB=c*.205,hB=.215,rM=(rIn+rOut)*.5+((c%2)-.5)*.015;
  for(let i=0;i<nB;i++){
   const a=(i+(c%2)*.5)/nB*TAU+rr(-.02,.02);
   const bx=wx+Math.cos(a)*rM,bz=wz+Math.sin(a)*rM;
   const bw=TAU*rM/nB*1.08,bd=(rOut-rIn)*rr(.92,1.04);
   const mk=((i+c)%4===0)?'rock':'stone';
   const col=((i+c)%3===0)?P('stoneD'):P('stone');
   boxBevel(mk,bx,yB,bz,bd,hB,bw,.024,col,-a);
  }
 }
 // Flat overhanging coping stones around curb rim (y = 0.60..0.68)
 for(let i=0;i<12;i++){
  const a=(i+.25)/12*TAU;
  const rM=(rIn-.02+rOut+.04)*.5;
  boxBevel('stone',wx+Math.cos(a)*rM,.60,wz+Math.sin(a)*rM,.38,.085,TAU*rM/12*1.08,.02,P('stone'),-a);
 }
 // Removable circular acacia-slat & stitched-hide sandstorm cover propped half-off against the rear (-z) of the curb
 W(wx,0,wz-.86,0,()=>{
  // Tilted ~62 deg leaning against rear curb stones, resting on y = 0.000 at z = -0.18..0
  const tilt=1.08,rc=.56;
  for(let s=-3;s<=3;s++){
   const sx=s*.15,halfL=Math.sqrt(Math.max(.04,rc*rc-sx*sx));
   const p0=[sx,.02,-Math.cos(tilt)*halfL*.35],p1=[sx,.02+Math.sin(tilt)*halfL*1.85,Math.cos(tilt)*halfL*1.45];
   beam('wood',p0,p1,.026,P('wood'),true,5,.024);
  }
  // Stitched rawhide cover skin stretched over the wooden slats + rope lift-handle
  psurf('hide',(u,v)=>{
   const a=u*TAU,r=v*rc*.94;
   const lx=Math.cos(a)*r,ll=(Math.sin(a)*r+rc)*.92;
   return [lx,.035+Math.sin(tilt)*ll,-.12+Math.cos(tilt)*ll];
  },18,3,P('hide'),{flip:true});
  for(const hy of [.28,.72]){
   const hz=-.12+hy/Math.tan(tilt);
   beam('carved',[-.44,hy,hz-.02],[.44,hy,hz-.02],.020,P('woodD'),true,5);
  }
  cord('rope',[[-.10,.56,.18],[0,.64,.14],[.10,.56,.18]],.012,P('rope'));
 });
 // Twin forked desert-acacia hardwood posts wedged beside curb at x = wx ± 0.86
 for(const s of [-1,1]){
  const px=wx+s*.86,pz=wz;
  // Base packing stones at y = 0
  boxBevel('rock',px+s*.08,0,pz-.08,.26,.18,.28,.03,P('stoneD'),.2*s);
  boxBevel('stone',px-s*.04,0,pz+.09,.22,.15,.24,.025,P('stone'),-.3*s);
  // Gnarled main post rising to fork crotch at y = 1.84 m
  beam('wood',[px,0,pz],[px+s*.02,.96,pz+.015],.068,P('woodD'),true,7,.060);
  beam('wood',[px+s*.02,.94,pz+.015],[px,.1+1.74,pz],.060,P('woodD'),true,7,.056);
  // Rawhide lashing below fork crotch
  ring('hide',px,1.78,pz,.062,.018,P('hideD'),PI/2,0,0,12);
  ring('hide',px,1.82,pz,.062,.018,P('hideD'),PI/2,0,0,12);
  // Fore & aft Y-fork tines cradling the cross-pole at y = 2.00 m
  beam('wood',[px,1.82,pz],[px+s*.01,2.18,pz-.16],.046,P('wood'),true,6,.032);
  beam('wood',[px,1.82,pz],[px+s*.01,2.18,pz+.16],.046,P('wood'),true,6,.032);
 }
 // Horizontal hardwood cross-pole windlass + crank peg + wound draw-rope coil
 const py=2.01;
 beam('carved',[wx-1.06,py,wz],[wx+1.08,py,wz],.048,P('wood'),true,8,.045);
 // Rawhide journal collars & wooden crank handle on +x end
 for(const s of [-1,1])ring('hide',wx+s*.86,py,wz,.054,.014,P('hideD'),0,PI/2,0,12);
 beam('carved',[wx+1.04,py,wz],[wx+1.04,py-.26,wz+.10],.024,P('woodD'),true,6,.020);
 beam('carved',[wx+1.04,py-.26,wz+.10],[wx+1.18,py-.26,wz+.10],.020,P('wood'),true,6,.018);
 // Multi-turn rope winding on cross-pole center
 for(let k=-4;k<=4;k++)ring('rope',wx+k*.024,py,wz,.058,.013,P('rope'),0,PI/2,0,12);
 // Taut vertical twisted draw-rope descending to stitched-leather delu bucket
 cord('rope',[[wx,py-.05,wz],[wx,1.34,wz+.01],[wx,1.18,wz+.02]],.013,P('rope'));
 // Iron/horn swivel ring + 3 bridle cords + crossed acacia mouth-sticks + bulbous wet leather delu bag
 ring('iron',wx,1.17,wz+.02,.028,.008,P('iron'),0,0,0,10);
 const by=.76,br=.165,bz=wz+.02;
 for(let k=0;k<3;k++){
  const a=k/3*TAU+.3;
  cord('rope',[[wx,1.15,bz],[wx+Math.cos(a)*br,by+.26,bz+Math.sin(a)*br]],.008,P('rope'));
 }
 ring('hide',wx,by+.255,bz,br,.016,P('hideD'),PI/2,0,0,14);
 beam('carved',[wx-br,by+.255,bz],[wx+br,by+.255,bz],.014,P('wood'),true,5);
 beam('carved',[wx,by+.255,bz-br],[wx,by+.255,bz+br],.014,P('wood'),true,5);
 psurf('hide',(u,v)=>{
  const a=u*TAU;
  // v=0 at tied bottom spout, v=1 at open leather rim
  const prof=v<.15?lerp(.022,.09,v/.15):lerp(.09,br,Math.sin((v-.15)/.85*PI*.58));
  return [wx+Math.cos(a)*prof,by+v*.255,bz+Math.sin(a)*prof];
 },16,6,P('hideD'),{flip:true});
 // Coiled tail of draw-rope resting on a flat stone at the front of the curb (+z)
 boxBevel('stone',wx-.28,0,wz+.92,.34,.08,.30,.02,P('stone'),.18);
 for(let c=0;c<3;c++)ring('rope',wx-.28,.088+c*.018,wz+.92,.105-c*.016,.012,P('rope'),PI/2,0,0,14);
 // Carved stone pouring chute bridging curb rim into the livestock watering trough on +x
 beam('stone',[wx+.76,.62,wz+.08],[.54,.44,.06],.075,P('stone'),true,6,.065);
 // Carved limestone & hide-lined livestock watering trough (hawd) on +x (min_y == 0.000)
 const tx=.88,tz=.10,tw=.62,td=1.42,th=.40,wall=.085;
 // Trough floor & four dressed-stone walls
 boxBevel('stone',tx,0,tz,tw,.09,td,.02,P('stoneD'),0);
 boxBevel('stone',tx-tw/2+wall/2,.07,tz,wall,th-.07,td,.02,P('stone'),0);
 boxBevel('stone',tx+tw/2-wall/2,.07,tz,wall,th-.07,td,.02,P('stone'),0);
 boxBevel('stone',tx,.07,tz-td/2+wall/2,tw-wall*1.6,th-.07,wall,.02,P('stoneD'),0);
 boxBevel('stone',tx,.07,tz+td/2-wall/2,tw-wall*1.6,th-.07,wall,.02,P('stoneD'),0);
 // Stitched rawhide liner folded over inner rim of trough + cool dark water fill
 ring('hide',tx,th-.01,tz-.35,.22,.014,P('hideD'),PI/2,0,0,12);
 psurf('lacq',(u,v)=>[tx+(u-.5)*(tw-wall*2.05),.30,tz+(v-.5)*(td-wall*2.05)],4,6,0x223e46);
}

// ---------------------------------------------------------------- STANDALONE DEFINITIONS
defBuilding({key:'tent-roll-small',name:'Rolled goat-hair tent (small)',seed:5701,cls:'prop',cat:'rack',kind:'tent roll',
 w:2.1,d:0.85,h:0.58,budget:18000,front:{x:0,z:.42,yaw:0},tags:{role:'camp load',setting:'outdoor'},
 note:'a struck small bayt roof cloth folded and rolled tight (~1.8 m), black-and-brown saha strips with sadu end-folds, cinched by two rope lashings',
 build(o){clSahaRoll(1.80,.25,.22,2,'patSadu',{y0:0});}});

defBuilding({key:'tent-roll-great',name:'Rolled goat-hair tent (great)',seed:5702,cls:'prop',cat:'rack',kind:'tent roll',
 w:2.9,d:0.95,h:0.68,budget:22000,front:{x:0,z:.48,yaw:0},tags:{role:'camp load',setting:'outdoor'},
 note:'a heavy great bayt roof cloth folded into a ~2.6 m roll, striped black-and-brown saha weave with pleated ends and three rope lashings',
 build(o){clSahaRoll(2.60,.30,.27,3,'patSadu',{y0:0});}});

defBuilding({key:'tent-roll-sheikh',name:"Rolled sheikh's bayt stack",seed:5703,cls:'prop',cat:'rack',kind:'tent roll',
 w:3.5,d:1.45,h:1.05,budget:36000,front:{x:0,z:.72,yaw:0},tags:{role:'camp load',setting:'outdoor',wealth:'rich'},
 note:"the sheikh's nine-pole bayt struck and stacked: two 3.2 m striped saha roof rolls with the crimson-and-ecru sadu qata curtain roll lashed atop",
 build(o){
  W(0,0,-.285,0,()=>clSahaRoll(3.20,.28,.25,2,'patSadu2',{y0:0}));
  W(0,0, .285,0,()=>clSahaRoll(3.20,.28,.25,2,'patSadu',{y0:0}));
  // Top crimson/ecru sadu dividing-curtain (qata) & valance roll nestled in the saddle between the two great roof rolls
  W(0,.41,0,0,()=>{
   psurf('patSadu',(u,v)=>{const a=u*TAU,yz=clRollPt(.20,.22,.19,a,.01);return [(v-.5)*2.84,yz[0],yz[1]];},20,14,null,{flip:true});
   for(const sx of [-1,1]){
    psurf('patSadu',(u,v)=>{const a=u*TAU,yz=clRollPt(.20,.21*v,.18*v,a,.01);return [sx*1.42,yz[0],yz[1]];},16,2,null,{flip:sx>0,pole:[sx,0,0]});
    ring('rug',sx*1.38,.20,0,.19,.018,P('crimson'),0,0,PI/2,16);
   }
  });
  // Three master rope lashings binding all three stacked rolls into a pyramid (underside touches y = 0.000)
  for(const rx of [-1.06,0,1.06]){
   const pts=[
    [rx,.015,-.52],[rx,.28,-.58],[rx,.56,-.32],[rx,.845,0],
    [rx,.56, .32],[rx,.28, .58],[rx,.015, .52],[rx,.015,-.52]
   ];
   cord('rope',pts,.015,P('rope'));
   beam('carved',[rx-.085,.865,.02],[rx+.085,.860,-.02],.018,P('woodD'),true,6);
  }
 }});

defBuilding({key:'tent-pole-bundle',name:'Lashed tent-pole bundle',seed:5704,cls:'prop',cat:'rack',kind:'pole bundle',
 w:3.55,d:0.75,h:0.55,budget:24000,front:{x:0,z:.38,yaw:0},tags:{role:'camp load',setting:'outdoor'},
 note:'ten tapered wooden bayt poles of staggered lengths tightly lashed at two points, with a leather-and-sadu drawstring pegs bag tied on top',
 build(o){clPoleBundle(1,0);}});

defBuilding({key:'tent-ruag-folded',name:'Folded ruag wall & guy-rope coils',seed:5705,cls:'prop',cat:'rack',kind:'folded wall',
 w:1.45,d:0.95,h:0.55,budget:22000,front:{x:0,z:.48,yaw:0},tags:{role:'camp load',setting:'outdoor'},
 note:'an accordion-folded striped sadu and goat-hair ruag wind-wall stack topped with two coiled guy-ropes and wooden ukfa tensioners',
 build(o){clRuagFolded(0);}});

defBuilding({key:'khurj-saddlebags',name:'Saddlebags (khurj) pair',seed:5706,cls:'prop',cat:'rack',kind:'saddlebags',
 w:1.25,d:1.05,h:0.72,budget:24000,front:{x:0,z:.52,yaw:0},tags:{role:'camp load',setting:'outdoor'},
 note:'plump twin sadu-woven khurj pannier bags joined by a slit bridge over a felt pack-pad, with leather buckle straps and wool tassels',
 build(o){clKhurjPair();}});

defBuilding({key:'struck-hearth-ring',name:'Struck-camp hearth ring',seed:5707,cls:'feature',cat:'rubble',kind:'hearth',
 w:1.75,d:1.75,h:0.35,budget:18000,front:{x:0,z:.88,yaw:0},tags:{role:'camp trace',setting:'outdoor'},
 note:'an irregular ring of thirteen fire-blackened desert cobbles enclosing cold grey-white wood and dung ash with dead charred sticks',
 build(o){clStruckHearth();}});

defBuilding({key:'zariba-thorn-bundle',name:'Zariba thorn brush bundle',seed:5708,cls:'prop',cat:'rack',kind:'thorn bundle',
 w:1.85,d:0.95,h:0.72,budget:18000,front:{x:0,z:.48,yaw:0},tags:{role:'herding',setting:'outdoor'},
 note:'a rope-cinched bundle of cut desert acacia and ziziphus thorn brushwood with a drag-loop for closing a zariba gate',
 build(o){clThornBundle(1.52,.23,0);}});

defBuilding({key:'zariba-thorn-pile',name:'Zariba thorn brush pile',seed:5709,cls:'feature',cat:'corral',kind:'thorn pile',
 w:2.75,d:2.25,h:1.25,budget:48000,front:{x:0,z:1.12,yaw:0},tags:{role:'herding',setting:'outdoor'},
 note:'five cut acacia thorn bundles stacked beside a fold while a zariba pen is pitched or dismantled',
 build(o){
  // Three base bundles at y = 0 + two stacked crosswise/pyramid bundles above
  W(-.06,0,-.46, .08,()=>clThornBundle(1.56,.23,0));
  W( .04,0, .02,-.05,()=>clThornBundle(1.62,.24,0));
  W(-.04,0, .48, .11,()=>clThornBundle(1.50,.22,0));
  W( .05,0,-.22,-.14,()=>clThornBundle(1.48,.22,.37));
  W(-.05,0, .24, .16,()=>clThornBundle(1.46,.22,.39));
 }});

defBuilding({key:'well-head',name:'Camp dry-stone well head',seed:5710,cls:'feature',cat:'well',kind:'well',
 w:3.10,d:2.45,h:2.30,budget:32000,front:{x:0,z:1.22,yaw:0},tags:{role:'well',job:'herding',setting:'outdoor'},
 note:'a coursed dry-stone desert well curb with half-drawn hide-and-slat cover, forked acacia posts, cross-pole windlass, rope-hung leather delu bucket and stone watering trough',
 build(o){clWellHead();}});

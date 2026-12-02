// ================================================================= TWINS — the ground's loose stuff, warm collars, decoy indicators and oases
// Each pass walks a lattice of cells over the box; a cell's draws are KRAND.hash(world, cell i, cell j, salt) and the index within it, so
// a tile built alone draws what it draws in a full build (biomes/WORLD.md). Where things lie comes from the host's fields
// (BIO.host.fields). Over the cold frozen scree (F.warm <= 0), strictly zero vascular or biological flora are placed (PLAN.md section 5,
// zone 5); every biological species gates on F.warm >= 0.08 and snow-free ground, seated on BIO.drawnH.
TWINS.FLORA_ITEMS=['fern','cushion','sedge','kbole','kcrown','sulfidecrust','iciclemoss','brimcup','erebuslotus','stromatolite','liverwort','samphire','obsbeard','wormwort','pyrobladder','quillwort','fumarolecrust','agateheath'];
TWINS.buildGround=function(R,q,box,route,warmBoxes,gopt){const K=KRAND,F=BIO.host.fields,H=BIO.host.terrainH,{smooth,mix,qEuler,TAU}=BIO.fn,P=TWINS.PAL,W=BIO.host.seed>>>0;
 q=q==null?1:q;box=box||[-R,-R,R,R];gopt=gopt||{};const decoy=!!gopt.decoy,brows=gopt.brows||[];
 const Yd=(x,z)=>BIO.drawnH?BIO.drawnH(x,z):H(x,z);
 const st={blocks:0,bigBlocks:0,obsidian:0,stones:0,cairns:0,cairnStones:0,ferns:0,cushions:0,
  sulfideLichen:0,icicleMoss:0,liverwort:0,obsidianBeard:0,pyroBladder:0,agateHeath:0};
 const u=(h,k)=>K.unit(K.hash(h,k));
 const pick=(a,h)=>a[Math.floor(u(h,99)*a.length)%a.length];
 const cells=(c,salt,fn,b)=>{b=b||box;for(let j=Math.floor(b[1]/c);j<Math.ceil(b[3]/c);j++)for(let i=Math.floor(b[0]/c);i<Math.ceil(b[2]/c);i++)fn(i,j,i*c,j*c,K.hash(W,i,j,salt));};
 const inBox=(x,z)=>x>box[0]+3&&x<box[2]-3&&z>box[1]+3&&z<box[3]-3&&BIO.mask(x,z)>0;
 /* a rock sits on the drawn ground (Yd), and only where the drawn ground and the land (H) agree within its own size: where a coarse tile's
    chord cuts a crest or a hollow (up to 3 m off), a rock on the mesh would float or sink against the land; none goes there (99: the rests check) */
 const seat=(x,z,s)=>{const yd=Yd(x,z),d=yd-H(x,z);return d>s*.25+.1||d<-s*.6-.1?null:yd;};
 const level=(x,z,s)=>Math.abs(Yd(x,z)-H(x,z))<=s*.5+.1;   /* a plant on the ground: the same rule, its own size (the cushions, the sedge) */
 // ---- blocks: up to 2 candidates a 20 m cell; basalt where the scree is, obsidian where the coulee sheds; size by a power law (to ~6 m)
 cells(20,0x7B15,(i,j,x0,z0,h)=>{for(let k=0;k<2;k++){const hk=K.hash(h,k),x=x0+20*u(hk,1),z=z0+20*u(hk,2);if(!inBox(x,z))continue;
   const fc=F.face(x,z);if(fc>.45||F.path(x,z)>.05||F.warm(x,z)>.5)continue;
   const ob=F.obsidian(x,z),w=Math.max(F.scree(x,z)*.3,F.talus(x,z),F.blocks?F.blocks(x,z):0),r=u(hk,3);if(r>w*.5*q)continue;
   const glass=u(hk,14)<ob*.85,s=(glass?.45:.4)*Math.pow(1-u(hk,4)*.985,-.55),big=s>2.2;BIO.range=big?2600:900;
   const y=seat(x,z,s);if(y==null)continue;const name=glass?'obsidian':'boulder',c=glass?pick(P.obsidian,hk):u(hk,6)<.08?pick(P.oxid,hk):u(hk,7)<.35?pick(P.rubble,hk):pick(P.basalt,hk);
   BIO.put(name,[x,y+s*.2,z],qEuler((u(hk,8)-.5)*.6,u(hk,9)*TAU,(u(hk,10)-.5)*.6),[s*mix(.8,1.3,u(hk,11)),s*mix(.6,1,u(hk,12)),s*mix(.8,1.3,u(hk,13))],c);
   if(glass)st.obsidian++;else st.blocks++;if(big)st.bigBlocks++;}});
 // ---- the boulder field: where F.blocks is set
 if(F.blocks)cells(5,0xB0F1,(i,j,x0,z0,h)=>{const x=x0+5*u(h,1),z=z0+5*u(h,2);if(!inBox(x,z))return;const w=F.blocks(x,z);if(w<.02||u(h,2)>w*.42*q)return;
  if(F.face(x,z)>.4||F.path(x,z)>.05||F.warm(x,z)>.4||F.snow(x,z)>.6)return;
  const glass=u(h,3)<F.obsidian(x,z)*.8,s=mix(.3,1.4,Math.pow(u(h,4),1.8)),y=seat(x,z,s);if(y==null)return;BIO.range=s>.9?700:420;
  BIO.put(glass?'obsidian':'block',[x,y+s*.2,z],qEuler((u(h,5)-.5)*.7,u(h,6)*TAU,(u(h,7)-.5)*.7),[s*mix(.8,1.3,u(h,8)),s*mix(.55,.95,u(h,9)),s*mix(.8,1.3,u(h,10))],glass?pick(P.obsidian,h):u(h,11)<.3?pick(P.rubble,h):pick(P.basalt,h));
  st.field=(st.field==null?0:st.field)+1;if(glass)st.obsidian++;else st.blocks++;});
 // ---- stones: the shattered surface's small stuff, none on the faces or the route
 cells(14,0x5705,(i,j,x0,z0,h)=>{const x=x0+14*u(h,1),z=z0+14*u(h,2);if(!inBox(x,z))return;
  const sl=F.slope(x,z);if(F.face(x,z)>.3||F.path(x,z)>.1||F.snow(x,z)>.65||u(h,3)>.24*q*smooth(.9,.3,sl))return;
  const s=mix(.1,.45,Math.pow(u(h,4),2)),y=seat(x,z,s);if(y==null)return;BIO.range=260;const ob=u(h,9)<F.obsidian(x,z)*.7;
  BIO.put(ob?'obsidian':'stone',[x,y+s*.2,z],qEuler((u(h,5)-.5)*.4,u(h,6)*TAU,(u(h,7)-.5)*.4),[s,s,s],ob?pick(P.obsidian,h):u(h,8)<.3?pick(P.rubble,h):pick(P.basalt,h));
  if(ob)st.obsidian++;else st.stones++;});
 // ---- the cairns along the route: every ~110 m, 2.6 m to one side then the other, four to six stones stacked, the cap in sulphur
 if(route&&route.length>1){let acc=0,side=1,n=0;const sp=110;
  for(let i=1;i<route.length;i++){const a=route[i-1],b=route[i],L=Math.hypot(b[0]-a[0],b[1]-a[1]);if(L<1e-6)continue;const d=[(b[0]-a[0])/L,(b[1]-a[1])/L];
   for(let t=sp-acc;t<L;t+=sp){const hk=K.hash(W,n,0,0xCA12),x=a[0]+d[0]*t-d[1]*2.6*side,z=a[1]+d[1]*t+d[0]*2.6*side;side=-side;n++;
    if(BIO.mask(x,z)<=0)continue;let y=Yd(x,z);const k=4+Math.floor(u(hk,1)*3);BIO.range=1400;
    for(let m=0;m<k;m++){const s=mix(.62,.26,m/(k-1))*mix(.9,1.15,u(hk,10+m)),top=m===k-1;
     BIO.put('cairnstone',[x+(u(hk,20+m)-.5)*.12,y+s*.32,z+(u(hk,30+m)-.5)*.12],qEuler((u(hk,40+m)-.5)*.25,u(hk,50+m)*TAU,(u(hk,60+m)-.5)*.25),[s,s*.8,s],top?pick(P.sulphur,hk):pick(P.basalt,K.hash(hk,m)));
     y+=s*.5;st.cairnStones++;}
    st.cairns++;}
   acc=(acc+L)%sp;}}
 // ---- the warm collars: strictly gated on F.warm >= 0.08 and snow-free ground
 (warmBoxes||[]).forEach(wb=>{
  cells(1.6,0xC011,(i,j,x0,z0,h)=>{const x=x0+1.6*u(h,1),z=z0+1.6*u(h,2),w=F.warm(x,z);if(w<.08||F.snow(x,z)>.25||!inBox(x,z))return;
   if(F.path(x,z)>.2||F.face(x,z)>.55)return;const y=Yd(x,z);
   if(w>=.35&&u(h,3)<smooth(.35,.85,w)*.55*q){const s=mix(.4,.95,u(h,4))*mix(.75,1,w);BIO.range=220;
    BIO.put('fern',[x,y+.02,z],qEuler((u(h,5)-.5)*.2,u(h,6)*TAU,(u(h,7)-.5)*.2),[s,s*mix(.8,1.15,u(h,8)),s],pick(P.fern,h));st.ferns++;}
   else if(u(h,9)<smooth(.08,.5,w)*.32*q){const s=mix(.12,.42,Math.pow(u(h,10),1.4));if(!level(x,z,s))return;BIO.range=200;
    BIO.put('cushion',[x,y-.03,z],qEuler(0,u(h,11)*TAU,0),[s,s*mix(.7,1.1,u(h,12)),s*mix(.8,1.2,u(h,13))],pick(P.cushion,h));st.cushions++;}},wb);
  /* decoy-mouth sulfur lichen (sulfide-lichen): heavy golden-chartreuse crusts at H2S-weeping decoy portals, sparse trace at sweet-aired tubes */
  cells(1.5,0x5F1D,(i,j,x0,z0,h)=>{const x=x0+1.5*u(h,1),z=z0+1.5*u(h,2),w=F.warm(x,z);if(w<(decoy?.12:.52)||F.snow(x,z)>.22||!inBox(x,z))return;
   if(F.path(x,z)>.25)return;const ch=decoy?(.36+.46*smooth(.14,.75,w))*q:.032*smooth(.52,.85,w)*q;if(u(h,3)>ch)return;
   const s=mix(.14,.38,u(h,4));BIO.range=180;
   BIO.put('sulfidecrust',[x,Yd(x,z)+.01,z],qEuler((u(h,5)-.5)*.18,u(h,6)*TAU,(u(h,7)-.5)*.18),[s,s*.65,s*mix(.85,1.2,u(h,8))],pick(P.sulfide,h));st.sulfideLichen++;},wb);
  /* steam-liverwort and pyroduct-bladder on damp condensing breath thresholds and sheltered collapse ledges */
  cells(1.7,0x117E,(i,j,x0,z0,h)=>{const x=x0+1.7*u(h,1),z=z0+1.7*u(h,2),w=F.warm(x,z);if(w<.24||F.snow(x,z)>.2||!inBox(x,z))return;
   if(F.path(x,z)>.2||F.face(x,z)>.55)return;const y=Yd(x,z);
   if(w>=.28&&u(h,3)<smooth(.28,.78,w)*.34*q){const s=mix(.2,.48,u(h,4));BIO.range=180;
    BIO.put('liverwort',[x,y+.01,z],qEuler((u(h,5)-.5)*.15,u(h,6)*TAU,(u(h,7)-.5)*.15),[s,s*.55,s],pick(P.liverwort,h));st.liverwort++;}
   else if(u(h,9)<smooth(.24,.72,w)*.24*q){const s=mix(.18,.4,u(h,10));BIO.range=180;
    BIO.put('pyrobladder',[x,y-.01,z],qEuler((u(h,11)-.5)*.18,u(h,12)*TAU,(u(h,13)-.5)*.18),[s,s*mix(.85,1.2,u(h,14)),s],pick(P.bladder,h));st.pyroBladder++;}},wb);
  /* obsidian-beard in warm rock cracks; copper agate-heath on dry sweet-aired outer rims */
  cells(2.1,0x0B5B,(i,j,x0,z0,h)=>{const x=x0+2.1*u(h,1),z=z0+2.1*u(h,2),w=F.warm(x,z);if(w<.10||F.snow(x,z)>.2||!inBox(x,z))return;
   if(F.path(x,z)>.2||F.face(x,z)>.55)return;const y=Yd(x,z);
   if(w>=.14&&u(h,3)<(.18+.28*F.obsidian(x,z)+.16*smooth(.12,.5,F.slope(x,z)))*smooth(.14,.6,w)*q){const s=mix(.14,.32,u(h,4));BIO.range=170;
    BIO.put('obsbeard',[x,y-.01,z],qEuler((u(h,5)-.5)*.22,u(h,6)*TAU,(u(h,7)-.5)*.22),[s,s*mix(.85,1.25,u(h,8)),s],pick(P.obsbeard,h));st.obsidianBeard++;}
   else if(!decoy&&w<=.44&&u(h,9)<.26*smooth(.10,.2,w)*smooth(.44,.28,w)*q){const s=mix(.22,.48,u(h,10));BIO.range=190;
    BIO.put('agateheath',[x,y+.01,z],qEuler((u(h,11)-.5)*.16,u(h,12)*TAU,(u(h,13)-.5)*.16),[s,s*mix(.75,1.05,u(h,14)),s],pick(P.heath,h));st.agateHeath++;}},wb);});
 // ---- tube-brow and rim drip-moss: hangs under warm condensing tube arches (hangAt) or drapes damp warm rock steps
 brows.forEach(br=>{const wb=[br.x-br.r,br.z-br.r,br.x+br.r,br.z+br.r];
  cells(1.4,0x1C1C,(i,j,x0,z0,h)=>{const x=x0+1.4*u(h,1),z=z0+1.4*u(h,2);if(Math.hypot(x-br.x,z-br.z)>br.r)return;
   if(x<=box[0]+4||x>=box[2]-4||z<=box[1]+4||z>=box[3]-4)return;
   const w=F.warm(x,z);if(w<.12||F.snow(x,z)>.22)return;
   const cy=br.hang?br.hang(x,z):null;
   if(cy!=null&&isFinite(cy)){if(u(h,3)>.48*q)return;const s=mix(.28,.72,u(h,4));BIO.range=190;
    BIO.put('iciclemoss',[x,cy-.03,z],qEuler((u(h,5)-.5)*.12,u(h,6)*TAU,(u(h,7)-.5)*.12),[s,s*mix(.85,1.3,u(h,8)),s],pick(P.iciclemoss,h));st.icicleMoss++;}
   else if(BIO.mask(x,z)>0&&F.path(x,z)<.15&&F.slope(x,z)>.18&&u(h,9)<.24*smooth(.18,.6,w)*q){const s=mix(.24,.52,u(h,10));BIO.range=180;
    BIO.put('iciclemoss',[x,Yd(x,z)+s*.48,z],qEuler((u(h,11)-.5)*.16,u(h,12)*TAU,(u(h,13)-.5)*.16),[s,s*mix(.8,1.15,u(h,14)),s],pick(P.iciclemoss,h));st.icicleMoss++;}},wb);});
 BIO.range=null;return st;};
// ---------------------------------------------------------------- THE OASES, SEEPS, SUMPS AND ICE-TOWER COLLARS (stations 2-6: KTHERM zonation)
// Placed strictly by ground temperature (F.heat) and warm breath (F.warm >= 0.08), never on frozen scree.
TWINS.buildOasis=function(q,opt){const K=KRAND,F=BIO.host.fields,H=BIO.host.terrainH,{smooth,mix,qEuler,TAU}=BIO.fn,P=TWINS.PAL,W=BIO.host.seed>>>0;
 q=q==null?1:q;
 const st={sedge:0,oasisFerns:0,oasisCushions:0,pines:0,needles:0,sulfideLichen:0,icicleMoss:0,brimstoneCup:0,erebusLotus:0,
  stromatolite:0,liverwort:0,samphire:0,obsidianBeard:0,wormwort:0,pyroBladder:0,quillwort:0,fumaroleCrust:0,agateHeath:0};
 if(!opt||!F.heat)return st;
 const Yd=(x,z)=>BIO.drawnH?BIO.drawnH(x,z):H(x,z);
 const level=(x,z,s)=>Math.abs(Yd(x,z)-H(x,z))<=s*.5+.1;   /* only where the drawn ground and the land agree within the plant's size (99: the rests check) */
 const u=(h,k)=>K.unit(K.hash(h,k)),pick=(a,h)=>a[Math.floor(u(h,99)*a.length)%a.length],X={};
 const dry=opt.dry||(()=>true),wind=opt.wind||[1,0],wa=Math.atan2(-wind[1],wind[0]),margin=opt.margin||null;
 const cells=(c,salt,b,fn)=>{for(let j=Math.floor(b[1]/c);j<Math.ceil(b[3]/c);j++)for(let i=Math.floor(b[0]/c);i<Math.ceil(b[2]/c);i++)fn(i*c,j*c,K.hash(W,i,j,salt));};
 const groundOk=(x,z)=>BIO.mask(x,z)>0&&dry(x,z)&&F.path(x,z)<.3&&F.face(x,z)<.5&&F.warm(x,z)>=.08&&F.snow(x,z)<.25;
 const cls=(x,z)=>{for(const k of TWINS.XKEYS)X[k]=0;F.cls(x,z,X);return X;};
 (opt.boxes||[]).forEach(b=>{
  // 1. brimstone needles on fumarole sulphur (70 C and over)
  cells(1.4,0x5A11,b,(x0,z0,h)=>{const x=x0+1.4*u(h,1),z=z0+1.4*u(h,2),t=F.heat(x,z);if(t==null||t<70||!groundOk(x,z))return;const c=cls(x,z);if(c.sulph<.3||u(h,3)>c.sulph*.6*q)return;
   const s=mix(.08,.26,u(h,4));BIO.range=140;BIO.put('needles',[x,Yd(x,z)-.01,z],qEuler((u(h,5)-.5)*.3,u(h,6)*TAU,(u(h,7)-.5)*.3),[s,s,s],pick(P.brim,h));st.needles++;});
  // 2. bobby-sock sedge on warm turf (12-36 C; 2.5+ C on lukewarm iron seep) and fumarole-ferns in warm stones
  cells(1.1,0x5ED6,b,(x0,z0,h)=>{const x=x0+1.1*u(h,1),z=z0+1.1*u(h,2),t=F.heat(x,z);const tLo=opt.seep?2.5:12;if(t==null||t<tLo||t>36||!groundOk(x,z))return;const c=cls(x,z);
   if(c.sinter>.45||c.mud>.3||(!opt.seep&&c.mat>.5)||c.sulph>.3)return;const y=Yd(x,z),turfW=opt.seep?Math.max(c.turf,.55*smooth(2.5,6,t)):c.turf;
   if(!opt.sump&&!opt.erebus&&turfW>.2&&u(h,3)<turfW*smooth(tLo,tLo+4,t)*smooth(36,30,t)*.6*q){const s=mix(.3,.6,u(h,4));if(!level(x,z,s))return;BIO.range=180;
    BIO.put('sedge',[x,y+.01,z],qEuler((u(h,5)-.5)*.2,u(h,6)*TAU,(u(h,7)-.5)*.2),[s,s*mix(.85,1.2,u(h,8)),s],pick(P.sedge,h));st.sedge++;}
   else if(F.warm(x,z)>=(opt.seep?.15:.35)&&c.turf<.5&&u(h,9)<(opt.seep?.38:.14)*q*smooth(tLo,tLo+3,t)*smooth(32,26,t)){const s=mix(.35,.8,u(h,10));BIO.range=200;
    BIO.put('fern',[x,y+.02,z],qEuler((u(h,11)-.5)*.2,u(h,12)*TAU,(u(h,13)-.5)*.2),[s,s,s],pick(P.fern,h));st.oasisFerns++;}});
  // 3. cinder-cushions in the periglacial ring (3-15 C)
  cells(2.2,0xC05A,b,(x0,z0,h)=>{const x=x0+2.2*u(h,1),z=z0+2.2*u(h,2),t=F.heat(x,z);if(t==null||t<3||t>15||!groundOk(x,z))return;const c=cls(x,z);if(c.sinter>.3||c.mud>.2)return;
   if(u(h,3)>.32*q*smooth(3,6,t)*smooth(15,11,t))return;const s=mix(.15,.5,Math.pow(u(h,4),1.3));if(!level(x,z,s))return;BIO.range=200;
   BIO.put('cushion',[x,Yd(x,z)-.03,z],qEuler(0,u(h,5)*TAU,0),[s,s*mix(.7,1.1,u(h,6)),s*mix(.8,1.2,u(h,7))],pick(P.cushion,h));st.oasisCushions++;});
  // 4. dwarf agate-pine krummholz on drier warm margins (8-18 C)
  if(opt.pines)cells(5,0x91E5,b,(x0,z0,h)=>{const x=x0+5*u(h,1),z=z0+5*u(h,2),t=F.heat(x,z);if(t==null||t<8||t>18||!groundOk(x,z))return;const c=cls(x,z);
   if(c.sinter>.2||c.mud>.1||c.mat>.2||c.turf>.6||u(h,3)>.3*q*smooth(8,10,t)*smooth(18,15,t))return;
   const Hh=mix(1.8,3.8,u(h,4)),y=Yd(x,z),a=wa+(u(h,5)-.5)*.5,cr=mix(.9,1.6,u(h,6));BIO.range=600;
   BIO.put('kbole',[x,y-.1,z],qEuler(0,a,0),[Hh*.9,Hh,Hh*.9],pick(P.agate,h));
   BIO.put('kcrown',[x+Math.cos(a)*.35*cr,y+Hh*.92,z-Math.sin(a)*.35*cr],qEuler(0,a,0),[cr,cr*mix(.7,1,u(h,7)),cr],pick(P.needle,h));st.pines++;});
  // 5. sulfide-lichen on H2S-weeping fumarole lips and poisoned sump rims
  cells(1.8,0x5CF2,b,(x0,z0,h)=>{const x=x0+1.8*u(h,1),z=z0+1.8*u(h,2),t=F.heat(x,z);const tLo=opt.seep?2.5:10;if(t==null||t<tLo||t>72||!groundOk(x,z))return;const c=cls(x,z);
   const wS=opt.sump?(.42*smooth(12,35,t)):opt.seep?(.18*smooth(2.5,6,t)):c.sulph>.08?(.48*c.sulph):(.05*smooth(28,55,t));
   if(wS<=.01||u(h,3)>wS*q)return;const s=mix(.14,.38,u(h,4));BIO.range=175;
   BIO.put('sulfidecrust',[x,Yd(x,z)+.01,z],qEuler((u(h,5)-.5)*.18,u(h,6)*TAU,(u(h,7)-.5)*.18),[s,s*.65,s*mix(.85,1.2,u(h,8))],pick(P.sulfide,h));st.sulfideLichen++;});
  // 6. fumarole-crust (crimson-violet iron-alum crust on 46-88 C acid vents, cauldrons and hot spring throats; 24-88 C on Erebus fumaroles & lavasump rim)
  if(!opt.seep)cells(1.7,0xFC21,b,(x0,z0,h)=>{const x=x0+1.7*u(h,1),z=z0+1.7*u(h,2),t=F.heat(x,z);const tLo=opt.erebus||opt.sump?24:46;if(t==null||t<tLo||t>88||!groundOk(x,z))return;const c=cls(x,z);
   const wF=Math.max(c.sulph,c.mud*.8,c.sinter*.55,opt.sump?.6:0,opt.erebus?.55:0)*smooth(tLo,tLo+10,t)*smooth(88,76,t);
   if(wF<.08||u(h,3)>wF*.46*q)return;const s=mix(.16,.44,u(h,4));BIO.range=175;
   BIO.put('fumarolecrust',[x,Yd(x,z)+.01,z],qEuler((u(h,5)-.5)*.18,u(h,6)*TAU,(u(h,7)-.5)*.18),[s,s*.7,s*mix(.85,1.2,u(h,8))],pick(P.fumarolecrust,h));st.fumaroleCrust++;});
  // 7. vent-tube-wormwort (42-76 C opaline chimney clusters at hot spring & cauldron throats)
  if(!opt.sump&&!opt.seep)cells(1.5,0x7B77,b,(x0,z0,h)=>{const x=x0+1.5*u(h,1),z=z0+1.5*u(h,2),t=F.heat(x,z);if(t==null||t<42||t>76||!groundOk(x,z))return;const c=cls(x,z);
   const mW=margin?margin(x,z):0,wT=Math.max(c.sinter*.75,c.mat*.55,mW*.9)*smooth(42,50,t)*smooth(76,68,t);
   if(wT<.12||u(h,3)>wT*.42*q)return;const s=mix(.18,.42,u(h,4));BIO.range=180;
   BIO.put('wormwort',[x,Yd(x,z)-.01,z],qEuler((u(h,5)-.5)*.16,u(h,6)*TAU,(u(h,7)-.5)*.16),[s,s*mix(.85,1.25,u(h,8)),s],pick(P.wormwort,h));st.wormwort++;});
  // 8. sinter-stromatolite (36-70 C living terraced cushions on spring & basin lips)
  if(!opt.sump&&!opt.seep)cells(1.9,0x5720,b,(x0,z0,h)=>{const x=x0+1.9*u(h,1),z=z0+1.9*u(h,2),t=F.heat(x,z);if(t==null||t<36||t>70||!groundOk(x,z))return;const c=cls(x,z);
   const mW=margin?margin(x,z):0,wM=Math.max(c.sinter,c.mat,mW*.7)*smooth(36,44,t)*smooth(70,62,t);
   if(wM<.18||u(h,3)>wM*.38*q)return;const s=mix(.22,.56,u(h,4));BIO.range=190;
   BIO.put('stromatolite',[x,Yd(x,z)-.01,z],qEuler((u(h,5)-.5)*.12,u(h,6)*TAU,(u(h,7)-.5)*.12),[s,s*mix(.75,1.15,u(h,8)),s],pick(P.stromatolite,h));st.stromatolite++;});
  // 9. brimstone-cup (24-56 C waxy crimson-and-ochre cups on warm sinter & runoff aprons)
  if(!opt.sump&&!opt.seep)cells(1.6,0xBC09,b,(x0,z0,h)=>{const x=x0+1.6*u(h,1),z=z0+1.6*u(h,2),t=F.heat(x,z);if(t==null||t<24||t>56||!groundOk(x,z))return;const c=cls(x,z);
   const mW=margin?margin(x,z):0,wB=Math.max(c.sinter*.85,c.mat,mW*.65)*smooth(24,30,t)*smooth(56,48,t);
   if(wB<.14||u(h,3)>wB*.42*q)return;const s=mix(.12,.28,u(h,4));BIO.range=170;
   BIO.put('brimcup',[x,Yd(x,z),z],qEuler((u(h,5)-.5)*.16,u(h,6)*TAU,(u(h,7)-.5)*.16),[s,s*mix(.85,1.2,u(h,8)),s],pick(P.brimcup,h));st.brimstoneCup++;});
  // 10. mudpot-samphire (16-64 C acid-tolerant succulent ringing kaolinite mud pots & acid ash)
  if(opt.mud||opt.sump||opt.erebus)cells(1.6,0x5A3F,b,(x0,z0,h)=>{const x=x0+1.6*u(h,1),z=z0+1.6*u(h,2),t=F.heat(x,z);if(t==null||t<16||t>64||!groundOk(x,z))return;const c=cls(x,z);
   const wP=Math.max(c.mud*2,c.ash*.75,opt.mud?Math.max(c.mat*.45,c.sulph*.55):0)*smooth(16,22,t)*smooth(64,54,t);
   if(wP<.12||u(h,3)>wP*.48*q)return;const s=mix(.18,.38,u(h,4));BIO.range=175;
   BIO.put('samphire',[x,Yd(x,z)-.01,z],qEuler((u(h,5)-.5)*.18,u(h,6)*TAU,(u(h,7)-.5)*.18),[s,s*mix(.85,1.2,u(h,8)),s],pick(P.samphire,h));st.samphire++;});
  // 11. tarn-quillwort (10-64 C silica-ribbed quills along warm tarn, basin, rill & seep margins; 2.5+ C on lukewarm seep)
  if(margin)cells(1.2,0x0A11,b,(x0,z0,h)=>{const x=x0+1.2*u(h,1),z=z0+1.2*u(h,2),t=F.heat(x,z);const tLo=opt.seep?2.5:10;if(t==null||t<tLo||t>64||!groundOk(x,z))return;
   const mW=margin(x,z);if(mW<.15||u(h,3)>mW*.52*q)return;const s=mix(.24,.52,u(h,4));BIO.range=180;
   BIO.put('quillwort',[x,Yd(x,z)+.01,z],qEuler((u(h,5)-.5)*.16,u(h,6)*TAU,(u(h,7)-.5)*.16),[s,s*mix(.85,1.2,u(h,8)),s],pick(P.quill,h));st.quillwort++;});
  // 12. erebus-lotus (3.2-16 C woolly steam-lotus at subglacial vent collars, ice-tower feet & frost-rimmed seeps)
  if(opt.erebus||opt.seep||opt.frostCollar)cells(1.8,0xE2EB,b,(x0,z0,h)=>{const x=x0+1.8*u(h,1),z=z0+1.8*u(h,2),t=F.heat(x,z);if(t==null||t<3.2||t>16.5||!groundOk(x,z))return;
   const c=cls(x,z);if(c.sinter>.3||c.mud>.2)return;
   const kE=(opt.erebus?.52:opt.seep?.42:.16)*smooth(3.2,5.5,t)*smooth(16.5,12.5,t);
   if(u(h,3)>kE*q)return;const s=mix(.22,.48,u(h,4));BIO.range=195;
   BIO.put('erebuslotus',[x,Yd(x,z)-.01,z],qEuler((u(h,5)-.5)*.15,u(h,6)*TAU,(u(h,7)-.5)*.15),[s,s*mix(.85,1.15,u(h,8)),s],pick(P.lotus,h));st.erebusLotus++;});
  // 13. steam-liverwort (9-28 C damp oasis stones & seep rims; 2.5+ C on lukewarm seep)
  if(!opt.erebus&&!opt.sump)cells(1.7,0x117F,b,(x0,z0,h)=>{const x=x0+1.7*u(h,1),z=z0+1.7*u(h,2),t=F.heat(x,z);const tLo=opt.seep?2.5:9;if(t==null||t<tLo||t>28||!groundOk(x,z))return;const c=cls(x,z);
   if(c.sinter>.4||c.mud>.25)return;const mW=margin?margin(x,z):0,wL=(opt.seep?.42:(.12+.28*mW))*smooth(tLo,tLo+3,t)*smooth(28,22,t);
   if(u(h,3)>wL*q)return;const s=mix(.2,.46,u(h,4));BIO.range=175;
   BIO.put('liverwort',[x,Yd(x,z)+.01,z],qEuler((u(h,5)-.5)*.14,u(h,6)*TAU,(u(h,7)-.5)*.14),[s,s*.55,s],pick(P.liverwort,h));st.liverwort++;});
  // 14. obsidian-beard (8-35 C warm basalt/obsidian steam cracks)
  cells(2.1,0x0B5C,b,(x0,z0,h)=>{const x=x0+2.1*u(h,1),z=z0+2.1*u(h,2),t=F.heat(x,z);if(t==null||t<8||t>35||!groundOk(x,z))return;const c=cls(x,z);
   if(c.turf>.45||c.mud>.25)return;const wO=(opt.seep?.32:(.12+.24*F.obsidian(x,z)+.2*smooth(.12,.45,F.slope(x,z))))*smooth(8,12,t)*smooth(35,28,t);
   if(u(h,3)>wO*q)return;const s=mix(.14,.32,u(h,4));BIO.range=170;
   BIO.put('obsbeard',[x,Yd(x,z)-.01,z],qEuler((u(h,5)-.5)*.2,u(h,6)*TAU,(u(h,7)-.5)*.2),[s,s*mix(.85,1.25,u(h,8)),s],pick(P.obsbeard,h));st.obsidianBeard++;});
  // 15. pyroduct-bladder on sheltered warm fault-scarp ledges (brazier)
  if(opt.scarp)cells(2.2,0x9B1A,b,(x0,z0,h)=>{const x=x0+2.2*u(h,1),z=z0+2.2*u(h,2),t=F.heat(x,z);if(t==null||t<12||t>28||!groundOk(x,z))return;
   if(F.slope(x,z)<.16||u(h,3)>.28*q*smooth(12,16,t)*smooth(28,24,t))return;const s=mix(.18,.38,u(h,4));BIO.range=180;
   BIO.put('pyrobladder',[x,Yd(x,z)-.01,z],qEuler((u(h,5)-.5)*.18,u(h,6)*TAU,(u(h,7)-.5)*.18),[s,s*mix(.85,1.2,u(h,8)),s],pick(P.bladder,h));st.pyroBladder++;});
  // 16. agate-heath on 6-18 C dry warm margins (companion to dwarf-agate-pine; 2.5+ C on lukewarm seep)
  if(!opt.erebus&&!opt.sump)cells(2.2,0xA64E,b,(x0,z0,h)=>{const x=x0+2.2*u(h,1),z=z0+2.2*u(h,2),t=F.heat(x,z);const tLo=opt.seep?2.5:6;if(t==null||t<tLo||t>18.5||!groundOk(x,z))return;const c=cls(x,z);
   if(c.sinter>.2||c.mud>.15||(!opt.seep&&c.mat>.2)||c.turf>.55)return;
   if(u(h,3)>(opt.seep?.42:.24)*q*smooth(tLo,tLo+2.5,t)*smooth(18.5,15,t))return;const s=mix(.22,.5,u(h,4));BIO.range=190;
   BIO.put('agateheath',[x,Yd(x,z)+.01,z],qEuler((u(h,5)-.5)*.16,u(h,6)*TAU,(u(h,7)-.5)*.16),[s,s*mix(.75,1.05,u(h,8)),s],pick(P.heath,h));st.agateHeath++;});
  // 17. icicle-moss on condensing steam-cave & lukewarm seep rims
  if(opt.erebus||opt.seep)cells(1.6,0x1C1D,b,(x0,z0,h)=>{const x=x0+1.6*u(h,1),z=z0+1.6*u(h,2),t=F.heat(x,z);if(t==null||t<5||t>24||!groundOk(x,z))return;
   const mW=margin?margin(x,z):0,wI=(opt.seep?(.25+.35*mW):(.18+.35*mW))*smooth(5,8,t)*smooth(24,19,t);
   if(u(h,3)>wI*q)return;const s=mix(.24,.5,u(h,4));BIO.range=180;
   BIO.put('iciclemoss',[x,Yd(x,z)+s*.48,z],qEuler((u(h,5)-.5)*.15,u(h,6)*TAU,(u(h,7)-.5)*.15),[s,s*mix(.8,1.15,u(h,8)),s],pick(P.iciclemoss,h));st.icicleMoss++;});});
 BIO.range=null;return st;};

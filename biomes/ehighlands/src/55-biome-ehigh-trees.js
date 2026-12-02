// ================================================================= EASTERN HIGHLANDS — trees (and the plant-scale cushions)
// The seven species, each with its own builder, placed by zone from the host's fields. Every builder turns its plant
// toward the giant (EHIGH.GIANT): a cushion's crown and its steep side face it, a spike or a tower tilts to it, the
// ragbark's trunk leans and its crown fans out on that side. T.lean records the bearing the builder used (the probe
// checks it). The Mother Cushion, one plant over a whole hill, is built here too (EHIGH.buildMother), draped over the
// host's `mother` field. Beyond the LOD spine a plant becomes an impostor in the 'far' bucket. Every count scales with q.
(function(){const {TAU,clamp,lerp,mix,smooth,reseed,rng,rr,ri,pick,h3,vnoise,fbm,qEuler,qFacing,qUp}=BIO.fn;
const SP=EHIGH.SPECIES,PAL=EHIGH.PAL,GOLD=2.399963;
const T3=BIO.host.THREE,C=EHIGH.C;
EHIGH.TREES=[];

// ---------------------------------------------------------------- zones from the fields
// The world's fields (biomes/WORLD.md): wet, flow, rock, slope, cold; and the region's: bog, mother, geo, gully, sun,
// tarn. Each zone 0..1:
//   tor      low exposed rock (the volcanic tors, boulder fields): woolbacks, cereus, cushions at the foot
//   bog      the bofedal: the cushion quilt and its pools (no trees)
//   mother   the Mother Cushion: nothing roots in it but lichens and the odd flower
//   geo      the geyser field's sinter: bare, mat algae in the run-off
//   gully    a quebrada's floor and walls below the cold line: the ragbark woods
//   dry      the sunward face of the range below the scree: vigil spikes, thorn cushions, hoar cereus
//   scree    the cold rocky upper face: glass towers, woolbacks, snow wool
//   fell     the cold meadow above the puna: poured cushions, woolbacks, glass towers, turf
//   puna     the open plain: ichu, turf, tola, poured cushions, the odd spike
//   snow     the crest (nothing)
//   cliff    a sheer rock face: nothing roots there (the owner's rule, Oct 2026: every zone is multiplied by 1-cliff)
//   mixed    the wet face's cool rainforest (stations 5 and 6: the host's `mixed` field): combed beeches, firs among them, moss and ferns
//   taiga    the wet face's spruce-fir under the crest (station 4: the host's `taiga` field): combed firs, moss and lichens under them
//   (barren) the host's `barren` field: ground nothing roots in (station 3: the Lesser Throne's cold ash away from the vents' warmth)
//   cloud    the wet face's cloud forest (station 2: the host's `forest` field; 2026-11-09): combed laurels, tree ferns, ferns and moss.
//            It takes its ground from every other zone; a page with no `forest` field reads 0 and every zone is as it was
const Y=(x,z)=>BIO.terrainH(x,z);
function zones(x,z){const F=n=>BIO.field(n,x,z);
 const wet=F('wet'),flow=F('flow'),rock=F('rock'),slope=F('slope'),cold=F('cold'),bogF=F('bog'),motherF=F('mother'),geoF=F('geo'),gullyF=F('gully'),sun=F('sun'),tarn=F('tarn');
 const cliff=smooth(.8,.96,slope)*smooth(.3,.6,rock),live=(1-cliff)*(1-smooth(.5,.9,F('barren')));   /* barren (station 3's cold ash, 2026-11-09): nothing roots; 0 on every other page */
 const snow=smooth(.86,.95,cold);
 const cloud=smooth(.3,.6,F('forest'))*(1-snow)*live,taiga=smooth(.3,.6,F('taiga'))*(1-snow)*live*(1-cloud),mixed=smooth(.3,.6,F('mixed'))*(1-snow)*live*(1-cloud)*(1-taiga),nc=(1-cloud)*(1-taiga)*(1-mixed);
 const tarnZ=smooth(.3,.6,tarn),mother=smooth(.25,.55,motherF)*live,geo=smooth(.3,.6,geoF)*live,bog=smooth(.3,.6,bogF)*(1-tarnZ)*(1-mother)*live*nc;
 const gully=smooth(.25,.6,gullyF)*smooth(.74,.58,cold)*(1-snow)*live*nc;
 const tor=smooth(.35,.65,rock)*smooth(.5,.34,cold)*(1-gully)*(1-mother)*live;
 const open=live*(1-tor)*(1-bog)*(1-mother)*(1-geo)*(1-gully)*(1-tarnZ)*(1-snow)*nc;
 const scree=open*smooth(.4,.62,cold)*smooth(.25,.55,rock);
 const dry=open*(1-scree)*smooth(.2,.55,sun)*smooth(.12,.24,cold)*smooth(.7,.52,cold);
 const fell=open*(1-scree)*(1-dry)*smooth(.42,.6,cold);
 const puna=open*(1-scree)*(1-dry)*(1-fell);
 return{wet,flow,rock,slope,cold,sun,cliff,snow,tor,bog,mother,geo,gully,scree,dry,fell,puna,open,cloud,taiga,mixed,
  turf:smooth(.3,.44,wet)*(puna+fell)};}
EHIGH.zones=zones;

// ---------------------------------------------------------------- colour (the maths is the core's, BIO.col)
const {shade,bright,vary,texMean,tint}=BIO.col;
let MEAN=null;
function means(){if(MEAN)return MEAN;MEAN={bark:EHIGH.BARKTEX.map(t=>texMean(t)),rock:texMean(EHIGH.ROCKTEX)};MEAN.mother=EHIGH.SKIN_MEAN;
 const lm=EHIGH.LIBMEAN||{},lin=v=>{const c=Math.pow(v,2.2);return[c,c,c];};if(lm.bark1!=null)MEAN.bark[1]=lin(lm.bark1);if(lm.bark4!=null&&MEAN.bark.length>4)MEAN.bark[4]=lin(lm.bark4);if(lm.bark5!=null&&MEAN.bark.length>5)MEAN.bark[5]=lin(lm.bark5);if(lm.bark6!=null&&MEAN.bark.length>6)MEAN.bark[6]=lin(lm.bark6);if(lm.rock!=null)MEAN.rock=lin(lm.rock);return MEAN;}
Object.assign(EHIGH,{means,tint,bright,shade,vary});
const BARKC={};
const barkCol=(S,k)=>{const key=S.key+(k%S.bark.length);return BARKC[key]||(BARKC[key]=tint(S.bark[k%S.bark.length],means().bark[S.barkK]));};
const rodCol=(hex,f)=>shade(C(hex),f==null?-.25:f);
const leafCol=(set,k,dh,ds,dl)=>bright(vary(pick(set),dh==null?.05:dh,ds==null?.14:ds,dl==null?.07:dl),k==null?1.3:k);
EHIGH.leafCol=leafCol;

// ---------------------------------------------------------------- the lean toward the giant
// leanDir(T,a): a unit direction tilted a from up toward the giant, recorded on the plant (T.lean: its bearing in the
// ground plane, [x,z]); yawTo(T): the yaw that turns a lopsided geometry's +x toward the giant, a little scattered
function leanDir(T,a,jit){const d=EHIGH.toward(a,jit);const l=Math.hypot(d[0],d[2])||1;T.lean=[d[0]/l,d[2]/l];return d;}
function yawTo(T,jit){const y=EHIGH.GIANT_YAW+rr(-(jit==null?.3:jit),jit==null?.3:jit);T.lean=[Math.cos(y),-Math.sin(y)];return y;}
EHIGH.leanDir=leanDir;EHIGH.yawTo=yawTo;

// ---------------------------------------------------------------- polyline helpers (Girder's)
function treeGrow(o,d,len,r0,r1,n,curve,wig){let sx=-d[2],sz=d[0];const sl=Math.hypot(sx,sz)||1;sx/=sl;sz/=sl;
 const w1=rr(-1,1)*wig,w2=rr(-1,1)*wig,pts=[];
 for(let k=0;k<=n;k++){const t=k/n,w=(w1*Math.sin(t*Math.PI)+w2*Math.sin(t*TAU))*len;
  pts.push({x:o.x+d[0]*len*t+sx*w,y:o.y+d[1]*len*t+curve*len*t*t,z:o.z+d[2]*len*t+sz*w,r:mix(r0,r1,Math.pow(t,.8))});}
 return pts;}
const dirOf=(a,el)=>[Math.cos(a)*Math.cos(el),Math.sin(el),Math.sin(a)*Math.cos(el)];
function along(pts,u){const f=clamp(u,0,1)*(pts.length-1),i=Math.min(pts.length-2,Math.floor(f)),t=f-i,a=pts[i],b=pts[i+1];return{x:mix(a.x,b.x,t),y:mix(a.y,b.y,t),z:mix(a.z,b.z,t),r:mix(a.r,b.r,t)};}

// ---------------------------------------------------------------- keep-clear between plants
const HC=60,HASH={};
function hkey(x,z){return Math.floor(x/HC)+','+Math.floor(z/HC);}
function hadd(o){const R=o.r+30;for(let z=Math.floor((o.z-R)/HC);z<=Math.floor((o.z+R)/HC);z++)for(let x=Math.floor((o.x-R)/HC);x<=Math.floor((o.x+R)/HC);x++){const k=x+','+z;(HASH[k]||(HASH[k]=[])).push(o);}}
function blocked(x,z,pad){const L=HASH[hkey(x,z)];if(!L)return false;for(let i=0;i<L.length;i++){const o=L[i];if(Math.hypot(x-o.x,z-o.z)<o.r+pad)return true;}return false;}
EHIGH.blocked=blocked;

// ---------------------------------------------------------------- helpers
function clumpAt(item,x,y,z,size,flat,col,cx,cy,cz,ex,ey){
 const dx=(x-cx)/ex,dy=(y-cy)/ey,dz=(z-cz)/ex,qq=Math.hypot(dx,dy,dz);
 const ao=mix(.55,1,smooth(.3,.95,qq))*mix(.82,1,smooth(-.6,.35,dy))*rr(.9,1.1);
 const nx=dx*.9+rr(-.3,.3),ny=dy*.7+.75+rr(-.15,.2),nz=dz*.9+rr(-.3,.3),nn=Math.hypot(nx,ny,nz)||1;
 const qe=qEuler(rr(-.3,.3),rr(0,TAU),rr(-.3,.3));
 /* a clump a low branch or a krummholz mat dips more than a metre under the stream is not drawn (montane's verify, 2026-11-08: one fir needle
    'rooted under the water'); its draws are taken first, so nothing else moves */
 if(BIO.waterH(x,z)>y+1)return;
 BIO.put(item,[x,y,z],qe,[size,size*flat,size],bright(col,ao),{n:[nx/nn,ny/nn,nz/nn]});}
let BAKING=false;   /* an impostor's bake builds a tree again: it registers nothing (korona's guard) */
const regTree=(T,S,r,h)=>{if(!BAKING)BIO.register({name:S.name,key:S.key,x:T.x,z:T.z,y:T.y0,r:r,h:h});};
// the height of the unit dome (G.cushion's body) at radius r along the giant axis component ca: for things set on it
const domeY=(r,ca,shift)=>Math.pow(Math.max(0,1-r*r),.55)*(1+(shift||.2)*ca*(1-r));

// ---------------------------------------------------------------- the builders
// Each: (T, st, lv) where T={x,z,y0,sp,H,rb,crownR,seed} and lv 2 near / 1 mid
const B=[];

// 0 the POURED CUSHION (the llareta): one plant of tens of thousands of tiny rosettes packed into a dome so hard a man
// can stand on it, lime-green, growing a hand's depth in a lifetime. Big ones pour over boulders (the stone shows on
// the side away from the giant, where the cushion is thinnest); old ones carry brown dead patches; the biggest are
// two or three domes run together.
B[0]=function(T,st,lv){const S=SP[T.sp],R=T.crownR,H=T.H*clamp(R/4,.5,1.15),yaw=yawTo(T,.3);
 const gx=Math.cos(yaw),gz=-Math.sin(yaw);
 if(R>2.2&&rng()<.55){const br=R*rr(.32,.45);BIO.put('boulder',[T.x-gx*R*.62,T.y0+br*.25,T.z-gz*R*.62],qEuler(rr(-.3,.3),rr(0,TAU),rr(-.3,.3)),[br,br*.75,br*1.1],tint(vary(pick(PAL.basalt),.02,.05,.05),means().rock,rr(.5,.7)));st.boulders++;}
 const col=bright(vary(pick(S.leaf),.03,.1,.06),rr(1.05,1.25));
 BIO.put('cushion',[T.x,T.y0+.15,T.z],qEuler(0,yaw,0),[R,H,R*rr(.85,1)],col);st.cushions++;
 if(R>3.4&&lv===2){const n=ri(1,2);for(let k=0;k<n;k++){const a=yaw+Math.PI+rr(-1.4,1.4),d=R*rr(.55,.85),r2=R*rr(.45,.65),x=T.x+Math.cos(a)*d,z=T.z-Math.sin(a)*d;
  BIO.put('cushion',[x,Y(x,z)+.1,z],qEuler(0,yawTo({},.3),0),[r2,H*rr(.6,.85),r2],k===0&&rng()<.35?leafCol(PAL.dead,1.0,.02,.06,.05):bright(vary(pick(S.leaf),.03,.1,.06),rr(1.0,1.2)));st.cushions++;}}
 // lichens on the old cushion's dead patches, a flower or two that rooted in it
 if(lv===2&&rng()<.4)for(let k=0,n=ri(2,5);k<n;k++){const a=rr(0,TAU),r=rr(.2,.8),ca=Math.cos(a)*gx+Math.sin(a)*gz;
  BIO.put('bloom',[T.x+Math.cos(a)*r*R,T.y0+.15+H*domeY(r,ca)+.03,T.z+Math.sin(a)*r*R],qEuler(rr(-.2,.2),rr(0,TAU),rr(-.2,.2)),rr(.12,.2),leafCol(pick([PAL.gentian,PAL.snowwool,PAL.tolaBloom]),1.2,.02,.06,.05));st.blooms++;}
 regTree(T,S,R*1.1,H+.5);};

// 1 the WOOLBACK (New Zealand's vegetable sheep): a heap of grey-white woolly lobes, from afar a sheep lying down.
// Its fleece is the dead leaves of a thousand shoots felted together; the heap rises toward the giant.
B[1]=function(T,st,lv){const S=SP[T.sp],R=T.crownR,H=T.H,yaw=yawTo(T,.35);
 BIO.put('wool',[T.x,T.y0+.08,T.z],qEuler(rr(-.05,.05),yaw,rr(-.05,.05)),[R,H,R*rr(.8,1)],bright(vary(pick(S.leaf),.02,.04,.05),rr(1.0,1.15)));st.woolbacks++;
 if(lv===2&&rng()<.5)for(let k=0,n=ri(1,3);k<n;k++){const a=rr(0,TAU),d=R*rr(1,1.6),r=rr(.25,.6);
  BIO.put('stone',[T.x+Math.cos(a)*d,Y(T.x+Math.cos(a)*d,T.z+Math.sin(a)*d)+r*.2,T.z+Math.sin(a)*d],qEuler(rr(-.5,.5),rr(0,TAU),rr(-.5,.5)),[r*1.3,r*.7,r],tint(vary(pick(PAL.basalt),.02,.05,.05),means().rock,rr(.5,.7)));st.stones++;}
 regTree(T,S,R*1.1,H+.3);};

// 2 the THORN CUSHION (the tragacanth belt's): a tight grey-green hemisphere bristling with pale spines; in its season
// a crust of small pink and white flowers over the top. Tapped at the root crown for its white gum.
B[2]=function(T,st,lv){const S=SP[T.sp],R=T.crownR,H=T.H,yaw=yawTo(T,.3),gx=Math.cos(yaw),gz=-Math.sin(yaw);
 BIO.put('thorn',[T.x,T.y0+.05,T.z],qEuler(0,yaw,0),[R,H,R],bright(vary(pick(S.leaf),.02,.08,.05),rr(1.0,1.2)));st.thorns++;
 if(rng()<.55){const n=lv===2?ri(10,22):ri(3,5),col=leafCol(PAL.thornBloom,1.25,.02,.06,.05);
  // the flowers crowd the giant side
  for(let k=0;k<n;k++){const a=Math.atan2(gz,gx)+rr(-1.6,1.6),r=Math.sqrt(rng())*.85,ca=Math.cos(a)*gx+Math.sin(a)*gz;
   BIO.put('bloom',[T.x+Math.cos(a)*r*R,T.y0+.05+H*(domeY(r,ca,.15)+.12),T.z+Math.sin(a)*r*R],qEuler(rr(-.3,.3),rr(0,TAU),rr(-.3,.3)),rr(.08,.13)*R,col);st.blooms++;}}
 regTree(T,S,R*1.05,H+.3);};

// 3 the VIGIL SPIKE (Puya raimondii at Krator's scale): a rosette of blue-green swords on a short trunk wrapped in its
// own dead leaves, for decades; then, all across a stand in the same season, one great spike of green-gold flowers
// up to 17 m, leaning toward the giant like the rest; then it dies, and the dark torch stands for years.
EHIGH.FLOWERING=[];   // the host may name the stands flowering this year: [{x,z,r}]
EHIGH.vigilStage=function(x,z){for(const F of EHIGH.FLOWERING)if(Math.hypot(x-F.x,z-F.z)<F.r)return'flower';
 const f=fbm(x*.0019+5,z*.0019-3,7771,2),t=fbm(x*.0024-8,z*.0024+6,7772,2);if(f>.66)return'flower';if(t>.64)return'torch';
 const u=h3(Math.floor(x*3),Math.floor(z*3),7773);return u<.08?'torch':u<.3?'young':'rosette';};
B[3]=function(T,st,lv){const S=SP[T.sp],R=T.crownR,st0=EHIGH.vigilStage(T.x,T.z),dir=leanDir(T,S.lean*rr(.7,1.2),.2);T.stage=st0;
 const dead=st0==='torch',young=st0==='young',tH=young?0:rr(.6,3.2),Rr=R*(young?.55:1);
 // the trunk: a column wrapped in a skirt of dead leaves, bending a little toward the giant
 let top={x:T.x,y:T.y0,z:T.z};
 if(tH>0){const rings=[];for(let u=0;u<=1.001;u+=lv===2?.2:.5){const y=T.y0-.2+(tH+.2)*u;rings.push({x:T.x+dir[0]*tH*u*u*.3,y,z:T.z+dir[2]*tH*u*u*.3,r:T.rb*(1.15-.15*u),yy:u*tH,col:dead?rodCol(pick(PAL.torch),-.1):barkCol(S,ri(0,2))});}
  st.trunk+=BIO.lathe('bark3',rings,lv===2?9:6,2,3,R2=>R2.r*(1+.06*rng()),null);const e=rings[rings.length-1];top={x:e.x,y:e.y,z:e.z};}
 const rc=dead?leafCol(PAL.torch,1.0,.02,.05,.05):bright(vary(pick(S.leaf),.02,.06,.05),rr(1.15,1.35));
 BIO.put('rosette',[top.x,top.y-.1,top.z],qUp([dir[0]*.4,1,dir[2]*.4]),[Rr,Rr*(dead?.55:.75),Rr],rc);st.clumps++;
 if(!young&&!dead&&st0!=='flower'){regTree(T,S,Rr*1.05,tH+Rr*.9);return;}
 if(young){regTree(T,S,Rr,Rr*.8);return;}
 // the spike: green-gold in flower, dark and a little thinner as a torch (some torches broken off)
 const H=dead?T.H*rr(.55,1):T.H,sw=R*rr(.42,.55)*(dead?.8:1),b=[top.x,top.y+Rr*.25,top.z];
 BIO.put('spire',b,qUp(dir),[sw,H,sw],dead?leafCol(PAL.torch,1.0,.02,.05,.05):bright(vary(pick(PAL.spike),.02,.06,.05),st0==='flower'?.85:1.2));st.spikes++;
 /* THE SPIKE'S RACHIS (the final rebuild, pair 13, 2026-11-09; the GPU verify's attach audit: 1,737 of 1,756 `bloom` cards floating, 81.5%): the spike
    is drawn on a swaying vertex-coloured leaf material, so the attach audit counts it a card, not structure, and its flowers find nothing to hold
    them. The spike's own stalk is drawn inside it: a tube at .85 of the spike's least radius (G.spire's profile; the bumps only stand out from it),
    so it never shows, in the trunk's bucket. Every flower then sits within (1.18 - .85) x that radius of it. No random number is drawn: nothing
    else moves. A flowering spike only (the torches carry no flowers) */
 if(st0==='flower'){const prof=t=>.5*Math.pow(Math.sin(Math.PI*Math.min(1,t*.96+.03)),.45)*(1-.55*t);
  st.trunk+=BIO.tube('bark3',(lv===2?[.03,.1,.2,.32,.45,.58,.7,.8,.88,.94,.97]:[.03,.2,.45,.7,.88,.97]).map(t=>({x:b[0]+dir[0]*H*t,y:b[1]+dir[1]*H*t,z:b[2]+dir[2]*H*t,r:sw*.85*prof(t)})),
   rodCol(PAL.spike[0],-.1),{seg:lv===2?5:4});}
 if(st0==='flower')for(let k=0,n=lv===2?ri(110,160):ri(24,36);k<n;k++){const u=rr(.04,.94),q=rr(0,TAU),r=sw*.5*Math.pow(Math.sin(Math.PI*Math.min(1,u*.96+.03)),.45)*(1-.55*u)*1.18;
  BIO.put('bloom',[b[0]+dir[0]*H*u+Math.cos(q)*r,b[1]+dir[1]*H*u,b[2]+dir[2]*H*u+Math.sin(q)*r],qEuler(rr(-1,1),rr(0,TAU),rr(-1,1)),rr(.3,.5)*(lv===2?1:1.6),leafCol(PAL.floret,1.3,.02,.06,.05));st.blooms++;}
 regTree(T,S,Math.max(Rr,H*Math.abs(dir[0])+1),tH+H+1);};

// 4 the RAGBARK (Polylepis): a gnarled low tree of the gullies, its trunks twisting, its rust-red bark peeling in a
// hundred papery layers (a coat against the frost); small dark leaves in rosettes at the twig ends. The trunks lean
// toward the giant and the crown fans out on that side: from the plain a gully's wood looks combed.
B[4]=function(T,st,lv){const S=SP[T.sp],H=T.H,R=T.crownR,dir=leanDir(T,S.lean,.25),gaz=Math.atan2(dir[2],dir[0]);
 const nS=ri(1,3),spots=[];let reach=R*.6,topY=T.y0+H*.6;
 for(let s=0;s<nS;s++){const a=gaz+rr(-.9,.9),off=nS>1?T.rb*rr(.6,1.4):0,fh=H*rr(.35,.55)*(s?rr(.7,1):1);
  const bx=T.x+Math.cos(a)*off,bz=T.z+Math.sin(a)*off,pts=[];const w1=rr(-1,1)*.18,w2=rr(-1,1)*.12,ph=rr(0,TAU),n=lv===2?7:4;
  for(let k=0;k<=n;k++){const t=k/n,w=(w1*Math.sin(t*Math.PI)+w2*Math.sin(t*TAU*1.5))*fh,lean=Math.tan(S.lean*1.3)*fh*t*t;
   pts.push({x:bx+dir[0]/Math.max(.1,Math.hypot(dir[0],dir[2]))*lean+Math.cos(ph)*w,y:T.y0-.3+(fh+.3)*t,z:bz+dir[2]/Math.max(.1,Math.hypot(dir[0],dir[2]))*lean+Math.sin(ph)*w,r:mix(T.rb*(nS>1?.75:1),T.rb*.48,Math.pow(t,.8))*(t<.12?1.35:1),col:barkCol(S,k)});}
  st.trunk+=BIO.tube('bark1',pts,pts[0].col,{seg:lv===2?7:5,cap:true,rfn:(i,ang)=>1+.12*Math.sin(ang*3+i)});
  const top=pts[pts.length-1],nL=lv===2?ri(5,7):3;
  for(let k=0;k<nL;k++){
   // most limbs go out on the giant's side
   const la=k<nL*.7?gaz+rr(-1.1,1.1):gaz+Math.PI+rr(-1.2,1.2),far=k<nL*.7?1:.55,el=rr(.22,.72),L=(H-fh)*rr(.7,1.1)*far,r0=top.r*rr(.5,.7);
   const o=k<2?top:along(pts,rr(.55,.95)),lp=treeGrow({x:o.x,y:o.y,z:o.z},dirOf(la,el),L,r0,Math.max(.03,r0*.26),lv===2?4:3,-.07,.24);
   const lj=BIO.flareJoin?BIO.flareJoin(lp,{parentR:o.r==null?top.r:o.r,k:1.75,len:2.4}):lp;
   st.limb+=BIO.tube('bark1',lj,barkCol(S,k+2),{seg:lv===2?5:4,cap:true});
   const tip=lp[lp.length-1],mid=lp[lp.length-2];
   spots.push({p:tip,s:L*.38*far,tip:true},{p:mid,s:L*.28*far});
   reach=Math.max(reach,Math.hypot(tip.x-T.x,tip.z-T.z)+L*.3);topY=Math.max(topY,tip.y);
   if(lv===2&&L>1.4){const fk=along(lp,rr(.45,.72)),fa=la+(k%2?1:-1)*rr(.45,.9),fL=L*rr(.45,.65),fr0=fk.r*rr(.65,.82);
    const fp=treeGrow({x:fk.x,y:fk.y,z:fk.z},dirOf(fa,el+rr(-.12,.22)),fL,fr0,Math.max(.025,fr0*.28),3,-.06,.22);
    st.limb+=BIO.tube('bark1',BIO.flareJoin?BIO.flareJoin(fp,{parentR:fk.r,k:1.65,len:2.2}):fp,barkCol(S,k+3),{seg:4,cap:true});
    spots.push({p:fp[3],s:fL*.45*far,tip:true});
    reach=Math.max(reach,Math.hypot(fp[3].x-T.x,fp[3].z-T.z)+fL*.3);topY=Math.max(topY,fp[3].y);}}}
 const hc=EHIGH.LIB&&EHIGH.LIB.rag?bright(C(0xffffff),rr(.82,1.0)):C(pick(S.leaf)),cx=T.x+Math.cos(gaz)*R*.35,cz=T.z+Math.sin(gaz)*R*.35,cy=T.y0+H*.72,sz0=R*.44*(lv===2?1:1.45);let mine=0;
 for(const s of spots){const n=lv===2?(s.tip?3:1):(s.tip?2:0);
  /* each clump held within .55 of its size of its spot on the limb (BIO.holdTo; the GPU verify: 1 of 292 floated): its draws as they were, in the
     same order (the size is drawn after the spot, as before) */
  for(let c=0;c<n;c++){const a=rr(0,TAU),d=s.s*.5*Math.sqrt(rng()),x=s.p.x+Math.cos(a)*d,z=s.p.z+Math.sin(a)*d,y=s.p.y+rr(-.1,.35)*s.s,sz=sz0*rr(.82,1.22);
   const h=BIO.holdTo?BIO.holdTo([s.p.x,s.p.y,s.p.z],[x,y,z],sz*.55):[x,y,z];
   clumpAt('rag',h[0],h[1],h[2],sz,.66,hc,cx,cy,cz,R,H*.3);st.clumps++;mine++;}}
 if(!mine){clumpAt('rag',cx,cy,cz,sz0,.66,hc,cx,cy,cz,R,H*.3);st.clumps++;}
 regTree(T,S,reach+1,topY-T.y0+R*.3+1);};

// 5 the GLASS TOWER (the noble rhubarb): a spire of pale translucent bracts shingled over the hidden flowers, a
// greenhouse warmer inside than the air, lit from within when the sun is behind it; broad green leaves at its foot.
// It makes pallidine. Wormwick comes up in the turf round it (60-floor); its bees nest in the cliffs below.
B[5]=function(T,st,lv){const S=SP[T.sp],H=T.H,W=H*rr(.36,.46),dir=leanDir(T,S.lean*rr(.7,1.2),.25),spent=h3(Math.floor(T.x),Math.floor(T.z),5151)<.12;T.spent=spent;
 const nL=lv===2?ri(5,8):3,L=W*rr(1.4,2.0);
 for(let k=0;k<nL;k++){const a=k/nL*TAU+rr(-.25,.25);BIO.put('broad',[T.x+Math.cos(a)*.15,T.y0+.08,T.z+Math.sin(a)*.15],qEuler(rr(-.05,.05),-a,rr(.05,.3)),[L,L*.7,L*rr(.85,1.05)],spent?leafCol(PAL.dead,1.2,.03,.08,.05):EHIGH.LIB&&EHIGH.LIB.broad?bright(C(0xffffff),rr(.85,1.0)):leafCol(PAL.rheumLeaf,1.2,.03,.08,.05),{n:[Math.cos(a)*.3,1,Math.sin(a)*.3]});}
 BIO.put('tower',[T.x,T.y0+.05,T.z],qUp(dir),[W,H,W],spent?leafCol(PAL.dead,1.0,.02,.05,.05):bright(vary(pick(S.leaf),.02,.05,.04),rr(1.0,1.12)));st.towers++;
 regTree(T,S,Math.max(L,W),H+.3);};

// 6 the HOAR CEREUS (the old-man cactus): a clump of ribbed columns wrapped in white hair, the frost's own coat, every
// column leaning toward the giant; red flowers open near the tops on the giant side.
B[6]=function(T,st,lv){const S=SP[T.sp],H=T.H,dir=leanDir(T,S.lean,.2),tl=Math.tan(S.lean),n=lv===2?ri(3,8):ri(2,4),gaz=Math.atan2(dir[2],dir[0]);let reach=1;
 for(let k=0;k<n;k++){const a=k*GOLD+rr(-.3,.3),d=k?T.crownR*rr(.25,.8):0,bx=T.x+Math.cos(a)*d,bz=T.z+Math.sin(a)*d,h=H*(k?rr(.45,.95):1),r=T.rb*(k?rr(.75,1):1.1),y0=Y(bx,bz)-.25;
  const rings=[];for(let u=0;u<=1.001;u+=lv===2?.125:.25){const y=y0+h*u,lr=tl*h*u*u;rings.push({x:bx+Math.cos(gaz)*lr,y,z:bz+Math.sin(gaz)*lr,r:r*(u>.85?Math.sqrt(Math.max(.05,1-((u-.85)/.15)**2)):1),yy:u*h,col:barkCol(S,ri(0,2))});}
  st.trunk+=BIO.lathe('bark2',rings,lv===2?24:10,1,1.5,(R2,ang)=>R2.r*(1+.14*Math.cos(ang*12)),(R2,ang)=>.72+.28*Math.pow(.5+.5*Math.cos(ang*12),.6));
  const tp=rings[rings.length-2],tt=rings[rings.length-1];
  BIO.put('snowwool',[tt.x,tt.y-r*.15,tt.z],qEuler(0,rr(0,TAU),0),[r*1.05,r*.55,r*1.05],leafCol(PAL.hair,1.05,.01,.02,.03));
  if(lv===2&&rng()<.5)for(let f=0,m=ri(1,3);f<m;f++){const q=gaz+rr(-.8,.8);BIO.put('bloom',[tp.x+Math.cos(q)*r*.9,tp.y-rr(0,.3),tp.z+Math.sin(q)*r*.9],qFacing([Math.cos(q),.6,Math.sin(q)]),rr(.14,.2),leafCol(PAL.cereusBloom,1.25,.02,.06,.05));st.blooms++;}
  reach=Math.max(reach,d+r+tl*h);}
 regTree(T,S,reach,H+.5);};

// 7 the COMBED LAUREL (station 2, the wet face's cloud forest; 2026-11-09): a laurel of the cloud belt, its bole leaning to the giant and
// its crown thrown out on that side, every limb furred with moss and carrying epiphyte gardens and tank bromeliads on its upper, giant-facing
// side, old man's beard hanging under it: from below the forest looks combed toward one point in the sky. Its crown clumps are held to their
// limb ends (BIO.holdTo), its limbs flared into the bole (BIO.flareJoin), so the attach audit finds every card on wood.
B[7]=function(T,st,lv){const S=SP[T.sp],H=T.H,R=T.crownR,dir=leanDir(T,S.lean,.2),gl=Math.hypot(dir[0],dir[2])||1,ux=dir[0]/gl,uz=dir[2]/gl,gaz=Math.atan2(uz,ux);
 const n=lv===2?9:5,fh=H*rr(.44,.58),pts=[],w1=rr(-1,1)*.08*fh,w2=rr(-1,1)*.05*fh,ph=rr(0,TAU);
 for(let k=0;k<=n;k++){const t=k/n,lean=Math.tan(S.lean)*fh*t*t,w=w1*Math.sin(t*Math.PI)+w2*Math.sin(t*TAU);
  const butt=t<.15?mix(1.48,1,t/.15):1;
  pts.push({x:T.x+ux*lean+Math.cos(ph)*w,y:T.y0-.4+(fh+.4)*t,z:T.z+uz*lean+Math.sin(ph)*w,r:T.rb*(1-.48*Math.pow(t,.82))*butt,col:barkCol(S,k)});}
 st.trunk+=BIO.tube('bark4',pts,pts[0].col,{seg:lv===2?9:6,cap:true,rfn:(i,ang)=>i<=1?1+.14*Math.sin(ang*4+ph):1+.04*Math.sin(ang*3+i)});
 const top=pts[n],spots=[],nL=lv===2?ri(6,9):5,wet=BIO.field('wet',T.x,T.z);let reach=R*.6,topY=top.y;
 for(let k=0;k<nL;k++){const gs=k<nL*.72,la=gaz+(gs?rr(-1.05,1.05):Math.PI+rr(-1.1,1.1)),el=rr(.24,.68),L=(H-fh)*rr(.78,1.18)*(gs?1:.62),r0=top.r*rr(.46,.68);
  const o=k<2?top:along(pts,rr(.52,.92)),lp=treeGrow({x:o.x,y:o.y,z:o.z},dirOf(la,el),L,r0,Math.max(.04,r0*.24),lv===2?5:3,-.08,.22);
  const lj=BIO.flareJoin?BIO.flareJoin(lp,{parentR:o.r==null?top.r:o.r,k:1.8,len:2.6}):lp;
  st.limb+=BIO.tube('bark4',lj,barkCol(S,k+2),{seg:lv===2?6:4,cap:true});
  const tip=lp[lp.length-1],mid=lp[lp.length-2];
  spots.push({p:tip,s:L*.42,tip:true},{p:mid,s:L*.32});
  reach=Math.max(reach,Math.hypot(tip.x-T.x,tip.z-T.z)+L*.3);topY=Math.max(topY,tip.y);
  /* secondary forks on hero limbs: breaks up the straight-spoke silhouette and carries a fuller canopy */
  if(lv===2){const nF=L>4.5?2:1;for(let f=0;f<nF;f++){const fk=along(lp,mix(.42,.74,nF>1?f/(nF-1):.5)+rr(-.06,.06));
    const fa=la+(f%2?1:-1)*rr(.45,.95),fL=L*rr(.42,.62),fr0=fk.r*rr(.65,.82);
    const fp=treeGrow({x:fk.x,y:fk.y,z:fk.z},dirOf(fa,el+rr(-.12,.2)),fL,fr0,Math.max(.03,fr0*.28),3,-.06,.2);
    st.limb+=BIO.tube('bark4',BIO.flareJoin?BIO.flareJoin(fp,{parentR:fk.r,k:1.65,len:2.2}):fp,barkCol(S,k+3+f),{seg:4,cap:true});
    spots.push({p:fp[3],s:fL*.45,tip:true},{p:fp[2],s:fL*.32});
    reach=Math.max(reach,Math.hypot(fp[3].x-T.x,fp[3].z-T.z)+fL*.3);topY=Math.max(topY,fp[3].y);}}
  /* the gardens on the limb's upper side, toward the giant; the beards under it (more where it is wetter) */
  if(lv===2){const m=gs?ri(2,3):ri(0,1);for(let e=0;e<m;e++){const q=along(lp,rr(.22,.85)),sz=rr(.65,1.25);
    BIO.put(e%2?'brom':'epi',[q.x+ux*q.r*.3,q.y+q.r*.7,q.z+uz*q.r*.3],qEuler(rr(-.25,.25),rr(0,TAU),rr(-.25,.25)),e%2?[sz*.55,1,sz*.55]:[sz,sz*.6,sz],
     e%2?leafCol(PAL.brom,1.15,.02,.06,.05):(EHIGH.LIB.epi?bright(C(pick(PAL.epi)),1.1):leafCol(PAL.epi,1.2,.02,.06,.05)),e%2?undefined:{n:[ux*.4,1,uz*.4]});st.clumps++;}
   for(let b=0,mb=Math.round(rr(0,2.6)*smooth(.4,.9,wet));b<mb;b++){const q=along(lp,rr(.28,.9)),Lb=rr(.8,2.4);
    BIO.put('beard',[q.x,q.y-q.r*.4,q.z],qEuler(0,rr(0,TAU),0),[rr(.4,.8),Lb,.6],bright(vary(pick(PAL.mossPale),.02,.08,.06),1.2));}}}
 /* the gardens on the bole's giant face */
 if(lv===2)for(let e=0,m=ri(2,4);e<m;e++){const q=along(pts,rr(.25,.9)),sz=rr(.7,1.3);
  BIO.put('epi',[q.x+ux*q.r*.85,q.y,q.z+uz*q.r*.85],qEuler(rr(-.3,.3),rr(0,TAU),rr(-.3,.3)),[sz,sz*.6,sz],EHIGH.LIB.epi?bright(C(pick(PAL.epi)),1.1):leafCol(PAL.epi,1.2,.02,.06,.05),{n:[ux,.5,uz]});st.clumps++;}
 /* the crown: clumps round each limb and fork end, held to it */
 /* keep 0 slots (laurel, epi, bigfrond, as the beech and the fir; 2026-11-15): the leaf colour under the grey map, not white */
 const hc=EHIGH.LIB.laurel?bright(C(pick(S.leaf)),1.08):C(pick(S.leaf)),cx=T.x+ux*R*.35,cz=T.z+uz*R*.35,cy=T.y0+H*.78,sz0=R*.48*(lv===2?1:1.45);
 for(const sp of spots){const nn=lv===2?(sp.tip?3:2):(sp.tip?3:1);
  for(let c=0;c<nn;c++){const a=rr(0,TAU),d=sp.s*.5*Math.sqrt(rng()),x=sp.p.x+Math.cos(a)*d,z=sp.p.z+Math.sin(a)*d,y=sp.p.y+rr(-.12,.38)*sp.s,sz=sz0*rr(.82,1.22);
   const h=BIO.holdTo?BIO.holdTo([sp.p.x,sp.p.y,sp.p.z],[x,y,z],sz*.55):[x,y,z];clumpAt('laurel',h[0],h[1],h[2],sz,.66,hc,cx,cy,cz,R,H*.32);st.clumps++;}}
 regTree(T,S,reach+1,topY-T.y0+R*.35+1);};

// 8 the GIANT'S TREE FERN (station 2): a slender trunk of matted roots, leaning to the giant, and a crown of fronds fanned toward it: the
// fronds on the giant side are the longest and stand flattest, the ones away from it short and steep, so a slope of them looks combed.
// Each frond is held at the crown (its base at the trunk's top).
B[8]=function(T,st,lv){const S=SP[T.sp],H=T.H,dir=leanDir(T,S.lean*rr(.7,1.2),.2),gl=Math.hypot(dir[0],dir[2])||1,ux=dir[0]/gl,uz=dir[2]/gl,gaz=Math.atan2(uz,ux);
 const n=lv===2?8:4,pts=[],w1=rr(-1,1)*.06*H,ph=rr(0,TAU);
 for(let k=0;k<=n;k++){const t=k/n,b=Math.tan(S.lean)*H*t*t*.55,w=w1*Math.sin(t*Math.PI);
  const butt=t<.15?mix(1.55,1,t/.15):1;
  pts.push({x:T.x+ux*b+Math.cos(ph)*w,y:T.y0-.2+(H+.2)*t,z:T.z+uz*b+Math.sin(ph)*w,r:T.rb*(1.18-.34*t)*butt,col:barkCol(S,k)});}
 st.trunk+=BIO.tube('bark4',pts,pts[0].col,{seg:lv===2?7:5,cap:true,rfn:(i,ang)=>1+.08*Math.sin(ang*5+i*1.7)});
 const top=pts[n],nOuter=lv===2?ri(9,12):ri(5,7),nInner=lv===2?ri(5,7):ri(3,4),a0=rr(0,TAU),hc=EHIGH.LIB.bigfrond?bright(C(pick(S.leaf)),1.05):C(pick(S.leaf));
 /* outer spreading tier combed toward the giant */
 for(let k=0;k<nOuter;k++){const a=a0+k/nOuter*TAU+rr(-.18,.18),gc=Math.cos(a-gaz),L=T.crownR*rr(.92,1.18)*(1+.32*gc),pitch=mix(.45,.08,.5+.5*gc)+rr(-.07,.07);
  BIO.put('bigfrond',[top.x,top.y-.06,top.z],qEuler(rr(-.08,.08),-a,pitch),[L,L*rr(.85,1.05),L*rr(1.05,1.3)],bright(hc,rr(.86,1.08)));st.clumps++;}
 /* inner rising crown of younger fronds */
 for(let k=0;k<nInner;k++){const a=a0+(k+.5)/nInner*TAU+rr(-.22,.22),gc=Math.cos(a-gaz),L=T.crownR*rr(.58,.82)*(1+.2*gc),pitch=mix(.85,.48,.5+.5*gc)+rr(-.08,.08);
  BIO.put('bigfrond',[top.x,top.y+.02,top.z],qEuler(rr(-.08,.08),-a,pitch),[L,L*rr(.85,1.05),L*rr(.95,1.18)],bright(hc,rr(.96,1.16)));st.clumps++;}
 /* the dead fronds' skirt hanging close under the crown */
 if(lv===2)for(let k=0,m=ri(4,7);k<m;k++){const a=a0+k/m*TAU+rr(-.25,.25),L=T.crownR*rr(.45,.72);
  BIO.put('bigfrond',[top.x,top.y-.18,top.z],qEuler(rr(-.06,.06),-a,rr(-1.42,-1.15)),[L,L*.9,L*.82],leafCol(PAL.dead,1.0,.02,.05,.05));}
 regTree(T,S,T.crownR*1.2,H+1.2);};

// 9 the COMBED FIR (station 4, the treeline under the crest; 2026-11-09): a spruce-fir whose form follows the cold (the host's field):
// low on the page an upright tree, its whorls longer on the giant side and its top leaning to it; higher a FLAGGED tree, branches only on
// the giant side; at the top a KRUMMHOLZ mat a metre high stretched toward the giant. T.form 0, 1, 2. Its needle clumps sit on the
// branches (rods from the trunk, lv 2) or on the trunk itself (lv 1): held by construction.
B[9]=function(T,st,lv){const S=SP[T.sp],tl=smooth(.5,.78,BIO.field('cold',T.x,T.z)),form=tl<.35?0:tl<.75?1:2;T.form=form;
 const dir=leanDir(T,S.lean*(1+1.5*tl),.15),gl=Math.hypot(dir[0],dir[2])||1,ux=dir[0]/gl,uz=dir[2]/gl,gaz=Math.atan2(uz,ux);
 /* the needles take the species' colour under the library's grey map (keep 0), as the beech's do (2026-11-15); pick for the rr it replaces.
    With the library's stems (materials.json "needle") a clump's origin is its sprigs' stem end: every clump below sits on its branch rod
    (lv 2), the trunk's bark (lv 1, which draws no rods) or the krummholz mat */
 const lc=C(pick(S.leaf)),SPRIG=!!EHIGH.LIB.needle,hc=SPRIG?C(pick(S.leaf)):lc;
 if(form===2){const R=T.crownR*rr(.65,.95),h=rr(.55,1.25);
  BIO.put('lobe',[T.x+ux*R*.3,T.y0-.1,T.z+uz*R*.3],qEuler(0,EHIGH.GIANT_YAW+rr(-.2,.2),0),[R*1.65,h,R*.85],shade(lc,-.35));
  for(let k=0,n=lv===2?9:4;k<n;k++){const u=rr(-.7,.9),v=rr(-.6,.6),x=T.x+ux*R*(.3+u*1.2)-uz*v*R*.6,z=T.z+uz*R*(.3+u*1.2)+ux*v*R*.6,d=Math.hypot(u,v)*.85;
   clumpAt('needle',x,T.y0-.1+h*Math.sqrt(Math.max(0,1-d*d))*.9,z,R*rr(.6,.88),.52,hc,T.x,T.y0,T.z,R,h);st.clumps++;}
  regTree(T,S,R*1.75,h+.3);return;}
 const H=T.H*(form===1?rr(.35,.55):1),n=lv===2?7:4,pts=[];
 for(let k=0;k<=n;k++){const t=k/n,b=Math.tan(S.lean*(1+1.5*tl))*H*t*t*.6,butt=t<.12?mix(1.32,1,t/.12):1;
  pts.push({x:T.x+ux*b,y:T.y0-.3+(H+.3)*t,z:T.z+uz*b,r:T.rb*(1-.94*Math.pow(t,.86))*butt+.015,col:barkCol(S,k)});}
 st.trunk+=BIO.tube('bark5',pts,pts[0].col,{seg:lv===2?7:5,cap:true});
 /* keep hero rod & needle counts within station 6's caps (800k needle / 320k rod) while making the crown lush via broader, taller clumps */
 const nw=lv===2?ri(9,12):6,Rb=T.crownR*(form===1?.95:1.25);
 for(let w=0;w<nw;w++){const u=mix(form===1?.22:.12,.94,w/(nw-1)),c=along(pts,u),Rw=Rb*Math.pow(1-u*.92,.78)+.35,nb=lv===2?4:3,tw=rr(0,TAU);
  for(let b=0;b<nb;b++){const a=tw+b/nb*TAU+rr(-.22,.22),gc=Math.cos(a-gaz);if(form===1&&gc<-.15)continue;   /* flagged: nothing on the side away from the giant */
   const L=Rw*(1+.45*gc)*rr(.85,1.12),sz=Math.max(.95,L*1.22),droop=L*mix(.26,.12,u);
   if(lv===2){const e=[c.x+Math.cos(a)*L,c.y-droop,c.z+Math.sin(a)*L];BIO.beam('rod',[c.x,c.y,c.z],e,Math.max(.035,c.r*.38),.018,rodCol(S.bark[0]));
    clumpAt('needle',c.x+Math.cos(a)*L*.82,c.y-droop*.82,c.z+Math.sin(a)*L*.82,sz,.56,hc,c.x,c.y,c.z,Rw+.6,H*.32);
    if(L>1.15)clumpAt('needle',c.x+Math.cos(a)*L*.42,c.y-droop*.42,c.z+Math.sin(a)*L*.42,sz*.88,.56,hc,c.x,c.y,c.z,Rw+.6,H*.32);st.clumps+=2;}
   else{const o=SPRIG?c.r*.85:L*.4;clumpAt('needle',c.x+Math.cos(a)*o,c.y-(SPRIG?0:droop*.5),c.z+Math.sin(a)*o,Math.max(1.1,L*1.55),.58,hc,c.x,c.y,c.z,Rw+.6,H*.32);st.clumps++;}}}
 /* the spire crown: 3 tiered clumps clothing the leader so no bare pole pokes out */
 for(let k=0;k<3;k++){const q=along(pts,mix(.88,1,k/2)),s=Math.max(.7,Rb*mix(.48,.24,k/2));
  clumpAt('needle',q.x,q.y-.15,q.z,s,mix(.75,1.15,k/2),hc,q.x,q.y,q.z,1.2,1.2);st.clumps++;}
 regTree(T,S,Rb*1.5+.5,H+.8);};

// 10 the COMBED BEECH (stations 5 and 6, the cool rainforest of the wet face; 2026-11-09): a southern beech, its bole leaning to the giant, its
// limbs mostly on that side, its leaves in flat tiers on the limbs' ends (held to them), old man's beard where the air is wettest.
B[10]=function(T,st,lv){const S=SP[T.sp],H=T.H,R=T.crownR,dir=leanDir(T,S.lean,.2),gl=Math.hypot(dir[0],dir[2])||1,ux=dir[0]/gl,uz=dir[2]/gl,gaz=Math.atan2(uz,ux);
 const n=lv===2?9:5,fh=H*rr(.4,.55),pts=[],w1=rr(-1,1)*.07*fh,w2=rr(-1,1)*.04*fh,ph=rr(0,TAU);
 for(let k=0;k<=n;k++){const t=k/n,lean=Math.tan(S.lean)*fh*t*t,w=w1*Math.sin(t*Math.PI)+w2*Math.sin(t*TAU);
  const butt=t<.14?mix(1.38,1,t/.14):1;
  pts.push({x:T.x+ux*lean+Math.cos(ph)*w,y:T.y0-.4+(fh+.4)*t,z:T.z+uz*lean+Math.sin(ph)*w,r:T.rb*(1-.5*Math.pow(t,.82))*butt,col:barkCol(S,k)});}
 st.trunk+=BIO.tube('bark6',pts,pts[0].col,{seg:lv===2?9:6,cap:true,rfn:(i,ang)=>i<=1?1+.12*Math.sin(ang*4+ph):1});
 const top=pts[n],spots=[],nL=lv===2?ri(6,9):5,wet=BIO.field('wet',T.x,T.z);let reach=R*.6,topY=top.y;
 for(let k=0;k<nL;k++){const gs=k<nL*.72,la=gaz+(gs?rr(-1.05,1.05):Math.PI+rr(-1.1,1.1)),el=rr(.18,.52),L=(H-fh)*rr(.72,1.12)*(gs?1:.62),r0=top.r*rr(.45,.66);
  const o=k<2?top:along(pts,rr(.48,.92)),lp=treeGrow({x:o.x,y:o.y,z:o.z},dirOf(la,el),L,r0,Math.max(.04,r0*.24),lv===2?5:3,-.09,.22);
  const lj=BIO.flareJoin?BIO.flareJoin(lp,{parentR:o.r==null?top.r:o.r,k:1.8,len:2.6}):lp;
  st.limb+=BIO.tube('bark6',lj,barkCol(S,k+2),{seg:lv===2?6:4,cap:true});
  const tip=lp[lp.length-1],mid=lp[lp.length-2],low=lp[Math.max(1,lp.length-3)];
  spots.push({p:tip,s:L*.46,tip:true},{p:mid,s:L*.34},{p:low,s:L*.26});
  reach=Math.max(reach,Math.hypot(tip.x-T.x,tip.z-T.z)+L*.3);topY=Math.max(topY,tip.y);
  /* secondary forks on hero limbs: breaks up horizontal poles into graceful layered beech boughs */
  if(lv===2){const fk=along(lp,rr(.45,.72)),fa=la+(k%2?1:-1)*rr(.45,.9),fL=L*rr(.42,.62),fr0=fk.r*rr(.64,.8);
   const fp=treeGrow({x:fk.x,y:fk.y,z:fk.z},dirOf(fa,el+rr(-.08,.16)),fL,fr0,Math.max(.03,fr0*.28),3,-.07,.2);
   st.limb+=BIO.tube('bark6',BIO.flareJoin?BIO.flareJoin(fp,{parentR:fk.r,k:1.65,len:2.2}):fp,barkCol(S,k+3),{seg:4,cap:true});
   spots.push({p:fp[3],s:fL*.46,tip:true});
   reach=Math.max(reach,Math.hypot(fp[3].x-T.x,fp[3].z-T.z)+fL*.3);topY=Math.max(topY,fp[3].y);}
  if(lv===2)for(let b=0,mb=Math.round(rr(0,2)*smooth(.5,.9,wet));b<mb;b++){const q=along(lp,rr(.3,.9));
   BIO.put('beard',[q.x,q.y-q.r*.4,q.z],qEuler(0,rr(0,TAU),0),[rr(.4,.8),rr(.6,1.8),.6],bright(vary(pick(PAL.mossPale),.02,.08,.06),1.2));}}
 /* the tiers: layered clumps round each spot on the limb, held to it */
 /* the leaf colour, library or not (2026-11-15): the slot keeps none of the card's own (tint keep 0, a grey map), so a white instance
    colour drew the crowns grey-white; pick draws one number, as the rr it replaces did */
 const hc=EHIGH.LIB.beech?bright(C(pick(S.leaf)),1.08):C(pick(S.leaf)),cx=T.x+ux*R*.3,cz=T.z+uz*R*.3,cy=T.y0+H*.75,sz0=R*.46*(lv===2?1:1.45);
 for(const sp of spots){const nn=lv===2?(sp.tip?3:1):(sp.tip?2:1);
  for(let c=0;c<nn;c++){const a=rr(0,TAU),d=sp.s*.5*Math.sqrt(rng()),x=sp.p.x+Math.cos(a)*d,z=sp.p.z+Math.sin(a)*d,y=sp.p.y+rr(-.08,.22)*sp.s,sz=sz0*rr(.82,1.22);
   const h=BIO.holdTo?BIO.holdTo([sp.p.x,sp.p.y,sp.p.z],[x,y,z],sz*.55):[x,y,z];clumpAt('beech',h[0],h[1],h[2],sz,.44,hc,cx,cy,cz,R,H*.32);st.clumps++;}}
 regTree(T,S,reach+1,topY-T.y0+R*.3+1);};

// ---------------------------------------------------------------- the Mother Cushion
// One plant over a whole hill (the owner: "one cushion, one hill"): the host's `mother` field says where it lies, its
// window where to look; this drapes a skin of cushion over the ground there, 2 m a cell, bubbling into domes a few
// metres across, thick in the middle and thinning to nothing at its edge; the rills cut through it. Older bubbles are
// darker and browner; the skin is greenest on the giant side. Its uv is in metres, so the rosette skin tiles at the
// same size as on the small cushions.
EHIGH.buildMother=function(q){const W=BIO.window('mother');if(!W||!BIO.hasField('mother'))return{mother:0};
 // u runs along z and v along x, so dP/du x dP/dv points UP (BIO.surf's normal): x along u faced the skin downward
 const cell=q<.75?3:2,nu=Math.round((W[3]-W[1])/cell),nv=Math.round((W[2]-W[0])/cell),g=EHIGH.GIANT;
 const bub=(x,z)=>{const a=Math.abs(Math.sin(x*.55+Math.sin(z*.31)*1.7)*Math.sin(z*.55+Math.sin(x*.29)*1.7)),b=Math.abs(Math.sin(x*.21+z*.13)*Math.sin(z*.23-x*.09));return .65*Math.pow(a,.5)+.5*Math.pow(b,.6);};
 const thick=(x,z)=>{const m=BIO.field('mother',x,z);return m<=0?-1:m;};
 const P=(u,v)=>{const z=W[1]+u*(W[3]-W[1]),x=W[0]+v*(W[2]-W[0]),m=thick(x,z),y=Y(x,z);return[x,m<0?y-.5:y+m*(1.2+1.6*bub(x,z))-.25*(1-m),z];};
 // lime on the giant side, a deeper green away from it, old browning patches, darker only deep in the crevices; the
 // rosette map divides by its own mean so the colour is the colour
 const cA=C(0xa4cc44),cB=C(0x7aa832),cOld=C(0x9a8e48),cD=C(0x4a6a26),tmp=C(0xffffff),MM=means().mother;
 const tris=BIO.surf('mother',P,nu,nv,0xffffff,{uS:(W[3]-W[1])/(EHIGH.SKIN_SCALE||1.4),vS:(W[2]-W[0])/(EHIGH.SKIN_SCALE||1.4),
  hole:(u,v)=>{const z=W[1]+u*(W[3]-W[1]),x=W[0]+v*(W[2]-W[0]);return BIO.field('mother',x,z)<.02;},
  colFn:(u,v,p)=>{const x=p[0],z=p[2],b=bub(x,z),m=Math.max(0,thick(x,z)),side=((x-W[0]-(W[2]-W[0])/2)*g[0]+(z-W[1]-(W[3]-W[1])/2)*g[1])/((W[2]-W[0])/2);
   tmp.copy(cB).lerp(cA,clamp(.5+.45*side+.2*(fbm(x*.02,z*.02,991,2)-.5),0,1));
   tmp.lerp(cOld,smooth(.64,.8,fbm(x*.012+3,z*.012,992,2))*.5);
   tmp.lerp(cD,clamp(.8-b*1.4,0,1)*.45+smooth(.3,0,m)*.3);
   return tint(tmp,MM,.95);}});
 BIO.register({name:'The Mother Cushion',key:'mother',x:(W[0]+W[2])/2,z:(W[1]+W[3])/2,y:Y((W[0]+W[2])/2,(W[1]+W[3])/2)-50,r:(W[2]-W[0])/2,h:90});
 return{mother:tris};};

// ---------------------------------------------------------------- impostors (the far plants)
// far.blobs: icosahedral blobs on a pole (sedesert's recipe); a cushion has no pole (poleU 0)
let ICO=null;
function buildFar(T,fi,st){const S=SP[T.sp],K=BIO.bucket('far');if(!ICO)ICO=new T3.IcosahedronGeometry(1,1).attributes.position.array;const ip=ICO;
 let tris=0;
 function vtx(x,y,z,nx,ny,nz,r,g,b){K.pos.push(x,y,z);K.nor.push(nx,ny,nz);K.uv.push(0,0);K.col.push(r,g,b);}
 const kk=BIO._lodKey(T.x,T.z),F=S.far||{poleU:.35},stage=T.sp===3?EHIGH.vigilStage(T.x,T.z):null,dead=stage==='torch',spike=stage==='flower'||dead;
 const bc=C(dead?pick(PAL.torch):S.bark[fi%S.bark.length]).convertSRGBToLinear();
 const g=EHIGH.GIANT,lean=Math.tan(S.lean||0);
 function blob(x,y,z,rx,ry,colA,colB,sd){const ca=C(colA).convertSRGBToLinear(),cb=C(colB).convertSRGBToLinear(),k1=sd*7.3,k2=sd*3.1;
  for(let i=0;i<ip.length;i+=3){const dx=ip[i],dy=ip[i+1],dz=ip[i+2];
   const m=1+.16*Math.sin(dx*4.1+k1)*Math.cos(dz*3.7+k2)+.1*Math.sin(dy*6.3+k2+dx*2);
   const sh=(.55+.45*smooth(-.7,.8,dy))*(.9+.2*Math.sin(dx*9+dz*7+k1)),t=smooth(-.2,.7,dy+.3*Math.sin(dx*5+k2));
   const ny=dy*.7+.45,nl=Math.hypot(dx,ny,dz)||1,yy=Math.max(-.05,dy);
   vtx(x+dx*rx*m+g[0]*lean*yy*ry,y+yy*ry*m,z+dz*rx*m+g[1]*lean*yy*ry,dx/nl,ny/nl,dz/nl,mix(cb.r,ca.r,t)*sh,mix(cb.g,ca.g,t)*sh,mix(cb.b,ca.b,t)*sh);}
  tris+=ip.length/9;}
 const taper=F.taper==null?.4:F.taper;
 if(F.poleU>0&&(T.sp!==3||spike)){const top=T.y0+T.H*F.poleU;
  const rings=[0,.06,.5,1].map(u=>{const sh=.7+.3*u*.75;return{x:T.x+g[0]*lean*(top-T.y0)*u,y:T.y0+(top-T.y0)*u,z:T.z+g[1]*lean*(top-T.y0)*u,r:Math.max(.25,T.rb*(1-taper*u)*(u<.08?1.5:1)),yy:u,col:[bc.r*sh,bc.g*sh,bc.b*sh]};});
  st.far+=BIO.lathe('far',rings,4,1,1,(Rg,a)=>Rg.r,null);}
 const L=S.leaf.map(h=>bright(h,.9)),R=T.crownR,a0=(T.seed%628)/100;
 const colOf=c=>typeof c==='number'?c:c[0]==='B'?S.bark[+c[1]%S.bark.length]:c==='L0'?L[fi%L.length]:L[+c[1]%L.length];
 F.blobs.forEach((b,bi)=>{const o=b[5]||{};if(T.sp===3&&bi===1&&!spike)return;
  const y=o.yOf==='R'?T.y0+R*b[0]:T.y0+T.H*b[0],rx=o.rxOf==='rb'?T.rb*b[1]:R*b[1],ry=o.ryOf==='R'?R*b[2]:T.H*b[2];
  const off=o.off?R*o.off:0,ca=dead&&bi===1?pick(PAL.torch):colOf(b[3]),cb=dead&&bi===1?pick(PAL.torch):colOf(b[4]);
  blob(T.x+g[0]*off+g[0]*lean*(y-T.y0),y,T.z+g[1]*off+g[1]*lean*(y-T.y0),rx,ry,ca,cb,fi+bi);});
 for(let i=0;i<tris;i++)K.k.push(kk);K.tris+=tris;BIO.tally(tris,0,0);st.far+=tris;
 T.lean=g.slice();}

// ---------------------------------------------------------------- the pass
SP.forEach((S,i)=>{if(typeof B[i]!=='function')BIO.err('ehigh: no builder for species '+i+' '+S.key);});
const newStats=()=>({trunk:0,limb:0,far:0,clumps:0,blooms:0,spikes:0,cushions:0,woolbacks:0,thorns:0,towers:0,boulders:0,stones:0,heroes:0,fars:0,byS:SP.map(()=>0)});
EHIGH.buildTrees=function(R,q){
 reseed(550041);q=q==null?1:q;R=R||2500;means();
 const st=newStats();
 const TREES=EHIGH.TREES;TREES.length=0;for(const k in HASH)delete HASH[k];
 const LOD=BIO.LOD();
 function pass(P){const sp=P.sp,S=SP[sp],opt=P.opt||{},pad=opt.pad==null?2:opt.pad,small=!!opt.small,hero=LOD.hero*(small?.94:1),mid=LOD.mid*(small?.87:1);let n=0;
  BIO.grid(P.cell,0,R,(x,z,d)=>{const Z=zones(x,z);const a=P.accept(Z,x,z);if(a<=0)return 0;
    const lod=BIO.lod(x,z);return a*(opt.lodK?lerp(1,lod,opt.lodK):1)*q;},
   (x,y,z,d)=>{if(blocked(x,z,pad))return;
    /* off the water's drawn shore (2026-11-08): EHIGH.SHORE (the host's WATER.fieldFns shore, m, under 0 in the water; 89z) keeps a root out of the
       water by its widest root and a margin, before any draw, so nothing else in the pass moves. The edge audit (99) found 3 by the stream's banks */
    if(EHIGH.SHORE&&EHIGH.SHORE(x,z)<Math.min(S.rb[1],.6)+.4)return;
    const T=EHIGH.make(sp,x,y,z);
    const ld=BIO.lodD(x,z);T.lv=ld<hero?2:(ld<mid?1:0);
    if(T.lv===0&&!S.far)return;
    if(T.lv===0&&opt.farK!=null&&rng()>opt.farK)return;
    TREES.push(T);hadd({x:x,z:z,r:(T.sp<=2?T.crownR*.9:T.rb*1.4+1)});n++;},
   {patch:opt.patch==null?.6:opt.patch,patchScale:opt.patchScale||.01,pad:pad+1});
  return n;}
 EHIGH.PASSES.forEach(pass);
 // OCTAHEDRAL IMPOSTORS FOR THE FAR TIER (core/biome 34; the final rebuild, pair 13, 2026-11-09; korona's lines): a far ragbark (4-10.5 m) and a far
 // flowering vigil spike (8-17 m) are one quad each, baked from the hero nearest the middle, built again where it stands at BIO.bakeImpostors (after
 // every placement, its own reseed), so no draw before it moves: buildFar draws no random number for these two (no torch colour), so leaving it out
 // moves nothing. Every plant here leans to the giant and the bake leans with it, so the quad is put unturned (yaw 0). The cushions, woolbacks,
 // thorns, glass towers and cereus (under the 7 m the stand-ins start at) and the rosettes and torches keep their blobs. EHIGH.IMPOSTORS=false (?diet=0
 // in 89z) keeps the blobs for all; a page without core/biome 34 keeps them too
 const IMPON=EHIGH.IMPOSTORS!==false&&typeof BIO.impostor==='function',IMPS=[];
 if(IMPON){const set=BIO.impostorSet('ehigh.trees',{label:'Far ragbarks, flowering spikes and laurels'}),c=BIO.center?BIO.center():[0,0];
  const want={4:T=>true,3:T=>EHIGH.vigilStage(T.x,T.z)==='flower',7:T=>true,10:T=>true,9:T=>T.form==null&&smooth(.5,.78,BIO.field('cold',T.x,T.z))<.35};
  [4,3,7,9,10].forEach(sp=>{const S=SP[sp];let T0=null;for(const T of TREES)if(T.sp===sp&&T.lv>0&&want[sp](T)&&(!T0||Math.hypot(T.x-c[0],T.z-c[1])<Math.hypot(T0.x-c[0],T0.z-c[1])))T0=T;if(!T0)return;
   const T1=Object.assign({},T0),st1=newStats();
   const rec=BIO.impostor('ehigh.'+S.key,()=>{BAKING=true;try{reseed(T1.seed);B[sp](Object.assign({},T1),st1,2);}finally{BAKING=false;}},{set,at:[T1.x,T1.y0,T1.z],label:S.name+' (far)'});
   if(rec)IMPS[sp]={rec,H:T1.H,ok:want[sp]};});
  if(set.recs.length)BIO.impostorItem('impTrees',set,{label:'Far ragbarks, flowering spikes and laurels'});}
 const farImp=T=>{const I=IMPS[T.sp];if(!I||!I.ok(T))return false;BIO.impostorPut('impTrees',I.rec,[T.x,T.y0,T.z],0,T.H/I.H,null);T.lean=EHIGH.GIANT.slice();st.far+=2;return true;};
 TREES.forEach((T,i)=>{if(T.lv===0){if(!farImp(T))buildFar(T,i,st);st.fars++;}else{B[T.sp](T,st,T.lv);st.heroes++;}st.byS[T.sp]++;});
 EHIGH.COUNTS=SP.map((S,i)=>st.byS[i]);
 const mo=EHIGH.buildMother(q);
 return{trees:TREES.length,heroes:st.heroes,far:st.fars,bySpecies:SP.map((S,i)=>S.key+':'+st.byS[i]).join(' '),clumps:st.clumps,blooms:st.blooms,spikes:st.spikes,
  cushions:st.cushions,woolbacks:st.woolbacks,thorns:st.thorns,towers:st.towers,tris:{trunk:st.trunk,limbs:st.limb,far:st.far,mother:mo.mother}};};
EHIGH._canopyH=function(x,z){let h=0;for(const T of EHIGH.TREES){if(Math.hypot(x-T.x,z-T.z)<80)h=Math.max(h,T.y0+T.H);}return h||2;};
// the nearest built hero of a species to a point (o.stage picks a vigil spike's stage)
EHIGH.nearestTree=function(sp,x,z,minH,o){let b=null,bd=1e9;for(const T of EHIGH.TREES){if(T.sp!==sp||T.lv<2||(minH&&T.H<minH))continue;
 if(o&&o.stage&&T.stage!==o.stage)continue;if(o&&o.minR&&T.crownR<o.minR)continue;const d=Math.hypot(T.x-x,T.z-z);if(d<bd){bd=d;b=T;}}return b;};

// ---------------------------------------------------------------- the passes (data: species, cell, acceptance from the zones, options)
// Sparse, as a cold steppe is: most of the plain is grass and turf, the plants that make it strange stand apart.
EHIGH.PASSES=[
 // the ragbark woods first (they claim the gullies)
 {sp:4,cell:9,accept:(Z)=>Z.gully*.62+Z.tor*.03,opt:{pad:1.4,patch:.5,patchScale:.02}},
 // the vigil spikes in stands on the dry slope, a few out on the puna
 {sp:3,cell:17,accept:(Z)=>Z.dry*.42+Z.puna*.018,opt:{pad:1.6,patch:.8,patchScale:.008}},
 // the poured cushions: everywhere open, most on the cold meadow and at the tors' feet
 {sp:0,cell:15,accept:(Z)=>Z.fell*.3+Z.puna*.07*(1-Z.turf*.6)+Z.scree*.08+Z.tor*.14+Z.dry*.05,opt:{pad:1,patch:.65,patchScale:.012,lodK:.3}},
 // the woolbacks on the scree, the fell and the tors
 {sp:1,cell:12,accept:(Z)=>Z.scree*.32+Z.fell*.12+Z.tor*.18,opt:{pad:.8,patch:.7,patchScale:.014,small:true,lodK:.3}},
 // the glass towers on the scree and the cold meadow
 {sp:5,cell:11,accept:(Z)=>Z.scree*.3+Z.fell*.16,opt:{pad:.8,patch:.75,patchScale:.016,small:true,lodK:.4}},
 // the thorn cushions on the dry slope and the drier puna; the cereus clumps among them and on the tors
 {sp:2,cell:10,accept:(Z)=>Z.dry*.38+Z.puna*.025*(1-Z.turf),opt:{pad:.6,patch:.6,patchScale:.018,small:true,lodK:.5,farK:.35}},
 {sp:6,cell:20,accept:(Z)=>Z.dry*.24+Z.tor*.12,opt:{pad:1,patch:.7,patchScale:.012,small:true}},
 // station 2's cloud forest (appended: on a page with no `forest` field these place nothing, and the passes above draw as they did): the
 // laurels claim the ground, the tree ferns fill the gaps and the wetter hollows
 {sp:7,cell:14,accept:(Z)=>Z.cloud*.5,opt:{pad:1.6,patch:.5,patchScale:.012,lodK:.5}},
 {sp:8,cell:9,accept:(Z)=>Z.cloud*(.25+.35*Z.wet),opt:{pad:.9,patch:.6,patchScale:.02,small:true,lodK:.6,farK:.3}},   /* thinned 2026-11-09: the first smoke load drew 29.7 M triangles */
 // station 4's firs: the forest under the crest, thinning to the treeline (the krummholz is the same pass, its form from the cold)
 {sp:9,cell:8,accept:(Z)=>Z.taiga*.55+Z.mixed*.1,opt:{pad:1.2,patch:.55,patchScale:.014,lodK:.5}},
 // stations 5 and 6: the beeches of the cool rainforest, a few up among the firs
 {sp:10,cell:13,accept:(Z)=>Z.mixed*.5+Z.taiga*.06,opt:{pad:1.6,patch:.5,patchScale:.012,lodK:.5}},
];

// ---------------------------------------------------------------- one plant alone (biomes/WORLD.md: trees as variants)
EHIGH.make=function(sp,x,y,z){const S=SP[sp];return{x:x,z:z,y0:y-(sp<=2?.05:.3),sp:sp,H:rr(S.H[0],S.H[1]),rb:rr(S.rb[0],S.rb[1]),crownR:rr(S.crownR[0],S.crownR[1]),seed:ri(0,999999)};};
EHIGH.grow=function(T,lv){means();const st=newStats();
 T.lv=lv;BAKING=true;try{if(lv===0){if(!SP[T.sp].far)return null;buildFar(T,T.seed%7,st);}else B[T.sp](T,st,lv);}finally{BAKING=false;}return st;};
})();

// Paradise: the plan every other module reads. Units are metres; y is up, x runs east, z south (towards the
// viewer of the default view). One table of where things are, so that the cut faces, the halls' shells, the
// machines in them and the labels never disagree.
//
//   the cavern   an ellipse A by B on plan; the floor near y 0, rising to a cliff band round the edge
//   the sky      a screen hung under the cavern's roof: 45 m up at the cliff's top, 290 m at the crown
//   the void     28 m between the screen and the rock: the trusses, the gantries, the pipes and the ducts
//   the cut      the plane z = ZC (the half cut), and x = XC as well for a quarter; the halls of the plant are
//                laid along z = ZC so that the cut opens them
export const A=1300,B=900,ZC=180,XC=0,VOID=28,RMAX=1.03;
export const DEPTH=70,FRONT=20;     // a hall runs back from the cut 70 m, and on 20 m in front of it (cut away)

const h2=(i,j,s)=>{let h=Math.imul(i,374761393)^Math.imul(j,668265263)^Math.imul(s+1,1442695041);h=Math.imul(h^(h>>>13),1274126177);return ((h^(h>>>16))>>>0)/4294967296;};
export const hash2=h2;
export function vnoise(x,z,s=0){const i=Math.floor(x),j=Math.floor(z);let u=x-i,v=z-j;u=u*u*(3-2*u);v=v*v*(3-2*v);
  return (h2(i,j,s)*(1-u)+h2(i+1,j,s)*u)*(1-v)+(h2(i,j+1,s)*(1-u)+h2(i+1,j+1,s)*u)*v;}
export const fbm=(x,z,n,s=0)=>{let t=0,a=0.5,w=0;for(let k=0;k<n;k++){t+=a*vnoise(x,z,s+k*17);w+=a;a*=0.5;x*=2.03;z*=2.03;}return t/w;};
export const ss=(a,b,x)=>{x=(x-a)/(b-a);x=x<0?0:x>1?1:x;return x*x*(3-2*x);};
export const rho=(x,z)=>Math.hypot(x/A,z/B);

// the screen's height over the floor's datum at ellipse radius r (0 at the crown, 1 at the cliff's top)
export const screenY=r=>45+245*Math.pow(Math.max(0,1-r*r),0.55);
// the rock over the void: VOID above the screen, then down behind the cliff's top to the ledge at RMAX
export const roofY=r=>r<=1?screenY(r)+VOID:45+VOID-(r-1)/(RMAX-1)*(VOID+5);
// the ledge behind the screen's lower edge, where the gantry rails end and the screen's frame is bolted
export const ledgeY=r=>45-(r-1)/(RMAX-1)*5;

// ---- the floor ----
export const TC={x:-200,z:-60};                       // the town's middle: Main Street runs east and west through it
export const LAKE={x:420,z:120,a:210,b:130,y:-1};
export const lakeQ=(x,z)=>Math.hypot((x-LAKE.x)/LAKE.a,(z-LAKE.z)/LAKE.b);
// the creek: from the falls on the east cliff (where the treated water comes back) down to the lake
export const CREEK=[[1255,-260],[1020,-200],[800,-60],[620,40],[520,90]];
const segD=(px,pz,ax,az,bx,bz)=>{const dx=bx-ax,dz=bz-az,t=Math.max(0,Math.min(1,((px-ax)*dx+(pz-az)*dz)/(dx*dx+dz*dz)));return Math.hypot(px-ax-t*dx,pz-az-t*dz);};
export const creekD=(x,z)=>{let d=1e9;for(let i=0;i<CREEK.length-1;i++)d=Math.min(d,segD(x,z,...CREEK[i],...CREEK[i+1]));return d;};
export function floorY(x,z){const r=rho(x,z),core=ss(180,650,Math.hypot(x-TC.x,z-TC.z));
  let y=16*ss(0.72,1,r)+(1+2.6*core)*(fbm(x/320,z/320,3,5)-0.5)*2+5*ss(0.5,0.95,r)*(fbm(x/140,z/140,2,9)-0.5);
  const q=lakeQ(x,z),bed=q<1?-1.2-6*(1-q*q):-1.2+(q-1)*4,t=ss(0.85,1.4,q);y=bed*(1-t)+y*t;
  const d=creekD(x,z);if(r<1)y-=2.4*(1-ss(3,15,d));
  return y;}

// ---- the mountain over it ----
export const XP=-4880;                                  // the portal, on the west slope
// ridged noise: sharp crests where value noise turns over, each octave weighted by the one before, so the detail
// gathers on the ridges and the valleys between stay smooth (0..1)
export const ridged=(x,z,n,s=0)=>{let t=0,a=0.5,w=1,sum=0;for(let k=0;k<n;k++){let r=1-Math.abs(2*vnoise(x,z,s+k*13)-1);r*=r*w;w=Math.min(1,r*1.8);t+=r*a;sum+=a;a*=0.5;x*=2.07;z*=2.07;}return t/sum;};
// the ridge the mountain stands in: a crest running north and south (z), wandering east and west, its height rising
// and falling into saddles and other summits; spurs and gullies running off it (the ridged noise), and foothills
// out on the valley floor
export function ridgeH(x,z){const cx=600*Math.sin(z/3100+0.7)+260*(vnoise(z/1700,3.1,52)-0.5),w=1700+600*vnoise(z/2300,7.7,53),d=(x-cx)/w,env=Math.exp(-d*d*1.15);
  const crest=430+560*Math.pow(vnoise(z/1900,1.3,54),1.3)+300*Math.max(0,Math.sin(z/1250+1.9))**3;
  return crest*env*(0.5+0.75*ridged(x/1150,z/1150,5,60))+140*ridged(x/2400+7,z/2400,4,70)*(1-0.8*env);}
// the mountain as it was, before the cutting: the town's peak, the biggest on the ridge, carved the same way
function mountBase(x,z){const b=Math.exp(-((x/2700)**2+((z+150)/2100)**2));
  return 180+Math.max(1200*b*(0.86+0.32*ridged(x/1000+5,z/1000,5,80)),ridgeH(x,z)*(1-0.6*b))+120*b*(fbm(x/900+3,z/900,4,40)-0.45)+14*(fbm(x/120,z/120,2,44)-0.5);}
// the hangar's doors stand in a cutting on the west slope; the airfield runs out from them down the valley
// face: the doors' plane; zc: the cutting's middle (the hangar's, too); half: half its width at the floor; walls:
// how far out its sides are cut vertical (the retaining walls, plant.js); run: the runway's ends
export const PORTAL={face:XP+8,zc:ZC-25,half:58,walls:140,run:[XP-2900,XP-330]};
export function mountRaw(x,z){let h=mountBase(x,z);
  // the spur the hangar is cut into: the slope built up into a cliff over the doors
  h+=80*Math.exp(-(((z-PORTAL.zc)/300)**4))*ss(XP-90,XP+10,x)*(1-ss(XP+450,XP+1100,x));
  // the airfield: the valley graded to a 0.4% fall along the runway, its taxiway and the apron
  const g=(1-ss(80,230,Math.abs(z-PORTAL.zc)))*ss(PORTAL.run[0]-450,PORTAL.run[0],x)*(1-ss(XP-150,XP-40,x));
  return h*(1-g)+(200-(XP-x)*0.004)*g;}
export function mountH(x,z){let h=mountRaw(x,z);
  if(x<PORTAL.face){const dz=Math.abs(z-PORTAL.zc),k=0.6+39.4*ss(XP-PORTAL.walls-40,XP-PORTAL.walls+10,x);h=Math.min(h,200+Math.max(0,dz-PORTAL.half)*k);}
  return h;}
// the road tunnel from the portal down to the cavern's floor, along the cut
// the hangar is the tunnel's first 250 m (HALLS); the road tunnel runs on from its back wall
export const tunnel={x0:XP+262,x1:-1282,h:9};
export const tunnelY=x=>{const f=(x-tunnel.x0)/(tunnel.x1-tunnel.x0);return 200+(floorY(-1276,ZC)-200)*Math.max(0,Math.min(1,f));};

// ---- the halls: [key, x0, x1, y0, y1, vault]; each runs from ZC-DEPTH to ZC+FRONT ----
export const HALLS=[
  // west: the hangar behind the doors, power below the road tunnel
  ['hangar',XP+10,XP+260,200,236,10],
  ['reactor',-1760,-1360,-118,-46,10],['turbine',-2220,-1800,-104,-56,7],['power',-2680,-2260,-98,-62,5],
  // under the town
  ['farm',-900,-350,-46,-21,3],['servers',-250,230,-78,-46,3],['control',-110,110,-38,-26,0],['stores',350,900,-46,-21,3],
  // east: air high, water low, the lift's lobby between
  ['air',1340,1820,52,112,7],['water',1360,2120,-54,-12,4],['reservoir',1320,2420,-150,-76,9],['wells',2480,2680,-56,-26,3],
  ['lobby',2300,2392,12,27,2],
  // the deep levels, 140 m under the floor (levels.js): the archive, the helium plant, the quantum computer, the chilled water
  ['archive',-1280,-900,-140,-122,3],['cryo',-660,-330,-140,-112,4],['quantum',-230,230,-140,-110,5],['cooling',330,680,-140,-120,3],
  // the atmosphere halls beside the air plant; the undercroft under the stores; recycling under the turbines; the refuge
  // (levels2.js)
  ['oxygen',1870,2060,40,84,4],['nitrogen',2090,2280,40,100,5],['undercroft',330,1250,-112,-60,3],['recycle',-2240,-1820,-150,-126,4],['refuge',2100,2420,-210,-188,3],
  // the mine level, under the subway: the mill, the works, two stopes
  ['mill',-900,-450,-240,-205,4],['works',-400,300,-240,-200,4],['stope1',1900,2050,-270,-215,8],['stope2',-2600,-2450,-300,-250,6]];
// the corridor of pipes under the town runs across the cut (z ZC-12..ZC+6), and so does the east service tunnel
export const RUNS=[['corridor',-1080,1080,-13,-6,0,ZC-12,ZC+6],['east',1282,2296,floorY(1276,ZC)-0.5,floorY(1276,ZC)+7.5,1,ZC-5,ZC+5],
  // the subway under everything; the utility gallery under the farms; the pipeway to the reservoir; the mine's haulage drifts
  ['subway',-2600,2440,-178,-170,1.5,ZC-9,ZC+6],['gallery',-1300,-300,-100,-94,0.5,ZC-5,ZC+5],['pipeway',700,1300,-132,-126,0.5,ZC-5,ZC+5],
  ['drift1',400,1800,-232,-227,0.25,ZC-4,ZC+4],['drift2',-2400,-950,-262,-257,0.25,ZC-4,ZC+4]];
// shafts: [key, x, width, y0, y1 or null for 6 m under the surface]
export const SHAFTS=[['intake',1726,12,115,null],['exhaust',1565,10,115,null],['lift',2346,20,30,null],['well1',2531,2,-380,-59],['well2',2631,2,-380,-59],['deep',-290,10,-140,-14],['skip',330,8,-236,-181],['raise',-940,6,-256,-181]];
export const shaftTop=s=>s[4]==null?mountH(s[1],ZC)-6:s[4];

// a hall's outline on the cut: a box with a vaulted roof
export function hallOutline(x0,x1,y0,y1,vault,n=16){const P=[[x0,y0],[x1,y0],[x1,y1]];
  for(let i=1;i<n;i++){const f=i/n;P.push([x1+(x0-x1)*f,y1+vault*Math.sin(Math.PI*f)]);}P.push([x0,y1]);return P;}
// the cavern's outline on a vertical line through the plan: pos(s) gives (x,z) for the line's coordinate s
export function pocketOutline(pos,s0,s1,n=260){
  const rAt=s=>{const p=pos(s);return rho(p[0],p[1]);};
  // where the line crosses r = 1 and r = RMAX (the cavern is convex, so twice each)
  const find=(target,lo,hi)=>{for(let k=0;k<60;k++){const m=(lo+hi)/2;if((rAt(m)<target)===(rAt(lo)<target))lo=m;else hi=m;}return (lo+hi)/2;};
  let sMin=s0,best=1e9;for(let k=0;k<=400;k++){const s=s0+(s1-s0)*k/400,r=rAt(s);if(r<best){best=r;sMin=s;}}
  if(best>=RMAX)return null;
  const a3=find(RMAX,s0,sMin),b3=find(RMAX,sMin,s1),a1=find(1,s0,sMin),b1=find(1,sMin,s1),P=[];
  const L=(a,b,f,m,skip)=>{for(let i=skip?1:0;i<=m;i++){const s=a+(b-a)*i/m;P.push([s,f(s)]);}};
  const fy=s=>{const p=pos(s);return floorY(p[0],p[1]);},ly=s=>ledgeY(Math.max(1,rAt(s))),ry=s=>roofY(rAt(s));
  L(a3,a1,ly,4);P.push([a1,fy(a1)]);L(a1,b1,fy,n,1);P.push([b1,ly(b1)]);L(b1,b3,ly,4,1);
  // back over the top, the end points left out (the roof meets the ledge there)
  for(let i=n-1;i>=1;i--){const s=a3+(b3-a3)*i/n;P.push([s,ry(s)]);}
  return P;}

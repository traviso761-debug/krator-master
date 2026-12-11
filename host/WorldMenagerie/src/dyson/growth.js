// ---------- the numbers: how fast Mercury becomes a swarm ----------
// Pure functions of the city file's "growth" block and a year, no three.js and no DOM (tests/dyson.test.js reads them).
//
// The sketch is the classic one (Armstrong and Sandberg, 2013): an industry on Mercury that builds copies of itself
// out of Mercury, so it doubles every so often, and whatever it does not spend on copies it launches as collectors.
// Everything here hangs on four numbers:
//   areal          kg of swarm per square metre of sunlight caught (film, structure, the emitter on its back)
//   shells         the swarm's inner and outer radius, in AU (inside Venus, so Venus and the Earth stay lit)
//   yield          how much of a tonne dug out of Mercury ends up in a collector (the rest is oxygen, slag, waste heat)
//   doublingYears  how long the industry takes to build a copy of itself
// and on one assumption, the weakest: that it keeps doubling to the end. The surface of Mercury has room for about a
// million works like the one on this page; by the last few years the industry is doing the work of trillions of them,
// so by then it must be digging from orbit and down into the planet, powered by the swarm it has built. The page says so.
export const AU=1.495978707e11;
export const YEAR=3.15576e7;

export function growthModel(G={}){
  const mercuryKg=G.mercuryKg==null?3.301e23:G.mercuryKg;
  const sunW=G.sunW==null?3.828e26:G.sunW;
  const shells=G.shells||[0.5,0.66];
  const areal=G.areal==null?1.0:G.areal;
  const yieldF=G.yield==null?0.32:G.yield;
  const Td=G.doublingYears==null?0.75:G.doublingYears;
  const eff=G.efficiency==null?0.2:G.efficiency;
  const humanityW=G.humanityW==null?1.9e13:G.humanityW;
  const collectorM2=G.collectorM2==null?7.8e4:G.collectorM2;
  // one works like the one on the page: its mass driver's throughput, kg a second
  const worksKgS=G.worksKgPerSec==null?2000:G.worksKgPerSec;
  const worksKgYr=worksKgS*YEAR;
  const rMid=(shells[0]+shells[1])/2*AU;
  const areaM2=4*Math.PI*rMid*rMid;
  const swarmKgFull=areal*areaM2;
  const minedFull=swarmKgFull/yieldF;
  const k=Math.LN2/Td;
  // the seed: the swarm's mass in year 0 is set so that its rate of growth needs exactly one works' digging
  const swarm0=worksKgYr*yieldF/k;
  const years=Math.log2(swarmKgFull/swarm0)*Td;
  const swarmKg=y=>Math.min(swarmKgFull,swarm0*Math.pow(2,Math.max(0,y)/Td));
  const coverage=y=>swarmKg(y)/swarmKgFull;
  const minedKg=y=>swarmKg(y)/yieldF;
  const mercuryLeftKg=y=>Math.max(0,mercuryKg-minedKg(y));
  // the digging rate now, and how many first works that is; zero once the swarm is whole
  const digKgYr=y=>y>=years?0:minedKg(y)*k;
  const works=y=>digKgYr(y)/worksKgYr;
  const interceptW=y=>coverage(y)*sunW;
  const electricW=y=>interceptW(y)*eff;
  const collectors=y=>coverage(y)*areaM2/collectorM2;
  // Mercury's radius, if what is left were pressed back into a ball of the same density
  const radiusFrac=y=>Math.cbrt(mercuryLeftKg(y)/mercuryKg);
  return {mercuryKg,sunW,shells,areal,yieldF,Td,eff,humanityW,collectorM2,worksKgS,worksKgYr,rMid,areaM2,
    swarmKgFull,minedFull,swarm0,years,swarmKg,coverage,minedKg,mercuryLeftKg,digKgYr,works,interceptW,electricW,
    collectors,radiusFrac,fracMercury:minedFull/mercuryKg};
}

// a number the way the page writes it: 3.2 trillion, 41 thousand, 7.8 × 10²²
let SCI=false;export const setSci=v=>{SCI=!!v;};
export function big(x,unit=''){
  const u=unit?' '+unit:'';
  if(!isFinite(x))return '∞'+u;
  if(SCI&&x>=1000){const e=Math.floor(Math.log10(x)),m=x/Math.pow(10,e);return m.toFixed(1)+' × 10'+String(e).split('').map(c=>'⁰¹²³⁴⁵⁶⁷⁸⁹'[+c]).join('')+u;}
  if(x<1000)return (x<10?x.toFixed(x<1?2:1):Math.round(x).toString())+u;
  const names=[[1e3,'thousand'],[1e6,'million'],[1e9,'billion'],[1e12,'trillion']];
  if(x<1e15){let n=names[0];for(const q of names)if(x>=q[0])n=q;const v=x/n[0];return (v<10?v.toFixed(1):Math.round(v))+' '+n[1]+u;}
  const e=Math.floor(Math.log10(x)),m=x/Math.pow(10,e);
  const sup=String(e).split('').map(c=>'⁰¹²³⁴⁵⁶⁷⁸⁹'[+c]).join('');
  return m.toFixed(1)+' × 10'+sup+u;
}
export function watts(w){
  const s=[[1e24,'YW'],[1e21,'ZW'],[1e18,'EW'],[1e15,'PW'],[1e12,'TW'],[1e9,'GW'],[1e6,'MW'],[1e3,'kW'],[1,'W']];
  for(const [v,n] of s)if(w>=v){const q=w/v;return (q<10?q.toFixed(1):Math.round(q))+' '+n;}
  return '0 W';
}

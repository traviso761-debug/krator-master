// ================================================================= ISLE DEMO — Tei Lete, the Red Tails' cove (PF-02) and its skiff posts
// [G data] kits/islanders/PLAN-SEA-ROVERS.md step K4. The Kautoan sea-rovers' cove at the head of a bay on a north-east isle,
// 58 km from Kautoa and 46 km from the Raptor camp (the pin found by probe, 2026-12-14), out of sight of both; and a skiff
// post on the bay's west shore watching the way in. ISLE_ROVERS.make() lays the cove from one KRMOD.cove record
// (kits/islanders/extra/88s, on KCAMP.pirateCove: core/camp/53) on the first shore point near the pin whose whole strand is
// dry ground with water off its mouth, and pitches each post with KCAMP.outlawCamp on the kautoan_rovers row (the approach
// channel its road, the mangroves its cover). No three.js, no DOM: every number is a function of the world's fields, the spec
// and the band's seed, so the same cove comes out in Godot. 88q-world-rovers.js draws it; it decides nothing.
// The band is not on core/simulation yet and raids nothing: its raids on the coasters (KCAMP raids, by flag) are the next step.
//   ISLE_ROVERS.SPEC                    the band
//   ISLE_ROVERS.make(opt) -> {cove: KRMOD.cove record + site, posts: [outlawCamp records], errors: []}
var ISLE_ROVERS=(function(){
const SPEC={id:'pf02-tei-lete',name:'Tei Lete (the Red Tails)',stage:'established',near:[69000,-106000],look:1500,step:50,dirs:16,
 wind:[-1,0],                       /* the trade wind off the east: the tar works' smoke goes west, along the shore */
 posts:[{id:'pf02-post-west',side:-1,out:600,off:1200}],channel:4000,postBox:2000,   /* out: along the way in from the mouth; off: to its side. One post, on the bay's west shore: the east shore and the islets off the mouth are low and open, and core/camp finds no ground there out of sight of the way in (probed 2026-12-14) */
 grid:50,march:8};   /* the lookout search coarser than core/camp's defaults (20 m, 4 m): a 2 km box at load */
const land=(x,z)=>WORLD.inside(x,z)&&WORLD.H(x,z)>WORLD.water(x,z);
/* the cove's ground: from the shore point s, up the axis for the strand's length plus 10 m, the strand's width plus 20 m
   each side dry; 20 m and 60 m off the mouth water. Candidates nearest the pin first, then by direction: a fixed order. */
function siteFor(len,wid){const n=Math.floor(SPEC.look/SPEC.step),C=[];
 for(let j=-n;j<=n;j++)for(let i=-n;i<=n;i++){if(i*i+j*j>n*n)continue;C.push([i,j,i*i+j*j]);}
 C.sort((a,b)=>a[2]-b[2]||a[1]-b[1]||a[0]-b[0]);
 for(const c of C){const x=SPEC.near[0]+c[0]*SPEC.step,z=SPEC.near[1]+c[1]*SPEC.step;if(!land(x,z))continue;
  for(let k=0;k<SPEC.dirs;k++){const a=k/SPEC.dirs*Math.PI*2,ax=[Math.cos(a),Math.sin(a)],sd=[-ax[1],ax[0]];
   if(land(x-ax[0]*20,z-ax[1]*20)||land(x-ax[0]*60,z-ax[1]*60))continue;
   let ok=true;for(let t=0;t<=len+10&&ok;t+=10)for(const l of [-(wid/2+20),0,wid/2+20])if(!land(x+ax[0]*t+sd[0]*l,z+ax[1]*t+sd[1]*l)){ok=false;break;}
   if(ok)return{x,z,axis:[+ax[0].toFixed(6),+ax[1].toFixed(6)]};}}
 return null;}
let last=null;
function make(opt){opt=opt||{};const world=opt.world==null?4242:opt.world,out={cove:null,posts:[],errors:[]};last=out;
 /* the strand's length is the record's own (its census and houses); laid once at the origin to learn it, then on the site */
 const probe=KRMOD.cove({id:SPEC.id,world,stage:SPEC.stage});
 const site=siteFor(probe.cove.spine.length,probe.cove.spine.width);
 if(!site){out.errors.push(SPEC.id+': no shore near the pin takes the strand');return out;}
 const C=KRMOD.cove({id:SPEC.id,world,stage:SPEC.stage,site:{x:site.x,z:site.z,axis:site.axis,width:probe.cove.spine.width,wind:SPEC.wind}});
 C.site=site;out.cove=C;C.faults.forEach(f=>out.errors.push(SPEC.id+': '+f));
 /* the skiff posts: a way in (from the mouth out along the bay, turned by the post's bear, radians) is each one's road; each
    searches a box on its side of it, out from the mouth */
 const B=SPEC.postBox;
 for(const P of SPEC.posts){const b=P.bear||0,c=Math.cos(b),s=Math.sin(b),ax=[site.axis[0]*c-site.axis[1]*s,site.axis[0]*s+site.axis[1]*c],sd=[-ax[1],ax[0]],road=[];
  for(let t=200;t<=SPEC.channel;t+=200)road.push([site.x-ax[0]*t,site.z-ax[1]*t]);
  const cx=site.x-ax[0]*P.out+sd[0]*P.side*P.off,cz=site.z-ax[1]*P.out+sd[1]*P.side*P.off;
  const p=KCAMP.outlawCamp({id:P.id,world,culture:'kautoan_rovers',road,ground:{h:(x,z)=>Math.max(WORLD.H(x,z),WORLD.water(x,z)),ok:land},
   cover:(x,z)=>{const a=WORLD.at(x,z);return a&&a.mangal>0?Math.min(1,a.mangal):0;},box:{x0:cx-B/2,z0:cz-B/2,x1:cx+B/2,z1:cz+B/2},grid:SPEC.grid,march:SPEC.march});
  p.side=P.side;p.road=road;if(p.error)out.errors.push(P.id+': '+p.error);out.posts.push(p);}
 return out;}
return{SPEC,make,siteFor,land,last:()=>last};})();

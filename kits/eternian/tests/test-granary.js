#!/usr/bin/env node
/* The Eternian comb granary's record (ETGRAN, extra/88x-et-granary-record.js) on tools/ktest.js: seven hexagonal bins in a
   honeycomb on a flower of seven lots, as a plain record on core/modhouse. Checks the honeycomb (the bins face to face, on
   their flower), the holding (a bin's volume from its walls, tonnes by a good's density: godot/krator/CARGO.md), the two
   owners, determinism, an edit, and the rules by negatives.   node kits/eternian/tests/test-granary.js [seeds an owner, default 2000] */
'use strict';
const path=require('path');
const T=require('../../../tools/ktest.js')(__filename);
const ROOT=path.join(__dirname,'..','..','..');
require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
const GR=require(path.join(__dirname,'..','extra','88x-et-granary-record.js'));
const N=Math.max(300,+process.argv[2]||2000),AP=Math.cos(Math.PI/6);
const mk=(w,s)=>GR.house({seed:s==null?7:s,wealth:w}),valid=H=>GR.validate(H).length===0;

const all=[],bad=[];
for(const w of GR.OWNERS)for(let s=1;s<=N;s++){const H=GR.house({seed:s*7919+3,wealth:w});all.push(H);const e=GR.validate(H);if(e.length&&bad.length<5)bad.push(w+' '+s+': '+e[0]);}
T.ok(N+' seeds an owner all keep the rules',bad.length===0,bad.join(' | '));
T.ok('seven bins: one in the middle, six round it a face apart',all.every(H=>{const b=GR.binsOf(H);
 return b.length===7&&b[0].x===0&&b[0].z===0&&b.slice(1).every(q=>Math.abs(Math.hypot(q.x,q.z)-H.frame.pitch)<.01)&&Math.abs(H.frame.pitch-2*H.frame.Rb*AP)<.02;}));
T.ok('no two bins nearer than a face apart',all.slice(0,200).every(H=>{const b=GR.binsOf(H);return b.every(p=>b.every(q=>p===q||Math.hypot(p.x-q.x,p.z-q.z)>H.frame.pitch-.02));}));
T.ok('the honeycomb stands on a flower: under 14 m to its corner, 30 m across at most',all.every(H=>H.frame.outer<14&&H.lot.w<=30&&H.lot.d<=30),
 Math.max.apply(null,all.map(H=>H.lot.d)).toFixed(2)+' m the deepest');
T.ok('a bin holds what its inner walls enclose, less the freeboard, and its hopper',all.every(H=>{const F=H.frame,Ri=F.Rb-F.wall,a=1.5*Math.sqrt(3)*Ri*Ri;
 return Math.abs(GR.binsOf(H)[0].m3-(a*(F.binH-F.freeboard)+a*F.hop/3))<.02;}));
T.ok('the State\'s holds 1,950 to 2,350 t of grain, a ward\'s 1,250 to 1,650 t',all.every(H=>H.wealth==='state'?H.need.grainT>=1950&&H.need.grainT<=2350:H.need.grainT>=1250&&H.need.grainT<=1650),
 Math.min.apply(null,all.map(H=>H.need.grainT))+' to '+Math.max.apply(null,all.map(H=>H.need.grainT))+' t');
T.ok('the holding follows the good\'s density: a lighter good, fewer tonnes',all.slice(0,50).every(H=>GR.holds(H,400)<GR.holds(H)&&GR.holds(H,GR.GRAIN_KG_M3)===H.need.grainT&&GR.holds(H,0)===0));
T.ok('a cart passes under the spouts: 1.8 m or more',all.every(H=>H.frame.clear-H.frame.hop>=1.8));
T.ok('the head house stands under 20 m',all.every(H=>H.frame.height<=20&&H.frame.yt>H.frame.yb));
T.ok('a ward\'s granary is the plain one: no lantern, no bronze leg',all.filter(H=>H.wealth==='ward').every(H=>H.slots.head==='head_plain'&&H.slots.leg==='leg_timber'));
T.ok('nobody lives in a granary; it gives 8 to 14 jobs',all.every(H=>H.need.people===0&&H.need.jobs>=8&&H.need.jobs<=14));
T.ok('the same seed gives the same granary',JSON.stringify(mk('state',41))===JSON.stringify(mk('state',41)));
T.ok('the interior is the bins, as data',mk('state').interior.format==='et-granary-bins'&&mk('state').interior.bins.length===7);
{const H=mk('state',9),to=H.slots.floor==='floor_open'?'floor_screened':'floor_open',E=GR.edit(H,{slot:'floor',part:to});
 const H2=E&&E.house?E.house:E,diff=Object.keys(H.slots).filter(k=>H.slots[k]!==H2.slots[k]);
 T.ok('an edit changes its slot and no other',diff.length===1&&diff[0]==='floor'&&valid(H2),diff.join(','));}
T.neg('a honeycomb wider than its flower is refused',valid,(()=>{const H=mk('state');H.frame.outer=GR.FLOWER_R+1;return H;})(),mk('state'));
T.neg('bins that do not touch are refused',valid,(()=>{const H=mk('state');H.frame.pitch+=1;return H;})(),mk('state'));
T.neg('a hopper a cart cannot pass under is refused',valid,(()=>{const H=mk('ward');H.frame.clear=2.6;return H;})(),mk('ward'));
T.neg('a lantern on a ward\'s granary is refused',valid,(()=>{const H=mk('ward');H.slots.head='head_lantern';return H;})(),mk('ward'));
T.neg('a part in another slot is refused',valid,(()=>{const H=mk('state');H.slots.leg='floor_open';return H;})(),mk('state'));
T.done();

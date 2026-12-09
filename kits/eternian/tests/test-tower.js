#!/usr/bin/env node
/* The Eternian towers' record (ETTOWER, extra/88t-et-tower-record.js) on tools/ktest.js: Fulcrum's suite, bureau and stack
   towers as plain records on core/modhouse. Checks the programmes' ranges, the height cap, the setbacks, the floors the
   census reads (a suite's grade rising with its floor), determinism, an edit as a delta by slot id, and the rules by
   negatives (a fault and its fix).   node kits/eternian/tests/test-tower.js [seeds a programme, default 3000] */
'use strict';
const path=require('path');
const T=require('../../../tools/ktest.js')(__filename);
const ROOT=path.join(__dirname,'..','..','..');
require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
const TW=require(path.join(__dirname,'..','extra','88t-et-tower-record.js'));
const N=Math.max(500,+process.argv[2]||3000);
const clone=H=>JSON.parse(JSON.stringify(H));

/* the sweep */
const all=[],bad=[],seen={};
for(const w of TW.PROGRAMMES)for(let s=1;s<=N;s++){const H=TW.house({seed:s,wealth:w});all.push(H);
 const e=TW.validate(H);if(e.length)bad.push(w+' '+s+': '+e[0]);(seen[w]=seen[w]||{})[H.frame.storeys]=1;}
T.ok('every tower of the sweep is valid',bad.length===0,bad.slice(0,3).join(' | ')||all.length+' towers');
T.ok('a record is plain data',all.slice(0,50).every(H=>JSON.stringify(clone(H))===JSON.stringify(H)));
T.ok('every height of each programme is drawn by some seed',TW.PROGRAMMES.every(w=>{for(let n=TW.RANGE[w][0];n<=TW.RANGE[w][1];n++)if(!seen[w][n])return false;return true;}),JSON.stringify(Object.keys(seen).map(w=>w+' '+Object.keys(seen[w]).join(','))));
T.ok('no roof stands over the cap',all.every(H=>H.frame.height<=TW.CAP_H),'tallest '+Math.max(...all.map(H=>H.frame.height))+' m under '+TW.CAP_H);
T.ok('the tallest suite tower clears 55 m and the shortest tower 28 m',Math.max(...all.map(H=>H.frame.height))>55&&Math.min(...all.map(H=>H.frame.height))>28);
T.ok('a suite tower steps back twice, a bureau once, a stack never',all.every(H=>H.frame.bands.length===(H.wealth==='suite'?3:H.wealth==='bureau'?2:1)));
T.ok('a bureau is two shafts on a bar, the others one',all.every(H=>(H.wealth==='bureau')===!!H.frame.twin));
T.ok('every podium stands on a flower of seven lots',all.every(H=>H.frame.podR<=TW.FLOWER_R&&H.lot.w<=36));

/* the floors the census reads */
const fl=all.map(H=>TW.floorsOf(H));
T.ok('a tower has a floor a storey, level over level',all.every((H,i)=>fl[i].length===H.frame.storeys&&fl[i].every((f,j)=>f.storey===j&&(!j||f.y>fl[i][j-1].y))));
T.ok('the top floor ends at the roof',all.every((H,i)=>{const f=fl[i][fl[i].length-1];return Math.abs(f.y+H.frame.sh-H.frame.top)<.011;}));
T.ok('a floor is never wider than the one under it',fl.every(F=>F.every((f,j)=>!j||f.R<=F[j-1].R+1e-9)));
T.ok('a suite tower houses people, a bureau and a stack none',all.every(H=>H.wealth==='suite'?H.need.people>=30&&H.need.suites>=7:H.need.people===0));
T.ok('a bureau gives 100 to 400 desks, a stack 900 m2 of paper or more',all.every(H=>H.wealth==='bureau'?H.need.jobs>=100&&H.need.jobs<=400:H.wealth==='stack'?H.need.stackM2>=900:true));
T.ok('the grade rises with the floor in every suite tower',all.filter(H=>H.wealth==='suite').every((H,i)=>{const f=TW.floorsOf(H).filter(x=>x.use==='suite');return f.every((x,j)=>x.grade===j+1);}));

/* the storeys asked for, and the same seed twice */
T.ok('storeys asked for are clamped to the programme',TW.house({seed:5,wealth:'suite',storeys:40}).frame.storeys===16&&TW.house({seed:5,wealth:'stack',storeys:2}).frame.storeys===8);
T.ok('the same seed gives the same tower',TW.signature(TW.house({seed:77,wealth:'suite'}))===TW.signature(TW.house({seed:77,wealth:'suite'}))&&JSON.stringify(TW.house({seed:77,wealth:'bureau'}))===JSON.stringify(TW.house({seed:77,wealth:'bureau'})));
T.ok('another seed gives another tower',new Set(all.filter(H=>H.wealth==='suite').slice(0,200).map(H=>TW.signature(H)+'/'+H.frame.storeys+'/'+H.style.roofMk+'/'+H.style.mk)).size>60);

/* an edit is a delta by slot id */
{const H=TW.house({seed:9,wealth:'suite',storeys:12}),to=H.slots.crown==='crown_garden'?'crown_lantern':'crown_garden',E=TW.edit(H,{slot:'crown',part:to});
 const H2=E&&E.house?E.house:E,diff=Object.keys(H.slots).filter(k=>H.slots[k]!==H2.slots[k]);
 T.ok('an edit changes its slot and no other',diff.length===1&&diff[0]==='crown'&&H2.slots.crown===to&&TW.validate(H2).length===0,diff.join(','));}

/* the rules, a fault and its fix */
const mk=(w,n)=>TW.house({seed:31,wealth:w,storeys:n});
T.neg('a roof over the cap is refused',H=>TW.validate(H).length===0,(()=>{const H=mk('suite',16);H.frame.capH=40;return H;})(),mk('suite',16));
T.neg('a band wider than the one under it is refused',H=>TW.validate(H).length===0,(()=>{const H=mk('suite',12);H.frame.bands[1].R=H.frame.bands[0].R+1;return H;})(),mk('suite',12));
T.neg('a window band on a stack is refused',H=>TW.validate(H).length===0,(()=>{const H=mk('stack',9);H.slots['band.0']='band_office';return H;})(),mk('stack',9));
T.neg('a part in another slot is refused',H=>TW.validate(H).length===0,(()=>{const H=mk('bureau',10);H.slots.crown='podium_hall';return H;})(),mk('bureau',10));
T.neg('a podium wider than its flower is refused',H=>TW.validate(H).length===0,(()=>{const H=mk('suite',16);H.frame.podR=TW.FLOWER_R+2;return H;})(),mk('suite',16));
T.neg('storeys outside the programme are refused',H=>TW.validate(H).length===0,(()=>{const H=mk('stack',10);H.frame.storeys=14;return H;})(),mk('stack',10));
T.done();

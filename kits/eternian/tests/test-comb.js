#!/usr/bin/env node
/* The Eternian comb house's record (ETCOMB, extra/88v-et-comb-record.js) on tools/ktest.js: Fulcrum's dense dwelling, six
   houses in a ring round a court on a flower of seven lots, as a plain record on core/modhouse. Checks the frame (the
   ring on its flower, the court's light, the wing's depth), the rooms the census reads, the two dresses, determinism, an
   edit as a delta by slot id, and the rules by negatives.   node kits/eternian/tests/test-comb.js [seeds a dress, default 2000] */
'use strict';
const path=require('path');
const T=require('../../../tools/ktest.js')(__filename);
const ROOT=path.join(__dirname,'..','..','..');
require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
const CB=require(path.join(__dirname,'..','extra','88v-et-comb-record.js'));
const N=Math.max(300,+process.argv[2]||2000);
const clone=H=>JSON.parse(JSON.stringify(H));
const mk=(w,s)=>CB.house({seed:s==null?7:s,wealth:w});

const all=[],bad=[];
for(const w of CB.DRESSES)for(let s=1;s<=N;s++){const H=CB.house({seed:s*7919+3,wealth:w});all.push(H);const e=CB.validate(H);if(e.length&&bad.length<5)bad.push(w+' '+s+': '+e[0]);}
T.ok(N+' seeds a dress all keep the rules',bad.length===0,bad.join(' | '));
T.ok('the ring stands on a flower: 13.4 to 14.6 m to its corner, 30 m across at most',all.every(H=>H.frame.Ro>=13.4&&H.frame.Ro<=14.6&&H.lot.w<=30.5));
T.ok('the court is 8.6 m across or more, the wing 6.7 m deep or more',all.every(H=>H.frame.Rc*2*Math.cos(Math.PI/6)>=8.6&&H.frame.depth>=6.7),
 Math.min.apply(null,all.map(H=>H.frame.depth)).toFixed(2)+' m the shallowest wing');
T.ok('three storeys, six wings, the ridge under 14 m',all.every(H=>H.frame.storeys===3&&H.frame.wings===6&&H.frame.height<=14));
T.ok('eighteen rooms, the gate hall in wing 0 and nowhere else',all.every(H=>{const r=CB.roomsOf(H);return r.length===18&&r.filter(x=>x.use==='gate').length===1&&r.find(x=>x.use==='gate').wing===0&&r.find(x=>x.use==='gate').storey===0;}));
T.ok('every storey over the ground is a household',all.every(H=>CB.roomsOf(H).filter(r=>r.storey>0).every(r=>r.use==='dwelling'&&r.households===1)));
T.ok('a comb house holds 12 to 17 households',all.every(H=>H.need.households>=12&&H.need.households<=17),
 Math.min.apply(null,all.map(H=>H.need.households))+' to '+Math.max.apply(null,all.map(H=>H.need.households)));
T.ok('the common dress houses 60 to 85, the poor 72 to 102',all.every(H=>H.wealth==='poor'?H.need.people>=72&&H.need.people<=102:H.need.people>=60&&H.need.people<=85));
T.ok('its jobs are its shops and workrooms',all.every(H=>H.need.jobs===H.need.shops*2+H.need.workrooms*4&&H.need.shops+H.need.workrooms<=5));
T.ok('the poor dress is silt, with no bronze gate, steel window or roof garden',all.filter(H=>H.wealth==='poor').every(H=>H.style.mk==='silt'&&H.slots.gate==='gate_plank'&&H.slots.upper==='upper_shutters'&&Object.keys(H.slots).every(k=>H.slots[k]!=='roof_garden')));
{const seen={};for(const H of all)for(const k in H.slots)seen[H.slots[k]]=1;
 T.ok('every part of the catalogue is drawn by some seed',Object.keys(CB.parts||{}).length===0||Object.keys(CB.parts).every(p=>seen[p]),Object.keys(CB.parts||{}).filter(p=>!seen[p]).join(' '));}
T.ok('the same seed gives the same house',JSON.stringify(mk('common',41))===JSON.stringify(mk('common',41))&&CB.signature(mk('poor',5))===CB.signature(mk('poor',5)));
T.ok('another seed gives another house',CB.signature(mk('common',41))!==CB.signature(mk('common',42)));
T.ok('the interior is the rooms, as data',mk('common').interior.format==='et-comb-rooms'&&mk('common').interior.rooms.length===18);

/* an edit is a delta by slot id */
{const H=mk('common',9),to=H.slots['roof.3']==='roof_garden'?'roof_loft':'roof_garden',E=CB.edit(H,{slot:'roof.3',part:to});
 const H2=E&&E.house?E.house:E,diff=Object.keys(H.slots).filter(k=>H.slots[k]!==H2.slots[k]);
 T.ok('an edit changes its slot and no other',diff.length===1&&diff[0]==='roof.3'&&H2.slots['roof.3']===to&&CB.validate(H2).length===0,diff.join(','));}

/* the rules, each by a fault and its fix */
const valid=H=>CB.validate(H).length===0;
T.neg('a ring wider than its flower is refused',valid,(()=>{const H=mk('common');H.frame.Ro=CB.FLOWER_R+1;return H;})(),mk('common'));
T.neg('a court too narrow for light is refused',valid,(()=>{const H=mk('common');H.frame.Rc=3;return H;})(),mk('common'));
T.neg('a second gate is refused',valid,(()=>{const H=mk('common');H.slots['ground.3']='ground_gate';return H;})(),mk('common'));
T.neg('a wing without a roof is refused',valid,(()=>{const H=mk('poor');delete H.slots['roof.2'];return H;})(),mk('poor'));
T.neg('a roof garden on the poor dress is refused',valid,(()=>{const H=mk('poor');H.slots['roof.1']='roof_garden';return H;})(),mk('poor'));
T.neg('a part in another slot is refused',valid,(()=>{const H=mk('common');H.slots.court='roof_loft';return H;})(),mk('common'));
T.done();

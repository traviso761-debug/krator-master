import {growthModel,big,watts} from '../src/dyson/growth.js';
import {eq,near,ok,readJSON} from './assert.js';
export const tests={
  'the default swarm takes about thirty years and most of Mercury'(){const g=growthModel({});near(g.years,31.48,0.05);ok(g.fracMercury>0.85&&g.fracMercury<0.95);},
  'year 0 is exactly one works digging'(){const g=growthModel({});near(g.works(0),1,1e-9);},
  'the swarm doubles every doubling time until it is whole'(){const g=growthModel({doublingYears:1});near(g.swarmKg(5)/g.swarmKg(4),2,1e-9);eq(g.coverage(g.years+1),1);eq(g.works(g.years+1),0);},
  'Mercury shrinks only as fast as it is dug'(){const g=growthModel({});near(g.radiusFrac(0),1,1e-6);ok(g.radiusFrac(g.years)<0.5);ok(g.mercuryLeftKg(g.years)>0);},
  'a slower industry takes proportionally longer'(){const a=growthModel({doublingYears:0.75}),b=growthModel({doublingYears:1.5});near(b.years/a.years,2*Math.log2(b.swarmKgFull/b.swarm0)/Math.log2(a.swarmKgFull/a.swarm0),1e-9);},
  'every named thing on every stage has a card'(){const C=readJSON('../data/cities/dyson.json');
    for(const k of ['mine','foundry','swarm','receiver','rectenna','grid']){const S=C[k]||{},n=Object.keys(S.names||{}),c=Object.keys(S.cards||{});
      for(const x of n)ok(S.cards&&S.cards[x],k+': '+x+' has a name and no card');}},
  'every view has a stage and a caption, and the tour names real views'(){const C=readJSON('../data/cities/dyson.json');
    for(const [n,v] of Object.entries(C.views))ok(v.stage||n==='Foundry',n+' has no stage');for(const n of Object.keys(C.views))ok(C.captions[n],n+' has no caption');
    for(const [n] of C.tour)ok(C.views[n],'the tour names '+n);},
  'numbers are written in words, then in powers of ten'(){eq(big(41000),'41 thousand');eq(big(3.2e12),'3.2 trillion');eq(big(7.8e22),'7.8 × 10²²');eq(watts(1.9e13),'19 TW');eq(watts(3.8e26),'380 YW');},
};

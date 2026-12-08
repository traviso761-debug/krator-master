// TARGET: hub02 — Hub 02 and the Ancient Mines, burnt out.
//
// Two places on the map, joined by the Line's tunnels, both gone through by fire: Hub 02, a robot hub like Hub 01 (a
// tower in an industrial pit, arms of works into its valley), its tower broken at 150 m and everything charred; and
// the Ancient Mines, the same pit and works with no tower, the pit floor drowned, headframes round the rim. One
// builder draws all three (src/8aq-hub01.js, buildHub01: d = 2 is burnt out, opt.mines the Mines), with Hub 01's
// robot hamlets (targets/hub01/8aq7, 8aq8, read in place) burnt with them. See NOTES.md.
const TITLE='Hub 02 and the Ancient Mines — burnt out';
const GROUND_C=0;
const DECAYS=[2];
// t is the burnt site's x: Hub 02 west, the Mines east, their ground tiles meeting at x = 0 as Hub 01's two do
const ROWS={
 hub02:{z:0,s:2600,t:-2600,r:1500,ds:[2]},
 mines:{z:0,s:2600,t:2600,r:1500,ds:[2]},
};
const RUINS=[[-2600,0,750],[2600,0,750]];
const EXTRA_BUILDERS={
 hub02:(scene,x,z,d)=>buildHub01(scene,x,z,d,{name:'Hub 02',seed:12302,key:2,mark:2,west:'the road west',pre:'hub02/',tag:'hub02'}),
 mines:(scene,x,z,d)=>buildHub01(scene,x,z,d,{name:'The Ancient Mines',seed:12303,key:3,mark:0,mines:true,west:'the road west',pre:'mines/',tag:'hub02'}),
};

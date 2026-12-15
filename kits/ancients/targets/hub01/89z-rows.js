// TARGET: hub01 — Hub 01, the arcology in the pit, intact and as it is now.
//
// A tower in an open pit 860 m across and 240 m deep, a collar of buildings on the rim, and six arms of works out
// into a valley: a conveyor gallery to a concentrator, pipes to a tank farm, a trench to a station of domes, the road
// to the tunnel portal, the hangars, and the mine with its dump and pond. Its own target because it brings its own
// ground: a valley between ridges, the pit, the trench, the dump and the pond, drawn by the builder on a datum 260 m
// up (src/8aq-hub01.js, THE DATUM), and the kit's flat ground plane is hidden (91z-views.js).
const TITLE='Hub 01 — the pit arcology';
const GROUND_C=0;
const DECAYS=[0,1];
// The works reach 1 730 m from the tower (the concentrator's silos); s = 2 600 leaves the two sites' ground tiles
// meeting at x = 0 on open valley floor, where both tiles take the same world-coordinate ridges and roll.
const ROWS={
 hub01:{z:0,s:2600,r:1500},
};
// The ground paint (90-scene.js) is not seen here: the plane is hidden. RUINS is still required by it.
const RUINS=[[-ROWS.hub01.s,0,ROWS.hub01.r*.5],[ROWS.hub01.s,0,ROWS.hub01.r*.5]];
const EXTRA_BUILDERS={hub01:buildHub01};

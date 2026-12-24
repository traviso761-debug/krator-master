// TARGET: guarded — the five guarded Ancient ruins of Greater Xanadu (openworld/xanadu-sphere/PLAN-GUARDED-RUINS.md, R3-R7).
//
// Small ruins, each with one main danger: the Gun Prow (a minefield and a sentry gun), the Sighing Stack (the fan and bad air),
// the Kennels (the Stalkers' charging depot), the Begging Bowl (a tear that opens while the Station passes) and Nowt (the
// Glaziers' skipped adit: light-beam traps). Each site is a core/delve record (core/delve/sites/30-delve-xanadu.js): the
// builders (8gr0-guarded-draw.js) register it in core/tags and draw from it. Ruins only: DECAYS [1].
const TITLE='The guarded ruins of Greater Xanadu';
const GROUND_C=700;
const DECAYS=[1];
// one row a site, 350 m apart; s 0 puts each site's origin on x = 0 (the record's +x is the way in)
const ROWS={
 gunprow:  {z:0,   s:0,r:160},
 sighstack:{z:350, s:0,r:60},
 kennels:  {z:700, s:0,r:120},
 bowl:     {z:1050,s:0,r:70},
 nowt:     {z:1400,s:0,r:90},
};
const RUINS=Object.values(ROWS).map(R=>[0,R.z,R.r*.6]);
const EXTRA_BUILDERS={gunprow:buildGrGunProw,sighstack:buildGrStack,kennels:buildGrKennels,bowl:buildGrBowl,nowt:buildGrNowt};

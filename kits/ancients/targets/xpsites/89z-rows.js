// TARGET: xpsites — two extraplanar sites of Greater Xanadu (openworld/xanadu-sphere/PLAN-EXTRAPLANAR-SITES.md, X4 and X5).
//
// The Tethered Storm (a solid in a lightning mast's crown, its storm standing on the summit; a tear on each strike) and the Long
// Minute (a tear in an Ancient clock house, held almost still by the History Monks' time-wheel, the Dawdler). Each is a core/delve
// record (core/delve/sites/31-delve-xanadu-xp.js); the guarded ruins' builder (targets/guarded/8gr0, read in place) draws it and
// 8gr1-xp-draw.js adds the mast, the storm, the drum and the Dawdler. Ruins only: DECAYS [1].
const TITLE='Two extraplanar sites of Greater Xanadu';
const GROUND_C=900;
const DECAYS=[1];
// one row a site, 700 m apart (the storm's cap is 420 m across); s 0 puts each site's origin on x = 0, the way in +x
const ROWS={
 tether:    {z:0,  s:0,r:110},
 longminute:{z:700,s:0,r:80},
};
const RUINS=Object.values(ROWS).map(R=>[0,R.z,R.r*.6]);
const EXTRA_BUILDERS={tether:buildXpTether,longminute:buildXpLongMinute};

// ================================================================= CORE — delve: the extraplanar sites' portal openers  [G data]
// openworld/xanadu-sphere/PLAN-EXTRAPLANAR-SITES.md step X1 (the owner, 2026-12-14: "work on extra 2 extraplanar sites"; the
// proposal's defaults agreed, among them question 1: extraplanar things may come through outside the Ancient's Valley at the
// Begging Bowl, the Long Minute and the Tethered Storm, each by its own opener, and nowhere else). Adds two openers to
// KDELVE.OPENERS beside 'station-pass', and the functions a host turns into a portal's state (kits/extraplanar's 'shut' |
// 'flicker' | 'open'). Load after 20-core-delve.js; the strike opener needs core/hazard/26-core-hazard-xp.js (KHAZ.strikeAt).
//
//   'wheel'   a tear held by a turning wheel (the Long Minute's Dawdler). KDELVE.wheelState(rate) -> 'wound' | 'slack' | 'stopped'
//             (rate: the wheel's turn, 1 full; .8 and 0 the bounds, as KHAZ.wheelK); KDELVE.wheelPortal(rate) -> 'shut' (wound),
//             'flicker' (slack: the tear breathes), 'open' (stopped)
//   'strike'  a tear opened by lightning (the Tethered Storm). KDELVE.strikePortal(sched, t, o) -> 'open' for o.open s (2) after a
//             strike, else 'shut'; sched is the strike hazard's tags.hazard.strike (KHAZ.strike), so the hazard and the portal keep
//             one clock
//   KDELVE.slack(seed, year) -> {from, to}   the wheel's slack season in days of the year (the dry months, when the leat runs
//             low): starts on day 330 to 349, lasts 34 to 46 days (it runs over the year's end), hashed on (seed, year)
//   KDELVE.inSlack(seed, year, day) -> bool
(function(root){
  'use strict';
  var D=root.KDELVE;if(!D)throw new Error('core/delve/21-core-delve-xp.js: load core/delve/20-core-delve.js first');
  var d=function(x,v){return x==null?v:x;};
  ['wheel','strike'].forEach(function(k){if(D.OPENERS.indexOf(k)<0)D.OPENERS.push(k);});
  D.wheelState=function(rate){rate=d(rate,1);return rate>=.8?'wound':rate<=0?'stopped':'slack';};
  D.wheelPortal=function(rate){var s=D.wheelState(rate);return s==='wound'?'shut':s==='slack'?'flicker':'open';};
  D.strikePortal=function(sched,t,o){o=o||{};var K=root.KHAZ;
    if(!K||!K.strikeAt)throw new Error('KDELVE.strikePortal: load core/hazard/26-core-hazard-xp.js first');
    return K.strikeAt(sched,t).since<=d(o.open,2)?'open':'shut';};
  var YEAR=365,SALT=21021;
  D.slack=function(seed,year){var R=root.KRAND,s=R.child(SALT,String(seed==null?'slack':seed));
    var from=330+Math.floor(R.unit(R.hash(s,year|0,1))*20),len=34+Math.floor(R.unit(R.hash(s,year|0,2))*13);
    return {from:from,to:(from+len)%YEAR,len:len};};
  D.inSlack=function(seed,year,day){var a=D.slack(seed,year),b=D.slack(seed,(year|0)-1);day=((day|0)%YEAR+YEAR)%YEAR;
    var inside=function(s){return s.from+s.len<=YEAR?day>=s.from&&day<s.from+s.len:day>=s.from||day<s.to;};
    return (day>=a.from&&inside(a))||(day<b.to&&b.from+b.len>YEAR&&inside(b));};
})(typeof globalThis!=='undefined'?globalThis:this);

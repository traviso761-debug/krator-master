// ================================================================= CORE — hazards of the extraplanar sites: held time, the strike  [G data]
// openworld/xanadu-sphere/PLAN-EXTRAPLANAR-SITES.md step X2 (the owner, 2026-12-14: "work on extra 2 extraplanar sites", the
// proposal's defaults agreed). Two openers the Begging Bowl does not use, as hazards on kinds core/tags already has (`time`, `trap`):
// no vocabulary is edited, so KHAZ.make checks each like any record. OPT-IN BY INCLUSION: a page that does not list this file is
// unchanged. Needs KHAZ (20-core-hazard.js) and KRAND loaded first.
//
//   KHAZ.heldTime(o)    a tear held almost still by a turning wheel (the Long Minute's Dawdler): a `time` field whose scale at the
//                       core is o.scale (1e-5) eased to 1 at its edge (r, 40 m) in log scale, as every time field is. Its k is the
//                       wheel's: stateFn 'KHAZ.wheel' reads KHAZ.wheels[o.wheel], the wheel's rate (1 its full turn): 'wound'
//                       (rate >= .8) k 1; 'slack' (0 < rate < .8) k .6..1 (the tear runs up to a thousandth); 'stopped' (rate <= 0)
//                       k 0: time runs as ours and the held things move. o: {wheel (required: the wheel's id), r, scale, danger}
//   KHAZ.fastTime(o)    the same wheel's other face: a room where time runs FAST (o.scale, 60), what the held hall loses. Same
//                       stateFn: stopped, the room runs as ours too. o: {wheel (required), shape (a box), scale}
//   KHAZ.setWheel(id, rate)  a host sets the wheel's rate (a sim tick, a quest, the leat cut); unset is 1 (wound)
//   KHAZ.wheelK(rate)   the k above, for a host that draws the held things' pose from it
//   KHAZ.strike(o)      lightning on a mast (the Tethered Storm): a `trap` whose state is the strike schedule below: 'warn' for
//                       o.warn s (3) before a strike (the tell: hair rising, the rails buzzing, St Elmo's fire), 'on' for o.on s (.4),
//                       else 'idle'. stateFn 'KHAZ.strike'. o: {r (8), h (60), period, jitter, mood, warn, on, seed, bring, danger}
//   KHAZ.strikeAt(s, t) the strike schedule, a pure function of (seed, t): {last, next, n, since, until, day}. The day (86,400 s)
//                       is cut into slots of P = period / mood s (period 65; mood, per day from KRAND, .8 to 1.3, or o.mood fixed);
//                       one strike in each slot at a hashed offset in [0, jitter x P) (jitter .38): 40 to 90 s apart at mood 1.
//                       No strike depends on how many came before it.
//   KHAZ.strikeBrings(s, day, n)  true when strike n of that day brings something through (bring, 1/50, hashed)
//
// Each preset returns a plain tags.hazard object; a page registers it on a core/tags record before it is drawn.
(function(root){
  'use strict';
  var K=root.KHAZ;if(!K)throw new Error('core/hazard/26-core-hazard-xp.js: load core/hazard/20-core-hazard.js first');
  var d=function(x,v){return x==null?v:x;};
  var DAY=86400,SALT=26026;
  var R=function(){var r=root.KRAND;if(!r)throw new Error('core/hazard/26-core-hazard-xp.js: core/rand (KRAND) is needed');return r;};
  var seedOf=function(s){if(s==null)return SALT;if(typeof s==='number')return s|0;return R().child(SALT,String(s));};

  /* ---- the wheel: held time */
  K.wheels=K.wheels||{};
  K.setWheel=function(id,rate){K.wheels[id]=typeof rate==='number'&&isFinite(rate)?rate:1;return K.wheels[id];};
  K.wheelK=function(rate){rate=d(rate,1);return rate>=.8?1:rate<=0?0:.6+.4*(rate/.8);};
  var wheelState=function(rate){return rate>=.8?'wound':rate<=0?'stopped':'slack';};
  K.STATES['KHAZ.wheel']=function(rec,h,t){var raw=rec&&rec.tags&&rec.tags.hazard,W=(raw&&raw.wheel)||h.wheel,rate=W&&K.wheels[W.id]!=null?K.wheels[W.id]:1;
    var k=K.wheelK(rate);return {state:wheelState(rate),k:k,on:k>0};};
  K.heldTime=function(o){o=o||{};if(!o.wheel)throw new Error('KHAZ.heldTime: o.wheel (the wheel\'s id) required');
    var s=d(o.scale,1e-5);if(!(s>0&&s<1))throw new Error('KHAZ.heldTime: scale must be in (0, 1), got '+s);
    var h=K.make({kind:'time',effect:'stasis',danger:d(o.danger,.6),dose:0,shape:{type:'sphere',r:d(o.r,40)},falloff:'smooth',time:{scale:s},
      stateFn:'KHAZ.wheel',tell:{colour:'#d8c890',fx:'motes',sound:'drone',sign:'dust that hangs in the air, a lamp flame standing like a leaf, the stream\'s voice dropping in pitch'}});
    h.wheel={id:o.wheel};return h;};
  K.fastTime=function(o){o=o||{};if(!o.wheel)throw new Error('KHAZ.fastTime: o.wheel (the wheel\'s id) required');
    var s=d(o.scale,60);if(!(s>1))throw new Error('KHAZ.fastTime: scale must be above 1, got '+s);
    var h=K.make({kind:'time',effect:'stasis',danger:d(o.danger,.4),dose:0,shape:o.shape||{type:'box',w:10,h:4,d:10},falloff:'none',time:{scale:s},
      stateFn:'KHAZ.wheel',tell:{colour:'#8a6a40',fx:'dust',sound:null,sign:'thick dust, iron rusted through, lamp oil gone to varnish'}});
    h.wheel={id:o.wheel};return h;};

  /* ---- the strike */
  var sched=function(s){s=s||{};return {seed:seedOf(s.seed),period:d(s.period,65),jitter:d(s.jitter,.38),mood:s.mood,bring:d(s.bring,1/50)};};
  var P=function(S,day){var m=S.mood!=null?S.mood:.8+.5*R().unit(R().hash(S.seed,day,5));return S.period/m;};
  var count=function(S,day){return Math.floor(DAY/P(S,day));};
  var at=function(S,day,n){var p=P(S,day);return day*DAY+n*p+R().unit(R().hash(S.seed,day,n))*S.jitter*p;};
  K.strikeAt=function(s,t){var S=sched(s),day=Math.floor(t/DAY),n=Math.floor((t-day*DAY)/P(S,day));
    var prev=function(dy,k){return k>=0?[dy,k]:[dy-1,count(S,dy-1)-1];},next=function(dy,k){return k<count(S,dy)?[dy,k]:[dy+1,0];};
    var cur=[day,Math.min(n,count(S,day)-1)],tc=at(S,cur[0],cur[1]),L,N;
    if(tc<=t){L=cur;N=next(day,cur[1]+1);}else{L=prev(day,cur[1]-1);N=cur;}
    var tl=at(S,L[0],L[1]),tn=at(S,N[0],N[1]);
    return {last:tl,next:tn,day:L[0],n:L[1],since:t-tl,until:tn-t};};
  K.strikeBrings=function(s,day,n){var S=sched(s);return R().unit(R().hash(S.seed,day,n,77))<S.bring;};
  K.STATES['KHAZ.strike']=function(rec,h,t){var raw=rec&&rec.tags&&rec.tags.hazard,st=(raw&&raw.strike)||h.strike||{},a=K.strikeAt(st,t||0);
    if(a.since<=d(st.on,.4))return {state:'on',k:1,on:true};
    if(a.until<=d(st.warn,3))return {state:'warn',k:0,on:false};
    return {state:'idle',k:0,on:false};};
  K.strike=function(o){o=o||{};
    var h=K.make({kind:'trap',danger:d(o.danger,.95),shape:{type:'cyl',r:d(o.r,8),h:d(o.h,60)},falloff:'none',
      effects:[{effect:'shock',dose:25},{effect:'paralysis',dose:3}],stateFn:'KHAZ.strike',
      tell:{colour:'#c8a8ff',fx:'stelmo',sound:'buzz',sign:'your hair rises, the rails buzz and St Elmo\'s fire runs along them before the strike'}});
    h.strike={seed:o.seed==null?null:o.seed,period:d(o.period,65),jitter:d(o.jitter,.38),mood:o.mood==null?null:o.mood,warn:d(o.warn,3),on:d(o.on,.4),bring:d(o.bring,1/50)};
    return h;};
})(typeof globalThis!=='undefined'?globalThis:this);

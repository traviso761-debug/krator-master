// ================================================================= CORE — simulation 6n: the people's names, from core/names  [G data]
// Opt-in: a page that loads core/names (KNAMES) and this fragment names its actors. Nothing is stored and nothing draws from
// SIM.rng: a name is KNAMES.person(culture, world, scope+id, {sex, rank, kin}), a pure function of the actor's stable id, so it is
// the same at the watched and the abstract level, on reload, in an export and in Godot (core/names/knames.gd), and naming one
// actor moves no other draw. A page without this fragment runs exactly as before.
//
//   SIM.names({world?, scope?, culture?, kin?})   the page's settings (call once; every field optional):
//        world    the world seed of the names (default 1: Krator; not SIM.seed, so a person keeps one name on every page)
//        scope    prefixed to every actor id ('isle:' -> 'isle:p12'), so two pages' p12 are two people
//        culture  the naming culture when nothing on the actor says one (a KNAMES record id or any culture id)
//        kin      false: no household kin (default true, see below)
//   SIM.nameCulture(a)  -> the KNAMES record id, from the first that maps (KNAMES.forCulture): the actor's `nameCulture`,
//        its `culture`, its role's `nameCulture`, its org's `culture`, its faction's `culture` (then the faction's parents),
//        its home's settlement's faction's culture, the page's `culture`. null: the actor goes unnamed.
//   SIM.sexOf(a)        -> 'f' | 'm' | null: the actor's `sex`, else the name's own draw (KNAMES draws it from the id), so a body
//        drawn by the crowd builder from SIM.sexOf and the name always agree. null for a people the record does not sex.
//   SIM.nameOf(a | id)  -> {name, typed, key, given, gloss, culture, sex, rank, pattern} or null. `typed` is what players see
//        (special letters as digraphs: the owner, 2026-11-30), `key` is for search. The rank is the actor's `nameRank`, else its
//        role's `nameRank` (noble, slave, priest, cadet...: the record's ranks, PROPOSAL-NAMES.md section 6), else common.
//   SIM.rename(a | id, delta)  an event's change, kept on the actor as a delta (a save keeps only these):
//        {set: 'Full Name'} replaces it; {byname: 'X', gloss?} adds a part at the end (a Kimr taken name, a Yonni deed-name);
//        {given: 'X'} replaces the given name; null clears every change. Several deltas apply in order. Returns the new name.
//   SIM.findByName(q)   -> the actors whose search key holds q's key (marks and case ignored: 'celhro' finds Čēłro).
//   SIM.exportNames()   -> [{id, culture, world, sid, opt, renamed}]: each actor's name inputs, for a port that draws with
//        knames.gd (KNames.person(culture, world, sid, opt)) and then applies `renamed`.
// HOUSEHOLD KIN (kin !== false): in a private home (`access: 'private'`), the first man and the first woman placed are the father
// and the mother of everyone placed after them, so a patronym (Hajlandsk -sn, Hykkousik -is, Zeijani son of) names the household's
// own father. They are the household's heads, not drawn kin: the sim has no ages, so this is the reading PROPOSAL-NAMES.md section 5
// gives (the first adults placed in a home are the parents of the ones placed after). Barracks, inns and quarters give no kin.
(function(root){
  'use strict';
  var SIM = root.SIM;
  var CFG = { world:1, scope:'', culture:null, kin:true };
  SIM.names = function(o){ o=o||{}; for(var k in o) if(o[k]!==undefined) CFG[k]=o[k]; return CFG; };
  function K(){ return root.KNAMES; }
  function rec(t, id){ return id!=null && SIM.R[t] ? SIM.R[t][id] : null; }
  function actor(a){ return typeof a==='string' ? rec('actor', a) : a; }
  function map(id){ var N=K(); return N && id!=null ? N.forCulture(id) : null; }
  SIM.nameCulture = function(a){
    a=actor(a); if(!a || !K()) return null;
    var c=map(a.nameCulture) || map(a.culture), R=rec('role', a.role); if(c) return c;
    if(R && (c=map(R.nameCulture))) return c;
    var O=rec('org', a.org); if(O && (c=map(O.culture))) return c;
    var F=rec('faction', a.faction), g=0;
    while(F && g++<8){ if((c=map(F.culture))) return c; F=rec('faction', F.parent); }
    var H=rec('place', a.home), S=H && H.settlement!=null ? rec('settlement', H.settlement) : null;
    F=S ? rec('faction', S.faction) : null; g=0;
    while(F && g++<8){ if((c=map(F.culture))) return c; F=rec('faction', F.parent); }
    return map(CFG.culture);
  };
  var homes=null, homesN=-1;   /* home -> its actors in the order placed; rebuilt when the actor count changes */
  function members(home){
    var A=SIM.all('actor'); if(!homes || homesN!==A.length){ homes={}; homesN=A.length;
      A.forEach(function(b){ if(b.home!=null && !b.transient) (homes[b.home]||(homes[b.home]=[])).push(b); });
      for(var h in homes) homes[h].sort(function(p,q){ return p.k-q.k; }); }
    return homes[home] || [];
  }
  function heads(home){
    var H=rec('place', home); if(!CFG.kin || !H || H.access!=='private') return null;
    var L=members(home), f=null, m=null;
    L.forEach(function(b){ var s=sexOf0(b); if(s==='m' && !f) f=b; else if(s==='f' && !m) m=b; });
    return { father:f, mother:m };
  }
  function sid(a){ return CFG.scope + a.id; }
  function rankOf(a){ var R=rec('role', a.role); return a.nameRank || (R && R.nameRank) || 'common'; }
  function sexOf0(a){
    if(a.sex) return a.sex; var c=SIM.nameCulture(a); if(!c) return null;
    return K().person(c, CFG.world, sid(a), { rank:rankOf(a) }).sex || null;
  }
  SIM.sexOf = function(a){ a=actor(a); return a ? sexOf0(a) : null; };
  function inputs(a){
    var c=SIM.nameCulture(a); if(!c) return null;
    var opt={ rank:rankOf(a) }; if(a.sex) opt.sex=a.sex;   /* unset: the name draws its own sex, the one SIM.sexOf reads */
    var hd=heads(a.home);
    if(hd){ var kin={};
      ['father','mother'].forEach(function(w){ var b=hd[w]; if(!b || b===a || b.k>a.k) return;
        var n=named(b); if(n) kin[w]={ given:n.given, name:n.name }; });
      if(kin.father || kin.mother) opt.kin=kin; }
    return { culture:c, opt:opt };
  }
  function apply(p, D, R){
    function ty(w){ return K().typed(w, R); }
    (D||[]).forEach(function(d){
      if(d.set){ p.name=d.set; p.typed=ty(d.set); p.gloss=d.gloss||'renamed'; }
      if(d.given){ var tg=ty(p.given); p.name=p.name.replace(p.given, d.given); p.typed=p.typed.replace(tg, ty(d.given)); p.given=d.given; }
      if(d.byname){ p.name+=' '+d.byname; p.typed+=' '+ty(d.byname); p.gloss+=' + '+(d.gloss||'byname'); }
    });
    return p;
  }
  function named(a){
    var I=inputs(a); if(!I) return null;
    var p=K().person(I.culture, CFG.world, sid(a), I.opt); if(!p) return null; p.culture=I.culture;
    if(a.renamed && a.renamed.length){ p=apply(p, a.renamed, K().CULTURES[I.culture]); p.key=K().key(p.typed); }
    return p;
  }
  SIM.nameOf = function(a){ a=actor(a); return a && K() ? named(a) : null; };
  SIM.rename = function(a, d){
    a=actor(a); if(!a) return null;
    if(d==null) delete a.renamed; else (a.renamed||(a.renamed=[])).push(d);
    return SIM.nameOf(a);
  };
  SIM.findByName = function(q){
    if(!K()) return []; var k=K().key(String(q||'')); if(!k) return [];
    return SIM.all('actor').filter(function(a){ var p=named(a); return p && p.key.indexOf(k)>=0; });
  };
  SIM.exportNames = function(){
    return SIM.all('actor').filter(function(a){ return !a.transient; }).map(function(a){
      var I=inputs(a); return { id:a.id, culture:I ? I.culture : null, world:CFG.world, sid:sid(a), opt:I ? I.opt : null, renamed:a.renamed || null };
    });
  };
})(typeof window!=='undefined'?window:globalThis);

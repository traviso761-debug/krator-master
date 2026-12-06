// prefix: ds
/* ================================================================= DASRI: modular probe audits for verify.py (99-host-tzm, --modular)
   [web]. Sorts after 99-host-tz-ds.js and before 99-tail.html. Extends window._api.registerAudit and cliffAudit to audit all
   placed ds_mod_* houses across both registers and all 6 variant seeds in cliff:true mode, plus window._api.modAudit(). */
(function(){
 const A=window._api;
 if(!A||typeof DSMOD==='undefined')return;

 const prevRegAudit=A.registerAudit;
 A.registerAudit=function(){
  const base=prevRegAudit?prevRegAudit.call(A):{ok:true,urban:0,village:0,shibam:0,bad:[]};
  const bad=base.bad.slice();
  const modTop=REG.filter(r=>!r.parent&&/^ds_mod_/.test(r.key));
  let modUrb=0,modVil=0,modShibam=0;
  for(const r of modTop){
   const bh=r.bbox.mx[1]-r.bbox.mn[1];
   const reg=r.ds&&r.ds.register;
   if(reg==='urban'){
    modUrb++;
    if(r.ds.shibam)modShibam++;
    if(bh<11.5)bad.push(r.key+'#'+r.v+' urban modular too low '+bh.toFixed(2));
    if(r.ds.jussBands<1)bad.push(r.key+'#'+r.v+' urban modular missing juss relief bands');
    if(r.ds.qamariya<1)bad.push(r.key+'#'+r.v+' urban modular missing qamariya fanlights');
   }else if(reg==='village'){
    modVil++;
    if(bh>12.95)bad.push(r.key+'#'+r.v+' village modular exceeds height cap '+bh.toFixed(2));
    if(r.ds.qamariya>0)bad.push(r.key+'#'+r.v+' village modular has urban qamariya ('+r.ds.qamariya+')');
   }else{
    bad.push(r.key+'#'+r.v+' missing ds.register');
   }
  }
  return{
   ok:base.ok&&!bad.length&&modUrb>=12&&modVil>=8,
   urban:base.urban+modUrb,
   village:base.village+modVil,
   shibam:base.shibam+modShibam,
   bad
  };
 };

 const prevCliffAudit=A.cliffAudit;
 A.cliffAudit=function(){
  const base=prevCliffAudit?prevCliffAudit.call(A):{ok:true,jabalCliff:0,vilCliff:0,protosTested:0,overlaps:[],negFailed:true,bad:[]};
  const bad=base.bad.slice();
  const modKeys=Object.keys(DSMOD.MOD_BOX);
  const extraRecs=[];
  for(const k of modKeys){
   for(let v=1;v<=5;v++){
    const p=DASRI.proto(k,{cliff:true,lo:-5.0,v});
    extraRecs.push(...p.recs);
    p.forEach(m=>{if(m.geometry)m.geometry.dispose();});
   }
  }
  const extraChk=DASRI.check.cliff(extraRecs);
  const boxChk=DASRI.check.box(extraRecs,1.1);
  if(!extraChk.ok)bad.push(...extraChk.bad);
  if(!boxChk.ok)bad.push(...boxChk.bad);
  return{
   ok:base.ok&&extraChk.ok&&boxChk.ok&&!bad.length,
   jabalCliff:base.jabalCliff,
   vilCliff:base.vilCliff,
   protosTested:base.protosTested+extraRecs.length,
   overlaps:base.overlaps,
   negFailed:base.negFailed,
   bad
  };
 };

 A.modAudit=function(){
  const modTop=REG.filter(r=>!r.parent&&r.dsmod);
  const bad=[];
  let urbanMod=0,villageMod=0,graftsPlaced=0;
  const framesSeen=new Set(),tradsSeen=new Set();
  for(const r of modTop){
   const H=r.dsmod;
   const v=DSMOD.validate(H);
   if(v.length)bad.push(H.id+': '+v.join('; '));
   if(H.register==='urban')urbanMod++;else villageMod++;
   framesSeen.add(H.frame.kind);
   tradsSeen.add(H.slots.wall_tradition);
   graftsPlaced+=Object.keys(H.grafts||{}).length;
  }
  const S=window._dsSheet||{};
  const cliffMod=(S.modCliff&&S.modCliff.recs)?S.modCliff.recs.length:0;
  const seedsMap=typeof KMODHOUSE!=='undefined'?Object.keys(KMODHOUSE.seeds()).length:0;
  if(modTop.length<24)bad.push('expected >= 24 standalone DSMOD sites, got '+modTop.length);
  if(cliffMod<7)bad.push('expected >= 7 cliff-locked DSMOD sites, got '+cliffMod);
  if(graftsPlaced<1)bad.push('expected >= 1 caravan detailMix graft on showcase row');
  if(seedsMap<24)bad.push('KMODHOUSE.seeds() missing modular site entries ('+seedsMap+')');
  return{
   ok:!bad.length,
   count:modTop.length,
   urbanMod,
   villageMod,
   cliffMod,
   graftsPlaced,
   framesSeen:Array.from(framesSeen).sort(),
   tradsSeen:Array.from(tradsSeen).sort(),
   bad
  };
 };
})();

#!/usr/bin/env node
/* Ring Sea Pirate Settlements modular-house record test (kits/ringsea-pirates) on tools/ktest.js.
   Verifies 30,000 seeds across poor, middle, rich, motif biases ('marr', 'hykkousoi', 'islander'), and Noah's Regret beach mix:
     - every canon rule holds across all 30,000 houses (0 validation errors);
     - style.salvage stays strictly in [0, 1], defaulting to 0.68 and clamping out-of-range inputs;
     - poor covers upturned_skiff_hovel, outrigger_pile_shack, barnacle_shell_lean_to, barrel_tarp_berth;
     - middle covers sawn_stern_shophouse, marr_arcade_bodega, hyk_rib_conch_house, lanong_prow_longhouse;
     - rich covers catamaran_prow_hall, galleon_poop_manor, tri_fleet_syndicate_villa, boiling_bay_wrecker_keep;
     - motif bias ('marr', 'hykkousoi', 'islander') shifts frame & part selection cleanly;
     - lockedSlots ['frame', 'F.roof', 'portal', 'wall'] and PRESET_POLICIES.noahs_regret_beach grafts behave order-free;
     - determinism, one-slot edit isolation, and T.neg negative controls. */
'use strict';
const path=require('path');
const T=require('../../../tools/ktest.js')(__filename);
const ROOT=path.join(__dirname,'..','..','..');

require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
require(path.join(ROOT,'core','modhouse','20-modhouse-donors.js'));
const PIRMOD=require(path.join(__dirname,'..','src','88p-pr-mod-record.js'));

const PER_GROUP=Math.max(1000,Math.floor((+process.argv[2]||30000)/4));
const beachMix=KMODHOUSE.PRESET_POLICIES.noahs_regret_beach.detailMix;

/* 1-3. Pure Ring Sea Pirate wealth tiers: poor, middle, rich (3 x 7,500 = 22,500 seeds) */
for(const wealth of ['poor','middle','rich']){
 const broken=[],sigs=new Set(),frames={};
 let badSalv=0,badPoorLit=0,graftLeaks=0,multiSt=0;
 for(let i=0;i<PER_GROUP;i++){
  const seed=(910007*i+wealth.charCodeAt(0)*47+19)>>>0;
  const salvOpt=(i%7===0)?undefined:(i%7===1?0:(i%7===2?1:(i%7===3?0.85:undefined)));
  const motif=PIRMOD.MOTIFS[i%4];
  const H=PIRMOD.house({wealth,salvage:salvOpt,motif,seed,id:`pr-${wealth}-${i}`});
  const v=PIRMOD.validate(H);
  if(v.length&&broken.length<5)broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
  if(i<1000)sigs.add(PIRMOD.signature(H));
  frames[H.frame.kind]=(frames[H.frame.kind]||0)+1;
  if(H.frame.storeys>1)multiSt++;
  if(Object.keys(H.grafts||{}).length>0)graftLeaks++;
  if(!(H.style.salvage>=0&&H.style.salvage<=1))badSalv++;
  if(salvOpt===undefined&&Math.abs(H.style.salvage-0.68)>1e-6)badSalv++;
  if(salvOpt===0&&H.style.salvage!==0)badSalv++;
  if(salvOpt===1&&H.style.salvage!==1)badSalv++;
  if(wealth==='poor'&&H.style.lit)badPoorLit++;
 }
 console.log(`  pirates/${wealth}: ${sigs.size}/1000 distinct; frames=${JSON.stringify(frames)}; multiSt=${multiSt}`);
 T.ok(`pirates/${wealth}: all ${PER_GROUP} houses pass PIRMOD.validate`,broken.length===0,broken.join(' | '));
 T.ok(`pirates/${wealth}: high procedural variety`,sigs.size>=220,`${sigs.size}/1000`);
 T.ok(`pirates/${wealth}: salvage dial defaults to 0.68 and honors 0..1 bounds`,badSalv===0,badSalv);
 T.ok(`pirates/${wealth}: zero unrequested grafts when detailMix is off`,graftLeaks===0,graftLeaks);
 T.ok(`pirates/${wealth}: poor shanties stay unlit`,badPoorLit===0,badPoorLit);

 if(wealth==='poor'){
  T.ok('poor: covers upturned_skiff_hovel, outrigger_pile_shack, barnacle_shell_lean_to, and barrel_tarp_berth',
   frames.upturned_skiff_hovel>800&&frames.outrigger_pile_shack>800&&frames.barnacle_shell_lean_to>800&&frames.barrel_tarp_berth>800,
   JSON.stringify(frames));
 }
 if(wealth==='middle'){
  T.ok('middle: covers sawn_stern_shophouse, marr_arcade_bodega, hyk_rib_conch_house, and lanong_prow_longhouse',
   frames.sawn_stern_shophouse>800&&frames.marr_arcade_bodega>800&&frames.hyk_rib_conch_house>800&&frames.lanong_prow_longhouse>800&&multiSt>2000,
   JSON.stringify(frames));
 }
 if(wealth==='rich'){
  T.ok('rich: covers catamaran_prow_hall, galleon_poop_manor, tri_fleet_syndicate_villa, and boiling_bay_wrecker_keep',
   frames.catamaran_prow_hall>800&&frames.galleon_poop_manor>800&&frames.tri_fleet_syndicate_villa>800&&frames.boiling_bay_wrecker_keep>800&&multiSt>3000,
   JSON.stringify(frames));
 }
}

/* 4. Cultural motif bias & Noah's Regret beach tri-cultural detailMix (7,500 seeds) */
{
 const broken=[],donorHits={marr:0,hykkousoi:0,islanders:0};
 let orderClean=0,marrFav=0,hykFav=0,islFav=0;
 for(let i=0;i<PER_GROUP;i++){
  const wealth=PIRMOD.WEALTHS[i%3];
  const seed=(790021*i+61)>>>0;
  const H=PIRMOD.house({wealth,motif:'balanced',seed,id:`pr-beach-${i}`,detailMix:beachMix});
  const v=PIRMOD.validate(H);
  if(v.length&&broken.length<5)broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
  for(const gk of Object.keys(H.grafts||{})){
   const dk=H.grafts[gk].split(':')[0];
   donorHits[dk]=(donorHits[dk]||0)+1;
  }
  if(i<500){
   const Hpure=PIRMOD.house({wealth,motif:'balanced',seed,id:`pr-beach-${i}`});
   if(JSON.stringify(H.frame)===JSON.stringify(Hpure.frame)&&JSON.stringify(H.slots)===JSON.stringify(Hpure.slots)){
    orderClean++;
   }
   if(PIRMOD.house({wealth:'middle',motif:'marr',seed}).frame.kind==='marr_arcade_bodega')marrFav++;
   if(PIRMOD.house({wealth:'middle',motif:'hykkousoi',seed}).frame.kind==='hyk_rib_conch_house')hykFav++;
   if(PIRMOD.house({wealth:'middle',motif:'islander',seed}).frame.kind==='lanong_prow_longhouse')islFav++;
  }
 }
 let hfValid=0,hfFav=0;
 for(let i=0;i<300;i++){
  const wth=PIRMOD.WEALTHS[i%3],seed=(510011*i+37)>>>0;
  const Hhf=PIRMOD.house({wealth:wth,motif:'hookfleet',seed,id:`pr-hf-${i}`});
  if(PIRMOD.validate(Hhf).length===0&&Hhf.interior.set==='hookfleet')hfValid++;
  if(PIRMOD.house({wealth:'middle',motif:'hookfleet',seed}).frame.kind==='sawn_stern_shophouse')hfFav++;
 }
 console.log(`  noahs_regret_beach: donors=${JSON.stringify(donorHits)}; motifBias(marr=${marrFav}, hyk=${hykFav}, isl=${islFav}, hf=${hfFav}/300)`);
 T.ok(`noahs_regret_beach: all ${PER_GROUP} houses pass PIRMOD.validate`,broken.length===0,broken.join(' | '));
 T.ok('noahs_regret_beach detailMix grafts Marr, Hykkousoi, and Islander donors order-free',
  donorHits.marr>300&&donorHits.hykkousoi>300&&donorHits.islanders>300&&orderClean===500,
  `order=${orderClean}/500, donors=${JSON.stringify(donorHits)}`);
 T.ok('o.motif bias strongly favors Marr, Hykkousoi, Islander, and opt-in Hookfleet frames',
  marrFav>200&&hykFav>200&&islFav>200&&hfValid===300&&hfFav>120,
  `marr=${marrFav}, hyk=${hykFav}, isl=${islFav}, hfValid=${hfValid}/300, hfFav=${hfFav}/300`);
}

/* 5. Out-of-range salvage clamping, locked slots, determinism & one-slot edit isolation */
const Hlo=PIRMOD.house({wealth:'poor',salvage:-3.0,seed:101});
const Hhi=PIRMOD.house({wealth:'rich',salvage:5.0,seed:101});
T.ok('out-of-range o.salvage inputs clamp cleanly to [0, 1]',Hlo.style.salvage===0&&Hhi.style.salvage===1,
 `${Hlo.style.salvage}, ${Hhi.style.salvage}`);

T.ok('PIRMOD locks frame, F.roof, portal, and wall',
 ['frame','F.roof','portal','wall'].every(s=>PIRMOD.LOCKED.indexOf(s)>=0),
 JSON.stringify(PIRMOD.LOCKED));

const H1=PIRMOD.house({wealth:'rich',seed:38321}),H2=PIRMOD.house({wealth:'rich',seed:38321});
T.ok('deterministic in (wealth, motif, salvage, seed)',JSON.stringify(H1)===JSON.stringify(H2));

const Hed=PIRMOD.edit(H1,{slot:'crest',part:'hooked_sun_jack'});
const changed=Object.keys(Hed.slots).filter(k=>Hed.slots[k]!==H1.slots[k]);
T.ok('one-slot edit changes only that slot and preserves original',
 changed.length<=1&&Hed.slots.crest==='hooked_sun_jack'&&JSON.stringify(H1)===JSON.stringify(H2),
 changed.join(','));

/* 6. T.neg negative controls */
const badSalvRec=JSON.parse(JSON.stringify(H1));
badSalvRec.style.salvage=1.55;
T.neg('corrupted style.salvage > 1.0 fails salvage-and-motif-bounds',
 h=>PIRMOD.validate(h).length===0,badSalvRec,H1);

const Hpoor=PIRMOD.house({wealth:'poor',seed:412});
const badPoorLit=JSON.parse(JSON.stringify(Hpoor));
badPoorLit.style.lit=true;
T.neg('poor shanty with architectural lamp glow (lit: true) is rejected',
 h=>PIRMOD.validate(h).length===0,badPoorLit,Hpoor);

const badRichRoofOnPoor=PIRMOD.edit(Hpoor,{slot:'F.roof',part:'catamaran_twin_hull_roof'});
T.neg('rich catamaran twin-hull roof on poor shanty is rejected',
 h=>PIRMOD.validate(h).length===0,badRichRoofOnPoor,Hpoor);

const badLowPlinth=JSON.parse(JSON.stringify(Hpoor));
badLowPlinth.frame.plinth=0.12;
T.neg('storm-surge unsafe 0.12 m plinth fails tidal-flood-clearance',
 h=>PIRMOD.validate(h).length===0,badLowPlinth,Hpoor);

const goodGraft=PIRMOD.edit(H1,{graft:'G.yard',part:'hykkousoi:pearl_sconce_amphorae'});
const badLockedRoof=PIRMOD.edit(H1,{graft:'F.roof',part:'islanders:gonjong_moon_horn'});
const badLockedPortal=PIRMOD.edit(H1,{graft:'portal',part:'marr:cantera_stoop'});
const badDesertDonor=PIRMOD.edit(H1,{graft:'G.yard',part:'dasri:halite_and_water_jars'});
T.neg('grafting locked slot F.roof is rejected',h=>PIRMOD.validate(h).length===0,badLockedRoof,goodGraft);
T.neg('grafting locked slot portal is rejected',h=>PIRMOD.validate(h).length===0,badLockedPortal,goodGraft);
T.neg('grafting inland desert dasri donor onto Ring Sea Pirate dwelling is rejected',h=>PIRMOD.validate(h).length===0,badDesertDonor,goodGraft);

T.done();

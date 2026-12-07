#!/usr/bin/env node
/* Shumari modular-house record test (PLAN-MODULAR-HOUSES.md) on tools/ktest.js.
   Verifies 30,000 seeds across cadet (-ko), hearth (-ra), sword (-su), and assimilated lowland doriyan / south_dalab:
     - every canon rule holds across all 30,000 houses (0 validation errors);
     - every sword house is strictly Giant-cleared (giant: true, doorH >= 4.4 m, vaultH >= 5.2 m, compound stair >= 2.4 m, pishtaq);
     - cadet includes both human cells/cots and Giant-cleared gedu_cadet_hall;
     - highland spiral domes wind right-handed (+1) while doriyan / south_dalab spiral domes wind mirror-handed (-1);
     - doriyan / south_dalab replaces snow parapets and slit lancets with overhanging tile eaves and wider arcaded loggias;
     - lockedSlots ['frame', 'caste', 'F.roof', 'dome', 'portal'] and Dalab grafts (G.light, G.yard) behave order-free;
     - determinism, one-slot edit isolation, and T.neg negative controls. */
'use strict';
const path=require('path');
const T=require('../../../tools/ktest.js')(__filename);
const ROOT=path.join(__dirname,'..','..','..');
require(path.join(ROOT,'core','rand','08-core-rand.js'));
global.KRAND=globalThis.KRAND;
global.KMODHOUSE=require(path.join(ROOT,'core','modhouse','10-core-modhouse.js'));
require(path.join(ROOT,'core','modhouse','20-modhouse-donors.js'));
const SMMOD=require(path.join(__dirname,'..','extra','88p-sm-mod-record.js'));

const PER_GROUP=Math.max(1000,Math.floor((+process.argv[2]||30000)/4));
const borderMix=KMODHOUSE.PRESET_POLICIES.south_dalab_border.detailMix;

/* 1-3. Highland castes: cadet, hearth, sword (3 x 7,500 = 22,500 seeds) */
for(const caste of ['cadet','hearth','sword']){
 const broken=[],sigs=new Set(),frames={};
 let giantN=0,badSword=0,badHighHand=0,graftLeaks=0,multiSt=0;
 for(let i=0;i<PER_GROUP;i++){
  const seed=(910003*i+caste.charCodeAt(0)*37+19)>>>0;
  const H=SMMOD.house({caste,place:'highland',seed,id:`sm-${caste}-${i}`});
  const v=SMMOD.validate(H);
  if(v.length&&broken.length<5)broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
  if(i<1000)sigs.add(SMMOD.signature(H));
  frames[H.frame.kind]=(frames[H.frame.kind]||0)+1;
  if(H.frame.giant)giantN++;
  if(H.frame.storeys>1)multiSt++;
  if(Object.keys(H.grafts||{}).length>0)graftLeaks++;
  if(caste==='sword'){
   if(!H.frame.giant||!(H.frame.doorH>=4.4)||!(H.frame.vaultH>=5.2)||!H.frame.stair.compound||!(H.frame.stair.w>=2.4)){
    badSword++;
   }
  }
  for(const d of H.frame.domes){
   if(d.style==='spiral'&&d.hand!==1)badHighHand++;
  }
 }
 console.log(`  highland/${caste}: ${sigs.size}/1000 distinct; frames=${JSON.stringify(frames)}; giant=${giantN}; multiSt=${multiSt}`);
 T.ok(`highland/${caste}: all ${PER_GROUP} houses pass SMMOD.validate`,broken.length===0,broken.join(' | '));
 T.ok(`highland/${caste}: high procedural variety`,sigs.size>=220,`${sigs.size}/1000`);
 T.ok(`highland/${caste}: zero unrequested grafts when detailMix is off`,graftLeaks===0,graftLeaks);
 T.ok(`highland/${caste}: every highland spiral dome is right-handed (+1)`,badHighHand===0,badHighHand);
 if(caste==='cadet'){
  T.ok('cadet: covers basalt_cell, ishigaki_split, and Giant-cleared gedu_cadet_hall',
   frames.basalt_cell>500&&frames.ishigaki_split>500&&frames.gedu_cadet_hall>500&&giantN===frames.gedu_cadet_hall,
   JSON.stringify(frames));
 }
 if(caste==='hearth'){
  T.ok('hearth: covers hearth_townhouse, gorge_cantilever, artisan_ell_court, and sabil_corner_house across 2-3 storeys',
   frames.hearth_townhouse>500&&frames.gorge_cantilever>500&&frames.artisan_ell_court>500&&frames.sabil_corner_house>500&&multiSt===PER_GROUP,
   JSON.stringify(frames));
 }
 if(caste==='sword'){
  T.ok('sword: ALL 7,500 houses enforce Giant clearance (doorH >= 4.4, vaultH >= 5.2, compound stair >= 2.4) across all 4 frames',
   badSword===0&&giantN===PER_GROUP&&frames.domed_qa_a_villa>500&&frames.twin_qubba_compound>500&&frames.mamluk_bayt_court>500&&frames.kars_tower_house>500,
   `badSword=${badSword}, frames=${JSON.stringify(frames)}`);
 }
}

/* 4. Regional Doriyan & South-Dalab lowland / border mode (7,500 seeds) */
{
 const broken=[],graftCounts={'dalab:biolum_coldlamp':0,'dalab:hedgerow_planter':0};
 let mirrorSpiral=0,badLowHand=0,badEaves=0,orderClean=0;
 for(let i=0;i<PER_GROUP;i++){
  const caste=SMMOD.CASTES[i%3];
  const place=i%2===0?'south_dalab':'doriyan';
  const seed=(730007*i+41)>>>0;
  const H=SMMOD.house({caste,place,seed,id:`sm-low-${i}`,detailMix:borderMix});
  const v=SMMOD.validate(H);
  if(v.length&&broken.length<5)broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
  if(H.slots['F.roof']!=='doriyan_tile_eave')badEaves++;
  for(const d of H.frame.domes){
   if(d.style==='spiral'){
    if(d.hand===-1)mirrorSpiral++;
    else badLowHand++;
   }
  }
  for(const gk of Object.keys(H.grafts||{})){
   const pid=H.grafts[gk];
   graftCounts[pid]=(graftCounts[pid]||0)+1;
  }
  if(i<500){
   const Hpure=SMMOD.house({caste,place,seed,id:`sm-low-${i}`});
   if(JSON.stringify(H.frame)===JSON.stringify(Hpure.frame)&&JSON.stringify(H.slots)===JSON.stringify(Hpure.slots)){
    orderClean++;
   }
  }
 }
 console.log(`  doriyan/south_dalab: mirrorSpiral=${mirrorSpiral}; grafts=${JSON.stringify(graftCounts)}`);
 T.ok(`doriyan/south_dalab: all ${PER_GROUP} houses pass SMMOD.validate`,broken.length===0,broken.join(' | '));
 T.ok('doriyan/south_dalab: every house uses overhanging timber-and-tile eaves and mirror (-1) spiral qubbas',
  badEaves===0&&badLowHand===0&&mirrorSpiral>1500,`badEaves=${badEaves}, badHand=${badLowHand}, mirror=${mirrorSpiral}`);
 T.ok('south_dalab_border detailMix grafts both dalab:biolum_coldlamp and dalab:hedgerow_planter without moving host frame/slots',
  graftCounts['dalab:biolum_coldlamp']>400&&graftCounts['dalab:hedgerow_planter']>400&&orderClean===500,
  `order=${orderClean}/500, grafts=${JSON.stringify(graftCounts)}`);
}

/* 5. Locked slots & determinism / edit isolation */
T.ok('SMMOD locks frame, caste, F.roof, dome, and portal',
 ['frame','caste','F.roof','dome','portal'].every(s=>SMMOD.LOCKED.indexOf(s)>=0),
 JSON.stringify(SMMOD.LOCKED));

const H1=SMMOD.house({caste:'sword',seed:44821}),H2=SMMOD.house({caste:'sword',seed:44821});
T.ok('deterministic in (caste, place, seed)',JSON.stringify(H1)===JSON.stringify(H2));
const Hed=SMMOD.edit(H1,{slot:'socket',part:'bronze_shield_pair'});
const changed=Object.keys(Hed.slots).filter(k=>Hed.slots[k]!==H1.slots[k]);
T.ok('one-slot edit changes only that slot and preserves original',
 changed.length<=1&&Hed.slots.socket==='bronze_shield_pair'&&JSON.stringify(H1)===JSON.stringify(H2),
 changed.join(','));

/* 6. T.neg negative controls */
const badSwordDoor=JSON.parse(JSON.stringify(H1));
badSwordDoor.frame.doorH=2.25;
T.neg('sword house with human 2.25 m door fails sword caste is Giant-cleared',
 h=>SMMOD.validate(h).length===0,
 badSwordDoor,H1);

const badSwordVault=JSON.parse(JSON.stringify(H1));
badSwordVault.frame.vaultH=3.6;
T.neg('sword house with low 3.6 m vault fails sword caste is Giant-cleared',
 h=>SMMOD.validate(h).length===0,
 badSwordVault,H1);

const HhighSpiral=SMMOD.house({caste:'sword',frame:'twin_qubba_compound',place:'highland',seed:12});
const badMirrorInHighland=SMMOD.edit(HhighSpiral,{slot:'dome',part:'twin_qubba_spiral_neg'});
T.neg('mirror-handed (-1) Doriyan dome on highland Shumar house is rejected',
 h=>SMMOD.validate(h).length===0,
 badMirrorInHighland,HhighSpiral);

const HlowSpiral=SMMOD.house({caste:'sword',frame:'twin_qubba_compound',place:'doriyan',seed:12});
const badRightInDoriyan=SMMOD.edit(HlowSpiral,{slot:'dome',part:'twin_qubba_spiral_pos'});
T.neg('right-handed (+1) spiral dome on Doriyan mourning house is rejected',
 h=>SMMOD.validate(h).length===0,
 badRightInDoriyan,HlowSpiral);

const badSnowRoofInDoriyan=SMMOD.edit(HlowSpiral,{slot:'F.roof',part:'blade_shurafat'});
T.neg('highland snow-retention parapet on lowland Doriyan house is rejected',
 h=>SMMOD.validate(h).length===0,
 badSnowRoofInDoriyan,HlowSpiral);

const goodGraft=SMMOD.edit(HlowSpiral,{graft:'G.light',part:'dalab:biolum_coldlamp'});
const badLockedGraft=SMMOD.edit(HlowSpiral,{graft:'F.roof',part:'dalab:biolum_coldlamp'});
const badLockedDome=SMMOD.edit(HlowSpiral,{graft:'dome',part:'dalab:biolum_coldlamp'});
const badForeignDonor=SMMOD.edit(HlowSpiral,{graft:'G.light',part:'pylon:cage_bulkhead'});
T.neg('grafting locked slot F.roof is rejected',h=>SMMOD.validate(h).length===0,badLockedGraft,goodGraft);
T.neg('grafting locked slot dome is rejected',h=>SMMOD.validate(h).length===0,badLockedDome,goodGraft);
T.neg('grafting non-Dalab futuristic donor pylon:cage_bulkhead onto Shumari is rejected',
 h=>SMMOD.validate(h).length===0,badForeignDonor,goodGraft);

T.done();

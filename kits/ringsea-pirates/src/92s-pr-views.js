// ================================================================= RING SEA PIRATES SHEET VIEWS
// [G data]: pure camera coordinate lookup; no three.js, no DOM, no || numeric defaults, zero apostrophes/colons in view names.
(function prConfigureViews(){
 const by=(key,v)=>REG.find(r=>r.key===key&&(v==null||r.v===v));
 const byFrame=(key,fk)=>REG.find(r=>r.key===key&&r.xmod&&r.xmod.frame&&r.xmod.frame.kind===fk);
 const pSkiff=byFrame('pir-mod-poor','upturned_skiff_hovel')||by('pir-mod-poor',4);
 const pPile=byFrame('pir-mod-poor','outrigger_pile_shack')||by('pir-mod-poor',2);
 const m0=by('pir-mod-middle',0),m1=by('pir-mod-middle',1);
 const rCat=byFrame('pir-mod-rich','catamaran_prow_hall')||by('pir-mod-rich',3);
 const rPoop=byFrame('pir-mod-rich','galleon_poop_manor')||by('pir-mod-rich',0);
 const sMarr=by('pir-mod-marr',0),sHyk=by('pir-mod-hykkousoi',0),sIsl=by('pir-mod-islander',0);
 const mix1=by('pir-mod-cove-mix',1),mix2=by('pir-mod-cove-mix',2);
 const tav=by('pir-grog-tavern',0),slip=by('pir-careening-slip',0);
 const vault=by('pir-smuggler-vault',0),beacon=by('pir-wrecker-beacon',0);

 const midZ=ROWS.length?(ROWS[0].z+ROWS[ROWS.length-1].z)*.5:-75;
 const z0=ROWS.length?ROWS[0].z:0;
 VIEWS['Overview']=[-118,84,z0+92,0,4,midZ];
 VIEWS['Opening']=[24,13.5,z0+34,-3,4.5,z0-4];

 if(pSkiff){
  VIEWS['Upturned skiff hovels and outrigger pile shacks']=[
   pSkiff.x+6.5,5.2,pSkiff.z+18.5,
   pSkiff.x-4.5,3.0,pSkiff.z-.4
  ];
 }
 if(m0&&m1){
  const mx=(m0.x+m1.x)*.5;
  VIEWS['Sawn stern-castles and corsair shophouses']=[
   mx+8.2,7.0,m1.z+23.0,
   mx,4.2,m1.z-.6
  ];
 }
 if(rCat){
  VIEWS['Catamaran prow halls and galleon-poop manors']=[
   rCat.x+10.5,9.2,rCat.z+27.5,
   rCat.x-4.5,5.8,rCat.z-.9
  ];
 }
 if(sMarr&&sHyk&&sIsl){
  VIEWS['Marr arcade, Hykkousoi shell and Islander gonjong strands']=[
   sHyk.x+11.5,8.2,sHyk.z+26.5,
   sHyk.x+2.0,4.4,sHyk.z-.6
  ];
 }
 if(mix1&&mix2){
  const mx=(mix1.x+mix2.x)*.5;
  VIEWS['Noahs Regret beach syndicate mix']=[
   mx+10.2,9.2,mix2.z+28.0,
   mx,5.6,mix2.z-.8
  ];
 }
 if(tav&&slip){
  const mx=(tav.x+slip.x)*.5;
  VIEWS['Careened hulk grog-tavern and careening slipway']=[
   mx+11.5,8.8,slip.z+27.5,
   mx,4.8,slip.z-.8
  ];
 }
 if(vault&&beacon){
  const mx=(vault.x+beacon.x)*.5;
  VIEWS['Smuggler prize vault and Boiling Bay sulfur beacon']=[
   mx+11.8,9.8,beacon.z+27.5,
   mx,5.8,beacon.z-.8
  ];
 }
})();

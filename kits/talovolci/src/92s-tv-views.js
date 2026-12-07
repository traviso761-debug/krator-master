// ================================================================= TALOVOLCI SHEET VIEWS
// Zero apostrophes or colons in view names (tools/check_views.py rule VIEW-NAME).
(function tvConfigureViews(){
 const by=(key,v)=>REG.find(r=>r.key===key&&(v==null||r.v===v));
 const spiralVil=by('tv_spiral_village',0);
 const fanum=by('tv_fanum_temple',0);
 const nemeton=by('tv_nemeton_grove',0);
 const modMid=by('tv_mod_middle',0);
 const modRich=by('tv_mod_rich',0);
 const villa=by('tv_veteran_villa',0);
 const dunHall=by('tv_chieftain_dun_hall',0);
 const basilica=by('tv_moot_basilica',0);
 const thermae=by('tv_thermae_bath',0);
 const gate=by('tv_murus_gate',0);
 const dyeworks=by('tv_plaid_dyeworks',0);

 const midZ=ROWS.length?(ROWS[0].z+ROWS[ROWS.length-1].z)*.5:-120;
 VIEWS['Overview']=[-145,102,ROWS.length?ROWS[0].z+104:52,0,6,midZ];
 VIEWS['Opening']=[28,16,ROWS.length?ROWS[0].z+38:28,-4,7.5,ROWS.length?ROWS[0].z:-10];

 if(spiralVil){
  VIEWS['Spirladunon rounded spiral village']=[
   spiralVil.x+20.5,19.5,spiralVil.z+28.5,
   spiralVil.x,4.5,spiralVil.z-.8
  ];
 }
 if(fanum){
  VIEWS['Gallo-Izani fanum and nemeton']=[
   fanum.x+14.5,11.5,fanum.z+24.5,
   nemeton?(fanum.x+nemeton.x)*.5:fanum.x,6.2,fanum.z-.8
  ];
 }
 if(modMid&&modRich){
  VIEWS['Modular Gaulish and Gallo-Izani houses']=[
   modMid.x+16.0,12.5,modMid.z+26.0,
   (modMid.x+modRich.x)*.5,5.2,modMid.z-1.0
  ];
 }
 if(villa&&dunHall){
  VIEWS['Legion veteran villa and chieftain dun']=[
   villa.x+18.0,12.5,villa.z+26.5,
   (villa.x+dunHall.x)*.5,5.8,villa.z-1.2
  ];
 }
 if(basilica&&thermae){
  VIEWS['Moot basilica and hypocaust thermae']=[
   basilica.x+16.5,12.0,basilica.z+26.0,
   (basilica.x+thermae.x)*.5,5.8,basilica.z-1.0
  ];
 }
 if(gate){
  VIEWS['Murus gallicus gate and watchtower']=[
   gate.x+14.5,10.5,gate.z+24.0,
   gate.x+4.0,5.5,gate.z-.5
  ];
 }
 if(dyeworks){
  VIEWS['Plaid dyeworks and highland trades']=[
   dyeworks.x+14.0,10.0,dyeworks.z+22.5,
   dyeworks.x,4.5,dyeworks.z-.5
  ];
 }
 if(ROWS.length){
  const last=ROWS[ROWS.length-1];
  VIEWS['Cloud highland spiral flora']=[
   -24.0,9.5,last.z-last.d*.5+6.0,
   4.0,5.2,last.z-last.d*.5-22.0
  ];
 }
})();

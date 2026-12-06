// ================================================================= VRIVOLCI SHEET VIEWS
// Zero apostrophes or colons in view names (tools/check_views.py rule VIEW-NAME).
(function vrConfigureViews(){
 const by=(key,v)=>REG.find(r=>r.key===key&&(v==null||r.v===v));
 const street=by('vr_tallwalls_terrace_street',0);
 const unchained=by('vr_unchained_hall',0);
 const modMid=by('vr_mod_middle',0);
 const modRich=by('vr_mod_rich',0);
 const captain=by('vr_torc_captain_hall',0);
 const dun=by('vr_chieftain_trilithon_dun',0);
 const council=by('vr_council_of_torcs',0);
 const gate=by('vr_tallwalls_gate',0);
 const forge=by('vr_rille_water_forge',0);
 const barn=by('vr_tube_millipede_barn',0);

 const midZ=ROWS.length?(ROWS[0].z+ROWS[ROWS.length-1].z)*.5:-130;
 VIEWS['Overview']=[-155,108,ROWS.length?ROWS[0].z+108:56,0,6,midZ];
 VIEWS['Opening']=[30,17,ROWS.length?ROWS[0].z+42:30,-4,8.0,ROWS.length?ROWS[0].z:-10];

 if(street&&unchained){
  VIEWS['Tallwalls rille street and Hall of the Unchained']=[
   street.x+20.0,15.5,street.z+30.0,
   (street.x+unchained.x)*.5,6.8,street.z-1.5
  ];
 }
 if(unchained){
  VIEWS['Hall of the Unchained and Torc portal']=[
   unchained.x+14.5,11.5,unchained.z+25.5,
   unchained.x,6.5,unchained.z-1.0
  ];
 }
 if(modMid&&modRich){
  VIEWS['Modular Dalab-Shumari and Gaulish houses']=[
   modMid.x+18.0,13.5,modMid.z+28.5,
   (modMid.x+modRich.x)*.5,6.0,modMid.z-1.2
  ];
 }
 if(captain&&dun){
  VIEWS['Torc-captain bayt and trilithon chieftain dun']=[
   captain.x+18.5,13.5,captain.z+28.0,
   (captain.x+dun.x)*.5,6.8,captain.z-1.2
  ];
 }
 if(council){
  VIEWS['Council of Torcs dual-scale moot hall']=[
   council.x+16.5,12.5,council.z+27.5,
   council.x,6.5,council.z-1.0
  ];
 }
 if(gate){
  VIEWS['Tallwalls twin-drum basalt-murus gate']=[
   gate.x+16.5,12.0,gate.z+26.5,
   gate.x,6.2,gate.z-.8
  ];
 }
 if(forge){
  VIEWS['Hollow-Way four-arm waterwheel rille-forge']=[
   forge.x+16.0,11.0,forge.z+24.5,
   forge.x,5.5,forge.z-.8
  ];
 }
 if(barn){
  VIEWS['Lava-tube millipede barn and paddy mills']=[
   barn.x+16.0,11.0,barn.z+24.5,
   barn.x,5.2,barn.z-.8
  ];
 }
 if(ROWS.length){
  const last=ROWS[ROWS.length-1];
  VIEWS['Greenstep spiral-fern and rille flora']=[
   -24.0,9.5,last.z-last.d*.5+6.0,
   4.0,5.2,last.z-last.d*.5-22.0
  ];
 }
})();

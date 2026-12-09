// ================================================================= CHICHANI & SHIM SHEET VIEWS
// [G data]: pure camera coordinate lookup; no three.js, no DOM, no || numeric defaults, zero apostrophes/colons in view names.
(function chConfigureViews(){
 const by=(key,v)=>REG.find(r=>r.key===key&&(v==null||r.v===v));
 const poorHut=by('chic-mod-poor',0);
 const poorFret=by('chic-mod-poor',1);
 const midDrum=by('chic-mod-middle',0);
 const midKund=by('chic-mod-middle',1);
 const midVault=by('chic-mod-middle',2);
 const richNymph=by('chic-mod-rich',0);
 const richMandapa=by('chic-mod-rich',1);
 const richRekha=by('chic-mod-rich',2);
 const mossShrine=by('chic-mod-moss-shrine',1);
 const manor=by('chic-planter-manor',0);
 const slaveLines=by('chic-slave-lines',0);
 const overseer=by('chic-overseer-post',0);

 const midZ=ROWS.length?(ROWS[0].z+ROWS[ROWS.length-1].z)*.5:-65;
 const z0=ROWS.length?ROWS[0].z:0;
 VIEWS['Overview']=[-112,78,z0+86,0,4,midZ];
 VIEWS['Opening']=[24,13.5,z0+34,-3,4.8,z0-4];

 if(poorHut&&poorFret){
  const mx=(poorHut.x+poorFret.x)*.5;
  VIEWS['Horned pile hut and Blitrit key-fret cottage']=[
   mx+6.5,5.2,poorFret.z+19.5,
   mx,3.2,poorFret.z-.4
  ];
 }
 if(midDrum&&midKund){
  VIEWS['Clan drums and mossy kund court']=[
   midKund.x+7.5,7.2,midKund.z+22.5,
   (midDrum.x+midKund.x)*.5,4.2,midKund.z-.6
  ];
 }
 if(midVault){
  VIEWS['Stepped buttress-rib stone vault']=[
   midVault.x+9.2,6.4,midVault.z+21.0,
   midVault.x,4.5,midVault.z-.5
  ];
 }
 if(richNymph){
  VIEWS['Verdigris nymphaeum and radial oculus']=[
   richNymph.x+8.8,7.6,richNymph.z+26.5,
   richNymph.x,6.2,richNymph.z-.8
  ];
 }
 if(richMandapa&&richRekha){
  VIEWS['Hoysala mandapa and rekha-amalaka sanctuary']=[
   richRekha.x+11.5,9.8,richRekha.z+28.5,
   (richMandapa.x+richRekha.x)*.5,6.8,richRekha.z-1.0
  ];
 }
 if(mossShrine){
  VIEWS['Shim old-capital high moss and Vothic grafts']=[
   mossShrine.x+7.8,6.5,mossShrine.z+21.5,
   mossShrine.x,4.4,mossShrine.z-.5
  ];
 }
 if(manor&&slaveLines&&overseer){
  VIEWS['Shim planter manor and Blitrit dye-works']=[
   overseer.x+14.5,11.0,overseer.z+27.5,
   slaveLines.x+2.0,5.2,slaveLines.z-.8
  ];
 }
 if(overseer){
  VIEWS['Overseer bell tower and purple dye-vats']=[
   overseer.x+9.6,5.8,overseer.z+19.8,
   overseer.x+.8,5.4,overseer.z-.6
  ];
 }
})();

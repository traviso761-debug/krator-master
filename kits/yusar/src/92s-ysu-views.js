// ================================================================= CYBERPUNK YUSAR SHEET VIEWS
// [G data]: pure camera coordinate lookup; no three.js, no DOM, no || numeric defaults, zero apostrophes/colons in view names.
(function ysuConfigureViews(){
 const by=(key,v)=>REG.find(r=>r.key===key&&(v==null||r.v===v));
 const byFrame=(key,fk)=>REG.find(r=>r.key===key&&r.xmod&&r.xmod.frame&&r.xmod.frame.kind===fk);
 const p0=byFrame('ysu-mod-poor','container_shack_stack'),p1=byFrame('ysu-mod-poor','hydro_vat_lean_to');
 const p2=byFrame('ysu-mod-poor','alley_kiosk_bunker');
 const m0=byFrame('ysu-mod-middle','shibuya_cantilever_tenement'),m1=byFrame('ysu-mod-middle','chopped_gothic_splice');
 const m2=byFrame('ysu-mod-middle','decon_airlock_row');
 const r0=byFrame('ysu-mod-rich','henge_faraday_tower'),r1=byFrame('ysu-mod-rich','carcosa_megablock_graft');
 const r2=byFrame('ysu-mod-rich','relic_syndicate_compound');
 const c1=by('ysu-mod-cordon',1),c2=by('ysu-mod-cordon',2);
 const henge=by('ysu-henge-pylon-shrine',0),vat=by('ysu-carcosa-vat-hall',0),gate=by('ysu-stil-wok-decon-gate',0);

 const midZ=ROWS.length?(ROWS[0].z+ROWS[ROWS.length-1].z)*.5:-65;
 const z0=ROWS.length?ROWS[0].z:0;
 VIEWS['Overview']=[-108,78,z0+88,0,4,midZ];
 VIEWS['Opening']=[22,12.5,z0+32,-3,4.2,z0-4];

 if(p0&&p1){
  const px=(p0.x+p1.x)*.5;
  VIEWS['Container shack stacks and hydro-vat lean-tos']=[
   px-4.5,5.8,p0.z+20.5,
   px-2.6,3.2,p0.z-.4
  ];
 }
 if(p2){
  VIEWS['Alley cyber-tinker kiosk and chopped celadon hood']=[
   p2.x+5.4,5.4,p2.z+17.5,
   p2.x-1.2,3.0,p2.z-.4
  ];
 }
 if(m0&&m1){
  const mx=(m0.x+m1.x)*.5;
  VIEWS['Shibuya cantilever tenements and chopped Gothic splices']=[
   mx-5.5,7.6,m0.z+24.5,
   mx-3.2,4.6,m0.z-.5
  ];
 }
 if(m2){
  VIEWS['Decon airlock row and alkali scrubber stack']=[
   m2.x+6.5,7.0,m2.z+21.5,
   m2.x-1.4,4.0,m2.z-.6
  ];
 }
 if(r0&&r1){
  const rx=(r0.x+r1.x)*.5;
  VIEWS['Henge Faraday tower and Carcosa skybridge megablock']=[
   rx-7.5,10.4,r0.z+31.0,
   rx-4.5,6.2,r0.z-.6
  ];
 }
 if(r2){
  VIEWS['Relic syndicate compound and 44kV substation']=[
   r2.x+7.8,9.8,r2.z+27.5,
   r2.x-2.0,5.5,r2.z-.8
  ];
 }
 if(c1&&c2){
  const cx=(c1.x+c2.x)*.5;
  VIEWS['Stil-Wok quarantine cordon mix']=[
   cx-5.5,7.4,c1.z+24.5,
   cx-3.0,4.5,c1.z-.5
  ];
 }
 if(henge&&vat){
  const lx=(henge.x+vat.x)*.5;
  VIEWS['Henge pylon shrine and Carcosa hydroponic vat hall']=[
   lx-7.5,10.2,henge.z+30.5,
   lx-4.2,6.0,henge.z-.6
  ];
 }
 if(gate){
  VIEWS['Stil-Wok decon gate and customs exchange post']=[
   gate.x+8.6,8.2,gate.z+24.5,
   gate.x,4.8,gate.z-.6
  ];
 }
})();

/* ================================================================= CORE MODHOUSE HOST: Randomize seed & Copy seed bar
   [web]. Mounts into core/host's #bar (right after #ui so harness preset sweeps skip it) on any sheet containing modular
   kit examples. 'Randomize seed' rolls a new 32-bit ?modseed= and preserves the camera pose via &modcam=; 'Copy seed'
   copies the inspected modular building's seed when one is selected, or the sheet's active batch seed otherwise. */
(function(root){
 'use strict';
 var K=root&&root.KHOST;
 if(!K||typeof K.onTake!=='function'||typeof KMODHOUSE==='undefined')return;
 K.onTake(function modhouseHost(H){
  var doc=root.document;if(!doc)return;
  /* restore camera pose across a Randomize seed reload */
  var mc=/[?&]modcam=([^&]+)/.exec(root.location&&root.location.search||'');
  if(mc){
   var vs=decodeURIComponent(mc[1]).split(',').map(Number);
   if(vs.length===6&&vs.every(isFinite)){
    if(typeof root.setView==='function')root.setView(vs[0],vs[1],vs[2],vs[3],vs[4],vs[5]);
    else if(K.setView){K.setView(vs[0],vs[1],vs[2],vs[3],vs[4],vs[5]);if(K.cam&&K.cam.apply)K.cam.apply();}
   }
  }
  var bar=doc.getElementById('bar'),ui=doc.getElementById('ui');
  if(!bar||doc.getElementById('modseed-bar'))return;
  var row=doc.createElement('div');row.className='row';row.id='modseed-bar';
  var lbl=doc.createElement('span');lbl.className='lbl';lbl.id='modseed-lbl';
  var bRand=doc.createElement('button');bRand.type='button';bRand.id='modseed-rand';
  bRand.textContent='Randomize seed';bRand.title='Roll a new random seed for the modular buildings on this sheet';
  var bCopy=doc.createElement('button');bCopy.type='button';bCopy.id='modseed-copy';
  bCopy.textContent='Copy seed';bCopy.title='Copy the active seed (inspected modular building or sheet batch seed)';
  row.appendChild(lbl);row.appendChild(bRand);row.appendChild(bCopy);
  if(ui&&ui.parentNode===bar)bar.insertBefore(row,ui.nextSibling);else bar.appendChild(row);

  var picked=null;
  function activeSeed(){return picked?picked.seed:KMODHOUSE.batchSeed();}
  function paint(){
   lbl.textContent=picked?('Seed: '+picked.seed+' ('+picked.id+')'):('Mod seed: '+KMODHOUSE.batchSeed());
  }
  function camParam(){
   var cam=root.camera||(K.cam&&K.cam.camera),tg=K.cam&&K.cam.ctl&&K.cam.ctl.target;
   if(!cam||!tg)return null;
   return[cam.position.x,cam.position.y,cam.position.z,tg.x,tg.y,tg.z].map(function(n){return n.toFixed(2);}).join(',');
  }
  function doRandomize(){
   var next=((Math.random()*0xffffffff)>>>0)||1;
   var q=new URLSearchParams(root.location.search||'');
   q.set('modseed',String(next));
   var cp=camParam();if(cp)q.set('modcam',cp);
   root.location.search=q.toString();
  }
  function fallbackCopy(t){
   var ta=doc.createElement('textarea');ta.value=t;ta.setAttribute('readonly','');
   ta.style.position='fixed';ta.style.opacity='0';doc.body.appendChild(ta);ta.select();
   try{doc.execCommand('copy');}catch(e){}doc.body.removeChild(ta);
  }
  function doCopy(){
   var val=String(activeSeed());
   if(root.navigator&&root.navigator.clipboard&&root.navigator.clipboard.writeText){
    root.navigator.clipboard.writeText(val).catch(function(){fallbackCopy(val);});
   }else fallbackCopy(val);
   bCopy.textContent='Copied: '+val;
   setTimeout(function(){bCopy.textContent='Copy seed';},1200);
  }
  function matchPlacedAt(px,pz){
   var map=KMODHOUSE.seeds(),best=null,bd=225;
   /* 1. Xanadu / Qiblai groups carrying userData.xmod */
   if(H&&H.scene&&H.scene.traverse){
    H.scene.traverse(function(o){
     var xm=o&&o.userData&&o.userData.xmod;if(!xm)return;
     var dx=o.position.x-px,dz=o.position.z-pz,d2=dx*dx+dz*dz;
     if(d2<bd){bd=d2;best={id:xm.id,seed:xm.seed};}
    });
    if(best)return best;
   }
   /* 2. Yuni lineage SHEET_ITEMS */
   if(Array.isArray(root.SHEET_ITEMS)){
    for(var i=0;i<root.SHEET_ITEMS.length;i++){
     var it=root.SHEET_ITEMS[i],id=it.key+'#'+(it.variant|0);
     if(!map[id])continue;
     var dx2=it.x-px,dz2=it.z-pz,d2b=dx2*dx2+dz2*dz2;
     if(d2b<bd){bd=d2b;best={id:id,seed:map[id].seed};}
    }
    if(best)return best;
   }
   /* 3. Tungang / engine REG */
   if(Array.isArray(root.REG)){
    for(var j=0;j<root.REG.length;j++){
     var r=root.REG[j];if(!r||r.parent||!r.bbox)continue;
     var rid=r.key+'#'+(r.v|0);if(!map[rid])continue;
     if(px>=r.bbox.mn[0]-.5&&px<=r.bbox.mx[0]+.5&&pz>=r.bbox.mn[2]-.5&&pz<=r.bbox.mx[2]+.5)return{id:rid,seed:map[rid].seed};
    }
   }
   return null;
  }
  function syncInspect(){
   var sel=K.selected;
   if(sel&&sel.at){var m=matchPlacedAt(sel.at[0],sel.at[2]);if(m){picked=m;paint();return;}}
   var insp=doc.getElementById('insp'),txt=insp&&insp.textContent||'';
   var cm=/(-?\d+\.\d+),\s*-?\d+\.\d+,\s*(-?\d+\.\d+)\s*$/.exec(txt.trim());
   if(cm){var m2=matchPlacedAt(parseFloat(cm[1]),parseFloat(cm[2]));if(m2){picked=m2;paint();return;}}
   picked=null;paint();
  }
  doc.addEventListener('click',function(e){
   if(row.contains(e.target))return;
   setTimeout(syncInspect,20);
  });
  bRand.onclick=doRandomize;
  bCopy.onclick=doCopy;
  paint();
  root._modSeed={batch:function(){return KMODHOUSE.batchSeed();},active:activeSeed,picked:function(){return picked;},seeds:function(){return KMODHOUSE.seeds();},randomize:doRandomize,copy:doCopy};
 });
})(typeof globalThis!=='undefined'?globalThis:window);

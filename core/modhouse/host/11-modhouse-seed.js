/* ================================================================= CORE MODHOUSE HOST: URL batch seed reader
   [web]. Reads ?modseed=<uint32> from location.search before any modular kit builder runs, shifting KMODHOUSE.seedFor(...)
   across every modular example on the sheet while leaving batchSeed=0 bit-identical to the default sheet. */
(function(root){
 'use strict';
 if(!root||!root.location||typeof KMODHOUSE==='undefined')return;
 var m=/[?&]modseed=(-?\d+)\b/.exec(root.location.search||'');
 if(m)KMODHOUSE.setBatchSeed(parseInt(m[1],10)>>>0);
})(typeof globalThis!=='undefined'?globalThis:window);

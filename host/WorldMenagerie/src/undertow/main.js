// Undertow: entry point for undertow.html. An original ocean giant: one sea over hot ice, under amber storm bands,
// with drifting rafts and kelp mats, storms and their waterspouts, and a spar station tethered to the ice floor.
// On the starship page (src/starship/page.js) with a logarithmic depth buffer: from the whole world to one platform.
import {starshipPage} from '../starship/page.js';
import {model} from './model.js';
starshipPage({
  city:'undertow',
  model,
  logDepth:true,
  prefix:'sounding the deep… ',
  labels:{config:'reading the soundings',sky:'lighting the sun',hull:'cutting the world',ui:'lowering the lift'},
  lines:[
    'Undertow: an ocean giant. One sea, hundreds of kilometres deep, over a floor of hot high-pressure ice.',
    'Amber storm bands stream overhead; grey-white storms wander them, dropping waterspouts on their eye walls.',
    'Pumice rafts and kelp mats drift on the band currents, torn ragged by the storms and knitting again after.',
    'A spar station rides the swell, tethered by a cable to a station on the ice floor; a lift runs between them.',
    'Cut it in half or take a quarter away to see the shells; close it to stand on the sea. T runs the clock faster.',
  ],
});

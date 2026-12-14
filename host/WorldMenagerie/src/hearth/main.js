// Hearthdeep: entry point for hearth.html. An original scene: the last city, kilometres down beside the planet's
// heat, its engineering hall, its dock and the conduits that climb to the surface, where the Harvest stands over the
// shaft head under a storm that does not end. Every shape is this project's own. It runs on the page the starships
// share (src/starship/page.js), with a logarithmic depth buffer, since it is six kilometres tall and you can look at
// a lift car.
import {starshipPage} from '../starship/page.js';
import {model} from './deep.js';
starshipPage({
  city:'hearth',
  model,
  logDepth:true,
  prefix:'going down… ',
  labels:{config:'reading the survey',sky:'closing the storm',hull:'cutting the rock',ui:'opening the doors'},
  lines:[
    'Hearthdeep: the last city, four kilometres under a dead surface, warm because the rock is.',
    'Eight terraces round an open well, and a little under two hundred thousand people on them.',
    'Below the city the engineering hall drinks the heat of the deep rock. Above it, six runners wait in the dock.',
    'Seven conduits climb the rock to the surface. Something up there draws on them now.',
    'The pit is still being dug: three faces in the hall, and a ninth ledge above the eighth.',
    'From outside, the near half of the rock is cut away. Come in through the cut and it closes behind you.',
  ],
});

// Dyson: entry point for dyson.html. Original work: Mercury taken apart to build a Dyson swarm, in six stages - the
// works on its surface, the foundry off it, the swarm round the Sun, a receiver station over the Earth, a rectenna on it
// and the grid (the Earth at night, its rectennas coming on) - on the starship page's turntable
// (src/starship/page.js); model.js switches them and keeps the year.
import {starshipPage} from '../starship/page.js';
import {model} from './model.js';
starshipPage({
  city:'dyson',
  model,
  logDepth:true,
  prefix:'breaking ground… ',
  labels:{config:'reading the plan',sky:'lighting the inner system',hull:'building the works',ui:'starting the driver'},
  lines:[
    'Mercury is mostly iron, close to the Sun, small enough to leave, and no one lives there.',
    'One works of the first generation: a pit, a smelter, a mill, and a coilgun ten kilometres long.',
    'Everything on the page is made of Mercury, including the machines that build the next works.',
    'The industry doubles every nine months. That is the whole trick, and the whole risk.',
    'Thirty-one years from the seed to a swarm that catches all the Sun\'s light.',
  ],
});

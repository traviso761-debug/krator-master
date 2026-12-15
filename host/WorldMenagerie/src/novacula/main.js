// The Novacula: entry point for novacula.html. Fan work after the Empire's superweapon in Foundation's third
// season (Apple TV+). Nothing from the series is used: every shape is this project's own geometry, in the Imperial
// manner, and the weapon's sequence is this project's own. Runs on the starship page (src/starship/page.js).
import {starshipPage} from '../starship/page.js';
import {model} from './ship.js';
starshipPage({
  city:'novacula',
  model,
  photo:true,
  prefix:'forging the blade… ',
  labels:{config:'reading the orders',sky:'lighting the field',hull:'building the Novacula',ui:'opening the fire command'},
  lines:[
    'Fan work. Foundation belongs to its makers; nothing from the series is used, and every shape here is this project\'s own.',
    'Novacula: Latin for a razor. Two blades, and between them a spinning black hole in a mirror cage.',
    'Press Fire: the cage draws in, one photon grows between the hole and the mirror for 25 milliseconds, taking the hole\'s spin, and the cage opens.',
    'Click any part of the ship to read about it.',
  ],
});

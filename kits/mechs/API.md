# kits/mechs: API

One global, `KratorMechs`, from the bundle (`mech_bundle.bundle()`, or `dist/krator-mechs.js`). It needs only a
global `THREE` (r128). Nothing else leaks (verify.py `bundle-alone` checks it in a blank page).

## The frame

Origin at the footprint centre on the ground. **+z is forward**, y up, x across: +x is the pilot's left (as
`kits/motor-vehicles`). A host that moves a mech along heading `ry` sets `group.rotation.y = ry` and moves it by
`(sin ry, 0, cos ry) * metres`.

## Calls

```js
KratorMechs.list()            // -> [{ key, name, culture, role, origin, lore, tags, variantTags, variants, variantNames, w, d, h, data }]
KratorMechs.tagsOf(key, v)    // the variant's tags (list() carries variant 0's, plus variantTags[v] for each)
KratorMechs.record(key, { at, ry, name, variant })   // its core/tags record: class 'vehicle', kind 'mech', size [w, d, h], the variant's tags
                              //   in core/tags' keys (culture; types; drive, crew, pilot, weapon, role, setting, guild; no class tag)
KratorMechs.register(T, key, o) // T.add(record(key, o)): a host registers what it places before it is drawn (KTAGS.page); an id veh_*
KratorMechs.roleOf(key, v)    // 'keeper' | 'hunter' | 'feigner' (tags.role, per variant; the Ancients), null where a culture declares none
KratorMechs.dataOf(key, v)    // data (with speed, gait, attack { kind, dur })
KratorMechs.build(key, { variant, seed, linear, bare }) -> THREE.Group, posed standing (bare: the chassis alone, no rider, no feathers, standards, numerals or banners: the Ancient's Valley's keepers)
KratorMechs.update(group, dt, { ground(x, z) -> y })   // advance and pose; returns this step's events
KratorMechs.setState(group, 'idle' | 'walk')
KratorMechs.attack(group)     // starts the attack clip (stops walking for its length, then resumes); returns its length in s
KratorMechs.state(group)      // { mode, attacking, attackT, phase, walkW, stepping, reach }
KratorMechs.speed(group)      // m/s: move the group at this while walking and the planted feet do not slide
KratorMechs.feet(group)       // [{ name, planted, pos }] footprints, world
KratorMechs.point(group, name)// a named point (muzzle, blade tip) in world, [x, y, z]
KratorMechs.seats(group)      // the places aboard, now: [{ id, role ('pilot' | 'rider' | 'gunner'), pose ('sit' | 'stand'),
                              //   bone, enclosed, at: [x,y,z], ry, board: [x,y,z] the ground spot beside it to climb on from }]
KratorMechs.reset(group)      // standing, feet re-planted where the group now is
KratorMechs.lights(group, on) // eye slits, lamps (the glow material)
KratorMechs.projectile(kind)  // a THREE.Group to fly: 'bolt' (1.5 m), 'harpoon' (2.6 m, barbed), 'barb' (1 m, the Stalkers'), 'rivet' (glowing slug),
                              //   'beam' (6 m of light: the tripod's lance), 'shell' (the shrouded walker's), 'slug' (the trooper's tracer); +z forward
KratorMechs.clip(key, v)      // a variant's attack clip (variantAttack[v] or the entry's attack)
KratorMechs.audit(key, { variant, seed, tol, pen })   // z-fighting at rest: [{ bone, a, b, n, meshes, at }]
KratorMechs.useTextures({ plate, livery, metal, bronze, cloth, hair: { src, scale, mean, bump, chip }, banner: { src, cell }, sunbanner: { src, size } })
KratorMechs.has, .get(key) (the entry), .cultures(), .palette(culture), .setDetail(k), .dispose(group)
KratorMechs.CLASSES, .TYPES, .DRIVES, .PILOTS, .WEAPONS, .ROLES, .BUCKETS   // the tag vocabularies (DRIVES has 'tripod', 'hexapod', 'hover'; WEAPONS 'lance', 'beam', 'cannon', 'gun')
```

Call `update` every frame, after moving the group. The first update after `build` plants the feet wherever the
group then stands, and so does any jump further than the mech could walk in one frame (a host placing or teleporting
it), so a host can build at the origin and move it into place. Events:

```js
{ type: 'step',   key, leg, pos, mass }              // a foot planted (dust, a thud, a footprint)
{ type: 'fire',   key, kind, pos, dir, speed }       // loose a projectile: KratorMechs.projectile(kind) from pos along dir
{ type: 'impact', key, pos, r }                      // a blow lands: dust, damage within r metres
{ type: 'call',   key, kind, pos, dir }              // a signal: a sound for the host. kind: '' (the Supply Castra's horn), 'horn' (the tripod),
                                                     //   'click' / 'chime' (a keeper's routine), 'tell' (a FEIGNER turning: it fires ~0.5 s before the blow)
```

**The feral roles** (the Ancients): `tagsOf(key, v).role` is `keeper`, `hunter` or `feigner`. A keeper's attack clip is
its routine (harmless: play it at the corners of its round). A feigner is the keeper chassis's last variant (the entry's
`feign: [v]`): `attack(g)` runs the real strike, whose clip first turns the head, lights the red `tell` lamp and emits the
`call` of kind `tell`, then lands its `impact` or `fire`. Built with the same seed, a keeper and its feigner are the same
machine to look at. A host that wants a keeper to turn builds the feigner variant from the start (the chassis is
identical) and leaves it walking its round until the moment.

## The group

| Child | What |
|---|---|
| the root bone `body` (and its tree) | every bone of the rig, by name (`group.userData.bones`) |
| `mesh:plate` `mesh:livery` `mesh:metal` `mesh:bronze` `mesh:cloth` `mesh:hair` `mesh:glass` `mesh:glow` | SkinnedMeshes on one Skeleton; vertex colours (linear); shared materials except glow. Painted plate in a saturated colour goes to livery |
| `banner:<bone>` | a cloth mesh per banner, hung on its bone, its vertices fluttered on the CPU |

`group.userData`: `{ key, name, culture, role, origin, tags, kind: 'mech', variant, variantName, seed, w, d, h, tris,
bones: [names], legs: [{ name, L1, L2, knee, splay, ankleH, rest }], points: { name: { bone, p } }, data, lightsOn }`.

Bone names a host can rely on: `body` (the pelvis or hull), `torso` and `head` where there is one, `arm_l_sh/_el/_wr`
and `arm_r_*` on the arms, `leg_<n>_yaw/_hip/_knee/_ankle` per leg (`leg_l`, `leg_r`; `leg_fl`, `leg_fr`, `leg_rl`,
`leg_rr`), `<bone>_pilotHead` for each pilot's seat (it carries nothing since 2026-12-02; kept for the idle's head turn).

## The entry

```js
MECH({
  key, name, culture, role, origin, lore,
  feign: [v, ...],                    the variants that are feigners (their `tell` bone shows during the attack clip)
  hover: { bob, lean, roll },         a HOVERING machine (drive 'hover', no legs): it rides at its body bone's height, bobs by `bob` m,
                                      pitches `lean` rad per m/s of forward speed and rolls `roll` per m/s sideways; its gait is a speed
                                      alone ({ period: 1, duty: 1, stride: m/s }); feet(g) is []; the host moves it exactly as a walker
  tags: { class: 'mech', type: [...], drive, crew, pilot, weapon: [...], role, setting, guild },
  variants, variantNames, w, d, h,
  variantData: [{ ... }],             per variant, merged over data
  variantTags: [{ weapon: [...] }],   per variant, keys replace the entry's tags (weapon: [] for an unarmed variant)
  variantAttack: [null, { ... }],     per variant, in place of attack (null keeps it)
  data: { height, mass, crew, pilot, reach, weapon, ... },
  gait: { period, duty, stride, lift, bob, sway, roll, twist, lean, offsets: [per leg], arms: { bone: [rx, ry, rz] } },
  idle: { breathe, scan, look },
  attack: { kind, dur, keys: [[t, { b: { bone: [rx, ry, rz] }, s: { bone: [x, y, z] }, sc: { bone: k } }, ease], ...],
            events: [{ t, type, kind, at: 'point', dir: [x, y, z], speed, r }] },
  anim: { idle(P, t, w, st), walk(P, ph, w, st) },     // optional code on top of the data layers
  build(F, R)
})
```

Keys are offsets from the rest pose (`b` Euler YXZ radians, `s` metres in the parent's frame, `sc` a scale; a bone
missing from a key is at rest). Eases: `s` smooth, `l` linear, `i` in (a blow), `o` out, `b` overshoot. Speed is
`stride / (duty * period)`.

## Seats: no one drawn aboard (2026-12-02)

The walkers carry no drawn pilot, legionaries or hornblower any more: a real person (core/charactermodels; in Godot
`KMechCrew`, `godot/krator/combat/kmech_crew.gd`) climbs on, sits or stands, and climbs off. Each place is a record on the
rig (`R.seat`, drawn by `MP.seat` for a seat, recorded by `MP.stand` for a post), with a point `seat_<id>`:

- `MP.seat(F, R, bone, x, y, z, { id, role, enclosed, iron, trim, harness, lean, levers })`: a pan with a back, a foot bar
  and (a pilot's) two drive levers, the pan's top at (x, y, z) facing +z; room is kept for a 1.75-1.9 m person (hips to
  crown 0.95 m, knees 0.5 m ahead). `MP.pilot` (the old name) draws a pilot's seat where the drawn pilot sat.
- `MP.stand(F, R, bone, x, y, z, { id, role, ry })`: a post on a gallery or a roof (the Turris' galleries and ballistae,
  the Castra's ballista and its horn post).
- Every walker whose tags name a pilot has a pilot's seat; one with `pilot: 'none'` has none; none has more places
  than its `crew` (`tests/test-seats.js`). The Lictor's head pod was enlarged to hold its operator.
- `tools/vehicles_pack.py` writes each prototype's `seats` (piece space) into `mechs.glb.json`.

The rule in the game (the owner, 2026-12-02): a walker works only while a pilot who can act sits in a pilot's seat. A pilot
killed or knocked out, paralysed or in stasis leaves it standing dead until another person takes the seat.

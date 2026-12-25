# gallery/

> **Do not update or republish the gallery** (owner, 2026-12-07): Godot is the canonical version of Krator, and its own Gallery
> opens with `godot --path godot`. The publishing steps below are kept as a record. The local copy that `host/` builds and
> serves on port 8001 is separate: the owner keeps it running as a reference while
> the port goes on (2026-12-24).

The shareable gallery of every built world, in twenty-two parts (below); it starts at https://claude.ai/artifact/UhTfQ2kioZEbrzZR1agHv9

Eight parts are shared as anyone-with-the-link (the first four world parts, Krator Biomes A–C to K–O, Krator Objects); the other
fourteen are private until the owner shares them from their Share menus.

## The Hubs: their own artifact (2026-12-08)

Hub 01 (`kits/ancients` target `hub01`) and Hub 02 with the Ancient Mines (target `hub02`) are published as their own
artifact, **Krator Worlds: the Hubs**, https://claude.ai/artifact/BPEm1ScRgyh9s5Q37dRJbC (private until the owner shares
it). They sort into Krator Worlds G–H, which was at 228.8 MiB; the two are about 29 MB (the pages, the kit's pack
`ancients.tex.ancients.js`, and the robots' pieces in `hub01-kchar/` and `hub02-kchar/`), past the 256 MiB a version.
So G–H's live index got a card for each under Arcologies, both opening the Hubs (`LINKED`; G–H version 1796720062-fb4d,
an edit in place, its files unchanged), and `ELSEWHERE` keeps the two pages out of the parts. To update it:
`python3 build.py` in `kits/ancients`, `python3 gallery/build_hubs.py` (writes `gallery/hubs-site/`, git-ignored), then
`publish_files` the folder to that URL. The card text is `HUBS` in `build_gallery.py`.

## Twenty-two artifacts: Stage 8 + the godot-unity merge (2026-12-04)

Republished from `main` 10d0792fd (Stage 8 plus the godot-unity merge; the owner's "yes" in the Integration 2 session,
2026-12-03). Built from the committed pages (`build_gallery.py --no-build`): 466 pages, 1973.6 MB. Every part was replaced
whole from disk (the first batch `mode: "replace"`, then patches), each version labelled "Stage 8 + godot-unity merge (main
10d0792fd), 2026-12-04". Two titles moved (Worlds D–E to D–F, Biomes C–G to C–F); the other URLs and read modes are as below.

- **New entries:** the Battered Isle biome's four pages (`batteredisle`, `-rampart`, `-plug`, `-strait`, after the Tiers' lip)
  and Bè-tõ-pò (Bare-Stone Port, `settlements/battered-port`) in the world section after Reedlake, tagged new.
- **Left out, over the cap:** `openworld/ehighlands` (57.4 MB, from godot-unity) is past the 32 MiB file cap; `OVER_CAP` in
  `build_gallery.py` keeps it off the published site (the LAN site keeps it). It needs a raster sidecar, as the other
  open-world pages have, to enter.
- **Set aside again:** the untracked `openworld/east-abyss/dist/east-abyss.html` (48.6 MB) while the site was built.
- **An unused placeholder:** a 23-part split was tried first and made a private artifact "Krator Worlds Ō"
  (https://claude.ai/artifact/JrvhUGDoFLCYQwSGn4KyZU). With ehighlands out the site fits 22 parts, so it holds only a stub
  page. It is not linked from any part; delete it from its menu if it is not wanted.

| Part | URL | Read |
|---|---|---|
| Krator Worlds A–B | https://claude.ai/artifact/UhTfQ2kioZEbrzZR1agHv9 | public |
| Krator Worlds B–D | https://claude.ai/artifact/3Q5T4Pswhnf1Hx51xDRV3z | public |
| Krator Worlds D–F (was D–E) | https://claude.ai/artifact/SGLsybd5LJJB6DySmToPKM | public |
| Krator Worlds F–G | https://claude.ai/artifact/7s7dsXbECz92WU21LDhgjF | public |
| Krator Worlds G–H | https://claude.ai/artifact/WYgbXMTwc2VjzgDxM5U9qX | private |
| Krator Worlds H–I | https://claude.ai/artifact/RmQtqU6JJ8hZbAPsQptzjE | private |
| Krator Worlds I–L | https://claude.ai/artifact/MwyPWwxu6rbyPFLiUFiESK | private |
| Krator Worlds L–M | https://claude.ai/artifact/WKeSiLd5sqR3GJ7MCwabuk | private |
| Krator Worlds M–N | https://claude.ai/artifact/3DUUty3gXomGYJLqmaQVAm | private |
| Krator Worlds N–P | https://claude.ai/artifact/P3U2jwzvXieyR3E4PDwQq4 | private |
| Krator Worlds P–S | https://claude.ai/artifact/VmfpSG1zeyLuinNr5WcH3v | private |
| Krator Worlds S | https://claude.ai/artifact/Go3as5CQxLe1KamENeBpkD | private |
| Krator Worlds S–T | https://claude.ai/artifact/9FmV4xwDbmavV6rmj5Mbhm | private |
| Krator Worlds U–Y | https://claude.ai/artifact/Vpf2eDsjmysNXACHt977N7 | private |
| Krator Worlds Y–Ō | https://claude.ai/artifact/8s527FvGoihoYEfSir6qmC | private |
| Krator Biomes A–C | https://claude.ai/artifact/CaKSU16sowMsexa3djES5g | public |
| Krator Biomes C–F (was C–G) | https://claude.ai/artifact/MJz7qQZBcCPek7NyaioWNL | public |
| Krator Biomes G–K | https://claude.ai/artifact/XsLyGhXkZH62ac15Lg5fiC | public |
| Krator Biomes K–O | https://claude.ai/artifact/4qCUwBddE97YsdgBHPpthr | public |
| Krator Biomes O–S | https://claude.ai/artifact/YKtvAanuqrEH3ZW2AhQie1 | private |
| Krator Biomes S–X | https://claude.ai/artifact/Cs4gLyiqdKfmL1oFkvSTx4 | private |
| Krator Objects | https://claude.ai/artifact/JEtGhA4yWuXUhKfs8Sd2P8 | public |

The server gives these versions no link-preview picture (too many or too large files); one can be set from a part's Share
menu.

## Twenty-two artifacts: Stage 8 (2026-12-03)

Republished from `claude/stage8` 6f814a7dd after the all-builds rebuild (STAGE-8/PLAN.md D32; the owner: "Yes, republish it",
2026-12-03). Built from the committed pages (`build_gallery.py --no-build`): 465 pages, 1.95 GB of pages and 4.6 GB with their
texture packs. Discovery added 110 builds that have no `ENTRIES` line (tagged new; give them lines to choose their sections and
blurbs). The world pages now need fifteen parts, so ten world parts are new (private); every range moved, so every part was
replaced whole (`publish_files` from disk, batches under 60 MiB, the first batch `mode: "replace"`, the index in it).

| Part | URL | Read |
|---|---|---|
| Krator Worlds A–B (was A–H) | https://claude.ai/artifact/UhTfQ2kioZEbrzZR1agHv9 | public |
| Krator Worlds B–D (was H–L) | https://claude.ai/artifact/3Q5T4Pswhnf1Hx51xDRV3z | public |
| Krator Worlds D–E (was L–S) | https://claude.ai/artifact/SGLsybd5LJJB6DySmToPKM | public |
| Krator Worlds F–G (was S–Y) | https://claude.ai/artifact/7s7dsXbECz92WU21LDhgjF | public |
| Krator Worlds G–H (was Y–Z) | https://claude.ai/artifact/WYgbXMTwc2VjzgDxM5U9qX | private |
| Krator Worlds H–I (new) | https://claude.ai/artifact/RmQtqU6JJ8hZbAPsQptzjE | private |
| Krator Worlds I–L (new) | https://claude.ai/artifact/MwyPWwxu6rbyPFLiUFiESK | private |
| Krator Worlds L–M (new) | https://claude.ai/artifact/WKeSiLd5sqR3GJ7MCwabuk | private |
| Krator Worlds M–N (new) | https://claude.ai/artifact/3DUUty3gXomGYJLqmaQVAm | private |
| Krator Worlds N–P (new) | https://claude.ai/artifact/P3U2jwzvXieyR3E4PDwQq4 | private |
| Krator Worlds P–S (new) | https://claude.ai/artifact/VmfpSG1zeyLuinNr5WcH3v | private |
| Krator Worlds S (new) | https://claude.ai/artifact/Go3as5CQxLe1KamENeBpkD | private |
| Krator Worlds S–T (new) | https://claude.ai/artifact/9FmV4xwDbmavV6rmj5Mbhm | private |
| Krator Worlds U–Y (new) | https://claude.ai/artifact/Vpf2eDsjmysNXACHt977N7 | private |
| Krator Worlds Y–Ō (new) | https://claude.ai/artifact/8s527FvGoihoYEfSir6qmC | private |
| Krator Biomes A–C | https://claude.ai/artifact/CaKSU16sowMsexa3djES5g | public |
| Krator Biomes C–G | https://claude.ai/artifact/MJz7qQZBcCPek7NyaioWNL | public |
| Krator Biomes G–K (was G–N) | https://claude.ai/artifact/XsLyGhXkZH62ac15Lg5fiC | public |
| Krator Biomes K–O (was N–R) | https://claude.ai/artifact/4qCUwBddE97YsdgBHPpthr | public |
| Krator Biomes O–S (was R–S) | https://claude.ai/artifact/YKtvAanuqrEH3ZW2AhQie1 | private |
| Krator Biomes S–X | https://claude.ai/artifact/Cs4gLyiqdKfmL1oFkvSTx4 | private |
| Krator Objects | https://claude.ai/artifact/JEtGhA4yWuXUhKfs8Sd2P8 | public |

```
python3 gallery/split_site.py --alpha --alone "biome,throne,korona=Krator Biomes" --alone "objects=Krator Objects" --urls "<the 22 URLs above, in order>"
```

**Pitfalls met.** (1) Discovery lists any page in a build's `dist/`, committed or not: an untracked 48.6 MB
`openworld/east-abyss/dist/east-abyss.html` (over the 32 MiB file cap) was set aside while the site was built; check
`git status` for stray pages first. (2) The site is about 5 GB and the split writes another: check the disk before
building. (3) A public part's republish passes `shared_live: "public"` and `artifact_title` (its title before this call).

**Retired entry:** the Little Demo was deprecated (October 2026) and retired to `archive/little-demo` (owner, 2026-11-03; its `DEPRECATED.md`). `build_gallery.py` no longer lists it; the 2026-11-09 publish dropped it from the live parts.

## The Tiers added to Krator Biomes S–X (2026-11-17)

The Tiers (`biomes/tiers`, a new biome kit, merged to `main` at e0091b9a8) went into the part its name sorts to, Krator Biomes S–X
(https://claude.ai/artifact/Cs4gLyiqdKfmL1oFkvSTx4, version 6): its four pages (`worlds/tiers.html`, `tiers-canyon.html`,
`tiers-lip.html`, `tiers-tread.html`, ~40 MB) uploaded beside the part's files, and the part's index given their four `ENTRIES` between the
southwestern lowlands and the Twins. The other parts were not re-split (a re-split needs every page pulled from LFS to size the parts);
`build_gallery.py`'s `ENTRIES` carry the four lines for the next full publish. The part stays private until the owner shares it.

## Twelve artifacts: the merge of 2026-11-16 (2026-11-17)

Republished after eight biome sessions were merged into `main` (218481e88; the owner: "yes", 2026-11-17). `ENTRIES` gained 78
lines: the seven new kits (the Arch, Opal Valley, the Cliff Lungs, the painted highlands, the Siphon Pits, the Rift battery, the
Slabfields) and every biome or station main gained since the 2026-11-09 publish (Firebliss, Godshearth, Godstep, the Great
Chasm, Greenstep, the NE outer wall, the Outlands, the Twins, the W outer wall, the Ancient's Valley's stations, and the new
stations of abyssal-savannah, nsemiarid, the Rift, the rift rim, the scablands and swhighlands), all in the Biomes section,
named "<biome> · <station>". The world pages now need five parts and the biomes six, so there are twelve:

| Part | URL |
|---|---|
| Krator Worlds A–H | https://claude.ai/artifact/UhTfQ2kioZEbrzZR1agHv9 |
| Krator Worlds H–L (was H–N) | https://claude.ai/artifact/3Q5T4Pswhnf1Hx51xDRV3z |
| Krator Worlds L–S (was P–V) | https://claude.ai/artifact/SGLsybd5LJJB6DySmToPKM |
| Krator Worlds S–Y (was X–Z) | https://claude.ai/artifact/7s7dsXbECz92WU21LDhgjF |
| Krator Worlds Y–Z (new, private) | https://claude.ai/artifact/WYgbXMTwc2VjzgDxM5U9qX |
| Krator Biomes A–C (was A–E) | https://claude.ai/artifact/CaKSU16sowMsexa3djES5g |
| Krator Biomes C–G (was E–N) | https://claude.ai/artifact/MJz7qQZBcCPek7NyaioWNL |
| Krator Biomes G–N (was N–R) | https://claude.ai/artifact/XsLyGhXkZH62ac15Lg5fiC |
| Krator Biomes N–R (was R–X) | https://claude.ai/artifact/4qCUwBddE97YsdgBHPpthr |
| Krator Biomes R–S (new, private) | https://claude.ai/artifact/YKtvAanuqrEH3ZW2AhQie1 |
| Krator Biomes S–X (new, private) | https://claude.ai/artifact/Cs4gLyiqdKfmL1oFkvSTx4 |
| Krator Objects | https://claude.ai/artifact/JEtGhA4yWuXUhKfs8Sd2P8 |

The three new ones are private until the owner shares them from their Share menus. Built from `main`'s pages
(`build_gallery.py --no-build`), then the split with the twelve URLs in this order:

```
python3 gallery/split_site.py --alpha --alone "biome,throne,korona=Krator Biomes" --alone "objects=Krator Objects" --urls "https://claude.ai/artifact/UhTfQ2kioZEbrzZR1agHv9,https://claude.ai/artifact/3Q5T4Pswhnf1Hx51xDRV3z,https://claude.ai/artifact/SGLsybd5LJJB6DySmToPKM,https://claude.ai/artifact/7s7dsXbECz92WU21LDhgjF,https://claude.ai/artifact/WYgbXMTwc2VjzgDxM5U9qX,https://claude.ai/artifact/CaKSU16sowMsexa3djES5g,https://claude.ai/artifact/MJz7qQZBcCPek7NyaioWNL,https://claude.ai/artifact/XsLyGhXkZH62ac15Lg5fiC,https://claude.ai/artifact/4qCUwBddE97YsdgBHPpthr,https://claude.ai/artifact/YKtvAanuqrEH3ZW2AhQie1,https://claude.ai/artifact/Cs4gLyiqdKfmL1oFkvSTx4,https://claude.ai/artifact/JEtGhA4yWuXUhKfs8Sd2P8"
```

**How it was published, part by part, uploading only what moved.** Each part was updated in place: the files the live part
lacked, those whose size differed, and those whose source changed since the last publish (`git diff 0e2f6649d HEAD -- '*/dist/*'`,
by basename) were uploaded in batches under 60 MB, the paths the part no longer holds nulled in the last batch, the new index
with every batch. A part's live file list comes from the Artifact tool's `list` with `scope: "files"`. The two nomad kits are
still over 16 MB a file (ash nomads 18.2 MB, desert nomads 16.2 MB), so A–H keeps their earlier live pages, as before.

**Pitfalls met.** (1) Pull every page the gallery copies, not only `dist/`: Girder's `girder.html`, Mav's Refuge's and Yuni's pages
sit at their build's root, and a pointer copied into the site is refused at publish ("does not begin with markup"); check the
site with `grep -l '^version https://git-lfs' gallery/site-*/worlds/*` before publishing. (2) The part count follows the pages:
pull first, split, then count the parts before creating any artifact (the pointer pages were small, so the first split made four
world parts and the real one five). (3) `build_gallery.py` takes no `--help`: run without `--no-build` it rebuilds every listed
build, here from texture pointers; read its docstring instead. (4) A part this conversation has not viewed refuses a publish until
it is read; read it first (`action: "read"`).

## Nine artifacts: the biomes by the alphabet (2026-11-09)

The owner (2026-11-09), after the biome rebuild landed on `main` (2d530d405): "Republish now. Split biomes into multiple
artifacts organized in alphabetical order if needed." The biome sections (Biomes, The Throne, Korona) are now four
artifacts by the alphabet, the objects one of their own, and the world parts were re-split round the new pages:

| Part | URL | Version |
|---|---|---|
| Krator Worlds A–H | https://claude.ai/artifact/UhTfQ2kioZEbrzZR1agHv9 | 103 |
| Krator Worlds H–N (was I–S) | https://claude.ai/artifact/3Q5T4Pswhnf1Hx51xDRV3z | 37 |
| Krator Worlds P–V | https://claude.ai/artifact/SGLsybd5LJJB6DySmToPKM | 29 |
| Krator Worlds X–Z (was V–Z) | https://claude.ai/artifact/7s7dsXbECz92WU21LDhgjF | 10 |
| Krator Biomes A–E (was Biomes and Objects) | https://claude.ai/artifact/CaKSU16sowMsexa3djES5g | 36 |
| Krator Biomes E–N (new, private) | https://claude.ai/artifact/MJz7qQZBcCPek7NyaioWNL | 6 |
| Krator Biomes N–R (new, private) | https://claude.ai/artifact/XsLyGhXkZH62ac15Lg5fiC | 6 |
| Krator Biomes R–X (new, private) | https://claude.ai/artifact/4qCUwBddE97YsdgBHPpthr | 4 |
| Krator Objects (new, private) | https://claude.ai/artifact/JEtGhA4yWuXUhKfs8Sd2P8 | 3 |

The four new ones are private until the owner shares them from their Share menus. The Throne Stations
(https://claude.ai/artifact/TJaH7TYHoZf4p56C1i5xcX, private) went to version 5 with all fourteen stations
(`build_throne.py`, no rebuild; the lava delta, the blast zone and the lee's penitentes are new there).

Built from `main`'s pages as they were (`build_gallery.py --no-build`; only Girder's slim hero page was made, by its
`MADE` command), then:

```
python3 gallery/split_site.py --alpha --alone "biome,throne,korona=Krator Biomes" --alone "objects=Krator Objects" --urls "https://claude.ai/artifact/UhTfQ2kioZEbrzZR1agHv9,https://claude.ai/artifact/3Q5T4Pswhnf1Hx51xDRV3z,https://claude.ai/artifact/SGLsybd5LJJB6DySmToPKM,https://claude.ai/artifact/7s7dsXbECz92WU21LDhgjF,https://claude.ai/artifact/CaKSU16sowMsexa3djES5g,https://claude.ai/artifact/MJz7qQZBcCPek7NyaioWNL,https://claude.ai/artifact/XsLyGhXkZH62ac15Lg5fiC,https://claude.ai/artifact/4qCUwBddE97YsdgBHPpthr,https://claude.ai/artifact/JEtGhA4yWuXUhKfs8Sd2P8"
```

`split_site.py` changes: `--alone` may be given more than once, each group a part (or parts) of its own after the world
parts; with `--alpha` a group over the cap is split by the alphabet like the world parts and titled by its range
(`<title> A–E`); `--urls` names every part's artifact in order, the world parts first, then the `--alone` parts. The world
parts' behaviour is unchanged. The ranges move as pages are added: rerun the split and republish every part whose pages
moved, with nulls for what it no longer holds.

`build_gallery.py` changes: `ENTRIES` lines for every station page of a listed biome build (a listed build's other pages
are never discovered) and for the new multi-page biome builds (abyssal-savannah, catch, copperglacier, cut, farside,
godthrone, hearths, highrift, nwouterwall, riftrim, swhighlands), all in the Biomes section, named
"<biome> · <station>" so a biome's stations sort together; the stale second Pinnacle Rock line removed; Voth's city page
and the Isle Demo are `ELSEWHERE` and `LINKED` (their cards open the Voth City Plan and the Isle Demo's own artifact,
https://claude.ai/artifact/8Gwe3uUG9Ex86Mp3YbHXEM, as the live indexes already did; the Voth catalog stays in the parts).
`crater-drylands-n.html` (a copy of station 1 under its new name) is not listed.

Left as they were: `kits/ash-nomads` (19.0 MB) and `kits/desert-nomads` (16.9 MB) are over the 16 MiB a file now, so
Krator Worlds A–H keeps their earlier live pages (15.7 and 14.4 MB); slim them or move their textures to packs before the
next publish. Each part holds 117 to 238 MiB. Publishing: a call per 60 MB batch, the first call to an existing part
nulling every old path, so no version held old and new at once.
## The Krator System in the top list (2026-10-26)

The owner (2026-10-26): the Krator System, the giant, its seven moons, Krator and the broken station with their astronomy and a 3D
orrery, is in every part's top list beside the scale model and the tongues (a reference page, not a world: no card). Its own
artifact, https://claude.ai/artifact/5zNpcvRQR1h8Ax7yaTeB49 (private until shared from its Share menu); its source is
`gallery/krator-system/` (`python3 build.py` writes `dist/krator-system.html`). `index.template.html` has the button; every
part's live index was edited in place the same day, no page changed (the biome pages wait for the biome rebuild's final pass).

## Cards for builds in their own artifacts (2026-10-20)

The owner (2026-10-20): a build published as its own artifact gets a card in the parts like any other, under its letter in
its section, that opens its artifact (a new tab), not a link in the list at the top. `LINKED` in `build_gallery.py`
names them (the Eternian kit under Building kits, in A–H; Longsong under Settlements, in I–S), and the Throne's eleven
stations are a section of their own, **The Throne**, a card each in station order ("Throne 1 · the plume's edge"), every
one opening the Throne Stations artifact. **Korona**'s six stations are a section of their own too (section key
`korona` in their `ENTRIES` lines). A card for another artifact carries `href` and weighs nothing in `split_site.py`;
both new sections go to Krator Biomes and Objects with `--alone`. The top list keeps the scale model, the tongues, the
two labs, the Ancients and the other parts. Published the same day by editing the live indexes in place: A–H version 91,
I–S 26, S–Z 15, Biomes and Objects 24.

## Five artifacts: S-Z split in two (2026-10-23)

Krator Worlds S-Z could not be shared ("couldn't be reviewed for public sharing", at about 235 MiB), so it is two artifacts now:

- **Krator Worlds P-V**: https://claude.ai/artifact/SGLsybd5LJJB6DySmToPKM (Pylon, Scyvoi, Shade, Talia, Verge, Voth; the old S-Z URL)
- **Krator Worlds V-Z**: https://claude.ai/artifact/7s7dsXbECz92WU21LDhgjF (Voth buildings, Xanadu buildings, Ys, Yuni, Yuni buildings, Zeijani)

Both are private until shared from their Share menus. The four indexes link to each other under these titles, and every live index
was re-sorted alphabetically the same day (Throne stations by `order`). `split_site.py --urls` takes the parts in order, so the
next full split needs the new URL list; the A-H, I-S and Biomes URLs are unchanged.

Voth's city page (`settlements/voth/dist/voth-city.html`, 11.9 MB) is what made Krator Worlds P-V fail the sharing review (2026-10-23;
P-V passed once it was out, and the other parts passed without it). It is its own artifact, https://claude.ai/artifact/1W4BzV1Ss4VPUhcWG6zfsy
(private until shared; it may fail the same review), and P-V's Voth card opens it (`href` in the live index). `build_gallery.py`
is not changed yet: a rebuild would put the card back on `worlds/voth.html`, so add Voth to `LINKED` and `ELSEWHERE` first (the
Voth catalog sheet, `voth-catalog`, shares the build folder and stays in the part).

## Beast Riders kit (2026-10-23)

The kit (`kits/beast-riders`, ENTRIES line under Building kits, tagged new) is in Krator Worlds A–H: the live index lists it and
`worlds/beast-riders.html` is the current 13.3 MB page (`main` at 7084bbea7's rebuild); no new publish was needed.

## The north basin's three biomes (2026-10-23)

n semiarid (`biomes/nsemiarid`, "Northern semiarid steppe") and its two overlays, the dam basins (`biomes/dambasins`,
its old port station, slug `dambasins`, with its pack `port.tex.port.js`) and the scablands (`biomes/scablands`, the
coulee, slug `scablands`), have `ENTRIES` lines under Biomes, tagged new. Published to Krator Biomes and Objects as
version 25 (`main` at 80d7f17a, the scablands' page with its own title): the live index edited in place (three cards)
and the three pages bundled by `build_gallery.bundle()` alone, no full rebuild. The artifact holds about 196 MiB.

## Four artifacts, the worlds by the alphabet (2026-10-16)

The owner (2026-10-16): the world parts are split alphabetically and titled by their range. Today:

- **Krator Worlds A–H**: https://claude.ai/artifact/UhTfQ2kioZEbrzZR1agHv9 (was "Krator Worlds"; anyone with the link)
- **Krator Worlds I–S**: https://claude.ai/artifact/3Q5T4Pswhnf1Hx51xDRV3z (was "Krator Worlds II")
- **Krator Worlds V–Z**: https://claude.ai/artifact/SGLsybd5LJJB6DySmToPKM (new 2026-10-16; private until shared from its page)
- **Krator Biomes and Objects**: https://claude.ai/artifact/CaKSU16sowMsexa3djES5g (the biomes and objects on their own)

One artifact version holds 256 MiB and no file over 16 MiB (build.py writes no file over 15 MB,
`tools/textures/matlib_pack.py` PART_LIMIT). After `build_gallery.py`:

```
python3 gallery/split_site.py --alpha --alone "biome,throne,korona,objects=Krator Biomes and Objects"   --urls "https://claude.ai/artifact/UhTfQ2kioZEbrzZR1agHv9,https://claude.ai/artifact/3Q5T4Pswhnf1Hx51xDRV3z,https://claude.ai/artifact/SGLsybd5LJJB6DySmToPKM"   --link "Krator Biomes and Objects=https://claude.ai/artifact/CaKSU16sowMsexa3djES5g"
```

`--alpha` sorts the world and kit pages by name (a leading "The" or "A" ignored), fills as few parts as fit under 250 MB,
each an even share, and titles each by its first and last letter. A part keeps its own copy of every pack its pages load
(a pack two parts share is in both). `--urls` gives the parts' artifacts in order; each index links to the others under
their range titles. **A range moves when pages are added**: the URLs stay in order (A… first), so republish every part
whose pages changed, with nulls for the files it no longer holds.

Publishing a re-split, learned 2026-10-16:
- copies between artifacts (`files` {artifact, path}) count toward a call's 64 MB, and a version's 256 MiB counts the files
  it keeps: an artifact near the cap must drop files before it takes new ones;
- when two parts each hold packs the other needs, stage the packs in a part with room first, then update each part
  (copies first, nulls with them), then remove the staged copies;
- an HTML page cannot be copied between artifacts: download it (read with a `path`) and upload it.

`worlds/voth.html` (the Voth city plan, 19.3 MB) is over the 16 MB per-file cap: Krator Worlds V–Z carries the live
2026-10-15 copy (11.9 MB) until the page is slimmed or its pack moved beside it.

## Tongues of Krator link (2026-10-15)

`index.template.html` links the Tongues of Krator artifact (https://claude.ai/artifact/FFEn2MEBPxMgqPJkcV6sNt, the
page `lore/tongues-of-krator.html`) under the Scale Model. Only Krator Worlds' index was republished with it (version
75); Krator Worlds II and Krator Biomes and Objects pick it up at their next rebuild.

**New URL (2026-10-23).** The tongues page (with Eternian, its dialects and Yusar, and Matok) is now
https://claude.ai/artifact/GRxH5C6uTvaJmXeFg5wiya; the old artifact (FFEn2MEBPxMgqPJkcV6sNt) is left as it was. The
template points at the new one, and every part's live index was edited in place to it (A-H v95, I-S v28, P-V v21, V-Z v3,
Biomes and Objects v28). Republish the tongues page to the new URL from now on.

## Character lab links (2026-10-16)

`index.template.html` links the two labs of `core/charactermodels` after the Throne: the Cosmetic Lab
(https://claude.ai/artifact/VaNLVcaDZaYHAHpEgxKsSw) and the Animation Lab (https://claude.ai/artifact/WStXx16aNHT63stCoz331x).
The therian heads (the coyote, cat, lion, rat, monkey and bird of `core/charactermodels/tools/heads.py` and
`therian.py`, 2026-11-02) have no room in the Cosmetic Lab's 256 MB, so they are a lab of their own, "Cosmetic Lab:
therian heads" (https://claude.ai/artifact/S2nPEgRriRyjzCxbecqMeY, private): the same page with the two bodies, their
clips and default dress, and the six heads and their tails (`tools/tails.py`) as Body mods chips (the chips of the other items show names only: their
pieces and thumbnails are not there). Publish the heads' pieces there, not to the main lab.
They stay their own artifacts (each loads about 240 MB of pieces beside its page) and are not built by
`build_gallery.py` (core/ is not discovered). They were published private: a gallery viewer opens them only once the
owner shares them (each page's Share menu). Only Krator Worlds A–H's index was republished with the two links (version 86, the
published index edited in place); the other parts pick them up at their next rebuild.

## Update it

```
python3 gallery/build_gallery.py        # rebuilds every listed build, then writes gallery/site/
```

Then ask Claude to republish `gallery/site/index.html` to the URL above, with
every file in `gallery/site/worlds/` attached. One publish carries at most
64 MB; the site is larger than that, so publish it in two or more calls to the same
URL (files a call leaves out are kept, so later calls only need the rest). `gallery/site/` is not committed.

To add a world, add a line to `ENTRIES` in `build_gallery.py`. The page itself
is `index.template.html`; the script fills in the entry list.

A new build is listed even before it has a line (2026-10-07): a build in `settlements/`, `openworld/`, `biomes/` or
`kits/` with no page in `ENTRIES` gets its pages listed, tagged new. One page joins its kind's section; several make
a section of their own after it, named from the pages' `<title>`s and
described by the first paragraph of the build's `README.md` or `INDEX.md`. An `ENTRIES` line replaces all of that
(section, name, blurb); `UNLISTED` keeps a build out; `--no-discover` lists `ENTRIES` only. Builds that already have
a page listed are never extended, so pages left out of a listed build (Iziz's `w-a`, the Port's `lb*`) stay out.

Each section is in alphabetical order by name, a leading "The" or "A" ignored, whatever the order of `ENTRIES`.
The Ancients kit's pages (`kits/ancients/`, but not its arcologies) are the section `ancients`, "Ancient city kits".

## Longsong: its own artifact (2026-10-20)

Longsong (`settlements/longsong`) is published as its own artifact, https://claude.ai/artifact/H8dwc8PQetUMZBHo5NkJUY,
and Krator Worlds I–S lists it under Settlements as a card that opens it (`LINKED`, 2026-10-20; it was a link at the top). It is about 69 MB:
the page, its four texture packs (Longsong's two, the Oidong kit's, and since 2026-10-20 the Xanadu kit's for the valley's
villages) and the dressed people's pieces (`dist/kchar/`, 52 files, 47 MB), and Krator Worlds
I-S, where it would sort, was at 245 MiB (the owner chose its own artifact over a re-split into four parts). `ELSEWHERE`
keeps it out of the parts. To update it: `python3 build.py` in the build, then publish `dist/longsong.html` to that
URL with `longsong.tex.*.js` and `kchar/*` beside it (two calls: the female body's pieces with the page, the male's
after). It was published private: a gallery viewer opens it only once the owner shares it (the page's Share menu).
Version 3 (2026-10-20, `main` at 8f640f72): the interiors' second pass, the crowd, the villages on the Xanadu kit with
their squares; the page and its four packs in one call (`kchar/` unchanged, kept from the last version).
Version 4 (2026-10-20, `main` at 0724d383): the rooms walked round their furniture and up their flights, the courts'
galleries, the festival's four-week cycle, the farm year, the herds' gait, the villages' pens, corrals, dairies and
turning windmills; the page alone (its packs and `kchar/` unchanged). The Xanadu kit's two pages went with it, each with
the kit's new pack: Krator Worlds S–Z version 13 (`worlds/xanadu-kit.html`) and A–H version 89 (`worlds/erewhon.html`),
bundled by `build_gallery.bundle()` alone (no full gallery rebuild), their indexes unchanged.

## The Eternian kit: its own artifact (2026-10-20)

The Eternian kit (`kits/eternian`) is published as its own artifact, https://claude.ai/artifact/VahvUzsCKyDZjtoZBu5Txu,
and Krator Worlds A–H lists it under Building kits as a card that opens it (`LINKED`, 2026-10-20; it was briefly a link at the top). It is about 24 MB (the page
and its two library packs), and Krator Worlds A–H, where it would sort, held about 232 MiB. `ELSEWHERE` keeps it out of
the parts. To update: `python3 build.py` in the build, then publish `dist/eternian.html` to that URL with
`eternian.tex.eternian.js` and `eternian.tex.eternian-2.js` beside it (one call). Published private: a gallery viewer
opens it only once the owner shares it (the page's Share menu).
Version 1 (2026-10-20, `main` at 75cc2b140). The same day the four parts' live indexes were edited in place for the link
(A–H version 90, I–S 25, S–Z 14, Biomes and Objects 23) and their Ancients line now counts 63 pages. The Ancients and the
Port went to version 5 (three calls, every page and both packs from `main` at 75cc2b140): the Sanctum (`arc-sanctum`) and
Plymouth and Arcoindian I as the Eternal State keeps them (`arc-kept`) added under Arcologies, Plymouth's and Arcoindian
I's quality pass, the shared pack with the Sanctum's sets (7.9 MB).

Republished 2026-10-22 (`main` at 900be3137): the Eternian kit's artifact version 2 (the page alone: the frontier fort and
the catalog's glaive rack and bunk; its packs unchanged), and The Ancients and the Port version 6 (the index, the
redrawn Sanctum `arc-sanctum`, and the Podium `arc-podium`, the first Sanctum set aside as its own arcology; 64 pages).
The four parts' live indexes still say 63 pages for the Ancients; `index.template.html` says 64 for their next rebuild.

The Ancients and the Port version 7 (2026-10-22, `main` at bfb103b0d): the Sanctum with the Six Ministries on its podium's
corners, twelve garden courts and the podium lined with heads; the index and `worlds/arc-sanctum.html` alone.

## The Throne: its own artifact (2026-10-07)

The Throne's eleven stations (`biomes/throne`) are published as their own artifact, https://claude.ai/artifact/TJaH7TYHoZf4p56C1i5xcX ("The Throne
Stations"), which the Krator Worlds index links to under the scale model. Together they are too big for this one: an
artifact version holds at most 256 MB, and Krator Worlds was about 230 MB.

`build_gallery.py` lists the Throne in `ELSEWHERE`: it leaves it out of `gallery/site/` and keeps it in any other
`--out` site (the LAN host's).

To update it:

```
python3 gallery/build_throne.py --build     # rebuilds the eleven stations, writes gallery/throne-site/
```

Then publish to the URL above:
- `gallery/throne-site/index.html` as the page;
- every file in `gallery/throne-site/worlds/` attached: eleven pages of 0.35 to 0.52 MB, and the shared library maps
  `throne.tex.throne.js` (13.7 MB) and `throne.tex.hyperjungle.js` (3.0 MB), about 20 MB in one call.

The pages load the maps through `<script src>` tags. Without them a station runs on its procedural maps and says so on
the console.

## The Ancients and the Port: their own artifact (2026-10-07)

The Ancients kit's pages (the city kits and the arcologies, `kits/ancients`) and the Ancient Port (`kits/port`)
are published as their own artifact, https://claude.ai/artifact/As2ZG7F8ee3Dx4Dr87FkR1 ("The Ancients and the Port":
61 pages, 103 MB with their two shared library packs), which the Krator Worlds index links to under the Throne. With them
Krator Worlds hit the artifact's 256 MiB a version once Locus and Mungo took the material library.

`build_gallery.py` lists both builds in `ELSEWHERE`: it leaves their `ENTRIES` lines out of `gallery/site/` (and does not
build them for it) and keeps them in any other `--out` site (the LAN host's). Their names, blurbs and sections stay in
`ENTRIES`. To update:

```
python3 gallery/build_ancients.py --build     # rebuilds kits/ancients and kits/port, writes gallery/ancients-site/
```

Then publish `gallery/ancients-site/index.html` to the URL above with every file in `gallery/ancients-site/worlds/`, in
two calls of under 64 MB (the shared packs `ancients.tex.ancients.js` and `port.tex.port.js` go in the first). The
artifact is private until shared from its page's Share menu.

## Girder Hero (MADE)

`worlds/girder-hero.html` is in `ENTRIES` again (2026-10-07). Its page is not one a `build.py` writes: `MADE` in
`build_gallery.py` names the command that makes it (`build_hero.py --slim --out hero/dist/girder-hero.html`, run in
`settlements/girder`; `hero/dist/` is not committed). A full rebuild had dropped the card because the line was missing.

## Published (2026-10-02)

Rebuilt with the Ys kit sheet, the Ys mockup and the nwbay biome added to `ENTRIES` (102 pages, 135.4 MB) and
republished to the URL above as version 36 (103 files, every page current with `main` at ff6252ed; this also
closes the 2026-10-01 item below). The publish went in three calls of under 64 MB to the same URL; files left
out of a call are kept. `gallery/site/` is a build output and is not committed; `python3 gallery/build_gallery.py
--build-missing` remakes it in about a minute.

Version 37 (2026-10-02): `worlds/iziz.html` replaced with the city on the world clock (Run time / Hold time in the
toolbar, `core/clock`), from `main` at ce6fb1ea. The index and every other page are as in version 36.

Version 38 (2026-10-02): a "Krator Scale Model" section with a link to the scale model artifact added under the header
(`index.template.html`); only the index page was republished.

Version 39 (2026-10-03): `worlds/girder.html` replaced with Girder on the material library (library textures with
the tiling break-up, leaf and flower cards, the fruit stalls, tone mapping and contact shading; `?mat=proc` shows
the old look), from `main` at 01f78aa3, with the index regenerated (Girder now 6.3 MB). Every other page is as in
version 36 to 38.

Version 40 (2026-10-05): `worlds/girder.html` replaced with Girder dressed in the full Beast Rider texture set (detail maps on the
furniture and mounts, the village dressing families, the extra cards; 12.2 MB), from branch `claude/beast-rider-textures` at d4f6c391,
with the index's Girder entry updated (size, blurb). Every other page is as in version 39. The Material Demo Kit
(https://claude.ai/artifact/PiddSxzJWKzfzRu9nycrXL) was republished the same day with the 2026-10-05 sets (version 6).

Version 41 (2026-10-05): `worlds/girder.html` replaced with Girder Hero (play as Styv, talk to Phil in the Assembly Hall;
`settlements/girder/hero/README.md`), from `main` at 5dc478e2, built with `build_hero.py --models-url girder-` because the
embedded page (20.5 MB) is over the 16 MB per-file limit: the page (12.4 MB) fetches `worlds/girder-styv.glb.txt` and
`worlds/girder-phil.glb.txt` (base64; `.glb` is not a served type). The index's Girder entry was updated (blurb, 20.0 MB,
source). `build_gallery.py` still lists plain `girder.html`; a full rebuild would put the plain page back.
That version failed in the gallery ("hero: styv: Failed to fetch"): the gallery's frame cannot fetch files published
beside a page.

Version 42 (2026-10-05): Girder Hero as its own card. `worlds/girder.html` is plain Girder again (the page committed on
`main`, 12.3 MB); a new "Girder · Hero" entry after it opens `worlds/girder-hero.html`, built from `main` at df74443b with
`build_hero.py --slim` (the models slimmed and embedded, 15.0 MB). `worlds/girder-styv.glb.txt` and
`worlds/girder-phil.glb.txt` were removed. The hero entry is not in `build_gallery.py`'s `ENTRIES` (it needs the
`--slim` build); a full rebuild leaves it out, so republish it by hand as above.

Version 43 (2026-10-05): `worlds/girder-hero.html` replaced (`main` at 0989ccf2). Version 42's page still failed in the
gallery ("Failed to fetch"): GLTFLoader fetched the models' embedded textures as blob: URLs and the gallery's frame
blocks fetch. The hero now loads them as data: images through an <img>. Checked headless under `connect-src 'none'`.

Version 44 (2026-10-05): `worlds/girder.html` and `worlds/girder-hero.html` replaced from `main` at 6728d4f6: Girder's walk
graph corrected against its walk solids (the villagers walk the galleries inside the columns), and the hero's cast and
dialogue read from `settlements/girder/hero/cast.json`. Index sizes 12.4 and 15.0 MB.

## Open (2026-10-01) — closed by the 2026-10-02 republish

The published gallery predates the 2026-10-01 known-issues sweep merged to `main` (`ed2e893`): every build changed
(LOD, night lighting, Locus bridges/paddies/grid, Yuni interiors and caravans, Abyss kit fixes, materials and
vendoring). `gallery/site/` was rebuilt (98 pages, 118.9 MB) but not republished. Republish it to the URL above.

Version 45 (2026-10-05): `worlds/ys.html` added, the Ys city at the close of phase 3 (the drowned and reclaimed Ancient
hosts with their grown pods, the bridge graph, the harbours, the river, the north-west bay biome, the foreign quarter,
the building editor), with `worlds/ys-kit.html` and `worlds/ys-mock.html` replaced by their current builds and the index
regenerated (Ys 5.9 MB), from `main` at a7f371b6. Every other page is as in version 44. One publish call.

Version 46 (2026-10-05): `worlds/mungo.html` added (Mungo, the reed-lake trade village on `core/simulation`) and
`worlds/motor-vehicles.html` (the Motor Vehicles kit, the Geomancers' dune buggy), with the index regenerated, from
`main` at 199cfdfe. Every other page is as in version 45: Locus (now on the shared core, with its buggy park), the
Locus and Eastern Abyssal kits, Reed Lake (Reed's Local), Shade (its life on `core/simulation`), the catalog, the
interiors and the eastern-abyss biome changed on `main` too and were not republished. One publish call.

Version 47 (2026-10-05): `worlds/yuni.html`, `worlds/yuni-kit.html` and `worlds/yuni-plants.html` replaced with Yuni on
the material library (24 families, the interiors included), the world clock (held; Run time) and the minimap (M), 7.3 MB
each; `worlds/krator-catalog.html` replaced with the catalog's 1520 pieces (Yuni's six interiors pieces re-harvested). From
`main` at 23ef6be7, with the index regenerated (Yuni's blurb and size, the catalog's count). Every other page is as in
version 46. One publish call.

Version 48 (2026-10-05): `worlds/mavs-refuge.html` replaced with Mav's Refuge's interiors (every lot, level room and hut
planned and furnished, kept as data with the bake inlined; real windows; interior lamps and hearths), 3.2 MB, from `main`
at b64cf395. The index changes only Mav's card (blurb and size). Every other page is as in version 47. One publish call.

Version 49 (2026-10-05): `worlds/verge.html` added (Verge, the Yuni-culture city on the abyss's rim, 2.7 MB) and
`worlds/little-demo.html` (the eastern desert at 1:1 with the biome kits' flora and its highways, 4.8 MB), with the index
regenerated. The Little Demo's six settlement tiles are not in the gallery (the frame blocks fetch): there the world runs
without its towns, and its own artifact carries them. Every other page is as in version 48. One publish call.

Version 50 (2026-10-05): `worlds/iziz-mechs.html` added (Iziz war-walkers: the Mechs kit, ten animated Iziz mechs and the
Supply Train Castra, 1.6 MB), with the index regenerated, from `main` at 8d8bf38d. Every other page is as in version 49.
One publish call.

Version 51 (2026-10-06): `worlds/ebadlands.html` added (the eastern badlands biome kit, 3.6 MB: sulphur flats, painted
badlands, a Zion canyon with a hanging-garden ruin, pine and spruce-fir to the ice; the library textures; trees as variants),
`worlds/krator-catalog.html` (1526 pieces: the badlands fruit) and `worlds/little-demo.html` (the badlands kit's flora on
the 'e badlands' overlay), with the index regenerated, from `main` after 8cf1c981. Every other page is as in version 50.
One publish call.

Version 52 (2026-10-06): `worlds/yuni.html`, `worlds/yuni-kit.html` and `worlds/yuni-plants.html` replaced with Yuni's
wild valley planted by the eastern badlands kit, its Zion side (oak, maple, cottonwood galleries, pine on the walls, hanging
gardens on the butte), 7.4 MB each, from `main` at 8ef7ea7d, with the index's Yuni entry updated (blurb, sizes). The live
index (version 51, published by another session after 1d088377) was merged: every other entry is as it was. One publish call.
Version 53 (2026-10-06): `worlds/nwbay.html` replaced with the north-west bay fixed and extended (the inside-out karst stacks
turned right way out; a tsingy of knife-edged fins with spinewands and rock bottles, a tiankeng with traveller's fans, two
cenotes, avenue baobabs; hero trees as six grown variants per species), 0.3 MB, from `main` at cf3e2206. The live index
(version 52) was kept: only the North-west bay card changed (blurb, "new"). One publish call.

Version 54 (2026-10-06): `worlds/iziz-mechs.html` replaced with the Mechs kit and its eleventh mech, the Talpa (an Ancient
tunnel borer with a rotary polybolos and crescent vanes, a rider in a saddle on its back), 1.6 MB, from `main` at 389f79c8.
The live index (version 53) was kept: only the Iziz war-walkers card changed (blurb, size). One publish call.
Version 55 (2026-10-06): `worlds/crater-drylands.html` added (the crater drylands biome kit, 3.2 MB: the fire mosaic in the
Throne's rain shadow, char, the superbloom, regrowth and old scrub from the kit's own fire model; prism mallees, pyre pillars,
frill-trees; granite kopjes; the library textures), from `main` at a2547d72. The live index (version 54) was kept: only the
Crater drylands card was added. One publish call.
Version 56 (2026-10-06): `worlds/scyvoi.html` added (the Scyvoi kit, 11.8 MB: five small and five large tents, the chief's great tent
and carved vardo, the shaman's lodge, smithy and supply tents, all furnished with a cut-away; salamanders, chariots and carts,
tethering; the Baelu fire redoubt) and `worlds/krator-catalog.html` replaced (1635 pieces: the Scyvoi furniture culture), from
`main` at 34d77bca. The live index (version 55) was kept: the Scyvoi card was added and the Master catalog card updated. One publish call.
Version 57 (2026-10-06): `worlds/crater-drylands.html` replaced with the crater drylands' live fire (F, then click, or the view
"A wildfire running": the fire runs downwind through the old fuel, burns the scrub away and leaves char and smoke), 3.3 MB, from
`main` at 843864e1. The live index (version 56) was kept: only the Crater drylands card changed (blurb, size). One publish call.
Version 58 (2026-10-06): `worlds/fauna.html` added (the Fauna kit, 0.5 MB: 48 species, every animal of Krator gathered and
tagged by biome, diet, temperament, traits, yields and life), `worlds/scyvoi.html` replaced (goats from the fauna kit, the
hidemaker's tent) and `worlds/krator-catalog.html` replaced (the Scyvoi tanning pieces), from `main` at the fauna kit merge.
The live index (version 57) was kept: the Fauna card was added and the Scyvoi card's blurb updated. One publish call.
Version 59 (2026-10-06): `worlds/shighlands.html` added (the southern highlands biome kit, 0.2 MB: the spiral biome, a cloud forest
above the cloud sea and a paramo of giant rosettes, every plant a spiral turning the same way), from `main` at the southern
highlands merge (1a34da92). The live index (version 58) was kept: only the Southern highlands card was added. One publish call.
Version 60 (2026-10-06): `worlds/fauna.html` (0.7 MB) and `worlds/scyvoi.html` (12.1 MB) replaced with the fauna quality pass
(every species reviewed and refined, surfaces on their own material families, better fur and skin maps), from `main` at ec5eb622.
The live index (version 59, the southern highlands) was kept: only the Fauna and Scyvoi cards' sizes changed. One publish call.
Version 61 (2026-10-06): `worlds/ehighlands.html` added (the eastern highlands biome kit, 1.5 MB: the cushion plateau in thin air,
everything growing toward the giant; poured cushions and the Mother Cushion, woolbacks, thorn cushions, vigil spikes, ragbark gullies, glass
towers, a cushion bog, a frozen tarn and a geyser field; ten library textures), from `main` at 10e85603. The live index (version 60) was
kept: only the Eastern highlands card was added. One publish call.
Version 62 (2026-10-06): `worlds/noahs-regret.html` added (Noah's Regret, 5.8 MB: the Ancient floating harbour aground on the
Ring Sea's south shore, Bloody Ruephus's pirate base; ring hull, flooded holds, four decks of cabins, the atrium, bridge, dining and engine
rooms, the Ancient deck buildings, all furnished, with a deck cut-away), from `main` at the Noah's Regret merge. The live index (version 61)
was kept: only the Noah's Regret card was added, after Ys. One publish call.
Version 63 (2026-10-07): `worlds/noahs-regret.html` replaced (5.9 MB: the catamaran, two hulls joined at the bow with the harbour
open astern, the liner mole and finger piers, terraced sterns, twin engine rooms, two crew messes, the greenhouse, fifteen ship's rooms;
the forecourt plaza, terraces and grand stair up to the bridge house with the bridge on top) and `worlds/ancients-interiors.html` added
(the Ancients interiors kit, 1.4 MB: fourteen ship's halls in two dresses, the ship's rooms and cabins, every room audited), from `main`
at 29f93c3. The live index (version 62) was kept: the Noah's Regret card updated (blurb, size) and the Ancients interiors card added after
the Interiors walk-through. The Master catalog card (now 1655 pieces) was not touched. One publish call.
Version 64 (2026-10-07): the index gained a "The Throne" link under the scale model, to the Throne's own artifact
(https://claude.ai/artifact/TJaH7TYHoZf4p56C1i5xcX, version 1: the eleven stations and their shared library maps, 20.3 MB,
from `main` at 3b5eec20 with the sidecar build). The index was edited from the live version 63, so its sections and
cards are as they were. No world page changed. One publish call.
Version 65 (2026-10-07): `worlds/motor-vehicles.html` replaced (0.7 MB: five vehicles of five cultures, the Geomancer
buggy, the Republic salvage crawler, the Izani six-wheeler, the abyssal caravan truck and the Post-Apoc tracked hab,
textured from the library, tracks that run), packaged with `build_gallery.bundle()`, from `main` at d6c83a43 rebuilt
(the committed page was stale against the catalog core). The live index (version 64) was kept: only the Motor
Vehicles card changed (blurb, size). One publish call. **Not replaced, for the artifact's 256 MiB a version (about
245 MB used before this):** Locus, Locus buildings and Eastern Abyssal buildings (now 13.7 MB each: Locus inlines its
library maps, about 35 MB more for the three) and Mungo (3.2 MB plus 19.7 MB of sidecars, about 20 MB more). The
live copies are the version-46 builds (untextured; their buggy is the first one). Room for them needs pages
dropped or slimmed, or Locus on sidecars (its three pages would share one set of maps).
Version 66 (2026-10-07): the Ancients and the Port moved out to their own artifact (above): their 61 cards and pages
removed, and a link section under the Throne added (`index.template.html` too). Girder Hero's card is back (its page,
16.0 MB, rebuilt with `build_hero.py --slim` from `main` at ec33b8dc), and Locus, Locus buildings and Eastern Abyssal
buildings replaced with their current builds (13.1 MB each: Locus on the material library). The index was edited from
the live version 65. Version 67: Mungo replaced (3.0 MB and its three sidecars, `mungo.tex.*.js`, 21.8 MB in all; a card's
size now counts the sidecars a page loads). The artifact is about 208 MB.
Version 68 (2026-10-07): `worlds/desert-nomads.html` (8.4 MB) and `worlds/ash-nomads.html` (8.9 MB) added (the nomad split:
the Desert Nomads' goat-hair, caidal, square and Tuareg tents, sheikh, seer and hookah tents, camels, horses and lizards; the Ash
Nomads' blue-led spire and dome tents, the chieftain's five-spired tent, the assembly under the gas giant emblem, beetles and
millipedes), `worlds/scyvoi.html` replaced (13.3 MB: Tibetan appliqué tents and halls, the shaman's ger, the cartwright's tent, bison
and cattle), `worlds/fauna.html` (0.8 MB: 51 species) and `worlds/krator-catalog.html` (1.6 MB: 1932 pieces, the Ash Nomads, the
desert nomads' pieces, training furniture) replaced, from `main` at b5badc0c. The live index (version 67) was kept: the two cards
added after Scyvoi, the Scyvoi, Fauna and Master catalog cards updated. One publish call; about 228 MB.
Version 69 (2026-10-10): `worlds/geyser.html` added (the geyser basin, `biomes/geyser`: 0.4 MB and its two sidecars,
`geyser.tex.geyser.js` and `geyser.tex.hyperjungle.js`, 6.2 MB in all), from `main` at 4c1a53d9. The live index (version 68)
was kept, its card added after the Eastern highlands. One publish call. The Voth item below is still pending.
Pending (2026-10-14, the owner): the first Voth (`voth.html`, now `archive/voth-first/`) is retired from the gallery, and the
city plan on `core/city` (`settlements/voth/dist/voth-city.html`) is now simply "Voth", under the old slug
(`worlds/voth.html`, so links keep working). `ENTRIES` says so; it goes out with the next gallery rebuild: the index
(the live one's Voth card retitled and re-described, no second Voth card) and the one page, in one call.

Rebuilt 2026-10-15 from `main` at 058a5740 (the Roketstad, Verge, Godot viewer and hung-cloths merges, 26 builds rebuilt):
all three parts republished with every page that differed from the live copy. Krator Worlds version 78 (three calls; Fauna,
Highlands and Roketstad moved out to II, Girder, Girder · Hero, Scyvoi and Screamer furniture moved in), Krator Worlds II
version 9 (three calls), Krator Biomes and Objects version 5 (two calls). This also shipped the pending Voth item above:
`worlds/voth.html` is the `core/city` plan, its card retitled "Voth". Krator Worlds II is private (owner only) while the
other two are anyone-with-the-link: share it from its page's Share menu for its link to open for others.

Rebuilt 2026-10-16 from `main` at d010d53b (the Lizardmen kit, the Voth citadel and interiors merges): every page that
differed from the live copy republished. Krator Worlds version 81 (three calls: `worlds/lizardmen.html` and its two packs
added, Fauna moved in from II, Ash Nomads moved out to II), Krator Worlds II version 11 (two calls), Krator Biomes and
Objects version 7 (two calls). **Pending: `worlds/voth.html`** (`settlements/voth/dist/voth-city.html`) is now 19.3 MB, over
the artifact's 16 MB per-file cap, so Krator Worlds keeps its 2026-10-15 copy (11.9 MB) until the Voth page is slimmed or
its pack moved beside it (`tools/textures/matlib_pack.py`); its card was regenerated with the new blurb and size.

Version 8 of Krator Biomes and Objects (2026-10-16): `worlds/hyperjungle.html` replaced (3.7 MB, from `main` at 952944c9:
hero limbs and young trunks on their own species' bark, the plant-naming inspector, the brook as water). The live index
(version 7) was kept unchanged. One publish call.

Rebuilt 2026-10-16 from `main` at 9ee3373c (the isle demo merge): **Krator Biomes and Objects version 9** (one call):
`worlds/ringisles.html` (the Ring Sea isles biome, `biomes/ringisles`) and its six packs added, the index regenerated with
its card; no other page republished (the rest differ from the live copies only by the link bar). The world parts that waited on a third artifact went out the same day (below).

Republished 2026-10-16 from `main` at aea22429, split alphabetically (the owner): Krator Worlds A–H version 85 (was
Krator Worlds), Krator Worlds I–S version 15 (was Krator Worlds II), Krator Worlds V–Z version 6 (new), Krator Biomes
and Objects version 11 (every page rebuilt with core/biome's name index, the new index). Every file checked against the
split by name and size. New in the gallery: the Islanders kit's trade buildings and mines, the Resources kit and the Isle
Demo open world (I–S), Ring Sea isles (Biomes and Objects).

Krator Worlds I–S version 16 (2026-10-18): the Pylon kit added (`worlds/pylon.html`, 1.9 MB, from `claude/vassal-kits` at
1e3177b4, the kit through P5, the governor's palace), its card in the live index (version 15's index with one entry added,
its `ENTRIES` line now in `build_gallery.py`). The page loads `worlds/iziz.tex.iziz.js`, which the part already carried
(the same size as the local pack). Every other file is as in version 15.

Republished 2026-10-18 from `main` at e6e5ce6c (`build_gallery.py --build-missing`, which only made `settlements/girder/hero/dist/girder-hero.html`; never a full rebuild on Windows, which changes bytes and fails on Xanadu). Discover listed six builds new to the gallery (Crops, Dhelv, Hook, Talia, Zeijani were new; Islanders was already live), so the ranges moved: V-Z is now **S-Z** (Shade moved in from I-S). Krator Worlds A-H version 87 (one call: Crops, Hook and its pack added; Dhelv, Fauna, nomads and others re-bundled), Krator Worlds I-S version 18 (two calls; Shade dropped; Resources, Islanders, Isle Demo, Post-Apoc, Pylon, Iziz, Ringisles pack re-bundled), Krator Worlds S-Z version 7 (one call, was V-Z; Talia, its pack and the Iziz pack added, Shade added), Krator Biomes and Objects version 13 (two calls; Ring Sea isles, Geyser and the pages that differ by the link bar). Pages were uploaded from `gallery/site-N/`; pages whose size matched the live copy were left out. `worlds/voth.html` in S-Z stays the live 11.9 MB copy (the new page is 19.3 MB, over the cap). Talia and Pylon: Pylon has an `ENTRIES` line, Talia (and Crops, Dhelv, Hook, Zeijani) are listed by discover only. Sharing was not changed (S-Z is still private).

Krator Biomes and Objects version 15 (2026-10-19): the Oidong Valley added (`worlds/oidong.html`, its card inserted into the live index) and `worlds/nhighlands.html` replaced (lichen birch bark, full host interface). Only the index, those two pages: one call. The live index was edited in place, so the other parts keep their old range titles (A-H, I-S, S-Z); a fresh `split_site.py` now gives A-H, H-R, R-Z. Roketstad (`settlements/highlands`) was not rebuilt.

Krator Worlds I–S version 19 (2026-10-19): Pylon through P7 (`worlds/pylon.html`, 2.0 MB, from `claude/vassal-kits`: the
catalog culture, nine furnished buildings, doors and panes for the black voids) and its pack sidecar
`worlds/iziz.tex.pylon.js` (1.1 MB); the card's blurb and size in the live index (version 18's index, one entry edited, as
in `build_gallery.py`). Versions 17 and 18 were published elsewhere and not logged here; 18 carried the P5 page with the
materials bind and its sidecar. Every other file is as in version 18.

Krator Worlds S–Z version 8 (2026-10-19): Talia through P7 (`worlds/talia.html`, 2.0 MB, from `claude/vassal-kits` at
3c3d5395: the trade, the University, the arts, the temple, the Gate of the Passes, the governor's palace, the catalog
culture and 64 furnished buildings, real doors and windows for the dark voids), and its card in the live index
(version 7's index, the Talia entry's blurb and size edited, as in `build_gallery.py`). `worlds/iziz.tex.talia.js` and
`worlds/iziz.tex.iziz.js` were already in the part at the local sizes and stay. Every other file is as in version 7.
Talia sorts under S–Z, not I–S: its first page went there with the split.

Krator Worlds I–S version 20 (2026-10-19): `worlds/iziz-mechs.html` replaced (1.6 MB, from `main` at af5ac54d: the Mechs
kit with six more Iziz mechs, seventeen in all: the Clipeus, Lictor, Baiulus, Turris, Speculator and Catulus) and its card's
blurb in the live index (version 19's index, one entry edited, as in `build_gallery.py`). Every other file is as in version 19.

Krator Biomes and Objects version 16 and Krator Worlds I–S version 21 (2026-10-19), from `main` at fd3d156c: the two
brand-new builds of the day. `worlds/necanyons.html` added to Biomes and Objects (the north-eastern canyons, `biomes/necanyons`,
0.5 MB and its two sidecars, `necanyons.tex.necanyons.js` and `necanyons.tex.hyperjungle.js`, 10.3 MB in all) and
`worlds/pinnacle-rock.html` to I–S (Pinnacle Rock, `settlements/pinnacle-rock`, 0.7 MB and its two sidecars,
`pinnacle-rock.tex.necanyons.js` and `pinnacle-rock.tex.hyperjungle.js`, 10.5 MB in all; the part is now about 247 MiB of its
256). Each live index was edited in place with the one card added (both now have `ENTRIES` lines in `build_gallery.py`); every
other file is as it was. One call each. I–S version 20 was published elsewhere and is not logged here.

Krator Biomes and Objects versions 17 and 18 (2026-10-19): `worlds/necanyons.html` (the north-eastern canyons) and its two packs
replaced from `claude/bold-cori-iluy70` after main was merged into it (8fe053f3; merged to `main` the same day: KSTACKS'
flutes, shoulders and undersides; necanyons' `footMax` and the land fragment's hooks). The live index (version 16) kept: the card's size is
unchanged (10.3 MB). Pinnacle Rock is in `UNLISTED` until its town is built (the owner, 2026-10-19); `ENTRIES` now
carries the necanyons card's line. Version 17 carried the page and both packs from 50a07a9f; version 18 the page alone,
rebuilt after the merge (the packs unchanged).

Krator Worlds S–Z versions 9 and 10 and Krator Worlds I–S version 22 (2026-10-19, from `main` at bd5ed646: the Iziz court
furniture textures). S–Z: `worlds/talia.html` and `worlds/verge.html` replaced, the Iziz pack in two parts
(`iziz.tex.iziz.js`, `iziz.tex.iziz-2.js`; the court sets made it outgrow one file), Verge's sidecars (`verge.tex.iziz.js`,
`-2`, and `verge.tex.eastabyss.js`, `verge.tex.locus.js`, which the part lacked), and **Pylon moved in from I–S** with
`iziz.tex.pylon.js`: with the larger Iziz pack I–S would have held about 257 MiB, over a version's 256. I–S version 22:
`worlds/iziz.html`, `worlds/iziz-vernacular.html` and the Iziz pack in two parts replaced, Pylon's page and sidecar
removed (about 254 MiB). The cards' sizes and blurbs were edited in each live index (Pylon's card moved). Roketstad,
whose page changed only by catalog data it does not draw, was not republished; Voth stays the live 11.9 MB copy.

Krator Biomes and Objects version 19 (2026-10-19): Korona's six stations added (`biomes/korona`, from `main` at cb583576) as six biome cards in station order, named "Korona 1 · the tepui" to "Korona 6 · the hoar table" so the alphabetical sort keeps the order: `worlds/korona.html` (the tepui), `worlds/korona-hollow.html` (the pitcher hollow), `worlds/korona-basin.html` (the fertile basin), `worlds/korona-trench.html` (the trenches), `worlds/korona-gorge.html` (the lee gorge) and `worlds/korona-hoar.html` (the hoar table), 0.6 to 0.7 MB each, with the five packs they share (`korona.tex.korona.js`, `.necanyons.js`, `.hyperjungle.js`, `.sedesert.js`, `.ehigh.js`, 24.1 MB; each card's size counts the packs its page loads, 21.1 to 23.8 MB): 27.6 MB in one call, the part now about 176 MB. The six cards were inserted into the live index (version 18's; their lines are in `ENTRIES`, the pages copied byte for byte); every other file is as in version 18. Korona went into this part rather than its own artifact like the Throne because the part had the room. Not done: Pinnacle Rock, published to Krator Worlds I–S as version 21 from `claude/strange-antonelli-8eef33` (7bd89a44, not logged above: `worlds/pinnacle-rock.html`, its two packs and its card), is still in that live part although `UNLISTED` keeps it out of a rebuild (the owner, 2026-10-19); taking it down is the owner's call.

Krator Biomes and Objects version 20 (2026-10-19): Korona's six station pages replaced by the look pass (`biomes/korona`, from `main` at 3e7e78c66): the hex-cell texture dither, the moving traps, the ecotone kits read in place (the north-western lowlands on the basin's shore, the northern highlands on the trenches' crest), the water on `core/water` and `core/atmos`, the gorge spring visible. `worlds/korona.html`, `korona-hollow`, `korona-basin`, `korona-trench`, `korona-gorge` and `korona-hoar` (0.7 to 1.0 MB each, copied byte for byte) with the seven packs their pages now load: the five of version 19 rewritten (`korona.tex.korona.js` grew to 11.3 MB; `.necanyons.js`, `.hyperjungle.js`, `.sedesert.js`, `.ehigh.js` the same bytes) and two new, `korona.tex.nwlowlands.js` (4.2 MB, the basin) and `korona.tex.nhighlands.js` (4.2 MB, the trenches): 37.7 MB in one call, the part now about 186 MB. The six cards' sizes recomputed as page plus the packs its page loads (21.8 to 28.9 MB), the live index (version 19's) edited in place, no other change to it; every other file is as in version 19. Pinnacle Rock in Krator Worlds I–S stays as noted under version 19.

Krator Worlds I–S version 23, S–Z version 11 and Krator Biomes and Objects version 21 (2026-10-19, from `main` at
7bafd764: Pinnacle Rock merged with P2, P3 and the night). I–S: `worlds/pinnacle-rock.html` replaced (4.3 MB: the roosts,
the Stair, the town, the farms, the camps, the Deep Root, the Garden, the night) and its four new sidecars added
(`pinnacle-rock.tex.beast-riders.js`, `-brtowns.js`, `-girder.js`, `-kftex.js`; the hyperjungle and necanyons packs were
already there at the local sizes), its card's blurb and size (24.9 MB) edited in the live index as in `build_gallery.py`
(Pinnacle Rock is out of `UNLISTED`). The part would have held about 268 MiB, so **Scyvoi moved to S–Z** (its page,
downloaded from I–S and uploaded, its two packs copied server side, its card moved between the live indexes): I–S now
ends at Screamers, S–Z begins at Scyvoi, and the parts keep their range titles. Biomes and Objects: `worlds/necanyons.html`
replaced (the night, core/water, the full viewer), its card's size and blurb edited; the Korona pages there are the Korona
session's own republish of the same hour (their source differs from `main` only by necanyons' numeric-default fix).

Krator Worlds A–H version 92 (2026-10-20, from `main` at 83e80089f): the Beast Riders kit added (`worlds/beast-riders.html`,
12.7 MB, its textures inline: the mounts' buildings, the sedentary trades and larger houses, the tent set, the rock-cut
pieces and the ports of Girder's and Mav's Refuge's buildings; verify.py --assert OK, the page matching the hash baseline),
its card in the live index (version 91's index with one entry added, as in `build_gallery.py`'s new `ENTRIES` line). Every
other file is as in version 91; the part holds about 244 MiB.


Krator Biomes and Objects version 29 and Krator Worlds I–S version 29 (2026-10-24), from `main` at 4342d3a4d: the Mechs kit
moves to Biomes and Objects as **Mechs and Robots** (`worlds/mechs.html`, 1.7 MB: nineteen mechs, the seventeen Iziz
war-walkers and the two Stalkers of the Catch) under Objects; `worlds/iziz-mechs.html` and its card are removed from I–S.
Both live indexes were edited in place (one card each, as in `build_gallery.py`, where the entry is now `('objects',
'mechs', ...)`); every other file is as it was.

## The page-cap splits (Stage 8 B10, 2026-11-24)

The pages that were over the 16 MB a file now keep their maps beside them, as Scyvoi's does
(`tools/textures/matlib_pack.py` `write_sidecar`; each build's `--inline-packs` puts them back): `worlds/desert-nomads.html`
(1.6 MB, with `desert-nomads.tex.desert-nomads.js` and `-2.js`), `worlds/ash-nomads.html` (1.5 MB, with
`ash-nomads.tex.ash-nomads.js` and `-2.js`) and `worlds/beast-riders.html` (3.6 MB, with `beast-riders.tex.brtowns.js`, the
towns' maps, and `beast-riders.tex.kftex.js`, the catalog's and the kit's detail maps). `bundle()` copies every
`.tex.<key>.js` a page loads into `worlds/` with it, so the parts take them with no change here: publish the new files with
their pages, and the two nomad kits can replace the earlier live copies Krator Worlds A–H kept. Voth's city plan, its own
artifact, is now its page (9.6 MB) and `voth-city.tex.voth.js` (9.5 MB): publish both to the Voth City Plan, side by side;
its card's size counts both (`LINKED`). The fauna sheet already loaded its models beside it; `kits/fauna/dist/krator-fauna.js`
(the bundle alone, which no part publishes) now reads the same `fauna.tex.models*.js` files.

## Fulcrum, the Forbidden City and the Star Arcology (2026-12-08)

Three new builds, from `main` 4a23167b9 (Fulcrum with its modular houses). **Krator Worlds D–F** (public) took
`worlds/fulcrum.html` with `fulcrum.tex.eternian.js` and `-2.js`, and `worlds/forbidden-city.html` with
`forbidden-city.tex.catalog-furniture.js` and `forbidden-city.tex.forbidden-city.js` (version 1796759831-881d, about 241 MiB):
both sort under F, but Krator Worlds F–G (about 226 MiB) had no room for them. **Krator Worlds S** (owner only) took
`worlds/star-arcology.html` with `star-arcology.tex.star-arcology.js` (version 1796759853-23b6, about 223 MiB). Each live
index was edited in place: Fulcrum's card after Erewhon's and the Forbidden City's after it in D–F, the Star Arcology's
appended to S's entries (its arcology register), as `build_gallery.py`'s three new `ENTRIES` lines give them.

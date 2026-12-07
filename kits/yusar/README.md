# Cyberpunk Yusar ("Scrap Eternian") Modular Building Kit (`kits/yusar`)

Procedural non-hexagonal modular architecture (`YSUMOD`, seeds `34501–34504`) and enclave landmarks (seeds `34511–34513`) on `core/engine` for **Yusar (`Carcosa`, `Henge`, *Stil-Wōk*, *Glās-Fīr*, *Brīj-Kē*, *Gēt-Nōth*)** — *"the same forms gone black and grown over"*.

## Architectural Canon & Non-Hexagonal Rule

1. **Strict Non-Hexagonal Orthodoxy (`0%` Regular Hexagons):**
   - Unlike the Eternal State's hexagonal orthodoxy, Yusar builds exclusively on orthogonal, L-cantilever, container-stack, alley-bridge, and `Metropolis` ferroconcrete-rib plans (`rect`, `cantilever_stack`, `narrow_slot`, `l_airlock`, `u_skybridge`, `walled_compound`), enforced in `YSUMOD.validate`.
   - Eternian architectural elements appear only as **scavenged, asymmetrical fragments**: sawed-off 1-slope celadon eave hoods bolted onto steel angle-brackets, soot-blackened Gothic lancet stone arches backlit by glowing `alkaliGreen` (`0x58e88c`) hydroponic vats, and ancestor lintel masks veiled in copper Faraday mesh or drilled for `hvAmber` (`0xf59e24`) / `leyTeal` (`0x1ad4c6`) optical camera lenses.

2. **Dark-Shibuya + High-Contrast Lumen & Faraday Gear:**
   - Matte dark shells (`vulcanBlack` `0x17191d`, `petrolSlate` `0x273138`, `anodizedGunmetal` `0x363c44`, `bunkerConcrete` `0x3a3e42`, soot-brick `0x2e2b28`), woven `faradayCopper` (`0xbd6029`) lightning-mesh exocages, ribbed `steatite` (`0x7b827e`) high-voltage insulator stacks, vulcanized `pH 2.5` acid-rain rubber aprons, draped catenary HV trunk cables, and forbidden uppercase **Latin** hazard fascias (`ISNESLAY STILSTA`, `SPEK STAK`, `HV-BUS 44KV`, `DECON LOCK`).

## Build, Test & Verify

```bash
python tools/check_port.py kits/yusar
python tools/build.py kits/yusar
python tools/dep_graph.py --files kits/yusar
python tools/check_trades.py kits/yusar
node kits/yusar/tests/test-modular.js
node kits/yusar/tests/test-modular-draw.js
node kits/yusar/tests/test-modular-interiors.js
KRATOR_GL=gpu python kits/yusar/verify.py kits/yusar/dist/yusar.html --assert --no-cache
```

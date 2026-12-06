# settlements/tallwalls

Standalone multi-tier surface and subterranean settlement page for **Tallwalls** (*Talodunon* / *Da-Talwal*, `id: stallwalls01`, `px 650, 1268` on Greenstep Terrace III) — the cyclopean basalt-and-cedar *murus gallicus* refuge of the **Free Giants (*Vrivolci*)** and escaped Vothic & Dalabi freedmen above the `430 m` twin waterfalls of **The Great Veil**.

## Build & Verify

```bash
python tools/build.py settlements/tallwalls
node settlements/tallwalls/tests/test-vrivolci-economy.js
node settlements/tallwalls/tests/test-tallwalls-site.js
KRATOR_GL=gpu python settlements/tallwalls/verify.py --assert
```

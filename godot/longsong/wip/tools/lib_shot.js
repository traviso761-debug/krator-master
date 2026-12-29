const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch();
  for (const [n, w, h, dark] of [['wide', 1100, 900, false], ['phone', 390, 844, true]]) {
    const p = await b.newPage({ viewport: { width: w, height: h }, colorScheme: dark ? 'dark' : 'light', reducedMotion: 'reduce' });
    await p.goto('file:///tmp/claude-0/s/204396838936/scratchpad/longsong-library.html');
    const over = await p.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
    console.log(n, 'sideways', over);
    await p.screenshot({ path: `/tmp/claude-0/s/204396838936/scratchpad/work/lib_${n}_0.png` });
    for (const id of ['rea.almanac', 'tit.book', 'dee.leaves', 'end']) {
      await p.evaluate(i => document.getElementById(i).scrollIntoView(), id);
      await p.waitForTimeout(150);
      await p.screenshot({ path: `/tmp/claude-0/s/204396838936/scratchpad/work/lib_${n}_${id}.png` });
    }
  }
  await b.close();
})();

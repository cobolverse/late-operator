// SPDX-License-Identifier: MIT
// Plays a script of keys on the WebAssembly build, through the page's own
// host.js, and prints every screen the way scripts/play.py does:
//   node tests/play.mjs build/late-operator.wasm build/CASE.dat < keys
import { readFileSync } from 'node:fs';
import { load } from '../site/host.js';

const [wasm, story] = process.argv.slice(2);
const transact = await load(readFileSync(wasm), readFileSync(story));
let screen = transact({});
const show = (keys) => {
  console.log(`---- ${keys}`);
  for (const row of screen.text) console.log(row.trimEnd());
};
show('(start)');
for (const raw of readFileSync(0, 'utf8').split('\n')) {
  const line = raw.trim();
  if (!line || line.startsWith('#')) continue;
  if (line.startsWith('@SAVE')) {
    screen.saved = line.slice(6);
    continue;
  }
  const m = /^(PF\d+)$/.exec(line);
  const key = m ? m[1] : 'ENTER';
  const fields = m || line === 'ENTER' ? [] : line.split('|').map((s) => s.trim());
  screen = transact({ key, fields, saved: screen.saved });
  show(line);
}

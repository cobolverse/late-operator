// SPDX-License-Identifier: MIT
// A 3270 for the browser. It shows the screen LATEOP sent, and sends back
// one key, the fields and the saved game. Every word, rule and position on
// the screen comes from the COBOL.
import { load } from './host.js';
import { makeSound } from './sound.js';

const SAVE = 'late-operator';
const $ = (id) => document.getElementById(id);
const form = $('screen');
const sound = makeSound();
let transact;
let screen;
let room;

const store = {
  get() { try { return localStorage.getItem(SAVE) ?? ''; } catch { return ''; } },
  set(text) { try { localStorage.setItem(SAVE, text); } catch { /* private window */ } },
};

/** One row as spans, one for each run of the same attribute. */
function paintRow(text, attr) {
  const row = document.createElement('div');
  row.className = 'row';
  for (const run of attr.matchAll(/(.)\1*/g)) {
    const span = document.createElement('span');
    span.className = run[1];
    span.textContent = text.slice(run.index, run.index + run[0].length);
    row.append(span);
  }
  const at = attr.indexOf('N');
  if (at >= 0) {
    const number = text.slice(at, at + 2).trim();
    row.classList.add('choice');
    row.setAttribute('role', 'button');
    row.tabIndex = 0;
    const pick = () => press('ENTER', [number]);
    row.addEventListener('click', pick);
    row.addEventListener('keydown', (e) => {
      if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); e.stopPropagation(); pick(); }
    });
  }
  return row;
}

function paint() {
  $('rows').replaceChildren(...screen.text.map((text, i) => paintRow(text, screen.attr[i])));
  const labels = screen.fields.length === 3
    ? ['Person responsible', 'Dial-back entry', 'Reel']
    : [screen.kind === 'L' ? 'Your last name' : 'Command'];
  $('fields').replaceChildren(...screen.fields.map((f, i) => {
    const input = document.createElement('input');
    input.maxLength = f.len;
    input.setAttribute('aria-label', labels[i]);
    input.autocapitalize = 'characters';
    input.enterKeyHint = 'send';
    input.style.cssText = `--line:${f.row};--col:${f.col};--len:${f.len}`;
    input.addEventListener('input', () => sound.key());
    return input;
  }));
  $('where').textContent = screen.page;
  $('announce').textContent = screen.text.slice(0, 22).map((t) => t.trim())
    .filter((t) => t && !/^-+$/.test(t)).join('. ');
  // A phone's keyboard would cover half the screen: only call it for a name.
  const touch = matchMedia('(pointer: coarse)').matches;
  if (!touch) form.querySelector('input')?.focus({ preventScroll: true });
}

const inputs = () => [...form.querySelectorAll('input')].map((i) => i.value);

function press(key, fields = inputs()) {
  if (!transact) return;
  sound.send();
  screen = transact({ key, fields, saved: screen.saved });
  store.set(screen.saved);
  paint();
  room?.line(screen.lineUp);
  if (screen.alarm) {
    sound.alarm();
    room?.alarm();
    const box = document.querySelector('.terminal');
    box.classList.remove('alarm');
    void box.offsetWidth;
    box.classList.add('alarm');
  }
}

/** The largest character that lets 80 columns and 24 rows fit. */
function fit() {
  const narrow = innerWidth <= 700;
  const across = document.documentElement.clientWidth - (narrow ? 12 + 14 + 14 : 24 + 32);
  // A cell of the 3270 font is as wide as its advance; measure, don't guess.
  const probe = document.createElement('canvas').getContext('2d');
  probe.font = '100px "3270", monospace';
  const ratio = probe.measureText('0'.repeat(80)).width / 100;
  const wide = across / (ratio + (narrow ? 0 : 1.8));
  const high = (innerHeight - 24 - 28 - 62) / (25 * 1.12 + 1.8);
  const short = innerHeight < 480; // a phone on its side scrolls instead
  const size = Math.max(6, Math.min(wide, short ? wide : high, 26));
  document.documentElement.style.setProperty('--size', `${Math.floor(size * 20) / 20}px`);
}

form.addEventListener('submit', (e) => { e.preventDefault(); press('ENTER'); });
$('keys').addEventListener('click', (e) => {
  const key = e.target.closest('[data-key]')?.dataset.key;
  if (key) press(key);
});
$('sound').addEventListener('click', () => {
  const on = $('sound').getAttribute('aria-pressed') !== 'true';
  $('sound').setAttribute('aria-pressed', on);
  $('sound').querySelector('small').textContent = on ? 'on' : 'off';
  sound.set(on);
});
addEventListener('keydown', (e) => {
  if (e.ctrlKey || e.metaKey || e.altKey) return;
  const key = {
    F1: 'PF1', F3: 'PF3', F7: 'PF7', F8: 'PF8', F12: 'PF12',
    Escape: 'PF3', PageUp: 'PF7', PageDown: 'PF8',
  }[e.key];
  if (key) {
    e.preventDefault();
    press(key);
  } else if (e.key === 'Enter' && !e.defaultPrevented && !e.target.closest('a, button, input')) {
    e.preventDefault();
    press('ENTER');
  } else if (e.key.length === 1 && !e.target.closest('a, button, input, .choice')) {
    form.querySelector('input')?.focus();
  }
});
addEventListener('resize', fit);

async function start() {
  await document.fonts.load('16px "3270"');
  fit();
  $('wait').textContent = 'X SYSTEM';
  const bytes = async (url) => {
    const answer = await fetch(url);
    if (!answer.ok) throw new Error(`${url}: ${answer.status}`);
    return new Uint8Array(await answer.arrayBuffer());
  };
  const [wasm, story] = await Promise.all([bytes('late-operator.wasm'), bytes('CASE.dat')]);
  transact = await load(wasm, story);
  try {
    screen = transact({ saved: store.get() });
  } catch (error) {
    // A saved game this program can't read: begin again.
    console.warn(error);
    screen = transact({});
  }
  $('wait').textContent = '';
  paint();
  try {
    room = await lightUp();
    room?.line(screen.lineUp);
  } catch (error) {
    console.warn('The room stays dark:', error);
  }
}

async function lightUp() {
  const { lightRoom } = await import('./room.js');
  return lightRoom($('room'));
}

start().catch((error) => {
  $('wait').textContent = 'X PROG 753';
  $('rows').textContent = `The terminal could not start. ${error.message}`;
  console.error(error);
});

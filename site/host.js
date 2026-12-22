// SPDX-License-Identifier: MIT
// Runs LATEOP, the COBOL program, once for each key: a fresh WebAssembly
// instance reads SYSIN.dat (the key, the fields, the saved game) and
// CASE.dat (the story) and writes a screen to stdout. This file knows WASI
// and the format of that screen. It knows nothing about the game.

const LINE = 80;
const enc = new TextEncoder();
const dec = new TextDecoder();

const ERRNO = { ok: 0, badf: 8, inval: 28, noent: 44, nosys: 52 };

class Exit extends Error {
  constructor(code) { super(`exit ${code}`); this.code = code; }
}

function wasi(files, out) {
  let memory;
  const open = new Map(); // fd -> { data, at }
  let nextFd = 4;
  const view = () => new DataView(memory.buffer);
  const bytes = (at, n) => new Uint8Array(memory.buffer, at, n);
  const known = {
    args_sizes_get(argc, size) {
      view().setUint32(argc, 0, true); view().setUint32(size, 0, true);
      return ERRNO.ok;
    },
    args_get: () => ERRNO.ok,
    environ_sizes_get(count, size) {
      view().setUint32(count, 0, true); view().setUint32(size, 0, true);
      return ERRNO.ok;
    },
    environ_get: () => ERRNO.ok,
    clock_time_get(_id, _precision, at) {
      view().setBigUint64(at, 0n, true);
      return ERRNO.ok;
    },
    random_get(at, n) { bytes(at, n).fill(4); return ERRNO.ok; },
    proc_exit(code) { throw new Exit(code); },
    fd_prestat_get(fd, at) {
      if (fd !== 3) return ERRNO.badf;
      view().setUint32(at, 0, true); view().setUint32(at + 4, 1, true);
      return ERRNO.ok;
    },
    fd_prestat_dir_name(fd, at, n) {
      if (fd !== 3) return ERRNO.badf;
      bytes(at, n).set(enc.encode('.').subarray(0, n));
      return ERRNO.ok;
    },
    fd_fdstat_get(fd, at) {
      if (fd > 3 && !open.has(fd)) return ERRNO.badf;
      bytes(at, 24).fill(0);
      view().setUint8(at, fd === 3 ? 3 : fd < 3 ? 2 : 4);
      view().setBigUint64(at + 8, 0xffffffffn, true);
      view().setBigUint64(at + 16, 0xffffffffn, true);
      return ERRNO.ok;
    },
    path_open(_dir, _look, path, n, _oflags, _rights, _inherit, _flags, fdAt) {
      const data = files[dec.decode(bytes(path, n)).replace(/^\.\//, '')];
      if (!data) return ERRNO.noent;
      open.set(nextFd, { data, at: 0 });
      view().setUint32(fdAt, nextFd++, true);
      return ERRNO.ok;
    },
    fd_close: (fd) => (open.delete(fd) ? ERRNO.ok : ERRNO.badf),
    fd_read(fd, iovs, count, readAt) {
      const file = open.get(fd);
      if (!file) return ERRNO.badf;
      let total = 0;
      for (let i = 0; i < count; i++) {
        const at = view().getUint32(iovs + i * 8, true);
        const size = view().getUint32(iovs + i * 8 + 4, true);
        const piece = file.data.subarray(file.at, file.at + size);
        bytes(at, piece.length).set(piece);
        file.at += piece.length;
        total += piece.length;
      }
      view().setUint32(readAt, total, true);
      return ERRNO.ok;
    },
    fd_write(fd, iovs, count, wroteAt) {
      if (fd !== 1 && fd !== 2) return ERRNO.badf;
      let total = 0;
      for (let i = 0; i < count; i++) {
        const at = view().getUint32(iovs + i * 8, true);
        const size = view().getUint32(iovs + i * 8 + 4, true);
        out[fd] += dec.decode(bytes(at, size));
        total += size;
      }
      view().setUint32(wroteAt, total, true);
      return ERRNO.ok;
    },
  };
  return {
    attach(m) { memory = m; },
    imports: new Proxy(known, { get: (t, name) => t[name] ?? (() => ERRNO.nosys) }),
  };
}

const card = (text) => text.toUpperCase().replace(/[^\x20-\x7e]/g, ' ')
  .slice(0, LINE).padEnd(LINE);

/** The whole request: a key, up to three fields and the saved game. */
export function deck({ key = '', fields = [], saved = '' }) {
  const cards = [card(key)];
  for (let i = 0; i < 3; i++) cards.push(card(fields[i] ?? ''));
  return enc.encode(cards.join('') + saved.padEnd(4 * LINE).slice(0, 4 * LINE));
}

/** What LATEOP displayed, as an object. */
export function parse(stdout) {
  const screen = { page: '', kind: '', alarm: false, lineUp: true, saved: '', fields: [], text: [], attr: [] };
  for (const line of stdout.split('\n')) {
    const rest = line.slice(1);
    switch (line[0]) {
      case 'S':
        screen.page = rest.slice(0, 8).trim();
        screen.kind = rest[8];
        screen.alarm = rest[9] === 'A';
        screen.lineUp = rest[10] !== '1';
        break;
      case 'C': screen.saved += rest.padEnd(LINE); break;
      case 'F':
        screen.fields.push({
          row: +rest.slice(0, 2), col: +rest.slice(2, 4), len: +rest.slice(4, 6),
        });
        break;
      case 'T': screen.text.push(rest.padEnd(LINE)); break;
      case 'A': screen.attr.push(rest.padEnd(LINE, 'G')); break;
      default:
    }
  }
  return screen;
}

/** wasm and story are bytes; returns transact(request) -> screen. */
export async function load(wasm, story) {
  const module = await WebAssembly.compile(wasm);
  return function transact(request) {
    const out = { 1: '', 2: '' };
    const host = wasi({ 'CASE.dat': story, 'SYSIN.dat': deck(request) }, out);
    const imports = {};
    for (const { module: m } of WebAssembly.Module.imports(module)) imports[m] = host.imports;
    const instance = new WebAssembly.Instance(module, imports);
    host.attach(instance.exports.memory);
    let code = 0;
    try {
      instance.exports._start();
    } catch (e) {
      if (!(e instanceof Exit)) throw new Error(`LATEOP abended: ${e.message}. ${out[2]}`);
      code = e.code;
    }
    if (code !== 0) throw new Error(`LATEOP ended with ${code}. ${out[2]}`);
    const screen = parse(out[1]);
    if (screen.text.length !== 24) throw new Error(`LATEOP sent ${screen.text.length} rows`);
    return screen;
  };
}

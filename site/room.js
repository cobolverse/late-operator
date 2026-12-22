// SPDX-License-Identifier: MIT
// Draws cob/ROOM.cob behind the terminal. cobgl compiles the COBOL to a
// shader here, in the page. Without WebGL 2 the CSS background stays.
import { compile } from './vendor/cobgl/cobgl.js';

export async function lightRoom(canvas) {
  const gl = canvas.getContext('webgl2', { alpha: false, powerPreference: 'low-power' });
  if (!gl) return null;
  const source = async (name) => (await fetch(`cob/${name}.cob`)).text();
  const [room, corners] = (await Promise.all([source('ROOM'), source('CORNERS')]))
    .map((text) => compile(text));

  const program = gl.createProgram();
  for (const [type, { code }] of [[gl.VERTEX_SHADER, corners], [gl.FRAGMENT_SHADER, room]]) {
    const shader = gl.createShader(type);
    gl.shaderSource(shader, code);
    gl.compileShader(shader);
    gl.attachShader(program, shader);
  }
  gl.linkProgram(program);
  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) {
    throw new Error(gl.getProgramInfoLog(program));
  }
  gl.useProgram(program);
  const at = room.uniforms.map((u) => [u.name, gl.getUniformLocation(program, u.id)]);

  const still = matchMedia('(prefers-reduced-motion: reduce)');
  const state = { alert: 0, lineUp: 1 };
  let last = -1e9;
  let clock = 0;

  function draw() {
    // Half the pixels are plenty for a dark room, at any screen density.
    const width = Math.max(1, Math.round(canvas.clientWidth / 1.5));
    const height = Math.max(1, Math.round(canvas.clientHeight / 1.5));
    if (canvas.width !== width || canvas.height !== height) {
      canvas.width = width; canvas.height = height;
    }
    gl.viewport(0, 0, width, height);
    const values = {
      'SCREEN-W': width, 'SCREEN-H': height, CLOCK: clock, ALERT: state.alert, 'LINE-UP': state.lineUp,
    };
    for (const [name, place] of at) gl.uniform1f(place, values[name]);
    gl.drawArrays(gl.TRIANGLES, 0, 3);
  }

  function frame(ms) {
    requestAnimationFrame(frame);
    if (ms - last < 40) return; // 25 a second
    clock += Math.min((ms - last) / 1000, 0.1);
    last = ms;
    state.alert *= 0.94;
    draw();
  }
  if (still.matches) {
    draw();
    addEventListener('resize', draw);
  } else {
    requestAnimationFrame(frame);
  }
  return {
    alarm() { if (!still.matches) state.alert = 1; },
    line(up) { state.lineUp = up ? 1 : 0; if (still.matches) draw(); },
  };
}

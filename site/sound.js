// SPDX-License-Identifier: MIT
// The machine room, made of noise and oscillators: no recordings.
export function makeSound() {
  let audio;
  let master;

  function start() {
    audio = new AudioContext();
    master = audio.createGain();
    master.gain.value = 0;
    master.connect(audio.destination);

    // The air conditioning: two seconds of noise, looped, low-passed.
    const noise = audio.createBuffer(1, audio.sampleRate * 2, audio.sampleRate);
    const data = noise.getChannelData(0);
    let drift = 0;
    for (let i = 0; i < data.length; i++) {
      drift = drift * 0.98 + (Math.random() * 2 - 1) * 0.02;
      data[i] = drift * 6;
    }
    const air = audio.createBufferSource();
    air.buffer = noise; air.loop = true;
    const low = audio.createBiquadFilter();
    low.type = 'lowpass'; low.frequency.value = 420;
    const level = audio.createGain();
    level.gain.value = 0.10;
    air.connect(low).connect(level).connect(master);
    air.start();

    // The transformers.
    for (const [hz, loud] of [[60, 0.030], [120, 0.018], [180, 0.006]]) {
      const hum = audio.createOscillator();
      const g = audio.createGain();
      hum.frequency.value = hz; g.gain.value = loud;
      hum.connect(g).connect(master);
      hum.start();
    }
  }

  function tone(hz, seconds, loud, type = 'square', after = 0) {
    if (!audio || master.gain.value < 0.01) return;
    const at = audio.currentTime + after;
    const o = audio.createOscillator();
    const g = audio.createGain();
    o.type = type; o.frequency.value = hz;
    g.gain.setValueAtTime(loud, at);
    g.gain.exponentialRampToValueAtTime(0.0001, at + seconds);
    o.connect(g).connect(master);
    o.start(at); o.stop(at + seconds);
  }

  return {
    set(on) {
      if (on && !audio) start();
      if (!audio) return;
      audio.resume();
      master.gain.setTargetAtTime(on ? 0.8 : 0, audio.currentTime, 0.2);
    },
    key() { tone(1900 + Math.random() * 300, 0.018, 0.035); },
    send() { tone(240, 0.05, 0.07, 'triangle'); },
    alarm() { for (const t of [0, 0.22, 0.44]) tone(940, 0.16, 0.09, 'square', t); },
  };
}

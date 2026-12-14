/* 민이의 로또 분석기 — 효과음 모듈 (Web Audio 합성, 외부 파일/네트워크 없음)
   window.LottoSound = { unlock(), play(name, opts), muted, toggleMute(), vibrate(pattern), stopAll(), supported } */
(function (W) {
  'use strict';
  var KEY = 'lottoApp.sound';
  var AC = W.AudioContext || W.webkitAudioContext;
  var ctx = null, out = null, nbuf = null, unlockAt = 0, rolls = [], muted = false;
  function noop() {}
  function now() { return new Date().getTime(); }
  function clamp(x, a, b) { return x < a ? a : x > b ? b : x; }
  function N(s) { return 523.25 * Math.pow(2, s / 12); } // C5 기준 반음
  try { muted = W.localStorage.getItem(KEY) === 'off'; } catch (e) {}

  // AudioContext 하나만 생성: 마스터(0.35) → 컴프레서 → 출력
  function ensure() {
    if (!AC) return null;
    if (!ctx) {
      ctx = new AC();
      var c = ctx.createDynamicsCompressor();
      c.threshold.value = -12; c.knee.value = 10; c.ratio.value = 5;
      c.attack.value = 0.003; c.release.value = 0.15;
      out = ctx.createGain(); out.gain.value = 0.35;
      out.connect(c); c.connect(ctx.destination);
      var len = ctx.sampleRate | 0, d;
      nbuf = ctx.createBuffer(1, len, ctx.sampleRate); d = nbuf.getChannelData(0);
      for (var i = 0; i < len; i++) d[i] = Math.random() * 2 - 1;
    }
    if (ctx.state !== 'running' && ctx.resume) {
      try { var p = ctx.resume(); if (p && p.catch) p.catch(noop); } catch (e) {}
    }
    return ctx;
  }

  // 사용자 제스처 안에서 호출 (iOS 필수)
  function unlock() {
    try {
      if (!ensure()) return false;
      unlockAt = now();
      var s = ctx.createBufferSource(); // iOS 구버전용 무음 버퍼
      s.buffer = ctx.createBuffer(1, 1, 22050); s.connect(ctx.destination); s.start(0);
      return ctx.state === 'running';
    } catch (e) { return false; }
  }

  function disc(n) { try { n.disconnect(); } catch (e) {} }
  function done(src, nodes) { src.onended = function () { for (var i = 0; i < nodes.length; i++) disc(nodes[i]); }; }
  function T(t) { return ctx.currentTime + (t || 0); }

  // 오실레이터 한 음 {f,f2,t,d,v,a,type,det,lp,lp2,hold,dest}
  function tone(o) {
    var t0 = T(o.t), d = o.d || 0.2, a = o.a || 0.005, v = o.v || 0.2;
    var osc = ctx.createOscillator(), g = ctx.createGain(), last = g, nodes = [osc, g];
    osc.type = o.type || 'sine';
    osc.frequency.setValueAtTime(o.f, t0);
    if (o.f2) osc.frequency.exponentialRampToValueAtTime(o.f2, t0 + d);
    if (o.det) osc.detune.setValueAtTime(o.det, t0);
    g.gain.setValueAtTime(0.0001, t0);
    g.gain.exponentialRampToValueAtTime(v, t0 + a);
    if (o.hold) g.gain.linearRampToValueAtTime(v * 0.7, t0 + d * 0.75);
    g.gain.exponentialRampToValueAtTime(0.0001, t0 + d);
    osc.connect(g);
    if (o.lp) {
      var f = ctx.createBiquadFilter(); f.type = 'lowpass';
      f.frequency.setValueAtTime(o.lp, t0);
      if (o.lp2) f.frequency.exponentialRampToValueAtTime(o.lp2, t0 + d);
      g.connect(f); last = f; nodes.push(f);
    }
    last.connect(o.dest || out);
    osc.start(t0); osc.stop(t0 + d + 0.03);
    done(osc, nodes);
  }

  // 필터 노이즈 {t,d,v,a,f,f2,q,ft,dest}
  function noise(o) {
    var t0 = T(o.t), d = o.d || 0.1, v = o.v || 0.1;
    var s = ctx.createBufferSource(), f = ctx.createBiquadFilter(), g = ctx.createGain();
    s.buffer = nbuf; s.loop = d > 0.45;
    f.type = o.ft || 'bandpass'; f.Q.value = o.q || 1;
    f.frequency.setValueAtTime(o.f || 2000, t0);
    if (o.f2) f.frequency.exponentialRampToValueAtTime(o.f2, t0 + d);
    g.gain.setValueAtTime(0.0001, t0);
    g.gain.exponentialRampToValueAtTime(v, t0 + (o.a || 0.003));
    g.gain.exponentialRampToValueAtTime(0.0001, t0 + d);
    s.connect(f); f.connect(g); g.connect(o.dest || out);
    s.start(t0, Math.random() * 0.5); s.stop(t0 + d + 0.03);
    done(s, [s, f, g]);
  }

  function bell(f, t, d, v) { // 맑은 차임 (기음 + 비정수배 배음)
    tone({ t: t, f: f, d: d, v: v, a: 0.004 });
    tone({ t: t, f: f * 2.76, d: d * 0.35, v: v * 0.2, a: 0.002 });
  }
  function brass(f, t, d, v) { // 톱니파 2개 + 닫히는 로우패스
    v = v || 0.1;
    tone({ t: t, f: f, d: d, v: v, a: 0.025, type: 'sawtooth', lp: 3200, lp2: 900, hold: d > 0.3 });
    tone({ t: t, f: f, d: d, v: v * 0.6, a: 0.025, type: 'sawtooth', det: 9, lp: 2600, lp2: 800, hold: d > 0.3 });
  }
  function boom(t) { tone({ t: t, f: 130, f2: 50, d: 0.45, v: 0.3 }); }
  function sparkle(t, count, span) {
    var p = [0, 2, 4, 7, 9, 12];
    for (var k = 0; k < count; k++)
      tone({ t: t + Math.random() * (span || 0.3), f: N(24 + p[(Math.random() * p.length) | 0]), d: 0.18, v: 0.035 });
  }

  var S = {
    tap: function () { tone({ f: 1100, f2: 650, d: 0.05, v: 0.22, type: 'triangle' }); },
    toggle: function () {
      tone({ f: N(7), d: 0.06, v: 0.16, type: 'triangle' });
      tone({ t: 0.055, f: N(14), d: 0.08, v: 0.14, type: 'triangle' });
    },
    // opts.i 0..6 → 펜타토닉으로 상승, opts.n 1..45 → 공 색 그룹별 음색
    ball: function (o) {
      var i = clamp(o.i | 0, 0, 6), n = o.n | 0, g = n > 0 ? Math.min(4, ((n - 1) / 10) | 0) : 0;
      var f = N([0, 2, 4, 7, 9, 12, 14][i] - 5);
      noise({ f: 2500, q: 0.8, d: 0.03, v: 0.18 });
      tone({ f: f * 0.9, f2: f * 0.45, d: 0.09, v: 0.22 });
      tone({ t: 0.015, f: f * 2, d: 0.22, v: 0.09, type: g % 2 ? 'triangle' : 'sine', det: (g - 2) * 8 });
    },
    // 추첨기 회전음: stop() 반환, opts.ms(기본 1500) 후 자동 페이드아웃
    roll: function (o) {
      var ms = o.ms > 0 ? Math.min(o.ms, 20000) : 1500, t0 = T(), alive = true, timer = 0, end = 0, next = 0;
      var bus = ctx.createGain();
      bus.gain.setValueAtTime(0.0001, t0); bus.gain.exponentialRampToValueAtTime(1, t0 + 0.15); bus.connect(out);
      var s = ctx.createBufferSource(), f = ctx.createBiquadFilter(), g = ctx.createGain(),
        lfo = ctx.createOscillator(), lg = ctx.createGain(),
        m = ctx.createOscillator(), mf = ctx.createBiquadFilter(), mg = ctx.createGain();
      s.buffer = nbuf; s.loop = true; f.type = 'bandpass'; f.frequency.value = 500; f.Q.value = 1.2; g.gain.value = 0.18;
      lfo.frequency.value = 5; lg.gain.value = 250; lfo.connect(lg); lg.connect(f.frequency); // 바람 소리 출렁임
      s.connect(f); f.connect(g); g.connect(bus);
      m.type = 'sawtooth'; m.frequency.value = 70; mf.type = 'lowpass'; mf.frequency.value = 260; mg.gain.value = 0.05; // 모터
      m.connect(mf); mf.connect(mg); mg.connect(bus);
      s.start(t0); lfo.start(t0); m.start(t0);
      var nodes = [s, f, g, lfo, lg, m, mf, mg, bus];
      function tick() { // 공 부딪히는 소리를 조금씩 미리 예약
        if (!alive) return;
        try {
          var c = ctx.currentTime;
          if (next < c) next = c + 0.02;
          while (next < c + 0.12) {
            noise({ t: next - c, f: 2500 + Math.random() * 3000, q: 2, d: 0.015 + Math.random() * 0.02, v: 0.05 + Math.random() * 0.1, dest: bus });
            if (Math.random() < 0.3) tone({ t: next - c, f: 1800 + Math.random() * 1800, d: 0.04, v: 0.03, dest: bus });
            next += 0.03 + Math.random() * 0.07;
          }
        } catch (e) {}
        timer = setTimeout(tick, 50);
      }
      function stop() {
        if (!alive) return;
        alive = false; clearTimeout(timer); clearTimeout(end);
        var k = rolls.indexOf(stop); if (k >= 0) rolls.splice(k, 1);
        try {
          var c = ctx.currentTime;
          bus.gain.cancelScheduledValues(c);
          bus.gain.setValueAtTime(Math.max(0.0001, bus.gain.value), c);
          bus.gain.exponentialRampToValueAtTime(0.0001, c + 0.3);
          s.stop(c + 0.35); lfo.stop(c + 0.35); m.stop(c + 0.35);
        } catch (e) {}
        setTimeout(function () { for (var i = 0; i < nodes.length; i++) disc(nodes[i]); }, 600);
      }
      tick();
      end = setTimeout(stop, ms);
      rolls.push(stop);
      return stop;
    },
    reveal: function () {
      [12, 16, 19, 24, 28].forEach(function (s, k) { bell(N(s), k * 0.045, 0.35, 0.09 - k * 0.01); });
      noise({ ft: 'highpass', f: 6000, d: 0.35, v: 0.04, a: 0.05 });
    },
    scan: function () {
      tone({ f: 1900, d: 0.07, v: 0.1, type: 'square', lp: 4000 });
      tone({ t: 0.085, f: 2530, d: 0.09, v: 0.1, type: 'square', lp: 4500 });
    },
    save: function () { bell(N(2), 0, 0.3, 0.14); bell(N(9), 0.08, 0.45, 0.14); },
    error: function () {
      tone({ f: 196, d: 0.16, v: 0.14, a: 0.01, type: 'sawtooth', lp: 700, lp2: 300 });
      tone({ t: 0.17, f: 165, d: 0.22, v: 0.14, a: 0.01, type: 'sawtooth', lp: 600, lp2: 250 });
    },
    lose: function () {
      tone({ f: N(4), d: 0.14, v: 0.12, type: 'triangle' });
      tone({ t: 0.11, f: N(0), d: 0.22, v: 0.1, type: 'triangle' });
    },
    // opts.rank 1..5 (5=작은 차임 … 1=가장 큰 팡파르 ~2.5초)
    win: function (o) {
      var r = clamp(o.rank | 0 || 5, 1, 5);
      if (r === 5) { bell(N(12), 0, 0.5, 0.12); bell(N(16), 0.09, 0.6, 0.12); return; }
      if (r === 4) {
        [7, 12, 16].forEach(function (s, k) { bell(N(s), k * 0.08, 0.6, 0.12); });
        sparkle(0.25, 4); return;
      }
      if (r === 3) {
        [0, 4, 7, 12, 16, 19].forEach(function (s, k) { bell(N(s), k * 0.065, 0.5, 0.11); });
        [12, 16, 19, 24].forEach(function (s) { tone({ t: 0.42, f: N(s), d: 0.9, v: 0.05, type: 'triangle' }); });
        sparkle(0.45, 6); return;
      }
      // 2·1등: 브라스 팡파르 (오리지널 모티프)
      var seq = r === 2 ? [[4, 0, 0.12], [7, 0.12, 0.12], [12, 0.24, 0.7]]
        : [[0, 0, 0.1], [4, 0.11, 0.1], [7, 0.22, 0.1], [9, 0.33, 0.14], [7, 0.5, 0.1], [12, 0.62, 1.6]];
      seq.forEach(function (x) { brass(N(x[0]), x[1], x[2]); });
      var c = seq[seq.length - 1][1], L = seq[seq.length - 1][2];
      (r === 2 ? [0, 4, 7] : [-12, 0, 4, 7]).forEach(function (s) { brass(N(s), c, L, 0.06); });
      boom(0); boom(c);
      sparkle(c + 0.05, r === 2 ? 8 : 18, r === 2 ? 0.6 : 1.5);
      noise({ t: c, ft: 'highpass', f: 5000, d: L, v: 0.06, a: 0.02 });
    }
  };

  function play(name, opts) {
    try {
      if (muted || !AC || !S[name] || (W.document && W.document.hidden)) return noop;
      if (!ensure()) return noop;
      // 잠금 해제 전에는 예약하지 않음 (나중에 한꺼번에 터지는 것 방지)
      if (ctx.state !== 'running' && now() - unlockAt > 800) return noop;
      var r = S[name](opts || {});
      return typeof r === 'function' ? r : noop;
    } catch (e) { return noop; }
  }

  function stopAll() { try { rolls.slice().forEach(function (s) { s(); }); } catch (e) {} }

  function setMuted(v) {
    muted = !!v;
    try { W.localStorage.setItem(KEY, muted ? 'off' : 'on'); } catch (e) {}
    if (muted) stopAll(); else unlock();
  }

  function vibrate(p) {
    try {
      var n = W.navigator;
      if (n && typeof n.vibrate === 'function') return n.vibrate(p == null ? 15 : p);
    } catch (e) {}
    return false;
  }

  var api = {
    unlock: unlock, play: play, stopAll: stopAll, vibrate: vibrate, supported: !!AC,
    toggleMute: function () { try { setMuted(!muted); } catch (e) {} return muted; }
  };
  try {
    Object.defineProperty(api, 'muted', { enumerable: true, get: function () { return muted; }, set: function (v) { try { setMuted(v); } catch (e) {} } });
  } catch (e) { api.muted = muted; }

  // 첫 제스처에서 자동 잠금 해제 (iOS 'interrupted' 복구용으로 계속 유지)
  function onGesture() { try { if (AC && !muted && (!ctx || ctx.state !== 'running')) unlock(); } catch (e) {} }
  try {
    ['pointerdown', 'touchend', 'mousedown', 'keydown'].forEach(function (ev) {
      W.addEventListener(ev, onGesture, { capture: true, passive: true });
    });
    W.document.addEventListener('visibilitychange', function () { if (W.document.hidden) stopAll(); });
  } catch (e) {}

  W.LottoSound = api;
})(typeof window !== 'undefined' ? window : this);

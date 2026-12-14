/* 민이의 로또 분석기 - 애니메이션 모듈 (fx/anim.js) → window.LottoAnim
   fx/anim.css 필요. 외부 라이브러리/이미지 없음. 공개 함수는 예외를 던지지 않음. */
(function (W, D) {
'use strict';
if (!W || !D || W.LottoAnim) return;

/* ---------- 공통 ---------- */
var M = Math, TAU = 6.2832;
var RMQ = W.matchMedia ? W.matchMedia('(prefers-reduced-motion: reduce)') : null;
function reduced() { return !!(RMQ && RMQ.matches); }
var COL = ['#f2b705', '#3d7be0', '#e2463c', '#8a8f99', '#2fa55a'];
function grp(n) { n = +n || 1; return n <= 10 ? 0 : n <= 20 ? 1 : n <= 30 ? 2 : n <= 40 ? 3 : 4; }
function ballClass(n) { return 'b' + (grp(n) + 1); }
function now() { return W.performance ? performance.now() : Date.now(); }
var raf = W.requestAnimationFrame ? W.requestAnimationFrame.bind(W) : function (f) { return setTimeout(function () { f(now()); }, 16); };
function dpr() { return M.min(2, W.devicePixelRatio || 1); }
function $(el) { return typeof el === 'string' ? D.querySelector(el) : el; }
function noop() {}
function done() { return Promise.resolve(); }
function rm(el) { if (el && el.parentNode) el.parentNode.removeChild(el); }
function rnd(a, b) { return a + M.random() * (b - a); }

// 소리: window.LottoSound가 있을 때만. opts.sound === false면 끔
function snd(o, name, arg) {
  if (o && o.sound === false) return null;
  try { var S = W.LottoSound; return S && S.play ? S.play(name, arg) : null; } catch (e) { return null; }
}
function sndStop(h) { try { if (typeof h === 'function') h(); else if (h && h.stop) h.stop(); } catch (e) {} }

// 공개 함수 보호: 오류 시 경고만 하고 안전한 기본값 반환
function guard(fn, fb) {
  return function () {
    try { return fn.apply(this, arguments); }
    catch (e) { try { console.warn('[LottoAnim]', e); } catch (x) {} return fb ? fb() : undefined; }
  };
}

/* ---------- 공용 rAF 루프: tick(dt)가 false를 반환하면 제거. 탭이 숨겨지면 멈춤 ---------- */
var ticks = [], loopOn = false, lastT = 0;
function addTick(fn) { ticks.push(fn); kick(); }
function kick() { if (!loopOn && ticks.length && !D.hidden) { loopOn = true; lastT = 0; raf(loop); } }
function loop(t) {
  loopOn = false;
  if (D.hidden || !ticks.length) return;
  t = t || now();
  var dt = lastT ? M.min(0.05, M.max(0, (t - lastT) / 1000)) : 1 / 60;
  lastT = t;
  ticks.slice().forEach(function (fn) {
    var keep; try { keep = fn(dt); } catch (e) { keep = false; }
    if (keep === false) { var i = ticks.indexOf(fn); if (i >= 0) ticks.splice(i, 1); }
  });
  if (ticks.length) { loopOn = true; raf(loop); }
}
D.addEventListener('visibilitychange', function () { if (!D.hidden) kick(); });

/* ---------- 2. revealBalls: 행별로 공이 굴러 들어옴 ---------- */
var DUR = 460; // .lfx-in 길이(ms)
function revealBalls(container, opts) {
  opts = opts || {};
  var root = $(container);
  if (!root || !root.querySelectorAll) return done();
  if (root._lfxIO) { root._lfxIO.disconnect(); root._lfxIO = null; }
  var tok = root._lfxTok = {}; // 재호출 시 이전 예약 소리 취소
  var balls = root.querySelectorAll('.ball');
  if (!balls.length || reduced()) return done();
  var step = opts.stagger || 70, gap = opts.rowGap || 90, sel = opts.row || '.game';
  var maxSnd = opts.maxSounds == null ? 12 : opts.maxSounds;
  var rows = [], keys = [], i, b, r, k;
  for (i = 0; i < balls.length; i++) {
    b = balls[i]; r = (b.closest && b.closest(sel)) || b.parentNode;
    if (!root.contains(r)) r = b.parentNode;
    k = keys.indexOf(r);
    if (k < 0) { keys.push(r); rows.push([b]); } else rows[k].push(b);
    b.classList.remove('lfx-in'); b.style.animationDelay = ''; b.classList.add('lfx-pre');
  }
  var clock = 0, sounds = 0, lastSnd = -1e9, firstRow = true;

  // 새로 보인 행들을 시차 재생하고 마지막 종료까지 남은 ms 반환
  function play(list) {
    var t0 = now(), endMax = 0;
    if (clock < t0) clock = t0;
    list.forEach(function (ri) {
      var row = rows[ri], start = M.min(clock, t0 + 600) - t0;
      clock = t0 + start + gap;
      row.forEach(function (el, q) {
        var d = start + q * step, n = parseInt(el.textContent, 10) || 0;
        el.style.animationDelay = M.round(d) + 'ms';
        el.classList.add('lfx-in');
        // 소리: 첫 행은 공마다, 이후엔 행당 1번(280ms 간격, 최대 maxSounds)
        if (sounds < maxSnd && (firstRow || (q === 0 && t0 + d - lastSnd > 280))) {
          sounds++; lastSnd = t0 + d;
          setTimeout(function () { if (root._lfxTok === tok) snd(opts, 'ball', { i: q, n: n }); }, d);
        }
      });
      firstRow = false;
      var end = start + (row.length - 1) * step + DUR + 40;
      setTimeout(function () {
        row.forEach(function (el) { el.classList.remove('lfx-pre', 'lfx-in'); el.style.animationDelay = ''; });
      }, end);
      endMax = M.max(endMax, end);
    });
    return endMax;
  }

  return new Promise(function (resolve) {
    if (!W.IntersectionObserver || opts.all) { setTimeout(resolve, play(rows.map(function (_, i) { return i; }))); return; }
    var first = true, left = rows.length;
    var io = new IntersectionObserver(function (ents) {
      var list = [];
      ents.forEach(function (e) {
        var ri = keys.indexOf(e.target);
        if (e.isIntersecting && ri >= 0 && !rows[ri].on) { rows[ri].on = 1; list.push(ri); io.unobserve(e.target); left--; }
      });
      list.sort(function (a, b) { return a - b; });
      var end = list.length ? play(list) : 0;
      if (first) { first = false; setTimeout(resolve, end); } // 처음 보이던 행이 끝나면 resolve
      if (!left) { io.disconnect(); if (root._lfxIO === io) root._lfxIO = null; }
    }, { rootMargin: '0px 0px -6% 0px' });
    root._lfxIO = io;
    keys.forEach(function (r) { io.observe(r); });
    setTimeout(resolve, 4000); // 안전장치
  });
}

/* ---------- 캔버스용 공 이미지 (색 + 광택 + 숫자) ---------- */
function ballSprite(n, r, k) {
  var s = M.ceil((r * 2 + 2) * k), c = D.createElement('canvas'), g, m = s / 2, rr = r * k, gr;
  c.width = c.height = s; g = c.getContext('2d');
  g.beginPath(); g.arc(m, m, rr, 0, TAU); g.fillStyle = COL[grp(n)]; g.fill();
  gr = g.createRadialGradient(m - rr * .38, m - rr * .45, 0, m - rr * .38, m - rr * .45, rr * .75);
  gr.addColorStop(0, 'rgba(255,255,255,.85)'); gr.addColorStop(.35, 'rgba(255,255,255,.25)'); gr.addColorStop(1, 'rgba(255,255,255,0)');
  g.fillStyle = gr; g.fill();
  gr = g.createRadialGradient(m, m + rr * 1.2, rr * .2, m, m + rr * 1.2, rr * 1.6);
  gr.addColorStop(0, 'rgba(0,0,0,.3)'); gr.addColorStop(1, 'rgba(0,0,0,0)');
  g.fillStyle = gr; g.fill();
  g.font = '700 ' + M.round(rr * 1.02) + 'px "Malgun Gothic","Apple SD Gothic Neo",system-ui,sans-serif';
  g.textAlign = 'center'; g.textBaseline = 'middle';
  g.fillStyle = 'rgba(0,0,0,.3)'; g.fillText(n, m, m + k * 1.1);
  g.fillStyle = '#fff'; g.fillText(n, m, m);
  return c;
}

/* ---------- 3. machine: 유리구 추첨기 ---------- */
function dummyCtl() { return { el: null, row: null, stop: done, drawOut: done }; }
function machine(host, opts) {
  opts = opts || {};
  host = $(host);
  if (!host) return dummyCtl();
  var still = reduced(), MIXTXT = opts.text || '번호를 섞는 중';
  var wrap = D.createElement('div'), cv = D.createElement('canvas'), cap = null;
  wrap.className = 'lfx-mach'; cv.setAttribute('aria-hidden', 'true'); wrap.appendChild(cv);
  if (opts.text !== false) { cap = D.createElement('div'); cap.className = 'lfx-mcap'; cap.textContent = MIXTXT; wrap.appendChild(cap); }
  var row = $(opts.row);
  if (!row) { row = D.createElement('div'); row.className = 'lfx-mrow'; wrap.appendChild(row); }
  host.appendChild(wrap);
  var ctx = cv.getContext('2d');
  if (!ctx) { rm(wrap); return dummyCtl(); }

  var k = dpr(), w = 0, h = 0, cx = 0, cy = 0, R = 0, br = 0, sc = 1, P = [], balls = [], drops = [], sprites = {};
  var queue = [], nextAt = 0, simT = 0, pend = 0, finish = null, stopped = false, roll = null;
  function spr(n) { return sprites[n] || (sprites[n] = ballSprite(n, br, k)); }
  function num() { return 1 + M.floor(M.random() * 45); }

  // 크기: 호스트 폭에 맞춤, 높이 최대 260px. 배출관 P0→P2 (2차 곡선)
  function layout() {
    var nw = M.max(200, M.round(wrap.clientWidth || host.clientWidth || 300));
    if (nw === w) return;
    var nh = M.round(M.min(opts.maxHeight || 260, nw * 0.72)), nR = M.min(nh * 0.4, nw * 0.3);
    var f = R ? nR / R : 1, ox = cx, oy = cy;
    w = nw; h = nh; R = nR; sc = R / 100; br = R * 0.125; cx = w / 2; cy = R + 8; k = dpr(); sprites = {};
    cv.width = M.round(w * k); cv.height = M.round(h * k); cv.style.height = h + 'px';
    P = [{ x: cx + R * 0.825, y: cy + R * 0.565 }, { x: cx + R * 1.3, y: cy + R * 0.95 }, { x: cx + R * 1.5, y: h - br - 6 }];
    balls.forEach(function (b) { b.x = cx + (b.x - ox) * f; b.y = cy + (b.y - oy) * f; });
  }
  layout();
  for (var i = 0; i < (opts.balls || 20); i++) {
    var an = rnd(0, TAU), d = rnd(0, R * 0.6);
    balls.push({ x: cx + M.cos(an) * d, y: cy + M.sin(an) * d, vx: rnd(-200, 200) * sc, vy: rnd(-200, 200) * sc, a: rnd(0, 6), n: num() });
  }

  // 물리: 중력 + 바닥 공기 분사 + 소용돌이, 공끼리/유리벽 탄성 충돌
  function physics(dt, mix) {
    var g = 1100 * sc, lim = R - br - 2, e = 0.85, vmax = 900 * sc, dd = br * 2, i, j, b, c;
    for (i = 0; i < balls.length; i++) {
      b = balls[i];
      var ry = (b.y - cy) / R, rx = (b.x - cx) / R;
      b.vy += g * dt;
      if (mix) {
        if (ry > 0.1) { b.vy -= 5200 * sc * ry * rnd(0.4, 1.4) * dt; b.vx += rnd(-1, 1) * 1400 * sc * dt; }
        b.vx -= ry * 400 * sc * dt; b.vy += rx * 400 * sc * dt;
      }
      var sp = M.sqrt(b.vx * b.vx + b.vy * b.vy);
      if (sp > vmax) { b.vx *= vmax / sp; b.vy *= vmax / sp; }
      b.x += b.vx * dt; b.y += b.vy * dt; b.a += b.vx * dt / br;
    }
    for (i = 0; i < balls.length; i++) for (j = i + 1; j < balls.length; j++) {
      b = balls[i]; c = balls[j];
      var dx = c.x - b.x, dy = c.y - b.y, q = dx * dx + dy * dy;
      if (q >= dd * dd || !q) continue;
      var ds = M.sqrt(q), nx = dx / ds, ny = dy / ds, o = (dd - ds) / 2, vn = (c.vx - b.vx) * nx + (c.vy - b.vy) * ny;
      b.x -= nx * o; b.y -= ny * o; c.x += nx * o; c.y += ny * o;
      if (vn < 0) { var im = -(1 + e) * vn / 2; b.vx -= im * nx; b.vy -= im * ny; c.vx += im * nx; c.vy += im * ny; }
    }
    balls.forEach(function (b) {
      var wx = b.x - cx, wy = b.y - cy, wd = M.sqrt(wx * wx + wy * wy);
      if (wd <= lim) return;
      var ux = wx / wd, uy = wy / wd, vv = b.vx * ux + b.vy * uy;
      b.x = cx + ux * lim; b.y = cy + uy * lim;
      if (vv > 0) { b.vx = (b.vx - (1 + e) * vv * ux) * 0.97; b.vy = (b.vy - (1 + e) * vv * uy) * 0.97; }
    });
  }

  function drawBall(b) {
    var im = spr(b.n), z = im.width / k;
    ctx.save(); ctx.translate(b.x, b.y); ctx.rotate(b.a || 0); if (b.s) ctx.scale(b.s, b.s);
    ctx.drawImage(im, -z / 2, -z / 2, z, z); ctx.restore();
  }
  function tube(lw, col) {
    ctx.beginPath(); ctx.moveTo(P[0].x, P[0].y); ctx.quadraticCurveTo(P[1].x, P[1].y, P[2].x, P[2].y);
    ctx.lineWidth = lw; ctx.strokeStyle = col; ctx.lineCap = 'round'; ctx.stroke();
  }
  function ell(x, y, rx, ry, rot, end, col) { ctx.fillStyle = col; ctx.beginPath(); ctx.ellipse(x, y, rx, ry, rot, 0, end); ctx.fill(); }
  function arc(r, a0, a1, lw, col) { ctx.lineWidth = lw; ctx.strokeStyle = col; ctx.beginPath(); ctx.arc(cx, cy, r, a0, a1); ctx.stroke(); }

  function render() {
    var top = cy + R * 0.82, bot = h - 4, gr;
    ctx.setTransform(k, 0, 0, k, 0, 0); ctx.clearRect(0, 0, w, h);
    // 바닥 그림자 + 받침대
    ell(cx, bot, R * 0.95, 4, 0, TAU, 'rgba(29,36,51,.12)');
    gr = ctx.createLinearGradient(cx - R, 0, cx + R, 0);
    gr.addColorStop(0, '#141a26'); gr.addColorStop(0.45, '#3a4560'); gr.addColorStop(1, '#141a26');
    ctx.fillStyle = gr; ctx.beginPath();
    ctx.moveTo(cx - R * 0.42, top); ctx.lineTo(cx + R * 0.42, top); ctx.lineTo(cx + R * 0.85, bot); ctx.lineTo(cx - R * 0.85, bot); ctx.fill();
    ctx.fillStyle = '#2f5bd3'; ctx.fillRect(cx - R * 0.7, bot - (bot - top) * 0.42, R * 1.4, M.max(2, 3 * sc));
    // 배출관 + 받침 컵
    tube(br * 2 + 6, 'rgba(47,91,211,.4)'); tube(br * 2 + 2, 'rgba(235,242,255,.92)');
    ell(P[2].x, P[2].y + br * 0.55, br * 1.5, br * 0.6, 0, M.PI, '#1d2433');
    // 유리구 뒷면 → 공 → 앞면 테두리/반사광
    gr = ctx.createRadialGradient(cx - R * 0.3, cy - R * 0.35, R * 0.1, cx, cy, R);
    gr.addColorStop(0, 'rgba(235,244,255,.55)'); gr.addColorStop(1, 'rgba(150,180,230,.32)');
    ctx.fillStyle = gr; ctx.beginPath(); ctx.arc(cx, cy, R, 0, TAU); ctx.fill();
    balls.forEach(drawBall);
    arc(R, 0, TAU, 2.5, 'rgba(47,91,211,.45)');
    arc(R * 0.86, 3.6, 4.4, M.max(3, R * 0.06), 'rgba(255,255,255,.75)');
    arc(R * 0.86, 0.3, 0.75, M.max(2, R * 0.03), 'rgba(255,255,255,.45)');
    ell(cx - R * 0.32, cy - R * 0.58, R * 0.1, R * 0.05, -0.6, TAU, 'rgba(255,255,255,.6)');
    ell(cx, top, R * 0.44, M.max(4, R * 0.07), 0, TAU, '#1d2433'); // 목 고리
    drops.forEach(drawBall);
    tube(M.max(1.5, br * 0.25), 'rgba(255,255,255,.55)');
  }

  // 배출: 섞이던 공 하나 → 배출구로 빨려감(0.32s) → 관을 굴러 내려감(0.4s) → 줄에 추가
  function moveDrops(dt) {
    for (var i = drops.length - 1; i >= 0; i--) {
      var q = drops[i], u;
      q.t += dt;
      if (q.t < 0.32) {
        u = q.t / 0.32; var e = u * u * (3 - 2 * u);
        q.x = q.sx + (P[0].x - q.sx) * e; q.y = q.sy + (P[0].y - q.sy) * e; q.s = 1 + 0.15 * M.sin(u * M.PI);
      } else if (q.t < 0.72) {
        u = (q.t - 0.32) / 0.4; u *= u; var v = 1 - u;
        q.x = v * v * P[0].x + 2 * v * u * P[1].x + u * u * P[2].x;
        q.y = v * v * P[0].y + 2 * v * u * P[1].y + u * u * P[2].y;
        q.a += dt * 14; q.s = 0;
      } else {
        drops.splice(i, 1); pop(q.n, q.i);
        balls.push({ x: cx + rnd(-R, R) * 0.3, y: cy - R * 0.5, vx: rnd(-100, 100) * sc, vy: 0, a: 0, n: num() });
      }
    }
  }
  function pop(n, i) {
    var s = D.createElement('span');
    s.className = 'ball ' + ballClass(n) + (opts.small ? ' sm' : '') + (still ? '' : ' lfx-drop');
    s.textContent = n; row.appendChild(s);
    snd(opts, 'ball', { i: i, n: n });
    if (--pend <= 0 && finish) { var f = finish; finish = null; setTimeout(f, still ? 0 : 460); }
  }

  function tick(dt) {
    if (stopped) return false;
    if (wrap.isConnected === false) { cleanup(); return false; } // DOM에서 빠지면 정리
    simT += dt;
    if (queue.length && simT >= nextAt) {
      var it = queue.shift(), src = balls.length ? balls.splice(M.floor(M.random() * balls.length), 1)[0] : { x: cx, y: cy };
      drops.push({ n: it.n, i: it.i, x: src.x, y: src.y, sx: src.x, sy: src.y, a: src.a || 0, t: 0 });
      nextAt = simT + it.gap;
    }
    physics(dt, true); moveDrops(dt); render();
  }

  var ro = null, onRs = function () { layout(); if (still) render(); };
  if (W.ResizeObserver) { ro = new ResizeObserver(function () { raf(onRs); }); ro.observe(wrap); }
  else W.addEventListener('resize', onRs);
  function cleanup() {
    stopped = true; sndStop(roll); roll = null; queue.length = 0;
    if (ro) ro.disconnect(); else W.removeEventListener('resize', onRs);
    if (finish) { var f = finish; finish = null; f(); }
  }

  if (still) { for (i = 0; i < 240; i++) physics(1 / 60, false); render(); } // 동작 줄이기: 정지 화면
  else { roll = snd(opts, 'roll', { ms: opts.rollMs || 6000 }); addTick(tick); }

  return {
    el: wrap, row: row,
    // nums를 하나씩 배출해 row에 놓고, 끝나면 resolve(row)
    drawOut: guard(function (nums, o) {
      o = o || {};
      nums = (nums || []).map(Number).filter(function (x) { return x >= 1 && x <= 45; });
      if (stopped || !nums.length) return Promise.resolve(row);
      if (!o.keep) row.textContent = '';
      if (cap) cap.textContent = o.text || '번호 뽑는 중';
      var gapS = (o.interval || opts.interval || 600) / 1000;
      return new Promise(function (res) {
        var prev = finish;
        finish = function () { if (prev) prev(); if (cap) cap.textContent = MIXTXT; res(row); };
        pend += nums.length;
        nums.forEach(function (n, i) { if (still) pop(n, i); else queue.push({ n: n, i: i, gap: gapS }); });
        if (nextAt < simT) nextAt = simT;
      });
    }, done),
    // 페이드아웃 후 제거. {keepRow:true}면 뽑힌 공 줄은 호스트에 남김
    stop: guard(function (o) {
      if (stopped) return done();
      cleanup();
      if (o && o.keepRow && row.parentNode === wrap) host.insertBefore(row, wrap);
      if (still) { rm(wrap); return done(); }
      wrap.classList.add('lfx-out');
      return new Promise(function (res) { setTimeout(function () { rm(wrap); res(); }, 420); });
    }, done)
  };
}

/* ---------- 4. confetti: 전체 화면 꽃가루 ---------- */
var CF = ['#f2b705', '#3d7be0', '#e2463c', '#2fa55a', '#2f5bd3', '#ff8fb1', '#ffd84a', '#7c5cff'];
var CFG = [ // rank 1..5 → b:폭발 수, n:폭발당 입자, v:속도, t:지속(s)
  { b: 4, n: 90, v: 1.2, t: 3 }, { b: 3, n: 70, v: 1.05, t: 2.4 }, { b: 2, n: 55, v: .9, t: 2 },
  { b: 1, n: 45, v: .8, t: 1.6 }, { b: 1, n: 22, v: .6, t: 1.2 }];
function confetti(opts) {
  opts = opts || {};
  var rank = M.max(1, M.min(5, M.round(+opts.rank || 3)));
  snd(opts, 'win', { rank: rank });
  if (reduced() || !D.body) return done();
  var c = CFG[rank - 1], k = dpr(), vw = W.innerWidth, vh = W.innerHeight, cv = D.createElement('canvas');
  cv.setAttribute('aria-hidden', 'true');
  cv.style.cssText = 'position:fixed;left:0;top:0;width:100%;height:100%;pointer-events:none;z-index:2147483000';
  cv.width = M.round(vw * k); cv.height = M.round(vh * k);
  D.body.appendChild(cv);
  var ctx = cv.getContext('2d');
  if (!ctx) { rm(cv); return done(); }
  var ox = opts.x == null ? 0.5 : +opts.x, oy = opts.y == null ? 0.4 : +opts.y, src = $(opts.el);
  if (src && src.getBoundingClientRect) { var rc = src.getBoundingClientRect(); ox = (rc.left + rc.width / 2) / vw; oy = (rc.top + rc.height / 2) / vh; }
  var ps = [], sz = M.min(1.2, M.max(0.8, vw / 400)), u = M.min(vw, vh) / 400;
  // 폭발: [시각(s), x, y, 방향(rad), 퍼짐(rad)] — 1·2등은 양쪽 아래 대포 추가
  var bursts = [[0, ox, oy, -1.57, TAU], [0.15, 0, 1, -1.05, 0.7], [0.15, 1, 1, -2.09, 0.7], [0.8, ox, M.max(0.2, oy - 0.1), -1.57, TAU]];
  bursts = rank <= 2 ? bursts.slice(0, c.b) : rank === 3 ? [bursts[0], bursts[3]] : [bursts[0]];
  function burst(b) {
    for (var i = 0; i < c.n; i++) {
      var a = b[3] + rnd(-b[4], b[4]) / 2, edge = b[4] < 3, v = rnd(160, edge ? 900 : 560) * c.v * u, rs = M.random();
      ps.push({ x: b[1] * vw, y: b[2] * vh, vx: M.cos(a) * v, vy: M.sin(a) * v - (edge ? 0 : 140 * u),
        r: rnd(0, TAU), vr: rnd(-12, 12), w: rnd(7, 12) * sz * (rank === 5 ? .8 : 1), h: rnd(4, 7) * sz,
        c: CF[M.floor(M.random() * CF.length)], sh: rs < 0.18 ? 2 : rs < 0.42 ? 1 : 0, f: rnd(0, TAU), life: 0, max: c.t * rnd(0.7, 1.05) });
    }
  }
  function star(x, y, s) { // 반짝이(4각 별)
    ctx.beginPath(); ctx.moveTo(x, y - s);
    ctx.quadraticCurveTo(x, y, x + s, y); ctx.quadraticCurveTo(x, y, x, y + s);
    ctx.quadraticCurveTo(x, y, x - s, y); ctx.quadraticCurveTo(x, y, x, y - s); ctx.fill();
  }
  var t = 0, bi = 0, G = 520 * u;
  return new Promise(function (res) {
    addTick(function (dt) {
      t += dt;
      while (bi < bursts.length && t >= bursts[bi][0]) burst(bursts[bi++]);
      ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.clearRect(0, 0, cv.width, cv.height);
      for (var i = ps.length - 1; i >= 0; i--) {
        var p = ps[i], drag = p.sh === 2 ? 3 : 2.2;
        p.life += dt;
        if (p.life > p.max || p.y > vh + 30) { ps.splice(i, 1); continue; }
        p.vx -= p.vx * drag * dt; p.vy += (G - p.vy * drag * 0.8) * dt;
        p.x += (p.vx + M.sin(p.f + p.life * 6) * 30 * u) * dt; p.y += p.vy * dt; p.r += p.vr * dt;
        var al = M.min(1, (p.max - p.life) / 0.5);
        if (p.sh === 2) {
          ctx.setTransform(k, 0, 0, k, 0, 0); ctx.globalAlpha = al * (0.55 + 0.45 * M.sin(p.life * 22 + p.f));
          ctx.fillStyle = '#ffc21a'; star(p.x, p.y, p.w * 0.8);
        } else { // 회전 + 뒤집힘(fy)
          var co = M.cos(p.r), si = M.sin(p.r), fy = M.cos(p.f + p.life * 9);
          ctx.setTransform(k * co, k * si, -k * si * fy, k * co * fy, k * p.x, k * p.y);
          ctx.globalAlpha = al; ctx.fillStyle = p.c;
          if (p.sh) { ctx.beginPath(); ctx.arc(0, 0, p.h * 0.7, 0, TAU); ctx.fill(); }
          else ctx.fillRect(-p.w / 2, -p.h / 2, p.w, p.h);
        }
      }
      ctx.globalAlpha = 1;
      if ((bi >= bursts.length && !ps.length) || t > c.t + 2 || !cv.parentNode) { rm(cv); res(); return false; }
    });
  });
}

/* ---------- 5. scanFx: QR 프레임 스캔선 + 모서리 ---------- */
var NILSCAN = function () { return { hit: noop, reset: noop, stop: noop }; };
function scanFx(el) {
  el = $(el);
  if (!el) return NILSCAN();
  if (el._lfxScan) el._lfxScan.stop();
  if (getComputedStyle(el).position === 'static') el.style.position = 'relative';
  var ov = D.createElement('div');
  ov.className = 'lfx-scan'; ov.setAttribute('aria-hidden', 'true');
  ov.innerHTML = '<i class="lfx-flash"></i><i class="lfx-line"></i><i class="lfx-c tl"></i><i class="lfx-c tr"></i><i class="lfx-c bl"></i><i class="lfx-c br"></i>';
  el.appendChild(ov);
  var ctl = {
    // 초록 번쩍 + 모서리 고정 (reset/stop 전까지 유지)
    hit: guard(function () { ov.classList.remove('lfx-hit'); void ov.offsetWidth; ov.classList.add('lfx-hit'); }),
    reset: guard(function () { ov.classList.remove('lfx-hit'); }),
    stop: guard(function () { rm(ov); if (el._lfxScan === ctl) el._lfxScan = null; })
  };
  return (el._lfxScan = ctl);
}

/* ---------- 6. countUp: 숫자 올라가기 (ko-KR 천 단위) ---------- */
function countUp(el, to, opts) {
  opts = opts || {};
  el = $(el);
  if (!el) return done();
  to = +to || 0;
  var dec = opts.decimals || 0, id = {}, t = 0, dur = opts.duration || 900;
  function fmt(v) {
    v = dec ? +v.toFixed(dec) : M.round(v);
    return (opts.prefix || '') + v.toLocaleString('ko-KR', { minimumFractionDigits: dec, maximumFractionDigits: dec }) + (opts.suffix || '');
  }
  var from = opts.from != null ? +opts.from : (parseFloat(String(el.textContent).replace(/[^\d.\-]/g, '')) || 0);
  el.classList.add('lfx-num');
  el._lfxCount = id; // 같은 요소에 새 countUp이 오면 이전 것은 중단
  if (reduced() || from === to) { el.textContent = fmt(to); return done(); }
  return new Promise(function (res) {
    addTick(function (dt) {
      if (el._lfxCount !== id) { res(); return false; }
      t += dt * 1000;
      var p = M.min(1, t / dur);
      el.textContent = fmt(from + (to - from) * (1 - M.pow(1 - p, 3)));
      if (p >= 1) { res(); return false; }
    });
  });
}

/* ---------- 7. pressFx: 버튼 누름 효과 1회 설치 (CSS는 anim.css) ---------- */
var pressOn = false;
function pressFx() {
  if (pressOn) return;
  pressOn = true;
  D.documentElement.classList.add('lfx-press');
  D.addEventListener('touchstart', noop, { passive: true }); // iOS Safari :active 활성화
}

/* ---------- 8. tabSwitch: 섹션이 보일 때 살짝 페이드/슬라이드 ---------- */
function tabSwitch(el, opts) {
  opts = opts || {};
  el = $(el);
  if (!el || reduced()) return done();
  var from = opts.dx ? 'translateX(' + opts.dx + 'px)' : 'translateY(8px)';
  if (el.animate) {
    var a = el.animate([{ opacity: 0, transform: from }, { opacity: 1, transform: 'none' }], { duration: opts.duration || 260, easing: 'cubic-bezier(.2,.7,.3,1)' });
    return new Promise(function (res) { a.onfinish = a.oncancel = function () { res(); }; });
  }
  el.classList.remove('lfx-tab'); void el.offsetWidth; el.classList.add('lfx-tab');
  return new Promise(function (res) { setTimeout(function () { el.classList.remove('lfx-tab'); res(); }, 300); });
}

W.LottoAnim = {
  version: '1.0',
  reduced: reduced,
  ballClass: ballClass,
  revealBalls: guard(revealBalls, done),
  machine: guard(machine, dummyCtl),
  confetti: guard(confetti, done),
  scanFx: guard(scanFx, NILSCAN),
  countUp: guard(countUp, done),
  pressFx: guard(pressFx),
  tabSwitch: guard(tabSwitch, done)
};
})(typeof window !== 'undefined' ? window : null, typeof document !== 'undefined' ? document : null);

/* 로또 6/45 분석 엔진 통합판 (v1 방식 + v2 방식, 동행복권 공식 데이터 기준) — 브라우저(HTML)와 ego-browser nodejs 양쪽에서 같은 코드로 동작 */
(function (root) {
  "use strict";
  const N = 45, K = 6;
  const LOW_MAX = 22; // 저: 1~22, 고: 23~45 (로또타파 기준과 대조해 확정)

  /* ---------- 난수 (재현 가능한 시드) ---------- */
  function rng(seed) {
    let s = seed >>> 0 || 1;
    return function () { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; };
  }

  /* ---------- 한 조합의 패턴 지표 ---------- */
  function runPairs(nums) { let k = 0; for (let i = 1; i < nums.length; i++) if (nums[i] === nums[i - 1] + 1) k++; return k; }
  function maxRun(nums) { let best = 1, cur = 1; for (let i = 1; i < nums.length; i++) { cur = nums[i] === nums[i - 1] + 1 ? cur + 1 : 1; if (cur > best) best = cur; } return best; }
  function acValue(nums) { const d = new Set(); for (let i = 0; i < nums.length; i++) for (let j = i + 1; j < nums.length; j++) d.add(nums[j] - nums[i]); return d.size - (nums.length - 1); }
  function endingPattern(nums) {
    const c = new Array(10).fill(0); nums.forEach(n => c[n % 10]++);
    const g = c.filter(x => x >= 2).sort((a, b) => b - a);
    if (!g.length) return "없음";
    if (g[0] === 2) return "2수" + g.length + "쌍";
    if (g[0] === 3 && g.length === 1) return "3수1쌍";
    if (g[0] === 3 && g[1] === 2) return "3수,2수1쌍";
    if (g[0] === 3 && g[1] === 3) return "3수2쌍";
    if (g[0] === 4 && g.length === 1) return "4수1쌍";
    if (g[0] === 4) return "4수,2수1쌍";
    return g[0] + "수1쌍";
  }
  function zoneCounts(nums) { const z = [0, 0, 0, 0, 0]; nums.forEach(n => z[Math.min(4, Math.floor((n - 1) / 10))]++); return z; }
  /* 번호대(직접 다시 뽑기 ⑥): 1~9 · 10~19 · 20~29 · 30~39 · 40~45 각 몇 개 */
  const DEC = [[1, 9], [10, 19], [20, 29], [30, 39], [40, 45]];
  function decCounts(nums) { const z = [0, 0, 0, 0, 0]; nums.forEach(n => z[Math.floor(n / 10)]++); return z; }
  function decOk(nums, dec) { if (!dec) return true; const z = decCounts(nums); return dec.every((v, i) => v == null || z[i] === v); }
  /* 로또 용지(가로 7칸): 1~7 / 8~14 / … / 43~45. 줄 r, 칸 c
     line  = 가로·세로·대각선 한 직선 위에 놓인 최대 개수
     chain = 그 직선에서 서로 붙어서 이어진 최대 개수
     rows / cols = 번호가 놓인 가로줄 수 / 세로칸 수,  adj = 용지에서 맞닿은(대각선 포함) 쌍의 수 */
  const SLIP_DIRS = [[0, 1], [1, 0], [1, 1], [1, -1]];
  function slipFeat(nums) {
    const on = new Array(N + 2).fill(false); nums.forEach(n => on[n] = true);
    const at = (r, c) => c >= 0 && c < 7 && r >= 0 && r * 7 + c + 1 <= N && on[r * 7 + c + 1];
    const rs = new Set(), cs = new Set(), lines = [{}, {}, {}, {}];
    let line = 1, chain = 1, adj = 0;
    nums.forEach(n => {
      const r = Math.floor((n - 1) / 7), c = (n - 1) % 7; rs.add(r); cs.add(c);
      [r, c, r - c, r + c].forEach((k, i) => { lines[i][k] = (lines[i][k] || 0) + 1; if (lines[i][k] > line) line = lines[i][k]; });
      SLIP_DIRS.forEach(([dr, dc]) => {
        if (at(r + dr, c + dc)) adj++;
        if (at(r - dr, c - dc)) return; /* 이어진 줄의 첫 칸에서만 길이를 셈 */
        let len = 1; while (at(r + dr * len, c + dc * len)) len++;
        if (len > chain) chain = len;
      });
    });
    return { rows: rs.size, cols: cs.size, line, chain, adj };
  }
  function sumBin(s) { return s <= 40 ? "21~40" : s >= 241 ? "241~" : (Math.floor((s - 1) / 20) * 20 + 1) + "~" + (Math.floor((s - 1) / 20) * 20 + 20); }

  /* 로또타파 방식 이월수/이웃수: 이번 회차(본번호+보너스) vs 지난 회차(본번호+보너스) 7개 기준 — 사이트2와 전 기간 일치 확인 */
  function carryNeighbor7(cur, prev) {
    const c = cur.nums.concat([cur.bonus]), p = prev.nums.concat([prev.bonus]);
    const ps = new Set(p), nb = new Set(); p.forEach(n => { nb.add(n - 1); nb.add(n + 1); });
    return { carry: c.filter(x => ps.has(x)).length, neighbor: c.filter(x => nb.has(x)).length };
  }

  function features(nums, prev) {
    const s = nums.reduce((a, b) => a + b, 0);
    const f = {
      sum: s, sumBin: sumBin(s),
      odd: nums.filter(n => n % 2).length,
      low: nums.filter(n => n <= LOW_MAX).length,
      run: maxRun(nums), pairs: runPairs(nums),
      ac: acValue(nums),
      ending: endingPattern(nums),
      endSum: nums.reduce((a, n) => a + n % 10, 0),
      span: nums[5] - nums[0], first: nums[0], last: nums[5],
      s123: nums[0] + nums[1] + nums[2], s456: nums[3] + nums[4] + nums[5],
      zones: zoneCounts(nums),
    };
    f.maxZone = Math.max.apply(null, f.zones);
    f.emptyZones = f.zones.filter(x => x === 0).length;
    if (prev) {
      const ps = new Set(prev.nums), nb = new Set();
      prev.nums.forEach(n => { if (n > 1) nb.add(n - 1); if (n < N) nb.add(n + 1); });
      f.carry = nums.filter(n => ps.has(n)).length;
      f.neighbor = nums.filter(n => nb.has(n)).length;
    }
    const sl = slipFeat(nums); f.line = sl.line; f.chain = sl.chain; f.rows = sl.rows; f.cols = sl.cols; f.adj = sl.adj;
    return f;
  }

  /* ---------- 데이터 검증 ---------- */
  function validate(draws) {
    const errors = [];
    draws.forEach((d, i) => {
      if (d.drw !== i + 1) errors.push(`${d.drw}회: 회차 순서 오류(기대 ${i + 1})`);
      if (!Array.isArray(d.nums) || d.nums.length !== 6) errors.push(`${d.drw}회: 번호 6개 아님`);
      else {
        if (new Set(d.nums).size !== 6) errors.push(`${d.drw}회: 중복 번호`);
        if (d.nums.some(n => !(n >= 1 && n <= 45))) errors.push(`${d.drw}회: 범위 밖 번호`);
        for (let k = 1; k < 6; k++) if (d.nums[k] <= d.nums[k - 1]) { errors.push(`${d.drw}회: 오름차순 아님`); break; }
        if (!(d.bonus >= 1 && d.bonus <= 45) || d.nums.includes(d.bonus)) errors.push(`${d.drw}회: 보너스 오류`);
      }
    });
    return errors;
  }

  /* ---------- 번호별 통계 (기간 W) ---------- */
  function numberStats(draws, W) {
    const n = draws.length, win = draws.slice(Math.max(0, n - W));
    const cnt = new Array(N + 1).fill(0);
    win.forEach(d => d.nums.forEach(x => cnt[x]++));
    const gap = new Array(N + 1).fill(n);
    for (let i = n - 1; i >= 0; i--) draws[i].nums.forEach(x => { if (gap[x] === n) gap[x] = n - 1 - i; });
    const exp = win.length * K / N;
    const sd = Math.sqrt(win.length * (K / N) * (1 - K / N));
    return { W: win.length, cnt, gap, exp, z: cnt.map(c => sd ? (c - exp) / sd : 0) };
  }

  /* ---------- 패턴 분포 (기간 W) ---------- */
  function patternDist(draws, W) {
    const n = draws.length, start = Math.max(0, n - W);
    const keys = ["odd", "low", "run", "ac", "ending", "sumBin", "carry", "neighbor", "maxZone", "emptyZones"];
    const dist = {}; keys.forEach(k => dist[k] = {});
    const sums = [], spans = [];
    for (let i = start; i < n; i++) {
      const f = features(draws[i].nums, i > 0 ? draws[i - 1] : null);
      keys.forEach(k => { const v = f[k] === undefined ? 0 : f[k]; dist[k][v] = (dist[k][v] || 0) + 1; });
      sums.push(f.sum); spans.push(f.span);
    }
    return { W: n - start, dist, sums, spans };
  }

  /* ---------- 번호 점수 모델 ----------
     여러 기간의 출현 편차(z)와 미출현 기간을 섞어 점수화.
     weights: { hot: 단기 출현 가중, long: 장기 출현 가중, due: 미출현(오래 안 나온) 가중 } */
  const WINDOWS = [5, 10, 15, 20, 30, 50, 100];
  function numberScores(draws, weights) {
    const w = Object.assign({ hot: 1, long: 0.5, due: 0.5 }, weights || {});
    const st = {}; WINDOWS.concat([draws.length]).forEach(W => st[W] = numberStats(draws, W));
    const all = st[draws.length];
    const score = new Array(N + 1).fill(0);
    for (let x = 1; x <= N; x++) {
      const hot = (st[5].z[x] + st[10].z[x] + st[15].z[x] + st[20].z[x]) / 4;
      const mid = (st[30].z[x] + st[50].z[x] + st[100].z[x]) / 3;
      const lng = all.z[x];
      const g = all.gap[x];
      const due = g >= 15 ? 1 + (g - 15) / 10 : g >= 8 ? 0.4 : 0; // 장기 미출현 보정
      score[x] = w.hot * hot + w.long * (0.6 * mid + 0.4 * lng) + w.due * due;
    }
    return { score, st };
  }

  /* ---------- 필터 (과거 1등 분포의 '주류' 구간) ---------- */
  function buildFilter(draws, sumQ) {
    const pd = patternDist(draws, draws.length);
    const q = (arr, p) => { const s = arr.slice().sort((a, b) => a - b); return s[Math.floor(p * (s.length - 1))]; };
    return {
      sumMin: q(pd.sums, 0.10), sumMax: q(pd.sums, sumQ || 0.97), // v2: 0.97 (고합계 비인기 조합 허용), v1: 0.90
      spanMin: q(pd.spans, 0.10), spanMax: 44,
      odd: [2, 3, 4], low: [2, 3, 4], runMax: 2, acMin: 7,
      endings: ["없음", "2수1쌍", "2수2쌍"],
      carryMax: 2, neighborMax: 3, maxZone: 3, emptyZonesMax: 2,
      /* 용지 모양: 한 직선에 4개 이상은 제외 — 1등 출현은 무작위와 같지만, 공식 당첨자 수로 보면 더 많은 사람이 산 모양(3·4등 +9%, 1등 +14%) */
      lineMax: 3, chainMax: 6, rowsMin: 1, colsMin: 1,
    };
  }
  function passFilter(f, F) {
    return f.sum >= F.sumMin && f.sum <= F.sumMax && f.span >= F.spanMin && f.span <= F.spanMax &&
      F.odd.includes(f.odd) && F.low.includes(f.low) && f.run <= F.runMax && (!F.runSet || F.runSet.includes(f.run)) && (!F.pairSet || F.pairSet.includes(f.pairs)) && f.ac >= F.acMin &&
      (!F.acSet || F.acSet.includes(f.ac)) && (!F.endings || F.endings.includes(f.ending)) && (f.carry === undefined || f.carry <= F.carryMax) &&
      (f.neighbor === undefined || f.neighbor <= F.neighborMax) && f.maxZone <= F.maxZone && f.emptyZones <= F.emptyZonesMax &&
      (f.line === undefined || (f.line <= (F.lineMax == null ? 6 : F.lineMax) && f.chain <= (F.chainMax == null ? 6 : F.chainMax) && f.rows >= (F.rowsMin || 1) && f.cols >= (F.colsMin || 1)));
  }

  /* ---------- 인기 조합(당첨금 나눠 갖기 쉬운 조합) 회피 ---------- */
  /* v2: 인기도 모델 — 동행복권 공식 3·4등 당첨자 수(판매량 대비)로 학습한 번호별 선호도.
     popIndex = 1.00이면 평균, 0.90이면 같은 번호를 고른 사람이 평균보다 약 10% 적음(당첨 시 나눠 가질 사람↓) */
  let POP = null;
  function setPopModel(m) { POP = m; }
  function popIndex(nums) {
    if (!POP) return 1;
    let y = 0; nums.forEach(v => y += POP.w[v - 1]);
    let pairs = 0; for (let i = 1; i < nums.length; i++) if (nums[i] === nums[i - 1] + 1) pairs++;
    y += pairs * POP.w[45];
    if (nums.every(n => n <= 31)) y += 0.03;              // 31 이하만(생일 조합): 공식 데이터에서 +9% 관측
    return Math.exp(y);
  }
  /* 극단 패턴(등차수열·같은 배수만) — 많은 사람이 재미로 고르는 모양이라 제외 */
  function popularityPenalty(nums) {
    let p = 0;
    const d = []; for (let i = 1; i < 6; i++) d.push(nums[i] - nums[i - 1]);
    if (new Set(d).size === 1) p += 5;
    if (nums.every(n => n % 5 === 0) || nums.every(n => n % 7 === 0)) p += 3;
    return p;
  }

  /* v1 방식의 인기 조합 감점(규칙 기반) — 통합판에서 v1 방식을 재현하기 위해 보존 */
  function popularityPenaltyV1(nums) {
    let p = 0;
    if (nums.every(n => n <= 31)) p += 2;
    if (nums.filter(n => n <= 12).length >= 4) p += 1;
    const d = []; for (let i = 1; i < 6; i++) d.push(nums[i] - nums[i - 1]);
    if (new Set(d).size === 1) p += 5;
    if (nums.every(n => n % 5 === 0) || nums.every(n => n % 7 === 0)) p += 3;
    const cols = new Set(nums.map(n => (n - 1) % 7)), rows = new Set(nums.map(n => Math.floor((n - 1) / 7)));
    if (cols.size <= 2 || rows.size <= 2) p += 1.5;
    return p;
  }

  /* ---------- 조합 생성 ----------
     mode: "v1" (1번째 분석기 방식) | "v2" (2번째 분석기 방식) | "mix" (통합: 앞 절반은 v1 방식, 뒤 절반은 v2 방식으로 각자 그대로 뽑아 합침. 같은 조합은 중복 제외) */
  /* 홀짝×저고 칸별 게임 수: 조합 수 비율대로 n게임을 나눔(최대 나머지 방식). 홀수·저(1~22) 묶음 크기 = 홀저 11, 짝저 11, 홀고 12, 짝고 11 */
  function ratioQuota(F, n, offDiag) {
    const Cn = (a, k) => { if (k < 0 || k > a) return 0; let r = 1; for (let i = 0; i < k; i++) r = r * (a - i) / (i + 1); return r; };
    const oddL = Math.ceil(LOW_MAX / 2), evenL = LOW_MAX - oddL, oddH = Math.ceil(N / 2) - oddL, evenH = N - LOW_MAX - oddH;
    const cells = [];
    for (const od of F.odd) for (const lo of F.low) {
      if (offDiag && od === lo) continue; /* offDiag: 홀짝과 저고가 같은 비율(2:4·2:4, 3:3·3:3, 4:2·4:2)인 칸은 뺌 */
      let w = 0; for (let a = 0; a <= 6; a++) { const b = lo - a, c = od - a, d = 6 - a - b - c; if (b >= 0 && c >= 0 && d >= 0) w += Cn(oddL, a) * Cn(evenL, b) * Cn(oddH, c) * Cn(evenH, d); }
      cells.push([od + "|" + lo, w]);
    }
    const s = cells.reduce((x, c) => x + c[1], 0), q = {}; let left = n;
    cells.forEach(([k, w]) => { q[k] = Math.floor(n * w / s); left -= q[k]; });
    cells.map(([k, w]) => [k, n * w / s - q[k]]).sort((x, y) => y[1] - x[1]).slice(0, left).forEach(([k]) => q[k]++);
    return q;
  }
  function generate(draws, opts) {
    const o = Object.assign({ games: 10, mode: "mix" }, opts || {});
    if (o.mode === "v3") return generateV3(draws, o);
    if (o.mode !== "mix") return generateCore(draws, o);
    const nA = Math.ceil(o.games / 2), nB = o.games - nA;
    /* ratioMix: 전체(v1+v2) 칸별 개수를 먼저 정하고, v1 이 쓴 만큼 빼고 남은 칸을 v2 가 채움 */
    let qAll = null, qA;
    if (o.ratioMix) {
      const allowed = { odd: (o.cond && o.cond.odd && o.cond.odd.length) ? o.cond.odd : [2, 3, 4], low: (o.cond && o.cond.low && o.cond.low.length) ? o.cond.low : [2, 3, 4] };
      const off = o.ratioMix === "offdiag"; qAll = ratioQuota(allowed, o.games, off); const q1 = ratioQuota(allowed, nA, off);
      qA = {}; for (const k in q1) qA[k] = Math.min(q1[k], qAll[k] || 0);
    }
    const a = generateCore(draws, Object.assign({}, o, { mode: "v1", games: nA, candidates: o.candidatesV1 || o.candidates }, o.wPopV1 != null ? { wPop: o.wPopV1 } : {}, qAll ? { ratioQuota: qA } : {}));
    let qB = null;
    if (qAll) { qB = Object.assign({}, qAll); a.picks.forEach(p => { const k = p.f.odd + "|" + p.f.low; if (qB[k]) qB[k]--; }); }
    // v1 방식이 조건 때문에 다 못 채우면 남은 자리를 v2 방식이 채움 (기본 추천은 v1 이 항상 다 채우므로 그대로)
    // spread: v2 가 v1 이 고른 게임까지 보고 겹침(maxOverlap)·번호 사용 한도(maxUse)를 지킴. 안 주면 예전처럼 절반씩 따로
    const b = generateCore(draws, Object.assign({}, o, o.spread ? { prior: (o.prior || []).concat(a.picks) } : {}, { mode: "v2", games: nB + (nA - a.picks.length), avoid: a.picks.map(p => p.nums.join(",")) }, qB ? { ratioQuota: qB } : {}));
    return { picks: a.picks.concat(b.picks), poolSize: a.poolSize + b.poolSize, pools: [a.poolSize, b.poolSize], score: b.score };
  }
  /* ---------- v3: 게임 묶음 전체를 한꺼번에 최적화 (2026-12-20) ----------
     1등 확률은 어떤 조합이든 게임당 1/8,145,060 로 같음. 번호 선택으로 바꿀 수 있는 것은
       (가) 묶음 중 한 게임이라도 당첨될 확률 — 두 게임이 '동시에' 3개 이상 맞는 추첨 결과(JOINT)가 적을수록 커짐
       (나) 당첨됐을 때 나눠 가질 사람 수 — 인기지수
     v2 로 시작 묶음을 뽑고, 번호 하나를 바꾸거나 두 게임의 번호를 맞바꾸면서(담금질) (가)를 먼저, (나)를 다음으로 줄임.
     패턴 필터·홀짝저고 칸·고정수·제외수 등 모든 조건은 바꿀 때마다 검사해서 그대로 지킴 */
  const JOINT = (() => { /* 겹치는 번호가 v개인 두 게임이 동시에 3개 이상 맞는 추첨 결과 수 */
    const C = (n, k) => { if (k < 0 || k > n) return 0; let r = 1; for (let i = 0; i < k; i++) r = r * (n - i) / (i + 1); return r; }, J = [];
    for (let v = 0; v <= 6; v++) { let s = 0; for (let c = 0; c <= v; c++) for (let a = 0; a <= 6 - v; a++) for (let b = 0; b <= 6 - v; b++) { const r = 6 - a - b - c; if (r >= 0 && a + c >= 3 && b + c >= 3) s += C(v, c) * C(6 - v, a) * C(6 - v, b) * C(33 + v, r); } J[v] = s + (v > 1 ? 20000 * (v - 1) : 0); }
    return J; })();
  const overlap = (a, b) => { let k = 0; for (let i = 0, j = 0; i < 6 && j < 6;) { if (a[i] === b[j]) { k++; i++; j++; } else if (a[i] < b[j]) i++; else j++; } return k; };
  function generateV3(draws, o) {
    const base = generateCore(draws, Object.assign({}, o, { mode: "v2" })), G = base.picks.map(p => ({ nums: p.nums, f: p.f, pop: p.pop, pen: p.pen, src: "v3" })), n = G.length;
    if (n > 1) {
      const R = rng((o.seed ^ 0x5bd1e995) >>> 0); for (let i = 0; i < 20; i++) R();
      const lam = 200 * (o.wPop != null ? o.wPop : 15), fixed = new Set(o.fixed || []), IT = o.iters || 60000;
      const lp = (p) => Math.max(Math.log(0.9), Math.log(p.pop)) + p.pen / 15; /* 0.9 아래로는 더 낮춰도 이득으로 안 침: 매번 같은 조합으로 몰리지 않게 */
      const cell = (p) => p.f.odd + "|" + p.f.low, keepCell = !!o.ratioMix;
      const make = (nums) => { const f = base.check(nums); return f && { nums, f, pop: popIndex(nums), pen: popularityPenalty(nums), src: "v3" }; };
      const swap = (nums, out, inn) => nums.filter(x => x !== out).concat(inn).sort((x, y) => x - y);
      const pair = (nums, i, j) => { let s = 0; for (let k = 0; k < n; k++) if (k !== i && k !== j) s += JOINT[overlap(nums, G[k].nums)]; return s; };
      const cool = Math.exp(Math.log(60 / 4000) / IT); let T = 4000;
      for (let t = 0; t < IT; t++) {
        T *= cool;
        const i = Math.floor(R() * n), A = G[i], a = A.nums[Math.floor(R() * 6)]; if (fixed.has(a)) continue;
        const lim = -T * Math.log(R() || 1e-12); /* 나빠져도 이만큼까지는 허용 */
        if (R() < 0.5) {
          const b = 1 + Math.floor(R() * N); if (A.nums.includes(b)) continue;
          const na = swap(A.nums, a, b), d = pair(na, i, -1) - pair(A.nums, i, -1); if (d > lim + lam) continue;
          const p = make(na); if (!p || (keepCell && cell(p) !== cell(A))) continue;
          if (d + lam * (lp(p) - lp(A)) <= lim) G[i] = p;
        } else {
          const j = Math.floor(R() * n), Bg = G[j], b = Bg.nums[Math.floor(R() * 6)]; if (j === i || fixed.has(b) || A.nums.includes(b) || Bg.nums.includes(a)) continue;
          const na = swap(A.nums, a, b), nb = swap(Bg.nums, b, a);
          const d = pair(na, i, j) + pair(nb, j, i) + JOINT[overlap(na, nb)] - pair(A.nums, i, j) - pair(Bg.nums, j, i) - JOINT[overlap(A.nums, Bg.nums)]; if (d > lim + lam) continue;
          const p = make(na), q = p && make(nb); if (!q) continue;
          if (keepCell && !((cell(p) === cell(A) && cell(q) === cell(Bg)) || (cell(p) === cell(Bg) && cell(q) === cell(A)))) continue;
          if (d + lam * (lp(p) + lp(q) - lp(A) - lp(Bg)) <= lim) { G[i] = p; G[j] = q; }
        }
      }
    }
    /* 순서: 앞에서부터 몇 게임만 사도 서로 가장 덜 겹치도록 */
    const left = G.slice().sort((x, y) => x.pop - y.pop), out = [];
    while (left.length) { let bi = 0, bs = Infinity; left.forEach((p, i) => { const s = out.reduce((x, q) => x + JOINT[overlap(p.nums, q.nums)], 0); if (s < bs) { bs = s; bi = i; } }); out.push(left.splice(bi, 1)[0]); }
    return { picks: out, filter: base.filter, poolSize: base.poolSize, pools: [base.poolSize], score: base.score };
  }
  function generateCore(draws, opts) {
    const V1 = (opts && opts.mode) === "v1";
    const o = Object.assign({ games: 5, candidates: 60000, seed: 1253, weights: null, maxOverlap: 2, fixed: [], exclude: [], prior: [] },
      V1 ? { temp: 0.55, wNum: 1.0, wLike: 0.6, wPop: 0 } : { temp: 0.25, wNum: 0.4, wLike: 0.5, wPop: 15 }, opts || {});
    const R = rng(o.seed);
    const { score } = numberScores(draws, o.weights);
    const F = buildFilter(draws, V1 ? 0.90 : 0.97);
    let dec = null, runBlocks = null;
    /* 사용자 조건(직접 다시 뽑기): 준 항목만 기본 필터를 덮어씀. base:false 면 나머지 기본 필터를 끔 */
    if (o.cond) {
      const c = o.cond;
      if (c.base === false) Object.assign(F, { sumMin: 0, sumMax: 999, spanMin: 0, spanMax: 44, odd: [0, 1, 2, 3, 4, 5, 6], low: [0, 1, 2, 3, 4, 5, 6], runMax: 6, acMin: 0, endings: null, carryMax: 6, neighborMax: 6, maxZone: 6, emptyZonesMax: 5, lineMax: 6, chainMax: 6, rowsMin: 1, colsMin: 1 });
      /* ⑦ 용지 모양: 준 항목만 덮어씀 */
      if (c.slip) ["lineMax", "chainMax", "rowsMin", "colsMin"].forEach(k => { if (c.slip[k] != null) F[k] = +c.slip[k]; });
      if (c.odd && c.odd.length) F.odd = c.odd.slice();
      if (c.low && c.low.length) F.low = c.low.slice();
      if (c.ac && c.ac.length) { F.acSet = c.ac.slice(); F.acMin = 0; }
      if (c.sumMin != null) F.sumMin = c.sumMin;
      if (c.sumMax != null) F.sumMax = c.sumMax;
      /* ⑧ 연번: runs = 가장 긴 연번 길이(1=연번 없음), pairs = 붙은 쌍 개수, blocks = 후보를 만들 때 미리 넣어 둘 연번 길이 */
      if (c.run && c.run.runs && c.run.runs.length) { F.runSet = c.run.runs.slice(); F.runMax = 6; if (c.run.pairs && c.run.pairs.length) F.pairSet = c.run.pairs.slice(); runBlocks = (c.run.blocks || []).slice(); }
      /* ⑥ 번호대 개수를 정하면 기본 필터의 '한 번호대 몰림·빈 번호대'(1~10·11~20… 기준)는 끔 — 사용자가 고른 번호대가 우선 */
      if (c.dec && c.dec.some(v => v != null)) { dec = c.dec.map(v => v == null ? null : +v); F.maxZone = 6; F.emptyZonesMax = 5; }
    }
    const prev = draws[draws.length - 1];
    const pastSet = new Set(draws.map(d => d.nums.join(",")).concat(o.avoid || []));
    const pd = patternDist(draws, draws.length), pdR = patternDist(draws, 50);
    const ex = new Set(o.exclude);
    // 소프트맥스 가중치
    const wts = new Array(N + 1).fill(0);
    for (let x = 1; x <= N; x++) wts[x] = ex.has(x) ? 0 : Math.exp(o.temp * score[x]);
    const pool = [];
    const seen = new Set();
    for (let t = 0; t < o.candidates; t++) {
      const pick = new Set(o.fixed.filter(x => !ex.has(x)));
      /* ⑧ 드문 연번(3연번·2연번 2쌍 등)은 무작위로는 잘 안 나와서, 후보 대부분에 그 연번을 먼저 넣고 나머지를 채움 */
      if (runBlocks && runBlocks.length && R() < 0.85) for (const L of runBlocks) {
        if (pick.size + L > 6) break;
        const st = []; let tot = 0;
        for (let s = 1; s + L - 1 <= N; s++) { let ok = !pick.has(s - 1) && !pick.has(s + L), w = 0; for (let x = s; x < s + L && ok; x++) { if (pick.has(x) || ex.has(x)) ok = false; else w += wts[x]; } if (ok && w > 0) { st.push([s, w]); tot += w; } }
        if (!tot) break;
        let r = R() * tot; for (const [s, w] of st) { r -= w; if (r <= 0) { for (let x = s; x < s + L; x++) pick.add(x); break; } }
      }
      let guard = 0;
      if (dec) {
        /* 번호대 개수를 지킨 채로 뽑기: 아직 모자란 번호대(지정) + 남는 자리(미지정 번호대)에서만 고름 */
        const cnt = decCounts([...pick]);
        while (pick.size < 6 && guard++ < 200) {
          const left = 6 - pick.size; let need = 0;
          dec.forEach((v, i) => { if (v != null) need += Math.max(0, v - cnt[i]); });
          const freeSlots = left - need;
          const ok = (x) => { const z = Math.floor(x / 10); return dec[z] != null ? cnt[z] < dec[z] : freeSlots > 0; };
          let tot = 0; for (let x = 1; x <= N; x++) if (!pick.has(x) && ok(x)) tot += wts[x];
          if (tot <= 0) break;
          let r = R() * tot;
          for (let x = 1; x <= N; x++) { if (pick.has(x) || !ok(x)) continue; r -= wts[x]; if (r <= 0) { pick.add(x); cnt[Math.floor(x / 10)]++; break; } }
        }
      } else {
        while (pick.size < 6 && guard++ < 200) {
          let tot = 0; for (let x = 1; x <= N; x++) if (!pick.has(x)) tot += wts[x];
          let r = R() * tot;
          for (let x = 1; x <= N; x++) { if (pick.has(x)) continue; r -= wts[x]; if (r <= 0) { pick.add(x); break; } }
        }
      }
      if (pick.size < 6) continue;
      const nums = [...pick].sort((a, b) => a - b), key = nums.join(",");
      if (dec && !decOk(nums, dec)) continue;
      if (seen.has(key) || pastSet.has(key)) continue; seen.add(key);
      const f = features(nums, prev);
      if (!passFilter(f, F)) continue;
      // 패턴 가능도: 전체 기간 + 최근 50회 분포의 빈도
      const like = ["odd", "low", "ac", "ending", "sumBin", "carry", "neighbor", "maxZone"].reduce((a, k) => {
        const v = f[k] === undefined ? 0 : f[k];
        const pAll = (pd.dist[k][v] || 0.5) / pd.W, pRec = (pdR.dist[k][v] || 0.5) / pdR.W;
        return a + Math.log(0.7 * pAll + 0.3 * pRec);
      }, 0);
      const ns = nums.reduce((a, x) => a + score[x], 0) / 6;
      const pi = popIndex(nums), pen = V1 ? popularityPenaltyV1(nums) * 0.8 : popularityPenalty(nums);
      const total = o.wNum * ns + o.wLike * like - o.wPop * Math.log(pi) - pen;
      pool.push({ nums, f, ns, like, pop: pi, pen, total, src: V1 ? "v1" : "v2" });
    }
    pool.sort((a, b) => b.total - a.total);
    // 게임 간 분산: 두 게임의 겹침 ≤ maxOverlap, 한 번호는 최대 maxUse게임까지만 (고정수는 예외)
    const picks = [], use = new Array(N + 1).fill(0), fixed = new Set(o.fixed), prior = o.prior || [];
    prior.forEach(p => p.nums.forEach(x => use[x]++));
    /* 한 번호 사용 한도: 제외수·고정수로 남은 번호가 적거나 ⑥ 번호대 개수를 정했으면 그만큼 한도를 늘림 (기본 추천은 그대로) */
    const avail = Math.max(1, N - ex.size - fixed.size), freeK = 6 - fixed.size;
    let need = Math.ceil(o.games * freeK / avail) + 1;
    if (dec) dec.forEach((v, i) => { if (v) { const size = DEC[i][1] - DEC[i][0] + 1 - [...ex].filter(x => Math.floor(x / 10) === i).length; need = Math.max(need, Math.ceil(o.games * v / Math.max(1, size)) + 1); } });
    const maxUse = o.maxUse || Math.max(2, Math.ceil(o.games * 6 / 45) + 1, need);
    /* ratioMix: 홀짝×저고 9칸(2:4·3:3·4:2 × 2:4·3:3·4:2)을 전체 조합(=실제 1등) 비율대로 나눠 담음.
       1등 확률은 비율과 무관해서 바뀌지 않음 — 한 칸(특히 3:3·3:3)으로 몰리는 것만 막음.
       o.ratioQuota 가 있으면 그 칸별 개수를 그대로 씀 (통합 추천에서 v1·v2 합계를 맞추려고) */
    let cap = null;
    if (o.ratioMix) cap = { q: o.ratioQuota || ratioQuota(F, o.games, o.ratioMix === "offdiag"), cnt: {}, strict: o.ratioMix === "offdiag" };
    const cellOf = (c) => c.f.odd + "|" + c.f.low;
    const capOk = (c) => !cap || (cap.cnt[cellOf(c)] || 0) < (cap.q[cellOf(c)] || 0);
    for (let pass = 0; pass < (cap ? 2 : 1) && picks.length < o.games; pass++) {
      for (const c of pool) {
        if (picks.length >= o.games) break;
        if (picks.includes(c) || (pass === 0 && !capOk(c))) continue;
        if (cap && cap.strict && !(cellOf(c) in cap.q)) continue; /* offdiag: 2차 패스에서도 빠진 칸은 안 씀 */
        if (c.nums.some(x => !fixed.has(x) && use[x] >= maxUse)) continue;
        if (picks.concat(prior).every(p => p.nums.filter(x => !fixed.has(x) && c.nums.includes(x)).length <= o.maxOverlap)) {
          picks.push(c); c.nums.forEach(x => use[x]++);
          if (cap) cap.cnt[cellOf(c)] = (cap.cnt[cellOf(c)] || 0) + 1;
        }
        if (picks.length >= o.games) break;
      }
    }
    /* check: 조합 하나가 이 설정의 모든 조건(필터·번호대·고정수·제외수·지난 1등)을 지키면 특징값, 아니면 null (v3 가 씀) */
    const check = (nums) => { if (nums.some(x => ex.has(x)) || o.fixed.some(x => !ex.has(x) && !nums.includes(x)) || (dec && !decOk(nums, dec)) || pastSet.has(nums.join(","))) return null; const f = features(nums, prev); return passFilter(f, F) ? f : null; };
    return { picks, filter: F, poolSize: pool.length, score, check };
  }

  /* ---------- 백테스트: 과거 회차에서 모델 상위 번호가 실제로 맞았나 ---------- */
  function backtestNumbers(draws, from, weights, topK) {
    topK = topK || 10;
    let hits = 0, games = 0;
    for (let t = from; t < draws.length; t++) {
      const hist = draws.slice(0, t);
      const { score } = numberScores(hist, weights);
      const top = Array.from({ length: N }, (_, i) => i + 1).sort((a, b) => score[b] - score[a]).slice(0, topK);
      hits += draws[t].nums.filter(x => top.includes(x)).length; games++;
    }
    return { games, avgHits: hits / games, randomExpect: topK * K / N };
  }

  /* 과거 1등 조합 중 필터 통과 비율 vs 전체 조합 중 필터 통과 비율 */
  function filterLift(draws, samples, seed) {
    const F = buildFilter(draws);
    let passW = 0, cntW = 0;
    for (let i = 1; i < draws.length; i++) { cntW++; if (passFilter(features(draws[i].nums, draws[i - 1]), F)) passW++; }
    const R = rng(seed || 7), prev = draws[draws.length - 1];
    let passR = 0;
    for (let s = 0; s < samples; s++) {
      const p = new Set(); while (p.size < 6) p.add(1 + Math.floor(R() * N));
      if (passFilter(features([...p].sort((a, b) => a - b), prev), F)) passR++;
    }
    return { winnerPass: passW / cntW, randomPass: passR / samples, lift: (passW / cntW) / (passR / samples) };
  }

  root.LottoEngine = { ratioQuota, N, K, LOW_MAX, WINDOWS, rng, features, validate, carryNeighbor7, numberStats, patternDist, numberScores, buildFilter, passFilter, popularityPenalty, generate, generateCore, generateV3, popularityPenaltyV1, setPopModel, popIndex, backtestNumbers, filterLift, maxRun, runPairs, acValue, endingPattern, DEC, decCounts, decOk, slipFeat };
})(typeof globalThis !== "undefined" ? globalThis : window);

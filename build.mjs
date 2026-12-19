// 앱판(v1+v2 통합, 휴대폰·아이패드용): 동행복권 공식 데이터로 분석 + HTML 생성 (ego-browser nodejs 로 실행)
const fs = await import("node:fs/promises");
const BASE = (globalThis.process && process.env.LOTTO_BASE) || "C:/Users/user/Desktop/로또 분석 앱/로또분석4/";
const engineSrc = await fs.readFile(BASE + "engine.js", "utf8");
(0, eval)(engineSrc);
const E = globalThis.LottoEngine;

/* ---------- 1. 공식 데이터 → 분석용 형식 ---------- */
const raw = JSON.parse(await fs.readFile(BASE + "data/official_draws_raw.json", "utf8"));
const ymd = (s) => `${s.slice(0, 4)}-${s.slice(4, 6)}-${s.slice(6)}`;
const draws = raw.map(o => ({
  drw: o.ltEpsd, date: ymd(o.ltRflYmd), nums: [o.tm1WnNo, o.tm2WnNo, o.tm3WnNo, o.tm4WnNo, o.tm5WnNo, o.tm6WnNo], bonus: o.bnsWnNo,
  winners: o.rnk1WnNope.toLocaleString(), prize: o.rnk1WnAmt.toLocaleString(), w: [o.rnk1WnNope, o.rnk2WnNope, o.rnk3WnNope, o.rnk4WnNope, o.rnk5WnNope],
  sales: o.wholEpsdSumNtslAmt, auto: o.winType1, manual: o.winType2, semi: o.winType3,
}));
const errors = E.validate(draws);
if (errors.length) { console.log("데이터 오류:", errors); throw new Error("데이터 검증 실패"); }

/* ---------- 2. 이전 버전(lotto.co.kr) 데이터와 대조 ---------- */
let v1diff = null;
try {
  const s1 = JSON.parse(await fs.readFile("C:/Users/user/Desktop/로또 분석 앱/로또분석/data/lotto_raw_site1.json", "utf8"));
  v1diff = { nums: [], date: [], winners: [], prize: [] };
  for (const d of draws) { const x = s1[d.drw - 1]; if (!x) continue;
    if (x.nums.join() !== d.nums.join() || x.bonus !== d.bonus) v1diff.nums.push(d.drw);
    if (x.date !== d.date) v1diff.date.push([d.drw, x.date, d.date]);
    if (String(x.winners).replace(/,/g, "") !== String(d.w[0])) v1diff.winners.push(d.drw);
    if (String(x.prize).replace(/,/g, "") !== d.prize.replace(/,/g, "")) v1diff.prize.push(d.drw); }
} catch (e) { console.log("이전 데이터 없음 — 대조 생략"); }

/* ---------- 3. 공식 통계 스냅샷과 대조 ---------- */
let offStats = null, statCheck = null;
try {
  offStats = JSON.parse(await fs.readFile(BASE + "data/official_stats.json", "utf8"));
  const L = offStats.history.lastLtEpsd, bad = [];
  for (const [k, arr] of Object.entries(offStats.noStats)) {
    const [W, b] = k.split("_"), win = draws.filter(d => d.drw <= L).slice(-W), cnt = new Array(46).fill(0);
    win.forEach(d => { d.nums.forEach(x => cnt[x]++); if (b === "Y") cnt[d.bonus]++; });
    arr.forEach(r => { if (cnt[r.wnNo] !== r.cnt) bad.push(k + ":" + r.wnNo); });
  }
  // 동반출현 집계 시작 회차: 예전에는 573회부터, 2026-12-19부터는 1회부터. 공식 합계(회차 수 × 15)로 시작 회차를 알아냄
  const pairList = offStats.set[2].list, pairFrom = L - pairList.reduce((a, r) => a + r.count, 0) / 15 + 1;
  const pc = {}; draws.filter(d => d.drw >= pairFrom && d.drw <= L).forEach(d => { const a = d.nums; for (let i = 0; i < 6; i++) for (let j = i + 1; j < 6; j++) pc[a[i] + "-" + a[j]] = (pc[a[i] + "-" + a[j]] || 0) + 1; });
  statCheck = { L, numKeys: Object.keys(offStats.noStats).length, numBad: bad.length, pairFrom: Math.round(pairFrom), pairBad: pairList.filter(r => (pc[r.no1 + "-" + r.no2] || 0) !== r.count).length, pairs: pairList.length };
} catch (e) { console.log("공식 통계 스냅샷 없음"); }

/* ---------- 4. 인기도 모델 (공식 3·4등 당첨자 수 / 판매량) ---------- */
const C = 8145060, P3 = 228 / C, P4 = 11115 / C;
const popRows = draws.filter(d => d.drw >= 100).map(d => { const g = d.sales / 1000; return { drw: d.drw, nums: d.nums, i3: d.w[2] / (g * P3), i4: d.w[3] / (g * P4) }; });
popRows.forEach(r => r.y = 0.5 * Math.log(r.i3) + 0.5 * Math.log(r.i4));
const featOf = (n) => { const x = new Array(46).fill(0); n.forEach(v => x[v - 1] = 1); for (let i = 1; i < 6; i++) if (n[i] === n[i - 1] + 1) x[45]++; return x; };
function fitPop(rs, lambda) {
  const k = 46, Y = rs.map(r => r.y), my = Y.reduce((a, b) => a + b, 0) / Y.length;
  const A = Array.from({ length: k }, () => new Array(k + 1).fill(0));
  rs.forEach((r, i) => { const x = featOf(r.nums); for (let a = 0; a < k; a++) { if (!x[a]) continue; A[a][k] += x[a] * (Y[i] - my); for (let b = 0; b < k; b++) A[a][b] += x[a] * x[b]; } });
  for (let a = 0; a < k; a++) A[a][a] += lambda;
  for (let c = 0; c < k; c++) { let p = c; for (let r = c + 1; r < k; r++) if (Math.abs(A[r][c]) > Math.abs(A[p][c])) p = r; [A[c], A[p]] = [A[p], A[c]]; for (let r = 0; r < k; r++) if (r !== c) { const f = A[r][c] / A[c][c]; for (let j = c; j <= k; j++) A[r][j] -= f * A[c][j]; } }
  return { w: A.map((r, i) => r[k] / r[i]), mean: my };
}
const predictY = (m, n) => featOf(n).reduce((s, v, i) => s + v * m.w[i], 0);
const r2 = (m, rs) => { const Y = rs.map(r => r.y), my = Y.reduce((a, b) => a + b, 0) / Y.length; return 1 - rs.reduce((s, r) => s + (r.y - m.mean - predictY(m, r.nums)) ** 2, 0) / Y.reduce((s, y) => s + (y - my) ** 2, 0); };
const odd = popRows.filter(r => r.drw % 2), even = popRows.filter(r => !(r.drw % 2));
const cut = Math.floor(draws.length * 0.75), past = popRows.filter(r => r.drw <= cut), future = popRows.filter(r => r.drw > cut);
const popCV = { oddToEven: r2(fitPop(odd, 2), even), evenToOdd: r2(fitPop(even, 2), odd), pastToFuture: r2(fitPop(past, 2), future), cut };
const popModel = fitPop(popRows, 2);
E.setPopModel(popModel);
const randPop = (() => { const R = E.rng(5), s = []; for (let i = 0; i < 40000; i++) { const p = new Set(); while (p.size < 6) p.add(1 + Math.floor(R() * 45)); s.push(E.popIndex([...p].sort((a, b) => a - b))); } s.sort((a, b) => a - b); return [0.05, 0.25, 0.5, 0.75, 0.95].map(q => s[Math.floor(q * s.length)]); })();
const popTop = popRows.slice().sort((a, b) => b.i3 - a.i3);

/* ---------- 5. 백테스트 ---------- */
const W = { hot: 0.5, long: 0.3, due: 0.5 };
const presets = { "단기 핫번호": { hot: 1, long: 0, due: 0 }, "장기 다출현": { hot: 0, long: 1, due: 0 }, "장기 미출현(콜드)": { hot: -1, long: -0.5, due: 1 }, "혼합(v1·v2에 사용)": W };
const bt = {}; for (const [k, w] of Object.entries(presets)) bt[k] = E.backtestNumbers(draws, draws.length - 300, w, 10);
const lift = E.filterLift(draws, 200000, 11);
const GAMES = 20;
const PICK_NOTE = "v3 · 20게임 전체 최적화"; // 추천 방식을 바꾸면 이 설명도 바꾸기 (성적표에 표시)
/* 추천 설정. 공식 추천은 v3 하나(20게임 묶음 최적화), v1·v2 는 앱에서 눌러 보는 선택 옵션.
   v3: 5등 이상이 한 게임이라도 나올 확률 약 42.6% (찾아 본 값 중 최고), 4등 이상 2.787% (이론 상한). 1등 확률과 등수별 평균 당첨 수는 바뀌지 않음 */
const PICK_OPTS = { mode: "v3", games: GAMES, weights: W, ratioMix: "offdiag" };
const V3_STARTS = 6; // 출발점을 바꿔 여러 번 최적화하고 확률이 가장 높은 묶음을 씀
const RANDOM_ANY = { p5: 0.3836, p4: 0.02752 }; // 아무렇게나 고른 20게임 100벌의 평균 (test/audit/a3_portfolio.mjs)
const BT_CAND = 10000; // 100회 모두 20게임을 채우는 것을 확인한 값
/* 20게임 중 한 게임이라도 3개 이상 / 4개 이상 맞을 확률: 8,145,060개 추첨 결과를 모두 세어 계산 (게임마다 4비트 칸, 정수 하나에 7게임) */
function anyWin(games) {
  const G = Math.ceil(games.length / 7), M = Array.from({ length: 3 }, () => new Int32Array(46)); if (G > 3) throw new Error("21게임까지만");
  games.forEach((n, i) => n.forEach(x => { M[Math.floor(i / 7)][x] += 1 << (4 * (i % 7)); }));
  const [A, B, C3] = M, T = 0x8888888, K3 = 0x5555555, K4 = 0x4444444; let c3 = 0, c4 = 0, all = 0;
  for (let a = 1; a <= 40; a++) for (let b = a + 1; b <= 41; b++) for (let c = b + 1; c <= 42; c++) for (let d = c + 1; d <= 43; d++) {
    const x = A[a] + A[b] + A[c] + A[d], y = B[a] + B[b] + B[c] + B[d], z = C3[a] + C3[b] + C3[c] + C3[d];
    for (let e = d + 1; e <= 44; e++) { const x5 = x + A[e], y5 = y + B[e], z5 = z + C3[e]; for (let f = e + 1; f <= 45; f++) { const p = x5 + A[f], q = y5 + B[f], r = z5 + C3[f]; all++; if (((p + K3) | (q + K3) | (r + K3)) & T) { c3++; if (((p + K4) | (q + K4) | (r + K4)) & T) c4++; } } }
  }
  return { p5: c3 / all, p4: c4 / all };
}
const gen = { 3: 0, 4: 0, 5: 0, "5B": 0, 6: 0 }; let genPop = 0, genN = 0;
for (let t = draws.length - 100; t < draws.length; t++) {
  /* 실제 추천과 같은 설정·시드. 인기도 모델도 그 회차 전까지만으로 다시 학습 (후보 수만 적음) */
  E.setPopModel(fitPop(popRows.filter(r => r.drw < draws[t].drw), 2));
  const g = E.generate(draws.slice(0, t), { ...PICK_OPTS, candidates: BT_CAND, iters: 20000, seed: draws[t].drw });
  for (const p of g.picks) { genPop += p.pop; genN++; const m = p.nums.filter(x => draws[t].nums.includes(x)).length; if (m === 5 && p.nums.includes(draws[t].bonus)) gen["5B"]++; else if (m >= 3) gen[m]++; }
}

E.setPopModel(popModel);

/* ---------- 6. 이번 회차 추천 ---------- */
const round = draws[draws.length - 1].drw + 1;
const F2 = E.buildFilter(draws);
const pack = (g) => {
  const any = anyWin(g.picks.map(p => p.nums)); let ovMax = 0; const use = {};
  g.picks.forEach((p, i) => { p.nums.forEach(n => use[n] = (use[n] || 0) + 1); g.picks.slice(0, i).forEach(q => { ovMax = Math.max(ovMax, p.nums.filter(x => q.nums.includes(x)).length); }); });
  return { any, ovMax, maxUse: Math.max(...Object.values(use)), nUsed: Object.keys(use).length, pool: g.poolSize, picks: g.picks.map(p => ({ nums: p.nums, f: p.f, pop: p.pop, src: p.src })) };
};
let best = null;
for (let k = 0; k < V3_STARTS; k++) { const r = pack(E.generate(draws, { ...PICK_OPTS, candidates: 60000, iters: 200000, seed: round + k * 100000 })); if (r.picks.length === GAMES && (!best || r.any.p5 > best.any.p5)) best = r; }
if (!best) throw new Error("v3 추천을 " + GAMES + "게임 채우지 못함");
const opt = (mode, candidates) => pack(E.generate(draws, { mode, games: GAMES, candidates, seed: round, weights: W, ratioMix: "offdiag" }));
const picks = { round, seed: round, games: GAMES, starts: V3_STARTS, rand: RANDOM_ANY, ...best, alt: { v1: opt("v1", 250000), v2: opt("v2", 300000) } };
/* ---------- 6-1. 추천 장부 data/picks_log.json (성적표용) ----------
   추첨 전에 만든 추천만 기록. 같은 회차 번호가 바뀌면 지우지 않고 새 판을 덧붙이고, 마지막 판이 '최종'.
   판매 마감(추첨일 20:00 KST) 뒤에는 이미 기록된 회차를 절대 바꾸지 않음 */
let picksLog = [];
{
  const file = BASE + "data/picks_log.json";
  picksLog = JSON.parse(await fs.readFile(file, "utf8")); // 장부가 깨졌으면 조용히 새로 만들지 않고 여기서 멈춤
  const cur = { v3: picks.picks.map(p => p.nums) }; // 예전 기록은 v1·v2 로 나뉘어 있음
  const prev = picksLog.filter(e => e.round === round).pop(), same = prev && JSON.stringify(prev.v3) === JSON.stringify(cur.v3);
  const close = Date.parse(draws[draws.length - 1].date + "T20:00:00+09:00") + 7 * 864e5, late = Date.now() >= close;
  if (!same && !late) {
    picksLog.push({ round, at: new Date(Date.now() + 9 * 36e5).toISOString().slice(0, 10), note: PICK_NOTE, ...cur });
    await fs.writeFile(file, "[\n" + picksLog.map(e => JSON.stringify(e)).join(",\n") + "\n]\n", "utf8");
  } else if (!same && late) console.log("판매 마감 뒤라 추천 장부에 기록하지 않음:", round + "회");
}

const data = {
  builtAt: new Date(Date.now() + 9 * 36e5).toISOString().slice(0, 10), draws, picks, picksLog,
  verify: { errors, v1diff, statCheck },
  official: offStats ? { history: offStats.history.history, noStats: offStats.noStats, pairs: offStats.set[2].list.slice(0, 30), triples: offStats.set[3].list.slice(0, 20), quads: offStats.set[4].list.slice(0, 15) } : null,
  pop: { model: popModel, cv: popCV, randPop, top: popTop.slice(0, 10).map(r => ({ drw: r.drw, nums: r.nums, i3: r.i3 })), bottom: popTop.slice(-10).reverse().map(r => ({ drw: r.drw, nums: r.nums, i3: r.i3 })), n: popRows.length },
  backtest: { presets: bt, lift, gen, genGames: genN, genCand: BT_CAND, genPop: genPop / genN },
};
/* ---------- 7. 당첨 판매점 → app/shops/s{백의자리}.json (필요할 때만 불러오는 조각) ---------- */
let shopInfo = null;
try {
  const SH = JSON.parse(await fs.readFile(BASE + "data/shops.json", "utf8"));
  await fs.mkdir(BASE + "app/shops", { recursive: true });
  const chunks = {}, count = {}, tally = {}, chk = { n: 0, same: 0, diff: [] };
  for (const [k, rows] of Object.entries(SH)) {
    const drw = +k, c = Math.floor(drw / 100), ch = (chunks[c] ||= { dict: [], idx: {}, r: {} });
    ch.r[drw] = rows.map(([nm, ad, rk, ty, cl, old]) => { const key = nm + "|" + ad; if (!(key in ch.idx)) { ch.idx[key] = ch.dict.length; ch.dict.push([nm, ad, cl, old]); } return [ch.idx[key], rk, ty]; });
    count[drw] = [rows.filter(r => r[2] === 1).length, rows.filter(r => r[2] === 2).length];
    rows.forEach(([nm, ad, rk, ty, cl]) => { if (rk !== 1) return; const key = nm + "|" + ad, t = (tally[key] ||= { nm, ad, cl, n: 0, n2: 0, last: 0 }); t.n++; t.last = Math.max(t.last, drw); });
    rows.forEach(([nm, ad, rk]) => { if (rk === 2 && tally[nm + "|" + ad]) tally[nm + "|" + ad].n2++; });
    const d = draws[drw - 1]; if (d) { chk.n++; if (count[drw][0] === d.w[0]) chk.same++; else if (chk.diff.length < 8) chk.diff.push(`${drw}회 판매점${count[drw][0]}/1등${d.w[0]}`); }
  }
  const files = [];
  for (const [c, ch] of Object.entries(chunks)) { const name = `shops/s${c}.json`; await fs.writeFile(BASE + "app/" + name, JSON.stringify({ dict: ch.dict, r: ch.r }), "utf8"); files.push(+c); }
  const ks = Object.keys(SH).map(Number);
  shopInfo = { min: Math.min(...ks), max: Math.max(...ks), files, count, top: Object.values(tally).sort((a, b) => b.n - a.n || b.last - a.last).slice(0, 30).map(t => [t.nm, t.ad, t.n, t.last, t.cl]), check: chk };
  console.log("판매점:", ks.length + "회", "조각", files.length + "개", "1등 판매점 수=1등 당첨자 수 일치", chk.same + "/" + chk.n, chk.diff.join(", "));
} catch (e) { console.log("판매점 데이터 없음:", e.message); }
data.shops = shopInfo;
const tpl = await fs.readFile(BASE + "template.tpl", "utf8");
/* 효과음·애니메이션(fx/)과 아이콘(icons/) — 없으면 빈칸으로 (앱은 그대로 동작) */
const rd = async (p) => { try { return await fs.readFile(BASE + p, "utf8"); } catch (e) { return ""; } };
const fxCss = await rd("fx/anim.css"), fxJs = (await rd("fx/sound.js")) + "\n;\n" + (await rd("fx/anim.js"));
const html = tpl.replace("/*__DATA__*/", () => "window.LOTTO_DATA = " + JSON.stringify(data) + ";").replace("/*__ENGINE__*/", () => engineSrc)
  .replace("/*__FXCSS__*/", () => fxCss).replace("/*__FXJS__*/", () => fxJs);
for (const f of ["icon-192.png", "icon-512.png", "icon-maskable-512.png", "apple-touch-icon.png"]) { try { await fs.copyFile(BASE + "icons/" + f, BASE + "app/" + f); } catch (e) {} }
await fs.writeFile(BASE + "app/manifest.webmanifest", JSON.stringify({ name: "민이의 로또 분석기", short_name: "로또분석", start_url: "./", scope: "./", display: "standalone", background_color: "#141a28", theme_color: "#1d2433", lang: "ko",
  icons: [{ src: "icon-192.png", sizes: "192x192", type: "image/png" }, { src: "icon-512.png", sizes: "512x512", type: "image/png" }, { src: "icon-maskable-512.png", sizes: "512x512", type: "image/png", purpose: "maskable" }] }), "utf8");
await fs.writeFile(BASE + "app/index.html", html, "utf8");
await fs.writeFile(BASE + `추천번호_${round}회_v3_${GAMES}게임.txt`, [`${round}회 추천 조합 v3 ${GAMES}게임 (동행복권 공식 ${draws[draws.length - 1].drw}회까지 데이터, 시드 ${round})`, `한 게임이라도 5등 이상 ${(picks.any.p5 * 100).toFixed(2)}%, 4등 이상 ${(picks.any.p4 * 100).toFixed(3)}%`, ""].concat(picks.picks.map((p, i) => `${String(i + 1).padStart(2, " ")}. [${p.src}] ${p.nums.map(n => String(n).padStart(2, " ")).join("  ")}   (합 ${p.f.sum}, 홀짝 ${p.f.odd}:${6 - p.f.odd}, 저고 ${p.f.low}:${6 - p.f.low}, AC ${p.f.ac}, 예상 인기지수 x${p.pop.toFixed(3)})`)).join("\r\n"), "utf8");
console.log("완료:", round + "회", JSON.stringify(picks.picks.map(p => [p.nums.join(","), +p.pop.toFixed(3), p.f.sum])), "\n인기CV", JSON.stringify(popCV), "무작위분위", randPop.map(x => x.toFixed(3)).join("/"), "\n백테스트", JSON.stringify(gen), "생성기 평균인기", (genPop / genN).toFixed(3), "lift", lift.lift.toFixed(3), "\n대조", JSON.stringify(statCheck), "v1차이 날짜", JSON.stringify(v1diff && v1diff.date));

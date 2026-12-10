// GitHub Actions 용 업데이트: 브라우저 없이 동행복권 공식 데이터(당첨번호·공식 통계·당첨 판매점)를 받아 data/ 를 갱신하고 build.mjs 로 앱(app/)을 다시 만든다.
// 실행: LOTTO_BASE=<저장소 경로>/ node ci/update_ci.mjs
import fs from "node:fs/promises";
const BASE = process.env.LOTTO_BASE;
const ORIGIN = "https://www.dhlottery.co.kr";
const H = { "x-requested-with": "XMLHttpRequest", "user-agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131 Safari/537.36", referer: ORIGIN + "/lt645/result" };
const sleep = (ms) => new Promise(r => setTimeout(r, ms));
const get = async (u) => {
  for (let a = 0; a < 4; a++) {
    try { const r = await fetch(ORIGIN + u, { headers: H, signal: AbortSignal.timeout(30000) }); if (r.status === 200) return JSON.parse(await r.text()); console.log("응답", r.status, u); } catch (e) { console.log("요청 오류", e.message, u); }
    await sleep(2000 * (a + 1));
  }
  throw new Error("요청 실패: " + u);
};

/* 1. 당첨번호 */
const rawFile = BASE + "data/official_draws_raw.json";
const raw = JSON.parse(await fs.readFile(rawFile, "utf8"));
const have = raw[raw.length - 1].ltEpsd;
const latest = (await get("/lt645/selectLtEpsdInfo.do?srchPeriod=")).data.list[0].ltEpsd;
const byE = {}, added = [];
for (let e = have + 1; e <= latest; e++) {
  if (!byE[e]) (await get(`/lt645/selectPstLt645InfoNew.do?srchDir=center&srchLtEpsd=${e}`)).data.list.forEach(d => byE[d.ltEpsd] = d);
  if (byE[e]) added.push(byE[e]); else throw new Error(e + "회 데이터를 받지 못했어요");
}
if (added.length) {
  const L = latest, stats = { history: (await get("/lt645/selectLt645History.do")).data, noStats: {}, set: {} };
  for (const W of [4, 5, 8, 10, 12, 15, 20, 30, 50, 52, 100, L]) for (const b of ["N", "Y"]) {
    stats.noStats[`${W}_${b}`] = (await get(`/lt645/selectLt645NoStats.do?srchStrLtEpsd=${W === L ? "" : L - W + 1}&srchEndLtEpsd=${W === L ? "" : L}&srchBnsYn=${b}`)).data.result;
    await sleep(200);
  }
  for (const [ct, n] of [[2, 1000], [3, 200], [4, 100]]) stats.set[ct] = (await get(`/lt645/selectLt645SetNo.do?srchStrLtEpsd=&srchEndLtEpsd=&srchBnsYn=N&countType=${ct}&pageNum=1&recordCountPerPage=${n}&pageCount=10`)).data;
  await fs.writeFile(BASE + "data/official_stats.json", JSON.stringify(stats), "utf8");
  await fs.writeFile(rawFile, JSON.stringify(raw.concat(added)), "utf8");
}
console.log(added.length ? `새 회차 ${added.length}개 추가: ` + added.map(d => `${d.ltEpsd}회 ${[d.tm1WnNo, d.tm2WnNo, d.tm3WnNo, d.tm4WnNo, d.tm5WnNo, d.tm6WnNo].join(",")}+${d.bnsWnNo}`).join(" / ") : `새 회차 없음 (최신 ${have}회)`);

/* 2. 당첨 판매점 (최근 3회는 늦게 반영될 수 있어 매번 다시 받기) */
try {
  const file = BASE + "data/shops.json";
  const shops = JSON.parse(await fs.readFile(file, "utf8"));
  const L = Math.max(have, latest), need = [];
  for (let e = 262; e <= L; e++) if (!shops[e] || e > L - 3) need.push(e);
  let got = 0;
  for (const e of need) {
    let j = null; try { j = (await get(`/wnprchsplcsrch/selectLtWnShp.do?srchWnShpRnk=all&srchLtEpsd=${e}&srchShpLctn=`)).data; } catch (x) { console.log(e + "회 판매점 받기 실패"); continue; }
    if (j.list.length) { shops[e] = j.list.map(s => [String(s.shpNm || s.tradNm || "").trim(), String(s.shpAddr || s.befAddr || "").replace(/\s+/g, " ").trim(), s.wnShpRnk, ({ Q: "Q", M: "M", S: "S" })[s.atmtPsvYn] || "N", s.status === "폐점" ? 1 : 0, s.befRdnm ? String(s.befRdnm).replace(/^\(당첨 당시 주소\)\s*/, "").replace(/\s+/g, " ").trim() : ""]); got++; }
    await sleep(200);
  }
  await fs.writeFile(file, JSON.stringify(shops), "utf8");
  console.log(`판매점: ${need.length}회 조회, ${got}회 저장`);
} catch (e) { console.log("판매점 업데이트 실패(분석은 계속):", e.message); }

/* 3. 앱 다시 만들기 */
await import(new URL("../build.mjs", import.meta.url).href);

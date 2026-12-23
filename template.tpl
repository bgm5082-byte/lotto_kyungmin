<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="theme-color" content="#1d2433">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-title" content="로또분석">
<title>민이의 로또 분석기</title>
<link rel="manifest" href="manifest.webmanifest">
<link rel="icon" type="image/png" href="icon-192.png">
<link rel="apple-touch-icon" href="apple-touch-icon.png">
<style>
  :root { color-scheme:light; --bg:#f6f7f9; --card:#fff; --ink:#1d2433; --sub:#5d6678; --line:#e3e6ec; --acc:#2f5bd3; --good:#1f8a4c; --warn:#b4541a; }
  * { box-sizing: border-box; }
  body { margin:0; font-family: "Malgun Gothic","Apple SD Gothic Neo",system-ui,sans-serif; background:var(--bg); color:var(--ink); font-size:14px; }
  header { background:#1d2433; color:#fff; padding:18px 24px; }
  header h1 { margin:0 0 4px; font-size:20px; }
  header p { margin:0; color:#c5cbd8; font-size:13px; }
  main { max-width:1180px; margin:0 auto; padding:20px 24px 60px; }
  section { display:none; } section.on { display:block; }
  .card { background:var(--card); border:1px solid var(--line); border-radius:10px; padding:16px 18px; margin-bottom:16px; }
  .card h2 { font-size:16px; margin:0 0 10px; }
  .card h3 { font-size:14px; margin:14px 0 6px; color:var(--sub); }
  .muted { color:var(--sub); font-size:12.5px; }
  .ball { display:inline-flex; align-items:center; justify-content:center; width:34px; height:34px; border-radius:50%; font-weight:700; color:#fff; margin:2px; text-shadow:0 1px 1px rgba(0,0,0,.25); font-size:14px; }
  .ball.sm { width:24px; height:24px; font-size:11px; margin:1px; }
  .b1{background:#f2b705;} .b2{background:#3d7be0;} .b3{background:#e2463c;} .b4{background:#8a8f99;} .b5{background:#2fa55a;}
  .plus { margin:0 6px; color:var(--sub); font-weight:700; }
  .game { display:flex; align-items:center; gap:14px; padding:10px 0; border-bottom:1px dashed var(--line); flex-wrap:wrap; }
  .game:last-child { border-bottom:0; }
  .game .tag { width:26px; font-weight:700; color:var(--acc); }
  .chips { display:flex; gap:6px; flex-wrap:wrap; }
  .chip { font-size:11.5px; background:#f0f2f6; border-radius:999px; padding:3px 8px; color:var(--sub); }
  table { border-collapse:collapse; width:100%; font-size:12.5px; }
  th, td { border-bottom:1px solid var(--line); padding:5px 6px; text-align:center; }
  th { background:#f3f5f9; position:sticky; top:42px; cursor:pointer; white-space:nowrap; }
  .grid2 { display:grid; grid-template-columns:repeat(auto-fit,minmax(330px,1fr)); gap:16px; }
  .bar { display:flex; align-items:center; gap:8px; margin:3px 0; font-size:12.5px; }
  .bar .lab { width:92px; text-align:right; color:var(--sub); flex:none; }
  .bar .trk { flex:1; background:#eef1f6; border-radius:4px; height:16px; position:relative; }
  .bar .fil { background:#7d9be8; height:100%; border-radius:4px; }
  .bar .fil.hi { background:var(--acc); }
  .bar .val { width:84px; flex:none; font-variant-numeric:tabular-nums; }
  .controls { display:flex; gap:12px; flex-wrap:wrap; align-items:flex-end; }
  .controls label { display:flex; flex-direction:column; gap:4px; font-size:12px; color:var(--sub); }
  input, select { font:inherit; padding:6px 8px; border:1px solid #cdd3de; border-radius:6px; }
  .btn { background:var(--acc); color:#fff; border:0; padding:8px 16px; border-radius:6px; cursor:pointer; font:inherit; font-weight:700; }
  .btn.ghost { background:#fff; color:var(--acc); border:1px solid var(--acc); }
  .note { background:#fff8ec; border:1px solid #f1d9ae; border-radius:8px; padding:10px 14px; font-size:13px; line-height:1.6; }
  .ok { color:var(--good); font-weight:700; } .ng { color:var(--warn); font-weight:700; }
  .wsel button { border:1px solid #cdd3de; background:#fff; padding:5px 10px; border-radius:6px; cursor:pointer; margin:0 4px 4px 0; font:inherit; }
  .wsel button.on { background:var(--acc); color:#fff; border-color:var(--acc); }
  .heat { font-variant-numeric:tabular-nums; }
  .tblwrap { max-height:640px; overflow:auto; }
  .tblwrap th { top:0; }
  ul.tight { margin:6px 0; padding-left:20px; line-height:1.7; }
  /* 앱판: 휴대폰·아이패드 */
  * { min-width:0; }
  body { overflow-x:clip; -webkit-text-size-adjust:100%; }
  .scroll { overflow-x:auto; -webkit-overflow-scrolling:touch; }
  .grid2 { grid-template-columns:repeat(auto-fit,minmax(min(330px,100%),1fr)); }
  .btn, .wsel button { min-height:42px; }
  .status { display:flex; gap:8px; flex-wrap:wrap; margin-top:10px; }
  .status span { background:rgba(255,255,255,.1); border-radius:999px; padding:4px 10px; font-size:12.5px; color:#e3e8f2; }
  .status b { color:#ffd65a; }
  .pickrow { display:flex; align-items:center; gap:8px; flex-wrap:wrap; }
  .mini { border:1px solid #cdd3de; background:#fff; color:var(--sub); border-radius:6px; padding:4px 10px; font:inherit; font-size:12px; cursor:pointer; min-height:32px; }
  .mini:hover { border-color:var(--acc); color:var(--acc); }
  .rank { font-weight:700; border-radius:6px; padding:2px 8px; font-size:12.5px; }
  .rank.win { background:#e6f4ea; color:var(--good); } .rank.lose { background:#f0f2f6; color:var(--sub); }
  .ball.hit { outline:3px solid #1d2433; outline-offset:1px; }
  .numpad { display:grid; grid-template-columns:repeat(9,1fr); gap:4px; max-width:420px; }
  .numpad button { aspect-ratio:1; border:1px solid #cdd3de; background:#fff; border-radius:50%; font:inherit; font-weight:700; cursor:pointer; padding:0; color:var(--ink); }
  .numpad button.on { color:#fff; border-color:transparent; }
  textarea { font:inherit; width:100%; min-height:110px; padding:10px; border:1px solid #cdd3de; border-radius:8px; }
  .toast { position:fixed; left:50%; bottom:20px; transform:translateX(-50%); background:#1d2433; color:#fff; padding:10px 16px; border-radius:8px; font-size:13px; opacity:0; transition:opacity .2s; pointer-events:none; z-index:20; }
  .toast.on { opacity:1; }
  @media (max-width:700px) {
    header { padding:14px 16px; } header h1 { font-size:18px; } header h1 span { display:block; margin-top:2px; }
    main { padding:12px 10px 50px; }
    .card { padding:14px 12px; border-radius:8px; }
    .game { gap:6px; } .game .chips { width:100%; }
    .ball { width:30px; height:30px; font-size:13px; }
    .controls label { flex:1 1 140px; } .controls input, .controls select { width:100% !important; }
    input, select, textarea { font-size:16px; }
    #popBars { columns:1 !important; }
    .bar .lab { width:74px; } .bar .val { width:76px; font-size:11.5px; }
    th { top:0; white-space:normal; font-size:11.5px; }
    th, td { padding:5px 3px; }
    .ball.sm { width:22px; height:22px; font-size:10.5px; margin:0 1px; }
    .game .tag { width:auto !important; min-width:40px; }
  }
  /* 번호 공은 항상 한 줄 */
  .game > div:not(.chips), td:has(> .ball), .pickrow > div { white-space:nowrap; }
  .ball { vertical-align:middle; }
  /* 상단 바 + 목차 버튼 (옆으로 밀지 않고 버튼으로 이동) */
  .appbar { position:sticky; top:0; z-index:10; background:#fff; border-bottom:1px solid var(--line); box-shadow:0 2px 6px rgba(29,36,51,.05); }
  .appbar .bar { display:flex; align-items:center; gap:6px; max-width:1180px; margin:0 auto; padding:6px 16px; }
  .appbar .cur { flex:1; display:flex; flex-direction:column; line-height:1.25; }
  .appbar .cur .muted { font-size:11px; } .appbar .cur b { font-size:16px; color:var(--ink); }
  .iconbtn { display:inline-flex; flex-direction:column; align-items:center; justify-content:center; gap:2px; min-width:58px; min-height:52px; padding:4px 6px; border:0; background:none; border-radius:10px; cursor:pointer; color:#2f8f8a; font:inherit; font-size:11.5px; }
  .iconbtn span { color:var(--sub); }
  .iconbtn svg { width:30px; height:30px; }
  .iconbtn .sndico { font-size:24px; line-height:30px; height:30px; }
  .iconbtn.off .sndico { filter:grayscale(1); opacity:.55; }
  .iconbtn:hover, .iconbtn:focus-visible, .iconbtn[aria-expanded=true] { background:#e8f4f3; outline:none; }
  #tabs { display:none; grid-template-columns:repeat(3,minmax(0,1fr)); gap:6px; max-width:1180px; margin:0 auto; padding:4px 16px 12px; }
  .appbar.open #tabs { display:grid; }
  #tabs button { min-height:46px; border:1px solid #d5dbe5; background:#fff; border-radius:10px; font:inherit; font-size:13.5px; color:var(--ink); cursor:pointer; padding:6px 4px; line-height:1.25; }
  #tabs button.on { background:var(--acc); border-color:var(--acc); color:#fff; font-weight:700; }
  @media (min-width:900px) {
    #tabs { display:grid; grid-template-columns:repeat(6,minmax(0,1fr)); padding-top:0; }
    #menuBtn { display:none; }
  }
  .bigqr { display:flex; align-items:center; gap:14px; padding:14px 18px; border-radius:14px; background:#2f8f8a; color:#fff; cursor:pointer; font-weight:700; font-size:16px; min-height:72px; flex:1 1 240px; }
  .bigqr svg { width:44px; height:44px; flex:none; }
  .bigqr small { display:block; font-weight:400; font-size:12.5px; opacity:.9; }
  .bigqr.ghost { background:#fff; color:#2f8f8a; border:1.5px solid #2f8f8a; }
  .bigqr.ghost small { color:var(--sub); }
  button.bigqr { border:0; font-family:inherit; text-align:left; }
  #qrLive { position:fixed; inset:0; z-index:9999; background:#000; display:none; flex-direction:column; align-items:center; justify-content:center; }
  #qrLive.on { display:flex; }
  #qrLive video { position:absolute; inset:0; width:100%; height:100%; object-fit:cover; }
  #qrLive .frame { position:relative; width:min(70vw,70vh,340px); aspect-ratio:1; border-radius:18px; box-shadow:0 0 0 200vmax rgba(0,0,0,.45); border:3px solid #fff; }
  #qrLive .frame.hit { border-color:#3ddc84; }
  #qrLive .msg { position:relative; margin-top:18px; color:#fff; font-size:16px; font-weight:700; text-align:center; padding:0 20px; text-shadow:0 1px 3px #000; }
  #qrLive .bar { position:absolute; left:0; right:0; bottom:max(24px, env(safe-area-inset-bottom)); display:flex; gap:12px; justify-content:center; }
  #qrLive .bar button { background:rgba(255,255,255,.92); color:#222; border:0; border-radius:999px; padding:12px 20px; font-size:15px; font-weight:700; font-family:inherit; }
  /* 당첨 판매점 */
  .shop { display:grid; grid-template-columns:auto minmax(0,1fr) auto; gap:4px 10px; align-items:start; padding:10px 0; border-bottom:1px dashed var(--line); }
  .shop:last-child { border-bottom:0; }
  .shop .rk { font-weight:700; font-size:12px; border-radius:6px; padding:3px 7px; white-space:nowrap; }
  .rk1 { background:#fdecc8; color:#8a5a00; } .rk2 { background:#e4ecfb; color:#2f5bd3; }
  .shop .nm { font-weight:700; } .shop .ad { color:var(--sub); font-size:12.5px; }
  .shop .tp { font-size:11.5px; border:1px solid #cdd3de; border-radius:999px; padding:1px 7px; margin-left:4px; color:var(--sub); white-space:nowrap; font-weight:400; }
  .shop .closed { color:var(--warn); font-size:11.5px; margin-left:4px; font-weight:400; }
  .shop a.mini { text-decoration:none; white-space:nowrap; }
  /* QR 스캔 */
  .qrbtns { display:flex; gap:8px; flex-wrap:wrap; margin-top:10px; }
  .qrbtns label.btn { display:inline-flex; align-items:center; }
  .qrbtns input[type=file] { position:absolute; width:1px; height:1px; opacity:0; }
  .qrbtns { position:relative; }
  .ticket { border:1px dashed #cdd3de; border-radius:8px; padding:10px 12px; margin-top:10px; background:#fcfcfd; }
  .ticket .game .tag { color:var(--ink); }
  /* 직접 다시 뽑기 */
  .gotoGen { display:flex; align-items:center; justify-content:space-between; gap:12px; flex-wrap:wrap; background:#f3f7ff; }
  .card h3.gh { color:var(--ink); font-size:15px; margin:18px 0 8px; }
  .card h3.gh .muted { font-weight:400; font-size:12px; margin-left:4px; }
  .rowbtns { display:flex; gap:8px; flex-wrap:wrap; margin-top:8px; }
  .numin label { display:block; font-weight:700; font-size:14px; margin-bottom:6px; }
  .numin label small, label.sel small { font-weight:400; color:var(--sub); font-size:12px; margin-left:4px; }
  .inrow { display:flex; gap:8px; max-width:360px; }
  .inrow input { flex:1; min-width:0; font:inherit; font-size:17px; padding:10px 12px; border:1.5px solid #cdd3de; border-radius:10px; }
  .inrow input:focus { border-color:var(--acc); outline:none; }
  .inrow .btn { min-width:72px; border-radius:10px; }
  .chiplist { display:flex; flex-wrap:wrap; gap:6px; margin:8px 0 14px; min-height:32px; align-items:center; }
  .nchip { display:inline-flex; align-items:center; gap:4px; border:1px solid #cdd3de; background:#fff; border-radius:999px; padding:2px 10px 2px 3px; font:inherit; font-size:12px; color:var(--sub); cursor:pointer; min-height:32px; }
  .nchip .ball.sm { margin:0; }
  .nchip.ex .ball { background:#c9ced8 !important; color:#fff; text-decoration:line-through; }
  .selgrid { display:grid; grid-template-columns:repeat(auto-fit,minmax(240px,1fr)); gap:14px 18px; }
  label.sel { display:flex; flex-direction:column; gap:6px; font-weight:700; font-size:15px; color:var(--ink); }
  label.sel small { margin-left:0; }
  label.sel select { font:inherit; font-size:16px; font-weight:400; color:var(--ink); padding:11px 12px; min-height:50px; border:1.5px solid var(--acc); border-radius:10px; background:#fff; }
  .sumrow { display:flex; align-items:center; gap:8px; flex-wrap:wrap; margin-top:12px; }
  .sumrow[hidden] { display:none; }
  .mslip { flex:none; display:block; }
.slipmap { display:grid; grid-template-columns:repeat(7,1fr); gap:4px; max-width:340px; margin:8px 0; }
.slipmap span { aspect-ratio:1; display:flex; align-items:center; justify-content:center; border-radius:6px; font-size:12px; font-weight:700; color:#5a2a10; border:1px solid #f1c7b8; }
.slipmap span small { display:block; font-weight:400; font-size:10px; color:#7a4a30; }
.sliptbl td, .sliptbl th { text-align:center; padding:4px 6px; }
.decgrid { display:grid; grid-template-columns:repeat(auto-fit,minmax(150px,1fr)); gap:10px 14px; }
  .decgrid label { display:flex; flex-direction:column; gap:5px; font-weight:700; font-size:14px; color:var(--ink); }
  .decgrid select { font:inherit; font-size:16px; font-weight:400; color:var(--ink); padding:10px; min-height:48px; border:1.5px solid var(--acc); border-radius:10px; background:#fff; }
  .decgrid select.set { background:#eef4ff; font-weight:700; }
  .sumrow input { width:96px; font:inherit; font-size:16px; padding:8px 10px; border:1px solid #cdd3de; border-radius:8px; }
  label.chk { display:flex; gap:8px; align-items:flex-start; margin-top:14px; font-size:13px; color:var(--sub); }
  label.chk input { width:18px; height:18px; margin-top:1px; flex:none; }
  .note { border-radius:8px; padding:9px 12px; font-size:13px; background:#f3f7ff; margin-top:6px; line-height:1.55; }
  .note.warn { background:#fdf0ec; color:var(--warn); }
  button:disabled { opacity:.45; cursor:default; }
  @media (prefers-reduced-motion:reduce) { .toast { transition:none; } }
/*__FXCSS__*/
</style>
</head>
<body>
<header>
  <h1>민이의 로또 분석기 <span style="font-size:13px;font-weight:400;color:#c5cbd8">로또 6/45 · v3 추천 · 동행복권 공식 데이터</span></h1>
  <p id="hdr"></p>
  <div class="status" id="status"></div>
</header>
<div class="appbar" id="appbar">
  <div class="bar">
    <div class="cur"><span class="muted">지금 보는 화면</span><b id="curTab">추천 번호</b></div>
    <button class="iconbtn" id="sndBtn" type="button" title="효과음 켜기/끄기" aria-pressed="false"><b class="sndico" aria-hidden="true">🔊</b><span id="sndTxt">소리</span></button>
    <button class="iconbtn" type="button" id="qrTop" title="QR코드로 당첨 확인">
      <svg viewBox="0 0 48 48" aria-hidden="true"><use href="#ico-qr"/></svg><span>QR코드</span>
    </button>
    <button class="iconbtn" id="menuBtn" aria-expanded="false" aria-controls="tabs" title="목차">
      <svg viewBox="0 0 48 48" aria-hidden="true"><use href="#ico-menu"/></svg><span>목차</span>
    </button>
  </div>
  <nav id="tabs" aria-label="목차">
    <button data-s="pick" class="on">추천 번호</button>
    <button data-s="gen">직접 다시 뽑기</button>
    <button data-s="score">추천 성적표</button>
    <button data-s="mine">내 번호·당첨 확인</button>
    <button data-s="shop">당첨 판매점</button>
    <button data-s="hist">회차별 당첨번호</button>
    <button data-s="num">번호별 기간 분석</button>
    <button data-s="pat">패턴 통계</button>
    <button data-s="miss">미출현·중복</button>
    <button data-s="pop">인기도 분석</button>
    <button data-s="off">공식 통계</button>
    <button data-s="check">검증·백테스트</button>
    <button data-s="request">수정 요청</button>
  </nav>
</div>
<svg width="0" height="0" style="position:absolute" aria-hidden="true">
  <symbol id="ico-qr" viewBox="0 0 48 48"><g fill="none" stroke="currentColor" stroke-width="3.6" stroke-linecap="square"><path d="M4 15V4h11M33 4h11v11M44 33v11H33M15 44H4V33"/><rect x="11" y="11" width="10" height="10"/><rect x="27" y="11" width="10" height="10"/><rect x="11" y="27" width="10" height="10"/></g><g fill="currentColor"><rect x="27" y="27" width="4" height="4"/><rect x="33" y="27" width="4" height="4"/><rect x="30" y="31" width="4" height="4"/><rect x="27" y="34" width="4" height="4"/><rect x="34" y="34" width="4" height="4"/></g></symbol>
  <symbol id="ico-menu" viewBox="0 0 48 48"><g fill="none" stroke="currentColor" stroke-width="3"><rect x="5" y="5" width="6" height="6"/><rect x="5" y="16" width="6" height="6"/><rect x="5" y="27" width="6" height="6"/><rect x="5" y="38" width="6" height="6"/><path d="M17 8h27M17 19h27M17 30h27M17 41h27"/></g></symbol>
</svg>
<main>
<div class="card" id="moveBanner" hidden style="border:2px solid #2f8f8a;background:#effaf8">
  <h2 style="margin-bottom:6px">📢 앱 주소가 바뀌었어요</h2>
  <div class="muted" style="font-size:13.5px;line-height:1.6">이 주소(claude.ai)는 <b>QR 갖다 대기 인식이 안 되고</b>, 업데이트도 늦을 수 있어요. 아래 버튼을 누르면 <b>저장함 기록까지 그대로</b> 새 주소로 옮겨져요. 열린 화면(Safari·Chrome)에서 <b>공유 → 홈 화면에 추가</b>를 해 주세요.</div>
  <div class="pickrow" style="margin-top:10px"><a class="btn" id="moveGo" href="https://bgm5082-byte.github.io/lotto_kyungmin/" target="_blank" rel="noopener">기록 들고 새 주소로 이동</a><span class="muted" id="moveInfo"></span></div>
  <div class="muted" style="margin-top:8px">홈 화면 앱에서 기록이 안 보이면: 저장함 → <b>다른 기기로 옮기기</b> 칸에 붙여 넣고 불러오기를 누르세요. (버튼을 누를 때 옮기기 링크가 복사돼요)</div>
</div>
<section id="s-pick" class="on">
  <div class="card">
    <h2 id="pickTitle"></h2>
    <div class="wsel" id="pickView" style="margin:4px 0 10px" role="group" aria-label="추천 방식 고르기"></div>
    <div class="muted" id="pickSub"></div>
    <div id="fixedPicks" style="margin-top:8px"></div>
  </div>
  <div class="card gotoGen">
    <div><b>원하는 조건으로 직접 뽑고 싶다면?</b><div class="muted">고정수·제외수·홀짝·저고·AC·합계를 정해서 새로 뽑을 수 있어요.</div></div>
    <button class="btn" data-go="gen">직접 다시 뽑기 →</button>
  </div>
  <div class="card">
    <h2>방식별 비교</h2>
    <div id="v1cmp"></div>
  </div>
  <div class="card">
    <h2>추천 조합을 고른 기준</h2>
    <ul class="tight" id="criteria"></ul>
  </div>
</section>

<section id="s-score">
  <div class="card">
    <h2>추천 성적표</h2>
    <div class="muted">앱이 추첨 전에 올린 추천 번호와 실제 결과예요. 회차마다 자동으로 쌓이고, 낙첨도 그대로 남겨요.</div>
    <div id="scSum" style="margin-top:10px"></div>
  </div>
  <div class="card"><h2>회차별 결과</h2><div id="scList"></div></div>
</section>

<section id="s-gen">
  <div class="card">
    <h2>직접 다시 뽑기</h2>
    <div class="muted">① 번호를 입력하고, ②~⑧은 칸을 눌러 보기에서 고른 뒤 <b>조합 생성</b>을 누르세요. 조건에 맞는 조합만 골라서 뽑아요. 보기 옆 괄호 안 %는 지금까지 1등 번호 중 그 조건에 맞았던 비율이에요.</div>
  </div>
  <div class="card">
    <h3 class="gh" style="margin-top:0">① 고정수 · 제외수 <span class="muted" id="gPadInfo"></span></h3>
    <div class="numin">
      <label for="gFixIn">고정수 <small>모든 게임에 꼭 넣을 번호 · 최대 5개</small></label>
      <div class="inrow"><input id="gFixIn" type="text" inputmode="numeric" pattern="[0-9]*" maxlength="20" placeholder="1~45 번호 입력" autocomplete="off" enterkeyhint="done"><button class="btn" id="gFixAdd">추가</button></div>
      <div class="chiplist" id="gFixList"></div>
      <label for="gExIn">제외수 <small>절대 넣지 않을 번호 · 최대 30개</small></label>
      <div class="inrow"><input id="gExIn" type="text" inputmode="numeric" pattern="[0-9]*" maxlength="60" placeholder="1~45 번호 입력" autocomplete="off" enterkeyhint="done"><button class="btn" id="gExAdd">추가</button></div>
      <div class="chiplist" id="gExList"></div>
    </div>
    <div class="muted" style="font-size:12px">번호를 하나 입력하고 <b>추가</b>를 누르세요. 여러 개는 띄어쓰기나 쉼표로 나눠 한 번에 넣을 수도 있어요(예: 7 27). 넣은 번호를 누르면 빠져요.</div>
    <div class="rowbtns"><button class="mini" id="gFixClr">고정수 비우기</button><button class="mini" id="gExClr">제외수 비우기</button></div>
  </div>
  <div class="card">
    <div class="selgrid">
      <label class="sel">② 홀 : 짝 비율<small>홀수 개수 : 짝수 개수</small><select id="gOddSel"></select></label>
      <label class="sel">③ 저 : 고 비율<small>저 1~22 · 고 23~45</small><select id="gLowSel"></select></label>
      <label class="sel">④ AC값<small>번호 간격이 얼마나 다양한지 (0~10, 클수록 고르게 흩어짐)</small><select id="gAcSel"></select></label>
      <label class="sel">⑤ 합계 범위<small>6개 번호를 더한 값 (21~255)</small><select id="gSumSel"></select></label>
    </div>
    <div class="sumrow" id="gSumCustom" hidden>
      <span class="muted">직접 입력</span>
      <input id="gSumMin" type="number" min="21" max="255" inputmode="numeric" aria-label="합계 최소"> ~
      <input id="gSumMax" type="number" min="21" max="255" inputmode="numeric" aria-label="합계 최대">
      <span class="muted" id="gSumInfo"></span>
    </div>
  </div>
  <div class="card">
    <h3 class="gh" style="margin-top:0">⑥ 번호대별 개수 <span class="muted" id="gDecInfo"></span></h3>
    <div class="muted" style="font-size:12px;margin-bottom:10px">번호대마다 몇 개를 넣을지 고르세요. <b>상관없음</b>인 번호대는 남는 자리를 알아서 채워요. 보기 옆 %는 지금까지 1등 번호 중 그 번호대에서 그 개수가 나온 비율이에요.</div>
    <label class="sel" style="margin-bottom:12px">자주 나온 모양에서 한 번에 고르기<small>1~9 · 10~19 · 20~29 · 30~39 · 40~45 순서</small><select id="gDecPat"></select></label>
    <div class="decgrid" id="gDecGrid"></div>
  </div>
  <div class="card">
    <h3 class="gh" style="margin-top:0">⑦ 로또 용지 모양 <span class="muted" id="gSlipInfo"></span></h3>
    <div class="muted" style="font-size:12px;margin-bottom:10px">로또 용지(1~7 / 8~14 / … / 43~45)에 찍었을 때의 모양이에요. <b>한 줄</b>은 가로·세로·대각선 직선이고, <b>붙어서 일자</b>는 그 직선에서 칸이 서로 맞닿아 이어진 개수예요. 뽑은 조합마다 오른쪽에 작은 용지 그림이 나와요.</div>
    <div class="selgrid">
      <label class="sel">한 줄에 놓이는 최대 개수<small>가로·세로·대각선 한 직선 위</small><select id="gSlLine"></select></label>
      <label class="sel">붙어서 일자로 이어진 최대 개수<small>맞닿은 칸이 한 줄로 이어진 길이</small><select id="gSlChain"></select></label>
      <label class="sel">쓰는 가로줄 수<small>용지 7줄 중 번호가 놓인 줄</small><select id="gSlRows"></select></label>
      <label class="sel">쓰는 세로칸 수<small>용지 7칸 중 번호가 놓인 칸</small><select id="gSlCols"></select></label>
    </div>
    <details style="margin-top:12px"><summary><b>지금까지 1등 번호를 용지에 찍어 본 결과</b></summary><div id="slipStats"></div></details>
  </div>
  <div class="card">
    <h3 class="gh" style="margin-top:0">⑧ 연번 (연속 번호) <span class="muted" id="gRunInfo"></span></h3>
    <div class="muted" style="font-size:12px;margin-bottom:10px">연번은 7·8처럼 바로 이어지는 번호예요. <b>2연번</b>은 2개(7 8), <b>3연번</b>은 3개(7 8 9)가 이어진 거예요. 보기 옆 %는 지금까지 1등 번호 중 그 모양이 나온 비율이고, 괄호 안은 아무렇게나 고른 조합의 비율이에요.</div>
    <label class="sel">연번 모양<small>고른 모양만 나오게 뽑아요</small><select id="gRunSel"></select></label>
  </div>
  <div class="card">
    <h3 class="gh" style="margin-top:0">그 밖의 설정</h3>
    <div class="controls">
      <label>분석 방식<select id="gMode">
        <option value="v3">v3 방식 (기본 · 게임끼리 가장 덜 겹치게)</option>
        <option value="mix">통합 (v1 절반 + v2 절반)</option>
        <option value="v1">v1 방식만 (1번째 분석기)</option>
        <option value="v2">v2 방식만 (2번째 분석기)</option>
      </select></label>
      <label>게임 수 (1~50)<select id="gGames"></select></label>
      <label>번호 점수 방식<select id="gPreset">
        <option value="mix">혼합 (단기+장기+미출현)</option>
        <option value="hot">단기 핫번호 위주</option>
        <option value="cold">장기 미출현 위주</option>
        <option value="flat">점수 없이 패턴만</option>
      </select></label>
      <label>인기 조합 회피 (v3·v2에 적용)<select id="gPop">
        <option value="15">강하게 (추천)</option>
        <option value="7">보통</option>
        <option value="0">사용 안 함</option>
      </select></label>
    </div>
    <label class="chk"><input type="checkbox" id="gBase" checked> 나머지 기본 필터도 적용 (⑧ 연번을 기본으로 두면 2연번까지, 끝수, 이월·이웃수, 한 번호대 몰림, 첫수~끝수 간격)</label>
    <div id="gCheck" style="margin-top:10px"></div>
    <div class="rowbtns" style="margin-top:10px">
      <button class="btn" id="gRun">조합 생성</button>
      <button class="btn ghost" id="gReset">조건 초기화</button>
      <button class="btn ghost" id="gSave">이 설정을 기본값으로</button>
    </div>
    <div class="muted" style="margin-top:6px">설정은 이 기기에만 저장돼요. <b>이 설정을 기본값으로</b>를 누르면 다음에 열어도 그대로예요. 조건은 취향대로 범위를 좁히는 기능이에요. 어떤 조합이든 1등 확률은 똑같이 1/8,145,060이에요.</div>
  </div>
  <div class="card" id="genCard" hidden>
    <h2 id="genTitle">뽑은 조합</h2>
    <div id="genOut"></div>
    <div class="rowbtns" style="margin-top:8px"><button class="btn ghost" id="gSaveAll">전부 저장함에 저장</button><button class="btn ghost" id="gCopy">번호 복사</button></div>
  </div>
</section>

<section id="s-mine">
  <div class="card">
    <h2>복권 용지 QR로 확인</h2>
    <div class="muted">로또 용지 오른쪽의 QR코드를 찍으면 회차와 A~E 게임 번호를 읽어서 바로 등수를 보여 드려요. 여러 장을 한 번에 찍어도 되지만, 한 장씩 QR이 크고 선명하게 나오게 찍으면 가장 정확해요.</div>
    <div class="qrbtns">
      <button type="button" class="bigqr" id="qrLiveBtn"><svg viewBox="0 0 48 48" aria-hidden="true"><use href="#ico-qr"/></svg><span>QR코드 찍기<small>카메라를 QR에 갖다 대면 바로 읽어요 (셔터 없음)</small></span></button>
      <input type="file" id="qrCam" accept="image/*" capture="environment" hidden>
      <label class="bigqr ghost" for="qrPic"><svg viewBox="0 0 48 48" aria-hidden="true"><use href="#ico-qr"/></svg><span>앨범에서 선택<small>찍어 둔 용지 사진으로 확인</small></span><input type="file" id="qrPic" accept="image/*"></label>
    </div>
    <div class="controls" style="margin-top:10px">
      <label style="flex:1 1 260px">또는 QR 주소 붙여넣기<input id="qrText" placeholder="예: http://m.dhlottery.co.kr/?v=1253q…"></label>
      <button class="btn ghost" id="qrGo">읽기</button>
    </div>
    <div id="qrOut"></div>
    <div id="qrPhoto"></div>
    <div id="qrLive" aria-modal="true" role="dialog"><video id="qrVideo" playsinline muted autoplay></video><div class="frame" id="qrFrame"></div><div class="msg" id="qrLiveMsg">용지의 QR코드를 네모 안에 맞춰 주세요</div><div class="bar"><button type="button" id="qrTorch" hidden>🔦 플래시</button><button type="button" id="qrSnap">📷 사진으로 찍기</button><button type="button" id="qrClose">닫기</button></div></div>
  </div>
  <div class="card">
    <h2>당첨 확인</h2>
    <div class="muted">번호 6개를 누르거나 입력하고 회차를 고르세요. 보너스까지 따져서 등수를 알려 드려요.</div>
    <div class="numpad" id="pad" style="margin-top:10px"></div>
    <div class="controls" style="margin-top:10px">
      <label>번호 6개<input id="cNums" placeholder="예: 3, 11, 19, 27, 35, 42" inputmode="numeric" style="width:230px"></label>
      <label>회차<select id="cRound"></select></label>
      <button class="btn" id="cSave">저장함에 저장</button>
      <button class="btn ghost" id="cClear">지우기</button>
    </div>
    <div id="cOut" style="margin-top:10px"></div>
  </div>
  <div class="card" id="histCard">
    <h2>저장함 — 내가 찍고 확인한 기록</h2>
    <div class="muted">QR로 찍은 용지는 자동으로 여기에 쌓여요. 직접 입력한 번호와 추천 번호도 저장할 수 있어요. 결과는 매주 업데이트 때 자동으로 채워져요. <b>기록은 이 기기에만 있고 다른 사람에게 보이지 않아요.</b></div>
    <div id="hSum" style="margin-top:10px"></div>
    <div class="wsel" id="hFilter" style="margin-top:10px"></div>
    <div class="controls" style="margin:6px 0 10px"><label>회차 찾기<input id="hFind" type="number" inputmode="numeric" placeholder="예: 1220" style="width:120px"></label></div>
    <div id="hList"></div>
    <div class="pickrow" style="margin-top:12px"><button class="btn ghost" id="mAll">이번 추천 전부 저장</button><button class="mini" id="mCopy">기록 글로 복사</button><button class="mini" id="mDel">전부 삭제</button></div>
    <details style="margin-top:12px"><summary class="muted" style="cursor:pointer;min-height:32px">다른 기기로 옮기기 (백업·불러오기)</summary>
      <div class="muted" style="margin:8px 0">휴대폰과 아이패드의 저장함은 따로예요. <b>백업 코드 복사</b>를 눌러 다른 기기의 이 앱에서 아래 칸에 붙여 넣고 <b>불러오기</b>를 누르면 합쳐져요. 같은 기록은 한 번만 들어가요.</div>
      <div class="pickrow"><button class="btn ghost" id="bkCopy">백업 코드 복사</button></div>
      <textarea id="bkText" placeholder="백업 코드를 붙여 넣으세요" style="margin-top:8px;min-height:80px"></textarea>
      <div class="pickrow" style="margin-top:6px"><button class="btn" id="bkLoad">불러오기</button></div>
    </details>
  </div>
</section>

<section id="s-request">
  <div class="card">
    <h2>앱 수정 요청</h2>
    <p>바꾸고 싶은 점을 적고 <b>요청문 복사</b>를 누른 다음, Claude 대화창에 붙여 넣으세요. Claude가 바로 고쳐서 <b>지금 이 링크에 그대로 반영</b>해요. 앱을 다시 설치하거나 주소를 바꿀 필요가 없어요.</p>
    <textarea id="rText" placeholder="예) 추천 게임 수를 5게임으로 바꿔줘 / 고정수 7을 항상 넣어줘 / 글씨를 더 크게 / 최근 20회 미출현 번호를 첫 화면에 보여줘"></textarea>
    <div class="pickrow" style="margin-top:8px"><button class="btn" id="rCopy">요청문 복사</button><span class="muted">작성 중인 글은 이 기기에 임시 저장돼요.</span></div>
    <div id="rPreview" class="muted" style="margin-top:10px;white-space:pre-wrap"></div>
  </div>
  <div class="card">
    <h2>자동 업데이트</h2>
    <ul class="tight" id="upInfo"></ul>
  </div>
  <div class="card">
    <h2>홈 화면에 앱처럼 추가하기</h2>
    <ul class="tight">
      <li><b>아이폰·아이패드 (Safari)</b>: 이 페이지를 연 뒤 공유 버튼 → <b>홈 화면에 추가</b>.</li>
      <li><b>안드로이드 (Chrome)</b>: 오른쪽 위 ⋮ 메뉴 → <b>홈 화면에 추가</b>.</li>
      <li>Claude 앱 안에서 열었다면 링크 공유에서 Safari·Chrome으로 연 다음 추가하면 돼요. 같은 claude.ai 계정으로 로그인되어 있어야 보여요.</li>
    </ul>
  </div>
</section>

<section id="s-num">
  <div class="card">
    <h2>번호별 출현 횟수 — 5 · 10 · 15 · 20 · 30 · 50 · 100회 · 전체</h2>
    <div class="muted">색이 진할수록 그 기간의 기대값보다 많이 나온 번호예요. 기대값 = 기간 × 6 / 45. 제목을 누르면 정렬돼요.</div>
    <div class="tblwrap" style="margin-top:10px"><table id="numTbl"></table></div>
  </div>
</section>

<section id="s-pat">
  <div class="card">
    <h2>패턴 통계</h2>
    <div class="wsel" id="patW"></div>
    <div class="muted">이월수·이웃수는 로또타파와 같은 방식(본번호+보너스 7개 기준)으로 계산했어요. 로또타파 수치와 기간별로 대조했을 때 모두 일치했어요.</div>
  </div>
  <div class="grid2" id="patGrid"></div>
</section>

<section id="s-miss">
  <div class="grid2">
    <div class="card"><h2>기간별 미출현 번호</h2><div id="missBox"></div></div>
    <div class="card"><h2>기간별 출현 중복 현황</h2><div class="wsel" id="dupW"></div><div id="dupBox"></div></div>
  </div>
</section>

<section id="s-shop">
  <div class="card">
    <h2>회차별 1등·2등 당첨 판매점</h2>
    <div class="muted">동행복권 공식 '당첨 판매점 조회' 자료예요 (262회부터). 인터넷 구매 당첨은 '인터넷 복권판매사이트'로 나와요. 지도 버튼은 네이버 지도에서 주소를 찾아요.</div>
    <div class="controls" style="margin-top:10px">
      <label>회차<select id="sRound"></select></label>
      <button class="btn ghost" id="sPrev">이전 회차</button>
      <button class="btn ghost" id="sNext">다음 회차</button>
    </div>
    <div id="sOut" style="margin-top:12px"></div>
  </div>
  <div class="card">
    <h2>1등이 가장 많이 나온 판매점</h2>
    <div class="muted" id="sTopSub"></div>
    <div id="sTop" style="margin-top:8px"></div>
  </div>
</section>

<section id="s-hist">
  <div class="card">
    <h2>회차별 당첨번호 (1회 ~ 최신)</h2>
    <div class="controls"><label>회차 검색<input id="hSearch" type="number" placeholder="예: 1000" style="width:110px"></label></div>
    <div class="tblwrap" style="margin-top:10px"><table id="histTbl"></table></div>
  </div>
</section>

<section id="s-pop">
  <div class="card"><h2>번호별 인기도 — 사람들이 얼마나 많이 고르는 번호인가</h2>
    <div class="muted" id="popSub"></div><div id="popBars" style="margin-top:10px;columns:2;column-gap:28px"></div></div>
  <div class="grid2">
    <div class="card"><h2>가장 많은 사람이 고른 당첨조합</h2><div id="popTop"></div></div>
    <div class="card"><h2>가장 적은 사람이 고른 당첨조합</h2><div id="popBot"></div></div>
  </div>
  <div class="card"><h2>1등 당첨자 유형 (자동·수동·반자동)</h2><div id="popType"></div></div>
</section>

<section id="s-off">
  <div class="card"><h2>공식 누적 히스토리</h2><div id="offHist"></div></div>
  <div class="card"><h2>공식 번호별 당첨 통계 — 최근 4·8·12·52주와 전체</h2><div class="muted">동행복권 통계 메뉴에서 받은 값(보너스 미포함)이에요. 제 계산과 모두 일치하는 것을 확인했어요.</div><div class="tblwrap" style="margin-top:8px"><table id="offNum"></table></div></div>
  <div class="grid2">
    <div class="card"><h2>함께 많이 나온 2개 번호</h2><div class="muted">공식 집계 기간: <span class="offFrom"></span>회 ~</div><div id="offPair"></div></div>
    <div class="card"><h2>함께 많이 나온 3개 · 4개 번호</h2><div class="muted">공식 집계 기간: <span class="offFrom"></span>회 ~</div><div id="offTri"></div></div>
  </div>
</section>

<section id="s-check">
  <div class="card"><h2>데이터 검증</h2><div id="checkBox"></div></div>
  <div class="card"><h2>백테스트 — 이 분석이 실제로 맞았는가</h2><div id="btBox"></div></div>
</section>
</main>

<script>
/*__DATA__*/
</script>
<script>
/*__ENGINE__*/
</script>
<script>
/*__FXJS__*/
</script>
<script>
(function () {
  "use strict";
  const E = window.LottoEngine, D = window.LOTTO_DATA, draws = D.draws, last = draws[draws.length - 1];
  const $ = (s) => document.querySelector(s);
  const ballClass = (n) => "b" + Math.min(5, Math.ceil(n / 10));
  const ball = (n, sm) => `<span class="ball ${ballClass(n)}${sm ? " sm" : ""}">${n}</span>`;
  const PRESETS = { mix: { hot: 0.5, long: 0.3, due: 0.5 }, hot: { hot: 1, long: 0.3, due: 0 }, cold: { hot: -0.5, long: -0.3, due: 1 }, flat: { hot: 0, long: 0, due: 0 } };

  $("#hdr").textContent = `데이터: 1회(${draws[0].date}) ~ ${last.drw}회(${last.date}) · 총 ${draws.length}회 · 출처: 동행복권 공식(dhlottery.co.kr) 추첨결과·통계 / 참고: lotto.co.kr, lottotapa.com · 생성일 ${D.builtAt}`;

  /* 기기 저장소 (없어도 동작) */
  const esc = (s) => String(s).replace(/[&<>"']/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
  const store = { get(k, d) { try { const v = localStorage.getItem("lottoApp." + k); return v == null ? d : JSON.parse(v); } catch (e) { return d; } }, set(k, v) { try { localStorage.setItem("lottoApp." + k, JSON.stringify(v)); return true; } catch (e) { return false; } } };
  const toastEl = document.createElement("div"); toastEl.className = "toast"; document.body.appendChild(toastEl);
  let toastT; const toast = (m) => { toastEl.textContent = m; toastEl.classList.add("on"); clearTimeout(toastT); toastT = setTimeout(() => toastEl.classList.remove("on"), 1800); };
  /* 효과음·애니메이션 (fx/sound.js → window.LottoSound, fx/anim.js → window.LottoAnim). 없거나 오류여도 앱은 그대로 동작 */
  const FX = {
    unlock() { try { window.LottoSound && LottoSound.unlock(); } catch (e) {} },
    sound(n, o) { try { return window.LottoSound ? LottoSound.play(n, o) : null; } catch (e) { return null; } },
    vibrate(p) { try { window.LottoSound ? LottoSound.vibrate(p) : navigator.vibrate && navigator.vibrate(p); } catch (e) {} },
    A(name, ...args) { try { return window.LottoAnim && LottoAnim[name] ? LottoAnim[name](...args) : null; } catch (e) { return null; } },
    scanFx(el) { return FX.A("scanFx", el); },
  };
  const copyText = async (t) => { try { await navigator.clipboard.writeText(t); toast("복사했어요"); } catch (e) { const a = document.createElement("textarea"); a.value = t; document.body.appendChild(a); a.select(); let ok = false; try { ok = document.execCommand("copy"); } catch (x) {} a.remove(); toast(ok ? "복사했어요" : "복사가 막혀 있어요. 길게 눌러 직접 복사해 주세요"); } };

  /* 상태 표시 */
  const addDays = (s, n) => { const [y, m, d] = s.split("-").map(Number), t = new Date(y, m - 1, d + n); return `${t.getFullYear()}-${String(t.getMonth() + 1).padStart(2, "0")}-${String(t.getDate()).padStart(2, "0")}`; };
  const nextDate = addDays(last.date, 7);
  $("#status").innerHTML = `<span>최신 <b>${last.drw}회</b> ${last.date}</span><span>다음 추첨 <b>${last.drw + 1}회</b> ${nextDate} (토) 20:35</span><span>앱 업데이트 ${D.builtAt}</span>`;

  /* 목차: 버튼으로 이동 (주소 #이름 으로 바로 열기) */
  const TABS = [...document.querySelectorAll("#tabs button")].map(b => b.dataset.s);
  const setMenu = (open) => { $("#appbar").classList.toggle("open", open); $("#menuBtn").setAttribute("aria-expanded", open ? "true" : "false"); };
  const showTab = (s) => {
    if (!TABS.includes(s)) s = "pick";
    document.querySelectorAll("#tabs button").forEach(x => x.classList.toggle("on", x.dataset.s === s));
    document.querySelectorAll("main section").forEach(x => x.classList.toggle("on", x.id === "s-" + s));
    const b = document.querySelector(`#tabs button[data-s="${s}"]`); $("#curTab").textContent = b ? b.textContent : "";
    document.dispatchEvent(new CustomEvent("tabshown", { detail: s }));
  };
  const goTab = (s) => { setMenu(false); if (location.hash !== "#" + s) location.hash = s; else showTab(s); window.scrollTo(0, 0); };
  document.querySelectorAll("#tabs button").forEach(b => b.onclick = () => goTab(b.dataset.s));
  $("#menuBtn").onclick = () => setMenu(!$("#appbar").classList.contains("open"));
  document.addEventListener("keydown", (e) => { if (e.key === "Escape") setMenu(false); });
  document.addEventListener("click", (e) => { if ($("#appbar").classList.contains("open") && !e.target.closest("#appbar")) setMenu(false); });
  $("#qrTop").addEventListener("click", () => { setMenu(false); if (location.hash !== "#mine") location.hash = "mine"; liveStart(); });
  window.addEventListener("hashchange", () => showTab(location.hash.slice(1)));
  /* 예전 주소에서 넘어온 기록: #import=… (주소의 # 뒤는 서버로 전송되지 않음) → 먼저 떼어 두고 저장함 화면으로 */
  const IMPORT = /^#import=/.test(location.hash) ? location.hash.slice(8) : null;
  if (IMPORT) { try { history.replaceState(null, "", location.pathname + location.search + "#mine"); } catch (e) { location.hash = "mine"; } }
  showTab(location.hash.slice(1));

  /* 추천 번호 */
  const chipsOf = (f, pop) => [`합 ${f.sum}`, `홀짝 ${f.odd}:${6 - f.odd}`, `저고 ${f.low}:${6 - f.low}`, `AC ${f.ac}`, f.run > 1 ? `${f.run}연번` : "연번없음", `끝수 ${f.ending}`, `이월 ${f.carry}`, `이웃 ${f.neighbor}`, `간극 ${f.span}`].map(c => `<span class="chip">${c}</span>`).join("") + (pop ? `<span class="chip" style="background:#e6f4ea;color:#1f8a4c;font-weight:700">예상 인기지수 ×${pop.toFixed(3)}</span>` : "");
  /* 로또 용지 미니 그림 (가로 7칸 × 7줄, 마지막 줄은 43~45) */
  const slipSvg = (nums) => { const c = 9, g = 2, s = c + g; let r = "";
    for (let n = 1; n <= 45; n++) { const x = ((n - 1) % 7) * s, y = Math.floor((n - 1) / 7) * s, on = nums.includes(n);
      r += `<rect x="${x + .5}" y="${y + .5}" width="${c}" height="${c}" rx="2" fill="${on ? "#e0533a" : "#fff"}" stroke="${on ? "#b8321c" : "#efc2b4"}"/>`; }
    return `<svg class="mslip" width="${7 * s}" height="${7 * s}" viewBox="0 0 ${7 * s} ${7 * s}" role="img" aria-label="로또 용지에 찍은 모양">${r}</svg>`; };
  const slipChip = (n) => { const s = E.slipFeat(n); return `<span class="chip">용지 한 줄 최대 ${s.line}개 · 붙은 일자 ${s.chain}개</span>`; };
  const SRCCOL = { v1: "#b4541a", v2: "#2f5bd3", v3: "#1c7a4a" };
  const renderGames = (picks) => picks.map((p, i) => `<div class="game"><span class="tag" style="width:58px;color:${SRCCOL[p.src] || "#2f5bd3"}">${i + 1}. ${p.src || ""}</span><div>${p.nums.map(n => ball(n)).join("")}</div>${slipSvg(p.nums)}<div class="chips">${chipsOf(p.f, p.pop)}${slipChip(p.nums)}<button class="mini saveBtn" data-n="${p.nums.join(",")}" data-src="${p.src || ""}">저장</button></div></div>`).join("") || `<div class="muted">조건을 만족하는 조합이 없어요. 고정수나 제외수를 줄여 보세요.</div>`;
  const P = D.picks;
  const VIEWS = { v3: P, v1: P.alt.v1, v2: P.alt.v2 }, pct = (x, k) => (x * 100).toFixed(k);
  const showPicks = (v) => {
    const S = VIEWS[v];
    $("#pickView").innerHTML = [["v3", "v3 추천"], ["v1", "v1 (선택)"], ["v2", "v2 (선택)"]].map(([k, l]) => `<button data-v="${k}" class="${k === v ? "on" : ""}" aria-pressed="${k === v}">${l}</button>`).join("");
    $("#pickTitle").textContent = `${P.round}회 ${v === "v3" ? "추천 조합" : v + " 방식 참고 조합"} ${S.picks.length}게임`;
    $("#pickSub").innerHTML = `<b style="color:var(--ink)">한 게임이라도 5등 이상 ${pct(S.any.p5, 1)}% · 4등 이상 ${pct(S.any.p4, 2)}%</b> (아무렇게나 ${P.games}게임을 사면 평균 ${pct(P.rand.p5, 1)}% · ${pct(P.rand.p4, 2)}%)<br>` + (v === "v3" ? `${last.drw}회까지의 공식 데이터로 만들었어요. ${S.nUsed}개 번호를 쓰고, 두 게임끼리는 ${S.ovMax}개까지만 겹쳐요. 일부만 산다면 1번부터 차례로 고르세요. 앞 게임끼리 가장 덜 겹쳐요.` : `예전 ${v} 방식으로 뽑은 참고용이에요. 성적표에는 v3 추천만 기록돼요.`);
    $("#fixedPicks").innerHTML = renderGames(S.picks);
  };
  $("#pickView").onclick = (e) => { const b = e.target.closest("button"); if (b) showPicks(b.dataset.v); };
  showPicks("v3");
  E.setPopModel(D.pop.model);
  const avg1 = draws.slice(-52).reduce((a, d) => a + d.w[0], 0) / 52;
  const F = E.buildFilter(draws);
  $("#criteria").innerHTML = [
    `<b>v3가 하는 일</b> — 게임을 하나씩 고르지 않고 <b>${P.games}게임을 한 묶음</b>으로 놓고 맞춰요. 번호를 바꾸고 맞바꾸기를 20만 번씩, 출발점을 바꿔 ${P.starts}번 하고 그중 확률이 가장 높은 묶음을 써요.`,
    `<b>① 당첨 확률 (가장 중요)</b> — 두 게임이 같은 추첨에서 동시에 당첨되는 경우를 줄이면, 한 게임이라도 당첨되는 추첨이 늘어요. 이번 묶음은 <b>5등 이상 ${pct(P.any.p5, 1)}%</b>, <b>4등 이상 ${pct(P.any.p4, 2)}%</b>예요(추첨 결과 8,145,060가지를 모두 세어 계산). 4등 이상은 ${P.games}게임으로 가능한 최대값이에요. 1등 확률은 어떤 번호든 게임당 1/8,145,060이라 ${P.games}게임이면 약 ${Math.round(8145060 / P.games).toLocaleString()}분의 1이에요.`,
    `<b>② 인기도</b> — 공식 3·4등 당첨자 수를 판매량으로 나눠 번호별 선호도를 학습했어요. 확률이 같으면 남들이 덜 고르는 조합을 골라서, 당첨됐을 때 나눠 가질 사람을 줄여요.`,
    `<b>③ 패턴 필터 (필수)</b> — 과거 1등 ${draws.length}회 분포의 주류 구간만 남겨요. 총합 ${F.sumMin}~${F.sumMax}, 홀짝·저고 2:4~4:2, AC 7 이상, 연번은 2연번까지, 동일 끝수는 2수2쌍까지, 첫수와 끝수 간극 ${F.spanMin} 이상, 이월수 ${F.carryMax}개 이하, 이웃수 ${F.neighborMax}개 이하, 한 번호대에 최대 ${F.maxZone}개, 로또 용지에서 한 직선(가로·세로·대각선)에 최대 ${F.lineMax}개. 과거 1등과 똑같은 조합, 등차수열, 같은 배수만 모인 조합은 제외해요. 추천 게임들은 홀짝과 저고 비율이 서로 다른 6가지 짝(예: 홀4:짝2·저2:고4, 홀3:짝3·저4:고2)만 쓰고, 같은 비율끼리의 짝(2:4·2:4, 3:3·3:3, 4:2·4:2)은 빼요. 6가지 짝은 전체 조합 비율대로 나눠 담아요 — 1등 확률은 비율과 상관없이 같고, 한쪽으로 몰리지 않게 하려는 거예요.`,
    `<b>④ 로또 용지 모양</b> — 지난 1등 번호를 용지에 찍어 보면 모양은 무작위로 뽑은 것과 같아요(한 직선에 3개가 놓인 경우가 절반). 그래서 모양으로 1등을 맞힐 수는 없어요. 다만 한 직선에 4개 이상 놓인 조합은 공식 당첨자 수로 보면 더 많은 사람이 산 모양이라(3·4등 당첨자 +9%, 1등 당첨자 +14%) 빼요. 당첨됐을 때 나눠 가질 사람을 줄이려는 거예요.`,
    `<b>일부러 뺀 것</b> — 많이 나온 수, 오래 안 나온 수, 이월수 같은 번호 점수는 최종 선택에 쓰지 않아요. 규칙 24가지를 시험했는데 다음 번호를 맞히는 규칙이 없었어요.`,
  ].map(x => `<li>${x}</li>`).join("");
  const avgPop = (S) => S.picks.reduce((x, p) => x + p.pop, 0) / S.picks.length;
  $("#v1cmp").innerHTML = `<div class="scroll"><table style="max-width:620px"><thead><tr><th>${P.games}게임 묶음</th><th>5등 이상<br>하나라도</th><th>4등 이상<br>하나라도</th><th>두 게임<br>최대 겹침</th><th>평균<br>인기지수</th></tr></thead><tbody>` +
    ["v3", "v1", "v2"].map(v => { const S = VIEWS[v]; return `<tr style="${v === "v3" ? "background:#eaf6ef;font-weight:700" : ""}"><td>${v}${v === "v3" ? " (추천)" : ""}</td><td>${pct(S.any.p5, 1)}%</td><td>${pct(S.any.p4, 2)}%</td><td>${S.ovMax}개</td><td>×${avgPop(S).toFixed(3)}</td></tr>`; }).join("") + `<tr><td>아무렇게나</td><td>${pct(P.rand.p5, 1)}%</td><td>${pct(P.rand.p4, 2)}%</td><td>-</td><td>×1.00</td></tr></tbody></table></div>
    <p>1등 확률은 네 가지 모두 똑같아요. 인기지수는 낮을수록 당첨됐을 때 나눠 가질 사람이 적어요.</p>
    <p class="muted">참고: 무작위 조합의 인기지수 분포는 하위 5% ×${D.pop.randPop[0].toFixed(3)}, 중간값 ×${D.pop.randPop[2].toFixed(3)}, 상위 5% ×${D.pop.randPop[4].toFixed(3)}이에요. 최근 52회 평균 1등 당첨자가 ${avg1.toFixed(1)}명이니까, 1등에 당첨되면 다른 당첨자는 평균 약 ${(avg1).toFixed(1)}명이에요. 인기지수 ×0.86 조합이라면 약 ${(avg1 * 0.86).toFixed(1)}명으로 줄어서, 1인당 당첨금이 약 ${(((avg1 + 1) / (avg1 * 0.86 + 1) - 1) * 100).toFixed(0)}% 늘어나는 셈이에요(대략적인 추정).</p>`;
  const parseList = (s) => (s || "").split(/[^0-9]+/).map(Number).filter(n => n >= 1 && n <= 45);
  /* ---------- 직접 다시 뽑기: ① 고정수·제외수(숫자 입력) ②~⑤ 홀짝·저고·AC·합계 ⑥ 번호대별 개수(보기에서 선택) ---------- */
  const sumOf = (a) => a.reduce((x, y) => x + y, 0);
  const featOf = (nums) => ({ odd: nums.filter(n => n % 2).length, low: nums.filter(n => n <= E.LOW_MAX).length, ac: E.acValue(nums), run: E.maxRun(nums), pairs: E.runPairs(nums), sum: sumOf(nums), dec: E.decCounts(nums), sl: E.slipFeat(nums) });
  const histF = draws.map(d => featOf(d.nums));
  const fmtP = (p) => p >= 10 ? p.toFixed(0) + "%" : p >= 0.05 ? p.toFixed(1) + "%" : "0%";
  const shareOf = (fn) => histF.filter(fn).length / histF.length * 100;
  let randF = null; /* 무작위 조합 2만 개의 모양 (조건 비율 비교용, 처음 한 번만 계산) */
  const getRandF = () => { if (randF) return randF; const R = E.rng(20261204); randF = []; for (let i = 0; i < 20000; i++) { const s = new Set(); while (s.size < 6) s.add(1 + Math.floor(R() * 45)); randF.push(featOf([...s].sort((a, b) => a - b))); } return randF; };
  const DF = E.buildFilter(draws, 0.97);
  const DEF = { odd: [2, 3, 4], low: [2, 3, 4], ac: [7, 8, 9, 10], sumMin: DF.sumMin, sumMax: DF.sumMax };
  const range = (a, b) => Array.from({ length: b - a + 1 }, (_, i) => a + i);
  const SLDEF = { lineMax: DF.lineMax, chainMax: 6, rowsMin: 1, colsMin: 1 };
  const G = { odd: DEF.odd.slice(), low: DEF.low.slice(), ac: DEF.ac.slice(), dec: [null, null, null, null, null], slip: Object.assign({}, SLDEF), run: "def" };
  /* ⑧ 연번 보기: runs = 가장 긴 연번 길이(1=연번 없음), pairs = 이어진 쌍 개수, blocks = 엔진이 후보에 미리 넣는 연번 */
  const RUNOPT = [
    { k: "def", t: "기본 · 2연번까지 (연번 없음 또는 2연번)", runs: [1, 2] },
    { k: "any", t: "상관없음 (3연번 이상도 허용)", runs: [1, 2, 3, 4, 5, 6] },
    { k: "none", t: "연번 없음", runs: [1] },
    { k: "has", t: "연번 꼭 넣기 (2연번 이상 아무거나)", runs: [2, 3, 4, 5, 6] },
    { k: "p1", t: "2연번 1쌍만 (예: 7 8)", runs: [2], pairs: [1] },
    { k: "p2", t: "2연번 2쌍 (예: 7 8 · 20 21)", runs: [2], pairs: [2], blocks: [2, 2] },
    { k: "r3", t: "3연번 (예: 7 8 9)", runs: [3], blocks: [3] },
    { k: "r4", t: "4연번 이상 (예: 7 8 9 10)", runs: [4, 5, 6], blocks: [4] },
  ];
  const runOpt = () => RUNOPT.find(o => o.k === G.run) || RUNOPT[0];
  const runOk = (o, h) => o.runs.includes(h.run) && (!o.pairs || o.pairs.includes(h.pairs));
  const slipOk = (s, g) => s.line <= g.lineMax && s.chain <= g.chainMax && s.rows >= g.rowsMin && s.cols >= g.colsMin;
  const decSet = () => G.dec.some(v => v != null);
  let gFix = [], gEx = [], lastGen = [];
  const sameArr = (a, b) => a.length === b.length && a.every((x, i) => x === b[i]);
  /* 보기 목록 */
  const ratioOpts = (A, B) => {
    const r = (v) => `${v}:${6 - v}`;
    return [{ t: `기본 · ${r(2)} ~ ${r(4)}`, v: [2, 3, 4] }, { t: "상관없음 (전부)", v: range(0, 6) },
      { t: `${r(3)} ~ ${r(4)}`, v: [3, 4] }, { t: `${r(2)} ~ ${r(3)}`, v: [2, 3] }, { t: `${r(1)} ~ ${r(5)}`, v: [1, 2, 3, 4, 5] }]
      .concat(range(0, 6).map(v => ({ t: `${r(v)}만 (${A} ${v} · ${B} ${6 - v})`, v: [v] })));
  };
  const OPTS = {
    odd: ratioOpts("홀", "짝"), low: ratioOpts("저", "고"),
    ac: [{ t: "기본 · 7 이상", v: range(7, 10) }, { t: "상관없음 (0~10)", v: range(0, 10) }, { t: "6 이상", v: range(6, 10) }, { t: "8 이상", v: range(8, 10) }, { t: "9 이상", v: [9, 10] },
      { t: "7 ~ 8", v: [7, 8] }, { t: "8 ~ 9", v: [8, 9] }, { t: "9 ~ 10", v: [9, 10] }, { t: "6 이하", v: range(0, 6) }].concat(range(5, 10).map(v => ({ t: `${v}만`, v: [v] }))),
    sum: [{ t: `기본 · ${DEF.sumMin} ~ ${DEF.sumMax}`, v: [DEF.sumMin, DEF.sumMax] }, { t: "상관없음 (21 ~ 255)", v: [21, 255] }, { t: "100 ~ 150", v: [100, 150] }, { t: "150 ~ 200", v: [150, 200] },
      { t: "80 이하", v: [21, 80] }, { t: "81 ~ 100", v: [81, 100] }, { t: "101 ~ 120", v: [101, 120] }, { t: "121 ~ 140", v: [121, 140] }, { t: "141 ~ 160", v: [141, 160] },
      { t: "161 ~ 180", v: [161, 180] }, { t: "181 ~ 200", v: [181, 200] }, { t: "201 이상", v: [201, 255] }, { t: "직접 입력…", v: null }],
  };
  const SEL = { odd: "gOddSel", low: "gLowSel", ac: "gAcSel", sum: "gSumSel" };
  const optPct = (k, v) => !v ? "" : k === "sum" ? shareOf(h => h.sum >= v[0] && h.sum <= v[1]) : shareOf(h => v.includes(h[k]));
  const fillSel = (k) => { $("#" + SEL[k]).innerHTML = OPTS[k].map((o, i) => `<option value="${i}">${o.t}${o.v ? ` (${fmtP(optPct(k, o.v))})` : ""}</option>`).join(""); };
  /* 저장된 값이 보기에 없으면(예전 버전에서 여러 개 고른 경우) 보기를 하나 더 만들어 둠 */
  const pickSel = (k, v) => {
    let i = OPTS[k].findIndex(o => o.v && sameArr(o.v, v));
    if (i < 0 && k !== "sum") { OPTS[k].push({ t: "이전에 고른 값 · " + v.map(x => k === "ac" ? x : `${x}:${6 - x}`).join(", "), v: v.slice() }); fillSel(k); i = OPTS[k].length - 1; }
    $("#" + SEL[k]).value = String(i);
  };
  ["odd", "low", "ac", "sum"].forEach(fillSel);
  ["odd", "low", "ac"].forEach(k => $("#" + SEL[k]).onchange = () => { G[k] = OPTS[k][+$("#" + SEL[k]).value].v.slice(); checkCond(); });
  const setSum = (a, b) => { $("#gSumMin").value = a; $("#gSumMax").value = b; };
  const readSum = () => { const cl = (v, d) => { v = Math.round(+v); return Number.isFinite(v) && v > 0 ? Math.max(21, Math.min(255, v)) : d; }; let a = cl($("#gSumMin").value, 21), b = cl($("#gSumMax").value, 255); if (a > b) [a, b] = [b, a]; return [a, b]; };
  const syncSumSel = () => { const [a, b] = readSum(), i = OPTS.sum.findIndex(o => o.v && o.v[0] === a && o.v[1] === b), custom = $("#gSumSel").value === String(OPTS.sum.length - 1); if (!custom) $("#gSumSel").value = String(i < 0 ? OPTS.sum.length - 1 : i); $("#gSumCustom").hidden = $("#gSumSel").value !== String(OPTS.sum.length - 1); };
  $("#gSumSel").onchange = () => { const o = OPTS.sum[+$("#gSumSel").value]; if (o.v) setSum(o.v[0], o.v[1]); $("#gSumCustom").hidden = !!o.v; if (!o.v) $("#gSumMin").focus(); checkCond(); };
  ["gSumMin", "gSumMax"].forEach(id => { $("#" + id).addEventListener("input", () => checkCond()); $("#" + id).addEventListener("change", () => { const [a, b] = readSum(); setSum(a, b); checkCond(); }); });
  /* ⑥ 번호대별 개수: 1~9 · 10~19 · 20~29 · 30~39 · 40~45 */
  const DECN = E.DEC.map(([a, b]) => `${a}~${b}`), DECCAP = E.DEC.map(([a, b]) => Math.min(6, b - a + 1));
  $("#gDecGrid").innerHTML = E.DEC.map(([a, b], i) => `<label>${DECN[i]}<select id="gDec${i}" data-i="${i}"><option value="">상관없음</option>` +
    range(0, DECCAP[i]).map(v => `<option value="${v}">${v}개 (${fmtP(shareOf(h => h.dec[i] === v))})</option>`).join("") + `</select></label>`).join("");
  const DECPAT = (() => { const m = {}; histF.forEach(h => { const k = h.dec.join("-"); m[k] = (m[k] || 0) + 1; }); return Object.entries(m).sort((a, b) => b[1] - a[1]).slice(0, 15); })();
  $("#gDecPat").innerHTML = `<option value="">— 아래에서 하나씩 고르기 —</option><option value="clear">전부 상관없음으로</option>` +
    DECPAT.map(([k, c]) => `<option value="${k}">${k.split("-").join(" · ")} (1등 ${c}회 · ${fmtP(c / histF.length * 100)})</option>`).join("");
  const syncDec = () => {
    G.dec.forEach((v, i) => { const s = $("#gDec" + i); s.value = v == null ? "" : String(v); s.classList.toggle("set", v != null); });
    const k = G.dec.join("-"); $("#gDecPat").value = G.dec.every(v => v != null) && DECPAT.some(p => p[0] === k) ? k : "";
    const n = G.dec.reduce((a, v) => a + (v || 0), 0), free = G.dec.filter(v => v == null).length;
    $("#gDecInfo").textContent = !decSet() ? "· 지정 안 함" : `· 정한 개수 ${n}/6` + (free ? ` · 나머지 ${Math.max(0, 6 - n)}개는 상관없음 번호대에서` : "");
  };
  $("#gDecGrid").addEventListener("change", (e) => { const s = e.target.closest("select"); if (!s) return; G.dec[+s.dataset.i] = s.value === "" ? null : +s.value; syncDec(); checkCond(); });
  $("#gDecPat").onchange = () => { const v = $("#gDecPat").value; if (v === "clear") G.dec = [null, null, null, null, null]; else if (v) G.dec = v.split("-").map(Number); syncDec(); checkCond(); };
  /* ⑦ 로또 용지 모양 */
  const SLOPT = {
    lineMax: { id: "gSlLine", t: (s, v) => s.line <= v, o: [{ t: "기본 · 3개까지", v: 3 }, { t: "상관없음", v: 6 }, { t: "2개까지만", v: 2 }, { t: "4개까지", v: 4 }] },
    chainMax: { id: "gSlChain", t: (s, v) => s.chain <= v, o: [{ t: "상관없음 (기본)", v: 6 }, { t: "하나도 안 붙게", v: 1 }, { t: "2개까지", v: 2 }, { t: "3개까지", v: 3 }] },
    rowsMin: { id: "gSlRows", t: (s, v) => s.rows >= v, o: [{ t: "상관없음 (기본)", v: 1 }, { t: "3줄 이상", v: 3 }, { t: "4줄 이상", v: 4 }, { t: "5줄 이상", v: 5 }, { t: "6줄 (모두 다른 줄)", v: 6 }] },
    colsMin: { id: "gSlCols", t: (s, v) => s.cols >= v, o: [{ t: "상관없음 (기본)", v: 1 }, { t: "3칸 이상", v: 3 }, { t: "4칸 이상", v: 4 }, { t: "5칸 이상", v: 5 }, { t: "6칸 (모두 다른 칸)", v: 6 }] },
  };
  Object.entries(SLOPT).forEach(([k, d]) => {
    $("#" + d.id).innerHTML = d.o.map(o => `<option value="${o.v}">${o.t} (${fmtP(shareOf(h => d.t(h.sl, o.v)))})</option>`).join("");
    $("#" + d.id).onchange = () => { G.slip[k] = +$("#" + d.id).value; syncSlip(); checkCond(); };
  });
  const slipSet = () => Object.keys(SLDEF).some(k => G.slip[k] !== SLDEF[k]);
  const syncSlip = () => {
    Object.entries(SLOPT).forEach(([k, d]) => { const s = $("#" + d.id); s.value = String(G.slip[k]); if (s.value !== String(G.slip[k])) { G.slip[k] = SLDEF[k]; s.value = String(SLDEF[k]); } s.classList.toggle("set", G.slip[k] !== SLDEF[k]); });
    $("#gSlipInfo").textContent = slipSet() ? "· 기본에서 바꿈" : "· 기본";
  };
  /* 전체 8,145,060개 조합을 모두 센 값: [가장 긴 연번, 이어진 쌍 수, 조합 수] */
  const RUNALL = [[1, 0, 3838380], [2, 1, 3290040], [2, 2, 548340], [2, 3, 9880], [3, 2, 365560], [3, 3, 59280], [3, 4, 780], [4, 3, 29640], [4, 4, 1560], [5, 4, 1560], [6, 5, 40]];
  const fillRun = () => { $("#gRunSel").innerHTML = RUNOPT.map(o => `<option value="${o.k}">${o.t} · 1등 ${fmtP(shareOf(h => runOk(o, h)))} (무작위 ${fmtP(RUNALL.filter(([r, p]) => runOk(o, { run: r, pairs: p })).reduce((x, y) => x + y[2], 0) / 8145060 * 100)})</option>`).join(""); };
  const syncRun = () => { if (!RUNOPT.some(o => o.k === G.run)) G.run = "def"; $("#gRunSel").value = G.run; $("#gRunSel").classList.toggle("set", G.run !== "def"); $("#gRunInfo").textContent = G.run === "def" ? "· 기본" : "· " + runOpt().t.split(" (")[0]; };
  $("#gRunSel").onchange = () => { G.run = $("#gRunSel").value; syncRun(); checkCond(); };
  /* 지난 1등 번호를 용지에 찍어 본 결과 (무작위 비율은 전체 8,145,060개 조합을 모두 세어 둔 값) */
  (() => {
    const MATH = { line: { 2: 44.43, 3: 51.11, 4: 4.33, 5: 0.12 }, chain: { 1: 6.99, 2: 79.31, 3: 12.97, 4: 0.71, 5: 0.02 },
      rows: { 2: 0.57, 3: 12.77, 4: 45.69, 5: 35.82, 6: 5.16 }, cols: { 2: 0.43, 3: 11.13, 4: 44.33, 5: 38.13, 6: 5.98 } };
    const cnt = range(1, 45).map(n => draws.filter(d => d.nums.includes(n)).length), mx = Math.max(...cnt), mn = Math.min(...cnt);
    const heat = cnt.map((c, i) => { const a = (c - mn) / (mx - mn || 1); return `<span style="background:rgba(224,83,58,${(0.08 + a * 0.62).toFixed(2)})">${i + 1}<small>${c}회</small></span>`; }).join("");
    const tbl = (k, name, unit) => `<tr><th style="text-align:left">${name}</th>${Object.keys(MATH[k]).map(v => `<td>${v}${unit}<br><b>${fmtP(shareOf(h => h.sl[k] === +v))}</b><br><span class="muted">${fmtP(MATH[k][v])}</span></td>`).join("")}</tr>`;
    const l3 = shareOf(h => h.sl.line >= 3), c3 = shareOf(h => h.sl.chain >= 3);
    $("#slipStats").innerHTML = `<p class="muted" style="margin:8px 0 0">지난 1등 ${draws.length.toLocaleString()}회의 번호를 용지 칸에 찍고 몇 번 나왔는지 표시했어요(진할수록 많이 나옴). 가장 많이 나온 칸 ${mx}회, 가장 적게 나온 칸 ${mn}회예요.</p>
      <div class="slipmap">${heat}</div>
      <div class="scroll"><table class="sliptbl"><tbody>${tbl("line", "한 줄 최대", "개")}${tbl("chain", "붙은 일자", "개")}${tbl("rows", "가로줄 수", "줄")}${tbl("cols", "세로칸 수", "칸")}</tbody></table></div>
      <div class="muted" style="font-size:12px">칸마다 위는 값, 굵은 글씨는 1등 비율, 아래 회색은 아무렇게나 고른 조합(모든 조합을 센 값)의 비율이에요.</div>
      <ul class="tight" style="margin-top:8px">
        <li><b>일자로 모이는 건 흔한 모양이에요.</b> 1등 번호의 ${fmtP(l3)}는 한 직선(가로·세로·대각선)에 3개 이상이 놓였고, ${fmtP(c3)}는 3개 이상이 서로 붙어서 일자로 이어졌어요.</li>
        <li><b>1등 모양은 무작위와 같아요.</b> 네 가지 모양 모두 1등 비율과 무작위 비율이 거의 같고(통계 검정에서 차이 없음), 과거 1~626회에 조금 많았던 모양이 627회 이후에 더 많이 나오지도 않았어요. 그래서 용지 모양으로 1등을 맞힐 수는 없어요.</li>
        <li><b>한 직선에 4개 이상은 남들이 많이 사는 모양이에요.</b> 그런 1등 조합은 공식 3·4등 당첨자가 판매량 대비 약 9% 많았고, 1등 당첨자도 약 14% 많았어요. 당첨되면 나눠 가질 사람이 많다는 뜻이라 추천 번호와 기본값에서는 빼요.</li>
      </ul>`;
  })();
  /* ① 고정수·제외수: 숫자 입력 → 추가 */
  const syncNums = () => {
    const chip = (n, kind) => `<button class="nchip ${kind}" data-rm="${kind}" data-n="${n}" aria-label="${n}번 빼기">${ball(n, true)}<span aria-hidden="true">✕</span></button>`;
    $("#gFixList").innerHTML = gFix.map(n => chip(n, "fix")).join("") || `<span class="muted">없음</span>`;
    $("#gExList").innerHTML = gEx.map(n => chip(n, "ex")).join("") || `<span class="muted">없음</span>`;
    $("#gPadInfo").textContent = `고정 ${gFix.length}/5 · 제외 ${gEx.length}개`;
  };
  const addNums = (kind) => {
    const inp = $(kind === "fix" ? "#gFixIn" : "#gExIn"), raw = inp.value.trim(); if (!raw) return;
    const nums = raw.split(/[^0-9]+/).filter(Boolean).map(Number), msg = [];
    nums.forEach(n => {
      if (!(n >= 1 && n <= 45)) { msg.push(`${n}은(는) 1~45 밖이에요`); return; }
      if (kind === "fix") {
        if (gFix.includes(n)) { msg.push(`${n}번은 이미 넣었어요`); return; }
        if (gFix.length >= 5) { msg.push("고정수는 5개까지예요"); return; }
        if (gEx.includes(n)) { gEx = gEx.filter(x => x !== n); msg.push(`${n}번을 제외수에서 빼고 고정수로 옮겼어요`); }
        gFix.push(n);
      } else {
        if (gEx.includes(n)) { msg.push(`${n}번은 이미 넣었어요`); return; }
        if (gEx.length >= 30) { msg.push("제외수는 30개까지예요"); return; }
        if (gFix.includes(n)) { gFix = gFix.filter(x => x !== n); msg.push(`${n}번을 고정수에서 빼고 제외수로 옮겼어요`); }
        gEx.push(n);
      }
    });
    gFix.sort((a, b) => a - b); gEx.sort((a, b) => a - b); inp.value = "";
    if (msg.length) toast([...new Set(msg)].join(" · "));
    syncNums(); checkCond();
  };
  [["fix", "#gFixIn", "#gFixAdd"], ["ex", "#gExIn", "#gExAdd"]].forEach(([k, i, b]) => {
    $(b).onclick = () => { addNums(k); $(i).focus(); };
    $(i).addEventListener("keydown", (e) => { if (e.key === "Enter") { e.preventDefault(); addNums(k); } });
    $(i).addEventListener("blur", () => addNums(k)); /* 아이폰 숫자 키패드의 '완료'로 닫아도 들어가게 */
  });
  document.addEventListener("click", (e) => { const b = e.target.closest("[data-rm]"); if (!b) return; const n = +b.dataset.n; if (b.dataset.rm === "fix") gFix = gFix.filter(x => x !== n); else gEx = gEx.filter(x => x !== n); syncNums(); checkCond(); });
  $("#gFixClr").onclick = () => { gFix = []; syncNums(); checkCond(); };
  $("#gExClr").onclick = () => { gEx = []; syncNums(); checkCond(); };
  $("#gBase").onchange = () => checkCond();
  /* 조건 점검: 불가능한 조합 경고 + 과거 1등/무작위 조합 중 비율 */
  const condState = () => {
    const [sMin, sMax] = readSum(), warn = [];
    const free = range(1, 45).filter(n => !gFix.includes(n) && !gEx.includes(n)), k = 6 - gFix.length;
    const fitRatio = (isA, sel, nameA, nameB) => {
      const fa = gFix.filter(isA).length, fb = gFix.length - fa, aa = free.filter(isA).length, ab = free.length - aa;
      if (!sel.some(v => v >= fa && 6 - v >= fb && v - fa <= aa && 6 - v - fb <= ab)) warn.push(`고정수·제외수 때문에 고른 ${nameA}:${nameB} 비율(${sel.map(v => v + ":" + (6 - v)).join(", ")})을 만들 수 없어요. (고정수 중 ${nameA} ${fa}개·${nameB} ${fb}개)`);
    };
    fitRatio(n => n % 2 === 1, G.odd, "홀", "짝");
    fitRatio(n => n <= E.LOW_MAX, G.low, "저", "고");
    /* ⑦ 고정수만으로 이미 용지 모양 조건을 넘는지 */
    if (gFix.length >= 2) { const fs = E.slipFeat(gFix);
      if (fs.line > G.slip.lineMax) warn.push(`고정수(${gFix.join(", ")})가 용지에서 이미 한 줄에 ${fs.line}개 놓여요. ⑦ '한 줄 최대'를 ${fs.line}개 이상으로 바꾸거나 고정수를 바꿔 주세요.`);
      if (fs.chain > G.slip.chainMax) warn.push(`고정수(${gFix.join(", ")})가 용지에서 이미 ${fs.chain}개 붙어 있어요. ⑦ '붙어서 일자'를 바꾸거나 고정수를 바꿔 주세요.`); }
    /* ⑧ 고정수만으로 이미 연번 조건을 넘는지 */
    if (G.run !== "def" && gFix.length >= 2) { const ro = runOpt(), fr = E.maxRun(gFix), fp = E.runPairs(gFix);
      if (fr > Math.max(...ro.runs)) warn.push(`고정수(${gFix.join(", ")})에 이미 ${fr}연번이 있어요. ⑧ 연번을 바꾸거나 고정수를 바꿔 주세요.`);
      else if (ro.pairs && fp > Math.max(...ro.pairs)) warn.push(`고정수(${gFix.join(", ")})에 이미 연번이 ${fp}쌍 있어요. ⑧ 연번을 바꾸거나 고정수를 바꿔 주세요.`); }
    /* ⑥ 번호대 개수 점검 */
    let decOk = true;
    if (decSet()) {
      const n = G.dec.reduce((a, v) => a + (v || 0), 0), open = G.dec.map((v, i) => v == null ? i : -1).filter(i => i >= 0), rest = 6 - n;
      const inB = (x, i) => Math.floor(x / 10) === i;
      if (n > 6) { warn.push(`⑥ 번호대 개수를 더하면 ${n}개예요. 6개 이하가 되게 줄여 주세요.`); decOk = false; }
      else if (!open.length && n < 6) { warn.push(`⑥ 다섯 번호대를 모두 정했는데 합이 ${n}개예요. 합이 6개가 되게 맞춰 주세요.`); decOk = false; }
      G.dec.forEach((v, i) => {
        if (v == null) return;
        const fx = gFix.filter(x => inB(x, i)).length, av = fx + free.filter(x => inB(x, i)).length;
        if (fx > v) { warn.push(`고정수 중 ${DECN[i]} 번호가 ${fx}개인데, ⑥에서 ${DECN[i]}를 ${v}개로 정했어요.`); decOk = false; }
        else if (av < v) { warn.push(`제외수 때문에 ${DECN[i]}에서 ${v}개를 뽑을 수 없어요. (남은 번호 ${av}개)`); decOk = false; }
      });
      if (decOk && n <= 6) {
        const fxO = gFix.filter(x => open.some(i => inB(x, i))).length, avO = fxO + free.filter(x => open.some(i => inB(x, i))).length;
        if (fxO > rest) { warn.push(`'상관없음' 번호대에 남는 자리는 ${rest}개인데, 고정수가 그 번호대에 ${fxO}개 있어요.`); decOk = false; }
        else if (avO < rest) { warn.push(`'상관없음' 번호대(${open.map(i => DECN[i]).join(", ")})에서 ${rest}개를 채워야 하는데 쓸 수 있는 번호가 ${avO}개뿐이에요.`); decOk = false; }
      }
    }
    if (decOk && decSet() && !warn.length) {
      /* ⑥ 번호대 + 홀짝 + 저고를 동시에 맞출 수 있는지 (번호 45개를 차례로 넣고 빼며 가능한 상태만 남김) */
      let S = new Set(["0,0,0,0,0,0,0"]);
      for (let x = 1; x <= 45; x++) {
        if (gEx.includes(x)) continue;
        const z = Math.floor(x / 10), o = x % 2, l = x <= E.LOW_MAX ? 1 : 0, nx = new Set();
        S.forEach(s => { const a = s.split(",").map(Number); if (!gFix.includes(x)) nx.add(s); a[z]++; a[5] += o; a[6] += l;
          if (a[z] <= (G.dec[z] == null ? 6 : G.dec[z]) && a[0] + a[1] + a[2] + a[3] + a[4] <= 6) nx.add(a.join(",")); });
        S = nx;
      }
      const okS = [...S].some(s => { const a = s.split(",").map(Number); return a[0] + a[1] + a[2] + a[3] + a[4] === 6 && G.dec.every((v, i) => v == null || a[i] === v) && G.odd.includes(a[5]) && G.low.includes(a[6]); });
      if (!okS) { warn.push(`고른 홀:짝·저:고 비율과 ⑥ 번호대 개수를 동시에 맞추는 조합이 없어요. (예: 30~45만 고르면 저(1~22) 번호가 0개예요) ②·③ 또는 ⑥을 바꿔 주세요.`); decOk = false; }
    }
    if (free.length < k) warn.push("제외수가 너무 많아서 6개를 채울 수 없어요.");
    else if (decOk) {
      /* 만들 수 있는 합계의 최소·최대 (⑥을 정했으면 번호대 개수를 지킨 채로) */
      const ext = (asc) => {
        const ord = (a) => a.slice().sort((x, y) => asc ? x - y : y - x); let s = sumOf(gFix);
        if (!decSet()) return s + sumOf(ord(free).slice(0, k));
        let pool = [];
        G.dec.forEach((v, i) => { const f = ord(free.filter(x => Math.floor(x / 10) === i)); if (v == null) pool = pool.concat(f); else s += sumOf(f.slice(0, v - gFix.filter(x => Math.floor(x / 10) === i).length)); });
        const used = G.dec.reduce((a, v, i) => a + (v == null ? gFix.filter(x => Math.floor(x / 10) === i).length : v), 0);
        return s + sumOf(ord(pool).slice(0, 6 - used));
      };
      const lo = ext(true), hi = ext(false);
      if (sMax < lo || sMin > hi) warn.push(`고정수·제외수${decSet() ? "·⑥ 번호대" : ""}로 만들 수 있는 합계는 ${lo}~${hi}라서, 고른 합계 ${sMin}~${sMax}와 겹치지 않아요.`);
    }
    const okF = (h) => G.odd.includes(h.odd) && G.low.includes(h.low) && G.ac.includes(h.ac) && h.sum >= sMin && h.sum <= sMax && G.dec.every((v, i) => v == null || h.dec[i] === v) && slipOk(h.sl, G.slip) && (G.run === "def" || runOk(runOpt(), h));
    return { sMin, sMax, warn, hit: histF.filter(okF).length, rnd: getRandF().filter(okF).length / getRandF().length * 100 };
  };
  const checkCond = () => {
    const st = condState();
    $("#gSumInfo").textContent = `과거 1등 중 ${fmtP(shareOf(h => h.sum >= st.sMin && h.sum <= st.sMax))}`;
    $("#gCheck").innerHTML = (st.warn.length ? `<div class="note warn">${st.warn.map(esc).join("<br>")}</div>` : "") +
      `<div class="note">②~⑧ 조건을 모두 만족한 과거 1등: <b>${st.hit.toLocaleString()}회</b> / ${histF.length.toLocaleString()}회 (${fmtP(st.hit / histF.length * 100)}).<br>아무렇게나 고른 조합 중에서도 약 <b>${fmtP(st.rnd)}</b>가 이 조건에 맞아요. 두 비율이 비슷하면 조건은 범위만 좁힐 뿐, 당첨 확률을 바꾸지 않는다는 뜻이에요.</div>`;
    return st;
  };
  const buildCond = (st) => { /* 기본값 그대로인 항목은 보내지 않음 → 기본 추천과 같은 방식 유지 */
    const base = $("#gBase").checked, c = { base };
    if (!base || !sameArr(G.odd, DEF.odd)) c.odd = G.odd.slice();
    if (!base || !sameArr(G.low, DEF.low)) c.low = G.low.slice();
    if (!base || !sameArr(G.ac, DEF.ac)) c.ac = G.ac.slice();
    if (!base || st.sMin !== DEF.sumMin || st.sMax !== DEF.sumMax) { c.sumMin = st.sMin; c.sumMax = st.sMax; }
    if (decSet()) c.dec = G.dec.slice();
    if (!base || slipSet()) c.slip = Object.assign({}, G.slip);
    if (G.run !== "def") { const ro = runOpt(); c.run = { runs: ro.runs.slice(), pairs: ro.pairs ? ro.pairs.slice() : null, blocks: ro.blocks ? ro.blocks.slice() : null }; }
    return c;
  };
  let genBusy = false;
  async function runGen() {
    if (genBusy) return;
    addNums("fix"); addNums("ex");
    const st = checkCond();
    if (st.warn.length) { toast("조건을 확인해 주세요"); FX.sound("error"); $("#gCheck").scrollIntoView({ behavior: "smooth", block: "center" }); return; }
    const games = Math.max(1, Math.min(50, +$("#gGames").value || 10)); $("#gGames").value = games;
    const opts = { mode: $("#gMode").value, games, candidates: 60000, seed: 1 + Math.floor(Math.random() * 1e9), weights: PRESETS[$("#gPreset").value], wPop: +$("#gPop").value, fixed: gFix.slice(), exclude: gEx.slice(), cond: buildCond(st) };
    genBusy = true; $("#gRun").disabled = true;
    $("#genCard").hidden = false; $("#genTitle").textContent = "뽑은 조합";
    $("#genOut").innerHTML = `<div id="genMachine" class="genMachine"></div><div class="muted" id="genMsg" style="text-align:center">번호를 섞는 중…</div>`;
    $("#genCard").scrollIntoView({ behavior: "smooth", block: "start" });
    const sleep = (ms) => new Promise(r => setTimeout(r, ms));
    const mc = FX.A("machine", $("#genMachine"), {});
    await sleep(mc ? 900 : 40);
    const t = performance.now();
    let g = E.generate(draws, opts), more = false;
    if (g.picks.length < games) { more = true; g = E.generate(draws, Object.assign({}, opts, { candidates: 200000, maxOverlap: 4, maxUse: games })); }
    lastGen = g.picks;
    const ms = Math.round(performance.now() - t);
    if (mc) {
      try { if (g.picks.length && mc.drawOut) { $("#genMsg").textContent = "1번 게임 추첨!"; await mc.drawOut(g.picks[0].nums, { interval: 420 }); await sleep(300); } } catch (e) {}
      try { mc.stop(); } catch (e) {}
    }
    $("#genTitle").textContent = `뽑은 조합 ${g.picks.length}게임 · ${last.drw + 1}회용`;
    $("#genOut").innerHTML = !g.picks.length ? `<div class="note warn"><b>모든 조건을 함께 만족하는 조합을 찾지 못했어요.</b><br>②~⑧ 중 하나를 '상관없음'(기본)으로 바꾸거나 범위를 넓혀 보세요. 고정수·제외수를 줄여도 돼요.</div>` :
      renderGames(g.picks) + `<div class="muted" style="margin-top:6px">조건 통과 후보 ${g.poolSize.toLocaleString()}개 중에서 골랐어요 · 계산 ${(ms / 1000).toFixed(1)}초` +
      (more ? `<br>조건이 좁아서 후보를 더 많이 만들고, 게임끼리 겹치는 번호 제한도 풀어서 다시 뽑았어요.` : "") +
      (g.picks.length && g.picks.length < games ? `<br><b>조건에 맞는 조합이 부족해서 ${g.picks.length}게임만 나왔어요.</b> 조건을 조금 넓혀 보세요.` : "") + `</div>`;
    if (g.picks.length) { FX.A("revealBalls", $("#genOut")); FX.sound("reveal"); } else FX.sound("error");
    $("#gSaveAll").disabled = $("#gCopy").disabled = !g.picks.length;
    genBusy = false; $("#gRun").disabled = false;
  }
  $("#gRun").onclick = runGen;
  $("#gSaveAll").onclick = () => { if (lastGen.length) addRecord({ kind: "생성", drw: last.drw + 1, games: lastGen.map(p => p.nums) }); };
  $("#gCopy").onclick = () => copyText(`${last.drw + 1}회 직접 뽑은 조합\n` + lastGen.map((p, i) => `${i + 1}. ${p.nums.map(n => String(n).padStart(2, "0")).join(" ")}`).join("\n"));
  const syncSels = () => { ["odd", "low", "ac"].forEach(k => pickSel(k, G[k])); $("#gSumSel").value = "-1"; syncSumSel(); syncDec(); syncSlip(); syncRun(); };
  const resetGen = () => { gFix = []; gEx = []; $("#gFixIn").value = $("#gExIn").value = ""; G.odd = DEF.odd.slice(); G.low = DEF.low.slice(); G.ac = DEF.ac.slice(); G.dec = [null, null, null, null, null]; G.slip = Object.assign({}, SLDEF); G.run = "def"; setSum(DEF.sumMin, DEF.sumMax); $("#gBase").checked = true; syncNums(); syncSels(); checkCond(); };
  $("#gReset").onclick = () => { resetGen(); toast("조건을 기본값으로 되돌렸어요"); };
  $("#gGames").innerHTML = Array.from({ length: 50 }, (_, i) => `<option value="${i + 1}"${i === 9 ? " selected" : ""}>${i + 1}게임</option>`).join("");
  const GKEYS = ["gMode", "gGames", "gPreset", "gPop"];
  const savedG = store.get("gen", null);
  setSum(DEF.sumMin, DEF.sumMax);
  if (savedG) {
    GKEYS.forEach(k => { if (savedG[k] != null && !(k === "gMode" && !savedG.v3)) $("#" + k).value = savedG[k]; }); /* v3 가 나오기 전에 저장한 분석 방식은 v3 로 */
    gFix = [...new Set(parseList(savedG.gFixed))].slice(0, 5).sort((a, b) => a - b);
    gEx = [...new Set(parseList(savedG.gEx))].filter(x => !gFix.includes(x)).slice(0, 30).sort((a, b) => a - b);
    ["odd", "low", "ac"].forEach(k => { if (Array.isArray(savedG[k])) { const v = [...new Set(savedG[k].map(Number).filter(v => v >= 0 && v <= (k === "ac" ? 10 : 6)))].sort((a, b) => a - b); if (v.length) G[k] = v; } });
    if (savedG.sumMin && savedG.sumMax) setSum(savedG.sumMin, savedG.sumMax);
    if (savedG.base === false) $("#gBase").checked = false;
    if (Array.isArray(savedG.dec) && savedG.dec.length === 5) G.dec = savedG.dec.map((v, i) => v == null || v === "" || !(+v >= 0 && +v <= DECCAP[i]) ? null : Math.round(+v));
    if (typeof savedG.run === "string") G.run = savedG.run;
    if (savedG.slip && typeof savedG.slip === "object") Object.keys(SLDEF).forEach(k => { const v = +savedG.slip[k]; if (Number.isFinite(v)) G.slip[k] = v; });
  }
  if (!$("#gGames").value) $("#gGames").value = "10";
  fillRun(); syncNums(); syncSels();
  document.addEventListener("tabshown", (e) => { if (e.detail === "gen") checkCond(); });
  if (location.hash === "#gen") checkCond();
  $("#gSave").onclick = () => { addNums("fix"); addNums("ex"); const o = {}; GKEYS.forEach(k => o[k] = $("#" + k).value); const [a, b] = readSum(); Object.assign(o, { v3: 1, gFixed: gFix.join(","), gEx: gEx.join(","), odd: G.odd, low: G.low, ac: G.ac, sumMin: a, sumMax: b, base: $("#gBase").checked, dec: G.dec.slice(), slip: Object.assign({}, G.slip), run: G.run }); toast(store.set("gen", o) ? "이 기기에 기본값으로 저장했어요" : "이 브라우저는 저장을 막고 있어요"); };
  document.addEventListener("click", (e) => { const b = e.target.closest("[data-go]"); if (b) goTab(b.dataset.go); });

  /* 저장함 · 당첨 확인 */
  const rankOf = (nums, d) => { const m = nums.filter(x => d.nums.includes(x)).length, b = nums.includes(d.bonus); return m === 6 ? 1 : m === 5 && b ? 2 : m === 5 ? 3 : m === 4 ? 4 : m === 3 ? 5 : 0; };
  const byDrw = {}; draws.forEach(d => byDrw[d.drw] = d);
  const resultHtml = (nums, drw) => {
    const d = byDrw[drw];
    if (!d) return `<span class="rank lose">${drw}회 추첨 전</span>`;
    const r = rankOf(nums, d), m = nums.filter(x => d.nums.includes(x)).length;
    return `<span class="rank ${r ? "win" : "lose"}">${drw}회 ${r ? r + "등" : "낙첨"} · ${m}개 일치${nums.includes(d.bonus) ? " + 보너스" : ""}</span>`;
  };
  const ballsHit = (nums, drw) => { const d = byDrw[drw]; return nums.map(n => `<span class="ball sm ${ballClass(n)}${d && (d.nums.includes(n) || d.bonus === n) ? " hit" : ""}">${n}</span>`).join(""); };
  document.querySelectorAll(".offFrom").forEach(x => x.textContent = (D.verify.statCheck && D.verify.statCheck.pairFrom) || 1);
  /* 추천 성적표: data/picks_log.json 장부. 같은 회차에 여러 판이 있으면 마지막 판이 '최종'(합계는 최종판만) */
  (() => {
    const log = D.picksLog || [], rounds = [...new Set(log.map(e => e.round))].sort((a, b) => b - a);
    const gamesOf = (e) => ["v3", "v1", "v2"].flatMap(s => (e[s] || []).map(n => ({ n, src: s })));
    const matchOf = (n, d) => n.filter(x => d.nums.includes(x)).length;
    const judge = (e) => { const d = byDrw[e.round]; return d ? gamesOf(e).map(g => ({ ...g, r: rankOf(g.n, d), m: matchOf(g.n, d) })) : null; };
    const label = (js) => { const w = [1, 2, 3, 4, 5].map(k => [k, js.filter(j => j.r === k).length]).filter(x => x[1]); return w.length ? w.map(([k, c]) => `${k}등 ${c}게임`).join(" · ") : `모두 낙첨 · 최고 ${Math.max(...js.map(j => j.m))}개 일치`; };
    const row = (g, i, rd) => `<div class="game"><span class="tag" style="width:58px;color:${SRCCOL[g.src]}">${i + 1}. ${g.src}</span><div>${g.n.map(n => `<span class="ball sm ${ballClass(n)}${byDrw[rd] && (byDrw[rd].nums.includes(n) || (g.r === 2 && n === byDrw[rd].bonus)) ? " hit" : ""}">${n}</span>`).join("")}</div>${byDrw[rd] ? `<div class="chips"><span class="rank ${g.r ? "win" : "lose"}">${g.r ? g.r + "등 · " : ""}${g.m}개 일치${g.r === 2 ? " + 보너스" : ""}</span></div>` : ""}</div>`;
    const fin = rounds.map(r => log.filter(e => e.round === r).pop()), done = fin.map(judge).filter(Boolean), all = done.flat();
    const PW = (1 + 6 + 228 + 11115 + 182780) / 8145060, won = k => all.filter(j => j.r === k).length;
    const by = (s) => { const a = all.filter(j => j.src === s); return `${s} 방식 ${a.length}게임 중 ${a.filter(j => j.r).length}게임 당첨`; };
    $("#scSum").innerHTML = !all.length ? `<div class="muted">아직 추첨이 끝난 추천이 없어요.</div>` : `<div class="scroll"><table style="max-width:520px"><thead><tr><th>등수</th><th>추천 결과</th><th>무작위로 샀을 때 평균</th></tr></thead><tbody>` +
      [[1, 1], [2, 6], [3, 228], [4, 11115], [5, 182780]].map(([k, c]) => { const x = all.length * c / 8145060; return `<tr><td>${k}등</td><td>${won(k) ? `<b class="ok">${won(k)}게임</b>` : "0게임"}</td><td>${x >= 0.01 ? x.toFixed(2) + "게임" : "0.01게임 미만"}</td></tr>`; }).join("") + `</tbody></table></div>
      <p>추첨이 끝난 <b>${done.length}회 · ${all.length}게임</b> 중 <b>${all.filter(j => j.r).length}게임</b>이 당첨됐어요. ${["v3", "v1", "v2"].filter(s => all.some(j => j.src === s)).map(by).join(", ")}.</p>
      <div class="note">${all.length}게임을 무작위로 사도 평균 ${(all.length * PW).toFixed(1)}게임은 당첨돼요. 게임 수가 적을 때는 조금 많거나 적은 것이 실력인지 운인지 구분할 수 없어요.</div>`;
    $("#scList").innerHTML = rounds.map((r, i) => {
      const vs = log.filter(e => e.round === r), f = vs[vs.length - 1], d = byDrw[r], js = judge(f), win = js && js.some(j => j.r), old = vs.slice(0, -1);
      return `<details class="ticket" style="margin-top:10px" ${i === rounds.findIndex(x => byDrw[x]) ? "open" : ""}><summary style="cursor:pointer;min-height:36px"><b>${r}회</b> <span class="muted">${d ? d.date : "추첨 전"} · ${gamesOf(f).length}게임</span> <span class="rank ${win ? "win" : "lose"}" style="white-space:nowrap">${js ? label(js) : "추첨 전"}</span></summary>
        ${d ? `<div class="muted" style="margin-top:4px">당첨번호 <span style="white-space:nowrap">${d.nums.map(n => ball(n, true)).join("")}<span class="plus">+</span>${ball(d.bonus, true)}</span></div>` : ""}
        <div class="muted" style="margin:4px 0">${esc(f.at)} 기록 · ${esc(f.note)}</div>${(js || gamesOf(f)).map((g, k) => row(g, k, r)).join("")}
        ${old.length ? `<details style="margin-top:10px"><summary class="muted" style="cursor:pointer;min-height:32px">번호를 바꾸기 전의 추천 ${old.length}판 (합계에는 안 넣었어요)</summary>${old.map(e => { const o = judge(e); return `<h3>${esc(e.at)} · ${esc(e.note)}${o ? " — " + label(o) : ""}</h3>${(o || gamesOf(e)).map((g, k) => row(g, k, r)).join("")}`; }).join("")}</details>` : ""}</details>`;
    }).join("") || `<div class="muted">기록이 없어요.</div>`;
  })();
  /* 저장함 (확인 기록): 기록 1개 = 용지 1장 또는 번호 묶음. 이 기기 localStorage 에만 저장 */
  const nowStr = () => { const t = new Date(), p = (n) => String(n).padStart(2, "0"); return `${t.getFullYear()}-${p(t.getMonth() + 1)}-${p(t.getDate())} ${p(t.getHours())}:${p(t.getMinutes())}`; };
  const sigOf = (r) => r.drw + ":" + r.games.map(g => g.join(",")).join("|");
  const KIND = { QR: "QR 용지", 직접: "직접 입력", 추천: "추천 번호", 생성: "직접 생성" };
  let hist = store.get("hist", null);
  if (!hist) { /* 예전 '내 번호함' 기록 옮기기 */
    const grp = {};
    (store.get("saved", []) || []).forEach((s) => {
      if (!s || !Array.isArray(s.nums)) return;
      const src = String(s.src || ""), kind = /^QR/.test(src) ? "QR" : /^추천/.test(src) ? "추천" : src === "생성" ? "생성" : "직접";
      const key = kind === "직접" || kind === "생성" ? s.drw + kind + Math.random() : s.drw + kind + (kind === "QR" ? src.slice(0, -1) : "");
      (grp[key] ||= { id: "m" + Object.keys(grp).length, kind, drw: s.drw, games: [], at: s.at || D.builtAt, last: s.at || D.builtAt, memo: "" }).games.push(s.nums);
    });
    hist = Object.values(grp);
    store.set("hist", hist);
  }
  const saveHist = () => store.set("hist", hist);
  const addRecord = (rec, quiet) => {
    rec.games = rec.games.filter(g => g && g.length === 6);
    if (!rec.games.length) { if (!quiet) toast("번호 6개가 필요해요"); return null; }
    const ex = hist.find(r => sigOf(r) === sigOf(rec)), t = nowStr();
    if (ex) { ex.last = t; if (rec.types && !ex.types) ex.types = rec.types; saveHist(); renderBox(); if (!quiet) toast("이미 저장된 기록이에요 (확인 시각만 바꿨어요)"); return "dup"; }
    hist.push(Object.assign({ id: Date.now().toString(36) + Math.random().toString(36).slice(2, 6), at: t, last: t, memo: "" }, rec)); saveHist(); renderBox();
    if (!quiet) { toast(`${rec.drw}회 기록을 저장함에 넣었어요`); FX.sound("save"); }
    return "new";
  };
  const PRIZE45 = { 4: 50000, 5: 5000 };
  let hFilter = "all";
  const recState = (r) => { const d = byDrw[r.drw]; if (!d) return { pending: true, ranks: [] }; const ranks = r.games.map(g => rankOf(g, d)); return { pending: false, ranks, best: ranks.filter(Boolean).sort((a, b) => a - b)[0] || 0 }; };
  function renderBox() {
    let games = 0, bought = 0, pend = 0, won = { 1: 0, 2: 0, 3: 0, 4: 0, 5: 0 };
    hist.forEach(r => { const s = recState(r); games += r.games.length; if (r.kind === "QR") bought += r.games.length; if (s.pending) pend++; s.ranks.forEach(k => { if (k) won[k]++; }); });
    const wonN = Object.values(won).reduce((a, b) => a + b, 0), fixed = won[4] * PRIZE45[4] + won[5] * PRIZE45[5];
    $("#hSum").innerHTML = hist.length ? `<div class="chips"><span class="chip">기록 ${hist.length}개 · ${games}게임</span><span class="chip">추첨 전 ${pend}개</span><span class="chip" style="${wonN ? "background:#e6f4ea;color:#1f8a4c;font-weight:700" : ""}">당첨 ${wonN}게임${wonN ? " (" + [1, 2, 3, 4, 5].filter(k => won[k]).map(k => k + "등 " + won[k]).join(", ") + ")" : ""}</span>${bought ? `<span class="chip">QR 용지 구매 ${bought}게임 · ${(bought * 1000).toLocaleString()}원</span>` : ""}${fixed ? `<span class="chip">4·5등 당첨금 ${fixed.toLocaleString()}원</span>` : ""}</div>${won[1] + won[2] + won[3] ? `<div class="muted" style="margin-top:4px">1~3등 당첨금은 회차마다 달라서 합계에 넣지 않았어요.</div>` : ""}` : "";
    const F = [["all", "전체"], ["win", "당첨"], ["pending", "추첨 전"], ["QR", "QR 용지"], ["mine", "직접·추천"]];
    $("#hFilter").innerHTML = F.map(([k, l]) => `<button data-f="${k}" class="${hFilter === k ? "on" : ""}">${l}</button>`).join("");
    const q = $("#hFind").value.trim();
    const list = hist.filter(r => { const s = recState(r); return (hFilter === "all" || (hFilter === "win" && s.best) || (hFilter === "pending" && s.pending) || (hFilter === "QR" && r.kind === "QR") || (hFilter === "mine" && r.kind !== "QR")) && (!q || String(r.drw).includes(q)); })
      .sort((a, b) => b.drw - a.drw || (b.last > a.last ? 1 : -1));
    let prev = 0;
    $("#hList").innerHTML = !hist.length ? `<div class="muted">아직 기록이 없어요. 위에서 용지 QR을 찍거나, 번호를 입력하고 <b>저장함에 저장</b>을 눌러 보세요.</div>` : !list.length ? `<div class="muted">조건에 맞는 기록이 없어요.</div>` :
      list.map(r => {
        const d = byDrw[r.drw], s = recState(r), head = r.drw !== prev ? `<h3 style="margin-top:16px">${r.drw}회 <span class="muted" style="font-weight:400">${d ? d.date + " 추첨" : r.drw === last.drw + 1 ? nextDate + " 추첨 예정" : "추첨 전"}</span></h3>` : ""; prev = r.drw;
        return head + `<div class="ticket" style="margin-top:6px"><div class="pickrow" style="justify-content:space-between"><b>${KIND[r.kind] || r.kind} · ${r.games.length}게임</b>${s.pending ? `<span class="rank lose">추첨 전</span>` : `<span class="rank ${s.best ? "win" : "lose"}">${s.best ? "최고 " + s.best + "등" : "모두 낙첨"}</span>`}</div>
          <div class="muted" style="margin-top:2px">처음 저장 ${esc(r.at)}${r.last && r.last !== r.at ? " · 마지막 확인 " + esc(r.last) : ""}</div>
          ${d ? `<div class="muted" style="margin-top:2px">당첨번호 <span style="white-space:nowrap">${d.nums.map(n => ball(n, true)).join("")}<span class="plus">+</span>${ball(d.bonus, true)}</span></div>` : ""}
          ${r.games.map((g, i) => `<div class="game"><span class="tag" style="font-size:12px">${r.games.length > 1 ? (r.kind === "QR" ? "ABCDE"[i] : i + 1) : ""}${r.types && r.types[i] ? ` <span class="muted" style="font-weight:400">${esc(r.types[i])}</span>` : ""}</span><div>${ballsHit(g, r.drw)}</div>${s.pending ? "" : `<div class="chips">${resultHtml(g, r.drw)}</div>`}</div>`).join("")}
          <div class="pickrow" style="margin-top:6px"><input class="memo" data-memo="${esc(r.id)}" value="${esc(r.memo || "")}" placeholder="메모 (예: 구매한 곳)" style="flex:1 1 160px;font-size:13px;padding:5px 8px"><button class="mini" data-hdel="${esc(r.id)}">삭제</button></div></div>`;
      }).join("");
  }
  $("#hFilter").onclick = (e) => { const b = e.target.closest("button"); if (!b) return; hFilter = b.dataset.f; renderBox(); };
  $("#hFind").oninput = () => renderBox();
  $("#hList").addEventListener("change", (e) => { const m = e.target.closest("[data-memo]"); if (!m) return; const r = hist.find(x => x.id === m.dataset.memo); if (r) { r.memo = m.value.slice(0, 60); saveHist(); toast("메모를 저장했어요"); } });
  $("#hList").addEventListener("click", (e) => {
    const b = e.target.closest("[data-hdel]"); if (!b) return;
    if (!b.dataset.sure) { b.dataset.sure = 1; b.textContent = "한 번 더 누르면 삭제"; setTimeout(() => { if (b.isConnected) { delete b.dataset.sure; b.textContent = "삭제"; } }, 3000); return; }
    hist = hist.filter(r => r.id !== b.dataset.hdel); saveHist(); renderBox(); toast("기록을 지웠어요");
  });
  document.addEventListener("click", (e) => {
    const sb = e.target.closest(".saveBtn"); if (sb) addRecord({ kind: /^v\d$/.test(sb.dataset.src) && sb.closest("#fixedPicks") ? "추천" : "생성", drw: last.drw + 1, games: [sb.dataset.n.split(",").map(Number)] });
  });
  $("#mAll").onclick = () => addRecord({ kind: "추천", drw: P.round, games: P.picks.map(p => p.nums) });
  $("#mDel").onclick = () => { if ($("#mDel").dataset.sure) { hist = []; saveHist(); renderBox(); $("#mDel").textContent = "전부 삭제"; delete $("#mDel").dataset.sure; toast("모두 삭제했어요"); } else { $("#mDel").dataset.sure = 1; $("#mDel").textContent = "한 번 더 누르면 전부 삭제"; setTimeout(() => { $("#mDel").textContent = "전부 삭제"; delete $("#mDel").dataset.sure; }, 3000); } };
  $("#mCopy").onclick = () => copyText(hist.slice().sort((a, b) => b.drw - a.drw).map(r => { const s = recState(r); return `[${r.drw}회] ${KIND[r.kind] || r.kind} · 저장 ${r.at}${r.memo ? " · " + r.memo : ""} · ${s.pending ? "추첨 전" : s.best ? "최고 " + s.best + "등" : "낙첨"}\n` + r.games.map((g, i) => `  ${r.kind === "QR" ? "ABCDE"[i] : i + 1}. ${g.map(n => String(n).padStart(2, "0")).join(" ")}${s.pending ? "" : s.ranks[i] ? "  → " + s.ranks[i] + "등" : ""}`).join("\n"); }).join("\n\n") || "기록 없음");
  $("#bkCopy").onclick = () => copyText("LOTTOAPP-BACKUP:" + JSON.stringify(hist));
  /* 기록 합치기 (백업 코드·주소 이동 공용): 같은 기록은 한 번만 */
  const importHist = (arr) => {
    if (!Array.isArray(arr)) throw new Error("bad");
    let n = 0; arr.forEach(r => { if (r && Number.isInteger(r.drw) && Array.isArray(r.games) && r.games.every(g => Array.isArray(g) && g.length === 6 && g.every(x => Number.isInteger(x) && x >= 1 && x <= 45)) && !hist.some(h => sigOf(h) === sigOf(r))) { hist.push({ id: String(r.id || Date.now().toString(36) + n), kind: KIND[r.kind] ? r.kind : "직접", drw: r.drw, games: r.games, types: Array.isArray(r.types) ? r.types.map(String) : undefined, at: String(r.at || ""), last: String(r.last || r.at || ""), memo: String(r.memo || "").slice(0, 60) }); n++; } });
    saveHist(); renderBox(); return n;
  };
  /* 주소 이동용 코드: 기록 JSON → UTF-8 → base64url */
  const packHist = () => { const b = new TextEncoder().encode(JSON.stringify(hist.map(r => ({ kind: r.kind, drw: r.drw, games: r.games, types: r.types, at: r.at, last: r.last, memo: r.memo || undefined })))); let s = ""; for (let i = 0; i < b.length; i += 0x8000) s += String.fromCharCode.apply(null, b.subarray(i, i + 0x8000)); return btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, ""); };
  const unpackHist = (code) => { const s = atob(code.replace(/-/g, "+").replace(/_/g, "/")), b = new Uint8Array(s.length); for (let i = 0; i < s.length; i++) b[i] = s.charCodeAt(i); return JSON.parse(new TextDecoder().decode(b)); };
  $("#bkLoad").onclick = () => {
    try {
      const t = $("#bkText").value.trim(), m = t.match(/#import=([A-Za-z0-9_-]+)/);
      const n = importHist(m ? unpackHist(m[1]) : JSON.parse(t.replace(/^LOTTOAPP-BACKUP:/, "")));
      $("#bkText").value = ""; toast(n ? `기록 ${n}개를 불러왔어요` : "새로 들어갈 기록이 없어요"); if (n) FX.sound("save");
    } catch (e) { toast("백업 코드가 올바르지 않아요"); FX.sound("error"); }
  };
  if (IMPORT) { try { const n = importHist(unpackHist(IMPORT)); setTimeout(() => { toast(n ? `예전 주소의 기록 ${n}개를 옮겨 왔어요` : "옮겨 올 새 기록이 없어요 (이미 다 있어요)"); }, 600); } catch (e) { toast("기록을 옮기지 못했어요. 저장함 → 다른 기기로 옮기기로 해 주세요"); } }
  /* 예전 주소(claude.ai 등)에서 열면 새 주소로 옮기기 안내 */
  const NEWHOST = "bgm5082-byte.github.io";
  if (/^https?:$/.test(location.protocol) && location.hostname !== NEWHOST) {
    $("#moveBanner").hidden = false;
    const refreshMove = () => { $("#moveInfo").textContent = hist.length ? `저장함 기록 ${hist.length}개를 함께 옮겨요` : "저장함 기록은 없어요"; };
    refreshMove();
    $("#moveGo").onclick = function () {
      const link = "https://" + NEWHOST + "/lotto_kyungmin/" + (hist.length ? "#import=" + packHist() : "#pick");
      this.href = link; refreshMove();
      try { navigator.clipboard && navigator.clipboard.writeText(link).catch(() => {}); } catch (e) {}
    };
  }
  renderBox();
  $("#cRound").innerHTML = `<option value="${last.drw + 1}">${last.drw + 1}회 (다음 추첨)</option>` + draws.slice().reverse().map(d => `<option value="${d.drw}">${d.drw}회 (${d.date})</option>`).join("");
  $("#cRound").value = last.drw;
  let chosen = [];
  const syncPad = () => { document.querySelectorAll("#pad button").forEach(b => { const n = +b.dataset.n, on = chosen.includes(n); b.classList.toggle("on", on); b.className = "num" + (on ? " on " + ballClass(n) : ""); }); };
  const renderCheck = () => {
    chosen = [...new Set(parseList($("#cNums").value))].slice(0, 6).sort((a, b) => a - b); syncPad();
    const drw = +$("#cRound").value, d = byDrw[drw];
    $("#cOut").innerHTML = chosen.length < 6 ? `<div class="muted">${chosen.length}/6개 선택됨</div>` :
      `<div class="pickrow"><div>${ballsHit(chosen, drw)}</div>${resultHtml(chosen, drw)}</div>` + (d ? `<div class="muted" style="margin-top:6px">${drw}회 당첨번호 ${d.nums.join(", ")} + 보너스 ${d.bonus}. 이 번호가 과거 1~${last.drw}회에서 받은 최고 등수: ${(() => { let best = 0, at = 0; draws.forEach(x => { const r = rankOf(chosen, x); if (r && (!best || r < best)) { best = r; at = x.drw; } }); return best ? best + "등 (" + at + "회)" : "5등 이상 없음"; })()}</div>` : "");
    /* 6개를 다 고른 순간에만 결과 효과 (입력할 때마다 울리지 않게) */
    const ck = chosen.length === 6 && d ? drw + ":" + chosen.join(",") : "";
    if (ck && ck !== renderCheck.last && renderCheck.ready) { const rk = rankOf(chosen, d); if (rk) { FX.sound("win", { rank: rk }); FX.A("confetti", { rank: rk, sound: false }); FX.vibrate(rk <= 3 ? [60, 40, 120] : 60); } else FX.sound("lose"); FX.A("revealBalls", $("#cOut")); }
    renderCheck.last = ck;
  };
  $("#pad").innerHTML = Array.from({ length: 45 }, (_, i) => `<button class="num" data-n="${i + 1}" aria-label="${i + 1}번">${i + 1}</button>`).join("");
  $("#pad").onclick = (e) => { const b = e.target.closest("button"); if (!b) return; const n = +b.dataset.n; const cur = [...new Set(parseList($("#cNums").value))]; const next = cur.includes(n) ? cur.filter(x => x !== n) : cur.length < 6 ? cur.concat(n) : cur; $("#cNums").value = next.sort((a, b) => a - b).join(", "); renderCheck(); };
  $("#cNums").oninput = renderCheck; $("#cRound").onchange = renderCheck;
  $("#cSave").onclick = () => addRecord({ kind: "직접", drw: +$("#cRound").value, games: [chosen] });
  $("#cClear").onclick = () => { $("#cNums").value = ""; renderCheck(); };
  renderCheck(); renderCheck.ready = true;

  /* 복권 용지 QR: 주소의 v= 뒤가 [회차 4자리] + (영문 1자 + 번호 12자리) × 게임 수 */
  const parseTicket = (text) => {
    const t = String(text || "").trim(), m = t.match(/[?&]v=([0-9A-Za-z]+)/), s = m ? m[1] : (/^\d{4}[A-Za-z]/.test(t) ? t.replace(/\s/g, "") : "");
    if (!s) return null;
    const drw = parseInt(s.slice(0, 4), 10), games = [], types = [], re = /([A-Za-z])(\d{12})/g; let g;
    while ((g = re.exec(s.slice(4))) && games.length < 5) {
      const n = g[2].match(/\d\d/g).map(Number);
      if (n.every((x, i) => x >= 1 && x <= 45 && (i === 0 || x > n[i - 1]))) { games.push(n); types.push({ m: "수동", s: "반자동" }[g[1].toLowerCase()] || "자동"); }
    }
    return drw >= 1 && games.length ? { drw, games, types, url: /^https?:\/\/([a-z0-9-]+\.)*dhlottery\.co\.kr\//i.test(t) ? t : "" } : null;
  };
  let qrTickets = [];
  const ticketHtml = (tk, qi, many) => {
    const d = byDrw[tk.drw], ranks = tk.games.map(n => d ? rankOf(n, d) : 0), best = ranks.filter(Boolean).sort((a, b) => a - b)[0];
    return `<div class="ticket"><div class="pickrow" style="justify-content:space-between"><b>${many ? "용지 " + (qi + 1) + " · " : ""}${tk.drw}회 · ${tk.games.length}게임</b>${d ? `<span class="rank ${best ? "win" : "lose"}">${best ? "최고 " + best + "등 당첨!" : "모두 낙첨"}</span>` : `<span class="rank lose">아직 추첨 전 (${tk.drw}회)</span>`}</div>` +
      (d ? `<div class="muted" style="margin-top:4px">${tk.drw}회 당첨번호 <span style="white-space:nowrap">${d.nums.map(n => ball(n, true)).join("")}<span class="plus">+</span>${ball(d.bonus, true)}</span></div>` : "") +
      tk.games.map((n, i) => `<div class="game"><span class="tag">${"ABCDE"[i]} <span class="muted" style="font-weight:400">${tk.types[i]}</span></span><div>${ballsHit(n, tk.drw)}</div><div class="chips">${resultHtml(n, tk.drw)}</div></div>`).join("") +
      `<div class="pickrow" style="margin-top:8px"><span class="${tk.saved ? "ok" : "ng"}" style="font-size:13px">${tk.saved === "new" ? "저장함에 자동 저장했어요" : tk.saved === "dup" ? "저장함에 이미 있는 용지예요" : "저장하지 못했어요"}</span><a class="mini" href="#mine" data-gohist="1">저장함 보기</a>${tk.url ? `<a class="mini" href="${esc(tk.url)}" target="_blank" rel="noopener">동행복권에서 확인</a>` : ""}</div>` +
      (d ? "" : `<div class="muted" style="margin-top:6px">추첨이 끝나고 앱이 업데이트되면(토요일 밤) 저장함에서 결과가 자동으로 보여요.</div>`) + `</div>`;
  };
  const showTickets = (raws) => {
    const seen = new Set(); qrTickets = [];
    raws.forEach(r => { const tk = parseTicket(r); if (tk && !seen.has(tk.drw + ":" + tk.games.join("|"))) { seen.add(tk.drw + ":" + tk.games.join("|")); qrTickets.push(tk); } });
    if (!qrTickets.length) { FX.sound("error"); $("#qrOut").innerHTML = `<div class="ticket"><b class="ng">로또 번호를 찾지 못했어요.</b><div class="muted" style="margin-top:4px">읽은 내용: ${esc(raws.map(r => String(r).slice(0, 80)).join(" / ") || "(없음)")}<br>로또 6/45 용지의 QR이 맞는지 확인하고, 더 가까이에서 흔들림 없이 다시 찍어 주세요.</div></div>`; return; }
    qrTickets.forEach(tk => { tk.saved = addRecord({ kind: "QR", drw: tk.drw, games: tk.games, types: tk.types }, true); });
    const many = qrTickets.length > 1, nNew = qrTickets.filter(t => t.saved === "new").length;
    $("#qrOut").innerHTML = (many ? `<div class="pickrow" style="margin-top:10px"><b>사진에서 용지 ${qrTickets.length}장을 찾았어요</b>${nNew ? `<span class="muted">새 용지 ${nNew}장을 저장함에 넣었어요</span>` : ""}</div>` : "") + qrTickets.map((tk, i) => ticketHtml(tk, i, many)).join("");
    /* 결과 효과: 추첨이 끝난 용지 중 가장 좋은 등수 → 축하(꽃가루+팡파르) 또는 짧은 낙첨음 */
    const ranks = qrTickets.flatMap(tk => byDrw[tk.drw] ? tk.games.map(g => rankOf(g, byDrw[tk.drw])) : []), best = ranks.filter(Boolean).sort((a, b) => a - b)[0];
    FX.A("revealBalls", $("#qrOut"));
    if (best) setTimeout(() => { FX.sound("win", { rank: best }); FX.A("confetti", { rank: best, sound: false }); FX.vibrate(best <= 3 ? [60, 40, 120] : 60); }, 450);
    else if (ranks.length) setTimeout(() => FX.sound("lose"), 450); else FX.sound("reveal");
  };
  const showTicket = (raw) => showTickets([raw]);
  $("#qrOut").onclick = (e) => { const b = e.target.closest("[data-gohist]"); if (!b) return; e.preventDefault(); $("#histCard").scrollIntoView({ behavior: "smooth", block: "start" }); };
  let jsQRp = null;
  const loadJsQR = () => jsQRp ||= new Promise((res, rej) => { if (window.jsQR) return res(window.jsQR); const sc = document.createElement("script"); sc.src = "https://cdn.jsdelivr.net/npm/jsqr@1.4.0/dist/jsQR.js"; sc.onload = () => window.jsQR ? res(window.jsQR) : rej(new Error("QR 모듈 오류")); sc.onerror = () => { jsQRp = null; rej(new Error("QR 모듈을 불러오지 못했어요 (인터넷 연결 확인)")); }; document.head.appendChild(sc); });
  const loadImage = async (file) => {
    if (window.createImageBitmap) { try { return await createImageBitmap(file); } catch (e) {} }
    const url = URL.createObjectURL(file);
    try { return await new Promise((res, rej) => { const im = new Image(); im.onload = () => res(im); im.onerror = () => rej(new Error("사진을 열 수 없어요 (HEIC라면 카메라로 바로 찍어 주세요)")); im.src = url; }); } finally { setTimeout(() => URL.revokeObjectURL(url), 5000); }
  };
  /* 사진 한 장에 용지가 여러 장이어도 찾기: ① 전체 사진(찾은 QR은 지우고 반복) ② 겹치는 4분할 조각을 2배 확대 ③ 그래도 놓치면 사진에서 QR을 눌러 그 부분만 확대 */
  let qrImg = null, qrRaws = [], qrURL = "";
  const decodeAll = async (img, progress) => {
    const W = img.width, H = img.height, found = [];
    const add = (t) => { if (t && !found.includes(t)) { found.push(t); progress(found.filter(x => parseTicket(x)).length); } };
    if ("BarcodeDetector" in window) { try { (await new BarcodeDetector({ formats: ["qr_code"] }).detect(img)).forEach(r => add(r.rawValue)); } catch (e) {} if (found.some(t => parseTicket(t))) return found; }
    if (!found.some(t => parseTicket(t))) { try { const zx = await loadZX(); if (zx) (await zx.detect(img)).forEach(r => add(r.rawValue)); } catch (e) {} if (found.some(t => parseTicket(t))) return found; }
    const jsQR = await loadJsQR(), cv = document.createElement("canvas"), cx = cv.getContext("2d", { willReadFrequently: true });
    const scan = async (x, y, w, h, maxSide, kMax, maxN, inv) => {
      const k = Math.min(kMax, maxSide / Math.max(w, h)), cw = Math.round(w * k), ch = Math.round(h * k);
      if (cw < 60 || ch < 60) return;
      cv.width = cw; cv.height = ch; cx.imageSmoothingEnabled = true; cx.imageSmoothingQuality = "high"; cx.drawImage(img, x, y, w, h, 0, 0, cw, ch);
      for (let i = 0; i < maxN; i++) {
        const c = jsQR(cx.getImageData(0, 0, cw, ch).data, cw, ch, { inversionAttempts: inv });
        await new Promise(r => setTimeout(r, 0));
        if (!c || !c.data) break;
        add(c.data);
        const L = c.location, P = [L.topLeftCorner, L.topRightCorner, L.bottomRightCorner, L.bottomLeftCorner], mx = P.reduce((a, p) => a + p.x, 0) / 4, my = P.reduce((a, p) => a + p.y, 0) / 4;
        cx.fillStyle = "#fff"; cx.beginPath(); P.forEach((p, j) => { const px = mx + (p.x - mx) * 1.35, py = my + (p.y - my) * 1.35; j ? cx.lineTo(px, py) : cx.moveTo(px, py); }); cx.closePath(); cx.fill();
      }
    };
    await scan(0, 0, W, H, 1600, 1, 6, "attemptBoth");
    const TS = Math.min(W, H) / 2, ST = TS / 2;
    for (let y = 0; y < H - ST + 1; y += ST) for (let x = 0; x < W - ST + 1; x += ST) await scan(x, y, Math.min(TS, W - x), Math.min(TS, H - y), 1600, 2, 2, "dontInvert");
    if (!found.some(t => parseTicket(t))) for (const kk of [1.5, 2]) await scan(0, 0, W, H, 3600, kk, 3, "attemptBoth");
    return found;
  };
  const decodeAt = async (img, px, py) => {
    const jsQR = await loadJsQR(), W = img.width, H = img.height, m = Math.min(W, H), cv = document.createElement("canvas"), cx = cv.getContext("2d", { willReadFrequently: true });
    for (const f of [0.14, 0.22, 0.32, 0.1, 0.45]) for (const out of [700, 1000, 450]) {
      const s = m * f, x = Math.max(0, Math.min(W - s, px - s / 2)), y = Math.max(0, Math.min(H - s, py - s / 2)), w = Math.min(s, W), h = Math.min(s, H);
      cv.width = out; cv.height = Math.round(out * h / w); cx.imageSmoothingEnabled = true; cx.imageSmoothingQuality = "high"; cx.drawImage(img, x, y, w, h, 0, 0, cv.width, cv.height);
      const c = jsQR(cx.getImageData(0, 0, cv.width, cv.height).data, cv.width, cv.height, { inversionAttempts: "attemptBoth" });
      await new Promise(r => setTimeout(r, 0));
      if (c && c.data) return c.data;
    }
    return null;
  };
  const showPhoto = () => {
    $("#qrPhoto").innerHTML = qrURL ? `<div class="muted" style="margin:12px 0 6px"><b>놓친 용지가 있나요?</b> 아래 사진에서 그 용지의 QR코드를 손가락으로 눌러 주세요. 그 부분만 확대해서 다시 읽어요.</div><div style="position:relative;max-width:520px"><img id="qrImgEl" src="${qrURL}" alt="찍은 사진" style="width:100%;border-radius:8px;display:block;cursor:crosshair"></div><div class="muted" id="qrTapMsg" style="margin-top:6px"></div>` : "";
    const el = $("#qrImgEl"); if (!el) return;
    el.onclick = async (e) => {
      const r = el.getBoundingClientRect(), px = (e.clientX - r.left) / r.width * qrImg.width, py = (e.clientY - r.top) / r.height * qrImg.height;
      $("#qrTapMsg").textContent = "누른 곳을 확대해서 읽는 중…";
      try {
        const t = await decodeAt(qrImg, px, py);
        if (!t) { $("#qrTapMsg").textContent = "그 위치에서 QR을 찾지 못했어요. QR 한가운데를 눌러 보거나 그 용지만 가까이에서 다시 찍어 주세요."; return; }
        const before = qrTickets.length; if (!qrRaws.includes(t)) qrRaws.push(t); showTickets(qrRaws);
        $("#qrTapMsg").textContent = qrTickets.length > before ? "용지를 하나 더 찾았어요. 위 결과에 추가했어요." : (parseTicket(t) ? "이미 찾은 용지예요." : "로또 용지 QR이 아니에요: " + t.slice(0, 60));
      } catch (err) { $("#qrTapMsg").textContent = err.message || String(err); }
    };
  };
  const onPhoto = async (e) => {
    const f = e.target.files && e.target.files[0]; e.target.value = ""; if (!f) return;
    $("#qrOut").innerHTML = `<div class="ticket muted" id="qrProg">사진에서 QR을 찾는 중… (사진이 크면 몇 초 걸려요)</div>`; $("#qrPhoto").innerHTML = "";
    try {
      if (qrURL) URL.revokeObjectURL(qrURL); qrURL = URL.createObjectURL(f); qrImg = await loadImage(f);
      qrRaws = await decodeAll(qrImg, (n) => { const p = $("#qrProg"); if (p) p.textContent = `사진에서 QR을 찾는 중… 용지 ${n}장 찾음`; });
      if (qrRaws.length) { $("#qrText").value = qrRaws.find(t => parseTicket(t)) || qrRaws[0]; showTickets(qrRaws); }
      else $("#qrOut").innerHTML = `<div class="ticket"><b class="ng">QR을 자동으로 찾지 못했어요.</b><div class="muted" style="margin-top:4px">아래 사진에서 QR을 눌러 보거나, 용지 한 장씩 QR이 크고 선명하게 나오게 다시 찍어 주세요.</div></div>`;
      showPhoto();
    } catch (err) { $("#qrOut").innerHTML = `<div class="ticket"><b class="ng">${esc(err.message || err)}</b></div>`; }
  };
  $("#qrCam").onchange = onPhoto; $("#qrPic").onchange = onPhoto;
  /* 실시간 QR 스캔: 카메라 화면을 띄우고 QR이 보이면 셔터 없이 바로 읽음.
     인식 엔진 순서: ① 휴대폰 내장(BarcodeDetector, 안드로이드 크롬) ② ZXing(WebAssembly, 아이폰 포함 — 작은 QR·흐린 화면에 강함) ③ jsQR(예비)
     카메라를 못 쓰면(권한 거부·미지원·claude.ai 안) 안내 후 사진 찍기로 */
  let zxP = null;
  const loadZX = () => zxP ||= import("https://cdn.jsdelivr.net/npm/barcode-detector@3.2.6/ponyfill/+esm").then(m => new m.BarcodeDetector({ formats: ["qr_code"] })).catch(() => { zxP = null; return null; });
  const live = { stream: null, timer: 0, det: null, cv: null, t0: 0, n: 0, hint: 0 };
  const liveStop = () => {
    clearTimeout(live.timer); live.timer = 0;
    if (live.stream) live.stream.getTracks().forEach(t => t.stop()); live.stream = null;
    if (live.fx) { try { live.fx.stop(); } catch (e) {} live.fx = null; }
    $("#qrVideo").srcObject = null; $("#qrLive").classList.remove("on"); $("#qrFrame").classList.remove("hit"); document.body.style.overflow = "";
  };
  const liveDecode = async (v) => {
    const vw = v.videoWidth, vh = v.videoHeight;
    /* 짝수 번째는 화면 전체, 홀수 번째는 가운데(네모 부근)만 잘라 확대 — 멀리서 작게 보이는 QR도 잡도록 */
    const center = live.n++ % 2 === 1, s = center ? Math.min(vw, vh) * 0.62 : 0;
    const cv = live.cv ||= document.createElement("canvas"), cx = cv.getContext("2d", { willReadFrequently: true });
    if (center) { const out = Math.min(1100, Math.round(s * 1.6)); cv.width = out; cv.height = out; cx.imageSmoothingEnabled = true; cx.drawImage(v, (vw - s) / 2, (vh - s) / 2, s, s, 0, 0, out, out); }
    else { const k = Math.min(1, 1920 / Math.max(vw, vh)); cv.width = Math.round(vw * k); cv.height = Math.round(vh * k); cx.drawImage(v, 0, 0, cv.width, cv.height); }
    if (live.det) { const r = await live.det.detect(cv); const hit = r.find(x => parseTicket(x.rawValue)) || r[0]; return hit ? hit.rawValue : null; }
    const jsQR = await loadJsQR(), c = jsQR(cx.getImageData(0, 0, cv.width, cv.height).data, cv.width, cv.height, { inversionAttempts: "dontInvert" });
    return c && c.data ? c.data : null;
  };
  const liveTick = async () => {
    const v = $("#qrVideo");
    if (!live.stream) return;
    if (v.readyState >= 2 && v.videoWidth) {
      let text = null;
      try { text = await liveDecode(v); } catch (e) {}
      if (!live.stream) return;
      if (text) {
        if (parseTicket(text)) {
          $("#qrFrame").classList.add("hit"); if (live.fx && live.fx.hit) try { live.fx.hit(); } catch (e) {}
          FX.sound("scan"); FX.vibrate(80);
          await new Promise(r => setTimeout(r, 220));
          liveStop(); $("#qrText").value = text; qrURL = ""; $("#qrPhoto").innerHTML = ""; showTicket(text);
          $("#qrOut").insertAdjacentHTML("beforeend", `<div class="pickrow" style="margin-top:8px"><button class="btn" type="button" id="qrAgain">다른 용지 찍기</button></div>`);
          $("#qrAgain").onclick = liveStart; $("#qrOut").scrollIntoView({ behavior: "smooth", block: "start" });
          return;
        }
        $("#qrLiveMsg").textContent = "로또 6/45 용지의 QR이 아니에요. 용지 오른쪽 QR을 맞춰 주세요";
      } else if (!live.hint && performance.now() - live.t0 > 5000) {
        live.hint = 1; $("#qrLiveMsg").innerHTML = "너무 가까우면 초점이 안 맞아요.<br>휴대폰을 15~20cm 떨어뜨려 QR을 네모 안에 넣어 주세요";
      }
    }
    live.timer = setTimeout(liveTick, 90);
  };
  const liveStart = async () => {
    FX.unlock();
    const GH = "https://bgm5082-byte.github.io/lotto_kyungmin/#mine";
    const inFrame = (() => { try { return window.top !== window; } catch (e) { return true; } })();
    const noCam = (why, frame) => {
      $("#qrOut").innerHTML = frame
        ? `<div class="ticket"><b class="ng">여기(Claude 앱 안)에서는 카메라를 바로 쓸 수 없어요.</b><div class="muted" style="margin-top:4px">Claude 앱이 안쪽 화면의 카메라 사용을 막아요. 아래 버튼으로 <b>Safari·Chrome에서 열면</b> QR에 갖다 대기만 해도 바로 읽혀요. 열린 화면에서 공유 → <b>홈 화면에 추가</b>를 해 두면 다음부터 앱처럼 바로 열 수 있어요.</div><div class="pickrow" style="margin-top:8px"><a class="btn" href="${GH}" target="_blank" rel="noopener">브라우저에서 열기</a><button class="btn ghost" type="button" id="qrSnap2">📷 여기서 사진으로 찍기</button></div></div>`
        : `<div class="ticket"><b class="ng">카메라 화면을 열지 못했어요.</b><div class="muted" style="margin-top:4px">${why} 대신 사진으로 찍어서 확인할 수 있어요.</div><div class="pickrow" style="margin-top:8px"><button class="btn" type="button" id="qrSnap2">📷 사진으로 찍기</button></div></div>`;
      $("#qrSnap2").onclick = () => $("#qrCam").click(); FX.sound("error");
    };
    if (!(navigator.mediaDevices && navigator.mediaDevices.getUserMedia)) { noCam("이 브라우저는 카메라 화면을 지원하지 않아요.", inFrame); return; }
    $("#qrLiveMsg").textContent = "카메라를 켜는 중…"; $("#qrLive").classList.add("on"); document.body.style.overflow = "hidden";
    const detP = (async () => {
      if ("BarcodeDetector" in window) { try { const f = await BarcodeDetector.getSupportedFormats(); if (f.includes("qr_code")) return new BarcodeDetector({ formats: ["qr_code"] }); } catch (e) {} }
      return await loadZX();
    })();
    try {
      live.stream = await navigator.mediaDevices.getUserMedia({ video: { facingMode: { ideal: "environment" }, width: { ideal: 1920 }, height: { ideal: 1080 } }, audio: false });
    } catch (e) {
      liveStop();
      if (inFrame) { noCam("", true); return; }
      noCam(e && e.name === "NotAllowedError" ? "카메라 권한이 꺼져 있어요. 브라우저 설정(주소창 왼쪽 자물쇠 또는 aA 메뉴)에서 카메라를 허용해 주세요." : window.top !== window ? "이 화면(claude.ai 안)에서는 카메라를 바로 쓸 수 없어요. github.io 주소(https://bgm5082-byte.github.io/lotto_kyungmin/)로 열면 갖다 대기만 해도 읽혀요." : "카메라를 켤 수 없어요(" + esc(e && e.name || "오류") + ").");
      return;
    }
    const track = live.stream.getVideoTracks()[0];
    try {
      const cap = track.getCapabilities ? track.getCapabilities() : {}, adv = {};
      if (cap.focusMode && cap.focusMode.includes("continuous")) adv.focusMode = "continuous";
      if (cap.zoom && cap.zoom.max >= 1.8) adv.zoom = Math.min(2, cap.zoom.max); /* 살짝 확대 → 멀리 대도 QR이 커 보여서 초점이 잘 맞음 */
      if (Object.keys(adv).length) await track.applyConstraints({ advanced: [adv] });
      $("#qrTorch").hidden = !cap.torch;
    } catch (e) { $("#qrTorch").hidden = true; }
    live.torch = false; live.n = 0; live.hint = 0; live.t0 = performance.now();
    const v = $("#qrVideo"); v.srcObject = live.stream; try { await v.play(); } catch (e) {}
    $("#qrLiveMsg").textContent = "인식 준비 중…";
    live.det = await detP;
    if (!live.stream) return;
    $("#qrLiveMsg").textContent = "용지의 QR코드를 네모 안에 맞춰 주세요";
    live.fx = FX.scanFx($("#qrFrame"));
    liveTick();
  };
  $("#qrLiveBtn").onclick = liveStart;
  $("#qrClose").onclick = liveStop;
  $("#qrSnap").onclick = () => { liveStop(); $("#qrCam").click(); };
  $("#qrTorch").onclick = async () => { const t = live.stream && live.stream.getVideoTracks()[0]; if (!t) return; live.torch = !live.torch; try { await t.applyConstraints({ advanced: [{ torch: live.torch }] }); } catch (e) {} };
  document.addEventListener("visibilitychange", () => { if (document.hidden && live.stream) liveStop(); });
  $("#qrGo").onclick = () => showTicket($("#qrText").value);
  $("#qrText").onkeydown = (e) => { if (e.key === "Enter") showTicket($("#qrText").value); };

  /* 수정 요청 */
  $("#rText").value = store.get("req", "");
  const reqText = () => `[로또 분석기 앱 수정 요청]\n대상: 바탕화면\\클로드 실습 파일\\로또분석4 (claude.ai 아티팩트 "로또 분석기 앱")\n현재 데이터: ${last.drw}회까지, 앱 업데이트 ${D.builtAt}\n\n요청 내용:\n${$("#rText").value.trim() || "(여기에 적어 주세요)"}\n\n고친 뒤 같은 링크에 다시 게시해줘.`;
  const prevReq = () => { $("#rPreview").textContent = reqText(); };
  $("#rText").oninput = () => { store.set("req", $("#rText").value); prevReq(); };
  $("#rCopy").onclick = () => copyText(reqText());
  prevReq();
  $("#upInfo").innerHTML = [
    `매주 <b>토요일 밤 9시쯤</b> 동행복권 공식 사이트에서 추첨 결과를 받아 분석과 추천 번호를 다시 계산해요. <b>github.io 주소</b>(https://bgm5082-byte.github.io/lotto_kyungmin/)는 GitHub 서버가 업데이트해서 PC가 꺼져 있어도 돼요. claude.ai 링크는 PC가 켜져 있을 때만 업데이트돼요.`,
    `현재 버전은 <b>${last.drw}회</b>까지 반영됐어요 (생성일 ${D.builtAt}). 일요일 이후에도 ${last.drw}회에 머물러 있다면 github.io 주소로 열어 보세요.`,
    `휴대폰에서는 페이지를 새로고침하면 최신 버전이 보여요. 저장함(확인 기록)과 설정은 이 기기에 남아 있어요.`,
  ].map(x => `<li>${x}</li>`).join("");

  /* 번호별 기간 분석 */
  const WS = [5, 10, 15, 20, 30, 50, 100, draws.length];
  const stats = WS.map(W => E.numberStats(draws, W));
  const sc = E.numberScores(draws, PRESETS.mix).score;
  let sortKey = "n", sortDir = 1;
  function renderNum() {
    const rows = Array.from({ length: 45 }, (_, i) => i + 1).map(n => ({ n, c: stats.map(s => s.cnt[n]), z: stats.map(s => s.z[n]), gap: stats[0].gap[n], score: sc[n] }));
    rows.sort((a, b) => { const va = sortKey === "n" ? a.n : sortKey === "gap" ? a.gap : sortKey === "score" ? a.score : a.c[sortKey], vb = sortKey === "n" ? b.n : sortKey === "gap" ? b.gap : sortKey === "score" ? b.score : b.c[sortKey]; return (va - vb) * sortDir; });
    const heat = (z) => { const a = Math.max(-2.5, Math.min(2.5, z)) / 2.5; return a >= 0 ? `background:rgba(47,91,211,${(a * 0.55).toFixed(2)})` : `background:rgba(226,70,60,${(-a * 0.35).toFixed(2)})`; };
    $("#numTbl").innerHTML = `<thead><tr><th data-k="n">번호</th>${WS.map((W, i) => `<th data-k="${i}">${i === WS.length - 1 ? "전체" : W + "회"}<br><span class="muted">기대 ${stats[i].exp.toFixed(1)}</span></th>`).join("")}<th data-k="gap">미출현<br>회차</th><th data-k="score">종합<br>점수</th></tr></thead><tbody>` +
      rows.map(r => `<tr><td>${ball(r.n, true)}</td>${r.c.map((c, i) => `<td class="heat" style="${heat(r.z[i])}">${c}</td>`).join("")}<td>${r.gap}</td><td>${r.score.toFixed(2)}</td></tr>`).join("") + "</tbody>";
    document.querySelectorAll("#numTbl th").forEach(th => th.onclick = () => { const k = th.dataset.k; if (sortKey === k) sortDir *= -1; else { sortKey = k; sortDir = k === "n" ? 1 : -1; } renderNum(); });
  }
  renderNum();

  /* 패턴 통계 */
  function patternTables(W) {
    const n = draws.length, s = n - W, acc = {};
    const add = (k, v) => { (acc[k] ||= {})[v] = (acc[k][v] || 0) + 1; };
    let gapSum = 0, s123 = 0, s456 = 0;
    for (let i = s; i < n; i++) {
      const f = E.features(draws[i].nums, i > 0 ? draws[i - 1] : null);
      add("홀:짝", `${f.odd}:${6 - f.odd}`); add("저:고 (저=1~22)", `${f.low}:${6 - f.low}`);
      add("연속번호", f.run === 1 ? "연번없음" : f.run + "연번"); add("총합 구간", f.sumBin); add("동일 끝수", f.ending); add("AC값", f.ac);
      if (i > 0) { const cn = E.carryNeighbor7(draws[i], draws[i - 1]); add("이월수", cn.carry + "개"); add("이웃수 (±1)", cn.neighbor + "개"); }
      add("번호대 분포 (가장 많은 구간 개수)", f.maxZone + "개");
      gapSum += f.span; s123 += f.s123; s456 += f.s456;
    }
    const order = { "홀:짝": ["6:0", "5:1", "4:2", "3:3", "2:4", "1:5", "0:6"], "저:고 (저=1~22)": ["6:0", "5:1", "4:2", "3:3", "2:4", "1:5", "0:6"], "연속번호": ["연번없음", "2연번", "3연번", "4연번", "5연번"], "총합 구간": ["41~60", "61~80", "81~100", "101~120", "121~140", "141~160", "161~180", "181~200", "201~220", "221~240"], "동일 끝수": ["없음", "2수1쌍", "2수2쌍", "2수3쌍", "3수1쌍", "3수,2수1쌍", "4수1쌍"], "이월수": ["0개", "1개", "2개", "3개", "4개"], "이웃수 (±1)": ["0개", "1개", "2개", "3개", "4개", "5개"], "AC값": [2, 3, 4, 5, 6, 7, 8, 9, 10].map(String), "번호대 분포 (가장 많은 구간 개수)": ["2개", "3개", "4개", "5개"] };
    let html = "";
    for (const [k, ord] of Object.entries(order)) {
      const m = acc[k] || {}, tot = Object.values(m).reduce((a, b) => a + b, 0) || 1, max = Math.max(1, ...Object.values(m));
      html += `<div class="card"><h2>${k}</h2>` + ord.map(v => { const c = m[v] || 0; return `<div class="bar"><span class="lab">${v}</span><span class="trk"><span class="fil${c === max ? " hi" : ""}" style="width:${(c / max * 100).toFixed(1)}%;display:block"></span></span><span class="val">${c}회 (${(c / tot * 100).toFixed(1)}%)</span></div>`; }).join("") + `</div>`;
    }
    html += `<div class="card"><h2>평균값</h2><div class="bar"><span class="lab">첫수·끝수 간극</span><span class="val" style="width:auto">${(gapSum / W).toFixed(1)}</span></div><div class="bar"><span class="lab">123 합 평균</span><span class="val" style="width:auto">${(s123 / W).toFixed(1)}</span></div><div class="bar"><span class="lab">456 합 평균</span><span class="val" style="width:auto">${(s456 / W).toFixed(1)}</span></div></div>`;
    $("#patGrid").innerHTML = html;
  }
  const PW = [5, 10, 15, 20, 30, 50, 100, draws.length];
  $("#patW").innerHTML = PW.map((W, i) => `<button data-w="${W}" class="${i === 2 ? "on" : ""}">${W === draws.length ? "전체" : "최근 " + W + "회"}</button>`).join("");
  $("#patW").onclick = (e) => { const b = e.target.closest("button"); if (!b) return; $("#patW").querySelectorAll("button").forEach(x => x.classList.toggle("on", x === b)); patternTables(+b.dataset.w); };
  patternTables(15);

  /* 미출현·중복 */
  $("#missBox").innerHTML = [5, 10, 15, 20, 25, 30].map(W => { const st = E.numberStats(draws, W); const ms = []; for (let n = 1; n <= 45; n++) if (!st.cnt[n]) ms.push(n); return `<h3>최근 ${W}회 미출현 (${ms.length}개)</h3><div>${ms.map(n => ball(n, true)).join("") || '<span class="muted">없음</span>'}</div>`; }).join("");
  function dup(W) { const st = E.numberStats(draws, W); const g = {}; for (let n = 1; n <= 45; n++) (g[st.cnt[n]] ||= []).push(n); $("#dupBox").innerHTML = Object.keys(g).map(Number).sort((a, b) => b - a).map(c => `<h3>${c ? c + "번 출현" : "미출현"} (${g[c].length}개)</h3><div>${g[c].map(n => ball(n, true)).join("")}</div>`).join(""); }
  $("#dupW").innerHTML = [5, 10, 15, 20].map((W, i) => `<button data-w="${W}" class="${i === 1 ? "on" : ""}">최근 ${W}회</button>`).join("");
  $("#dupW").onclick = (e) => { const b = e.target.closest("button"); if (!b) return; $("#dupW").querySelectorAll("button").forEach(x => x.classList.toggle("on", x === b)); dup(+b.dataset.w); };
  dup(10);

  /* 회차별 당첨번호 */
  function renderHist(q) {
    const list = q ? draws.filter(d => String(d.drw).includes(q)) : draws.slice(-150);
    $("#histTbl").innerHTML = `<thead><tr><th>회차</th><th>추첨일</th><th>당첨번호 + 보너스</th><th>홀짝</th><th>저고</th><th>합</th><th>AC</th><th>1등 수</th><th>자동/수동/반자동</th><th>1등 1인당</th><th>총판매</th><th>당첨 판매점</th></tr></thead><tbody>` +
      list.slice().reverse().map(d => { const f = E.features(d.nums); return `<tr><td>${d.drw}</td><td>${d.date}</td><td>${d.nums.map(n => ball(n, true)).join("")}<span class="plus">+</span>${ball(d.bonus, true)}</td><td>${f.odd}:${6 - f.odd}</td><td>${f.low}:${6 - f.low}</td><td>${f.sum}</td><td>${f.ac}</td><td>${d.winners}</td><td class="muted">${d.auto + d.manual + d.semi ? d.auto + "/" + d.manual + "/" + d.semi : "-"}</td><td>${d.prize}</td><td class="muted">${(d.sales / 1e8).toFixed(0)}억</td><td>${D.shops && d.drw >= D.shops.min && d.drw <= D.shops.max ? `<button class="mini" data-shop="${d.drw}">보기</button>` : "-"}</td></tr>`; }).join("") + "</tbody>";
  }
  $("#hSearch").oninput = (e) => renderHist(e.target.value.trim());
  renderHist("");

  /* 당첨 판매점: app/shops/s{회차/100}.json 조각을 필요할 때만 불러와요 */
  const SH = D.shops, shopCache = {};
  const TYPE = { Q: "자동", M: "수동", S: "반자동", N: "" };
  const loadChunk = (c) => shopCache[c] ||= fetch(`shops/s${c}.json`).then(r => { if (!r.ok) throw new Error(r.status); return r.json(); }).catch(e => { delete shopCache[c]; throw e; });
  const mapLink = (q) => `https://map.naver.com/p/search/${encodeURIComponent(q)}`;
  const shopRow = (s, rk, ty) => `<div class="shop"><span class="rk rk${rk}">${rk}등</span><div><span class="nm">${esc(s[0])}</span>${TYPE[ty] ? `<span class="tp">${TYPE[ty]}</span>` : ""}${s[2] ? `<span class="closed">폐점</span>` : ""}<div class="ad">${esc(s[1])}${s[3] ? `<br>당첨 당시 주소: ${esc(s[3])}` : ""}</div></div>${/인터넷|동행복권/.test(s[0]) || !s[1] ? "<span></span>" : `<a class="mini" href="${esc(mapLink(s[1]))}" target="_blank" rel="noopener">지도</a>`}</div>`;
  let sRegion = "", s2All = false;
  async function renderShop() {
    if (!SH) { $("#sOut").innerHTML = `<div class="muted">판매점 자료가 아직 없어요.</div>`; return; }
    const drw = +$("#sRound").value, d = byDrw[drw];
    $("#sPrev").disabled = drw <= SH.min; $("#sNext").disabled = drw >= SH.max;
    $("#sOut").innerHTML = `<div class="muted">${drw}회 판매점을 불러오는 중…</div>`;
    let ch;
    try { ch = await loadChunk(Math.floor(drw / 100)); } catch (e) { $("#sOut").innerHTML = `<div class="note">판매점 목록을 불러오지 못했어요. 인터넷 연결을 확인하고 다시 눌러 주세요. (PC에서 파일로 연 경우에는 앱 링크에서 보여요)</div>`; return; }
    if (+$("#sRound").value !== drw) return;
    const rows = (ch.r[drw] || []).map(([i, rk, ty]) => ({ s: ch.dict[i], rk, ty, reg: (ch.dict[i][1] || "").split(" ")[0] || "기타" }));
    const r1 = rows.filter(x => x.rk === 1), r2 = rows.filter(x => x.rk === 2);
    const regs = {}; rows.forEach(x => { regs[x.reg] = (regs[x.reg] || 0) + 1; });
    if (sRegion && !regs[sRegion]) sRegion = "";
    const f = (x) => !sRegion || x.reg === sRegion, t1 = (k) => r1.filter(x => x.ty === k).length;
    const r2f = r2.filter(f), show2 = s2All ? r2f : r2f.slice(0, 20);
    $("#sOut").innerHTML = `<div class="pickrow" style="justify-content:space-between"><b>${drw}회 ${d ? "(" + d.date + ")" : ""}</b>${d ? `<span style="white-space:nowrap">${d.nums.map(n => ball(n, true)).join("")}<span class="plus">+</span>${ball(d.bonus, true)}</span>` : ""}</div>
      <div class="chips" style="margin-top:8px"><span class="chip" style="background:#fdecc8;color:#8a5a00;font-weight:700">1등 ${r1.length}곳</span>${["Q", "M", "S"].filter(t1).map(k => `<span class="chip">${TYPE[k]} ${t1(k)}</span>`).join("")}<span class="chip" style="background:#e4ecfb;color:#2f5bd3;font-weight:700">2등 ${r2.length}곳</span>${d ? `<span class="chip">1등 1인당 ${esc(d.prize)}원</span>` : ""}</div>
      <div class="wsel" id="sReg" style="margin-top:10px"><button data-r="" class="${sRegion ? "" : "on"}">전국 ${rows.length}</button>${Object.entries(regs).sort((a, b) => b[1] - a[1]).map(([k, n]) => `<button data-r="${esc(k)}" class="${sRegion === k ? "on" : ""}">${esc(k)} ${n}</button>`).join("")}</div>
      <h3>1등 당첨 판매점</h3>${r1.filter(f).map(x => shopRow(x.s, 1, x.ty)).join("") || `<div class="muted">${sRegion ? "이 지역에는 1등이 없어요." : "자료가 없어요."}</div>`}
      <h3>2등 당첨 판매점</h3>${show2.map(x => shopRow(x.s, 2, x.ty)).join("") || `<div class="muted">${sRegion ? "이 지역에는 2등이 없어요." : "자료가 없어요."}</div>`}
      ${r2f.length > show2.length ? `<button class="btn ghost" id="s2More" style="margin-top:8px">2등 ${r2f.length - show2.length}곳 더 보기</button>` : ""}`;
  }
  if (SH) {
    $("#sRound").innerHTML = draws.filter(d => d.drw >= SH.min && d.drw <= SH.max).reverse().map(d => `<option value="${d.drw}">${d.drw}회 (${d.date})</option>`).join("");
    $("#sRound").value = SH.max;
    $("#sTopSub").textContent = `${SH.min}회~${SH.max}회 동안 1등이 나온 횟수 순위예요. 같은 상호·주소 기준이에요.`;
    $("#sTop").innerHTML = SH.top.map((t, i) => `<div class="shop"><span class="rk rk1">${i + 1}위</span><div><span class="nm">${esc(t[0])}</span>${t[4] ? `<span class="closed">폐점</span>` : ""}<div class="ad">${esc(t[1])}</div><div class="ad">1등 <b>${t[2]}회</b> · 최근 ${t[3]}회</div></div>${/인터넷|동행복권/.test(t[0]) ? "<span></span>" : `<a class="mini" href="${esc(mapLink(t[1]))}" target="_blank" rel="noopener">지도</a>`}</div>`).join("");
  }
  let shopShown = false;
  const showShop = () => { shopShown = true; renderShop(); };
  document.addEventListener("tabshown", (e) => { if (e.detail === "shop" && !shopShown) showShop(); });
  if (location.hash === "#shop") showShop();
  $("#sRound").onchange = () => { s2All = false; renderShop(); };
  $("#sPrev").onclick = () => { $("#sRound").value = String(Math.max(SH.min, +$("#sRound").value - 1)); s2All = false; renderShop(); };
  $("#sNext").onclick = () => { $("#sRound").value = String(Math.min(SH.max, +$("#sRound").value + 1)); s2All = false; renderShop(); };
  $("#sOut").addEventListener("click", (e) => { const b = e.target.closest("#sReg button"); if (b) { sRegion = b.dataset.r; s2All = false; renderShop(); } if (e.target.closest("#s2More")) { s2All = true; renderShop(); } });
  document.addEventListener("click", (e) => { const b = e.target.closest("[data-shop]"); if (!b || !SH) return; $("#sRound").value = b.dataset.shop; s2All = false; sRegion = ""; goTab("shop"); showShop(); });

  /* 인기도 */
  const PM = D.pop, pw = PM.model.w.slice(0, 45).map((w, i) => ({ n: i + 1, p: (Math.exp(w) - 1) * 100 })).sort((a, b) => b.p - a.p), pmax = Math.max(...pw.map(x => Math.abs(x.p)));
  $("#popSub").innerHTML = `동행복권 공식 데이터(${PM.n}회, 100회 이후)로 매 회차 3등·4등 당첨자 수를 판매량 대비 기대값과 비교했어요. 그 결과로 번호마다 "이 번호가 들어가면 같은 번호를 고른 사람이 몇 % 많아지거나 적어지는지"를 추정했어요. 교차검증 설명력: 홀수 회차로 학습해 짝수 회차 평가 ${(PM.cv.oddToEven * 100).toFixed(0)}%, 짝수→홀수 ${(PM.cv.evenToOdd * 100).toFixed(0)}%, 과거(~${PM.cv.cut}회)로 학습해 이후 회차 평가 ${(PM.cv.pastToFuture * 100).toFixed(0)}%. 연번이 한 쌍 있을 때 효과는 ${((Math.exp(PM.model.w[45]) - 1) * 100).toFixed(1)}%예요.`;
  $("#popBars").innerHTML = pw.map(x => `<div class="bar" style="break-inside:avoid"><span class="lab" style="width:40px">${ball(x.n, true)}</span><span class="trk"><span class="fil" style="display:block;width:${(Math.abs(x.p) / pmax * 100).toFixed(1)}%;background:${x.p > 0 ? "#e2463c" : "#1f8a4c"}"></span></span><span class="val">${x.p > 0 ? "+" : ""}${x.p.toFixed(1)}%</span></div>`).join("");
  const comboRow = (r) => `<div class="game"><span class="tag" style="width:56px">${r.drw}회</span><div>${r.nums.map(n => ball(n, true)).join("")}</div><span class="chip">인기지수 ×${r.i3.toFixed(2)}</span></div>`;
  $("#popTop").innerHTML = PM.top.map(comboRow).join(""); $("#popBot").innerHTML = PM.bottom.map(comboRow).join("");
  const tw = draws.filter(d => d.auto + d.manual + d.semi > 0), ta = tw.reduce((a, d) => a + d.auto, 0), tm = tw.reduce((a, d) => a + d.manual, 0), ts = tw.reduce((a, d) => a + d.semi, 0), tt = ta + tm + ts;
  $("#popType").innerHTML = `<p>공식 데이터에 유형이 기록된 ${tw[0].drw}회~${last.drw}회 1등 ${tt.toLocaleString()}명 중 <b>자동 ${ta.toLocaleString()}명(${(ta / tt * 100).toFixed(1)}%)</b>, <b>수동 ${tm.toLocaleString()}명(${(tm / tt * 100).toFixed(1)}%)</b>, 반자동 ${ts.toLocaleString()}명(${(ts / tt * 100).toFixed(1)}%)이에요. 수동은 사람이 직접 고른 번호라서, 인기 번호가 1등이 되면 수동 당첨자가 몰려 당첨금이 크게 나뉘어요. 예를 들어 최신 ${last.drw}회는 1등 ${last.w[0]}명 중 수동이 ${last.manual}명이었어요.</p>`;

  /* 공식 통계 */
  const O = D.official;
  if (O) {
    const H = O.history, won = (v) => Math.round(v).toLocaleString() + "원";
    $("#offHist").innerHTML = `<div class="chips"><span class="chip">총 판매금액 ${won(H.sumTotPrzamnt)}</span><span class="chip">총 당첨금 ${won(H.sumTotAccumamnt)}</span><span class="chip">누적 1등 ${H.sumFirstPrzwnerCo.toLocaleString()}명</span><span class="chip">누적 2등 ${H.sumSecondPrzwnerCo.toLocaleString()}명</span><span class="chip">누적 3등 ${H.sumThirdPrzwnerCo.toLocaleString()}명</span><span class="chip">최고 1등 당첨금 ${won(H.maxFirstWinamnt)}</span><span class="chip">최저 1등 당첨금 ${won(H.minFirstWinamnt)}</span><span class="chip">기준 ${H.maxLtEpsd}회</span></div>`;
    const allW = Math.max(...Object.keys(O.noStats).map(k => +k.split("_")[0])), ks = ["4_N", "8_N", "12_N", "52_N", allW + "_N"].filter(k => O.noStats[k]), lab = { "4_N": "4주", "8_N": "8주", "12_N": "12주", "52_N": "52주", [allW + "_N"]: "전체" };
    $("#offNum").innerHTML = `<thead><tr><th>번호</th>${ks.map(k => `<th>${lab[k]}</th>`).join("")}</tr></thead><tbody>` + Array.from({ length: 45 }, (_, i) => `<tr><td>${ball(i + 1, true)}</td>${ks.map(k => `<td>${O.noStats[k].find(r => r.wnNo === i + 1).cnt}</td>`).join("")}</tr>`).join("") + "</tbody>";
    $("#offPair").innerHTML = O.pairs.map(r => `<div class="game"><div>${ball(r.no1, true)}${ball(r.no2, true)}</div><span class="chip">${r.count}회 · 최근 ${r.recentLtEpsd}회</span></div>`).join("");
    $("#offTri").innerHTML = "<h3>3개</h3>" + O.triples.map(r => `<div class="game"><div>${[r.no1, r.no2, r.no3].map(n => ball(n, true)).join("")}</div><span class="chip">${r.count}회 · 최근 ${r.recentLtEpsd}회</span></div>`).join("") + "<h3>4개</h3>" + O.quads.map(r => `<div class="game"><div>${[r.no1, r.no2, r.no3, r.no4].map(n => ball(n, true)).join("")}</div><span class="chip">${r.count}회 · 최근 ${r.recentLtEpsd}회</span></div>`).join("");
  }

  /* 검증·백테스트 */
  const V = D.verify, VD = V.v1diff, SC = V.statCheck;
  $("#checkBox").innerHTML = `<ul class="tight">
    <li><b>데이터 출처</b>: 동행복권 공식 사이트의 추첨결과 데이터, 1회~${last.drw}회 전체예요. 당첨번호, 보너스, 추첨일, 1~5등 당첨자 수, 1등 당첨금, 총판매금액, 1등 자동·수동·반자동 인원이 들어 있어요. 형식 검사 오류는 <span class="${V.errors.length ? "ng" : "ok"}">${V.errors.length}건</span>이에요.</li>
    ${VD ? `<li><b>v1 데이터(lotto.co.kr)와 대조</b>: 당첨번호와 보너스 불일치 <span class="ok">${VD.nums.length}건</span>, 1등 당첨자 수 불일치 ${VD.winners.length}건, 1등 당첨금 불일치 ${VD.prize.length}건, <span class="ng">추첨일 불일치 ${VD.date.length}건</span>${VD.date.length ? " — " + VD.date.map(d => `${d[0]}회: lotto.co.kr ${d[1]} → 공식 ${d[2]}`).join(", ") : ""}. v2는 공식 날짜를 써요. 날짜는 분석 결과에는 영향이 없어요.</li>` : ""}
    ${SC ? `<li><b>공식 통계 메뉴와 대조</b>: 번호별 당첨 통계(최근 4·5·8·10·12·15·20·30·50·52·100회와 전체, 보너스 포함/미포함 ${SC.numKeys}종)가 제 계산과 <span class="ok">${SC.numBad ? SC.numBad + "건 불일치" : "모두 일치"}</span>해요. 2개 번호 동반출현 ${SC.pairs}쌍은 <span class="ok">불일치 ${SC.pairBad}건</span>이에요. 공식 조합 통계는 <b>${SC.pairFrom}회부터</b> 집계한 값이라 같은 기간으로 맞춰서 대조했어요.</li>` : ""}
    <li><b>v1에서 고친 점</b>
      <ol style="margin:4px 0;padding-left:18px">
        <li>총합 상한이 177이라 당첨 시 덜 나눠 갖는 고합계 조합을 잘라냈어요. 공식 데이터에서 총합 180 이상 당첨조합의 인기지수는 ×0.91이었어요. → 상한을 97% 분위로 넓혔어요.</li>
        <li>"인기 조합 회피"가 추측에 기댄 규칙이었어요. 용지 줄 몰림이나 7의 배수는 공식 데이터에서 효과가 없었어요. → 공식 3·4등 당첨자 수로 학습한 번호별 인기도 모델로 바꿨어요.</li>
        <li>단기 핫번호 위주의 번호 점수가 백테스트에서 무작위보다 약간 낮았어요. → 비중을 낮췄어요(샘플링 강도 0.55 → 0.25).</li>
        <li>백테스트의 무작위 기대값을 잘못 계산했어요(5등 8.8 → 11.2회, 4등 0.48 → 0.68회).</li>
        <li>업데이트 출처를 lotto.co.kr에서 동행복권 공식 사이트로 바꿨어요.</li>
      </ol></li>
    <li>v1에서 한 로또타파 대조 결과는 그대로 유효해요. 로또타파의 1회차 번호 오류와, 이월수·이웃수를 보너스 포함 7개로 센다는 점이에요.</li></ul>`;
  const B = D.backtest;
  $("#btBox").innerHTML = `<p><b>1) 번호 점수 방식</b> — 최근 300회 동안 매 회차 직전까지의 데이터로 점수 상위 10개 번호를 뽑고, 실제 당첨번호와 몇 개 겹쳤는지 셌어요.</p>
    <div class="scroll"><table style="max-width:560px"><thead><tr><th>방식</th><th>평균 적중</th><th>무작위 기대</th></tr></thead><tbody>${Object.entries(B.presets).map(([k, v]) => `<tr><td>${k}</td><td>${v.avgHits.toFixed(3)}</td><td>${v.randomExpect.toFixed(3)}</td></tr>`).join("")}</tbody></table></div>
    <p><b>2) 패턴 필터</b> — 과거 1등 조합 중 ${(B.lift.winnerPass * 100).toFixed(1)}%가 필터를 통과했고, 무작위 조합은 ${(B.lift.randomPass * 100).toFixed(1)}%가 통과했어요. 배율 ×${B.lift.lift.toFixed(3)}.</p>
    <p><b>3) 생성기 전체</b> — 최근 100회 동안 매 회차 그 직전까지의 데이터로 지금 추천과 같은 설정(후보 수만 ${B.genCand.toLocaleString()}개로, 바꿔 보는 횟수도 줄임)으로 ${B.genGames / 100}게임씩(총 ${B.genGames.toLocaleString()}게임) 만들어 봤어요. 3개 일치(5등) ${B.gen["3"]}회, 4개 일치(4등) ${B.gen["4"]}회, 5개 이상 일치 ${B.gen["5"] + B.gen["5B"] + B.gen["6"]}회였어요. 무작위로 샀을 때 기대값은 <b>5등 ${(B.genGames * 182780 / 8145060).toFixed(1)}회, 4등 ${(B.genGames * 11115 / 8145060).toFixed(2)}회</b>예요(3개 일치 확률 182,780/8,145,060, 4개 일치 확률 11,115/8,145,060). 이 생성기가 만든 조합의 평균 예상 인기지수는 <b>×${B.genPop.toFixed(3)}</b>이었어요.</p>
    <p class="muted">v1 오류 수정: v1에서는 5등 기대값을 8.8회, 4등을 0.48회로 잘못 계산했어요. 그래서 "기대보다 조금 높다"고 설명했는데, 맞는 값으로 다시 보면 v1 결과(5등 11~12회)는 무작위와 같은 수준이었어요.</p>
    <div class="note"><b>정직한 결론</b><br>어떤 기간을 봐도, 어떤 방식으로 번호 점수를 매겨도 <b>맞힐 확률은 무작위와 차이가 없어요</b>(배율 ≈ 1.0). 로또는 매 회차가 독립된 추첨이라 모든 조합의 1등 확률이 똑같이 <b>1/8,145,060</b>이에요.<br>
    번호를 고를 때 데이터로 효과가 확인된 것은 <b>"당첨됐을 때 나눠 가질 사람의 수"</b>예요. 그리고 여러 게임을 살 때는 서로 덜 겹치게 고르면 <b>한 게임이라도 당첨될 확률</b>이 조금 올라가요. v3는 이 두 가지를 함께 맞춰요. 재미로, 부담 없는 금액으로 즐겨 주세요.</div>`;

  /* ---------- 효과음·애니메이션 연결 ---------- */
  const syncSnd = () => { const off = !!(window.LottoSound && LottoSound.muted); $("#sndBtn").classList.toggle("off", off); $("#sndBtn").setAttribute("aria-pressed", off ? "true" : "false"); $("#sndBtn .sndico").textContent = off ? "🔇" : "🔊"; $("#sndTxt").textContent = off ? "소리 끔" : "소리"; };
  if (!window.LottoSound || !LottoSound.supported) $("#sndBtn").hidden = true;
  $("#sndBtn").onclick = () => { if (!window.LottoSound) return; const off = LottoSound.toggleMute(); syncSnd(); if (!off) FX.sound("toggle"); toast(off ? "효과음을 껐어요" : "효과음을 켰어요"); };
  syncSnd();
  FX.A("pressFx");
  $("#tabs").addEventListener("click", (e) => { if (e.target.closest("button")) FX.sound("tap"); });
  $("#menuBtn").addEventListener("click", () => FX.sound("tap"));
  const revealed = {};
  document.addEventListener("tabshown", (e) => {
    const s = e.detail, sec = $("#s-" + s); if (sec && !$("#qrLive").classList.contains("on")) FX.A("tabSwitch", sec);
    if (s === "pick" && !revealed.pick) { revealed.pick = 1; FX.A("revealBalls", $("#fixedPicks")); }
    if (s === "mine" && !revealed.mine) { revealed.mine = 1; setTimeout(() => loadZX(), 300); } /* QR 인식 엔진 미리 받기 */
  });
  if ($("#s-pick").classList.contains("on") && !revealed.pick) { revealed.pick = 1; FX.A("revealBalls", $("#fixedPicks")); }
  if ($("#s-mine").classList.contains("on")) setTimeout(() => loadZX(), 300);
})();
</script>
</body>
</html>

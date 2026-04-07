const API = "http://127.0.0.1:5000/api";

let lastData        = [];
let selectedAlertId = null;
let sessionCount    = 0;

// Session stats
const sessionStats = {
  smart:    { avgAckTimes: [], escalations: 0, slaBreaches: 0, resolved: 0, snapshots: 0 },
  baseline: { avgAckTimes: [], escalations: 0, slaBreaches: 0, resolved: 0, snapshots: 0 }
};

const sessionHistory = [];
const riskHistory      = [];
const MAX_RISK_HISTORY = 20;

let priorityChart, statusChart, workloadChart, comparisonChart, riskTrendChart;

let lastCriticalCount = 0;
let lastBreachCount   = 0;
const audioCtx = typeof AudioContext !== "undefined"
  ? new AudioContext()
  : typeof webkitAudioContext !== "undefined"
  ? new webkitAudioContext()
  : null;

// Patient map — fully dynamic
const alertPatientMap = {};

function getPatient(alertId) {
  if (!alertPatientMap[alertId]) {
    const num    = Object.keys(alertPatientMap).length + 1;
    const padded = String(num).padStart(2, "0");
    const floor  = Math.floor((num - 1) / 10) + 1;
    const room   = `${floor}0${((num - 1) % 10) + 1}${["A","B","C"][(num - 1) % 3]}`;
    alertPatientMap[alertId] = { name: `Patient ${padded}`, room };
  }
  return alertPatientMap[alertId];
}

let darkMode = false;

// ── Helpers ──────────────────────────────────────────────────────────────────

function formatSeconds(sec) {
  if (sec === null || sec === undefined) return "—";
  const s    = Math.abs(parseInt(sec, 10));
  const m    = Math.floor(s / 60);
  const r    = s % 60;
  const sign = sec < 0 ? "-" : "";
  return `${sign}${m}m ${r}s`;
}

function escLevelLabel(level) {
  if (level === 0) return "L0";
  if (level === 1) return "L1";
  return "L2";
}

function statusBadge(status, alert) {
  let label = status;
  if (alert?.audit?.some(e => e.event === "AUTO_RESOLVED"))          label = "Auto Resolved";
  else if (alert?.audit?.some(e => e.event === "AUTO_ACKNOWLEDGED")) label = "Auto Ack";
  const cls =
    status === "New"          ? "badge new" :
    status === "Acknowledged" ? "badge ack" :
    status === "Resolved"     ? "badge res" : "badge";
  return `<span class="${cls}">${label}</span>`;
}

function priorityOrder(p) {
  return { Critical: 0, High: 1, Medium: 2, Low: 3 }[p] ?? 99;
}

// ── Dark Mode ────────────────────────────────────────────────────────────────

function toggleDarkMode() {
  darkMode = !darkMode;
  document.body.classList.toggle("dark", darkMode);
  const btn = document.getElementById("darkBtn");
  if (btn) btn.textContent = darkMode ? "☀️ Light Mode" : "🌙 Dark Mode";
}

// ── Sound Alerts ─────────────────────────────────────────────────────────────

function playBeep(frequency, duration, type = "sine") {
  if (!audioCtx) return;
  try {
    const osc  = audioCtx.createOscillator();
    const gain = audioCtx.createGain();
    osc.connect(gain);
    gain.connect(audioCtx.destination);
    osc.type = type;
    osc.frequency.setValueAtTime(frequency, audioCtx.currentTime);
    gain.gain.setValueAtTime(0.3, audioCtx.currentTime);
    gain.gain.exponentialRampToValueAtTime(0.001, audioCtx.currentTime + duration);
    osc.start(audioCtx.currentTime);
    osc.stop(audioCtx.currentTime + duration);
  } catch(e) {}
}

function playCriticalAlert() {
  playBeep(880, 0.2, "square");
  setTimeout(() => playBeep(880, 0.2, "square"), 250);
  setTimeout(() => playBeep(1100, 0.4, "square"), 500);
}

function playBreachAlert() {
  playBeep(660, 0.3, "sawtooth");
  setTimeout(() => playBeep(440, 0.5, "sawtooth"), 350);
}

function checkSoundAlerts(data) {
  const criticalNew = data.filter(a => a.priority === "Critical" && a.status === "New").length;
  const breaching   = data.filter(a =>
    a.seconds_to_breach !== undefined && a.seconds_to_breach < 0 && a.status === "New"
  ).length;
  if (criticalNew > lastCriticalCount) playCriticalAlert();
  if (breaching   > lastBreachCount)   playBreachAlert();
  lastCriticalCount = criticalNew;
  lastBreachCount   = breaching;
}

// ── Breach Banner ─────────────────────────────────────────────────────────────

function updateBreachBanner(data) {
  const breached = data.filter(a =>
    a.seconds_to_breach !== undefined && a.seconds_to_breach < 0 && a.status === "New"
  ).length;
  const banner = document.getElementById("breachBanner");
  if (!banner) return;
  if (breached > 0) {
    banner.textContent = `⚠️ SLA BREACH — ${breached} alert(s) have exceeded their response time!`;
    banner.classList.remove("hidden");
  } else {
    banner.classList.add("hidden");
  }
}

// ── Tab Title ────────────────────────────────────────────────────────────────

function updateTabTitle(data) {
  const criticalOpen = data.filter(a => a.priority === "Critical" && a.status !== "Resolved").length;
  document.title = criticalOpen > 0
    ? `(${criticalOpen} CRITICAL) Real-Time Alert Dashboard`
    : "Real-Time Alert Dashboard";
}

// ── CSV Export ────────────────────────────────────────────────────────────────

function exportCSV() {
  if (lastData.length === 0) { alert("No alerts to export."); return; }
  const headers = [
    "ID","Type","Priority","NEWS2 Score","Status","Patient","Room",
    "Assigned To","Escalation Level","Risk Score",
    "Respiratory Rate","Oxygen Saturation","Systolic BP",
    "Heart Rate","Temperature","Consciousness","On Oxygen",
    "Time Open (s)","SLA Seconds","Seconds To Breach",
    "Created At","Acknowledged At","Resolved At"
  ];
  const rows = lastData.map(a => {
    const p = getPatient(a.id);
    return [
      a.id, a.type, a.priority, a.news2_score ?? "—", a.status,
      p.name, p.room,
      a.assigned_to,
      a.escalation_level  ?? 0,
      a.risk_score        ?? 0,
      a.vitals?.respiratory_rate  ?? "—",
      a.vitals?.oxygen_saturation ?? "—",
      a.vitals?.systolic_bp       ?? "—",
      a.vitals?.heart_rate        ?? "—",
      a.vitals?.temperature       ?? "—",
      a.vitals?.consciousness     ?? "Alert",
      a.vitals?.on_oxygen         ? "Yes" : "No",
      a.seconds_open      ?? 0,
      a.sla_seconds       ?? 0,
      a.seconds_to_breach ?? 0,
      a.created_at        ?? "",
      a.acknowledged_at   ?? "",
      a.resolved_at       ?? ""
    ];
  });
  const csv  = [headers, ...rows].map(r => r.map(v => `"${v}"`).join(",")).join("\n");
  const blob = new Blob([csv], { type: "text/csv" });
  const url  = URL.createObjectURL(blob);
  const a    = document.createElement("a");
  a.href     = url;
  a.download = `alerts_${new Date().toISOString().slice(0,19).replace(/:/g,"-")}.csv`;
  a.click();
  URL.revokeObjectURL(url);
}

// ── System Tests ──────────────────────────────────────────────────────────────

async function runAllTests() {
  const logBody  = document.getElementById("testLogBody");
  const summary  = document.getElementById("testSummary");
  if (logBody) logBody.innerHTML = `<p class="muted" style="text-align:center;padding:12px;">Running tests...</p>`;

  const results = [];

  // T01 — API connectivity
  try {
    const res = await fetch(`${API}/alerts`);
    results.push({ id:"T01", name:"API connectivity", desc:"GET /api/alerts returns a valid response", pass:res.ok, detail: res.ok ? `HTTP ${res.status} OK` : `HTTP ${res.status} error` });
  } catch(e) {
    results.push({ id:"T01", name:"API connectivity", desc:"GET /api/alerts returns a valid response", pass:false, detail:"Connection refused — is Flask running?" });
  }

  // T02 — Alert generation
  try {
    await fetch(`${API}/reset`, { method:"POST" });
    await fetch(`${API}/generate`, { method:"POST" });
    const res  = await fetch(`${API}/alerts`);
    const data = await res.json();
    const pass = Array.isArray(data) && data.length === 5;
    results.push({ id:"T02", name:"Alert generation", desc:"Generating alerts creates exactly 5 new alerts", pass, detail: pass ? "5 alerts created successfully" : `Expected 5, got ${data.length}` });
  } catch(e) {
    results.push({ id:"T02", name:"Alert generation", desc:"Generating alerts creates exactly 5 new alerts", pass:false, detail:e.message });
  }

  // T03 — Alert has required fields
  try {
    const res  = await fetch(`${API}/alerts`);
    const data = await res.json();
    const a    = data[0];
    const required = ["id","type","priority","status","assigned_to","created_at","risk_score","news2_score","vitals"];
    const missing  = required.filter(f => !(f in a));
    const pass     = missing.length === 0;
    results.push({ id:"T03", name:"Alert data structure", desc:"Each alert contains all required fields including NEWS2 score and vitals", pass, detail: pass ? "All required fields present" : `Missing: ${missing.join(", ")}` });
  } catch(e) {
    results.push({ id:"T03", name:"Alert data structure", desc:"Each alert contains all required fields", pass:false, detail:e.message });
  }

  // T04 — NEWS2 score is present and valid
  try {
    const res  = await fetch(`${API}/alerts`);
    const data = await res.json();
    const allValid = data.every(a => typeof a.news2_score === "number" && a.news2_score >= 0);
    results.push({ id:"T04", name:"NEWS2 score calculation", desc:"All alerts have a valid non-negative NEWS2 score", pass:allValid, detail: allValid ? "All NEWS2 scores valid" : "One or more alerts have invalid NEWS2 score" });
  } catch(e) {
    results.push({ id:"T04", name:"NEWS2 score calculation", desc:"All alerts have a valid non-negative NEWS2 score", pass:false, detail:e.message });
  }

  // T05 — Critical alerts have high NEWS2 scores
  try {
    const res      = await fetch(`${API}/alerts`);
    const data     = await res.json();
    const critical = data.filter(a => a.priority === "Critical");
    const allHigh  = critical.every(a => a.news2_score >= 7);
    const pass     = critical.length === 0 || allHigh;
    results.push({ id:"T05", name:"NEWS2 Critical threshold", desc:"Critical alerts have NEWS2 score ≥ 7 (RCP 2017 threshold)", pass, detail: pass ? `All ${critical.length} Critical alerts have NEWS2 ≥ 7` : "Some Critical alerts have NEWS2 < 7" });
  } catch(e) {
    results.push({ id:"T05", name:"NEWS2 Critical threshold", desc:"Critical alerts have NEWS2 score ≥ 7", pass:false, detail:e.message });
  }

  // T06 — Acknowledge works
  try {
    const res   = await fetch(`${API}/alerts`);
    const data  = await res.json();
    const first = data.find(a => a.status === "New");
    if (!first) throw new Error("No New alerts to acknowledge");
    const ackRes  = await fetch(`${API}/alerts/${first.id}/ack`, { method:"POST" });
    const ackData = await ackRes.json();
    const pass    = ackData?.alert?.status === "Acknowledged";
    results.push({ id:"T06", name:"Acknowledge alert", desc:"Acknowledging an alert changes its status to Acknowledged", pass, detail: pass ? `Alert ${first.id} acknowledged successfully` : `Status was: ${ackData?.alert?.status}` });
  } catch(e) {
    results.push({ id:"T06", name:"Acknowledge alert", desc:"Acknowledging an alert changes status to Acknowledged", pass:false, detail:e.message });
  }

  // T07 — Resolve works
  try {
    const res   = await fetch(`${API}/alerts`);
    const data  = await res.json();
    const first = data.find(a => a.status !== "Resolved");
    if (!first) throw new Error("No unresolved alerts");
    const resRes  = await fetch(`${API}/alerts/${first.id}/resolve`, { method:"POST" });
    const resData = await resRes.json();
    const pass    = resData?.alert?.status === "Resolved";
    results.push({ id:"T07", name:"Resolve alert", desc:"Resolving an alert changes its status to Resolved", pass, detail: pass ? `Alert ${first.id} resolved successfully` : `Status was: ${resData?.alert?.status}` });
  } catch(e) {
    results.push({ id:"T07", name:"Resolve alert", desc:"Resolving an alert changes status to Resolved", pass:false, detail:e.message });
  }

  // T08 — Priority assignment valid
  try {
    const res  = await fetch(`${API}/alerts`);
    const data = await res.json();
    const valid = ["Critical","High","Medium","Low"];
    const allValid = data.every(a => valid.includes(a.priority));
    results.push({ id:"T08", name:"Priority assignment", desc:"All alerts have a valid priority level", pass:allValid, detail: allValid ? "All priorities valid" : "One or more alerts have invalid priority" });
  } catch(e) {
    results.push({ id:"T08", name:"Priority assignment", desc:"All alerts have a valid priority level", pass:false, detail:e.message });
  }

  // T09 — Smart load balancing
  try {
    await fetch(`${API}/mode`, { method:"POST", headers:{"Content-Type":"application/json"}, body:JSON.stringify({mode:"smart"}) });
    await fetch(`${API}/reset`, { method:"POST" });
    for (let i=0; i<3; i++) await fetch(`${API}/generate`, { method:"POST" });
    const res  = await fetch(`${API}/alerts`);
    const data = await res.json();
    const assignments = [...new Set(data.map(a => a.assigned_to))];
    const pass = assignments.length > 1;
    results.push({ id:"T09", name:"Smart load balancing", desc:"Smart mode distributes alerts across multiple nurses", pass, detail: pass ? `Alerts distributed across: ${assignments.join(", ")}` : `All alerts assigned to: ${assignments[0]} only` });
  } catch(e) {
    results.push({ id:"T09", name:"Smart load balancing", desc:"Smart mode distributes alerts across multiple nurses", pass:false, detail:e.message });
  }

  // T10 — Reset clears alerts
  try {
    await fetch(`${API}/reset`, { method:"POST" });
    const res  = await fetch(`${API}/alerts`);
    const data = await res.json();
    const pass = Array.isArray(data) && data.length === 0;
    results.push({ id:"T10", name:"Reset functionality", desc:"Resetting clears all alerts from the system", pass, detail: pass ? "All alerts cleared successfully" : `${data.length} alerts remaining after reset` });
  } catch(e) {
    results.push({ id:"T10", name:"Reset functionality", desc:"Resetting clears all alerts from the system", pass:false, detail:e.message });
  }

  // Render results
  const passed = results.filter(r => r.pass).length;
  const failed = results.filter(r => !r.pass).length;

  if (summary) {
    summary.textContent = `${passed}/${results.length} passed`;
    summary.className   = `test-summary${failed > 0 ? " has-fails" : ""}`;
  }

  if (logBody) {
    logBody.innerHTML = `
      <table class="test-table">
        <thead>
          <tr><th>ID</th><th>Test Name</th><th>Description</th><th>Result</th><th>Detail</th></tr>
        </thead>
        <tbody>
          ${results.map(r => `
            <tr>
              <td>${r.id}</td>
              <td><b>${r.name}</b></td>
              <td>${r.desc}</td>
              <td class="${r.pass ? "test-pass" : "test-fail"}">${r.pass ? "✔ PASS" : "✘ FAIL"}</td>
              <td class="muted">${r.detail}</td>
            </tr>
          `).join("")}
        </tbody>
      </table>
    `;
  }

  loadAlerts();
}

// ── Session History ───────────────────────────────────────────────────────────

function saveSessionSnapshot(mode) {
  const s      = sessionStats[mode] || sessionStats.smart;
  const avgAck = s.avgAckTimes.length
    ? Math.round(s.avgAckTimes.reduce((a,b)=>a+b,0) / s.avgAckTimes.length) : 0;
  sessionCount++;
  sessionHistory.push({
    session:sessionCount, mode,
    time:new Date().toLocaleTimeString(),
    generated:lastData.length,
    avgAck:avgAck+"s",
    breaches:s.slaBreaches,
    escalations:s.escalations,
    resolved:s.resolved
  });
  renderSessionHistory();
}

function renderSessionHistory() {
  const tbody = document.getElementById("sessionHistoryBody");
  if (!tbody) return;
  if (sessionHistory.length === 0) {
    tbody.innerHTML = `<tr><td colspan="8" class="muted" style="text-align:center;padding:16px;">No sessions recorded yet.</td></tr>`;
    return;
  }
  tbody.innerHTML = sessionHistory.map(s => `
    <tr>
      <td><b>#${s.session}</b></td>
      <td><span class="mode-badge ${s.mode==="baseline"?"baseline":""}" style="font-size:11px;padding:3px 10px;">${s.mode}</span></td>
      <td>${s.time}</td>
      <td>${s.generated}</td>
      <td>${s.avgAck}</td>
      <td>${s.breaches}</td>
      <td>${s.escalations}</td>
      <td>${s.resolved}</td>
    </tr>
  `).join("");
}

function clearSessionHistory() {
  sessionHistory.length = 0;
  sessionCount = 0;
  renderSessionHistory();
}

// ── Sorting & Filtering ──────────────────────────────────────────────────────

function sortAlerts(data) {
  const sortBy = document.getElementById("sortBy")?.value || "risk";
  const copy   = [...data];
  if (sortBy === "risk") {
    copy.sort((a,b) => {
      const r = (b.risk_score??0)-(a.risk_score??0);
      return r!==0 ? r : (a.seconds_to_breach??999999)-(b.seconds_to_breach??999999);
    });
    return copy;
  }
  if (sortBy === "breach") return copy.sort((a,b)=>(a.seconds_to_breach??999999)-(b.seconds_to_breach??999999));
  if (sortBy === "open")   return copy.sort((a,b)=>(b.seconds_open??0)-(a.seconds_open??0));
  return copy.sort((a,b)=>priorityOrder(a.priority)-priorityOrder(b.priority));
}

function filterAlerts(data) {
  const filterBy   = document.getElementById("filterBy")?.value || "all";
  const searchText = document.getElementById("searchBox")?.value.toLowerCase().trim() || "";
  let   filtered   = [...data];
  if      (filterBy==="unresolved") filtered=filtered.filter(a=>a.status!=="Resolved");
  else if (filterBy==="escalated")  filtered=filtered.filter(a=>(a.escalation_level??0)>0);
  else if (filterBy!=="all")        filtered=filtered.filter(a=>a.priority===filterBy);
  if (searchText) filtered=filtered.filter(a=>a.type.toLowerCase().includes(searchText));
  return filtered;
}

// ── Summary Cards ────────────────────────────────────────────────────────────

function updateCards(data) {
  const open      = data.filter(a=>a.status!=="Resolved");
  const critical  = open.filter(a=>a.priority==="Critical");
  const escalated = open.filter(a=>(a.escalation_level??0)>0);

  document.getElementById("cardOpen").innerText      = open.length;
  document.getElementById("cardCritical").innerText  = critical.length;
  document.getElementById("cardEscalated").innerText = escalated.length;

  const acked = data.filter(a=>a.acknowledged_at);
  if (acked.length===0) {
    document.getElementById("cardAvgAck").innerText = "—";
  } else {
    let total=0, count=0;
    acked.forEach(a=>{
      try { total+=Math.max(0,(new Date(a.acknowledged_at)-new Date(a.created_at))/1000); count++; } catch(e){}
    });
    const avg = count ? Math.round(total/count) : null;
    document.getElementById("cardAvgAck").innerText = avg===null ? "—" : formatSeconds(avg);
  }

  const counts = {
    Critical: data.filter(a=>a.priority==="Critical").length,
    High:     data.filter(a=>a.priority==="High").length,
    Medium:   data.filter(a=>a.priority==="Medium").length,
    Low:      data.filter(a=>a.priority==="Low").length
  };
  document.getElementById("priorityStats").innerText =
    `C:${counts.Critical} | H:${counts.High} | M:${counts.Medium} | L:${counts.Low}`;
}

// ── Auto Status ──────────────────────────────────────────────────────────────

async function loadAutoStatus() {
  try {
    const res  = await fetch(`${API}/auto/status`);
    const data = await res.json();
    document.getElementById("cardAutoMode").innerText      = data.auto_mode ? "ON" : "OFF";
    document.getElementById("cardAutoGenerated").innerText = data.stats.generated          ?? 0;
    document.getElementById("cardAutoAck").innerText       = data.stats.auto_acknowledged  ?? 0;
    document.getElementById("cardAutoResolved").innerText  = data.stats.auto_resolved      ?? 0;
  } catch(err) {}
}

// ── Details Panel ────────────────────────────────────────────────────────────

function renderDetails(alert) {
  if (!alert) {
    document.getElementById("detailsBody").innerHTML =
      `<p class="muted">Click <b>Details</b> on an alert to see the timeline.</p>`;
    return;
  }

  const patient = getPatient(alert.id);
  const audit   = Array.isArray(alert.audit) ? alert.audit : [];
  const vitals  = alert.vitals || {};

  document.getElementById("detailsBody").innerHTML = `
    <div class="detailsHeader">
      <div><b>${alert.id}</b> — ${alert.type}</div>
      <div class="muted">Patient: <b>${patient.name}</b> · Room: <b>${patient.room}</b></div>
      <div class="muted">Priority: <b>${alert.priority}</b> · Risk Score: <b>${alert.risk_score ?? "—"}</b></div>
    </div>

    <div class="detailsSection">
      <div><b>Status:</b> ${statusBadge(alert.status, alert)}</div>
      <div><b>Assigned:</b> ${alert.assigned_to}</div>
      <div><b>Escalation Level:</b> ${escLevelLabel(alert.escalation_level ?? 0)}</div>
      <div><b>Time Open:</b> ${formatSeconds(alert.seconds_open ?? 0)}</div>
      <div><b>Escalates In:</b> ${
        (alert.seconds_to_breach ?? 0) < 0
          ? `⚠️ Breached (${formatSeconds(alert.seconds_to_breach)})`
          : formatSeconds(alert.seconds_to_breach ?? 0)
      }</div>
    </div>

    <div class="detailsSection">
      <div><b>NEWS2 Score: ${alert.news2_score ?? "—"}</b></div>
      <div class="muted" style="font-size:11px;margin-bottom:6px;">
        Based on NHS NEWS2 scoring system — Royal College of Physicians (2017)
      </div>
      <ul class="miniList">
        <li>Respiratory Rate: <b>${vitals.respiratory_rate ?? "—"} breaths/min</b></li>
        <li>Oxygen Saturation: <b>${vitals.oxygen_saturation ?? "—"}%</b></li>
        <li>Systolic BP: <b>${vitals.systolic_bp ?? "—"} mmHg</b></li>
        <li>Heart Rate: <b>${vitals.heart_rate ?? "—"} bpm</b></li>
        <li>Temperature: <b>${vitals.temperature ?? "—"}°C</b></li>
        <li>Consciousness: <b>${vitals.consciousness ?? "Alert"}</b></li>
        <li>On Oxygen: <b>${vitals.on_oxygen ? "Yes (+2 pts)" : "No"}</b></li>
      </ul>
    </div>

    <div class="detailsSection">
      <div><b>Timeline (Audit Log)</b></div>
      ${audit.length ? `
        <ul class="timeline">
          ${audit.map(x => `<li>
            <span class="muted">${x.at}</span> — <b>${x.event}</b>
            ${x.level !== undefined ? ` (L${x.level})` : ""}
            ${x.assigned_to ? ` → ${x.assigned_to}` : ""}
            ${x.by ? ` → ${x.by}` : ""}
            ${x.news2_score !== undefined ? ` · NEWS2: ${x.news2_score}` : ""}
          </li>`).join("")}
        </ul>
      ` : `<p class="muted">No events recorded.</p>`}
    </div>
  `;
}

function findSelected() {
  if (!selectedAlertId) return null;
  return lastData.find(a => a.id === selectedAlertId) || null;
}

// ── Main Load ────────────────────────────────────────────────────────────────

async function loadAlerts() {
  const res  = await fetch(`${API}/alerts`);
  const data = await res.json();

  lastData = data;
  updateCards(data);
  loadAutoStatus();
  checkSoundAlerts(data);
  updateBreachBanner(data);
  updateTabTitle(data);

  const filtered = filterAlerts(data);
  const sorted   = sortAlerts(filtered);
  const table    = document.getElementById("alertTable");
  table.innerHTML = "";

  sorted.forEach(a => {
    const patient   = getPatient(a.id);
    const breaching = (a.seconds_to_breach !== undefined && a.seconds_to_breach <= 30 && a.status === "New");
    const escalated = (a.escalation_level ?? 0) > 0;
    const resolved  = a.status === "Resolved";
    const highRisk  = (a.risk_score ?? 0) > 120;

    const rowClass = [
      a.priority,
      breaching ? "breaching" : "",
      escalated ? "escalated" : "",
      resolved  ? "resolved"  : "",
      highRisk  ? "highrisk"  : "",
      selectedAlertId === a.id ? "selected" : ""
    ].join(" ").trim();

    let actions = "";
    if (a.status !== "Resolved") {
      actions += `<button onclick="acknowledgeAlert('${a.id}')">Acknowledge</button>`;
      actions += `<button onclick="resolveAlert('${a.id}')">Resolve</button>`;
    }
    actions += `<button onclick="showDetails('${a.id}')">Details</button>`;

    table.innerHTML += `
      <tr class="${rowClass}">
        <td>${a.priority}</td>
        <td>${a.type}</td>
        <td>${patient.name}</td>
        <td>${patient.room}</td>
        <td>${statusBadge(a.status, a)}</td>
        <td>${a.assigned_to}</td>
        <td>${escLevelLabel(a.escalation_level ?? 0)}</td>
        <td><b>${a.risk_score ?? "—"}</b></td>
        <td>${a.news2_score ?? "—"}</td>
        <td>${formatSeconds(a.seconds_open ?? 0)}</td>
        <td class="${(a.seconds_to_breach ?? 999999) < 0 ? "late" : ""}">
          ${(a.seconds_to_breach ?? 0) < 0
            ? `⚠️ Breached (${formatSeconds(a.seconds_to_breach)})`
            : formatSeconds(a.seconds_to_breach)
          }
        </td>
        <td class="actions">${actions}</td>
      </tr>
    `;
  });

  renderDetails(findSelected());

  try {
    const modeRes  = await fetch(`${API}/mode`);
    const modeData = await modeRes.json();
    const sel      = document.getElementById("modeSelect");
    if (sel) sel.value = modeData.mode;
    updateAnalytics(data, modeData.mode);
  } catch(e) {
    updateAnalytics(data, "smart");
  }
}

// ── Actions ──────────────────────────────────────────────────────────────────

async function generateAlerts() {
  await fetch(`${API}/generate`, { method:"POST" });
  loadAlerts();
}

async function acknowledgeAlert(id) {
  await fetch(`${API}/alerts/${id}/ack`, { method:"POST" });
  loadAlerts();
}

async function resolveAlert(id) {
  await fetch(`${API}/alerts/${id}/resolve`, { method:"POST" });
  loadAlerts();
}

async function startAutoMode() {
  await fetch(`${API}/auto/start`, { method:"POST" });
  loadAlerts();
}

async function stopAutoMode() {
  await fetch(`${API}/auto/stop`, { method:"POST" });
  loadAlerts();
}

function showDetails(id) {
  selectedAlertId = id;
  renderDetails(findSelected());
  loadAlerts();
}

async function resetAlerts() {
  try {
    const modeRes  = await fetch(`${API}/mode`);
    const modeData = await modeRes.json();
    if (lastData.length > 0) saveSessionSnapshot(modeData.mode);
  } catch(e) {}

  await fetch(`${API}/reset`, { method:"POST" });
  selectedAlertId    = null;
  riskHistory.length = 0;
  lastCriticalCount  = 0;
  lastBreachCount    = 0;
  Object.keys(alertPatientMap).forEach(k => delete alertPatientMap[k]);
  sessionStats.smart    = { avgAckTimes:[], escalations:0, slaBreaches:0, resolved:0, snapshots:0 };
  sessionStats.baseline = { avgAckTimes:[], escalations:0, slaBreaches:0, resolved:0, snapshots:0 };
  loadAlerts();
}

async function switchMode(mode) {
  await fetch(`${API}/mode`, {
    method:"POST",
    headers:{"Content-Type":"application/json"},
    body:JSON.stringify({mode})
  });
  loadAlerts();
}

// ── Charts ───────────────────────────────────────────────────────────────────

function initCharts() {
  if (typeof Chart === "undefined") return;

  priorityChart = new Chart(document.getElementById("priorityChart"), {
    type:"doughnut",
    data:{ labels:["Critical","High","Medium","Low"], datasets:[{ data:[0,0,0,0], backgroundColor:["#ff4d4d","#ff9900","#ffe066","#66cc66"], borderWidth:2, borderColor:"#fff" }] },
    options:{ responsive:true, maintainAspectRatio:false, plugins:{legend:{display:false}}, cutout:"60%" }
  });

  statusChart = new Chart(document.getElementById("statusChart"), {
    type:"doughnut",
    data:{ labels:["New","Acknowledged","Resolved"], datasets:[{ data:[0,0,0], backgroundColor:["#64b5f6","#ffb74d","#81c784"], borderWidth:2, borderColor:"#fff" }] },
    options:{ responsive:true, maintainAspectRatio:false, plugins:{legend:{display:false}}, cutout:"60%" }
  });

  workloadChart = new Chart(document.getElementById("workloadChart"), {
    type:"bar",
    data:{ labels:["Nurse A","Nurse B","Senior Nurse","Duty Manager"], datasets:[{ label:"Active alerts", data:[0,0,0,0], backgroundColor:["#64b5f6","#81c784","#ffb74d","#ef9a9a"], borderRadius:4 }] },
    options:{ responsive:true, maintainAspectRatio:false, plugins:{legend:{display:false}}, scales:{y:{beginAtZero:true, ticks:{stepSize:1}}} }
  });

  comparisonChart = new Chart(document.getElementById("comparisonChart"), {
    type:"bar",
    data:{ labels:["Avg Ack (s)","SLA Breaches","Escalations","Resolved"], datasets:[
      { label:"Smart",    data:[0,0,0,0], backgroundColor:"#1a73e8", borderRadius:4 },
      { label:"Baseline", data:[0,0,0,0], backgroundColor:"#aaa",    borderRadius:4 }
    ]},
    options:{ responsive:true, maintainAspectRatio:false, plugins:{legend:{display:true, position:"top"}}, scales:{y:{beginAtZero:true}} }
  });

  riskTrendChart = new Chart(document.getElementById("riskTrendChart"), {
    type:"line",
    data:{ labels:[], datasets:[
      { label:"Max Risk", data:[], borderColor:"#ff4d4d", backgroundColor:"rgba(255,77,77,0.08)",    tension:0.4, fill:true, pointRadius:2 },
      { label:"Avg Risk", data:[], borderColor:"#1a73e8", backgroundColor:"rgba(26,115,232,0.08)", tension:0.4, fill:true, pointRadius:2 }
    ]},
    options:{ responsive:true, maintainAspectRatio:false, plugins:{legend:{display:true, position:"top"}}, scales:{y:{beginAtZero:true}, x:{ticks:{autoSkip:true, maxTicksLimit:8}}} }
  });
}

function buildLegend(id, labels, colors, data) {
  const el = document.getElementById(id);
  if (!el) return;
  const total = data.reduce((a,b)=>a+b,0)||1;
  el.innerHTML = labels.map((label,i)=>`
    <span><span class="chart-legend-dot" style="background:${colors[i]}"></span>
    ${label}: <b>${data[i]}</b> (${Math.round((data[i]/total)*100)}%)</span>
  `).join("");
}

function updateAnalytics(allAlerts, currentMode) {
  if (!priorityChart) return;

  const pData = ["Critical","High","Medium","Low"].map(p=>allAlerts.filter(a=>a.priority===p).length);
  priorityChart.data.datasets[0].data = pData;
  priorityChart.update("none");
  buildLegend("priorityLegend",["Critical","High","Medium","Low"],["#ff4d4d","#ff9900","#ffe066","#66cc66"],pData);

  const sData = ["New","Acknowledged","Resolved"].map(s=>allAlerts.filter(a=>a.status===s).length);
  statusChart.data.datasets[0].data = sData;
  statusChart.update("none");
  buildLegend("statusLegend",["New","Acknowledged","Resolved"],["#64b5f6","#ffb74d","#81c784"],sData);

  workloadChart.data.datasets[0].data = ["S01","S02","S03","M01"].map(id=>
    allAlerts.filter(a=>a.assigned_to===id && a.status!=="Resolved").length
  );
  workloadChart.update("none");

  const mode   = (currentMode||"smart").toLowerCase();
  const bucket = sessionStats[mode]||sessionStats.smart;
  bucket.snapshots++;
  bucket.escalations = allAlerts.filter(a=>(a.escalation_level||0)>0).length;
  bucket.slaBreaches = allAlerts.filter(a=>a.seconds_to_breach!==undefined && a.seconds_to_breach<0 && a.status==="New").length;
  bucket.resolved    = allAlerts.filter(a=>a.status==="Resolved").length;

  const ackedAlerts = allAlerts.filter(a=>a.acknowledged_at && a.created_at);
  if (ackedAlerts.length>0) {
    let total=0;
    ackedAlerts.forEach(a=>{try{total+=Math.max(0,(new Date(a.acknowledged_at)-new Date(a.created_at))/1000);}catch(e){}});
    bucket.avgAckTimes.push(Math.round(total/ackedAlerts.length));
    if (bucket.avgAckTimes.length>10) bucket.avgAckTimes.shift();
  }

  const smartAvg    = sessionStats.smart.avgAckTimes.length    ? Math.round(sessionStats.smart.avgAckTimes.reduce((a,b)=>a+b,0)    / sessionStats.smart.avgAckTimes.length)    : 0;
  const baselineAvg = sessionStats.baseline.avgAckTimes.length ? Math.round(sessionStats.baseline.avgAckTimes.reduce((a,b)=>a+b,0) / sessionStats.baseline.avgAckTimes.length) : 0;

  comparisonChart.data.datasets[0].data = [smartAvg,    sessionStats.smart.slaBreaches,    sessionStats.smart.escalations,    sessionStats.smart.resolved];
  comparisonChart.data.datasets[1].data = [baselineAvg, sessionStats.baseline.slaBreaches, sessionStats.baseline.escalations, sessionStats.baseline.resolved];
  comparisonChart.update("none");

  const active = allAlerts.filter(a=>a.status!=="Resolved");
  if (active.length>0) {
    const scores  = active.map(a=>a.risk_score||0);
    const maxRisk = Math.max(...scores);
    const avgRisk = Math.round(scores.reduce((s,v)=>s+v,0)/scores.length);
    const label   = new Date().toLocaleTimeString([],{hour:"2-digit",minute:"2-digit",second:"2-digit"});
    riskHistory.push({label,maxRisk,avgRisk});
    if (riskHistory.length>MAX_RISK_HISTORY) riskHistory.shift();
    riskTrendChart.data.labels           = riskHistory.map(r=>r.label);
    riskTrendChart.data.datasets[0].data = riskHistory.map(r=>r.maxRisk);
    riskTrendChart.data.datasets[1].data = riskHistory.map(r=>r.avgRisk);
    riskTrendChart.update("none");
  }

  const badge = document.getElementById("analyticsModeBadge");
  if (badge) {
    badge.textContent = "Mode: "+(mode==="smart"?"Smart":"Baseline");
    badge.className   = "mode-badge"+(mode==="baseline"?" baseline":"");
  }

  updateComparisonTable(smartAvg, baselineAvg);
}

function updateComparisonTable(smartAvg, baselineAvg) {
  const tbody = document.getElementById("comparisonTableBody");
  if (!tbody) return;
  const s = sessionStats.smart;
  const b = sessionStats.baseline;
  if (s.snapshots===0 && b.snapshots===0) {
    tbody.innerHTML = `<tr><td colspan="4" class="muted" style="text-align:center;padding:16px;">Switch between modes and generate alerts to populate this table.</td></tr>`;
    return;
  }
  const metrics = [
    { label:"Avg Acknowledgement Time", smartVal:(smartAvg||0)+"s",  baseVal:(baselineAvg||0)+"s", winner:(smartAvg||0)<=(baselineAvg||0)?"smart":"baseline" },
    { label:"SLA Breaches",             smartVal:s.slaBreaches,       baseVal:b.slaBreaches,        winner:s.slaBreaches<=b.slaBreaches?"smart":"baseline" },
    { label:"Escalations",              smartVal:s.escalations,       baseVal:b.escalations,        winner:s.escalations<=b.escalations?"smart":"baseline" },
    { label:"Total Resolved",           smartVal:s.resolved,          baseVal:b.resolved,           winner:s.resolved>=b.resolved?"smart":"baseline" }
  ];
  tbody.innerHTML = metrics.map(m=>{
    const w = m.winner==="smart" ? `<span class="winner-smart">✔ Smart</span>` : m.winner==="baseline" ? `<span class="winner-baseline">✔ Baseline</span>` : `<span class="winner-tie">Tie</span>`;
    return `<tr><td><b>${m.label}</b></td><td>${m.smartVal}</td><td>${m.baseVal}</td><td>${w}</td></tr>`;
  }).join("");
}

// ── Boot ─────────────────────────────────────────────────────────────────────

document.addEventListener("DOMContentLoaded", ()=>{ initCharts(); });

loadAlerts();
setInterval(loadAlerts, 2000);
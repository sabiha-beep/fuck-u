from flask import Flask, jsonify, request
from flask_cors import CORS
from datetime import datetime, timedelta, timezone
import random
import threading
import time

app = Flask(__name__)
CORS(app)

# ── Simulated staff ───────────────────────────────────────────────────────────
staff = [
    {"id": "S01", "name": "Nurse A",       "role": "nurse",   "workload": 0},
    {"id": "S02", "name": "Nurse B",       "role": "nurse",   "workload": 0},
    {"id": "S03", "name": "Senior Nurse",  "role": "senior",  "workload": 0},
    {"id": "M01", "name": "Duty Manager",  "role": "manager", "workload": 0},
]

alerts = []
MODE = "smart"
baseline_index = 0
AUTO_MODE = False
AUTO_GENERATE_SECONDS = 8
auto_stats = {"generated": 0, "auto_acknowledged": 0, "auto_resolved": 0}

# ── SLA rules in seconds ──────────────────────────────────────────────────────
sla_seconds = {
    "Critical": 120,
    "High":     300,
    "Medium":   600,
    "Low":      900
}

# ── Base severity for risk score ──────────────────────────────────────────────
base_severity = {
    "Critical": 60,
    "High":     45,
    "Medium":   25,
    "Low":      10
}

# ── NEWS2 Scoring Algorithm ───────────────────────────────────────────────────
# Source: Royal College of Physicians (2017) National Early Warning Score (NEWS) 2
# https://www.rcp.ac.uk/media/a4ibkkbf/news2-final-report_0_0.pdf

def calculate_news2_score(vitals):
    """
    Calculates NEWS2 score from patient vital signs.
    Based on the official NHS NEWS2 scoring table (RCP, 2017).
    Returns total score and priority classification.
    """
    score = 0

    # 1. Respiratory Rate (breaths per minute)
    rr = vitals["respiratory_rate"]
    if rr <= 8:
        score += 3
    elif 9 <= rr <= 11:
        score += 1
    elif 12 <= rr <= 20:
        score += 0
    elif 21 <= rr <= 24:
        score += 2
    elif rr >= 25:
        score += 3

    # 2. Oxygen Saturation SpO2 Scale 1 (%)
    spo2 = vitals["oxygen_saturation"]
    if spo2 <= 91:
        score += 3
    elif 92 <= spo2 <= 93:
        score += 2
    elif 94 <= spo2 <= 95:
        score += 1
    elif spo2 >= 96:
        score += 0

    # 3. Supplemental Oxygen (+2 if on oxygen)
    if vitals.get("on_oxygen", False):
        score += 2

    # 4. Systolic Blood Pressure (mmHg)
    sbp = vitals["systolic_bp"]
    if sbp <= 90:
        score += 3
    elif 91 <= sbp <= 100:
        score += 2
    elif 101 <= sbp <= 110:
        score += 1
    elif 111 <= sbp <= 219:
        score += 0
    elif sbp >= 220:
        score += 3

    # 5. Heart Rate (beats per minute)
    hr = vitals["heart_rate"]
    if hr <= 40:
        score += 3
    elif 41 <= hr <= 50:
        score += 1
    elif 51 <= hr <= 90:
        score += 0
    elif 91 <= hr <= 110:
        score += 1
    elif 111 <= hr <= 130:
        score += 2
    elif hr >= 131:
        score += 3

    # 6. Temperature (degrees Celsius)
    temp = vitals["temperature"]
    if temp <= 35.0:
        score += 3
    elif 35.1 <= temp <= 36.0:
        score += 1
    elif 36.1 <= temp <= 38.0:
        score += 0
    elif 38.1 <= temp <= 39.0:
        score += 1
    elif temp >= 39.1:
        score += 2

    # 7. Consciousness (ACVPU scale)
    # Alert = 0, New Confusion/Voice/Pain/Unresponsive = 3
    if vitals.get("consciousness", "Alert") != "Alert":
        score += 3

    # ── Map NEWS2 score to priority ──
    # Source: RCP NEWS2 clinical response table
    if score >= 7:
        priority = "Critical"
    elif score >= 5:
        priority = "High"
    elif score >= 3:
        priority = "Medium"
    else:
        priority = "Low"

    return score, priority


def generate_patient_vitals():
    """
    Generates realistic patient vital signs using NEWS2 clinical ranges.
    Randomly assigns a clinical category then generates
    vital signs within that category's ranges.
    This produces a realistic mix of Critical, High, Medium and Low patients.
    Source: RCP NEWS2 scoring table (2017)
    """

    # Randomly pick clinical category with realistic ward distribution
    # In a real ward: most patients are stable (Low/Medium)
    # A smaller proportion are High or Critical
    category = random.choices(
        ["Critical", "High", "Medium", "Low"],
        weights=[10, 20, 30, 40],
        k=1
    )[0]

    if category == "Critical":
        # Dangerously abnormal vital signs — NEWS2 score likely >= 7
        vitals = {
            "respiratory_rate":   random.randint(26, 35),
            "oxygen_saturation":  random.randint(84, 91),
            "systolic_bp":        random.randint(70, 90),
            "heart_rate":         random.randint(131, 155),
            "temperature":        round(random.uniform(39.2, 40.5), 1),
            "consciousness":      random.choice(["Alert", "Alert", "Confused"]),
            "on_oxygen":          random.choice([True, False])
        }

    elif category == "High":
        # Significantly abnormal vital signs — NEWS2 score likely 5-6
        vitals = {
            "respiratory_rate":   random.randint(21, 25),
            "oxygen_saturation":  random.randint(92, 93),
            "systolic_bp":        random.randint(91, 105),
            "heart_rate":         random.randint(111, 130),
            "temperature":        round(random.uniform(38.2, 39.1), 1),
            "consciousness":      "Alert",
            "on_oxygen":          random.choice([True, False])
        }

    elif category == "Medium":
        # Mildly abnormal vital signs — NEWS2 score likely 3-4
        vitals = {
            "respiratory_rate":   random.randint(21, 24),
            "oxygen_saturation":  random.randint(94, 95),
            "systolic_bp":        random.randint(101, 115),
            "heart_rate":         random.randint(91, 112),
            "temperature":        round(random.uniform(38.1, 38.5), 1),
            "consciousness":      "Alert",
            "on_oxygen":          False
        }

    else:  # Low
        # Normal vital signs — NEWS2 score likely 0-2
        vitals = {
            "respiratory_rate":   random.randint(12, 20),
            "oxygen_saturation":  random.randint(96, 100),
            "systolic_bp":        random.randint(111, 160),
            "heart_rate":         random.randint(51, 90),
            "temperature":        round(random.uniform(36.1, 37.9), 1),
            "consciousness":      "Alert",
            "on_oxygen":          False
        }

    return vitals


def get_alert_type_for_priority(priority):
    """
    Maps NEWS2-derived priority to a clinically appropriate alert type.
    Critical patients trigger chest pain or breathing difficulty alerts.
    Lower priority patients trigger less urgent alert types.
    """
    alert_types = {
        "Critical": ["Chest pain", "Breathing difficulty"],
        "High":     ["Fall detected", "Chest pain"],
        "Medium":   ["Medication due", "Fall detected"],
        "Low":      ["Routine check", "Call bell", "Medication due"]
    }
    return random.choice(alert_types[priority])


# ── Helper functions ──────────────────────────────────────────────────────────

def utc_now():
    return datetime.now(timezone.utc)

def to_dt(iso_str):
    return datetime.fromisoformat(iso_str.replace("Z", "+00:00"))

def iso(dt):
    return dt.astimezone(timezone.utc).isoformat().replace("+00:00", "Z")

def assign_staff_smart():
    nurses = [s for s in staff if s["role"] == "nurse"]
    for nurse in nurses:
        nurse["workload"] = sum(
            1 for a in alerts
            if a.get("assigned_to") == nurse["id"]
            and a.get("status") != "Resolved"
        )
    nurses.sort(key=lambda x: x["workload"])
    return nurses[0]["id"] if nurses else "S03"

def assign_staff_baseline():
    global baseline_index
    nurses = [s for s in staff if s["role"] == "nurse"]
    if not nurses:
        return "S03"
    chosen = nurses[baseline_index % len(nurses)]
    baseline_index += 1
    return chosen["id"]

def escalation_target(level):
    if level <= 0: return "S01"
    if level == 1: return "S03"
    return "M01"

def compute_time_pressure(seconds_open, sla):
    if sla <= 0:
        return 0
    ratio = min(max(seconds_open / sla, 0.0), 1.5)
    if ratio <= 1.0:
        return int(ratio * 30)
    return min(40, 30 + int((ratio - 1.0) * 20))

def compute_risk_score(alert, now):
    created      = to_dt(alert["created_at"])
    seconds_open = (now - created).total_seconds()
    pri          = alert["priority"]
    sla          = alert.get("sla_seconds", sla_seconds.get(pri, 600))
    base         = alert.get("base_severity", 20)
    rf_total     = sum(alert.get("risk_factors", {}).values())
    esc_bonus    = alert.get("escalation_level", 0) * 15
    unacked      = 10 if alert.get("status", "New") == "New" else 0
    time_p       = compute_time_pressure(seconds_open, sla)
    return int(base + rf_total + esc_bonus + unacked + time_p)

def ensure_alert_fields(alert):
    if "escalation_level" not in alert:  alert["escalation_level"]  = 0
    if "sla_seconds"      not in alert:  alert["sla_seconds"]       = sla_seconds.get(alert["priority"], 600)
    if "base_severity"    not in alert:  alert["base_severity"]     = base_severity.get(alert["priority"], 20)
    if "risk_factors"     not in alert:  alert["risk_factors"]      = {"night_shift": 0, "patient_risk": 0}
    if "audit"            not in alert:  alert["audit"]             = []
    if "acknowledged_at"  not in alert:  alert["acknowledged_at"]   = None
    if "resolved_at"      not in alert:  alert["resolved_at"]       = None

def maybe_auto_escalate(alert, now):
    ensure_alert_fields(alert)
    if alert["status"] != "New":
        return
    created      = to_dt(alert["created_at"])
    seconds_open = (now - created).total_seconds()
    sla          = alert["sla_seconds"] if MODE == "smart" else 600

    if seconds_open >= sla and alert["escalation_level"] < 2:
        alert["escalation_level"] += 1
        new_owner = escalation_target(alert["escalation_level"])
        alert["assigned_to"] = new_owner
        alert["audit"].append({
            "at": iso(now), "event": "ESCALATED",
            "level": alert["escalation_level"], "assigned_to": new_owner
        })
        pri = alert["priority"]
        alert["sla_seconds"] = 60 if pri == "Critical" else 120 if pri == "High" else 180


# ── Alert creation using NEWS2 ────────────────────────────────────────────────

def create_one_alert():
    now = utc_now()

    # Step 1 — Generate patient vital signs
    vitals = generate_patient_vitals()

    # Step 2 — Calculate NEWS2 score and derive priority
    news2_score, priority = calculate_news2_score(vitals)

    # Step 3 — Get appropriate alert type for this priority
    alert_type = get_alert_type_for_priority(priority)

    # Step 4 — Assign to staff
    assigned = assign_staff_smart() if MODE == "smart" else assign_staff_baseline()

    created_time = now - timedelta(seconds=random.randint(0, 30))

    new_alert = {
        "id":               f"A{len(alerts)+1:03d}",
        "type":             alert_type,
        "priority":         priority,
        "status":           "New",
        "assigned_to":      assigned,
        "created_at":       iso(created_time),
        "sla_seconds":      sla_seconds.get(priority, 600),
        "base_severity":    base_severity.get(priority, 20),
        "escalation_level": 0,
        "news2_score":      news2_score,
        "vitals": {
            "respiratory_rate":  vitals["respiratory_rate"],
            "oxygen_saturation": vitals["oxygen_saturation"],
            "systolic_bp":       vitals["systolic_bp"],
            "heart_rate":        vitals["heart_rate"],
            "temperature":       vitals["temperature"],
            "consciousness":     vitals.get("consciousness", "Alert"),
            "on_oxygen":         vitals.get("on_oxygen", False)
        },
        "risk_factors": {
            "patient_risk": 20 if priority == "Critical" else
                            10 if priority == "High"     else
                            5  if priority == "Medium"   else 0,
            "night_shift":  random.choice([0, 5])
        },
        "acknowledged_at": None,
        "resolved_at":     None,
        "audit": [{
            "at":          iso(now),
            "event":       "CREATED",
            "assigned_to": assigned,
            "news2_score": news2_score
        }],
    }

    alerts.append(new_alert)
    auto_stats["generated"] += 1
    return new_alert


# ── Auto handling ─────────────────────────────────────────────────────────────

def auto_handle_alerts():
    now = utc_now()
    for a in alerts:
        ensure_alert_fields(a)
        if a["status"] == "Resolved":
            continue
        created      = to_dt(a["created_at"])
        seconds_open = (now - created).total_seconds()
        priority     = a["priority"]

        if priority == "Low":
            if a["status"] == "New" and seconds_open >= 5:
                a["status"] = "Acknowledged"
                a["acknowledged_at"] = iso(now)
                a["audit"].append({"at": iso(now), "event": "AUTO_ACKNOWLEDGED", "by": a["assigned_to"]})
                auto_stats["auto_acknowledged"] += 1
            elif a["status"] == "Acknowledged" and seconds_open >= 10:
                a["status"] = "Resolved"
                a["resolved_at"] = iso(now)
                a["audit"].append({"at": iso(now), "event": "AUTO_RESOLVED", "by": a["assigned_to"]})
                auto_stats["auto_resolved"] += 1

        elif priority == "Medium":
            if a["status"] == "New" and seconds_open >= 8:
                a["status"] = "Acknowledged"
                a["acknowledged_at"] = iso(now)
                a["audit"].append({"at": iso(now), "event": "AUTO_ACKNOWLEDGED", "by": a["assigned_to"]})
                auto_stats["auto_acknowledged"] += 1


# ── API Routes ────────────────────────────────────────────────────────────────

@app.get("/api/alerts")
def get_alerts():
    now = utc_now()
    for a in alerts:
        ensure_alert_fields(a)
        maybe_auto_escalate(a, now)
        a["risk_score"]        = compute_risk_score(a, now)
        created                = to_dt(a["created_at"])
        a["seconds_open"]      = int((now - created).total_seconds())
        a["seconds_to_breach"] = int(a["sla_seconds"] - (now - created).total_seconds())

    alerts.sort(key=lambda x: (-x.get("risk_score", 0), x.get("seconds_to_breach", 10**9)))
    return jsonify(alerts)


@app.post("/api/generate")
def generate_alerts():
    for _ in range(5):
        create_one_alert()
    return jsonify({"message": "5 alerts generated!"})


@app.post("/api/alerts/<alert_id>/ack")
def acknowledge(alert_id):
    now = utc_now()
    for a in alerts:
        if a["id"] == alert_id:
            ensure_alert_fields(a)
            if a["status"] == "Resolved":
                return jsonify({"error": "Already resolved"}), 400
            a["status"]          = "Acknowledged"
            a["acknowledged_at"] = iso(now)
            a["audit"].append({"at": iso(now), "event": "ACKNOWLEDGED", "by": a["assigned_to"]})
            return jsonify({"message": "Acknowledged", "alert": a})
    return jsonify({"error": "Alert not found"}), 404


@app.post("/api/alerts/<alert_id>/resolve")
def resolve(alert_id):
    now = utc_now()
    for a in alerts:
        if a["id"] == alert_id:
            ensure_alert_fields(a)
            a["status"]      = "Resolved"
            a["resolved_at"] = iso(now)
            a["audit"].append({"at": iso(now), "event": "RESOLVED", "by": a["assigned_to"]})
            return jsonify({"message": "Resolved", "alert": a})
    return jsonify({"error": "Alert not found"}), 404


@app.get("/api/mode")
def get_mode():
    return jsonify({"mode": MODE})


@app.post("/api/mode")
def set_mode():
    global MODE
    data = request.get_json() or {}
    mode = data.get("mode", "").lower()
    if mode not in ["smart", "baseline"]:
        return jsonify({"error": "mode must be 'smart' or 'baseline'"}), 400
    MODE = mode
    return jsonify({"mode": MODE})


@app.get("/api/auto/status")
def auto_status():
    return jsonify({
        "auto_mode":        AUTO_MODE,
        "interval_seconds": AUTO_GENERATE_SECONDS,
        "stats":            auto_stats
    })


@app.post("/api/auto/start")
def start_auto_mode():
    global AUTO_MODE
    AUTO_MODE = True
    return jsonify({"message": "Auto mode started", "auto_mode": AUTO_MODE})


@app.post("/api/auto/stop")
def stop_auto_mode():
    global AUTO_MODE
    AUTO_MODE = False
    return jsonify({"message": "Auto mode stopped", "auto_mode": AUTO_MODE})


@app.get("/api/stats")
def get_stats():
    total     = len(alerts)
    open_     = sum(1 for a in alerts if a["status"] != "Resolved")
    critical  = sum(1 for a in alerts if a["priority"] == "Critical" and a["status"] != "Resolved")
    breached  = sum(1 for a in alerts if a.get("seconds_to_breach", 1) < 0 and a["status"] == "New")
    escalated = sum(1 for a in alerts if a.get("escalation_level", 0) > 0)
    news2_avg = round(sum(a.get("news2_score", 0) for a in alerts) / total, 1) if total > 0 else 0
    return jsonify({
        "total":     total,
        "open":      open_,
        "critical":  critical,
        "breached":  breached,
        "escalated": escalated,
        "news2_avg": news2_avg,
        "mode":      MODE
    })


@app.post("/api/reset")
def reset_alerts():
    global baseline_index
    alerts.clear()
    baseline_index                  = 0
    auto_stats["generated"]         = 0
    auto_stats["auto_acknowledged"] = 0
    auto_stats["auto_resolved"]     = 0
    return jsonify({"message": "All alerts cleared"})


# ── Background simulation loop ────────────────────────────────────────────────

def auto_simulation_loop():
    last_generated_at = utc_now()
    while True:
        try:
            if AUTO_MODE:
                now = utc_now()
                if (now - last_generated_at).total_seconds() >= AUTO_GENERATE_SECONDS:
                    create_one_alert()
                    last_generated_at = now
                auto_handle_alerts()
            time.sleep(2)
        except Exception as e:
            print("Auto simulation error:", e)
            time.sleep(2)


if __name__ == "__main__":
    bg_thread = threading.Thread(target=auto_simulation_loop, daemon=True)
    bg_thread.start()
    app.run(debug=True)
# Real-Time Healthcare Alert Dashboard
# Real-Time Prioritised Notification System for Healthcare Wards

An original web application prototype engineered to mitigate clinical alarm fatigue in care settings by combining dynamic alert prioritisation with workload-aware staff routing.

## 📂 Project Directory Structure
* **`fyp-alert-system/backend/`**: Python Flask micro-framework handling live simulation threads, asynchronous background execution, and an optimized in-memory data store.
* **`fyp-alert-system/frontend/`**: Single-page monitoring dashboard built with Vanilla JavaScript (ES6), HTML5, and CSS3 running a 2-second client-side polling cycle.

## ⚙️ Core Engineering Features
* **NHS NEWS2 Prioritisation:** Natively implements the national NHS NEWS2 early warning score algorithm to map generated patient vital signs directly to real-time risk tiers.
* **Dynamic Risk Scoring Matrix:** Formulates a real-time risk calculation matrix ($R = B + F + E + T$) tracking baseline clinical severity, contextual shift variables, escalation bonuses, and temporal SLA boundaries.
* **Workload-Aware Smart Routing:** Dynamically computes individual responder active unresolved alert states on the fly at task arrival, routing tasks to the least-burdened nurse.
* **Multi-Tier Automated Escalation:** Features a built-in 3-level command safety chain (Nurse -> Senior Nurse -> Duty Manager) triggered instantly when customised SLA thresholds breach.

## 🛡️ Testing & Quality Assurance
The codebase features a frontend suite of 10 automated, asynchronous integration tests that are directly accessible through the monitoring dashboard, verifying endpoint structures and threshold classification accuracy with a consistent **10/10 PASS rate**.

## 📊 Empirical Simulation Insights
Comparative live simulation runs benchmarking the "Smart Mode" routing engine against a standard "Baseline" round-robin model yielded critical software architectural discoveries. The data revealed that complex automated escalation rulesets can inadvertently introduce management-tier workload bottlenecks by concentrating unacknowledged tasks. This project highlights the complex structural dependencies inherent in multi-tiered safety systems.

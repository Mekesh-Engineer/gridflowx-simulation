# 📋 System Requirements Specification (SRS)

> **Project:** GridFlowX — AI-Driven Smart Microgrid Monitoring and Management Platform  
> **Document ID:** `GFX-SRS-v3.0` · **Standard:** IEEE 830 / IEEE 1547.4  
> **Status:** Approved · **Target Release:** MATLAB R2024b

---

## 1. Scope & Purpose

This document defines the functional, safety, performance, and interface requirements for the **GridFlowX** cyber-physical microgrid simulation model. It serves as the baseline for all verification tests (`tests/unit/`) and Model-Based Design traceability (`tests/requirements/gridflowx_requirements.slreqx`).

---

## 2. Functional Requirements (FR)

| Requirement ID | Title | Description | Acceptance Criteria | Verification Method |
| :--- | :--- | :--- | :--- | :--- |
| **REQ-FR-001** | DC Bus Voltage Regulation | The microgrid DC common rail must regulate voltage within nominal bounds across all power source transitions. | $V_{bus}(t) \in [10.5\text{ V}, 13.5\text{ V}]$ during steady-state; $\sigma_{Vbus} < 0.12\text{ V}$. | Simulation Test: `run_scenario_sunny_day` |
| **REQ-FR-002** | Solar Maximum Power Extraction | The PV stage must supply up to 20W peak power under Standard Test Conditions ($1000\text{ W/m}^2, 25^\circ\text{C}$). | $P_{pv} \ge 19.5\text{ W}$ at $G=1000\text{ W/m}^2$. | Unit Test: `harness_solar_pv` |
| **REQ-FR-003** | Coulombic SoC Tracking | The battery management state estimator must track State of Charge incorporating charge/discharge Coulombic efficiencies. | $\vert{}\text{SoC}_{sim} - \text{SoC}_{theoretical}\vert{} < 0.05\%$. | Unit Test: `TestBatteryCoulombCounter` |
| **REQ-FR-004** | Tier 3 Priority Shedding | When battery $\text{SoC} \le 30\%$, the controller must de-energize Relay 3 (Tier 3 flexible load 35W). | Relay 3 state transitions to `0` within $\le 100\text{ ms}$. | Unit Test: `TestStateflowSheddingLogic` |
| **REQ-FR-005** | Tier 2 Priority Shedding | When battery $\text{SoC} \le 40\%$, the controller must de-energize Relay 2 (Tier 2 important load 18W). | Relay 2 state transitions to `0` within $\le 100\text{ ms}$. | Unit Test: `TestStateflowSheddingLogic` |
| **REQ-FR-006** | 10% SoC Hysteresis Recovery | Once shed, disconnected load tiers must not reconnect until SoC increases by at least $+10\%$ above shed threshold. | Tier 3 does not reconnect until $\text{SoC} \ge 50\%$. | Unit Test: `TestStateflowSheddingLogic` |
| **REQ-FR-007** | Rainflow Degradation Tracking | Electro-thermal capacity loss $\Delta\text{SoH}$ must accumulate cycle aging as a function of Depth-of-Discharge and cell temperature. | $\Delta\text{SoH}$ calculated per Rainflow half-cycle. | Unit Test: `TestRainflowDegradation` |
| **REQ-FR-008** | Time-of-Day Cost Calculation | Utility grid import costs must integrate off-peak (₹4.50), standard (₹6.50), and peak (₹9.80) rates dynamically. | Cost calculation within $\pm 0.01\text{ INR}$. | Functional Test: `calculate_kpis` |

---

## 3. Safety & Protection Requirements (SR)

| Requirement ID | Title | Description | Safety Limit |
| :--- | :--- | :--- | :--- |
| **REQ-SR-001** | DC Bus Undervoltage Protection | If $V_{bus} < 10.5\text{ V}$ for $> 50\text{ ms}$, isolate all non-critical loads to prevent battery deep discharge. | $V_{bus} \ge 10.5\text{ V}$ |
| **REQ-SR-002** | DC Bus Overvoltage Protection | If $V_{bus} > 14.8\text{ V}$, decouple solar PV stage to prevent battery overcharging. | $V_{bus} \le 14.8\text{ V}$ |
| **REQ-SR-003** | Converter Thermal Cutoff | If heatsink temperature $T_{heatsink} \ge 85^\circ\text{C}$, trigger emergency power reduction. | $T_{heatsink} < 85^\circ\text{C}$ |
| **REQ-SR-004** | Critical Load Immunity | Tier 1 Critical Load (10W) must never be shed unless complete system voltage collapse occurs ($V_{bus} < 10.0\text{ V}$). | Zero unintended Tier 1 outages |

---

## 4. Non-Functional & Computational Requirements (NFR)

- **NFR-001 (Toolbox Compatibility):** Compatible with MATLAB R2022b through R2024b.
- **NFR-002 (Solver Determinism):** Use variable-step trapezoidal solver `ode23t` with max step size $1.0\text{ s}$ and relative tolerance $1\times 10^{-4}$.
- **NFR-003 (Simulation Performance):** A full 24-hour simulation ($86,400\text{ s}$) must complete within $\le 45\text{ seconds}$ CPU time.
- **NFR-004 (Code Standards):** Adhere to MathWorks Advisory Board (MAB) guidelines with zero unconnected ports or unhandled algebraic loops.

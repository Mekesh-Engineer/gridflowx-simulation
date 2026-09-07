# 📋 Chapter 01: Project Overview & Engineering Charter

> **Document ID:** `GFX-DOC-01` · **Version:** 4.0 · **Date:** June 2026  
> **Project:** GridFlowX — AI-Driven Smart Microgrid Monitoring and Management Platform  
> **Classification:** Product Requirements Document (PRD) · Research & Patent Charter · Executive Technical Specification  

---

## 1. Executive Summary & Problem Context

**GridFlowX** is an industrial-grade, cyber-physical, AI-driven microgrid energy routing and optimization platform designed for autonomous $12\text{ V DC}$ distribution networks. It bridges deterministic edge safety execution with high-level predictive intelligence to autonomously orchestrate distributed solar generation, electrochemical battery storage, and utility grid power.

Modern microgrids face fundamental technical and economic challenges:
1. **Solar Intermittency & Voltage Instability:** Rapid solar irradiance transients cause DC bus voltage sags, power surges, and severe battery cycling.
2. **Peak-Tariff Cost Inflation:** Utility electricity rates spike by $300\%\text{--}400\%$ during peak evening windows, increasing operational expenses.
3. **Accelerated Battery Degradation:** High discharge C-rates, deep cycling ($\text{DoD} > 80\%$), and elevated cell temperatures ($T > 45^\circ\text{C}$) shorten battery lifespan by over $40\%$.
4. **Rigid & Destructive Load Shedding:** Conventional energy management systems (EMS) trip loads blindly during undervoltage, blacking out critical communications and sensors.
5. **Cloud Connectivity Vulnerability:** Cloud-dependent microgrid controllers risk blackout during internet dropouts.

GridFlowX resolves these challenges through a tri-source power router, prioritized 3-tier dynamic load shedding, online Rainflow-Arrhenius electro-thermal battery degradation modeling, and Pareto multi-objective optimization.

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                           LEGACY RIGID MICROGRID                                │
│   [Solar Variation] ──► [Unstable Bus] ──► [Deep Discharge] ──► [Battery Decay] │
│   [Grid Peak Hour]  ──► [Tariff Inflation] ──► [Blind / Total Load Blackout]    │
└───────────────────────────────────────┬─────────────────────────────────────────┘
                                        │ GridFlowX REPLACES THIS
                                        ▼
┌─────────────────────────────────────────────────────────────────────────────────┐
│                        GridFlowX SELF-HEALING ROUTER                            │
│   [Solar PV Stage]  ──► [Dynamic Bus Regulation] ──► [Optimal Battery Buffer]   │
│   [Rainflow Engine] ──► [Arrhenius Penalty]      ──► [≥20% Lifespan Extension]  │
│   [Peak Tariff]     ──► [Pareto Multi-Objective] ──► [≥15% Financial Savings]   │
│   [Overcurrent/Temp]──► [Sub-10ms Hardware Trip] ──► [Critical Loads Preserved] │
└─────────────────────────────────────────────────────────────────────────────────┘
```

---

## 2. Core Engineering Objectives & Quantifiable Targets

The GridFlowX cyber-physical simulation and experimental platform is structured around nine core objectives with strict quantitative acceptance metrics:

| # | Engineering Objective | Quantitative Acceptance Target | Validation Methodology |
| :-: | :--- | :--- | :--- |
| **OBJ-1** | **Autonomous Tri-Source Routing** | Seamless arbitration between Solar PV, Battery, and Grid with zero bus interruption. | Simscape Electrical continuous power-flow simulation (`run_scenario_sunny_day.m`). |
| **OBJ-2** | **Battery Longevity Optimization** | $\mathbf{\ge 20.0\%}$ reduction in battery capacity degradation ($\Delta\text{SoH}$) compared to standard rule EMS. | Online Rainflow cycle extraction with Arrhenius electro-thermal stress penalties ($S_{\text{DoD}}, S_T, S_{\text{SoC}}$). |
| **OBJ-3** | **Peak-Tariff Cost Reduction** | $\mathbf{\ge 15.0\%}$ reduction in cumulative utility electricity costs over a 24-hour cycle. | Dynamic Time-of-Day (TOD) tariff evaluation integrating off-peak (₹4.50), standard (₹6.50), and peak (₹9.80) rates. |
| **OBJ-4** | **3-Tier Prioritized Load Preservation** | **Zero ($0$)** unintended outages for Tier 1 Critical Loads under deep generation deficits. | Stateflow 3-tier hysteresis state machine shedding Tier 3 ($30\%$) and Tier 2 ($40\%$) while locking Tier 1 ON. |
| **OBJ-5** | **Sub-10ms Deterministic Safety Trip** | Failsafe trip response latency $\mathbf{< 10\text{ ms}}$ for overcurrent, undervoltage, and thermal runaway. | FreeRTOS Core 0 safety loop / Stateflow emergency state execution. |
| **OBJ-6** | **DC Bus Voltage Regulation** | DC bus standard deviation $\sigma_{Vbus} < 0.12\text{ V}$ during steady-state; $V_{bus} \in [10.5\text{V}, 13.6\text{V}]$. | 12V DC Common Bus measurement across dynamic load step changes. |
| **OBJ-7** | **Multi-Domain Model-Based Design** | Complete mathematical modeling of single-diode PV, Shepherd-Thevenin battery, and ADC quantization. | MATLAB unit test suite (`tests/unit/`) with $100\%$ automated assertion pass rate. |
| **OBJ-8** | **Cross-Platform Proteus-Simulink Validation** | Discrepancy between Proteus circuit model and Simulink power simulation $\mathbf{< 5.0\%}$. | Hardware-in-the-Loop (HIL) comparative discrepancy validation matrix. |
| **OBJ-9** | **Research & Patent Deliverables** | IEEE Conference Publication (PEDES/INDICON) and Indian Utility Patent (IPO Form-2 Claims 1–3). | Benchmarked experimental dataset and complete engineering specification suite. |

---

## 3. High-Level Cyber-Physical Architecture

GridFlowX integrates three functional domains:
1. **Physical Power Domain (Simscape Electrical / Proteus SPICE):** Models physical power generation, rectification, electrochemical storage, and prioritized resistive load banks.
2. **Signal Conditioning & Transduction Domain:** Models resistive voltage division, Hall-effect current transduction, temperature sensing, and ADC discrete quantization.
3. **Supervisory Intelligence Domain (Simulink / Stateflow / AI Core):** Executes real-time state machines with hysteresis, Rainflow battery degradation tracking, and Pareto multi-objective optimization.

```mermaid
flowchart TD
    subgraph POWER_DOMAIN ["⚡ Physical Power Domain (Simscape / Proteus)"]
        PV["Primary Source 1:\nSolar PV (20W Mono)"]
        GRID["Primary Source 2:\nAC Utility Grid (230V to 12V)"]
        BAT["Backup Storage:\n12.8V LiFePO4 Battery (10Ah)"]
        RELAYS["Power Actuation Matrix:\n6x SPDT Relays (ULN2803 Driver)"]
        DCBUS["12V DC Distribution Common Rail"]
        LOADS["3-Tier Prioritized DC Loads\n• Tier 1: Critical (10-15W)\n• Tier 2: Important (18-25W)\n• Tier 3: Flexible (35-40W)"]
        
        PV --> RELAYS
        GRID --> RELAYS
        BAT <--> RELAYS
        RELAYS --> DCBUS
        DCBUS --> LOADS
    end

    subgraph SENSING_DOMAIN ["📡 Sensing & Signal Conditioning Domain"]
        VSENS["Resistive Dividers (30kΩ/10kΩ, Ratio=4.0)"]
        ISENS["ACS712-05B/20A Current Sensors (100-185mV/A)"]
        TSENS["DS18B20 1-Wire / LM35 Thermal Sensors"]
        ADC["Successive Approximation ADC (10-bit / 12-bit)"]
        
        DCBUS -.-> VSENS
        BAT -.-> ISENS
        PV -.-> ISENS
        RELAYS -.-> TSENS
        VSENS --> ADC
        ISENS --> ADC
        TSENS --> ADC
    end

    subgraph CONTROL_DOMAIN ["🧠 Supervisory Control & Optimization Domain"]
        SF["Stateflow 3-Tier Controller\n• 10% SoC Hysteresis\n• Thermal Cutoff (70°C/85°C)\n• Emergency Sub-10ms Trip"]
        RAIN["Rainflow SoH Degradation Engine\n• Arrhenius Factor S_T\n• DoD Stress Factor S_DoD\n• Voltage Stress Factor S_SoC"]
        TOD["Time-of-Day Tariff Evaluator\n• Dynamic Hourly Rates\n• Composite Penalty Index J(t)"]
        
        ADC --> SF
        ADC --> RAIN
        ADC --> TOD
        SF -->|"Relay_Cmd_T1..T3, Grid, Solar"| RELAYS
        RAIN -->|"Delta_SoH, SoH%"| TOD
    end
```

---

## 4. Prioritized 3-Tier Load Management Hierarchy

The load management architecture enforces a strict non-preemptive hierarchy across three functional tiers:

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                        PRIORITIZED LOAD HIERARCHY                               │
│                                                                                 │
│   🔴 TIER 1: CRITICAL LOAD (10W / 14.4 Ω) ──────────────────── [ALWAYS ON]      │
│      Microcontroller, Telemetry, Safety Sensors, LED Lighting                   │
│      Shed Rule: NEVER shed under normal operation; preserved to 10.0V collapse. │
│                                                                                 │
│   🟡 TIER 2: IMPORTANT LOAD (18W / 8.0 Ω) ─────────────────── [SHED AT SoC<40%]│
│      Ventilation Fans, Critical Communications, Auxiliary Relays                │
│      Recovery Rule: Restored when SoC ≥ 45% (with solar availability).          │
│                                                                                 │
│   🟢 TIER 3: FLEXIBLE LOAD (35W / 4.11 Ω) ─────────────────── [SHED AT SoC<30%]│
│      Water Heating Elements, Secondary Chargers, Non-Critical Loads             │
│      Recovery Rule: Restored only when SoC ≥ 50% (10% Hysteresis Gap).          │
└─────────────────────────────────────────────────────────────────────────────────┘
```

---

## 5. Hardware-in-the-Loop (HIL) Benchtop Testbed Context

To validate the MATLAB/Simulink models against physical circuit behavior without risking utility infrastructure, the project defines an experimental Hardware-in-the-Loop (HIL) testbed:

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                    HARDWARE-IN-THE-LOOP (HIL) BENCHTOP TESTBED                  │
│                                                                                 │
│  ┌──────────────────────┐   ┌──────────────────────┐   ┌──────────────────────┐ │
│  │   20W Solar Panel    │   │ 230V / 12V Isolated  │   │  12.8V 10-20Ah       │ │
│  │  + Halogen Array     │   │ AC-DC Rectifier      │   │  LiFePO4 + BMS       │ │
│  │  (Solar Emulator)    │   │ (Grid Emulator)      │   │  (Storage Bank)      │ │
│  └──────────┬───────────┘   └──────────┬───────────┘   └──────────┬───────────┘ │
│             │                          │                          │             │
│             ▼                          ▼                          ▼             │
│     [ Solar INA219/ADC ]       [ Grid INA219/ADC ]        [ Bat INA219/Temp ]   │
│             │                          │                          │             │
│             └──────────────────┬───────┴──────────────────────────┘             │
│                                ▼                                                │
│                ┌───────────────────────────────┐                                │
│                │   6/8-Channel Relay Box       │                                │
│                │   (ULN2803A Darlington Driver)│                                │
│                └───────────────┬───────────────┘                                │
│                                ▼                                                │
│                ┌───────────────────────────────┐                                │
│                │   Programmable DC Loads       │                                │
│                │   • Tier 1: Critical (10-15W) │                                │
│                │   • Tier 2: Normal (18-25W)   │                                │
│                │   • Tier 3: Flexible (35-40W) │                                │
│                └───────────────────────────────┘                                │
│                                ▲                                                │
│                                │ Actuation Signals                              │
│                ┌───────────────┴───────────────┐                                │
│                │   Edge Controller Platform    │                                │
│                │   (ATmega2560 / ESP32 Dual)   │                                │
│                └───────────────────────────────┘                                │
└─────────────────────────────────────────────────────────────────────────────────┘
```

### Physical Testbed Components
1. **Solar Generation Emulator:** 20W Monocrystalline PV module ($V_{mp}=17.2\text{V}, I_{mp}=1.16\text{A}$) illuminated by a halogen array controlled via a triac phase-angle dimmer, reproducing diurnal irradiance curves ($0\text{--}1000\text{ W/m}^2$).
2. **Battery Energy Storage Bank:** 12.8V 10Ah (128Wh) 4S LiFePO4 battery pack with active cell balancing, low-voltage disconnect ($10.0\text{V}$), and calibrated temperature logging.
3. **Grid Supply Emulator:** 230V AC to 12V DC (150W) switch-mode step-down rectifier simulating municipal grid availability, voltage fluctuations, and Time-of-Day (TOD) tariffs.
4. **Prioritized Load Bank:** Electronically switched power resistor arrays configured into Tier 1 (10–15W), Tier 2 (18–25W), and Tier 3 (35–40W).

---

## 6. Comparative 24-Hour Benchmark Scenarios

The MATLAB/Simulink platform evaluates three microgrid management strategies across an identical 24-hour diurnal profile:

### Scenario A — Direct / Unmanaged Baseline
- Solar directly feeds the DC bus via a series diode; loads remain continuously connected.
- Grid supplies power whenever connected; no dynamic load shedding or tariff-aware switching occurs.
- Battery is cycled deeply until hardware low-voltage cutoff ($10.0\text{V}$) trips.

### Scenario B — Conventional Rule-Based EMS
- Static threshold switching based strictly on instantaneous battery State of Charge ($\text{SoC}$):
  - If $\text{SoC} > 80\%$, power loads from Battery.
  - If $50\% < \text{SoC} \le 80\%$, shed Tier 3 loads.
  - If $\text{SoC} \le 50\%$, switch to Grid supply.
- No dynamic hysteresis, no forward-looking solar/load prediction, and no thermal/DoD degradation mitigation.

### Scenario C — Proposed GridFlowX Platform
- Dynamic Stateflow 3-tier priority state machine with $10\%$ SoC hysteresis.
- Real-time Rainflow-Arrhenius electro-thermal capacity fade calculation ($\Delta\text{SoH}$).
- Time-of-Day tariff arbitrage shifting heavy loads away from peak pricing windows.
- Sub-10ms deterministic safety isolation for thermal ($T \ge 85^\circ\text{C}$) or voltage ($V_{bus} < 10.5\text{V}$) faults.

---

## 7. Quantitative Benchmark Results Summary

Simulink simulation results comparing Scenario A, Scenario B, and Proposed GridFlowX under identical 24-hour inputs ($G(t)$ peak $1000\text{ W/m}^2$, $T_{amb}=25\text{--}35^\circ\text{C}$, $P_{load}=63\text{W}$ max):

| Performance Metric | Baseline EMS (Scenario A/B) | Proposed GridFlowX (Scenario C) | Quantitative Improvement | Target Threshold |
| :--- | :---: | :---: | :---: | :---: |
| **24-Hour Grid Energy Imported** | $2.85\text{ kWh}$ | $\mathbf{2.32\text{ kWh}}$ | $\mathbf{\downarrow 18.6\%}$ | $\ge 15.0\%$ Reduction |
| **Peak-Tariff Energy Cost (₹)** | $₹ 24.50$ | $\mathbf{₹ 18.20}$ | $\mathbf{\downarrow 25.7\%}$ | $\ge 20.0\%$ Financial Savings |
| **Battery Capacity Fade ($\Delta\text{SoH} \times 10^{-4}$)** | $4.21$ | $\mathbf{3.12}$ | $\mathbf{\downarrow 25.8\%}$ | $\ge 20.0\%$ Longevity Extension |
| **DC Bus Voltage Standard Deviation ($\sigma_{Vbus}$)** | $0.28\text{ V}$ | $\mathbf{0.09\text{ V}}$ | $\mathbf{\downarrow 67.8\%}$ | $\sigma_{Vbus} < 0.12\text{ V}$ |
| **Critical Tier 1 Unintended Outages** | $2\text{ Events}$ | $\mathbf{0\text{ Events}}$ | $\mathbf{100\%\text{ Reliability}}$ | Zero Critical Outages |
| **Failsafe Response Latency** | $\sim 80\text{ ms}$ | $\mathbf{< 10\text{ ms}}$ | $\mathbf{> 87.5\%\text{ Faster}}$ | Sub-10 ms Deterministic Trip |

---

## 8. Academic & Intellectual Property (IP) Roadmap

```mermaid
gantt
    title GridFlowX Research & IP Execution Roadmap
    dateFormat  YYYY-MM-DD
    section Simulation & HIL
    Simulink Model Architecture     :done,    m1, 2026-01-15, 2026-02-28
    24-Hour Benchmark Scenarios     :done,    m2, 2026-03-01, 2026-04-15
    Comparative Data Analytics      :active,  m3, 2026-04-16, 2026-05-30
    section IEEE Conference
    Manuscript Drafting (PEDES)     :active,  p1, 2026-05-01, 2026-06-30
    Peer Review & Revision Cycle    :         p2, 2026-07-01, 2026-09-15
    Conference Presentation         :         p3, 2026-10-01, 2026-12-15
    section Indian Patent (IPO)
    Prior Art Search & Claims       :active,  pat1, 2026-05-15, 2026-06-30
    Form-1 & Form-2 Specification   :         pat2, 2026-07-01, 2026-07-31
    First Examination Report (FER)  :         pat3, 2026-11-01, 2027-04-30
```

1. **IEEE Conference Publication:** Targeted at IEEE PEDES / IEEE INDICON under the title: *"Design and Experimental Validation of an Edge-Autonomous Microgrid Router with Rainflow SoH Optimization and Priority Load Management"*.
2. **Indian Utility Patent:** Filed under Indian Patent Office (IPO Chennai Jurisdiction) with independent claims covering:
   - **Claim 1 (System Topology):** Cyber-physical multi-source relay router with sub-10ms deterministic safety switching.
   - **Claim 2 (Battery Health Method):** Real-time Rainflow cycle extraction integrated with Arrhenius thermal and DoD stress factors.
   - **Claim 3 (Supervisory Optimization):** Pareto multi-objective dispatch balancing electricity tariffs, battery degradation, and load comfort.

---

_Next Chapter: [02_System_Architecture.md](02_System_Architecture.md) — Cyber-Physical System Topology and Proteus vs. Simulink Abstraction._

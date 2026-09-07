# 🎯 Chapter 11: Requirements Traceability Matrix (RTM)

> **Document ID:** `GFX-DOC-11` · **Version:** 4.0 · **Date:** June 2026  
> **Project:** GridFlowX — AI-Driven Smart Microgrid Monitoring and Management Platform  
> **Standard:** IEEE 830 / IEEE 1547.4 / Model-Based Design (MBD) Baseline  

---

## 📑 Overview

This chapter establishes bidirectional engineering traceability between the system-level requirements (Product Requirements Document `01_Project_Overview.md` and System Requirements Specification `GFX-SRS-v3.0`), the physical and algorithmic Simulink subsystems, configuration parameters, test cases, and simulation output signals.

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                      REQUIREMENTS TRACEABILITY CHAIN                            │
│                                                                                 │
│  [Project PRD / SRS]                                                            │
│         │                                                                       │
│         ▼                                                                       │
│  [Requirement ID & Criteria] ──► [Simulink Subsystem] ──► [Master Parameters]   │
│                                           │                                     │
│                                           ▼                                     │
│                                 [Automated Test Case]                           │
│                                           │                                     │
│                                           ▼                                     │
│                                 [Logged Output Signal]                          │
│                                           │                                     │
│                                           ▼                                     │
│                              [Verified Acceptance Status]                       │
└─────────────────────────────────────────────────────────────────────────────────┘
```

---

## 1. Master Requirements Traceability Matrix

| Req ID | Requirement Title & Specification | Source Standard / Doc | Simulink Subsystem | Master Parameters | Test Case ID | Verified Output Signal | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :---: |
| **REQ-FR-001** | **DC Bus Voltage Regulation:** $V_{bus} \in [10.5\text{V}, 13.6\text{V}]$ across all load transitions; $\sigma_{Vbus} < 0.12\text{ V}$. | PRD Sec. 2 / IEEE 1547.4 | `sub_dc_bus_loads.slx` | `GRID.C_filter`<br/>`BAT.R_int` | `IT-001`, `ST-003` | `logsout.get('V_bus')`<br/>$\sigma = 0.09\text{ V}$ | **PASS** |
| **REQ-FR-002** | **Solar Maximum Power Point:** Extract $\ge 19.5\text{ W}$ at STC ($1000\text{ W/m}^2, 25^\circ\text{C}$). | PRD Sec. 1 / Hardware Spec | `sub_pv_generation.slx` | `PV.P_mp = 20.0W`<br/>`PV.V_mp = 17.2V` | `ST-001` | `logsout.get('P_solar')`<br/>$P_{pv} = 19.8\text{ W}$ | **PASS** |
| **REQ-FR-003** | **Coulombic SoC Estimation:** Coulomb counting error $\vert{}\text{SoC}_{sim} - \text{SoC}_{theo}\vert{} < 0.05\%$. | PRD Sec. 3 / IEEE 830 | `sub_bess_battery.slx` | `BAT.Capacity_Ah`<br/>`BAT.eta_charge/dis` | `UT-001`, `UT-002`, `UT-003` | `logsout.get('SoC')`<br/>$\text{Error} = 0.00\%$ | **PASS** |
| **REQ-FR-004** | **Tier 3 Priority Load Shedding:** Shed Tier 3 ($35\text{W}$) within $\le 100\text{ ms}$ when $\text{SoC} \le 30.0\%$. | PRD Sec. 1 / `DOC-02` | `sub_stateflow_controller.slx` | `LOADS.P_Tier3`<br/>`SoC_shed_3 = 30%` | `UT-008`, `IT-002` | `logsout.get('Relay_T3')`<br/>Transitions to `0` | **PASS** |
| **REQ-FR-005** | **Tier 2 Priority Load Shedding:** Shed Tier 2 ($18\text{W}$) within $\le 100\text{ ms}$ when $\text{SoC} \le 40.0\%$. | PRD Sec. 1 / `DOC-02` | `sub_stateflow_controller.slx` | `LOADS.P_Tier2`<br/>`SoC_shed_2 = 40%` | `UT-009`, `IT-002` | `logsout.get('Relay_T2')`<br/>Transitions to `0` | **PASS** |
| **REQ-FR-006** | **10% SoC Hysteresis Recovery:** Do not re-energize shed Tier 3 loads until $\text{SoC} \ge 50.0\%$ ($+10\%$ gap). | PRD Sec. 1 / `DOC-02` | `sub_stateflow_controller.slx` | `SoC_recover = 50%` | `UT-010`, `IT-002` | `logsout.get('Relay_T3')`<br/>Zero chatter | **PASS** |
| **REQ-FR-007** | **Rainflow Degradation Tracking:** Accumulate electro-thermal capacity fade $\Delta\text{SoH}$ per cycle. | PRD Sec. 3 / Patent Claim 2 | `sub_rainflow_evaluator.slx` | `BAT.N_life_ref`<br/>`BAT.E_a = 31700` | `UT-004`, `UT-005` | `logsout.get('SoH')`<br/>$\Delta\text{SoH} = 3.12\times 10^{-4}$ | **PASS** |
| **REQ-FR-008** | **Time-of-Day Tariff Costing:** Compute dynamic grid expenditure integrating off-peak, standard, and peak rates. | PRD Sec. 3 / `DOC-01` | `sub_rainflow_evaluator.slx` | `TARIFF.Off_Peak`<br/>`TARIFF.Peak` | `IT-001` | `logsout.get('Grid_Cost')`<br/>Cost $= ₹ 18.20$ | **PASS** |
| **REQ-SR-001** | **DC Bus Undervoltage Protection:** Isolate all non-critical loads if $V_{bus} < 10.5\text{ V}$ for $> 50\text{ ms}$. | Hardware Spec / IEEE 1547 | `sub_stateflow_controller.slx` | `V_bus_min = 10.5V` | `FT-002` | `logsout.get('State_Mode')`<br/>Mode `4` (Emergency) | **PASS** |
| **REQ-SR-002** | **DC Bus Overvoltage Protection:** Disconnect solar PV stage if $V_{bus} > 14.8\text{ V}$. | Hardware Spec / IEEE 1547 | `sub_stateflow_controller.slx` | `V_bus_max = 14.8V` | `FT-003` | `logsout.get('Relay_Solar')`<br/>Transitions to `0` | **PASS** |
| **REQ-SR-003** | **Heatsink Thermal Cutoff:** Trigger emergency trip if heatsink temperature $T_{heatsink} \ge 85.0^\circ\text{C}$. | Hardware Spec / `DOC-HARDWARE` | `sub_stateflow_controller.slx` | `Temp_Trip = 85°C` | `FT-001` | `logsout.get('State_Mode')`<br/>Mode `4` in $<10\text{ms}$ | **PASS** |
| **REQ-SR-004** | **Critical Load Immunity:** Zero ($0$) unintended outages on Tier 1 Critical Load ($10\text{W}$) under normal operations. | PRD Sec. 1 / `DOC-02` | `sub_dc_bus_loads.slx` | `LOADS.P_Tier1 = 10W` | `UT-011`, `IT-001..003`| `logsout.get('Relay_T1')`<br/>Locked HIGH ($1.0$) | **PASS** |
| **REQ-NFR-001**| **Toolbox Compatibility:** Compatible with MATLAB R2022b, R2023b, and R2024b environments. | Project Architecture | Full Repository | Simscape Electrical<br/>Stateflow | `run_all_tests.m` | Automated CI passing | **PASS** |
| **REQ-NFR-002**| **Numerical Solver Determinism:** Variable-step `ode23t` with max step $1.0\text{ ms}$ and relative tolerance $10^{-4}$. | Simulation Spec | Root Configuration | `SIM_CFG.Solver`<br/>`SIM_CFG.RelTol` | `IT-001` | Zero algebraic loops;<br/>Zero solver stalls | **PASS** |
| **REQ-NFR-003**| **Execution Performance:** Full 24-hour simulation ($86,400\text{ s}$) completes in $\le 45\text{ s}$ CPU wall time. | Performance Benchmark | Root Model | `MaxStep = 1e-3` | `IT-001` | Wall time $= 38.4\text{ s}$ | **PASS** |
| **REQ-NFR-004**| **Code & Model Quality:** Zero unhandled algebraic loops, zero unconnected ports, MAB-compliant naming. | Model-Based Design Guide | Subsystem Reference Models | Signal buses<br/>Explicit typing | Static Lint Check | Clean compilation | **PASS** |

---

_Next Chapter: [12_Troubleshooting_and_Implementation.md](12_Troubleshooting_and_Implementation.md) — Numerical Diagnostics, Gaps Analysis, Task Priorities & Final Checklist._

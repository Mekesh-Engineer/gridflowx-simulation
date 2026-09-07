# 📐 Chapter 03: Simulink Model Architecture & Bus Hierarchy

> **Document ID:** `GFX-DOC-03` · **Version:** 4.0 · **Date:** June 2026  
> **Project:** GridFlowX — AI-Driven Smart Microgrid Monitoring and Management Platform  
> **Target Environment:** MATLAB R2022b / R2023b / R2024b (Simulink, Simscape Electrical, Stateflow)  

---

## 1. Top-Level Model Hierarchy Breakdown

The **GridFlowX** Simulink model adopts a strictly modular, multi-domain Model-Based Design (MBD) hierarchy. The top-level root integration model is saved at:

```text
models/top/gridflowx_microgrid.slx
```

The model integrates seven discrete functional subsystems linked via Simscape physical conserving connections and Simulink vectorized signal buses:

```
models/top/gridflowx_microgrid.slx
│
├── ☀️ Subsystem 1: sub_pv_generation.slx
│   ├── Simscape Electrical PV Array (36 Monocrystalline Cells, 20W Peak)
│   ├── Dynamic Solar Irradiance Profile Generator G(t)
│   └── Cell Temperature Compensation Block T_cell(t)
│
├── 🔋 Subsystem 2: sub_bess_battery.slx
│   ├── Simscape LiFePO4 Battery Model (12.8V, 10Ah / 128Wh, 4S)
│   ├── Discrete Coulomb Counting SoC Estimator with Charge/Discharge η_c
│   └── Modified Shepherd-Thevenin Dynamic Terminal Voltage Engine
│
├── 🔌 Subsystem 3: sub_ac_grid_rectifier.slx
│   ├── 230V RMS 50Hz AC Single-Phase Source
│   ├── Linear Step-Down Transformer (230V:12V RMS)
│   ├── Full-Wave Universal Bridge (4x Silicon Diodes, Vf=0.7V)
│   └── 470µF Bulk Electrolytic LC Smoothing Filter
│
├── ⚡ Subsystem 4: sub_dc_bus_loads.slx
│   ├── 12.0V DC Distribution Bus Rail
│   ├── Source Routing Relays (Solar, Battery, Grid Ideal Switches)
│   ├── Tier 1 Critical Load (10W / 14.4 Ω + Ideal Switch)
│   ├── Tier 2 Important Load (18W / 8.0 Ω + Ideal Switch)
│   └── Tier 3 Flexible Load (35W / 4.11 Ω + Ideal Switch)
│
├── 📡 Subsystem 5: sub_sensor_conditioning.slx
│   ├── Resistive Divider Transfer Function (30kΩ / 10kΩ → 0.25x)
│   ├── ACS712-05B Current Transducer Model (185 mV/A, 2.50V Offset)
│   ├── 100 Hz Anti-Aliasing 1st-Order Low-Pass Filters
│   └── 12-Bit Successive Approximation Register (SAR) ADC Quantizer
│
├── 🧠 Subsystem 6: sub_stateflow_controller.slx
│   ├── State_Normal: All Load Tiers Active (Mode 1)
│   ├── State_Shed_Tier3: Shed Tier 3 Load at SoC < 30% (Mode 2)
│   ├── State_Shed_Tier2: Shed Tier 2 Load at SoC < 40% (Mode 3)
│   ├── State_Emergency: Isolate Solar/Batt & Fallback to Grid (Mode 4)
│   └── 10% SoC Hysteresis Recovery Logic (Re-energize at SoC ≥ 50%)
│
└── 📊 Subsystem 7: sub_rainflow_evaluator.slx
    ├── Real-Time Rainflow Cycle Extraction Algorithm
    ├── Arrhenius Thermal & DoD Battery Degradation Calculator (ΔSoH)
    ├── Dynamic Time-of-Day (TOD) Tariff Accumulator (Cost_INR)
    └── Multi-Objective Composite Optimization Penalty Index J(t)
```

---

## 2. Top-Level Simulink Block Diagram Layout

```
 ┌─────────────────────────────────────────────────────────────────────────────────────────────────────────────────┐
 │ TOP-LEVEL INTEGRATION MODEL: gridflowx_microgrid.slx                                                            │
 │                                                                                                                 │
 │  ┌─────────────────────────┐                                                                                    │
 │  │ Subsystem 1: Solar PV   │(Simscape +)                                                                        │
 │  │  • P_mp = 20W           ├─────────────┐                                                                      │
 │  │  • Voc = 21.6V          │             │                                                                      │
 │  └─────────────────────────┘             ▼                                                                      │
 │  ┌─────────────────────────┐    ┌───────────────────────────────────┐        ┌───────────────────────────────┐  │
 │  │ Subsystem 3: AC Grid    │    │ Subsystem 4: DC Bus & Loads       │        │ Subsystem 5: Sensors & ADC    │  │
 │  │  • 230V AC -> 12V DC    ├───►│  • 12V DC Common Conservation Rail├──(V,I)►│  • 30k/10k Dividers (0.25x)  │  │
 │  │  • 470uF Filter         │    │  • Source Relays (Solar/Bat/Grid) │        │  • ACS712 Transducers (185mV) │  │
 │  └─────────────────────────┘    │  • Tier 1 (10W), Tier 2 (18W)     │        │  • 12-Bit SAR ADC (0.8058mV)  │  │
 │  ┌─────────────────────────┐    │  • Tier 3 (35W) Flexible Resistor │        └───────────────┬───────────────┘  │
 │  │ Subsystem 2: LiFePO4    │    └─────────────────▲─────────────────┘                        │                  │
 │  │  • 12.8V, 10Ah (128Wh)  ├─────────────┘        │                                          │ [Digital Telemetry]
 │  │  • Coulomb SoC Counter  │(Simscape ±)          │                                          ▼                  │
 │  └────────────┬────────────┘                      │ [Actuator Commands]      ┌───────────────────────────────┐  │
 │               │                                   └──────────────────────────┤ Subsystem 6: Stateflow Chart  │  │
 │               │ [SoC, I_bat]                                                 │  • 3-Tier Priority Shedding   │  │
 │               │                                                              │  • 10% SoC Hysteresis Gap     │  │
 │               ▼                                                              │  • Heatsink Trip (85°C)       │  │
 │  ┌──────────────────────────────────────────────────────────────────┐        └───────────────┬───────────────┘  │
 │  │ Subsystem 7: Rainflow Degradation & Multi-Objective Evaluator    │                        │                  │
 │  │  • Capacity Fade: ΔSoH = ∑ (S_DoD * S_T * S_SoC) / 3000          │◄───────────────────────┘ [P_shed, Relays] │
 │  │  • Time-of-Day Tariff Cost: ∫ (P_grid * Tariff(t)) dt            │                                           │
 │  │  • Composite Penalty Index: J(t) = w1*Cost + w2*ΔSoH + w3*P_shed │                                           │
 │  └──────────────────────────────────┬───────────────────────────────┘                                           │
 │                                     │                                                                           │
 │                                     ▼                                                                           │
 │                      [To Workspace: Dataset Logging & Scopes]                                                   │
 └─────────────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## 3. Bus Specifications & Signal Interface Definitions

To maintain modularity and prevent signal routing clutter, GridFlowX utilizes four formal Simulink Bus Objects:

### 3.1 Digital Telemetry Bus (`Telemetry_Bus`)

Carries calibrated, ADC-quantized electrical and thermal measurements from Subsystem 5 to the Stateflow controller and evaluation engines.

| Bus Element Name | Data Type | Dimensions | Engineering Unit | Valid Range | Physical Meaning |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `V_bus_meas` | `double` | 1 | Volts (V) | $0.0\text{--}20.0$ | Reconstructed DC distribution bus voltage |
| `I_solar_meas` | `double` | 1 | Amperes (A) | $0.0\text{--}2.50$ | Measured solar photovoltaic generation current |
| `I_bat_meas` | `double` | 1 | Amperes (A) | $-15.0\text{--}+15.0$| Measured battery current ($+:$ discharge, $-:$ charge) |
| `I_grid_meas` | `double` | 1 | Amperes (A) | $0.0\text{--}15.0$ | Measured AC grid rectified DC import current |
| `T_heatsink_meas` | `double` | 1 | $^\circ\text{C}$ | $20.0\text{--}120.0$| Converter heatsink temperature reading |
| `Grid_Available` | `boolean`| 1 | Boolean | $0\text{ or }1$ | Optocoupler grid AC mains presence flag |

### 3.2 Actuator Control Command Bus (`Control_Command_Bus`)

Carries discrete switching commands from Subsystem 6 (Stateflow) to the physical Simscape Ideal Switch gates in Subsystem 4.

| Bus Element Name | Data Type | Dimensions | Engineering Unit | Valid Range | Actuation Action |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `Relay_Cmd_Solar` | `boolean` | 1 | Boolean | $0\text{ or }1$ | `1` = Energize Solar PV Relay (RL3), `0` = Isolate |
| `Relay_Cmd_Battery`| `boolean`| 1 | Boolean | $0\text{ or }1$ | `1` = Energize Battery Relay (RL2), `0` = Isolate |
| `Relay_Cmd_Grid` | `boolean` | 1 | Boolean | $0\text{ or }1$ | `1` = Energize Utility Grid AC Relay (RL1), `0` = Isolate |
| `Relay_Cmd_Tier1` | `boolean` | 1 | Boolean | $0\text{ or }1$ | `1` = Energize Tier 1 Critical Load Relay (RL4) |
| `Relay_Cmd_Tier2` | `boolean` | 1 | Boolean | $0\text{ or }1$ | `1` = Energize Tier 2 Important Load Relay (RL5) |
| `Relay_Cmd_Tier3` | `boolean` | 1 | Boolean | $0\text{ or }1$ | `1` = Energize Tier 3 Flexible Load Relay (RL6) |
| `Operating_Mode` | `int32` | 1 | Enumerated | $1\text{ to }4$ | Active state machine operating mode |

### 3.3 Evaluation Metrics Bus (`Evaluation_Metrics_Bus`)

Carries continuous performance indicators from Subsystem 7 to the data logging and visualization workspace.

| Bus Element Name | Data Type | Dimensions | Engineering Unit | Valid Range | Mathematical Representation |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `Delta_SoH` | `double` | 1 | Fraction | $0.0\text{--}1.0$ | Cumulative battery capacity loss $\Delta\text{SoH}(t)$ |
| `SoH_Percent` | `double` | 1 | % | $0.0\text{--}100.0$| Battery State-of-Health ($\%$) |
| `Cumulative_Cost` | `double` | 1 | INR ($\text{₹}$) | $\ge 0.0$ | Total grid electricity expenditure |
| `Index_J` | `double` | 1 | Unitless | $\ge 0.0$ | Composite multi-objective penalty index $J(t)$ |
| `Instantaneous_P_shed`| `double`| 1 | Watts (W) | $0.0\text{--}63.0$ | Total unserved / shed load power |

---

## 4. Master Port Matrix & Physical Domain Mappings

| Subsystem Name | Port Label | Port Type | Domain / Class | Connected Target | Signal / Variable Name |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Sub 1 (PV Array)** | `PV_Pos` | Outport (Phys) | Simscape Electrical | Sub 4 (`Solar_In_Pos`) | Simscape Physical Positive Terminal ($0\text{--}21.6\text{V}$) |
| **Sub 1 (PV Array)** | `PV_Neg` | Outport (Phys) | Simscape Electrical | Sub 4 (`Common_GND`) | Simscape Physical Negative Rail ($0\text{V}$) |
| **Sub 1 (PV Array)** | `P_solar_out` | Outport (Sig) | Simulink `double` | Sub 6 (`P_solar`) | Calculated solar generation power ($0\text{--}20\text{W}$) |
| **Sub 2 (LiFePO4)** | `Bat_Pos` | Outport (Phys) | Simscape Electrical | Sub 4 (`Bat_In_Pos`) | Simscape Bidirectional Battery Port ($10.0\text{--}14.4\text{V}$) |
| **Sub 2 (LiFePO4)** | `Bat_Neg` | Outport (Phys) | Simscape Electrical | Sub 4 (`Common_GND`) | Simscape Physical Negative Rail ($0\text{V}$) |
| **Sub 2 (LiFePO4)** | `SoC_out` | Outport (Sig) | Simulink `double` | Sub 6 & Sub 7 (`SoC`)| Estimated battery State-of-Charge ($0\text{--}100\%$) |
| **Sub 3 (AC Grid)** | `Grid_DC_Pos`| Outport (Phys) | Simscape Electrical | Sub 4 (`Grid_In_Pos`) | Rectified DC positive line ($+12\text{--}15.6\text{V}$) |
| **Sub 3 (AC Grid)** | `Grid_DC_Neg`| Outport (Phys) | Simscape Electrical | Sub 4 (`Common_GND`) | Simscape Physical Negative Rail ($0\text{V}$) |
| **Sub 4 (Bus & Loads)**| `V_bus_raw` | Outport (Phys) | Simscape Electrical | Sub 5 (`V_bus_in`) | Unattenuated continuous DC bus potential |
| **Sub 4 (Bus & Loads)**| `I_bat_raw` | Outport (Phys) | Simscape Electrical | Sub 5 (`I_bat_in`) | Raw battery line current |
| **Sub 4 (Bus & Loads)**| `Gate_T1..T3`| Inport (Sig) | Simulink `boolean` | Sub 6 (`Relay_Cmd_T1..T3`)| Digital relay firing logic commands |
| **Sub 5 (Sensors)** | `Telemetry_Bus`| Outport (Bus) | Simulink Bus | Sub 6 (`Telemetry_In`)| Vectorized quantized sensor bus |
| **Sub 6 (Stateflow)**| `Cmd_Bus` | Outport (Bus) | Simulink Bus | Sub 4 (`Actuator_In`)| Vectorized relay gate commands |
| **Sub 7 (Evaluator)**| `Metrics_Bus`| Outport (Bus) | Simulink Bus | Workspace Log | Composite evaluation metrics bus |

---

_Next Chapter: [04_Subsystem_Design.md](04_Subsystem_Design.md) — Detailed Block-Level Design for all 7 Subsystems._

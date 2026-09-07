# ⚙️ Chapter 07: Numerical Solver Setup & Simulation Scenarios

> **Document ID:** `GFX-DOC-07` · **Version:** 4.0 · **Date:** June 2026  
> **Project:** GridFlowX — AI-Driven Smart Microgrid Monitoring and Management Platform  
> **Target Environment:** MATLAB R2022b / R2023b / R2024b  

---

## 📑 Overview

This chapter specifies the numerical solver configuration, simulation tolerances, workspace initialization pipeline, signal logging architecture, and operational test scenarios required to execute the **GridFlowX** MATLAB/Simulink cyber-physical model.

---

## 1. Numerical Solver Configuration & Rationale

Simulating non-linear power electronic commutations (full-wave diode bridges), electromechanical relay transitions, and continuous electrochemical battery diffusion requires an algorithm that prevents numerical chattering while resolving microsecond switching edges.

### 1.1 Master Solver Settings Table

| Configuration Parameter | Exact Value / Selection | Engineering Rationale |
| :--- | :--- | :--- |
| **Solver Type** | `Variable-step` | Maximizes simulation throughput during steady-state while refining time steps during switching transients. |
| **Solver Algorithm** | `ode23t (Mod. Stiff/Trapezoidal)` | **Moderately stiff trapezoidal solver with TR-BDF2 damping.** Prevents artificial numerical energy dissipation in Simscape LC tanks without the excessive algebraic damping of `ode15s`. |
| **Max Step Size (`MaxStep`)** | `1e-3` ($1.0\text{ ms}$) | Ensures exact time-coincidence with the 100 Hz FreeRTOS safety loop and ADC sample time ($T_s = 0.01\text{ s}$). |
| **Min Step Size (`MinStep`)** | `1e-6` ($1.0\ \mu\text{s}$) | Resolves steep capacitive inrush currents and diode reverse-recovery zero-crossings. |
| **Relative Tolerance (`RelTol`)** | `1e-4` ($0.01\%$) | Delivers publication-grade mathematical precision for electrochemical integration. |
| **Absolute Tolerance (`AbsTol`)** | `1e-6` | Prevents numerical truncation drift over long 24-hour simulation runs ($86,400\text{ s}$). |
| **Zero-Crossing Control** | `Adaptive` (`Use local solver = Off`)| Accurately detects Stateflow event boundaries and relay opening/closing points. |
| **Simulation Stop Time** | `86400` ($24\text{ hours}$) | Standard full diurnal cycle (or `86.4\text{ s}` for accelerated $1000\times$ algorithm sweeps). |

### 1.2 Comparison of MATLAB Solvers for Microgrid Simulation

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                     SOLVER SELECTION COMPARISON MATRIX                          │
│                                                                                 │
│  Solver     Stiffness Handling    Simscape Diode Stability   Recommended?       │
│  ──────     ──────────────────    ────────────────────────   ────────────       │
│  ode45      Poor (Non-stiff)      Fails / Stalls at events   ❌ NO              │
│  ode15s     Stiff (Gear's BDF)    High damping / Slow        ⚠️ Acceptable      │
│  ode23t     Moderately Stiff      Trapezoidal / Stable       ✅ RECOMMENDED     │
│  ode23tb    Stiff (TR-BDF2)       Stable / Slightly slower   ⚠️ Acceptable      │
└─────────────────────────────────────────────────────────────────────────────────┘
```

---

## 2. Model Initialization Pipeline (`startup.m` $\to$ `init_gridflowx_sim.m`)

The initialization workflow guarantees that all data directories, parameter structures, calibration tables, and time-series vectors are populated into the base MATLAB workspace before model compilation.

```
                            INITIALIZATION PIPELINE
 ┌───────────────────────────────────────────────────────────────────────────────┐
 │ STEP 1: startup.m                                                             │
 │  • Registers project directories (`models/`, `scripts/`, `functions/`, etc.)  │
 │  • Configures Simulink cache folder (`cache/slprj/`) to keep repo clean       │
 │  • Verifies installed toolbox licenses (Simulink, Simscape, Stateflow)        │
 └──────────────────────────────────────┬────────────────────────────────────────┘
                                        │
                                        ▼
 ┌───────────────────────────────────────────────────────────────────────────────┐
 │ STEP 2: init_gridflowx_sim.m                                                  │
 │  • Executes `params_solar_pv.m`        ──► Struct: PV                         │
 │  • Executes `params_battery.m`         ──► Struct: BAT                        │
 │  • Executes `params_grid_rectifier.m`  ──► Struct: GRID                       │
 │  • Executes `params_loads_tariffs.m`   ──► Struct: LOADS, TARIFF, OBJ_WEIGHTS │
 │  • Executes `params_sensors.m`         ──► Struct: SENSORS                    │
 │  • Ingests 24h CSV time-series files   ──► Irradiance_Profile_Data, Temp_Data │
 └──────────────────────────────────────┬────────────────────────────────────────┘
                                        │
                                        ▼
 ┌───────────────────────────────────────────────────────────────────────────────┐
 │ STEP 3: Model Workspace Data Binding                                          │
 │  • Subsystems bind directly to Base Workspace structs                         │
 │  • Model ready for 1-Click execution (`sim('gridflowx_microgrid')`)           │
 └───────────────────────────────────────────────────────────────────────────────┘
```

---

## 3. Signal Logging & Workspace Extraction Setup

To enable automated Key Performance Indicator (KPI) calculations and 6-figure visualization rendering, the following signals must be marked for **Simulink Signal Logging** (`Simulink.SimulationData.Dataset` format named `logsout`):

| Signal Name | Logging Path | Logged Data Type | Sampling Rate | Description |
| :--- | :--- | :---: | :---: | :--- |
| `V_bus` | `sub_dc_bus_loads/V_bus_meas` | `double` | $100\text{ Hz}$ ($T_s=0.01\text{s}$) | Common 12V DC bus voltage |
| `I_solar` | `sub_pv_generation/I_pv_meas` | `double` | $100\text{ Hz}$ | Photovoltaic generation current |
| `I_bat` | `sub_bess_battery/I_bat_meas` | `double` | $100\text{ Hz}$ | Battery bidirectional current |
| `P_solar` | `sub_pv_generation/P_solar` | `double` | $100\text{ Hz}$ | Solar output power ($W$) |
| `P_grid` | `sub_ac_grid_rectifier/P_grid` | `double` | $100\text{ Hz}$ | Utility grid imported power ($W$) |
| `P_bat` | `sub_bess_battery/P_bat` | `double` | $100\text{ Hz}$ | Battery discharge/charge power ($W$) |
| `P_load_total` | `sub_dc_bus_loads/P_total` | `double` | $100\text{ Hz}$ | Total active load demand ($W$) |
| `SoC` | `sub_bess_battery/SoC_out` | `double` | $100\text{ Hz}$ | Battery State-of-Charge ($\%$) |
| `SoH` | `sub_rainflow_evaluator/SoH_out`| `double`| $100\text{ Hz}$ | Battery State-of-Health ($\%$) |
| `Relay_T1` | `sub_stateflow_controller/Relay_T1`| `boolean`| $100\text{ Hz}$ | Tier 1 critical load relay status |
| `Relay_T2` | `sub_stateflow_controller/Relay_T2`| `boolean`| $100\text{ Hz}$ | Tier 2 important load relay status |
| `Relay_T3` | `sub_stateflow_controller/Relay_T3`| `boolean`| $100\text{ Hz}$ | Tier 3 flexible load relay status |
| `Grid_Cost` | `sub_rainflow_evaluator/Cost_INR` | `double` | $100\text{ Hz}$ | Cumulative electricity bill (₹) |
| `Index_J` | `sub_rainflow_evaluator/Index_J` | `double` | $100\text{ Hz}$ | Multi-objective penalty index |

---

## 4. 24-Hour Simulation Test Scenarios

The platform defines three standardized 24-hour simulation profiles to validate microgrid robustness under clear-sky, monsoon cloud cover, and emergency grid blackout conditions:

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                      24-HOUR SIMULATION SCENARIOS OVERVIEW                      │
│                                                                                 │
│  Scenario 1: Sunny Day Clear Sky      Peak Irradiance = 1000 W/m² (Ideal)       │
│  Scenario 2: Cloudy Monsoon Day       Peak Irradiance = 350 W/m² + Rapid Sags   │
│  Scenario 3: Prolonged Grid Blackout  Grid Outage at t=12h..20h + Deep Cycling  │
└─────────────────────────────────────────────────────────────────────────────────┘
```

### 4.1 Scenario 1: 24-Hour Clear-Sky High Solar Day (`run_scenario_sunny_day.m`)

- **Objective:** Validates baseline diurnal operation, solar peak self-consumption, battery float charging, and evening peak tariff shaving.
- **Solar Irradiance:** Smooth bell curve peaking at $1000\text{ W/m}^2$ at 12:00 PM ($t = 43,200\text{ s}$).
- **Ambient Temperature:** Diurnal cycle from $22.0^\circ\text{C}$ (night) to $35.0^\circ\text{C}$ (afternoon).
- **Load Profile:** Base load $28\text{W}$ with morning and evening domestic peaks ($63\text{W}$).
- **Expected Behavior:**
  - Solar generates up to $20\text{W}$, charging the battery from $85\%$ to $100\%$.
  - Stateflow maintains `State_Normal` with all load tiers active.
  - Zero grid power imported during daylight hours ($08:00\text{ to } 16:00$).
  - Battery discharges to power Tier 1 and Tier 2 loads during evening peak tariff window ($18:00\text{ to } 22:00$).

### 4.2 Scenario 2: 24-Hour Cloudy Monsoon Intermittent Day (`run_scenario_cloudy_monsoon.m`)

- **Objective:** Tests dynamic 3-tier priority shedding, $10\%$ SoC hysteresis stability, and prevention of relay chattering under volatile solar generation.
- **Solar Irradiance:** Heavily attenuated ($0\text{--}350\text{ W/m}^2$) with sharp cloud-cover transients occurring every 15–30 minutes.
- **Ambient Temperature:** $24.0\text{--}28.0^\circ\text{C}$.
- **Expected Behavior:**
  - Solar generation is insufficient to maintain full battery charge; $\text{SoC}$ drops steadily from $85\%$ to below $30\%$.
  - When $\text{SoC} < 30\%$, Stateflow triggers transition to `State_Shed_Tier3` ($35\text{W}$ flexible load shed).
  - When $\text{SoC} < 40\%$, Tier 2 load is shed if grid fallback is restricted.
  - Hysteresis rule strictly prevents Tier 3 from reconnecting until $\text{SoC} \ge 50\%$.
  - Tier 1 Critical Load ($10\text{W}$) remains energized with zero outages.

### 4.3 Scenario 3: 24-Hour Grid Blackout / Outage Scenario (`run_scenario_grid_outage.m`)

- **Objective:** Validates autonomous islanding, battery deep-discharge protection, and sub-10ms emergency trip.
- **Grid Status:** Forced to $0\text{V}$ (Grid Failure) between $t = 43,200\text{ s}$ (12:00 PM) and $t = 72,000\text{ s}$ (08:00 PM).
- **Expected Behavior:**
  - Microgrid seamlessly enters islanded autonomous operation.
  - Solar and battery supply Tier 1 and Tier 2 loads.
  - If battery voltage falls below $10.5\text{V}$ ($\text{SoC} < 15\%$), controller triggers `State_Emergency`, isolating non-critical loads to protect battery chemistry.

---

_Next Chapter: [08_Test_Plan.md](08_Test_Plan.md) — Comprehensive Test Plan, Verification Matrix & Unit Test Harnesses._

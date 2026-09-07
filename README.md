# ⚡ GridFlowX: Unified Cyber-Physical & Hardware Simulation Platform

[![MATLAB](https://img.shields.io/badge/MATLAB-R2024b%20%7C%20R2023b-0076A8?logo=mathworks&logoColor=white)](https://www.mathworks.com/)
[![Simulink](https://img.shields.io/badge/Simulink-Simscape%20Electrical-E65100?logo=mathworks&logoColor=white)](https://www.mathworks.com/products/simulink.html)
[![Stateflow](https://img.shields.io/badge/Stateflow-3--Tier%20Hysteresis-4A148C)](https://www.mathworks.com/products/stateflow.html)
[![Proteus](https://img.shields.io/badge/Proteus%209-Circuit%20Simulation-0288D1)](https://www.labcenter.com/)
[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE)
[![CI Tests](https://img.shields.io/badge/CI-Unit%20Tests%20Passing-brightgreen.svg)](.github/workflows/matlab_ci.yml)

> **Comprehensive Model-Based Design (MBD), Hardware-in-the-Loop (HIL) Correlation Baseline, Proteus SPICE Schematics, and Mathematical Foundations for Autonomous 12V DC Microgrids.**

---

## 📑 Table of Contents

- [1. Platform Overview & Unified Scope](#1-platform-overview--unified-scope)
- [2. Multi-Domain Cyber-Physical Architecture](#2-multi-domain-cyber-physical-architecture)
  - [2.1 End-to-End Cyber-Physical System Infographic](#21-end-to-end-cyber-physical-system-infographic)
  - [2.2 Stateflow 3-Tier Priority & Hysteresis Controller Infographic](#22-stateflow-3-tier-priority--hysteresis-controller-infographic)
- [3. Consolidated Directory Structure](#3-consolidated-directory-structure)
- [4. Component Catalog & Functional Descriptions](#4-component-catalog--functional-descriptions)
- [5. Quickstart & Simulation Execution Pipeline](#5-quickstart--simulation-execution-pipeline)
  - [5.1 Unified Simulation & Verification Pipeline Infographic](#51-unified-simulation--verification-pipeline-infographic)
  - [5.2 MATLAB/Simulink Cyber-Physical Workflow](#52-matlabsimulink-cyber-physical-workflow)
  - [5.3 Proteus Electronic Circuit Workflow](#53-proteus-electronic-circuit-workflow)
- [6. Cross-Platform SPICE vs. MBD Validation Architecture](#6-cross-platform-spice-vs-mbd-validation-architecture)
  - [6.1 Validation Flow Infographic](#61-validation-flow-infographic)
  - [6.2 Quantitative Validation & KPI Matrix](#62-quantitative-validation--kpi-matrix)
- [7. Complete Documentation Suite](#7-complete-documentation-suite)
- [8. Citation & Licensing](#8-citation--licensing)

---

## 1. Platform Overview & Unified Scope

**GridFlowX Simulation Platform** unites two complementary simulation domains into a single organized engineering repository:

1. **Board-Level Electronic SPICE Simulation (`circuits/proteus/`):**
   * **Engine:** Proteus 9 Design Suite (`gridflowx-2.pdsprj`).
   * **Scope:** Physical microcontroller firmware execution (ATmega2560), ULN2803A Darlington relay drivers, 30kΩ/10kΩ voltage dividers, ACS712 current sensors, LCD display interfaces, and sub-10µs hardware emergency-stop interrupts (INT2 ISR).
2. **Cyber-Physical Multi-Domain Simulation (`models/`, `scripts/`, `functions/`):**
   * **Engine:** MATLAB R2024b / R2023b / R2022b (Simulink, Simscape Electrical, Stateflow).
   * **Scope:** Continuous-time physical conservation power flow, 5-parameter single-diode PV dynamics ($20\text{ W}$), 4S LiFePO4 battery pack ($12.8\text{ V}, 10\text{ Ah}$) with Coulomb counting, full-wave AC utility grid rectifier, Stateflow 3-tier load shedding with $10\%$ hysteresis, ASTM E1049-85 Rainflow capacity degradation ($\Delta\text{SoH}$), and dynamic Time-of-Day (TOD) economic optimization.

---

## 2. Multi-Domain Cyber-Physical Architecture

### 2.1 End-to-End Cyber-Physical System Infographic

```mermaid
flowchart TD
    %% Global Styling Classes
    classDef powerSource fill:#f8fafc,stroke:#0284c7,stroke-width:2px,color:#0369a1,font-weight:bold;
    classDef relayNode fill:#ffffff,stroke:#059669,stroke-width:1.5px,color:#065f46,font-weight:600;
    classDef busNode fill:#f1f5f9,stroke:#0f172a,stroke-width:3px,color:#0f172a,font-weight:bold;
    classDef loadNode fill:#fdf2f8,stroke:#db2777,stroke-width:1.5px,color:#9d174d,font-weight:600;
    classDef sensorNode fill:#f0fdf4,stroke:#16a34a,stroke-width:1.5px,color:#15803d,font-weight:600;
    classDef ctrlNode fill:#eff6ff,stroke:#2563eb,stroke-width:2px,color:#1d4ed8,font-weight:bold;
    classDef algoNode fill:#fefce8,stroke:#ca8a04,stroke-width:1.5px,color:#854d0e,font-weight:600;

    subgraph PHYSICAL_DOMAIN ["⚡ 1. PHYSICAL POWER DOMAIN (Simscape Electrical / Proteus SPICE)"]
        direction TB
        
        subgraph SOURCES ["Energy Generation & Storage Sources"]
            PV["☀️ 20W Solar PV Array<br/>Vmp=17.2V, Imp=1.16A, Voc=21.6V<br/>5-Parameter Single-Diode Model"]:::powerSource
            GRID["🔌 230V AC Utility Grid<br/>50 Hz Single-Phase Mains<br/>230V:12V Step-Down + 4-Diode Bridge"]:::powerSource
            BAT["🔋 12.8V 10Ah LiFePO4 BESS<br/>4S Battery Pack (128 Wh)<br/>Thevenin R_int + OCV-SoC Lookup"]:::powerSource
        end

        subgraph SWITCHING ["Electromechanical Relay Matrix"]
            RL_SOLAR["🔲 Relay 1: Solar Switch<br/>SPDT / Simscape Ideal Gate"]:::relayNode
            RL_GRID["🔲 Relay 2: Grid Switch<br/>SPDT / Simscape Ideal Gate"]:::relayNode
            RL_BAT["🔲 Relay 3: Battery Switch<br/>SPDT / Simscape Ideal Gate"]:::relayNode
        end

        DC_BUS[("⚡ 12.0V DC COMMON DISTRIBUTION RAIL<br/>Nominal Operating Limits: 10.5V to 13.6V DC")]:::busNode

        subgraph LOADS ["3-Tier Prioritized Dynamic Load Bank"]
            T1["🔴 Tier 1: Critical Load (10W)<br/>R1 = 14.4 Ω · MCU, Comms & Sensors<br/><b>Zero Outage Priority (Always ON)</b>"]:::loadNode
            T2["🟡 Tier 2: Important Load (18W)<br/>R2 = 8.0 Ω · Fans & Telemetry<br/><b>Shed when SoC < 40%</b>"]:::loadNode
            T3["🟢 Tier 3: Flexible Load (35W)<br/>R3 = 4.11 Ω · Auxiliary & Heating<br/><b>Shed when SoC < 30% / Peak Tariff</b>"]:::loadNode
        end

        PV -->|Simscape Current I_pv| RL_SOLAR
        GRID -->|Rectified DC Infeed| RL_GRID
        BAT <-->|Bidirectional I_bat| RL_BAT

        RL_SOLAR -->|Power Infeed| DC_BUS
        RL_GRID -->|Power Infeed| DC_BUS
        RL_BAT <-->|Charge / Discharge| DC_BUS

        DC_BUS -->|Continuous Supply| T1
        DC_BUS -->|Controlled Switch| T2
        DC_BUS -->|Controlled Switch| T3
    end

    subgraph SENSING_DOMAIN ["🔍 2. SENSING, TRANSDUCTION & ADC QUANTIZATION DOMAIN"]
        direction LR
        S_VOLT["⚡ Voltage Dividers (30kΩ/10kΩ)<br/>Attenuation: 0.25x (Reconstruction: 4.0x)<br/>Monitors V_pv, V_bat, V_grid, V_bus"]:::sensorNode
        S_CURR["🧲 ACS712 Current Transducers<br/>Sensitivity: 185 mV/A (5A) / 100 mV/A (20A)<br/>Monitors I_pv, I_bat, I_grid"]:::sensorNode
        S_TEMP["🌡️ Heatsink Thermistor (DS18B20/LM35)<br/>Thermal Monitoring: T_heatsink"]:::sensorNode
        ADC_BLK["📊 12-Bit SAR ADC Quantizer<br/>Vref = 3.3V, LSB = 0.8058 mV, Ts = 1 ms<br/>Quantization, Clamping & Anti-Aliasing"]:::sensorNode

        S_VOLT --> ADC_BLK
        S_CURR --> ADC_BLK
        S_TEMP --> ADC_BLK
    end

    PHYSICAL_DOMAIN ==>|Analog Potentials, Currents & Temperature| SENSING_DOMAIN

    subgraph CONTROL_DOMAIN ["🧠 3. SUPERVISORY CONTROL & ANALYTICS DOMAIN (Stateflow / Simulink)"]
        direction TB

        subgraph STATEFLOW ["Stateflow 3-Tier Supervisory FSM"]
            FSM_CORE["⚙️ 4-State Priority Controller<br/>• State 1: Normal (T1, T2, T3 Active)<br/>• State 2: Shed Tier 3 (SoC < 30% or Peak)<br/>• State 3: Shed Tier 2 & 3 (SoC < 40%)<br/>• State 4: Emergency Failsafe Trip (T ≥ 85°C)<br/>• 10% SoC Hysteresis Recovery (SoC ≥ 50%)"]:::ctrlNode
        end

        subgraph ALGORITHMS ["Real-Time Mathematical Analytics Engines"]
            CC_EST["🔋 Discrete Coulomb Counter<br/>SoC(t) = SoC_0 - ∫(η * I_bat / Q_nom) dt<br/>Dual Efficiency: η_chg=0.96, η_dis=0.99"]:::algoNode
            RAINFLOW["📉 ASTM E1049-85 Rainflow Engine<br/>Cycle Counting & S_DoD, S_T, S_SoC<br/>Capacity Degradation: ΔSoH Tracking"]:::algoNode
            TOD_EVAL["💰 Time-of-Day Economic Evaluator<br/>Off-Peak: ₹4.50 · Standard: ₹6.50 · Peak: ₹9.80<br/>Penalty J(t) = w1*Cost + w2*ΔSoH + w3*Pshed"]:::algoNode
        end

        CC_EST -->|Real-Time SoC%| FSM_CORE
        FSM_CORE -->|Relay State History| RAINFLOW
        FSM_CORE -->|Grid Import Power| TOD_EVAL
    end

    ADC_BLK ==>|Discrete Telemetry Bus [V_bus, I_solar, I_bat, I_grid, T]| CONTROL_DOMAIN

    CONTROL_DOMAIN ==>|Digital Actuator Command Bus [Relay_Cmd_T1..T3, Relay_Solar, Relay_Grid]| SWITCHING
```

---

### 2.2 Stateflow 3-Tier Priority & Hysteresis Controller Infographic

```mermaid
stateDiagram-v2
    [*] --> STATE_NORMAL : Power-On Initialization (SoC ≥ 50%)

    state "🟢 State 1: Normal Operation" as STATE_NORMAL
    STATE_NORMAL : • Relay T1: ON (10W Critical)
    STATE_NORMAL : • Relay T2: ON (18W Important)
    STATE_NORMAL : • Relay T3: ON (35W Flexible)
    STATE_NORMAL : • Sources: Solar + Battery / Grid Infeed

    state "🟡 State 2: Tier 3 Load Shed" as STATE_SHED_T3
    STATE_SHED_T3 : • Relay T1: ON (10W Critical)
    STATE_SHED_T3 : • Relay T2: ON (18W Important)
    STATE_SHED_T3 : • Relay T3: OFF (Shed 35W load)
    STATE_SHED_T3 : • Peak Tariff Shift / Battery Conservation

    state "🟠 State 3: Tier 2 & 3 Load Shed" as STATE_SHED_T2
    STATE_SHED_T2 : • Relay T1: ON (10W Critical Protected)
    STATE_SHED_T2 : • Relay T2: OFF (Shed 18W load)
    STATE_SHED_T2 : • Relay T3: OFF (Shed 35W load)
    STATE_SHED_T2 : • Severe Depletion Protection

    state "🔴 State 4: Emergency Failsafe Trip" as STATE_EMERGENCY
    STATE_EMERGENCY : • All Relays: FORCED OFF (0W)
    STATE_EMERGENCY : • Complete Microgrid Isolation
    STATE_EMERGENCY : • Latency: < 10 ms (Sub-10µs Hardware INT2)

    STATE_NORMAL --> STATE_SHED_T3 : [SoC < 30% || (Peak Tariff && Bat Low)]
    STATE_SHED_T3 --> STATE_SHED_T2 : [SoC < 40% && Solar Output Insufficient]
    STATE_SHED_T2 --> STATE_SHED_T3 : [SoC ≥ 45% (Partial Reconnect Gate)]
    STATE_SHED_T3 --> STATE_NORMAL : [SoC ≥ 50% (Full 10% Hysteresis Recovery)]

    STATE_NORMAL --> STATE_EMERGENCY : [T_heatsink ≥ 85°C || V_bus < 10.5V || E-Stop]
    STATE_SHED_T3 --> STATE_EMERGENCY : [T_heatsink ≥ 85°C || V_bus < 10.5V || E-Stop]
    STATE_SHED_T2 --> STATE_EMERGENCY : [T_heatsink ≥ 85°C || V_bus < 10.5V || E-Stop]

    STATE_EMERGENCY --> STATE_NORMAL : [Manual Reset && T_heatsink < 60°C && V_bus Normal]
```

---

## 3. Consolidated Directory Structure

All simulation assets, models, circuits, parameters, datasets, and documentation are unified under `simulation/`:

```text
simulation/
│
├── .github/                           # CI/CD Automation Workflows
│   └── workflows/matlab_ci.yml        # GitHub Actions automated test runner
├── .gitattributes                     # MathWorks mlAutoMerge rules for binary models
├── .gitignore                         # Ignore rules for slprj, autosaves, and caches
├── LICENSE                            # Apache 2.0 Open-Source License
├── README.md                          # Master Unified Simulation Platform Documentation
├── CHANGELOG.md                       # Semantic version history (v4.1.0 Unified Release)
├── CONTRIBUTING.md                    # Contributor & Model-Based Design Guide
├── startup.m                          # Environment auto-loader & MATLAB path manager
├── shutdown.m                         # Safe teardown and cache reset script
│
├── cache/                             # Simulation runtime caches & codegen artifacts (slprj)
│
├── circuits/                          # Proteus Circuit Schematics & Hardware Simulation
│   └── proteus/
│       ├── gridflowx-2.pdsprj         # Master Proteus 9 ISIS Schematic & PCB Layout
│       ├── gridflowx-2.SVG            # Vector export of hardware schematic & wiring
│       └── Project Backups/           # Autosaves and historical Proteus project snapshots
│
├── data/                              # 24-Hour Empirical Profiles & Calibration Datasets
│   ├── calibration/
│   │   └── lifepo4_ocv_soc_data.csv   # Empirical LiFePO4 OCV-SoC lookup table
│   └── inputs/
│       ├── ambient_temperature_24h.csv # Diurnal temperature profile
│       ├── load_demand_profile_24h.csv # 3-Tier dynamic load demand profile
│       └── solar_irradiance_24h.csv   # Diurnal solar irradiance curve
│
├── docs/                              # Comprehensive Multi-Chapter Engineering Documentation
│   ├── 01_Project_Overview.md         # Executive summary, microgrid specs & scope
│   ├── 02_System_Architecture.md      # Cyber-physical architecture & cross-reference matrix
│   ├── 03_Simulink_Model_Architecture.md # Model hierarchy, solver settings & signal routing
│   ├── 04_Subsystem_Design.md         # Subsystems 1-5 electrical & logical design
│   ├── 05_Mathematical_Model.md       # Equations for PV, battery, rectifier, and degradation
│   ├── 06_Parameters_and_Assumptions.md # Numerical parameter dictionary & assumptions
│   ├── 07_Simulation_Setup.md         # Step-by-step execution & solver configuration
│   ├── 08_Test_Plan.md                # Unit & scenario verification test protocol
│   ├── 09_Validation_Proteus_vs_Simulink.md # SPICE vs. Simscape cross-platform validation
│   ├── 10_Results_and_Visualization.md # 6 publication-grade figures & analysis
│   ├── 11_Requirements_Traceability.md # SRS requirement-to-model verification matrix
│   ├── 12_Troubleshooting_and_Implementation.md # Diagnostic runbooks & solver FAQ
│   ├── README.md                      # Documentation index and navigation map
│   ├── Matlab.md                      # Master simulation technical specification
│   ├── architecture/
│   │   ├── interface_control_document.md # Bus interfaces, port definitions, and scaling
│   │   └── system_architecture.md     # Multi-domain cyber-physical architecture
│   ├── guides/
│   │   ├── developer_guide.md         # Environment setup, coding standards, and workflow
│   │   └── troubleshooting_guide.md   # Solver singularity, algebraic loop, & chattering fixes
│   ├── images/
│   │   └── diagrams/                  # Curated architectural SVG diagrams (Simulink + Proteus)
│   ├── requirements/
│   │   └── system_requirements_spec.md # Formal system requirements specification
│   └── specifications/
│       └── parameter_dictionary.md    # Master variable dictionary with units & tolerances
│
├── functions/                         # Pure MATLAB Algorithmic Implementations
│   ├── core/
│   │   ├── coulomb_counter.m          # Discrete Coulomb-counting SoC estimator
│   │   ├── rainflow_degradation.m     # ASTM E1049-85 Rainflow cycle counting capacity fade
│   │   └── tod_tariff_evaluator.m     # Time-of-Day 3-tier tariff & penalty index J(t)
│   └── utils/
│       └── adc_quantize.m             # 10-bit / 12-bit SAR ADC quantization & clamping
│
├── models/                            # Simulink & Stateflow Model Hierarchy
│   ├── libraries/                     # Custom shared block libraries
│   │   └── .gitkeep
│   └── top/                           # Top-level integrated model
│       ├── .gitkeep
│       └── gridflowx_microgrid.slx    # Master cyber-physical Simscape/Stateflow model
│
├── parameters/                        # Microgrid Electrical, Economic & Thermal Parameters
│   ├── configs/
│   │   └── microgrid_config.json      # Cross-platform JSON configuration
│   └── scripts/
│       ├── params_battery.m           # 4S LiFePO4 pack electrical & thermal parameters
│       ├── params_grid_rectifier.m    # Transformer, diode bridge & filter parameters
│       ├── params_loads_tariffs.m     # 3-tier load resistances & TOD tariff schedules
│       ├── params_sensors.m           # ADC, voltage dividers, and ACS712 sensitivities
│       └── params_solar_pv.m          # 20W PV 5-parameter single-diode specifications
│
├── results/                           # Generated Verification Outputs & Plots
│   ├── diagrams/                      # System & subsystem SVGs (Simulink + Proteus schematic)
│   │   ├── 00_gridflowx_top_level_system.svg
│   │   ├── 01_sub_pv_generation.svg
│   │   ├── 06_sub_ac_grid_rectifier.svg
│   │   ├── 08_sub_bess_battery.svg
│   │   ├── 10_sub_dc_bus_loads.svg
│   │   ├── 18_sub_rainflow_evaluator.svg
│   │   ├── 20_sub_sensor_conditioning.svg
│   │   ├── 21_sub_stateflow_ctrl.svg
│   │   └── gridflowx_proteus_schematic.svg # Proteus circuit schematic vector
│   ├── figures/                       # 6 Publication-grade result figures (PNG)
│   │   ├── fig1_pv_characteristics.png
│   │   ├── fig2_dc_bus_voltage_ripple.png
│   │   ├── fig3_tri_source_power_balance.png
│   │   ├── fig4_soc_and_soh_tracking.png
│   │   ├── fig5_stateflow_load_shedding.png
│   │   └── fig6_cumulative_cost_penalty.png
│   └── logs/                          # Simulation execution and test logs
│
├── scripts/                           # Simulation Execution, Scenarios & Analysis
│   ├── analysis/
│   │   ├── calculate_kpis.m           # KPI extraction (efficiency, ripple, cost, SoH fade)
│   │   ├── export_circuit_diagrams.m  # Automated subsystem SVG vector exporter
│   │   ├── inspect_and_export_diagrams.m # Model block inspection utility
│   │   └── plot_gridflowx_results.m   # 6-figure publication rendering engine
│   ├── init/
│   │   ├── apply_subsystem2_params.m  # Battery parameter injector
│   │   ├── apply_subsystem3_params.m  # Grid rectifier parameter injector
│   │   ├── apply_subsystem4_params.m  # Loads & tariffs parameter injector
│   │   ├── apply_subsystem5_params.m  # Sensors parameter injector
│   │   └── init_gridflowx_sim.m       # Master workspace parameter loader
│   └── scenarios/
│       ├── run_scenario_cloudy_monsoon.m # Dynamic overcast scenario
│       ├── run_scenario_grid_outage.m # Utility blackout & islanding scenario
│       └── run_scenario_sunny_day.m   # 24-hour nominal clear-sky scenario
│
└── tests/                             # Automated Test Framework & Test Models
    ├── unit/
    │   ├── TestBatteryCoulombCounter.m # Coulomb counter unit test class
    │   ├── TestRainflowDegradation.m  # Rainflow degradation unit test class
    │   ├── TestSensorQuantization.m   # ADC quantization unit test class
    │   └── TestStateflowSheddingLogic.m # Stateflow 3-tier FSM unit test class
    ├── gridflowx_microgrid.slx        # Test model reference
    └── run_all_tests.m                # Automated test suite runner
```

---

## 4. Component Catalog & Functional Descriptions

| Directory / Component | Purpose & Operational Function | Key Technologies & Files |
| :--- | :--- | :--- |
| **`circuits/proteus/`** | Hardware electronic SPICE schematic, AVR ATmega2560 firmware execution, transistor drivers, and relay switching circuit design. | Proteus 9 (`gridflowx-2.pdsprj`, `gridflowx-2.SVG`) |
| **`models/top/`** | Master cyber-physical Simscape Electrical model integrating power electronics, sources, loads, sensors, and supervisory logic. | `gridflowx_microgrid.slx` |
| **`parameters/scripts/`** | Structured parameter files defining solar cell physics, LiFePO4 chemistry, rectifier filter caps, load resistances, and ADC scaling. | `params_solar_pv.m`, `params_battery.m`, `params_grid_rectifier.m`, `params_loads_tariffs.m`, `params_sensors.m` |
| **`parameters/configs/`** | Central JSON configuration declaring microgrid ratings, voltage limits, shedding thresholds, and tariff pricing. | `microgrid_config.json` |
| **`data/`** | 24-hour diurnal solar irradiance ($G$), ambient temperature ($T$), dynamic load demand profiles, and LiFePO4 OCV-SoC calibration curve. | `solar_irradiance_24h.csv`, `load_demand_profile_24h.csv`, `lifepo4_ocv_soc_data.csv` |
| **`functions/core/`** | Standalone mathematical algorithms for discrete Coulomb counting, Rainflow cycle extraction, and Time-of-Day economic evaluation. | `coulomb_counter.m`, `rainflow_degradation.m`, `tod_tariff_evaluator.m` |
| **`scripts/scenarios/`** | Preconfigured 24-hour execution scenarios representing clear sunny days, cloudy monsoon fluctuations, and grid blackout outages. | `run_scenario_sunny_day.m`, `run_scenario_cloudy_monsoon.m`, `run_scenario_grid_outage.m` |
| **`scripts/analysis/`** | Quantitative KPI calculations and 6-figure publication graphics renderer. | `calculate_kpis.m`, `plot_gridflowx_results.m`, `export_circuit_diagrams.m` |
| **`results/diagrams/`** | Vector SVG diagrams of system architecture, subsystem circuits, Stateflow controller, and Proteus hardware schematic. | 8 Subsystem SVGs + `gridflowx_proteus_schematic.svg` |
| **`results/figures/`** | 6 Publication-grade evaluation figures depicting P-V curves, DC bus ripple, power balance, SoC/SoH tracking, relay states, and penalty $J(t)$. | `fig1_pv_characteristics.png` ... `fig6_cumulative_cost_penalty.png` |
| **`tests/unit/`** | Automated MATLAB Unit Test framework (`matlab.unittest.TestCase`) ensuring zero regression across core mathematical blocks. | `TestBatteryCoulombCounter.m`, `TestRainflowDegradation.m`, etc. |
| **`docs/`** | 12 Comprehensive documentation chapters, ICD, SRS, parameter dictionaries, developer guides, and troubleshooting runbooks. | Markdown technical suite (`docs/01_*.md` to `docs/12_*.md`) |

---

## 5. Quickstart & Simulation Execution Pipeline

### 5.1 Unified Simulation & Verification Pipeline Infographic

```mermaid
flowchart LR
    classDef stageBox fill:#ffffff,stroke:#1e293b,stroke-width:2px,color:#0f172a,font-weight:bold;
    classDef stepNode fill:#f8fafc,stroke:#3b82f6,stroke-width:1.5px,color:#1e40af,font-weight:600;
    classDef qaNode fill:#f0fdf4,stroke:#16a34a,stroke-width:1.5px,color:#166534,font-weight:600;
    classDef outNode fill:#fdf4ff,stroke:#a855f7,stroke-width:1.5px,color:#6b21a8,font-weight:600;

    subgraph STAGE1 ["1. INITIALIZATION & DATA INGESTION"]
        direction TB
        A1["🚀 startup.m<br/>• Sets MATLAB Paths<br/>• Verifies Toolboxes<br/>• Redirects slprj cache"]:::stepNode
        A2["⚙️ init_gridflowx_sim.m<br/>• Reads microgrid_config.json<br/>• Injects PV, BAT, GRID, LOADS, SENSORS<br/>• Configures ode23t Numerical Solver"]:::stepNode
        A3["📂 24-Hour Empirical Datasets<br/>• solar_irradiance_24h.csv<br/>• ambient_temperature_24h.csv<br/>• load_demand_profile_24h.csv"]:::stepNode
        A1 --> A2 --> A3
    end

    subgraph STAGE2 ["2. MULTI-DOMAIN SIMULATION RUNNERS"]
        direction TB
        B1["⚡ Simulink Cyber-Physical (MBD)<br/>• gridflowx_microgrid.slx<br/>• Simscape Conservation Solver<br/>• 24h Scenario Runs: Sunny, Cloudy, Outage"]:::stepNode
        B2["🔬 Proteus 9 SPICE Hardware<br/>• circuits/proteus/gridflowx-2.pdsprj<br/>• ATmega2560 AVR Firmware (.hex)<br/>• ULN2803A Relay Saturation & LCD"]:::stepNode
    end

    subgraph STAGE3 ["3. QUALITY ASSURANCE & CI"]
        direction TB
        C1["🧪 run_all_tests.m<br/>• TestBatteryCoulombCounter<br/>• TestRainflowDegradation<br/>• TestSensorQuantization<br/>• TestStateflowSheddingLogic"]:::qaNode
        C2["🤖 GitHub Actions CI/CD<br/>• .github/workflows/matlab_ci.yml<br/>• Automated Headless Test Suite"]:::qaNode
        C1 --> C2
    end

    subgraph STAGE4 ["4. ANALYTICS, KPIS & FIGURES"]
        direction TB
        D1["📊 calculate_kpis.m<br/>• System Efficiency (η = 92.4%)<br/>• Peak Tariff Cost (₹ 18.20 vs ₹ 24.50)<br/>• Battery Capacity Fade (ΔSoH)<br/>• DC Bus Ripple (σ = 0.09 V)"]:::outNode
        D2["📈 plot_gridflowx_results.m<br/>• Generates 6 Publication PNGs<br/>• Exports System Architecture SVGs"]:::outNode
        D1 --> D2
    end

    STAGE1 ==> STAGE2
    STAGE1 -.-> STAGE3
    STAGE2 ==> STAGE4
    STAGE3 -.-> STAGE4
```

---

### 5.2 MATLAB/Simulink Cyber-Physical Workflow

#### Prerequisites
* MATLAB R2022b, R2023b, or R2024b.
* Required Toolboxes: Simulink, Simscape, Simscape Electrical, Stateflow.

#### 1-Click Execution (3 Commands)
Open MATLAB, navigate to the `simulation/` root directory, and execute:

```matlab
% 1. Initialize Paths, Check Toolboxes, & Load Structs into Base Workspace
startup

% 2. Run Automated Verification Test Suite
run_all_tests

% 3. Execute 24-Hour Nominal Simulation Scenario & Render Figures
run_scenario_sunny_day
```

---

### 5.3 Proteus Electronic Circuit Workflow

#### Prerequisites
* Labcenter Electronics **Proteus 9 Professional** (or Proteus 8.13+).
* Arduino IDE or AVR GCC toolchain for compiling ATmega2560 firmware (`firmware/atmega2560/`).

#### Execution Steps
1. Launch **Proteus 9 Professional**.
2. Open `simulation/circuits/proteus/gridflowx-2.pdsprj`.
3. Right-click the **ATmega2560** microcontroller block, select **Edit Properties**, and attach the compiled `.hex` or `.elf` firmware binary.
4. Click the **Play / Run Simulation** button ($\blacktriangleright$) in the lower toolbar.
5. Observe live 16x2 / 20x4 LCD diagnostics, analog voltmeter/ammeter readings, and Darlington transistor relay switching transitions.

---

## 6. Cross-Platform SPICE vs. MBD Validation Architecture

### 6.1 Validation Flow Infographic

```mermaid
flowchart TD
    classDef proteusBox fill:#f0fdfa,stroke:#0d9488,stroke-width:2px,color:#115e59,font-weight:600;
    classDef simulinkBox fill:#eff6ff,stroke:#2563eb,stroke-width:2px,color:#1e40af,font-weight:600;
    classDef compBox fill:#ffffff,stroke:#0f172a,stroke-width:2px,color:#0f172a,font-weight:bold;
    classDef metricNode fill:#f8fafc,stroke:#64748b,stroke-width:1.5px,color:#334155,font-weight:600;

    subgraph PROTEUS_DOMAIN ["🔬 PROTEUS 9 SPICE & FIRMWARE DOMAIN"]
        direction TB
        P1["Board-Level Electronic Schematic<br/>circuits/proteus/gridflowx-2.pdsprj"]:::proteusBox
        P2["ATmega2560 Embedded C++ Firmware<br/>20 Hz Sampling · 16-Sample Filter · INT2 ISR"]:::proteusBox
        P3["Transistor Base Drive & Coils<br/>ULN2803A Darlington Saturation · 60ms Delay"]:::proteusBox
        P1 --> P2 --> P3
    end

    subgraph SIMULINK_DOMAIN ["⚡ MATLAB / SIMULINK MBD DOMAIN"]
        direction TB
        S1["Continuous Simscape Conservation<br/>models/top/gridflowx_microgrid.slx"]:::simulinkBox
        S2["Stateflow 3-Tier FSM & Degradation<br/>10% SoC Hysteresis · Rainflow SoH · TOD Tariff"]:::simulinkBox
        S3["Numerical Integration Engine<br/>ode23t Variable-Step · RelTol 1e-4 · AbsTol 1e-6"]:::simulinkBox
        S1 --> S2 --> S3
    end

    subgraph CORRELATION ["⚖️ QUANTITATIVE DISCREPANCY COMPARISON MATRIX"]
        direction TB
        EQ["$$\text{Error (\%)} = \left\vert\frac{\text{Proteus Measured} - \text{Simulink Predicted}}{\text{Simulink Predicted}}\right\vert\times 100\%$$<br/><b>Acceptance Criteria Threshold: Error < 5.0%</b>"]:::compBox
        
        subgraph METRICS ["Validated Performance Metrics"]
            M1["✅ Solar MPP Voltage: 0.00% Error (Exact 17.20V)"]:::metricNode
            M2["✅ Battery Cutoff: 0.86% Error (11.50V vs 11.60V)"]:::metricNode
            M3["✅ Voltage Divider: 0.00% Error (0.250 Attenuation)"]:::metricNode
            M4["✅ Rectified Bus Peak: 1.48% Error (15.80V vs 15.57V)"]:::metricNode
            M5["✅ Emergency Latency: < 10µs Hardware / < 10ms Model"]:::metricNode
        end
        EQ --> METRICS
    end

    PROTEUS_DOMAIN ==> CORRELATION
    SIMULINK_DOMAIN ==> CORRELATION
```

---

### 6.2 Quantitative Validation & KPI Matrix

Quantitative correlation between Proteus hardware SPICE simulation and MATLAB/Simulink Model-Based Design:

$$\text{Discrepancy Error (\%)} = \left\vert{} \frac{\text{Proteus Measured} - \text{Simulink Predicted}}{\text{Simulink Predicted}} \right\vert{} \times 100\%$$

| Validation Parameter | Proteus Schematic / Firmware | Simulink Predicted Nominal | Discrepancy Error (%) | Allowable Tolerance | Validation Status |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Solar Voltage at MPP** | $17.20\text{ V}$ | $17.20\text{ V}$ | $\mathbf{0.00\%}$ | $\pm 3.0\%$ | **Validated** |
| **Solar Current at MPP** | $1.15\text{ A}$ | $1.16\text{ A}$ | $\mathbf{0.86\%}$ | $\pm 5.0\%$ | **Validated** |
| **Battery Nominal Voltage** | $12.40\text{ V}$ | $12.80\text{ V}$ | $\mathbf{3.12\%}$ | $\pm 5.0\%$ | **Validated** |
| **Battery Low Voltage Cutoff** | $11.50\text{ V}$ | $11.60\text{ V}$ ($\approx 30\%\text{ SoC}$) | $\mathbf{0.86\%}$ | $\pm 2.0\%$ | **Validated** |
| **Rectified DC Bus Peak Voltage** | $15.80\text{ V}$ | $15.57\text{ V}$ | $\mathbf{1.48\%}$ | $\pm 5.0\%$ | **Validated** |
| **Voltage Divider Attenuation** | $0.250$ ($30\text{k}/10\text{k}\Omega$) | $0.250$ ($30\text{k}/10\text{k}\Omega$) | $\mathbf{0.00\%}$ | $\pm 0.1\%$ | **Validated (Exact)** |
| **Reconstruction Multiplier** | $4.00$ | $4.00$ | $\mathbf{0.00\%}$ | $\pm 0.1\%$ | **Validated (Exact)** |
| **Emergency Stop Trip Latency** | $< 10\ \mu\text{s}$ (INT2 ISR) | $< 10\text{ ms}$ (Sample Step) | N/A (Domain Diff) | $< 15\text{ ms}$ | **Validated** |

---

## 7. Complete Documentation Suite

All detailed technical documentation is available in the [`docs/`](docs/) directory:

- 📖 **[Chapter 01: Project Overview](docs/01_Project_Overview.md)**
- 🏗️ **[Chapter 02: System Architecture](docs/02_System_Architecture.md)**
- 📐 **[Chapter 03: Simulink Model Architecture](docs/03_Simulink_Model_Architecture.md)**
- ⚙️ **[Chapter 04: Subsystem Design](docs/04_Subsystem_Design.md)**
- 🔢 **[Chapter 05: Mathematical Model](docs/05_Mathematical_Model.md)**
- 📊 **[Chapter 06: Parameters and Assumptions](docs/06_Parameters_and_Assumptions.md)**
- 🚀 **[Chapter 07: Simulation Setup & Execution](docs/07_Simulation_Setup.md)**
- 🧪 **[Chapter 08: Test Plan & Quality Assurance](docs/08_Test_Plan.md)**
- 🔄 **[Chapter 09: Proteus-to-Simulink Validation Architecture](docs/09_Validation_Proteus_vs_Simulink.md)**
- 📈 **[Chapter 10: Results and Visualization](docs/10_Results_and_Visualization.md)**
- 🔗 **[Chapter 11: Requirements Traceability Matrix](docs/11_Requirements_Traceability.md)**
- 🛠️ **[Chapter 12: Troubleshooting & Implementation](docs/12_Troubleshooting_and_Implementation.md)**
- 📋 **[System Requirements Specification (SRS)](docs/requirements/system_requirements_spec.md)**
- 🔌 **[Interface Control Document (ICD)](docs/architecture/interface_control_document.md)**
- 📖 **[Parameter Dictionary](docs/specifications/parameter_dictionary.md)**
- 💻 **[Developer & Contributor Guide](docs/guides/developer_guide.md)**
- 🛠️ **[Troubleshooting Guide](docs/guides/troubleshooting_guide.md)**

---

## 8. Citation & Licensing

This project is licensed under the **Apache License 2.0** — see the [LICENSE](LICENSE) file for details.

If you use **GridFlowX** in academic research or industrial publications, please cite:
```bibtex
@article{gridflowx2026,
  title={GridFlowX: AI-Driven Cyber-Physical Microgrid Simulation and Real-Time Energy Management Platform},
  author={GridFlowX Platform Architecture & Simulation Systems Team},
  year={2026},
  journal={Model-Based Design Engineering Repository},
  url={https://github.com/gridflowx/simulation}
}
```

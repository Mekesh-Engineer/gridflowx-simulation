# ⚡ GridFlowX: MATLAB/Simulink Master Documentation Hub

> **Publication-Grade Cyber-Physical Microgrid Simulation, Subsystem Design, Mathematical Foundations, Parameter Traceability, and Validation Specification**  
> **Project:** GridFlowX — AI-Driven Smart Microgrid Monitoring and Management Platform  
> **Version:** 4.0 · **Target Environment:** MATLAB R2022b / R2023b / R2024b (Simulink, Simscape Electrical, Stateflow)  
> **Classification:** Engineering Implementation Blueprint · HIL Benchmarking Specification · Recruiter & Academic Portfolio

---

## 📑 Documentation Structure & Navigation

This documentation suite provides a complete, implementation-ready blueprint for designing, simulating, testing, debugging, and validating the **GridFlowX** MATLAB/Simulink cyber-physical microgrid model.

```text
docs/
│
├── 📖 README.md                                  # Master Documentation Index & Reading Guide (This File)
│
├── 📋 01_Project_Overview.md                     # Executive Charter, Purpose, Scope, HIL Setup & Research Roadmap
├── 🏗️ 02_System_Architecture.md                  # Cyber-Physical Topology, Proteus vs Simulink Abstraction & Cross-Ref
├── 📐 03_Simulink_Model_Architecture.md          # Top-Level Simulink Hierarchy, Physical/Logical Buses & Port Matrix
├── 🔌 04_Subsystem_Design.md                     # Block-by-Block Design for all 7 Subsystems (Parameters, Wiring, Purpose)
├── 🔢 05_Mathematical_Model.md                   # Complete Governing Equations (PV, BESS, Rainflow, Tariff, Quantization)
├── 📊 06_Parameters_and_Assumptions.md           # Master Parameter Database & End-to-End Source Traceability Matrix
├── ⚙️ 07_Simulation_Setup.md                     # Solver Configuration, Initialization Pipeline & 24h Scenarios
├── 🧪 08_Test_Plan.md                            # Comprehensive Test Matrix, Unit Harnesses & Acceptance Criteria
├── 🔄 09_Validation_Proteus_vs_Simulink.md       # Proteus-to-Simulink Validation Architecture & Discrepancy Matrix
├── 📈 10_Results_and_Visualization.md            # Architectural Diagrams & 6 Verification Plots Specification
├── 🎯 11_Requirements_Traceability.md            # End-to-End Requirements Traceability Matrix (SRS to Test to Output)
├── 🛠️ 12_Troubleshooting_and_Implementation.md   # Solver Diagnostics, Gaps Analysis, Task Priorities & Final Checklist
│
├── 📘 Matlab.md                                  # Consolidated All-in-One Master Reference Specification
├── 🏗️ architecture/                              # ICD & Multi-Domain System Architecture Docs
├── 💻 guides/                                    # Developer & Troubleshooting Runbooks
├── 📋 requirements/                              # Formal System Requirements Specification (SRS)
└── 📊 specifications/                            # Parameter Dictionary & Numerical Tolerances
```

---

## 🚀 Quick Reading Paths by Role

| Engineer / Stakeholder | Primary Recommended Reading Path |
| :--- | :--- |
| **Simulink Model Developer** | `03_Simulink_Model_Architecture.md` $\to$ `04_Subsystem_Design.md` $\to$ `05_Mathematical_Model.md` $\to$ `07_Simulation_Setup.md` $\to$ `12_Troubleshooting_and_Implementation.md` |
| **Control & AI Engineer** | `01_Project_Overview.md` $\to$ `04_Subsystem_Design.md` (Subsystems 5 & 6) $\to$ `05_Mathematical_Model.md` $\to$ `08_Test_Plan.md` |
| **Hardware / Proteus Engineer** | `02_System_Architecture.md` $\to$ `06_Parameters_and_Assumptions.md` $\to$ `09_Validation_Proteus_vs_Simulink.md` |
| **Verification & QA Lead** | `08_Test_Plan.md` $\to$ `09_Validation_Proteus_vs_Simulink.md` $\to$ `11_Requirements_Traceability.md` |
| **Lead Architect / Reviewer** | `01_Project_Overview.md` $\to$ `02_System_Architecture.md` $\to$ `10_Results_and_Visualization.md` $\to$ `12_Troubleshooting_and_Implementation.md` |

---

## ⚡ Quickstart Execution Workflow

To load parameters, execute unit verification tests, and run a 24-hour simulation run in MATLAB:

```matlab
% Step 1: Initialize workspace paths, cache folders, and parameter structs
startup;

% Step 2: Run automated unit verification test suite (100% pass required)
run_all_tests;

% Step 3: Execute the 24-hour Clear-Sky Sunny Day simulation scenario
run_scenario_sunny_day;

% Step 4: Render all 6 publication-ready verification figures
plot_gridflowx_results;
```

---

## 📂 Summary of Documentation Chapters

### [01. Project Overview](01_Project_Overview.md)
Formalizes the microgrid problem domain, tri-source power routing, 3-tier prioritized load shedding hierarchy, Rainflow-Arrhenius electro-thermal battery health modeling, Pareto multi-objective reinforcement learning optimization, Hardware-in-the-Loop (HIL) benchtop experimental methodology, and academic/patent deliverables.

### [02. System Architecture](02_System_Architecture.md)
Establishes the cyber-physical system architecture across physical power, signal conditioning, and supervisory control domains. Maps the relationship and abstraction boundaries between the **Proteus 9 Professional** SPICE/embedded simulation and the **MATLAB/Simulink** continuous/discrete power simulation.

### [03. Simulink Model Architecture](03_Simulink_Model_Architecture.md)
Defines the top-level Simulink model (`gridflowx_microgrid.slx`), modular subsystem references, Simscape physical conservation networks, digital telemetry buses, actuator control command buses, and base workspace data bindings.

### [04. Subsystem Design](04_Subsystem_Design.md)
Provides exhaustive, block-by-block design specifications for all seven core subsystems:
1. **Solar PV Generation Subsystem** (`sub_pv_generation.slx`)
2. **Battery Energy Storage System (BESS) & Coulomb Counter** (`sub_bess_battery.slx`)
3. **Municipal AC Utility Grid & Step-Down Rectifier** (`sub_ac_grid_rectifier.slx`)
4. **DC Common Bus & 3-Tier Priority Load Bank** (`sub_dc_bus_loads.slx`)
5. **Sensors & Signal Conditioning Subsystem** (`sub_sensor_conditioning.slx`)
6. **Stateflow 3-Tier Supervisory Controller** (`sub_stateflow_controller.slx`)
7. **Rainflow SoH Degradation Engine & Multi-Objective Evaluator** (`sub_rainflow_evaluator.slx`)

### [05. Mathematical Model](05_Mathematical_Model.md)
Presents all theoretical derivations and governing equations: 5-parameter single-diode PV equations, Coulomb counting with charge/discharge efficiencies ($\eta_c$), modified Shepherd-Thevenin battery dynamics, Rainflow cycle extraction with Arrhenius thermal and SoC stress factors, full-wave rectification ripple formulations, and Pareto multi-objective composite cost index $J(t)$.

### [06. Parameters and Assumptions](06_Parameters_and_Assumptions.md)
Provides the Master Parameter Database spanning electrical ratings, energy storage, converter, load tier, sensor, control, tariff, and optimization weights. Contains the complete **Parameter Source Traceability Matrix** tracing every numeric value back to its project source file and line.

### [07. Simulation Setup](07_Simulation_Setup.md)
Documents solver configuration (`ode23t`, variable step, max step $1.0\text{ ms}$, relative tolerance $10^{-4}$), zero-crossing management, workspace initialization workflow (`startup.m` $\to$ `init_gridflowx_sim.m`), and defines 3 distinct 24-hour test scenarios (Sunny Day, Cloudy Monsoon, Grid Outage).

### [08. Test Plan](08_Test_Plan.md)
Specifies the complete verification matrix covering unit tests, subsystem tests, integration tests, boundary-condition tests, and fault-injection scenarios with quantitative pass/fail acceptance criteria.

### [09. Validation Proteus vs. Simulink](09_Validation_Proteus_vs_Simulink.md)
Outlines the cross-platform validation strategy between Proteus (component-level SPICE + ATmega2560 firmware) and Simulink (dynamic multi-domain energy balance). Contains the quantitative discrepancy matrix and tolerance thresholds.

### [10. Results and Visualization](10_Results_and_Visualization.md)
Defines 10 mandatory system and architectural diagrams along with detailed specifications for the 6 publication-grade simulation verification plots generated by `plot_gridflowx_results.m`.

### [11. Requirements Traceability](11_Requirements_Traceability.md)
Provides the end-to-end Requirements Traceability Matrix linking IEEE/SRS requirements to design subsystems, parameters, test cases, and simulation outputs.

### [12. Troubleshooting and Implementation](12_Troubleshooting_and_Implementation.md)
Covers algebraic loop prevention, numerical convergence diagnostics, an explicit audit of Current Project Gaps, a prioritized task implementation roadmap (Critical, High, Medium, Low), and the Final Simulink Implementation Checklist.

---

_GridFlowX Platform Architecture & Simulation Systems Team · June 2026_

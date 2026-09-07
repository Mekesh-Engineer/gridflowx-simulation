# 💻 Developer & Contributor Guide

> **Project:** GridFlowX — Microgrid Simulation & Modeling  
> **Document ID:** `GFX-DEV-v3.0` · **Target:** MATLAB R2022b / R2023b / R2024b

---

## 1. Development Environment Setup

1. **Prerequisites:**
   * MATLAB R2022b or later (R2024b recommended).
   * Toolboxes: Simulink, Simscape, Simscape Electrical, Stateflow.
   * Git (configured for line ending LF and MATLAB merge tools).

2. **Opening the Project:**
   * **MATLAB / Simulink:**
     ```matlab
     cd 'path/to/simulation'
     startup; % Automatically adds paths, sets cache folders, and loads parameters
     ```
   * **Proteus SPICE Schematic:**
     Open `circuits/proteus/gridflowx-2.pdsprj` in Proteus 9.

3. **Running the Unit Test Suite:**
   ```matlab
   run_all_tests;
   ```

---

## 2. Adding a New Subsystem or Block

When creating an additional subsystem:
1. Save the subsystem model inside `models/subsystems/sub_<feature_name>.slx`.
2. Define its parameters in `parameters/scripts/params_<feature_name>.m`.
3. Add parameter instantiation inside `scripts/init/init_gridflowx_sim.m`.
4. Update `docs/architecture/interface_control_document.md` with any new signals or bus wires.
5. Create a corresponding test harness in `tests/harnesses/harness_<feature_name>.slx` and unit test class in `tests/unit/Test<FeatureName>.m`.

---

## 3. MATLAB Style & Quality Standards

- Adhere to **MathWorks Advisory Board (MAB)** guidelines.
- Always use explicit data typing and units in Inports and Outports.
- No direct algebraic loops; introduce unit delay ($z^{-1}$) or Memory block in feedback paths.
- Avoid base workspace variables inside masks; use Model Workspace or parameters from Data Dictionaries.

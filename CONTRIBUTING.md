# 🤝 Contributing to GridFlowX

Thank you for your interest in contributing to the **GridFlowX** Simulation Platform! This document outlines the process for proposing changes, submitting pull requests, and adhering to our Model-Based Design (MBD) and hardware schematic engineering standards.

---

## 1. Code of Conduct

We are committed to providing a welcoming, inclusive, and harassment-free environment for all contributors. Please treat all members of the community with respect and professionalism.

---

## 2. Getting Started & Development Setup

1. **Fork and Clone the Repository:**
   ```bash
   git clone https://github.com/your-username/simulation.git
   cd simulation
   ```

2. **Configure Git for Simulink Binary Diffs & Merges:**
   Run the following in the MATLAB Command Window to set up automatic 3-way merge tools for `.slx` and `.sldd`:
   ```matlab
   comparisons.ExternalSCMLink.setupGitConfig()
   ```

3. **Open the Project in MATLAB / Proteus:**
   * **MATLAB / Simulink:** Launch MATLAB (R2022b, R2023b, or R2024b), navigate to `simulation/`, and run `startup`.
   * **Proteus SPICE Schematic:** Open `circuits/proteus/gridflowx-2.pdsprj` in Proteus 9 Design Suite.

---

## 3. Branching & Commit Guidelines

* Create feature branches from `develop` (or `main` if single-branch):
  * `feat/bess-thermal-cooling`
  * `fix/stateflow-hysteresis-chatter`
  * `circuits/update-optoisolator-schematic`
  * `docs/update-icd-table`
* Use **Conventional Commits**:
  * `feat: add electro-thermal resistance lookup to battery model`
  * `fix: prevent algebraic loop in ACS712 sensor feedback path`
  * `circuits: update ULN2803A pin mapping for relay bank`
  * `docs: update system requirements specification with REQ-FR-006`
  * `test: add unit test for ADC discrete quantization saturation`

---

## 4. Model-Based Design (MBD) Coding Standards

1. **Parameter Isolation:**
   * Never hardcode numeric values directly inside Simulink block dialogs.
   * Define all parameters inside `parameters/scripts/params_*.m` or `parameters/configs/microgrid_config.json`.
2. **Naming Conventions:**
   * Models: `gridflowx_microgrid.slx`.
   * Circuits: `gridflowx-2.pdsprj`.
   * Structs: `BAT.Capacity_Ah`, `PV.V_mp`, `SIM_CFG.StopTime`.
   * Port polarities: `DC+`, `DC-`.
3. **Hardware & SPICE Consistency:**
   * When modifying component parameters in Proteus, cross-verify and synchronize with `parameters/configs/microgrid_config.json` and `parameters/scripts/`.
4. **Unit Testing:**
   * Add corresponding test cases in `tests/unit/Test*.m` for any new mathematical function or control block.
   * Ensure `tests/run_all_tests.m` passes with 100% test success.

---

## 5. Submitting a Pull Request (PR)

1. Ensure all unit tests pass locally:
   ```matlab
   run_all_tests
   ```
2. Verify that no temporary files (`*.asv`, `slprj/`, `cache/`, `*.workspace`) are staged in Git (`git status`).
3. Push your branch to GitHub and open a Pull Request against `main`.
4. Fill out the PR template completely, referencing any related GitHub issues.

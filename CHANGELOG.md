# 📝 Changelog — GridFlowX Simulation Platform

All notable changes to the GridFlowX simulation platform will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [4.1.0] - 2026-09-07

### Unified
- **Single Organized Simulation Workspace:** Consolidated `gridflowx-Matlab` and `gridflowx-proteus` into a unified simulation root directory (`simulation/`).
- **Unified Hardware Circuit & SPICE Architecture:** Relocated Proteus 9 Design Suite project files (`gridflowx-2.pdsprj`, `gridflowx-2.SVG`, and `Project Backups/`) under `circuits/proteus/`.
- **Integrated Vector Graphics & Schematics:** Added `gridflowx_proteus_schematic.svg` to `results/diagrams/` and `docs/images/diagrams/` alongside 8 curated Simulink subsystem architecture SVGs.
- **Cross-Platform Correlation:** Standardized the Proteus SPICE board-level simulation vs. MATLAB/Simulink Simscape cyber-physical validation protocol across all engineering documents.
- **Updated Documentation Suite:** Synchronized all 12 chapters, ICD, SRS, parameter dictionaries, developer guides, and troubleshooting runbooks to reflect the consolidated structure, relative path references, and component purposes.

---

## [4.0.0] - 2026-08-09

### Added
- Complete Model-Based Design (MBD) project structure conforming to MATLAB R2024b standards.
- Automated environment initialization (`startup.m`) and teardown (`shutdown.m`) with cache redirection.
- Modular parameter definition scripts (`params_battery.m`, `params_solar_pv.m`, `params_loads_tariffs.m`, `params_sensors.m`, `params_grid_rectifier.m`).
- Cross-platform machine-readable parameter configuration (`parameters/configs/microgrid_config.json`).
- Automated programmatic Unit Test suite (`tests/unit/TestBatteryCoulombCounter.m`, `TestStateflowSheddingLogic.m`, `TestSensorQuantization.m`, `TestRainflowDegradation.m`).
- 24-Hour time-series input profiles for solar irradiance, ambient temperature, and tiered load demands.
- Empirical LiFePO4 OCV-SoC calibration curve dataset (`data/calibration/lifepo4_ocv_soc_data.csv`).
- Comprehensive documentation suite:
  - System Requirements Specification (`docs/requirements/system_requirements_spec.md`)
  - System Architecture Document (`docs/architecture/system_architecture.md`)
  - Interface Control Document (`docs/architecture/interface_control_document.md`)
  - Parameter Dictionary (`docs/specifications/parameter_dictionary.md`)
  - Developer and Onboarding Guide (`docs/guides/developer_guide.md`)
  - Troubleshooting & Numerical Convergence Guide (`docs/guides/troubleshooting_guide.md`)
- GitHub Actions CI/CD automation workflow (`.github/workflows/matlab_ci.yml`).
- GitHub structured issue templates and Pull Request review checklist.

### Changed
- Refactored simulation parameter initialization into `scripts/init/init_gridflowx_sim.m`.
- Updated solver recommendations to `ode23t` (trapezoidal rule with stiff damping) for robust microgrid switching.

---

## [2.0.0] - 2024-04-15

### Added
- Rainflow cycle-counting battery degradation engine ($\Delta\text{SoH}$).
- Multi-objective penalty optimization function $J(t)$ integrating Time-of-Day (TOD) tariffs.
- Stateflow 3-Tier priority shedding state machine with 10% SoC hysteresis.

---

## [1.0.0] - 2023-11-20

### Added
- Initial 12V DC autonomous microgrid model in Simscape Electrical.
- 20W Solar PV single-diode block and 10Ah LiFePO4 battery model.
- Resistive divider and ACS712 current transducer signal conditioning models.

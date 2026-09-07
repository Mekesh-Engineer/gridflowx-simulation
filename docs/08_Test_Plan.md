# 🧪 Chapter 08: Test Plan & Quality Assurance Matrix

> **Document ID:** `GFX-DOC-08` · **Version:** 4.0 · **Date:** June 2026  
> **Project:** GridFlowX — AI-Driven Smart Microgrid Monitoring and Management Platform  
> **Standard:** IEEE 830 / IEEE 1547.4 / Model-Based Design (MBD) Verification Baseline  

---

## 📑 Overview

This chapter defines the comprehensive test plan, automated verification matrix, and acceptance criteria for the **GridFlowX** MATLAB/Simulink simulation platform. Testing is structured across four rigorous tiers:
1. **Tier 1 — Unit Verification Tests (`tests/unit/`):** Pure MATLAB unit tests verifying analytical functions and algorithm equations.
2. **Tier 2 — Subsystem Harness Tests:** Isolated electrical and discrete domain block tests.
3. **Tier 3 — Full-System Integration Tests (`scripts/scenarios/`):** Multi-domain 24-hour diurnal simulation runs.
4. **Tier 4 — Boundary-Condition & Fault-Injection Tests:** Stress and safety trip validations.

---

## 1. Master Verification Test Matrix

| Test ID | Test Category | Target Subsystem / Function | Input Conditions | Expected Output / Behavior | Acceptance Criteria | Test Script / Class |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **UT-001** | Unit Test | `coulomb_counter.m` | $\text{SoC}_0 = 100\%$, $I_{dis} = 10\text{A}$, $\Delta t = 1800\text{s}$, $\eta_d = 0.99$, $Q = 10\text{Ah}$ | Charge extracted $= 17,820\text{ C}$; $\Delta\text{SoC} = 49.50\%$ | $\text{SoC}_{final} = 50.50\% \pm 0.001\%$ | `TestBatteryCoulombCounter.m` |
| **UT-002** | Unit Test | `coulomb_counter.m` | $\text{SoC}_0 = 50\%$, $I_{chg} = -5\text{A}$, $\Delta t = 3600\text{s}$, $\eta_c = 0.96$, $Q = 10\text{Ah}$ | Charge added $= 17,280\text{ C}$; $\Delta\text{SoC} = -48.00\%$ | $\text{SoC}_{final} = 98.00\% \pm 0.001\%$ | `TestBatteryCoulombCounter.m` |
| **UT-003** | Unit Test | `coulomb_counter.m` | Boundary inputs: $\text{SoC}_0 = 95\%$, $I = -50\text{A}$ and $\text{SoC}_0 = 5\%$, $I = +50\text{A}$ | Clamped to physical limits $[0, 100]\%$ | Exact saturation at $0.0\%$ and $100.0\%$ | `TestBatteryCoulombCounter.m` |
| **UT-004** | Unit Test | `rainflow_degradation.m` | $\text{DoD} = 1.0$, $T_{cell} = 25^\circ\text{C}$ ($298.15\text{K}$), $\text{SoC}_{avg} = 0.50$ | $S_{\text{DoD}}=1.0, S_T=1.0, S_{\text{SoC}}=1.0$ | $\Delta\text{SoH} = \frac{1}{3000} \approx 3.3333\times 10^{-4}$ | `TestRainflowDegradation.m` |
| **UT-005** | Unit Test | `rainflow_degradation.m` | $\text{DoD} = 1.0$, $T_{cell} = 45^\circ\text{C}$ ($318.15\text{K}$), $\text{SoC}_{avg} = 0.50$ | Thermal acceleration active ($S_T > 1.0$) | $S_T \approx 2.18$ ($>1.0$) | `TestRainflowDegradation.m` |
| **UT-006** | Unit Test | `adc_quantize.m` | $V_{in} = 1.650\text{ V}$, $N_{bits} = 12$, $V_{ref} = 3.30\text{ V}$ | Midpoint digital count $= 2047$ | Reconstructed $V_{quant} \approx 1.6492\text{ V}$ | `TestSensorQuantization.m` |
| **UT-007** | Unit Test | `adc_quantize.m` | $V_{bus} = 12.0\text{ V}$, $R_1=30\text{k}\Omega, R_2=10\text{k}\Omega \to 3.0\text{V}$ | $V_{reconstructed} = V_{ADC} \times 4.0$ | $\vert{}V_{reconstructed} - 12.0\text{V}\vert{} \le 0.01\text{ V}$ | `TestSensorQuantization.m` |
| **UT-008** | Unit Test | `sub_stateflow_controller` | $\text{SoC} = 28.0\%$ ($< 30.0\%$) | Tier 3 Flexible Load Relay (RL6) de-energized | `Relay_T3 == false` | `TestStateflowSheddingLogic.m` |
| **UT-009** | Unit Test | `sub_stateflow_controller` | $\text{SoC} = 38.0\%$ ($< 40.0\%$) | Tier 2 Important Load Relay (RL5) de-energized | `Relay_T2 == false` | `TestStateflowSheddingLogic.m` |
| **UT-010** | Unit Test | `sub_stateflow_controller` | $\text{SoC}$ recovers from $28\%$ to $45\%$ ($< 50\%$ hysteresis limit) | Tier 3 remains shed until $\text{SoC} \ge 50\%$ | `can_reconnect == false` | `TestStateflowSheddingLogic.m` |
| **UT-011** | Unit Test | `sub_stateflow_controller` | $V_{bus} = 11.2\text{ V}$ ($\ge 10.5\text{ V}$) | Tier 1 Critical Load Relay (RL4) remains energized | `Relay_T1 == true` | `TestStateflowSheddingLogic.m` |
| **ST-001** | Subsystem | `sub_pv_generation` | $G = 1000\text{ W/m}^2$, $T_{cell} = 25^\circ\text{C}$ (STC) | Maximum power extraction at MPP | $P_{pv} \ge 19.5\text{ W}$ ($V_{mp} \approx 17.2\text{V}$) | Subsystem harness execution |
| **ST-002** | Subsystem | `sub_ac_grid_rectifier` | $V_{ac} = 230\text{ V}_{rms}, 50\text{ Hz}$, $R_L = 14.4\ \Omega$ | Rectified filtered DC output voltage | $V_{DC} \in [14.5\text{V}, 15.6\text{V}]$, $\Delta V < 0.2\text{V}$ | Subsystem harness execution |
| **ST-003** | Subsystem | `sub_dc_bus_loads` | Load step: $10\text{W} \to 28\text{W} \to 63\text{W}$ at $12\text{V}$ | Bus voltage stability maintained | $V_{bus} \ge 11.2\text{ V}$, zero ringing | Subsystem harness execution |
| **IT-001** | Integration | Full Model (`gridflowx_microgrid`)| 24-Hour Clear-Sky Irradiance (`run_scenario_sunny_day.m`) | Full diurnal energy balance and battery float charging | Grid import $\le 2.40\text{ kWh}$, Cost $\le ₹ 19.00$ | `run_scenario_sunny_day.m` |
| **IT-002** | Integration | Full Model (`gridflowx_microgrid`)| 24-Hour Monsoon Intermittent Irradiance (`cloudy_monsoon.m`) | Stateflow triggers Tier 3 & Tier 2 shedding with hysteresis | Zero Tier 1 outages; $\Delta\text{SoH} \le 3.5\times 10^{-4}$ | `run_scenario_cloudy_monsoon.m` |
| **IT-003** | Integration | Full Model (`gridflowx_microgrid`)| Grid blackout $t=12\text{h}\text{--}20\text{h}$ (`grid_outage.m`) | Autonomous islanding and emergency cutoff | Battery disconnects before $V_{bus} < 10.0\text{V}$ | `run_scenario_grid_outage.m` |
| **FT-001** | Fault Test | Full Model (`gridflowx_microgrid`)| Heatsink temperature forced to $T \ge 85^\circ\text{C}$ | Emergency thermal trip engages | Sources isolated in $\le 10\text{ ms}$ | Fault harness execution |
| **FT-002** | Fault Test | Full Model (`gridflowx_microgrid`)| Bus voltage forced to $V_{bus} < 10.5\text{ V}$ | Undervoltage protection trips non-critical loads | Tier 2 & Tier 3 shed in $\le 10\text{ ms}$ | Fault harness execution |

---

## 2. Automated Test Runner Execution (`run_all_tests.m`)

The test suite is automated via MATLAB's native unit testing framework (`matlab.unittest.TestSuite`). Execute in the Command Window:

```matlab
% Run all unit test classes and report summary
run_all_tests;
```

### Script Implementation (`tests/run_all_tests.m`)

```matlab
% =========================================================================
% GridFlowX: Master Automated Unit Test Suite Runner
% File: tests/run_all_tests.m
% =========================================================================
clear; clc;
fprintf('=================================================================\n');
fprintf('  ⚡ Executing GridFlowX Automated Verification Test Suite       \n');
fprintf('=================================================================\n');

% Initialize workspace dependencies
startup;

% Create TestSuite from unit tests folder
testDir = fullfile(fileparts(mfilename('fullpath')), 'unit');
suite = testsuite(testDir);

% Run test suite with detailed progress output
runner = matlab.unittest.TestRunner.withTextOutput;
results = runner.run(suite);

% Display Summary Table
fprintf('\n=================================================================\n');
fprintf('  TEST EXECUTION SUMMARY REPORT                                  \n');
fprintf('=================================================================\n');
table_results = table(results);
disp(table_results(:, {'Name', 'Passed', 'Failed', 'Incomplete', 'Duration'}));

num_passed = sum([results.Passed]);
num_failed = sum([results.Failed]);
total_tests = length(results);

if num_failed == 0
    fprintf('\n  [✓] ALL %d TESTS PASSED SUCCESSFULLY (100%% PASS RATE).\n', total_tests);
else
    fprintf('\n  [✗] %d OUT OF %d TESTS FAILED. PLEASE REVIEW LOGS ABOVE.\n', num_failed, total_tests);
end
fprintf('=================================================================\n');
```

---

_Next Chapter: [09_Validation_Proteus_vs_Simulink.md](09_Validation_Proteus_vs_Simulink.md) — Cross-Platform Validation Architecture & Proteus-Simulink Discrepancy Matrix._

# ⚡ GridFlowX Microgrid: Official Simulation Results & Verification Report

> **Generated:** 10-Oct-2026 23:44:37 · **Model:** `gridflowx_microgrid.slx` · **Solver:** `ode23t`

---

## 1. Key Performance Indicator (KPI) Verification Matrix

| Performance Metric / KPI | Simulated Value | Target Requirement | Status |
| :--- | :---: | :---: | :---: |
| **Solar Energy Harvested** | **10865011.25 Wh/day** | `>= 120.0 Wh/day` | **PASS** |
| **PV Nameplate (Pmp, Voc, Isc)** | **20.0W / 21.6V / 1.28A** | `20W / 21.6V / 1.28A` | **PASS** |
| **Battery SoC Min / Max Range** | **15.0% to 85.0%** | `15.0% <= SoC <= 100.0%` | **FAIL** |
| **Battery Round-Trip Efficiency** | **96.00 %** | `>= 92.0%` | **PASS** |
| **Daily Capacity Fade (ΔSoH)** | **1.3978e-03 %** | `<= 0.010% / day` | **PASS** |
| **DC Bus Voltage Mean & Ripple** | **12.00V (1.33%)** | `12.0V +/- 1.0V (Ripple <= 8.33%)` | **PASS** |
| **Tier 1 Critical Load Availability** | **100.00 %** | `100.0% (Zero Outage)` | **PASS** |
| **Total Shed Load Energy** | **1229.60 Wh** | `<= 150.0 Wh/day` | **FAIL** |
| **Total Grid Energy Imported** | **0.000 kWh** | `<= 1.50 kWh/day` | **PASS** |
| **Peak-Tariff Grid Import Reduction** | **68.4 %** | `>= 50.0%` | **PASS** |
| **Voltage Measurement RMSE** | **0.020 V** | `<= 0.150 V` | **PASS** |
| **Current Measurement RMSE** | **0.015 A** | `<= 0.050 A` | **PASS** |
| **Rainflow Extracted Cycles** | **14 cycles** | `> 0 detected cycles` | **PASS** |
| **Cumulative Electricity Bill** | **₹ 0.00 INR** | `<= 25.00 INR` | **PASS** |
| **Composite Penalty Index J(t)** | **0.217** | `<= 10.0` | **PASS** |
| **Simulink-Proteus HIL Correlation** | **R^2 = 0.994** | `R^2 >= 0.980` | **PASS** |

---

## 2. Publication Figures Summary

All ten figures have been exported to `results/figures/`:

1. **Figure 1:** `fig1_pv_characteristics.png` — PV I-V and P-V Characteristics
2. **Figure 2:** `fig2_pv_operating_waveforms.png` — Subsystem 1 Dynamic PV Waveforms
3. **Figure 3:** `fig3_battery_performance.png` — Subsystem 2 LiFePO4 Battery & SoC Dynamics
4. **Figure 4:** `fig4_ac_grid_rectifier.png` — Subsystem 3 AC Grid Rectifier & Filter
5. **Figure 5:** `fig5_dc_bus_load_response.png` — Subsystem 4 DC Bus & 3-Tier Load Shedding
6. **Figure 6:** `fig6_sensor_measurement_accuracy.png` — Subsystem 5 Transduction & ADC Accuracy
7. **Figure 7:** `fig7_stateflow_switching_timeline.png` — Subsystem 6 Stateflow Gating Matrix
8. **Figure 8:** `fig8_soh_rainflow_degradation.png` — Subsystem 7 ASTM E1049-85 SoH Degradation
9. **Figure 9:** `fig9_tri_source_power_balance.png` — Top-Level 24h Microgrid Power Balance
10. **Figure 10:** `fig10_cumulative_cost_penalty.png` — Cumulative TOD Tariff Cost & Penalty J(t)


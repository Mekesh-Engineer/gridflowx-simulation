# 📊 Chapter 06: Complete Parameter Database & Source Traceability

> **Document ID:** `GFX-DOC-06` · **Version:** 4.0 · **Date:** June 2026  
> **Project:** GridFlowX — AI-Driven Smart Microgrid Monitoring and Management Platform  
> **Classification:** Master Parameter Specification · Verification Baseline  

---

## 📑 Master Parameter Database

All numerical parameters used in the GridFlowX MATLAB/Simulink simulation platform are extracted directly from physical hardware specifications, Proteus schematics, parameter scripts (`parameters/scripts/`), and project architecture documents. Every parameter is classified into one of five categories:

* **Actual:** Directly extracted from physical component datasheets or verified schematics.
* **Calculated:** Derived mathematically from fundamental physical relationships.
* **Assumed:** Proposed engineering baseline requiring validation or calibration.
* **Reference:** Standard physical/environmental constant (e.g., Boltzmann constant, gas constant).
* **Unknown:** Not specified in legacy project documentation.

---

## 1. Categorized Master Parameter Tables

### 1.1 Solar Photovoltaic Generation Subsystem (`PV`)

| Parameter Name | Symbol | Value | Unit | Classification | Physical Meaning |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Maximum Power Rating** | $P_{mp}$ | $20.0$ | Watts (W) | **Actual** | Nameplate peak power at STC ($1000\text{ W/m}^2, 25^\circ\text{C}$) |
| **Voltage at MPP** | $V_{mp}$ | $17.2$ | Volts (V) | **Actual** | Module terminal voltage at peak power point |
| **Current at MPP** | $I_{mp}$ | $1.16$ | Amperes (A) | **Actual** | Module terminal current at peak power point |
| **Open-Circuit Voltage** | $V_{oc}$ | $21.6$ | Volts (V) | **Actual** | Open-circuit terminal voltage at zero load |
| **Short-Circuit Current** | $I_{sc}$ | $1.28$ | Amperes (A) | **Actual** | Saturated short-circuit current at zero resistance |
| **Number of Series Cells**| $N_{cells, s}$ | $36$ | Cells | **Actual** | Monocrystalline solar cells in series per module |
| **Number of Strings** | $N_{strings, p}$| $1$ | Strings | **Actual** | Parallel module string count |
| **Current Temp Coeff** | $K_i$ | $+0.0032$ | $\text{A/}^\circ\text{C}$ | **Actual** | Temperature coefficient of short-circuit current |
| **Voltage Temp Coeff** | $K_v$ | $-0.078$ | $\text{V/}^\circ\text{C}$ | **Actual** | Temperature coefficient of open-circuit voltage |
| **Series Resistance** | $R_s$ | $0.28$ | Ohms ($\Omega$) | **Calculated**| Internal lumped series Ohmic resistance |
| **Shunt Resistance** | $R_{sh}$ | $850.0$ | Ohms ($\Omega$) | **Calculated**| Diode p-n junction leakage resistance |
| **Diode Ideality Factor**| $n$ | $1.30$ | Unitless | **Reference** | Diode curve non-ideality factor ($1.0\text{--}1.5$) |
| **Silicon Bandgap Energy**| $E_g$ | $1.12$ | eV ($1.794\times 10^{-19}\text{J}$) | **Reference**| Silicon semiconductor energy bandgap |
| **Reference Irradiance** | $G_{ref}$ | $1000.0$ | $\text{W/m}^2$ | **Reference**| Standard Test Condition (STC) irradiance |
| **Reference Temperature** | $T_{ref, C}$ | $25.0$ | $^\circ\text{C}$ ($298.15\text{ K}$) | **Reference**| Standard Test Condition (STC) temperature |

---

### 1.2 Battery Energy Storage System (`BAT`)

| Parameter Name | Symbol | Value | Unit | Classification | Physical Meaning |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Nominal Pack Voltage** | $V_{nom}$ | $12.8$ | Volts (V) | **Actual** | Nominal 4S LiFePO4 pack potential ($4 \times 3.2\text{V}$) |
| **Series Cell Count** | $N_{cells, s}$ | $4$ | Cells | **Actual** | Number of series-connected 3.2V prismatic cells |
| **Rated Charge Capacity**| $Q_{nom}$ | $10.0$ | Ampere-Hours | **Actual** | Nominal rated capacity ($36,000\text{ Coulombs}$) |
| **Rated Energy Capacity**| $E_{nom}$ | $128.0$ | Watt-Hours | **Calculated**| Nominal pack storage energy ($12.8\text{V} \times 10\text{Ah}$) |
| **Internal Resistance** | $R_{int}$ | $0.025$ | Ohms ($\Omega$) | **Actual** | High-rate internal Ohmic resistance at 25°C |
| **Full Charge Voltage** | $V_{full}$ | $14.4$ | Volts (V) | **Actual** | Absorption stage maximum charging cutoff ($3.60\text{V/cell}$) |
| **Undervoltage Cutoff** | $V_{cutoff}$ | $10.0$ | Volts (V) | **Actual** | Hardware BMS low-voltage disconnect limit ($2.50\text{V/cell}$) |
| **Initial Simulation SoC**| $\text{SoC}_0$ | $85.0$ | % | **Assumed** | Initial starting charge level for simulation |
| **Max Continuous Current**| $I_{max}$ | $10.0$ | Amperes (A) | **Actual** | Maximum continuous discharge rating ($1\text{C} = 10\text{A}$) |
| **Charging Efficiency** | $\eta_{c, chg}$ | $0.96$ | Unitless | **Actual** | Coulombic efficiency during charging ($I < 0$) |
| **Discharge Efficiency** | $\eta_{c, dis}$ | $0.99$ | Unitless | **Actual** | Coulombic efficiency during discharging ($I > 0$) |
| **Reference Cycle Life** | $N_{life, ref}$ | $3000$ | Cycles | **Actual** | Rated cycles to 80% SoH at 100% DoD and 25°C |
| **DoD Stress Exponent** | $k_d$ | $1.65$ | Unitless | **Reference** | Empirical capacity fade depth exponent |
| **Activation Energy** | $E_a$ | $31,700$ | J/mol | **Reference** | Activation energy for SEI growth |
| **Gas Constant** | $R$ | $8.314$ | $\text{J/(mol}\cdot\text{K)}$ | **Reference**| Universal gas constant |
| **SoC Stress Coefficient**| $k_{soc}$ | $0.92$ | Unitless | **Reference** | Floating state-of-charge stress exponent |
| **Initial State of Health**| $\text{SoH}_0$ | $100.0$ | % | **Actual** | Pristine beginning-of-life battery health |

---

### 1.3 Municipal AC Utility Grid & Rectifier Subsystem (`GRID`)

| Parameter Name | Symbol | Value | Unit | Classification | Physical Meaning |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **AC Mains Voltage** | $V_{ac, rms}$ | $230.0$ | Volts RMS | **Actual** | Single-phase 230V utility grid RMS voltage |
| **Grid Frequency** | $f_{grid}$ | $50.0$ | Hertz (Hz) | **Actual** | Standard AC electrical grid frequency |
| **Transformer Turns Ratio**| $N_1/N_2$ | $19.167$ | Unitless | **Calculated**| Step-down ratio: $230.0\text{V} / 12.0\text{V}$ |
| **Secondary RMS Voltage** | $V_{sec, rms}$| $12.0$ | Volts RMS | **Actual** | Transformer secondary isolated AC voltage |
| **Winding Resistance** | $R_{trans}$ | $0.15$ | Ohms ($\Omega$) | **Assumed** | Secondary transformer winding resistance |
| **Leakage Inductance** | $L_{leak}$ | $0.0005$ | Henry (H) | **Assumed** | Secondary transformer leakage inductance ($0.5\text{ mH}$) |
| **Diode Forward Voltage** | $V_F$ | $0.70$ | Volts (V) | **Actual** | Silicon diode conduction voltage drop |
| **Diode On-Resistance** | $R_{on}$ | $0.02$ | Ohms ($\Omega$) | **Actual** | Dynamic diode forward slope resistance |
| **Filter Capacitance** | $C_{filter}$ | $470 \times 10^{-6}$ | Farads (F) | **Actual** | Bulk smoothing capacitance ($470\ \mu\text{F}$) |
| **Filter Capacitor ESR** | $ESR$ | $0.045$ | Ohms ($\Omega$) | **Actual** | Equivalent series resistance of capacitor |
| **Peak Unregulated DC** | $V_{DC, peak}$ | $15.57$ | Volts (V) | **Calculated**| $V_{sec, peak} - 2 V_F = (\sqrt{2} \times 12.0) - 1.40\text{V}$ |

---

### 1.4 Prioritized 3-Tier Load Bank (`LOADS`)

| Parameter Name | Symbol | Value | Unit | Classification | Physical Meaning |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Tier 1 Critical Power** | $P_{T1}$ | $10.0$ | Watts (W) | **Actual** | Microcontroller, sensors, safety LED (uninterruptible) |
| **Tier 1 Resistance** | $R_1$ | $14.40$ | Ohms ($\Omega$) | **Calculated**| $R = V^2 / P = 12.0^2 / 10.0\text{W}$ |
| **Tier 2 Important Power** | $P_{T2}$ | $18.0$ | Watts (W) | **Actual** | Ventilation fans, communications, refrigeration |
| **Tier 2 Resistance** | $R_2$ | $8.00$ | Ohms ($\Omega$) | **Calculated**| $R = V^2 / P = 12.0^2 / 18.0\text{W}$ |
| **Tier 3 Flexible Power** | $P_{T3}$ | $35.0$ | Watts (W) | **Actual** | Water heating element, secondary auxiliary loads |
| **Tier 3 Resistance** | $R_3$ | $4.11$ | Ohms ($\Omega$) | **Calculated**| $R = V^2 / P = 12.0^2 / 35.0\text{W}$ |
| **Total Full Load Power** | $P_{total}$ | $63.0$ | Watts (W) | **Calculated**| $P_{T1} + P_{T2} + P_{T3} = 10.0 + 18.0 + 35.0\text{W}$ |
| **Total Equivalent Res.** | $R_{equiv}$ | $2.286$ | Ohms ($\Omega$) | **Calculated**| Parallel resistance of all three active tiers |

---

### 1.5 Sensors, Transducers & ADC Quantization (`SENSORS`)

| Parameter Name | Symbol | Value | Unit | Classification | Physical Meaning |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Upper Divider Resistor** | $R_{div, 1}$ | $30,000.0$ | Ohms ($\Omega$) | **Actual** | Voltage divider upper arm ($30\text{ k}\Omega \pm 1\%$) |
| **Lower Divider Resistor** | $R_{div, 2}$ | $10,000.0$ | Ohms ($\Omega$) | **Actual** | Voltage divider lower arm ($10\text{ k}\Omega \pm 1\%$) |
| **Attenuation Ratio** | $K_{div}$ | $0.250$ | Unitless | **Calculated**| Ratio: $R_2 / (R_1 + R_2) = 10 / (30 + 10)$ |
| **Reconstruction Multiplier**| $K_{inv}$| $4.00$ | Unitless | **Calculated**| Software reconstruction gain: $1 / K_{div}$ |
| **ACS712 Zero Offset** | $V_{offset}$ | $2.50$ | Volts (V) | **Actual** | Quiescent zero-current output voltage |
| **ACS712 Sensitivity** | $Sens$ | $0.185$ | Volts/Ampere | **Actual** | Scale factor for ACS712-05B ($185\text{ mV/A}$) |
| **ADC Bit Resolution** | $N_{bits}$ | $12$ | Bits | **Actual** | 12-bit SAR ADC ($4096$ discrete levels) |
| **ADC Reference Voltage** | $V_{ref}$ | $3.30$ | Volts (V) | **Actual** | Microcontroller analog reference potential |
| **ADC LSB Step Size** | $q$ | $8.0586\times 10^{-4}$| Volts (V) | **Calculated**| Resolution: $3.30\text{V} / 4095 \approx 0.8058\text{ mV/LSB}$ |
| **Thermal Sensor Gain** | $K_{temp}$ | $0.010$ | $\text{V/}^\circ\text{C}$ | **Actual** | LM35 / DS18B20 linear temperature scale factor |
| **Thermal Warning Limit** | $T_{warn}$ | $70.0$ | $^\circ\text{C}$ | **Actual** | Heatsink temperature warning threshold |
| **Thermal Emergency Trip** | $T_{trip}$ | $85.0$ | $^\circ\text{C}$ | **Actual** | Emergency hardware shutdown thermal threshold |

---

### 1.6 Stateflow Control & Economic Optimization Parameters

| Parameter Name | Symbol | Value | Unit | Classification | Physical Meaning |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Tier 3 Shedding Threshold**| $\text{SoC}_{shed, 3}$| $30.0$ | % | **Actual** | Battery SoC threshold to shed Tier 3 flexible load |
| **Tier 2 Shedding Threshold**| $\text{SoC}_{shed, 2}$| $40.0$ | % | **Actual** | Battery SoC threshold to shed Tier 2 important load |
| **Hysteresis Recovery Gap** | $\text{SoC}_{recover}$ | $50.0$ | % | **Actual** | Return threshold to restore shed loads ($+10\%\text{ gap}$) |
| **Emergency Undervoltage** | $V_{bus, min}$ | $10.5$ | Volts (V) | **Actual** | DC bus undervoltage emergency trip threshold |
| **Emergency Overvoltage** | $V_{bus, max}$ | $14.8$ | Volts (V) | **Actual** | DC bus overvoltage disconnect threshold |
| **Off-Peak Tariff Rate** | $C_{off}$ | $4.50$ | INR / kWh | **Actual** | Nighttime rate ($22:00\text{ to } 06:00$) |
| **Standard Daytime Tariff** | $C_{std}$ | $6.50$ | INR / kWh | **Actual** | Standard rate ($06:00\text{ to } 18:00$) |
| **Peak Evening Tariff** | $C_{peak}$ | $9.80$ | INR / kWh | **Actual** | Peak demand rate ($18:00\text{ to } 22:00$) |
| **Cost Optimization Weight**| $w_1$ | $0.45$ | Unitless | **Actual** | Pareto weight for electricity bill minimization |
| **Battery Health Weight** | $w_2$ | $0.35$ | Unitless | **Actual** | Pareto weight for battery capacity preservation |
| **Load Discomfort Weight** | $w_3$ | $0.20$ | Unitless | **Actual** | Pareto weight for load shedding penalty |
| **Safety Penalty Multiplier**| $\Psi$ | $10,000.0$ | Unitless | **Actual** | Hard penalty for safety barrier violations |

---

## 2. Parameter Source Traceability Matrix

Every parameter in the GridFlowX simulation is traceable directly to its origin in the project codebase:

```
Parameter Name ──► Value ──► Source File ──► Line/Section ──► Used in Simulink Subsystem
```

| Parameter | Value | Source File | Line / Section | Used in Simulink Subsystem |
| :--- | :---: | :--- | :--- | :--- |
| `PV.P_mp` | $20.0\text{ W}$ | `parameters/scripts/params_solar_pv.m` | Line 8 | `sub_pv_generation/PV Array` |
| `PV.V_mp` | $17.2\text{ V}$ | `parameters/scripts/params_solar_pv.m` | Line 9 | `sub_pv_generation/PV Array` |
| `PV.I_mp` | $1.16\text{ A}$ | `parameters/scripts/params_solar_pv.m` | Line 10 | `sub_pv_generation/PV Array` |
| `PV.V_oc` | $21.6\text{ V}$ | `parameters/scripts/params_solar_pv.m` | Line 11 | `sub_pv_generation/PV Array` |
| `PV.I_sc` | $1.28\text{ A}$ | `parameters/scripts/params_solar_pv.m` | Line 12 | `sub_pv_generation/PV Array` |
| `PV.N_cells_s` | $36$ | `parameters/scripts/params_solar_pv.m` | Line 15 | `sub_pv_generation/PV Array` |
| `BAT.V_nom` | $12.8\text{ V}$ | `parameters/scripts/params_battery.m` | Line 8 | `sub_bess_battery/Battery Model` |
| `BAT.Capacity_Ah`| $10.0\text{ Ah}$ | `parameters/scripts/params_battery.m` | Line 10 | `sub_bess_battery/Coulomb Counter` |
| `BAT.R_int` | $0.025\ \Omega$ | `parameters/scripts/params_battery.m` | Line 12 | `sub_bess_battery/Battery Model` |
| `BAT.eta_charge` | $0.96$ | `parameters/scripts/params_battery.m` | Line 19 | `sub_bess_battery/Coulomb Counter` |
| `BAT.eta_discharge`| $0.99$ | `parameters/scripts/params_battery.m` | Line 20 | `sub_bess_battery/Coulomb Counter` |
| `BAT.N_life_ref` | $3000$ | `parameters/scripts/params_battery.m` | Line 23 | `sub_rainflow_evaluator/MATLAB Fn` |
| `BAT.E_a` | $31,700\text{ J/mol}$| `parameters/scripts/params_battery.m`| Line 27 | `sub_rainflow_evaluator/MATLAB Fn` |
| `GRID.V_ac_rms` | $230.0\text{ V}$ | `parameters/scripts/params_grid_rectifier.m` | Line 7 | `sub_ac_grid_rectifier/AC Source` |
| `GRID.Turns_Ratio`| $19.167$ | `parameters/scripts/params_grid_rectifier.m` | Line 12 | `sub_ac_grid_rectifier/Transformer` |
| `GRID.C_filter` | $470\ \mu\text{F}$ | `parameters/scripts/params_grid_rectifier.m` | Line 20 | `sub_ac_grid_rectifier/Capacitor` |
| `LOADS.P_Tier1` | $10.0\text{ W}$ | `parameters/scripts/params_loads_tariffs.m` | Line 7 | `sub_dc_bus_loads/Tier 1 Resistor` |
| `LOADS.P_Tier2` | $18.0\text{ W}$ | `parameters/scripts/params_loads_tariffs.m` | Line 8 | `sub_dc_bus_loads/Tier 2 Resistor` |
| `LOADS.P_Tier3` | $35.0\text{ W}$ | `parameters/scripts/params_loads_tariffs.m` | Line 9 | `sub_dc_bus_loads/Tier 3 Resistor` |
| `SENSORS.R1_Div` | $30,000\ \Omega$| `parameters/scripts/params_sensors.m` | Line 7 | `sub_sensor_conditioning/Divider` |
| `SENSORS.R2_Div` | $10,000\ \Omega$| `parameters/scripts/params_sensors.m` | Line 8 | `sub_sensor_conditioning/Divider` |
| `SENSORS.ACS_Sens`| $0.185\text{ V/A}$| `parameters/scripts/params_sensors.m`| Line 14 | `sub_sensor_conditioning/ACS712` |
| `SENSORS.ADC_Bits`| $12$ | `parameters/scripts/params_sensors.m` | Line 18 | `sub_sensor_conditioning/ADC Quant` |
| `TARIFF.Peak` | $₹ 9.80$ | `parameters/scripts/params_loads_tariffs.m` | Line 21 | `sub_rainflow_evaluator/MATLAB Fn` |
| `OBJ.w_cost` | $0.45$ | `parameters/scripts/params_loads_tariffs.m` | Line 25 | `sub_rainflow_evaluator/MATLAB Fn` |
| `OBJ.w_soh` | $0.35$ | `parameters/scripts/params_loads_tariffs.m` | Line 26 | `sub_rainflow_evaluator/MATLAB Fn` |
| `OBJ.w_shed` | $0.20$ | `parameters/scripts/params_loads_tariffs.m` | Line 27 | `sub_rainflow_evaluator/MATLAB Fn` |

---

_Next Chapter: [07_Simulation_Setup.md](07_Simulation_Setup.md) — Numerical Solver Configuration, Initialization Pipeline & Simulation Scenarios._

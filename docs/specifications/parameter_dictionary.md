# 📖 Parameter Dictionary & Calibration Guide

> **Project:** GridFlowX — AI Microgrid Platform  
> **Document ID:** `GFX-PARAM-v3.0` · **Status:** Approved

---

## 1. Master Parameter Specification Table

| Struct Field | Variable Name | Default Value | Engineering Unit | Tolerance | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `PV.P_mp` | Max Power Point | $20.0$ | Watts (W) | $\pm 5\%$ | Peak solar output at STC ($1000\text{ W/m}^2, 25^\circ\text{C}$) |
| `PV.V_mp` | Voltage at MPP | $17.2$ | Volts (V) | $\pm 3\%$ | Module terminal voltage at peak power |
| `PV.I_mp` | Current at MPP | $1.16$ | Amperes (A) | $\pm 3\%$ | Module current at peak power |
| `PV.V_oc` | Open-Circuit Voltage| $21.6$ | Volts (V) | $\pm 2\%$ | No-load open-circuit voltage at STC |
| `PV.I_sc` | Short-Circuit Current| $1.28$ | Amperes (A) | $\pm 3\%$ | Saturated short-circuit current at STC |
| `BAT.V_nom` | Nominal Pack Voltage| $12.8$ | Volts (V) | $\pm 1\%$ | 4S LiFePO4 pack nominal voltage ($4 \times 3.2\text{V}$) |
| `BAT.Capacity_Ah` | Rated Capacity | $10.0$ | Ampere-Hours | $\pm 2\%$ | Pack nominal charge capacity ($36,000\text{ Coulombs}$) |
| `BAT.R_int` | Internal Resistance| $0.025$ | Ohms ($\Omega$) | $\pm 10\%$ | Cell + inter-busbar lumped internal resistance |
| `BAT.eta_charge` | Charge Efficiency | $0.96$ | Unitless | $\pm 1\%$ | Coulombic efficiency during charging |
| `BAT.eta_discharge`| Discharge Efficiency| $0.99$ | Unitless | $\pm 0.5\%$ | Coulombic efficiency during discharging |
| `BAT.N_life_ref` | Reference Cycle Life| $3000$ | Cycles | $\pm 5\%$ | Cycles to $80\%$ SoH at $100\%$ DoD and $25^\circ\text{C}$ |
| `BAT.E_a` | Activation Energy | $31700$ | J/mol | $\pm 2\%$ | Activation energy for solid electrolyte interphase (SEI) growth |
| `GRID.V_ac_rms` | Mains AC Voltage | $230.0$ | V RMS | $\pm 10\%$ | Single-phase AC utility voltage |
| `GRID.Frequency`| Grid Frequency | $50.0$ | Hertz (Hz) | $\pm 1\%$ | Indian standard grid frequency |
| `GRID.C_filter` | Bulk Filter Cap | $470\times 10^{-6}$ | Farads (F) | $\pm 20\%$ | Electrolytic DC bus smoothing capacitance ($470\ \mu\text{F}$) |
| `LOADS.P_Tier1` | Tier 1 Critical Load| $10.0$ | Watts (W) | $\pm 5\%$ | Security, IoT microcontroller, communications |
| `LOADS.P_Tier2` | Tier 2 Important Load| $18.0$ | Watts (W) | $\pm 5\%$ | Ventilation fans, essential refrigeration |
| `LOADS.P_Tier3` | Tier 3 Flexible Load | $35.0$ | Watts (W) | $\pm 5\%$ | Water heater element, auxiliary loads |
| `TARIFF.Off_Peak`| Off-Peak Tariff | $4.50$ | INR / kWh | Exact | Nighttime rate ($22:00\text{ to } 06:00$) |
| `TARIFF.Peak` | Peak Tariff | $9.80$ | INR / kWh | Exact | Evening peak demand rate ($18:00\text{ to } 22:00$) |

---

## 2. Calibration & Lookup Table Generation

Empirical parameters (such as `lifepo4_ocv_soc_lut.mat`) are acquired via standard GITT (Galvanostatic Intermittent Titration Technique) at $0.05\text{C}$ charge/discharge rates in an environmental chamber at $25.0^\circ\text{C}$.

# 🔢 Chapter 05: Mathematical Formulations & Theoretical Derivations

> **Document ID:** `GFX-DOC-05` · **Version:** 4.0 · **Date:** June 2026  
> **Project:** GridFlowX — AI-Driven Smart Microgrid Monitoring and Management Platform  
> **Classification:** Theoretical Foundation · Mathematical Specification  

---

## 📑 Overview

This chapter documents all mathematical relationships, governing differential equations, electro-thermal degradation laws, and discrete signal transfer functions implemented in the **GridFlowX** MATLAB/Simulink simulation platform.

---

## 1. Solar Photovoltaic Generation Model (Single-Diode 5-Parameter Physics)

The physical solar photovoltaic conversion is governed by the single-diode 5-parameter equivalent circuit:

$$I_{PV} = I_{ph} - I_0 \left[ \exp\left( \frac{q (V_{PV} + I_{PV} R_s)}{n k T_{cell}} \right) - 1 \right] - \frac{V_{PV} + I_{PV} R_s}{R_{sh}}$$

```
                SINGLE-DIODE PV EQUIVALENT CIRCUIT
         ┌───────────────┬──────────────┬───────────────[ Rs ]──────(+) V_pv
         │               │              │
        (↑) I_ph       ┌─┴─┐          ┌─┴─┐
   Photocurrent       │   │ Diode    │   │ R_sh
       Source          └─┬─┘ (I_D)    └─┬─┘
         │               │              │
         └───────────────┴──────────────┴───────────────────────────(-)
```

### Component Parameter Formulations

1. **Photogenerated Current ($I_{ph}$):**
   $$I_{ph} = \left[ I_{sc} + K_i (T_{cell} - T_{ref}) \right] \cdot \frac{G(t)}{G_{ref}}$$
   where $I_{sc} = 1.28\text{ A}$ (short-circuit current), $K_i = 0.0032\text{ A/}^\circ\text{C}$ (temperature coefficient of current), $G(t)$ is dynamic solar irradiance ($0\text{--}1000\text{ W/m}^2$), $G_{ref} = 1000\text{ W/m}^2$, $T_{ref} = 298.15\text{ K}$ ($25^\circ\text{C}$).

2. **Diode Reverse Saturation Current ($I_0$):**
   $$I_0 = I_{0, ref} \left( \frac{T_{cell}}{T_{ref}} \right)^3 \exp\left[ \frac{q E_g}{n k} \left( \frac{1}{T_{ref}} - \frac{1}{T_{cell}} \right) \right]$$
   where $E_g = 1.12\text{ eV} = 1.794 \times 10^{-19}\text{ J}$ (Silicon bandgap energy), $q = 1.602 \times 10^{-19}\text{ C}$ (electron charge), $k = 1.3806 \times 10^{-23}\text{ J/K}$ (Boltzmann constant), $n = 1.30$ (diode ideality factor).

3. **Instantaneous Photovoltaic Power ($P_{PV}$):**
   $$P_{PV}(t) = V_{PV}(t) \cdot I_{PV}(t)$$

---

## 2. Battery Energy Storage System (BESS) & State-of-Charge (SoC) Model

### 2.1 Discrete Coulomb-Counting State-of-Charge Dynamics

Battery charge level is tracked continuously using the integral of current scaled by directional Coulombic efficiency $\eta_c$:

$$\text{SoC}(t) = \text{SoC}(t_0) - \left( \frac{1}{C_{nominal}} \int_{t_0}^{t} \eta_c(I_{bat}) \cdot I_{bat}(\tau) \, d\tau \right) \times 100\%$$

Where:
- Nominal capacity $C_{nominal} = 10.0\text{ Ah} \times 3600 = 36,000\text{ Coulombs}$.
- Directional Coulombic Efficiency:
  $$\eta_c(I_{bat}) = \begin{cases} 0.99, & \text{if } I_{bat} \ge 0 \quad (\text{Discharging}) \\ 0.96, & \text{if } I_{bat} < 0 \quad (\text{Charging}) \end{cases}$$
- Discrete Euler update step ($\Delta t = T_s = 0.01\text{ s}$):
  $$\text{SoC}[k+1] = \text{SoC}[k] - \left( \frac{\eta_c \cdot I_{bat}[k] \cdot \Delta t}{36000} \right) \times 100\%$$

### 2.2 Modified Shepherd-Thevenin Dynamic Terminal Voltage

Terminal voltage under dynamic load current $I_{bat}(t)$ is governed by:

$$V_{bat}(t) = E_0 - K \left( \frac{Q_{nom}}{Q_{nom} - it} \right) i^* - R_{int} \cdot I_{bat}(t) + A \exp(-B \cdot it)$$

Where:
- $E_0 = 13.60\text{ V}$ (Battery constant voltage / Open Circuit Voltage fully charged).
- $K = 0.015\text{ V}$ (Polarization resistance coefficient).
- $Q_{nom} = 10.0\text{ Ah}$ (Battery rated capacity).
- $it = \int I_{bat} \, dt$ (Extracted charge in Ah).
- $R_{int} = 0.025\ \Omega$ (Internal Ohmic resistance).
- $A = 0.85\text{ V}$ (Exponential zone amplitude).
- $B = 3.5\text{ Ah}^{-1}$ (Exponential zone time constant inverse).

---

## 3. Electro-Thermal Rainflow Battery Degradation & Capacity Fade Model

Incremental capacity fade $\Delta\text{SoH}$ accounts for cycle aging and thermal stress:

$$\Delta \text{SoH}(t) = \sum_{m=1}^{M(t)} \frac{S_{\text{DoD}, m} \cdot S_{T, m} \cdot S_{\text{SoC}, m}}{N_{\text{life, ref}}}$$

$$\text{SoH}(t) = \text{SoH}(t_0) - \Delta \text{SoH}(t)$$

### Dynamic Stress Multipliers

1. **Depth-of-Discharge (DoD) Power Stress Multiplier ($S_{\text{DoD}}$):**
   $$S_{\text{DoD}} = \left( \frac{\text{DoD}}{\text{DoD}_{\text{ref}}} \right)^{k_d} = \left( \frac{100 - \text{SoC}}{100} \right)^{1.65}$$
   where $\text{DoD}_{ref} = 1.0$ ($100\%\text{ DoD}$), $k_d = 1.65$ for LiFePO4 chemistry.

2. **Arrhenius Thermal Acceleration Multiplier ($S_T$):**
   $$S_T = \exp\left[ \frac{-E_a}{R} \left( \frac{1}{T_{cell}} - \frac{1}{T_{ref}} \right) \right]$$
   where $E_a = 31,700\text{ J/mol}$ (activation energy for solid electrolyte interphase (SEI) growth), $R = 8.314\text{ J/(mol}\cdot\text{K)}$ (universal gas constant), $T_{ref} = 298.15\text{ K}$ ($25^\circ\text{C}$), and $T_{cell}$ is cell temperature in Kelvin.

3. **Average State-of-Charge Stress Multiplier ($S_{\text{SoC}}$):**
   $$S_{\text{SoC}} = \exp\left[ k_{\text{soc}} \left( \frac{\text{SoC}}{100} - \text{SoC}_{ref} \right) \right] = \exp\left[ 0.92 \left( \frac{\text{SoC}}{100} - 0.50 \right) \right]$$
   penalizing sustained high cell float voltages.

4. **Reference Cycle Life ($N_{\text{life, ref}}$):**
   $N_{\text{life, ref}} = 3000\text{ cycles}$ to $80\%\text{ SoH}$ ($20\%$ capacity fade) at $100\%\text{ DoD}$ and $25^\circ\text{C}$.

---

## 4. AC-DC Rectification & DC Bus Voltage Ripple Dynamics

### 4.1 Transformer Step-Down & Rectification Voltage

For single-phase 230V RMS mains feeding a $230\text{V}:12\text{V}$ transformer ($N_1/N_2 = 19.167$):

$$V_{sec, peak} = \sqrt{2} \cdot V_{sec, rms} = \sqrt{2} \times 12.0\text{ V} = 16.97\text{ V}$$

$$V_{DC, peak} = V_{sec, peak} - 2 V_F = 16.97\text{ V} - (2 \times 0.70\text{ V}) = 15.57\text{ V}$$

### 4.2 DC Bus Capacitive Ripple Voltage Formulation

Under continuous DC load power $P_{load}$ and distribution bus potential $V_{bus}$, full-wave ripple across filter capacitor $C_{filter} = 470\mu\text{F}$ is:

$$\Delta V_{ripple} = \frac{I_{load}}{2 f_{grid} C_{filter}} = \frac{P_{load} / V_{bus}}{2 \cdot (50\text{ Hz}) \cdot (470 \times 10^{-6}\text{ F})}$$

For nominal full load ($P_{load} = 63.0\text{ W}$, $I_{load} = 5.25\text{ A}$ @ 12V):

$$\Delta V_{ripple} = \frac{5.25\text{ A}}{2 \times 50 \times 470 \times 10^{-6}} = \frac{5.25}{0.047} = 111.7\text{ mV}$$

---

## 5. Sensor Signal Conditioning & ADC Quantization Models

### 5.1 Resistive Voltage Divider Transfer Function ($30\text{ k}\Omega / 10\text{ k}\Omega$)

$$V_{ADC}(t) = V_{bus}(t) \cdot \left( \frac{R_2}{R_1 + R_2} \right) = V_{bus}(t) \cdot \left( \frac{10000}{30000 + 10000} \right) = 0.250 \cdot V_{bus}(t)$$

$$\implies V_{bus, reconstructed}(t) = 4.00 \cdot V_{ADC}(t)$$

### 5.2 Allegro ACS712-05B Current Transducer Transfer Function

$$V_{ADC}(t) = V_{offset} + \left( Sens \cdot I_{measured}(t) \right) = 2.50\text{ V} + \left( 0.185\text{ V/A} \cdot I_{measured}(t) \right)$$

$$\implies I_{measured, reconstructed}(t) = \frac{V_{ADC}(t) - 2.50\text{ V}}{0.185\text{ V/A}}$$

### 5.3 12-Bit Successive Approximation Register (SAR) ADC Quantizer

Quantization interval step size $q$ for $V_{ref} = 3.30\text{ V}$ and $N_{bits} = 12$:

$$q = \frac{V_{ref}}{2^{N_{bits}} - 1} = \frac{3.30\text{ V}}{4095} = 8.0586 \times 10^{-4}\text{ V} \quad (\approx 0.8058\text{ mV/LSB})$$

Discrete digital integer code:

$$D_{code} = \text{floor}\left( \frac{\text{clamp}(V_{analog}, 0, V_{ref})}{V_{ref}} \times 4095 \right)$$

$$V_{quantized} = D_{code} \times q$$

---

## 6. Pareto Multi-Objective Optimization Formulation

The global microgrid supervisory objective is formulated as a constrained multi-objective cost index evaluated over the simulation horizon $H = 86,400\text{ s}$:

$$\min_{\pi} \mathcal{J}(\pi) = \int_{0}^{H} \Big[ w_1 \cdot f_1(\tau) + w_2 \cdot f_2(\tau) + w_3 \cdot f_3(\tau) + \Psi(s_\tau, a_\tau) \Big] d\tau$$

### Objective Components

1. **Utility Grid Import Cost ($f_1$):**
   $$f_1(t) = \text{Tariff}(t) \cdot \left( \frac{\max(0, P_{grid}(t))}{1000} \right) \cdot \frac{1}{3600}$$
   where $\text{Tariff}(t)$ follows the dynamic Time-of-Day pricing schedule:
   $$\text{Tariff}(t) = \begin{cases} ₹ 4.50/\text{kWh}, & \text{if } t \in [22:00, 06:00) \quad (\text{Off-Peak}) \\ ₹ 6.50/\text{kWh}, & \text{if } t \in [06:00, 18:00) \quad (\text{Standard Daytime}) \\ ₹ 9.80/\text{kWh}, & \text{if } t \in [18:00, 22:00) \quad (\text{Evening Peak}) \end{cases}$$

2. **Battery Capacity Degradation Monetary Penalty ($f_2$):**
   $$f_2(t) = C_{bat, capital} \cdot \Delta \text{SoH}(t) \times 10000.0$$
   where $C_{bat, capital}$ represents the replacement asset valuation.

3. **Prioritized Load Shedding Discomfort Penalty ($f_3$):**
   $$f_3(t) = \sum_{i=1}^{3} \lambda_i \cdot P_{shed, i}(t) \cdot \frac{\Delta t}{3600}$$
   with priority penalty weights:
   - $\lambda_1 = 100.0$ (Tier 1 Critical Load: $10\text{W}$)
   - $\lambda_2 = 10.0$ (Tier 2 Important Load: $18\text{W}$)
   - $\lambda_3 = 1.0$ (Tier 3 Flexible Load: $35\text{W}$)

4. **Hard Safety Barrier Penalty ($\Psi$):**
   $$\Psi(s_t, a_t) = \begin{cases} +\infty \ (10,000), & \text{if } V_{bus} < 10.5\text{V} \text{ or } T_{heatsink} \ge 85^\circ\text{C} \text{ or } \text{SoC} < 15\% \\ 0, & \text{otherwise} \end{cases}$$

5. **Pareto Weights:**
   $$w_1 = 0.45\text{ (Cost)}, \quad w_2 = 0.35\text{ (Battery Longevity)}, \quad w_3 = 0.20\text{ (Load Satisfaction)}$$

---

## 7. Master Mathematical Equations Reference Table

| Parameter / Equation | Symbol / Expression | Units | Physical Meaning | Simulink Implementation Block |
| :--- | :--- | :---: | :--- | :--- |
| **PV Current** | $I_{PV} = I_{ph} - I_0 [e^{\frac{q(V+IR_s)}{nkT}} - 1] - \frac{V+IR_s}{R_{sh}}$ | A | Single-diode photovoltaic output current | `sub_pv_generation/PV Array` |
| **Photocurrent** | $I_{ph} = [I_{sc} + K_i(T - T_{ref})] \frac{G}{G_{ref}}$ | A | Irradiance/thermal photogenerated current | `sub_pv_generation/PV Array` |
| **Battery SoC** | $\text{SoC}(t) = \text{SoC}_0 - \int \frac{\eta_c I_{bat}}{Q_{nom}} dt \times 100$ | % | Coulomb-counting state of charge | `sub_bess_battery/Coulomb Counter` |
| **Terminal Voltage**| $V_{bat} = E_0 - K\frac{Q}{Q-it}i^* - R_{int}I + Ae^{-Bit}$ | V | Dynamic battery terminal voltage under load | `sub_bess_battery/LiFePO4 Model` |
| **DoD Stress** | $S_{\text{DoD}} = (\text{DoD} / 1.0)^{1.65}$ | — | Cycle depth degradation acceleration | `sub_rainflow_evaluator/MATLAB Function` |
| **Thermal Stress** | $S_T = \exp[\frac{-E_a}{R}(\frac{1}{T_{cell}} - \frac{1}{T_{ref}})]$ | — | Arrhenius temperature degradation acceleration | `sub_rainflow_evaluator/MATLAB Function` |
| **Voltage Stress** | $S_{\text{SoC}} = \exp[0.92(\text{SoC}/100 - 0.50)]$ | — | Floating state-of-charge stress | `sub_rainflow_evaluator/MATLAB Function` |
| **Capacity Fade** | $\Delta\text{SoH} = \sum (S_{\text{DoD}} S_T S_{\text{SoC}}) / 3000$ | — | Cumulative capacity loss fraction | `sub_rainflow_evaluator/MATLAB Function` |
| **DC Peak Voltage** | $V_{DC, peak} = \sqrt{2} V_{sec, rms} - 2 V_F$ | V | Full-wave rectified peak DC voltage | `sub_ac_grid_rectifier/Universal Bridge` |
| **Bus Ripple** | $\Delta V_{ripple} = \frac{I_{load}}{2 f_{grid} C_{filter}}$ | V | Full-wave capacitor filtering ripple voltage | `sub_ac_grid_rectifier/Capacitor` |
| **Voltage Divider** | $V_{ADC} = 0.250 \cdot V_{bus}$ | V | Resistive attenuation transfer function | `sub_sensor_conditioning/Gain 0.25` |
| **Current Sensor** | $V_{ADC} = 2.50 + 0.185 \cdot I_{line}$ | V | ACS712-05B Hall transduction | `sub_sensor_conditioning/ACS712 Stage` |
| **ADC Quantizer** | $q = V_{ref} / 4095 = 0.8058\text{ mV}$ | V | 12-Bit SAR ADC quantization step | `sub_sensor_conditioning/Quantizer` |
| **Composite Index** | $J(t) = \int [w_1 f_1 + w_2 f_2 + w_3 f_3 + \Psi] dt$ | — | Global multi-objective optimization metric | `sub_rainflow_evaluator/MATLAB Function` |

---

_Next Chapter: [06_Parameters_and_Assumptions.md](06_Parameters_and_Assumptions.md) — Complete Parameter Database and Source Traceability Matrix._

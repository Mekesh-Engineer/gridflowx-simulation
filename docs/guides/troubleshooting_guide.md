# 🛠️ Troubleshooting & Numerical Convergence Guide

> **Project:** GridFlowX — Microgrid Simulation & Modeling  
> **Document ID:** `GFX-DIAG-v3.0` · **Status:** Approved

---

## 1. Quick Diagnostic Solutions Matrix

| Symptom / Error Message | Root Cause | Engineering Solution |
| :--- | :--- | :--- |
| **"Algebraic loop detected around Battery and Bus"** | Direct algebraic feedthrough between Simscape ideal switch and current sensor without a dynamic state delay. | Insert a **Memory** block (`simulink/Discrete/Memory`) or a unit delay ($z^{-1}$) with $T_s = 1\text{ ms}$ into the feedback control path. |
| **Simulation stalls or time step drops to $10^{-12}\text{ s}$** | High-frequency chattering in Stateflow transitions or stiff diode forward-voltage zero crossings. | Switch Solver from `ode45` to `ode23t` (trapezoidal rule with stiff damping) or `ode15s`. Increase diode snubber resistance $R_s$ to $1000\ \Omega$. |
| **Stateflow chart rapidly toggles Relay 3 (Relay Chatter)** | Absence of state hysteresis; battery voltage immediately recovers when load is disconnected. | Enforce hysteresis return transition: require $\text{SoC} \ge 50\%$ ($+10\%$ above the $40\%$ shed threshold). |
| **"Simscape-to-Simulink Converter: Unit Mismatch Warning"** | Output physical signal unit is not explicitly declared. | Open the **PS-Simulink Converter** and set `Output signal unit` explicitly to `V`, `A`, or `W`. |
| **DC Bus voltage exceeds 20V during sudden load drop** | Inductive flyback voltage spike across switched branch wiring. | Add a freewheeling flyback diode (e.g., `1N4007`) in anti-parallel with switched inductive loads. |
| **`startup.m` reports Missing Toolbox** | Required Simscape Electrical or Stateflow license is absent on machine. | Verify installed toolboxes via `ver` in MATLAB. Standalone mathematical scripts and unit tests will still execute in base MATLAB. |

---

## 2. Solver Recommendations

* **Default Solver:** `ode23t` (Moderately Stiff, Trapezoidal Rule)
* **Relative Tolerance:** `1e-4`
* **Absolute Tolerance:** `1e-6`
* **Max Step Size:** `1.0 s`
* **Zero-Crossing Control:** Adaptive (`Use local solver = Off`)

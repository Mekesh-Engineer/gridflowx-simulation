# 🏗️ System Architecture & Subsystem Specification

> **Project:** GridFlowX — AI-Driven Smart Microgrid Platform  
> **Document ID:** `GFX-ARCH-v3.0` · **Target Environment:** MATLAB / Simulink R2024b

---

## 1. High-Level Cyber-Physical Architecture

The **GridFlowX** microgrid consists of a physical power domain (Simscape Electrical) interconnected with a discrete cyber-control domain (Simulink & Stateflow).

```
                                  CYBER-PHYSICAL TOPOLOGY
 ┌────────────────────────────────────────────────────────────────────────────────────────┐
 │ PHYSICAL POWER DOMAIN (Simscape Electrical)                                            │
 │                                                                                        │
 │  [Solar PV (20W)] ────(Simscape +)───► [Relay 1: Solar] ──────┐                        │
 │  [AC Mains 230V] ──► [Rectifier] ────► [Relay 2: Grid] ───────┼──► [12V DC Common Bus] │
 │  [LiFePO4 (10Ah)] ───(Simscape ±)───► [Relay 3: Battery] ────┘          │              │
 │                                                                         │              │
 │                                                                         ├──► Tier 1    │
 │                                                                         ├──► Tier 2    │
 │                                                                         └──► Tier 3    │
 └──────────────────────────────────────────┬─────────────────────────────────────────────┘
                                            │ Physical Voltages & Currents
                                            ▼
 ┌────────────────────────────────────────────────────────────────────────────────────────┐
 │ SENSING & SIGNAL CONDITIONING DOMAIN                                                   │
 │  • 30kΩ/10kΩ Resistive Divider (0.25x attenuation)                                     │
 │  • ACS712-05B Current Transducer (185 mV/A sensitivity)                                │
 │  • 12-Bit Successive Approximation ADC Quantization (3.3V Vref, 0.8058 mV/LSB)          │
 └──────────────────────────────────────────┬─────────────────────────────────────────────┘
                                            │ Quantized Discrete Signals
                                            ▼
 ┌────────────────────────────────────────────────────────────────────────────────────────┐
 │ SUPERVISORY CONTROL & EVALUATION DOMAIN (Simulink / Stateflow)                         │
 │                                                                                        │
 │   ┌───────────────────────────────┐           ┌─────────────────────────────────────┐  │
 │   │  Stateflow 3-Tier Controller  │           │   Rainflow SoH Degradation Engine   │  │
 │   │  • 10% SoC Hysteresis         │           │   • Arrhenius Thermal Factor S_T    │  │
 │   │  • 70°C/85°C Thermal Cutoff   ├──────────►│   • DoD Stress Factor S_DoD         │  │
 │   │  • Peak Tariff Demand Shift   │           │   • Cumulative Multi-Objective J(t) │  │
 │   └───────────────┬───────────────┘           └─────────────────────────────────────┘  │
 └───────────────────┼────────────────────────────────────────────────────────────────────┘
                     │ Actuator Control Commands (Relay_Cmd_T1..T3)
                     ▼
             [Relay Actuators]
```

---

## 2. Subsystem Hierarchy Breakdown

```
models/top/gridflowx_microgrid.slx
│
├── Subsystem 1: sub_pv_generation.slx
│   ├── Simscape PV Array (36 Cells, 20W, Voc=21.6V)
│   ├── Dynamic Irradiance Signal Builder G(t)
│   └── Temperature Compensation Block
│
├── Subsystem 2: sub_bess_battery.slx
│   ├── Simscape LiFePO4 Battery Block (12.8V, 10Ah)
│   ├── Coulomb Counting SoC Estimator
│   └── Thermal Dissipation Model
│
├── Subsystem 3: sub_ac_grid_rectifier.slx
│   ├── Step-Down Transformer (230V RMS to 12V RMS)
│   ├── Full-Wave Bridge Rectifier (4x Silicon Diodes)
│   └── 470µF Bulk Electrolytic LC Smoothing Filter
│
├── Subsystem 4: sub_sensor_conditioning.slx
│   ├── Resistive Divider Transfer Function
│   ├── ACS712 Transducer Transfer Function
│   └── 12-Bit Discrete ADC Quantizer with Noise
│
├── Subsystem 5: sub_stateflow_controller.slx
│   ├── Tier 1 Critical Load Manager (Always ON)
│   ├── Tier 2 Important Load Manager (40% Cutoff, 50% Recovery)
│   ├── Tier 3 Flexible Load Manager (30% Cutoff, 50% Recovery)
│   └── Thermal Failsafe State (85°C Trip)
│
└── Subsystem 6: sub_rainflow_evaluator.slx
    ├── Rainflow Cycle Counting Algorithm
    ├── Cumulative Capacity Fade Delta_SoH Calculator
    ├── Time-of-Day Economic Cost Accumulator
    └── Multi-Objective Optimization Penalty Index J(t)
```

---

## 3. Mathematical Reference Summary

- **Single Diode PV Equation:**
  $$I_{PV} = I_{ph} - I_0 \left[ \exp\left( \frac{q(V_{PV} + I_{PV} R_s)}{n k T_{cell}} \right) - 1 \right] - \frac{V_{PV} + I_{PV} R_s}{R_{sh}}$$
- **Coulomb Counting SoC Equation:**
  $$\text{SoC}(t) = \text{SoC}(t_0) - \left( \frac{1}{C_{nominal}} \int_{t_0}^{t} \eta_c \cdot I_{bat}(\tau) \, d\tau \right) \times 100\%$$
- **Rainflow Capacity Degradation:**
  $$\Delta \text{SoH}(t) = \sum_{i=1}^{M(t)} \frac{S_{\text{DoD}, i} \cdot S_{T, i} \cdot S_{\text{SoC}, i}}{N_{\text{life, ref}}}$$
- **Multi-Objective Cost Penalty:**
  $$J(t) = \int_{0}^{t_{sim}} \Big[ w_1 (P_{grid} \cdot \text{Tariff}) + w_2 \Delta \text{SoH} + w_3 P_{shed} + \mathbb{I}_{safety} \Psi \Big] d\tau$$

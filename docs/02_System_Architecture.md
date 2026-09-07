# 🏗️ Chapter 02: System Architecture & Cross-Platform Mapping

> **Document ID:** `GFX-DOC-02` · **Version:** 4.0 · **Date:** June 2026  
> **Project:** GridFlowX — AI-Driven Smart Microgrid Monitoring and Management Platform  
> **Classification:** System Architecture Document (SAD) · Simulation Topology Specification  

---

## 1. High-Level Cyber-Physical System Architecture

The **GridFlowX** microgrid is structured as a closed-loop cyber-physical system spanning three primary engineering domains:
1. **Physical Power Domain (Simscape Electrical / Proteus SPICE):** Continuous electrical power flow from generation (PV), storage (LiFePO4 battery), and utility grid (AC step-down rectifier) to prioritized DC load branches via electromechanical relay switches.
2. **Sensing & Signal Conditioning Domain:** Continuous-to-discrete signal transduction including resistive voltage attenuation, Hall-effect current transduction, anti-aliasing low-pass filtering, and Successive Approximation Register (SAR) ADC quantization.
3. **Supervisory Intelligence & Actuation Domain (Stateflow / Firmware Core):** Discrete-time algorithmic arbitration executing a 4-state hysteresis controller, online Rainflow battery health tracking, and dynamic Time-of-Day (TOD) economic evaluation.

```
                                  CYBER-PHYSICAL SYSTEM TOPOLOGY
 ┌────────────────────────────────────────────────────────────────────────────────────────┐
 │ PHYSICAL POWER DOMAIN (Simscape Electrical)                                            │
 │                                                                                        │
 │  [Solar PV Array (20W)] ──(Simscape +)──► [Relay 3: Solar] ─────┐                       │
 │  [AC Mains 230V RMS] ───► [Rectifier] ───► [Relay 1: Grid] ─────┼──► [12V DC Bus]      │
 │  [LiFePO4 Pack (10Ah)] ──(Simscape ±)──► [Relay 2: Battery] ───┘          │             │
 │                                                                           │             │
 │                                                                           ├──► Tier 1 (10W Critical)
 │                                                                           ├──► Tier 2 (18W Normal)
 │                                                                           └──► Tier 3 (35W Flexible)
 └──────────────────────────────────────────┬─────────────────────────────────────────────┘
                                            │ Physical Voltages (V) & Currents (A)
                                            ▼
 ┌────────────────────────────────────────────────────────────────────────────────────────┐
 │ SENSING & SIGNAL CONDITIONING DOMAIN                                                   │
 │  • Resistive Dividers (30kΩ / 10kΩ → 0.25x attenuation, 4.0x software reconstruction)  │
 │  • Allegro ACS712 Transducers (185 mV/A sensitivity, 2.50V zero-current offset)         │
 │  • 100 Hz 1st-Order Anti-Aliasing Low-Pass Filters                                      │
 │  • 12-Bit Discrete ADC Quantization (3.30V Vref, 0.8058 mV/LSB resolution)             │
 └──────────────────────────────────────────┬─────────────────────────────────────────────┘
                                            │ Quantized Discrete Signals (100 Hz / Ts = 0.01s)
                                            ▼
 ┌────────────────────────────────────────────────────────────────────────────────────────┐
 │ SUPERVISORY CONTROL & EVALUATION DOMAIN (Simulink & Stateflow)                         │
 │                                                                                        │
 │   ┌───────────────────────────────┐           ┌─────────────────────────────────────┐  │
 │   │  Stateflow 3-Tier Controller  │           │   Rainflow SoH Degradation Engine   │  │
 │   │  • State_Normal (All On)      │           │   • Arrhenius Thermal Factor S_T    │  │
 │   │  • State_Shed_Tier3 (SoC<30%) ├──────────►│   • DoD Power Stress S_DoD          │  │
 │   │  • State_Shed_Tier2 (SoC<40%) │           │   • SoC Voltage Stress S_SoC        │  │
 │   │  • State_Emergency (Trip)     │           │   • Capacity Loss ΔSoH              │  │
 │   └───────────────┬───────────────┘           └─────────────────────────────────────┘  │
 │                   │                                       │                            │
 │                   │                                       ▼                            │
 │                   │                   ┌─────────────────────────────────────┐          │
 │                   │                   │   Time-of-Day Economic Evaluator    │          │
 │                   │                   │   • Off-Peak (₹4.50), Peak (₹9.80)  │          │
 │                   │                   │   • Multi-Objective Cost Index J(t) │          │
 │                   │                   └─────────────────────────────────────┘          │
 └───────────────────┼────────────────────────────────────────────────────────────────────┘
                     │ Actuator Control Signals (Relay_Cmd_T1..T3, Grid, Solar)
                     ▼
             [Relay Actuator Gates]
```

---

## 2. Abstraction Boundaries: Proteus vs. MATLAB/Simulink

The two simulation environments serve distinct, complementary engineering roles. Neither replaces the other:

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                      SIMULATION ABSTRACTION BOUNDARIES                          │
│                                                                                 │
│  ┌─────────────────────────────────────┐   ┌──────────────────────────────────┐ │
│  │         PROTEUS 9 SIMULATION        │   │     MATLAB/SIMULINK SIMULATION   │ │
│  ├─────────────────────────────────────┤   ├──────────────────────────────────┤ │
│  │ • Discrete Electronic SPICE Circuits│   │ • Multi-Domain Dynamic Power Flow│ │
│  │ • ATmega2560 AVR C++ Firmware Exec  │   │ • Simscape Physical Conservation │ │
│  │ • Pin-Level Wiring & Driver Gates   │   │ • 5-Parameter Diode PV Physics   │ │
│  │ • LM016L Parallel 16x2 Character LCD│   │ • Modified Shepherd-Thevenin BESS│ │
│  │ • Push-Button Debounce & INT2 ISR   │   │ • Online Rainflow Cycle Calculus │ │
│  │ • ULN2803A Darlington Transistors   │   │ • Time-of-Day Tariff Integration │ │
│  │ • Status LED Optical Diagnostics    │   │ • 24h Continuous Diurnal Scenarios││
│  │ • Microsecond Domain Switching      │   │ • Pareto Multi-Objective J(t)    │ │
│  └─────────────────────────────────────┘   └──────────────────────────────────┘ │
│                     ▲                                       ▲                   │
│                     │ Validation & Correlation (<5% Error) │                   │
│                     └───────────────────┬───────────────────┘                   │
│                                         ▼                                       │
│                         [PHYSICAL HIL BENCHTOP TESTBED]                         │
└─────────────────────────────────────────────────────────────────────────────────┘
```

### 2.1 The Role of Proteus Simulation
- **Target Microcontroller:** Arduino Mega 2560 (ATmega2560 @ 16.000 MHz).
- **Domain:** Board-level schematic verification, firmware testing (`atmega2560.ino`), Darlington transistor saturation, electromechanical relay coil energization, human-machine interface (6-button navigation), and 16x2 LCD display driver timing.
- **Time Horizon:** Seconds to minutes (real-time interactive execution).

### 2.2 The Role of MATLAB/Simulink Simulation
- **Target Framework:** MATLAB R2022b / R2023b / R2024b (Simulink, Simscape Electrical, Stateflow).
- **Domain:** System-level power balance, non-linear solar I-V/P-V curves under dynamic irradiance $G(t)$, battery Coulomb-counting State-of-Charge ($\text{SoC}$), continuous electro-thermal battery capacity fade ($\Delta\text{SoH}$), DC bus voltage ripple analysis, and multi-objective Pareto optimization.
- **Time Horizon:** 24 hours ($86,400\text{ s}$) continuous simulation.

---

## 3. Comprehensive Cross-Reference Matrix

The table below maps all functional components across the unified simulation architecture:
1. **Main Project Documentation:** `docs/` (Root)
2. **Proteus Hardware SPICE Simulation:** `simulation/circuits/proteus/`
3. **MATLAB/Simulink Cyber-Physical Model:** `simulation/models/` and `simulation/scripts/`

| Functional Component | Main Project Docs (`docs/`) | Proteus Schematic (`circuits/proteus/`) | MATLAB/Simulink Model (`models/`) | Implementation Status | Modeling Concordance & Differences |
| :--- | :--- | :--- | :--- | :---: | :--- |
| **Solar PV Source** | 20W Monocrystalline PV ($V_{mp}=17.2\text{V}, I_{mp}=1.16\text{A}, V_{oc}=21.6\text{V}$) | 18.0V DC Source (B1) with series diode | 5-Parameter Single-Diode Equivalent Circuit in Simscape Electrical | **Complete** | Proteus models an ideal 18V rail; Simulink models dynamic non-linear $G(t)$ and temperature derating. |
| **Battery Energy Storage** | 12.8V 10–20Ah 4S LiFePO4 pack with BMS | 12.0V–12.8V DC Battery Source (B2) | Modified Shepherd-Thevenin + Coulomb Counter + Thermal model | **Complete** | Proteus treats battery as a static DC node; Simulink tracks internal resistance $R_{int}$, Coulombic efficiency, and dynamic OCV. |
| **Battery Degradation** | Rainflow-Arrhenius electro-thermal capacity fade model | Not modeled in Proteus firmware | Full Rainflow-Arrhenius cycle extraction engine (`rainflow_degradation.m`) | **Complete in Simulink** | Proteus firmware only checks low-voltage cutoffs; Simulink computes cumulative $\Delta\text{SoH}$ and $S_{\text{DoD}}, S_T, S_{\text{SoC}}$ factors. |
| **AC Utility Grid** | 230V AC RMS, 50 Hz single-phase mains | 230V:15V Transformer (TR1) + W04M Bridge (BR1) + 1000µF filter | 230V:12V Linear Transformer + Universal Bridge (4 diodes) + 470µF filter | **Complete** | Proteus includes fuse/transient protection; Simulink models full-wave commutation and DC bus ripple ($\Delta V_{ripple}$). |
| **12V DC Common Bus** | 12.0V DC regulated distribution rail | 12.0V DC Rail + LM2596 step-down buck stage | 12.0V DC Simscape Electrical conservation line with ideal switches | **Complete** | Both enforce nominal 12V bus bounds ($10.5\text{V}\text{--}13.6\text{V}$). |
| **Relay Driver & Coils** | 8-Channel optoisolated relay module | ULN2803A Darlington array + 6 SPDT Relays with 60ms dead-time | Simscape Ideal Switches driven by digital Stateflow gate signals | **Complete** | Proteus models transistor base drive and coil delays; Simulink models discrete switching states. |
| **Tier 1 Critical Load** | 10W–15W (MCU, safety, emergency LED) | L2: 12V 15W Incandescent Lamp (1.25A @ 12V) | Tier 1 Resistor: $R_1 = 14.4\ \Omega$ ($10\text{ W}$ @ 12V) | **Complete** | In both environments, Tier 1 is never shed under normal operations. |
| **Tier 2 Important Load** | 18W–25W (refrigeration, fans, comms) | L3: 12V 25W Incandescent Lamp (2.08A @ 12V) | Tier 2 Resistor: $R_2 = 8.0\ \Omega$ ($18\text{ W}$ @ 12V) | **Complete** | Shed at $\text{SoC} < 40\%$ (Simulink) / $V_{bat} < 11.5\text{V}$ (Proteus). |
| **Tier 3 Flexible Load** | 35W–40W (water heating element, auxiliary) | L1: 12V 40W Incandescent Lamp (3.33A @ 12V) | Tier 3 Resistor: $R_3 = 4.11\ \Omega$ ($35\text{ W}$ @ 12V) | **Complete** | Shed at $\text{SoC} < 30\%$ (Simulink) / $V_{bat} < 12.2\text{V}$ (Proteus). |
| **Voltage Dividers** | 30kΩ/10kΩ divider (Ratio = 4.0) | 30kΩ/10kΩ dividers on A0 (Solar), A1 (Batt), A2 (Grid) | Gain $K = 0.25$ + 12-bit ADC quantizer + reconstruction gain $4.0$ | **Complete** | Exact electrical parameter matching across all three domains. |
| **Current Sensors** | ACS712-05B / ACS712-20A Hall sensors | ACS712-20A (100 mV/A, 2.5V offset) on A3–A5 | ACS712-05B model ($185\text{ mV/A}$, 2.5V offset) in sensor subsystem | **Complete** | Sensitivity calibrated for 5A nominal rating in Simulink and 20A in Proteus. |
| **Temperature Sensor** | DS18B20 1-Wire probe on power heatsink | DS18B20 on D41 (PL6) with 4.7kΩ pull-up | LM35/DS18B20 continuous thermal model with 70°C warn / 85°C trip | **Complete** | Proteus trips at 65°C; Simulink executes multi-stage 70°C warning and 85°C emergency trip. |
| **Supervisory Control** | Pareto RL Core (PPO/SAC) + Rule EMS | Procedural C++ priority loop (`processPowerPriorityEngine`) | 4-State Stateflow Chart with 10% SoC Hysteresis & Tariff arbitration | **Complete** | Proteus implements direct priority; Simulink models formal finite-state machine with hysteresis. |
| **Time-of-Day Tariff** | Off-peak (₹4.50), Standard (₹6.50), Peak (₹9.80) | Not implemented in Proteus | Dynamic TOD tariff accumulator (`tod_tariff_evaluator.m`) | **Complete in Simulink** | Evaluates 24-hour economic expenditure and composite penalty index $J(t)$. |
| **Emergency Failsafe** | Sub-10ms hardware cutoff | Hardware INT2 interrupt on D19 (PD2) (<10µs trip) | Stateflow `State_Emergency` (<10ms discrete step) | **Complete** | Hardware interrupt in Proteus; instantaneous state transition in Simulink. |

---

## 4. Multi-Domain Signal and Power Flow Architecture

The dynamic flow of power, signals, and control logic is structured as follows:

```
[20W Solar PV] ──► [Simscape Current Sens] ──► [Relay 3 (Solar)] ──┐
[230V AC Grid] ──► [Full Bridge + 470uF]   ──► [Relay 1 (Grid)]  ──┼──► [12V DC Common Rail]
[12.8V LiFePO4]──► [Bidirectional Sensor]  ──► [Relay 2 (Batt)]  ──┘          │
                                                                             ├──► [Tier 1 Critical: 10W]
                                                                             ├──► [Tier 2 Normal: 18W]
                                                                             └──► [Tier 3 Flexible: 35W]
                                                                                       │
    ┌──────────────────────────────────────────────────────────────────────────────────┘
    │
    ▼ [Physical Potentials & Currents]
[Resistive Dividers (30k/10k)] & [ACS712 Transducers]
    │
    ▼ [Conditioned Analog Signals: 0 - 3.3V]
[Anti-Aliasing Filter (100Hz)] ──► [Zero-Order Hold (Ts=0.01s)] ──► [12-Bit SAR ADC Quantizer]
    │
    ▼ [Discrete Digital Telemetry Bus: V_bus, I_solar, I_bat, I_grid, T_heatsink]
┌────────────────────────────────────────────────────────────────────────────────────────┐
│ STATEFLOW SUPERVISORY CONTROLLER & EVALUATION ENGINE                                   │
│                                                                                        │
│   • Coulomb Counter: SoC(t) = SoC_0 - ∫(eta * I_bat / Q_nom)                           │
│   • Stateflow FSM: Mode 1 (Normal) -> Mode 2 (Shed T3) -> Mode 3 (Shed T2) -> Mode 4   │
│   • Rainflow Engine: Delta_SoH = ∑ (S_DoD * S_T * S_SoC) / N_life_ref                   │
│   • TOD Evaluator: Cost(t) = ∫ (P_grid * Tariff(t)) dt                                 │
│   • Composite Penalty: J(t) = w1*Cost + w2*Delta_SoH*10000 + w3*P_shed*dt              │
└────────────────────────────────────────────────┬───────────────────────────────────────┘
                                                 │
                                                 ▼ [Digital Actuator Command Bus]
                      [Relay_Cmd_T1..T3, Relay_Cmd_Solar, Relay_Cmd_Grid]
                                                 │
                                                 ▼
                             [Simscape Ideal Switches Gate Ports]
```

---

_Next Chapter: [03_Simulink_Model_Architecture.md](03_Simulink_Model_Architecture.md) — Top-Level Simulink Model Hierarchy, Bus Specifications, and Port Mappings._

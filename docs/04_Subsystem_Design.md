# 🔌 Chapter 04: Detailed Subsystem Block-Level Design

> **Document ID:** `GFX-DOC-04` · **Version:** 4.0 · **Date:** June 2026  
> **Project:** GridFlowX — AI-Driven Smart Microgrid Monitoring and Management Platform  
> **Target Environment:** MATLAB R2022b / R2023b / R2024b (Simulink, Simscape Electrical, Stateflow)  

---

## 📑 Overview of Subsystems

This chapter provides the complete, block-by-block engineering design for all seven subsystems required to build, simulate, and validate the **GridFlowX** cyber-physical microgrid platform:

1. **Subsystem 1:** Solar Photovoltaic Power Generation Stage (`sub_pv_generation.slx`)
2. **Subsystem 2:** Battery Energy Storage System (BESS) & SoC Coulomb Counter (`sub_bess_battery.slx`)
3. **Subsystem 3:** Municipal AC Utility Grid & Step-Down Rectifier Stage (`sub_ac_grid_rectifier.slx`)
4. **Subsystem 4:** 12V DC Common Bus & Prioritized 3-Tier Load Bank (`sub_dc_bus_loads.slx`)
5. **Subsystem 5:** Sensor & Signal Conditioning Subsystem (`sub_sensor_conditioning.slx`)
6. **Subsystem 6:** 3-Tier Priority Load Shedding Controller (Stateflow) (`sub_stateflow_controller.slx`)
7. **Subsystem 7:** Rainflow SoH Degradation Engine & Multi-Objective Evaluator (`sub_rainflow_evaluator.slx`)

---

## 3.1 Subsystem 1: Solar Photovoltaic Generation Stage

### Purpose
Models a 20W peak monocrystalline solar photovoltaic module under dynamic 24-hour solar irradiance $G(t)$ ($0\text{--}1000\text{ W/m}^2$) and ambient cell temperature $T_{cell}(t)$. Evaluates non-linear single-diode I-V and P-V characteristic curves and outputs physical electrical power to the DC common bus.

### Subsystem Diagram
```
                       SUBSYSTEM 1: SOLAR PHOTOVOLTAIC STAGE
 ┌─────────────────────────────────────────────────────────────────────────────────┐
 │ [From Workspace: Irradiance G(t)] ──► [Simulink-PS Conv 1] ──► [Port: Ir]       │
 │ [Constant: Temp T_cell(t)]        ──► [Simulink-PS Conv 2] ──► [Port: T ]       │
 │                                                                    │            │
 │                                                                    ▼            │
 │                                                          ┌────────────────────┐ │
 │                                                          │ Simscape PV Array  │ │
 │                                                          │  (20W, 36 Cells)   │ │
 │                                                          └───────┬────┬───────┘ │
 │                                                                  │(+) │(-)      │
 │                                                                  ▼    ▼         │
 │                                                           [Current Sensor]      │
 │                                                                  │              │
 │                                                       ┌──────────┴──────────┐   │
 │                                                       │                     │   │
 │                                                       ▼                     ▼   │
 │                                               [PS-Simulink Conv]    Simscape Terminals
 │                                                       │              • PV_Pos (+)
 │                                                       ▼              • PV_Neg (-)
 │                                               [Outport: P_solar]                │
 └─────────────────────────────────────────────────────────────────────────────────┘
```

### Component Blocks Table (`Block → Parameter → Connection → Purpose`)

| Block Label | Library Path | Parameter Key & Exact Value | Connected Ports | Engineering Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **PV Array** | `simscape/Electrical/Sources/Solar Cell` or `PV Array` | Module: `User-defined`<br/>$P_{mp} = 20.0\text{ W}$<br/>$V_{mp} = 17.2\text{ V}$<br/>$I_{mp} = 1.16\text{ A}$<br/>$V_{oc} = 21.6\text{ V}$<br/>$I_{sc} = 1.28\text{ A}$<br/>Series cells: $36$<br/>Parallel strings: $1$ | In 1: `Ir`<br/>In 2: `T`<br/>Port `+`: `Current Sensor (+)`<br/>Port `-`: `PV_Neg` | Simulates non-linear 5-parameter photovoltaic generation physics. |
| **Irradiance Input** | `simulink/Sources/From Workspace` | Variable: `Irradiance_Profile_Data`<br/>Interpolation: `Linear`<br/>Form: `[Time, Irradiance]` | Out 1 $\to$ `Simulink-PS Converter 1` | Ingests 24-hour solar irradiance profile ($0\text{--}1000\text{ W/m}^2$). |
| **Cell Temperature** | `simulink/Sources/Constant` | Constant value: `25.0`<br/>(or dynamic $25.0 + 15 \cdot \frac{G}{1000}$) | Out 1 $\to$ `Simulink-PS Converter 2` | Provides cell operational temperature in $^\circ\text{C}$. |
| **Simulink-PS 1** | `nesl_utility/Simulink-PS Converter` | Input signal unit: `W/m^2`<br/>Filter: `Off` | In 1 $\to$ `PV Array [Ir]` | Converts Simulink irradiance into Simscape physical domain. |
| **Simulink-PS 2** | `nesl_utility/Simulink-PS Converter` | Input signal unit: `degC`<br/>Filter: `Off` | In 1 $\to$ `PV Array [T]` | Converts Simulink temperature into Simscape physical domain. |
| **Current Sensor** | `simscape/Electrical/Sensors/Current Sensor` | Output: Physical signal `I` | Port `+`: `PV Array (+)`<br/>Port `-`: `Outport PV_Pos`<br/>Port `I`: `PS-Simulink` | Measures continuous PV branch generation current. |
| **Voltage Sensor** | `simscape/Electrical/Sensors/Voltage Sensor` | Output: Physical signal `V` | Port `+`: `PV_Pos`<br/>Port `-`: `PV_Neg` | Measures module terminal voltage. |
| **Product: Power** | `simulink/Math Operations/Product` | Multiplication: `* *` | In 1: `V_pv`<br/>In 2: `I_pv` | Computes instantaneous solar power $P_{\text{pv}} = V_{\text{pv}} \times I_{\text{pv}}$. |
| **Outport: P_solar**| `simulink/Sinks/Outport` | Port: `1`, Data type: `double`, Unit: `W` | In 1 $\to$ `Product: Power` | Transmits calculated solar power to supervisory controller. |

### Subsystem Wiring Connections
1. `From Workspace: Irradiance` $\to$ `Simulink-PS Converter 1` $\to$ `PV Array [Port Ir]`.
2. `Constant: Cell Temperature` $\to$ `Simulink-PS Converter 2` $\to$ `PV Array [Port T]`.
3. `PV Array [Port +]` $\to$ `Current Sensor [Port +]`.
4. `Current Sensor [Port -]` $\to$ `Simscape Subsystem Port: PV_Pos`.
5. `PV Array [Port -]` $\to$ `Simscape Subsystem Port: PV_Neg` (and connected to Electrical Reference Ground).
6. `Current Sensor [Port I]` $\to$ `PS-Simulink Converter (I)` $\to$ `Product [In 1]`.
7. `Voltage Sensor [Port V]` $\to$ `PS-Simulink Converter (V)` $\to$ `Product [In 2]`.
8. `Product [Out 1]` $\to$ `Outport: P_solar`.

---

## 3.2 Subsystem 2: Battery Energy Storage System (BESS) & Coulomb Counter

### Purpose
Models a 12.8V 10Ah (128Wh) 4S Lithium Iron Phosphate (LiFePO4) battery pack using a modified Shepherd-Thevenin equivalent circuit coupled with an active discrete Coulomb-counting State-of-Charge ($\text{SoC}$) tracking algorithm with directional charge/discharge Coulombic efficiencies ($\eta_c = 0.96 / 0.99$).

### Subsystem Diagram
```
                 SUBSYSTEM 2: BATTERY & COULOMB COUNTING SOC STAGE
 ┌─────────────────────────────────────────────────────────────────────────────────┐
 │                               ┌──────────────────────┐                          │
 │  Simscape Battery (+) ◄───────┤ Simscape LiFePO4     │                          │
 │  Simscape Battery (-) ◄───────┤ (12.8V, 10Ah, 4S)    │                          │
 │                               └──────────┬───────────┘                          │
 │                                          │ [Port I]                             │
 │                                          ▼                                      │
 │                                 [PS-Simulink Converter]                         │
 │                                          │                                      │
 │                                          ▼                                      │
 │      [Gain: 1/(10*3600)] ◄────── [Current I_bat (A)]                            │
 │              │                                                                  │
 │              ▼                                                                  │
 │       [Integrator: 1/s] ──► [Gain: -100] ──► [Sum (+)] ◄── [Constant: SoC_0=85%]│
 │                                                  │                              │
 │                                                  ▼                              │
 │                                       [Saturation: 0-100%]                      │
 │                                                  │                              │
 │                                                  ▼                              │
 │                                          [Outport: SoC (%)]                     │
 └─────────────────────────────────────────────────────────────────────────────────┘
```

### Component Blocks Table (`Block → Parameter → Connection → Purpose`)

| Block Label | Library Path | Parameter Key & Exact Value | Connected Ports | Engineering Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **LiFePO4 Battery** | `simscape/Electrical/Sources/Battery` | Type: `Lithium-Iron-Phosphate`<br/>Nominal Voltage: $V_{nom} = 12.8\text{ V}$<br/>Rated Capacity: $Q = 10.0\text{ Ah}$<br/>Initial SoC: $85.0\%$<br/>Full Charge Voltage: $14.4\text{ V}$<br/>Internal Resistance: $R_{int} = 0.025\ \Omega$ | Port `+`: `Current Sensor (+)`<br/>Port `-`: `Outport Bat_Neg` | Simulates electrochemical cell potential and dynamic internal resistance. |
| **Current Sensor (Bat)** | `simscape/Electrical/Sensors/Current Sensor` | Measures directional current: $I > 0$ (Discharge), $I < 0$ (Charge) | Port `+`: `Battery (+)`<br/>Port `-`: `Bat_Pos`<br/>Port `I`: `PS-Simulink` | Senses continuous battery charge/discharge line current. |
| **PS-Simulink (I_bat)** | `nesl_utility/PS-Simulink Converter` | Unit: `A`, Filtering: `Off` | Port `I` $\to$ `Signal: I_bat` | Translates physical current into Simulink numeric signal. |
| **Coulombic Efficiency**| `simulink/User-Defined Functions/MATLAB Function` | Function: `eta = (I >= 0)*0.99 + (I < 0)*0.96` | In 1: `I_bat`<br/>Out 1: `I_eff` | Applies directional Coulombic losses during charge/discharge. |
| **Capacity Scale Gain** | `simulink/Math Operations/Gain` | Value: $\frac{1}{10.0 \times 3600} = 2.7778 \times 10^{-5}\text{ C}^{-1}$ | In 1 $\to$ `Integrator` | Scales Ampere-seconds into fractional capacity. |
| **SoC Integrator** | `simulink/Continuous/Integrator` | Initial Condition: $0.0$, Wrap state: `Off` | In 1 $\to$ `Normalizer Gain` | Integrates net charge flow over simulation time. |
| **Normalizer Gain** | `simulink/Math Operations/Gain` | Value: $-100.0$ | In 1 $\to$ `Sum (+ +)` | Inverts discharge polarity and converts to percentage. |
| **Initial SoC Constant**| `simulink/Sources/Constant` | Value: `85.0` (%) | In 2 $\to$ `Sum (+ +)` | Sets baseline starting State of Charge. |
| **Sum Block** | `simulink/Math Operations/Sum` | Signs: `+ +` | In 1: Integrator<br/>In 2: Constant | Computes $\text{SoC}(t) = \text{SoC}_0 - \Delta\text{SoC}$. |
| **SoC Saturation** | `simulink/Discontinuities/Saturation` | Upper limit: `100.0`, Lower limit: `0.0` | In 1 $\to$ `Outport: SoC` | Prevents non-physical boundary overshoots. |
| **Outport: SoC** | `simulink/Sinks/Outport` | Port: `1`, Data type: `double`, Unit: `%` | In 1 $\to$ Controller | Broadcasts validated State-of-Charge. |

---

## 3.3 Subsystem 3: Municipal AC Utility Grid & Step-Down Rectifier

### Purpose
Models single-phase 230V RMS 50Hz utility grid mains, step-down transformer isolation (230V:12V RMS), full-wave uncontrolled bridge rectification (4 silicon diodes, $V_F = 0.7\text{V}$), and bulk capacitive LC filtering ($470\mu\text{F}$, $ESR = 0.045\ \Omega$) producing unregulated $12\text{--}15.57\text{V}$ DC.

### Subsystem Diagram
```
                 SUBSYSTEM 3: MUNICIPAL AC GRID & RECTIFIER STAGE
 ┌─────────────────────────────────────────────────────────────────────────────────┐
 │ [AC Voltage Source] ──► [Linear Transformer] ──► [Universal Bridge] ──► [Filter]│
 │  (230Vrms, 50Hz)        (230V -> 12V AC)         (4x Diodes Bridge)     (470uF) │
 │                                                          │                │     │
 │                                                          ▼                ▼     │
 │                                                  Simscape Grid (+) ───────┴─────┤
 │                                                  Simscape Grid (-) ─────────────┤
 │                                                          │                      │
 │                                                          ▼                      │
 │                                                [Voltage & Current Sensor]       │
 │                                                          │                      │
 │                                                          ▼                      │
 │                                                [Outports: V_grid, I_grid]       │
 └─────────────────────────────────────────────────────────────────────────────────┘
```

### Component Blocks Table (`Block → Parameter → Connection → Purpose`)

| Block Label | Library Path | Parameter Key & Exact Value | Connected Ports | Engineering Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **AC Voltage Source** | `simscape/Electrical/Sources/AC Voltage Source` | Peak Amplitude: $V_m = 230 \times \sqrt{2} = 325.27\text{ V}$<br/>Frequency: $f = 50.0\text{ Hz}$<br/>Phase: $0.0\text{ rad}$ | Port `+`, `-`: `Transformer Primary` | Simulates single-phase utility electrical grid. |
| **Linear Transformer**| `simscape/Electrical/Passives/Linear Transformer` | Nominal Power: $150\text{ VA}$<br/>Winding 1: $V_1 = 230\text{ V}_{rms}, R_1 = 2.5\ \Omega, L_1 = 0.05\text{ H}$<br/>Winding 2: $V_2 = 12.0\text{ V}_{rms}, R_2 = 0.04\ \Omega, L_2 = 0.001\text{ H}$ | Primary: `AC Source`<br/>Secondary: `Bridge AC Terminals` | Steps down high-voltage AC to low-voltage 12V AC with galvanic isolation. |
| **Universal Bridge** | `simscape/Electrical/Power Electronics/Universal Bridge` | Arms: `2 (Full Bridge 4 Diodes)`<br/>Forward Voltage: $V_F = 0.70\text{ V}$<br/>Snubber Resistance: $R_s = 500\ \Omega$<br/>Snubber Capacitance: $C_s = 0.1\mu\text{F}$ | AC Terminals: `Transformer Sec`<br/>DC `+`: `Filter Cap (+)`<br/>DC `-`: `Common GND` | Converts bidirectional AC into rectified pulsing DC. |
| **Filter Capacitor** | `simscape/Electrical/Passives/Capacitor` | Capacitance: $C = 470\times 10^{-6}\text{ F}$ ($470\mu\text{F}$)<br/>Series Resistance: $ESR = 0.045\ \Omega$ | Port `+`: `DC Bus Relay Contact`<br/>Port `-`: `Common GND` | Smooths full-wave rectification ripple voltage. |
| **DC Voltage Sensor** | `simscape/Electrical/Sensors/Voltage Sensor` | Measures rectified DC voltage | Across DC output | Provides rectified voltage measurement. |

---

## 3.4 Subsystem 4: 12V DC Common Bus & Prioritized 3-Tier Load Bank

### Purpose
Forms the central physical energy arbitration node of the microgrid. Houses the 12.0V DC distribution bus, three source-coupling ideal relay switches (Solar, Battery, Grid), and three prioritized switched load branches:
- **Tier 1 (Critical):** $R_1 = 14.40\ \Omega$ ($10.0\text{ W}$ @ 12V) — Microcontroller, telemetry, safety devices.
- **Tier 2 (Important):** $R_2 = 8.00\ \Omega$ ($18.0\text{ W}$ @ 12V) — Ventilation fans, communications.
- **Tier 3 (Flexible):** $R_3 = 4.11\ \Omega$ ($35.0\text{ W}$ @ 12V) — Water heating element, auxiliary loads.

### Subsystem Diagram
```
                     SUBSYSTEM 4: 12V DC COMMON BUS & LOAD BANK
 ┌─────────────────────────────────────────────────────────────────────────────────┐
 │                                                                                 │
 │   Simscape PV (+)   ──► [Ideal Switch: Solar] ──┐                               │
 │   Simscape Bat (±)  ──► [Ideal Switch: Bat  ] ──┼──► [12V DC Common Rail]       │
 │   Simscape Grid (+) ──► [Ideal Switch: Grid ] ──┘          │                    │
 │                                                            │                    │
 │        ┌───────────────────────────────────────────────────┼────────────────────┤
 │        │                                                   │                    │
 │        ▼                                                   ▼                    ▼
 │  [Switch: RL4]                                       [Switch: RL5]        [Switch: RL6]
 │        │                                                   │                    │
 │        ▼                                                   ▼                    ▼
 │  [Tier 1: 14.40 Ω]                                   [Tier 2: 8.00 Ω]     [Tier 3: 4.11 Ω]
 │   (10W Critical)                                      (18W Important)      (35W Flexible)
 │        │                                                   │                    │
 │        └───────────────────────────────────────────────────┴────────────────────┤
 │                                                                                 │
 │   Common DC Negative Return Ground ─────────────────────────────────────────────┘
 └─────────────────────────────────────────────────────────────────────────────────┘
```

### Component Blocks Table (`Block → Parameter → Connection → Purpose`)

| Block Label | Library Path | Parameter Key & Exact Value | Connected Ports | Engineering Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **Switch Solar (RL3)**| `simscape/Electrical/Passives/Ideal Switch` | Ron: $0.001\ \Omega$, Gmin: $10^{-6}\ \Omega^{-1}$ | Contact: `PV_Pos` to `DC Bus`<br/>Gate: `Relay_Cmd_Solar` | Electromechanically couples/isolates solar generation. |
| **Switch Battery (RL2)**| `simscape/Electrical/Passives/Ideal Switch`| Ron: $0.001\ \Omega$, Gmin: $10^{-6}\ \Omega^{-1}$ | Contact: `Bat_Pos` to `DC Bus`<br/>Gate: `Relay_Cmd_Battery` | Couples/isolates bidirectional battery storage. |
| **Switch Grid (RL1)** | `simscape/Electrical/Passives/Ideal Switch` | Ron: $0.001\ \Omega$, Gmin: $10^{-6}\ \Omega^{-1}$ | Contact: `Grid_Pos` to `DC Bus`<br/>Gate: `Relay_Cmd_Grid` | Couples/isolates utility grid rectified fallback. |
| **Resistor Tier 1** | `simscape/Electrical/Passives/Resistor` | Resistance: $R_1 = 14.40\ \Omega$ | In series with `Switch Tier 1` | Simulates 10W uninterruptible critical load. |
| **Switch Tier 1 (RL4)**| `simscape/Electrical/Passives/Ideal Switch`| Ron: $0.001\ \Omega$ | Gate: `Relay_Cmd_Tier1` | Actuates Tier 1 critical load branch. |
| **Resistor Tier 2** | `simscape/Electrical/Passives/Resistor` | Resistance: $R_2 = 8.00\ \Omega$ | In series with `Switch Tier 2` | Simulates 18W important load. |
| **Switch Tier 2 (RL5)**| `simscape/Electrical/Passives/Ideal Switch`| Ron: $0.001\ \Omega$ | Gate: `Relay_Cmd_Tier2` | Actuates Tier 2 load branch (shed at $\text{SoC} < 40\%$). |
| **Resistor Tier 3** | `simscape/Electrical/Passives/Resistor` | Resistance: $R_3 = 4.11\ \Omega$ | In series with `Switch Tier 3` | Simulates 35W flexible load. |
| **Switch Tier 3 (RL6)**| `simscape/Electrical/Passives/Ideal Switch`| Ron: $0.001\ \Omega$ | Gate: `Relay_Cmd_Tier3` | Actuates Tier 3 load branch (shed at $\text{SoC} < 30\%$). |

---

## 3.5 Subsystem 5: Sensor & Signal Conditioning Subsystem

### Purpose
Emulates the physical electronic transduction circuitry and microcontroller Analog-to-Digital Converter (ADC):
1. **Resistive Voltage Divider:** $30\text{ k}\Omega / 10\text{ k}\Omega$ scaling continuous $0\text{--}20\text{V}$ bus potentials to $0\text{--}3.30\text{V}$ ($0.25\times$).
2. **ACS712-05B Current Transducers:** $185\text{ mV/A}$ sensitivity with $2.50\text{V}$ quiescent zero-current offset.
3. **Anti-Aliasing Filters:** 1st-order analog low-pass filters ($\omega_c = 2\pi \cdot 100\text{ rad/s} = 628.3\text{ rad/s}$).
4. **Discrete SAR ADC Quantizer:** 12-bit discrete quantization ($V_{ref} = 3.30\text{V}, q = 0.8058\text{ mV/LSB}, T_s = 0.01\text{ s}$).

### Subsystem Diagram
```
                 SUBSYSTEM 5: SENSORS & SIGNAL CONDITIONING
 ┌─────────────────────────────────────────────────────────────────────────────────┐
 │ [Raw V_bus (0-20V)] ──► [Gain: 0.25] ──► [LPF 100Hz] ──► [ZOH: 0.01s] ──► [Quantizer 12-Bit] ──► [V_ADC]
 │                                                                                                     │
 │ [Raw I_line (±5A)]  ──► [Gain: 0.185] ─┐                                                           │
 │                         [Const: 2.5V] ─┴► [Sum (+ +)] ──► [LPF] ──► [ZOH] ──► [Quantizer] ──────► [I_ADC]
 └─────────────────────────────────────────────────────────────────────────────────┘
```

### Component Blocks Table (`Block → Parameter → Connection → Purpose`)

| Block Label | Library Path | Parameter Key & Exact Value | Connected Ports | Engineering Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **Voltage Divider Gain**| `simulink/Math Operations/Gain` | Gain: $K_{div} = \frac{10}{30 + 10} = 0.250$ | In 1: `V_bus_raw`<br/>Out 1: `Anti-Aliasing Filter` | Attenuates DC bus potential to safe ADC range ($0\text{--}3.3\text{V}$). |
| **ACS712 Sensitivity** | `simulink/Math Operations/Gain` | Gain: $Sens = 0.185\text{ V/A}$ | In 1: `I_line_raw`<br/>Out 1: `Sum Offset` | Converts line current into proportional voltage delta. |
| **ACS712 Offset Sum** | `simulink/Math Operations/Sum` | Signs: `+ +`<br/>Input 2: `Constant 2.50 V` | In 1: Scaled current<br/>In 2: 2.50V offset | Imposes 2.50V zero-current quiescent level. |
| **Anti-Aliasing Filter**| `simulink/Continuous/Transfer Fcn` | Numerator: `[628.3]`<br/>Denominator: `[1, 628.3]` | In 1 $\to$ `Zero-Order Hold` | Suppresses high-frequency switching harmonics above 100 Hz. |
| **Zero-Order Hold** | `simulink/Discrete/Zero-Order Hold` | Sample Time: $T_s = 0.01\text{ s}$ ($100\text{ Hz}$) | In 1 $\to$ `Quantizer` | Models discrete MCU ADC sampling rate. |
| **12-Bit Quantizer** | `simulink/Discontinuities/Quantizer`| Quantization Interval: $q = \frac{3.30}{4095} = 8.0586 \times 10^{-4}\text{ V}$ | In 1 $\to$ `Outport ADC` | Simulates finite SAR ADC resolution and quantization error. |

---

## 3.6 Subsystem 6: Stateflow 3-Tier Supervisory Controller

### Purpose
Implements the autonomous 4-state supervisory finite-state machine with dynamic $10\%$ State-of-Charge hysteresis and multi-tier priority load shedding:
- **`State_Normal` (Mode 1):** Full microgrid operation (Tier 1, Tier 2, Tier 3 active).
- **`State_Shed_Tier3` (Mode 2):** Sheds Tier 3 flexible loads ($35\text{W}$) when $\text{SoC} < 30\%$, during peak tariff periods, or heatsink temperature $> 70^\circ\text{C}$. Restores only when $\text{SoC} \ge 50\%$ ($10\%$ hysteresis above $40\%$).
- **`State_Shed_Tier2` (Mode 3):** Sheds Tier 2 important loads ($18\text{W}$) when $\text{SoC} < 40\%$. Restores when $\text{SoC} \ge 45\%$.
- **`State_Emergency` (Mode 4):** Deep undervoltage ($\text{SoC} < 15\%$) or thermal runaway ($T_{heatsink} > 85^\circ\text{C}$) emergency trip isolating Solar and Battery and engaging Grid fallback.

### State Transition Diagram
```
                 SUBSYSTEM 6: STATEFLOW PRIORITY LOAD SHEDDING ENGINE
 ┌────────────────────────────────────────────────────────────────────────────────────────┐
 │                                                                                        │
 │             ┌──────────────────────────────────────────────────────────┐               │
 │             │                      State_Normal                        │               │
 │             │  entry: Relay_T1=1; Relay_T2=1; Relay_T3=1; Mode=1;      │               │
 │             └────────────────────────────┬─────────────────────────────┘               │
 │                     │                    ▲                                             │
 │   [SoC < 30 ||      │                    │  [SoC > 50 && Tariff==0 &&                  │
 │    Tariff==1 ||     │                    │   T_heatsink < 60]                          │
 │    T_heatsink > 70] │                    │  (10% Hysteresis Recovery)                  │
 │                     ▼                    │                                             │
 │             ┌────────────────────────────┴─────────────────────────────┐               │
 │             │                    State_Shed_Tier3                      │               │
 │             │  entry: Relay_T1=1; Relay_T2=1; Relay_T3=0; Mode=2;      │               │
 │             └────────────────────────────┬─────────────────────────────┘               │
 │                     │                    ▲                                             │
 │   [SoC < 40]        │                    │  [SoC > 45]                                 │
 │                     ▼                    │                                             │
 │             ┌────────────────────────────┴─────────────────────────────┐               │
 │             │                    State_Shed_Tier2                      │               │
 │             │  entry: Relay_T1=1; Relay_T2=0; Relay_T3=0; Mode=3;      │               │
 │             └────────────────────────────┬─────────────────────────────┘               │
 │                     │                    ▲                                             │
 │   [SoC < 15 ||      │                    │  [SoC > 25 && T_heatsink < 60]              │
 │    T_heatsink > 85] │                    │                                             │
 │                     ▼                    │                                             │
 │             ┌────────────────────────────┴─────────────────────────────┐               │
 │             │                    State_Emergency                       │               │
 │             │  entry: Relay_T1=1; Relay_T2=0; Relay_T3=0; Mode=4;      │               │
 │             │         Relay_Grid=1; Relay_Solar=0;                     │               │
 │             └──────────────────────────────────────────────────────────┘               │
 └────────────────────────────────────────────────────────────────────────────────────────┘
```

### Complete Stateflow Chart Code Specification

```matlab
% STATEFLOW CHART: GridFlowX_Supervisory_Controller
% Update Method: Discrete (Sample Time = 0.01 s)
% Inputs:  SoC (double), P_solar (double), T_heatsink (double), Tariff_Flag (boolean)
% Outputs: Relay_T1 (boolean), Relay_T2 (boolean), Relay_T3 (boolean),
%          Relay_Grid (boolean), Relay_Solar (boolean), Relay_Battery (boolean), State_Mode (int32)

chart GridFlowX_Supervisory_Controller
  state State_Normal:
    entry:
      Relay_T1 = true;
      Relay_T2 = true;
      Relay_T3 = true;
      Relay_Solar = true;
      Relay_Battery = true;
      Relay_Grid = (P_solar < 5.0 && SoC < 60.0);
      State_Mode = 1;

  state State_Shed_Tier3:
    entry:
      Relay_T1 = true;
      Relay_T2 = true;
      Relay_T3 = false;
      Relay_Solar = true;
      Relay_Battery = true;
      Relay_Grid = (SoC < 35.0);
      State_Mode = 2;

  state State_Shed_Tier2:
    entry:
      Relay_T1 = true;
      Relay_T2 = false;
      Relay_T3 = false;
      Relay_Solar = true;
      Relay_Battery = (SoC >= 20.0);
      Relay_Grid = true;
      State_Mode = 3;

  state State_Emergency:
    entry:
      Relay_T1 = true;
      Relay_T2 = false;
      Relay_T3 = false;
      Relay_Solar = false;
      Relay_Battery = false;
      Relay_Grid = true;
      State_Mode = 4;

  % Transition Conditions
  State_Normal -> State_Shed_Tier3:
    [SoC < 30.0 || Tariff_Flag == 1 || T_heatsink > 70.0];

  State_Shed_Tier3 -> State_Normal:
    [SoC >= 50.0 && Tariff_Flag == 0 && T_heatsink < 60.0];

  State_Shed_Tier3 -> State_Shed_Tier2:
    [SoC < 40.0];

  State_Shed_Tier2 -> State_Shed_Tier3:
    [SoC >= 45.0 && T_heatsink < 70.0];

  State_Shed_Tier2 -> State_Emergency:
    [SoC < 15.0 || T_heatsink >= 85.0];

  State_Emergency -> State_Shed_Tier2:
    [SoC >= 25.0 && T_heatsink < 60.0];
end
```

---

## 3.7 Subsystem 7: Rainflow SoH Degradation Engine & Evaluator

### Purpose
Computes real-time electro-thermal battery capacity fade ($\Delta\text{SoH}$), tracking depth-of-discharge cycles, Arrhenius cell temperature acceleration ($S_T$), and average state-of-charge stress ($S_{\text{SoC}}$). Ingests dynamic Time-of-Day electricity tariffs and unserved load power to compute the composite optimization penalty index $J(t)$.

### Subsystem Diagram
```
                 SUBSYSTEM 7: RAINFLOW DEGRADATION & MULTI-OBJECTIVE EVALUATOR
 ┌─────────────────────────────────────────────────────────────────────────────────┐
 │                                                                                 │
 │ [Inputs] ──────► ┌───────────────────────────────────────────┐ ──────► [Outputs]│
 │  ├── I_bat(t)    │   MATLAB Function Block:                  │  ├── Delta_SoH   │
 │  ├── T_cell(t)   │   `evaluate_microgrid_metrics.m`          │  ├── SoH_percent │
 │  ├── SoC(t)      │   - Rainflow Half-Cycle Counter           │  ├── Grid_Cost_₹ │
 │  ├── P_grid(t)   │   - Arrhenius Thermal Acceleration S_T    │  └── Index_J(t)  │
 │  ├── P_shed(t)   │   - Multi-Objective Pareto Penalty Matrix │                  │
 │  └── Tariff(t)   └───────────────────────────────────────────┘                  │
 └─────────────────────────────────────────────────────────────────────────────────┘
```

### Complete Embedded MATLAB Function Code

```matlab
function [Delta_SoH, SoH_percent, Grid_Cost, Index_J] = evaluate_microgrid_metrics(I_bat, T_cell, SoC, P_grid, P_shed, Tariff)
%#codegen
% EVALUATE_MICROGRID_METRICS - Computes electro-thermal battery fade and cost metrics
% Inputs:
%   I_bat       - Battery line current (A)
%   T_cell      - Battery cell temperature (degC)
%   SoC         - Battery State of Charge (%)
%   P_grid      - Grid power imported (W)
%   P_shed      - Load power shed / unserved (W)
%   Tariff      - Active electricity tariff (INR/kWh)
% Outputs:
%   Delta_SoH   - Cumulative battery capacity loss (fraction)
%   SoH_percent - Battery State of Health (%)
%   Grid_Cost   - Cumulative grid energy cost (INR)
%   Index_J     - Composite optimization penalty index

persistent cum_cost cum_delta_soh

if isempty(cum_cost)
    cum_cost = 0.0;
    cum_delta_soh = 0.0;
end

% Discrete integrator step size (Ts = 0.01 s)
dt = 0.01;

% 1. Arrhenius & Rainflow Electro-Thermal Constants
Ea       = 31700.0;    % Activation energy for SEI growth (J/mol)
R_gas    = 8.314;      % Universal gas constant (J/(mol*K))
T_ref_K  = 298.15;     % Reference temperature (25 degC in Kelvin)
T_kelvin = T_cell + 273.15;
N_ref    = 3000.0;     % Reference cycle life to 80% SoH at 100% DoD

% 2. Dynamic Stress Multipliers
DoD    = max(0.0, (100.0 - SoC) / 100.0);
S_dod  = max(1.0, DoD^1.65);
S_temp = exp((-Ea / R_gas) * ((1.0 / max(100.0, T_kelvin)) - (1.0 / T_ref_K)));
S_soc  = exp(0.92 * ((SoC / 100.0) - 0.50));

% 3. Incremental Capacity Fade (Ah throughput method)
d_ah          = abs(I_bat) * (dt / 3600.0);
d_soh         = (d_ah / (2.0 * 10.0)) * (S_dod * S_temp * S_soc) / N_ref;
cum_delta_soh = cum_delta_soh + d_soh;

Delta_SoH   = cum_delta_soh;
SoH_percent = max(0.0, 100.0 - (cum_delta_soh * 100.0));

% 4. Cumulative Utility Electricity Cost (INR)
energy_kwh = (max(0.0, P_grid) * dt) / (3600.0 * 1000.0);
cum_cost   = cum_cost + (energy_kwh * Tariff);
Grid_Cost  = cum_cost;

% 5. Multi-Objective Composite Penalty Index J(t)
w1 = 0.45; % Cost weight
w2 = 0.35; % Battery degradation weight
w3 = 0.20; % Load discomfort weight

Index_J = (w1 * Grid_Cost) + (w2 * cum_delta_soh * 10000.0) + (w3 * (P_shed * dt / 3600.0));
end
```

---

_Next Chapter: [05_Mathematical_Model.md](05_Mathematical_Model.md) — Comprehensive Governing Equations and Theoretical Derivations._

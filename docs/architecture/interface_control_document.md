# 🔌 Interface Control Document (ICD)

> **Project:** GridFlowX — Microgrid Simulation & Control  
> **Document ID:** `GFX-ICD-v3.0` · **Status:** Approved

---

## 1. Master Signal & Bus Interface Matrix

| Signal Identifier | Source Block | Target Block | Signal Class | Data Type | Units | Range / Value | Description |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `Simscape_PV_Pos` | Sub_PV | DC Bus (+) | Physical | Simscape | V / A | $0.0\text{--}21.6\text{ V}$ | Solar PV positive power rail |
| `Simscape_Bat_Pos` | Sub_BESS | DC Bus (+) | Physical | Simscape | V / A | $10.0\text{--}14.4\text{ V}$ | LiFePO4 bidirectional battery terminal |
| `Simscape_Grid_Pos`| Sub_Rectifier | DC Bus (+) | Physical | Simscape | V / A | $0.0\text{--}15.6\text{ V}$ | Rectified grid DC supply |
| `V_bus_analog` | DC Bus (+) | Sub_Sensors | Physical | Simscape | Volts (V)| $0.0\text{--}20.0\text{ V}$ | Raw continuous DC bus potential |
| `I_bat_analog` | Sub_BESS | Sub_Sensors | Physical | Simscape | Amperes | $-15.0\text{--}+15.0\text{ A}$| Raw battery charge/discharge current |
| `V_adc_voltage` | Sub_Sensors | ADC Discrete | Continuous | `double` | Volts (V)| $0.0\text{--}3.30\text{ V}$ | Attenuated voltage divider output |
| `I_adc_voltage` | Sub_Sensors | ADC Discrete | Continuous | `double` | Volts (V)| $0.0\text{--}3.30\text{ V}$ | Conditioned ACS712 voltage |
| `V_bus_discrete` | ADC Discrete | Stateflow | Discrete | `double` | Volts (V)| $0.0\text{--}20.0\text{ V}$ | 12-bit reconstructed DC bus voltage |
| `SoC_discrete` | Coulomb Count | Stateflow | Discrete | `double` | % | $0.0\text{--}100.0\%$ | Estimated battery State-of-Charge |
| `T_heatsink_degC`| Thermal Sens | Stateflow | Discrete | `double` | $^\circ\text{C}$| $20.0\text{--}100.0^\circ\text{C}$| Power stage heatsink temperature |
| `Relay_Cmd_T1` | Stateflow | Tier 1 Switch | Discrete | `boolean`| $0/1$ | $1$ (Always Enabled)| Control command for 10W critical load |
| `Relay_Cmd_T2` | Stateflow | Tier 2 Switch | Discrete | `boolean`| $0/1$ | $0 \text{ or } 1$ | Control command for 18W important load |
| `Relay_Cmd_T3` | Stateflow | Tier 3 Switch | Discrete | `boolean`| $0/1$ | $0 \text{ or } 1$ | Control command for 35W flexible load |
| `Delta_SoH_out` | Sub_Rainflow | Results Log | Discrete | `double` | fraction| $0.0\text{--}1.0$ | Cumulative battery capacity loss |
| `Cumulative_Cost`| Sub_Rainflow | Results Log | Discrete | `double` | INR (₹) | $\ge 0.0$ | Cumulative utility electricity tariff cost |

---

## 2. Microcontroller Hardware Mapping

| Physical Hardware Signal | ESP32 GPIO Pin | Arduino Mega Pin | Signal Conditioning Stage |
| :--- | :--- | :--- | :--- |
| **DC Bus Voltage** | `GPIO 34 (ADC1_CH6)` | `A0` | $30\text{ k}\Omega / 10\text{ k}\Omega$ Divider ($4.0\times$ Reconstruction) |
| **Battery Current** | `GPIO 35 (ADC1_CH7)` | `A1` | ACS712-05B ($185\text{ mV/A}$, $2.5\text{V}$ Offset) |
| **Solar Current** | `GPIO 32 (ADC1_CH4)` | `A2` | ACS712-05B ($185\text{ mV/A}$, $2.5\text{V}$ Offset) |
| **Heatsink Temp** | `GPIO 33 (ADC1_CH5)` | `A3` | LM35 Temperature Sensor ($10\text{ mV/}^\circ\text{C}$) |
| **Relay 1 (Tier 1)** | `GPIO 25` | `Pin 22` | Optocoupled Relay Module (Active LOW) |
| **Relay 2 (Tier 2)** | `GPIO 26` | `Pin 23` | Optocoupled Relay Module (Active LOW) |
| **Relay 3 (Tier 3)** | `GPIO 27` | `Pin 24` | Optocoupled Relay Module (Active LOW) |

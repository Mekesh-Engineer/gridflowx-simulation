%% PARAMS_SENSORS - Signal Conditioning, Current Transducers & ADC Quantization
%  Defines transfer functions for analog sensing circuits and microcontroller ADCs.
SENSORS = struct();

% Resistive Voltage Divider Stage (30 kOhm / 10 kOhm)
SENSORS.R1_Divider        = 30000.0;          % Upper divider resistor (30 kOhms)
SENSORS.R2_Divider        = 10000.0;          % Lower divider resistor (10 kOhms)
SENSORS.Divider_Ratio     = SENSORS.R2_Divider / (SENSORS.R1_Divider + SENSORS.R2_Divider); % 0.250
SENSORS.Divider_Gain_Inv  = 1.0 / SENSORS.Divider_Ratio; % 4.00 (Reconstruction multiplier)

% Allegro ACS712-05B Hall-Effect Current Sensor
SENSORS.ACS712_V_offset   = 2.50;             % Zero-current output voltage at 5V supply (V)
SENSORS.ACS712_Sens       = 0.185;            % Sensitivity: 185 mV/Ampere (0.185 V/A)
SENSORS.ACS712_BW         = 80000.0;          % Sensor bandwidth (80 kHz)

% Microcontroller ADC Quantization Parameters (ESP32 / STM32 / Arduino)
SENSORS.ADC_Resolution    = 12;               % ADC bit resolution (12-bit = 4096 levels)
SENSORS.ADC_V_ref         = 3.30;             % ADC Reference Voltage (V)
SENSORS.ADC_Max_Count     = (2^SENSORS.ADC_Resolution) - 1; % 4095 counts
SENSORS.ADC_LSB_Voltage   = SENSORS.ADC_V_ref / SENSORS.ADC_Max_Count; % 0.8058 mV / LSB

% Anti-Aliasing Filter
SENSORS.LPF_Cutoff_Hz     = 100.0;            % 100 Hz cutoff frequency
SENSORS.LPF_Omega_c       = 2 * pi * SENSORS.LPF_Cutoff_Hz; % ~628.3 rad/s

% Thermal Sensor (NTC Thermistor / LM35 on Power Converter Heatsink)
SENSORS.Temp_Gain_LM35    = 0.010;            % LM35 Linear scale factor: 10 mV / degC
SENSORS.Temp_Warn_Limit   = 70.0;             % Warning Heatsink Temperature (degC)
SENSORS.Temp_Trip_Limit   = 85.0;             % Emergency Thermal Cutoff Limit (degC)

assignin('base', 'SENSORS', SENSORS);
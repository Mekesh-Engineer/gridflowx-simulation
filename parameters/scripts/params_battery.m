%% PARAMS_BATTERY - LiFePO4 Electrochemical, Coulombic & Rainflow Parameters
%  System: 12.8V 10Ah (128Wh) 4S LiFePO4 Battery Energy Storage System (BESS)
%  Model: Modified Shepherd-Thevenin Equivalent Circuit with Capacity Fade Engine
BAT = struct();

% Electrical Ratings & Nominal Characteristics
BAT.V_nom          = 12.8;               % Nominal Pack Terminal Voltage (V)
BAT.Cell_Count_S   = 4;                  % 4S Configuration (3.2V nominal per cell)
BAT.Capacity_Ah    = 10.0;               % Nominal Rated Capacity (Ah)
BAT.Capacity_Coul  = BAT.Capacity_Ah * 3600; % Total capacity in Coulombs (36,000 C)
BAT.R_int          = 0.025;              % Internal Ohmic Resistance (Ohms)
BAT.V_full         = 14.4;               % Absorption Full Charge Cutoff Voltage (V)
BAT.V_cutoff       = 10.0;               % Undervoltage Safety Disconnect Limit (V)
BAT.Initial_SoC    = 85.0;               % Initial Simulation State-of-Charge (%)
BAT.Max_Continuous_Current = 10.0;       % Maximum Continuous Discharge Current (1C = 10A)

% Coulombic Charging & Discharging Efficiencies
BAT.eta_charge     = 0.96;               % Coulombic efficiency during charging (I < 0)
BAT.eta_discharge  = 0.99;               % Coulombic efficiency during discharging (I > 0)

% Electro-Thermal & Rainflow Cycle Aging Constants
BAT.N_life_ref     = 3000;               % Reference cycle life to 80% SoH at 100% DoD, 25 degC
BAT.DoD_ref        = 1.0;                % Reference Depth-of-Discharge (1.0 = 100%)
BAT.k_d            = 1.65;               % Empirical DoD stress power exponent
BAT.T_ref_K        = 298.15;             % Reference Temperature (25 degC in Kelvin)
BAT.E_a            = 31700;              % Activation energy for SEI layer growth (J/mol)
BAT.R_gas          = 8.314;              % Universal Gas Constant (J/(mol*K))
BAT.k_soc          = 0.92;               % Average SoC stress exponential factor
BAT.Initial_SoH    = 100.0;              % Initial State of Health (%)

assignin('base', 'BAT', BAT);
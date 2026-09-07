%% PARAMS_LOADS_TARIFFS - 3-Tier Load Profiles & Time-of-Day (TOD) Tariffs
%  Defines prioritized microgrid demand wattages and economic cost parameters.
LOADS = struct();

% 3-Tier Load Demand Wattages (12V DC Bus)
LOADS.P_Tier1_Critical    = 10.0;     % Tier 1: Security cameras, IoT MCU, LED router (Watts)
LOADS.P_Tier2_Important   = 18.0;     % Tier 2: Refrigeration, ventilation fans (Watts)
LOADS.P_Tier3_Flexible    = 35.0;     % Tier 3: Water heater element, auxiliary loads (Watts)
LOADS.P_Total_Nominal     = LOADS.P_Tier1_Critical + LOADS.P_Tier2_Important + LOADS.P_Tier3_Flexible; % 63.0 W

% Equivalent Resistive Impedances at Nominal 12V DC
LOADS.R_Tier1             = (12.0^2) / LOADS.P_Tier1_Critical;    % 14.4 Ohms
LOADS.R_Tier2             = (12.0^2) / LOADS.P_Tier2_Important;   % 8.0 Ohms
LOADS.R_Tier3             = (12.0^2) / LOADS.P_Tier3_Flexible;    % 4.11 Ohms

% Time-of-Day (TOD) Utility Electricity Tariffs (INR per kWh)
TARIFF = struct();
TARIFF.Off_Peak_Rate      = 4.50;     % Off-Peak Tariff (22:00 - 06:00): Rs. 4.50 / kWh
TARIFF.Standard_Rate      = 6.50;     % Standard Daytime Tariff (06:00 - 18:00): Rs. 6.50 / kWh
TARIFF.Peak_Rate          = 9.80;     % Peak Evening Tariff (18:00 - 22:00): Rs. 9.80 / kWh

% Multi-Objective Optimization Penalty Weights
OBJ_WEIGHTS = struct();
OBJ_WEIGHTS.w_cost        = 0.45;     % Weight for cumulative electricity cost
OBJ_WEIGHTS.w_soh         = 0.35;     % Weight for battery capacity degradation
OBJ_WEIGHTS.w_shed        = 0.20;     % Weight for unserved load energy penalty
OBJ_WEIGHTS.psi_safety    = 10000.0;  % Penalty multiplier for safety threshold violations

assignin('base', 'LOADS', LOADS);
assignin('base', 'TARIFF', TARIFF);
assignin('base', 'OBJ_WEIGHTS', OBJ_WEIGHTS);
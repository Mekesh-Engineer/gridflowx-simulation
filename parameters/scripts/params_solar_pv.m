%% =========================================================================
%  PARAMS_SOLAR_PV - Subsystem 1 Initialization & Diurnal Profile Engine
%  File: parameters/scripts/params_solar_pv.m
% =========================================================================
clearvars PV Irradiance_Profile_Data;

% 1. Photovoltaic Array Nameplate & Diode Specifications (20W Peak, 36S)
PV = struct();
PV.P_mp        = 20.0;             % Maximum Power Point Rating (Watts)
PV.V_mp        = 17.2;             % Voltage at MPP (Volts)
PV.I_mp        = 1.16;             % Current at MPP (Amperes)
PV.V_oc        = 21.6;             % Open-Circuit Voltage (Volts)
PV.I_sc        = 1.28;             % Short-Circuit Current (Amperes)

PV.N_cells_s   = 36;               % Series-connected cells per string
PV.N_strings_p = 1;                % Parallel strings
PV.V_oc_cell   = PV.V_oc / PV.N_cells_s; % 0.60 V/cell
PV.R_s_module  = 0.28;             % Total module series resistance (Ohms)
PV.R_s_cell    = PV.R_s_module / PV.N_cells_s; % ~0.00778 Ohms/cell

PV.T_ref_C     = 25.0;             % STC reference temperature (degC)
PV.G_ref       = 1000.0;           % STC reference irradiance (W/m^2)
PV.Diode_n     = 1.30;             % Diode ideality quality factor
PV.a           = 1.7536;           % Calibrated diode thermal parameter (V)
PV.Rs          = 0.2147;           % Calibrated module series resistance (Ohms)
PV.I0          = 5.7265e-06;       % Calibrated saturation current (A)

% 2. 24-Hour Diurnal Solar Irradiance Profile Generation (Mapped to 84.6 s)
T_stop = 84.6;                     % Base simulation stop time (s)
if exist('SIM_CFG', 'var') && isfield(SIM_CFG, 'StopTime')
    T_stop = SIM_CFG.StopTime;
end

t_sim   = linspace(0, T_stop, 1441)'; % High resolution time vector
G_peak  = 1000.0;                  % Solar noon peak (W/m^2)
t_noon  = T_stop * (12.0 / 24.0);  % 12:00:00 PM (42.3 s)
t_dawn  = T_stop * (6.0 / 24.0);   % 06:00:00 AM (21.15 s)
t_dusk  = T_stop * (18.0 / 24.0);  % 06:00:00 PM (63.45 s)
sigma   = T_stop * (3.0 / 24.0);   % Daylight spread standard deviation (10.575 s)

irr_curve = G_peak * exp(-((t_sim - t_noon).^2) / (2 * sigma^2));
irr_curve(t_sim < t_dawn | t_sim > t_dusk) = 0.0; % Zero flux before 6 AM / after 6 PM

% Format required by Simulink 'From Workspace' block: [Time, Data]
Irradiance_Profile_Data = [t_sim, max(0.0, irr_curve)];

% 3. Assign Variables to Base Workspace
assignin('base', 'PV', PV);
assignin('base', 'Irradiance_Profile_Data', Irradiance_Profile_Data);

fprintf('Subsystem 1 Workspace Configured: 20W Array (Voc=%.1fV, Isc=%.2fA, Ns=%d, Tstop=%.1fs)\n', ...
    PV.V_oc, PV.I_sc, PV.N_cells_s, T_stop);
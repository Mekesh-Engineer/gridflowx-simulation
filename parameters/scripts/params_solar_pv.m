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

% 2. 24-Hour Diurnal Solar Irradiance Profile Generation
t_sim   = (0:1.0:86400)';          % 24 hours at 1-second resolution
G_peak  = 1000.0;                  % Solar noon peak (W/m^2)
t_noon  = 43200.0;                 % 12:00:00 PM (seconds)
sigma   = 10800.0;                 % Daylight spread standard deviation (3 hours)

irr_curve = G_peak * exp(-((t_sim - t_noon).^2) / (2 * sigma^2));
irr_curve(t_sim < 21600 | t_sim > 64800) = 0.0; % Zero flux before 6 AM / after 6 PM

% Format required by Simulink 'From Workspace' block: [Time, Data]
Irradiance_Profile_Data = [t_sim, max(0.0, irr_curve)];

% 3. Assign Variables to Base Workspace
assignin('base', 'PV', PV);
assignin('base', 'Irradiance_Profile_Data', Irradiance_Profile_Data);

fprintf('Subsystem 1 Workspace Configured: 20W Array (Voc=%.1fV, Isc=%.2fA, Ns=%d)\n', ...
    PV.V_oc, PV.I_sc, PV.N_cells_s);
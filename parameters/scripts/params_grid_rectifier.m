%% PARAMS_GRID_RECTIFIER - AC Utility Grid & Step-Down Rectification Stage
%  System: 230V RMS 50Hz AC Single Phase -> 12V DC Unregulated Stage
GRID = struct();

% AC Mains Utility Input
GRID.V_ac_rms      = 230.0;            % Nominal AC Mains Voltage (V RMS)
GRID.Frequency     = 50.0;             % Grid Frequency (Hz)
GRID.Phase         = 0.0;              % Initial Phase Angle (rad)

% Step-Down Transformer Subsystem
GRID.Turns_Ratio   = 230.0 / 12.0;     % Primary to Secondary Turns Ratio (19.167:1)
GRID.V_sec_rms     = 12.0;             % Secondary Nominal Voltage (V RMS)
GRID.R_transformer = 0.15;             % Secondary winding resistance (Ohms)
GRID.L_leakage     = 0.0005;           % Secondary leakage inductance (H)

% Full-Wave Bridge Rectifier & Filter Capacitance
GRID.Diode_Vf      = 0.70;             % Silicon Diode Forward Conduction Voltage Drop (V)
GRID.Diode_Ron     = 0.02;             % Diode Dynamic On-Resistance (Ohms)
GRID.C_filter      = 470e-6;           % Bulk Electrolytic Filter Capacitance (470 uF)
GRID.ESR_filter    = 0.045;            % Equivalent Series Resistance of Capacitor (Ohms)
GRID.V_dc_peak     = (sqrt(2) * GRID.V_sec_rms) - (2 * GRID.Diode_Vf); % Peak Unregulated DC (15.57 V)

assignin('base', 'GRID', GRID);
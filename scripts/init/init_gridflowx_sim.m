%% =========================================================================
%  GRIDFLOWX MASTER SIMULATION INITIALIZATION SCRIPT
%  File: scripts/init/init_gridflowx_sim.m
%  Target Environment: MATLAB R2022b / R2023b / R2024b
%  Description: Populates all struct parameters into the MATLAB base workspace
%               for Simulink and Simscape Electrical execution.
% =========================================================================

fprintf('Loading GridFlowX Simulation Parameters into Base Workspace...\n');

%% 1. Load Domain-Specific Parameter Structs
params_solar_pv;
params_battery;
params_grid_rectifier;
params_loads_tariffs;
params_sensors;

%% 2. Global Simulation & Numerical Solver Configuration
SIM_CFG = struct();
SIM_CFG.StopTime       = 84.6;             % 24-Hour Simulation Duration (Mapped to 84.6 Seconds)
SIM_CFG.TimeScale      = 86400.0 / SIM_CFG.StopTime; % Time Compression Scaling Factor (1021.2766)
SIM_CFG.Solver         = 'ode23t';          % Moderately Stiff Trapezoidal Solver
SIM_CFG.MaxStep        = 0.05;              % Maximum Integrator Step Size (50 ms for smooth waveforms)
SIM_CFG.MinStep        = 1e-6;              % Minimum Step Size for Switch Zero-Crossings
SIM_CFG.RelTol         = 1e-4;              % Relative Error Tolerance
SIM_CFG.AbsTol         = 1e-6;              % Absolute Error Tolerance
SIM_CFG.SampleTime_Ctrl = 0.001;            % Discrete Controller Sample Time (1 ms)

%% 3. Load 24-Hour Input Time-Series Data Vectors Mapped to SIM_CFG.StopTime
dataDir = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'inputs');
irradianceFile = fullfile(dataDir, 'solar_irradiance_24h.csv');
tempFile       = fullfile(dataDir, 'ambient_temperature_24h.csv');

t_sim = linspace(0, SIM_CFG.StopTime, 1441)'; % High resolution time base (0 to 84.6 s)

if exist(irradianceFile, 'file')
    raw_irr = readmatrix(irradianceFile);
    % Map original 24h seconds (0-86400) to simulation seconds (0-StopTime)
    raw_t_mapped = raw_irr(:, 1) * (SIM_CFG.StopTime / 86400.0);
    raw_irr_val  = raw_irr(:, 2);
    irr_interp   = interp1(raw_t_mapped, raw_irr_val, t_sim, 'pchip');
    Irradiance_Profile_Data = [t_sim, max(0.0, irr_interp)];
else
    % Analytic diurnal profile (sunrise at 6h, peak at 12h, sunset at 18h)
    t_hr = 24.0 * (t_sim / SIM_CFG.StopTime);
    irr_synth = max(0, 1000 * sin(pi * (t_hr - 6.0) / 12.0));
    irr_synth(t_hr < 6.0 | t_hr > 18.0) = 0.0;
    Irradiance_Profile_Data = [t_sim, irr_synth];
end

if exist(tempFile, 'file')
    raw_temp = readmatrix(tempFile);
    raw_t_mapped = raw_temp(:, 1) * (SIM_CFG.StopTime / 86400.0);
    raw_temp_val = raw_temp(:, 2);
    temp_interp  = interp1(raw_t_mapped, raw_temp_val, t_sim, 'pchip');
    Temp_Ambient_Data = [t_sim, temp_interp];
else
    t_hr = 24.0 * (t_sim / SIM_CFG.StopTime);
    temp_synth = 25.0 + 10.0 * sin(pi * (t_hr - 8.0) / 12.0);
    Temp_Ambient_Data = [t_sim, temp_synth];
end

%% 4. Assign Structs Explicitly into Base Workspace
assignin('base', 'PV', PV);
assignin('base', 'BAT', BAT);
assignin('base', 'GRID', GRID);
assignin('base', 'LOADS', LOADS);
assignin('base', 'TARIFF', TARIFF);
assignin('base', 'OBJ_WEIGHTS', OBJ_WEIGHTS);
assignin('base', 'SENSORS', SENSORS);
assignin('base', 'SIM_CFG', SIM_CFG);
assignin('base', 'Irradiance_Profile_Data', Irradiance_Profile_Data);
assignin('base', 'Temp_Ambient_Data', Temp_Ambient_Data);

fprintf('  [✓] PV, BAT, GRID, LOADS, TARIFF, SENSORS, SIM_CFG successfully loaded.\n');

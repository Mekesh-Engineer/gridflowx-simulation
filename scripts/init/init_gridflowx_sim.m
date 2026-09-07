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
SIM_CFG.StopTime       = 86400;             % 24-Hour Simulation Duration (Seconds)
SIM_CFG.Solver         = 'ode23t';          % Moderately Stiff Trapezoidal Solver
SIM_CFG.MaxStep        = 1.0;               % Maximum Integrator Step Size (Seconds)
SIM_CFG.MinStep        = 1e-6;              % Minimum Step Size for Switch Zero-Crossings
SIM_CFG.RelTol         = 1e-4;              % Relative Error Tolerance
SIM_CFG.AbsTol         = 1e-6;              % Absolute Error Tolerance
SIM_CFG.SampleTime_Ctrl = 0.001;            % Discrete Controller Sample Time (1 ms)

%% 3. Load 24-Hour Input Time-Series Data Vectors
dataDir = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'inputs');
irradianceFile = fullfile(dataDir, 'solar_irradiance_24h.csv');
tempFile       = fullfile(dataDir, 'ambient_temperature_24h.csv');

if exist(irradianceFile, 'file')
    raw_irr = readmatrix(irradianceFile);
    Irradiance_Profile_Data = raw_irr; % [Time (s), Irradiance (W/m^2)]
else
    % Fallback synthetic profile
    t_synth = (0:60:86400)';
    irr_synth = max(0, 1000 * sin(pi * (t_synth - 21600) / 43200));
    irr_synth(t_synth < 21600 | t_synth > 64800) = 0;
    Irradiance_Profile_Data = [t_synth, irr_synth];
end

if exist(tempFile, 'file')
    raw_temp = readmatrix(tempFile);
    Temp_Ambient_Data = raw_temp; % [Time (s), Temperature (degC)]
else
    t_synth = (0:60:86400)';
    temp_synth = 25.0 + 10.0 * sin(pi * (t_synth - 28800) / 43200);
    Temp_Ambient_Data = [t_synth, temp_synth];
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

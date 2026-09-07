%% =========================================================================
%  SCENARIO 1: 24-HOUR CLEAR-SKY HIGH SOLAR IRRADIANCE RUN
%  File: scripts/scenarios/run_scenario_sunny_day.m
%  Description: Tests standard diurnal microgrid operation under ideal
%               photovoltaic generation (peak 1000 W/m^2).
% =========================================================================
clearvars -except projectRoot;
init_gridflowx_sim;

fprintf('=================================================================\n');
fprintf('  Executing Scenario 1: 24h Sunny Day Clear-Sky Simulation        \n');
fprintf('=================================================================\n');

% 1. Load Baseline Solar Data
dataDir = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'inputs');
irr_data = readmatrix(fullfile(dataDir, 'solar_irradiance_24h.csv'));
assignin('base', 'Irradiance_Profile_Data', irr_data);

% 2. Run Model if Simulink is Available
modelName = 'gridflowx_microgrid';
if exist(modelName, 'file') == 4 % 4 = Simulink Model
    load_system(modelName);
    fprintf('Running %s for StopTime = %d s...\n', modelName, SIM_CFG.StopTime);
    tic;
    simOut = sim(modelName, 'StopTime', num2str(SIM_CFG.StopTime));
    elapsed = toc;
    fprintf('Simulation completed in %.2f seconds.\n', elapsed);

    % Post-processing
    if exist('calculate_kpis', 'file')
        kpis = calculate_kpis(simOut);
    end
    if exist('plot_gridflowx_results', 'file')
        plot_gridflowx_results;
    end
else
    fprintf('Note: Simulink model "%s.slx" is being developed or not found.\n', modelName);
    fprintf('Parameters and input profiles have been loaded into the workspace.\n');
end
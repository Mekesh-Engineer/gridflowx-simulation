%% =========================================================================
%  SCENARIO 2: 24-HOUR CLOUDY MONSOON & SHEDDING HYSTERESIS TEST
%  File: scripts/scenarios/run_scenario_cloudy_monsoon.m
%  Description: Tests Stateflow 3-tier shedding thresholds and 10% SoC
%               hysteresis under rapid solar irradiance drops.
% =========================================================================

clearvars -except projectRoot;
init_gridflowx_sim;

fprintf('=================================================================\n');
fprintf('  Executing Scenario 2: 24h Cloudy Monsoon & Hysteresis Test     \n');
fprintf('=================================================================\n');

% 1. Synthesize Cloudy Intermittent Irradiance Profile
dataDir = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'inputs');
base_irr = readmatrix(fullfile(dataDir, 'solar_irradiance_24h.csv'));

cloudy_irr = base_irr;
% Simulate heavy cloud passing between 12:00 (43200s) and 16:00 (57600s)
cloud_mask = (cloudy_irr(:, 1) >= 43200) & (cloudy_irr(:, 1) <= 57600);
cloudy_irr(cloud_mask, 2) = cloudy_irr(cloud_mask, 2) * 0.20; % 80% solar drop

assignin('base', 'Irradiance_Profile_Data', cloudy_irr);

% 2. Run Model if Simulink is Available
modelName = 'gridflowx_microgrid';
if exist(modelName, 'file') == 4
    load_system(modelName);
    fprintf('Running %s for StopTime = %d s...\n', modelName, SIM_CFG.StopTime);
    tic;
    simOut = sim(modelName, 'StopTime', num2str(SIM_CFG.StopTime));
    elapsed = toc;
    fprintf('Simulation completed in %.2f seconds.\n', elapsed);
    
    if exist('calculate_kpis', 'file')
        kpis = calculate_kpis(simOut);
    end
    if exist('plot_gridflowx_results', 'file')
        plot_gridflowx_results;
    end
else
    fprintf('Note: Simulink model "%s.slx" is being developed or not found.\n', modelName);
    fprintf('Cloudy profile assigned to workspace.\n');
end

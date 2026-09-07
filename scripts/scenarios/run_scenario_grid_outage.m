%% =========================================================================
%  SCENARIO 3: 4-HOUR AC GRID OUTAGE (ISLANDED CONTINGENCY TEST)
%  File: scripts/scenarios/run_scenario_grid_outage.m
%  Description: Tests microgrid islanding behavior during peak tariff hours
%               (18:00 to 22:00) when AC mains supply is interrupted.
% =========================================================================

clearvars -except projectRoot;
init_gridflowx_sim;

fprintf('=================================================================\n');
fprintf('  Executing Scenario 3: 4-Hour Peak-Hour Grid Blackout Test       \n');
fprintf('=================================================================\n');

% Force Grid Available Flag to 0 between 18:00 (64800s) and 22:00 (79200s)
t_vec = (0:1:86400)';
grid_avail = ones(size(t_vec));
grid_avail(t_vec >= 64800 & t_vec <= 79200) = 0; % Outage window

assignin('base', 'Grid_Availability_Profile', [t_vec, grid_avail]);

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
    fprintf('Grid availability profile assigned to workspace.\n');
end

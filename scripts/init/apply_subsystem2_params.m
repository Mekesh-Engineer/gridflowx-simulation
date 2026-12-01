%% Programmatic Block Parameter Updater for Subsystem 2
mdl = 'gridflowx_microgrid';
sub = [mdl, '/sub_bess_battery   '];
if ~bdIsLoaded(mdl), load_system(mdl); end

set_param([sub, '/LiFePO4_Battery'], ...
    'Vnom', '12.8', ...
    'AH',   '10.0', ...
    'R1',   '0.025', ...
    'V1',   '11.5', ...
    'AH1',  '5.0');

t_stop = 84.6;
if exist('SIM_CFG', 'var') && isfield(SIM_CFG, 'StopTime')
    t_stop = SIM_CFG.StopTime;
end
alpha = 86400.0 / t_stop; % Time compression factor (1021.2766 for 84.6s)

set_param([sub, '/Capacity_Gain'], 'Gain', sprintf('-(100 * %f) / (10 * 3600)', alpha));
set_param([sub, '/SoC_Initial'],   'Value', '85.0');
set_param([sub, '/Sat_SoC'],       'UpperLimit', '100', 'LowerLimit', '0');
set_param([sub, '/PS_Sim_I_bat'],  'Unit', 'A');

fprintf('Subsystem 2 (BESS) successfully updated to 12.8V / 10Ah / 25mOhm.\n');
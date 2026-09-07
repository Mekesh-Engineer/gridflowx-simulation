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

set_param([sub, '/Capacity_Gain'], 'Gain', '-100 / (10 * 3600)');
set_param([sub, '/SoC_Initial'],   'Value', '85.0');
set_param([sub, '/Sat_SoC'],       'UpperLimit', '100', 'LowerLimit', '0');
set_param([sub, '/PS_Sim_I_bat'],  'Unit', 'A');

fprintf('Subsystem 2 (BESS) successfully updated to 12.8V / 10Ah / 25mOhm.\n');
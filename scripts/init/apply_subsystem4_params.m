%% Programmatic Block Parameter Updater for Subsystem 4
mdl = 'gridflowx_microgrid';
sub = [mdl, '/sub_dc_bus_loads'];
if ~bdIsLoaded(mdl), load_system(mdl); end

% 1. Set Active Demand Gains
set_param([sub, '/Gain_10W_Act'], 'Gain', '10.0');
set_param([sub, '/Gain_18W_Act'], 'Gain', '18.0');
set_param([sub, '/Gain_35W_Act'], 'Gain', '35.0');

% 2. Set Inversion Logic in Fcn Blocks
set_param([sub, '/Subtract_T1'], 'Expr', '1 - u');
set_param([sub, '/Subtract_T2'], 'Expr', '1 - u');
set_param([sub, '/Subtract_T3'], 'Expr', '1 - u');

% 3. Set Resistor Load Values
set_param([sub, '/Resistor_T1_14R4'], 'R', '14.4');
set_param([sub, '/Resistor_T2_8R0'],  'R', '8.0');
set_param([sub, '/Resistor_T3_4R11'], 'R', '4.11');

fprintf('Subsystem 4 parameters successfully updated (Gains = [10, 18, 35], Expr = "1 - u").\n');
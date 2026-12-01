mdl = 'gridflowx_microgrid';
if ~bdIsLoaded(mdl), load_system(mdl); end

set_param(mdl, 'SignalLogging', 'on');
set_param(mdl, 'SignalLoggingName', 'logsout');

enable_log = @(ph, portIdx, name) set_param(ph.Outport(portIdx), ...
    'DataLogging', 'on', ...
    'DataLoggingNameMode', 'Custom', ...
    'DataLoggingName', name);

% 1. PV Subsystem
ph_pv = get_param([mdl, '/ sub_pv_generation  '], 'PortHandles');
enable_log(ph_pv, 1, 'P_solar');

% 2. Battery Subsystem
ph_bat = get_param([mdl, '/sub_bess_battery   '], 'PortHandles');
enable_log(ph_bat, 1, 'SoC');
enable_log(ph_bat, 2, 'I_bat');

% 3. Grid Subsystem
ph_grid = get_param([mdl, '/sub_ac_grid_rectifier   '], 'PortHandles');
enable_log(ph_grid, 1, 'P_grid');

% 4. Loads Subsystem
ph_loads = get_param([mdl, '/sub_dc_bus_loads'], 'PortHandles');
enable_log(ph_loads, 1, 'P_load_total');
enable_log(ph_loads, 2, 'P_shed');

% 5. Rainflow / Cost Subsystem
ph_rain = get_param([mdl, '/sub_rainflow_evaluator'], 'PortHandles');
enable_log(ph_rain, 1, 'Delta_SoH');
enable_log(ph_rain, 2, 'SoH');
enable_log(ph_rain, 3, 'Grid_Cost');
enable_log(ph_rain, 4, 'Index_J');

% 6. Stateflow Subsystem
ph_ctrl = get_param([mdl, '/sub_stateflow_ctrl '], 'PortHandles');
enable_log(ph_ctrl, 1, 'Relay_T1');
enable_log(ph_ctrl, 2, 'Relay_T2');
enable_log(ph_ctrl, 3, 'Relay_T3');
enable_log(ph_ctrl, 7, 'State_Mode');

% 7. Sensor Conditioning Subsystem
ph_sens = get_param([mdl, '/sub_sensor_conditioning'], 'PortHandles');
enable_log(ph_sens, 1, 'V_bus_meas');
enable_log(ph_sens, 2, 'I_solar_meas');
enable_log(ph_sens, 3, 'I_bat_meas');

fprintf('Successfully configured signal logging on all subsystems.\n');

% Save model
save_system(mdl);
fprintf('Model %s saved with active signal logging.\n', mdl);

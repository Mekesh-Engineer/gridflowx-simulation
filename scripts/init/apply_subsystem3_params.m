%% Programmatic Block Parameter Updater for Subsystem 3
mdl = 'gridflowx_microgrid';
sub = [mdl, '/sub_ac_grid_rectifier   '];
if ~bdIsLoaded(mdl), load_system(mdl); end

set_param([sub, '/AC_Mains_230V'], 'amp', '16.97', 'frequency', '50.0');
set_param([sub, '/Filter_Cap_470uF'], 'c', '470e-6', 'r', '0.045');
set_param([sub, '/Power_Calc_Gain'], 'Gain', '12.0');

diodes = {'D1', 'D2', 'D3', 'D4'};
for i = 1:length(diodes)
    set_param([sub, '/', diodes{i}], 'Vf', '0.70', 'Ron', '0.02');
end

fprintf('Subsystem 3 (AC Rectifier) successfully updated to 12V RMS / 470uF / Ron=0.02.\n');
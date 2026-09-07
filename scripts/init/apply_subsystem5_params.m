%% Programmatic Block Parameter Updater for Subsystem 5
mdl = 'gridflowx_microgrid';
sub = [mdl, '/sub_sensor_conditioning'];
if ~bdIsLoaded(mdl), load_system(mdl); end

% 1. Set Proper Reconstruction Gains
set_param([sub, '/Recon_Vbus_4X1'], 'Gain', '1 / 0.185');
set_param([sub, '/Recon_Sens_Ba'],  'Gain', '1 / 0.185');

% 2. Set Subtraction Signs (+-) for Offset Removal
set_param([sub, '/Sub_Recon_Solar'], 'Inputs', '+-');
set_param([sub, '/Sub_Recon_Bat'],   'Inputs', '+-');

% 3. Set Offsets
set_param([sub, '/Const_Offset_Solar'], 'Value', '2.50');
set_param([sub, '/Const_Recon_Solar'],  'Value', '2.50');
set_param([sub, '/Const_Offset_Bat'],   'Value', '2.50');
set_param([sub, '/Const_Recon_Bat'],    'Value', '2.50');

% 4. Set 12-bit ADC Quantization Step Size (3.30V / 4095)
q_step = num2str(3.30 / 4095, '%.8f');
set_param([sub, '/ADC_Quant_Vbus'],   'QuantizationInterval', q_step);
set_param([sub, '/ADC_Quant_Isolar'], 'QuantizationInterval', q_step);
set_param([sub, '/ADC_Quant_Ibat'],   'QuantizationInterval', q_step);

fprintf('Subsystem 5 parameters successfully updated.\n');
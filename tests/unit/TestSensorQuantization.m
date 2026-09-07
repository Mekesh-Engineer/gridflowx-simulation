classdef TestSensorQuantization < matlab.unittest.TestCase
    % TESTSENSQUANTIZATION - Validates 12-bit ADC quantization & divider gain

    methods (Test)
        function testADCResolution(testCase)
            % Test 12-bit ADC quantization with 3.3V reference
            % LSB step: 3.3 / 4095 = ~0.8058 mV
            V_in = 1.650; % Midpoint voltage
            [V_quant, code] = adc_quantize(V_in, 12, 3.30);

            testCase.verifyEqual(code, 2047, 'Midpoint ADC code should be 2047.');
            testCase.verifyEqual(V_quant, (2047/4095)*3.30, 'AbsTol', 1e-4, ...
                'ADC quantized voltage conversion error.');
        end

        function testVoltageDividerReconstruction(testCase)
            % 12.0V bus through 30k/10k divider -> 3.0V ADC input -> reconstructed * 4.0 = 12.0V
            V_bus_actual = 12.0;
            R1 = 30000; R2 = 10000;
            ratio = R2 / (R1 + R2); % 0.25
            V_adc_analog = V_bus_actual * ratio; % 3.0V

            [V_adc_quant, ~] = adc_quantize(V_adc_analog, 12, 3.30);
            V_bus_reconstructed = V_adc_quant * (1 / ratio);

            testCase.verifyEqual(V_bus_reconstructed, V_bus_actual, 'AbsTol', 0.01, ...
                'Reconstructed DC bus voltage deviates beyond quantization limit.');
        end
    end
end
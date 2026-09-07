classdef TestRainflowDegradation < matlab.unittest.TestCase
    % TESTRAINFLOWDEGRADATION - Validates battery capacity degradation equations

    methods (Test)
        function testReferenceCycleLoss(testCase)
            % At 100% DoD, 25 degC (298.15K), 50% avg SoC, loss should be exactly 1 / 3000
            DoD = 1.0;
            T_cell_K = 298.15;
            SoC_avg = 0.50;

            [delta_SoH, S_DoD, S_T, S_SoC] = rainflow_degradation(DoD, T_cell_K, SoC_avg);

            testCase.verifyEqual(S_DoD, 1.0, 'AbsTol', 1e-4, 'S_DoD at 100% DoD must be 1.0.');
            testCase.verifyEqual(S_T, 1.0, 'AbsTol', 1e-4, 'S_T at 25C must be 1.0.');
            testCase.verifyEqual(S_SoC, 1.0, 'AbsTol', 1e-4, 'S_SoC at 50% SoC must be 1.0.');
            testCase.verifyEqual(delta_SoH, 1/3000, 'AbsTol', 1e-6, ...
                'Delta SoH at reference condition must match 1/N_life_ref.');
        end

        function testThermalAcceleration(testCase)
            % Higher temperature (45 degC = 318.15 K) must accelerate fade (S_T > 1.0)
            [~, ~, S_T_hot, ~] = rainflow_degradation(1.0, 318.15, 0.50);
            testCase.verifyGreaterThan(S_T_hot, 1.0, ...
                'High temperature failed to accelerate capacity degradation.');
        end
    end
end
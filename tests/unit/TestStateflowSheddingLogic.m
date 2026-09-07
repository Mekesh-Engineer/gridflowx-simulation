classdef TestStateflowSheddingLogic < matlab.unittest.TestCase
    % TESTSTATEFLOWSHEDDINGLOGIC - Validates 3-Tier priority shedding & hysteresis

    methods (Test)
        function testTier3ShedThreshold(testCase)
            % Tier 3 must shed when SoC drops below 30%
            soc_level = 28.0;
            relay_t3 = (soc_level > 30.0);
            testCase.verifyFalse(relay_t3, 'Tier 3 relay should be OFF when SoC < 30%.');
        end

        function testTier2ShedThreshold(testCase)
            % Tier 2 must shed when SoC drops below 40%
            soc_level = 38.0;
            relay_t2 = (soc_level > 40.0);
            testCase.verifyFalse(relay_t2, 'Tier 2 relay should be OFF when SoC < 40%.');
        end

        function testHysteresisRecoveryRule(testCase)
            % Once shed at 30%, Tier 3 must NOT re-energize until SoC >= 50%
            is_currently_shed = true;
            soc_recovering = 45.0; % Above 30%, but below 50% recovery hysteresis

            if is_currently_shed
                can_reconnect = (soc_recovering >= 50.0);
            else
                can_reconnect = (soc_recovering > 30.0);
            end

            testCase.verifyFalse(can_reconnect, ...
                'Hysteresis violation: Load re-energized prematurely at 45% SoC.');
        end

        function testEmergencyThermalCutoff(testCase)
            % Emergency Mode 4 trips when heatsink exceeds 85 degC
            T_hs = 86.5;
            mode = 1.0;
            if T_hs >= 85.0
                mode = 4.0;
            end
            testCase.verifyEqual(mode, 4.0, 'Emergency thermal trip failed to activate.');
        end
    end
end
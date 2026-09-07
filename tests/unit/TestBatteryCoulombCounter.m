classdef TestBatteryCoulombCounter < matlab.unittest.TestCase
    % TESTBATTERYCOULOMBCOUNTER - Automated unit verification for SoC tracking.
    
    methods (Test)
        function testDischargeCalculation(testCase)
            % Test 10A discharge for 1800 seconds on a 10Ah pack
            % Expected charge removed: 10A * 1800s * 0.99 = 17,820 Coulombs
            % Pack capacity: 10Ah * 3600 = 36,000 Coulombs
            % Expected SoC drop: (17,820 / 36,000) * 100 = 49.50%
            % Final SoC from 100%: 50.50%
            
            SoC_0 = 100.0;
            I_dis = 10.0;
            dt = 1800;
            Cap_Ah = 10.0;
            eta_dis = 0.99;
            
            actual_SoC = coulomb_counter(SoC_0, I_dis, dt, Cap_Ah, eta_dis);
            expected_SoC = 100.0 - (17820 / 36000) * 100;
            
            testCase.verifyEqual(actual_SoC, expected_SoC, 'AbsTol', 1e-3, ...
                'Coulomb counter discharge calculation mismatch.');
        end
        
        function testChargingEfficiency(testCase)
            % Test 5A charging for 3600 seconds on a 10Ah pack with eta = 0.96
            % delta_Q = -5 * 3600 * 0.96 = -17,280 C
            % delta_SoC = (-17,280 / 36,000) * 100 = -48.0%
            % Final SoC from 50%: 50 - (-48) = 98.0%
            
            SoC_0 = 50.0;
            I_chg = -5.0;
            dt = 3600;
            Cap_Ah = 10.0;
            eta_chg = 0.96;
            
            actual_SoC = coulomb_counter(SoC_0, I_chg, dt, Cap_Ah, eta_chg);
            expected_SoC = 98.0;
            
            testCase.verifyEqual(actual_SoC, expected_SoC, 'AbsTol', 1e-3, ...
                'Coulomb counter charge efficiency factor improperly computed.');
        end
        
        function testSaturationClamping(testCase)
            % Test that SoC never exceeds 100% or drops below 0%
            SoC_over = coulomb_counter(95.0, -50.0, 3600, 10.0, 1.0);
            testCase.verifyEqual(SoC_over, 100.0, 'SoC upper bound clamp failed.');
            
            SoC_under = coulomb_counter(5.0, 50.0, 3600, 10.0, 1.0);
            testCase.verifyEqual(SoC_under, 0.0, 'SoC lower bound clamp failed.');
        end
    end
end

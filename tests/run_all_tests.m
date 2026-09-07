%% =========================================================================
%  RUN_ALL_TESTS - Automated MATLAB Unit Test Runner for GridFlowX
%  File: tests/run_all_tests.m
%  Description: Executes all unit tests in tests/unit/ and outputs a
%               formatted execution report with pass/fail metrics.
% =========================================================================

clc;
fprintf('=================================================================\n');
fprintf('  🧪 Running GridFlowX Automated Test Suite (R2024b)             \n');
fprintf('=================================================================\n\n');

% Ensure paths are loaded
startup;

% Import MATLAB Unit Test packages
import matlab.unittest.TestSuite;
import matlab.unittest.TestRunner;
import matlab.unittest.plugins.DiagnosticsValidationPlugin;

testFolder = fullfile(fileparts(mfilename('fullpath')), 'unit');

try
    suite = TestSuite.fromFolder(testFolder);
    runner = TestRunner.withTextOutput;
    
    fprintf('Discovered %d test cases in %s\n\n', length(suite), testFolder);
    results = runner.run(suite);
    
    % Summary Statistics
    numPassed = sum([results.Passed]);
    numFailed = sum([results.Failed]);
    numIncomplete = sum([results.Incomplete]);
    totalDuration = sum([results.Duration]);
    
    fprintf('\n=================================================================\n');
    fprintf('  TEST EXECUTION SUMMARY:\n');
    fprintf('  Passed:     %d\n', numPassed);
    fprintf('  Failed:     %d\n', numFailed);
    fprintf('  Incomplete: %d\n', numIncomplete);
    fprintf('  Duration:   %.4f seconds\n', totalDuration);
    fprintf('=================================================================\n');
    
    if numFailed == 0 && numIncomplete == 0
        fprintf('  🎉 ALL %d UNIT TESTS PASSED SUCCESSFULLY!\n\n', numPassed);
    else
        warning('GridFlowX:TestFailure', '%d test(s) failed or were incomplete.', numFailed);
    end
    
catch ME
    fprintf('[!] Error executing test suite: %s\n', ME.message);
end

function shutdown()
    % SHUTDOWN - GridFlowX Environment Teardown Script
    % Safely closes open models, restores file generation control, and cleans workspace.
    
    fprintf('Closing GridFlowX Simulation Project...\n');
    
    % Close open models if Simulink is loaded
    if exist('bdIsLoaded', 'builtin') || exist('bdIsLoaded', 'file')
        if bdIsLoaded('gridflowx_microgrid')
            close_system('gridflowx_microgrid', 0); % Close without saving unsaved changes
        end
    end
    
    % Reset file generation paths to default if Simulink is available
    try
        Simulink.fileGenControl('reset');
    catch
        % No action needed
    end
    
    % Clean up temporary variables
    clearvars -global;
    fprintf('GridFlowX environment successfully closed.\n');
end

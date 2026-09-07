function startup()
    % STARTUP - GridFlowX Environment Initialization Script
    % Target Environment: MATLAB R2022b / R2023b / R2024b
    % Automatically sets paths, checks toolboxes, and redirects simulation caches.
    
    clc;
    fprintf('=================================================================\n');
    fprintf('  ⚡ Initializing GridFlowX Simulation Environment (R2024b)      \n');
    fprintf('=================================================================\n');
    
    projectRoot = fileparts(mfilename('fullpath'));
    
    % 1. Add relevant directories to MATLAB search path
    pathDirs = {
        fullfile(projectRoot, 'models', 'top'), ...
        fullfile(projectRoot, 'models', 'libraries'), ...
        fullfile(projectRoot, 'parameters', 'scripts'), ...
        fullfile(projectRoot, 'parameters', 'configs'), ...
        fullfile(projectRoot, 'scripts', 'init'), ...
        fullfile(projectRoot, 'scripts', 'analysis'), ...
        fullfile(projectRoot, 'scripts', 'scenarios'), ...
        fullfile(projectRoot, 'functions', 'core'), ...
        fullfile(projectRoot, 'functions', 'utils'), ...
        fullfile(projectRoot, 'data', 'inputs'), ...
        fullfile(projectRoot, 'data', 'calibration'), ...
        fullfile(projectRoot, 'tests'), ...
        fullfile(projectRoot, 'tests', 'unit')
    };
    
    for i = 1:length(pathDirs)
        if exist(pathDirs{i}, 'dir')
            addpath(pathDirs{i});
        end
    end
    
    % 2. Configure Cache and Codegen Redirection Folders
    cacheDir = fullfile(projectRoot, 'cache');
    if ~exist(cacheDir, 'dir'), mkdir(cacheDir); end
    
    try
        Simulink.fileGenControl('set', ...
            'CacheFolder', cacheDir, ...
            'CodeGenFolder', fullfile(cacheDir, 'codegen'), ...
            'createDir', true);
        fprintf('  [✓] Simulation cache redirected to: %s\n', cacheDir);
    catch ME
        fprintf('  [i] Note: Simulink fileGenControl skipped (%s)\n', ME.message);
    end
    
    % 3. Check for Required Toolboxes
    requiredToolboxes = {'Simulink', 'Simscape', 'Simscape Electrical', 'Stateflow'};
    installedVer = ver;
    installedNames = {installedVer.Name};
    
    for i = 1:length(requiredToolboxes)
        if any(contains(installedNames, requiredToolboxes{i}))
            fprintf('  [✓] %s detected.\n', requiredToolboxes{i});
        else
            fprintf('  [!] Optional/Required: "%s" not detected in current license.\n', requiredToolboxes{i});
        end
    end
    
    % 4. Load Master Parameters into Base Workspace
    if exist('init_gridflowx_sim', 'file')
        init_gridflowx_sim;
    end
    
    fprintf('-----------------------------------------------------------------\n');
    fprintf('  Environment Ready. Run tests with: "run_all_tests"\n');
    fprintf('=================================================================\n\n');
end

% INSPECT_AND_EXPORT_DIAGRAMS
% Script to inspect the Simulink model and export high-resolution diagrams

try
    startup;
    
    modelName = 'gridflowx_microgrid';
    fprintf('Loading model: %s\n', modelName);
    load_system(modelName);
    
    % Find all direct child subsystems of top level
    subsystems = find_system(modelName, 'SearchDepth', 1, 'BlockType', 'SubSystem');
    fprintf('Found %d subsystems at top level:\n', length(subsystems)-1);
    for i = 1:length(subsystems)
        fprintf('  [%d] %s\n', i, subsystems{i});
    end
    
    % Find all Stateflow charts
    charts = find_system(modelName, 'LookUnderMasks', 'all', 'BlockType', 'SubSystem', 'SFBlockType', 'Chart');
    fprintf('Found %d Stateflow charts:\n', length(charts));
    for i = 1:length(charts)
        fprintf('  Chart [%d]: %s\n', i, charts{i});
    end
    
    % Check all blocks at top level
    allBlocks = find_system(modelName, 'SearchDepth', 1);
    fprintf('Total top-level blocks: %d\n', length(allBlocks));

    % Target output directory
    outputDir = fullfile(projectRoot, 'docs', 'images', 'diagrams');
    if ~exist(outputDir, 'dir')
        mkdir(outputDir);
    end
    
    % Let's also check results/figures or docs/images
    resultsDir = fullfile(projectRoot, 'results', 'diagrams');
    if ~exist(resultsDir, 'dir')
        mkdir(resultsDir);
    end

    fprintf('Export directories prepared.\n');

catch ME
    fprintf('Error during inspection: %s\n', ME.message);
    disp(getReport(ME));
end

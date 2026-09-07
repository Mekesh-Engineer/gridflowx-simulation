% EXPORT_CIRCUIT_DIAGRAMS
% Exports high-resolution 300 DPI circuit diagrams and block images for
% the complete top-level system and all 7 subsystems in GridFlowX.
% Target: MATLAB R2024b / R2023b / R2022b

function export_circuit_diagrams()
fprintf('=================================================================\n');
fprintf('  📸 GridFlowX: Exporting High-Resolution Circuit Diagrams        \n');
fprintf('=================================================================\n');

% 1. Ensure environment and parameters are initialized
if exist('startup', 'file')
    startup;
end

modelName = 'gridflowx_microgrid';
if ~bdIsLoaded(modelName)
    fprintf('Loading model: %s.slx...\n', modelName);
    load_system(modelName);
end

% 2. Setup output directories
rootDir = pwd;
if exist('fileparts', 'builtin') && exist(mfilename('fullpath'), 'file')
    scriptPath = fileparts(mfilename('fullpath'));
    rootDir = fullfile(scriptPath, '..', '..');
end

outDirs = {
    fullfile(rootDir, 'results', 'diagrams'), ...
    fullfile(rootDir, 'docs', 'images', 'diagrams')
    };

for d = 1:length(outDirs)
    if ~exist(outDirs{d}, 'dir')
        mkdir(outDirs{d});
    end
end

primaryOutDir = outDirs{1};
docsOutDir = outDirs{2};

% 3. Define all systems and subsystems to export
% Find all subsystem blocks in the model
subsystems = find_system(modelName, 'BlockType', 'SubSystem');

% Filter out non-functional or auto-generated masks if any
diagramList = struct('name', {}, 'path', {}, 'filename', {});

% Top-level system
diagramList(1).name = '00_Top_Level_Complete_System';
diagramList(1).path = modelName;
diagramList(1).filename = '00_gridflowx_top_level_system';

% Map and clean subsystem names
count = 1;
for i = 1:length(subsystems)
    subPath = subsystems{i};
    [~, subName] = fileparts(subPath);
    subNameClean = strtrim(subName);

    % Skip if it's the root model itself or Solver Configuration
    if strcmp(subPath, modelName) || contains(lower(subNameClean), 'solver')
        continue;
    end

    count = count + 1;
    diagramList(count).name = subNameClean;
    diagramList(count).path = subPath;
    diagramList(count).filename = sprintf('%02d_%s', count-1, regexprep(subNameClean, '[^a-zA-Z0-9_]', '_'));
end

fprintf('\nFound %d diagrams to export:\n', length(diagramList));
for i = 1:length(diagramList)
    fprintf('  [%d] %s -> Path: "%s"\n', i, diagramList(i).name, diagramList(i).path);
end
fprintf('\nExporting diagrams (PNG @ 300 DPI & SVG Vector)...\n');

% 4. Export each diagram
for i = 1:length(diagramList)
    targetSys = diagramList(i).path;
    baseName = diagramList(i).filename;

    pngPathResults = fullfile(primaryOutDir, [baseName, '.png']);
    svgPathResults = fullfile(primaryOutDir, [baseName, '.svg']);
    pngPathDocs    = fullfile(docsOutDir, [baseName, '.png']);
    svgPathDocs    = fullfile(docsOutDir, [baseName, '.svg']);

    fprintf('  [%d/%d] Exporting: %s ... ', i, length(diagramList), diagramList(i).name);
    try
        % Ensure system is open/active for rendering
        open_system(targetSys, 'window');

        % Export 300 DPI PNG
        print(['-s', targetSys], '-dpng', '-r300', pngPathResults);
        copyfile(pngPathResults, pngPathDocs);

        % Export Vector SVG
        try
            print(['-s', targetSys], '-dsvg', svgPathResults);
            copyfile(svgPathResults, svgPathDocs);
            fprintf('[✓ PNG & SVG OK]\n');
        catch
            fprintf('[✓ PNG OK]\n');
        end
    catch ME
        fprintf('[FAILED: %s]\n', ME.message);
    end
end

fprintf('\n=================================================================\n');
fprintf('  ✓ Diagram Export Complete!\n');
fprintf('  • Results saved in: %s\n', primaryOutDir);
fprintf('  • Docs images saved in: %s\n', docsOutDir);
fprintf('=================================================================\n\n');
end

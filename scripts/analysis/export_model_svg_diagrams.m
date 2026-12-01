%% =========================================================================
%  EXPORT_MODEL_SVG_DIAGRAMS - Robust MATLAB/Simulink SVG & PNG Exporter
%  File: scripts/analysis/export_model_svg_diagrams.m
%  Description: Dynamically discovers, visually styles, and exports exact
%               high-resolution vector SVG diagrams & 300 DPI PNGs directly
%               from Simulink for the top-level system and all 7 subsystems.
%               Synchronizes results directly across simulation and report
%               directories and packages an archive for instant download.
% =========================================================================

function export_model_svg_diagrams()
fprintf('=================================================================\n');
fprintf('  🎨 GridFlowX: Exporting High-Resolution Circuit Diagrams        \n');
fprintf('  Outputs: Vector SVG + 300 DPI PNG Raster + ZIP Archive         \n');
fprintf('=================================================================\n');

% 1. Initialize environment
if exist('startup', 'file')
    startup;
end
if exist('init_gridflowx_sim', 'file')
    init_gridflowx_sim;
end

modelName = 'gridflowx_microgrid';
if ~bdIsLoaded(modelName)
    load_system(modelName);
end

% Define primary and sync output directories
scriptDir = fileparts(mfilename('fullpath'));
rootDir   = fullfile(scriptDir, '..', '..');
outDir    = fullfile(rootDir, 'results', 'diagrams');
docsDir   = fullfile(rootDir, 'docs', 'images', 'diagrams');
reportDir1 = fullfile(rootDir, '..', 'gridflowx-report', 'A-13-final-year-report', 'infogrphics-V2', 'matlab', 'diagrams');
reportDir2 = fullfile(rootDir, '..', 'gridflowx-report', 'pptx', 'image', 'matlab', 'diagrams');

syncDirs = {outDir, docsDir};
if exist(fileparts(reportDir1), 'dir')
    syncDirs{end+1} = reportDir1;
end
if exist(fileparts(reportDir2), 'dir')
    syncDirs{end+1} = reportDir2;
end

for d = 1:length(syncDirs)
    if ~exist(syncDirs{d}, 'dir')
        mkdir(syncDirs{d});
    end
end

% Clean up any temporary test files
tempFiles = dir(fullfile(outDir, 'test_*'));
for tf = 1:length(tempFiles)
    delete(fullfile(outDir, tempFiles(tf).name));
end

% Set Canvas Color
set_param(modelName, 'ScreenColor', 'white');

% 2. Discover all Subsystem blocks inside the root model
allSubsystems = find_system(modelName, 'SearchDepth', 1, 'BlockType', 'SubSystem');
fprintf('Discovered %d top-level subsystems in %s.slx:\n', length(allSubsystems), modelName);

% 3. Map Subsystem Paths to Canonical Target Files & Styling
targetMap = {
    'pv',          '01_sub_pv_generation',       'Subsystem 1: Solar PV Generation',      '[1.0, 0.95, 0.78]', '[0.85, 0.47, 0.02]';
    'bess',        '02_sub_bess_battery',        'Subsystem 2: LiFePO4 BESS Battery',     '[0.92, 0.99, 0.96]', '[0.02, 0.59, 0.41]';
    'battery',     '02_sub_bess_battery',        'Subsystem 2: LiFePO4 BESS Battery',     '[0.92, 0.99, 0.96]', '[0.02, 0.59, 0.41]';
    'grid',        '03_sub_ac_grid_rectifier',   'Subsystem 3: AC Grid & Rectifier',      '[1.0, 0.88, 0.88]', '[0.86, 0.15, 0.15]';
    'rectifier',   '03_sub_ac_grid_rectifier',   'Subsystem 3: AC Grid & Rectifier',      '[1.0, 0.88, 0.88]', '[0.86, 0.15, 0.15]';
    'dc_bus',      '04_sub_dc_bus_loads',        'Subsystem 4: 12V DC Bus & Loads',       '[0.94, 0.96, 0.98]', '[0.06, 0.09, 0.16]';
    'loads',       '04_sub_dc_bus_loads',        'Subsystem 4: 12V DC Bus & Loads',       '[0.94, 0.96, 0.98]', '[0.06, 0.09, 0.16]';
    'sensor',      '05_sub_sensor_conditioning', 'Subsystem 5: Sensor Conditioning',      '[0.88, 0.97, 0.98]', '[0.00, 0.51, 0.56]';
    'stateflow',   '06_sub_stateflow_ctrl',      'Subsystem 6: Stateflow Controller',     '[0.94, 0.96, 1.00]', '[0.15, 0.39, 0.92]';
    'rainflow',    '07_sub_rainflow_evaluator',  'Subsystem 7: Rainflow Evaluator',       '[0.98, 0.96, 1.00]', '[0.58, 0.20, 0.92]'
    };

% Pre-style subsystems on the top level
for s = 1:length(allSubsystems)
    subPath = allSubsystems{s};
    [~, rawName] = fileparts(subPath);
    cleanName = lower(strtrim(rawName));
    for m = 1:size(targetMap, 1)
        if contains(cleanName, targetMap{m, 1})
            try
                set_param(subPath, 'BackgroundColor', targetMap{m, 4});
                set_param(subPath, 'ForegroundColor', targetMap{m, 5});
                set_param(subPath, 'FontName', 'Arial');
                set_param(subPath, 'FontSize', '10');
                set_param(subPath, 'FontWeight', 'bold');
            catch
            end
            break;
        end
    end
end

% 4. Export Top-Level System
fprintf('\nExporting [1/8] Top-Level Integration Model -> 00_gridflowx_top_level_system ... ');
open_system(modelName, 'window');
set_param(modelName, 'ScreenColor', 'white');
set_param(modelName, 'ZoomFactor', 'FitSystem');
drawnow;

topSvg = fullfile(outDir, '00_gridflowx_top_level_system.svg');
topPng = fullfile(outDir, '00_gridflowx_top_level_system.png');
print(['-s', modelName], '-dsvg', topSvg);
print(['-s', modelName], '-dpng', '-r300', topPng);
fprintf('[✓ SVG & PNG OK]\n');

% 5. Export Each Subsystem
exportedFiles = containers.Map();
exportedFiles('00_gridflowx_top_level_system') = true;

for s = 1:length(allSubsystems)
    subPath = allSubsystems{s};
    [~, rawName] = fileparts(subPath);
    cleanName = lower(strtrim(rawName));

    for m = 1:size(targetMap, 1)
        keyword  = targetMap{m, 1};
        baseFile = targetMap{m, 2};
        desc     = targetMap{m, 3};

        if contains(cleanName, keyword) && ~isKey(exportedFiles, baseFile)
            fprintf('Exporting %s\n      -> Block: "%s"\n      -> Base:  %s ... ', desc, subPath, baseFile);
            try
                % Open the subsystem interior
                open_system(subPath, 'window');
                set_param(subPath, 'ScreenColor', 'white');
                set_param(subPath, 'ZoomFactor', 'FitSystem');
                drawnow;

                % Export SVG & 300 DPI PNG
                destSvg = fullfile(outDir, [baseFile, '.svg']);
                destPng = fullfile(outDir, [baseFile, '.png']);
                print(['-s', subPath], '-dsvg', destSvg);
                print(['-s', subPath], '-dpng', '-r300', destPng);

                exportedFiles(baseFile) = true;
                fprintf('[✓ OK]\n');
            catch ME
                fprintf('[FAILED: %s]\n', ME.message);
            end
            break;
        end
    end
end

% 6. Copy Proteus Hardware Schematic
proteusSrcSvg = fullfile(rootDir, 'circuits', 'proteus', 'gridflowx_proteus_schematic.svg');
if ~exist(proteusSrcSvg, 'file')
    proteusSrcSvg = fullfile(docsDir, 'gridflowx_proteus_schematic.svg');
end
proteusSrcPng = fullfile(docsDir, 'gridflowx_proteus_schematic.png');

if exist(proteusSrcSvg, 'file')
    copyfile(proteusSrcSvg, fullfile(outDir, 'gridflowx_proteus_schematic.svg'));
end
if exist(proteusSrcPng, 'file')
    copyfile(proteusSrcPng, fullfile(outDir, 'gridflowx_proteus_schematic.png'));
end

% 7. Create Legacy Aliases for seamless backwards compatibility
aliasMap = {
    '02_sub_bess_battery',        '08_sub_bess_battery';
    '03_sub_ac_grid_rectifier',   '06_sub_ac_grid_rectifier';
    '04_sub_dc_bus_loads',        '10_sub_dc_bus_loads';
    '05_sub_sensor_conditioning', '20_sub_sensor_conditioning';
    '06_sub_stateflow_ctrl',      '21_sub_stateflow_ctrl';
    '07_sub_rainflow_evaluator',  '18_sub_rainflow_evaluator'
    };

for a = 1:size(aliasMap, 1)
    srcB = aliasMap{a, 1};
    dstB = aliasMap{a, 2};
    if exist(fullfile(outDir, [srcB, '.svg']), 'file')
        copyfile(fullfile(outDir, [srcB, '.svg']), fullfile(outDir, [dstB, '.svg']));
    end
    if exist(fullfile(outDir, [srcB, '.png']), 'file')
        copyfile(fullfile(outDir, [srcB, '.png']), fullfile(outDir, [dstB, '.png']));
    end
end

% 8. Synchronize to Docs and Report directories
fprintf('\nSynchronizing generated diagrams to companion repositories...\n');
for d = 2:length(syncDirs)
    targetFolder = syncDirs{d};
    fprintf('  -> Syncing to: %s\n', targetFolder);
    copyfile(fullfile(outDir, '*.svg'), targetFolder);
    if ~isempty(dir(fullfile(outDir, '*.png')))
        copyfile(fullfile(outDir, '*.png'), targetFolder);
    end
end

% 9. Package unified ZIP archives for single-click download
zipPathAll = fullfile(outDir, 'gridflowx_circuit_diagrams_all.zip');
zipPathSvg = fullfile(outDir, 'gridflowx_circuit_diagrams_svg.zip');
zipPathPng = fullfile(outDir, 'gridflowx_circuit_diagrams_png.zip');

fprintf('\nPackaging unified download archives ... ');
try
    svgFiles = dir(fullfile(outDir, '*.svg'));
    pngFiles = dir(fullfile(outDir, '*.png'));
    
    svgCell = cell(length(svgFiles), 1);
    for f = 1:length(svgFiles)
        svgCell{f} = fullfile(outDir, svgFiles(f).name);
    end
    
    pngCell = cell(length(pngFiles), 1);
    for f = 1:length(pngFiles)
        pngCell{f} = fullfile(outDir, pngFiles(f).name);
    end
    
    allCell = [svgCell; pngCell];
    
    zip(zipPathSvg, svgCell);
    zip(zipPathPng, pngCell);
    zip(zipPathAll, allCell);
    fprintf('[✓ OK]\n');
catch ME
    fprintf('[Notice: %s]\n', ME.message);
end

% 10. Save model
save_system(modelName);

fprintf('\n=================================================================\n');
fprintf('  ✓ HIGH-RESOLUTION CIRCUIT DIAGRAM EXPORT COMPLETE!\n');
fprintf('  • Output Directory:  %s\n', outDir);
fprintf('  • Download ZIP:      %s\n', zipPathAll);
fprintf('  • Total SVGs Ready:  %d files\n', length(dir(fullfile(outDir, '*.svg'))));
fprintf('  • Total PNGs Ready:  %d files\n', length(dir(fullfile(outDir, '*.png'))));
fprintf('=================================================================\n\n');
end

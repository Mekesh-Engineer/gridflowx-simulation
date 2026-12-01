% EXPORT_CIRCUIT_DIAGRAMS
% Exports high-resolution 300 DPI circuit diagrams and block images for
% the complete top-level system and all 7 subsystems in GridFlowX.
% Target: MATLAB R2024b / R2023b / R2022b

function export_circuit_diagrams()
% EXPORT_CIRCUIT_DIAGRAMS
% Wraps export_model_svg_diagrams to ensure consistent canonical naming,
% vector SVG, 300 DPI PNG, and multi-repo synchronization.
export_model_svg_diagrams();
end

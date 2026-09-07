function [delta_SoH, S_DoD, S_T, S_SoC] = rainflow_degradation(DoD, T_cell_K, SoC_avg)
% RAINFLOW_DEGRADATION - Analytical capacity fade engine for LiFePO4 cells
% Inputs:
%   DoD      - Fractional depth-of-discharge [0.0 to 1.0]
%   T_cell_K - Cell temperature in Kelvin (e.g., 298.15 K)
%   SoC_avg  - Mean cycle State-of-Charge [0.0 to 1.0]
% Outputs:
%   delta_SoH - Incremental capacity loss per equivalent full cycle
%   S_DoD    - Depth-of-discharge stress factor
%   S_T      - Arrhenius thermal stress factor
%   S_SoC    - Average state-of-charge stress factor

% Model Parameters
N_life_ref = 3000.0;
k_d        = 1.65;
T_ref_K    = 298.15;
E_a        = 31700.0;
R_gas      = 8.314;
k_soc      = 0.92;

% Stress Factor Equations
S_DoD = DoD ^ k_d;
S_T   = exp((E_a / R_gas) * (1.0 / T_ref_K - 1.0 / T_cell_K));
S_SoC = exp(k_soc * (SoC_avg - 0.50));

% Cycle Capacity Fade
delta_SoH = (1.0 / N_life_ref) * S_DoD * S_T * S_SoC;
end
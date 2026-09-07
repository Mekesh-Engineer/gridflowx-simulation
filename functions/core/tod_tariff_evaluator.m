function [tariff_rate, cost_step] = tod_tariff_evaluator(time_sec, P_grid_watts, dt_sec, TARIFF)
    % TOD_TARIFF_EVALUATOR - Computes Time-of-Day electricity tariff and step cost
    %
    % Inputs:
    %   time_sec      - Simulation clock time in seconds (0 to 86400)
    %   P_grid_watts  - Instantaneous grid power imported in Watts
    %   dt_sec        - Integrator time step in seconds
    %   TARIFF        - Tariff struct with Off_Peak_Rate, Standard_Rate, Peak_Rate
    %
    % Outputs:
    %   tariff_rate   - Current tariff rate in INR per kWh
    %   cost_step     - Cost incurred in this time step (INR)
    
    if nargin < 4 || isempty(TARIFF)
        rate_off_peak = 4.50;
        rate_standard = 6.50;
        rate_peak     = 9.80;
    else
        rate_off_peak = TARIFF.Off_Peak_Rate;
        rate_standard = TARIFF.Standard_Rate;
        rate_peak     = TARIFF.Peak_Rate;
    end
    
    % Time of day in hours (0 to 24)
    hour_of_day = mod(time_sec / 3600, 24);
    
    % Determine applicable tariff band
    if (hour_of_day >= 22.0) || (hour_of_day < 6.0)
        tariff_rate = rate_off_peak;     % Night off-peak (22:00 - 06:00)
    elseif (hour_of_day >= 18.0) && (hour_of_day < 22.0)
        tariff_rate = rate_peak;         % Evening peak (18:00 - 22:00)
    else
        tariff_rate = rate_standard;     % Daytime standard (06:00 - 18:00)
    end
    
    % Energy imported in kWh during dt_sec
    energy_kwh = (max(0, P_grid_watts) * dt_sec) / (3600 * 1000);
    
    % Step cost in INR
    cost_step = energy_kwh * tariff_rate;
end

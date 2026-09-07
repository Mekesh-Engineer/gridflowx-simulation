function SoC_next = coulomb_counter(SoC_prev, I_bat, dt, Capacity_Ah, eta)
    % COULOMB_COUNTER - Discrete State-of-Charge tracking with Coulombic efficiency
    %
    % Inputs:
    %   SoC_prev    - Previous State of Charge (0 to 100 %)
    %   I_bat       - Battery current in Amperes (+: Discharging, -: Charging)
    %   dt          - Time step duration in seconds
    %   Capacity_Ah - Rated battery capacity in Ampere-hours (e.g., 10.0 Ah)
    %   eta         - Coulombic efficiency (eta_charge or eta_discharge)
    %
    % Output:
    %   SoC_next    - Updated State of Charge (clamped to 0-100 %)
    
    % Convert capacity to Ampere-seconds (Coulombs)
    Cap_Coulombs = Capacity_Ah * 3600;
    
    % Compute delta charge transferred (Coulombs)
    if I_bat >= 0
        % Discharging: efficiency eta is applied as 1/eta or effective discharge loss
        delta_Q = I_bat * dt * eta;
    else
        % Charging: actual charge stored is scaled down by charge efficiency
        delta_Q = I_bat * dt * eta;
    end
    
    % Update SoC
    delta_SoC_pct = (delta_Q / Cap_Coulombs) * 100;
    SoC_next = SoC_prev - delta_SoC_pct;
    
    % Physical saturation clamping
    SoC_next = max(0.0, min(100.0, SoC_next));
end

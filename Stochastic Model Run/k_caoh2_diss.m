function [k,B,r] = k_caoh2_diss(T_C);

    T    = T_C + 273.15;                                                    % [kelvin] 
    R    = 8.314;                                                           % [J mol-1 kelvin-1]
    E_a       = 13900;                                                      % [J mol-1]  
    k_24c     = 405*(10^-6);                                                % [mol m-2 s-1] 
    Tref = 273.15 + 24;                                                     % [kelvin] 
    B = 0.74;                                                               % [dimensionless]
    r = 2;                                                                  % [dimensionless]
    k = k_24c*exp((E_a/R)*((1/Tref)-(1/T))) ;                               % [mol m-2 s-1] 

end

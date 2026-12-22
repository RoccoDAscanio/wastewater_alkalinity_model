function k = k_brucite_diss(pH, T_C)

    R    = 8.314;          % J mol^-1 K^-1
    Tref = 298.15;         % K
    T    = T_C + 273.15;   % K

    k_acid = 10^(-4.73);  Ea_acid = 59.0e3;  n_acid = 0.5;
    k_neut = 10^(-8.24);  Ea_neut = 42.0e3;

    aH = 10.^(-pH);        % H+ activity (free-H scale)

    k = k_acid .* exp(-Ea_acid/R .* (1./T - 1/Tref)) .* aH.^n_acid ...
      + k_neut .* exp(-Ea_neut/R .* (1./T - 1/Tref));
end

function Ksp = ksp_brucite(T_C, S)

    R    = 8.314;          % J mol^-1 K^-1
    Tref = 298.15;         % K
    T    = T_C + 273.15;   % K

    pKsp_25 = 10.9;                 % Value @ 25 C 
    Ksp_25  = 10^(-pKsp_25);        % (mol/L)^3
    dHr     = -2.3e3;               % J/mol, Mg(OH)2 -> Mg2+ + 2OH-

    Ksp = Ksp_25 .* exp( -dHr/R .* (1./T - 1/Tref) );
    
end

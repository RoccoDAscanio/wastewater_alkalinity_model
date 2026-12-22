function Ksp = ksp_portlandite(T_C, S)

    R    = 8.314;
    Tref = 298.15;
    T    = T_C + 273.15;

    pKsp_25 = 5.20;
    Ksp_25  = 10^(-pKsp_25);
    dHr     = -16.7e3;              % J/mol, Ca(OH)2 -> Ca2+ + 2OH-

    Ksp = Ksp_25 .* exp( -dHr/R .* (1./T - 1/Tref) );
end

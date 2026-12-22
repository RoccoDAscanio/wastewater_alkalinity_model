function Kw = keq_water(T_C,S);

T_K = T_C +273.15;                                                          % [kelvin] temperature

Kw = exp( 148.96502-13847.26/T_K-23.6521*log(T_K) + (118.67/T_K-5.977+1.0495*log(T_K))*sqrt(S) - 0.01615*S ); % [mol2 L-2] water autoionization constant

end
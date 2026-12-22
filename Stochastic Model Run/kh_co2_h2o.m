function Kh = kh_co2_h2o(T_C,S);

T_K = T_C +273.15;                                                          % [kelvin] temperature

Kh = exp( ...                                                               % [mol kg-1 atm-1] henrys law constant for CO2 H2O
       (9345.17/T_K)-60.2409+23.3585*log(T_K/100.) ...
       +S*( 0.023517-0.00023656*T_K  +  ...
       0.00000047036*T_K*T_K )); 
end
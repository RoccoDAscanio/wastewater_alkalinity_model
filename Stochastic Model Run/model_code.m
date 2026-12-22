%% ------- WRRF Model Code ------------------------------------------------

% clc;                                                                        % clear command window
% clear;                                                                      % clear workspace

% ------- FLAGS -----------------------------------------------------------

% run_flag            = 'time_integrate';                                       % 'time_integrate' 'steady_state' ---- choose whether to time integrate, or solve for the steady state solution 
% feedstock_flag      = 'Calcite';                                               % 'Calcite' 'Na2CO3' 'NaOH' 'CaOH2_kinetic'--- select feedstock
% model_flag_act      = 'EDH';                                                % chose the model used to calculate activity coefficients 
% psd_flag            = 'none';                                               % 'scm_psd' 'none' chose whether to evaluate a shrinking core PSD when running the model

% ------- INPUT PARAMAETERS -----------------------------------------------

% Flow_rate_1         = 12.5;                                                 % [MGD] Plant flow 
% DIC_in              = 3391;                                                 % [umol L-1] DIC concentration in influent 
% ALK_in              = 2685;                                                 % [ueq L-1] Alkalinity in influent 
% Ca_in               = 900;                                                  % [umol L-1] Calcium concentration in influent 
% Mg_in               = 800;                                                  % [umol L-1] Magnesium concentration in influent 
% mineral_in          = 50;                                                   % [mg L-1] Concentration of feedstock dosed continulously to process in inflow
% BOD_in              = 0.193;                                                % [g L-1] BOD in influent 
% Time_residence      = 0.35;                                                 % [day] Residence time
% T                   = 20;                                                   % [C] Water temp 
% S                   = 1;                                                    % [ppt] Salinity 
% SSA_BET             = 1;                                                    % [m2 g-1] Specific Surface Area
% Depth_average       = 5.3106;                                               % [m] Average depth of wastewater tanks 

C_org               = 60/113;                                               % [g C g-1 biomass] mass fraction carbon in microbial biomass (assuming biomass is C5H7O2N)
N_org               = 1/113;                                                % [mol N g-1 biomass] concentration of nitrogen in microbal biomass (assuming biomass is C5H7O2N)
BOD_TOC             = 3.33;                                                 % [dimensionless] ratio of biochemical oxygen demand to total organic carbon
Y_biomass           = 0.2850;                                               % [g biomass g-1 BOD] observed biomass yeild
f_aer               = 0.75;                                                 % [dimensionless] fraction of control volume which is well-areated
Norg_in             = 10;                                                   % [mg N L-1] Organic nitrogen concentration in influent
NO3_in              = 0;                                                    % [mg N L-1] Nitrate concentration in influent
NH4_in              = 25;                                                   % [mg N L-1] Ammonium concentration in influent
frac_WAS_flow       = 0.0075;                                               % [dimensionless] Fraction of total flow removed in WAS
ratio_WAS_solids    = 3;                                                    % [dimensionless] Ratio of WAS TSS : Biological Tanks TSS
BOD5_BODU           = 0.68;                                                 % [dimensionless] ratio of BOD5 to BODU
O2_conc             = 55;                                                   % [umol L-1] Oxygen concentration in aeration basin
R_gas               = 8.314;                                                % [J K-1 mol-1] Gas constant
k_nitrif            = 4.3*(10^6);                                           % [umol L-1 yr-1] nitirifcation rate constant
Dni_half_sat        = 36;                                                   % [umol L-1] half saturation for NO3 in dentirification
Ni_half_sat         = 71;                                                   % [umol L-1] half saturation for NH4 in nitrification
O2_half_sat         = 12.5;                                                 % [umol L-1] half saturation for O2 in nitirification
theta_nit           = 1.072;                                                % [dimensionless] temperature correction factor for nitrification
theta_gas           = 1.024;                                                % [dimensionless] temperature correction factor for gas transfer
ambient_CO2         = 420;                                                  % [uatm] ambient CO2 concentration
kwCO2               = 12;                                                   % [m day-1] piston velocity for CO2
Leak_DIC_ALK_ratio  = 0.905;                                                % [mol DIC mol ALK-1] Ratio of DIC to Alkalinity after leakage goes to completion

% ------- ODE SOLVER PARAMETERS (ONLY USED FOR TIME INTEGRATION) ---------- 

t0       = 0;                                                               % [day] initial time (day)
tmax     = 10;                                                              % [day] final time (day)
maxstep  = 0.1;                                                             % [day] maximum timestep for integration

% ------- CALIBRATION PARAMETERS ------------------------------------------ 

alpha_ebull     = 17.04;                                                    % [dimensionless] co2 stripping rate correction factor

% ------- FEEDSTOCK PARAMETERS -------------------------------------------- 

if strcmp(feedstock_flag,'Calcite')
    stoich_alk = 2; stoich_dic = 1; stoich_ca = 1; stoich_mg = 0;           % [dimensionless] stoichiometries per mole feedstock
    molar_mass = 100.0869;                                                  % [g mol-1] molar mass
    rho = 2.710;                                                            % [g cm3] density
    E_a       = 13.72E3;                                                    % [J mol-1] activation energy  
    % k_calcite = 1*(10^-6);                                                  % [mol m-2 s-1] dissolution rate constant
    k_calcite_prec = 0.0011;                                                % [mol m-3 day-1] rate constant for calcite precipitation
    % n_calcite_diss      = 6;                                                % [dimensionless] order of reaction for dissolution (dimensionless) 
    % n_calcite_prec      = 1.76;                                              % [dimensionless] order of reaction for precipitation (dimensionless) 
elseif strcmp(feedstock_flag,'Brucite')
    stoich_alk = 2; stoich_dic = 0; stoich_ca = 0; stoich_mg = 1;           % [dimensionless] stoichiometries per mole feedstock
    molar_mass = 58.3197;                                                   % [g mol-1] molar mass
    rho = 2.390;                                                            % [g cm3] density
    E_a       = NaN;           
    k_mineral = NaN;
    n_diss_brucite = 1;                                                     % [dimensionless] order of brucite dissolution reaction WRT TDF                                 
elseif strcmp(feedstock_flag,'CaOH2')                      
    stoich_alk = 2; stoich_dic = 0; stoich_ca = 1; stoich_mg = 0;           % [dimensionless] stoichiometries per mole feedstock
    molar_mass = 74.093;                                                    % [g mol-1] molar mass
    rho = 2.227;                                                            % [g cm3] density
    E_a       = NaN;          
    k_mineral = NaN;
elseif strcmp(feedstock_flag,'CaOH2_kinetic')                      
    stoich_alk = 2; stoich_dic = 0; stoich_ca = 1; stoich_mg = 0;           % [dimensionless] stoichiometries per mole feedstock
    molar_mass = 74.093;                                                    % [g mol-1] molar mass
    rho = 2.227;                                                            % [g cm3] density
    E_a       = NaN;                                                        % [J mol-1]          
    k_mineral = NaN;
elseif strcmp(feedstock_flag,'Na2CO3')
    stoich_alk = 2; stoich_dic = 1; stoich_ca = 0; stoich_mg = 0;           % [dimensionless] stoichiometries per mole feedstock
    molar_mass = 105.9888;                                                  % [g mol-1] molar mass
    rho = 2.53;                                                             % [g cm3] density (anhydrous form)
    E_a       = NaN;           
    k_mineral = NaN;
elseif strcmp(feedstock_flag,'NaOH')
    stoich_alk = 1; stoich_dic = 0; stoich_ca = 0; stoich_mg = 0;           % [dimensionless] stoichiometries per mole feedstock
    molar_mass = 39.9997;                                                   % [g mol-1] molar mass
    rho = 2.13;                                                             % [g cm3] density 
    E_a       = NaN;           
    k_mineral = NaN;
end

% ------- EXTRA SYSTEM CALCULATIONS & UNIT CONVERSIONS -------------------- 

Flow_rate       = Flow_rate_1*1E6*0.003785;                                  % [m3 day-1] Plant flow 
V1              = Time_residence.*Flow_rate;                                % [m3] tank volume  
A1              = V1./Depth_average;                                        % [m2] tank area
T_K             = T + 273.15;                                               % [kelvin] temperature
molar_vol       = (molar_mass/rho)*(10^-6);                                 % [m3 mol-1] molar volume
Norg_BOD        = ((Norg_in)*(10^-3))/BOD_in;                               % [dimensionless] ratio of organic N to BOD in influent
NH4_in          = NH4_in*(10^-3)*(1/14)*(10^6);                             % [umol L-1] Ammonia concentration in influent
NO3_in          = NO3_in*(10^-3)*(1/14)*(10^6);                             % [umol L-1] Nitrate concentration in influent

% ------- EQUILIBRIUM CONSTANT CALCULATIONS -------------------------------

Kh              = kh_co2_h2o(T,S);                                          % [mol kg-1 atm-1] henrys law constant for CO2 H2O
Keq_h2o         = keq_water(T,S);                                           % [mol2 L-2] water autoionization constant
Ksp_calcite     = ksp_calcite_1(T,0);                                       % [umol2 kg-2] calcite solubility constant (DOES NOT account for activity, hence salinity input set to zero)
Ksp_brucite     = ksp_brucite(T,S);                                         % [mol3 L-3] brucite thermodynamic solubility constant 
Ksp_portlandite = ksp_portlandite(T,S);                                     % [mol3 L-3] portlandite thermodynamic solubility constant 

% ------- ACTIVITY COEFFICIENTS -------------------------------------------

gamma_Mg  = gamma_calc(S,8,  2,model_flag_act);                                % [dimensionless] activity coefficient for Mg2+                 
gamma_Ca  = gamma_calc(S,6,  2,model_flag_act);                                % [dimensionless] activity coefficient for Ca2+  
gamma_OH  = gamma_calc(S,3.5,1,model_flag_act);                                % [dimensionless] activity coefficient for OH-
gamma_CO3 = gamma_calc(S,4.5,2,model_flag_act);                                % [dimensionless] activity coefficient for CO32-

% ------- INITIAL CONDITIONS ----------------------------------------------

DIC10      = DIC_in.*1E3.*1E-6.*V1;                                         % [mol] initial DIC
TA10       = ALK_in.*1E3.*1E-6.*V1;                                         % [eq] initial Alkalinity
mineral10  = 0;                                                             % [mol] initial mineral        
Ca0        = Ca_in.*1E3.*1E-6.*V1;                                          % [mol] initial Ca 
Mg0        = Mg_in.*1E3.*1E-6.*V1;                                          % [mol] initial Mg
NH40       = NH4_in.*1E3.*1E-6.*V1;                                         % [mol] initial NH4
NO30       = NO3_in.*1E3.*1E-6.*V1;                                         % [mol] initial NO3

W0 = [DIC10 TA10 mineral10 Ca0 Mg0 NH40 NO30]';                             % vector of initial conditions

% ------- DEPENDENT VARIABLES  --------------------------------------------

DIC1conc    = @(W)  W(1)/V1;                                                % [mol m-3] DIC concentration  
TA1conc     = @(W)  W(2)/V1;                                                % [eq m-3] TA concentration  
mineralmass = @(W)  W(3);                                                   % [mol] mineral quantity  
Ca1conc     = @(W)  W(4)/V1;                                                % [mol m-3] Ca concentration  
Mg1conc     = @(W)  W(5)/V1;                                                % [mol m-3] Mg concentration  
NH41conc    = @(W)  W(6)/V1;                                                % [mol m-3] NH4 concentration  
NO31conc    = @(W)  W(7)/V1;                                                % [mol m-3] NO3 concentration  

% ------- FLOWRATES IN ----------------------------------------------------

F_in_DIC     = DIC_in.*Flow_rate.*1E3.*1E-6;                                % [mol day-1] DIC flux into system
F_in_ALK     = ALK_in.*Flow_rate.*1E3.*1E-6;                                % [eq day-1] TA flux into system
F_in_mineral = mineral_in*(10^-3)*(1/molar_mass)*(10^3)*Flow_rate;          % [mol day-1] mineral flux into system 
F_in_Ca      = Ca_in.*Flow_rate.*1E3.*1E-6;                                 % [mol day-1] Ca flux into system
F_in_Mg      = Mg_in.*Flow_rate.*1E3.*1E-6;                                 % [mol day-1] Mg flux into system
F_in_NH4     = NH4_in.*Flow_rate.*1E3.*1E-6;                                % [mol day-1] NH4 flux into system
F_in_NO3     = NO3_in.*Flow_rate.*1E3.*1E-6;                                % [mol day-1] NO3 flux into system

% ------- FLOWRATES OUT ---------------------------------------------------

F_out_DIC      = @(W,t)   DIC1conc(W).*Flow_rate;                           % [mol day-1] DIC flux out of system
F_out_ALK      = @(W,t)   TA1conc(W).*Flow_rate;                            % [eq day-1] TA flux out of system
F_out_Ca       = @(W,t)   Ca1conc(W).*Flow_rate;                            % [mol day-1] Ca flux out of system
F_out_Mg       = @(W,t)   Mg1conc(W).*Flow_rate;                            % [mol day-1] Mg flux out of system
F_out_mineral  = @(W,t)   mineralmass(W).*(1/V1).*(ratio_WAS_solids)*(Flow_rate)*(frac_WAS_flow); % [mol day-1] mineral flux out of system 
F_out_NH4      = @(W,t)   NH41conc(W).*Flow_rate;                           % [mol day-1] Mg flux out of system
F_out_NO3      = @(W,t)   NO31conc(W).*Flow_rate;                           % [mol day-1] Mg flux out of system

% ------- RATE OF CO2 GENERATION ------------------------------------------

f_C_synthesis   = Y_biomass*BOD5_BODU*BOD_TOC*C_org;                          % [dimensionless] mass fraction of organic carbon in influent which is consumed by biomass for growth (anabolism)
f_C_respiration = 1-f_C_synthesis;                                          % [dimensionless] mass fraction of organic carbon in influent which is remineralized by biomass for energy (catabolism)
R_carbon_1      = BOD_in*(1/BOD5_BODU)*(1/BOD_TOC)*(1/12)*(f_C_respiration)*(10^3); % [mol m-3] rate of CO2 generation 
R_carbon        = Flow_rate.*R_carbon_1;                                    % [mol day-1] rate of CO2 generation

% ------- RATE OF GAS EXCHANGE --------------------------------------------

H2CO3_11  = @(W) h2co3_1(TA1conc(W)*(10^6)*(10^-3),DIC1conc(W)*(10^6)*(10^-3),T,S);                                              % [umol L-1] carbonic acid concentration
R_gas_exchange  = @(W,t) alpha_ebull.*kwCO2.*((H2CO3_11(W)*(10^-6)*(10^3))-(ambient_CO2.*Kh.*1E3.*1E-6)).*A1* theta_gas^(T - 20);    % [mol day-1] rate of CO2 gas exchange

% ------- RATE OF MINERAL DISSOLUTION / PRECIPITATION ---------------------

CO3_conc    = @(W,t) co3_1(TA1conc(W).*1E-3.*1E6, DIC1conc(W).*1E-3.*1E6, T, S); % [umol L-1] carbonate ion concentration
pH_11       = @(W,t) pH_1 (TA1conc(W).*1E-3.*1E6, DIC1conc(W).*1E-3.*1E6, T, S); % [dimensionless] pH
OH_conc     = @(W,t) Keq_h2o ./ (10.^(-pH_11(W,t)));                             % [mol L-1] hydroxide ion concentration
Omega_calcite    = @(W,t)  ((gamma_Ca*gamma_CO3*Ca1conc(W).*1E-3.*1E6.* CO3_conc(W,t))./(Ksp_calcite)); % [dimensionless] saturation state WRT calcite

if strcmp(feedstock_flag,'Calcite')                                         % if statement: selects for correct feedstock dissolution kinetics based on the feedstock selection "feedstock_flag"

    k_calcite_T      = k_calcite.*exp((E_a/R_gas)*((1/298.15)-(1/T_K)));                                                                                      % [mol m-2 s-1] calcite dissolution rate constant, temp adjusted
    Omega_calcite    = @(W,t)  ((gamma_Ca*gamma_CO3*Ca1conc(W).*1E-3.*1E6.* CO3_conc(W,t))./(Ksp_calcite));                                                                      % [dimensionless] saturation state WRT calcite
    TDF_diss         = @(W,t)  1-Omega_calcite(W,t);                                                                                                          % [dimensionless] Thermodyanmic driving force for dissolution (1-omega) 
    TDF_prec         = @(W,t)  Omega_calcite(W,t)-1;                                                                                                          % [dimensionless] Thermodyanmic driving force for precipitation (omega-1) 
    R_mineral_prec   = @(W,t)  heaviside(TDF_prec(W,t)).*-k_calcite_prec.*(TDF_prec(W,t)^n_calcite_prec).*V1;                                                 % [mol day-1] calcite precipitation rate
    R_mineral_diss   = @(W,t)  heaviside(TDF_diss(W,t)) .* k_calcite_T .* mineralmass(W) .* molar_mass .* SSA_BET .* 86400 .* (TDF_diss(W,t)^n_calcite_diss); % [mol day-1] calcite dissolution rate
    R_mineral        = @(W,t)  R_mineral_prec(W,t) +  R_mineral_diss(W,t);                                                                                    % [mol day-1] overall rate of calcite dissolution + precipitation

elseif strcmp(feedstock_flag,'Brucite')

    k_brucite_T    = @(W,t) k_brucite_diss(pH_11(W,t), T);                                                      % [mol m-2 s-1] brucite dissolution rate constant, temp and pH adjusted
    Omega_brucite = @(W,t) (gamma_Mg.*gamma_OH.^2 .* (Mg1conc(W)/1000) .* OH_conc(W,t).^2) ./ Ksp_brucite;    % [dimensionless] saturation state WRT brucite
    TDF_diss      = @(W,t) 1 - Omega_brucite(W,t);                                                              % [dimensionless] thermodynamic driving force for brucite dissolution 
    R_mineral     = @(W,t) heaviside(1 - Omega_brucite(W,t)) .* k_brucite_T(W,t) .* mineralmass(W) .* molar_mass .* SSA_BET .* 86400 .* (TDF_diss(W,t).^n_diss_brucite); % [mol day-1] overall rate of brucite dissolution

elseif strcmp(feedstock_flag,'CaOH2')

    Omega_caoh2 = @(W,t) (gamma_Ca.*gamma_OH.^2 .* (Ca1conc(W)/1000) .* OH_conc(W,t).^2) ./ Ksp_portlandite;   % [dimensionless] saturation state WRT portlandite
    R_mineral  = @(W,t) heaviside(1 - Omega_caoh2(W,t)) .* F_in_mineral;                                         % [mol day-1] overall rate of portlandite dissolution

elseif strcmp(feedstock_flag,'CaOH2_kinetic')

    [k_caoh2_T,B,r] = k_caoh2_diss(T);                                                                           % [mol m-2 s-1] CaOH2 dissolution rate constant, temp adjusted
    Omega_caoh2 = @(W,t) (gamma_Ca.*gamma_OH.^2 .* (Ca1conc(W)/1000) .* OH_conc(W,t).^2) ./ Ksp_portlandite;   % [dimensionless] saturation state WRT CaOH2
    TDF_diss = @(W,t) (1-exp(-((-B*log(Omega_caoh2(W,t)))^r)));                                                  % [dimensionless] thermodynamic driving force for CaOH2 dissolution
    R_mineral  = @(W,t) heaviside(1 - Omega_caoh2(W,t)) .* k_caoh2_T .* mineralmass(W) * molar_mass .* SSA_BET .* 86400 .* TDF_diss(W,t); % [mol day-1] overall rate of CaOH2 dissolution

elseif strcmp(feedstock_flag,'Na2CO3')

    R_mineral = @(W,t) mineral_in*(10^-3)*(10^3)*(1/molar_mass)*Flow_rate;                                      % [mol day-1] overall rate of Na2CO3 dissolution

elseif strcmp(feedstock_flag,'NaOH')

    R_mineral = @(W,t) mineral_in*(10^-3)*(10^3)*(1/molar_mass)*Flow_rate;                                      % [mol day-1] overall rate of NaOH dissolution

end

% ------- RATE OF NITIRIFICATION & DENITIRIFICATION -----------------------

R_nitrif = @(W,t) f_aer*k_nitrif.*(((NH41conc(W)*(10^6)*(10^-3)))/(((max(NH41conc(W),0)*(10^6)*(10^-3)))+(Ni_half_sat))).*((O2_conc)/((O2_conc)+(O2_half_sat))).*V1.*1E3.*1E-6.*(1/365)* (theta_nit^(T - 20)) * (1/(1+exp(-3.5*(pH_11(W,t)-5.5)))); % [mol day-1] Nitirification Rate (NH41conc is zero-gaurded with max(NH41conc(W),0) to avoid a potential negative steady state identified during code development)
R_denitr = @(W)   R_carbon.*((NO31conc(W)*(10^6)*(10^-3))./((max(NO31conc(W),0)*(10^6)*(10^-3)) + Dni_half_sat));                      % [mol day-1] Denitrification Rate (NO31conc is zero-gaurded with max(NO31conc(W),0) to avoid a potential negative steady state identified during code development)

R_NH4_org           = Norg_in.*(10^-3).*(1/14).*(10^3).*Flow_rate;          % [mol day-1] influent organic N converted into NH4
R_NH4_synthesis     = BOD_in.*Y_biomass.*N_org.*(10^3).*Flow_rate;          % [mol day-1] ammonia consumed for anabolism (biomass synthesis)

Max_Y = (Norg_in + (NH4_in*(10^-3)*(14)))*(1/14)*(10^-3)*(1/N_org)/BOD_in;    % [dimensionless] Theoretical maximum achieveable Yeild given the TKN fed to process and N content of biomass

NH4_warning = false;
if (F_in_NH4 + R_NH4_org - R_NH4_synthesis) >= 0                            % if statement: guards against the total net source of ammonia going negative
   R_NH4_generated = R_NH4_org - R_NH4_synthesis;                           % [mol day-1] net ammonia generated considering remineralization of influent organic matter and ammonia uptake for biomass synthesis
else
   R_NH4_generated = -F_in_NH4;                                             % [mol day-1] net ammonia generated considering remineralization of influent organic matter and ammonia uptake for biomass synthesis
   NH4_warning = true;
   TNK_in_required = BOD_in.*Y_biomass.*(1/113).*(14).*(10^3);              % [mg N L-1] concentration of TKN, i.e. organic N + NH4 N, required in influent to meet the biomass growth rate prescribed by BOD_in and Y
end

% ------- WARNING BLOCK ---------------------------------------------------

if NH4_in > ALK_in;
warning(['Influent [NH4] is greater than influent alkalinity, which' ...
    ' can lead to negative alkalinity following complete nitification' ...
    ' and dentirification'])
end


if exist('NH4_warning', 'var') && NH4_warning

   msg = sprintf(['Insufficent TKN to support microbial anabolism, given ' ...
       'the chosen values for BOD_in and Y. Model defualting to all supplied N' ...
       ' consumed by microbes. Increase NH4_in or Norg_in to supply ' ...
       'sufficent N to meet requirements currently prescribed by BOD_in' ...
       ' and Y.\n\nCurrent TKN supplied (NH4_in + Norg_in): %.2f mg N L-1' ...
       '\n\nCurrent TKN required (BOD_in*Y*(14/113)*(10^3)): %.2f mg N L-1'] ...
       ,(NH4_in*(10^-3)*14 + Norg_in),TNK_in_required);

   warning(msg) 

end

% ------- DEFINING SYSTEM OF ODES -----------------------------------------

dDIC1dt     = @(t,W)  F_in_DIC      - F_out_DIC(W,t)        + stoich_dic*R_mineral(W,t)     + R_carbon      - R_gas_exchange(W,t);  % [mol day-1] rate of change of total DIC WRT time 
dTA1dt      = @(t,W)  F_in_ALK      - F_out_ALK(W,t)        + stoich_alk.*R_mineral(W,t)    + R_denitr(W)   - 2*R_nitrif(W,t) + R_NH4_generated;      % [eq day-1] rate of change of total TA WRT time 
dmineral1dt = @(t,W)  F_in_mineral  - F_out_mineral(W,t)    - R_mineral(W,t) ;                                                      % [mol day-1] rate of change of total mineral WRT time 
dCa1dt      = @(t,W)  F_in_Ca       - F_out_Ca(W,t)         + stoich_ca*R_mineral(W,t);                                             % [mol day-1] rate of change of total calcium WRT time 
dMg1dt      = @(t,W)  F_in_Mg       - F_out_Mg(W,t)         + stoich_mg*R_mineral(W,t);                                             % [mol day-1] rate of change of total magnesium WRT time  
dNH41dt     = @(t,W)  F_in_NH4      - F_out_NH4(W,t)        - R_nitrif(W,t)                 + R_NH4_generated ;                     % [mol day-1] rate of change of total NH4 WRT time  
dNO31dt     = @(t,W)  F_in_NO3      - F_out_NO3(W,t)        + R_nitrif(W,t)                 - R_denitr(W);                          % [mol day-1] rate of change of total NO3 WRT time  

dWdt    = @(t,W) [dDIC1dt(t,W) dTA1dt(t,W) dmineral1dt(t,W) dCa1dt(t,W) dMg1dt(t,W) dNH41dt(t,W) dNO31dt(t,W)]' ;   % vector valued function of ODEs

%% ------ PSD AUGMENTATION BLOCK ------------------------------------------

% ------- CHECK IF MINERAL IS PRESENT  ------------------------------------

if (mineral_in == 0) && (strcmp(psd_flag,'scm_psd')) ;
    psd_flag = 'none';
    warning(['mineral_in is set to zero, but psd_flag is specifed as "scm_psd". Defaluting to psd_flag = "none".'])
end

% ------- CHECK IF PSD IS ACTIVATED & IF FEEDSTOCK IS KINETIC  ------------

if strcmp(psd_flag,'scm_psd')

if ~(strcmp(feedstock_flag,'Calcite') || strcmp(feedstock_flag,'Brucite') || strcmp(feedstock_flag,'CaOH2_kinetic'))
    error(['psd_flag = ''scm_psd'' is only supported for Calcite, Brucite and CaOH2_kinetic. ', ...
           'Feedstock ''',feedstock_flag,''' dissolves instantaneously; set psd_flag = ''none''.']);
end

% ------- PSD INPUT PARAMETERS  -------------------------------------------

psd_name = 'PSD';                                                           % name of PSD file
r_cut_um = 70;                                                              % [um] largest radius considered in the PSD
r_min  = 0.24e-6;                                                           % [m] smallest radius considered in the PSD

% ------- PSD DISCRETIZATION ----------------------------------------------

nbins  = 50;                                                                % [dimensionless] number of bins used to discretize PSD
r_cut  = r_cut_um*1e-6;                                                     % [m] truncation radius
edges  = logspace(log10(r_min), log10(r_cut), nbins+1).';                   % [m] geometric bin edges , column
rc     = sqrt(edges(1:end-1) .* edges(2:end));                              % [m] geometric bin-centre radii
drv    = diff(edges);                                                       % [m] physical bin widths, non-uniform due to log-nature
vp = (4/3)*pi*rc.^3;                                                        % [m3] volume for a particle in each bin
mp = vp ./ molar_vol;                                                       % [mol] mass for a particle in each bin 
ap = 4*pi*rc.^2;                                                            % [m2] surface area for a particle in each bin

% ------- EMPIRACLE PSD FEED CALCULATIONS ---------------------------------

wState = warning('off', 'MATLAB:table:ModifiedAndSavedVarnames');           % turn off warning about modifying variable names
psdT = readtable(psd_name);                                                 % read table of empiracle PSD data
Dd = psdT{:,1};                                                             % [um] bin center diameters
Fp = psdT{:,3};                                                             % [%] percent of mass passing respecitve diameter
[Dd, si] = sort(Dd);  Fp = Fp(si);                                          % sort by increasing diameter
F_emp  = min(1, max(0, interp1(Dd, Fp, 2e6*edges, 'pchip','extrap')/100));  % [mass fraction] cumulative distribution function representing mass fraction passing at each bin edge
w_feed = diff(F_emp);  w_feed = w_feed/sum(w_feed);  w_prec = w_feed;       % [mass fraction] mass fraction of material in each bin, for the feed material and for precipitated material

SSA_geo = sum((w_feed.*(1/(molar_mass))./mp).*ap);                      % [m2 g-1] geometric specific surface area
roughness = SSA_BET/SSA_geo;                                                % [dimensionless] relative roughness factor for BET vs GEO specific surface area

% ------- WAS PARTICLE WASHOUT RATE CALCULATION ---------------------------

eta_WAS = (1/V1)*ratio_WAS_solids*Flow_rate*frac_WAS_flow;               % [day-1] fraction of particles lost in WAS 

% ------- EFFECTIVE DISSOLUTION RATE CALCULATION --------------------------

if strcmp(feedstock_flag,'Calcite')

    keff  = @(W,t) k_calcite_T .* 86400 .* roughness ...                     % [mol m2 day-1] effective dissolution rate, accounting for thermodynamic limitations
     .* (max(TDF_diss(W,t),0).^n_calcite_diss); 

elseif strcmp(feedstock_flag,'Brucite')

    keff  = @(W,t) k_brucite_diss(pH_11(W,t),T).*86400.*roughness ...       % [mol m2 day-1] effective dissolution rate, accounting for thermodynamic limitations
                   .* (max(TDF_diss(W,t),0).^n_diss_brucite);        

elseif strcmp(feedstock_flag,'CaOH2_kinetic')

    keff  = @(W,t) k_caoh2_T .* 86400 .*roughness ...                         % [mol m2 day-1] effective dissolution rate, accounting for thermodynamic limitations
                   .* (max(TDF_diss(W,t),0));       
end

drdt    = @(W,t) -keff(W,t).*molar_vol;                                     % [m day-1] rate of change of radius WRT time

% ------- PRECOMPUTED CONSTANT VECTORS ------------------------------------

Sdose   = F_in_mineral .* w_feed ./ mp;                                     % [particles day-1] particle dosing rate for each bin
wpm     = w_prec ./ mp;                                                     % [particles] precipitate PSD

% ---- CALCULATION OF PSD DISSOLUTION FLUX --------------------------------

dN_shrink = @(W,t) drdt(W,t) .* ( W(8:end)./drv - [W(9:end)./drv(2:end); 0] ); % [particles day-1] particle loss rate due to shrinkage for each bin
F_diss_cons = @(W,t) -sum( mp .* dN_shrink(W,t) );                             % [mol day-1] conservative dissolution flux derived directly from change in PSD mass
F_diss_SA   = @(W,t)  keff(W,t) .* sum( ap .* W(8:end) );                      % [mol day-1] less conservative (2nd moment) dissolution flux derived from PSD surface area

% ---- CALCULATION OF PSD PRECIPITATION FLUX ------------------------------

if strcmp(feedstock_flag,'Calcite')
    F_prec_mass = @(W,t)  k_calcite_prec .* max(TDF_prec(W,t),0).^n_calcite_prec .* V1; % [mol day-1] calcite precipitation flux
elseif strcmp(feedstock_flag,'Brucite') | strcmp(feedstock_flag,'CaOH2_kinetic')                                                
    F_prec_mass = @(W,t)  0;                                                            % [mol day-1] brucite/CaOH2 precipitation flux
end

% ---- FLAG WHICH DISSOLUTION FLUX DRIVES THE CHEMISTRY -------------------

flux_mode = 'conservative';
if strcmp(flux_mode,'surface_area'); F_diss = F_diss_SA; else; F_diss = F_diss_cons; end

F_mineral_psd = @(W,t)  F_diss(W,t) - F_prec_mass(W,t);                     % [mol day-1] net rate of mineral dissolution and precipitation

% - DEFINING AUGMENTED SYSTEM OF ODES W/ PSD FUNCTIONALITY (7+nbins ODEs) -

dDIC_aug     = @(t,W)  F_in_DIC     - F_out_DIC(W,t)     + R_carbon - R_gas_exchange(W,t) + stoich_dic*F_mineral_psd(W,t);   % [mol day-1] rate of change of total DIC WRT time 
dTA_aug      = @(t,W)  F_in_ALK     - F_out_ALK(W,t)     + stoich_alk.*F_mineral_psd(W,t)+ R_denitr(W) - 2*R_nitrif(W,t) + R_NH4_generated;    % [eq day-1] rate of change of total TA WRT time 
dmineral_aug = @(t,W)  F_in_mineral - F_out_mineral(W,t) - F_mineral_psd(W,t);                                               % [mol day-1] rate of change of total mineral WRT time 
dCa_aug      = @(t,W)  F_in_Ca      - F_out_Ca(W,t)      + stoich_ca*F_mineral_psd(W,t);                                     % [mol day-1] rate of change of total Ca WRT time
dMg_aug      = @(t,W)  F_in_Mg      - F_out_Mg(W,t)      + stoich_mg*F_mineral_psd(W,t);                                     % [mol day-1] rate of change of total Mg WRT time
dNH4_aug     = @(t,W)  F_in_NH4     - F_out_NH4(W,t)     + R_NH4_generated - R_nitrif(W,t);                                  % [mol day-1] rate of change of total NH4/NH4 WRT time  
dNO3_aug     = @(t,W)  F_in_NO3     - F_out_NO3(W,t)     + R_nitrif(W,t) - R_denitr(W);                                      % [mol day-1] rate of change of total NO3 WRT time  
dN_aug       = @(t,W)  Sdose + F_prec_mass(W,t).*wpm - eta_WAS.*W(8:end) + dN_shrink(W,t);                                % [particles day-1] rate of change of number of particles in each bin WRT time

dWdt_aug = @(t,W)  [ dDIC_aug(t,W); dTA_aug(t,W); dmineral_aug(t,W); dCa_aug(t,W); dMg_aug(t,W); dNH4_aug(t,W); dNO3_aug(t,W); dN_aug(t,W) ]; % vector valued function of ODEs and descretized PDE

% ------- AUGMENTED INITIAL CONDITIONS FOR PSD ----------------------------

N0       = (mineral10 .* w_feed) ./ mp;                                     % [particles] particle count per bin at initial condition
W0_aug   = [W0; N0];                                                        % vector of initial conditions

end

%% ------- SOLVE SYSTEM ---------------------------------------------------

% -------- SET THE SYSTEM OF ODEs AND IC's TO USE IN SOLUTION -------------

if strcmp(psd_flag,'scm_psd')
    dWdt_use = dWdt_aug;   W0_use = W0_aug;                                     
else
    dWdt_use = dWdt;       W0_use = W0;
end

% ------- EXECUTE SOLUTION ------------------------------------------------

if strcmp(run_flag,'steady_state')                                          % if statement to determine how the model is run: steady state or time integraded                                   

    if strcmp(psd_flag,'scm_psd')                                           % if statement to determine how to scale the steady-state system of equations and to determine the initial guess for the solver, depending on whether PSD functinoality is activated

        Sdose_floor = max(Sdose) * 1e-6; 
        scaleW = [ max(F_in_DIC,1);
                   max(F_in_ALK,1);
                   max(F_in_mineral,1);
                   max(F_in_Ca,1);
                   max(F_in_Mg,1);
                   max(F_in_NH4,1);
                   max(F_in_NO3,1);
                   max(Sdose, Sdose_floor) ];   

        tmax_seed  = 1/eta_WAS*6;                                        % [days] seed integration time span - 6 time constants to approach steady state
        opts_seed  = odeset('MaxStep',0.5,'RelTol',1e-5,'AbsTol',1e-8);
        [TTT,Y_seed] = ode15s(dWdt_use,[0 tmax_seed],W0_use,opts_seed);
        W_guess    = Y_seed(end,:)';

    else

        scaleW = [1,1,1,1,1,1,1]';
        if exist('W_warm','var') && numel(W_warm) == numel(W0); W_guess = max(W_warm,0); else; W_guess = W0; end   % warm start from the previous dose's steady state (set by the wrapper), else cold start
        
    end

    dWdt_ss = @(W) dWdt_use(0,W) ./ scaleW;                                 % define the steady state function (scaled), here for t = 0                    

    opts = optimoptions('fsolve', ...                                       % set options for fsolve
            'Display','none', ...
            'Algorithm','trust-region', ...                     
            'MaxFunctionEvaluations',1e6, ...
            'MaxIterations',2000, ...
            'FunctionTolerance',1e-10, ...
            'StepTolerance',1e-12);

    [W_ss,fval,exitflag,output_message] = fsolve(dWdt_ss,W_guess,opts);     % run fsolve to find steady state

    solver = 'fsolve';
    
    if strcmp(psd_flag,'none')
        res_tol     = 10^-3 * 10^-3 * Flow_rate;                                % tolerance for residuals for a solution to pass
        zero_thresh = 10^-3 * 10^-3 * V1;                                       % tolerance for a solution to be considered functionally zero
        is_root = all(abs(fval) < res_tol);                                     % logical for whether the solution is a real root
        neg_state = any(W_ss<0 & abs(W_ss)>zero_thresh);                        % logical for whether any of the state variables are negative at the root
        at_zero = W_ss <= zero_thresh;                                          % logical for whether each entry in the vector of steady-state solutions is functionally zero
        bad_bound = any(at_zero & (abs(fval) > res_tol));                       % logical for whether any residual is above the residual tolerance AND any corresponding entry in the vector of steady-state solutions is at zero, indicating the lsqnonlin solver hit up against the bound preventing the solution from going negative
    elseif strcmp(psd_flag,'scm_psd')
        res_tol_chem = 1;
        res_tol_psd  = 1;
        res_tol     = [ones(7,1)*res_tol_chem;ones(nbins,1)*res_tol_psd];       % tolerance for residuals for a solution to pass
        zero_thresh = 10^-6;                                                    % tolerance for a solution to be considered functionally zero
        is_root = all(abs(fval) < res_tol);                                     % logical for whether the solution is a real root
        neg_state = any(W_ss<0 & abs(W_ss)>zero_thresh);                        % logical for whether any of the state variables are negative at the root
        at_zero = W_ss <= zero_thresh;                                          % logical for whether each entry in the vector of steady-state solutions is functionally zero
        bad_bound = any(at_zero & (abs(fval) > res_tol));                       % logical for whether any residual is above the residual tolerance AND any corresponding entry in the vector of steady-state solutions is at zero, indicating the lsqnonlin solver hit up against the bound preventing the solution from going negative
    end

    if neg_state | ~is_root;       % if fsolve finds a negative root OR does not find a root at all

    opts = optimoptions('lsqnonlin', ...                                      
            'Display','none', ...                   
            'MaxFunctionEvaluations',1e6, ...
            'MaxIterations',2000, ...
            'FunctionTolerance',1e-10, ...
            'StepTolerance',1e-12);

    [W_ss, resnorm, fval, exitflag, output_message] = lsqnonlin(dWdt_ss, W_guess, zeros(size(W_guess)), inf(size(W_guess)), opts);     % run lsqnonlin to find steady state  

    solver = 'lsqnonlin';

    end

    if strcmp(psd_flag,'none')
        res_tol     = 10^-3 * 10^-3 * Flow_rate;                                % tolerance for residuals for a solution to pass
        zero_thresh = 10^-3 * 10^-3 * V1;                                       % tolerance for a solution to be considered functionally zero
        is_root = all(abs(fval) < res_tol);                                     % logical for whether the solution is a real root
        neg_state = any(W_ss<0 & abs(W_ss)>zero_thresh);                        % logical for whether any of the state variables are negative at the root
        at_zero = W_ss <= zero_thresh;                                          % logical for whether each entry in the vector of steady-state solutions is functionally zero
        bad_bound = any(at_zero & (abs(fval) > res_tol));                       % logical for whether any residual is above the residual tolerance AND any corresponding entry in the vector of steady-state solutions is at zero, indicating the lsqnonlin solver hit up against the bound preventing the solution from going negative
    elseif strcmp(psd_flag,'scm_psd')
        res_tol_chem = 1;
        res_tol_psd  = 1;
        res_tol     = [ones(7,1)*res_tol_chem;ones(nbins,1)*res_tol_psd];       % tolerance for residuals for a solution to pass
        zero_thresh = 10^-6;                                                    % tolerance for a solution to be considered functionally zero
        is_root = all(abs(fval) < res_tol);                                     % logical for whether the solution is a real root
        neg_state = any(W_ss<0 & abs(W_ss)>zero_thresh);                        % logical for whether any of the state variables are negative at the root
        at_zero = W_ss <= zero_thresh;                                          % logical for whether each entry in the vector of steady-state solutions is functionally zero
        bad_bound = any(at_zero & (abs(fval) > res_tol));                       % logical for whether any residual is above the residual tolerance AND any corresponding entry in the vector of steady-state solutions is at zero, indicating the lsqnonlin solver hit up against the bound preventing the solution from going negative
    end
        

elseif strcmp(run_flag,'time_integrate')        

    options = odeset('MaxStep',maxstep);                                    % set options for the numerical integration
    
    [TT,Y]   = ode15s(dWdt_use,[t0 tmax],W0_use,options);                   % call the stiff ODE solver                         

end                                               

%% ------- PROCESS RESULTS ------------------------------------------------

if  strcmp(run_flag,'time_integrate')

% ------- POST INTEGRATION CALCULATIONS -----------------------------------

    RES_DIC   = (Y(:,1).*1E6.*1E-3)./V1;                                      % [umol L-1]
    RES_TA   = (Y(:,2).*1E6.*1E-3)./V1;                                       % [ueq L-1]
    RES_Mineral = Y(:,3);                                                     % [mol] 
    RES_Ca   = (Y(:,4).*1E6.*1E-3)./V1;                                       % [umol L-1]
    RES_Mg   = (Y(:,5).*1E6.*1E-3)./V1;                                       % [umol L-1]  
    RES_NH4   = (Y(:,6).*1E6.*1E-3)./V1;                                      % [umol L-1]
    RES_NO3   = (Y(:,7).*1E6.*1E-3)./V1;                                      % [umol L-1] 

    RES_CO3 = nan(size(TT,1),1);                                            
    RES_pH = nan(size(TT,1),1);
    RES_OMEGA_Calcite = nan(size(TT,1),1);
    RES_H2CO3 = nan(size(TT,1),1);
    RES_PCO2 = nan(size(TT,1),1);

    for z=1:size(TT,1)                                                      % post calculations using model results
    
       RES_CO3(z)           = CO3_conc(Y(z,:),TT(z));                       % [umol L-1]
       RES_pH(z)            = pH_1(RES_TA(z),RES_DIC(z),T,S);               % [dimensionless]
       RES_OMEGA_Calcite(z) = Omega_calcite(Y(z,:),TT(z));                  % [dimensionless]
       RES_H2CO3(z)         = H2CO3_11(Y(z,:));                             % [umol L-1]
       RES_PCO2(z)          = RES_H2CO3(z)./Kh;                             % [uatm]

    end

% ------- PLOT INTEGRATION RESULTS ----------------------------------------

    % linewidth = 2;
    % Fontsize = 12;
    % 
    % tiledlayout(6,2)
    % 
    % % DIC
    % 
    % nexttile;
    % plot(TT,RES_DIC,'lineWidth',linewidth);
    % set(gca, 'FontName', 'Arial','FontSize', Fontsize,'lineWidth',linewidth);
    % ylabel ({'[DIC]','(\mumol L^-^1)'});
    % % set(gca,'XScale','Log')
    % ylim([0 6000])
    % ylim([min(RES_DIC)*0.5 max(RES_DIC)*1.2])
    % 
    % % ALK
    % 
    % nexttile;
    % plot(TT,RES_TA,'lineWidth',linewidth);
    % set(gca, 'FontName', 'Arial','FontSize', Fontsize,'lineWidth',linewidth);
    % ylabel ({'[ALK]','(\mueq L^-^1)'} );
    % % set(gca,'XScale','Log')
    % ylim([min(RES_TA)*0.5 max(RES_TA)*1.2])
    % 
    % % pH
    % 
    % nexttile;
    % plot(TT,RES_pH','lineWidth',linewidth);
    % set(gca, 'FontName', 'Arial','FontSize', Fontsize,'lineWidth',linewidth);
    % ylabel ('pH' );
    % % set(gca,'XScale','Log')
    % ylim([min(RES_pH)-0.25 max(RES_pH)+0.25])
    % % xlim([0 tmax])
    % 
    % % Omega 
    % 
    % nexttile;
    % plot(TT,RES_OMEGA_Calcite,'lineWidth',linewidth);
    % set(gca, 'FontName', 'Arial','FontSize', Fontsize,'lineWidth',linewidth);
    % ylabel ('\Omega_{Calcite}' );
    % % set(gca,'XScale','Log')
    % 
    % % Solid fraction 
    % 
    % nexttile;
    % plot(TT,molar_mass.*(RES_Mineral./V1),'lineWidth',linewidth);
    % set(gca, 'FontName', 'Arial','FontSize', Fontsize,'lineWidth',linewidth);
    % ylabel ({'[mineral]','(mg L^-^1)'} );
    % % set(gca,'XScale','Log')
    % 
    % % Calcium
    % 
    % nexttile;
    % plot(TT,RES_Ca,'lineWidth',linewidth);
    % set(gca, 'FontName', 'Arial','FontSize', Fontsize,'lineWidth',linewidth);
    % ylabel ({'[Ca]','(\mumol L^-^1)'});
    % xlabel ('time (days)');
    % % set(gca,'XScale','Log')
    % ylim([min(RES_Ca)*0.5 max(RES_Ca)*1.2])
    % 
    % % Magnesium
    % 
    % nexttile;
    % plot(TT,RES_Mg,'lineWidth',linewidth);
    % set(gca, 'FontName', 'Arial','FontSize', Fontsize,'lineWidth',linewidth);
    % ylabel ({'[Mg]','(\mumol L^-^1)'});
    % xlabel ('time (days)');
    % % set(gca,'XScale','Log')
    % ylim([min(RES_Mg)*0.5 max(RES_Mg)*1.2])
    % 
    % % NH4
    % 
    % nexttile;
    % plot(TT,RES_NH4*(10^-3)*14,'lineWidth',linewidth);
    % set(gca, 'FontName', 'Arial','FontSize', Fontsize,'lineWidth',linewidth);
    % ylabel ({'[NH4]','(mg N L^-^1)'});
    % xlabel ('time (days)');
    % % set(gca,'XScale','Log')
    % ylim([min(RES_NH4*(10^-3)*14)*0.5 max(RES_NH4*(10^-3)*14)*1.2])
    % 
    % % NO3
    % 
    % nexttile;
    % plot(TT,RES_NO3*(10^-3)*14,'lineWidth',linewidth);
    % set(gca, 'FontName', 'Arial','FontSize', Fontsize,'lineWidth',linewidth);
    % ylabel ({'[NO3]','(mg N L^-^1)'});
    % xlabel ('time (days)');
    % % set(gca,'XScale','Log')
    % ylim([min(RES_NO3*(10^-3)*14)*0.5 max(RES_NO3*(10^-3)*14)*1.2])
    % 
    % %CO2
    % 
    % nexttile;
    % plot(TT,RES_PCO2,'lineWidth',linewidth);
    % set(gca, 'FontName', 'Arial','FontSize', Fontsize,'lineWidth',linewidth);
    % ylabel ({'PCO_2','(\muatm)'} );
    % xlabel ('time (days)');
    % % set(gca,'XScale','Log')
    % ylim([min(RES_PCO2)*0.5 max(RES_PCO2)*1.2])
    % 
    % % --- Omega of the dosed feedstock: only for brucite / portlandite ---
    % if strcmp(feedstock_flag,'Brucite') || strcmp(feedstock_flag,'CaOH2')
    %     if strcmp(feedstock_flag,'Brucite')
    %         Omega_feed = Omega_brucite;  feed_label = '\Omega Brucite';
    %     else
    %         Omega_feed = Omega_caoh2;     feed_label = '\Omega Portlandite';
    %     end
    % 
    %     OMEGA_feed = zeros(size(TT,1),1);
    %     for z = 1:size(TT,1)
    %         OMEGA_feed(z) = Omega_feed(Y(z,:),TT(z));
    %     end
    % 
    %     nexttile;
    %     plot(TT,OMEGA_feed,'lineWidth',linewidth);
    %     set(gca,'FontName','Arial','FontSize',Fontsize,'lineWidth',linewidth);
    %     ylabel(feed_label); xlabel('time (days)');
    %     % yline(1,'--');   % optional: saturation reference
    % end
    % 
    % x0=10;
    % y0=10;
    % width=1200;
    % height=1000;
    % set(gcf,'position',[x0,y0,width,height])
    % % print(gcf, 'time_integration_results.svg', '-dsvg')

    if strcmp(psd_flag,'scm_psd')

        Nbins_cols = Y(:,8:end);  
        w_final = (Nbins_cols(end,:).*mp'./sum(Nbins_cols(end,:).*mp'))';

        % figure
        % plot(rc*(10^6),w_feed,"Marker","diamond")
        % hold on
        % % plot(rc*(10^6),(Nbins_cols(round(numel(TT)*0.05),:).*mp')./sum(Nbins_cols(round(numel(TT)*0.05),:).*mp'),"Marker","^")
        % % plot(rc*(10^6),(Nbins_cols(round(numel(TT)*0.1),:).*mp')./sum(Nbins_cols(round(numel(TT)*0.1),:).*mp'),"Marker",">")
        % % plot(rc*(10^6),(Nbins_cols(round(numel(TT)*0.5),:).*mp')./sum(Nbins_cols(round(numel(TT)*0.5),:).*mp'),"Marker","x")
        % plot(rc*(10^6),w_final,"Marker","o")
        % legend({'PSD_{feed}','PSD_{TF}'}) % ,'T0.05','T0.1','T0.5'
        % xlabel('radius (\mum)'); ylabel('mass fraction');
        % ax = gca;
        % set(ax,"XScale",'Log')
        % print(gcf, 'psd_through_time.svg', '-dsvg')
        
        ode_mass_end = RES_Mineral(end);
        psd_mass_end = sum(Nbins_cols(end,:).*mp');

        psd_ode_check_numer = abs(ode_mass_end - psd_mass_end);
        psd_ode_check_denom = (abs(psd_mass_end)+abs(ode_mass_end))/2;

        if psd_ode_check_denom > 0
            psd_close = (psd_ode_check_numer/psd_ode_check_denom)*100;
        else
            psd_close = 0;
        end

        SSA_pc = (sum((w_final.*(1/(molar_mass))./mp).*ap)*roughness)/(sum((w_feed.*(1/(molar_mass))./mp).*ap)*roughness)*100;

        disp(['PDE - ODE Mass Balance Closure -------- ',num2str(psd_close),' % difference'])
        disp(['SSA, percentage of initial ------------ ',num2str(SSA_pc),' %'])

    end

elseif strcmp(run_flag,'steady_state') 

% ----- CALCULATTE STEADY-STATE CHEMISTRY ---------------------------------

    DIC_ss = W_ss(1)*(1/V1)*(10^6)*(10^-3);                                 % [umol L-1]
    ALK_ss = W_ss(2)*(1/V1)*(10^6)*(10^-3);                                 % [ueq L-1]
    mineral_ss = W_ss(3)*(1/V1)*(10^-3);                                    % [mol L-1]
    Ca_ss = W_ss(4)*(1/V1)*(10^6)*(10^-3);                                  % [umol L-1]
    Mg_ss = W_ss(5)*(1/V1)*(10^6)*(10^-3);                                  % [umol L-1]
    NH4_ss = W_ss(6)*(1/V1)*(10^-3)*(14)*(10^3);                            % [mg N L-1]
    NO3_ss = W_ss(7)*(1/V1)*(10^-3)*(14)*(10^3);                            % [mg N L-1]

    pH_ss = pH_1(ALK_ss,DIC_ss,T,S);                                        % [dimensionless]
    PCO2_ss = h2co3_1(ALK_ss,DIC_ss,T,S)*(10^-6)*(1/Kh)*(10^6);             % [uatm]                               
    CO3_ss = CO3_conc(W_ss,0);                                              % [umol L-1]
    OMEGA_ss = ((W_ss(4)*(10^6)*(1/V1)*(10^-3))*CO3_ss*gamma_Ca*gamma_CO3)./Ksp_calcite; % [dimensionless]

    if mineral_in ~=0 ;
    fs_stock_loss_pct_SS = Flow_rate*frac_WAS_flow*ratio_WAS_solids*(W_ss(3)/V1) / (mineral_in*(10^-3)*(1/molar_mass)*(10^3)*Flow_rate) * 100; % [%]
    else
    fs_stock_loss_pct_SS = 0;
    end

% ----- EVALUATE STEADY-STATE MASS BALANCE --------------------------------

    if strcmp(feedstock_flag,'Na2CO3') | strcmp(feedstock_flag,'NaOH');

        moles_diss_aq = F_in_mineral;                                       % [mol day-1]

        moles_diss_sl = NaN;

    elseif strcmp(feedstock_flag,'Calcite') | strcmp(feedstock_flag,'CaOH2') | strcmp(feedstock_flag,'CaOH2_kinetic');

        net_Ca_flux = (W_ss(4)*(1/V1) - Ca_in*(10^-6)*(10^3))*Flow_rate;    % [mol day-1] 
        moles_diss_aq = net_Ca_flux./stoich_ca;                             % [mol day-1]

        F_out_min_ss  = F_out_mineral(W_ss,0);                              % [mol day-1]
        moles_diss_sl = F_in_mineral - F_out_min_ss;                        % [mol day-1]

    elseif strcmp(feedstock_flag,'Brucite');

        net_Mg_flux = (W_ss(5)*(1/V1) - Mg_in*(10^-6)*(10^3))*Flow_rate;    % [mol day-1]
        moles_diss_aq = net_Mg_flux./stoich_mg;                             % [mol day-1]

        F_out_min_ss  = F_out_mineral(W_ss,0);                              % [mol day-1]
        moles_diss_sl = F_in_mineral - F_out_min_ss;                        % [mol day-1]

    end

    mb_check_numer = abs(moles_diss_aq - moles_diss_sl);
    mb_check_denom = (abs(moles_diss_aq)+abs(moles_diss_sl))/2;

    if strcmp(feedstock_flag,'Na2CO3') | strcmp(feedstock_flag,'NaOH');
        mb_close = NaN;
    else
        if mb_check_denom ~= 0;
        mb_close = (mb_check_numer/mb_check_denom)*100;
        else
        mb_close = 0;
        end
    end

% ----- CALCULATE STEADY-STATE CDR AND LEAKAGE ----------------------------

    CDR_per_mole_pre_leakage = stoich_alk - stoich_dic;                     % [mol CDR mol feedstock-1]

    feedstock_DIC_ALK_ratio    = stoich_dic / stoich_alk;                   % [mol DIC mol ALK-1]
    stored_DIC_per_unit_ALK    = Leak_DIC_ALK_ratio - feedstock_DIC_ALK_ratio; % [mol DIC mol ALK-1]
    
    CDR_aq_pre_leak = CDR_per_mole_pre_leakage * moles_diss_aq * 44.01*(10^-6);         % [tonne CDR day-1]
    CDR_sl_pre_leak = CDR_per_mole_pre_leakage * moles_diss_sl * 44.01*(10^-6);         % [tonne CDR day-1]
    
    CDR_aq_post_leak = moles_diss_aq * stoich_alk * stored_DIC_per_unit_ALK * 44.01*(10^-6); % [tonne CDR day-1]
    CDR_sl_post_leak = moles_diss_sl * stoich_alk * stored_DIC_per_unit_ALK * 44.01*(10^-6); % [tonne CDR day-1]

% ----- DISPLAY RESULTS ---------------------------------------------------

    % disp(['======= Quality Control Checks ======== '])
    % disp(['QC Solver, solver used ---------------- ',solver])
    % disp(['QC Solver, real root ------------------ '+string(is_root)+' (true if real root, false if unconverged residuals)'])
    % disp(['QC Solver, bad bound ------------------ '+string(bad_bound)+' (true if any residual is unconverged and solution is near zero, false otherwise)'])  
    % disp(['QC Sl - Aq Mass Balance --------------- ',num2str(mb_close),' (% difference) (only pay attention for non-zero mineral dose)'])
    % disp([' '])
    % disp(['======= Steady-State Chemistry ======== '])
    % disp(['Steady-State Effluent [DIC] ----------- ',num2str(DIC_ss),' (umol L-1)'])
    % disp(['Steady-State Effluent [Alkalinity] ---- ',num2str(ALK_ss),' (ueq L-1)'])   
    % disp(['Steady-State Effluent [Ca] ------------ ',num2str(Ca_ss),' (umol L-1)'])
    % disp(['Steady-State Effluent [Mg] ------------ ',num2str(Mg_ss),' (umol L-1)'])
    % disp(['Steady-State Effluent [NH4] ----------- ',num2str(NH4_ss),' (mg N L-1)'])
    % disp(['Steady-State Effluent [NO3] ----------- ',num2str(NO3_ss),' (mg N L-1)'])
    % disp(['Steady-State Effluent PCO2 ------------ ',num2str(PCO2_ss),' (uatm)'])
    % disp(['Steady-State Effluent pH -------------- ',num2str(pH_ss)])
    % disp(['Steady-State Effluent Omega Calcite --- ',num2str(OMEGA_ss)])
    % disp(['Steady-State WAS [mineral] ------------ ',num2str(mineral_ss*ratio_WAS_solids*molar_mass*(10^-3)),' (mg L-1)'])
    % disp([' '])
    % disp(['======= Meta Analyses ================= '])
    % disp(['Steady-State Feedstock Loss ----------- ',num2str(fs_stock_loss_pct_SS),' (%)'])
    % disp(['Steady-State CDR Rate (pre-leakage) --- ',num2str(CDR_aq_pre_leak),' (tonne day-1)'])
    % disp(['Steady-State CDR Rate (post-leakage) -- ',num2str(CDR_aq_post_leak),' (tonne day-1)'])
    % disp([' '])


    if strcmp(psd_flag,'scm_psd')

        w_final = (W_ss(8:end).*mp)./sum(W_ss(8:end).*mp);

        % figure
        % plot(rc*(10^6),w_feed,"Marker","diamond")
        % hold on
        % plot(rc*(10^6),w_final,"Marker","o")
        % legend({'PSD_{feed}','TF - SS'})
        % xlabel('radius (\mum)'); ylabel('mass fraction');
        % title(['Feedstock PSD evolution: ',feedstock_flag]);
        % ax = gca;
        % set(ax,"XScale",'Log')
        
        ode_mass_end = W_ss(3);
        psd_mass_end = sum(W_ss(8:end).*mp);

        psd_ode_check_numer = abs(ode_mass_end - psd_mass_end);
        psd_ode_check_denom = (abs(psd_mass_end)+abs(ode_mass_end))/2;

        if psd_ode_check_denom ~= 0;
            psd_close = (psd_ode_check_numer/psd_ode_check_denom)*100;
        else
            psd_close = 0;
        end

        SSA_pc = (sum((w_final.*(1/(molar_mass))./mp).*ap)*roughness)/(sum((w_feed.*(1/(molar_mass))./mp).*ap)*roughness)*100;

        % disp(['======= Additional Analyses =========== '])
        % disp(['QC PDE - ODE Mass Balance Closure ----- ',num2str(psd_close),' (% difference)'])
        % disp(['SSA, percentage of initial ------------ ',num2str(SSA_pc),' (%)'])
        % disp([' '])
    end

end

      


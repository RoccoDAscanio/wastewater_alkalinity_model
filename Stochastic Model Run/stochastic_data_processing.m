%% Clear Workspace and Command Window

clc;
clear;


%% Import Results - NaOH

output1 = readtable('Output/results_NaOH_step40_loss15_pH8.5_omega10_run_1.xlsx');
output2 = readtable('Output/results_NaOH_step40_loss15_pH8.5_omega10_run_2.xlsx');
output3 = readtable('Output/results_NaOH_step40_loss15_pH8.5_omega10_run_3.xlsx');
output4 = readtable('Output/results_NaOH_step40_loss15_pH8.5_omega10_run_4.xlsx');
output5 = readtable('Output/results_NaOH_step40_loss15_pH8.5_omega10_run_5.xlsx');

output1.stochastic_run = ones(size(output1,1),1)*1;
output2.stochastic_run = ones(size(output2,1),1)*2;
output3.stochastic_run = ones(size(output3,1),1)*3;
output4.stochastic_run = ones(size(output4,1),1)*4;
output5.stochastic_run = ones(size(output5,1),1)*5;

output_NaOH = [output1;output2;output3;output4;output5];

clear output1 output2 output3 output4 output5 

%% Import Results - Na2CO3

output1 = readtable('Output/results_Na2CO3_step20_loss15_pH8.5_omega10_run_1.xlsx');
output2 = readtable('Output/results_Na2CO3_step20_loss15_pH8.5_omega10_run_2.xlsx');
output3 = readtable('Output/results_Na2CO3_step20_loss15_pH8.5_omega10_run_3.xlsx');
output4 = readtable('Output/results_Na2CO3_step20_loss15_pH8.5_omega10_run_4.xlsx');
output5 = readtable('Output/results_Na2CO3_step20_loss15_pH8.5_omega10_run_5.xlsx');

output1.stochastic_run = ones(size(output1,1),1)*1;
output2.stochastic_run = ones(size(output2,1),1)*2;
output3.stochastic_run = ones(size(output3,1),1)*3;
output4.stochastic_run = ones(size(output4,1),1)*4;
output5.stochastic_run = ones(size(output5,1),1)*5;

output_Na2CO3 = [output1;output2;output3;output4;output5];

clear output1 output2 output3 output4 output5 

%% Import Results - Ca(OH)2

output1 = readtable('Output/results_CaOH2_kinetic_step20_loss15_pH8.5_omega10_run_1.xlsx');
output2 = readtable('Output/results_CaOH2_kinetic_step20_loss15_pH8.5_omega10_run_2.xlsx');
output3 = readtable('Output/results_CaOH2_kinetic_step20_loss15_pH8.5_omega10_run_3.xlsx');
output4 = readtable('Output/results_CaOH2_kinetic_step20_loss15_pH8.5_omega10_run_4.xlsx');
output5 = readtable('Output/results_CaOH2_kinetic_step20_loss15_pH8.5_omega10_run_5.xlsx');

output1.stochastic_run = ones(size(output1,1),1)*1;
output2.stochastic_run = ones(size(output2,1),1)*2;
output3.stochastic_run = ones(size(output3,1),1)*3;
output4.stochastic_run = ones(size(output4,1),1)*4;
output5.stochastic_run = ones(size(output5,1),1)*5;

output_CaOH2 = [output1;output2;output3;output4;output5];

clear output1 output2 output3 output4 output5 

%% Import Results - Calcite

output1 = readtable('Output/results_Calcite_step15_loss15_pH8.5_omega10_run_1.xlsx');
output2 = readtable('Output/results_Calcite_step15_loss15_pH8.5_omega10_run_2.xlsx');
output3 = readtable('Output/results_Calcite_step15_loss15_pH8.5_omega10_run_3.xlsx');
output4 = readtable('Output/results_Calcite_step15_loss15_pH8.5_omega10_run_4.xlsx');
output5 = readtable('Output/results_Calcite_step15_loss15_pH8.5_omega10_run_5.xlsx');

output1.stochastic_run = ones(size(output1,1),1)*1;
output2.stochastic_run = ones(size(output2,1),1)*2;
output3.stochastic_run = ones(size(output3,1),1)*3;
output4.stochastic_run = ones(size(output4,1),1)*4;
output5.stochastic_run = ones(size(output5,1),1)*5;

output_calcite = [output1;output2;output3;output4;output5];

clear output1 output2 output3 output4 output5 

%% Import Results - Counterfactual

output1 = readtable('Output/results_counterfactual_step0_loss15_pH8.5_omega10_run_1.xlsx');
output2 = readtable('Output/results_counterfactual_step0_loss15_pH8.5_omega10_run_2.xlsx');
output3 = readtable('Output/results_counterfactual_step0_loss15_pH8.5_omega10_run_3.xlsx');
output4 = readtable('Output/results_counterfactual_step0_loss15_pH8.5_omega10_run_4.xlsx');
output5 = readtable('Output/results_counterfactual_step0_loss15_pH8.5_omega10_run_5.xlsx');

output1.stochastic_run = ones(size(output1,1),1)*1;
output2.stochastic_run = ones(size(output2,1),1)*2;
output3.stochastic_run = ones(size(output3,1),1)*3;
output4.stochastic_run = ones(size(output4,1),1)*4;
output5.stochastic_run = ones(size(output5,1),1)*5;

output_counterfactual = [output1;output2;output3;output4;output5];

clear output1 output2 output3 output4 output5


%% Remove non-zero dosing runs with high mass balance error

% NaOH

NaOH_init_MB_max = max(output_NaOH.QC_MB_closure_pct);
id_NaOH_bad = output_NaOH.nonzero_dose_found == true & output_NaOH.QC_MB_ok == false;

disp(['NaOH --- Bad MB: ',num2str(sum(id_NaOH_bad)),' --- of ',num2str(size(output_NaOH,1)),' plants'])

output_NaOH(id_NaOH_bad,:) = [];

NaOH_final_MB_max = max(output_NaOH.QC_MB_closure_pct);

disp(['NaOH --- Reduced to ',num2str(size(output_NaOH,1)),' Plants --- Previous worst MB: ',num2str(NaOH_init_MB_max),' --- Current worst MB: ',num2str(NaOH_final_MB_max)])

% Na2CO3

Na2CO3_init_MB_max = max(output_Na2CO3.QC_MB_closure_pct);
id_Na2CO3_bad = output_Na2CO3.nonzero_dose_found == true & output_Na2CO3.QC_MB_ok == false;

disp(['Na2CO3 --- Bad MB: ',num2str(sum(id_Na2CO3_bad)),' --- of ',num2str(size(output_Na2CO3,1)),' plants'])

output_Na2CO3(id_Na2CO3_bad,:) = [];

Na2CO3_final_MB_max = max(output_Na2CO3.QC_MB_closure_pct);

disp(['Na2CO3 --- Reduced to ',num2str(size(output_Na2CO3,1)),' Plants --- Previous worst MB: ',num2str(Na2CO3_init_MB_max),' --- Current worst MB: ',num2str(Na2CO3_final_MB_max)])

% CaOH2

CaOH2_init_MB_max = max(output_CaOH2.QC_MB_closure_pct);
id_CaOH2_bad = output_CaOH2.nonzero_dose_found == true & output_CaOH2.QC_MB_ok == false;

disp(['CaOH2 --- Bad MB: ',num2str(sum(id_CaOH2_bad)),' --- of ',num2str(size(output_CaOH2,1)),' plants'])

output_CaOH2(id_CaOH2_bad,:) = [];

CaOH2_final_MB_max = max(output_CaOH2.QC_MB_closure_pct);

disp(['CaOH2 --- Reduced to ',num2str(size(output_CaOH2,1)),' Plants --- Previous worst MB: ',num2str(CaOH2_init_MB_max),' --- Current worst MB: ',num2str(CaOH2_final_MB_max)])

% calcite

calcite_init_MB_max = max(output_calcite.QC_MB_closure_pct);
id_calcite_bad = output_calcite.nonzero_dose_found == true & output_calcite.QC_MB_ok == false;

disp(['calcite --- Bad MB: ',num2str(sum(id_calcite_bad)),' --- of ',num2str(size(output_calcite,1)),' plants'])

output_calcite(id_calcite_bad,:) = [];

calcite_final_MB_max = max(output_calcite.QC_MB_closure_pct);

disp(['calcite --- Reduced to ',num2str(size(output_calcite,1)),' Plants --- Previous worst MB: ',num2str(calcite_init_MB_max),' --- Current worst MB: ',num2str(calcite_final_MB_max)])



%% Mark facilites with no acceptable dose as zero CDR

id_NaOH_zero_cdr = output_NaOH.nonzero_dose_found == false & output_NaOH.flag_solver_failed == false & (output_NaOH.flag_loss_exceeded==true|output_NaOH.flag_pH_exceeded==true|output_NaOH.flag_omega_exceeded==true);
output_NaOH{id_NaOH_zero_cdr,"CDR_aqueous_tonne_day"} = 0;
output_NaOH{id_NaOH_zero_cdr,"CDR_post_leak_tonne_day"} = 0;
output_NaOH{id_NaOH_zero_cdr,"CDR_solid_tonne_day"} = 0;
output_NaOH{id_NaOH_zero_cdr,"final_dose_mgL"} = 0;

id_Na2CO3_zero_cdr = output_Na2CO3.nonzero_dose_found == false & output_Na2CO3.flag_solver_failed == false & (output_Na2CO3.flag_loss_exceeded==true|output_Na2CO3.flag_pH_exceeded==true|output_Na2CO3.flag_omega_exceeded==true);
output_Na2CO3{id_Na2CO3_zero_cdr,"CDR_aqueous_tonne_day"} = 0;
output_Na2CO3{id_Na2CO3_zero_cdr,"CDR_post_leak_tonne_day"} = 0;
output_Na2CO3{id_Na2CO3_zero_cdr,"CDR_solid_tonne_day"} = 0;
output_Na2CO3{id_Na2CO3_zero_cdr,"final_dose_mgL"} = 0;

id_CaOH2_zero_cdr = output_CaOH2.nonzero_dose_found == false & output_CaOH2.flag_solver_failed == false & (output_CaOH2.flag_loss_exceeded==true|output_CaOH2.flag_pH_exceeded==true|output_CaOH2.flag_omega_exceeded==true);
output_CaOH2{id_CaOH2_zero_cdr,"CDR_aqueous_tonne_day"} = 0;
output_CaOH2{id_CaOH2_zero_cdr,"CDR_post_leak_tonne_day"} = 0;
output_CaOH2{id_CaOH2_zero_cdr,"CDR_solid_tonne_day"} = 0;
output_CaOH2{id_CaOH2_zero_cdr,"final_dose_mgL"} = 0;

id_calcite_zero_cdr = output_calcite.nonzero_dose_found == false & output_calcite.flag_solver_failed == false & (output_calcite.flag_loss_exceeded==true|output_calcite.flag_pH_exceeded==true|output_calcite.flag_omega_exceeded==true);
output_calcite{id_calcite_zero_cdr,"CDR_aqueous_tonne_day"} = 0;
output_calcite{id_calcite_zero_cdr,"CDR_post_leak_tonne_day"} = 0;
output_calcite{id_calcite_zero_cdr,"CDR_solid_tonne_day"} = 0;
output_calcite{id_calcite_zero_cdr,"final_dose_mgL"} = 0;

%% Import Initial Input File

input = readtable("Input/stochastic_input.xlsx");

%% Compute some meta-data

output_NaOH.CDR_conc_aq  = (output_NaOH.CDR_post_leak_tonne_day*(10^6))  ./ (output_NaOH.in_Flow_MGD*(10^6)*(3.785)*(10^-3)); % [gCDR m-3]
output_Na2CO3.CDR_conc_aq  = (output_Na2CO3.CDR_post_leak_tonne_day*(10^6))  ./ (output_Na2CO3.in_Flow_MGD*(10^6)*(3.785)*(10^-3)); % [gCDR m-3]
output_CaOH2.CDR_conc_aq   = (output_CaOH2.CDR_post_leak_tonne_day*(10^6))   ./ (output_CaOH2.in_Flow_MGD*(10^6)*(3.785)*(10^-3)); % [gCDR m-3]
output_calcite.CDR_conc_aq = (output_calcite.CDR_post_leak_tonne_day*(10^6)) ./ (output_calcite.in_Flow_MGD*(10^6)*(3.785)*(10^-3)); % [gCDR m-3]

output_NaOH.Dose_Rate    = (output_NaOH.final_dose_mgL)    .* (output_NaOH.in_Flow_MGD*(10^6)*(3.785)*(10^-3)); % [g day-1]
output_Na2CO3.Dose_Rate  = (output_Na2CO3.final_dose_mgL)  .* (output_Na2CO3.in_Flow_MGD*(10^6)*(3.785)*(10^-3)); % [g day-1]
output_CaOH2.Dose_Rate   = (output_CaOH2.final_dose_mgL)   .* (output_CaOH2.in_Flow_MGD*(10^6)*(3.785)*(10^-3)); % [g day-1]
output_calcite.Dose_Rate = (output_calcite.final_dose_mgL) .* (output_calcite.in_Flow_MGD*(10^6)*(3.785)*(10^-3)); % [g day-1]

%% Compute some meta-data for NaOH (CDR rates, concentrations, pH increases vs counterfactual)

R_NaOH = struct;

R_NaOH.CDR_min = nan(size(input,1),1);
R_NaOH.CDR_max = nan(size(input,1),1);
R_NaOH.CDR_avg = nan(size(input,1),1);
R_NaOH.CDR_conc_min = nan(size(input,1),1);
R_NaOH.CDR_conc_max = nan(size(input,1),1);
R_NaOH.CDR_conc_avg = nan(size(input,1),1);
R_NaOH.pH_eff_avg = nan(size(input,1),1);
R_NaOH.CaCO3_ss_avg = nan(size(input,1),1);
R_NaOH.Ca_ss_avg = nan(size(input,1),1);
R_NaOH.ALK_ss_avg = nan(size(input,1),1);
R_NaOH.Dose_min = nan(size(input,1),1);
R_NaOH.Dose_max = nan(size(input,1),1);
R_NaOH.Dose_avg = nan(size(input,1),1);
R_NaOH.Dose_Rate_min = nan(size(input,1),1);
R_NaOH.Dose_Rate_max = nan(size(input,1),1);
R_NaOH.Dose_Rate_avg = nan(size(input,1),1);
R_NaOH.Feedstock_loss_avg = nan(size(input,1),1);
   R_NaOH.Omega_calcite_avg = nan(size(input,1),1);

for i = 1:size(input,1);

   id = input.UID(i);
   plant_table = output_NaOH(strcmp(output_NaOH.UID,id),:);
   try
   R_NaOH.CDR_min(i) = min(plant_table.CDR_post_leak_tonne_day);
   R_NaOH.CDR_max(i) = max(plant_table.CDR_post_leak_tonne_day);
   R_NaOH.CDR_avg(i) = mean(plant_table.CDR_post_leak_tonne_day);
   R_NaOH.CDR_conc_min(i) = min(plant_table.CDR_conc_aq);
   R_NaOH.CDR_conc_max(i) = max(plant_table.CDR_conc_aq);
   R_NaOH.CDR_conc_avg(i) = mean(plant_table.CDR_conc_aq);
   R_NaOH.pH_eff_avg(i) = mean(plant_table.pH_eff);
   R_NaOH.CaCO3_ss_avg(i) = mean(plant_table.Mineral_ss_mol_L);
   R_NaOH.Ca_ss_avg(i) = mean(plant_table.Ca_ss_umol_L);
   R_NaOH.ALK_ss_avg(i) = mean(plant_table.ALK_ss_ueq_L);
   R_NaOH.Dose_min(i) = min(plant_table.final_dose_mgL,[],"omitnan")*(10^-3)*(10^3);
   R_NaOH.Dose_max(i) = max(plant_table.final_dose_mgL,[],"omitnan")*(10^-3)*(10^3);
   R_NaOH.Dose_avg(i) = mean(plant_table.final_dose_mgL,"omitnan")*(10^-3)*(10^3);
   R_NaOH.Dose_Rate_min(i) = min(plant_table.Dose_Rate,[],"omitnan");
   R_NaOH.Dose_Rate_max(i) = max(plant_table.Dose_Rate,[],"omitnan");
   R_NaOH.Dose_Rate_avg(i) = mean(plant_table.Dose_Rate,"omitnan");
   R_NaOH.Feedstock_loss_avg(i) = mean(plant_table.Feedstock_loss_pct,'omitnan');
   R_NaOH.Omega_calcite_avg(i) = mean(plant_table.Omega_calcite,'omitnan');
   catch
   if size(plant_table,1) ==0;
   warning(['PLANT ',num2str(i),' FAILED - NO SUCCESSFUL MC RUNS'])
   else
   warning(['PLANT ',num2str(i),' FAILED - unknown reason'])
   end
   end
   clear plant_table
   disp(['PLANT ',num2str(i),' DONE'])

end


%% Compute some meta-data for Na2CO3 (CDR rates, concentrations, pH increases vs counterfactual)

R_Na2CO3 = struct;

R_Na2CO3.CDR_min = nan(size(input,1),1);
R_Na2CO3.CDR_max = nan(size(input,1),1);
R_Na2CO3.CDR_avg = nan(size(input,1),1);
R_Na2CO3.CDR_conc_min = nan(size(input,1),1);
R_Na2CO3.CDR_conc_max = nan(size(input,1),1);
R_Na2CO3.CDR_conc_avg = nan(size(input,1),1);
R_Na2CO3.pH_eff_avg = nan(size(input,1),1);
R_Na2CO3.CaCO3_ss_avg = nan(size(input,1),1);
R_Na2CO3.Ca_ss_avg = nan(size(input,1),1);
R_Na2CO3.ALK_ss_avg = nan(size(input,1),1);
R_Na2CO3.Dose_min = nan(size(input,1),1);
R_Na2CO3.Dose_max = nan(size(input,1),1);
R_Na2CO3.Dose_avg = nan(size(input,1),1);
R_Na2CO3.Dose_Rate_min = nan(size(input,1),1);
R_Na2CO3.Dose_Rate_max = nan(size(input,1),1);
R_Na2CO3.Dose_Rate_avg = nan(size(input,1),1);
R_Na2CO3.Feedstock_loss_avg = nan(size(input,1),1);
   R_Na2CO3.Omega_calcite_avg = nan(size(input,1),1);


for i = 1:size(input,1);

   id = input.UID(i);
   plant_table = output_Na2CO3(strcmp(output_Na2CO3.UID,id),:);
   try
   R_Na2CO3.CDR_min(i) = min(plant_table.CDR_post_leak_tonne_day);
   R_Na2CO3.CDR_max(i) = max(plant_table.CDR_post_leak_tonne_day);
   R_Na2CO3.CDR_avg(i) = mean(plant_table.CDR_post_leak_tonne_day);
   R_Na2CO3.CDR_conc_min(i) = min(plant_table.CDR_conc_aq);
   R_Na2CO3.CDR_conc_max(i) = max(plant_table.CDR_conc_aq);
   R_Na2CO3.CDR_conc_avg(i) = mean(plant_table.CDR_conc_aq);
   R_Na2CO3.pH_eff_avg(i) = mean(plant_table.pH_eff);
   R_Na2CO3.CaCO3_ss_avg(i) = mean(plant_table.Mineral_ss_mol_L);
   R_Na2CO3.Ca_ss_avg(i) = mean(plant_table.Ca_ss_umol_L);
   R_Na2CO3.ALK_ss_avg(i) = mean(plant_table.ALK_ss_ueq_L);
   R_Na2CO3.Dose_min(i) = min(plant_table.final_dose_mgL,[],"omitnan")*(10^-3)*(10^3);
   R_Na2CO3.Dose_max(i) = max(plant_table.final_dose_mgL,[],"omitnan")*(10^-3)*(10^3);
   R_Na2CO3.Dose_avg(i) = mean(plant_table.final_dose_mgL,"omitnan")*(10^-3)*(10^3);
   R_Na2CO3.Dose_Rate_min(i) = min(plant_table.Dose_Rate,[],"omitnan");
   R_Na2CO3.Dose_Rate_max(i) = max(plant_table.Dose_Rate,[],"omitnan");
   R_Na2CO3.Dose_Rate_avg(i) = mean(plant_table.Dose_Rate,"omitnan");
   R_Na2CO3.Feedstock_loss_avg(i) = mean(plant_table.Feedstock_loss_pct,'omitnan');
      R_Na2CO3.Omega_calcite_avg(i) = mean(plant_table.Omega_calcite,'omitnan');
   catch
   if size(plant_table,1) ==0;
   warning(['PLANT ',num2str(i),' FAILED - NO SUCCESSFUL MC RUNS'])
   else
   warning(['PLANT ',num2str(i),' FAILED - unknown reason'])
   end
   end
   clear plant_table
   disp(['PLANT ',num2str(i),' DONE'])

end

%% Compute some meta-data for CaOH2 (CDR rates, concentrations, pH increases vs counterfactual)

R_CaOH2 = struct;

R_CaOH2.CDR_min = nan(size(input,1),1);
R_CaOH2.CDR_max = nan(size(input,1),1);
R_CaOH2.CDR_avg = nan(size(input,1),1);
R_CaOH2.CDR_conc_min = nan(size(input,1),1);
R_CaOH2.CDR_conc_max = nan(size(input,1),1);
R_CaOH2.CDR_conc_avg = nan(size(input,1),1);
R_CaOH2.pH_eff_avg = nan(size(input,1),1);
R_CaOH2.CaCO3_ss_avg = nan(size(input,1),1);
R_CaOH2.Ca_ss_avg = nan(size(input,1),1);
R_CaOH2.ALK_ss_avg = nan(size(input,1),1);
R_CaOH2.Dose_min = nan(size(input,1),1);
R_CaOH2.Dose_max = nan(size(input,1),1);
R_CaOH2.Dose_avg = nan(size(input,1),1);
R_CaOH2.Dose_Rate_min = nan(size(input,1),1);
R_CaOH2.Dose_Rate_max = nan(size(input,1),1);
R_CaOH2.Dose_Rate_avg = nan(size(input,1),1);
R_CaOH2.Feedstock_loss_avg = nan(size(input,1),1);
   R_CaOH2.Omega_calcite_avg = nan(size(input,1),1);


for i = 1:size(input,1);

   id = input.UID(i);
   plant_table = output_CaOH2(strcmp(output_CaOH2.UID,id),:);
   try
   R_CaOH2.CDR_min(i) = min(plant_table.CDR_post_leak_tonne_day);
   R_CaOH2.CDR_max(i) = max(plant_table.CDR_post_leak_tonne_day);
   R_CaOH2.CDR_avg(i) = mean(plant_table.CDR_post_leak_tonne_day,'omitnan');
   R_CaOH2.CDR_conc_min(i) = min(plant_table.CDR_conc_aq);
   R_CaOH2.CDR_conc_max(i) = max(plant_table.CDR_conc_aq);
   R_CaOH2.CDR_conc_avg(i) = mean(plant_table.CDR_conc_aq,'omitnan');
   R_CaOH2.pH_eff_avg(i) = mean(plant_table.pH_eff,'omitnan');
   R_CaOH2.CaCO3_ss_avg(i) = mean(plant_table.Mineral_ss_mol_L);
   R_CaOH2.Ca_ss_avg(i) = mean(plant_table.Ca_ss_umol_L);
   R_CaOH2.ALK_ss_avg(i) = mean(plant_table.ALK_ss_ueq_L,'omitnan');
   R_CaOH2.Dose_min(i) = min(plant_table.final_dose_mgL,[],"omitnan")*(10^-3)*(10^3);
   R_CaOH2.Dose_max(i) = max(plant_table.final_dose_mgL,[],"omitnan")*(10^-3)*(10^3);
   R_CaOH2.Dose_avg(i) = mean(plant_table.final_dose_mgL,"omitnan")*(10^-3)*(10^3);
   R_CaOH2.Dose_Rate_min(i) = min(plant_table.Dose_Rate,[],"omitnan");
   R_CaOH2.Dose_Rate_max(i) = max(plant_table.Dose_Rate,[],"omitnan");
   R_CaOH2.Dose_Rate_avg(i) = mean(plant_table.Dose_Rate,"omitnan");
   R_CaOH2.Feedstock_loss_avg(i) = mean(plant_table.Feedstock_loss_pct,'omitnan');
      R_CaOH2.Omega_calcite_avg(i) = mean(plant_table.Omega_calcite,'omitnan');
   catch
   if size(plant_table,1) ==0;
   warning(['PLANT ',num2str(i),' FAILED - NO SUCCESSFUL MC RUNS'])
   else
   warning(['PLANT ',num2str(i),' FAILED - unknown reason'])
   end
   end
   clear plant_table
   disp(['PLANT ',num2str(i),' DONE'])

end

%% Compute some meta-data for calcite (CDR rates, concentrations, pH increases vs counterfactual)

R_calcite = struct;

R_calcite.CDR_min = nan(size(input,1),1);
R_calcite.CDR_max = nan(size(input,1),1);
R_calcite.CDR_avg = nan(size(input,1),1);
R_calcite.CDR_conc_min = nan(size(input,1),1);
R_calcite.CDR_conc_max = nan(size(input,1),1);
R_calcite.CDR_conc_avg = nan(size(input,1),1);
R_calcite.pH_eff_avg = nan(size(input,1),1);
R_calcite.CaCO3_ss_avg = nan(size(input,1),1);
R_calcite.Ca_ss_avg = nan(size(input,1),1);
R_calcite.ALK_ss_avg = nan(size(input,1),1);
R_calcite.Dose_min = nan(size(input,1),1);
R_calcite.Dose_max = nan(size(input,1),1);
R_calcite.Dose_avg = nan(size(input,1),1);
R_calcite.Dose_Rate_min = nan(size(input,1),1);
R_calcite.Dose_Rate_max = nan(size(input,1),1);
R_calcite.Dose_Rate_avg = nan(size(input,1),1);
R_calcite.Feedstock_loss_avg = nan(size(input,1),1);
   R_calcite.Omega_calcite_avg = nan(size(input,1),1);

for i = 1:size(input,1);

   id = input.UID(i);
   plant_table = output_calcite(strcmp(output_calcite.UID,id),:);
   try
   R_calcite.CDR_min(i) = min(plant_table.CDR_post_leak_tonne_day);
   R_calcite.CDR_max(i) = max(plant_table.CDR_post_leak_tonne_day);
   R_calcite.CDR_avg(i) = mean(plant_table.CDR_post_leak_tonne_day,'omitnan');
   R_calcite.CDR_conc_min(i) = min(plant_table.CDR_conc_aq);
   R_calcite.CDR_conc_max(i) = max(plant_table.CDR_conc_aq);
   R_calcite.CDR_conc_avg(i) = mean(plant_table.CDR_conc_aq,'omitnan');
   R_calcite.pH_eff_avg(i) = mean(plant_table.pH_eff,'omitnan');
   R_calcite.CaCO3_ss_avg(i) = mean(plant_table.Mineral_ss_mol_L);
   R_calcite.Ca_ss_avg(i) = mean(plant_table.Ca_ss_umol_L);
   R_calcite.ALK_ss_avg(i) = mean(plant_table.ALK_ss_ueq_L,'omitnan');
   R_calcite.Dose_min(i) = min(plant_table.final_dose_mgL,[],"omitnan")*(10^-3)*(10^3);
   R_calcite.Dose_max(i) = max(plant_table.final_dose_mgL,[],"omitnan")*(10^-3)*(10^3);
   R_calcite.Dose_avg(i) = mean(plant_table.final_dose_mgL,"omitnan")*(10^-3)*(10^3);
   R_calcite.Dose_Rate_min(i) = min(plant_table.Dose_Rate,[],"omitnan");
   R_calcite.Dose_Rate_max(i) = max(plant_table.Dose_Rate,[],"omitnan");
   R_calcite.Dose_Rate_avg(i) = mean(plant_table.Dose_Rate,"omitnan");
   R_calcite.Feedstock_loss_avg(i) = mean(plant_table.Feedstock_loss_pct,'omitnan');
      R_calcite.Omega_calcite_avg(i) = mean(plant_table.Omega_calcite,'omitnan');
   catch
   if size(plant_table,1) ==0;
   warning(['PLANT ',num2str(i),' FAILED - NO SUCCESSFUL MC RUNS'])
   else
   warning(['PLANT ',num2str(i),' FAILED - unknown reason'])
   end
   end
   clear plant_table
   disp(['PLANT ',num2str(i),' DONE'])

end

%% Compute some meta-data for counterfactual (average pH, alkalinity)

R_counterfactual = struct;

R_counterfactual.pH_eff_avg = nan(size(input,1),1);
R_counterfactual.Ca_ss_avg = nan(size(input,1),1);
R_counterfactual.ALK_ss_avg = nan(size(input,1),1);

for i = 1:size(input,1);

   id = input.UID(i);
   plant_table = output_counterfactual(strcmp(output_counterfactual.UID,id),:);
   try
   R_counterfactual.pH_eff_avg(i) = mean(plant_table.pH_eff);
   R_counterfactual.Ca_ss_avg(i) = mean(plant_table.Ca_ss_umol_L);
   R_counterfactual.ALK_ss_avg(i) = mean(plant_table.ALK_ss_ueq_L);
   catch
   if size(plant_table,1) ==0;
   warning(['PLANT ',num2str(i),' FAILED - NO SUCCESSFUL MC RUNS'])
   else
   warning(['PLANT ',num2str(i),' FAILED - unknown reason'])
   end
   end
   clear plant_table
   disp(['PLANT ',num2str(i),' DONE'])
end

%% Check that all outflows are fully equilibrated

disp(['Over ',num2str(size(output_NaOH.PCO2_eff_uatm,1)),' WRRF runs with NaOH dosing, min effluent PCO2 is: ',num2str(min(output_NaOH.PCO2_eff_uatm)),' uatm'])
disp(['Over ',num2str(size(output_Na2CO3.PCO2_eff_uatm,1)),' WRRF runs with Na2CO3 dosing, min effluent PCO2 is: ',num2str(min(output_Na2CO3.PCO2_eff_uatm)),' uatm'])
disp(['Over ',num2str(size(output_CaOH2.PCO2_eff_uatm,1)),' WRRF runs with Ca(OH)2 dosing, min effluent PCO2 is: ',num2str(min(output_CaOH2.PCO2_eff_uatm)),' uatm'])
disp(['Over ',num2str(size(output_calcite.PCO2_eff_uatm,1)),' WRRF runs with calcite dosing, min effluent PCO2 is: ',num2str(min(output_calcite.PCO2_eff_uatm)),' uatm'])

%% Check that all outflows are not supersatutrated

disp(['Over ',num2str(size(output_NaOH.Omega_calcite,1)),' WRRF runs with NaOH dosing, max effluent omega calcite is: ',num2str(max(output_NaOH.Omega_calcite)),''])
disp(['Over ',num2str(size(output_Na2CO3.Omega_calcite,1)),' WRRF runs with Na2CO3 dosing, max effluent omega calcite is: ',num2str(max(output_Na2CO3.Omega_calcite)),''])
disp(['Over ',num2str(size(output_CaOH2.Omega_calcite,1)),' WRRF runs with Ca(OH)2 dosing, max effluent omega calcite is: ',num2str(max(output_CaOH2.Omega_calcite)),''])
disp(['Over ',num2str(size(output_calcite.Omega_calcite,1)),' WRRF runs with calcite dosing, max effluent omega calcite is: ',num2str(max(output_calcite.Omega_calcite)),''])

%% Check if increases in alkalinity correspond to changes in dissolution

AA = (R_calcite.ALK_ss_avg - R_counterfactual.ALK_ss_avg);
BB = R_calcite.Dose_avg.*((100-R_calcite.Feedstock_loss_avg)/100)*(10^-3)*(1/100.0869)*2*(10^6);
CC = AA./BB*100;
disp(['Change in Effluent Alkalinity (Dosing - Baseline) / Expected Change in Alkalinity From Calcite: ',num2str(mean(CC,'omitnan')),' % (Averaged Over all WRRFs)'])

AA = (R_NaOH.ALK_ss_avg - R_counterfactual.ALK_ss_avg);
BB = R_NaOH.Dose_avg.*((100-R_NaOH.Feedstock_loss_avg)/100)*(10^-3)*(1/39.997)*1*(10^6);
CC = AA./BB*100;
disp(['Change in Effluent Alkalinity (Dosing - Baseline) / Expected Change in Alkalinity From NaOH: ',num2str(mean(CC,'omitnan')),' % (Averaged Over all WRRFs)'])

AA = (R_Na2CO3.ALK_ss_avg - R_counterfactual.ALK_ss_avg);
BB = R_Na2CO3.Dose_avg.*((100-R_Na2CO3.Feedstock_loss_avg)/100)*(10^-3)*(1/105.99)*2*(10^6);
CC = AA./BB*100;
disp(['Change in Effluent Alkalinity (Dosing - Baseline) / Expected Change in Alkalinity From Na2CO3: ',num2str(mean(CC,'omitnan')),' % (Averaged Over all WRRFs)'])

AA = (R_CaOH2.ALK_ss_avg - R_counterfactual.ALK_ss_avg);
BB = R_CaOH2.Dose_avg.*((100-R_CaOH2.Feedstock_loss_avg)/100)*(10^-3)*(1/74.09)*2*(10^6);
CC = AA./BB*100;
disp(['Change in Effluent Alkalinity (Dosing - Baseline) / Expected Change in Alkalinity From CaOH2: ',num2str(mean(CC,'omitnan')),' % (Averaged Over all WRRFs)'])



%% Averages

mean(R_calcite.pH_eff_avg)
mean(R_CaOH2.pH_eff_avg)
mean(R_Na2CO3.pH_eff_avg)
mean(R_NaOH.pH_eff_avg)

mean(R_calcite.ALK_ss_avg*(10^-6)*(1/2)*100.0869*(10^3))
mean(R_CaOH2.ALK_ss_avg*(10^-6)*(1/2)*100.0869*(10^3))
mean(R_Na2CO3.ALK_ss_avg*(10^-6)*(1/2)*100.0869*(10^3))
mean(R_NaOH.ALK_ss_avg*(10^-6)*(1/2)*100.0869*(10^3))

mean(R_calcite.Dose_avg)
mean(R_CaOH2.Dose_avg)
mean(R_Na2CO3.Dose_avg)
mean(R_NaOH.Dose_avg)

mean(R_calcite.Dose_avg*(1/100.0869)*2*(10^-3)*(1/2)*100.0869*(10^3))
mean(R_CaOH2.Dose_avg*(1/74.09)*2*(10^-3)*(1/2)*100.0869*(10^3))
mean(R_Na2CO3.Dose_avg*(1/105.99)*2*(10^-3)*(1/2)*100.0869*(10^3))
mean(R_NaOH.Dose_avg*(1/39.997)*1*(10^-3)*(1/2)*100.0869*(10^3))

mean(R_calcite.CDR_conc_avg)
mean(R_CaOH2.CDR_conc_avg)
mean(R_Na2CO3.CDR_conc_avg)
mean(R_NaOH.CDR_conc_avg)

mean(R_calcite.Feedstock_loss_avg)
mean(R_CaOH2.Feedstock_loss_avg)
mean(R_Na2CO3.Feedstock_loss_avg)
mean(R_NaOH.Feedstock_loss_avg)

mean(R_calcite.Feedstock_loss_avg)
mean(R_CaOH2.Feedstock_loss_avg)
mean(R_Na2CO3.Feedstock_loss_avg)
mean(R_NaOH.Feedstock_loss_avg)

mean((R_calcite.CDR_conc_avg*(10^-6))./(R_calcite.Dose_avg*(10^-6)))
mean((R_CaOH2.CDR_conc_avg*(10^-6))./(R_CaOH2.Dose_avg*(10^-6)))
mean((R_Na2CO3.CDR_conc_avg*(10^-6))./(R_Na2CO3.Dose_avg*(10^-6)))
mean((R_NaOH.CDR_conc_avg*(10^-6))./(R_NaOH.Dose_avg*(10^-6)))

%% LCA Results

R_NaOH.LCA_avg = 0.78;
R_NaOH.LCA_low = 0.31;
R_Na2CO3.LCA_avg = 0.67;
R_Na2CO3.LCA_low = 0.30;
R_CaOH2.LCA_avg = 1.2*(56.077/74.093);
R_CaOH2.LCA_low = 1.0*(56.077/74.093);
R_calcite.LCA_avg = (67.39+1.87)*(10^-3) ;
R_calcite.LCA_low = (13.69+1.87)*(10^-3);

US_WW_FLOW = sum(input.AverageDailyFlow*(10^6)*(10^-3)*365.25); % [m3 yr-1]

%% US Total Calculations - GROSS CDR

disp([' '])
disp(['Total US CDR - GROSS'])

R_NaOH.CDR_total_min = sum(R_NaOH.CDR_min,'omitnan')*365.25*(10^-6);
R_NaOH.CDR_total_max = sum(R_NaOH.CDR_max,'omitnan')*365.25*(10^-6);
R_NaOH.CDR_total_avg = sum(R_NaOH.CDR_avg,'omitnan')*365.25*(10^-6);
disp(['NaOH --- ',num2str(R_NaOH.CDR_total_avg),' (',num2str(R_NaOH.CDR_total_min),' - ',num2str(R_NaOH.CDR_total_max),') MT CDR YR-1 in USA'])

R_Na2CO3.CDR_total_min = sum(R_Na2CO3.CDR_min,'omitnan')*365.25*(10^-6);
R_Na2CO3.CDR_total_max = sum(R_Na2CO3.CDR_max,'omitnan')*365.25*(10^-6);
R_Na2CO3.CDR_total_avg = sum(R_Na2CO3.CDR_avg,'omitnan')*365.25*(10^-6);
disp(['Na2CO3 --- ',num2str(R_Na2CO3.CDR_total_avg),' (',num2str(R_Na2CO3.CDR_total_min),' - ',num2str(R_Na2CO3.CDR_total_max),') MT CDR YR-1 in USA'])

R_CaOH2.CDR_total_min = sum(R_CaOH2.CDR_min)*365.25*(10^-6);
R_CaOH2.CDR_total_max = sum(R_CaOH2.CDR_max)*365.25*(10^-6);
R_CaOH2.CDR_total_avg = sum(R_CaOH2.CDR_avg)*365.25*(10^-6);
disp(['CaOH2 --- ',num2str(R_CaOH2.CDR_total_avg),' (',num2str(R_CaOH2.CDR_total_min),' - ',num2str(R_CaOH2.CDR_total_max),') MT CDR YR-1 in USA'])

R_calcite.CDR_total_min = sum(R_calcite.CDR_min)*365.25*(10^-6);
R_calcite.CDR_total_max = sum(R_calcite.CDR_max)*365.25*(10^-6);
R_calcite.CDR_total_avg = sum(R_calcite.CDR_avg)*365.25*(10^-6);
disp(['calcite --- ',num2str(R_calcite.CDR_total_avg),' (',num2str(R_calcite.CDR_total_min),' - ',num2str(R_calcite.CDR_total_max),') MT CDR YR-1 in USA'])

%% Flow Normalized CDR - GROSS

disp([' '])
disp(['Flow Normalized CDR - GROSS'])

disp(['NaOH --- ',num2str(R_NaOH.CDR_total_avg*(10^6)*(10^6)*(1/US_WW_FLOW)),' (',num2str(R_NaOH.CDR_total_min*(10^6)*(10^6)*(1/US_WW_FLOW)),' - ',num2str(R_NaOH.CDR_total_max*(10^6)*(10^6)*(1/US_WW_FLOW)),') g m-3'])

disp(['Na2CO3 --- ',num2str(R_Na2CO3.CDR_total_avg*(10^6)*(10^6)*(1/US_WW_FLOW)),' (',num2str(R_Na2CO3.CDR_total_min*(10^6)*(10^6)*(1/US_WW_FLOW)),' - ',num2str(R_Na2CO3.CDR_total_max*(10^6)*(10^6)*(1/US_WW_FLOW)),') g m-3'])

disp(['CaOH2 --- ',num2str(R_CaOH2.CDR_total_avg*(10^6)*(10^6)*(1/US_WW_FLOW)),' (',num2str(R_CaOH2.CDR_total_min*(10^6)*(10^6)*(1/US_WW_FLOW)),' - ',num2str(R_CaOH2.CDR_total_max*(10^6)*(10^6)*(1/US_WW_FLOW)),') g m-3'])

disp(['calcite --- ',num2str(R_calcite.CDR_total_avg*(10^6)*(10^6)*(1/US_WW_FLOW)),' (',num2str(R_calcite.CDR_total_min*(10^6)*(10^6)*(1/US_WW_FLOW)),' - ',num2str(R_calcite.CDR_total_max*(10^6)*(10^6)*(1/US_WW_FLOW)),') g m-3'])

%% US Total Calculations - Feedstock Dose

disp([' '])
disp(['Total US DOSE'])

R_NaOH.Dose_total_min = sum(R_NaOH.Dose_Rate_min,'omitnan')*365.25*(10^-6)*(10^-6);
R_NaOH.Dose_total_max = sum(R_NaOH.Dose_Rate_max,'omitnan')*365.25*(10^-6)*(10^-6);
R_NaOH.Dose_total_avg = sum(R_NaOH.Dose_Rate_avg,'omitnan')*365.25*(10^-6)*(10^-6);
disp(['NaOH --- ',num2str(R_NaOH.Dose_total_avg),' (',num2str(R_NaOH.Dose_total_min),' - ',num2str(R_NaOH.Dose_total_max),') MT YR-1 in USA'])

R_Na2CO3.Dose_total_min = sum(R_Na2CO3.Dose_Rate_min,'omitnan')*365.25*(10^-6)*(10^-6);
R_Na2CO3.Dose_total_max = sum(R_Na2CO3.Dose_Rate_max,'omitnan')*365.25*(10^-6)*(10^-6);
R_Na2CO3.Dose_total_avg = sum(R_Na2CO3.Dose_Rate_avg,'omitnan')*365.25*(10^-6)*(10^-6);
disp(['Na2CO3 --- ',num2str(R_Na2CO3.Dose_total_avg),' (',num2str(R_Na2CO3.Dose_total_min),' - ',num2str(R_Na2CO3.Dose_total_max),') MT YR-1 in USA'])

R_CaOH2.Dose_total_min = sum(R_CaOH2.Dose_Rate_min,'omitnan')*365.25*(10^-6)*(10^-6);
R_CaOH2.Dose_total_max = sum(R_CaOH2.Dose_Rate_max,'omitnan')*365.25*(10^-6)*(10^-6);
R_CaOH2.Dose_total_avg = sum(R_CaOH2.Dose_Rate_avg,'omitnan')*365.25*(10^-6)*(10^-6);
disp(['CaOH2 --- ',num2str(R_CaOH2.Dose_total_avg),' (',num2str(R_CaOH2.Dose_total_min),' - ',num2str(R_CaOH2.Dose_total_max),') MT YR-1 in USA'])

R_calcite.Dose_total_min = sum(R_calcite.Dose_Rate_min,'omitnan')*365.25*(10^-6)*(10^-6);
R_calcite.Dose_total_max = sum(R_calcite.Dose_Rate_max,'omitnan')*365.25*(10^-6)*(10^-6);
R_calcite.Dose_total_avg = sum(R_calcite.Dose_Rate_avg,'omitnan')*365.25*(10^-6)*(10^-6);
disp(['calcite --- ',num2str(R_calcite.Dose_total_avg),' (',num2str(R_calcite.Dose_total_min),' - ',num2str(R_calcite.Dose_total_max),') MT YR-1 in USA'])

%% US Total Calculations - Representative Emissions

disp([' '])
disp(['Total US Representative Emissions'])

R_NaOH.Emissions_total_min = sum(R_NaOH.Dose_Rate_min,'omitnan')*365.25*(10^-6)*(10^-6)*R_NaOH.LCA_avg;
R_NaOH.Emissions_total_max = sum(R_NaOH.Dose_Rate_max,'omitnan')*365.25*(10^-6)*(10^-6)*R_NaOH.LCA_avg;
R_NaOH.Emissions_total_avg = sum(R_NaOH.Dose_Rate_avg,'omitnan')*365.25*(10^-6)*(10^-6)*R_NaOH.LCA_avg;
disp(['NaOH --- ',num2str(R_NaOH.Emissions_total_avg),' (',num2str(R_NaOH.Emissions_total_min),' - ',num2str(R_NaOH.Emissions_total_max),') MT YR-1 in USA'])

R_Na2CO3.Emissions_total_min = sum(R_Na2CO3.Dose_Rate_min,'omitnan')*365.25*(10^-6)*(10^-6)*R_Na2CO3.LCA_avg;
R_Na2CO3.Emissions_total_max = sum(R_Na2CO3.Dose_Rate_max,'omitnan')*365.25*(10^-6)*(10^-6)*R_Na2CO3.LCA_avg;
R_Na2CO3.Emissions_total_avg = sum(R_Na2CO3.Dose_Rate_avg,'omitnan')*365.25*(10^-6)*(10^-6)*R_Na2CO3.LCA_avg;
disp(['Na2CO3 --- ',num2str(R_Na2CO3.Emissions_total_avg),' (',num2str(R_Na2CO3.Emissions_total_min),' - ',num2str(R_Na2CO3.Emissions_total_max),') MT YR-1 in USA'])

R_CaOH2.Emissions_total_min = sum(R_CaOH2.Dose_Rate_min,'omitnan')*365.25*(10^-6)*(10^-6)*R_CaOH2.LCA_avg;
R_CaOH2.Emissions_total_max = sum(R_CaOH2.Dose_Rate_max,'omitnan')*365.25*(10^-6)*(10^-6)*R_CaOH2.LCA_avg;
R_CaOH2.Emissions_total_avg = sum(R_CaOH2.Dose_Rate_avg,'omitnan')*365.25*(10^-6)*(10^-6)*R_CaOH2.LCA_avg;
disp(['CaOH2 --- ',num2str(R_CaOH2.Emissions_total_avg),' (',num2str(R_CaOH2.Emissions_total_min),' - ',num2str(R_CaOH2.Emissions_total_max),') MT YR-1 in USA'])

R_calcite.Emissions_total_min = sum(R_calcite.Dose_Rate_min,'omitnan')*365.25*(10^-6)*(10^-6)*R_calcite.LCA_avg;
R_calcite.Emissions_total_max = sum(R_calcite.Dose_Rate_max,'omitnan')*365.25*(10^-6)*(10^-6)*R_calcite.LCA_avg;
R_calcite.Emissions_total_avg = sum(R_calcite.Dose_Rate_avg,'omitnan')*365.25*(10^-6)*(10^-6)*R_calcite.LCA_avg;
disp(['calcite --- ',num2str(R_calcite.Emissions_total_avg),' (',num2str(R_calcite.Emissions_total_min),' - ',num2str(R_calcite.Emissions_total_max),') MT YR-1 in USA'])

%% US Total Calculations - NET CDR Representative LCA

disp([' '])
disp(['Total US CDR - NET, Representative LCA'])

disp(['NaOH --- ',num2str(R_NaOH.CDR_total_avg-R_NaOH.Emissions_total_avg),' (',num2str(R_NaOH.CDR_total_min-R_NaOH.Emissions_total_min),' - ',num2str(R_NaOH.CDR_total_max-R_NaOH.Emissions_total_max),') MT CDR YR-1 in USA'])

disp(['Na2CO3 --- ',num2str(R_Na2CO3.CDR_total_avg-R_Na2CO3.Emissions_total_avg),' (',num2str(R_Na2CO3.CDR_total_min-R_Na2CO3.Emissions_total_min),' - ',num2str(R_Na2CO3.CDR_total_max-R_Na2CO3.Emissions_total_max),') MT CDR YR-1 in USA'])

disp(['CaOH2 --- ',num2str(R_CaOH2.CDR_total_avg-R_CaOH2.Emissions_total_avg),' (',num2str(R_CaOH2.CDR_total_min-R_CaOH2.Emissions_total_min),' - ',num2str(R_CaOH2.CDR_total_max-R_CaOH2.Emissions_total_max),') MT CDR YR-1 in USA'])

disp(['calcite --- ',num2str(R_calcite.CDR_total_avg-R_calcite.Emissions_total_avg),' (',num2str(R_calcite.CDR_total_min-R_calcite.Emissions_total_min),' - ',num2str(R_calcite.CDR_total_max-R_calcite.Emissions_total_max),') MT CDR YR-1 in USA'])

%% Flow Normalized CDR - NET CDR Representative LCA

disp([' '])
disp(['Flow Normalized CDR - NET, Representative LCA'])

R_NaOH.CDR_conc_avg_avglca = (R_NaOH.CDR_total_avg-R_NaOH.Emissions_total_avg)*(10^6)*(10^6)*(1/US_WW_FLOW);
R_NaOH.CDR_conc_min_avglca = (R_NaOH.CDR_total_min-R_NaOH.Emissions_total_min)*(10^6)*(10^6)*(1/US_WW_FLOW);
R_NaOH.CDR_conc_max_avglca = (R_NaOH.CDR_total_max-R_NaOH.Emissions_total_max)*(10^6)*(10^6)*(1/US_WW_FLOW);

disp(['NaOH --- ',num2str((R_NaOH.CDR_total_avg-R_NaOH.Emissions_total_avg)*(10^6)*(10^6)*(1/US_WW_FLOW)),' (',num2str((R_NaOH.CDR_total_min-R_NaOH.Emissions_total_min)*(10^6)*(10^6)*(1/US_WW_FLOW)),' - ',num2str((R_NaOH.CDR_total_max-R_NaOH.Emissions_total_max)*(10^6)*(10^6)*(1/US_WW_FLOW)),') g m-3'])

R_Na2CO3.CDR_conc_avg_avglca = (R_Na2CO3.CDR_total_avg-R_Na2CO3.Emissions_total_avg)*(10^6)*(10^6)*(1/US_WW_FLOW);
R_Na2CO3.CDR_conc_min_avglca = (R_Na2CO3.CDR_total_min-R_Na2CO3.Emissions_total_min)*(10^6)*(10^6)*(1/US_WW_FLOW);
R_Na2CO3.CDR_conc_max_avglca = (R_Na2CO3.CDR_total_max-R_Na2CO3.Emissions_total_max)*(10^6)*(10^6)*(1/US_WW_FLOW);

disp(['Na2CO3 --- ',num2str((R_Na2CO3.CDR_total_avg-R_Na2CO3.Emissions_total_avg)*(10^6)*(10^6)*(1/US_WW_FLOW)),' (',num2str((R_Na2CO3.CDR_total_min-R_Na2CO3.Emissions_total_min)*(10^6)*(10^6)*(1/US_WW_FLOW)),' - ',num2str((R_Na2CO3.CDR_total_max-R_Na2CO3.Emissions_total_max)*(10^6)*(10^6)*(1/US_WW_FLOW)),') g m-3'])

R_CaOH2.CDR_conc_avg_avglca = (R_CaOH2.CDR_total_avg-R_CaOH2.Emissions_total_avg)*(10^6)*(10^6)*(1/US_WW_FLOW);
R_CaOH2.CDR_conc_min_avglca = (R_CaOH2.CDR_total_min-R_CaOH2.Emissions_total_min)*(10^6)*(10^6)*(1/US_WW_FLOW);
R_CaOH2.CDR_conc_max_avglca = (R_CaOH2.CDR_total_max-R_CaOH2.Emissions_total_max)*(10^6)*(10^6)*(1/US_WW_FLOW);

disp(['CaOH2 --- ',num2str((R_CaOH2.CDR_total_avg-R_CaOH2.Emissions_total_avg)*(10^6)*(10^6)*(1/US_WW_FLOW)),' (',num2str((R_CaOH2.CDR_total_min-R_CaOH2.Emissions_total_min)*(10^6)*(10^6)*(1/US_WW_FLOW)),' - ',num2str((R_CaOH2.CDR_total_max-R_CaOH2.Emissions_total_max)*(10^6)*(10^6)*(1/US_WW_FLOW)),') g m-3'])

R_calcite.CDR_conc_avg_avglca = (R_calcite.CDR_total_avg-R_calcite.Emissions_total_avg)*(10^6)*(10^6)*(1/US_WW_FLOW);
R_calcite.CDR_conc_min_avglca = (R_calcite.CDR_total_min-R_calcite.Emissions_total_min)*(10^6)*(10^6)*(1/US_WW_FLOW);
R_calcite.CDR_conc_max_avglca = (R_calcite.CDR_total_max-R_calcite.Emissions_total_max)*(10^6)*(10^6)*(1/US_WW_FLOW);

disp(['calcite --- ',num2str((R_calcite.CDR_total_avg-R_calcite.Emissions_total_avg)*(10^6)*(10^6)*(1/US_WW_FLOW)),' (',num2str((R_calcite.CDR_total_min-R_calcite.Emissions_total_min)*(10^6)*(10^6)*(1/US_WW_FLOW)),' - ',num2str((R_calcite.CDR_total_max-R_calcite.Emissions_total_max)*(10^6)*(10^6)*(1/US_WW_FLOW)),') g m-3'])


%% US Total Calculations - Low Emissions

disp([' '])
disp(['Total US Low Emissions'])

R_NaOH.Emissions_total_min = sum(R_NaOH.Dose_Rate_min,'omitnan')*365.25*(10^-6)*(10^-6)*R_NaOH.LCA_low;
R_NaOH.Emissions_total_max = sum(R_NaOH.Dose_Rate_max,'omitnan')*365.25*(10^-6)*(10^-6)*R_NaOH.LCA_low;
R_NaOH.Emissions_total_avg = sum(R_NaOH.Dose_Rate_avg,'omitnan')*365.25*(10^-6)*(10^-6)*R_NaOH.LCA_low;
disp(['NaOH --- ',num2str(R_NaOH.Emissions_total_avg),' (',num2str(R_NaOH.Emissions_total_min),' - ',num2str(R_NaOH.Emissions_total_max),') MT YR-1 in USA'])

R_Na2CO3.Emissions_total_min = sum(R_Na2CO3.Dose_Rate_min,'omitnan')*365.25*(10^-6)*(10^-6)*R_Na2CO3.LCA_low;
R_Na2CO3.Emissions_total_max = sum(R_Na2CO3.Dose_Rate_max,'omitnan')*365.25*(10^-6)*(10^-6)*R_Na2CO3.LCA_low;
R_Na2CO3.Emissions_total_avg = sum(R_Na2CO3.Dose_Rate_avg,'omitnan')*365.25*(10^-6)*(10^-6)*R_Na2CO3.LCA_low;
disp(['Na2CO3 --- ',num2str(R_Na2CO3.Emissions_total_avg),' (',num2str(R_Na2CO3.Emissions_total_min),' - ',num2str(R_Na2CO3.Emissions_total_max),') MT YR-1 in USA'])

R_CaOH2.Emissions_total_min = sum(R_CaOH2.Dose_Rate_min,'omitnan')*365.25*(10^-6)*(10^-6)*R_CaOH2.LCA_low;
R_CaOH2.Emissions_total_max = sum(R_CaOH2.Dose_Rate_max,'omitnan')*365.25*(10^-6)*(10^-6)*R_CaOH2.LCA_low;
R_CaOH2.Emissions_total_avg = sum(R_CaOH2.Dose_Rate_avg,'omitnan')*365.25*(10^-6)*(10^-6)*R_CaOH2.LCA_low;
disp(['CaOH2 --- ',num2str(R_CaOH2.Emissions_total_avg),' (',num2str(R_CaOH2.Emissions_total_min),' - ',num2str(R_CaOH2.Emissions_total_max),') MT YR-1 in USA'])

R_calcite.Emissions_total_min = sum(R_calcite.Dose_Rate_min,'omitnan')*365.25*(10^-6)*(10^-6)*R_calcite.LCA_low;
R_calcite.Emissions_total_max = sum(R_calcite.Dose_Rate_max,'omitnan')*365.25*(10^-6)*(10^-6)*R_calcite.LCA_low;
R_calcite.Emissions_total_avg = sum(R_calcite.Dose_Rate_avg,'omitnan')*365.25*(10^-6)*(10^-6)*R_calcite.LCA_low;
disp(['calcite --- ',num2str(R_calcite.Emissions_total_avg),' (',num2str(R_calcite.Emissions_total_min),' - ',num2str(R_calcite.Emissions_total_max),') MT YR-1 in USA'])

%% US Total Calculations - NET CDR Green LCA

disp([' '])
disp(['Total US CDR - NET, Green LCA'])

disp(['NaOH --- ',num2str(R_NaOH.CDR_total_avg-R_NaOH.Emissions_total_avg),' (',num2str(R_NaOH.CDR_total_min-R_NaOH.Emissions_total_min),' - ',num2str(R_NaOH.CDR_total_max-R_NaOH.Emissions_total_max),') MT CDR YR-1 in USA'])

disp(['Na2CO3 --- ',num2str(R_Na2CO3.CDR_total_avg-R_Na2CO3.Emissions_total_avg),' (',num2str(R_Na2CO3.CDR_total_min-R_Na2CO3.Emissions_total_min),' - ',num2str(R_Na2CO3.CDR_total_max-R_Na2CO3.Emissions_total_max),') MT CDR YR-1 in USA'])

disp(['CaOH2 --- ',num2str(R_CaOH2.CDR_total_avg-R_CaOH2.Emissions_total_avg),' (',num2str(R_CaOH2.CDR_total_min-R_CaOH2.Emissions_total_min),' - ',num2str(R_CaOH2.CDR_total_max-R_CaOH2.Emissions_total_max),') MT CDR YR-1 in USA'])

disp(['calcite --- ',num2str(R_calcite.CDR_total_avg-R_calcite.Emissions_total_avg),' (',num2str(R_calcite.CDR_total_min-R_calcite.Emissions_total_min),' - ',num2str(R_calcite.CDR_total_max-R_calcite.Emissions_total_max),') MT CDR YR-1 in USA'])

%% Flow Normalized CDR - NET CDR Green LCA

disp([' '])
disp(['Flow Normalized CDR - NET, Green LCA'])

R_NaOH.CDR_conc_avg_lowlca = (R_NaOH.CDR_total_avg-R_NaOH.Emissions_total_avg)*(10^6)*(10^6)*(1/US_WW_FLOW);
R_NaOH.CDR_conc_min_lowlca = (R_NaOH.CDR_total_min-R_NaOH.Emissions_total_min)*(10^6)*(10^6)*(1/US_WW_FLOW);
R_NaOH.CDR_conc_max_lowlca = (R_NaOH.CDR_total_max-R_NaOH.Emissions_total_max)*(10^6)*(10^6)*(1/US_WW_FLOW);

disp(['NaOH --- ',num2str((R_NaOH.CDR_total_avg-R_NaOH.Emissions_total_avg)*(10^6)*(10^6)*(1/US_WW_FLOW)),' (',num2str((R_NaOH.CDR_total_min-R_NaOH.Emissions_total_min)*(10^6)*(10^6)*(1/US_WW_FLOW)),' - ',num2str((R_NaOH.CDR_total_max-R_NaOH.Emissions_total_max)*(10^6)*(10^6)*(1/US_WW_FLOW)),') g m-3'])

R_Na2CO3.CDR_conc_avg_lowlca = (R_Na2CO3.CDR_total_avg-R_Na2CO3.Emissions_total_avg)*(10^6)*(10^6)*(1/US_WW_FLOW);
R_Na2CO3.CDR_conc_min_lowlca = (R_Na2CO3.CDR_total_min-R_Na2CO3.Emissions_total_min)*(10^6)*(10^6)*(1/US_WW_FLOW);
R_Na2CO3.CDR_conc_max_lowlca = (R_Na2CO3.CDR_total_max-R_Na2CO3.Emissions_total_max)*(10^6)*(10^6)*(1/US_WW_FLOW);

disp(['Na2CO3 --- ',num2str((R_Na2CO3.CDR_total_avg-R_Na2CO3.Emissions_total_avg)*(10^6)*(10^6)*(1/US_WW_FLOW)),' (',num2str((R_Na2CO3.CDR_total_min-R_Na2CO3.Emissions_total_min)*(10^6)*(10^6)*(1/US_WW_FLOW)),' - ',num2str((R_Na2CO3.CDR_total_max-R_Na2CO3.Emissions_total_max)*(10^6)*(10^6)*(1/US_WW_FLOW)),') g m-3'])

R_CaOH2.CDR_conc_avg_lowlca = (R_CaOH2.CDR_total_avg-R_CaOH2.Emissions_total_avg)*(10^6)*(10^6)*(1/US_WW_FLOW);
R_CaOH2.CDR_conc_min_lowlca = (R_CaOH2.CDR_total_min-R_CaOH2.Emissions_total_min)*(10^6)*(10^6)*(1/US_WW_FLOW);
R_CaOH2.CDR_conc_max_lowlca = (R_CaOH2.CDR_total_max-R_CaOH2.Emissions_total_max)*(10^6)*(10^6)*(1/US_WW_FLOW);

disp(['CaOH2 --- ',num2str((R_CaOH2.CDR_total_avg-R_CaOH2.Emissions_total_avg)*(10^6)*(10^6)*(1/US_WW_FLOW)),' (',num2str((R_CaOH2.CDR_total_min-R_CaOH2.Emissions_total_min)*(10^6)*(10^6)*(1/US_WW_FLOW)),' - ',num2str((R_CaOH2.CDR_total_max-R_CaOH2.Emissions_total_max)*(10^6)*(10^6)*(1/US_WW_FLOW)),') g m-3'])

R_calcite.CDR_conc_avg_lowlca = (R_calcite.CDR_total_avg-R_calcite.Emissions_total_avg)*(10^6)*(10^6)*(1/US_WW_FLOW);
R_calcite.CDR_conc_min_lowlca = (R_calcite.CDR_total_min-R_calcite.Emissions_total_min)*(10^6)*(10^6)*(1/US_WW_FLOW);
R_calcite.CDR_conc_max_lowlca = (R_calcite.CDR_total_max-R_calcite.Emissions_total_max)*(10^6)*(10^6)*(1/US_WW_FLOW);

disp(['calcite --- ',num2str((R_calcite.CDR_total_avg-R_calcite.Emissions_total_avg)*(10^6)*(10^6)*(1/US_WW_FLOW)),' (',num2str((R_calcite.CDR_total_min-R_calcite.Emissions_total_min)*(10^6)*(10^6)*(1/US_WW_FLOW)),' - ',num2str((R_calcite.CDR_total_max-R_calcite.Emissions_total_max)*(10^6)*(10^6)*(1/US_WW_FLOW)),') g m-3'])

%% Save .mat files
% 
save('R_NaOH.mat', 'R_NaOH')
save('R_Na2CO3.mat', 'R_Na2CO3')
save('R_CaOH2.mat', 'R_CaOH2')
save('R_calcite.mat', 'R_calcite')
save('R_counterfactual.mat', 'R_counterfactual')

%% Build Final Results File
clear T1 T2 T3 T4 T5

input.Ca_regression_umol_L = input.ca_river*(10^6);

T1 = [input(:,3:8)];
T2 = [input(:,3:8)];
T3 = [input(:,3:8)];
T4 = [input(:,3:8)];
T5 = [input(:,3:8)];
T1.('Average Daily Flow (10^6 L day-1)') = input.AverageDailyFlow;
T1.('[Ca] Regression (uM)') = input.ca_river*(10^6);


% ---- NaOH ----
T2.('NaOH Dose min (g m-3)') = R_NaOH.Dose_min;
T2.('NaOH Dose max (g m-3)') = R_NaOH.Dose_max;
T2.('NaOH Dose avg (g m-3)') = R_NaOH.Dose_avg;
T2.('NaOH CDR Total min (tonne day-1)') = R_NaOH.CDR_min;
T2.('NaOH CDR Total max (tonne day-1)') = R_NaOH.CDR_max;
T2.('NaOH CDR Total avg (tonne day-1)') = R_NaOH.CDR_avg;
T2.('NaOH [CDR] min (g m-3)') = R_NaOH.CDR_conc_min;
T2.('NaOH [CDR] max (g m-3)') = R_NaOH.CDR_conc_max;
T2.('NaOH [CDR] avg (g m-3)') = R_NaOH.CDR_conc_avg;
T2.('NaOH avg effluent pH') = R_NaOH.pH_eff_avg;
T2.('NaOH avg effluent saturation w.r.t. calcite') = R_NaOH.Omega_calcite_avg;
T2.('NaOH avg effluent alkalinity (ueq L-1)') = R_NaOH.ALK_ss_avg;
T2.('NaOH avg feedstock loss in waste sludge (%)') = R_NaOH.Feedstock_loss_avg;

% ---- Na2CO3 ----
T3.('Na2CO3 Dose min (g m-3)') = R_Na2CO3.Dose_min;
T3.('Na2CO3 Dose max (g m-3)') = R_Na2CO3.Dose_max;
T3.('Na2CO3 Dose avg (g m-3)') = R_Na2CO3.Dose_avg;
T3.('Na2CO3 CDR Total min (tonne day-1)') = R_Na2CO3.CDR_min;
T3.('Na2CO3 CDR Total max (tonne day-1)') = R_Na2CO3.CDR_max;
T3.('Na2CO3 CDR Total avg (tonne day-1)') = R_Na2CO3.CDR_avg;
T3.('Na2CO3 [CDR] min (g m-3)') = R_Na2CO3.CDR_conc_min;
T3.('Na2CO3 [CDR] max (g m-3)') = R_Na2CO3.CDR_conc_max;
T3.('Na2CO3 [CDR] avg (g m-3)') = R_Na2CO3.CDR_conc_avg;
T3.('Na2CO3 avg effluent pH') = R_Na2CO3.pH_eff_avg;
T3.('Na2CO3 avg effluent saturation w.r.t. calcite') = R_Na2CO3.Omega_calcite_avg;
T3.('Na2CO3 avg effluent alkalinity (ueq L-1)') = R_Na2CO3.ALK_ss_avg;
T3.('Na2CO3 avg feedstock loss in waste sludge (%)') = R_Na2CO3.Feedstock_loss_avg;

% ---- Ca(OH)2 ----
T4.('Ca(OH)2 Dose min (g m-3)') = R_CaOH2.Dose_min;
T4.('Ca(OH)2 Dose max (g m-3)') = R_CaOH2.Dose_max;
T4.('Ca(OH)2 Dose avg (g m-3)') = R_CaOH2.Dose_avg;
T4.('Ca(OH)2 CDR Total min (tonne day-1)') = R_CaOH2.CDR_min;
T4.('Ca(OH)2 CDR Total max (tonne day-1)') = R_CaOH2.CDR_max;
T4.('Ca(OH)2 CDR Total avg (tonne day-1)') = R_CaOH2.CDR_avg;
T4.('Ca(OH)2 [CDR] min (g m-3)') = R_CaOH2.CDR_conc_min;
T4.('Ca(OH)2 [CDR] max (g m-3)') = R_CaOH2.CDR_conc_max;
T4.('Ca(OH)2 [CDR] avg (g m-3)') = R_CaOH2.CDR_conc_avg;
T4.('Ca(OH)2 avg effluent pH') = R_CaOH2.pH_eff_avg;
T4.('Ca(OH)2 avg effluent saturation w.r.t. calcite') = R_CaOH2.Omega_calcite_avg;
T4.('Ca(OH)2 avg effluent alkalinity (ueq L-1)') = R_CaOH2.ALK_ss_avg;
T4.('Ca(OH)2 avg feedstock loss in waste sludge (%)') = R_CaOH2.Feedstock_loss_avg;

% ---- Calcite ----
T5.('Calcite Dose min (g m-3)') = R_calcite.Dose_min;
T5.('Calcite Dose max (g m-3)') = R_calcite.Dose_max;
T5.('Calcite Dose avg (g m-3)') = R_calcite.Dose_avg;
T5.('Calcite CDR Total min (tonne day-1)') = R_calcite.CDR_min;
T5.('Calcite CDR Total max (tonne day-1)') = R_calcite.CDR_max;
T5.('Calcite CDR Total avg (tonne day-1)') = R_calcite.CDR_avg;
T5.('Calcite [CDR] min (g m-3)') = R_calcite.CDR_conc_min;
T5.('Calcite [CDR] max (g m-3)') = R_calcite.CDR_conc_max;
T5.('Calcite [CDR] avg (g m-3)') = R_calcite.CDR_conc_avg;
T5.('Calcite avg effluent pH') = R_calcite.pH_eff_avg;
T5.('Calcite avg effluent saturation w.r.t. calcite') = R_calcite.Omega_calcite_avg;
T5.('Calcite avg effluent alkalinity (ueq L-1)') = R_calcite.ALK_ss_avg;
T5.('Calcite avg feedstock loss in waste sludge (%)') = R_calcite.Feedstock_loss_avg;

outFile = 'stochastic_simulation_processed_results.xlsx';
if isfile(outFile), delete(outFile); end   

writetable(T1,     outFile,  'Sheet', 'facility-specific inputs');
writetable(T2,     outFile,  'Sheet', 'NaOH results');
writetable(T3,     outFile,  'Sheet', 'Na2CO3 results');
writetable(T4,     outFile,  'Sheet', 'Ca(OH)2 results');
writetable(T5,     outFile,  'Sheet', 'Calcite results');



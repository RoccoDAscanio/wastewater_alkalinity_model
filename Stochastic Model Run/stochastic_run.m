%% ============================================================== %%
%  STOCHASTIC DOSING-ESCALATION WRAPPER FOR model_code.m
%% ============================================================== %%

clc;
clear;

SEED = 1; rng(SEED,'twister');
SCRIPT_START = datetime('now');

% Warning: you must comment out all feedstock flags, stochastic inputs, figures, result display, clc and
% clear from model_code.m

% the code samples k_calcite for all feedstocks, but this parameter is only
% used if the feedstock is set to calcite

%% -------------------- USER CONTROLS -------------------- %%

% --- feedstock + flags ---
FEEDSTOCK   = 'Calcite';        % 'Calcite' | 'Brucite' | 'CaOH2_kinetic' | 'Na2CO3'
PSD_FLAG    = 'none';           % 'scm_psd' | 'none' ; 'none' reccommended as steady-state solve is much more expensive with 'scm_psd'
ACT_FLAG    = 'EDH';            % activity-coefficient model passed to model_code

% --- dosing escalation controls ---
DOSE_STEP   = 10;               % [mg/L] escalation step (tune per feedstock)
DOSE_START  = 0;                % first dose tried (defaults to one step)
DOSE_MAX    = 5000;             % [mg/L] absolute ceiling (independent safety stop)

% optional coarse -> fine refinement around the breach point
DOSE_REFINE      = true;
DOSE_STEP_FINE   = 0.5;         % fine step (mg/L), only used if DOSE_REFINE is true

% --- threshold criteria (breach of any one stops escalation) ---
LOSS_THRESH  = 15;              % [%] feedstock lost in WAS 
PH_THRESH    = 8.5;             % [dimensionless] effluent pH            
OMEGA_THRESH = 10;              % [dimensionless] effluent Omega calcite 

% --- mass-balance QC tolerance (percent) used only to set a pass/fail flag ---
MB_TOL_PCT   = 1.0;             % |aqueous - solid| closure flagged if > this

% --- Monte Carlo controls ---
num_runs     = 5;               % number of times each facility is simulated

% --- input/output ---
INPUT_CSV    = 'Input/stochastic_input.xlsx';
OUTPUT_DIR   = 'Output';

%% -------------------- SAMPLING RANGES --------------------------- %%

SSA_BET_POI = 65; % [%] steady-state BET SSA as a percent of feed material BET SSA

BOD_range            = [0.110, 0.350];
residence_time_range = [0.2, 1];
n_diss_range         = [2, 10];
n_prec_range         = [2, 2]; % constant
k_diss_range         = [5*(10^-7), 5*(10^-6)];
ALK_in_range         = [1800, 5000];
PCO2_in_range        = [5000, 50000];
S_range              = [0.2, 2];
T_range              = [12, 27];
Mg_in_range          = [500, 2000];
SSA_BET_range        = [1, 5]*(SSA_BET_POI/100);
Depth_average_range  = [5,15];

%% ==================== OUTER REALIZATION LOOP ==================== %%

for run_num = 1:num_runs

    %% ---- Load facility data ----
    input = readtable(INPUT_CSV);
    nP    = size(input.FacilityName,1);

    %% ---- Draw stochastic parameters ------------------
    input.BOD            = unifrnd(BOD_range(1),            BOD_range(2),            nP,1);
    input.residence_time = unifrnd(residence_time_range(1), residence_time_range(2), nP,1);
    input.n_diss         = unifrnd(n_diss_range(1),         n_diss_range(2),         nP,1); % this only applies to calcite
    input.n_prec         = unifrnd(n_prec_range(1),         n_prec_range(2),         nP,1); % this only applies to calcite
    input.k_diss         = unifrnd(k_diss_range(1),         k_diss_range(2),         nP,1); % this only applies to calcite
    input.S              = unifrnd(S_range(1),              S_range(2),              nP,1);
    input.T              = unifrnd(T_range(1),              T_range(2),              nP,1);
    input.ALK_in         = unifrnd(ALK_in_range(1),         ALK_in_range(2),         nP,1);
    input.PCO2_in        = unifrnd(PCO2_in_range(1),        PCO2_in_range(2),        nP,1);
    input.Mg_in          = unifrnd(Mg_in_range(1),          Mg_in_range(2),          nP,1);
    input.SSA_BET        = unifrnd(SSA_BET_range(1),        SSA_BET_range(2),        nP,1);
    input.Depth_average  = unifrnd(Depth_average_range(1),  Depth_average_range(2),  nP,1);
    
    %% Calculate DIC_in

    for plant = 1:nP;

    T_inpt = input.T(plant);
    S_inpt = input.S(plant);
    K_henry = kh_co2_h2o(T_inpt,S_inpt);
    input.H2CO3_in(plant) = (input.PCO2_in(plant)*(10^-6))*K_henry*(10^6);
    [input.DIC_in(plant),input.PH_in(plant)] = dic_1(input.ALK_in(plant),input.H2CO3_in(plant),T_inpt,S_inpt);

    end

    %% ---------------- Pre-allocate per-plant result arrays ----------- %%

    final_dose        = nan(nP,1);
    n_dose_steps_coarse= nan(nP,1);
    n_dose_steps_fine = nan(nP,1);
    nonzero_dose_found= false(nP,1);  % a valid passing dose was found
    psd_used          = false(nP,1);  % PSD functionality active for this solve
    dose_capped_flag  = false(nP,1);  % hit step cap / DOSE_MAX without breaching
    failed_first_dose = false(nP,1);  % breached/failed at the very first dose
    solver_failed     = false(nP,1);  % escalation stopped on a solver failure (not a breach)
    flag_loss         = false(nP,1);  % which threshold broke just ABOVE winner
    flag_pH           = false(nP,1);
    flag_omega        = false(nP,1);

    % solver QC
    qc_solver         = strings(nP,1);
    qc_exitflag       = nan(nP,1);
    qc_resnorm        = nan(nP,1);   
    qc_resmax         = nan(nP,1);   
    qc_iterations     = nan(nP,1);
    qc_funccount      = nan(nP,1);
    qc_is_root        = false(nP,1);
    qc_bad_bound      = false(nP,1);
    qc_neg_state      = false(nP,1);

    % mass-balance QC
    mb_aqueous_mol    = nan(nP,1);   % cation-equivalent feedstock dissolved (mol/day)
    mb_solid_mol      = nan(nP,1);   % solid consumed = dosed - washed out (mol/day)
    mb_close_pct      = nan(nP,1);   % |aq - solid| / mean * 100
    mb_ok             = false(nP,1); % closure within MB_TOL_PCT
    psd_close_pct     = nan(nP,1);   % PSD<->ODE solid moment closure (PSD only)

    % steady-state chemistry (concentrations)
    DIC_ss_out        = nan(nP,1);   
    ALK_ss_out        = nan(nP,1);  
    Mineral_ss_conc   = nan(nP,1);   
    Ca_ss_out         = nan(nP,1);  
    Mg_ss_out         = nan(nP,1);   
    NH4_ss_out        = nan(nP,1); 
    NO3_ss_out        = nan(nP,1);   

    % effluent metrics
    pH_eff_out        = nan(nP,1);
    Omega_cal_out     = nan(nP,1);
    Omega_feed_out    = nan(nP,1);   
    loss_pct_out      = nan(nP,1);
    CO3_eff_out       = nan(nP,1);   
    pCO2_eff_out      = nan(nP,1);   

    % CDR (dual-phase)
    CDR_aqueous_out   = nan(nP,1);   % tonne CO2/day (from cations / dosing)
    CDR_solid_out     = nan(nP,1);   % tonne CO2/day (from solid mass balance)
    CDR_post_leakage_out = nan(nP,1); 

    %% ==================== PLANT LOOP ================================= %%

    tic

    for plant = 1:nP

        % ---- assign model_code.m names to inputs for the current plant (constant across doses) ----

        % Warning: these inputs must be commented out in model_code.m for
        % the stochastic run to function properly

        Flow_rate_1    = input.AverageDailyFlow_1(plant);
        DIC_in         = input.DIC_in(plant);
        ALK_in         = input.ALK_in(plant);
        Ca_in          = input.ca_river(plant)*(10^6);
        Mg_in          = input.Mg_in(plant);   
        BOD_in         = input.BOD(plant);
        Time_residence = input.residence_time(plant);
        k_calcite      = input.k_diss(plant);
        n_calcite_diss = input.n_diss(plant);
        n_calcite_prec = input.n_prec(plant);
        S              = input.S(plant);
        T              = input.T(plant);
        SSA_BET        = input.SSA_BET(plant);
        Depth_average  = input.Depth_average(plant);
        feedstock_flag = FEEDSTOCK;
        model_flag_act = ACT_FLAG;
        run_flag       = 'steady_state';

        % =============== DOSE ESCALATION  ===============
        % "won_*" hold the last PASSING dose's recorded outputs.
        % breach flags describe the dose just ABOVE the winner.
        have_winner = false;
        won_dose=NaN;
        won_exitflag=NaN; won_resnorm=NaN; won_resmax=NaN; won_iters=NaN; won_fcount=NaN;
        won_DIC=NaN; won_ALK=NaN; won_Mineral=NaN; won_Ca=NaN; won_Mg=NaN; won_NH4 = NaN; won_NO3 = NaN;
        won_pH=NaN; won_Omega=NaN; won_Omega_feed=NaN; won_loss=NaN; won_CO3=NaN; won_pCO2=NaN;
        won_CDRaq=NaN; won_CDRsolid=NaN;
        won_mb_aq=NaN; won_mb_solid=NaN; won_mb_close=NaN; won_mb_ok=false; won_psd_close=NaN;

        this_solver_failed = false; this_is_root = false; this_neg_state = false; this_failed_first = false;
        this_capped = false; bf_loss=false; bf_pH=false; bf_omega=false; 

        dose       = DOSE_START;
        W_warm = []; 
        nsteps_coarse  = 0;
        nsteps_fine = 0;

        while dose <= DOSE_MAX

            nsteps_coarse = nsteps_coarse + 1;
            mineral_in = dose;          % <-- the escalated dose for this solve
     
            % ----------------- RUN THE MODEL -----------------------------

            psd_flag       = PSD_FLAG; % this is here to guard against the case where PSD is activated but a zero initial dose turns the flag to none in model_code, resulting in a stale flag
             
            clear W_ss fval exitflag output_message is_root neg_state bad_bound solver
            try
            model_code;
            catch ME
            if ~isempty(ME.stack)
                err_loc = sprintf(' (%s, line %d)', ME.stack(1).name, ME.stack(1).line);
            else
                err_loc = '';
            end
            fprintf('Plant %d, dose %g mg/L: model error%s: %s\n', plant, mineral_in, err_loc, ME.message);
            W_ss = NaN;   % sends this dose into the existing solver-failure check below
            end  

            % --------------- VALIDITY / SOLVER-FAILURE GATE --------------

            this_solver_failed = ~exist('W_ss','var') || any(~isfinite(W_ss)) || neg_state || ~is_root;

            if this_solver_failed
                if nsteps_coarse == 1; this_failed_first = true; end
                fprintf('Plant %d, dose %g: solver fail | neg_state=%d is_root=%d solver=%s max|fval|=%.2e res_tol=%.2e\n', plant, mineral_in, neg_state, is_root, solver, max(abs(fval)), res_tol);
                break;   % stop escalating; keep last winner if any
            end

            W_warm = W_ss;

            % ----------------- SOLVER QC ---------------------------------

            if exist('exitflag','var'); this_exitflag = exitflag; else; this_exitflag = NaN; end
            if exist('fval','var')
                this_resnorm = norm(fval);
                this_resmax  = max(abs(fval));
            else
                this_resnorm = NaN; this_resmax = NaN;
            end
            if exist('output_message','var') && isfield(output_message,'iterations')
                this_iters  = output_message.iterations;
                this_fcount = output_message.funcCount;
            else
                this_iters = NaN; this_fcount = NaN;
            end

            % ----------------- EFFLUENT METRICS --------------------------

            this_pH    = pH_ss;          
            this_Omega = OMEGA_ss;            
            this_CO3   = CO3_ss;     
            this_pCO2  = PCO2_ss;

            if strcmp(feedstock_flag,'Brucite')
                this_Omega_feed = Omega_brucite(W_ss,0);
            elseif strcmp(feedstock_flag,'CaOH2') || strcmp(feedstock_flag,'CaOH2_kinetic')
                this_Omega_feed = Omega_caoh2(W_ss,0);
            else
                this_Omega_feed = NaN;
            end

            this_loss = fs_stock_loss_pct_SS;

            % ----------------- BREACH TESTS ------------------------------

            br_loss  = this_loss  > LOSS_THRESH;
            br_pH    = this_pH    > PH_THRESH;
            br_omega = this_Omega > OMEGA_THRESH;
            any_breach = br_loss || br_pH || br_omega;

            if any_breach
                bf_loss = br_loss; bf_pH = br_pH; bf_omega = br_omega;
            if nsteps_coarse == 1; this_failed_first = true; end
                break;   % the PREVIOUS dose (if any) is the winner
            end

            this_CDRaq = CDR_aq_pre_leak;   
            this_CDRsolid = CDR_sl_pre_leak;
            this_CDRpostleak = CDR_aq_post_leak;

            % -------------------- MASS-BALANCE QC ------------------------

            if strcmp(feedstock_flag,'Na2CO3') | strcmp(feedstock_flag,'NaOH')
                this_mb_aq=NaN; this_mb_solid=NaN; this_mb_close=NaN; this_mb_ok=true;
            else
                this_mb_aq    = moles_diss_aq;
                this_mb_solid = moles_diss_sl;
                this_mb_close = mb_close;
                this_mb_ok    = this_mb_close <= MB_TOL_PCT;
            end

            % -------------------- PSD - ODE QC ---------------------------

            this_psd_used = strcmp(psd_flag,'scm_psd');

            if this_psd_used && numel(W_ss) > 7 && exist('mp','var')
                this_ode_mass   = ode_mass_end;
                this_psd_mass   = psd_mass_end;
                this_psd_close  = psd_close;                
            else
                this_psd_close = NaN;
            end

            % ------ THIS DOSE PASSED: commit as provisional winner -------

            have_winner    = true;
            won_dose       = mineral_in;
            won_psd_used   = this_psd_used;
            won_exitflag   = this_exitflag;
            won_resnorm    = this_resnorm;
            won_resmax     = this_resmax;
            won_iters      = this_iters;
            won_fcount     = this_fcount;
            won_pH         = this_pH;
            won_Omega      = this_Omega;
            won_Omega_feed = this_Omega_feed;
            won_loss       = this_loss;
            won_CO3        = this_CO3;
            won_pCO2       = this_pCO2;
            won_CDRaq      = this_CDRaq;
            won_CDRsolid   = this_CDRsolid;
            won_CDRpostleak=this_CDRpostleak; 
            won_mb_aq      = this_mb_aq;
            won_mb_solid   = this_mb_solid;
            won_mb_close   = this_mb_close;
            won_mb_ok      = this_mb_ok;
            won_psd_close  = this_psd_close;
            won_DIC        = DIC_ss;  
            won_ALK        = ALK_ss;  
            won_Mineral    = mineral_ss;  
            won_Ca         = Ca_ss;   
            won_Mg         = Mg_ss;  
            won_NH4        = NH4_ss;
            won_NO3        = NO3_ss;

            won_solver = solver;
            won_is_root = is_root;
            won_bad_bound = bad_bound;
            won_neg_state = neg_state;

            dose           = dose + DOSE_STEP;
        end

        if ~any([bf_loss bf_pH bf_omega]) && ~this_solver_failed && (dose > DOSE_MAX) && have_winner
            this_capped = true;
        end

        % =============== OPTIONAL FINE REFINEMENT ===============
        if DOSE_REFINE && have_winner && any([bf_loss bf_pH bf_omega])
            coarse_win = won_dose;
            dose = coarse_win + DOSE_STEP_FINE;
            
            while dose < coarse_win + DOSE_STEP

                nsteps_fine = nsteps_fine + 1;
                mineral_in = dose;

                clear W_ss fval exitflag output_message is_root neg_state bad_bound solver
                try
                model_code;
                catch ME
                if ~isempty(ME.stack)
                    err_loc = sprintf(' (%s, line %d)', ME.stack(1).name, ME.stack(1).line);
                else
                    err_loc = '';
                end
                fprintf('Plant %d, dose %g mg/L: model error%s: %s\n', plant, mineral_in, err_loc, ME.message);
                W_ss = NaN;   % sends this dose into the existing solver-failure check below
                end   

                % --------------- VALIDITY / SOLVER-FAILURE GATE --------------
    
                this_solver_failed = ~exist('W_ss','var') || any(~isfinite(W_ss)) || neg_state || ~is_root;
    
                if this_solver_failed
                    fprintf('Plant %d, dose %g: solver fail | neg_state=%d is_root=%d solver=%s max|fval|=%.2e res_tol=%.2e\n', plant, mineral_in, neg_state, is_root, solver, max(abs(fval)), res_tol);
                    break;   % stop escalating; keep last winner if any
                end

                W_warm = W_ss;
    
                % ----------------- SOLVER QC ---------------------------------
    
                if exist('exitflag','var'); this_exitflag = exitflag; else; this_exitflag = NaN; end
                if exist('fval','var')
                    this_resnorm = norm(fval);
                    this_resmax  = max(abs(fval));
                else
                    this_resnorm = NaN; this_resmax = NaN;
                end
                if exist('output_message','var') && isfield(output_message,'iterations')
                    this_iters  = output_message.iterations;
                    this_fcount = output_message.funcCount;
                else
                    this_iters = NaN; this_fcount = NaN;
                end

                % ----------------- EFFLUENT METRICS --------------------------
    
                this_pH    = pH_ss;          
                this_Omega = OMEGA_ss;            
                this_CO3   = CO3_ss;     
                this_pCO2  = PCO2_ss;
    
                if strcmp(feedstock_flag,'Brucite')
                    this_Omega_feed = Omega_brucite(W_ss,0);
                elseif strcmp(feedstock_flag,'CaOH2') || strcmp(feedstock_flag,'CaOH2_kinetic')
                    this_Omega_feed = Omega_caoh2(W_ss,0);
                else
                    this_Omega_feed = NaN;
                end
    
                this_loss = fs_stock_loss_pct_SS;
    
                % ----------------- BREACH TESTS ------------------------------
    
                br_loss  = this_loss  > LOSS_THRESH;
                br_pH    = this_pH    > PH_THRESH;
                br_omega = this_Omega > OMEGA_THRESH;
                any_breach = br_loss || br_pH || br_omega;
    
                if any_breach
                    bf_loss = br_loss; bf_pH = br_pH; bf_omega = br_omega;
                    break;   % the PREVIOUS dose (if any) is the winner
                end
    
                this_CDRaq = CDR_aq_pre_leak;   
                this_CDRsolid = CDR_sl_pre_leak;
                this_CDRpostleak = CDR_aq_post_leak;
    
                % -------------------- MASS-BALANCE QC ------------------------
    
                if strcmp(feedstock_flag,'Na2CO3') | strcmp(feedstock_flag,'NaOH')
                    this_mb_aq=NaN; this_mb_solid=NaN; this_mb_close=NaN; this_mb_ok=true;
                else
                    this_mb_aq    = moles_diss_aq;
                    this_mb_solid = moles_diss_sl;
                    this_mb_close = mb_close;
                    this_mb_ok    = this_mb_close <= MB_TOL_PCT;
                end
    
                % -------------------- PSD - ODE QC ---------------------------
    
                this_psd_used = strcmp(psd_flag,'scm_psd');
    
                if this_psd_used && numel(W_ss) > 7 && exist('mp','var')
                    this_ode_mass   = ode_mass_end;
                    this_psd_mass   = psd_mass_end;
                    this_psd_close  = psd_close;                
                else
                    this_psd_close = NaN;
                end
    
                % ------ THIS DOSE PASSED: commit as provisional winner -------
    
                have_winner    = true;
                won_dose       = mineral_in;
                won_psd_used   = this_psd_used;
                won_exitflag   = this_exitflag;
                won_resnorm    = this_resnorm;
                won_resmax     = this_resmax;
                won_iters      = this_iters;
                won_fcount     = this_fcount;
                won_pH         = this_pH;
                won_Omega      = this_Omega;
                won_Omega_feed = this_Omega_feed;
                won_loss       = this_loss;
                won_CO3        = this_CO3;
                won_pCO2       = this_pCO2;
                won_CDRaq      = this_CDRaq;
                won_CDRsolid   = this_CDRsolid;
                won_CDRpostleak=this_CDRpostleak; 
                won_mb_aq      = this_mb_aq;
                won_mb_solid   = this_mb_solid;
                won_mb_close   = this_mb_close;
                won_mb_ok      = this_mb_ok;
                won_psd_close  = this_psd_close;
                won_DIC        = DIC_ss;  
                won_ALK        = ALK_ss;  
                won_Mineral    = mineral_ss;  
                won_Ca         = Ca_ss;   
                won_Mg         = Mg_ss;  
                won_NH4        = NH4_ss;
                won_NO3        = NO3_ss;

                won_solver = solver;
                won_is_root = is_root;
                won_bad_bound = bad_bound;
                won_neg_state = neg_state;

                dose           = dose + DOSE_STEP_FINE;

            end
        end

           % a 0 mg/L "winner" means no positive dose was admissible
           if have_winner && won_dose == 0
               have_winner = false;
           end

        % =============== STORE RESULTS FOR THIS PLANT ===============
        
        failed_first_dose(plant) = this_failed_first;

        n_dose_steps_coarse(plant) = nsteps_coarse;
        n_dose_steps_fine(plant)   = nsteps_fine;
        dose_capped_flag(plant)  = this_capped;
        solver_failed(plant)     = this_solver_failed;
        flag_loss(plant)         = bf_loss;
        flag_pH(plant)           = bf_pH;
        flag_omega(plant)        = bf_omega;

        if have_winner

            nonzero_dose_found(plant) = true;
            final_dose(plant)      = won_dose;

            qc_solver(plant)       = won_solver;
            qc_is_root(plant)      = logical(won_is_root);
            qc_neg_state(plant)    = logical(won_neg_state);
            qc_bad_bound(plant)    = logical(won_bad_bound);

            qc_exitflag(plant)     = won_exitflag;
            qc_resnorm(plant)      = won_resnorm;
            qc_resmax(plant)       = won_resmax;
            qc_iterations(plant)   = won_iters;
            qc_funccount(plant)    = won_fcount;

            mb_aqueous_mol(plant)  = won_mb_aq;
            mb_solid_mol(plant)    = won_mb_solid;
            mb_close_pct(plant)    = won_mb_close;
            mb_ok(plant)           = won_mb_ok;
            psd_close_pct(plant)   = won_psd_close;

            DIC_ss_out(plant)      = won_DIC;
            ALK_ss_out(plant)      = won_ALK;
            Mineral_ss_conc(plant) = won_Mineral;
            Ca_ss_out(plant)       = won_Ca;
            Mg_ss_out(plant)       = won_Mg;
            NH4_ss_out(plant)      = won_NH4;
            NO3_ss_out(plant)      = won_NO3;

            pH_eff_out(plant)      = won_pH;
            Omega_cal_out(plant)   = won_Omega;
            Omega_feed_out(plant)  = won_Omega_feed;
            loss_pct_out(plant)    = won_loss;
            CO3_eff_out(plant)     = won_CO3;
            pCO2_eff_out(plant)    = won_pCO2;

            CDR_aqueous_out(plant) = won_CDRaq;
            CDR_solid_out(plant)   = won_CDRsolid;
            CDR_post_leakage_out(plant) = won_CDRpostleak;

        end

        % ---- per-plant completion message ----

        if have_winner
            why = 'stopped: breach above winner';
            if this_solver_failed; why = 'stopped: solver failure above winner'; end
            if this_capped;        why = 'stopped: step cap';       end
            disp(['Run ',num2str(run_num),' | plant ',num2str(plant),'/',num2str(nP), ...
                  ' DONE | ',num2str(nsteps_coarse+nsteps_fine),' dose steps | winning dose ', ...
                  num2str(won_dose),' mg/L | exitflag ',num2str(won_exitflag), ...
                  ' | resnorm ',num2str(won_resnorm,'%.2e'),' | ',why]);
        else
            why = 'no admissible positive dose';
            if  this_failed_first &&  this_solver_failed; why = 'solver failed on first dose'; end
            if  this_failed_first && ~this_solver_failed; why = 'breached on first dose'; end
            if ~this_failed_first &&  this_solver_failed; why = 'solver failed before an admissible positive dose'; end
            disp(['Run ',num2str(run_num),' | plant ',num2str(plant),'/',num2str(nP), ...
                  ' NO RESULT | ',num2str(nsteps_coarse+nsteps_fine),' dose steps attempted | ',why]);
        end

        clear W_warm

    end   % end plant loop

    runtime(run_num) = toc/60; 
    fprintf('==== Run %d/%d complete: %d plants in %.2f min (%.2f s/plant) ====\n', ...
            run_num, num_runs, nP, runtime(run_num), runtime(run_num)*60/nP);

    %% ==================== ASSEMBLE OUTPUT ============================ %%

    output = table();
    output.FacilityName = input.FacilityName;
    output.UID          = input.UID;
    output.STATE        = input.STATE;
    output.CITY         = input.CITY;
    output.dd_LAT       = input.dd_LAT;
    output.dd_LONG      = input.dd_LONG;

    % --- (a) flags + QC metrics ---

    output.solver             = qc_solver;
    output.solver_is_root     = qc_is_root;
    output.solver_bad_bound   = qc_bad_bound;
    output.solver_neg_state   = qc_neg_state;
    output.solver_exitflag    = qc_exitflag;
    output.solver_resnorm     = qc_resnorm;
    output.solver_resmax      = qc_resmax;
    output.solver_iterations  = qc_iterations;
    output.solver_funccount   = qc_funccount;

    output.feedstock          = repmat(string(FEEDSTOCK), nP, 1);
    output.nonzero_dose_found = nonzero_dose_found;
    output.final_dose_mgL     = final_dose;
    output.n_dose_steps_coarse= n_dose_steps_coarse;
    output.n_dose_steps_fine  = n_dose_steps_fine;
    output.flag_dose_capped   = dose_capped_flag;
    output.flag_loss_exceeded = flag_loss;
    output.flag_pH_exceeded   = flag_pH;
    output.flag_omega_exceeded= flag_omega;
    output.flag_solver_failed = solver_failed;

    output.QC_MB_aqueous_molday  = mb_aqueous_mol;
    output.QC_MB_solid_molday    = mb_solid_mol;
    output.QC_MB_closure_pct     = mb_close_pct;
    output.QC_MB_ok              = mb_ok;
    output.QC_PSD_close_pct      = psd_close_pct;

    % --- (b) full influent parameterization (stochastic + CSV-derived) ---

    output.in_Flow_MGD        = input.AverageDailyFlow_1;
    output.in_DIC_umolL       = input.DIC_in;
    output.in_ALK_ueqL        = input.ALK_in;
    output.in_pH              = input.PH_in;
    output.in_PCO2_uatm       = input.PCO2_in;
    output.in_Ca_umolL        = input.ca_river*(10^6);
    output.in_Mg_umolL        = input.Mg_in;
    output.in_BOD_gL          = input.BOD;
    output.in_t_res_day       = input.residence_time;
    output.in_k_calcite       = input.k_diss;
    output.in_n_diss          = input.n_diss;
    output.in_n_prec          = input.n_prec;
    output.in_S_ppt           = input.S;
    output.in_T_C             = input.T;
    output.in_SSA_BET_m2g     = input.SSA_BET;
    output.in_Depth_average_m = input.Depth_average;

    % --- (c) steady-state chemistry (7 ODE states as concentrations) ---
    output.DIC_ss_umol_L       = DIC_ss_out;
    output.ALK_ss_ueq_L        = ALK_ss_out;
    output.Mineral_ss_mol_L    = Mineral_ss_conc;
    output.Ca_ss_umol_L        = Ca_ss_out;
    output.Mg_ss_umol_L        = Mg_ss_out;
    output.NH4_ss_mgN_L        = NH4_ss_out;
    output.NO3_ss_mgN_L        = NO3_ss_out;

    % --- effluent metrics (dosing criteria + key extra chemistry) ---
    output.pH_eff             = pH_eff_out;
    output.CO3_eff_umolL      = CO3_eff_out;
    output.PCO2_eff_uatm      = pCO2_eff_out;
    output.Omega_calcite      = Omega_cal_out;
    output.Omega_feedstock    = Omega_feed_out;
    output.Feedstock_loss_pct = loss_pct_out;

    % --- CDR (dual-phase) ---
    output.CDR_aqueous_tonne_day   = CDR_aqueous_out;
    output.CDR_solid_tonne_day     = CDR_solid_out;
    output.CDR_post_leak_tonne_day = CDR_post_leakage_out;

    %% ---- Build run-settings / metadata table (written to a 2nd tab) ----

    n_success      = sum(nonzero_dose_found);
    n_no_result    = sum(~nonzero_dose_found);
    n_solver_fail  = sum(solver_failed);
    n_first_fail   = sum(failed_first_dose);
    n_capped       = sum(dose_capped_flag);
    n_breach_loss  = sum(flag_loss);
    n_breach_pH    = sum(flag_pH);
    n_breach_omega = sum(flag_omega);
    n_mb_ok        = sum(mb_ok & nonzero_dose_found);
    n_mb_fail      = sum(~mb_ok & nonzero_dose_found);

    Setting = { ...
        'feedstock'; 'psd_flag'; 'activity_model'; ...
        'dose_start_mgL'; 'dose_step_mgL'; 'dose_max_mgL'; ...
        'dose_refine'; 'dose_step_fine_mgL'; ...
        'thresh_loss_pct'; 'thresh_pH'; 'thresh_omega_calcite'; ...
        'mb_tol_pct'; 'num_runs'; 'this_run'; ...
        'n_plants_total'; 'n_plants_success'; 'n_plants_no_result'; ...
        'n_solver_failures'; 'n_failed_first_dose'; 'n_dose_capped'; ...
        'n_breach_loss'; 'n_breach_pH'; 'n_breach_omega'; ...
        'n_massbalance_ok'; 'n_massbalance_fail'; ...
        'mean_winning_dose_mgL'; 'median_dose_steps'; ...
        'runtime_min'; 'sec_per_plant'; 'input_csv'; 'timestamp' };

    rawValue = { ...
        FEEDSTOCK; PSD_FLAG; ACT_FLAG; ...
        DOSE_START; DOSE_STEP; DOSE_MAX; ...
        DOSE_REFINE; DOSE_STEP_FINE; ...
        LOSS_THRESH; PH_THRESH; OMEGA_THRESH; ...
        MB_TOL_PCT; num_runs; run_num; ...
        nP; n_success; n_no_result; ...
        n_solver_fail; n_first_fail; n_capped; ...
        n_breach_loss; n_breach_pH; n_breach_omega; ...
        n_mb_ok; n_mb_fail; ...
        mean(final_dose,'omitnan'); median(n_dose_steps_coarse+n_dose_steps_fine,'omitnan'); ...
        runtime(run_num); runtime(run_num)*60/nP; INPUT_CSV; ...
        char(datetime('now')) };


    Value = strings(numel(rawValue),1);
    for ii = 1:numel(rawValue)
        v = rawValue{ii};
        if ischar(v) || isstring(v)
            Value(ii) = string(v);
        elseif islogical(v)
            Value(ii) = string(double(v));  
        else
            Value(ii) = string(v);        
        end
    end

    settings_tbl = table(Setting, Value);

    %% ---- Write (two tabs: results, then run_settings) ----
    if ~exist(OUTPUT_DIR,'dir'); mkdir(OUTPUT_DIR); end
    output_filename = sprintf( ...
        'results_%s_step%g_loss%g_pH%g_omega%g_run_%d.xlsx', ...
        FEEDSTOCK, DOSE_STEP, LOSS_THRESH, PH_THRESH, OMEGA_THRESH, run_num);
    out_path = fullfile(OUTPUT_DIR, output_filename);

    writetable(output, out_path, 'Sheet','results', 'WriteMode','replacefile');
    writetable(settings_tbl, out_path, 'Sheet','run_settings');
    disp(['Wrote ', out_path, ' (tabs: results, run_settings)']);

    clear input output
end
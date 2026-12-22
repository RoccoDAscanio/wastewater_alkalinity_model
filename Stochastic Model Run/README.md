This folder contains the code required to perform a stochastic simulation of 3290 U.S. WRRFs

(1) The simulation is run from the "stochastic_run.m" script

(2) "stochastic_run.m" can be controlled through the "user controls" and "sampling ranges" code blocks

(3) "model_code.m" has had several lines commented out to properly accept inputs from "stochastic_run.m"

(4) "stochastic_run.m" writes output files to the Output directory

(5) The Output directory is pre-populated with result files from stochastic simulations for NaOH, Ca(OH)2, calcite, and Na2CO3. There are two sets of files; one set performed with the omega threshold set to 5, and a second set with the omega threshold set to 10

(6) "stochastic_data_processing.m" processes the output files (configured for the omega=10 output files), and creates a meta-analysis file "stochastic_simulation_processed_results.xlsx", and matlab sctructs containing the results for each feedstock, which are stored in this folder

The output directoy additionally contains result files for a "counterfactual" stochastic simulation with no alkalinity dosing.
This simulation cannot be performed with "stochastic_run.m" as provided, and as this script requires some slight modifications to properly store results from runs with a feedstock dose of zero

This folder contains the code required to perform a stochastic simulation of 3290 U.S. WRRFs

(1) The simulation is run from the "stochastic_run.m" script

(2) "stochastic_run.m" can be controlled through the "user controls" and "sampling ranges" code blocks

(3) "model_code.m" has had several lines commented out to properly accept inputs from "stochastic_run.m"

(4) "stochastic_run.m" writes output files to the Output directory

(5) The Output directory is pre-populated with result files from stochastic simulations for NaOH, Ca(OH)2, calcite, and Na2CO3. There are two sets of files; one set performed with the omega threshold set to 5, and a second set with the omega threshold set to 10

(6) "stochastic_data_processing.m",processes the output files (configured for the omega=10 output files), and creates a meta-analysis file "stochastic_simulation_processed_results.xlsx", and matlab structs containing the results for each feedstock, which are stored in this folder

(7) "stochastic_simulation_processed_results.xlsx" contains a sheet named "facility-specific inputs" which contains some meta data, and the site-specific (not randomly sampled) values for each WRRF (influent flow, and influent dissolved calcium concentration). Influent calcium was calculated as reported in the associated paper; influent flow was reported by Seiple et al. (2017) (https://doi.org/10.1016/j.jenvman.2017.04.032). The "** results" sheets contain meta results for each stochastic run. Several results reported in each of the "** results" sheets are reported as "min", "max", and "avg"; during the stochastic simulation, for each feedstock, each WRRF was simulated 5 times. The "min", "max", and "avg" values correspond to the minimum, maximum, and average result for the five simulations of each WRRF. 

The output directoy additionally contains result files for a "counterfactual" stochastic simulation with no alkalinity dosing.
This simulation cannot be performed with "stochastic_run.m" as provided, and as this script requires some slight modifications to properly store results from runs with a feedstock dose of zero

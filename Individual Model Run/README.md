This folder contains the code required to run the model for an individual WRRF (no time forcings)

(1) The model is run from the "model_code.m" script
(2) "model_code.m" has several flags which allow the user to toggle between run types (time-integrated or steady-state), feedstocks, particle size tracking functionality
(3) Model inputs are controlled by modifying the input parameters block at the beginning of the code
(4) "Steady-state" runs print the results to the command window (and print a PSD figure if enabled)
(5) "Time-integrated" runs will print a tiled figure of the results (and print a PSD figure if enabled)
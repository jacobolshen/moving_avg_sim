load_package flow
catch {project_close}

project_new moving_avg -revision moving_avg -overwrite


set_global_assignment -name FAMILY "Cyclone V"
set_global_assignment -name DEVICE 5CSEMA5F31C6
set_global_assignment -name TOP_LEVEL_ENTITY moving_avg
set_global_assignment -name SYSTEMVERILOG_FILE moving_avg.sv
set_global_assignment -name SDC_FILE moving_avg.sdc

# Mark non-clock I/O as virtual pins so we measure core fabric Fmax cleanly
set_instance_assignment -name VIRTUAL_PIN ON -to rst
set_instance_assignment -name VIRTUAL_PIN ON -to in_data
set_instance_assignment -name VIRTUAL_PIN ON -to in_valid
set_instance_assignment -name VIRTUAL_PIN ON -to in_ready
set_instance_assignment -name VIRTUAL_PIN ON -to out_data
set_instance_assignment -name VIRTUAL_PIN ON -to out_valid
set_instance_assignment -name VIRTUAL_PIN ON -to out_ready

# Run full compile (Synthesis -> Fitter -> Timing Analyzer)
execute_flow -compile

project_close

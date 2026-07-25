# Run the lightweight ultrasonic-controller testbench in Vivado XSim.
set script_dir [file dirname [file normalize [info script]]]
source [file join $script_dir create_project.tcl]
launch_simulation -simset sim_1 -mode behavioral
run all
close_sim

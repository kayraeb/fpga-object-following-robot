# Create the project and build a bitstream in batch mode.
set script_dir [file dirname [file normalize [info script]]]
source [file join $script_dir create_project.tcl]

launch_runs synth_1 -jobs 4
wait_on_run synth_1
if {[get_property PROGRESS [get_runs synth_1]] ne "100%"} {
    error "Synthesis did not complete successfully"
}

launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} {
    error "Implementation did not complete successfully"
}

set bitstream [file join $build_dir object_following_robot.runs impl_1 object_following_top.bit]
puts "Bitstream: $bitstream"

# Recreate the Vivado project from version-controlled sources.
set script_dir [file dirname [file normalize [info script]]]
set repo_dir   [file normalize [file join $script_dir ..]]
set build_dir  [file join $repo_dir build]

if {[file exists $build_dir]} {
    file delete -force $build_dir
}
file mkdir $build_dir
create_project object_following_robot $build_dir -part xc7a35tcpg236-1 -force
set_property target_language VHDL [current_project]
set_property simulator_language Mixed [current_project]

set rtl_files [list \
    [file join $repo_dir rtl ultrasonic_controller.vhd] \
    [file join $repo_dir rtl servo_controller.vhd] \
    [file join $repo_dir rtl motor_controller.vhd] \
    [file join $repo_dir rtl object_following_top.vhd]]

add_files -norecurse $rtl_files
add_files -fileset constrs_1 -norecurse [file join $repo_dir constraints basys3.xdc]
add_files -fileset sim_1 -norecurse [file join $repo_dir sim tb_ultrasonic_controller.vhd]

set_property file_type {VHDL 2008} [get_files -of_objects [get_filesets sources_1]]
set_property file_type {VHDL 2008} [get_files -of_objects [get_filesets sim_1]]
set_property top object_following_top [get_filesets sources_1]
set_property top tb_ultrasonic_controller [get_filesets sim_1]

update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
save_project_as object_following_robot $build_dir -force

puts "Created project: [file join $build_dir object_following_robot.xpr]"

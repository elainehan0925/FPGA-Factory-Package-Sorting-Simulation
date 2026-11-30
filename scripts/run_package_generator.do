set repo_root [file normalize [file join [file dirname [info script]] ..]]
cd $repo_root
if {![file isdirectory work]} {vlib work}
vmap work work
vlog src/package_generator/PackageGenerator.v tb/package_generator/testbench_package_generator.v
vsim work.testbench_package_generator
add wave sim:/testbench_package_generator/*
add wave sim:/testbench_package_generator/dut/random1
add wave sim:/testbench_package_generator/dut/random2
add wave -radix hexadecimal sim:/testbench_package_generator/dut/lfsr1
add wave -radix hexadecimal sim:/testbench_package_generator/dut/lfsr2
run -all
wave zoom full

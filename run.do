if {![file isdirectory work]} {vlib work}
vlog -timescale 1ns/100ps count_div2.v count_par.v coder.v coder_light.v traffic_fsm.v main.v
vlog count_div2_tb.v count_par_tb.v coder_tb.v coder_light_tb.v traffic_fsm_tb.v main_tb.v

set benches {count_div2_tb count_par_tb coder_tb coder_light_tb traffic_fsm_tb main_tb}
if {[info exists 1]} {set benches [list $1]}
foreach tb $benches {
    quit -sim
    vsim -onfinish stop -voptargs=+acc work.$tb
    add wave sim:/$tb/*
    if {$tb eq "main_tb"} {
        add wave sim:/main_tb/dut/clk_lw sim:/main_tb/dut/tick
        add wave -radix unsigned sim:/main_tb/dut/q sim:/main_tb/dut/state sim:/main_tb/dut/remaining
    }
    # End the original waveform tests just before their $stop.
    switch -- $tb {
        count_div2_tb {run 499 ns}
        count_par_tb  {run 279 ns}
        coder_tb      {run 3199 ns}
        default {
            run -all
            if {[examine -radix decimal sim:/$tb/errors] != 0} {
                error "FAIL $tb"
            }
        }
    }
    wave zoom full
}

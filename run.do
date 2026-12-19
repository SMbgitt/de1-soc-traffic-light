if {![file isdirectory work]} {vlib work}
vlog -timescale 1ns/100ps count_div2.v coder.v coder_light.v traffic_fsm.v main.v
vlog count_div2_tb.v coder_tb.v coder_light_tb.v traffic_fsm_tb.v main_tb.v

set benches {count_div2_tb coder_tb coder_light_tb traffic_fsm_tb main_tb}
if {[info exists 1]} {set benches [list $1]}
foreach tb $benches {
    quit -sim
    vsim -onfinish stop -voptargs=+acc work.$tb
    add wave sim:/$tb/*
    if {$tb eq "main_tb" || $tb eq "traffic_fsm_tb"} {
        set path sim:/$tb/dut
        if {$tb eq "main_tb"} {
            add wave sim:/main_tb/dut/clk_1hz
            set path sim:/main_tb/dut/core/fsm
        }
        add wave -radix unsigned $path/state $path/cnt $path/remaining
        add wave -radix binary $path/car $path/turn $path/walk
    }
    switch -- $tb {
        count_div2_tb {run 499 ns}
        coder_tb      {run 3199 ns}
        default {
            run -all
            if {$tb eq "coder_light_tb" && [examine -radix decimal sim:/$tb/errors] != 0} {
                error "FAIL $tb"
            }
        }
    }
    wave zoom full
}

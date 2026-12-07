clear -all
file mkdir ../reports

check_superlint -init
config_rtlds -rule -enable -domain {LINT AUTO_FORMAL}

analyze -sv12 ../rtl/arbiter_improved.sv
elaborate -top rr_arbiter_4port

clock clk
reset -expression {!rst_n}

check_superlint -extract
check_superlint -prove

check_superlint -report -violation -property -detailed -include_design_build \
    -file ../reports/jg_aep_improved.rpt -force

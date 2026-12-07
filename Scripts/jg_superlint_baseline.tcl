clear -all
file mkdir ../reports

check_superlint -init
config_rtlds -rule -enable -domain {LINT AUTO_FORMAL}

analyze -sv12 ../rtl/arbiter_baseline.sv
elaborate -top rr_arbiter_4port

clock clk
reset -expression {!rst_n}

check_superlint -extract
catch {check_superlint -prove} prove_err
if {$prove_err ne ""} {
    puts "INFO: check_superlint -prove stopped with: $prove_err"
}

check_superlint -report -violation -property -detailed -include_design_build \
    -file ../reports/jg_aep_baseline.rpt -force

clear -all
file mkdir ../reports

analyze -sv12 ../rtl/arbiter_baseline.sv ../sva/arbiter_sva.sv ../sva/arbiter_bind.sv
elaborate -top rr_arbiter_4port

# Break Bug 1 (combinational loop) for FPV only so Bugs 2 & 3 can be proved/failed.
# Bug 1 itself is still caught and reported by jg_superlint_baseline.tcl.
stopat mask_eff

clock clk
reset -expression {!rst_n}

assume -name asm_break_combo_loop {mask_eff == mask_q}

get_design_info -file ../reports/jg_design_info_baseline.rpt -force
prove -all
report -summary -file ../reports/jg_fpv_baseline_summary.rpt -force
report -all -file ../reports/jg_fpv_baseline_details.rpt -force

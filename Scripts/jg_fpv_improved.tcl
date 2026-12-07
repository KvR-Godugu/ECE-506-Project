clear -all
file mkdir ../reports

analyze -sv12 ../rtl/arbiter_improved.sv ../sva/arbiter_sva.sv ../sva/arbiter_bind.sv
elaborate -top rr_arbiter_4port

clock clk
reset -expression {!rst_n}

get_design_info -file ../reports/jg_design_info_improved.rpt -force
prove -all
report -summary -file ../reports/jg_fpv_improved_summary.rpt -force
report -all -file ../reports/jg_fpv_improved_details.rpt -force

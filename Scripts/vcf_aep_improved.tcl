file mkdir ../reports
set_app_var fml_mode_on true
set_fml_appmode AEP

read_file -top rr_arbiter_4port -format sverilog -aep all {
    ../rtl/arbiter_improved.sv
}

create_clock clk -period 100
create_reset rst_n -sense low

sim_run -stable
sim_save_reset

check_fv_setup -block
report_fv_setup -list > ../reports/vcf_comb_loop_improved.rpt

check_fv -block
report_fv -list > ../reports/vcf_aep_improved.rpt

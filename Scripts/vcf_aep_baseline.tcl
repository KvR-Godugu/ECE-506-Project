set_fml_appmode AEP
set_fml_var fml_aep_unique_name true

set_app_var fml_enable_fsm_report_complexity true
set_app_var fml_trace_auto_fsm_state_extraction true

read_file -top rr_arbiter_4port -format sverilog -aep all -vcs {../rtl/arbiter_baseline.sv}


create_clock clk -period 100
create_reset rst_n -sense low

sim_run -stable
sim_save_reset

# Check and report combinational loop (Bug 1)
catch {check_fv_setup -block}
report_fv_setup -list > ../reports/vcf_comb_loop_baseline.rpt

# Check and report standard AEP properties
catch {check_fv -block}
report_fv -list > ../reports/vcf_aep_baseline.rpt

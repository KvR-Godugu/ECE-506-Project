set_fml_appmode FPV

read_file -top rr_arbiter_4port -format sverilog -sva {
    ../rtl/arbiter_improved.sv
    ../sva/arbiter_sva.sv
    ../sva/arbiter_bind.sv
}

create_clock clk -period 100
create_reset rst_n -sense low

sim_run -stable
sim_save_reset

check_fv -block
report_fv -list > ../reports/vcf_fpv_improved.rpt

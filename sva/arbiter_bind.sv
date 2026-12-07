//-----------------------------------------------------------------------------
// Non-intrusive SystemVerilog bind connecting arbiter_sva to rr_arbiter_4port
//-----------------------------------------------------------------------------
bind rr_arbiter_4port arbiter_sva u_arbiter_sva (
    .clk    (clk),
    .rst_n  (rst_n),
    .req    (req),
    .gnt    (gnt),
    .mask_q (mask_q)
);
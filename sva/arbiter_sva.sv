//-----------------------------------------------------------------------------
// Module      : arbiter_sva
// Description : Bound SVA Checker for 4-Port Round-Robin Arbiter
//-----------------------------------------------------------------------------
module arbiter_sva (
    input logic       clk,
    input logic       rst_n,
    input logic [3:0] req,
    input logic [3:0] gnt,
    input logic [3:0] mask_q
);

    default clocking cb @(posedge clk); endclocking
    default disable iff (!rst_n);

    // Flag active on the exact first cycle after reset deasserts
    logic rst_done_first_cycle;
    always_ff @(posedge clk) begin
        if (!rst_n)
            rst_done_first_cycle <= 1'b1;
        else
            rst_done_first_cycle <= 1'b0;
    end

    //-------------------------------------------------------------------------
    // Input Assumptions: Unserviced req[i] stays high until granted
    //-------------------------------------------------------------------------
    genvar i;
    generate
        for (i = 0; i < 4; i++) begin : gen_req_hold
            asm_req_hold: assume property (req[i] && !gnt[i] |=> req[i]);
        end
    endgenerate

    //-------------------------------------------------------------------------
    // SAFETY PROPERTIES (FPV)
    //-------------------------------------------------------------------------

    // 3. Reset State Check
    ast_reset_state: assert property (
        rst_done_first_cycle |-> (mask_q == 4'b1111)
    );

    // 4. Mutual Exclusion: At most one port granted per cycle
    ast_mutex_grant: assert property (
        $onehot0(gnt)
    );

    // 5. No Spurious Grant: Grant only if requested
    ast_valid_grant: assert property (
        (gnt & ~req) == 4'b0000
    );

    // 6. Deadlock Freedom: Any active request must produce a grant
    ast_no_deadlock: assert property (
        (|req) |-> (|gnt)
    );

    // 7. Priority Rotation: Granted port cannot win next cycle if others wait
    ast_rr_rotation: assert property (
        (gnt != 4'b0000) && ((req & ~gnt) != 4'b0000)
        |=> ((gnt & $past(gnt)) == 4'b0000)
    );

    //-------------------------------------------------------------------------
    // LIVENESS PROPERTIES (LTL - Starvation Freedom)
    //-------------------------------------------------------------------------

    // 8. Port 0 Starvation Check
    ast_live_port0: assert property (
        req[0] |-> s_eventually (gnt[0])
    );

    // 9. Port 1 Starvation Check
    ast_live_port1: assert property (
        req[1] |-> s_eventually (gnt[1])
    );

    // 10. Port 2 Starvation Check
    ast_live_port2: assert property (
        req[2] |-> s_eventually (gnt[2])
    );

    // 11. Port 3 Starvation Check
    ast_live_port3: assert property (
        req[3] |-> s_eventually (gnt[3])
    );

    //-------------------------------------------------------------------------
    // FUNCTIONAL REACHABILITY COVER
    //-------------------------------------------------------------------------

    // 12. Full 4-port round-robin sequence under full load
    cov_full_rr: cover property (
        (req == 4'b1111 && gnt == 4'b0001) ##1
        (req == 4'b1111 && gnt == 4'b0010) ##1
        (req == 4'b1111 && gnt == 4'b0100) ##1
        (req == 4'b1111 && gnt == 4'b1000)
    );

endmodule
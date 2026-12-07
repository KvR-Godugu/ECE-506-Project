//-----------------------------------------------------------------------------
// Module      : rr_arbiter_4port (Baseline RTL)
// Description : Naive 4-Port Round-Robin Arbiter with 3 baseline bugs:
//               1. Combinational feedback loop on mask_eff when mask_q == 0
//               2. Deadlock on mask exhaustion (no unmasked fallback)
//               3. Starvation on Ports 1-3 (Port 0 is never masked out)
//-----------------------------------------------------------------------------
module rr_arbiter_4port (
    input  logic       clk,
    input  logic       rst_n,
    input  logic [3:0] req,
    output logic [3:0] gnt
);

    logic [3:0] mask_q;
    logic [3:0] mask_next;
    logic [3:0] mask_eff;
    logic [3:0] req_masked;

    // BUG 1: Combinational feedback loop (gnt feeds back into mask_eff)
    always_comb begin
        if (mask_q == 4'b0000)
            mask_eff = {gnt[2:0], gnt[3]};
        else
            mask_eff = mask_q;
    end

    // BUG 2: No fallback to raw req when mask_q == 4'b0000 (causes deadlock)
    assign req_masked = req & mask_eff;

    // Single-path priority encoder
    always_comb begin
        if (!rst_n) begin
            gnt = 4'b0000;
        end else if (req_masked[0]) begin
            gnt = 4'b0001;
        end else if (req_masked[1]) begin
            gnt = 4'b0010;
        end else if (req_masked[2]) begin
            gnt = 4'b0100;
        end else if (req_masked[3]) begin
            gnt = 4'b1000;
        end else begin
            gnt = 4'b0000;
        end
    end

    // Next-state mask update
    always_comb begin
        if (mask_q == 4'b0000) begin
            mask_next = 4'b1111;
        end else begin
            case (gnt)
                // BUG 3: Fails to mask Port 0 -> Port 0 starves Ports 1-3
                4'b0001: mask_next = 4'b1111;
                4'b0010: mask_next = 4'b1100;
                4'b0100: mask_next = 4'b1000;
                4'b1000: mask_next = 4'b0000;
                default: mask_next = 4'b1111;
            endcase
        end
    end

    // Synchronous active-low reset priority mask register
    always_ff @(posedge clk) begin
        if (!rst_n)
            mask_q <= 4'b1111;
        else
            mask_q <= mask_next;
    end

endmodule
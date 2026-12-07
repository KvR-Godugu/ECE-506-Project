//-----------------------------------------------------------------------------
// Module      : rr_arbiter_4port (Improved RTL)
// Description : Thermometer-Masked Dual-Path 4-Port Round-Robin Arbiter
//               Fixes:
//               1. Breaks combinational loop (mask_q registered on posedge clk)
//               2. Dual-path masked + unmasked encoders eliminate deadlock
//               3. Proper thermometer mask rotation eliminates starvation
//-----------------------------------------------------------------------------
module rr_arbiter_4port (
    input  logic       clk,
    input  logic       rst_n,
    input  logic [3:0] req,
    output logic [3:0] gnt
);

    logic [3:0] mask_q;
    logic [3:0] mask_next;
    logic [3:0] req_masked;
    logic [3:0] gnt_masked;
    logic [3:0] gnt_unmasked;

    // Apply registered priority mask
    assign req_masked = req & mask_q;

    // Path 1: Masked Priority Encoder
    always_comb begin
        if (req_masked[0])      gnt_masked = 4'b0001;
        else if (req_masked[1]) gnt_masked = 4'b0010;
        else if (req_masked[2]) gnt_masked = 4'b0100;
        else if (req_masked[3]) gnt_masked = 4'b1000;
        else                    gnt_masked = 4'b0000;
    end

    // Path 2: Unmasked Priority Encoder (same-cycle wrap-around fallback)
    always_comb begin
        if (req[0])             gnt_unmasked = 4'b0001;
        else if (req[1])        gnt_unmasked = 4'b0010;
        else if (req[2])        gnt_unmasked = 4'b0100;
        else if (req[3])        gnt_unmasked = 4'b1000;
        else                    gnt_unmasked = 4'b0000;
    end

    // Output Mux: Use masked grant if any masked req is active, else unmasked
    always_comb begin
        if (!rst_n)
            gnt = 4'b0000;
        else if (|req_masked)
            gnt = gnt_masked;
        else
            gnt = gnt_unmasked;
    end

    // Next-state thermometer mask logic (decoupled through flip-flop)
    always_comb begin
        case (gnt)
            4'b0001: mask_next = 4'b1110; // Next priority: Port 1
            4'b0010: mask_next = 4'b1100; // Next priority: Port 2
            4'b0100: mask_next = 4'b1000; // Next priority: Port 3
            4'b1000: mask_next = 4'b0000; // Wrap around to Port 0
            default: mask_next = mask_q;  // Idle: hold current mask
        endcase
    end

    // Synchronous active-low reset priority mask register
    always_ff @(posedge clk) begin
        if (!rst_n)
            mask_q <= 4'b1111;
        else
            mask_q <= mask_next;
    end

endmodule
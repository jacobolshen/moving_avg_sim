module moving_avg (
    input  logic        clk,
    input  logic        rst,

    // Input stream (AXI4-Stream style)
    input  logic [15:0] in_data,
    input  logic        in_valid,
    output logic        in_ready,

    // Output stream
    output logic [15:0] out_data,
    output logic        out_valid,
    input  logic        out_ready
);

    // Shift register holding the last 4 samples
    logic [15:0] s0, s1, s2;
    logic [17:0] sum; // 18 bits so adding four 16-bit numbers never overflows

    // We can accept new data if our output is empty OR the next module is taking it right now
    assign in_ready = !out_valid || out_ready;

    // Combinational math: add the 3 oldest stored samples + the new incoming sample
    always_comb begin
        sum = s0 + s1 + s2 + in_data;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            s0        <= 16'd0;
            s1        <= 16'd0;
            s2        <= 16'd0;
            out_data  <= 16'd0;
            out_valid <= 1'b0;
        end else if (in_valid && in_ready) begin
            // Handshake happened! Shift in new data and register the output
            s2        <= s1;
            s1        <= s0;
            s0        <= in_data;
            out_data  <= sum[17:2]; // Divide by 4 by dropping the bottom 2 bits
            out_valid <= 1'b1;
        end else if (out_ready) begin
            // No new input arrived, and downstream took our old output
            out_valid <= 1'b0;
        end
    end

endmodule

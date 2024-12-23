module gf_mult_128_serial #(
    parameter POLY = 129'h100000000000000000000000000000087
)(
    input  wire         clk,
    input  wire         start,
    input  wire [127:0] A_in,
    input  wire [127:0] B_in,
    output reg  [127:0] C_out,
    output reg          done
);

    reg [127:0] A_reg, B_reg, R_reg;
    reg [7:0]   cnt; 

    wire [127:0] poly_mask = POLY[127:0];

    reg [1:0] state;
    localparam IDLE = 2'd0,
               RUN  = 2'd1,
               DONE = 2'd2;

    always @(posedge clk) begin
        case (state)
            IDLE: begin
                done <= 1'b0;
                if (start) begin
                    A_reg <= A_in;
                    B_reg <= B_in;
                    R_reg <= 128'b0;
                    cnt   <= 8'd128;
                    state <= RUN;
                end
            end

            RUN: begin
                if (B_reg[0] == 1'b1) begin
                    R_reg <= R_reg ^ A_reg;
                end

                B_reg <= B_reg >> 1;

                if (A_reg[127] == 1'b1) begin
                    A_reg <= (A_reg << 1) ^ poly_mask;
                end else begin
                    A_reg <= (A_reg << 1);
                end

                cnt <= cnt - 1;
                if (cnt == 1) begin
                    state <= DONE;
                end
            end

            DONE: begin
                C_out <= R_reg;
                done  <= 1'b1;
                if (!start) state <= IDLE;
            end

            default: state <= IDLE;
        endcase
    end

endmodule



`timescale 1ns/1ps

module gf_mult_128_serial_tb;

    localparam CLK_PERIOD = 10; 

    localparam POLY = 129'h100000000000000000000000000000087;

    reg              clk;
    reg              start;
    reg  [127:0]     A_in;
    reg  [127:0]     B_in;
    wire [127:0]     C_out;
    wire             done;

    gf_mult_128_serial #(
        .POLY(POLY)
    ) dut (
        .clk   (clk),
        .start (start),
        .A_in  (A_in),
        .B_in  (B_in),
        .C_out (C_out),
        .done  (done)
    );

    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    initial begin
        start = 0;
        A_in  = 0;
        B_in  = 0;

        #(2*CLK_PERIOD);

        A_in  = 128'h1;
        B_in  = 128'h1;

        start = 1;
        @(posedge clk);
        start = 0;

        wait (done == 1);
        @(posedge clk);
        $display("Test #1: A=1, B=1 => C_out = %h (expected 000...001)", C_out);

        A_in = 128'h00000000000000000000000000001234;
        B_in = 128'h0000000000000000000000000000ABCD;

        start = 1;
        @(posedge clk);
        start = 0;

        wait (done == 1);
        @(posedge clk);

        $display("Test #2: A=0x1234, B=0xABCD => C_out = %h", C_out);

        A_in = 128'h1234567890ABCDEF1234567890ABCDEF;
        B_in = 128'h0xFEDCBA0987654321FEDCBA0987654321;

        start = 1;
        @(posedge clk);
        start = 0;

        wait (done == 1);
        @(posedge clk);

        $display("Test #3: A=%h, B=%h => C_out=%h", A_in, B_in, C_out);

        
        $display("All tests completed.");
        $stop;
    end

endmodule

module gf_mult_128_serial #(
    parameter POLY = 129'h100000000000000000000000000000087
)(
    input  wire         clk,
    input  wire         rst,
    input  wire         start,
    input  wire [127:0] A_in,
    input  wire [127:0] B_in,
    output reg  [127:0] C_out,
    output reg          done
);

    reg [127:0] A_reg, B_reg, R_reg;
    reg [7:0]   cnt;  
   
    wire [127:0] poly_mask = POLY[127:0];
    integer i;

    reg [1:0] state;
    localparam IDLE = 2'd0,
               RUN  = 2'd1,
               DONE = 2'd2;

    always @(posedge clk, posedge rst) begin
        if (rst) begin
            state<=IDLE;
        end else begin
            case (state)
                IDLE: begin
                    done <= 1'b0;
                    if (start) begin
                        for (i=0 ; i<128 ; i=i+1) begin
                            A_reg[i] = A_in[127-i];
                            B_reg[i] = B_in[127-i];
                        end
                        $display ("a:%h, b:%h", A_reg, B_reg);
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
                    for (i=0 ; i<128 ; i=i+1) begin
                        C_out[i] = R_reg[127-i];
                    end
                    done  <= 1'b1;
                    if (!start) state <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule

`timescale 1ns/1ps

module tb_gf_mult_128_serial;

    localparam CLK_PERIOD = 10; 
    localparam POLY = 129'h100000000000000000000000000000087;

    reg              clk;
    reg              rst;  
    reg              start;
    reg  [127:0]     A_in;
    reg  [127:0]     B_in;
    wire [127:0]     C_out;
    wire             done;

    gf_mult_128_serial #(
        .POLY(POLY)
    ) dut (
        .clk   (clk),
        .rst   (rst),  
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
        rst = 1;  
        start = 0;
        A_in  = 0;
        B_in  = 0;

        #(2*CLK_PERIOD);
        rst = 0;  

        A_in  = 128'h1;
        B_in  = 128'h1;

        start = 1;
        @(posedge clk);
        start = 0;

        wait (done == 1);
        @(posedge clk);
        $display("Test #1: A=1, B=1 => C_out = %h (expected 000...001)", C_out);

        A_in = 128'h0xfeedfacedeadbeeffeedfacedeadbeef;
        B_in = 128'h0xb83b533708bf535d0aa6e52980d53b78;

        start = 1;
        @(posedge clk);
        start = 0;

        wait (done == 1);
        @(posedge clk);
        $display("Test #2: A=%h, B=%h => C_out = %h",A_in, B_in, C_out);

        A_in = 128'hfeebdaedecafdeeffeebdaedecafdeef;
        B_in = 128'h87b35d08925e6aa0d535fb807335b38b;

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




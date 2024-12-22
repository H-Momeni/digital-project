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

    // We'll keep:
    //   A_reg: current "A" value (128 bits)
    //   B_reg: current "B" value (128 bits)
    //   R_reg: accumulated result (128 bits)
    //   cnt:   how many bits left to process

    reg [127:0] A_reg, B_reg, R_reg;
    reg [7:0]   cnt;  // enough bits to count up to 128

    // The irreducible polynomial's top bit is x^128,
    // so we only need to XOR with the lower 128 bits 
    // (i.e. bits 127..0) whenever the "overflow" bit was 1.
    //
    // For p(x) = x^128 + x^7 + x^2 + x + 1, that means
    // poly_mask = 1 << 7 ^ 1 << 2 ^ 1 << 1 ^ 1 << 0
    // But let's extract it from POLY:
    wire [127:0] poly_mask = POLY[127:0];

    // We'll run a simple state machine:
    // IDLE -> RUN (128 cycles) -> DONE -> IDLE...
    reg [1:0] state;
    localparam IDLE = 2'd0,
               RUN  = 2'd1,
               DONE = 2'd2;

    always @(posedge clk) begin
        case (state)
            IDLE: begin
                done <= 1'b0;
                if (start) begin
                    // Load inputs and initialize
                    A_reg <= A_in;
                    B_reg <= B_in;
                    R_reg <= 128'b0;
                    cnt   <= 8'd128;
                    state <= RUN;
                end
            end

            RUN: begin
                // 1) If LSB of B_reg is 1, XOR A_reg into R_reg
                if (B_reg[0] == 1'b1) begin
                    R_reg <= R_reg ^ A_reg;
                end

                // 2) Shift B_reg right by 1
                B_reg <= B_reg >> 1;

                // 3) Shift A_reg left by 1 => multiply by x
                //    If the top bit was 1, XOR with poly_mask
                //    (like an LFSR feedback).
                if (A_reg[127] == 1'b1) begin
                    // shift left, then XOR with poly_mask
                    A_reg <= (A_reg << 1) ^ poly_mask;
                end else begin
                    A_reg <= (A_reg << 1);
                end

                // Decrement counter
                cnt <= cnt - 1;
                if (cnt == 1) begin
                    // After 128 shifts, we're done
                    state <= DONE;
                end
            end

            DONE: begin
                // Output the result
                C_out <= R_reg;
                done  <= 1'b1;
                // Remain in DONE until start is pulsed again
                if (!start) state <= IDLE;
            end

            default: state <= IDLE;
        endcase
    end

endmodule



`timescale 1ns/1ps

module gf_mult_128_serial_tb;

    // Testbench parameters
    localparam CLK_PERIOD = 10; // 10 ns => 100 MHz

    // DUT parameters
    localparam POLY = 129'h100000000000000000000000000000087;

    // DUT I/O
    reg              clk;
    reg              start;
    reg  [127:0]     A_in;
    reg  [127:0]     B_in;
    wire [127:0]     C_out;
    wire             done;

    // Instantiate the DUT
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

    // Generate clock
    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    // Test procedure
    initial begin
        // Initialize signals
        start = 0;
        A_in  = 0;
        B_in  = 0;

        // Wait a couple of cycles
        #(2*CLK_PERIOD);

        //----------------------------------------------------------------------
        // 1) Simple test #1: A=1, B=1 => result should be 1 in GF(2^128)
        //----------------------------------------------------------------------
        A_in  = 128'h1;
        B_in  = 128'h1;

        // Kick off multiplication
        start = 1;
        @(posedge clk); // one clock
        start = 0;

        // Wait until done
        wait (done == 1);
        @(posedge clk); // one extra clock to latch C_out

        $display("Test #1: A=1, B=1 => C_out = %h (expected 000...001)", C_out);

        //----------------------------------------------------------------------
        // 2) Test #2: A= 0x1234, B= 0xABCD  (arbitrary small test in 128 bits)
        //    We'll place them in the low 16 bits for simplicity
        //----------------------------------------------------------------------
        A_in = 128'h00000000000000000000000000001234;
        B_in = 128'h0000000000000000000000000000ABCD;

        // Kick off multiplication
        start = 1;
        @(posedge clk);
        start = 0;

        // Wait until done
        wait (done == 1);
        @(posedge clk);

        $display("Test #2: A=0x1234, B=0xABCD => C_out = %h", C_out);

        //----------------------------------------------------------------------
        // 3) Test #3: Random test
        //----------------------------------------------------------------------
        A_in = 128'h1234567890ABCDEF1234567890ABCDEF; // 32-bit random
        B_in = 128'h0xFEDCBA0987654321FEDCBA0987654321; // 32-bit random
        // For more thorough randoms, you might want to build 128 bits from multiple $random calls.

        start = 1;
        @(posedge clk);
        start = 0;

        wait (done == 1);
        @(posedge clk);

        $display("Test #3: A=%h, B=%h => C_out=%h", A_in, B_in, C_out);

        //----------------------------------------------------------------------
        // End of tests
        //----------------------------------------------------------------------
        $display("All tests completed.");
        $stop; // End simulation
    end

endmodule

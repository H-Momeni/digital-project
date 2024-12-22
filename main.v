module gf_mult_4 (
    input  wire [3:0] A,  // 4-bit input A
    input  wire [3:0] B,  // 4-bit input B
    output reg  [3:0] C   // 4-bit output C
);

    // Irreducible polynomial: p(x) = x^4 + x + 1 (binary: 10011)
    localparam [4:0] IRRED = 5'b10011; // 5 bits to represent x^4 + x + 1

    // Intermediate product can be up to 8 bits (4 bits + 4 bits)
    reg [7:0] P;

    integer i, j;

    always @* begin
        // 1) Multiply A and B (carry-less)
        P = 8'b0; // Initialize the product
        for (i = 0; i < 4; i = i + 1) begin
            if (B[i] == 1'b1) begin
                // Shift A left by i and XOR
                P = P ^ ({4'b0, A} << i);
            end
        end

        // 2) Reduce modulo the polynomial x^4 + x + 1
        //    (i.e., ensure the final polynomial degree < 4)
        for (j = 7; j >= 4; j = j - 1) begin
            if (P[j] == 1'b1) begin
                // Align IRRED’s highest bit (4) with current highest bit j
                // Then XOR it out of P
                P = P ^ (IRRED << (j - 4));
            end
        end

        // The final reduced 4-bit value
        C = P[3:0];
    end

endmodule

module gf_mult_128 (
    input  wire [127:0] A,
    input  wire [127:0] B,
    output reg  [127:0] C
);

    // ---------------------------------------------------------
    // Irreducible polynomial:
    //   p(x) = x^128 + x^7 + x^2 + x + 1
    //
    // We store this in 129 bits so we can refer to bit 128 down to bit 0.
    //   IRRED[128] = 1  => x^128
    //   IRRED[7]   = 1  => x^7
    //   IRRED[2]   = 1  => x^2
    //   IRRED[1]   = 1  => x^1
    //   IRRED[0]   = 1  => x^0
    //
    // All other bits = 0
    // ---------------------------------------------------------
    localparam [128:0] IRRED = 129'h100000000000000000000000000000087;

    // Intermediate product can be up to 256 bits
    reg [255:0] P;

    integer i, j;

    always @* begin
        // 1) Multiply A and B (carry-less)
        P = 256'b0;
        for (i = 0; i < 128; i = i + 1) begin
            if (B[i] == 1'b1) begin
                // Shift A left by i and XOR
                // Move A into the upper half so we can shift fully up to 127 bits
                P = P ^ ( ( {128'b0, A} ) << i );
            end
        end

        // 2) Reduce modulo the polynomial x^128 + x^7 + x^2 + x + 1
        //    (i.e. ensure the final polynomial degree < 128)
        for (j = 255; j >= 128; j = j - 1) begin
            if (P[j] == 1'b1) begin
                // Align IRRED’s highest bit (128) with current highest bit j
                // Then XOR it out of P
                P = P ^ ( IRRED << (j - 128) );
            end
        end

        // The final reduced 128-bit value
        C = P[127:0];
    end

endmodule


`timescale 1ns / 1ps

module tb_gf_mult_128;

    // Inputs
    reg [127:0] A;
    reg [127:0] B;

    // Output
    wire [127:0] C;

    // Instantiate the GF multiplier module
    gf_mult_128 uut (
        .A(A),
        .B(B),
        .C(C)
    );

    // Testbench logic
    initial begin
        // Initialize inputs
        A = 128'h0x1234567890ABCDEF1234567890ABCDEF; // 11 in binary
        B = 128'h0xFEDCBA0987654321FEDCBA0987654321; // 6 in binary

        // Wait for a few time units to observe the output
        #10;

        // Display the results
        $display("A = %b, B = %b, C = %h", A, B, C);

        // Finish simulation
        #10 $finish;
    end

endmodule


`timescale 1ns / 1ps

module tb_gf_mult_4;

    // Inputs
    reg [3:0] A;
    reg [3:0] B;

    // Output
    wire [3:0] C;

    // Instantiate the GF multiplier module
    gf_mult_128 uut (
        .A(A),
        .B(B),
        .C(C)
    );

    // Testbench logic
    initial begin
        // Initialize inputs
        A = 4'b1011; // 11 in binary
        B = 4'b0110; // 6 in binary

        // Wait for a few time units to observe the output
        #10;

        // Display the results
        $display("A = %b, B = %b, C = %h", A, B, C);

        // Finish simulation
        #10 $finish;
    end

endmodule

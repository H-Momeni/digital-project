
module gf_mult_128 (
    input  wire [127:0] A,
    input  wire [127:0] B,
    output reg  [127:0] C
);

   
    localparam [128:0] IRRED = 129'h100000000000000000000000000000087;

    reg [255:0] P;

    integer i, j;

    always @* begin
        P = 256'b0;
        for (i = 0; i < 128; i = i + 1) begin
            if (B[i] == 1'b1) begin
                P = P ^ ( ( {128'b0, A} ) << i );
            end
        end

        for (j = 255; j >= 128; j = j - 1) begin
            if (P[j] == 1'b1) begin
                P = P ^ ( IRRED << (j - 128) );
            end
        end

        C = P[127:0];
    end

endmodule


`timescale 1ns / 1ps

module tb_gf_mult_128;

    reg [127:0] A;
    reg [127:0] B;

    wire [127:0] C;

    gf_mult_128 uut (
        .A(A),
        .B(B),
        .C(C)
    );

    initial begin
        A = 128'h1234567890ABCDEF1234567890A0343A;
        B = 128'hFEDCBA0987654321E2585A0987654321;

        #10;

        $display("A = %h, B = %h, C = %h", A, B, C);

        #10 $finish;
    end

endmodule


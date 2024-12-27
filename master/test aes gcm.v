`timescale 1ns / 1ps

module AesGcmEnc_tb();

    // Inputs
    reg clk;
    reg rst;
    reg keyReady;
    reg [127:0] key;
    reg txFull;
    reg rxEmpty;
    reg [127:0] rxData;

    // Outputs
    wire keyUsed;
    wire [127:0] txData;
    wire txPush;
    wire finish;
    wire rxPop;

    // Instantiate the Unit Under Test (UUT)
    AesGcmEnc uut (
        .clk(clk),
        .rst(rst),
        .keyUsed(keyUsed),
        .keyReady(keyReady),
        .key(key),
        .txFull(txFull),
        .txData(txData),
        .txPush(txPush),
        .finish(finish),
        .rxEmpty(rxEmpty),
        .rxData(rxData),
        .rxPop(rxPop)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk; // 100MHz clock

    // Test vector input
    reg [127:0] test_data [0:15];
    integer i;

    initial begin
        // Initialize inputs
        rst = 1;
        keyReady = 0;
        key = 128'h00000000000000000000000000000000;
        txFull = 0;
        rxEmpty = 1;
        rxData = 128'h00000000000000000000000000000000;

        // Load test data (truncated for demonstration)
        test_data[0] = 128'hfeedfacedeadbeeffeedfacedeadbeef;
        test_data[1] = 128'h00000000000000000000000000000003;
        test_data[2] = 128'h123456789abcdef0123456789abcdef0;
        test_data[3] = 128'hfedcba9876543210fedcba9876543210;

        // Reset sequence
        #20 rst = 0;
        
        // Key ready simulation
        #10 key = 128'hfeffe9928665731c6d6a8f9467308308;
        keyReady = 1;
        #100
        txFull=0;
        
        // Simulate receiving data
        for (i = 0; i < 4;) begin
            @(posedge clk);
            rxEmpty = 0;
            rxData = test_data[i];
            // @(posedge clk);
            rxEmpty = 0;
            if (txPush==1) begin
                i=i+1;
            end
        end

        // Finish test
        #1000 $stop;
    end

    // Monitor signals
    initial begin
        $monitor("Time: %0t | State: %0d | keyUsed: %b | txData: %h | txPush: %b | finish: %b | rxPop: %b", 
                 $time, uut.state, keyUsed, txData, txPush, finish, rxPop);
    end

endmodule

`timescale 1ns / 1ps

module tb_AesGcmEnc;

    // Testbench signals
    reg clk;
    reg rst;
    // reg keyUsed;
    reg keyReady;
    reg [127:0] key;
    reg txFull;
    reg rxEmpty;
    reg [127:0] rxData;

    // Outputs
    wire [127:0] txData;
    wire txPush;
    wire finish;
    wire rxPop;
    wire keyUsed;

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
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 100 MHz clock
    end

    // Test sequence
    initial begin
        // Initialize signals
        rst = 1;
        // keyUsed = 0;
        keyReady = 0;
        key = 128'hfeffe9928665731c6d6a8f9467308308; // Example key
        txFull = 0;
        rxEmpty = 1;
        rxData = 128'h0; // Example rxData

        // Release reset
        #10;
        rst = 0;

        // Test case 1: Key ready
        #10;
        keyReady = 1; // Indicate that the key is ready

        // Wait for a few clock cycles
        #200;
        keyReady = 0; // Reset keyReady

        // Test case 2: Check outputs after processing
        #10;
        txFull = 0; // Assume tx is not full
        rxEmpty = 0; // Assume rx is not empty

        // Test case 3: Simulate key usage
        #10;
        // keyUsed = 1; // Indicate that the key is no longer needed
        
        // Wait for a few clock cycles
        #30;

        // Finish simulation
        $finish;
    end

    // Monitor outputs
    initial begin
        $monitor("Time: %0t | txData: %h | txPush: %b | finish: %b | rxPop: %b", 
                 $time, txData, txPush, finish, rxPop);
    end

endmodule

`timescale 1ns/1ps

module AesGcmEnc_tb2;

    // Testbench parameters
    localparam CLK_PERIOD = 10; // 10ns clock period

    // Signals
    reg clk;
    reg rst;
    reg keyReady;
    reg [127:0] key;
    reg txFull;
    reg rxEmpty;
    reg [127:0] rxData;

    wire keyUsed;
    wire [127:0] txData;
    wire txPush;
    wire finish;
    wire rxPop;

    // Instantiate the DUT
    AesGcmEnc dut (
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
        forever #(CLK_PERIOD / 2) clk = ~clk;
    end

    // Testbench variables
    reg [127:0] input_data [0:3]; // Array to hold test data (for rxData)
    integer i;

    // Task to wait for txPush signal and display output
    task wait_for_txPush;
        begin
            wait(txPush); // Wait until txPush goes high
            @(posedge clk); // Wait one clock
            $display("txData: %h", txData);
        end
    endtask

    // Test sequence
    initial begin
        // Initialize signals
        rst = 1;
        keyReady = 0;
        key = 128'h0;
        txFull = 0;
        rxEmpty = 1;
        rxData = 128'h0;

        // Initialize test data
        input_data[0] = 128'hfeedfacedeadbeeffeedfacedeadbeef; // IV
        input_data[1] = 128'h00000000000000000000000000000003; // HL
        input_data[2] = 128'h123456789abcdef0123456789abcdef0; // PL
        input_data[3] = 128'hfedcba9876543210fedcba9876543210; // Header block 1
        // input_data[4] = 128'h33333333333333333333333333333333; // Header block 2
        // input_data[5] = 128'h44444444444444444444444444444444; // Payload block 1
        // input_data[6] = 128'h55555555555555555555555555555555; // Payload block 2
        // input_data[7] = 128'h00000000000000000000000000000000; // Dummy block

        // Reset the design
        #(2 * CLK_PERIOD);
        rst = 0;

        // Wait for reset to clear
        #(2 * CLK_PERIOD);

        // Step 1: Indicate the key is ready
        keyReady = 1;
        key = 128'hfeffe9928665731c6d6a8f9467308308; // Example key
        $display("Providing key: %h", key);

        // Wait for keyUsed to go high
        wait(keyUsed);
        keyReady = 0;
        $display("Key was used!");

        // Step 2: Provide data blocks to rxData
        rxEmpty = 0;
        for (i = 0; i < 8; i = i + 1) begin
            rxData = input_data[i];
            $display("Providing rxData: %h", rxData);

            // Wait for rxPop to go high
            wait(rxPop);
            @(posedge clk); // Wait one clock
        end

        // Step 3: Wait for txPush and observe txData
        for (i = 0; i < 4; i = i + 1) begin
            wait_for_txPush;
        end

        // Step 4: Wait for finish signal
        wait(finish);
        $display("Encryption complete!");

        // End simulation
        $stop;
    end

endmodule

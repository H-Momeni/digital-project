`define period 100 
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
    always #(`period/2) clk = ~clk;

    initial begin 
        // Initialize inputs
        clk = 1; 
        rst = 1;
        keyReady = 0;
        key = 128'h00000000000000000000000000000000;
        txFull = 0;
        rxEmpty = 1;
        rxData = 128'h00000000000000000000000000000000;

        #1; 

        // Reset deassert
        rst = 0; 
        key = 128'hfeffe9928665731c6d6a8f9467308308;
        keyReady = 1;
        rxEmpty = 0;
        rxData = 128'hfeedfacedeadbeeffeedface00000000;

        @(posedge clk); // Wait for second posedge
        #(`period/2);  
        wait (txPush);
        $display("txData: %h", txData);
        rxData = 128'h6;

        @(posedge clk); // Wait for third posedge
        #(`period/2);  
        wait (txPush);
        $display("txData: %h", txData);
        rxData = 128'h2;

        @(posedge clk); // Wait for fourth posedge
        #(`period/2);  
        wait (txPush);
        $display("txData: %h", txData);

        rxData = 128'h123456789abcdef0123456789abcdef0;

        @(posedge clk); // Wait for fourth posedge
        #(`period/2);  
        wait (txPush);
        $display("txData: %h", txData);

        rxData = 128'hfedcba9876543210fedcba9876543210;

        @(posedge clk); // Wait for fourth posedge
        #(`period/2);  
        wait (txPush);
        $display("txData: %h", txData);

        rxData = 128'hfedcba9876543210fedcba9876543210;

        @(posedge clk); // Wait for fourth posedge
        #(`period/2);  
        wait (txPush);
        $display("txData: %h", txData);

        rxData = 128'hdeadbeefdeadbeefdeadbeefdeadbeef;

        @(posedge clk); // Wait for fourth posedge
        #(`period/2);  
        wait (txPush);
        $display("txData: %h", txData);

        rxData = 128'hfeedfacedeadbeeffeedfacedeadbeef;

        @(posedge clk); // Wait for fourth posedge
        #(`period/2);  
        wait (txPush);
        $display("txData: %h", txData);

        @(posedge clk); // Wait for fourth posedge
        #(`period/2);  
        wait (txPush);
        $display("txData: %h", txData);

        $display ("done------------------------------------------"); 
       
        #`period; 
        $finish;
    end 
endmodule

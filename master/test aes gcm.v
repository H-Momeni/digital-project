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



`define period 10
module TA_TEST;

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

    reg [127:0] correctTxData, tempData, tempKey;

	integer keyFid, keyI, rxFid, rxI, txFid, txI;
	localparam numberOfPackets = 2;
	localparam totalNumberOfRxWords = 15;
	localparam totalNumberOfTxWords = 17;
	integer correct = 0, total = totalNumberOfTxWords;
	real point;
	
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
	
	always #(`period/2) clk = ~clk;

	initial begin
		clk = 1;
		rst = 0;
		#1;
		rst = 1;
		#1;
		rst = 0;
        rxEmpty = 1'b0;
        keyReady = 1'b1;
	end

	// assign rxEmpty = 1'b0;
	// assign keyReady = 1'b1;

	always @(posedge clk, posedge rst) begin
		if (rst)
			txFull <= 0;
		else begin
			if (txFull | txPush) txFull <= $urandom;
            
            rxData <= tempData;
            rxEmpty <= $urandom;
            if (rxEmpty) begin
                rxData = 128'b0;
            end else begin
                rxData = tempData;
            end

            //$display("rxEmpty:  %d, %h, %h", rxEmpty, rxData, tempData);

            key <= tempKey;
            keyReady <= $urandom;
            if (keyReady) begin
                key = tempKey;
            end else begin
                key = 128'b0;
            end

            //$display("key:  %d, %h, %h", keyReady, key, tempKey);
        end
	end

	always @(posedge clk, posedge rst) begin: readRxFile
		if (rst) begin
			rxFid = $fopen ("TA/net", "r");
			$fscanf (rxFid, "%h", tempData);
			rxData <= tempData;
			rxI <= 1;
		end
		else begin
			if (rxPop && rxI < totalNumberOfRxWords) begin
				$fscanf (rxFid, "%h", tempData);
				rxI <= rxI + 1;
				rxData <= tempData;
			end
		end
	end

	always @(posedge clk, posedge rst) begin: readKeyFile
		if (rst) begin
			keyFid = $fopen ("TA/key", "r");
			$fscanf (keyFid, "%h", tempKey);
			key <= tempKey;
			keyI <= 1;
		end
		else begin
			if (keyUsed && keyI < numberOfPackets) begin
				$fscanf (keyFid, "%h", tempKey);
				key <= tempKey;
				keyI <= keyI + 1;
			end
		end
	end

	always @(posedge clk, posedge rst) begin: readTxFile
		if (rst) begin
			// $display("reset in readTxFile block");
			txFid = $fopen ("TA/ctp", "r");
			correctTxData <= 128'd0;
			txI <= 0;
		end
		else begin
			// #1;
			if (txI < totalNumberOfTxWords) begin
				if (txPush && ~txFull) begin
					$fscanf (txFid, "%h", correctTxData);
					txI <= txI + 1;
					if (txData == correctTxData) begin
						correct = correct + 1;
                        $display("txData: %h, %d", txData, txI);
                    end else begin
						$display ("txData=%h, correctTxData=%h", txData, correctTxData);
						$stop;
					end
				end
			end
			else begin
				@(posedge clk);
				point = correct * 100 / total;
				$display ("grade1: %f", point);
				$finish;
			end
		end
	end

	initial begin: watchdog
		#(totalNumberOfRxWords * 10000 * `period);
		point = correct * 100 / total;
		$display ("grade2: %f", point);
		$finish;
	end

endmodule

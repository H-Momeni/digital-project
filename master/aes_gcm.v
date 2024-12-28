module AesGcmEnc (

    input clk,
    input rst,
    output reg keyUsed, // GCM tell the key generation module that the current key is no longer needed. Upon receiving this signal, key generator deasserts keyReady and starts generating the next key.
    input keyReady, // Key generator tells GCM that the next key is ready.
    input [127:0] key,
    input txFull,
    output reg [127:0] txData,
    output reg txPush,
    output reg finish,
    input rxEmpty,
    input [127:0] rxData,
    output reg  rxPop
);

    localparam reg [3:0] generateH_start=0 ;
    localparam reg [3:0] generateH_store=1 ;
    localparam reg [3:0] ivvalue=2 ;
    localparam reg [3:0] hl=3 ;
    localparam reg [3:0] pl=4 ;
    localparam reg [3:0] h=5 ;
    localparam reg [3:0] processpayload=6 ;

    // reg [1:0] flag=0;

    reg [3:0] state, nextstate ;
    reg [127:0] headerlen, nextheaderlen ;
    reg [127:0] payloadlen, nextpayloadelen ;
    reg [127:0] nextstorect, storect ;
    reg [127:0] hash, nexthash ;
    reg [127:0] iv, nextiv ;
    reg [127:0] aadata, nextaadata ;
    reg [1:0] flag = 0, nextflag ;



    reg [127:0] pt, k;   
    reg ptv, kv;         
    wire [127:0] ct;    
    wire ctv;

    aes aes_instance (
            .clk(clk), 
            .rstn(~rst), 
            .ptv(ptv), 
            .kv(kv), 
            .pt(pt), 
            .k(k), 
            .ct(ct), 
            .ctv(ctv)
    );

    reg              start;
    reg  [127:0]     A_in;
    reg  [127:0]     B_in;
    wire [127:0]     C_out;
    wire             done;

    localparam POLY = 129'h100000000000000000000000000000087;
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



    always @(*) begin
        txPush=0;
        rxPop=0;
        keyUsed=0;
        ptv=0;
        kv=0;
        start=0;
        nextheaderlen=headerlen;
        nextpayloadelen=payloadlen;
        // nextstorect=storect;
        nexthash=hash;
        nextiv=iv;
        nextaadata=aadata;
        nextstate=state;
        nextflag=flag;
        
        case (state)
            generateH_start:begin
                if (keyReady) begin
                    ptv=1;
                    kv=1;
                    pt=128'b0;
                    k=key;
                    nextstate=generateH_store;
                end
            end
            generateH_store:begin
                if (ctv==1) begin
                    // $display("i am here");
                    nexthash=ct;
                    nextstate=ivvalue;
                    $display("hash is :%h",ct);
                end
            end

            ivvalue:begin
                $display("done is: %b", done);
                if (rxEmpty == 0 && flag == 0) begin
                    nextiv=rxData;
                    txData=rxData;
                    nextflag=1;
                    A_in=hash;
                    B_in=rxData;
                    start=1; //start mul
                    $display("a is :%h - b is:%h",hash,rxData);

                end
                
                if (done==1 ) begin
                    

                    nextaadata=C_out;
                    $display("result is: %h, %d",nextaadata, txFull);
                    nextflag=2;
                    // nextstate=hl;
                end

                if (!txFull && flag == 2) begin
                    rxPop=1;
                    txPush=1;
                    nextflag=0;
                    nextstate=hl;
                    
                end
                
            end
            hl:begin
                $display("done is: %b", done);
                if (rxEmpty==0 && flag == 0) begin
                    nextheaderlen=rxData;
                   txData=rxData;
                    nextflag=1;
                    A_in=hash;
                    B_in=rxData ^ aadata;
                    start=1; //start mul
                    $display("a is :%h - b is:%h",hash,B_in);

                end
                if (done==1 ) begin
                    

                    nextaadata=C_out;
                    $display("result is: %h",nextaadata);
                    nextflag=2;
                    // nextstate=hl;
                end
                
                if (!txFull && flag == 2) begin
                    rxPop=1;
                    txPush=1;
                    nextflag=0;
                    nextstate=pl;
                end
            end

            pl:begin
                $display("done is: %b", done);
                if (rxEmpty==0 && flag == 0) begin
                    nextpayloadelen=rxData;
                   txData=rxData;
                    nextflag=1;
                    A_in=hash;
                    B_in=rxData ^ aadata;
                    start=1; //start mul
                    $display("a is :%h - b is:%h",hash,B_in);

                end
                if (done==1 ) begin
                    nextaadata=C_out;
                    $display("result is: %h",nextaadata);
                    nextflag=2;
                    // nextstate=hl;
                end
                
                if (!txFull && flag == 2) begin
                    rxPop=1;
                    txPush=1;
                    nextflag=0;

                    if (headerlen==3) begin
                        finish=1;
                        nextstate=processpayload;
                    end
                    else begin
                        nextstate=h;
                        
                    end
                end

            end

            h:begin
                $display("done is: %b", done);

                if (!rxEmpty && flag == 0) begin
                    txData=rxData;
                    nextflag=1;
                    A_in=hash;
                    B_in=rxData ^ aadata;
                    start=1; //start mul
                    $display("a is :%h - b is:%h",hash,B_in);

                end

                if (done==1 ) begin
                    nextaadata=C_out;
                    $display("result is: %h",nextaadata);
                    nextflag=2;
                    // nextstate=hl;
                end


                if (!txFull && flag == 2) begin
                    rxPop=1;
                    txPush=1;
                    nextheaderlen= headerlen-1;
                    nextflag=0;
                    if (headerlen==4) begin //daghigh nemidonam header len bayad chand bashe vali fek konam 4 doroste
                        finish=1;
                        nextstate=processpayload;
                    end
                end
                
               
            end
            
            
        endcase

        $display("state:%d,outh:%h, txpush:%d, flag:%d", nextstate,aadata, txPush, flag);
    end

    always @(posedge clk or posedge rst ) begin
        if (rst) begin
            state <= generateH_start;
            headerlen <=0;
            payloadlen<=0;
            // storect<=0;
            hash<=0;
            iv<=0;
            flag <=0;
            aadata<=0;
        end
        else begin
            headerlen<=nextheaderlen;
            payloadlen<=nextpayloadelen;
            // storect<=nextstorect;
            state <= nextstate;
            hash <= nexthash;
            iv<=nextiv;
            aadata<=nextaadata;
            flag<=nextflag;
            // if (!txFull && flag==2)
            //     flag<=0;

        end
    end

endmodule
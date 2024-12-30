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
    localparam reg [3:0] increaseiv=6 ;
    localparam reg [3:0] encryptcounter=7 ;
    localparam reg [3:0] processpayload=8 ;
    localparam reg [3:0] lastpayload=9 ;
    localparam reg [3:0] tag=10 ;



    // reg [1:0] flag=0;

    reg [3:0] state, nextstate ;
    reg [127:0] headerlen, nextheaderlen ;
    reg [127:0] payloadlen, nextpayloadelen ;
    // reg [127:0] nextstorect, storect ;
    reg [127:0] hash, nexthash ;
    reg [127:0] iv, nextiv ;
    reg [127:0] aadata, nextaadata ;
    reg [127:0] enccounter0, nextenccounter0 ;
    reg [127:0] enccounters, nextenccounters ;
    // reg [127:0] ciphertext, nextciphertext ;
    reg [127:0] lengthac, nextlengthac ;

    reg [1:0] flag = 0, nextflag ;
    reg [1:0] flag1 = 0, nextflag1 ;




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
        finish=0;
        nextheaderlen=headerlen;
        nextpayloadelen=payloadlen;
        nexthash=hash;
        nextiv=iv;
        nextaadata=aadata;
        nextstate=state;
        nextflag=flag;
        nextflag1=flag1;
        // nextciphertext=ciphertext;
        nextenccounter0=enccounter0;
        nextenccounters=enccounters;
        nextlengthac=lengthac;
        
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
                // $display("done is: %b", done);
                if (rxEmpty == 0 && flag == 0) begin
                    nextiv={rxData[127:1], 1'b1};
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
                // $display("done is: %b", done);
                if (rxEmpty==0 && flag == 0) begin
                    nextheaderlen=rxData;
                    txData=rxData;
                    nextflag=1;
                    A_in=hash;
                    B_in=rxData ^ aadata;
                    start=1; //start mul
                    $display("iv is:%h",iv);
                    $display("a is :%h - b is:%h",hash,B_in);

                end

                if (keyReady && flag1 == 0) begin
                    ptv=1;
                    kv=1;
                    pt=iv;
                    k=key;
                    nextflag1=1;
                end

                if (ctv==1) begin
                    // $display("i am here");
                    nextenccounter0=ct;
                    nextflag1=2;
                    $display("enc iv is :%h",ct);
                end

                if (done==1 ) begin
                    nextaadata=C_out;
                    $display("result is: %h",nextaadata);
                    nextflag=2;
                end
                
                if (!txFull && flag == 2 && flag1 == 2) begin
                    rxPop=1;
                    txPush=1;
                    nextflag=0;
                    nextflag1=0;
                    nextstate=pl;
                end
            end

            pl:begin
                // $display("done is: %b", done);
                if (rxEmpty==0 && flag == 0) begin
                    nextlengthac = ((headerlen * 128) << 64) | (rxData * 128);
                    nextpayloadelen=rxData;
                    txData=rxData;
                    nextflag=1;
                    A_in=hash;
                    B_in=rxData ^ aadata;
                    start=1; //start mul
                    $display("headerlen:%h----rxData:%h------pl length a and c is:%h",headerlen,rxData,nextlengthac);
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
                        nextstate=increaseiv;
                    end
                    else begin
                        nextstate=h;
                        
                    end
                end

            end

            h:begin
                // $display("done is: %b", done);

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
                        // finish=1;
                        nextstate=increaseiv;
                    end
                end
                
               
            end
            increaseiv:begin
                // nextiv = iv + 128'h1;
                nextiv = {iv[127:32], iv[31:0] + 1};
                nextstate = encryptcounter;
                $display("increase iv result is:%h",nextiv);
            end
            
            encryptcounter:begin
                if (keyReady && flag == 0) begin
                    ptv=1;
                    kv=1;
                    pt=iv;
                    k=key;
                    nextflag = 1;
                end
                if (ctv == 1) begin
                    nextflag =0;
                    nextenccounters=ct;
                    nextstate=processpayload;
                    $display("encrypt iv is:%h",nextenccounters);

                end
            end
            
            processpayload:begin
                if (rxEmpty==0 && flag == 0) begin
                    // nextciphertext=rxData ^ enccounters; //? niaz nist
                    txData=rxData ^ enccounters;
                    A_in=hash;
                    B_in=rxData^ enccounters ^ aadata;
                    start=1;
                    nextflag=1;
                    $display("a is :%h - b is:%h",hash,B_in);
                    $display("txdata:%h",txData);

                end
                if (done == 1) begin
                    nextaadata= C_out;
                    nextflag=2;
                    $display("result is: %h",nextaadata);

                end
                if (!txFull && flag == 2 ) begin
                    rxPop=1;
                    txPush=1;
                    nextflag=0;
                    nextpayloadelen=payloadlen-1;
                    if (payloadlen == 1) begin
                        keyUsed=1;
                        nextstate=lastpayload;
                    end
                    else begin
                        nextstate=increaseiv;
                    end
                    
                end
            end
            lastpayload:begin
                
                A_in=hash;
                B_in=lengthac ^ aadata;
                start=1;
                
                if (done == 1) begin
                    nextaadata= C_out;
                    nextstate=tag;
                    $display("result is: %h",nextaadata);

                end
                
            end
            tag:begin
                if (!txFull ) begin
                    finish=1;
                    txData=aadata^enccounter0;
                    txPush=1;
                    nextstate=generateH_start;
                    $display("tag: %h",txData);

                end
                
            end
            
        endcase

        // $display("state:%d,outh:%h, txpush:%d, flag:%d", nextstate,aadata, txPush, flag);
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
            flag1 <=0;
            aadata<=0;
            enccounter0<=0;
            enccounters<=0;
            // ciphertext<=0;
            lengthac<=0;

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
            flag1<=nextflag1;
            enccounter0<=nextenccounter0;
            enccounters<=nextenccounters;
            // ciphertext<=nextciphertext;
            lengthac<=nextlengthac;

            

        end
    end

endmodule
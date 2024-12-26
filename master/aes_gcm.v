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
    localparam reg [3:0] generateH_push=2 ;

    reg [3:0] state, nextstate ;
    reg [127:0] headerlen, nextheaderlen ;
    reg [127:0] payloadlen, nextpayloadelen ;
    reg [127:0] nextstorect, storect ;
    reg [127:0] hash, nexthash ;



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


    always @(*) begin
        txPush=0;
        rxPop=0;
        keyUsed=0;
        ptv=0;
        kv=0;
        // nextheaderlen=headerlen;
        // nextpayloadelen=payloadlen;
        // nextstorect=storect;
        nexthash=hash;
        nextstate=state;

        case (state)
            generateH_start:begin
                // if (keyReady) begin
                    ptv=1;
                    kv=1;
                    pt=128'b0;
                    k=key;
                    nextstate=generateH_store;
                // end
                
            end
            generateH_store:begin
                if (ctv==1) begin
                    // $display("i am here");
                    nexthash=ct;
                    nextstate=generateH_store;
                end
            end
            // generateH_push:begin
            //     if (txFull==0) begin
            //         nexthash=storect;
            //         txPush=1;
            //         rxPop=1;
            //         nextpayloadelen=payloadlen -1;
            //         if (payloadlen==1) begin
            //             keyUsed=1;
            //             nextstate=hl;
            //         end
            //         else begin
            //             nextstate=start;
            //         end

            //     end
            // end
        endcase


    end

    always @(posedge clk or posedge rst ) begin
        if (rst) begin
            state <= generateH_start;
            headerlen <=0;
            payloadlen<=0;
            storect<=0;
            hash<=0;
        end
        else begin
            headerlen<=nextheaderlen;
            payloadlen<=nextpayloadelen;
            storect<=nextstorect;
            state <= nextstate;
            hash <= nexthash;

        end
    end

endmodule
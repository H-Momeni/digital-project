module AesGcmEnc (

    input clk,

    input rst,

    input keyUsed, // GCM tell the key generation module that the current key is no longer needed. Upon receiving this signal, key generator deasserts keyReady and starts generating the next key.

    input keyReady, // Key generator tells GCM that the next key is ready.

    input [127:0] key,

    input txFull,

    output [127:0] txData,

    output txPush,

    output finish,

    input rxEmpty,

    input [127:0] rxData,

    output rxPop,

);

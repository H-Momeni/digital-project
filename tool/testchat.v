`timescale 1ns/1ps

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
    always #5 clk = ~clk;  // پریود ۱۰ نانو

    // تعریف یک آرایه برای هدرها (در صورت نیاز می‌توانید تعداد و مقادیر را تغییر دهید)
    reg [127:0] headers [0:9]; // 10 تا هدر 128 بیتی

    integer i;

    initial begin
        // مقداری دهی ابتدایی
        rst      = 1;
        keyReady = 0;
        key      = 128'h00000000000000000000000000000000;
        txFull   = 0;
        rxEmpty  = 1;
        rxData   = 128'h00000000000000000000000000000000;

        // مقداری دهی نمونه برای آرایه headers
        // در عمل اینها را می‌توانید با فایل بخوانید یا هر مقدار دیگری که می‌خواهید
        headers[0] = 128'hfeedfacedeadbeeffeedfacedeadbeef;
        headers[1] = 128'h11111111111111111111111111111111;
        headers[2] = 128'h22222222222222222222222222222222;
        headers[3] = 128'h33333333333333333333333333333333;
        headers[4] = 128'h44444444444444444444444444444444;
        headers[5] = 128'h55555555555555555555555555555555;
        headers[6] = 128'h66666666666666666666666666666666;
        headers[7] = 128'h77777777777777777777777777777777;
        headers[8] = 128'h88888888888888888888888888888888;
        headers[9] = 128'h99999999999999999999999999999999;

        // چند نانوصبر، سپس خارج کردن از ریست
        #20;
        rst = 0;

        // آماده شدن کلید
        key = 128'hfeffe9928665731c6d6a8f9467308308;
        keyReady = 1;

        // حالا فرض کنیم بعد از این کلید آماده است و می‌خواهیم هدرها را به تدریج بفرستیم
        // بنابراین rxEmpty را صفر می‌کنیم (یعنی داده‌ای برای خواندن داریم)
        rxEmpty = 0;

        // ارسال آرایه‌ی هدرها با حلقه:
        for (i = 0; i < 10; i = i+1) begin
            // هر بار تا وقتی txPush بشود صبر می‌کنیم
            // (یعنی ماژول اعلام کند که داده‌ی جدید بخواهد یا حاضر به گرفتن باشد)
            @(posedge clk);
            wait (txPush);  // به محض اینکه txPush=1 شد از حلقه عبور می‌کنیم

            // حالا که ماژول آماده است، مقدار rxData را از headers[i] می‌خوانیم
            rxData = headers[i];

            // اگر بخواهید فقط در همان سیکل ارسال کنید یا کمی تأخیر بدهید، بسته به منطق‌تان
            // می‌توانید یک سیکل صبر کنید:
            @(posedge clk);
            #2; // یک تأخیر خیلی کوچک برای اطمینان
        end

        // بعد از تمام شدن حلقه، فرضاً صبر می‌کنیم یا بررسی می‌کنیم ماژول finish را بزند
        @(posedge clk);
        #50;
        $display("All headers sent. Test finished.");
        $finish;
    end

endmodule

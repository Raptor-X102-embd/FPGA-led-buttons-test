`timescale 1ns/1ps

module tb_top;

    parameter CLK_HZ = 100;
    parameter LED_BLINK_FREQ = 1;
    parameter int PULSE_ON_PERCENT = 50;

    logic        clk;
    logic        rst_n;
    logic [1:0]  btn;
    logic [3:0]  led;

    always #5 clk = ~clk;   // 10 нс период, но для CLK_HZ=100 это не важно

    top_module #(
        .CLK_HZ              (CLK_HZ),
        .BTN_ACTIVE_LOW      (1),       // активный низкий
        .LED_BLINK_FREQ      (LED_BLINK_FREQ),
        .PULSE_ON_PERCENT    (PULSE_ON_PERCENT)
    ) dut (
        .clk   (clk),
        .rst_n (rst_n),
        .btn   (btn),
        .led   (led)
    );

    // Задача нажатия кнопки (активный низкий)
    task press_btn(input int idx, input int duration_cycles);
        btn[idx] = 0;                // нажали
        repeat (duration_cycles) @(posedge clk);
        btn[idx] = 1;                // отпустили
        repeat (5) @(posedge clk);   // даём время на обработку отпускания
    endtask

    initial begin
        clk   = 0;
        rst_n = 0;
        btn   = 2'b11;               // обе кнопки отпущены

        // Сброс
        repeat (10) @(posedge clk);
        rst_n = 1;
        @(posedge clk);

        // Проверка после сброса: pulse = 0, mode = 0
        assert (led[0] === 1'b0) else $error("Pulse should be 0 after reset");
        assert (led[3] === 1'b0) else $error("Mode should be 0 after reset");
        $display("Reset OK");

        // Нажатие кнопки 0 – счётчик нажатий
        press_btn(0, 10);
        repeat (20) @(posedge clk);   // ждём обработку debounce + edge
        assert (led[2] === 1'b1) else $error("Press counter LSB should be 1");
        $display("Button 0 press OK");

        // Нажатие кнопки 1 – переключение режима
        press_btn(1, 10);
        repeat (20) @(posedge clk);
        assert (led[3] === 1'b1) else $error("Mode should toggle to 1");
        $display("Button 1 toggle OK");

        // Повторное нажатие кнопки 1 – обратное переключение
        press_btn(1, 10);
        repeat (20) @(posedge clk);
        assert (led[3] === 1'b0) else $error("Mode should toggle back to 0");
        $display("All tests passed.");

        $finish;
    end

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, tb_top);
    end

endmodule

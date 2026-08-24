`include "edge_pkg.svh"

module top_module #(
    parameter CLK_HZ = 25_000_000,
    parameter BTN_ACTIVE_LOW = 1,
    parameter LED_BLINK_FREQ = 1,
    parameter int PULSE_ON_PERCENT = 10 
)(
    input  logic       clk,
    input  logic       rst_n,
    input  logic [1:0] btn, 
    output logic [3:0] led
);

    logic rst_n_sync;
    logic mode;
    logic pulse;
    logic [31:0] led_pulse_cnt;
    logic [31:0] btn_press_cnt;
    logic [1:0] btn_pressed, btn_event;

    localparam int PULSE_MAX_CNT = CLK_HZ / LED_BLINK_FREQ;
    localparam int PULSE_ON_CNT = (PULSE_MAX_CNT * PULSE_ON_PERCENT) / 100;

    reset_sync u_reset_sync (
        .clk     (clk),
        .rst_n_i (rst_n),
        .reset_o (rst_n_sync)
    );

    generate
        for (genvar i = 0; i < 2; i++) begin : gen_btn
            button_debounce #(
                .CLK_HZ      (CLK_HZ),
                .DEBOUNCE_MS (20),
                .ACTIVE_LOW  (BTN_ACTIVE_LOW)
            ) u_btn_debounce (
                .clk_i     (clk),
                .rst_n_i   (rst_n_sync),
                .btn_i     (btn[i]),
                .pressed_o (btn_pressed[i])
            );

            detect_edge #(
                .EDGE_TYPE (edge_pkg::POSEDGE_DETECT)
            ) u_detect_edge (
                .clk            (clk),
                .rst_n          (rst_n_sync),
                .sig            (btn_pressed[i]),
                .edge_detected  (btn_event[i])
            );
        end
    endgenerate

    always_ff @(posedge clk, negedge rst_n_sync) begin
        if (!rst_n_sync) begin
            led_pulse_cnt <= PULSE_ON_CNT;
            mode          <= 1'b0;
            btn_press_cnt <= '0;
        end else begin
            if (btn_event[0])
                btn_press_cnt <= btn_press_cnt + 32'b1;
            if (btn_event[1])
                mode <= ~mode;

            if (led_pulse_cnt == PULSE_MAX_CNT - 1)
                led_pulse_cnt <= '0;
            else
                led_pulse_cnt <= led_pulse_cnt + 32'b1;
        end
    end

    assign pulse = (led_pulse_cnt < PULSE_ON_CNT) ? 1'b1 : 1'b0;

    assign led[0] = pulse;
    assign led[1] = btn_pressed[0];
    assign led[2] = btn_press_cnt[0];
    assign led[3] = mode;

endmodule

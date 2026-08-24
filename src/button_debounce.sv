`timescale 1ns/1ps

module button_debounce #(
    parameter CLK_HZ = 25000000,
    parameter DEBOUNCE_MS = 20,
    parameter SYNC_STAGES = 2,
    parameter ACTIVE_LOW = 1
)(
    input  logic     clk_i,
    input  logic     rst_n_i,
    input  logic     btn_i,
    output logic     pressed_o
); 

   logic [31:0] cnt;
   logic [SYNC_STAGES-1:0] btn_sync;
   logic btn_level;
   logic state;

   localparam DEBOUNCE_MAX_CNT = (CLK_HZ / 1000) * DEBOUNCE_MS;

   assign btn_level = ACTIVE_LOW ? ~btn_sync[SYNC_STAGES-1] : btn_sync[SYNC_STAGES-1];

   always_ff @(posedge clk_i or negedge rst_n_i) begin
       if (!rst_n_i) begin
           btn_sync <= ACTIVE_LOW ? '1 : '0;
       end else begin
           btn_sync <= {btn_sync[SYNC_STAGES-2:0], btn_i};
       end
   end

   always_ff @(posedge clk_i or negedge rst_n_i) begin
      if(!rst_n_i) begin
         cnt <= '0;
         state <= 1'b0;
      end else begin
         if (btn_level != state) begin
            if (cnt == DEBOUNCE_MAX_CNT) begin
               state <= btn_level;
               cnt <= '0;
            end else begin
               cnt <= cnt + 32'b1;
            end
         end else begin
            cnt <= '0;
         end
      end
   end

   assign pressed_o = state;

endmodule

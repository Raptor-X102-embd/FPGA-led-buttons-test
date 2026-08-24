`timescale 1ns/1ps

module reset_sync #(
    parameter SYNC_STAGES = 3
)(
    input  logic clk,
    input  logic rst_n_i,
    output logic reset_o
);

    logic [SYNC_STAGES-1:0] sync;
    
    always_ff @(posedge clk, negedge rst_n_i) begin
        if (!rst_n_i) begin
            sync <= '0;
        end else begin
            sync <= {sync[SYNC_STAGES-2:0], 1'b1};
        end
    end

    assign reset_o = sync[SYNC_STAGES-1];

endmodule

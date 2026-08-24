`include "edge_pkg.svh"

module detect_edge #(
    parameter edge_pkg::edge_detect_t EDGE_TYPE = edge_pkg::POSEDGE_DETECT
)(
    input  logic clk,
    input  logic rst_n,
    input  logic sig,
    output logic edge_detected
);

    logic sig_d;

    always_ff @(posedge clk, negedge rst_n) begin
        if (!rst_n)
            sig_d <= 1'b0;
        else
            sig_d <= sig;
    end

    generate
        if (EDGE_TYPE == edge_pkg::POSEDGE_DETECT) begin : posedge_gen
            assign edge_detected = sig & ~sig_d;
        end : posedge_gen
        else if (EDGE_TYPE == edge_pkg::NEGEDGE_DETECT) begin : negedge_gen
            assign edge_detected = ~sig & sig_d;
        end : negedge_gen
        else if (EDGE_TYPE == edge_pkg::BOTHEDGE_DETECT) begin : bothedge_gen
            assign edge_detected = sig ^ sig_d;
        end : bothedge_gen
    endgenerate

endmodule



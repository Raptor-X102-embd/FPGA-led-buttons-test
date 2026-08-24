`ifndef EDGE_PKG_SVH
`define EDGE_PKG_SVH

`timescale 1ns/1ps

package edge_pkg;
    typedef enum {POSEDGE_DETECT, NEGEDGE_DETECT, BOTHEDGE_DETECT} edge_detect_t;
endpackage

`endif

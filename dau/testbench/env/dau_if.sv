`ifndef __dau_if__
`define __dau_if__

`include "svt_axi_if.svi"
`include "svt_apb_if.svi"
`include "dau_internal_if.sv"

interface dau_if(input clk,input rst_n);

dau_internal_if dau_internal_if(clk,rst_n);
IDispInterface   disp_intr(clk,rst_n);
svt_axi_if       axi_if();
svt_apb_if       apb_if();

endinterface:dau_if


`endif// __dau_if__

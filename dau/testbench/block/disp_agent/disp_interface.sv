`ifndef __DISP_INTERFACE__
`define __DISP_INTERFACE__

interface IDispInterface(input clk,input rst_n);

logic       dsptch_regs_wen;
logic[31:0] dsptch_regs_wdata;
logic[10:0] dsptch_regs_waddr;
logic       dsptch_regs_ready;



task reset();
	dsptch_regs_wen   <= 0;
	dsptch_regs_wdata <= 0;
	dsptch_regs_waddr <= 0;
endtask
endinterface
`endif//__DISP_INTERFACE__

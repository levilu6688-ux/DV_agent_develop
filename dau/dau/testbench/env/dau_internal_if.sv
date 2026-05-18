`ifndef __dau_internal_if__
`define __dau_internal_if__

interface dau_internal_if(input clk, input rst_n);
	import uvm_pkg::*;
	`include "uvm_macros.svh"
	
	logic all_eu_idle;
	logic axi_idle;
	logic eu_idle;
	logic intr_error;
	logic wdma_idle;
	logic npu_duty;
	logic crc_dump_tvalid;
	logic[35:0] crc_dump_tdata;
	
	
	/*register */
	function register_display(string file_name);
	    int hd;
	    hd = $fopen(file_name,"w");
	    $fclose(hd);
	endfunction

endinterface:dau_internal_if

`endif//__dau_internal_if__

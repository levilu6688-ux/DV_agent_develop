`ifndef __dau_sequence_pkg__
`define __dau_sequence_pkg__

package dau_sequence_pkg;

	import uvm_pkg::*;
	`include "uvm_macros.svh"
	
	import svt_uvm_pkg::*;
	import svt_amba_uvm_pkg::*; 
	import dau_env_pkg::*;
	
	interface class CAxiSlaveDelayIf;
	  pure virtual function void FAxiSlvRespGen(ref svt_axi_slave_transaction req_resp);
	endclass
	
	`include "axi_slave_resp_lib.sv"
	`include "axi_slave_bus_senario_manager.sv"
	`include "axi_slave_mem_response_sequence.sv"
	`include "apb_master_seq_lib.svh"
	//`include "sm_vsequence.sv"
endpackage:dau_sequence_pkg

`endif//__dau_sequence_pkg__

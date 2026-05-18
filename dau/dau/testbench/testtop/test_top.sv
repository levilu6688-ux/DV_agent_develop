`ifndef __test_top__
`define __test_top__

`include "timescale.sv"
`include "sm_interface.sv"
module test_top();

	`include "clk_rst_define.svh"
	
	import uvm_pkg::*;
	`include "uvm_macros.svh"
	
	import svt_uvm_pkg::*;
	import svt_amba_uvm_pkg::*; 
	import svlib_pkg::*;
	
	import test_lib_pkg::*;
	
	localparam CLK_1000M_PERIOD = 1000;
	localparam CLK_300M_PERIOD = 3333;
	
	`clk_define(core_clk,CLK_1000M_PERIOD) 
	`clk_define(apb_clk,CLK_300M_PERIOD) 
	`reset_define(core_rst_n,core_clk)
	`reset_define(apb_rst_n,apb_clk)
	
	dut_harness DutHarness(core_clk,core_rst_n);
	
	bind `DUT_MODULE_TOP_NAME tb_harness TbHarness(clk_nn_dau,rst_nn_dau_n);
	
	ISmInterface sm_if(
	                  .clk(core_clk),
	                  .rst_n(core_rst_n)
					  );
	
	`DUT_MODULE_TOP_NAME `DUT_INSTANCE_TOP_NAME(
	                                            .clk_nn_dau     (core_clk  ),
	                                            .rst_nn_dau_n   (core_rst_n),
												.clk_nn_glb     (apb_clk   ),
												.rst_nn_glb_n   (apb_rst_n ),
												//.npu_sm_dau_ready({sm_if.mEuIf[1].npu_sm_eu_ready,sm_if.mEuIf[0].npu_sm_eu_ready}),
												//.npu_sm_dau_valid({sm_if.mEuIf[1].npu_sm_eu_valid,sm_if.mEuIf[0].npu_sm_eu_valid}),
												//.npu_sm_dau_data ({sm_if.mEuIf[1].npu_sm_eu_data, sm_if.mEuIf[0].npu_sm_eu_data})
												.npu_duty               (1'b0),
												.npu_sm_dau_valid       (),
												.npu_sm_dau_data        (),
												.npu_sm_dau_ready       (1'b1),
												.npu_sm_dau_ack         (1'b0),
												.npu_sm_dau_ack_id      (1'b0)
	                                           );
	
	initial begin
	    `DUT_INSTANCE_TOP_NAME.TbHarness.set_dau_if("uvm_test_top","vif");
	    `DUT_INSTANCE_TOP_NAME.TbHarness.set_harness_api("uvm_test_top.m_env.m_seqr","api");
	    `DUT_INSTANCE_TOP_NAME.TbHarness.set_harness_api("uvm_test_top","api");
		uvm_config_db#(virtual ISmInterface)::set(uvm_root::get(),"uvm_test_top.m_env", "smVif", sm_if);
	end
	
	/* testcase started */
	initial begin
	    run_test();
	end
	
	`include "wave_dump.sv"
endmodule

`ifndef AICHIP_GATESIM
//`include "assertions.sv"
`endif


`endif//__test_top__




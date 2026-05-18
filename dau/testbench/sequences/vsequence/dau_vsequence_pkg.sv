`ifndef __dau_vsequence_pkg__
`define __dau_vsequence_pkg__

package dau_vsequence_pkg;

	import uvm_pkg::*;
	`include "uvm_macros.svh"
	
	import svt_uvm_pkg::*;
	import svt_amba_uvm_pkg::*; 
	import svlib_pkg::*;
	import cl::*;
	import dau_cfg_pkg::*;
	import data_mam_pkg::*;
	import PDispPackage::*;
	import PSmPackage::*;
	import dau_env_pkg::*;
	import dau_sequence_pkg::*;
	import c_stimulus_pkg::*;
	import policy_pkg::*;
	
	event cfgBin_done;

	parameter  DAU_APB_BASE_ADDR = 32'h0;
	localparam NEUSIGHT_EN_ADDR  = DAU_APB_BASE_ADDR+4*8'h0 ;  
	localparam DATA_CRC_EN_ADDR  = DAU_APB_BASE_ADDR+4*8'h1 ;   
	localparam CMD_CRC_EN_ADDR   = DAU_APB_BASE_ADDR+4*8'h2 ;  
	localparam CLKGATE_CFG_ADDR  = DAU_APB_BASE_ADDR+4*8'h34; 
	localparam DEBUG_EN_CFG0_ADDR= DAU_APB_BASE_ADDR+4*8'h35; 
	localparam INT_VEC_ADDR      = DAU_APB_BASE_ADDR+4*8'h36; 
	localparam INT_CLEAN_ADDR    = DAU_APB_BASE_ADDR+4*8'h37;

	localparam wdma_axi_error     = 1 << 15;
	localparam rdma_axi_error     = 1 << 14;
	localparam reserved_bit_13    = 1 << 13; 
	localparam reserved_bit_12    = 1 << 12;
    localparam wdma_crc_error     = 1 << 11;
	localparam rdma_crc_error     = 1 << 10;
	localparam reserved_bit_9     = 1 << 9 ; 
	localparam reserved_bit_8     = 1 << 8 ;
	localparam mcode_crc_error    = 1 << 7 ; 
	localparam compute_start_error= 1 << 6 ;
	localparam reserved_bit_5     = 1 << 5 ;
	localparam wdma_start_error   = 1 << 4 ;
	localparam rdma_start_error   = 1 << 3 ;
	localparam reserved_bit_2     = 1 << 2 ;
	localparam reserved_bit_1     = 1 << 1 ;
	localparam mcode_axi_error    = 1 << 0 ;

	class policy_info extends uvm_object;
	    string  policy_location;
	    string  policy_locations[$];
	    string  leaf_policy_location;
	    int     leaf_direct_num[$];
	    policy_tree#(policy_tree_node) PolicyTree;
	
	    `uvm_object_utils(policy_info)
	
	    function new(string name = "policy_info");
	      super.new(name);
	    endfunction
	
	    function int get_frame_num();
	        return leaf_direct_num.size();
	    endfunction
	
	    function void print_info();
	        PolicyTree.print_tree();
	        `uvm_info("print_info",$sformatf("raw policy_location is %0s",policy_location),UVM_MEDIUM)
	        foreach(policy_locations[i]) `uvm_info("print_info",$sformatf("No%0d policy_location is %0s",i,policy_locations[i]),UVM_MEDIUM)
	        `uvm_info("print_info",$sformatf("leaf policy_location is %0s",leaf_policy_location),UVM_MEDIUM)
	        foreach(leaf_direct_num[i]) `uvm_info("print_info",$sformatf("No%0d leaf direct num is %0d",i,leaf_direct_num[i]),UVM_MEDIUM)
	    endfunction
	endclass
	
	`include "policy/policy_list"
	`include "dau_vsequence_base.sv"
	`include "dau_vsequence_job_base.sv"
	`include "dau_vsequence_function_cfg.sv"
	`include "function_vsequence/dau_vsequence_max_cfg.sv"
	`include "function_vsequence/dau_vsequence_padding_cfg.sv"
	`include "function_vsequence/dau_vsequence_PixRpeat_cfg.sv"
	`include "function_vsequence/dau_vsequence_topk_cfg.sv"
	`include "function_vsequence/dau_vsequence_trans_cfg.sv"
	`include "function_vsequence/dau_vsequence_RandFunc_cfg.sv"
	`include "corner_vsequence/dau_vsequence_AxiCtrlRdmaError.sv"
	`include "corner_vsequence/dau_vsequence_AxiRdmaError.sv"
	`include "corner_vsequence/dau_vsequence_AxiWdmaError.sv"
	`include "corner_vsequence/dau_vsequence_ComputeStartError.sv"
	//`include "corner_vsequence/dau_vsequence_jump2.sv"
	`include "corner_vsequence/dau_vsequence_jump.sv"
	`include "corner_vsequence/dau_vsequence_McodeCrcError.sv"
	`include "corner_vsequence/dau_vsequence_RdmaCrcError.sv"
	`include "corner_vsequence/dau_vsequence_RdmaStartError.sv"
	`include "corner_vsequence/dau_vsequence_reset.sv"
	`include "corner_vsequence/dau_vsequence_WdmaCrcError.sv"
	`include "corner_vsequence/dau_vsequence_WdmaStartError.sv"
	`include "corner_vsequence/dau_vsequence_DmaCrcEn.sv"
	`include "corner_vsequence/dau_vsequence_Nmc.sv"
	`include "corner_vsequence/dau_vsequence_DmaStrideNeg.sv"
	`include "corner_vsequence/dau_vsequence_AddrBoundary.sv"
	`include "corner_vsequence/dau_vsequence_CrcMux.sv"

	`include "highbit_vsequence/dau_vsequence_Commom_IOcycles.sv"
	`include "highbit_vsequence/dau_vsequence_Commom_IOcycles21.sv"
	`include "highbit_vsequence/dau_vsequence_Commom_IOcycles20.sv"
	`include "highbit_vsequence/dau_vsequence_Commom_IOcycles19.sv"
	`include "highbit_vsequence/dau_vsequence_Topk_TotalNum.sv"
	`include "highbit_vsequence/dau_vsequence_Padding_Bottom.sv"
	`include "highbit_vsequence/dau_vsequence_Padding_Mid.sv"
	`include "highbit_vsequence/dau_vsequence_Padding_Top.sv"
	`include "highbit_vsequence/dau_vsequence_Crop_InputCycles.sv"
	`include "highbit_vsequence/dau_vsequence_Crop_InputLines.sv"
	`include "highbit_vsequence/dau_vsequence_Max_ChNum.sv"
	`include "highbit_vsequence/dau_vsequence_PixRepeat_RepeatMax.sv"
endpackage:dau_vsequence_pkg

`endif//__dau_vsequence_pkg__

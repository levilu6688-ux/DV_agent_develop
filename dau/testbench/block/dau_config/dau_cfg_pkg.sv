`ifndef __dau_cfg_pkg__
`define __dau_cfg_pkg__

package dau_cfg_pkg;

	import uvm_pkg::*;
	`include "uvm_macros.svh"
	
	import policy_pkg::*;
	//cfg_t
	`include "dau_cfg_t/dau_cfg_t.svh"

	//dau core cfg
	`include "dau_cfg/dau_core_cfg/dau_core_common_cfg.sv"
	`include "dau_cfg/dau_core_cfg/dau_core_max_cfg.sv"
	`include "dau_cfg/dau_core_cfg/dau_core_padding_cfg.sv"
	`include "dau_cfg/dau_core_cfg/dau_core_pix_repeat_cfg.sv"
	`include "dau_cfg/dau_core_cfg/dau_core_start_cfg.sv"
	`include "dau_cfg/dau_core_cfg/dau_core_sub_trans.sv"
	`include "dau_cfg/dau_core_cfg/dau_core_topk_cfg.sv"
	`include "dau_cfg/dau_core_cfg/dau_core_trans_cfg.sv"

	//dmaocm cfg    
	`include "dau_cfg/dmaocm_cfg/dmaocm_start_cfg.sv"
	
	//dau top cfg
	`include "dau_cfg/npu_dmaocm_cfg.sv"
	`include "dau_cfg/npu_dau_core_cfg.sv"
	`include "dau_cfg/npu_dau_cfg.sv"
	
	`include "dau_cfg/npu_dau_pool.sv"
	
	`include "policy/policy_constraint_list"
	`include "covergroup/covergroup_list"
endpackage:dau_cfg_pkg

`endif//__dau_cfg_pkg__


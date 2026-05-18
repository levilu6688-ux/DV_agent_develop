`ifndef __dau_core_start_cfg__
`define __dau_core_start_cfg__

class dau_core_start_cfg extends uvm_report_object;
	rand bit compute_start;
	
	/*internel use*/
	rand policy_base#(dau_core_start_cfg) policy[$];
	
	`uvm_object_utils_begin(dau_core_start_cfg)
	    `uvm_field_int(compute_start,UVM_PRINT|UVM_COPY)
	`uvm_object_utils_end
	
	function void pre_randomize;
	    foreach(policy[i]) policy[i].set_item(this);
	endfunction
	
	extern function new(string name = "dau_core_start_cfg");
	extern virtual function void add_policy(policy_base#(dau_core_start_cfg) p);
	extern virtual function dau_core_start_cfg_t gen_c_cfg();
	extern virtual function void policy_reset();
endclass : dau_core_start_cfg 

function dau_core_start_cfg::new(string name = "dau_core_start_cfg");
    super.new(name);
endfunction 

function void dau_core_start_cfg::add_policy(policy_base#(dau_core_start_cfg) p);
    policy.push_back(p);
endfunction 

function dau_core_start_cfg_t dau_core_start_cfg::gen_c_cfg();
    gen_c_cfg.compute_start   = this.compute_start   ;
endfunction 

function void dau_core_start_cfg::policy_reset();
    this.policy.delete();
endfunction 

`endif//__dau_core_start_cfg__

`ifndef __dau_core_max_cfg__
`define __dau_core_max_cfg__

class dau_core_max_cfg extends uvm_report_object;
	rand bit[20-1:0] ch_num_m1;
	rand bit[2-1:0]  data_mode;
	rand bit[1-1:0]  cmp_mode ;

	/*internel use*/
	rand bit[31:0]   icycles_m1;
	rand bit[31:0]   ocycles_m1;
	rand bit         max_en    ;    
	rand bit[7:0]    ch_num_per_cycle;
	rand bit[31:0]   cycle_per_batch ;
	rand bit[31:0]   batchNum        ;
	rand policy_base#(dau_core_max_cfg) policy[$];
	
	`uvm_object_utils_begin(dau_core_max_cfg)
	    `uvm_field_int(ch_num_m1   ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(data_mode   ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(cmp_mode    ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(icycles_m1  ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(ocycles_m1  ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(max_en      ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(ch_num_per_cycle  ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(cycle_per_batch   ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(batchNum          ,UVM_PRINT|UVM_COPY)
	`uvm_object_utils_end
	
	function void pre_randomize;
	    foreach(policy[i]) policy[i].set_item(this);
	endfunction
	
	extern function new(string name = "dau_core_max_cfg");
	extern virtual function void add_policy(policy_base#(dau_core_max_cfg) p);
	extern virtual function dau_core_max_cfg_t gen_c_cfg();
	extern virtual function void policy_reset();
endclass : dau_core_max_cfg 

function dau_core_max_cfg::new(string name = "dau_core_max_cfg");
    super.new(name);
endfunction 

function void dau_core_max_cfg::add_policy(policy_base#(dau_core_max_cfg) p);
    policy.push_back(p);
endfunction 

function dau_core_max_cfg_t dau_core_max_cfg::gen_c_cfg();
    gen_c_cfg.ch_num_m1 = this.ch_num_m1 ;
    gen_c_cfg.data_mode = this.data_mode ;
    gen_c_cfg.cmp_mode  = this.cmp_mode  ;
endfunction 

function void dau_core_max_cfg::policy_reset();
    this.policy.delete();
endfunction 

`endif//__dau_core_max_cfg__

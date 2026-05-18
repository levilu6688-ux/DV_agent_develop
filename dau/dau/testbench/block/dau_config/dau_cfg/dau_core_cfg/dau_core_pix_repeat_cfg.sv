`ifndef __dau_core_pix_repeat_cfg__
`define __dau_core_pix_repeat_cfg__

class dau_core_pix_repeat_cfg extends uvm_report_object;
	rand bit[3-1:0]  ch_mode;
	rand bit[1-1:0]  en;
	rand bit[1-1:0]  data_repeat;
	rand bit[24-1:0] repeat_max;
	rand bit[12-1:0] ch_max;

	/*internel use*/
	rand bit[31:0]   icycles_m1;
	rand bit[31:0]   ocycles_m1;
	rand bit[31:0]   N;        //for repeat cycle
	rand bit[15:0]   batchNum; 
	rand policy_base#(dau_core_pix_repeat_cfg) policy[$];
	
	`uvm_object_utils_begin(dau_core_pix_repeat_cfg)
	    `uvm_field_int(ch_mode    ,  UVM_DEFAULT)
	    `uvm_field_int(en         ,  UVM_DEFAULT)
	    `uvm_field_int(data_repeat,  UVM_DEFAULT)
	    `uvm_field_int(repeat_max ,  UVM_DEFAULT)
	    `uvm_field_int(ch_max     ,  UVM_DEFAULT)
	    `uvm_field_int(icycles_m1 ,  UVM_DEFAULT)
	    `uvm_field_int(ocycles_m1 ,  UVM_DEFAULT)
	    `uvm_field_int(N          ,  UVM_DEFAULT)
	    `uvm_field_int(batchNum   ,  UVM_DEFAULT)
	`uvm_object_utils_end
	
	function void pre_randomize;
	    foreach(policy[i]) policy[i].set_item(this);
	endfunction
	
	extern function new(string name = "dau_core_pix_repeat_cfg");
	extern virtual function void add_policy(policy_base#(dau_core_pix_repeat_cfg) p);
	extern virtual function dau_core_pix_repeat_cfg_t gen_c_cfg();
	extern virtual function void policy_reset();
endclass : dau_core_pix_repeat_cfg 

function dau_core_pix_repeat_cfg::new(string name = "dau_core_pix_repeat_cfg");
    super.new(name);
endfunction 

function void dau_core_pix_repeat_cfg::add_policy(policy_base#(dau_core_pix_repeat_cfg) p);
    policy.push_back(p);
endfunction 

function dau_core_pix_repeat_cfg_t dau_core_pix_repeat_cfg::gen_c_cfg();
	gen_c_cfg.ch_mode     = this.ch_mode     ;              
	gen_c_cfg.en          = this.en          ;              
	gen_c_cfg.data_repeat = this.data_repeat ;              
	gen_c_cfg.repeat_max  = this.repeat_max  ;              
	gen_c_cfg.ch_max      = this.ch_max      ;              
endfunction 

function void dau_core_pix_repeat_cfg::policy_reset();
    this.policy.delete();
endfunction 

`endif//__dau_core_pix_repeat_cfg__

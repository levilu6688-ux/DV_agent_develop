`ifndef __dau_core_sub_trans__
`define __dau_core_sub_trans__

class dau_core_sub_trans extends uvm_report_object;
	rand bit[4-1:0] bayer_cycle_max;
	rand bit[3-1:0] input_data_width;
	rand bit[1-1:0] en;
	rand bit[2-1:0] select_function;

	/*internel use*/
	//rand bit[31:0]   icycles_m1;
	//rand bit[31:0]   ocycles_m1;
	rand policy_base#(dau_core_sub_trans) policy[$];
	
	`uvm_object_utils_begin(dau_core_sub_trans)
	    `uvm_field_int(bayer_cycle_max  ,      UVM_DEFAULT)
	    `uvm_field_int(input_data_width ,      UVM_DEFAULT)
	    `uvm_field_int(en               ,      UVM_DEFAULT)
	    `uvm_field_int(select_function  ,      UVM_DEFAULT)
	    //`uvm_field_int(icycles_m1       ,      UVM_DEFAULT)
	    //`uvm_field_int(ocycles_m1       ,      UVM_DEFAULT)
	`uvm_object_utils_end
	
	function void pre_randomize;
	    foreach(policy[i]) policy[i].set_item(this);
	endfunction
	
	extern function new(string name = "dau_core_sub_trans");
	extern virtual function void add_policy(policy_base#(dau_core_sub_trans) p);
	extern virtual function dau_core_sub_trans_t gen_c_cfg();
	extern virtual function void policy_reset();
endclass : dau_core_sub_trans 

function dau_core_sub_trans::new(string name = "dau_core_sub_trans");
    super.new(name);
endfunction 

function void dau_core_sub_trans::add_policy(policy_base#(dau_core_sub_trans) p);
    policy.push_back(p);
endfunction 

function dau_core_sub_trans_t dau_core_sub_trans::gen_c_cfg();
	gen_c_cfg.bayer_cycle_max  = this.bayer_cycle_max  ;              
	gen_c_cfg.input_data_width = this.input_data_width ;              
	gen_c_cfg.en               = this.en               ;              
	gen_c_cfg.select_function  = this.select_function  ;              
endfunction 

function void dau_core_sub_trans::policy_reset();
    this.policy.delete();
endfunction 

`endif//__dau_core_sub_trans__

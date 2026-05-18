`ifndef __dau_core_common_cfg__
`define __dau_core_common_cfg__

class dau_core_common_cfg extends uvm_report_object;
	rand bit[1-1:0]               trans_en       ;
	rand bit[1-1:0]               padding_en     ;
	rand bit[1-1:0]               topk_en        ;
	rand bit[1-1:0]               max_en         ;
	rand bit[31:0]                core_icycles_m1;
	rand bit[31:0]                core_ocycles_m1;
	/*internel use*/
	rand policy_base#(dau_core_common_cfg) policy[$];
	
	`uvm_object_utils_begin(dau_core_common_cfg)
	    `uvm_field_int(trans_en       ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(padding_en     ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(topk_en        ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(max_en         ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(core_icycles_m1,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(core_ocycles_m1,UVM_PRINT|UVM_COPY)
	`uvm_object_utils_end
	
	function void pre_randomize;
	    foreach(policy[i]) policy[i].set_item(this);
	endfunction
	
	extern function new(string name = "dau_core_common_cfg");
	extern virtual function void add_policy(policy_base#(dau_core_common_cfg) p);
	extern virtual function dau_core_common_cfg_t gen_c_cfg();
	extern virtual function void policy_reset();
endclass : dau_core_common_cfg 

function dau_core_common_cfg::new(string name = "dau_core_common_cfg");
    super.new(name);
endfunction 

function void dau_core_common_cfg::add_policy(policy_base#(dau_core_common_cfg) p);
    policy.push_back(p);
endfunction 

function dau_core_common_cfg_t dau_core_common_cfg::gen_c_cfg();
    gen_c_cfg.trans_en        = this.trans_en          ;
    gen_c_cfg.padding_en      = this.padding_en        ;
    gen_c_cfg.topk_en         = this.topk_en           ;
    gen_c_cfg.max_en          = this.max_en            ;
    gen_c_cfg.core_icycles_m1 = this.core_icycles_m1   ;
    gen_c_cfg.core_ocycles_m1 = this.core_ocycles_m1   ;
endfunction 

function void dau_core_common_cfg::policy_reset();
    this.policy.delete();
endfunction 

`endif//__dau_core_common_cfg__

`ifndef __dau_core_padding_cfg__
`define __dau_core_padding_cfg__

class dau_core_padding_cfg extends uvm_report_object;
	rand bit[15-1:0]   top_line     ;
	rand bit[15-1:0]   bottom_line  ;
	rand bit[15-1:0]   mid_line     ;
	rand bit[18-1:0]   left_len     ;
	rand bit[18-1:0]   data_len     ;
	rand bit[18-1:0]   right_len    ;
	rand bit[32-1:0]   padding_const;
	/*internel use*/
	rand bit[31:0]   icycles_m1;
	rand bit[31:0]   ocycles_m1;
	rand bit[31:0]   batchNum  ;
	rand bit         padding_en;
	rand policy_base#(dau_core_padding_cfg) policy[$];
	
	`uvm_object_utils_begin(dau_core_padding_cfg)
	    `uvm_field_int(top_line     ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(bottom_line  ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(mid_line     ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(left_len     ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(data_len     ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(right_len    ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(padding_const,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(batchNum     ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(padding_en   ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(icycles_m1   ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(ocycles_m1   ,UVM_PRINT|UVM_COPY)
	`uvm_object_utils_end
	
	function void pre_randomize;
	    foreach(policy[i]) policy[i].set_item(this);
	endfunction
	
	extern function new(string name = "dau_core_padding_cfg");
	extern virtual function void add_policy(policy_base#(dau_core_padding_cfg) p);
	extern virtual function dau_core_padding_cfg_t gen_c_cfg();
	extern virtual function void policy_reset();
endclass : dau_core_padding_cfg 

function dau_core_padding_cfg::new(string name = "dau_core_padding_cfg");
    super.new(name);
endfunction 

function void dau_core_padding_cfg::add_policy(policy_base#(dau_core_padding_cfg) p);
    policy.push_back(p);
endfunction 

function dau_core_padding_cfg_t dau_core_padding_cfg::gen_c_cfg();
    gen_c_cfg.top_line      = this.top_line     ;
    gen_c_cfg.bottom_line   = this.bottom_line  ;
    gen_c_cfg.mid_line      = this.mid_line     ;
    gen_c_cfg.left_len      = this.left_len     ;
    gen_c_cfg.data_len      = this.data_len     ;
    gen_c_cfg.right_len     = this.right_len    ;
    gen_c_cfg.padding_const = this.padding_const;
endfunction   

function void dau_core_padding_cfg::policy_reset();
    this.policy.delete();
endfunction 

`endif//__dau_core_padding_cfg__

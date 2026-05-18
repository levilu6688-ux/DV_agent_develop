`ifndef __dau_core_topk_cfg__
`define __dau_core_topk_cfg__
class dau_core_topk_cfg extends uvm_report_object;
	rand bit[7-1:0]  maxmin_num_m1;
	rand bit[1-1:0]  sort_type;
	rand bit[2-1:0]  out_mode;
	rand bit[1-1:0]  eq_dat_insert_sel;
	rand bit[21-1:0] total_num_m1;
	
	/*internel use*/
	rand policy_base#(dau_core_topk_cfg) policy[$];
	rand bit[31:0]   icycles_m1;
	rand bit[31:0]   ocycles_m1;
	rand bit[31:0]   batchNum  ;
	rand bit         topk_en   ;
	
	`uvm_object_utils_begin(dau_core_topk_cfg)
	    `uvm_field_int(maxmin_num_m1    ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(sort_type        ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(out_mode         ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(eq_dat_insert_sel,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(total_num_m1     ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(icycles_m1       ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(ocycles_m1       ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(batchNum         ,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(topk_en          ,UVM_PRINT|UVM_COPY)
	`uvm_object_utils_end
	
	function void pre_randomize;
	    foreach(policy[i]) policy[i].set_item(this);
	endfunction
	
	extern function new(string name = "dau_core_topk_cfg");
	extern virtual function void add_policy(policy_base#(dau_core_topk_cfg) p);
	extern virtual function dau_core_topk_cfg_t gen_c_cfg();
	extern virtual function void policy_reset();
endclass : dau_core_topk_cfg 

function dau_core_topk_cfg::new(string name = "dau_core_topk_cfg");
    super.new(name);
endfunction 

function void dau_core_topk_cfg::add_policy(policy_base#(dau_core_topk_cfg) p);
    policy.push_back(p);
endfunction 

function dau_core_topk_cfg_t dau_core_topk_cfg::gen_c_cfg();
    gen_c_cfg.maxmin_num_m1     = this.maxmin_num_m1     ;
    gen_c_cfg.sort_type         = this.sort_type         ;
    gen_c_cfg.out_mode          = this.out_mode          ;
    gen_c_cfg.eq_dat_insert_sel = this.eq_dat_insert_sel ;
    gen_c_cfg.total_num_m1      = this.total_num_m1      ;
endfunction 

function void dau_core_topk_cfg::policy_reset();
    this.policy.delete();
endfunction 

`endif//__dau_core_topk_cfg__

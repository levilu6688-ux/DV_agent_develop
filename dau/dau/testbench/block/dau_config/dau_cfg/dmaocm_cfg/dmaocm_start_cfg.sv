`ifndef __dmaocm_start_cfg__
`define __dmaocm_start_cfg__

class dmaocm_start_cfg extends uvm_report_object;
	rand bit dma_start;
	rand bit sg_start;
	
	/*internel use*/
	rand policy_base#(dmaocm_start_cfg) policy[$];
	
	`uvm_object_utils_begin(dmaocm_start_cfg)
	    `uvm_field_int(dma_start,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(sg_start,UVM_PRINT|UVM_COPY)
	`uvm_object_utils_end
	
	function void pre_randomize;
	    foreach(policy[i]) policy[i].set_item(this);
	endfunction
	
	extern function new(string name = "dmaocm_start_cfg");
	extern virtual function void add_policy(policy_base#(dmaocm_start_cfg) p);
	extern virtual function dmaocm_start_cfg_t gen_c_cfg();
	extern virtual function void policy_reset();
endclass : dmaocm_start_cfg 

function dmaocm_start_cfg::new(string name = "dmaocm_start_cfg");
    super.new(name);
endfunction 

function void dmaocm_start_cfg::add_policy(policy_base#(dmaocm_start_cfg) p);
    policy.push_back(p);
endfunction 

function dmaocm_start_cfg_t dmaocm_start_cfg::gen_c_cfg();
    gen_c_cfg.dma_start    = this.dma_start ;
    gen_c_cfg.sg_start = this.sg_start;
endfunction 

function void dmaocm_start_cfg::policy_reset();
    this.policy.delete();
endfunction 

`endif//__dmaocm_start_cfg__

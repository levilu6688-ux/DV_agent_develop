`ifndef __npu_dmaocm_cfg__
`define __npu_dmaocm_cfg__

class npu_dmaocm_cfg extends uvm_report_object;
	rand bit[32-1:0] golden_crc;
	rand bit[23-1:0] bytes_max;
	rand bit[19-1:0] start_addr_32B;
	rand bit[24-1:0] offset_addr;
	rand bit[23-1:0] stride[4];
	rand bit[18-1:0] line_max[4];
	rand bit[1-1:0]  nmc_en;
	rand bit[3-1:0]  nmc_ns_type;
	rand bit[1-1:0]  nmc_op_type;
	rand bit[1-1:0]  access_mode;
	rand bit[1-1:0]  jump_en;
	rand bit[20-1:0] jump_thr_32B[3];
	rand bit[20-1:0] jump_skip_32B[3];

	rand dmaocm_start_cfg   m_start_cfg;
	
	/*internel use*/
	rand policy_base#(npu_dmaocm_cfg) policy[$];
	rand bit[32-1:0] total_line_num ;
	rand bit[32-1:0] buffer_capacity;
	rand bit[32-1:0] feature_size   ;
	
	
	`uvm_object_utils_begin(npu_dmaocm_cfg)
	    `uvm_field_int(golden_crc,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(bytes_max,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(start_addr_32B,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(offset_addr,UVM_PRINT|UVM_COPY)
	    `uvm_field_sarray_int(stride,UVM_PRINT|UVM_COPY)
	    `uvm_field_sarray_int(line_max,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(nmc_en,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(nmc_ns_type,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(nmc_op_type,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(access_mode,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(jump_en,UVM_PRINT|UVM_COPY)
	    `uvm_field_sarray_int(jump_thr_32B,UVM_PRINT|UVM_COPY)
	    `uvm_field_sarray_int(jump_skip_32B,UVM_PRINT|UVM_COPY)
	    `uvm_field_object(m_start_cfg,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(total_line_num,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(feature_size,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(buffer_capacity,UVM_PRINT|UVM_COPY)
	`uvm_object_utils_end
	
	function void pre_randomize;
	    foreach(policy[i]) policy[i].set_item(this);
	endfunction
	
	function void post_randomize;
	    //this.nmc_en         =  0  ;
	    //this.nmc_ns_type    =  0  ;
	    //this.nmc_op_type    =  0  ;
	    //this.access_mode    =  0  ;
	endfunction
	
	extern function new(string name = "npu_dmaocm_cfg");
	extern virtual function void add_policy(policy_base#(npu_dmaocm_cfg) p);
	extern virtual function npu_dmaocm_cfg_t gen_c_cfg();
	extern virtual function void policy_reset();
	extern virtual function void reconfig(npu_dmaocm_cfg cfg);

endclass:npu_dmaocm_cfg 

function npu_dmaocm_cfg::new(string name = "npu_dmaocm_cfg");
    super.new(name);
    m_start_cfg = dmaocm_start_cfg::type_id::create("m_start_cfg");
endfunction 

function void npu_dmaocm_cfg::add_policy(policy_base#(npu_dmaocm_cfg) p);
    policy.push_back(p);
endfunction 

function npu_dmaocm_cfg_t npu_dmaocm_cfg::gen_c_cfg();
                               gen_c_cfg.golden_crc           = this.golden_crc        ;
                               gen_c_cfg.bytes_max            = this.bytes_max         ;
                               gen_c_cfg.start_addr_32B       = this.start_addr_32B    ;
                               gen_c_cfg.offset_addr          = this.offset_addr       ;
    foreach(this.stride[i])    gen_c_cfg.stride[i]            = {{(32-`DMA_STRIDE_W){this.stride[i][`DMA_STRIDE_W-1]}},this.stride[i]};
    foreach(this.line_max[i])  gen_c_cfg.line_max[i]          = this.line_max[i]       ;
	                           gen_c_cfg.nmc_en               = this.nmc_en            ;
                               gen_c_cfg.nmc_ns_type          = this.nmc_ns_type       ;
                               gen_c_cfg.nmc_op_type          = this.nmc_op_type       ;
                               gen_c_cfg.access_mode          = this.access_mode       ;
                               gen_c_cfg.start_cfg            = m_start_cfg.gen_c_cfg();
                               gen_c_cfg.jump_en              = this.jump_en;
	foreach(this.jump_thr_32B[i])   gen_c_cfg.jump_thr_32B[i] = this.jump_thr_32B[i];
	//signed, expand to 32bit
	foreach(this.jump_skip_32B[i])  gen_c_cfg.jump_skip_32B[i]= {{12{this.jump_skip_32B[i][19]}},this.jump_skip_32B[i]};
endfunction 

function void npu_dmaocm_cfg::policy_reset();
    this.policy.delete();
    m_start_cfg.policy_reset();
endfunction 

function void npu_dmaocm_cfg::reconfig(npu_dmaocm_cfg cfg);
    //                           this.golden_crc      = cfg.golden_crc    ;
    //                           this.bytes_max       = cfg.bytes_max     ;
    //                           this.start_addr_32B  = cfg.start_addr_32B;
    //                           this.offset_addr     = cfg.offset_addr   ;
    //foreach(this.stride[i])    this.stride[i]       = cfg.stride[i]     ;
    //foreach(this.line_max[i])  this.line_max[i]     = cfg.line_max[i]   ;
    //                           this.nmc_mode        = cfg.nmc_mode       ;
    //                           this.access_mode     = cfg.access_mode;
endfunction 
`endif//__npu_dmaocm_cfg__

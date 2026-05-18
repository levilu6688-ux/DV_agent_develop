`ifndef __npu_dau_core_cfg__
`define __npu_dau_core_cfg__

class npu_dau_core_cfg extends uvm_report_object;
    rand dau_core_common_cfg     m_common_cfg    ;
    rand dau_core_max_cfg        m_max_cfg       ;
    rand dau_core_padding_cfg    m_padding_cfg   ;
    rand dau_core_pix_repeat_cfg m_pix_repeat_cfg;
    rand dau_core_start_cfg      m_start_cfg     ;
    rand dau_core_topk_cfg       m_topk_cfg      ;
    rand dau_core_trans_cfg      m_trans_cfg     ;

	/*internel use*/
	rand policy_base#(npu_dau_core_cfg) policy[$];
	rand bit[31:0]                icycles_m1;
	rand bit[31:0]                ocycles_m1;
	
	`uvm_object_utils_begin(npu_dau_core_cfg)
	    `uvm_field_object(m_common_cfg    ,UVM_PRINT|UVM_COPY)
	    `uvm_field_object(m_max_cfg       ,UVM_PRINT|UVM_COPY)
	    `uvm_field_object(m_padding_cfg   ,UVM_PRINT|UVM_COPY)
	    `uvm_field_object(m_pix_repeat_cfg,UVM_PRINT|UVM_COPY)
	    `uvm_field_object(m_start_cfg     ,UVM_PRINT|UVM_COPY)
	    `uvm_field_object(m_topk_cfg      ,UVM_PRINT|UVM_COPY)
	    `uvm_field_object(m_trans_cfg     ,UVM_PRINT|UVM_COPY)

	    `uvm_field_int(icycles_m1,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(ocycles_m1,UVM_PRINT|UVM_COPY)
	`uvm_object_utils_end
	
	function void pre_randomize;
	    foreach(policy[i]) policy[i].set_item(this);
	endfunction
	
	function void post_randomize;
	endfunction
	
	extern function new(string name = "npu_dau_core_cfg");
	extern virtual function void add_policy(policy_base#(npu_dau_core_cfg) p);
	extern virtual function npu_dau_core_cfg_t gen_c_cfg();
	extern virtual function void policy_reset();
	
endclass:npu_dau_core_cfg 

function npu_dau_core_cfg::new(string name = "npu_dau_core_cfg");
    super.new(name);
    m_common_cfg     = dau_core_common_cfg::type_id::create("m_common_cfg")   ;
    m_max_cfg        = dau_core_max_cfg::type_id::create("m_max_cfg")         ;
    m_padding_cfg    = dau_core_padding_cfg::type_id::create("m_padding_cfg") ;
    m_pix_repeat_cfg = dau_core_pix_repeat_cfg::type_id::create("m_pix_repeat_cfg");
    m_start_cfg      = dau_core_start_cfg::type_id::create("m_start_cfg")     ;
    m_topk_cfg       = dau_core_topk_cfg::type_id::create("m_topk_cfg")       ;
    m_trans_cfg      = dau_core_trans_cfg::type_id::create("m_trans_cfg")     ;
endfunction 

function void npu_dau_core_cfg::add_policy(policy_base#(npu_dau_core_cfg) p);
    policy.push_back(p);
endfunction 

function npu_dau_core_cfg_t npu_dau_core_cfg::gen_c_cfg();
                               gen_c_cfg.common_cfg     = m_common_cfg.gen_c_cfg() ;
                               gen_c_cfg.max_cfg        = m_max_cfg.gen_c_cfg()    ;
                               gen_c_cfg.padding_cfg    = m_padding_cfg.gen_c_cfg();
                               gen_c_cfg.pix_repeat_cfg = m_pix_repeat_cfg.gen_c_cfg();
                               gen_c_cfg.start_cfg      = m_start_cfg.gen_c_cfg()  ;
                               gen_c_cfg.topk_cfg       = m_topk_cfg.gen_c_cfg()   ;
                               gen_c_cfg.trans_cfg      = m_trans_cfg.gen_c_cfg()  ;

endfunction 

function void npu_dau_core_cfg::policy_reset();
    this.policy.delete();
    m_common_cfg.policy_reset()    ;
    m_max_cfg.policy_reset()       ;
    m_padding_cfg.policy_reset()   ;
    m_pix_repeat_cfg.policy_reset();
    m_start_cfg.policy_reset()     ;
    m_topk_cfg.policy_reset()      ;
    m_trans_cfg.policy_reset()     ;

endfunction 
`endif//__npu_dau_core_cfg__

`ifndef __npu_dau_cfg__
`define __npu_dau_cfg__

class npu_dau_cfg extends uvm_report_object;
	rand npu_dmaocm_cfg    m_rdmaocm;
	rand npu_dau_core_cfg  m_dau_core;
	rand npu_dmaocm_cfg    m_wdmaocm;
	static int frame_id;
	
	/*internel use*/
	rand policy_base#(npu_dau_cfg) policy[$];
	rand bit[`OCM_AW:0]   buffer_capacity;
	static bit[`OCM_AW:0] remaining_capacity=0;
	
	`uvm_object_utils_begin(npu_dau_cfg)
	    `uvm_field_object(m_rdmaocm,UVM_PRINT|UVM_COPY)
	    `uvm_field_object(m_dau_core,UVM_PRINT|UVM_COPY)
	    `uvm_field_object(m_wdmaocm,UVM_PRINT|UVM_COPY)
	    `uvm_field_int(buffer_capacity,UVM_PRINT|UVM_COPY)
	`uvm_object_utils_end
	
	function void pre_randomize;
	    foreach(policy[i]) policy[i].set_item(this);
	endfunction
	
	extern function new(string name = "npu_dau_cfg");
	extern virtual function void add_policy(policy_queue#(policy_handler) p); 
	extern virtual function void print_cfg_file(int frame_id);
	extern virtual function npu_dau_cfg_t gen_c_npu_dau_cfg();
	extern virtual function bit load_prop_vals(string file_name);
	extern virtual function void reconfig();
	extern virtual function void policy_reset();
	//extern virtual function void dau_core_policy_collect();
endclass : npu_dau_cfg 

function npu_dau_cfg::new(string name = "npu_dau_cfg");
    string inst_name;
    super.new(name);
    m_rdmaocm   = npu_dmaocm_cfg::type_id::create("m_rdmaocm");
    m_dau_core  = npu_dau_core_cfg::type_id::create("m_dau_core");
    m_wdmaocm   = npu_dmaocm_cfg::type_id::create("m_wdmaocm");
endfunction 

function void npu_dau_cfg::add_policy(policy_queue#(policy_handler) p); 
    policy_base#(npu_dau_cfg)             p0;
    policy_base#(npu_dau_core_cfg)        p1;
    policy_base#(npu_dmaocm_cfg)          p2;

	policy_base#(dau_core_common_cfg)     p3;
	policy_base#(dau_core_max_cfg)        p4;
	policy_base#(dau_core_padding_cfg)    p5;
	policy_base#(dau_core_pix_repeat_cfg) p6;
	policy_base#(dau_core_topk_cfg)       p7;
	policy_base#(dau_core_sub_trans)      p8;
	policy_base#(dau_core_trans_cfg)      p9;

    for(int i=0;i<p.get_size();i++)begin
        if($cast(p0,p.peak(i)))      policy.push_back(p0);
        else if($cast(p1,p.peak(i))) m_dau_core.add_policy(p1); 
        else if($cast(p2,p.peak(i))) begin
            if(p2.target=="m_rdmaocm")         m_rdmaocm.add_policy(p2);
            else if(p2.target=="m_wdmaocm")    m_wdmaocm.add_policy(p2);
            else `uvm_fatal("add_policy","Illegal policy handler,target name dismatch")
        end
		else if($cast(p3,p.peak(i))) m_dau_core.m_common_cfg.add_policy(p3)    ; 
		else if($cast(p4,p.peak(i))) m_dau_core.m_max_cfg.add_policy(p4)       ;  
		else if($cast(p5,p.peak(i))) m_dau_core.m_padding_cfg.add_policy(p5)   ; 
		else if($cast(p6,p.peak(i))) m_dau_core.m_pix_repeat_cfg.add_policy(p6); 
		else if($cast(p7,p.peak(i))) m_dau_core.m_topk_cfg.add_policy(p7)      ; 
		else if($cast(p8,p.peak(i))) begin
			if(p8.target=="") `uvm_fatal("add_policy","Illegal policy handler,p8 target name dismatch")
			foreach(m_dau_core.m_trans_cfg.m_sub_trans[i]) begin
				if(p8.target==$sformatf("m_sub_trans_%0d",i)) m_dau_core.m_trans_cfg.m_sub_trans[i].add_policy(p8) ; 
			end
		end
		else if($cast(p9,p.peak(i))) m_dau_core.m_trans_cfg.add_policy(p9);  
        else `uvm_fatal("add_policy","Illegal policy handler,policy not supported")
    end
endfunction 

function void npu_dau_cfg::print_cfg_file(int frame_id);
    `uvm_info("npu_dau_cfg",$sformatf("FRAME%0d\n%s\n",frame_id,this.sprint()),UVM_MEDIUM)
endfunction

function npu_dau_cfg_t npu_dau_cfg::gen_c_npu_dau_cfg();
    npu_dau_cfg_t rt;
    rt.rdmaocm   = m_rdmaocm.gen_c_cfg() ;          
    rt.dau_core  = m_dau_core.gen_c_cfg();
    rt.wdmaocm   = m_wdmaocm.gen_c_cfg() ;          
    return rt;
endfunction

function bit npu_dau_cfg::load_prop_vals(string file_name);
    return 0;
endfunction

function void npu_dau_cfg::policy_reset();
    this.policy.delete();
    m_rdmaocm.policy_reset();   
    m_dau_core.policy_reset(); 
    m_wdmaocm.policy_reset();   
endfunction


function void npu_dau_cfg::reconfig();
    frame_id++;
endfunction

`endif//__npu_dau_cfg__

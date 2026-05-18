`ifndef __dau_vsequence_RandFunc_cfg__
`define __dau_vsequence_RandFunc_cfg__

class dau_vsequence_RandFunc_cfg extends dau_vsequence_job_base;
	`uvm_object_utils(dau_vsequence_RandFunc_cfg)
	
	function new(string name = "dau_vsequence_RandFunc_cfg");
	  super.new(name);
	endfunction
	
	function void cfg_add_policy(npu_dau_cfg cfg,policy_info PolicyInfo,int frame_id=0);
		function_node_policy            m_function_node_policy;
		policy_queue#(policy_handler) p;
		bit[5-1:0]                    func_en;

		super.cfg_add_policy(cfg,PolicyInfo,frame_id);

		////////////////////////////
		//this.node_function_en[0] == item.m_common_cfg.trans_en  ;
		//this.node_function_en[1] == item.m_common_cfg.padding_en;
		//this.node_function_en[2] == item.m_common_cfg.topk_en   ;
		//this.node_function_en[3] == item.m_common_cfg.max_en    ;
		//this.node_function_en[4] == item.m_pix_repeat_cfg.en    ;
		////////////////////////////
		std::randomize(func_en) with{(func_en[0]+func_en[1]+func_en[2]+func_en[3]+func_en[4]) dist{0:/1,[1:{5{1'b1}}]:/9};};
		m_function_node_policy = new("m_function_node_policy");
		m_function_node_policy.set_policy(func_en);
		p = new();
		p.put(m_function_node_policy);
		cfg.add_policy(p);
	endfunction

	
endclass:dau_vsequence_RandFunc_cfg

`endif//__dau_vsequence_RandFunc_cfg__

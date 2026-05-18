`ifndef __dau_vsequence_function_cfg__
`define __dau_vsequence_function_cfg__

class dau_vsequence_function_cfg extends dau_vsequence_job_base;

	`uvm_object_utils(dau_vsequence_function_cfg)
	
	function new(string name = "dau_vsequence_function_cfg");
	  super.new(name);
	endfunction
	
	function void policy_tree_init(policy_info PolicyInfo);
	    function_node_policy  m_function_node_policy;

	    string dau_function_node_name;

	    policy_tree_node#(policy_handler) dau_function_node;
	
	    super.policy_tree_init(PolicyInfo);
	    `uvm_info("policy_tree_init","dau mode policy tree init started ",UVM_MEDIUM)
		
	    for(int i=0;i<32;i++)begin
			////////////////////////////////////////////////////
			//node_function_en[0] == item.m_common_cfg.trans_en  ;
			//node_function_en[1] == item.m_common_cfg.padding_en;
			//node_function_en[2] == item.m_common_cfg.topk_en   ;
			//node_function_en[3] == item.m_common_cfg.max_en    ;
			//node_function_en[4] == item.m_pix_repeat_cfg.en    ;
			////////////////////////////////////////////////////
	        m_function_node_policy = new($sformatf("m_function_node_policy_%0d",i));
	        m_function_node_policy.set_policy(i);
	        dau_function_node_name = $sformatf("Func%0d",i);
	        dau_function_node = policy_tree_node#(policy_handler)::type_id::create(dau_function_node_name);
	        dau_function_node.add_policy(m_function_node_policy);
	        PolicyInfo.PolicyTree.add_element(dau_function_node,"dau_root");
	    end
	endfunction
	
endclass:dau_vsequence_function_cfg

`endif//__dau_vsequence_function_cfg__

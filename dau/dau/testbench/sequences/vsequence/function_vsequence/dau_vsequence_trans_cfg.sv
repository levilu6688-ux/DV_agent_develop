`ifndef __dau_vsequence_trans_cfg__
`define __dau_vsequence_trans_cfg__

class dau_vsequence_trans_cfg extends dau_vsequence_function_cfg;

	`uvm_object_utils(dau_vsequence_trans_cfg)
	
	function new(string name = "dau_vsequence_trans_cfg");
	  super.new(name);
	endfunction
	
	function void policy_tree_init(policy_info PolicyInfo);
		dau_core_trans_node_policy m_dau_core_trans_node_policy;

	    string dau_function_node_name;
	    string dau_core_trans_node_name;

	    policy_tree_node#(policy_handler) dau_core_trans_node;
	
	    super.policy_tree_init(PolicyInfo);

	    `uvm_info("policy_tree_init","dau core trans policy tree init started ",UVM_MEDIUM)
	    for(int i=0;i<32;i++)begin
	        dau_function_node_name = $sformatf("Func%0d",i);
	        for(int j=0;j<128;j++)begin
				/////////////////////////////
				//node_sub_trans_en  = id0[6:2];
        		//node_crop_cycle_en = id0[1:1];
        		//node_crop_line_en  = id0[0:0];
				////////////////////////////
	            m_dau_core_trans_node_policy = new($sformatf("m_dau_core_trans_node_policy_%0d",i*128+j));
	            m_dau_core_trans_node_policy.set_policy(j);
	            dau_core_trans_node_name = $sformatf("Func%0d_Trans%0d",i,j);
	            dau_core_trans_node = policy_tree_node#(policy_handler)::type_id::create(dau_core_trans_node_name);
	            dau_core_trans_node.add_policy(m_dau_core_trans_node_policy);
	            PolicyInfo.PolicyTree.add_element(dau_core_trans_node,dau_function_node_name);
	        end
	    end
	    `uvm_info("policy_tree_init","dau core trans policy tree init end ",UVM_MEDIUM)
	endfunction
endclass:dau_vsequence_trans_cfg

`endif//__dau_vsequence_trans_cfg__

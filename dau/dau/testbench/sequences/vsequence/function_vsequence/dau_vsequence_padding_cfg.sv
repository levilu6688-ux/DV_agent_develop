`ifndef __dau_vsequence_padding_cfg__
`define __dau_vsequence_padding_cfg__

class dau_vsequence_padding_cfg extends dau_vsequence_function_cfg;

	`uvm_object_utils(dau_vsequence_padding_cfg)
	
	function new(string name = "dau_vsequence_padding_cfg");
	  super.new(name);
	endfunction
	
	function void policy_tree_init(policy_info PolicyInfo);
		dau_core_padding_node_policy m_dau_core_padding_node_policy;

	    string dau_function_node_name;
	    string dau_core_padding_node_name;

	    policy_tree_node#(policy_handler) dau_core_padding_node;
	
	    super.policy_tree_init(PolicyInfo);

	    `uvm_info("policy_tree_init","dau core padding policy tree init started ",UVM_MEDIUM)
	    for(int i=0;i<32;i++)begin
	        dau_function_node_name = $sformatf("Func%0d",i);
	        for(int j=0;j<16;j++)begin
				/////////////////////////////
    			//node_top_padding_en    = id0[3:3];
    			//node_bottom_padding_en = id0[2:3];
    			//node_left_padding_en   = id0[1:1];
    			//node_right_padding_en  = id0[0:0];				
				////////////////////////////
	            m_dau_core_padding_node_policy = new($sformatf("m_dau_core_padding_node_policy_%0d",i*16+j));
	            m_dau_core_padding_node_policy.set_policy(j);
	            dau_core_padding_node_name = $sformatf("Func%0d_Padding%0d",i,j);
	            dau_core_padding_node = policy_tree_node#(policy_handler)::type_id::create(dau_core_padding_node_name);
	            dau_core_padding_node.add_policy(m_dau_core_padding_node_policy);
	            PolicyInfo.PolicyTree.add_element(dau_core_padding_node,dau_function_node_name);
	        end
	    end
	    `uvm_info("policy_tree_init","dau core padding policy tree init end ",UVM_MEDIUM)
	endfunction
endclass:dau_vsequence_padding_cfg

`endif//__dau_vsequence_padding_cfg__

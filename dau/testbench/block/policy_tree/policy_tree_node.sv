`ifndef __policy_tree_node__
`define __policy_tree_node__

class policy_tree_node#(type ITEM=policy_handler) extends uvm_report_object;

policy_queue#(ITEM) policy_q;

`uvm_object_param_utils(policy_tree_node#(ITEM))

function new(string name = "policy_tree_node");
    super.new(name);
    policy_q = new("policy_q");
endfunction

virtual function void add_policy(ITEM handler);
    policy_q.put(handler);
endfunction

virtual function policy_queue#(ITEM) get_policy();
    return policy_q;
endfunction

virtual function remap();
    policy_q.remap();;
endfunction

endclass : policy_tree_node 
`endif//__policy_tree_node_

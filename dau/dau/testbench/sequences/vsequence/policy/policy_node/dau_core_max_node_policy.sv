`ifndef __dau_core_max_node_policy__ 
`define __dau_core_max_node_policy__ 

class dau_core_max_node_policy extends dau_core_max_cfg_policy_base;
    bit[2-1:0]  node_data_mode;
    bit[1-1:0]  node_cmp_mode;

    constraint c_dau_core_max_node_policy {
		this.node_data_mode == item.data_mode;
		this.node_cmp_mode  == item.cmp_mode ;
	}

    function new(string name = "dau_core_max_node_policy");
        super.new(name);
        c_dau_core_max_node_policy.constraint_mode(0);
    endfunction 

    virtual function void set_policy(int id0=0,int id1=0,int id2=0);
        c_dau_core_max_node_policy.constraint_mode(1);

        this.node_data_mode = id0[2:1];
        this.node_cmp_mode  = id0[0:0];
    endfunction

    virtual function void remap();
    endfunction

endclass:dau_core_max_node_policy

`endif//__dau_core_max_node_policy__ 

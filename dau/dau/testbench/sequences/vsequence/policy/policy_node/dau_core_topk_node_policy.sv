`ifndef __dau_core_topk_node_policy__ 
`define __dau_core_topk_node_policy__ 

class dau_core_topk_node_policy extends dau_core_topk_cfg_policy_base;
    bit[1-1:0]  node_sort_type        ;
    bit[2-1:0]  node_out_mode         ;
    bit[1-1:0]  node_eq_dat_insert_sel;

    constraint c_dau_core_topk_node_policy {
		this.node_sort_type      == item.sort_type     ;
		this.node_out_mode       == item.out_mode      ;
		this.node_eq_dat_insert_sel == item.eq_dat_insert_sel;
	}

    function new(string name = "dau_core_topk_node_policy");
        super.new(name);
        c_dau_core_topk_node_policy.constraint_mode(0);
    endfunction 

    virtual function void set_policy(int id0=0,int id1=0,int id2=0);
        c_dau_core_topk_node_policy.constraint_mode(1);
        this.node_sort_type      = id0[3:3];
        this.node_out_mode       = id0[2:1];
        this.node_eq_dat_insert_sel = id0[0:0];
    endfunction

    virtual function void remap();
    endfunction

endclass:dau_core_topk_node_policy

`endif//__dau_core_topk_node_policy__ 

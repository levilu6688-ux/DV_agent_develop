`ifndef __dau_core_trans_node_policy__ 
`define __dau_core_trans_node_policy__ 

class dau_core_trans_node_policy extends dau_core_trans_cfg_policy_base;
    bit[5-1:0]  node_sub_trans_en ;
    bit[1-1:0]  node_crop_cycle_en;
    bit[1-1:0]  node_crop_line_en ;

    constraint c_dau_core_trans_node_policy {
		foreach(node_sub_trans_en[i]){
			this.node_sub_trans_en[i] == item.m_sub_trans[i].en;
		}
		this.node_crop_cycle_en == item.crop_cycle_en ;
		this.node_crop_line_en  == item.crop_line_en  ;
	}

    function new(string name = "dau_core_trans_node_policy");
        super.new(name);
        c_dau_core_trans_node_policy.constraint_mode(0);
    endfunction 

    virtual function void set_policy(int id0=0,int id1=0,int id2=0);
        c_dau_core_trans_node_policy.constraint_mode(1);
        this.node_sub_trans_en  = id0[6:2];
        this.node_crop_cycle_en = id0[1:1];
        this.node_crop_line_en  = id0[0:0];
    endfunction

    virtual function void remap();
    endfunction

endclass:dau_core_trans_node_policy

`endif//__dau_core_trans_node_policy__ 

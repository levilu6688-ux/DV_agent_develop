`ifndef __dau_core_padding_node_policy__ 
`define __dau_core_padding_node_policy__ 

class dau_core_padding_node_policy extends dau_core_padding_cfg_policy_base;
    bit[1-1:0]  node_top_padding_en   ;
    bit[1-1:0]  node_bottom_padding_en;
    bit[1-1:0]  node_left_padding_en  ;
    bit[1-1:0]  node_right_padding_en ;

    constraint c_dau_core_padding_node_policy {
		this.node_top_padding_en    ->  (item.top_line    > 0)  ;
		this.node_bottom_padding_en ->  (item.bottom_line > 0);
		this.node_left_padding_en   ->  (item.left_len    > 0);
		this.node_right_padding_en  ->  (item.right_len   > 0);
	}

    function new(string name = "dau_core_padding_node_policy");
        super.new(name);
        c_dau_core_padding_node_policy.constraint_mode(0);
    endfunction 

    virtual function void set_policy(int id0=0,int id1=0,int id2=0);
        c_dau_core_padding_node_policy.constraint_mode(1);
    	this.node_top_padding_en    = id0[3:3];
    	this.node_bottom_padding_en = id0[2:2];
    	this.node_left_padding_en   = id0[1:1];
    	this.node_right_padding_en  = id0[0:0];
    endfunction

    virtual function void remap();
    endfunction

endclass:dau_core_padding_node_policy

`endif//__dau_core_padding_node_policy__ 

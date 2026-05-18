`ifndef __dau_core_pix_repeat_node_policy__ 
`define __dau_core_pix_repeat_node_policy__ 

class dau_core_pix_repeat_node_policy extends dau_core_pix_repeat_cfg_policy_base;
    bit[3-1:0]  node_pixel_ch_mode    ;
    bit[1-1:0]  node_pixel_data_repeat;

    constraint c_dau_core_pix_repeat_node_policy {
		this.node_pixel_ch_mode     == item.ch_mode    ;
		this.node_pixel_data_repeat == item.data_repeat;
	}

    function new(string name = "dau_core_pix_repeat_node_policy");
        super.new(name);
        c_dau_core_pix_repeat_node_policy.constraint_mode(0);
    endfunction 

    virtual function void set_policy(int id0=0,int id1=0,int id2=0);
        c_dau_core_pix_repeat_node_policy.constraint_mode(1);
        this.node_pixel_ch_mode     = id0[3:1];
        this.node_pixel_data_repeat = id0[0:0];
    endfunction

    virtual function void remap();
    endfunction

endclass:dau_core_pix_repeat_node_policy

`endif//__dau_core_pix_repeat_node_policy__ 

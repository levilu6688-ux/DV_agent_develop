`ifndef __function_node_policy__ 
`define __function_node_policy__ 

class function_node_policy extends npu_dau_core_cfg_policy_base;
    bit[4:0]  node_function_en;

    constraint c_node_function_en {
		this.node_function_en[0] == item.m_common_cfg.trans_en  ;
		this.node_function_en[1] == item.m_common_cfg.padding_en;
		this.node_function_en[2] == item.m_common_cfg.topk_en   ;
		this.node_function_en[3] == item.m_common_cfg.max_en    ;
		this.node_function_en[4] == item.m_pix_repeat_cfg.en    ;
	}

    function new(string name = "function_node_policy");
        super.new(name);
        c_node_function_en.constraint_mode(0);
    endfunction 

    virtual function void set_policy(int id0=0,int id1=0,int id2=0);
        c_node_function_en.constraint_mode(1);
        this.node_function_en = id0;
    endfunction

    virtual function void remap();
    endfunction

endclass:function_node_policy

`endif//__function_node_policy__ 

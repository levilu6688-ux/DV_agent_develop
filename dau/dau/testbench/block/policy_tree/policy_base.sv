`ifndef __policy_base__
`define __policy_base__

class policy_base#(type ITEM=uvm_object) implements policy_handler;
    ITEM item;
    string target;
    string name;

    function new (string name="");
        this.name = name;
    endfunction

    virtual function void set_item(ITEM item);
        this.item = item;
    endfunction

    virtual function void set_policy(int id0=0,int id1=0,int id2=0);
    endfunction 
    
    virtual function void remap();
    endfunction 
endclass
`endif//__policy_base__

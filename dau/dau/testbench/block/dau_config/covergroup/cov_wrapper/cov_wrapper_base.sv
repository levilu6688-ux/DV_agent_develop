`ifndef __cov_wrapper_base__
`define __cov_wrapper_base__

class cov_wrapper_base#(type ITEM=uvm_object);
    ITEM item;
    string name;

    function new (string name="");
        this.name = name;
    endfunction

    virtual function void sample(ITEM item);
        this.item = item;
    endfunction
    
endclass
`endif//__cov_wrapper_base__

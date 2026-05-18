`ifndef __npu_dau_pool__ 
`define __npu_dau_pool__ 

class npu_dau_pool #(type ITEM);
    local string name;
    ITEM queue[$];
    ITEM cfg;

    function new(string name = "npu_dau_pool");
        this.name = name;
    endfunction 

    function put(ITEM trans);
        $cast(cfg,trans.clone());
        queue.push_back(cfg);
    endfunction 

    function int get_size();
        return queue.size();
    endfunction 

    function ITEM get();
        return queue.pop_front();
    endfunction 

    function ITEM peak(int index);
        return queue[index];
    endfunction 

endclass:npu_dau_pool 

`endif//__npu_dau_pool__ 

`ifndef __policy_queue__ 
`define __policy_queue__ 

class policy_queue #(type ITEM=policy_handler);
    local string name;
    ITEM queue[$];
    ITEM hd;

    function new(string name = "policy_queue");
        this.name = name;
    endfunction 

    function put(ITEM handler);
        queue.push_back(handler);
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
	
	function void policy_reset();
        queue.delete();
    endfunction

virtual function remap();
    foreach(queue[i])queue[i].remap();
endfunction

endclass:policy_queue 

`endif//__policy_queue__ 

`ifndef __dmaocm_start_cfg_policy_base__ 
`define __dmaocm_start_cfg_policy_base__ 

class dmaocm_start_cfg_policy_base extends policy_base#(npu_dmaocm_cfg);
    function new(string name = "dmaocm_start_cfg_policy_base");
        super.new(name);
    endfunction 
endclass:dmaocm_start_cfg_policy_base 

`endif//__dmaocm_start_cfg_policy_base__ 


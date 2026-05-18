`ifndef __dmaocm_queue_cfg_cov_wrapper__ 
`define __dmaocm_queue_cfg_cov_wrapper__ 

class dmaocm_queue_cfg_cov_wrapper extends cov_wrapper_base#(dmaocm_queue_cfg);

    function new (string name="");
        this.name = name;
        //dmaocm_queue_cfg_cg = new();
    endfunction

    //covergroup dmaocm_queue_cfg_cg();                     
    //    option.name = "dmaocm_queue_cfg_coverage_model"; 
    //    option.per_instance    = 1;     
    //    //type_option.merge_instances = 0;      
    //endgroup:dmaocm_queue_cfg_cg

    virtual function void sample(ITEM item);
        super.sample(item);
        //this.dmaocm_queue_cfg_cg.sample();
    endfunction

endclass:dmaocm_queue_cfg_cov_wrapper

`endif// __dmaocm_queue_cfg_cov_wrapper__ 

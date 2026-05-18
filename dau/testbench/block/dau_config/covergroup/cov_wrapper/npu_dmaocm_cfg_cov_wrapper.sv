`ifndef __npu_dmaocm_cfg_cov_wrapper__ 
`define __npu_dmaocm_cfg_cov_wrapper__ 

class npu_dmaocm_cfg_cov_wrapper extends cov_wrapper_base#(npu_dmaocm_cfg);

    function new (string name="");
        this.name = name;
        //npu_dmaocm_cfg_cg = new();
    endfunction

    //covergroup npu_dmaocm_cfg_cg();                     
    //    option.name = "npu_dmaocm_cfg_coverage_model"; 
    //    option.per_instance    = 1;     
    //    //type_option.merge_instances = 0;      
    //endgroup:npu_dmaocm_cfg_cg

    virtual function void sample(ITEM item);
        super.sample(item);
        //this.npu_dmaocm_cfg_cg.sample();
    endfunction

endclass:npu_dmaocm_cfg_cov_wrapper

`endif// __npu_dmaocm_cfg_cov_wrapper__ 

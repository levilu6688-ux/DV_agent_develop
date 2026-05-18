`ifndef __dau_core_start_cfg_cov_wrapper__ 
`define __dau_core_start_cfg_cov_wrapper__ 

class dau_core_start_cfg_cov_wrapper extends cov_wrapper_base#(dau_core_start_cfg);

    function new (string name="");
        this.name = name;
        //dau_core_start_cfg_cg = new();
    endfunction

    //covergroup dau_core_start_cfg_cg();                     
    //    option.name = "dau_core_start_cfg_coverage_model"; 
    //    option.per_instance    = 1;     
    //    //type_option.merge_instances = 0;      
    //endgroup:dau_core_start_cfg_cg

    virtual function void sample(ITEM item);
        super.sample(item);
        //this.dau_core_start_cfg_cg.sample();
    endfunction

endclass:dau_core_start_cfg_cov_wrapper

`endif// __dau_core_start_cfg_cov_wrapper__ 

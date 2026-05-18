`ifndef __dau_core_common_cfg_cov_wrapper__ 
`define __dau_core_common_cfg_cov_wrapper__ 

class dau_core_common_cfg_cov_wrapper extends cov_wrapper_base#(dau_core_common_cfg) ;

    covergroup dau_common_cg();                     
        option.name = "dau_common_coverage_model"; 
        option.per_instance    = 0;     
        type_option.merge_instances = 1;      
        PADDING_EN  : coverpoint item.padding_en  {
												bins padding_dis= {0};
												bins padding_en = {1};
												}
        TRANS_EN : coverpoint item.trans_en       {
												bins trans_dis= {0};
												bins trans_en = {1};
												}
        TOPK_EN  : coverpoint item.topk_en        {	
												bins topk_dis= {0};
												bins topk_en = {1};
												}
		CASCADE : cross PADDING_EN,TRANS_EN,TOPK_EN;

    endgroup:dau_common_cg

    function new (string name="");
        super.new(name);
        this.name = name;
        dau_common_cg = new();
    endfunction

    virtual function void sample(ITEM item);
        super.sample(item);
        dau_common_cg.sample();
    endfunction

endclass:dau_core_common_cfg_cov_wrapper

`endif 

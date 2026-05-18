`ifndef __dau_core_topk_cfg_cov_wrapper__ 
`define __dau_core_topk_cfg_cov_wrapper__ 

class dau_core_topk_cfg_cov_wrapper extends cov_wrapper_base#(dau_core_topk_cfg) ;

    class topk_toggle_cg_wrap;

        covergroup topk_toggle_cg  with function sample(bit bb);                     
            option.name = "topk_toggle_cg"; 
            option.per_instance  = 1;     

            coverpoint bb {bins tgl = (1=>0=>1);}
        endgroup:topk_toggle_cg 

        function new();
            topk_toggle_cg  = new();
        endfunction

        function sample(bit bb);
            topk_toggle_cg.sample(bb);
        endfunction

        function set_instance_name(string name);
            topk_toggle_cg.set_inst_name(name);
        endfunction

    endclass:topk_toggle_cg_wrap

    covergroup topk_cfg_cg();                     
		option.name = "topk_common_coverage_model"; 
        option.per_instance    = 0;     
        type_option.merge_instances = 1;      
        MAXMIN_NUM_M1    : coverpoint item.maxmin_num_m1  {bins maxmin_num_m1[] = {[0:127]};}
        SORT_TYPE        : coverpoint item.sort_type      {bins sort_type[]  = {[0:1]};}
        OUT_MODE         : coverpoint item.out_mode       {bins out_mode[] = {[0:3]};}
		EQ_DAT_INSERT_SEL: coverpoint item.eq_dat_insert_sel {bins eq_dat_insert_sel[] ={[0:1]};}

		MAXMIN_NUM_M1_0  : coverpoint item.maxmin_num_m1  {bins maxmin_num_m1_1[] = {0};}
		MAXMIN_NUM_M1_127: coverpoint item.maxmin_num_m1  {bins maxmin_num_m1_127[] = {127};}

		TOPK_FUNC_CROSS_0  : cross MAXMIN_NUM_M1_0,SORT_TYPE,OUT_MODE,EQ_DAT_INSERT_SEL;
		TOPK_FUNC_CROSS_127: cross MAXMIN_NUM_M1_127,SORT_TYPE,OUT_MODE,EQ_DAT_INSERT_SEL;
    endgroup:topk_cfg_cg

    topk_toggle_cg_wrap  g_topk_total_num_m1_toggle_cg[19]; 
     
    function new (string name="");
        super.new(name);
        this.name = name;

        topk_cfg_cg = new();
        foreach(g_topk_total_num_m1_toggle_cg[i])   begin 
			g_topk_total_num_m1_toggle_cg[i] = new();
			g_topk_total_num_m1_toggle_cg[i].set_instance_name($sformatf("g_topk_total_num_m1_toggle_cg[%0d]",i));   
		end

    endfunction

    virtual function void sample(ITEM item);
        super.sample(item);
        topk_cfg_cg.sample();
        foreach(g_topk_total_num_m1_toggle_cg[i]) g_topk_total_num_m1_toggle_cg[i].sample(item.total_num_m1[i]);
    endfunction

endclass:dau_core_topk_cfg_cov_wrapper

`endif

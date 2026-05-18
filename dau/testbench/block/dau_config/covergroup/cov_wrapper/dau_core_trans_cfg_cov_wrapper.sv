`ifndef __dau_core_trans_cfg_cov_wrapper__ 
`define __dau_core_trans_cfg_cov_wrapper__ 

class dau_core_trans_cfg_cov_wrapper extends cov_wrapper_base#(dau_core_trans_cfg) ;

    class trans_toggle_cg_wrap;

        covergroup trans_toggle_cg  with function sample(bit bb);                     
            option.name = "trans_toggle_cg"; 
            option.per_instance  = 1;     

            coverpoint bb {bins tgl = (1=>0=>1);}
        endgroup:trans_toggle_cg 

        function new();
            trans_toggle_cg  = new();
        endfunction

        function sample(bit bb);
            trans_toggle_cg.sample(bb);
        endfunction

        function set_instance_name(string name);
            trans_toggle_cg.set_inst_name(name);
        endfunction

    endclass:trans_toggle_cg_wrap

    covergroup trans_cfg_cg();                     
        option.name = "trans_common_coverage_model"; 
        option.per_instance    = 0;     
        type_option.merge_instances = 1;      

        SUBTRANS0_EN        : coverpoint item.m_subtrans[0].en     { bins 	subtrans0_en[] = {[0:1]};}
        SUBTRANS1_EN        : coverpoint item.m_subtrans[1].en     { bins 	subtrans1_en[] = {[0:1]};}
        SUBTRANS2_EN        : coverpoint item.m_subtrans[2].en     { bins 	subtrans2_en[] = {[0:1]};}
        SUBTRANS3_EN        : coverpoint item.m_subtrans[3].en     { bins 	subtrans3_en[] = {[0:1]};}
        SUBTRANS4_EN        : coverpoint item.m_subtrans[4].en     { bins 	subtrans4_en[] = {[0:1]};}
		CROP_LINE_EN        : coverpoint item.m_crop.crop_line_en  { bins 	crop_line_en[] = {[0:1]};}
		CROP_CYCLE_EN       : coverpoint item.m_crop.crop_cycle_en { bins 	crop_cycle_en[] = {[0:1]};}

		SUBTRANS0_BAYER_CYCLE_MAX     :coverpoint item.m_subtrans[0].bayer_cycle_max { 
											bins   subtrans0_bayer_cycle_max = {[0:15]};}										
		SUBTRANS1_BAYER_CYCLE_MAX     :coverpoint item.m_subtrans[1].bayer_cycle_max { 
											bins   subtrans1_bayer_cycle_max = {[0:7]};}										
		SUBTRANS2_BAYER_CYCLE_MAX     :coverpoint item.m_subtrans[2].bayer_cycle_max { 
											bins   subtrans2_bayer_cycle_max = {[0:3]};}										
		SUBTRANS3_BAYER_CYCLE_MAX     :coverpoint item.m_subtrans[3].bayer_cycle_max { 
											bins   subtrans3_bayer_cycle_max = {[0:1]};}										
		SUBTRANS4_BAYER_CYCLE_MAX     :coverpoint item.m_subtrans[4].bayer_cycle_max { 
											bins   subtrans4_bayer_cycle_max = {[0:0]};}	
											
		TRANS_ALL_CROSS     :cross SUBTRANS0_EN,SUBTRANS1_EN,SUBTRANS2_EN,SUBTRANS3_EN,SUBTRANS4_EN,CROP_LINE_EN,CROP_CYCLE_EN;


    endgroup:trans_cfg_cg

    function new (string name="");
        super.new(name);
        this.name = name;
		trans_cfg_cg = new();
    endfunction

    virtual function void sample(ITEM item);
        super.sample(item);
        trans_cfg_cg.sample();
    endfunction

endclass:dau_core_trans_cfg_cov_wrapper

`endif


    //covergroup dau_standard_common_cg();                     
    //    option.name = "dau_core_layer_cfg_coverage_model"; 
    //    option.per_instance = 0;     
    //    type_option.merge_instances = 1;      
    //    BIG_IFM_WIDTH_M1          : coverpoint item.ifm_width_m1          {bins ifm_width_m1[] = {[0:1535]};}
    //    BIG_IFM_HEIGHT_M1         : coverpoint item.ifm_height_m1         {bins ifm_height_m1[] = {[0:4095]};}
    //endgroup:dau_standard_common_cg


    //covergroup dau_standard_cg();                     
    //    option.name = "dau_standard_coverage_model"; 
    //    option.per_instance    = 0;     
    //    type_option.merge_instances = 1;      
    //    shape_height_width:cross dau_standard_common_cg.SHAPE_IFM_WIDTH_M1, 
    //                             dau_standard_common_cg.SHAPE_IFM_HEIGHT_M1;        
    //endgroup:dau_standard_cg

`ifndef __dau_core_padding_cfg_cov_wrapper__ 
`define __dau_core_padding_cfg_cov_wrapper__ 

class dau_core_padding_cfg_cov_wrapper extends cov_wrapper_base#(dau_core_padding_cfg) ;

    class padding_toggle_cg_wrap;

        covergroup padding_toggle_cg  with function sample(bit bb);                     
            option.name = "padding_toggle_cg"; 
            option.per_instance  = 1;     

            coverpoint bb {bins tgl = (1=>0=>1);}
        endgroup:padding_toggle_cg 

        function new();
            padding_toggle_cg  = new();
        endfunction

        function sample(bit bb);
            padding_toggle_cg.sample(bb);
        endfunction

        function set_instance_name(string name);
            padding_toggle_cg.set_inst_name(name);
        endfunction

    endclass:padding_toggle_cg_wrap

    covergroup padding_cfg_cg();                     
        option.name = "padding_common_coverage_model"; 
        option.per_instance    = 0;     
        type_option.merge_instances = 1;      

        PADDING_TOP_LINE        : coverpoint item.top_line  	{	
																	bins top_line_0_d100     = {[0:100]};
																	bins top_line_d101_h3fff = {[101:15'h3fff]};
																	bins top_line_h4000_h    = {[15'h4000:15'h7fff]};
																}
        PADDING_MID_LINE        : coverpoint item.mid_line		{	
																	bins mid_line_0_d100     = {[1:100]};
																	bins mid_line_d101_h3fff = {[101:15'h3fff]};
																	bins mid_line_h4000_h    = {[15'h4000:15'h7fff]};
																}

        PADDING_BOTTOM_LINE     : coverpoint item.bottom_line	{
																	bins bottom_line_0_d100       = {[0:100]};
																	bins bottom_line_d101_h3fff   = {[101:15'h3fff]};
																	bins bottom_line_h4000_h3ffff = {[15'h4000:15'h7fff]};
																}
						
		PADDING_LEFT_LEN        : coverpoint item.left_len	    {	
																	bins left_len_0_d100        ={[0:100]};
																	bins left_len_d101_h1ffff   ={[101:18'h1_ffff]};
																	bins left_len_h20000_h3ffff ={[18'h2_0000:18'h3_ffff]};
																}
		PADDING_DATA_LEN        : coverpoint item.data_len	    {
																	bins data_len_0_d100        ={[1:100]};
																	bins data_len_d101_h1ffff   ={[101:18'h1_ffff]};
																	bins data_len_h20000_h3ffff ={[18'h2_0000:18'h3_ffff]};
																}
		PADDING_RIGHT_LEN       : coverpoint item.right_len     {
																	bins data_len_0_d100        ={[0:100]};
																	bins data_len_d101_h1ffff   ={[101:18'h1_ffff]};
																	bins data_len_h20000_h3ffff ={[18'h2_0000:18'h3_ffff]};
																}

    endgroup:padding_cfg_cg

    padding_toggle_cg_wrap  g_padding_const_toggle_cg[32]; 
     
    function new (string name="");
        super.new(name);
        this.name = name;

        padding_cfg_cg = new();
        foreach(g_padding_const_toggle_cg[i])   begin 
			g_padding_const_toggle_cg[i] = new();
			g_padding_const_toggle_cg[i].set_instance_name($sformatf("g_padding_const_toggle_cg[%0d]",i));   
		end

    endfunction

    virtual function void sample(ITEM item);
        super.sample(item);
        padding_cfg_cg.sample();
        foreach(g_padding_const_toggle_cg[i]) g_padding_const_toggle_cg[i].sample(item.padding_const[i]);
    endfunction

endclass:dau_core_padding_cfg_cov_wrapper

`endif

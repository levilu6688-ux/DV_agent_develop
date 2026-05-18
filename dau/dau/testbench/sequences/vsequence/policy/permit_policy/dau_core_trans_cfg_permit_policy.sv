`ifndef __dau_core_trans_cfg_permit_policy__ 
`define __dau_core_trans_cfg_permit_policy__ 

class dau_core_trans_cfg_permit_policy extends dau_core_trans_cfg_policy_base;
    function new(string name = "dau_core_trans_cfg_permit_policy");
        super.new(name);
    endfunction 

	constraint c_subtrans_bayer_cycle_max{
  		item.m_sub_trans[0].bayer_cycle_max inside {[0:15]};
  		item.m_sub_trans[1].bayer_cycle_max inside {[0:7]} ;
  		item.m_sub_trans[2].bayer_cycle_max inside {[0:3]} ;
  		item.m_sub_trans[3].bayer_cycle_max inside {[0:1]} ;
  		item.m_sub_trans[4].bayer_cycle_max inside {[0:0]} ;
  	}

	constraint c_crop_line_cycle_max{
		item.crop_line_max < item.crop_input_line_max;
		if(item.crop_line_en){
			item.crop_output_line_num == item.crop_input_line_max - item.crop_line_max;
		}else{
			item.crop_output_line_num == 32'(item.crop_input_line_max + 1);
		}
	}

	constraint c_crop_cycle_cycle_max{
		item.crop_cycle_max < item.crop_input_cycle_max;
		if(item.crop_cycle_en){
			item.crop_output_cycle_num == item.crop_input_cycle_max - item.crop_cycle_max;
		}else{
			item.crop_output_cycle_num == 32'(item.crop_input_cycle_max + 1);
		}
	}

  	constraint c_batch_num_limit{
  		item.tran_N0 dist{[0:100]:/95,[101:'hfff]:/4,['h1000:'hffff]:/1};
  		item.tran_N1 dist{[0:100]:/95,[101:'hfff]:/4,['h1000:'hffff]:/1};
  		item.tran_N2 dist{[0:100]:/95,[101:'hfff]:/4,['h1000:'hffff]:/1};
  		item.tran_N3 dist{[0:100]:/95,[101:'hfff]:/4,['h1000:'hffff]:/1};
  		item.tran_N4 dist{[0:100]:/95,[101:'hfff]:/4,['h1000:'hffff]:/1};

		item.crop_input_cycle_max dist {[0:100]:/60,[101:'hfff]:/10,['h1000:{16{1'b1}}]:/30};
		item.crop_input_line_max  dist {[0:100]:/60,[101:'hfff]:/10,['h1000:{16{1'b1}}]:/30};
		item.crop_cycle_max       dist {[0:100]:/60,[101:'hfff]:/10,['h1000:{16{1'b1}}]:/30};
		item.crop_line_max        dist {[0:100]:/60,[101:'hfff]:/10,['h1000:{16{1'b1}}]:/30};
		
		item.batchNum   dist {[1:20]:/10,[21:500]:/10,[501:1000]:/10};
  	}
	
	constraint c_trans_cycles{
		if(item.trans_en == 0){
			item.icycles_m1    == item.ocycles_m1;
			item.crop_cycle_en == 0;
			item.crop_line_en  == 0;
			foreach(item.m_sub_trans[i]){
				item.m_sub_trans[i].en == 0;
			}
		}
		else {
  			item.icycles_m1 == 64'((item.m_sub_trans[0].bayer_cycle_max + 1)*2*item.tran_N0 - 1);
  			(item.m_sub_trans[0].bayer_cycle_max + 1)*2*(item.tran_N0) == 64'((item.m_sub_trans[1].bayer_cycle_max+1)*2*item.tran_N1);
  			(item.m_sub_trans[1].bayer_cycle_max + 1)*2*(item.tran_N1) == 64'((item.m_sub_trans[2].bayer_cycle_max+1)*2*item.tran_N2);
  			(item.m_sub_trans[2].bayer_cycle_max + 1)*2*(item.tran_N2) == 64'((item.m_sub_trans[3].bayer_cycle_max+1)*2*item.tran_N3);
  			(item.m_sub_trans[3].bayer_cycle_max + 1)*2*(item.tran_N3) == 64'((item.m_sub_trans[4].bayer_cycle_max+1)*2*item.tran_N4);
			(item.crop_input_cycle_max+1)*(item.crop_input_line_max+1)*(item.batchNum) == 64'((item.m_sub_trans[4].bayer_cycle_max+1)*2*(item.tran_N4));
  			item.ocycles_m1 == 64'((item.crop_output_cycle_num)*(item.crop_output_line_num)*(item.batchNum) - 1);
		}
  	}
	
	constraint c_trans_solve_performance{
		foreach (item.m_sub_trans[i]) {
			solve item.m_sub_trans[i].bayer_cycle_max before item.icycles_m1;
			solve item.m_sub_trans[i].input_data_width before item.icycles_m1;
			solve item.m_sub_trans[i].select_function before item.icycles_m1;
			solve item.m_sub_trans[i].en before item.icycles_m1;
		}
		solve item.tran_N0 before item.icycles_m1;
		solve item.tran_N1 before item.icycles_m1;
		solve item.tran_N2 before item.icycles_m1;
		solve item.tran_N3 before item.icycles_m1;
		solve item.tran_N4 before item.icycles_m1;
		solve item.crop_line_max before item.icycles_m1;
		solve item.crop_cycle_max before item.icycles_m1;
		solve item.crop_input_line_max before item.icycles_m1;
		solve item.crop_input_cycle_max before item.icycles_m1;

		foreach (item.m_sub_trans[i]) {
			solve item.m_sub_trans[i].bayer_cycle_max before item.ocycles_m1;
			solve item.m_sub_trans[i].input_data_width before item.ocycles_m1;
			solve item.m_sub_trans[i].select_function before item.ocycles_m1;
			solve item.m_sub_trans[i].en before item.ocycles_m1;
		}
		solve item.tran_N0 before item.ocycles_m1;
		solve item.tran_N1 before item.ocycles_m1;
		solve item.tran_N2 before item.ocycles_m1;
		solve item.tran_N3 before item.ocycles_m1;
		solve item.tran_N4 before item.ocycles_m1;

		solve item.crop_line_max before item.ocycles_m1;
		solve item.crop_cycle_max before item.ocycles_m1;
		solve item.crop_input_line_max before item.ocycles_m1;
		solve item.crop_input_cycle_max before item.ocycles_m1;
	}
endclass:dau_core_trans_cfg_permit_policy

`endif//__dau_core_trans_cfg_permit_policy__ 

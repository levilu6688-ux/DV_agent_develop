`ifndef __dau_core_padding_cfg_permit_policy__ 
`define __dau_core_padding_cfg_permit_policy__ 

class dau_core_padding_cfg_permit_policy extends dau_core_padding_cfg_policy_base;
    function new(string name = "dau_core_padding_cfg_permit_policy");
        super.new(name);
    endfunction 

	constraint c_padding_line{
	  	if(item.padding_en) {
	  		item.mid_line != 0 ;
	  	} 
		else {
			item.mid_line == 0;
		}	  		
	}
	
	constraint c_padding_len{
	  	if(item.padding_en) {
	  		item.data_len != 0;
		}
		else {
			item.data_len == 0;
		}
	  	(item.left_len+item.right_len+item.data_len) % 64 == 0;
	}
	
	constraint c_padding_cycles{
		if(item.padding_en == 0){
			item.icycles_m1 == item.ocycles_m1;
		} 
		else {
	  		item.icycles_m1 == 64'(((item.data_len-1)/64+1) * item.mid_line*item.batchNum - 1);
	  		item.ocycles_m1 == 64'(((item.left_len+item.right_len+item.data_len-1)/64+1)*(item.top_line + item.mid_line + item.bottom_line) * item.batchNum - 1);
		}
	}

	constraint c_padding_dist{
		item.top_line    dist {[0:100]:/60,[101:'hfff]:/10,['h1000:{15{1'b1}}]:/30};
		item.bottom_line dist {[0:100]:/60,[101:'hfff]:/10,['h1000:{15{1'b1}}]:/30};
		item.mid_line    dist {[0:100]:/60,[101:'hfff]:/10,['h1000:{15{1'b1}}]:/30};
		item.left_len    dist {[0:100]:/60,[101:'hfff]:/10,['h1000:{18{1'b1}}]:/30};
		item.data_len    dist {[0:100]:/60,[101:'hfff]:/10,['h1000:{18{1'b1}}]:/30};
		item.right_len   dist {[0:100]:/60,[101:'hfff]:/10,['h1000:{18{1'b1}}]:/30};
		item.batchNum    dist {[1:20]:/10,[21:500]:/10,[501:1000]:/10};
	}

	constraint c_padding_solve_performance{
		solve item.icycles_m1  before item.ocycles_m1;

		solve item.top_line    before item.icycles_m1;
		solve item.mid_line    before item.icycles_m1;
		solve item.bottom_line before item.icycles_m1;
		solve item.left_len    before item.icycles_m1;
		solve item.data_len    before item.icycles_m1;
		solve item.right_len   before item.icycles_m1;

		solve item.top_line    before item.ocycles_m1;
		solve item.mid_line    before item.ocycles_m1;
		solve item.bottom_line before item.ocycles_m1;
		solve item.left_len    before item.ocycles_m1;
		solve item.data_len    before item.ocycles_m1;
		solve item.right_len   before item.ocycles_m1;
	}
endclass:dau_core_padding_cfg_permit_policy

`endif//__dau_core_padding_cfg_permit_policy__ 

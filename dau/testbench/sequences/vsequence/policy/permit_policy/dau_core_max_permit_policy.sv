`ifndef __dau_core_max_permit_policy__ 
`define __dau_core_max_permit_policy__ 

class dau_core_max_permit_policy extends dau_core_max_cfg_policy_base;
    function new(string name = "dau_core_max_permit_policy");
        super.new(name);
    endfunction 

	constraint c_max_cycles {
		if(item.max_en == 0){
			item.ocycles_m1 == item.icycles_m1;
		}
		else {
			item.ch_num_per_cycle == ((item.data_mode > 1) ? 8 : 16);
			item.cycle_per_batch  == (item.ch_num_m1/item.ch_num_per_cycle + 1);
			item.batchNum         == 64'((item.icycles_m1 + 1)/item.cycle_per_batch);
			((item.icycles_m1 + 1) % item.cycle_per_batch) == 0;
			item.ocycles_m1  == (item.batchNum - 1);  
			item.ch_num_m1 dist {[0:100]:/60,[101:'hfff]:/10,['h1000:{20{1'b1}}]:/30};
			item.batchNum  dist {[1:3]:/10,[4:500]:/10,[501:1000]:/10};
		}
	}

	constraint c_max_common{
		item.data_mode inside {0,1,2};
	}

	constraint c_max_solve_performance{
		solve item.ch_num_m1 before item.icycles_m1;
		solve item.ch_num_m1 before item.ocycles_m1;
		solve item.data_mode before item.icycles_m1;
		solve item.data_mode before item.ocycles_m1;
		solve item.cmp_mode  before item.icycles_m1;
		solve item.cmp_mode  before item.ocycles_m1;
	}
	
endclass:dau_core_max_permit_policy

`endif//__dau_core_max_permit_policy__ 

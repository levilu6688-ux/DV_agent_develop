`ifndef __dau_core_pix_repeat_cfg_permit_policy__ 
`define __dau_core_pix_repeat_cfg_permit_policy__ 

class dau_core_pix_repeat_cfg_permit_policy extends dau_core_pix_repeat_cfg_policy_base;
    function new(string name = "dau_core_pix_repeat_cfg_permit_policy");
        super.new(name);
    endfunction 

	constraint c_pix_repeat_cycles{
		if(item.en){
			item.icycles_m1 == 64'((((item.ch_max+1)*(4<<item.ch_mode)-1)/256 + 1) * item.batchNum - 1);
			item.ocycles_m1 == 64'((((item.ch_max+1)*(item.repeat_max+1)*(4<<item.ch_mode)-1)/256+1) * item.batchNum - 1);
		}
		else {
			item.ocycles_m1 == item.icycles_m1;
		}
	}
    constraint c_pix_ch_mode {
        item.ch_mode inside {0,1,2,3,4,5,6};
    }
    
    constraint c_pix_repeat_max{
        item.ch_mode==0 -> item.repeat_max inside {0,1,3,7,15,31,63,64*item.N-1};
        item.ch_mode==1 -> item.repeat_max inside {0,1,3,7,15,31,32*item.N-1};
        item.ch_mode==2 -> item.repeat_max inside {0,1,3,7,15,16*item.N-1};
        item.ch_mode==3 -> item.repeat_max inside {0,1,3,7,8*item.N-1};
        item.ch_mode==4 -> item.repeat_max inside {0,1,3,4*item.N-1};
        item.ch_mode==5 -> item.repeat_max inside {0,1,2*item.N-1};
        item.ch_mode==6 -> item.repeat_max inside {0,1*item.N-1};
        item.N > 1;
    }

    constraint c_pix_repeat_cycle{
        item.ch_mode==0 -> (item.repeat_max+1)*(item.ch_max+1)%64 == 0;
        item.ch_mode==1 -> (item.repeat_max+1)*(item.ch_max+1)%32 == 0;
        item.ch_mode==2 -> (item.repeat_max+1)*(item.ch_max+1)%16 == 0;
        item.ch_mode==3 -> (item.repeat_max+1)*(item.ch_max+1)%8  == 0;
        item.ch_mode==4 -> (item.repeat_max+1)*(item.ch_max+1)%4  == 0;
        item.ch_mode==5 -> (item.repeat_max+1)*(item.ch_max+1)%2  == 0;
    }

	constraint c_padding_dist{
		item.repeat_max dist {[0:100]:/60,[101:'hfff]:/10,['h1000:{24{1'b1}}]:/30};
		item.ch_max     dist {[0:100]:/60,[101:'hfff]:/10,['h1000:{12{1'b1}}]:/30};
		item.batchNum   dist {[1:20]:/10,[21:500]:/10,[501:1000]:/10};
	}

	constraint c_pix_repeat_solve_performance{
		solve item.icycles_m1 before item.ocycles_m1;
	}
endclass:dau_core_pix_repeat_cfg_permit_policy

`endif//__dau_core_pix_repeat_cfg_permit_policy__ 

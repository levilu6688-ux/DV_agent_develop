`ifndef __dau_core_topk_permit_policy__ 
`define __dau_core_topk_permit_policy__ 

class dau_core_topk_permit_policy extends dau_core_topk_cfg_policy_base;
    function new(string name = "dau_core_topk_permit_policy");
        super.new(name);
    endfunction 

	constraint c_topk_cycles {
		if(item.topk_en == 0){
			item.ocycles_m1 == item.icycles_m1;
		}
		else {
			item.icycles_m1 == 64'(((item.total_num_m1+1)/8 + (|((item.total_num_m1+1)%8))) * item.batchNum - 1);
			if(item.out_mode>1){
				item.ocycles_m1 == 64'((((item.maxmin_num_m1+1)/8 + (((item.maxmin_num_m1+1)%8)? 1 : 0))*2) * item.batchNum - 1);
			}
			else{
				item.ocycles_m1 == 64'(((item.maxmin_num_m1+1)/8 + (((item.maxmin_num_m1+1)%8)? 1 : 0)) * item.batchNum -1);
			}
		}
		item.batchNum   dist {[1:20]:/10,[21:500]:/10,[501:1000]:/10};
		item.total_num_m1 dist {[0:100]:/60,[101:'hfff]:/10,['h1000:{21{1'b1}}]:/30};
	}

	constraint c_topk_cons{
		item.maxmin_num_m1 <= item.total_num_m1;
	}

	constraint c_topk_solve_performance{
		solve item.maxmin_num_m1 before item.icycles_m1;
		solve item.out_mode      before item.icycles_m1;
		solve item.total_num_m1  before item.icycles_m1;
		solve item.batchNum      before item.icycles_m1;

		solve item.maxmin_num_m1 before item.ocycles_m1;
		solve item.out_mode      before item.ocycles_m1;
		solve item.total_num_m1  before item.ocycles_m1;
		solve item.batchNum      before item.ocycles_m1;
	}
	
endclass:dau_core_topk_permit_policy

`endif//__dau_core_topk_permit_policy__ 

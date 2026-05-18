`ifndef __dau_core_sub_trans_permit_policy__ 
`define __dau_core_sub_trans_permit_policy__ 

class dau_core_sub_trans_permit_policy extends dau_core_sub_trans_policy_base;
    function new(string name = "dau_core_subtrans_permit_policy");
        super.new(name);
    endfunction 

  	constraint c_subtrans_input_data_width{
  		item.input_data_width inside {[0:4]};
  	}

  	constraint c_subtrans_select_function{
  		item.select_function inside {[0:2]};
  	}
endclass:dau_core_sub_trans_permit_policy

`endif//__dau_core_sub_trans_permit_policy__ 

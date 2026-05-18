`ifndef __npu_dau_core_cfg_permit_policy__ 
`define __npu_dau_core_cfg_permit_policy__ 

class npu_dau_core_cfg_permit_policy extends npu_dau_core_cfg_policy_base;
    function new(string name = "npu_dau_core_cfg_permit_policy");
        super.new(name);
    endfunction 

	constraint c_core_cfg_cycles{
		item.m_padding_cfg.icycles_m1 == item.icycles_m1                 ;
		item.m_trans_cfg.icycles_m1   == item.m_padding_cfg.ocycles_m1   ;
		item.m_topk_cfg.icycles_m1    == item.m_trans_cfg.ocycles_m1     ;
		item.m_max_cfg.icycles_m1     == item.m_topk_cfg.ocycles_m1      ;
		item.m_pix_repeat_cfg.icycles_m1 == item.m_max_cfg.ocycles_m1    ;
		item.ocycles_m1               == item.m_pix_repeat_cfg.ocycles_m1; 
	}

	constraint c_common_cfg{
		`ifndef BIG_CYCLES
			item.m_padding_cfg.ocycles_m1    < 2000;
			item.m_trans_cfg.ocycles_m1      < 2000;
			item.m_pix_repeat_cfg.ocycles_m1 < 2000;

		`else
			item.m_padding_cfg.ocycles_m1    < {`LOCAL_OCM_AW-`AXI_ADDR_LOW{1'b1}};
			item.m_trans_cfg.ocycles_m1      < {`LOCAL_OCM_AW-`AXI_ADDR_LOW{1'b1}};
			item.m_topk_cfg.ocycles_m1       < {`LOCAL_OCM_AW-`AXI_ADDR_LOW{1'b1}};
			item.m_max_cfg.icycles_m1        < {`LOCAL_OCM_AW-`AXI_ADDR_LOW{1'b1}};
			item.m_pix_repeat_cfg.ocycles_m1 < {`LOCAL_OCM_AW-`AXI_ADDR_LOW{1'b1}};
		`endif
		
		item.icycles_m1 == item.m_common_cfg.core_icycles_m1;
		item.ocycles_m1 == item.m_common_cfg.core_ocycles_m1;

		item.m_start_cfg.compute_start == 1;
		
		item.m_common_cfg.padding_en   == item.m_padding_cfg.padding_en;
		item.m_common_cfg.trans_en     == item.m_trans_cfg.trans_en    ;
		item.m_common_cfg.topk_en      == item.m_topk_cfg.topk_en      ;
		item.m_common_cfg.max_en       == item.m_max_cfg.max_en        ;
	}

endclass:npu_dau_core_cfg_permit_policy

`endif//__npu_dau_core_cfg_permit_policy__ 

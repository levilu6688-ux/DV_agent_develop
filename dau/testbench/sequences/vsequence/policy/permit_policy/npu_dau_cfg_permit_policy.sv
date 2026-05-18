`ifndef __npu_dau_cfg_permit_policy__ 
`define __npu_dau_cfg_permit_policy__ 

class npu_dau_cfg_permit_policy extends npu_dau_cfg_policy_base;
    function new(string name = "npu_dau_cfg_permit_policy");
        super.new(name);
    endfunction 

    constraint c_ocm_all_buffer_total_size {

    	32'(item.m_dau_core.icycles_m1) == 32'(item.m_rdmaocm.bytes_max[`LOCAL_OCM_AW-1:5]+1)*
										32'(item.m_rdmaocm.line_max[0]+1)*
										32'(item.m_rdmaocm.line_max[1]+1)*
										32'(item.m_rdmaocm.line_max[2]+1)*
										32'(item.m_rdmaocm.line_max[3]+1) - 1;
    	32'(item.m_dau_core.ocycles_m1) == 32'(item.m_wdmaocm.bytes_max[`LOCAL_OCM_AW-1:5]+1)*
										32'(item.m_wdmaocm.line_max[0]+1)*
										32'(item.m_wdmaocm.line_max[1]+1)*
										32'(item.m_wdmaocm.line_max[2]+1)*
										32'(item.m_wdmaocm.line_max[3]+1) - 1;

        item.buffer_capacity == 64'(item.m_rdmaocm.buffer_capacity+
                                    item.m_wdmaocm.buffer_capacity);
		`ifndef BIG_CYCLES
			item.m_dau_core.icycles_m1 <2000;
			item.m_dau_core.ocycles_m1 <2000;
		`else
			//item.m_dau_core.icycles_m1 >10000;
			//item.m_dau_core.ocycles_m1 >10000;
		`endif

		/*the reason of below constraint :
			leave some buffer_space for next job in multiple job randcase.
			direct_constraint:the max frame_id is 3.
			'h2000 is for mcode buffer.
		*/
		item.buffer_capacity + ('h2000-item.frame_id*1024) < item.remaining_capacity;

        item.buffer_capacity + 'h2000 < `OCM_CAPACITY;
    }

	constraint c_dau_dma_start_cfg{
	    item.m_rdmaocm.m_start_cfg.dma_start == 1'b1;
    	item.m_wdmaocm.m_start_cfg.dma_start == 1'b1;
    	item.m_rdmaocm.m_start_cfg.sg_start  == 1'b0;
    	item.m_wdmaocm.m_start_cfg.sg_start  == 1'b0;
	}

	constraint c_solve_performance{
		solve item.m_rdmaocm.bytes_max before item.m_dau_core.icycles_m1;
		foreach (item.m_rdmaocm.line_max[indx]) {solve item.m_rdmaocm.line_max[indx] before item.m_dau_core.icycles_m1;}
		solve item.m_wdmaocm.bytes_max before item.m_dau_core.ocycles_m1;
		foreach (item.m_wdmaocm.line_max[indx]) {solve item.m_wdmaocm.line_max[indx] before item.m_dau_core.ocycles_m1;}
	}


endclass:npu_dau_cfg_permit_policy

`endif//__npu_dau_cfg_permit_policy__ 

`ifndef __dau_vsequence_DmaStrideNeg__
`define __dau_vsequence_DmaStrideNeg__

class npu_dau_DmaStrideNeg_policy extends npu_dau_cfg_policy_base;
	function new(string name = "npu_dau_DmaStrideNeg_policy");
        super.new(name);
    endfunction 

	constraint npu_dau_DmaStrideNeg_policy{
		item.m_dau_core.icycles_m1 < 100;
		item.m_dau_core.ocycles_m1 < 100;
	}
endclass

class dau_vsequence_DmaStrideNeg extends dau_vsequence_RandFunc_cfg;

	`uvm_object_utils(dau_vsequence_DmaStrideNeg)
	
	function new(string name = "dau_vsequence_DmaStrideNeg");
	    super.new(name);
	endfunction

	function void cfg_add_policy(npu_dau_cfg cfg,policy_info PolicyInfo,int frame_id=0);
		npu_dau_DmaStrideNeg_policy   m_npu_dau_DmaStrideNeg_policy;
		policy_queue#(policy_handler) p;

		super.cfg_add_policy(cfg,PolicyInfo,frame_id);

		m_npu_dau_DmaStrideNeg_policy = new("m_npu_dau_DmaStrideNeg_policy");
		p = new();
		p.put(m_npu_dau_DmaStrideNeg_policy);
		cfg.add_policy(p);
	endfunction

	task dau_buffer_gen(npu_dau_pool#(npu_dau_cfg) dau_cfg_pool,data_mam data_station,int frame_num);
		super.dau_buffer_gen(dau_cfg_pool,data_station,frame_num);

		stride_neg_gen(dau_cfg_pool,frame_num);
	endtask

	task stride_neg_gen(npu_dau_pool#(npu_dau_cfg) dau_cfg_pool,int frame_num);
		npu_dau_cfg         cfg;
    	npu_dmaocm_cfg      dma_cfg[int][int];
		bit[`OCM_AW-1:0]    dma_end_line_start_addr;                     
    	bit[`OCM_AW-1:0]    start_addr;               
    	bit[`OCM_AW-1:0]    offset_addr;

		for(int i=0;i<frame_num;i++)begin
			if(i%2==1) begin//for stride toggle
				cfg = dau_cfg_pool.peak(i);
				dma_cfg[i][0] = cfg.m_rdmaocm;
    	    	dma_cfg[i][1] = cfg.m_wdmaocm;
				for(int j = 0; j < 2; j++) begin
    	    		dma_end_line_start_addr = 64'(dma_cfg[i][j].start_addr_32B*32 + dma_cfg[i][j].offset_addr) + (dma_cfg[i][j].buffer_capacity) - (dma_cfg[i][j].feature_size);
					std::randomize(start_addr,offset_addr) with {64'(start_addr[`OCM_AW-1:5]*32+offset_addr) == 64'(dma_end_line_start_addr); start_addr[5-1:0]==0; };
					dma_cfg[i][j].start_addr_32B = start_addr[`OCM_AW-1:5];
    	    		dma_cfg[i][j].offset_addr    = offset_addr;
					foreach(dma_cfg[i][j].stride[k]) dma_cfg[i][j].stride[k] = signed'(0) - (signed'(dma_cfg[i][j].stride[k]));
				end
			end
		end
	endtask

endclass:dau_vsequence_DmaStrideNeg

`endif//__dau_vsequence_DmaStrideNeg__

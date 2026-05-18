`ifndef __dau_vsequence_Jump__
`define __dau_vsequence_Jump__
class npu_dau_Jump_policy extends npu_dau_cfg_policy_base;
	function new(string name = "npu_dau_Jump_policy");
        super.new(name);
    endfunction 

	constraint npu_dau_Jump_policy{
		item.m_dau_core.icycles_m1 == 1024 - 1;
		item.m_dau_core.ocycles_m1 == 1024 - 1;
		item.m_rdmaocm.line_max[0] == 1;
		item.m_rdmaocm.line_max[1] == 0;
		item.m_rdmaocm.bytes_max > 'h3ff0;
		item.m_wdmaocm.line_max[0] == 1;
		item.m_wdmaocm.line_max[1] == 0;
		item.m_wdmaocm.bytes_max > 'h3ff0;
	}
endclass

class dau_vsequence_Jump extends dau_vsequence_job_base;

	`uvm_object_utils(dau_vsequence_Jump)
	
	function new(string name = "dau_vsequence_Jump");
	    super.new(name);
	endfunction

	function void cfg_add_policy(npu_dau_cfg cfg,policy_info PolicyInfo,int frame_id=0);
		function_node_policy  m_function_node_policy;
		npu_dau_Jump_policy   m_npu_dau_Jump_policy;
		policy_queue#(policy_handler) p;

		super.cfg_add_policy(cfg,PolicyInfo,frame_id);
		m_function_node_policy = new("m_function_node_policy");
		m_function_node_policy.set_policy(0);// close all func 

		m_npu_dau_Jump_policy = new("m_npu_dau_Jump_policy");
		p = new();
		p.put(m_function_node_policy);
		p.put(m_npu_dau_Jump_policy);
		cfg.add_policy(p);
	endfunction

	virtual task dau_buffer_gen(npu_dau_pool#(npu_dau_cfg) dau_cfg_pool,data_mam data_station,int frame_num);
	    bit[`OCM_AW-1:0]    addr;                     // the start addr of rdma
	    bit[`OCM_AW-1:0]    start_addr;               // the start addr of rdma
	    bit[`OCM_AW-1:0]    offset_addr;              // the offset of rdma
		bit[32-1:0]      cycle_data;
	    npu_dau_cfg    cfg;
	    npu_dmaocm_cfg dma_cfg[int][int];
	    string         buffers_name[int][int];
	    int            buffers_align[string];
		int unsigned   rand_data;
	    data_mam_size_width_t buffers_size[string];
	
	    for(int i=0;i<frame_num;i++)begin
	        cfg = dau_cfg_pool.peak(i);
	        dma_cfg[i][0] = cfg.m_rdmaocm;
	        dma_cfg[i][1] = cfg.m_wdmaocm;
	        buffers_name[i][0] = $sformatf("FRAME%0d_dau_RDMA",i);
	        buffers_name[i][1] = $sformatf("FRAME%0d_dau_WDMA",i);
	    end
	
	    foreach(dma_cfg[i,j])begin
	        if(dma_cfg[i][j].buffer_capacity) begin
	            buffers_size[buffers_name[i][j]] = dma_cfg[i][j].buffer_capacity;   
				$display("%s,buffer_size=%h",buffers_name[i][j],buffers_size[buffers_name[i][j]]);
	            buffers_align[buffers_name[i][j]] = 32;
	        end
	    end
	
	    if(!data_station.all_buffer_allocate(buffers_size,buffers_align)) `uvm_fatal("dau_ram_buffers_allocate","buffer all mode allocate failed")
	
	    foreach(dma_cfg[i,j])begin
	        if(dma_cfg[i][j].buffer_capacity) begin
	            addr = data_station.get_buffer_start_addr_by_name(buffers_name[i][j]);
				`uvm_info("dau_buffer_gen",$sformatf("addr=%h,name=%s",addr,buffers_name[i][j]),UVM_MEDIUM)
	            std::randomize(start_addr,offset_addr) with {32'(start_addr[`OCM_AW-1:5]*32 + offset_addr) == addr;};
	            dma_cfg[i][j].start_addr_32B = start_addr[`OCM_AW-1:5];
	            dma_cfg[i][j].offset_addr= offset_addr;
				dma_cfg[i][j].jump_en = $urandom_range(0,1);
				if(dma_cfg[i][j].jump_en) begin
					/* 	reconfig dma stride[0],
						dma_addr can jump back to the complete buffer.
						cycle_data is just a rand data in {0,256}
					*/
	            	std::randomize(dma_cfg[i][j].stride[0],cycle_data) with {
						dma_cfg[i][j].stride[0] > 512*32;          //stride > cycle number/2
						dma_cfg[i][j].stride[0] < {(`DMA_STRIDE_W-1 - 1){1'b1}}; //stride > 0;
						dma_cfg[i][j].stride[0][4:0] == 0;
						cycle_data < 256;
					};
					dma_cfg[i][j].jump_thr_32B[0] = 32'((addr+dma_cfg[i][j].stride[0])/32) - dma_cfg[i][j].start_addr_32B;        
					dma_cfg[i][j].jump_thr_32B[1] = 32'((addr+dma_cfg[i][j].stride[0])/32) - dma_cfg[i][j].start_addr_32B + cycle_data;   				
					dma_cfg[i][j].jump_thr_32B[2] = 32'((addr+dma_cfg[i][j].stride[0])/32) - dma_cfg[i][j].start_addr_32B + 2*cycle_data;
					dma_cfg[i][j].jump_skip_32B[0]= 32'(512 - dma_cfg[i][j].stride[0]/32);
					dma_cfg[i][j].jump_skip_32B[1]= 32'(512 - dma_cfg[i][j].stride[0]/32);
					dma_cfg[i][j].jump_skip_32B[2]= 32'(512 - dma_cfg[i][j].stride[0]/32);
				end
	        end
	    end
	endtask
	
endclass:dau_vsequence_Jump

`endif//__dau_vsequence_Jump__

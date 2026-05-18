`ifndef __dau_vsequence_Nmc__
`define __dau_vsequence_Nmc__
class npu_dau_Nmc_policy extends npu_dau_cfg_policy_base;
	function new(string name = "npu_dau_crc_tmp_cycle_policy");
        super.new(name);
    endfunction 

	constraint c_npu_dau_crc{
		item.m_wdmaocm.nmc_en == 1;
	}
endclass

class dau_vsequence_Nmc extends dau_vsequence_job_base;

	`uvm_object_utils(dau_vsequence_Nmc)
	
	function new(string name = "dau_vsequence_Nmc");
	  super.new(name);
	endfunction

	function void cfg_add_policy(npu_dau_cfg cfg,policy_info PolicyInfo,int frame_id=0);
		npu_dau_Nmc_policy   m_npu_dau_Nmc_policy;
		policy_queue#(policy_handler) p;

		super.cfg_add_policy(cfg,PolicyInfo,frame_id);

		m_npu_dau_Nmc_policy = new("m_npu_dau_Nmc_policy");
		p = new();
		p.put(m_npu_dau_Nmc_policy);
		cfg.add_policy(p);
	endfunction

	task pre_start();
	    super.pre_start();
	
		uvm_config_db #(int unsigned)::set(null, "uvm_test_top.m_env.m_dau_nmc_checker", "frame_num", frame_num);
	endtask

	task dau_buffer_gen(npu_dau_pool#(npu_dau_cfg) dau_cfg_pool,data_mam data_station,int frame_num);
	    bit[`OCM_AW-1:0]      addr;                     // the start addr of rdma
	    bit[`OCM_AW-1:0]      start_addr;               // the start addr of rdma
	    bit[`OCM_AW-1:0]      offset_addr;              // the offset of rdma
	    npu_dau_cfg           cfg;
	    npu_dmaocm_cfg        dma_cfg[int][int];
	    string                buffers_name[int][int];
	    data_mam_size_width_t buffers_size[string];
	    int                   buffers_align[string];
	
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
				////////////////////////////////////////
				//nmc align to 16 or 32,  EU case set 32 enough
				////////////////////////////////////////
	            buffers_align[buffers_name[i][j]] = 32;
	        end
	    end
	
	    if(!data_station.all_buffer_allocate(buffers_size,buffers_align)) `uvm_fatal("dau_ram_buffers_allocate","buffer all mode allocate failed")
	
	    foreach(dma_cfg[i,j])begin
	        if(dma_cfg[i][j].buffer_capacity) begin
	            addr = data_station.get_buffer_start_addr_by_name(buffers_name[i][j]);
	            //std::randomize(start_addr,offset_addr) with {32'(start_addr+offset_addr) == addr;start_addr[5-1:0]==0;};
	            std::randomize(start_addr,offset_addr) with {32'(start_addr[`OCM_AW-1:5]*32+offset_addr) == addr;};
	            dma_cfg[i][j].start_addr_32B = start_addr[`OCM_AW-1:5];
	            dma_cfg[i][j].offset_addr= offset_addr;
	            //`uvm_info("dau_buffer_gen",$sformatf("dma[%0d][%0d].addr:%0h",i,j,addr),UVM_MEDIUM)
	            //`uvm_info("dau_buffer_gen",$sformatf("dma[%0d][%0d].start_addr:%0h",i,j,start_addr),UVM_MEDIUM)
	            //`uvm_info("dau_buffer_gen",$sformatf("dma[%0d][%0d].offset_addr:%0h",i,j,offset_addr),UVM_MEDIUM)
	            //`uvm_info("dau_buffer_gen",$sformatf("dma[%0d][%0d].start_addr_32B:%0h",i,j,dma_cfg[i][j].start_addr_32B),UVM_MEDIUM)
	            //`uvm_info("dau_buffer_gen",$sformatf("dma[%0d][%0d].offset_addr:%0h",i,j,dma_cfg[i][j].offset_addr),UVM_MEDIUM)
	        end
	    end
	endtask
endclass:dau_vsequence_Nmc

`endif//__dau_vsequence_Nmc__

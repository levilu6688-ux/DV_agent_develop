`ifndef __dau_vsequence_CrcMux__
`define __dau_vsequence_CrcMux__
class npu_dau_CrcMux_policy extends npu_dau_cfg_policy_base;
	function new(string name = "npu_dau_crc_tmp_cycle_policy");
        super.new(name);
    endfunction 

	constraint c_npu_dau_crc{
		//close all func en
		item.m_dau_core.m_common_cfg.trans_en   == 0;
		item.m_dau_core.m_common_cfg.padding_en == 0;
		item.m_dau_core.m_common_cfg.topk_en    == 0;
		item.m_dau_core.m_common_cfg.max_en     == 0;
		item.m_dau_core.m_pix_repeat_cfg.en     == 0;

		item.m_wdmaocm.buffer_capacity == item.m_rdmaocm.buffer_capacity;
		foreach(item.m_wdmaocm.line_max[i])
			item.m_wdmaocm.line_max[i] == item.m_rdmaocm.line_max[i];
	}
endclass

class dau_vsequence_CrcMux extends dau_vsequence_job_base;

	`uvm_object_utils(dau_vsequence_CrcMux)
	
	function new(string name = "dau_vsequence_CrcMux");
	  super.new(name);
	endfunction

	function void cfg_add_policy(npu_dau_cfg cfg,policy_info PolicyInfo,int frame_id=0);
		npu_dau_CrcMux_policy   m_npu_dau_CrcMux_policy;
		policy_queue#(policy_handler) p;

		super.cfg_add_policy(cfg,PolicyInfo,frame_id);

		m_npu_dau_CrcMux_policy = new("m_npu_dau_CrcMux_policy");
		p = new();
		p.put(m_npu_dau_CrcMux_policy);
		cfg.add_policy(p);
	endfunction

	virtual task excute();
		bit[`OCM_AW:0] used_capacity;
		bit[32-1:0]    golden_crc;
	    bit            npu_duty;

	    PolicyInfo.print_info();
	    /*
	    * 1. call set_policy function in the leaf policy;
	    * 2. randomize the m_npu_dau_cfg;
	    * 3. print the contents of the m_npu_dau_cfg to the file
	    * 4. clone the m_npu_dau_cfg to the dau_cfg_pool
	    */
	    for(int i=0;i<frame_num;i++)begin
			cfg_add_policy(m_npu_dau_cfg,PolicyInfo,i);
			m_npu_dau_cfg.frame_id = i;
			`uvm_info("excute",$sformatf("frame_id=%0d",m_npu_dau_cfg.frame_id),UVM_LOW)
	        policy_leaf_active(PolicyInfo,i);
			m_npu_dau_cfg.remaining_capacity = `OCM_CAPACITY - used_capacity;
	        npu_dau_cfg_init(m_npu_dau_cfg); 
			used_capacity += m_npu_dau_cfg.buffer_capacity;
			`uvm_info("excute",$sformatf("m_npu_dau_cfg.remaining_capacity=%h",m_npu_dau_cfg.remaining_capacity),UVM_LOW)
	        dau_cfg_pool.put(m_npu_dau_cfg); 
			m_npu_dau_cfg.policy_reset();
	    end
	
		clk_gate_config();

		npu_duty = $urandom_range(1);
		api.set_npu_duty(npu_duty);	
		uvm_config_db#(bit)::set(uvm_root::get(),"uvm_test_top.m_env.m_scoreboard",$sformatf("npu_duty"),npu_duty);

		//open rdma crc en & wdma crc en
    	word_write_frontdoor(DATA_CRC_EN_ADDR,5'b00101);

    	/*reconfig start addr,offset addr*/
    	dau_buffer_gen(dau_cfg_pool,ocm_data_station,frame_num);//align dma 32B
		src_data_backdoor_load(dau_cfg_pool,ocm_data_station,frame_num);
		//set gloden_crc
		for(int i=0;i<frame_num;i++)begin
		    m_npu_dau_cfg = dau_cfg_pool.peak(i);
			golden_crc = gen_crc_golden(m_npu_dau_cfg.m_rdmaocm);
			m_npu_dau_cfg.m_rdmaocm.golden_crc = golden_crc;
			m_npu_dau_cfg.m_wdmaocm.golden_crc = golden_crc;
		end

	    pool_print(dau_cfg_pool,frame_num);
	
		fork
		    begin
		        mcode_gen(dau_cfg_pool,ocm_data_station,frame_num);
		    
		        ocm_data_station.print_memory_map();
		    
		        api.wait_intr(1'b1);
		    
		        `uvm_fatal("excute","interrupt is unexpected !!!")
		    end
		join_none
		#0;
	
	    api.wait_eu_busy("SEQUENCE"); //waiting for the dau_eu_busy active
	
	    assert(frame_num>0);
	    for(int i=0;i<frame_num-1;i++)begin 
	        api.wait_wdma_busy("SEQUENCE"); 
	        api.wait_wdma_idle("SEQUENCE"); 
	    end 
	
	    fork
	        begin 
	            api.wait_wdma_busy("SEQUENCE"); 
	            api.wait_wdma_idle("SEQUENCE"); 
	        end
	        begin api.wait_eu_idle("SEQUENCE"); end
	    join

	endtask

	task dau_buffer_gen(npu_dau_pool#(npu_dau_cfg) dau_cfg_pool,data_mam data_station,int frame_num);
	    bit[`OCM_AW-1:0]      addr;                     // the start addr of rdma
	    bit[`OCM_AW-1:0]      start_addr;                     // the start addr of rdma
	    bit[`OCM_AW-1:0]      offset_addr;                    // the offset of rdma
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
				////////////////////////////////////////////////////
				////only diff with common case in this task.align to 32B for dma calc golden crc
				///////////////////////////////////////////////////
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
endclass:dau_vsequence_CrcMux

`endif//__dau_vsequence_CrcMux__

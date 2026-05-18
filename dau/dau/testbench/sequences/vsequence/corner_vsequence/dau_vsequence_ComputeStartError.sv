`ifndef __dau_vsequence_ComputeStartError__
`define __dau_vsequence_ComputeStartError__
class npu_dau_ComputeStartError_policy extends npu_dau_cfg_policy_base;
	function new(string name = "npu_dau_ComputeStartError_policy");
        super.new(name);
    endfunction 

	constraint c_npu_dau_ComputeStartError_policy{
		item.m_dau_core.icycles_m1 > 500 ;
		item.m_dau_core.icycles_m1 < 2000;
		item.m_dau_core.ocycles_m1 > 500 ;
		item.m_dau_core.ocycles_m1 < 2000;
	}
endclass
class dau_vsequence_ComputeStartError extends dau_vsequence_RandFunc_cfg;

	`uvm_object_utils(dau_vsequence_ComputeStartError)
	
	function new(string name = "dau_vsequence_ComputeStartError");
	    super.new(name);
	endfunction
	constraint c_frame_num{
		frame_num == 1;
	}

	function void cfg_add_policy(npu_dau_cfg cfg,policy_info PolicyInfo,int frame_id=0);
		npu_dau_ComputeStartError_policy m_npu_dau_ComputeStartError_policy;
		policy_queue#(policy_handler) p;

		super.cfg_add_policy(cfg,PolicyInfo,frame_id);

		m_npu_dau_ComputeStartError_policy = new("m_npu_dau_ComputeStartError_policy");
		p = new();
		p.put(m_npu_dau_ComputeStartError_policy);
		cfg.add_policy(p);
	endfunction

	task SubmissionQueueDoorBellRing(input bit[32-1:0] ch_en);

	    TDispConfigChReg(10'h148,3'b111);
	   `uvm_info("SubmissionQueueDoorBellRing","SubmissionQueueDoorBellRing done ...",UVM_MEDIUM)
	endtask
	virtual task excute();
		bit[`OCM_AW:0]    used_capacity;
		bit[31:0]         rdata     ;
	    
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
	
	    /*reconfig start addr,offset addr*/
	    dau_buffer_gen(dau_cfg_pool,ocm_data_station,frame_num);
		src_data_backdoor_load(dau_cfg_pool,ocm_data_station,frame_num);
	    pool_print(dau_cfg_pool,frame_num);
	
		fork
		    begin
		        mcode_gen(dau_cfg_pool,ocm_data_station,frame_num);
		    
		        ocm_data_station.print_memory_map();
		    end
		join

		fork 
			begin
	    		api.wait_eu_busy("SEQUENCE"); //waiting for the dau_eu_busy active
				api.wait_eu_idle("SEQUENCE");
			end
			begin
	        	api.wait_wdma_busy("SEQUENCE"); 
	        	api.wait_wdma_idle("SEQUENCE"); 
			end
			begin 
				api.delay_clk(500);
				word_write_frontdoor(DEBUG_EN_CFG0_ADDR,32'b10);
				word_write_frontdoor(3<<10             ,32'b1);

				api.wait_intr(1'b1);
	    		word_read_frontdoor(INT_VEC_ADDR,rdata);
	    		if(rdata != compute_start_error)`uvm_fatal("body","intr vector status error")
	
	    		fork
	    		    word_write_frontdoor(INT_CLEAN_ADDR,32'd1);
	    		join_none
	    		#0;
	
	    		api.wait_intr(1'b0);
	    		while(rdata!=32'hffff)begin
	    		    word_read_frontdoor(INT_VEC_ADDR,rdata);
	    		end
			end
		join
	endtask

	function void McodeBufferInit(
                                                   input chandle mc, 
                                                   input data_mam data_station,
                                                   input string buffer_name
                                                  );
    	bit[64-1:0] addr;
    	bit[64-1:0] size;
    	bit[64-1:0] data_array[];
	    bit[64-1:0] data_array_add_compute_retrigger[];
    	bit[32-1:0] byteen;
    	bit[256-1:0]data;
		int         cnt;

    	size = data_station.get_buffer_size_by_name(buffer_name); 
    	`uvm_info("McodeBufferInit",$sformatf("buffer_name=%s,buffer_size=%0h",buffer_name,size),UVM_MEDIUM)
    	addr = data_station.get_buffer_start_addr_by_name(buffer_name);
    	data_array = new[size/8];
    	dau_memory_copy(mc,data_array);
    	foreach(data_array[i])`uvm_info("McodeBufferInit",$sformatf("data_array[%0d]:%0h",i,data_array[i]),UVM_MEDIUM)

		if(buffer_name == "MCODE_COMPUTE") begin
			//////////////////////////
			//add compute retrigger
			//////////////////////////
			data_array_add_compute_retrigger = new[(size/8)+1];
			for(int i=0;i<data_array.size();i++) begin
				if(data_array[i][23:16] == 8'h0) begin//add retrigger
					data_array_add_compute_retrigger[cnt] = data_array[i];
					cnt++;
					data_array_add_compute_retrigger[cnt] = data_array[i];
				end
				else begin
					data_array_add_compute_retrigger[cnt] = data_array[i];
				end
				cnt++;
			end
    		foreach(data_array_add_compute_retrigger[i])`uvm_info("McodeBufferInit",$sformatf("data_array_add_compute_retrigger[%0d]:%0h",i,data_array_add_compute_retrigger[i]),UVM_MEDIUM)

	    	foreach(data_array_add_compute_retrigger[i])begin
	    	    byteen                        = 32'hff<<(8*(addr[64-1:3]%4));
	    	    data[64*(addr[64-1:3]%4)+:64] = data_array_add_compute_retrigger[i];
	    	    data_station.mem.write({addr[64-1:5],5'd0},data,byteen);
	    	    addr                          = addr + 8;
	    	end
		end
		else begin
    		foreach(data_array[i])begin
    		    byteen                        = 32'hff<<(8*(addr[64-1:3]%4));
    		    data[64*(addr[64-1:3]%4)+:64] = data_array[i];
    		    data_station.mem.write({addr[64-1:5],5'd0},data,byteen);
    		    addr                          = addr + 8;
    		end
		end

	endfunction

endclass:dau_vsequence_ComputeStartError

`endif//__dau_vsequence_ComputeStartError__

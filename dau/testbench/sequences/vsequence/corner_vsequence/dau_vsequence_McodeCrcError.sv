`ifndef __dau_vsequence_McodeCrcError__
`define __dau_vsequence_McodeCrcError__
class npu_dau_McodeCrcError_policy extends npu_dau_cfg_policy_base;
	function new(string name = "npu_dau_McodeCrcError_policy");
        super.new(name);
    endfunction 

	constraint c_npu_dau_McodeCrcError_policy{
		item.m_dau_core.icycles_m1 < 100;
		item.m_dau_core.ocycles_m1 < 100;
	}
endclass

class dau_vsequence_McodeCrcError extends dau_vsequence_RandFunc_cfg;

	`uvm_object_utils(dau_vsequence_McodeCrcError)
	
	function new(string name = "dau_vsequence_McodeCrcError");
	  super.new(name);
	endfunction
	
	constraint c_frame_num{
		frame_num == 1;
	}

	function void cfg_add_policy(npu_dau_cfg cfg,policy_info PolicyInfo,int frame_id=0);
		npu_dau_McodeCrcError_policy   m_npu_dau_McodeCrcError_policy;
		policy_queue#(policy_handler) p;

		super.cfg_add_policy(cfg,PolicyInfo,frame_id);

		m_npu_dau_McodeCrcError_policy = new("m_npu_dau_McodeCrcError_policy");
		p = new();
		p.put(m_npu_dau_McodeCrcError_policy);
		cfg.add_policy(p);
	endfunction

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
	
		//enable ch0 crc_en
		word_write_frontdoor(CMD_CRC_EN_ADDR,32'b1);
		//ch0 fake crc data
		TDispConfigChReg(10'h108,$urandom_range(32'hffff_ffff));

	    /*reconfig start addr,offset addr*/
	    dau_buffer_gen(dau_cfg_pool,ocm_data_station,frame_num);
		src_data_backdoor_load(dau_cfg_pool,ocm_data_station,frame_num);
	    pool_print(dau_cfg_pool,frame_num);
		
		fork	
			fork
			    begin
			        mcode_gen(dau_cfg_pool,ocm_data_station,frame_num);
			    
			        ocm_data_station.print_memory_map();
			    end
				begin
					api.wait_intr(1'b1);
	    			word_read_frontdoor(INT_VEC_ADDR,rdata);
	    			if(rdata != mcode_crc_error)`uvm_fatal("body","intr vector status error")
	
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

			fork 
				begin
					api.wait_eu_busy("SEQUENCE"); //waiting for the dau_eu_busy active
					api.wait_eu_idle("SEQUENCE");
					`uvm_fatal("excute","eu ctrl idle must be passive to hang the next job!!!")
				end
				begin
	    	    	api.wait_wdma_busy("SEQUENCE"); 
	    	    	api.wait_wdma_idle("SEQUENCE"); 
				end
			join_any
		join
	endtask

endclass:dau_vsequence_McodeCrcError

`endif//__dau_vsequence_McodeCrcError__

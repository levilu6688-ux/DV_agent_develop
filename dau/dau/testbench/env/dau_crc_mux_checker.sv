`ifndef __dau_crc_mux_checker__   
`define __dau_crc_mux_checker__   

class dau_crc_mux_checker  extends dau_scoreboard;
    `uvm_component_utils(dau_crc_mux_checker)

    function new(string name,uvm_component parent = null);
       super.new(name,parent);
    endfunction

    extern virtual task run_phase(uvm_phase phase);
endclass:dau_crc_mux_checker 

task dau_crc_mux_checker::run_phase(uvm_phase phase);
    npu_dau_cfg cfg;
    bit[32-1:0]crc;
	bit[2:0]    ch_id;
	int         frame_crc_cnt[2];
	bit             npu_duty;
	bit[1+3+32-1:0] crc_dump_tdata;
	bit[1+3+32-1:0] ref_crc_dump_tdata[][];//duty, ch_id[2:0], crc_data[31:0]
	bit[1+3+32-1:0] rtl_crc_dump_tdata[][];//duty, ch_id[2:0], crc_data[31:0]

	forever begin
    	`uvm_info("SCOREBOARD",$sformatf("FRAME%0d waiting for the eu busy event ...",frame_cnt),UVM_MEDIUM)
    	npu_dau_eu_busy_ev.wait_trigger;
		if(!uvm_config_db #(int unsigned)::get(this,"" , "frame_num", frame_num))
			`uvm_fatal("SCOREBOARD","can't get frame_num")
		
    	memory_ocm = dau_cmodel_memory_ocm_allocate(`OCM_CAPACITY);
    	npu_ocm_init(ocm_data_station,frame_cnt);

		//////////////////////////////////////////
		//get ref_crc_dump_tdata
		/////////////////////////////////////////
		uvm_config_db#(bit)::get(this,"",$sformatf("npu_duty"),npu_duty);
		ref_crc_dump_tdata = new[dau_cfg_pool.get_size()];
		for(int i=0;i<dau_cfg_pool.get_size();i++) begin
			cfg = dau_cfg_pool.peak(i);
			ref_crc_dump_tdata[i] = new[2];//1rdma+1wdma
			ref_crc_dump_tdata[i][0][31:0] = cfg.m_rdmaocm.golden_crc;
			ref_crc_dump_tdata[i][1][31:0] = cfg.m_wdmaocm.golden_crc;
		end
		foreach(ref_crc_dump_tdata[i,j]) begin
			ref_crc_dump_tdata[i][j][35] = npu_duty;
			ref_crc_dump_tdata[i][j][34:32] = j;
		end
		/////////////////////////
		//get rtl_crc_dump_tdata 
		/////////////////////////
		rtl_crc_dump_tdata = new[dau_cfg_pool.get_size()];
		foreach(rtl_crc_dump_tdata[i]) rtl_crc_dump_tdata[i] = new[2];

		fork
			begin
				for(int i=0;i<dau_cfg_pool.get_size()*2;i++) begin
					api.get_crc_dump_tdata(crc_dump_tdata);
					ch_id = crc_dump_tdata[34:32];
					rtl_crc_dump_tdata[frame_crc_cnt[ch_id]][ch_id] = crc_dump_tdata;
					frame_crc_cnt[ch_id]++;
					`uvm_info("SCOREBOARD",$sformatf("ch_id%0d crc_dump_tdata=%h",ch_id,crc_dump_tdata),UVM_MEDIUM)
				end
			end
		join_none
		#0;

    	repeat(dau_cfg_pool.get_size()) begin
    	    `uvm_info("SCOREBOARD",$sformatf("FRAME%0d waiting for the wdma busy event ...",frame_cnt),UVM_MEDIUM)
    	    npu_dau_wdma_busy_ev.wait_trigger;

    	    cfg = dau_cfg_pool.peak(frame_cnt);

    	    m_dau_cfg_coverage_collector.sample(cfg);

    	    dau_cmodel_wrapper(cfg.gen_c_npu_dau_cfg(),memory_ocm);
    	    
    	    `uvm_info("SCOREBOARD",$sformatf("FRAME%0d waiting for the wdma idle event ...",frame_cnt),UVM_MEDIUM)
    	    npu_dau_wdma_idle_ev.wait_trigger;//compute axi idle event
    	    
    	    /*result comapre*/
    	    npu_ocm_compare(ocm_data_station,frame_cnt);
    	  
    	    if(m_cfg.scoreboard_StayBehind) begin 
    	        npu_dau_eu_busy_ev.wait_trigger;
    	        npu_ocm_init(ocm_data_station,frame_cnt);
    	    end
    	    else frame_cnt++;
			if(frame_cnt_reset &&(frame_num == frame_cnt)) begin
				if(frame_cnt_reset) begin 
					frame_cnt       = 0;
					frame_cnt_reset = 0;
				end
			end
    	end 
    	dau_cmodel_memory_ocm_DeAllocate(memory_ocm);
	end
endtask: run_phase

`endif//__dau_crc_mux_checker__   

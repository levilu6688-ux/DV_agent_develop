`ifndef __dau_scoreboard__   
`define __dau_scoreboard__   

class dau_scoreboard  extends uvm_component;
    `uvm_component_utils(dau_scoreboard)

    npu_dau_pool#(npu_dau_cfg) dau_cfg_pool         ;
    data_mam                   ocm_data_station;
    uvm_event                  npu_dau_eu_idle_ev;
    uvm_event                  npu_dau_eu_busy_ev;
    uvm_event                  npu_dau_wdma_idle_ev;
    uvm_event                  npu_dau_wdma_busy_ev;
    chandle                    memory_ocm;
    dau_cfg_coverage_collector m_dau_cfg_coverage_collector;
    dau_env_cfg                m_cfg ;
    int                        frame_num;
	bit                        frame_cnt_reset;
	harness_api_handler        api;

    protected static int frame_cnt;

    function new(string name,uvm_component parent = null);
       super.new(name,parent);
    endfunction

    extern virtual function void build_phase(uvm_phase phase);
    extern virtual function void npu_ocm_init(data_mam data_station,int cnt);
    extern virtual function void npu_ocm_compare(data_mam data_station,int cnt);
    extern virtual task run_phase(uvm_phase phase);
    extern virtual function void check_phase(uvm_phase phase);
endclass:dau_scoreboard 

function void dau_scoreboard::build_phase(uvm_phase phase);
    super.build_phase(phase);
    npu_dau_eu_idle_ev      = uvm_event_pool::get_global("npu_dau_eu_idle_ev");
    npu_dau_eu_busy_ev      = uvm_event_pool::get_global("npu_dau_eu_busy_ev");
    npu_dau_wdma_idle_ev    = uvm_event_pool::get_global("npu_dau_wdma_idle_ev");
    npu_dau_wdma_busy_ev    = uvm_event_pool::get_global("npu_dau_wdma_busy_ev");
    frame_cnt = 0;
endfunction: build_phase

function void dau_scoreboard::npu_ocm_compare(data_mam data_station,int cnt);
    bit[8-1:0]  w_ocm[];
    bit[256-1:0] data;

    `uvm_info("SCOREBOARD",$sformatf("FRAME%0d ocm contents compare started !!!",cnt),UVM_MEDIUM)
     w_ocm = new[`OCM_CAPACITY];

    dau_cmodel_memory_ocm_snapshot(memory_ocm,w_ocm);
    for(int index = 0;index<`OCM_CAPACITY;index = index + 32)begin
        data = data_station.mem.read(index);
        for(int j=0;j<32;j++)begin
            if(w_ocm[index+j] != data[j*8+:8])begin
                `uvm_error("NPU_OCM_COMPARE",$sformatf("FRAME%0d: ADDR :%08x,CMODEL VALUE :%02x,RTL VALUE: %02x",cnt,index+j,w_ocm[index+j],data[j*8+:8]))
            end
			//else
			//	 `uvm_info("NPU_OCM_COMPARE",$sformatf("FRAME%0d: ADDR :%08x,CMODEL VALUE :%02x,RTL VALUE: %02x",cnt,index+j,w_ocm[index+j],data[j*8+:8]),UVM_HIGH)
        end
    end
     w_ocm.delete;
    `uvm_info("SCOREBOARD",$sformatf("FRAME%0d ocm contents compare done !!!",cnt),UVM_MEDIUM)
endfunction

function void dau_scoreboard::npu_ocm_init(data_mam data_station,int cnt);
    bit[8-1:0]  w_ocm[];
    bit[256-1:0] data;

    `uvm_info("SCOREBOARD",$sformatf("FRAME%0d CMODEL OCM contents init started !!!",cnt),UVM_MEDIUM)
    w_ocm = new[`OCM_CAPACITY];

    for(int index = 0;index<`OCM_CAPACITY;index = index + 32)begin
        data = data_station.mem.read(index);
        for(int j=0;j<32;j++)begin
            w_ocm[index+j] = data[j*8+:8];
        end
    end 
    dau_cmodel_memory_ocm_init(memory_ocm,w_ocm);
    w_ocm.delete;
    `uvm_info("SCOREBOARD",$sformatf("FRAME%0d CMODEL OCM contents init done !!!",cnt),UVM_MEDIUM)
endfunction

task dau_scoreboard::run_phase(uvm_phase phase);
    npu_dau_cfg cfg;
    bit[32-1:0]crc;

	forever begin
    	`uvm_info("SCOREBOARD",$sformatf("FRAME%0d waiting for the eu busy event ...",frame_cnt),UVM_MEDIUM)
    	npu_dau_eu_busy_ev.wait_trigger;
		if(!uvm_config_db #(int unsigned)::get(this,"" , "frame_num", frame_num))
			`uvm_fatal("SCOREBOARD","can't get frame_num")
		
    	memory_ocm = dau_cmodel_memory_ocm_allocate(`OCM_CAPACITY);
    	npu_ocm_init(ocm_data_station,frame_cnt);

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

function void dau_scoreboard::check_phase(uvm_phase phase);
    if(dau_cfg_pool.get_size()!=frame_cnt)begin
        `uvm_error("SCOREBOARD","Not all config consumed,Compare not completed !!!")
    end
endfunction:check_phase 

`endif//__dau_scoreboard__   

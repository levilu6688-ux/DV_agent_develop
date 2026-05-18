`ifndef __dau_nmc_checker__   
`define __dau_nmc_checker__   

class dau_nmc_checker  extends dau_scoreboard;
    `uvm_component_utils(dau_nmc_checker)

	/////////////////////////////////////
	//add wdma tran tlm
	//////////////////////////////////////
    uvm_tlm_analysis_fifo#(svt_axi_transaction) wdma_item_fifo;
    svt_axi_transaction wdma_trans;


    function new(string name,uvm_component parent = null);
       super.new(name,parent);
    endfunction

    extern virtual function void build_phase(uvm_phase phase);
    extern virtual task run_phase(uvm_phase phase);
endclass:dau_nmc_checker 

function void dau_nmc_checker::build_phase(uvm_phase phase);
    super.build_phase(phase);
	wdma_item_fifo = new("wdma_item_fifo",this);
endfunction: build_phase

task dau_nmc_checker::run_phase(uvm_phase phase);
    npu_dau_cfg cfg;
    bit[32-1:0] crc;
	bit[3-1:0]  nmc_ns_type;

	forever begin
    	`uvm_info("SCOREBOARD",$sformatf("FRAME%0d waiting for the eu busy event ...",frame_cnt),UVM_MEDIUM)
    	npu_dau_eu_busy_ev.wait_trigger;
		if(!uvm_config_db #(int unsigned)::get(this,"" , "frame_num", frame_num))
			`uvm_fatal("SCOREBOARD",$sformatf("%s can't get frame_num",get_full_name()))
		
    	memory_ocm = dau_cmodel_memory_ocm_allocate(`OCM_CAPACITY);
    	npu_ocm_init(ocm_data_station,frame_cnt);
		fork
			begin
    			repeat(dau_cfg_pool.get_size()) begin
    			    `uvm_info("SCOREBOARD",$sformatf("FRAME%0d waiting for the wdma busy event ...",frame_cnt),UVM_MEDIUM)
    			    npu_dau_wdma_busy_ev.wait_trigger;

    			    cfg = dau_cfg_pool.peak(frame_cnt);

					nmc_ns_type = cfg.m_wdmaocm.nmc_ns_type;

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
			begin
				forever begin
					wdma_item_fifo.get(wdma_trans);
					if(wdma_trans.addr_user!=nmc_ns_type)
						`uvm_fatal("DAU_NMC_CHECKER",$sformatf("awuser dismatch:rtl:%0h,expected:%h",wdma_trans.addr_user,nmc_ns_type))
				end
			end
		join_any
	end
endtask: run_phase

`endif//__dau_nmc_checker__   

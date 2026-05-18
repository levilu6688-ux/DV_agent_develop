`ifndef __dau_vsequence_base__
`define __dau_vsequence_base__

class dau_vsequence_base extends uvm_sequence #(uvm_sequence_item);
	typedef enum {BF16=0,FP16=1,FP32=2,OTHER=3} data_mode_e;
	typedef enum {POS_SUBNORM,NEG_SUBNORM,POS_ZERO,NEG_ZERO,POS_NAN,NEG_NAN,
				  POS_INF,NEG_INF,CONST0,CONST1,RAND} float_data_value_e;
	npu_dau_cfg                  m_npu_dau_cfg;
	dau_env_cfg                  m_cfg;
	harness_api_handler          api;
	data_mam                     ocm_data_station;
	protected int                config_t_fd;
	npu_dau_pool#(npu_dau_cfg)   dau_cfg_pool;
	dau_cfg_coverage_collector   m_dau_cfg_coverage_collector;
	uvm_cmdline_processor        clp;
	string                       policy_location;
	
	`uvm_object_utils(dau_vsequence_base)
	`uvm_declare_p_sequencer(dau_virtual_sequencer)
	
	function new(string name = "dau_vsequence_base");
	    super.new(name);
	    this.set_automatic_phase_objection(1);
	endfunction
	
	task pre_start();
	    api   = p_sequencer.api;
	    m_cfg = p_sequencer.m_cfg;
	    clp   = uvm_cmdline_processor::get_inst();
	    m_npu_dau_cfg = npu_dau_cfg::type_id::create("m_npu_dau_cfg");
	
	    ocm_data_station = p_sequencer.ocm_data_station;
	    dau_cfg_pool     = p_sequencer.dau_cfg_pool;
	    m_dau_cfg_coverage_collector = p_sequencer.m_dau_cfg_coverage_collector;
	
	    config_t_fd = $fopen("./result/config_t.txt" ,"w");

		m_npu_dau_cfg.set_report_severity_action( UVM_INFO,    UVM_LOG );
	    m_npu_dau_cfg.set_report_severity_action( UVM_WARNING, UVM_LOG );
	    m_npu_dau_cfg.set_report_severity_action( UVM_ERROR,   UVM_LOG );
	    m_npu_dau_cfg.set_report_severity_action( UVM_FATAL,   UVM_LOG );
	    m_npu_dau_cfg.set_report_default_file(config_t_fd); 
	    MapPidToSeqHandler::set(this);
	endtask
	
	task body();

	endtask: body
	
	task post_start();
	    $fclose(config_t_fd);
	    ocm_data_station.reset();
	endtask
	
	//bus seq
	extern virtual task word_write_frontdoor(input bit[31:0] waddr, input bit[31:0]wdata);  
	extern virtual task word_read_frontdoor(input bit[31:0] raddr, output bit[31:0] rdata);
	extern virtual task TDispConfigChReg(bit[11:0] addr, bit[31:0] data);
	
	//firmware seq
	extern virtual function void npu_dau_cfg_init(npu_dau_cfg cfg);
	extern virtual function OcmBufferAllocate(data_mam data_station, string buffer_name, data_mam_size_width_t size,int align_byte_num=32);
	extern virtual function bit McodeBufferAllocate( input chandle mc,input data_mam data_station, input string buffer_name);
	extern virtual function void McodeBufferInit( input chandle mc,input data_mam data_station, input string buffer_name);
	extern virtual task pool_print(npu_dau_pool#(npu_dau_cfg) dau_cfg_pool,int frame_num=0);
	extern virtual task SubmissionQueueDoorBellConfig(int mcode_index,data_mam data_station,string buffer_name);
	extern virtual task SubmissionQueueDoorBellRing(input bit[32-1:0] ch_en);
	extern virtual task dau_buffer_gen(npu_dau_pool#(npu_dau_cfg) dau_cfg_pool,data_mam data_station,int frame_num);
	extern virtual task clk_gate_config();
	extern virtual task mcode_gen(npu_dau_pool#(npu_dau_cfg) dau_cfg_pool,data_mam data_station,int frame_num=0);
	extern virtual function bit[32-1:0] gen_crc_golden(npu_dmaocm_cfg dma_cfg);
	extern virtual function void src_data_backdoor_load(npu_dau_pool#(npu_dau_cfg) dau_cfg_pool,
																data_mam data_station,int frame_num,float_data_value_e float_data_value=RAND);
	extern virtual function bit[32-1:0] float_data_gen(data_mode_e src_data_mode, float_data_value_e float_data_value);
endclass: dau_vsequence_base

`include "dau_vsequence_bus.sv"
`include "dau_vsequence_utility.sv"
`include "dau_vsequence_firmware.sv"

`endif//__dau_vsequence_base__

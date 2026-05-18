`ifndef __dau_vsequence_reg_scan__
`define __dau_vsequence_reg_scan__

class dau_vsequence_reg_scan extends dau_vsequence_cascade_sweep;

`uvm_object_utils(dau_vsequence_reg_scan)

function new(string name = "dau_vsequence_reg_scan");
  super.new(name);
endfunction

task SubmissionQueueDoorBellRing(input bit[32-1:0] ch_en);
   `uvm_info("SubmissionQueueDoorBellRing","SubmissionQueueDoorBellRing started ...",UVM_MEDIUM)
    TDispConfigChReg(12'h8b4,ch_en);
   `uvm_info("SubmissionQueueDoorBellRing","SubmissionQueueDoorBellRing done ...",UVM_MEDIUM)
endtask

function void policy_setup(npu_dau_cfg cfg,policy_info PolicyInfo);
	super.policy_setup(cfg,PolicyInfo);	
	frame_num = 1;
endfunction

task excute();
    bit[32-1:0] rdata;
    bit[32-1:0] wdata;
	bit[25-1:0] used_capacity;
    ocm_data_station.mem.load_mem("./database/ocm_contents.txt",0,256,0);

    PolicyInfo.print_info();
    /*
    * 1. call set_policy function in the leaf policy;
    * 2. randomize the m_npu_dau_cfg;
    * 3. print the contents of the m_npu_dau_cfg to the file
    * 4. clone the m_npu_dau_cfg to the dau_cfg_pool
    */
    for(int i=0;i<frame_num;i++)begin
        policy_leaf_active(PolicyInfo,i);
		m_npu_dau_cfg.remaining_capacity = `OCM_CAPACITY - used_capacity;
        npu_dau_cfg_init(m_npu_dau_cfg); 
		used_capacity += m_npu_dau_cfg.buffer_capacity;
        dau_cfg_pool.put(m_npu_dau_cfg); 
    end

    pool_print(dau_cfg_pool,frame_num);

    /*reconfig start addr,offset addr*/
    dau_buffer_gen(dau_cfg_pool,ocm_data_station,frame_num);

    clk_gate_config();

	mcode_gen(dau_cfg_pool,ocm_data_station,frame_num);
	ocm_data_station.print_memory_map();
	#2us;
	
	wdata = $urandom_range(0,5'h1f);
	TDispConfigChReg(12'hb0,wdata);
	check_core_reg(1<<10|12'hb0,wdata);

	//mcode_cfg_bypass enable
	word_write_frontdoor(DEBUG_EN_CFG0_ADDR,1'b1<<1);

	check_core_reg(ALL_ENABLES_ADDR,m_npu_dau_cfg.m_dau_core.m_common_cfg.topk_en<<2|
									m_npu_dau_cfg.m_dau_core.m_common_cfg.padding_en<<1|
									m_npu_dau_cfg.m_dau_core.m_common_cfg.trans_en);
	check_core_reg(TOPK_TOPK_CTRL_CONF_ADDR,m_npu_dau_cfg.m_dau_core.m_topk_cfg.eq_dat_insert_sel<<10|
									m_npu_dau_cfg.m_dau_core.m_topk_cfg.out_mode<<8|
									m_npu_dau_cfg.m_dau_core.m_topk_cfg.sort_type<<7|
									m_npu_dau_cfg.m_dau_core.m_topk_cfg.maxmin_num_m1);
	check_core_reg(TOPK_TOTAL_NUM_ADDR,m_npu_dau_cfg.m_dau_core.m_topk_cfg.total_num_m1);
	check_core_reg(PADDING_PADDING_LINE_CONF0_ADDR,m_npu_dau_cfg.m_dau_core.m_padding_cfg.top_line<<15|
									m_npu_dau_cfg.m_dau_core.m_padding_cfg.bottom_line);
	check_core_reg(PADDING_PADDING_LINE_CONF1_ADDR,m_npu_dau_cfg.m_dau_core.m_padding_cfg.mid_line);
	check_core_reg(PADDING_PADDING_LEN_CONF0_ADDR,m_npu_dau_cfg.m_dau_core.m_padding_cfg.left_len);
	check_core_reg(PADDING_PADDING_LEN_CONF1_ADDR,m_npu_dau_cfg.m_dau_core.m_padding_cfg.data_len);
	check_core_reg(PADDING_PADDING_LEN_CONF2_ADDR,m_npu_dau_cfg.m_dau_core.m_padding_cfg.right_len);
	check_core_reg(PADDING_PADDING_CONST_ADDR,m_npu_dau_cfg.m_dau_core.m_padding_cfg.padding_const);
	check_core_reg(SUB_TRANS_0_CONF0_ADDR,m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[0].select_function<<8 |
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[0].en<<7|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[0].input_data_width<<4|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[0].bayer_cycle_max);
	check_core_reg(SUB_TRANS_1_CONF0_ADDR,m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[1].select_function<<8|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[1].en<<7|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[1].input_data_width<<4|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[1].bayer_cycle_max);
	check_core_reg(SUB_TRANS_2_CONF0_ADDR,m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[2].select_function<<8|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[2].en<<7|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[2].input_data_width<<4|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[2].bayer_cycle_max);
	check_core_reg(SUB_TRANS_3_CONF0_ADDR,m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[3].select_function<<8|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[3].en<<7|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[3].input_data_width<<4|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[3].bayer_cycle_max);
	check_core_reg(SUB_TRANS_4_CONF0_ADDR,m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[4].select_function<<8|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[4].en<<7|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[4].input_data_width<<4|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_subtrans[4].bayer_cycle_max);
	check_core_reg(TRANS_CROP_CROP_EN_ADDR,m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_crop.crop_line_en<<<1|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_crop.crop_cycle_en);
	check_core_reg(TRANS_CROP_CROP_INPUT_SHAPE_ADDR,m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_crop.crop_input_line_max<<16|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_crop.crop_input_cycle_max);
	check_core_reg(TRANS_CROP_CROP_SHAPE_ADDR,m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_crop.crop_line_max<<16|
									m_npu_dau_cfg.m_dau_core.m_trans_cfg.m_crop.crop_cycle_max);
	check_core_reg(CORE_ICYCLES_ADDR,m_npu_dau_cfg.m_dau_core.m_common_cfg.core_icycles_m1);
	check_core_reg(CORE_OCYCLES_ADDR,m_npu_dau_cfg.m_dau_core.m_common_cfg.core_ocycles_m1);

	//api.wait_intr(1'b1);
	//`uvm_fatal("excute","interrupt is unexpected !!!")
endtask

task check_core_reg(bit[15:0] addr,bit[31:0] exp_data);
	bit[31:0] rdata;
	word_read_frontdoor(addr,rdata);
	if(rdata!=exp_data)
		`uvm_error("check_core_reg",$sformatf("check reg err,addr=%16h,apb_rdata=%h,exp_data=%h",addr,rdata,exp_data))
	else
		`uvm_info("check_core_reg",$sformatf("check reg pass,addr=%16h,apb_rdata=%h,exp_data=%h",addr,rdata,exp_data),UVM_MEDIUM)
endtask

endclass:dau_vsequence_reg_scan

`endif//__dau_vsequence_reg_scan__

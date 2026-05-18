`ifndef __dau_vsequence_firmware__
`define __dau_vsequence_firmware__

function void dau_vsequence_base::npu_dau_cfg_init(npu_dau_cfg cfg);
    string npu_dau_cfg_file;
    npu_dau_cfg_file = "dau_config.cfg";
    if(cfg.load_prop_vals(npu_dau_cfg_file))begin
        `uvm_info("npu_dau_cfg_init", "load dau config file succesfully ...",UVM_MEDIUM)
    end
    else begin
        `uvm_info("npu_dau_cfg_init","npu_dau_cfg randomization started ...",UVM_MEDIUM)
        if(!cfg.randomize()) `uvm_fatal("npu_dau_cfg_init","npu_dau_cfg randomize failed") 
        else `uvm_info("npu_dau_cfg_init","npu_dau_cfg randomization done ...",UVM_MEDIUM)

        cfg.reconfig();
    end
endfunction

function dau_vsequence_base::OcmBufferAllocate(data_mam data_station, string buffer_name, data_mam_size_width_t size,int align_byte_num=32);
/**/
    if(!data_station.buffer_allocate(buffer_name,size,align_byte_num,RANDOM_FIT)) 
        `uvm_fatal("buffer_allocate",$sformatf("buffer %0s allocate failed",buffer_name))
endfunction

function bit dau_vsequence_base::McodeBufferAllocate(
                                                             input chandle mc, 
                                                             input data_mam data_station,
                                                             input string buffer_name
                                                            );
   int size;

   get_mcode_size(mc,size);
   `uvm_info("McodeBufferAllocate",$sformatf("buffer %0s size is %0d",buffer_name,size),UVM_MEDIUM)
   if(size) OcmBufferAllocate(data_station,buffer_name,size*8,32);
   else return 0;
   return 1;
endfunction

function void dau_vsequence_base::McodeBufferInit(
                                                   input chandle mc, 
                                                   input data_mam data_station,
                                                   input string buffer_name
                                                  );
   bit[64-1:0] addr;
   bit[64-1:0] size;
   bit[64-1:0] data_array[];
   bit[32-1:0] byteen;
   bit[256-1:0]data;

   size = data_station.get_buffer_size_by_name(buffer_name); 
   `uvm_info("McodeBufferInit",$sformatf("buffer_name=%s,buffer_size=%0h",buffer_name,size),UVM_MEDIUM)
   addr = data_station.get_buffer_start_addr_by_name(buffer_name);
   data_array = new[size/8];
   dau_memory_copy(mc,data_array);
   foreach(data_array[i])`uvm_info("McodeBufferInit",$sformatf("data_array[%0d]:%0h",i,data_array[i]),UVM_MEDIUM)

   foreach(data_array[i])begin
     byteen                        = 32'hff<<(8*(addr[64-1:3]%4));
     data[64*(addr[64-1:3]%4)+:64] = data_array[i];
     data_station.mem.write({addr[64-1:5],5'd0},data,byteen);
     addr                          = addr + 8;
   end
endfunction

task dau_vsequence_base::SubmissionQueueDoorBellRing(input bit[32-1:0] ch_en);
`ifndef CYCLE_CHECK
    bit[3-1:0] ch_index[3];
    bit[3-1:0] ch_index_act;

   `uvm_info("SubmissionQueueDoorBellRing","SubmissionQueueDoorBellRing started ...",UVM_MEDIUM)
    word_write_frontdoor(NEUSIGHT_EN_ADDR,{5{1'b1}});

    foreach(ch_index[i])ch_index[i] = i;
    ch_index.shuffle();

    for(int index=0;index<3;index++)begin
        ch_index_act = ch_index[index];
        if(ch_en[ch_index_act+:1])begin
            api.delay_clk(1000);
            TDispConfigChReg(10'h148,(1'b1<<ch_index_act));
        end
    end
`else
    TDispConfigChReg(10'h148,ch_en);
`endif
   `uvm_info("SubmissionQueueDoorBellRing","SubmissionQueueDoorBellRing done ...",UVM_MEDIUM)
endtask

task dau_vsequence_base::SubmissionQueueDoorBellConfig(int mcode_index,data_mam data_station,string buffer_name);
    data_mam_size_width_t size;
    bit [64-1:0]          addr;
    bit [256-1:0]         data;
    bit [256-1:0]         data_temp;
    bit [`OCM_AW-5-1:0]   addr_32B;
    bit [`OCM_AW-5-1:0]   size_32B_m1;
    bit                   tail_plus;
    int                   offset;

   `uvm_info("SubmissionQueueDoorBellConfig","SubmissionQueueDoorBellConfig started ...",UVM_MEDIUM)

    addr = data_station.get_buffer_start_addr_by_name(buffer_name);
    if(addr%32)`uvm_fatal("SubmissionQueueDoorBellConfig","mcode start addr not 256bits aligned")

    size = data_station.get_buffer_size_by_name(buffer_name);
    if(size%8)`uvm_fatal("SubmissionQueueDoorBellConfig","mcode size not 64bits aligned")

    
    offset = size[64-1:3]%4;
    if(offset)begin
        data = data_station.mem.read(addr+32*size[64-1:5]);
        for(int i=0;i<offset;i++)data_temp[64*i+:64]=data[64*i+:64];
        data_station.mem.write(addr+32*size[64-1:5],data_temp);
    end
    tail_plus = |offset;

    addr_32B    = addr[`OCM_AW-1:5];
    size_32B_m1 = size[`OCM_AW-1:5]+tail_plus-1;
    TDispConfigChReg(10'h100+12*mcode_index,{14'd0,addr_32B});
    TDispConfigChReg(10'h100+12*mcode_index+4,{14'd0,size_32B_m1});

   `uvm_info("SubmissionQueueDoorBellConfig","SubmissionQueueDoorBellConfig done ...",UVM_MEDIUM)
endtask


task dau_vsequence_base::dau_buffer_gen(npu_dau_pool#(npu_dau_cfg) dau_cfg_pool,data_mam data_station,int frame_num);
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
            buffers_align[buffers_name[i][j]] = 1;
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

task dau_vsequence_base::pool_print(npu_dau_pool#(npu_dau_cfg) dau_cfg_pool,int frame_num=0);
    npu_dau_cfg cfg;
    for(int i=0;i<frame_num;i++)begin
        cfg = dau_cfg_pool.peak(i);
        cfg.set_report_severity_action( UVM_INFO,    UVM_LOG );
        cfg.set_report_severity_action( UVM_WARNING, UVM_LOG );
        cfg.set_report_severity_action( UVM_ERROR,   UVM_LOG );
        cfg.set_report_severity_action( UVM_FATAL,   UVM_LOG );
        cfg.set_report_default_file(config_t_fd); 
        cfg.print_cfg_file(i);
    end
endtask

task dau_vsequence_base::clk_gate_config();
    bit[32-1:0] data;
    word_write_frontdoor(CLKGATE_CFG_ADDR,data|$urandom_range(0,1));
endtask

task dau_vsequence_base::mcode_gen(npu_dau_pool#(npu_dau_cfg) dau_cfg_pool,data_mam data_station,int frame_num=0);
   chandle mc[3];
   string buffer_name[3];
   npu_dau_cfg cfg;

   `uvm_info("mcode_gen","mcode_gen started ...",UVM_MEDIUM)

   foreach(mc[i])mc[i]=create_mcode();

   for(int frame_id=0;frame_id<frame_num;frame_id++)begin
        cfg=dau_cfg_pool.peak(frame_id);
		//cfg.print();
        dau_cmds_gen_wrapper(mc[0],
                              mc[1],
                              mc[2],
                              cfg.gen_c_npu_dau_cfg()
                             );
   end

   buffer_name[0] = $sformatf("MCODE_RDMA");
   buffer_name[1] = $sformatf("MCODE_COMPUTE");
   buffer_name[2] = $sformatf("MCODE_WDMA");

   foreach(buffer_name[i])begin 
       McodeBufferAllocate(mc[i],data_station,buffer_name[i]);
       McodeBufferInit(mc[i],data_station,buffer_name[i]);
       SubmissionQueueDoorBellConfig(i,data_station,buffer_name[i]);
   end
   -> cfgBin_done;
   SubmissionQueueDoorBellRing(3'b111);

   `uvm_info("mcode_gen","mcode_gen done ...",UVM_MEDIUM)
endtask

function bit[32-1:0] dau_vsequence_base:: gen_crc_golden(npu_dmaocm_cfg dma_cfg);
	bit[32-1:0]   line_beat_num;
    bit[32-1:0]   last_beat_num;
    bit[8-1:0]    data         ;
    bit[64-1:0]   addr         ;
    bit[64-1:0]   addr_tmp     ;

    bit [32-1:0]  crc_o;
    bit [8-1:0]   crc_i[];
    byte unsigned crc_in_q[$];

    line_beat_num = ((dma_cfg.feature_size/(`OCM_DW/8))+ ( dma_cfg.feature_size%(`OCM_DW/8)!=0));

    last_beat_num = dma_cfg.feature_size%(`OCM_DW/8);

    crc_o = 32'hffff_ffff;

	if(`OCM_DW ==256) crc_i = new[32];
	else if(`OCM_DW ==128) crc_i = new[16];

    for(int n=0;n<(dma_cfg.line_max[3]+1);n++)begin
        for(int m=0;m<(dma_cfg.line_max[2]+1);m++)begin
            for(int j=0;j<(dma_cfg.line_max[1]+1);j++)begin
                for(int i=0;i<(dma_cfg.line_max[0]+1);i++)begin
                    for(int k=0;k<line_beat_num;k++)begin

                        addr_tmp=64'(dma_cfg.start_addr_32B*32+dma_cfg.offset_addr +
                                 i*dma_cfg.stride[0]+
                                 j*dma_cfg.stride[1]+
                                 m*dma_cfg.stride[2]+
                                 n*dma_cfg.stride[3]+
                                 k*(`OCM_DW/8));
	
                        for(int h=0;h<(`OCM_DW/8);h++)begin
                            if((k==line_beat_num-1)&&(last_beat_num)&&(h>=last_beat_num))begin
                                crc_in_q.push_back(0);
                            end
                            else begin
								if(dma_cfg.jump_en==1) begin
									if(addr_tmp+h>=64'(dma_cfg.jump_thr_32B[2]<<`AXI_ADDR_LOW)) addr=64'(addr_tmp+64'(dma_cfg.jump_skip_32B[2]<<`AXI_ADDR_LOW)); 
									else if(addr_tmp+h>=64'(dma_cfg.jump_thr_32B[1]<<`AXI_ADDR_LOW)) addr=64'(addr_tmp+64'(dma_cfg.jump_skip_32B[1]<<`AXI_ADDR_LOW));
									else if(addr_tmp+h>=64'(dma_cfg.jump_thr_32B[0]<<`AXI_ADDR_LOW)) addr=64'(addr_tmp+64'(dma_cfg.jump_skip_32B[0]<<`AXI_ADDR_LOW));
									else addr=addr_tmp;
								end
								else addr=addr_tmp;
                                p_sequencer.ocm_slave.read_byte(addr+h,data);
                                crc_in_q.push_back(data);
								//`uvm_info("utility", $sformatf("addr+h=%h,h=%h,data=%8h",addr+h,h,data),UVM_LOW);
                            end
                        end
						//foreach(crc_in_q[indx]) `uvm_info("utility", $sformatf("indx=%h,data=%8h",indx,crc_in_q[indx]),UVM_LOW);
                        foreach(crc_in_q[indx]) crc_i[indx] = crc_in_q[indx];
                        crc_o = crc32_sv(crc_i,crc_o);
						`uvm_info("utility", $sformatf("crc_out=%h",crc_o),UVM_LOW)

                        crc_in_q.delete();
                    end
                end
            end
        end
    end
    gen_crc_golden = crc_o;

	`uvm_info("crc_golden",$sformatf("crc_golden=%0h",crc_o),UVM_NONE)
endfunction


function void dau_vsequence_base::src_data_backdoor_load(npu_dau_pool#(npu_dau_cfg) dau_cfg_pool,
																data_mam data_station,int frame_num,float_data_value_e float_data_value=RAND);
	npu_dau_cfg        cfg;
	data_mode_e        src_data_mode;
	float_data_value_e dau_float_data_value;
	string             buffer_name  ;
	bit[8-1:0]         float_data_byte_num;
	bit                rch_en;
	bit[32-1:0]        data,cnt;
	bit[64-1:0]        addr;
	bit[64-1:0]        size;
	bit[8-1:0]         remainder;
	bit[8-1:0]         byte_data;

	for(int frame_indx=0;frame_indx<frame_num;frame_indx++)begin
        cfg = dau_cfg_pool.peak(frame_indx);
		buffer_name = $sformatf("FRAME%0d_dau_RDMA",frame_indx);
    	size = data_station.get_buffer_size_by_name(buffer_name); 
    	addr = data_station.get_buffer_start_addr_by_name(buffer_name);
		if(cfg.m_dau_core.m_common_cfg.topk_en) begin	
			src_data_mode = FP32;
		end
		else if(cfg.m_dau_core.m_common_cfg.max_en) begin
			src_data_mode = cfg.m_dau_core.m_max_cfg.data_mode;
		end
		else
			src_data_mode = OTHER;
		if(src_data_mode==BF16 || src_data_mode==FP16 || src_data_mode==FP32) begin
			// BF16/FP16/FP32 needs gen
			float_data_byte_num = (src_data_mode==FP32 ? 4 : 2);
			while(cnt<size) begin
				remainder = (cnt%float_data_byte_num);
				if(float_data_value == RAND) void'(std::randomize(dau_float_data_value)with{dau_float_data_value dist {[0:9]:/20,10:/80};});
				if(!remainder) data = float_data_gen(src_data_mode,dau_float_data_value);
				//data_station.mem.write(addr+cnt,data[remainder*8+:8],1);
				p_sequencer.ocm_slave.write_byte(addr+cnt,data[remainder*8+:8]);
				cnt++;
			end
		end 
		else begin
			while(cnt<size) begin
				void'(std::randomize(byte_data));
				//data_station.mem.write(addr+cnt,byte_data,1);
				p_sequencer.ocm_slave.write_byte(addr+cnt,byte_data);
				cnt++;
			end
		end
		cnt = 0;
	end		
endfunction

function bit[32-1:0] dau_vsequence_base::float_data_gen(data_mode_e src_data_mode, float_data_value_e float_data_value);
	bit[32-1:0] data;	
	bit[32-1:0] rand_data;
	
	void'(std::randomize(rand_data) with {rand_data != 0;});
	case(src_data_mode)
		BF16: 
			begin
				case(float_data_value)
					POS_SUBNORM:
        			    data = {1'b0, {8{1'b0}}, rand_data[7-1:0]};
        			NEG_SUBNORM:
        			    data = {1'b1, {8{1'b0}}, rand_data[7-1:0]};
        			POS_ZERO:
        			    data = {1'b0, {8{1'b0}},        {7{1'b0}}};
        			NEG_ZERO:
        			    data = {1'b1, {8{1'b0}},        {7{1'b0}}};
        			POS_NAN:
        			    data = {1'b0, {8{1'b1}}, rand_data[7-1:0]};
        			NEG_NAN:
        			    data = {1'b1, {8{1'b1}}, rand_data[7-1:0]};
        			POS_INF:
        			    data = {1'b0, {8{1'b1}},        {7{1'b0}}};
        			NEG_INF:
        			    data = {1'b1, {8{1'b1}},        {7{1'b0}}};
        			CONST0:
        			    data =                          {16{1'b0}};
        			CONST1:
        			    data =                          {16{1'b1}};
					RAND:
						data = rand_data[16-1:0]                  ;
        			default://rand
        			    void'(std::randomize(data));	
				endcase
			end
		FP16: 
			begin
				case(float_data_value)
					POS_SUBNORM:
        			    data = {1'b0, {5{1'b0}}, rand_data[10-1:0]};
        			NEG_SUBNORM:
        			    data = {1'b1, {5{1'b0}}, rand_data[10-1:0]};
        			POS_ZERO:
        			    data = {1'b0, {5{1'b0}},        {10{1'b0}}};
        			NEG_ZERO:
        			    data = {1'b1, {5{1'b0}},        {10{1'b0}}};
        			POS_NAN:
        			    data = {1'b0, {5{1'b1}}, rand_data[10-1:0]};
        			NEG_NAN:
        			    data = {1'b1, {5{1'b1}}, rand_data[10-1:0]};
        			POS_INF:
        			    data = {1'b0, {5{1'b1}},        {10{1'b0}}};
        			NEG_INF:
        			    data = {1'b1, {5{1'b1}},        {10{1'b0}}};
        			CONST0:
        			    data =                          {16{1'b0}} ;
        			CONST1:
        			    data =                          {16{1'b1}} ;
					RAND:
						data = rand_data[16-1:0]                  ;
        			default://rand
        			    void'(std::randomize(data));
				endcase
			end
		FP32: 
			begin
				case(float_data_value)
        			POS_SUBNORM:
        			    data = {1'b0, {8{1'b0}}, rand_data[23-1:0]};
        			NEG_SUBNORM:
        			    data = {1'b1, {8{1'b0}}, rand_data[23-1:0]};
        			POS_ZERO:
        			    data = {1'b0, {8{1'b0}},        {23{1'b0}}};
        			NEG_ZERO:
        			    data = {1'b1, {8{1'b0}},        {23{1'b0}}};
        			POS_NAN:
        			    data = {1'b0, {8{1'b1}}, rand_data[23-1:0]};
        			NEG_NAN:
        			    data = {1'b1, {8{1'b1}}, rand_data[23-1:0]};
        			POS_INF:
        			    data = {1'b0, {8{1'b1}},        {23{1'b0}}};
        			NEG_INF:
        			    data = {1'b1, {8{1'b1}},        {23{1'b0}}};
        			CONST0:
        			    data =                          {32{1'b0}} ;
        			CONST1:
        			    data =                          {32{1'b1}} ;
					RAND:
						data = rand_data[32-1:0]                   ;
        			default://rand
        				void'(std::randomize(data));
				endcase
			end
	endcase

	return data;
endfunction
`endif//__dau_vsequence_firmware__

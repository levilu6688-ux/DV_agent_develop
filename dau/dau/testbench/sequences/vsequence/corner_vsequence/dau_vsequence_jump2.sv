`ifndef __dau_vsequence_jump2__
`define __dau_vsequence_jump2__
class npu_dau_core_jump2_tmp_cycle_policy extends npu_dau_core_cfg_policy_base;
	function new(string name = "npu_dma_jump2_cfg_permit_policy");
        super.new(name);
    endfunction 

	constraint dau_core_jump2_tmp_cycle{
		item.iCycle == 128*3;
		item.oCycle == 128*3;
	}

endclass
class npu_dmaocm_jump2_tmp_cfg_policy extends npu_dmaocm_cfg_policy_base;
	function new(string name = "npu_dmaocm_jump2_tmp_cfg_policy");
        super.new(name);
    endfunction 
	constraint dau_core_jump2_tmp_cycle{
		item.line_max[0] == 0;
	}

endclass
class dau_vsequence_jump2 extends dau_vsequence_cascade_sweep;

`uvm_object_utils(dau_vsequence_jump2)

function new(string name = "dau_vsequence_jump2");
  super.new(name);
endfunction

virtual task dau_buffer_gen(npu_dau_pool#(npu_dau_cfg) dau_cfg_pool,data_mam data_station,int frame_num);
    bit[21-1:0]    addr;                     // the start addr of rdma
    bit[21-1:0]    addr_q[$][$];             // addr_q buffer 
    bit[21-1:0]    start_addr;               // the start addr of rdma
    bit[21-1:0]    offset_addr;              // the offset of rdma
    npu_dau_cfg    cfg;
    npu_dmaocm_cfg dma_cfg[int][int];
    string buffers_name[int][int][int];
    data_mam_size_width_t buffers_size[string];
    int buffers_align[string];
	int unsigned rand_data;

	/*dma scope slice into three scope for jump
	*/
    for(int i=0;i<frame_num;i++)begin
        cfg = dau_cfg_pool.peak(i);
        dma_cfg[i][0] = cfg.m_rdmaocm;
        dma_cfg[i][1] = cfg.m_wdmaocm;
        buffers_name[i][0][0] = $sformatf("FRAME%0d_dau_RDMA_scope0",i);
        buffers_name[i][0][1] = $sformatf("FRAME%0d_dau_RDMA_scope1",i);
        buffers_name[i][0][2] = $sformatf("FRAME%0d_dau_RDMA_scope2",i);
        buffers_name[i][1][0] = $sformatf("FRAME%0d_dau_WDMA_scope0",i);
        buffers_name[i][1][1] = $sformatf("FRAME%0d_dau_WDMA_scope1",i);
        buffers_name[i][1][2] = $sformatf("FRAME%0d_dau_WDMA_scope2",i);
    end

    foreach(dma_cfg[i,j])begin
        if(dma_cfg[i][j].buffer_capacity) begin
			for(int k;k<buffers_name[i][j].size();k++) begin
            	buffers_size[buffers_name[i][j][k]] = dma_cfg[i][j].buffer_capacity/3;   
				$display("%s,buffer_size=%h",buffers_name[i][j][k],buffers_size[buffers_name[i][j][k]]);
            	buffers_align[buffers_name[i][j][k]] = 32;
			end
        end
    end

    if(!data_station.all_buffer_allocate(buffers_size,buffers_align)) `uvm_fatal("dau_ram_buffers_allocate","buffer all mode allocate failed")

    foreach(dma_cfg[i,j])begin
        if(dma_cfg[i][j].buffer_capacity) begin
			for(int k;k<buffers_name[i][j].size();k++) begin
            	addr = data_station.get_buffer_start_addr_by_name(buffers_name[i][j][k]);
				`uvm_info("dau_buffer_gen",$sformatf("addr=%h,name=%s",addr,buffers_name[i][j][k]),UVM_MEDIUM)
				addr_q[j].push_back(addr);
			end
            std::randomize(start_addr,offset_addr) with {
					32'(start_addr[21-1:5]*32+offset_addr) < 2*1024*1024-dma_cfg[i][j].buffer_capacity; //2MB
					offset_addr[4:0] == 0;
					start_addr[4:0]  == 0;
			};
            dma_cfg[i][j].start_addr_32B = start_addr[21-1:5];
            dma_cfg[i][j].offset_addr= offset_addr;
			dma_cfg[i][j].jump_en = 1;

			/* 	reconfig dma thr and skip,
				slice dma buff into 3 parts,
				dma_addr can jump to the 3 buffer scope.
			*/
			dma_cfg[i][j].jump_thr_32B[0] = 32'((dma_cfg[i][j].offset_addr)/32);        
			dma_cfg[i][j].jump_thr_32B[1] = 32'((dma_cfg[i][j].offset_addr)/32) + 128;   // iCycle or oCycle div 3				
			dma_cfg[i][j].jump_thr_32B[2] = 32'((dma_cfg[i][j].offset_addr)/32) + 2*128; 
			dma_cfg[i][j].jump_skip_32B[0]= addr_q[j][0]/32 - dma_cfg[i][j].jump_thr_32B[0] - dma_cfg[i][j].start_addr_32B;
			dma_cfg[i][j].jump_skip_32B[1]= addr_q[j][1]/32 - dma_cfg[i][j].jump_thr_32B[1] - dma_cfg[i][j].start_addr_32B;
			dma_cfg[i][j].jump_skip_32B[2]= addr_q[j][2]/32 - dma_cfg[i][j].jump_thr_32B[2] - dma_cfg[i][j].start_addr_32B;
			//foreach (addr_q[m,n])
			//	`uvm_info("dau_buffer_gen",$sformatf("addr_q[%0d][%0d]=%0h",m,n,addr_q[m][n]),UVM_MEDIUM)
            //`uvm_info("dau_buffer_gen",$sformatf("dma[%0d][%0d].addr:%0h",i,j,addr),UVM_MEDIUM)
            //`uvm_info("dau_buffer_gen",$sformatf("dma[%0d][%0d].start_addr:%0h",i,j,start_addr),UVM_MEDIUM)
            //`uvm_info("dau_buffer_gen",$sformatf("dma[%0d][%0d].offset_addr:%0h",i,j,offset_addr),UVM_MEDIUM)
            //`uvm_info("dau_buffer_gen",$sformatf("dma[%0d][%0d].start_addr_32B:%0h",i,j,dma_cfg[i][j].start_addr_32B),UVM_MEDIUM)
            //`uvm_info("dau_buffer_gen",$sformatf("dma[%0d][%0d].offset_addr:%0h",i,j,dma_cfg[i][j].offset_addr),UVM_MEDIUM)
        end
    end
endtask

virtual task excute();
	bit[25-1:0] used_capacity;
	npu_dau_core_jump2_tmp_cycle_policy m_npu_dau_core_jump2_tmp_cycle_policy;
	npu_dmaocm_jump2_tmp_cfg_policy     m_npu_rdmaocm_jump2_tmp_cfg_policy;
	npu_dmaocm_jump2_tmp_cfg_policy     m_npu_wdmaocm_jump2_tmp_cfg_policy;

	m_npu_dau_core_jump2_tmp_cycle_policy = new("m_npu_dau_core_jump2_tmp_cycle_policy");
	m_npu_rdmaocm_jump2_tmp_cfg_policy     = new("m_npu_rdmaocm_jump2_tmp_cfg_policy");
	m_npu_wdmaocm_jump2_tmp_cfg_policy     = new("m_npu_wdmaocm_jump2_tmp_cfg_policy");
    ocm_data_station.mem.load_mem("./database/ocm_contents.txt",0,256,0);

    //PolicyInfo.print_info();
    /*
    * 1. call set_policy function in the leaf policy;
    * 2. randomize the m_npu_dau_cfg;
    * 3. print the contents of the m_npu_dau_cfg to the file
    * 4. clone the m_npu_dau_cfg to the dau_cfg_pool
    */

	m_npu_dau_cfg.m_dau_core.add_policy(m_npu_dau_core_jump2_tmp_cycle_policy);	
	m_npu_dau_cfg.m_rdmaocm.add_policy(m_npu_rdmaocm_jump2_tmp_cfg_policy);
	m_npu_dau_cfg.m_wdmaocm.add_policy(m_npu_wdmaocm_jump2_tmp_cfg_policy);

    for(int i=0;i<frame_num;i++)begin
        policy_leaf_active(PolicyInfo,i);
		m_npu_dau_cfg.remaining_capacity = `OCM_CAPACITY - used_capacity;
        npu_dau_cfg_init(m_npu_dau_cfg); 
		used_capacity += m_npu_dau_cfg.buffer_capacity;
		$display("used_capacity=%h",used_capacity);
        dau_cfg_pool.put(m_npu_dau_cfg); 
		//m_npu_dau_cfg.policy_reset();
    end


    /*reconfig start addr,offset addr*/
    dau_buffer_gen(dau_cfg_pool,ocm_data_station,frame_num);
    pool_print(dau_cfg_pool,frame_num);

    clk_gate_config();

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

endclass:dau_vsequence_jump2

`endif//__dau_vsequence_jump2__

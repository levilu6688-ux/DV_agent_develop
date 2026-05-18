`ifndef __dau_vsequence_DmaBitToggle__
`define __dau_vsequence_DmaBitToggle__
class npu_dmaocm_DmaBitToggle_tmp_cfg_policy extends npu_dau_cfg_policy_base;
	bit[64-1:0] toggle_bit;

	function new(string name = "npu_dmaocm_DmaBitToggle_tmp_cfg_policy");
        super.new(name);
		dau_dmaocm_line_max3_highbit_tmp_cfg.constraint_mode(0);
		dau_dmaocm_line_max3_tmp_cfg.constraint_mode(0);
		dau_dmaocm_line_max2_tmp_cfg.constraint_mode(0);
		dau_dmaocm_line_max1_tmp_cfg.constraint_mode(0);
		dau_dmaocm_bytes_max_tmp_cfg.constraint_mode(0);
    endfunction 

	constraint dau_dmaocm_line_max3_highbit_tmp_cfg{
		item.m_rdmaocm.bytes_max <32;
		item.m_rdmaocm.line_max[0] == 1;
		item.m_rdmaocm.line_max[1] == 1;
        item.m_rdmaocm.line_max[2] == 1;
        item.m_rdmaocm.line_max[3] == this.toggle_bit;
		item.m_wdmaocm.bytes_max <32;
		item.m_wdmaocm.line_max[0] == 1;
		item.m_wdmaocm.line_max[1] == 1;
        item.m_wdmaocm.line_max[2] == 1;
        item.m_wdmaocm.line_max[3] == this.toggle_bit;
	}

	constraint dau_dmaocm_line_max3_tmp_cfg{
		item.m_rdmaocm.bytes_max <32;
		item.m_rdmaocm.line_max[0] == 1;
		item.m_rdmaocm.line_max[1] == 1;
        item.m_rdmaocm.line_max[2] == 1;
        item.m_rdmaocm.line_max[3] == this.toggle_bit;
		item.m_wdmaocm.bytes_max <32;
		item.m_wdmaocm.line_max[0] == 1;
		item.m_wdmaocm.line_max[1] == 1;
        item.m_wdmaocm.line_max[2] == 1;
        item.m_wdmaocm.line_max[3] == this.toggle_bit;
	}

	constraint dau_dmaocm_line_max2_tmp_cfg{
		item.m_rdmaocm.bytes_max <32;
		item.m_rdmaocm.line_max[0] == 1;
		item.m_rdmaocm.line_max[1] == 1;
        item.m_rdmaocm.line_max[2] == this.toggle_bit;
        item.m_rdmaocm.line_max[3] == 0;
		item.m_wdmaocm.bytes_max <32;
		item.m_wdmaocm.line_max[0] == 1;
		item.m_wdmaocm.line_max[1] == 1;
        item.m_wdmaocm.line_max[2] == this.toggle_bit;
        item.m_wdmaocm.line_max[3] == 0;
	}

	constraint dau_dmaocm_line_max1_tmp_cfg{
		item.m_rdmaocm.bytes_max <32;
		item.m_rdmaocm.line_max[0] == 1;
		item.m_rdmaocm.line_max[1] == this.toggle_bit;
        item.m_rdmaocm.line_max[2] == 0;
        item.m_rdmaocm.line_max[3] == 0;
		item.m_wdmaocm.bytes_max <32;
		item.m_wdmaocm.line_max[0] == 1;
		item.m_wdmaocm.line_max[1] == this.toggle_bit;
        item.m_wdmaocm.line_max[2] == 0;
        item.m_wdmaocm.line_max[3] == 0;
	}

	constraint dau_dmaocm_bytes_max_tmp_cfg{
		item.m_rdmaocm.bytes_max  == this.toggle_bit;
		item.m_rdmaocm.line_max[0] == 0;
		item.m_rdmaocm.line_max[1] == 0;
        item.m_rdmaocm.line_max[2] == 0;
        item.m_rdmaocm.line_max[3] == 0;
		//item.m_wdmaocm.bytes_max dist {1,'h100000};
		//item.m_wdmaocm.line_max[0] == 0;
		//item.m_wdmaocm.line_max[1] == 0;
        //item.m_wdmaocm.line_max[2] == 0;
        //item.m_wdmaocm.line_max[3] == 0;
	}

    function void set_DmaBitToggle_policy(int unsigned frame_num,string dma_policy_s,bit[64-1:0] toggle_bit);
		this.toggle_bit = toggle_bit;
		if(frame_num%2) this.toggle_bit = 1;
        if(dma_policy_s == "line_max3_highbit") dau_dmaocm_line_max3_highbit_tmp_cfg.constraint_mode(1);
        if(dma_policy_s == "line_max3")         dau_dmaocm_line_max3_tmp_cfg.constraint_mode(1);
        if(dma_policy_s == "line_max2")         dau_dmaocm_line_max2_tmp_cfg.constraint_mode(1);
        if(dma_policy_s == "line_max1")         dau_dmaocm_line_max1_tmp_cfg.constraint_mode(1);
        if(dma_policy_s == "bytes_max")         dau_dmaocm_bytes_max_tmp_cfg.constraint_mode(1);
    endfunction
endclass

class dau_vsequence_DmaBitToggle extends dau_vsequence_cascade_sweep;

`uvm_object_utils(dau_vsequence_DmaBitToggle)
string dma_policy_s;
bit[64-1:0] toggle_bit;

function new(string name = "dau_vsequence_DmaBitToggle");
  super.new(name);
endfunction


virtual task excute();
	bit[25-1:0] used_capacity;
	policy_queue#(policy_handler) dau_policy_q;
	npu_dmaocm_DmaBitToggle_tmp_cfg_policy        m_npu_dmaocm_DmaBitToggle_tmp_cfg_policy        ;

    ocm_data_station.mem.load_mem("./database/ocm_contents.txt",0,256,0);

	dau_policy_q = new("dau_policy_q");
	m_npu_dmaocm_DmaBitToggle_tmp_cfg_policy = new("m_npu_dmaocm_DmaBitToggle_tmp_cfg_policy");

    //PolicyInfo.print_info();
    /*
    * 1. call set_policy function in the leaf policy;
    * 2. randomize the m_npu_dau_cfg;
    * 3. print the contents of the m_npu_dau_cfg to the file
    * 4. clone the m_npu_dau_cfg to the dau_cfg_pool
    */
	//policy_tree_init(PolicyInfo);

    for(int i=0;i<frame_num;i++)begin
		m_npu_dmaocm_DmaBitToggle_tmp_cfg_policy.set_DmaBitToggle_policy(i,dma_policy_s,toggle_bit);
		m_npu_dau_cfg.policy.push_back(m_npu_dmaocm_DmaBitToggle_tmp_cfg_policy);
        policy_leaf_active(PolicyInfo,i);
		m_npu_dau_cfg.remaining_capacity = `OCM_CAPACITY - used_capacity;
        npu_dau_cfg_init(m_npu_dau_cfg); 
		used_capacity += m_npu_dau_cfg.buffer_capacity;
		$display("used_capacity=%h",used_capacity);
        dau_cfg_pool.put(m_npu_dau_cfg); 
		m_npu_dau_cfg.print();
		m_npu_dau_cfg.policy = m_npu_dau_cfg.policy[0:$-1];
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

endclass:dau_vsequence_DmaBitToggle

`endif//__dau_vsequence_DmaBitToggle__

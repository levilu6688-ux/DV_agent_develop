`ifndef __npu_dmaocm_cfg_permit_policy__ 
`define __npu_dmaocm_cfg_permit_policy__ 

class npu_dmaocm_cfg_permit_policy extends npu_dmaocm_cfg_policy_base;

    function new(string name = "npu_dmaocm_cfg_permit_policy");
        super.new(name);
    endfunction 

    constraint c_nmc_mode{ 
		soft item.nmc_en      == 0; 
		soft item.access_mode == 0;
		if(item.nmc_en){
			if((item.nmc_ns_type == 1)||(item.nmc_ns_type == 5)){
				item.feature_size % 32 == 0;
				foreach(item.stride[i]) item.stride[i]%32 == 0;

			}
			else if((item.nmc_ns_type == 2)||(item.nmc_ns_type == 3)||(item.nmc_ns_type == 4)||(item.nmc_ns_type == 6)){
				item.feature_size % 16 == 0;
				foreach(item.stride[i]) item.stride[i]%16 == 0;
			}
			item.nmc_ns_type inside {[1:6]};
		}
		else{
			item.nmc_ns_type  == 0;
			item.nmc_op_type  == 0;
		}
	}

    constraint c_bypass_wr_mode{ item.access_mode == 0; }

	constraint c_jump_cfg {
		soft item.jump_en == 0;
		soft item.jump_thr_32B[0] == 0;
		soft item.jump_thr_32B[1] == 0;
		soft item.jump_thr_32B[2] == 0;
		soft item.jump_skip_32B[0]== 0;
		soft item.jump_skip_32B[1]== 0;
		soft item.jump_skip_32B[2]== 0;
	}
    constraint c_golden_crc{ item.golden_crc == 0; }
    constraint c_sg_start  { item.m_start_cfg.sg_start == 0; }

    constraint c_line_max {
        if(item.line_max[0] == 0){item.line_max[1]==0;item.line_max[2]==0;item.line_max[3]==0;}
        if(item.line_max[1] == 0){item.line_max[2]==0;item.line_max[3]==0;}
        if(item.line_max[2] == 0){item.line_max[3]==0;}
		soft item.line_max[0]    == 0;
		soft item.line_max[1]    == 0;
		soft item.line_max[2]    == 0;
		soft item.line_max[3]    == 0;
		item.line_max[0] dist {0:/40,[1:{`DMA_LINE_W{1'b1}}]:/60};
		item.line_max[1] dist {0:/40,[1:{`DMA_LINE_W{1'b1}}]:/60};
		item.line_max[2] dist {0:/40,[1:{`DMA_LINE_W{1'b1}}]:/60};
		item.line_max[3] dist {0:/40,[1:{`DMA_LINE_W{1'b1}}]:/60};
    }

    constraint c_stride {
        item.stride[0] == item.bytes_max+1;
        item.stride[1] == (item.stride[0])*(item.line_max[0]+1);
        item.stride[2] == (item.stride[1])*(item.line_max[1]+1);
        item.stride[3] == (item.stride[2])*(item.line_max[2]+1);
		//below constraint stride > 0
		if(item.line_max[0]!=0)
			item.stride[0][`DMA_STRIDE_W-1] == 0;
		if(item.line_max[1]!=0)
			item.stride[1][`DMA_STRIDE_W-1] == 0;
		if(item.line_max[2]!=0)
			item.stride[2][`DMA_STRIDE_W-1] == 0;
		if(item.line_max[3]!=0)
			item.stride[3][`DMA_STRIDE_W-1] == 0;
    }

    /* internal variable cons*/
    constraint c_total_line{
        if(item.m_start_cfg.sg_start || item.m_start_cfg.dma_start){
            item.total_line_num == 64'((item.line_max[0]+1)*
                                       (item.line_max[1]+1)*
                                       (item.line_max[2]+1)*
                                       (item.line_max[3]+1));
        }
        else{ 
			item.total_line_num == 0;
		}
    }

    constraint c_feature_size{
        if(item.m_start_cfg.sg_start || item.m_start_cfg.dma_start){
            item.feature_size != 0;
            item.feature_size == item.bytes_max+1;
        }
        else{
			item.feature_size == 0;
		}
    }

    constraint c_buffer_capacity{
        if(item.m_start_cfg.sg_start || item.m_start_cfg.dma_start){
            item.buffer_capacity == 64'(item.bytes_max +1  +  
                64'(item.stride[0]*item.line_max[0])+  
                64'(item.stride[1]*item.line_max[1])+
                64'(item.stride[2]*item.line_max[2])+
                64'(item.stride[3]*item.line_max[3]));
        }
        else {item.buffer_capacity == 0;}

        item.buffer_capacity < `OCM_CAPACITY;
		64'(item.bytes_max[20:5]+1)*64'(item.line_max[0]+1)*
			64'(item.line_max[1]+1)*64'(item.line_max[2]+1)*
			64'(item.line_max[3]+1) < 64'hffff_ffff;  // limit < 32bit
    }

    constraint c_solve_performance{
        foreach(item.line_max[i]){
            solve item.line_max[i] before item.total_line_num;
            solve item.line_max[i] before item.buffer_capacity;
        }
        foreach(item.stride[i])  {
            solve item.stride[i] before item.total_line_num;
            solve item.stride[i] before item.buffer_capacity;
        }
        solve item.bytes_max before item.buffer_capacity;
        solve item.bytes_max before item.stride[0];
        solve item.bytes_max,item.stride[0],item.line_max[0] before item.stride[1];
        solve item.bytes_max,item.stride[1],item.line_max[1] before item.stride[2];
        solve item.bytes_max,item.stride[2],item.line_max[2] before item.stride[3];
    }

endclass:npu_dmaocm_cfg_permit_policy

`endif//__npu_dmaocm_cfg_permit_policy__ 

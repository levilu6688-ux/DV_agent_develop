`ifndef __npu_dau_core_cfg_cov_wrapper__ 
`define __npu_dau_core_cfg_cov_wrapper__ 

class npu_dau_core_cfg_cov_wrapper extends cov_wrapper_base#(npu_dau_core_cfg);
    //dau_core_queue_cfg_cov_wrapper        m_dau_core_queue_cfg_cov_wrapper      ;
    //dau_core_start_cfg_cov_wrapper        m_dau_core_start_cfg_cov_wrapper      ;
	dau_core_common_cfg_cov_wrapper         m_dau_core_common_cfg_cov_wrapper;
	dau_core_topk_cfg_cov_wrapper           m_dau_core_topk_cfg_cov_wrapper;
	dau_core_padding_cfg_cov_wrapper        m_dau_core_padding_cfg_cov_wrapper;
	dau_core_trans_cfg_cov_wrapper          m_dau_core_trans_cfg_cov_wrapper;

    function new (string name="");
        this.name = name;
        //m_dau_core_queue_cfg_cov_wrapper       = new("m_dau_core_queue_cfg_cov_wrapper"); 
        //m_dau_core_start_cfg_cov_wrapper       = new("m_dau_core_start_cfg_cov_wrapper"); 
		m_dau_core_common_cfg_cov_wrapper      = new("m_dau_core_common_cfg_cov_wrapper");
		//m_dau_core_crop_cfg_cov_wrapper        = new("m_dau_core_crop_cfg_cov_wrapper") ;
		m_dau_core_topk_cfg_cov_wrapper        = new("m_dau_core_topk_cfg_cov_wrapper");
		m_dau_core_padding_cfg_cov_wrapper     = new("m_dau_core_padding_cfg_cov_wrapper");
		m_dau_core_trans_cfg_cov_wrapper       = new("m_dau_core_trans_cfg_cov_wrapper");
    endfunction

    virtual function void sample(ITEM item);
        super.sample(item);
        //m_dau_core_queue_cfg_cov_wrapper.sample(item.m_queue_cfg);
        //m_dau_core_start_cfg_cov_wrapper.sample(item.m_start_cfg);
		m_dau_core_common_cfg_cov_wrapper.sample(item.m_common_cfg);
		m_dau_core_topk_cfg_cov_wrapper.sample(item.m_topk_cfg);
		m_dau_core_padding_cfg_cov_wrapper.sample(item.m_padding_cfg);
		m_dau_core_trans_cfg_cov_wrapper.sample(item.m_trans_cfg);
    endfunction

endclass:npu_dau_core_cfg_cov_wrapper

`endif// __npu_dau_core_cfg_cov_wrapper__ 

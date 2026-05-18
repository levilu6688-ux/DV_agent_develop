`ifndef __npu_dau_cfg_cov_wrapper__ 
`define __npu_dau_cfg_cov_wrapper__ 

class npu_dau_cfg_cov_wrapper extends cov_wrapper_base#(npu_dau_cfg) ;
    npu_dmaocm_cfg_cov_wrapper    m_rdmaocm_cov_wrapper;
    npu_dau_core_cfg_cov_wrapper m_dau_core_cov_wrapper ;
    npu_dmaocm_cfg_cov_wrapper    m_wdmaocm_cov_wrapper   ;

    function new (string name="");
        string inst_name;
        this.name = name;
        m_rdmaocm_cov_wrapper   = new("m_rdmaocm_cov_wrapper");
        m_dau_core_cov_wrapper  = new("m_dau_core_cov_wrapper");
        m_wdmaocm_cov_wrapper   = new("m_wdmaocm_cov_wrapper");
    endfunction

    virtual function void sample(ITEM item);
        super.sample(item);
        m_rdmaocm_cov_wrapper.sample(item.m_rdmaocm);    
        m_dau_core_cov_wrapper.sample(item.m_dau_core); 
        m_wdmaocm_cov_wrapper.sample(item.m_wdmaocm);    
    endfunction
endclass:npu_dau_cfg_cov_wrapper

`endif// __npu_dau_cfg_cov_wrapper__ 

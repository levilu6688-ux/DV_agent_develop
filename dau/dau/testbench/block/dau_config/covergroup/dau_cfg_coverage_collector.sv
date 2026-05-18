`ifndef __dau_cfg_coverage_collector__
`define __dau_cfg_coverage_collector__
 
class dau_cfg_coverage_collector extends uvm_component;
    //npu_dau_cfg_cov_wrapper m_npu_dau_cfg_cov_wrapper;
 
    `uvm_component_utils(dau_cfg_coverage_collector)
 
    function new(string name="dau_cfg_coverage_collector", uvm_component parent=null);
        super.new (name, parent);
        //m_npu_dau_cfg_cov_wrapper = new("m_npu_dau_cfg_cov_wrapper");
    endfunction
 
    function sample(npu_dau_cfg cfg);
        //m_npu_dau_cfg_cov_wrapper.sample(cfg);
    endfunction
endclass:dau_cfg_coverage_collector
 

`endif//__dau_cfg_coverage_collector__ 

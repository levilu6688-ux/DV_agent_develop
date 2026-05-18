`ifndef __dau_env_cfg__
`define __dau_env_cfg__

class dau_env_cfg extends uvm_object;
  bit scoreboard_en         = 1'b1;
  bit scoreboard_StayBehind = 1'b0;
  bit pa_en                 = 1'b0;
  bit preprocess_check_en   = 1'b0;
  bit dau_check_en         = 1'b0;
  bit nmc_check_en          = 1'b0;
  bit post_check_en         = 1'b0;
  bit single_job_flag       = 1'b0;

  virtual dau_if vif;
  cust_svt_amba_system_configuration amba_sys_cfg;
  
  `uvm_object_utils(dau_env_cfg)
  extern function new(string name = "dau_env_cfg");
endclass:dau_env_cfg 

function dau_env_cfg::new(string name = "dau_env_cfg");
    super.new(name);
    amba_sys_cfg = cust_svt_amba_system_configuration::type_id::create("amba_sys_cfg");
endfunction

`endif//__dau_env_cfg__

`ifndef __test_dau_base__
`define __test_dau_base__

class test_dau_base extends uvm_test;
    `uvm_component_utils(test_dau_base)

    dau_env              m_env;
    dau_env_cfg          m_cfg;
    virtual dau_if       vif;
    harness_api_handler  api;
    uvm_factory factory = uvm_coreservice_t::get().get_factory();

    extern function new(string name = "test_dau_base",uvm_component parent = null);
    extern virtual function void build_phase(uvm_phase phase);
    extern virtual task run_phase(uvm_phase phase);
    extern virtual task main_phase(uvm_phase phase);
    extern virtual function void end_of_elaboration_phase(uvm_phase phase);
    extern virtual function void final_phase(uvm_phase phase);
    extern virtual function void dau_cfg_override();

    extern virtual function void dau_env_setup(dau_env_cfg dau_cfg,virtual dau_if vif);
endclass : test_dau_base 

function test_dau_base::new(string name="test_dau_base", uvm_component parent=null);
  super.new(name,parent);
endfunction

function void test_dau_base::dau_cfg_override();
endfunction

function void test_dau_base::build_phase(uvm_phase phase);

    super.build_phase(phase);

    dau_cfg_override();

    m_cfg = dau_env_cfg::type_id::create("m_cfg");
    m_env = dau_env::type_id::create("m_env", this);

    if (!uvm_config_db #(virtual dau_if)::get(this, "", "vif", vif))begin
      `uvm_error("BUILD", "dau_if interface handler is missing from config_db")
    end

    if(!uvm_config_db#(harness_api_handler)::get(this, "", "api", api)) begin
        `uvm_fatal("BUILD","tbharness api handler config handler null")
    end

	m_env.api = this.api;

    dau_env_setup(m_cfg,vif);

    uvm_config_db#(dau_env_cfg)::set(this, "m_env","m_cfg", this.m_cfg);
    uvm_config_db#(dau_env_cfg)::set(this, "m_env.m_seqr", "m_cfg", this.m_cfg);
    uvm_config_db#(uvm_object_wrapper)::set(this, 
                                            "m_env.amba_system_env.axi_system[0].slave[0].sequencer.run_phase",
                                            "default_sequence", 
                                            axi_slave_mem_response_sequence::type_id::get()
                                           );
    uvm_config_db#(uvm_object_wrapper)::set(this, 
                                            "m_env.amba_system_env.axi_system[0].slave[1].sequencer.run_phase",
                                            "default_sequence", 
                                            axi_slave_mem_response_sequence::type_id::get()
                                           );

    uvm_config_db#(uvm_object_wrapper)::set(this, 
                                            "m_env.amba_system_env.axi_system[0].slave[2].sequencer.run_phase",
                                            "default_sequence", 
                                            axi_slave_mem_response_sequence::type_id::get()
                                           );

    uvm_config_db#(uvm_object_wrapper)::set(this,"m_env.smVsqr.run_phase","default_sequence",CSmIrqVsequence::type_id::get());
    //set_type_override_by_type(svt_axi_slave_transaction::get_type(),CIcSlaveTransactionInterLeaveDis::get_type());
endfunction

function void test_dau_base::end_of_elaboration_phase(uvm_phase phase);
    //uvm_top.print_topology();
endfunction: end_of_elaboration_phase


task test_dau_base::run_phase(uvm_phase phase);
    phase.phase_done.set_drain_time(this,1000);
endtask : run_phase

task test_dau_base::main_phase(uvm_phase phase);
    phase.phase_done.set_drain_time(this,1000);
endtask : main_phase

function void test_dau_base::final_phase(uvm_phase phase);
    uvm_report_server svr;
    `uvm_info("FINAL_PHASE", "Entered...",UVM_LOW)

    super.final_phase(phase);

    svr = uvm_report_server::get_server();

    if (svr.get_severity_count(UVM_FATAL) +
        svr.get_severity_count(UVM_ERROR) >0)
      `uvm_info("FINAL_PHASE", "\n\n\
----------------------------------------------------------------------------------\n\
----------------------------------------------------------------------------------\n\
                 DAU_TEST_Failed\n\
----------------------------------------------------------------------------------\n\
----------------------------------------------------------------------------------\n\
      ", UVM_LOW)

    else begin
      `uvm_info("FINAL_PHASE", "\n\n\
----------------------------------------------------------------------------------\n\
----------------------------------------------------------------------------------\n\
                 DAU_TEST_Passed\n\
----------------------------------------------------------------------------------\n\
----------------------------------------------------------------------------------\n\
      ", UVM_LOW)
    end

    `uvm_info("FINAL_PHASE", "Exiting...", UVM_LOW)
endfunction: final_phase

function void test_dau_base::dau_env_setup(dau_env_cfg dau_cfg,virtual dau_if vif);
    dau_cfg.vif = vif;
endfunction

`endif//__test_dau_base__

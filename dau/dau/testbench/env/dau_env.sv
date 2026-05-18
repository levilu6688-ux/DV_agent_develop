`ifndef __dau_env__
`define __dau_env__

class dau_env extends uvm_env;
  `uvm_component_utils(dau_env)

  dau_env_cfg                 m_cfg ;
  svt_mem                     ocm_memory;
  data_mam                    ocm_data_station;
  CDispAgent                  m_CDispAgent;
  dau_virtual_sequencer       m_seqr;
  svt_amba_system_env         amba_system_env;
  dau_scoreboard              m_scoreboard; 
  dau_nmc_checker             m_dau_nmc_checker; 
  npu_dau_pool#(npu_dau_cfg)  dau_cfg_pool;
  dau_cfg_coverage_collector  m_dau_cfg_coverage_collector;
  harness_api_handler         api;

  ///// sync manager model for pipelining
  CSmVsequencer         smVsqr;
  CSmSingleAgent        smSingleAgt[2];
  virtual  ISmInterface   smVif;
  extern function new(string name = "dau_env",uvm_component parent = null);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual function void connect_phase(uvm_phase phase);
endclass

function dau_env::new(string name="dau_env", uvm_component parent=null);
    super.new (name, parent);
endfunction

function void dau_env::build_phase(uvm_phase phase);
    string memory_name;
    int data_width ;
	virtual IEuInterface euVif;
    super.build_phase(phase);

    if(uvm_config_db#(dau_env_cfg)::get(this, "", "m_cfg", m_cfg)) begin
        m_seqr = dau_virtual_sequencer::type_id::create("m_seqr",this);
    end
    else begin
      `uvm_fatal("BUILD","dau env system config handler null")
    end

    if(m_cfg.scoreboard_en) m_scoreboard  = dau_scoreboard::type_id::create("m_scoreboard",this);
    if(m_cfg.nmc_check_en)  m_dau_nmc_checker = dau_nmc_checker::type_id::create("m_dau_nmc_checker",this);
    dau_cfg_pool         = new("dau_cfg_pool");

    m_CDispAgent = CDispAgent::type_id::create("m_CDispAgent",this);

    m_dau_cfg_coverage_collector = dau_cfg_coverage_collector::type_id::create("m_dau_cfg_coverage_collector",this);

    m_cfg.amba_sys_cfg.amba_system_setup();

    memory_name   = "ocm_memory_2MBytes";
    data_width = 256;
    ocm_memory = new(memory_name,       // Memory name
                     "AMBA4",           // Suite name
                     data_width,        // data_width
                     0,                 // Address region
                     0,                 // Lower address bound to memory 
                     (`OCM_CAPACITY-1));//35'h20_0000
 
    //ocm_memory.set_meminit(svt_mem::ADDRESS,0,0);
    ocm_memory.set_meminit(svt_mem::VALUE,256'h0a0a0a0a_0a0a0a0a_0a0a0a0a_0a0a0a0a_0a0a0a0a_0a0a0a0a_0a0a0a0a_0a0a0a0a,0);

    ocm_data_station       = new("OCM_DATA_STATION");
    ocm_data_station.build(ocm_memory,`OCM_CAPACITY);

    amba_system_env = svt_amba_system_env::type_id::create("amba_system_env", this);

    amba_system_env.set_report_verbosity_level_hier(UVM_NONE); 
    uvm_config_db#(svt_amba_system_configuration)::set(this, "amba_system_env", "cfg", m_cfg.amba_sys_cfg);
    svt_config_object_db#(svt_mem)::set(this,  "amba_system_env.axi_system[0].slave[0]","axi_slave_mem",ocm_memory);
    svt_config_object_db#(svt_mem)::set(this,  "amba_system_env.axi_system[0].slave[1]","axi_slave_mem",ocm_memory);
    svt_config_object_db#(svt_mem)::set(this,  "amba_system_env.axi_system[0].slave[2]","axi_slave_mem",ocm_memory);
    uvm_config_db#(svt_axi_vif)::set(this,"amba_system_env.axi_system[0]","vif",m_cfg.vif.axi_if);
    uvm_config_db#(svt_apb_vif)::set(this,"amba_system_env.apb_system[0]","vif",m_cfg.vif.apb_if);
    uvm_config_db#(virtual IDispInterface)::set(this, "m_CDispAgent.mDrv", "dispVif", m_cfg.vif.disp_intr);
	//sm agent
	smVsqr = CSmVsequencer::type_id::create("smVsqr",this);
	if(!uvm_config_db#(virtual ISmInterface)::get(this,"","smVif",smVif))
		`uvm_fatal("dau_env","can't get ISmInterface")
	for(int i=0; i<2; i++) begin
	 	 smSingleAgt[i]  = CSmSingleAgent::type_id::create($sformatf("smSingleAgt_%0d",i), this);
         euVif = smVif.FGetEuIf(i);
         uvm_config_db#(virtual IEuInterface)::set(this,$sformatf("smSingleAgt_%0d.mDrv",i),"euVif",euVif);
	end
endfunction

function void dau_env::connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    `uvm_info("CONNECT_PHASE", "Entered...", UVM_HIGH)
    m_seqr.amba_sys_seqr          = this.amba_system_env.sequencer; 
    m_seqr.dispSqr                = this.m_CDispAgent.mSqr;
    m_seqr.ocm_memory             = this.ocm_memory;
    m_seqr.ocm_slave              = this.amba_system_env.axi_system[0].slave[0];
    m_seqr.ocm_data_station       = this.ocm_data_station ;
    m_seqr.dau_cfg_pool          = this.dau_cfg_pool    ;
    if(m_cfg.nmc_check_en)begin
        m_dau_nmc_checker.m_cfg                        = this.m_cfg            ;
        m_dau_nmc_checker.ocm_data_station             = this.ocm_data_station ;
        m_dau_nmc_checker.dau_cfg_pool                 = this.dau_cfg_pool         ;
        m_dau_nmc_checker.m_dau_cfg_coverage_collector = this.m_dau_cfg_coverage_collector;
		m_dau_nmc_checker.api                          = this.api              ;
        amba_system_env.axi_system[0].slave[1].monitor.item_observed_port.connect(m_dau_nmc_checker.wdma_item_fifo.analysis_export);
    end
    if(m_cfg.scoreboard_en)begin
        m_scoreboard.m_cfg                        = this.m_cfg            ;
        m_scoreboard.ocm_data_station             = this.ocm_data_station ;
        m_scoreboard.dau_cfg_pool                 = this.dau_cfg_pool         ;
        m_scoreboard.m_dau_cfg_coverage_collector = this.m_dau_cfg_coverage_collector;
		m_scoreboard.api                          = this.api              ;
    end
    m_seqr.m_dau_cfg_coverage_collector  = this.m_dau_cfg_coverage_collector;
	//sm 
	for(int i=0;i<2;i++)
       smVsqr.smSingleSqr[i] = smSingleAgt[i].mSqr;
endfunction

`endif//__dau_env__

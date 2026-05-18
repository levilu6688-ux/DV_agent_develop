`ifndef __cust_svt_amba_system_configuration__  
`define __cust_svt_amba_system_configuration__  

`ifndef NUM_MASTERS
	`define NUM_MASTERS 3
`endif

`ifndef NUM_SLAVES
	`define NUM_SLAVES 3
`endif

class cust_svt_amba_system_configuration extends svt_amba_system_configuration;


    `uvm_object_utils (cust_svt_amba_system_configuration)

    function new (string name="cust_svt_amba_system_configuration");
      super.new(name);
    endfunction

    extern virtual function void amba_system_setup();
    extern virtual function void set_axi_system_configuration(svt_axi_system_configuration axi_sys_cfg,bit pa =0);
    extern virtual function void set_axi_port_configuration_with_interface_category(svt_axi_port_configuration axi_port_cfg);
    extern virtual function void set_axi_port_configuration(
                                                            svt_axi_port_configuration axi_port_cfg,
                                                            svt_axi_port_configuration::axi_interface_category_enum axi_interface_category = svt_axi_port_configuration::AXI_READ_WRITE,
                                                            int id_width,
                                                            int addr_width,
                                                            int data_width,
                                                            bit is_active = 1'b1,
                                                            bit pa=1'b0,
                                                            bit timeout=1'b1
                                                           );
    extern virtual function void set_apb_system_configuration(
                                                              svt_apb_system_configuration apb_sys_cfg,
                                                              bit[31:0] start_addr,
                                                              bit[31:0] end_addr,
                                                              bit is_master_active
                                                             );

endclass:cust_svt_amba_system_configuration 

function void cust_svt_amba_system_configuration::amba_system_setup();
    /* Create 1 AXI, 0 AHB ,1 APB ,0 chi */
    create_sub_cfgs(1,0,1,0);

    set_axi_system_configuration(this.axi_sys_cfg[0]);
    set_apb_system_configuration(this.apb_sys_cfg[0],32'h0000_0000,32'hFFFF_FFFF,1);
endfunction

function void cust_svt_amba_system_configuration::set_axi_system_configuration(svt_axi_system_configuration axi_sys_cfg,bit pa =0);

    axi_sys_cfg.num_masters = `NUM_MASTERS;    //passive
    axi_sys_cfg.num_slaves  = `NUM_SLAVES;     //active

    axi_sys_cfg.create_sub_cfgs(
                                axi_sys_cfg.num_masters, 
                                axi_sys_cfg.num_slaves,
                                axi_sys_cfg.num_slaves,//interconnect master port number
                                axi_sys_cfg.num_masters,//interconnect slave port number
                                0
                               );

    axi_sys_cfg.system_monitor_enable     = 1;
    axi_sys_cfg.display_summary_report    = 0;
    axi_sys_cfg.bus_inactivity_timeout    = 0;

    if(pa)begin
        axi_sys_cfg.enable_xml_gen = 1;
        axi_sys_cfg.pa_format_type = svt_xml_writer::FSDB;
    end

    axi_sys_cfg.allow_slaves_with_overlapping_addr = 1;
    axi_sys_cfg.set_addr_range(0, 0,`OCM_CAPACITY-1);
    axi_sys_cfg.set_addr_range(1, 0,`OCM_CAPACITY-1);
    axi_sys_cfg.set_addr_range(2, 0,`OCM_CAPACITY-1);

    set_axi_port_configuration(axi_sys_cfg.master_cfg[0],svt_axi_port_configuration::AXI_READ_ONLY,`ARID_WIDTH,`ARADDR_WIDTH,`RDATA_WIDTH,0,0,1'b1) ;//master passive
    set_axi_port_configuration(axi_sys_cfg.master_cfg[1],svt_axi_port_configuration::AXI_WRITE_ONLY,`AWID_WIDTH,`AWADDR_WIDTH,`WDATA_WIDTH,0,0,1'b1);//master passive
    set_axi_port_configuration(axi_sys_cfg.master_cfg[2],svt_axi_port_configuration::AXI_READ_ONLY,8,`ARADDR_WIDTH,`RDATA_WIDTH,0,0,1'b1) ;//master passive
    set_axi_port_configuration(axi_sys_cfg.slave_cfg[0],svt_axi_port_configuration::AXI_READ_ONLY,`ARID_WIDTH,`ARADDR_WIDTH,`RDATA_WIDTH,1,0,1'b1) ;//ocm slave
    set_axi_port_configuration(axi_sys_cfg.slave_cfg[1],svt_axi_port_configuration::AXI_WRITE_ONLY,`AWID_WIDTH,`AWADDR_WIDTH,`WDATA_WIDTH,1,0,1'b1) ;//ocm slave
    set_axi_port_configuration(axi_sys_cfg.slave_cfg[2],svt_axi_port_configuration::AXI_READ_ONLY,`CTRL_ARID_WIDTH,`CTRL_ARADDR_WIDTH,`CTRL_RDATA_WIDTH,1,0,1'b1) ;//ctrl slave
endfunction

function void cust_svt_amba_system_configuration::set_axi_port_configuration_with_interface_category(svt_axi_port_configuration axi_port_cfg);
     if(axi_port_cfg.axi_interface_category == svt_axi_port_configuration::AXI_READ_ONLY) begin
        axi_port_cfg.aruser_enable  = 0;
        axi_port_cfg.awuser_enable  = 0;
        axi_port_cfg.awid_enable    = 0;
        axi_port_cfg.awlen_enable   = 0;
        axi_port_cfg.awsize_enable  = 0;
        axi_port_cfg.awburst_enable = 0;
        axi_port_cfg.awlock_enable  = 0;
        axi_port_cfg.awcache_enable = 0;
        axi_port_cfg.awprot_enable  = 0;
        axi_port_cfg.wstrb_enable   = 0;
        axi_port_cfg.wlast_enable   = 0;
        axi_port_cfg.bid_enable     = 0;
        axi_port_cfg.bresp_enable   = 0;
     end

     if(axi_port_cfg.axi_interface_category == svt_axi_port_configuration::AXI_WRITE_ONLY) begin
        axi_port_cfg.aruser_enable  = 0;
        axi_port_cfg.awuser_enable  = 1;
        axi_port_cfg.arid_enable    = 0;
        axi_port_cfg.arlen_enable   = 0;
        axi_port_cfg.arsize_enable  = 0;
        axi_port_cfg.arburst_enable = 0;
        axi_port_cfg.arlock_enable  = 0;
        axi_port_cfg.arcache_enable = 0;
        axi_port_cfg.arprot_enable  = 0;
        axi_port_cfg.rid_enable     = 0;
        axi_port_cfg.rresp_enable   = 0;
        axi_port_cfg.rlast_enable   = 0;
     end
endfunction

function void cust_svt_amba_system_configuration::set_axi_port_configuration(
                                         svt_axi_port_configuration axi_port_cfg,
                                         svt_axi_port_configuration::axi_interface_category_enum axi_interface_category = svt_axi_port_configuration::AXI_READ_WRITE,
                                         int id_width,
                                         int addr_width,
                                         int data_width,
                                         bit is_active = 1'b1,
                                         bit pa=1'b0,
                                         bit timeout=1'b1
                                        );
    if(axi_port_cfg != null )begin 
        axi_port_cfg.is_active                  = is_active                              ;
        axi_port_cfg.axi_interface_type         = svt_axi_port_configuration::AXI4       ;
        axi_port_cfg.axi_interface_category     = axi_interface_category                 ;
        axi_port_cfg.id_width                   = id_width                               ;
        axi_port_cfg.addr_width                 = addr_width                             ;
        axi_port_cfg.data_width                 = data_width                             ;
        axi_port_cfg.addr_user_width            = `AWUSER_WIDTH                          ;
        axi_port_cfg.data_user_width            = `AWUSER_WIDTH                          ;
        //axi_port_cfg.resp_user_width            = `BUSER_WIDTH                           ;
        axi_port_cfg.zero_delay_enable          = 1'b0                                   ;
        axi_port_cfg.num_outstanding_xact       = -1                                     ;         
        axi_port_cfg.num_read_outstanding_xact  = `RDMA_OST_NUM                          ;    
        axi_port_cfg.num_write_outstanding_xact = `WDMA_OST_NUM                          ;    
        axi_port_cfg.read_data_reordering_depth = `SVT_AXI_MAX_READ_DATA_REORDERING_DEPTH;
        axi_port_cfg.reordering_algorithm       = svt_axi_port_configuration::RANDOM     ;

        axi_port_cfg.default_awready             = $urandom_range(0,1)                   ;
        axi_port_cfg.default_wready              = $urandom_range(0,1)                   ;
        axi_port_cfg.default_bready              = $urandom_range(0,1)                   ;
        axi_port_cfg.default_arready             = $urandom_range(0,1)                   ;
        axi_port_cfg.default_rready              = $urandom_range(0,1)                   ;

        if(!timeout)axi_port_cfg.xact_inactivity_timeout = 0;

        if(pa)begin
            axi_port_cfg.enable_xml_gen = 1;
            axi_port_cfg.pa_format_type = svt_xml_writer::FSDB;
        end
        set_axi_port_configuration_with_interface_category(axi_port_cfg);
    end
    else begin `uvm_fatal("set_axi_port_configuration","axi_port_cfg handler is null") end
endfunction


function void cust_svt_amba_system_configuration::set_apb_system_configuration(
                                                                                svt_apb_system_configuration apb_sys_cfg,
                                                                                bit[31:0] start_addr,
                                                                                bit[31:0] end_addr,
                                                                                bit is_master_active
                                                                              );
    /*apb system config*/
    apb_sys_cfg.paddr_width = svt_apb_system_configuration::PADDR_WIDTH_16;
    apb_sys_cfg.pdata_width = svt_apb_system_configuration::PDATA_WIDTH_32;
    apb_sys_cfg.apb4_enable = 0;
    apb_sys_cfg.apb3_enable = 1;
    apb_sys_cfg.slave_addr_allocation_enable = 0;
    apb_sys_cfg.is_active   = is_master_active;
    apb_sys_cfg.num_slaves  = 1;
    
    apb_sys_cfg.create_sub_cfgs(1);
    
    /*apb slave config*/
    apb_sys_cfg.slave_cfg[0].is_active=0; 
    apb_sys_cfg.slave_addr_ranges = new[apb_sys_cfg.num_slaves];
    foreach(apb_sys_cfg.slave_addr_ranges[i]) begin
        apb_sys_cfg.slave_addr_ranges[i] = new();
        apb_sys_cfg.slave_addr_ranges[i].start_addr = start_addr;
        apb_sys_cfg.slave_addr_ranges[i].end_addr = end_addr;
        apb_sys_cfg.slave_addr_ranges[i].slave_id = i;
    end
endfunction

class cust_svt_amba_system_zero_delay_enable_configuration extends cust_svt_amba_system_configuration;
	`uvm_object_utils(cust_svt_amba_system_zero_delay_enable_configuration)
	
	function new (string name="cust_svt_amba_system_zero_delay_enable_configuration");
	    super.new(name);
	endfunction

	function void set_axi_port_configuration(
	                                         svt_axi_port_configuration axi_port_cfg,
	                                         svt_axi_port_configuration::axi_interface_category_enum axi_interface_category = svt_axi_port_configuration::AXI_READ_WRITE,
	                                         int id_width,
	                                         int addr_width,
	                                         int data_width,
	                                         bit is_active = 1'b1,
	                                         bit pa=1'b0,
	                                         bit timeout=1'b1
	                                        );
	    if(axi_port_cfg != null )begin 
	        axi_port_cfg.is_active                  = is_active                              ;
	        axi_port_cfg.axi_interface_type         = svt_axi_port_configuration::AXI4       ;
	        axi_port_cfg.axi_interface_category     = axi_interface_category                 ;
	        axi_port_cfg.id_width                   = id_width                               ;
	        axi_port_cfg.addr_width                 = addr_width                             ;
	        axi_port_cfg.data_width                 = data_width                             ;
	        axi_port_cfg.addr_user_width            = `AWUSER_WIDTH                          ;
	        axi_port_cfg.data_user_width            = `AWUSER_WIDTH                          ;
	        //axi_port_cfg.resp_user_width            = `BUSER_WIDTH                           ;
	        axi_port_cfg.zero_delay_enable          = 1'b1                                   ;
	        axi_port_cfg.num_outstanding_xact       = -1                                     ;         
	        axi_port_cfg.num_read_outstanding_xact  = `RDMA_OST_NUM                          ;    
	        axi_port_cfg.num_write_outstanding_xact = `WDMA_OST_NUM                          ;    
	        axi_port_cfg.read_data_reordering_depth = `SVT_AXI_MAX_READ_DATA_REORDERING_DEPTH;
	        axi_port_cfg.reordering_algorithm       = svt_axi_port_configuration::RANDOM     ;
	
	        axi_port_cfg.default_awready             = 1                   ;
	        axi_port_cfg.default_wready              = 1                   ;
	        axi_port_cfg.default_bready              = 1                   ;
	        axi_port_cfg.default_arready             = 1                   ;
	        axi_port_cfg.default_rready              = 1                   ;
	
	        if(!timeout)axi_port_cfg.xact_inactivity_timeout = 0;
	
	        if(pa)begin
	            axi_port_cfg.enable_xml_gen = 1;
	            axi_port_cfg.pa_format_type = svt_xml_writer::FSDB;
	        end
	        set_axi_port_configuration_with_interface_category(axi_port_cfg);
			`uvm_info("set_axi_port_configuration",$sformatf("axi_port_cfg.zero_delay_enable = %0d",axi_port_cfg.zero_delay_enable),UVM_LOW)
	    end
	    else begin `uvm_fatal("set_axi_port_configuration","axi_port_cfg handler is null") end
	endfunction
	
endclass
`endif//__cust_svt_amba_system_configuration__




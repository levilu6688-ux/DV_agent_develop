`ifndef __dut_connect__
`define __dut_connect__

//initial begin
    //assign  `DUT_MODULE_TOP_NAME.npu_sm_dau_ready = 0;
    assign  `DUT_MODULE_TOP_NAME.ptest_icg_mode    = 0;
    assign  `DUT_MODULE_TOP_NAME.ptest_scan_mode   = 0;
//end

//initial begin
    assign dau_if.dau_internal_if.all_eu_idle     = `DUT_MODULE_TOP_NAME.dau_ctrl_idle;
    assign dau_if.dau_internal_if.eu_idle         = `DUT_MODULE_TOP_NAME.dau_ctrl_idle;
    assign dau_if.dau_internal_if.intr_error      = `DUT_MODULE_TOP_NAME.npu_sm_dau_error;
    assign dau_if.dau_internal_if.wdma_idle       = `DUT_MODULE_TOP_NAME.A4_wdma.idle;
	//assign `DUT_MODULE_TOP_NAME.npu_duty          = dau_if.dau_internal_if.npu_duty;
	assign dau_if.dau_internal_if.crc_dump_tvalid = `DUT_MODULE_TOP_NAME.crc_dump_tvalid;
	assign dau_if.dau_internal_if.crc_dump_tdata  = `DUT_MODULE_TOP_NAME.crc_dump_tdata;
//end

//initial begin
    assign  `DUT_MODULE_TOP_NAME.dau_regs_wen   = dau_if.disp_intr.dsptch_regs_wen  ;
    assign  `DUT_MODULE_TOP_NAME.dau_regs_wdata = dau_if.disp_intr.dsptch_regs_wdata;
    assign  `DUT_MODULE_TOP_NAME.dau_regs_waddr = dau_if.disp_intr.dsptch_regs_waddr;
    assign  dau_if.disp_intr.dsptch_regs_ready  = `DUT_MODULE_TOP_NAME.dau_regs_ready;
//end

//initial begin
    `apb_master_conenect(0) 

    assign dau_if.axi_if.common_aclk = clk;

    `axi_master_ReadOnly_connect(0,dau)
    `axi_slave_ReadOnly_connect(0,dau)

    `axi_master_WriteOnly_connect(1,dau)
    `axi_slave_WriteOnly_connect(1,dau)

    `axi_ctrl_master_ReadOnly_connect(2,dau_ctrl)
    `axi_ctrl_slave_ReadOnly_connect(2,dau_ctrl)

    //`dual_port_ram_connect(dau_mcode_ram0)
    //`dual_port_ram_connect(dau_rdma_ram0)
    //`dual_port_ram_connect(dau_trans0_line0)
	`dual_port_ram_wrap_connect(trans0_line0)
	`dual_port_ram_wrap_connect(rdma_ram0)
	`dual_port_ram_wrap_connect(mcode_ram0)
//end

`endif//__dut_connect__

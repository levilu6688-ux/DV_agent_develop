`ifdef CYCLE_CHECK
real st;
real et;
real cycle_num;
real c_cycle_r0, c_cycle_r1, c_cycle_r_all;
string c_cycle_s0, c_cycle_s1, u_project_dir;
integer fd,success;

initial begin
    forever begin
        @(posedge clk);
        if(test_top.NpuDauTop.dau_arvalid === 1'b1)
        begin
          st=$time;
          break;
        end
    end

    if(!$value$plusargs("PROJ_DIR=%s", u_project_dir)) begin
        `uvm_fatal("CYCLE_MODEL","PROJ_DIR not getted")
    end

    //st = $time;
    @(posedge test_top.NpuDauTop.dau_ctrl_idle);
    et = $time;
	`uvm_info("CYCLE_MODEL",$sformatf("st=%t,et=%t",st,et),UVM_NONE)
    cycle_num = (et-st)/1;//1G cclk

    //@(cfgBin_done);
    `uvm_info("CYCLE_MODEL","cfgBin_done event getted",UVM_NONE)

    $display($sformatf("python3 %s/../npu-codebase/backend/ax8860/cycle_model.py dau sys_1_cfg.bin > c_cycle_out.dat",u_project_dir));

    $system($sformatf("python3 %s/../npu-codebase/backend/ax8860/cycle_model.py dau sys_1_cfg.bin > c_cycle_out.dat",u_project_dir));   // python

    $system("grep -oP \"initial_cycles=\\d+\\.*\\d*\" c_cycle_out.dat | grep -oP \"\\d+\\.*\\d*\" > shell_cycle_out0.num");            // shell
    $system("grep -oP \"remaining_cycles=\\d+\\.*\\d*\" c_cycle_out.dat | grep -oP \"\\d+\\.*\\d*\" > shell_cycle_out1.num");            // shell

    fd = $fopen("shell_cycle_out0.num","r");
    while(!$feof(fd))
        success = $fscanf(fd,"%s",c_cycle_s0);
    c_cycle_r0 = c_cycle_s0.atoreal();
    $fclose(fd);

    fd = $fopen("shell_cycle_out1.num","r");
    while(!$feof(fd))
        success = $fscanf(fd,"%s",c_cycle_s1);
    c_cycle_r1 = c_cycle_s1.atoreal();
    $fclose(fd);

    c_cycle_r_all = c_cycle_r0+c_cycle_r1;

    $display("cycle_model_return: initial_cycles=%s, remaining_cycles=%s",c_cycle_s0,c_cycle_s1);

    `uvm_info("CYCLE_MODEL",$sformatf("C output Cycle=%f, RTL output Cycle=%f, C/RTL=%f",c_cycle_r_all,cycle_num,c_cycle_r_all/cycle_num),UVM_NONE)

    if ((cycle_num >= 1000) && ((c_cycle_r_all/cycle_num < 0.95) || (c_cycle_r_all/cycle_num > 1.05))) begin
		if(~(test_top.NpuDauTop.A3_dau_core.trans_crop_cycle_en||test_top.NpuDauTop.A3_dau_core.trans_crop_line_en))
        	`uvm_error("CYCLE_MODEL", $sformatf("CYCLE_CHECK_FAIL: C output Cycle=%f, RTL output Cycle=%f, C/RTL=%f",c_cycle_r_all,cycle_num,c_cycle_r_all/cycle_num))
    end
end
`endif//CYCLE_CHECK

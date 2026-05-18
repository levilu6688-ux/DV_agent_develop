`ifndef IC_SLAVE_TRANSACTION_LIB__SV
`define IC_SLAVE_TRANSACTION_LIB__SV

class CIcSlaveTransactionInterLeaveDis extends svt_axi_slave_transaction;
  `uvm_object_utils(CIcSlaveTransactionInterLeaveDis)
  function new(string name ="CIcSlaveTransactionInterLeaveDis");
    super.new(name);
  endfunction

  constraint my_interleave{
    enable_interleave == 0;
  }
endclass

class CIcSlaveTransactionWriteFirstLongDelay extends svt_axi_slave_transaction;

  `uvm_object_utils(CIcSlaveTransactionWriteFirstLongDelay)

  function new(string name ="CIcSlaveTransactionWriteFirstLongDelay");
    super.new(name);
    //this.reasonable_constraint_mode(1'b0);
    this.reasonable_addr_ready_delay.constraint_mode(0);
    this.reasonable_bvalid_delay.constraint_mode(0);
    this.reasonable_wready_delay.constraint_mode(0);
  endfunction

  constraint my_interleave{
    enable_interleave == 0;
  }

  constraint my_addr_ready_delay {
      xact_type==svt_axi_transaction::WRITE-> addr_ready_delay ==0;
  }

  constraint my_wready_delay {
    foreach(wready_delay[idx]) {
      if(idx !=0) {
        wready_delay[idx] == 0;
      } else {
        wready_delay[idx] inside {[128:`SVT_AXI_MAX_WREADY_DELAY]};
      }
    }
  }

  constraint my_bvalid_delay {
    bvalid_delay inside {[128:`SVT_AXI_MAX_WRITE_RESP_DELAY]};
  }

endclass

class CIcSlaveTransactionWriteAllLongDelay extends svt_axi_slave_transaction;

  `uvm_object_utils(CIcSlaveTransactionWriteAllLongDelay)

  function new(string name ="CIcSlaveTransactionWriteAllLongDelay");
    super.new(name);
    this.reasonable_addr_ready_delay.constraint_mode(0);
    this.reasonable_bvalid_delay.constraint_mode(0);
    this.reasonable_wready_delay.constraint_mode(0);
  endfunction

  constraint my_interleave{
    enable_interleave == 0;
  }

  constraint my_addr_ready_delay {

      xact_type==svt_axi_transaction::WRITE->addr_ready_delay inside {[128:`SVT_AXI_MAX_ADDR_DELAY]};
      //xact_type==svt_axi_transaction::READ->addr_ready_delay ==0;
  }

  constraint my_wready_delay {
    foreach(wready_delay[idx]) {
      wready_delay[idx] inside {[256:`SVT_AXI_MAX_WREADY_DELAY]};
    }
  }

  constraint my_bvalid_delay {
    bvalid_delay inside {[256:`SVT_AXI_MAX_WRITE_RESP_DELAY]};
  }
endclass

class CIcSlaveTransactionWriteAllZeroDelay extends svt_axi_slave_transaction;

  `uvm_object_utils(CIcSlaveTransactionWriteAllZeroDelay)

  function new(string name ="CIcSlaveTransactionWriteAllZeroDelay");
    super.new(name);
    this.reasonable_addr_ready_delay.constraint_mode(0);
    this.reasonable_bvalid_delay.constraint_mode(0);
    this.reasonable_wready_delay.constraint_mode(0);
  endfunction

  constraint my_interleave{
    enable_interleave == 0;
  }

  constraint my_addr_ready_delay {
      xact_type==svt_axi_transaction::WRITE-> addr_ready_delay ==0;
  }

  constraint my_wready_delay {
    foreach(wready_delay[idx]) {
      wready_delay[idx] == 0;
    }
  }

  constraint my_bvalid_delay {
    bvalid_delay == 0;
  }
endclass

class CIcSlaveTransactionReadFirstLongDelay extends svt_axi_slave_transaction;

  `uvm_object_utils(CIcSlaveTransactionReadFirstLongDelay)

  function new(string name ="CIcSlaveTransactionReadFirstLongDelay");
    super.new(name);
    this.reasonable_addr_ready_delay.constraint_mode(0);
    this.reasonable_rvalid_delay.constraint_mode(0);
    this.reasonable_addr_ready_delay.constraint_mode(0);
  endfunction

  constraint my_interleave{
    enable_interleave == 0;
  }

  constraint my_addr_ready_delay {
      xact_type==svt_axi_transaction::READ-> addr_ready_delay inside {[128:`SVT_AXI_MAX_ADDR_DELAY]};
  }
  
  constraint my_rvalid_delay {
    foreach(rvalid_delay[idx]) {
      if(idx==0) rvalid_delay[idx] inside {[128:`SVT_AXI_MAX_RVALID_DELAY]};
      else  rvalid_delay[idx] == 0;
    }
  }

endclass

class CIcSlaveTransactionReadAllLongDelay extends svt_axi_slave_transaction;

  `uvm_object_utils(CIcSlaveTransactionReadAllLongDelay)

  function new(string name ="CIcSlaveTransactionReadAllLongDelay");
    super.new(name);
    this.reasonable_addr_ready_delay.constraint_mode(0);
    this.reasonable_rvalid_delay.constraint_mode(0);
    this.reasonable_addr_ready_delay.constraint_mode(0);
  endfunction

  constraint my_interleave{
    enable_interleave == 0;
  }

  constraint my_addr_ready_delay {
      xact_type==svt_axi_transaction::READ-> addr_ready_delay inside {[128:`SVT_AXI_MAX_ADDR_DELAY]};
  }

  constraint my_rvalid_delay {
    foreach(rvalid_delay[idx]) {
      rvalid_delay[idx] inside {[128:`SVT_AXI_MAX_RVALID_DELAY]};
    }
  }


endclass

class CIcSlaveTransactionReadAllZeroDelay extends svt_axi_slave_transaction;

  `uvm_object_utils(CIcSlaveTransactionReadAllZeroDelay)

  function new(string name ="CIcSlaveTransactionReadAllZeroDelay");
    super.new(name);
    this.reasonable_addr_ready_delay.constraint_mode(0);
    this.reasonable_rvalid_delay.constraint_mode(0);
    this.reasonable_addr_ready_delay.constraint_mode(0);
  endfunction

  constraint my_interleave{
    enable_interleave == 0;
  }

  constraint my_addr_ready_delay {
      xact_type==svt_axi_transaction::READ-> addr_ready_delay == 0;
  }

  constraint my_rvalid_delay {
    foreach(rvalid_delay[idx]) {
      rvalid_delay[idx] == 0;
    }
  }
endclass

class CIcSlaveTransactionReadAllLongWriteAllZeroDelay extends svt_axi_slave_transaction;

  `uvm_object_utils(CIcSlaveTransactionReadAllLongWriteAllZeroDelay)

  function new(string name ="CIcSlaveTransactionReadAllLongDelay");
    super.new(name);
    this.reasonable_addr_ready_delay.constraint_mode(0);
    this.reasonable_rvalid_delay.constraint_mode(0);
    this.reasonable_addr_ready_delay.constraint_mode(0);
  endfunction

  constraint my_interleave{
    enable_interleave == 0;
  }

  constraint my_addr_ready_delay {
      xact_type==svt_axi_transaction::READ-> addr_ready_delay inside {[128:`SVT_AXI_MAX_ADDR_DELAY]};
      xact_type==svt_axi_transaction::WRITE->addr_ready_delay ==0;
  }

  constraint my_rvalid_delay {
    foreach(rvalid_delay[idx]) {
      rvalid_delay[idx] inside {[128:`SVT_AXI_MAX_RVALID_DELAY]};
    }
  }

  constraint my_wready_delay {
    foreach(wready_delay[idx]) {
      wready_delay[idx] == 0;
    }
  }

  constraint my_bvalid_delay {
    bvalid_delay == 0;
  }
endclass


class CIcSlaveTransactionReadAllZeroWriteAllLongDelay extends svt_axi_slave_transaction;

  `uvm_object_utils(CIcSlaveTransactionReadAllZeroWriteAllLongDelay)

  function new(string name ="CIcSlaveTransactionReadAllZeroDelay");
    super.new(name);
    this.reasonable_addr_ready_delay.constraint_mode(0);
    this.reasonable_rvalid_delay.constraint_mode(0);
    this.reasonable_addr_ready_delay.constraint_mode(0);
  endfunction

  constraint my_interleave{
    enable_interleave == 0;
  }

  constraint my_addr_ready_delay {
      xact_type==svt_axi_transaction::READ-> addr_ready_delay == 0;
      xact_type==svt_axi_transaction::WRITE->addr_ready_delay inside {[128:`SVT_AXI_MAX_ADDR_DELAY]};
  }

  constraint my_rvalid_delay {
    foreach(rvalid_delay[idx]) {
      rvalid_delay[idx] == 0;
    }
  }


  constraint my_wready_delay {
    foreach(wready_delay[idx]) {
      wready_delay[idx] inside {[256:`SVT_AXI_MAX_WREADY_DELAY]};
    }
  }

  constraint my_bvalid_delay {
    bvalid_delay inside {[256:`SVT_AXI_MAX_WRITE_RESP_DELAY]};
  }

endclass

class CIcSlaveTransactionReadError extends svt_axi_slave_transaction;

  `uvm_object_utils(CIcSlaveTransactionReadError)

  function new(string name ="CIcSlaveTransactionReadError");
    super.new(name);
  endfunction

  constraint my_interleave{
    enable_interleave == 0;
  }

  constraint my_rresp{
      foreach (rresp[index])  {
        rresp[index] != svt_axi_slave_transaction::OKAY;
      }
  }

endclass

class CIcSlaveTransactionWriteError extends svt_axi_slave_transaction;

  `uvm_object_utils(CIcSlaveTransactionWriteError)

  function new(string name ="CIcSlaveTransactionWriteError");
    super.new(name);
  endfunction

  constraint my_interleave{
    enable_interleave == 0;
  }

  constraint my_bresp{
        bresp != svt_axi_slave_transaction::OKAY;
  }
endclass

`endif//IC_SLAVE_TRANSACTION_LIB__SV
